# Story 033: Kontrollverlauf nach Regel 17

> **Epic**: Simulationskern
> **Status**: Complete
> **Layer**: Foundation
> **Type**: Integration
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-13

## Context

**GDD**: `design/gdd/simulationskern.md` (Regeln 17 und 19)
**Requirement**: `TR-kern-006`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Das Ergebnis eines Eingriffs ist die Differenz eines Werts zwischen Hauptverlauf und einem Kontrollverlauf, der genau diesen Eingriff weglässt, mit gleichem Seed. Der Kern spielt den Kontrollverlauf selbst ab: KI-Kommandos entstehen neu und reagieren auf das Fehlen des Eingriffs, Spielerkommandos kommen aus dem Log; in jeder Sekunde laufen zuerst die KI-Kommandos, dann die Spielerkommandos in Log-Reihenfolge.

**ADR Governing Implementation**: ADR-0001: Simulationskern: Ausführung, Kommandos, Fork und Rechenrangfolge (Entscheidung 3 und 4); ADR-0006: Prognose- und Nachweis-Pipeline (§3)
**ADR Decision Summary**: Kontrollverläufe laufen aus einem Fork ab Zwischenstand und rechnen mit dem Welt-Seed; der Kern setzt die `HaltMarke` und ruft `NachweisPort.kontrolle_am_halt`. Ein Fork ruft den Nachweis nie selbst.
**ADR Version**: 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Keine Post-Cutoff-API. **Befund K1:** Die geloggten Spielerkommandos tragen die Art als Namen; der Kontrollverlauf liest sie so.

**Control Manifest Rules (this layer)**:
- Required: Kontrollverläufe ziehen mit dem Welt-Seed; sie laufen nacheinander, der älteste zuerst
- Required: Der Kontrollverlauf zählt eigene Log-Indizes: erst KI-Kommandos, dann Spielerkommandos
- Forbidden: Kontrollverläufe parallel rechnen; ein Fork ruft den `NachweisPort`

---

## Acceptance Criteria

*Aus `design/gdd/simulationskern.md`:*

- [x] **AC-35** GIVEN Eingriff X, ein KI-Stub, der auf X reagiert, und ein geloggtes Kommando, das ohne X ungültig ist, WHEN der Kontrollverlauf vom Zwischenstand bis zum Fensterende nach Regel 17 rechnet, THEN weichen seine KI-Kommandos vom Log ab, das Kommando wird abgelehnt, E bleibt unverändert, und das Ergebnis ist Haupt minus Kontrolle.
- [x] **AC-36** GIVEN Sekunde t mit neu berechneten KI-Kommandos und einem geloggten Spielerkommando, WHEN ein Kontrollverlauf t rechnet, THEN laufen die KI-Kommandos zuerst und das Spielerkommando danach, unabhängig von der Anzahl der KI-Kommandos.

---

## Implementation Notes

- Ein im Kontrollverlauf ungültiges geloggtes Kommando wird dort abgelehnt, E bleibt gleich, die Wirkung fließt in das Ergebnis ein.
- Der Test legt `NachweisPort` als konkreten Test-Nachweis an (kein `mock()` auf der Basisklasse) und prüft, dass `kontrolle_am_halt` mit dem Register des Forks aufgerufen wird.
- Der Zwischenstand selbst entsteht in Story 038; hier genügt ein Fork vom Hauptverlauf zu einem festen Zeitpunkt.

---

## Out of Scope

- Story 034: stabile Kennungen im Kontrollverlauf
- Story 035: Kontingente, Rest
- Story 036: Versuche und Abbruch

---

## Files

