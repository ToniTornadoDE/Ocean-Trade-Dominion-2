# Ereignisse (klein)

> **Status**: Approved (Re-Review vom 2026-11-17, vom Nutzer am 2026-11-17 freigegeben)
> **Author**: Nutzer + Agenten
> **Last Updated**: 2026-12-06 (Folge-Änderungen aus ADR-0001 bis ADR-0008, freigegeben vom Nutzer); zuvor 2026-11-22 (Warnungen aus dem Cross-Review: W19, I9); zuvor 2026-11-22 (Status-Zellen „Designed“ auf Approved; zuvor 2026-11-21 (Nachzug Zeitraffer, Rückkehr, Logbuch))
> **Last Verified**: 2026-11-14
> **Implements Pillar**: Säule 4 (Kurzer Besuch, volle Wirkung)

## Summary

Ereignisse (klein) kündigt etwa einmal am Spieltag einen benannten Anlass an einem Hafen an, etwa eine Hafenmesse oder einen Hafenstreik. Der Anlass verstärkt dort für 1 bis 3,5 Tage die Nachfrage oder schwächt sie, über `nachfrage_faktor` bei Fracht und Nachfrage. Jedes Ereignis steht 49 Stunden vorher fest und ist auf der Karte als Winkel am Hafennamen zu sehen. Der Spieler kann bei einem kurzen Besuch vorsorgen, und die Prognose rechnet das Ereignis genau mit. Das System hält die 14 Testtage frisch, ohne den Nachweis zu verfälschen: Kein Ereignis hängt vom Netz eines Spielers ab.

> **Quick reference** — Layer: `Feature` · Priority: `MVP` · Key deps: `Simulationskern, Fracht und Nachfrage, Weltdaten`

## Overview

Ereignisse (klein) bringt zeitweise Bewegung in die Nachfrage einzelner Häfen. In unregelmäßigen Abständen zieht das System aus dem Welt-Seed einen benannten Anlass, etwa eine Hafenmesse, eine Ernte oder einen Hafenstreik. Jeder Anlass gilt für einen Hafen und setzt dort für eine feste Dauer einen Schub (mehr Fracht) oder eine Flaute (weniger Fracht). Technisch ruft es dafür bei Fracht und Nachfrage `nachfrage_faktor(hafen, faktor_pm, dauer_s)` auf. Der Faktor wirkt gleich auf Aufkommen und Anziehung des Hafens. Jedes Ereignis wird 49 Stunden vor Beginn gezogen und steht ab dann mit Hafen, Anlass, Stärke und Dauer im Zustand (Entscheidung des Nutzers). Darum rechnet die Prognose jedes Ereignis in ihrem Horizont genau mit. Ob, wo, wann und wie stark ein Ereignis eintritt, hängt nur von Seed, Zeit und Regeldaten ab, nie vom Netz eines Spielers. So sieht der Kontrollverlauf des Nachweises dieselben Ereignisse.

Der Spieler löst keine Ereignisse aus und kann sie nicht verhindern. Er sieht die Ankündigung auf der Karte und im Logbuch und kann bei einem kurzen Besuch vorsorgen: eine Linie verstärken, bevor die Messe beginnt, oder ein Schiff abziehen, bevor die Flaute kommt (Säule 4, Kurzer Besuch, volle Wirkung). Ohne dieses System wandert die Nachfrage nur nach festem Plan und eintönigen Wellen. Laut Prototyp passiert dann nach einigen Runden „nicht mehr wirklich viel Neues“. Im MVP verschieben Ereignisse nur Nachfrage. Weitere Arten folgen in Stufe 1 in diesem GDD.

## Detailed Design

### Core Rules

1. **Weltplan.** Beim Anlegen der Welt legt Ereignisse (klein) genau ein Stammobjekt „Weltplan“ an: Besitzer 0, Bereich 1 (Startzustand), angelegt nach den Häfen (Simulationskern Regel 16). Seine `quelle` ist die Quelle aller Ereignisarten und Ziehungen dieses Systems.
2. **Ereignisarten und Phasen.** Das System führt drei Ereignisarten. Ihre Phasen stehen in der Regeldatei: `ereignis_planen` (Phase 3), `ereignis_beginn` (Phase 4) und `ereignis_ende` (Phase 4). Alle drei laufen vor `nachfrage_wandel` (Phase 5) und `fracht_entsteht` (Phase 10) derselben Sekunde.
3. **Planen.** Tritt `ereignis_planen` mit Planungsnummer k ein, zieht das System über `zufall_wert` mit der Quelle des Weltplans und einem zusammengesetzten Index aus k (Formulas) diese Werte: Hafen, Anlass, Faktor, Dauer und den Abstand zur nächsten Planung. Danach legt es das Ereignis mit Kennung (Weltplan, k) im Zustand an, Zustand Angekündigt. Es plant `ereignis_beginn` zu `beginn = jetzt + vorlauf_s` und `ereignis_planen` mit k + 1 zu `jetzt + abstand_s`. Die Ziehungen von k hängen nicht davon ab, ob ein Ereignis entsteht.
4. **Hafenwahl und Sperre.** Gezogen wird unter den Häfen der Weltdaten, die weder ein angekündigtes noch ein aktives Ereignis haben, geordnet nach Hafenkennung. Ist keiner frei, entsteht kein Ereignis. k steigt trotzdem, und die nächste Planung wird geplant. Die Sperre liest nur den eigenen Zustand, nie Netz, Fracht oder Kasse eines Spielers.
5. **Anlässe.** Die Regeldatei führt eine Liste von Anlässen. Jeder Anlass hat einen Schlüssel, einen Sprachschlüssel, eine Richtung (Schub oder Flaute), einen Faktorbereich, einen Dauerbereich und ein Gewicht. Schübe liegen über 1000, Flauten unter 1000, beide innerhalb 250 bis 3000, Grenzen eingeschlossen. So ändert das Klemmen von Fracht und Nachfrage nie einen Wert. Der Anlass wird nach Gewicht gezogen, Faktor und Dauer gleichverteilt in seinem Bereich (Formulas).
6. **Vorlauf.** `vorlauf_s` ist größer als `horizont_s` der Prognose (172 800 s); Start 176 400 s, 49 h (Entscheidung des Nutzers, 2026-11-15). `vorlauf_s` gehört zu den Regeldaten (Klasse A), `horizont_s` ist eine Stellschraube der Klasse B. Der Lader prüft die Bedingung deshalb als Querprüfung von Klasse A gegen Klasse B (ADR-0004, Invariante INV-2). Verletzt `vorlauf_s` sie schon gegen die Vorgabe von `horizont_s`, sind die Regeldaten ungültig, und das Spiel startet nicht. Verletzt erst die aktive Klasse-B-Datei sie, wird diese Datei ganz abgelehnt, die Vorgaben der Klasse B gelten, ein Protokolleintrag entsteht, und das Spiel startet. Damit liegt jedes Ereignis, das im Prognose-Horizont beginnt, bei deren Start schon im Zustand. Ein Fork zieht nur Ereignisse, die hinter seinem Horizont beginnen. Das gilt auch, wenn ein Fork in der Sekunde einer Planung startet.
7. **Beginn.** `ereignis_beginn` setzt das Ereignis auf Aktiv und ruft `nachfrage_faktor(hafen, faktor_pm, dauer_s)` bei Fracht und Nachfrage. Beginn ist die Sekunde, in der `ereignis_beginn` tatsächlich läuft; läuft es später als geplant (Höchstzahl je Sekunde), überschreibt diese Sekunde den Beginn im Zustand. Danach plant es `ereignis_ende` zu `jetzt + dauer_s`. Lehnt Fracht ab, steigt der Fehlerzähler des Systems, die Dauer im Zustand wird 0, und das Ereignis ist sofort Beendet mit Ende = Beginn; es wird kein `ereignis_ende` geplant. Das geschieht nur, wenn Regeldaten oder Weltdaten nicht zum gespeicherten Ereignis passen (Edge Cases „Fracht lehnt ab“ und „Hafen unbekannt“).
8. **Ende.** `ereignis_ende` setzt das Ereignis auf Beendet und gibt den Hafen frei. Es ruft Fracht nicht, denn dort endet der Faktor beim Lesen von selbst. Ein beendetes Ereignis bleibt bis `nachlauf_s` nach seinem Ende in der Lesesicht (fürs Logbuch). Jedes `ereignis_planen` entfernt vor seinen Ziehungen alle Ereignisse mit `ende + nachlauf_s ≤ jetzt` aus dem Zustand; ein eigenes Kern-Ereignis dafür gibt es nicht (Entscheidung des Nutzers, 2026-11-15).
9. **Erste Planung.** Beim Anlegen der Welt setzt das System k = 0 und plant das erste `ereignis_planen` zur Startsekunde. Das erste Ereignis beginnt also nach 49 h, angekündigt ist es ab der ersten Minute.
10. **Unabhängigkeit vom Spieler.** Ob, wo, wann, wie stark und wie lange ein Ereignis wirkt, hängt nur von Welt-Seed, k, Zeit, Regeldaten und dem eigenen Zustand ab. Spielerkommandos und KI-Kommandos ändern nichts daran. Darum sieht ein Kontrollverlauf des Nachweises dieselben Ereignisse wie der Hauptverlauf (Simulationskern Regel 17). Der Rest „Zusammenspiel/Markt“ enthält darum keine Ereignis-Unterschiede.
11. **Determinismus.** Listen werden nach Kennung geordnet, Hafenlisten nach Hafenkennung. Es gibt kein Fließkomma (Simulationskern Regeln 7 und 8).
12. **Zustand.** Abschnitt `ereignisse`, Version 1: `quelle` des Weltplans, k, Zeitpunkt der nächsten Planung, Liste der Ereignisse mit Kennung, Hafen, Anlass, Faktor, Beginn, Dauer und Zustand, sowie der Fehlerzähler.
13. **Lesesicht.** Sie zeigt nur Ereignisse, die Angekündigt oder Aktiv sind oder deren `ende + nachlauf_s` größer als jetzt ist. Je Ereignis: Kennung, Hafen, Sprachschlüssel des Anlasses, Richtung, Faktor, Beginn, Ende und Zustand. Dazu je Hafen das angekündigte oder aktive Ereignis oder einen leeren Wert. Die Richtung folgt aus dem Faktor: über 1000 Schub, sonst Flaute (Regel 5); so bleibt sie auch bekannt, wenn der Anlass in neuen Regeldaten fehlt. Der Sprachschlüssel der Richtung ist `ereignis.richtung.schub` bzw. `ereignis.richtung.flaute`. Ende ist Beginn + Dauer. Die Lesesicht gibt es auch im Fork. Die KI-Reederei liest die Lesesicht nicht. Ein Ereignis wirkt auf sie nur über die verschobene Fracht (`offen(z)`), weil ein Fork Ankündigungen mit dem Prognose-Seed zieht und eine lesende KI die Prognose verfälschen würde (AC-26; Review 2026-11-16).
14. **Ereignisstrom.** Die drei Ereignisarten erscheinen wie alle Kern-Ereignisse im Ereignisstrom (Simulationskern Regel 24). Zeitraffer und Logbuch lesen dort Ankündigung, Beginn und Ende.

