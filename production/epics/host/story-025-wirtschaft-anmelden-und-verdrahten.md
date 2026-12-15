# Story 025: Wirtschaft im Host anmelden und verdrahten

> **Epic**: Host
> **Status**: Complete
> **Layer**: Foundation
> **Type**: Integration
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-15

## Context

**GDD**: `design/gdd/wirtschaft-und-abrechnung.md`
**ADR Governing Implementation**: ADR-0005 §8 (`apis_verdrahten`)

**Engine**: Godot 4.7.2 | **Risk**: LOW
**Engine Notes**: Keine Post-Cutoff-API; nur GDScript und `RefCounted`.

Älterer Sprintende-Befund: Der Host meldet Wirtschaft nicht an. Danach muss `Fracht.apis_verdrahten` die `WirtschaftApi` wieder holen, und der Host muss `Engpass.wirtschaft_setzen` rufen.

---

## Acceptance Criteria

- [x] **AC-1** Der Host meldet Wirtschaft an der Startstelle (host/024) an.
- [x] **AC-2** Nach der Anmeldung holt `Fracht.apis_verdrahten` die `WirtschaftApi`; ein Test prüft, dass sie nicht null ist.
- [x] **AC-3** Der Host ruft `Engpass.wirtschaft_setzen` mit der `WirtschaftApi`; ein Test prüft den Aufruf.
- [~] **AC-4** (verschoben nach `host/026`, Entscheidung Koordinator 2026-12-15 nach dem Vorbild host/024 AC-2: der Start mit echten Regeldaten braucht alle Modulhüllen und Regeldaten, die erst host/026 liefert) Start mit den echten Regeldaten: E bleibt 0.

---

## Implementation Notes

- Hängt an `Weltdaten.betriebskosten_tag` (weltdaten/028), sonst fehlt Wirtschaft im echten Start die Methode.

---

## Out of Scope

- Alles, was die ACs nicht nennen; Änderungen an `design/` und `docs/` laufen als Aufgaben im Sprintplan.

## Files

- `src/host/**`
- `src/host/host_start.gd` (Wirtschaft anmelden, `Engpass.wirtschaft_setzen`)
- `src/systeme/engpass/engpass.gd` (nur Doc-Kommentar von `wirtschaft_setzen`)
- `src/systeme/fracht/fracht.gd` (Sonderfreigabe: nur `apis_verdrahten`, eine Zeile `_wirtschaft = register.api(&"wirtschaft", &"WirtschaftApi") as WirtschaftApi`)
- `tests/integration/host/host_start_wirtschaft_test.gd` (neu)
- `WaDouble` angemeldet in: `tests/integration/fracht/fracht_kern_anbindung_test.gd`, `fracht_abschnitt_test.gd`, `fracht_modul_registrierung_test.gd`, `fracht_regeldaten_phasen_test.gd`, `tests/integration/simulationskern/simulationskern_fork_verdrahtung_test.gd`, `tests/unit/host/host_startweg_test.gd`

## Test Evidence

**Story Type**: Integration
**Status**: [~] `host_start_wirtschaft_test.gd` grün (3 Tests: AC-1, AC-2, AC-3, Gegenprobe); AC-4 liegt bei host/026

## Dependencies

- Depends on: `production/epics/host/story-024-startstelle-anmelden-kern-starten-startweg.md`, `production/epics/wirtschaft/story-008-modulhuelle-api-und-startzustand.md`, `production/epics/engpass/story-018-wert-ersatz.md`, `production/epics/fracht/story-017-wegplan-nach-laden-und-fork.md`, `production/epics/weltdaten/story-028-betriebskosten-tag-in-echten-weltdaten.md`
- Unlocks: siehe Sprintplan `production/sprints/sprint-019.md`

## Completion Notes
**Completed**: 2026-12-15 (3/3 ohne AC-4; AC-4 nach host/026 verschoben)
**Doc-Kommentare**: `wirtschaft_setzen` in `fracht.gd` und `engpass.gd` aktualisiert (nur Kommentare).
**Criteria**: AC-1 (`test_ac1_ac2_fracht_holt_die_wirtschaft_api`), AC-2 (derselbe, `is_same` zur Api der Wirtschaft), AC-3 (`test_ac3_host_setzt_die_wirtschaft_api_an_engpass`). AC-4 liegt bei host/026.
**Eigene Entscheidungen**: `HostStart` meldet `Wirtschaft.api()` vor `Kern.starten` an (erste `Wirtschaft` der Liste) und ruft danach `wirtschaft_setzen` am Modul `engpass`. Tests, die echte Fracht starten, melden `WaDouble` an. Veraltete Doc-Kommentare an `Fracht.wirtschaft_setzen` und `Engpass.wirtschaft_setzen` ("Host meldet noch nicht an") nicht angefasst.
**Reviewed by**: self, no independent review.

## Calls beyond the design
- `HostStart` nimmt die erste `Wirtschaft` der Liste; `wirtschaft_setzen` nur an das Modul `engpass` (`src/host/host_start.gd`) · kept 2026-12-15
