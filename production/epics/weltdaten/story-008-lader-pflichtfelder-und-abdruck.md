# Story 008: Lader Stufe 1 und Anfang Stufe 2 (Abdruck, leer, Felder, Zahlen)

> **Epic**: Weltdaten
> **Status**: Ready
> **Layer**: Foundation
> **Type**: Logic
> **Estimate**: S
> **Manifest Version**: 2026-12-12
> **Last Updated**: —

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

- [ ] `M` mit einer Distanz, die ohne Anpassung des Abdrucks auf einen anderen erlaubten Wert gesetzt ist, ist ungültig mit der Art `abdruck` und ohne `Regeldaten`-Objekt.
- [ ] `distanz` `"65.5"` (mit gültigem Abdruck über `mit_abdruck`) ist ungültig mit der Art `nicht_ganzzahlig` und Kennung des Paars, ohne Rundung; `"65.0"` ist gültig und wird als 65 gelesen.
- [ ] Eine Schiffsklasse ohne `kaufpreis` ist ungültig mit der Art `feld_fehlt`; eine leere Tabelle (zum Beispiel keine Häfen) ist ungültig mit der Art `tabelle_leer`.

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

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/weltdaten/story-001-ganzzahl-parser.md`, `production/epics/weltdaten/story-002-fixture-welt-mini.md`, `production/epics/weltdaten/story-003-abdruck-kodierung.md`, `production/epics/weltdaten/story-006-regeldaten-schema.md`, `production/epics/weltdaten/story-007-welt-leser.md`
- Unlocks: `production/epics/weltdaten/story-009-lader-bereiche-kennungen-verweise.md`
