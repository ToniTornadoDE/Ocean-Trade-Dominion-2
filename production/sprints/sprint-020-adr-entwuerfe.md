# Sprint 20 — ADR-Nachträge als Entwurf (S20-A7, B4/B12) und Einordnung wirtschaft/027

Übernommen in ADR-0005 am 2026-12-16 (Nutzerfreigabe)

Stand: 2026-12-16. Verfasst vom technical-director. **Status beider Nachträge: Proposed.** Nichts davon steht in `docs/`; `git status docs/` war vor dem Schreiben sauber. Die Freigabe gibt der Nutzer (Sprint 20, V2 für den ersten Nachtrag). Geprüft gegen den Code auf `main` bei `e9881a35`.

---

## Nachtrag 1 (S20-A7): Zugang Engpass → Wirtschaft für `wert_ersatz`

### Betroffene ADR und Abschnitt

`wert_ersatz` gehört nicht in ADR-0002, sondern in **ADR-0005 §8** (Matrix der synchronen Fachaufrufe), Absatz „Begründung zu `wert_ersatz` (Nachtrag 2026-12-12)“, und mittelbar in **§1**, Absatz „Verdrahtung in zwei Phasen“. Der Verweis „§8“ in Sprint 19 (V4, S19-A6) und Sprint 20 (V2, S20-A7) meint ADR-0005.

### Anlass (Befund)

Der ursprünglich offene Punkt aus `engpass/018` ist schon geschlossen: Seit dem Nachtrag vom 2026-12-12 steht `wert_ersatz(herkunft, ziel)` als lesende, reine Methode der `EngpassApi` in der Zeile Fracht → Engpass, und die Begründung (Methode statt Feld in `LadeRegeln`) steht in §8. Ein neuer Nachtrag nur dafür wäre leer.

Offen ist der **Zugang von Engpass zu Wirtschaft**, aus dem `wert_ersatz` rechnet:

1. Die Matrix erlaubt Engpass → Wirtschaft (`erloes_je_teu`, lesend), und `src/kern/modul/api_register.gd` führt die Zeile `"engpass>wirtschaft>WirtschaftApi"`. Trotzdem holt `Engpass.apis_verdrahten` nur die `SchiffeApi` (`src/systeme/engpass/engpass.gd`, um Zeile 107).
2. Stattdessen setzt der Host die API nach `Kern.starten` über `Engpass.wirtschaft_setzen` (`src/host/host_start.gd`, `_wirtschaft_an_engpass`). So verlangt es host/025 AC-3; eine Begründung gegen `apis_verdrahten` nennt die Story nicht, und der Kommentar im Host („Engpass holt sie nicht selbst (Matrix, ADR-0005 §8)“) trifft die Matrix nicht, die die Richtung ausdrücklich erlaubt. Der Weg widerspricht §1: „eine eigene Verdrahtungsmethode je System (etwa `schiffe_verdrahten(api)`) gibt es nicht“.
3. **Fork:** `KernFork._apis_verdrahten` baut das Angebot des Forks aus Kopien der Objekte des Hauptverlaufs (`_kopie_des_angebots`, `src/kern/kern_fork.gd`) und verdrahtet jede Kopie damit; über das Register bekäme Engpass also die Wirtschaft des Forks. `Engpass.kopieren()` übernimmt `_wirtschaft` aber nicht, und der Hook `apis_verdrahten` der Kopie holt sie nicht. In jedem `KernFork` liefert `wert_ersatz` deshalb 0. Bei der Wahl `wertvoll` ordnet Fracht im Fork dann nur nach `warten_seit` und Kennung, im Hauptverlauf aber nach Erlös. Prognose und Nachweis (ADR-0006) laufen damit für jeden Spieler mit `wertvoll` anders als der echte Verlauf. Das ist ein **Fehler**, kein Schönheitsfehler; er ist bisher nicht durch einen Test belegt, sondern aus dem Code abgeleitet.
4. `wert_ersatz` liefert ohne Wirtschaft stumm 0. Im echten Kern verdeckt das jede Lücke in der Verdrahtung.

### Vorgeschlagener Wortlaut

Einzufügen in ADR-0005 unter „Last Updated“ (oben) und als Satz am Ende des Absatzes „Begründung zu `wert_ersatz`“ in §8:

```markdown
2026-12-16 — Nachtrag zu §1 und §8, Zugang Engpass → Wirtschaft (S20-A7, Befund aus engpass/018 und host/025). **Status: Proposed.** (1) Befund: Engpass erhält die `WirtschaftApi` für `wert_ersatz` nicht über `apis_verdrahten`, sondern nach `Kern.starten` über die Setzmethode `wirtschaft_setzen` des Hosts. Fork-Kopien erhalten sie gar nicht; dort ist `wert_ersatz` immer 0, und die Wahl `wertvoll` ordnet im Fork anders als im Hauptverlauf. (2) Entscheidung: Engpass holt die `WirtschaftApi` wie jede andere fremde API im Hook `apis_verdrahten(register)` über das `ApiRegister` (Zeile Engpass → Wirtschaft der Matrix). Das gilt für den Hauptverlauf und für jede Fork-Kopie. Eine Setzmethode des Hosts für fremde Fachsystem-APIs gibt es nicht; eine Test-Naht ohne Register ist erlaubt, wird aber nur von Tests gerufen. (3) Im Spielerbau ist eine fehlende `WirtschaftApi` ein Startfehler wie jede andere fehlende API der Matrix; der Rückfall „`wert_ersatz` ist 0“ gilt nur in Tests, die Engpass ohne Wirtschaft bauen. (4) Die Matrix und die Begründung zu `wert_ersatz` bleiben inhaltlich unverändert. Status bleibt Accepted.
```

Satz für §8, angehängt an „Begründung zu `wert_ersatz` (Nachtrag 2026-12-12)“:

```markdown
Engpass holt die `WirtschaftApi` dafür in `apis_verdrahten` über das `ApiRegister`, im Hauptverlauf wie in jeder Fork-Kopie; eine Setzmethode des Hosts gibt es nicht (Nachtrag 2026-12-16).
```

### Folgen für Code und Tests

- `src/systeme/engpass/engpass.gd`: `apis_verdrahten` holt zusätzlich `register.api(&"wirtschaft", &"WirtschaftApi")`. `wirtschaft_setzen` wird zur Test-Naht (Doc-Kommentar wie bei `Fracht.wirtschaft_setzen`) oder entfällt.
- `src/host/host_start.gd`: `_wirtschaft_an_engpass` und der Aufruf nach `Kern.starten` entfallen; der Doc-Kommentar der Klasse nennt den Schritt nicht mehr. `_wirtschaft_anmelden` bleibt, weil Fracht und Engpass die API aus dem Angebot holen.
- Tests: (a) Ein Fork-Test belegt, dass `wert_ersatz` in einer Fork-Kopie gleich dem Wert im Hauptverlauf ist und die Wahl `wertvoll` im Fork dieselbe Ladereihenfolge ergibt. (b) Der Test zu host/025 AC-3 prüft statt des Setzaufrufs, dass Engpass nach dem Start eine Wirtschaft hat. (c) Ein Starttest belegt, dass das fehlende Angebot `WirtschaftApi` den Start ablehnt.
- Story-Vorschläge: Engpass „`WirtschaftApi` über `apis_verdrahten`, auch im Fork“ (Logic, hoch, weil Prognose betroffen); Host „Setzaufruf an Engpass entfernen“ (Integration, niedrig, nach der Engpass-Story).

### Offene Fragen

1. Bleibt `wirtschaft_setzen` als Test-Naht bestehen, oder stellen die Bestandstests auf ein Test-`ApiRegister` um? Die Entscheidung trifft der lead-programmer; der Nachtrag lässt beides zu. Zu beachten: `ApiRegister.api` merkt ein nicht angemeldetes Angebot heute schon als Fehler („vom Host nicht angemeldet“). Punkt (3) des Wortlauts ist damit keine neue Regel, aber jeder Test, der Engpass im echten Kern ohne Wirtschaft startet, muss danach eine `WirtschaftApi` (zum Beispiel `WaDouble`) anmelden. Wer das vermeiden will, nimmt `api_wenn_angemeldet`; dann gilt Punkt (3) nicht, und der Wortlaut muss angepasst werden.
2. Läuft zwischen `Kern.starten` und dem heutigen Setzaufruf schon ein Ladeschritt mit `wertvoll` (etwa `nach_laden` oder die Journal-Wiedergabe)? Das ist nicht geprüft. Falls ja, rechnet auch der Hauptverlauf heute dort mit 0.
3. Soll der Testbau den stummen Rückfall auf 0 melden (Diagnose), solange die Umstellung aussteht? Empfehlung: nein, die Umstellung ist klein genug.

