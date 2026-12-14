# Story 016: Integration: Kontrollverlauf des Nachweises und Prognose-Fork

> **Epic**: Ereignisse (klein)
> **Status**: Complete
> **Layer**: Feature
> **Type**: Integration
> **Estimate**: M (etwa 1 Tag)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-15

## Context

**GDD**: `design/gdd/ereignisse.md` (Core Rules 6 und 10; Edge Cases „Prognose in der Planungssekunde“, „Kontrollverlauf“; AC-25, AC-26)
**Requirement**: `TR-ereignisse-004`, `TR-ereignisse-005`, `TR-ereignisse-011`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Ein Kontrollverlauf rechnet mit dem Seed des Hauptverlaufs und sieht dieselben Ereignisse, auch wenn die KI anders spielt. Ein Prognose-Fork zieht nur Ereignisse jenseits seines Horizonts, weil `vorlauf_s` > `horizont_s`; alle Messpunkte sind gleich denen eines Forks ohne `ereignis_planen`.

**ADR Governing Implementation**: ADR-0006: Prognose- und Nachweis-Pipeline; ADR-0001 (Entscheidung 4 Fork, Regel 17 Kontrollverlauf)
**ADR Decision Summary**: Kontrollverläufe rechnen vom Zwischenstand mit dem Seed des Hauptverlaufs; Prognose-Forks rechnen mit eigenem Seed bis zum letzten Messpunkt bei 48 h.
**ADR Version**: 2026-12-11 (ADR-0006), 2026-12-13 (ADR-0001)

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Fork als tiefe Kopie; Lesen im Fork nur über dessen `LesesichtRegister`.

**Control Manifest Rules (this layer)**:
- Required (Core): Fork liest über das Register seines Verlaufs. Required (Feature): Kontrollverlauf vom Zwischenstand mit dem Seed des Hauptverlaufs
- Forbidden: Prognose schreibt nie in Log, Journal oder Ereignisstrom des Hauptverlaufs
- Guardrail: Kontrollverlauf über 48 h ≈ 1 683 ms (wartet auf Messung A)

---

## Acceptance Criteria

*Aus `design/gdd/ereignisse.md`, auf diese Story zugeschnitten:*

- [x] **AC-25** GIVEN einen Hauptverlauf über 7 Tage mit Seed, `FN-Welt12`, `EV-R0`, einem Spielereingriff X an Tag 3 und aktiver KI-Reederei, dazu einen Kontrollverlauf vom Zwischenstand vor X mit dem Seed des Hauptverlaufs ohne X; mindestens ein KI-Kommando unterscheidet sich, und die Höchstzahl je Sekunde wird nie erreicht, WHEN beide Verläufe bis Tag 7 rechnen, THEN hat jedes Ereignis, das im Fenster angekündigt, aktiv oder beendet ist, in beiden Verläufen dieselbe Kennung, denselben Hafen, Anlass, Faktor, Beginn und dieselbe Dauer, und der Abschnitt `ereignisse` ist am Ende bytegleich.
- [x] **AC-26** GIVEN einen Hauptverlauf mit `ereignis_planen` für Sekunde Sp und eine Prognose, die in Sp vor Phase 3 startet, WHEN die Prognose bis zum letzten Messpunkt Sp + 172 800 rechnet, THEN gilt: (a) Jedes im Fork entstandene Ereignis, auch (W, k) mit Prognose-Seed, beginnt bei Sp + 176 400 oder später. (b) Jedes Ereignis im Fork mit Beginn ≤ Sp + 172 800 stand schon zu Beginn von Sp im Hauptzustand, mit gleichem Tupel. (c) Alle Messpunkte sind gleich denen eines zweiten Forks mit abgeschaltetem `ereignis_planen`.

---

## Implementation Notes

- Kontrollverlauf und Fork kommen aus dem Kern; die Prognose-Pipeline selbst (Epic Prognose) hat noch keine Stories. Der Test startet den Fork direkt über den Kern mit Prognose-Seed.
- „Aktive KI-Reederei“ wie in Story 014 über den KI-Stub, bis das Epic KI-Reederei Stories hat.
- (c) nutzt den Schalter „`ereignis_planen` aus“ aus Story 003, nur im Test-Fork.

---

## Out of Scope

- Messpunkte und Ablagen der Prognose-Pipeline (Epic Prognose)

---

## Files

- `tests/integration/ereignisse/ereignisse_nachweis_prognose_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/ereignisse/ereignisse_nachweis_prognose_test.gd` — must exist and pass

**Status**: [x] Created and passing (2 Tests, Gesamtsuite 2758 Tests, Exit 0)

---

## Dependencies

- Depends on: `production/epics/ereignisse/story-003-testgeruest-fixtures-und-doubles.md`, `production/epics/ereignisse/story-009-lesesicht-und-ereignisstrom.md`, `production/epics/simulationskern/story-026-fork-tiefe-kopie.md`, `production/epics/simulationskern/story-033-kontrollverlauf-regel-17.md`, `production/epics/simulationskern/story-011-testsysteme-und-ki-stub.md`
- Unlocks: keine


## Completion Notes
**Completed**: 2026-12-15
**Criteria**: 2/2 passing (AC-25, AC-26 durch `tests/integration/ereignisse/ereignisse_nachweis_prognose_test.gd`: `test_ac25_kontrollverlauf_sieht_dieselben_ereignisse`, `test_ac26_prognose_zieht_nur_jenseits_des_horizonts`)
**Deviations**: Advisory: Der Kontrollverlauf läuft als `KernFork` (Welt-Seed) ohne die Klasse `Kontrollverlauf`, weil X ein Aufruf der FrachtApi plus KI-Meldung ist und nicht im Kommando-Log steht. Die Höchstzahl je Sekunde (7000) wird über E = 0 und wenige Ereignisse je Sekunde angenommen, nicht einzeln gezählt. Der Schalter "ereignis_planen aus" (Story 003) ist in `Ereignisse` nicht verdrahtet; der Test lässt den Planungstermin im Terminkalender des zweiten Forks weg.
**Test Evidence**: tests/integration/ereignisse/ereignisse_nachweis_prognose_test.gd. Rot zuerst (Stub, Exit 100), dann grün; Mutationen (anderer Seed der Kontrolle, anderer Seed im Fork ohne Planung, KI ohne Reaktion) färben rot.
**Reviewed by**: self, no independent review (kein Agent-Helfer verfügbar; Engine-Review nicht gelaufen)

## Calls beyond the design
- Sp = `naechste_planung` nach 2 Tagen, Fork startet bei Sp-1; Messpunkte alle 43 200 s bis Sp + 172 800; Seed der Prognose `KernFork.prognose_seed(WELT_SEED, 1)`; X an Tag 3 um 01:00; KI-Züge täglich 12:00 · kept 2026-12-15
