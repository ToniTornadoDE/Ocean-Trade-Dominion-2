# Story 037: Startschiff legt beladen ab

> **Epic**: Schiffe und Reisen
> **Status**: Blocked — BLOCKED: Nachtrag zu ADR-0005 §8 steht aus; ADR-Vorschlag A (Vorlauf der Gründung und Startladung) ist vom Nutzer noch nicht freigegeben
> **Layer**: Core
> **Type**: Integration
> **Estimate**: S
> **Manifest Version**: 2026-12-21
> **Last Updated**: 2026-12-24 (angelegt; Entscheidung des Nutzers 2026-12-24, neuer Einstieg)

## Context

**GDD**: `design/gdd/schiffe-und-reisen.md` (Regeln 2 und 5; AC-15, AC-35 Zeile 3a)
**Requirement**: `TR-schiffe-002`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Die Startzuteilung nimmt einen Posten an, den das Schiff beim sofortigen Ablegen an Bord hat.

**ADR Governing Implementation**: ADR-0005: §8 Zugriffsmatrix (mit Nachtrag aus ADR-Vorschlag A)
**ADR Decision Summary**: Investitionen übergibt Schiffe im Startzustand die Zuteilung mit dem Posten der Startladung.
**ADR Version**: nach Annahme des Nachtrags eintragen

**Engine**: Godot 4.7.2 | **Risk**: LOW
**Engine Notes**: Keine Post-Cutoff-API; nur GDScript und `RefCounted`.

**Control Manifest Rules (this layer)**:
- Required: Fachaufrufe nur entlang der Matrix in ADR-0005 §8.
- Forbidden: Kein `kai_anfragen` und kein `ladung_holen` für das Startschiff bei der Gründung.
- Guardrail: Kein zusätzliches Ereignis bei der Gründung.

---

## Acceptance Criteria

*From GDD, scoped to this story:*

- [ ] **AC-15** Mit übergebenem Posten ist das Startschiff in Sekunde T Fährt mit `t_start` T und genau diesem Posten an Bord; ohne Übergabe ist `ladung_teu` 0. Es gibt je genau ein `abfahrt_reservieren` und `abfahrt_erfolgt`.
- [ ] **AC-35 (3a)** Der Übergang Unzugeteilt → Fährt gilt mit und ohne Posten; kein anderer Übergang ändert sich.
- [ ] Bei der Ankunft am zweiten Hafen ruft das Schiff `ladung_abgeben` für den Posten genau einmal, danach ist er nicht mehr an Bord.

---

## Implementation Notes

- Stellen: `startzuteilung_setzen` und `SchiffeZuteilung._startfahrt`. Der Posten muss vor `SchiffeAbfahrt.behandeln` an Bord sein.
- `investitionen_startschiff_ablegen_test.gd` prüft heute das leere Ablegen und bleibt mit `startladung_teu` 0 gültig.

---

## Out of Scope

- Kielwasser und Heckwelle (Epic Karte)

---

## Files

- `src/systeme/schiffe/schiffe_zuteilung.gd`
- `src/systeme/schiffe/api/`
- `tests/integration/schiffe/schiffe_startladung_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: automatisierter Test unter `tests/integration/schiffe/`, muss grün sein

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/fracht/story-033-startladung.md`; Freigabe von ADR-Vorschlag A
- Unlocks: `production/epics/investitionen/story-018-startladung-und-vorlauf.md`
