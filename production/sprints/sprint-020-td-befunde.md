# Sprint 20 — Einordnung der Befunde durch den technical-director (S20-A2, S20-A3)

Stand: 2026-12-16. Quellen: `production/sprints/sprint-019.md` (Abschnitt Sprintende-Befunde), die Sammelliste der Sprint-19-Befunde im Scratchpad der Session, der Code auf `main` bei `7ccac367` und die Nachweise in `production/qa/evidence/`. Es gibt keine Codeänderung und keine neuen Messwerte. Wo ein Punkt nicht gegen Code oder Nachweis geprüft werden konnte, steht das ausdrücklich dabei. Die Arbeit wurde auf Anweisung des Koordinators vorzeitig abgeschlossen; offene Prüfungen sind als **offen** markiert.

Einordnung: **Fehler** heißt, der Code verletzt eine Regel aus ADR, GDD oder dem eigenen Doc-Kommentar. **Schuld** heißt, der Code ist korrekt, aber eine Lücke, Abkürzung oder Unschärfe wird später teuer. **Kein Handlungsbedarf** heißt, der Befund ist erklärt und braucht keine Story.

## Teil 1: Kern- und Systembefunde (S20-A2)

### B4 — Neuplanungs-Dedupe braucht die Zeit

**Einordnung: Schuld (Vertragslücke), kein akuter Fehler.** Epic: Simulationskern.

Der Kern reiht Folgeplan-Einträge nur nach der Identität `(art, quelle, nummer)` ein (`EreignisLauf._system_einreihen`, `src/kern/ereignis_lauf.gd`). Steht die Identität schon in der Schlange, wird der neue Eintrag verworfen, auch wenn seine Zeit eine andere ist. Das entspricht ADR-0005 §1, Nachtrag 2026-12-14: „Ein eingereihter Eintrag wird über diesen Weg nicht verlegt.“ Der Code ist also vertragsgemäß.

Die Lücke liegt im Vertrag selbst. Schiffe hält sich daran, weil jede Neuplanung eine neue `planungsnummer` vergibt und veraltete Ereignisse als Fehlaufruf erkannt werden. Fracht (`fracht_entsteht`, `nachfrage_wandel`) und Wirtschaft (`stichtag`) liefern dagegen feste Nummern (0). Heute setzen beide die Zeit nur nach dem eigenen Ereignis neu, also wenn die Identität gerade nicht in der Schlange steht; deshalb gibt es keinen sichtbaren Fehler. Sobald aber ein Kommando oder ein synchroner Fachaufruf die Zeit eines schon eingereihten Termins ändert (zum Beispiel ein Stichtag nach einer Regeländerung oder ein Hafen, der durch eine neue Linie früher Fracht erzeugt), läuft das alte Ereignis zur alten Zeit, und die neue Zeit geht stumm verloren. Die Zeit in die Identität aufzunehmen, ist keine Lösung, weil ADR-0005 die Identität ausdrücklich nicht an die Zeit bindet (Verschiebung durch `ereignisse_je_sekunde_max`).

**Entscheidung:** Der Vertrag bleibt. Ein System, das einen eingereihten Termin verlegen will, muss eine neue Nummer vergeben und den alten Termin beim Eintreffen als veraltet erkennen (Muster Schiffe). Damit der Verstoß nicht stumm bleibt, bekommt der Testbau eine Diagnose.

**Story-Vorschlag (Simulationskern):** „Testbau meldet einen Folgeplan-Eintrag, der einen eingereihten Termin verlegen will“
- AC-1: Liefert ein System im Testbau einen Eintrag, dessen Identität in der Schlange steht, dessen Zeit aber von der eingereihten abweicht, meldet der Kern eine Diagnose `folgeplan_verlegung_verworfen` mit Art und Quelle; im Spieler- und Messbau gibt es keine Meldung und keine Kosten.
- AC-2: Die Diagnose ändert weder E noch Prüfsumme noch Schlange.
- AC-3: Die Gesamtsuite läuft mit der Diagnose ohne Meldung (Fracht, Wirtschaft, Ereignisse, Schiffe verlegen heute nichts).
- Abhängigkeiten: keine. Folge: ADR-0005 §1 nennt das Muster „neue Nummer“ als Pflicht (Nachtrag, Freigabe des Nutzers nötig).

