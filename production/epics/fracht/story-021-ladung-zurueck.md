# Story 021: `ladung_zurueck` und `warten_seit`

> **Epic**: Fracht und Nachfrage
> **Status**: Complete
> **Layer**: Core
> **Type**: Logic
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-14

## Context

**GDD**: `design/gdd/fracht-und-nachfrage.md` (Regel 11; AC-33, AC-35, AC-76)
**Requirement**: `TR-fracht-007`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Die Story baut `ladung_zurueck(hafen, posten)` für Schiffe, die unzugeteilt werden oder ihre Fahrt abbrechen. Die Ladung verhält sich wie bei `ladung_abgeben`: am Ziel abgeliefert, sonst wartend am Hafen. Ist `hafen` der `lade_hafen` der Ladung, behält sie ihr `warten_seit`, sonst gilt jetzt.

**ADR Governing Implementation**: ADR-0005: Fachsystem-Modulvertrag (§8 Matrix: Schiffe → Fracht)
**ADR Decision Summary**: Synchroner Fachaufruf mit Wirkung; Fehlaufrufe lassen den Zustand unverändert und zählen im Fehlerzähler des Systems.
**ADR Version**: 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Keine nach dem Wissensstand neuen APIs betroffen.

**Control Manifest Rules (this layer)**:
- Required: gemeinsame Logik mit `ladung_abgeben` in einer Methode statt Kopie
- Forbidden: zweite Ablieferungsmeldung für denselben Posten
- Guardrail: Aufruf erzeugt keine Ereignisse

---

## Acceptance Criteria

*Aus `design/gdd/fracht-und-nachfrage.md`:*

- [x] **AC-33** GIVEN ein Posten von Besitzer 1 mit Ziel 3 und Ausstieg 3, WHEN er stattdessen an Hafen 2 über `ladung_abgeben` beziehungsweise `ladung_zurueck` ankommt, THEN wartet die Ladung an Hafen 2 mit `besitzer` 1; kommt er über `ladung_zurueck(3, posten)`, ist er abgeliefert wie in AC-31.
- [x] **AC-35 (zurück)** GIVEN ein Posten mit unbekannter Kennung und F = 1 nach `ladung_abgeben`, WHEN `ladung_zurueck` ihn liefert, THEN ist F danach 2, der Posten verworfen, sonst der Zustand unverändert.
- [x] **AC-76** GIVEN Netz `WP`, an Hafen 1 Welt-Ladung A (Ziel 3, 30 TEU, `warten_seit` T − 500) und B (20 TEU, T − 100), WHEN `ladung_holen(1, L, hin, 30)` in T A lädt und in T + 600 `ladung_zurueck(1, posten A)` kommt, THEN wartet A mit `besitzer` 1 und `warten_seit` T − 500, und ein folgendes `ladung_holen` liefert A vor B; kommt derselbe Posten in T + 600 über `ladung_zurueck(2, posten)` an Hafen 2, ist `warten_seit` T + 600.

---

## Implementation Notes

- `lade_hafen` ist beim Laden gesetzt (Story 018) und bei Ablieferung 0; der Vergleich nutzt den Wert aus der Ladung, nicht aus dem Posten.
- Regel 7 gilt nach `ladung_zurueck` unverändert.

---

## Out of Scope

- Story 028: Rückgabe über Schiffe und Reisen mit echtem System

---

## Files

- `src/systeme/fracht/laden.gd` (unverändert: die gemeinsame Logik liegt in `ablieferung.gd`)
- `src/systeme/fracht/ablieferung.gd`
- `src/systeme/fracht/fracht.gd`
- `tests/unit/fracht/fracht_ladung_zurueck_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/fracht/fracht_ladung_zurueck_test.gd` — must exist and pass

**Status**: [x] Created, passes (7 Tests)

---

## Dependencies

- Depends on: `production/epics/fracht/story-020-ladung-abgeben-und-ablieferung.md`
- Unlocks: `production/epics/fracht/story-027-integration-laden-teilen-rueckgabe.md`

## Completion Notes
**Completed**: 2026-12-14
**Criteria**: 3/3 passing (AC-33, AC-35 zurück, AC-76), alle durch `tests/unit/fracht/fracht_ladung_zurueck_test.gd`
**Deviations**: ADVISORY: `## Files` nannte `laden.gd`; die gemeinsame Logik mit `ladung_abgeben` liegt in `FrachtAblieferung.abgeben` (neuer Parameter `zurueck`) und `Fracht`-Api (`_abgeben`), laden.gd blieb unverändert.
**Test Evidence**: tests/unit/fracht/fracht_ladung_zurueck_test.gd; Gesamtsuite 2736 Tests, 0 Fehler, Exit 0
**Reviewed by**: self, no independent review (Engine-Helper in dieser Bahn nicht startbar)

## Calls beyond the design
- Rückgabe an `lade_hafen` setzt `lade_hafen` zurück auf 0 wie bei Ablieferung, nur `warten_seit` bleibt (`ablieferung.gd`) · kept 2026-12-14
