# Story 008: Lader Stufe 1 und Anfang Stufe 2 (Abdruck, leer, Felder, Zahlen)

> **Epic**: Weltdaten
> **Status**: Complete
> **Layer**: Foundation
> **Type**: Logic
> **Estimate**: S
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-13

## Context

**GDD**: `design/gdd/weltdaten.md`
**Requirement**: `TR-weltdaten-006`, `TR-weltdaten-007`, `TR-weltdaten-005`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0004: Regeldaten, Weltdaten und Datenformat (mit ADR-0002 für den Startabbruch)
**ADR Decision Summary**: Der Lader meldet jeweils den ersten Verstoß in fester Reihenfolge. Stufe 1 prüft den Abdruck je Abschnitt, Stufe 2 im Abschnitt `welt` zuerst `tabelle_leer`, `feld_fehlt`, `nicht_ganzzahlig`. Ein Verstoß liefert kein `Regeldaten`-Objekt. Der Lader nimmt die Dateiinhalte als Text.
**ADR Version**: 2026-11-23

**Engine**: Godot 4.7.2 | **Risk**: HIGH (JSON-Verhalten)
**Engine Notes**: Struktur über `JSON.parse_string`; Zahlen nur über `Ganzzahl.lesen` (Story 001), nie über das Float des JSON-Lesers.

**Control Manifest Rules (this layer)**:
- Required: Feste Prüfreihenfolge, erster Verstoß mit Stufe, Art, Abschnitt, Feld und Kennung; Lader nimmt Text, `FileAccess` ruft nur der Host.
- Forbidden: Klemmen oder Runden eines Werts; Dateizugriff im Lader.
- Guardrail: Verletzte Inhalte tragen im Test über `mit_abdruck(roh)` einen gültigen Abdruck, damit nicht allein der Abdruck prüft.

---

## Acceptance Criteria

*Aus GDD `design/gdd/weltdaten.md` (Regel 13, AC-14, AC-18, AC-21):*

- [x] `M` mit einer Distanz, die ohne Anpassung des Abdrucks auf einen anderen erlaubten Wert gesetzt ist, ist ungültig mit der Art `abdruck` und ohne `Regeldaten`-Objekt.
- [x] `distanz` `"65.5"` (mit gültigem Abdruck über `mit_abdruck`) ist ungültig mit der Art `nicht_ganzzahlig` und Kennung des Paars, ohne Rundung; `"65.0"` ist gültig und wird als 65 gelesen.
- [x] Eine Schiffsklasse ohne `kaufpreis` ist ungültig mit der Art `feld_fehlt`; eine leere Tabelle (zum Beispiel keine Häfen) ist ungültig mit der Art `tabelle_leer`.

---

## Implementation Notes

*Aus ADR-0004 Abschnitt 5 und Key Interfaces:*

`class_name RegeldatenLader`, `func laden(regeldaten_roh, vorgaben_roh, stellschrauben_roh, darstellung_roh) -> LadeBefund`. Diese Story baut das Gerüst für den Abschnitt `welt` samt `LadeBefund` und `Verstoss` (Stufe, Art, Abschnitt, Feld, Kennung). Stufen 3 bis 5 für andere Abschnitte und Klasse B gehören anderen Epics und Stories; der Lader lässt dafür Erweiterungspunkte offen, ohne sie zu bauen. Die Prüfung von Stufe 2 ordnet die Arten nach der Reihenfolge aus Regel 13; Story 009 und 010 ergänzen die übrigen Arten.

---

## Out of Scope

- Story 009: `bereich`, `kennung`, `verweis`.
- Story 010: `region_ohne_hafen`, `distanz_tabelle`, Gesamtreihenfolge.
- Story 023: Abbruch des Spielstarts.

---

## Files