### B6 — Determinismus, Nachholen und Fork nur auf Systemebene bewiesen

**Einordnung: Schuld (Testlücke).** Epic: Simulationskern.

Die Determinismus-Tests der Systeme (etwa `tests/integration/schiffe/schiffe_determinismus_test.gd`) laufen über Testläufer wie `SrLauf`, nicht über `Kern.fork`, `Kern.laden_starten` und die Journal-Wiedergabe. Story 058 deckt Fork und Journal-Wiedergabe nur mit Testsystemen ab, der Golden-Run (043) zählt Systeme, prüft aber nicht Live gegen Nachholen gegen Laden. Zusammen mit dem in Sprint 19 fehlenden E2E-Test durch den echten Kern ist das die größte Beweislücke vor Prüfpunkt A: Jeder Systembeweis gilt nur, wenn der Kern dieselbe Reihenfolge herstellt wie der Testläufer.

**Story-Vorschlag (Simulationskern):** „Determinismus durch den echten Kern: Live, Nachholen, Laden und Fork mit allen produktiven Systemen“
- AC-1: Mit SZ-M und den produktiven Systemen (Liniennetz, Schiffe, Engpass, Fracht, Wirtschaft) ergeben ein Live-Lauf über N Tage, ein Nachholen über dieselbe Zeit und Sichern, Laden und Weiterlaufen dieselbe Prüfsumme.
- AC-2: Ein `Kern.fork` mit eigenem Kommando ändert Prüfsumme, Log und Schlange des Hauptverlaufs nicht; ein Journal-Kommando nach dem Laden ergibt dieselbe Prüfsumme wie live.
- AC-3: Der Test deckt die E2E-Kette Ankunft, Laden, Abliefern, Erlös ab und schließt den offenen DoD-Punkt aus Sprint 19.
- Abhängigkeiten: `wirtschaft/026` (S20-02); sinnvoll nach S20-A5 (Startweg), aber nicht daran gebunden, weil der Test den Kern selbst aufbaut.

### B7 — `bediente_linien()` liefert vor der ersten Zuteilung `[1]`

**Einordnung: kein Handlungsbedarf (Fixture-Artefakt).** Epic: Fracht (Testhilfen).

Ursache gefunden: Der Basisaufbau `tests/support/engpass/engpass_schiffe_aufbau.gd` (Zeile 193) ruft beim Aufbau direkt `a.fracht.api().linie_bedient(L, true)` mit `L = 1`. Produktiv setzt nur Schiffe die Menge (`schiffe_zuteilung.gd`, `schiffe_linie_aufgeloest.gd`) oder das Laden des Abschnitts. `FrachtSchiffeAufbau.bauen_wp` nimmt die Meldung schon zurück und kommentiert das. Kein Produktionsfehler, keine Story. Wer künftig einen Aufbau auf `EngpassSchiffeAufbau` stellt, muss das wissen; ein Satz im Doc-Kommentar des Aufbaus genügt und kann beim nächsten Anfassen der Datei mitgehen.

### B9 — `engpass_fracht_sicht_fehlt` zählt je Abfrage

**Einordnung: Fehler (geringe Wirkung in Produktion).** Epic: Engpass.

`Engpass.RegisterQuelle.wartend_b` (`src/systeme/engpass/engpass.gd`, um Zeile 340) erhöht E über `fehler_melden`, wenn die Lesesicht `fracht` fehlt. Dieser Weg wird aus `paar_sicht` aufgerufen, deren Doc-Kommentar sagt: „Liest nur: legt keinen Eintrag an und ändert weder Zustand noch Zähler.“ E steht im Abschnitt `kern` (`src/kern/kern_abschnitt.gd`) und damit im gesicherten Zustand. Ein Lesen durch Darstellung oder Brennpunkte kann den Zustand also ändern, und die Zahl hängt davon ab, wie oft gelesen wird. Das widerspricht der Lesesichten-Regel (ADR-0005 §3, ADR-0007) und kann Live gegen Wiedergabe auseinanderlaufen lassen. In Produktion tritt der Fall nur auf, wenn Fracht nicht angemeldet ist; das ist ein Verdrahtungsfehler, aber gerade der soll einmal sichtbar werden, nicht je Bild.

