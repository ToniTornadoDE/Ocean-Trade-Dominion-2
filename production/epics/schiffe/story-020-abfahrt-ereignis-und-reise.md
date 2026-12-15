# Story 020: Ereignis `abfahrt`, Reise und `planungsnummer`

> **Epic**: Schiffe und Reisen
> **Status**: Complete
> **Layer**: Core
> **Type**: Logic
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-15

## Context

**GDD**: `design/gdd/schiffe-und-reisen.md` (Core Rules 12, 13; Edge Cases „Daten und Grenzen“; AC-27, AC-42)
**Requirement**: `TR-schiffe-001`, `TR-schiffe-003`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Das Ereignis `abfahrt` legt das Schiff ab: Es beginnt eine Reise über den nächsten Abschnitt, plant `ankunft` bei `t_start + reise_s` und ruft beim Ablegen am Wendehafen `abfahrt_erfolgt`. Jedes geplante Abfahrtsereignis trägt die `planungsnummer` des Schiffs; ein Ereignis mit veralteter Nummer tut nichts und ist kein Fehler.

**ADR Governing Implementation**: ADR-0005: Fachsystem-Modulvertrag (§5 Ereignisse, §8 Fehlaufrufe)
**ADR Decision Summary**: Veraltete Ereignisse verwirft das System über die `planungsnummer`; der Kern braucht kein Löschen geplanter Ereignisse. Erschöpfte Zähler und Zeiten außerhalb des Bereichs lassen den Zustand und erhöhen E um 1.
**ADR Version**: 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Keine post-cutoff APIs. `t` darf höchstens 2^33 − 1 sein; ein Ereignis darüber wird vom Kern nicht geplant.

**Control Manifest Rules (this layer)**:
- Required: Fehlaufrufe über `Kern.fehler_melden`; ein veraltetes Ereignis zählt nicht als Fehler
- Forbidden: Löschen geplanter Ereignisse; Zufall
- Guardrail: Reisezähler 32 Bit je Schiff

---

## Acceptance Criteria

*Aus `design/gdd/schiffe-und-reisen.md`:*

- [x] **AC-27** GIVEN ein Schiff Wartet auf Abfahrt mit `planungsnummer` 5 und ein `abfahrt`-Ereignis mit Nummer 4, WHEN es läuft, THEN bleibt der Zustand, es gibt keine Reise und kein `abfahrt_erfolgt`, und E bleibt unverändert.
- [x] **AC-42 (Teil 1)** GIVEN S1 Wartet auf Abfahrt mit erschöpftem Reisezähler, WHEN `abfahrt` läuft, THEN entsteht weder Reise noch Ereignis, E steigt um 1, der Zustand bleibt, und es gibt kein `abfahrt_erfolgt`.
- [x] **AC-42 (Teil 2)** GIVEN K über 100 sm, WHEN die Abfahrt bei 8589919591 beziehungsweise 8589919592 läuft, THEN ist `t_ankunft` 8589934591 und geplant, beziehungsweise es wird nichts geplant, E steigt um 1, und der Zustand bleibt.
- [x] GIVEN ein Schiff, das am Wendehafen ablegt, WHEN `abfahrt` läuft, THEN ruft es genau einmal `abfahrt_erfolgt`; am Zwischenhafen ruft es keines, und die Reise trägt die Kennung (`quelle`, Zähler).

---

## Implementation Notes

- Die Prüfung der `planungsnummer` steht am Anfang der Behandlung, vor jeder Zustandsänderung.
- Der Zähler der Reisen ist je Schiff und beginnt bei 0; eine Überführung zählt wie jede Reise (Story 015). Bei 2^32 Reisen je Schiff gilt der Fall des Kerns: keine Reise und kein Ereignis.
- Wartet das Schiff auf Abfahrt, wird es bei `abfahrt` Fährt (Zeile 17); wartet es nicht (Zwischenhafen oder Abfahrt jetzt), wurde es schon in Story 019 Fährt, und `abfahrt` führt nur noch die Reise aus.

---

## Out of Scope

- Story 019: Reservieren der Abfahrt
- Story 025: Neuplanung bei Taktwechsel und Storno

---

## Files

