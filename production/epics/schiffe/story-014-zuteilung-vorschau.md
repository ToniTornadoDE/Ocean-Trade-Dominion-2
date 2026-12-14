# Story 014: Lesesicht `zuteilung_vorschau`

> **Epic**: Schiffe und Reisen
> **Status**: Complete
> **Layer**: Core
> **Type**: Logic
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-14

## Context

**GDD**: `design/gdd/schiffe-und-reisen.md` (Vertrag mit dem Simulationskern: Lesesicht; AC-47, AC-48)
**Requirement**: `TR-schiffe-010`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

`zuteilung_vorschau(linie, soll)` liefert die Zahl der betroffenen Schiffe und die früheste Ankunft nach den Regeln 4 bis 6, ohne den Zustand zu ändern. Die Oberfläche zeigt sie vor dem Bestätigen. Die Sicht nutzt die Auswahl aus den Stories 012 und 013 und `reise_s` aus Story 002.

**ADR Governing Implementation**: ADR-0005: Fachsystem-Modulvertrag (§3 berechnete Lesesichten, §7 Lesewege)
**ADR Decision Summary**: `zuteilung_vorschau` ist eine reine Funktion des Snapshots: gleiche Eingabe, gleiche Antwort, keine Wirkung auf Zähler, Zufallsindex oder Fehlerzähler. Lesesichten enthalten nur Werte oder tiefe Kopien.
**ADR Version**: 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Keine post-cutoff APIs. Die Sicht trägt `snapshot_id` und `gueltig_ab_s` und darf je Snapshot-ID zwischengespeichert werden, nie aus dem `LesesichtRegister`.

**Control Manifest Rules (this layer)**:
- Required: Berechnete Lesesicht ohne Wirkung; Schreibversuch in die Rückgabe ändert die Prüfsumme nicht
- Forbidden: Lesesicht mit Referenzen auf Zustandsobjekte; flaches `duplicate()` auf verschachtelten Werten
- Guardrail: Keine Methode länger als 40 Zeilen

---

## Acceptance Criteria

*Aus `design/gdd/schiffe-und-reisen.md`:*

- [x] **AC-47** GIVEN L ohne Schiffe, K an Hafen 6 und K an Hafen 4, WHEN in T `zuteilung_vorschau(L, 2)` tausendmal gelesen wird, THEN liefert sie jedes Mal 2 Schiffe und früheste Ankunft T + 9000; P, Log, E und alle Zähler bleiben unverändert, und die Protokolle der Doubles bleiben leer. Das anschließende Kommando ergibt 2 Überführungen mit kleinstem `t_ankunft` T + 9000.
- [x] **AC-48** GIVEN L mit 3 zugeteilten Schiffen, WHEN `zuteilung_vorschau(L, 1)` gelesen wird, THEN liefert sie 2 betroffene Schiffe, P bleibt unverändert, und die früheste Ankunft ist `KEINE`.

---

## Implementation Notes

- Die früheste Ankunft ist das Minimum von `t + reise_s` über die Überführungen, die das Kommando auslösen würde; ein Schiff, das schon am Wendehafen liegt, hat keine Reise und zählt nicht für die Ankunft. Beim Senken gibt es keine Ankunft: der Wert ist `KEINE`, benannt als Konstante.
- Der Vergleich des zweiten Teils von AC-47 gehört in einen Integrationstest der Story 015; hier prüft der Unit-Test die Werte der Sicht.
- Das Lesen erzeugt keine Ereignisse und ruft keine Fachaufrufe.

---

## Out of Scope

- Story 015: das Kommando selbst
- Story 030: die übrigen Lesesichten (je Schiff, Linie, Besitzer)
- Epic für Entscheidungs-Oberfläche: Darstellung der Vorschau

---

## Files

- `src/systeme/schiffe/zuteilung_vorschau.gd`
- `tests/unit/schiffe/schiffe_zuteilung_vorschau_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/schiffe/schiffe_zuteilung_vorschau_test.gd` — must exist and pass

**Status**: [x] Created, 7 Tests grün

---

## Dependencies

- Depends on: `story-002-zeitformeln-reise-liegezeit-halt.md`, `story-012-auswahl-beim-erhoehen.md`, `story-013-auswahl-beim-senken.md`
- Unlocks: `story-030-lesesicht.md`

---

## Completion Notes
**Completed**: 2026-12-14
**Criteria**: 2/2 passing (AC-47 erster Teil; der zweite Teil, Vergleich mit dem Kommando, gehört laut Implementation Notes in den Integrationstest der Story 015)
**Deviations**: Keine. Advisory: Ziel- und Reiseregel steht in `ZuteilungVorschau._reise_s` und in `SchiffeZuteilung._zuteilen` doppelt; ein Gleichlauf-Test fehlt.
**Test Evidence**: `tests/unit/schiffe/schiffe_zuteilung_vorschau_test.gd` (7 Tests: AC-47, AC-48, gleiche Zahl, Wendehafen, ausscheidend, unbekannte Linie, ohne Distanz). Gesamtsuite 2709 Fälle, 0 Fehler, Exit 0.
**Reviewed by**: self, no independent review (Phasen von /code-review selbst gelesen und ausgeführt, kein Helper-Agent)

## Calls beyond the design
- `ZuteilungVorschau.lesen(abschnitt, welt, regeldaten, sicht, linie, soll, zeit)` mit Rückgabe `betroffene` und `fruehste_ankunft`; `KEINE = -1` · `src/systeme/schiffe/zuteilung_vorschau.gd` · kept 2026-12-14
- Ausscheidende Schiffe und Schiffe am Wendehafen zählen als betroffen, nicht für die Ankunft. Ein Schiff ohne Distanz oder Geschwindigkeit ist nicht betroffen (Kommando würde es nicht zuteilen). · kept 2026-12-14
- Besitzer kommt aus der Linie der Lesesicht, nicht als Parameter. Reisezeit rechnet mit einem Wegwerf-Fehlerzähler, E bleibt unberührt. · kept 2026-12-14
- `snapshot_id` und `gueltig_ab_s` trägt die Klasse noch nicht; das Einhängen in `SchiffeSystem` und das Lesesicht-Objekt gehören zu Story 030. · kept 2026-12-14
