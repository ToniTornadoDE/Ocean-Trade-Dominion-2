# Epic: Nachweis

> **Layer**: Feature
> **GDD**: design/gdd/nachweis.md
> **Architecture Module**: `src/systeme/nachweis/` (Feature-Fachsystem Nachweis)
> **Status**: Ready
> **Stories**: 29 angelegt (story-001 Complete, 2026-12-19 durch technical-director nach ADR-0013; story-002 bis story-029 am 2026-12-20 mit `/create-stories nachweis`, Review lean). Stand 2026-12-20 nach ADR-0015: 27 Complete (001 bis 022, 024, 026 bis 029), 2 Ready, 0 Blocked; 007, 016, 017, 018, 019 und 023 sind entblockt, ihre Abhängigkeiten auf die neuen Stories simulationskern/069 bis 072, spielstand/049 und host/028 stehen in den Story-Dateien
> **Control Manifest**: Version 2026-12-12
> **Governing ADRs**: ADR-0001, ADR-0002, ADR-0003, ADR-0004, ADR-0005, ADR-0006, ADR-0007, ADR-0008, ADR-0013
> **Engine Risk**: HIGH (alle governing ADRs HIGH; Godot 4.7.2, Knowledge Risk HIGH laut `docs/engine-reference/godot/VERSION.md`)
> **Requirements covered by Accepted ADRs**: 17 / 17

## Overview

Dieses Epic baut unter `src/systeme/nachweis/` das Fachsystem, das nach jedem Eingriff misst, was genau dieser Eingriff gebracht hat. Bei Annahme jedes Spielerkommandos mit Eingriffs-ID ungleich 0 entsteht ein Eintrag; je Fenster rechnet der Kern über den `NachweisPort` einen Kontrollverlauf je Eingriff mit gleichem Seed ohne diesen Eingriff, nacheinander und das älteste Fenster zuerst. Gemessen wird das Betriebsergebnis im Fenster aus dem Hauptbuch von Wirtschaft; abgelieferte TEU und wartende Fracht laufen als Erklärwerte mit. Ergebnisse werden je Fenster atomar sichtbar und durchlaufen den Zustandsautomaten bis „Im Logbuch“; ohne Kontrollverlauf heißt das Ergebnis „nicht ermittelt“ mit einem von fünf Gründen, geschätzt wird nie. Die Einträge liegen in `verwaltung`, außerhalb der Prüfsumme. Die Lesesicht bedient Karte, Rückkehr-Ansicht, Logbuch und Test-Messung; die Schließ-Folge auf der Karte baut das Presentation-Epic der Karte. Das System steht in `system_overrides` auf `full`.

## Governing ADRs

| ADR | Decision Summary | Engine Risk |
|-----|------------------|-------------|
| ADR-0001: Simulationskern: Ausführung, Kommandos, Fork und Rechenrangfolge | Ereigniswarteschlange, Ganzzahl-Pflicht, Kommando-Log mit Eingriffs-IDs, Fork und Kontrollverläufe im Kern. Accepted mit Revisionsklausel „Messung an Prüfpunkt A“. Deckt TR-nachweis-002, -003, -004, -008, -016 und -017. | HIGH |
| ADR-0002: Spielstand und Speicher-Port | Zustandsabschnitte im Format `LWSS`, Verwaltungsdaten außerhalb der Prüfsumme, Migration und Ladefolge. Accepted mit Klausel „WebKit-Rollback-Test“. Deckt TR-nachweis-004 und -010. | HIGH |
| ADR-0003: Host, Hauptschleife und Web-Plattform | Hauptschleife, Uhr, Scheibenbudget und Web-Verhalten; Host-Eingänge wie Wanduhr und Build-Kennung. Accepted mit Revisionsklausel „Messung an Prüfpunkt A“. Deckt TR-nachweis-007. | HIGH |
| ADR-0004: Regeldaten, Weltdaten und Datenformat | Regeldaten Klasse A und Stellschrauben Klasse B, Ladeprüfung mit Kreuzprüfungen, eigener Zahlenparser statt JSON-Zahlen. Deckt TR-nachweis-014. | HIGH (JSON-Verhalten; MEDIUM für den Rest) |
| ADR-0005: Fachsystem-Modulvertrag | `@abstract`-Basisklasse `Fachsystem`, Registrierung, Zustandsabschnitt, Kommandoprüfung und -anwendung, Lesesichten, synchrone Fachaufrufe, Besitzer und `quelle`. Deckt TR-nachweis-001, -003, -010, -012 und -015. | HIGH |
| ADR-0006: Prognose- und Nachweis-Pipeline (Kontrollverläufe) | Forks der Prognose, Kontrollverläufe des Nachweises, Aufträge, Verdrängung und Ablagen in den Verwaltungsdaten. Accepted mit Revisionsklausel „Messung an Prüfpunkt A“. Deckt TR-nachweis-002, -003, -004, -005, -006, -008, -009, -010, -012, -015, -016 und -017. | HIGH |
| ADR-0007: Darstellung: Lesesichten, Ereignisstrom, Render-on-Demand | Lesesichten als einziger Leseweg der Darstellung, Inhalt des Ereignisstroms, Antwortbudgets. Deckt TR-nachweis-013. | HIGH |
| ADR-0008: Test- und Messinfrastruktur | gdUnit4 headless, Fakes, Fließkomma-Scan, Test-Seams, Golden-Run und Sonden. Deckt TR-nachweis-011. | HIGH |
| ADR-0013: Schließzeiten des Nachweises für die Darstellung | `schliessen_halten_ms` und `schliessen_max_ms` als eigene Klasse-B-Gruppe im Lader (Stufen 4 und 5, getrennter Rückfall), Wertobjekt `NachweisSchliesszeiten`, Übergabe durch den Host an Einstieg und Karte. Ergänzt TR-nachweis-014 und TR-nachweis-013. Accepted 2026-12-19. | LOW |

