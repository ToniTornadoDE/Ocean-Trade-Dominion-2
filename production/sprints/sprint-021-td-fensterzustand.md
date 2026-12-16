# Sprint 21: Fensterzustand nach einem Laden mit Öffnen (TD-Einordnung zu Befund B11, Story simulationskern/065 AC-2)

> **Variante A übernommen am 2026-12-16 (Nutzerfreigabe).** Gemeint ist Variante A der Nutzerfrage, „Abschnitt `fenster` v2“; in §4 unten heißt dieser Weg **Variante B2**. Der formatfreie Weg, der in §4 „Variante A“ heißt (Ableitung aus Marke und Log, `log_beginn`-Regel), ist damit nicht gewählt, und der Entwurf „nur für Variante A“ entfällt. Eingetragen in ADR-0001 Entscheidung 3 und ADR-0002 §8 und §9 (Nachtrag 2026-12-16), zusammen mit der immer geltenden Pflicht aus §9 Schritt 11 (Journal-Marke, B11-F). Story: simulationskern/067; 065 AC-2 nach Empfehlung (a) umformuliert.

Stand: 2026-12-16. Verfasst vom technical-director. Grundlage: der Code auf `main` bei `a3bf2d4f` mit den offenen Änderungen der Story 065 im Arbeitsbaum. Gelesen wurden ADR-0001 (Entscheidung 3 und Key Interfaces), ADR-0002 (§6 bis §9) und ADR-0005 (§2), jeweils abschnittsweise. Dazu `src/kern/kern.gd`, `src/kern/fenster.gd`, `src/kern/zwischenstand_ablauf.gd`, `src/kern/kern_abschnitt.gd`, `src/kern/kommando_log.gd`, `src/kern/journal_wiedergabe.gd`, `src/spielstand/abschnitt_migration.gd`, `src/spielstand/log_abschnitt_leser.gd` und `src/spielstand/spielstand.gd`.

Dieses Dokument enthält Einordnung und Entwürfe. Es ändert weder ADR noch GDD noch Code. Jeder ADR- oder GDD-Wortlaut unten ist ein Entwurf und braucht die Freigabe der nutzenden Person.

---

## 1. Prüfung des Befunds

### 1.1 Was stimmt

Der Befund aus den Completion Notes von 065 stimmt im Ergebnis.

- `Fenster._offen` wird nur in `Fenster.anlegen` auf `true` gesetzt. Einziger Aufrufer im Laufweg ist `ZwischenstandAblauf._zwischenstand_anlegen`, also der erste Eingriff eines Besuchs (`senden`) oder die Wiedergabe (`wiedergeben`).
- Der Kern legt bei jedem Laden ein neues `Fenster` an: `_auf_laden_bereit` ruft `_maschine_bauen(true, ...)`, das ruft `_besuch_verdrahten`, und dort entsteht `Fenster.new(...)`. Nach dem Neubau ist das Fenster geschlossen.
- Deshalb kehren `Fenster.zielzeit_uebernehmen` (Story spielstand/030) und `Fenster.oeffnen` (Story 065) in `_laden_zeiten_uebernehmen` und `_laden_oeffnen_feststellen` sofort und ohne Wirkung zurück. Der Kern schreibt keine Zielzeit und meldet dem Nachweis kein `zielzeit_bestaetigt`.
- `_fenster_abschnitt_anhaengen` sichert nur `NachweisPort.fensterdaten_lesen()`. Das ist ein Wertbaum, der für den Kern opak ist (ADR-0001 Entscheidung 3, „Fensterdaten und Neuladen“).
- Nach einem Kaltstart ist die `KontrollVerwaltung` leer, weil `_verwaltung_behalten` nur beim Neuladen des laufenden Standes greift (ADR-0002 §6, Nachtrag vom 2026-12-14, AC-B6).

### 1.2 Was am Befund zu kurz greift

**(i) Der Fensterzustand liegt implizit schon auf der Platte.** Es fehlt ein eigenes Feld, nicht die Information:

| Feld | Quelle im Platz bzw. im Ladeergebnis |
|---|---|
| `t_z` | Zeitstempel des Kommandos mit `nutzdaten["zwischenstand_hier"]` (`ZwischenstandAblauf.NUTZ_MARKE`) |
| `max_s` | Wert der Marke (festgeschriebenes `fenster_max_s`) |
| letzter Eingriff | größter Zeitstempel eines Spielerkommandos nach der Marke mit `eingriff_id` ≠ `Kennungen.KEIN_EINGRIFF` und `verworfen` = false (dieselbe Regel wie in `ZwischenstandAblauf.wiedergeben`) |
| `t_ende` | `LadeErgebnis.zielzeit`, wenn ≥ `t_z` (Store `klein`) |
| offen? | `t_z + max_s > kopf.spielzeit_s` und keine Zielzeit im Bereich `t_z ≤ zielzeit ≤ kopf.spielzeit_s` |

Geprüft: `KommandoLog.ab` schreibt `nutzdaten` in den Abschnitt `log`. `LogAbschnittLeser._kommando_lesen` geht über `JournalWiedergabe.kommando_lesen`, und das liest `nutzdaten` zurück. Die Marke übersteht also den Weg über den Platz. Beim Sichern steht der Log-Index des offenen Zwischenstands in `KontrollVerwaltung.log_starts()`. Damit gilt `log_beginn ≤ Markenindex` (`KernAbschnitt.log_beginn_berechnen`), und der markierte Eintrag liegt im gesicherten Log.

**(ii) Die Ableitung trägt nur über einen Kaltstart.** Nach dem Kaltstart ist die Verwaltung leer. Beim nächsten Sichern sind die `starts` leer, und `log_beginn_berechnen` liefert `clampi(log_ende, boden, log_ende) = log_ende`. Der Abschnitt `log` wird leer, die Marke ist weg. Ein zweiter Kaltstart, während dasselbe Fenster offen ist, verliert den Fensterzustand wieder. Formatfrei bleibt die Ableitung nur, wenn der Markenindex des offenen Fensters in `_log_beginn_bestimmen` als Start mitzählt. Das ändert die GDD-Formel aus Kern Regel 14 bzw. Spielstand Regel 14 („kleinster Start eines Zwischenstands, kleinster Start eines offenen Auftrags“).

**(iii) Neuer, breiterer Befund (B11-F): Der Journal-Schwanz legt kein Fenster an.** `ZwischenstandAblauf.wiedergeben` hat in `src/` keinen Aufrufer. Es wird nur in drei Integrationstests gerufen (`simulationskern_hauptwert_marke_test.gd`, `simulationskern_zielzeit_haengt_test.gd`, `simulationskern_besuch_fenster_test.gd`). Schritt 11 (`Kern._nachholen_beginnen`) ruft `JournalWiedergabe.anwenden` bzw. `RegelWechsel.journal_anwenden`. Keiner von beiden wertet die Marke aus, ruft `zwischenstand_angelegt` oder legt das Fenster an. Steht der erste Eingriff eines Besuchs nur im Journal hinter `log_ende`, entsteht das Fenster auf keinem Ladeweg neu. Auf dem Zielgerät ist das der häufige Fall: Der Eingriff wird sofort ins Journal geschrieben, der Platz erst später am Ereignisrand, und Safari verwirft den Tab im Hintergrund.

Story 028 belegt „Fall 2“ (Neuladen ohne neuen Platz, gleiches Fensterende) über `ZwischenstandAblauf.wiedergeben` im Testgerüst, nicht über `Kern.laden_starten`. Dieser Beleg deckt den Weg durch den echten Kern also nicht ab. Das passt zu Befund B6 aus Sprint 20 (Determinismus nur auf Systemebene bewiesen).

