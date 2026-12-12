# Story 032: Integration: bitgleiche Doppelläufe

> **Epic**: Engpass und Grundsätze
> **Status**: Ready
> **Layer**: Core
> **Type**: Integration
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: wird von /dev-story gesetzt

## Context

**GDD**: `design/gdd/engpass-und-grundsaetze.md` (Regel 16; AC-29)
**Requirement**: `TR-engpass-005`, `TR-engpass-006`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Das Szenario `EG` läuft zweimal headless, einmal mit umgekehrter Einfügefolge gleichzeitiger Ereignisse. `engpass`, Log und P sind bitgleich, das System zieht 0 Zufallswerte, plant 0 Ereignisse, E ist 0. Der Web-Teil des AC (Chromium und Safari auf dem iPhone 18 Pro) gehört nicht zu dieser Story.

**ADR Governing Implementation**: ADR-0001: Simulationskern (Constraints Determinismus); ADR-0008 (§Test)
**ADR Decision Summary**: Der Kern ist deterministisch; Ereignisse gleicher Sekunde und Phase ordnen sich über `quelle`, nicht über die Einfügefolge.
**ADR Version**: 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Keine nach dem Wissensstand neuen APIs betroffen.

**Control Manifest Rules (this layer)**:
- Required: Vergleich über Prüfsumme und Wertbaum des Abschnitts
- Forbidden: Einfügefolge als Ordnung
- Guardrail: E gleich 0

---

## Acceptance Criteria

*Aus `design/gdd/engpass-und-grundsaetze.md`, auf diese Story zugeschnitten:*

- [ ] **AC-29 (headless)** GIVEN `EG`, WHEN es zweimal headless läuft, einmal mit umgekehrter Einfügefolge gleichzeitiger Ereignisse, THEN sind `engpass`, Log und P bitgleich, das System zieht 0 Zufallswerte, plant 0 Ereignisse, E ist 0.

---

## Implementation Notes

- **Nicht abgedeckt:** der Satz „Dasselbe gilt im Web-Build in Chromium und Safari auf dem iPhone 18 Pro“. Er braucht Geräte und das Plugin `playwright@claude-plugins-official`; er gehört in die Messung der Web-Plattform (siehe Bericht).

---

## Out of Scope

- Story 024: statische Prüfung

---

## Files

- `tests/integration/engpass/engpass_determinismus_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/engpass/engpass_determinismus_test.gd` OR playtest doc

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/engpass/story-024-statische-pruefung-determinismus.md`, `production/epics/engpass/story-031-integration-stabilitaet-60-tage.md`, `production/epics/engpass/story-006-zustandsabschnitt-schreiben-lesen.md`
- Unlocks: `production/epics/engpass/story-033-integration-speichern-laden-nachholen.md`
