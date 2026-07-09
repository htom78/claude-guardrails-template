# SESSION — long-session survival

## S1 — After compaction or /resume (run first, in this order)
1. Read docs/STATE.md. Missing → create it per S2 from what you can reconstruct, and say you reconstructed it.
2. All routing-doc caches are invalid: `(cached:)` is illegal until you Read the doc again.
3. Do not trust pre-compaction memory of file contents: a file you "already edited" may not say what you remember. Read before building on it.

## S2 — STATE file (docs/STATE.md)
```
# STATE
## Goal — one line
## Task — copy of the current TASK block (GOAL / FILES / DONE-WHEN / RISK)
## Now — the current step
## Constraints — the user's words, verbatim, append-only; authorizations prefixed AUTHORIZED:
## Decisions — <decision> because <reason>
## Done — completed steps
## Next — exact next step, worded so a cold model could resume from it
```

## S3 — Update triggers
Same-turn, never batched (cheap to write, expensive to lose):
- the user states a constraint or grants an authorization (core rule R10) → append verbatim to `## Constraints` (`AUTHORIZED:` prefix for permissions to push/deploy/delete)
Checkpoint-flush the rest — when a step completes AND the next step touches different files, when the plan changes (also write `PLAN CHANGE: <what> because <why>` in the transcript), when the user pauses, or after 15+ tool calls since the last flush:
- decisions with reasons → `## Decisions`
- completed steps → `## Done`, rewrite `## Next`, update `## Task` FILES if it drifted

## S4 — Pause
The user pauses the work ("stop", "later", "tomorrow") → flush STATE.md immediately. Test for `## Next`: could a model with zero memory of this session pick up from that line alone? If not, rewrite it.
