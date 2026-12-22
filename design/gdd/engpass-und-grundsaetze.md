# Engpass und Grundsätze

> **Status**: Approved (Re-Review 2026-11-13, Rest-Blocker behoben, vom Nutzer freigegeben)
> **Creative Director Review (CD-GDD-ALIGN)**: übersprungen — Lean-Modus
> **Author**: Nutzer + Agenten
> **Last Updated**: 2026-12-08 (UX-Nachzüge aus `panels.md` P1, P6, P7 und `kontor.md` KO1, KO2, F, Entscheidungen des Nutzers 2026-12-07); zuvor 2026-12-06 (Folge-Änderungen aus ADR-0001 bis ADR-0008, freigegeben vom Nutzer); zuvor 2026-11-23 (veraltete Vorläufig-Tags bereinigt, Gate-Check Lauf 3); zuvor 2026-11-22 (Warnungen aus dem Cross-Review: W9, X1, A7, I1, I2, D2); zuvor 2026-11-22 (veraltete Vorläufig-Vermerke bereinigt, Gate-Check Technical Setup Lauf 2); zuvor 2026-11-22 (Status-Zellen „Designed“ und „nicht entworfen“ auf Approved; zuvor 2026-11-16 (Nachzug Karte und Netzdarstellung))
> **Last Verified**: 2026-11-13
> **Implements Pillar**: Säule 4 (Kurzer Besuch, volle Wirkung), Säule 1 (Läuft von selbst)

## Summary

Engpass und Grundsätze verwaltet die Kais jeder Reederei und drei Hausregeln, nach denen das Netz ohne den Spieler entscheidet, wenn es eng wird: wer zuerst an den Kai darf, welche Fracht zuerst fährt und ob Schiffe bei Stau kurz laden. Eine feste Umsteige-Bremse hält Umsteigehäfen auf einem stabilen Niveau. Dauerhafte Staus und volle Umsteigehäfen meldet das System als höchstens drei Engpässe; der Spieler löst sie beim kurzen Besuch mit einer Regel statt mit einem Griff nach einzelnen Schiffen (Säule 4 und Säule 1).

> **Quick reference** — Layer: `Feature` · Priority: `MVP` · Key deps: `Simulationskern, Weltdaten, Liniennetz und Takt, Fracht und Nachfrage, Schiffe und Reisen`

## Overview

Engpass und Grundsätze verwaltet die Kais jeder Reederei und ihre drei Reederei-Grundsätze, nach denen das Netz selbst entscheidet, wenn es eng wird. Jede Reederei hat an jedem Hafen eigene Kais, anfangs `start_kais` aus den Weltdaten (Entscheidung des Nutzers, 2026-11-12). Ein ankommendes Schiff geht an einen freien eigenen Kai oder in die eigene Warteschlange auf Reede; fremde Schiffe belegen nie einen eigenen Kai. Die drei Grundsätze gelten für die ganze Reederei, je einer aus drei Fächern (Entscheidung des Nutzers): **Am Kai** (welches wartende Schiff zuerst an den Kai geht), **Beim Laden** (welche Ladung zuerst aufs Schiff geht) und **Bei Stau** (ob Schiffe bei Stau voll oder kurz laden); das stabile Niveau hält die feste Umsteige-Bremse. Spieler und KI-Reederei ändern sie über dasselbe Kommando.

Das System erkennt Engpässe, also Häfen, an denen eigene Schiffe zu lange auf den Kai warten oder an denen Ladung zum Umsteigen ohne Grenze anwächst, und meldet höchstens drei davon an Karte und Brennpunkte. Ein Engpass kostet Wachstum, nie Substanz: Nichts verfällt, und ohne den Spieler pendelt das Netz auf einem stabilen Niveau ein (Säule 4). Gelöst wird er nur durch eine Regel, nie an einem einzelnen Schiff (Säule 1): Einen Kai-Engpass lösen ein weiterer Kai oder eine Maßnahme; `kurz_laden` mildert ihn nur, je nach Klasse und Füllung steigt der Kai-Durchsatz um 0 bis etwa 43 %. Einen Umstieg-Engpass löst eine Maßnahme an der Weiterlinie (Tabelle nach Regel 13). Die Wahl Am Kai bestimmt, wer wartet, nicht wie lange der Stau dauert. Der Spieler erlebt sachliche Dringlichkeit: Hier klemmt etwas, und ich kann es mit einer Regel lösen (Art Bible, Engpass).

## Detailed Design

### Core Rules

**Kais**

1. Jede Reederei (Besitzer 1 bis 255) hat an jedem Hafen der Weltdaten `kais` eigene Kaiplätze, anfangs `start_kais` des Hafens (Weltdaten; Entscheidung des Nutzers, 2026-11-12). Die Welt (Besitzer 0) hat keine Kais. Eine Kaikapazität gehört dem Paar (Besitzer, Hafen); sie hat keine eigene `quelle`, weil dieses System weder Ereignisse plant noch Zufall zieht (Simulationskern Regel 16 überlässt die Arten der Stammobjekte dem besitzenden System und nennt die Kaikapazität ohne eigene `quelle`). Der Zustand hält `kais` nur, wo er von `start_kais` abweicht.
2. Je (Besitzer, Hafen) führt das System `belegt` (Zahl der Schiffe Am Kai), die Warteschlange (Schiffe mit Anfragezeit `anfrage_t`) und `stau_seit`, die Zeit, seit der die Warteschlange ohne Unterbrechung nicht leer ist, sonst `KEINE`. Ein Schiff belegt nur Kais seines Besitzers; fremde Schiffe stehen nie in der eigenen Warteschlange.
3. **`kai_anfragen(schiff, hafen)`** (Schiffe und Reisen Regeln 5 und 9). Ist `belegt < kais`, steigt `belegt` um 1, und die Antwort ist `am_kai`. Sonst kommt das Schiff mit `anfrage_t` = jetzt in die Warteschlange, und die Antwort ist `warten`; war die Warteschlange leer, gilt `stau_seit` = jetzt.
4. **`kai_freigeben(schiff, hafen)`.** `belegt` sinkt um 1. Danach weist das System zu, solange `belegt < kais` und die Warteschlange nicht leer ist: Der Grundsatz Am Kai wählt das nächste Schiff, es verlässt die Warteschlange, `belegt` steigt um 1, und das System ruft im selben Schritt `kai_zugewiesen(schiff)` bei Schiffe und Reisen. Erst danach wählt es das nächste Schiff; mehrere Zuweisungen laufen also Schiff für Schiff, und ein zugewiesenes Schiff sieht die noch Wartenden (wichtig für `kurz_laden`). Ist die Warteschlange danach leer, gilt `stau_seit` = `KEINE`. Weil `liegezeit_ende` in Phase 20 und `ankunft` in Phase 40 laufen, gehen Wartende in derselben Sekunde vor neu Ankommenden an den Kai.
5. **`kai_verlassen(schiff, hafen)`** nimmt das Schiff aus der Warteschlange, ohne `belegt` zu ändern. Ist sie danach leer, gilt `stau_seit` = `KEINE`.
6. **`kais_setzen(besitzer, hafen, zahl)`** setzt `kais` für den Besitzer `besitzer` am Hafen `hafen`; die Prüfung davor ist `kais_setzen_pruefen(besitzer, hafen, zahl)` und wirkt nicht. Die geltende Zahl, gegen die `kais_unveraendert` prüft, ist die dieses Besitzers. Ein Besitzer außerhalb 1 bis 255 hat keine Kais und wird mit `kais_ungueltig` abgelehnt. Es ist kein eigenes Kommando, sondern Teilprüfung und Teilwirkung von `kai_kaufen` aus Investitionen und Netzstile; nur dieses Kommando ruft es (Nachzug 2026-11-14). Preis und Erlaubnis legt Investitionen und Netzstile fest; einen Rückbau gibt es nicht (`kein_rueckbau`). So entsteht kein Kai ohne Kostenprüfung. Setzt das Kommando die Zahl zurück auf `start_kais`, wird die gespeicherte Abweichung gelöscht. Steigt die Zahl, weist das System sofort nach Regel 4 zu. Sinkt sie unter `belegt`, bleiben die Schiffe am Kai bis zum Ende ihrer Liegezeit; neue Zuweisungen gibt es erst wieder bei `belegt < kais`. Zurücksetzen und Senken erreicht seit `kein_rueckbau` nur noch ein Test über die Teilwirkung; im Spiel steigt die Zahl nur.

**Grundsätze**

7. Jede Reederei hat genau drei Grundsätze, je einen Wert in den Fächern `am_kai`, `beim_laden` und `bei_stau` (Entscheidung des Nutzers). Neue Reedereien, auch KI-Reedereien, beginnen mit dem Standard. Grundsätze gelten im ganzen Netz der Reederei.

| Fach | Wahl | Regel |
| ---- | ---- | ---- |
| Am Kai | `zuerst_da` (Standard) | früheste `anfrage_t`, dann kleinere `quelle` |
| Am Kai | `dichter_takt` | kleineres `takt_h` der Linie des Schiffs (Lesesicht Liniennetz), dann `anfrage_t`, dann `quelle` |
| Am Kai | `wenig_arbeit` | kleinere Lösch-Menge (Summe der Posten mit Ausstiegshafen hier), dann `anfrage_t`, dann `quelle`; die Lademenge ist vorher unbekannt und zählt nicht |
| Beim Laden | `aelteste` (Standard) | früheste `warten_seit`, dann kleinere Kennung (bisherige Regel 9 von Fracht und Nachfrage) |
| Beim Laden | `direkt` | zuerst Ladung, deren Ausstiegshafen ihr Ziel ist, dann Umsteige-Ladung; innerhalb `warten_seit`, Kennung |
| Beim Laden | `wertvoll` | größerer `wert_ersatz` zuerst, dann `warten_seit`, Kennung; `wert_ersatz` ist `erloes_je_teu(herkunft, ziel)` aus Wirtschaft und Abrechnung (Entscheidung des Nutzers vom 2026-11-13, umgestellt nach deren Freigabe am 2026-11-22, Cross-Review W9) |
| Bei Stau | `voll_laden` (Standard) | keine Wirkung |
| Bei Stau | `kurz_laden` | Wartet zu Beginn der Liegezeit eines Schiffs mindestens ein Schiff desselben Besitzers in der Warteschlange dieses Hafens, lädt es höchstens `kurz_teu` (Formulas). Löschen bleibt unverändert |

8. Die Warteschlange speichert keine Reihenfolge. Der Grundsatz Am Kai wirkt bei jeder Zuweisung mit dem dann gültigen Wert. **Alterssicherung** (Entscheidung des Nutzers, 2026-11-13): Vor der Ordnung des Grundsatzes gehen Schiffe, deren Wartezeit `jetzt − anfrage_t` mindestens `stau_dauer_s` beträgt, früheste `anfrage_t` zuerst, dann kleinere `quelle`. So wartet kein Schiff ewig; der Grundsatz verschiebt den Stau, macht ihn aber nicht endlos.
9. **`grundsatz_setzen(fach, wahl)`** ändert einen Grundsatz des Besitzers des Kommandos. Er gilt ab der nächsten Entscheidung: Schiffe am Kai, ihre Liegezeit und schon geladene Posten bleiben unberührt.

**Umsteige-Bremse** (immer an, keine Wahl; Entscheidung des Nutzers)

10. Ein Schiff von Besitzer b lädt Welt-Ladung (`besitzer` 0) nur, wenn an keinem Umsteigehafen ihres Wegs bis zum Ziel bereits `umstieg_grenze_teu` oder mehr Ladung von b wartet. Der Weg ist die Kette der Ausstiegshäfen im Wegplan von b ab diesem Hafen (Fracht und Nachfrage Regel 8), ohne das Ziel. Fährt die Ladung direkt ans Ziel, ist die Kette leer und nichts bremst.
11. Eigene Ladung (`besitzer` b) wird nie gebremst. Sonst könnten zwei volle Umsteigehäfen einander blockieren, weil jeder auf den anderen wartet. Gebremste Welt-Ladung bleibt am Hafen und zählt zum Deckel von Fracht und Nachfrage; ist er voll, ruht dort die Entstehung (Fracht Regel 4). Damit bleibt die Ladung von b an jedem Umsteigehafen endlich: höchstens `umstieg_grenze_teu` plus die Ladung von b, deren Weg diesen Hafen noch enthält und die schon losgefahren war, auf Schiffen oder wartend an früheren Umsteigehäfen. Diese Menge ist begrenzt, weil jeder Weg höchstens `linien_max − 1` Umstiege hat und neue Welt-Ladung erst nach dem Abbau unter die Grenze wieder losfährt (Säule 4: stabiles Niveau). Prüfbare Obergrenze je Umsteigehafen h: `umstieg_grenze_teu − 1` plus die `kapazitaet` der eigenen Schiffe auf Linien, die Ladung nach h bringen, plus die Obergrenzen der früheren Umsteigehäfen auf Wegen über h (AC-23).
12. **Anwendung beim Laden.** Fracht und Nachfrage holt in `ladung_holen` bei diesem System `lade_regeln(besitzer, hafen)` ab: Wahl Beim Laden, Höchstmenge (`kurz_teu` oder `KEINE`) und `umstieg_grenze_teu`. Es filtert die Kandidaten nach Regel 10, ordnet nach Regel 7 und füllt bis `min(frei, Höchstmenge)`. Das ersetzt die vorläufige Reihenfolge in Fracht Regel 9 (Nachzug in Fracht und Nachfrage nötig).

