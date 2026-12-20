# Story 008: S6 Linienwahl: Hub, offene Ladung und Kaufschwelle

> **Epic**: KI-Reederei
> **Status**: Complete
> **Layer**: Feature
> **Type**: Logic
> **Estimate**: L (1 bis 2 Tage)
> **Manifest Version**: 2026-12-20
> **Last Updated**: 2026-12-20

## Context

**GDD**: `design/gdd/ki-reederei.md` (Regeln 5 S6, 6; Formel „Offene Ladung und Kaufschwelle“ Z.192–207; Edge Case „`offen(z)` genau `ki_schwelle_teu`“; AC-11 Z.483, AC-13 Z.485, AC-15 Z.487–495)
**Requirement**: `TR-ki-004`, `TR-ki-005`, `TR-ki-008`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

S6 baut den Stern um den Hub: Ziel ist ein Hafen in einer erschlossenen Region ohne eigene Linie [Hub, Ziel], mit `offen(z)` ≥ `ki_schwelle_teu`; gewählt wird das größte `offen`, dann die kürzere Distanz, dann die kleinere Kennung. Ist das beste Ziel nicht gedeckt, fällt S6 nicht zurück; S7 nur ohne jedes Ziel, sonst S8. Die Kette AC-15 prüft S4, S1 und S6 im Zusammenspiel.

**ADR Governing Implementation**: ADR-0005 (§4, §7); ADR-0001 (Ganzzahl)
**ADR Decision Summary**: wie story-006; `linie_kaufen` trägt den Kaufpreis in den Nutzdaten und vergibt eine `quelle`.
**ADR Version**: ADR-0005 2026-12-11; ADR-0001 2026-12-13

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Nur `int`; Lesesichten tief kopiert; typisierte Rückgaben mit explizitem `return` (4.7).

**Control Manifest Rules (Core Layer)**:
- Required: KI sendet höchstens ein Kommando je Zug — Z.351; `kauf_vorpruefen` ≤ 4 je Zug — Z.353.
- Required: Leserechte nach ADR-0005 §7 — Z.338.

---

## Acceptance Criteria

*Aus `design/gdd/ki-reederei.md`, auf diese Story zugeschnitten:*

- [x] **AC-11** (Z.483) GIVEN `KI-Welt` nach AC-8, Seam bei +3700 mit `kasse` 30 000 000, Welt-Ladung 70 TEU an 7 mit Ziel 5 und x TEU an 5 mit Ziel 7, dazu 500 TEU Welt-Ladung an 7 mit Ziel 6 und 500 TEU Ladung von Besitzer 1 an 7 mit Ziel 5 (beide zählen nicht), WHEN der Zug +7200 läuft, THEN: bei x = 49 ist `offen(7)` 119, S6 greift nicht, S7 gibt `region_erschliessen(5)`; bei x = 50 ist `offen(7)` 120, der Zug gibt `linie_kaufen([5, 7], 0)` mit `quelle` 20 971 522, `kasse` danach 28 000 000.
- [x] **AC-13** (Z.485) GIVEN `KI-Welt`, alle Regionen von Besitzer 2 erschlossen, `kasse` 100 000 000, Welt-Ladung je 150 TEU zwischen 5 und 10 sowie zwischen 7 und 10, vom `KI-Double` gekaufte Linien auf Stufe 0 ohne Fehlbestand, ohne freies Schiff, ohne Engpass und ohne wartende eigene Ladung, WHEN der nächste Zug läuft, THEN: bei [5, 6], [7, 8], [7, 9] ist der Hub 7 → `linie_kaufen([7, 10], 0)`; bei [5, 6], [5, 7], [7, 8] gewinnt der Heimathafen → `linie_kaufen([5, 10], 0)`; bei [5, 6], [7, 8], [7, 11], [9, 8], [9, 11] gewinnt die kleinere Kennung → `linie_kaufen([7, 10], 0)`.
- [x] **AC-15** (Z.487–495) GIVEN `KI-Kette`, WHEN die Züge +3600 bis +18 000 laufen, THEN gilt in dieser Reihenfolge je genau ein Kommando: +3600 `schiff_kaufen(5, K)` (`quelle` 20 971 522, `kasse` 22 800 000); +7200 `schiffszahl_setzen(20 971 520, 2)` (22 800 000); +10 800 `linie_kaufen([5, 7], 0)` (`quelle` 20 971 523, 20 800 000); +14 400 `schiff_kaufen(5, K)` (`quelle` 20 971 524, 13 600 000); +18 000 `schiffszahl_setzen(20 971 523, 1)` (13 600 000).

