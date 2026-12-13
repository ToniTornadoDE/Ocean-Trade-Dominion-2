# Story 008: Formel `abstand_s`

> **Epic**: Fracht und Nachfrage
> **Status**: Complete
> **Layer**: Core
> **Type**: Logic
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-13

## Context

**GDD**: `design/gdd/fracht-und-nachfrage.md` (Regel 3; Formulas `abstand_s`; AC-8, AC-9)
**Requirement**: `TR-fracht-003`, `TR-fracht-004`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Die Story rechnet den Abstand zum nächsten `fracht_entsteht` eines Hafens: den mittleren Abstand T aus dem wirksamen Aufkommen, geklemmt zwischen `T_min_s` und `T_max_s`, und die gleichverteilte Streuung um T mit `w2`.

**ADR Governing Implementation**: ADR-0001: Simulationskern (Ganzzahl-Pflicht)
**ADR Decision Summary**: Alle Divisionen laufen über `rund_div`, Halbe runden von null weg; Zufall nur über `zufall_bereich`.
**ADR Version**: 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Keine nach dem Wissensstand neuen APIs betroffen.

**Control Manifest Rules (this layer)**:
- Required: `rund_div` für jede Division
- Forbidden: `float`
- Guardrail: Wirkungsfreie Rechnung; `auf_eff` = 0 ist Grenzfall (siehe Notes)

---

## Acceptance Criteria

*Aus `design/gdd/fracht-und-nachfrage.md`:*

- [x] **AC-8** GIVEN `R0`, WHEN T aus `auf_eff` rechnet, THEN gilt die Tabelle (480 → 6300; 720 → 4200; 140 → 21 600; 1260 → 2400; 1400 → 2160; 1680 → 1800; 2000 → 1800 geklemmt; 18 → 168 000; 17 → 172 800 geklemmt; 10 → 172 800 geklemmt).
- [x] **AC-9** GIVEN `R0`, `auf_eff` 480 (T 6300), WHEN `abstand_s` mit `w2` rechnet, THEN sind `T_lo` 3150 und `T_hi` 9450, und `abstand_s` ist 7551 bei `w2` = 3000000000, 3150 bei `w2` = 0 und 9450 bei `w2` = 2^32 − 1.

---

## Implementation Notes

- `T = clamp(rund_div(86400 · m_mittel, auf_eff), T_min_s, T_max_s)`; bei `auf_eff` 0 gibt es kein Ereignis (Hafen ohne Aufkommen, Story 013), die Funktion wird dann nicht gerufen. Der Test hält das fest, damit keine Division durch 0 entsteht.
- `m_mittel = rund_div(menge_min + menge_max, 2)`.

---

## Out of Scope

- Story 012: Ereignis, das `abstand_s` aufruft
- Story 013: Einplanung

---

## Files

- `src/systeme/fracht/formeln/abstand_rechnung.gd` (neu, `class_name AbstandRechnung`)
- `tests/unit/fracht/fracht_abstand_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/fracht/fracht_abstand_test.gd` — must exist and pass

**Status**: [x] `tests/unit/fracht/fracht_abstand_test.gd` besteht (6 Tests)

---

## Dependencies

- Depends on: `production/epics/fracht/story-004-regeldaten-laden-und-pruefen.md`
- Unlocks: `production/epics/fracht/story-012-ereignis-fracht-entsteht.md`

---

## Completion Notes

**Completed**: 2026-12-13
**Criteria**: AC-8 (`test_ac8_t_tabelle`), AC-9 (`test_ac9_spanne`, `test_ac9_abstand_s`) erfüllt; Zusatz: `auf_eff` 0, `streu_pm` 0, `m_mittel`.
**Entscheidungen**: Statische Klasse `AbstandRechnung` mit `m_mittel`, `t_mittel`, `t_lo`, `t_hi`, `abstand_s`; Regeln und `Fehlerzaehler` kommen als Parameter. `auf_eff` 0: `rund_div` zählt einen Fehler, `t_mittel` liefert `T_min_s`, kein Absturz.
**Review**: APPROVED (Selbstprüfung nach den Kernphasen: Typisierung, nur `rund_div`/`zufall_bereich`, kein float, Überlauf ausgeschlossen).
**Offen**: Suite endet mit Exit 100 wegen fremdem Test `simulationskern_uhr_rueckfrage_test.gd::test_uhr_genau_schwelle_rechnet` (nicht angefasst).
