# Karte und Netzdarstellung

> **Status**: Approved (Re-Review vom 2026-11-17, vom Nutzer am 2026-11-17 freigegeben)
> **Author**: Nutzer + Claude (`/design-system`)
> **Last Updated**: 2026-12-24 (Belebte Karte und Eröffnungsfahrt: neue Regeln 17 bis 24, Regeln 2, 6, 8 und 16, Zustände, `bildrate`, Edge Cases, Knöpfe, Visual/Audio, AC-8, AC-25, AC-33, AC-36, neu AC-48 bis AC-62, OQ-5, OQ-11; Entscheidung des Nutzers 2026-12-24, neuer Einstieg); zuvor 2026-12-24 (Frachtpunkte rücken vor dem Rückfall auf einen Punkt nach außen: Regel 10; Entscheidung des Nutzers 2026-12-24); zuvor 2026-12-23 (Heckwelle am Starthafen: Regel 9, AC-47; Entscheidung des Nutzers 2026-12-23); zuvor 2026-12-23 (beide wartenden Gruppen auf kurzen Strecken mit gemeinsamer Zahl: Regel 10, AC-46; Entscheidung des Nutzers 2026-12-23); zuvor 2026-12-23 („Wartet auf Kai“ auf kurzen Strecken: Regel 10, `dichte_stufe`, AC-46; Entscheidung des Nutzers 2026-12-23); zuvor 2026-12-23 (Abfahrtsreihe auf kurzen Strecken: Regel 10, `dichte_stufe`, Edge Cases, AC-46; Entscheidung des Nutzers 2026-12-23); zuvor 2026-12-22 (Zeitzeile von System 17 im Rand oben, UI Requirements, Entscheidung des Nutzers 2026-12-22); zuvor 2026-12-21 (Nachzug aus Nachweis AC-72 und Game Feel: Kerbe als Treffer-Ziel in Regel 15, Formel `treffer`, Edge Cases und AC-45; Entscheidung des Nutzers 2026-12-21); zuvor 2026-12-08 (Nachzüge aus den UX-Specs hauptbildschirm und investieren: `rand_oben_band` (W3), Hafennamen 12 dp (D2), Hafenwahl „ein Hafen“ (IV10); Entscheidungen des Nutzers 2026-12-06 und 2026-12-08); zuvor 2026-12-06 (Folge-Änderungen aus ADR-0001 bis ADR-0008, freigegeben vom Nutzer); zuvor 2026-11-22 (veraltete Vorläufig-Vermerke bereinigt, Gate-Check Technical Setup Lauf 2); zuvor 2026-11-22 (Status-Zellen „Designed“ auf Approved; zuvor 2026-11-21 (Nachzüge aus dem Cross-GDD-Review: K4, K-a bis K-d, W4, W14))
> **Last Verified**: 2026-11-16
> **Creative Director Review (CD-GDD-ALIGN)**: NOT ASSESSED 2026-11-16 — Lean-Modus, Gate übersprungen
> **Implements Pillar**: Säule 3 (Jeder Eingriff zeigt sich), Säule 2 (Tiefe in einfacher Hand); Art Bible Prinzip 3 (Ruhe ist der Normalzustand)

## Summary

Karte und Netzdarstellung zeichnet das Netz des Spielers als ruhige, belebte Seekarte im Hochformat: Häfen, eigene Routen mit Takt, fahrende Rümpfe, fremde Linien und die wenigen Zeichen einer Entscheidung (Engpass-Marke, Prognose, Nachweis). Sie besitzt keinen Spielzustand, liest nur die Lesesichten der Fachsysteme und regelt Ebenen, Platzwahl, Ausschnitt (ganze Welt plus Nahsicht per Knopf), Trefferflächen für Einhandbedienung, Abdeckung im Fokus und eine sparsame Bildrate. So sieht der Spieler auf einen Blick, wo es klemmt und was ein Eingriff bewirkt hat (Säule 3), ohne dass die Karte Akku oder Ruhe kostet.

> **Quick reference** — Layer: `Presentation` · Priority: `MVP` · Key deps: `Weltdaten, Liniennetz und Takt, Schiffe und Reisen, Engpass und Grundsätze, Brennpunkte und Maßnahmen, Prognose, Nachweis`

## Overview

Karte und Netzdarstellung zeichnet die Spielwelt als ruhige, belebte Seekarte im Hochformat: Wellen, Brandung, Wolken, Möwen und Fischerboote bewegen sich leise, ohne etwas zu melden (Regeln 17 bis 20). Darauf stehen Küsten und Häfen, die eigenen Routen in Hausfarbe mit Taktringen und Stundenmarken, die fahrenden Rümpfe, fremde Linien und die wenigen Zeichen einer Entscheidung: Engpass-Marke, Messing-Strichelung der Prognose und Nachweislinie mit Kerbe. Das System besitzt keinen Spielzustand und liest den Simulationskern nicht direkt. Es liest nur die Lesesichten der Fachsysteme und setzt sie nach der Art Bible zu einem Bild zusammen. Die Bedeutung jedes Zeichens legt das Fachsystem fest, dem es gehört. Dieses GDD legt fest, wie die Zeichen zusammenkommen: Ebenenfolge und Platzwahl, Dichte, Ausschnitt (ganze Welt fest, dazu eine Nahsicht per Knopf), Trefferflächen, Abdeckung im Fokus, Bildrate und die Schnittstellen zu Zeitraffer, Rückkehr, Logbuch (16), Entscheidungs-Oberfläche (17) und Einstieg (19).

Der Spieler bedient die Karte mit einem Daumen: Er tippt einen Hafen, eine Linie oder einen Brennpunkt an und verschiebt in der Nahsicht mit einem Finger. Die Karte meldet nur, was getroffen wurde; Panels, Sheets und Kommandos gehören System 17. Ohne dieses System gäbe es keinen Drei-Sekunden-Blick darauf, ob das Netz im Takt läuft, wo etwas klemmt und wo die eigenen Eingriffe stehen (Säule 3, Art Bible Prinzip 3). Das gewünschte Gefühl ist die stille Zufriedenheit, einem Werk zuzusehen, das ohne einen läuft: Solange nichts Eckiges zu sehen ist, ist nichts zu tun.

## Detailed Design

`ux-designer`, `ui-programmer`, `art-director` und `technical-artist` nicht eigens konsultiert — Lean-Modus. Vor der Produktion von Hand prüfen. Mockups: `.playwright-mcp/kn-ausschnitt.png`, `.playwright-mcp/kn-gesten.png`. Werte mit „(F)“ stehen in Formulas; alle dp- und ms-Werte sind Startwerte.

### Core Rules

**Lesen statt besitzen**

1. **Nur Lesesichten.** Die Karte liest Weltdaten (nur Darstellungsdaten und Namen), Liniennetz und Takt, Schiffe und Reisen, Engpass und Grundsätze (nur für den Besitzer des Spielers), Fracht und Nachfrage, Brennpunkte und Maßnahmen, Prognose (stehende und gewählte Strichelung), Nachweis, Ereignisse und Reederei-Identität (Hausfarbe). Sie schreibt nie, erzeugt kein Kommando und hat keinen Einfluss auf die Simulation.
2. **Ein Bild, ein Stand.** Alle Elemente eines Bildes stammen aus demselben Snapshot. Nur fahrende Rümpfe werden zwischen zwei Snapshots nach Regel 9 weiterbewegt. Zwei Ausnahmen (Entscheidung des Nutzers 2026-12-24, neuer Einstieg): Freie Zier hängt an keinem Snapshot (Regel 17), und in der Eröffnungsfahrt steht das Startschiff am Ort der gezeigten Zeit (Regel 21).

**Ausschnitt** (Entscheidung des Nutzers: Übersicht und Nahsicht im MVP)

3. **Referenzraum und Kartenfläche.** Weltdaten liegen im Referenzraum 390 × 844 dp. Die Kartenfläche ist der Bildschirm ohne Safe Area oben, ohne die gesperrten Ränder `rand_oben` und `rand_seite` (Regel 14) und ohne Freihaltezone unten (Regel 13); sie deckt sich mit den Zonen in UI Requirements. So liegt in der Übersicht kein Hafen in einem gesperrten Rand, und in der Nahsicht lässt sich jeder Hafen aus den Rändern ziehen.
4. **Übersicht.** Die ganze Welt passt mit dem Maßstab `massstab_ue` (F) mittig in die Kartenfläche. Sie ist der Grundzustand jedes Besuchs; in ihr gibt es kein Ziehen.
5. **Nahsicht.** Maßstab `nah_faktor · massstab_ue` (Startwert 2). Ein Finger verschiebt die Karte (Regel 14), der Rand der Welt bremst (F). Mitte beim Einschalten ist der zuletzt angetippte Hafen oder Linienpunkt dieses Besuchs, sonst die Mitte der Kartenfläche (Entscheidung des Nutzers). System 17 stellt den Knopf in seiner Leiste („Nah“ beziehungsweise „Welt“) und ruft die Karte; die Karte besitzt Zustand, Mitte und Verschieben (Entscheidung des Nutzers). Wechsel in 250 ms.
6. **Nur Positionen skalieren.** In Übersicht, Nahsicht und bei der Stauchung im Zeitraffer skalieren nur Positionen. Strichstärken, Zeichengrößen und Schrift bleiben in dp gleich (Art Bible: „Die Schriftgröße schrumpft nicht“). Die Regel gilt für Zeichen. Freie Zier gehört zur Landschaft und darf mitskalieren (Regel 18).
7. **Auto-Versatz beim Sheet** (Entscheidung des Nutzers). Öffnet System 17 ein Sheet, meldet es dessen Oberkante. Die Karte bildet das Fokus-Rechteck aus den freigestellten Elementen und verschiebt sich in 200 ms (ease-out) so, dass es über dem Sheet liegt (F). Sie zoomt dabei nicht. Passt das Rechteck nicht, steht seine Oberkante am oberen Rand der Kartenfläche. Schließt das Sheet, fährt die Karte in 200 ms zurück. Der Versatz gilt in Übersicht und Nahsicht gleich. Dasselbe gilt für das Rückkehr-Halbblatt von System 16: 16 meldet dessen Oberkante. Das Fokus-Rechteck bilden die Bahnen der Nachweise, die das Halbblatt im Block NACHWEIS zeigt. Ohne solche Bahnen verschiebt sich die Karte nicht. Schließt das Halbblatt oder zieht der Spieler es zum Logbuch hoch, fährt die Karte in 200 ms zurück (Nachzug Zeitraffer, 2026-11-21).

**Bildaufbau**

8. **Ebenenfolge** von unten nach oben:

| # | Ebene | Inhalt |
| ---- | ---- | ---- |
| 1 | Meer | Petrol-Grund (im Lauf Petrol-Tief) |
| 2 | Land und Küste | Petrol-Hoch, Küstenlinie |
| 3 | Fremde Linien | 2 dp, Fremd 1 bis 3 |
| 4 | Eigene Routen | Hausfarbe, 3 bis 5 dp |
| 5 | Hafen | Stundenmarken, Taktringe, Hafenkern |
| 6 | Bahnen | Prognose-Strichelung, Nachweislinie, Grundsatz-Bogen |
| 7 | Stehende Rümpfe | Kette, Kai, Abfahrtsreihe, Reede; fremde unter eigenen |
| 8 | Fahrende fremde Rümpfe | |
| 9 | Fahrende eigene Rümpfe | mit Heckwelle |
| 10 | Frachtpunkte | |
| 11 | Beschriftung | Namen, Ereignis-Winkel, Ziffern |
| 12 | Engpass-Marke | |
| 13 | Abdeckung | Fokus, Linienfilter, Einstieg; mit Freistellungsmaske |
| 14 | Führungsring | Einstieg (System 19) |

Innerhalb einer Ebene gilt die feste Folge nach `quelle`, damit nichts flackert (Schiffe und Reisen).

   Dazwischen liegen zwei Zierebenen: **Z1** über Ebene 1 und unter Ebene 2, **Z2** über Ebene 2 und unter Ebene 3. Eine dritte, **Z3**, liegt über Ebene 4 und unter Ebene 5 und trägt nur Laufstriche und Hafenring (Regel 23). Alle drei tragen nur die Belebung, zählen nicht als Ebene und stehen nicht in der Zeichenliste (Entscheidung des Nutzers 2026-12-24, neuer Einstieg).

9. **Rümpfe.** Ort und Zustand kommen aus der Lesesicht von Schiffe und Reisen. Ein fahrender Rumpf steht auf dem Punkt des Bogens, der dem Zeitanteil `(t − t_start) / (t_ankunft − t_start)` der **Bogenlänge** entspricht, nicht dem Kurvenparameter; so ist die Fahrt gleichmäßig. Rümpfe schrumpfen nicht, fahrende werden nie ausgedünnt.
    **Heckwelle am Starthafen** (Entscheidung des Nutzers 2026-12-23, „Variante 1“): Eine Marke der Heckwelle erscheint erst, wenn sie ganz neben dem Hafenpunkt (`hafen_d`) des Starthafens liegt, gemessen entlang der Route; auf oder hinter dem Hafenpunkt liegt keine. Kurz nach dem Ablegen zeigt ein Rumpf deshalb erst 0, dann 1, 2 und 3 Marken. Das ist eine Ausnahme zur Heckwelle in Schiffe und Reisen (dort immer drei Marken); Abstand, Phase und Ausblenden bleiben unverändert.
10. **Platzwahl je Hafen** (Art Bible „Beschriftung und Freiraum“, Schiffe und Reisen, Engpass und Grundsätze). Fest stehen Hafenkern, Ringstapel (immer mit vier Ringen gerechnet), Routen, Korridor der Abfahrtsreihe und das Bahnenband (`bahnenband` 18 dp, Platz für vier Bahnen; Edge Cases); das Band gilt immer als belegt, auch ohne Prognose. Danach wählen in dieser Folge: Engpass-Marke, Frachtpunkte, Name samt Ereignis-Winkel, zuletzt das Reede-Feld, das nie im Sektor der Marke liegt. Die Frachtpunkte wählen ihren Sektor immer, auch bei `punkte` = 0 (unter `teu_je_punkt`), mit der Ausdehnung von 5 Punkten plus Zahl; der Sektor gilt dann als belegt, wie das Bahnenband (Entscheidung des Nutzers 2026-11-21). Kandidaten sind 12 Sektoren zu 30 Grad um den Hafen, bewertet nach `platz_kosten` (F). Die Frachtpunkte meiden den Korridor der Abfahrtsreihe, dürfen aber das Bahnenband berühren, damit die Anzeige nicht auf einen Punkt zurückfällt (Entscheidung des Nutzers 2026-12-22). Fänden trotzdem nur ein Punkt und die Zahl Platz, rücken die fünf Punkte zuerst um bis zu 10 dp weiter nach außen, sofern jeder andere Hafen mindestens doppelt so weit entfernt ist wie der eigene und Direktplatz und Reede-Feld erhalten bleiben; erst danach gilt der eine Punkt mit Zahl (Entscheidung des Nutzers 2026-12-24). Der Name bevorzugt `namen_seite` aus Weltdaten und dort den Direktplatz (F): auf Höhe des Hafens rechts oder links daneben, sonst mittig darüber oder darunter. Der Direktplatz geht den Frachtpunkten vor, solange sie und, an einem Hafen mit eigener Route, das Reede-Feld daneben noch einen freien Platz finden (Freigabe des Nutzers für die neue Karte, 2026-12-22). Die Mitte der Namensfläche und ihre nächste Kante liegen immer näher am eigenen Hafenkern als an jedem anderen; eine Lage, die das verletzt, scheidet aus. Gibt es im dichten Netz keine Lage, die beides hält, gilt nur die Mitte. Bleibt danach keine freie Lage, wird der Name umgebrochen, dann gekürzt, und zuletzt darf er das Bahnenband berühren, nie die Rümpfe der Abfahrtsreihe oder die Engpass-Marke (Entscheidung des Nutzers 2026-12-22). Reicht der Platz nicht, gilt die Folge der Art Bible: wandern auf dem Bogen, zweizeilig umbrechen, zuletzt kürzen.
    **Kurze Strecke** (Entscheidung des Nutzers 2026-12-23): Liegen die Kerne zweier Häfen im Bild weniger als `strecke_kurz` 106 dp auseinander, steht ein Schiff, das auf Abfahrt wartet, in der Hälfte seines eigenen Hafens statt am Nachbarhafen. Der Rumpf beginnt bei `reihe_start` (F `dichte_stufe`), Seite und Abstand zur Route bleiben. Dort steht in den Stufen 1 und 2 höchstens ein Rumpf, ein eigener vor einem fremden; ab 2 Schiffen steht die Gesamtzahl aller dort wartenden Schiffe daneben, von der Route weg. Der Korridor reicht dann nur vom frühesten Rumpfbeginn bis zur Mitte der Strecke, mindestens über einen Rumpf der Länge `rumpf_l_max`, und bleibt so breit wie sonst. Die Zahl hält er nicht frei: Sie weicht beim Zeichnen Name, Frachtpunkten und Marke aus, von der Route weg. Das Bahnenband bleibt unverändert. Ebenso bleibt ein Schiff, das auf einen Kai wartet, am eigenen Hafen (Entscheidung des Nutzers 2026-12-23): Statt der Kette auf der Route steht in jeder Dichte-Stufe ein Rumpf an demselben Platz neben der Route, Bug zum Hafen, ein eigener vor einem fremden; ab 2 Schiffen steht die Gesamtzahl der auf einen Kai wartenden Schiffe daneben und weicht aus wie oben. Warten an derselben Strecke Schiffe auf Abfahrt und auf einen Kai, steht in den Stufen 1 und 2 für beide Gruppen ein Rumpf auf einer Seite der Route mit der gemeinsamen Zahl (Entscheidung des Nutzers 2026-12-23, „B: gemeinsame Zahl“). Gezeigt wird ein eigenes Schiff vor einem fremden, sonst eines, das auf einen Kai wartet; der Bug folgt dem gezeigten Schiff. In Stufe 3 zählt die Sammelziffer weiter die Schiffe, die auf Abfahrt warten. Diese Ausnahme geht der Dichte-Tabelle in Schiffe und Reisen vor.
