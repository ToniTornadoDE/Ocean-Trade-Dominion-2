# Story 014: Wirkung von `takt_setzen`

> **Epic**: Liniennetz und Takt
> **Status**: Complete
> **Layer**: Core
> **Type**: Integration
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-14

## Context

**GDD**: `design/gdd/liniennetz-und-takt.md` (Core Rule 10; Edge Cases „Takt ändern“; AC-16, AC-34, AC-62, AC-63, AC-88)
**Requirement**: `TR-liniennetz-004`, `TR-liniennetz-006`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Ein geänderter Takt gilt sofort. `takt_setzen` setzt die neue Stufe, leert die Fenster `abstaende` beider Richtungen, setzt `takt_seit` auf die Kommandosekunde und meldet `takt_geaendert(linie)` genau einmal und synchron an Schiffe und Reisen. Die Neuberechnung der Zeiten wartender Schiffe holt Schiffe danach über `abfahrten_neu` (Stories 015 und 016); `takt_setzen` plant selbst kein Ereignis.

**ADR Governing Implementation**: ADR-0005: Fachsystem-Modulvertrag (§4, §8); ADR-0001 Entscheidung 5
**ADR Decision Summary**: Die Eingriffs-ID von `takt_setzen` steht nur im Kommando, im Log und im Nachweis-Eintrag. Meldungen wie `takt_geaendert` sind direkte Aufrufe und keine Ereignisarten.
**ADR Version**: 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Zustand wird zuerst vollständig geändert, dann gemeldet; der Aufruf an Schiffe sieht bereits den neuen Zustand (AC-62).

**Control Manifest Rules (this layer)**:
- Required: `kommando_anwenden` in Phase 255 mit vollständig wiederholter Prüfung
- Forbidden: Meldungen nie als Kern-Ereignisse; keine Eingriffs-ID im Zustand
- Guardrail: Ein abgelehntes Kommando löst keine Meldung aus

---

## Acceptance Criteria

*Aus `design/gdd/liniennetz-und-takt.md`, auf diese Story zugeschnitten:*

- [x] **AC-16** GIVEN Stufe 3, beide Fenster gefüllt, `letzte_abfahrt` 1794100000 und n = 0, WHEN `takt_setzen` auf Stufe 1 angenommen ist, THEN ist die Stufe 1, beide Fenster sind leer, `letzte_abfahrt` bleibt und die nächste Reservierung bei 1794110000 ergibt 1794143200.
- [x] **AC-34** GIVEN eine aktive Linie, Stufe 3, Eingriffs-ID 9, WHEN `takt_setzen` auf Stufe 1 angenommen ist, THEN kam `takt_geaendert` genau einmal im selben Kommando und es wurde kein Ereignis geplant.
- [x] **AC-62 (Teil Meldung)** GIVEN das `SR-Double`, WHEN `takt_setzen` angenommen ist, THEN sind Stufe und Fenster schon geändert, wenn `takt_geaendert(linie)` eintrifft.
- [x] **AC-63 (Teil `takt_setzen`)** GIVEN ein abgelehntes `takt_setzen`, WHEN es eintrifft, THEN erreicht das `SR-Double` keine Meldung.
- [x] **AC-88** GIVEN `takt_s` 86400, `letzte_gefahren` 1794038000 und `takt_setzen` auf Stufe 3 in Sekunde 1794110000, WHEN `abfahrt_erfolgt` bei 1794110001 und danach bei 1794131601 läuft, THEN ist `takt_seit` 1794110000, `abstaende` bleibt nach dem ersten Aufruf leer und enthält nach dem zweiten 21600. WHEN stattdessen eine Abfahrt in der Kommandosekunde vor dem Kommando läuft und die nächste bei 1794131600, THEN enthält `abstaende` 21600.

- [x] **AC-B1 (Anbindung)** (erledigt 2026-12-14, Test `test_ab1_kommando_anwenden_ruft_die_wirkung_mit_kommandosekunde`) `Liniennetz.kommando_anwenden` ruft `TaktSetzenWirkung` statt `takt_stufe = ...` direkt. Offen: `src/systeme/liniennetz/liniennetz.gd` war für diese Story gesperrt (019 und 023 arbeiten parallel daran). Nachzuholen als kleine Änderung: Feld `_takt_wirkung: TaktSetzenWirkung = TaktSetzenWirkung.new(_takt_pruefung)` in `_init` und im Zweig `ART_TAKT_SETZEN` von `kommando_anwenden`: `_takt_wirkung.anwenden(zustand(), _schiffe, linie, kommando.besitzer, _nutz_ganzzahl(kommando, NUTZ_STUFE, -1), kommando.zeitstempel)`; dazu ein Test am Kern, der `takt_setzen` über `kommando_anwenden` prüft (Meldung einmal, Fenster leer, `takt_seit` = Zeitstempel).

