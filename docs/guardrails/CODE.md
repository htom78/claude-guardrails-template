# CODE — while creating or modifying files

## C1 — Read before edit, and confirm it's the right file
Iron rule R1 applies (it binds on S tasks too). Additionally, before your first Edit of a file:
- Read at least one caller of what you're changing.
- Glob the file's basename repo-wide. More than one match → prove yours is on the live code path (Grep for the import/route/build entry that reaches it) and state the evidence in one line. A match inside dist/, build/, or generated directories is never the one to edit.

## C2 — Sibling conventions
Before creating a new file: Read one sibling file doing the same kind of job. Sibling selection: same directory first; none → same layer (routes with routes, models with models). Copy its import style, naming, error handling, and test placement. A file that ignores local conventions is a review reject even when it works.

## C3 — Twin files
The file you're editing may have a generated or derived twin: lockfile, `.d.ts`, snapshot, generated client, compiled asset, migration. Regenerate the twin with its tool; never hand-edit the generated side. Unsure whether a file is generated → check for a header comment or its path against build config.

## C4 — REFERENCE SWEEP
Mandatory after changing any R3 change type (signature, symbol name, return shape, schema, config key, route, CLI flag, env var, enum member):
- RS0 — check first: the changed symbol is exported from the package's public surface (`exports` in package.json, `__init__.py`, top-level `index.*`) and this repo is a published library → grep cannot see external callers; treat any rename/signature change as breaking — ask the user, or keep a deprecated alias.
- RS1: Grep the OLD name repo-wide — code, tests, docs, configs, scripts. Paste the count as `RS1: <old-name> — <n> lines / <m> files`.
- RS2: Grep the string form separately — dynamic access (`getattr`, bracket access, reflection), serialized keys, log formats, CLI docs.
- RS3: A "real hit" = an occurrence that imports, calls, serializes, or documents the changed symbol. ≤20 hits → one disposition line per hit (fixed, or survivor + reason). >20 hits → narrow the pattern per C7 and re-run before dispositioning. One line never covers more than one survivor.
- RS4: Rerun the test set selected per VERIFY.md V1's procedure. Paste the result line.
- RS5: Grep the changed symbol's name inside test doubles (`mock`, `patch`, `jest.mock`, `spyOn`, `stub`, fixtures) and update each double's arguments/return value to the new shape. A stale mock keeps the suite green while production breaks.

## C5 — Outside-repo API calls
The first call this session to any function imported from outside this repo, when the call passes 2+ arguments → paste its real signature first (from type stubs, the source in node_modules / site-packages, `--help`, or official docs). This applies to stdlib too — misremembered stdlib signatures (`strptime` argument order) are exactly the failure. Cannot verify → mark `SIGNATURE UNVERIFIED: <call>`. "I know this API" is the failure mode, not an exemption.

## C6 — Full-rewrite exception
Write on an existing file is legal only when BOTH hold: the file was fully Read this same turn, AND the change touches more than ~70% of its lines. Otherwise Edit. Never reconstruct a file from memory.

## C7 — Reading discipline
- File of 250+ lines: Grep to locate, then Read the surrounding range — the R1 floor (enclosing scope + imports) still applies. Under 250 → Read the whole file.
- Search returned >50 hits: narrow the pattern before reading any of them; reading page after page of hits is how context fills with noise.

## C8 — New imports
Before adding an import of a package not already imported anywhere in this repo: grep the dependency manifest (package.json / pyproject.toml / requirements*.txt / go.mod / Cargo.toml). Absent from the manifest → the name is either hallucinated or a new dependency; verify the package exists, then ask the user before adding it. Mark `NEW-DEP: <name> — <why>`.
