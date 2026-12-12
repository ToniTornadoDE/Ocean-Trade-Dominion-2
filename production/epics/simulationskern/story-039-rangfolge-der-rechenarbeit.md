# Story 039: Rangfolge der Rechenarbeit in Live

> **Epic**: Simulationskern
> **Status**: Ready
> **Layer**: Foundation
> **Type**: Integration
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: wird von /dev-story gesetzt

## Context

**GDD**: `design/gdd/simulationskern.md` (Regel 25; Edge Cases „Host meldet gedrosselt“; Tuning Knob `kontroll_anteil_min`)
**Requirement**: `TR-kern-010`, `TR-kern-013`, `TR-kern-014`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Je Durchlauf von `bild()` teilen sich die Rechner das Scheibenbudget in fester Rangfolge. In Live rechnen zuerst die Live-Ereignisse. Bis zur ersten Anzeige der Prognose erhält die Prognose das ganze Restbudget; danach erhält der Kontrollverlauf in jedem Fenster von 60 Durchläufen mindestens `kontroll_anteil_min`. Ohne laufende Prognose erhält er das ganze Restbudget. Bei `gedrosselt` ruhen Kontrollverläufe und Vorlauf, ohne einen Versuch zu zählen.

**ADR Governing Implementation**: ADR-0001: Simulationskern: Ausführung, Kommandos, Fork und Rechenrangfolge (Entscheidung 3)
**ADR Decision Summary**: Vier Arbeiter teilen das Budget: Hauptverlauf, Nachweis-Vorlauf (nur Nachholen), Prognose, Kontrollverläufe. Bei `ScheibenPort.gedrosselt()` werden Kontrollverläufe und Vorlauf zurückgestellt; Hauptverlauf und Prognose laufen weiter.
**ADR Version**: 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Keine Post-Cutoff-API. `FakeScheibe` meldet `gedrosselt` einstellbar; die Verteilung wird ereigniszählend, nicht zeitmessend geprüft.

**Control Manifest Rules (this layer)**:
- Required: Rangfolge in Live: Live-Ereignisse, Prognose bis zur Erstanzeige, danach Kontrollverläufe mit mindestens `kontroll_anteil_min`
- Required: Kontrollverläufe laufen nacheinander, der älteste zuerst; höchstens ein Kontrollrechner
- Forbidden: Versuch zählen, solange `gedrosselt` gilt

---

## Acceptance Criteria

*Aus `design/gdd/simulationskern.md`:*

- [ ] **AC-64** (Regel 25) GIVEN ein offener Kontrollauftrag und eine startende Prognose in Live, WHEN die nächsten Durchläufe das Budget verteilen, THEN rechnen zuerst fällige Live-Ereignisse; bis zur ersten Anzeige der Prognose erhält die Prognose das ganze Restbudget; danach erhält der Kontrollverlauf in jedem Fenster von 60 Durchläufen mindestens `kontroll_anteil_min` des Restbudgets; ohne laufende Prognose erhält er das ganze Restbudget.
- [ ] **AC-83** (Regel 25, Edge Case Drosselung) GIVEN ein offener Kontrollauftrag in Live, eine laufende Prognose und ein Fake des Scheibenbudgets, der `gedrosselt` meldet, WHEN Durchläufe laufen, THEN rechnet kein Kontrollverlauf und kein Nachweis-Vorlauf, der Versuchszähler bleibt unverändert, Hauptverlauf und Prognose rechnen weiter; endet `gedrosselt`, rechnet der Auftrag an seinem Stand weiter.

---

## Implementation Notes

- Die Prognose ist in diesem Epic nur ein Fork-Rechner mit Erstanzeige-Meldung; die Prognose-Logik liefert ein anderes Epic. Ein Test-Prognose-Rechner genügt.
- Der Rückfall Live → Nachholen verwirft eine laufende Prognose; ein Test prüft das mit.
- Kontrollverläufe rechnen nur bei sichtbarem Tab.

---

## Out of Scope

- Story 040: Nachweis-Vorlauf im Nachholen
- Prognose-Epic: Inhalt der Prognose

---

## Files

- `src/kern/rechen_planer.gd`
- `tests/support/testsysteme/test_prognose_rechner.gd`
- `tests/integration/simulationskern/simulationskern_rangfolge_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/simulationskern/simulationskern_rangfolge_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `story-009-fakes-uhr-scheibe-sichtbarkeit.md`, `story-026-fork-tiefe-kopie.md`, `story-033-kontrollverlauf-regel-17.md`
- Unlocks: `story-040-nachweis-vorlauf-und-fensterende.md`
