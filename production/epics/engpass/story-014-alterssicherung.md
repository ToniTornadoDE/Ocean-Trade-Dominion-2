# Story 014: Alterssicherung

> **Epic**: Engpass und Grundsätze
> **Status**: Ready
> **Layer**: Core
> **Type**: Logic
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: wird von /dev-story gesetzt

## Context

**GDD**: `design/gdd/engpass-und-grundsaetze.md` (Regel 8; Edge Cases „Alterssicherung erfasst alle“, „genau `stau_dauer_s`“; AC-17)
**Requirement**: `TR-engpass-003`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Vor der Ordnung des Grundsatzes gehen Schiffe, deren Wartezeit `jetzt − anfrage_t` mindestens `stau_dauer_s` beträgt, früheste `anfrage_t` zuerst, dann kleinere `quelle`. So wartet kein Schiff ewig. Erfasst die Alterssicherung alle Wartenden, ist die Zuweisung reine Ankunftsfolge. Die Lesesicht muss jedes Schiff markieren können, das so vorgeht (Story 020).

**ADR Governing Implementation**: ADR-0005: Fachsystem-Modulvertrag (§2)
**ADR Decision Summary**: Die Ordnung wird bei jeder Zuweisung aus Zustand und Regeldaten berechnet, nie gespeichert.
**ADR Version**: 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Keine nach dem Wissensstand neuen APIs betroffen.

**Control Manifest Rules (this layer)**:
- Required: Bedingung `≥ stau_dauer_s` (Schwelle gehört dazu); `stau_dauer_s` aus den Regeldaten
- Forbidden: Fließkomma; gespeicherte Markierung
- Guardrail: jede Ordnung endet mit `quelle`

---

## Acceptance Criteria

*Aus `design/gdd/engpass-und-grundsaetze.md`, auf diese Story zugeschnitten:*

- [ ] **AC-17** GIVEN `dichter_takt`, wartend S1 (`anfrage_t` T, `takt_h` 24) und S2 (T + 3600, 6), WHEN in T + 21599 freigegeben wird, THEN geht S2 an den Kai; WHEN in T + 21600, THEN S1. GIVEN S1 und S3 (`takt_h` 6) beide mit `anfrage_t` T, WHEN in T + 21600 freigegeben wird, THEN geht S1 vor (kleinere `quelle`).
- [ ] GIVEN alle Wartenden mit Wartezeit ab `stau_dauer_s` und `wenig_arbeit`, WHEN zugewiesen wird, THEN gilt reine Ankunftsfolge (`anfrage_t`, dann `quelle`), der Grundsatz wirkt nicht.
- [ ] GIVEN die Funktion `ueber_alter(paar, jetzt)`, WHEN sie gelesen wird, THEN liefert sie die Menge der vorgehenden Schiffe ohne den Zustand zu ändern.

---

## Implementation Notes

- Zwei Schichten: erst die Menge der Alten, dann innerhalb der Menge `anfrage_t`, `quelle`; sind keine Alten da, die Ordnung aus Story 013.
- Gleiche Zahl wie bei der Kai-Schwelle: Wartezeit genau `stau_dauer_s` zählt.

---

## Out of Scope

- Story 020: Markierung in der Lesesicht
- Story 013: Grundsatz-Ordnungen

---

## Files

- `src/systeme/engpass/engpass_ordnung.gd`
- `tests/unit/engpass/engpass_alterssicherung_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/engpass/engpass_alterssicherung_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/engpass/story-013-grundsatz-am-kai-ordnung.md`, `production/epics/engpass/story-001-regeldaten-pruefen.md`
- Unlocks: `production/epics/engpass/story-020-lesesicht-warteschlange-und-linien.md`