- `src/systeme/schiffe/schiffe_abfahrt.gd`
- `src/systeme/schiffe/schiffe_abfahrt.gd.uid`
- `src/systeme/schiffe/schiffe_system.gd` (`geplante_ereignisse` plant `abfahrt` für Wartet auf Abfahrt; `ereignis_behandeln` leitet `abfahrt` weiter)
- `tests/unit/schiffe/schiffe_abfahrt_test.gd`
- `tests/unit/schiffe/schiffe_abfahrt_test.gd.uid`
- `src/systeme/schiffe/schiffe_liegezeit_ende.gd` (Entscheidung 2026-12-15: immer Wartet auf Abfahrt)
- `tests/integration/schiffe/schiffe_liegezeit_ende_test.gd`
- `production/epics/schiffe/story-019-liegezeit-ende-und-abfahrt-reservieren.md` (Vermerk)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/schiffe/schiffe_abfahrt_test.gd` — must exist and pass

**Status**: [x] `tests/unit/schiffe/schiffe_abfahrt_test.gd`, 8 Tests, grün

---

## Dependencies

- Depends on: `story-002-zeitformeln-reise-liegezeit-halt.md`, `story-005-datenmodell-schiff-posten-reise.md`, `story-019-liegezeit-ende-und-abfahrt-reservieren.md`; `production/epics/liniennetz/story-013-abfahrt-erfolgt-und-abstaende.md` (`abfahrt_erfolgt`)
- Unlocks: `story-021-umlauf-durchlauf.md`, `story-025-abfahrten-neu-takt-und-storno.md`
- Vermerk 2026-12-13 (technical-director): Die Abhängigkeit auf das ganze Epic `liniennetz` ist auf die Stories eingeengt, die diese Story wirklich braucht (API, Lesesicht, Meldung oder fertiges System laut Klammerangabe). Das ganze Epic enthielt Stories, die selbst wieder auf diese Story warten, und schloss damit einen Zyklus im Abhängigkeitsgraphen.

## Completion Notes
**Completed**: 2026-12-15
**Criteria**: 4/4 passing (AC-27 `test_ac27_veraltete_nummer_tut_nichts`; AC-42 Teil 1 `test_ac42_erschoepfter_zaehler_ist_fehlaufruf`; AC-42 Teil 2 `test_ac42_zeitgrenze_genau_und_darueber`; Wendehafen/Zwischenhafen `test_ac24_ablegen_am_wendehafen_meldet_abfahrt_erfolgt`, `test_zwischenhafen_ruft_kein_abfahrt_erfolgt`; Plan `test_geplante_ereignisse_plant_abfahrt_fuer_wartende`). AC-24 zweiter Teil (T+22800, `t_ankunft` T+37800) belegt. Das Ablegen bei `t_abfahrt == jetzt` und am Zwischenhafen läuft über `abfahrt` (`tests/integration/schiffe/schiffe_liegezeit_ende_test.gd`, Zeilen 13 und 14, AC-23 Kette `liegezeit_ende` dann `abfahrt`).
**Deviations**: Vermerk 2026-12-15 (Entscheidung des Koordinators, nach GDD Regel 11, AC-23, AC-37 und ADR-0005): Story-Notiz „wurde es schon in Story 019 Fährt“ entfällt; 019 setzt immer Wartet auf Abfahrt, `abfahrt` legt ab und ruft `abfahrt_erfolgt` genau einmal (nur am Wendehafen). `schiffe_liegezeit_ende.gd` und sein Test mussten dafür geändert werden.
**Test Evidence**: tests/unit/schiffe/schiffe_abfahrt_test.gd
**Reviewed by**: self, no independent review (Engine-Helfer nicht startbar in dieser Bahn)

## Calls beyond the design
- `abfahrt` für ein unbekanntes Schiff ist ein Fehlaufruf (`schiffe_abfahrt_fehlaufruf`); ein Schiff, das nicht mehr wartet, behandelt das Ereignis wie eine veraltete Nummer (still) · kept 2026-12-15
- Wendehafen = erster oder letzter Hafen der Folge (`abschnitt` 0 oder letzter); nur dort `abfahrt_erfolgt` · kept 2026-12-15
- Reisezähler gilt als erschöpft bei `reisezaehler > Kennungen.ZAEHLER_MAX`; Zähler 2^32−1 trägt noch eine Reise · kept 2026-12-15