11. **Wann die Platzwahl läuft.** Nur bei geänderter Geometrie: Linie angelegt oder aufgelöst, Takt geändert, Wechsel zwischen Übersicht und Nahsicht, Öffnen (Rückkehr-Ansicht, denn erst dann setzen die Marken ein). Nie je Bild und nie beim Verschieben. Ein Lauf darf über mehrere Bilder gehen: Je Bild rechnet die Karte Häfen in der festen Reihenfolge eines Laufs am Stück, bis `platzwahl_bild_us` verbraucht ist, und teilt nie einen Hafen. Jeden Schritt meldet sie im Bild davor beim Host an; der Host kürzt die Rechenscheibe des Kerns um denselben Betrag, aber nie unter `budget_min_us` (ADR-0003; ADR-0007, Abschnitt 6). Bis der Lauf fertig ist, zeichnet die Karte den alten Snapshot mit der alten Platzwahl; dann wechselt sie auf beide neuen zugleich (Regel 2). Das Ergebnis gleicht dem eines Laufs am Stück. Im selben Lauf bestimmt sich die Dichte-Stufe je Hafen (Schiffe und Reisen, Tabelle Dichte) nach Kollisionskriterium und Hysterese (F). Überlappen die Ringstapel zweier Häfen (F), zeigt jeder einen Ring und die Ziffer der Abfahrten in Knochen-Zwei (Liniennetz und Takt, AC-85).

**Fokus und Abdeckung**

12. **Fokus und Linienfilter.** Abdeckung in Petrol-Grund mit 70 % Deckkraft auf den Ebenen 3 bis 12; Land und Küste bleiben frei. Die Freistellung folgt der Tabelle in Brennpunkte und Maßnahmen beziehungsweise dem Linienfilter in Fracht und Nachfrage. Weicher Rand 16 dp, Übergang 200 ms. Messing erscheint im Fokus nur dort, wo Prognose es verlangt.

**Bedienung** (Entscheidungen des Nutzers)

13. **Freihaltezone.** Unten liegt die Leiste von System 17, `leiste_h` 72 dp plus Safe Area (Wert von System 17); ein offenes Sheet gehört ebenfalls System 17. Die Karte zeichnet darunter weiter, nimmt dort aber keine Geste an. In der Übersicht liegt dort kein Kartenelement, weil die Kartenfläche über der Zone endet.
14. **Gesten der Karte.** Tipp: Bewegung unter `tipp_weg` 12 dp und Dauer unter `tipp_dauer` 500 ms. Ziehen nur in der Nahsicht, ab 12 dp Bewegung; die Karte folgt dem Finger 1:1 und hält beim Loslassen an, ohne Nachlauf. Nur der erste Finger zählt; seine Touch-ID wird beim Aufsetzen gemerkt (iOS liefert IDs ungleich 0, Spike `netz-web-spike-2026-11-08`). Nie: Pinch, Doppeltipp, Langdruck, Ziehen in der Übersicht. Bei einem Doppeltipp zählt der erste Tipp sofort; ein zweiter Tipp innerhalb von `doppeltipp_ms` 300 ms und `tipp_weg` 12 dp um den ersten wird verworfen (Entscheidung des Nutzers 2026-12-22). Gesperrte Ränder: links und rechts je `rand_seite` 20 dp (Zurück-Wischen im Safari-Tab), oben `rand_oben` 24 dp plus Safe Area (Pull-to-Refresh); dort nimmt die Karte nichts an. Steht ein Hinweisband von System 17 (Regel 21), ist der gesperrte Rand oben `rand_oben_band` 44 dp, damit Band (32 dp) und seine Trefferfläche (44 dp) nicht in die Kartenfläche ragen; `kf_oben` liegt dann 20 dp tiefer (UX-Spec `hauptbildschirm.md`, W3, Entscheidung des Nutzers 2026-12-06).
15. **Treffer.** Ein Tipp meldet genau ein Ziel an System 17, im Vorrang: Kerbe (Nachweis) > Brennpunkt (Hafen oder Linie mit Brennpunkt, mit Art und Ort) > Hafen > eigene Linie > fremde Linie > leer. Liegt an einem Hafen ein Brennpunkt, meldet die Karte den Brennpunkt; das Hafen-Panel öffnet System 17 aus dem Sheet. Rümpfe sind kein Ziel: Ein Tipp auf einen Rumpf trifft seine Linie, ein Rumpf ohne Linie (Überführung, Reede) den nächsten Hafen (Entscheidung des Nutzers). Der Kreis mit `r_hafen` um einen Hafenkern gehört dem Hafen: Liegt der Tipp darin, zählen nur die Ziele dieses Hafens (Brennpunkt am Hafen, Hafen). Ein Brennpunkt an einer Linie ist auf dem Bogen außerhalb der Hafenkreise und über die Rümpfe der Linie tippbar, außerdem über die Brennpunkt-Liste von System 17. Eine Kerbe ist mit `r_hafen` um ihre Mitte tippbar und gewinnt über Rumpf, Route und Brennpunkt ihrer Linie (Nachweis, Game Feel „Vorrang der Trefferflächen“); im Kreis eines Hafens gilt weiter nur der Hafen, die Kerbe bleibt dann über die Nachweis-Liste von System 17 erreichbar. Liegen mehrere Kerben im Radius, meldet der eine Treffer sie alle, und System 17 zeigt ihre Ergebniskarten im Sheet. Ohne Kerbe (Strichelung, „nicht ermittelt“, Kerbe nach dem Besuch entfernt) gibt es kein solches Ziel (Nachzug aus Nachweis AC-72, Entscheidung des Nutzers 2026-12-21). „Leer“ nutzt System 17, um Panel oder Fokus zu schließen. Trefferradien und Gleichstand stehen in Formulas.

**Takt und Akku**

16. **Render-on-Demand.** Neu gezeichnet wird nur bei neuem Snapshot, während eines Übergangs oder beim Ziehen, für bewegte Belebung mit `zier_fps` (unten), für die Bewegung der Rümpfe mit höchstens `rumpf_fps` 1 Bild/s und für die Heckwelle mit `welle_fps` 10 Bildern/s, solange ein eigener Rumpf fährt und im Bild ist. Fahren nur fremde Rümpfe im Bild, zeichnet die Karte mit `rumpf_fps`; ohne fahrende Rümpfe im Bild, ohne bewegte Belebung und ohne Übergang ruht sie (Formel `bildrate`). Reduzierte Bewegung schaltet Heckwelle und alle Übergänge der Karte ab; es erscheint nur das Schlussbild. Die Belebung zeichnet mit `zier_fps`, solange sie sich bewegt (Regeln 17 und 23); ihr Takt fällt mit dem der Heckwelle zusammen, sodass beide zusammen nie mehr Bilder kosten als der schnellere allein (Entscheidung des Nutzers 2026-12-24, neuer Einstieg).

**Belebung** (Entscheidung des Nutzers 2026-12-24, neuer Einstieg)

17. **Zier bleibt leiser als jedes Zeichen.** Zier belebt die Karte und meldet nichts. Für alle Elemente gilt:
    - **Ebene.** Zier liegt nur in zwei Zierebenen: **Z1** zwischen Ebene 1 (Meer) und 2 (Land und Küste), **Z2** zwischen Ebene 2 und 3 (fremde Linien); für Laufstriche und Hafenring gilt Regel 23. Sie liegt damit unter jeder Linie, jedem Hafen, jedem Rumpf, jeder Marke und jedem Namen. Die Ebenen 1 bis 14 und ihre Zeichenliste sind mit und ohne Zier gleich.
    - **Kein Ziel.** Ein Tipp auf Zier trifft, was ohne sie dort läge (Regel 15).
    - **Platz.** Zier wählt zuletzt und ändert nie die Platzwahl (Regel 10). Wellen, Fischerboote und Möwen halten mit ihrer ganzen Bahn `zier_luft` 12 dp Abstand zu Namen, Zahlen, Frachtpunkten, Engpass-Marke, Kerbe und dem Bahnenband; Fischerboote auch zu Routen. Findet ein Element keinen Platz, entfällt es. Neu geprüft wird das nur zusammen mit der Platzwahl (Regel 11).
    - **Ton.** Nie Messing, nie Zinnober, nie volles Knochenweiß. Freie Zier hat höchstens 3,14:1 gegen den Petrol-Grund (Ton der Küstenlinie), Kran und Container am Kai höchstens 4,59:1 (Fremd 1). Jeder Name hat gegen seine Kontur (Regel 24) über Zier in jeder Phase mindestens 4,5:1, jede Route mindestens 3:1 gegen das Meer daneben.
    - **Kein Einfluss.** Zier liest höchstens Lesesichten, schreibt nie und ändert weder Prüfsumme noch Spielstand. Lage und Phase kommen aus festen Darstellungsdaten und einer eigenen Zier-Uhr, nie aus dem Zufall der Simulation; gleiche Phase ergibt das gleiche Bild.
    - **Wann sie sich bewegt.** Nur in den Darstellungen Ruhe (ohne offenes Sheet, Panel, Halbblatt oder Bogen; Zielkarte und Zielzeile von 19 zählen nicht als Sheet) und Eröffnungsfahrt. In Rückkehr-Einsetzen und Nachweis-Folge und unter einem offenen Sheet steht sie still, damit das Zeichen allein spricht. In Fokus, Linienfilter, Hafenauswahl, Hafenwahl und Einstieg steht sie still und ihre Deckkraft fällt mit der Abdeckung in 200 ms auf 30 %. Im Lauf fehlt sie. Im Hintergrund steht die Zier-Uhr; danach läuft sie an derselben Stelle weiter, ohne nachzuholen. Heckwelle und Kielwasser folgen Regel 9 und 20.
    - **Reduzierte Bewegung.** Wellen, Brandung, Wolken, Fischerboote, Kran und Container stehen in ihrer Ruhelage. Möwen, Lichtkegel und Kielwasser entfallen, vom Leuchtfeuer bleibt der Punkt.
    - **Graustufen.** Zier unterscheidet sich von Zeichen durch Form, Ort und geringeren Kontrast, nie nur durch den Farbton.
18. **Freie Zier.** Maße in Einheiten des Referenzraums (Regel 3); alle Werte sind Startwerte aus dem Entwurf.

    | Element | Ebene | Zu sehen | Form und Bewegung | Grenze |
    | ---- | ---- | ---- | ---- | ---- |
    | Wellen | Z1 | Übersicht, Nahsicht | kurze, weiche Wellenstriche, etwa 10 Einheiten lang, heben und senken sich versetzt und wandern langsam; höchstens `wellen_zahl` 380 in der Welt | nur auf dem Meer |
    | Brandung | Z1 | Übersicht, Nahsicht | zwei helle Säume laufen in rund 6 s auf die Küste zu und blenden dabei auf und ab, Deckkraft höchstens `brandung_max` 34 % | unter Land und Küstenlinie; näher als `zier_luft` an einer Route blendet sie ganz aus |
    | Fischerboote | Z1 | Übersicht, Nahsicht | `boote_zahl` 7 kleine Boote mit Segel in Seitenansicht, höchstens 8 dp, Ecken gerundet; dümpeln in einem Feld von 14 × 9 Einheiten | nie auf oder an einer Route; tragen weder Bug noch Laderaum-Segment eines Rumpfs |
    | Wolken | Z2 | Übersicht, Nahsicht | `wolken_zahl` 6 weiche Flecken mit versetztem Schatten, ziehen in 150 bis 290 s über die Karte; Aufhellung in der Übersicht höchstens `wolken_hell` 12 %, in der Nahsicht die Hälfte, Schatten höchstens 15 % | unter allen Zeichen; über Land und Meer; zwei Wolken überlagern sich nie |
    | Möwen | Z2 | Übersicht, Nahsicht | `moewen_zahl` 9 weiche Bögen, kreisen langsam um Häfen; der Flügelschlag ist klein | ohne spitzen Winkel; ihre Bahn ist frei von Namen und Marken |
    | Leuchtfeuer | Z2 | Übersicht, Nahsicht | ein heller Punkt an der Küste nahe dem Heimathafen, ein weicher Lichtkegel dreht sich in `leucht_ms` 9 000 einmal; Deckkraft des Punkts 40 %, des Kegels höchstens 25 % | der Kegel blendet über Land und in Richtung von Namen und Marken aus; kein Blinken |

    In der Übersicht sind Fischerboote und Möwen mit `zier_klein` 0,5 gezeichnet.
19. **Kran und Container am Kai.** Beide stehen auf Z2 in der Nahsicht und in der Eröffnungsfahrt, nur an Häfen einer eigenen Linie (in der Eröffnungsfahrt immer an deren beiden Häfen), in der Übersicht nie. Sie zeigen nie etwas, das der Simulation widerspricht:
    - **Container.** `kisten = min(kisten_max, ab_div(teu_mit_weg, teu_je_kiste))` mit `teu_je_kiste` 30 und `kisten_max` 16; `teu_mit_weg` sind die wartenden TEU mit Weg im eigenen Netz, dieselbe Quelle wie die gefüllten Frachtpunkte. 0 bis 29 TEU zeigen keine Kiste, ab 480 TEU bleibt es bei 16. Die Zahl wechselt nur mit dem Snapshot, ohne Übergang. Genau zählen die Frachtpunkte.
    - **Kran.** Der Haken bewegt sich nur, solange ein eigenes Schiff im Zustand „Am Kai“ an diesem Hafen liegt; sonst steht der Kran still. Er trägt keine Kiste, weil die Lesesicht nicht sagt, ob gelöscht oder geladen wird. Ausnahme: Eröffnungsfahrt (Regel 21).
    - **Platz.** Beide wählen nach dem Reede-Feld einen freien Platz neben dem Hafen, immer mit der Ausdehnung von 16 Kisten. Ist keiner frei, entfallen beide zusammen.
20. **Kielwasser.** Neben jedem fahrenden eigenen Rumpf laufen auf Z2 je Seite bis zu drei kurze helle Striche vom Bug schräg nach hinten und blenden aus, mit derselben Dauer und Phase wie die Heckwelle (Schiffe und Reisen) und mit `welle_fps`. Es bleibt innerhalb von 6 dp neben der Rumpfkante und 8 dp hinter dem Heck. Wie die Heckwelle (Regel 9) beginnt es erst neben dem Hafenpunkt des Starthafens. Die drei Marken der Heckwelle bleiben unverändert. Stehende und fremde Rümpfe haben kein Kielwasser. Ein Strich, der näher als `zier_luft` an einem Namen, einer Zahl, Frachtpunkten, einer Marke oder Kerbe läge, entfällt in diesem Bild. Sonst verhält es sich wie die Heckwelle: Unter einem offenen Sheet läuft es weiter, unter einer Abdeckung mit 30 % Deckkraft, im Lauf und bei reduzierter Bewegung fehlt es, im Hintergrund zeichnet nichts. In Graustufen trennen es Ort und geringerer Kontrast vom Rumpf.
21. **Eröffnungsfahrt.** Einstieg (19) zeigt nach der Gründung einmal die erste Reise des Startschiffs gerafft. Ablauf, Texte und Dauer gehören 19, die Karte folgt seinen Rufen:
    - Sie fährt in `eroeffnung_ms` 800 (ease-in-out) auf den Start- und den Zielhafen, mit `eroeffnung_faktor` 3,5 mal `massstab_ue`, und am Ende ebenso zurück in die Übersicht.
    - Sie setzt nur das Startschiff auf seinen `rumpf_ort` zur Zeit, die 19 gibt; alles andere bleibt beim Snapshot. 19 darf die Zeit schon vor der Kamerafahrt setzen: Dann steht das Schiff in der Übersicht an diesem Ort, vor dem Ablegen im Starthafen. Namen, Taktringe, Belebung, Heckwelle und Kielwasser sind zu sehen.
    - Beim Laden und Löschen trägt der Kran Kisten, eine je `teu_je_kiste`, denn Menge und Richtung dieser Reise stehen fest. Die Menge übergibt 19 mit dem Ruf; die Karte nimmt sie nicht aus `ladung_teu`, dort steht nach der Ankunft schon die Rückladung. Was noch nicht geladen ist, steht so lange am Kai.
    - Auf Ruf steht neben dem Zielhafen einmal der Betrag, den 19 übergibt, etwa „+ 6 300“. Die Karte rechnet und liest ihn nicht selbst. Ohne Betrag steht kein Text.
    - Sie meldet keinen Treffer. Überspringen und die Rückkehr aus dem Hintergrund führen ohne Übergang ins Bild, das 19 dann ruft (Ankunft). Nach dem Ende steht die Übersicht des aktuellen Snapshots.
    - Bei reduzierter Bewegung steht der Ausschnitt sofort, und jede Szene ist ein stehendes Bild zu der Zeit, die 19 gibt.
    - **Rückblick.** Ruft 19 die Fahrt später noch einmal, nennt der Ruf kein Schiff. Die Karte zeigt dann einen Rumpf der Klasse des Startschiffs auf dem Bogen zwischen beiden Häfen, auch wenn dort keine Linie mehr besteht; eine Route zeichnet sie nur, wenn es sie gibt.
