# Schätzung: MVP „Linienwerk mit Hausflagge“

Erstellt: 2026-11-21 mit `/estimate`. Damit sind die Producer-Concerns 1 bis 3 aus `production/gate-checks/gate-check-technical-setup-2026-11-20.md` abgearbeitet.

Rahmen aus `production/gate-checks/gate-check-systems-design-2026-11-08-lauf2.md` und `design/gdd/game-concept.md`:
- Stopp am 31. Oktober 2027
- 300 Stunden Bau
- höchstens 90 Stunden Design
- Spikes zählen als Bau
- Prüfentscheidung bei Prüfpunkt A

## Aufgabe

Gesucht ist der Bau des MVP aus den 20 Approved-GDDs in `design/gdd/systems-index.md`, vom Technical Setup bis zum Ende des Echtzeit-Tests. Die Schätzung ist an den Spike-Messwerten und am rekonstruierten Design-Verbrauch kalibriert.

**Einheit:** Personenstunden, also nur die Zeit des Entwicklers. Agenten-Laufzeit zählt nicht. Der Skill schätzt in Tagen. Die Schätzung weicht davon ab, weil Deckel und Prüfpunkte in Stunden festgelegt sind.

## Entscheidungen des Nutzers (2026-11-21)

1. **Topf für Technical Setup:** Die Stunden zählen als Bau gegen die 300 h. Die 40 h von Prüfpunkt A zählen erst ab dem Ende von Technical Setup. Das Konzept ist noch nicht angepasst, das ist ein Folgepunkt mit eigener Freigabe.
2. **Bisheriger Design-Verbrauch:** 15 h seit dem Gate vom 2026-11-08. Der Konzepttag vor dem Gate zählt nicht.
3. **Erfassung ab jetzt:** Stundenliste `production/hours.md`. Claude schlägt am Ende jeder Sitzung einen Eintrag vor, der Nutzer bestätigt ihn. Einmal pro Woche wird die Liste mit den Zeitstempeln der Transkripte abgeglichen.
4. **Grenze für Technical Setup (2026-11-22):** Der pessimistische Wert von 35 h gilt als Auslöser. Erreicht der Topf Setup 35 h, prüft der Nutzer neu (Producer-Concern 3, `production/gate-checks/gate-check-technical-setup-2026-11-22.md`).

## Messgrundlage

| Größe | Wert | Quelle |
|---|---|---|
| Spielcode | keiner vorhanden. Die Spikes haben rund 3 400 nicht leere Zeilen Wegwerfcode. | `prototypes/*spike*/` |
| Definierte ACs der 20 MVP-GDDs | 964, etwa die Hälfte davon Logic | Zeilen `- **AC-n**` in `design/gdd/*.md` |
| Spike-Zeit Bau | 40 + 17 + 70 Min = **2,1 h**, Schätzung war 40 bis 70 h | Abschnitte „Bau-Zeit“ in den drei `SPIKE-NOTE.md` des Simulationskerns |
| Netz-Web-Spike 2026-11-08 | keine Zeit erfasst. Er lief vor dem Gate und gehört zum Konzepttag. | `prototypes/netz-web-spike-2026-11-08/SPIKE-NOTE.md` |
| Design seit Gate | **15 h** (Rekonstruktion 12 bis 18 h) | siehe unten |
| Sprint-Historie | keine | `production/sprints/` existiert nicht |

### Rekonstruktion der Design-Stunden

**Quelle:** Zeitstempel der eigenen Nachrichten des Nutzers in 65 Transkripten des Projekts. Herausgefiltert sind:
- Hinweise des Systems
- Aufgaben-Meldungen
- Fortsetzungen nach Kompaktierung
- Nachrichten, die von anderen Sessions gestartet wurden

Nachrichten mit höchstens 30 Minuten Abstand bilden einen Arbeitsblock. Jeder Block bekommt 10 Minuten Vorlauf.

| Tag (Nov. 2026) | 08 | 09 | 10 | 11 | 12 | 13 | 14 | 16 | 17 | 18 | 19 | 20 | 21 | Summe |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| Stunden | 4,0 | 2,1 | 0,6 | 0,3 | 1,0 | 1,9 | 1,3 | 0,7 | 1,3 | 1,1 | 0,2 | 0,6 | 0,9 | 16,1 |

