# Story 014: Wirkung von `takt_setzen`

> **Epic**: Liniennetz und Takt
> **Status**: Ready
> **Layer**: Core
> **Type**: Integration
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: wird von /dev-story gesetzt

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

- [ ] **AC-16** GIVEN Stufe 3, beide Fenster gefüllt, `letzte_abfahrt` 1794100000 und n = 0, WHEN `takt_setzen` auf Stufe 1 angenommen ist, THEN ist die Stufe 1, beide Fenster sind leer, `letzte_abfahrt` bleibt und die nächste Reservierung bei 1794110000 ergibt 1794143200.
- [ ] **AC-34** GIVEN eine aktive Linie, Stufe 3, Eingriffs-ID 9, WHEN `takt_setzen` auf Stufe 1 angenommen ist, THEN kam `takt_geaendert` genau einmal im selben Kommando und es wurde kein Ereignis geplant.
- [ ] **AC-62 (Teil Meldung)** GIVEN das `SR-Double`, WHEN `takt_setzen` angenommen ist, THEN sind Stufe und Fenster schon geändert, wenn `takt_geaendert(linie)` eintrifft.
- [ ] **AC-63 (Teil `takt_setzen`)** GIVEN ein abgelehntes `takt_setzen`, WHEN es eintrifft, THEN erreicht das `SR-Double` keine Meldung.
- [ ] **AC-88** GIVEN `takt_s` 86400, `letzte_gefahren` 1794038000 und `takt_setzen` auf Stufe 3 in Sekunde 1794110000, WHEN `abfahrt_erfolgt` bei 1794110001 und danach bei 1794131601 läuft, THEN ist `takt_seit` 1794110000, `abstaende` bleibt nach dem ersten Aufruf leer und enthält nach dem zweiten 21600. WHEN stattdessen eine Abfahrt in der Kommandosekunde vor dem Kommando läuft und die nächste bei 1794131600, THEN enthält `abstaende` 21600.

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

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/liniennetz/story-008-takt-setzen-pruefkette.md`, `production/epics/liniennetz/story-011-abfahrt-reservieren-zeit.md`, `production/epics/liniennetz/story-013-abfahrt-erfolgt-und-abstaende.md`
- Unlocks: `production/epics/liniennetz/story-015-abfahrten-neu-taktwechsel.md`, `production/epics/liniennetz/story-020-lage-stillstand-und-grund.md`
