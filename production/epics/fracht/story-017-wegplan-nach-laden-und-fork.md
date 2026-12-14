# Story 017: Wegplan nach Laden und Fork neu bauen

> **Epic**: Fracht und Nachfrage
> **Status**: Complete
> **Layer**: Core
> **Type**: Integration
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-14

## Context

**GDD**: `design/gdd/fracht-und-nachfrage.md` (Regel 13; AC-46)
**Requirement**: `TR-fracht-006`, `TR-fracht-012`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Der Wegplan gehört nicht in den Zustand. Die Story baut ihn im Hook `nach_laden_ableiten` als Schritt 8 des Ladeablaufs neu (nach der Übernahme der Abschnitte durch den Kern, vor der Kai-Zuweisung von Engpass) und nach einem Fork in `nach_fork_ableiten`. Vor dem ersten Ereignis nach dem Laden ist der Plan gültig.

**ADR Governing Implementation**: ADR-0002: Spielstand und Speicher-Port (§9 Ladefolge, Schritt 8); ADR-0005: Fachsystem-Modulvertrag (§2 `nach_laden_ableiten`, `nach_fork_ableiten`)
**ADR Decision Summary**: Der Ladeablauf hat feste Schritte; abgeleitete Zustände wie der Fracht-Wegplan werden als Schritt 8 neu gerechnet. In der Ableitung liest ein System nur Lesesichten früherer Systeme in Systemordnung.
**ADR Version**: ADR-0002 2026-12-12 · ADR-0005 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: ADR-0002 steht unter der Klausel „WebKit-Rollback-Test“; diese Story hängt nicht an IndexedDB, der Fake-Speicher genügt.

**Control Manifest Rules (this layer)**:
- Required: Ableitung nach Laden, Gründung und Fork in Systemordnung
- Forbidden: Lesen von Zustand späterer Systeme in der Ableitung
- Guardrail: Die Ableitung zählt zur Ladezeit (`load_first_ms` 3 000, `load_cached_ms` 1 000), ungemessen

---

## Acceptance Criteria

*Aus `design/gdd/fracht-und-nachfrage.md`:*

- [x] **AC-46** GIVEN einen gespeicherten Stand mit Netz `WP`, WHEN er geladen wird, THEN ist `wegplan_rechnungen` vor dem ersten Ereignis nach dem Laden gestiegen, und `ladung_holen(2, L, hin, 100)` in der ersten Sekunde nach dem Laden liefert dieselben Posten wie im ungespeicherten Lauf.
- [x] Nach einem Fork (`nach_fork_ableiten`) hat der Fork einen gültigen Wegplan, und die Neurechnung im Fork ändert den Zähler des Hauptverlaufs nicht.

---

## Implementation Notes

- Der Wegplan ist unveränderlich und darf zwischen Original und Fork geteilt werden, wenn der Fork ihn nicht ändert; sonst eigene Instanz.
- Der Test lädt über den Fake-Speicher des Simulationskerns.

---

## Out of Scope

- Story 026: Verlauf über Speichern und Laden und Fork-Vergleich
- Das Verhalten bei fehlendem Abschnitt (Story 003)

---

## Files

- `src/systeme/fracht/fracht.gd` (`nach_laden_ableiten`, `nach_fork_ableiten`)
- `tests/integration/fracht/fracht_wegplan_laden_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/fracht/fracht_wegplan_laden_test.gd` OR playtest doc

**Status**: [x] Created, grün

---

## Dependencies

- Depends on: `production/epics/fracht/story-003-abschnitt-schreiben-lesen.md`, `production/epics/fracht/story-015-wegplan-neurechnen-genau-einmal.md`, `production/epics/fracht/story-018-ladung-holen-grundablauf.md`; `production/epics/simulationskern/story-026-fork-tiefe-kopie.md`, `production/epics/simulationskern/story-029-laden-und-platzwahl.md`, `production/epics/simulationskern/story-030-laden-und-journal-wiedergabe.md` (Fork, Laden), `production/epics/liniennetz/story-022-lesesicht-je-linie.md` (Linien für den Wegplan)
- Unlocks: None (Kante zu fracht/026 entfernt, Entscheidung TD 2026-12-14, Sprint 17 V5)
- Vermerk 2026-12-14 (technical-director): Die Epic-Kante ist auf die Stories eingeengt, die diese Story fachlich braucht. Grund: Fork liefert Kern-Story 026, das Laden 029 und 030; die Linien für den Wegplan liest Fracht über die Lesesicht aus Liniennetz-Story 022. Die Epic-Kante hielt die Story bis zum Abschluss aller Stories des Ziel-Epics gesperrt.

---

## Completion Notes
**Completed**: 2026-12-14
**Criteria**: 2/2 passing (keine deferred)
**Deviations**: None. Es gibt keine eigene Methode `nach_fork_ableiten`; der Kern ruft beim Fork `nach_laden_ableiten` (`kern_fork.gd:136`), die Story-Änderung sitzt daher in dieser einen Methode.
**Test Evidence**: `tests/integration/fracht/fracht_wegplan_laden_test.gd` (2 Tests); Gesamtsuite 2714 Tests, 0 Fehler, Exit 0
**Reviewed by**: self, no independent review (code-review-Phasen selbst ausgeführt, kein Engine-Helper)

## Calls beyond the design
- `Fracht.nach_laden_ableiten` setzt vor der Neurechnung die Schmutzmarke (`fracht.gd`), damit die Rechnung nicht von einem Altzustand des Caches abhängt · kept 2026-12-14
- `Fracht.apis_verdrahten` bleibt unverändert (holt nur Engpass); Wirtschaft wird weiter über `wirtschaft_setzen` gesetzt · kept 2026-12-14
