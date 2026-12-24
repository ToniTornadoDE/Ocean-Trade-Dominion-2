# Epic: Simulationskern

> **Layer**: Foundation
> **GDD**: design/gdd/simulationskern.md
> **Architecture Module**: `src/kern/` (Simulationskern) und `src/gemeinsam/wertbaum/` (gemeinsamer Wertbaum-Kodierer)
> **Status**: Ready
> **Stories**: 79 stories created (79 Story-Dateien im Ordner, Stand 2026-12-24: 73 Complete, 5 In Review, 1 Blocked; 079 am 2026-12-24 für den neuen Einstieg angelegt; 074 bis 078 am 2026-12-22 angelegt; 073 am 2026-12-21 aus der Zeitraffer-Session angelegt; 069 bis 072 am 2026-12-20 nach ADR-0015 angelegt; die Tabelle `## Stories` führt 053 bis 056 noch nicht, und ihre Statusspalte ist älter als die Story-Dateien)

## Overview

Dieses Epic baut den Simulationskern unter `src/kern/`. Er ist headless, ganzzahlig und deterministisch, hält den gesamten Spielzustand und führt die Spielzeit über eine injizierte Uhr. Er arbeitet die Ereigniswarteschlange in fester Reihenfolge ab und nimmt jede Zustandsänderung als Kommando über den einzigen `KommandoPort` in ein zeitgestempeltes Log auf. Den anderen Systemen stellt er Snapshot, Ereignisstrom, Fork, Eingriffs-IDs mit Besitzer-Zuordnung und das Nachholen in Zeitscheiben bereit; Fachsysteme melden sich über den Modulvertrag `Fachsystem` mit `modul_registrieren` an (ADR-0005). Zum Epic gehört auch der gemeinsame Wertbaum-Kodierer unter `src/gemeinsam/wertbaum/`, dessen kanonische Kodierung Prüfsumme, Abdruck und Spielstand gemeinsam nutzen. Der Kern definiert die Ports `SpeicherPort`, `UhrPort` und `ScheibenPort`; der Spielstand und der Host füllen sie in eigenen Epics. Das System steht in `system_overrides` auf **full**, deshalb gelten hier alle acht GDD-Abschnitte und Integrationstests als Pflicht.

## Governing ADRs

| ADR | Decision Summary | Engine Risk |
|-----|------------------|-------------|
| ADR-0001: Simulationskern: Ausführung, Kommandos, Fork und Rechenrangfolge | Reines GDScript ohne Knoten hinter injizierten Ports, ein einziger Kommando-Port, feste Rechenrangfolge je Bildbudget, tiefe Zustandskopie für den Fork. Accepted (2026-12-11) mit Revisionsklausel „Messung an Prüfpunkt A“ (D5-Rechenzeit, Dauerlast, Prognose-Laufzeit). | HIGH |
| ADR-0002: Spielstand und Speicher-Port | Der Kern definiert `SpeicherPort`, der Spielstand implementiert ihn; Journal vor Wirkung, zwei Plätze, eigene IndexedDB. Deckt TR-kern-003 und TR-kern-011. | HIGH |
| ADR-0003: Host, Hauptschleife und Web-Plattform | Der Host injiziert Uhr und Scheibenbudget und erzeugt den Welt-Seed (`Crypto.generate_random_bytes`). Deckt TR-kern-015. Accepted mit Revisionsklausel „Messung an Prüfpunkt A“. | HIGH |
| ADR-0004: Regeldaten, Weltdaten und Datenformat | Kontingente und Stellschrauben stehen als Klasse-B-Werte in den Regeldaten. Deckt TR-kern-007. | HIGH |
| ADR-0005: Fachsystem-Modulvertrag | `@abstract`-Basisklasse `Fachsystem`, Registrierung über `modul_registrieren`, Ereignisarten mit Phase, Besitzer und `quelle`, Scheibengrenze `c_max_us`. | HIGH |
| ADR-0006: Prognose- und Nachweis-Pipeline | Ergebnis je Eingriff aus Kontrollverläufen über den Fork. Deckt TR-kern-006. Accepted mit Revisionsklausel „Messung an Prüfpunkt A“. | HIGH |
| ADR-0007: Darstellung: Lesesichten, Ereignisstrom, Render-on-Demand | Inhalt des Ereignisstroms einschließlich der KI-Kommandos. Deckt TR-kern-009. | HIGH |
| ADR-0008: Test- und Messinfrastruktur | gdUnit4 headless, Fakes für Uhr, Scheibenbudget, Sichtbarkeit und Speicher, Test-Seams, Golden-Run, Sonden für Scheibenzeit und Heap. | HIGH |

