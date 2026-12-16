# Story 065: Ein Laden mit Öffnen stellt den Besuch fest und öffnet das Fenster

> **Epic**: Simulationskern
> **Status**: Ready
> **Layer**: Foundation
> **Type**: Logic
> **Estimate**: M (etwa 1 Tag)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-16 (angelegt durch producer, Planung Sprint 21; Befund B11, Einordnung S20-A2)

## Context

**GDD**: `design/gdd/simulationskern.md` (Besuch und Fenster, Zustände Laden und Live)
**Requirement**: `TR-kern-012`, `TR-kern-006`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Befund B11 (`production/sprints/sprint-020-td-befunde.md`), im Code bestätigt: `Kern._laden_zeiten_uebernehmen` (`src/kern/kern.gd`, um Zeile 1651) ruft `Besuch.laden` und setzt nur `_besuch_setzt_fort = not _besuch.ist_oeffnen(...)`. `oeffnen_feststellen` läuft allein in `_oeffnen_pruefen` (Weg Pausiert nach Öffnen). Der Doc-Kommentar von `Besuch.oeffnen_feststellen` (`src/kern/besuch.gd`) verlangt den Aufruf auf jedem Weg, auch beim Laden. Folge: Ein Kaltstart nach langer Pause schreibt `zuletzt_aktiv` nicht neu, zählt keinen neuen Besuch und öffnet kein Nachweis-Fenster. Auf dem Zielgerät ist das kein Randfall: Safari verwirft Tabs im Hintergrund, die Rückkehr ist dann ein Laden.

**ADR Governing Implementation**: ADR-0001 (Besuch, Fenster, Zustand Laden); ADR-0005 §7 (Nachtrag 2026-12-15, Besuchsgrenze; Nachtrag 2026-12-16, Punkt 3)
**ADR Decision Summary**: Beim Öffnen gilt die Länge des Logs als Besuchsgrenze. Setzt nach dem Laden derselbe Besuch fort, gilt die längste Folge von Spielerkommandos am Ende des Logs mit Abständen unter `besuch_pause_s`; Journal-Kommandos zählen nicht zur Ableitung und gehören zum laufenden Besuch.
**ADR Version**: 2026-12-13 (ADR-0001, Last Verified); 2026-12-11 (ADR-0005, Last Verified; Nachträge 2026-12-15 und 2026-12-16)

**Engine**: Godot 4.7.2 | **Risk**: LOW
**Engine Notes**: Keine Post-Cutoff-API.

---

## Acceptance Criteria

- [ ] **AC-1** Lädt der Kern einen Stand, bei dem `uhr − zuletzt_aktiv ≥ besuch_pause_s` gilt, ruft er `Besuch.oeffnen_feststellen` genau einmal: `zuletzt_aktiv` wird mit der Uhr geschrieben, die Besuchsnummer steigt um 1.
- [ ] **AC-2** Danach öffnet der Kern das Fenster mit der Zielzeit genau einmal, und zwar erst nach `zielzeit_uebernehmen` und dem Neubau des Fensterzustands. Die Reihenfolge steht im Completion-Abschnitt; das Fenster gilt nach dem Neubau als geschlossen.
- [ ] **AC-3** Setzt derselbe Besuch fort, schreibt der Kern nichts und öffnet kein Fenster. Die Prüfsumme ist in beiden Fällen gleich wie ohne den Aufruf.
- [ ] **AC-4** Die Besuchsgrenze nach einem Laden mit Öffnen ist weiter die Länge des Logs (simulationskern/062, AC-4); Gesamtsuite grün.

---

## Implementation Notes

- Vorher prüfen, ob ein Nachweis- oder Kern-Test das heutige Verhalten festschreibt (`simulationskern_besuch_fenster_test.gd`, Nachweis-Tests). Ein solcher Test wird angepasst und im Completion-Abschnitt genannt.
- Completion Notes von simulationskern/062 halten fest: „`oeffnen_feststellen` wird beim Laden weiterhin nicht gerufen.“ Diese Story hebt das auf.

---

## Out of Scope

- Messung am Gerät (Safari verwirft Tabs): Prüfpunkt A
- Änderungen an `design/` und `docs/`

---

## Files

- `src/kern/kern.gd` (Ladepfad), `src/kern/besuch.gd` (nur falls nötig)
- `tests/unit/simulationskern/simulationskern_laden_oeffnen_test.gd` (neu)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/simulationskern/simulationskern_laden_oeffnen_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Dependencies

- Depends on: `production/epics/simulationskern/story-062-log-lesesicht-nutzdaten-und-besuchsgrenze.md`, `production/epics/simulationskern/story-037-besuch-und-fenster.md`, `production/epics/spielstand/story-030-kern-laden-uebernahme.md` (alle Complete)
- Unlocks: keine
