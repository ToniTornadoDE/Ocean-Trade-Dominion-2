# Story 001: Spike-Aufbau — Rollback-Szene im Testbau und Versuchsprotokoll

> **Epic**: Spielstand
> **Status**: Complete
> **Layer**: Foundation
> **Type**: Integration
> **Estimate**: S (höchstens 4 h; Spike mit fester Zeitgrenze)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-13

## Context

**GDD**: `design/gdd/spielstand.md`
**Requirement**: `TR-spielstand-001` (Speicherweg IndexedDB; die Klausel „WebKit-Rollback-Test“ sichert diese Entscheidung ab)
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0002: Spielstand und Speicher-Port (Testskizze Abbruchtest am iPhone), daneben ADR-0003 §1 (Preset `testbau`)
**ADR Decision Summary**: Der Nutzer nimmt das Risiko „WebKit rollt abgebrochene Transaktionen vielleicht nicht vollständig zurück“ an, solange der Abbruchtest am iPhone läuft; scheitert er, wird ADR-0002 erneut geöffnet. Der Test läuft im Preset `testbau` mit einer Testgerüst-Szene unter `tests/web/`.
**ADR Version**: 2026-12-12

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Web-Export und `JavaScriptBridge` sind HIGH. Commit e1cea49f hat das Preset nur in den ADRs beschrieben: `export_presets.cfg` und `tests/web/` existieren noch nicht. Das Preset und die Platzhalter-Szene `tests/web/testgeruest_web.tscn` liefert Host-Story 002; diese Story baut darauf auf.

**Control Manifest Rules (Foundation)**:
- Required: Web-Testbauten laufen im dritten Web-Export-Preset mit Feature-Tag `testbau`; Hauptszene ist eine Testgerüst-Szene unter `tests/web/`, nicht `Host`; nur dieses Preset exportiert `tests/web/`.
- Forbidden: Plattformzugriff (`JavaScriptBridge`) im Spielstand nur im Adapter; für den Spike liegt das Brücken-Skript ausnahmsweise unter `tests/web/` und wird nicht ins Spiel übernommen.
- Guardrail: Auslieferung nur über HTTPS; Safari am iPhone nicht über Playwright-WebKit.

---

## Acceptance Criteria

*Quelle: ADR-0002, Testskizze Abbruchtest am iPhone (Aufbau); das GDD hat dafür kein eigenes Kriterium.*

- [x] Eine Rollback-Szene unter `tests/web/` startet im Preset `testbau` aus der Platzhalter-Szene (Host-Story 002) über einen Startparameter; das Preset selbst ändert diese Story nicht.
- [x] Der Export läuft mit den Web-Export-Templates von Godot 4.7.2 durch und lässt sich über HTTPS am iPhone öffnen; Chromium über das Playwright-Plugin lädt die Szene ohne Fehler (Screenshot als Beleg).
- [x] Die Szene öffnet eine eigene IndexedDB (nicht `/userfs`), legt einen alten Block mit gültiger Datenprüfsumme in Platz A ab und schickt ihr Versuchsprotokoll an einen Server, der es je Versuch in eine Datei schreibt; ein verlorener Zähler ist so von einem verlorenen Eintrag unterscheidbar.

---

## Implementation Notes

- Aufbau wie Spike 3 (`prototypes/simulationskern-spike3-2026-11-09/`); den Code dort als Vorlage lesen, nichts übernehmen, was nicht passt.
- Die Szene braucht für den Spike weder Kern noch `Spielstand`; sie ruft ein Mini-Brücken-Skript unter `tests/web/`.
- Die Platzhalter-Szene gehört dem Epic Host. Diese Story ändert dort höchstens den Einstieg (Startparameter); `/dev-story` stimmt das mit Host-Story 002 ab. Ist Host-Story 002 noch nicht gebaut, legt diese Story das Preset nicht selbst an: eine Preset-Änderung ist Build-Infrastruktur (`devops-engineer`), und die Story wartet dann.
- Der Server für das Versuchsprotokoll ist ein Hilfswerkzeug unter `tools/`; er schreibt nur Protokolldateien und liefert den Export über HTTPS aus.
- Der alte Block für Platz A ist ein Testblock mit gültiger Datenprüfsumme; die Prüfsumme rechnet das Testgerüst selbst, solange Story 008 nicht existiert.