**Engpässe**

13. Ein Engpass ist kein gespeicherter Zustand, sondern wird gelesen, wie die Lage im Liniennetz. Je (Besitzer, Hafen) gibt es zwei Gründe:
    - **Kai:** Die Warteschlange ist nicht leer und `jetzt − stau_seit ≥ stau_dauer_s` (Entscheidung des Nutzers: Stau hält an).
    - **Umstieg:** Am Hafen wartet `umstieg_grenze_teu` oder mehr Ladung von b; die Bremse greift.
    Ein Hafen mit beiden Gründen ist ein Engpass mit zwei Gründen; der schwerere Grund steht zuerst, bei gleicher Schwere Kai.

    Was einen Grund löst (Antwort auf das Design-Review vom 2026-11-13):

    | Grund | Löst ihn | Mildert | Löst ihn nicht |
    | ---- | ---- | ---- | ---- |
    | Kai | ein weiterer Kai (`kai_kaufen` aus Investitionen und Netzstile); eine Maßnahme, die die Anläufe am Hafen senkt (Takt, Schiffe) | `kurz_laden`: kürzere Liegezeit nur, wenn Schiffe mehr als `kurz_teu` laden würden; mehr Kai-Durchsatz beim Küstenfrachter mit Planfüllung 0 %, voll beladen etwa 16 %, Hochseefrachter etwa 22 bis 43 %. Es löst den Stau nur, wenn die Überlast (`kai_last_pm` über 1000 ‰) kleiner ist als dieser Gewinn | Wahlen Am Kai: Sie bestimmen nur, welches Schiff wartet. Im Dauerstau greift zudem die Alterssicherung |
    | Umstieg | eine Maßnahme an der Weiterlinie (mehr Schiffe, dichterer Takt, größere Klasse, direkte Linie) | `direkt` am Herkunftshafen: Liegt Direktfracht bereit, fahren weniger Umsteiger los | Am Kai, Bei Stau |

14. Die Lesesicht meldet je Besitzer höchstens `engpass_max` Engpässe (3, Art Bible Abschnitt 2), geordnet nach Schwere (Formulas), dann kleinerer Hafenkennung. Weitere Engpässe erscheinen nur als Gesamtzahl; die Oberfläche zeigt sie als „und N weitere“ mit N = Gesamtzahl − gemeldete Engpässe.
15. **Lesesicht.** Je (Besitzer, Hafen): `kais`, `belegt`, Warteschlange in der aktuellen Reihenfolge mit Markierung der Schiffe, die über die Alterssicherung vorgehen, `stau_seit`, wartende Ladung von b, ob die Bremse greift, `kai_last_pm` und `kais_noetig` (Formulas). Je Besitzer: die drei Grundsätze, die Engpassliste mit Gründen und Schwere, die Gesamtzahl. Je Linie: die Zahl ihrer Schiffe in Warteschlangen. Damit unterscheiden Leser `unterbesetzt` ohne wartende Schiffe (Schiffsmangel) von `unterbesetzt` mit wartenden Schiffen (Stau) (offene Frage aus Liniennetz und Takt).
16. **Determinismus.** Keine Zufallsziehungen, keine eigenen Ereignisse; jede Ordnung endet mit `quelle` oder Kennung; alle Divisionen nutzen `rund_div`; kein Fließkomma (Simulationskern Regeln 7 und 8).
17. **Zustand.** Schlüssel `engpass`, Version 1: abweichende `kais`, `belegt`, Warteschlangen mit `anfrage_t`, `stau_seit`, Grundsätze je Besitzer; Paare nach (Besitzer, Hafenkennung), Warteschlangen nach `quelle` geordnet. Ein Fork kopiert den ganzen Schlüssel.

**Kommandos** (Simulationskern Regeln 11 bis 14)

| Kommando | Nutzdaten | Wirkung | Ablehnungsgründe |
| ---- | ---- | ---- | ---- |
| `grundsatz_setzen` | Fach (Schlüssel `fach`), Wahl (Schlüssel `wahl`) | Regel 9 | `fach_unbekannt`, `wahl_unbekannt` (auch eine Wahl aus einem anderen Fach), `besitzer_ungueltig` (Besitzer außerhalb 1 bis 255; Schutzprüfung, der Kern lässt keinen solchen Besitzer ein), `wahl_unveraendert` |
| `kais_setzen` (Teilprüfung von `kai_kaufen`, geprüft über `kais_setzen_pruefen(besitzer, hafen, zahl)`) | Besitzer, Hafen, Zahl | Regel 6 | `hafen_unbekannt`, `kais_ungueltig` (unter 1 oder über `kais_max`), `kais_unveraendert` |

Bei mehreren Fehlern gilt der zuerst genannte Grund. Spieler und KI nutzen dieselben Kommandos.

### States and Transitions

Je (Besitzer, Hafen), gelesen, nicht gespeichert:

| Lage am Kai | Bedingung | Übergang |
| ---- | ---- | ---- |
| Frei | `belegt < kais` | → Voll, wenn `belegt` `kais` erreicht |
| Voll | `belegt ≥ kais`, Warteschlange leer | → Stau bei `kai_anfragen` ohne freien Platz; → Frei bei `kai_freigeben` oder höherem `kais` |
| Stau | Warteschlange nicht leer, kürzer als `stau_dauer_s` | → Kai-Engpass nach `stau_dauer_s`; → Voll oder Frei, wenn die Warteschlange leer wird |
| Kai-Engpass | Warteschlange seit mindestens `stau_dauer_s` nicht leer | → Voll oder Frei, wenn die Warteschlange leer wird |

| Bremse am Hafen | Bedingung | Übergang |
| ---- | ---- | ---- |
| Offen | wartende Ladung von b unter `umstieg_grenze_teu` | → Gebremst, sobald sie die Grenze erreicht |
| Gebremst (Umstieg-Engpass) | wartende Ladung von b mindestens `umstieg_grenze_teu` | → Offen, sobald sie darunter fällt |

### Interactions with Other Systems

| System | Liest oder ruft | Bekommt | Besitzer der Schnittstelle |
| ---- | ---- | ---- | ---- |
| Simulationskern | Kommandoprüfung, Besitzer, Zustandsschlüssel, Fork | | Approved |
| Weltdaten | `start_kais`, Häfen | | Approved |
| Liniennetz und Takt | liest `takt_h` je Linie | Zahl wartender Schiffe je Linie für die Lage-Leser | Liniennetz (Lesesicht) |
| Schiffe und Reisen | ruft `kai_anfragen`, `kai_freigeben`, `kai_verlassen`; dieses System ruft `kai_zugewiesen`, liest Posten, Linie und `quelle` der Schiffe | `am_kai` oder `warten` | Engpass (Kai) |
| Fracht und Nachfrage | ruft `lade_regeln(besitzer, hafen)`, wendet Bremse, Reihenfolge und Höchstmenge in `ladung_holen` an; dieses System liest wartende Ladung je Besitzer und Hafen | Lade-Regeln | Engpass (Regeln), Fracht (Anwendung, Wegplan) |
| Investitionen und Netzstile | ruft `kais_setzen` als Teil von `kai_kaufen`, besitzt `kais_max` | Ablehnungsgrund | Engpass |
| Brennpunkte und Maßnahmen | liest Engpassliste und Lesesicht, gibt `grundsatz_setzen` | Ablehnungsgrund | Engpass |
| KI-Reederei | dieselben Kommandos, Lesesicht | Ablehnungsgrund | Kern, Engpass |
| Wirtschaft und Abrechnung | liefert `erloes_je_teu` für `wert_ersatz` | | Approved |
| Prognose | rechnet im Fork | | Kern |
| Karte und Netzdarstellung, Entscheidungs-Oberfläche | Lesesicht, Engpass-Marke | | Engpass |

## Formulas

Regeldaten mit einem Wert außerhalb seines Bereichs sind ungültig, wie in den Weltdaten: Das Spiel startet nicht und zeigt „Spieldaten beschädigt …“, und beide Spielstandplätze bleiben unberührt (Weltdaten Edge Cases; ADR-0004, Abschnitt 5). Alte Regeldaten werden nicht mitgeliefert; einen Rückfall auf sie gibt es nicht. Eine Warnung lehnt nicht ab. Alle Formeln sind ganzzahlig, Divisionen nutzen `rund_div` (Simulationskern Regeln 7 und 8). Einzige Ausnahme ist `kais_noetig`: Eine Kaizahl darf nie abgerundet werden, darum rechnet sie wie `e_schiff_max` in Schiffe und Reisen mit `ab_div` nach Addition von `86400 − 1`. Startwerte vom `systems-designer`, Lean-Modus.

### stau_dauer_s

Die Formel `stau_dauer_s` ist definiert als:

`stau_dauer_s = 21600`

**Variables:**
| Variable | Type | Range | Source | Description |
| ---- | ---- | ---- | ---- | ---- |
| stau_dauer_s | int (s) | 7200 bis 86400, Start 21600 | data file | Dauer eines ununterbrochenen Staus, ab der er Kai-Engpass ist (Regel 13); dieselbe Wartezeit löst die Alterssicherung aus (Regel 8) |

**Output Range:** konstant. Beim Laden der Regeldaten warnt die Prüfung (ohne Ablehnung), wenn `stau_dauer_s < 2 · (grund_s + je_teu_s · 2 · kapazitaet_max)`; mit den MVP-Werten 9600 ≤ 21600.
**Example:** Ein Hochseefrachter liegt höchstens 4800 s. Zwei gleichzeitig ankommende Schiffe lösen sich nach spätestens 4800 s auf und werden kein Engpass. Ein Stau über 21600 s sind 4,5 volle Liegezeiten; bei Takt 6 h hat jede Linie dort eine Abfahrt verpasst.

6 h ist die dichteste Stufe aus `takt_stufen_s`: Ein Stau, der länger hält als ein ganzer Taktabstand, stört den Fahrplan sichtbar, kurze Häufungen bleiben unter der Schwelle, und die Marke flackert nicht.

### schwere_pm

Die Formel `schwere_pm` ist definiert als:

`schwere_kai = rund_div((jetzt − stau_seit) · 1000, stau_dauer_s)` bei Kai-Grund, sonst 0
`schwere_umstieg = rund_div(wartend_b · 1000, umstieg_grenze_teu)` bei Umstieg-Grund, sonst 0
`schwere_pm = max(schwere_kai, schwere_umstieg)`

Die Engpassliste ordnet nach `schwere_pm` absteigend, dann nach kleinerer Hafenkennung (Regel 14).

**Variables:**
| Variable | Type | Range | Source | Description |
| ---- | ---- | ---- | ---- | ---- |
| jetzt | int (s) | 0 bis 2^33 | calculated | Simulationszeit |
| stau_seit | int (s) | 0 bis `jetzt` | calculated | Beginn des ununterbrochenen Staus (Regel 2) |
| wartend_b | int (TEU) | 0 bis `umstieg_grenze_teu` plus Nachlauf (Regel 11) | calculated | Am Hafen wartende Ladung von Besitzer b (Lesesicht Fracht und Nachfrage) |
| stau_dauer_s, umstieg_grenze_teu | int | siehe dort | data file | Bezugsgrößen |
| schwere_pm | int (‰) | 0, sonst ab 1000 | calculated | Rangwert des Engpasses |

