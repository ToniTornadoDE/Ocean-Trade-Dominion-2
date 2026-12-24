# Investitionen und Netzstile

> **Status**: Approved (Blocker des Re-Reviews vom 2026-11-14 behoben, vom Nutzer am 2026-11-14 freigegeben; Empfehlungen eingearbeitet; Nachzug UX-Review 2026-12-09)
> **Author**: Nutzer + Agenten
> **Last Updated**: 2026-12-24 (Regel 15, Formel `vorlauf_s`, Startwert `startladung_teu`, Edge Cases, AC-4, AC-22, AC-23, AC-35, AC-38 und AC-39: Das Startschiff legt beladen ab, und die Welt entsteht um seine erste Etappe vor dem Gründungszeitpunkt; Entscheidung des Nutzers 2026-12-24, neuer Einstieg); zuvor 2026-12-22 (Regel 15 und AC-22: Das Startschiff legt bei der Gründung sofort ab, Entscheidung des Nutzers 2026-12-22); zuvor 2026-12-09 (Nachzug UX-Review 2026-12-09, `design/ux/reviews/investieren-review-log.md`: Nachweis-Zeile nur bei Käufen mit Eingriffs-ID ungleich 0 in UI-2 und Game Feel „Ehrliche Kosten“, Reihenfolge mit der N18-Warnung, IV-OQ-7; Kerbe nach dem Kauf nur bei Kai und Linie, Farbe Knochen-Zwei, in Game Feel „Kein Jubel“, IV-OQ-8; Entscheidungen des Nutzers 2026-12-09); zuvor 2026-12-08 (Nachzüge aus der UX-Spec `investieren.md`: IV3 bis IV6, IV9, IV11, IV12, IV-OQ-2; Entscheidungen des Nutzers 2026-12-08); zuvor 2026-12-06 (AC-27 und UI Requirements: `preis_abweichend`, freigegeben vom Nutzer); zuvor 2026-12-06 (Folge-Änderungen aus ADR-0001 bis ADR-0008, freigegeben vom Nutzer); zuvor 2026-11-23 (veraltete Vorläufig-Tags bereinigt, Gate-Check Lauf 3); zuvor 2026-11-23 (Cross-Review D5: eigene Nachweis-Grenze für Investitionen); zuvor 2026-11-22 (Warnungen aus dem Cross-Review: W8, D4); zuvor 2026-11-22 (Status-Zellen „Designed“ auf Approved; zuvor 2026-11-16 (Nachzüge KI-Reederei und Review))
> **Last Verified**: 2026-11-14
> **Implements Pillar**: Säule 5 (Meine Reederei); berührt Säule 4 (Kurzer Besuch, volle Wirkung)

## Summary

Investitionen und Netzstile ist der Ort, an dem der Spieler Gewinn in Netz verwandelt: Er kauft jederzeit aus der Kasse Schiffe, neue Linien, zusätzliche Kais und den Zugang zu weiteren Regionen, und jeder Kauf bucht den Preis und wirkt in einem einzigen Kommando. Einen Netzstil wählt niemand; Hub oder Direkt entsteht aus dem, was gekauft wird, und ein Stilmaß macht das für Test-Messung und Chronik lesbar (Säule 5). Linien- und Kaikäufe sind Eingriffe mit eigenem Nachweis, die KI-Reederei kauft über dieselben Kommandos.

> **Quick reference** — Layer: `Feature` · Priority: `MVP` · Key deps: `Simulationskern, Weltdaten, Liniennetz und Takt, Wirtschaft und Abrechnung, Schiffe und Reisen, Engpass und Grundsätze`

## Overview

Investitionen und Netzstile ist der Ort, an dem der Spieler Geld in Netz verwandelt. Das System besitzt die Kaufkommandos für Schiffe, Linien, Kais und Regionen sowie die Erschließung, die festlegt, welche Häfen eine neue Linie anlaufen darf. Jedes Kaufkommando prüft in einem Schritt die Kasse (`kauf_pruefen` aus Wirtschaft und Abrechnung) und das Ziel (Schiffe und Reisen, Engpass und Grundsätze, Liniennetz und Takt). In der Wirkung bucht es den Preis und führt das Ziel aus, damit Geld und Netz nie auseinanderlaufen. Gekauft wird jederzeit in Live aus der Kasse. Der Stichtag ist der natürliche Anlass, weil dann der Saldo eingeht, aber er ist kein Fenster (Säule 4; Entscheidung des Nutzers, 2026-11-14). Spieler und KI-Reederei kaufen über dieselben Kommandos.

Für den Spieler beantwortet das System die Frage „Was mache ich mit dem Gewinn?“. Einen Netzstil wählt niemand, er entsteht aus dem, was gekauft wird (Entscheidung des Nutzers, 2026-11-14). Wer Linien sternförmig über einen Hafen legt und dort Kais ausbaut, baut einen Hub. Wer Häfen direkt verbindet und neue Regionen öffnet, baut Direkt. Das System sorgt dafür, dass im MVP beide Wege kaufbar sind. Es zeigt in einer Lesesicht ein Stilmaß, das die Test-Messung und später die Chronik lesen; auf Erlöse wirkt es nicht. Ohne dieses System gäbe es kein Wachstum und keinen Grund, zwischen Möglichkeiten abzuwägen, und jedes Netz bliebe das Startnetz (Säule 5). Die Gleichwertigkeit der Stile ist kein Ziel des MVP; das Konzept nimmt das Balancing der Netzstile ausdrücklich aus.

## Player Fantasy

„Ich baue mein Netz, nicht irgendeins.“ Der Spieler fühlt sich als Reeder, der Gewinn in Netz verwandelt. Er überlegt am Morgen nach dem Stichtag, ob er Rotterdam einen zweiten Kai gibt oder Nordamerika öffnet. Jede Unterschrift ist sofort auf der Karte zu sehen und nicht mehr umkehrbar. Nach zwei Wochen erkennt er an der Form seines Netzes, ob er Hub oder Direkt gebaut hat, ohne dass er es je gewählt hätte (Säule 5). Ein Kauf ist ruhig und endgültig, kein Gewinnspiel (Game Feel).

## Detailed Design

Für diesen Abschnitt nicht konsultiert (Lean-Modus); die Formulas haben `systems-designer` und `economy-designer` gesehen (siehe dort). Vor der Produktion von Hand prüfen.

### Core Rules

**Kaufkommandos**

1. Das System besitzt vier Kaufkommandos: `schiff_kaufen`, `linie_kaufen`, `kai_kaufen` und `region_erschliessen` (Tabelle unten). Jedes ist genau ein Kommando des Simulationskerns (Regeln 11 bis 14) mit einem Eintrag im Log. Spieler und KI-Reederei nutzen dieselben Kommandos und Preise (Regel 12 des Kerns). Die KI-Reederei gibt je Besitzer und Sekunde höchstens ein Kaufkommando, weil ihre Kommandos direkt nach der Prüfung angenommen werden und erst am Ende der Sekunde wirken (Kern Regeln 11 und 13).
2. Die Prüfung eines Kaufkommandos läuft in fester Reihenfolge: eigene Nutzdaten, dann die Prüfung des Zielsystems in dessen Reihenfolge, zuletzt `kauf_pruefen(besitzer, preis)` von Wirtschaft und Abrechnung. Es gilt der erste Grund. Eine Kasse, die nicht reicht, wird also nur gemeldet, wenn der Kauf sonst möglich wäre. Die Prüfung ist ohne Wirkung und über `kommando_pruefen` einzeln aufrufbar (Kern Regel 14). Ausnahme `kai_kaufen`: Zuerst prüft Engpass die Kennung (`hafen_unbekannt`), weil `kein_rueckbau` die aktuelle Zahl am Hafen braucht; danach folgen `kein_rueckbau`, die übrige Prüfung von `kais_setzen` und die Kasse (Kommandotabelle).
3. Die Wirkung wiederholt zuerst die ganze Prüfung aus Regel 2, Ziel und Kasse. Besteht sie, bucht sie mit `kauf_buchen(besitzer, preis, art, klasse)` und führt dann die Teilwirkung des Zielsystems mit denselben Nutzdaten aus, im selben Schritt. `art` ist `schiff`, `linie`, `kai` oder `region`; `klasse` gilt nur bei `schiff` (Wirtschaft Regel 7). So laufen Kaufzeile und Netz nie auseinander, und ein Kauf bringt die Kasse nie unter null. Scheitert die wiederholte Prüfung, bucht die Wirkung nichts und ändert nichts. Bei einem Spielerkommando ist das ein Programmfehler, und der Fehlerzähler steigt um 1. Bei einem KI-Kommando ist es im Normalbetrieb ausgeschlossen, weil der Zug in Phase 60 nach dem Stichtag (Phase 50) prüft (KI-Reederei Regel 10); tritt es doch ein, bleibt der Fehlerzähler unverändert. Im Kontrollverlauf des Nachweises lehnt der Kern ein geloggtes Kaufkommando, dessen Prüfung dort scheitert, schon in der Prüfung ab; der Fehlerzähler bleibt gleich (AC-33). Fehlerzähler + 1 gilt nur im Hauptverlauf. `schiff_anlegen`, `linie_anlegen` und `kais_setzen` sind keine eigenen Kommandos, sondern Teilprüfung und Teilwirkung ihrer Systeme, die nur ein Kaufkommando oder der Startzustand aufruft (Nachzug in Schiffe und Reisen, Liniennetz und Takt sowie Engpass und Grundsätze, mit Freigabe des Nutzers). Ein Kauf an der Kasse vorbei ist so ausgeschlossen.
4. Erzeugt ein Kauf ein Stammobjekt (Schiff, Linie), merkt die Prüfung dessen `quelle` vor und schreibt sie in die Nutzdaten, wie es das Zielsystem verlangt (Kern Regeln 11 und 16). Spielerkäufe liegen in Bereich 0, KI-Käufe in Bereich 1.
5. Gekauft wird jederzeit, solange der Kern ein Spielerkommando annimmt (Live), für die KI in jedem rechnenden Zustand. Es gibt kein Kaufenster und keine Sperrfrist (Säule 4; Entscheidung des Nutzers, 2026-11-14). Der Stichtag ist nur der Zeitpunkt, an dem der Saldo in die Kasse kommt.
6. **Preise.** Ein Schiff kostet `kaufpreis` seiner Klasse aus den Weltdaten. Eine Linie kostet `linie_preis`, ein Kai `kai_preis` je zusätzlichem Kai, beide fest. Eine Region kostet `region_preis(n)`, wobei n die Zahl der schon erschlossenen Regionen des Besitzers ist; jede weitere ist teurer als die vorige (Formulas). Es gibt keine Rabatte, keine Erstattung und keinen Verkauf.

**Eingriffs-IDs**

7. `linie_kaufen` und `kai_kaufen` tragen eine Eingriffs-ID, weil sie das laufende Netz sofort ändern (Entscheidung des Nutzers, 2026-11-14). Die ID steht nur im Kommando, im Log und im Nachweis-Eintrag; Kaufzeile und Linie speichern sie nicht (ADR-0001 Entscheidung 5). Beide zählen nicht gegen `eingriffe_nachweis_max`, sondern gegen die eigene Grenze `investitionen_nachweis_max` (Simulationskern Regel 18, Start 2): Bis zu dieser Zahl bekommt jede Investition mit ID je Fenster einen eigenen Kontrollverlauf, gleich wie viele Maßnahmen schon laufen (Entscheidung des Nutzers, 2026-11-22, Cross-Review D5).
8. `schiff_kaufen` und `region_erschliessen` tragen die ID 0. Ein gekauftes Schiff liegt unzugeteilt auf Reede; seine Wirkung entsteht erst durch `schiffszahl_setzen`, eine Maßnahme mit eigenem Nachweis. Eine Region erlaubt nur und wirkt allein nicht.
9. `linie_aufloesen` bleibt Kommando von Liniennetz und Takt. Dieses System legt dafür nur fest: Es kostet nichts, es gibt keine Erstattung, und es trägt eine Eingriffs-ID, weil es das laufende Netz sofort ändert. Es zählt wie Regel 7 gegen `investitionen_nachweis_max`.

**Erschließung**

10. Je Besitzer ist jede Region der Weltdaten erschlossen oder nicht. Erschließen ist endgültig. Die Heimatregion ist im Startzustand erschlossen (Regel 15).
11. „Erschlossen“ ist eine Vorprüfung vor dem Kommando, nicht Teil seiner Prüfung (Liniennetz und Takt, Entscheidung des Nutzers vom 2026-11-09). Oberfläche und KI-Reederei rufen `kauf_vorpruefen(besitzer, kommando)` und geben das Kommando nur bei `ok`; sonst lautet die Antwort `hafen_nicht_erschlossen`. Die Vorprüfung liest `erschlossen(besitzer, hafen)` für jeden betroffenen bekannten Hafen. Unbekannte Kennungen lässt sie durch; das Kommando lehnt sie dann mit `hafen_unbekannt` ab. Betroffen sind bei `linie_kaufen` alle Häfen der Folge, bei `schiff_kaufen` und `kai_kaufen` der Hafen. Im Kontrollverlauf läuft ein geloggter Kauf deshalb auch dann, wenn dort eine frühere Erschließung fehlt.

**Schiff, Kai, Klasse**