- Mit Blocklücken bis 45 Minuten und 15 Minuten Vorlauf ergeben sich 20,4 h.
- Davon abgezogen:
  - etwa 3 h Konzepttag vom 11-08 vor dem Gate
  - etwa 1,5 bis 2 h Spikes, die als Bau zählen
  - etwa 0,5 h Technical Setup (`bdd745f`)
- Ergebnis: 12 bis 18 h Design. Der Nutzer hat 15 h festgelegt.
- Die Agenten-Laufzeit lag bei 36 bis 53 h. Sie zählt nicht, weil der Design-Deckel die Zeit des Entwicklers misst.

## Komplexität

| Faktor | Einschätzung | Anmerkung |
|---|---|---|
| Betroffene Systeme | 20: Kern, Gameplay, Wirtschaft, Spielstand, UI, Meta | `design/gdd/systems-index.md` Zeilen 32 bis 51 |
| Dateien | alle neu, Code-Wurzel `src/` | Es gibt keinen Bestand, den Grep messen könnte. |
| Neu oder Änderung | 100 % neu | |
| Integrationspunkte | hoch. Prognose, Nachweis, Entscheidungs-Oberfläche und KI-Reederei hängen von 6 bis 10 Systemen ab. | Abhängigkeitsspalte im Systemindex |
| Testbedarf | hoch. 964 ACs, 3 Systeme mit `full` | |
| Vorhandene Muster | teilweise | Die Spikes belegen: Bitgleichheit, Budgets des Kerns, IndexedDB-Journal, Touch-IDs unter iOS. |

## Annahmen

- Etwa **120 Stories**, im Schnitt 8 ACs je Story.
- **Personenzeit je Story** umfasst Readiness, Freigabe, Diff-Review, Tests, Screenshot in `production/qa/evidence/` und den iPhone-Test von Hand. Agenten schreiben den Code.
  - optimistisch 0,5 h
  - erwartet 1 h
  - pessimistisch 2 h
- **Kalibrierung:**
  - Design kostete etwa 0,75 h je Approved-GDD.
  - Die Spikes kosteten etwa 0,7 h je Spike, die Handtests eingeschlossen.
  - 1 h je Story ist bewusst vorsichtig, weil Integration, Fehlersuche und Leistung auf dem Gerät dazukommen.
  - Die Spikes zeigen, dass Code erzeugen nicht der Engpass ist. Sie zeigen nicht, dass das MVP billig ist.
- **Kapazität:** 8 bis 10 h je Woche, laut Konzept „effektiv eher 8“. Gerechnet ab dem 2026-11-23.
- **Echtzeit-Test:** 2 Runden zu je 14 Tagen, dazu Auswertung und Fixes, zusammen etwa 6 Wochen Kalender.

## Aufwand (Personenstunden Bau)

| Block | Opt. | Erw. | Pess. |
|---|---|---|---|
| Technical Setup: Architektur, etwa 8 kritische ADRs, gdUnit4 und CI, Control Manifest, Epics, Stories | 10 | 20 | 35 |
| Stories, etwa 120 | 60 | 120 | 240 |
| Integration, Leistung mit echten Fachsystemen, Fehler außerhalb von Stories | 15 | 30 | 60 |
| Zusätze für Prüfpunkt A: Home-Screen-App, Messliste (siehe Nachtrag 2026-11-23) | 3 | 6 | 12 |
| Echtzeit-Test, 2 Runden mit Fixes | 10 | 20 | 35 |
| Bereits verbraucht: Spikes | 2 | 2 | 2 |
| **Summe** | **≈ 100** | **≈ 200** | **≈ 385** |

| Szenario | Stunden | Annahme |
|---|---|---|
| Optimistisch | 100 | Die Personenzeit je Story liegt auf dem Niveau von Design und Spikes, die Leistung reicht ohne Nacharbeit. |
| Erwartet | 200 | Normales Tempo, kleinere Integrationsprobleme, eine Review-Runde je Story |
| Pessimistisch | 385 | Kein Tempogewinn gegenüber klassischer Schätzung, Leistungs-Nacharbeit am Nachweis |

**Empfohlenes Budget: 200 h Bau.** Bis zum Deckel bleiben etwa 100 h Reserve.

