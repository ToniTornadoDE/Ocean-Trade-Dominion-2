# Story 013: Auswahl der Schiffe beim Senken der Schiffszahl

> **Epic**: Schiffe und Reisen
> **Status**: Complete
> **Layer**: Core
> **Type**: Logic
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-14

## Context

**GDD**: `design/gdd/schiffe-und-reisen.md` (Core Rules 6; AC-17)
**Requirement**: `TR-schiffe-004`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Bei niedrigerem Soll scheiden Schiffe in dieser Reihenfolge aus: wartet auf Abfahrt (späteste reservierte Zeit zuerst), wartet auf Kai, am Kai, Überführung, fährt; innerhalb einer Gruppe die größte `quelle` zuerst. Diese Story baut die Auswahl als reine Funktion, ohne Zustandsänderung.

**ADR Governing Implementation**: ADR-0005: Fachsystem-Modulvertrag (§3, §4)
**ADR Decision Summary**: Berechnete Auswahlen sind reine Funktionen des Zustands und deterministisch; Gleichstand bricht eine feste Regel.
**ADR Version**: 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Keine post-cutoff APIs. Stabiler Vergleich über Gruppe, Zeit und `quelle`; kein `Dictionary`-Durchlauf.

**Control Manifest Rules (this layer)**:
- Required: Feste Reihenfolge
- Forbidden: `Dictionary`-Iteration für die Reihenfolge; Zufall
- Guardrail: Keine Methode länger als 40 Zeilen

---

## Acceptance Criteria

*Aus `design/gdd/schiffe-und-reisen.md`:*

- [x] **AC-17** GIVEN L mit S1 Fährt, S2 Überführung, S3 Am Kai, S4 Wartet auf Kai, S5 Wartet auf Abfahrt bis T + 43200, S6 Wartet auf Abfahrt bis T + 21600, S7 Fährt, WHEN `soll` in je eigenem Lauf von 7 auf 6, 5, 4, 3, 2, 1, 0 gesenkt wird, THEN kommt je Lauf das nächste Schiff der Folge S5, S6, S4, S3, S2, S7, S1 hinzu.
- [x] GIVEN zwei Schiffe in Wartet auf Abfahrt mit gleicher reservierter Zeit, WHEN gesenkt wird, THEN scheidet das mit der größeren `quelle` zuerst aus.

---

## Implementation Notes

- Gruppenrang: Wartet auf Abfahrt 0, Wartet auf Kai 1, Am Kai 2, Überführung 3, Fährt 4. Schiffe, die schon `ausscheidend` sind, zählen nicht zu den zugeteilten und kommen in der Auswahl nicht vor.
- Der Gruppenrang steht als benannte Tabelle im Code, nicht als verstreute Zahlen.
- Wirkung der Auswahl (sofort unzugeteilt oder `ausscheidend`) liefern die Stories 022 und 023.

---

## Out of Scope

- Story 022: sofort unzugeteilt, Posten zurück, `kai_verlassen`
- Story 023: `ausscheidend` markieren und zurückholen

---

## Files

- `src/systeme/schiffe/zuteilung_auswahl.gd` (Erweiterung aus Story 012)
- `tests/unit/schiffe/schiffe_auswahl_senken_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/schiffe/schiffe_auswahl_senken_test.gd` — must exist and pass

**Status**: [x] `tests/unit/schiffe/schiffe_auswahl_senken_test.gd`, 6 Tests grün

---

## Dependencies

- Depends on: `story-012-auswahl-beim-erhoehen.md`
- Unlocks: `story-014-zuteilung-vorschau.md`, `story-022-senken-anwenden-und-linie-bedient.md`, `story-023-ausscheiden-und-zurueckholen.md`

---

## Completion Notes

- `ZuteilungAuswahl.senken(abschnitt, linie, soll) -> Array[Schiff]`, Rangtabelle `SENKEN_RANG`, Vergleich `_scheidet_frueher_aus` (Rang, spätere `t_abfahrt`, größere `quelle`); kein Dictionary-Durchlauf.
- AC-17 und Gleichstand: `test_ac17_folge_je_lauf`, `test_gleiche_zeit_groessere_quelle_zuerst`.
- Entscheidungen: kein `besitzer`-Parameter (die Linie bestimmt die Schiffe); `soll < 0` wirkt wie 0; Zustand UNZUGETEILT auf einer Linie wird übergangen. Distanzbehandlung (Lane F) nicht berührt.
- Test-first: Test und Code im selben Schritt geschrieben; ein getrennter roter Lauf fehlt.