**Output Range:** Ein gemeldeter Engpass hat immer `schwere_pm ≥ 1000`, weil beide Gründe das Erreichen ihrer Schwelle voraussetzen. `schwere_umstieg` ist begrenzt (im MVP etwa 1000 bis 2000), `schwere_kai` wächst, solange die Warteschlange nie ganz leer wird. Kein Überlauf: 2^33 · 1000 < 2^43.
**Example:** Hafen A seit 32400 s gestaut: `rund_div(32400 · 1000, 21600)` = 1500. Hafen B mit 780 TEU bei Grenze 600: 1300. A steht vor B. Hat B zusätzlich einen Kai-Grund mit 1100, bleibt seine Schwere 1300.

Beide Teile messen, wie weit ein Hafen über seiner Schwelle liegt, und sind darum vergleichbar. Die Kai-Schwere springt nur, wenn die Warteschlange ganz leer wird; die Rangfolge auf der Karte bleibt ruhig (Entscheidung des Nutzers, 2026-11-13, gegen die längste Einzelwartezeit, die bei jeder Zuweisung springt).

### umstieg_grenze_teu

Die Formel `umstieg_grenze_teu` ist definiert als:

`umstieg_grenze_teu = 600`; Ladeprüfung: `umstieg_grenze_teu ≥ 2 · kapazitaet_max`

**Variables:**
| Variable | Type | Range | Source | Description |
| ---- | ---- | ---- | ---- | ---- |
| umstieg_grenze_teu | int (TEU) | 240 bis 6000, Start 600 | data file | Wartende Ladung von b je Hafen, ab der die Umsteige-Bremse greift (Regel 10) |
| kapazitaet_max | int (TEU) | 20 bis 2000, MVP 300 | data file (Weltdaten) | Größte `kapazitaet` aller Klassen |

**Output Range:** konstant. Die Ladeprüfung lehnt Regeldaten ab, in denen die Grenze unter `2 · kapazitaet_max` liegt (im MVP 600), damit nicht ein einzelnes entladendes Schiff die Bremse auslöst und sie flackert.
**Example:** Eine Startlinie bietet etwa 420 TEU je Richtung und Tag; 600 TEU Umstieg sind etwa 1,4 Tage Weitertransport. Zwei voll entladende Hochseefrachter (2 · 300) erreichen die Grenze gerade.

Der Startwert gleicht `deckel_teu` aus Fracht und Nachfrage, bleibt aber ein eigener Stellwert: Der Deckel gilt je gerichtetem Paar für Welt-Ladung, die Grenze je Hafen und Besitzer für Umstiege. Gleiche Zahlen machen „600 TEU“ für den Spieler zu einer Größe für „voller Stapel“.

### kurz_teu

Die Formel `kurz_teu` ist definiert als:

`kurz_teu = 60`; Wirkung: `liegezeit_kurz_s = grund_s + je_teu_s · (geloescht_teu + min(geladen_teu, kurz_teu))`

**Variables:**
| Variable | Type | Range | Source | Description |
| ---- | ---- | ---- | ---- | ---- |
| kurz_teu | int (TEU) | 1 bis 300, Start 60 | data file | Höchstlademenge bei `kurz_laden` (Regel 7) |
| grund_s, je_teu_s | int (s) | 1200, 6 | data file (Schiffe und Reisen) | Bestandteile der Liegezeit |
| geloescht_teu | int (TEU) | 0 bis `kapazitaet` | calculated | Löschmenge, unverändert |
| geladen_teu | int (TEU) | 0 bis `frei` | calculated | Lademenge ohne Grundsatz |

**Output Range:** Küstenfrachter 1200 bis 2280 s statt höchstens 2640 s, Hochseefrachter 1200 bis 3360 s statt höchstens 4800 s. Ab `kurz_teu ≥ kapazitaet_min` wirkt der Grundsatz auf die kleinste Klasse nicht mehr; die Ladeprüfung warnt.
**Example:** Ein Hochseefrachter löscht 300 und würde 300 laden; kurz geladen 1200 + 6 · 360 = 3360 s. Ein Kai schafft dann 25,7 statt 18 Anläufe je Tag (+43 %), beim Küstenfrachter etwa +16 % (15,8 %).

60 TEU sind ein halber Küstenfrachter und gleich `menge_max` aus Fracht und Nachfrage; ein Schiff fährt nie fast leer. Ladungen sind teilbar (Fracht Regel 9), darum braucht `kurz_teu` keine Mindestgröße. Liegen gebliebene Ladung erhöht `wartend_b` und kann die Umsteige-Bremse auslösen; diese Rückkopplung dämpft und ist gewollt (Säule 4).

### kais_max

Die Formel `kais_max` ist definiert als:

`kais_max = 4`; Ladeprüfung bei Investitionen und Netzstile (Formulas, Wertebereiche)

**Variables:**
| Variable | Type | Range | Source | Description |
| ---- | ---- | ---- | ---- | ---- |
| kais_max | int | 2 bis 16, Start 4 (Investitionen und Netzstile) | data file (Besitz: Investitionen und Netzstile, Regel 13) | Obergrenze für `kais_setzen` (Regel 6) |

**Output Range:** konstant.

Diese Stellschraube gehört Investitionen und Netzstile. Das System übernimmt den Wert über `kais_max_setzen(kais_max)`. Bis dieser Aufruf erfolgt, gilt die Vorbelegung `KAIS_MAX_VORGABE` = 4, die dem Startwert entspricht.
**Example:** Der ungünstigste MVP-Knoten (12 Linien, Takt 6 h, Hochseefrachter) hat mit 1 bis 4 Kais eine `kai_last_pm` von 1667, 833, 556 und 417.

Mit 4 Kais fällt auch der schlimmste MVP-Knoten unter 500 ‰; der Bereich deckt sich mit `start_kais` 1 bis 4 aus den Weltdaten. Der Prototyp zeigte, dass schon ein dritter Kai kaum hilft.

### engpass_max

Die Formel `engpass_max` ist definiert als:

`engpass_max = 3`

**Variables:**
| Variable | Type | Range | Source | Description |
| ---- | ---- | ---- | ---- | ---- |
| engpass_max | int | 3 | constant (Art Bible Abschnitt 2) | Höchstzahl gemeldeter Engpässe je Besitzer (Regel 14) |

**Output Range:** 0 bis 3 gemeldet, dazu die Gesamtzahl.
**Example:** Bei Schweren 1800, 1500, 1500, 1200, 1000 meldet die Lesesicht die ersten drei, beim Gleichstand die kleinere Hafenkennung zuerst; die Gesamtzahl ist 5.

### wert_ersatz

Die Formel `wert_ersatz` ist definiert als:

`wert_ersatz = erloes_je_teu(herkunft, ziel)` (Wirtschaft und Abrechnung Regel 6, reine Funktion)

**Variables:**
| Variable | Type | Range | Source | Description |
| ---- | ---- | ---- | ---- | ---- |
| erloes_je_teu | int (Geld, roh) | MVP 3 500 bis 52 000 | Wirtschaft und Abrechnung | Erlös je TEU für Herkunft–Ziel, unabhängig vom Weg |
| wert_ersatz | int (Geld, roh) | wie `erloes_je_teu` | calculated | Ordnungswert bei `wertvoll` (Regel 7) |

**Output Range:** 30 bis 1000; Herkunft und Ziel sind nie gleich (Fracht und Nachfrage).
**Example:** In Rotterdam warten Ladungen nach Hamburg (65 sm) und Dakar (185 sm); bei `wertvoll` geht Dakar zuerst.

Bei gleichem Erlös (etwa `erloes_je_sm` = 0) entscheiden `warten_seit` und Kennung; `wertvoll` wirkt dann wie `aelteste`.

### kai_last_pm und kais_noetig (nur Lesesicht)

Die Formel `kai_last_pm` ist definiert als:

`anlaeufe_tag = Σ_linien besuche_je_umlauf · rund_div(86400, takt_s)`
`kai_last_pm = rund_div(anlaeufe_tag · halt_s · 1000, 86400 · kais)`
`kais_noetig = ab_div(anlaeufe_tag · halt_s + 86400 − 1, 86400)`

**Variables:**
| Variable | Type | Range | Source | Description |
| ---- | ---- | ---- | ---- | ---- |
| besuche_je_umlauf | int | 1 (Wendehafen) oder 2 (Zwischenhafen) | calculated | Anläufe der Linie an diesem Hafen je Takt |
| takt_s | int (s) | aus `takt_stufen_s` | data file (Liniennetz und Takt) | Taktabstand der Linie |
| halt_s | int (s) | 1920 bis 3000 im MVP | calculated (Schiffe und Reisen) | Geplante Liegezeit der Bezugsklasse der Linie |
| kais | int | 1 bis `kais_max` | calculated | Aktuelle Kais von b am Hafen |
| anlaeufe_tag | int | 0 bis etwa 100 | calculated | Geplante eigene Anläufe je Tag |
| kai_last_pm | int (‰) | 0 bis etwa 10^4 | calculated | Geplante Auslastung der Kais |
| kais_noetig | int | 0 bis etwa 30 | calculated | Kleinste Kaizahl mit höchstens 1000 ‰ |

**Output Range:** Ab 1000 ‰ staut der Hafen sicher, bei etwa 700 bis 1000 ‰, wenn Ankünfte zusammenfallen. Kein Überlauf: 96 · 83600 · 1000 ≈ 8 · 10^9.
**Example:** Rotterdam mit 6 Wendelinien, Takt 8 h, Hochseefrachter: 18 Anläufe · 3000 s = 54000 s, also 625 ‰ mit 1 Kai, 313 ‰ mit 2, `kais_noetig` 1. Ein Knoten mit 12 Linien, Takt 6 h, Küstenfrachter: 48 · 1920 = 92160 s, also 1067 ‰, `kais_noetig` 2.

Ein Planungswert mit 50 % Füllung (`halt_s`): Er hilft dem Spieler zu sehen, wann ein weiterer Kai lohnt, und geht nie in die Simulation ein.

## Edge Cases

`systems-designer` nicht eigens konsultiert (Lean-Modus); seine Kandidaten aus dem Formel-Lauf sind eingearbeitet.

**Kai und Warteschlange**

- **If `liegezeit_ende` in Phase 20 die Warteschlange leert und in derselben Sekunde in Phase 40 ein Schiff ankommt und warten muss**: `stau_seit` gilt ab dieser Sekunde neu, die Schwere fällt auf 0. Gewollt: Eine leere Warteschlange heißt, der Kai hat aufgeholt (Entscheidung des Nutzers: Stau hält an).
- **If `jetzt − stau_seit` genau `stau_dauer_s` ist**: Der Hafen ist Kai-Engpass mit `schwere_pm` 1000 (Bedingung `≥`). Dasselbe gilt für die Alterssicherung.
- **If `kais_setzen` die Zahl unter `belegt` senkt, während Schiffe warten** (nur im Test; im Spiel kein Rückbau, Investitionen und Netzstile Regel 13): Die Schiffe am Kai bleiben, `stau_seit` läuft weiter, und neue Zuweisungen gibt es erst bei `belegt < kais`. Der Engpass ist dann selbst verursacht und wird trotzdem gemeldet.
- **If `kais_setzen` die Zahl erhöht, während Schiffe warten**: Die Zuweisung nach Regel 4 läuft im selben Kommando in Phase 255; jedes zugewiesene Schiff bekommt `kai_zugewiesen` in dieser Sekunde.
- **If neue Regeldaten `start_kais` eines Hafens ändern**: Ohne gespeicherte Abweichung gilt der neue Wert sofort; liegt er unter `belegt`, gilt dasselbe wie bei einer Senkung über `kais_setzen`. Steigt er, weist das System nach Regel 4 zu, damit kein Neuankömmling an Wartenden vorbeikommt. Das geschieht beim Laden nach der Übernahme des Spielstands und nach dem Neubau des Fracht-Wegplans, vor der Invarianten-Prüfung und bevor die Journal-Einträge wirken (ADR-0002, Abschnitt 9, Schritt 9). Für jedes zugewiesene Schiff ruft es im selben Schritt `kai_zugewiesen` bei Schiffe und Reisen; das Schiff lädt dann über Fracht und Nachfrage, die dafür den Wegplan braucht.
- **If die Alterssicherung alle Wartenden erfasst**: Die Zuweisung ist reine Ankunftsfolge, der Grundsatz Am Kai wirkt in diesem Moment nicht. Die Lesesicht markiert jedes Schiff, das über die Alterssicherung vorgeht, damit die Oberfläche das zeigen kann.
- **If zwei Wartende in allen Ordnungsschlüsseln gleich sind**: Die kleinere `quelle` geht vor; zwei Schiffe haben nie dieselbe `quelle`.
- **If bei `dichter_takt` der Takt einer Linie wechselt, während ihre Schiffe warten**: Es zählt `takt_h` im Moment der Zuweisung.
- **If bei `wenig_arbeit` ein Schiff nach der Überführung (leer) wartet**: Seine Lösch-Menge ist 0, es geht zuerst. Das ist gewollt, denn es liegt nur `grund_s`.
- **If `kai_anfragen` für ein Schiff kommt, das schon am Kai oder in der Warteschlange ist, `kai_freigeben` für ein Schiff, das nicht am Kai ist, oder `kai_verlassen` für ein Schiff, das nicht wartet**: Nichts ändert sich, `belegt` fällt nie unter 0, und der Fehlerzähler des Kerns steigt um 1 (Simulationskern Regel 7).
- **If eine Linie aufgelöst wird oder ihr Soll sinkt**: Wartende Schiffe verlassen die Warteschlange über `kai_verlassen` (Schiffe und Reisen Regeln 6 und 16); Schiffe am Kai geben ihn erst am Ende der Liegezeit frei.
- **If eine Reederei an einem Hafen keine Schiffe hat**: Es gibt keinen Eintrag im Zustand; `kais` ist `start_kais` oder die gespeicherte Abweichung.

