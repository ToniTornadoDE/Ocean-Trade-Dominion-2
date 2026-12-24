# Liniennetz und Takt

> **Status**: Approved
> **Author**: Nutzer + Agenten
> **Last Updated**: 2026-12-24 (Regel 8: Lage der zweiten Abfahrt durch den Vorlauf der Gründung; Entscheidung des Nutzers 2026-12-24, neuer Einstieg); zuvor 2026-12-22 (Regel 8: erste Abfahrt der Startlinie bei der Gründung, Entscheidung des Nutzers 2026-12-22); zuvor 2026-12-08 (UX-Nachzüge aus `panels.md` P1 bis P4 und A, `investieren.md` IV1 und IV2, Entscheidungen des Nutzers 2026-12-07 und 2026-12-08); zuvor 2026-12-06 (Folge-Änderungen aus ADR-0001 bis ADR-0008, freigegeben vom Nutzer); zuvor 2026-11-23 (veraltete Vorläufig-Tags bereinigt, Gate-Check Lauf 3); zuvor 2026-11-22 (Warnungen aus dem Cross-Review: W11, W12, A7, A8, A10, I1); zuvor 2026-11-22 (Tag-Liste: Entscheidung bis Kern-ADR offen; Status-Zellen „Designed“ auf Approved; zuvor 2026-11-22 (Statuszellen und Einleitungen; zuvor Nachzug Nachweis: Edge Case Erschließung))
> **Last Verified**: 2026-11-09
> **Implements Pillar**: Säule 1 (Läuft von selbst), Säule 2 (Tiefe in einfacher Hand), Säule 5 (Meine Reederei)

## Summary

Liniennetz und Takt legt fest, welche Häfen eine Reederei verbindet und in welchem Abstand ihre Schiffe an den Wendehäfen abfahren. Der Spieler gibt je Linie eine von vier Taktstufen vor und liest an Ringen, Marken und Schiffsabständen, ob sein Netz läuft. Das System macht Netzstile erkennbar und gibt Maßnahmen an Brennpunkten einen greifbaren Hebel.

> **Quick reference** — Layer: `Core` · Priority: `MVP` · Key deps: `Simulationskern, Weltdaten`

## Overview

Liniennetz und Takt legt fest, welche Häfen eine Reederei regelmäßig verbindet und in welchem Abstand ihre Schiffe dort abfahren. Eine Linie ist eine feste Folge von Häfen aus den Weltdaten und hat genau einen Besitzer. Ihr Takt ist der Soll-Abstand zwischen zwei Abfahrten am selben Hafen: Ein Schiff fährt ab, sobald es bereit ist und der Abstand seit der letzten Abfahrt erreicht ist. Das System hält die Linien als Zustand im Simulationskern, prüft jede Änderung als Kommando und beantwortet für Schiffe und Reisen die Frage, ab wann das nächste Schiff abfahren darf. Feste Abfahrtszeiten gibt es nicht; eine Verspätung kostet deshalb nur ihre eigene Dauer.

Spieler und KI-Reederei ändern Linien über dieselben Kommandos: Neue Linien entstehen aus Investitionen, ein anderer Takt ist eine Maßnahme an einem Brennpunkt. Einzelne Schiffe oder einzelne Abfahrten steuert niemand. Der Spieler liest sein Netz wie ein Fahrplan-Kundiger: Fahren die Schiffe gleichmäßig im Abstand, läuft das Werk. Ohne dieses System gäbe es keine erkennbaren Netzstile (Säule 5) und keine Regel, über die sich ein Engpass lösen lässt (Säule 1).

## Detailed Design

`game-designer` und `systems-designer` nicht konsultiert — Lean-Modus. Vor der Produktion von Hand prüfen.

### Core Rules

**Linie**

1. Eine Linie ist ein Stammobjekt (Simulationskern Regel 16, Stammobjekte) mit `quelle`, `besitzer`, `haefen`, `takt_stufe`, `takt_seit`, `status`, `letzte_abfahrt` und `letzte_gefahren` je Richtung, `abstaende` je Richtung, `zaehler_abfahrt` (der Zähler `abfahrt`). Die Linie speichert keine Eingriffs-ID (ADR-0001 Entscheidung 5).
2. Eine Linie ist ein Pendel über 2 bis `haefen_je_linie_max` Häfen. Sie fährt ihre Hafenfolge bis zum letzten Hafen (`hin`) und über dieselben Häfen zurück (`zurueck`). Erster und letzter Hafen heißen Wendehäfen.
3. Die Häfen einer Linie sind paarweise verschieden. Es gibt keine Wegwahl: Eine Linie läuft genau ihre Folge an, jeder Abschnitt ist die Direktfahrt aus den Weltdaten. Damit ist auch ein gleich langer Umweg kein Sonderfall (Weltdaten, Edge Cases).
4. Mehrere Linien dürfen dieselben Häfen und Hafenpaare nutzen. Dieselbe Hafenfolge darf ein Besitzer nur einmal haben, auch nicht umgekehrt. Je Besitzer gibt es höchstens `linien_max` aktive Linien.
5. Die Hafenfolge ändert sich nach dem Anlegen nie. Eine andere Folge ist eine neue Linie.

**Takt**

6. Jede Linie steht auf genau einer Stufe aus `takt_stufen_s` (Formulas). Es gibt keine freien Werte (Entscheidung des Nutzers, 2026-11-09).
7. Der Takt gilt nur an den Wendehäfen und je Richtung getrennt. An Zwischenhäfen wartet kein Schiff auf den Takt (Entscheidung des Nutzers).
8. Wird ein Schiff an einem Wendehafen bereit, ruft Schiffe und Reisen im selben Ereignis `abfahrt_reservieren(linie, richtung)` auf; `t_bereit` ist die Spielzeit beim Aufruf. Das Ergebnis sind `t_abfahrt` (Formulas) und die Kennung der Abfahrt, und `letzte_abfahrt` wird `t_abfahrt`. Schiffe und Reisen plant die Abfahrt zu dieser Zeit und ruft beim tatsächlichen Ablegen `abfahrt_erfolgt(linie, richtung)` auf; das trägt den Abstand zur vorigen gefahrenen Abfahrt in `abstaende` ein, sofern diese nicht vor `takt_seit` liegt, und setzt danach `letzte_gefahren` auf die Spielzeit (Start −1, `KEINE`). Die Reihenfolge wartender Schiffe folgt aus der Reihenfolge ihrer Ereignisse. Bei der Gründung laufen beide Aufrufe für das Startschiff im Aufbau des Startzustands (Schiffe und Reisen Regel 5): Die erste Abfahrt `hin` der Startlinie liegt in der Gründungssekunde, der Takt zählt ab ihr. Weil die Welt um den Vorlauf vor dem Gründungszeitpunkt entsteht (Investitionen und Netzstile, Formulas `vorlauf_s`), liegt die zweite Abfahrt `hin` aus Sicht des Spielers um `takt_s − vorlauf_s` nach Live, mit den Startwerten 21 h 17 min 30 s (Entscheidung des Nutzers 2026-12-24, neuer Einstieg).
9. Jede Reservierung vergibt die Kennung eines Bewegungsobjekts Abfahrt; `abstaende` misst nur tatsächlich gefahrene Abfahrten (Regel 8; Entscheidung des Nutzers). Die offene Abfahrt liegt bei Schiffe und Reisen, der Zustand `liniennetz` enthält keine Liste offener Abfahrten (Entscheidung des Nutzers).
10. Ein geänderter Takt gilt sofort: Wartende Schiffe werden neu eingeplant (Edge Cases, „Takt ändern“; Entscheidung des Nutzers), spätere Reservierungen nutzen den neuen Abstand. `takt_setzen` leert die Fenster `abstaende` beider Richtungen (Entscheidung des Nutzers) und setzt `takt_seit` auf die Kommandosekunde (Start −1). So zählt ein Abstand, der über den Wechsel spannt, nicht (Entscheidung des Nutzers, 2026-11-09).
11. Eine Linie ohne Schiffe erzeugt keine Abfahrten und keine Strafe. Bleibt der Ist-Abstand über dem Soll, ist das nur eine Lage, die Brennpunkte lesen (Säule 4).
12. Ein Schiff, das fertig abgefertigt auf seine reservierte Abfahrt wartet, wartet auf Reede und belegt keinen Kai (Entscheidung des Nutzers; Vorgabe an Schiffe und Reisen sowie Engpass und Grundsätze). Der Takt erzeugt so keinen künstlichen Stau.
13. Wird eine Linie aufgelöst, beenden ihre Schiffe die laufende Reise und sind danach unzugeteilt (Entscheidung des Nutzers; Vorgabe an Schiffe und Reisen). Warten auf Reede ist keine laufende Reise.
14. Verlässt ein Schiff die Linie, während es auf Reede wartet, ohne dass die Linie aufgelöst wird, ruft Schiffe und Reisen im selben Schritt `abfahrt_storniert(linie, richtung, n)` auf (Edge Cases, „Reservieren“; Entscheidung des Nutzers). Die Kennung der stornierten Abfahrt wird nicht wiederverwendet.

**Kommandos** (Regeln 11 bis 14, Kommandos)

| Kommando | Nutzdaten | Wirkung | Ablehnungsgründe |
| ---- | ---- | ---- | ---- |
| `linie_anlegen` (Teilprüfung von `linie_kaufen`) | Hafenfolge, Stufe, von der Prüfung vorgemerkte `quelle` | neue aktive Linie, Bereich nach Regel 16; meldet `linie_angelegt` an Fracht und Nachfrage | `haefen_zahl`, `hafen_unbekannt`, `hafen_doppelt`, `linie_doppelt`, `linien_max`, `takt_ungueltig` |
| `takt_setzen` | Linie, Stufe | neue Stufe; die Eingriffs-ID steht nur im Kommando, im Log und im Nachweis-Eintrag (ADR-0001 Entscheidung 5) | `linie_unbekannt`, `nicht_besitzer`, `linie_aufgeloest`, `takt_ungueltig`, `takt_unveraendert` |
| `linie_aufloesen` | Linie | Status Aufgelöst, meldet es an Schiffe und Reisen und an Fracht und Nachfrage | `linie_unbekannt`, `nicht_besitzer`, `linie_aufgeloest` |

Die Prüfung liest nur Zustand und Weltdaten (`hat_kennung`). Bei mehreren Fehlern gilt der Grund, der in der Tabelle zuerst steht. Kosten und Erlaubnis entscheidet das auslösende System: `linie_anlegen` ist kein eigenes Kommando, sondern Teil von `linie_kaufen` mit `linie_preis`; `linie_aufloesen` bleibt Kommando, kostenlos und mit Eingriffs-ID; `takt_setzen` gehört Brennpunkte und Maßnahmen (Investitionen und Netzstile Regeln 3 und 9, Nachzug 2026-11-14). Die Prüfung ist ohne Wirkung; der Kern ruft sie auch über `kommando_pruefen` auf (Nachzug 2026-11-13). „Erschlossen“ prüft Investitionen und Netzstile vor dem Kommando mit dem Grund `hafen_nicht_erschlossen` (Entscheidung des Nutzers); Spieler und KI nutzen denselben Weg. Spieler und KI-Reederei nutzen dieselben Kommandos (Regel 12). KI-Kommandos werden direkt nach der Prüfung angenommen und wirken erst am Ende der Sekunde (Regeln 11 und 13). Darum gibt die KI-Reederei je Besitzer und Sekunde höchstens ein Kaufkommando, also höchstens ein `linie_kaufen` (Entscheidung des Nutzers, 2026-11-09; Investitionen und Netzstile Regel 1); sonst würden zwei Kommandos `linien_max` und `linie_doppelt` gegen denselben Zustand prüfen.

### States and Transitions

| Zustand | Bedeutung | Reservieren | Kommandos | Übergang |
| ---- | ---- | ---- | ---- | ---- |
| Aktiv | Linie läuft | ja | `takt_setzen`, `linie_aufloesen` | → Aufgelöst durch `linie_aufloesen` |
| Aufgelöst | Endzustand; bleibt für Nachweis und Chronik erhalten, Kennung wird nie wiederverwendet, Lage ist `KEINE` | nein, Aufruf gilt als Fehler | keine | keiner |

