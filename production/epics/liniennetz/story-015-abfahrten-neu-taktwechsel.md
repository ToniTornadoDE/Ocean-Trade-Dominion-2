# Story 015: `abfahrten_neu` beim Taktwechsel

> **Epic**: Liniennetz und Takt
> **Status**: Ready
> **Layer**: Core
> **Type**: Integration
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: wird von /dev-story gesetzt

## Context

**GDD**: `design/gdd/liniennetz-und-takt.md` (Edge Cases „Takt ändern“; AC-41 bis AC-44)
**Requirement**: `TR-liniennetz-003`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Nach `takt_geaendert` nennt Schiffe und Reisen je Richtung die Zahl `n` wartender Schiffe und ruft `abfahrten_neu(linie, richtung, n)`. Liniennetz liefert `n` Zeiten in Reservierungsreihenfolge: die erste ab `max(Kommandosekunde + 1, letzte_gefahren + takt_s)`, bei `letzte_gefahren = KEINE` ab `Kommandosekunde + 1`, jede weitere `takt_s` dahinter. `letzte_abfahrt` wird die letzte neue Zeit, bei `n = 0` bleibt sie. Der Aufruf schreibt nicht in `abstaende`.

**ADR Governing Implementation**: ADR-0005: Fachsystem-Modulvertrag (§8)
**ADR Decision Summary**: Das Umplanen läuft als synchroner Fachaufruf im selben Kommando; Schiffe behält die Kennung und verwirft alte Abfahrtsereignisse über eine Planungsnummer, Liniennetz hält keine Liste offener Abfahrten.
**ADR Version**: 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Die Rückgabe ist ein `Array[int]` der Zeiten (nur Zeit, ohne Tag-Liste); der Aufrufer erhält eine eigene Kopie.

**Control Manifest Rules (this layer)**:
- Required: Rückgabe nur Zeiten, nie Tags
- Forbidden: Keine Ereignisse planen; kein Schreiben in `abstaende`
- Guardrail: Der Aufruf kostet höchstens O(n) für n wartende Schiffe

---

## Acceptance Criteria

*Aus `design/gdd/liniennetz-und-takt.md` (Kommandosekunde 1794110000, Richtung `hin`, Fenster danach leer):*

- [ ] **AC-41** GIVEN Stufe von 43200 auf 21600, `letzte_gefahren` 1794100000, n = 2, WHEN `abfahrten_neu` antwortet, THEN sind die Zeiten 1794121600 und 1794143200 und `letzte_abfahrt` ist 1794143200.
- [ ] **AC-42** GIVEN Stufe von 43200 auf 21600, `letzte_gefahren` 1794080000, n = 2, WHEN `abfahrten_neu` antwortet, THEN sind die Zeiten 1794110001 und 1794131601.
- [ ] **AC-43** GIVEN Stufe von 21600 auf 43200, `letzte_gefahren` 1794100000, n = 2, WHEN `abfahrten_neu` antwortet, THEN sind die Zeiten 1794143200 und 1794186400 und `letzte_abfahrt` ist 1794186400.
- [ ] **AC-44** GIVEN `letzte_gefahren` −1, Stufe wechselt auf 21600, n = 2, WHEN `abfahrten_neu` antwortet, THEN sind die Zeiten 1794110001 und 1794131601 und `letzte_abfahrt` ist 1794131601.
- [ ] **AC-89 (Teil `abfahrten_neu`)** GIVEN eine unbekannte und eine aufgelöste Linie, WHEN `abfahrten_neu` mit n = 2 läuft, THEN ist das Ergebnis eine leere Liste, `liniennetz` bleibt unverändert und E steigt je Aufruf um 1.

---

## Implementation Notes

*Aus den Edge Cases der GDD:*

- Die „Kommandosekunde“ ist die Sekunde des laufenden Kommandos aus `laufzeit_s()`; der Aufruf ist nur nach `takt_geaendert` im selben Kommando sinnvoll, wird aber nicht daran gebunden.
- `n = 0`: leere Liste, `letzte_abfahrt` bleibt. Eine negative `n` ist ein Fehlaufruf (E+1, leere Liste).
- Die Zeitfolge bildet eine kleine reine Funktion, die Story 025 und AC-48 wiederverwenden.

---

## Out of Scope

- Story 016: gleiche Sekunde, Aufrufreihenfolge der Richtungen
- Story 017: `abfahrt_storniert`
- Verfall der alten Ereignisse: Schiffe und Reisen (Planungsnummer)

---

## Files

- `src/systeme/liniennetz/abfahrt/abfahrten_neu.gd`
- `tests/integration/liniennetz/liniennetz_abfahrten_neu_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/liniennetz/liniennetz_abfahrten_neu_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/liniennetz/story-014-takt-setzen-wirkung.md`
- Unlocks: `production/epics/liniennetz/story-016-abfahrten-neu-reihenfolge-und-sekunde.md`, `production/epics/liniennetz/story-024-sr-double-und-szenario-lt.md`
