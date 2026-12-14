# Story 045: Ladecodes L11 `woanders_geoeffnet` und L12 `lesen_gescheitert`

> **Epic**: Spielstand
> **Status**: Ready
> **Layer**: Foundation
> **Type**: Logic
> **Estimate**: S
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-14

## Context

**GDD**: `design/gdd/spielstand.md` (Regel 11), `design/gdd/einstieg.md` (Regel 2)
**Requirement**: `TR-spielstand-008`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0002: Spielstand und Speicher-Port; ADR-0001: Simulationskern
**ADR Decision Summary**: Jeder Ausgang des Ladens hat einen festen Code, den der Kern über `Laden` auswertet.
**ADR Version**: 2026-12-14

**Engine**: Godot 4.7.2 | **Risk**: LOW

**Herkunft**: Koordinator 2026-12-14 nach Empfehlung, aus dem Review von spielstand/030. Heute tragen beide Fälle den Code `&""`; `Laden.bereit()`, `ohne_platz()` und `gescheitert()` sind dann alle false, und der Kern bleibt in Laden hängen.

**Offener GDD-Punkt**: Einstieg Regel 2 und Spielstand Regel 11 nennen für beide Fälle keinen Code. Der game-designer zieht die Codes L11 und L12 im GDD nach; bis dahin gilt diese Story.

---

## Acceptance Criteria

- [ ] **AC-1** GIVEN der Platz ist woanders geöffnet, WHEN geladen wird, THEN trägt das Ergebnis den Code L11 `woanders_geoeffnet`, `Laden.gescheitert()` ist true, der Spielstand ist gesperrt und eine Gründung liefert −1.
- [ ] **AC-2** GIVEN das Lesen des Speichers scheitert, WHEN geladen wird, THEN trägt das Ergebnis den Code L12 `lesen_gescheitert`, `Laden.gescheitert()` ist true, der Zustand ist „Laden gescheitert“ und eine Gründung ist erlaubt.
- [ ] **AC-3** GIVEN alle Ladeausgänge L1 bis L12, WHEN sie ausgewertet werden, THEN trägt keiner den Code `&""`, und genau eines der Prädikate `bereit`, `ohne_platz`, `gescheitert` ist true.

---

## Files

- `src/kern/laden.gd`
- `src/kern/gruendung_ablauf.gd`
- `src/spielstand/spielstand.gd`
- `tests/unit/spielstand/spielstand_ladecodes_test.gd`

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/spielstand/spielstand_ladecodes_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/spielstand/story-030-kern-laden-uebernahme.md`
- Unlocks: Live-Freigabe