**Grundsätze**

- **If `grundsatz_setzen` in derselben Sekunde kommt wie eine Zuweisung oder ein Ladevorgang**: Kommandos laufen in Phase 255 nach allen Ereignissen; der neue Grundsatz gilt ab der nächsten Entscheidung.
- **If bei `kurz_laden` das wartende Schiff hier nichts laden würde**: Die Höchstmenge gilt trotzdem. Hingenommen, weil die Regel nur die Warteschlange prüft.
- **If bei `kurz_laden` das Schiff weniger als `kurz_teu` Ladung findet**: Es lädt alles, die Höchstmenge greift nicht.
- **If bei `direkt` am Wendehafen geladen wird**: Ob eine Ladung „direkt“ ist, entscheidet der Ausstiegshafen aus dem Wegplan des Besitzers in Richtung der nächsten Abfahrt.

**Umsteige-Bremse**

- **If Ladung von b über `ladung_zurueck` an einem Hafen landet, der kein Umsteigehafen ist, und dort `umstieg_grenze_teu` erreicht**: Sie zählt als Ladung von b; der Hafen meldet den Grund Umstieg und bremst Welt-Ladung, deren Weg über ihn führt. Gewollt, weil auch diese Menge weiterfahren muss.
- **If Ladung von b ihren Weg verliert und Welt-Ladung wird** (Fracht und Nachfrage Regel 7): Ab dann gilt für sie die Bremse wie für jede Welt-Ladung an diesem Hafen.
- **If der Wegplan von b sich ändert, während Welt-Ladung gebremst wartet**: Die Bremse prüft bei jedem `ladung_holen` die aktuelle Kette; es gibt keinen gespeicherten Bremszustand.
- **If eine geladene Welt-Ladung einen Umsteigehafen später über die Grenze bringt**: Erlaubt; die Prüfung gilt beim Laden. Der Überhang bleibt nach Regel 11 begrenzt.
- **If gebremste Welt-Ladung am Ursprung den Deckel füllt**: Dort ruht die Entstehung für dieses Paar (Fracht Regel 4). Nichts verfällt, entgangen ist nur Wachstum (Säule 4).
- **If die Kette einen Hafen zweimal enthält**: Unmöglich, weil der Wegplan nach wenigsten Linien rechnet; jeder Hafen wird höchstens einmal geprüft.

**Lesen und Laden**

- **If mehr als `engpass_max` Engpässe bestehen**: Die Lesesicht nennt die drei schwersten und die Gesamtzahl.
- **If die Lesesicht im Zeitraffer gelesen wird**: Sie liefert den Stand zur gelesenen Zeit; ob Marken erscheinen, entscheidet die Darstellung (Art Bible: keine Engpass-Marken im Lauf).
- **If ein Spielstand geladen wird**: `belegt`, Warteschlangen und `stau_seit` kommen aus dem Schlüssel `engpass`; nichts wird neu berechnet. Weicht `belegt` von der Zahl der Schiffe Am Kai ab, ist der Stand fehlerhaft und fällt unter die Prüfsummen-Regeln des Kerns.
- **If `wertvoll` immer mindestens so gut ist wie `aelteste`** (nichts verfällt, liegengelassene billige Fracht kostet nichts): Das ist für den MVP hingenommen; das Fach Beim Laden wird im Playtest beobachtet (Entscheidung des Nutzers, 2026-11-22, Cross-Review D2).

## Dependencies

**Vorgelagert** (dieses System liest sie oder wird von ihnen gerufen)

| System | Art | Schnittstelle | Status |
| ---- | ---- | ---- | ---- |
| Simulationskern | hart | Kommandos und Ablehnung (Regeln 11 bis 14), Besitzer (Regel 16), Zustandsschlüssel (Regel 26), Fork (Regel 25), Fehlerzähler (Regel 7); keine Ereignisarten, keine Zufallsindizes | Approved; Regel 16 nennt die Kaikapazität ohne eigene `quelle` (Nachzug 2026-11-13 ausgeführt) |
| Weltdaten | hart | `start_kais` je Hafen, Häfen, Distanzen, `kapazitaet` (Ladeprüfungen) | Approved |
| Liniennetz und Takt | hart | `takt_h` je Linie (Lesesicht) für `dichter_takt`, `takt_stufen_s` und `linien_max` als Bezugswerte; dieses System liefert die Zahl wartender Schiffe je Linie | Approved; nennt dieses System mit `takt_h` und den wartenden Schiffen je Linie (Nachzug 2026-11-13 ausgeführt) |
| Fracht und Nachfrage | hart | ruft `lade_regeln(besitzer, hafen)` und wendet Bremse, Reihenfolge und Höchstmenge in `ladung_holen` an; dieses System liest wartende Ladung je Besitzer und Hafen; `deckel_teu` als Bezug | Approved; Regel 9 ruft `lade_regeln`, die Abhängigkeit ist hart (Nachzug 2026-11-13 ausgeführt) |
| Schiffe und Reisen | hart | ruft `kai_anfragen` (Antwort `am_kai` oder `warten`), `kai_freigeben`, `kai_verlassen`; dieses System ruft `kai_zugewiesen`; liest Posten, Linie und `quelle` je Schiff; `grund_s`, `je_teu_s`, `halt_s` als Bezug | Approved; Regel 9 nennt `kai_zugewiesen` und die Antworten `am_kai` und `warten`, die Lade-Reihenfolge läuft über Fracht (Nachzug 2026-11-13 ausgeführt) |

**Nachgelagert** (lesen dieses System oder geben ihm Kommandos)

| System | Art | Schnittstelle | Status |
| ---- | ---- | ---- | ---- |
| Wirtschaft und Abrechnung | weich | bietet `erloes_je_teu(herkunft, ziel)` an; `wert_ersatz` ist `erloes_je_teu` (Entscheidung des Nutzers, 2026-11-13; umgestellt 2026-11-22, Cross-Review W9). Ein Engpass verursacht keine Kosten, nur entgangene Erlöse (Entscheidung des Nutzers, Säule 4) | Approved |
| Investitionen und Netzstile | hart (für Kais) | ruft `kais_setzen` als Teil von `kai_kaufen`, besitzt `kais_max` | Approved |
| Brennpunkte und Maßnahmen | hart | liest Engpassliste und Lesesicht, gibt `grundsatz_setzen`, ruft dessen Prüfung über `kommando_pruefen` ohne Wirkung | `design/gdd/brennpunkte-und-massnahmen.md` |
| KI-Reederei | hart | dieselben Kommandos und Lesesicht | Approved (`design/gdd/ki-reederei.md`) |
| Prognose | weich | rechnet im Fork mit dem ganzen Schlüssel `engpass` | Approved (Stand 2026-11-22) |
| Nachweis | weich | Zuordnung von Grundsatz-Wechseln offen (Open Questions) | Approved (Stand 2026-11-22) |
| Karte und Netzdarstellung | hart | Lesesicht, Engpass-Marke | Approved |
| Entscheidungs-Oberfläche | hart | Lesesicht, Grundsätze-Blatt | Approved |
| Spielstand | hart für dieses System | Abschnitt `engpass` sichern und laden, Version 1, Migrationen (Spielstand Regeln 6 und 12) | Approved |

**Systemindex:** Zeile 6 nennt alle fünf vorgelagerten Systeme. In Phase 5 kommen Engpass und Grundsätze bei Investitionen und Netzstile (12), KI-Reederei (13) und Entscheidungs-Oberfläche (17) als Abhängigkeit hinzu; Brennpunkte (9) und Karte (15) nennen es schon.

## Visual/Audio Requirements

`art-director` konsultiert. Alle dp- und ms-Werte sind Startwerte. Das Zeichnen gehört Karte und Netzdarstellung; dieses GDD legt die Bedeutung fest. Die Kette „Wartet auf Kai“ regelt Schiffe und Reisen, die Frachtpunkte regelt Fracht und Nachfrage.

**Grundsatz** (Art Bible Abschnitte 1 bis 3): Der Engpass hat genau ein Zeichen, den gekerbten Zinnober-Rhombus. Er sagt nur „hier ist eine Regel nötig“. Den Grund zeigt das Nachbarzeichen, das ohnehin auf der Karte steht: beim Grund Kai die Kette, beim Grund Umstieg die Frachtpunkte. Das Panel nennt den Grund als Wort. Kein Pulsieren, kein Glühen, keine Zinnober-Fläche, kein roter Text; Grund und Kontrast der Karte bleiben wie im Ruhebetrieb.

**Marke und Grund**

| Lage am Hafen | Marke | Sichtbarer Beleg | Panel |
| ---- | ---- | ---- | ---- |
| Stau, kürzer als `stau_dauer_s` | keine | Kette | „Stau“ |
| Kai-Engpass | Rhombus | Kette | „Kai“ |
| Frachtberg, Deckel erreicht | keine | 5 Punkte oder Zahl | kein Engpass |
| Umstieg-Engpass | Rhombus | 5 Punkte, ab 720 TEU dazu die Zahl (wie Fracht und Nachfrage) | „Umstieg“ |
| Beide Gründe | ein Rhombus | Kette und Punkte | „Kai und Umstieg“, der schwerere Grund zuerst |
| Engpass jenseits der drei gemeldeten | keine | wie Stau oder Frachtberg | Liste: „und N weitere“ |
| Engpass einer fremden Reederei | keine | fremde Kette | nicht genannt |

- **Form:** Ein gefüllter Rhombus für alle Gründe, 16 dp, 2 dp Knochenweiß-Rand, Einschnitt an der vom Hafen abgewandten Spitze. Keine Variante je Grund und keine Glyphe in der Marke; eine zweite Form schwächte die Unterscheidung von Kerbe und Marke (Art Bible Abschnitt 3). 16 dp statt 14 dp wegen des Befunds zu Protanopie (Art Bible Abschnitt 4).
- **Kai gegen Stau:** Stau ist Kette ohne Marke, Kai-Engpass Kette mit Marke.
- **Umstieg gegen Frachtberg:** Deckel und Grenze sind beide 600, haben aber verschiedene Bezüge: der Deckel Welt-Ladung je Paar, die Grenze Ladung von b je Hafen. Ein Hafen über dem Deckel bekommt nur eine Marke, wenn die Ladung von b `umstieg_grenze_teu` erreicht. Fünf Punkte ohne Marke sind möglich und gewollt (Antwort an Fracht und Nachfrage, Visual/Audio). Bei Platzmangel zeigt der Hafen 1 Punkt und die Zahl.
- **Grenze der Meldung:** Engpässe jenseits der drei gemeldeten sehen aus wie Stau oder Frachtberg; nur Liste und Hafen-Panel trennen sie. Die Liste nennt die Gesamtzahl in Knochen-Zwei, ohne Marke.
- **Fremde Reedereien:** keine Marke. Zinnober heißt „Eingriff nötig“, fremde Regeln kann der Spieler nicht ändern (Prinzip 3). Die Darstellung liest die Engpassliste nur für den Besitzer des Spielers.
- **Kais:** Die Kaizahl steht nicht auf der Karte. Kerben nutzten spitze Winkel, die Marke und Nachweis vorbehalten sind; Querstriche wären mit den Stundenmarken verwechselbar; im 10-dp-Kern ist kein Platz. Das Hafen-Panel nennt `kais`, `belegt`, `kai_last_pm` und `kais_noetig`.