## GDD Requirements

| TR-ID | Requirement | ADR Coverage |
|-------|-------------|--------------|
| TR-nachweis-001 | Bei Annahme jedes Spielerkommandos mit ID ≠ 0 entsteht ein Eintrag (ID, Art, Ziel, alt/neu, gezahlter Betrag bei Kauf, `t_i`, `erl_ti`); KI-Kommandos und ID 0 nie. Den gezahlten Betrag übernimmt der Nachweis bei der Annahme aus dem Kommando, nicht aus dem Hauptbuch (Z.55, AC-29 Z.668, AC-31 Z.670, AC-49 Z.695; ADR-0006). Der Annahme-Pfad muss diese Daten liefern. | ADR-0005 ✅ |
| TR-nachweis-002 | Je Fenster ein Kontrollverlauf je Eingriff in zwei getrennten Kontingenten (`eingriffe_nachweis_max` 3, `investitionen_nachweis_max` 2), Plätze in Log-Reihenfolge, plus ab k ≥ 2 ein Verlauf „ohne alle“: höchstens 6 Verläufe je Fenster (Z.40; Kern Z.69, Z.506; AC-75 Z.684). | ADR-0006 §3 Auftrag (Z.106–109); ADR-0001 E6 ✅ |
| TR-nachweis-003 | Fünf Messwerte je Verlauf am Zwischenstand `t_z` und am Fensterende `t_ende` sekundengenau lesbar (kumulierte Erlöse, TEU, Betrieb inkl. laufender Periode; `wartezeit_kai_s`; Bestand `fracht_wartend_teu`), nur Besitzer 1 (Z.44–50, Formel Z.103, AC-4/5 Z.587–588). | ADR-0005 §3 (`LesesichtRegister`) und §7; ADR-0006 §3 (`messwerte_lesen(sichten: LesesichtRegister, t_s)`, `HaltMarke`); ADR-0001 E3 und Key Interfaces (`NachweisPort.zwischenstand_angelegt` am Zwischenstand, `kontrolle_am_halt` mit dem Register des Forks am Halt; Re-Review 2026-12-11, R1 c und d behoben am 2026-12-11) ✅ |
| TR-nachweis-004 | Der Hauptwert wird am Fensterende gesichert (Zielzeit des Öffnens, Grenze `fenster_max_s` oder vor einem neuen Eingriff), auch mitten im Nachholen; ein zweites Öffnen ändert ihn nicht (Z.250, AC-55 Z.701; Kern Z.68, AC-70 Z.638). | ADR-0001 E3 (Aufrufreihenfolge beim ersten Eingriff, bestätigte Zielzeit) und Key Interfaces (`NachweisPort`: `fensterende_erreicht`, `zielzeit_bestaetigt`, `kommando_angenommen`, `zuruecksetzen`); ADR-0006 §3; ADR-0002 §9 Schritt 3 und `LadeErgebnis.zielzeit` (Re-Review 2026-12-11, R1 a, b, e und f behoben am 2026-12-11) ✅ |
| TR-nachweis-005 | Die Ergebnisse eines Fensters werden atomar sichtbar, erst wenn alle Verläufe fertig oder endgültig „nicht ermittelt“ sind (Z.56, AC-33 Z.672). | ADR-0006 §3 Reihenfolge (Z.120) ✅ |
| TR-nachweis-006 | Zustandsautomat je Eintrag Offen → Wartet → Wird gerechnet → Bereit → Gesehen → Im Logbuch → Verworfen; „Wird gerechnet“ übersteht Neuladen (Z.70–81, AC-38 Z.677, AC-53 Z.699). | ADR-0006 §3 Auftrag (Status gespeichert), Unterbrechungen ✅ |
| TR-nachweis-007 | Kontrollverläufe rechnen nacheinander, nie parallel, das älteste Fenster zuerst. Fällige Aufträge rechnen im Nachholen im Nachweis-Vorlauf (Anteil `vorlauf_anteil` des Budgets, je Öffnen höchstens `nachweis_vorlauf_us`), der Rest neben Live, neben einer laufenden Prognose mit mindestens `kontroll_anteil_min` des Restbudgets. Bei `gedrosselt` ruhen sie ohne Versuchsverbrauch. Ein noch rechnendes Fenster rechnet im neuen Besuch zuerst weiter, während der neue Besuch ein neues Fenster öffnet (Z.75–76, Z.250, Z.252, AC-54 Z.700, AC-55 Z.701; Kern Regel 25, Z.426; ADR-0001 Entscheidung 3, ADR-0006). | ADR-0003 ✅ |
| TR-nachweis-008 | Nach Tab-Schließen startet ein Verlauf neu ab seinem Zwischenstand, höchstens `kontroll_versuche_max` (3) Mal, danach „Versuche erschöpft“ (Z.254, AC-53; Kern Z.400). Zwischenstände und Versuchszähler müssen persistiert sein. | ADR-0006 §3 (Z.115, Z.126); ADR-0001 E3 (Z.167) ✅ |
| TR-nachweis-009 | „Nicht ermittelt“ mit genau fünf Gründen (Grenze, Zwischenstand fehlt inkl. Verdrängung durch einen dritten Zwischenstand über `zwischenstand_max`, Versuche erschöpft, Regeln geändert, Wert ungültig); nie geschätzt (Z.61, AC-36 Z.675). | ADR-0006 §3, Guidelines Z.160 ✅ |
| TR-nachweis-010 | Persistenz der Einträge in `verwaltung`, außerhalb der Prüfsumme; `nachweis_fenster_max` 21 Fenster, ≤ 1 536 Byte je Fenster (≈ 32 KB) (Z.303, Z.308, AC-37 Z.676, AC-52 Z.698). | ADR-0006 Guidelines Z.157; ADR-0005 Z.419; ADR-0002 §7 ✅ |
| TR-nachweis-011 | Determinismus: nur Ganzzahl, 0 Fließkomma-Typen und -Literale im Quelltext (Architektur-Scan); Schwellen beim Fertigstellen festgeschrieben (AC-48 Z.691, AC-45 Z.688). | ADR-0008 ✅ |
| TR-nachweis-012 | Lesesicht für Karte, Rückkehr-Ansicht, Logbuch und Test-Messung: Fenster nach Beginn, Einträge in Log-Reihenfolge, Zustand, Stufe, Satz, Betrag, Vergleich, Bahn/Kerbe, „aufgelöst“ (Z.93–94, Z.465–468, AC-66/67 Z.723–724). Muss nach dem Laden ohne Rechnung verfügbar sein (AC-71). | ADR-0005 §7 (Z.190–191); ADR-0006 Diagramm Z.151 ✅ |
| TR-nachweis-013 | Rendering-Budget der Schließ-Folge: Halten 400 ms, Versatz 150 ms je Bahn, ab Schritt 2 ≤ 1 000 ms (1 Fenster) bzw. ≤ 1 600 ms (2 Fenster), ab dem 3. Fenster 0 ms; Nachweislinie spätestens 3 000 ms nach Ende des Zeitraffers im Bild (Z.372–374, AC-71 Z.727, AC-74 Z.729). | ADR-0007 §5 (Tween, Render-on-Demand) ✅ |
| TR-nachweis-014 | Nachweis-Stellschrauben stehen in einer Klasse-B-Datei außerhalb der Regeldaten-Version; eine Änderung verwirft keine Zwischenstände (Z.303, AC-59 Z.705). | ADR-0004 §1 (Z.92), Validation Z.373 ✅ |
| TR-nachweis-015 | Beim Fertigstellen liest der Nachweis die Prognose-Ablage der Eingriffs-ID und rechnet `sp` neu aus `delta` und `erl(Basis)`; fehlt der Messpunkt → „ohne Prognose“ (Z.55, AC-18 Z.648, AC-32 Z.671). | ADR-0005 §7 (Leseweg Prognose-Ablage); ADR-0006 §2 ✅ |
| TR-nachweis-016 | Verdrängung: Es gibt höchstens `zwischenstand_max` (2) Zwischenstände. Legt ein Eingriff einen dritten an, verdrängt er den des ältesten Fensters; alle offenen Aufträge dieses Fensters werden „nicht ermittelt (Zwischenstand fehlt)“, fertige behalten ihr Ergebnis, und das Fenster wird atomar freigegeben. Der neue Eingriff wird normal angenommen, das Planen nie gesperrt (Z.252–254, AC-54 Z.700, AC-76 Z.708; ADR-0006, ADR-0001 Entscheidung 3). | ADR-0006 §3 Verdrängung (Z.122); ADR-0001 E3 (Z.157–161) ✅ |
| TR-nachweis-017 | Der Kern bietet die Lesesicht `verdraengt_bei_naechstem_eingriff` mit dem betroffenen Fenster; die Entscheidungs-Oberfläche zeigt damit vor dem Bestätigen den Hinweis „Damit bleibt der Nachweis ab {Wochentag} {Uhrzeit} ohne Ergebnis.“ Der Hinweis sperrt nichts und kostet keinen Tipp; im Sheet mit Primärknopf steht er als unterste Lesezeile des Kopfs über `daumen_oben`, im Bestätigungsstreifen als Zeile seines Texts (Entscheidung des Nutzers nach Mockup, 2026-12-06; EO Regel 10 L76). Bei nur einem offenen Fenster meldet die Lesesicht nichts (Z.508, AC-77 Z.709; ADR-0001, ADR-0006). | ADR-0001 E3 (Z.161); ADR-0006 §3 (Z.122) ✅ |

