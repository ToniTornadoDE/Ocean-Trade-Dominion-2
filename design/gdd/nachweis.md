# Nachweis

> **Status**: Approved (Blocker des Re-Reviews vom 2026-11-14 behoben, vom Nutzer am 2026-11-14 freigegeben; Empfehlungen eingearbeitet; Nachzug Prognose 2026-11-14)
> **Author**: Nutzer + Agenten
> **Last Updated**: 2026-12-23 (Entscheidung des Nutzers 2026-12-23: Umlauf bei aufgelöster Linie an ADR-0015 angeglichen, Edge Cases); zuvor 2026-12-22 (Entscheidung des Nutzers 2026-12-22: UI Requirements, Reihenfolge in der Liste Punkt 5, Knopf „Zur Linie“ im Sheet der Kerbe); zuvor 2026-12-22 (Folgeänderung aus ADR-Nachtrag a89f8866, ADR-0015: „Bausteine statt Satz“ in der Interaktionstabelle; keine neue Regel); zuvor 2026-12-06 (Ort des Hinweises vor dem Bestätigen nach Mockup, freigegeben vom Nutzer); zuvor 2026-12-06 (Folge-Änderungen aus ADR-0001 bis ADR-0008, freigegeben vom Nutzer); zuvor 2026-11-23 (veraltete Vorläufig-Tags bereinigt, Gate-Check Lauf 3); zuvor 2026-11-23 (Cross-Review D5: eigene Nachweis-Grenze für Investitionen); zuvor 2026-11-22 (Warnungen aus dem Cross-Review: I1, W2, W3, I11); zuvor 2026-11-22 (Status-Zellen „Designed“ auf Approved; zuvor 2026-11-22 (AC-Einleitung; zuvor Nachzüge Zeitraffer, Wirtschaft, Weltdaten, Schiffe und Reisen, Liniennetz))
> **Last Verified**: 2026-11-13
> **Implements Pillar**: Säule 3 (Jeder Eingriff zeigt sich), Säule 4 (Kurzer Besuch, volle Wirkung)

## Summary

Der Nachweis zeigt nach jedem Eingriff des Spielers, was genau dieser Eingriff gebracht hat: Er vergleicht das Spiel mit einem Kontrollverlauf ohne den Eingriff und misst den Unterschied im Betriebsergebnis. Der Spieler sieht beim nächsten Öffnen eine knochenweiße Linie mit Kerbe auf der Karte und eine Karte mit Stufe, Ursache und Betrag, verglichen mit der Prognose. So trägt das System Säule 3 („Jeder Eingriff zeigt sich“) und liefert der Test-Messung die Trefferquote der Prognose.

> **Quick reference** — Layer: `Feature` · Priority: `MVP` · Key deps: `Simulationskern, Wirtschaft und Abrechnung, Brennpunkte und Maßnahmen, Prognose`

## Overview

Der Nachweis zeigt nach einem Eingriff, was genau dieser Eingriff gebracht hat. Er vergleicht den Hauptverlauf mit einem Kontrollverlauf, der dasselbe Fenster mit gleichem Seed ohne diesen Eingriff rechnet (Simulationskern Regeln 17 bis 19). Gemessen wird das Betriebsergebnis im Fenster: Erlöse minus Betriebskosten aus dem Hauptbuch von Wirtschaft und Abrechnung. Käufe, Kredit, Zinsen und Tilgung zählen nicht, damit eine Investition nicht allein wegen ihres Preises negativ erscheint. Abgelieferte TEU und am Fensterende wartende Fracht laufen als Erklärwerte mit. Das Fenster beginnt beim Zwischenstand vor dem ersten Eingriff eines Besuchs und endet nach Kern Regel 17, spätestens nach 48 Stunden.

Der Spieler tut für den Nachweis nichts. Er sieht ihn beim ersten Öffnen nach dem Fensterende. Auf der Karte schließt sich die Messing-Strichelung der Prognose zur knochenweißen Linie mit V-Kerbe. Eine Karte nennt das Ergebnis in den Stufen der Prognose, dazu einen Satz mit der Ursache und darunter klein den Betrag in Geld. Was mehrere Eingriffe zusammen bewirken und die Einzelergebnisse nicht erklären, steht offen als „Zusammenspiel/Markt“. Ohne Kontrollverlauf heißt das Ergebnis „nicht ermittelt“; geschätzt wird nie.

Ohne dieses System bliebe Säule 3 halb erfüllt: Die Prognose verspräche eine Wirkung, die niemand prüft. Der Nachweis macht aus „Ich glaube, das hat geholfen“ ein belegtes Ergebnis, auch wenn es klein oder negativ ist. Er liefert der Test-Messung außerdem den Vergleich von Prognose und Ergebnis.

## Player Fantasy

**Das Gefühl ist „schwarz auf weiß“.** Am Abend hat der Spieler an einem Brennpunkt den Takt verdichtet und die Messing-Strichelung gesehen. Am Morgen öffnet er die App, und an derselben Stelle steht eine knochenweiße Linie mit Kerbe: „Plus · mittel, wie prognostiziert. Takt Rotterdam–Singapur von 24 h auf 12 h: 140 TEU mehr abgeliefert.“ Das Ergebnis gehört zu genau dieser Maßnahme und nicht zum Netz insgesamt, und der Spieler kann es sich selbst erklären (Art Bible, Nachweis: festgehalten, klar, belegt, endgültig).

Der Moment ist ruhig. Es gibt keine Jubelform, keinen Ton und kein Hochzählen, auch nicht bei großen Ergebnissen (Art Bible; Wirtschaft und Abrechnung, Game Feel). Ein negatives Ergebnis steht genauso nüchtern da wie ein positives. Es ist kein Tadel, sondern ein Beleg, der die nächste Entscheidung besser macht. Der Spieler prüft sein Logbuch wie ein Reeder und zieht nicht am Hebel eines Automaten.

Hier löst sich Säule 3 ein: „Vor dem Bestätigen die Prognose, danach der Nachweis.“ Der Nachweis ist zugleich der Grund zurückzukommen, denn die Prognose vom Abend wird zum Nachweis am Morgen (Konzept, Core Loop). Säule 4 gilt mit: Wer erst nach zwei Tagen kommt, sieht denselben Nachweis. Das Fenster endet spätestens nach 48 Stunden, und das Ergebnis wartet dann auf ihn.

`creative-director` nicht konsultiert (Lean-Modus); vor der Produktion manuell prüfen.

## Detailed Design

### Core Rules

**Eingriff und Fenster**

1. Ein Eingriff ist jedes Spielerkommando mit Eingriffs-ID ungleich 0 (Simulationskern Regel 15): die Maßnahmen (Brennpunkte und Maßnahmen Regel 1) und die Investitionen mit ID, nämlich `linie_kaufen`, `kai_kaufen` und `linie_aufloesen` (Investitionen und Netzstile Regeln 7 und 9). `schiff_kaufen` und `region_erschliessen` tragen die ID 0 und sind keine Eingriffe; ein gekauftes Schiff wirkt erst über `schiffszahl_setzen`, eine Maßnahme mit eigenem Nachweis. Kommandos der KI-Reederei tragen die ID 0 und bekommen nie einen Nachweis. Für Zwischenstand, Fenster, Blick und das Schließen bei einem neuen Eingriff gilt Simulationskern Regel 17; dieses GDD definiert sie nicht neu.
2. Einen eigenen Nachweis bekommt jeder Eingriff mit eigenem Kontrollverlauf, also je Fenster höchstens `eingriffe_nachweis_max` Maßnahmen und daneben höchstens `investitionen_nachweis_max` Investitionen mit ID. Die beiden Grenzen zählen getrennt; ein Kauf nimmt keiner Maßnahme den Platz (Simulationskern Regel 18; Entscheidung des Nutzers, 2026-11-22, Cross-Review D5). Weitere Eingriffe derselben Art sind „nicht ermittelt“; ihre Wirkung steckt im Rest.

**Messwerte**

3. Gemessen wird nur das Konto und Netz des Spielers. Der Nachweis liest je Verlauf fünf Werte am Zwischenstand und am Fensterende:
   - **`betriebsergebnis`** (Hauptwert): kumulierte Erlöse minus kumulierte Betriebskosten. Käufe, Kredit, Zinsen und Tilgung zählen nicht.
   - **`teu_abgeliefert`**: kumulierte abgelieferte TEU.
   - **`betriebskosten`**: kumulierte Betriebskosten. Sie gehen in den Hauptwert ein, sind aber keine Ursache im Satz, weil kein Eingriff mit ID die Flotte ändert (Formel `erklaerwert_rang`).
   - **`wartezeit_kai_s`**: kumulierte Schiffssekunden eigener Schiffe im Zustand „Wartet auf Kai“. Den Zähler führt Schiffe und Reisen (dessen Regel 20 und Formel `wartezeit_kai_s`).
   - **`fracht_wartend_teu`**: wartende Fracht auf den eigenen Linien am Fensterende. Dieser Wert ist ein Bestand, keine Differenz über die Zeit.
4. Ein kumulierter Wert ist die Summe aus „seit Spielbeginn“, den gehaltenen Hauptbuch-Zeilen und der laufenden Periode; für die laufende Periode zählen die bis zu dieser Sekunde aufgelaufenen Betriebskosten (Wirtschaft und Abrechnung Regeln 11 und 13). So ist der Wert zu jeder Spielsekunde deterministisch lesbar, auch mitten in einer Periode.
5. Das Ergebnis je Wert folgt der Kernformel `wert_haupt − wert_kontrolle_i` je Eingriff und ab zwei Eingriffen dem Rest „Zusammenspiel/Markt“ (Simulationskern Regeln 17 und 18).

**Ablauf**

6. Nimmt der Kern einen Eingriff an, legt der Nachweis einen Eintrag an: Eingriffs-ID, Kommando-Art, Ziel (Linie, Grundsatz oder Investition), alter und neuer Wert, bei einem Kauf der gezahlte Betrag, den der Nachweis bei der Annahme aus dem Kommando übernimmt und nicht aus dem Hauptbuch liest (ADR-0006), die Spielzeit `t_i` und die kumulierten Erlöse des Spielers in dieser Sekunde (`erl_ti`). Bis `t_i` sind Haupt- und Kontrollverlauf gleich; ab `t_i` misst der Nachweis diesen Eingriff (Formel `basis`). Die Erwartung hält die Prognose unter ihrem Schlüssel `prognose` je Eingriffs-ID (Prognose, Detailed Design); der Nachweis speichert keine eigene Kopie und liest sie beim Fertigstellen (Formel `vergleich`). Fehlt dort der benötigte Messpunkt (Investitionen ohne Prognose, unvollständiger Abschluss nach Pause oder Neuladen), gilt „ohne Prognose“. Wurde die Maßnahme vor dem Fertigwerden der Prognose bestätigt, rechnet die Prognose als Abschluss weiter (Prognose Regel 12), und der Vergleich gilt normal. Der Eintrag liegt in `verwaltung` und gehört nicht zur Prüfsumme (Simulationskern Regel 26, AC-17).
7. Die Ergebnisse eines Fensters erscheinen gemeinsam, erst wenn alle Verläufe dieses Fensters fertig sind oder endgültig „nicht ermittelt“ lauten. Teilergebnisse gibt es nicht.
8. **Stufe.** Der Betrag von `betriebsergebnis` wird in dieselben Stufen mit denselben Schwellen eingeteilt wie die Prognose, mit denselben Wörtern: erst die Richtung, dann die Stärke („Plus · mittel“, „Minus · klein“, „kaum Wirkung“; Prognose, UI Requirements). Die Schwellen legt die Prognose fest (Formulas).
9. **Satz.** Er nennt das Was (Kommando mit altem und neuem Wert) und das Warum (den Erklärwert mit der größten Bedeutung, Rangfolge in den Formulas). Die Texte stehen in den UI Requirements.
10. **Vergleich mit der Prognose.** „wie prognostiziert“, „stärker als prognostiziert“, „schwächer als prognostiziert“, „anders als prognostiziert“ (Richtung abweichend) oder „ohne Prognose“.
11. **Rest.** Ab zwei Eingriffen mit Kontrollverlauf steht „Zusammenspiel/Markt“ als eigene Karte unter den Eingriffen. Pille und Betrag zeigen den Rest (`rest_v`). Der Satz ist fest und nennt danach das Warum aus `erklaerwert_rang` gegen OhneAlle, falls `ursache` ≠ 0. Einen Vergleich gibt es nicht; die Stelle bleibt leer. Darunter steht immer eine Zeile „zusammen“ mit kleiner Pille und Betrag für die Gesamtwirkung des Fensters `wert_haupt − wert_ohne_alle`, eingestuft mit der Basis von OhneAlle. Die Karte wird nie versteckt. Bei einem Eingriff entfallen Rest und „zusammen“.
12. **Nicht ermittelt.** Ohne Stufe und Betrag. Der Satz nennt einen von fünf Gründen: Grenze erreicht (`eingriffe_nachweis_max` bei Maßnahmen, `investitionen_nachweis_max` bei Investitionen), Zwischenstand fehlt (auch wenn ein dritter Zwischenstand den des ältesten Fensters verdrängt, weil höchstens `zwischenstand_max` Zwischenstände gehalten werden; ADR-0006), Versuche erschöpft (`kontroll_versuche_max`), Regeldaten geändert oder Wert ungültig (Formel `wert_gueltig`). Geschätzt wird nie (Simulationskern Regel 19).

**Anzeige**

13. Bei einer Maßnahme mit Bahn und Prognose (Takt, Schiffszahl; `grundsatz_setzen` als Bogen um den Hafen) steht die Messing-Prognose bis zum Nachweis (bestätigt die Bitte aus Brennpunkte und Maßnahmen): Strichelung bei Plus, Strich-Punkt bei Minus, offener Bogen beim Grundsatz (Prognose, Visual/Audio). Sie zeigt die Stufe am Messpunkt `strich_m`, der der Spielzeit seit der Annahme folgt; ab dem Fensterende ist das die Stufe `sp`, mit der der Nachweis vergleicht (Prognose Regel 14). In der ersten Stunde nach der Annahme steht kein Strich. Beim Nachweis schließt sie sich zur knochenweißen Linie oder zum knochenweißen Bogen mit V-Kerbe. Kein Vorstrich steht, wenn die Stufe an `strich_m` „kaum Wirkung“ ist, kein Messpunkt erreicht wurde oder der Abschluss unvollständig endete; eine schon stehende Strichelung verschwindet dann ohne Übergang, und die Nachweislinie erscheint für sich. Ein `linie_kaufen` hat eine Bahn, aber keine Prognose (Investitionen und Netzstile); seine Nachweislinie erscheint immer für sich. Die Kerbe bleibt bis zum Ende des Besuchs, in dem der Nachweis zuerst erschien. Lautet das Ergebnis „nicht ermittelt“, verschwindet die Prognose ohne Kerbe.
14. Ein Kaikauf hat keine Bahn; sein Nachweis steht nur als Karte in der Liste. Bei einem Linien- oder Kaikauf steht unter dem Betrag klein „Einmalig gezahlt“ mit dem Preis; er geht nie in eine Stufe ein.
15. Rückkehr-Ansicht und Logbuch zeigen die Nachweise je Fenster. Gehalten werden die letzten `nachweis_fenster_max` Fenster.
16. Erschließung: `region_erschliessen` trägt die ID 0 (Investitionen und Netzstile Regel 8), ist kein Eingriff und bekommt keinen Nachweis. Kein Kontrollverlauf lässt sie weg; der Edge Case in Liniennetz und Takt zur Erschließung ohne spätere Linie tritt deshalb nicht ein (Open Questions).

### States and Transitions

| Zustand | Bedeutung | Karte | Übergang |
| ---- | ---- | ---- | ---- |
| Offen | Eingriff angenommen, Fenster läuft | in der ersten Stunde nach der Annahme kein Strich, danach Messing in der Stufe an `strich_m` (Regel 13) | → Wartet am Fensterende (Simulationskern Regel 17) |
| Wartet | Hauptwerte gesichert, Kontrollverlauf noch nicht gestartet | Strich fest in der Stufe `sp` | → Wird gerechnet, sobald der erste Kontrollverlauf des Fensters Rechenzeit bekommt: im Nachholen aus dem Nachweis-Vorlauf, in Live aus dem Restbudget. Ältere Fenster rechnen zuerst (ADR-0006) |
| Wird gerechnet | Kontrollverläufe laufen nacheinander. Im Nachholen rechnen sie im Nachweis-Vorlauf mit eigenem Budget, höchstens `nachweis_vorlauf_us` je Öffnen. Was danach noch offen ist, rechnet neben Live weiter, neben einer laufenden Prognose mit mindestens dem Anteil `kontroll_anteil_min` des Restbudgets (Simulationskern Regel 25; ADR-0001, Entscheidung 3; ADR-0006). Bei Drosselung oder niedrigem Akku sind sie zurückgestellt; das zählt keinen Versuch (ADR-0003) | Strich fest in der Stufe `sp`; Liste zeigt „Nachweis wird gerechnet“ | → Bereit, wenn alle Verläufe des Fensters fertig oder „nicht ermittelt“ sind |
| Bereit | Ergebnis liegt vor, Folge noch nicht gezeigt | Strichelung in Stufe `sp` (ohne Vorstrich: nichts) | → Gesehen im Auslöser der Folge (Visual/Audio Requirements, Schließen der Striche, Schritt 0), auch wenn die Folge ohne Animation endet. Der Auslöser kommt beim ersten Öffnen danach; wird das Fenster während eines Besuchs fertig, kommt er sofort bei freier Karte, sonst sobald die Karte wieder frei ist (Entscheidung des Nutzers, 2026-11-21) |
| Gesehen | im laufenden Besuch angezeigt | Linie mit Kerbe | → Im Logbuch, wenn dieser Besuch endet |
| Im Logbuch | nur noch in der Liste | nichts | → Verworfen, wenn älter als `nachweis_fenster_max` Fenster |

