# Epic: Prognose

> **Layer**: Feature
> **GDD**: design/gdd/prognose.md
> **Architecture Module**: `src/systeme/prognose/` (Feature-Fachsystem Prognose)
> **Status**: Ready
> **Stories**: 24 stories (21 Complete, 2 In Progress, 1 Ready; Stand 2026-12-22), angelegt 2026-12-19 mit `/create-stories` (Review lean, Manifest 2026-12-16); 022 am 2026-12-20 aus dem Befund zu simulationskern/068 AC-2
> **Control Manifest**: Version 2026-12-12
> **Governing ADRs**: ADR-0001, ADR-0003, ADR-0004, ADR-0005, ADR-0006, ADR-0008
> **Engine Risk**: HIGH (alle governing ADRs HIGH; Godot 4.7.2, Knowledge Risk HIGH laut `docs/engine-reference/godot/VERSION.md`)
> **Requirements covered by Accepted ADRs**: 14 / 14

## Overview

Dieses Epic baut unter `src/systeme/prognose/` das Fachsystem, das jede angebotene Maßnahme vor dem Bestätigen in abgezweigten Kopien der Welt bis zu 48 Stunden vorausrechnet. Ein Lauf legt vom selben Stand einen Basis-Fork und je Kandidat einen Kandidaten-Fork mit Ersatz-Seed an; die Forks rechnen reihum Messpunkt für Messpunkt, nur in Live und nur im vom Kern zugeteilten Budget. Gemessen wird das Betriebsergebnis aus der Lesesicht von Wirtschaft; die Lesesichten liefern Richtung, Stufe, „lohnt ab“ und den Laufzustand, keine Zahl. Nach Annahme einer Maßnahme mit eigenem Nachweis rechnen die Forks bis 48 h weiter und legen das Ergebnis je Eingriffs-ID unter `prognose` in den Verwaltungsdaten ab, außerhalb der Prüfsumme; der Nachweis liest diese Ablage. Die Prognose wirkt nie nach außen: Log, Journal, Ereignisstrom und Hauptverlauf bleiben unverändert. Die Messing-Strichelung baut das Presentation-Epic der Karte. Das System steht in `system_overrides` auf `full`.

## Governing ADRs

| ADR | Decision Summary | Engine Risk |
|-----|------------------|-------------|
| ADR-0001: Simulationskern: Ausführung, Kommandos, Fork und Rechenrangfolge | Ereigniswarteschlange, Ganzzahl-Pflicht, Kommando-Log mit Eingriffs-IDs, Fork und Kontrollverläufe im Kern. Accepted mit Revisionsklausel „Messung an Prüfpunkt A“. Deckt TR-prognose-002, -006, -007 und -009. | HIGH |
| ADR-0003: Host, Hauptschleife und Web-Plattform | Hauptschleife, Uhr, Scheibenbudget und Web-Verhalten; Host-Eingänge wie Wanduhr und Build-Kennung. Accepted mit Revisionsklausel „Messung an Prüfpunkt A“. Deckt TR-prognose-008. | HIGH |
| ADR-0004: Regeldaten, Weltdaten und Datenformat | Regeldaten Klasse A und Stellschrauben Klasse B, Ladeprüfung mit Kreuzprüfungen, eigener Zahlenparser statt JSON-Zahlen. Deckt TR-prognose-014. | HIGH (JSON-Verhalten; MEDIUM für den Rest) |
| ADR-0005: Fachsystem-Modulvertrag | `@abstract`-Basisklasse `Fachsystem`, Registrierung, Zustandsabschnitt, Kommandoprüfung und -anwendung, Lesesichten, synchrone Fachaufrufe, Besitzer und `quelle`. Deckt TR-prognose-001, -002, -004, -010 und -013. | HIGH |
| ADR-0006: Prognose- und Nachweis-Pipeline (Kontrollverläufe) | Forks der Prognose, Kontrollverläufe des Nachweises, Aufträge, Verdrängung und Ablagen in den Verwaltungsdaten. Accepted mit Revisionsklausel „Messung an Prüfpunkt A“. Deckt TR-prognose-001, -002, -003, -005, -006, -007, -010 und -011. | HIGH |
| ADR-0008: Test- und Messinfrastruktur | gdUnit4 headless, Fakes, Fließkomma-Scan, Test-Seams, Golden-Run und Sonden. Deckt TR-prognose-012. | HIGH |

