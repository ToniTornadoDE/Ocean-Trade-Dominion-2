# Story 022: Brennpunkt-Sheet mit echter Karte: Fokus über der Oberkante

> **Epic**: Entscheidungs-Oberfläche
> **Status**: In Review
> **Layer**: Presentation
> **Type**: Integration
> **Estimate**: S
> **Manifest Version**: 2026-12-21
> **Last Updated**: 2026-12-23 (Test gebaut, wartet auf Review)

## Context

**GDD**: `design/gdd/entscheidungs-oberflaeche.md` (Regel 20; AC-32); Gegenstück: `design/gdd/karte-und-netzdarstellung.md` AC-24
**Requirement**: `TR-oberflaeche-006`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Erster Lauf von Oberfläche und echter Karte zusammen: Das Brennpunkt-Sheet meldet seine Oberkante, die Karte verschiebt den Fokus darüber. GDD OQ-12 (Fokus auf 320 × 568) wird hier mit beobachtet.

**ADR Governing Implementation**: ADR-0007: Darstellung (§1 Ruf-Schnittstellen, §5 Übergänge)
**ADR Decision Summary**: Die Karte erhält Fokus und Sheet-Oberkante über ihre Ruf-Eingänge und verschiebt sich in 200 ms; die Oberfläche kennt nur diese Rufe.
**ADR Version**: 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: keine besonderen.

**Control Manifest Rules (this layer)**:
- Required: Rufe an die Karte nur über deren Ruf-Eingänge.
- Forbidden: Referenz der Karte auf `KommandoPort`.
- Guardrail: Fokus nach 200 ms ganz über der Oberkante.

---

## Acceptance Criteria

- [x] **AC-32** (Karte, Auto-Versatz) **GIVEN** echte Karte und Brennpunkt Rotterdam in `EO_REF`, **WHEN** das Brennpunkt-Sheet öffnet, **THEN** liegt das Fokus-Rechteck nach 200 ms ganz über der gemeldeten Oberkante (Karte AC-24).

---

## Implementation Notes

- Integrationstest mit echter Karte und `FAKE_LS`, kein Simulationskern.
- Zusätzlich auf `EO_KLEIN` beobachten und das Ergebnis zu OQ-12 / BP-OQ-3 im Story-Abschluss notieren (keine eigene Abnahme).

---

## Out of Scope

- Epic Karte: Auto-Versatz selbst (karte/story-011)

---

## Files

- `tests/integration/entscheidungs_oberflaeche/sheet_mit_karte_test.gd` (neu)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/entscheidungs_oberflaeche/sheet_mit_karte_test.gd`, grün.

**Status**: [x] grün (3 Fälle)

---

## Dependencies

- Depends on: `production/epics/entscheidung/story-004-stapel-schliessen-oberkante.md`, `production/epics/entscheidung/story-008-brennpunktliste-und-sonderlagen.md`; anderes Epic: `production/epics/karte/story-011-auto-versatz-sheet-und-halbblatt.md`
- Unlocks: None

---

## Completion Notes

**Stand**: 2026-12-23. In Review.
- AC-32: Rotterdam liegt in `EO_REF` schon ohne Versatz über der Oberkante. Ein zweiter Fall mit Buenos Aires erzwingt den
  Auto-Versatz und prüft dieselbe Bedingung.
- Beobachtung zu OQ-12 / BP-OQ-3 auf 320 × 568: Sheet-Oberkante 208 dp, Fokus-Rechteck von Rotterdam 105 bis 139 dp, kein Versatz
  nötig; der Fokus bleibt sichtbar. Für südliche Häfen ist das auf diesem Maß nicht geprüft.
