# Story 001: Modulhülle `KiReederei`, Abschnitt `ki` v1 und Startzustand

> **Epic**: KI-Reederei
> **Status**: Complete
> **Layer**: Feature
> **Type**: Integration
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-15

## Context

**GDD**: `design/gdd/ki-reederei.md` (Zustand `ki`, Z.71)
**Requirement**: `TR-ki-007`; Teil von `TR-ki-001` (Besitzer 2 im MVP)
**ADR Governing Implementation**: ADR-0005 (§1, §2, §6); ADR-0002 §8

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: `@abstract` (4.5) in eigener Zeile vor `class_name`; explizites `return` in allen Pfaden typisierter Überschreibungen (4.7).

Entscheidung technical-director (2026-12-15): echte Modulhülle statt Platzhalter oder optionaler Kern-Stelle; `KiStub` bleibt unter `tests/support/`. Die Hülle schreibt das endgültige Format v1 (`grundsatz_seit` je Besitzer). Das Ereignis `ki_zug` (Art-ID 30, Phase 60) meldet sie noch nicht an: Es braucht einen Phaseneintrag in den Regeldaten und Zuglogik, sonst meldet der Start `ereignisphase_fehlt` oder plant leere Züge.

---

## Acceptance Criteria

- [x] **AC-1** `src/systeme/ki/ki_reederei.gd` erbt von `Fachsystem`, `schluessel()` ist `ki`, `version()` ist 1; `kommandoarten()` und `ereignisarten()` sind leer.
- [x] **AC-2** `startzustand_anlegen` legt `grundsatz_seit` für Besitzer 2 an (Startwert nach GDD; fehlt er dort, als GDD-Aufgabe melden statt raten).
- [x] **AC-3** `abschnitt_schreiben`/`abschnitt_lesen` bitgleich im Rundlauf; unbekannte Version liefert `false`.
- [x] **AC-4** Architektur-Scan (simulationskern/059) ohne Ausnahme für `src/systeme/ki/`; kein Import aus `tests/support/`.

## Out of Scope

- `ki_zug`, Zuglogik, Lesezugriffe nach TR-ki-008, Budget `ki_zug_us`; `ereignisse/014` AC-17 (S19-A9) wartet auf die Zug-Story. Änderungen an `design/` und `docs/`.

## Files

- `src/systeme/ki/ki_reederei.gd` (neu)
- `tests/unit/simulationskern/simulationskern_architektur_scan_systeme_test.gd` (nur `ERLAUBT`-Eintrag `"ki": []`)
- `tests/unit/ki/ki_modulhuelle_test.gd` (neu)

## Test Evidence

**Story Type**: Integration
**Status**: [x] erfüllt: `tests/unit/ki/ki_modulhuelle_test.gd` (8 Tests grün), Scan-Test grün (6/6, Stand HEAD e5ec4b80)

## Dependencies

- Depends on: `production/epics/identitaet/story-001-modulhuelle-abschnitt-und-startzustand.md`
- Unlocks: `production/epics/host/story-026-spielstart-mit-echten-systemen-und-regeldaten.md`

## Completion Notes
**Completed**: 2026-12-15
**Criteria**: 4/4 passing (AC-1 bis AC-3 je durch Tests in `tests/unit/ki/ki_modulhuelle_test.gd`, AC-4 durch den Architektur-Scan simulationskern/059 ohne Ausnahme für `src/systeme/ki/`)
**Deviations**: None
**Test Evidence**: `tests/unit/ki/ki_modulhuelle_test.gd`; Gesamtsuite im Lauf der Bahn D: 3001 Fälle, einzige Failure fremd (`schiffe_ladung.gd:Linie`, laut Koordinator veraltet; Scan auf HEAD grün)
**Reviewed by**: self, no independent review (/code-review-Phasen selbst ausgeführt: Standards, Architektur, Testbarkeit ohne Befund; Engine-Helper nicht gestartet)
**Run result**: N/A — Logic-/Integrationsstory ohne sichtbare Ausgabe

## Calls beyond the design
- Konstruktor `KiReederei` nimmt die Besitzerliste der Gründung als Parameter (Muster Wirtschaft); Gruendung trägt keine Besitzerliste, host/026 muss sie übergeben. Besitzer 0 und Doppelte zählen nicht. · kept 2026-12-15
- Abschnittsformat v1 (Feldreihenfolge von mir gewählt, Fachreihenfolge nach GDD AC-4): [Anzahl, je Besitzer: Besitzer, Beim Laden, Bei Stau]; negative Zeitpunkte und unsortierte Besitzer werden abgelehnt. · kept 2026-12-15
- Startzustand der Hülle: je KI-Besitzer `grundsatz_seit` Beim Laden und Bei Stau mit 0 (GDD Regel 11). · kept 2026-12-15
- `kommando_pruefen` lehnt jedes Kommando ab (`unbekannte_art`); Kommando- und Ereignisaufrufe sind Fehlaufrufe über `fehler_melden` (Muster Identität). · kept 2026-12-15
- Zusätzliche öffentliche Lesemethoden für die Tests (besitzer(), grundsatz_seit(b, fach)). · kept 2026-12-15
