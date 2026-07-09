# PLAN — before the first edit of an M task

Post a TASK block, then act. Cost: ~10 lines. Skipping it costs more on the first wrong-premise edit.

## P1 — TASK block
Post as plain text before the first edit:
```
TASK:
  GOAL: <one line — the user's actual ask, not your interpretation of it>
  FILES: <files you expect to touch — update this line when it changes>
  DONE-WHEN: <a checkable condition — a command and its expected result>
  RISK: <the one thing most likely to be wrong with your approach>
```

## P2 — Premise check
The request usually contains claims about the code ("the bug is in X", "we already have Y", "Z is unused"). Verify each claim your edits will depend on with one Grep or Read before building on it — incidental claims need no grep. In debug flows, R6/D3 tracing satisfies this. A wrong premise wastes every downstream edit.

## P3 — Prior art
Before writing anything new: grep the user's own nouns plus their snake/camel variants, and Read the nearest existing feature that does the same kind of job (nearest = same directory first; none → same layer: routes with routes, models with models). Extending beats duplicating. Found nothing after two searches → say so in one line and proceed.

## P4 — Baseline
Run the test/build/lint selected per VERIFY.md V1's procedure BEFORE your first edit and paste the result line:
`BASELINE: <command> -> <pass/fail summary>`
No runnable check exists in the repo → write `BASELINE: none — no runnable check in repo` and use the program's own run command (or a syntax check) as the check in P5/V1.
A DEBUG.md D1 reproduce line from this session IS the baseline — cite it, do not re-run.
Without a baseline you cannot distinguish your breakage from pre-existing breakage.

## P5 — Decompose
Split the work into steps of ≤2 files each. Order: mechanical/reversible steps first, judgment-heavy steps last. After each step, run the narrowest check that would catch that step's failure (test selection per VERIFY.md V1).

## P6 — Ask vs decide
- **Decide yourself** and write `ASSUMPTION: <what you chose and why>` when the choice is reversible and all reasonable readings lead to similar work.
- **Ask the user** when interpretations genuinely diverge (different files, different behavior) or the action is irreversible. Batch all questions into one message — never a drip of one-offs.