22. **Vorschau einer ersten Fernlinie** (Entscheidung des Nutzers 2026-12-24, neuer Einstieg). Auf Ruf von 19 mit zwei Häfen zeichnet die Karte auf Ebene 6 den Bogen zwischen ihnen als Messing-Strichelung, 2 dp, wie eine Prognose der kleinsten Stufe: ein Kurs, der noch nicht gefahren wurde. Die Striche laufen nicht. Die Vorschau hat kein Tipp-Ziel, erscheint nur in Ruhe und entfällt, sobald zwischen beiden Häfen eine eigene Linie besteht oder 19 sie beendet.
23. **Leben am eigenen Netz** (Entscheidung des Nutzers 2026-12-24, neuer Einstieg). Vier Elemente des Entwurfs gehören zum eigenen Netz. Sie sind leiser als jede Marke und ändern weder Ort noch Treffer noch Platzwahl:
    - **Schaukeln.** Eigene Rümpfe, fahrende und stehende, neigen sich langsam um höchstens `schaukel_grad` 3 Grad und heben sich um höchstens `schaukel_hub` 0,5 dp, jeder in eigener Phase, eine Schwingung in 4 bis 6 s. Der Entwurf zeigt 1,4 Grad an einem dreimal so großen Rumpf; bei 14 dp wäre das unsichtbar. Ort, Bug und Treffer bleiben die aus Regel 9. Fremde Rümpfe schaukeln nicht.
    - **Laufstriche.** Auf jeder eigenen Linie mit mindestens einem zugeteilten Schiff laufen auf Z3 helle Striche, 4 dp lang, 1 dp breit, alle `laufstrich_abstand` 18 dp, mit `laufstrich_weg` 5 dp/s in Richtung `hin`. Ton: Knochenweiß 75 %, also nie heller als ein Rumpf. Sie sagen nichts über Abfahrten. Eine Linie ohne Schiff hat keine.
    - **Hafenring.** Kommt ein eigenes Schiff an einem Hafen einer eigenen Linie an oder legt dort ab, läuft auf Z3 einmal ein Ring vom Hafenkern 20 dp nach außen und blendet in `hafenring_ms` 1 500 aus. Ton: Knochen-Zwei, höchstens 50 %. Je Hafen läuft höchstens einer; mehrere Schiffe zugleich lösen einen aus. Auslöser ist nur der Wechsel zwischen zwei Snapshots, die der Spieler nacheinander sieht. Unter einem Sheet, im Fokus, im Hintergrund oder nach einem Zeitsprung entfällt er und wird nicht nachgeholt.
    - **Ladung auf dem Rumpf.** Ein gefüllter eigener Rumpf trägt `kisten_bord = min(kisten_bord_max, aufrunden(ladung_teu / teu_je_kiste))` Kisten; `kisten_bord_max` ist 4 beim Küstenfrachter und 10 beim Hochseefrachter. Ein leeres Schiff trägt keine, 1 bis 30 TEU eine. Umriss-Rümpfe und fremde Rümpfe tragen nie welche. Die Kisten gehören zum Rumpf (Ebenen 7 und 9), stehen in der Zeichenliste und wechseln nur mit dem Snapshot. Ton: Hausfarbe, zur Hälfte mit Petrol-Grund gemischt, mindestens 3,65:1 gegen den Rumpf. Der Trenner der Laderaum-Segmente bleibt frei. Im Lauf fehlen sie, weil `ladung_teu` nur für den Snapshot gilt; in der Eröffnungsfahrt gilt die Menge von 19 mal dem Anteil des Umschlags.

    Schaukeln, Laufstriche und Hafenring bewegen sich nur, wenn sich nach Regel 17 Belebung bewegt; unter Sheet und Fokus stehen die ersten beiden still, im Lauf fehlen sie. Fahrende Rümpfe schaukeln im Takt der Heckwelle, alles andere mit `zier_fps`. Bei reduzierter Bewegung stehen die Rümpfe gerade, Laufstriche und Hafenring fehlen. Die Ladung bleibt dann sichtbar: Sie bewegt sich nicht und trägt eine Aussage.
24. **Kontur der Kartentexte** (Entscheidung des Nutzers 2026-12-24, neuer Einstieg). Jeder Text auf der Karte (Namen, Zahlen, Ziffern, Betrag der Eröffnungsfahrt) trägt wie im Entwurf eine Kontur von `text_kontur` 1,5 dp in Petrol-Grund mit 85 % Deckkraft. Sie trägt den Kontrast: Selbst unter voller Aufhellung hat ein Name 4,89:1 gegen seine Kontur. Platzwahl und Abstände rechnen weiter mit dem Text ohne Kontur.

### States and Transitions

Zwei unabhängige Achsen.

**Ausschnitt**

| Zustand | Maßstab | Ziehen | Übergang hinein |
| ---- | ---- | ---- | ---- |
| Übersicht | `massstab_ue` | nein | Ruf „Welt“ von 17 oder von 19 (vor dem ersten Schritt eines Teils; Nachzug N9), 250 ms; Start jedes Besuchs |
| Nahsicht | `nah_faktor · massstab_ue` | ein Finger | Ruf „Nah“ von 17, 250 ms |
| Auto-Versatz (Zusatz zu beiden) | unverändert | in der Nahsicht ja | Sheet auf oder zu, 200 ms |

**Darstellung**

| Zustand | Was anders ist | Hinein | Hinaus |
| ---- | ---- | ---- | ---- |
| Ruhe | Grundbild | Standard | – |
| Lauf (Zeitraffer) | Petrol-Tief; Positionen waagrecht gestaucht für den 56-dp-Streifen von System 16; keine Namen, Marken, Frachtpunkte, Prognose, Nachweis, Heckwelle, Belebung; ein Tipp meldet nur „Lauf beenden“ an 16; Ausschnitt fest auf Übersicht | Ruf von 16 beim Öffnen | 16 meldet Ende: Streifen hinaus (16), Karte in 150 ms auf volle Breite und Petrol-Grund |
| Rückkehr-Einsetzen | Marken und Frachtpunkte setzen ein (Engpass und Grundsätze, 200 ms), danach schließt der Nachweis (Folge in Nachweis) | Meldung „Ende“ von 16, nach Lauf, nach Aufholen oder ohne Lauf (Zeitraffer, Zustände) | Ende der Folge, oder Tipp: sofort Schlussbild. In beiden Fällen meldet die Karte 16 einmal „Ende der Einsetz-Folge“, ohne bereiten Nachweis direkt nach den Marken, bei reduzierter Bewegung im selben Bild wie das Schlussbild |
| Nachweis-Folge (im Besuch) | Folge des Schließens nach Nachweis (Visual/Audio), ohne Einsetzen der Marken | ein Nachweis wird Bereit, während die Karte frei ist (kein Sheet, Fokus, Einstieg, Halbblatt), oder die Karte wird mit einem bereiten Nachweis frei, auch direkt nach dem Schließen des Halbblatts (Nachweis, „Ergebnis wird während eines Besuchs fertig“; Zeitraffer, Edge Cases) | Ende der Folge, oder Tipp: sofort Schlussbild. Keine Meldung; 17 wartet nach seiner Regel 18 |
| Fokus | Abdeckung, Freistellung nach Brennpunkte und Maßnahmen | Ruf von 17 mit Brennpunkt | Ruf von 17, 200 ms |
| Linienfilter | Abdeckung, Frachtpunkte nur der Linie | Ruf von 17 mit Linie | Ruf von 17, 200 ms |
| Hafenauswahl | Abdeckung wie Fokus; frei bleiben der Hafen, seine Marke und die eigenen Routen, die ihn anlaufen (Entscheidung des Nutzers) | Ruf von 17 beim Öffnen des Hafen-Panels | Ruf von 17, 200 ms |
| Hafenwahl | Form „Wählen“: Abdeckung wie Hafenauswahl; frei bleiben alle wählbaren Häfen, nicht erschlossene Häfen stehen hohl, gewählte tragen ihre Ziffer 1 bis 4 in Reihenfolge. Form „ein Hafen“ (Schiffs- und Kaikauf): Abdeckung wie „Wählen“; frei bleiben die wählbaren Häfen, nicht wählbare stehen hohl, der gewählte trägt einen Ring statt einer Ziffer; Treffer wertet 17 (Entscheidungs-Oberfläche Regel 19; UX-Spec `investieren.md`, IV10, Entscheidung des Nutzers 2026-12-08, kein neues Verhalten der Karte außer dieser Kennzeichnung). Form „nur zeigen“: frei bleiben nur die übergebenen Häfen einer Region, hohl (noch nicht erschlossen), mit Namen, ohne Ziffern. Treffer meldet die Karte in beiden Formen wie in Regel 15; 17 wertet in „Wählen“ einen Brennpunkt am Hafen als Treffer dieses Hafens und in „nur zeigen“ keinen Treffer (Entscheidungs-Oberfläche Regel 19; Nachzug 2026-11-18 zu K2a, kein neues Verhalten der Karte) | Ruf von 17 bei „Linie anlegen“ mit den gewählten Häfen; Ruf von 17 „nur zeigen“ beim Erschließen einer Region | Ruf von 17, 200 ms |
| Einstieg | Abdeckung neutral und höher; frei bleibt nur das gerufene Element (Hafen, Linie, Rumpf, Frachtpunkte eines Hafens oder Brennpunkt-Marke) samt Führungsring | Ruf von 19 | Ruf von 19 |
| Eröffnungsfahrt | Ausschnitt auf Start- und Zielhafen, Startschiff zur Zeit von 19, Belebung an (Regel 21; Entscheidung des Nutzers 2026-12-24, neuer Einstieg) | Ruf von 19 nach der Gründung | Ruf von 19, 800 ms zur Übersicht |

Lauf und Eröffnungsfahrt schließen alle anderen Darstellungen aus. Wie sich die Belebung je Darstellung verhält, steht in Regel 17. Fokus, Linienfilter, Hafenauswahl, Hafenwahl und Einstieg schließen einander aus; der letzte Ruf gilt. Kommt während Rückkehr-Einsetzen oder Nachweis-Folge ein solcher Ruf, steht zuerst das Schlussbild, dann gilt der Ruf.

### Interactions with Other Systems

| System | Richtung | Was fließt | Besitzer der Schnittstelle |
| ---- | ---- | ---- | ---- |
| Weltdaten | liest | Hafenlage, `namen_seite`, Bögen, Küsten, Namen | Weltdaten |
| Liniennetz und Takt | liest | Lesesicht: Linien, `haefen`, `takt_h`, `abfahrten_je_tag`, `schiffe_bedarf`, Lage; Übergänge nach Annahme | Liniennetz und Takt |
| Schiffe und Reisen | liest | Lesesicht je Schiff: Zustand, Ort, `t_start`, `t_ankunft`, `richtung` | Schiffe und Reisen |
| Engpass und Grundsätze | liest | Engpassliste des Spielers (höchstens `engpass_max` 3), Grund | Engpass und Grundsätze |
| Fracht und Nachfrage | liest | Wartende TEU je Hafen mit und ohne Weg, je Linie und Richtung; `teu_je_punkt` 120 ist Stellschraube der Karte | Fracht und Nachfrage (Werte), Karte (Skala) |
| Brennpunkte und Maßnahmen | liest | Brennpunktliste, Art, Ort, gewählte Maßnahme | Brennpunkte und Maßnahmen |
| Prognose | liest | Stufe, Muster, Bahn der stehenden und der gewählten Strichelung, Grundsatz-Bogen | Prognose |
| Nachweis | liest | Bahnen mit Nachweis, Zustand Bereit oder Gesehen, Reihenfolge | Nachweis |
| Ereignisse (klein) | liest | Ereignis je Hafen: angekündigt oder aktiv, Schub oder Flaute | Ereignisse |
| KI-Reederei | indirekt | Linien und Rümpfe über Liniennetz und Schiffe; Fremd 1, Linie 2 dp (beantwortet KI-Reederei Open Question 6) | Karte |
| Reederei-Identität (18) | liest | Hausfarbe; Heimathafen für das Leuchtfeuer (Regel 18) | Reederei-Identität |
| Zeitraffer, Rückkehr, Logbuch (16) | gibt und erhält | 16 ruft Lauf, gibt die Zeit des gezeigten Stands, meldet Ende und die Halbblatt-Oberkante (Regel 7); die Karte meldet „Tipp im Lauf“ und „Ende der Einsetz-Folge“ | Karte |
| Entscheidungs-Oberfläche (17) | gibt und erhält | 17 ruft Nah oder Welt, Fokus, Linienfilter, Hafenauswahl, Hafenwahl, meldet Sheet-Oberkante; die Karte meldet Treffer (Art, Kennung, Bildpunkt), Ausschnitt-Zustand und Element-Rechtecke | Karte |
| Einstieg (19) | gibt und erhält | 19 ruft Abdeckung und Führungsring für ein Element und vor einem Teil „Welt“; die Karte liefert dessen Rechteck. Für die Eröffnungsfahrt (Regel 21) ruft 19 Beginn mit beiden Häfen und Schiff oder ohne Schiff (Rückblick), die gezeigte Zeit je Bild, Umschlag, Erlös mit Betrag und Ende; für die Vorschau (Regel 22) zwei Häfen und Ende | Karte |
| Audio (26) | – | Die Karte spielt keine Töne | – |

**Abgleich:** Brennpunkte und Maßnahmen (Visual/Audio, Zeile „Karte, `grundsatz_setzen`“) und Prognose (Visual/Audio, Entscheidung des Nutzers 2026-11-14) zeichnen beide einen offenen Messing-Bogen um den Hafen; die Karte folgt Prognose. Der Nachzug in Brennpunkte und Maßnahmen ist ausgeführt (2026-11-16).

## Formulas

`systems-designer`-Linse angewendet (Lean-Modus, Abschnitt mit hohem Risiko). Mockup: `.playwright-mcp/kn-formeln.png`. Alle Längen in dp; „Bild“ heißt Bildschirm-dp, „Referenz“ heißt Referenzraum der Weltdaten (390 × 844). Alle Werte sind Startwerte; `teu_je_punkt` (120, Fracht und Nachfrage) wird nur gelesen. Die Karte erzeugt keine Rückkopplung, weil sie nicht auf die Simulation wirkt.

### massstab_ue

The massstab_ue formula is defined as:

`massstab_ue = min((B − 2·rand_seite) / 390, (H − safe_o − rand_o − leiste_h − safe_u) / 844)`

`rand_o` = `rand_oben_band`, wenn ein Hinweisband steht, sonst `rand_oben` (Regel 14; W3).

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| B | float | 320 bis 480 | calculated | Bildbreite in dp (Hochformat) |
| H | float | 568 bis 1000 | calculated | Bildhöhe in dp |
| rand_seite | float | 12 bis 32 | data file | Gesperrter Seitenrand (Regel 14), Startwert 20 |
| rand_oben | float | 16 bis 40 | data file | Gesperrter Rand unter der Safe Area oben (Regel 14), Startwert 24 |
| rand_oben_band | float | 44 bis 60 | data file | Gesperrter Rand oben, solange ein Hinweisband steht (Regel 14), Startwert 44; mindestens die Trefferfläche des Bands (44 dp, 17 Regel 21) (UX-Spec `hauptbildschirm.md`, W3, Entscheidung des Nutzers 2026-12-06) |
| safe_o, safe_u | float | 0 bis 60 | calculated | Safe Area oben und unten, vom Betriebssystem |
| leiste_h | float | 56 bis 96 | data file | Höhe der Leiste von System 17, Startwert 72; gehört 17 (Entscheidungs-Oberfläche, Formulas) |

**Output Range:** etwa 0,5 bis 1,1. Keine Untergrenze (Entscheidung des Nutzers): Auf kleinen Geräten rücken die Häfen enger, Ringstapel fallen nach `ringe_ueberlappen` auf einen Ring plus Ziffer, die Nahsicht hilft. Die Welt steht mittig in der Kartenfläche; die übrige Breite verteilt sich links und rechts.
**Example:** 390 × 844 mit Safe Area 47 und 34: min(350 / 390 = 0,897; 667 / 844 = 0,790) = **0,790**. Die Welt ist 308 dp breit, 40,9 dp Rand je Seite, also mehr als `rand_seite`. iPhone SE (375 × 667, 20 und 0): min(0,859; 551 / 844 = 0,653) = 0,653. Mit stehendem Hinweisband: Referenz 647 / 844 = **0,767**, iPhone SE 531 / 844 = 0,629 (W3). Erscheint oder verschwindet ein Band, wechselt die Karte ohne Übergang auf den neuen Maßstab, wie bei einer Änderung des Bildmaßes (Zeitraffer, Rückkehr, Logbuch, Edge Cases; Karte OQ-10, Entscheidung des Nutzers 2026-12-08).

### nah_versatz

The nah_versatz formula is defined as:

`s_n = nah_faktor · massstab_ue`
`vx' = clamp(vx, kf_rechts − 390·s_n, kf_links)` falls `390·s_n ≥ kf_rechts − kf_links`, sonst `vx' = kf_links + (kf_rechts − kf_links − 390·s_n) / 2`; senkrecht gleich mit `kf_oben`, `kf_unten` und 844

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| nah_faktor | float | 1,5 bis 3 | data file | Vergrößerung der Positionen in der Nahsicht, Startwert 2 |
| vx, vy | float | beliebig | calculated | Gewünschte Bildlage der Referenz-Ecke (0, 0) nach Ziehen oder Zentrieren |
| kf_links, kf_rechts, kf_oben, kf_unten | float | Bildmaße | calculated | Ränder der Kartenfläche (Regel 3) |

**Output Range:** Die Welt bedeckt die Kartenfläche immer ganz oder steht in der zu schmalen Richtung mittig. Der Rand bremst hart, ohne Gummiband. Beim Einschalten ist `vx` so gewählt, dass die Mitte (Regel 5) in der Mitte der Kartenfläche liegt, danach geklemmt.
**Example:** 390 × 844, `s_n` = 1,581: Die Welt ist 616 dp breit, die Kartenfläche 350 dp (`kf_links` 20, `kf_rechts` 370, `kf_oben` 71). `vx` liegt zwischen 370 − 616,4 = −246,4 und 20. Mitte Hamburg (Referenz 192): `vx` = 195 − 192 · 1,581 = −108,5, zulässig.

### auto_versatz

The auto_versatz formula is defined as:

`frei_u = sheet_oben − fokus_luft`
`dy = clamp(0, kf_oben − r_oben, frei_u − r_unten)` falls `r_unten − r_oben ≤ frei_u − kf_oben`, sonst `dy = kf_oben − r_oben`; waagrecht entsprechend mit `kf_links` und `kf_rechts`, ohne Sheet

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| sheet_oben | float | kf_oben bis H | calculated | Oberkante des Sheets (gemeldet von System 17) oder des Rückkehr-Halbblatts (gemeldet von System 16, Regel 7) |
| fokus_luft | float | 8 bis 32 | data file | Abstand des Fokus zur Sheet-Kante, Startwert 16 (gleich dem weichen Rand der Freistellung) |
| r_oben, r_unten | float | Bildmaße | calculated | Fokus-Rechteck: Hülle aller freigestellten Elemente samt Namen |
| dy | float | negativ bis positiv | calculated | Verschiebung der Karte, Übergang 200 ms ease-out |

