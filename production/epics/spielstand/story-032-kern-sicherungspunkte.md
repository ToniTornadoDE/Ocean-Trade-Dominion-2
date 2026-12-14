# Story 032: Mit dem Kern — Sicherungspunkte (Nachholen, Verstecken)

> **Epic**: Spielstand
> **Status**: Ready
> **Layer**: Foundation
> **Type**: Integration
> **Estimate**: S
> **Manifest Version**: 2026-12-12
> **Last Updated**: wird von /dev-story gesetzt

## Context

**GDD**: `design/gdd/spielstand.md`
**Requirement**: `TR-spielstand-005`, `TR-spielstand-006`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0003: Host, Hauptschleife und Web-Plattform (§6, Sicherungsanstoß beim Verstecken); ADR-0002 §6
**ADR Decision Summary**: Der Host stößt die Sicherung beim Verstecken über `Kern.sichtbarkeit_setzen(false)` an; den Platz schreibt der Kern über `SpeicherPort`. Fristen zählen nur sichtbare Zeit.
**ADR Version**: 2026-12-12

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Benötigt den echten Kern, die Fake-Uhr `U` und die Fake-Sichtbarkeit `V`.

**Control Manifest Rules (Foundation)**:
- Required: Nur der Kern schreibt `zuletzt_aktiv` und den Platz; der Host ruft `SpeicherPort` nicht selbst auf.
- Required: Ein Platz wird nur am Ereignisrand und nur ohne offenen Journal-Eintrag geschrieben.

---

## Acceptance Criteria

*From GDD `design/gdd/spielstand.md`, scoped to this story:*

- [ ] **AC-17** GIVEN `ST` im Nachholen über 10 · `nachhol_sicherung_s` Wanduhrsekunden, WHEN `U` läuft, THEN gibt es genau 10 Platzschreiben und ein weiteres am Ende des Nachholens.
- [ ] **AC-18** GIVEN Live mit sichtbarem Tab, WHEN `V` den Tab versteckt, THEN startet ein zusätzlicher Versuch, und `t_platz_ok` bleibt bis zu seiner Bestätigung unverändert. Bestätigt `FS` ihn, endet „nicht gesichert“, `t_platz_ok` ist gesetzt, und die enthaltenen Journal-Einträge zählen für Regel 9. Bestätigt `FS` ihn nicht, schreibt das Spiel nach dem Wiedersichtbarwerden am ersten Ereignisrand.

---

## Implementation Notes

- `zuletzt_aktiv` und `zielzeit` laufen über `SpeicherPort.klein_schreiben`, aufgerufen vom Kern; diese Story fügt keinen Weg vom Host oder vom Spielstand aus hinzu.

---

## Out of Scope

- Story 011: Formeln.
- Story 012: Schreibablauf.
- Host-Epic: Sichtbarkeits-Callbacks im Browser.

---

## Files

- `src/kern/kern.gd`
- `tests/integration/spielstand/spielstand_kern_sicherungspunkte_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/spielstand/spielstand_kern_sicherungspunkte_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/spielstand/story-011-sicherungsformeln.md`, `production/epics/spielstand/story-012-platzschreiben.md`, `production/epics/spielstand/story-030-kern-laden-uebernahme.md`
- Unlocks: Story 040
