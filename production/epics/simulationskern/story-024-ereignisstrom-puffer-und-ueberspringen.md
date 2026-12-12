# Story 024: Ereignisstrom, Puffer und Überspringen

> **Epic**: Simulationskern
> **Status**: Ready
> **Layer**: Foundation
> **Type**: Integration
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: wird von /dev-story gesetzt

## Context

**GDD**: `design/gdd/simulationskern.md` (Regeln 22 und 24; Edge Cases „Ereignispuffer“)
**Requirement**: `TR-kern-009`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Der Ereignisstrom gibt die Ereignisse des Hauptverlaufs geordnet aus, dazu die KI-Kommandos `linie_kaufen` und `region_erschliessen`; andere Kommandos und alles aus Forks stehen nicht darin. Der Puffer hat eine feste Obergrenze; ist er voll und ein Abnehmer angemeldet, wartet das Rechnen. Überspringen meldet den Abnehmer ab und leert den Puffer.

**ADR Governing Implementation**: ADR-0007: Darstellung: Lesesichten, Ereignisstrom, Render-on-Demand (§3); ADR-0001 Entscheidung 1 (Port)
**ADR Decision Summary**: `EreignisstromPort` mit `abonnieren(zeitraffer_us)`, `t_lauf_melden`, `entnehmen(max_n)` und `abmelden()`; der Kern bemisst `ereignis_puffer` aus `zeitraffer_us`. Im Strom stehen die Ereignisse des Hauptverlaufs und die zwei KI-Kommandoarten.
**ADR Version**: 2026-12-11 (ADR-0007), 2026-12-11 (ADR-0001)

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Keine Post-Cutoff-API. **Befund K1:** Die Kommandoart im Strom darf als Nummer (65 536 + Nummer aus ADR-0005 Abschnitt 4) erscheinen, weil der Strom nie gespeichert wird; Journal und Log tragen den Namen. Der Test prüft beide Darstellungen getrennt.

**Control Manifest Rules (this layer)**:
- Required: Der Ereignisstrom enthält nur Hauptverlauf-Ereignisse und die KI-Kommandos `linie_kaufen`, `region_erschliessen`
- Forbidden: Forks berühren den Ereignisstrom
- Guardrail: `puffer_max` 65 536, vorläufig (Klasse B)

---

## Acceptance Criteria

*Aus `design/gdd/simulationskern.md`:*

- [ ] **AC-31** GIVEN `SZ`, WHEN es mit Zeitraffer-Abnehmer und mit Überspringen läuft, THEN sind Prüfsumme und Logbuch-Zusammenfassungen gleich, nach der ersten Scheibe liegen Ereignisse geordnet im Puffer, und Überspringen meldet erst beim Rechen-Ende fertig.
- [ ] **AC-32** GIVEN voller Puffer mit Abnehmer, WHEN der Spieler überspringt, THEN rechnet der Kern vorher nicht weiter, danach ist der Puffer leer und das Rechnen läuft bis zur Zielzeit.

---

## Implementation Notes

- Gegendruck gibt es nur bei einem angemeldeten Abnehmer; headless nie.
- Zusammenfassungen für das Logbuch entstehen unabhängig vom Puffer.
- Der Zeitraffer erfindet keine Ereignisse; ein leerer Puffer wartet auf die nächste Scheibe.

---

## Out of Scope

- Story 025: `t_lauf` als Rechengrenze und Snapshot
- Zeitraffer-Epic: Abnehmer und Anzeige

---

## Files

- `src/kern/ereignisstrom.gd`
- `tests/integration/simulationskern/simulationskern_ereignisstrom_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/simulationskern/simulationskern_ereignisstrom_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `story-023-nachholen-in-scheiben.md`
- Unlocks: `story-025-snapshot-und-t-lauf.md`
