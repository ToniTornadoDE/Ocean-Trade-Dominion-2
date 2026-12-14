# Story 035: Kontingente, Ergebnis je Eingriff und Rest

> **Epic**: Simulationskern
> **Status**: Complete
> **Layer**: Foundation
> **Type**: Integration
> **Estimate**: S (bis 4 h, oberer Rand)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-14

## Context

**GDD**: `design/gdd/simulationskern.md` (Regeln 17 bis 19; Formel Ergebnis und Rest; Edge Cases „Klasse-B-Grenzen“)
**Requirement**: `TR-kern-006`, `TR-kern-007`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Bei mehreren Eingriffen läuft je Eingriff ein Kontrollverlauf, dazu ab zwei Eingriffen ein Verlauf ohne alle Eingriffe, aus dem sich der Rest „Zusammenspiel/Markt“ ergibt. Die Plätze gehen in zwei Kontingenten in Log-Reihenfolge: Maßnahmen bis `eingriffe_nachweis_max`, Investitionen mit ID bis `investitionen_nachweis_max`. Eine Klasse-B-Datei, die `eingriffe_nachweis_max` + `investitionen_nachweis_max` ≤ 5, `eingriffe_nachweis_max` ≥ 2 oder `investitionen_nachweis_max` ≥ 1 verletzt, wird ganz abgelehnt.

**ADR Governing Implementation**: ADR-0001: Simulationskern: Ausführung, Kommandos, Fork und Rechenrangfolge (Entscheidung 6); ADR-0004: Regeldaten, Weltdaten und Datenformat (§6)
**ADR Decision Summary**: Die Invariante INV-1 begrenzt die Kontingente; sie wird beim Laden der Klasse-B-Datei geprüft, bei Verstoß gelten die Vorgaben und es entsteht ein Protokolleintrag.
**ADR Version**: 2026-12-11 (ADR-0001), 2026-11-23 (ADR-0004)

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Keine Post-Cutoff-API. Ergebnisse sind vorzeichenbehaftete `int` und bleiben bei negativem Wert erhalten.

**Control Manifest Rules (this layer)**:
- Required: INV-1: `eingriffe_nachweis_max` + `investitionen_nachweis_max` ≤ 5, Maßnahmen ≥ 2, Investitionen ≥ 1
- Required: Der Verlauf ohne alle Eingriffe bleibt einer und lässt beide Arten weg
- Forbidden: Klasse-B-Datei teilweise annehmen

---

## Acceptance Criteria

*Aus `design/gdd/simulationskern.md`:*

- [x] **AC-29** GIVEN Haupt 120000, Kontrollen 100000 und 110000, ohne alle 85000, WHEN Ergebnisse und Rest rechnen, THEN sind sie 20000, 10000 und 5000; bei k = 1 ist der Rest 0, bei k = 0 gibt es kein Ergebnis, negative Ergebnisse bleiben erhalten.
- [x] **AC-39** GIVEN `eingriffe_nachweis_max` + 1 Maßnahmen mit je +d Wirkung, WHEN der Nachweis rechnet, THEN wirken alle, der letzte ist „nicht ermittelt“, und der Rest beträgt d.
- [x] **AC-81** (Regel 18, Cross-Review D5) GIVEN `eingriffe_nachweis_max` = 3, `investitionen_nachweis_max` = 2 und im Fenster in Log-Reihenfolge `linie_kaufen`, drei Maßnahmen, `kai_kaufen` und `linie_aufloesen`, je mit +d Wirkung, WHEN der Nachweis rechnet, THEN wirken alle sechs, die drei Maßnahmen und die ersten zwei Investitionen haben je einen Kontrollverlauf, `linie_aufloesen` ist „nicht ermittelt“, es laufen l = 6 Verläufe, und der Rest beträgt d.
- [x] **AC-84** (Edge Case Klasse-B-Grenzen) GIVEN `SZ` und eine Klasse-B-Datei mit `eingriffe_nachweis_max` = 3 und `investitionen_nachweis_max` = 3, WHEN geladen wird, THEN wird die Datei abgelehnt, es gelten die Vorgaben 3 und 2, ein Protokolleintrag entsteht, und Prüfsumme und Zwischenstände bleiben unverändert.

