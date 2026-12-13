# Story 002: Fixture `M` (welt_mini) als konstante Daten

> **Epic**: Weltdaten
> **Status**: Complete
> **Layer**: Foundation
> **Type**: Config/Data
> **Estimate**: S
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-13

## Context

**GDD**: `design/gdd/weltdaten.md`
**Requirement**: `TR-weltdaten-004`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0004: Regeldaten, Weltdaten und Datenformat
**ADR Decision Summary**: Der Lader bekommt die Dateiinhalte als Text, `FileAccess` ruft nur der Host. So bleibt der Lader ohne Dateisystem mit konstanten Fixtures testbar.
**ADR Version**: 2026-11-23

**Engine**: Godot 4.7.2 | **Risk**: MEDIUM
**Engine Notes**: Fixtures sind GDScript-Konstanten; kein `FileAccess`, kein Import.

**Control Manifest Rules (this layer)**:
- Required: Testdaten liegen in `tests/fixtures/weltdaten/` als Konstanten oder Fabrikfunktionen; Zahlen stehen auch in Fixtures als Strings.
- Forbidden: geteilter veränderlicher Zustand zwischen Tests; Dateizugriff in Unit-Tests.
- Guardrail: Jeder Test baut seine Fixture neu (Fabrikfunktion liefert tiefe Kopie).

---

## Acceptance Criteria

*Aus GDD `design/gdd/weltdaten.md`, Abschnitt Acceptance Criteria (Fixtures):*

- [x] `welt_mini.gd` liefert `M` als Roh-Text-Fabrik: 2 Regionen (Häfen 1 und 2 in Region 1, Häfen 3 und 4 in Region 2), 4 Häfen, 6 Distanzzeilen mit den Werten 60, 80 und 100, 2 Schiffsklassen mit Platzhaltern für Geld.
- [x] Eine Variante liefert dieselben Einträge in verwürfelter Reihenfolge; beide Varianten haben nach Normalisierung gleichen Inhalt.
- [x] Zwei Aufrufe der Fabrik liefern unabhängige Kopien: Ändern der ersten ändert die zweite nicht.

---

## Implementation Notes

*Aus dem GDD-Abschnitt Acceptance Criteria und ADR-0004 Abschnitt 1:*

Die Fixture trägt die Regeldaten-Datei als JSON-Text im Aufbau von `regeldaten.json`, Abschnitt `welt`, mit allen Zahlen als Strings. Die Geometrie-Fixtures `K`, `D` und `U` gehören zu den Bauwerkzeug-Stories 016 bis 019 und werden dort angelegt. Der Helfer `mit_abdruck(roh)` entsteht in Story 003.

---

## Out of Scope

- Story 003: `mit_abdruck(roh)`.
- Story 014 bis 019: Geometrie-Fixtures `K`, `D`, `U`.

---

## Files

- `tests/fixtures/weltdaten/welt_mini.gd`
- `tests/unit/weltdaten/weltdaten_fixture_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Config/Data
**Required evidence**:
- Config/Data: smoke check pass (`production/qa/smoke-*.md`); die Fixture-Selbsttests laufen im Unit-Lauf mit.

**Status**: [x] Created: `tests/unit/weltdaten/weltdaten_fixture_test.gd` (11 Tests, im Unit-Lauf)

---

## Dependencies

- Depends on: None
- Unlocks: `production/epics/weltdaten/story-007-welt-leser.md`, `production/epics/weltdaten/story-008-lader-pflichtfelder-und-abdruck.md`, `production/epics/weltdaten/story-012-darstellung-leser-fehlerpfad.md`

---

## Completion Notes

**Completed**: 2026-12-13
**Files**: `tests/fixtures/weltdaten/welt_mini.gd` (`class_name WeltMini`), `tests/unit/weltdaten/weltdaten_fixture_test.gd`
**Tests**: 11 Fälle grün; gesamte Suite Exit 0 (353 Fälle).
**Entscheidungen**: Schnittstelle `WeltMini.daten()`, `daten_verwuerfelt()` (tiefe Kopien), `roh()`, `roh_verwuerfelt()` (JSON-Text). Listenschlüssel `regionen`, `haefen`, `distanzen`, `schiffsklassen` (ADR-0004 nennt sie nicht; Story 007/008 müssen sie übernehmen oder hier anpassen). `abdruck` ist leer, Story 003 setzt ihn. Geld-Platzhalter `"1"`. Die Normalisierung im Test ist eine lokale Nachbildung von ADR-0004 Abschnitt 3 bis `Abdruck` (Story 009ff.) existiert.
**Offen**: Smoke-Check-Bericht (`production/qa/smoke-*.md`) liegt beim Koordinator; der vorhandene `smoke-2026-12-12.md` stammt von vor dieser Story. Config/Data ist bei `testing.strict.config` unset ADVISORY.
**Reviewed by**: lead-programmer (/code-review und /story-done nachgeholt nach SKILL.md am 2026-12-13; review_gate skill-gates=skip, kein Engine-Helfer und kein QL-TEST-COVERAGE gestartet). Befund CODE-REVIEW: APPROVED WITH SUGGESTIONS.
**Hinweise aus dem Review (ADVISORY, an Story 007/008 und Weltdaten-ADR)**:
- Listenschlüssel `regionen`, `haefen`, `distanzen`, `schiffsklassen` und die Feldnamen stehen weder in ADR-0004 noch im GDD (GDD nennt nur Feldnamen je Eintrag, Regel 5 und Tabelle Zeilen 60 bis 67). Story 007/008 müssen sie übernehmen; ein ADR-0004-Nachtrag sollte sie festschreiben.
- `welt_mini.gd:13-15`: `regeldaten_version` und `abdruck` liegen auf derselben Ebene wie die Listen. ADR-0004 §1 und §3 sehen ein Bündel mit einer `regeldaten_version` und einem Abschnitt `welt` mit eigenem Abdruck vor, der `regeldaten_version` und Abdruck nicht mitzählt. Die Fixture hat keinen `welt`-Mantel; der Kopfkommentar "im Aufbau von regeldaten.json" stimmt so nur für den Inhalt des Abschnitts. Story 003/008 müssen Mantel und Abdruck-Ort festlegen.