12. Ein Schiff wird an einem erschlossenen Hafen des Käufers gekauft und liegt dort unzugeteilt (Schiffe und Reisen Regel 2). Zugeteilt wird es danach mit `schiffszahl_setzen` an einer Linie; dieses System gibt `schiffszahl_setzen` nicht.
13. `kai_kaufen(hafen, zahl)` nennt die neue Zahl der Kais des Käufers an diesem Hafen, absolut wie bei Maßnahmen. `zahl` muss größer sein als die aktuelle Zahl (`kein_rueckbau`) und höchstens `kais_max`. Der Preis ist `kai_preis · (zahl − aktuell)`. Einen Rückbau gibt es nicht. `kais_max` geht von Engpass und Grundsätze in den Besitz dieses Systems über (Nachzug mit Freigabe des Nutzers).
14. Es gibt kein Umrüsten auf eine andere Klasse und keinen Schiffsverkauf im MVP (Entscheidungen des Nutzers, 2026-11-14). Der Verweis „größere Klasse“ in Brennpunkte und Maßnahmen führt zu `schiff_kaufen` mit dem Hochseefrachter.

**Startzustand**

15. Dieses System legt den Startzustand fest, in Bereich 1 und ohne Kosten, für jeden Besitzer, der bei der Anlage der Welt ein Konto bekommt. Die Heimatregion ist erschlossen. Zuerst entsteht eine Linie vom Heimathafen zum nächstgelegenen anderen Hafen seiner Region (bei gleicher Distanz die kleinere Kennung) auf der Stufe `start_takt_stufe`, danach ein Küstenfrachter am Heimathafen (`schiff_anlegen`), der ihr mit `schiffszahl_setzen(linie, 1)` zugeteilt wird; das löst `linie_bedient(linie, ja)` aus. Das Startschiff legt bei der Gründung sofort ab (Entscheidung des Nutzers 2026-12-22): Seine erste Liegezeit entfällt, und es fährt ab der Gründungssekunde zum zweiten Hafen der Linie. Es legt beladen ab (Entscheidung des Nutzers 2026-12-24, neuer Einstieg): Fracht und Nachfrage erzeugt mit `startladung` eine Ladung vom Heimathafen zum zweiten Hafen über `startladung_teu`, und das Schiff nimmt sie mit der Startzuteilung an Bord. Die Ladung kostet nichts und bringt bei der Ankunft den gewöhnlichen Erlös. Die Welt entsteht außerdem um den Vorlauf `vorlauf_s` (Formulas) vor dem Gründungszeitpunkt, sodass das Startschiff von Besitzer 1 genau zum Gründungszeitpunkt am zweiten Hafen ankommt; den Vorlauf rechnet der Kern, bevor er Live meldet (Simulationskern, States and Transitions). Beladung und Ablegen gelten für jeden Besitzer, auch für die KI, und nur für dieses Schiff bei der Gründung; alle Besitzer haben dieselbe Gründungssekunde und dieselbe Menge; jede spätere Liegezeit und jedes gekaufte Schiff folgen Schiffe und Reisen Regeln 5 und 10. Bestehende Welten ändern sich nicht. Der Aufbau ruft diese Teilwirkungen ohne Kommando-Log (Schiffe und Reisen Regel 2; Cross-Review W8). Diese Reihenfolge legt die `quelle`-Werte fest. Den Heimathafen liefert Reederei-Identität, für die KI-Reederei deren GDD. Einstieg zeigt den Startzustand nur.

**Netzstil**

16. Einen Netzstil wählt niemand; er entsteht aus den Käufen (Entscheidung des Nutzers, 2026-11-14). Das System stellt sicher, dass beide MVP-Stile kaufbar sind: Hub über Kais bis `kais_max` und sternförmige Linien, Direkt über Regionen und Punkt-zu-Punkt-Linien, beide bis `linien_max`.
17. Das **Stilmaß** ist eine reine Lesesicht je Besitzer (Formulas). Es wirkt auf nichts in der Simulation, geht nicht in die Prüfsumme und dient Test-Messung, später Chronik und Fortschritt.

**Zustand und Lesesicht**

18. Zustand `investitionen`, Version 1: je Besitzer die aufsteigend sortierte Liste der Kennungen seiner erschlossenen Regionen, damit die Prüfsumme nicht von der Kaufreihenfolge abhängt. Er gehört zur Prüfsumme. Kais, Schiffe und Linien halten ihre Systeme.
19. Lesesicht je Besitzer: erschlossene Regionen, `erschlossen(hafen)`, aktuelle Preise (Schiff je Klasse, Linie, ein zusätzlicher Kai je Hafen, nächste Region oder „keine“, wenn alle erschlossen sind), je Kaufart, ob die Kasse sie deckt, und das Stilmaß.

**Kommandos**

| Kommando | Nutzdaten | Wirkung | Eingriffs-ID | Ablehnungsgründe (Reihenfolge) |
| ---- | ---- | ---- | ---- | ---- |
| `schiff_kaufen` | Hafen, Klasse, vorgemerkte `quelle` | `kauf_buchen(schiff)`, dann `schiff_anlegen` | 0 | Gründe von `schiff_anlegen`, dann von `kauf_pruefen` |
| `linie_kaufen` | Hafenfolge, Stufe, vorgemerkte `quelle`, Kaufpreis | `kauf_buchen(linie)`, dann `linie_anlegen` | ja | Gründe von `linie_anlegen`, dann `preis_abweichend` (Kaufpreis in den Nutzdaten ≠ `kaufpreis_von(linie)`), dann Gründe von `kauf_pruefen` |
| `kai_kaufen` | Hafen, Zahl, Kaufpreis | `kauf_buchen(kai)`, dann `kais_setzen` | ja | `hafen_unbekannt`, `kein_rueckbau`, übrige Gründe von `kais_setzen`, dann `preis_abweichend` (Kaufpreis in den Nutzdaten ≠ `kaufpreis_von(kai, hafen, zahl)`), dann Gründe von `kauf_pruefen` |
| `region_erschliessen` | Region | `kauf_buchen(region)`, Region erschlossen | 0 | `region_unbekannt`, `region_erschlossen`, Gründe von `kauf_pruefen` |
| `linie_aufloesen` (Kommando von Liniennetz und Takt) | Linie | wie Liniennetz und Takt, kostenlos | ja | Gründe von Liniennetz und Takt |

Die KI-Reederei gibt je Besitzer und Sekunde höchstens ein Kaufkommando (Regel 1); das schließt die Grenze von Liniennetz und Takt für `linie_anlegen` ein.

### States and Transitions

| Gegenstand | Zustand | Übergang |
| ---- | ---- | ---- |
| Region je Besitzer | Verschlossen | → Erschlossen durch `region_erschliessen` oder Startzustand |
| Region je Besitzer | Erschlossen | Endzustand, kein Rückweg |

Kaufkommandos haben keinen eigenen Zustand. Ob gekauft werden kann, folgt aus dem Zustand von Wirtschaft (Gedeckt oder Im Dispo) und der Zielsysteme.

### Interactions with Other Systems

| System | Richtung | Daten | Besitzer der Schnittstelle |
| ---- | ---- | ---- | ---- |
| Simulationskern | nutzt | Kommandos, Prüfung, Vormerkung von `quelle`, Eingriffs-IDs, Zustand `investitionen`, Startzustand | Kern |
| Weltdaten | liest | Regionen, Häfen je Region, Distanzen, `kaufpreis` je Klasse | Weltdaten |
| Wirtschaft und Abrechnung | ruft | `kauf_pruefen`, `kauf_buchen` mit `art` `schiff`, `linie`, `kai`, `region` | Wirtschaft |
| Schiffe und Reisen | ruft | Teilprüfung und Teilwirkung `schiff_anlegen`; im Startzustand die Startzuteilung mit dem Posten der Startladung | Schiffe |
| Fracht und Nachfrage | ruft | `startladung` im Startzustand (Regel 15) | Fracht |
| Liniennetz und Takt | ruft, liest | Teilprüfung und Teilwirkung `linie_anlegen`; legt Kosten und Eingriffs-ID von `linie_aufloesen` fest; aktive Linien je Besitzer für das Stilmaß | Liniennetz (Teilwirkung, `linie_aufloesen`), Investitionen (Erschließung) |
| Engpass und Grundsätze | ruft, liefert | Teilprüfung und Teilwirkung `kais_setzen`; liefert `kais_max` | Engpass (Teilwirkung), Investitionen (`kais_max`) |
| Brennpunkte und Maßnahmen | wird verlinkt | „Kai bauen“, „Schiff kaufen“, „Direkte Linie planen“, „Größere Klasse“ öffnen Kaufabläufe | Investitionen |
| Reederei-Identität | liest | Heimathafen | Reederei-Identität |
| KI-Reederei | ruft | dieselben Kommandos, Lesesicht | Investitionen |
| Entscheidungs-Oberfläche | liest, ruft | Lesesicht, `kauf_vorpruefen`, Kaufkommandos | Investitionen |
| Test-Messung, Chronik, Fortschritt | liest | Stilmaß, erschlossene Regionen | Investitionen |

## Formulas

Alle Formeln sind ganzzahlig. Geldwerte sind Rohzahlen mit `skala_geld` 100 aus Wirtschaft und Abrechnung, also 20 000,00 Geld als 2 000 000. Die einzige Division ist `rund_div` aus dem Simulationskern. Die Werte stehen in der Regeldatei dieses Systems (Klasse A), `kaufpreis` in den Weltdaten. Alle Startwerte sind Handrechnung des economy-designer und vorläufig bis zum Zeitraffer-Spike (Wirtschaft und Abrechnung, Open Questions).

`systems-designer` und `economy-designer` konsultiert (Lean-Modus, Abschnitt mit hohem Risiko). Ihre Empfehlungen zur Regionskurve wichen ab; entschieden hat der Nutzer (geometrisch, 2026-11-14).

### Startwerte (Entscheidung des Nutzers, 2026-11-14)

| Wert | Geld | Rohzahl | Begründung |
| ---- | ---- | ---- | ---- |
| `linie_preis` | 20 000 | 2 000 000 | 28 % eines Küstenfrachters, etwa 1,7 Tage Ertrag eines K. Die Bremse sind Schiffe und Regionen, nicht die Linie. |
| `kai_preis` | 30 000 | 3 000 000 | 42 % von K, etwa 2,5 Tage Ertrag. Unter K, damit der Hub über den Preis nicht weiter zurückfällt. |
| `region_basis` | 60 000 | 6 000 000 | 83 % von K. Mit dem Startkapital knapp bezahlbar, aber nicht neben dem zweiten K: die erste Abwägung. |
| `region_faktor_pm` | Faktor 1,8 | 1800 | Bleibt nach der Sättigung mit Schiffen eine spürbare Senke. |
| `startladung_teu` | 120 TEU | 120 | Volle Ladung eines Küstenfrachters. Auf der Startlinie sind das 6 300 Geld Erlös bei der ersten Ankunft (Entscheidung des Nutzers 2026-12-24, neuer Einstieg). |
| `start_takt_stufe` | Index 0 (86 400 s) | 0 | Startlinie 65 sm: `schiffe_bedarf` ist 1, ein Küstenfrachter reicht genau. Stufe 1 zeigte am ersten Tag `hinkt`. |
| `stil_min_linien` | 4 Linien | 4 | Darunter sagt das Stilmaß nichts. |
| `stil_min_haefen` | 4 Häfen | 4 | Das Startnetz mit 2 Häfen wäre sonst „reiner Hub“. |
| `stil_direkt_max_pm` | 400 ‰ | 400 | Grenze für das Etikett „Direkt“. |
| `stil_hub_min_pm` | 650 ‰ | 650 | Grenze für das Etikett „Hub“. |
| `kais_max` | 4 Kais | 4 | Übernommen aus Engpass und Grundsätze; Obergrenze je Besitzer und Hafen, Hub bis 4 Kais. |

**Wertebereiche beim Laden der Regeldaten.** `linie_preis`, `kai_preis` und `region_basis` liegen in 1 bis 10^12, `region_faktor_pm` in 1001 bis 3000, `kais_max` in 2 bis 16, `start_takt_stufe` ist ein gültiger Index von `takt_stufen_s`, `startladung_teu` liegt in 0 bis `kapazitaet` des Küstenfrachters (0: das Startschiff legt leer ab), `stil_min_linien` liegt in 1 bis `linien_max`, `stil_min_haefen` in 2 bis 12, die beiden Schwellen in 0 bis 1000 mit `stil_direkt_max_pm` < `stil_hub_min_pm`. Kreuzprüfungen: `region_preis(regionen_zahl − 1)` ≤ 10^13; `region_basis · (region_faktor_pm − 1000)` ≥ 500, damit die Rundung die Folge nie stehen lässt; `kai_preis · (kais_max − start_kais)` ≤ 10^13 mit dem kleinsten `start_kais` aller Häfen; `start_kais` ≤ `kais_max` für jeden Hafen. Ein Verstoß lässt das Laden scheitern wie in Weltdaten Regel 13. Mit diesen Grenzen ist jeder Einzelpreis ≤ 10^13; die Summen in Konto und Hauptbuch sättigen nach Wirtschaft erst bei 2^63−1.

### Vorlauf der Gründung

*Entscheidung des Nutzers 2026-12-24, neuer Einstieg.*

The vorlauf_s formula is defined as:

`vorlauf_s = reise_s(d, v_K)`, ohne Startlinie 0; `t_g = t_gruendung − vorlauf_s`, für `t_gruendung` < `vorlauf_s` gilt `vorlauf_s` = 0

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| d | int | Distanzen der Weltdaten | data file | Distanz der Startlinie von Besitzer 1 in sm |
| v_K | int | Weltdaten | data file | `geschwindigkeit` des Küstenfrachters; `reise_s` steht in Schiffe und Reisen |
| t_gruendung | int | 0 bis 2^33 − 1 | Uhr | Weltzeit, zu der die Gründung bestätigt wird |
| vorlauf_s | int | 0 bis zur längsten `reise_s` innerhalb einer Region | calculated | Spielzeit, die der Kern vor Live rechnet |
| t_g | int | 0 bis t_gruendung | calculated | Gründungssekunde der Welt: Konten, Startzustand und Ablegen aller Startschiffe |