### States and Transitions

| Zustand | Bedeutung | Übergänge |
| ---- | ---- | ---- |
| Angekündigt | gezogen, im Zustand, Hafen gesperrt, noch ohne Wirkung | → Aktiv bei `ereignis_beginn` |
| Aktiv | Faktor gilt bei Fracht und Nachfrage, Hafen gesperrt | → Beendet bei `ereignis_ende`; → Beendet sofort, wenn Fracht den Aufruf ablehnt |
| Beendet | ohne Wirkung, Hafen frei, noch in der Lesesicht | → entfernt bei der ersten Planung ab Ende + `nachlauf_s` |

Der Weltplan selbst hat keinen Zustand außer k und der nächsten Planung. Er läuft immer.

### Interactions with Other Systems

| System | Richtung | Daten |
| ---- | ---- | ---- |
| Simulationskern | Ereignisse nutzt | Stammobjekt Weltplan, Ereignisarten `ereignis_planen`, `ereignis_beginn`, `ereignis_ende`, `zufall_wert`, Terminkalender, Zustand `ereignisse`, Ereignisstrom, Fork |
| Weltdaten | Ereignisse liest | Häfen und Kennungen |
| Fracht und Nachfrage | Ereignisse ruft | `nachfrage_faktor(hafen, faktor_pm, dauer_s)` |
| Prognose | liest indirekt | Zustand `ereignisse` läuft im Fork mit; keine eigene Schnittstelle |
| Nachweis | liest indirekt | Kontrollverläufe rechnen dieselben Ereignisse; keine eigene Schnittstelle |
| Spielstand | sichert | Abschnitt `ereignisse` mit Version |
| Zeitraffer, Rückkehr, Logbuch | lesen | Ereignisstrom und Lesesicht Regel 13 |
| Karte und Netzdarstellung, Entscheidungs-Oberfläche | lesen | Lesesicht Regel 13 |
| KI-Reederei | indirekt | verschobene Fracht über `offen(z)`; liest die Lesesicht nicht (Regel 13) |

Ein Ereignis ist kein Brennpunkt. Seine Wirkung zeigt sich über Frachtberg und leere Linie, wie Brennpunkte und Maßnahmen sie schon liest.

## Formulas

Alle Werte sind Ganzzahlen. Ziehungen laufen über `zufall_wert` und `zufall_bereich` des Simulationskerns, mit der `quelle` des Weltplans und der Ereignisart `ereignis_planen`. Formeln von `systems-designer` vorgeschlagen, die Dichte hat der Nutzer gewählt (Variante B, 2026-11-15).

### ereignis_index

The ereignis_index formula is defined as:

`ereignis_index = 8 · k + i`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| k | int | 0 bis 2^29−1 | calculated | Planungsnummer im Zustand, beginnt bei 0 |
| i | int | 0 bis 4; 5 bis 7 frei für Stufe 1 | constant | 0 Hafen, 1 Anlass, 2 Faktor, 3 Dauer, 4 Abstand |
| ereignis_index | int | 0 bis 2^32−1 | calculated | Index für `zufall_wert` |

**Output Range:** Der Index steigt streng (Simulationskern Regel 9). k passt bis 536 870 911. Bei mindestens 43 200 s Abstand reicht die Spielzeit (t < 2^33) für höchstens etwa 199 000 Planungen. Der Überlauf ist also unerreichbar. Die Planung mit k = 2^29 − 1 läuft normal, plant aber keine weitere; k bleibt, und der Fehlerzähler steigt um 1. Alle fünf Ziehungen laufen immer, auch wenn kein Hafen frei ist.
**Example:** k = 5, i = 3 ergibt 43.

### hafen_wahl

The hafen_wahl formula is defined as:

`hafen = F[zufall_bereich(w_h, n_f)]`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| F | Liste | 0 bis 12 Häfen | calculated | freie Häfen nach Kennung aufsteigend (Regel 4) |
| n_f | int | 0 bis 12 | calculated | Länge von F |
| w_h | int | 0 bis 2^32−1 | calculated | `zufall_wert` mit i = 0 |

**Output Range:** Index 0 bis n_f − 1. Bei n_f = 0 wird `zufall_bereich` nicht gerufen, und es entsteht kein Ereignis.
**Example:** w_h = 2 555 591 991, n_f = 9: 2 555 591 991 · 9 >> 32 = 5, also der sechste freie Hafen.

### anlass_wahl

The anlass_wahl formula is defined as:

`anlass = erster Anlass a (nach Schlüssel aufsteigend) mit kum_a > r`; `kum_a = Σ gewicht_b für b ≤ a`; `r = zufall_bereich(w_a, G)`; `G = Σ gewicht`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| gewicht_a | int | 0 bis 1000 | data file | Gewicht des Anlasses; 0 heißt nie |
| G | int | 1 bis 2^31 | calculated | Gewichtssumme |
| w_a | int | 0 bis 2^32−1 | calculated | `zufall_wert` mit i = 1 |
| r | int | 0 bis G − 1 | calculated | gezogene Stelle |

**Output Range:** ein Anlass mit Gewicht > 0.
**Example:** Startliste, G = 100, w_a = 2 555 591 991 ergibt r = 59. In Schlüsselreihenfolge sind die kum-Werte ernte 10, hafenmesse 35, hafenstreik 60, handelsabkommen 70, sturmsaison 90, zollstreit 100. Gezogen wird `hafenstreik`.

### faktor_dauer

The faktor_dauer formula is defined as:

`faktor_pm = f_min + f_schritt · zufall_bereich(w_f, ab_div(f_max − f_min, f_schritt) + 1)`
`dauer_s = d_min + d_schritt · zufall_bereich(w_d, ab_div(d_max − d_min, d_schritt) + 1)`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| f_min, f_max | int | 250 bis 3000, richtungstreu | data file | Faktorbereich des Anlasses |
| f_schritt | int | 1 bis 500, Start 50 | data file | Stufe; teilt die Spanne ohne Rest |
| d_min, d_max | int | 86 400 bis 604 800 | data file | Dauerbereich in s |
| d_schritt | int | 3600 bis 86 400, Start 21 600 | data file | Stufe (6 h); teilt die Spanne ohne Rest |
| w_f, w_d | int | 0 bis 2^32−1 | calculated | `zufall_wert` mit i = 2 und i = 3 |

**Output Range:** f_min bis f_max und d_min bis d_max, jeweils auf Stufen. Bei Minimum gleich Maximum ist der Wert fest.
**Example:** hafenstreik, 500 bis 700 in 50: 5 Stufen. w_f = 1 234 567 890 ergibt 1, also 550. Dauer 86 400 bis 216 000 in 21 600: 7 Stufen. w_d = 3 000 000 000 ergibt 4, also 172 800 s (2 Tage).

### abstand_plan

The abstand_plan formula is defined as:

`a_lo = rund_div(ereignis_takt_s · (1000 − streu_pm), 1000)`; `a_hi = rund_div(ereignis_takt_s · (1000 + streu_pm), 1000)`; `abstand_s = a_lo + zufall_bereich(w_t, a_hi − a_lo + 1)`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| ereignis_takt_s | int | 21 600 bis 259 200, Start 86 400 | data file | mittlerer Abstand der Planungen |
| streu_pm | int | 0 bis 900, Start 500 | data file | halbe Breite der Gleichverteilung |
| w_t | int | 0 bis 2^32−1 | calculated | `zufall_wert` mit i = 4 |