---

## Implementation Notes

*Aus Core Rule 10 und Edge Cases:*

- Reihenfolge der Wirkung: Stufe setzen, Fenster beider Richtungen leeren, `takt_seit` setzen, danach melden. `letzte_abfahrt` bleibt unberührt.
- Die Eingriffs-ID liest die Wirkung nicht; sie bleibt im Kommando-Objekt des Kerns.
- Die Zeitprüfung „Abstand zählt nur, wenn die vorige Abfahrt nicht vor `takt_seit` liegt“ sitzt in Story 013; diese Story stellt `takt_seit` bereit und prüft den Randfall mit der Kommandosekunde (AC-88).
- Der Aufruf `takt_geaendert` geht über die `SchiffeApi` aus dem Konstruktor (Matrix: Liniennetz → Schiffe).

---

## Out of Scope

- Story 015 und 016: `abfahrten_neu`
- Story 020: Lage direkt nach dem Kommando (AC-47)
- Story 008: Prüfkette

---

## Files

- `src/systeme/liniennetz/wirkung/takt_setzen_wirkung.gd`
- `tests/integration/liniennetz/liniennetz_takt_setzen_wirkung_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/liniennetz/liniennetz_takt_setzen_wirkung_test.gd` — must exist and pass

**Status**: [x] Created, 8 Tests grün (einzeln gelaufen)

---

## Dependencies

- Depends on: `production/epics/liniennetz/story-008-takt-setzen-pruefkette.md`, `production/epics/liniennetz/story-011-abfahrt-reservieren-zeit.md`, `production/epics/liniennetz/story-013-abfahrt-erfolgt-und-abstaende.md`
- Unlocks: `production/epics/liniennetz/story-015-abfahrten-neu-taktwechsel.md`, `production/epics/liniennetz/story-020-lage-stillstand-und-grund.md`


---

## Completion Notes

**Stand 2026-12-14 (/dev-story, Sprint 14):**
- Neu: `src/systeme/liniennetz/wirkung/takt_setzen_wirkung.gd` (`TaktSetzenWirkung.anwenden(zustand, schiffe, linie, besitzer, stufe, t_kommando)`, Muster wie `LinieAufloesenWirkung`), Test `tests/integration/liniennetz/liniennetz_takt_setzen_wirkung_test.gd` (8 Tests).
- Eigene Entscheidung: Die Wirkung wiederholt die Prüfkette selbst und liefert den Grund oder `&""`; `schiffe` darf null sein. Die Kommandosekunde ist ein Parameter (`kommando.zeitstempel`).
- AC-88 läuft über die vorhandene `AbfahrtGefahren` (013); sie musste nicht geändert werden.
- Offen: AC-B1 (Anbindung in `liniennetz.gd`, gesperrt). Bis dahin setzt der Kern bei `takt_setzen` nur die Stufe, ohne Fenster, `takt_seit` und Meldung. Status deshalb In Progress.
- Suite: gesamt Exit 100 durch einen fremden Test (`simulationskern_ports_hinaus_test.gd:340`, `Kommando`-Feldzahl 5 statt 6, Folge der Änderung an `src/kern/kommando.gd` durch spielstand/047). Alle anderen 1735 Tests grün.
- Review: APPROVED WITH SUGGESTIONS (eigene Durchsicht ohne Hilfsagent): Doc-Kommentare vorhanden, typisiert, Methode unter 40 Zeilen, keine Singletons, ADR-0005 §4/§8 eingehalten. Hinweis: Der Kommentar von `kommando_anwenden` in `liniennetz.gd` nennt „Fenster und `takt_seit` folgen in Story 014“; mit AC-B1 mitziehen.

**Nachtrag:** AC-B1 umgesetzt in `liniennetz.gd` (Feld `_takt_wirkung`, Zweig `ART_TAKT_SETZEN`, Kommentar nachgezogen). Alle Liniennetz-Tests grün (integration 60, unit 112). Status Complete. Einziger roter Test der Gesamtsuite: fremd (`simulationskern_ports_hinaus_test.gd:340`, Bahn K).