**Design-Rest:** Verbraucht sind 15 h von 90. Noch nötig sind erwartet 10 bis 25 h für UX-Specs, offene Review-Empfehlungen und Nachzüge.

## Konfidenz: niedrig

- Es gibt keine Architektur und keine ADR. Die Zahl der Stories ist aus den ACs abgeleitet und nicht geschnitten.
- Es gibt keine Sprint-Historie. Die Schätzung ist deshalb nicht an der Bau-Velocity des Teams kalibriert.
- Die Leistung mit echten Fachsystemen und echtem Rendering ist nicht gemessen. Spike 2 liefert nur eine Untergrenze.

## Prüfpunkte, Deckel, Stopp

Prüfpunkt A zählt nach Entscheidung 1 ab dem Ende von Technical Setup. B, C und der Deckel zählen Bau gesamt, Setup eingeschlossen.

| Punkt | Optimistisch | Erwartet | Pessimistisch | Urteil |
|---|---|---|---|---|
| **A: 40 h nach Setup** | etwa 25 h | **etwa 47 h** | etwa 90 h | **Zuerst eng, auch im Erwartungsfall.** Siehe unten. |
| B: 150 h | etwa 75 h | etwa 145 h | etwa 280 h | erwartet knapp im Rahmen |
| C: 230 h | etwa 90 h | etwa 180 h | etwa 350 h | pessimistisch über C und über dem Deckel |
| Deckel 300 h | 100 h | 200 h | 385 h | pessimistisch etwa 85 h darüber |

**Inhalt von A:** Simulationskern, Weltdaten, ein minimales Netz mit Fracht und Schiffen, Spielstand und Prognose. Das sind etwa 310 ACs oder etwa 39 Stories.

**Grenzen von A, die keine Stunden sind:** keine mehr. Android entfällt (Nachtrag 2026-11-21), der Safari-Recheck ist erledigt und die 8-Tage-Pause entfällt (Nachtrag 2026-11-23).

**Kalender bis zum Stopp:**
- Vom 2026-11-23 bis zum 2027-10-31 sind es 49 Wochen.
- Bei 8 h je Woche sind das 392 h Kapazität, bei 10 h je Woche 490 h. Bau und Design sind darin zusammen enthalten.
- Der Echtzeit-Test braucht etwa 6 Wochen. Deshalb muss **C spätestens am 2027-09-19** erreicht sein.
- Bis dahin bleiben 43 Wochen: 344 h bei 8 h je Woche, 430 h bei 10 h je Woche.

| Szenario | Bedarf bis C, Bau und Design-Rest | C erreicht bei 8 h je Woche | Urteil |
|---|---|---|---|
| Erwartet | etwa 190 h | etwa Anfang Mai 2027 | Test bis etwa Juli, etwa 3 Monate Puffer |
| Pessimistisch | etwa 375 h | etwa Mitte Oktober 2027 | **Stopp-Datum verfehlt.** Bei 10 h je Woche wird C etwa Anfang August erreicht, dann passt der Test, aber der Deckel ist überschritten. |

## Risiken

| Risiko | Wahrscheinlichkeit | Wirkung | Gegenmaßnahme |
|---|---|---|---|
| Leistung mit echten Fachsystemen auf dem iPhone. Die Hochrechnung aus Spike 2 ergibt bis zu 15,6 s Wartezeit im Nachweis. | mittel | hoch, bis zum pessimistischen Fall | Budgets je Fachsystem im Setup festlegen. Nach den ersten Kern-Stories auf dem Referenzgerät messen. |
| Prüfpunkt A wird wegen der Messungen nicht im Stundenrahmen erfüllt | mittel | mittel, Prüfentscheidung | Messliste mit Zeitbox (Nachtrag 2026-11-23). |
| Story-Zeit liegt über 1 h | mittel | hoch, 120 h je 1 h Abweichung | Nach 10 Stories die Ist-Zeit aus `production/hours.md` gegen die Schätzung halten und neu rechnen |
| Scope-Creep aus offenen Review-Empfehlungen | mittel | mittel | Die Kürzungsfolge im Konzept gilt. Empfehlungen vor den Epics sichten. |
| Kapazität unter 8 h je Woche | mittel | hoch für das Stopp-Datum | Abbruchkriterium 5 des Konzepts: 6 Wochen unter 5 h, dann neu planen |

## Abhängigkeiten