**Story-Vorschlag (Engpass):** „Fehlende Fracht-Sicht einmal beim Verdrahten melden, nie beim Lesen“
- AC-1: `paar_sicht` und alle anderen Lesewege von Engpass ändern E nie, auch ohne Lesesicht `fracht` (Wert 0).
- AC-2: Fehlt die Lesesicht `fracht` bei `nach_laden_ableiten` oder bei der Gründung, meldet Engpass `engpass_fracht_sicht_fehlt` genau einmal je Ableitung.
- AC-3: Ein Test liest 1000-mal ohne Fracht-Sicht und prüft E unverändert.
- Abhängigkeiten: keine.

### B11 — Beim Laden ruft der Kern `Besuch.oeffnen_feststellen` nicht auf

**Einordnung: Fehler.** Epic: Simulationskern.

Bestätigt im Code: `Kern._laden_zeiten_uebernehmen` (`src/kern/kern.gd`, um Zeile 1651) ruft `Besuch.laden` und setzt nur `_besuch_setzt_fort = not _besuch.ist_oeffnen(...)`. `oeffnen_feststellen` läuft allein in `_oeffnen_pruefen` (Weg Pausiert nach Öffnen). Der Doc-Kommentar von `Besuch.oeffnen_feststellen` (`src/kern/besuch.gd`) sagt dagegen ausdrücklich: „Gilt für jeden Weg: Laden, Rückkehr aus Pausiert und Rückstand ohne Sichtbarkeitssignal.“ Folge: Ein Kaltstart nach langer Pause schreibt `zuletzt_aktiv` nicht neu, zählt keinen neuen Besuch und öffnet kein Nachweis-Fenster. Auf dem Zielgerät ist das kein Randfall: Safari verwirft Tabs im Hintergrund, die Rückkehr ist dann ein Laden (vgl. host/022, B19). Die Besuchsgrenze für Brennpunkte stimmt nach einem solchen Laden zwar (sie wird auf die Log-Länge gesetzt), aber Besuchsnummer, `zuletzt_aktiv` und Fenster nicht.

**Story-Vorschlag (Simulationskern):** „Ein Laden mit Öffnen stellt den Besuch fest und öffnet das Fenster“
- AC-1: Lädt der Kern einen Stand, bei dem `uhr − zuletzt_aktiv ≥ besuch_pause_s` gilt, ruft er `Besuch.oeffnen_feststellen` genau einmal: `zuletzt_aktiv` wird mit der Uhr geschrieben, die Besuchsnummer steigt um 1.
- AC-2: Danach öffnet der Kern das Fenster mit der Zielzeit genau einmal, und zwar erst nach `zielzeit_uebernehmen` und dem Neubau des Fensterzustands (die Reihenfolge ist in der Story festzulegen, Fenster gilt nach dem Neubau als geschlossen).
- AC-3: Setzt derselbe Besuch fort, schreibt der Kern nichts und öffnet kein Fenster; Prüfsumme in beiden Fällen gleich wie ohne den Aufruf.
- Abhängigkeiten: simulationskern/062 (Complete), spielstand/030 (Complete). Vorher prüfen, ob ein Nachweis-Test das heutige Verhalten festschreibt.

### B12 — Grenzen-Ableitung zählt nur Spielerkommandos, nicht die Journal-Wiedergabe

**Einordnung: Schuld (Wortlaut), kein Code-Handlungsbedarf.** Epic: Simulationskern.

`KommandoLog.besuch_beginn_ableiten` zählt nur Spielerkommandos ohne Platzhalter. Der Kern ruft die Ableitung nach `_log_aus_stand_fuellen` und vor der Journal-Wiedergabe auf (`kern.gd`, um Zeile 1515). Journal-Kommandos kommen danach ans Ende des Logs und liegen damit immer innerhalb der Grenze; sie werden nur nicht zum Verlängern des Besuchs nach vorn benutzt. Das ergibt höchstens einen kürzeren Besuch, und ein Brennpunkt gilt dann früher wieder als gemeldet, nie fälschlich als bearbeitet. Genau diese sichere Richtung nennt ADR-0005 §7 (Nachtrag 2026-12-15, Punkt 3). Der ADR-Text spricht aber von „Einträgen“, der Code von Spielerkommandos.