**Platzwahl** (Art Bible Abschnitt 3, Schiffe und Reisen): Fest stehen Hafen, Ringe, Routen und der Korridor der Abfahrtsreihe. Das Bahnenband (18 dp, Karte und Netzdarstellung; Entscheidung des Nutzers 2026-12-22) gilt immer als reserviert, auch ohne aktive Prognose, damit die Marke beim Öffnen eines Brennpunkts nicht springt. Danach wählt die Marke, dann die Frachtpunkte, dann der Name, zuletzt das Reede-Feld, das nie im Sektor der Marke liegt. Die Marke sitzt neben dem Hafen, nie an der Route, weil ein Engpass einem Hafen gehört: im größten routenfreien Sektor, mindestens 4 dp zu Ring und Route, mindestens 6 dp zu Name und Frachtpunkten. **Rückfall (Ergänzung zur Art Bible):** Reicht kein Sektor, rückt die Marke auf der Winkelhalbierenden des größten Sektors nach außen, bis die Abstände gelten, mit 12 dp zum Bildrand; reicht auch das nicht, nimmt sie den nächstgrößeren Sektor. Frachtpunkte und Name weichen nach ihren Dichte-Stufen.

**Wechsel und Rückmeldungen**

| Moment | Sichtbar, live | Im Nachholen |
| ---- | ---- | ---- |
| Öffnen, Rückkehr-Ansicht | Alle Marken setzen gleichzeitig mit den Frachtpunkten ein, nachdem der Logstreifen in 150 ms hinausgefahren ist: 200 ms, Deckkraft 0 auf 100 %, Größe 70 auf 100 %, ohne Überschwingen | keine Marken während des Laufs |
| Engpass entsteht im Besuch | Keine neue Marke: Die Marken eines Besuchs stehen beim Öffnen fest, live verschwinden sie nur. Der neue Engpass steht sofort in Liste und Panel, seine Marke setzt beim nächsten Öffnen ein (Entscheidung des Nutzers, 2026-11-13) | entfällt |
| Engpass endet | Marke blendet in 200 ms aus, ohne Akzent und ohne Häkchen | Endstand |
| `grundsatz_setzen` | Marke bleibt; sie verschwindet erst, wenn die Warteschlange leer ist oder die Ladung unter die Grenze fällt | entfällt |
| `kais_setzen` (höher) | Marke kann im selben Kommando ausblenden, wenn die Zuweisung die Warteschlange leert | entfällt |
| Brennpunkt geöffnet | Marke am gewählten Hafen bleibt sichtbar, die übrigen liegen unter der Abdeckung | entfällt |

Bei reduzierter Bewegung nur das Schlussbild, ohne Übergang.

**Audio.** Keine eigenen Töne, wie bei Schiffe und Reisen sowie Fracht und Nachfrage. Ein Ton beim Entstehen eines Engpasses wäre ein Alarm und widerspräche Säule 4. Hinweis an `audio-director`: kein Ton beim Entstehen oder Enden eines Engpasses; für `grundsatz_setzen` und `kais_setzen` höchstens ein Ton je Spielerbefehl, Entscheidung dort.

**Geltende Grundsätze:** Art Bible Abschnitt 1 (Visuelle Regel, Prinzip 3, Zinnober nur als kleine gekerbte Marke), Abschnitt 2 (Zustand Engpass, höchstens drei Marken, keine Marken im Zeitraffer), Abschnitt 3 („Ecke heißt Aussage“, Formtabelle, Kerbe gegen Marke, Platzwahl), Abschnitt 4 (Zinnober-Grenzwerte, Randpflicht, Farbfehlsicht, Marke in Listen zitiert, nie roter Text). **Keine Ausnahme zur Art Bible**; zwei Ergänzungen, wo sie schweigt: Rückfall der Platzwahl und Verhalten im laufenden Besuch (Satz beim Öffnen).

**Nur im Spieltest zu beurteilen:** ob 16 dp bei Protanopie und Deuteranopie im Freien reichen; ob „Kette mit Marke“ schnell genug von „Kette ohne Marke“ zu trennen ist; ob Spieler fünf Punkte ohne Marke als „kein Handlungsbedarf“ lesen; ob die Marke an einem Knoten mit 12 Linien Platz findet.

**QA-Screenshots** (`production/qa/evidence/`): `eg-stau-ohne-marke.png`, `eg-kai-engpass.png`, `eg-umstieg-engpass.png`, `eg-frachtberg-ohne-marke.png`, `eg-beide-gruende.png`, `eg-drei-von-fuenf.png`, `eg-fremder-stau.png`, `eg-zeitraffer-ohne-marke.png`, `eg-rueckkehr-einsetzen.png`, `eg-platzwahl-knoten.png` (12 Linien, Dichte-Stufe 2 oder 3, mit Prognose-Bahn), `eg-platzwahl-bildrand.png`, `eg-graustufen.png`, `eg-protanopie.png`, `eg-deuteranopie.png`.

## Game Feel

Alle ms-Werte sind Startwerte, auf dem iPhone 18 Pro zu messen.

**Zielgefühl.** Der Spieler stellt eine Hausregel um und greift nie nach einem Schiff. Die Antwort auf den Tipp ist sofort, die Wirkung kommt mit den Stunden, nicht im Moment des Tipps: Mit `kurz_laden` werden die nächsten Liegezeiten kürzer, und ein knapper Kai-Stau kann sich auflösen; ein deutlich überlasteter Kai braucht einen weiteren Kai oder eine Maßnahme. Eine Wahl Am Kai verteilt nur das Warten anders auf die Linien.

| Moment | Ziel | Regel |
| ---- | ---- | ---- |
| Tipp auf eine Wahl in einem Fach | sichtbare Antwort in höchstens 100 ms | Ändert nur die Anzeige, erzeugt kein Kommando. Der Satz zur Folge der gewählten Wahl steht als Lesezeile im Kopf des Blatts (UX-Spec `kontor.md`, F, Entscheidung des Nutzers 2026-12-07) |
| Unveränderte Wahl | sofort | „Grundsatz setzen“ ist gesperrt; `wahl_unveraendert` erreicht den Kern so nicht |
| Tipp auf „Grundsatz setzen“ bis zur Antwort des Kerns | Element ab dem ersten Tipp gesperrt; bleibt die Antwort länger als `sichern_verzug_ms` (Startwert 100 ms, data file, Besitzer Entscheidungs-Oberfläche) aus, zusätzlich „Wird gesichert“ | Entscheidungs-Oberfläche Regel 11 (UX-Spec `panels.md`, P1, und `kontor.md`, KO1, Entscheidung des Nutzers 2026-12-07) |
| Annahme | Anzeige wechselt mit der Journal-Bestätigung (Simulationskern Regel 11) | Das Feld der Wahl zeigt Kerbe und „Maßnahme gesetzt“; der Satz „Gilt ab der nächsten Zuweisung.“ steht als Lesezeile im Kopf des Blatts (UX-Spec `kontor.md`, KO2, Entscheidung des Nutzers 2026-12-07). Die Engpass-Marke bleibt, bis der Engpass wirklich endet (Visual/Audio) |
| Ablehnung oder Schreiben scheitert | im selben Frame wie die Antwort | Grund im Klartext, Karte unverändert, kein Zinnober; `nicht_gesichert` meldet der Kern |

**Gewicht.** Grundsätze kosten nichts und lassen sich jederzeit zurückstellen; darum gibt es keine Nachfrage und kein Rückgängig. Wählen und Setzen sind getrennt, damit ein Tipp im Daumenbereich nie versehentlich eine Regel ändert.

**Während der Wirkung.** Schiffe am Kai und ihre Liegezeiten bleiben unberührt (Regel 9); nichts springt. Der Spieler sieht die Wirkung über die Kette „Wartet auf Kai“ und die Frachtpunkte beim nächsten Besuch.

**Nicht verwendet.** Kein Bildschirmwackeln, keine Partikel, kein Ton, keine Haptik als Bedeutungsträger.

## UI Requirements

`ux-designer` nicht konsultiert — Lean-Modus. Vor der Produktion von Hand prüfen.

Das System besitzt keine eigenen Screens. Es liefert Inhalte an Karte und Netzdarstellung, Brennpunkte und Maßnahmen und die Entscheidungs-Oberfläche; die verbindliche Form legt die UX-Spezifikation fest. Alle Bedienelemente liegen im Daumenbereich (Säule 2) und messen mindestens 44 dp (Startwert).

**Abläufe**

| Ablauf | Inhalt | Kommando |
| ---- | ---- | ---- |
| Grundsätze ändern | Blatt „Grundsätze der Reederei“ mit drei Reitern (Am Kai, Beim Laden, Bei Stau). Je Reiter die Wahlen als zweizeilige Felder; die geltende Wahl trägt „gilt jetzt“; darunter „Grundsatz setzen“. Der Satz zur Folge der gewählten Wahl, ohne Wahl der geltenden, steht als Lesezeile im Kopf des Blatts, nicht in den Feldern (UX-Spec `kontor.md`, F, Entscheidung des Nutzers 2026-12-07). Nach der Annahme zeigt das Feld Kerbe und „Maßnahme gesetzt“, der Kopf „Gilt ab der nächsten Zuweisung.“ (KO2). Ein Hinweis nennt die beiden festen Regeln (Umsteige-Bremse, Alterssicherung) | `grundsatz_setzen` |
| Engpässe ansehen | Liste der gemeldeten Engpässe (höchstens 3) mit zitierter Marke, Hafen, Grund als Wort und einer Zeile Beleg; darunter „und N weitere“. Ein Tipp öffnet das Brennpunkt-Sheet, nicht das Hafen-Panel (UX-Spec `panels.md`, P7, Entscheidung des Nutzers 2026-12-07; Spec `brennpunkt.md`) | keines |
| Kai ansehen | Im Hafen-Panel der Abschnitt Kai: Kais, belegt, Kai-Last, nötige Kais, Warteschlange, eigene Umsteiger, geltender Grundsatz Am Kai, Zeile „Hilft hier“. Die Verweise „Maßnahmen ansehen“ (Brennpunkte und Maßnahmen), der Kaikauf von Investitionen und Netzstile und „Kurz laden einstellen“ (öffnet das Blatt auf dem Reiter Bei Stau; entfällt, wenn `kurz_laden` gilt) sind Einträge im Listenbereich, keine Knöpfe und keine Felder (UX-Spec `panels.md`, P6, Entscheidung des Nutzers 2026-12-07). Bei Umstieg: „Hilft hier: Maßnahme an der Weiterlinie“ und nur der Eintrag „Maßnahmen ansehen“ | keines; Kaikauf über Investitionen (`kais_setzen`) |

Ob ein Kai gekauft werden darf und was er kostet, entscheidet Investitionen und Netzstile.

**Anzeige aus der Lesesicht**

| Feld | Anzeige | Sonderfall |
| ---- | ---- | ---- |
| `kais`, `belegt` | „Kais: 1, belegt 1“ | |
| `kai_last_pm` | „Kai-Last 107 %“ mit `rund_div(kai_last_pm, 10)` | keine eigene Linie am Hafen: Zeile entfällt |
| `kais_noetig` | „Für ruhigen Betrieb: 2 Kais“ | `kais_noetig ≤ kais`: Zeile entfällt |
| Warteschlange | „Warten auf Kai: 3 Schiffe“, darunter je Schiff Klasse und Linie in aktueller Reihenfolge | leer: Zeile entfällt; Alterssicherung: Zusatz „wartet seit mindestens N h, geht vor“ mit N = `rund_div(stau_dauer_s, 3600)` |
| `stau_seit` | „Stau seit 9 h“, Stunden mit `rund_div(jetzt − stau_seit, 3600)` | unter 3600 s: „Stau seit unter 1 h“ |
| wartende Ladung von b, Bremse | „Eigene Umsteiger hier: 240 von 600 TEU“ | ab der Grenze: „Umsteiger gebremst: 780 von 600 TEU“ |
| Engpass, Gründe | Titelzusatz „Kai“, „Umstieg“ oder „Kai und Umstieg“, der schwerere Grund zuerst | kein Engpass: kein Zusatz, keine Marke |
| Gesamtzahl | „und N weitere“, N = Gesamtzahl − gemeldete Engpässe | N = 0: Zeile entfällt |
| Engpass-Gründe | „Hilft hier: Kai, Maßnahme. Mildert: Kurz laden“ (Kai) beziehungsweise „Hilft hier: Maßnahme an der Weiterlinie“ (Umstieg), nach der Tabelle bei Regel 13 | kein Engpass: Zeile entfällt; gilt `kurz_laden` schon, fehlt „Mildert: Kurz laden“ |
| wartende Schiffe je Linie | im Linien-Panel „2 Schiffe warten auf Kai“ | 0: Zeile entfällt |
| Grundsätze | Name der geltenden Wahl je Fach | |

