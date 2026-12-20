# Story 032: Lesesicht: Welt-Ladung je Hafen und Ziel

> **Epic**: Fracht und Nachfrage
> **Status**: Complete
> **Layer**: Core
> **Type**: Logic
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-20

## Context

**GDD**: `design/gdd/fracht-und-nachfrage.md` (Regel 14 „je Hafen wartende TEU gesamt, aufgeteilt in Welt-Ladung und Ladung je Besitzer, und je Ziel“; Dependencies: KI-Reederei liest die Lesesicht); `design/gdd/ki-reederei.md` (Formel `welt_wartend(a, b)` Z.201, `offen(z)` Z.50 und Z.203, Interactions Z.91, Dependencies Z.344)
**Requirement**: `TR-fracht-009`; Voraussetzung für `TR-ki-008`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Die KI-Reederei rechnet `offen(z)` aus der Welt-Ladung (Besitzer 0), die an Hafen a mit Ziel b wartet. `FrachtLesesicht` bietet heute `wartend_je_ziel(hafen)` nur über alle Besitzer und `wartend_welt(hafen)` nur ohne Ziel. Diese Story ergänzt die Aufteilung nach Ziel für die Welt-Ladung. Befund aus dem Schnitt der KI-Stories am 2026-12-20; ki/005 und ki/008 sind bis dahin Blocked.

**ADR Governing Implementation**: ADR-0005: Fachsystem-Modulvertrag (§3 Lesesichten, §7 Lesewege: KI liest „Fracht (Welt-Ladung)“)
**ADR Decision Summary**: Eine Lesesicht ist eine Unterklasse von `Lesesicht` mit schreibgeschützter Schnittstelle, trägt `snapshot_id` und `gueltig_ab_s` und enthält nur Werte oder tiefe Kopien; berechnete Lesesichten sind reine Funktionen des Snapshots.
**ADR Version**: 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Typisierte Dictionaries (`Dictionary[int, int]`) als Kopie zurückgeben; Rückgabe darf den Zustand nicht teilen.

**Control Manifest Rules (this layer)**:
- Required: tiefe Kopien; Lesesichten aus dem `LesesichtRegister` nie zwischenspeichern
- Forbidden: Referenzen auf Zustandsobjekte in der Lesesicht; float
- Guardrail: keine Wirkung auf Zähler oder Prüfsumme

---

## Acceptance Criteria

- [x] **AC-1 (Welt je Ziel)** GIVEN Netz `WP`, an Hafen 2 Welt-Ladung nach 3 (40 TEU), nach 1 (20 TEU), nach 5 (30 TEU) und eine Ladung von Besitzer 2 nach 3 (50 TEU), WHEN die Lesesicht gelesen wird, THEN liefert die neue Abfrage für Hafen 2 Welt-Ladung {3: 40, 1: 20, 5: 30}; die Abfrage für ein einzelnes Paar liefert für (2, 3) 40 (nicht 90) und für ein Paar ohne Welt-Ladung 0. Die Summe über alle Ziele ist gleich `wartend_welt(2)`.
- [x] **AC-2 (Umladung)** GIVEN Welt-Ladung, die an Hafen 2 zum Umladen wartet und ein Endziel 5 hat, WHEN gelesen wird, THEN zählt sie unter ihrem Endziel 5, so wie `wartend_je_ziel` sie zählt (die KI-Formel nennt „+ Umladung“ im Wertebereich von `welt_wartend`).
- [x] **AC-3 (Lesesicht-Vertrag)** Ein Schreibversuch in die Rückgabe ändert Prüfsumme P und Zähler nicht; zwei Lesungen am selben Snapshot liefern gleiche Werte; die Abfrage hat einen Doc-Kommentar.

---

## Implementation Notes

- In `FrachtLesesicht.aufbauen` beim Zählen der wartenden Ladung zusätzlich eine Tabelle Welt-Ladung je Hafen und Ziel füllen (wie `_je_ziel`, nur für Besitzer 0), dazu `wartend_welt_je_ziel(hafen) -> Dictionary[int, int]` (Kopie) und `wartend_welt_nach(hafen, ziel) -> int`. Namen dürfen abweichen, wenn das GDD oder die bestehende Lesesicht andere nahelegt; dann in der Story vermerken.
- Bestehende Abfragen bleiben unverändert.

## Out of Scope

- Die Verwendung in der KI (ki/005, ki/008); Änderungen an `design/` und ADRs.

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

## Test Evidence

- Logic: `tests/unit/fracht/fracht_lesesicht_welt_je_ziel_test.gd` (muss grün sein; Gate BLOCKING)

## Dependencies

- `production/epics/fracht/story-022-lesesicht-mengen-und-ablieferungen.md` (Complete)
- `production/epics/fracht/story-031-linie-enums-ueber-api-und-tiefe-kopie.md` (Complete)
- Blockiert: `production/epics/ki/story-005-lesezugriffe-und-lagebild.md`, `production/epics/ki/story-008-s6-linienwahl-hub-und-kaufschwelle.md`

## Files

- `src/systeme/fracht/fracht_lesesicht.gd` (ändern)
- `tests/unit/fracht/fracht_lesesicht_welt_je_ziel_test.gd` (neu)
- Abschluss (Koordinator, 2026-12-20): Selbst umgesetzt ohne Bahn (Limit). Test zuerst rot gesehen (Methoden fehlten), dann grün. Neue Abfragen wartend_welt_je_ziel(hafen) und wartend_welt_nach(hafen, ziel). Eigene Läufe grün: unit und integration fracht, unit simulationskern (Architektur-Scan).
