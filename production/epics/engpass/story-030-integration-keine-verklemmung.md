# Story 030: Integration: keine Verklemmung der Umsteige-Bremse

> **Epic**: Engpass und Grundsätze
> **Status**: Complete
> **Layer**: Core
> **Type**: Integration
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-15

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

- [x] **AC-22** GIVEN `EG-Netz` ohne Zufluss, an Hafen 2 600 TEU von b nach 4 und 60 TEU Welt 2→4, an Hafen 3 600 TEU von b nach 1 und 60 TEU Welt 3→1, je ein K auf X, Y, Z, WHEN 20 Tage laufen, THEN lädt jedes Y-Schiff an Hafen 2 und 3 `min(frei, eigene Ladung seiner Richtung)` TEU, die Welt-Ladung wartet, bis w am nächsten Umsteigehafen unter 600 fällt, am Ende sind alle 1320 TEU abgeliefert, E ist 0.

---

## Implementation Notes

- Der Testtreiber legt die Ladung über `ladung_anlegen` an. Die Länge ist bei S knapp; bleibt der Lauf über 4 h Bauzeit, wird die Story geteilt (Aufbau, Lauf).

---

## Out of Scope

- Story 031: Stabilität bei Zufluss

---

## Files

- `tests/integration/engpass/engpass_keine_verklemmung_test.gd`
- `tests/support/engpass/engpass_schiffe_aufbau.gd` (neuer optionaler Parameter `linien` für mehrere Linien)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/engpass/engpass_keine_verklemmung_test.gd` OR playtest doc

**Status**: [x] Created, 2 Tests grün

---

## Dependencies

- Depends on: `production/epics/engpass/story-029-integration-bremse-und-rueckgabe.md`, `production/epics/engpass/story-026-integration-phasenfolge-20-vor-40.md`
- Unlocks: `production/epics/engpass/story-031-integration-stabilitaet-60-tage.md`

---

## Completion Notes
**Completed**: 2026-12-15
**Criteria**: 1/1 passing
**Deviations**: Keine zur GDD. ADVISORY: Gesamtsuite Exit 100 wegen fremdem Test `tests/integration/host/host_spielstart_test.gd::test_ac1_neun_stellen_mit_echten_klassen_e_bleibt_null` (Bahn H, 2 Failures, 1 Error), nicht angefasst. Alle Engpass-Tests der Suite grün.
**Test Evidence**: `tests/integration/engpass/engpass_keine_verklemmung_test.gd` (2 Tests: Bremse/Ladereihenfolge, Endstand 1320 TEU). Falsche Erwartung (1321) schlug fehl und wurde zurückgenommen.
**Reviewed by**: self, no independent review (Engine-Helfer nicht gestartet, kein Agent-Tool; code-review Phasen 1, 3-6 und Testbarkeit selbst gelesen)

## Calls beyond the design
- Echtes Schiffe-System, Ereignisse in Reihenfolge (zeit, Phase aus Regeldaten, quelle) ohne Kern; 20 Tage im Nachholen (`_lauf`). · kept 2026-12-15
- Ladung wird nach der Zuteilung der drei Schiffe angelegt: Legt man sie davor an, wird die Ladung von b an Hafen 2 beim Zuteilen von Z zu Welt-Ladung (b=0). Beobachtung, kein Befund gegen die GDD; offen für Fracht-Bahn. · kept 2026-12-15
- `EngpassSchiffeAufbau.bauen` bekam den Parameter `linien` (Standard unverändert). · kept 2026-12-15