Zustände erscheinen immer als Wort, nie nur als Form; die Marke wird in Listen nur zitiert, nie als roter Text (Art Bible Abschnitt 4).

**Texte der Wahlen** (Sprachschlüssel)

| Wahl | Name | Satz zur Folge |
| ---- | ---- | ---- |
| `zuerst_da` | Wer zuerst kommt | Schiffe gehen in der Reihenfolge ihrer Ankunft an den Kai. |
| `dichter_takt` | Dichter Takt zuerst | Linien mit kürzerem Takt gehen vor. Andere Linien warten länger. |
| `wenig_arbeit` | Wenig Arbeit zuerst | Schiffe mit wenig Ladung zum Löschen gehen vor. Volle warten länger. |
| `aelteste` | Älteste zuerst | Die Fracht, die am längsten wartet, fährt zuerst. |
| `direkt` | Direkte Fracht zuerst | Fracht ohne Umstieg fährt vor Umsteigern. |
| `wertvoll` | Wertvolle Fracht zuerst | Fracht mit weitem Ziel fährt zuerst. |
| `voll_laden` | Voll laden | Schiffe laden immer bis zur vollen Kapazität. |
| `kurz_laden` | Kurz laden | Warten weitere Schiffe, lädt ein Schiff höchstens N TEU und macht schneller Platz. (N = `kurz_teu`) |

**Ablehnungstexte** (Sprachschlüssel, im Knochenweiß des Panels)

| Grund | Text |
| ---- | ---- |
| `fach_unbekannt`, `wahl_unbekannt` | Diese Einstellung gibt es nicht. |
| `wahl_unveraendert` | Dieser Grundsatz gilt schon. |
| `hafen_unbekannt` | Diesen Hafen gibt es nicht. |
| `kais_ungueltig` | Ein Hafen hat 1 bis N Kais. (N = `kais_max`) |
| `kais_unveraendert` | Der Hafen hat schon N Kais. Bei N = 1 eigener Sprachschlüssel: Der Hafen hat schon 1 Kai. |

## Cross-References

Alle genannten GDDs sind Approved. **Nachzug** heißt: Ein freigegebenes GDD muss Text ändern; das geschieht nur mit eigener Freigabe des Nutzers. Alle vier Nachzüge sind am 2026-11-13 mit Freigabe des Nutzers ausgeführt.

| Dieses GDD | Bezieht sich auf | Inhalt | Status |
| ---- | ---- | ---- | ---- |
| Regeln 1, 16, 17, Kommandos | `design/gdd/simulationskern.md` Regeln 7, 8, 11 bis 14, 16, 25, 26, 27 | Kommandos, Besitzer, Zustandsschlüssel, Fork, Fehlerzähler, Rückfallregeln in der Simulation | vorhanden; **Nachzug** Regel 16: Kaikapazität ohne eigene `quelle` bestätigen |
| Regel 1, Formulas | `design/gdd/weltdaten.md` | `start_kais`, Distanzen, `kapazitaet` | vorhanden; Weltdaten nennt `start_kais` als offen bei diesem GDD, jetzt beantwortet |
| Regeln 7, 8, 15 | `design/gdd/liniennetz-und-takt.md` Lesesicht, Regel 12, Open Question „unterbesetzt gegen Stau“ | `takt_h`, Reede belegt keinen Kai, wartende Schiffe je Linie | vorhanden; **Nachzug**: Abhängigkeitszeile von „Lage, `frei_ab`“ auf „`takt_h`; liefert wartende Schiffe je Linie“, Open Question beantwortet |
| Regeln 10 bis 12, Formulas | `design/gdd/fracht-und-nachfrage.md` Regeln 4, 5, 7 bis 9, 14; Visual/Audio „Am Deckel“; Open Questions | Bremse, Lade-Reihenfolge, Höchstmenge, Deckel, Wegplan, Marke über dem Deckel, Umsteigehafen ohne Grenze | vorhanden; **Nachzug**: Regel 9 ruft `lade_regeln` und wendet Filter, Ordnung und Höchstmenge an; Abhängigkeit wird hart; Visual-Zeile verweist auf dieses GDD; zwei Open Questions beantwortet |
| Regeln 2 bis 5, 8, Formulas | `design/gdd/schiffe-und-reisen.md` Regeln 5, 6, 9 bis 11, 16, 19; Phasen 20/30/40; `grund_s`, `je_teu_s`, `halt_s` | Kai-Aufrufe, Warteschlange, Liegezeit | vorhanden; **Nachzug**: Rückruf `kai_zugewiesen`, Antwort `am_kai`/`warten`, Lade-Reihenfolge läuft über Fracht; `EG-Double` und die früher mit „vorläufig: Engpass und Grundsätze“ markierten ACs gegen dieses GDD prüfen (Tags dort am 2026-11-23 gestrichen) |
| Regel 7 `wertvoll`, Dependencies | `design/gdd/wirtschaft-und-abrechnung.md` Regel 6, Edge Case Kosten | `erloes_je_teu` als Ordnungswert in `wert_ersatz`; Engpass ohne Kosten | Approved; umgestellt 2026-11-22 (Cross-Review W9) |
| Overview, Regeln 10 bis 13 | `design/gdd/game-concept.md` Säulen 1 und 4, Kernmechanik 4 | Rückfallregeln, stabiles Niveau, zwei bis drei Grundsätze | vorhanden |
| Visual/Audio, UI | `design/art/art-bible.md` Abschnitte 1 bis 4 | Zinnober-Rhombus, höchstens 3 Marken, Platzwahl, Farbfehlsicht | vorhanden; zwei Ergänzungen (Rückfall der Platzwahl, Satz beim Öffnen) |
| Kommando `kais_setzen`, `kais_max` | Investitionen und Netzstile | Kaikauf, Kosten, Besitz von `kais_max` | vorhanden (Approved): `kai_kaufen` mit festem `kai_preis`, kein Rückbau |
| Engpassliste, `grundsatz_setzen` | Brennpunkte und Maßnahmen | Engpass als Brennpunkt, Grundsatz als Maßnahme | vorhanden (Nachzug 2026-11-13) |
| Kommandos | KI-Reederei | dieselben Kommandos, Standard-Grundsätze | vorhanden (Approved): `grundsatz_setzen` nur für Bei Stau und Beim Laden, nie Am Kai (KI-Reederei Regel 7) |
| Visual/Audio, UI | Karte und Netzdarstellung, Entscheidungs-Oberfläche | Marke, Platzwahl, Grundsätze-Blatt, Hafen-Panel | Approved |
| Regel 9, Open Questions | Nachweis, Prognose | Zuordnung von Grundsatz-Wechseln, Fork | offen |

## Acceptance Criteria

`qa-lead` konsultiert; die Zahlen sind nachgerechnet, die Kriterien nicht ausgeführt, weil es noch keinen Code gibt.

**Testvoraussetzungen**

- Fixture `EG-Netz` in `tests/fixtures/engpass_und_grundsaetze/`: Häfen 1 bis 6 und Distanzen `W1` aus `tests/fixtures/schiffe-und-reisen/`, Kennung 99 unbekannt, Klassen K (`kapazitaet` 120) und H (300). Besitzer 1 (Spieler) hat X = [1, 2], Y = [2, 3], Z = [3, 4], alle `takt_s` 21600; Besitzer 2 hat N = [5, 6]. Umsteigehäfen von Besitzer 1 sind 2 und 3. Ketten nach Wegplan: 1→4 [2, 3], 4→1 [3, 2], 2→4 [3], 3→1 [2], 1→3 [2], 1→2 [].
- Regeldaten `E0`: `stau_dauer_s` 21600, `umstieg_grenze_teu` 600, `kurz_teu` 60, `kais_max` 4, `engpass_max` 3, `start_kais` 1, an Hafen 5 2 (Testwert; Weltdaten setzt `start_kais` überall auf 1); `grund_s` 1200, `je_teu_s` 6.
- `SR-Double` ersetzt Schiffe und Reisen in Logic-ACs: ruft `kai_anfragen`, `kai_freigeben`, `kai_verlassen` in vorgegebener Folge, liefert je Schiff `quelle`, Besitzer, Linie, `takt_h` und Lösch-Menge und protokolliert jedes `kai_zugewiesen` mit Sekunde.
- `FN-Double` ersetzt Fracht und Nachfrage in Logic-ACs: liefert die eingestellte wartende Ladung je (Besitzer, Hafen), Standard 0, und protokolliert die Antworten auf `lade_regeln`.
- Bremse, Ladefolge und `kurz_laden` laufen mit dem echten Fracht und Nachfrage (Testseam `ladung_anlegen`, `ZW-Stub`-Rückfall, kein Seed) und dem echten Schiffe und Reisen; die Nachzüge in Fracht Regel 9 und Schiffe `kai_zugewiesen` sind ausgeführt.
- S1, S2, … sind Schiffe von Besitzer 1 mit aufsteigender `quelle`, F1 gehört Besitzer 2. w(h) ist die wartende Ladung von Besitzer 1 an Hafen h. T ist 1794090000, E der Fehlerzähler des Kerns, P die Zustandsprüfsumme. Gelesen wird am Ende der genannten Sekunde.
- Szenario `EG`: `EG-Netz`, `E0`, Schiffe-Regeldaten `S1`, alle Kais 1, X und Y je 2 K, Z 1 K. Keine Entstehung (`aufkommen` 0); ein Testtreiber legt alle 3600 s 60 TEU Welt-Ladung 1→4 an Hafen 1 an, solange dort weniger als 600 TEU davon warten. 60 Tage.
- „vorläufig“ kennzeichnet nur noch Kriterien, die an einer offenen Frage, einer Messung oder einer noch fehlenden UX-Spezifikation hängen. Alle MVP-GDDs, auch der Simulationskern, sind Approved (Gate-Check Lauf 3, 2026-11-23).
- Logic liegt in `tests/unit/engpass_und_grundsaetze/`, Integration in `tests/integration/engpass_und_grundsaetze/`. Es gibt keine `@playwright/test`-Suite; Web-Prüfungen laufen über `playwright@claude-plugins-official`. Screenshots (Hochformat, iPhone 18 Pro) und JSON der Messseite liegen in `production/qa/evidence/`.

**Formeln**

- **AC-1** (Logic) **GIVEN** `kapazitaet_max` 300, **WHEN** Regeldaten mit `stau_dauer_s` 21600, 9600 und 9599 geladen werden, **THEN** werden alle angenommen, nur 9599 warnt (2 · (1200 + 6 · 600) = 9600).
- **AC-2** (Logic) **GIVEN** die Tabelle, **WHEN** `schwere_pm` rechnet, **THEN** gilt die Ergebnisspalte.

| jetzt − stau_seit | Warteschlange | w | schwere_pm | Prüfpunkt |
| ---- | ---- | ---- | ---- | ---- |
| 32400 | nicht leer | 0 | 1500 | Beispiel |
| 21600 | nicht leer | 0 | 1000 | Schwelle `≥` |
| 21599 | nicht leer | 0 | 0 | unter Schwelle, obwohl `rund_div` 1000 ergäbe |
| 21654 / 21653 | nicht leer | 0 | 1003 / 1002 | 1002,5 rundet auf |
| – | leer | 780 | 1300 | Umstieg |
| – | leer | 600 / 599 | 1000 / 0 | Schwelle |
| – | leer | 602 | 1003 | 1003,3 rundet ab |
| 23760 | nicht leer | 780 | 1300 | max aus 1100 und 1300 |
| 2^33 | nicht leer | 0 | 397682157 | kein Überlauf |

