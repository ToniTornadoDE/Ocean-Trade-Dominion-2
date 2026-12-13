# Story 001: Regeldaten Wirtschaft laden und prüfen

> **Epic**: Wirtschaft und Abrechnung
> **Status**: Complete
> **Layer**: Core
> **Type**: Logic
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-13

## Context

**GDD**: `design/gdd/wirtschaft-und-abrechnung.md` (Formulas: „Wertebereiche beim Laden der Regeldaten“, Variablentabellen; Tuning Knobs; Testvoraussetzung `WA0`)
**Requirement**: `TR-wirtschaft-002`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Wirtschaft liest elf Werte: neun aus den Regeldaten der Klasse A (`skala_geld`, `erloes_grund`, `erloes_je_sm`, `startkapital`, `zins_bp`, `zinsdeckel_pm`, `tilgung_pm`, `rahmen_pm` und `perioden_max`) und zwei Felder je Schiffsklasse aus den Weltdaten (`kaufpreis`, `betriebskosten_tag`). Diese Story baut für die neun Regeldaten-Werte den schreibgeschützten Zugriff und die Bereichsprüfung, die garantiert, dass keine Formel überläuft. Die zwei Weltdaten-Felder gehören nicht dazu; ihre Grenzen prüft der Lader des Epics `weltdaten` (Stories 006 und 008). Die Story folgt dem Muster der Regeldaten-Story des Epics `liniennetz`.

**ADR Governing Implementation**: ADR-0004: Regeldaten, Weltdaten und Datenformat; ADR-0002: Spielstand und Speicher-Port (int64 ohne Bitverlust)
**ADR Decision Summary**: Spielregelwerte der Klasse A stehen in den Regeldaten, werden beim Laden gegen ihre Bereiche geprüft und im Code nie als Literale wiederholt; eine unzulässige Regeldatei bricht das Laden ab. Geld bleibt int64 ohne Umweg über eine JS-Zahl.
**ADR Version**: ADR-0004 2026-11-23 · ADR-0002 2026-12-12

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: JSON-Zahlen kommen als `float` an und werden im Lader vor der Weitergabe in `int` gewandelt; das System sieht nur `int`. Werte bis 10^12 liegen im 53-Bit-Bereich einer JS-Zahl, aber das Ergebnis der Formeln nicht; deshalb nur `int`.

**Control Manifest Rules (this layer)**:
- Required: Konfigurationswerte kommen aus Regeldaten, nie aus Literalen im Code
- Forbidden: Fließkomma-Typen und -Literale in Fachsystemen
- Guardrail: Jede Prüfung hat einen Test mit je einem Fall pro verletzter Grenze

---

## Acceptance Criteria

*Aus GDD `design/gdd/wirtschaft-und-abrechnung.md` (Formulas, Variablentabellen), auf diese Story zugeschnitten. Das GDD hat dafür keine eigene AC-Nummer; die Bereiche sind die der Variablentabellen:*

- [x] GIVEN die Regeldaten `WA0` (`skala_geld` 100, `erloes_grund` 2 000, `erloes_je_sm` 50, `startkapital` 10 000 000, `zins_bp` 100, `zinsdeckel_pm` 150, `tilgung_pm` 300, `rahmen_pm` 500, `perioden_max` 14), WHEN die Prüfung läuft, THEN besteht sie, und alle Werte sind als `int` lesbar.
- [x] GIVEN je ein Wert knapp außerhalb seines Bereichs (`erloes_grund` −1 und 100 000 001, `erloes_je_sm` −1 und 1 000 001, `startkapital` −1 und 10^12 + 1, `zins_bp` −1 und 2 001, `zinsdeckel_pm` −1 und 1 001, `tilgung_pm` −1 und 1 001, `rahmen_pm` −1 und 801, `perioden_max` 1 und 101), WHEN geprüft wird, THEN liefert die Prüfung je einen Fehler mit dem Namen des verletzten Werts.
- [x] GIVEN `erloes_grund` 10^8 und `erloes_je_sm` 10^6, WHEN geprüft wird, THEN scheitert die Summe `erloes_grund + erloes_je_sm · 1000` ≤ 10^9 mit einem Fehler, der beide Namen nennt; die Grenzwerte selbst (0, 10^8, 10^6, 10^12, 2 000, 1 000, 800, 2, 100) sind gültig, solange die Summe hält.
- [x] GIVEN `skala_geld` ≠ 100, WHEN geprüft wird, THEN scheitert die Prüfung mit dem Namen `skala_geld`.