**(iv) Reihenfolge.** `_laden_oeffnen_feststellen` läuft heute in Schritt 7 (`_auf_laden_bereit`), also vor der Wiedergabe in Schritt 11. Auch mit einem korrekt aufgebauten Fensterzustand träfe `Fenster.oeffnen` ein Fenster, das erst danach aus dem Journal entsteht, oder es verpasste eines, das die Wiedergabe schließt. Richtig ist diese Folge:

1. Schritt 7: Fensterzustand aus dem Platz aufbauen.
2. `zuruecksetzen(fensterdaten)`.
3. Schritt 11: Journal mit Marken wiedergeben (Fenster anlegen oder schließen wie live).
4. `zielzeit_uebernehmen(LadeErgebnis.zielzeit)`.
5. `Besuch.oeffnen_feststellen(uhr)`.
6. Bei true `Fenster.oeffnen(zielzeit)`.
7. Danach erst die erste Abfrage `naechste_grenze_s()` und das Nachholen.

ADR-0001 Entscheidung 3 verlangt `zielzeit_bestaetigt` „nach `zuruecksetzen` und vor der ersten Abfrage der Grenze“. Die Wiedergabe in Schritt 11 fragt die Grenze heute nicht (`JournalWiedergabe.anwenden`). Bei einem Umbau auf `ZwischenstandAblauf.wiedergeben` muss das so bleiben, oder die ADR-Regel braucht einen Nachtrag.

**(v) Abweichung zur ADR.** ADR-0001 Entscheidung 3 („Fensterdaten und Neuladen“) sagt, der Kern lege die Fensterdaten „mit den Zwischenständen und Kontrollaufträgen in `verwaltung` ab“. Der Code schreibt nur den eigenen Abschnitt `fenster` (Story 055 AC-B5) und keine Zwischenstände. Diese Abweichung ist bekannt. Sie ist der Grund, warum nach einem Kaltstart nichts vom Fenster übrig ist außer Marke und Zielzeit.

### 1.3 Ergebnis Teil 1

- **Befund bestätigt:** Nach einem Laden mit Öffnen öffnet kein Fenster mit der Zielzeit. Das gilt für den Platz-Weg (Fensterzustand nicht im Platz) und, unabhängig davon, für den Journal-Weg (B11-F, Marke im Journal wird nicht ausgewertet).
- **Weg ohne Formatänderung:** Es gibt ihn, aber nur mit drei Bausteinen:
  1. Ableitung aus Marke und Log im Platz.
  2. Auswertung der Marke im Journal-Schwanz.
  3. Der Fensterstart zählt in `log_beginn` mit.

  Baustein 3 ist eine Regeländerung (GDD Regel 14, ADR-0002 §6). Er ist kein Formatwechsel, braucht aber trotzdem einen Nachtrag und die Freigabe.
- **Ableitung aus den Nachweis-Fensterdaten:** abgelehnt. Die Daten sind laut `NachweisPort` (ADR-0001 Key Interfaces) für den Kern opak. Liest der Kern darin `t_z` oder `t_ende`, macht das den Nachweis zur Quelle für Kernzustand, und die Abhängigkeit kehrt sich um. Den letzten Eingriff und `max_s` enthalten sie ohnehin nicht verlässlich.
- **Grenzfall ohne Lösung auf beiden Wegen:** Ein Fenster, dessen Zwischenstand durch einen dritten verdrängt wurde, hat nach dem Laden keinen Kontrollverlauf mehr (`zwischenstand_fehlt`, AC-B15). Das ist heutiges, akzeptiertes Verhalten. Das Fenster selbst (Ende und Zielzeit) ist davon nicht betroffen.

---

## 2. Empfehlung zu Story 065

**Empfehlung: (a) 065 schließen, AC-2 umformuliert, plus neue Story simulationskern/067.**

Begründung:

- AC-1, AC-3 und AC-4 sind erfüllt und getestet (9 Fälle in `tests/unit/simulationskern/simulationskern_laden_oeffnen_test.gd`). Der Besuch, also der Kern von B11, ist behoben.
- Die Wirkung auf das Fenster hängt an einer Architekturentscheidung (Ladereihenfolge, `log_beginn`-Regel oder Platzformat) und am neuen Befund B11-F. Beides liegt außerhalb des Zuschnitts von 065 („Laden mit Öffnen stellt Besuch fest“).
- Lässt man 065 offen (b), bleibt eine Story mit drei erledigten ACs bis zu einer ADR-Freigabe offen. Das verdeckt im Sprintstand, was geliefert ist, und es lädt dazu ein, die Formatfrage im Rahmen einer Besuchs-Story zu entscheiden.

Bedingungen für das Schließen:

- AC-2 erhält diesen Wortlaut (Entwurf):
  > **AC-2** (umformuliert 2026-12-16, TD) Nach einem Laden mit Öffnen ruft der Kern `Fenster.oeffnen` mit der Zielzeit genau einmal, und zwar nach `zielzeit_uebernehmen` (beobachtet über `Fenster.oeffnen_aufrufe()`). **Eine Wirkung hat der Aufruf noch nicht:** Das Fenster ist nach dem Neubau geschlossen, es wird keine Zielzeit geschrieben. Die Wirkung (Fenster endet an der Zielzeit, Meldung an den Nachweis) und die richtige Stelle des Aufrufs (nach der Wiedergabe in Schritt 11) liefert simulationskern/067.
- Der Kommentar „VORLÄUFIG ohne Wirkung“ an `_laden_oeffnen_feststellen` bleibt stehen und verweist auf 067.
- Der Test „geschlossen, kein zweites Öffnen“ bleibt als Festschreibung des heutigen Zustands. 067 stellt ihn ausdrücklich um (siehe AC-5 unten), damit er nicht stillschweigend weiterbesteht.
- `/story-done` mit dem Ergebnis COMPLETE WITH NOTES, Verweis auf dieses Dokument.

---

## 3. Neue Story: simulationskern/067

**Epic:** Simulationskern. Fenster, Ladereihenfolge und `log_beginn` gehören dem Kern. Der Lesefehler, den eine Story im Spielstand gerechtfertigt hätte, liegt nicht vor: Die Marke kommt beim Lesen zurück (1.2 i). Bei Variante B berührt die Story auch `src/spielstand/abschnitt_migration.gd`.

**Titel:** „Laden baut das Nachweis-Fenster wieder auf, und ein Öffnen beendet es an der Zielzeit“

**Typ:** Integration (Kern und Spielstand über `Kern.laden_starten`). Gate BLOCKING.

**Abhängigkeiten:** simulationskern/065 (Done). Das ADR-Nachtrag-Gate aus Abschnitt 4 muss vor Beginn freigegeben sein.

### Akzeptanzkriterien (Entwurf)

