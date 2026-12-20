# Story 029: Determinismus und Architektur-Scan des Nachweises

> **Epic**: Nachweis
> **Status**: Ready
> **Layer**: Feature
> **Type**: Logic
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-19
> **Last Updated**: 2026-12-20 (angelegt mit /create-stories, Review lean)

## Context

**GDD**: `design/gdd/nachweis.md` (Formulas, Einleitung: nur Ganzzahl; AC-48)
**Requirement**: `TR-nachweis-011` (nur Ganzzahl, 0 Fließkomma-Typen und -Literale; Schwellen beim Fertigstellen festgeschrieben)
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Zum Schluss prüft ein Test, dass dasselbe Fenster mit denselben Eingaben wortgleiche Einträge ergibt, und ein Scan, dass der Quelltext des Nachweises keine Fließkomma-Typen und -Literale und keine verbotenen Lesewege enthält.

**ADR Governing Implementation**: ADR-0008: Test- und Messinfrastruktur (Fließkomma-Scan, Architektur-Scan); ADR-0005: Fachsystem-Modulvertrag (§7 Lesewege des Nachweises)
**ADR Decision Summary**: Der Fließkomma-Scan läuft über den Quelltext der Systeme; der Nachweis liest nur die Lesesichten von Wirtschaft, Fracht, Schiffe, Liniennetz, Investitionen und die Prognose-Ablage.
**ADR Version**: 2026-12-07 (ADR-0008); 2026-12-11 (ADR-0005)

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Scan über `.gd` unter `src/systeme/nachweis/` und `src/kern/nachweis/messwerte.gd`; Vorbild simulationskern/021.

**Control Manifest Rules (Global)**:
- Forbidden: Fließkomma-Typen und -Literale; Division außer `rund_div` und `ab_div`.

---

## Acceptance Criteria

*Aus `design/gdd/nachweis.md` (AC-48), auf diese Story zugeschnitten:*

- [ ] **AC-1 Wortgleich (GDD AC-48, erster Satz).** GIVEN dieselben Eingaben aller Doubles, WHEN ein Fenster zweimal fertiggestellt wird (zwei frische Nachweise), THEN sind alle Einträge und die Lesesicht wortgleich.
- [ ] **AC-2 Fließkomma-Scan (GDD AC-48, zweiter Satz).** Ein Architektur-Scan findet im Quelltext des Nachweises 0 Fließkomma-Typen (`float`, `Vector2`, `Vector3`, …) und 0 Fließkomma-Literale; Divisionen laufen nur über `rund_div` bzw. `ab_div`.
- [ ] **AC-3 Lesewege.** Der Scan findet im Nachweis keinen Zugriff auf Zustandsabschnitte anderer Systeme, keinen `KommandoPort` und kein `NachweisSchliesszeiten`; gelesen wird nur über Lesesichten bzw. das Register und die Prognose-Ablage.

---

## Implementation Notes

- Vorbild: `tests/integration/simulationskern/` Architektur-Scan aus simulationskern/021 und die Scans aus nachweis/001 (`.gd`, `.tscn`, `.tres`, `.cfg`; Kommentarzeilen zählen nicht).

---

## Out of Scope

- Golden-Run Chrome/Safari (Kern).

---

## Files

- `tests/unit/nachweis/nachweis_determinismus_test.gd` (neu)
- `tests/integration/nachweis/nachweis_architektur_scan_test.gd` (neu)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/nachweis/nachweis_determinismus_test.gd` — must exist and pass
- Integration (AC-2, AC-3): `tests/integration/nachweis/nachweis_architektur_scan_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/nachweis/story-015-fertigstellen-rest-und-zusammen.md`, `production/epics/nachweis/story-016-satz-was-warum-und-zusaetze.md`, `production/epics/nachweis/story-020-lesesicht-des-nachweises.md`
- Unlocks: None
