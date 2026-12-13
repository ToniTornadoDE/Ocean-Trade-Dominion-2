# Story 006: Schema der Regeldaten und Trennung von Darstellungsdaten

> **Epic**: Weltdaten
> **Status**: Complete
> **Layer**: Foundation
> **Type**: Logic
> **Estimate**: S
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-13

## Context

**GDD**: `design/gdd/weltdaten.md`
**Requirement**: `TR-weltdaten-001`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0004: Regeldaten, Weltdaten und Datenformat
**ADR Decision Summary**: Regeldaten (Klasse A) und Darstellungsdaten liegen in getrennten Dateien; nur Regeldaten gehen in Abdruck und `regeldaten_version` ein. Die Feldtabelle des GDD ist das Schema.
**ADR Version**: 2026-11-23

**Engine**: Godot 4.7.2 | **Risk**: MEDIUM
**Engine Notes**: Keine post-cutoff APIs; reine Datenstruktur.

**Control Manifest Rules (this layer)**:
- Required: Drei Datenklassen in getrennten Dateien; Namen nur als `name_key`; Einordnung neuer Werte als Klasse A oder B beim Anlegen.
- Forbidden: Besitz-, Wegpunkt- und Kartenfelder in den Regeldaten; Darstellungsdaten in Abdruck, Version oder Prüfsumme.
- Guardrail: Das Schema ist die einzige Quelle für die Feldliste; Lader und Bauwerkzeug lesen es, keiner dupliziert sie.

---

## Acceptance Criteria

*Aus GDD `design/gdd/weltdaten.md` (Regeln 1 und 15, AC-20):*

- [x] Die Feldliste des Schemas entspricht genau den Zeilen der Art Regeldaten und Kopf aus der Feldtabelle: Welt (`regeldaten_version`, `abdruck`), Region (`id`, `name_key`), Hafen (`id`, `name_key`, `region_id`, `start_kais`), Distanz (`hafen_a`, `hafen_b`, `distanz`), Schiffsklasse (`id`, `name_key`, `kapazitaet`, `geschwindigkeit`, `kaufpreis`, `betriebskosten_tag`).
- [x] Das Schema enthält kein Besitz-, Wegpunkt- oder Kartenfeld und kein Feld der Art Darstellung (`karte_x`, `karte_y`, `namen_seite`, `boegen`, Küstenlinien).
- [x] Das Schema führt je Zahlenfeld Einheit, `skala` und Bereich aus der Tabelle Wertebereiche (`distanz` 30 bis 1000, `kapazitaet` 20 bis 2000, `geschwindigkeit` 300 bis 3000, `start_kais` 1 bis 4); `kaufpreis` und `betriebskosten_tag` tragen den Bereich als „von Wirtschaft und Abrechnung festgelegt“ ohne Zahl.

---

## Implementation Notes

*Aus ADR-0004 Abschnitt 1, GDD Feldtabelle und Wertebereiche:*

Das Schema liegt als Konstantenobjekt `src/welt/welt_schema.gd` (Daten, keine Logik). Die Bereiche sind Daten und stehen nicht als Zahlen im Prüfcode verstreut. Die Bereiche von Geld-Feldern fehlen bewusst (GDD Edge Case: leere Felder machen die Regeldaten ungültig, das prüft Story 008 als `feld_fehlt`).

---

## Out of Scope

- Story 008 bis 010: Prüfung der Felder gegen das Schema.
- Story 012: Schema der Darstellungsdaten.

---

## Files

- `src/welt/welt_schema.gd`
- `tests/unit/weltdaten/weltdaten_schema_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/weltdaten/weltdaten_schema_test.gd` — must exist and pass

**Status**: [x] Created, 6 Tests grün

---

## Dependencies

- Depends on: None
- Unlocks: `production/epics/weltdaten/story-007-welt-leser.md`, `production/epics/weltdaten/story-008-lader-pflichtfelder-und-abdruck.md`

## Completion Notes
**Completed**: 2026-12-13
**Criteria**: 3/3 passing (AC 1: test_eintraege_entsprechen_der_feldtabelle, test_feldliste_je_eintrag_genau; AC 2: test_keine_verbotenen_felder; AC 3: test_zahlenbereiche_aus_der_tabelle, test_geldfelder_ohne_zahl_mit_verweis_auf_wirtschaft, test_bereiche_sind_stimmig)
**Deviations**: None. Advisory: Tests und Code entstanden im selben Schritt, kein sichtbarer Rot-Lauf. Die Felder `ART`/`EINHEIT` usw. sind Schlüsselkonstanten; Story weltdaten/002 liest `WeltSchema.EINTRAEGE` schon, Änderungen an der Form brechen deren Test.
**Test Evidence**: tests/unit/weltdaten/weltdaten_schema_test.gd (6 Tests; Suite 2026-12-13: Exit 0, 363 Tests, 0 Fehler)
**Reviewed by**: lead-programmer (`/code-review` nach SKILL.md: APPROVED; `/story-done`: COMPLETE WITH NOTES)

## Calls beyond the design
- Felddefinition als Dictionary mit Schlüsselkonstanten (`ART`, `EINHEIT`, `SKALA`, `MIN`, `MAX`, `FESTGELEGT_VON`) in `src/welt/welt_schema.gd` · kept 2026-12-13
- `welt.regeldaten_version` mit `skala` 1, Geldfelder ganz ohne `skala`/`min`/`max`, dafür `festgelegt_von = wirtschaft_abrechnung` · kept 2026-12-13
