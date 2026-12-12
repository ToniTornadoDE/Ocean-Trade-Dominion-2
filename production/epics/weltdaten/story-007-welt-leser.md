# Story 007: WeltLeser, Regeldaten-Objekt und `hat_kennung`

> **Epic**: Weltdaten
> **Status**: Ready
> **Layer**: Foundation
> **Type**: Logic
> **Estimate**: S
> **Manifest Version**: 2026-12-12
> **Last Updated**: —

## Context

**GDD**: `design/gdd/weltdaten.md`
**Requirement**: `TR-weltdaten-002`, `TR-weltdaten-003`, `TR-weltdaten-004`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0004: Regeldaten, Weltdaten und Datenformat (mit ADR-0005 für den Modulvertrag der Leser)
**ADR Decision Summary**: Der Lader liefert ein unveränderliches `Regeldaten`-Objekt (RefCounted) mit einem Leser je Abschnitt. Leser geben nur Ganzzahlen, `StringName` oder Kopien zurück, haben keinen Setter und durchlaufen aufsteigend nach Kennung beziehungsweise (`hafen_a`, `hafen_b`). `hat_kennung(art, id)` beantwortet, ob ein Eintrag existiert.
**ADR Version**: 2026-11-23

**Engine**: Godot 4.7.2 | **Risk**: MEDIUM
**Engine Notes**: `@abstract` (4.5) für die Leser-Schnittstelle `RegelLeser`; typisierte Rückgaben bei Überschreibungen mit explizitem `return` (4.7). Beides mit `docs/engine-reference/godot/` abgleichen, bevor es benutzt wird.

**Control Manifest Rules (this layer)**:
- Required: Listen als `PackedInt64Array` oder neue Arrays; Durchläufe aufsteigend nach Kennung; `hat_kennung` für `&"region"`, `&"hafen"`, `&"klasse"`.
- Forbidden: Setter oder Referenz auf interne Container; `Dictionary`-Iteration über Regeldaten im Kern; Wiederverwendung einer Kennung.
- Guardrail: Alle Zahlen als Ganzzahl, keine Float-Rückgabe.

---

## Acceptance Criteria

*Aus GDD `design/gdd/weltdaten.md` (Regeln 2, 4, 5, AC-13, AC-19):*

- [ ] Aus `M` in verwürfelter Reihenfolge liefert der Leser die Kennungen aufsteigend und die Distanzpaare als (1,2), (1,3), (1,4), (2,3), (2,4), (3,4).
- [ ] Ändert der Test eine Rückgabe des Lesers (Array oder Packed-Array) und liest denselben Wert neu, liefert der Leser den ursprünglichen Wert; der Leser hat keine schreibende Methode.
- [ ] `hat_kennung(&"hafen", 4)` ist wahr, `hat_kennung(&"hafen", 5)`, `hat_kennung(&"hafen", 0)` und eine unbekannte Art sind falsch; `distanz(hafen_a, hafen_b)` und `feld(art, id, feld)` liefern Ganzzahlen.

---

## Implementation Notes

*Aus ADR-0004 Abschnitt 4 und Key Interfaces:*

`Regeldaten` (`version()`, `abschnitt(schluessel)`, Feld `welt`), `WeltLeser extends RegelLeser` mit `hat_kennung`, `haefen()`, `distanz`, `feld`. Der Leser wird aus bereits geprüften, sortierten Daten gebaut (Konstruktor nimmt das Ergebnis des Laders); in dieser Story baut ihn der Test direkt aus `M`. Sortierung geschieht beim Bau, nicht beim Lesen. Der Architektur-Scan zu „Fachsysteme schreiben nie hinein“ gehört zur Test-Infrastruktur (ADR-0008, Architektur-Scans) und steht nicht in dieser Story.

---

## Out of Scope

- Story 008 bis 010: Lader und Prüfungen.
- Story 025: Verwendung von `hat_kennung` in Migrationen der Fachsysteme.

---

## Files

- `src/welt/regeldaten.gd`
- `src/welt/regel_leser.gd`
- `src/welt/welt_leser.gd`
- `tests/unit/weltdaten/weltdaten_leser_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/weltdaten/weltdaten_leser_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/weltdaten/story-002-fixture-welt-mini.md`, `production/epics/weltdaten/story-006-regeldaten-schema.md`
- Unlocks: `production/epics/weltdaten/story-008-lader-pflichtfelder-und-abdruck.md`, `production/epics/weltdaten/story-025-integration-entfernte-kennung.md`