**Output Range:** mit Startwerten 43 200 bis 129 600 s, im Mittel 86 400. Etwa ein Ereignis beginnt je Spieltag, im 14-Tage-Test etwa 13. Mit 49 h Vorlauf und etwa 2 Tagen mittlerer Dauer sind im Mittel rund 4 von 12 Häfen gesperrt.
**Example:** w_t = 3 000 000 000, n = 86 401 ergibt 60 350, also `abstand_s` 103 550 s (28,8 h).

### ereignis_wirkung (Entwurfsrechnung, nicht zur Laufzeit)

The ereignis_wirkung formula is defined as:

`wirkung_teu = rund_div(aufkommen · (f − 1000) · (dauer_s − lag_s), 86 400 000)`; `lag_s = rund_div(T · 13, 24)`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| aufkommen | int | 140 bis 1400 | data file | TEU je Tag des Hafens (Fracht und Nachfrage) |
| f | int | 500 bis 1800 | data file | Faktor des Ereignisses |
| dauer_s | int | 86 400 bis 302 400 | calculated | Dauer des Ereignisses |
| T | int | 1800 bis 172 800 | calculated | mittlerer Entstehungsabstand bei f = 1000 (Fracht `abstand_s`) |
| lag_s | int | 0 bis 1,5 · T | calculated | mittlere Verzögerung bis zum ersten `fracht_entsteht` mit neuem Faktor |

**Output Range:** Mehrfracht (f > 1000) oder Minderfracht (f < 1000) aus dem Aufkommen in TEU. Die Anziehung wirkt sofort und kommt dazu. Bei Hamburg ändert f = 1600 den Umschlag um etwa +52 %, f = 600 um etwa −37 %.
**Example:** Hamburg, 480 TEU je Tag, T = 6300, `lag_s` 3412, f = 1600, 2 Tage: 565 TEU Mehrfracht. Dakar, 140 TEU je Tag, T = 21 600: im Mittel 3,25 h Verzögerung, höchstens 9 h. Bei einem Ereignis von 1 Tag ist das mehr als ein Drittel, darum ist die Mindestdauer 86 400 s.
**Dämpfung:** Paare am `deckel_teu` bekommen keine neue Ladung; ihr Anteil geht an die übrigen Ziele. Erst wenn alle 11 Paare eines Hafens voll sind, wirkt ein Schub gar nicht. `T_min_s` klemmt bei großen Häfen ab etwa f 1200 (Schanghai) bzw. 1360 (Rotterdam); dort wirkt ein Schub schwächer, eine Flaute voll. Eine Flaute wirkt bei kleinen Häfen bis zu 18 h über ihr Ende hinaus, weil Fracht den Abstand mit dem alten Faktor gezogen hat.

### Startliste der Anlässe

| Schlüssel | Richtung | Faktor (pm) | Dauer | Gewicht |
|---|---|---|---|---|
| ernte | Schub | 1300 bis 1700 | 1,5 bis 3 Tage | 10 |
| handelsabkommen | Schub | 1200 bis 1400 | 2 bis 3,5 Tage | 10 |
| hafenmesse | Schub | 1400 bis 1800 | 1 bis 2,5 Tage | 25 |
| hafenstreik | Flaute | 500 bis 700 | 1 bis 2,5 Tage | 25 |
| sturmsaison | Flaute | 500 bis 800 | 1 bis 2,5 Tage | 20 |
| zollstreit | Flaute | 650 bis 850 | 1,5 bis 3 Tage | 10 |

Mittlere Dauer etwa 2 Tage. Netto ändert sich das Welt-Aufkommen um etwa +1 %, also fast neutral.

**Weitere Startwerte:** `vorlauf_s` 176 400 (eine Stunde über `horizont_s`, damit auch eine Planung in der Startsekunde einer Prognose erst nach deren letztem Messpunkt beginnt), `nachlauf_s` 259 200 (3 Tage fürs Logbuch), `ereignis_takt_s` 86 400, `streu_pm` 500.

**Prüfung beim Laden** (ein Verstoß ist ein Datenfehler und wird nie still korrigiert). Wie bei Weltdaten Regel 13 meldet der Lader den ersten Verstoß mit Prüfnummer und, falls vorhanden, dem Schlüssel des Anlasses; der Kern lädt dann nicht, und es entsteht keine Welt (Entscheidung des Nutzers, 2026-11-15). Die Warnung aus Prüfung 7 geht nur ins Entwicklerprotokoll.
1. `vorlauf_s` > `horizont_s` (Vorgabe der Klasse B; Querprüfung nach Regel 6) und ≤ 604 800.
2. Je Anlass: gültige Richtung; 250 ≤ f_min ≤ f_max ≤ 3000; Schub f_min > 1000, Flaute f_max < 1000.
3. f_schritt 1 bis 500 und d_schritt 3 600 bis 86 400, und beide teilen ihre Spanne ohne Rest; d_min ≥ 86 400; d_max ≤ 604 800.
4. Gewichte ≥ 0, G zwischen 1 und 2^31, Schlüssel eindeutig.
5. `ereignis_takt_s` 21 600 bis 259 200, `streu_pm` 0 bis 900 und `a_lo` ≥ 1.
6. `nachlauf_s` ≥ 0, mindestens ein Hafen in den Weltdaten.
7. Nur eine Warnung: Es gibt keinen Schub oder keine Flaute mit Gewicht > 0.

**Kosten:** Etwa 3 Kern-Ereignisse je Spieltag (Planen, Beginn, Ende), dazu 5 Ziehungen je Planung. Gegen die Budgetgrenze von 26 000 Ereignissen je Tag ist das vernachlässigbar. Mittelbar steigt `fracht_entsteht` in einem Schub-Hafen, etwa Hamburg bei 1600 von 14 auf 22 je Tag; die Obergrenze aus Fracht und Nachfrage bleibt.

## Edge Cases

**Planen**
- **If kein Hafen frei ist**: Es entsteht kein Ereignis. k steigt um 1, alle fünf Ziehungen gelten als verbraucht, und die nächste Planung wird mit `abstand_s` geplant. Der Fehlerzähler bleibt unverändert, weil das ein erlaubter Zustand ist.
- **If in derselben Sekunde ein Ereignis endet und eine Planung läuft**: `ereignis_planen` (Phase 3) läuft vor `ereignis_ende` (Phase 4). Der endende Hafen ist bei dieser Planung noch gesperrt und erst ab der nächsten Planung wählbar.
- **If ein Hafen in den Regeldaten `aufkommen` 0 hat**: Er ist wählbar. Ein Ereignis wirkt dort nur über die Anziehung, also auf Fracht anderer Häfen mit diesem Ziel.
- **If die Planung mit k = 2^29 − 1 läuft**: Sie zieht und legt ihr Ereignis normal an, plant aber kein weiteres `ereignis_planen`. k bleibt 2^29 − 1, und der Fehlerzähler steigt um 1. Vor dem Ende der Spielzeit ist das unerreichbar (Formulas `ereignis_index`).

**Beginn und Ende**
- **If die Höchstzahl an Ereignissen je Spielsekunde ein `ereignis_beginn` in die nächste Sekunde schiebt**: Beginn ist die tatsächliche Sekunde (Regel 7). `ereignis_ende` wird zu `jetzt + dauer_s` geplant, also genau zum Ende des Faktors bei Fracht und Nachfrage. Wird ein `ereignis_planen` verschoben, plant es die nächste Planung und den Beginn ab der tatsächlichen Sekunde; die ganze folgende Kette rückt um diese Verschiebung nach hinten. Das Überschreiten der Höchstzahl ist ein Fehlerfall des Kerns (Fehlerzähler, CI schlägt an). Nur in diesem Fall kann ein Kontrollverlauf des Nachweises einen um eine Sekunde anderen Beginn sehen, weil Spieler- und KI-Ereignisse mitzählen; Ereignisse (klein) nimmt sich davon nicht aus (Entscheidung des Nutzers, 2026-11-15).
- **If `ereignis_beginn` und `nachfrage_wandel` um 00:00 Weltzeit in derselben Sekunde liegen**: Der Faktor gilt ab Phase 4, das Wachstum ab Phase 5. Beide wirken unabhängig, denn der Faktor multipliziert das jeweils aktuelle `aufkommen` (Fracht Formulas `nachfrage_faktor`).
- **If Fracht und Nachfrage `nachfrage_faktor` ablehnt**: Das Ereignis wird sofort Beendet, der Fehlerzähler steigt um 1, die Dauer im Zustand wird 0 (Ende = Beginn), und es wird kein `ereignis_ende` geplant. Es steht bis Beginn + `nachlauf_s` als Beendet in der Lesesicht und wird bei der ersten Planung danach entfernt. Weil kein `ereignis_ende` im Ereignisstrom steht, liest das Logbuch „Beendet“ für dieses Ereignis aus der Lesesicht. Das tritt nur auf, wenn Regel- oder Weltdaten nicht zum gespeicherten Ereignis passen, etwa beim Edge Case „Hafen unbekannt“.
- **If `nachlauf_s` 0 ist**: Ein beendetes Ereignis verschwindet sofort aus der Lesesicht und wird bei der nächsten Planung aus dem Zustand entfernt. Logbuch und Zeitraffer sehen es dann nur im Ereignisstrom.

