# Story 006: Kern nicht Live, neuer Besuch und Gründe der Fachsysteme

> **Epic**: Entscheidungs-Oberfläche
> **Status**: Ready
> **Layer**: Presentation
> **Type**: Logic
> **Estimate**: S
> **Manifest Version**: 2026-12-20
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

- [ ] **AC-17** (Regel 12) **GIVEN** eine Wahl im Linien-Panel und `FAKE_KERN` schaltet auf nicht Live, **WHEN** das Sheet gezeichnet wird, **THEN** trägt der Primärknopf „Netz holt auf“ und ist gesperrt; die Wahl bleibt, und die Prognose-Zeile zeigt „wird gerechnet“ (BP-OQ-11 b). Schaltet er zurück auf Live, ist der Knopf nach der erneuten Prüfung frei. Solange der Kern nicht Live ist, bleiben im Menü Spielstand „Neue Welt“ und „Ersetzen“ beim Import bedienbar (SZ2).
- [ ] **AC-28** **GIVEN** eine Wahl im Brennpunkt-Sheet, **WHEN** ein neuer Besuch beginnt, **THEN** ist der Stapel geschlossen, `FAKE_KERN` hat kein Kommando erhalten, und nach dem Lauf öffnet die Folge ohne Wahl.
- [ ] **Brennpunkte AC-26** (Anzeige-Teil) **GIVEN** der Kern ist in Nachholen, Pausiert beziehungsweise Zeitraffer, **WHEN** die Liste und ein Sheet gelesen werden, **THEN** sind beide lesbar, und „Maßnahme bestätigen“ ist mit dem Grund „Netz holt auf“ gesperrt. Kein Kommando erreicht den Kern.
- [ ] **Brennpunkte AC-8** (Anzeige-Teil) **GIVEN** `SR-Double` lehnt mit `zu_wenig_schiffe` und `LT-Double` mit `takt_unveraendert` ab, **WHEN** die Maßnahmen bestätigt werden, **THEN** zeigt das Sheet genau diese Gründe ohne eigenen Zusatzgrund.

---

## Implementation Notes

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