Die **Lage** ist kein Zustand, sondern wird gelesen: `ohne_schiffe`, `wird_gemessen`, `im_takt`, `hinkt`, `unterbesetzt` (Formulas).

### Interactions with Other Systems

Alle MVP-Systeme dieser Tabelle sind Approved (Stand 2026-11-23).

| System | Liest oder ruft | Bekommt | Besitzer der Schnittstelle |
| ---- | ---- | ---- | ---- |
| Simulationskern | Vertrag unten | Zustandsschlüssel, Kommandoprüfung | Kern |
| Weltdaten | `hat_kennung`, Häfen, Distanzen | | Weltdaten |
| Schiffe und Reisen | ruft `abfahrt_reservieren`, `abfahrt_erfolgt`, beim Taktwechsel `abfahrten_neu` und beim Abgang eines wartenden Schiffs `abfahrt_storniert` (Dependencies); stellt `schiffe_zugeteilt` als Eingabe für `lage` bereit; führt die Zuteilung Schiff zu Linie selbst und verwirft alte Abfahrtsereignisse über eine Planungsnummer | Hafenfolge, Abfahrtszeit, neue Abfahrtszeiten beim Taktwechsel, Meldungen `takt_geaendert` und `linie_aufgeloest` | Liniennetz (Aufrufe), Schiffe (Zuteilung, Planungsnummer) |
| Fracht und Nachfrage | liest aktive Linien je Besitzer mit Hafenfolge, erhält `linie_angelegt` und `linie_aufgeloest`; besitzt den Wegplan beim Umladen | Lesesicht, Signale | Liniennetz |
| Engpass und Grundsätze | liest `takt_h` (Grundsatz `dichter_takt`) | Lesesicht | Liniennetz |
| Brennpunkte und Maßnahmen | gibt `takt_setzen`, liest Lage | Ablehnungsgrund | Liniennetz |
| Investitionen und Netzstile | ruft `linie_anlegen` als Teil von `linie_kaufen`, legt Kosten und ID von `linie_aufloesen` fest; prüft „erschlossen“ vor dem Kommando | Ablehnungsgrund | Liniennetz (Kommando), Investitionen (Erschließung) |
| KI-Reederei | dieselben Kommandos, Lesesicht | Ablehnungsgrund | Kern, Liniennetz |
| Karte und Netzdarstellung, Entscheidungs-Oberfläche | Lesesicht | | Liniennetz |

#### Vertrag mit dem Simulationskern

Der Kern ist Approved (Stand 2026-11-22).

| Vertragspunkt | Festlegung |
| ---- | ---- |
| Ereignisarten, Phasen (Regel 5) | Keine eigenen. Das System läuft in Kommandos (Phase 255) und in Aufrufen aus Ereignissen von Schiffe und Reisen |
| Zufallsindizes (Regel 9) | Keine Ziehungen, keine Indizes |
| `skala` | Alle Zeiten in Sekunden mit `skala` 1, kein Festkomma |
| Stammobjekte (Regel 16) | Linie, Besitzer 0 bis 255. Bereich 0 aus Spielerkommandos, Bereich 1 aus KI-Kommandos und Startzustand |
| Bewegungsobjekte, Eltern-Quelle | Abfahrt: Kennung aus `quelle` der Linie und Zähler `abfahrt` |
| Eingriffs-IDs (Regel 15) | Die Linie speichert keine Eingriffs-ID. Die IDs von `linie_kaufen`, `takt_setzen` und `linie_aufloesen` stehen nur im Kommando, im Log und im Nachweis-Eintrag (ADR-0001 Entscheidung 5). |
| Zustandsschlüssel (Regel 26) | `liniennetz`, Version 1, Linien aufsteigend nach `quelle`, Felder in der Reihenfolge von Regel 1 |
| Fork (Regel 25) | Der gesamte Zustand liegt unter dem Schlüssel; es gibt nichts außerhalb |
| Regeldaten | `takt_stufen_s`, `haefen_je_linie_max`, `linien_max`, Fensterlänge von `abstaende`: Klasse A |
| Lesesicht für die UI (Dependencies) | Je Linie `quelle`, `besitzer`, `haefen`, `status`, `takt_h`, `abfahrten_je_tag`, `ist_abstand_h` je Richtung, `lage`, `lage_grund`, `frei_ab` je Richtung mit `frei_ab = max(t_jetzt, letzte_abfahrt + takt_s)`, bei `KEINE` `t_jetzt`, `schiffe_bedarf` (Wert der aktuellen Stufe), `schiffe_bedarf_je_stufe` (vier Werte in der Reihenfolge von `takt_stufen_s`). `_h`-Felder sind `rund_div(s, 3600)`, `KEINE` bleibt `KEINE`. Für eine noch nicht angelegte Hafenfolge liefert `bedarf_vorschau(haefen)` dieselben vier Werte. Je Hafen: Linien, die ihn anlaufen. Schiffszahl kommt aus der Lesesicht von Schiffe und Reisen |

Bedeutung von Taktring und Stundenmarke legt Visual/Audio Requirements fest.

## Formulas

Formeln von `systems-designer` vorgeschlagen, Bedarfs- und Budgetzahlen nachgerechnet, nichts gemessen. Alle Zeiten in Sekunden mit `skala` 1. `KEINE` ist der Wert −1; die Spielzeit ist nie negativ (Simulationskern Regel 1).

The t_abfahrt formula is defined as:

`t_abfahrt = t_bereit`, wenn `letzte_abfahrt = KEINE`; sonst `max(t_bereit, letzte_abfahrt + takt_s)`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| t_bereit | int | 0 bis 2^33−1 | calculated | Spielzeit, zu der das Schiff am Wendehafen fertig ist (Schiffe und Reisen) |
| letzte_abfahrt | int | −1 oder 0 bis 2^33−1 | calculated | Je Linie und Richtung, darf in der Zukunft liegen, Start −1 |
| takt_s | int | 86400, 43200, 28800, 21600 | data file | `takt_stufen_s`, Klasse A; jede Stufe muss 86400 ohne Rest teilen |

**Output Range:** Nie kleiner als `t_bereit`. Zwei Reservierungen liegen mindestens `takt_s` auseinander. Die Wartezeit auf Reede ist `t_abfahrt − t_bereit`. Ist `t_abfahrt` gleich der laufenden Zeit, muss Schiffe und Reisen das Abfahrtsereignis mit größerem Schlüssel planen (Simulationskern Regel 5).
**Example:** `takt_s` 21600, `t_bereit` 1794090000, `letzte_abfahrt` 1794100000 ergibt 1794121600, also 31600 s Reede. Mit `t_bereit` 1794130000 ergibt sich 1794130000.

The ist_abstand formula is defined as:

`abstand = t_jetzt − letzte_gefahren_vorher` bei `abfahrt_erfolgt`, nur mit Vorgänger und `letzte_gefahren_vorher ≥ takt_seit`; `ist_abstand_s = rund_div(summe, anzahl)` für `anzahl ≥ 1`, sonst `KEINE`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| abstaende | int[] | 0 bis N Einträge | calculated | Fenster je Richtung, der älteste Wert fällt heraus; `takt_setzen` leert beide Fenster |
| N | int | 4 bis 8, Start 6 | data file | `abstaende_fenster`, Klasse A |
| takt_seit | int | −1 oder 0 bis 2^33−1 | calculated | Sekunde des letzten `takt_setzen`, je Linie, Start −1 |
| summe | int | 0 bis N · (2^33−1) | calculated | Summe des Fensters |
| anzahl | int | 0 bis N | calculated | Länge des Fensters |

**Output Range:** `KEINE` oder mindestens `takt_s`. Abstände unter dem Soll gibt es nicht, weil `takt_setzen` das Fenster leert; Ausnahmen sind ein Regeldaten-Wechsel auf eine längere Stufe (Edge Cases) und eine vom Kern in die nächste Sekunde verschobene Abfahrt (Simulationskern Regel 5). Der Wert dient nur der Anzeige.
**Example:** `takt_s` 21600, Fenster 21600, 21600, 43200, 21600, 21600, 21600: Summe 151200, Ergebnis 25200 s (7 h).

The lage formula is defined as:

`zu_langsam` gilt, wenn für eine Richtung gilt: (`anzahl = N` und `summe · 1000 > anzahl · takt_s · (1000 + lage_schwelle_pm)`) oder (`anzahl ≥ 1` und `min(abstaende) · 1000 > takt_s · (1000 + lage_schwelle_pm)`) oder (`letzte_abfahrt ≠ KEINE` und `t_jetzt − letzte_abfahrt > 2 · takt_s`)

`lage = ohne_schiffe`, wenn `schiffe_zugeteilt = 0`; sonst bei `zu_langsam` `unterbesetzt`, wenn `takt_s` die längste Stufe aus `takt_stufen_s` ist, andernfalls `hinkt`; sonst `wird_gemessen`, wenn für eine Richtung `anzahl < N` gilt; sonst `im_takt`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| schiffe_zugeteilt | int | 0 bis Flotte | calculated | Eingabe an `lage` aus der Lesesicht von Schiffe und Reisen, vorläufig; Liniennetz hält sie nicht im Zustand |
| lage_schwelle_pm | int | max(200, ⌈1000/N⌉) bis 400, Start 250 | data file | Klasse A |
| t_jetzt | int | 0 bis 2^33−1 | calculated | Spielzeit beim Lesen |

**Output Range:** Fünf Werte. Keine Division, das größte Produkt ist `summe · 1000` mit höchstens rund 5,2 · 10^13, 64 Bit reichen. Eine einzelne ausgefallene Abfahrt (1,17 × Soll) bleibt `im_takt`. `unterbesetzt` sagt, dass der Takt nicht mehr helfen kann, nur mehr Schiffe; `wird_gemessen` sagt, dass das Fenster noch kein Urteil erlaubt (Entscheidungen des Nutzers). Die zweite Bedingung erkennt Stillstand (Entscheidung des Nutzers); ohne sie bliebe eine Linie mit festsitzenden Schiffen `im_takt`, weil keine Reservierung mehr kommt. Die mittlere Bedingung ist das Frühurteil (Entscheidung des Nutzers, 2026-11-09): Liegen alle bisher gemessenen Abstände einer Richtung über der Schwelle, gilt die Linie schon vor dem vollen Fenster als zu langsam. Ohne sie fiele die Lage bei wenigen Schiffen nach jeder Abfahrt auf `wird_gemessen` zurück. Ein normaler Abstand im Fenster hebt das Frühurteil auf. `lage_grund` ist bei `hinkt` und `unterbesetzt` `abstaende`, wenn die Fenster- oder die Frühurteil-Bedingung einer Richtung gilt, sonst `stillstand`; bei allen anderen Lagen ist er `KEINE`.
**Example:** `takt_s` 21600, Fenster oben, beide Richtungen voll: 151 200 000 gegen 162 000 000, also `im_takt`. Zwei ausgefallene Abfahrten: 172 800 000, also `hinkt`. Dieselben Verhältnisse auf der längsten Stufe ergeben `unterbesetzt`, ein Fenster mit 5 Einträgen ergibt `wird_gemessen`, solange einer davon höchstens bei der Schwelle von 27000 s liegt. Ein Eintrag 27001 als einziger ergibt `hinkt`.

The abfahrten_je_tag formula is defined as:

`abfahrten_je_tag = 86400 / takt_s`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| takt_s | int | 86400, 43200, 28800, 21600 | data file | Stufe |

**Output Range:** 1, 2, 3 oder 4, je Richtung.
**Example:** 8 h ergibt 3.

The schiffe_bedarf formula is defined as:

`umlauf_s = 2 · Σ reise_s + 2 · (haefen − 1) · halt_s`; `schiffe_bedarf = max(1, (umlauf_s + takt_s − 1) / takt_s)`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| reise_s | int | je Abschnitt, 720 bis 1 200 000 | calculated | `rund_div(distanz · 360 · zeit_faktor_pm, geschwindigkeit)` mit `zeit_faktor_pm` 500 und der `geschwindigkeit` der Bezugsklasse; Formel und Werte gehören Schiffe und Reisen |
| haefen | int | 2 bis 4 | calculated | Häfen der Linie |
| halt_s | int | Küstenfrachter 1920, Hochseefrachter 3000 | calculated | `halt_s` der Bezugsklasse, Formel in Schiffe und Reisen |

**Bezugsklasse** (Schiffe und Reisen): Es gilt die Klasse mit den meisten zugeteilten Schiffen der Linie, bei Gleichstand die mit der kleineren `geschwindigkeit`. Hat die Linie keine Schiffe oder gibt es sie noch nicht, gilt der Küstenfrachter. Dieselbe Klasse gilt für die Stundenmarken.

**Output Range:** 1 bis 29 mit den Weltdaten des MVP: 11 bei der längsten Beispielstrecke der Tabelle, 29 im ungünstigsten Zickzack über 4 Häfen (3 Abschnitte je 670 sm, Küstenfrachter, 6 h). Reine Planungsgröße für die Anzeige, kein Zustand und nicht Teil der `lage`. `schiffe_bedarf` rundet auf, `lage` toleriert `lage_schwelle_pm`: „Bedarf 2, 1 Schiff, `im_takt`“ ist möglich und gewollt, der Bedarf nennt die Schiffszahl für den genauen Takt.
**Example:** 670 sm, Hochseefrachter: `reise_s` 67000, `umlauf_s` 140000, bei 6 h 7 Schiffe.

| Strecke, Klasse | `umlauf_s` | 24 h | 12 h | 8 h | 6 h |
| ---- | ---- | ---- | ---- | ---- | ---- |
| 65 sm, Küstenfrachter | 23 340 | 1 | 1 | 1 | 2 |
| 65 sm, Hochseefrachter | 19 000 | 1 | 1 | 1 | 1 |
| 670 sm, Küstenfrachter | 204 840 | 3 | 5 | 8 | 10 |
| 670 sm, Hochseefrachter | 140 000 | 2 | 4 | 5 | 7 |
| 4 Häfen, 740 sm gesamt, Küstenfrachter | 233 520 | 3 | 6 | 9 | 11 |
| 4 Häfen, 740 sm gesamt, Hochseefrachter | 166 000 | 2 | 4 | 6 | 8 |

The abfahrten_pro_tag_netz formula is defined as:

`abfahrten_pro_tag_netz = Σ 2 · (86400 / takt_s) · (haefen − 1)`; `anteil_pm = rund_div(abfahrten_pro_tag_netz · e_etappe · 1000, ereignisse_pro_tag)`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| e_etappe | int | 3 | data file | Ereignisse je Abschnittsfahrt (Abfahrt, Ankunft, Liegezeitende), gehört Schiffe und Reisen |
| ereignisse_pro_tag | int | Platzhalter 26 000 | calculated | Simulationskern |

**Output Range:** Obergrenze, gilt nur bei voller Besetzung. Klasse B, nur Planung, nicht im Zustand.
**Example:** 24 Linien mit 4 Häfen und 6 h: 576 Abfahrten, 1728 Ereignisse, 66 ‰.

**Regeldaten (Klasse A).** `haefen_je_linie_max` ist 4 (sicher 2 bis 5). `linien_max` ist 12 je Besitzer (sicher 6 bis 20; zu hoch wird das Netz unlesbar, zu niedrig ist kein Hub möglich).

**Zusammenhänge.** Bei zu wenig Schiffen ist `takt_s` wirkungslos, der Umlauf bestimmt den Abstand. `lage_schwelle_pm` und `N` hängen zusammen: Die Schwelle muss mindestens 1000/N betragen. Bei 24 h dauert es mindestens 6 Tage, bis das Fenster voll ist; das Frühurteil kann schon ab dem ersten Abstand urteilen.

## Edge Cases

`systems-designer` nicht konsultiert — Lean-Modus. Vor der Produktion von Hand prüfen.

**Reservieren**

- **If zwei Schiffe in derselben Spielsekunde bereit werden**: Es gilt die Ereignisreihenfolge des Kerns (Regel 5). Das erste erhält `t_bereit`, das zweite den Abstand dahinter.
- **If mehr Schiffe zugeteilt sind, als der Takt braucht**: Reservierungen reichen beliebig weit in die Zukunft, die Wartezeit wächst mit der Zahl wartender Schiffe. Es gibt keinen Deckel; die Wartezeit steht in der Lesesicht `frei_ab`, Brennpunkte können sie melden.
- **If `abfahrt_reservieren` für eine unbekannte oder aufgelöste Linie aufgerufen wird**: Das Ergebnis ist `t_bereit`, es entsteht keine Abfahrt, der Zustand bleibt, der Fehlerzähler steigt um 1. Im Normalbetrieb kommt das nicht vor. `abfahrt_erfolgt` verhält sich ebenso: Nichts ändert sich, der Fehlerzähler steigt um 1. `abfahrten_neu` und `abfahrt_storniert` liefern für eine unbekannte oder aufgelöste Linie eine leere Liste; der Zustand bleibt, der Fehlerzähler steigt um 1.
- **If der Zähler `abfahrt` erschöpft ist**: Es gilt der Fall des Kerns: keine Abfahrt, Fehlerzähler plus 1. Das Ergebnis ist `t_bereit`, `letzte_abfahrt` bleibt. Bei 2^32 Abfahrten je Linie praktisch unerreichbar.
- **If ein Schiff die Linie verlässt, während es auf Reede wartet**: Schiffe und Reisen ruft `abfahrt_storniert(linie, richtung, n)` mit der Zahl der verbleibenden Wartenden auf. Liniennetz gibt `n` Zeiten in Reservierungsreihenfolge zurück: die erste ab `max(Sekunde des Aufrufs + 1, letzte_gefahren + takt_s)`, bei `letzte_gefahren = KEINE` ab `Sekunde des Aufrufs + 1`, jede weitere `takt_s` dahinter. `letzte_abfahrt` wird die letzte neue Zeit, bei `n = 0` wird sie `letzte_gefahren`. Der Aufruf schreibt nicht in `abstaende`, Schiffe und Reisen erhöht danach die Planungsnummer. Das Auflösen einer Linie regelt „Auflösen“.
- **If eine Linie Schiffe beider Klassen hat**: Das ist erlaubt. Der Takt gilt nur an den Wendehäfen, unterwegs dürfen Schiffe enger zusammenlaufen.

**Takt ändern**

- **If `takt_setzen` eintrifft und Schiffe auf Reede warten**: Schiffe und Reisen nennt je Richtung die Zahl wartender Schiffe `n`. Liniennetz gibt `n` Zeiten in der Reihenfolge der Reservierungen zurück: das erste ab `max(Kommandosekunde + 1, letzte_gefahren + takt_s)`, bei `letzte_gefahren = KEINE` ab `Kommandosekunde + 1`, jedes weitere `takt_s` dahinter. Schiffe und Reisen behält die Kennung der Abfahrt. `letzte_abfahrt` wird die letzte neue Zeit, bei `n = 0` bleibt sie. `abfahrten_neu` schreibt nicht in `abstaende`. Die alten Abfahrtsereignisse verfallen über eine Planungsnummer von Schiffe und Reisen. Das gilt beim Verdichten und beim Strecken.
- **If `takt_setzen` und eine Reservierung in dieselbe Sekunde fallen**: Die Reservierung läuft zuerst, das Kommando wirkt als Letztes der Sekunde (Regel 13).
- **If ein Fenster nach `takt_setzen` leer ist**: Bis N neue Abstände vorliegen, lautet die Lage `wird_gemessen`; nur das Frühurteil und die Stillstandsbedingung melden früher `hinkt` oder `unterbesetzt`.
- **If der erste Abstand nach `takt_setzen` über den Wechsel spannt**: Er kommt nicht ins Fenster, weil die vorige Abfahrt vor `takt_seit` liegt. Liegt sie genau in der Kommandosekunde, zählt der Abstand; das Kommando wirkt als Letztes der Sekunde.
- **If eine Linie auf einer Stufe steht, die ihre Schiffe nicht erreichen**: Die Stufe bleibt gültig, die Linie kann `hinkt` werden, sobald die Schwelle überschritten ist, auf der längsten Stufe `unterbesetzt`. Das Kommando wird nicht abgelehnt, weil die Schiffszahl sich ändern kann.
- **If eine Maßnahme länger wirkt als das Nachweis-Fenster**: `fenster_max_s` ist 48 h, der Umlauf langer Linien 39 bis 65 h, im Zickzack bis 171 h. Der Nachweis zeigt nur die Wirkung innerhalb des Fensters, spätere Wirkung fehlt im Ergebnis (Simulationskern Regel 19).

**Abwesenheit, Pausen**

- **If eine Linie lange ohne Schiffe war und wieder Schiffe bekommt**: Der große Abstand kommt ins Fenster. Ist das Fenster voll und die Schwelle überschritten, bleibt die Linie `hinkt`, auf der längsten Stufe `unterbesetzt`, bis er herausgefallen ist, also höchstens N Abfahrten lang. Ist er bisher der einzige Eintrag, meldet das Frühurteil dasselbe, bis ein normaler Abstand hinzukommt. Das ist gewollt, die Linie war wirklich nicht im Takt.
- **If alle Schiffe einer Linie festsitzen**: Es kommt keine Reservierung, nach mehr als `2 · takt_s` gilt `hinkt`, auf der längsten Stufe `unterbesetzt` (Stillstand).
- **If `letzte_abfahrt` in der Zukunft liegt**: `t_jetzt − letzte_abfahrt` ist negativ, Stillstand greift nicht.
- **If Zeit nachgeholt wird**: Es gelten dieselben Regeln wie live (Simulationskern Regel 20). Keine Reservierung hängt von der Anwesenheit ab.

**Auflösen**

- **If eine Linie aufgelöst wird, während Schiffe auf Reede warten**: Ihre Abfahrten verfallen, die Schiffe sind sofort unzugeteilt.
- **If eine Linie aufgelöst wird, während ein Schiff unterwegs ist**: Das Schiff beendet die laufende Reise. Wo sie endet, regelt Schiffe und Reisen (vorläufig).

**Kommandos und Spielstand**

- **If die umgekehrte Hafenfolge einer aktiven eigenen Linie angelegt wird**: Ablehnung `linie_doppelt`. Aufgelöste Linien zählen nicht; dieselbe Folge darf neu entstehen, mit neuer Kennung.
- **If in einem Kontrollverlauf `linie_kaufen` fehlt und danach `takt_setzen` kommt**: Das Kommando wird dort mit `linie_unbekannt` abgelehnt, der Fehlerzähler bleibt unverändert (Simulationskern, Edge Cases).
- **If eine Regeldaten-Version `takt_stufen_s` ändert**: Gespeichert ist der Stufen-Index, die neue Zeit gilt ab der gespeicherten Spielzeit (Simulationskern, Edge Cases). Wartende werden nicht neu eingeplant, die Fenster bleiben; eine kleinere Fensterlänge entfernt die ältesten Werte. Liegt der Index außerhalb der neuen Liste, gilt das als gescheiterte Migration.
- **If der Zustand auf einen Hafen verweist, den es nicht mehr gibt**: `hat_kennung` beim Laden; ohne Migration gescheiterte Migration (Weltdaten, Edge Cases).
- **If ein geloggtes Kommando auf einen entfernten Hafen verweist**: Das Kommando wird verworfen, der Eingriff lautet „nicht ermittelt (Regeländerung)“.
- **If ein Kontrollverlauf eine Erschließung weglassen müsste**: Das tritt nicht ein. `region_erschliessen` trägt die ID 0 (Investitionen und Netzstile Regel 8) und ist kein Eingriff (Simulationskern Regel 15); jeder Kontrollverlauf enthält die Erschließung. Ihre Wirkung zeigt sich erst im Nachweis der späteren `linie_kaufen` (Nachweis, Open Question 5; Nachzug 2026-11-21).

