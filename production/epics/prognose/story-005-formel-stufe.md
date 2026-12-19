# Story 005: Formel stufe

> **Epic**: Prognose
> **Status**: Ready
> **Layer**: Feature
> **Type**: Logic
> **Estimate**: S
> **Manifest Version**: 2026-12-16
> **Last Updated**: 2026-12-19 (angelegt mit /create-stories, Review lean)

## Context

**GDD**: `design/gdd/prognose.md` (Regel 7; Formel `stufe`; AC-20, AC-21, AC-22, AC-23 Formelteil)
**Requirement**: `TR-prognose-013` (Stufe als Grundlage der Lesesichten)
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

`stufe_idx` liegt in −3 bis +3: das Vorzeichen ist die Richtung, 0 heißt „kaum Wirkung“, 1 bis 3 die Stärke. Verglichen wird ohne Division (`d·1000 ≥ pm·basis_m`). Der Nachweis übernimmt Stufen und Schwellen; Eigentümer der Schwellen ist die Prognose.

**ADR Governing Implementation**: ADR-0005: Fachsystem-Modulvertrag (§3, berechnete Lesesichten als reine Funktionen); ADR-0001: Simulationskern (Ganzzahl-Pflicht)
**ADR Decision Summary**: Berechnete Lesesichten ohne Zustand, darunter die Prognose-Stufen, sind reine Funktionen: gleiche Eingabe, gleiche Antwort, keine Wirkung auf Zähler, Zufallsindex oder Fehlerzähler.
**ADR Version**: 2026-12-11 (ADR-0005); 2026-12-13 (ADR-0001)

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Das größte Produkt (9·10^18) liegt unter 2^63−1; int64 ohne Überlauf.

**Control Manifest Rules (Feature)**:
- Forbidden: kein Fließkomma, keine Division im Schwellenvergleich (GDD Formel `stufe`).

---

## Acceptance Criteria

- [ ] **AC-1 Folge (GDD AC-20).** Mit der delta-Folge −33 333 / −33 333 / +100 000 / +500 000 / +1 200 000 und basis_m 97 167 / 388 667 / 1 166 000 / 2 332 000 / 4 664 000 bei den Schwellen 20 / 80 / 200 ‰ gilt stufe_idx = −3 / −2 / +2 / +3 / +3.
- [ ] **AC-2 Grenzen (GDD AC-21).** Mit basis_m = 100 000 gilt für d = 1 999 / 2 000 / 7 999 / 8 000 / 19 999 / 20 000: 0 / 1 / 1 / 2 / 2 / 3; mit negativem Vorzeichen 0 / −1 / −1 / −2 / −2 / −3; delta = 0 ergibt 0.
- [ ] **AC-3 Krumme Basis (GDD AC-22).** Mit basis_m = 97 167 gilt für d = 1 943 / 1 944 / 7 773 / 7 774 / 19 433 / 19 434: 0 / 1 / 1 / 2 / 2 / 3, verglichen mit `d·1000 ≥ pm·basis_m` und nicht mit gerundeten Schwellen.
- [ ] **AC-4 Kein Überlauf (GDD AC-23, Formelteil).** delta = 9·10^15 und basis_m = 9·10^15 mit `stufe_gross_pm` 400 ergeben +3 ohne Überlauf; dasselbe gilt für jeden zulässigen Wert von `stufe_gross_pm` (120 bis 400).

---

## Implementation Notes

- `d = min(|delta|, deckel)`; `ebene` = Anzahl erreichter Schwellen; `stufe_idx = sign(delta) · ebene`.
- Die Schwellen kommen als Parameter (Story 002 liefert sie aus Klasse B). Der Test setzt 20 / 80 / 200 als Grenzwert-Literale (Ausnahme der Test-Standards) und braucht die Fixture `P0` aus Story 004 nicht; beide Stories können parallel laufen.

---

## Out of Scope

- Story 002: Ablehnung der Schwellen 80 / 80 / 200 beim Laden (GDD AC-23, Ladeteil)
- Story 006: `lohnt_ab` und Lesesicht

---

## Files

- `src/systeme/prognose/formeln/stufe.gd` (neu)
- `tests/unit/prognose/prognose_formel_stufe_test.gd` (neu)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/prognose/prognose_formel_stufe_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: None
- Unlocks: `production/epics/prognose/story-006-lohnt-ab-und-lesesicht.md`
