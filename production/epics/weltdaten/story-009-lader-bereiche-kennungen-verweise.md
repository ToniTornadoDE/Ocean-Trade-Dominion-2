# Story 009: Lader Stufe 2, Bereiche, Kennungen und Verweise

> **Epic**: Weltdaten
> **Status**: Ready
> **Layer**: Foundation
> **Type**: Logic
> **Estimate**: S
> **Manifest Version**: 2026-12-12
> **Last Updated**: —

## Context

**GDD**: `design/gdd/weltdaten.md`
**Requirement**: `TR-weltdaten-006`, `TR-weltdaten-003`, `TR-weltdaten-005`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0004: Regeldaten, Weltdaten und Datenformat
**ADR Decision Summary**: Stufe 2 meldet im Abschnitt `welt` nach `nicht_ganzzahlig` die Arten `bereich`, `kennung` und `verweis`. Es gibt keine Klemme auf den nächsten erlaubten Wert.
**ADR Version**: 2026-11-23

**Engine**: Godot 4.7.2 | **Risk**: MEDIUM
**Engine Notes**: Keine post-cutoff APIs.

**Control Manifest Rules (this layer)**:
- Required: Erster Verstoß wird gemeldet; Bereiche stammen aus dem Schema (Story 006).
- Forbidden: Klemmen, Runden, Ersatzwerte lesbar machen.
- Guardrail: Die Bereichsprüfung läuft über jedes Zahlenfeld des Schemas, nicht über eine Handvoll Felder.

---

## Acceptance Criteria

*Aus GDD `design/gdd/weltdaten.md` (Regel 13, AC-15, AC-16):*

- [ ] Für jedes Zahlenfeld des Schemas ist die untere und obere Grenze gültig und Grenze ±1 ungültig mit der Art `bereich`; `geschwindigkeit` 0 und `start_kais` 0 sind ungültig; ein Wert wird nie geklemmt und kein Ersatzwert ist lesbar.
- [ ] Eine doppelte Kennung und die Kennung 0 ergeben die Art `kennung`; ein nicht auflösbarer Verweis (`region_id` ohne Region, `hafen_a` ohne Hafen) ergibt die Art `verweis`.
- [ ] Hat ein Katalog sowohl einen `bereich`- als auch einen `kennung`-Verstoß, meldet der Lader `bereich` (Reihenfolge aus Regel 13).

---

## Implementation Notes

*Aus ADR-0004 Abschnitt 5, Guidelines:*

Die Prüfung ergänzt `Regeldaten Lader` aus Story 008 in der Reihenfolge `bereich`, `kennung`, `verweis`. `bereich` hat keine Kennung im Befund (GDD Regel 13), meldet aber Abschnitt und Feld. Test-Fixtures verwenden `mit_abdruck(roh)`.

---

## Out of Scope

- Story 010: übrige Arten und Gesamtreihenfolge.

---

## Files

- `src/welt/lader.gd`
- `tests/unit/weltdaten/weltdaten_lader_bereiche_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/weltdaten/weltdaten_lader_bereiche_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/weltdaten/story-008-lader-pflichtfelder-und-abdruck.md`
- Unlocks: `production/epics/weltdaten/story-010-lader-tabellen-und-reihenfolge.md`