**Mögliche Ausnutzung**

- **If ein Spieler überall 6 h wählt, um Warten zu vermeiden**: Das ist erlaubt. Bei zu wenig Schiffen wirkt der Takt dann nicht, Schiffe klumpen wie ohne Vorgabe, und die Linie hinkt. Der Preis ist ungleichmäßige Abholung.
- **If ein Spieler parallele Linien mit anderem Zwischenhafen anlegt, um den Takt zu umgehen**: Das ist erlaubt. Jede Linie hat ihren eigenen Takt; `linien_max` und die Schiffszahl begrenzen es.

## Dependencies

Die lesenden GDDs liegen inzwischen vor (Stand 2026-11-22); jedes nennt Liniennetz und Takt als Abhängigkeit.

**Liniennetz und Takt hängt ab von**

| System | Art | Schnittstelle | Gegenstück |
| ---- | ---- | ---- | ---- |
| Simulationskern | hart | Kommandos, Eingriffs-IDs, Besitzer, Zustandsschlüssel, Fork (Vertrag in Detailed Design) | Approved; nennt Liniennetz und Takt |
| Weltdaten | hart | `hat_kennung`, Häfen, Distanzen | genannt |
| Schiffe und Reisen | weich, nur Lesen zur Laufzeit | `schiffe_zugeteilt` als Eingabe für `lage`; `reise_s`, `halt_s` und Bezugsklasse für `schiffe_bedarf` | genannt |

**Von Liniennetz und Takt hängen ab**

| System | Art | Schnittstelle | Index |
| ---- | ---- | ---- | ---- |
| Schiffe und Reisen | hart | ruft `abfahrt_reservieren`, `abfahrt_erfolgt`, `abfahrten_neu(linie, richtung, n)`, `abfahrt_storniert(linie, richtung, n)`; erhält `takt_geaendert`, `linie_aufgeloest`, Hafenfolge | vorhanden |
| Engpass und Grundsätze | hart | Lesesicht: `takt_h`; liefert je Linie die Zahl der Schiffe, die auf einen Kai warten | `design/gdd/engpass-und-grundsaetze.md`, Approved |
| Brennpunkte und Maßnahmen | hart | gibt `takt_setzen`, liest Lage | vorhanden |
| Investitionen und Netzstile | hart | ruft `linie_anlegen` als Teil von `linie_kaufen`, legt Kosten und ID von `linie_aufloesen` fest; prüft „erschlossen“ vor dem Kommando | Approved |
| KI-Reederei | hart | dieselben Kommandos, Lesesicht | vorhanden |
| Karte und Netzdarstellung | hart | Lesesicht | vorhanden |
| Fracht und Nachfrage | hart | Lesesicht (Linien je Besitzer mit Hafenfolge), Signale `linie_angelegt` und `linie_aufgeloest`; das Routing beim Umladen gehört Fracht und Nachfrage | vorhanden |
| Entscheidungs-Oberfläche | weich | Lesesicht | vorhanden |
| Nachweis | weich | Umlauf je Linie zum Fensterende (Nachweis, Edge Cases); sonst nur über den Kern | Approved |
| Spielstand | hart für dieses System | Abschnitt `liniennetz` sichern und laden, Version 1, Migrationen (Spielstand Regeln 6 und 12) | Approved |
| Einstieg | weich | Startlinie als gezeigtes Element (über die Karte) | Approved |

Prognose nutzt das System nur über den Kern (Fork); Nachweis liest außerdem den Umlauf, Spielstand sichert den Schlüssel `liniennetz` (Tabelle oben).

**Taktwechsel, einseitig.** Liniennetz hält keinen Schiffszustand; nur die Zahl `schiffe_zugeteilt` kommt als Eingabe für `lage` herein. Bei `takt_setzen` meldet es im selben Kommando `takt_geaendert(linie)`. Schiffe und Reisen ruft je Richtung `abfahrten_neu(linie, richtung, n)` mit der Zahl wartender Schiffe auf und erhält `n` neue Zeiten in Reservierungsreihenfolge. Danach erhöht Schiffe und Reisen die Planungsnummer. Die Meldung ist ein direkter Aufruf, keine eigene Ereignisart.

## Visual/Audio Requirements

`art-director` konsultiert. Alle dp- und ms-Werte sind Startwerte. Das Zeichnen gehört Karte und Netzdarstellung; dieses GDD legt die Bedeutung fest.

**Zeichen**

| Zeichen | Bedeutung | Regel |
| ---- | ---- | ---- |
| Taktring | Abfahrten je Tag, 1 bis 4 | Nur an Wendehäfen, nur eigene Linien. Zwischenhäfen zeigen nur den Hafenkern |
| Ringstapel | Höchste Abfahrtenzahl der dort wendenden eigenen Linien (Entscheidung des Nutzers) | Höchstens 4 Ringe, Ringabstand 2 dp, Viererstapel 38 dp. Name und Frachtpunkte rechnen immer mit vier Ringen |
| Stundenmarke | Soll-Abstand auf der Route | Route in `max(1, rund_div(schiffe_bedarf, 2))` gleiche Stücke, je Teilung eine Marke. Kurze Linien haben keine Marke. Unter 8 dp Abstand entfallen die Marken, das Panel trägt |

Überlappen Nachbarhäfen, zeigt der Hafen einen Ring plus Ziffer in Knochen-Zwei. Das Raster ist Richtwert: Zusammenlaufen und Gegenrichtung stören es.

**Lage**

- `im_takt`: kein Zusatz.
- `ohne_schiffe`: keine zugeteilten Rümpfe. Ausscheidende Schiffe bleiben bis zum Ende ihres Abschnitts als Umriss sichtbar (Schiffe und Reisen).
- `wird_gemessen`: kein Zusatz auf der Karte, das Panel nennt das Wort.
- `unterbesetzt`: wie `hinkt`, das Panel nennt das Wort; kein Zinnober.
- `hinkt`: Lücken gegen die Marken, kein eigenes Kartenzeichen. Das Panel nennt Wort und Grund (`lage_grund`), weil 25 % Abweichung auf der Karte kaum sichtbar sind: bei `abstaende` zum Beispiel „Soll 6 h, Ist 12 h“ mit dem größeren Ist-Wert der beiden Richtungen, bei `stillstand` „Seit mehr als zwei Takten keine Abfahrt“. Kein Zinnober: Er bleibt dem Engpass vorbehalten (Art Bible, Abschnitte 1 und 2).

**Einmalige Übergänge** (Entscheidung des Nutzers; nur eigene Linien, erst nach Annahme des Kommandos)

| Ereignis | Form | Dauer |
| ---- | ---- | ---- |
| Linie angelegt | Route zeichnet sich, dann Ringe und Marken | 400 ms, dann 150 ms |
| Takt geändert | Marken gleiten, ein Ring wächst oder schwindet | 300 ms, 200 ms |
| Linie aufgelöst | Route zieht sich zur Mitte zurück; Umriss-Button mit Bestätigung, kein Zinnober | 400 ms |
| Kommando abgelehnt | Karte und Bedienelement bleiben ohne Bewegung und ohne Tipp-Echo; der Grund steht als Satz in Knochenweiß (Entscheidungs-Oberfläche, Game Feel und Visual/Audio; UX-Spec `panels.md`, P2, und `investieren.md`, IV2, Entscheidung des Nutzers 2026-12-07) | kein Übergang |

Reduzierte Bewegung zeigt nur das Schlussbild, bei Ablehnung nur den Text. Nie Pulsieren oder Glow.

**Audio.** Aus Sicht des Bildes nicht nötig, alles ist sichtbar. Ob Bestätigungs- und Ablehnungsklang kommen, ist offen.

**Geltende Grundsätze.** Art Bible Abschnitt 1 (Visuelle Regel, Prinzipien 1 und 3), Abschnitt 3 (Abzählen statt Färben, Netzzeichen, Beschriftung und Freiraum), Abschnitt 4 (Reservierung, destruktive Aktionen, Farbfehlsicht).

## Game Feel

Alle ms-Werte sind Startwerte, auf dem iPhone 18 Pro zu messen.

**Zielgefühl.** Eine Linie rastet ein wie ein Fahrplan: wenige klare Stufen, sofortige Antwort, keine Hektik. Die eigentliche Befriedigung kommt später, als gleichmäßiger Schiffsabstand über Stunden.

| Moment | Ziel | Regel |
| ---- | ---- | ---- |
| Tipp auf Stufe oder Bestätigen | sichtbare Antwort in höchstens 100 ms | Antwort kommt vom Bedienelement, ohne auf den Kern zu warten |
| Stufe wählen | wirkt nicht, kostet nichts | Erst „Takt setzen“ erzeugt `takt_setzen`. Jede Stufe nennt Abstand, Ringe und `schiffe_bedarf` |
| Ablehnung durch die Prüfung | im selben Frame wie die Antwort | Die Prüfung liest nur Zustand und Weltdaten. Danach steht der Grund als Satz, ohne Versatz und ohne Tipp-Echo (UX-Spec `panels.md`, P2, Entscheidung des Nutzers 2026-12-07) |
| Annahme | Übergang startet mit der Journal-Bestätigung (Simulationskern Regel 11) | Vorher ändert sich die Karte nicht |
| Tipp auf Bestätigen bis zur Antwort des Kerns | Element ist ab dem ersten Tipp gesperrt; dauert das Sichern länger als `sichern_verzug_ms` (Startwert 100 ms, data file, Besitzer Entscheidungs-Oberfläche Regel 11), zeigt es zusätzlich „Wird gesichert“ (UX-Spec `panels.md`, P1, und `investieren.md`, IV1, Entscheidung des Nutzers 2026-12-07) | Verhindert `wartet_auf_sicherung` durch Doppeltipp |
| Schreiben scheitert | Grund `nicht_gesichert`, Karte unverändert | Hängt das Sichern über `journal_frist_ms`, gilt die Meldung des Kerns |

**Gewicht.** Vier Rasterstufen, kein Schieberegler. Nur Auflösen fragt nach. Einen Takt kann der Spieler jederzeit erneut ändern, es gibt kein Rückgängig. Ein Wechsel leert die Fenster; die Messung beginnt neu, die Stillstandsbedingung kann aber sofort greifen.

**Während der Wirkung.** Rümpfe springen beim Taktwechsel nicht: Wartende liegen auf Reede und legen zur neuen Zeit ab. Der Übergang unterbricht keine Eingabe.

**Nicht verwendet.** Kein Bildschirmwackeln, kein Hit-Stop, keine Partikel. Das Gefühl darf nicht von Haptik oder Ton abhängen.

## UI Requirements

`ux-designer` nicht konsultiert — Lean-Modus. Vor der Produktion von Hand prüfen.

Das System besitzt keine eigenen Screens. Es liefert Inhalte an Karte und Netzdarstellung sowie an die Entscheidungs-Oberfläche. Die verbindliche Form legt die UX-Spezifikation fest. Alle Bedienelemente liegen im Daumenbereich (Säule 2) und messen mindestens 44 dp (Startwert).

**Abläufe**

| Ablauf | Inhalt | Kommando |
| ---- | ---- | ---- |
| Linie anlegen | Häfen auf der Karte der Reihe nach antippen, 2 bis 4; erneutes Antippen entfernt den Hafen. Nicht erschlossene Häfen sind hohl und nicht wählbar. Danach Takt wählen (`schiffe_bedarf` aus `bedarf_vorschau`) und bestätigen | `linie_kaufen` (Investitionen und Netzstile) |
| Takt ändern | Feld `takt_setzen` im Linien-Panel, keine eigene Ansicht (Entscheidungs-Oberfläche Regel 8). Vier Stufen-Chips mit Abstand, Ringen und `schiffe_bedarf_je_stufe`, die aktuelle Stufe ist markiert. Sie lässt sich nicht erneut setzen (UX-Spec `panels.md`, P3, Entscheidung des Nutzers 2026-12-07) | `takt_setzen` |
| Linie auflösen | „Linie auflösen“ ist der letzte Eintrag im Listenbereich des Linien-Panels und öffnet den Bestätigungsstreifen. Der Streifen nennt die Zahl betroffener Schiffe und dass sie danach unzugeteilt sind; Umriss-Button (UX-Spec `panels.md`, A, Entscheidung des Nutzers 2026-12-07) | `linie_aufloesen` |

