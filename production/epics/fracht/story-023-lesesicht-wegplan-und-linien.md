# Story 023: Lesesicht: Wegplan, Linien und Wegprüfung

> **Epic**: Fracht und Nachfrage
> **Status**: Ready
> **Layer**: Core
> **Type**: Logic
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: wird von /dev-story gesetzt

## Context

**GDD**: `design/gdd/fracht-und-nachfrage.md` (Regel 14; AC-41, zweiter Teil)
**Requirement**: `TR-fracht-009`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Die Story ergänzt die Lesesicht um die Teile, die vom Wegplan abhängen: je Besitzer, Hafen und Ziel die erste Linie oder „kein Weg“, je Linie und Richtung die wartenden TEU, deren Wegplan des Linienbesitzers diese Linie nennt (Welt-Ladung und eigene Ladung, keine fremde), und je Besitzer und Hafenpaar, ob ein Weg besteht.

**ADR Governing Implementation**: ADR-0005: Fachsystem-Modulvertrag (§3 Lesesichten, §7 Lesewege)
**ADR Decision Summary**: Lesesichten sind schreibgeschützt, tragen nur Werte oder tiefe Kopien und sind reine Funktionen des Snapshots; Leserechte folgen der Tabelle der Lesewege.
**ADR Version**: 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Wie Story 022; keine weiteren nach dem Wissensstand neuen APIs betroffen.

**Control Manifest Rules (this layer)**:
- Required: Wegplan über den Cache lesen (Neurechnung gemäß Story 015); tiefe Kopien
- Forbidden: Zustandsänderung beim Lesen außer der Neurechnung des Caches
- Guardrail: Lesen ändert Prüfsumme und Zähler nicht

---

## Acceptance Criteria

*Aus `design/gdd/fracht-und-nachfrage.md`, AC-41 (Wegplan-Teile):*

- [ ] **AC-41 (Wegplan-Teile)** GIVEN die Lage aus Story 022, WHEN die Lesesicht gelesen wird, THEN ist die erste Linie für Besitzer 1 je Ziel 3 → L, 1 → L, 5 → L und für Besitzer 2 je Ziel „kein Weg“; Linie L zeigt an Hafen 2 `hin` 70 und `rueck` 20 (Welt-Ladung nach dem Wegplan von Besitzer 1, die Ladung von Besitzer 2 zählt nicht); Weg Besitzer 1 von 2 nach 6: ja, Besitzer 2 von 2 nach 6: nein.
- [ ] **AC-39 (Lesesicht ohne Linien)** GIVEN `WP` ohne Linien, WHEN die Lesesicht gelesen wird, THEN meldet sie für jeden Besitzer „kein Weg“, und die wartenden Mengen bleiben sichtbar.

---

## Implementation Notes

- Die Sicht je Linie und Richtung rechnet nach dem Wegplan des Linienbesitzers, nicht des Ladungsbesitzers.
- Die Lesesicht dient Karte, Brennpunkte, KI (Welt-Ladung) und Nachweis; Leserechte aus ADR-0005 §7 sind Gegenstand eines Scan-Tests im Epic `simulationskern`.

---

## Out of Scope

- Presentation-Epic: Darstellung der Sicht (Karte, Hafen-Panel, Linien-Panel, TR-fracht-011)

---

## Files

- `src/systeme/fracht/fracht_lesesicht.gd`
- `tests/unit/fracht/fracht_lesesicht_wegplan_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/fracht/fracht_lesesicht_wegplan_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/fracht/story-015-wegplan-neurechnen-genau-einmal.md`, `production/epics/fracht/story-022-lesesicht-mengen-und-ablieferungen.md`
- Unlocks: Epic Presentation (Karte, Panels)
