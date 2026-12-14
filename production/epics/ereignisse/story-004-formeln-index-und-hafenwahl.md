# Story 004: Formeln `ereignis_index` und `hafen_wahl`

> **Epic**: Ereignisse (klein)
> **Status**: Complete
> **Layer**: Feature
> **Type**: Logic
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-14

## Context

**GDD**: `design/gdd/ereignisse.md` (Core Rules 3 und 4; Formulas `ereignis_index`, `hafen_wahl`; Edge Case „aufkommen 0 ist wählbar“)
**Requirement**: `TR-ereignisse-003`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Jede Planung k zieht fünf Werte mit den Indizes `8·k + i`, i = 0 bis 4. Die Hafenwahl bildet w_h auf die freie Liste F ab, geordnet nach Hafenkennung. Beide Formeln sind reine Funktionen ohne Zustand.

**ADR Governing Implementation**: ADR-0005: Fachsystem-Modulvertrag (§6, `quelle`); ADR-0001 (Ganzzahl-Pflicht, `zufall_wert`)
**ADR Decision Summary**: Zufall ist eine zustandslose Funktion von (`quelle`, Art, Index); der Index steigt je Quelle und Art streng. Alle Rechnung ganzzahlig.
**ADR Version**: 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: `int` ist 64 Bit; 8·(2^29 − 1) + 4 = 4 294 967 292 passt; w_h · n_f bleibt unter 2^63.

**Control Manifest Rules (this layer)**:
- Required: Hafenlisten nach Hafenkennung geordnet
- Forbidden: Fließkomma, `randi`, `randf`; Lesen von Netz, Fracht oder Kasse eines Spielers bei der Sperre
- Guardrail: konstante Kosten je Ziehung

---

## Acceptance Criteria

*Aus `design/gdd/ereignisse.md`, auf diese Story zugeschnitten:*

- [x] **AC-1** GIVEN `EV-R0` und `ZW-Stub`, WHEN die Planung k läuft, THEN ruft sie `zufall_wert` genau fünfmal auf, mit den Indizes 8k bis 8k + 4 in dieser Reihenfolge und nie mit 8k + 5 bis 8k + 7. (k 0, i 0) ergibt 0, (0, 4) ergibt 4, (1, 0) ergibt 8, (5, 3) ergibt 43, (536 870 911, 4) ergibt 4 294 967 292. Über die Planungen 0 bis 99 steigt der Index streng.
- [x] **AC-2** GIVEN `FN-Welt12`, WHEN die Hafenwahl mit w_h und der freien Liste F rechnet, THEN gilt die Tabelle in AC-2 der GDD: 2 555 591 991 mit F 4–12 ergibt Index 5, Hafen 9; 0 ergibt 4; 2^32 − 1 ergibt 12; 2 147 483 648 mit F 1–12 (Dakar `aufkommen` 0) ergibt Index 6, Hafen 7; ein einziger freier Hafen 4 ergibt für jedes w_h Hafen 4.

---

## Implementation Notes

- Index = `floor(w_h · n_f / 2^32)`; nur Ganzzahl-Multiplikation und Rechtsschieben.
- Die Fünferziehung von AC-1 prüft erst Story 007 im echten Ablauf; hier reicht die Indexfunktion mit dem Stub-Protokoll eines Planungsrumpfs.

---

## Out of Scope

- Story 005: Anlass, Faktor, Dauer, Abstand
- Story 010: Grenzfall k = 2^29 − 1 im Ablauf (AC-31)

---

## Files

- `src/systeme/ereignisse/formeln/ereignis_formeln.gd`
- `tests/unit/ereignisse/ereignisse_formel_index_hafen_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/ereignisse/ereignisse_formel_index_hafen_test.gd` — must exist and pass

**Status**: [x] `tests/unit/ereignisse/ereignisse_formel_index_hafen_test.gd`, 7 Tests, grün (erst rot: Klasse fehlte)

---

## Dependencies

- Depends on: `production/epics/ereignisse/story-003-testgeruest-fixtures-und-doubles.md`
- Unlocks: `production/epics/ereignisse/story-007-weltplan-und-planen.md`

---

## Completion Notes

**Abgeschlossen**: 2026-12-14 | **Kriterien**: 2/2

- `EreignisFormeln` (statisch): `index(k, i) = 8k + i`, `hafen_index(w_h, n_f)`, `hafen_wahl(w_h, frei, fehler)`; Konstanten `ZIEHUNGEN` 5, `KEIN_HAFEN` -1. Die Wahl nutzt `Zufall.zufall_bereich`, ordnet eine Kopie der Liste nach Hafenkennung und ruft bei leerer Liste nichts.
- AC-2: Die Story-Zeile „2^32 − 1 ergibt 12“ meint Hafen 12 (Index 8); maßgeblich ist die GDD-Tabelle (Index 8, Hafen 12 Perth). Der Test prüft diese.
- AC-1: Die Fünferziehung im echten Ablauf prüft Story 007; hier belegt der ZwStub die Indexfolge.