- `src/kern/kontrollverlauf.gd`
- `tests/support/testsysteme/test_nachweis.gd`
- `tests/integration/simulationskern/simulationskern_kontrollverlauf_test.gd`
- `src/kern/kern_fork.gd` (additiv: `bis_vor_kommandos`, `bis_halt`)
- `tests/support/testsysteme/ki_stub.gd` (additiv: `port_setzen`)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/simulationskern/simulationskern_kontrollverlauf_test.gd` — must exist and pass

**Status**: [x] Created, 6 Tests grün (Suite `bash tools/ci/run-tests.sh` Exit 0, 1217 Tests)

---

## Dependencies

- Depends on: `story-011-testsysteme-und-ki-stub.md`, `story-018-kommando-log-und-annahme.md`, `story-026-fork-tiefe-kopie.md`
- Unlocks: `story-034-kennungen-im-kontrollverlauf.md`, `story-035-kontingente-ergebnis-und-rest.md`, `story-036-zwischenstaende-und-versuche.md`, `story-037-besuch-und-fenster.md`, `story-039-rangfolge-der-rechenarbeit.md`

---

## Completion Notes

**Completed**: 2026-12-13
**Criteria**: 2/2 AC belegt (AC-35, AC-36), dazu Tests zu Halt-Aufruf, Form (b), Halt vor Zwischenstand, Verlauf ohne alle Eingriffe.
**Evidence**: `tests/integration/simulationskern/simulationskern_kontrollverlauf_test.gd`; Suite Exit 0.
**Review**: Selbstprüfung der Kernphasen von /code-review (kein unabhängiger Reviewer): keine BLOCKING-Befunde.

**Entscheidungen**
- `Kontrollverlauf` (Kern) nimmt den fertigen `KernFork` am Zwischenstand; erster Hauptlog-Index = `fork.log_groesse()`. Übernommen werden Spielerkommandos (Besitzer 1) ohne den weggelassenen Eingriff; `ohne_eingriff` 0 lässt jedes Kommando mit Eingriffs-ID weg. KI-Kommandos des Hauptlogs werden übersprungen.
- Reihenfolge je Sekunde: `KernFork.bis_vor_kommandos(t)` (alles vor Phase 255 von t), dann `kommando_senden` der Spielerkommandos, am Ende `bis_halt()` (rechnet Phase 255 der Haltsekunde, die `bis` wegen `am_halt` auslassen würde).
- `kommando_am_halt` ruft der Kontrollverlauf, nie der Fork. Form (b): nur Hauptlog-Indizes unter `vor_log_index`.
- KI-Verdrahtung: Die KI-Kopie im Fork sendet sonst an den Port des Hauptverlaufs. Test verdrahtet per `KiStub.port_setzen(fork.kommandos)`.

**Offene Punkte**
- ADR/GDD sagen nicht, wie echte KI-Systeme im Fork auf `fork.kommandos` verdrahtet werden (Hook in `Fachsystem`/`KernFork.erzeugen` fehlt); der Planer (Story 036/038) muss das lösen.
- Eingriffs-ID und neue Stammobjekt-IDs späterer Kommandos vergibt der Fork neu: Story 034.
- `Kern`/`Planer` ruft `Kontrollverlauf` noch nicht (Story 036/038).

## Review 2026-12-13 (lead-programmer, unabhängig)

**code-review**: APPROVED WITH SUGGESTIONS. **story-done**: COMPLETE WITH NOTES, Status bleibt Complete. Workflow `full` für simulationskern; GDD Regel 17, ADR-0001 Entscheidung 3 und 4 gegen Code gelesen.
- AC-35 und AC-36 sind durch Tests belegt (`test_ac35_...`, `test_ac36_...` mit 1, 2 und 5 KI-Kommandos). Der Fork ruft den Nachweis nie; `Kontrollverlauf.rechnen` ruft `kontrolle_am_halt` einmal (Test).
- ADR-Abweichung (ADVISORY): Der Hook `Fachsystem.fork_verdrahten` (aus 036) ist ein achter Hook; ADR-0005 nennt "genau sieben". Nachtrag "Freigabe offen" in `docs/architecture/adr-0005-fachsystem-modulvertrag.md` geschrieben.
- ADVISORY: `kontrollverlauf.gd` `rechnen` gibt bei `halt.t_s < t_z` still false zurück; der Planer (037/038) muss das als Fehler behandeln. Offen, nicht in dieser Story.
- ADVISORY: Das Ergebnis "Haupt minus Kontrolle" wird nur im Test gebildet; der Kern bildet keine Differenz (gehört dem Nachweis, ADR-0006).

## Nachtrag 2026-12-22: mehrere Befehle einer Sekunde

**Befund** (Prüfung zu Story 077 und liniennetz/010): Der Kontrollverlauf prüfte ein geloggtes Spielerkommando mit `KernFork.bis_vor_kommandos(t)` vor Phase 255 seiner Sekunde. Er sah deshalb weder die Wirkung eines früheren Spielerkommandos noch die eines KI-Kommandos derselben Sekunde. Hing die Gültigkeit davon ab, lehnte er ein Kommando ab, das im Hauptverlauf gilt, und der Vergleichswert wurde falsch. Mit dem Dienst vor c841c909 wich er ebenso ab.

**Grund für die alte Fassung** (Completion Notes oben): KI-Kommandos kommen in ihrer Sekunde zuerst, und die Halt-Sekunde muss fertig rechnen, obwohl `KernFork.bis` am Halt nichts mehr tut. Beides gilt weiter.

**Behebung:** `KernFork.bis_mit_kommandos(t)` ersetzt `bis_vor_kommandos` und rechnet die Sekunde samt eingereihten Kommandos zu Ende, auch in der Halt-Sekunde. Danach prüft der Fork das nächste Kommando wie der Hauptverlauf (GDD Regeln 13 und 17, AC-21). Keine neue Regel.

**Belege:** `tests/integration/simulationskern/simulationskern_befehle_einer_sekunde_test.gd`: live, Neuladen und Kontrollverlauf mit gleicher Prüfsumme, Halt in und nach der Sekunde, KI-Kommando in der Sekunde, weggelassener erster oder zweiter Eingriff, Halt vor dem zweiten Eingriff (Form b). Mit dem alten Code sind sechs der 14 Fälle rot.

**Regression** (2026-12-22, Stand 21e77f12 plus Behebung, headless): 5953 von 5953 Fällen grün, darunter Integration und Unit von simulationskern, nachweis, prognose, spielstand, host und liniennetz. `test_ac51_nachholen_48h_echter_kern_unter_budget_mit_tempo_ueber_eins` einzeln, je dreimal: mit Behebung 0,61 bis 1,25 s, ohne 0,58 bis 1,23 s (Grenze 2 s). Desktop-Hinweis, keine Gerätemessung.
