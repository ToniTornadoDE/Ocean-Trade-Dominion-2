# Story 033: Integration: live, Nachholen und Speichern/Laden

> **Epic**: Engpass und Grundsätze
> **Status**: Ready
> **Layer**: Core
> **Type**: Integration
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: wird von /dev-story gesetzt

## Context

**GDD**: `design/gdd/engpass-und-grundsaetze.md` (Regel 17; AC-30)
**Requirement**: `TR-engpass-006`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Das Szenario `EG` läuft live, in einem Stück nachgeholt und mit Speichern und Laden an Tag 12 bei bestehender Warteschlange an Hafen 3. P ist in allen Läufen gleich, und `stau_seit` nach dem Laden ist der gespeicherte Wert; beim Laden wird nichts neu berechnet.

**ADR Governing Implementation**: ADR-0002: Spielstand und Speicher-Port (§8, §9)
**ADR Decision Summary**: Der Abschnitt je System wird gespeichert und beim Laden übernommen; Abgeleitetes wird neu gebaut, Gespeichertes nicht neu berechnet.
**ADR Version**: 2026-12-12

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Keine nach dem Wissensstand neuen APIs betroffen.

**Control Manifest Rules (this layer)**:
- Required: Fake-Speicher des Testgerüsts
- Forbidden: Neuberechnung von `stau_seit` beim Laden
- Guardrail: P in allen drei Läufen gleich

---

## Acceptance Criteria

*Aus `design/gdd/engpass-und-grundsaetze.md`, auf diese Story zugeschnitten:*

- [ ] **AC-30** GIVEN `EG`, WHEN es live, in einem Stück nachgeholt und mit Speichern und Laden an Tag 12 bei bestehender Warteschlange an Hafen 3 läuft, THEN ist P in allen Läufen gleich, und `stau_seit` nach dem Laden ist der gespeicherte Wert.

---

## Implementation Notes

- Fake-Speicher: `production/epics/simulationskern/story-010-fake-speicher.md`; Laden: `production/epics/spielstand/story-030-kern-laden-uebernahme.md`.

---

## Out of Scope

- Story 025: Schritt 9 der Ladefolge

---

## Files

- `tests/integration/engpass/engpass_speichern_laden_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/engpass/engpass_speichern_laden_test.gd` OR playtest doc

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/engpass/story-032-integration-determinismus.md`, `production/epics/engpass/story-025-integration-ladefolge-schritt-9.md`, `production/epics/simulationskern/story-010-fake-speicher.md`
- Unlocks: `production/epics/engpass/story-034-integration-fork.md`
