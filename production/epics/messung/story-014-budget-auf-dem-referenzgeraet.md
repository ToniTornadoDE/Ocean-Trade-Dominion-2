# Story 014: Budget auf dem Referenzgerät

> **Epic**: Test-Messung
> **Status**: Blocked — BLOCKED: Die Messung braucht das Referenzgerät iPhone 18 Pro und die gebaute Story 011. Das Budget steht seit dem 2026-12-23 in ADR-0008 §7.
> **Layer**: Feature
> **Type**: Integration
> **Estimate**: S
> **Manifest Version**: 2026-12-21
> **Last Updated**: 2026-12-23 (Budget in ADR-0008 §7)

## Context

**GDD**: `design/gdd/test-messung.md` (Acceptance Criteria „Messung auf dem Referenzgerät“)
**Requirement**: `TR-messung-008`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0008: Test- und Messinfrastruktur (§7, Nachtrag 2026-12-23)
**ADR Decision Summary**: ADR-0008 liefert Sonden und Messwerkzeug im Messbau; eine Story, die eine offene Messung trägt, misst sie über ihre Abnahmekriterien. §7 legt Budget und Messverfahren fest.
**ADR Version**: 2026-12-07, Nachtrag 2026-12-23

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Messung im Web-Export auf dem Gerät; Build-Profiler, nicht headless.

**Control Manifest Rules (this layer)**:
- Required: Eine Story, die eine offene Messung trägt, misst sie über ihre Abnahmekriterien; diese Messungen stehen nicht in der Messliste (Global).

---

## Acceptance Criteria

*From GDD `design/gdd/test-messung.md`, scoped to this story:*

- [ ] **AC-25** (Budget) GIVEN volle Listen, WHEN „Messung teilen“ geöffnet wird, THEN steht der Text in höchstens 100 ms, und die Übernahme eines Fensters mit 3 Eingriffen kostet höchstens 1 ms. Messverfahren: Build-Profiler, 3 Warmläufe, danach 20 Läufe; die Grenze gilt für das Maximum der 20 Läufe, der Median wird mit berichtet. Ein Lauf der Übernahme umfasst 100 Übernahmen auf je frischem Stand; es zählt die Laufdauer geteilt durch 100.

---

## Implementation Notes

- Sonde im Messbau (`src/host/messbau/`) für `LwmeText.bauen` und `fenster_bereit`; Werte in `production/qa/evidence/` ablegen.
- Grenzen als Klasse-B-Werte anlegen und lesen (ADR-0008 §7), nicht als Konstante im Code.

---

## Out of Scope

- Optimierung von Story 006 (`log_lesen` in Blöcken), falls das Budget verfehlt wird: Befund an technical-director.

---

## Files

- `src/host/messbau/` (Sonde)
- `production/qa/evidence/messung-budget-evidence.md` (neu)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: dokumentierte Gerätemessung in `production/qa/evidence/messung-budget-evidence.md`

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/messung/story-005-eingriffssaetze-bei-bereit.md`, `production/epics/messung/story-010-lwme-text-bauen.md`, `production/epics/messung/story-011-menue-und-sheet-messung-teilen.md`; Referenzgerät
- Unlocks: None
