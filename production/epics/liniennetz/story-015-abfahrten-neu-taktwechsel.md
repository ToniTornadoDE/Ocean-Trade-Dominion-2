# Story 015: `abfahrten_neu` beim Taktwechsel

> **Epic**: Liniennetz und Takt
> **Status**: Complete
> **Layer**: Core
> **Type**: Integration
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-14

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

- [x] **AC-41** GIVEN Stufe von 43200 auf 21600, `letzte_gefahren` 1794100000, n = 2, WHEN `abfahrten_neu` antwortet, THEN sind die Zeiten 1794121600 und 1794143200 und `letzte_abfahrt` ist 1794143200.
- [x] **AC-42** GIVEN Stufe von 43200 auf 21600, `letzte_gefahren` 1794080000, n = 2, WHEN `abfahrten_neu` antwortet, THEN sind die Zeiten 1794110001 und 1794131601.
- [x] **AC-43** GIVEN Stufe von 21600 auf 43200, `letzte_gefahren` 1794100000, n = 2, WHEN `abfahrten_neu` antwortet, THEN sind die Zeiten 1794143200 und 1794186400 und `letzte_abfahrt` ist 1794186400.
- [x] **AC-44** GIVEN `letzte_gefahren` −1, Stufe wechselt auf 21600, n = 2, WHEN `abfahrten_neu` antwortet, THEN sind die Zeiten 1794110001 und 1794131601 und `letzte_abfahrt` ist 1794131601.
- [x] **AC-89 (Teil `abfahrten_neu`)** GIVEN eine unbekannte und eine aufgelöste Linie, WHEN `abfahrten_neu` mit n = 2 läuft, THEN ist das Ergebnis eine leere Liste, `liniennetz` bleibt unverändert und E steigt je Aufruf um 1.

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
- `src/systeme/liniennetz/liniennetz.gd` (nur der Rumpf `Aufrufe.abfahrten_neu` und die Konstante `FEHLER_ANZAHL`; Nachtrag von /dev-story, Rumpf lag dort)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/liniennetz/liniennetz_abfahrten_neu_test.gd` — must exist and pass

**Status**: [x] Created, 10 Tests grün (einzeln gelaufen)

---

## Dependencies

- Depends on: `production/epics/liniennetz/story-014-takt-setzen-wirkung.md`
- Unlocks: `production/epics/liniennetz/story-016-abfahrten-neu-reihenfolge-und-sekunde.md`, `production/epics/liniennetz/story-024-sr-double-und-szenario-lt.md`

---

## Completion Notes

**Stand 2026-12-14 (/dev-story, Sprint 15, Bahn N):**
- Neu: `src/systeme/liniennetz/abfahrt/abfahrten_neu.gd` (`AbfahrtenNeu.zeiten(letzte_gefahren, takt_s, t_jetzt, n)` rein, `AbfahrtenNeu.anwenden(richtung, takt_s, t_jetzt, n)` setzt `letzte_abfahrt`), Test `tests/integration/liniennetz/liniennetz_abfahrten_neu_test.gd` (10 Tests). `liniennetz.gd`: Rumpf `abfahrten_neu` verdrahtet (nicht in der Files-Liste, aber nötig).
- Eigene Entscheidungen: Die Kommandosekunde ist der Parameter `t_jetzt` der API. `n = 0` liefert leer ohne Fehler; `n < 0` meldet `FEHLER_ANZAHL` (E+1). Ungültige Stufe liefert leer ohne Fehler (wie `abfahrt_reservieren`). Kosten O(n).
- AC-Belege: AC-41 bis AC-44 und AC-89 je ein gleichnamiger Test; zusätzlich n = 0, n < 0, kein Schreiben in `abstaende`/`letzte_gefahren`/andere Richtung, Kopie, reine Zeitfolge.
- Suite: Gesamtlauf Exit 100, einziger roter Test fremd (`tests/unit/fracht/fracht_einplanung_test.gd::test_ac10_ein_ereignis_je_hafen_ohne_aufkommen_null`, Bahn F, ungesicherte Arbeit). 1930 andere grün.
- Review: APPROVED WITH SUGGESTIONS (eigene Durchsicht ohne Hilfsagent): typisiert, Doc-Kommentare, ADR-0005 §8 (nur Zeiten, keine Ereignisse, keine Liste offener Abfahrten). Hinweis: Story 016 prüft die Richtungsreihenfolge; die Rückgabe von `abfahrt_storniert` bleibt Stub (Story 017).
