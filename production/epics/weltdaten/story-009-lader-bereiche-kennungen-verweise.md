# Story 009: Lader Stufe 2, Bereiche, Kennungen und Verweise

> **Epic**: Weltdaten
> **Status**: Complete
> **Layer**: Foundation
> **Type**: Logic
> **Estimate**: S
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-13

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

- [x] Für jedes Zahlenfeld des Schemas ist die untere und obere Grenze gültig und Grenze ±1 ungültig mit der Art `bereich`; `geschwindigkeit` 0 und `start_kais` 0 sind ungültig; ein Wert wird nie geklemmt und kein Ersatzwert ist lesbar.
- [x] Eine doppelte Kennung und die Kennung 0 ergeben die Art `kennung`; ein nicht auflösbarer Verweis (`region_id` ohne Region, `hafen_a` ohne Hafen) ergibt die Art `verweis`.
- [x] Hat ein Katalog sowohl einen `bereich`- als auch einen `kennung`-Verstoß, meldet der Lader `bereich` (Reihenfolge aus Regel 13).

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
- `src/welt/verstoss.gd` (Konstanten `ART_BEREICH`, `ART_KENNUNG`, `ART_VERWEIS`)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/weltdaten/weltdaten_lader_bereiche_test.gd` — must exist and pass

**Status**: [x] `tests/unit/weltdaten/weltdaten_lader_bereiche_test.gd` besteht

---

## Dependencies

- Depends on: `production/epics/weltdaten/story-008-lader-pflichtfelder-und-abdruck.md`
- Unlocks: `production/epics/weltdaten/story-010-lader-tabellen-und-reihenfolge.md`

## Completion Notes

- `_pruefe_welt`: Reihenfolge Tabellen, Felder, Grammatik, `bereich`, `kennung`, `verweis`.
- Bereich: alle Schema-Felder mit `min`/`max` (4 Felder); Kennung, Verweis und Geld nur auf int64-Überlauf. Befund ohne Kennung.
- Kennung: `id` < 1 oder doppelt je Liste; gemeldet wird der zweite Treffer. Distanzen haben keine `id` (Paarprüfung gehört zu Story 010).
- Verweis: `region_id` gegen Regionen, `hafen_a`/`hafen_b` gegen Häfen; Verweis 0 oder fremd ist `verweis`.
- Evidenz: `tests/unit/weltdaten/weltdaten_lader_bereiche_test.gd`, Suite 57/57 Suiten.

**Unabhängiges Review (2026-12-13, lead-programmer)**: Urteil APPROVED WITH SUGGESTIONS, story-done COMPLETE WITH NOTES, Status bleibt Complete.
- Behoben: Überlauf von `regeldaten_version` meldete `nicht_ganzzahlig` statt `bereich` (`src/welt/lader.gd`, `_stufe_2`). Kopfkommentar von `lader.gd` auf den Stand gebracht.
- Neue Tests: Überlauf positiv und negativ je Feldart (Kennung, Verweis, Zahl, Geld), int64-Rand im Geldfeld gültig, Überlauf der Version, negative Kennung. Suite `weltdaten_lader_bereiche_test.gd` 14 Fälle grün.
- Advisory, offen: `_zahlen_pruefen` und `_bereiche_pruefen` wiederholen dieselbe dreifach verschachtelte Schleife; Zusammenlegen in einen Iterator wäre Aufräumarbeit, kein Fehler. Die Version wird vor `tabelle_leer` geprüft (Story 008), also vor der Reihenfolge der Regel 13; ADR-0004 Abschnitt 5 regelt die Reihenfolge nur innerhalb von `welt`.
