# Story 017: `abfahrt_storniert`

> **Epic**: Liniennetz und Takt
> **Status**: Complete
> **Layer**: Core
> **Type**: Integration
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-14

## Context

**GDD**: `design/gdd/liniennetz-und-takt.md` (Core Rule 14; Edge Cases „Reservieren“; AC-79, AC-80, AC-89)
**Requirement**: `TR-liniennetz-003`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Verlässt ein Schiff die Linie, während es auf Reede wartet, ruft Schiffe und Reisen im selben Schritt `abfahrt_storniert(linie, richtung, n)` mit der Zahl der verbleibenden Wartenden. Liniennetz gibt `n` Zeiten in Reservierungsreihenfolge zurück: die erste ab `max(Sekunde des Aufrufs + 1, letzte_gefahren + takt_s)`, bei `letzte_gefahren = KEINE` ab `Sekunde des Aufrufs + 1`, jede weitere `takt_s` dahinter. `letzte_abfahrt` wird die letzte neue Zeit, bei `n = 0` wird sie `letzte_gefahren`. Die Kennung der stornierten Abfahrt wird nicht wiederverwendet.

**ADR Governing Implementation**: ADR-0005: Fachsystem-Modulvertrag (§8)
**ADR Decision Summary**: Fachaufrufe laufen synchron im selben Schritt; Fehlaufrufe lassen den Zustand unverändert und erhöhen E.
**ADR Version**: 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Keine Besonderheiten über die gemeinsamen Regeln hinaus.

**Control Manifest Rules (this layer)**:
- Required: Fehlaufrufe über `Kern.fehler_melden`
- Forbidden: Kein Schreiben in `abstaende`, keine Ereignisse planen, kein Zurücksetzen des Zählers `abfahrt`
- Guardrail: Rückgabe nur Zeiten

---

## Acceptance Criteria

*Aus `design/gdd/liniennetz-und-takt.md`, auf diese Story zugeschnitten:*

- [x] **AC-79** GIVEN `takt_s` 21600, `letzte_gefahren` 1794090000, Wartende auf 1794111600 und 1794133200, ein Schiff geht bei 1794095000, n = 1, WHEN `abfahrt_storniert` antwortet, THEN ist die Zeit 1794111600, `letzte_abfahrt` ist 1794111600, `abstaende` bleibt unverändert und es entsteht kein Ereignis.
- [x] **AC-80** GIVEN dieselbe Linie und n = 0, WHEN `abfahrt_storniert` antwortet, THEN gibt es keine Zeit, `letzte_abfahrt` ist 1794090000 und die nächste Reservierung bei 1794100000 ergibt 1794111600.
- [x] **AC-89 (Teil `abfahrt_storniert`)** GIVEN eine unbekannte und eine aufgelöste Linie, WHEN `abfahrt_storniert` mit n = 2 läuft, THEN ist das Ergebnis eine leere Liste, `liniennetz` bleibt unverändert und E steigt je Aufruf um 1.

---

## Implementation Notes

*Aus den Edge Cases der GDD:*

- Die Zeitfolge teilt sich die Hilfsfunktion mit Story 015; Unterschied: Bezugssekunde ist die des Aufrufs, nicht die des Kommandos, und bei `n = 0` setzt der Aufruf `letzte_abfahrt` auf `letzte_gefahren`.
- Der Zähler `abfahrt` bleibt unverändert; die Kennung der stornierten Abfahrt wird nie wiederholt.
- Schiffe und Reisen erhöht danach die Planungsnummer; das ist nicht Teil dieses Systems.

---

## Out of Scope

- Story 015: `abfahrten_neu`
- Story 018: Auflösen einer Linie (dort verfallen Abfahrten ohne Aufruf)

---

## Files

- `src/systeme/liniennetz/abfahrt/abfahrt_storniert.gd`
- `tests/integration/liniennetz/liniennetz_abfahrt_storniert_test.gd`
- `src/systeme/liniennetz/liniennetz.gd` (Rumpf `Aufrufe.abfahrt_storniert`, Fehlerarten `FEHLER_STORNO_ANZAHL`, `FEHLER_STORNO_TAKT_STUFE`)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/liniennetz/liniennetz_abfahrt_storniert_test.gd` — must exist and pass

**Status**: [x] Created, 10 Tests grün

---

## Dependencies

- Depends on: `production/epics/liniennetz/story-012-abfahrt-kennung-und-fehlaufrufe.md`, `production/epics/liniennetz/story-015-abfahrten-neu-taktwechsel.md` (gemeinsame Zeitfolge)
- Unlocks: `production/epics/liniennetz/story-024-sr-double-und-szenario-lt.md`

## Completion Notes

**Abschluss 2026-12-14 (Sprint 16, Bahn N): Complete.**

- `AbfahrtStorniert.anwenden` (neu) nutzt `AbfahrtenNeu.zeiten`; Unterschied: bei n = 0 wird `letzte_abfahrt` zu `letzte_gefahren` (bei KEINE bleibt KEINE). `Aufrufe.abfahrt_storniert` in `liniennetz.gd` ruft sie auf.
- AC-79: `test_ac79_n1_erste_zeit_letzte_gefahren_gewinnt`. AC-80: `test_ac80_n0_setzt_letzte_abfahrt_auf_letzte_gefahren`. AC-89: `test_ac89_unbekannte_linie`, `test_ac89_aufgeloeste_linie` (Prüfsumme unverändert, E +1 je Aufruf).
- Weitere Tests: Aufrufsekunde gewinnt, `letzte_gefahren` KEINE, n = 0 ohne `letzte_gefahren`, Kennung/Zähler unverändert, andere Richtung unberührt, negatives n und unbekannte Stufe.
- Eigene Entscheidung: negatives n und unbekannte Taktstufe sind Fehlaufrufe mit eigener Fehlerart (Story nennt sie nicht; analog `abfahrten_neu`, AC-B1 aus Story 016).
- "Kein Ereignis" (AC-79): das Haus hat keinen Planungszugang; strukturell belegt, nicht per Test.
- Gesamtsuite grün (2092 Tests, Exit 0).