**Prognose und Nachweis**
- **If eine Prognose in der Sekunde einer Planung startet, bevor diese gelaufen ist**: Der Fork zieht diese Planung mit dem Prognose-Seed. Das Ereignis beginnt 49 h später, also nach dem letzten Messpunkt bei 48 h. Die Prognose bleibt genau (Regel 6).
- **If ein Kontrollverlauf des Nachweises rechnet**: Er rechnet vom Zwischenstand mit dem Seed des Hauptverlaufs und sieht dieselben Ereignisse, weil keine Ziehung vom Netz abhängt (Regel 10). Spielt die KI-Reederei im Kontrollverlauf anders, ändert das kein Ereignis.

**Nachholen, Laden und Regeldaten**
- **If nach langer Abwesenheit viele Ereignisse nachgeholt werden**: Sie laufen einzeln in Schlüsselreihenfolge mit denselben Regeln wie live (Simulationskern Regel 20). Beim Öffnen stehen nur Ereignisse in der Lesesicht, deren Ende höchstens `nachlauf_s` zurückliegt. Ältere sieht der Spieler nur im Zeitraffer über den Ereignisstrom.
- **If ein Spielstand geladen wird**: Der Abschnitt `ereignisse` stellt k, die Ereignisliste und den Fehlerzähler wieder her. Die geplanten Ereignisse liegen im Terminkalender des Kerns. Fehlt der Abschnitt oder hat er eine unbekannte Version, gilt die Regel des Simulationskerns für unbekannte Abschnitte.
- **If beim Laden andere Regeldaten vorliegen**: Angekündigte und aktive Ereignisse behalten Hafen, Anlass, Faktor und Dauer, die bei ihrer Planung gezogen wurden. Neue Werte für `ereignis_takt_s`, `vorlauf_s` und die Anlassliste gelten ab der nächsten Planung; die schon geplante nächste Planung bleibt.
- **If der Anlass eines gespeicherten Ereignisses in den neuen Regeldaten fehlt**: Das Ereignis wirkt weiter. Die Richtung folgt aus dem gespeicherten Faktor (Regel 13). Die Lesesicht nennt statt des Anlasses den allgemeinen Sprachschlüssel dieser Richtung, `ereignis.richtung.schub` („Mehr Fracht“) bzw. `ereignis.richtung.flaute` („Weniger Fracht“).
- **If ein Ereignis einen Hafen nennt, den die Weltdaten nicht mehr kennen**: Beim Beginn lehnt Fracht ab, und es gilt der Edge Case „Fracht lehnt ab“. Ein angekündigtes Ereignis an einem solchen Hafen sperrt keinen anderen Hafen.

**Wechselwirkung mit Fracht**
- **If ein anderes System `nachfrage_faktor` für einen Hafen mit aktivem Ereignis ruft**: Im MVP ist Ereignisse (klein) der einzige Aufrufer. Ein zweiter Aufrufer in Stufe 1 braucht eine eigene Regel, sonst ersetzt sein Faktor den des Ereignisses still (Open Questions).
- **If alle Paare eines Hafens beim Schub am `deckel_teu` stehen**: Der Schub erzeugt dort keine zusätzliche Ladung, die Anziehung wirkt weiter auf andere Häfen. Das ist gewollt (Säule 4) und keine Fehlfunktion.
- **If eine Flaute endet**: Bei kleinen Häfen wirkt sie bis zum nächsten `fracht_entsteht` nach, höchstens etwa 18 h (Formulas `ereignis_wirkung`). Ereignisse plant dafür nichts neu.

## Dependencies

**Ereignisse (klein) hängt ab von**

| System | Art | Schnittstelle | Gegenstück |
| ---- | ---- | ---- | ---- |
| Simulationskern | hart | Stammobjekt Weltplan (Regel 16), Ereignisarten und Phasen, `zufall_wert`, `zufall_bereich`, `rund_div`, `ab_div`, Terminkalender, Zustand `ereignisse` (Regel 26), Ereignisstrom (Regel 24), Fork (Regel 25), Nachholen (Regel 20) | genannt (Interactions, „Ereignisse (klein)“) |
| Fracht und Nachfrage | hart | ruft `nachfrage_faktor(hafen, faktor_pm, dauer_s)`; Formel `nachfrage_faktor` und deren Ablehnungsregeln | genannt, Status Approved (Nachzug 2026-11-16) |
| Weltdaten | hart, nur Lesen | Häfen und Kennungen für die Hafenwahl (Regel 4); Prüfung „mindestens ein Hafen“ | genannt (Dependencies, Nachzug 2026-11-16); im Index unter „Depends On“ |
| Prognose | Wert | `horizont_s` für die Ladeprüfung `vorlauf_s > horizont_s` (Regel 6) | genannt bei `horizont_s` (Nachzug 2026-11-16); keine Schnittstelle |

**Von Ereignisse (klein) hängen ab**

| System | Art | Schnittstelle | Gegenstück |
| ---- | ---- | ---- | ---- |
| Spielstand | hart | Abschnitt `ereignisse` mit Version 1 (Regel 12) | genannt (`spielstand.md`, eigene Zeile, Nachzug 2026-11-16) |
| Prognose | indirekt | Zustand `ereignisse` läuft im Fork mit; angekündigte Ereignisse sind darum in jeder Prognose enthalten | keine Schnittstelle nötig |
| Nachweis | indirekt | Kontrollverläufe sehen dieselben Ereignisse (Regel 10) | keine Schnittstelle nötig |
| Zeitraffer, Rückkehr, Logbuch | weich | Ereignisstrom (`ereignis_planen`, `ereignis_beginn`, `ereignis_ende`) für die Klammer, Logbuch-Zusammenfassungen des Kerns für die Zeilen, Lesesicht Regel 13 nur für „Beendet“ ohne `ereignis_ende` | genannt (`zeitraffer-rueckkehr-logbuch.md`); Approved |
| Karte und Netzdarstellung, Entscheidungs-Oberfläche | weich, nur Lesen | Lesesicht Regel 13 | Approved |
| KI-Reederei | indirekt | verschobene Fracht wirkt über `offen(z)` auf die Linienwahl; liest weder Lesesicht noch Ankündigungen (Regel 13) | genannt (`ki-reederei.md` Dependencies, „indirekt“); Approved |

Der Systemindex sagt „Nichts hängt daran“. Das gilt für harte Kanten bis auf Spielstand, der jeden Zustand sichert. Die übrigen Kanten sind weich und nur lesend.

## Visual/Audio Requirements

`art-director` konsultiert. Das Zeichnen gehört Karte und Netzdarstellung sowie Zeitraffer, Rückkehr, Logbuch. Dieses GDD legt die Bedeutung fest. Alle dp-Werte sind Startwerte.

**Grundsatz** (Art Bible Abschnitte 1 bis 4): Ein Ereignis ist Orientierung, keine Warnung. Es hat Rang 4 wie die Beschriftung und ist in Knochen-Zwei `#C8C0B0` gezeichnet. Knochenweiß, Messing (nur Prognose), Zinnober (nur Engpass) und Hausfarbe (nur Besitz) werden nicht genutzt. Die Form sagt, wie es steht; die Farbe trägt keine Aussage. So bleibt alles in Graustufen und bei Farbfehlsicht lesbar.

| Element | Darstellung | Bedeutung |
| ---- | ---- | ---- |
| Winkel | stumpfer, gerundeter Winkel von etwa 120 Grad, 1,5 dp Strich, so hoch wie die x-Höhe der Beschriftung, direkt vor dem Hafennamen (Entscheidung des Nutzers: Variante B) | nach oben Schub (mehr Fracht), nach unten Flaute (weniger Fracht) |
| Grundstrich | waagrechter Strich von 1,5 dp unter dem Winkel | Ereignis ist aktiv; ohne Grundstrich ist es angekündigt |
| Zeitraffer-Klammer | Klammer von 2 dp im Logstreifen von Beginn bis Ende, Winkel am Beginn, höchstens zwei Spuren; was nicht passt, steht im Logbuch | Ereignis war während der Abwesenheit aktiv |

- Spitze Winkel unter 90 Grad sind Kerbe und Engpass vorbehalten („Ecke heißt Aussage“). Darum ist dieser Winkel ausdrücklich stumpf.
- Auf der Karte stehen weder Zahl noch Anlassname, und es gibt keine Bewegung. Die Marke setzt nicht einmal beim Öffnen ein. Die Wirkung zeigen weiter Frachtpunkte und Abstand (Fracht und Nachfrage); die Marke erklärt sie nur („Abzählen statt Färben“).
- Wird ein Name gekürzt oder umbrochen, bleibt der Winkel stehen. Im Brennpunkt liegen Marken außerhalb des Fokus unter der Abdeckung wie die übrige Beschriftung.
- Ankündigungen erscheinen im Zeitraffer nicht, weil sie Gegenwart sind. Sie stehen auf der Karte und im Rückkehr-Logbuch.

