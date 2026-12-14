# Story 014: Lücken-Erkennung und Fristen in sichtbarer Zeit

> **Epic**: Host
> **Status**: Complete
> **Layer**: Foundation
> **Type**: Logic
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-14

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

- [x] Liegt zwischen zwei Iterationen mehr als `sichtbar_luecke_ms`, ruft der Host nacheinander `sichtbarkeit_setzen(false)` und `sichtbarkeit_setzen(true)` (Test mit künstlicher Taktfolge, Grenzwerte 1 000 und 1 001 ms).
- [x] Eine Lücke zählt nicht zur sichtbaren Zeit; ein Versteckt-Zustand ebenso wenig. Der Test belegt, dass der Frist-Zähler in beiden Fällen stillsteht.
- [x] Ein bereits gemeldetes Versteckt (Story 013) löst keine zweite Lücken-Meldung aus.
- [x] `sichtbar_luecke_ms` und die Fristwerte kommen aus der Klasse-B-Datei.

---

## Zusätzliche Kriterien (Verdrahtung, Koordinator 2026-12-14, Sprint 17)

- [x] **AC-B1** `Host` bindet `HostAkku` an `Drosselung.akku_setzen` und `akku_fehlt` (`Ergebnis.akku`; nur mit Drosselung). *Herkunft: host/017, Commit edb2cc15.*
- [x] **AC-B2** `assets/data/host/host_werte.json` und `HostWerte` führen `drossel_pause_s` (120) und `akku_min_pm` (200). Die Zahlen stimmen mit ADR-0003 (Tabelle der Stellschrauben, Zeilen `drossel_pause_s` 120 und `akku_min_pm` 200) und host/017 überein. *Herkunft: host/017.*
- [x] **AC-B3** Der Host ruft vor `Kern.starten` `Kern.ereignisplan_anmelden(&"fracht")` auf (in `Host.starten`, nach dem Bau des Kerns). *Herkunft: fracht/026 Teil B, Commit 04d1e4be.*
- [x] **AC-B4 [ÜBERTRAGEN nach fracht/029 AC-B2]** Der Host setzt die Regionen aus den Weltdaten über den generischen Weg des Kerns an `regionen_setzen`. *Herkunft: fracht/026 Teil B.* **AUSGELAGERT** (siehe Implementation Notes): Der Kern bietet vor `Kern.starten` keinen generischen Weg, und der Host registriert weder Fachsysteme noch ruft er `Kern.starten`.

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
- `src/host/host_sichtbare_zeit.gd` (neu, Zähler und Lücken-Erkennung)
- `src/host/host_werte.gd`, `assets/data/host/host_werte.json` (AC-B2, `sichtbar_luecke_ms`)
- `tests/unit/host/host_akku_verdrahtung_test.gd` (AC-B1 bis AC-B3)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/host/host_luecke_fristen_test.gd` — must exist and pass.

**Status**: [x] Created and passing (`host_luecke_fristen_test.gd` 11 Tests, `host_akku_verdrahtung_test.gd` 6 Tests)

---

## Dependencies

- Depends on: `production/epics/host/story-013-sichtbarkeit-callbacks.md`
- Unlocks: None

---

## Completion Notes

**Abgeschlossen**: 2026-12-14 (Bahn H, S17-15). AC-1 bis AC-4 und AC-B1 bis AC-B3 umgesetzt; AC-B4 ausgelagert.

**Belege**: AC-1 `test_luecke_von_1000_ms_*`, `test_luecke_von_1001_ms_*`; AC-2 `test_luecke_zaehlt_nicht_*`, `test_versteckt_zaehlt_nicht_*`; AC-3 `test_gemeldetes_versteckt_*`, `test_rueckkehr_aus_versteckt_*`; AC-4 `test_luecke_und_fristwert_*`, `test_starten_baut_den_zaehler_*`; Schnittstelle V7 `test_stand_geht_je_iteration_vor_der_scheibe_*`. AC-B1 `test_acb1_*` (3), AC-B2 `test_acb2_*` (2), AC-B3 `test_acb3_*`.

**Entscheidungen**: (1) Neue Klasse `HostSichtbareZeit`; `Host.fristen_setzen` und `Eingaben.sichtbar_uhr_ms` (injizierbare ms-Uhr). (2) `sichtbar_luecke_ms` steht optional in `host_werte.json` (1000, Spanne 500 bis 5000 nach ADR-0003; fehlt der Schlüssel, ist die Erkennung aus). `journal_frist_ms`, `platz_frist_ms`, `nachhol_sicherung_s` liest der Host nicht: Kern und Spielstand vergleichen selbst (ADR-0003 V7). (3) Nach einer Lücke und nach jedem Wechsel der Sichtbarkeit zählt der nächste Abstand nicht (höchstens eine Iteration grob, laut ADR zulässig). (4) Reihenfolge je Iteration: Lücke, Spielstand-Stand, Kern-Stand, `Kern.bild`.

**AC-B4 ausgelagert**: `Fracht.regionen_setzen` hängt am Fachsystem. Der Kern hat vor `Kern.starten` keinen generischen Weg (`module_in_ordnung()` ist bis zum Start leer, `_registriert` privat), der Host registriert keine Fachsysteme und ruft `Kern.starten` nicht. Weg nach dem Start: `module_in_ordnung()` durchlaufen und bei `has_method(&"regionen_setzen")` aus dem `WeltLeser` (Hafen auf `region_id`) rufen; dafür braucht es den Ort, an dem der Host `Kern.starten` ruft (Einstieg-Epic), oder einen Kern-Haken in `src/kern/` (Bahn K).