Ob ein Eingriff erlaubt ist und was er kostet, entscheidet das auslösende System, vorläufig Investitionen und Netzstile sowie Brennpunkte und Maßnahmen.

**Anzeige aus der Lesesicht**

| Feld | Anzeige | Sonderfall |
| ---- | ---- | ---- |
| `takt_h`, `abfahrten_je_tag` | „6 h, 4 Abfahrten je Tag“ | |
| `ist_abstand_h` je Richtung | „Ist hin“, „Ist zurück“ in Stunden | `KEINE`: „wird gemessen“ |
| `lage` | Im Titel als Wort, nie nur Farbe | |
| `lage_grund` | Zeile unter dem Titel, Text unter Lage in Visual/Audio Requirements | `KEINE`: keine Zeile |
| `frei_ab` je Richtung | „Freie Abfahrt in 2 h“, ohne Wartezeit „jetzt“ | |
| Schiffszahl | Aus der Lesesicht von Schiffe und Reisen | |
| Linien je Hafen | Liste mit Ziel, Takt, Lage | Dichtester Takt bestimmt den Ringstapel |

**Ablehnungstexte** (Sprachschlüssel, im Knochenweiß des Panels)

| Grund | Text |
| ---- | ---- |
| `haefen_zahl` | Eine Linie braucht 2 bis 4 Häfen. |
| `hafen_doppelt` | Jeder Hafen nur einmal je Linie. |
| `hafen_nicht_erschlossen` (Vorprüfung Investitionen und Netzstile) | Dieser Hafen ist noch nicht erschlossen. |
| `linie_doppelt` | Diese Linie gibt es schon. |
| `linien_max` | Mehr Linien gehen nicht. |
| `takt_unveraendert` | Dieser Takt gilt schon. |
| `linie_unbekannt`, `linie_aufgeloest` | Diese Linie gibt es nicht mehr. |
| `hafen_unbekannt`, `nicht_besitzer`, `takt_ungueltig` | Das geht gerade nicht. (Im Normalbetrieb unerreichbar) |
| `nicht_live` | Das geht erst, wenn das Netz wieder aktuell ist. |
| `wartet_auf_sicherung`, `nicht_gesichert` | Text und Besitz beim Kern |

Solange der Kern nicht Live ist, sind die Primärknöpfe gesperrt und tragen „Netz holt auf“ (Entscheidungs-Oberfläche Regel 12). Der Text zu `nicht_live` erscheint nur als Ablehnungstext, falls ein Kommando trotzdem ankommt (UX-Spec `panels.md`, P4, Entscheidung des Nutzers 2026-12-07).

`design/accessibility-requirements.md` fehlt noch. Die Vorgaben dieses Abschnitts ersetzen sie nicht.

## Cross-References

Alle hier genannten GDDs liegen vor (Stand 2026-11-22). Ein Status „offen“ heißt, dass das andere GDD den Punkt noch nicht bestätigt hat.

| Dieses GDD | Bezieht sich auf | Inhalt | Status |
| ---- | ---- | ---- | ---- |
| Vertrag mit dem Simulationskern | `design/gdd/simulationskern.md` Regeln 5, 9, 15, 16, 25, 26, `phase`, `skala` | Beantwortet die dort offene Zeile „Fachsysteme der Simulation“ | vorhanden |
| Kommandos, Game Feel | `design/gdd/simulationskern.md` Regeln 11 bis 14 | Prüfung, Journal-Bestätigung, Ablehnungsgründe | vorhanden |
| Edge Cases, Nachholen und Taktwechsel | `design/gdd/simulationskern.md` Regel 20, `fenster_max_s` | Gleiche Regeln wie live; Wirkung im Nachweis-Fenster | vorhanden |
| Regel 3, Edge Cases | `design/gdd/weltdaten.md` | `hat_kennung`, Direktfahrt, Fahrtwahl bei gleichem Umweg, entfernte Kennung | vorhanden |
| Regel 11, UI Requirements, Overview | `design/gdd/game-concept.md` | Säulen 1, 2, 4, 5 | vorhanden |
| Visual/Audio Requirements | `design/art/art-bible.md` Abschnitte 1 bis 4 | Ringe, Marken, Zinnober; Nachträge für Übergänge und Ring plus Ziffer | vorhanden, Nachtrag offen |
| Regeln 8, 12, 13, 14, Taktwechsel, Lage | Schiffe und Reisen | Reservieren, `abfahrt_erfolgt`, `abfahrten_neu`, `abfahrt_storniert`, `schiffe_zugeteilt`, Planungsnummer, Reede, Reiseende | vorhanden (`design/gdd/schiffe-und-reisen.md`, Approved; nennt Liniennetz und Takt) |
| Formulas `schiffe_bedarf` | `design/gdd/schiffe-und-reisen.md` | `reise_s`, `halt_s`, `e_etappe`, Bezugsklasse | vorhanden |
| Regel 12, Lesesicht | `design/gdd/engpass-und-grundsaetze.md` Regeln 7, 15 | Reede belegt keinen Kai, `takt_h`, wartende Schiffe je Linie | Approved |
| Kommandos | Brennpunkte und Maßnahmen | `takt_setzen`, Eingriffs-ID, Erlaubnis und Kosten | vorhanden: jederzeit in Live, ohne Kosten (Nachzug 2026-11-13) |
| Kommandos | Investitionen und Netzstile | `linie_anlegen`, `linie_aufloesen`, „erschlossen“, Kosten | vorhanden (Approved): `linie_preis`, Erschließung je Region, Startlinie |
| Kommandos, Vertrag | KI-Reederei | Gleiche Schnittstelle, Bereich 1, höchstens ein Kaufkommando je Besitzer und Sekunde | vorhanden (Approved): ein Kommando je Zug (KI-Reederei Regel 4) |
| Visual/Audio, Lesesicht | Karte und Netzdarstellung | Ringe, Marken, Lage | vorhanden (`design/gdd/karte-und-netzdarstellung.md`, Approved; nennt Liniennetz und Takt) |
| UI Requirements | Entscheidungs-Oberfläche | Abläufe, Ablehnungstexte | Approved |
| Interactions | Fracht und Nachfrage | Linien je Besitzer, Signale `linie_angelegt` und `linie_aufgeloest`, Wegplan bei Fracht und Nachfrage | vorhanden |

## Acceptance Criteria

`qa-lead` konsultiert; die Zahlen sind nachgerechnet, die Kriterien nicht ausgeführt, weil es noch keinen Code gibt.

**Testvoraussetzungen**

- Fixtures in `tests/fixtures/liniennetz-und-takt/`: Häfen 1 bis 6, Kennung 99 unbekannt. Besitzer 1 ist der Spieler, Besitzer 2 die KI.
- Regeldaten `R1`: `takt_stufen_s` [86400, 43200, 28800, 21600] (Index 0 bis 3), `haefen_je_linie_max` 4, `linien_max` 12, `abstaende_fenster` 6, `lage_schwelle_pm` 250.
- E ist der Fehlerzähler des Kerns, P die Zustandsprüfsumme.
- `SR-Double` ersetzt Schiffe und Reisen, solange dessen GDD fehlt: feste Bereit-Zeiten, liefert `schiffe_zugeteilt`, ruft `abfahrt_reservieren` und `abfahrt_erfolgt`, empfängt `takt_geaendert` und `linie_aufgeloest`, ruft je Richtung `abfahrten_neu(linie, richtung, n)` sowie `abfahrt_storniert(linie, richtung, n)` und protokolliert Aufrufe und Rückgaben. Es liefert die Aufruffolge, kein Schiffsverhalten.
- Szenario `LT` in `tests/fixtures/liniennetz-und-takt/`, Regeldaten `R1`, `SR-Double` mit Bereit-Zeiten alle 30000 s je Richtung, dazu in der letzten Stunde vor dem Taktwechsel, frühestens 21600 s nach der vorigen Abfahrt, drei Bereit-Zeiten `hin` und zwei `zurueck`: Tag 0 `linie_anlegen` Besitzer 1 [1, 2] und [2, 3, 4] sowie Besitzer 2 [5, 6], alle Stufe 3; Tag 2 `takt_setzen` der Linie [1, 2] auf Stufe 1 mit 2 Wartenden `hin` und 1 `zurueck`; Tag 3 `linie_aufloesen` der Linie [2, 3, 4]; Tag 4 `linie_anlegen` Besitzer 1 [1, 3]; Ende nach Tag 5.
- Logic liegt in `tests/unit/liniennetz_und_takt/`, Integration in `tests/integration/liniennetz_und_takt/`. UI und Visual/Feel belegen Screenshots in `production/qa/evidence/`; ms-Werte belegt zusätzlich eine Aufnahme mit Frame-Zeiten, Web-Prüfungen laufen über `playwright@claude-plugins-official`.

**Linie und `linie_anlegen` (Regeln 1 bis 5)**

- **AC-1** (Logic) **GIVEN** Besitzer 1 ohne Linien und `linie_anlegen` mit Häfen [1, 2, 3], Stufe 3, Eingriffs-ID 7, **WHEN** es angenommen ist, **THEN** existiert genau eine Linie mit `quelle` 8388608, `besitzer` 1, `haefen` [1, 2, 3], `takt_stufe` 3, Status Aktiv; `takt_seit` ist −1, `letzte_abfahrt` und `letzte_gefahren` sind in beiden Richtungen −1, beide `abstaende` leer.
- **AC-2** (Logic) **GIVEN** die Linie aus AC-1, **WHEN** Besitzer 1 eine zweite Linie anlegt und KI-Besitzer 2 seine erste, **THEN** ist die `quelle` 8388609 beziehungsweise 20971520 (Bereich 1).
- **AC-3** (Logic) **GIVEN** die Linie [1, 2, 3], **WHEN** die Hafenfolge je Richtung gelesen wird, **THEN** lautet sie `hin` [1, 2, 3] und `zurueck` [3, 2, 1], die Wendehäfen sind 1 und 3. Anlegen mit 2 und mit 4 Häfen wird angenommen.
- **AC-4** (Logic) **GIVEN** Distanzen 1–3 = 300, 1–4 = 100, 4–3 = 200 sm, Hochseefrachter (Geschwindigkeit 1800, `halt_s` 3000), `zeit_faktor_pm` 500, **WHEN** `umlauf_s` für [1, 3] und [1, 4, 3] rechnet, **THEN** ist es 66000 beziehungsweise 72000. Der gleich lange Umweg ersetzt keinen Abschnitt.
- **AC-5** (Logic) **GIVEN** Besitzer 1 mit aktiver Linie [1, 2], **WHEN** er [1, 2, 3] anlegt und Besitzer 2 ebenfalls [1, 2], **THEN** werden beide angenommen. **GIVEN** 12 aktive Linien, von denen eine aufgelöst wird, **WHEN** eine weitere angelegt wird, **THEN** wird sie angenommen, mit neuer `quelle`.
- **AC-6** (Logic) **GIVEN** die Kommandoregistrierung, **WHEN** sie gelesen wird, **THEN** enthält sie für dieses System genau `takt_setzen` und `linie_aufloesen`; `linie_anlegen` ist kein Eintrag, sondern Teil von `linie_kaufen` (Investitionen und Netzstile AC-6); nach `takt_setzen`, `linie_aufloesen` und Laden ist `haefen` unverändert.

**Takt und `t_abfahrt` (Regeln 6 bis 11)**

