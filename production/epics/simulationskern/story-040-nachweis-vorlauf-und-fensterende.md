# Story 040: Nachweis-Vorlauf und Fensterende bei langer Abwesenheit

> **Epic**: Simulationskern
> **Status**: Complete
> **Layer**: Foundation
> **Type**: Integration
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-14

## Context

**GDD**: `design/gdd/simulationskern.md` (Regeln 17 und 25; Tuning Knobs `nachweis_vorlauf_us`, `vorlauf_anteil`, `fenster_max_s`)
**Requirement**: `TR-kern-010`, `TR-kern-006`, `TR-kern-008`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Im Zustand Nachholen erhält der Nachweis-Vorlauf je Durchlauf den Anteil `vorlauf_anteil` (50 %), je Öffnen insgesamt höchstens `nachweis_vorlauf_us` (2 000 000 µs). Ein Kontrollauftrag ist fällig, sobald die Zielzeit seines Fensters feststeht. Liegt die Grenze `fenster_max_s` in der Abwesenheit, wird der Hauptwert an t0 + `fenster_max_s` gesichert, nachdem alle Ereignisse und Kommandos dieser Sekunde gelaufen sind.

**ADR Governing Implementation**: ADR-0001: Simulationskern: Ausführung, Kommandos, Fork und Rechenrangfolge (Entscheidung 3)
**ADR Decision Summary**: Nachweis-Vorlauf (Entscheidung des Nutzers 2026-11-23): Ist das Kontingent verbraucht oder sind alle fälligen Aufträge fertig, erhält der Hauptverlauf wieder das ganze Budget; der Rest rechnet neben Live. Alle Werte sind bis Prüfpunkt A vorläufig.
**ADR Version**: 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Keine Post-Cutoff-API. Wanduhr-Budgets laufen im Test über `FakeScheibe`, nicht über echte Zeit.

**Control Manifest Rules (this layer)**:
- Required: Im Nachholen erhält der Vorlauf je Bild `vorlauf_anteil`, insgesamt höchstens `nachweis_vorlauf_us` je Öffnen
- Required: `vorlauf_anteil` gilt nur im Nachholen
- Guardrail: Live kommt um höchstens `nachweis_vorlauf_us` später

---

## Acceptance Criteria

*Aus `design/gdd/simulationskern.md`:*

- [x] **AC-82** (Regel 25, Nachweis-Vorlauf) GIVEN `SZ`, eine Fake-Wanduhr und eine Abwesenheit von 48 Stunden mit 2 fälligen Fenstern und zusammen 6 Kontrollverläufen, deren Rechenzeit zusammen unter `nachweis_vorlauf_us` liegt, WHEN nachgeholt wird, THEN sind alle sechs Ergebnisse beim Übergang nach Live fertig, Live wird höchstens `nachweis_vorlauf_us` plus ein Durchlauf später erreicht als im selben Lauf ohne Vorlauf, und die Prüfsumme des Hauptverlaufs gleicht diesem Lauf.
- [x] **AC-70** GIVEN ein Zwischenstand bei t0, ein Eingriff und eine Abwesenheit von 9 Tagen, WHEN nachgeholt wird, THEN ist der Hauptwert an t0 + `fenster_max_s` gesichert, nachdem alle Ereignisse und Kommandos dieser Sekunde gelaufen sind, der Kontrollverlauf endet an derselben Spielzeit, und das Öffnen ändert den Wert nicht; eine danach geänderte Klasse-B-Datei verschiebt die Grenze nicht.

---

## Implementation Notes

- Die Zahl der Kontrollverläufe (l = 6) ist hier eine Testgröße; die Rechenzeit der echten Verläufe misst Story 045.
- Gegenprobe zu AC-82: `nachweis_vorlauf_us` = 0 schaltet den Vorlauf ab; dann steht kein Ergebnis beim Übergang bereit, und die Prüfsumme ist gleich.

---

## Out of Scope

- Story 039: Rangfolge in Live
- Story 045: Messung der Kontrollverläufe

---

## Files

- `src/kern/nachweis_vorlauf.gd`
- `src/kern/rechen_planer.gd` (erweitert um `vorlauf_setzen`, Zweig Nachholen in `durchlauf`)
- `tests/support/fenster_aufbau.gd` (Haken `kontrolle_hook` in `Aufzeichnung`)
- `tests/integration/simulationskern/simulationskern_nachweis_vorlauf_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/simulationskern/simulationskern_nachweis_vorlauf_test.gd` — must exist and pass

**Status**: [x] Created, 7 Tests grün

---

## Dependencies

- Depends on: `story-023-nachholen-in-scheiben.md`, `story-038-hauptwert-sichern-und-marke.md`, `story-039-rangfolge-der-rechenarbeit.md`
- Unlocks: `story-044-messung-nachholen-und-scheibe.md`

---

## Completion Notes

**Completed**: 2026-12-14
**Criteria**: 2/2 belegt (AC-82: 4 Tests plus Drosselung und Nur-Nachholen; AC-70: 1 Test).
**Eigene Entscheidungen**:
- `NachweisVorlauf` ist ein `RechenPlaner.Rechner`; der Anteil je Durchlauf (`vorlauf_anteil`) liegt im Planer, das Kontingent je Öffnen (`nachweis_vorlauf_us`) im Vorlauf. Beide Werte kommen als Parameter; das Lesen aus Klasse B (`kern_regeln.json`) gehört zur Verdrahtung in simulationskern/050.
- Ein Kontrollverlauf rechnet unteilbar; das Budget wird nur zwischen Verläufen geprüft (Überschreitung möglich, zählt voll gegen das Kontingent). Der Planer begrenzt die Abrechnung je Durchlauf auf den Anteil.
- Vorlauf rechnet vor dem Hauptverlauf; was er nicht verbraucht, bleibt dem Hauptverlauf. Bei `gedrosselt` und in Live ruht er.
- AC-70 wird an `ZwischenstandAblauf.rechnen_bis` belegt (Grenze steht im Fenster, festgeschrieben). Die Anbindung an `Nachholen` im Kern bleibt simulationskern/050.
**Offen für 050**: Vorlauf im `kern.gd` anlegen, `oeffnen()` je Öffnen rufen, Werte aus Klasse B lesen, Halt eines Auftrags aus dem echten Nachweis setzen.

**Review 2026-12-14 (unabhängig)**: Code-Review APPROVED, story-done COMPLETE WITH NOTES. Nur Ganzzahlen; Zeit nur über `ScheibenPort.messen_us()`, nie Engine oder OS. Die Schleife in `NachweisVorlauf.rechnen` endet sicher: jeder Durchlauf beendet den Auftrag oder zählt einen Versuch (`kontroll_versuche_max`), oder `versuch_starten` schließt ihn. Ein Halt vor dem Zwischenstand wird sofort wiederholt bis zur Versuchsgrenze, ohne Wanduhrzeit zu verbrauchen; unschädlich, aber nutzlos. AC-70 prüft die „geänderte Klasse-B-Datei“ nur über einen neuen `ZwischenstandAblauf` mit anderem Wert; der echte Kern folgt mit AC-B4 in simulationskern/050.
