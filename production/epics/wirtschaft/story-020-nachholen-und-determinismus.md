# Story 020: Live gegen Nachholen und Determinismus

> **Epic**: Wirtschaft und Abrechnung
> **Status**: Complete
> **Layer**: Core
> **Type**: Logic
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-16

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

- [x] **AC-30** GIVEN 1 K und `FA-Double` mit einer Ablieferung (1, 1, 2, 20) zu jeder vollen Stunde, je 140 000, WHEN 30 Stunden einmal live in Schritten und einmal als ein einziges Nachholen rechnen, THEN sind P und Hauptbuch je Start in beiden Läufen gleich. Start bei +0: 3 Stichtage, die `erloes`-Zeilen sind 840 000, 1 680 000 und 1 680 000, die `betrieb`-Zeilen 200 000, 400 000 und 400 000, am Ende ist `kasse` 13 200 000. Start bei +25 200 (07:00): 2 Stichtage, +64 800 und +108 000.
- [x] **AC-41 (Teil headless)** GIVEN zweimal den gleichen Startzustand, das gleiche Log und die gleichen Regeldaten aus AC-30, WHEN beide Läufe headless rechnen, THEN ist P gleich. Der Lauf im Web-Build ist Teil des Golden-Runs des Kerns (siehe Out of Scope).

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

**Status**: [x] Created, 4 Fälle grün

---

## Dependencies

- Depends on: `production/epics/wirtschaft/story-017-ereignis-stichtag.md`, `production/epics/wirtschaft/story-018-stichtagssekunde-und-dispo-verlauf.md`, `production/epics/simulationskern/story-023-nachholen-in-scheiben.md`
- Unlocks: `production/epics/wirtschaft/story-021-nachholen-101-tage.md`; Golden-Run des Kerns: `production/epics/simulationskern/story-043-golden-run.md`

## Completion Notes

**Abschluss 2026-12-16 (Koordinator)**: Unabhängiges Review durch `cavecrew-reviewer` forderte Änderungen (Scheibenzahl nicht geprüft, Prüfsumme nur über `wirtschaft`); beide Blocker und vier Hinweise behoben. Gesamtsuite 3277 Fälle, 0 Fehlschläge. Status Complete.

**Stand**: In Review, 2026-12-16 (kein Abschluss auf Complete: /code-review lief ohne Engine-Reviewer-Helfer, NOT ASSESSED)
**Criteria**: 2/2 durch Tests belegt (AC-41 nur der Teil headless; der Web-Build-Teil gehört dem Golden-Run, simulationskern/043)
**Test Evidence**: `tests/unit/wirtschaft/wirtschaft_determinismus_test.gd` (4 Fälle); Gesamtsuite 3273 Fälle, 0 Fehler, 0 Failures.
**Reviewed by**: self, no independent review
**Deviations**: keine zur ADR. ADVISORY: AC-30 nennt für Start +25 200 keine Beträge; die Erwartung (Erlöse 1 540 000 und 1 680 000, Betrieb 366 667 und 400 000, Kasse 12 453 333) ist aus den GDD-Formeln von Hand abgeleitet.
**Files**: `tests/support/wirtschaft/szenario_stunden_ablieferung.gd`, `tests/unit/wirtschaft/wirtschaft_determinismus_test.gd`

## Calls beyond the design
- Regel des Szenarios: Ereignisse der Startsekunde zählen nicht, die erste Ablieferung fällt auf die nächste volle Stunde nach dem Start (bei +0 also +3 600). Befund für den Designer: AC-30 sagt „zu jeder vollen Stunde“ und nennt 840 000 bis +21 600; im Ereignislauf (Ablieferung Phase 30 vor Stichtag Phase 50) ergibt das nur mit dieser Regel 6 Ablieferungen. GDD nicht angefasst · kept 2026-12-16
- Das Szenario läuft im echten `EreignisLauf` (FaDouble Phase 30, Stichtag Phase 50) statt im Hilfsszenario aus Story 015. Die Ablieferung fällt in der Stichtagssekunde vor den Stichtag; darum beginnen die Ablieferungen bei +3 600 (statt +0), damit AC-30 840 000 ergibt · kept 2026-12-16
- Der Abgleich aus Story 016 läuft nach jedem Stichtag über eine Unterklasse von Wirtschaft im Szenario · kept 2026-12-16
- Der Test prüft zusätzlich Schrittlängen 1, 777, 21 600, 108 000 und Scheibenlängen 1 und 7 (Guardrail „kein Zustand hängt von der Scheibenlänge ab“) · kept 2026-12-16
- P ist `Pruefsumme.ueber_abschnitte` des Kerns über Kern-Abschnitt (Fehlerzähler, Besitz, Warteschlange mit Planungen), `fracht` (FaDouble) und `wirtschaft`. Der echte `Kern` ist im Szenario nicht gebaut; die Abschnitte entstehen wie in `Kern.abschnitte_schreiben`, ohne Log und Seed · kept 2026-12-16
- AC-41 (headless) ist eine Konsistenzprobe im selben Prozess; prozessübergreifend und im Web-Build belegt sie der Golden-Run des Kerns (simulationskern/043) · kept 2026-12-16
- Der Scheibentest prüft die Scheibenzahl (ceil(Ereignisse / je_scheibe), höchstens eine mehr), `nachholen()` meldet -1, wenn der Lauf nicht endet; `kasse` erwartet `startkapital` aus den Regeldaten · kept 2026-12-16