---

## Implementation Notes

- `offen(z) = welt_wartend(z, hub) + welt_wartend(hub, z)`, nur Welt-Ladung (Besitzer 0) des Hafenpaars.
- S6-Bedingung `kasse ≥ linie_preis + kaufpreis(ki_klasse) + ki_reserve` und Linienzahl < `linien_max`; Nutzdaten über `Investitionen.linie_nutzdaten`.
- Hub: meiste aktive KI-Linien, dann Heimathafen, dann kleinere Kennung.
- Die Teile von AC-12 mit S8 liegen in story-009.

---

## Out of Scope

- S8 und AC-12 (story-009).

---

## Open Points

- `welt_wartend(a, b)` gibt die Fracht-Lesesicht heute nicht her (siehe story-005, Implementation Notes). Ohne die Fracht-Ergänzung ist AC-11 (Ladung von Besitzer 1 zählt nicht) nicht herstellbar.

---

## Files

- `src/systeme/ki/ki_pruefleiter.gd` (ändern: S6), `src/systeme/ki/ki_formeln.gd` (ändern: `offen`, Hub)
- `src/systeme/ki/ki_reederei.gd` (ändern: `linienregeln_setzen`), `src/host/host_systeme.gd` (fremd, 5 Zeilen: reicht `linien_max` und `start_takt_stufe` an die KI)
- `tests/unit/ki/ki_s6_linie_test.gd` (neu), `tests/integration/ki/ki_kette_test.gd` (neu, AC-15)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/ki/ki_s6_linie_test.gd`, `tests/integration/ki/ki_kette_test.gd` — must exist and pass

**Status**: [x] Erstellt, grün: `tests/unit/ki/ki_s6_linie_test.gd` (17 Fälle), `tests/integration/ki/ki_kette_test.gd` (2 Fälle)

---

## Dependencies

- Depends on: `production/epics/ki/story-007-s1-zuteilen-s4-schiff-und-klasse.md`, `production/epics/investitionen/story-008-linie-kaufen.md`, `production/epics/fracht/story-032-lesesicht-welt-ladung-je-hafen-und-ziel.md`
- Unlocks: `production/epics/ki/story-009-s8-kreditluecke.md`

---

## Completion Notes

- AC-11: `test_ac11_x50_*`, `test_ac11_x49_*` (Unit); AC-12 a bis e (Wahl, kein Rückfall, Kassengrenze 27 600 000/27 599 999) und AC-13 (Hub, Heimathafen, kleinere Kennung) ebenfalls im Unit-Test. AC-15: `ki_kette_test` im echten Kern (Kommandos, `quelle`, Kasse je Zug).
- Entscheidung: `linien_max` (Liniennetz) und `start_takt_stufe` (Investitionen) sind für die KI nicht lesbar. Sie kommen als Zahlen über `KiReederei.linienregeln_setzen`, vom Host in `host_systeme.gd` gesetzt (Vorbild `kais_max_setzen`); ohne sie ist `linien_max` 0 und S6 greift nie (fail-closed).
- Greift S6 mit Ziel, aber ohne Kauf (Kasse, Vorprüfung, Port), läuft S7 nicht (GDD Regel 6); bei `linien_max` erreicht oder ohne Ziel läuft S7.
- Offen: AC-12 mit S8 (Kreditaufnahme bei 27 599 999) liegt in story-009; hier nur die Vormerkung `erster_kassenmangel`.
- Abschluss (Koordinator, 2026-12-20): Review (cavecrew-reviewer): 0 blocker, 0 major, 4 minor; AC-11 im echten Kern ergänzt, fehlender Schiffspreis in S6 und S4 meldet ki_schiffspreis_fehlt; zwei Minors (negative Werte, stiller Ausfall ohne Regeldaten) bewusst fail-closed belassen. Host reicht linien_max und start_takt_stufe per linienregeln_setzen herein (Muster kais_max_setzen). Eigene Läufe grün: unit/integration ki, integration host, einstieg, spielstand, prognose, nachweis, investitionen, ereignisse, simulationskern, unit simulationskern.