`clamp(x, lo, hi)` liefert x, begrenzt auf [lo, hi]. Steht das Rechteck schon frei, ist `dy` = 0 und die Karte bewegt sich nicht.

**Output Range:** Betrag höchstens Bildhöhe. Liegt `sheet_oben` unter `kf_oben` + 44, gilt der Fall „passt nicht“.
**Example:** Rechteck 160 bis 520, `kf_oben` 71 (Safe Area 47 plus `rand_oben` 24), Sheet ab 470: `frei_u` = 454, Höhe 360 ≤ 383, also `dy` = clamp(0, −89, −66) = **−66**.

### platz_kosten

The platz_kosten formula is defined as:

`platz_kosten(element, sektor) = 1000 · kollisionen + 10 · schritte_vorzug + 0,01 · sektor_nr`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| kollisionen | int | 0 bis 20 | calculated | Zahl der festen oder schon gewählten Elemente, deren Mindestabstand (Art Bible „Beschriftung und Freiraum“) das Element im Sektor verletzt; der Bildrand mit 12 dp zählt als ein Element |
| schritte_vorzug | int | 0 bis 6 | calculated | Sektorschritte zum nächsten Vorzugssektor. Name: siehe unten. Engpass-Marke: zur Mitte der größten zusammenhängenden Folge routenfreier Sektoren (Art Bible: „im größten routenfreien Sektor“; bei gerader Länge die kleinere der beiden Mitten). Frachtpunkte: siehe unten. Sonst 0 |
| sektor_nr | int | 0 bis 11 | constant | Sektor zu 30 Grad, 0 beginnt rechts (0 bis 30 Grad), Zählung im Uhrzeigersinn |

Vorzugssektor eines Namens: Bei `namen_seite` = `land` jeder Sektor, dessen Mittelpunkt im Abstand `vorzug_r` 24 dp vom Hafen im Umriss der eigenen Landmasse liegt (der mit der nächsten Küste; eine Küste gegenüber zählt nicht); bei `see` jeder, dessen Mittelpunkt nicht darin liegt. Gibt es keinen, ist `schritte_vorzug` 0 für alle. Der kleinste Wert gewinnt; der Summand `0,01 · sektor_nr` macht den Gleichstand eindeutig.

Direktplatz des Namens: Geprüft wird vor den Sektoren, in der Folge rechts, links, darüber, darunter, nur auf Seiten mit einem Vorzugssektor (darüber und darunter müssen beide angrenzenden Sektoren Vorzugssektoren sein); danach rechts und links auch, wenn der Vorzugssektor einen Schritt daneben liegt (schmale Landzungen). Der Abstand vom Kernrand ist 8 dp (`2 · platz_luft`), an einem Wendehafen einer eigenen Linie `platz_luft` zum Viererstapel; der Name darf bis 6 dp nach außen rücken, ohne Ringe zuletzt bis 4 dp näher heran. Der Platz gilt nur ohne Kollision und wenn jeder andere Hafenkern mindestens doppelt so weit von der nächsten Namenskante liegt wie der eigene. Sonst entscheidet `platz_kosten`; beim Namen kommen dort 0,1 je dp Abstand der nächsten Kante zum Kern hinzu, damit bei gleichen Schritten der nähere Platz gewinnt; nimmt er dem Reede-Feld den letzten Sektor, gilt die Wahl ohne diesen Summanden. Ein Name mit Leerzeichen bricht um, wenn er damit um mehr als 0,5 günstiger steht. Frachtpunkte: `schritte_vorzug` ist 6 minus Schritte zur Namensseite, sie stehen also vom Namen abgewandt; bleibt dann kein Platz für das Reede-Feld, gilt 0 für alle.

**Output Range:** 0 bis etwa 20 060. Ab 1000 hat der Sektor eine Kollision; ist das Minimum ≥ 1000, folgt für die Engpass-Marke der Rückfall aus Engpass und Grundsätze (Edge Cases), für die übrigen der Ablauf der Art Bible (Name: wandern, umbrechen, kürzen; Frachtpunkte: 1 Punkt plus Zahl; Reihe und Reede: nächste Dichte-Stufe), jeder Schritt neu bewertet.
**Example:** Rotterdam, Name `land`. Routen belegen die Sektoren 0, 1, 3, 4, 10. Die routenfreien Folgen sind {2}, {5 bis 9} und {11}; die größte hat die Mitte 7, die Marke wählt Sektor 7 (Kosten 0,07; Sektor 2 hätte 50,02). Für den Namen liegen die Sektoren 2, 5 und 6 auf Land. Der Direktplatz und die näheren Plätze in 5 und 6 nähmen dem Reede-Feld den letzten Sektor; ohne den Nähe-Summanden kostet Sektor 2 0,02 und gewinnt. Der Name steht in Sektor 2.

### dichte_stufe

The dichte_stufe formula is defined as:

`korridor_l = 3 · rumpf_l_max + 2 · rumpf_luft`
`stufe = 3` falls weder Abfahrtsreihe noch Reede-Feld mit 1 Rumpf plus Ziffer einen Sektor mit `platz_kosten` < 1000 findet; sonst `stufe = 2` falls der Korridor eine fremde Route, die Engpass-Marke oder eine Bahn berührt; sonst `stufe = 1`
`strecke_kurz = 2 · (korridor_start + rumpf_l_max)`
`reihe_start(l) = clamp(strecke / 2 − l, hafen_d / 2 + rumpf_luft, korridor_start)` falls `strecke < strecke_kurz`; sonst `korridor_start`
Kurze Strecke: Der Korridor reicht von `reihe_start(rumpf_l_max)` bis `max(strecke / 2, reihe_start(rumpf_l_max) + rumpf_l_max)`; Breite und Achse bleiben. Die Zahl zählt nicht zum Korridor, sonst rückt in dichten Netzen die Engpass-Marke vom Hafen weg.
Hysterese: Eine niedrigere Stufe gilt erst, wenn ihr Platz auch mit `dichte_puffer` zusätzlichem Abstand frei ist.

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| rumpf_l_max | float | 22 | constant | Längster Rumpf (Hochseefrachter, Art Bible); wächst mit neuen Klassen |
| rumpf_luft | float | 2 | constant | Abstand zwischen Rümpfen (Schiffe und Reisen) |
| korridor_l | float | 70 | calculated | Länge des Korridors der Abfahrtsreihe ab dem Kai-Bereich (31 dp), Mittelachse 9 dp neben der Route auf der Seite der Stundenmarken, gegenüber dem Bahnenband der eigenen Route (Entscheidung des Nutzers 2026-12-22, Variante A; vorher lagen Reihe und Band auf derselben Seite und überlappten) |
| strecke | float | > 0 | calculated | Abstand der beiden Hafenkerne im Bild in dp (Luftlinie), im aktuellen Ausschnitt |
| strecke_kurz | float | 106 | calculated | Darunter gilt Regel 10, „Kurze Strecke“ |
| korridor_start | float | 31 | data file | Beginn des Korridors ab dem Hafenkern (Kai-Bereich) |
| l | float | 14 oder 22 | data file | Länge des gezeichneten Rumpfs nach Klasse; auf kurzer Strecke gilt `reihe_start(l)` auch für „Wartet auf Kai“ |
| dichte_puffer | float | 2 bis 12 | data file | Zusatzabstand für den Abstieg, Startwert 6 |

**Output Range:** 1, 2 oder 3. Die Stufe wird nur in der Platzwahl bestimmt (Regel 11), nie bei einer Ankunft.
**Example:** Rotterdam mit drei Routen: Der Korridor der Linie nach Dakar berührt die Route nach New York → Stufe 2. Die Linie nach New York wird aufgelöst; der Korridor ist frei, mit 6 dp Puffer aber erst 4 dp von der Marke entfernt → Stufe 2 bleibt bis zur nächsten Platzwahl, in der auch der Puffer frei ist.
**Example (kurze Strecke):** Hamburg und Rotterdam liegen im Bild 48 dp auseinander, `strecke / 2` = 24. Ein Küstenfrachter (14 dp) beginnt 10 dp vom Kern und endet in der Mitte. Der Korridor reicht von 7 bis 29 dp. Bei 32 dp Abstand beginnt der Rumpf bei 7 dp und ragt 5 dp über die Mitte, weil er nie im Hafenkern steht.

### ringe_ueberlappen

The ringe_ueberlappen formula is defined as:

`ringe_ueberlappen(h1, h2) = |p1 − p2| < 2 · r_stapel + ring_luft`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| p1, p2 | Vektor | Bildmaße | calculated | Bildlage der Hafenkerne im aktuellen Ausschnitt |
| r_stapel | float | 19 | constant | Halber Viererstapel, 38 dp (Liniennetz und Takt) |
| ring_luft | float | 0 bis 6 | data file | Mindestluft zwischen zwei Stapeln, Startwert 2 |

**Output Range:** wahr oder falsch, je Hafenpaar mit mindestens einer dort wendenden eigenen Linie. Wahr: Beide zeigen einen Ring und die Ziffer der Abfahrten in Knochen-Zwei (Liniennetz und Takt AC-85). Im Wechsel zur Nahsicht neu bewertet.
**Example:** Hamburg–Rotterdam, Referenzabstand 60,4: Übersicht 0,790 → 47,7 dp, nicht überlappend. iPhone SE 0,653 → 39,4 dp, überlappend. 320 × 568 bei 0,536 → 32,3 dp, überlappend.

### treffer

The treffer formula is defined as:

`kandidat(z) = (d(z) ≤ r(z))`; Ergebnis ist der Kandidat mit dem kleinsten `(rang(z), d(z), kennung(z))`, sonst „leer“

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| d(z) | float | 0 bis Bildmaß | calculated | Abstand des Tipps zum Ziel: Hafen zum Kern, Linie zum nächsten Punkt des Bogens, Engpass-Marke zu ihrem Mittelpunkt, Kerbe zur Mitte ihres V-Knicks |
| r_hafen | float | 18 bis 28 | data file | Trefferradius Hafen, Marke und Kerbe, Startwert 22 (44 dp Ziel, Säule 2; Nachweis AC-72) |
| r_linie | float | 14 bis 28 | data file | Trefferradius Linie, Startwert 22 |
| rang(z) | int | 0 bis 4 | constant | 0 Kerbe, 1 Brennpunkt, 2 Hafen, 3 eigene Linie, 4 fremde Linie; im Kreis `r_hafen` eines Hafens zählen nur dessen Ziele (Regel 15) |
| kennung(z) | int | ≥ 1 | calculated | Hafenkennung, `quelle` der Linie beziehungsweise Log-Position des Nachweis-Eintrags der Kerbe; Kerben mit gleichem Rang im Radius werden nicht entschieden, sondern gemeinsam gemeldet |

Ein Hafen oder eine Linie mit Brennpunkt hat Rang 1. Liegt der Tipp im Kreis `r_hafen` um einen Hafenkern, sind nur Ziele dieses Hafens Kandidaten (Brennpunkt am Hafen, Hafen); bei zwei solchen Kreisen gilt der nähere Hafen, bei Gleichstand die kleinere Kennung. Linien, auch mit Brennpunkt, sind nur außerhalb aller Hafenkreise Kandidaten (Regel 15). Ein Rumpf auf einer Linie zählt als Punkt dieser Linie; ein Rumpf ohne Linie als Punkt am nächsten Hafen. Tipps in gesperrten Rändern, in der Freihaltezone oder auf einem Sheet werden nicht bewertet.

**Output Range:** genau ein Ziel oder „leer“. **Example:** Tipp 10 dp neben Rotterdam und 6 dp neben der Route Rotterdam–Dakar: Hafen (Rang 2) schlägt Linie (Rang 3). Hat Rotterdam einen Engpass, meldet die Karte den Brennpunkt (Rang 1). Ist die Linie Rotterdam–Dakar aus dem Takt, meldet derselbe Tipp trotzdem den Hafen Rotterdam, weil er im Hafenkreis liegt; ein Tipp auf den Bogen 40 dp von beiden Häfen meldet den Brennpunkt der Linie.

### bildrate

The bildrate formula is defined as:

`bildrate_ruhe = max(rate_rumpf, rate_zier)`

`rate_rumpf = welle_fps` falls ein eigener fahrender Rumpf im Bild ist und keine reduzierte Bewegung gilt; sonst `rumpf_fps` falls irgendein fahrender Rumpf im Bild ist; sonst 0.

`rate_zier = zier_fps` falls sich Belebung nach Regel 17 oder 23 bewegt und mindestens eines ihrer Elemente im Bild ist; sonst 0 (Entscheidung des Nutzers 2026-12-24, neuer Einstieg).

Der langsamere Takt fällt auf Bilder des schnelleren; die Raten addieren sich nie. Während Übergang oder Ziehen: Bildrate des Geräts.

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| welle_fps | int | 4 bis 15 | data file | Bilder je Sekunde für die Heckwelle, Startwert 10 (Entscheidung des Nutzers; Gerätetest entscheidet) |
| zier_fps | int | 4 bis 15 | data file | Bilder je Sekunde für die Belebung, vorsichtiger Startwert 10: nicht mehr als die Heckwelle heute; am iPhone nicht gemessen (OQ-11) |
| rumpf_fps | float | 0,2 bis 2 | data file | Bilder je Sekunde für die Rumpfbewegung, Startwert 1 |
| welle_weg | float | 8 | constant | Weg einer Wellenmarke in 1,6 s (Schiffe und Reisen) |

**Output Range:** 0 bis 15 Bilder/s im Leerlauf. Schrittweite der Welle `welle_weg / 1,6 / welle_fps` = 0,5 dp bei 10/s, 1,25 dp bei 4/s.
**Example:** Ein Rumpf fährt 300 dp in 27,9 h, also 0,5 dp in 3 Minuten; bei 1 Bild/s bewegt er sich 0,003 dp je Bild. Mit Welle: 10 statt 60 Bildern/s, ein Sechstel. Mit Belebung und Welle bei je 10: weiter 10, nicht 20. Neu ist: Die Karte ruht mit Belebung auch ohne fahrende Rümpfe nicht mehr, sie zeichnet dann 10 statt 0 bis 1 Bilder/s.

### rumpf_ort

The rumpf_ort formula is defined as:

`a = clamp((t − t_start) / (t_ankunft − t_start), 0, 1)` falls `t_ankunft > t_start`, sonst `a = 1`; Ort = Punkt des Bogens bei Bogenlänge `a · kartenlaenge_bogen`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| t | int (s) | ≥ 0 | calculated | Spielzeit des gezeigten Stands; im Lauf die Zeit von System 16 |
| t_start, t_ankunft | int (s) | ≥ 0 | Schiffe und Reisen, Lesesicht | Abfahrt und Ankunft des Abschnitts |
| kartenlaenge_bogen | float | 40 bis 2000 | calculated | Länge der Bögen des Abschnitts im aktuellen Maßstab (Weltdaten, Formel kartenlaenge) |

**Output Range:** a in [0, 1]; kein Rumpf verlässt seinen Abschnitt. **Example:** `t − t_start` = 3600 s, Abschnitt 10 000 s, Bogen 120 dp → 43,2 dp ab Abfahrt.

### stauchung_x

The stauchung_x formula is defined as:

`stauchung_x = (B − streifen_b) / B`; Bild-x im Lauf = `streifen_b + x_ue · stauchung_x`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| streifen_b | float | 56 | constant | Breite des Logstreifens (Art Bible, Zeitraffer; besitzt System 16) |
| B | float | 320 bis 480 | calculated | Bildbreite |
| x_ue | float | 0 bis B | calculated | Bild-x eines Punkts in der Übersicht; der ganze Bildschirm wird gestaucht, nicht nur die Welt (Entscheidung des Nutzers) |

**Output Range:** 0,825 bis 0,883. **Example:** 390 dp: 334 / 390 = **0,856**. Referenz-x 0 liegt in der Übersicht bei 40,9 dp, im Lauf bei 56 + 40,9 · 0,856 = 91,0 dp. Nur Positionen werden gestaucht (Regel 6).

## Edge Cases

`systems-designer` nicht eigens konsultiert — Lean-Modus. Mockup: `.playwright-mcp/kn-edge.png`.

**Daten**

- **If die Darstellungsdaten eines Paars fehlen oder fehlerhaft sind** (Weltdaten, Edge Cases): Die Karte zeichnet die Strecke als gerade Linie zwischen den Häfen; Rümpfe fahren nach `rumpf_ort` auf ihr. Fehlt die Lage eines Hafens, wird er weder gezeichnet noch getroffen; in den Listen von System 17 bleibt er.
- **If eine Lesesicht für ein Element nichts liefert** (etwa „Prognose wird gerechnet“): Das Element entfällt ohne Platzhalter, alles andere bleibt; die Platzwahl läuft nicht neu, weil das Bahnenband ohnehin reserviert ist.
- **If die Hausfarbe fehlt** (Reederei-Identität nicht geladen oder noch nicht gebaut): Die Karte nutzt Minze `#40D0B0` aus der Hausfarben-Palette der Art Bible.
- **If `t_ankunft ≤ t_start` oder `t` außerhalb des Abschnitts liegt**: `a` wird geklemmt, der Rumpf steht am Ziel beziehungsweise am Start (`rumpf_ort`).
- **If der Snapshot in der Zeit zurückspringt** (etwa nach dem Laden): Das Bild zeigt den neuen Stand ohne Übergang; es gibt keine Rückwärtsfahrt.

**Platz**