„Nicht ermittelt“ ist ein Ergebnis und kein eigener Zustand; es durchläuft Bereit, Gesehen und Im Logbuch, nur ohne Kerbe.

### Interactions with Other Systems

| System | Richtung | Daten | Besitzer der Schnittstelle |
| ---- | ---- | ---- | ---- |
| Simulationskern | Nachweis nutzt | Kontrollverläufe, Zwischenstand, Fensterende, Eingriffs-IDs, Log, Status „nicht ermittelt“, `verwaltung` | Kern |
| Wirtschaft und Abrechnung | liest in Haupt- und Kontrollverlauf | kumulierte Erlöse, Betriebskosten, TEU | Wirtschaft (Werte), Nachweis (Wahl des Werts) |
| Fracht und Nachfrage | liest | wartende TEU auf den eigenen Linien | Fracht |
| Schiffe und Reisen | liest | `wartezeit_kai_s` je Besitzer (Schiffe und Reisen Regel 20) | Schiffe und Reisen |
| Brennpunkte und Maßnahmen | liest | Kommando und ID je Maßnahme | Kern, Brennpunkte |
| Investitionen und Netzstile | liest | Investitionen mit ID (`linie_kaufen`, `kai_kaufen`, `linie_aufloesen`); den gezahlten Preis liest der Nachweis aus dem angenommenen Kommando (Regel 6) | Investitionen |
| Prognose | liest | Ablage je Eingriffs-ID (`delta` und Basis je Messpunkt), Schwellen der Stufen | Prognose |
| Karte und Netzdarstellung; Zeitraffer, Rückkehr, Logbuch | lesen | Lesesicht: Einträge, Zustände, Stufe, Bausteine des Satzes (den Satz baut die Darstellung), Betrag, Vergleich (Folgeänderung 2026-12-22 aus ADR-Nachtrag a89f8866, ADR-0015) | Nachweis |
| Test-Messung | liest | Prognose-Stufe und Ergebnis-Stufe je Eingriff | Nachweis |

`game-designer` und `systems-designer` nicht konsultiert (Lean-Modus); vor der Produktion manuell prüfen.

## Formulas

Alle Werte sind Ganzzahlen; Geld steht als Rohzahl mit `skala_geld` = 100 (Wirtschaft und Abrechnung), 5250 heißt also 52,50 Geld. Divisionen nutzen `rund_div` auf Beträgen, das Vorzeichen wird außen gesetzt (Simulationskern Regeln 7 und 8). Die Ergebnisformeln `eingriffs_ergebnis` und `zusammenspiel_rest` gehören dem Kern und werden hier nur je Messwert angewandt. Vorschläge von `systems-designer` und `economy-designer`, Entscheidungen des Nutzers vom 2026-11-14.

### wert_kumuliert

The wert_kumuliert formula is defined as:

`wert_kumuliert(v, t) = S_v + Σ_(p gehalten) Z_v,p + L_v(t)` für v ∈ {erloes, teu, betrieb}; `wert_kumuliert(betriebsergebnis, t) = wert_kumuliert(erloes, t) − wert_kumuliert(betrieb, t)`; `wert_kumuliert(wartezeit_kai_s, t) = wartezeit_kai_s(1, t)` (Schiffe und Reisen, Formel `wartezeit_kai_s`)

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| v | enum | erloes, teu, betrieb, wartezeit_kai_s | constant | Messwert; `betriebsergebnis` folgt aus erloes und betrieb |
| t | int | 0 bis 2^40 | calculated | Spielsekunde: Zwischenstand oder Fensterende |
| S_v | int | 0 bis 2^63−1 | calculated | Summe seit Spielbeginn je Art (Wirtschaft Regel 11), sättigend |
| Z_v,p | int | 0 bis 2^63−1 | calculated | Hauptbuch-Zeile der gehaltenen Periode p, höchstens `perioden_max` (14) |
| L_v(t) | int | 0 bis 5 · 10^14 | calculated | Laufende Periode bis Sekunde t; bei `betrieb` die Betriebskosten-Formel aus Wirtschaft mit Periodenende t |
| wartezeit_kai_s(1, t) | int | 0 bis 1000 · 2^40 | Schiffe und Reisen | Schiffssekunden eigener Schiffe in „Wartet auf Kai“ (Schiffe und Reisen Regel 20) |

**Output Range:** Je Fluss 0 bis 2^63−1, `betriebsergebnis` ±(2^63−1). Käufe, Kredit, Zinsen und Tilgung sind nie enthalten. Ist ein Summand gesättigt, ist der Wert ungültig (`wert_gueltig`).
**Example:** Spieler mit einem Küstenfrachter, erste Periode. S = 0, keine gehaltenen Zeilen, laufende Erlöse 1 575 000, Betrieb nach 28 800 s: rund_div(28 800 · 800 000, 86 400) = 266 667. `betriebsergebnis` = 1 575 000 − 266 667 = 1 308 333 (13 083,33 Geld).

### fenster_delta und Ergebnis je Messwert

The fenster_delta formula is defined as:

`fenster_delta(v, X) = wert_kumuliert(v, t_ende) − wert_kumuliert(v, t_z)` für Flusswerte; `fenster_delta(fracht_wartend_teu, X) = bestand_wartend(X, t_ende)`; `ergebnis_v,i = fenster_delta(v, Haupt) − fenster_delta(v, Kontrolle_i)`; `rest_v = (fenster_delta(v, Haupt) − fenster_delta(v, OhneAlle)) − Σ_i ergebnis_v,i`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| X | enum | Haupt, Kontrolle_i, OhneAlle | constant | Verlauf (Simulationskern Regeln 17 und 18) |
| t_z | int | 0 bis 2^40 | calculated | Spielzeit des Zwischenstands |
| t_ende | int | t_z bis t_z + `fenster_max_s` | calculated | Gesichertes Fensterende, gleich für alle Verläufe des Fensters |
| bestand_wartend | int | 0 bis 10^7 | calculated | Wartende TEU auf den eigenen Linien am Fensterende (Lesesicht Fracht und Nachfrage) |
| ergebnis_v,i | int | Betrag bis 2^61 | calculated | Kernformel `eingriffs_ergebnis` für Messwert v |
| rest_v | int | Betrag bis 2^61 | calculated | Kernformel `zusammenspiel_rest` für Messwert v; entfällt bei k < 2 |

**Output Range:** Betrag bis 2^61, negativ erlaubt. Der Startwert am Zwischenstand ist in allen Verläufen gleich und kürzt sich im Ergebnis heraus; er wird nur für die Basis der Stufe gebraucht.
**Example:** Fenster 28 800 s, Eingriff `takt_setzen(A, 24 h → 12 h)`; die zusätzlichen Abfahrten fahren zugeteilte Schiffe, die sonst auf Reede auf ihre Abfahrt warten (Liniennetz und Takt Regel 12). Haupt: Erlöse 2 205 000, TEU 420, Betrieb 800 000, Wartezeit 14 400 s, wartend 10 TEU. Kontrolle: Erlöse 1 575 000, TEU 300, Betrieb 800 000, Wartezeit 7 200 s, wartend 6 TEU. Der Betrieb ist gleich, weil beide Verläufe dieselben drei Schiffe besitzen und Schiffe auf Reede dieselben Kosten tragen (Wirtschaft und Abrechnung Regel 9, Punkt 1). `ergebnis_betriebsergebnis` = 1 405 000 − 775 000 = 630 000 (6 300,00 Geld). Erklärwerte: Δteu +120, Δbetrieb 0, Δwartezeit +7 200, Δwartend +4.

### basis

The basis formula is defined as:

`basis = max(min(erloese_fenster_x, deckel), basis_boden)` mit `basis_boden = max(1, rund_div(laenge_s · bk_min, 86 400))`; `laenge_s` ist beim Eingriff i `t_ende − t_i`, beim Rest und bei „zusammen“ `t_ende − t_z`, bei der Prognose-Stufe `sp` die Länge des gewählten Messpunkts (Entscheidung des Nutzers, 2026-11-14: Messung je Eingriff ab dem Eingriff)

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| erloese_fenster_x | int | 0 bis 2^63−1 | calculated | beim Eingriff i `wert_kumuliert(erloes, Kontrolle_i, t_ende) − erl_ti` (Regel 6); für den Rest und für „zusammen“ der Verlauf OhneAlle; bei `sp` die Erlöse der Basis am Messpunkt aus der Ablage der Prognose |
| deckel | int | 9 · 10^15 | constant | Klemme gegen Überlauf in `stufe`; im Spiel nie erreicht |
| bk_min | int | 1 bis 10^9 | calculated | Kleinstes `betriebskosten_tag` aller Schiffsklassen (Weltdaten, Zahlen aus Wirtschaft); Start 800 000 |
| basis_boden | int | 1 bis 2 · 10^9 | calculated | Betrieb eines Schiffs der günstigsten Klasse über `laenge_s`, mindestens 1 |
| laenge_s | int | 0 bis `fenster_max_s` | calculated | `t_ende − t_i` je Eingriff, `t_ende − t_z` bei Rest und „zusammen“, Messpunktlänge bei `sp` |
| t_i, erl_ti | int | t_z bis t_ende; 0 bis 2^63−1 | calculated | Spielzeit des Eingriffs i und kumulierte Erlöse in dieser Sekunde (Regel 6) |

**Output Range:** Mindestens `basis_boden` > 0, also nie Division durch null. Der Boden wächst mit der Fensterlänge, damit kurze und lange Fenster ohne Erlös vergleichbar bleiben.
**Example:** Fenster 28 800 s: `basis_boden` = rund_div(28 800 · 800 000, 86 400) = 266 667. Mit `erloese_fenster_x` = 1 575 000 ist `basis` = 1 575 000. Ein Fenster von 48 h ohne Erlös hat `basis` = 1 600 000.

### stufe

The stufe formula is defined as:

`d = min(|ergebnis|, deckel)`; `ebene = [d · 1000 ≥ stufe_klein_pm · basis] + [d · 1000 ≥ stufe_mittel_pm · basis] + [d · 1000 ≥ stufe_gross_pm · basis]`; `stufe_idx = sign(ergebnis) · ebene`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| ergebnis | int | Betrag bis 2^61 | calculated | `ergebnis_betriebsergebnis,i` oder `rest_betriebsergebnis` |
| basis | int | wie oben | calculated | Formel `basis` |
| stufe_klein_pm | int | 10 bis 50 | data file | Schwelle „klein“, Start 20; gemeinsam mit Prognose |
| stufe_mittel_pm | int | 50 bis 150 | data file | Schwelle „mittel“, Start 80; gemeinsam mit Prognose |
| stufe_gross_pm | int | 120 bis 400 | data file | Schwelle „groß“, Start 200; gemeinsam mit Prognose |
| ebene | int | 0 bis 3 | calculated | 0 kaum Wirkung, 1 klein, 2 mittel, 3 groß |
| stufe_idx | int | −3 bis +3 | calculated | Stufe mit Richtung |

**Output Range:** −3 bis +3. Die drei Schwellen sind streng aufsteigend. Es gibt keine Division; das größte Produkt ist d · 1000 ≤ 9 · 10^18 < 2^63 (d ist durch `deckel` begrenzt; Schwelle · `basis` ≤ 400 · 9 · 10^15 = 3,6 · 10^18). Ergebnis 0 ergibt Ebene 0.
**Example:** `basis` = 1 575 000, `ergebnis` = 630 000: d · 1000 = 630 000 000 erreicht 31 500 000, 126 000 000 und 315 000 000, also `stufe_idx` = +3 (Plus · groß). Ein Ergebnis von 100 000 ergibt Ebene 1 (klein). Ein Rest von 25 000 bei `basis` 1 500 000 bleibt unter 30 000 000, also Ebene 0.

### vergleich

The vergleich formula is defined as:

`vergleich = 9`, wenn keine Prognose-Stufe vorliegt; sonst `2`, wenn `sp · se < 0`; sonst `sign(|se| − |sp|)`. Zusätzlich `abstand = se − sp`.

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| sp | int | −3 bis +3 | calculated | Prognose-Stufe am letzten erreichten Messpunkt der Prognose, der höchstens `t_ende − t_i` liegt (bei kürzerer Länge der erste Messpunkt, falls erreicht; sonst „ohne Prognose“); gerechnet mit `stufe` aus `delta` und `basis` dieses Messpunkts (Regel 6) |
| se | int | −3 bis +3 | calculated | `stufe_idx` des Nachweises |
| vergleich | int | −1, 0, +1, 2, 9 | calculated | −1 schwächer, 0 wie, +1 stärker, 2 anders (Richtung abweichend), 9 ohne Prognose |
| abstand | int | −6 bis +6 | calculated | Für die Test-Messung; entfällt bei 9 |

**Output Range:** Fünf Codes. Ist eine Stufe 0, entsteht nie „anders“: sp = 0 und se ≠ 0 ergibt „stärker“, sp ≠ 0 und se = 0 „schwächer“, beide 0 „wie“.
**Example:** sp = +2, se = +3 ergibt +1 („stärker als prognostiziert“), abstand +1. sp = +1, se = −1 ergibt 2 („anders als prognostiziert“).

### erklaerwert_rang

The erklaerwert_rang formula is defined as:

`m = rund_div(erl_H + erl_X, teu_H + teu_X)`, bei Nenner 0 `m = erloes_grund`; `bk = rund_div(Σ_c n_c · betriebskosten_tag_c, Σ_c n_c)`, bei Σ n_c = 0 `bk = 0`;
`c_teu = Δteu · m`; `c_wz = −sign(Δws) · rund_div(rund_div(|Δws| · bk, 86 400) · gew_wz_pm, 1000)`; `c_wt = −sign(Δw) · rund_div(|Δw| · m · gew_wt_pm, 1000)`;
`ursache = argmax |c_v|` über alle v mit `sign(c_v) = sign(ergebnis)` und `|c_v| · 1000 ≥ ursache_min_pm · |ergebnis|`; bei Gleichstand der kleinere Index in der Reihenfolge 1 teu, 2 wartezeit, 3 wartend; ohne Kandidat oder bei Ebene 0 `ursache = 0`.

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| erl_H, erl_X, teu_H, teu_X | int | 0 bis 2^63−1 | calculated | Fenster-Erlöse und -TEU von Haupt und dem verglichenen Verlauf (beim Rest OhneAlle) |
| m | int | 2 000 bis 52 000 | calculated | Mittlerer Erlös je TEU im Fenster; Rückfall `erloes_grund` (Wirtschaft) |
| n_c, betriebskosten_tag_c | int | wie Wirtschaft | calculated | Eigene Schiffe je Klasse im Hauptverlauf am Fensterende und ihre Tageskosten |
| bk | int | 0 bis 10^9 | calculated | Mittlere Betriebskosten je Schiff und Tag |
| Δteu, Δws, Δw | int | Δws bis 1,728 · 10^8 (1 000 Schiffe · 172 800 s), Δteu und Δw bis 10^7 | calculated | `ergebnis_v` für teu, wartezeit_kai_s, fracht_wartend_teu |
| gew_wz_pm | int | 0 bis 2000 | data file | Gewicht der Wartezeit, Start 1000 |
| gew_wt_pm | int | 0 bis 2000 | data file | Gewicht der wartenden Fracht, Start 500 |
| ursache_min_pm | int | 100 bis 500 | data file | Mindestanteil am Ergebnis, Start 200 |
| ursache | int | 0 bis 3 | calculated | Dominanter Erklärwert für den Satz, 0 = keine eindeutige Ursache |

**Output Range:** 0 bis 3, deterministisch. Größtes Produkt Δws · bk ≤ 1,73 · 10^17 < 2^63, unter der Annahme von höchstens 1 000 eigenen Schiffen und einem Fenster von höchstens 172 800 s (Δws ≤ 1,728 · 10^8, bk ≤ 10^9); geteilt wird vor der Gewichtung. Wartezeit und wartende Fracht sind Ursachen, keine Bestandteile des Betriebsergebnisses; `c_teu` ergibt das Ergebnis bis auf den Streckenmix. Ohne eindeutige Ursache nennt der Satz nur das Was. Die Betriebskosten sind keine Ursache: Kein Eingriff mit ID ändert den Flottenbesitz (Investitionen und Netzstile Regeln 8 und 14), und Schiffe auf Reede kosten wie fahrende (Wirtschaft und Abrechnung Regel 9, Punkt 1). Δbetrieb ist zwischen Haupt- und Kontrollverlauf daher meist 0 (Entscheidung des Nutzers, 2026-11-14); die Ausnahme steht in den Edge Cases.
**Example:** Werte aus `fenster_delta`: m = rund_div(3 780 000, 720) = 5 250, bk = 800 000. c_teu = 630 000, c_wz = −66 667, c_wt = −10 500. Das Ergebnis ist positiv; nur c_teu hat dasselbe Vorzeichen und 630 000 · 1000 ≥ 200 · 630 000. `ursache` = 1: „120 TEU mehr abgeliefert“. Probe: c_teu = 630 000 = `ergebnis`.