**Output Range:** Es zählt nur die Startlinie von Besitzer 1. Das Startschiff der KI fährt seine eigene Strecke und kann bei Live noch unterwegs sein.
**Example:** Hamburg–Rotterdam, 65 sm: `vorlauf_s` = 9 750 (2 h 42 min 30 s). Eine Gründung um 21:38:00 Weltzeit ergibt `t_g` = 18:55:30. Die KI fährt Santos–Buenos Aires, 100 sm, in 15 000 s und kommt 5 250 s nach dem Gründungszeitpunkt an.

### Preis je Kaufart

The kaufpreis_von formula is defined as:

`kaufpreis_von(schiff, klasse) = kaufpreis[klasse]`

`kaufpreis_von(linie) = linie_preis`

`kaufpreis_von(kai, hafen, zahl) = kai_preis · (zahl − aktuell)`

`kaufpreis_von(region) = region_preis(n)`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| klasse | int | 1 bis 2 | data file (Weltdaten) | Schiffsklasse, 1 Küstenfrachter, 2 Hochseefrachter |
| kaufpreis[klasse] | int | 1 bis 10^12 | data file (Weltdaten) | K 7 200 000, H 24 000 000 |
| linie_preis | int | 1 bis 10^12 | data file | Eröffnungspreis einer Linie |
| kai_preis | int | 1 bis 10^12 | data file | Preis je zusätzlichem Kai |
| zahl | int | aktuell + 1 bis `kais_max` | calculated (Nutzdaten) | neue Zahl der Kais des Käufers am Hafen |
| aktuell | int | `start_kais` bis `kais_max` − 1 | calculated (Engpass und Grundsätze) | Kais des Käufers am Hafen vor dem Kauf |
| n | int | 1 bis `regionen_zahl` − 1 | calculated | schon erschlossene Regionen des Käufers, Heimatregion eingeschlossen |

**Output Range:** 1 bis 10^13. Ein Kai-Kauf kostet höchstens `kai_preis · (kais_max − start_kais)`, mit den Startwerten 3 Kais zu 9 000 000. Ist `zahl` ≤ `aktuell`, lehnt die Prüfung mit `kein_rueckbau` ab, bevor ein Preis entsteht; der Preis ist also nie 0 oder negativ. Es gibt keine Division.
**Example:** Ein Kai von 1 auf 3 kostet 3 000 000 · (3 − 1) = 6 000 000, also 60 000 Geld. Eine Linie kostet 2 000 000, ein Küstenfrachter 7 200 000.

### Regionspreis

The region_preis formula is defined as:

`region_preis(1) = region_basis`

`region_preis(n) = rund_div(region_preis(n − 1) · region_faktor_pm, 1000)` für n ≥ 2

Zählt n keine Region, weil eine Regeldaten-Version die Heimatregion entfernt hat, gilt n = 1, also `region_basis`.

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| n | int | 1 bis `regionen_zahl` − 1 (MVP 1 bis 5); kleinster Wert 1 (siehe oben) | calculated | schon erschlossene Regionen des Käufers |
| region_basis | int | 1 bis 10^12 | data file | Preis der ersten zusätzlichen Region |
| region_faktor_pm | int | 1001 bis 3000 | data file | Faktor je weiterer Region in Promille; > 1000 sichert, dass jede weitere Region teurer ist |
| regionen_zahl | int | 2 bis Zahl der Weltdaten-Regionen | calculated (Weltdaten) | im MVP 6 |

**Output Range:** `region_basis` bis 10^13 (Kreuzprüfung beim Laden). Die Folge steigt streng. Das Zwischenprodukt ist höchstens 10^13 · 3000 = 3 · 10^16 und läuft nicht über. Sind alle Regionen erschlossen, lehnt das Kommando mit `region_erschlossen` ab, bevor ein Preis entsteht. Die Rekursion hat höchstens `regionen_zahl` − 2 Schritte.
**Example:** Mit den Startwerten kosten die fünf Regionen 6 000 000, 10 800 000, 19 440 000, 34 992 000 und 62 985 600, zusammen 134 217 600 (1 342 176 Geld). Bei Faktor 1,8 entsteht dabei kein Rundungsrest.

### Stilmaß

The hub_pm formula is defined as:

`stil_gueltig = (L ≥ stil_min_linien) und (P ≥ stil_min_haefen)`

`hub_pm = stil_gueltig ? rund_div(1000 · T, L) : 0`

mit `T = max über alle Häfen h von grad(h)`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| L | int | 0 bis `linien_max` (12) | calculated (Liniennetz und Takt) | aktive eigene Linien |
| P | int | 0 bis 12 | calculated | verschiedene Häfen, die diese Linien anlaufen |
| grad(h) | int | 0 bis L | calculated | aktive eigene Linien, deren Hafenfolge h enthält; je Linie einmal |
| T | int | 1 bis L | calculated | größtes grad(h) |
| stil_min_linien | int | 1 bis `linien_max` | data file | Start 4 |
| stil_min_haefen | int | 2 bis 12 | data file | Start 4 |
| hub_pm | int | 0 oder 167 bis 1000 | calculated | Anteil der Linien am meistgenutzten Hafen in Promille |

**Output Range:** Ungültig ergibt 0 und das Etikett „zu klein“, auch bei L = 0, also keine Division durch null. Gültig liegt `hub_pm` in der MVP-Welt mit 12 Häfen zwischen 167 und 1000, weil jede Linie mindestens 2 Häfen hat und T deshalb mindestens ⌈2L/12⌉ ist. Das **Etikett** folgt aus der Zahl: 0 heißt immer „zu klein“; sonst „Direkt“ unter `stil_direkt_max_pm`, „Hub“ ab `stil_hub_min_pm`, dazwischen „gemischt“. Test-Messung und Chronik speichern die Zahl, nicht das Etikett. Das Maß wird bei jedem Lesen neu berechnet und gehört nicht zum Zustand. Bei 12 Linien mit je 4 Häfen liegt der Boden bei 333; „Direkt“ verlangt dann gut verteilte oder kurze Linien. Das ist eine Eigenheit der kleinen MVP-Welt.
**Example:** 6 aktive Linien über 10 Häfen, [1, 2], [1, 3], [1, 4], [5, 6], [7, 8], [9, 10]: Hamburg (1) hat T = 3, `hub_pm` = `rund_div(3000, 6)` = 500, „gemischt“. Ein Stern aus 4 Linien über Rotterdam ergibt 1000, „Hub“. 6 getrennte Zweierlinien ergeben 167, „Direkt“.

### Frühpfad (Rechenbeispiel, nicht normativ)

Handrechnung mit 12 000 Geld Ergebnis je Küstenfrachter und Tag, ohne Kredit, Hub 14 % hinter Direkt (Wirtschaft und Abrechnung):

| Tag | Direkt | Hub |
| ---- | ---- | ---- |
| 0 | zweiter K | zweiter K |
| 3 | Region 1 und eine Linie | Region 1 und eine Sternlinie |
| 6 bis 9 | dritter und vierter K, Linie | dritter K (Tag 7), vierter K (Tag 10) |
| 11 bis 14 | Region 2, fünfter K | Region 2 (Tag 13 bis 14) |

Die Heimatregion hat nur 2 Häfen, deshalb brauchen beide Stile früh Region 1. Kais werden in den ersten 14 Tagen von keinem Stil erzwungen, weil `kai_last_pm` erst bei etwa 36 Anläufen am Tag über 1000 steigt. Nach der Sättigung tragen Regionen, Kais und Linien zusammen etwa 2,6 Mio. Geld, rund 22 Tage Ertrag; danach wächst die Kasse ohne Senke (Open Questions).

## Edge Cases

Für diesen Abschnitt nicht konsultiert (Lean-Modus); die Formulas haben `systems-designer` und `economy-designer` gesehen (siehe dort). Vor der Produktion von Hand prüfen.

**Geld**

- **If die Kasse genau den Preis deckt**: Der Kauf gilt, die Kasse steht danach auf 0 (`kauf_pruefen` lehnt erst bei `kasse` < `betrag` ab).
- **If das Konto im Dispo ist**: Jeder Kauf scheitert mit `kasse_reicht_nicht`. Schiffe, Linien und Kais laufen weiter; es gibt keinen Zwangsverkauf (Säule 4). Nimmt der Spieler Kredit auf und bringt die Kasse auf ≥ 0, darf er wieder kaufen. Das ist erlaubt; dass Kredit sich immer lohnt, ist eine bekannte Frage von Wirtschaft und Abrechnung.
- **If zwei Käufe der KI-Reederei in derselben Sekunde gegen dieselbe Kasse geprüft würden**: Das kann nicht vorkommen, weil die KI je Besitzer und Sekunde höchstens ein Kaufkommando gibt (Ergänzung zu Regel 1, wie Liniennetz und Takt für `linie_anlegen`). Geschieht es doch, wiederholt die Wirkung die Prüfung (Regel 3); der zweite Kauf bleibt ohne Wirkung und ohne Fehlerzähler. Die Kasse wird so nie durch einen Kauf negativ.
- **If ein KI-Kauf in der Sekunde eines Stichtags geprüft wird**: Der Stichtag (Phase 50) läuft vor dem Zug (Phase 60); die KI prüft schon gegen die gesenkte Kasse, und die wiederholte Prüfung besteht. Scheitert sie doch, entfällt seine Wirkung ohne Fehlerzähler (Regel 3).
- **If ein Spieler zwei Käufe schnell nacheinander gibt**: Der Kern nimmt bis zur Bestätigung des ersten kein weiteres Kommando an (`wartet_auf_sicherung`, Kern Regel 11). Der zweite wird gegen die Kasse nach dem ersten geprüft.

**Ziel und Grenzen**

- **If `linien_max`, `flotte_max` oder `kais_max` erreicht ist**: Der Kauf scheitert mit dem Grund des Zielsystems (`linien_max`, `flotte_max`, `kais_ungueltig`), bevor die Kasse geprüft wird (Regel 2).
- **If `kai_kaufen` eine Zahl nennt, die nicht über der aktuellen liegt**: Ablehnung `kein_rueckbau`, auch bei gleicher Zahl.
- **If eine neue Regeldaten-Version `kais_max` unter den Bestand eines Hafens senkt**: Die Kais bleiben, weitere Käufe an diesem Hafen scheitern mit `kais_ungueltig` (wie `flotte_max` in Schiffe und Reisen).
- **If ein Kai an einem Hafen gekauft wird, den keine eigene Linie anläuft**: Das ist erlaubt, der Hafen muss nur erschlossen sein. Der Kai wirkt erst, wenn dort eigene Schiffe anlegen.
- **If eine Linie gekauft wird, aber kein Schiff frei ist**: Die Linie entsteht ohne Schiffe, Lage `ohne_schiffe`, ohne Kosten außer dem Preis und ohne Strafe (Liniennetz und Takt Regel 11). Der Spieler teilt später zu oder kauft ein Schiff.
- **If ein gekauftes Schiff nie zugeteilt wird**: Es liegt auf Reede und kostet `betriebskosten_tag` (Wirtschaft Regel 9). Das ist gewollt: ein Fehlkauf kostet, verfällt aber nicht.
- **If `region_erschliessen` eine erschlossene oder unbekannte Region nennt**: Ablehnung `region_erschlossen` beziehungsweise `region_unbekannt`. Sind alle Regionen erschlossen, gibt es keinen Regionskauf mehr.
- **If der Kern nicht in Live ist (Nachholen, Pausiert)**: Spielerkäufe lehnt der Kern ab (Kern Regel 13). Die Oberfläche zeigt die Kaufknöpfe gesperrt.

**Erschließung und Weltdaten**

- **If ein Hafen nicht erschlossen ist**: Die Vorprüfung `kauf_vorpruefen` meldet `hafen_nicht_erschlossen`, es entsteht kein Kommando (Regel 11). Die Oberfläche zeigt den Hafen hohl (Liniennetz und Takt).
- **If eine neue Regeldaten-Version Regionen oder Häfen ergänzt**: Sie sind für alle Besitzer nicht erschlossen. `n` zählt die erschlossenen Regionen weiter, der Preis der nächsten Region folgt der Kurve.
- **If eine Regeldaten-Version eine erschlossene Region entfernt**: Die Kennung bleibt im Zustand und in der Prüfsumme, wird aber beim Lesen übergangen und zählt nicht in `n` (Weltdaten, Edge Cases „entfernte Kennung“).
- **If eine Regeldaten-Version die Heimatregion entfernt und n dadurch 0 wäre**: Es gilt n = 1, der nächste Regionspreis ist `region_basis` (Formulas, `region_preis`).
- **If eine Heimatregion nur einen Hafen hat**: Der Startzustand hat keine Linie; das Schiff liegt unzugeteilt am Heimathafen, es entsteht keine Startladung, und bei Besitzer 1 ist `vorlauf_s` 0. Im MVP hat jede Region zwei Häfen.
- **If ein Stichtag im Vorlauf liegt**: Er läuft wie jeder andere und bucht die Betriebskosten seit `t_g`. Bei Live liegt die Kasse dann etwas unter dem `startkapital`. Mit 9 750 s Vorlauf betrifft das die Gründungen in den 9 750 s ab 06:00 und ab 18:00 Weltzeit; am echten Kern gemessen blieben 9 909 731 bis 9 999 991. Fällt die Ankunft genau auf die Stichtagssekunde, ist der Erlös schon gebucht: Die Kasse steht bei 10 539 722, die Erlöse der laufenden Periode bei 0. Es gibt keine Ausnahme und keinen Ausgleich; wer Beträge zeigt, liest sie (Entscheidung des Nutzers 2026-12-24, neuer Einstieg).
- **If Reederei-Identität keinen Heimathafen liefert**: Kommt nicht vor. Reederei-Identität legt `identitaet` bei der Anlage der Welt als Erstes an, mit `spieler_heimathafen` (MVP Hamburg, 1), und dieses System liest den Heimathafen nur bei der Anlage (Reederei-Identität Regeln 6 und 8, Edge Cases). Die KI-Reederei hat den Heimathafen Santos (5), bei Kollision mit der Heimatregion des Spielers Hamburg (1) (KI-Reederei Regel 2, `ki_heimathaefen`, `ki_heimathafen_ersatz`).