**Entscheidung:** Der Code bleibt. Der ADR-Wortlaut wird beim nächsten ADR-0005-Nachtrag auf „Spielerkommandos ohne Platzhalter; Journal-Kommandos zählen nicht zur Ableitung, liegen aber nach ihr“ angeglichen. Keine eigene Story; der Satz geht mit dem Nachtrag aus B4 mit (Freigabe des Nutzers).

### B15 — `bm_ohne_nachweis` fehlt in der Lesesicht; `eingriffe_nachweis_max` für Brennpunkte nicht lesbar

**Einordnung: Schuld (fehlender Leseweg).** Epic: Brennpunkte, mit Abhängigkeit zum Epic Nachweis. **Gegen den Code nicht mehr geprüft (offen).**

Nach dem Befundtext fehlen zwei Dinge: ein Flag aus dem Nachweis und ein Klasse-A-Grenzwert. Der Grenzwert ist Regeldaten und gehört nach ADR-0004 über den Regeldaten-Leser beim Aufbau an Brennpunkte, nicht über eine Kern-Story. Das Flag `bm_ohne_nachweis` kann nur der Nachweis liefern; der Nachweis hat aber noch keine Stories mit Code. Eine Kern-Story wäre hier der falsche Ort.

**Story-Vorschläge:**
1. (Brennpunkte) „Brennpunkte liest `eingriffe_nachweis_max` aus den Regeldaten“ — AC-1: Der Wert kommt beim Aufbau aus den Regeldaten, ohne Konstante im Code. AC-2: Ein fehlender oder ungültiger Wert lässt den Start scheitern wie bei den übrigen Klasse-A-Werten. Abhängigkeiten: keine.
2. (Nachweis, beim `/create-stories nachweis` aufnehmen) „Lesesicht `nachweis` liefert `bm_ohne_nachweis`“ — AC-1: Die Lesesicht trägt das Flag je Maßnahme nach Nachweis-GDD. AC-2: Brennpunkte liest es über das `LesesichtRegister`. Abhängigkeit: Epic Nachweis; bis dahin bleibt brennpunkte/015 in diesem Punkt offen.

## Teil 2: Messbefunde (S20-A3)

Grundsatz: Der Nutzer hat am 2026-12-15 entschieden, nicht gemessene Gerätechecks als erfolgreich anzunehmen, und am 2026-12-16 auf die echten Messungen zu host/022 und host/023 verzichtet. Diese Datei erfindet keine Messwerte. Wo nur Chromium gemessen ist, gilt das Urteil für Chromium; Safari bleibt Annahme und wird an Prüfpunkt A als solche geführt.

### B24 — Urteil der Messseite zu host/020 bei 9,8 Hz; kann host/021 als „nicht nötig“ schließen?

Nachweis: `production/qa/evidence/host-spike-process-takt-evidence.md` und `host-process-takt-chrome.json`. Gemessen in Chromium mit `low_processor_mode` an: ohne Zeichnen Median 50,0 /s (Bezug 50,0), mit Zeichnen Median 9,8 /s. Der Bezugswert des Falls mit Zeichnen ist ebenfalls 9,8 (im Fall mit Deckel 9,9). Die Messseite vergleicht also gegen einen Bezug, der praktisch dem eigenen Messwert entspricht; ob der Bezug ohne `low_processor_mode` gemessen wurde, geht aus der Datei nicht hervor (offen). Das Urteil „voller Takt“ für den Fall mit Zeichnen ist deshalb **nicht belastbar**, und der Fall „mit Zeichnen, Deckel“ trennt nichts, weil die Grundrate schon am Deckel 10 liegt.

