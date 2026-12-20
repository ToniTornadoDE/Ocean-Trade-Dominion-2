# Ocean Trade Dominion

A shipping-company builder for the smartphone. Under your own flag you spread a
self-running network of liner routes across the oceans and improve it at its hot
spots, in short visits, while your ships are at sea for real hours.

- **Genre:** economic and logistics builder, asynchronous
- **Platform:** web app in the mobile browser and as a home-screen app, portrait only
- **Mode:** single player against an AI shipping company
- **Engine:** Godot 4.7.2, GDScript

> **Status:** in development, not playable yet. The simulation and its game
> systems (routes, cargo, ships, economy, events, saving) are built and tested.
> The AI shipping company is in progress; the map and the decision screens are
> still to come.

## Getting started

### Prerequisites

- [Godot 4.7.2](https://godotengine.org/download/archive/4.7.2-stable/) (standard build, not .NET)
- Git

### Open the project

```bash
git clone https://github.com/ToniTornadoDE/Ocean-Trade-Dominion-2.git
cd Ocean-Trade-Dominion-2
```

Open `project.godot` in Godot 4.7.2. The main scene is `src/host/host.tscn`.

### Run the tests

```bash
tools/ci/run-tests.sh /path/to/Godot_v4.7.2-stable_linux.x86_64
```

The tests use [GdUnit4](https://github.com/MikeSchulze/gdUnit4), bundled in
`addons/gdUnit4/`. The same script runs in CI on every push to `main`
(`.github/workflows/tests.yml`). Details: [`tests/README.md`](tests/README.md).

## Project layout

| Path | Content |
|---|---|
| `src/` | Game code (GDScript) |
| `tests/` | Unit, integration and web tests |
| `design/` | Game concept and design documents (German) |
| `docs/architecture/` | Architecture decisions (ADRs) |
| `production/` | Epics, stories, sprints |
| `tools/` | CI, build and data tools |
| `.claude/` | AI-assisted development workflow (see below) |

## How it is made

This game is developed with AI assistance in
[Claude Code](https://claude.com/claude-code), using the agents, skills and
rules in `.claude/`. They come from the template
[Claude Code Game Studios](https://github.com/Donchitos/Claude-Code-Game-Studios)
by Donchitos (MIT), adapted for this project.

## Contributing and feedback

Questions and bug reports: [Issues](https://github.com/ToniTornadoDE/Ocean-Trade-Dominion-2/issues).
Security problems: see [`SECURITY.md`](SECURITY.md).

## License

MIT, see [`LICENSE`](LICENSE). Third-party material and its licenses are listed
in [`THIRD_PARTY_NOTICES.md`](THIRD_PARTY_NOTICES.md).