- **AC-3** (Logic) **GIVEN** `kapazitaet_max` 300, **WHEN** `umstieg_grenze_teu` 600 beziehungsweise 599 geladen wird, **THEN** wird 600 angenommen, 599 abgelehnt, und die alten Regeldaten bleiben gültig.
- **AC-4** (Logic) **GIVEN** `kurz_teu` 60, **WHEN** `liegezeit_kurz_s` für (geloescht, geladen) rechnet, **THEN** ergibt (300, 300) 3360, (120, 120) 2280, (100, 40) 2040, (0, 0) 1200. `kurz_teu` 120 bei `kapazitaet_min` 120 erzeugt die Warnung.
- **AC-5** (Logic; die Prüfung gehört Investitionen und Netzstile, dort AC-4) **GIVEN** `kais_max` 4, **WHEN** `start_kais` 4 beziehungsweise 5 an Hafen 3 geladen wird, **THEN** wird 4 angenommen und 5 abgelehnt.
- **AC-6** (Logic) **GIVEN** Kai-Staus von Besitzer 1 seit 38880, 32400, 32400, 25920, 21600 s an den Häfen 4, 3, 2, 6, 1 (Schweren 1800, 1500, 1500, 1200, 1000) und F1 seit 50000 s wartend an Hafen 5, **WHEN** die Engpassliste von Besitzer 1 gelesen wird, **THEN** nennt sie die Häfen 4, 2, 3 in dieser Folge und die Gesamtzahl 5; Hafen 5 fehlt.
- **AC-7** (Logic) **GIVEN** an Hafen 2 Welt-Ladung 2→3 und 2→4 und Ladung von b 1→3, **WHEN** `wert_ersatz` gelesen wird, **THEN** ist er 12 000, 8 000 und 17 000 (`erloes_grund` 2 000, `erloes_je_sm` 50; Distanzen 200, 120 und 300 sm); es zählt die Herkunft, nicht der aktuelle Hafen.
- **AC-8** (Logic) **GIVEN** die Tabelle, **WHEN** `kai_last_pm` und `kais_noetig` rechnen, **THEN** gilt die Ergebnisspalte, P bleibt unverändert.

| anlaeufe_tag | halt_s | kais | kai_last_pm | kais_noetig | Prüfpunkt |
| ---- | ---- | ---- | ---- | ---- | ---- |
| 48 | 3000 | 1 / 2 / 3 / 4 | 1667 / 833 / 556 / 417 | 2 | schlimmster Knoten |
| 18 | 3000 | 1 / 2 | 625 / 313 | 1 | 312,5 rundet auf |
| 48 | 1920 | 1 | 1067 | 2 | Küstenfrachter |
| 45 | 1920 | 1 | 1000 | 1 | genau 86400 s |
| 0 | 3000 | 1 | 0 | 0 | keine Linie |

**Kais (Regeln 1 bis 6)**

- **AC-9** (Logic, Quelle: Weltdaten) **GIVEN** `E0` und ein neuer Zustand, **WHEN** die Lesesicht gelesen wird, **THEN** hat Besitzer 1 an Hafen 5 2 Kais, sonst 1, Besitzer 0 keine, und `engpass` hat keinen Eintrag für Paare ohne Schiffe. **WHEN** `kais_setzen(1, 3, 2)`, dann `kais_setzen(1, 3, 1)` angenommen sind (nur im Test; im Spiel kein Rückbau, Investitionen und Netzstile Regel 13), **THEN** ist der Schlüssel bitgleich mit dem neuen Zustand.
- **AC-10** (Logic) **GIVEN** Hafen 2 mit 1 Kai, **WHEN** `kai_anfragen` in T für S1, in T + 10 für S2 und in T + 20 für F1 kommt, **THEN** lauten die Antworten `am_kai`, `warten`, `am_kai`; Besitzer 1 hat `belegt` 1, Warteschlange nur S2 mit `anfrage_t` T + 10, `stau_seit` T + 10.
- **AC-11** (Logic) **GIVEN** Hafen 2 mit 1 Kai, S1 am Kai, S2 und S3 wartend seit T, **WHEN** in T + 100 `kai_freigeben(S1)` kommt, **THEN** protokolliert `SR-Double` genau ein `kai_zugewiesen(S2)` in T + 100, `belegt` ist 1, `stau_seit` bleibt T. Nach `kai_freigeben(S2)` folgt `kai_zugewiesen(S3)`, `stau_seit` ist `KEINE`.
- **AC-12** (Integration; Schiffe `kai_zugewiesen`) **GIVEN** Hafen 2 mit 1 Kai, A am Kai mit `liegezeit_ende` t, W1 wartend seit t − 100, C mit `ankunft` in t, eingefügt in der Folge C, A, **WHEN** t läuft, **THEN** kommt `kai_freigeben(A)` (Phase 20) vor `kai_anfragen(C)` (Phase 40), W1 ist am Kai, C wartet, `stau_seit` ist t, die Schwere 0. **GIVEN** zusätzlich W2 wartend seit t − 50, **THEN** warten danach W2 und C, und `stau_seit` bleibt t − 100.
- **AC-13** (Logic) **GIVEN** S2 als einzigen Wartenden, **WHEN** `kai_verlassen(S2)` kommt, **THEN** bleibt `belegt`, die Warteschlange ist leer, `stau_seit` `KEINE`, kein `kai_zugewiesen`.
- **AC-14** (Logic) **GIVEN** Hafen 2 mit 1 Kai, S1 am Kai, S2, S3, S4 wartend, **WHEN** `kais_setzen(1, 2, 3)` in T angenommen ist, **THEN** kommen in T `kai_zugewiesen(S2)` und `kai_zugewiesen(S3)`, S4 wartet. **GIVEN** 2 Kais belegt und S3 wartend, **WHEN** `kais_setzen(1, 2, 1)` angenommen ist (nur im Test; im Spiel kein Rückbau, Investitionen und Netzstile Regel 13), **THEN** bleibt `belegt` 2; erst das zweite `kai_freigeben` weist S3 zu.
- **AC-15** (Logic) **GIVEN** S1 am Kai, S2 wartend, **WHEN** `kai_anfragen(S1)`, `kai_anfragen(S2)`, `kai_freigeben(S2)`, `kai_verlassen(S1)` kommen, **THEN** bleiben `belegt`, Warteschlange und `stau_seit` unverändert, E steigt um 4. `kai_freigeben` bei `belegt` 0 lässt `belegt` 0, E steigt um 1.

**Grundsätze (Regeln 7 bis 9)**

- **AC-16** (Logic) **GIVEN** Hafen 2 mit 1 Kai, wartend S1 (`anfrage_t` T, `takt_h` 24, Lösch-Menge 120), S2 (T + 100, 6, 0), S3 (T + 50, 6, 40), **WHEN** in T + 1000, T + 2000, T + 3000 freigegeben wird, **THEN** ist die Folge bei `zuerst_da` S1, S3, S2, bei `dichter_takt` S3, S2, S1, bei `wenig_arbeit` S2, S3, S1. Bei gleicher `anfrage_t` geht die kleinere `quelle` vor. Neue Reedereien haben `zuerst_da`, `aelteste`, `voll_laden`.
- **AC-17** (Logic, Alterssicherung) **GIVEN** `dichter_takt`, wartend S1 (`anfrage_t` T, `takt_h` 24) und S2 (T + 3600, 6), **WHEN** in T + 21599 freigegeben wird, **THEN** geht S2 an den Kai; **WHEN** in T + 21600, **THEN** S1, und die Lesesicht davor markiert nur S1. **GIVEN** S1 und S3 (`takt_h` 6) beide mit `anfrage_t` T, **WHEN** in T + 21600 freigegeben wird, **THEN** geht S1 vor.
- **AC-18** (Integration) **GIVEN** ein leeres Y-Schiff (K) an Hafen 2 Richtung 3 und dort P1 Welt 2→3 (60 TEU, `warten_seit` T + 100), P2 von b 1→3 (60, T + 200), P3 Welt 2→4 (60, T), **WHEN** geladen wird, **THEN** lädt es bei `aelteste` P3, P1, bei `direkt` P1, P2, bei `wertvoll` P2, P1.
- **AC-19** (Logic) **GIVEN** S1 am Kai, wartend S2 (T, Lösch-Menge 120), S3 (T + 10, 80), S4 (T + 20, 0), **WHEN** in t `liegezeit_ende` von S1 und `grundsatz_setzen(am_kai, wenig_arbeit)` zusammenfallen, **THEN** geht in t S2 an den Kai, bei der nächsten Freigabe S4; Liegezeit und Posten von S1 bleiben unverändert.
- **AC-20** (Integration) **GIVEN** `kurz_laden`, ein Y-Schiff (K) mit 100 TEU für Hafen 2 und 200 TEU ladbarer Fracht, **WHEN** es den Kai bekommt, während S9 wartet, **THEN** liefert `lade_regeln(1, 2)` 60, es lädt 60 TEU und liegt 2160 s. Ohne Wartenden lädt es 120 TEU (2520 s), bei nur 40 TEU Fracht 40 (2040 s); bei `voll_laden` liefert `lade_regeln` `KEINE`. Bei `kais_setzen` um 2 sieht das erste zugewiesene Schiff den zweiten Wartenden noch.

**Umsteige-Bremse (Regeln 10 bis 12)**, alle Integration

- **AC-21** **GIVEN** ein X-Schiff an Hafen 1 Richtung 2, frei 120, dort Welt-Ladung 1→4 60 TEU, 1→3 30, 1→2 30, **WHEN** mit w(2), w(3) der Tabelle geladen wird, **THEN** gilt die Ergebnisspalte. 700 TEU Welt-Ladung an Hafen 2 und 700 TEU von Besitzer 2 an Hafen 3 ändern w nicht.

| w(2) | w(3) | geladen |
| ---- | ---- | ---- |
| 599 | 599 | 1→4, 1→3, 1→2 |
| 600 | 0 | 1→2 |
| 0 | 600 | 1→3, 1→2 |

- **AC-22** (keine Verklemmung) **GIVEN** `EG-Netz` ohne Zufluss, an Hafen 2 600 TEU von b nach 4 und 60 TEU Welt 2→4, an Hafen 3 600 TEU von b nach 1 und 60 TEU Welt 3→1, je ein K auf X, Y, Z, **WHEN** 20 Tage laufen, **THEN** lädt jedes Y-Schiff an Hafen 2 und 3 `min(frei, eigene Ladung seiner Richtung)` TEU, die Welt-Ladung wartet, bis w am nächsten Umsteigehafen unter 600 fällt, am Ende sind alle 1320 TEU abgeliefert, E ist 0.
- **AC-23** (Stabilität) **GIVEN** `EG`, **WHEN** 60 Tage laufen und w nach jedem Ereignis gelesen wird, **THEN** gilt immer w(2) ≤ 839 (599 + 2 · 120) und w(3) ≤ 1678 (599 + 839 + 2 · 120), das Maximum von w(3) in Tag 31 bis 60 übersteigt das in Tag 1 bis 30 nicht, an Hafen 4 kommen in jedem 10-Tage-Fenster ab Tag 11 mindestens 600 TEU an, keine Ladung verschwindet, E ist 0.
- **AC-24** **GIVEN** 600 TEU von b über `ladung_zurueck` an Hafen 2, **WHEN** an Hafen 1 Welt-Ladung 1→4 laden soll, **THEN** bleibt sie liegen, und Hafen 2 meldet Umstieg. Enthält der Wegplan danach Hafen 2 nicht mehr, wird sie beim nächsten `ladung_holen` geladen.

**Engpässe und Lesesicht (Regeln 13 bis 15)**

- **AC-25** (Logic) **GIVEN** Hafen 3, `jetzt` T + 32400, 1 Kai belegt, wartend S1 (Z, seit T) und S2 (Y, seit T + 20000), `stau_seit` T, w(3) 780, **WHEN** die Lesesicht gelesen wird, **THEN** enthält sie `kais` 1, `belegt` 1, Folge S1, S2 mit Markierung an S1, `stau_seit` T, w 780, Bremse ja, `kai_last_pm` 178 (8 · 1920 s), `kais_noetig` 1, Gründe Kai (1500) vor Umstieg (1300), Schwere 1500, je Linie Z und Y 1 wartendes Schiff. Tausend Lesungen lassen P, E und die Protokolle unverändert. Bei 28080 s und w 780 (beide 1300) steht Kai zuerst.
- **AC-26** (Logic) **GIVEN** 1 Kai, **WHEN** gelesen wird, **THEN** ist die Lage Frei bei `belegt` 0, Voll bei 1 ohne Wartende, Stau bei 21599 s, Kai-Engpass bei 21600 s; die Bremse ist Offen bei w 599 und Gebremst bei 600. `engpass` speichert keinen Engpass.

