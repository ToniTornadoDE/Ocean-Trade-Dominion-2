# Story 003: Besuchssatz und Teststart

> **Epic**: Test-Messung
> **Status**: Complete
> **Layer**: Feature
> **Type**: Logic
> **Estimate**: M
> **Manifest Version**: 2026-12-21
> **Last Updated**: 2026-12-22 (umgesetzt test-first, Commit 338b1c50)

## Context

**GDD**: `design/gdd/test-messung.md` (Regeln 3 und 4, Edge Cases „Uhr“)
**Requirement**: `TR-messung-002`, `TR-messung-003`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0003: Host, Hauptschleife und Web-Plattform (§2, §3); ADR-0005 §7; ADR-0002 §15
**ADR Decision Summary**: Wanduhr, Zeitzonen-Offset und Build-Kennung sind Host-Eingänge; der Kern sieht keine Wanduhr. Die Messung liest Investitionen nur über Lesesichten und hält ihren Wert als Eigenabschnitt.
**ADR Version**: ADR-0003 2026-12-14; ADR-0005 2026-12-11; ADR-0002 2026-12-20

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Zeitzonenversatz aus `HostEingaenge` (Web: `Date.getTimezoneOffset`, Vorzeichen umgekehrt), nie aus `Time.get_time_zone_from_system()`.

**Control Manifest Rules (this layer)**:
- Forbidden: Den Zeitzonenversatz nicht über `Time.get_time_zone_from_system()` lesen (Foundation, ADR-0003 §3).
- Required: Leserechte je Leser nach der Tabelle „Lesewege“ in ADR-0005 §7 (Core).
- Required: Determinismus: im Kern 0 Wanduhr-Aufrufe (Foundation, Architektur-Scans).

---

## Acceptance Criteria

*From GDD `design/gdd/test-messung.md`, scoped to this story:*

- [ ] **AC-4** (Regel 3) GIVEN Fake-Uhr bei 1 795 000 000, Offset +60, Build „0.3.1“, `hub_pm` 500 und 3 Regionen, WHEN der Tab nach einer Pause von `besuch_pause_s` − 1 beziehungsweise `besuch_pause_s` Sekunden wieder sichtbar wird, THEN entsteht im ersten Fall kein Besuchssatz, im zweiten genau einer mit (1 795 000 000, 60, Index von „0.3.1“, 500, 3).
- [ ] **AC-5** (Regel 4) GIVEN eine leere Messung, WHEN zwei Besuche beginnen, THEN sind `start_utc_s` und `start_offset_min` gleich den Werten des ersten Satzes, und der zweite Besuch ändert sie nicht.
- [ ] **AC-22** (Edge Cases Uhr) GIVEN Start bei T, WHEN ein Besuch bei T − 86 400 beginnt, THEN wird der Satz mit seinen echten Werten gespeichert. GIVEN der Host liefert keinen Offset, WHEN ein Besuch beginnt, THEN ist `offset_min` 0. (Dass das Werkzeug den Satz nicht zählt, belegt Story 012.)

---

## Implementation Notes

*Derived from ADR-0003 §2 and ADR-0005 §7:*

- Einstieg `besuch_beginnen(wand_utc_s, offset_min, build_kennung, hub_pm, regionen)` auf der Messung; die Werte reicht der Host aus `HostUhr`, `HostEingaenge` und der Investitionen-Lesesicht herein (Dependency Injection, Fake-Uhr im Test).
- Auslöser in dieser Story nur „Kern meldet Öffnen“ (Kern Regel 17 mit `besuch_pause_s`); die anderen beiden Auslöser und die Sicherung vor dem Sicherungspunkt verdrahtet Story 007.
- Erster Satz setzt `start_utc_s`, `start_offset_min` und `person` (8 Hex-Zeichen). Die Zufallsquelle für `person` ist Host-Seite und injizierbar; sie berührt nie `ZufallZustand` des Kerns.
- `hub_pm` und `regionen` beim Besuchsbeginn lesen, also vor dem Nachholen.

---

## Out of Scope

- Story 004: Build-Index und Listengrenzen.
- Story 007: Auslöser neue Welt und Import, Sicherung.
- Story 012: Testtag-Formel und Zählung im Werkzeug.

---

## Files

- `src/systeme/messung/messung_stand.gd`
- `src/systeme/messung/messung_besuche.gd` (neu)
- `tests/unit/messung/messung_besuchssatz_test.gd` (neu)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/messung/messung_besuchssatz_test.gd` — must exist and pass

**Status**: [x] Created and passing

---

## Dependencies

- Depends on: `production/epics/messung/story-001-abschnitt-messung-v1-und-quelle.md`, `production/epics/messung/story-002-klasse-b-schalter-und-aus-zustand.md`
- Unlocks: `production/epics/messung/story-004-build-liste-und-listengrenzen.md`, `production/epics/messung/story-007-besuchsausloeser-und-sicherung.md`

## Completion Notes (2026-12-22)

- `MessungBesuche.status_pruefen(KernStatus)`: Öffnen = neuer Wert `oeffnen_seit` ungleich −1 (Muster des Zeitraffers); der Kern hat kein Öffnen-Signal.
- `person` kommt aus einer Host-Quelle (Callable), nicht aus dem Zufall des Kerns; Offset `null` gilt als 0.
- Tests mit echtem Kern brauchen Bilder vor der Pause, damit `zuletzt_aktiv` bestätigt ist.
- Tests: `tests/unit/messung/messung_besuchssatz_test.gd` 9 Fälle grün.