**Nachweis und Kontrollverlauf**

- **If ein Kontrollverlauf einen Linien- oder Kaikauf weglässt**: Mit dem Kommando entfallen Kaufzeile und Netzänderung; die Kasse der Kontrolle ist um den Preis höher. Das Ergebnis des Kaufs enthält also seinen Preis. Welcher Wert gemessen wird, legt Nachweis fest.
- **If ein Kontrollverlauf eine Maßnahme weglässt und dort die Kasse für einen späteren geloggten Kauf nicht reicht**: Der Kauf wird im Kontrollverlauf abgelehnt, der Fehlerzähler bleibt unverändert, seine Wirkung fließt in das Ergebnis der Maßnahme (Kern, Edge Cases).
- **If ein Kauf ohne Eingriffs-ID (Schiff, Region) wirkt**: Er wird in keinem Kontrollverlauf weggelassen. Ein Schiff wirkt erst über `schiffszahl_setzen`, das den Nachweis trägt.
- **If das Fenster schon `investitionen_nachweis_max` Investitionen mit ID hat**: Eine weitere `linie_kaufen`, `kai_kaufen` oder `linie_aufloesen` wirkt normal, bekommt aber keinen eigenen Kontrollverlauf; vor dem Bestätigen steht „Ohne eigenen Nachweis“ (wie Brennpunkte und Maßnahmen Regel 4). Wie viele Maßnahmen im Fenster laufen, spielt dafür keine Rolle (Cross-Review D5). Ein Kauf wird nie gesperrt.

**Stilmaß**

- **If weniger als `stil_min_linien` Linien oder `stil_min_haefen` Häfen**: `hub_pm` ist 0, das Etikett „zu klein“. Das Startnetz liegt immer hier.
- **If eine Linie aufgelöst wird**: Sie zählt nicht mehr in L und grad(h). Linien anderer Besitzer zählen nie.
- **If ein Spieler das Stilmaß gezielt verschiebt** (etwa eine Sternlinie nur fürs Etikett): Das ist folgenlos, weil das Maß auf nichts wirkt.

**Dominante Wege (bekannt, im MVP hingenommen)**

- **If ein Spieler sofort Regionen statt Kais kauft**: Das ist im MVP der stärkere Weg, weil die Heimatregion nur 2 Häfen hat und Kais erst bei etwa 36 Anläufen am Tag nötig werden. Das Konzept nimmt das Balancing der Netzstile aus dem MVP; der Zeitraffer-Spike prüft es (Open Questions).
- **If die Kasse nach der Sättigung wächst**: Die Senken summieren sich auf etwa 2,66 Mio. Geld; wann sie gekauft sind, hängt vom Erlös je TEU ab (Schätzung Cross-Review D4: etwa Tag 28 bis 35) und wird im Spike gemessen. Danach wächst die Kasse ohne Grenze. Das ist im MVP hingenommen; weitere Senken gehören Fortschritt (Entscheidung des Nutzers, 2026-11-14).

## Dependencies

**Vorgelagert (dieses System hängt davon ab)**

| System | Art | Schnittstelle | Status des GDD | Nennt dieses System |
| ---- | ---- | ---- | ---- | ---- |
| Simulationskern | hart | Kommandos, Prüfung, Vormerkung von `quelle`, Eingriffs-IDs, Zustand `investitionen`, Startzustand in Bereich 1 | Approved | ja |
| Weltdaten | hart | Regionen, Häfen je Region, Distanzen, `kaufpreis` je Klasse | Approved | ja |
| Wirtschaft und Abrechnung | hart | `kauf_pruefen`, `kauf_buchen` mit `art` `schiff`, `linie`, `kai`, `region` | Approved | ja |
| Schiffe und Reisen | hart | Prüfung und Wirkung von `schiff_anlegen`; Startzuteilung mit Startladung | Approved | ja |
| Fracht und Nachfrage | hart | `startladung` im Startzustand (Regel 15) | Approved | ja (Nachzug 2026-12-24) |
| Liniennetz und Takt | hart | Prüfung und Wirkung von `linie_anlegen`, `linie_aufloesen`; aktive Linien je Besitzer | Approved | ja |
| Engpass und Grundsätze | hart | Prüfung und Wirkung von `kais_setzen`; Kais je Besitzer und Hafen | Approved | ja |
| Reederei-Identität | weich | Heimathafen des Spielers aus `identitaet` (MVP Hamburg, 1), gelesen bei der Anlage der Welt (Regel 15) | Approved | ja |

**Nachgelagert (hängen von diesem System ab)**

| System | Art | Schnittstelle | Status des GDD |
| ---- | ---- | ---- | ---- |
| KI-Reederei | hart | dieselben Kaufkommandos, Lesesicht, eigener Heimathafen | Approved (`design/gdd/ki-reederei.md`) |
| Entscheidungs-Oberfläche | hart | Lesesicht, `erschlossen`, Kaufkommandos | Approved |
| Brennpunkte und Maßnahmen | weich | Verweise „Kai bauen“, „Schiff kaufen“, „Direkte Linie planen“, „Größere Klasse“ | Approved |
| Spielstand | hart für dieses System | Abschnitt `investitionen`, Version 1 | Approved |
| Nachweis | hart | `linie_kaufen`, `kai_kaufen`, `linie_aufloesen` sind Eingriffe mit ID | Approved |
| Prognose | weich | Käufe bekommen keine Prognose (Prognose, Detailed Design) | Approved |
| Einstieg | hart für die Eröffnung, sonst weich | zeigt den Startzustand; die Eröffnung braucht Vorlauf und Startladung (Regel 15) | Approved |
| Test-Messung | weich | Stilmaß `hub_pm`, erschlossene Regionen | Approved |
| Fortschritt (Alpha) | hart | erschlossene Regionen, weitere Senken | nicht entworfen |
| Chronik (Alpha) | weich | Stilmaß, Käufe aus dem Hauptbuch | nicht entworfen |

**Nachzüge in freigegebenen GDDs** (je mit eigener Freigabe des Nutzers; nicht Teil dieses GDD). Alle sieben am 2026-11-14 mit Freigabe des Nutzers ausgeführt.

| GDD | Was nachzuziehen ist |
| ---- | ---- |
| Engpass und Grundsätze | `kais_max` gehört Investitionen und Netzstile; `kais_setzen` ist kein eigenes Kommando mehr, sondern Teilwirkung von `kai_kaufen` und Startzustand; Status der Zeile „nicht entworfen“ auf vorhanden; Open Question Kaikauf beantwortet (fester Preis, kein Rückbau) |
| Wirtschaft und Abrechnung | Investitionsarten `linie`, `kai`, `region`; Open Questions beantwortet: Senken (nur Regionspreise im MVP), kein Schiffsverkauf, Kauf und Anlage in einem Kommando, Startflotte; AC-14 dort ohne Tags beim Schiffskauf (Regel 8 hier) |
| Liniennetz und Takt | `linie_anlegen` ist kein eigenes Kommando mehr, sondern Teilwirkung von `linie_kaufen` (mit `linie_preis`) und Startzustand; `linie_aufloesen` kostenlos mit Eingriffs-ID; Vorprüfung heißt `kauf_vorpruefen`; Startlinie legt dieses System an; Status „vorhanden“ |
| Schiffe und Reisen | `schiff_anlegen` ist kein eigenes Kommando mehr, sondern Teilwirkung von `schiff_kaufen` und Startzustand; dieses System gibt `schiffszahl_setzen` nicht |
| Weltdaten | Erschließung der Regionen und Obergrenze der Kais beantwortet |
| Brennpunkte und Maßnahmen | „Größere Klasse“ beantwortet (Kauf eines Hochseefrachters); Status „vorhanden“ |
| Game Concept | MVP-Punkt 11 und Kernmechanik 1: „Investitionen an festen Abrechnungszeitpunkten“ wird zu „jederzeit aus der Kasse; der Stichtag bringt das Geld“ |

**Systemindex:** Zeile 12 bekommt Reederei-Identität als weiche Abhängigkeit.

## Tuning Knobs

Die sicheren Bereiche sind Schätzungen aus dem Frühpfad. Der Zeitraffer-Spike bestätigt sie oder ersetzt sie.

| Wert | Start | sicher | Wirkung im Spiel | zu niedrig | zu hoch |
| ---- | ---- | ---- | ---- | ---- | ---- |
| `linie_preis` | 2 000 000 | 1 000 000 bis 4 000 000 | wie schnell das Netz in die Breite wächst | Linien werden beliebig, `linien_max` ist früh erreicht | Spieler bleiben beim Startnetz, Hub und Direkt unterscheiden sich kaum |
| `kai_preis` | 3 000 000 | 1 500 000 bis 6 000 000 | Preis des Hub-Wegs | Engpass Kai löst sich zu billig | Hub lohnt sich nie, Stau bleibt |
| `region_basis` | 6 000 000 | 3 000 000 bis 12 000 000 | erster Schritt in den Direkt-Weg | Regionen sind schon am Tag 1 kaufbar | erste Region erst nach etwa einer Woche |
| `region_faktor_pm` | 1800 | 1500 bis 2200 | wie lange Regionen eine Geldsenke bleiben (Zeitpunkt im Spike messen, Cross-Review D4) | Senke früh erschöpft | letzte Region praktisch unerreichbar |
| `kais_max` | 4 | 3 bis 6 (Ladebereich 2 bis 16) | Obergrenze des Hub-Wegs je Hafen | Hub stößt früh an die Decke | Kai-Last fällt unter 400 ‰, der Engpass Kai verschwindet |
| `startladung_teu` | 120 | 60 bis 120 (Ladebereich 0 bis `kapazitaet` K) | Erlös der ersten Fahrt | die erste Ankunft bringt kaum etwas | mehr passt nicht an Bord |
| `start_takt_stufe` | 0 | 0 bis 1 | Takt der Startlinie | — | dichterer Takt braucht mehr Schiffe als der Start hat |
| `stil_min_linien`, `stil_min_haefen` | 4, 4 | 3 bis 6 | ab wann das Stilmaß ein Etikett zeigt | Etikett springt im Startnetz | Etikett erst spät |
| `stil_direkt_max_pm`, `stil_hub_min_pm` | 400, 650 | 300 bis 500, 600 bis 750 | Grenzen der Etiketten | — | „gemischt“ wird zu breit oder zu schmal |

## Visual/Audio Requirements

Die Bildsprache folgt Art Bible Abschnitt 2 „Abrechnung und Investition“. Dieses System legt nur fest, was ein Kauf zeigen muss; Formen und Maße legen Karte und Entscheidungs-Oberfläche fest.

| Element | Vorgabe | Quelle |
| ---- | ---- | ---- |
| Investieren-Blatt | Knochenweiß-Bogen über der Karte; Bogenkopf Petrol mit Kennung in Hausfarbe; die Karte bleibt im oberen Teil sichtbar | Art Bible 2 |
| Nicht gedeckter Kauf | gedimmt mit „fehlen N“ in der Unterzeile des Eintrags, nie Zinnober; Zinnober bleibt dem Engpass vorbehalten (UX-Spec `investieren.md`, IV5, Entscheidung des Nutzers 2026-12-08) | Art Bible 2, Engpass |
| Preise | dunkler Text auf dem Knochenweiß-Bogen; Messing nur für Prognosewerte, nie für Preise | Art Bible 2, Prognose |
| Gekaufte Linie | erscheint sofort in Hausfarbe auf der Karte, wie jede Linie | Liniennetz |
| Zusätzlicher Kai | sichtbar am Hafen auf der Karte; die Form legt die Karte fest | Engpass |
| Neues Schiff | liegt unzugeteilt auf Reede am gewählten Hafen, als Umriss wie jedes unzugeteilte Schiff (Schiffe und Reisen, Zustände auf der Karte) | Schiffe und Reisen, Art Bible; UX-Spec `investieren.md`, IV6, IV11, Entscheidung des Nutzers 2026-12-08 |
| Region | nicht erschlossene Häfen hohl; die gewählte Region als gestrichelter Umriss in Knochenweiß | Liniennetz |
| Netzstil | als Wort („zu klein“, „Direkt“, „gemischt“, „Hub“), keine Grafik im MVP | Formulas |

**Audio:** Im MVP gibt es keine Töne für Käufe; Audio ist Alpha. Später höchstens ein kurzer, leiser Ton bei der Buchung, kein Jubel.

> **Asset-Spec-Hinweis:** Dieses System braucht keine eigenen Assets. Linie, Kai, Schiff und Regionsumriss stammen aus Karte, Liniennetz und Schiffen. `/asset-spec` ist für dieses GDD nicht nötig.

## Game Feel

Ein Kauf fühlt sich an wie eine Unterschrift, nicht wie ein Gewinn.

