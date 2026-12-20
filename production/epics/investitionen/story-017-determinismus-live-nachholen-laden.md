# Story 017: Determinismus: Live, Nachholen, Speichern und Laden; Stilmaß ohne Wirkung

> **Epic**: Investitionen und Netzstile
> **Status**: Ready
> **Layer**: Feature
> **Type**: Integration
> **Estimate**: M (4 bis 8 h)
> **Manifest Version**: 2026-12-19
> **Last Updated**: 2026-12-20 (angelegt mit `/create-stories investitionen`)

## Context

**GDD**: `design/gdd/investitionen-und-netzstile.md` (Regeln 17, 18; AC-24, AC-34)
**Requirement**: `TR-investitionen-012`, `TR-investitionen-011` (Stilmaß nicht in der Prüfsumme), `TR-investitionen-009`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Das System zieht keinen Zufall und plant keine Ereignisse. Szenario `IN` muss deshalb live, in einem Stück nachgeholt und mit Speichern und Laden an Tag 4 bitgleiche Prüfsumme, Log und Abschnitt `investitionen` ergeben. Außerdem zeigt die Story, dass die Stilmaß-Schwellen nur das gelesene Etikett ändern und nie die Simulation.

**ADR Governing Implementation**: ADR-0008: Test- und Messinfrastruktur (§4 Determinismus-Läufe headless); ADR-0002 (Speichern und Laden); ADR-0001 (Ganzzahl-Pflicht, Nachholen)
**ADR Decision Summary**: Determinismus wird headless mit dem echten Kern und Fake-Speicher geprüft; derselbe Code schreibt Prüfsumme und Wertbaum, und ein Laden ergibt denselben Zustand. E und jeder System-Zähler werden einzeln geprüft.
**ADR Version**: ADR-0008 2026-12-07; ADR-0002 2026-12-16; ADR-0001 2026-12-13

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Fließkomma-Scan (ADR-0008) über `src/systeme/investitionen/` ohne Ausnahme.

**Control Manifest Rules (this layer)**:
- Required: Die CI prüft E und jeden System-Zähler einzeln.
- Forbidden: Kein Fachsystem verwendet `OS`, `Time`, `Engine` oder einen `Node`.
- Guardrail: Ableitung nach dem Laden ist Teil der Ladezeit (`load_first_ms` 3 000).

---

## Acceptance Criteria

*Aus `design/gdd/investitionen-und-netzstile.md`, auf diese Story zugeschnitten:*

- [ ] **AC-34** GIVEN Szenario `IN`, WHEN es dreimal headless läuft, einmal live, einmal in einem Stück nachgeholt und einmal mit Speichern und Laden an Tag 4, THEN sind P, Log und `investitionen` in allen Läufen bitgleich. Das System zieht 0 Zufallswerte, plant 0 Ereignisse, und E ist 0.
- [ ] **AC-24** GIVEN Szenario `IN` zweimal, einmal mit `IN0` und einmal mit `stil_min_linien` 1, `stil_min_haefen` 2, `stil_direkt_max_pm` 0 und `stil_hub_min_pm` 1, WHEN beide 7 Tage laufen, THEN sind P, Log, Hauptbuch und alle Abschnitte bitgleich; nur das gelesene Etikett unterscheidet sich. Der Abschnitt `investitionen` enthält kein Stilmaß. 1000 Lesungen des Stilmaßes lassen P und E unverändert.

---

## Implementation Notes

*Aus ADR-0008 §4 und ADR-0002:*

- Szenario `IN` mit KI-Double (Kauf an Tag 3) aus Story 004; die Läufe nutzen die vorhandenen Determinismus-Helfer des Kerns (simulationskern/066).
- Die zweite Regeldaten-Variante in AC-24 lädt über den echten Lader; die Werte liegen innerhalb der Wertebereiche aus Story 002.

---

## Out of Scope

- Simulationskern: Golden-Run in Chrome und Safari (simulationskern/043).

---

## Files

- `tests/integration/investitionen/investitionen_determinismus_test.gd` (neu)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/investitionen/investitionen_determinismus_test.gd`

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/investitionen/story-010-lesesicht-und-kauf-vorpruefen.md`, `production/epics/investitionen/story-011-kommandoregistrierung-und-eingriffs-ids.md`, `production/epics/investitionen/story-012-ki-kaeufe-und-kaufzeitpunkt.md`, `production/epics/simulationskern/story-066-determinismus-durch-den-echten-kern.md`
- Unlocks: None
