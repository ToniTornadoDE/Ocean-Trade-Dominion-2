# Story 023: Integration, ungültige Regeldaten stoppen den Start

> **Epic**: Weltdaten
> **Status**: Complete
> **Layer**: Foundation
> **Type**: Integration
> **Estimate**: S
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-14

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

- [x] Mit Regeldaten, die einen Verstoß tragen, und zwei gefüllten Plätzen startet das Spiel nicht, zeigt die Meldung wörtlich, bietet den Export an, beide Plätze bleiben bytegleich, und das Protokoll enthält Art und Kennung.
- [x] Bei fehlenden Darstellungsdaten oder einem fehlerhaften Bogen ist die Prüfsumme gleich wie mit Daten, der Leser liefert für das Paar eine leere Bogenliste, das Paar steht in `darstellungsfehler`, das Protokoll erhält einen Eintrag, und das Spiel startet.
- Übertrag 2026-12-14 (kein AC dieser Story mehr): Der Screenshot der Fehlermeldung unter `production/qa/evidence/` (UI-Anteil) ist übertragen 2026-12-14 als AC-B1 an `production/epics/host/story-009-host-verdrahtung-kern.md`; diese Story prüft den Wortlaut der Meldung im Test, nicht ihr Aussehen.

---

## Implementation Notes

*Aus ADR-0004 Abschnitt 5 und Edge Cases im GDD:*

Der Test baut die Regeldaten-Dateien als Fixture mit einem Verstoß und lässt den Host-Start mit Platz-Fixtures laufen. Die Freigabe dieser Story hängt an den Stories des Host-Epics (Hauptschleife, Fehlerblatt) und des Spielstand-Epics (Plätze, Export); die Pfade stehen unter Dependencies (Stand 2026-12-14).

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

**Status**: [x] `tests/integration/weltdaten/weltdaten_ladefehler_start_test.gd` (4 Tests) und `production/qa/evidence/weltdaten-ladefehler-start.md`

---

## Dependencies

- Depends on: `production/epics/weltdaten/story-010-lader-tabellen-und-reihenfolge.md`, `production/epics/weltdaten/story-012-darstellung-leser-fehlerpfad.md`, `production/epics/host/story-008-host-knoten-hauptschleife.md`, `production/epics/host/story-009-host-verdrahtung-kern.md` (Hauptschleife, Verdrahtung mit Regeldaten zuerst), `production/epics/spielstand/story-010-ladepipeline-plaetze-lesen.md`, `production/epics/spielstand/story-012-platzschreiben.md`, `production/epics/spielstand/story-016-export-lwex.md` (zwei Plätze, Platzschreiben, Export), `production/epics/simulationskern/story-032-laden-scheitert-ganz.md`, `production/epics/simulationskern/story-046-kern-fehler-melden.md` (Laden scheitert ganz mit wörtlicher Meldung, Fehler melden)
- Unlocks: None
- Vermerk 2026-12-14 (technical-director): Status von Blocked auf Ready. Spielstand- und Kern-Voraussetzungen sind Complete; offen sind nur host/008 und host/009. Den Screenshot-AC (UI-Anteil) trägt host/009 als AC-B1, weil keine Host-Story die Startfehler-Meldung als Bildschirm baut (Übertrag wie bei Kern-Story 024 AC-31).

---

## Completion Notes

**Completed**: 2026-12-14
- AC-22: `test_verstoss_klasse_a_startet_nicht_meldet_wortlaut_und_laesst_plaetze_bytegleich` (plus Gegenprobe). AC-27: `test_fehlende_darstellung_...` und `test_fehlerhafter_bogen_...`.
- Eigene Entscheidungen: "Protokoll mit Art und Kennung" ist `Host.Ergebnis.verstoss` (der Host hat keine Protokollsenke). Die Plätze liegen im `FakeSpeicher`; weil seine Bytes kein gültiger Platz sind, prüft der Test den Rohexport `LWRO`. Der `LWEX`-Weg ist durch `weltdaten_entfernte_kennung_test.gd` belegt. Verstoß: Hafen 1 verweist auf Region 99 (Art `verweis`, Kennung `1`).
- Kein Screenshot (Übertrag an host/009 AC-B1, Einstieg-Epic).
- Offen: der Host protokolliert nicht selbst und baut das Laden der Plätze nicht (host/010, Einstieg).