- **Ein Tipp, eine Wirkung.** Nach „Kaufen“ ist die Wirkung in derselben Sekunde der Simulation auf der Karte. Es gibt keine Ladeanimation und kein Warten auf den Stichtag.
- **Kein Jubel.** Kein Konfetti, kein Zählerlauf, keine Erfolgsmeldung als eigene Meldung oder Toast. Die Kasse springt auf den neuen Wert. Nach einem angenommenen Kauf von Kai, Linie oder Region steht im Kopf des Investieren-Blatts die Lesezeile „Gekauft: …“ bis zur nächsten Wahl (UX-Spec `investieren.md`, IZ1, IV-OQ-2, Entscheidung des Nutzers 2026-12-08). Bei Kai und Linie trägt zusätzlich ein Eintrag die Kerbe mit einem Wort in der Unterzeile, ebenfalls bis zur nächsten Wahl: beim Kai der Eintrag des Kaufs, bei einer Linie der neue Linien-Eintrag. Eine Region bekommt keine Kerbe, nur die Kopfzeile „Gekauft: …“, denn „Nächste Region“ zeigt danach die folgende Region oder fehlt. Die Kerbe steht in Knochen-Zwei wie „Maßnahme gesetzt“ (UX-Spec `investieren.md`, IV-OQ-8; `interaction-patterns.md` B4; BP-OQ-10; Entscheidung des Nutzers 2026-12-09). Die Sprachschlüssel von „Gekauft: …“ und „Noch keine Linie. …“ besitzt dieses System; den endgültigen Wortlaut liefert `writer`.
- **Ehrliche Kosten.** Vor dem Kauf zeigt die Bestätigung Preis und „Kasse danach“. Ob ein eigener Nachweis folgt, zeigt sie nur bei Kommandos mit einer Eingriffs-ID ungleich 0: bei `linie_kaufen` und `kai_kaufen` im Investieren-Blatt, bei `linie_aufloesen` im Bestätigungsstreifen des Linien-Panels (Regeln 7 und 9, AC-16). `schiff_kaufen` und `region_erschliessen` tragen die ID 0 und zeigen keine Nachweis-Zeile; den Nachweis des Schiffs trägt erst `schiffszahl_setzen` (Regel 8). Gelten die N18-Warnung und „Ohne eigenen Nachweis“ zugleich, steht die Warnung oben und „Ohne eigenen Nachweis“ darunter, in derselben Reihenfolge wie im Kopf der Sheets (Entscheidungs-Oberfläche Regel 10, UR8) (UX-Spec `investieren.md`, IV-OQ-7, Entscheidung des Nutzers 2026-12-09). Nach dem Kauf steht nichts Neues zwischen Spieler und Karte.
- **Endgültig, aber klein.** Kais und Regionen sind nicht rückbaubar; die Bestätigung sagt das in einem Satz. Linien lassen sich kostenlos auflösen, das Geld kommt nicht zurück.
- **Schiff ohne Linie kostet.** Nach einem Schiffskauf bietet die Oberfläche das Zuteilen an. „Später“ ist erlaubt; das Schiff liegt dann auf Reede und kostet Betrieb.

## UI Requirements

Vorläufig bis `/ux-design` (G-17). Hochformat, Einhandbedienung; alle Schaltflächen im unteren Drittel.

UI-2 und UI-3 sind keine eigenen Ansichten. UI-2 ist der Bestätigungsstreifen im Investieren-Blatt, UI-3 ein Zustand des Blatts; beide sind keine eigene Ebene (Entscheidungs-Oberfläche Regeln 5 und 7; UX-Spec `investieren.md`, IV3, Entscheidung des Nutzers 2026-12-08).

| Nr. | Ansicht | Inhalt | Öffnet aus |
| ---- | ---- | ---- | ---- |
| UI-1 | Investieren-Blatt | Kasse; Gruppen Schiffe, Linien, Kais, Regionen mit Preis aus der Lesesicht (Regel 19); nicht gedeckte Einträge gedimmt mit „fehlen N“ in der Unterzeile (IV5); Netzstil als Wort in der Kopfzeile | Kontor, Abrechnungsbogen, Hafen-Panel, Verweise der Brennpunkte (UX-Spec `investieren.md`, IV9, Entscheidung des Nutzers 2026-12-08) |
| UI-2 | Bestätigung (Bestätigungsstreifen im Sheet, Entscheidungs-Oberfläche Regel 7) | Preis, Kasse danach; nur bei `linie_kaufen` und `kai_kaufen` (Eingriffs-ID ungleich 0, Regel 7, AC-16) die Nachweis-Zeile „Nachweis: ja“ oder „Ohne eigenen Nachweis“ (Grenze `investitionen_nachweis_max`) und bei `verdraengt_bei_naechstem_eingriff` die N18-Warnung darüber (UR8); `schiff_kaufen` und `region_erschliessen` (ID 0, Regel 8) ohne Nachweis-Zeile; Hinweis bei Kai und Region: nicht rückbaubar; „Kaufen“ und „Abbrechen“ (UX-Spec `investieren.md`, IV-OQ-7, Entscheidung des Nutzers 2026-12-09) | jeder Eintrag in UI-1 |
| UI-3 | Linie anlegen (Zustand des Investieren-Blatts) | Häfen auf der Karte antippen (2 bis 4, nur erschlossene; Ruf Hafenwahl der Karte, Entscheidungs-Oberfläche Regel 19); danach der Takt als eigener Schritt; danach UI-2 (UX-Spec `investieren.md`, T A) | Eintrag „Neue Linie“ |
| UI-4 | Nach dem Schiffskauf | Ort des Schiffs; Angebot zum Zuteilen als Maßnahme (`schiffszahl_setzen`, mit Prognose); „Später“. Hat der Spieler keine eigene Linie, steht im Kopf „Noch keine Linie. …“ mit dem Eintrag „Neue Linie ›“ (IZ3) | Kauf eines Schiffs |
| UI-5 | Region erschließen | Region in der Liste des Investieren-Blatts wählen, die Karte zeigt deren Häfen nur an (Entscheidung des Nutzers, Entscheidungs-Oberfläche K2a); Preis, Preis der nächsten Region, Kasse danach; Häfen, die wählbar werden | Eintrag „Nächste Region“ |

- Ein abgelehnter Kauf zeigt den Grund als Satz am Eintrag, nicht als Dialog. Lehnt der Kern einen Kauf mit `kasse_reicht_nicht` ab, obwohl der Eintrag gedeckt war, lautet der Satz „Die Kasse reicht dafür nicht.“ (UX-Spec `investieren.md`, IV5, Entscheidung des Nutzers 2026-12-08).
- Bei `preis_abweichend` zeigt der Bestätigungsstreifen den neuen Preis und die neue Kasse danach mit dem Satz „Der Preis hat sich geändert.“; der Kaufknopf bleibt frei.
- Verweise aus Brennpunkten („Kai bauen“, „Schiff kaufen“, „Direkte Linie planen“, „Größere Klasse“) öffnen das Investieren-Blatt als Ebene 2 mit dem passenden Eintrag und offenem Bestätigungsstreifen; „Direkte Linie planen“ öffnet es im Zustand Linie anlegen. Hat ein Brennpunkt mehrere Verweise, öffnet „Investieren ›“ das Blatt mit den Verweisen zuerst (Entscheidungs-Oberfläche Regel 8; UX-Spec `investieren.md`, IV4, Entscheidung des Nutzers 2026-12-08).
- Beim Schiffskauf wählt der Spieler den Hafen des neuen Schiffs; wählbar sind seine erschlossenen Häfen. Beim Kaikauf gilt dasselbe. Ist der Hafen bekannt (Verweis, Hafen-Panel), öffnet der Streifen direkt; sonst öffnet zuerst die Hafenwahl im Modus „ein Hafen“ (Entscheidungs-Oberfläche Regel 19). Über dem Streifen steht der Eintrag „Hafen: X · ändern ›“ (UX-Spec `investieren.md`, IV11, IV14, Entscheidung des Nutzers 2026-12-08).
- Ein Kaikauf über die Oberfläche ist immer +1 Kai: Sie gibt `kai_kaufen(hafen, aktuell + 1)`. Ein Hafen, an dem der Spieler schon `kais_max` (4) Kais hat, ist beim Kaikauf nicht wählbar und erscheint hohl. Das Kommando nimmt weiter eine absolute Zielzahl an (Regel 13) (UX-Spec `investieren.md`, IV12, Entscheidung des Nutzers 2026-12-08).
- Das Stilmaß als Zahl (`hub_pm`) zeigt nur Test-Messung.

> **UX-Hinweis:** Vor den Epics braucht dieses System eine UX-Spezifikation mit `/ux-design` für das Investieren-Blatt und den Ablauf „Linie anlegen“.

## Cross-References

**Nachzug** heißt: Ein freigegebenes GDD muss Text ändern; das geschieht nur mit eigener Freigabe des Nutzers und ist nicht Teil dieses GDD (Dependencies, Nachzüge). „offen“ steht nur noch in Zeilen mit Alpha-Systemen, die noch nicht entworfen sind; sie bestätigen ihren Teil beim Schreiben.

| Dieses GDD | Bezieht sich auf | Inhalt | Status |
| ---- | ---- | ---- | ---- |
| Regeln 1 bis 4, 7 bis 9, 15, 18 | `design/gdd/simulationskern.md` Regeln 11, 13 bis 18 | Kommando mit Prüfung und Wirkung, `kommando_pruefen`, Vormerkung von `quelle`, Eingriffs-IDs, Kontrollverlauf, Zustand je Schlüssel, Startzustand in Bereich 1 | vorhanden (Approved); kein Nachzug |
| Regeln 1 bis 3, 6, Formulas | `design/gdd/wirtschaft-und-abrechnung.md` Regeln 3, 7, 11 | `kauf_pruefen`, `kauf_buchen`, Kauf nie unter null, eine Zeile `kauf` je Periode | vorhanden; Nachzug ausgeführt 2026-11-14 (Investitionsarten, beantwortete Open Questions, AC-14) |
| Regeln 3, 12, 15 | `design/gdd/schiffe-und-reisen.md` Regel 2, Kommandotabelle | `schiff_anlegen` als Teilwirkung, unzugeteiltes Schiff, `flotte_max` | vorhanden; Nachzug ausgeführt 2026-11-14 (`schiff_anlegen` nur über `schiff_kaufen`, kein `schiffszahl_setzen` aus diesem System) |
| Regeln 3, 9 bis 11, 15 | `design/gdd/liniennetz-und-takt.md` Regel 1, Kommandotabelle, Edge Cases | `linie_anlegen` als Teilwirkung, `linie_aufloesen`, „erschlossen“ vor dem Kommando, `takt_stufen_s` | vorhanden; Nachzug ausgeführt 2026-11-14 (`linie_anlegen` nur über `linie_kaufen`, Startlinie) |
| Regel 13, Formulas | `design/gdd/engpass-und-grundsaetze.md` Regel 6, `kais_max` | `kais_setzen` als Teilwirkung, Obergrenze der Kais | vorhanden; Nachzug ausgeführt 2026-11-14 (`kais_max` wechselt zu diesem GDD, Open Question Kaikauf) |
| Regeln 6, 10, 15, Formulas | `design/gdd/weltdaten.md` Regeln 15, Regionen, Häfen, `start_kais`, `kaufpreis` | Regionen als Einheit der Erschließung, Preise der Schiffsklassen | vorhanden; Nachzug ausgeführt 2026-11-14 (Open Questions beantwortet) |
| Regel 18 | `design/gdd/spielstand.md` | Abschnitt `investitionen` Version 1 | vorhanden; kein Nachzug |
| UI Requirements, Overview | `design/gdd/brennpunkte-und-massnahmen.md` Regeln 2, 4, Katalog, Open Questions | Verweise „Kai bauen“, „Schiff kaufen“, „Direkte Linie planen“, „Größere Klasse“; Investitionen mit ID zählen nicht zu `eingriffe_nachweis_max`, sondern zu `investitionen_nachweis_max` (Kern Regel 18; Cross-Review D5) | vorhanden; Nachzug ausgeführt 2026-11-14 (Kaufkommandos in Regel 2, „Größere Klasse“ beantwortet) |
| Regeln 7 bis 9, UI-2 | `design/gdd/nachweis.md` Regeln 1, 6, 14, Edge Cases | `linie_kaufen`, `kai_kaufen`, `linie_aufloesen` sind Eingriffe; der Preis zählt nicht zum Messwert, „Einmalig gezahlt“ | in Arbeit; stimmt überein |
| UI-2, UI-4 | `design/gdd/prognose.md` Regel 1 | Investitionen bekommen keine Prognose | Approved; Prognose nennt die neuen Kommandonamen (Detailed Design) |
| Overview, Regel 5 | `design/gdd/game-concept.md` Säule 5, MVP-Punkte 7 und 11, Kernmechanik 1 | Netzstil aus Investitionen; Kauf jederzeit statt an festen Zeitpunkten | vorhanden; Nachzug ausgeführt 2026-11-14 (MVP-Punkt 11 und Kernmechanik 1) |
| Visual/Audio, Game Feel, UI | `design/art/art-bible.md` Abschnitt 2 | Knochenweiß-Bogen, Petrol-Kopf mit Hausfarbe, Messing nur Prognose, Zinnober nur Engpass | vorhanden |
| Dependencies | `design/gdd/systems-index.md` Zeile 12 | Abhängigkeiten, Reederei-Identität als weiche Abhängigkeit | geändert 2026-11-14 (Designed) |
| Regeln 1, 15, Edge Cases | KI-Reederei | dieselben Kaufkommandos, höchstens ein Kauf je Besitzer und Sekunde, eigener Heimathafen | vorhanden (Approved): ein Kommando je Zug, Heimathafen 5, Ersatz 1 |
| UI Requirements | Entscheidungs-Oberfläche, Karte und Netzdarstellung | Investieren-Blatt, Linie anlegen mit Hafenwahl auf der Karte, Kai im Hafen-Panel, Region in der Liste des Blatts (die Karte zeigt deren Häfen nur an; Nachzug 2026-11-18 zu K2a) | Approved |
| Regel 15 | Reederei-Identität, Einstieg | Heimathafen, Anzeige des Startzustands | geregelt in Reederei-Identität Regeln 6 und 8 und in Einstieg Regel 7, beide Approved |
| Regel 17, Formulas | Test-Messung, Chronik (Alpha) | Stilmaß `hub_pm`, Käufe aus dem Hauptbuch | offen |
| Formulas, Open Questions | Fortschritt (Alpha) | erschlossene Regionen, weitere Senken | offen |