- **AC-7** (Logic) **GIVEN** eine aktive Linie, **WHEN** nacheinander jede andere Stufe gesetzt wird, **THEN** gilt für Index 0 bis 3 `takt_s` 86400, 43200, 28800, 21600; gespeichert ist nur der Index.
- **AC-8** (Logic) **GIVEN** Stufe 3 und Spielzeit 1794090000, **WHEN** `hin` und in derselben Sekunde `zurueck` je einmal reserviert werden, **THEN** erhalten beide 1794090000, und `letzte_abfahrt` wie `abstaende` der einen Richtung bleiben von der anderen unberührt.
- **AC-9** (Logic) **GIVEN** `letzte_abfahrt` −1 und Spielzeit 1794090000, **WHEN** reserviert wird, **THEN** ist das Ergebnis 1794090000, `letzte_abfahrt` wird 1794090000, `letzte_gefahren` bleibt −1, `abstaende` bleibt leer.
- **AC-10** (Logic) **GIVEN** `takt_s` 21600 und `letzte_abfahrt` 1794100000, **WHEN** bei Spielzeit 1794090000 reserviert wird, **THEN** ist das Ergebnis 1794121600, die Wartezeit 31600 s, und `abstaende` bleibt unverändert. **WHEN** stattdessen bei 1794130000 reserviert wird, **THEN** ist das Ergebnis 1794130000.
- **AC-11** (Logic) **GIVEN** eine Reservierung mit Ergebnis 1794121600 und `letzte_gefahren` −1, **WHEN** bei Spielzeit 1794121600 `abfahrt_erfolgt` gerufen wird, **THEN** ist `letzte_gefahren` dieser Richtung 1794121600, `letzte_abfahrt` und die andere Richtung bleiben unverändert, `abstaende` bleibt leer. **WHEN** danach bei 1794143200 erneut `abfahrt_erfolgt` gerufen wird, **THEN** erhält `abstaende` dieser Richtung 21600.
- **AC-12** (Integration) **GIVEN** `letzte_abfahrt` −1 und zwei Schiffe, die im `SR-Double` in Sekunde 1794090000 bereit werden, **WHEN** ihre Ereignisse in Schlüsselreihenfolge laufen, **THEN** erhält das erste 1794090000 und das zweite 1794111600; bei vertauschter Einfügefolge bleibt das Ergebnis je Ereignisschlüssel gleich.
- **AC-13** (Logic) **GIVEN** `takt_s` 21600, **WHEN** in derselben Sekunde 5 Schiffe reservieren, **THEN** liegen die Ergebnisse je genau 21600 auseinander, kein Aufruf wird abgelehnt, E bleibt unverändert.
- **AC-14** (Logic) **GIVEN** eine Linie `quelle` 8388608 ohne Abfahrt, **WHEN** zweimal reserviert wird, **THEN** liefern die Aufrufe die Kennungen (8388608, 0) und (8388608, 1), `abstaende` bleibt leer, und der Zustand `liniennetz` enthält keine Liste offener Abfahrten.
- **AC-15** entfällt (ADR-0001 Entscheidung 5).
- **AC-16** (Integration) **GIVEN** Stufe 3, beide Fenster gefüllt, `letzte_abfahrt` 1794100000 und n = 0, **WHEN** `takt_setzen` auf Stufe 1 angenommen ist, **THEN** ist die Stufe 1, beide Fenster sind leer, `letzte_abfahrt` bleibt, und die nächste Reservierung bei Spielzeit 1794110000 ergibt 1794143200.
- **AC-17** (Integration) **GIVEN** eine aktive Linie ohne zugeteilte Schiffe, **WHEN** 7 Spieltage laufen, **THEN** entsteht keine Abfahrt, das `SR-Double` protokolliert keinen Aufruf, E und der Abschnitt `liniennetz` bleiben unverändert, `lage` ist `ohne_schiffe`.

**Vertragskriterien an Schiffe und Reisen** (offen bis zu dessen GDD; ein Double würde sie nur scheinbar bestätigen)

- **AC-18** (Integration, offen) **GIVEN** das echte System und ein Schiff, das fertig abgefertigt auf eine reservierte Abfahrt in der Zukunft wartet, **WHEN** die Kaibelegung gelesen wird, **THEN** belegt es 0 Kaiplätze (Regel 12).
- **AC-19** (Integration, offen) **GIVEN** das echte System und ein Schiff auf laufender Reise einer aufgelösten Linie, **WHEN** die Reise endet, **THEN** ist es unzugeteilt, und es entsteht keine Reservierung (Regel 13). Ein Schiff auf Reede ist sofort unzugeteilt, seine Abfahrt verfällt.
- **AC-20** (Integration, offen) **GIVEN** das echte System und ein Schiff an einem Zwischenhafen, **WHEN** es dort fertig ist, **THEN** ruft es `abfahrt_reservieren` nicht und wartet nicht auf den Takt (Regel 7).

**Weitere Formeln**

- **AC-21** (Logic) **GIVEN** Aufrufe von `abfahrt_erfolgt` bei 1794000000, 1794021600, 1794043200, 1794086400, 1794108000, 1794129600, 1794151200, also `abstaende` 21600, 21600, 43200, 21600, 21600, 21600, **WHEN** `ist_abstand_s` rechnet, **THEN** ist die Summe 151200 und das Ergebnis 25200.
- **AC-22** (Logic) **GIVEN** das Fenster aus AC-21, **WHEN** bei 1794181200 `abfahrt_erfolgt` gerufen wird, **THEN** fällt der älteste Wert heraus, das Fenster ist 21600, 43200, 21600, 21600, 21600, 30000, das Ergebnis 26600.
- **AC-23** (Logic) **GIVEN** das Fenster [21600, 21601] beziehungsweise ein leeres Fenster, **WHEN** `ist_abstand_s` rechnet, **THEN** ist das Ergebnis 21601 beziehungsweise `KEINE`.
- **AC-24** (Logic) **GIVEN** `takt_s` 21600, N = 6, mindestens ein Schiff, `letzte_abfahrt` innerhalb von 43200 s, andere Richtung mit vollem Fenster im Soll, **WHEN** `lage` rechnet, **THEN** ergeben die Fenstersummen 151200 und 162000 `im_takt`, 162001 und 172800 `hinkt`.
- **AC-25** (Logic) **GIVEN** nur 5 Einträge (21600 viermal, 500000 einmal) und `letzte_abfahrt` innerhalb von 43200 s, **WHEN** `lage` rechnet, **THEN** ist sie `wird_gemessen`.
- **AC-26** (Logic) **GIVEN** `takt_s` 21600, volle Fenster im Soll, `letzte_abfahrt` 1794100000 und ein Schiff, **WHEN** `lage` bei `t_jetzt` 1794143200 beziehungsweise 1794143201 liest, **THEN** ist sie `im_takt` beziehungsweise `hinkt`; das genügt in einer der beiden Richtungen.
- **AC-27** (Logic) **GIVEN** `letzte_abfahrt` 1794100000 bei `t_jetzt` 1794090000 beziehungsweise `letzte_abfahrt` −1, ein Schiff, Fenster leer, **WHEN** `lage` liest, **THEN** ist sie in beiden Fällen `wird_gemessen`.
- **AC-28** (Logic) **GIVEN** 0 zugeteilte Schiffe und eine sonst erfüllte Stillstandsbedingung, **WHEN** `lage` liest, **THEN** ist sie `ohne_schiffe`.
- **AC-29** (Logic) **GIVEN** ein volles Fenster aus fünfmal 21600 und einmal 100000 (Summe 208000), andere Richtung mit vollem Fenster im Soll, **WHEN** `lage` liest, **THEN** ist sie `hinkt`; nach 6 weiteren Abständen von je 21600 ist sie `im_takt`.
- **AC-30** (Logic) **GIVEN** Stufe 0, 1, 2, 3, **WHEN** `abfahrten_je_tag` rechnet, **THEN** ist es 1, 2, 3, 4.
- **AC-31** (Logic) **GIVEN** `umlauf_s` und die Stufen 24 h, 12 h, 8 h, 6 h, **WHEN** `schiffe_bedarf` rechnet, **THEN** gilt: 23340 ergibt 1, 1, 1, 2; 19000 ergibt 1, 1, 1, 1; 204840 ergibt 3, 5, 8, 10; 140000 ergibt 2, 4, 5, 7; 233520 ergibt 3, 6, 9, 11; 166000 ergibt 2, 4, 6, 8; 614520 ergibt 8, 15, 22, 29.
- **AC-32** (Logic) **GIVEN** `takt_s` 21600, **WHEN** `umlauf_s` 0, 21600, 21601 ist, **THEN** ist `schiffe_bedarf` 1, 1, 2. **GIVEN** 670 sm, Hochseefrachter, `zeit_faktor_pm` 500, **THEN** ist `reise_s` 67000 und `umlauf_s` 140000.
- **AC-33** (Logic, vorläufig: `ereignisse_pro_tag`) **GIVEN** 24 Linien mit 4 Häfen und 6 h, **WHEN** die Netzformel rechnet, **THEN** ist `abfahrten_pro_tag_netz` 576 und `anteil_pm` 66 bei `e_etappe` 3 und 26000 Ereignissen; eine Linie mit 2 Häfen und 24 h ergibt 2 und 0. Eine Änderung von `e_etappe` ändert P nicht.

**Kommandos und Ablehnung**

- **AC-34** (Integration) **GIVEN** eine aktive Linie, Stufe 3, Eingriffs-ID 9, **WHEN** `takt_setzen` auf Stufe 1 angenommen ist, **THEN** ist die Stufe 1, `takt_geaendert` kam genau einmal im selben Kommando, und es wurde kein Ereignis geplant.
- **AC-35** (Integration) **GIVEN** eine aktive Linie, **WHEN** `linie_aufloesen` angenommen ist, **THEN** ist der Status Aufgelöst, die Linie bleibt im Zustand, `lage` ist `KEINE`, `linie_aufgeloest` kam genau einmal.
- **AC-36** (Logic) **GIVEN** eine aufgelöste Linie, **WHEN** dieselbe Hafenfolge neu angelegt wird, **THEN** wird das Kommando angenommen, mit neuer `quelle`.
- **AC-37** (Logic) **GIVEN** für jede Zeile genau einen Fehler und sonst gültige Eingaben, **WHEN** das Kommando eintrifft (Zeilen `linie_anlegen`: als Teilprüfung von `linie_kaufen` mit ausreichender Kasse, Investitionen und Netzstile AC-6), **THEN** lautet der Grund wie in der Tabelle, und Log-Länge, Zähler, P und E bleiben unverändert. Bei mehreren Fehlern gilt der Grund, der in der Kommandotabelle zuerst steht.

| Kommando | Ausgangslage und Eingabe | Grund |
| ---- | ---- | ---- |
| `linie_anlegen` | Häfen [1] oder [1, 2, 3, 4, 5] | `haefen_zahl` |
| `linie_anlegen` | Häfen [1, 99] | `hafen_unbekannt` |
| `linie_anlegen` | Häfen [1, 2, 1] | `hafen_doppelt` |
| `linie_anlegen` | eigene aktive Linie [1, 2], Häfen [1, 2] oder [2, 1] | `linie_doppelt` |
| `linie_anlegen` | 12 aktive Linien, neue gültige Folge | `linien_max` |
| `linie_anlegen` | Stufe 4 oder Stufe −1 | `takt_ungueltig` |
| `takt_setzen` | nie vergebene Kennung | `linie_unbekannt` |
| `takt_setzen` | Linie von Besitzer 1, Kommando von Besitzer 2 | `nicht_besitzer` |
| `takt_setzen` | aufgelöste Linie | `linie_aufgeloest` |
| `takt_setzen` | Stufe 4 | `takt_ungueltig` |
| `takt_setzen` | Stufe gleich der aktuellen | `takt_unveraendert` |
| `linie_aufloesen` | nie vergebene Kennung | `linie_unbekannt` |
| `linie_aufloesen` | Linie von Besitzer 1, Kommando von Besitzer 2 | `nicht_besitzer` |
| `linie_aufloesen` | aufgelöste Linie | `linie_aufgeloest` |

