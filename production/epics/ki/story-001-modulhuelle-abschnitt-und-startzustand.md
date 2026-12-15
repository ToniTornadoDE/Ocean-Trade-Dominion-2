# Story 001: Modulhülle `KiReederei`, Abschnitt `ki` v1 und Startzustand

> **Epic**: KI-Reederei
> **Status**: Ready
> **Layer**: Feature
> **Type**: Integration
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-15 (angelegt durch technical-director, Entscheidung zu host/024 AC-2, Lücke A; weitere Stories über `/create-stories ki`)

## Context

**GDD**: `design/gdd/ki-reederei.md` (Zustand `ki`, Z.71)
**Requirement**: `TR-ki-007`; Teil von `TR-ki-001` (Besitzer 2 im MVP)
**ADR Governing Implementation**: ADR-0005 (§1, §2, §6); ADR-0002 §8

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: `@abstract` (4.5) in eigener Zeile vor `class_name`; explizites `return` in allen Pfaden typisierter Überschreibungen (4.7).

Entscheidung technical-director (2026-12-15): echte Modulhülle statt Platzhalter oder optionaler Kern-Stelle; `KiStub` bleibt unter `tests/support/`. Die Hülle schreibt das endgültige Format v1 (`grundsatz_seit` je Besitzer). Das Ereignis `ki_zug` (Art-ID 30, Phase 60) meldet sie noch nicht an: Es braucht einen Phaseneintrag in den Regeldaten und Zuglogik, sonst meldet der Start `ereignisphase_fehlt` oder plant leere Züge.

---

## Acceptance Criteria

- [ ] **AC-1** `src/systeme/ki/ki_reederei.gd` erbt von `Fachsystem`, `schluessel()` ist `ki`, `version()` ist 1; `kommandoarten()` und `ereignisarten()` sind leer.
- [ ] **AC-2** `startzustand_anlegen` legt `grundsatz_seit` für Besitzer 2 an (Startwert nach GDD; fehlt er dort, als GDD-Aufgabe melden statt raten).
- [ ] **AC-3** `abschnitt_schreiben`/`abschnitt_lesen` bitgleich im Rundlauf; unbekannte Version liefert `false`.
- [ ] **AC-4** Architektur-Scan (simulationskern/059) ohne Ausnahme für `src/systeme/ki/`; kein Import aus `tests/support/`.

## Out of Scope

- `ki_zug`, Zuglogik, Lesezugriffe nach TR-ki-008, Budget `ki_zug_us`; `ereignisse/014` AC-17 (S19-A9) wartet auf die Zug-Story. Änderungen an `design/` und `docs/`.

## Files

- `src/systeme/ki/**` (neu)
- `tests/unit/ki/` (neu)

## Test Evidence

**Story Type**: Integration
**Status**: [ ] offen

## Dependencies

- Depends on: `production/epics/identitaet/story-001-modulhuelle-abschnitt-und-startzustand.md`
- Unlocks: `production/epics/host/story-026-spielstart-mit-echten-systemen-und-regeldaten.md`