## Acceptance Criteria

`qa-lead` konsultiert. Die Zahlen sind nachgerechnet, die Kriterien nicht ausgeführt, weil es noch keinen Code gibt. Die 18 Lücken aus der Prüfung (G-1 bis G-18) sind nach Entscheidung des Nutzers (2026-11-14) in die Abschnitte oben eingearbeitet.

**Testvoraussetzungen**

- **Fixture `IN-Welt`** in `tests/fixtures/investitionen-und-netzstile/`: Regionen und Häfen wie im MVP der Weltdaten, also Region r mit den Häfen 2r − 1 und 2r, Hamburg (1) und Rotterdam (2) in Region 1. Alle Distanzen sind 100 sm, nur d(1, 2) ist 65. Klassen K (`kaufpreis` 7 200 000) und H (24 000 000). Die Kennung 99 ist ein unbekannter Hafen, eine unbekannte Region und eine unbekannte Klasse.
- **Fixture `IN-Gleich`**: Region 1 mit den Häfen 1, 2 und 3, d(1, 2) = d(1, 3) = 100. Die Variante `IN-Gleich-90` hat d(1, 3) = 90. **Fixture `IN-Solo`**: Region 1 mit nur Hafen 1.
- **Regeldaten `IN0`** sind die Startwerte dieses GDD, mit einer Ausnahme: `startladung_teu` ist 0, damit Kriterien mit `aufkommen` 0 ohne Erlöse rechnen. **`IN0-Start`** ist `IN0` mit `startladung_teu` 120. Fixtures anderer GDDs, die den Wert nicht nennen, setzen ebenfalls 0. `vorlauf_s` ist 0, wo ein Kriterium nichts anderes nennt. Die Werte: `linie_preis` 2 000 000, `kai_preis` 3 000 000, `region_basis` 6 000 000, `region_faktor_pm` 1800, `start_takt_stufe` 0, `stil_min_linien` 4, `stil_min_haefen` 4, `stil_direkt_max_pm` 400, `stil_hub_min_pm` 650, `kais_max` 4. Dazu `start_kais` 1 (Weltdaten), `R1` aus Liniennetz und Takt (`takt_stufen_s` [86400, 43200, 28800, 21600], `linien_max` 12), `S1` aus Schiffe und Reisen (`flotte_max` 150) und `WA0` aus Wirtschaft und Abrechnung (`startkapital` 10 000 000, `skala_geld` 100).
- **Besitzer:** 1 ist der Spieler mit Heimathafen 1 (Reederei-Identität, `spieler_heimathafen`), 2 die KI-Reederei mit Heimathafen 5 (KI-Reederei Regel 2). Beide bekommen bei der Anlage der Welt ein Konto.
- **Zeit:** `T_W` = 1 794 096 000 liegt auf 00:00 Weltzeit (wie Wirtschaft und Abrechnung); „+x“ heißt `T_W` + x. Konten und Startzustand entstehen bei +0, Stichtage liegen bei +21 600 und +64 800. Zustände werden am Ende der genannten Sekunde gelesen.
- **Abkürzungen:** E ist der Fehlerzähler des Kerns, P die Zustandsprüfsumme. „Kaufzeile“ ist die Hauptbuch-Zeile der Art `kauf` der laufenden Periode; Wirtschaft führt je Periode und Art nur eine Zeile, mehrere Käufe summieren sich.
- **Echter Kern** mit Fake-Speicher. Seams aus Wirtschaft: `kasse` direkt setzen, Bestätigung des Journals verzögern. E und P sind lesbar.
- **Ziel-Doubles für Logic-ACs:** `SR-Double` ersetzt die Teilwirkung `schiff_anlegen`, `LT-Double` die Teilwirkung `linie_anlegen` und das Kommando `linie_aufloesen`, `EG-Double` die Teilwirkung `kais_setzen`. Jedes liefert einen einstellbaren Prüfgrund (Standard `ok`) und hat eine leere Wirkung. Alle Doubles und die echte Wirtschaft schreiben in ein gemeinsames **Aufrufprotokoll** (Ziel-Prüfung, `kauf_pruefen`, `kauf_buchen`, Ziel-Wirkung, mit Argumenten).
- **`KI-Double`** gibt Kommandos als Besitzer 2 zu vorgegebenen Sekunden. **`MA-Double`** ist eine Testmaßnahme mit Eingriffs-ID ohne Kosten. **`FA-Double`** (aus Wirtschaft) ruft `fracht_abgeliefert` in Phase 30.
- **Szenario `IN`:** `IN-Welt`, `IN0`, Startzustand für die Besitzer 1 und 2, `aufkommen` 0 (keine Erlöse), 7 Tage. Kaufkommandos von Besitzer 1: +3600 `region_erschliessen(2)`, +7200 `linie_kaufen([1, 3], 0)`, +10 800 `kai_kaufen(3, 2)`, Tag 2 `schiff_kaufen(1, K)`. Das `KI-Double` gibt an Tag 3 `region_erschliessen(1)`.
- **Kennzeichnung:** „vorläufig“ kennzeichnet nur noch Kriterien, die an einer offenen Frage, einer Messung oder einer noch fehlenden UX-Spezifikation hängen. Alle MVP-GDDs, auch der Simulationskern, sind Approved (Gate-Check Lauf 3, 2026-11-23). Die Nachzüge, an denen die Kriterien mit `kauf_buchen` für `linie`, `kai` oder `region` und die mit Teilwirkungen hingen, sind ausgeführt (Cross-References, 2026-11-14).
- **Ablage:** Logic-Tests in `tests/unit/investitionen-und-netzstile/`, Integration-Tests in `tests/integration/investitionen-und-netzstile/`. UI-Nachweise sind Screenshots in `production/qa/evidence/`, aufgenommen mit `playwright@claude-plugins-official` im Web-Build bei 390 × 844 Hochformat.

**Formeln**

- **AC-1** (Logic) **GIVEN** `IN0`, **WHEN** `kaufpreis_von` rechnet, **THEN** gilt die Ergebnisspalte, und P und E bleiben unverändert.

| Aufruf | Ergebnis | Prüfpunkt |
| ---- | ---- | ---- |
| `schiff`, K | 7 200 000 | Weltdaten |
| `schiff`, H | 24 000 000 | Weltdaten |
| `linie`, Folge [1, 3] / [1, 2, 3, 4] | 2 000 000 / 2 000 000 | fest, unabhängig von der Länge |
| `kai`, aktuell 1, zahl 2 / 3 / 4 | 3 000 000 / 6 000 000 / 9 000 000 | Höchstpreis 3 Kais |
| `region`, n = 1 | 6 000 000 | erste zusätzliche Region |

- **AC-2** (Logic) **GIVEN** `IN0`, **WHEN** `region_preis(n)` für n = 1 bis 5 rechnet, **THEN** ergeben sich 6 000 000, 10 800 000, 19 440 000, 34 992 000 und 62 985 600, zusammen 134 217 600. **GIVEN** `region_basis` 3 und `region_faktor_pm` 1500, **THEN** ergeben n = 1, 2, 3 die Werte 3, 5, 8; 4,5 und 7,5 runden von null weg.
- **AC-3** (Logic) **GIVEN** `region_faktor_pm` 3000 und 6 Regionen, also `region_preis(5)` = 81 · `region_basis`, **WHEN** Regeldaten mit `region_basis` 123 456 790 123 beziehungsweise 123 456 790 124 geladen werden, **THEN** wird der erste angenommen (9 999 999 999 963) und der zweite abgelehnt (10 000 000 000 044 > 10^13). Die alten Regeldaten bleiben gültig, kein Zwischenprodukt läuft über.
- **AC-4** (Logic) **GIVEN** `IN0`, **WHEN** je ein Wert der Tabelle geändert geladen wird, **THEN** gilt die Spalte. Eine Ablehnung lässt das Laden scheitern wie in Weltdaten Regel 13.

| Wert | angenommen | abgelehnt |
| ---- | ---- | ---- |
| `linie_preis` | 1; 10^12 | 0; 10^12 + 1 |
| `kai_preis` (mit `kais_max` 4) | 1; 10^12 | 0; 10^12 + 1 |
| `region_basis` | 1 (mit Faktor 1500); 10^12 (mit Faktor 1001) | 0; 10^12 + 1 |
| `region_faktor_pm` | 1001; 3000 | 1000; 3001 |
| Rundungsprüfung (`region_basis`, `region_faktor_pm`) | (1, 1500); (500, 1001) | (1, 1499); (499, 1001) |
| Kai-Kreuzprüfung (`kai_preis`, `kais_max`) | (10^12, 11) | (10^12, 12) |
| `start_kais` an Hafen 3 (mit `kais_max` 4) | 4 | 5 |
| `kais_max` | 2; 16 | 1; 17 |
| `start_takt_stufe` | 0; 3 | −1; 4 |
| `startladung_teu` (mit `kapazitaet` 120 für K) | 0; 120 | −1; 121 |
| `stil_min_linien` | 1; 12 | 0; 13 |
| `stil_min_haefen` | 2; 12 | 1; 13 |
| (`stil_direkt_max_pm`, `stil_hub_min_pm`) | (400, 650); (0, 1000); (649, 650) | (650, 650); (651, 650); (−1, 650); (400, 1001) |

- **AC-5** (Logic) **GIVEN** aktive Linien von Besitzer 1 laut Tabelle, **WHEN** das Stilmaß gelesen wird, **THEN** gelten `hub_pm` und Etikett. Eine Linie von Besitzer 2 über [2, 6] und eine aufgelöste Linie von Besitzer 1 über [2, 6] ändern Zeile d nicht.

| | Linien | L | P | T | `hub_pm` | Etikett |
| ---- | ---- | ---- | ---- | ---- | ---- | ---- |
| a | [1, 2] (Startnetz) | 1 | 2 | 1 | 0 | zu klein |
| b | [1, 2], [1, 3], [2, 3], [1, 2, 3] | 4 | 3 | 3 | 0 | zu klein (P-Grenze) |
| c | [1, 2], [3, 4], [5, 6] | 3 | 6 | 1 | 0 | zu klein (L-Grenze) |
| d | [2, 1], [2, 3], [2, 4], [2, 5] | 4 | 5 | 4 | 1000 | Hub |
| e | [1, 2], [1, 3], [4, 5], [6, 7], [8, 9] | 5 | 9 | 2 | 400 | gemischt |
| f | [1, 2], [3, 4], [5, 6], [7, 8], [9, 10], [11, 12] | 6 | 12 | 1 | 167 | Direkt |
| g | [1, 2], [1, 3], [1, 4], [5, 6], [7, 8], [9, 10], [11, 12], [5, 7] | 8 | 12 | 3 | 375 | Direkt |
| h | [2, 1], [2, 3], [2, 4], [2, 5], [6, 7], [8, 9] | 6 | 9 | 4 | 667 | Hub |
| i | [1, 2], [1, 3], [1, 4], [5, 6], [7, 8], [9, 10] | 6 | 10 | 3 | 500 | gemischt |

  **WHEN** das Etikett für die Zahlen 0, 167, 399, 400, 649, 650 und 1000 gebildet wird, **THEN** lautet es „zu klein“, „Direkt“, „Direkt“, „gemischt“, „gemischt“, „Hub“, „Hub“. 399, 649 und 650 entstehen aus keinem Netz mit L ≤ 12 und werden deshalb über die Etikettfunktion geprüft.

**Kaufkommandos und Prüfung (Regeln 1 bis 6)**