- **AC-38** (Logic) **GIVEN** eine unbekannte und eine aufgelöste Linie, **WHEN** bei Spielzeit 1794090000 `abfahrt_reservieren` gerufen wird, **THEN** ist das Ergebnis 1794090000, es entsteht keine Kennung, `liniennetz` bleibt unverändert, E steigt je Aufruf um 1. `abfahrt_erfolgt` verhält sich ebenso.
- **AC-39** (Logic) **GIVEN** eine Linie, deren Zähler `abfahrt` den letzten Wert 2^32−1 vergeben hat, **WHEN** reserviert wird, **THEN** ist das Ergebnis `t_bereit`, es entsteht keine Kennung, `letzte_abfahrt` bleibt, E steigt um 1.
- **AC-40** (Integration; abgedeckt durch Investitionen und Netzstile AC-29) **GIVEN** das echte System und ein nicht erschlossener Hafen, **WHEN** eine Linie darüber angelegt werden soll, **THEN** lehnt die Vorprüfung mit `hafen_nicht_erschlossen` ab, und es entsteht kein Kommando.

**Taktwechsel** (Kommandosekunde 1794110000, Richtung `hin`, `n` aus dem `SR-Double`, alle Fenster danach leer; `abfahrten_neu` schreibt nicht in `abstaende`)

- **AC-41** (Integration, Verdichten) **GIVEN** Stufe von 43200 auf 21600, `letzte_gefahren` 1794100000, n = 2, **WHEN** `abfahrten_neu` antwortet, **THEN** sind die Zeiten 1794121600 und 1794143200, `letzte_abfahrt` ist 1794143200.
- **AC-42** (Integration, Kommandosekunde gewinnt) **GIVEN** Stufe von 43200 auf 21600, `letzte_gefahren` 1794080000, n = 2, **WHEN** `abfahrten_neu` antwortet, **THEN** sind die Zeiten 1794110001 und 1794131601.
- **AC-43** (Integration, Strecken) **GIVEN** Stufe von 21600 auf 43200, `letzte_gefahren` 1794100000, n = 2, **WHEN** `abfahrten_neu` antwortet, **THEN** sind die Zeiten 1794143200 und 1794186400, `letzte_abfahrt` ist 1794186400.
- **AC-44** (Integration, `letzte_gefahren = KEINE`) **GIVEN** `letzte_gefahren` −1, Stufe wechselt auf 21600, n = 2, **WHEN** `abfahrten_neu` antwortet, **THEN** sind die Zeiten 1794110001 und 1794131601, `letzte_abfahrt` ist 1794131601.
- **AC-45** (Integration, gleiche Sekunde) **GIVEN** Stufe 21600, `letzte_gefahren` 1794098400, `letzte_abfahrt` 1794120000 und in Sekunde 1794110000 ein Bereit-Ereignis und `takt_setzen` auf 43200, n = 2, **WHEN** die Sekunde läuft, **THEN** ergibt die Reservierung zuerst 1794141600 mit altem Takt, das Kommando wirkt danach unabhängig von der Eintreffreihenfolge, die neuen Zeiten sind 1794141600 und 1794184800.
- **AC-46** entfällt (ADR-0001 Entscheidung 5).
- **AC-47** (Logic) **GIVEN** `letzte_abfahrt` = Kommandosekunde − 50000, n = 0, Stufe von 86400 auf 21600, ein zugeteiltes Schiff, **WHEN** `lage` direkt nach dem Kommando liest, **THEN** ist sie `hinkt`, obwohl das Fenster leer ist.
- **AC-48** (Integration) **GIVEN** Wartende in beiden Richtungen, **WHEN** das `SR-Double` `abfahrten_neu` einmal `hin` zuerst und einmal `zurueck` zuerst ruft, **THEN** ist P gleich.

**Auflösen, Regeldaten, entfernte Kennung**

- **AC-49** (Integration) **GIVEN** eine Linie mit reservierter Abfahrt in der Zukunft, **WHEN** `linie_aufloesen` angenommen ist, **THEN** kommt `linie_aufgeloest` im selben Kommando, und `liniennetz` plant nichts; ein späteres `abfahrt_reservieren` verhält sich wie in AC-38.
- **AC-50** (Integration) **GIVEN** ein Spielstand aus `R1` mit Stufe 3 und `letzte_abfahrt` 1794100000, `R2` setzt Index 3 auf 14400, **WHEN** geladen und bei Spielzeit 1794105000 reserviert wird, auch im Nachholen, **THEN** ist der Index weiter 3, das Ergebnis 1794114400, wartende Abfahrten bleiben.
- **AC-51** (Integration) **GIVEN** ein Spielstand mit Stufe 3, `R3` enthält nur 3 Stufen, **WHEN** geladen wird, **THEN** gilt die gescheiterte Migration: Der Kern bleibt in Laden, kein System ist teilweise geladen, beide Plätze bleiben bytegleich.
- **AC-52** (Integration) **GIVEN** ein Zustand mit Hafen 3 und Weltdaten ohne Hafen 3, ohne Migration, **WHEN** geladen wird, **THEN** liefert `hat_kennung` falsch, und es gilt die gescheiterte Migration wie in AC-51.
- **AC-53** (Integration) **GIVEN** ein geloggtes `linie_kaufen` mit Häfen [1, 3], Hafen 3 ist entfernt, **WHEN** die Wiedergabe es erreicht, **THEN** wird es verworfen, es entsteht keine Kaufzeile, E bleibt unverändert, der Eingriff lautet „nicht ermittelt (Regeländerung)“, das Laden scheitert nicht.
- **AC-54** (Integration) **GIVEN** ein Kontrollverlauf ohne `linie_kaufen`, gefolgt vom geloggten `takt_setzen`, **WHEN** er rechnet, **THEN** wird `takt_setzen` mit `linie_unbekannt` abgelehnt, E bleibt unverändert.

**Übergreifend**

- **AC-55** (Integration) **GIVEN** das Szenario `LT` (festes Log, alle drei Kommandos, Taktwechsel mit Wartenden, `SR-Double`), **WHEN** es sekundenweise live und als Nachholen mit Scheibenenden nach 1, 7 und allen Ereignissen läuft, **THEN** sind alle P und die Bytes von `liniennetz` gleich, E ist 0.
- **AC-56** (Integration) **GIVEN** `LT` mit einem `takt_setzen` als weggelassenem Eingriff, **WHEN** der Kontrollverlauf vom Zwischenstand rechnet, **THEN** ist `liniennetz` bitgleich zu einem Referenzlauf ohne dieses Kommando, die spätere Linie behält ihre geloggte `quelle`.
- **AC-57** (Integration) **GIVEN** Live mit Fork, in dem `takt_setzen` und `linie_aufloesen` laufen, **WHEN** der Fork rechnet und verworfen wird, **THEN** bleiben `liniennetz`, Log und E des Hauptverlaufs unverändert. Zwei Forks mit gleichem Kommando ergeben dieselben Bytes.
- **AC-58** (Integration) **GIVEN** Linien, die in Reihenfolge `quelle` 20971520, 8388609, 8388608 angelegt wurden, Werte −1 und einen Fake-Speicher, **WHEN** gespeichert, geladen und weitergerechnet wird, **THEN** liegt der Zustand unter `liniennetz`, Version 1, aufsteigend nach `quelle`, Felder in der Reihenfolge von Regel 1; P und Bytes entsprechen dem ununterbrochenen Lauf.
- **AC-59** (Logic) **GIVEN** die GDScript-Dateien des Systems unter `src/`, **WHEN** der Architektur-Scan läuft, **THEN** findet er 0 Treffer für `float`, Zahlenliterale mit Punkt oder Exponent, `Time.`, `OS.get_`, `randi`, `randf` und `RandomNumberGenerator`, 0 eigene Ereignisarten und 0 Variablen auf Skript-Ebene außerhalb der Zustandsklasse dieses Systems.
- **AC-60** entfällt (ADR-0001 Entscheidung 5).
- **AC-61** entfällt (ADR-0001 Entscheidung 5).
- **AC-62** (Integration) **GIVEN** das `SR-Double` und zwei Wartende `hin`, einer `zurueck`, **WHEN** `takt_setzen` angenommen ist, **THEN** sind Stufe und Fenster schon geändert, wenn `takt_geaendert(linie)` eintrifft; die Meldung kommt genau einmal und synchron; `abfahrten_neu(linie, hin, 2)` liefert 2 und `abfahrten_neu(linie, zurueck, 1)` liefert 1 Zeit; es entsteht kein Ereignis.
- **AC-63** (Integration) **GIVEN** ein abgelehntes `takt_setzen` beziehungsweise `linie_aufloesen`, **WHEN** es eintrifft, **THEN** erreicht das `SR-Double` keine Meldung.
- **AC-64** (Logic) **GIVEN** eine Linie, **WHEN** die Lesesicht gelesen wird, **THEN** enthält sie je Linie `quelle`, `besitzer`, `haefen`, `status`, `takt_h`, `abfahrten_je_tag`, `ist_abstand_h` je Richtung, `lage`, `lage_grund`, `frei_ab` je Richtung, `schiffe_bedarf`, `schiffe_bedarf_je_stufe`, je Hafen die anlaufenden Linien, und P bleibt unverändert; bei Stufe 3 und dem Fenster aus AC-21 sind `takt_h` 6, `abfahrten_je_tag` 4, `ist_abstand_h` 7.

**Leistung**

Für `abfahrt_reservieren` gibt es kein belegtes Budget je Aufruf. Der Kern nennt nur den vorläufigen Mittelwert 38 µs je Ereignis über alle Fachsysteme und keine Aufteilung je System. Eine µs-Grenze wäre erfunden.

- **AC-65** (Logic, abgeleitet, kein Budget) **GIVEN** ein Zugriffszähler im Test und 1 beziehungsweise 12 Linien mit 0 beziehungsweise 100 Reservierungen, **WHEN** eine Reservierung oder ein `abfahrt_erfolgt` läuft, **THEN** berührt der Aufruf in allen Fällen dieselbe Zahl an Feldern: die einer Linie und Richtung, `abfahrt_erfolgt` zusätzlich ein Fenster mit höchstens N Einträgen.
- **AC-66** (Integration, Messung, offen bis Schiffe und Reisen, vorläufig) **GIVEN** das iPhone 18 Pro und die `SZ`-Dichte mit echten Fachsystemen, **WHEN** 48 Stunden nachgeholt werden, **THEN** liegt die reine Rechenzeit unter `nachhol_budget_us` (2 000 000); die Kosten je `abfahrt_reservieren` werden ohne Grenzwert berichtet.

**UI und Visual/Feel** (Startwerte auf dem iPhone 18 Pro; ausführbar erst mit Karte oder Entscheidungs-Oberfläche)