## GDD Requirements

| TR-ID | Requirement | ADR Coverage |
|-------|-------------|--------------|
| TR-prognose-001 | Ein Lauf legt vom selben Stand einen Basis-Fork und je Kandidat einen Kandidaten-Fork an (n ≤ 3 → 4 Forks); das Kandidatenkommando wirkt im Fork in der Startsekunde als Prognose-Kommando über die Fork-Schnittstelle (Z.43; Kern Z.58, Z.82). | ADR-0006 §2 (Z.95); ADR-0005 §7 (Z.177) ✅ |
| TR-prognose-002 | Fork mit Ersatz-Seed: `prognose_seed` aus `zufall_wert(welt_seed, start_s, ART_PROGNOSE_SEED = 65535, log_laenge)` als reine Funktion, ohne Änderung von Zufallsindex oder Fehlerzähler; alle Forks eines Laufs teilen den Seed (Z.44, Formel Z.114–131; Kern Z.82; AC-8 bis AC-10 Z.476–478). | ADR-0005 §5 (Z.155); ADR-0001 E4; ADR-0006 Z.158 ✅ |
| TR-prognose-003 | Forks rechnen reihum Messpunkt für Messpunkt (3 600 / 14 400 / 43 200 / 86 400 / 172 800 s); kein Fork erreicht Messpunkt j+1, solange ein anderer j nicht erreicht hat (Z.49, AC-19 Z.490). Der Scheduler muss Forks also auf Zielzeit-Barrieren anhalten können. | ADR-0006 §2 (Z.95) ✅ |
| TR-prognose-004 | Messwert ist das Betriebsergebnis aus der Lesesicht von Wirtschaft im Fork (`wert_kumuliert`), gelesen nach allen Ereignissen der Messsekunde (Z.48, Z.104, AC-15 Z.486). | ADR-0005 §7 (Z.194) ✅ |
| TR-prognose-005 | Höchstens ein sichtbarer Lauf; Verwerfen beim Wechsel oder Schließen der Oberfläche, bei Pausiert und beim Rückfall von Live nach Nachholen wegen Rückstand, jeweils mit allen Abschlüssen (diese enden als „Abgelegt unvollständig“). Nach einem Rückfall bei offener Oberfläche bleiben die Kandidaten erhalten, und der Lauf geht nach Wartet (Z.42, Z.56, Z.84–85, Z.95, Z.329, AC-28 Z.505). | ADR-0006 §2 (Wartet nach Rückfall, Verwerfen beim Schließen) ✅ |
| TR-prognose-006 | Abschluss: Nach Annahme einer Maßnahme mit eigenem Nachweis rechnen Kandidaten- und Basis-Fork bis 48 h weiter; höchstens `abschluesse_max` = 3 gleichzeitig, Überlauf beendet den ältesten. Gleichzeitig bis zu 4 + 2 · 3 = 10 Zustandskopien (Z.61, Edge Cases Z.327, OQ 14 Z.597). | ADR-0006 §2 (Z.96), §4 (Z.134–135); ADR-0001 E4 (Z.202) ✅ |
| TR-prognose-007 | Scheduling: Die Prognose rechnet nur in Live im vom Kern zugeteilten Budget, nach den Live-Ereignissen; intern zuerst Abschlüsse (älteste Eingriffs-ID zuerst), dann der sichtbare Lauf. Bis zur Erstanzeige des sichtbaren Laufs bekommt sie das ganze Restbudget; danach erhalten offene Kontrollaufträge mindestens `kontroll_anteil_min` (Klasse B, vorläufig 25 %) des Restbudgets (Z.57, Z.93, AC-29 Z.506, AC-52 Z.554; Kern Regel 25). Die Scheduler-Schnittstelle ist durch ADR-0006 Abschnitt 1 beantwortet (OQ 8 Z.591). | ADR-0001 E3 (Z.148–153); ADR-0006 §1 ✅ |
| TR-prognose-008 | Zeitbudget sichtbarer Lauf (4 Forks): erste Stufe < `prognose_erstanzeige_us` 100 ms (nur mit Spike-Werten erreichbar: 83 ms Wand; Platzhalter 0,40 s Wand); fertig nach ≤ 15,5 s Wand (Platzhalter, 8,04 s CPU) bzw. 3,2 s Wand (Spike); „wird gerechnet“ erst ab 150 ms; Abschluss je ≤ 7,7 s; Live verliert keinen Frame (Z.52, Z.282–285, AC-47 Z.543). | ADR-0003 ✅ |
| TR-prognose-009 | Liefert eine Oberfläche Kandidaten außerhalb von Live (Laden, Nachholen), startet kein Fork; Zustand Wartet, Start beim Wechsel auf Live mit dessen Startsekunde (Z.80–81, AC-30 Z.507). Der Kern muss Zustandswechsel signalisieren. | ADR-0001 E3, Key Interfaces Z.263 (`kern_status()`) ✅ |
| TR-prognose-010 | Ablage je Eingriffs-ID unter Schlüssel `prognose` mit eigener Version in den Verwaltungsdaten, außerhalb der Prüfsumme; `ablage_max` 256 × 89 Byte binär (≈ 22,8 KB; als Text ≈ 80 KB), Überlaufregel fest (Z.62–70, Formel Z.287–302, AC-36/37 Z.516–517). | ADR-0006 §2 (Z.95), Guidelines Z.157; ADR-0005 Z.419 ✅ |
| TR-prognose-011 | Nach dem Laden gibt es weder Lauf noch Abschluss; vorher laufende Abschlüsse sind „unvollständig“ (Z.72, AC-38 Z.518). Forks werden nie persistiert. | ADR-0006 §2 (Z.98), Alternative 3 ✅ |
| TR-prognose-012 | Keine Wirkung nach außen: Log, Journal, Ereignisstrom, ID-Zähler, E und P des Hauptverlaufs unverändert, auch wenn E im Fork steigt (Z.72, AC-39 Z.519; Kern AC-34). | ADR-0008 ✅ |
| TR-prognose-013 | Lesesichten: Stufe, „lohnt ab“, Laufzustand je Kandidat für die Oberflächen; stehende Strichelung je Eingriff nach `strich_m` für die Karte (Z.71, Z.102–107, AC-26 Z.500, AC-51 Z.553). | ADR-0005 §3 (Z.112), §7 (Z.190) ✅ |
| TR-prognose-014 | Alle Stellschrauben der Prognose sind Klasse B (Z.368). Ladeprüfung gemeinsam mit Klasse A: Schwellen streng steigend, `messpunkte_s` 2 bis 5 Punkte, letzter = `horizont_s` = `fenster_max_s`, `abschluesse_max` 1–6 und ≥ `eingriffe_nachweis_max` (INV-3), je Messpunkt ein Sprachschlüssel, `vorlauf_s` aus Ereignisse > `horizont_s` (INV-2). Verletzt die aktive Klasse-B-Datei eine Bedingung, wird sie ganz abgelehnt und die Vorgaben gelten; verletzen schon Vorgaben oder Klasse A sie, startet das Spiel nicht (Z.394, AC-23 Z.497, AC-50 Z.549; ADR-0004 Abschnitte 5 und 6). | ADR-0004 ✅ |

