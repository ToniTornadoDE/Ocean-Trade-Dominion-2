# Story 024: Startstelle: Systeme anmelden, `Kern.starten` und Startweg aufrufen

> **Epic**: Host
> **Status**: Ready
> **Layer**: Foundation
> **Type**: Integration
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-15 (angelegt durch producer, Planung Sprint 19; Befund aus Review oder Sprintende-Befunden von Sprint 18; Ausformulierung durch technical-director vor Beginn)

## Context

**GDD**: `design/gdd/einstieg.md`; `design/gdd/simulationskern.md`
**ADR Governing Implementation**: ADR-0003 (Host); ADR-0005 (Anmeldung)

**Engine**: Godot 4.7.2 | **Risk**: LOW
**Engine Notes**: Keine Post-Cutoff-API; nur GDScript und `RefCounted`.

Älterer Sprintende-Befund: Es fehlt die eine Stelle, die beim Spielstart alle Fachsysteme anmeldet und `Kern.starten` sowie den Startweg aufruft. Gefordert war eine Story im Epic Einstieg. Unter `production/epics/` gibt es kein Epic Einstieg; die Story liegt deshalb im Epic Host. Anlegen des Epics Einstieg ist Aufgabe S19-A2.

---

## Acceptance Criteria

- [ ] **AC-1** Beim Start meldet genau eine Stelle alle Fachsysteme in Systemordnung an, ruft `Kern.starten` und danach den Startweg auf.
- [ ] **AC-2** Ein Integrationstest startet über diese Stelle mit den echten Regeldaten und prüft: alle Systeme angemeldet, E bleibt 0, kein `ereignisphase_fehlt`.
- [ ] **AC-3** Scheitert der Start (zum Beispiel doppelte Arten, simulationskern/053), meldet die Stelle den Fehler über `Ergebnis.fehler` (host/015 AC-B1) und startet den Startweg nicht.
- [ ] **AC-4** Retained Screenshot des gestarteten Spiels in `production/qa/evidence/`, falls die Stelle Sichtbares ändert.

---

## Implementation Notes

- Gegen host/009, host/010 und host/015 abgrenzen: dort stehen Teile der Verdrahtung schon. Diese Story liefert nur die fehlende Startstelle.

---

## Out of Scope

- Alles, was die ACs nicht nennen; Änderungen an `design/` und `docs/` laufen als Aufgaben im Sprintplan.

## Files

- `src/host/**`
- `tests/integration/host/`

## Test Evidence

**Story Type**: Integration
**Status**: [ ] offen

## Dependencies

- Depends on: `production/epics/host/story-015-gruendung-und-welt-seed.md`, `production/epics/host/story-010-host-anmeldungen-vor-dem-laden.md`, `production/epics/simulationskern/story-053-doppelte-arten-lassen-start-scheitern.md`, `production/epics/weltdaten/story-029-regeldaten-phasen-fracht-und-kostenprobe.md`
- Unlocks: siehe Sprintplan `production/sprints/sprint-019.md`
