# Story 001: Regeldaten von Schiffe und Reisen lesen und prüfen

> **Epic**: Schiffe und Reisen
> **Status**: Ready
> **Layer**: Core
> **Type**: Logic
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: wird von /dev-story gesetzt

## Context

**GDD**: `design/gdd/schiffe-und-reisen.md` (Tuning Knobs; Variablentabellen in Formulas)
**Requirement**: `TR-schiffe-011` (Teil: Regeldaten der Klasse A als einzige Quelle der Spielwerte)
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Schiffe und Reisen liest sechs Werte aus den Regeldaten: `zeit_faktor_pm`, `grund_s`, `je_teu_s`, `fuell_plan_pm`, `flotte_max` und `anteil_schiffe_pm`. Diese Story baut den schmalen, schreibgeschützten Zugriff und die Prüfung der Bereiche. Sie folgt dem Muster der Regeldaten-Story des Epics `liniennetz` und hängt nur am Regeldaten-Lader des Epics `simulationskern`.

**ADR Governing Implementation**: ADR-0004: Regeldaten, Weltdaten und Datenformat
**ADR Decision Summary**: Spielregelwerte der Klasse A stehen in den Regeldaten, werden beim Laden gegen ihre Bereiche geprüft und im Code nie als Literale wiederholt. Eine unzulässige Regeldatei bricht das Laden ab.
**ADR Version**: 2026-11-23

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: JSON-Verhalten ist HIGH (ADR-0004). Zahlen aus JSON kommen als `float` an und werden im Lader vor der Weitergabe in `int` gewandelt; das System sieht nur `int`.

**Control Manifest Rules (this layer)**:
- Required: Konfigurationswerte kommen aus Regeldaten, nie aus Literalen im Code (Coding Standards)
- Forbidden: Fließkomma-Typen und -Literale in Fachsystemen
- Guardrail: Jede Prüfung hat einen Test mit je einem Fall pro verletzter Grenze

---

## Acceptance Criteria

*Aus GDD `design/gdd/schiffe-und-reisen.md` (Variablentabellen in Formulas, Tuning Knobs, Testvoraussetzung `S1`):*

- [ ] GIVEN die Regeldaten `S1` (`zeit_faktor_pm` 500, `grund_s` 1200, `je_teu_s` 6, `fuell_plan_pm` 500, `flotte_max` 150, `anteil_schiffe_pm` 700), WHEN die Prüfung läuft, THEN besteht sie, und die Werte sind als `int` lesbar.
- [ ] GIVEN je ein Wert knapp außerhalb seines Bereichs (`zeit_faktor_pm` 199 und 1001, `grund_s` 599 und 3601, `je_teu_s` 1 und 21, `fuell_plan_pm` 299 und 1001, `flotte_max` 0 und 268, `anteil_schiffe_pm` 499 und 901), WHEN geprüft wird, THEN liefert die Prüfung je einen Fehler mit dem Namen des verletzten Werts.
- [ ] GIVEN die Grenzwerte selbst (200, 1000, 600, 3600, 2, 20, 300, 1000, 1, 267, 500, 900), WHEN geprüft wird, THEN sind sie gültig.

---

## Implementation Notes

*Aus ADR-0004 und den Tabellen der GDD:*

- Eine Klasse `SchiffeRegeldaten` (`RefCounted`) hält die sechs Werte als `int`. Die Prüfung ist eine reine Funktion, die eine Liste von Verstößen liefert.
- Die Bereiche stehen als benannte Konstanten der Prüfung. Sie sind Prüfgrenzen, keine Spielwerte.
- `flotte_max` darf bis 267 gehen (`flotte_grenze` im ungünstigsten MVP-Fall). Ob der Wert 150 aus dem Ereignisbudget folgt, klärt Story 034.
- Die Regeldatei selbst und ihr Lader gehören dem Epic `simulationskern`; diese Story legt nur den Zugriff und die Bereichsprüfung an.

---

## Out of Scope

- Story 002: Rechnen mit den Werten (`reise_s`, `liegezeit_s`, `halt_s`)
- Story 029: Wirkung geänderter Regeldaten auf laufende Reisen
- Story 034: Messung und Festlegung von `flotte_max`

---

## Files

- `src/systeme/schiffe/schiffe_regeldaten.gd`
- `tests/unit/schiffe/schiffe_regeldaten_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/schiffe/schiffe_regeldaten_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/weltdaten/story-010-lader-tabellen-und-reihenfolge.md` (Regeldaten-Lader `RegeldatenLader`, Klasse A)
- Unlocks: `story-002-zeitformeln-reise-liegezeit-halt.md`, `story-004-flottengrenze-formeln.md`, `story-029-regeldaten-wirken-spaeter.md`
- Vermerk 2026-12-13 (technical-director): Die Abhängigkeit auf das ganze Epic `simulationskern` ist auf die Stories eingeengt, die diese Story fachlich braucht. Grund: Der Regeldaten-Lader gehört dem Epic weltdaten (Endstand Story 010), nicht dem Simulationskern. Die Epic-Kante hielt die Story bis zum Abschluss aller Kern-Stories bis 043 gesperrt.