### wert_gueltig

The wert_gueltig formula is defined as:

`wert_gueltig = ¬ gesaettigt(Summanden von wert_kumuliert in allen Verläufen des Fensters, an t_z und t_ende)`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| gesaettigt | bool | wahr, falsch | calculated | Ein Summand steht auf 2^63−1 (Sättigung nach Simulationskern) |
| wert_gueltig | bool | wahr, falsch | calculated | Falsch: Ergebnis „nicht ermittelt“, Grund „Wert ungültig“ |

**Output Range:** Wahr oder falsch. Geprüft werden nur `erloes` und `betrieb`; ein ungültiger Erklärwert setzt nur dessen `c_v` auf 0. Es wird nie geschätzt.
**Example:** Erlöse seit Spielbeginn im Hauptverlauf gesättigt: alle Eingriffe des Fensters lauten „nicht ermittelt (Wert ungültig)“, die Strichelung verschwindet ohne Kerbe.

`systems-designer` und `economy-designer` konsultiert. Die Schwellen `stufe_klein_pm`, `stufe_mittel_pm` und `stufe_gross_pm` sind gemeinsam mit Prognose und gelten erst als fest, wenn das Prognose-GDD sie übernimmt (Open Questions).

## Edge Cases

**Mehrere Eingriffe im Fenster**

- **If ein späterer Eingriff einen früheren auf demselben Ziel zurücknimmt** (etwa Takt 24 h → 12 h, dann 12 h → 24 h): Beide behalten ihren eigenen Nachweis (Brennpunkte und Maßnahmen, Edge Cases; Simulationskern Regel 18). Der Kontrollverlauf ohne den ersten enthält noch die Rücknahme, sein Ergebnis liegt daher nahe 0; das Ergebnis der Rücknahme ist deutlich, und der Rest gleicht beides aus. Der Satz erkennt den Fall daran, dass ein späterer Eingriff dasselbe Ziel und denselben Parameter auf den Wert vor dem früheren setzt, und nutzt den Baustein „Rücknahme“: der erste „galt nur {Dauer}“, die Rücknahme „ohne sie hätte …“, der Rest „Die Rücknahme hob den ersten Eingriff auf“. Die Zeile „zusammen“ der Rest-Karte (Regel 11) zeigt hier die Gesamtwirkung beider Eingriffe, meist nahe 0. Zusammenfassen gibt es nicht, weil es Simulationskern Regel 18 ändern würde (Open Questions).
- **If zwei Eingriffe auf dasselbe Ziel in dieselbe Richtung gehen** (Takt 24 h → 12 h → 8 h): Beide bekommen einen eigenen Nachweis; der Satz nennt jeweils alten und neuen Wert. Die gemeinsame Wirkung steht in der Zeile „zusammen“ der Rest-Karte (Regel 11).
- **If der Spieler viele kleine Schritte setzt, um mehr Nachweise zu bekommen**: Nur `eingriffe_nachweis_max` Maßnahmen und `investitionen_nachweis_max` Investitionen je Fenster haben einen Kontrollverlauf, die übrigen sind „nicht ermittelt“ (Regel 2). Es gibt weder Belohnung noch Strafe; der Nachweis zahlt nichts aus.
- **If ein Fenster mehr als `eingriffe_nachweis_max` Maßnahmen oder mehr als `investitionen_nachweis_max` Investitionen hat**: Die Plätze gehen je Art in Log-Reihenfolge an die ersten Eingriffe (Simulationskern Regel 18). Die späteren lauten „nicht ermittelt“ mit Grund „Grenze erreicht“; ihre Wirkung steckt im Rest, sobald k ≥ 2 ist. Bei k = 1 gibt es keinen Rest, und die Wirkung der späteren bleibt unbenannt; die Liste sagt das im Satz der nicht ermittelten Karte.

**Fenster und Zeit**

- **If das Fenster kürzer ist als ein Umlauf der betroffenen Linie** (vorzeitiges Ende durch einen neuen Eingriff nach Simulationskern Regel 17 oder Umlauf über `fenster_max_s`): Die Stufe gilt. Der Satz ergänzt „Das Fenster war kürzer als ein Umlauf (X h von Y h); spätere Wirkung fehlt.“ X ist die Länge ab dem Eingriff (`t_ende − t_i`). Den Umlauf liest der Nachweis aus Liniennetz und Takt zum Fensterende; bei einer im Fenster aufgelösten Linie gilt der Umlauf beim Annehmen des Eingriffs (ADR-0015, Nachtrag 2026-12-22; Entscheidung des Nutzers 2026-12-23). Bei einem Grundsatz-Wechsel oder Kaikauf entfällt der Hinweis. Minuten werden im Satz abgerundet, Stunden auf ganze Stunden gerundet (`rund_div`).
- **If der Spieler neun Tage fehlt**: Das Fenster endete nach `fenster_max_s`, der Hauptwert ist dort gesichert (Simulationskern AC-70). Damit steht die Zielzeit fest, und die Kontrollaufträge des Fensters sind fällig. Beim nächsten Öffnen rechnen sie schon während des Nachholens im Nachweis-Vorlauf, mit eigenem Budget von höchstens `nachweis_vorlauf_us` (Simulationskern Regel 25; ADR-0001, Entscheidung 3; ADR-0006). Meist steht das Ergebnis deshalb beim Übergang nach Live fest, und der Nachweis erscheint in der Folge mit „Fenster 48 h“. Reicht das Budget nicht, rechnet der Rest neben Live weiter, und die Liste zeigt bis dahin „Nachweis wird gerechnet“. Das Öffnen ändert den Wert nicht.
- **If ein Eingriff in der Sekunde eines Stichtags liegt**: Kein Sprung im Messwert, weil der Nachweis die laufenden Betriebskosten bis zur Sekunde liest (Regel 4, Wirtschaft und Abrechnung Regel 13); dieselbe Maßnahme eine Sekunde vor und nach dem Stichtag misst bis auf die Fensterlage gleich.
- **If ein neuer Besuch beginnt, während ein Fenster noch „Wird gerechnet“ ist**: Neue Eingriffe sind erlaubt und öffnen ein neues Fenster. Das alte Fenster rechnet zuerst weiter, im Nachholen im Nachweis-Vorlauf und danach neben Live. Es rechnet immer nur ein Kontrollverlauf, das älteste Fenster zuerst (Simulationskern Edge Cases; ADR-0006). Das gilt, solange höchstens `zwischenstand_max` (2) Fenster offen sind; für ein drittes gilt der folgende Fall. Die Liste zeigt das alte Fenster als „Nachweis wird gerechnet“ über dem neuen.
- **If zwei Fenster noch offene Kontrollaufträge haben und ein Eingriff einen dritten Zwischenstand anlegt**: Es bleibt bei `zwischenstand_max` 2 Zwischenständen. Der neue Zwischenstand verdrängt den des ältesten Fensters. Alle offenen Aufträge dieses Fensters lauten dann „nicht ermittelt“ mit dem Grund „Zwischenstand fehlt“ (Regel 12; ADR-0006, S2-a). Aufträge dieses Fensters, die schon fertig sind, behalten ihr Ergebnis. Damit ist das Fenster fertig und wird nach Regel 7 mit allen Ergebnissen zugleich freigegeben. Der neue Eingriff wird normal angenommen; das Planen wird nie gesperrt (Säule 4).
- **If der Tab während eines Kontrollverlaufs geschlossen wird**: Der Verlauf startet beim nächsten Laden neu ab seinem Zwischenstand, höchstens `kontroll_versuche_max` Mal; danach „nicht ermittelt“ mit Grund „Versuche erschöpft“ (Simulationskern Edge Cases, AC-37). Der Zustand „Wird gerechnet“ übersteht das Neuladen.

**Ziel und Anzeige**

- **If die Linie einer Maßnahme im Fenster aufgelöst wird**: Der Nachweis bleibt gültig; die aufgelöste Linie behält ihre Kennung (Liniennetz und Takt, Zustand Aufgelöst). Auf der Karte gibt es keine Kerbe, weil die Bahn fehlt; die Karte in der Liste trägt den Zusatz „aufgelöst“.
- **If die Maßnahme bestätigt wurde, bevor die Prognose fertig war** (etwa aus dem Linien-Panel): Die Prognose rechnet als Abschluss bis 48 h weiter und füllt die Ablage Messpunkt für Messpunkt (Prognose Regel 12). Der Vergleich nutzt den benötigten Messpunkt wie sonst. „ohne Prognose“ (Vergleich 9) gilt nur, wenn dieser Messpunkt fehlt, etwa nach Pause, geschlossenem Tab oder Neuladen; nur dann zählt die Test-Messung den Eingriff nicht für die Trefferquote.
- **If die Schwellen der Stufen zwischen Bestätigen und Nachweis geändert werden**: Beim Fertigstellen rechnen Prognose-Stufe `sp` und Ergebnis-Stufe `se` mit denselben, aktuellen Schwellen, weil `sp` aus der Ablage der Prognose neu gerechnet wird. Danach werden `sp`, `stufe_idx`, `ergebnis` und `basis` im Eintrag festgeschrieben, damit die Anzeige stabil bleibt.
- **If ein Ergebnis genau 0 ist**: Stufe 0 „kaum Wirkung“, keine Ursache, der Satz nennt nur das Was.
- **If die KI-Reederei auf den Eingriff reagiert**: Ihre Reaktion steckt im Ergebnis, weil der Kontrollverlauf KI-Kommandos neu rechnet (Simulationskern Regel 17, AC-35). Erklärt keiner der drei Erklärwerte das Ergebnis, ist die Ursache 0 und der Satz nennt nur das Was.
- **If ein Linien- oder Kaikauf ein Eingriff ist**: Sein Preis zählt nicht zum Messwert; die Karte nennt ihn klein als „Einmalig gezahlt“ (Regel 14). Investitionen bekommen keine Prognose (Prognose, Detailed Design), der Vergleich lautet daher „ohne Prognose“, und die Test-Messung zählt sie nicht für die Trefferquote. Eine neue Linie ohne zugeteilte Schiffe zeigt meist Stufe 0; der Satz ergänzt „noch kein Schiff zugeteilt“.
- **If mehr als `nachweis_fenster_max` Fenster gehalten würden**: Das älteste Fenster entfällt ganz, mit allen Einträgen. Die Test-Messung muss ihre Werte vorher übernommen haben (Abhängigkeit, Test-Messung).
- **If die Regeldaten zwischen Zwischenstand und Rechnung geändert werden**: „nicht ermittelt“ mit Grund „Regeln geändert“ (Simulationskern Edge Cases).
- **If `gew_wz_pm` auf 0 gestellt ist**: Der Erklärwert Wartezeit entfällt, Ranking und Satz arbeiten mit zwei Werten (AC-21).
- **If ein `schiff_kaufen` (ID 0) im Kontrollverlauf an der Kasse scheitert** (Investitionen und Netzstile AC-33), weil der weggelassene Eingriff die Kasse verändert hat: Die Flotte weicht ab, und Δbetrieb ist nicht 0. Der Betrieb zählt im Ergebnis, ist aber keine Ursache. Die Probe `c_teu` = `ergebnis` gilt dann nicht; erreicht kein Erklärwert das Mindestmaß, nennt der Satz nur das Was.
- **If eine Summe in Wirtschaft gesättigt ist**: „nicht ermittelt“ mit Grund „Wert ungültig“ (`wert_gueltig`).

`systems-designer` nicht eigens konsultiert (Lean-Modus); die Fälle zu Rücknahme, kleinen Schritten, kurzen Fenstern und Stichtag stammen aus den Bewertungen von `systems-designer` und `economy-designer` zu den Formulas.

## Dependencies

**Vorgelagert: Nachweis hängt ab von**

| System | Art | Schnittstelle | Status |
| ---- | ---- | ---- | ---- |
| Simulationskern | hart | Kontrollverläufe, Zwischenstand, Fensterende, Eingriffs-IDs, Status „nicht ermittelt“, `verwaltung`, `fenster_max_s`, `eingriffe_nachweis_max`, `investitionen_nachweis_max`, `kontroll_versuche_max`, `zwischenstand_max`, Nachweis-Vorlauf mit `nachweis_vorlauf_us`, Mindestanteil `kontroll_anteil_min` (Regeln 15 bis 19, 25, 26; ADR-0001, ADR-0006) | Approved; nennt Nachweis |
| Wirtschaft und Abrechnung | hart | kumulierte Erlöse, Betriebskosten und TEU in Haupt- und Kontrollverlauf (Regeln 11 und 13), `erloes_grund` | Approved; nennt Nachweis; seine Open Question „Welcher Wert misst das Ergebnis?“ ist als beantwortet markiert (Regel 3, Nachzug eingetragen 2026-11-21) |
| Brennpunkte und Maßnahmen | hart | Kommando und ID je Maßnahme (Regel 1) | Approved; nennt Nachweis |
| Weltdaten | hart | `betriebskosten_tag` je Klasse für `basis_boden` | Approved; nennt Nachweis (Nachzug eingetragen 2026-11-21) |
| Spielstand | hart | `verwaltung` übersteht Neuladen und Import | Approved; nennt Nachweis |
| Prognose | weich; ohne sie gilt „ohne Prognose“ | Ablage je Eingriffs-ID mit Abschluss, Schwellen und Wörter der Stufen, Kartenformen (Strichelung, Strich-Punkt, Bogen) | Approved; nennt Nachweis |
| Fracht und Nachfrage | weich | wartende TEU auf den eigenen Linien | Approved; nennt Nachweis |
| Liniennetz und Takt | weich | Umlauf, Bahn, Zustand Aufgelöst | Approved; nennt Nachweis |
| Investitionen und Netzstile | weich | Investitionen mit ID, Preis | Approved; nennt Nachweis |
| Schiffe und Reisen | weich | `wartezeit_kai_s` (Regel 20, Formel `wartezeit_kai_s`) | Approved; Nachzug eingetragen 2026-11-21 |

**Nachgelagert: von Nachweis hängen ab**

| System | Art | Schnittstelle | Status |
| ---- | ---- | ---- | ---- |
| Karte und Netzdarstellung (15) | hart | Linie mit Kerbe, Strichelung bis zum Nachweis, Lesesicht | Approved |
| Zeitraffer, Rückkehr, Logbuch (16) | hart | Liste je Fenster, Zustand „Nachweis wird gerechnet“ | Approved; nennt Nachweis |
| Test-Messung (20) | hart | `sp`, `se`, `abstand`, Vergleich je Eingriff; übernimmt die Werte, bevor ein Fenster nach `nachweis_fenster_max` entfällt | Approved |
| Chronik (22, Alpha) | weich | gehaltene Nachweise | nicht entworfen |
| Einstieg (19) | weich | Zustand „Einstieg offen“ hält die Folge an; Teil 2 wartet auf Gesehen | Approved |

**Nachzüge:** Systemindex Zeile 11 in Phase 5 dieser Session. Weltdaten (Nachweis als Abhängigen) und Wirtschaft und Abrechnung (Open Question erledigt) sind am 2026-11-21 nachgezogen. Den Zähler `wartezeit_kai_s` führt seit dem Nachzug vom 2026-11-21 Schiffe und Reisen (Regel 20).

## Tuning Knobs

Alle Werte sind Klasse B im Sinn des Simulationskerns: Die Ergebnisse des Nachweises liegen in `verwaltung` außerhalb der Prüfsumme, eine Änderung verwirft daher keine Zwischenstände. Startwerte nach `systems-designer` und `economy-designer`, Entscheidungen des Nutzers vom 2026-11-14.

| Name | Start | Sichere Spanne | Zu hoch | Zu niedrig | Besitzer |
| ---- | ---- | ---- | ---- | ---- | ---- |
| `fenster_min_s` | 21 600 (6 h) | 3 600 bis 43 200 | Nachweis erst viele Besuche später; bei 4 Besuchen am Tag wird fast jedes Öffnen ein Blick | Fenster endet vor der Wirkung, viele Ergebnisse in der Totzone | Wert vom Nachweis festgelegt (Simulationskern Open Questions), Tabelle im Simulationskern |
| `nachweis_fenster_max` | 21 (etwa 7 Tage bei 3 Fenstern am Tag) | 7 bis 60 | Speicher in `verwaltung`, höchstens 1 024 Byte je Fenster mit 3 Eingriffen und Rest; mit 3 Maßnahmen, 2 Investitionen und Rest hochgerechnet höchstens 1 536 Byte (Cross-Review D5) | Logbuch zu kurz, Test-Messung verliert Werte | Nachweis |
| `stufe_klein_pm` | 20 | 10 bis 50 | Totzone zu breit | Rauschen erscheint als Wirkung | gemeinsam mit Prognose, Prognose führt |
| `stufe_mittel_pm` | 80 | 50 bis 150 | „mittel“ selten | „mittel“ inflationär | gemeinsam mit Prognose, Prognose führt |
| `stufe_gross_pm` | 200 | 120 bis 400 | „groß“ selten | „groß“ inflationär | gemeinsam mit Prognose, Prognose führt |
| `ursache_min_pm` | 200 | 100 bis 500 | Satz nennt oft keine Ursache | Satz nennt schwache Ursachen | Nachweis |
| `gew_wz_pm` | 1000 | 0 bis 2000 | Wartezeit dominiert den Satz | Wartezeit nie genannt | Nachweis |
| `gew_wt_pm` | 500 | 0 bis 2000 | Wartende Fracht dominiert den Satz | Wartende Fracht nie genannt | Nachweis |
| `schliessen_halten_ms` | 400 | 250 bis 600 | Einstieg und Halbblatt warten länger | Vorstrich wird nicht wiedererkannt | Nachweis (Cross-Review W3) |
| `schliessen_max_ms` | 1 000 für ein Fenster, 1 600 für zwei, je ab Schritt 2 | 700 bis 1 600 / 1 200 bis 2 400 | Rückkehr-Folge zu lang (Zeitraffer AC-17) | Versatz schrumpft unter die Lesbarkeit | Nachweis (Cross-Review W3) |

