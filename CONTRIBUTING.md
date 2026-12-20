# Contributing to Ocean Trade Dominion

Ocean Trade Dominion is a solo hobby project in early development. Feedback,
bug reports and ideas are welcome. Code contributions are possible, but please
talk to me first: the game follows a detailed design, and changes that do not
fit it cannot be merged.

## How to Help

- **Bug reports** — something in the game or the tests is broken: open an
  [issue](https://github.com/ToniTornadoDE/Ocean-Trade-Dominion-2/issues)
- **Ideas and feedback** — open an issue and describe what you would like and why
- **Pull requests** — open an issue first and wait for an answer before you
  start. Small fixes (typos, broken links) can go straight to a PR.

Security problems do not belong in public issues: see [`SECURITY.md`](SECURITY.md).

## Before You Write Code

- The design documents in `design/gdd/` and the architecture decisions in
  `docs/architecture/` are binding. They are written in German.
- Work is planned as stories in `production/epics/`. A PR should implement one
  story or fix one bug.

## Technical Rules

**Engine and language**
- Godot 4.7.2, GDScript with static typing
- Classes `PascalCase`, variables and functions `snake_case`, constants
  `SCREAMING_SNAKE`, signals in past tense
- Game code lives in `src/`, tests in `tests/unit/` and `tests/integration/`
- Public functions get doc comments
- Gameplay values come from data files, not from constants in the code

**Tests**
- New logic comes with unit tests (GdUnit4); tests are deterministic and
  independent of each other
- Test names follow `test_[scenario]_[expected]`
- All tests must pass:

  ```bash
  tools/ci/run-tests.sh /path/to/Godot_v4.7.2-stable_linux.x86_64
  ```

- Changes the player can see need a screenshot in the PR

**Third-party material**
- Only free material under an MIT-compatible license: MIT, BSD, ISC, Zlib,
  Apache-2.0, CC0, CC-BY, OFL (fonts). No GPL, LGPL, AGPL, CC-BY-SA, NC, ND or
  material without a clear license.
- Keep the license text and add an entry (source, license) to
  [`THIRD_PARTY_NOTICES.md`](THIRD_PARTY_NOTICES.md)

## Commit Format

Use [Conventional Commits](https://www.conventionalcommits.org/) and name the
story or design document in the body:

```
feat: add the world cargo split per port and destination

Story: fracht/032
```

Types: `feat`, `fix`, `docs`, `chore`, `refactor`, `test`

## PR Process

- CI runs all tests on every PR; a red run is not merged
- Reviews happen when I find the time — this is a solo project
- If your PR sits open for a few weeks, a nudge comment is fine

## AI-Assisted Development

The game is developed with [Claude Code](https://claude.com/claude-code). The
agents, skills, hooks and rules in `.claude/` come from the template
[Claude Code Game Studios](https://github.com/Donchitos/Claude-Code-Game-Studios)
and are adapted for this project. You do not need Claude Code to contribute.
Improvements to the template itself belong in the template's repository.

## License

By contributing you agree that your contribution is published under the
project's [MIT license](LICENSE).