## GDD Requirements

| TR-ID | Requirement | ADR Coverage |
|-------|-------------|--------------|
| TR-kern-001 | Kern headless, ganzzahlig, deterministisch (Regeln 1–5, Konzept-Bedingungen 1 und 5) | ADR-0001 Entscheidung 1 ✅ |
| TR-kern-002 | Ereigniswarteschlange nach Zeit, Phase, Quelle und Nummer; PRNG je Ziehung (Regeln 6–10) | ADR-0001 Entscheidung 1; ADR-0005 §5 ✅ |
| TR-kern-003 | Kommando-Log, Journal vor Wirkung, wirkungsfreies `kommando_pruefen` (Regeln 11–14, Konzept-Bedingung 4) | ADR-0001 Entscheidung 2; ADR-0002 ✅ |
| TR-kern-004 | Eingriffs-IDs 1 bis 2^32−1, nur in Kommando, Log und Nachweis-Eintrag (Regel 15) | ADR-0001 Entscheidung 5 ✅ |
| TR-kern-005 | Besitzer und `quelle` je Stammobjekt (Regel 16) | ADR-0001 Entscheidung 1; ADR-0005 §6 ✅ |
| TR-kern-006 | Ergebnis je Eingriff allein aus Kontrollverläufen (Regeln 17–19) | ADR-0001 Entscheidung 3; ADR-0006 ✅ |
| TR-kern-007 | Kontingente `eingriffe_nachweis_max` + `investitionen_nachweis_max` ≤ 5 (Regel 18) | ADR-0001 Entscheidung 6; ADR-0004 §6 ✅ |
| TR-kern-008 | Nachholen in Zeitscheiben (Regeln 20–22) | ADR-0001 Entscheidung 3 ✅ |
| TR-kern-009 | Snapshot und Ereignisstrom mit `t_lauf` als Rechengrenze (Regeln 23–24); im Strom stehen die Ereignisse des Hauptverlaufs und die KI-Kommandos `linie_kaufen` und `region_erschliessen`, keine anderen Kommandos und nichts aus Forks (Regel 24, Nachzug 2026-12-11) | ADR-0001 Entscheidungen 1, 2; ADR-0007 §3 ✅ |
| TR-kern-010 | Fork mit Ersatz-Seed und Rangfolge der Rechenarbeit (Regel 25) | ADR-0001 Entscheidungen 3, 4 ✅ |
| TR-kern-011 | Speichern über eigene IndexedDB mit zwei Plätzen und Journal (Regel 26) | ADR-0001 Entscheidung 1; ADR-0002 ✅ |
| TR-kern-012 | Zustände Laden, Nachholen, Live, Pausiert; eine Gründung läuft im Zustand Laden und lehnt Spielerkommandos ab, nach bestätigtem Anlegen beider Plätze über Nachholen mit 0 Scheiben nach Live, ohne Speicher sofort nach Live, nach gescheitertem Anlegen bis zum Neuladen in Laden (States and Transitions, Nachzug 2026-12-11) | ADR-0001 Entscheidungen 3 und 7 ✅ |
| TR-kern-013 | Keine Scheibe über `scheiben_budget_us` + `c_max_us` | ADR-0001 Entscheidung 3; ADR-0005 §11 ✅ |
| TR-kern-014 | Begrenzte Versuche nach Abbruch eines Kontrollverlaufs (Z.398, Z.422) | ADR-0001 Entscheidung 3 ✅ |
| TR-kern-015 | Den Welt-Seed einer neuen Welt erzeugt der Host, in Tests kommt er aus der Fixture; der Kern nutzt keinen freien Zufall (Regel 26, Nachzug 2026-12-11; Einstieg Regel 4) | ADR-0001 Entscheidung 7; ADR-0003 §2 ✅ |

Abdeckung: 15 von 15 Anforderungen sind durch Accepted-ADRs gedeckt (Quelle: `docs/architecture/requirements-traceability.md`, Stand 2026-12-11).

## Untraced Requirements

Keine.

## Offene Punkte vor Stories