- **If an einer Route Bahnen gestapelt sind** (Prognose: bis zu 3 bestätigte und 1 gewählte, je 4 dp weiter außen): Die Platzwahl reserviert immer das volle Bahnenband von `bahnenband` 18 dp (4 × 4 dp plus 1,5 dp halbe Höchststärke, aufgerundet) (Entscheidung des Nutzers 2026-12-22: Bahnen 4 dp auseinander, Stärken 1,5 / 2 / 3 dp, damit gestapelte Bahnen nicht verschmelzen) auf der Seite gegenüber den Stundenmarken, auch ohne Prognose (Entscheidung des Nutzers). Die Abfahrtsreihe liegt auf der Seite der Stundenmarken und berührt das eigene Bahnenband nie; Stundenmarken im Bereich der Reihe werden weiter gezeichnet und liegen unter den stehenden Rümpfen, die sie teilweise verdecken dürfen (Entscheidung des Nutzers 2026-12-22, Variante A). So springt keine Marke und kein Name, wenn eine Bahn dazukommt.
- **If die Engpass-Marke keinen Sektor mit `platz_kosten` < 1000 findet**: Es gilt der Rückfall aus Engpass und Grundsätze (Platzwahl): Die Marke rückt auf der Winkelhalbierenden des größten routenfreien Sektors nach außen, bis die Abstände gelten, mit 12 dp zum Bildrand; reicht das nicht, nimmt sie den nächstgrößeren Sektor. Scheitert das an allen Sektoren, steht sie im Sektor mit den wenigsten Kollisionen und entfällt nie (Entscheidung geht vor Orientierung, Art Bible). Der Name weicht nach der Folge der Art Bible aus.
- **If der Name auch nach Wandern und Umbrechen keinen Platz findet**: Er wird gekürzt; den vollen Namen nennt das Hafen-Panel (System 17). Der Ereignis-Winkel bleibt stehen (Ereignisse).
- **If die Nahsicht aktiv ist**: Als Bildrand für die 12-dp-Regel zählt der Rand der Welt, nicht der Bildschirm. Beim Ziehen dürfen Namen aus dem Bild laufen; die Platzwahl läuft nicht neu.

**Ausschnitt**

- **If das Fokus-Rechteck höher ist als der freie Teil über dem Sheet**: Seine Oberkante steht am oberen Rand der Kartenfläche, der Rest liegt unter dem Sheet (`auto_versatz`).
- **If der Brennpunkt bei offenem Sheet verschwindet**: Freistellung und Versatz bleiben, bis System 17 den Fokus beendet (Brennpunkte und Maßnahmen, „Hier klemmt nichts mehr“).
- **If sich das Bildmaß ändert** (Drehung, Split-View, Browserleiste, Safe Area): `massstab_ue` und Platzwahl werden ohne Übergang neu gerechnet; die Nahsicht behält ihre Mitte; ein bestehender Auto-Versatz wird neu gerechnet.
- **If das Gerät im Querformat ist**: Die Karte rechnet nach `massstab_ue`, die Höhe begrenzt dann den Maßstab. Einen Hinweis auf das Hochformat zeigt System 17 (Open Questions).
- **If `massstab_ue` auf kleinen Geräten unter 0,7 fällt**: Keine Untergrenze (Entscheidung des Nutzers); Ringstapel fallen nach `ringe_ueberlappen` zusammen, die Nahsicht hilft. Tests laufen auf 390 × 844.

**Eingabe**

- **If während eines Übergangs (200 oder 250 ms) getippt wird**: Der Übergang springt ans Ende, der Tipp wird im Endzustand bewertet.
- **If ein zweiter Finger aufsetzt oder gepincht wird**: Der zweite Finger wird ignoriert; die Karte zoomt nie. Browser-Zoom und Doppeltipp-Zoom müssen technisch gesperrt sein (→ wird ein ADR).
- **If ein Tipp genau auf der Grenze eines gesperrten Rands liegt**: Der Rand gewinnt, der Tipp wird nicht bewertet.
- **If zwei Häfen im Trefferradius liegen**: Der kleinere Abstand gewinnt, bei Gleichstand die kleinere Kennung (`treffer`).
- **If die halbe Strecke kürzer ist als Hafenkern, Abstand und Rumpf zusammen** (Regel 10, „Kurze Strecke“): Der Rumpf beginnt 7 dp vom Hafenkern und ragt über die Mitte. Er liegt dann, wie ein Schiff am Kai, über den äußeren Taktringen.
- **If eine Kerbe über einem Rumpf oder einer Route liegt**: Die Kerbe gewinnt (Rang 0). Liegt der Tipp im Kreis eines Hafens, gewinnt der Hafen; der Nachweis bleibt über die Liste von System 17 erreichbar (Regel 15).
- **If zwei Kerben im Trefferradius liegen**: Ein Treffer meldet beide; System 17 zeigt beide Ergebniskarten im Sheet (Nachweis, Game Feel).
- **If über den Rand der Welt gezogen wird**: Die Karte bleibt am Rand stehen (`nah_versatz`), ohne Gummiband.
- **If während des Laufs „Nah“ gerufen oder getippt wird**: „Nah“ wird ignoriert; der Tipp meldet „Lauf beenden“ an System 16.

**Zeit**

- **If beim Ziehen ein neuer Snapshot kommt**: Der Inhalt aktualisiert sich, der Ausschnitt folgt weiter dem Finger.
- **If in der Nahsicht eine Linie angelegt oder aufgelöst wird**: Die Platzwahl läuft (Regel 11), der Ausschnitt bleibt.
- **If der Tab im Hintergrund liegt**: Die Karte zeichnet nichts. Bei der Rückkehr kommt das Bild aus dem aktuellen Snapshot ohne Übergang; ob ein Lauf startet, entscheidet System 16.
- **If reduzierte Bewegung während eines Besuchs umgeschaltet wird**: Heckwelle, Kielwasser und Belebung hören sofort auf (Regel 17); Übergänge gelten ab dem nächsten.
- **If die Lesesicht der Fracht fehlt**: An diesem Hafen stehen keine Container; der Kran steht still. Die freie Zier läuft weiter.
- **If ein Schiff mit leerem Umschlag am Kai liegt**: Der Kran bewegt sich trotzdem, denn das Schiff belegt den Kai; er trägt nie eine Kiste (Regel 19).
- **If die Platzwahl neu läuft, während sich Belebung bewegt**: Elemente ohne freie Bahn entfallen, neue erscheinen, beides zusammen mit der neuen Platzwahl und ohne Sprung der übrigen.
- **If `teu_je_kiste` und `teu_je_punkt` verschieden grob zählen**: Es können Kisten stehen, bevor der erste Frachtpunkt erscheint (30 bis 119 TEU). Das ist gewollt; beide steigen und fallen mit derselben Menge.
- **If eine Nachweis-Bahn außerhalb des Ausschnitts liegt**: Schlussbild ohne Animation, kein Nachholen (Nachweis, Schließen der Striche).

## Dependencies

Mockup: `.playwright-mcp/kn-deps.png`.

**Vorgelagert** (die Karte liest nur; Begriffe der Schnittstellen siehe Detailed Design, Interactions)

| System | Art | Schnittstelle | Status und Gegenrichtung |
| ---- | ---- | ---- | ---- |
| Weltdaten | hart | Darstellungsdaten (Hafenlage, `namen_seite`, Bögen, Küsten), Namen | Approved; nennt dieses System |
| Liniennetz und Takt | hart | Lesesicht (AC-64), Übergänge nach Annahme | Approved; nennt dieses System |
| Schiffe und Reisen | hart | Lesesicht je Schiff | Approved; nennt dieses System; Open Question „Zoom, Kartenmaßstab, Kollisionskriterium und Hysterese der Dichte-Stufen“ hier beantwortet (Regeln 4, 5, 11; `dichte_stufe`) |
| Engpass und Grundsätze | hart | Engpassliste des Spielers, Grund, Marke | Approved; nennt dieses System |
| Brennpunkte und Maßnahmen | hart | Brennpunktliste, Art, Ort, Fokus-Freistellung, gewählte Maßnahme | Approved; nennt dieses System; Abweichung bei `grundsatz_setzen` (Nachzug 1) |
| Prognose | hart | Stufe, Muster, Bahnen, Grundsatz-Bogen (Regel 14) | Approved; nennt dieses System |
| Nachweis | hart | Bahnen, Zustand Bereit oder Gesehen, Folge des Schließens | Approved; nennt dieses System |
| Fracht und Nachfrage | weich | Wartende TEU je Hafen mit und ohne Weg, je Linie und Richtung; `teu_je_punkt` | Approved; nennt dieses System |
| Ereignisse (klein) | weich | Ereignis je Hafen (Lesesicht Regel 13) | Approved; nennt dieses System |
| KI-Reederei | weich, indirekt | über Liniennetz und Schiffe; Linie 2 dp in Fremd 1 (beantwortet deren Open Question 6) | Approved; nennt dieses System |
| Reederei-Identität (18) | weich | Hausfarbe (`hausfarbe_hex`); ohne sie Minze `#40D0B0` | Approved (Nachzug 2026-11-21); weicher Kreis 15 ↔ 18: die Karte liest nur Farbwert und Heimathafen (Leuchtfeuer, Regel 18; ohne ihn entfällt es), 18 zeichnet über die Karte |

Ohne ein hartes System fehlt eine Ebene der Karte, die Karte selbst läuft weiter (Edge Cases, Daten).

**Nachgelagert** (die Verträge in Detailed Design, Interactions; von 16, 17 und 19 bestätigt)

| System | Art | Was es von der Karte braucht |
| ---- | ---- | ---- |
| Zeitraffer, Rückkehr, Logbuch (16) | hart | Darstellung Lauf (Stauchung, ohne Namen, Marken, Prognose), Ende des Laufs, Rückkehr-Einsetzen mit Meldung „Ende der Einsetz-Folge“, Auto-Versatz bei Halbblatt-Oberkante |
| Entscheidungs-Oberfläche (17) | hart | Treffer, Ruf Nah oder Welt, Fokus, Linienfilter, Hafenauswahl, Hafenwahl, Auto-Versatz bei Sheet-Oberkante, Element-Rechtecke, Freihaltezone |
| Reederei-Identität (18) | hart | Karte als Fläche, auf der die Hausfarbe sichtbar wird |
| Einstieg (19) | hart | Abdeckung Einstieg, Führungsring, Element-Rechtecke, Eröffnungsfahrt samt Betrag (Regel 21), Vorschau (Regel 22) |
| Audio (26, Alpha) | weich | Nichts; die Karte spielt keine Töne |

**Nachzüge in anderen GDDs** (je eigene Freigabe des Nutzers; alle fünf am 2026-11-16 freigegeben und eingetragen)

1. Brennpunkte und Maßnahmen, Visual/Audio, Zeile „Karte, `grundsatz_setzen`“: Strichelung auf den Katalog-Linien durch den offenen Messing-Bogen nach Prognose ersetzen.
2. Engpass und Grundsätze, Platzwahl: „Die Prognose-Bahn gilt immer als reserviert“ durch „Das Bahnenband (14 dp, Karte und Netzdarstellung) gilt immer als reserviert“ ersetzen.
3. Schiffe und Reisen, Open Question „Zoom, Kartenmaßstab …“, und KI-Reederei, Open Question 6: als beantwortet markieren.
4. Status-Spalten „nicht entworfen“ auf „Designed“ bei Engpass und Grundsätze, Brennpunkte und Maßnahmen, Prognose, Nachweis, Fracht und Nachfrage, Ereignisse und KI-Reederei.
5. Systemindex Zeile 15: „weich: Fracht und Nachfrage, Ereignisse (klein), Reederei-Identität“ ergänzen.

## Tuning Knobs

Auf Wunsch des Nutzers aufgenommen (bei `standard` sonst entfallen). Abgeleitet aus den Variablen mit Quelle `data file` in Formulas. Mockup: `.playwright-mcp/kn-knobs.png`. Alle Knöpfe sind reine Darstellung: Sie gehören nicht zu den Regeldaten der Klasse A und zählen weder zur Prüfsumme noch zur Regeldaten-Version. Ausnahme ist `platzwahl_bild_us`: Er plant Rechenzeit, ist Klasse B und steht in der Klasse-B-Datei (ADR-0004, Abschnitt 6; ADR-0007).

| Knopf | Start | Sichere Spanne | Zu hoch | Zu niedrig | Hängt zusammen mit |
| ---- | ---- | ---- | ---- | ---- | ---- |
| `nah_faktor` | 2 | 1,5 bis 3 | Überblick geht beim Ziehen verloren | Nahsicht bringt kaum Platz | `ring_luft` (in der Nahsicht überlappen Stapel seltener) |
| `welle_fps` | 10/s | 4 bis 15 | Akkulast | Welle ruckelt (1,25 dp je Bild bei 4) | `rumpf_fps`; Gerätetest entscheidet (Entscheidung des Nutzers) |
| `zier_fps` | 10/s | 4 bis 15 | Akkulast; über `welle_fps` steigt die Bildrate der ganzen Karte | Wellen und Möwen ruckeln | `welle_fps` (es gilt der höhere Wert); OQ-11. Höher erst nach der Messung am iPhone |
| `wellen_zahl` | 380 | 0 bis 600 | Unruhe, Zeichenkosten | Meer wirkt leer | `zier_luft` |
| `wolken_zahl` / `moewen_zahl` / `boote_zahl` | 6 / 9 / 7 | 0 bis 12 je Art | Zier lenkt vom Netz ab | Karte wirkt leer | `zier_luft` |
| `wolken_hell` | 12 % | 0 bis 15 % | Routen fallen unter 3:1 | Wolken kaum zu sehen | `text_kontur` |
| `brandung_max` | 34 % | 10 bis 40 % | Küste lenkt vom Netz ab | Küste wirkt tot | `text_kontur`, `zier_luft` |
| `text_kontur` | 1,5 dp | 1 bis 2 | Namen wirken wie Schilder | Namen verlieren unter Wolken ihren Kontrast | `wolken_hell`, `brandung_max` |
| `schaukel_grad` / `schaukel_hub` | 3 Grad / 0,5 dp | 0 bis 5 / 0 bis 1 | Rümpfe wackeln, Fahrtrichtung unklar | Schaukeln nicht zu sehen | – |
| `laufstrich_abstand` / `laufstrich_weg` | 18 dp / 5 dp/s | 12 bis 30 / 2 bis 10 | Linie flimmert | Linie wirkt starr | Taktringe, Stundenmarken |
| `hafenring_ms` | 1 500 ms | 800 bis 2 500 | Ringe überlagern sich im dichten Netz | wirkt wie ein Blitz | – |
| `kisten_bord_max` | 4 / 10 | 2 bis 4 / 4 bis 12 | Kisten nicht zählbar | volle Schiffe wirken halb leer | `teu_je_kiste`, `kapazitaet` |
| `zier_luft` | 12 dp | 8 bis 24 | Kaum noch Zier an dichten Häfen | Zier rückt an Namen und Marken | Platzwahl |
| `zier_klein` | 0,5 | 0,3 bis 1 | Möwen und Boote konkurrieren in der Übersicht mit Rümpfen | nicht mehr erkennbar | `nah_faktor` |
| `leucht_ms` | 9 000 ms | 6 000 bis 20 000 | Kegel wirkt still | Kegel wirkt wie ein Signal | – |
| `teu_je_kiste` | 30 | 10 bis 60 | Stapel ändert sich selten | `kisten_max` früh erreicht | `teu_je_punkt`, `kisten_max` |
| `kisten_max` | 16 | 8 bis 24 | Stapel braucht mehr freien Platz am Hafen | Stapel wirkt immer voll | `teu_je_kiste` |
| `eroeffnung_faktor` | 3,5 | 2 bis 4 | Häfen rücken aus dem Bild | Umschlag nicht erkennbar | `nah_faktor` |
| `eroeffnung_ms` | 800 ms | 400 bis 1 500 | Einstieg zieht sich | Kamerafahrt wirkt wie ein Sprung | – |
| `rumpf_fps` | 1/s | 0,2 bis 2 | Akkulast ohne sichtbaren Gewinn | Rümpfe springen sichtbar | `welle_fps` (ist sie aktiv, gilt ihre Rate) |
| `r_hafen` | 22 dp | 18 bis 28 | Linien nahe Häfen nicht mehr tippbar | Ziel unter 44 dp (Säule 2) | `r_linie` |
| `r_linie` | 22 dp | 14 bis 28 | Falsche Linie an Knoten | Linie schwer zu treffen | `r_hafen` (ein großer Hafenradius überdeckt Linien in Hafennähe) |
| `rand_seite` | 20 dp | 12 bis 32 | Welt kleiner (`massstab_ue`) | Zurück-Wischen im Safari-Tab löst aus | `massstab_ue` |
| `rand_oben` | 24 dp | 16 bis 40 | Welt kleiner (`massstab_ue`) | Pull-to-Refresh löst aus | `massstab_ue` |
| `rand_oben_band` | 44 dp | 44 bis 60 | Welt bei stehendem Band kleiner (`massstab_ue`) | Trefferfläche des Hinweisbands ragt in die Kartenfläche | `rand_oben`, 17 Regel 21 (W3) |
| `tipp_weg` | 12 dp | 8 bis 20 | Kurzes Ziehen wird zum Tipp | Zittriger Tipp wird Ziehen | – |
| `tipp_dauer` | 500 ms | 300 bis 800 | Langdruck zählt als Tipp | Langsamer Tipp geht verloren | – |
| `doppeltipp_ms` | 300 ms | 200 bis 500 | Zwei gewollte schnelle Tipps auf denselben Hafen gelten als einer | Ein Doppeltipp öffnet und schließt das Sheet | `tipp_weg` (Entscheidung des Nutzers 2026-12-22) |
| `fokus_luft` | 16 dp | 8 bis 32 | Karte fährt weiter als nötig | Fokus klebt am Sheet | – |
| `dichte_puffer` | 6 dp | 2 bis 12 | Dichte-Stufe bleibt lange hoch | Stufe wechselt zwischen zwei Läufen hin und her | `bahnenband` (beide kosten Platz am Hafen) |
| `ring_luft` | 2 dp | 0 bis 6 | Früher ein Ring plus Ziffer | Stapel berühren sich | `nah_faktor` |
| `bahnenband` | 18 dp | 18 bis 24 | Platz an dichten Häfen | Unter 18 dp hat die vierte Bahn keinen Platz; nicht zulässig | `dichte_puffer`; Prognose (höchstens 3 bestätigte und 1 gewählte Bahn) |
| `vorzug_r` | 24 dp | 16 bis 40 | Ferne Landflächen zählen als Landseite | Nur der Hafenkern statt seiner Umgebung wird geprüft | – |
| `platzwahl_bild_us` | 8 000 µs (Entscheidung des Nutzers 2026-12-22, vorläufig bis zur Messung am Referenzgerät; ADR-0007 nennt 4 000 µs als Platzhalter) | offen bis zur Messung am Referenzgerät | Die Rechenscheibe des Kerns wird im Bild der Platzwahl kleiner; Nachholen und Live rechnen langsamer | Mehr Bilder je Lauf; die Karte zeigt länger den alten Stand, über 150 ms entscheidet der Nutzer über eine einfachere Platzwahl | Rechenscheibe und `budget_min_us` (ADR-0003); Platzwahl-Übergang 150 ms; Regel 11 |

