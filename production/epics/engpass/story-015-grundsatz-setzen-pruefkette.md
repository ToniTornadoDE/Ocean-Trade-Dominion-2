# Story 015: `grundsatz_setzen`: Prüfkette und Kommandoname

> **Epic**: Engpass und Grundsätze
> **Status**: Complete
> **Layer**: Core
> **Type**: Logic
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-14

## Context

**GDD**: `design/gdd/engpass-und-grundsaetze.md` (Regel 9, Tabelle Kommandos; AC-27)
**Requirement**: `TR-engpass-007`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

`grundsatz_setzen(fach, wahl)` ist das einzige eigene Kommando des Systems. Diese Story baut die wirkungsfreie Prüfung mit den Ablehnungsgründen in Reihenfolge: `fach_unbekannt`, `wahl_unbekannt` (auch eine Wahl aus einem anderen Fach), `wahl_unveraendert`. Journal und Kommando-Log führen die Kommandoart als Namen `grundsatz_setzen`, nie als Nummer (Klärung K1, Commit 99de8804).

**ADR Governing Implementation**: ADR-0005: Fachsystem-Modulvertrag (§4)
**ADR Decision Summary**: Jede Kommandoart gehört einem System und wird über `kommandoarten()` angemeldet; Nummern stehen in den Regeldaten, Journal und Log tragen den Namen.
**ADR Version**: 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Keine nach dem Wissensstand neuen APIs betroffen.

**Control Manifest Rules (this layer)**:
- Required: Prüfreihenfolge Kern-Zustand, dann Prüfung des Systems in GDD-Reihenfolge, dann `quelle_erschoepft`; Test mit je einem Fall pro Grund und einem mit zwei Verstößen
- Forbidden: Ablehnung ändert Log, P oder E; Kommandonummer im Code
- Guardrail: Spieler und KI nutzen denselben Eintrag

---

## Acceptance Criteria

*Aus `design/gdd/engpass-und-grundsaetze.md`, auf diese Story zugeschnitten:*

- [x] **AC-27 (Teil Prüfung)** GIVEN Standard-Grundsätze, WHEN `grundsatz_setzen` geprüft wird, THEN gilt: (`abfahrt`, `xyz`) `fach_unbekannt`; (`am_kai`, `xyz`) `wahl_unbekannt`; (`am_kai`, `voll_laden`) `wahl_unbekannt`; (`am_kai`, `zuerst_da`) `wahl_unveraendert`; (`bei_stau`, `kurz_laden`) angenommen. Ablehnungen lassen Log, P und E unverändert.
- [x] GIVEN ein Kommando mit zwei Verstößen (unbekanntes Fach und unbekannte Wahl), WHEN es geprüft wird, THEN gilt der zuerst genannte Grund `fach_unbekannt`.
- [x] **K1** GIVEN ein angenommenes `grundsatz_setzen`, WHEN es in Journal und Kommando-Log geschrieben wird, THEN trägt der Eintrag den Namen `grundsatz_setzen` und keine Nummer.

---

## Implementation Notes

- Die Nummer 20 steht nur in der Regeldatei der Kommandoarten (ADR-0005 §4); im Code steht der Name.
- `kommando_pruefen` ist wirkungsfrei; ein Test vergleicht P samt Zählern vor und nach jedem Aufruf.
- Der Name-Test nutzt das Kommando-Log aus `production/epics/simulationskern/story-018-kommando-log-und-annahme.md` und den Fake-Speicher; er prüft den Namen im Eintrag, nicht das Format.

---

## Out of Scope

- Story 016: Wirkung
- Presentation-Epic der Entscheidungs-Oberfläche (noch nicht angelegt): Ablehnungstexte (AC-42)

---

## Files

- `src/systeme/engpass/engpass.gd`
- `tests/unit/engpass/engpass_grundsatz_pruefung_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/engpass/engpass_grundsatz_pruefung_test.gd` — must exist and pass

**Status**: [x] Created, passing

---

## Dependencies

- Depends on: `production/epics/engpass/story-003-modulhuelle-api-und-anmeldung.md`, `production/epics/engpass/story-005-datenmodell-kai-paar-und-grundsaetze.md`, `production/epics/simulationskern/story-018-kommando-log-und-annahme.md`
- Unlocks: `production/epics/engpass/story-016-grundsatz-setzen-wirkung.md`

---

## Completion Notes
**Completed**: 2026-12-14
**Criteria**: 3/3 passing
**Tests**: `tests/unit/engpass/engpass_grundsatz_pruefung_test.gd` (7 Fälle); `tests/unit/engpass/` 57 grün; Gesamtsuite 1773 grün, Exit 0.
**Run result**: N/A, Logic-Story ohne sichtbare Ausgabe.
**Eigene Entscheidungen**: Nutzdaten-Schlüssel `fach` und `wahl` (Text oder Name; nach Laden aus dem Log ist es Text). Fehlt ein Schlüssel oder hat er eine andere Art, gilt `fach_unbekannt` bzw. `wahl_unbekannt`. Die geltende Wahl wird ohne Anlegen eines Eintrags gelesen (Wirkungsfreiheit). `EngpassZustand.wahlen_des_fachs` neu. `GRUND_NICHT_UMGESETZT` bleibt für `kais_setzen_pruefen`. Besitzer-Gültigkeit prüft der Kern.
**Offen**: `kommando_anwenden` bleibt Fehlerstumpf bis Story 016. K1 prüft Name im Kommando-Log (kopiere_kommando, als_wertbaum), nicht den Weg über KommandoDienst/Fake-Speicher.
