# Story 004: Build-Liste und Listengrenzen

> **Epic**: Test-Messung
> **Status**: Complete
> **Layer**: Feature
> **Type**: Logic
> **Estimate**: S
> **Manifest Version**: 2026-12-21
> **Last Updated**: 2026-12-22 (umgesetzt test-first, Commit 8bf550f0)

## Context

**GDD**: `design/gdd/test-messung.md` (Regeln 9 und 10, States and Transitions „Voll“, Edge Case „leere Build-Kennung“)
**Requirement**: `TR-messung-004`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0002: Spielstand und Speicher-Port (§15); ADR-0004 §1
**ADR Decision Summary**: Der Abschnitt `messung` hat eine feste Obergrenze; die Grenzen der Listen sind Klasse-B-Werte außerhalb der Regeldaten-Version.
**ADR Version**: ADR-0002 2026-12-20; ADR-0004 2026-11-23

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Kürzen auf 32 Byte UTF-8 an der letzten vollständigen Zeichengrenze; `String.to_utf8_buffer()` liefert Bytes, nie auf Zeichen-Länge kürzen.

**Control Manifest Rules (this layer)**:
- Required: Klasse-B-Werte kommen aus den Stellschrauben-Dateien, nie aus Konstanten (Global).
- Required: Schwellen liest ein Test aus der Klasse-B-Datei (Foundation, ADR-0008 §2).

---

## Acceptance Criteria

*From GDD `design/gdd/test-messung.md`, scoped to this story:*

- [ ] **AC-10** (Regel 9) GIVEN `builds_max` = 16 und eine leere Kennung als erster Build, WHEN danach Besuche mit 17 weiteren verschiedenen Build-Kennungen beginnen, THEN steht der erste Build als „unbekannt“ in der Liste, die Liste hält 15 echte Einträge und „überzählig“ auf Index 15, die Sätze ab dem 15. weiteren Build tragen Index 15, kein Satz eines späteren Builds trägt den Index eines echten Builds, und `builds_verworfen` steht auf 3.
- [ ] **AC-11** (Regel 10, Grenze) GIVEN `besuche_max` = 512 und 512 Besuchssätze, WHEN der 513. Besuch beginnt, THEN bleibt die Liste bei 512, der erste Satz ist unverändert, und `besuche_verworfen` steht auf 1. GIVEN `eingriffe_max` = 512 und 511 Eingriffssätze, WHEN ein Fenster mit 3 Eingriffen Bereit wird, THEN kommt der erste dazu, und `eingriffe_verworfen` steht auf 2.

---

## Implementation Notes

*Derived from ADR-0002 §15 and GDD Regeln 9/10:*

- Build-Liste: echte Kennungen auf höchstens `builds_max` − 1 Plätzen, letzter Platz reserviert für „überzählig“; leere Kennung als „unbekannt“ mit eigenem Index.
- Volle Liste: vorhandene Sätze bleiben, neue werden nicht angehängt, nur der Zähler `*_verworfen` steigt. „Voll“ gilt je Liste einzeln.
- Der Eingriffsteil von AC-11 braucht den Eingriffssatz aus Story 005; die Grenzlogik (`anhaengen_oder_verwerfen`) entsteht hier, der Test für Eingriffe kann gegen eine Hilfsfunktion laufen oder in Story 005 nachgezogen werden.

---

## Out of Scope

- Story 005: Inhalt der Eingriffssätze.
- Story 008: Weltwechsel-Liste (`weltwechsel_max`).

---

## Files

- `src/systeme/messung/messung_stand.gd`
- `tests/unit/messung/messung_grenzen_test.gd` (neu)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/messung/messung_grenzen_test.gd` — must exist and pass

**Status**: [x] Created and passing

---

## Dependencies

- Depends on: `production/epics/messung/story-003-besuchssatz-und-teststart.md`
- Unlocks: `production/epics/messung/story-005-eingriffssaetze-bei-bereit.md`, `production/epics/messung/story-010-lwme-text-bauen.md`

## Completion Notes (2026-12-22)

- `builds_verworfen` zählt je verworfenem Satz, nicht je unterschiedlicher Kennung.
- Kennungen werden an einer UTF-8-Zeichengrenze auf 32 B gekürzt.
- Tests: `tests/unit/messung/messung_grenzen_test.gd` 8 Fälle grün.