**Kommandos**

- **AC-27** (Logic) **GIVEN** Standard-Grundsätze, **WHEN** `grundsatz_setzen` geprüft wird, **THEN** gilt die Tabelle; Ablehnungen lassen Log, P, E unverändert.

| Fach | Wahl | Ergebnis |
| ---- | ---- | ---- |
| `abfahrt` | `xyz` | `fach_unbekannt` |
| `am_kai` | `xyz` | `wahl_unbekannt` |
| `am_kai` | `voll_laden` | `wahl_unbekannt` |
| `am_kai` | `zuerst_da` | `wahl_unveraendert` |
| `bei_stau` | `kurz_laden` | angenommen, Besitzer 2 unverändert |

- **AC-28** (Logic, Quelle: Investitionen und Netzstile) **GIVEN** Hafen 5 mit 2 Kais, **WHEN** `kais_setzen_pruefen` mit (1, 99, 2), (1, 99, 0), (1, 5, 0), (1, 5, 5), (1, 5, 2), (1, 5, 4) aufgerufen wird, **THEN** folgen `hafen_unbekannt`, `hafen_unbekannt`, `kais_ungueltig`, `kais_ungueltig`, `kais_unveraendert`, angenommen. Mit 4 Kais und `kais_max` 3 ergibt (1, 5, 4) `kais_ungueltig`. Die Registrierung enthält für dieses System genau `grundsatz_setzen`; `kais_setzen` ist nur Teilprüfung von `kai_kaufen` (Investitionen und Netzstile AC-6). Kein Kommando nimmt ein Schiff, Spieler und KI teilen den Eintrag.

**Determinismus und Zustand (Regeln 16 und 17)**

- **AC-29** (Integration) **GIVEN** `EG`, **WHEN** es zweimal headless läuft, einmal mit umgekehrter Einfügefolge gleichzeitiger Ereignisse, **THEN** sind `engpass`, Log und P bitgleich, das System zieht 0 Zufallswerte, plant 0 Ereignisse, E ist 0. Dasselbe gilt im Web-Build in Chromium und Safari auf dem iPhone 18 Pro.
- **AC-30** (Integration) **GIVEN** `EG`, **WHEN** es live, in einem Stück nachgeholt und mit Speichern und Laden an Tag 12 bei bestehender Warteschlange an Hafen 3 läuft, **THEN** ist P in allen Läufen gleich, und `stau_seit` nach dem Laden ist der gespeicherte Wert.
- **AC-31** (Logic) **GIVEN** zwei Zustände mit denselben Wartenden, eingereiht als S3, S1, S2 beziehungsweise S1, S2, S3, und Abweichungen an (2, 3) und (1, 5), **WHEN** gespeichert wird, **THEN** sind beide Schlüssel bitgleich: Version 1, Paare nach (Besitzer, Hafen), Warteschlangen nach `quelle`, mit `anfrage_t`, `stau_seit` und Grundsätzen.
- **AC-32** (Integration) **GIVEN** `EG` an Tag 12, **WHEN** ein Fork `grundsatz_setzen` und `kai_kaufen` ausführt und 5 Tage rechnet, **THEN** bleiben P, `engpass` und `kasse` des Hauptverlaufs unverändert, und der Fork startet mit bitgleicher Kopie.

**Visual** (umgesetzt in Karte und Netzdarstellung)

- **AC-33** **GIVEN** Hafen 3 mit Stau seit 21599 s, seit 21600 s und mit Kai 1500 plus w 780, **WHEN** `eg-stau-ohne-marke.png`, `eg-kai-engpass.png`, `eg-beide-gruende.png` entstehen, **THEN** zeigt das erste die Kette ohne Marke, die anderen genau einen gefüllten Rhombus von 16 dp mit 2 dp Rand in Knochenweiß und Kerbe an der abgewandten Spitze, das dritte mit Kette, Punkten und Panel „Kai und Umstieg“. Kein Pulsieren, Glühen oder roter Text.
- **AC-34** **GIVEN** w(3) 600 beziehungsweise 600 TEU Welt-Ladung am Deckel bei w 0, **WHEN** `eg-umstieg-engpass.png` und `eg-frachtberg-ohne-marke.png` entstehen, **THEN** zeigt das erste Rhombus, 5 Punkte und „Umstieg“, das zweite 5 Punkte ohne Marke.
- **AC-35** **GIVEN** die Lage aus AC-6, **WHEN** `eg-drei-von-fuenf.png` und `eg-fremder-stau.png` entstehen, **THEN** tragen nur die Häfen 4, 2, 3 eine Marke, die Liste nennt „und 2 weitere“ in Knochen-Zwei ohne Marke, Hafen 5 mit F1 hat keine Marke.
- **AC-36** **GIVEN** drei Engpässe, **WHEN** `eg-zeitraffer-ohne-marke.png` im Nachholen und `eg-rueckkehr-einsetzen.png` 100 ms nach dem Einsetzen entstehen, **THEN** zeigt das erste keine Marke; laut Playwright-Zeitstempeln setzen alle Marken mit den Frachtpunkten nach den 150 ms des Logstreifens ein und erreichen nach 200 ms 100 % Deckkraft und Größe ohne Überschwingen. Ein neuer Engpass im Besuch bekommt keine Marke, ein endender blendet in 200 ms aus, bei reduzierter Bewegung nur das Schlussbild, kein Ton.
- **AC-37** **GIVEN** ein Knoten mit 12 Linien, Dichte-Stufe 2 oder 3 und reservierter Prognose-Bahn sowie ein Hafen 20 dp vom Bildrand, **WHEN** `eg-platzwahl-knoten.png` und `eg-platzwahl-bildrand.png` mit eingeblendeten Abständen entstehen, **THEN** liegt die Marke nie an einer Route, mindestens 4 dp von Ring und Route, 6 dp von Name und Frachtpunkten, 12 dp vom Bildrand.
- **AC-38** **GIVEN** die Szene aus AC-35, **WHEN** `eg-graustufen.png`, `eg-protanopie.png`, `eg-deuteranopie.png` entstehen, **THEN** sind Marke, Rand und Kerbe erkennbar, und die Zinnober-Grenzwerte der Art Bible Abschnitt 4 gelten. Lesbarkeit im Freien beurteilt der Spieltest.

**UI** (umgesetzt in Entscheidungs-Oberfläche, Brennpunkte und Maßnahmen)

- **AC-39** (UI, Messung am Gerät) **GIVEN** das Blatt „Grundsätze der Reederei“, **WHEN** 20-mal eine andere Wahl getippt wird, **THEN** ändert sich die Anzeige nach höchstens 100 ms (Maximum, JSON), Log und P bleiben unverändert. Bei der geltenden Wahl ist „Grundsatz setzen“ gesperrt, kein Kommando erreicht den Kern.
- **AC-40** (UI) **GIVEN** ein Test-Hook verzögert die Antwort des Kerns um 300 ms beziehungsweise 50 ms, **WHEN** „Grundsatz setzen“ getippt wird, **THEN** ist der Knopf ab dem ersten Tipp gesperrt; bei 300 ms zeigt er bis 100 ms (`sichern_verzug_ms`) den Druckzustand und von 100 bis 300 ms „Wird gesichert“, bei 50 ms erscheint der Text nie (wie Entscheidungs-Oberfläche AC-16; UX-Spec `kontor.md`, KO1). Nach der Journal-Bestätigung zeigt das Feld Kerbe und „Maßnahme gesetzt“, im Kopf des Blatts steht „Gilt ab der nächsten Zuweisung.“ (KO2), die Marke bleibt. Eine Ablehnung zeigt den Grund im selben Frame. Beleg: `eg-wird-gesichert.png`.
- **AC-41** (UI) **GIVEN** die Lage aus AC-25, **WHEN** `eg-hafen-panel.png` entsteht, **THEN** stehen „Kais: 1, belegt 1“, „Kai-Last 18 %“, „Warten auf Kai: 2 Schiffe“ mit „wartet seit mindestens 6 h, geht vor“ an S1, „Stau seit 9 h“, „Umsteiger gebremst: 780 von 600 TEU“ und „Kai und Umstieg“; „Für ruhigen Betrieb“ entfällt. Bei 1067 ‰ stehen „Kai-Last 107 %“ und „Für ruhigen Betrieb: 2 Kais“, bei 3599 s „Stau seit unter 1 h“, bei 5400 s „Stau seit 2 h“.
- **AC-42** (UI) **GIVEN** die Ablehnungen aus AC-27 und AC-28, **WHEN** sie erscheinen (`eg-ablehnung-[grund].png`), **THEN** stehen die Texte der Tabelle Ablehnungstexte in Knochenweiß, darunter „Ein Hafen hat 1 bis 4 Kais.“ und „Der Hafen hat schon 2 Kais.“; die Karte bleibt unverändert, kein Zinnober. Unerreichbare Gründe löst ein Test-Hook aus.
- **AC-43** (UI) **GIVEN** das Blatt auf dem Reiter Bei Stau mit gewählter oder geltender Wahl Kurz laden, **WHEN** `eg-grundsaetze-blatt.png` und `eg-tippflaechen.png` mit Rahmen entstehen, **THEN** hat es drei Reiter, alle acht Wahlen mit Name, im Kopf den Satz zur Folge der geltenden Wahl und nach einer Wahl den der gewählten (F), `kurz_laden` mit N = 60 im Satz zur Folge, „gilt jetzt“ an der geltenden Wahl, den Hinweis auf Umsteige-Bremse und Alterssicherung, und jedes Bedienelement misst mindestens 44 × 44 dp.

## Open Questions

| Frage | Verantwortlich | Ziel |
| ---- | ---- | ---- |
| Ein Grundsatz-Wechsel plant kein Ereignis und gibt keine Tags weiter. Wie ordnet der Nachweis die Wirkung zu (Säule 3)? | Brennpunkte und Maßnahmen, Nachweis | Beantwortet von Brennpunkte und Maßnahmen: über den Kontrollverlauf ohne genau dieses Kommando (Kern Regeln 17 bis 19); Tags sind nicht nötig |
| Ist ein Grundsatz-Wechsel eine Maßnahme mit Eingriffs-ID und Prognose, oder eine Einstellung außerhalb der Brennpunkte? | Brennpunkte und Maßnahmen | Beantwortet: Jeder `grundsatz_setzen` des Spielers ist eine Maßnahme mit eigener ID, auch im Grundsätze-Blatt (Brennpunkte und Maßnahmen Regel 1) |
| ~~`wert_ersatz` auf `erloes_je_teu` umstellen, sobald Wirtschaft und Abrechnung freigegeben ist~~ | Engpass und Grundsätze, Wirtschaft und Abrechnung | Erledigt 2026-11-22 (Formel `wert_ersatz`, Cross-Review W9) |
| Welche Grundsätze wählt die KI-Reederei, und wechselt sie? | KI-Reederei | Beantwortet: Start mit dem Standard; Bei Stau auf `kurz_laden` bei einem Kai-Engpass, den ein Kaikauf nicht löst; Beim Laden auf `direkt` bei einem Umstieg-Engpass; Rückkehr zum Standard nach `ki_ruhe_s`; Am Kai bleibt fest (KI-Reederei Regel 7) |
| Kaikauf: Preis, Erlaubnis, Besitz von `kais_max`; ist ein Rückbau möglich? | Investitionen und Netzstile | Beantwortet: fester Preis `kai_preis` je Kai, Besitz von `kais_max` bei Investitionen und Netzstile, kein Rückbau (Investitionen und Netzstile Regel 13) |
| `umstieg_grenze_teu` 600 an Knoten mit vielen Weiterlinien zu früh? Zeitraffer prüfen, eventuell 1200 | Spieltest | Prüfpunkt A |
| Reichen 16 dp Marke bei Protanopie im Freien; liest man „Kette mit Marke“ schnell genug; findet die Marke an Knoten mit 12 Linien Platz? | Spieltest, Karte und Netzdarstellung | Prüfpunkt A |
| Nachzug in Fracht und Nachfrage, Schiffe und Reisen, Liniennetz und Takt sowie Kern Regel 16 ausführen | Nutzer, je GDD einzeln freigegeben | Erledigt am 2026-11-13 (Blocker 1 des Design-Reviews) |
| Töne für `grundsatz_setzen` und `kais_setzen` | `audio-director` | Bei Audio |
