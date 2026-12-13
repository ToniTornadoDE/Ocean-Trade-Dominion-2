# Story 023: Nachholen in Zeitscheiben

> **Epic**: Simulationskern
> **Status**: Complete
> **Layer**: Foundation
> **Type**: Integration
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-13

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

- [x] **AC-10** GIVEN zwei Zustände mit gleichen Entitäten in umgekehrter Einfügefolge, WHEN `SZ` auf beiden läuft, THEN sind die Prüfsummen gleich.
- [x] **AC-30** GIVEN `SZ`, WHEN es einmal sekundenweise live und einmal als Nachholen mit Scheibenenden nach 1, 7 und allen Ereignissen läuft, THEN sind alle Prüfsummen gleich, E ist 0, und jede Scheibe endet am Ereignisrand.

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

- `src/kern/nachholen.gd` (neu)
- `src/kern/ereignis_lauf.gd` (kleine Ergänzung: `schritt()`, `bis()` nutzt es)
- `tests/integration/simulationskern/simulationskern_nachholen_scheiben_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/simulationskern/simulationskern_nachholen_scheiben_test.gd` — must exist and pass

**Status**: [x] Created, passing (Suite 1025 Tests, Exit 0)

---

## Dependencies

- Depends on: `story-012-sz-standardszenario-fixture.md`, `story-014-pruefsumme.md`, `story-017-terminkalender-und-sekundengrenze.md`, `story-019-zustandsmaschine-und-annahmeregeln.md`, `story-022-planungsformeln.md`
- Unlocks: `story-024-ereignisstrom-puffer-und-ueberspringen.md`, `story-026-fork-tiefe-kopie.md`, `story-040-nachweis-vorlauf-und-fensterende.md`, `story-043-golden-run.md`

---

## Completion Notes

- AC-10: `test_ac10_umgekehrte_einfuegefolge_gleiche_summe`. AC-30: `test_ac30_scheibenenden_nach_1_7_und_allen_ereignissen` (3 Fälle; Prüfsummen je Ereignissekunde gleich live und Nachholen, E 0, `laufender_schluessel()` nach jeder Scheibe null). AC-58 Zustandsteil: `test_ac58_zustand_nach_sz_ohne_tag_listen`. Dazu: Abwesenheit 0, leere Warteschlange, Mindestfortschritt bei Budget 0, Invarianten im Testbau.
- Entscheidung: `Nachholen` ist eine eigene Klasse, nicht in `kern.gd` verdrahtet (Kern besitzt noch keine Warteschlange/Lauf). `Kern.auf_zielzeit_vorruecken` und `scheiben_geplant()` bleiben Platzhalter, bis die Zusammenführung des Kerns `Nachholen` verdrahtet (offen, keine Story benannt).
- Entscheidung: `EreignisLauf.schritt()` ergänzt, weil `bis()` nur ganze Sekunden abarbeitet und Scheibenenden nach 1 Ereignis sonst nicht möglich sind.
- SZ hat 5 Ereignisse: Scheibenende nach 7 und nach allen ist dasselbe (1 Scheibe); nach 1 sind es 6 (5 Ereignisse plus Sprung zur Zielzeit).
- Der Abschnitt `kern` (Besitz-Zähler, V10) wird hier nicht geschrieben; die Prüfsumme im Test läuft über die Systemabschnitte.

### Unabhängiges Review und story-done (2026-12-13, Sprint 8)
**Review**: APPROVED WITH SUGGESTIONS. **story-done**: COMPLETE. AC-10 und AC-30 durch Tests belegt, Suite 1167 Tests, Exit 0. **Reviewed by**: lead-programmer (Review und story-done von der Review-Instanz).
- Vorschlag: `EreignisLauf.schritt()` liefert `SCHRITT_VERSCHOBEN` (Überlauf `ereignisse_je_sekunde_max`); der Pfad läuft in `Nachholen.scheibe_rechnen` (`nachholen.gd` Z. 98 bis 105) ohne eigenen Test mit Scheibenende nach einer Verschiebung.
- Information: `Kern.auf_zielzeit_vorruecken` bleibt Platzhalter, bis die Zusammenführung des Kerns `Nachholen` verdrahtet; keine Story benannt.