**Zusammenhänge**

- Die drei Stufen-Schwellen müssen streng aufsteigen. Eine Änderung gilt für Prognose und Nachweis zugleich, sonst stimmt der Vergleich nicht.
- `nachweis_fenster_max` muss so groß sein, dass die Test-Messung jedes Fenster übernommen hat, bevor es entfällt.
- `fenster_min_s` muss unter `fenster_max_s` (172 800) liegen.

**Nur gelesen, Wert gehört anderen GDDs:** `fenster_max_s`, `eingriffe_nachweis_max`, `investitionen_nachweis_max`, `kontroll_versuche_max`, `zwischenstand_max` sowie die Klasse-B-Werte `nachweis_vorlauf_us`, `vorlauf_anteil` und `kontroll_anteil_min` (Simulationskern; ADR-0001); `perioden_max`, `erloes_grund`, `skala_geld` (Wirtschaft und Abrechnung); `betriebskosten_tag` (Weltdaten, Zahlen aus Wirtschaft und Abrechnung).

## Visual/Audio Requirements

`art-director` konsultiert (Entwurf, vor der Freigabe mit Mockup zu prüfen). Alle dp- und ms-Werte sind Startwerte. Die dp-Werte der Art Bible gelten für 360 dp Breite; das Zielformat ist 390 × 844, die Werte werden nicht hochskaliert, sondern am Gerät geprüft. Gezeichnet wird von Karte und Netzdarstellung (15) und von Zeitraffer, Rückkehr, Logbuch (16); dieses GDD legt nur Bedeutung, Form und Reihenfolge fest. Die Prognose-Strichelung regeln Prognose und Brennpunkte und Maßnahmen, die Engpass-Marke regelt Engpass und Grundsätze.

**Grundsatz** (Art Bible Abschnitte 1 bis 3): Der Nachweis bringt genau ein Kartenzeichen mit, die knochenweiße Linie mit V-Kerbe. Sie sagt nur „belegt“ und nie, wie das Ergebnis ausfiel. Richtung, Stufe und Betrag stehen ausschließlich auf der Ergebniskarte in der Liste. Es gibt kein Grün und kein Rot, kein Zinnober, kein Messing auf der Ergebniskarte, kein Pulsieren, kein Glühen, kein Häkchen, kein Hochzählen und keine Jubelform. Ein negatives Ergebnis sieht formal genauso aus wie ein positives.

**Die Nachweislinie auf der Karte**

| Element | Form | Maß | Lage | Bedingung |
| ---- | ---- | ---- | ---- | ---- |
| Nachweislinie | durchgezogen, Knochenweiß `#ECE4D4` (10,51:1 auf Petrol-Grund) | 3 dp, unabhängig von der Stufe | auf der Prognose-Bahn, 4 dp neben der eigenen Route, gleiche Länge wie die Strichelung, mindestens 2 × längster Rumpf | Eingriff mit Bahn (Takt, Schiffszahl, neue Linie; Grundsatz als Bogen um den Hafen) und Ergebnis mit Stufe, auch Stufe 0 |
| V-Kerbe | offener V-Knick im Strich, kein Rand, keine Fläche | etwa 10 × 6 dp | in der Mitte der Bahn; der Knick zeigt immer von der Route weg, damit er sie nicht berührt. Die Knickrichtung trägt keine Bedeutung | wie Nachweislinie |
| Mehrere Nachweise auf derselben Linie | eine Linie, je Nachweis eine Kerbe; Abstand zwischen zwei Kerben mindestens 16 dp, gemeinsam um die Bahnmitte zentriert | wie oben | eine Bahn je Route | zwei oder mehr ermittelte Eingriffe mit Bahn auf derselben Linie im selben Fenster (etwa Rücknahme, Edge Cases) |
| „Nicht ermittelt“ | keine Linie, keine Kerbe; die Strichelung verschwindet | | | Regel 12 |
| Ohne Vorstrich | Nachweislinie erscheint für sich: Einblenden über die Deckkraft, dann Kerbe | 280 ms, dann 120 ms | wie Nachweislinie | Stufe an `strich_m` „kaum Wirkung“, kein Messpunkt erreicht, Abschluss unvollständig (Prognose Regel 14) oder Eingriff ohne Prognose (`linie_kaufen`) |
| Positiv, negativ, Stufe 0 | auf der Karte identisch | | | Die Karte zeigt „belegt“, die Liste zeigt „wie“ |

- **Dicke und Farbe beim Schließen:** Die Prognose steht je Stufe in 1,5, 2 oder 3 dp (Entscheidung des Nutzers 2026-12-22: Bahnen 4 dp auseinander, Stärken 1,5 / 2 / 3 dp, damit gestapelte Bahnen nicht verschmelzen). Beim Schließen geht die Stärke linear auf 3 dp und die Farbe linear von Messing `#D4A848` auf Knochenweiß `#ECE4D4`. Beide Töne sind hell (6,01:1 und 10,51:1 auf Petrol-Grund); die Mischung fällt nie unter 6:1 und erzeugt keinen dunklen Zwischenton.
- **Aufgelöste Linie:** keine Bahn, also keine Linie und keine Kerbe; die Karte in der Liste trägt den Zusatz „aufgelöst“ (Edge Cases).
- **Kerbe gegen Rumpf:** Gleicher Ton, Trennung nur über Form (Art Bible, Knochenweiß-Familie). Die Mindestlänge 2 × längster Rumpf ist verbindlich. Eine Bahn, die kürzer würde, verlängert sich entlang der Route bis zu diesem Maß.
- **Grundsatz-Wechsel:** Die Prognose zeichnet einen offenen Messing-Bogen um den Hafen, aus dem Grundsätze-Blatt um den Heimathafen (Prognose, Visual/Audio). Er gilt als Bahn: Der Nachweis schließt ihn zum knochenweißen Bogen mit einer Kerbe in der Bogenmitte, nach denselben Schritten wie eine Linie.
- **Kaikauf:** keine Strichelung, keine Linie; nur die Karte in der Liste (Regel 14).

**Konflikt: neue Maßnahme auf einer Linie mit stehender Kerbe**

Die Kerbe bleibt bis zum Ende des Besuchs, in dem der Nachweis zuerst erschien. Setzt die spielende Person im selben Besuch eine neue Maßnahme mit Bahn auf dieselbe Linie, beanspruchen Nachweislinie und neue Messing-Strichelung dieselbe Bahn.

| Moment | Karte | Liste |
| ---- | ---- | ---- |
| Maßnahme gewählt (Sheet offen) | Die Nachweislinie bleibt stehen; die Abdeckung des Fokus liegt über ihr wie über allen Netz-Ebenen außer der gewählten Route. Die Messing-Vorschau ersetzt sie für die Dauer der Wahl auf der Bahn | unverändert |
| Maßnahme angenommen | Die Messing-Strichelung ersetzt die Nachweislinie ohne Übergang (Schnitt). Prognose geht vor, weil sie die offene Entscheidung trägt (Art Bible, Hero-Rang 1: Entscheidung geht vor) | Der Nachweis bleibt als Karte in der Liste |
| Sheet ohne Wirkung geschlossen | Die Nachweislinie steht wieder | unverändert |

Vorschlag, als Open Question markiert.

**Schließen der Striche (der einmalige Akzent)**

Das Schließen ist ein Akzent je Fenster, kein Akzent je Eingriff, weil die Ergebnisse eines Fensters gemeinsam erscheinen (Regel 7).

| Schritt | Form | Dauer | Bedingung |
| ---- | ---- | ---- | ---- |
| 0. Auslöser | Übergang Bereit → Gesehen | | erstes Öffnen nach Bereit, nachdem der Logstreifen hinausgefahren ist (150 ms, Art Bible Zeitraffer), nach einem Lauf die Marken eingesetzt haben (200 ms; Karte, Rückkehr-Einsetzen) und die Karte frei ist (kein Sheet, kein Fokus, kein Einstieg) |
| 1. Halten | Die Prognose (Strichelung 6/4 bei Plus, Strich-Punkt 6/2/2/2 bei Minus, Bogen beim Grundsatz) steht in der Stufe `sp` (Prognose Regel 14, `strich_m`), also in der Stufe, mit der der Nachweis vergleicht; so wird die Erwartung vom Abend wiedererkannt. Während des Zeitraffers ist sie aus (Art Bible: keine Prognose im Lauf) und erscheint mit dem Schlussbild | 400 ms | alle Bahnen des Fensters gleichzeitig; ohne Vorstrich entfallen Schritte 1 und 2, die Linie blendet ein (Formtabelle) |
| 2. Schließen | Die Lücken (4 dp) schließen sich von der Bahnmitte nach außen; zugleich Stärke auf 3 dp und Farbe auf Knochenweiß. Ease-out | 280 ms je Bahn | je ermittelter Bahn |
| 3. Kerbe | Der V-Knick knickt aus der geraden Linie auf seine volle Tiefe von 6 dp. Ease-out | 120 ms, direkt nach Schritt 2 | wie Schritt 2 |
| 2a. „Nicht ermittelt“ | Die Strichelung blendet über die Deckkraft aus, ohne sich zu schließen | 200 ms | Regel 12 |
| Reihenfolge | Bahnen nacheinander in Log-Reihenfolge der Eingriffe, versetzt um 150 ms | Gesamtdauer ab Schritt 2 bei 3 Bahnen: 2 × 150 + 400 = 700 ms; bei 5 Bahnen 1 000 ms | Obergrenze `schliessen_max_ms` (1 000 ms) ab Schritt 2; reicht sie nicht, schrumpft der Versatz |
| Zwei bereite Fenster | Das ältere Fenster schließt zuerst, das jüngere schließt direkt danach mit derselben Folge; Halten nur einmal | wie oben, Obergrenze 1 600 ms ab Schritt 2 für beide Fenster zusammen | Rückkehr nach langer Abwesenheit |
| Drei und mehr bereite Fenster | Die beiden ältesten schließen mit der Folge wie oben; jedes weitere zeigt sofort sein Schlussbild ohne Halten und Schließen (Entscheidung des Nutzers, 2026-11-22, Cross-Review I11) | 0 ms ab dem dritten Fenster | Die Obergrenze von zwei Fenstern bleibt, auf die Einstieg (`einstieg_nachweis_warten_ms`) und Zeitraffer warten |
| Engpass-Marken | Die Marken setzen nach ihrem eigenen GDD ein und warten nicht auf den Nachweis; beide liegen räumlich getrennt | | Der Nachweis verzögert keine Warnung (Art Bible Prinzip 3) |
| Antippen während des Schließens | sofort Schlussbild aller Bahnen | höchstens ein Bild | jeder Tipp auf die Karte |
| Reduzierte Bewegung | nur das Schlussbild, wie bei Zeitraffer und Brennpunkte | 0 ms | Systemeinstellung oder Spiel-Option |
| Bahn außerhalb des sichtbaren Ausschnitts | Schlussbild ohne Animation; der Akzent wird nicht nachgeholt | | Karte verschoben oder gezoomt |

**Ergebnis wird während eines Besuchs fertig**

Die Zustandstabelle (Zeile Bereit) nennt beide Fälle; im Einzelnen gilt, wenn ein Fenster während eines laufenden Besuchs Bereit wird:

| Lage | Karte | Liste |
| ---- | ---- | ---- |
| Karte frei | Schritte 1 bis 3 laufen sofort; der Nachweis ist ab dann Gesehen | Zeile „Nachweis wird gerechnet“ wird in 150 ms durch die Ergebniskarten ersetzt (Überblendung, keine Höhenanimation der übrigen Einträge) |
| Sheet, Fokus oder Einstieg offen | Strichelung bleibt; Schritte 1 bis 3 laufen, sobald die Karte wieder frei ist | Ergebniskarten stehen sofort; der Zustand bleibt Bereit, bis die Folge beginnt (Schritt 0) |
| Besuch endet vor dem Schließen | Schließen beim nächsten Öffnen nach der Tabelle oben | Liste unverändert |

Die Kerbe hält in jedem Fall bis zum Ende des Besuchs, in dem sie zuerst sichtbar war. Beim nächsten Öffnen ist sie ohne Übergang weg (Prinzip 3: Ruhe ist der Normalzustand).

**Die Ergebniskarte (Liste in Rückkehr-Ansicht und Logbuch)**

Die Karte steht auf einem Panel in Petrol-Hoch `#184C58` (UI-Palette) mit Radius 12 dp. Messing kommt hier nicht vor, auch nicht als Strichmuster: Die Prognose ist eingelöst, und ihr Vergleich steht als Wort.

| Zeile | Inhalt | Form | Ton |
| ---- | ---- | ---- | ---- |
| Kopf | zitierte Kerbe und Ziel (Linie, Grundsatz oder Kai) | zitierte V-Kerbe 16 × 8 dp, Strich 2 dp, nur wenn auf der Karte eine Kerbe steht; einziger Winkel unter 90 Grad im UI (Art Bible, UI-Formgrammatik) | Knochenweiß |
| Stufe | Pille mit „Richtung · Stufe“ wie in der Prognose, etwa „Plus · mittel“, „Minus · mittel“, „kaum Wirkung“ | positiv: gefüllt in Knochenweiß, Schrift Petrol-Grund (10,51:1); negativ: Umriss 1,5 dp in Knochenweiß, Schrift Knochenweiß (7,51:1 auf Petrol-Hoch); Stufe 0: Umriss 1,5 dp in Knochen-Zwei; Höhe 24 dp, gleiche Breite und Schrift (Entscheidung des Nutzers, 2026-11-14) | wie links |
| Vergleich | „wie prognostiziert“, „stärker …“, „schwächer …“, „anders …“, „ohne Prognose“ | Text hinter der Pille | Knochen-Zwei `#C8C0B0` (5,25:1) |
| Satz | Was und Warum (Regel 9), Texte in den UI Requirements | Fließtext, Grundgröße | Knochenweiß |
| Betrag | Betriebsergebnis-Differenz mit Vorzeichen: „+6 300,00 Geld“ oder „−1 200,00 Geld“ (Format in den UI Requirements); darunter bei Kauf „Einmalig gezahlt: 20 000,00 Geld“ (Linienkauf) | kleiner als der Satz, gleich breite Ziffern, echtes Minuszeichen U+2212, Pluszeichen auch bei positiv | Knochen-Zwei |
| Zusatz | „aufgelöst“, „Fenster 48 h“, „Fenster kürzer als ein Umlauf …“ | eigene Zeile | Knochen-Zwei |

| Kartenart | Unterschied zur Ergebniskarte |
| ---- | ---- |
| Rest „Zusammenspiel/Markt“ | eigene Karte unter den Eingriffen; Rand gestrichelt in Knochen-Zwei, 1,5 dp, Muster 3 dp an, 3 dp aus, damit er nicht wie die Prognose (6 an, 4 aus, Messing) aussieht; keine zitierte Kerbe; Pille und Betrag zeigen den Rest; darunter immer eine Zeile „zusammen:“ mit kleiner Pille (Höhe 20 dp, gleiche Formregeln) und Betrag der Gesamtwirkung (Regel 11) |
| „Nicht ermittelt“ | keine Pille, kein Betrag, keine zitierte Kerbe; Wort „nicht ermittelt“ in Knochen-Zwei an der Stelle der Pille, darunter der Grund als Satz |
| Ohne Bahn (Kaikauf) | wie Ergebniskarte, ohne zitierte Kerbe |
| „Nachweis wird gerechnet“ | eine Zeile je Fenster in Knochen-Zwei, ohne Spinner, ohne Fortschrittsbalken, ohne Strichmuster; über dem neueren Fenster (Edge Cases) |

**Richtung ohne Farbe**

- Die Richtung steht vierfach ohne Farbe: als Füllung der Pille (gefüllt positiv, Umriss negativ), als Wort in der Pille („Plus“, „Minus“), als Vorzeichen im Betrag und im Satz („120 TEU mehr abgeliefert“, „warteten … kürzer“).
- Stufe 0 und „nicht ermittelt“ sind formal getrennt: Stufe 0 hat Pille, Betrag und auf der Karte Linie mit Kerbe; „nicht ermittelt“ hat nichts davon.
- Graustufen-Test (Abnahme): In einem Graustufen-Screenshot der Liste müssen positiv, negativ, Stufe 0, Rest und „nicht ermittelt“ unterscheidbar sein, und zwar nur über Text und Form. Auf der Karte müssen Strichelung und Nachweislinie in Graustufen unterscheidbar sein (gestrichelt gegen durchgezogen, V-Kerbe).
- Keine Farbe ist an Richtung gebunden. Die Hausfarbe kommt auf der Karte nicht vor.

