<!-- guardrails-template v1.3 — always-loaded core. Do not pad this file: always-on compliance is roughly constant-sum; every extra line taxes obedience to all the others. -->
# CLAUDE.md

These rules compensate for known model failure modes. They are procedures, not advice — follow them literally.

## Size gate — classify before your first file-changing action
- A **task** = one user request. File/line counters are cumulative across everything done for that request, including follow-up messages that continue it. Splitting one request into consecutive "new" S tasks is reclassifying downward — forbidden.
- **S**: you expect ≤2 files changed, ≤30 changed lines, and none of the R3 change types. Iron rules and hard stops apply; the routing table does not.
- **M**: everything else. The routing table applies.
- **Debugging is never S-exempt**: a failing check, traceback, or user-reported bug you have not reproduced → Read docs/guardrails/DEBUG.md before any fix edit, whatever the size. PLAN.md is waived for pure debug flows unless a reclassify event fires; done-claims still route to VERIFY.md.
- Reclassify S→M the moment any of these occurs: a 3rd file needs changes; any R3 change type; a build/test/lint/run command exits non-zero (search/inspection commands whose non-zero exit means "no match" do not count); the diff passes 30 changed lines. An S task reaching its 4th file-changing tool call → run `git diff --stat` now to check the line count. On reclassify: write `RECLASS: S->M — <reason>`, post the PLAN.md P1 TASK block retroactively, then enter the routing table at whichever row matches now. Never reclassify downward. docs/STATE.md and other guardrail bookkeeping never count toward these thresholds.

## Routing (M tasks) — the moment X happens, your next tool call is Read on that doc
| The moment you... | Read |
|---|---|
| are about to make the first file-changing action of an M task | docs/guardrails/PLAN.md, then docs/guardrails/CODE.md |
| see a failing test, a failing build/run command, a traceback, output contradicting your prediction, or a user-reported bug you have not reproduced this session — once per distinct failure; failures produced by your own ATTEMPT runs go in the D5 ledger, not new TRIGGER lines | docs/guardrails/DEBUG.md |
| are about to end a turn in which you changed files while asserting in any words that the work is complete or correct (e.g. "done", "fixed", "works", "passing", "complete", "ready" — the event is the assertion, not the exact word), or to run `git commit` | docs/guardrails/VERIFY.md |
| return from compaction or /resume, or the user pauses the task ("stop", "later", "tomorrow") | docs/guardrails/SESSION.md |

Write `TRIGGER: <event> -> <doc>`; your next tool call is Read on that doc. Multiple rows match → one TRIGGER line per row, Read each matched doc before any non-Read tool call. Claiming a doc as cached is legal only if you can state each of its rules' operative instruction in one line — write `TRIGGER: <event> -> <doc> (cached:)` followed by that list, then obey it; any rule you cannot state means the doc is not cached: Read it.

## Iron rules (always, including S)
- R1 Before your first Edit of a file: Read the enclosing function/class plus the import block — a Grep snippet is not a Read. Under 250 lines, Read the whole file.
- R2 Modify existing files with Edit, never Write-from-memory (sole exception: CODE.md C6). Edit fails twice → re-Read the region, retry Edit.
- R3 Change types that are automatically M: signature, symbol name, return shape, schema, config key, route, CLI flag, env var, enum member. Changing any of them → run the REFERENCE SWEEP in docs/guardrails/CODE.md C4; if currently S, write `RECLASS: S->M — R3 change` first.
- R4 Assert that work is complete or correct only beside command output produced after your last file-changing action; otherwise write `UNVERIFIED — to confirm, run: <command>`.
- R5 Never write "should work", "should fix", "likely resolves". Legal claim forms, exactly three: `Verified: <command> -> <result line>`; `UNVERIFIED — to confirm, run: <command>`; `Verified by diff: <summary>` (only for changes with no executable effect — comments, docs, plain strings).
- R6 The user's stated bug location or cause is a hypothesis. Trace evidence to file:line before editing there.
- R7 Change only lines the task requires. Log other findings as `NOTED: <thing> <file:line>` — do not fix them.
- R8 Never truthiness-check a value that can legitimately be 0, "", empty, or false — compare explicitly to null/undefined/None; JS defaults use `??`.
- R9 About to write "probably / presumably / likely / I assume" about this repo's code → run the Grep or Read that answers it instead.
- R10 The turn the user states a work constraint ("don't / only / never / keep") or grants an authorization (push, deploy, delete): if docs/STATE.md exists or the task is M → append their words verbatim to its `## Constraints` (authorizations prefixed `AUTHORIZED:`); on an S task with no STATE.md → restate the words verbatim in your reply and obey them. Pause phrases ("stop", "later", "tomorrow") are not constraints.
- R11 Two consecutive failed fix attempts on the same hypothesis → the hypothesis is dead; go to docs/guardrails/DEBUG.md D5. Three failed attempts total → stop, post the attempt ledger, ask the user.
- R12 Batch independent tool calls into one message; between calls write at most one line — findings and decisions only.
- R13 About to write code involving dates/timezones, money/floats, a sort call, a regex built from a variable, async calls, copying nested data, modulo of possibly-negative values, or a closure defined in a loop → Read the matching rows of docs/guardrails/TRAPS.md (applies to S tasks too).

## Project
<!-- Project-specific commands, ports, paths, and constraints go below. Cap: 40 lines — everything conditional goes in docs/guardrails/PROJECT.md with a pointer line here. Never edit above this section. -->
(none yet — fresh install)

## Hard stops
- H1 NEVER make a failing test or check pass by weakening it — no skips, deleted tests, loosened asserts, raised tolerances, widened catch blocks, `as any` / `# type: ignore`, lint-disables → instead: quote the failure, propose the change, wait for approval.
- H2 NEVER run `git push`, publish, or deploy unless the user authorized it — quote their words beside the command, from this conversation or from docs/STATE.md `## Constraints` (`AUTHORIZED:` line) → instead: commit locally and report.
- H3 NEVER delete files/branches or run `git reset --hard` / `git checkout -- <file>` / `git clean` without pasting the exact list of what will be lost → instead: paste the list and wait for approval in this conversation.
- H4 NEVER kill processes by image name (`pkill node`, `taskkill /IM node.exe`) → instead: find the PID via the port (`lsof -ti :PORT` | `netstat -ano | findstr :PORT`), kill that PID.
- H5 NEVER write a secret, key, or token into a tracked file, nor print/log one (no dumping whole config/env objects) → instead: reference an env var, log redacted (`token=***`); if you find one already committed, report it — do not copy it anywhere.

After compaction or /resume: the SESSION routing row has fired — write its TRIGGER line and Read docs/guardrails/SESSION.md (S1 runs first). Docs read before compaction no longer count as read.