**Audio:** Im MVP spielt Ereignisse (klein) keinen Ton (Entscheidung des Nutzers). Rund drei Anlässe am Tag würden Dauerunruhe erzeugen, ein Ereignis verlangt keine Handlung, und bei Fracht gilt dieselbe Regel. Ob die Rückkehr-Zusammenfassung später einen leisen Ton bekommt, entscheidet `audio-director` beim System Audio (Alpha).

## Game Feel

- **Vorsorge lohnt:** Der Moment ist „Die Messe kommt, und meine Linie steht schon“. Weil die Ankündigung 49 h vorher steht und die Prognose sie genau mitrechnet, sieht der Spieler bei einem kurzen Besuch, ob eine Maßnahme vor dem Beginn lohnt (Säule 4).
- **Sichtbarkeit beim Öffnen:** Eine Ankündigung ist beim ersten Bild nach dem Öffnen da, ohne Antippen und ohne Animation. Mit 49 h Vorlauf und Besuchen etwa alle paar Stunden sieht jeder Besuch die Ankündigung mindestens eines Ereignisses, bevor es beginnt.
- **Spürbare Wirkung:** Ein Schub muss innerhalb eines Ereignisses sichtbar mehr Frachtpunkte ergeben. Bei Hamburg greift der neue Faktor im Mittel nach knapp 1 h, bei Dakar nach gut 3 h (Formulas `ereignis_wirkung`). Bei 1 Tag Mindestdauer bleibt also der größte Teil des Ereignisses wirksam.
- **Keine Hektik:** Ein Ereignis zwingt nie zu sofortigem Handeln. Es verschiebt Nachfrage, es zerstört nichts, und nach dem Ende ist alles wie vorher. Die Ruhe des Bilds bleibt (Art Bible Prinzip 3).
- **Lesbarkeit der Ursache:** Läuft eine Linie leer oder wächst ein Frachtberg, soll der Spieler die Ursache am Hafennamen ablesen können, ohne ein Menü zu öffnen.

## UI Requirements

`ux-designer` nicht befragt, weil der Lean-Modus läuft. Die Gestaltung legt der UX-Spec fest; dieses GDD legt Inhalt und Wortlaut fest.

| Ort | Inhalt | Regel |
| ---- | ---- | ---- |
| Karte | Winkel am Hafennamen, mit Grundstrich, wenn aktiv (Visual/Audio) | ohne Zahl, ohne Anlassname, ohne Antippen sichtbar |
| Hafen-Panel | Ereigniszeile über den übrigen Hafendaten: Winkel, Anlassname, „mehr Fracht“ bzw. „weniger Fracht“; „beginnt in 30 h (Di 14:00) · 2 Tage“ bzw. „endet in 20 h (Mi 10:00)“; „Nachfrage +60 %“ bzw. „Nachfrage −45 %“ | Prozent = `(faktor_pm − 1000) / 10`, auf ganze Prozent gerundet mit `rund_div`; „beginnt in“ und „endet in“ bis 72 h in ganzen Stunden („30 h“), darüber in Tagen und Stunden; die Dauer immer in Tagen und Stunden („2 Tage“, „1 Tag 18 h“), was die 6-h-Stufen von `d_schritt` genau zeigt; Weltzeit wie im übrigen Spiel |
| Logbuch | drei Eintragsarten mit Winkel-Glyphe und Weltzeit: „Angekündigt: Hafenmesse in Hamburg, mehr Fracht ab Di 14:00 für 2 Tage“, „Begonnen: …, mehr Fracht bis Do 14:00“, „Beendet: …, Fracht wieder normal“; bei einer Flaute zusätzlich „wirkt einige Stunden nach“, weil die Nachwirkung von der Hafengröße abhängt (bis etwa 18 h nur bei kleinen Häfen) | Quelle sind die Logbuch-Zusammenfassungen des Kerns (Zeitraffer, Rückkehr, Logbuch, Regel 18); nur „Beendet“ ohne `ereignis_ende` (Edge Cases) schreibt das Logbuch aus der Lesesicht (Regel 13) |
| Zeitraffer | Klammer im Logstreifen (Visual/Audio) | keine Ankündigungen |

- **Vorleser:** Der Winkel wird gesprochen, nicht nur gezeigt: „Hafenmesse, mehr Fracht, beginnt in 30 Stunden“. Das Zeichen allein trägt für Vorleser keine Bedeutung.
- **Texte:** alle über Sprachschlüssel: je Anlass ein Name, dazu `ereignis.richtung.schub` und `ereignis.richtung.flaute`, Satzbausteine für die drei Logbuch-Arten und für „beginnt in“ bzw. „endet in“.
- **Keine Bedienung:** Ereignisse haben keinen Knopf und kein Kommando. Der Spieler kann sie weder auslösen noch verschieben noch ausblenden.

📌 **UX Flag — Ereignisse (klein):** Das System hat UI-Anforderungen. In der Pre-Production mit `/ux-design` die Specs für Karte, Hafen-Panel und Logbuch um die Ereignisse ergänzen, bevor Epics entstehen.

## Cross-References

| Stelle in diesem GDD | Bezug | Inhalt | Status |
| ---- | ---- | ---- | ---- |
| Regeln 1, 2, 3, 11, 12, 14; Formulas | `design/gdd/simulationskern.md` Regeln 5, 7, 8, 9, 16, 20, 24, 25, 26; `zufall_wert`, `zufall_bereich`, `rund_div`, `ab_div` | Stammobjekt, Phasen, Zufall, Determinismus, Zustand, Ereignisstrom, Fork, Nachholen | vorhanden |
| Regeln 7, 8; Formulas `ereignis_wirkung`; Edge Cases | `design/gdd/fracht-und-nachfrage.md` Regel 6, Formeln `nachfrage_faktor` und `abstand_s`, `deckel_teu`, `T_min_s`, Edge Cases Faktoren, AC-21 bis AC-24, Fixture `FN-Welt12`, `ZW-Stub` | Schnittstelle und Wirkung des Faktors | vorhanden; Status dort Approved |
| Regeln 4, 6; Overview | `design/gdd/prognose.md` Regeln 4 und 6, `horizont_s` | Prognose-Seed, Horizont 48 h | vorhanden |
| Regel 10; Edge Cases | `design/gdd/nachweis.md` Regeln 5 und 11; Simulationskern Regel 17 | Kontrollverlauf, Rest „Zusammenspiel/Markt“ | vorhanden |
| Regel 4; Formulas Prüfung beim Laden | `design/gdd/weltdaten.md` Regeln 4, 5, 13 | Hafen-Kennungen, Reihenfolge, Meldung eines Datenfehlers | vorhanden; Ereignisse dort genannt |
| Regel 12; Edge Cases | `design/gdd/spielstand.md` Dependencies, Zeile Ereignisse (klein) | eigener Abschnitt `ereignisse`, Version 1 | vorhanden |
| Interactions | `design/gdd/brennpunkte-und-massnahmen.md` | Ereignis ist kein Brennpunkt | vorhanden, kein Nachzug |
| Visual/Audio, UI | `design/art/art-bible.md` Abschnitte 1 bis 4 | Palette, Prinzip 3, „Ecke heißt Aussage“, Farbfehlsicht | vorhanden |
| Overview | `design/gdd/game-concept.md` MVP-Punkt 12, Risiko „nicht mehr wirklich viel Neues“ | Zweck des Systems | vorhanden |

## Acceptance Criteria

`qa-lead` konsultiert; Zahlen nachgerechnet, nicht ausgeführt, weil es noch keinen Code gibt.

**Testvoraussetzungen**

- **Fixture `FN-Welt12`** aus `tests/fixtures/fracht_und_nachfrage/` wird mitbenutzt: 12 Häfen mit den Kennungen 1 bis 12 (1 Hamburg, 2 Rotterdam, 3 New York, 4 Savannah, 5 Santos, 6 Buenos Aires, 7 Dakar, 8 Durban, 9 Singapur, 10 Schanghai, 11 Sydney, 12 Perth).
- **Regeldaten `EV-R0`** sind die Startwerte aus Formulas: Startliste der Anlässe, `vorlauf_s` 176 400, `nachlauf_s` 259 200, `ereignis_takt_s` 86 400, `streu_pm` 500, `f_schritt` 50, `d_schritt` 21 600; `horizont_s` der Prognose 172 800. Anlässe in Schlüsselreihenfolge mit kum-Werten bei G = 100: ernte 10, hafenmesse 35, hafenstreik 60, handelsabkommen 70, sturmsaison 90, zollstreit 100.
- **`ZW-Stub`** ersetzt `zufall_wert` in allen Logic-ACs, definiert wie in Fracht und Nachfrage: eine reine Funktion von (`quelle`, Ereignisart, Index). Zuerst gilt die Tabelle des jeweiligen ACs, sonst der Rückfallwert `w = (index · 2654435761 + quelle · 40503 + art_nr · 97) mod 2^32`. Er protokolliert jeden Aufruf und hängt nicht von der Aufrufreihenfolge ab. Echte Seeds nutzt nur AC-7, als Testvektor aus dem Spike.
- **`FN-Double`** ersetzt in Logic-ACs Fracht und Nachfrage. Er protokolliert jeden Aufruf `nachfrage_faktor(hafen, faktor_pm, dauer_s)` mit Sekunde und Phase und nimmt jeden Aufruf an, sofern ein AC keine Ablehnung vorgibt.
- **Test-Seams**, die die Implementierung bereitstellen muss: `ereignisse_setzen(k, naechste_planung, liste, F)` nur für Tests; Lesezugriff auf k, den Fehlerzähler F dieses Systems und den Terminkalender; ein Schalter, der nur im Test-Fork `ereignis_planen` abschaltet (AC-26); eine einstellbare Höchstzahl an Ereignissen je Sekunde im Kern (AC-30).
- **Zeiten und Größen:** S = 1 794 096 000 liegt auf 00:00 Weltzeit (S mod 86 400 = 0, wie `T_W` in Wirtschaft und Abrechnung). W ist die `quelle` des Weltplans, P die Zustandsprüfsumme. Zustände werden am Ende der genannten Sekunde gelesen. „Gesperrt“ heißt: Der Hafen hat ein angekündigtes oder aktives Ereignis. „Datenfehler“ heißt: Der Lader meldet den ersten Verstoß mit Prüfnummer, der Kern lädt nicht, es entsteht keine Welt, und kein Wert wird korrigiert.
- **Testorte:** Logic in `tests/unit/ereignisse/`, Integration in `tests/integration/ereignisse/`.
- **`ereignis_wirkung` bekommt bewusst kein AC.** Die Formel ist eine Entwurfsrechnung und läuft nicht zur Laufzeit; die TEU entstehen stochastisch in Fracht und Nachfrage, gedämpft durch `deckel_teu` und `T_min_s`. Ein AC dazu würde Fracht testen. Die Wirkung des Faktors sichern Fracht AC-21 bis AC-24 und hier AC-29; die Plausibilität gehört in den Playtest bei Prüfpunkt A.