---

## Out of Scope

- Das Preset `testbau` und die Platzhalter-Szene (Host-Story 002).
- Story 002: Fall A (ausdrücklicher Abbruch).
- Story 003: Fall B (harter Abbruch) und Auswertung.
- Die volle Testgerüst-Szene mit Kern und `KernEinstellungen.testbau = true` (Epic simulationskern und Epic host).

---

## Files

- `tests/web/testgeruest_rollback.tscn`
- `tests/web/testgeruest_rollback.gd`
- `tests/web/rollback_block.gd` (Prüfsumme, Testblock, Protokollzeile)
- `tests/web/rollback_bruecke.js`
- `tests/web/testgeruest_web.gd` (nur der Einstieg über den Startparameter)
- `tests/unit/spielstand/spielstand_rollback_aufbau_test.gd`
- `tools/versuchsprotokoll-server/server.py`
- `tools/versuchsprotokoll-server/README.md`
- `production/qa/evidence/spielstand-webkit-rollback-aufbau.md`

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: dokumentierter Lauf in `production/qa/evidence/spielstand-webkit-rollback-aufbau.md` mit Chromium-Screenshot; kein Unit-Test.

**Status**: [x] Vorhanden (Gerätelauf 2026-12-13)

---

## Dependencies

- Depends on: `production/epics/host/story-002-export-preset-testbau-testgeruest-szene.md` (Preset und Platzhalter-Szene, anderes Epic)
- Unlocks: `production/epics/spielstand/story-002-rollback-fall-a.md`, `production/epics/spielstand/story-003-rollback-fall-b-auswertung.md`

## Review-Stand 2026-12-13 (kein Abschluss)

**Code-Review**: APPROVED WITH SUGGESTIONS. **story-done**: NOT ASSESSED, Story bleibt In Progress.
**Belegt (Chromium)**: AC-1 (Szene startet über `?szene=rollback`), AC-3 (eigene IndexedDB, Block in Platz A, Protokolldatei je Versuch), vom AC-2 der Chromium-Teil (Screenshots `production/qa/evidence/story-001-testbau-aufbau/`, 2 Läufe OK).
**Offen, Gerätenachweis**: AC-2, Teil "über HTTPS am iPhone öffnen". Nicht mit Playwright ersetzbar. Eintrag im Beleg `spielstand-webkit-rollback-aufbau.md`, Abschnitt iPhone.
**Hinweise (advisory)**: `_aufbau()` in `testgeruest_rollback.gd` ist länger als 40 Zeilen; `fall_parameter` in `rollback_block.gd` hat Komplexität über 10. Beides bewusst hingenommen, Spike-Code nur unter `tests/web/`, wird nicht ins Spiel übernommen.

## Completion Notes

**Completed**: 2026-12-13
**Criteria**: 3/3 passing
Gerätelauf 2026-12-13 am iPhone (iOS 18.7, Safari 27.2) über HTTPS: 50 Öffnungen, Zähler lückenlos, Platz A immer gültig. Chromium-Beleg aus 2026-12-12 bleibt. Beleg: `production/qa/evidence/spielstand-webkit-rollback-aufbau.md`. Review-Hinweise (Methodenlänge `_aufbau`, Komplexität `fall_parameter`) bleiben offen, weil es Testgerüst-Code ist.
**Reviewed by**: Code-Review 2026-12-13 ohne unabhängigen Prüfer; Gerätenachweis vom Nutzer ausgeführt, vom Koordinator ausgewertet.
