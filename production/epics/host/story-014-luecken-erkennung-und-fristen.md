# Story 014: Lücken-Erkennung und Fristen in sichtbarer Zeit

> **Epic**: Host
> **Status**: Ready
> **Layer**: Foundation
> **Type**: Logic
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: —

## Context

**GDD**: `design/gdd/simulationskern.md` (Regel 11, AC-78 Journal-Frist; Edge Cases „Tab und Abbruch“)
**Requirement**: `TR-zeitraffer-010` (zweiter Weg zum Verstecken) und Fristen nach ADR-0003 §6; stützt TR-spielstand-006 (Epic Spielstand)
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0003: Host, Hauptschleife und Web-Plattform
**ADR Decision Summary**: Liegt zwischen zwei Iterationen mehr als `sichtbar_luecke_ms` (Platzhalter 1 000), behandelt der Host das wie Versteckt und wieder Sichtbar. `journal_frist_ms`, `platz_frist_ms` und `nachhol_sicherung_s` misst der Host nur in sichtbarer Zeit mit `Time.get_ticks_msec()`.
**ADR Version**: 2026-12-12

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: `OS.get_ticks_msec()` ist verboten; es gilt `Time.get_ticks_msec()`.

**Control Manifest Rules (this layer)**:
- Required: Lücken über `sichtbar_luecke_ms` gelten als Versteckt und wieder Sichtbar.
- Required: Fristen zählen nur sichtbare Zeit.
- Forbidden: `OS.get_ticks_msec()`.

---

## Acceptance Criteria

- [ ] Liegt zwischen zwei Iterationen mehr als `sichtbar_luecke_ms`, ruft der Host nacheinander `sichtbarkeit_setzen(false)` und `sichtbarkeit_setzen(true)` (Test mit künstlicher Taktfolge, Grenzwerte 1 000 und 1 001 ms).
- [ ] Eine Lücke zählt nicht zur sichtbaren Zeit; ein Versteckt-Zustand ebenso wenig. Der Test belegt, dass der Frist-Zähler in beiden Fällen stillsteht.
- [ ] Ein bereits gemeldetes Versteckt (Story 013) löst keine zweite Lücken-Meldung aus.
- [ ] `sichtbar_luecke_ms` und die Fristwerte kommen aus der Klasse-B-Datei.

---

## Implementation Notes

- Schnittstelle (ADR-0003 §6, Nachtrag 2026-12-13, V7): Der Host führt den Zähler `sichtbare_zeit_ms()` (ganze ms ab 0, steigt nur bei sichtbarem Tab, steht in Versteckt und in einer Lücke über `sichtbar_luecke_ms` still, wird nicht gespeichert) und meldet seinen Stand einmal je Iteration vor der Scheibe des Kerns mit `Kern.sichtbare_zeit_setzen(ms)` und `Spielstand.sichtbare_zeit_setzen(ms)`. Kern und Spielstand vergleichen selbst gegen die Fristwerte. `UhrPort` und `ScheibenPort` bleiben unverändert.
- Die Uhr für die Messung ist injizierbar, damit der Test deterministisch bleibt.

---

## Out of Scope

- Anwendung der Fristen im Kern und im Spielstand (Epics Simulationskern, Spielstand)
- Callbacks: Story 013

---

## Files

- `src/host/host_sichtbarkeit.gd`
- `src/host/host.gd`
- `tests/unit/host/host_luecke_fristen_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/host/host_luecke_fristen_test.gd` — must exist and pass.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/host/story-013-sichtbarkeit-callbacks.md`
- Unlocks: None
