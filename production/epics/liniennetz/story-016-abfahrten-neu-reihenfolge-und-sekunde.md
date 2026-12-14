# Story 016: Taktwechsel in derselben Sekunde und Aufrufreihenfolge

> **Epic**: Liniennetz und Takt
> **Status**: Ready
> **Layer**: Core
> **Type**: Integration
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: wird von /dev-story gesetzt

## Context

**GDD**: `design/gdd/liniennetz-und-takt.md` (Edge Cases „Takt ändern“, `takt_setzen` und Reservierung in derselben Sekunde; AC-45, AC-48)
**Requirement**: `TR-liniennetz-003`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Fällt eine Reservierung in dieselbe Sekunde wie `takt_setzen`, läuft die Reservierung zuerst, weil das Kommando in Phase 255 als Letztes wirkt. Außerdem darf es für das Ergebnis keine Rolle spielen, ob Schiffe und Reisen `abfahrten_neu` zuerst für `hin` oder für `zurueck` ruft.

**ADR Governing Implementation**: ADR-0005: Fachsystem-Modulvertrag (§5, Phase 255; §8)
**ADR Decision Summary**: Kommandos wirken in Phase 255 nach allen Ereignissen der Sekunde; der Fachaufruf `abfahrten_neu` ändert je Richtung getrennte Felder.
**ADR Version**: 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Keine Besonderheiten; der Test nutzt das Testgerüst mit Schlüsselreihenfolge und Einfügereihenfolge.

**Control Manifest Rules (this layer)**:
- Required: Phase 255 für Kommandos; Bitgleichheit unabhängig von der Einfügereihenfolge
- Forbidden: Zustand, der von der Aufrufreihenfolge der Richtungen abhängt
- Guardrail: Zwei Richtungen berühren keine gemeinsamen Felder

---

## Acceptance Criteria

*Aus `design/gdd/liniennetz-und-takt.md`, auf diese Story zugeschnitten:*

- [ ] **AC-45** GIVEN Stufe 21600, `letzte_gefahren` 1794098400, `letzte_abfahrt` 1794120000 und in Sekunde 1794110000 ein Bereit-Ereignis und `takt_setzen` auf 43200, n = 2, WHEN die Sekunde läuft, THEN ergibt die Reservierung zuerst 1794141600 mit altem Takt, das Kommando wirkt danach unabhängig von der Eintreffreihenfolge, und die neuen Zeiten sind 1794141600 und 1794184800.
- [ ] **AC-48** GIVEN Wartende in beiden Richtungen, WHEN das `SR-Double` `abfahrten_neu` einmal `hin` zuerst und einmal `zurueck` zuerst ruft, THEN ist die Prüfsumme P gleich.
- [ ] **AC-B1** (Review Sprint 15, aus liniennetz/015) GIVEN eine Linie, deren `takt_stufe` die Taktstufen-Tabelle nicht kennt, WHEN `abfahrten_neu` gerufen wird, THEN ist die Liste leer UND E steigt um 1 mit einer eigenen Fehlerart. Heute kehrt `Aufrufe.abfahrten_neu` in `src/systeme/liniennetz/liniennetz.gd` bei `not takt.ok` stumm zurück; die Zeitfolge fehlt dann ohne Spur (Muster: stiller Fehlerpfad).

---

## Implementation Notes

*Aus den Edge Cases der GDD:*

- Die Story ändert voraussichtlich keine Produktionslogik, sondern belegt per Test die Reihenfolge-Freiheit und deckt Fehler in Story 014 und 015 auf. Findet der Test eine Abhängigkeit, wird sie hier behoben.
- Der Test benötigt das `SR-Double` aus Story 024; bis dahin nimmt er einen minimalen Fake mit denselben Aufrufen. Das Double wird in Story 024 ausgebaut und ersetzt den Fake.
- Die Eintreffreihenfolge des Kommandos und des Bereit-Ereignisses wird getauscht und das Ergebnis verglichen.

---

## Out of Scope

- Story 015: die Zeitfolge selbst
- Story 025: Szenario `LT` über mehrere Tage

---

## Files

- `tests/integration/liniennetz/liniennetz_taktwechsel_reihenfolge_test.gd`
- `src/systeme/liniennetz/abfahrt/abfahrten_neu.gd` (nur bei einem Befund)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/liniennetz/liniennetz_taktwechsel_reihenfolge_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/liniennetz/story-015-abfahrten-neu-taktwechsel.md`
- Unlocks: `production/epics/liniennetz/story-025-determinismus-live-nachholen-fork.md`
