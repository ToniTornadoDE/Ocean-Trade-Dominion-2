# Story 003: Abdruck mit Normalisierung und SHA-256

> **Epic**: Weltdaten
> **Status**: Ready
> **Layer**: Foundation
> **Type**: Logic
> **Estimate**: S
> **Manifest Version**: 2026-12-12
> **Last Updated**: —

## Context

**GDD**: `design/gdd/weltdaten.md`
**Requirement**: `TR-weltdaten-007`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0004: Regeldaten, Weltdaten und Datenformat
**ADR Decision Summary**: SHA-256 über `HashingContext`, 64 Hex-Zeichen klein, je Abschnitt über die kanonische Kodierung aus `src/gemeinsam/wertbaum/` nach Normalisierung. Gültige Zahlen-Strings werden zu Ganzzahlen, alles andere bleibt Text, Eintragslisten werden nach der Kodierung jedes Eintrags sortiert.
**ADR Version**: 2026-11-23

**Engine**: Godot 4.7.2 | **Risk**: HIGH (`HashingContext` im Web; Abgleich in Story 004 und 005)
**Engine Notes**: `HashingContext` ist älter als der Wissensstand der Engine-Referenz; Verifikation steht in der ADR unter Verification Required (2).

**Control Manifest Rules (this layer)**:
- Required: Lader und Bauwerkzeug nutzen denselben Parser, Kodierer und Abdruck-Code; `regeldaten_version` und die Abdrücke selbst zählen nicht zum Abdruck.
- Forbidden: Darstellungsdaten im Abdruck; ungeordnete Container im Kern.
- Guardrail: `Abdruck.rechnen` nimmt auch ungültigen Inhalt an (Fixture-Helfer `mit_abdruck`).

---

## Acceptance Criteria

*Aus GDD `design/gdd/weltdaten.md` (Regel 14, AC-11, AC-21) und ADR-0004 Abschnitt 3:*

- [ ] `Abdruck.rechnen` liefert 64 Hex-Zeichen in Kleinbuchstaben; ein Abschnitt mit `"65"` und derselbe mit `"65.0"` haben denselben Abdruck, ein Abschnitt mit `"65.5"` bleibt Text und hat einen anderen.
- [ ] Die Reihenfolge von Einträgen in einer Liste ändert den Abdruck nicht; eine Änderung eines Werts ändert ihn.
- [ ] `regeldaten_version` und der Abdruck-Eintrag selbst gehen nicht in den Abdruck ein.
- [ ] Der Helfer `mit_abdruck(roh)` in `tests/fixtures/weltdaten/` versieht auch ungültigen Inhalt (etwa `"65.5"`) mit einem gültigen Abdruck, ohne dass der Build beteiligt ist.

---

## Implementation Notes

*Aus ADR-0004 Abschnitt 3 und Key Interfaces:*

`class_name Abdruck extends RefCounted`, `static func rechnen(abschnitt_roh: Dictionary) -> String`. Ablauf: normalisieren (Zahlen-String über `Ganzzahl.lesen`, bei `ok` zur Ganzzahl), Einträge je Liste nach ihrer kanonischen Kodierung sortieren, mit dem Kodierer aus `src/gemeinsam/wertbaum/` kodieren, per `HashingContext` SHA-256 bilden, als Hex ausgeben. Der Kodierer gehört dem Epic simulationskern; diese Story nutzt ihn nur über dessen öffentliche Schnittstelle. Bis er vorliegt, bleibt die Story Ready, aber nicht startbar (siehe Dependencies).

---

## Out of Scope

- Story 004 und 005: Abgleich des Abdrucks über Plattformen.
- Story 008: Vergleich im Lader. Story 021: Vergleich im Bauwerkzeug.

---

## Files

- `src/welt/abdruck.gd`
- `tests/fixtures/weltdaten/abdruck_helfer.gd`
- `tests/unit/weltdaten/weltdaten_abdruck_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/weltdaten/weltdaten_abdruck_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/weltdaten/story-001-ganzzahl-parser.md`; Wertbaum-Kodierer `src/gemeinsam/wertbaum/` aus dem Epic simulationskern (dessen Stories sind noch nicht angelegt)
- Unlocks: `production/epics/weltdaten/story-004-verifikation-json-und-hash-headless.md`, `production/epics/weltdaten/story-008-lader-pflichtfelder-und-abdruck.md`, `production/epics/weltdaten/story-021-bau-abdruecke-kennungen.md`