- **AC-1 Platz-Weg.** Ein Platz, gesichert mit offenem Fenster (`t_z`, `max_s`, letzter Eingriff, ohne festes Ende), wird nach einem Kaltstart geladen, mit leerer Verwaltung. Danach gilt `Fenster.ist_offen()`, und `t_z()`, `max_s()` und `grenze_s()` sind gleich wie vor dem Sichern. Der letzte Eingriff ist ebenfalls gleich, beobachtet über ein Öffnen knapp unter und knapp über `fenster_min_s`. Ein Platz mit geschlossenem Fenster (`spielzeit ≥ t_z + max_s` oder Zielzeit im Bereich `[t_z, spielzeit]`) lädt mit geschlossenem Fenster.
- **AC-2 Journal-Weg (B11-F).** Steht der erste Eingriff eines Besuchs nur im Journal hinter `log_ende`, legt die Wiedergabe in Schritt 11 den Zwischenstand und das Fenster an wie live: `zwischenstand_angelegt` und das Fenster mit dem Wert der Marke, nicht mit dem aktuellen Klasse-B-Wert. Bei geänderten Regeldaten entfällt die Neuanlage (Story 041). Ein Fenster aus dem Platz schließt ein Journal-Eingriff eines späteren Besuchs (Form b), genau wie live. Der Beleg läuft über `Kern.laden_starten`, nicht über `ZwischenstandAblauf` direkt.
- **AC-3 Reihenfolge und Wirkung.** Nach einem Laden mit `uhr − zuletzt_aktiv ≥ besuch_pause_s` und offenem Fenster läuft genau diese Folge: Wiedergabe, `zielzeit_uebernehmen`, `Besuch.oeffnen_feststellen`, `Fenster.oeffnen(zielzeit)`, erste Abfrage `naechste_grenze_s()`. Liegt die Zielzeit mindestens `fenster_min_s` nach dem letzten Eingriff, endet das Fenster an `min(zielzeit, grenze_s)`. Die Zielzeit geht über `JournalFrist.klein_schreiben`, und erst nach der Bestätigung erhält der Nachweis `zielzeit_bestaetigt` genau einmal. Setzt derselbe Besuch fort, geschieht nichts (065 AC-3 bleibt gültig).
- **AC-4 Mehrfacher Kaltstart.** Ablauf: Laden, ohne neuen Eingriff sichern, ein zweites Mal laden (zwei Kaltstarts innerhalb desselben offenen Fensters). Danach ist das Fenster weiter offen und hat dieselben Werte wie in AC-1. Variante A belegt dazu: `log_beginn` des zweiten Platzes ≤ Markenindex. Ist das Fenster geschlossen, fällt `log_beginn` wieder nach der heutigen Formel.
- **AC-5 Prüfsumme und Altbestand.** Die Prüfsumme ist mit und ohne Fensteraufbau gleich (das Fenster ist kein Simulationszustand, ADR-0001: „Kein Aufruf ändert Simulationszustand oder Prüfsumme“). Ein Platz aus dem Build vor 067 lädt ohne Fehler: Variante A mit Ableitung, Variante B mit geschlossenem Fenster wie heute. Der Test aus 065 „geschlossen, kein zweites Öffnen“ ist auf das neue Verhalten umgestellt und im Completion-Abschnitt genannt. Die Gesamtsuite ist grün.

Grenzfall, ausdrücklich ausgenommen: Ein Fenster mit verdrängtem Zwischenstand (dritter Zwischenstand) erhält nach dem Laden keinen Kontrollverlauf. Seine Aufträge enden mit `zwischenstand_fehlt` wie heute (AC-B15).

---

## 4. Ist ein ADR-Nachtrag nötig?

**Ja, auf beiden Wegen.** Variante A ändert eine Regel (Ladereihenfolge in ADR-0002 §9, `log_beginn` in ADR-0002 §6 und GDD Regel 14). Variante B ändert das Platzformat. In beiden Fällen braucht ADR-0001 Entscheidung 3 einen Satz zum Fensterzustand. Außerdem fehlt in ADR-0002 §9 die Marke im Journal (Schritt 11). Das ist B11-F und gilt für beide Varianten.

### Variante A: formatfrei (Ableitung aus Marke und Log)

- Was sich ändert: Ableitung beim Laden wie in 1.2 (i). Schritt 11 wertet Marken aus (Umbau auf `ZwischenstandAblauf.wiedergeben` oder eine gleichwertige Stelle in `JournalWiedergabe` bzw. `RegelWechsel`). `_log_beginn_bestimmen` zählt den Markenindex des offenen Fensters als Start.
- Vorteil: kein Versionssprung, keine Migration, keine neuen Golden-Referenzen.
- Nachteile:
  - Der Fensterzustand ist eine Ableitung über drei Stellen (Log, `klein`, `log_beginn`). Eine spätere Änderung an einer der drei bricht ihn still.
  - Die GDD-Formel ändert sich.
  - Bei `log_voll` gilt schon heute die Untergrenze. Ohne `log_voll` hält der Platz das Log ab der Marke, solange das Fenster offen ist. Das sind höchstens `fenster_max_s` Spielsekunden Kommandos, also klein.