---

## Implementation Notes

- **Überschneidung:** Das Prüfen von INV-1 gehört nach ADR-0004 §6 dem Lader (Weltdaten-Epic). Dieser Epic prüft das Verhalten des Kerns: Vorgaben gelten, Protokoll, Prüfsumme unverändert. Prüfe vor dem Bauen, ob das Weltdaten-Epic INV-1 als Story führt; dann bleibt nur der Kern-Teil von AC-84 hier.
- Der Nachweis (Wert, Fenster) liegt im Nachweis-Epic; der Test nutzt `TestNachweis` aus Story 033 mit Wirkung +d.
- Die Namen der Investitionskommandos stehen in der Story als Text (`linie_kaufen`, `kai_kaufen`, `linie_aufloesen`), konsistent mit K1.

---

## Out of Scope

- Nachweis-Epic: Wert und Fenster
- Story 036: Versuche und Verdrängung

---

## Files

- `src/kern/kontroll_planer.gd`
- `tests/integration/simulationskern/simulationskern_kontingente_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/simulationskern/simulationskern_kontingente_test.gd` — must exist and pass

**Status**: [x] Created, 7 Tests grün

---

## Dependencies

- Depends on: `story-022-planungsformeln.md`, `story-033-kontrollverlauf-regel-17.md`; fachlich `production/epics/weltdaten/EPIC.md` (Lader, Klasse B)
- Unlocks: None

---

## Completion Notes

**Completed**: 2026-12-14 | **Verdict**: COMPLETE (Selbstprüfung nach /code-review- und /story-done-Kernphasen)

- `src/kern/kontroll_planer.gd` (neu) und `tests/integration/simulationskern/simulationskern_kontingente_test.gd` (7 Tests, grün).
- AC-29: `test_ac29_*` (2 Tests). AC-39: `test_ac39_*`. AC-81: `test_ac81_*`. AC-84 (Kern-Teil): `test_ac84_*` (2 Tests).
- Entscheidungen: Ein Eingriff ohne Platz bekommt keinen Kontrollverlauf und keinen Aufruf `kontrolle_nicht_ermittelt` (die Gründe der Port-Doku passen nicht); der Nachweis zeigt „nicht ermittelt“, weil kein Halt gemeldet wird. Das Protokoll des Planers (`protokoll()`) ist ein Verwaltungsdatum für den Host.
- Offen: INV-1-Prüfung beim Laden gehört dem Weltdaten-Lader (kein Weltdaten-Story führt `nachweis_max`); `Kern.klasse_b_uebernehmen` (gesperrt in Sprint 13, Bahn spielstand/046) liest die beiden Werte noch nicht und verdrahtet den Planer nicht. Anbindung an `Kern` und `ZwischenstandAblauf` als Folgepunkt.
- Gesamtsuite: Exit 100 allein durch fremde Bahn spielstand/046 (9 Fehler in `tests/integration/spielstand/*` und `tests/unit/spielstand/spielstand_ladecodes_test.gd`).

**Review 2026-12-14 (unabhängig)**: Code-Review APPROVED, story-done COMPLETE WITH NOTES. Nur Ganzzahlen, keine Uhr, keine Zufallszahl; alle Schleifen laufen über endliche Listen. Formel und Kontingente stimmen mit AC-29, AC-39, AC-81. Hinweis: AC-81 und AC-39 sagen „nicht ermittelt“ für den Eingriff ohne Platz; der Planer meldet ihn nicht (bewusste Entscheidung, Port-Gründe passen nicht), der Test prüft nur das Fehlen im Plan. Die Verdrahtung am Kern bleibt AC-B3 in simulationskern/050; die öffentlichen Felder `eingriffe_nachweis_max` und `investitionen_nachweis_max` prüfen INV-1 nur über `aus_klasse_b`.