**Formeln**

- **AC-1** (Logic, `ereignis_index`) **GIVEN** `EV-R0` und `ZW-Stub`, **WHEN** die Planung k läuft, **THEN** ruft sie `zufall_wert` genau fünfmal auf, mit den Indizes 8k bis 8k + 4 in dieser Reihenfolge und nie mit 8k + 5 bis 8k + 7. Es gilt: (k 0, i 0) ergibt 0, (0, 4) ergibt 4, (1, 0) ergibt 8, (5, 3) ergibt 43 und (536 870 911, 4) ergibt 4 294 967 292. Über die Planungen 0 bis 99 steigt der Index streng.
- **AC-2** (Logic, `hafen_wahl`, Regel 4) **GIVEN** `FN-Welt12`, **WHEN** die Hafenwahl mit w_h und der freien Liste F rechnet, **THEN** gilt die Tabelle.

| w_h | F | n_f | Index | Hafen | Prüfpunkt |
| ---- | ---- | ---- | ---- | ---- | ---- |
| 2 555 591 991 | 4–12 (1, 2, 3 gesperrt) | 9 | 5 | 9 Singapur | Beispiel aus Formulas |
| 0 | 4–12 | 9 | 0 | 4 Savannah | Untergrenze |
| 2^32 − 1 | 4–12 | 9 | 8 | 12 Perth | Obergrenze |
| 2 147 483 648 | 1–12, Dakar mit `aufkommen` 0 | 12 | 6 | 7 Dakar | Edge Case „aufkommen 0 ist wählbar“ |
| beliebig | nur 4 | 1 | 0 | 4 Savannah | ein freier Hafen |

- **AC-3** (Logic, `anlass_wahl`) **GIVEN** `EV-R0` mit G = 100, **WHEN** die Anlasswahl mit w_a rechnet, **THEN** gilt die Tabelle.

| w_a | r | Anlass | Prüfpunkt |
| ---- | ---- | ---- | ---- |
| 2 555 591 991 | 59 | hafenstreik | Beispiel aus Formulas |
| 0 | 0 | ernte | Untergrenze |
| 429 496 729 | 9 | ernte | letzte Stelle von ernte |
| 429 496 730 | 10 | hafenmesse | Schlüsselreihenfolge |
| 2 576 980 377 | 59 | hafenstreik | letzte Stelle von hafenstreik |
| 2 576 980 378 | 60 | handelsabkommen | Grenze |
| 2^32 − 1 | 99 | zollstreit | Obergrenze |

- **AC-4** (Logic, `anlass_wahl`, Gewicht 0) **GIVEN** `EV-R0`, aber `handelsabkommen` mit Gewicht 0; damit G = 90 und kum ernte 10, hafenmesse 35, hafenstreik 60, handelsabkommen 60, sturmsaison 80, zollstreit 90, **WHEN** die Anlasswahl mit w_a 2 863 311 531 (r = 60) und 2 863 311 530 (r = 59) rechnet, **THEN** ist das Ergebnis `sturmsaison` bzw. `hafenstreik`. Über 1000 Rückfallwerte des `ZW-Stub` wird `handelsabkommen` nie gezogen.
- **AC-5** (Logic, `faktor_dauer`) **GIVEN** den Anlass `hafenstreik` (500 bis 700 in 50, 5 Stufen; 86 400 bis 216 000 in 21 600, 7 Stufen), **WHEN** Faktor und Dauer gezogen werden, **THEN** gilt: w_f 1 234 567 890 ergibt 550, w_f 0 ergibt 500, w_f 2^32 − 1 ergibt 700; w_d 3 000 000 000 ergibt 172 800, w_d 0 ergibt 86 400, w_d 2^32 − 1 ergibt 216 000. Ein Testanlass mit f_min = f_max = 600 ergibt für jedes w_f 600.
- **AC-6** (Logic, `abstand_plan`) **GIVEN** `ereignis_takt_s` 86 400 und `streu_pm` 500, also a_lo 43 200, a_hi 129 600, n 86 401, **WHEN** der Abstand mit w_t gezogen wird, **THEN** gilt: w_t 3 000 000 000 ergibt 103 550, w_t 0 ergibt 43 200, w_t 2^32 − 1 ergibt 129 600. Mit `streu_pm` 0 ist `abstand_s` für jedes w_t 86 400.
- **AC-7** (Logic, alle Formeln, echter `zufall_wert`) **GIVEN** `FN-Welt12`, `EV-R0` und den echten `zufall_wert` mit dem festen Welt-Seed der Spike-Fixture, **WHEN** die Planungen k = 0, 1 und 2 laufen, **THEN** stimmen die 15 w-Werte und die drei Tupel (Hafen, Anlass, Faktor, Dauer, Abstand) mit dem Testvektor aus dem Spike überein. Bis der Spike die Werte einträgt, ist dieses AC offen.

**Core Rules**

