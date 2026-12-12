# Story 005: Verifikation im Web-Export (Chromium, Exportfilter)

> **Epic**: Weltdaten
> **Status**: Ready
> **Layer**: Foundation
> **Type**: Integration
> **Estimate**: S
> **Manifest Version**: 2026-12-12
> **Last Updated**: —

## Context

**GDD**: `design/gdd/weltdaten.md`
**Requirement**: `TR-weltdaten-007`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0004: Regeldaten, Weltdaten und Datenformat
**ADR Decision Summary**: Der Abdruck muss im Web, in Chromium und headless für dieselben Bytes gleich sein, und die Dateien unter `assets/data/` müssen ohne Import-Umwandlung im Export landen (Exportfilter für `*.json`).
**ADR Version**: 2026-11-23

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Web-Export mit `thread_support=false`, Renderer Compatibility. Der Testbuild-Preset mit Feature-Tag `testbau` besteht (Commit e1cea49f, Befund R3). Browserprüfung läuft mit dem Playwright-Plugin (`playwright@claude-plugins-official`), nicht mit dem eingebauten Browser.

**Control Manifest Rules (this layer)**:
- Required: Drei Datenklassen in getrennten Dateien unter `assets/data/`; Abdruck-Verfahren wie in Story 003.
- Forbidden: Import-Umwandlung der JSON-Dateien; `tools/` im Export.
- Guardrail: Ein Abdruck, der im Browser vom headless-Wert abweicht, ist ein Release-Blocker für die Datenschicht.

---

## Acceptance Criteria

*Aus ADR-0004 Engine Compatibility, Verification Required (2) und (3):*

- [ ] Im Testbuild (Preset `testbau`) im Chromium gibt die Testgerüst-Szene für die feste Eingabe aus Story 004 denselben Abdruck aus wie der headless-Referenzwert.
- [ ] Eine Beispieldatei unter `assets/data/` liegt im Web-Export byte-gleich vor (Größe und Hash der Datei im Paket gleich der Quelle) und ohne `.import`-Umwandlung.
- [ ] Je Lauf gibt es einen retained Beleg (Konsolenprotokoll mit den zwei Vergleichswerten) in `production/qa/evidence/`.

---

## Implementation Notes

*Aus ADR-0004 Engine Compatibility und Abschnitt 9:*

Exportfilter für `*.json` im Web-Preset prüfen und setzen, falls er fehlt; die Preset-Datei gehört dem Host-Epic, eine Änderung stimmt der Entwickler mit dessen Stories ab. Playwright liest die Ausgabe der Testgerüst-Szene aus der Konsole.

---

## Out of Scope

- Story 004: headless-Teil der Verifikation.
- Echtes Gerät (iPhone, Safari): Messung gehört zum Host-Epic und zu Story 011 nur als Hinweis.

---

## Files

- `tests/integration/weltdaten/weltdaten_web_verifikation_test.gd`
- `tests/web/weltdaten_verifikation.spec.ts` (Pfad folgt dem Testgerüst des Host-Epics)
- `production/qa/evidence/weltdaten-web-verifikation.md`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/weltdaten/weltdaten_web_verifikation_test.gd` OR playtest doc (hier: Beleg unter `production/qa/evidence/`)

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/weltdaten/story-004-verifikation-json-und-hash-headless.md`
- Unlocks: None