- `src/welt/lader.gd`
- `src/welt/lade_befund.gd`
- `src/welt/verstoss.gd`
- `tests/unit/weltdaten/weltdaten_lader_pflichtfelder_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/weltdaten/weltdaten_lader_pflichtfelder_test.gd` — must exist and pass

**Status**: [x] Created, 11 Tests grün (Suite 627/627)

---

## Dependencies

- Depends on: `production/epics/weltdaten/story-001-ganzzahl-parser.md`, `production/epics/weltdaten/story-002-fixture-welt-mini.md`, `production/epics/weltdaten/story-003-abdruck-kodierung.md`, `production/epics/weltdaten/story-006-regeldaten-schema.md`, `production/epics/weltdaten/story-007-welt-leser.md`
- Unlocks: `production/epics/weltdaten/story-009-lader-bereiche-kennungen-verweise.md`

---

## Completion Notes

**Completed**: 2026-12-13. AC 1 bis 3 belegt durch `test_distanz_ohne_angepassten_abdruck_ist_abdruck_verstoss`, `test_distanz_65_5_ist_nicht_ganzzahlig_ohne_rundung` und `test_distanz_65_0_wird_als_65_gelesen`, `test_schiffsklasse_ohne_kaufpreis_ist_feld_fehlt` und `test_leere_haefen_tabelle_ist_tabelle_leer`.

**Entscheidungen**
1. Mantel `{regeldaten_version, welt: {abdruck, ...}}` (ADR-0004 §1 Nachtrag): `WeltSchema.EINTRAEGE[&"welt"]` führt nur noch `abdruck`; `weltdaten_schema_test.gd` (ERWARTET) angepasst.
2. Fixture `M` bleibt „Abschnitt samt Kopf“ (flach, mit `regeldaten_version`), damit Fixture-, Abdruck- und Leser-Tests unverändert grün bleiben. Der Lader-Test packt `M` über `_buendel` in den Mantel.
3. Neue Arten/Konstanten in `Verstoss`: `format` (Datei kein JSON-Objekt, Stufe 1), `abdruck` auch bei fehlendem Abdruck. Fehlt oder ist `regeldaten_version` ungültig, meldet Stufe 2 `feld_fehlt`/`nicht_ganzzahlig` mit leerem Abschnitt.
4. Kennung eines Verstoßes ist Text; Distanz `"hafen_a:hafen_b"`.
5. `LadeBefund` hat vorerst nur `regeln`, `verstoss_a`, `protokoll`; `stellschrauben` und `darstellung` fehlen, weil die Klassen noch nicht existieren (Stufen 4 bis 6).
6. `bereich` (Überlauf aus `Ganzzahl.lesen`) wird bewusst nicht gemeldet (Story 009).

**Unabhängiges Review 2026-12-13 (lead-programmer)**: Verdikt COMPLETE WITH NOTES, Status bleibt Complete.
- Code entspricht ADR-0004 §5 und Mantel (Nachtrag 2026-12-13); Reihenfolge Regel 13 getestet.
- Ergänzt im Review: drei Tests für Entscheidung 3 und den Pfad „Abschnitt `welt` fehlt“ (`test_fehlende_regeldaten_version_ist_feld_fehlt_ohne_abschnitt`, `test_gebrochene_regeldaten_version_ist_nicht_ganzzahlig`, `test_fehlender_abschnitt_welt_ist_abdruck_verstoss`); vorher ungetestet.
- Scope: `src/welt/welt_schema.gd` und `tests/unit/weltdaten/weltdaten_schema_test.gd` wurden geändert, stehen aber nicht unter `## Files` (in Entscheidung 1 genannt). Advisory.
- **Offen für ADR (nicht angefasst):** ADR-0004 Abschnitt „Aufbau von regeldaten.json“ führt eine „Abweichung im Code (offen)“ zu `regeldaten_version` in `WeltSchema`; sie ist mit dieser Story behoben, der ADR-Text ist veraltet. Die Fixture `M` bleibt flach (Entscheidung 2).
