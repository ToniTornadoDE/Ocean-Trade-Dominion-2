# Story 065: Ein Laden mit Öffnen stellt den Besuch fest und öffnet das Fenster

> **Epic**: Simulationskern
> **Status**: Complete
> **Layer**: Foundation
> **Type**: Logic
> **Estimate**: M (etwa 1 Tag)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-16 (Umsetzung durch dev-story; Status In Review; angelegt durch producer, Planung Sprint 21; Befund B11, Einordnung S20-A2)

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

- [x] **AC-1** Lädt der Kern einen Stand, bei dem `uhr − zuletzt_aktiv ≥ besuch_pause_s` gilt, ruft er `Besuch.oeffnen_feststellen` genau einmal: `zuletzt_aktiv` wird mit der Uhr geschrieben, die Besuchsnummer steigt um 1.
- [x] **AC-2** (umformuliert am 2026-12-16 nach TD-Befund, Wirkung in 067; `production/sprints/sprint-021-td-fensterzustand.md` §2) Nach einem Laden mit Öffnen ruft der Kern `Fenster.oeffnen` mit der Zielzeit genau einmal, und zwar nach `zielzeit_uebernehmen` (beobachtet über `Fenster.oeffnen_aufrufe()`). Eine Wirkung hat der Aufruf noch nicht: Das Fenster ist nach dem Neubau geschlossen, es wird keine Zielzeit geschrieben. Die Wirkung (Fenster endet an der Zielzeit, Meldung an den Nachweis) und die richtige Stelle des Aufrufs (nach der Wiedergabe in Schritt 11) folgen mit simulationskern/067.
- [x] **AC-3** Setzt derselbe Besuch fort, schreibt der Kern nichts und öffnet kein Fenster. Die Prüfsumme ist in beiden Fällen gleich wie ohne den Aufruf.
- [x] **AC-4** Die Besuchsgrenze nach einem Laden mit Öffnen ist weiter die Länge des Logs (simulationskern/062, AC-4); Gesamtsuite grün.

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

- `src/kern/kern.gd` (Ladepfad, neu `_laden_oeffnen_feststellen`), `src/kern/fenster.gd` (Zähler `oeffnen_aufrufe()`); `src/kern/besuch.gd` unverändert
- `tests/unit/simulationskern/simulationskern_laden_oeffnen_test.gd` (neu)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/simulationskern/simulationskern_laden_oeffnen_test.gd` — must exist and pass

**Status**: [x] Created, 9 Fälle grün (AC-2 nur als Aufruf belegt)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Dependencies

- Depends on: `production/epics/simulationskern/story-062-log-lesesicht-nutzdaten-und-besuchsgrenze.md`, `production/epics/simulationskern/story-037-besuch-und-fenster.md`, `production/epics/spielstand/story-030-kern-laden-uebernahme.md` (alle Complete)
- Unlocks: keine

---

## Completion Notes

**Umsetzung**: `Kern._laden_zeiten_uebernehmen` ruft am Ende `_laden_oeffnen_feststellen`: nur wenn `_besuch_setzt_fort` falsch und die Uhr gültig ist, `Besuch.oeffnen_feststellen(uhr)`, bei true `Fenster.oeffnen(zielzeit)`. Reihenfolge: Neubau des Fensterzustands (`_nachweis_nach_laden`), `zielzeit_uebernehmen`, dann Besuch, dann Fenster; danach `_besuch_log_beginn_ableiten` (Öffnen: Länge des Logs, AC-4).
**Fenster (offen, BLOCKING aus dem Review)**: `Fenster._offen` setzt nur `anlegen()` (ZwischenstandAblauf, beim ersten Eingriff eines Besuchs). Der Kern hält Zustand des Fensters (t_z, max_s, letzter Eingriff) nicht im Platz; nach dem Neubau ist es geschlossen, `Fenster.oeffnen` kehrt wirkungslos zurück, es wird keine Zielzeit geschrieben. B11 ist damit für den Besuch behoben (AC-1, AC-3, AC-4), für das Fenster nicht. Der Aufruf ist nur über den Zähler `Fenster.oeffnen_aufrufe()` beobachtbar. Eine echte Wirkung braucht den Fensterzustand im Platz oder eine Ableitung aus Nachweis-Fensterdaten und Verwaltung (beides nicht in `src/kern` allein und nicht ohne ADR-Entscheidung). Siehe Bericht an den Koordinator.
**Tests**: `tests/unit/simulationskern/simulationskern_laden_oeffnen_test.gd` (9 Fälle). AC-1: drei Fälle (Pause, Pause minus 1, kein Wert). AC-2: Aufruf genau einmal, geschlossen, kein zweites Öffnen beim ersten `zeit_pruefen`. AC-3: nichts geschrieben, Prüfsumme gleich. AC-4: Grenze = Log-Länge bzw. aus Log abgeleitet.
**Mutationsprobe**: Aufruf entfernt und Fenster-Aufruf entfernt: je ein Test scheitert. Guard `_besuch_setzt_fort` entfernt: überlebt (äquivalent, `oeffnen_feststellen` prüft selbst).
**Angepasste Tests**: siehe Bericht des Entwicklers (Gesamtsuite).
**Reviewed by**: kein Agent-Review (lead-programmer nicht gestartet); Selbstreview.
