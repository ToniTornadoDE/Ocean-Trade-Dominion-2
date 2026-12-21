# Story 073: `Snapshot.sicht` für die Darstellung

> **Epic**: Simulationskern
> **Status**: Complete
> **Layer**: Foundation
> **Type**: Integration
> **Estimate**: S (wenige Stunden)
> **Manifest Version**: 2026-12-21
> **Last Updated**: 2026-12-21

## Context

**GDD**: `design/gdd/simulationskern.md` (Regel 23, Snapshots); Bedarf aus `design/gdd/zeitraffer-rueckkehr-logbuch.md` (Regel 19, Kasse von Besitzer 1) und `design/gdd/karte-und-netzdarstellung.md` (Hausfarbe)
**Requirement**: keine eigene TR-ID; Lücke zwischen ADR-0007 Key Interfaces und Code
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

ADR-0007 legt in den Key Interfaces `Snapshot.sicht(schluessel: StringName) -> Lesesicht` fest: die Lesesicht des Fachsystems zu seinem Zustandsschlüssel (ADR-0005 §3). In `src/kern/snapshot.gd` fehlt die Methode. Zeitraffer (Kasse aus `wirtschaft`, Story zeitraffer/008) und Karte (Hausfarbe aus `identitaet`, Story karte/001) brauchen sie und arbeiten bis dahin mit injizierten Quellen. Angelegt am 2026-12-21 von der Zeitraffer-Session nach Abstimmung mit Koordinator und Karte-Session (Wahl: Schlüsselliste anmelden, damit ein Snapshot nur gebrauchte Sichten kostet).

**ADR Governing Implementation**: ADR-0007: Darstellung: Lesesichten, Ereignisstrom, Render-on-Demand (Key Interfaces `Snapshot`, `LesesichtPort`); ADR-0005: Fachsystem-Modulvertrag (§3 Lesesichten)
**ADR Decision Summary**: Die Darstellung liest Fachsystem-Zustand nur über Lesesichten eines Snapshots, nie über das Register oder den Kern. Eine Lesesicht trägt `snapshot_id` und `gueltig_ab_s` des Snapshots und ändert nichts an Zustand, Prüfsumme oder Zufallsindex.
**ADR Version**: ADR-0007 2026-12-11; ADR-0005 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: LOW
**Engine Notes**: Reines GDScript.

**Control Manifest Rules (this layer)**:
- Required: Die Darstellung liest nur Snapshots und Lesesichten; der Snapshot ist unveränderlich.
- Forbidden: Die Darstellung ruft `lesesicht_register()` oder den Kern nie direkt.

---

## Acceptance Criteria

- [ ] **S-1** GIVEN am `LesesichtPort` des Hauptverlaufs sind die Schlüssel `wirtschaft` und `identitaet` angemeldet, WHEN `snapshot()` gerufen wird, THEN liefert `snapshot.sicht(&"wirtschaft")` die Lesesicht der Wirtschaft mit der `snapshot_id` und `gueltig_ab_s` = `spielzeit_s` dieses Snapshots, und `sicht(&"identitaet")` ebenso.
- [ ] **S-2** GIVEN ein Schlüssel ist nicht angemeldet oder kein Modul trägt ihn, THEN liefert `sicht` null; GIVEN der Zustand ändert sich nach `snapshot()`, THEN bleibt die Sicht des alten Snapshots unverändert (Wert beim Bauen).
- [ ] **S-3** GIVEN Sichten sind angemeldet und Snapshots werden gebaut, THEN sind Prüfsumme, Fehlerzähler und Zufallsindex des Hauptverlaufs gleich wie ohne Anmeldung.

---

## Implementation Notes

- `LesesichtPort.sichten_anmelden(schluessel: Array[StringName])`, nicht abstrakt (Standard: nichts), damit bestehende Doubles weiter gelten; `KernLesesichtPort` merkt die Liste.
- `KernLesesichtPort.snapshot()` baut für jeden angemeldeten Schlüssel `register.sicht(schluessel)` und stempelt `snapshot_id` und `gueltig_ab_s` mit den Werten des Snapshots; der Snapshot hält sie.
- `Snapshot.sicht(schluessel) -> Lesesicht`: gehaltene Sicht oder null.
- Fork-Ports und Doubles brauchen nichts; ohne Anmeldung liefert `sicht` null.

---

## Out of Scope

- Umstellung von `Besuchsgrenze` (Zeitraffer) und Karte auf `sicht`: in den jeweiligen Epics.

---

## Files

- `src/kern/snapshot.gd (sicht, sicht_ablegen)`
- `src/kern/ports/lesesicht_port.gd (sichten_anmelden, nicht abstrakt)`
- `src/kern/kern_lesesicht_port.gd (Anmeldung, Bau und Stempel der Sichten in snapshot())`
- `src/kern/kern.gd (Liste _sichten_angemeldet, an lesesicht_port() weitergegeben)`
- `tests/integration/simulationskern/simulationskern_snapshot_sicht_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/simulationskern/simulationskern_snapshot_sicht_test.gd` — must exist and pass

**Status**: [x] Created and passing (2026-12-21)

---

## Dependencies

- Depends on: None (Kern-Arbeit an `kern_lesesicht_port.gd` aus zeitraffer/018 zuerst committen)
- Unlocks: `production/epics/zeitraffer/story-008-besuchsgrenze-gesehen-bis-und-neu-ab.md` (Umstellung), `production/epics/karte/story-001-kartenknoten-liest-nur-snapshots.md` (Umstellung)

## Completion Notes
**Completed**: 2026-12-21
**Criteria**: 3/3 passing (S-1, S-2, S-3)
**Deviations**: /dev-story und /story-done von Hand in der Zeitraffer-Session (autonomer Auftrag des Nutzers vom 2026-12-21); kein separater /code-review-Lauf; Checkpoint `active.md` nicht ersetzt, weil mehrere Sessions ihn teilen
**Test Evidence**: tests/integration/simulationskern/simulationskern_snapshot_sicht_test.gd (4 Fälle, grün); Gegenprobe: ohne Stempel wird S-1 rot
**Run result**: unit simulationskern, unit und integration zeitraffer: 575 Fälle, 1 fremder Fehlschlag (Architektur-Scan meldet src/systeme/messung/lwme_text.gd:51 wanduhr, Datei unverändert seit 691ef677)
**Reviewed by**: lean (QL-Gates übersprungen)

## Calls beyond the design
- Anmeldung hängt am Kern (Array _sichten_angemeldet), weil Kern.lesesicht_port() je Aufruf eine neue Instanz liefert · kept 2026-12-21
- sichten_anmelden ersetzt die Liste; leere Liste meldet ab; doppelte Schlüssel zählen einmal · kept 2026-12-21
- Snapshot.sicht liefert dieselbe Instanz, keine Kopie (Lesesichten sind nur lesbar); Wirtschaft und Identität kopieren beim Bau bereits Werte, keine tiefe Kopie im Kern · kept 2026-12-21
- sicht_ablegen öffentlich mit Doc „nur KernLesesichtPort beim Bauen“ · kept 2026-12-21
- Test: identitaet als Double, Wirtschaft echt · kept 2026-12-21