- **Integrationstests sind Pflicht:** Weil das System auf Stufe full steht, braucht jede Story, die Kern und Spielstand oder Kern und Host zusammenführt, Integrationstests unter `tests/integration/simulationskern/`. Das Verzeichnis ist heute leer (Gate-Check 2026-12-12, Bedenken 6).
- **Grenzwerte der Revisionsklausel fehlen:** Für die Klausel „Messung an Prüfpunkt A“ von ADR-0001 (und ADR-0006) stehen in `production/estimates/pruefpunkt-a-messliste.md` noch keine festen Grenzwerte. Ohne sie lässt sich nicht entscheiden, ob eine Messung die ADR erneut öffnet (Gate-Check 2026-12-12, Bedenken 4).

Erledigte Klarstellung: Den Platz und `zuletzt_aktiv` schreibt nur der Kern über `SpeicherPort`, auch beim Verstecken; der Host stößt das über `Kern.sichtbarkeit_setzen(false)` an und ruft `SpeicherPort` nicht selbst auf (Commit 3395718b, ADR-0001 Key Interfaces, ADR-0003 §6, Control Manifest). Damit ist Bedenken 2 des Gate-Checks vom 2026-12-12 geschlossen.

## Stories

| # | Story | Type | Status | ADR |
|---|-------|------|--------|-----|
| 001 | Wertbaum-Kodierer | Logic | Ready | ADR-0002 |
| 002 | Festkomma-Arithmetik mit Fehlerzähler | Logic | Ready | ADR-0001 |
| 003 | Zufall: `zufall_wert` und `zufall_bereich` | Logic | Ready | ADR-0001 |
| 004 | Zufall: Ziehungsindex, Wiederholung und Unabhängigkeit | Logic | Ready | ADR-0001 |
| 005 | Ports `UhrPort`, `ScheibenPort`, `SpeicherPort` | Logic | Ready | ADR-0001, ADR-0002 |
| 006 | Ports `KommandoPort`, `PrognosePort`, `LesesichtPort`, `EreignisstromPort`, `NachweisPort` und Datentypen | Logic | Ready | ADR-0001, ADR-0005 |
| 007 | `KernEinstellungen`: Bauschalter | Logic | Ready | ADR-0001 |
| 008 | Basisklasse `Fachsystem`, Systemordnung, `modul_registrieren` | Logic | Ready | ADR-0005 |
| 009 | Fakes `FakeUhr`, `FakeScheibe`, `FakeSichtbarkeit` | Logic | Ready | ADR-0008 |
| 010 | `FakeSpeicher` mit Fehlermodi | Logic | Ready | ADR-0008 |
| 011 | Testsysteme und KI-Stub | Logic | Ready | ADR-0005 |
| 012 | Standardszenario `SZ` als Fixture | Config/Data | Ready | ADR-0008 |
| 013 | Kern-Gerüst, Spielzeit und Zielzeit | Logic | Ready | ADR-0001 |
| 014 | Prüfsumme des Simulationszustands | Logic | Ready | ADR-0001 |
| 015 | Besitzer, `quelle` und Eingriffs-ID | Logic | Complete | ADR-0001 |
| 016 | Ereignisschlüssel und Warteschlange | Logic | Ready | ADR-0001 |
| 017 | Terminkalender-Lauf und Sekundengrenze | Logic | Ready | ADR-0001 |
| 018 | Kommando-Log, wirkungsfreie Prüfung und Annahme | Logic | Ready | ADR-0001 |
| 019 | Zustandsmaschine und Annahme nach Zustand | Logic | Ready | ADR-0001 |
| 020 | Uhr-Plausibilität und Rückfrage | Logic | Ready | ADR-0001 |
| 021 | Architektur-Scan des Kern-Quelltexts | Logic | Ready | ADR-0008 |
| 022 | Planungsformeln der Klasse B | Logic | Ready | ADR-0001 |
| 023 | Nachholen in Zeitscheiben | Integration | Ready | ADR-0001 |
| 024 | Ereignisstrom, Puffer und Überspringen | Integration | Ready | ADR-0007 |
| 025 | Snapshot und `t_lauf` als Rechengrenze | Integration | Ready | ADR-0007 |
| 026 | Fork als tiefe Zustandskopie | Integration | Ready | ADR-0001 |
| 027 | Journal vor Wirkung | Integration | Ready | ADR-0002 |
| 028 | Journal-Frist und „Sichern hängt“ | Integration | Ready | ADR-0002, ADR-0003 |
| 029 | Laden, Platzwahl und Schreibfehler | Integration | Ready | ADR-0002 |
| 030 | Wiedergabe aus Platz und Journal | Integration | Ready | ADR-0002 |
| 031 | Zweite Instanz und Generation | Integration | Ready | ADR-0002 |
| 032 | Laden scheitert ganz und Klasse-B-Änderung | Integration | Ready | ADR-0002, ADR-0004 |
| 033 | Kontrollverlauf nach Regel 17 | Integration | Ready | ADR-0001, ADR-0006 |
| 034 | Stabile Kennungen im Kontrollverlauf | Integration | Ready | ADR-0001, ADR-0005 |
| 035 | Kontingente, Ergebnis je Eingriff und Rest | Integration | Ready | ADR-0001, ADR-0004 |
| 036 | Zwischenstände, Verdrängung und begrenzte Versuche | Integration | Ready | ADR-0001 |
| 037 | Besuch und Fenster | Integration | Ready | ADR-0001, ADR-0006 |
| 038 | Hauptwert sichern und Marke `zwischenstand_hier` | Integration | Ready | ADR-0001, ADR-0006 |
| 039 | Rangfolge der Rechenarbeit in Live | Integration | Ready | ADR-0001 |
| 040 | Nachweis-Vorlauf und Fensterende bei langer Abwesenheit | Integration | Ready | ADR-0001 |
| 041 | Geänderte Regeldaten beim Laden | Integration | Ready | ADR-0004, ADR-0001 |
| 042 | Gründung einer neuen Welt (`welt_gruenden`) | Integration | Ready | ADR-0001, ADR-0002 |
| 043 | Golden-Run in Chrome, Safari und headless | Integration | Complete | ADR-0008, ADR-0003 |
| 044 | Messung Nachholen und Scheibenzeit am Referenzgerät | Integration | Complete | ADR-0008, ADR-0001 |
| 045 | Messung Journal-Haltbarkeit und Kontrollverlauf-Bauart | Integration | Complete | ADR-0001, ADR-0002 |
| 046 | `Kern.fehler_melden` als einzige Meldestelle für Fehlaufrufe | Logic | Ready | ADR-0005 |
| 047 | Kosten je Ereignisart im Messbau | Logic | Ready | ADR-0005, ADR-0008 |
| 048 | Sicherungs-Seam in `Nachholen` | Integration | Ready | ADR-0001, ADR-0003, ADR-0002 |
| 049 | Kern-Zusammenführung Laden: Laden, Journal-Wiedergabe und Nachholen in `kern.gd` | Integration | Ready | ADR-0002, ADR-0001 |
| 050 | Kern-Zusammenführung Fork, Ereignisstrom und Kostensonde | Integration | Ready | ADR-0001, ADR-0007, ADR-0008 |
| 051 | Kern-Zusammenführung Gründung, `JournalWeg` und `JournalFrist` | Integration | Ready | ADR-0001, ADR-0002, ADR-0003 |
| 052 | Kern-Zusammenführung Besuch, Fenster, Zwischenstände | Integration | Ready | ADR-0001, ADR-0002, ADR-0003 |
| 057 | [`LesesichtRegister` befüllen](story-057-lesesicht-register-befuellen.md) | Logic | Complete | ADR-0005 |
| 058 | [Folgeplan nach Kommandos und über Systemgrenzen einreihen](story-058-folgeplan-nach-kommandos-und-ueber-systemgrenzen.md) | Logic | Complete | ADR-0005, ADR-0001 |
| 059 | [Architektur-Scan ADR-0005 §8 über alle Fachsysteme](story-059-architektur-scan-paragraf-8-alle-systeme.md) | Logic | Complete | ADR-0005 |
| 060 | [Fork-Kopie von Ereignisse mit FrachtApi verdrahten](story-060-fork-kopie-ereignisse-mit-frachtapi.md) | Integration | Complete | ADR-0005 |
| 061 | [Gründung und Fork erfassen den ersten Fehlertyp](story-061-erster-fehlertyp-bei-gruendung-und-fork.md) | Logic | Complete | ADR-0005 |
| 062 | [Log-Lesesicht mit Nutzdaten und Besuchsgrenze](story-062-log-lesesicht-nutzdaten-und-besuchsgrenze.md) | Logic | Complete | ADR-0005 |
| 063 | [Geplante Zeit eines verschobenen Eintrags festhalten (Spike)](story-063-geplante-zeit-verschobener-eintraege.md) | Logic | Complete | ADR-0005, ADR-0001 |
| 064 | [Kern-Diagnose `folgeplan_verlegung_verworfen`](story-064-diagnose-folgeplan-verlegung-verworfen.md) | Logic | Complete | ADR-0005 |
| 065 | [Ein Laden mit Öffnen stellt den Besuch fest und öffnet das Fenster](story-065-laden-mit-oeffnen-stellt-besuch-fest.md) | Logic | Complete | ADR-0001, ADR-0005 |
| 066 | [Determinismus durch den echten Kern: Live, Nachholen, Laden und Fork](story-066-determinismus-durch-den-echten-kern.md) | Integration | Complete | ADR-0001, ADR-0008, ADR-0005 |
| 067 | [Laden baut das Nachweis-Fenster wieder auf, und ein Öffnen beendet es an der Zielzeit](story-067-laden-baut-nachweis-fenster-wieder-auf.md) | Integration | Complete | ADR-0001, ADR-0002 |
| 068 | [Ein `KernFork` wird freigegeben, sobald niemand ihn mehr hält](story-068-kernfork-ohne-referenzzyklus.md) | Logic | Complete | ADR-0006, ADR-0005 |
| 069 | [Port-Erweiterung Nachweis: `sichten`, `kontrolle_gestartet`, `besuch_begonnen` und `Wirkung.alter_wert`](story-069-port-erweiterung-nachweis.md) | Logic | Complete | ADR-0015, ADR-0001, ADR-0005 |
| 070 | [Die Fachsysteme setzen `Wirkung.alter_wert`, und kein Eingriff bucht Erlös](story-070-alter-wert-in-den-fachsystemen.md) | Integration | Complete | ADR-0015, ADR-0005 |
| 071 | [Kontrollverwaltung im Platz und Zwischenstand-Datensätze](story-071-verwaltung-im-platz-und-zwischenstand-datensaetze.md) | Integration | Complete | ADR-0015, ADR-0002, ADR-0001 |
| 072 | [Ein Kontrollversuch zählt erst mit bestätigter Marke](story-072-versuch-bestaetigt-zaehlen.md) | Logic | Complete | ADR-0015, ADR-0006, ADR-0001 |
| 073 | [`Snapshot.sicht` für die Darstellung](story-073-snapshot-sicht.md) | Integration | Complete | ADR-0007, ADR-0005 |
| 074 | [Zwischenstand und Fenster für Eingriffe aus der Oberfläche](story-074-zwischenstand-bei-spaeter-journal-antwort.md) | Integration | In Review | ADR-0001, ADR-0006 |
| 075 | [Der Kontrollverlauf aus dem geladenen Datensatz rechnet mit eigenen Systemen](story-075-kontrollverlauf-eigene-systeme.md) | Integration | In Review | ADR-0015, ADR-0005, ADR-0001 |
| 076 | [Ein langes Bild zählt höchstens 100 ms auf die Speicherfristen](story-076-frist-bei-langen-bildern.md) | Integration | In Review | ADR-0003 |
| 077 | [Offene Ereignisse der Sekunde laufen vor der Vergabe des Log-Index](story-077-log-index-bei-offenen-ereignissen.md) | Integration | In Review | ADR-0001, ADR-0002 |
| 078 | [Nachholen auf langsamen Geräten braucht weniger Bilder](story-078-nachholen-langsame-geraete.md) | Integration | In Review | ADR-0003 |
| 079 | [Vorlauf der Gründung vor Live](story-079-vorlauf-der-gruendung.md) | Integration | Blocked | ADR-0001 |

Von den 62 Stories haben 60 die Schätzung S (bis 4 h; 052 oberer Rand), die Stories 057 und 062 haben die Schätzung M (etwa 1 Tag). Die Stories 043 bis 045 enthalten Handzeit am iPhone, die in der Schätzung nicht steckt.

## Definition of Done

- Every story implemented, reviewed and closed with `/story-done`
- Every acceptance criterion of design/gdd/simulationskern.md verified
- Logic and Integration stories have passing tests in the test root (`tests/unit/simulationskern/`, `tests/integration/simulationskern/`)
- Integrationstests unter `tests/integration/simulationskern/` liegen vor und laufen grün, weil das System auf Stufe full steht
- Visual/Feel and UI stories have retained screenshots in `production/qa/evidence/`
  (a lead sign-off too for Visual/Feel)