**Entscheidung:** host/021 baut eine Rückfallregel für den Fall, dass `low_processor_usage_mode` den `_process`-Takt drosselt. Diese Frage beantwortet der Fall **ohne Zeichnen**: Mit `low_processor_mode` an läuft `_process` mit 50 /s wie der Bezug. Der Modus drosselt den Takt also nicht. Die 9,8 /s mit Zeichnen sind Zeichenkosten im headless Chromium (Software-Rendering), nicht Wirkung des Modus; eine Rückfallregel, die den Modus abschaltet, würde daran nichts ändern, weil dann mehr gezeichnet wird, nicht weniger. **Damit trägt das Schließen von host/021 als „nicht nötig“ für Chromium**, mit zwei Bedingungen:
1. `/story-done` stützt den Abschluss ausdrücklich auf den Fall ohne Zeichnen, nicht auf das Urteil der Messseite bei 9,8 /s, und nennt das 9,8-Urteil als nicht aussagekräftig.
2. Der Safari-Teil ist nach Nutzerentscheidung vom 2026-12-15 angenommen. Die Revisionsprüfung an Prüfpunkt A bleibt bestehen: Zeigt Safari ohne Zeichnen nicht den vollen Takt, wird host/021 wieder geöffnet. Der 30-Hz-Deckel aus host/023 bleibt Reserve.

Folge für die Messseite (kein Sprint-20-Muss): Der Bezug muss je Fall mit `low_processor_mode` aus gemessen werden, sonst ist jedes Urteil „voller Takt“ selbstbestätigend. Vorschlag als Punkt für die nächste Gerätesitzung, keine eigene Story.

### B22 — Schwellen aus schiffe/033

**Gegen die Story-Datei nicht mehr geprüft (offen); Grundlage ist der Befundtext.** Gemessen: `ereignisse_pro_tag` 40,4 gegen den Platzhalter 26 000, `anteil_schiffe_pm` 1000 gegen 700.

**Entscheidung:** Keine neuen Schwellen in Sprint 20. Beide Platzhalter bleiben Platzhalter. Begründung: 40,4 Ereignisse je Tag stammen aus einem kleinen Szenario und sagen über die Last bei SZ-M nichts; der Wert liegt weit unter der Obergrenze und besteht. `anteil_schiffe_pm` 1000 ‰ entsteht, weil im Messszenario praktisch nur Schiffe Ereignisse erzeugen; die Schwelle 700 ‰ ist nur in einem Lauf mit allen Systemen sinnvoll. Ein Überschreiten in einem Ein-System-Lauf ist kein Befund gegen das Budget. Die endgültigen Werte setzt die Messung `simulationskern/044` mit allen Systemen (Gerätestory, Prüfpunkt A). schiffe/033 bleibt Complete; die AC-Zeile gilt als „gemessen, Schwelle vorläufig“. Den Widerspruch „schiffe/033 Complete, Abhängigkeit simulationskern/044 Ready“ löst S20-A1, nicht diese Aufgabe.

### B21 — Profil von `fracht_entsteht` in Chromium

Gemessen: Chromium Maximum 19 000 µs gegen `c_max_us` 2000; Safari nur mit 1-ms-Auflösung (Safari-Maximum nach Nutzerentscheidung angenommen).

**Einordnung: offenes Risiko, noch kein Budgetbruch entschieden.** Ein Einzelmaximum im headless Chromium kann Aufwärmen (JIT, erstes Wegplan-Bauen) oder Speicherbereinigung sein; ein Mittelwert oder Perzentil fehlt im Befund. Ohne Profil ist weder „Budget verletzt“ noch „Ausreißer“ belegbar.

**Story-Vorschlag (Fracht, Typ Logic/Messung, Chromium über das Playwright-Plugin):** „Profil von `fracht_entsteht` in Chromium“
- AC-1: Ein Messlauf in Chromium liefert für `fracht_entsteht` Median, 99. Perzentil und Maximum, getrennt nach den ersten 100 Aufrufen und dem Rest.
- AC-2: Für Aufrufe über `c_max_us` gibt der Lauf die Teilzeiten aus (Wegplan-Neurechnung, Ziehen, Einreihen) und benennt den Anteil.
- AC-3: Ergebnis als Nachweis in `production/qa/evidence/`; liegt das 99. Perzentil über `c_max_us`, geht ein Befund an den technical-director, sonst gilt das Maximum als Aufwärm-Ausreißer und Prüfpunkt A prüft nur noch Safari.
- Abhängigkeiten: B18 (Messbau), damit der Lauf nicht im Testbau misst.

