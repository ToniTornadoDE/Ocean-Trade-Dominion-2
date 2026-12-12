# Story 023: Integration, ungültige Regeldaten stoppen den Start

> **Epic**: Weltdaten
> **Status**: Blocked — BLOCKED: braucht den Host (Spielstart, Fehlermeldung, Export) und den Spielstand (zwei Plätze); deren Stories sind noch nicht angelegt und gebaut
> **Layer**: Foundation
> **Type**: Integration
> **Estimate**: S
> **Manifest Version**: 2026-12-12
> **Last Updated**: —

## Context

**GDD**: `design/gdd/weltdaten.md`
**Requirement**: `TR-weltdaten-006`, `TR-weltdaten-009`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0004: Regeldaten, Weltdaten und Datenformat; ADR-0002: Spielstand und Speicher-Port
**ADR Decision Summary**: Ein Verstoß in Klasse A bedeutet kein `Regeldaten`-Objekt, das Spiel startet nicht, beide Plätze bleiben bytegleich und der Export bleibt erreichbar. Darstellungsdaten blockieren nie. Im Laden von ADR-0002 steht die Regeldaten-Prüfung an erster Stelle.
**ADR Version**: 2026-11-23 (ADR-0004); ADR-0002 `Last Verified` 2026-12-12

**Engine**: Godot 4.7.2 | **Risk**: HIGH (Web, Persistenz)
**Engine Notes**: Läuft im Testbuild (Preset `testbau`); Browserprüfung mit dem Playwright-Plugin.

**Control Manifest Rules (this layer)**:
- Required: Feste Ladereihenfolge, Regeldaten zuerst; Export `LWEX` arbeitet auf den zuletzt bestätigten oder geladenen Bytes.
- Forbidden: Plätze verändern, wenn die Regeldaten ungültig sind.
- Guardrail: Die Meldung lautet wörtlich „Spieldaten beschädigt. Dein Spielstand ist unberührt. Hilft neu laden nicht, behebt es ein Update.“

---

## Acceptance Criteria

*Aus GDD `design/gdd/weltdaten.md` (AC-22, AC-27):*

- [ ] Mit Regeldaten, die einen Verstoß tragen, und zwei gefüllten Plätzen startet das Spiel nicht, zeigt die Meldung wörtlich, bietet den Export an, beide Plätze bleiben bytegleich, und das Protokoll enthält Art und Kennung.
- [ ] Bei fehlenden Darstellungsdaten oder einem fehlerhaften Bogen ist die Prüfsumme gleich wie mit Daten, der Leser liefert für das Paar eine leere Bogenliste, das Paar steht in `darstellungsfehler`, das Protokoll erhält einen Eintrag, und das Spiel startet.
- [ ] Ein Screenshot der Fehlermeldung ist unter `production/qa/evidence/` abgelegt (UI-Anteil).

---

## Implementation Notes

*Aus ADR-0004 Abschnitt 5 und Edge Cases im GDD:*

Der Test baut die Regeldaten-Dateien als Fixture mit einem Verstoß und lässt den Host-Start mit Platz-Fixtures laufen. Die Freigabe dieser Story hängt an den Stories des Host-Epics (Hauptschleife, Fehlerblatt) und des Spielstand-Epics (Plätze, Export); die Pfade sind nach deren Anlage hier einzutragen.

---

## Out of Scope

- Gestaltung der Fehlermeldung (Host-Epic).

---

## Files

- `tests/integration/weltdaten/weltdaten_ladefehler_start_test.gd`
- `production/qa/evidence/weltdaten-ladefehler-start.md`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/weltdaten/weltdaten_ladefehler_start_test.gd` OR playtest doc

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/weltdaten/story-010-lader-tabellen-und-reihenfolge.md`, `production/epics/weltdaten/story-012-darstellung-leser-fehlerpfad.md`; Stories aus `production/epics/host/` und `production/epics/spielstand/` (noch nicht angelegt)
- Unlocks: None
