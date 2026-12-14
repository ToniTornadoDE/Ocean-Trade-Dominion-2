# Story 016: Besitz-Rückfall bei Linienänderung

> **Epic**: Fracht und Nachfrage
> **Status**: Complete
> **Layer**: Core
> **Type**: Logic
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-14

## Context

**GDD**: `design/gdd/fracht-und-nachfrage.md` (Regeln 7 und 15; AC-36, AC-37, AC-69)
**Requirement**: `TR-fracht-007`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Wartende Ladung eines Besitzers, der von ihrem Hafen keinen Weg mehr zum Ziel hat, wird nach einer Änderung der Linienmenge wieder Welt-Ladung (`besitzer` 0, `herkunft` = aktueller Hafen). Posten auf Schiffen bleiben unberührt. Kommt ein Weg zurück, wird Welt-Ladung nicht von selbst wieder eigene Ladung.

**ADR Governing Implementation**: ADR-0005: Fachsystem-Modulvertrag (§8 Matrix, §2 Hooks)
**ADR Decision Summary**: Fachaufrufe laufen synchron in einem Aufrufbaum; der Zustand ist nach dem Hook `abschluss_nach_aufruf` bzw. dem Neubau des Wegplans stimmig.
**ADR Version**: 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Keine nach dem Wissensstand neuen APIs betroffen.

**Control Manifest Rules (this layer)**:
- Required: Iteration in Kennungsreihenfolge; Änderungen im Zustand deterministisch
- Forbidden: Zufall; Eingriff in Ladung auf Schiffen
- Guardrail: Menge, Kennung und `warten_seit` bleiben beim Wechsel erhalten

---

## Acceptance Criteria

*Aus `design/gdd/fracht-und-nachfrage.md`:*

- [x] **AC-36** GIVEN Netz `WP` und an Hafen 3 eine wartende Ladung von Besitzer 1 mit Ziel 4, WHEN Liniennetz M auflöst, THEN ist sie Welt-Ladung, Menge, Kennung und `warten_seit` bleiben; eine zusätzliche Ladung von Besitzer 1 mit Ziel 5 an Hafen 3 behält `besitzer` 1, weil Q weiter nach 5 führt.
- [x] **AC-37** GIVEN Besitzer 2 mit nur Linie N und einer wartenden eigenen Ladung an Hafen 5 mit Ziel 6, WHEN N aufgelöst wird, THEN wird sie Welt-Ladung.
- [x] **AC-69** GIVEN Netz `WP`, alle Linien bedient, an Hafen 3 eine wartende Ladung von Besitzer 1 nach 5 (M `hin`) und eine nach 4, WHEN `SR-Double` `linie_bedient(M, nein)` ruft, THEN behält die Ladung nach 5 `besitzer` 1 und ihr Wegplan nennt Q `hin`, die Ladung nach 4 wird Welt-Ladung, und die Lesesicht meldet für Besitzer 1, 3→4 „kein Weg“. Mit `linie_bedient(M, ja)` nennt der Wegplan für 3→4 wieder M, und die Ladung nach 4 bleibt Welt-Ladung, bis ein Schiff sie lädt.

---

- [x] **AC-B1** (Übertrag aus fracht/015 AC-74, Sprint 18, freigegeben durch den Koordinator) Im Szenario aus fracht/015 AC-74 (Linie aufgelöst und eine andere unbedient, in beiden Reihenfolgen) ist die Ladung nach Hafen 4 danach Welt-Ladung; der Test baut auf `fracht_wegplan_neurechnen_test.gd` auf.

## Implementation Notes

- Der Rückfall läuft im Hook nach der Neurechnung (Story 015), nicht in jeder Meldung einzeln.
- `herkunft` wird beim Rückfall der aktuelle Hafen (Entscheidung des Nutzers, 2026-11-22, Cross-Review W7).
- Der Deckel (Regel 5) zählt nach dem Hafen, an dem die Ladung wartet, und bleibt unberührt.

---

## Out of Scope

- Story 020: Besitz beim Abgeben (AC-34)
- Story 021: Besitz beim Zurückgeben

---

## Files

- `src/systeme/fracht/fracht.gd`
- `src/systeme/fracht/besitz_rueckfall.gd`
- `tests/unit/fracht/fracht_besitz_rueckfall_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/fracht/fracht_besitz_rueckfall_test.gd` — must exist and pass

**Status**: [x] `tests/unit/fracht/fracht_besitz_rueckfall_test.gd` (5 Tests, grün)

---

## Dependencies

- Depends on: `production/epics/fracht/story-015-wegplan-neurechnen-genau-einmal.md`
- Unlocks: Stories 020, 021


## Completion Notes
**Completed**: 2026-12-14
**Criteria**: 4/4 passing (AC-36, AC-37, AC-69, AC-B1; je ein Test in `fracht_besitz_rueckfall_test.gd`)
**Deviations**: None. Der Rückfall läuft in `Fracht._wegplan_aktualisieren` und damit nur nach einer Rechnung (Hook oder erstes Lesen), nie je Meldung.
**Test Evidence**: `tests/unit/fracht/fracht_besitz_rueckfall_test.gd`
**Reviewed by**: self, no independent review
**Hinweis**: Der Rückfall braucht einen Grundstand: Ein Besitzer, dessen Plan noch nie gerechnet wurde, hat keine Vorher-Menge. Im Spiel schafft ihn der Hook nach jedem Kommando; nach Laden und Fork baut Story 017 ihn.

## Calls beyond the design
- Ladung mit `hafen == ziel` fällt nie zurück (`besitz_rueckfall.gd`); das GDD nennt den Fall nicht. · Vorschlag, nicht bestätigt
- Welt-Ladung wird nie wieder eigen (GDD, Story-Text); `fahrende` Ladung bleibt unberührt.
