# Story 016: KI-Käufe im Ereignisstrom für das Logbuch

> **Epic**: KI-Reederei
> **Status**: Complete
> **Layer**: Feature
> **Type**: Integration
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-20
> **Last Updated**: 2026-12-21

## Context

**GDD**: `design/gdd/ki-reederei.md` (Dependencies „Zeitraffer, Rückkehr, Logbuch“ Z.364; Grundlage für AC-48 Z.542, das dem noch nicht angelegten Presentation-Epic Zeitraffer, Rückkehr, Logbuch zugeordnet ist)
**Requirement**: `TR-ki-011`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Im Ereignisstrom stehen alle Ereignisse des Hauptverlaufs und von den Kommandos nur die KI-Kommandos `linie_kaufen` und `region_erschliessen`. Daraus entstehen später die Logbuch-Zeilen „Südkreuz erschließt Afrika.“ und „Südkreuz eröffnet Santos – Dakar.“; die Zeilen selbst baut das Presentation-Epic. Diese Story prüft nur die Einträge im Strom.

**ADR Governing Implementation**: ADR-0007: Darstellung: Lesesichten, Ereignisstrom, Render-on-Demand (§3, Belegung der 6 Werte)
**ADR Decision Summary**: Ein Strom-Eintrag hat 6 Werte: [0] Spielsekunde, [1] Art (65 536 + Kommandoart-Nummer bei Kommandos), [2] `quelle`, [3] `besitzer`, [4]/[5] artabhängig; `linie_kaufen` (KI): `quelle` der neuen Linie, Besitzer, Hub, Ziel; `region_erschliessen` (KI): 0, Besitzer, Region, 0.
**ADR Version**: ADR-0007 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Strom als `PackedInt64Array`-Einträge; Packed-Array-Element schreiben ruft keinen Setter (4.7).

**Control Manifest Rules (Presentation/Core)**:
- Required: Belegung der 6 Werte nach ADR-0007 §3; im Strom von den Kommandos nur die KI-Kommandos `linie_kaufen` und `region_erschliessen` (Presentation Z.512).
- Forbidden: Forks schreiben nie in den Strom des Hauptverlaufs.

---

## Acceptance Criteria

*Aus ADR-0007 §3 (Belegung der 6 Werte) und `TR-ki-011`, ohne eigene GDD-AC-Nummer; Lauf wie GDD AC-22 im Fall 7 200 000 (`region_erschliessen(4)` bei +3600, `kredit_aufnehmen` bei +7200, `linie_kaufen([5, 7], 0)` bei +10 800). GDD AC-48 (Logbuch-Zeilen und Screenshot) prüft das Presentation-Epic Zeitraffer, Rückkehr, Logbuch auf diesem Strom.*

- [x] **E-1** (ADR-0007 §3, `region_erschliessen` der KI) GIVEN den Lauf oben, WHEN der Ereignisstrom des Hauptverlaufs nach +3600 gelesen wird, THEN enthält er für Besitzer 2 genau einen Kommando-Eintrag [+3600, 65 536 + Kommandoart-Nummer von `region_erschliessen`, 0, 2, 4, 0].
- [x] **E-2** (ADR-0007 §3, `linie_kaufen` der KI) GIVEN denselben Lauf, WHEN der Strom nach +10 800 gelesen wird, THEN enthält er genau einen weiteren Kommando-Eintrag [+10 800, 65 536 + Kommandoart-Nummer von `linie_kaufen`, 20 971 522, 2, 5, 7]; die `quelle` ist 20 971 522, weil `region_erschliessen` keine `quelle` vergibt (GDD AC-40).
- [x] **E-3** (ADR-0007 §3, „von den Kommandos nur die KI-Kommandos `linie_kaufen` und `region_erschliessen`“) GIVEN denselben Lauf, WHEN der Strom bis +10 800 gelesen wird, THEN gibt es keinen Eintrag für `kredit_aufnehmen`; es gibt also genau zwei KI-Kommando-Einträge.

