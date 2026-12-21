# Story 006: Kern nicht Live, neuer Besuch und Gründe der Fachsysteme

> **Epic**: Entscheidungs-Oberfläche
> **Status**: Complete
> **Layer**: Presentation
> **Type**: Logic
> **Estimate**: S
> **Manifest Version**: 2026-12-21
> **Last Updated**: 2026-12-21 (angelegt, `/create-stories entscheidung`)

## Context

**GDD**: `design/gdd/entscheidungs-oberflaeche.md` (Regel 12; Edge Cases „Kern nicht Live“, „neuer Besuch“; AC-17, AC-28); übernommen aus `design/gdd/brennpunkte-und-massnahmen.md` AC-26 und AC-8 (Anzeige-Teile, Übertrag im Epic Brennpunkte)
**Requirement**: `TR-oberflaeche-004`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Die Oberfläche liest `kern_status()`. Außerhalb von Live sind alle Primärknöpfe gesperrt mit „Netz holt auf“, Ansehen bleibt; nach der Rückkehr zu Live wird neu geprüft. Ein neuer Besuch verwirft offene Wahlen ohne Kommando. Ablehnungen zeigen genau den Grund des besitzenden Systems.

**ADR Governing Implementation**: ADR-0007: Darstellung (§2)
**ADR Decision Summary**: Die EO liest Zustand und Grund des Kerns über `LesesichtPort.kern_status()`, Meldungen des Spielstands über dessen Lesesicht; nicht Live sperrt alle Primärknöpfe.
**ADR Version**: 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: keine besonderen.

**Control Manifest Rules (this layer)**:
- Required: Kern-Status nur über `kern_status()`.
- Forbidden: Kern-Status über den Spielstand lesen; eigene Ablehnungstexte erfinden.
- Guardrail: Texte über Schlüssel der besitzenden Systeme.

---

## Acceptance Criteria

- [x] **AC-17** (Regel 12) **GIVEN** eine Wahl im Linien-Panel und `FAKE_KERN` schaltet auf nicht Live, **WHEN** das Sheet gezeichnet wird, **THEN** trägt der Primärknopf „Netz holt auf“ und ist gesperrt; die Wahl bleibt, und die Prognose-Zeile zeigt „wird gerechnet“ (BP-OQ-11 b). Schaltet er zurück auf Live, ist der Knopf nach der erneuten Prüfung frei. Solange der Kern nicht Live ist, bleiben im Menü Spielstand „Neue Welt“ und „Ersetzen“ beim Import bedienbar (SZ2).
- [x] **AC-28** **GIVEN** eine Wahl im Brennpunkt-Sheet, **WHEN** ein neuer Besuch beginnt, **THEN** ist der Stapel geschlossen, `FAKE_KERN` hat kein Kommando erhalten, und nach dem Lauf öffnet die Folge ohne Wahl.
- [x] **Brennpunkte AC-26** (Anzeige-Teil) **GIVEN** der Kern ist in Nachholen, Pausiert beziehungsweise Zeitraffer, **WHEN** die Liste und ein Sheet gelesen werden, **THEN** sind beide lesbar, und „Maßnahme bestätigen“ ist mit dem Grund „Netz holt auf“ gesperrt. Kein Kommando erreicht den Kern.
- [x] **Brennpunkte AC-8** (Anzeige-Teil) **GIVEN** `SR-Double` lehnt mit `zu_wenig_schiffe` und `LT-Double` mit `takt_unveraendert` ab, **WHEN** die Maßnahmen bestätigt werden, **THEN** zeigt das Sheet genau diese Gründe ohne eigenen Zusatzgrund.

---

## Implementation Notes

- Nachzug aus Story 005 (2026-12-21): `KommandoWeg` je Sheet in `oberflaeche.gd` einhängen (Einhängepunkte in `kommando_weg.gd`), und während des Wartens Griff und Kartentreffer über `KommandoWeg.nimmt_eingabe()` sperren (Regel 11 „keine Eingabe“; `EingabeSperre` JOURNAL sperrt nur Primärknöpfe).

- Zustandswechsel des Kerns lösen erneutes `kommando_pruefen` aus (über `KommandoWeg` aus Story 005).
- „Neuer Besuch“ erkennt die Oberfläche am Beginn des Laufs (Meldung von 16, Story 010); Stapel schließen, Wahl verwerfen.
- Der Teil „Kern lehnt mit `nicht_live` ab“ von Brennpunkte AC-26 ist Kern-Verhalten und schon im Simulationskern-Epic geprüft.

---

## Out of Scope

- Story 010: Folge nach dem Zeitraffer
- Story 021: Menü Spielstand

---

## Files

- `src/anzeige/oberflaeche/kommando_weg.gd`, `src/anzeige/oberflaeche/oberflaeche.gd`
- `tests/unit/entscheidungs_oberflaeche/nicht_live_und_besuch_test.gd` (neu)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/entscheidungs_oberflaeche/nicht_live_und_besuch_test.gd`, grün.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/entscheidung/story-005-pruefen-waehlen-senden-warten.md`
- Unlocks: None


## Completion Notes
**Completed**: 2026-12-21
**Criteria**: AC-17, AC-28, Brennpunkte AC-8 und AC-26 mit Tests; dazu Nachzug 005 (Regel 11), Einhängen des Streifens 009 (Regel 5, Regel 20, Z1) und `KommandoWeg.snapshot(id, kandidaten)`
**Deviations**: ADVISORY: Host ruft `neuer_besuch()` noch nicht (Story 010). „Neue Welt“/„Ersetzen“ nur über freie Sperre und FREI-Knopf geprüft, Menü nicht aufgebaut. Beim Zeitraffer kein „Netz holt auf“-Text, Sperre über LAUF. Ein zusätzliches `oberflaeche_gewechselt` beim Abbruch eines Streifens im Schließen (harmlos).
**Test Evidence**: `tests/unit/entscheidungs_oberflaeche/nicht_live_und_besuch_test.gd`, 23 Fälle grün; EO-Gesamtlauf 233 grün (2026-12-21)
**Reviewed by**: self (Orchestrator), Bericht und Testlauf geprüft; keine unabhängige Code-Review

## Calls beyond the design
- `GRUND_NICHT_LIVE` = `KernZustand.GRUND_NICHT_LIVE`, Satz über `bm_nicht_live`; kein neuer Pflichtschlüssel · kept 2026-12-21 (Empfehlung übernommen, Auftrag des Koordinators)
- Andere Ablehnungsgründe als Textschlüssel, bis der Host `grund_texte_setzen` ruft · kept 2026-12-21 (Empfehlung übernommen, Auftrag des Koordinators)
- `senden()` lehnt außerhalb von Live selbst ab, ohne Port · kept 2026-12-21 (Empfehlung übernommen, Auftrag des Koordinators)
- Tippen und Wählen bleiben außerhalb von Live möglich · kept 2026-12-21 (Empfehlung übernommen, Auftrag des Koordinators)
- `neuer_besuch()` wirkt auch unter Sperre und beim Warten · kept 2026-12-21 (Empfehlung übernommen, Auftrag des Koordinators)
- Weg je Sheet erst beim ersten Abruf angelegt · kept 2026-12-21 (Empfehlung übernommen, Auftrag des Koordinators)
- `snapshot(id, kandidaten)`: Wahl folgt gleichem Kommando (Besitzer, Art, Nutzdaten) · kept 2026-12-21 (Empfehlung übernommen, Auftrag des Koordinators)
