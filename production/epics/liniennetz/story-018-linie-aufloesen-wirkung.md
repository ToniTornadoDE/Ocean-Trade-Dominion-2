# Story 018: Wirkung von `linie_aufloesen`

> **Epic**: Liniennetz und Takt
> **Status**: Complete
> **Layer**: Core
> **Type**: Integration
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-14

## Context

**GDD**: `design/gdd/liniennetz-und-takt.md` (Core Rule 13; States and Transitions; Edge Cases „Auflösen“; AC-35, AC-49, AC-63)
**Requirement**: `TR-liniennetz-004`, `TR-liniennetz-006`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

`linie_aufloesen` setzt den Status auf Aufgelöst, einen Endzustand. Die Linie bleibt für Nachweis und Chronik im Zustand, ihre Kennung wird nie wiederverwendet, und die Lage ist `KEINE`. Das System meldet `linie_aufgeloest` synchron an Schiffe und Reisen und an Fracht und Nachfrage. Es plant nichts; wartende Abfahrten verfallen bei Schiffe und Reisen.

**ADR Governing Implementation**: ADR-0005: Fachsystem-Modulvertrag (§4, §8); ADR-0001 Entscheidung 5
**ADR Decision Summary**: Meldungen sind direkte Aufrufe in den Richtungen der Matrix (Liniennetz → Schiffe, Liniennetz → Fracht); Eingriffs-IDs stehen nur in Kommando, Log und Nachweis.
**ADR Version**: 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Keine Besonderheiten über die gemeinsamen Regeln hinaus.

**Control Manifest Rules (this layer)**:
- Required: Aufgelöste Linien bleiben im Abschnitt und im Wertbaum erhalten
- Forbidden: Meldungen nie als Ereignisse; keine neue Reservierung, keine Planung
- Guardrail: Ein abgelehntes Kommando löst keine Meldung aus

---

## Acceptance Criteria

*Aus `design/gdd/liniennetz-und-takt.md`, auf diese Story zugeschnitten:*

- [x] **AC-35** GIVEN eine aktive Linie, WHEN `linie_aufloesen` angenommen ist, THEN ist der Status Aufgelöst, die Linie bleibt im Zustand, `lage` ist `KEINE` und `linie_aufgeloest` kam genau einmal.
- [x] **AC-49** GIVEN eine Linie mit reservierter Abfahrt in der Zukunft, WHEN `linie_aufloesen` angenommen ist, THEN kommt `linie_aufgeloest` im selben Kommando und `liniennetz` plant nichts; ein späteres `abfahrt_reservieren` verhält sich wie in AC-38.
- [x] **AC-63 (Teil `linie_aufloesen`)** GIVEN ein abgelehntes `linie_aufloesen`, WHEN es eintrifft, THEN erreicht das `SR-Double` keine Meldung.
- [x] Beide Empfänger (Schiffe und Fracht) erhalten `linie_aufgeloest` je genau einmal, in dieser Reihenfolge.
  *(Koordinator 2026-12-14 nach Empfehlung: AC-35 und AC-49 sind an der Wirkung belegt; der Aufruf aus `kommando_anwenden` und das Holen der SchiffeApi sind als AC-B1 und AC-B2 nach liniennetz/012 verschoben, `lage == KEINE` folgt mit der Lage-Story.)*

---

## Implementation Notes

*Aus States and Transitions:*

- Die Reihenfolge der Meldungen ist fest (Schiffe vor Fracht) und im Code dokumentiert, damit der Lauf deterministisch bleibt.
- Der Zustand wird vor den Meldungen geändert; die Empfänger sehen eine aufgelöste Linie.
- Die Behandlung des Schiffs auf laufender Reise gehört Schiffe und Reisen (GDD Regel 13, AC-19 offen).

---

## Out of Scope

- Story 009: Prüfkette
- Schiffe und Reisen: Unzuteilen der Schiffe (AC-18 bis AC-20)

---

## Files

- `src/systeme/liniennetz/wirkung/linie_aufloesen_wirkung.gd`
- `tests/integration/liniennetz/liniennetz_linie_aufloesen_wirkung_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/liniennetz/liniennetz_linie_aufloesen_wirkung_test.gd` — must exist and pass

**Status**: [x] Created, 9 Tests grün (`tests/integration/liniennetz/liniennetz_linie_aufloesen_wirkung_test.gd`)

---

## Dependencies

- Depends on: `production/epics/liniennetz/story-007-linie-anlegen-wirkung.md`, `production/epics/liniennetz/story-009-linie-aufloesen-pruefkette.md`
- Unlocks: `production/epics/liniennetz/story-024-sr-double-und-szenario-lt.md`

---

## Completion Notes

**Umgesetzt (2026-12-14)**: `LinieAufloesenWirkung.anwenden(zustand, schiffe, fracht, linie, besitzer) -> StringName` wiederholt die Kette, setzt Status Aufgelöst, meldet dann Schiffe (`SchiffeApi`), dann Fracht. Null-Empfänger werden übersprungen. Suite: 1590 Tests grün (Exit 0).

**AC-Bn (offen, nach liniennetz/012 verschoben, weil `liniennetz.gd` gesperrt war)**:
- AC-B1: `kommando_anwenden` (Zweig `ART_LINIE_AUFLOESEN`) ruft `LinieAufloesenWirkung.anwenden` statt nur den Status zu setzen.
- AC-B2: `apis_verdrahten` holt zusätzlich `SchiffeApi` (`register.api(&"schiffe", &"SchiffeApi")`; Matrix Liniennetz → Schiffe prüfen, Angebotsschlüssel im Host).
- AC-35 und AC-49 sind am Kern erst mit B1/B2 belegt; bis dahin bleibt die Story In Progress.

**Offen am Gerät/Nachbarstory**: `lage` ist abgeleitet und nicht gespeichert (kein Lagefeld in `Linie`); `KEINE` für aufgelöste Linien belegt die Lage-Story. AC-49 "spätere `abfahrt_reservieren` wie AC-38" gehört zu liniennetz/011 (Abfahrt); hier belegt: Wirkung plant und reserviert nichts (Zustand der Abfahrtsfelder unverändert).
