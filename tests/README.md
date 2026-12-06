# Test Infrastructure

**Engine**: Godot 4.7.2 (GDScript)
**Test Framework**: GdUnit4 6.2.3 (`addons/gdUnit4/`, enabled in `project.godot`)
**CI**: `.github/workflows/tests.yml`
**Setup date**: 2026-12-06
**Decision record**: `docs/architecture/adr-0008-test-und-messinfrastruktur.md`

## Directory Layout

```
tests/
  unit/           # Isolated unit tests (formulas, state machines, logic)
  integration/    # Cross-system and save/load tests
  smoke/          # Critical path test list for /smoke-check gate
```

ADR-0008 adds, once they are needed:

```
tests/
  fixtures/<system>/   # Constant files and factory functions (e.g. SZ)
  support/             # Shared fakes and helpers; no test cases, never loaded by src/
  integration/web/     # Browser and golden-run checks
```

```
production/qa/
  evidence/       # Screenshot logs and manual test sign-off records
```

> **Manual evidence lives under `production/qa/evidence/`, not `tests/`** — that
> is where every consumer reads it.

## Running Tests

```bash
tools/ci/run-tests.sh
```

The script uses `.godot-sdk/Godot_v4.7.2-stable_linux.x86_64` (or `$GODOT`, or a
path given as first argument) and runs, in this order:

```bash
godot --headless --path . --import
godot --headless -s -d --remote-debug tcp://127.0.0.1:0 res://addons/gdUnit4/bin/GdUnitCmdTool.gd -a res://tests --ignoreHeadlessMode
```

Import first: a fresh clone has no `.godot/` class cache, and the runner then
fails to load (exit 1) before any test runs.

Exit codes: **0** all passed, **100** a test failed, **101** a test leaked
nodes, **105** a script does not parse. CI treats every non-zero code as a
failure, 101 included (ADR-0008). `--remote-debug tcp://127.0.0.1:0` keeps a
script error from stopping at a `debug>` prompt; it prints two expected
`ERROR:` lines about the remote port. A run that prints `No test cases found`
exits 0 in gdUnit4; `run-tests.sh` turns it into exit **3**, because an empty run is not a pass.

Reports are written to `reports/` (gitignored).

## Installing / Updating GdUnit4

GdUnit4 is committed under `addons/gdUnit4/` (folder name with a capital U).
To update: take `addons/gdUnit4/` from the source archive of the matching tag
at https://github.com/godot-gdunit-labs/gdUnit4/releases, replace the folder,
run `tools/ci/run-tests.sh`, and record the version here and in ADR-0008.

## Test Naming

- File `[system]_[feature]_test.gd`, function `test_[scenario]_[expected]()`
  — `simulationskern_pruefsumme_test.gd` → `test_umgekehrte_einfuegefolge_liefert_gleiche_pruefsumme()`
- Every test shows Arrange, Act and Assert. Nodes are freed with `auto_free(...)`.
- Unit tests touch no file system, network, `Time` or `OS`; clock, slice budget,
  visibility and storage are fakes (ADR-0008, section 3).

## Story Type → Test Evidence

| Story Type | Required Evidence | Location |
|---|---|---|
| Logic | Automated unit test — must pass | `tests/unit/[system]/` |
| Integration | Integration test OR playtest doc | `tests/integration/[system]/` |
| Visual/Feel | Screenshot + lead sign-off | `production/qa/evidence/` |
| UI | Retained screenshot of each screen touched | `production/qa/evidence/` |
| Config/Data | Smoke check pass | `production/qa/smoke-*.md` |

## CI

Tests run automatically on every push to `main` and on every pull request.
The workflow downloads Godot 4.7.2 (SHA-512 checked) and runs
`tools/ci/run-tests.sh`. A failed test suite blocks merging.
