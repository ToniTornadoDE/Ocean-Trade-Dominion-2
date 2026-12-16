# Story 066: Determinismus durch den echten Kern: Live, Nachholen, Laden und Fork mit allen produktiven Systemen

> **Epic**: Simulationskern
> **Status**: Ready
> **Layer**: Foundation
> **Type**: Integration
> **Estimate**: M (etwa 1 Tag)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-16 (angelegt durch producer, Planung Sprint 21; Befund B6, Einordnung S20-A2)

## Context

**GDD**: `design/gdd/simulationskern.md` (Regeln 1 bis 5, 20 bis 22, 25, 26)
**Requirement**: `TR-kern-001`, `TR-kern-008`, `TR-kern-010`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Befund B6 (`production/sprints/sprint-020-td-befunde.md`): Die Determinismus-Tests der Systeme laufen über Testläufer wie `SrLauf`, nicht über `Kern.fork`, `Kern.laden_starten` und die Journal-Wiedergabe. Story 058 deckt Fork und Journal-Wiedergabe nur mit Testsystemen ab; der Golden Run (043) prüft nicht Live gegen Nachholen gegen Laden. Mit dem in Sprint 19 fehlenden E2E-Test durch den echten Kern ist das die größte Beweislücke vor Prüfpunkt A.

**ADR Governing Implementation**: ADR-0001 (Determinismus, Nachholen, Fork); ADR-0008 (Test- und Messinfrastruktur); ADR-0005 §1 und §8 (Verdrahtung, Nachtrag 2026-12-16)
**ADR Decision Summary**: Der Kern ist ganzzahlig und deterministisch; Live, Nachholen in Zeitscheiben und Laden mit Journal-Wiedergabe ergeben dieselbe Prüfsumme. Ein Fork mit Ersatz-Seed ändert den Hauptverlauf nicht. Fachsysteme holen fremde APIs nur über `apis_verdrahten`.
**ADR Version**: 2026-12-13 (ADR-0001, Last Verified); 2026-12-07 (ADR-0008, Last Verified); 2026-12-11 (ADR-0005, Last Verified; Nachtrag 2026-12-16)

**Engine**: Godot 4.7.2 | **Risk**: LOW
**Engine Notes**: Keine Post-Cutoff-API; headless.

---

## Acceptance Criteria

- [ ] **AC-1** Mit SZ-M und den produktiven Systemen (Liniennetz, Schiffe, Engpass, Fracht, Wirtschaft) ergeben ein Live-Lauf über N Tage, ein Nachholen über dieselbe Zeit sowie Sichern, Laden und Weiterlaufen dieselbe Prüfsumme. N steht im Test als benannte Konstante.
- [ ] **AC-2** Ein `Kern.fork` mit eigenem Kommando ändert Prüfsumme, Log und Schlange des Hauptverlaufs nicht. Ein Journal-Kommando nach dem Laden ergibt dieselbe Prüfsumme wie live.
- [ ] **AC-3** Der Test deckt die E2E-Kette Ankunft, Laden, Abliefern und Erlös ab und schließt den offenen DoD-Punkt aus Sprint 19.
- [ ] **AC-4** Der Test baut den Kern ohne Testläufer (`SrLauf`) und ohne Setzaufrufe des Hosts; Engpass erhält die `WirtschaftApi` über das Register (engpass/037).

---

## Implementation Notes

- Der Test baut den Kern selbst auf; er hängt nicht am Startweg des Epics Einstieg.
- Findet der Test einen Fehler in einem Fachsystem, hält die Story an und meldet ihn; sie schreibt nicht in `src/systeme/`.
- Laufzeit im Blick behalten: N so wählen, dass mindestens zwei Stichtage und eine Ablieferung im Lauf liegen.

---

## Out of Scope

- Messung am Gerät
- Brennpunkte-Determinismus (brennpunkte/018)
- Änderungen an `design/` und `docs/`

---

## Files

- `tests/integration/simulationskern/simulationskern_determinismus_echter_kern_test.gd` (neu)
- `tests/support/` nur lesend; ein neuer Aufbau-Helfer, falls nötig, unter `tests/support/simulationskern/`

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/simulationskern/simulationskern_determinismus_echter_kern_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Dependencies

- Depends on: `production/epics/wirtschaft/story-026-integration-fracht-erloes.md` (Complete), `production/epics/engpass/story-037-wirtschaftapi-ueber-apis-verdrahten.md` (sonst bricht der Test, sobald 037 die Setzmethode entfernt)
- Unlocks: keine
