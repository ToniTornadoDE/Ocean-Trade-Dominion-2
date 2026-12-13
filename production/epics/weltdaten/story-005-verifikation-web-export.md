# Story 005: Verifikation im Web-Export (Chromium, Exportfilter)

> **Epic**: Weltdaten
> **Status**: Complete
> **Layer**: Foundation
> **Type**: Integration
> **Estimate**: S
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-13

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

- [x] Im Testbuild (Preset `testbau`) im Chromium gibt die Testgerüst-Szene für die feste Eingabe aus Story 004 denselben Abdruck aus wie der headless-Referenzwert.
- [x] Eine Beispieldatei unter `assets/data/` liegt im Web-Export byte-gleich vor (Größe und Hash der Datei im Paket gleich der Quelle) und ohne `.import`-Umwandlung.
- [x] Je Lauf gibt es einen retained Beleg (Konsolenprotokoll mit den zwei Vergleichswerten) in `production/qa/evidence/`.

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
- `tests/web/weltdaten_verifikation.gd`, `tests/web/weltdaten_verifikation.tscn` (statt `.spec.ts`: das Testgerüst des Host-Epics ist eine Godot-Szene mit Weiche `?szene=...`, gesteuert über das Playwright-Plugin)
- `tests/web/testgeruest_web.gd` (nur Weiche `?szene=weltdaten`)
- `production/qa/evidence/weltdaten-web-verifikation.md`
- `production/qa/evidence/story-005-verifikation-web-export/` (`01-chromium.png`, `konsole-chromium.txt`, `stamp.txt`)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/weltdaten/weltdaten_web_verifikation_test.gd` OR playtest doc (hier: Beleg unter `production/qa/evidence/`)

**Status**: [x] Created: `tests/integration/weltdaten/weltdaten_web_verifikation_test.gd` (7 Tests grün), Beleg `production/qa/evidence/weltdaten-web-verifikation.md`

---

## Dependencies

- Depends on: `production/epics/weltdaten/story-004-verifikation-json-und-hash-headless.md`
- Unlocks: None

## Completion Notes
**Completed**: 2026-12-13
**Criteria**: 3/3 passing (keine zurückgestellt)
**Deviations**: Keine gegen ADR-0004. Statt `tests/web/weltdaten_verifikation.spec.ts` gibt es die Prüfszene `tests/web/weltdaten_verifikation.gd/.tscn`: Das Projekt hat kein `package.json` und keine `@playwright/test`-Suite. Die Story lässt den Pfad dem Testgerüst des Host-Epics folgen, und das ist eine Godot-Szene mit Weiche, gesteuert über das Playwright-Plugin.
**Test Evidence**: `tests/integration/weltdaten/weltdaten_web_verifikation_test.gd` (7 Tests grün); Chromium-Beleg `production/qa/evidence/weltdaten-web-verifikation.md` mit `story-005-verifikation-web-export/01-chromium.png`, `konsole-chromium.txt`, `stamp.txt`. Browser-Abdruck `add818d2…eb1b` gleich headless-Referenz; Paketdatei 726 Byte, SHA-256 `69640876…fdfb`, gleich der Quelle; keine `.import`-Datei. Gesamtsuite `bash tools/ci/run-tests.sh`: Exit 0, 886 Tests.
**Reviewed by**: /code-review (Kernphasen, selbst ausgeführt, ohne separaten Engine-Helfer): APPROVED WITH SUGGESTIONS
**Offene Hinweise**: Vorschlag aus dem Review: in `WeltdatenVerifikation.sha256` den Rückgabewert von `HashingContext.start` prüfen (nur Fehlerpfad, nach dem Browserlauf nicht mehr geändert). `EPIC.md` und `production/sprint-status.yaml` nicht aktualisiert, das übernimmt der Koordinator.

## Calls beyond the design
- Exportfilter: kein eigener `*.json`-Filter, das Preset Testbau bleibt unverändert. `all_resources` exportiert die JSON schon roh ohne `.import` (Probe-Export und Chromium-Lauf). Beleg `production/qa/evidence/weltdaten-web-verifikation.md` · kept 2026-12-13
- Beispieldatei `assets/data/spielstand/spielstand_werte.json` (einzige Datei unter `assets/data/`). Ihr Hash steht nicht im Test, weil sie dem Spielstand-Epic gehört; Quelle und Paket werden je Lauf verglichen · kept 2026-12-13

### Review 2026-12-13 (unabhängig, lead-programmer)

Urteil APPROVED WITH SUGGESTIONS, story-done COMPLETE; Status bleibt Complete. Kein blockierender Befund. Offen, gesammelt für den nächsten Chromium-Lauf (jede Änderung an `tests/web/weltdaten_verifikation.gd` macht den bestehenden Beleg ungültig):

- Die Rückgabewerte von `HashingContext.start` und `update` in `sha256()` werden nicht geprüft; ein leerer Hash würde nicht als Befund gemeldet.
- Der Quell-Hash der Beispieldatei steht nur im Beleg, nicht im Konsolenprotokoll; das Urteil `BESTANDEN` hängt nicht vom Hash ab. Empfehlung: optionaler Sollwert in `messen()`, dazu Export-Datum oder PCK-Hash im Stamp.
- Die lokale Variable `zeilen` in `_ready()` verdeckt die gleichnamige Funktion.