**Audio:** Keine Töne. Der Nachweis ist kein Spielerbefehl, darum spielt auch der systemweite neutrale Bedienton (Hinweis aus Brennpunkte und Maßnahmen an `audio-director`) beim Erscheinen nicht. Das Antippen einer Kerbe oder Karte ist kein Befehl und bleibt ebenfalls stumm. Die visuelle Stimmung, zu der späteres Audio passen müsste: festgehalten, klar, endgültig, ohne Wertung.

**Zugänglichkeit**

- Jeder Zustand steht als Wort: Stufe, Richtung, Vergleich, „zusammen“, „nicht ermittelt“ mit Grund, „Nachweis wird gerechnet“, „aufgelöst“.
- Für Screenreader (AccessKit, Godot 4.5 und neuer) liest die Karte Kopf, Pille, Vergleich, Satz und Betrag in dieser Reihenfolge; das Minuszeichen wird als „minus“ gelesen.
- Die Schriftgröße schrumpft auf der Karte nicht.
- Tritanopie, Messing gegen Knochenweiß: beide bleiben hell; abgesichert über gestrichelt gegen durchgezogen plus Kerbe (Art Bible, Farbfehlsicht).

**Geltende Grundsätze:** Art Bible Abschnitt 1 (Visuelle Regel, Festlegung Nachweis, Prinzipien 2 und 3), Abschnitt 2 (Nachweis; Zeitraffer und Rückkehr: keine Prognose im Lauf, Tippen beendet, reduzierte Bewegung; Unterscheidung auf einen Blick), Abschnitt 3 (Ecke heißt Aussage; Formtabelle der Netzzeichen; Kerbe gegen Engpass-Marke; Knochenweiß-Familie mit Mindestlänge 2 × längster Rumpf; UI-Formgrammatik mit dem V-Zitat als einzigem Winkel unter 90 Grad), Abschnitt 4 (Reservierung von vollem Knochenweiß; Messing nur gestrichelt und nie auf dem Knochenweiß-Bogen, 1,75:1; UI-Palette; Farbfehlsicht). Keine Ausnahme zur Art Bible; nötige Ergänzungen stehen unter Open Questions.

## Game Feel

**Gefühlsziel:** „Schwarz auf weiß“ (Art Bible, Nachweis). Ein kurzer, einmaliger Akzent, dann Ruhe. Das Ergebnis steht fertig da und wird nicht vorgeführt; wer die App öffnet, liest ab wie in einem Logbuch.

| Moment | Ziel | Startwert |
| ---- | ---- | ---- |
| Logstreifen draußen bis Ende des Schließens | einmal, kurz, ablesbar | Halten 400 ms, je Bahn 280 + 120 ms, Versatz 150 ms; bei 3 Bahnen 1 100 ms ab Schritt 1 (nach einem Lauf: nach Streifen 150 ms und Marken 200 ms); Obergrenze 1 400 ms für ein Fenster, 2 000 ms für zwei und mehr (Entscheidung des Nutzers, 2026-11-22, Cross-Review W2) |
| Drei-Sekunden-Blick (Prinzip 3) | Nach höchstens 3 s ab Öffnen ist klar, ob ein Nachweis vorliegt und ob etwas zu tun ist | Zeitraffer höchstens 5 s ist ausgenommen; gemessen ab Ende des Zeitraffers |
| Tipp während des Schließens | Abbruch ohne Verlust | Schlussbild im nächsten Bild (höchstens 16 ms bei 60 fps); kein zweiter Tipp nötig |
| Tipp auf die Kerbe | die Karte antwortet am selben Ort | Trefferfläche mindestens 44 × 44 dp um die Kerbe; erstes Bild des Sheets in höchstens 100 ms; Sheet steht nach 200 ms und zeigt die Ergebniskarte(n) dieser Linie |
| Vorrang der Trefferflächen | die Kerbe gewinnt | Überlappt die Trefferfläche der Kerbe die eines Rumpfs oder der Route, gewinnt die Kerbe. Liegen zwei Kerben in einer Trefferfläche, zeigt das Sheet beide Karten |
| Karte → Liste | Wechsel ohne Umgewöhnung | Sheet von unten, 200 ms, ohne Abdeckung der Karte (der Nachweis ist keine Entscheidung); Wischen nach unten schließt |
| Liste → Karte | Beleg am Ort zeigen | Tipp auf eine Ergebniskarte mit Kerbe: Sheet auf halbe Höhe, Karte verschiebt sich in 250 ms so, dass die Bahn im freien Teil liegt; keine zusätzliche Hervorhebung, die Linie ist schon das Hellste |
| Ergebniskarten erscheinen | fertig, nicht vorgeführt | alle Karten eines Fensters zugleich mit Endwerten, Überblendung 150 ms; kein Hochzählen, kein Einfliegen, keine Staffelung in der Liste |
| „Nachweis wird gerechnet“ | ehrlich, nicht drängend | Zeile erscheint erst, wenn der Zustand beim Öffnen länger als 150 ms besteht (kein Flackern); ohne Spinner |
| Kerbe am Ende des Besuchs | still weg | beim nächsten Öffnen ohne Übergang entfernt |

- Einhändig: Sheet und Liste liegen im unteren Daumenbereich; jedes Ziel misst mindestens 44 dp (Säule 2). Die Kerbe kann im oberen Kartenteil liegen; derselbe Nachweis ist darum immer auch über die Liste im Daumenbereich erreichbar.
- Der Nachweis verlangt keinen Tipp. Wer nichts antippt, hat nach dem Schließen alles gesehen, was die Karte zu sagen hat (Säule 4).
- Positiv und negativ laufen mit denselben Dauern, Kurven und Formen. Es gibt keinen Unterschied in Tempo, Größe oder Reihenfolge nach Ergebnis.

## UI Requirements

Der Nachweis hat keinen eigenen Bildschirm. Er erscheint an drei Orten, die anderen Systemen gehören. Form, Farben und Bewegung stehen in Visual/Audio Requirements; hier stehen Orte, Reihenfolge, Texte, Zahlenformat und Zugänglichkeit. Alle Texte sind Startwerte für die Lokalisierung und stehen in der String-Tabelle unter `nachweis.*`, nicht im Code.

**Orte**

| Ort | Was der Nachweis zeigt | Besitzer des Bildschirms |
| ---- | ---- | ---- |
| Karte | Nachweislinie mit V-Kerbe auf Bahnen mit Nachweis (Regel 13) | Karte und Netzdarstellung (15) |
| Rückkehr-Ansicht | Liste der Fenster, die seit dem letzten Besuch fertig wurden oder noch rechnen | Zeitraffer, Rückkehr, Logbuch (16) |
| Logbuch | Liste der letzten `nachweis_fenster_max` Fenster | Zeitraffer, Rückkehr, Logbuch (16) |

**Reihenfolge in der Liste**

1. Fenster stehen nach ihrem Beginn, das ältere oben. Ein Fenster, das noch rechnet, steht an seinem Platz als eine Zeile „Nachweis wird gerechnet“ (Regel 7).
2. Kopf eines Fensters: „Fenster ab {Wochentag} {Uhrzeit} · {Dauer}“, etwa „Fenster ab Mo 18:40 · 8 h“. Rechnet das Fenster noch, entfällt die Dauer.
3. Im Fenster stehen die Eingriffe in Log-Reihenfolge, „nicht ermittelt“ an ihrem Platz. Die Karte „Zusammenspiel/Markt“ steht immer zuletzt (Regel 11).
4. Karten mit Kerbe sind antippbar: Ein Tipp zeigt die Bahn auf der Karte (Game Feel, „Liste → Karte“). Ein Tipp auf die Kerbe öffnet die Karten dieser Linie im Sheet (Game Feel, „Tipp auf die Kerbe“). Karten ohne Kerbe (Kaikauf, Rest, „nicht ermittelt“) reagieren nicht. Kein Tipp ist ein Befehl, keiner hat einen Ton (Visual/Audio).
5. Im Sheet der Kerbe steht unter der Karte der Knopf „Zur Linie“ (Entscheidung des Nutzers 2026-12-22: Die Kerbe kann eine kurze Linie ganz verdecken und gewinnt den Tipp). Er öffnet das Linien-Panel (Entscheidungs-Oberfläche Regel 17). Er steht nur, wenn der Eingriff genau eine Linie zum Ziel hat (Takt, Schiffszahl, neue Linie) und diese Linie noch besteht. Zeigt das Sheet mehrere Karten derselben Linie, steht er einmal, unter der letzten. Rückkehr-Ansicht und Logbuch haben den Knopf nicht.

**Stufen- und Vergleichswörter**

| Wert | Text |
| ---- | ---- |
| `stufe_idx` ±1, ±2, ±3 | „Plus“ oder „Minus“, dann „klein“, „mittel“ oder „groß“, etwa „Plus · mittel“; dieselben Wörter wie die Prognose |
| `stufe_idx` 0 | „kaum Wirkung“ |
| `vergleich` 0, +1, −1, 2, 9 | „wie prognostiziert“, „stärker als prognostiziert“, „schwächer als prognostiziert“, „anders als prognostiziert“, „ohne Prognose“ |
| „nicht ermittelt“ | „nicht ermittelt“ an der Stelle der Pille, kein Vergleich |

**Satz (Regel 9).** Er lautet „{Was}: {Warum}.“ Ist `ursache` = 0, lautet er nur „{Was}.“

| Baustein | Text |
| ---- | ---- |
| Was, `takt_setzen` | „Takt {Linie} von {alt} auf {neu}“ |
| Was, `schiffszahl_setzen` | „Schiffe auf {Linie} von {alt} auf {neu}“ |
| Was, `grundsatz_setzen` | „Grundsatz {Name} von {alt} auf {neu}“ |
| Was, `linie_kaufen` | „Neue Linie {Linie}“ |
| Was, `kai_kaufen` | „Neuer Kai in {Hafen}“ |
| Was, `linie_aufloesen` | „Linie {Linie} aufgelöst“ |
| Warum, `ursache` 1 | „{n} TEU mehr abgeliefert“ oder „{n} TEU weniger abgeliefert“ |
| Warum, `ursache` 2 | „Schiffe warteten {Dauer} kürzer am Kai“ oder „… länger …“ |
| Warum, `ursache` 3 | „Am Ende warteten {n} TEU weniger auf Abholung“ oder „… mehr …“ |

Die Richtung im Warum folgt dem Vorzeichen des Erklärwerts, nicht dem des Ergebnisses; beide stimmen nach `erklaerwert_rang` überein.

**Sonderbausteine**

| Fall | Text |
| ---- | ---- |
| Rücknahme, erster Eingriff | „{Was}: galt nur {Dauer}, dann zurückgenommen.“ ({Dauer} im Dauerformat unten) |
| Rücknahme, zweiter Eingriff | „{Was}, Rücknahme. Ohne sie {Warum im Konjunktiv}.“ Konjunktiv je Ursache: „wären {n} TEU mehr abgeliefert worden“, „hätten Schiffe {Dauer} kürzer am Kai gewartet“, „hätten am Ende {n} TEU weniger gewartet“ (Richtung jeweils umgekehrt nach Vorzeichen) |
| Rücknahme, Rest | „Die Rücknahme hob den ersten Eingriff auf.“ |
| Rest, Grundsatz | „Was nach den einzelnen Eingriffen übrig bleibt: Markt, KI-Reederei und das Zusammenwirken.“ Danach das Warum wie bei einem Eingriff, falls `ursache` ≠ 0, etwa „Dabei 30 TEU weniger abgeliefert.“ Kein Vergleich. Dazu immer die Zeile „zusammen: {Pille Richtung · Stufe} {Geld}“ (Regel 11) |
| Kurzes Fenster | „Das Fenster war kürzer als ein Umlauf ({x} von {y}); spätere Wirkung fehlt.“ Entfällt ohne Umlauf (Grundsatz, Kaikauf) |
| Fenster am Höchstwert | Zusatz „Fenster 48 h“ |
| Linie aufgelöst | Zusatz „aufgelöst“ |
| Kauf | „Einmalig gezahlt: {Geld}“ unter dem Betrag |
| Rechnet noch | „Nachweis wird gerechnet“ |
| Hinweis vor dem Bestätigen | „Damit bleibt der Nachweis ab {Wochentag} {Uhrzeit} ohne Ergebnis.“ Die Entscheidungs-Oberfläche zeigt ihn dort, wo der Eingriff bestätigt wird (Entscheidungs-Oberfläche Regel 10): im Sheet mit Primärknopf als unterste Lesezeile des Kopfs, im Bestätigungsstreifen als Zeile seines Texts. Sie zeigt ihn, wenn die Lesesicht des Kerns `verdraengt_bei_naechstem_eingriff` meldet (ADR-0001, ADR-0006). Der Hinweis sperrt nichts. |

**„Nicht ermittelt“ (Regel 12).** Der Satz lautet „{Was}: {Grund}“.

| Grund | Text |
| ---- | ---- |
| Grenze erreicht | Bei einer Maßnahme „In diesem Fenster hatten schon {eingriffe_nachweis_max} Maßnahmen einen Nachweis.“, bei einer Investition „In diesem Fenster hatten schon {investitionen_nachweis_max} Investitionen einen Nachweis.“ Bei k ≥ 2 folgt „Die Wirkung steckt in Zusammenspiel/Markt.“, bei k = 1 „Ihre Wirkung bleibt ohne Namen.“ |
| Zwischenstand fehlt | „Der Ausgangsstand für den Vergleich fehlt.“ |
| Versuche erschöpft | „Die Vergleichsrechnung brach {kontroll_versuche_max}-mal ab.“ |
| Regeln geändert | „Die Spielregeln wurden während der Rechnung geändert.“ |
| Wert ungültig | „Ein Wert lag außerhalb des Rechenbereichs.“ |

**Zahlen- und Zeitformat**

- Geld: Rohzahl geteilt durch `skala_geld` (100), immer zwei Nachkommastellen, Dezimalkomma, schmales Leerzeichen als Tausendertrenner, Vorzeichen „+“ oder echtes Minus „−“, dahinter „Geld“: „+6 300,00 Geld“. Der Betrag trägt „in {Dauer}“: „+6 300,00 Geld in 8 h“. Gerundet wird mit `rund_div` auf Cent; die Anzeige rundet nicht weiter.
- TEU: ganze Zahl ohne Vorzeichen, die Richtung steht im Wort („mehr“, „weniger“).
- Dauer: unter 1 h Minuten abgerundet („40 min“), sonst ganze Stunden gerundet („8 h“). Das gilt für Fensterlänge, Umlauf und Wartezeit.
- Die Zahlenformate folgen der Locale; die Vorgaben oben gelten für Deutsch.

**Zugänglichkeit**

- Vorleser: Eine Karte liest sich als ein Satz: „{Ziel}. {Stufe}, {Vergleich}. {Satz}. {Betrag}.“ Die zitierte Kerbe und der gestrichelte Rand sind Schmuck und werden nicht vorgelesen; die Rest-Karte liest sich als „Zusammenspiel und Markt. {Stufe}. {Satz}. {Betrag}. Zusammen: {Stufe}, {Betrag}.“
- Die Richtung steckt immer im Wort „Plus“ oder „Minus“; gefüllte und umrandete Pille sind nur eine zweite Spur (Visual/Audio, Richtung ohne Farbe).
- Bei großer Schrift wächst die Karte nach unten; Satz und Grund werden nie gekürzt oder mit „…“ abgeschnitten.
- Keine Zeitgrenze: Die Liste bleibt, bis der Spieler sie schließt.

> **📌 UX Flag — Nachweis**: Dieses System hat UI-Anforderungen. Vor dem Schreiben von Epics in der Pre-Production `/ux-design` für die Rückkehr-Ansicht und das Logbuch ausführen, damit die Stories auf eine UX-Spezifikation verweisen und nicht direkt auf das GDD.

## Cross-References

**Nachzug** heißt: Ein freigegebenes GDD muss Text ändern; das geschieht nur mit eigener Freigabe des Nutzers. Offene Nachzüge stehen unter Open Questions.