---

## Implementation Notes

- Der Kern schreibt die beiden KI-Kommandos schon in den Strom (ADR-0007 §3, Folge-Änderung Kern Regel 24). Erwartet ist ein reiner Nachweis mit echter KI; fehlt der Eintrag, ist das ein Befund für simulationskern.
- Die `quelle` im Linienkauf ist 20 971 522, weil `region_erschliessen` keine `quelle` vergibt (AC-40).

---

## Out of Scope

- GDD AC-48: Logbuch-Zeilen „Südkreuz erschließt Afrika.“ und „Südkreuz eröffnet Santos – Dakar.“ und der Screenshot (Presentation-Epic Zeitraffer, Rückkehr, Logbuch, noch nicht angelegt).

---

## Files

- `tests/integration/ki/ki_ereignisstrom_test.gd` (neu)
- `src/kern/ereignisstrom.gd` (geändert, Freigabe des Koordinators: Wert 2 aus `neue_quellen`)
- `tests/unit/simulationskern/simulationskern_ereignisstrom_quelle_test.gd` (neu)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/ki/ki_ereignisstrom_test.gd` — must exist and pass

**Status**: [x] Created: `tests/integration/ki/ki_ereignisstrom_test.gd` (4 Fälle, grün), `tests/unit/simulationskern/simulationskern_ereignisstrom_quelle_test.gd` (4 Fälle, grün)

---

## Dependencies

- Depends on: `production/epics/ki/story-009-s8-kreditluecke.md`, `production/epics/simulationskern/story-024-ereignisstrom-puffer-und-ueberspringen.md`
- Unlocks: Presentation-Epic Zeitraffer, Rückkehr, Logbuch (GDD AC-48; noch nicht angelegt)

---

## Completion Notes

- Der Test baut `KI-Lauf` (AC-22, Fall 7 200 000) mit echter KI und echtem Kern, meldet einen Abnehmer an und fährt in 10-s-Schritten,
  wobei er den Strom nach jedem Schritt entnimmt. Der Puffer ist klein (Bemessung, hier 41 Plätze); ohne Entnahme hielte
  Gegendruck das Rechnen an und die Fahrt hinge.
- Die Kommandoart-Nummern (11, 12, 13) setzt der Test über `ereignis_tabellen_setzen` (VORLÄUFIG im Kern, bis Regeldaten sie liefern).
- Gegenläufe: kredit_aufnehmen hat eine Nummer und steht im Log, aber nicht im Strom (Filter, nicht fehlende Nummer); ohne Abnehmer
  kein Eintrag bei gleichen Kommandos; bei Kasse 7 199 999 nur der Regions-Eintrag.
- Befund und Korrektur im Kern: `Ereignisstrom.kommando_aufnehmen` las die `quelle` nur aus `nutzdaten[&"quelle"]`; die neue Linie liegt
  unter `KommandoDienst.NUTZ_NEUE_QUELLEN`. Im Strom stand 0 statt 20 971 522 (im Test beobachtet). Korrigiert in `src/kern/ereignisstrom.gd`
  (Koordinator hat die Datei freigegeben); Unit-Test mit Gegenläufen (nur `quelle`, leere Liste, Vorrang).
- Logbuch-Zeilen (GDD AC-48) bleiben beim Presentation-Epic.
- Abschluss (Koordinator, 2026-12-21): E-1 bis E-3 im echten Kern belegt. Befund im Kern behoben: Ereignisstrom.kommando_aufnehmen las Wert 2 nur aus nutzdaten.quelle, bei linie_kaufen steht die neue Linie aber unter neue_quellen; jetzt zuerst neue_quellen[0] (Unit-Test mit Gegenlauf). Review entfallen (Kernänderung 8 Zeilen, vom Koordinator gelesen). Die Bahn wurde vor ihrem Schlussbericht gestoppt; eigene Läufe grün: 14 Ordner sowie KI-Ereignisstrom-Test und Kern-Unit-Test einzeln.
