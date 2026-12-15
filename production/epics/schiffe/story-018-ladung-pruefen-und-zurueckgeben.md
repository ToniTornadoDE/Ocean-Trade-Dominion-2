# Story 018: Gelieferte Ladung prüfen und überzählige Posten zurückgeben

> **Epic**: Schiffe und Reisen
> **Status**: Complete
> **Layer**: Core
> **Type**: Integration
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-15

## Context

**GDD**: `design/gdd/schiffe-und-reisen.md` (Core Rules 17 bis 19; Edge Cases „`ladung_holen` liefert mehr als `frei`“; AC-32, AC-33, AC-34)
**Requirement**: `TR-schiffe-001`, `TR-schiffe-011`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Das Schiff nimmt die gelieferten Posten in gelieferter Reihenfolge an, solange sie passen und gültig sind. Die übrigen gehen im selben Schritt über `ladung_zurueck` zurück und zählen nicht in `geladen_teu`. Der Fehlerzähler E steigt um 1 je Anfrage mit Rückgabe. Die Summe der Posten überschreitet nie `kapazitaet`; einzige Ausnahme ist eine gesunkene `kapazitaet`.

**ADR Governing Implementation**: ADR-0005: Fachsystem-Modulvertrag (§8 Fehlaufrufe, §13 Fehlerzähler); ADR-0004: Regeldaten, Weltdaten und Datenformat (§9 Regeldaten-Deploy)
**ADR Decision Summary**: Ein Fehlaufruf lässt den Zustand und erhöht E über die einzige Methode `Kern.fehler_melden(art, schluessel)`. Neue Regeldaten wirken ab der nächsten Reise oder Liegezeit; eine gesunkene `kapazitaet` lässt Posten an Bord.
**ADR Version**: 2026-12-11 (ADR-0005), 2026-11-23 (ADR-0004)

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Keine post-cutoff APIs. Die Schleife über die gelieferten Posten arbeitet auf einem Array in Lieferreihenfolge, nicht auf einem `Dictionary`.

**Control Manifest Rules (this layer)**:
- Required: Fehlaufrufe über `Kern.fehler_melden`; F nie in E
- Forbidden: Eigener Fehlerzähler in diesem System
- Guardrail: Keine Methode länger als 40 Zeilen

---

## Acceptance Criteria

*Aus `design/gdd/schiffe-und-reisen.md`:*

- [x] **AC-33** GIVEN K mit 40 TEU an Bord, nichts zu löschen, `frei` 80, WHEN `FN-Double` einen Posten von 90 TEU liefert, THEN gehen die 90 TEU im selben Schritt zurück, E steigt um 1, `ladung_teu` bleibt 40, die Liegezeit ist 1200 s. Bei 30 TEU gültig und 20 TEU mit Ausstieg 6 bleiben die 30 TEU an Bord, die 20 TEU gehen zurück, E steigt um 1, `ladung_teu` ist 70, die Liegezeit ist 1380 s. Für K leer an Hafen 2 auf L in Richtung `hin` mit je 20 TEU Ausstieg 3, 2 und 1 bleiben nur die 20 TEU mit Ausstieg 3 an Bord, 40 TEU gehen zurück, E steigt um 1.
- [x] **AC-34** GIVEN K mit 110 TEU an Bord, davon 60 TEU mit Ausstieg 2, und Regeldaten mit `kapazitaet` 100, WHEN geladen wird, THEN bleiben alle Posten an Bord und `frei` ist 0; wenn das Schiff an Hafen 2 die 60 TEU löscht, ist `frei` 50.
- [x] **AC-32 (Teil 1)** GIVEN das Szenario `SR`, WHEN nach jedem Ereignis die Posten summiert werden, THEN ist die Summe nie größer als `kapazitaet` (außer nach gesunkener `kapazitaet`), und jeder an `ladung_abgeben` übergebene Posten hat unveränderte Kennung, Menge und Ausstiegshafen.

---

## Implementation Notes

- Ein Posten, der nur teilweise passt, geht ganz zurück; das System teilt keine Posten. Ob Fracht und Nachfrage das erwartet, steht in Fracht Regeln 9 bis 11 und wird mit dem Epic `fracht` abgestimmt.
- Die Gültigkeit eines Ausstiegshafens folgt der Hafenfolge der Linie in Fahrtrichtung (Regel 10), die der Story 017 festlegt.
- Der Test für den Teil „im Szenario `SR`“ läuft erst vollständig, wenn Story 031 das Szenario liefert; hier prüft ein kleineres Fixture dieselbe Invariante.

---

## Out of Scope

- Story 017: Löschen und Laden im Normalfall
- Story 022, 024, 026: Rückgabe beim Unzugeteiltwerden

---

## Files

- `src/systeme/schiffe/schiffe_ladung.gd`
- `src/systeme/schiffe/schiffe_kai.gd` (Aufruf der Prüfung, `_laden`)
- `tests/integration/schiffe/schiffe_ladung_pruefen_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/schiffe/schiffe_ladung_pruefen_test.gd` — must exist and pass

**Status**: [x] Created, 6 Tests grün

---

## Dependencies

- Depends on: `story-005-datenmodell-schiff-posten-reise.md`, `story-017-kai-zugewiesen-loeschen-und-laden.md`; `production/epics/fracht/story-002-modulgeruest-und-api.md` (`FrachtApi`)
- Unlocks: `story-022-senken-anwenden-und-linie-bedient.md`, `story-029-regeldaten-wirken-spaeter.md`
- Vermerk 2026-12-13 (technical-director): Die Abhängigkeit auf das ganze Epic `fracht` ist auf die Stories eingeengt, die diese Story wirklich braucht (API, Lesesicht, Meldung oder fertiges System laut Klammerangabe). Das ganze Epic enthielt Stories, die selbst wieder auf diese Story warten, und schloss damit einen Zyklus im Abhängigkeitsgraphen.

## Completion Notes
**Completed**: 2026-12-15
**Criteria**: 3/3 passing (AC-32 nur Teil 1 mit kleinem Fixture; das volle Szenario `SR` kommt mit Story 031)
**Deviations**: None. Keine Änderung in Fracht nötig.
**Test Evidence**: `tests/integration/schiffe/schiffe_ladung_pruefen_test.gd` (6 Tests: AC-33 dreifach, Annahme ohne Fehler, AC-34, AC-32 Teil 1). Erst rot gegen den Stand von HEAD, dann grün; Gesamtsuite 3006 Fälle, 0 Fehler, Exit 0.
**Reviewed by**: self, no independent review (code-review-Phasen selbst gelesen und ausgeführt; kein Helfer-Agent verfügbar, Engine-Review NOT ASSESSED)

## Calls beyond the design
- Jeder gelieferte Posten wird einzeln geprüft (passt in den Rest von `frei`, Ausstieg gültig); ein später kleinerer Posten wird auch nach einem abgelehnten angenommen (`schiffe_ladung.gd`) · kept 2026-12-15
- Fehlerart `schiffe_ladung_ueberzaehlig`, ein Aufruf je Anfrage mit Rückgabe, Schlüssel ist die Schiffsquelle (`schiffe_kai.gd`) · kept 2026-12-15
- Fehlt die Liniensicht, ist kein Ausstiegshafen gültig und die ganze Lieferung geht zurück (`schiffe_kai.gd`) · kept 2026-12-15
- Ein Posten mit Menge unter 1 gilt als ungültig und geht zurück · kept 2026-12-15
