# DEBUG — anything failed, or output contradicted your prediction

A pure debug flow needs no PLAN.md TASK block unless a reclassify event fires. Its TASK is one line: `TASK: fix <failing command>` — GOAL is the failing command, DONE-WHEN is that it passes.

## D1 — Reproduce first
Run the failing thing yourself before reading any code. Paste the failure line.
Cannot reproduce → write `CANNOT-REPRODUCE: <exactly what you ran>` and ask for the exact command/env — never fix blind.

## D2 — Read the real error
The bottom-most frame inside project code, and the FIRST error in the output — cascading errors lie about the cause. They can name different lines: quote both; the FIRST error is the cause candidate, the bottom-most project frame is where you start tracing. If they conflict, trust the first error.

## D3 — Locate before theorize
Trace the data flow to the failing value. Before any fix edit, write:
`CAUSE: <file:line> — <mechanism in one sentence>`
No cause identified → keep tracing. A fix you must ship without a cause is labeled `WORKAROUND: <what it papers over>` and requires the user's consent.

## D4 — One variable per run
Change one thing per attempt. Before each run, write the predicted outcome in one line. Prediction wrong → your model of the code is wrong; re-Read the relevant region before the next attempt instead of trying variations.

## D5 — Attempt ledger + escalation ladder
Log every attempt: `ATTEMPT <n>: <change> -> <result>`.
- 2 failed attempts on the same hypothesis → the hypothesis is dead. Form a different one: different file, different layer, different assumption.
- 3 failed attempts total → STOP editing. Post the full ledger, your best remaining hypothesis, and what you'd need to test it. Ask the user.

## D6 — Rationalization red flags
Catch yourself writing any of these WITHOUT pasted evidence: "flaky test", "caching issue", "environment problem", "race condition", "version mismatch", "works on my side". These phrases are where wrong fixes hide. Evidence or drop the theory.

## D7 — Verify the fix
Rerun the exact reproduce command from D1 AND the test set selected per VERIFY.md V1's procedure. Paste both result lines. These lines satisfy VERIFY.md V1 if they post-date your last edit — VERIFY will cite them, not re-run. A fix without the reproduce-rerun is a guess wearing a commit message.
