# Story 024: Startstelle: Systeme anmelden, `Kern.starten` und Startweg aufrufen

> **Epic**: Host
> **Status**: Complete
> **Layer**: Foundation
> **Type**: Integration
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-15

## Context

**GDD**: `design/gdd/einstieg.md`; `design/gdd/simulationskern.md`
**ADR Governing Implementation**: ADR-0003 (Host); ADR-0005 (Anmeldung)

**Engine**: Godot 4.7.2 | **Risk**: LOW
**Engine Notes**: Keine Post-Cutoff-API; nur GDScript und `RefCounted`.

Älterer Sprintende-Befund: Es fehlt die eine Stelle, die beim Spielstart alle Fachsysteme anmeldet und `Kern.starten` sowie den Startweg aufruft. Gefordert war eine Story im Epic Einstieg. Unter `production/epics/` gibt es kein Epic Einstieg; die Story liegt deshalb im Epic Host. Anlegen des Epics Einstieg ist Aufgabe S19-A2.

---

## Acceptance Criteria

- [x] **AC-1** Beim Start meldet genau eine Stelle alle Fachsysteme in Systemordnung an, ruft `Kern.starten` und danach den Startweg auf.
- [~] **AC-2** (verschoben nach `host/026`, Entscheidung technical-director 2026-12-15, sonst Zyklus über host/025) Ein Integrationstest startet über diese Stelle mit den echten Regeldaten und prüft: alle Systeme angemeldet, E bleibt 0, kein `ereignisphase_fehlt`.
- [x] **AC-3** Scheitert der Start (zum Beispiel doppelte Arten, simulationskern/053), meldet die Stelle den Fehler über `Ergebnis.fehler` (host/015 AC-B1) und startet den Startweg nicht.
- [~] **AC-4** (entfällt: die Stelle ändert nichts Sichtbares; kein Screenshot nötig) Retained Screenshot des gestarteten Spiels in `production/qa/evidence/`, falls die Stelle Sichtbares ändert.

---

## Implementation Notes

- Gegen host/009, host/010 und host/015 abgrenzen: dort stehen Teile der Verdrahtung schon. Diese Story liefert nur die fehlende Startstelle.

---

## Out of Scope

- Alles, was die ACs nicht nennen; Änderungen an `design/` und `docs/` laufen als Aufgaben im Sprintplan.

## Files

- `src/host/**`
- `src/host/host_start.gd` (neu)
- `tests/integration/host/host_start_test.gd` (neu)
- `src/host/host_start.gd` (host/025: Wirtschaft anmelden, `Engpass.wirtschaft_setzen`)

## Test Evidence

**Story Type**: Integration
**Status**: [x] `tests/integration/host/host_start_test.gd` grün (6 Tests); AC-2 liegt bei host/026

## Dependencies

- Depends on: `production/epics/host/story-015-gruendung-und-welt-seed.md`, `production/epics/host/story-010-host-anmeldungen-vor-dem-laden.md`, `production/epics/simulationskern/story-053-doppelte-arten-lassen-start-scheitern.md`, `production/epics/weltdaten/story-029-regeldaten-phasen-fracht-und-kostenprobe.md`
- Unlocks: siehe Sprintplan `production/sprints/sprint-019.md`

## Completion Notes
**Completed**: 2026-12-15 (AC-2 nach host/026 verschoben, AC-4 entfällt; Entscheidung TD siehe unten)
**Criteria**: AC-1 und AC-3 belegt (`host_start_test.gd`: `test_start_meldet_systeme_an_startet_kern_und_ruft_startweg`, `test_start_mit_umgekehrter_liste_liefert_systemordnung`, `test_start_scheitert_meldet_fehler_und_ruft_startweg_nicht`, `test_start_mit_doppelter_stelle_scheitert`, `test_start_ohne_welt_meldet_fehler`, `test_start_mit_vorhandenem_fehler_tut_nichts`). AC-3 prüft eine fehlende und eine doppelte Stelle; die doppelte Art (simulationskern/053) ist nicht gesondert getestet.
**AC-2 offen**: `HostStart.starten` nimmt eine fertige `Array[Fachsystem]`-Liste. Ein Start mit den echten Systemen und echten Regeldaten braucht (A) Systeme für identitaet, investitionen und ki (in `src/` nicht vorhanden), (B) Wirtschaft (host/025), (C) Regeldaten für Liniennetz, Engpass, Schiffe und Fracht (`regeldaten.json` hat nur `ereignisse` und `welt`). Entscheidung liegt bei Producer und TD.
**AC-4**: entfällt, nichts Sichtbares ändert sich.
**Offen**: `Host.starten` ruft `HostStart` noch nicht; das folgt mit host/026 AC-3.
**Entscheidung TD (2026-12-15)**: Lücke A über echte Modulhüllen (`identitaet/001`, `investitionen/001`, `ki/001`), keine Kernänderung; B: host/025 vor dem echten Start; C: `weltdaten/030`. Der echte Start ist `host/026`. Diese Story schließt mit AC-1 und AC-3.
**Eigene Entscheidungen**: Fehlerarten `kern_start` und `startweg` (`HostStart.FEHLER_*`), nicht über den FehlerPort (E bleibt); Welt kommt als Parameter.
**Reviewed by**: self, no independent review (kein Engine-Helfer gestartet; Engine-Review NOT ASSESSED).

## Calls beyond the design
- Fehlerarten `kern_start` und `startweg` (`HostStart.FEHLER_*`, `src/host/host_start.gd`); Welt als Parameter · kept 2026-12-15 (Koordinator-Vorgabe: Empfehlung nehmen)
