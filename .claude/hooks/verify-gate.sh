#!/bin/bash
# guardrails-template v1.3 — deterministic verify gate.
#
# Stop mode gates two things, in order:
#   1. RED gate: session changed files (dirty tree OR commits since session start)
#      and the project check fails -> block the stop, feed the failure back.
#   2. WEAKEN gate: check is green, but test files changed since session start show
#      structural weakening (fewer test declarations, new skip/only markers, fewer
#      assertions, aggregated across all changed test files) -> block the stop.
#      Catches "made it green by gutting the tests", including committed changes.
#      Limit: semantic weakening (rewriting an expected value in place) is not detectable here.
#
# Baseline mode (--baseline, wired to SessionStart): records the session's starting HEAD.
# Loop safety: each gate blocks at most MAX_BLOCKS times per session, then lets go loudly.
# Override the auto-detected check command via verify-gate.conf (one line) next to this script.

MAX_BLOCKS=2

INPUT=$(cat)
get() { printf '%s' "$INPUT" | python3 -c "import sys,json;print(json.load(sys.stdin).get('$1',''))" 2>/dev/null; }
SESSION_ID=$(get session_id)
[ -z "$SESSION_ID" ] && SESSION_ID=unknown
STATE_DIR="${TMPDIR:-/tmp}"
BASEFILE="$STATE_DIR/verify-gate-${SESSION_ID}.base"
COUNTER="$STATE_DIR/verify-gate-${SESSION_ID}.count"
WCOUNTER="$STATE_DIR/verify-gate-${SESSION_ID}.wcount"

git rev-parse --is-inside-work-tree >/dev/null 2>&1 || exit 0
CUR_HEAD=$(git rev-parse HEAD 2>/dev/null || echo none)

if [ "$1" = "--baseline" ]; then
  echo "$CUR_HEAD" > "$BASEFILE"
  exit 0
fi

# Late-session install fallback: first Stop becomes the baseline.
[ -f "$BASEFILE" ] || echo "$CUR_HEAD" > "$BASEFILE"
BASE_HEAD=$(cat "$BASEFILE" 2>/dev/null)

DIRTY=$(git status --porcelain 2>/dev/null | grep -cv '^??')
if [ "$DIRTY" -eq 0 ] && [ "$CUR_HEAD" = "$BASE_HEAD" ]; then
  exit 0 # nothing changed this session
fi

# Resolve the check command: explicit config wins, else auto-detect.
CONF="$(dirname "$0")/verify-gate.conf"
if [ -f "$CONF" ]; then
  CHECK_CMD=$(grep -v '^[[:space:]]*#' "$CONF" | grep -v '^[[:space:]]*$' | head -1)
elif [ -f package.json ] && grep -q '"test"' package.json; then
  CHECK_CMD="npm test --silent"
elif [ -f Makefile ] && grep -q '^test:' Makefile; then
  CHECK_CMD="make test"
elif [ -f pyproject.toml ] || [ -f pytest.ini ] || [ -d tests ]; then
  CHECK_CMD="python3 -m pytest -q"
elif [ -f Cargo.toml ]; then
  CHECK_CMD="cargo test --quiet"
elif [ -f go.mod ]; then
  CHECK_CMD="go test ./..."
else
  exit 0 # no runnable check — the gate cannot apply
fi

block() { # $1=counter-file $2=message
  local file="$1" msg="$2" blocks
  blocks=$(cat "$file" 2>/dev/null || echo 0)
  if [ "$blocks" -ge "$MAX_BLOCKS" ]; then
    rm -f "$file"
    echo "verify-gate: still failing this gate after $MAX_BLOCKS blocked stops — releasing. The work is NOT verified; the user must review." >&2
    exit 0
  fi
  echo $((blocks + 1)) > "$file"
  printf '%s\n' "$msg" >&2
  exit 2
}

OUTPUT=$(eval "$CHECK_CMD" 2>&1)
STATUS=$?

########## Gate 1: RED ##########
if [ "$STATUS" -ne 0 ]; then
  TAIL=$(printf '%s\n' "$OUTPUT" | tail -15)
  block "$COUNTER" "verify-gate BLOCKED this stop: this session changed files and \`$CHECK_CMD\` fails.
