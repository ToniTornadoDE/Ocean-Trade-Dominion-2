# Security Policy

## Supported Versions

Only the current `main` branch is supported. There are no releases yet.

## Reporting a Vulnerability

**Do not report security vulnerabilities through public GitHub issues.**

Use GitHub's private vulnerability reporting instead:

**[Report a vulnerability →](https://github.com/ToniTornadoDE/Ocean-Trade-Dominion-2/security/advisories/new)**

Please include:
- what is affected and how
- steps to reproduce
- possible impact

This is a solo hobby project. I read reports as soon as I can and keep you
informed, but I cannot promise fixed response times.

## What Is In Scope

- The game code in `src/` and its web build: save data, data from the browser,
  anything that runs code or leaks data on a player's device
- The hooks, skills and agents in `.claude/` that run on a developer's machine:
  undisclosed shell commands, network calls, or reading secrets

### Out of Scope

- Claude or the Claude Code CLI itself (report to [Anthropic](https://www.anthropic.com/security))
- Godot itself (report to the [Godot project](https://github.com/godotengine/godot/security))
- Theoretical issues with no realistic attack path
- Issues that need physical access to the device

Reporters are credited in the changelog unless they prefer to stay anonymous.