### B18 — `kern_klasse_b.json` im Host und Messbau-Preset

**Einordnung: Fehler gegen ADR-0003 („Messbau an“) und ADR-0001 Nachtrag Klasse-B-Werte.** Epic: Host. Nach dem Befund lädt der Host `kern_klasse_b.json` nirgends, die Kostensonde entsteht im Spiel nicht, und das Messbau-Preset schließt `tests/*` aus, sodass Messszenen nur im Testbau laufen. Messwerte aus dem Testbau tragen Invariantenprüfung und Seams mit und sind für Budgets nicht gültig. Das betrifft auch B8 (`einreihen_messung_setzen` im Messbau nicht eingeschaltet) und B21.

**Entscheidung:** `tests/*` wird nicht ins Messbau-Preset aufgenommen, weil damit gdUnit und Testfixtures in einen Export gelangen. Stattdessen wandern die Messszenen, die im Messbau laufen sollen, unter den Code-Root (Vorschlag `src/host/messbau/`), geschützt durch das Feature-Tag `messbau` wie `MessbauSteuerung`.

**Story-Vorschlag (Host):** „Messbau lädt Klasse-B-Werte und baut die Kostensonde“
- AC-1: Der Host liest `kern_klasse_b.json` beim Start und übergibt die Werte über die vorgesehenen Setter vor dem ersten `zeit_pruefen()`; fehlt die Datei, scheitert der Start mit Grund.
- AC-2: Im Messbau erzeugt der Host die `EreignisKostenSonde` und schaltet `einreihen_messung_setzen(true)`; im Spieler-Preset gibt es weder Sonde noch Uhrlesung.
- AC-3: Die Messszenen laufen aus dem Messbau-Export (ohne `tests/*`), belegt durch einen Chromium-Lauf mit Nachweis in `production/qa/evidence/`.
- Abhängigkeiten: keine; vor dem Fracht-Profil (B21) und vor `simulationskern/044`.

## Teil 3: Weitere offene Befunde (Sammelliste)

| Befund | Einordnung | Empfänger und Vorschlag |
|--------|------------|-------------------------|
| B8: 058 AC-8 ohne Messwert am echten Fracht | Schuld | geht in den Story-Vorschlag zu B18 (AC-2) auf; Wert an Prüfpunkt A |
| B10 und „`takt_teile` leer, Takt-Brennpunkt mit Schwere 0“ | Schuld, derselbe Befund | Backlog-Story Brennpunkte-Adapter im Host (wie in Sprint 19 vorgeschlagen); hängt am Epic Einstieg (S20-A5), weil der Host erst dann Systeme startet |
| B13: Nutzdaten-Schlüssel `hafen` und `haefen` nur angenommen | Schuld | mit den Investitionen-Stories prüfen; Vertrag der Nutzdaten gehört in das Investitionen-GDD |
| B14: `lesen()` ohne Schutz, Kopfzeile über 120 Zeichen | Schuld, gering | lead-programmer, beim nächsten Anfassen von brennpunkte/011 |
| B17: `assert` mit Seiteneffekten in Testhilfen | Fehler in Testcode, ohne Wirkung auf das Spiel | lead-programmer; kleine Story „Seiteneffekte aus `assert` in `sz_m.gd` und `sz_fabrik.gd` lösen“, AC: alle Aufrufe stehen vor dem `assert`, Suite grün |
| B19, B20: host/022, host/020, host/023 Safari angenommen | durch Nutzerentscheidung geschlossen | host/022 und host/023 ohne Messung (2026-12-16); host/020 Safari bleibt Prüfpunkt A; Timer-Sicherung aus host/022 bleibt Pflicht |
| B23: Startweg im Host ohne Aufrufer | Fehler, gleiche Ursache wie B2 | producer, Epic Einstieg (S20-A5) |
| Commit `786d35f8`: Design-Zeile nennt `design/gdd/brennpunkte.md` statt `brennpunkte-und-massnahmen.md` | kein Handlungsbedarf am Commit | Historie bleibt; falls eine Story-Datei den falschen Pfad trägt, korrigiert der producer sie beim nächsten Anfassen |
| brennpunkte/018: 1000 Lesungen nur nach jedem 50. Ereignis, Engpass erst nach dem Lauf angelegt | Schuld (AC-Abweichung) | Die Lesedichte ist als Laufzeit-Kompromiss vertretbar, wenn die Story sie als Abweichung nennt. Dass der Engpass erst nach dem Lauf entsteht, schwächt den Beweis: Engpass-Befunde laufen dann nicht durch den Determinismus. Vorschlag: Folge-AC in einer Brennpunkte-Story „Engpass entsteht während des Laufs“, sobald der mögliche Fehler unten geklärt ist |
| Möglicher Fehler: Ein während des Laufs angelegter Stau lässt echte Schiffe `engpass_freigabe_ohne_kai` melden (E steigt, Häfen 3 und 4) | **Fehlerverdacht, nicht geprüft (offen)** | Story-Vorschlag (Engpass, Integration): „Stau während des Laufs ohne `engpass_freigabe_ohne_kai`“ — AC-1: Reproduktion mit BM-1 und echten Schiffen; AC-2: Ursache benannt (Engpass oder Schiffe); AC-3: E steigt im Lauf nicht. Bahn B darf dafür nicht in `src/systeme/engpass` oder `schiffe` schreiben, sondern meldet |
| GDD Wirtschaft: Startsekunden-Regel (Ablieferung bei +0 zählt nicht) fehlt | GDD-Lücke | game-designer, mit S20-A4 |