---

## Implementation Notes

*Aus ADR-0004 und den Variablentabellen der GDD:*

- Eine Klasse `WirtschaftRegeldaten` (`RefCounted`) in `src/systeme/wirtschaft/wirtschaft_regeldaten.gd` hält die Werte als `int`. Die Prüfung ist eine reine Funktion, die eine Liste von Verstößen liefert.
- Die Bereiche stehen als benannte Konstanten der Prüfung. Sie sind Prüfgrenzen, keine Spielwerte; die Spielwerte stehen nur in der Regeldatei.
- `rahmen_pm` ≤ 800 verhindert die Kreditschleife (Formulas, Kreditrahmen); `perioden_max` 2 bis 100 begrenzt den Zustand auf 600 Zeilen je Konto.
- Die Regeldatei selbst und ihr Lader gehören dem Epic `simulationskern` und `weltdaten`; diese Story legt nur Zugriff und Bereichsprüfung an.
- Fixtures `WA0` und `WA-R` entstehen in Story 007.

---

## Out of Scope

- Grenzen von `kaufpreis` und `betriebskosten_tag`: Epic `weltdaten`, Stories 006 und 008
- Story 007: Fixtures `WA0` und `WA-R` als Datei

---

## Files

- `src/systeme/wirtschaft/wirtschaft_regeldaten.gd`
- `tests/unit/wirtschaft/wirtschaft_regeldaten_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/wirtschaft/wirtschaft_regeldaten_test.gd` — must exist and pass

**Status**: [x] tests/unit/wirtschaft/wirtschaft_regeldaten_test.gd (9 Fälle, grün)

---

## Dependencies

- Depends on: `production/epics/weltdaten/story-006-regeldaten-schema.md`, `production/epics/liniennetz/story-001-regeldaten-klasse-a-pruefen.md` (Muster)
- Unlocks: `production/epics/wirtschaft/story-003-formeln-erloes-stichtagsindex-periodennummer.md`, `production/epics/wirtschaft/story-005-formeln-zinsen-tilgung-kreditrahmen.md`, `production/epics/wirtschaft/story-007-doubles-fixtures-und-seams.md`

---

## Completion Notes

Umgesetzt 2026-12-13. `WirtschaftRegeldaten` mit `pruefen` (9 Ints) und `aus_abschnitt` (Text-Ganzzahlen, ADR-0004 §2). Entscheidungen: `skala_geld` ist genau 100 (Min = Max); die Summenprüfung läuft nur, wenn beide Erlöswerte einzeln im Bereich liegen, und nennt dann beide Namen; Fixtures WA0/WA-R bleiben Story 007 (Test baut WA0 im Code). Review: Selbstprüfung der Kernphasen, keine BLOCKING-Befunde. Suite: eigene 9 Fälle grün; 3 fremde Fehlschläge (spielstand_bruecke_smoke, spielstand_fake_adapter, simulationskern_fehler_melden) von parallelen Instanzen.


Unabhängiger Review 2026-12-13: APPROVED. Kontext-Text korrigiert: „elf Werte“ = neun Regeldaten-Werte (diese Story) plus zwei Weltdaten-Felder (kaufpreis, betriebskosten_tag; Epic weltdaten); Code und GDD stimmen überein. story-done: COMPLETE.
