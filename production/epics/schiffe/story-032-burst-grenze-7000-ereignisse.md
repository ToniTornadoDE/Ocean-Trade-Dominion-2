# Story 032: Burst-Grenze von 7000 Ereignissen je Spielsekunde

> **Epic**: Schiffe und Reisen
> **Status**: Complete
> **Layer**: Core
> **Type**: Integration
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-15

## Context

**GDD**: `design/gdd/schiffe-und-reisen.md` (Formulas: Ereignislast; AC-59, AC-60)
**Requirement**: `TR-schiffe-006`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Der Kern lässt je Spielsekunde höchstens `ereignisse_je_sekunde_max` (7000, vorläufig) Ereignisse laufen. Überzählige Ereignisse wandern mit unveränderter Phase, Quelle und Nummer nach t + 1, und E steigt je Verschiebung um 1; es wandern die Ereignisse der größten `quelle`. Diese Story prüft, dass Schiffe sich dabei richtig verhält: Ein Schiff erzeugt höchstens 2 Ereignisse je Sekunde, und verschobene `abfahrt`-Ereignisse setzen `t_start` t + 1.

**ADR Governing Implementation**: ADR-0001: Simulationskern: Ausführung, Kommandos, Fork und Rechenrangfolge (Entscheidung 1, Überlauf je Sekunde nach t + 1)
**ADR Decision Summary**: Je Spielsekunde laufen höchstens 7 000 Ereignisse (vorläufig, Spike); Kommandos zählen nicht mit. Überzählige wandern mit unveränderter Phase, Quelle und Nummer in die nächste Sekunde, und E steigt je Verschiebung um 1.
**ADR Version**: 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Keine post-cutoff APIs. Die einstellbare Höchstzahl (`ereignisse_je_sekunde_max`) ist ein Seam des Kerns im Testbau (ADR-0008 §6). Headless-Laufzeiten sind nur Hinweise.

**Control Manifest Rules (this layer)**:
- Required: Burst-Grenze im Kern, nicht im System; Verschiebung ändert keine Phase
- Forbidden: Eigene Drosselung in Schiffe
- Guardrail: Ein Schiff höchstens 2 Ereignisse je Sekunde

---

## Acceptance Criteria

*Aus `design/gdd/schiffe-und-reisen.md`:*

- [x] **AC-59** GIVEN 2 × 150 Schiffe am Zwischenhafen mit `liegezeit_ende` in derselben Sekunde t, WHEN t läuft, THEN laufen in t genau 600 Ereignisse, keines wird verschoben, und E bleibt unverändert. GIVEN `SR`, THEN erzeugt kein Schiff mehr als 2 Ereignisse je Sekunde, weil `grund_s` ≥ 600 und `reise_s` ≥ 720 gelten.
- [x] **AC-60 (Grenze)** GIVEN per Fixture 3500 Schiffe mit `liegezeit_ende` in t am Zwischenhafen, WHEN t läuft, THEN laufen 7000 Ereignisse in t, und E bleibt unverändert.
- [x] **AC-60 (Überlauf)** GIVEN 3501 Schiffe, WHEN t läuft, THEN laufen in t 3501 Ereignisse in Phase 20 und 3499 in Phase 30, die beiden `abfahrt`-Ereignisse der größten `quelle` wandern nach t + 1, E steigt um 2, und diese Schiffe haben `t_start` t + 1.

---

## Implementation Notes

- Die Fixture baut 3500 und 3501 Schiffe über eine Fabrikfunktion; sie legt die Schiffe direkt in den Zustand (Seam) und nicht über Kommandos, weil `flotte_max` 150 je Besitzer sonst im Weg steht.
- Die Zahl 7000 liest der Test aus der Einstellung des Kerns, nicht aus einem Literal im Test (Ausnahme: Grenzwerttest, bei dem die Zahl der Punkt ist).
- Das Ereignis `abfahrt` eines verschobenen Schiffs läuft in t + 1; `t_start` der Reise wird t + 1, `t_ankunft` entsprechend später.

---

## Out of Scope

- Story 033: dasselbe Fixture auf dem Gerät
- Story 034: Kosten je Ereignisart
- Epic `simulationskern`: Mechanik der Verschiebung

---

## Files

- `tests/fixtures/schiffe/last_3500_schiffe.gd`
- `tests/integration/schiffe/schiffe_burst_grenze_test.gd`
- `tests/support/schiffe/sr_lauf.gd` (unverändert; nur `SrLauf.phasen()` und `SrLauf.bauen()` genutzt)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/schiffe/schiffe_burst_grenze_test.gd` — must exist and pass

**Status**: [x] Created, passes (6 Tests)

---

## Dependencies

- Depends on: `story-020-abfahrt-ereignis-und-reise.md`, `story-021-umlauf-durchlauf.md`, `story-031-determinismus-standardszenario.md`; `production/epics/simulationskern/story-017-terminkalender-und-sekundengrenze.md` (Burst-Grenze und Verschiebung)
- Unlocks: `story-033-geraetebudget-7000-ereignisse.md`, `story-034-ereignisbudget-je-system-und-flotte-max.md`
- Vermerk 2026-12-13 (technical-director): Die Abhängigkeit auf das ganze Epic `simulationskern` ist auf die Stories eingeengt, die diese Story fachlich braucht. Grund: Höchstzahl je Sekunde und Verschiebung nach t + 1 mit E + 1 liefert Kern-Story 017. Die Epic-Kante hielt die Story bis zum Abschluss aller Kern-Stories bis 043 gesperrt.

---

## Completion Notes
**Completed**: 2026-12-15
**Criteria**: 3/3 passing (AC-59, AC-60 Grenze, AC-60 Überlauf); Gerätelauf ist Story 033
**Deviations**: Keine. Advisory: Die Fixture plant `abfahrt` der Sekunde t vorab ein (ohne Folgeplan), weil der Folgeplan des Kerns je Ereignis alle Schiffe abfragt (O(n²), bei 3500 Schiffen zu langsam). Die echte Kette prüft ein Zusatztest mit 6 Schiffen und Limit 11.
**Test Evidence**: `tests/integration/schiffe/schiffe_burst_grenze_test.gd` (6 Tests, rund 0,8 s). Fehlerprobe: Limit 7002 statt 7000 im Überlauftest lässt ihn scheitern.
**Reviewed by**: self, no independent review (Subagent-Lauf, keine Helfer)
**Suite**: `bash tools/ci/run-tests.sh` Exit 100 wegen 1 fremdem Test (`tests/integration/fracht/fracht_schiffe_laden_test.gd::test_ac51_...`, Bahn F, noch ungetrackt); alle übrigen 3089 grün, darunter die 6 dieser Story.

## Calls beyond the design
- Das Limit liest die Fixture aus `tests/fixtures/simulationskern/kern_regeln.json` (Klasse A), Grenzwerttest prüft zusätzlich das Literal 7000 · kept 2026-12-15
- Zusatztest mit Folgeplan und kleinem Limit (6 Schiffe, Limit 11) · kept 2026-12-15
