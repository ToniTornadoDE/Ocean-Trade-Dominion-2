# Story 012: Darstellung-Leser und nicht blockierender Fehlerpfad

> **Epic**: Weltdaten
> **Status**: Ready
> **Layer**: Foundation
> **Type**: Logic
> **Estimate**: S
> **Manifest Version**: 2026-12-12
> **Last Updated**: —

## Context

**GDD**: `design/gdd/weltdaten.md`
**Requirement**: `TR-weltdaten-009`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0004: Regeldaten, Weltdaten und Datenformat
**ADR Decision Summary**: Darstellungsdaten liest ein eigener Leser `Darstellung`, der nicht zu `Regeldaten` gehört und nicht an den Kern geht. Stufe 6 ist nie blockierend: leere Bogenliste (Gerade), Paar in `darstellungsfehler`, Protokolleintrag; der Abdruck bleibt unverändert.
**ADR Version**: 2026-11-23

**Engine**: Godot 4.7.2 | **Risk**: MEDIUM
**Engine Notes**: Keine post-cutoff APIs.

**Control Manifest Rules (this layer)**:
- Required: Darstellungsdaten blockieren nie; Zahlen auch hier als Strings über `Ganzzahl.lesen`.
- Forbidden: Darstellungsdaten in Abdruck, Version oder Prüfsumme; `Darstellung` im Kern.
- Guardrail: Fehlerhaft heißt: Feld fehlt, falscher Typ, außerhalb des Bereichs oder mehr als zwei Bögen.

---

## Acceptance Criteria

*Aus GDD `design/gdd/weltdaten.md` (Edge Cases, AC-27 auf Einheitenebene):*

- [ ] Fehlen die Darstellungsdaten ganz oder ist ein Bogen fehlerhaft, liefert der Leser für das Paar eine leere Bogenliste, das Paar steht in `darstellungsfehler`, und das Protokoll erhält einen Eintrag mit Art und Kennung.
- [ ] Der Abdruck der Regeldaten ist mit und ohne Darstellungsdaten gleich.
- [ ] Fehlt die Lage eines Hafens, liefert der Leser keine Lage für ihn, und der Hafen bleibt in der Regeldaten-Liste.

---

## Implementation Notes

*Aus ADR-0004 Abschnitt 4 und 5 (Stufe 6):*

`class_name Darstellung`, gebaut vom Lader als Teil von `LadeBefund`. Der Test für den Spielstart (AC-27 vollständig) liegt in Story 023. Der Rückfall des Anzeigetexts „Hafen 3“ gehört zur Textschicht (Lokalisierung) und nicht zu dieser Story.

---

## Out of Scope

- Story 013: `HausfarbenLeser`.
- Story 023: Spielstart mit fehlenden Darstellungsdaten.

---

## Files

- `src/welt/darstellung.gd`
- `tests/unit/weltdaten/weltdaten_darstellung_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/weltdaten/weltdaten_darstellung_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/weltdaten/story-001-ganzzahl-parser.md`, `production/epics/weltdaten/story-002-fixture-welt-mini.md`, `production/epics/weltdaten/story-008-lader-pflichtfelder-und-abdruck.md`
- Unlocks: `production/epics/weltdaten/story-013-hausfarben-leser.md`, `production/epics/weltdaten/story-023-integration-ladefehler-start.md`
