# Story 011: Sicherungsformeln — `platz_faellig`, Uhr, Frist und Platzwechsel

> **Epic**: Spielstand
> **Status**: Ready
> **Layer**: Foundation
> **Type**: Logic
> **Estimate**: S
> **Manifest Version**: 2026-12-12
> **Last Updated**: wird von /dev-story gesetzt

## Context

**GDD**: `design/gdd/spielstand.md`
**Requirement**: `TR-spielstand-005`, `TR-spielstand-006`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0003: Host, Hauptschleife und Web-Plattform (Fristen zählen nur sichtbare Zeit); ADR-0002 §6 (zwei Plätze im Wechsel)
**ADR Decision Summary**: Sicherungspunkte und die Frist `platz_frist_ms` zählen nur sichtbare Zeit; der Platz mit der niedrigeren Sicherungsnummer wird überschrieben, ein ungültiger zuerst.
**ADR Version**: 2026-12-12 (ADR-0003: 2026-12-12)

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Reine Ganzzahlrechnung; die Uhr kommt über `UhrPort` (Fake-Uhr `U`), nicht aus `Time`.

**Control Manifest Rules (Foundation)**:
- Required: Fristen wie `platz_frist_ms` zählen nur sichtbare Zeit.
- Required: Gameplay- und Tuning-Werte (`platz_takt_s`, `journal_platz_max`, `platz_frist_ms`) kommen aus der Datendatei, nie hartcodiert.
- Forbidden: Kein Code außer Host und Spielstand-Adapter verwendet `Time`, `OS`, `Engine` oder `JavaScriptBridge`.

---

## Acceptance Criteria

*From GDD `design/gdd/spielstand.md`, scoped to this story:*

- [ ] **AC-07** GIVEN `platz_takt_s` 120 und `journal_platz_max` 8, WHEN `platz_faellig` rechnet, THEN sind (130 s, 3) und (20 s, 8) wahr, (20 s, 3) falsch, (119 s, 7) falsch, (120 s, 0) wahr; ist `sichtbar` oder `live` falsch, oder `eintrag_offen` oder `schreibt` wahr, ist das Ergebnis falsch.
- [ ] **AC-08** GIVEN `t_platz_ok` 10000 und `U` springt auf 9000, WHEN geprüft wird, THEN ist `t_platz_ok` 9000; bei 9119 ist `platz_faellig` ohne Journal-Auslöser falsch, bei 9120 wahr.
- [ ] **AC-10** GIVEN ein Schreiben, das bei `t_start_ms` 0 beginnt, WHEN 4999 beziehungsweise 5000 ms sichtbare Zeit vergehen, THEN ist `platz_frist_abgelaufen` falsch beziehungsweise wahr; weitere 60 000 ms bei verstecktem Tab ändern den Wert nicht.
- [ ] **AC-12** GIVEN Plätze mit den Sicherungsnummern (7, 8) beziehungsweise (ungültig, 5), WHEN gesichert wird, THEN geht das Schreiben auf den Platz mit Nummer 7 und trägt Nummer 9, beziehungsweise auf den ungültigen Platz und trägt Nummer 6.

---

## Implementation Notes

- Schwellen liest jeder Test aus der Datendatei (GDD Acceptance Criteria, Kopf).
- Die Sichtbarkeit meldet der Kern (Fake-Sichtbarkeit `V` in Tests); der Spielstand liest sie nicht selbst.

---

## Out of Scope

- Story 012: Schreibablauf mit `FakeAdapter`.
- Story 032: Sicherungspunkte im Zusammenspiel mit dem Kern (AC-17, AC-18).

---

## Files

- `src/spielstand/sicherung_regeln.gd`
- `assets/data/spielstand/spielstand_werte.json` (Tuning-Werte, falls der Pfad des Projekts nicht anders vorgibt)
- `tests/unit/spielstand/spielstand_sicherungsformeln_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/spielstand/spielstand_sicherungsformeln_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/spielstand/story-003-rollback-fall-b-auswertung.md` (Gate „bestanden“)
- Unlocks: Story 012, 032