Abdeckung: 17 von 17 aktiven Anforderungen dieses Epics sind durch Accepted-ADRs gedeckt (Quelle: `docs/architecture/requirements-traceability.md`, Stand 2026-12-11; Anforderungstexte aus `docs/architecture/tr-registry.yaml`).

## Untraced Requirements

Keine.

## Offene Punkte vor Stories

- Das GDD hat keine offene Frage mit einer Frist vor Epics oder vor Stories.

## Stories

| # | Story | Type | Status | ADR |
|---|-------|------|--------|-----|
| 001 | Schließzeiten des Nachweises als Klasse-B-Gruppe im Lader, Wertobjekt und Übergabe durch den Host | Logic | Complete | ADR-0013, ADR-0004 |
| 002 | Testgerüst NW-1 und Doubles des Nachweises | Integration | Complete | ADR-0008, ADR-0005 |
| 003 | Modulhülle des Nachweises, `NachweisPort` und Anmeldung durch den Host | Integration | Complete | ADR-0006, ADR-0001, ADR-0005 |
| 004 | Stellschrauben des Nachweises als Klasse B und Übergabe an den Nachweis | Logic | Complete | ADR-0004, ADR-0013 |
| 005 | Messwerte eines Verlaufs mit `messwerte_lesen` | Logic | Complete | ADR-0006, ADR-0005 |
| 006 | Eintrag bei Annahme eines Eingriffs und Kontrollaufträge | Logic | Complete | ADR-0006, ADR-0005, ADR-0001 |
| 007 | Alter Wert und `erl_ti` im Eintrag | Logic | Complete | ADR-0015, ADR-0006, ADR-0001 |
| 008 | Fensterlebenslauf und Sichern des Hauptwerts | Logic | Complete | ADR-0006, ADR-0001, ADR-0002 |
| 009 | Werte am Halt, „nicht ermittelt“ vom Kern und Freigabe je Fenster | Logic | Complete | ADR-0006, ADR-0001 |
| 010 | Formeln `fenster_delta`, Ergebnis und Rest je Messwert und `basis` | Logic | Complete | ADR-0001, ADR-0006, ADR-0008 |
| 011 | Formeln `stufe` und `vergleich` und Wahl des Messpunkts für `sp` | Logic | Complete | ADR-0006, ADR-0005, ADR-0008 |
| 012 | Prognose-Ablage beim Fertigstellen lesen, „ohne Prognose“ und Festschreiben | Logic | Complete | ADR-0005, ADR-0006 |
| 013 | Formel `erklaerwert_rang` | Logic | Complete | ADR-0008, ADR-0005 |
| 014 | `wert_gueltig` und Grund „Wert ungültig“ | Logic | Complete | ADR-0006 |
| 015 | Fertigstellen eines Fensters: Ergebnisse, Rest-Karte und „zusammen“ | Logic | Complete | ADR-0006, ADR-0001 |
| 016 | Satz mit Was und Warum, Gründe und Zusätze | Logic | Complete | ADR-0007, ADR-0005 |
| 017 | Rücknahme erkennen und ihre Satzbausteine | Logic | Complete | ADR-0007, ADR-0001 |
| 018 | Zustandsautomat bis Bereit und Halten von `nachweis_fenster_max` Fenstern | Logic | Complete | ADR-0015, ADR-0006, ADR-0005 |
| 019 | Zustände Gesehen und Im Logbuch | Integration | Complete | ADR-0015, ADR-0006, ADR-0007, ADR-0005 |
| 020 | Lesesicht des Nachweises im Snapshot | Integration | Complete | ADR-0015, ADR-0005, ADR-0007, ADR-0006 |
| 021 | Lesesicht `verdraengt_bei_naechstem_eingriff` und Hinweistext | Integration | Complete | ADR-0006, ADR-0001, ADR-0007 |
| 022 | Fensterdaten des Nachweises im Spielstand | Integration | Complete | ADR-0015, ADR-0002, ADR-0006, ADR-0001 |
| 023 | Neuladen während „Wird gerechnet“ und Versuche erschöpft | Integration | In Review | ADR-0015, ADR-0006, ADR-0002 |
| 024 | Integration: Einträge nur für Eingriffe, Erschließung ohne Nachweis | Integration | Complete | ADR-0001, ADR-0005, ADR-0006 |
| 025 | Integration: Messung mit echter Wirtschaft, Stichtag und KI-Reaktion | Integration | In Review | ADR-0006, ADR-0001 |
| 026 | Integration: Neuer Besuch während „Wird gerechnet“ und Verdrängung | Integration | Complete | ADR-0006, ADR-0001 |
| 027 | Integration: Neun Tage Abwesenheit und Nachweis-Vorlauf | Integration | Complete | ADR-0003, ADR-0006, ADR-0001 |
| 028 | Integration: Regeldaten geändert ergibt „Regeln geändert“ | Integration | Complete | ADR-0006, ADR-0002, ADR-0004 |
| 029 | Determinismus und Architektur-Scan des Nachweises | Logic | Complete | ADR-0008, ADR-0005 |
| 030 | Host bindet Fertig-Quelle und Prognose-Ablage des Nachweises | Integration | Complete | ADR-0005, ADR-0006 |
| 031 | Host bindet den FehlerPort des Nachweises | Integration | Complete | ADR-0005, ADR-0003 |
| 032 | Bausteine der Ergebniskarte (Umlauf, ohne Schiff, Warum-Wert, Fensterdaten v2) | Logic | In Review | ADR-0015 |

