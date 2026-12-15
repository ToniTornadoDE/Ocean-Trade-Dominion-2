# Story 001: Modulhülle `Investitionen`, Abschnitt `investitionen` v1 und leerer Startzustand

> **Epic**: Investitionen und Netzstile
> **Status**: Ready
> **Layer**: Feature
> **Type**: Integration
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-15 (angelegt durch technical-director, Entscheidung zu host/024 AC-2, Lücke A; weitere Stories über `/create-stories investitionen`)

## Context

**GDD**: `design/gdd/investitionen-und-netzstile.md` (Zustand `investitionen`, Regel 15)
**Requirement**: `TR-investitionen-009`, Teil von `TR-investitionen-010` (Reihenfolge nach `identitaet`)
**ADR Governing Implementation**: ADR-0005 (§1, §2, §6)

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: `@abstract` (4.5) in eigener Zeile vor `class_name`; explizites `return` in allen Pfaden typisierter Überschreibungen (4.7).

Entscheidung technical-director (2026-12-15): echte Modulhülle statt Platzhalter oder optionaler Kern-Stelle. Die Hülle schreibt das endgültige Format v1 (sortierte Regionslisten je Besitzer). Die vier Kaufkommandos und der Startbesitz (Linie, Schiff, Zuteilung) folgen in späteren Stories; ihre Kommandoarten meldet die Hülle noch nicht an, damit keine Art ohne Prüfung und Wirkung im Kern steht.

---

## Acceptance Criteria

- [ ] **AC-1** `src/systeme/investitionen/investitionen.gd` erbt von `Fachsystem`, `schluessel()` ist `investitionen`, `version()` ist 1; `kommandoarten()` und `ereignisarten()` sind leer.
- [ ] **AC-2** `startzustand_anlegen` legt je Besitzer der Gründung eine leere, sortierte Regionsliste an (Heimatregion aus `identitaet_lesen()` folgt mit der Story zum Startbesitz).
- [ ] **AC-3** `abschnitt_schreiben`/`abschnitt_lesen` bitgleich im Rundlauf; unbekannte Version liefert `false`.
- [ ] **AC-4** Architektur-Scan (simulationskern/059) ohne Ausnahme für `src/systeme/investitionen/`.

## Out of Scope

- Kaufkommandos, `kauf_vorpruefen`, Lesesicht mit Preisen, Startbesitz; Änderungen an `design/` und `docs/`.

## Files

- `src/systeme/investitionen/**` (neu)
- `tests/unit/investitionen/` (neu)

## Test Evidence

**Story Type**: Integration
**Status**: [ ] offen

## Dependencies

- Depends on: `production/epics/identitaet/story-001-modulhuelle-abschnitt-und-startzustand.md`
- Unlocks: `production/epics/host/story-026-spielstart-mit-echten-systemen-und-regeldaten.md`
