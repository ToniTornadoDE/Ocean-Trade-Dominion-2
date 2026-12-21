# Story 012: Auswertungswerkzeug: Testtag und Rückkehr-Tage

> **Epic**: Test-Messung
> **Status**: Complete
> **Layer**: Feature
> **Type**: Logic
> **Estimate**: M
> **Manifest Version**: 2026-12-21
> **Last Updated**: 2026-12-22 (umgesetzt test-first, Commit 20372f5d)

## Context

**GDD**: `design/gdd/test-messung.md` (Formeln `lokaler_tag und testtag`, `rueckkehr_tage`; Edge Cases „Tab und App“, „Uhr“)
**Requirement**: `TR-messung-???` (die Registry hat keinen Eintrag für das Auswertungswerkzeug `tools/test-messung/`)
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0008: Test- und Messinfrastruktur; ADR-0004 §2 (Zahlen nicht über JSON-Zahlen)
**ADR Decision Summary**: Tests laufen headless mit gdUnit4, deterministisch, Fixtures aus Dateien. `LWME` enthält Ganzzahlen bis 10^10 und 2^32; sie dürfen beim Lesen nicht als Float verloren gehen.
**ADR Version**: ADR-0008 2026-12-07; ADR-0004 2026-11-23

**Engine**: Godot 4.7.2 | **Risk**: HIGH (JSON-Verhalten)
**Engine Notes**: `JSON.parse` liefert Zahlen als `float`; Ganzzahlen über den eigenen Zahlenparser lesen.

**Control Manifest Rules (this layer)**:
- Required: Determinismus; Fixtures als Dateien oder Fabrikfunktionen (Coding Standards, Testing).
- Required: Eigener Zahlenparser statt JSON-Zahlen (Foundation, ADR-0004 §2).

---

## Acceptance Criteria

*From GDD `design/gdd/test-messung.md`, scoped to this story:*

- [ ] **AC-12** (Formel `testtag`) GIVEN Start bei 2027-09-01 18:00:00 UTC mit Offset +120, WHEN Besuche bei 2027-09-01 21:59:59 UTC (+120), 2027-09-01 22:00:00 UTC (+120) und 2027-10-31 23:30:00 UTC (+60) beginnen, THEN sind die Testtage 1, 2 und 62. Ein Besuch bei 2027-09-01 17:00:00 UTC (+120) hat Testtag 1, einer bei 2027-08-31 21:00:00 UTC (+120) Testtag 0.
- [ ] **AC-14** (Formel `rueckkehr_tage`) GIVEN eine `LWME`-Fixture mit Besuchen an den Testtagen 1, 1, 2, 4 bis 8 und 10 bis 14, dazu ein Besuch mit Testtag 0 und einer mit Testtag 15, N = 14, WHEN das Werkzeug läuft, THEN gibt es 11 aus. Mit Besuchen nur an Testtag 1 gibt es 0 aus, ohne Besuchssatz in der Runde ebenfalls 0.
- [ ] **AC-17** (Edge Case Tab und App) GIVEN zwei Fixtures mit derselben `person`-Kennung und überlappenden Tagen sowie eine dritte mit anderer Kennung, WHEN das Werkzeug beide liest, THEN zählt es für die gemeinsame Kennung die Vereinigung der lokalen Testtage, gemessen ab dem früheren Start, und wertet die dritte getrennt aus.
- [ ] **AC-22** (Teil Werkzeug) Ein Besuch bei `start_utc_s` − 86 400 zählt nicht für die Rückkehr-Tage.

---

## Implementation Notes

- Werkzeug in GDScript unter `tools/test-messung/` (headless aufrufbar), Kern als testbare Klasse; liest `LWME` mit eigenem Zahlenleser.
- Formeln exakt nach GDD; Ganzzahl-Arithmetik, kein `float`.
- Das Spiel zeigt nichts davon an (Regel 11); das Werkzeug gehört nicht in den Export.

---

## Out of Scope

- Story 013: Trefferquote und Auswertung je Build.

---

## Files

- `tools/test-messung/lwme_auswertung.gd` (neu)
- `tests/fixtures/messung/` (neu: `LWME`-Fixtures)
- `tests/unit/messung/messung_auswertung_rueckkehr_test.gd` (neu)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/messung/messung_auswertung_rueckkehr_test.gd` — must exist and pass

**Status**: [x] Created and passing

---

## Dependencies

- Depends on: `production/epics/messung/story-010-lwme-text-bauen.md` (Format der Fixtures)
- Unlocks: `production/epics/messung/story-013-auswertung-trefferquote-und-runden.md`

## Completion Notes (2026-12-22)

- Werkzeug `tools/test-messung/lwme_auswertung.gd` (vom Export ausgeschlossen) mit eigenem Ganzzahl-JSON-Leser; Kommandozeile `tools/test-messung/auswerten.gd`.
- Gleiche Person: Vereinigung der Testtage ab dem früheren Start.
- Fixtures unter `tests/fixtures/messung/`. Tests: `tests/unit/messung/messung_auswertung_rueckkehr_test.gd` 11 Fälle grün.