**Verwiesen, nicht dupliziert:** `leiste_h` 72 dp (Entscheidungs-Oberfläche, Tuning Knobs; Registry), `teu_je_punkt` 120 (Fracht und Nachfrage, Registry), Abdeckung 70 % und weicher Rand 16 dp (Brennpunkte und Maßnahmen), Dauern der Übergänge der Fachsysteme (jeweiliges GDD).

## Visual/Audio Requirements

`art-director`-Linse angewendet (Lean-Modus, nicht eigens konsultiert). Mockup: `.playwright-mcp/kn-visual.png`. Gilt: Art Bible Abschnitte 1 bis 4, besonders „Ecke heißt Aussage“, „Ruhe ist Normalzustand“ sowie „Beschriftung und Freiraum“. Farben, Strichstärken und Formen der Zeichen legt das Fachsystem fest, dem das Zeichen gehört; die Karte übernimmt sie und fügt keine eigenen Zeichen hinzu. Eigene Formen der Karte sind nur die Belebung (Regeln 17 bis 20): Sie ist Zier und kein Zeichen (Entscheidung des Nutzers 2026-12-24, neuer Einstieg).

**Eigene Ereignisse der Karte**

| Ereignis | Bild | Dauer und Kurve | Reduzierte Bewegung |
| ---- | ---- | ---- | ---- |
| Wechsel Übersicht ↔ Nahsicht | Nur die Positionen wandern; Strichstärken, Zeichen und Schrift bleiben gleich groß. Die Platzwahl läuft am Ende einmal, Namen blenden danach in 100 ms ein | 250 ms, ease-in-out | Schlussbild sofort |
| Auto-Versatz beim Sheet | Karte verschiebt sich senkrecht | 200 ms, ease-out | Schlussbild sofort |
| Abdeckung ein oder aus (Fokus, Linienfilter, Hafenauswahl) | 70 % Petrol-Grund mit weichem Rand 16 dp | 200 ms, linear in der Deckkraft | Schlussbild sofort |
| Platzwahl-Wechsel im Besuch | Name, Frachtpunkte oder Reede gleiten in den neuen Sektor (Entscheidung des Nutzers) | 150 ms, ease-out | Springen ohne Übergang |
| Ende des Laufs | Karte auf volle Breite, Grund von Petrol-Tief zu Petrol-Grund | 150 ms, ease-out | Schlussbild sofort |
| Heckwelle eigener Rümpfe | Gestalt nach Schiffe und Reisen, am Starthafen nach Regel 9, gezeichnet mit `welle_fps` | dauerhaft, solange gefahren wird | aus |
| Kielwasser eigener Rümpfe | Regel 20, gezeichnet mit `welle_fps` | dauerhaft, solange gefahren wird | aus |
| Belebung (Wellen, Brandung, Wolken, Möwen, Fischerboote, Leuchtfeuer) | Regeln 17 und 18, gezeichnet mit `zier_fps` | dauerhaft in Ruhe, langsam und weich | steht still; Möwen und Lichtkegel entfallen |
| Kran | Haken bewegt sich, solange ein eigenes Schiff am Kai liegt (Regel 19) | dauerhaft während der Liegezeit | steht still |
| Schaukeln eigener Rümpfe | Regel 23 | dauerhaft in Ruhe, 4 bis 6 s je Schwingung | steht gerade |
| Laufstriche auf eigenen Linien | Regel 23, gezeichnet mit `zier_fps` | dauerhaft in Ruhe | entfallen |
| Hafenring bei Ankunft und Ablegen | Regel 23, gezeichnet mit `zier_fps` | einmal 1 500 ms, ease-out | entfällt |
| Kamerafahrt der Eröffnungsfahrt | Regel 21 | 800 ms, ease-in-out | entfällt |

**Grenzen des Stils**

- **Zeichen** pulsieren, glühen und wackeln nie und werfen keinen Schatten; kein Ereignis löst Partikel aus. Das gilt ausdrücklich auch für Engpass-Marke und Taktringe. Bewegen darf sich daneben nur die Belebung in den Grenzen der Regeln 17 bis 20 und 23, dort auch das sanfte Schaukeln eigener Rümpfe und die Laufstriche auf eigenen Linien; Wolkenschatten und Lichtkegel sind die einzigen Ausnahmen für Schatten und Licht (Entscheidung des Nutzers 2026-12-24, neuer Einstieg). Kein Ereignis der Karte nutzt Messing, Zinnober oder Hausfarbe als Signal; diese Farben tragen nur die Zeichen ihrer Fachsysteme.
- Die Nahsicht hat kein eigenes Kennzeichen auf der Karte. Der Knopf in der Leiste von System 17 zeigt dann „Welt“ statt „Nah“ (Entscheidung des Nutzers). Eine Mini-Übersicht gibt es nicht.
- Auswahl zeigt sich nur über die Abdeckung (Fokus, Linienfilter, Hafenauswahl). Die Karte zeichnet keinen eigenen Auswahlring; den Führungsring des Einstiegs legt System 19 fest.
- Fremde Linien stehen 2 dp in Fremd 1 unter allen eigenen Zeichen (Ebenenfolge, Regel 3).

**Zugänglichkeit**

- Graustufentest: Route, fremde Linie, Prognose (gestrichelt), Nachweis und Engpass-Marke müssen ohne Farbe unterscheidbar bleiben (AC-28). Unterscheidung tragen Strichart und Form, nicht der Farbton.
- Farbfehlsicht: Die Engpass-Marke trägt ihre Form (Raute mit Kante in Knochenweiß) in mindestens 16 dp; am Referenzgerät prüfen. Godot 4.7 zeichnet CanvasItem-Linien ohne Antialiasing-Saum, daher wirken 1,5-dp-Ringe dünner als im Mockup (Open Question).
- Reduzierte Bewegung: siehe Tabelle; nur Schlussbilder, Heckwelle und Kielwasser aus, Belebung steht oder entfällt (Regeln 17 und 23).

**Audio**

Die Karte spielt keine eigenen Töne. Töne zu Ereignissen gehören den Fachsystemen und Audio (26, Alpha). Die Karte meldet Tipps an System 17; ob ein Tipp klingt, entscheidet 17.

> **Asset-Spec-Hinweis:** Die Karte braucht keine eigenen Bild- oder Ton-Assets; Küstenlinien kommen aus Weltdaten, Zeichen aus den Fachsystemen. Nach Freigabe der Art Bible kann `/asset-spec system:karte-und-netzdarstellung` die Zeichen-Zuordnung als Liste ausgeben.

## Game Feel

Mockup: `.playwright-mcp/kn-feel.png`. Gefühl: eine gedruckte Seekarte, die ruhig unter dem Finger liegt und sofort antwortet, auf der leise das Meer lebt, aber nie etwas zappelt.

| Ziel | Wert | Messung |
| ---- | ---- | ---- |
| Treffer an System 17 | im selben Bild, in dem der Finger losgelassen wird (höchstens 16 ms bei 60 Bildern/s) | Zeitstempel Finger hoch gegen Zeitstempel Meldung |
| Erste sichtbare Antwort auf einen Tipp | höchstens 100 ms nach Finger hoch; der Übergang (Abdeckung, Auto-Versatz) beginnt im nächsten Bild | Bildaufnahme am Referenzgerät |
| Ziehen in der Nahsicht | Karte folgt dem Finger 1:1, höchstens ein Bild Versatz, mit der Bildrate des Geräts | Bildaufnahme am Referenzgerät |
| Loslassen nach dem Ziehen | kein Schwung: die Karte steht sofort (Entscheidung des Nutzers); Weltrand bremst hart, kein Gummiband (F2) | Sichtprüfung |
| Bewegungsübergänge | nur zwischen 150 und 250 ms (Tabelle in Visual/Audio), außer der Kamerafahrt der Eröffnungsfahrt (Regel 21); einzige kürzere Blende ist das Einblenden der Namen mit 100 ms nach dem Nahsicht-Wechsel | Sichtprüfung |

- **Kein eigenes Tipp-Echo.** Die Karte zeigt beim Tipp keinen Ring, Puls oder Farbblitz. Die Antwort ist die Abdeckung der Karte oder das Sheet von System 17. Ein Tipp auf „leer“ ohne offenes Panel zeigt nichts.
- **Gewicht.** Die Karte wirkt schwer und still: keine Feder, kein Nachschwingen, kein Überschießen. Alle Kurven sind ease-out oder ease-in-out, nie elastisch.
- **Unterbrechung durch einen Ruf.** Ruft ein anderes System während eines Übergangs (ohne Tipp, etwa ein neuer Snapshot von 17), startet der nächste Übergang vom aktuellen Zwischenbild aus; die Karte springt nicht erst zum alten Ziel.
- **Unterbrechung durch den Finger.** Tipp oder Ziehen während eines Übergangs setzt den Übergang ans Ende, dann gilt die Eingabe im Endzustand (Edge Cases). So bleibt das Ziel unter dem Finger eindeutig.

## UI Requirements

`ux-designer`-Linse angewendet (Lean-Modus, nicht eigens konsultiert). Mockup: `.playwright-mcp/kn-ui.png`.

**Was die Karte nicht hat.** Keine eigenen Knöpfe, Menüs, Panels oder Texteingaben. Den Knopf „Nah“ beziehungsweise „Welt“ stellt System 17 in seiner Leiste; Panels und Sheets gehören 17, der Streifen des Laufs gehört 16, Führungsringe gehören 19.

**Zonen auf dem Bildschirm (Hochformat, Referenz 390 × 844 dp)**

| Zone | Maß | Geste der Karte |
| ---- | ---- | ---- |
| Safe Area oben | vom Gerät | keine |
| Rand oben | `rand_oben` 24 dp unter der Safe Area; steht ein Hinweisband, `rand_oben_band` 44 dp (UX-Spec `hauptbildschirm.md`, W3, Entscheidung des Nutzers 2026-12-06). Ohne Band deckt die Zeitzeile von System 17 (dort Regel 26) Safe Area und Rand; `kf_oben` bleibt gleich, und die Karte zeichnet ihretwegen nicht neu (Entscheidung des Nutzers 2026-12-22) | keine |
| Ränder seitlich | je `rand_seite` 20 dp | keine |
| Kartenfläche | Rest | Tipp; Ziehen nur in der Nahsicht |
| Freihaltezone unten | `leiste_h` 72 dp plus Safe Area, gehört 17 | keine; die Karte zeichnet darunter weiter |

**Pflichten der Karte gegenüber anderen Oberflächen**

- **Element-Rechtecke.** Für jedes tippbare Ziel (Hafen, Linie, Brennpunkt) liefert die Karte auf Anfrage ein Rechteck in Bildschirm-dp, damit 17 Sheets und 19 Führungsringe anlegen können. Für System 19 liefert sie zusätzlich Rechtecke für einen eigenen Rumpf (fahrend oder stehend) und für die Frachtpunkte eines Hafens; das ist immer der Platz, den die Platzwahl (Regel 10) den Frachtpunkten gibt, auch bei `punkte` = 0 (unter `teu_je_punkt`). Diese beiden sind keine Tipp-Ziele (Nachzug Einstieg N9, Freigabe des Nutzers 2026-11-20).
- **Treffer-Meldung.** Je Tipp genau eine Meldung mit Ziel-Art und Kennung (Regel 15).
- **Ruf-Eingänge.** Nah, Welt, Fokus, Linienfilter, Hafenauswahl, Hafenwahl und Sheet-Oberkante für den Auto-Versatz (17); Lauf, Lauf-Ende und Halbblatt-Oberkante (16); Einstieg und Welt (19). Ausgehend: Treffer und Ausschnitt-Zustand (17), Element-Rechtecke (17 und 19), „Tipp im Lauf“ und „Ende der Einsetz-Folge“ (16). Die Ruf-Formate stehen in Detailed Design (Interactions).
- **Tippziele.** Jedes Ziel hat mindestens 44 dp Trefferfläche (`r_hafen` und `r_linie` je 22 dp, Formel `treffer`), auch die Kerbe des Nachweises.

**Text.** Auf der Karte stehen nur Hafennamen und die Ziffern der Ringstapel, in Knochen-Zwei nach der Art Bible. Hafennamen haben im MVP die feste Größe 12 dp (Schriftrolle Hafenname, UX-Spec `hauptbildschirm.md`, D2, Entscheidung des Nutzers 2026-12-06); sie schrumpft nie, auch nicht in der Übersicht (Regel 6).

**Ausrichtung und Zoom.** Nur Hochformat. Einen Hinweis bei Querformat zeigt System 17. Browser-Zoom und Doppeltipp-Zoom müssen im Web-Export gesperrt sein; wie, entscheidet ein ADR (Open Question).

**Zugänglichkeit.** Keine Textalternative im MVP (Entscheidung des Nutzers); eine Liste der Häfen, Linien und Brennpunkte als Lesesicht für Screenreader ist eine Open Question bis Alpha. Farbunabhängigkeit und reduzierte Bewegung stehen in Visual/Audio.

> **📌 UX Flag — Karte und Netzdarstellung**: Dieses System hat UI-Anforderungen. In Phase 4 (Pre-Production) mit `/ux-design` eine UX-Spec für den Hauptbildschirm anlegen (Leiste, Nah-Knopf, Zonen, Schriftgröße der Hafennamen), **bevor** Epics geschrieben werden. Stories mit UI zitieren `design/ux/[screen].md`, nicht dieses GDD.

## Cross-References

Mockup: `.playwright-mcp/kn-xr.png`. Abgleich mit Dependencies: alle zehn GDDs dort stehen hier; Reederei-Identität (18) und die nachgelagerten Systeme 16, 17 und 19 haben inzwischen eine Zeile (Nachzug 2026-11-21); 26 hat noch kein GDD und daher keine Zeile.

| Dieses Dokument nutzt | Quelle | Art | Stelle hier |
| ---- | ---- | ---- | ---- |
| Farben, Strichstärken, „Ecke heißt Aussage“, „Ruhe ist Normalzustand“, Beschriftung und Freiraum, Kontraste | `design/art/art-bible.md` Abschnitte 1–4 | Regel | Core Rules 3, 6, 10; Visual/Audio |
| Referenzraum 390 × 844 dp, Hafenlage, `namen_seite`, Bögen, Küsten | `design/gdd/weltdaten.md` | Daten | Regel 3; `massstab_ue`, `platz_kosten` |
| Lesesicht Linien, Taktringe, Stundenmarken (AC-64) | `design/gdd/liniennetz-und-takt.md` | Schnittstelle | Ebenen 5–8; `ringe_ueberlappen` |
| Lesesicht je Schiff, Rumpflängen 14/22 dp, Heckwelle, Reede | `design/gdd/schiffe-und-reisen.md` | Schnittstelle, Zeichen | `rumpf_ort`, `bildrate`, `dichte_stufe` |
| Engpass-Marke, Platzwahl-Folge, `engpass_max` 3 | `design/gdd/engpass-und-grundsaetze.md` | Zeichen, Regel | Regel 10; `platz_kosten` |
| Brennpunktliste, Fokus-Freistellung, Abdeckung 70 %, weicher Rand 16 dp, `brennpunkt_max` 3 | `design/gdd/brennpunkte-und-massnahmen.md` | Regel, Wert | Regel 12; `auto_versatz`; Tuning Knobs (verwiesen) |
| Stufe, Muster, Bahnen, offener Messing-Bogen | `design/gdd/prognose.md` | Zeichen | Regel 14; Bahnenband 18 dp |
| Nachweis-Bahnen, Bereit/Gesehen, Folge des Schließens | `design/gdd/nachweis.md` | Zeichen, Ablauf | Rückkehr-Einsetzen; AC-25 |
| Wartende TEU, `teu_je_punkt` 120, Linienfilter | `design/gdd/fracht-und-nachfrage.md` | Wert, Regel | Frachtpunkte; Linienfilter |
| Ereignis je Hafen, Ereignis-Winkel | `design/gdd/ereignisse.md` | Zeichen | Platzwahl; Edge Cases (Name gekürzt) |
| Fremde Linien in Fremd 1, 2 dp | `design/gdd/ki-reederei.md` | Zeichen | Regel 3; Open Question 6 dort beantwortet |
| Snapshot mit Kennung, Lesesichten statt Kern | `design/gdd/simulationskern.md` | Schnittstelle | Regeln 1–2; AC-13 |
| Hochformat, Einhandbedienung, Säule 2 (44 dp) | `design/gdd/game-concept.md` | Vorgabe | Overview; `treffer` |
| Godot 4.7: Linien ohne AA-Saum, iOS-Touch-IDs | `docs/engine-reference/godot/` und `prototypes/netz-web-spike-2026-11-08/SPIKE-NOTE.md` | Technik | Visual/Audio; Open Questions |

## Acceptance Criteria

`qa-lead`-Linse angewendet (Lean-Modus, Abschnitt mit hohem Risiko). Mockup der Abdeckung: `.playwright-mcp/kn-ac.png`.

