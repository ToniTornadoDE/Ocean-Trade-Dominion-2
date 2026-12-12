# Story 022: Lesesicht: wartende Mengen und Ablieferungen

> **Epic**: Fracht und Nachfrage
> **Status**: Ready
> **Layer**: Core
> **Type**: Logic
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: wird von /dev-story gesetzt

## Context

**GDD**: `design/gdd/fracht-und-nachfrage.md` (Regel 14; AC-41, erster Teil)
**Requirement**: `TR-fracht-009`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Die Story baut den ersten Teil der Lesesicht `FrachtLesesicht`: wartende TEU je Hafen gesamt, aufgeteilt in Welt-Ladung und Ladung je Besitzer, je Ziel, sowie abgelieferte TEU gesamt je Besitzer und heute je Besitzer und Zielhafen. Die Lesesicht ist schreibgeschützt und trägt nur Werte oder tiefe Kopien.

**ADR Governing Implementation**: ADR-0005: Fachsystem-Modulvertrag (§3 Lesesichten, §7 Lesewege)
**ADR Decision Summary**: Eine Lesesicht ist eine Unterklasse von `Lesesicht` mit schreibgeschützter Schnittstelle, trägt `snapshot_id` und `gueltig_ab_s` und enthält nur Werte oder tiefe Kopien; ein Schreibversuch in eine Rückgabe ändert die Prüfsumme nicht.
**ADR Version**: 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Packed-Arrays als Rückgabe: Referenz oder Kopie ist am Build zu prüfen; der Vertrag verlangt in jedem Fall tiefe Kopien (`duplicate(true)`).

**Control Manifest Rules (this layer)**:
- Required: tiefe Kopien; Lesesichten aus dem `LesesichtRegister` nie zwischenspeichern
- Forbidden: Referenzen auf Zustandsobjekte in der Lesesicht
- Guardrail: Berechnete Lesesichten sind reine Funktionen des Snapshots ohne Wirkung auf Zähler

---

## Acceptance Criteria

*Aus `design/gdd/fracht-und-nachfrage.md`, AC-41 (Mengen und Ablieferungen):*

- [ ] **AC-41 (Mengen)** GIVEN Netz `WP`, an Hafen 2 Welt-Ladung nach 3 (40 TEU), nach 1 (20 TEU), nach 5 (30 TEU), eine Ladung von Besitzer 2 nach 3 (50 TEU), und Besitzer 1 hat insgesamt 120 TEU abgeliefert, WHEN die Lesesicht gelesen wird, THEN zeigt Hafen 2 gesamt 140 TEU, davon Welt 90 und Besitzer 2 50, je Ziel 3 → 90, 1 → 20, 5 → 30; abgelieferte TEU von Besitzer 1: 120.
- [ ] Ein Schreibversuch in eine Rückgabe der Lesesicht ändert die Prüfsumme P und die Zähler nicht, und zwei Lesungen am selben Snapshot liefern gleiche Werte.

---

## Implementation Notes

- Die Lesesicht wird in `kopieren`-sicherer Form aus dem Zustand abgeleitet; Registrierung im `LesesichtRegister`.
- Der Tageszähler „heute je Besitzer und Zielhafen“ kommt aus Story 011/020.

---

## Out of Scope

- Story 023: Wegplan-Teile (erste Linie, je Linie und Richtung, Weg ja/nein)
- Presentation-Epic: Karte und Panels, die diese Sicht lesen (Visual/UI-ACs 57 bis 67)

---

## Files

- `src/systeme/fracht/fracht_lesesicht.gd`
- `tests/unit/fracht/fracht_lesesicht_mengen_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/fracht/fracht_lesesicht_mengen_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/fracht/story-001-ladung-kennung-zustand.md`, `production/epics/fracht/story-020-ladung-abgeben-und-ablieferung.md`
- Unlocks: `production/epics/fracht/story-023-lesesicht-wegplan-und-linien.md`
