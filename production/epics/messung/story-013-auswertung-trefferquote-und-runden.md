# Story 013: Auswertungswerkzeug: Trefferquote und Runden je Build

> **Epic**: Test-Messung
> **Status**: Complete
> **Layer**: Feature
> **Type**: Logic
> **Estimate**: S
> **Manifest Version**: 2026-12-21
> **Last Updated**: 2026-12-22 (umgesetzt test-first, Commit 20372f5d)

## Context

**GDD**: `design/gdd/test-messung.md` (Formel `treffer und trefferquote_pm`; Regel 7 Status 3)
**Requirement**: `TR-messung-???` (die Registry hat keinen Eintrag für das Auswertungswerkzeug `tools/test-messung/`)
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0008: Test- und Messinfrastruktur; ADR-0004 §2
**ADR Decision Summary**: Deterministische headless Tests mit Datei-Fixtures; Ganzzahlen aus `LWME` nie über JSON-Zahlen lesen.
**ADR Version**: ADR-0008 2026-12-07; ADR-0004 2026-11-23

**Engine**: Godot 4.7.2 | **Risk**: HIGH (JSON-Verhalten)
**Engine Notes**: Promille als Ganzzahl rechnen, kein `float`.

**Control Manifest Rules (this layer)**:
- Required: Determinismus; keine Fließkommawerte (Global, Fließkomma-Scan).

---

## Acceptance Criteria

*From GDD `design/gdd/test-messung.md`, scoped to this story:*

- [ ] **AC-15** (Formel `trefferquote_pm`, Grenzen) GIVEN Fixtures mit (a) 0 bewerteten Sätzen, (b) einem Satz sp +2, se 0, (c) einem Satz sp 0, se 0, (d) 40 bewerteten Sätzen, davon 31 mit gleichem Vorzeichen, WHEN das Werkzeug läuft, THEN meldet es (a) „keine Daten“ ohne Zahl, (b) 0 ‰, (c) 1000 ‰, (d) 775 ‰. Zusätzliche Sätze mit Status 1 oder 2 ändern keine dieser Ausgaben.
- [ ] **AC-16** (Runden) GIVEN eine Fixture mit den Builds „0.3.1“ und „0.4.0“, WHEN das Werkzeug je Runde auswertet, THEN gibt es Rückkehr-Tage, Quote und die Nebenwerte `gegenrichtung_n`, `stufe_genau_n` und `unvollstaendig_n` für jeden Build getrennt aus.
- [ ] **AC-28** (Teil Werkzeug) Ein Eingriff mit Status 3 zählt nicht für `trefferquote_pm` und wird getrennt ausgewiesen.

---

## Implementation Notes

- Erweiterung von `tools/test-messung/lwme_auswertung.gd` aus Story 012.
- Nur Status 0 zählt für die Quote; Status 3 getrennt; Status 1 und 2 nur in den Listenzahlen.

---

## Out of Scope

- Schwelle der Trefferquote für Kriterium 2 (GDD Open Question 3, technical-director, vor Prüfpunkt C).

---

## Files

- `tools/test-messung/lwme_auswertung.gd`
- `tests/fixtures/messung/`
- `tests/unit/messung/messung_auswertung_quote_test.gd` (neu)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/messung/messung_auswertung_quote_test.gd` — must exist and pass

**Status**: [x] Created and passing

---

## Dependencies

- Depends on: `production/epics/messung/story-012-auswertung-rueckkehr-tage.md`, `production/epics/messung/story-006-status-3-kauf-im-fenster.md`
- Unlocks: None

## Completion Notes (2026-12-22)

- Quote nur über Status 0; Status 3 getrennt (`mit_kauf_n`, `mit_kauf_treffer_n`); „keine Daten“ ohne Zahl.
- Tests: `tests/unit/messung/messung_auswertung_quote_test.gd` 7 Fälle grün.