### Variante B: mit Formatänderung (Fensterzustand explizit im Platz)

- **B1, wie im Auftrag gefragt: Abschnitt `kern`, Version 3 auf 4.** Abgeraten. `kern` steht in `Pruefsumme.ZAEHLENDE_ABSCHNITTE`, und das Versionswort geht in die Prüfsumme ein (ADR-0002 §6, Version 3). Ein Sprung auf 4 ändert die Prüfsumme jedes Platzes und macht alle Golden-Run- und Prüfsummen-Referenzen neu nötig. Das geschieht für einen Wert, der laut ADR-0001 die Prüfsumme gerade nicht berühren darf. Den Weg über die reine Platz-Sicht (wie Seed und Log-Grenzen) gibt es zwar, aber der Versionssprung bleibt.
- **B2, empfohlen falls Variante B: Abschnitt `fenster`, Version 1 auf 2.** `fenster` zählt nicht zur Prüfsumme und gehört schon heute dem Kern (`Kern.FENSTER_SCHLUESSEL`, `Kern.FENSTER_VERSION`). Version 2 trägt `{"kern": [t_z, max_s, letzter_eingriff_s, t_ende], "nachweis": <Wertbaum wie bisher>}`. Ohne offenes Fenster steht `"kern": []`. Migration 1 → 2 in `AbschnittMigration._fenster`: `{"kern": [], "nachweis": wert}`. Das ist eine echte Kette nach §8, keine Toleranz. Ein älterer Platz lädt mit geschlossenem Fenster wie heute. Die Journal-Marke (B11-F) braucht es trotzdem.

### Empfehlung zum Weg

**Variante B2.** Ein explizites Feld ist einfacher zu testen und hält dauerhaft. Es hängt nicht an `log_beginn` und nicht an der GDD-Formel. Die Kosten sind klein: eine Migration, die nur einpackt, und keine Prüfsummen-Folgen. Variante A ist zulässig, wenn die nutzende Person jede Formatänderung vor dem MVP vermeiden will. Dann muss AC-4 streng belegt werden. Die Entscheidung liegt bei der nutzenden Person.

### Entwurfswortlaut für den Nachtrag (Variante B2)

**ADR-0001, Entscheidung 3, nach „Fensterdaten und Neuladen“ (Nachtrag 2026-12-xx, Entwurf):**

> **Fensterzustand im Platz (Nachtrag 2026-12-xx, simulationskern/067; Befund B11).** Der Kern sichert den Zustand des offenen Fensters selbst, getrennt von den Fensterdaten des Nachweises: `t_z`, das festgeschriebene `fenster_max_s`, den letzten Eingriff des Besuchs und ein festes `t_ende` (−1 ohne). Ohne offenes Fenster ist der Eintrag leer. Beim Laden baut der Kern das Fenster aus diesem Eintrag auf, vor `zuruecksetzen(fensterdaten)`. Danach legt die Wiedergabe des Journals in Schritt 11 (ADR-0002 §9) für jeden Eintrag mit der Marke `zwischenstand_hier` Zwischenstand und Fenster an wie live. Erst nach der Wiedergabe ruft der Kern `zielzeit_bestaetigt` mit `LadeErgebnis.zielzeit` (über `Fenster.zielzeit_uebernehmen`), stellt mit `Besuch.oeffnen_feststellen` ein Öffnen fest und ruft bei einem Öffnen `Fenster.oeffnen` mit der Zielzeit. Dann fragt er `naechste_grenze_s()` zum ersten Mal. Der Fensterzustand ist kein Simulationszustand und geht nicht in die Prüfsumme ein. Die Fensterdaten des Nachweises liest der Kern weiterhin nicht. Ein verdrängter Zwischenstand wird beim Laden nicht neu angelegt; seine Aufträge enden mit `zwischenstand_fehlt`.

