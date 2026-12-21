# Story 002: Klasse-B-Schalter und Zustand Aus

> **Epic**: Test-Messung
> **Status**: Complete
> **Layer**: Feature
> **Type**: Logic
> **Estimate**: S
> **Manifest Version**: 2026-12-21
> **Last Updated**: 2026-12-22 (umgesetzt test-first, Commit 73e0df97)

## Context

**GDD**: `design/gdd/test-messung.md` (Regel 2, States and Transitions, Tuning Knobs)
**Requirement**: `TR-messung-005`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0004: Regeldaten, Weltdaten und Datenformat (§1)
**ADR Decision Summary**: Stellschrauben sind Klasse B in eigenen Dateien außerhalb der Regeldaten-Version; der Lader nimmt eine Gruppe ganz an oder lehnt sie ganz ab und prüft sichere Bereiche.
**ADR Version**: 2026-11-23

**Engine**: Godot 4.7.2 | **Risk**: HIGH (JSON-Verhalten; MEDIUM für den Rest)
**Engine Notes**: Zahlen nie über die JSON-Zahlen der Engine lesen; der eigene Zahlenparser aus ADR-0004 gilt.

**Control Manifest Rules (this layer)**:
- Required: Klasse B in `assets/data/stellschrauben/vorgaben.json` und `stellschrauben.json`; je Gruppe ganz angenommen oder ganz abgelehnt (Foundation, ADR-0004 §1).
- Forbidden: Klasse B nie in die Regeldaten-Datei legen (ADR-0004 Alternative 4).
- Required: Klasse-B-Werte und Schwellen kommen aus den Stellschrauben-Dateien, nie aus Konstanten in Code oder Test (Global).

---

## Acceptance Criteria

*From GDD `design/gdd/test-messung.md`, scoped to this story:*

- [ ] **AC-3** (Regel 2, Teil Abschnitt) GIVEN `messung_aktiv` = false und ein vorhandener Abschnitt `messung`, WHEN 3 Besuche beginnen und ein Fenster Bereit wird, THEN ist `messung` bytegleich wie vorher. (Der Menü-Teil gehört zu Story 011.)
- [ ] **Regel 2 / TR-messung-005** Die Werte `messung_aktiv`, `besuche_max`, `eingriffe_max`, `builds_max`, `weltwechsel_max` und `test_tage` stehen als eigene Gruppe in der Klasse B mit den sicheren Spannen der Tuning Knobs. Ein Umschalten ändert weder die Regeldaten-Version noch verwirft es Zwischenstände.

---

## Implementation Notes

*Derived from ADR-0004 §1:*

- Gruppe „Test-Messung“ in `vorgaben.json` mit den Startwerten aus den Tuning Knobs (true, 512, 512, 16, 16, 14); der Lader prüft die Spannen (128–2048, 128–2048, 4–64, 4–64, 2–60). Ein Fehler lehnt nur diese Gruppe ab.
- `messung_aktiv` = false: Die Quelle hängt nichts an und liefert den geladenen Wert unverändert zurück; ein vorhandener Abschnitt bleibt im Platz.
- `messung_aktiv` als 0/1 oder als Wahrheitswert der Klasse-B-Datei lesen, aber nie als `bool` in den Wertbaum schreiben.

---

## Out of Scope

- Story 011: Menüpunkt „Messung teilen“ verborgen bei Aus.
- Story 004: Anwendung der Grenzen auf die Listen.

---

## Files

- `assets/data/stellschrauben/vorgaben.json`
- `src/welt/lader.gd` (Gruppenprüfung; andere Sessions ändern die Datei gerade, vorher `git status` prüfen)
- `src/systeme/messung/messung_quelle.gd`
- `tests/unit/messung/messung_klasse_b_test.gd` (neu)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/messung/messung_klasse_b_test.gd` — must exist and pass

**Status**: [x] Created and passing

---

## Dependencies

- Depends on: `production/epics/messung/story-001-abschnitt-messung-v1-und-quelle.md`
- Unlocks: `production/epics/messung/story-003-besuchssatz-und-teststart.md`, `production/epics/messung/story-004-build-liste-und-listengrenzen.md`

## Completion Notes (2026-12-22)

- Neue Klasse-B-Gruppe `messung` im Lader (`src/welt/lader.gd`), Werte als Text; `MessungEinstellungen.aus_werten`, Feld `LadeBefund.messung_einstellungen`.
- Fehler in den Vorgaben → Stufe 4; Fehler in der aktiven Datei → Rückfall nur dieser Gruppe auf die Vorgaben.
- Lader-Tests, die Klasse B von Hand bauen, haben die neuen Felder bekommen (identitaet, prognose, weltdaten, Fixture `stellschrauben_bm0.json`).
- AC-3 (Aus bytegleich) mit Gegenprobe: ohne die Aus-Prüfung in `MessungQuelle.aendern` wird der Test rot.
- Tests: `tests/unit/messung/messung_klasse_b_test.gd` 11 Fälle grün; weltdaten 148, brennpunkte 130 grün.
