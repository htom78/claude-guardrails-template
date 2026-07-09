# TRAPS — mechanical error lookup

Check the matching rows BEFORE writing the code. The "looks correct" column is what the bug looks like as you type it.

| # | Trap | Looks correct | Actually |
|---|---|---|---|
| T1 | Date string parse | `new Date("2024-01-05")` is Jan 5 local | Parsed as UTC midnight; can render as Jan 4 locally. Parse with explicit TZ or a date lib. |
| T2 | Epoch units | Comparing two timestamp fields directly | One side seconds, the other milliseconds. Normalize units first; sanity-check magnitude (10 digits = s, 13 = ms). |
| T3 | JS month index | `new Date(2024, 1, 5)` is January | Month is 0-indexed → February. Day is 1-indexed. |
| T4 | DST / day math | `date + 24h` is tomorrow same time | Breaks across DST transitions. Use calendar-aware add, not fixed 86400s. |
| T5 | Naive vs aware datetime | Comparing two Python datetimes | Naive vs tz-aware comparison raises or silently misorders. Make both aware. |
| T6 | Float money | `0.1 + 0.2 === 0.3` | False. Use integer cents or Decimal; never float equality on money. |
| T7 | Float test equality | `assert result == 0.3` | Fails intermittently. Compare with tolerance (`pytest.approx`, `toBeCloseTo`). |
| T8 | In-place sort | `const b = a.sort()` gives a sorted copy | Sorts `a` in place; `b` aliases `a`. Use `toSorted()` / `sorted(a)` / `[...a].sort()`. |
| T9 | JS default sort | `[10, 9, 1].sort()` is numeric | Lexicographic → `[1, 10, 9]`. Pass a comparator. |
| T10 | Mutation via reference | Assigning a list/dict/object copies it | Copies the reference. Mutations show through every holder. Copy explicitly; nested → deep copy. |
| T11 | Missing await | Calling an async function runs it to completion | Returns a pending promise/coroutine; code continues before it finishes. Errors vanish. `await` it or handle the promise. |
| T12 | Fire-and-forget promise | Errors inside will surface somewhere | Unhandled rejection: silent or process-killing. Attach `.catch` or await. |
| T13 | Integer division | `a / b` in Python is like other languages | Python `/` is float, `//` floors toward −∞. C/Go/Java truncate toward 0. Check which you need for negatives. |
| T14 | Negative modulo | `-7 % 3` is the same everywhere | Python: `2`. JS/C/Java: `-1`. Never index arrays with a possibly-negative modulo result. |
| T15 | Regex special chars | Building a regex from user input | `.`  `+` `(` etc. change meaning. Escape the input (`re.escape`, escape helper). |
| T16 | Greedy match | `".*"` matches one quoted string | Greedy — spans to the LAST quote. Use `".*?"` or a negated class `"[^"]*"`. |
| T17 | Truthiness | `if (value)` means "value provided" | 0, "", [], false are legitimate values that fail the check. Compare to null/undefined/None explicitly. |
| T18 | Closure in loop | Each callback sees its own loop value | Late binding: all see the final value (Python; JS `var`). Bind per-iteration: default arg / `let`. |
| T19 | Mutable default arg | `def f(items=[])` gives a fresh list per call | One shared list across all calls. Use `None` sentinel and create inside. |
| T20 | String + number | `"total: " + 1 + 2` is "total: 3" | Left-to-right concat → "total: 12". Compute first, then format. |
| T21 | Slice end | `s[2:5]` includes index 5 | End-exclusive: indices 2,3,4. Off-by-one lives here, both directions. |
| T22 | JSON keys | Round-tripping a dict keyed by ints | JSON keys are strings: `{1: "a"}` returns as `{"1": "a"}`. Convert on load. |
| T23 | Path join | `join(base, user_path)` stays under base | Python `os.path.join` and Node `path.resolve` discard `base` on absolute input; Node `path.join` concatenates instead — but `../` segments escape `base` in all of them. Normalize + verify the result is under `base` before file access. |
| T24 | Shell quoting | Interpolating a filename into a command | Spaces/globs/`;` split or execute. Quote the variable, or pass argv arrays instead of strings. |
| T25 | Array holes | `Array(3).map(f)` runs f three times | Holes are skipped; result is still empty. Use `Array.from({length: 3}, f)`. |
| T26 | String replace scope | `s.replace(a, b)` replaces all occurrences | JS replaces only the FIRST match of a string pattern (Python/Java replace all). Use `replaceAll` or a `/g` regex. |
| T27 | Mutate while iterating | Removing items inside `for x in items:` visits every item | Python skips elements after a removal; Java throws ConcurrentModificationException. Iterate a copy or build a new collection. |
| T28 | Default text encoding | `open(path).read()` decodes UTF-8 everywhere | Python uses the locale encoding (cp1252 on Windows) → mojibake or UnicodeDecodeError on some machines only. Always pass `encoding="utf-8"`. |
