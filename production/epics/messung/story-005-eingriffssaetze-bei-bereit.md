# Story 005: Eingriffssätze bei Bereit

> **Epic**: Test-Messung
> **Status**: Complete
> **Layer**: Feature
> **Type**: Logic
> **Estimate**: M
> **Manifest Version**: 2026-12-21
> **Last Updated**: 2026-12-22 (umgesetzt test-first, Commit 99628e82)

## Context

**GDD**: `design/gdd/test-messung.md` (Regeln 5, 6 und 7 ohne Status 3; Edge Cases „Übernahme“)
**Requirement**: `TR-messung-006`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0007: Darstellung: Lesesichten, Ereignisstrom, Render-on-Demand (§4); ADR-0005 §7
**ADR Decision Summary**: Leser greifen nur über Lesesichten zu: Nachweis-Lesesicht je Fenster bei Bereit, Prognose-Ablage („vollständig“ je Eingriffs-ID). Die Test-Messung sendet nie Kommandos.
**ADR Version**: ADR-0007 2026-12-11; ADR-0005 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Keine post-cutoff-API im Kern dieser Story; typisierte Überschreibungen mit explizitem `return` (4.7).

**Control Manifest Rules (this layer)**:
- Forbidden: Darstellung und Test-Messung senden nie über `KommandoPort` (Presentation, ADR-0005 §7).
- Required: Leserechte nach „Lesewege“ ADR-0005 §7 (Core).
- Forbidden: Der Nachweis schätzt nie einen Wert; die Messung rechnet keine eigene Prognose-Stufe (Feature, ADR-0006).

---

## Acceptance Criteria

*From GDD `design/gdd/test-messung.md`, scoped to this story:*

- [ ] **AC-6** (Regeln 5 und 7) GIVEN im `NW-Double` ein Fenster mit E1 (`takt_setzen`, sp +2, se +3, vergleich +1, abstand +1), E2 (`linie_kaufen`, vergleich 9), E3 („nicht ermittelt“) und im `PG-Double` E1 mit `vollstaendig` 1, WHEN das Fenster Bereit wird, THEN stehen genau drei Eingriffssätze in Log-Reihenfolge: E1 mit Status 0, genau diesen Werten und `vollstaendig` 1, E2 mit Status 1 und E3 mit Status 2, beide ohne `sp` und `se`.
- [ ] **AC-7** (Regel 5) GIVEN ein Fenster, in dem die KI-Reederei 4 Kommandos mit ID 0 gab und der Spieler keines, WHEN es Bereit wird, THEN entsteht kein Eingriffssatz.
- [ ] **AC-8** (Regel 6) GIVEN ein übernommenes Fenster mit 2 Eingriffen, WHEN neu geladen wird und dasselbe Fenster erneut Bereit meldet, THEN bleibt die Zahl der Eingriffssätze 2.

---

## Implementation Notes

*Derived from ADR-0007 §4 and ADR-0005 §7:*

- Einstieg `fenster_bereit(t_z)`: liest die Nachweis-Lesesicht des Fensters, je Eingriff `eingriffs_id`, `art` als Index in die feste Liste `arten` (0 `takt_setzen` … 5 `linie_aufloesen`), Status 0/1/2, bei Status 0 `sp`, `se`, `vergleich`, `abstand` wie der Nachweis; `vollstaendig` aus der Prognose-Ablage (fehlt der Eintrag: 0); `build` = Index des aktuellen Builds.
- `letzte_id` im Kopf: IDs ≤ `letzte_id` überspringen; `letzte_id` steigt auch bei verworfenen Sätzen.
- Wie der Host „Bereit“ an die Messung meldet (Signal oder Abfrage nach `kontrolle`), entscheidet die Story anhand des bestehenden Nachweis-Ports; kein neuer Port in `src/kern/`.
- Grenzen aus Story 004 anwenden (zweiter Teil von AC-11 hier belegen, falls dort offen).

---

## Out of Scope

- Story 006: Status 3 (Kauf im Fenster).
- Story 008: Übernahme gehaltener Fenster beim Laden eines alten Stands, Absturz.

---

## Files

- `src/systeme/messung/messung_eingriffe.gd` (neu)
- `tests/support/messung/` (neu: `NW-Double`, `PG-Double`)
- `tests/unit/messung/messung_eingriffssatz_test.gd` (neu)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/messung/messung_eingriffssatz_test.gd` — must exist and pass

**Status**: [x] Created and passing

---

## Dependencies

- Depends on: `production/epics/messung/story-001-abschnitt-messung-v1-und-quelle.md`, `production/epics/messung/story-004-build-liste-und-listengrenzen.md`
- Unlocks: `production/epics/messung/story-006-status-3-kauf-im-fenster.md`, `production/epics/messung/story-008-welt-import-absturz-alter-stand.md`, `production/epics/messung/story-009-rueckwirkungsfreiheit.md`

## Completion Notes (2026-12-22)

- Abfrageweg statt Signal: `MessungEingriffe.lesesicht_pruefen(NachweisLesesicht)` liest Fenster mit `ergebnisse_da` in Bereit, Gesehen oder Im Logbuch; IDs ≤ `letzte_id`, ID 0 und die Zeile Rest werden übersprungen.
- Annahme: Fenster werden der Reihe nach fertig. Ein älteres Fenster, das nach einem jüngeren Bereit wird, würde übersprungen.
- Architektur-Scan: `NachweisZustand` ist für `messung` erlaubt (Eintrag mit Story 009).
- Tests: `tests/unit/messung/messung_eingriffssatz_test.gd` 9 Fälle grün.
