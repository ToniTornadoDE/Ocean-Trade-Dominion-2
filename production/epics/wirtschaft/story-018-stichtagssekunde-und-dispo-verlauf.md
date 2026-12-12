# Story 018: Stichtagssekunde, Dispo-Übergänge und Verlauf ohne Schiffe

> **Epic**: Wirtschaft und Abrechnung
> **Status**: Ready
> **Layer**: Core
> **Type**: Logic
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: wird von /dev-story gesetzt

## Context

**GDD**: `design/gdd/wirtschaft-und-abrechnung.md` (Core Rule 9; States and Transitions; Edge Cases „Konto und Kasse“; AC-21, AC-25, AC-29, AC-32)
**Requirement**: `TR-wirtschaft-003`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Die Story prüft die Randfälle des laufenden Stichtags: Eine Ablieferung in der Stichtagssekunde gehört noch zur endenden Periode (Phase 30 vor Phase 50), ein Kauf oder Kredit in dieser Sekunde zur neuen (Phase 255 nach Phase 50). Gedeckt wechselt nur durch einen Stichtag nach Im Dispo; der Dispo wächst linear ohne Zinseszins; ein Konto ohne Schiffe hat Betrieb, Flottenwert, Kreditrahmen und Zinsen 0. Es gibt keinen Konkurs und keine Stilllegung.

**ADR Governing Implementation**: ADR-0005: Fachsystem-Modulvertrag (§5 Phasen: `stichtag` Phase 50, Kommandos Phase 255)
**ADR Decision Summary**: Phase 255 ist für Kommandos reserviert; `stichtag` läuft in Phase 50 nach allen Ereignissen von Fracht und Schiffe derselben Sekunde und vor allen Kommandos.
**ADR Version**: ADR-0005 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Keine neuen APIs.

**Control Manifest Rules (this layer)**:
- Required: Ereignisphasen aus der Regeldatei, nie im Code
- Forbidden: Zinseszins auf Dispo; Konkurs oder Zwangsverkauf (Säule 4)
- Guardrail: Kein Konto liest Werte eines anderen

---

## Acceptance Criteria

*Aus `design/gdd/wirtschaft-und-abrechnung.md`:*

- [ ] **AC-21** GIVEN 1 K, `SR-Lesesicht-Double` mit n_K = 2 ab dem Kauf, eine Ablieferung (1, 1, 2, 10) in Phase 30 bei +21 600, einen Kauf eines K durch `IN-Double` bei +21 600 in Phase 255 und danach `kredit_aufnehmen(1 000 000)` in derselben Sekunde, WHEN die Sekunde +21 600 und der Stichtag +64 800 laufen, THEN hat Periode 41 531 `erloes` 70 000 und `betrieb` 200 000, aber keine `kauf`- und keine `kredit`-Zeile; nach dem Stichtag ist `kasse` 9 870 000 (`kauf_pruefen` sieht diesen Wert), danach 2 670 000 und nach dem Kredit 3 670 000; die Kaufmarke hat `t_m` = +21 600 = `t_s`; Periode 41 532 hat `betrieb` 800 000, `kauf` 7 200 000 und `kredit` 1 000 000.
- [ ] **AC-25** GIVEN `kasse` 100 000, 1 K und keine Erlöse in der Periode +21 600 bis +64 800, WHEN der Stichtag läuft, THEN ist `kasse` −300 000, das Konto wechselt von „Gedeckt“ nach „Im Dispo“, `kauf_pruefen(1, 1)` antwortet `kasse_reicht_nicht`, und die Schiffe fahren weiter.
- [ ] **AC-29** GIVEN per Seam bei +0 `kasse` 500 000, `schuld` 3 600 000 und 1 K, ohne Erlöse, WHEN die Stichtage +21 600 bis +194 400 laufen, THEN ist `kasse` nacheinander 300 000, −100 000, −500 000, −900 000 und −1 300 000; ab +64 800 ist das Konto „Im Dispo“; der Dispo wächst je volle Periode um genau 400 000; es entsteht keine `zins`- und keine `tilgung`-Zeile; `schuld` bleibt 3 600 000, und es gibt keinen Konkurs und keine Stilllegung.
- [ ] **AC-32** GIVEN ein Konto ohne Schiffe, WHEN der Stichtag läuft und danach `kredit_aufnehmen(1)` kommt, THEN sind Betriebskosten, Flottenwert, Kreditrahmen und Zinsen 0, und die Antwort ist `rahmen_ueberschritten`.

---

## Implementation Notes

- Die Stichtagssekunde erzwingt keine Sonderlogik: Die Ordnung der Phasen im Kern genügt. Der Test belegt sie mit dem echten Kern und dem `FA-Double` (Phase 30) und `IN-Double` (Phase 255).
- „Schiffe fahren weiter“ prüft der Test über den `SR-Lesesicht-Double`: Die Flotte bleibt nach dem Stichtag unverändert; Wirtschaft stellt nichts still.
- Der Zustand „Gedeckt“ oder „Im Dispo“ wird aus `kasse` abgeleitet (Story 006).
- Der Lauf prüft nach jedem Stichtag den Abgleich aus Story 016.

---

## Out of Scope

- Story 017: Planung und Reihenfolge nach `quelle`
- Story 020: Live gegen Nachholen
- Presentation-Epic: Dispo-Band (AC-51)

---

## Files

- `tests/unit/wirtschaft/wirtschaft_stichtag_randfaelle_test.gd`
- `src/systeme/wirtschaft/wirtschaft.gd` (nur Korrekturen, falls ein Test sie fordert)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/wirtschaft/wirtschaft_stichtag_randfaelle_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/wirtschaft/story-016-abgleich-buchfuehrung-und-invarianten.md`, `production/epics/wirtschaft/story-017-ereignis-stichtag.md`, `production/epics/wirtschaft/story-011-kredit-aufnehmen.md`
- Unlocks: `production/epics/wirtschaft/story-020-nachholen-und-determinismus.md`