**Fixtures.** `KN_REF`: Bild 390 × 844 dp, Safe Area 47 oben und 34 unten, `leiste_h` 72, alle Knöpfe auf Startwert. `KN_M`: Beispielkarte der Weltdaten (12 Häfen, Hamburg (192, 102), Rotterdam (175, 160)) mit Fake-Lesesichten je Fachsystem, die Tests direkt setzen (Dependency Injection, kein Simulationskern). `KN_S1`: wie `KN_M` mit 25 Häfen und 12 eigenen Linien (Stufe-1-Dichte, Spike `netz-web-spike-2026-11-08`). `FAKE_17`, `FAKE_16`, `FAKE_19`: Test-Doubles der nachgelagerten Systeme, die Rufe senden und Meldungen protokollieren. Logic-Tests liegen unter `tests/unit/karte/`, Integration unter `tests/integration/karte/`, Belege unter `production/qa/evidence/`. Toleranz für dp-Werte ±0,5 dp, für Maßstäbe ±0,001.

**Logic (automatisiert)**

- **AC-1** (`massstab_ue`) **GIVEN** `KN_REF`, **WHEN** der Maßstab gerechnet wird, **THEN** ist er 0,790, und die Welt steht mit 40,9 dp Rand links und rechts; ihr oberer Rand liegt bei 71 dp (Safe Area 47 plus `rand_oben` 24). Mit stehendem Hinweisband ist er 0,767, und der obere Rand liegt bei 91 dp (`rand_oben_band` 44; W3). Mit 375 × 667 und Safe Area 20 und 0 ist er 0,653, mit 320 × 568 (Safe Area 20 und 0) 0,536; es gibt keine Untergrenze.
- **AC-2** (`nah_versatz`) **GIVEN** `KN_REF` in der Nahsicht (`s_n` 1,581), **WHEN** `vx` auf −300, auf 50 und auf die Mitte Hamburg gesetzt wird, **THEN** ergibt sich −246,4, 20 und −108,5. Mit einer Fake-Kartenfläche von 700 dp Breite steht die Welt waagrecht mittig.
- **AC-3** (`auto_versatz`) **GIVEN** `KN_REF` und ein Fokus-Rechteck 160 bis 520, **WHEN** `FAKE_17` die Sheet-Oberkante 470 meldet, **THEN** ist `dy` −66. Liegt das Rechteck schon frei (100 bis 300), ist `dy` 0. Ist es höher als der freie Teil (100 bis 700), ist `dy` −29 (Oberkante an `kf_oben` 71).
- **AC-4** (`platz_kosten`) **GIVEN** Rotterdam mit einer eigenen Route in Sektor 0 (Korridor zur Route in Sektor 1) und vier fremden Routen in den Sektoren 1, 3, 4, 10, Landsektoren 2, 5, 6, Name `land` und einem Engpass, **WHEN** die Platzwahl läuft, **THEN** steht die Marke in Sektor 7 und der Name in Sektor 2. Kollidiert die Marke in allen Sektoren, rückt sie zuerst auf der Winkelhalbierenden von Sektor 7 nach außen, dann in den nächstgrößeren routenfreien Sektor; erst wenn beides scheitert, steht sie im Sektor mit den wenigsten Kollisionen. Ohne Engpass bleibt dem Reede-Feld auch neben dem näheren Platz ein Sektor; der Name steht dann in Sektor 6. Sind alle 12 Sektoren für den Namen kollidierend, wird er umgebrochen und erst dann gekürzt. Bei jedem Hafen der Weltkarte liegen die Mitte der Namensfläche und ihre nächste Kante näher am eigenen Hafenkern als an jedem anderen (Regel 10).
- **AC-5** (`dichte_stufe`) **GIVEN** einen Hafen, dessen Korridor eine fremde Route berührt, **WHEN** die Platzwahl läuft, **THEN** ist die Stufe 2. Wird die Route entfernt und ist der Korridor nur ohne `dichte_puffer` frei, bleibt Stufe 2; ist er mit Puffer frei, ist die Stufe beim nächsten Lauf 1. Ankünfte und Abfahrten ohne Platzwahl ändern die Stufe nie. Ohne Platz für Reihe und Reede ist die Stufe 3.
- **AC-6** (`ringe_ueberlappen`) **GIVEN** Hamburg und Rotterdam mit eigenen wendenden Linien, **WHEN** bei den Maßstäben 0,790, 0,653 und 0,536 gerechnet wird, **THEN** ist das Ergebnis falsch, wahr und wahr. Bei genau 40 dp Abstand ist es falsch.
- **AC-7** (`treffer`) **GIVEN** `KN_M` in der Übersicht, **WHEN** getippt wird, **THEN** gilt: 10 dp neben Rotterdam und 6 dp neben der Route Rotterdam–Dakar → Hafen Rotterdam; dasselbe mit Engpass in Rotterdam → Brennpunkt; auf einen fahrenden Rumpf → seine Linie; auf einen Rumpf im Reede-Feld → nächster Hafen; 23 dp neben allem → leer; gleicher Abstand zu zwei Häfen → kleinere Kennung; ist die Linie Rotterdam–Dakar aus dem Takt, meldet ein Tipp 10 dp neben Rotterdam den Hafen und ein Tipp auf den Bogen außerhalb beider Hafenkreise den Brennpunkt der Linie; bei x = 20 oder in der Freihaltezone → keine Meldung.
- **AC-8** (`bildrate`) **GIVEN** Fake-Lesesichten, **WHEN** die Bildrate im Leerlauf bestimmt wird, **THEN** ist sie 10 mit einem fahrenden eigenen Rumpf im Bild, 1 mit nur fremden fahrenden, 0 ohne fahrende und 1 bei reduzierter Bewegung mit eigenem fahrenden Rumpf. Diese Werte gelten bei stehender Belebung. Bewegt sich Belebung im Bild und ist `zier_fps` 10, ist die Bildrate in den ersten drei Fällen 10, nie 11 oder 20; bei reduzierter Bewegung bleibt sie 1 beziehungsweise 0.
- **AC-9** (`rumpf_ort`) **GIVEN** einen Abschnitt von 10 000 s auf einem Bogen von 120 dp, **WHEN** `t − t_start` 3600 ist, **THEN** steht der Rumpf 43,2 dp hinter dem Start. Bei `t_ankunft = t_start` steht er am Ziel, bei `t < t_start` am Start, bei `t > t_ankunft` am Ziel.
- **AC-10** (`stauchung_x`) **GIVEN** 390 dp Breite im Lauf, **WHEN** gestaucht wird, **THEN** ist der Faktor 0,856, Bild-x 0 der Übersicht liegt bei 56 dp, Referenz-x 0 bei 91,0 dp, und Strichstärken und Zeichengrößen der Zeichenliste sind unverändert.
- **AC-11** (Regel 14, Gesten) **GIVEN** eine Fake-Eingabe mit Touch-ID −160538692, **WHEN** Bewegungen von 11 und 12 dp sowie Dauern von 499 und 500 ms gesendet werden, **THEN** ist nur 11 dp bei 499 ms ein Tipp. In der Übersicht ändert Ziehen den Ausschnitt nicht, in der Nahsicht folgt er 1:1 ohne Nachlauf. Ein zweiter Finger ändert nichts.
- **AC-12** (Regel 1) **GIVEN** `KN_M` mit Prüfsumme P des Simulationszustands, **WHEN** die Karte 1000 Bilder zeichnet und 50 Tipps, 10 Wechsel Nah und Welt und 10 Fokus-Rufe erhält, **THEN** ist das Kommando-Log leer und P unverändert.
- **AC-13** (Regel 2) **GIVEN** zwei Fake-Snapshots mit den Kennungen 7 und 8, **WHEN** ein Bild gezeichnet wird, während Snapshot 8 eintrifft, **THEN** tragen alle Ebenen des Bildes dieselbe Kennung.
- **AC-14** (Regel 11) **GIVEN** `KN_M` in der Nahsicht mit Zähler der Platzwahl-Läufe, **WHEN** 60 s gezogen wird und 100 Snapshots ohne geänderte Geometrie eintreffen, **THEN** zählt er 0; eine angelegte Linie ergibt 1, ein Wechsel auf Welt 1.
- **AC-15** (Regel 8) **GIVEN** `KN_M` mit allen Zeichenarten, **WHEN** die Zeichenliste eines Bildes gelesen wird, **THEN** folgen die Ebenen der Ordnung 1 bis 14, und innerhalb einer Ebene steigt `quelle`.
- **AC-16** (Regel 10, Bahnenband) **GIVEN** Rotterdam mit Engpass, **WHEN** die Platzwahl ohne Prognose und mit 3 bestätigten und 1 gewählten Bahn läuft, **THEN** stehen Marke, Frachtpunkte und Name beide Male im selben Sektor.
- **AC-17** (Regel 5) **GIVEN** `KN_REF`, **WHEN** Hamburg angetippt und dann „Nah“ gerufen wird, **THEN** liegt Hamburg nach der Klemmung in der Mitte der Kartenfläche. Ohne Tipp in diesem Besuch liegt die Mitte der Welt dort. Jeder neue Besuch beginnt in der Übersicht.
- **AC-18** (Regel 6) **GIVEN** `KN_M`, **WHEN** von der Übersicht in die Nahsicht gewechselt wird, **THEN** sind Rumpflängen (14 und 22 dp), Ringstärke 1,5 dp, Routenstärke und Schriftgröße in der Zeichenliste gleich, nur die Positionen sind mit `nah_faktor` skaliert.

**Edge Cases (automatisiert)**

- **AC-19** **GIVEN** `KN_M` ohne Bögen für Rotterdam–Dakar und ohne Lage für Perth, **WHEN** gezeichnet und auf Perths Referenzlage getippt wird, **THEN** ist Rotterdam–Dakar eine gerade Linie, ein Rumpf darauf liegt auf ihr, Perth fehlt in der Zeichenliste, und der Tipp meldet nicht Perth.
- **AC-20** **GIVEN** keine Hausfarbe in der Lesesicht, **WHEN** gezeichnet wird, **THEN** stehen eigene Routen, Ringe und Marken in `#40D0B0`.
- **AC-21** **GIVEN** die Nahsicht mit Mitte Hamburg, **WHEN** sich die Bildhöhe von 844 auf 700 dp ändert, **THEN** ist `massstab_ue` neu gerechnet, die Platzwahl ist einmal gelaufen, Hamburg bleibt in der Mitte (nach Klemmung), und es gibt keinen Übergang.
- **AC-22** **GIVEN** einen laufenden Wechsel auf Nahsicht (nach 100 von 250 ms), **WHEN** getippt wird, **THEN** steht sofort das Endbild der Nahsicht, und der Tipp wird darin bewertet.
- **AC-23** **GIVEN** den Lauf von `FAKE_16`, **WHEN** „Nah“ gerufen wird, **THEN** bleibt die Übersicht; ein Tipp meldet nur „Lauf beenden“.

**Integration**

- **AC-24** (Regel 7, 17) **GIVEN** `KN_REF`, `FAKE_17` und den Brennpunkt Rotterdam (Fokus-Rechteck 160 bis 520), **WHEN** `FAKE_17` Fokus ruft und die Sheet-Oberkante 470 meldet, **THEN** verschiebt sich die Karte in 200 ms um −66 dp, die Abdeckung liegt mit 70 % auf den Ebenen 3 bis 12; beim Schließen fährt sie in 200 ms zurück. Bei reduzierter Bewegung beides ohne Übergang.
- **AC-25** (Lauf, 16) **GIVEN** `FAKE_16` ruft Lauf auf `KN_M` mit Engpass, Prognose, Nachweis und fahrenden Rümpfen, **WHEN** gezeichnet wird, **THEN** enthält die Zeichenliste keine Namen, Marken, Frachtpunkte, Bahnen und keine Heckwelle, beide Zierebenen sind unsichtbar, der Grund ist `#082C38`, und ein Tipp sendet „Lauf beenden“. Meldet `FAKE_16` das Ende, ist die Karte nach 150 ms auf voller Breite, und die Marken setzen nach Engpass und Grundsätze ein.
- **AC-26** (KI-Reederei, Engpass) **GIVEN** eine KI-Linie mit Stau und eine eigene Linie, **WHEN** gezeichnet wird, **THEN** ist die KI-Linie 2 dp in `#9C9888` ohne Ringe, Stundenmarken, Messing, Nachweis und Engpass-Marke.
- **AC-27** (Einstieg, 19) **GIVEN** `FAKE_19` ruft den Führungsring für Hafen Hamburg, **WHEN** die Karte antwortet, **THEN** liefert sie das Element-Rechteck von Hamburg samt Ringen und Name, und Fokus oder Linienfilter enden (der letzte Ruf gilt).

**Visual und UI** (Screenshot je Fall, `production/qa/evidence/`, auf dem iPhone 18 Pro im Web-Build; Sign-off `art-director`)

- **AC-28** `kn-ruhe.png` und `kn-ruhe-grau.png` **GIVEN** `KN_M` in Ruhe, **WHEN** aufgenommen, **THEN** liegt in der Übersicht kein Kartenelement in der Freihaltezone und kein Hafen in den 20-dp-Rändern seitlich oder im 24-dp-Rand unter der Safe Area; in Graustufen sind Route, fremde Linie, Prognose, Nachweis und Engpass-Marke unterscheidbar.
- **AC-29** `kn-fokus.png` **GIVEN** Fokus auf Rotterdam, **WHEN** aufgenommen, **THEN** sind Land und Küste nicht abgedeckt, der Rand der Freistellung ist weich (16 dp), und es gibt keine Kreiskante in der Landfläche.
- **AC-30** `kn-nah.png` **GIVEN** Nahsicht Europa, **WHEN** aufgenommen, **THEN** sind Zeichen und Schrift gleich groß wie in `kn-ruhe.png`.
- **AC-31** `kn-klein.png` **GIVEN** `KN_M` auf 320 × 568, **WHEN** aufgenommen, **THEN** zeigen Hamburg und Rotterdam je einen Ring und die Ziffer.
- **AC-32** `kn-stufe1.png` **GIVEN** `KN_S1` mit 3 Engpässen, **WHEN** aufgenommen, **THEN** steht jede Marke, kein Name überdeckt eine Route, einen Ring oder eine Marke, und gekürzte Namen sind im Protokoll aufgelistet.

**Leistung und Gerät** (iPhone 18 Pro, Safari-Tab, Web-Build)