| Abhängigkeit | Status | Folge bei Verzug |
|---|---|---|
| Neuer `/gate-check technical-setup` | offen | Bau darf nicht beginnen. |
| Architektur und kritische ADRs | offen | Stories lassen sich nicht schneiden. |
| Safari-Recheck mit dem iPhone | erledigt am 2026-11-22 (13 Tage, keine Löschung) | Die Spielstand-ADR ist nicht mehr blockiert. |

## Aufteilung

| # | Teil | Erwartet | Anmerkung |
|---|---|---|---|
| 1 | Technical Setup | 20 h | Zählt als Bau. Danach beginnt die Zählung für A. |
| 2 | Bis Prüfpunkt A: Kern, Weltdaten, Netz minimal, Spielstand, Prognose | 47 h | |
| 3 | Bis Prüfpunkt B: Kernschleife mit beiden Netzstilen | etwa 80 h | |
| 4 | Bis Prüfpunkt C: KI-Reederei, Ereignisse, Identität, Einstieg, Test-Messung, Integration | etwa 35 h | |
| 5 | Echtzeit-Test, 2 Runden | 20 h | |
| | **Summe**, mit 2 h Spikes | **≈ 200 h** | |

## Erfassung ab jetzt

- Datei: `production/hours.md`
- Spalten: Datum, Topf (Design, Setup, Bau), Personenstunden, Notiz
- Claude schlägt den Eintrag am Ende jeder Sitzung vor, der Nutzer bestätigt ihn.
- Einmal pro Woche wird die Liste mit den Zeitstempeln der Transkripte abgeglichen. Bei einer Abweichung über 25 % wird nachgefragt.
- Nach 10 fertigen Stories wird die Schätzung mit der Ist-Zeit neu gerechnet.

## Folgepunkte (nicht Teil dieser Schätzung)

- `design/gdd/game-concept.md`:
  - Zeile 344 („nicht neu gerechnet“) nachziehen.
  - Zeilen 355 bis 363 nachziehen: Zählung von Prüfpunkt A ab Setup-Ende, Topf Setup.
  - Die Änderung braucht eine eigene Freigabe. GDDs sind hier nicht geändert.
- `production/gate-checks/gate-check-technical-setup-2026-11-20.md`: Die Producer-Concerns 1 bis 3 sind mit diesem Dokument abgearbeitet. Bestätigen soll das der nächste Gate-Lauf.

## Nachtrag 2026-11-21

- Der Nutzer hat entschieden: kein Android-Test im MVP. Prüfpunkt A gilt nur für das iPhone. Damit entfallen das Android-Referenzgerät und der Android-Anteil der Zusätze für Prüfpunkt A (Zeilen 87, 90, 125, 147, 158, 166); die Zahlen sind nicht neu gerechnet, der Effekt liegt innerhalb der Spanne.
- Das Konzept ist nachgezogen (Commit bd409db und der Folgecommit).

## Nachtrag 2026-11-23

- Die 8-Tage-Pause mit dem echten Build entfällt als Pflicht für Prüfpunkt A (Entscheidung des Nutzers, 2026-11-23). Grundlage: Spike 3 hat nach 13 Tagen keine Löschung gezeigt, im Tab ohne `persist()` und in der App (`prototypes/simulationskern-spike3-2026-11-09/SPIKE-NOTE.md`).
- Die Zeilen zu Android, Safari-Recheck und 8-Tage-Pause sind bereinigt (Producer-Punkt 2 aus `production/gate-checks/gate-check-technical-setup-2026-11-23.md`). Die Zahlen sind nicht neu gerechnet; der Wegfall liegt innerhalb der Spanne.
- Messliste mit Zeitbox angelegt: `production/estimates/pruefpunkt-a-messliste.md`. Höchstens 5 h Bau, davon 2,5 h an A (D5-Rechenzeit, Dauerlast, Prognose-Laufzeit), 2 h an B (D1, D3, D4, D7, G3) und 0,5 h an C oder im Echtzeit-Test (D6, P5, G2). Die Fristen von B und C hat der Nutzer am 2026-11-23 bestätigt, weil die nötigen Systeme an A noch nicht gebaut sind. Die ADRs sind seit 2026-12-11/12 Accepted mit Revisionsklausel ‚Messung an Prüfpunkt A‘.