---

## Nachtrag 2: ADR-0005 §1 (Verlegen eines Termins, B4) und §7 (Wortlaut der Besuchsgrenze, B12)

### Betroffene ADR und Abschnitt

**ADR-0005 §1**, Absatz „Folgeplan und Stammobjekte bei der Gründung“, Satz „Ein eingereihter Eintrag wird über diesen Weg nicht verlegt.“ Der B12-Satz betrifft **ADR-0005 §7**, Nachtrag 2026-12-15, Punkt (3); er geht nach der Entscheidung in `sprint-020-td-befunde.md` mit diesem Nachtrag mit.

### Anlass (Befund)

- **B4:** Der Kern verwirft einen Folgeplan-Eintrag, dessen Identität `(art, quelle, nummer)` schon in der Schlange steht, auch wenn seine Zeit abweicht. Das ist vertragsgemäß, aber der Vertrag sagt nicht, was ein System tun muss, das einen Termin verlegen will. Schiffe vergibt je Neuplanung eine neue `planungsnummer`; Fracht und Wirtschaft liefern feste Nummern (0). Eine Verlegung ginge heute stumm verloren.
- **Neuer Befund beim Prüfen (Fehler):** Wirtschaft erkennt einen veralteten `stichtag` an der Zeit, nicht an der Nummer (`src/systeme/wirtschaft/wirtschaft.gd`, `ereignis_behandeln`: `if ereignis.zeit != k.stichtag_s: return`). Verschiebt der Kern den Stichtag wegen `ereignisse_je_sekunde_max` um eine Sekunde (`EreignisLauf._nach_naechster_sekunde_verschieben` setzt `ereignis.zeit = sekunde + 1`), hält Wirtschaft ihn für veraltet und rechnet nichts. Danach liefert `geplante_ereignisse()` weiter die alte Zeit, deren Schlüssel unter dem laufenden liegt; der Kern reiht sie nicht mehr ein. **Das Konto bekommt keinen Stichtag mehr.** Der Fall braucht mehr Ereignisse in einer Sekunde, als die Höchstzahl erlaubt; er ist selten, aber nicht ausgeschlossen. Ein Grep nach `ereignis.zeit` in `src/systeme/` findet keinen weiteren Vergleich dieser Art: Fracht setzt die Zeit nur beim Planen, Schiffe übernimmt sie als Abfahrtszeit. Der Befund geht über die Entscheidung zu B4 in `sprint-020-td-befunde.md` hinaus und braucht eine eigene Freigabe.
- **B12:** Der ADR-Text in §7 Punkt (3) spricht von „Einträgen“ am Ende des Logs. `KommandoLog.besuch_beginn_ableiten` zählt aber nur Spielerkommandos ohne Platzhalter, und der Kern ruft die Ableitung vor der Journal-Wiedergabe auf. Der Code ist richtig und hält die sichere Richtung ein; der Wortlaut muss nachziehen.

### Vorgeschlagener Wortlaut

Einzufügen in ADR-0005 unter „Last Updated“; in §1 ersetzt der Absatz den Satz „Ein eingereihter Eintrag wird über diesen Weg nicht verlegt.“, in §7 Punkt (3) wird der zweite Satz ersetzt:

```markdown
2026-12-16 — Nachtrag zu §1 und §7 (Einordnung B4 und B12 in `production/sprints/sprint-020-td-befunde.md`). **Status: Proposed.** (1) Verlegen eines Termins (§1): Ein eingereihter Eintrag wird über den Folgeplan nicht verlegt. Ein System, das die Zeit eines Termins ändern will, dessen Identität `(art, quelle, nummer)` schon in der Schlange steht, vergibt dem neuen Termin eine neue Nummer und erkennt den alten Eintrag beim Eintreffen an der Nummer als veraltet; es behandelt ihn ohne Wirkung und ohne Fehlerzähler (Muster Schiffe, `planungsnummer`). Ein Eintrag, der später als geplant eintrifft, gilt nicht deshalb als veraltet, weil der Kern Einträge wegen `ereignisse_je_sekunde_max` in eine spätere Sekunde verschiebt. Feste Nummern (zum Beispiel 0) sind nur zulässig, solange das System die Zeit eines eingereihten Termins nie ändert. (2) Diagnose (§1): Im Testbau meldet der Kern einen Folgeplan-Eintrag, dessen Identität in der Schlange steht und dessen Zeit von der geplanten Zeit des eingereihten Eintrags abweicht, als Diagnose `folgeplan_verlegung_verworfen` mit Art und Quelle. Eine Verschiebung durch `ereignisse_je_sekunde_max` zählt nicht als Abweichung. Die Diagnose ändert weder E noch Prüfsumme noch Schlange; Spieler- und Messbau prüfen nicht und haben keine Kosten. (3) Besuchsgrenze (§7, Nachtrag 2026-12-15, Punkt 3): Zum Besuch gehört die längste Folge von Spielerkommandos ohne Platzhalter am Ende des Logs, in der der Abstand zwischen zwei Kommandos und der Abstand des letzten zu `zuletzt_aktiv` jeweils kleiner als `besuch_pause_s` sind. Journal-Kommandos zählen nicht zur Ableitung, liegen aber nach ihr, weil der Kern sie erst nach der Ableitung an das Log anhängt; sie gehören damit immer zum laufenden Besuch. Status bleibt Accepted.
```

### Folgen für Code und Tests

- **Simulationskern (Story aus B4):** `EreignisLauf._system_einreihen` vergleicht im Testbau die Zeit des geplanten mit der des eingereihten Eintrags und meldet `folgeplan_verlegung_verworfen`. Tests nach AC-1 bis AC-3 aus `sprint-020-td-befunde.md`, dazu ein Test, dass ein durch die Höchstzahl verschobener Eintrag keine Diagnose auslöst.
- **Wirtschaft (neue Story, Fehler, mittel; hoch, falls `ereignisse_je_sekunde_max` in den Regeldaten so niedrig ist, dass der Fall im Spiel vorkommt; der Wert ließ sich in `assets/data/` per Grep nicht finden):** Veraltet ist ein Stichtag nur bei `ereignis.zeit < k.stichtag_s`, weil Verschiebungen nur nach vorn gehen; alternativ führt das Konto eine Stichtagsnummer. Test zuerst: Ein Stichtag, den die Höchstzahl um eine Sekunde verschiebt, rechnet genau einmal, und der nächste Stichtag wird eingereiht.
- **Fracht und Schiffe:** kein Handlungsbedarf nach dem Grep (siehe Anlass).
- **B12:** keine Codeänderung; der Doc-Kommentar von `KommandoLog.besuch_beginn_ableiten` kann auf den Nachtrag verweisen.

### Offene Fragen

1. Kennt der Kern die ursprünglich geplante Zeit eines verschobenen Eintrags? `_nach_naechster_sekunde_verschieben` überschreibt `ereignis.zeit`. Ohne ein eigenes Feld (oder einen Vermerk in der Schlange) meldet die Diagnose jeden verschobenen Eintrag fälschlich. Das muss die Kern-Story klären, bevor sie die Diagnose baut.
2. Bleiben feste Nummern für Fracht und Wirtschaft zulässig (Wortlaut oben: ja, solange nicht verlegt wird), oder verlangt der Vertrag für alle Systeme eine laufende Nummer? Empfehlung: zulässig lassen; die Diagnose fängt den Verstoß.
3. Der Wirtschaft-Befund ist aus dem Code abgeleitet, nicht durch einen Test belegt. Die Wirtschaft-Story schreibt den Test zuerst.
4. Rechnet `stichtag_rechnen(k, ereignis.zeit)` nach einer Verschiebung den Folgestichtag ab der verschobenen Sekunde, wandert der Stichtag des Kontos dauerhaft um eine Sekunde. Soll der Folgestichtag vom geplanten Termin (`k.stichtag_s`) aus gerechnet werden? Empfehlung: ja, damit die Periodenlänge fest bleibt; das entscheidet die Wirtschaft-Story mit dem game-designer.

---

## Einordnung: Stichtag aus der Vergangenheit (Befund aus wirtschaft/027)

### Befund