- **AC-6** (Logic) **GIVEN** die Kommandoregistrierung, **WHEN** sie gelesen wird, **THEN** enthält sie für dieses System `schiff_kaufen`, `linie_kaufen`, `kai_kaufen` und `region_erschliessen`. `linie_aufloesen` ist bei Liniennetz und Takt registriert, nicht doppelt. Es gibt kein eigenes Kommando `schiff_anlegen`, `linie_anlegen` oder `kais_setzen` und keines für Verkauf, Umrüsten, Kai-Rückbau oder `schiffszahl_setzen` aus diesem System. Spieler und KI teilen jeden Eintrag. **WHEN** ein Kauf angenommen ist, **THEN** steht genau ein Log-Eintrag mit der Art des Kaufkommandos im Log.
- **AC-7** (Logic) **GIVEN** `kasse` 10 000 000 und das `SR-Double` mit Grund `ok`, **WHEN** `kommando_pruefen(schiff_kaufen(1, K))` läuft, **THEN** steht im Aufrufprotokoll erst die Ziel-Prüfung, dann `kauf_pruefen(1, 7 200 000)`, die Antwort ist `ok`, und Log, P, E und die Zähler für `quelle` und Eingriffs-ID bleiben unverändert. **GIVEN** das `SR-Double` mit `flotte_max` und `kasse` 0, **THEN** lautet die Antwort `flotte_max`, und `kauf_pruefen` wird nicht gerufen.
- **AC-8** (Logic) **GIVEN** `kasse` 10 000 000, **WHEN** `linie_kaufen([1, 2, 3], 0)` mit Eingriffs-ID a angenommen ist, **THEN** lautet das Aufrufprotokoll der Wirkung: Ziel-Prüfung, `kauf_pruefen(1, 2 000 000)`, `kauf_buchen(1, 2 000 000, linie, –)`, dann die Teilwirkung `linie_anlegen` mit denselben Nutzdaten und der vorgemerkten `quelle`. `kasse` ist in derselben Sekunde 8 000 000.
- **AC-9** (Logic) **GIVEN** `kasse` 10 000 000 und eine verzögerte Journal-Bestätigung, **WHEN** der Spieler `schiff_kaufen(1, K)` gibt, der Seam während der Verzögerung `kasse` auf 7 199 999 setzt und danach bestätigt, **THEN** steht das Kommando im Log, aber `kauf_buchen` und die Teilwirkung werden nicht gerufen. Es gibt keine Kaufzeile und kein neues Schiff, `kasse` bleibt 7 199 999, E steigt um 1 (Spielerkommando).
- **AC-10** (Logic; zweiter Teil erfüllt durch KI-Reederei AC-39) **GIVEN** Besitzer 2 mit `kasse` 10 000 000, **WHEN** das `KI-Double` fehlerhaft zwei `schiff_kaufen(5, K)` in der Sekunde +3600 gibt, **THEN** werden beide nach der Prüfung angenommen. Am Ende der Sekunde wirkt nur der erste: 1 neues Schiff, `kasse` 2 800 000. Der zweite bleibt ohne Wirkung, E bleibt unverändert (KI-Kommando), und `kasse` wird nie negativ. **GIVEN** das echte KI-GDD, **WHEN** Szenario `IN` 7 Tage mit KI läuft, **THEN** enthält das Log je Besitzer und Sekunde höchstens ein Kaufkommando von Besitzer 2.
- **AC-11** (Logic) **GIVEN** den Startzustand der Besitzer 1 und 2 und `kasse` 20 000 000, **WHEN** Besitzer 1 nacheinander `linie_kaufen([2, 1], 0)` (abgelehnt, `linie_doppelt`), `schiff_kaufen(1, K)` und `linie_kaufen([1, 2, 3, 4], 0)` gibt und Besitzer 2 `schiff_kaufen(5, K)`, **THEN** hat das Schiff von Besitzer 1 die `quelle` 8 388 608 (Bereich 0, Laufnummer 0), die Linie von Besitzer 1 8 388 609 und das Schiff von Besitzer 2 20 971 522 (Bereich 1 nach zwei Objekten des Startzustands). Jede steht in den Nutzdaten ihres Log-Eintrags. Die Ablehnung verbraucht keinen Zähler. `region_erschliessen` und `kai_kaufen` vergeben keine `quelle`.
- **AC-12** (Logic) **GIVEN** `kasse` 7 300 000 bei +0 und 1 K, **WHEN** der Spieler `schiff_kaufen(1, K)` in +21 599 beziehungsweise in der Stichtagssekunde +21 600 gibt, **THEN** wird er in +21 599 angenommen. In +21 600 lautet die Ablehnung `kasse_reicht_nicht`, weil der Stichtag zuerst `betrieb` 200 000 bucht und `kasse` 7 100 000 ist. Je in einem eigenen Lauf ab +0: In +1 wird `schiff_kaufen(1, K)` angenommen (`kasse` 7 300 000 ≥ 7 200 000). In +43 200 ist `kasse` 7 100 000, also reicht sie nicht für K; `kai_kaufen(2, 2)` für 3 000 000 wird dort angenommen, danach ist `kasse` 4 100 000. Es gibt kein Kaufenster. **GIVEN** der Kern in Nachholen beziehungsweise Pausiert, **THEN** lehnt er Spielerkäufe mit seinem Grund ohne Vormerkung ab, und das `KI-Double` kauft in Nachholen.
- **AC-13** (Logic) **GIVEN** `kasse` 134 217 600 (Seam), **WHEN** Besitzer 1 die Regionen 2, 3, 4, 5 und 6 nacheinander erschließt, **THEN** zahlt er 6 000 000, 10 800 000, 19 440 000, 34 992 000 und 62 985 600. `kasse` ist danach 0, die Kaufzeile 134 217 600. Jedes weitere `region_erschliessen` lautet `region_erschlossen`. **GIVEN** `kasse` −1 (Dispo), **THEN** scheitert jedes der vier Kaufkommandos mit sonst gültigen Nutzdaten an `kasse_reicht_nicht`, und Schiffe, Linien und Kais bleiben unverändert.

**Eingriffs-IDs (Regeln 7 bis 9)**

- **AC-14** (Logic) **GIVEN** `kasse` 30 000 000 (Seam) und Region 2 erschlossen (Seam, ohne Kauf), **WHEN** in einer Periode nacheinander `linie_kaufen([1, 3], 0)`, `kai_kaufen(3, 2)`, `schiff_kaufen(1, K)` und `region_erschliessen(3)` angenommen sind, **THEN** tragen Linien- und Kaikauf die Eingriffs-IDs a < b, Schiff und Region die ID 0; der Zähler der Eingriffs-IDs steigt um genau 2. Die Kaufzeile ist 2 000 000 + 3 000 000 + 7 200 000 + 10 800 000 = 23 000 000, `kasse` danach 7 000 000. Im Log trägt `linie_kaufen` die ID a und `kai_kaufen` die ID b; Kaufzeile und neue Linie speichern keine ID.
- **AC-15** (Logic) **GIVEN** die Startlinie, **WHEN** `linie_aufloesen` angenommen ist, **THEN** trägt das Kommando eine Eingriffs-ID c ≠ 0, das `LT-Double` protokolliert die Wirkung mit unveränderten Nutzdaten, und `kasse` und Hauptbuch bleiben unverändert. Für eine unbekannte Linie lautet der Grund `linie_unbekannt` (Liniennetz und Takt).
- **AC-16** (Integration; Cross-Review D5) **GIVEN** ein Fenster mit 3 Eingriffen des `MA-Double` (`eingriffe_nachweis_max` 3, `investitionen_nachweis_max` 2), **WHEN** `linie_kaufen`, `kai_kaufen` und `linie_aufloesen` folgen, **THEN** werden alle drei angenommen, wirken und tragen IDs ≠ 0. `linie_kaufen` und `kai_kaufen` bekommen je einen eigenen Kontrollverlauf, `linie_aufloesen` keinen, und nur vor `linie_aufloesen` steht „Ohne eigenen Nachweis“. Kein Kauf wird gesperrt.

**Erschließung (Regeln 10 und 11)**

- **AC-17** (Logic) **GIVEN** den Startzustand und `kasse` 10 000 000, **WHEN** Besitzer 1 `region_erschliessen(2)` gibt, **THEN** ist `kasse` 4 000 000, die Kaufzeile 6 000 000, `erschlossen(1, 3)` und `erschlossen(1, 4)` sind wahr, `erschlossen(2, 3)` ist falsch, und der Preis der nächsten Region ist 10 800 000. `region_erschliessen(2)`, `(1)` und `(99)` lauten danach `region_erschlossen`, `region_erschlossen` und `region_unbekannt`. Erschließt Besitzer 2 danach Region 1, zahlt er 6 000 000, weil n je Besitzer zählt. Es gibt kein Kommando, das eine Erschließung zurücknimmt.
- **AC-18** (Logic) **GIVEN** Region 2 nicht erschlossen und `kasse` 10 000 000, **WHEN** `kommando_pruefen(linie_kaufen([1, 3], 0))` läuft, **THEN** ist die Antwort `ok`; die Kommandoprüfung kennt „erschlossen“ nicht. **WHEN** `kauf_vorpruefen` für `linie_kaufen([1, 3], 0)`, `linie_kaufen([1, 2, 3], 0)`, `schiff_kaufen(3, K)` und `kai_kaufen(3, 2)` läuft, **THEN** lautet die Antwort jeweils `hafen_nicht_erschlossen`, kein Kommando erreicht den Kern, Log und Zähler bleiben unverändert. Für `linie_kaufen([1, 2], 0)` und für `linie_kaufen([1, 99], 0)` lautet sie `ok`; das zweite scheitert danach im Kommando an `hafen_unbekannt`.
- **AC-19** (Logic) **GIVEN** Besitzer 1 mit den Regionen 1, 2 und 3, **WHEN** eine Regeldaten-Version Region 3 entfernt und Region 7 mit zwei Häfen ergänzt, **THEN** bleibt die Kennung 3 im Abschnitt `investitionen` und in P, zählt aber nicht in n; der nächste Regionspreis ist 10 800 000 statt 19 440 000. Region 7 ist für alle Besitzer nicht erschlossen und zu diesem Preis kaufbar.

**Kai, Schiff, Klasse (Regeln 12 bis 14)**

- **AC-20** (Logic) **GIVEN** Hafen 3 mit 1 Kai von Besitzer 1, ohne eigene Linie dort, Region 2 erschlossen, `kasse` 10 000 000, **WHEN** `kai_kaufen(3, 3)` gegeben wird, **THEN** zahlt er 6 000 000, hat 3 Kais, und `kasse` ist 4 000 000. Danach lauten `(3, 3)`, `(3, 2)` und `(3, 0)` `kein_rueckbau`, `(3, 5)` lautet `kais_ungueltig`. `(3, 4)` lautet bei `kasse` 2 999 999 `kasse_reicht_nicht`; bei 3 000 000 wird es angenommen, `kasse` ist danach 0. Senkt eine Regeldaten-Version `kais_max` auf 3, bleiben die 4 Kais, und `(3, 5)` lautet `kais_ungueltig`.
- **AC-21** (Logic) **GIVEN** `kasse` 24 000 000, **WHEN** `schiff_kaufen(1, H)` angenommen ist, **THEN** liegt ein H unzugeteilt (Linie 0) an Hafen 1, seine `quelle` liegt in Bereich 0, die Kaufzeile ist 24 000 000, die Kaufmarke ist (H, Kaufsekunde), `kasse` ist 0. Das Kommando ruft weder `schiffszahl_setzen` noch eine Zuteilung.

**Startzustand (Regel 15)**

- **AC-22** (Logic; Heimathafen aus Reederei-Identität; Besitzer 2 erfüllt durch KI-Reederei AC-4) **GIVEN** `IN-Welt` und `IN0`, **WHEN** eine neue Welt bei +0 entsteht, **THEN** hat Besitzer 1 Region 1 erschlossen, die Linie [1, 2] auf Stufe 0 (86 400 s) mit `quelle` 12 582 912 und danach genau einen K an Hafen 1 mit `quelle` 12 582 913, der ihr zugeteilt ist, und `kasse` 10 000 000 ohne Kaufzeile. Besitzer 2 hat Region 3, die Linie [5, 6] und einen K an Hafen 5. Beide Startschiffe sind im Zustand Fährt mit `t_start` +0, `t_ankunft` = `reise_s` des ersten Abschnitts und ohne Ladung (`startladung_teu` 0; mit Ladung AC-38); `letzte_abfahrt` und `letzte_gefahren` der Richtung `hin` sind +0, die der Richtung `zurueck` −1. Keine Eingriffs-ID ist verbraucht, E ist 0, das Stilmaß ist 0 und „zu klein“. Liefert Reederei-Identität keinen Heimathafen, gilt für Besitzer 1 Hafen 1.
- **AC-23** (Logic) **GIVEN** `IN-Gleich`, `IN-Gleich-90` beziehungsweise `IN-Solo`, **WHEN** der Startzustand von Besitzer 1 entsteht, **THEN** ist die Startlinie [1, 2], [1, 3] beziehungsweise nicht vorhanden. Im letzten Fall liegt der K unzugeteilt an Hafen 1 und ohne Ladung, auch mit `IN0-Start`, `vorlauf_s` ist 0, und E ist 0.

**Stilmaß, Zustand und Lesesicht (Regeln 16 bis 19)**

- **AC-24** (Logic) **GIVEN** Szenario `IN` zweimal, einmal mit `IN0` und einmal mit `stil_min_linien` 1, `stil_min_haefen` 2, `stil_direkt_max_pm` 0 und `stil_hub_min_pm` 1, **WHEN** beide 7 Tage laufen, **THEN** sind P, Log, Hauptbuch und alle Abschnitte bitgleich; nur das gelesene Etikett unterscheidet sich. Der Abschnitt `investitionen` enthält kein Stilmaß. 1000 Lesungen des Stilmaßes lassen P und E unverändert.
- **AC-25** (Logic) **GIVEN** zwei Zustände, in denen Besitzer 1 die Regionen 3 und 2 beziehungsweise 2 und 3 erschlossen hat, **WHEN** gespeichert wird, **THEN** sind Abschnitt `investitionen` (Version 1) und P bitgleich: je Besitzer eine aufsteigende Liste der Regionskennungen. Kais, Schiffe und Linien stehen nicht darin. Erschließt Besitzer 1 zusätzlich Region 4, unterscheidet sich P. Speichern und Laden ergibt denselben Abschnitt.
- **AC-26** (Logic) **GIVEN** den Startzustand und `kasse` 10 000 000, **WHEN** die Lesesicht von Besitzer 1 gelesen wird, **THEN** zeigt sie Regionen [1]; `erschlossen(1)` und `erschlossen(2)` wahr, `erschlossen(3)` falsch; Preise K 7 200 000, H 24 000 000, Linie 2 000 000, ein zusätzlicher Kai 3 000 000 je Hafen, nächste Region 6 000 000; gedeckt K ja, H nein, Linie ja, Kai ja, Region ja; Stilmaß 0, „zu klein“. Bei `kasse` 2 999 999 ist nur die Linie gedeckt. Sind alle Regionen erschlossen, zeigt „nächste Region“ „keine“. 1000 Lesungen lassen P, E und Log unverändert.