Die UI-Kriterien des GDD (AC-61 bis AC-72, dazu AC-74 zur Schließ-Folge und AC-69 zum Audio-Spion an der Liste) und TR-nachweis-013 gehören den Presentation-Epics Karte und Netzdarstellung sowie Zeitraffer, Rückkehr, Logbuch; für beide gibt es noch kein Epic, und das GDD verlangt vorher `/ux-design` für Rückkehr-Ansicht und Logbuch (UX-Flag). Besitz seit 2026-12-21: AC-63, AC-63b, AC-64, AC-67, AC-68 und AC-69 (Optik der Ergebniskarten) gehören dem Epic Entscheidungs-Oberfläche (`production/epics/entscheidung/story-029-ergebniskarte-inhalt-und-pille.md`, `story-030-ergebniskarte-zusaetze-und-ruhe.md`); AC-61, AC-62, AC-65, AC-70 bis AC-72 und AC-74 sowie TR-nachweis-013 dem Epic Karte und Netzdarstellung; AC-66 dem Epic Zeitraffer, Rückkehr, Logbuch. Die Kern-Kriterien, die das GDD nur nennt (Kern AC-17, 29, 35 bis 39, 63, 70, 72), prüft das Epic Simulationskern.

## Definition of Done

- Every story implemented, reviewed and closed with `/story-done`
- Every acceptance criterion of design/gdd/nachweis.md verified; criteria that only concern the display are verified together with the Presentation epic that owns the screen (`/create-stories` assigns them)
- Logic and Integration stories have passing tests in `tests/unit/nachweis/` and `tests/integration/nachweis/`
- Visual/Feel and UI stories have retained screenshots in `production/qa/evidence/`
  (a lead sign-off too for Visual/Feel)
