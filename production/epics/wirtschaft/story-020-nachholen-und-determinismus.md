# Story 020: Live gegen Nachholen und Determinismus

> **Epic**: Wirtschaft und Abrechnung
> **Status**: Ready
> **Layer**: Core
> **Type**: Logic
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: wird von /dev-story gesetzt

## Context

**GDD**: `design/gdd/wirtschaft-und-abrechnung.md` (Core Rule 10; Edge Cases „Zeit und Reihenfolge“; AC-30, AC-41)
**Requirement**: `TR-wirtschaft-004`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Die Story belegt, dass der Stichtag im Live-Betrieb in Schritten und im Nachholen als ein einziger Lauf dasselbe Ergebnis hat, und dass zwei Läufe mit gleichem Startzustand, Log und Regeldaten dieselbe Prüfsumme liefern. Der Web-Build-Lauf des Golden-Runs gehört dem Kern (Story 043 des Epics `simulationskern`); diese Story liefert das Wirtschafts-Szenario dafür.

**ADR Governing Implementation**: ADR-0001: Simulationskern (Entscheidung 3, gleiches Verhalten in Live, Nachholen und Fork); ADR-0005: Fachsystem-Modulvertrag (§5)
**ADR Decision Summary**: Nachholen läuft in Zeitscheiben mit gleichem Verhalten in allen Läufen; ein Stichtag kann nicht verpasst werden, weil er ein Ereignis des Kerns ist.
**ADR Version**: ADR-0001 2026-12-11 · ADR-0005 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Bitgleichheit headless und im Web-Build ist Sache des Golden-Runs (Safari/WebKit).

**Control Manifest Rules (this layer)**:
- Required: Gleiches Verhalten in Live, Nachholen, Fork und Kontrollverlauf
- Forbidden: `OS`, `Time`, `Engine`; Fließkomma
- Guardrail: Kein Zustand hängt von der Scheibenlänge ab

---

## Acceptance Criteria

*Aus `design/gdd/wirtschaft-und-abrechnung.md`:*

- [ ] **AC-30** GIVEN 1 K und `FA-Double` mit einer Ablieferung (1, 1, 2, 20) zu jeder vollen Stunde, je 140 000, WHEN 30 Stunden einmal live in Schritten und einmal als ein einziges Nachholen rechnen, THEN sind P und Hauptbuch je Start in beiden Läufen gleich. Start bei +0: 3 Stichtage, die `erloes`-Zeilen sind 840 000, 1 680 000 und 1 680 000, die `betrieb`-Zeilen 200 000, 400 000 und 400 000, am Ende ist `kasse` 13 200 000. Start bei +25 200 (07:00): 2 Stichtage, +64 800 und +108 000.
- [ ] **AC-41 (Teil headless)** GIVEN zweimal den gleichen Startzustand, das gleiche Log und die gleichen Regeldaten aus AC-30, WHEN beide Läufe headless rechnen, THEN ist P gleich. Der Lauf im Web-Build ist Teil des Golden-Runs des Kerns (siehe Out of Scope).

---

## Implementation Notes

- Das Szenario `AC-30` liegt in `tests/support/wirtschaft/` und wird von Story 015 (AC-35) und dieser Story geteilt.
- Der Lauf prüft nach jedem Stichtag den Abgleich aus Story 016.
- Die Stichtage laufen im Nachholen mit der Flotte und den Erlösen ihrer eigenen Sekunde; nichts verfällt, kein Stichtag wird übersprungen.
- Zwei Läufe unterscheiden sich in keinem Feld des Abschnitts; der Vergleich nutzt die Prüfsumme des Kerns (Story 014 des Epics `simulationskern`) und zusätzlich das Hauptbuch.

---

## Out of Scope

- Epic `simulationskern`, Story 043: Golden-Run im Web-Build (Safari, Chrome); der Web-Build-Teil von AC-41 hängt daran
- Story 021: Nachholen über 101 Tage

---

## Files

- `tests/support/wirtschaft/szenario_stunden_ablieferung.gd`
- `tests/unit/wirtschaft/wirtschaft_determinismus_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/wirtschaft/wirtschaft_determinismus_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/wirtschaft/story-017-ereignis-stichtag.md`, `production/epics/wirtschaft/story-018-stichtagssekunde-und-dispo-verlauf.md`, `production/epics/simulationskern/story-023-nachholen-in-scheiben.md`
- Unlocks: `production/epics/wirtschaft/story-021-nachholen-101-tage.md`; Golden-Run des Kerns: `production/epics/simulationskern/story-043-golden-run.md`
