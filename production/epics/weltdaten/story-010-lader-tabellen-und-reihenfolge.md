# Story 010: Lader Stufe 2, Tabellen und feste Prüfreihenfolge

> **Epic**: Weltdaten
> **Status**: Complete
> **Layer**: Foundation
> **Type**: Logic
> **Estimate**: S
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-13

## Context

**GDD**: `design/gdd/weltdaten.md`
**Requirement**: `TR-weltdaten-006`, `TR-weltdaten-004`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0004: Regeldaten, Weltdaten und Datenformat
**ADR Decision Summary**: Stufe 2 schließt mit `region_ohne_hafen` und `distanz_tabelle` ab; die Reihenfolge `tabelle_leer`, `feld_fehlt`, `nicht_ganzzahlig`, `bereich`, `kennung`, `verweis`, `region_ohne_hafen`, `distanz_tabelle` gilt genau, und der Lader sortiert nach Kennung und Paar.
**ADR Version**: 2026-11-23

**Engine**: Godot 4.7.2 | **Risk**: MEDIUM
**Engine Notes**: Keine post-cutoff APIs.

**Control Manifest Rules (this layer)**:
- Required: Prüfreihenfolge genau einhalten; Lader sortiert, Dateireihenfolge ist bedeutungslos.
- Forbidden: `Dictionary`-Iteration über Regeldaten im Kern.
- Guardrail: Ein Verstoß ergibt nie ein Teilobjekt.

---

## Acceptance Criteria

*Aus GDD `design/gdd/weltdaten.md` (Regeln 5, 8, 13, AC-13, AC-17):*

- [x] Eine fehlende oder doppelte Distanzzeile, `hafen_a` ≥ `hafen_b` ergeben die Art `distanz_tabelle`; eine Region ohne Hafen ergibt `region_ohne_hafen`; eine leere Distanztabelle ergibt `tabelle_leer`.
- [x] Ein Katalog mit je einem Verstoß jeder der acht Arten meldet in der Reihenfolge aus Regel 13 jeweils die erste Art, wenn die vorherigen behoben sind.
- [x] `M` in verwürfelter Reihenfolge geladen und durchlaufen liefert Kennungen aufsteigend und Paare (1,2), (1,3), (1,4), (2,3), (2,4), (3,4); die Reihenfolge der Datei ändert den Abdruck nicht.

---

## Implementation Notes

*Aus ADR-0004 Abschnitt 5:*

Die Tabellenprüfung braucht gültige Kennungen und Verweise, deshalb steht sie hinter Story 009. `distanz_tabelle` prüft Lückenlosigkeit für n Häfen auf n(n−1)/2 Zeilen. Die Dreiecksregel und das Toleranzband laufen nicht auf dem Gerät (GDD Edge Cases).

---

## Out of Scope

- Story 011: Messung der Laufzeit.
- Story 017 bis 019: Geometrieprüfungen im Bauwerkzeug.

---

## Files

- `src/welt/lader.gd`
- `tests/unit/weltdaten/weltdaten_lader_tabellen_test.gd`
- `src/welt/verstoss.gd` (Arten `region_ohne_hafen`, `distanz_tabelle`)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/weltdaten/weltdaten_lader_tabellen_test.gd` — must exist and pass

**Status**: [x] Created, 8 Tests grün

---

## Dependencies

- Depends on: `production/epics/weltdaten/story-009-lader-bereiche-kennungen-verweise.md`
- Unlocks: `production/epics/weltdaten/story-011-lader-startbudget-messung.md`, `production/epics/weltdaten/story-023-integration-ladefehler-start.md`, `production/epics/weltdaten/story-024-integration-regeldatenwechsel.md`

---

## Completion Notes

- Umgesetzt: `_regionen_ohne_hafen_pruefen` und `_distanztabelle_pruefen` hinter `_verweise_pruefen`; zwei neue Arten in `Verstoss`.
- Entscheidungen: `region_ohne_hafen` meldet die kleinste Region ohne Hafen (Feld `id`, Kennung = Region). `distanz_tabelle` prüft Zeilen in Dateireihenfolge (erste mit `hafen_a` >= `hafen_b` oder doppeltem Paar, Feld `hafen_a`, Kennung `a:b`), danach fehlende Paare aufsteigend (Feld `distanzen`, Kennung `a:b`). Dreiecksregel und Toleranzband nicht geprüft (GDD Edge Cases).
- Sortierung: unverändert in `WeltLeser` beim Bau; Test belegt AC-3 samt Abdruck.
- Offen/fremd: `simulationskern_uhr_rueckfrage_test > test_uhr_genau_schwelle_rechnet` schlägt fehl (andere Instanz, `src/kern` geändert); nicht angefasst.
- Review: keine BLOCKING-Befunde; Selbstprüfung nach code-review-Kernphasen (Typisierung, Doc-Kommentare, Reihenfolge, kein Dictionary-Iterieren über Regeldaten im Kern, da `src/welt`).
- Unabhängiges Review 2026-12-13: APPROVED, kein Befund, Status bleibt Complete. Prüfreihenfolge in `_pruefe_welt` (src/welt/lader.gd) gleich Regel 13 und ADR-0004 Abschnitt 5; Tests belegen alle drei ACs, die Reihenfolge-Prüfung lässt je Art den Verstoß der Vorgängerarten weg. Hinweis (ADVISORY, offen): `_kennungen_pruefen` und `_verweise_pruefen` haben keinen Test für Kennung kleiner 1 oder Verweis auf Distanzen mit gleichem Paar; gehört zu Story 009.
