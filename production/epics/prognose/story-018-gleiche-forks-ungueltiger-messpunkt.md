# Story 018: Gleiche Forks und ungültiger Messpunkt

> **Epic**: Prognose
> **Status**: Ready
> **Layer**: Feature
> **Type**: Logic
> **Estimate**: S
> **Manifest Version**: 2026-12-16
> **Last Updated**: 2026-12-19 (angelegt mit /create-stories, Review lean)

## Context

**GDD**: `design/gdd/prognose.md` (Edge Cases „Kandidat und Basis gleich“, „Wert an einem Messpunkt ungültig“; AC-40, AC-41)
**Requirement**: `TR-prognose-004`, `TR-prognose-010`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Sind Kandidat und Basis an allen Messpunkten gleich, ist die Stufe überall 0, „lohnt ab“ entfällt, und es gibt keinen Strich. Ist ein Wert an einem Messpunkt ungültig (gesättigte Summe, `wert_gueltig`), misst der Lauf dort nicht weiter: dieser und alle späteren Messpunkte gelten als nicht erreicht, die Ablage setzt „ungültig“ und „unvollständig“.

**ADR Governing Implementation**: ADR-0006: Prognose- und Nachweis-Pipeline (§3, gesättigte Summanden setzen `gueltig` auf falsch; §2 Ablage)
**ADR Decision Summary**: Gesättigte Summanden machen einen Messwert ungültig; der Rechner schätzt nie einen Wert.
**ADR Version**: 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: keine Engine-API über GDScript hinaus.

**Control Manifest Rules (Feature)**:
- Required: Gesättigte Summanden setzen `gueltig` auf falsch.

---

## Acceptance Criteria

- [ ] **AC-1 Gleiche Forks (GDD AC-40).** Ist `be` eines Kandidaten an allen Messpunkten gleich der Basis, gilt nach dem fertigen Lauf `stufe_idx` 0 an allen Punkten, `lohnt_ab` entfällt, und es wird kein Strich gemeldet.
- [ ] **AC-2 Ungültiger Messpunkt (GDD AC-41).** Meldet der `WA-Double` bei einem Abschluss `wert_gueltig` = falsch ab Messpunkt 12 h, misst der Abschluss dort nicht weiter, und r = 2. Die Stufe kommt von 4 h, `lohnt_ab` wird aus den ersten 2 Messpunkten gerechnet, und der Ablage-Eintrag trägt die Flags „ungültig“ und „unvollständig“.

---

## Implementation Notes

- Kumulierte Summen fallen nie; ab dem ersten ungültigen Messpunkt sind alle späteren ungültig. r zählt nur die gültigen.

---

## Out of Scope

- Story 020: Sättigung in der echten Wirtschaft-Lesesicht

---

## Files

- `src/systeme/prognose/prognose_lauf.gd`, `src/systeme/prognose/prognose_ablage.gd`
- `tests/unit/prognose/prognose_sonderfaelle_test.gd` (neu)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/prognose/prognose_sonderfaelle_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/prognose/story-017-stehende-strichelung.md`
- Unlocks: None