| Dieses GDD | Bezieht sich auf | Inhalt | Status |
| ---- | ---- | ---- | ---- |
| Regeln 1, 2, 5, 7, 12, Formulas, Edge Cases | `design/gdd/simulationskern.md` Regeln 15 bis 19, 26, Tuning Knobs, AC-17, AC-29, AC-35 bis AC-39, AC-63, AC-70, AC-72 | Kontrollverlauf, Zwischenstand, Fenster, Rest, „nicht ermittelt“, `verwaltung`, Grenzen | vorhanden (Approved); Nachzug ausgeführt 2026-11-14: `fenster_min_s` = 21 600 |
| Regeln 3, 4, Formulas `wert_kumuliert`, `wert_gueltig` | `design/gdd/wirtschaft-und-abrechnung.md` Regeln 11 und 13, Open Questions | kumulierte Erlöse, Betrieb, TEU, `erloes_grund`, `skala_geld`, Sättigung | vorhanden (Approved); Nachzug eingetragen 2026-11-21 (Open Question „Welcher Wert …“ als beantwortet markiert) |
| Regeln 1, 13 | `design/gdd/brennpunkte-und-massnahmen.md` Regeln 1 und 4, Edge Cases, AC-7, AC-9 | Kommando und ID je Maßnahme, Strich bleibt bis zum Nachweis, Rücknahme | vorhanden (Approved); `linie_kaufen` in AC-7 und AC-9 nachgezogen; Nachzug eingetragen 2026-11-21 (Grundsatz-Strichelung: Bogen der Prognose steht seit dem Nachzug Karte und Netzdarstellung vom 2026-11-16 in Visual/Audio) |
| Formulas `basis` | `design/gdd/weltdaten.md` | `betriebskosten_tag` je Klasse, `bk_min` | vorhanden (Approved); Nachzug eingetragen 2026-11-21 (Nachweis in Dependencies) |
| Regel 6, Edge Cases | `design/gdd/spielstand.md` | `verwaltung` übersteht Neuladen und Import | vorhanden (Approved); nennt Nachweis |
| Formulas `erklaerwert_rang` | `design/gdd/fracht-und-nachfrage.md` | wartende TEU auf eigenen Linien | vorhanden (Approved); nennt Nachweis |
| Regel 13, Edge Cases | `design/gdd/liniennetz-und-takt.md` | Umlauf, Bahn, Zustand Aufgelöst, Erschließung | vorhanden (Approved); Nachzug eingetragen 2026-11-21 (Edge Case Erschließung: tritt nicht ein) |
| Formulas `erklaerwert_rang` | `design/gdd/schiffe-und-reisen.md` Regel 20, Formel `wartezeit_kai_s` | `wartezeit_kai_s` | vorhanden (Approved); Nachzug eingetragen 2026-11-21 |
| Regeln 6, 8, 10, 13, Formulas `stufe`, `vergleich`, Visual/Audio, UI | `design/gdd/prognose.md` Regeln 7, 12, Formulas, Tuning Knobs, Visual/Audio | Ablage je Eingriffs-ID mit Abschluss, Schwellen, Stufenwörter, Strichelung, Strich-Punkt, Bogen | In Review; abgestimmt über Notizen vom 2026-11-14 |
| Regeln 1, 6, 14, Edge Cases | `design/gdd/investitionen-und-netzstile.md` Regeln 7 bis 9 | IDs für `linie_kaufen`, `kai_kaufen`, `linie_aufloesen`; ID 0 für `schiff_kaufen`, `region_erschliessen`; Preis | Approved; abgestimmt über Notizen vom 2026-11-14 |
| Overview, Player Fantasy | `design/gdd/game-concept.md` Säulen 3 und 4 | Jeder Eingriff zeigt sich, kurzer Besuch | vorhanden |
| Visual/Audio, Game Feel, UI | `design/art/art-bible.md` Abschnitte 1 bis 4 | Nachweis „schwarz auf weiß“, V-Kerbe, Messing nur gestrichelt, Farbfehlsicht | vorhanden; Ergänzungen unter Open Questions |
| Dependencies | `design/gdd/systems-index.md` Zeile 11 | Abhängigkeiten und Status dieses Systems | Phase 5 dieser Session |
| Dependencies, Visual/Audio | Karte und Netzdarstellung (15) | Nachweislinie, Kerbe, Lesesicht | Approved |
| UI Requirements | Zeitraffer, Rückkehr, Logbuch (16) | Liste je Fenster, „Nachweis wird gerechnet“ | vorhanden (`design/gdd/zeitraffer-rueckkehr-logbuch.md`, Approved) |
| Dependencies, Edge Cases | Test-Messung (20) | `sp`, `se`, `abstand`, Trefferquote | Approved |
| Dependencies | Chronik (22) | gehaltene Nachweise | offen (Alpha) |

## Acceptance Criteria

`qa-lead` hat die Kriterien entworfen. Die Zahlen sind aus den Formulas-Beispielen nachgerechnet. Ausgeführt ist noch keines, weil es noch keinen Code gibt. Was der Simulationskern schon prüft, wird hier nur genannt und nicht wiederholt: Ergebnis und Rest (Kern AC-29), Reaktion der KI im Kontrollverlauf (Kern AC-35, Kern AC-36), „nicht ermittelt“ bei fehlendem Zwischenstand und erschöpften Versuchen (Kern AC-37), Zwischenstände und Aufträge (Kern AC-38), Grenze `eingriffe_nachweis_max` im Kern (Kern AC-39), Fensterende nach `fenster_min_s` (Kern AC-63), Sicherung an der 48-h-Grenze (Kern AC-70), Neuanlage des Zwischenstands beim Neuladen (Kern AC-72) und Prüfsumme ohne `verwaltung` (Kern AC-17). Jeder Bezug auf ein Kriterium des Kerns trägt in diesem Abschnitt das Wort „Kern“. Die Nachweis-ACs prüfen, was der Nachweis aus diesen Kern-Ergebnissen macht.

**Testvoraussetzungen**

- **Netz NW-1** in `tests/fixtures/nachweis/`: Besitzer 1 ist der Spieler, Besitzer 2 die KI-Reederei. Der Spieler hat die Linie A = [1, 2] mit Umlauf 43 200 s (12 h) und die Linie B = [2, 3]. Schiffsklasse K (Küstenfrachter) hat `betriebskosten_tag` 800 000, Klasse H einen höheren Wert; damit ist `bk_min` = 800 000. Eine Region R ist für Besitzer 1 noch nicht erschlossen.
- **Regeldaten:** `skala_geld` 100, `stufe_klein_pm` 20, `stufe_mittel_pm` 80, `stufe_gross_pm` 200, `fenster_min_s` 21 600, `fenster_max_s` 172 800, `nachweis_fenster_max` 21, `ursache_min_pm` 200, `gew_wz_pm` 1000, `gew_wt_pm` 500, `eingriffe_nachweis_max` 3, `investitionen_nachweis_max` 2, `kontroll_versuche_max` 3, `perioden_max` 14, `erloes_grund` 2 000, `deckel` 9 · 10^15. Benannte Werte liest jeder Test aus der Datendatei und nicht aus einem Literal. Ausnahme sind die Grenzwerttests, bei denen die genaue Zahl der Prüfpunkt ist.
- **Prognose-Messpunkte:** 3 600, 14 400, 43 200, 86 400 und 172 800 s (Prognose Regel 6).
- **Doubles für Logic-ACs:**
  - `Kern-Double`: liefert je Fenster `t_z`, `t_ende`, die Verläufe Haupt, Kontrolle_i und OhneAlle, je Verlauf entweder fertig oder „nicht ermittelt“ mit Grund, das Eingriffs-Log mit IDs und Besitzer sowie die Ereignisse Fensterende, Öffnen und Besuchsende.
  - `WA-Double`: liefert je Verlauf und Spielsekunde `S_v`, die gehaltenen Zeilen `Z_v,p` und `L_v(t)` für erloes, teu und betrieb. Jeder Summand ist einzeln auf 2^63−1 stellbar.
  - `FN-Double`: liefert `bestand_wartend` je Verlauf am Fensterende.
  - `SR-Double`: liefert `n_c` je Klasse im Hauptverlauf am Fensterende und den Zähler `wartezeit_kai_s` (Schiffe und Reisen Regel 20).
  - `LT-Double`: liefert Umlauf, Bahn und den Zustand Aufgelöst je Linie.
  - `PG-Double` (Prognose-Ablage): liefert je Eingriffs-ID `delta` und `erl(Basis)` je erreichtem Messpunkt. Ein Eintrag lässt sich entfernen.
- **Bezeichner:** BE ist `betriebsergebnis`. Ein Eingriff wird als E1, E2 … in Log-Reihenfolge geschrieben. „Lesesicht“ ist die Schnittstelle des Nachweises an Karte, Logbuch und Test-Messung.
- **Vorläufig:** ACs mit dem Zusatz **(vorläufig: UX-Spezifikation)** prüfen Texte und Anordnung. Die Texte stehen in den UI Requirements; Karte und Netzdarstellung (15) sowie Zeitraffer, Rückkehr, Logbuch (16) sind inzwischen Approved, eine UX-Spezifikation fehlt noch. Die Kriterien prüfen deshalb nur die Bausteine, die dieses GDD wörtlich nennt, und gelten vorläufig, bis die Spezifikation aus `/ux-design` vorliegt.
- **Testorte:** Logic in `tests/unit/nachweis/`, Integration in `tests/integration/nachweis/`. Es gibt keine `@playwright/test`-Suite. Web-Prüfungen laufen im Web-Build hochkant 390 × 844 über das Plugin `playwright@claude-plugins-official`, nicht über den eingebauten Browser. Screenshots liegen in `production/qa/evidence/`. Die UI-ACs brauchen vorbereitete Spielstände je Zustand, die per Import (Spielstand) geladen werden.

### Logik-Einheitstests: `tests/unit/nachweis/` (deterministisch)

**Formel `wert_kumuliert` (Regeln 3 und 4)**

- **AC-1** (Logic) **GIVEN** ein Spieler mit einem K in der ersten Periode, `S` = 0, keine gehaltenen Zeilen, laufende Erlöse 1 575 000, **WHEN** `wert_kumuliert` bei t = 28 800 s gelesen wird, **THEN** ist `betrieb` = rund_div(28 800 · 800 000, 86 400) = 266 667 und BE = 1 308 333 (13 083,33 Geld).
- **AC-2** (Logic) **GIVEN** für erloes `S` = 500 000, zwei gehaltene Zeilen 300 000 und 200 000 und laufend 1 575 000, **WHEN** `wert_kumuliert(erloes, t)` gelesen wird, **THEN** ist der Wert 2 575 000. **GIVEN** 14 gehaltene Zeilen (`perioden_max`), **THEN** gehen alle 14 ein. Eine 15. Zeile liefert das `WA-Double` nicht, und der Nachweis fordert sie nicht an.
- **AC-3** (Logic) **GIVEN** das Hauptbuch enthält zusätzlich einen Kauf über 7 200 000 (`kaufpreis` K), Kreditaufnahme, Zinsen und Tilgung, **WHEN** BE gelesen wird, **THEN** ist BE gleich dem Wert ohne diese Zeilen.
- **AC-4** (Logic) **GIVEN** Besitzer 2 hat im selben Fenster Erlöse von 900 000 und eigene Schiffe in „Wartet auf Kai“, **WHEN** die Messwerte BE, `teu_abgeliefert`, `betriebskosten` und `fracht_wartend_teu` gelesen werden, **THEN** enthalten sie nur Werte von Besitzer 1, und eine Änderung der Werte von Besitzer 2 ändert keinen von ihnen. Dasselbe gilt für `wartezeit_kai_s`: Wartende Schiffe von Besitzer 2 zählen nicht.
- **AC-5** (Logic) **GIVEN** dieselbe Sekunde t, **WHEN** `wert_kumuliert` zweimal hintereinander gelesen wird, **THEN** sind beide Werte gleich. Auch mitten in einer Periode liegt der Wert ohne Rundungsrest vor.

**Formel `fenster_delta` und Ergebnis je Messwert (Regel 5)**

- **AC-6** (Logic) **GIVEN** Fenster 28 800 s, Eingriff E1 `takt_setzen(A, 24 h → 12 h)` in NW-1, drei K in beiden Verläufen, im Fenster Haupt: Erlöse 2 205 000, TEU 420, Betrieb 800 000, wartend am Ende 10; Kontrolle: Erlöse 1 575 000, TEU 300, Betrieb 800 000, wartend 6, **WHEN** die Ergebnisse rechnen, **THEN** ist `ergebnis_BE` = 1 405 000 − 775 000 = 630 000 (6 300,00 Geld), Δteu = +120, Δbetrieb = 0 und Δw = +4.
- **AC-7** (Logic) **GIVEN** AC-6 mit Wartezeit Haupt 14 400 s und Kontrolle 7 200 s, **WHEN** gerechnet wird, **THEN** ist Δws = +7 200.
- **AC-8** (Logic) **GIVEN** `fracht_wartend_teu` am Zwischenstand 50 und am Fensterende 10 (Haupt) beziehungsweise 6 (Kontrolle), **WHEN** `fenster_delta` rechnet, **THEN** ist es 10 beziehungsweise 6 und Δw = +4; der Wert am Zwischenstand geht nicht ein.
- **AC-9** (Logic) **GIVEN** für TEU Haupt 420, Kontrolle_1 300, Kontrolle_2 400 und OhneAlle 290 im Fenster, **WHEN** Ergebnisse und Rest je Messwert rechnen, **THEN** sind sie +120, +20 und `rest_teu` = (420 − 290) − 140 = −10. Ergebnis und Rest werden auch für BE, `betriebskosten` und `fracht_wartend_teu` gerechnet, nicht nur für TEU. Dasselbe gilt für `wartezeit_kai_s`.
- **AC-10** (Logic) **GIVEN** in allen Verläufen eines Fensters ist der Wert am Zwischenstand gleich, einmal 0 und einmal 7 000 000, **WHEN** gerechnet wird, **THEN** ist `ergebnis_v` in beiden Fällen gleich.

**Formel `basis`**

- **AC-11** (Logic) **GIVEN** die Tabelle, **WHEN** `basis` rechnet, **THEN** gilt die Ergebnisspalte.

| Fensterlänge s | `erloese_fenster_x` | `basis_boden` | `basis` | Prüfpunkt |
| ---- | ---- | ---- | ---- | ---- |
| 28 800 | 1 575 000 | 266 667 | 1 575 000 | Beispiel |
| 172 800 | 0 | 1 600 000 | 1 600 000 | 48 h ohne Erlös |
| 28 800 | 100 000 | 266 667 | 266 667 | Boden greift |
| 28 800 | 2^62 | 266 667 | 9 · 10^15 | `deckel` |
| 1 | 0 | 9 | 9 | kürzestes Fenster, kein Nenner 0 |
| 28 800, `bk_min` = 1 | 0 | 1 | 1 | `max(1, …)`: Boden nie 0 |

- **AC-12** (Logic) **GIVEN** zwei Eingriffe und der Verlauf OhneAlle mit Erlösen 1 500 000, **WHEN** die Basis des Rests rechnet, **THEN** nutzt sie OhneAlle und nicht eine Kontrolle_i.

**Formel `stufe` (Regel 8)**

- **AC-13** (Logic) **GIVEN** `basis` = 1 575 000 und die Schwellen 20/80/200 ‰, **WHEN** `stufe` rechnet, **THEN** gilt die Ergebnisspalte.

| `ergebnis` | `stufe_idx` | Prüfpunkt |
| ---- | ---- | ---- |
| 630 000 | +3 | Beispiel, Plus · groß |
| 100 000 | +1 | Beispiel, klein |
| 31 499 / 31 500 | 0 / +1 | Schwelle klein `>=` |
| 125 999 / 126 000 | +1 / +2 | Schwelle mittel `>=` |
| 314 999 / 315 000 | +2 / +3 | Schwelle groß `>=` |
| −126 000 / −125 999 | −2 / −1 | Richtung negativ |
| 0 | 0 | Ergebnis 0 |

- **AC-14** (Logic) **GIVEN** Rest 25 000 bei `basis` 1 500 000, **WHEN** `stufe` rechnet, **THEN** ist die Ebene 0 (25 000 000 < 30 000 000).
- **AC-15** (Logic) **GIVEN** `basis` = 9 · 10^15 und `ergebnis` = +2^61 beziehungsweise −2^61, **WHEN** `stufe` rechnet, **THEN** ist `d` = 9 · 10^15, `stufe_idx` = +3 beziehungsweise −3, und kein Produkt läuft über; das größte ist d · 1000 = 9 · 10^18 < 2^63−1. Gleiche Ergebnisse in Chromium und Safari prüft der Golden-Run des Kerns, nicht dieser Einheitstest.

**Formel `vergleich` (Regel 10)**

- **AC-16** (Logic) **GIVEN** die Paare (sp, se), **WHEN** `vergleich` rechnet, **THEN** gilt die Ergebnisspalte.

| sp | se | `vergleich` | `abstand` | Text |
| ---- | ---- | ---- | ---- | ---- |
| +2 | +3 | +1 | +1 | stärker als prognostiziert |
| +3 | +3 | 0 | 0 | wie prognostiziert |
| +3 | +1 | −1 | −2 | schwächer als prognostiziert |
| +1 | −1 | 2 | −2 | anders als prognostiziert |
| −1 | −3 | +1 | −2 | stärker (negativ) |
| 0 | +2 | +1 | +2 | Stufe 0 ergibt nie „anders“ |
| −2 | 0 | −1 | +2 | Stufe 0 ergibt nie „anders“ |
| 0 | 0 | 0 | 0 | wie prognostiziert |
| keine | +2 | 9 | entfällt | ohne Prognose |

- **AC-17** (Logic) **GIVEN** eine Ablage mit allen fünf Messpunkten, **WHEN** `sp` für die Fensterlängen 28 800, 1 800, 86 399 und 172 800 s gewählt wird, **THEN** stammt `sp` aus dem Messpunkt 14 400, 3 600 (erster Messpunkt, weil das Fenster kürzer ist), 43 200 beziehungsweise 172 800 s.
- **AC-73** (Logic, Zeitbezug) **GIVEN** ein Fenster von `t_z` = 0 bis `t_ende` = 28 800, E1 bei 0 und E2 bei `t_2` = 7 200 mit `erl_t2` − Erlöse bei `t_z` = 400 000, Kontrolle_2 mit Fenster-Erlösen 1 400 000 ab `t_z`, **WHEN** Basis und `sp` für E2 rechnen, **THEN** ist `laenge_s` = 21 600, `basis_boden` = 200 000, `erloese_fenster_x` = 1 000 000, `basis` = 1 000 000, und `sp` stammt aus dem Messpunkt 14 400 s. Rest und „zusammen“ rechnen mit `laenge_s` = 28 800.
- **AC-18** (Logic) **GIVEN** am gewählten Messpunkt `delta` = 100 000 und `erl(Basis)` = 1 575 000, **WHEN** `sp` gerechnet wird, **THEN** nutzt der Nachweis die Formel `stufe` mit diesen Werten und erhält `sp` = +1. Er nutzt nicht eine in der Ablage gespeicherte Stufe.