Abdeckung: 14 von 14 aktiven Anforderungen dieses Epics sind durch Accepted-ADRs gedeckt (Quelle: `docs/architecture/requirements-traceability.md`, Stand 2026-12-11; Anforderungstexte aus `docs/architecture/tr-registry.yaml`).

## Untraced Requirements

Keine.

## Offene Punkte vor Stories

- **Prognose OQ-1** (Frist „vor den Epics“): Der Kern-Nachzug ist erledigt (Kern Regel 25, `ART_PROGNOSE_SEED` = 65535 bestätigt am 2026-11-21). Offen ist der Testvektor für `prognose_seed`; bis dahin prüft AC-8 nur Beziehungen. Zuständig: Nutzer und Simulationskern.
- **Prognose OQ-11** (Frist „vor den Epics“): `audio-director` bestätigt, dass die Prognose keine Töne hat. Nicht als erledigt markiert.
- **Prognose OQ-7** (Frist „vor den Stories“): Wirtschaft und Abrechnung liefert einen Testvektor für den anteiligen Betrieb einer Periode über einen Messpunkt (für AC-49) und nennt `wert_kumuliert` in der Lesesicht.
- Die Freigabe des Nutzers vom 2026-12-14, die Feature-Epics vor der Presentation-Schicht anzulegen, gilt; die Punkte sperren das Epic nicht, gehören aber vor die betroffenen Stories.

