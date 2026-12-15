# Story 017: Kai-Zuweisung, Löschen, Laden und Beginn der Liegezeit

> **Epic**: Schiffe und Reisen
> **Status**: Complete
> **Layer**: Core
> **Type**: Integration
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-15

## Context

**GDD**: `design/gdd/schiffe-und-reisen.md` (Core Rules 9, 10; Formulas: Liegezeit; AC-25, AC-35 Zeile 10)
**Requirement**: `TR-schiffe-001`, `TR-schiffe-002`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Erhält ein Schiff den Kai (bei `am_kai` oder über den Rückruf `kai_zugewiesen`), beginnt die Liegezeit, und Löschen und Laden stehen fest: Zuerst gibt es die Posten ab, die hier aussteigen (`ladung_abgeben`), dann fragt es so viel Ladung an, wie Platz frei ist (`ladung_holen(hafen, linie, richtung, frei)`), bei `frei` 0 entfällt die Anfrage. Dann plant es `liegezeit_ende` bei `liegezeit_s`. Am Wendehafen gilt für die Anfrage die Richtung der nächsten Abfahrt.

**ADR Governing Implementation**: ADR-0005: Fachsystem-Modulvertrag (§8 Fachaufrufe, Wiedereintritt)
**ADR Decision Summary**: Der einzige erlaubte Wiedereintritt ist Schiffe → Engpass `kai_freigeben` löst `kai_zugewiesen` bei Schiffe aus; Schiffe darf im Rückruf keinen weiteren `kai_anfragen` für dasselbe Paar (Besitzer, Hafen) auslösen. Tiefengrenze 4 Ebenen (Vorschlag) als Test-Invariant.
**ADR Version**: 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Keine post-cutoff APIs. Der Rückruf ist ein direkter, synchroner Aufruf auf `SchiffeApi`; kein Signal.

**Control Manifest Rules (this layer)**:
- Required: Einziger Wiedereintritt Engpass → Schiffe `kai_zugewiesen`; Tiefengrenze als Test-Invariant
- Forbidden: Weiteres `kai_anfragen` für dasselbe Paar im Rückruf; Signale
- Guardrail: Lade-Reihenfolge wendet Fracht an (`lade_regeln`), nicht dieses System

---

## Acceptance Criteria

*Aus `design/gdd/schiffe-und-reisen.md`:*

- [x] **AC-25** GIVEN K in Richtung `hin` mit Posten 60 TEU (Ausstieg 2) und 40 TEU (Ausstieg 3), WHEN es an Zwischenhafen 2 den Kai in Sekunde t erhält und `FN-Double` 70 TEU liefert, THEN kommt in Sekunde t zuerst `ladung_abgeben` für 60 TEU, dann `ladung_holen(2, L, hin, 80)`; `ladung_teu` ist 110, `liegezeit_ende` t + 1980, und ein erst bei t + 100 eintreffender Posten führt zu keinem weiteren `ladung_holen`.
- [x] GIVEN ein Schiff in der Warteschlange, WHEN es den Kai über `kai_zugewiesen` erhält, THEN löscht und lädt es erst in diesem Augenblick (Zeile 10 des Zustandsübergangs), und am Wendehafen ist `richtung` die der nächsten Abfahrt.
- [x] GIVEN die Freigabe eines Kais mit zwei wartenden Schiffen, WHEN `kai_zugewiesen` das erste Schiff erreicht, THEN löst das Schiff im Rückruf kein `kai_anfragen` für dasselbe Paar (Besitzer, Hafen) aus, und die Tiefe des Aufrufbaums bleibt höchstens 4.

---

## Implementation Notes

- Die Posten im Schiff bleiben in der Reihenfolge, in der sie geliefert wurden; `ladung_abgeben` bekommt sie unverändert in Kennung, Menge und Ausstiegshafen (AC-32).
- Gültig ist ein Posten, dessen Ausstiegshafen auf der Linie in Fahrtrichtung nach dem aktuellen Hafen liegt; am Wendehafen zählt die Richtung der nächsten Abfahrt.
- `liegezeit_s` rechnet Story 002 mit der Zahl der gelöschten und geladenen TEU. Prüfung und Rückgabe überzähliger Posten liefert Story 018.
- Im Szenario mit `FN-Double` liefert das Double die Posten nur beim ersten Aufruf je `(hafen, linie, richtung, frei)`.