- **AC-67** (Logic) **GIVEN** jeder Ablehnungsgrund aus AC-37 und AC-40 sowie `nicht_live`, **WHEN** die Sprachschlüssel aufgelöst werden, **THEN** lauten die Texte wie in UI Requirements.
- **AC-68** (UI) **GIVEN** der Ablauf „Linie anlegen“, **WHEN** 2 bis 4 Häfen angetippt werden und ein angetippter Hafen erneut angetippt wird, **THEN** entfernt der zweite Tipp den Hafen; nicht erschlossene Häfen sind hohl und nicht wählbar.
- **AC-69** (UI) **GIVEN** eine Linie auf Stufe 6 h, **WHEN** das Feld Takt im Linien-Panel gezeigt wird (keine eigene Ansicht; UX-Spec `panels.md`, P3), **THEN** zeigen vier Stufen-Chips Abstand, Ringe und `schiffe_bedarf_je_stufe`, die aktuelle Stufe ist markiert und nicht setzbar, alle Bedienelemente messen mindestens 44 dp.
- **AC-70** (UI) **GIVEN** die Lesesicht auf Stufe 3 mit allen fünf Lagen, `ist_abstand_h` 12 bei `hinkt` und `KEINE` bei `wird_gemessen`, **WHEN** das Panel gezeigt wird, **THEN** steht „6 h, 4 Abfahrten je Tag“, die Lage als Wort im Titel, bei `KEINE` „wird gemessen“, bei `hinkt` „Soll 6 h, Ist 12 h“; kein Zinnober.
- **AC-71** (UI) **GIVEN** `t_jetzt` 1794100000 und `letzte_abfahrt` 1794085600 bei 6 h beziehungsweise `letzte_abfahrt` −1, **WHEN** das Panel `frei_ab` zeigt, **THEN** steht „Freie Abfahrt in 2 h“ beziehungsweise „jetzt“.
- **AC-72** (UI) **GIVEN** das Feld Takt im Linien-Panel (UX-Spec `panels.md`, P3), **WHEN** nur eine Stufe gewählt, aber nicht „Takt setzen“ getippt wird, **THEN** bleiben Log und P unverändert.
- **AC-73** (UI) **GIVEN** das Linien-Panel, **WHEN** auf „Linie auflösen“, den letzten Eintrag im Listenbereich, getippt wird, **THEN** öffnet der Bestätigungsstreifen (UX-Spec `panels.md`, A); er nennt die Zahl betroffener Schiffe und dass sie danach unzugeteilt sind, ohne Bestätigung entsteht kein Kommando; `takt_setzen` fragt nicht nach.
- **AC-74** (Visual/Feel) **GIVEN** ein Tipp auf Stufe oder Bestätigen, **WHEN** das Bild beobachtet wird, **THEN** ist die Antwort nach höchstens 100 ms sichtbar, ohne auf den Kern zu warten; bei Ablehnung erscheint der Grund im selben Frame wie die Antwort.
- **AC-75** (Visual/Feel) **GIVEN** ein Fake-Speicher mit Fake-Uhr, `sichern_verzug_ms` 100 und 99 ms beziehungsweise 101 ms Verzögerung (UX-Spec `panels.md`, P1), **WHEN** ein Kommando gesichert und währenddessen erneut getippt wird, **THEN** ist das Element in beiden Fällen ab dem ersten Tipp gesperrt, „Wird gesichert“ erscheint nur im zweiten Fall, und es entsteht kein `wartet_auf_sicherung`; bei scheiterndem Schreiben steht `nicht_gesichert`, die Karte bleibt unverändert.
- **AC-76** (Visual/Feel) **GIVEN** ein angenommenes Kommando, **WHEN** die Journal-Bestätigung eintrifft, **THEN** startet erst dann der Übergang; Dauer angelegt 400 und 150 ms, Takt geändert 300 und 200 ms, aufgelöst 400 ms; bei Ablehnung bewegt sich nichts, es gibt kein Tipp-Echo, und der Grund steht als Satz (UX-Spec `panels.md`, P2); beim Taktwechsel ändert sich die Position eines fahrenden Rumpfs zwischen zwei Frames höchstens um Geschwindigkeit mal Frame-Zeit, wartende Rümpfe bleiben an ihrer Position.
- **AC-77** (Visual/Feel) **GIVEN** reduzierte Bewegung, **WHEN** die vier Übergänge ausgelöst werden, **THEN** erscheint nur das Schlussbild, bei Ablehnung nur der Text; in keinem Fall Pulsieren, Glow, Bildschirmwackeln, Hit-Stop oder Partikel.

**Config**

- **AC-78** (Config) **GIVEN** die ausgelieferten Regeldaten, **WHEN** der Smoke-Check läuft, **THEN** teilt jede Stufe 86400 ohne Rest, N liegt in 4 bis 8, `lage_schwelle_pm` in max(200, ⌈1000/N⌉) bis 400, `haefen_je_linie_max` in 2 bis 5, `linien_max` in 6 bis 20. Ein Verstoß bricht den Bau ab.

**Nachträge aus dem Design-Review vom 2026-11-09**

- **AC-79** (Integration) **GIVEN** `takt_s` 21600, `letzte_gefahren` 1794090000, Wartende auf 1794111600 und 1794133200, ein Schiff geht bei 1794095000, n = 1, **WHEN** `abfahrt_storniert` antwortet, **THEN** ist die Zeit 1794111600, `letzte_abfahrt` ist 1794111600, `abstaende` bleibt unverändert, und es entsteht kein Ereignis.
- **AC-80** (Integration) **GIVEN** dieselbe Linie und n = 0, **WHEN** `abfahrt_storniert` antwortet, **THEN** gibt es keine Zeit, `letzte_abfahrt` ist 1794090000, und die nächste Reservierung bei 1794100000 ergibt 1794111600.
- **AC-81** (Logic) **GIVEN** N = 6, ein Schiff, `letzte_abfahrt` innerhalb von `2 · takt_s`, andere Richtung mit vollem Fenster im Soll, **WHEN** `lage` rechnet, **THEN** ergibt die Fenstersumme 648006 bei `takt_s` 86400 `unterbesetzt` und bei 43200 `hinkt`, die Summe 648000 bei 86400 ergibt `im_takt`. Bei `takt_s` 86400 und `t_jetzt − letzte_abfahrt` 172801 ist sie `unterbesetzt`.
- **AC-82** (Logic) **GIVEN** eine noch nicht angelegte Hafenfolge mit 1 Abschnitt von 670 sm, also Küstenfrachter als Bezugsklasse (`halt_s` 1920), **WHEN** `bedarf_vorschau` rechnet, **THEN** ist das Ergebnis 3, 5, 8, 10, und P bleibt unverändert.
- **AC-83** (Visual/Feel) **GIVEN** ein Wendehafen eigener Linien auf 12 h und 6 h, ein Zwischenhafen und ein Wendehafen nur fremder Linien, **WHEN** die Karte gezeigt wird, **THEN** trägt der erste Hafen 4 Ringe mit 2 dp Abstand, der Zwischenhafen und der fremde Hafen nur den Hafenkern.
- **AC-84** (Visual/Feel) **GIVEN** `schiffe_bedarf` 14 beziehungsweise 2 und eine Route von mindestens 8 dp je Teilstück, **WHEN** die Stundenmarken gezeichnet werden, **THEN** ist die Route in 7 Stücke mit 6 Marken beziehungsweise in 1 Stück ohne Marke geteilt; unter 8 dp Abstand entfallen alle Marken.
- **AC-85** (Visual/Feel, vorläufig bis zum Art-Bible-Nachtrag) **GIVEN** zwei Nachbarhäfen, deren Viererstapel sich überlappen, **WHEN** die Karte gezeigt wird, **THEN** zeigt jeder Hafen einen Ring und die Ziffer der Abfahrten in Knochen-Zwei.

**Nachträge aus dem Re-Review vom 2026-11-09**

- **AC-86** (Logic) **GIVEN** `takt_s` 21600, N = 6, ein Schiff, `letzte_abfahrt` innerhalb von 43200 s, andere Richtung leer, **WHEN** `lage` mit dem Fenster [27001], [27000] beziehungsweise [30000, 21600, 30000] rechnet, **THEN** ist sie `hinkt`, `wird_gemessen` beziehungsweise `wird_gemessen`. **GIVEN** `takt_s` 86400 und das Fenster [108001], **THEN** ist sie `unterbesetzt`.
- **AC-87** (Logic) **GIVEN** `R1`, ein Schiff, `takt_s` 86400, Abfahrten abwechselnd `hin` und `zurueck` alle 141200 s ab Spielzeit 0, **WHEN** `lage` zu jeder vollen Stunde der ersten 22 Tage liest, **THEN** ist sie bis einschließlich Stunde 48 `wird_gemessen` und ab Stunde 49 `unterbesetzt`, mit genau einem Wechsel.
- **AC-88** (Integration) **GIVEN** `takt_s` 86400, `letzte_gefahren` 1794038000, `takt_setzen` auf Stufe 3 in Sekunde 1794110000, **WHEN** `abfahrt_erfolgt` bei 1794110001 und danach bei 1794131601 läuft, **THEN** ist `takt_seit` 1794110000, `abstaende` bleibt nach dem ersten Aufruf leer und enthält nach dem zweiten 21600. **WHEN** stattdessen eine Abfahrt in der Kommandosekunde vor dem Kommando läuft und die nächste bei 1794131600, **THEN** enthält `abstaende` 21600.
- **AC-89** (Logic) **GIVEN** eine unbekannte und eine aufgelöste Linie, **WHEN** `abfahrten_neu` beziehungsweise `abfahrt_storniert` mit n = 2 läuft, **THEN** ist das Ergebnis eine leere Liste, `liniennetz` bleibt unverändert, E steigt je Aufruf um 1.
- **AC-90** (Logic) **GIVEN** `takt_s` 21600 und ein Schiff, **WHEN** `lage` rechnet, **THEN** ist `lage_grund` bei vollem Fenster über der Schwelle `abstaende`, bei leerem Fenster und `t_jetzt − letzte_abfahrt` 43201 `stillstand`, wenn beides gilt `abstaende`, und bei `im_takt`, `wird_gemessen` und `ohne_schiffe` `KEINE`.
- **AC-91** (UI) **GIVEN** Stufe 3 und `lage` `hinkt`, **WHEN** das Panel mit `lage_grund` `abstaende` und `ist_abstand_h` 12 und 9 beziehungsweise mit `stillstand` und `KEINE` gezeigt wird, **THEN** steht unter dem Titel „Soll 6 h, Ist 12 h“ beziehungsweise „Seit mehr als zwei Takten keine Abfahrt“; bei `im_takt` steht dort keine Zeile.
- **AC-92** (Integration; erfüllt durch KI-Reederei AC-39) **GIVEN** das echte System, **WHEN** die KI in einer Spielsekunde Linien anlegt, **THEN** gibt sie je Besitzer höchstens ein Kaufkommando in dieser Sekunde (Investitionen und Netzstile Regel 1).

## Open Questions

| Frage | Verantwortlich | Ziel |
| ---- | ---- | ---- |
| Stillstand auf der längsten Stufe meldet `unterbesetzt`, ein Stau ist aber kein Schiffsmangel: Wie unterscheiden die Leser das? | Engpass und Grundsätze, Brennpunkte und Maßnahmen | Teilweise beantwortet: Engpass und Grundsätze liefert je Linie die auf Kai wartenden Schiffe (Regel 15); hat eine `unterbesetzt`-Linie solche Schiffe, ist es Stau. Die Anzeige entscheidet Brennpunkte und Maßnahmen |
| Welche Maßnahme bieten Brennpunkte bei `unterbesetzt` an, Schiffe statt Takt? | Brennpunkte und Maßnahmen | Beantwortet: „+1 Schiff“ bis `schiffe_bedarf`, „Takt länger“ entfällt (Brennpunkte und Maßnahmen Regel 9) |
| Darf ein Takt jederzeit geändert werden, was kostet es? | Brennpunkte und Maßnahmen, Investitionen und Netzstile | Beantwortet: jederzeit in Live, ohne Geld und ohne Sperrfrist (Brennpunkte und Maßnahmen Regel 14) |
| Startlinie in Bereich 1: wer legt sie an? | Einstieg, Investitionen und Netzstile | Beantwortet: Investitionen und Netzstile legt sie im Startzustand an, Heimathafen zum nächsten Hafen der Region, Stufe `start_takt_stufe` (Regel 15); die Anzeige legt Einstieg fest |
| Art-Bible-Nachtrag für einmalige Übergänge und Ring plus Ziffer | `art-director` | Vor `/asset-spec` |
| Bestätigungs- und Ablehnungsklang: ja oder nein | `audio-director` | Vor `/asset-spec` |
| ~~Bestätigt der Kern den Vertrag, und schließt er seine offene Zeile?~~ | Simulationskern | Erledigt: Kern Approved, Vertrag bestätigt |
| Budget je `abfahrt_reservieren`: Aufteilung der 38 µs je System fehlt | `technical-director` | Vor `/create-architecture` |
| Machbarkeit gegen Godot 4.7.2 nicht geprüft, `docs/engine-reference/godot/modules/scripting.md` fehlt | `godot-specialist` | Vor `/create-architecture` |
