# Story 030: Integration: keine Verklemmung der Umsteige-Bremse

> **Epic**: Engpass und Grundsätze
> **Status**: Ready
> **Layer**: Core
> **Type**: Integration
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: wird von /dev-story gesetzt

## Context

**GDD**: `design/gdd/engpass-und-grundsaetze.md` (Regel 11; AC-22)
**Requirement**: `TR-engpass-004`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Eigene Ladung wird nie gebremst, damit zwei volle Umsteigehäfen einander nicht blockieren. Der Lauf über 20 Tage zeigt, dass alle Ladung ankommt.

**ADR Governing Implementation**: ADR-0005: Fachsystem-Modulvertrag (§8)
**ADR Decision Summary**: Fachsysteme laufen im selben Schritt synchron; die Bremse prüft Fracht gegen die Grenze aus `lade_regeln`.
**ADR Version**: 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Keine nach dem Wissensstand neuen APIs betroffen.

**Control Manifest Rules (this layer)**:
- Required: Lauf ohne Zufluss (`aufkommen` 0); E gleich 0 am Ende
- Forbidden: Zeit aus der Systemuhr
- Guardrail: Testdauer 20 simulierte Tage im Nachholen, nicht in Echtzeit

---

## Acceptance Criteria

*Aus `design/gdd/engpass-und-grundsaetze.md`, auf diese Story zugeschnitten:*

- [ ] **AC-22** GIVEN `EG-Netz` ohne Zufluss, an Hafen 2 600 TEU von b nach 4 und 60 TEU Welt 2→4, an Hafen 3 600 TEU von b nach 1 und 60 TEU Welt 3→1, je ein K auf X, Y, Z, WHEN 20 Tage laufen, THEN lädt jedes Y-Schiff an Hafen 2 und 3 `min(frei, eigene Ladung seiner Richtung)` TEU, die Welt-Ladung wartet, bis w am nächsten Umsteigehafen unter 600 fällt, am Ende sind alle 1320 TEU abgeliefert, E ist 0.

---

## Implementation Notes

- Der Testtreiber legt die Ladung über `ladung_anlegen` an. Die Länge ist bei S knapp; bleibt der Lauf über 4 h Bauzeit, wird die Story geteilt (Aufbau, Lauf).

---

## Out of Scope

- Story 031: Stabilität bei Zufluss

---

## Files

- `tests/integration/engpass/engpass_keine_verklemmung_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/engpass/engpass_keine_verklemmung_test.gd` OR playtest doc

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/engpass/story-029-integration-bremse-und-rueckgabe.md`, `production/epics/engpass/story-026-integration-phasenfolge-20-vor-40.md`
- Unlocks: `production/epics/engpass/story-031-integration-stabilitaet-60-tage.md`