**ADR-0002, §8 bzw. §6, neuer Absatz (Nachtrag 2026-12-xx, Entwurf):**

> **Abschnitt `fenster`, Version 2 (Nachtrag 2026-12-xx, simulationskern/067).** Der Abschnitt `fenster` gehört dem Kern und zählt nicht zur Prüfsumme. Ab Version 2 ist er eine Tabelle mit zwei Einträgen: `kern`, eine Liste `[t_z, fenster_max_s, letzter_eingriff_s, t_ende]` oder leer ohne offenes Fenster, und `nachweis`, die Fensterdaten des Nachweises als Wertbaum wie in Version 1. Die Migration 1 → 2 legt `{kern: [], nachweis: <Wert der Version 1>}` an. Ein Platz der Version 1 lädt also mit geschlossenem Fenster, wie vor diesem Nachtrag. Fehlt der Abschnitt, gilt dasselbe. Eine Version über 2 heißt „Bitte aktualisieren“ (§8).

**ADR-0002, §9, Schritt 11, Ergänzung (Entwurf, gilt für beide Varianten):**

> Die Wiedergabe wertet die Marke `zwischenstand_hier` aus und legt Zwischenstand und Fenster unmittelbar vor dem markierten Eintrag an, mit dem Wert der Marke (ADR-0001 Entscheidung 3). Bei geänderter Regeldaten-Version entfällt die Neuanlage. Nach der Wiedergabe folgen Zielzeit, Feststellen des Öffnens und `Fenster.oeffnen`, dann das Nachholen.

**Entwurf nur für Variante A (statt der beiden Format-Absätze):**

> **Fensterstart in `log_beginn` (Nachtrag 2026-12-xx, simulationskern/067).** Solange ein Fenster offen ist, zählt der Log-Index seines markierten Eintrags als Start im Sinne von Regel 14, auch wenn die Verwaltung keinen Zwischenstand dazu hält (nach einem Kaltstart). Beim Laden leitet der Kern das Fenster aus dem letzten markierten Eintrag des Abschnitts `log` ab: `t_z` ist sein Zeitstempel, `fenster_max_s` der Wert der Marke, der letzte Eingriff der größte Zeitstempel eines nicht verworfenen Spieler-Eingriffs ab der Marke, `t_ende` die Zielzeit aus `klein`, wenn sie ≥ `t_z` ist. Offen ist das Fenster, wenn `t_z + fenster_max_s` nach der Spielzeit des Platzes liegt und keine Zielzeit in `[t_z, Spielzeit]` fällt. GDD-Folge: Kern Regel 14 bzw. Spielstand Regel 14 erhalten „kleinster Start eines offenen Fensters“.

### Validierung

Die Entscheidung war richtig, wenn:

- 067 AC-1 bis AC-5 über `Kern.laden_starten` grün sind, ohne dass sich eine Golden-Prüfsumme ändert.
- der Test aus 028 „Fall 2“ zusätzlich über den echten Kern läuft.
- kein späterer Befund einen Fensterverlust nach einem Kaltstart meldet.

---

## 5. Kurzfassung

- Befund B11 (Fenster): bestätigt. Ursache ist nicht nur der fehlende Platz-Eintrag, sondern auch die Journal-Wiedergabe ohne Marke (B11-F, neu) und der zu frühe Aufruf in Schritt 7.
- Weg ohne Formatänderung: Es gibt ihn (Marke im Log plus `klein`), aber nur mit einer Änderung der `log_beginn`-Regel. Die Nachweis-Fensterdaten scheiden als Quelle aus (opak).
- Story 065: (a) schließen mit umformuliertem AC-2.
- Neue Story: simulationskern/067, 5 ACs, Typ Integration.
- ADR-Nachtrag: ja. Empfohlen: Abschnitt `fenster` v1 auf v2 mit Migration. Nicht `kern` 3 auf 4 (Prüfsummen-Folgen).