---

## Out of Scope

- Story 018: Prüfung gelieferter Posten gegen `frei` und Ausstiegshafen
- Story 019: Ende der Liegezeit und Abfahrt
- Epic `fracht`: Inhalt der Ladung und `lade_regeln`

---

## Files

- `src/systeme/schiffe/schiffe_kai.gd`
- `src/systeme/schiffe/schiffe_system.gd` (Erweiterung)
- `src/systeme/schiffe/schiffe_ankunft.gd` (Aufruf von `SchiffeKai.beginnen` bei `am_kai`, aus 016)
- `src/systeme/schiffe/schiffe_zuteilung.gd` (Aufruf bei Zuteilung am Kai, aus 016)
- `tests/integration/schiffe/schiffe_kai_zugewiesen_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/schiffe/schiffe_kai_zugewiesen_test.gd` — must exist and pass

**Status**: [x] Vorhanden und grün (8 Tests)

---

## Dependencies

- Depends on: `story-002-zeitformeln-reise-liegezeit-halt.md`, `story-006-doubles-und-fixtures-fuer-integration.md`, `story-016-ankunft-und-kai-anfrage.md`; `production/epics/fracht/story-002-modulgeruest-und-api.md` (`FrachtApi`); `production/epics/engpass/story-003-modulhuelle-api-und-anmeldung.md` (`EngpassApi`; der Rückruf `kai_zugewiesen` kommt im Test vom `EG-Double` aus Story 006)
- Unlocks: `story-018-ladung-pruefen-und-zurueckgeben.md`, `story-019-liegezeit-ende-und-abfahrt-reservieren.md`
- Vermerk 2026-12-13 (technical-director): Die Abhängigkeit auf das ganze Epic `fracht` ist auf die Stories eingeengt, die diese Story wirklich braucht (API, Lesesicht, Meldung oder fertiges System laut Klammerangabe). Das ganze Epic enthielt Stories, die selbst wieder auf diese Story warten, und schloss damit einen Zyklus im Abhängigkeitsgraphen.
- Vermerk 2026-12-13 (technical-director): Die Abhängigkeit auf das ganze Epic `engpass` ist auf `production/epics/engpass/story-003-modulhuelle-api-und-anmeldung.md` eingeengt. Diese Story braucht nur die Schnittstelle `EngpassApi`; im Test spricht sie mit dem `EG-Double` aus Story 006. Das ganze Epic enthielt Stories, die selbst auf Stories dieses Epics warten (Engpass Story 004 auf Story 006, Engpass Story 025 auf Story 017), und schloss damit Zyklen über Epic-Grenzen.

## Completion Notes
**Completed**: 2026-12-15
**Criteria**: 3/3 passing, keine DEFERRED
**Deviations**: None. Die Logik (`schiffe_kai.gd`, Verdrahtung, `liegezeit_ende` in `geplante_ereignisse`) steckte schon in 7b0b3c87 (schiffe/016); 017 ergänzt den Test der Tiefengrenze und die Files-Liste. `liegezeit_ende` behandelt schiffe/019.
**Test Evidence**: `tests/integration/schiffe/schiffe_kai_zugewiesen_test.gd` (AC-25: `test_ac25_loescht_dann_laedt_und_plant_das_liegezeitende`; Story-AC 2: `test_wartendes_schiff_laedt_erst_bei_der_zuweisung`, `test_am_wendehafen_gilt_die_richtung_der_naechsten_abfahrt`; Story-AC 3: `test_rueckruf_loest_kein_weiteres_kai_anfragen_aus`, `test_rueckruf_haelt_die_tiefengrenze_von_vier_ein` mit gemessener Tiefe 3). Gesamtsuite: 2901 Tests, 0 Fehler, Exit 0.
**Reviewed by**: self, no independent review (Engine-Helfer von /code-review nicht gestartet: kein Agent-Werkzeug; Engine-Review NOT ASSESSED)
**Hinweis**: Der Test der Tiefengrenze war nicht rot startbar, weil die Logik schon committet ist.

## Calls beyond the design
- none beyond the design
