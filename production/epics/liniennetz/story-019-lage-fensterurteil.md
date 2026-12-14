# Story 019: `lage`: Fenster- und Frühurteil

> **Epic**: Liniennetz und Takt
> **Status**: Complete
> **Layer**: Core
> **Type**: Logic
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-14

## Context

**GDD**: `design/gdd/liniennetz-und-takt.md` (Formulas `lage`; Edge Cases „Abwesenheit, Pausen“)
**Requirement**: `TR-liniennetz-008`, `TR-liniennetz-009`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Die Lage wird gelesen, nie gespeichert. Diese Story baut den Teil, der aus den Fenstern `abstaende` urteilt: `zu_langsam` über die Fenstersumme bei vollem Fenster und über das Frühurteil (kleinster Eintrag über der Schwelle), dazu `wird_gemessen` und `im_takt`, und auf der längsten Stufe `unterbesetzt` statt `hinkt`. Der Stillstand und `ohne_schiffe` folgen in Story 020.

**ADR Governing Implementation**: ADR-0005: Fachsystem-Modulvertrag (§3, Lesesichten als reine Funktionen)
**ADR Decision Summary**: Berechnete Lesesichten sind reine Funktionen des Snapshots ohne Wirkung auf Zähler, Zufallsindex oder Fehlerzähler.
**ADR Version**: 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Das größte Produkt ist `summe · 1000` mit höchstens rund 5,2 · 10^13; 64-Bit-`int` reicht, es wird nicht dividiert und nicht in `float` gewandelt (TR-liniennetz-009).

**Control Manifest Rules (this layer)**:
- Required: Reine Funktion; kein Schreiben in den Zustand
- Forbidden: `float`, Division in der Bedingung (Vergleiche über Multiplikation)
- Guardrail: `lage_schwelle_pm` und N kommen aus den Regeldaten

---

## Acceptance Criteria

*Aus `design/gdd/liniennetz-und-takt.md`, auf diese Story zugeschnitten:*

- [x] **AC-24** GIVEN `takt_s` 21600, N = 6, mindestens ein Schiff, `letzte_abfahrt` innerhalb von 43200 s, andere Richtung mit vollem Fenster im Soll, WHEN `lage` rechnet, THEN ergeben die Fenstersummen 151200 und 162000 `im_takt`, 162001 und 172800 `hinkt`.
- [x] **AC-25** GIVEN nur 5 Einträge (21600 viermal, 500000 einmal) und `letzte_abfahrt` innerhalb von 43200 s, WHEN `lage` rechnet, THEN ist sie `wird_gemessen`.
- [x] **AC-29** GIVEN ein volles Fenster aus fünfmal 21600 und einmal 100000 (Summe 208000), andere Richtung mit vollem Fenster im Soll, WHEN `lage` liest, THEN ist sie `hinkt`; nach 6 weiteren Abständen von je 21600 ist sie `im_takt`.
- [x] **AC-81** GIVEN N = 6, ein Schiff, `letzte_abfahrt` innerhalb von `2 · takt_s`, andere Richtung mit vollem Fenster im Soll, WHEN `lage` rechnet, THEN ergibt die Fenstersumme 648006 bei `takt_s` 86400 `unterbesetzt` und bei 43200 `hinkt`; die Summe 648000 bei 86400 ergibt `im_takt`.
- [x] **AC-86** GIVEN `takt_s` 21600, N = 6, ein Schiff, `letzte_abfahrt` innerhalb von 43200 s, andere Richtung leer, WHEN `lage` mit dem Fenster [27001], [27000] beziehungsweise [30000, 21600, 30000] rechnet, THEN ist sie `hinkt`, `wird_gemessen` beziehungsweise `wird_gemessen`; bei `takt_s` 86400 und dem Fenster [108001] ist sie `unterbesetzt`.

---

## Implementation Notes

*Aus der Formel der GDD:*

- Bedingung Fenster: `anzahl = N` und `summe · 1000 > anzahl · takt_s · (1000 + lage_schwelle_pm)`.
- Bedingung Frühurteil: `anzahl ≥ 1` und `min(abstaende) · 1000 > takt_s · (1000 + lage_schwelle_pm)`.
- Jede Richtung wird einzeln geprüft; `zu_langsam` gilt, wenn eine Richtung es auslöst. Die Stillstandsbedingung (dritte Alternative) ergänzt Story 020 an derselben Funktion; die Funktion nimmt dafür `t_jetzt` und `schiffe_zugeteilt` schon als Parameter.
- Die längste Stufe ist `max(takt_stufen_s)` aus den Regeldaten, nicht die letzte der Liste.

---

## Out of Scope

- Story 020: Stillstand, `ohne_schiffe`, `lage_grund`, Wechsel nach dem Taktwechsel
- Story 022: Auslieferung in der Lesesicht

---

## Files

- `src/systeme/liniennetz/lage/lage_urteil.gd`
- `tests/unit/liniennetz/liniennetz_lage_fenster_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/liniennetz/liniennetz_lage_fenster_test.gd` — must exist and pass

**Status**: [x] `tests/unit/liniennetz/liniennetz_lage_fenster_test.gd`, 8 Tests grün

---

## Dependencies

- Depends on: `production/epics/liniennetz/story-002-taktstufen-und-planungsformeln.md`, `production/epics/liniennetz/story-013-abfahrt-erfolgt-und-abstaende.md`
- Unlocks: `production/epics/liniennetz/story-020-lage-stillstand-und-grund.md`

---

## Completion Notes

**Completed**: 2026-12-14
**Criteria**: 5/5 erfüllt (AC-24, AC-25, AC-29, AC-81, AC-86). Der Satz „bei `takt_s` 86400 und `t_jetzt − letzte_abfahrt` 172801 ist sie `unterbesetzt`“ in AC-81 der GDD ist Stillstand und gehört zu Story 020.
**Tests**: `tests/unit/liniennetz/liniennetz_lage_fenster_test.gd`, 8 Tests grün. Gesamtsuite: 1736 Tests, 1 fremder Fehlschlag (`simulationskern_ports_hinaus_test`, Kommando-Test; Bahn K, `src/kern/kommando.gd` in Arbeit).
**Entscheidungen**:
- `LageUrteil.lage(hin, zurueck, takt_s, laengster_takt_s, fenster_n, schwelle_pm, t_jetzt, schiffe_zugeteilt)` ist statisch und rein; das Enum `LageUrteil.Lage` enthält `OHNE_SCHIFFE` schon für Story 020.
- `t_jetzt` und `schiffe_zugeteilt` stehen im Kopf, bleiben bis Story 020 ungenutzt (`@warning_ignore("unused_parameter")`).
- Die Regeldaten (`laengster_takt_s`, N, Schwelle) reicht der Aufrufer ein; die Anbindung an `liniennetz.gd` ist gesperrt und gehört zu Story 022/020.
**Abweichungen**: keine.