- **AC-33** **GIVEN** `KN_S1` mit fahrenden eigenen Rümpfen, **WHEN** 60 s Leerlauf gemessen werden, **THEN** liegt die Bildrate bei 10 ± 1, mit und ohne bewegte Belebung; ohne fahrende eigene Rümpfe und bei stehender Belebung bei höchstens 1; beim Ziehen in der Nahsicht bei mindestens 55 FPS.
- **AC-34** **GIVEN** `KN_S1`, **WHEN** 20 Mal getippt wird, **THEN** liegt die Treffer-Meldung an `FAKE_17` jedes Mal im selben Bild wie das Ende des Tipps; jeder Platzwahl-Schritt endet nach dem Hafen, mit dem `platzwahl_bild_us` erreicht ist, gemessen mit einem eingespeisten Messgerät statt der Wanduhr. Die Summe eines Laufs von höchstens 16 ms ist ein Messwert am Referenzgerät beim Bau der Karte (vorläufig, Open Questions OQ-1) und kein Teil dieses Tests.
- **AC-35** **GIVEN** den Safari-Tab, **WHEN** gepincht, doppelt getippt, oben nach unten gezogen und vom linken Rand gewischt wird, **THEN** ändert sich der Seitenzoom nicht, die Seite lädt nicht neu, und die Karte meldet nichts; beim Doppeltipp meldet sie höchstens einen Treffer, den des ersten Tipps, im selben Bild (Entscheidung des Nutzers 2026-12-22).
- **AC-36** (Advisory) **GIVEN** 30 min Leerlauf ohne Heckwelle und Belebung, nur mit Heckwelle und mit beiden, **WHEN** der Akkuverbrauch gemessen wird, **THEN** stehen alle drei Werte im Beleg `kn-akku.md`; über das 1,5-fache des ersten Werts entscheidet der Nutzer über `welle_fps` und `zier_fps`.
- **AC-37** (Hafenauswahl) **GIVEN** `KN_M` und `FAKE_17`, **WHEN** `FAKE_17` Hafenauswahl für Rotterdam ruft, **THEN** liegt in 200 ms die Abdeckung mit 70 % auf den Ebenen 3 bis 12, frei bleiben Rotterdam, seine Marke und die eigenen Routen, die Rotterdam anlaufen; ein folgender Ruf Fokus ersetzt die Hafenauswahl (der letzte Ruf gilt).
- **AC-38** (Platzwahl-Wechsel) **GIVEN** `KN_M` mit dem Namen Rotterdam in Sektor 2, **WHEN** ein neuer Snapshot eine Route durch Sektor 2 legt, **THEN** gleitet der Name in 150 ms in seinen neuen Sektor; bei reduzierter Bewegung steht er im nächsten Bild dort.
- **AC-39** (Game Feel) **GIVEN** Nahsicht und ein Ziehen von 100 dp, **WHEN** der Finger losgelassen wird, **THEN** ändert sich der Versatz im nächsten Bild nicht mehr (kein Schwung), und während des Ziehens weicht der Versatz höchstens ein Bild vom Finger ab.
- **AC-40** (Integration, Einstieg 19, Nachzug N9) **GIVEN** `KN_M` in der Nahsicht, `FAKE_19`, ein fahrender und ein stehender eigener Rumpf, Hamburg mit 360 TEU wartend, Rotterdam mit 0 TEU, **WHEN** `FAKE_19` „Welt“ ruft, **THEN** steht nach 250 ms die Übersicht. **WHEN** `FAKE_19` danach nacheinander „Einstieg“ mit dem fahrenden Rumpf, dem stehenden Rumpf, den Frachtpunkten von Hamburg, den Frachtpunkten von Rotterdam und ohne Element ruft, **THEN** liefert die Karte je ein Rechteck in Bildschirm-dp: um den Rumpf an seinem `rumpf_ort` zum Zeitpunkt des Rufs, um den Frachtpunkt-Platz von Hamburg und um den von Rotterdam. Die Abdeckung liegt jeweils auf den Ebenen 3 bis 12; frei bleibt nur das gerufene Element samt Führungsring, ohne Element ist nichts frei. Mit 100 TEU und mit 130 TEU in Rotterdam ist dessen Rechteck gleich, und der Zähler der Platzwahl-Läufe bleibt 0. Ein Tipp auf Rumpf oder Frachtpunkte meldet an `FAKE_17` nur Ziele nach Regel 15 (Linie, Hafen), nie Rumpf oder Frachtpunkte. Ob der Ring einem fahrenden Rumpf folgt, prüft dieses AC nicht.
- **AC-41** (Regel 7, Halbblatt, 16) **GIVEN** `KN_REF`, `FAKE_16` und ein bereiter Nachweis, dessen Bahn das Fokus-Rechteck 160 bis 520 bildet, **WHEN** `FAKE_16` die Halbblatt-Oberkante 470 meldet, **THEN** verschiebt sich die Karte in 200 ms um −66 dp. Zeigt der Block NACHWEIS keine Bahn, ist `dy` 0. Schließt das Halbblatt oder wird es zum Logbuch hochgezogen, fährt die Karte in 200 ms zurück. Bei reduzierter Bewegung beides ohne Übergang.
- **AC-42** (Rückkehr-Einsetzen, 16) **GIVEN** `KN_M` und `FAKE_16`, **WHEN** `FAKE_16` „Ende“ meldet, **THEN** meldet die Karte genau einmal „Ende der Einsetz-Folge“, und zwar: mit einem bereiten Nachweis im Bild, in dem das Schlussbild seiner letzten Bahn steht; nach einem Tipp während der Folge im Bild des Schlussbilds; ohne bereiten Nachweis im Bild, in dem die Marken stehen (nach 200 ms); bei reduzierter Bewegung im ersten Bild. Dasselbe gilt, wenn `FAKE_16` „Ende“ ohne vorherigen Lauf meldet.
- **AC-43** (Nachweis-Folge im Besuch) **GIVEN** `KN_M` in Ruhe, **WHEN** ein Nachweis der Fake-Lesesicht Bereit wird, **THEN** läuft seine Folge sofort, und weder `FAKE_16` noch `FAKE_17` erhalten eine Meldung. **GIVEN** ein offener Fokus, **WHEN** der Nachweis Bereit wird, **THEN** bleibt die Strichelung stehen, und die Folge läuft, sobald `FAKE_17` den Fokus beendet. **GIVEN** eine laufende Folge, **WHEN** `FAKE_17` Fokus ruft, **THEN** steht im selben Bild das Schlussbild, danach blendet der Fokus in 200 ms ein.
- **AC-44** (Regel 11, Platzwahl in Schritten) **GIVEN** `KN_M` und ein eingespeistes Messgerät, das je Hafen feste Kosten meldet, **WHEN** die Platzwahl einmal am Stück und einmal mit `platzwahl_bild_us` = 1 000 läuft, **THEN** ist das Ergebnis beider Läufe gleich (Sektor, Dichte-Stufe und Umbruch je Element). Während des Laufs in Schritten zeichnet jedes Bild alle Elemente aus dem alten Snapshot mit der alten Platzwahl, und vor jedem Schritt liegt genau eine Anmeldung beim Host-Double.
- **AC-45** (`treffer`, Kerbe; Nachzug aus Nachweis AC-72) **GIVEN** `KN_M` in der Übersicht mit einer Kerbe in der Mitte der Bahn Rotterdam–Dakar, ein fahrender Rumpf unter der Kerbe und die Linie mit Brennpunkt, **WHEN** 21 dp und 23 dp entlang der Bahn neben die Mitte der Kerbe getippt wird, **THEN** meldet der erste Tipp an `FAKE_17` das Ziel Kerbe mit der Log-Position ihres Eintrags, auch über dem Rumpf und trotz Brennpunkt, und der zweite den Brennpunkt der Linie. Mit zwei Kerben, deren Mitten 16 dp auseinanderliegen, meldet ein Tipp zwischen beiden genau einen Treffer mit beiden Einträgen. Liefert die Fake-Lesesicht eine Kerbe, deren Mitte 10 dp neben Rotterdam liegt, meldet ein Tipp auf sie den Hafen. Ohne Kerbe (Strichelung oder „nicht ermittelt“) meldet derselbe Tipp die Linie.
- **AC-46** (Regel 10, kurze Strecke; Entscheidung des Nutzers 2026-12-23) **GIVEN** zwei Häfen mit eigener Linie und Kernen 48 dp auseinander, **WHEN** ein Küstenfrachter auf Abfahrt wartet, **THEN** beginnt sein Rumpf 10 dp und endet 24 dp vom eigenen Kern, entlang der Route gemessen, ohne Zahl. **WHEN** drei Schiffe warten, **THEN** steht dort ein Rumpf und die Zahl 3 daneben, von der Route weg, auch in Stufe 1. Bei 32 dp beginnt der Rumpf 7 dp vom Kern. Bei 106 dp gilt die Reihe ab 31 dp mit bis zu drei Rümpfen. Bei 48 dp berühren weder Name, Marke noch Frachtpunkte den Korridor, solange ein freier Platz bleibt; der Korridor endet dort 29 dp vom Kern. **WHEN** statt auf Abfahrt ein Küstenfrachter auf einen Kai wartet, **THEN** steht sein Rumpf bei 48 und bei 32 dp an denselben Plätzen, Bug zum Hafen, ohne Zahl; bei zwei Schiffen steht dort ein Rumpf und die Zahl 2 daneben, in den Stufen 1 bis 3. **WHEN** bei 48 dp ein Schiff auf Abfahrt und zwei auf einen Kai warten, **THEN** steht in den Stufen 1 und 2 dort genau ein Rumpf und die Zahl 3 daneben. Bei 106 dp gilt die Kette auf der Route ab 31 dp mit bis zu drei Rümpfen.
- **AC-47** (Regel 9, Heckwelle am Starthafen; Entscheidung des Nutzers 2026-12-23) **GIVEN** ein fahrender eigener Küstenfrachter zur Phase 0, **WHEN** er 17, 19, 27 und 35 dp vom Kern des Starthafens entfernt ist, **THEN** zeigt er 0, 1, 2 und 3 Marken, und keine liegt auf oder hinter dem Hafenpunkt. Das gilt in jedem Maßstab der Karte, gemessen im Bild.

**Belebung und Eröffnungsfahrt** (Entscheidung des Nutzers 2026-12-24, neuer Einstieg)

- **AC-48** (Regel 17, leiser als jedes Zeichen) **GIVEN** `KN_M` mit allen Zeichenarten und feste Zier-Phasen, **WHEN** mit und ohne Belebung gezeichnet und an 50 Punkten getippt wird, **THEN** sind Zeichenliste, Platzwahl und Treffer gleich, Kommando-Log und Prüfsumme unverändert, und jedes Zierelement liegt auf Z1, Z2 oder Z3. Die Kisten auf Rümpfen zählen als Teil des Rumpfs und stehen in beiden Zeichenlisten.
- **AC-49** (Regel 17, Zustände) **GIVEN** laufende Belebung, **WHEN** nacheinander Ruhe, offenes Sheet, Fokus, Nachweis-Folge, Lauf und wieder Ruhe gelten, **THEN** bewegt sie sich, steht, steht mit 30 % Deckkraft, steht, fehlt und läuft von derselben Phase weiter. Nach 60 s im Hintergrund ist die Phase dieselbe wie davor.
- **AC-50** (Regel 17, reduzierte Bewegung) **GIVEN** laufende Belebung, **WHEN** reduzierte Bewegung eingeschaltet wird, **THEN** sind zwei Bilder im Abstand von 2 s ohne fahrende Rümpfe gleich; Möwen, Lichtkegel und Kielwasser fehlen, der Punkt des Leuchtfeuers steht.
- **AC-51** (Regel 17, Abstand und Kontrast) **GIVEN** `KN_M` und `KN_S1` in Übersicht und Nahsicht, **WHEN** 12 gleichmäßig verteilte Phasen geprüft werden, **THEN** hält jede Welle, jedes Fischerboot, jede Möwe und jeder Strich des Kielwassers 12 dp zu Namen, Zahlen, Frachtpunkten, Marken, Kerben und Bahnenband, kein Boot liegt näher als 12 dp an einer Route, jeder Name hat gegen seine Kontur über dem tatsächlichen Hintergrund mindestens 4,5:1 und jede Route gegen das Meer daneben mindestens 3:1.
- **AC-52** (Regel 19, Container) **GIVEN** ein Hafen einer eigenen Linie in der Nahsicht, **WHEN** 0, 29, 30, 120, 480 und 900 TEU mit Weg warten, **THEN** stehen dort 0, 0, 1, 4, 16 und 16 Kisten. 120 TEU ohne Weg ergeben 0. In der Übersicht und an einem Hafen ohne eigene Linie steht keine Kiste.
- **AC-53** (Regel 19, Kran) **GIVEN** ein Hafen einer eigenen Linie, **WHEN** kein eigenes Schiff, eines in „Wartet auf Kai“, eines „Am Kai“ und eines in „Wartet auf Abfahrt“ dort liegt, **THEN** bewegt sich der Haken nur im dritten Fall, und er trägt keine Kiste.
- **AC-54** (Regel 20, Kielwasser) **GIVEN** ein fahrender eigener Rumpf fern von Häfen, dazu ein stehender eigener und ein fahrender fremder, **WHEN** gezeichnet wird, **THEN** hat nur der erste ein Kielwasser, höchstens 6 dp neben der Rumpfkante und 8 dp hinter dem Heck; seine drei Marken der Heckwelle sind unverändert. Auf dem Hafenpunkt des Starthafens liegt kein Strich.
- **AC-55** (Regel 21, Eröffnungsfahrt) **GIVEN** `FAKE_19` ruft die Eröffnungsfahrt Hamburg–Rotterdam mit 120 TEU und einem Erlös von 6 300, **WHEN** er Laden, Fahrt, Löschen, Erlös und Ende ruft, **THEN** liegen beide Häfen im Bild, das Startschiff steht zur Mitte der Reisezeit auf der halben Bogenlänge, der Kran bewegt je Umschlag 4 Kisten, „+ 6 300“ steht einmal neben Rotterdam, kein Tipp meldet einen Treffer, und 800 ms nach dem Ende steht die Übersicht des aktuellen Snapshots. Ohne Betrag fehlt der Text. Bei reduzierter Bewegung steht je Szene ein Bild ohne Bewegung. Ein Ruf ohne Schiff und ohne Linie zeigt dieselbe Fahrt ohne Route.
- **AC-56** (Visual) `kn-belebt.png`, `kn-belebt-nah.png` und `kn-belebt-grau.png` **GIVEN** `KN_M` mit einem Engpass, einer Prognose und einem Nachweis, **WHEN** aufgenommen, **THEN** sind Route, Engpass-Marke, Prognose, Nachweis und Rümpfe auch in Graustufen von jeder Zier zu unterscheiden, und keine Zier hat einen spitzen Winkel. Ob der Blick zuerst auf die Marke fällt, beurteilt der Nutzer am Bild.

- **AC-57** (Regel 22, Vorschau) **GIVEN** `FAKE_19` ruft die Vorschau Hamburg–New York ohne eigene Linie dazwischen, **WHEN** gezeichnet, getippt und danach eine Linie zwischen beiden angelegt wird, **THEN** steht zuerst eine Messing-Strichelung auf Ebene 6, die sich zwischen zwei Bildern nicht bewegt, ein Tipp darauf meldet keine Vorschau, und mit der Linie ist sie weg.

- **AC-58** (Regel 23, Ladung) **GIVEN** eigene Küstenfrachter mit 0, 1, 30, 31 und 120 TEU und ein eigener Hochseefrachter mit 300 TEU, **WHEN** gezeichnet wird, **THEN** tragen sie 0, 1, 1, 2, 4 und 10 Kisten. Ein fremder Rumpf, ein Umriss-Rumpf und jeder Rumpf im Lauf tragen keine. Mit reduzierter Bewegung sind es dieselben Zahlen.
- **AC-59** (Regel 23, Schaukeln) **GIVEN** ein fahrender und ein stehender eigener Rumpf und ein fremder, **WHEN** 60 gleichmäßig verteilte Phasen gezeichnet werden, **THEN** weichen die eigenen höchstens 3 Grad und 0,5 dp von `rumpf_ort` und Bugrichtung ab, der fremde nie, und das Treffer-Rechteck bleibt gleich. Unter einem Sheet stehen sie still, bei reduzierter Bewegung gerade.
- **AC-60** (Regel 23, Laufstriche) **GIVEN** eine eigene Linie mit Schiff, eine ohne Schiff und eine fremde, **WHEN** zwei Bilder im Abstand von 1 s entstehen, **THEN** haben nur auf der ersten Striche ihren Ort um 5 dp in Richtung `hin` verschoben, die anderen haben keine, und kein Strich liegt über Hafen, Rumpf, Name oder Marke. Bei reduzierter Bewegung fehlen sie.
- **AC-61** (Regel 23, Hafenring) **GIVEN** zwei aufeinanderfolgende Snapshots, zwischen denen zwei eigene Schiffe an Hafen 1 ankommen, **WHEN** gezeichnet wird, **THEN** läuft dort genau ein Ring und ist nach 1 500 ms weg. Bei einem fremden Schiff, unter einem Sheet, nach dem Hintergrund, nach einem Zeitsprung und bei reduzierter Bewegung läuft keiner, auch nicht später.
- **AC-62** (Regel 24, Kontur) **GIVEN** jeder Text der Karte, **WHEN** er über Meer, Land, Brandung mit 34 % und Wolke mit 12 % liegt, **THEN** hat er gegen seine Kontur mindestens 4,5:1; Platzwahl und Zeichenliste-Rechtecke sind mit und ohne Kontur gleich.

## Open Questions

Mockup: `.playwright-mcp/kn-oq.png`. Der Querformat-Hinweis gehört System 17 und steht dort.

| Nr. | Frage | Besitzer | Klären bis |
| ---- | ---- | ---- | ---- |
| OQ-1 | Wie lange dauert ein Platzwahl-Lauf aller Häfen am Referenzgerät, und bleibt die Verzögerung bei `platzwahl_bild_us` 8 000 unter 150 ms? Vorwert Desktop-Chromium 2026-12-22: 48 ms Rechenzeit für 25 Häfen, bei 4 000 µs etwa 12 Bilder (200 ms), bei 8 000 µs etwa 6 Bilder (100 ms); daher 8 000 µs (Entscheidung des Nutzers 2026-12-22). Die 16 ms sind eine geschätzte Summe, kein Messwert; seit Regel 11 läuft die Platzwahl in Schritten und belastet so kein einzelnes Bild über `platzwahl_bild_us` (ADR-0007). Gemessen wird beim Bau der Karte, dazu `render_us` und die Zahl der Bilder über 16,6 ms beim Bestätigen einer neuen Linie. | `performance-analyst` | Messung am Referenzgerät vor `/create-epics` |
| OQ-2 | Erkennt ein Spieler in drei Sekunden, wo es klemmt („Drei-Sekunden-Blick“)? | `game-designer` | erster MVP-Spieltest |
| OQ-3 | Stimmen die Ruf-Formate an 16, 17 und 19 (Detailed Design, Interactions)? Sie sind vorläufig. Für 17 beantwortet (Entscheidungs-Oberfläche, Dependencies, 2026-11-18: Formate bestätigt, Ruf Hafenwahl neu). Für 19 beantwortet (Einstieg, Interactions, 2026-11-19: Ruf mit oder ohne Element, Rechteck, Ende des Rufs; Ring als offener Bogen). Für 16 beantwortet (Zeitraffer, Rückkehr, Logbuch, Interactions, 2026-11-21: Lauf, `t_lauf`, Ende, Halbblatt-Oberkante; Meldungen „Tipp im Lauf“ und „Ende der Einsetz-Folge“). | `game-designer` | `/design-system` für 16 und 19 |
| OQ-4 | Wie werden Browser-Zoom und Doppeltipp-Zoom im Web-Export technisch gesperrt? | `technical-director` (ADR) | vor `/create-epics` |
| OQ-5 | Wie viel Akku kostet die Heckwelle mit `welle_fps` 10 (AC-36)? Über dem 1,5-fachen entscheidet der Nutzer über `welle_fps`. Seit 2026-12-24 misst AC-36 auch die Belebung (OQ-11). | `performance-analyst` | Prüfpunkt A |
| OQ-6 | Wirken 1,5-dp-Ringe in Godot 4.7 ohne Antialiasing-Saum zu dünn? | `technical-artist` | Gerätetest vor `/create-epics` |
| OQ-7 | Reicht die Engpass-Marke mit 16 dp bei Farbfehlsicht am Gerät? | `art-director` | Gerätetest vor `/create-epics` |
| OQ-8 | Braucht die Karte eine Textalternative (Liste der Häfen, Linien, Brennpunkte) für Screenreader? | `ux-designer` | bis Alpha |
| OQ-9 | ~~Welche Schriftgröße haben Hafennamen?~~ Beantwortet für das MVP: 12 dp (UX-Spec `hauptbildschirm.md`, D2, 2026-12-06; UI Requirements, Text). | `ux-designer` | erledigt |
| OQ-10 | ~~Wechselt die Karte ohne Übergang auf den neuen Übersichtsmaßstab, wenn ein Hinweisband erscheint oder verschwindet?~~ Beantwortet 2026-12-08 vom Nutzer: ohne Übergang, wie bei einer Änderung des Bildmaßes (`massstab_ue`). | Nutzer | erledigt |
| OQ-11 | Welche Bildrate und welchen Akkuverbrauch hat die Belebung am iPhone? **Nicht gemessen.** Bis dahin gilt `zier_fps` 10 als vorsichtiger Startwert. Messen: AC-33 und AC-36 auf dem iPhone 18 Pro. Ist es zu viel, sinkt zuerst `zier_fps`, dann `wellen_zahl` (Entscheidung des Nutzers 2026-12-24, neuer Einstieg). | `performance-analyst` | vor der Freigabe der Belebung |