## Stories

| # | Story | Type | Status | ADR |
|---|-------|------|--------|-----|
| 001 | Modulhülle, PrognosePort und Fork-Leser | Integration | Complete | ADR-0006, ADR-0005, ADR-0001 |
| 002 | Stellschrauben der Klasse B und Ladeprüfung | Logic | Complete | ADR-0004 |
| 003 | prognose_seed nach der GDD-Formel | Logic | Complete | ADR-0005, ADR-0001, ADR-0006 |
| 004 | Formeln erl, be, delta und basis_m | Logic | Complete | ADR-0005, ADR-0001 |
| 005 | Formel stufe | Logic | Complete | ADR-0005, ADR-0001 |
| 006 | lohnt_ab und Lesesicht je Kandidat | Logic | Complete | ADR-0005, ADR-0006 |
| 007 | Kandidaten annehmen und filtern | Logic | Complete | ADR-0006 |
| 008 | Forks eines Laufs anlegen | Logic | Complete | ADR-0006, ADR-0005, ADR-0001 |
| 009 | Lauf-Rechner reihum über die Messpunkte | Logic | Complete | ADR-0006 |
| 010 | Wartet außerhalb von Live und Rückfall nach Nachholen | Logic | Complete | ADR-0006, ADR-0001 |
| 011 | Neustart, Verwerfen und Anforderungsnummer | Logic | Complete | ADR-0006 |
| 012 | Budget und Rangfolge im Planer | Logic | Complete | ADR-0006, ADR-0001 |
| 013 | Abschluss beim Bestätigen | Integration | Complete | ADR-0006 |
| 014 | Abschlüsse begrenzen und verwerfen | Logic | Complete | ADR-0006 |
| 015 | Ablage – Inhalt, Überlauf und Größe | Logic | Complete | ADR-0006, ADR-0005 |
| 016 | Ablage im Spielstand sichern und laden | Integration | Complete | ADR-0006, ADR-0002 |
| 017 | Stehende Strichelung (strich_m) | Logic | Complete | ADR-0005, ADR-0006 |
| 018 | Gleiche Forks und ungültiger Messpunkt | Logic | Complete | ADR-0006 |
| 019 | Determinismus und keine Wirkung nach außen | Integration | Complete | ADR-0008, ADR-0006 |
| 020 | Messwert im echten Fork | Integration | Complete | ADR-0005, ADR-0006 |
| 021 | Messung an Prüfpunkt A | Integration | Ready | ADR-0003, ADR-0008, ADR-0006 |
| 022 | Die Forks eines Laufs werden nach `lauf_verwerfen` und nach dem Abschluss frei | Integration | Complete | ADR-0006, ADR-0005 |
| 023 | Der Host verdrahtet die Prognose mit dem Nachweis | Integration | In Progress | ADR-0006, ADR-0005 |
| 024 | Der Host liefert die Quelle der stehenden Strichelung | Integration | In Progress | ADR-0006, ADR-0005 |

Nicht in diesem Epic: GDD AC-42 und AC-43 (UI, Prognose-Zeile) gehören zum Presentation-Epic der Entscheidungs-Oberfläche, AC-44 und der Darstellungsteil von AC-45 (Visual) zum Presentation-Epic Karte und Netzdarstellung; beide Epics sind noch nicht angelegt. Der offene Teil von einstieg/006 AC-1 (Fork-Verdrahtung über `HostBrennpunkte.fuer_fork`) liegt in Story 001.

## Definition of Done

- Every story implemented, reviewed and closed with `/story-done`
- Every acceptance criterion of design/gdd/prognose.md verified; criteria that only concern the display are verified together with the Presentation epic that owns the screen (`/create-stories` assigns them)
- Logic and Integration stories have passing tests in `tests/unit/prognose/` and `tests/integration/prognose/`
- Visual/Feel and UI stories have retained screenshots in `production/qa/evidence/`
  (a lead sign-off too for Visual/Feel)