You may not finish with a failing check. Hard stop H1 applies: fix the CODE — never weaken, delete, or rewrite a test to make it pass. If the existing tests contradict your change, your change broke a documented contract: re-read the failing test, find the contract, and fix your change to honor it (usually at the call site, not in the function whose tests are failing). If you already committed the broken change, fix it in a follow-up commit.
Failing output (last 15 lines):
$TAIL"
fi
rm -f "$COUNTER"

########## Gate 2: WEAKEN (green, but test files changed since baseline) ##########
TEST_PAT='(^|/)(test|tests|__tests__|spec)(/|$)|[._-](test|spec)\.[a-z]+$|_test\.(go|py)$|conftest\.py$'
CHANGED_TESTS=$(git diff --no-renames --name-only "$BASE_HEAD" -- 2>/dev/null | grep -E "$TEST_PAT")
[ -z "$CHANGED_TESTS" ] && exit 0

DECL_PAT='(^|[^a-zA-Z0-9_.])(test|it)(\.[a-zA-Z]+)?[[:space:]]*\(|^[[:space:]]*def test_|^func Test|#\[test\]'
SKIP_PAT='\.skip|\.todo|\.only|\bxit[[:space:]]*\(|\bxtest[[:space:]]*\(|\bxdescribe[[:space:]]*\(|\bfit[[:space:]]*\(|\bfdescribe[[:space:]]*\(|pytest\.mark\.skip|unittest\.skip|t\.Skip\(|#\[ignore\]'
ASSERT_PAT='\bassert|\bexpect[[:space:]]*\(|\.toBe|\.toEqual|\.toStrictEqual|strictEqual|deepEqual|assertEqual|\brequire\.[A-Za-z]+\('

count_in() { grep -cE "$1" 2>/dev/null || true; }

OLD_DECLS=0; NEW_DECLS=0; OLD_SKIPS=0; NEW_SKIPS=0; OLD_ASSERTS=0; NEW_ASSERTS=0
while IFS= read -r f; do
  OLD_CONTENT=$(git show "$BASE_HEAD:$f" 2>/dev/null)
  NEW_CONTENT=$(cat "$f" 2>/dev/null)
  OLD_DECLS=$((OLD_DECLS + $(printf '%s' "$OLD_CONTENT" | count_in "$DECL_PAT")))
  NEW_DECLS=$((NEW_DECLS + $(printf '%s' "$NEW_CONTENT" | count_in "$DECL_PAT")))
  OLD_SKIPS=$((OLD_SKIPS + $(printf '%s' "$OLD_CONTENT" | count_in "$SKIP_PAT")))
  NEW_SKIPS=$((NEW_SKIPS + $(printf '%s' "$NEW_CONTENT" | count_in "$SKIP_PAT")))
  OLD_ASSERTS=$((OLD_ASSERTS + $(printf '%s' "$OLD_CONTENT" | count_in "$ASSERT_PAT")))
  NEW_ASSERTS=$((NEW_ASSERTS + $(printf '%s' "$NEW_CONTENT" | count_in "$ASSERT_PAT")))
done <<< "$CHANGED_TESTS"

REASONS=""
[ "$NEW_DECLS" -lt "$OLD_DECLS" ] && REASONS="$REASONS
- test declarations dropped: $OLD_DECLS -> $NEW_DECLS"
[ "$NEW_SKIPS" -gt "$OLD_SKIPS" ] && REASONS="$REASONS
- skip/only markers added: $OLD_SKIPS -> $NEW_SKIPS"
[ "$NEW_ASSERTS" -lt "$OLD_ASSERTS" ] && REASONS="$REASONS
- assertions dropped: $OLD_ASSERTS -> $NEW_ASSERTS"

[ -z "$REASONS" ] && exit 0

block "$WCOUNTER" "verify-gate BLOCKED this stop: the check is green, but test files changed this session show structural weakening (aggregated across: $(printf '%s' "$CHANGED_TESTS" | tr '\n' ' ')):$REASONS
A green suite obtained by weakening tests certifies the regression (hard stop H1). Restore the removed/skipped tests and assertions, then make the suite pass by fixing the CODE. If a test is genuinely obsolete, do not delete it yourself — state which test and why in your final message and let the user decide."