Seit wirtschaft/027 liest Wirtschaft die Flotte am Stichtag aus der Lesesicht `schiffe`, die nur für die Laufzeit des Verlaufs gilt. Weicht die Ereigniszeit von der Laufzeit ab, meldet `_flotte_zu` den Fehlaufruf `wirtschaft_flotte_zeit` und rechnet den Betrieb ohne Flotte. Die Frage ist, ob der Kern einen `stichtag` mit Zeit kleiner als die Laufzeit überhaupt abarbeitet.

### Prüfung im Kern

- `EreignisLauf._eintrag_abarbeiten` setzt die Spielzeit auf `maxi(ereignis.zeit, spielzeit)` und lässt `ereignis.zeit` unverändert. Ein Eintrag aus der Vergangenheit liefe also in der aktuellen Sekunde mit seiner alten Zeit; genau dann greift die neue Meldung.
- Die Spielzeit steigt außerhalb von `_eintrag_abarbeiten` nur über `vorruecken_auf` am Ende von `bis`, `bis_vor_kommandos` (Fork), an Fenstergrenzen und am Ende des Nachholens (`nachholen.gd`). In allen vier Fällen ist vorher jeder Eintrag bis zur Zielsekunde abgearbeitet. `vorruecken_auf` geht nie rückwärts.
- Neue Einträge kommen über `EreignisWarteschlange.planen`. Der Folgeplan (`_system_einreihen`) und `planen` lehnen jeden Schlüssel ab, der nicht größer als der des laufenden Eintrags ist. Die Verschiebung durch die Höchstzahl plant immer in die Zukunft.
- **Ergebnis:** Im regulären Ablauf entsteht kein `stichtag` aus der Vergangenheit. Es gibt aber keine harte Sperre: `planen` prüft nur gegen den laufenden Schlüssel, nicht gegen die Spielzeit, und zwischen zwei Einträgen ist der laufende Schlüssel `null`. Ein Eintrag mit alter Zeit wäre dort technisch einreihbar (zum Beispiel ein Kommando aus einer Wiedergabe mit altem Zeitstempel, nach dem der Folgeplan relativ zu diesem Kommando einreiht). Für Wirtschaft ist kein solcher Weg gefunden; geprüft wurden die genannten Stellen, nicht jede Wiedergabe (Journal, `regel_wechsel`, `zwischenstand_ablauf`) im Einzelnen.

### Abwägung

- **Betrieb aus dem Laufzeit-Stand rechnen:** deterministisch, aber fachlich falsch. Ein nach dem Stichtag gekauftes Schiff würde mitberechnet. Zusätzlich verschwände das Signal für einen Kernfehler.
- **Ereignis verwerfen:** am schlechtesten. Wirtschaft plant den nächsten Stichtag erst in `stichtag_rechnen`; ein verworfener Stichtag hinterlässt ein Konto ohne weiteren Stichtag (gleiche Wirkung wie der Befund in Nachtrag 2).
- **So lassen:** deterministisch, der Fall wird über E sichtbar, und die CI fängt ihn. Die Kosten der Periode fehlen, aber nur in einem Fall, der nach der Prüfung nicht vorkommen sollte.

### Empfehlung

**So lassen.** Der einzige gefundene Weg, auf dem ein `stichtag` mit einer anderen Zeit als geplant eintrifft, ist die Verschiebung durch die Höchstzahl. Sie liegt in der Zukunft, setzt die Laufzeit gleich `ereignis.zeit` und erreicht `_flotte_zu` heute gar nicht, weil Wirtschaft den verschobenen Stichtag vorher verwirft (Nachtrag 2). Nach der Korrektur aus Nachtrag 2 gilt dort Laufzeit gleich Ereigniszeit, also keine Meldung. Die Meldung `wirtschaft_flotte_zeit` ist richtig als Alarm für eine verletzte Kern-Annahme. Ergänzend sollte die Annahme dort festgeschrieben werden, wo sie hingehört: als Invariante des Kerns „kein Ereignis (außer Kommandos aus einer Wiedergabe) liegt vor der Laufzeit“, geprüft im Testbau in `_eintrag_abarbeiten`. Das ist ein Story-Vorschlag für Simulationskern (Logic, niedrig) und kann in denselben ADR-0005-§1-Nachtrag wie B4 aufgenommen werden, falls der Nutzer es wünscht. Der Kommentar „Ein Eintrag aus der Vergangenheit läuft in der aktuellen Sekunde“ in `_eintrag_abarbeiten` sollte dann sagen, für welche Einträge das gilt.
