# Story 025: Integration, entfernte Kennung in Zustand und Kommando

> **Epic**: Weltdaten
> **Status**: Complete
> **Layer**: Foundation
> **Type**: Integration
> **Estimate**: S
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-14

## Context

**GDD**: `design/gdd/weltdaten.md`
**Requirement**: `TR-weltdaten-012`, `TR-weltdaten-003`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0004: Regeldaten, Weltdaten und Datenformat; ADR-0002: Spielstand und Speicher-Port
**ADR Decision Summary**: Fachsysteme prüfen Kennungen in ihren Migrationen und bei Kommandos über `hat_kennung` (ADR-0002, Schritte 5 und 11). Eine entfernte Kennung im Zustand ergibt „Migration gescheitert“ ohne Teil-Laden; im geloggten Kommando wird das Kommando verworfen und sein Eingriff lautet „nicht ermittelt (Regeländerung)“.
**ADR Version**: 2026-11-23 (ADR-0004); ADR-0002 `Last Verified` 2026-12-12

**Engine**: Godot 4.7.2 | **Risk**: MEDIUM
**Engine Notes**: Headless mit Fake-Uhr; kein Browser nötig.

**Control Manifest Rules (this layer)**:
- Required: Kennungen werden beim Laden über `hat_kennung` geprüft; Einträge werden nur ergänzt, nie wiederverwendet.
- Forbidden: Teil-Laden bei gescheiterter Migration; Veränderung beider Spielstandplätze.
- Guardrail: Fixtures `R2o` (Hafen 4 mit drei Distanzen entfernt) und `SZ_M` liegen in `tests/fixtures/weltdaten/`.

---

## Acceptance Criteria

*Aus GDD `design/gdd/weltdaten.md` (AC-25, AC-29):*

- [x] Ein Stand aus `SZ_M`, dessen `kennung_test` Hafen 4 hält, geladen mit `R2o` ohne Migration, endet im Fall „Migration gescheitert“ mit Export; beide Plätze bleiben bytegleich.
- [x] Ein Journal-Eintrag aus `SZ_M` mit einem Kommando auf Hafen 4, geladen mit `R2o` und einer Migration für den Zustand, wird beim Nachholen verworfen; E bleibt unverändert, und der Eingriff lautet „nicht ermittelt (Regeländerung)“.

---

## Implementation Notes

*Aus ADR-0004 Abschnitt 4 und GDD Edge Cases („Spielstände und neue Versionen“):*

Beide Fälle nutzen die Testsysteme aus Story 024. Die Fachsystem-seitige Prüfung leisten die Epics der jeweiligen Systeme; diese Story prüft den Vertrag am Testsystem `kennung_test`.

---

## Out of Scope

- Migrationen echter Fachsysteme.

---

## Files

- `tests/fixtures/weltdaten/regeldaten_varianten.gd`
- `tests/integration/weltdaten/weltdaten_entfernte_kennung_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/weltdaten/weltdaten_entfernte_kennung_test.gd` OR playtest doc

**Status**: [x] Created, 5 Tests grün (einzeln gelaufen). Story bleibt In Progress: /story-done und Gesamtsuite nicht gelaufen.

---

## Dependencies

- Depends on: `production/epics/weltdaten/story-007-welt-leser.md`, `production/epics/weltdaten/story-024-integration-regeldatenwechsel.md`, `production/epics/spielstand/story-014-abschnittsmigration.md`, `production/epics/spielstand/story-016-export-lwex.md`, `production/epics/simulationskern/story-030-laden-und-journal-wiedergabe.md`, `production/epics/simulationskern/story-032-laden-scheitert-ganz.md`, `production/epics/simulationskern/story-041-regeldaten-aenderung-beim-laden.md` (Abschnittsmigration, Export `LWEX`, Journal-Wiedergabe, Laden scheitert ganz, Eingriff „nicht ermittelt (Regeländerung)“)
- Unlocks: None
- Vermerk 2026-12-14 (technical-director): Status von Blocked auf Ready; offen bleibt nur die Kante auf Story 024 (Testsysteme `leser_test`, `kennung_test`, Fixture `SZ_M`). Gegen den Text geprüft: AC 1 braucht Migration und das ganze Scheitern mit Export (spielstand/014, 016, Kern 032), AC 2 die Journal-Wiedergabe (Kern 030). Der Eingriff „nicht ermittelt (Regeländerung)“ steht in Kern-Story 041, darum ist sie zusätzlich zur Freigabe-Liste eingetragen.

## Completion Notes (2026-12-14, Bahn T)

- AC-25: `test_entfernte_kennung_im_zustand_ohne_migration_endet_in_migration_gescheitert_mit_export` (echte Pipeline, Fake-Adapter, Spielstand, Kern, `SpielstandExport`). Gegenprobe mit `R2h`.
- AC-29: `test_kommando_auf_entfernten_hafen_wird_beim_nachholen_verworfen`, Gegenprobe mit `R2h`.
- Entscheidung: "ohne Migration" als Migration 1 nach 2 des Abschnitts `schiffe`, die entfernte Häfen nicht abbildet (Testklasse `KennungAbschnitt`). Ohne Versionssprung lehnt erst der Kern ab (`abschnitt_unlesbar`, Zusatztest), nicht Schritt 5.
- Befund: Die Pipeline schreibt beim Beanspruchen eine Generation; "bytegleich" gilt für Plätze A und B, die Schreibzahl wird nach der Pipeline verglichen.
- Befund an Bahn K: AC-29 hängt nicht an der neuen `KontrollVerwaltung`.
- Offen: Review/story-done, Gesamtsuite.