- **AC-38** (Logic, Regel 15; Entscheidung des Nutzers 2026-12-24, neuer Einstieg) **GIVEN** `IN-Welt` und `IN0-Start`, **WHEN** eine neue Welt bei +0 entsteht, **THEN** hat jedes Startschiff genau einen Posten über 120 TEU mit dem zweiten Hafen seiner Linie als Ausstieg und ist im Zustand Fährt mit `t_start` +0; `kasse` ist 10 000 000 ohne Hauptbuch-Zeile, keine Eingriffs-ID ist verbraucht, die `quelle`-Werte sind die aus AC-22, und E ist 0.
- **AC-39** (Integration, Formel `vorlauf_s`; Entscheidung des Nutzers 2026-12-24, neuer Einstieg) **GIVEN** den echten Kern mit `IN0-Start`, `aufkommen` 0 und Heimathafen Hamburg, **WHEN** eine Welt zu `t_gruendung` entsteht und der Kern Live meldet, **THEN** ist `vorlauf_s` 9 750, das Startschiff von Besitzer 1 Am Kai an Hafen 2 mit `t_start` = `t_g` und `t_ankunft` = `t_gruendung`, und es gilt:

| `t_gruendung` (Weltzeit) | `kasse` | Erlöse der laufenden Periode | Hauptbuch, Erlöse gesamt |
| ---- | ---- | ---- | ---- |
| 21:38:00 | 10 000 000 | 630 000 | 630 000 |
| 06:20:00 | 9 920 833 | 630 000 | 630 000 |
| 06:00:00 | 10 539 722 | 0 | 630 000 |

**Ablehnungsgründe**

- **AC-27** (Logic) **GIVEN** den Startzustand mit den echten Teilprüfungen der Zielsysteme und `kasse` 10 000 000, wo die Tabelle nichts anderes nennt, **WHEN** das Kommando beziehungsweise die Vorprüfung läuft, **THEN** gilt die Ergebnisspalte. Jede Ablehnung lässt Log, P, E, Kasse und Zähler unverändert. `kais_unveraendert` (durch `kein_rueckbau` verdeckt), `betrag_ungueltig` und `kein_konto` sind über diese Kommandos unerreichbar.

| Kommando | Lage | Ergebnis |
| ---- | ---- | ---- |
| `schiff_kaufen` | Hafen 99, K, `kasse` 0 | `hafen_unbekannt` |
| `schiff_kaufen` | Hafen 1, Klasse 99 | `klasse_unbekannt` |
| `schiff_kaufen` | 150 Schiffe, `kasse` 0 | `flotte_max` |
| `schiff_kaufen` | Hafen 1, H, `kasse` 23 999 999 | `kasse_reicht_nicht` |
| `linie_kaufen` | [1] beziehungsweise [1, 2, 3, 4, 5] | `haefen_zahl` |
| `linie_kaufen` | [1, 99] | `hafen_unbekannt` |
| `linie_kaufen` | [2, 1], `kasse` 0 | `linie_doppelt` |
| `linie_kaufen` | 12 aktive Linien, neue Folge, `kasse` 0 | `linien_max` |
| `linie_kaufen` | [1, 2, 3], Stufe 4 | `takt_ungueltig` |
| `linie_kaufen` | [1, 3] bei erschlossener Region 2, `kasse` 1 999 999 | `kasse_reicht_nicht` |
| `linie_kaufen` | [1, 3] bei erschlossener Region 2, Kaufpreis 1 999 999 statt 2 000 000, `kasse` 0 | `preis_abweichend` |
| `kai_kaufen` | (99, 2), `kasse` 0 | `hafen_unbekannt` |
| `kai_kaufen` | (1, 1) bei 1 Kai, `kasse` 0 | `kein_rueckbau` |
| `kai_kaufen` | (1, 5) | `kais_ungueltig` |
| `kai_kaufen` | (1, 2), `kasse` 2 999 999 | `kasse_reicht_nicht` |
| `kai_kaufen` | (1, 2), Kaufpreis 2 999 999 statt 3 000 000, `kasse` 0 | `preis_abweichend` |
| `region_erschliessen` | 99, `kasse` 0 | `region_unbekannt` |
| `region_erschliessen` | 1, `kasse` 0 | `region_erschlossen` |
| `region_erschliessen` | 2, `kasse` 5 999 999 | `kasse_reicht_nicht` |
| `linie_aufloesen` | unbekannte Linie | `linie_unbekannt` (Liniennetz) |
| `kauf_vorpruefen`, kein Kommando | `linie_kaufen` [1, 3]; `schiff_kaufen` Hafen 3; `kai_kaufen` (3, 2); Region 2 nicht erschlossen | `hafen_nicht_erschlossen` |

Wo die Tabelle keinen Kaufpreis nennt, tragen die Nutzdaten den aktuellen Preis. Die beiden Zeilen mit `preis_abweichend` und `kasse` 0 zeigen, dass dieser Grund vor `kasse_reicht_nicht` geprüft wird.

**Integration**

- **AC-28** (Integration) **GIVEN** das echte Wirtschaft und Abrechnung und das echte Schiffe und Reisen, den Startzustand von Besitzer 1 bei +0 und `aufkommen` 0, **WHEN** er bei +32 400 `schiff_kaufen(1, K)` gibt, **THEN** ist `kasse` nach dem Stichtag +21 600 9 800 000 und nach dem Kauf 2 600 000, mit der Kaufmarke (K, +32 400). Der Stichtag +64 800 liest n_K = 2 und bucht `betrieb` 400 000 + 300 000 = 700 000; danach ist `kasse` 1 900 000. E bleibt 0. Dieses Kriterium ersetzt in Wirtschaft AC-45 das `IN-Double`.
- **AC-29** (Integration) **GIVEN** das echte Liniennetz und Takt, **WHEN** `linie_kaufen([1, 3], 0)` nach `region_erschliessen(2)` angenommen ist, **THEN** ist die Linie aktiv, ihre Lage `ohne_schiffe`, und 7 Tage lang entsteht keine Abfahrt. Mit 12 aktiven Linien lautet ein weiterer Kauf `linien_max`, auch bei `kasse` 0. Über einen nicht erschlossenen Hafen lehnt `kauf_vorpruefen` mit `hafen_nicht_erschlossen` ab, und es entsteht kein Kommando; damit ist Liniennetz und Takt AC-40 erfüllt.
- **AC-30** (Integration) **GIVEN** das echte Schiffe und Reisen, **WHEN** `schiff_kaufen(3, H)` nach `region_erschliessen(2)` angenommen ist, **THEN** liegt das Schiff unzugeteilt an Hafen 3 und fährt nicht. Erst ein `schiffszahl_setzen` aus Brennpunkte und Maßnahmen teilt es einer Linie zu. Kein Kaufkommando erzeugt ein `schiffszahl_setzen` im Log.
- **AC-31** (Integration) **GIVEN** das echte Engpass und Grundsätze, Hafen 2 mit 1 Kai, S1 am Kai, S2, S3 und S4 wartend und `kasse` 10 000 000, **WHEN** `kai_kaufen(2, 3)` in t angenommen ist, **THEN** kommen in t `kai_zugewiesen(S2)` und `kai_zugewiesen(S3)`, S4 wartet. Die Lesesicht von Engpass zeigt 3 Kais, `kasse` ist 4 000 000.
- **AC-32** (Integration) **GIVEN** Szenario `IN` ohne KI, **WHEN** ein Kontrollverlauf ohne `linie_kaufen` von +7200 bis +86 400 rechnet, **THEN** ist seine `kasse` um genau 2 000 000 höher als im Hauptverlauf, die Linie [1, 3] fehlt dort, das Schiff aus Tag 2 hat in beiden Verläufen dieselbe `quelle`, und E bleibt unverändert. Ohne `kai_kaufen` von +10 800 ist die Differenz 3 000 000. `region_erschliessen` und `schiff_kaufen` werden in keinem Kontrollverlauf weggelassen.
- **AC-33** (Integration) **GIVEN** `kasse` 6 150 000 bei +0, eine Maßnahme des `MA-Double` mit ID m bei +60 und das `FA-Double`, das nur bei wirksamer Maßnahme 400 TEU 1→2 abliefert (2 100 000), **WHEN** bei +25 200 `region_erschliessen(2)` und bei +28 800 `linie_kaufen([1, 3], 0)` geloggt sind und der Kontrollverlauf ohne m rechnet, **THEN** ist im Hauptverlauf `kasse` nach dem Stichtag 8 050 000 und nach beiden Käufen 50 000. Im Kontrollverlauf ist `kasse` 5 950 000, `region_erschliessen` wird mit `kasse_reicht_nicht` abgelehnt, E bleibt unverändert, und `linie_kaufen` läuft trotzdem: Die Linie [1, 3] entsteht ohne erschlossene Region 2, `kasse` ist 3 950 000.
- **AC-34** (Integration) **GIVEN** Szenario `IN`, **WHEN** es dreimal headless läuft, einmal live, einmal in einem Stück nachgeholt und einmal mit Speichern und Laden an Tag 4, **THEN** sind P, Log und `investitionen` in allen Läufen bitgleich. Das System zieht 0 Zufallswerte, plant 0 Ereignisse, und E ist 0.

**Config**

- **AC-35** (Config) **GIVEN** die ausgelieferten Regeldaten, **WHEN** der Smoke-Check läuft, **THEN** entsprechen die Werte den Startwerten, bestehen alle Prüfungen aus AC-4 einschließlich der Kreuzprüfungen (`region_preis(5)` = 62 985 600 ≤ 10^13; 6 000 000 · 800 ≥ 500; 3 000 000 · 3 ≤ 10^13), `kaufpreis` ist 7 200 000 für K und 24 000 000 für H, `kais_max` ist 4 und `startladung_teu` 120. Ein Verstoß bricht den Bau ab.

**UI** (vorläufig: `/ux-design`)

- **AC-36** (UI) **GIVEN** der Kern in Nachholen beziehungsweise Pausiert, **WHEN** `in-kauf-gesperrt-nachholen.png` und `in-kauf-gesperrt-pausiert.png` entstehen, **THEN** sind alle Kaufknöpfe gesperrt, und ein Tipp erreicht den Kern nicht (Log unverändert).
- **AC-37** (UI) **GIVEN** den Startzustand, **WHEN** „Linie anlegen“ geöffnet ist und `in-haefen-hohl.png` entsteht, **THEN** sind die Häfen 3 bis 12 hohl und nicht wählbar, die Häfen 1 und 2 wählbar. Bei `kasse` 2 999 999 zeigt `in-kasse-deckt-nicht.png` die Käufe K, H, Kai und Region als nicht gedeckt, ohne Zinnober.

## Open Questions

| Frage | Zuständig | Bis wann |
| ---- | ---- | ---- |
| Sind Preise und Regionskurve im Spiel richtig? Der Frühpfad über 14 Tage ist ein Rechenbeispiel, keine Messung. | economy-designer mit Test-Messung | Zeitraffer-Spike, danach `/balance-check` |
| Konzept MVP-Punkt 11 und Kernmechanik 1 sagten „an festen Abrechnungszeitpunkten“. | Nutzer, Nachzug Game Concept | Beantwortet: Nachzug ausgeführt 2026-11-14 („jederzeit aus der Kasse; der Stichtag bringt das Geld“) |
| Das Hauptbuch summiert alle Käufe einer Periode in einer Zeile `kauf`. Braucht Chronik die Kaufarten getrennt? (G-14) | Wirtschaft, Chronik | Nachzug Wirtschaft; spätestens Chronik (Alpha) |
| Fixture-Ordner werden mal mit Bindestrich, mal mit Unterstrich benannt; dieses GDD nutzt `investitionen-und-netzstile/`. (G-18) | qa-lead | `/test-setup` |
| Prognose nennt noch `kais_setzen`, `schiff_anlegen`, `linie_anlegen` als Investitions-Kommandos (Brennpunkte: Nachzug ausgeführt 2026-11-14). | Prognose | Beantwortet: Prognose nennt `schiff_kaufen`, `linie_kaufen`, `kai_kaufen` und `region_erschliessen` (Detailed Design) |
| Darf der Kreditrahmen sich nach Linien, Kais und Regionen richten, oder bleibt er unabhängig davon? | Wirtschaft | Balancing nach dem Spike |
| Sind alle Regionen, Linien und Kais gekauft (Zeitpunkt im Spike messen, Cross-Review D4), fehlt eine Senke. | Fortschritt (Alpha) | Fortschritt-GDD |
| Woher kommt der Heimathafen? | Reederei-Identität | Beantwortet 2026-11-21: Reederei-Identität Regel 6, `spieler_heimathafen` = 1 (Hamburg) |
| Erreicht das Stilmaß in der kleinen MVP-Welt (`stil_min_linien` 4, `stil_min_haefen` 4) überhaupt „Hub“ und „Direkt“ sichtbar getrennt? | Test-Messung | Zeitraffer-Spike |
| Soll eine aktive Linie ohne Schiffe (Lage `ohne_schiffe`) für das Stilmaß zählen? Vorläufig ja: Jede aktive Linie zählt ab dem Kauf. | Liniennetz, Test-Messung | Zeitraffer-Spike |
