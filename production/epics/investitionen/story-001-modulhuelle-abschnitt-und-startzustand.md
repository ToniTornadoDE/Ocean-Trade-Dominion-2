# Story 001: Modulhülle `Investitionen`, Abschnitt `investitionen` v1 und leerer Startzustand

> **Epic**: Investitionen und Netzstile
> **Status**: Complete
> **Layer**: Feature
> **Type**: Integration
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-15

## Context

**GDD**: `design/gdd/investitionen-und-netzstile.md` (Zustand `investitionen`, Regel 15)
**Requirement**: `TR-investitionen-009`, Teil von `TR-investitionen-010` (Reihenfolge nach `identitaet`)
**ADR Governing Implementation**: ADR-0005 (§1, §2, §6)

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: `@abstract` (4.5) in eigener Zeile vor `class_name`; explizites `return` in allen Pfaden typisierter Überschreibungen (4.7).

Entscheidung technical-director (2026-12-15): echte Modulhülle statt Platzhalter oder optionaler Kern-Stelle. Die Hülle schreibt das endgültige Format v1 (sortierte Regionslisten je Besitzer). Die vier Kaufkommandos und der Startbesitz (Linie, Schiff, Zuteilung) folgen in späteren Stories; ihre Kommandoarten meldet die Hülle noch nicht an, damit keine Art ohne Prüfung und Wirkung im Kern steht.

---

## Acceptance Criteria

- [x] **AC-1** `src/systeme/investitionen/investitionen.gd` erbt von `Fachsystem`, `schluessel()` ist `investitionen`, `version()` ist 1; `kommandoarten()` und `ereignisarten()` sind leer.
- [x] **AC-2** `startzustand_anlegen` legt je Besitzer der Gründung eine leere, sortierte Regionsliste an (Heimatregion aus `identitaet_lesen()` folgt mit der Story zum Startbesitz).
- [x] **AC-3** `abschnitt_schreiben`/`abschnitt_lesen` bitgleich im Rundlauf; unbekannte Version liefert `false`.
- [x] **AC-4** Architektur-Scan (simulationskern/059) ohne Ausnahme für `src/systeme/investitionen/`.

## Out of Scope

- Kaufkommandos, `kauf_vorpruefen`, Lesesicht mit Preisen, Startbesitz; Änderungen an `design/` und `docs/`.

## Files

- `src/systeme/investitionen/investitionen.gd` (neu)
- `tests/unit/simulationskern/simulationskern_architektur_scan_systeme_test.gd` (nur `ERLAUBT`-Eintrag `"investitionen": []`)
- `tests/unit/investitionen/investitionen_modulhuelle_test.gd` (neu)

## Test Evidence

**Story Type**: Integration
**Status**: [x] erfüllt: `tests/unit/investitionen/investitionen_modulhuelle_test.gd` (8 Tests grün), Scan-Test grün (6/6, Stand HEAD e5ec4b80)

## Dependencies

- Depends on: `production/epics/identitaet/story-001-modulhuelle-abschnitt-und-startzustand.md`
- Unlocks: `production/epics/host/story-026-spielstart-mit-echten-systemen-und-regeldaten.md`

## Completion Notes
**Completed**: 2026-12-15
**Criteria**: 4/4 passing (AC-1 bis AC-3 je durch Tests in `tests/unit/investitionen/investitionen_modulhuelle_test.gd`, AC-4 durch den Architektur-Scan simulationskern/059 ohne Ausnahme für `src/systeme/investitionen/`)
**Deviations**: None
**Test Evidence**: `tests/unit/investitionen/investitionen_modulhuelle_test.gd`; Gesamtsuite im Lauf der Bahn D: 3001 Fälle, einzige Failure fremd (`schiffe_ladung.gd:Linie`, laut Koordinator veraltet; Scan auf HEAD grün)
**Reviewed by**: self, no independent review (/code-review-Phasen selbst ausgeführt: Standards, Architektur, Testbarkeit ohne Befund; Engine-Helper nicht gestartet)
**Run result**: N/A — Logic-/Integrationsstory ohne sichtbare Ausgabe

## Calls beyond the design
- Konstruktor `Investitionen` nimmt die Besitzerliste der Gründung als Parameter (Muster Wirtschaft); Gruendung trägt keine Besitzerliste, host/026 muss sie übergeben. Besitzer 0 und Doppelte zählen nicht. · kept 2026-12-15
- Abschnittsformat v1 (Feldreihenfolge von mir gewählt, im Dateikopf): [Anzahl Besitzer, je Besitzer: Besitzer, Anzahl Regionen, Regionen aufsteigend]; das Lesen lehnt unsortierte oder doppelte Werte und Restfelder ab. · kept 2026-12-15
- Startzustand der Hülle: je Besitzer eine leere Regionsliste; die Heimatregion folgt mit der Startbesitz-Story. · kept 2026-12-15
- `kommando_pruefen` lehnt jedes Kommando ab (`unbekannte_art`); Kommando- und Ereignisaufrufe sind Fehlaufrufe über `fehler_melden` (Muster Identität). · kept 2026-12-15
- Zusätzliche öffentliche Lesemethoden für die Tests (besitzer(), regionen(b)). · kept 2026-12-15
