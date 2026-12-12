# Story 023: Nachholen in Zeitscheiben

> **Epic**: Simulationskern
> **Status**: Ready
> **Layer**: Foundation
> **Type**: Integration
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: wird von /dev-story gesetzt

## Context

**GDD**: `design/gdd/simulationskern.md` (Regeln 10, 20 bis 22; Edge Cases „keine Ereignisse oder Abwesenheit 0“)
**Requirement**: `TR-kern-008`, `TR-kern-013`, `TR-kern-001`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Das Nachholen rechnet von der Spielzeit bis zur Uhr, immer vollständig und mit denselben Regeln wie live. Es läuft in Zeitscheiben, gibt nach jedem Budget die Kontrolle ab und endet nur zwischen zwei Ereignissen. Die Prüfsumme muss unabhängig davon sein, wo Scheiben enden. Dies ist der zentrale Determinismus-Test auf `SZ`.

**ADR Governing Implementation**: ADR-0001: Simulationskern: Ausführung, Kommandos, Fork und Rechenrangfolge (Entscheidung 3)
**ADR Decision Summary**: Budgets werden an Ereignisrändern geprüft; eine Scheibe endet nie mitten in einem Ereignis. Der Kern kennt nur die injizierte Uhr, die Echtzeit misst der Host über `ScheibenPort`.
**ADR Version**: 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: `FakeScheibe` ist ereigniszählend; Scheibenenden nach 1, 7 und allen Ereignissen sind dort einstellbar (ADR-0008 §3). Die Schwelle `c_max_us` liest der Test aus der Klasse-B-Datei.

**Control Manifest Rules (this layer)**:
- Required: Budgets an Ereignisrändern prüfen; eine Scheibe endet nie mitten in einem Ereignis
- Required: Je Bild teilt sich der Hauptverlauf das Budget zuerst (Rangfolge 1)
- Guardrail: Kein Ereignis über `c_max_us` (2 000 µs); Nachholen 48 h gemessen 414 ms (Spike 2)

---

## Acceptance Criteria

*Aus `design/gdd/simulationskern.md`:*

- [ ] **AC-10** GIVEN zwei Zustände mit gleichen Entitäten in umgekehrter Einfügefolge, WHEN `SZ` auf beiden läuft, THEN sind die Prüfsummen gleich.
- [ ] **AC-30** GIVEN `SZ`, WHEN es einmal sekundenweise live und einmal als Nachholen mit Scheibenenden nach 1, 7 und allen Ereignissen läuft, THEN sind alle Prüfsummen gleich, E ist 0, und jede Scheibe endet am Ereignisrand.

---

## Implementation Notes

- Eine Scheibe darf ein einzelnes Ereignis nicht teilen; das besitzende System teilt große Arbeit (ADR-0005 §11).
- Bei Abwesenheit 0 gibt es 0 Scheiben und der Kern geht sofort nach Live; bei leerer Warteschlange und Abwesenheit über 0 springt eine Scheibe zur Uhr.
- Der Vergleich Live gegen Nachholen nutzt `testbau`, um nach jedem Ereignis die Invarianten zu prüfen (ADR-0005 §9, Seam in der Kern-Seam-Klasse).
- Der Zustandsteil von AC-58 (Zustand nach `SZ` ohne Tag-Listen) läuft hier mit, weil `SZ` gebaut wird; der Quelltextteil liegt in Story 021.

---

## Out of Scope

- Story 024: Ereignisstrom, Puffer, Überspringen
- Story 033 und folgende: Kontrollverläufe im Nachweis-Vorlauf
- Story 044: Messung der Rechenzeit

---

## Files

- `src/kern/nachholen.gd`
- `tests/integration/simulationskern/simulationskern_nachholen_scheiben_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/simulationskern/simulationskern_nachholen_scheiben_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `story-012-sz-standardszenario-fixture.md`, `story-014-pruefsumme.md`, `story-017-terminkalender-und-sekundengrenze.md`, `story-019-zustandsmaschine-und-annahmeregeln.md`, `story-022-planungsformeln.md`
- Unlocks: `story-024-ereignisstrom-puffer-und-ueberspringen.md`, `story-026-fork-tiefe-kopie.md`, `story-040-nachweis-vorlauf-und-fensterende.md`, `story-043-golden-run.md`
