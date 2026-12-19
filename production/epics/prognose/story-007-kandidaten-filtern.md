# Story 007: Kandidaten annehmen und filtern

> **Epic**: Prognose
> **Status**: Ready
> **Layer**: Feature
> **Type**: Logic
> **Estimate**: S
> **Manifest Version**: 2026-12-16
> **Last Updated**: 2026-12-19 (angelegt mit /create-stories, Review lean)

## Context

**GDD**: `design/gdd/prognose.md` (Regeln 1 und 2; AC-1 bis AC-4)
**Requirement**: `TR-prognose-001`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Die Prognose erzeugt und prüft keine Kandidaten; die Oberfläche liefert sie geprüft und ungefiltert in Anzeigereihenfolge. Die Prognose verwirft Kommandos ohne Prognose (Investitionen, `linie_aufloesen`, Besitzer ≠ 1) und rechnet die ersten `massnahmen_je_brennpunkt`. Bleibt nichts übrig, startet kein Lauf.

**ADR Governing Implementation**: ADR-0006: Prognose- und Nachweis-Pipeline (§2, „Kandidaten“)
**ADR Decision Summary**: Die Prognose verwirft Kandidaten ohne Prognose und rechnet die ersten `massnahmen_je_brennpunkt`; ist danach keiner übrig, startet kein Lauf (0 Forks). Das Filtern im Aufruf zählt nicht als Rechnen.
**ADR Version**: 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Typed Arrays (`Array[Kommando]`); keine post-cutoff-API außer `@abstract`.

**Control Manifest Rules (Feature)**:
- Required: Die Prognose verwirft Kandidaten ohne Prognose (Investitionen, `linie_aufloesen`, Besitzer ≠ 1) und rechnet die ersten `massnahmen_je_brennpunkt`.

---

## Acceptance Criteria

- [ ] **AC-1 Keine eigene Prüfung (GDD AC-1).** Liefert eine Oberfläche `takt_setzen(B, 2)` und `schiffszahl_setzen(A, 3)`, ruft die Prognose `kommando_pruefen` kein einziges Mal auf, erzeugt keinen eigenen Kandidaten und rechnet genau diese 2 Kandidaten.
- [ ] **AC-2 Sheet (GDD AC-2).** Ein Brennpunkt-Sheet mit 3 angebotenen Maßnahmen, von denen eine gesperrt ist, ergibt genau 2 Kandidaten. Bei 4 gelieferten Kandidaten rechnet der Lauf genau die ersten 3 in Lieferreihenfolge (`massnahmen_je_brennpunkt` = 3).
- [ ] **AC-3 Einzelne Änderung (GDD AC-3).** Grundsätze-Blatt, Linien-Panel und „Nach dem Schiffskauf“ mit je einer gewählten Änderung ergeben genau 1 Kandidaten; das vorausgehende `schiff_kaufen` startet keinen Lauf.
- [ ] **AC-4 Ohne Prognose (GDD AC-4).** Die Kandidaten `schiff_kaufen`, `linie_kaufen`, `kai_kaufen`, `region_erschliessen`, `linie_aufloesen` und ein KI-Kommando (Besitzer 2) starten keinen Lauf, und der `Kern-Double` zählt 0 Forks.

---

## Implementation Notes

- Ob ein gesperrter Kandidat schon von der Oberfläche weggelassen wird oder die Prognose ihn verwirft, steht im Brennpunkte-Katalog (`BrennpunkteLesesicht`, Story brennpunkte/013). Der Test liefert über den `Oberflaechen-Double` die Liste, die die Oberfläche liefern würde.
- `Oberflaechen-Double` und `Kern-Double` (Fork-Zähler) entstehen hier unter `tests/fixtures/prognose/`.

---

## Out of Scope

- Story 008: Anlage der n + 1 Forks
- Story 011: Ersetzen eines laufenden Laufs und Anforderungsnummer

---

## Files

- `src/systeme/prognose/kandidaten.gd` (neu)
- `tests/fixtures/prognose/` (`Oberflaechen-Double`, `Kern-Double`)
- `tests/unit/prognose/prognose_kandidaten_test.gd` (neu)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/prognose/prognose_kandidaten_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/prognose/story-001-modulhuelle-port-fork-leser.md`
- Unlocks: `production/epics/prognose/story-008-forks-anlegen.md`