## Teil 4: Zusammenfassung der Story-Vorschläge für `/create-stories`

| Epic | Titel | Typ | Abhängigkeit | Vorrang |
|------|-------|-----|--------------|---------|
| Simulationskern | Ein Laden mit Öffnen stellt den Besuch fest und öffnet das Fenster (B11) | Logic | keine | hoch |
| Simulationskern | Determinismus durch den echten Kern, mit E2E-Kette (B6) | Integration | wirtschaft/026 | hoch |
| Host | Messbau lädt Klasse-B-Werte und baut die Kostensonde (B18, B8) | Integration | keine | hoch |
| Engpass | Fehlende Fracht-Sicht einmal beim Verdrahten melden (B9) | Logic | keine | mittel |
| Engpass | Stau während des Laufs ohne `engpass_freigabe_ohne_kai` (Verdacht) | Integration | keine | mittel |
| Fracht | Profil von `fracht_entsteht` in Chromium (B21) | Logic/Messung | Host-Messbau-Story | mittel |
| Simulationskern | Testbau meldet verworfene Verlegung im Folgeplan (B4) | Logic | keine | niedrig |
| Brennpunkte | `eingriffe_nachweis_max` aus den Regeldaten (B15) | Logic | keine | niedrig |
| Nachweis | Lesesicht liefert `bm_ohne_nachweis` (B15) | Logic | Epic Nachweis | mit `/create-stories nachweis` |
| Testhilfen | Seiteneffekte aus `assert` lösen (B17) | Config | keine | niedrig |

Dazu ein ADR-0005-Nachtrag (Muster „neue Nummer“ beim Verlegen, B4; Wortlaut der Besuchsgrenzen-Ableitung, B12). Er braucht die Freigabe des Nutzers und wird nicht in dieser Aufgabe geschrieben.

## Offen gebliebene Prüfungen

- B15: Befund gegen den Code von brennpunkte/015 nicht geprüft.
- B22: Story-Datei schiffe/033 nicht gelesen; Entscheidung beruht auf dem Befundtext.
- B24: Ob der Bezugswert der Messseite mit `low_processor_mode` aus gemessen wurde, geht aus dem Nachweis nicht hervor; die Entscheidung stützt sich deshalb auf den Fall ohne Zeichnen.
- Verdacht `engpass_freigabe_ohne_kai`: nicht reproduziert.