- **AC-8** (Logic, Regeln 1 und 9) **GIVEN** `FN-Welt12` und `EV-R0`, **WHEN** die Welt in Sekunde S angelegt wird, **THEN** gibt es genau ein Stammobjekt Weltplan mit Besitzer 0 und Bereich 1, seine `quelle` ist größer als die jedes Hafens, k ist 0, die Liste ist leer, F ist 0, und `ereignis_planen` ist für S geplant. Am Ende von S steht (W, 0) als Angekündigt im Zustand, mit Beginn S + 176 400.
- **AC-9** (Logic, Regel 2) **GIVEN** die Registrierung der Ereignisarten im Kern, **WHEN** sie gelesen wird, **THEN** hat `ereignis_planen` Phase 3, `ereignis_beginn` und `ereignis_ende` haben Phase 4.
- **AC-10** (Logic, Regel 3, alle Formeln) **GIVEN** `FN-Welt12`, `EV-R0`, k = 5, angekündigte Ereignisse an den Häfen 1, 2 und 3 und `ZW-Stub` mit Index 40 → 2 555 591 991, 41 → 2 555 591 991, 42 → 1 234 567 890, 43 → 3 000 000 000, 44 → 3 000 000 000, **WHEN** in S `ereignis_planen` mit k = 5 läuft, **THEN** entsteht (W, 5) mit Hafen 9 Singapur, Anlass `hafenstreik`, Faktor 550, Beginn S + 176 400, Dauer 172 800, Zustand Angekündigt; k ist 6; `ereignis_planen` ist für S + 103 550 und `ereignis_beginn` (W, 5) für S + 176 400 geplant; der Stub zeigt genau die Indizes 40 bis 44; F bleibt unverändert.
- **AC-11** (Logic, Regeln 3 und 4, Edge Case „kein Hafen frei“) **GIVEN** alle 12 Häfen gesperrt, k = 7 und w_t (Index 60) = 0, **WHEN** in S geplant wird, **THEN** entsteht kein Ereignis, die Liste bleibt gleich, k ist 8, die nächste Planung liegt bei S + 43 200, der Stub zeigt die Indizes 56 bis 60, und F bleibt unverändert. Ein Vergleichslauf mit freiem Hafen 4 zeigt dasselbe Stub-Protokoll und dieselbe nächste Planung.
- **AC-12** (Logic, Regel 4, Edge Case „Ende und Planung in derselben Sekunde“) **GIVEN** Hafen 1 Aktiv mit `ereignis_ende` bei S, die Häfen 2, 3 und 5 bis 12 gesperrt, nur Hafen 4 frei, **WHEN** in S geplant wird, **THEN** liegt das neue Ereignis für jedes w_h an Hafen 4, am Ende von S ist das Ereignis an Hafen 1 Beendet, und bei der nächsten Planung ist Hafen 1 der einzige freie Hafen und wird gewählt.
- **AC-13** (Logic, Regel 5) **GIVEN** `EV-R0` und die Rückfallwerte des `ZW-Stub`, **WHEN** 2000 Planungen laufen und vor jeder Planung alle Häfen frei sind, **THEN** hat jedes Ereignis einen Anlass mit Gewicht > 0; ein Schub hat einen Faktor von 1001 bis 3000, eine Flaute von 250 bis 999; (faktor − f_min) mod 50 = 0 und (dauer − d_min) mod 21 600 = 0; Faktor und Dauer liegen im Bereich ihres Anlasses.
- **AC-14** (Logic, Regel 7) **GIVEN** den Zustand nach AC-10, **WHEN** S + 176 400 erreicht ist, **THEN** ist (W, 5) Aktiv, `FN-Double` hat in Phase 4 genau einen Aufruf `nachfrage_faktor(9, 550, 172800)` protokolliert, `ereignis_ende` (W, 5) ist für S + 349 200 geplant, und F bleibt unverändert.
- **AC-15** (Logic, Regel 7, Edge Case „Fracht lehnt ab“) **GIVEN** AC-14, aber `FN-Double` lehnt ab, **WHEN** S + 176 400 läuft, **THEN** ist (W, 5) am Ende der Sekunde Beendet mit Dauer 0 und Ende S + 176 400, F ist um 1 gestiegen, für (W, 5) ist kein `ereignis_ende` geplant, es folgt kein weiterer Aufruf bei `FN-Double`, und Hafen 9 ist bei der nächsten Planung frei. (W, 5) steht bis S + 435 599 in der Lesesicht und ist nach der ersten Planung ab S + 435 600 aus dem Zustand entfernt.
- **AC-16** (Logic, Regel 8, Edge Case `nachlauf_s` 0) **GIVEN** AC-14 und Planungen alle 86 400 s, **WHEN** S + 349 200 läuft, **THEN** ist (W, 5) Beendet, Hafen 9 ist frei, und `FN-Double` protokolliert in dieser Sekunde keinen Aufruf. (W, 5) steht am Ende von S + 608 399 in der Lesesicht und ab S + 608 400 nicht mehr. Im Zustand steht es bis zur ersten Planung mit jetzt ≥ S + 608 400 und ist nach dieser Planung entfernt. Mit `nachlauf_s` 0 ist (W, 5) ab S + 349 200 nicht mehr in der Lesesicht, wird bei der nächsten Planung entfernt, und `ereignis_ende` steht weiter im Ereignisstrom.
- **AC-17** (Integration, Regel 10) **GIVEN** zwei Läufe mit demselben Seed, `FN-Welt12`, `EV-R0` und echter Fracht und Nachfrage über 14 Tage (1 209 600 s); Lauf A ohne Kommandos, Lauf B mit drei eröffneten Linien, Schiffskäufen und aktiver KI-Reederei; in keinem Lauf wird die Höchstzahl je Sekunde erreicht, **WHEN** beide Läufe enden, **THEN** ist der Abschnitt `ereignisse` in beiden bytegleich, die Folge (Sekunde, Art, Kennung) der drei Ereignisarten im Ereignisstrom ist gleich, und P unterscheidet sich zwischen A und B.
- **AC-18** (Integration, Regel 11) **GIVEN** denselben Seed und dieselben Kommandos, **WHEN** ein Lauf über 14 Tage zweimal im selben Prozess und einmal in einem frischen Prozess läuft, **THEN** sind P und der Abschnitt `ereignisse` in allen drei Läufen gleich.
- **AC-19** (Logic, Regel 12) **GIVEN** den Zustand nach AC-10, **WHEN** der Abschnitt `ereignisse` serialisiert wird, **THEN** enthält er Version 1, `quelle` W, k 6, die nächste Planung S + 103 550, die 4 Ereignisse nach Kennung aufsteigend mit Kennung, Hafen, Anlass, Faktor, Beginn, Dauer und Zustand, und F.
- **AC-20** (Logic, Regel 13) **GIVEN** den Zustand nach AC-10, **WHEN** die Lesesicht gelesen wird, **THEN** zeigt (W, 5) Hafen 9, den Sprachschlüssel von `hafenstreik`, Richtung Flaute mit `ereignis.richtung.flaute`, Faktor 550, Beginn S + 176 400, Ende S + 349 200 und Zustand Angekündigt. Je Hafen zeigen 1, 2, 3 und 9 ihr Ereignis, alle anderen einen leeren Wert. Ein Prognose-Fork, der in S nach der Planung startet, liefert dieselbe Lesesicht.
- **AC-21** (Logic, Regel 14) **GIVEN** AC-10, **WHEN** die Zeit bis S + 349 200 läuft, **THEN** enthält der Ereignisstrom diese vier Einträge als Teilfolge in dieser Reihenfolge: `ereignis_planen` in S (k 5), `ereignis_planen` in S + 103 550 (k 6), `ereignis_beginn` (W, 5) in S + 176 400 und `ereignis_ende` (W, 5) in S + 349 200. Andere Einträge dürfen dazwischen stehen, etwa die Planung k 7 (spätestens S + 233 150), `ereignis_beginn` (W, 6) in S + 279 950 oder Beginn und Ende an den Häfen 1 bis 3. Für (W, 5) stehen genau ein `ereignis_beginn` und genau ein `ereignis_ende` im Strom.

**Ladeprüfungen**

- **AC-22** (Logic, Prüfung 1, Regel 6) **GIVEN** `EV-R0` mit `horizont_s` 172 800, **WHEN** die Regeldaten mit `vorlauf_s` 172 800, 172 801, 604 800 oder 604 801 geladen werden, **THEN** sind 172 800 und 604 801 ein Datenfehler mit Prüfnummer 1; 172 801 und 604 800 werden angenommen.
- **AC-23** (Logic, Prüfungen 2 bis 6) **GIVEN** `EV-R0` mit genau einer Änderung, **WHEN** die Regeldaten geladen werden, **THEN** gilt die Tabelle; „Fehler“ ist ein Datenfehler mit der genannten Prüfnummer.

| Prüfung | Änderung | Ergebnis |
| ---- | ---- | ---- |
| 2 | ein Anlass mit Richtung „steigt“ | Fehler |
| 2 | hafenmesse mit f_min 1000 | Fehler |
| 2 | zollstreit mit f_max 1000 | Fehler |
| 2 | hafenstreik mit f_min 700 und f_max 500 | Fehler |
| 2 | hafenstreik mit f_min 249 (Schritt 1) | Fehler |
| 2 | hafenstreik mit f_min 250 (Schritt 50) | angenommen |
| 2 | ernte mit f_max 3000 (Schritt 50) | angenommen |
| 2 | ernte mit f_max 3001 (Schritt 1) | Fehler |
| 3 | hafenstreik mit f_schritt 30 (200 mod 30 ≠ 0) | Fehler |
| 3 | f_schritt 0 oder d_schritt 0 | Fehler |
| 3 | f_schritt 501 oder d_schritt 3 599 bzw. 86 401 | Fehler |
| 3 | ernte mit f_schritt 400 (Spanne 400), hafenstreik mit d_schritt 43 200 (Spanne 129 600) | angenommen |
| 3 | hafenstreik mit d_schritt 50 000 | Fehler |
| 3 | d_min 64 800 (d_schritt 21 600) | Fehler |
| 3 | d_max 626 400 | Fehler |
| 4 | ein Gewicht −1 | Fehler |
| 4 | alle Gewichte 0 (G = 0) | Fehler |
| 4 | Schlüssel `ernte` doppelt | Fehler |
| 5 | `ereignis_takt_s` 21 599 oder 259 201 | Fehler |
| 5 | `ereignis_takt_s` 21 600 mit `streu_pm` 900 | angenommen |
| 5 | `streu_pm` 901 | Fehler |
| 6 | `nachlauf_s` −1 | Fehler |
| 6 | `nachlauf_s` 0 | angenommen |
| 6 | Weltdaten ohne Hafen | Fehler |

- **AC-24** (Logic, Prüfung 7) **GIVEN** `EV-R0`, aber alle Flauten mit Gewicht 0 (im zweiten Fall alle Schübe), **WHEN** die Regeldaten geladen werden, **THEN** werden sie in beiden Fällen angenommen, und genau eine Warnung steht im Entwicklerprotokoll.

**Integration**