**Formel `erklaerwert_rang` (Regel 9)**

- **AC-19** (Logic) **GIVEN** die Werte aus AC-6 und drei K im Hauptverlauf am Fensterende, **WHEN** `erklaerwert_rang` rechnet, **THEN** ist m = rund_div(3 780 000, 720) = 5 250, bk = 800 000, c_teu = +630 000, c_wt = −10 500 und `ursache` = 1 (teu). Probe: c_teu = `ergebnis` = 630 000.
- **AC-20** (Logic) **GIVEN** AC-19 (`basis` 1 575 000, Ebene 3) mit Δws = +7 200 und `gew_wz_pm` = 1000, **WHEN** gerechnet wird, **THEN** ist c_wz = −66 667 und `ursache` bleibt 1. **GIVEN** Δws = −14 400, `ergebnis` = +200 000, `basis` = 1 000 000 (Ebene 2), Δteu = +2 bei m = 5 000 (c_teu = +10 000) und Δbetrieb = 0, **THEN** ist c_wz = +133 333 und `ursache` = 2.
- **AC-21** (Logic) **GIVEN** `gew_wz_pm` = 0 und dieselben Werte wie AC-20, **WHEN** gerechnet wird, **THEN** ist c_wz = 0, und die Rangfolge arbeitet mit zwei Werten.
- **AC-22** (Logic) **GIVEN** `ergebnis` = +300 000, `basis` = 500 000 (Ebene 3), erl_H + erl_X = 1 050 000 bei 200 TEU (m = 5 250), Δteu = +19, Δw = −40 und Δbetrieb = 0, **WHEN** gerechnet wird, **THEN** ist c_teu = +99 750, c_wt = +105 000 und `ursache` = 3 (wartend).
- **AC-23** (Logic, Grenze `ursache_min_pm`) **GIVEN** `ergebnis` = +100 000, `basis` = 1 000 000 (Ebene 2), erl_H + erl_X = 1 000 000 bei 200 TEU (m = 5 000), Δteu = +4 und alle anderen Δ = 0, **WHEN** gerechnet wird, **THEN** ist c_teu = 20 000 und `ursache` = 1 (20 000 000 ≥ 20 000 000). **GIVEN** dieselben Werte mit `ursache_min_pm` = 201, **THEN** ist `ursache` = 0 (20 000 000 < 20 100 000).
- **AC-24** (Logic, Gleichstand) **GIVEN** erl_H + erl_X = 1 000 000 bei 200 TEU (m = 5 000), `ergebnis` = +100 000, `basis` = 1 000 000 (Ebene 2), Δteu = +10 und Δw = −20, **WHEN** gerechnet wird, **THEN** ist c_teu = c_wt = +50 000, und `ursache` = 1 (kleinerer Index).
- **AC-25** (Logic) **GIVEN** `ergebnis` = +100 000, `basis` = 1 000 000 (Ebene 2) und alle c_v ≤ 0, **WHEN** gerechnet wird, **THEN** ist `ursache` = 0. **GIVEN** `ergebnis` = +10 000 bei `basis` = 1 000 000 (Ebene 0, 10 000 000 < 20 000 000), **THEN** ist `ursache` = 0, auch wenn ein c_v das Mindestmaß erreicht.
- **AC-26** (Logic) **GIVEN** teu_H + teu_X = 0, **WHEN** m gerechnet wird, **THEN** ist m = `erloes_grund` = 2 000. **GIVEN** Σ n_c = 0, **THEN** ist bk = 0 und c_wz = 0, ohne Division durch null.

**Formel `wert_gueltig`**

- **AC-27** (Logic) **GIVEN** `S_erloes` im Hauptverlauf steht auf 2^63−1, **WHEN** das Fenster fertig wird, **THEN** lauten alle Eingriffe des Fensters und der Rest „nicht ermittelt“ mit Grund „Wert ungültig“, ohne Stufe und Betrag. Dasselbe gilt für einen gesättigten Summanden von `betrieb` in einer Kontrolle an `t_z`.
- **AC-28** (Logic) **GIVEN** nur `S_teu` in Kontrolle_1 ist gesättigt, **WHEN** gerechnet wird, **THEN** hat E1 Stufe und Betrag, c_teu von E1 ist 0, und die übrigen Erklärwerte außer c_wt bleiben unverändert; c_wt folgt der Formel `c_wt` (Abschnitt Formulas) mit dem m dieses Falls, weil m vom gesättigten Wert abhängt (Anpassung 2026-12-20, vom Nutzer freigegeben).

**Regeln**

- **AC-29** (Logic, Regel 1) **GIVEN** im Log stehen `takt_setzen`, `schiffszahl_setzen`, `grundsatz_setzen`, `linie_kaufen`, `kai_kaufen` und `linie_aufloesen` des Spielers mit IDs ungleich 0, dazu `schiff_kaufen` und `region_erschliessen` mit ID 0 und ein KI-Kommando mit ID 0, **WHEN** der Nachweis das Log liest, **THEN** legt er genau sechs Einträge an, keinen für die Kommandos mit ID 0.
- **AC-30** (Logic, Regel 2) **GIVEN** vier Eingriffe im Fenster, **WHEN** das Fenster fertig wird, **THEN** haben E1 bis E3 ein Ergebnis, E4 lautet „nicht ermittelt“ mit Grund „Grenze erreicht“, und der Rest ist vorhanden. Die Wirkung von E4 selbst prüft Kern AC-39.
- **AC-31** (Logic, Regel 6) **GIVEN** ein angenommener Eingriff `takt_setzen(A, 24 h → 12 h)` bei Spielzeit t, **WHEN** der Eintrag angelegt wird, **THEN** enthält er Eingriffs-ID, Kommando-Art, Ziel A, alten Wert 24 h, neuen Wert 12 h und t, aber keine Kopie der Prognose. Bei `linie_kaufen` enthält er zusätzlich den gezahlten Betrag. Dieser Betrag stammt aus dem angenommenen Kommando; ein `WA-Double` ohne Kaufzeile ändert ihn nicht.
- **AC-32** (Logic, Regel 6) **GIVEN** `PG-Double` hält beim Anlegen des Eintrags eine Ablage für E1 und entfernt sie vor dem Fertigstellen, **WHEN** das Fenster fertig wird, **THEN** ist `vergleich` = 9. **GIVEN** die Ablage wird erst nach dem Anlegen hinzugefügt, **THEN** nutzt der Nachweis sie.
- **AC-33** (Logic, Regel 7) **GIVEN** ein Fenster mit drei Kontrollen und OhneAlle, von denen drei fertig sind, **WHEN** die Lesesicht gelesen wird, **THEN** zeigt sie für keinen Eingriff Stufe, Betrag oder Satz. **WHEN** der vierte fertig wird beziehungsweise endgültig „nicht ermittelt“ lautet, **THEN** erscheinen alle Ergebnisse des Fensters im selben Lesevorgang.
- **AC-34** (Logic, Regel 9) **GIVEN** E1 aus AC-19, **WHEN** der Satz gebildet wird, **THEN** lautet er „Takt A von 24 h auf 12 h: 120 TEU mehr abgeliefert.“ **GIVEN** `ursache` = 0, **THEN** nennt er nur das Was. (vorläufig: UX-Spezifikation)
- **AC-35** (Logic, Regel 11) **GIVEN** zwei Eingriffe mit Kontrollverlauf und Rest-Ebene 0, **WHEN** die Lesesicht gelesen wird, **THEN** steht die Rest-Karte mit Stufe 0, Satz und Betrag unter den Eingriffen. **GIVEN** genau ein Eingriff, **THEN** gibt es keine Rest-Karte.
- **AC-36** (Logic, Regel 12) **GIVEN** je ein Fenster mit den Gründen „Grenze erreicht“, „Zwischenstand fehlt“, „Versuche erschöpft“, „Regeln geändert“ und „Wert ungültig“ vom `Kern-Double`, dazu ein Auftrag, dessen Zwischenstand ein dritter Zwischenstand verdrängt hat (`zwischenstand_max`), **WHEN** die Lesesicht gelesen wird, **THEN** hat jeder betroffene Eintrag keinen Wert für Stufe, Betrag, `sp`, `se` und `abstand`, aber genau diesen Grund; der verdrängte Auftrag trägt „Zwischenstand fehlt“.
- **AC-37** (Logic, Regel 15) **GIVEN** 21 gehaltene Fenster, **WHEN** das 22. fertig wird, **THEN** entfällt das älteste Fenster mit allen Einträgen, und es bleiben 21.
- **AC-38** (Logic, Zustände) **GIVEN** ein Eingriff, **WHEN** nacheinander Fensterende, freies Rechenbudget, Ende aller Verläufe, Beginn der Folge (Schritt 0), Besuchsende und 21 weitere fertige Fenster eintreten, **THEN** durchläuft der Eintrag Offen, Wartet, Wird gerechnet, Bereit, Gesehen, Im Logbuch und Verworfen in dieser Reihenfolge, ohne Zustand auszulassen. Ein Eintrag mit „nicht ermittelt“ durchläuft dieselben Zustände.

**Edge Cases (Logik)**

- **AC-39** (Logic, Rücknahme) **GIVEN** E1 `takt_setzen(A, 24 h → 12 h)` und 1 800 s später E2 `takt_setzen(A, 12 h → 24 h)`, im Fenster BE Haupt 1 000 000, Kontrolle_1 990 000, Kontrolle_2 1 200 000, OhneAlle 1 000 000, **WHEN** das Fenster fertig wird, **THEN** ist `ergebnis` E1 = +10 000, E2 = −200 000 und Rest = +190 000. E2 wird als Rücknahme von E1 erkannt; die Sätze nutzen den Baustein „Rücknahme“ (E1 „galt nur 30 min“). Die Rest-Karte zeigt „zusammen“ = 0 mit Stufe 0. Beide Eingriffe behalten ihren eigenen Nachweis. (Texte: UI Requirements)
- **AC-40** (Logic, keine Rücknahme) **GIVEN** E1 `takt_setzen(A, 24 h → 12 h)` und E2 `takt_setzen(A, 12 h → 8 h)` beziehungsweise E2 auf Linie B, **WHEN** die Sätze gebildet werden, **THEN** nutzt keiner den Baustein „Rücknahme“, und in beiden Fällen zeigt die Rest-Karte die Stufe des Rests und darunter die Zeile „zusammen“ mit eigener Stufe (Regel 11).
- **AC-41** (Logic, k = 1 an der Grenze) **GIVEN** `eingriffe_nachweis_max` = 1 und zwei Maßnahmen, **WHEN** das Fenster fertig wird, **THEN** gibt es keine Rest-Karte, E2 lautet „nicht ermittelt (Grenze erreicht)“, und sein Satz sagt, dass seine Wirkung unbenannt bleibt.
- **AC-75** (Logic, Regel 2, Cross-Review D5) **GIVEN** `eingriffe_nachweis_max` = 3, `investitionen_nachweis_max` = 2 und im Fenster in Log-Reihenfolge E1 `linie_kaufen`, E2 bis E4 Maßnahmen, E5 `kai_kaufen` und E6 `linie_aufloesen`, **WHEN** das Fenster fertig wird, **THEN** haben E1 bis E5 einen eigenen Nachweis, E6 lautet „nicht ermittelt (Grenze erreicht)“ mit dem Satz über 2 Investitionen, und seine Wirkung steckt in der Rest-Karte.
- **AC-42** (Logic, kurzes Fenster) **GIVEN** E1 auf Linie A (Umlauf 43 200 s) und ein Fenster von 10 800 s, **WHEN** der Satz gebildet wird, **THEN** gilt die Stufe, und der Satz ergänzt „Das Fenster war kürzer als ein Umlauf (3 h von 12 h); spätere Wirkung fehlt.“ **GIVEN** ein Fenster von 43 200 s, **THEN** fehlt der Hinweis. **GIVEN** ein `grundsatz_setzen` mit Fenster 10 800 s, **THEN** fehlt der Hinweis.
- **AC-43** (Logic, Ergebnis 0) **GIVEN** `ergebnis` = 0, **WHEN** gerechnet wird, **THEN** ist die Stufe 0 „kaum Wirkung“, `ursache` = 0, und der Satz nennt nur das Was.
- **AC-44** (Logic, ohne Prognose) **GIVEN** E1 ohne Ablage im `PG-Double`, **WHEN** das Fenster fertig wird, **THEN** ist `vergleich` = 9, `abstand` fehlt, und die Lesesicht für die Test-Messung markiert E1 als „nicht für die Trefferquote“. **GIVEN** E1 wurde vor dem Fertigwerden der Prognose bestätigt und der Abschluss hat den benötigten Messpunkt geschrieben, **THEN** ist `vergleich` ≠ 9, und E1 zählt für die Trefferquote. **GIVEN** der Abschluss endete vor dem benötigten Messpunkt, **THEN** ist `vergleich` = 9.
- **AC-45** (Logic, Schwellen geändert) **GIVEN** am gewählten Messpunkt `delta` = 100 000 und `erl(Basis)` = 1 575 000, beim Bestätigen `stufe_mittel_pm` = 80, vor dem Fertigstellen 60, **WHEN** das Fenster fertig wird, **THEN** ist `sp` = +2 (100 000 000 ≥ 94 500 000), und auch `se` rechnet mit 60. **WHEN** die Schwelle danach wieder auf 80 steht, **THEN** bleiben `sp`, `stufe_idx`, `ergebnis` und `basis` im Eintrag unverändert.
- **AC-46** (Logic, Investition) **GIVEN** E1 `linie_kaufen` über 2 000 000 (`linie_preis`) auf eine neue Linie ohne Schiffe, **WHEN** das Fenster fertig wird, **THEN** enthält BE den Preis nicht, die Stufe ist 0, `vergleich` = 9, und der Satz ergänzt „noch kein Schiff zugeteilt“.
- **AC-47** (Logic, Linie aufgelöst) **GIVEN** E1 `takt_setzen(A, …)` und im selben Fenster ist A aufgelöst, **WHEN** das Fenster fertig wird, **THEN** hat E1 Stufe und Betrag, die Lesesicht meldet für die Karte keine Bahn und keine Kerbe, und der Eintrag trägt den Zusatz „aufgelöst“.
- **AC-48** (Logic, Determinismus) **GIVEN** dieselben Eingaben aller Doubles, **WHEN** ein Fenster zweimal fertiggestellt wird, **THEN** sind alle Einträge wortgleich. Ein Architektur-Scan findet im Quelltext des Nachweises 0 Fließkomma-Typen und -Literale.

### Integration: `tests/integration/nachweis/` (deterministisch)

