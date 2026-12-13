# Story 006: Prüfkette von `linie_anlegen`

> **Epic**: Liniennetz und Takt
> **Status**: Complete
> **Layer**: Core
> **Type**: Logic
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-13

## Context

**GDD**: `design/gdd/liniennetz-und-takt.md` (Core Rules 2 bis 5, Kommandos; AC-5, AC-37 Zeilen `linie_anlegen`)
**Requirement**: `TR-liniennetz-004`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

`linie_anlegen` ist kein eigenes Kommando, sondern Teilprüfung von `linie_kaufen` (Epic `investitionen`). Diese Story baut die wirkungsfreie Prüfung mit den sechs Ablehnungsgründen in der Reihenfolge der GDD-Tabelle: `haefen_zahl`, `hafen_unbekannt`, `hafen_doppelt`, `linie_doppelt`, `linien_max`, `takt_ungueltig`.

**ADR Governing Implementation**: ADR-0005: Fachsystem-Modulvertrag (§4, Prüfreihenfolge und Wirkungsfreiheit)
**ADR Decision Summary**: Die Ablehnungsgründe eines Systems sind eine geordnete Liste von `StringName`-Konstanten, die Prüffunktion ist eine Kette in genau dieser Reihenfolge, und jede Kette hat einen Test mit je einem Fall pro Grund und einem Fall mit zwei Verstößen.
**ADR Version**: 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Konstanten als `StringName`-Literale (`&"haefen_zahl"`); die Kette ist eine Folge kurzer Prüfmethoden, damit keine Methode über 40 Zeilen oder Zyklomatik 10 kommt.

**Control Manifest Rules (this layer)**:
- Required: Prüfreihenfolge Kern-Zustand, dann System in GDD-Reihenfolge, dann `quelle_erschoepft`
- Forbidden: `kommando_pruefen` ändert nie Zustand, Zähler, Zufallsindex oder Fehlerzähler und plant keine Ereignisse
- Guardrail: Die Prüfung liest nur Zustand und Weltdaten (`hat_kennung`)

---

## Acceptance Criteria

*Aus `design/gdd/liniennetz-und-takt.md`, auf diese Story zugeschnitten:*

- [x] **AC-37 (Zeilen `linie_anlegen`)** GIVEN je genau ein Fehler und sonst gültige Eingaben, WHEN die Prüfung läuft, THEN lautet der Grund: Häfen [1] oder [1, 2, 3, 4, 5] ergibt `haefen_zahl`; [1, 99] `hafen_unbekannt`; [1, 2, 1] `hafen_doppelt`; eigene aktive Linie [1, 2] und Häfen [1, 2] oder [2, 1] `linie_doppelt`; 12 aktive Linien und neue gültige Folge `linien_max`; Stufe 4 oder −1 `takt_ungueltig`. Zustand, Zähler, Prüfsumme und E bleiben unverändert.
- [x] Bei mehreren Fehlern gilt der Grund, der in der Tabelle zuerst steht (ein Fall mit zwei Verstößen je benachbartem Paar).
- [x] **AC-5** GIVEN Besitzer 1 mit aktiver Linie [1, 2], WHEN er [1, 2, 3] prüft und Besitzer 2 ebenfalls [1, 2], THEN bestehen beide. GIVEN 12 aktive Linien, von denen eine aufgelöst ist, WHEN eine weitere geprüft wird, THEN besteht sie.
- [x] Linienzahl und Doppelprüfung zählen nur aktive Linien desselben Besitzers; aufgelöste Linien zählen nicht (Grundlage von AC-36).

---

## Implementation Notes

*Aus ADR-0005 §4 und Core Rule 4:*

- `LinieAnlegenPruefung.pruefen(zustand, weltdaten, kommando) -> StringName` liefert den ersten Verstoß oder einen leeren Namen.
- Hafenpaar „auch umgekehrt“: Vergleich mit der Folge und ihrer Umkehrung gegen alle aktiven Linien des Besitzers.
- `hafen_unbekannt` über `hat_kennung` der Weltdaten (Eingabe per Konstruktor). „Erschlossen“ prüft Investitionen vor dem Kommando (`hafen_nicht_erschlossen`, AC-40, nicht hier).
- Stufen-Gültigkeit über `Taktstufen` (Story 002). Höchstzahlen aus den Regeldaten (Story 001), keine Literale.
- Die Prüfung ist ein Fachaufruf von Investitionen an `LiniennetzApi` (ADR-0005 §8), ohne Wirkung.

---

## Out of Scope

- Story 007: die Wirkung (neue Linie, `quelle`, Meldung)
- Story 010: wirkungsfreier Aufruf über `kommando_pruefen` des Kerns
- Epic `investitionen`: `hafen_nicht_erschlossen`, Kosten und `linie_kaufen`

---

## Files

- `src/systeme/liniennetz/pruefung/linie_anlegen_pruefung.gd`
- `tests/unit/liniennetz/liniennetz_linie_anlegen_pruefung_test.gd`
- `src/systeme/liniennetz/liniennetz.gd` (nur additiv: Prüfobjekt, `Aufrufe.linie_anlegen_pruefen`)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/liniennetz/liniennetz_linie_anlegen_pruefung_test.gd` — must exist and pass

**Status**: [x] Created, 11 Tests grün (Suite 1388/1388, Exit 0)

---

## Dependencies

- Depends on: `production/epics/liniennetz/story-001-regeldaten-klasse-a-pruefen.md`, `production/epics/liniennetz/story-002-taktstufen-und-planungsformeln.md`, `production/epics/liniennetz/story-005-modulhuelle-api-und-anmeldung.md`
- Unlocks: `production/epics/liniennetz/story-007-linie-anlegen-wirkung.md`, `production/epics/liniennetz/story-010-pruefketten-wirkungsfrei-am-kern.md`

---

## Completion Notes

- `LinieAnlegenPruefung.pruefen(zustand, besitzer, haefen, stufe) -> StringName` statt `(zustand, weltdaten, kommando)`: `linie_anlegen` ist kein Kommando, Weltdaten und Regeldaten kommen per Konstruktor. Kein `fehler_melden`, keine Zustandsänderung.
- `LiniennetzApi.linie_anlegen_pruefen` ruft die Kette (PruefErgebnis mit Grund). `kommando_pruefen` blieb unverändert und wirkungsfrei.
- Review: Selbstprüfung, keine BLOCKING-Befunde.

**Unabhängiges Review 2026-12-13 (lead-programmer): APPROVED WITH SUGGESTIONS, COMPLETE WITH NOTES.**
- Kette wirkungsfrei (ADR-0005 §4): kein Schreiben, kein `fehler_melden`, nur `hat_kennung` aus den Weltdaten.
- Advisory: AC-37 letzter Satz („Zähler, Prüfsumme und E bleiben unverändert“) ist hier nur für den Zustand belegt (`test_pruefung_aendert_zustand_nicht`); Prüfsumme, Zähler und E belegt Story 010 am Kern.
- Advisory: `_welt(_ohne)` und `_pruefung(ohne_hafen)` im Test haben einen ungenutzten Parameter (`liniennetz_linie_anlegen_pruefung_test.gd` Z. 10 und 17).