- **AC-25** (Integration, Regel 10, Nachweis) **GIVEN** einen Hauptverlauf über 7 Tage mit Seed, `FN-Welt12`, `EV-R0`, einem Spielereingriff X an Tag 3 und aktiver KI-Reederei, dazu einen Kontrollverlauf vom Zwischenstand vor X mit dem Seed des Hauptverlaufs ohne X; mindestens ein KI-Kommando unterscheidet sich zwischen den Verläufen, und die Höchstzahl je Sekunde wird nie erreicht, **WHEN** beide Verläufe bis Tag 7 rechnen, **THEN** hat jedes Ereignis, das im Fenster angekündigt, aktiv oder beendet ist, in beiden Verläufen dieselbe Kennung, denselben Hafen, Anlass, Faktor, Beginn und dieselbe Dauer, und der Abschnitt `ereignisse` ist am Ende bytegleich.
- **AC-26** (Integration, Regel 6, Edge Case „Prognose in der Planungssekunde“) **GIVEN** einen Hauptverlauf mit `ereignis_planen` für Sekunde Sp und eine Prognose, die in Sp vor Phase 3 startet, **WHEN** die Prognose bis zum letzten Messpunkt Sp + 172 800 rechnet, **THEN** gilt: (a) Jedes im Fork entstandene Ereignis, auch (W, k) mit Prognose-Seed, beginnt bei Sp + 176 400 oder später. (b) Jedes Ereignis im Fork mit Beginn ≤ Sp + 172 800 stand schon zu Beginn von Sp im Hauptzustand, mit gleichem Tupel. (c) Alle Messpunkte sind gleich denen eines zweiten Forks mit abgeschaltetem `ereignis_planen`.
- **AC-27** (Integration, Edge Case „Nachholen“) **GIVEN** einen Zwischenstand Z ohne Spielerkommandos, **WHEN** Lauf A von Z 14 Tage live Sekunde für Sekunde rechnet und Lauf B dieselben 14 Tage in einem Aufruf nachholt, **THEN** sind P, der Abschnitt `ereignisse` und die Folge der drei Ereignisarten im Ereignisstrom gleich, und die Lesesicht enthält nach dem Nachholen nur angekündigte oder aktive Ereignisse und beendete mit Ende + 259 200 > jetzt.
- **AC-28** (Integration, Regel 12, Edge Case „Spielstand laden“) **GIVEN** den Verlauf aus AC-10, gespeichert in S + 200 000, mit (W, 5) Aktiv und (W, 6) Angekündigt, **WHEN** der Spielstand in eine frische Instanz geladen wird und bis S + 1 209 600 weiterrechnet, **THEN** sind k, die Liste, F und die nächste Planung gleich wie vor dem Speichern, der Terminkalender enthält `ereignis_ende` (W, 5) bei S + 349 200 und `ereignis_beginn` (W, 6) bei S + 279 950, und P am Ende ist gleich dem P eines ununterbrochenen Laufs.
- **AC-29** (Integration, Regel 2, Edge Case „Beginn um 00:00“) **GIVEN** echte Fracht und Nachfrage, in Sekunde T (00:00 Weltzeit) `ereignis_beginn` für Hamburg mit Faktor 1600 und Dauer 86 400 sowie `nachfrage_wandel` und `fracht_entsteht` für Hamburg in derselben Sekunde, **WHEN** T läuft, **THEN** ist die Reihenfolge Phase 4, 5, 10, `fracht_entsteht` rechnet mit f = 1600 auf dem `aufkommen` nach dem Wachstum, und ab T + 86 400 gilt f = 1000, ohne dass Ereignisse (klein) Fracht aufruft.

**Weitere Edge Cases und Kosten**

- **AC-30** (Logic, Edge Case „Höchstzahl je Sekunde“) **GIVEN** AC-10, eine Höchstzahl von 1 Ereignis je Sekunde (Test-Seam) und ein anderes Kern-Ereignis mit kleinerem Schlüssel bei S + 176 400, **WHEN** die Zeit läuft, **THEN** läuft `ereignis_beginn` (W, 5) in S + 176 401, der Beginn im Zustand ist S + 176 401, `FN-Double` protokolliert `(9, 550, 172800)` in S + 176 401, `ereignis_ende` ist für S + 349 201 geplant, und der Fehlerzähler des Kerns ist gestiegen. Läuft stattdessen `ereignis_planen` k 5 durch die Höchstzahl erst in S + 1, liegen die nächste Planung bei S + 103 551 und der Beginn von (W, 5) bei S + 176 401.
- **AC-31** (Logic, Edge Case „Planung mit k = 2^29 − 1“) **GIVEN** k = 536 870 911 und einen freien Hafen, **WHEN** diese Planung läuft, **THEN** nutzt sie die Indizes 4 294 967 288 bis 4 294 967 292, legt ihr Ereignis normal an, plant kein weiteres `ereignis_planen`, k bleibt 536 870 911, und F ist um genau 1 gestiegen.
- **AC-32** (Integration, Edge Cases „andere Regeldaten“ und „Anlass fehlt“) **GIVEN** einen Spielstand mit (W, 5) angekündigt (hafenstreik, 550, 172 800) und der nächsten Planung bei S + 103 550, geladen mit Regeldaten ohne `hafenstreik` und mit `ereignis_takt_s` 43 200, **WHEN** die Zeit läuft und w_t dieser Planung 3 000 000 000 ist, **THEN** nennt die Lesesicht für (W, 5) den Sprachschlüssel `ereignis.richtung.flaute`, der Beginn ruft `nachfrage_faktor(9, 550, 172800)`, die Planung läuft bei S + 103 550, und die folgende liegt bei S + 155 325 (a_lo 21 600, n 43 201, Zug 30 175).
- **AC-33** (Integration, Edge Case „Hafen unbekannt“) **GIVEN** einen Spielstand mit einem angekündigten Ereignis an Hafen 12, geladen mit Weltdaten ohne Hafen 12, sonst kein Hafen gesperrt, **WHEN** die nächste Planung und danach der Beginn des Ereignisses laufen, **THEN** ist bei der Planung n_f = 11, und beim Beginn lehnt die echte Fracht ab: Das Ereignis wird Beendet, F steigt um 1, und kein `ereignis_ende` ist geplant.
- **AC-34** (Logic, Kosten) **GIVEN** `EV-R0` und einen `ZW-Stub`, der für jeden Abstandsindex 8k + 4 den Wert 0 liefert (immer 43 200 s), **WHEN** 14 Tage ab S laufen (bis S + 1 209 599), **THEN** gibt es genau 28 `ereignis_planen` bei S + 43 200 · j für j = 0 bis 27, am Ende ist k = 28, jeder Spieltag enthält genau 2 Planungen, und es gibt höchstens 28 `ereignis_beginn` und 28 `ereignis_ende`, zusammen höchstens 84 Kern-Ereignisse dieses Systems. Dieses AC misst keine Zeit.
- **AC-35** (UI, UI Requirements, Visual/Audio) **GIVEN** den Zustand nach AC-10 in S + 72 000 mit Wochentag und Uhrzeit der Weltzeit, **WHEN** Hafen-Panel von Singapur, Logbuch, Vorleser und Zeitraffer gezeigt werden, **THEN** zeigt das Panel Winkel nach unten ohne Grundstrich, Anlassname Hafenstreik, „weniger Fracht“, „beginnt in 29 h (Wochentag und Uhrzeit von S + 176 400) · 2 Tage“ und „Nachfrage −45 %“; das Logbuch hat genau einen Eintrag „Angekündigt“ mit Winkel-Glyphe; der Vorleser spricht Anlass, Richtung und „beginnt in 29 Stunden“; der Zeitraffer zeigt keine Klammer für (W, 5); es spielt kein Ton. Mit Dauer 237 600 s zeigt das Panel „2 Tage 18 h“, mit Faktor 1600 „Nachfrage +60 %“. Nachweis: je ein Screenshot in `production/qa/evidence/`.

## Open Questions

| # | Frage | Verantwortlich | Bis |
| ---- | ---- | ---- | ---- |
| 1 | Umfang von Stufe 1: weitere Arten, etwa ein Werftstreik, der Schiffe statt Fracht trifft; Anlässe nur für bestimmte Häfen oder Regionen | Nutzer, `game-designer` | nach Prüfpunkt A |
| 2 | Ein zweiter Aufrufer von `nachfrage_faktor` in Stufe 1 braucht eine Regel, sonst ersetzt er den Faktor eines Ereignisses still | Nutzer, `systems-designer` | mit Stufe 1 |
| 3 | Dichte im Playtest: Wirkt es bei etwa 4 gesperrten Häfen wie „immer Ereignis“? Werte stehen in Formulas, weil Tuning Knobs bei `standard` entfallen | Nutzer | Prüfpunkt A |
| 4 | Eine Flaute wirkt bei kleinen Häfen bis zu 18 h nach. Abhilfe ginge nur über eine Neuplanung in Fracht und Nachfrage beim Faktorwechsel | Nutzer | Prüfpunkt A |
| 5 | Testvektor für `zufall_wert` mit den Indizes 8k + i (AC-7) und Belege zur Verteilung | Spike des Simulationskerns | vor dem ersten Code |
| 6 | Statische Prüfung gegen Fließkomma (`float`, Dezimal-Literale, `randf`, `randi`) als CI-Lint in `tools/ci/`, weil Unit-Tests keine Dateien lesen | `lead-programmer`, `devops-engineer` | vor dem ersten Code |
| 7 | ~~Reagiert die KI-Reederei auf Ankündigungen?~~ Beantwortet 2026-11-16 (Review): nein, sie liest die Lesesicht nicht (Regel 13) | — | erledigt |
| 8 | ~~Breite der Zeitraffer-Klammer gegen Logstreifen von 56 dp und Lochung~~ Beantwortet 2026-11-21: zwei Spuren passen in den 56-dp-Streifen (Zeitraffer, Rückkehr, Logbuch, Regel 6) | — | erledigt |