- **AC-49** (Integration, Regel 1) **GIVEN** NW-1 mit echtem Kern, Wirtschaft, Liniennetz, Schiffe sowie Investitionen, **WHEN** der Spieler `schiff_kaufen`, `region_erschliessen`, `kai_kaufen` und `takt_setzen` gibt und die KI `schiffszahl_setzen`, **THEN** entstehen genau zwei Nachweis-Einträge, für `kai_kaufen` und `takt_setzen`.
- **AC-50** (Integration, Regeln 3 bis 5) **GIVEN** NW-1 mit echtem Kern und echter Wirtschaft und E1 `schiffszahl_setzen(A, 3)`, **WHEN** das Fenster nach 28 800 s endet und der Kontrollverlauf fertig ist, **THEN** ist `ergebnis_BE` gleich (Erlöse − Betrieb) aus dem Hauptbuch des Hauptverlaufs minus demselben aus dem Kontrollverlauf über dasselbe Fenster.
- **AC-51** (Integration, Stichtag) **GIVEN** ein Stichtag in Sekunde t_s, **WHEN** `wert_kumuliert(betrieb)` bei t_s − 1, t_s vor und nach der Stichtagsbuchung und t_s + 1 gelesen wird, **THEN** sind die Werte in t_s gleich, und der Abstand zweier aufeinanderfolgender Sekunden ist bei einem K höchstens 10. Dieselbe Maßnahme 1 s vor und 1 s nach dem Stichtag liefert bei gleicher Fensterlänge und unveränderter Lage dasselbe `ergebnis_BE`.
- **AC-52** (Integration, Regeln 6 und 7) **GIVEN** E1 bis E3 im Fenster mit echter Prognose-Ablage, **WHEN** der Spielstand gesichert und neu geladen wird, **THEN** liegen die Einträge in `verwaltung`, die Prüfsumme ist gleich (vgl. Kern AC-17), und die Ergebnisse erscheinen nach dem Laden erst gemeinsam mit dem letzten Verlauf.
- **AC-53** (Integration, Neuladen während „Wird gerechnet“) **GIVEN** ein Fenster im Zustand „Wird gerechnet“, **WHEN** der Tab geschlossen und die App neu geladen wird, **THEN** steht der Eintrag weiter auf „Wird gerechnet“. Bricht der Verlauf in jedem von 3 Versuchen ab, lautet der Eintrag „nicht ermittelt“ mit Grund „Versuche erschöpft“. Die Kern-Seite prüft Kern AC-37.
- **AC-54** (Integration, neuer Besuch) **GIVEN** Fenster F1 steht auf „Wird gerechnet“ und ist das einzige offene Fenster, **WHEN** ein neuer Besuch beginnt und der Spieler E4 bestätigt, **THEN** wird E4 angenommen, öffnet F2, F1 rechnet zuerst weiter, und die Lesesicht liefert F1 mit „Nachweis wird gerechnet“ vor F2.
- **AC-55** (Integration, neun Tage, Nachweis-Vorlauf) **GIVEN** E1, eine Abwesenheit von 9 Tagen und ein Fake-Budget, das je Bild feste Mikrosekunden zuteilt, sodass die Kontrollverläufe des Fensters im Nachweis-Vorlauf fertig werden, **WHEN** die App geöffnet wird, **THEN** rechnen die Kontrollverläufe im Zustand Nachholen, und im ersten Snapshot in Live steht der Eintrag auf Bereit. Die Lesesicht zeigt den Nachweis mit Fensterlänge 172 800 s („Fenster 48 h“), und „Nachweis wird gerechnet“ erscheint nicht. **GIVEN** dieselbe Lage mit mindestens zwei fälligen Kontrollverläufen im Fenster (ein einzelner Verlauf wird nicht geteilt; Anpassung 2026-12-20, vom Nutzer freigegeben), aber ein Fake-Budget, bei dem `nachweis_vorlauf_us` vor dem Ende der Verläufe verbraucht ist, **WHEN** die App geöffnet wird, **THEN** steht der Eintrag beim Übergang nach Live auf „Wird gerechnet“ und wird neben Live mit demselben `ergebnis_BE` fertig wie im ersten Fall. Ein zweites Öffnen ändert keinen Wert. Die Sicherung an der Grenze prüft Kern AC-70; die Zeitgrenze des Vorlaufs prüft der Kern (AC-Vorschlag „Vorlauf“ in ADR-0001).
- **AC-56** (Integration, Zustand Gesehen) **GIVEN** ein Nachweis im Zustand Bereit, **WHEN** die App geöffnet wird und die Folge beginnt (Schritt 0), **THEN** ist er Gesehen und bleibt mit Kerbe, bis der Besuch endet (Pause ≥ `besuch_pause_s`). **WHEN** der nächste Besuch beginnt, **THEN** ist er Im Logbuch, und die Lesesicht meldet keine Kerbe mehr. **GIVEN** ein Fenster wird während eines Besuchs fertig und die Karte ist frei (kein Panel offen), **THEN** ist der Nachweis sofort Gesehen; ist ein Panel offen, bleibt er Bereit, bis es schließt und die Folge beginnt. Endet die Folge ohne Animation (reduzierte Bewegung, Bahn außerhalb, keine Bahn), ist er im selben Bild Gesehen.
- **AC-57** (Integration, Regel 16) **GIVEN** `region_erschliessen(R)` mit ID 0 und danach `linie_kaufen` mit Häfen in R im selben Fenster, **WHEN** das Fenster fertig wird, **THEN** hat `region_erschliessen` keinen Eintrag und keinen Kontrollverlauf, `linie_kaufen` hat einen eigenen Nachweis, und es gibt keinen Rest, weil k = 1 ist.
- **AC-58** (Integration, KI-Reaktion) **GIVEN** E1 und eine KI-Reederei, die im Kontrollverlauf anders handelt (Kern AC-35), und kein Erklärwert erreicht `ursache_min_pm`, **WHEN** das Fenster fertig wird, **THEN** ist `ursache` = 0, und der Satz nennt nur das Was.
- **AC-59** (Integration, Regeldaten geändert) **GIVEN** E1 und eine Änderung der Klasse-A-Regeldaten zwischen Zwischenstand und Rechnung, **WHEN** der Nachweis fertig wird, **THEN** lautet E1 „nicht ermittelt“ mit Grund „Regeln geändert“. Eine geänderte Klasse-B-Datei des Nachweises (etwa `ursache_min_pm`) verwirft dagegen keinen Zwischenstand.
- **AC-60** (Integration, Tuning) **GIVEN** die Datendatei, **WHEN** sie geladen wird, **THEN** ist `fenster_min_s` = 21 600 und liegt unter `fenster_max_s` = 172 800, und die drei Schwellen steigen streng an.
- **AC-69** (Integration, Game Feel) **GIVEN** ein Nachweis im Zustand Bereit und ein Spion auf dem Audio-Bus, **WHEN** die Liste mit diesem Nachweis geöffnet wird, **THEN** startet der Spion 0 Wiedergaben, gleich ob das Ergebnis positiv, negativ oder „groß“ ist.
- **AC-76** (Integration, Verdrängung, ADR-0006) **GIVEN** NW-1 mit echtem Kern, Fenster F1 mit E1 und E2 sowie Fenster F2 mit E3, alle mit offenen Kontrollaufträgen, wobei der Kontrollverlauf von E1 schon fertig ist, **WHEN** in einem neuen Besuch E5 bestätigt wird, **THEN** wird E5 angenommen und öffnet F3. Es gibt genau 2 Zwischenstände (F2 und F3). Der offene Auftrag von E2 und der Verlauf ohne alle von F1 lauten „nicht ermittelt“ mit Grund „Zwischenstand fehlt“, E1 behält sein Ergebnis, und die Lesesicht gibt alle Ergebnisse von F1 im selben Lesevorgang frei (Regel 7).
- **AC-77** (Integration, Hinweis vor dem Verdrängen) **GIVEN** die Lage aus AC-76 vor dem Bestätigen von E5, **WHEN** die Lesesicht gelesen wird, **THEN** meldet sie `verdraengt_bei_naechstem_eingriff` mit dem Fenster F1, und der Hinweistext nennt dessen Beginn. Bei nur einem offenen Fenster meldet sie nichts.

### UI: Web-Build hochkant 390 × 844, Screenshots in `production/qa/evidence/`

Aufgenommen mit dem Plugin `playwright@claude-plugins-official`. Alle UI-ACs folgen den UI Requirements und sind **vorläufig: UX-Spezifikation**.

- **AC-61** (UI, Regel 13) **GIVEN** ein Spielstand mit E1 `takt_setzen(A, 24 h → 12 h)` und einem vollständigen Abschluss mit Stufe +2 am Messpunkt 3 600 s, einmal 1 800 s und einmal 7 200 s nach der Annahme im Zustand Offen und einmal im Zustand Bereit, **WHEN** die Karte geöffnet wird, **THEN** zeigt der erste Screenshot auf A keinen Strich, der zweite die Messing-Strichelung in Stufe +2 und der dritte die knochenweiße Linie mit V-Kerbe an derselben Stelle.
- **AC-62b** (UI, Regel 13) **GIVEN** E1 mit Prognose Minus (Strich-Punkt) und E2 mit letzter Prognose-Stufe „kaum Wirkung“ (kein Vorstrich), beide im Zustand Bereit, **WHEN** die Karte geöffnet wird und das Schlussbild steht, **THEN** zeigen beide Bahnen die knochenweiße Linie mit Kerbe. Vor dem Öffnen zeigt E1 den Strich-Punkt in der Stufe `sp` = −2 und E2 keinen Strich.
- **AC-62c** (UI, Regel 13) **GIVEN** E1 mit stehender Strichelung, dessen Abschluss vor dem benötigten Messpunkt unvollständig endet (Prognose Regel 14), **WHEN** die Karte danach und nach dem Nachweis geöffnet wird, **THEN** zeigt sie zuerst keinen Strich und dann die Nachweislinie ohne Vorstrich; `vergleich` = 9.
- **AC-62** (UI, Regel 13) **GIVEN** E1 lautet „nicht ermittelt“, **WHEN** die Karte geöffnet wird, **THEN** zeigt der Screenshot auf A weder Strichelung noch Kerbe.
- **AC-63** (UI, Regeln 8 bis 10) **GIVEN** E1 aus AC-6 mit `sp` = +2, **WHEN** die Liste geöffnet wird, **THEN** zeigt die Karte das Stufenwort „Plus · groß“ als gefüllte Pille (Knochenweiß, Text Petrol), „stärker als prognostiziert“, den Satz mit „120 TEU“, den Zusatz „Das Fenster war kürzer als ein Umlauf (8 h von 12 h); spätere Wirkung fehlt.“ und darunter klein „+6 300,00 Geld in 8 h“.
- **AC-63b** (UI, Pille) **GIVEN** ein Ergebnis mit Stufe −2 und eines mit Stufe 0, **WHEN** die Liste geöffnet wird, **THEN** zeigt die negative Karte die Pille als Umriss in Knochenweiß und die Karte mit Stufe 0 als Umriss in Knochen-Zwei; keine der beiden ist gefüllt.
- **AC-64** (UI, Regeln 11 und 12) **GIVEN** das Fenster aus AC-39 und ein weiteres mit E4 „nicht ermittelt (Grenze erreicht)“, **WHEN** die Liste geöffnet wird, **THEN** steht die Karte „Zusammenspiel/Markt“ unter den Eingriffen, ihre Pille zeigt den Rest, und darunter steht die Zeile „zusammen“ mit kleiner Pille und Betrag, und die Karte von E4 zeigt den Grund ohne Stufe und ohne Betrag.
- **AC-65** (UI, Regeln 13 und 14) **GIVEN** ein `grundsatz_setzen` aus dem Grundsätze-Blatt und ein `kai_kaufen` über 3 000 000 (`kai_preis`), **WHEN** Karte und Liste nach dem Nachweis geöffnet werden, **THEN** zeigt die Karte um den Heimathafen einen knochenweißen Bogen mit Kerbe, der Kaikauf hat keine Bahn, und die Kaikauf-Karte zeigt unter dem Betrag klein „Einmalig gezahlt: 30 000,00 Geld“.
- **AC-66** (UI, Regel 15 und neuer Besuch) **GIVEN** der Spielstand aus AC-54, **WHEN** Rückkehr-Ansicht und Logbuch geöffnet werden, **THEN** stehen die Nachweise je Fenster, und F1 steht mit „Nachweis wird gerechnet“ über F2.
- **AC-67** (UI, aufgelöst und Fensterlänge) **GIVEN** der Spielstand aus AC-47 und der aus AC-55, **WHEN** die Liste geöffnet wird, **THEN** trägt die Karte aus AC-47 den Zusatz „aufgelöst“ und keine Kerbe auf der Karte, und die Karte aus AC-55 nennt „Fenster 48 h“.
- **AC-68** (UI, Game Feel) **GIVEN** ein Nachweis im Zustand Bereit, **WHEN** die Liste geöffnet wird und Screenshots nach 0 ms und nach 1 000 ms entstehen, **THEN** zeigen beide denselben Betrag (kein Hochzählen). Dass kein Ton erklingt, prüft AC-69, weil Playwright Godot-Audio nicht sieht.
- **AC-70** (UI, Graustufen) **GIVEN** eine Liste mit je einer Karte Plus, Minus, „kaum Wirkung“, Rest und „nicht ermittelt“ sowie eine Karte mit Strichelung und Nachweislinie, **WHEN** Screenshots in Graustufen umgerechnet werden, **THEN** unterscheiden sich alle fünf Karten über Text und Form (gefüllt, Umriss, gestrichelter Rand, Wort), und Strichelung und Nachweislinie über gestrichelt gegen durchgezogen mit V-Kerbe.
- **AC-71** (UI, Drei-Sekunden-Blick) **GIVEN** ein Spielstand mit einem bereiten Fenster, **WHEN** die App geöffnet wird und ein Screenshot 3 000 ms nach Ende des Zeitraffers entsteht, **THEN** zeigt er die Nachweislinie mit Kerbe im Schlussbild und den Eintrag des Fensters in der Rückkehr-Ansicht.
- **AC-72** (UI, Trefferfläche) **GIVEN** eine Kerbe auf der Karte, **WHEN** Tipps 21 dp und 23 dp neben die Mitte der Kerbe gesetzt werden, auch über einem Rumpf, **THEN** öffnet der erste das Sheet mit der Ergebniskarte und der zweite nicht; über dem Rumpf gewinnt die Kerbe.
- **AC-74** (Logic, Folge, Cross-Review I11) **GIVEN** drei bereite Fenster F1 (ältestes), F2 und F3 und eine freie Karte, **WHEN** die Folge läuft, **THEN** schließen F1 und dann F2 mit Halten und Schließen innerhalb von 2 000 ms ab Schritt 1, F3 zeigt im ersten Bild nach Schritt 0 sein Schlussbild, und alle drei sind Gesehen.

## Open Questions

**Nachzüge in freigegebenen GDDs** (je eigene Freigabe des Nutzers)

1. ~~**Simulationskern:** `fenster_min_s` auf 21 600 s setzen.~~ Erledigt 2026-11-14 mit Freigabe des Nutzers (Kern Tuning Knobs und Open Questions, Registry).
2. ~~**Wirtschaft und Abrechnung:** Open Question „Welcher Wert misst das Ergebnis?“ als beantwortet markieren (Regel 3 dieses GDD).~~ Erledigt 2026-11-21.
3. ~~**Weltdaten:** Nachweis als Abhängigen nennen (`betriebskosten_tag` für `basis_boden`).~~ Erledigt 2026-11-21.
4. ~~**Zähler `wartezeit_kai_s`:** fehlt im Zustand. Zu entscheiden, ob Schiffe und Reisen oder Engpass und Grundsätze ihn führt.~~ Erledigt 2026-11-21 mit Freigabe des Nutzers: Schiffe und Reisen führt ihn (Regel 20, AC-63).
5. ~~**Liniennetz und Takt:** Der Edge Case zur Erschließung ohne spätere Linie tritt nicht ein, weil `region_erschliessen` die ID 0 trägt (Regel 16).~~ Erledigt 2026-11-21 mit Freigabe des Nutzers (Liniennetz und Takt, Edge Cases).
6. ~~**Brennpunkte und Maßnahmen:** AC-7 und AC-9 nennen inzwischen `linie_kaufen`; die vorläufige Grundsatz-Strichelung auf den Katalog-Linien ist durch den Bogen der Prognose ersetzt.~~ Erledigt: Der Bogen steht seit dem 2026-11-16 in Visual/Audio von Brennpunkte und Maßnahmen.

**Abstimmung mit GDDs in Arbeit**

7. ~~**Prognose:** `basis_m` mit `max(1, …)` und eigener Seed.~~ Erledigt: Die Prognose rechnet `basis_m` mit `max(1, …)` und nutzt einen eigenen Prognose-Seed (Prognose Regel 4). Zufällige Abweichungen zwischen Prognose und Nachweis wertet die Test-Messung.
8. ~~**Investitionen und Netzstile:** Der Preis muss im Kommando oder in der Kaufzeile lesbar sein, damit die Karte „Einmalig gezahlt“ zeigen kann.~~ Entschieden in ADR-0006: Der Nachweis übernimmt den gezahlten Betrag bei der Annahme aus dem Kommando (Regel 6). Der Nachzug in Investitionen und Netzstile ist erledigt (cfb3d9f): `linie_kaufen` und `kai_kaufen` tragen den Kaufpreis in den Nutzdaten, abweichend gilt `preis_abweichend` (Investitionen und Netzstile, Kommandotabelle, AC-27).

**Abgelehnt, weil sie freigegebene GDDs ändern würden** (bei Bedarf neu aufnehmen)

9. Eingriffe auf demselben Ziel zu einem Nachweis zusammenfassen (Simulationskern Regel 18).
10. Plätze für Kontrollverläufe nach Größe der Investition statt in Log-Reihenfolge vergeben (Simulationskern Regel 18).
11. Den Rest schon bei k = 1 zeigen. Dann bliebe auch die Wirkung eines weiteren „nicht ermittelt“-Eingriffs bei k = 1 nicht ohne Namen (Edge Cases).

**Darstellung**

12. **Art Bible ergänzen:** gestrichelter Rand in Knochen-Zwei für die Rest-Karte (Strichelung im UI ohne Messing heißt „zusammen“); Kerbe in der Bahnmitte; eine Kerbe je Nachweis mit 16 dp Abstand; Bogen mit Kerbe beim Grundsatz. Besitzer: `art-director`.
13. **Neue Maßnahme auf einer Linie mit stehender Kerbe:** Die neue Prognose ersetzt die Nachweislinie ohne Übergang (Visual/Audio). Zu bestätigen mit Brennpunkte und Maßnahmen.
14. ~~**Nachweis und Engpass-Marken in der Rückkehr-Ansicht:** unabhängig, der Nachweis verzögert keine Marke (Vorschlag).~~ Beantwortet 2026-11-21 durch Zeitraffer, Rückkehr, Logbuch: Die Marken sind unabhängig, das Halbblatt erscheint nach der Folge.

**Daten**

15. **Ungültige Datendatei:** Was gilt, wenn die Schwellen nicht streng steigen oder `fenster_min_s` ≥ `fenster_max_s` ist? Vorschlag: Laden schlägt fehl, wie bei den übrigen Regeldaten. Besitzer: Datenlader (Weltdaten).
