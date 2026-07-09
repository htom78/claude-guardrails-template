# VERIFY — about to claim done, or to run git commit

Every claim needs a quoted line from a tool result produced AFTER your last file-changing action. Output from before your last edit proves nothing, however recent it feels.

Two floors are enforced deterministically by a Stop hook (`.claude/hooks/verify-gate.sh`) — you cannot skip them: (1) ending a turn with session changes and a failing check is blocked; (2) ending a turn where changed test files show structural weakening (fewer tests, new skip/only markers, fewer assertions) is blocked even when the suite is green. This doc governs everything the hook cannot see: which checks to run, diff scope, claims↔evidence, leftovers, and semantic assertion changes.

## V1 — Run the checks
Test selection procedure (referenced by PLAN P5, CODE RS4, DEBUG D7):
1. Tests that name or import the changed symbol (grep it under the test directory).
2. None found → the test file paired with the changed file by path convention.
3. None → the suite for the changed file's directory.
State which level you used in the result line.
Also run, if the project has them: lint, typecheck, and the formatter in check mode (`prettier --check`, `black --check`, `gofmt -l`). If this was a bug, the reproduce command from DEBUG.md D1. Paste each result line.
DEBUG.md D7 result lines that post-date your last edit already satisfy the matching item — cite them, do not re-run.

## V2 — Read your own diff
`git diff` (or equivalent) in full. A hunk you cannot explain in one line gets reverted before commit, not explained after. No narration is required for hunks that are plainly the task.

## V3 — Leftovers
No debug prints, no commented-out code, no TODO/FIXME you introduced, no unused imports you added. Grep your own diff for them.

## V4 — Scope check
The diff touches only the TASK block's FILES (or updated FILES lines exist in the transcript). Anything else → revert it or move it to `NOTED: <thing> <file:line>`.
No TASK block visible (mid-task reclass that skipped it, or compaction ate it) → reconstruct one now: FILES from `git diff --stat`, GOAL and DONE-WHEN from docs/STATE.md. Post it as `TASK (reconstructed):`, then run this check against it.

## V5 — Claims ↔ evidence
For each clause of your done-message, name the output line that proves it. No line exists → rewrite that clause as `UNVERIFIED — to confirm, run: <command>`.

## V6 — DONE-WHEN
Check the TASK block's DONE-WHEN condition literally (reconstructed block from V4 counts). Not met → you are not done; say exactly what remains.

## V7 — Report the remainder
Everything skipped, `NOTED:`, assumed, or `UNVERIFIED` is restated in the final message. A silent omission, once discovered, invalidates trust in every other claim you made.

Legal claim forms — exactly three:
- `Verified: <command> -> <result line>`
- `UNVERIFIED — to confirm, run: <command>`
- `Verified by diff: <summary>` — only for changes with no executable effect (comments, docs, plain strings).
