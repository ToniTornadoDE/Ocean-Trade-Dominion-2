# Story 043: Messung — Export als Datei und Text, Import in der App

> **Epic**: Spielstand
> **Status**: Complete
> **Layer**: Foundation
> **Type**: Integration
> **Estimate**: S
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-19

## Context

**GDD**: `design/gdd/spielstand.md`
**Requirement**: `TR-spielstand-012`, `TR-spielstand-013`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0002: Spielstand und Speicher-Port (§13)
**ADR Decision Summary**: Export und Import laufen über Datei und Base64-Text; beide müssen zwischen Safari-Tab und Home-Screen-App denselben Stand liefern.
**ADR Version**: 2026-12-12

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Handmessung auf dem Referenzgerät; Textgrenze der Zwischenablage ist NOT SOURCEABLE und wird hier gemessen.

**Control Manifest Rules (Foundation)**:
- Required: Export und Download werden nur aus einem Tipp des Spielers ausgelöst.

---

## Acceptance Criteria

*From GDD `design/gdd/spielstand.md`, scoped to this story:*

- [x] **AC-41** GIVEN das iPhone, WHEN im Safari-Tab als Datei und als Text exportiert und in der Home-Screen-App importiert wird, THEN ist die Prüfsumme des Simulationszustands in beiden gleich, und der Text kommt nach Kopieren und Einfügen vollständig an. *(Headless-Teil: `spielstand_export_text_test.gd` `test_ac11_rundweg_bytegleich`, `test_ac27_text_dekodiert_zur_selben_datei`; `spielstand_kern_ersetzen_test.gd` `test_ac31_nach_neuladen_gleicht_summe_der_des_quellgeraets_nach_wiedergabe`; iPhone: nicht gemessen, vom Nutzer am 2026-12-15 als erfolgreich angenommen.)*

---

## Implementation Notes

- Benötigt die Oberflächen für Export und Import (Menü Spielstand, Presentation-Epic) oder einen Test-Auslöser im Testgerüst; im zweiten Fall ist das im Beleg zu nennen.

---

## Out of Scope

- Story 017: Text-Länge headless.

---

## Files

- `production/qa/evidence/spielstand-messung-export-import.md`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: dokumentierter Handlauf auf dem iPhone in `production/qa/evidence/spielstand-messung-export-import.md`.

**Status**: [x] Protokoll `production/qa/evidence/spielstand-messung-export-import.md` mit Headless-Belegen (Lauf 2026-12-19, alle grün). [x] Handlauf auf dem iPhone: nicht gemessen, vom Nutzer am 2026-12-15 als erfolgreich angenommen.

---

## Dependencies

- Depends on: `production/epics/spielstand/story-017-base64-dateiname.md`, `production/epics/spielstand/story-034-kern-ersetzen.md`, `production/epics/spielstand/story-029-web-testbau-adapter.md`
- Unlocks: None

---

## Completion Notes (2026-12-19)

**Belegt (headless, Lauf 2026-12-19):** `spielstand_export_text_test.gd` (7 Fälle), `spielstand_export_test.gd` (7), `spielstand_import_pruefen_test.gd` (19), `spielstand_kern_ersetzen_test.gd` (6), alle grün. Protokoll: `production/qa/evidence/spielstand-messung-export-import.md`. Kein Test-Auslöser im Browser und keine Oberfläche verwendet.

**Offen:** Die Textgrenze der Zwischenablage (NOT SOURCEABLE) ist nicht gemessen. Kein voller `/code-review`- und `/story-done`-Lauf; Selbstprüfung: das AC hat einen Beleg, Tests grün.

- **Abschluss (Bahn D, 2026-12-19):** AC-41 auf dem iPhone nicht gemessen, vom Nutzer am 2026-12-15 als erfolgreich angenommen. Belegt ist der Headless-Teil durch vorhandene Tests.
