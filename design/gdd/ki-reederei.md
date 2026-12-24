# KI-Reederei

> **Status**: Approved (Re-Review vom 2026-11-17, vom Nutzer am 2026-11-17 freigegeben)
> **Author**: Nutzer + Agenten
> **Last Updated**: 2026-12-24 (Regeln 2 und 3, Formel `ki_erster_zug`, AC-4 und AC-50: Startladung wie beim Spieler, erster Zug erst nach dem Vorlauf der Gründung; Entscheidung des Nutzers 2026-12-24, neuer Einstieg); zuvor 2026-12-22 (Regel 2 und AC-4: Auch das Startschiff der KI legt bei der Gründung sofort ab, Entscheidung des Nutzers 2026-12-22); zuvor 2026-12-21 (vier Abweichungen aus der Umsetzung ki/012 bis ki/015 in AC-26, AC-35, AC-41 und Szenario `IN`, freigegeben vom Nutzer); zuvor 2026-12-06 (Folge-Änderungen aus ADR-0001 bis ADR-0008, freigegeben vom Nutzer); zuvor 2026-11-22 (Warnungen aus dem Cross-Review: A11); zuvor 2026-11-22 (Status-Zellen „Designed“ auf Approved; zuvor 2026-11-21 (Cross-Review: K5 leere Heimatregion, W17, W18, D6))
> **Last Verified**: 2026-11-14
> **Implements Pillar**: Säule 4 (Kurzer Besuch, volle Wirkung); berührt Säule 5 (Meine Reederei)

## Summary

Die KI-Reederei ist eine zweite Reederei auf derselben Karte. Sie baut ihr Netz um Santos nach festen, lesbaren Regeln: jede volle Stunde höchstens ein Kommando, dieselben Preise und Grenzen wie für den Spieler. Für den Spieler belebt sie zuerst die Karte und zeigt, wie ein anderes Netz aussieht; Maßstab und Marktdruck wird sie erst, wenn ihre zweite Linie fährt (Frühpfad: um Tag 13), weil sie dann an geteilten Häfen um Welt-Ladung konkurriert. Ihr Verhalten hängt nie von der Anwesenheit des Spielers ab, damit Wettbewerb nicht häufige Besuche belohnt (Säule 4).

> **Quick reference** — Layer: `Feature` · Priority: `MVP` · Key deps: `Simulationskern, Weltdaten, Liniennetz und Takt, Fracht und Nachfrage, Schiffe und Reisen, Engpass und Grundsätze, Wirtschaft und Abrechnung, Investitionen und Netzstile`

## Overview

Die KI-Reederei ist im MVP eine zweite Reederei im selben Simulationskern: Besitzer 2 mit eigenem Konto, eigenen Linien, Schiffen, Kais und Grundsätzen. Sie baut und betreibt ihr Netz nach festen, lesbaren Regeln. Sie entscheidet nur, wenn der Kern eines ihrer Ereignisse abarbeitet. Dabei liest sie den Weltzustand über dieselben Lesesichten wie die Oberfläche und gibt dieselben Kommandos wie der Spieler (Liniennetz und Takt Regel 12). Preise, Grenzen und Ablehnungsgründe gelten unverändert, und für Kaufkommandos gilt die Grenze von einem je Sekunde (Investitionen und Netzstile Regel 1). Ihre Kommandos tragen die Eingriffs-ID 0 und bekommen weder Prognose noch Nachweis.

Ihr Verhalten hängt nur vom Weltzustand und den Regeldaten ab, nie von Anwesenheit, Besuchen oder Stärke des Spielers. Deshalb rechnet sie beim Nachholen, in jedem Fork und im Kontrollverlauf dasselbe, und Wettbewerb belohnt nie die Besuchshäufigkeit (Säule 4).

Für den Spieler ist sie in den ersten Tagen vor allem Kartenbelebung und ein benannter Nachbar, danach Maßstab und Marktdruck (Frühpfad; Cross-Review D6). An geteilten Häfen lädt sie Welt-Ladung, wer zuerst kommt, bekommt sie. Auf der Karte zeigt sie in gedämpften Knochentönen, wie ein anderes Netz aussieht (Säule 5). Sie ist bewusst etwas schwächer als ein aufmerksamer Spieler. Sie sabotiert nicht und sperrt keine Liegeplätze. Ohne sie wäre die Karte leer, und die gemeinsame Kommando-API bliebe ungeprüft. Wird die Zeit knapp, ist sie das erste System, das vereinfacht wird, aber nicht gestrichen.

## Detailed Design

### Core Rules

`game-designer`, `ai-programmer` und `systems-designer` wurden für diesen Abschnitt nicht konsultiert (Lean-Modus). Vor der Produktion von Hand prüfen. Zahlen in Klammern sind Startwerte; Herleitung in Formulas.

**Besitz und Start**

1. **Besitzer.** Im MVP gibt es genau eine KI-Reederei mit Besitzer 2; der Spieler ist Besitzer 1. Stufe 1 nutzt die Besitzer 2, 3 und 4. Diese Zuordnung ist normativ und ersetzt die vorläufigen Angaben in den Fixtures anderer GDDs (Entscheidung des Nutzers, 2026-11-14). Jede KI-Reederei bekommt bei der Anlage der Welt ein Konto mit `startkapital` (Investitionen und Netzstile Regel 15; Wirtschaft und Abrechnung Regel 1). Es gibt keinen Geldbonus und kein Handicap. Sie ist etwas schwächer als ein aufmerksamer Spieler, weil sie nur einmal je Stunde handelt und feste Regeln befolgt, nicht wegen anderer Zahlen.
2. **Heimathafen.** Der Heimathafen kommt aus der Regeldaten-Liste `ki_heimathaefen` mit einem Eintrag je KI-Besitzer (MVP: Besitzer 2 → Santos, 5, Region 3; Stufe 1 nennt die Häfen der Besitzer 3 und 4). „`ki_heimathafen`“ meint in diesem GDD den Eintrag des jeweiligen Besitzers. Daraus ergibt sich nach Investitionen und Netzstile Regel 15 der Startzustand: Region 3 ist erschlossen, es gibt die Linie [5, 6] auf `start_takt_stufe` und einen Küstenfrachter in Santos, der wie das Startschiff des Spielers in der Gründungssekunde ablegt, mit derselben Startladung (Entscheidung des Nutzers 2026-12-24, neuer Einstieg). Liegt `ki_heimathafen` in der Heimatregion des Spielers, gilt Edge Cases.

**Der Zug**

3. **Ereignis.** Die KI handelt nur im Ereignis `ki_zug`. Es hat die Ereignisart-ID 30 (ADR-0005; fest mit Accepted) und die Phase 60, also nach dem Stichtag (50) und vor den Kommandos (255). Die Quelle ist die `quelle` des KI-Kontos. Der erste Zug liegt auf der ersten vollen Stunde Weltzeit nach dem Ende des Vorlaufs der Gründung (Investitionen und Netzstile, Formulas `vorlauf_s`), also nachdem der Spieler die Welt zum ersten Mal sieht. Im Vorlauf handelt die KI nicht; ihr Startschiff fährt (Entscheidung des Nutzers 2026-12-24, neuer Einstieg). Jeder Zug plant den nächsten genau `ki_takt_s` (3600 s) später. Der Zug läuft in Nachholen, Live, jedem Fork und jedem Kontrollverlauf (Simulationskern Regel 13).
4. **Ein Kommando je Zug.** Ein Zug liest nur Lesesichten und gibt höchstens ein Kommando. Es trägt die Eingriffs-ID 0. Damit gilt Investitionen und Netzstile Regel 1 (höchstens ein Kaufkommando je Besitzer und Sekunde) ohne eigene Sperre. Jedes Kommando sieht beim nächsten Zug die Wirkung des vorigen; ein frisch gekauftes Schiff wird also erst im folgenden Zug zugeteilt.
5. **Prüfleiter.** Der Zug geht die Stufen S1 bis S8 in dieser Reihenfolge durch. Eine Stufe *greift*, wenn ihre Bedingung gilt. Dann baut sie ihr Kommando und ruft `kommando_pruefen`, bei Käufen vorher `kauf_vorpruefen`. Besteht beides, gibt der Zug dieses Kommando und endet. Sonst geht er zur nächsten Stufe. Greift keine Stufe, gibt der Zug kein Kommando („Ruhe“). Jede Stufe prüft höchstens ein Kommando, ein Zug also höchstens acht `kommando_pruefen` und vier `kauf_vorpruefen` (S3, S4, S6, S7).
   - **S1 Zuteilen.** Die KI hat unzugeteilte Schiffe, und eine eigene Linie hat einen Fehlbestand `schiffe_bedarf − schiffe_zugeteilt > 0`. Die Linie mit dem größten Fehlbestand bekommt `schiffszahl_setzen` (bei Gleichstand die kleinere `quelle`). Das Soll ist zugeteilt plus min(frei, Fehlbestand).
   - **S2 Grundsatz.** Nach Regel 7. S2 greift nur, wenn das Fach nicht schon auf der Zielwahl steht.
   - **S3 Kai.** Die KI hat einen Engpass mit Grund Kai, `kais < kais_max`, und `kasse` ≥ `kai_preis` + `ki_reserve`. Der schwerste solche Engpass bekommt `kai_kaufen(hafen, kais + 1)`, bei gleicher Schwere die kleinere Hafenkennung.
   - **S4 Schiff.** Eine eigene Linie hat einen Fehlbestand, und kein Schiff ist frei. Die Linie mit dem größten Fehlbestand bekommt `schiff_kaufen(erster Hafen der Linie, Klasse)`. Die Klasse ist Hochseefrachter, wenn die Linie mindestens `ki_hochsee_sm` lang ist, sonst Küstenfrachter. Bedingung ist `kasse` ≥ `kaufpreis` + `ki_reserve`.
   - **S5 Takt.** Eine eigene Linie in der Lage `im_takt` hat in einer Richtung mindestens `ki_last_teu` wartende TEU nach dem eigenen Wegplan, und es gibt eine dichtere Stufe. Die Linie mit den meisten wartenden TEU bekommt `takt_setzen` eine Stufe dichter (bei Gleichstand die kleinere `quelle`, dann die Richtung vom ersten Hafen weg). Der höhere Bedarf führt in späteren Zügen über S4 und S1 zu Schiffen.
   - **S6 Linie.** Nach Regel 6.
   - **S7 Region.** S6 findet kein Ziel (auch, wenn `linien_max` erreicht ist), und es gibt eine nicht erschlossene Region. Gewählt wird die Region, deren nächster Hafen am kürzesten vom Hub entfernt ist; die Heimatregion des Spielers kommt immer zuletzt (ist sie leer, entfällt das; Edge Cases), bei Gleichstand gewinnt die kleinere Kennung. Bedingung ist `kasse` ≥ `region_preis(n)` + `ki_reserve`.
   - **S8 Kredit.** Ein Kauf aus S3, S4, S6 oder S7 hatte eine wahre Bedingung und scheiterte nur an Kasse plus Reserve. Das Konto ist gedeckt, und der freie Kreditrahmen deckt die Lücke. Dann folgt `kredit_aufnehmen(lücke)` für den ersten solchen Kauf der Leiter; der Kauf selbst kommt im nächsten Zug. Getilgt wird nur automatisch am Stichtag (Wirtschaft und Abrechnung Regel 9, Schritt 4). `kredit_tilgen` gibt die KI nie.
6. **Linienwahl (Hub-Stil).**
   - Der **Hub** ist der Hafen mit den meisten aktiven KI-Linien. Bei Gleichstand gewinnt der Heimathafen, danach die kleinere Kennung.
   - **Ziel** kann jeder Hafen in einer erschlossenen Region sein, zu dem die KI noch keine Linie [Hub, Ziel] in einer der beiden Richtungen hat.
   - Ein Ziel kommt nur infrage, wenn genug Ladung unabgeholt wartet: `offen(z)` = Welt-Ladung an z mit Ziel Hub plus Welt-Ladung am Hub mit Ziel z, mindestens `ki_schwelle_teu` (Lesesicht Fracht und Nachfrage; nur das Hafenpaar, Entscheidung des Nutzers, 2026-11-15).
   - Gewählt wird das größte `offen`, dann die kürzere Distanz, dann die kleinere Kennung.
   - Bedingungen: `kasse` ≥ `linie_preis` + `kaufpreis` der passenden Klasse + `ki_reserve` (das erste Schiff ist so schon gedeckt), und die KI hat weniger als `linien_max` Linien.
   - Das Kommando lautet `linie_kaufen([Hub, Ziel], start_takt_stufe)`.
   - Ist das beste Ziel nicht gedeckt, fällt S6 nicht auf das nächstbeste zurück; die Leiter geht zu S7 nur, wenn es gar kein Ziel gibt, sonst zu S8.
   - So entsteht ein Stern um den Heimathafen. Gut bediente Häfen haben wenig unabgeholte Ladung und ziehen die KI kaum an (offene Frage aus Fracht und Nachfrage: „Startregion, Kaufschwelle“).
7. **Grundsätze.**
   - Das Fach Am Kai bleibt immer `zuerst_da`.
   - S2 setzt Bei Stau auf `kurz_laden`, wenn die KI einen Kai-Engpass hat, den S3 nicht lösen kann (`kais_max` erreicht oder Kasse zu klein).
   - S2 setzt Beim Laden auf `direkt`, wenn die KI einen Engpass mit Grund Umstieg hat.
   - Ein Fach geht auf den Standard zurück, wenn seine Ursache in der Engpassliste fehlt und seine letzte Änderung mindestens `ki_ruhe_s` (86 400 s) zurückliegt.
   - Je Zug ändert sich höchstens ein Fach, in der Reihenfolge Bei Stau, Beim Laden.
8. **Was die KI nie tut.** Sie gibt nie `linie_aufloesen` und senkt nie ein Schiffs-Soll. Sie ändert nie das Fach Am Kai. Sie kauft nie im Dispo, weil `kauf_pruefen` das sperrt. Sie liest nichts über Besuche, Anwesenheit, Prognose oder Nachweis des Spielers. Vom Spieler kennt sie nur seine Heimatregion.

**Determinismus und Zustand**

9. **Determinismus.**
   - Die KI zieht keinen Zufall. Jede Wahl endet mit Kennung oder `quelle`.
   - Sie rechnet nur mit Ganzzahlen und `rund_div` (Simulationskern Regeln 7 bis 10).
   - Gleicher Zustand und gleiche Regeldaten ergeben dasselbe Kommando. Das gilt auch im Prognose-Fork mit eigenem `prognose_seed` und im Kontrollverlauf, wo die KI neu rechnet (Simulationskern Regel 17).
10. **Ablehnung und Wirkung.** Ein Kommando, das `kommando_pruefen` besteht, ist angenommen und wirkt am Ende der Sekunde. Der Zug liegt nach dem Stichtag, und Spielerkommandos ändern das KI-Konto nicht. Darum besteht die wiederholte Prüfung im Normalbetrieb immer. Scheitert sie doch, bleibt das Kommando ohne Wirkung und ohne Fehlerzähler (Investitionen und Netzstile Regel 3).
11. **Zustand.** Schlüssel `ki`, Version 1: je KI-Besitzer der Zeitpunkt der letzten Änderung der Fächer Beim Laden und Bei Stau (`grundsatz_seit`), Start 0. Den nächsten Zug hält der Terminkalender des Kerns. Mehr Zustand gibt es nicht; alles andere liest die KI jedes Mal neu.

### States and Transitions

| Zustand | Bedeutung | Übergang |
|---|---|---|
| Wartet | Der nächste `ki_zug` steht im Kalender. | → Zieht, wenn der Kern das Ereignis abarbeitet |
| Zieht | Die Prüfleiter läuft (gleiche Sekunde, Phase 60). | → Wartet, nach höchstens einem Kommando oder Ruhe; der nächste Zug ist geplant |
| (Konto) Gedeckt | Alle Stufen sind möglich. | → Im Dispo durch einen Stichtag |
| (Konto) Im Dispo | Kaufen geht nicht; nur S1, S2, S5 können greifen, S8 ist gesperrt. | → Gedeckt durch einen Stichtag mit positivem Saldo |

In den Kernzuständen Laden und Pausiert werden keine Ereignisse abgearbeitet; die Züge holt das Nachholen nach.

### Interactions with Other Systems

| System | Die KI liest | Die KI gibt / bekommt |
|---|---|---|
| Simulationskern | Zeit, Terminkalender | plant `ki_zug`, gibt Kommandos über dieselbe Schnittstelle; ID 0 |
| Liniennetz und Takt | je eigene Linie `haefen`, `takt_s`, `lage`, `schiffe_bedarf`, Länge | `linie_kaufen` (Teilwirkung), `takt_setzen` |
| Schiffe und Reisen | freie und zugeteilte Schiffe je Linie | `schiffszahl_setzen`, `schiff_kaufen` (Teilwirkung) |
| Fracht und Nachfrage | Welt-Ladung je Hafen und Ziel, eigene wartende TEU je Linie und Richtung | lädt Welt-Ladung über ihre Schiffe, wer zuerst lädt (Regel 7 dort) |
| Engpass und Grundsätze | eigene Engpassliste mit Gründen und Schwere, `kais` | `kai_kaufen` (Teilwirkung), `grundsatz_setzen` |
| Wirtschaft und Abrechnung | `kasse`, Zustand, freier Kreditrahmen | `kredit_aufnehmen`; Kauf über Investitionen |
| Investitionen und Netzstile | erschlossene Regionen, Preise, `kauf_vorpruefen` | die vier Kaufkommandos; Startzustand nach Regel 15 |
| Brennpunkte, Prognose, Nachweis | nichts | KI-Kommandos sind keine Maßnahmen, bekommen keine Prognose und keinen Nachweis; ihre Wirkung steckt im Rest des Nachweises |
| Spielstand | — | Schlüssel `ki` v1 |
| Karte und Netzdarstellung | — | zeigt KI-Linien und -Rümpfe in Fremd 1 (siehe Visual/Audio) |

## Formulas

Alle Formeln sind ganzzahlig. Divisionen nutzen `rund_div`, nur an den mit `ab_div` genannten Stellen wird abgerundet (Simulationskern Regeln 7 bis 10). Geld steht als Rohzahl mit `skala_geld` 100. Alle neuen Werte sind Regeldaten der Klasse A, weil sie Kommandos der KI und damit den Verlauf ändern; nur `ki_zug_us` ist eine Messgröße der Klasse B. `systems-designer` hat diesen Abschnitt im Lean-Modus vorgeschlagen. Die Startwerte gelten vorläufig bis zum Zeitraffer-Spike.

### Zeitpunkt des Zugs

The ki_naechster_zug formula is defined as:

`ki_erster_zug = (ab_div(t_anlage + vorlauf_s, 3600) + 1) · 3600`; `ki_naechster_zug = t_zug + ki_takt_s`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| t_anlage | int | 0 bis 2^40 | calculated | Weltzeit der Anlage des KI-Kontos (Anlage der Welt, Regel 1) |
| vorlauf_s | int | 0 bis zur längsten `reise_s` innerhalb einer Region | Investitionen und Netzstile | Vorlauf der Gründung; ohne Vorlauf 0 |
| t_zug | int | 3600 bis 2^40 | calculated | Sekunde des laufenden `ki_zug` |
| ki_takt_s | int | 1800 bis 86 400, Teiler von 86 400, Start 3600 | data file | Abstand zweier Züge, Klasse A |
| ki_erster_zug | int | t_anlage + vorlauf_s + 1 bis t_anlage + vorlauf_s + 3600 | calculated | erste volle Stunde echt nach dem Vorlauf |
| ki_naechster_zug | int | t_zug + ki_takt_s | calculated | Termin des nächsten Zugs, Phase 60, Quelle = `quelle` des KI-Kontos |

**Output Range:** `ki_erster_zug` liegt immer echt nach `t_anlage + vorlauf_s` und höchstens 3600 s später. Fällt das Ende des Vorlaufs genau auf eine volle Stunde, liegt der erste Zug eine Stunde später, nie in derselben Sekunde. Weil `ki_takt_s` 86 400 teilt, liegen alle Züge auf vollen Stunden, also auch auf den Stichtagen 06:00 und 18:00. Dort arbeitet der Zug in Phase 60 nach dem Stichtag (Phase 50), wie Regel 10 es voraussetzt. Je KI-Besitzer gibt es 86 400 / `ki_takt_s` Züge am Tag, beim Startwert 24.
**Example:** Mit `vorlauf_s` 0: `t_anlage` = 1 794 097 234 ergibt `ab_div` = 498 360, also `ki_erster_zug` = 1 794 099 600 (01:00 Weltzeit). Bei `t_anlage` = 1 794 096 000 (Mitternacht) ist es ebenfalls 1 794 099 600. Der nächste Zug folgt bei 1 794 103 200. Mit `vorlauf_s` 9 750 ergibt `t_anlage` = 1 794 097 234 den ersten Zug bei 1 794 110 400 (04:00 Weltzeit).

### Fehlbestand und Soll (S1, S4)

The fehlbestand formula is defined as:

`fehlbestand(L) = max(0, schiffe_bedarf(L) − schiffe_zugeteilt(L))`; `ki_soll(L) = schiffe_zugeteilt(L) + min(frei, fehlbestand(L))`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| schiffe_bedarf(L) | int | 1 bis 29 (MVP) | Lesesicht Liniennetz und Takt | Bedarf der aktuellen Stufe mit der Bezugsklasse der Linie |
| schiffe_zugeteilt(L) | int | 0 bis `flotte_max` | Lesesicht Schiffe und Reisen | der Linie zugeteilte Schiffe |
| frei | int | 0 bis `flotte_max` | Lesesicht Schiffe und Reisen | unzugeteilte Schiffe der KI |
| fehlbestand(L) | int | 0 bis 29 | calculated | fehlende Schiffe für den genauen Takt |
| ki_soll(L) | int | `schiffe_zugeteilt` bis `schiffe_zugeteilt` + 29 | calculated | Nutzdaten von `schiffszahl_setzen` in S1 |

**Output Range:** `fehlbestand` ist nie negativ. Eine Linie mit mehr Schiffen als Bedarf hat 0, und die KI senkt das Soll nie (Regel 8). Greift S1, gilt `frei` > 0 und `fehlbestand` > 0, also `ki_soll` > `schiffe_zugeteilt`; `soll_unveraendert` und `zu_wenig_schiffe` treten nicht auf. `ki_soll` ist höchstens die eigene Flotte, also ≤ `flotte_max`. S1 und S4 wählen das größte `fehlbestand`, bei Gleichstand die kleinere `quelle`.
**Example:** Die Startlinie [5, 6] mit 100 sm und Küstenfrachter hat `reise_s` = rund_div(100 · 360 · 500, 1200) = 15 000 und `umlauf_s` = 2 · 15 000 + 2 · 1920 = 33 840. Daraus folgt `schiffe_bedarf` 1, 1, 2, 2 bei 24, 12, 8 und 6 h. Auf 8 h mit 1 zugeteilten und 3 freien Schiffen gilt `fehlbestand` = 1 und `ki_soll` = 1 + min(3, 1) = 2.

### Reserve

The ki_reserve formula is defined as:

`ki_reserve = ki_reserve_tage · Σ_c n_c · betriebskosten_tag_c`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| ki_reserve_tage | int | 0 bis 10, Start 2, sicher 1 bis 5 | data file | Tage Betriebskosten, die nach einem Kauf in der Kasse bleiben, Klasse A |
| n_c | int | 0 bis `flotte_max` | Lesesicht Schiffe und Reisen | eigene Schiffe der Klasse c vor dem Kauf |
| betriebskosten_tag_c | int | 0 bis 10^9 | Weltdaten | K 800 000, H 2 600 000 |
| ki_reserve | int | 0 bis 1,5 · 10^12 | calculated | Mindestbestand über dem Preis bei S3, S4, S6, S7 |

**Output Range:** 0 bis 1,5 · 10^12, kein Überlauf. Ein Kauf lässt immer mindestens `ki_reserve` in der Kasse; die bisherige Flotte übersteht damit `ki_reserve_tage` · 2 Stichtage ohne Erlös, bevor das Konto ins Dispo geht. Das gerade gekaufte Schiff zählt noch nicht mit. Der Startwert 2 hält den ersten Kauf am ersten Tag möglich (6 000 000 + 2 · 800 000 = 7 600 000 ≤ 10 000 000; Obergrenze dafür 5 Tage). Ein Tag wäre zu knapp, weil ein schwacher Stichtag das Konto dann schon nach dem zweiten Stichtag ins Dispo bringt. Ohne Erlöse wächst der Dispo nur um die Betriebskosten und ist zinsfrei (Wirtschaft und Abrechnung, Zinsen); die Reserve schützt vor gesperrten Käufen, nicht vor Substanzverlust.
**Example:** Startflotte 1 K: `ki_reserve` = 2 · 800 000 = 1 600 000. S7 braucht 7 600 000 und greift beim ersten Zug mit `kasse` 10 000 000. Danach liegt die Kasse bei 4 000 000, das sind 5 Tage Betrieb.

### Schiffsklasse

The ki_klasse formula is defined as:

`ki_klasse(L) = Hochseefrachter, wenn laenge_sm(L) ≥ ki_hochsee_sm, sonst Küstenfrachter`; `laenge_sm(L) = Σ distanz der Abschnitte der Hafenfolge`

Herleitung über den Leistungsvorteil (Kapazität je Tag bei Dauerbetrieb, gleiche Füllung):

`umlauf_c(d) = 2 · rund_div(d · 360 · zeit_faktor_pm, geschwindigkeit_c) + 2 · halt_c`; `vorteil_pm(d) = rund_div(kapazitaet_H · umlauf_K(d) · 1000, kapazitaet_K · umlauf_H(d))`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| laenge_sm(L) | int | 30 bis 3000 | Weltdaten | Linienlänge; KI-Linien haben nach Regel 6 zwei Häfen, also eine Distanz |
| ki_hochsee_sm | int | 100 bis 1001, Start 400 | data file | Mindestlänge für Hochseefrachter; 1001 heißt „nie“, Klasse A (Entscheidung des Nutzers, 2026-11-15) |
| d | int | 30 bis 1000 | Weltdaten | Distanz |
| zeit_faktor_pm | int | 500 | Schiffe und Reisen | Zeitfaktor |
| halt_c | int | K 1920, H 3000 | Schiffe und Reisen | Haltezeit der Klasse |
| kapazitaet_c | int | K 120, H 300 | Weltdaten | TEU |
| geschwindigkeit_c | int | K 1200, H 1800 | Weltdaten | Knoten mit Skala 100 |
| vorteil_pm(d) | int | 3000 bis 3750 | calculated | Kapazität H zu K je Tag in Promille |

**Output Range:** `ki_klasse` ist eine der beiden Klassen. `vorteil_pm` steigt monoton von 3071 (65 sm) gegen 3750. Die Kostenverhältnisse H zu K sind 3333 ‰ beim Kaufpreis und 3250 ‰ im Betrieb.

| d (sm) | `umlauf_K` | `umlauf_H` | `vorteil_pm` |
|---|---|---|---|
| 65 | 23 340 | 19 000 | 3071 |
| 99 | 33 540 | 25 800 | 3250 (Schnitt Betrieb) |
| 125 | 41 340 | 31 000 | 3334 (Schnitt Kaufpreis) |
| 220 | 69 840 | 50 000 | 3492 |
| 400 | 123 840 | 86 000 | 3600 |
| 670 | 204 840 | 140 000 | 3658 |

Ab 99 sm (Betrieb) und 125 sm (Kaufpreis) ist H je Kapazität billiger, aber nur, wenn die Ladung die größere Kapazität füllt; der Vorsprung wächst mit der Distanz: 9,7 % bei 670 sm, 10,6 % bei 1000 sm, Grenzwert 12,5 % (3750 / 3333). Der Startwert 400 setzt die Schwelle dort, wo H mindestens 8 % vorn liegt (3600 / 3333). Darunter wählt die KI den Küstenfrachter, der mit Linie 9 200 000 statt 26 000 000 kostet und mit Kasse und Kreditrahmen der ersten Wochen erreichbar ist. Mit 125 sm bräuchte jede Linie in eine andere Region einen Hochseefrachter, und die zweite Linie käme erst um Tag 30.
**Example:** Die Linie [5, 7] mit 220 sm ergibt einen Küstenfrachter; die S6-Bedingung lautet 2 000 000 + 7 200 000 + `ki_reserve`.

### Offene Ladung und Kaufschwelle (S6)

The offen formula is defined as:

`offen(z) = welt_wartend(z, hub) + welt_wartend(hub, z)`; Ziel infrage, wenn `offen(z) ≥ ki_schwelle_teu`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| welt_wartend(a, b) | int | 0 bis `deckel_teu` + Umladung | Lesesicht Fracht und Nachfrage | Welt-Ladung (`besitzer` 0), die an a mit Ziel b wartet |
| ki_schwelle_teu | int | 1 bis `deckel_teu`, Start 120, sicher 60 bis 600 | data file | Mindestmenge offener Ladung für eine neue Linie, Klasse A |
| offen(z) | int | 0 bis 2 · `deckel_teu` + Umladung | calculated | unabgeholte Welt-Ladung, die die Linie [Hub, z] direkt tragen kann |

**Output Range:** 0 bis 1200 TEU plus Umladung, kein Überlauf. Es zählt nur Ladung des Hafenpaars, nicht Welt-Ladung am Ziel für Häfen, die die neue Linie nicht erreicht (Entscheidung des Nutzers, 2026-11-15). Der Startwert 120 ist eine volle Ladung des Küstenfrachters: Eine neue Linie lohnt erst, wenn ihre erste Abfahrt voll sein könnte. Ladeprüfung `ki_schwelle_teu ≤ deckel_teu`, sonst Datenfehler; so kann schon ein Hafenpaar die Schwelle füllen. Gut bediente Paare haben wenig Welt-Ladung und fallen unter die Schwelle (Kaufschwelle aus der offenen Frage von Fracht und Nachfrage).
**Example:** Hub Santos, Paar Santos–Durban mit etwa 33,6 TEU je Tag Welt-Ladung in beiden Richtungen zusammen, unbedient: `offen` erreicht 120 nach etwa 4 Tagen. Santos–Dakar (etwa 20,5 TEU je Tag) erreicht 120 nach etwa 6 Tagen. Bei gleicher Erschließung gewinnt das größere `offen`.

### Last für einen dichteren Takt (S5)

The ki_last_teu formula is defined as:

`ki_last_teu(L) = rund_div(kapazitaet_bezug(L) · ki_last_pm, 1000)`; S5 greift, wenn `wartend(L, richtung) ≥ ki_last_teu(L)` in einer Richtung

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| kapazitaet_bezug(L) | int | K 120, H 300 | Weltdaten, Bezugsklasse | Kapazität der Bezugsklasse der Linie |
| ki_last_pm | int | 500 bis 2000, Start 1500 | data file | Last in Promille einer Schiffsladung, Klasse A; Start gleich `frachtberg_pm` |
| wartend(L, richtung) | int | 0 bis `deckel_teu` + Umladung je Ziel | Lesesicht Fracht und Nachfrage | wartende TEU nach eigenem Wegplan, die diese Linie und Richtung nennen |
| ki_last_teu(L) | int | 60 bis 600 | calculated | Schwelle für `takt_setzen` eine Stufe dichter |

**Output Range:** 60 bis 600. Die Schwelle ist relativ, weil ein Hochseefrachter je Abfahrt 2,5-mal so viel räumt; eine feste Zahl würde H-Linien zu früh oder K-Linien zu spät verdichten. Der Startwert 1500 ist das Signal, bei dem der Spieler einen Frachtberg als Brennpunkt sieht (`frachtberg_pm`); die KI reagiert darauf nur stündlich und in festen Schritten. Ladeprüfung `ki_last_pm ≤ 1000 · deckel_teu / max(kapazitaet)` (mit Startwerten 2000), dieselbe Grenze wie bei `frachtberg_pm`.
**Example:** Startlinie [5, 6] (K, 24 h): `ki_last_teu` = rund_div(120 · 1500, 1000) = 180. Santos nach Buenos Aires liefert etwa 59 TEU je Tag, S5 greift dort im Mittel nie. Eine H-Linie mit 460 wartenden TEU in einer Richtung erreicht 450, und S5 setzt den Takt eine Stufe dichter.

### Kreditlücke (S8)

The kredit_luecke formula is defined as:

`kredit_luecke = preis_k + ki_reserve − kasse`; `frei_rahmen = max(0, kreditrahmen − schuld)`; S8 greift, wenn `kasse ≥ 0` und `0 < kredit_luecke ≤ frei_rahmen`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| preis_k | int | 1 bis 2 · 10^12 | Investitionen und Netzstile | Preis des ersten Kaufs der Leiter, dessen Bedingung bis auf die Kasse wahr war: S3 `kai_preis`, S4 `kaufpreis`, S6 `linie_preis + kaufpreis(ki_klasse)`, S7 `region_preis(n)` |
| ki_reserve | int | siehe Reserve | calculated | Reserve |
| kasse | int | 0 bis 10^15 | Lesesicht Wirtschaft | Kasse; S8 nur im gedeckten Konto |
| kreditrahmen | int | 0 bis 8 · 10^14 | Wirtschaft und Abrechnung | `rund_div(flottenwert · rahmen_pm, 1000)` |
| schuld | int | 0 bis `kreditrahmen` | Lesesicht Wirtschaft | offener Kredit |
| kredit_luecke | int | 1 bis `frei_rahmen` | calculated | Betrag von `kredit_aufnehmen` |

**Output Range:** Greift S8, liegt der Betrag zwischen 1 und `frei_rahmen`; `rahmen_ueberschritten` tritt nicht auf. Der Kredit deckt die ganze Lücke oder wird nicht aufgenommen, Teilkredite gibt es nicht. Nach der Wirkung gilt `kasse` = `preis_k + ki_reserve`, und der Kauf greift im nächsten Zug. Senkt ein Stichtag dazwischen die Kasse, greift S8 erneut nur für die kleine Restlücke im freien Rahmen; eine Kredit-Schleife ist ausgeschlossen, weil `rahmen_pm` < 1000 bleibt.
**Example:** Flotte 1 K, also `kreditrahmen` 3 600 000, `schuld` 0. Die KI will S6 [5, 7] mit K: `preis_k` 9 200 000, `ki_reserve` 1 600 000, `kasse` 7 300 000. Lücke 3 500 000 ≤ 3 600 000, also `kredit_aufnehmen(3 500 000)`. Bei `kasse` 4 000 000 wäre die Lücke 6 800 000 > 3 600 000, und S8 greift nicht.

### Ruhezeit der Grundsätze

The ki_ruhe_s value is defined as:

`ki_ruhe_s = 86 400`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| ki_ruhe_s | int | `stau_dauer_s` (21 600) bis 604 800, Start 86 400 | data file | Mindestabstand seit der letzten Änderung eines Fachs, bevor es auf den Standard zurückgeht, Klasse A |

**Output Range:** Die Untergrenze ist `stau_dauer_s`: Ein Kai-Engpass entsteht erst nach 21 600 s Stau (Engpass und Grundsätze), eine kürzere Ruhe könnte zurückschalten, bevor ein wiederkehrender Stau gemeldet wird. Der Startwert deckt einen Umlauf der langsamsten Taktstufe und zwei Stichtage; je Fach gibt es so höchstens eine Rücknahme am Tag.
**Example:** Mit `T_W` = 1 794 096 000 (00:00) setzt der Zug +25 200 Bei Stau auf `kurz_laden` (`grundsatz_seit` 1 794 121 200). Ist der Kai-Engpass ab +54 000 verschwunden, nimmt der Zug +108 000 die Wahl noch nicht zurück (82 800 s), erst der Zug +111 600 (86 400 s, ≥).

### Rechenbudget

The ki_rechnen formula is defined as:

`ki_ereignisse_tag = besitzer_ki · 86 400 / ki_takt_s`; `ki_rechnen_us(dauer_s) = besitzer_ki · (dauer_s / ki_takt_s) · ki_zug_us`; `anteil_pm = rund_div(ki_rechnen_us · 1000, dauer_s · q_ns / 1000)`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| besitzer_ki | int | 1 (MVP), 3 (Stufe 1) | Regel 1 | Zahl der KI-Besitzer |
| ki_takt_s | int | Start 3600 | data file | siehe oben |
| ki_zug_us | int | Annahme ≤ 380 (10 · `c_e_us`) | gemessen, Klasse B | Kosten eines Zugs: 1 Ereignis, ≤ 8 `kommando_pruefen`, ≤ 4 `kauf_vorpruefen`, Lesesichten über ≤ 12 Linien und ≤ 12 Häfen |
| q_ns | int | 11 574 | Simulationskern | Rechenzeit je Spielsekunde (26 000 · 38 · 1000 / 86 400) |
| dauer_s | int | 86 400, 691 200, 172 800 | calculated | Tag, Nachholen 8 Tage, Fork oder Kontrollverlauf |

**Output Range:**

| Fall | Züge | KI-Rechnen | Budget des Falls | Anteil |
|---|---|---|---|---|
| Ereignisse je Tag, MVP | 24 | — | 26 000 Ereignisse (7 800 ohne Schiffe) | 0,9 ‰ (3,1 ‰ des Rests) |
| Ereignisse je Tag, Stufe 1 | 72 | — | 26 000 (7 800) | 2,8 ‰ (9,2 ‰) |
| Tag, MVP | 24 | 9 120 µs | 1 000 000 µs | 9 ‰ |
| Nachholen 8 Tage, MVP | 192 | 72 960 µs | 7 999 949 µs | 9 ‰ |
| Prognose-Fork oder Kontrollverlauf, 172 800 s | 48 | 18 240 µs | 1 999 987 µs | 9 ‰ |
| Stufe 1 (3 KI), jeder Fall | ×3 | ×3 | gleich | 27 ‰ |

Je Sekunde erzeugt die KI höchstens `besitzer_ki` Ereignisse, weit unter `ereignisse_je_sekunde_max` 7000. Weil Kern, Fork und Kontrollverlauf mit derselben Rate rechnen, ist der Anteil in jedem Fall gleich. Die Grenze von 10 · `c_e_us` je Zug ist eine Annahme bis zur Messung im Spike; gemessen wird das 99. Perzentil von `ki_zug_us` auf dem Referenzgerät des Kernbudgets. 380 µs ist der Planwert. Liegt das 99. Perzentil zwischen 380 µs und `c_max_us` (Simulationskern, Tuning Knobs), ist das im Messbau eine Warnung. Liegt `ki_zug_us` über `c_max_us`, ist das ein Befund für `technical-director`, weil ein einzelnes Ereignis dann die Garantie der Rechenscheibe verletzt. Die KI teilt ihren Zug im MVP nicht vorsorglich in Teile. Nach einem Befund entscheidet der `technical-director`, ob der Zug geteilt wird (ADR-0005 Abschnitt 11); das bräuchte ein neues Zustandsfeld in `ki` und eine Änderung der Regeln 3 und 4. Sie verteilt ihre Arbeit über ihren bestehenden Takt `ki_takt_s` und gibt je Zug höchstens ein Kommando (Regeln 3 und 4); ein neues Zustandsfeld gibt es dafür nicht. Eine automatische Änderung gibt es nicht.
**Example:** 8 Tage Nachholen im MVP: 691 200 / 3600 = 192 Züge, 192 · 380 = 72 960 µs, also rund 0,07 s zu rund 8,0 s Nachholen.

### Frühpfad (Rechenbeispiel, nicht normativ)

Annahmen: Startwerte aus Fracht und Nachfrage, Mittelwerte statt Zufall, ohne Wellen; Distanzen aus der Beispieltabelle der Weltdaten (Santos–Buenos Aires 100 sm, Dakar–Santos 220 sm); Santos–Durban unter 400 sm (Open Questions). Die Startlinie trägt etwa 108 TEU je Tag, also etwa 753 000 Erlös gegen 800 000 Betrieb; ab Tag 2 trägt sie sich.

| Zeit | Zug | Kasse danach |
|---|---|---|
| 01:00 Tag 0 | S1 bis S6 greifen nicht. S7: `region_erschliessen(4)` (Afrika; Europa kommt zuletzt), 6 000 000 + 1 600 000 ≤ 10 000 000. | 4 000 000 |
| ab etwa Tag 4 | S6 findet Durban (`offen` ≥ 120). 9 200 000 + 1 600 000 sind nicht gedeckt; S8: Lücke 6 800 000 > Rahmen 3 600 000, also Ruhe. | etwa 4 000 000 |
| Tag 13 | Die Kasse erreicht 7 200 000. S8: `kredit_aufnehmen(3 600 000)` | 10 800 000, `schuld` 3 600 000 |
| +1 h | S6: `linie_kaufen([5, 8], 0)` | 8 800 000 |
| +2 h | S4: `schiff_kaufen(5, K)` | 1 600 000 |
| +3 h | S1: `schiffszahl_setzen`, Soll 1 | 1 600 000 |

Der Spieler kann auf Hamburg–Rotterdam (etwa +1 263 000 je Tag) Region, Linie und Schiff um Tag 2 kaufen. Die KI kommt etwa 12 Tage später zur zweiten Linie. Der Grund ist die schwächere Heimatregion (Santos und Buenos Aires zusammen 520 TEU je Tag Aufkommen gegen 1100), nicht ihre Regeln. Ein Vergleich aller fernen Regionen ergab Santos als einzigen Hafen, der fern vom Spieler bleibt, nie stärker wird und trotzdem wächst (Nordamerika etwa Tag 5, aber neben dem Spieler; Asien etwa Tag 3 und danach stärker; Ozeanien etwa Tag 20; Afrika etwa Tag 25). Santos bleibt Heimathafen (Entscheidung des Nutzers, 2026-11-15).

## Edge Cases

**Start und Heimathafen**

- **If `spieler_heimathafen` in der Region von `ki_heimathafen` liegt** (nur über die Regeldaten möglich; im MVP liegt Hamburg in Region 1, Santos in Region 3): Die KI nimmt den Ersatzhafen `ki_heimathafen_ersatz` (MVP: Hamburg, 1), also die Startregion, die sonst der Spieler hätte (Entscheidung des Nutzers, 2026-11-15). Die Ladeprüfung der Regeldaten lehnt ab, wenn `ki_heimathafen_ersatz` keinen Hafen nennt oder in derselben Region wie `ki_heimathafen` liegt. Daraus folgt, dass der Spieler nie in der Region des Ersatzhafens beginnt. Die KI prüft das nur bei der Anlage der Welt; eine spätere Regeldaten-Version verlegt sie nicht. Die KI ist in Hamburg stärker als in Santos; das folgt aus den Regeldaten, nicht aus den KI-Regeln.
- **If die Heimatregion des Spielers leer ist** (eine Regeldaten-Version hat seinen Heimathafen entfernt; Reederei-Identität, Edge Cases): S7 behandelt keine Region als nachrangig. Es zählt nur die Entfernung zum Hub, bei Gleichstand gewinnt die kleinere Kennung. Regel 8 bleibt: Von Besitzer 1 liest die KI weiterhin nur `heimatregion`, und die ist leer (Nachzug Reederei-Identität, 2026-11-21).
- **If die Region von `ki_heimathafen` nur einen Hafen hat**: Investitionen und Netzstile Regel 15 findet keinen zweiten Hafen; die Ladeprüfung lehnt die Daten ab. Im MVP haben alle Regionen zwei Häfen.
- **If ein Spielstand keinen Schlüssel `ki` hat**: Die Migration setzt den Startzustand (`grundsatz_seit` 0). Fehlt der Welt auch das KI-Konto, bleibt sie ohne KI, und es wird kein `ki_zug` geplant. Eine KI wird nie nachträglich angelegt.

**Geld**

- **If das KI-Konto im Dispo ist**: Nur S1, S2 und S5 können greifen; Kauf und Kredit sind gesperrt (`kauf_pruefen`, S8). Der Dispo sinkt über den Saldo der Stichtage; ohne Erlöse wächst er nur um die Betriebskosten und ohne Zinsen (Säule 4).
- **If die Bedingung des Kaufs nach S8 im nächsten Zug nicht mehr gilt** (etwa weil `offen` unter die Schwelle fiel): Der Kredit bleibt in der Kasse und wird an den Stichtagen automatisch getilgt; der Kauf kommt später oder nie. Eine eigene Rücknahme gibt es nicht.
- **If ein Stichtag dieselbe Sekunde wie ein Zug hat**: Der Zug läuft in Phase 60 nach dem Stichtag und sieht die neue Kasse. Bis zum Sekundenende senkt nichts mehr die Kasse der KI; der Fall „Stichtag senkt die Kasse vor einem KI-Kauf“ (Wirtschaft und Abrechnung, Edge Case Kauf) tritt für diese KI nicht auf.

**Grenzen**

- **If `linien_max`, `flotte_max` oder `kais_max` erreicht ist, alle Regionen erschlossen sind oder `region_preis` jede Kasse übersteigt**: Die betroffene Stufe greift nicht, die Leiter läuft weiter. Ist alles ausgeschöpft, bleibt nur Ruhe mit S1, S2 und S5; die KI wächst nicht mehr, ihr Netz läuft weiter.
- **If S7 nur noch die Heimatregion des Spielers übrig hat**: Die KI erschließt sie, sobald S6 sonst kein Ziel findet und die Kasse reicht, und konkurriert danach auch dort um Welt-Ladung (Fracht und Nachfrage Regel 7). Das geschieht spät und nur dort, wo ein Hafenpaar die Schwelle erreicht.
- **If Spieler und KI dieselbe Hafenfolge betreiben**: Erlaubt, `linie_doppelt` gilt nur je Besitzer. Welt-Ladung bekommt, wer zuerst lädt.
- **If `offen(z)` genau `ki_schwelle_teu` ist**: z kommt infrage (≥).
- **If die Distanz Santos–Durban 400 sm oder mehr beträgt**: S6 braucht einen Hochseefrachter (27 600 000 statt 10 800 000), und die zweite Linie kommt erst um Tag 30. Beim Bau der Weltdaten prüfen (Open Questions).

**Kern**

- **If `kommando_pruefen` oder `kauf_vorpruefen` ein Kommando ablehnt**: Der Zug geht zur nächsten Stufe. Abgelehnte KI-Kommandos stehen nicht im Log und erhöhen den Fehlerzähler nicht (Simulationskern Regel 14).
- **If der Bereich 1 der Laufnummern der KI erschöpft ist**: `kommando_pruefen` lehnt ein Kommando, das ein Stammobjekt anlegen würde, mit `quelle_erschoepft` ab; die Leiter läuft weiter, ohne Fehlerzähler (Entscheidung des Nutzers, 2026-11-16). Der Simulationskern ist nachgezogen (2026-11-16).
- **If die wiederholte Prüfung am Sekundenende scheitert**: Das Kommando bleibt ohne Wirkung und ohne Fehlerzähler (Investitionen und Netzstile Regel 3). Wirtschaft und Abrechnung ist nachgezogen (2026-11-16).
- **If ein Kontrollverlauf oder Fork läuft**: Die KI rechnet neu, nicht aus dem Log (Simulationskern Regel 17). Fehlt im Kontrollverlauf der Eingriff des Spielers, kann sie anders handeln; das gehört zum Ergebnis, und der Nachweis zählt es zum Rest. Im Prognose-Fork weicht die Fracht durch `prognose_seed` ab, also auch die KI; sie selbst zieht keinen Zufall.
- **If in Stufe 1 mehrere KI-Reedereien in derselben Sekunde ziehen**: Jede zieht in ihrem eigenen Ereignis, die Reihenfolge ergibt die `quelle` ihres Kontos. Jede gibt höchstens ein Kommando, das Kaufkommando-Limit je Besitzer gilt also auch hier.
- **If das Nachholen viele Tage umfasst**: Jeder Zug läuft wie live, ohne vereinfachten Modus. Die KI wächst in der Abwesenheit wie in der Anwesenheit; der Spieler verliert dadurch Wachstum, nie Substanz (Säule 4).
- **If die Regeldaten wechseln**: Der geplante Zug bleibt, ab ihm gelten die neuen Werte; ändert sich `ki_takt_s`, plant er den nächsten mit dem neuen Abstand. Einen Wechsel der Phase regelt der Kern, die Warteschlange bekommt neue Schlüssel.

## Dependencies

**Vorgelagert (dieses System hängt davon ab)**

| System | Art | Schnittstelle | Status des GDD | Nennt dieses System |
| ---- | ---- | ---- | ---- | ---- |
| Simulationskern | hart | Ereignis `ki_zug`, Kommando-Schnittstelle, Besitzer, Fork und Kontrollverlauf, Zustand `ki` | Approved | ja |
| Weltdaten | hart | Häfen, Regionen, Distanzen, Klassen | Approved | ja (Nachzug 2026-11-16) |
| Liniennetz und Takt | hart | `linie_kaufen`, `takt_setzen`; Lesesicht `lage`, `schiffe_bedarf` | Approved | ja |
| Fracht und Nachfrage | hart | Lesesicht Welt-Ladung je Hafenpaar, wartende TEU je Linie und Richtung; wer zuerst lädt | Approved | ja |
| Schiffe und Reisen | hart | `schiff_kaufen` (Teilwirkung), `schiffszahl_setzen`; freie und zugeteilte Schiffe | Approved | ja |
| Engpass und Grundsätze | hart | Engpassliste je Besitzer, `kais`, `grundsatz_setzen` | Approved | ja |
| Wirtschaft und Abrechnung | hart | `kasse`, Zustand, Kreditrahmen, `kredit_aufnehmen`; automatische Tilgung | Approved | ja |
| Investitionen und Netzstile | hart | vier Kaufkommandos, `kauf_vorpruefen`, Preise, Startzustand (Regel 15) | Approved | ja |
| Reederei-Identität | weich | Lesesicht `identitaet_lesen()`, Feld `heimatregion` von Besitzer 1 (Regel 2, S7, Regel 8); leer nach Edge Cases | Approved | ja |

**Nachgelagert (hängen von diesem System ab)**

| System | Art | Schnittstelle | Status des GDD |
| ---- | ---- | ---- | ---- |
| Spielstand | hart für dieses System | Abschnitt `ki`, Version 1 | Approved |
| Karte und Netzdarstellung | weich | zeigt KI-Linien und -Rümpfe über die Lesesichten der Fachsysteme | Approved |
| Entscheidungs-Oberfläche | weich | Infokarte fremde Linie mit `ki_name`, ohne Knöpfe | Approved |
| Nachweis | weich | KI-Reaktion steckt im Rest, weil der Kontrollverlauf neu rechnet | Approved |
| Prognose | weich | KI-Kommandos starten keinen Lauf; die KI läuft im Fork mit (Prognose nennt das, Nachzug 2026-11-16) | Approved |
| Brennpunkte und Maßnahmen | keine | Die KI nutzt diese Lesesicht nicht; sie liest Engpass und Grundsätze direkt | Approved |
| Gemeinsame Welt (29) | hart | KI-Besitzer neben menschlichen Spielern | nicht entworfen |
| Chronik (Alpha) | weich | benannte Rivalen, Käufe der KI | nicht entworfen |
| Ereignisse (klein) | indirekt | verschobene Nachfrage wirkt über `offen(z)` auf die Linienwahl | Approved |
| Zeitraffer, Rückkehr, Logbuch | weich | `linie_kaufen` und `region_erschliessen` der KI im Ereignisstrom, Anzeigename | Approved |

**Nachzüge in freigegebenen GDDs** (alle am 2026-11-16 mit Freigabe des Nutzers umgesetzt)

| GDD | Was nachzuziehen ist |
| ---- | ---- |
| Fracht und Nachfrage | Status der Zeile KI-Reederei auf vorhanden; Open Question „leerfressen“ beantwortet (Startregion fern, Kaufschwelle `offen(z)`) |
| Schiffe und Reisen | Zeile „Kommandos … KI-Reederei offen“ beantwortet |
| Engpass und Grundsätze | Status auf vorhanden; Open Question „Welche Grundsätze wählt die KI-Reederei“ beantwortet (Regel 7) |
| Wirtschaft und Abrechnung | Status auf vorhanden; Edge Case Kauf an Investitionen und Netzstile Regel 3 angleichen (ohne Wirkung, ohne Fehlerzähler); die KI gibt nie `kredit_tilgen` |
| Brennpunkte und Maßnahmen | Zeile KI-Reederei: nutzt die Lesesicht nicht |
| Investitionen und Netzstile | Status auf vorhanden; Heimathafen 5 und Ersatz 1 festgelegt |
| Spielstand | Zeile KI-Reederei: Abschnitt `ki` Version 1, Migration setzt den Startzustand |
| Liniennetz, Schiffe, Investitionen, Wirtschaft, Nachweis, Brennpunkte (Fixtures) | Besitzer 2 = KI ist normativ (Regel 1); der Vermerk „vorläufig“ fällt weg |
| Systemindex | Erledigt 2026-11-16: Zeile 13 mit Weltdaten und weich Reederei-Identität; Zeile 125 an Zeile 44 angeglichen |

## Visual/Audio Requirements

`art-director` wurde nicht konsultiert (Lean-Modus; die Optik der KI ist nicht zentral). Vor der Produktion von Hand prüfen.

Die Bildsprache folgt der Art Bible (Palette nach Rollen, „Fremde Reedereien“). Dieses System legt nur fest, was die KI zeigen muss; Formen und Maße legt Karte und Netzdarstellung fest.

| Element | Vorgabe | Quelle |
| ---- | ---- | ---- |
| KI-Linie | Fremd 1 `#9C9888`, nie satt, schmaler als die eigene Linie; die Karte hat genau eine satte Farbe, die des Spielers | Art Bible 2 |
| KI-Rumpf | gedämpfte Knochenweiß-Tonstufe (Fremd 1), nicht volles Knochenweiß | Art Bible 2 |
| Hub der KI | keine eigene Markierung im MVP; der Stern um Santos ist allein aus den Linien lesbar | Säule 5 |
| Engpässe der KI | nie Zinnober; Zinnober zeigt nur eigene Engpässe | Art Bible 2 |
| Prognose und Nachweis | an KI-Linien nie Messing und nie die Nachweis-Kerbe | Prognose, Nachweis |
| Flagge der KI | eigenes Flaggenmuster in Knochentönen ab Alpha (Flagge, System 23); im MVP nur der Name | Art Bible 2 |
| Stufe 1 | weitere KI in Fremd 2 `#908C80` und Fremd 3 `#84847C` | Art Bible 2 |

**Audio:** Im MVP keine Töne für die KI; Audio ist Alpha. Auch später kein Ton für Aktionen der KI.

> **Asset-Spec-Hinweis:** Dieses System braucht keine eigenen Assets; Linien und Rümpfe kommen aus Karte und Schiffen. `/asset-spec` ist für dieses GDD nicht nötig.

## Game Feel

Die KI ist ein ruhiger Nachbar, kein drängender Gegner.

- **Sichtbar, nicht laut.** Neue KI-Linien erscheinen zur vollen Stunde auf der Karte, im Zeitraffer wie jede Änderung. Keine Meldung, kein Alarm, kein Push.
- **Lesbar als Maßstab.** Nach einigen Tagen sieht der Spieler auf einen Blick einen anderen Stil: einen Stern um Santos statt seines Netzes.
- **Druck nur über Ladung.** Die KI nimmt Welt-Ladung, wo der Spieler schwach bedient. Das spürt er als entgangenes Wachstum, nie als Verlust oder Sperre.
- **Kein Rennen.** Keine Rangliste, kein „Die KI hat dich überholt“, kein Zähler. Der Vergleich bleibt dem Blick auf die Karte.

## UI Requirements

- **Kein eigener Screen, keine Aktion gegen die KI.**
- **Fremde Linie antippen:** Infokarte mit Name der Reederei, Hafenfolge, Takt und Schiffszahl, dazu ein Satz: „Fremde Linie. Keine Maßnahmen, keine Prognose. Welt-Ladung lädt, wer zuerst kommt.“ Keine Knöpfe.
- **Logbuch (Zeitraffer, Rückkehr, Logbuch):** je `linie_kaufen` und `region_erschliessen` der KI eine Zeile: „[Name] eröffnet [Hafen] – [Hafen].“ und „[Name] erschließt [Region].“, etwa „Südkreuz erschließt Afrika.“ Kleinere Kommandos und Kredite erscheinen nicht.
- **Name der KI:** aus den Regeldaten (`ki_name`, Klasse B, weil er den Verlauf nicht ändert); „Südkreuz“ ist ein Platzhalter.

> **📌 UX-Hinweis KI-Reederei:** Dieses System hat UI-Anforderungen an Karte und Logbuch. Vor den Epics `/ux-design` für diese Screens ausführen; Stories verweisen dann auf `design/ux/`, nicht auf dieses GDD.

## Cross-References

| Dieses Dokument verweist auf | Ziel-GDD | Element | Art |
| ---- | ---- | ---- | ---- |
| Regel 1 | Investitionen und Netzstile, Wirtschaft und Abrechnung | Regel 15, Konto, `startkapital` | Wert und Regel |
| Regeln 3, 9, 10 | Simulationskern | Regeln 5, 7 bis 14, 17; Phasen | Regel |
| Regeln 4, 10 | Investitionen und Netzstile | Regeln 1 und 3 | Regel |
| Regel 5 (S1, S4, S5) | Schiffe und Reisen, Liniennetz und Takt | `schiffszahl_setzen`, `schiffe_bedarf`, `lage`, `takt_stufen_s` | Lesesicht |
| Regel 5 (S3, S6, S7), Formulas | Investitionen und Netzstile | `kai_preis`, `linie_preis`, `region_preis`, `kauf_vorpruefen` | Wert |
| Regel 6, Formulas | Fracht und Nachfrage | Lesesicht Welt-Ladung, Regel 7, `deckel_teu` | Lesesicht und Wert |
| Regel 7, Formulas | Engpass und Grundsätze | Regel 7, Engpassliste, `stau_dauer_s` | Regel und Wert |
| Regel 5 (S8), Formulas | Wirtschaft und Abrechnung | Regel 8, Kreditrahmen, `rahmen_pm`, Tilgung | Regel und Wert |
| Formulas | Brennpunkte und Maßnahmen | `frachtberg_pm` | Wert |
| Formulas | Weltdaten | Distanzen, Klassenwerte | Wert |
| Overview, Dependencies | Prognose, Nachweis | keine Prognose, KI-Reaktion im Rest | Regel |
| Regel 11 | Spielstand | Abschnitt je System | Regel |

## Acceptance Criteria

`qa-lead` hat den Abschnitt im Lean-Modus entworfen. Die Zahlen sind von Hand nachgerechnet, ausgeführt ist nichts, weil es noch keinen Code gibt. „vorläufig: X“ heißt wie in Investitionen und Netzstile, dass das Kriterium an einem Nachzug oder einer Klärung hängt (Open Questions).

**Testvoraussetzungen**

- **Fixture `KI-Welt`** in `tests/fixtures/ki-reederei/`: Regionen und Häfen wie `IN-Welt` (Region r hat die Häfen 2r − 1 und 2r; 6 Regionen, Häfen 1 bis 12; Namen aus den Weltdaten, etwa 1 Hamburg, 5 Santos, 7 Dakar, 8 Durban). Die Distanzen sind ein Fixture, keine echten Weltdaten; sie trennen die Regeln: d(5, 6) 100, d(1, 2) 65, d(5, 1) 150, d(5, 2) 160, d(5, 3) 300, d(5, 4) 320, d(5, 7) 220, d(5, 8) 399, d(5, 9) 220, d(5, 10) 400, d(5, 11) 600, d(5, 12) 1000, alle übrigen Paare 300. Die nächste Region zu Santos ist damit Region 1, die Heimatregion von Besitzer 1; die Regionen 4 und 5 stehen bei 220 sm gleich; 399/400 trennt die Schiffsklassen.
- **Regeldaten `KI0`:** `ki_takt_s` 3600, `ki_reserve_tage` 2, `ki_hochsee_sm` 400, `ki_schwelle_teu` 120, `ki_last_pm` 1500, `ki_ruhe_s` 86 400, `ki_heimathaefen` [Besitzer 2 → 5], `ki_heimathafen_ersatz` 1, `ki_name` „Südkreuz“.
- **Regeldaten `IN0`** aus Investitionen und Netzstile (darin `R1`, `S1`, `WA0`), dazu `rahmen_pm` 500 (Wirtschaft), Weltdaten `betriebskosten_tag` K 800 000 und H 2 600 000, `kaufpreis` K 7 200 000 und H 24 000 000, `kapazitaet` K 120 und H 300, `deckel_teu` 600 (Fracht), `stau_dauer_s` 21 600 (Engpass).
- **Besitzer:** 1 ist der Spieler mit Heimathafen 1, 2 die KI. Beide bekommen ihr Konto bei +0. `q(K2)` ist die `quelle` des Kontos von Besitzer 2: die reservierte letzte Laufnummer, 2 · 2^23 + (2^23 − 1) = 25 165 823 (Wirtschaft Regel 1, ADR-0005). Der KI-Startzustand hat die `quelle` 20 971 520 (Linie [5, 6]) und 20 971 521 (K); das erste gekaufte Stammobjekt der KI bekommt 20 971 522.
- **Zeit:** `T_W` = 1 794 096 000 liegt auf 00:00; „+x“ heißt `T_W` + x. Stichtage bei +21 600 und +64 800, danach alle 43 200 s. Züge liegen auf vollen Stunden. Zustände werden am Ende der genannten Sekunde gelesen.
- **Abkürzungen:** E ist der Fehlerzähler, P die Zustandsprüfsumme, „Kaufzeile“ wie in Investitionen und Netzstile. „Ruhe“ heißt: Der Zug gibt kein Kommando.
- **Echter Kern** mit Fake-Speicher und echter KI; Wirtschaft, Investitionen, Liniennetz, Schiffe, Fracht und Engpass laufen echt mit, sofern ein Kriterium nichts anderes sagt.
- **Seams:** `kasse_setzen(besitzer, betrag, phase)` (Wirtschaft); `ladung_anlegen(herkunft, ziel, menge, 0, hafen, warten_seit)` und `ladung_entfernen` (Fracht); `engpass_erzwingen(besitzer, hafen, grund, von, bis)` und `kais_setzen` (Engpass); **neu, vorläufig:** `wartend_setzen(linie, richtung, teu)` für eigene Ladung nach Wegplan (Open Question 3); ein **Zufallsprotokoll** (jeder Aufruf von `zufall_wert` mit Quelle und Ereignisart); ein **Aufrufprotokoll** für `kommando_pruefen` und `kauf_vorpruefen` je Zug; ein **Leseprotokoll** jedes Lesesicht-Zugriffs der KI mit Besitzer-Parameter.
- **Doubles:** `KI-Double` gibt Kommandos als Besitzer 2 zu vorgegebenen Sekunden, nur zum Aufbau von Zuständen, neben der echten KI. `SR-Double` aus Investitionen und Netzstile.
- **Szenarien:** **`KI-Kette`**: `KI-Welt`, `aufkommen` 0; `KI-Double` gibt bei +100 `region_erschliessen(4)` und bei +200 `takt_setzen(20 971 520, 2)`; bei +300 setzt ein Seam die `kasse` von Besitzer 2 auf 30 000 000 und legt Welt-Ladung an: 70 TEU an 7 mit Ziel 5 und 50 TEU an 5 mit Ziel 7. **`KI-Lauf`**: `KI-Welt` mit den Startwerten von Fracht und Nachfrage, festem `welt_seed`, 8 Tage ohne Kommandos von Besitzer 1. **`IN`**: wie in Investitionen und Netzstile, aber mit echter KI; der Kauf des `KI-Double` an Tag 3 entfällt; ein Seam setzt bei +100 die `kasse` von Besitzer 1 auf 40 000 000, weil 10 000 000 seine vier Käufe (6 000 000 + 2 000 000 + 3 000 000 + 7 200 000) nicht tragen; die `kasse` der KI bleibt unberührt.
- **Ablage:** Logic in `tests/unit/ki/`, Integration in `tests/integration/ki/` (Anpassung 2026-12-20, vom Nutzer freigegeben: Pfade an ADR-0005 §14 angeglichen; Fixtures liegen in `tests/fixtures/ki-reederei/`). Visual- und UI-Nachweise sind Screenshots in `production/qa/evidence/`, aufgenommen mit `playwright@claude-plugins-official` im Web-Build bei 390 × 844 im Hochformat.

**Zeitpunkt des Zugs (Regel 3, `ki_naechster_zug`)**

- **AC-1** (Logic) **GIVEN** `KI0`, **WHEN** das KI-Konto bei +0, +3599 beziehungsweise +3600 angelegt wird, **THEN** liegt der erste `ki_zug` bei +3600, +3600 beziehungsweise +7200, mit Phase 60 und Quelle `q(K2)`. Bei `t_anlage` 1 794 097 234 liegt er bei 1 794 099 600, der nächste bei 1 794 103 200. Ein erster Zug in der Anlagesekunde kommt nie vor.
- **AC-50** (Logic, Regel 3; Entscheidung des Nutzers 2026-12-24, neuer Einstieg) **GIVEN** `KI0` und `vorlauf_s` 9 750 beziehungsweise 10 800, **WHEN** das KI-Konto bei +0 angelegt wird, **THEN** liegt der erste `ki_zug` bei +10 800 beziehungsweise +14 400, der nächste 3600 s später, und bis zum Ende des Vorlaufs steht kein Kommando im Log. `KI0` nennt keinen Vorlauf; alle anderen Kriterien rechnen mit `vorlauf_s` 0.
- **AC-2** (Logic) **GIVEN** `KI-Welt` mit Anlage bei +0, **WHEN** der Kern bis +86 400 rechnet, **THEN** gibt es genau 24 `ki_zug` (+3600, +7200 … +86 400); jeder plant genau einen Nachfolger 3600 s später. In der Sekunde +21 600 läuft der `stichtag` (Phase 50) vor dem `ki_zug` (Phase 60), dieser vor jedem Spielerkommando (Phase 255).
- **AC-3** (Logic, Regeldatenwechsel) **GIVEN** `KI-Welt`, **WHEN** bei +5000 Regeldaten mit `ki_takt_s` 7200 geladen werden, **THEN** bleibt der Zug +7200 bestehen; die nächsten liegen bei +14 400, +21 600 und +28 800.

**Besitz und Start (Regeln 1, 2)**

- **AC-4** (Logic; erfüllt Investitionen AC-22 für Besitzer 2) **GIVEN** `KI-Welt`, `KI0` und `IN0`, **WHEN** die Welt bei +0 entsteht, **THEN** hat Besitzer 2: `kasse` 10 000 000 (gleich dem `startkapital` von Besitzer 1, ohne Bonus, ohne Kaufzeile), `schuld` 0; Region 3 erschlossen; Linie [5, 6] auf Stufe 0 (86 400 s) mit `quelle` 20 971 520; einen K mit `quelle` 20 971 521, der Linie zugeteilt und seit +0 von Hafen 5 aus in Fahrt, mit `IN0-Start` statt `IN0` mit einem Posten über 120 TEU nach Hafen 6 an Bord wie Besitzer 1; Grundsätze `zuerst_da`, `aelteste`, `voll_laden`; Schlüssel `ki` mit `grundsatz_seit` (Beim Laden 0, Bei Stau 0). E ist 0, keine Eingriffs-ID ist verbraucht.
- **AC-5** (Logic, Ersatzhafen) **GIVEN** `KI-Welt` und Besitzer 1 mit Heimathafen 6 (Region 3), **WHEN** die Welt bei +0 entsteht, **THEN** hat Besitzer 2 den Heimathafen 1: Region 1 erschlossen, Linie [1, 2] (65 sm) mit `quelle` 20 971 520, ein K mit 20 971 521 an Hafen 1. Besitzer 1 hat Region 3 und die Linie [6, 5]. Die KI-Regeln bleiben unverändert.
- **AC-6** (Logic, Ladeprüfung) **GIVEN** `KI0`, **WHEN** je ein Wert geändert geladen wird, **THEN** gilt die Spalte; eine Ablehnung lässt das Laden scheitern, die alten Regeldaten bleiben gültig.

| Wert | angenommen | abgelehnt |
| ---- | ---- | ---- |
| `ki_takt_s` | 1800, 3600, 7200, 86 400 | 1200 (unter 1800), 5000 (kein Teiler), 172 800 |
| `ki_schwelle_teu` | 1, 600 | 0, 601 (über `deckel_teu`) |
| `ki_last_pm` | 500, 2000 | 499, 2001 (über 1000 · 600 / 300) |
| `ki_hochsee_sm` | 100, 1001 | 99, 1002 |
| `ki_ruhe_s` | 21 600, 604 800 | 21 599, 604 801 |
| `ki_reserve_tage` | 0, 10 | 11 |
| `ki_heimathaefen` | [2 → 5] | ein Hafen in `IN-Solo` (Region mit nur einem Hafen) |
| `ki_heimathafen_ersatz` | 1 | 6 (dieselbe Region wie `ki_heimathafen`) |

- **AC-7** (Config) **GIVEN** die Regeldaten-Datei des MVP, **WHEN** der Smoke-Check sie lädt, **THEN** enthält sie die neun `KI0`-Schlüssel mit den Startwerten; die sieben Zahlenwerte und `ki_heimathaefen` sind Klasse A, `ki_name` ist Klasse B (Anpassung 2026-12-20, vom Nutzer freigegeben: Zählung „acht“ auf „sieben“ Zahlenwerte berichtigt, zusammen neun Schlüssel). `ki_zug_us` steht nicht in den Regeldaten, es ist eine Messgröße der Klasse B.

**Prüfleiter S1 bis S8 (Regeln 5 bis 7) und Formeln**

- **AC-8** (Logic, S7, erster Zug) **GIVEN** `KI-Welt` ohne Ladung, **WHEN** der Zug +3600 läuft, **THEN** gibt er `region_erschliessen(4)`; S1 bis S6 greifen nicht. Bedingung 6 000 000 + 1 600 000 ≤ 10 000 000. Das Aufrufprotokoll zeigt genau 1 `kauf_vorpruefen` und 1 `kommando_pruefen`. Am Sekundenende ist `kasse` 4 000 000. Region 1 liegt mit 150 sm am nächsten, wird aber als Heimatregion von Besitzer 1 übergangen; Region 5 verliert den Gleichstand bei 220 sm durch die größere Kennung.
- **AC-9** (Logic, S7-Reihenfolge, alle erschlossen) **GIVEN** `KI-Welt` ohne Ladung und einen Seam, der die `kasse` von Besitzer 2 bei +100 auf 200 000 000 setzt, **WHEN** die Züge +3600 bis +21 600 laufen, **THEN** geben sie nacheinander `region_erschliessen` für die Regionen 4, 5, 2, 6 und 1 zu 6 000 000, 10 800 000, 19 440 000, 34 992 000 und 62 985 600; bei +18 000 ist `kasse` 65 782 400; der Zug +21 600 gibt kein Kommando.
- **AC-10** (Logic, S7 und S8 nicht gedeckt) **GIVEN** `KI-Welt` nach AC-8, **WHEN** der Zug +7200 läuft, **THEN** ist er Ruhe: S7 braucht 10 800 000 + 1 600 000 > 4 000 000, die Lücke 8 400 000 übersteigt den freien Rahmen 3 600 000.
- **AC-11** (Logic, S6, `offen`, Schwelle) **GIVEN** `KI-Welt` nach AC-8, einen Seam bei +3700 mit `kasse` 30 000 000, Welt-Ladung 70 TEU an 7 mit Ziel 5 und x TEU an 5 mit Ziel 7, dazu 500 TEU Welt-Ladung an 7 mit Ziel 6 und 500 TEU Ladung von Besitzer 1 an 7 mit Ziel 5 (beide zählen nicht), **WHEN** der Zug +7200 läuft, **THEN** gilt: bei x = 49 ist `offen(7)` 119, S6 greift nicht, S7 gibt `region_erschliessen(5)`; bei x = 50 ist `offen(7)` 120 (≥), der Zug gibt `linie_kaufen([5, 7], 0)` mit `quelle` 20 971 522, `kasse` danach 28 000 000.
- **AC-12** (Logic, S6-Wahl, Klasse, kein Rückfall) **GIVEN** `KI-Welt` mit den Regionen 4 und 5 erschlossen (Züge +3600 und +7200, dazwischen bei +3700 ein Seam auf `kasse` 30 000 000, danach `kasse` 19 200 000) und Welt-Ladung ab +7300, **WHEN** der Zug +10 800 läuft, **THEN** gilt: a) `offen(7)` 150, `offen(8)` 200: `linie_kaufen([5, 8], 0)`; b) `offen(7)` 150, `offen(9)` 150 (beide 220 sm): `linie_kaufen([5, 7], 0)` nach kleinerer Kennung; c) `offen(7)` 150, `offen(8)` 150: `linie_kaufen([5, 7], 0)` nach kürzerer Distanz; d) `offen(10)` 200, `offen(7)` 150: Ziel 10 mit 400 sm, also H; 27 600 000 sind nicht gedeckt, S7 greift nicht (S6 hat ein Ziel), die S8-Lücke 8 400 000 übersteigt 3 600 000: Ruhe, kein Rückfall auf 7; e) wie d mit Seam `kasse` 27 600 000: `linie_kaufen([5, 10], 0)`, `kasse` danach 25 600 000; mit 27 599 999 folgt `kredit_aufnehmen(1)`.
- **AC-13** (Logic, Hub, Regel 6) **GIVEN** `KI-Welt`, alle Regionen von Besitzer 2 erschlossen, `kasse` 100 000 000, Welt-Ladung je 150 TEU zwischen 5 und 10 sowie zwischen 7 und 10, und vom `KI-Double` gekaufte Linien, jede auf Stufe 0 mit so vielen zugeteilten Schiffen, wie `schiffe_bedarf` verlangt (Fehlbestand 0), ohne freies Schiff, ohne Engpass und ohne wartende eigene Ladung; S1 bis S5 greifen also nicht, **WHEN** der nächste Zug läuft, **THEN** gilt: bei [5, 6], [7, 8], [7, 9] ist der Hub 7 → `linie_kaufen([7, 10], 0)`; bei [5, 6], [5, 7], [7, 8] stehen 5 und 7 mit je 2 Linien gleich, der Heimathafen gewinnt → `linie_kaufen([5, 10], 0)`; bei [5, 6], [7, 8], [7, 11], [9, 8], [9, 11] stehen 7, 8, 9 und 11 gleich, die kleinere Kennung gewinnt → `linie_kaufen([7, 10], 0)`.
- **AC-14** (Logic, `ki_klasse`) **GIVEN** `KI0`, **WHEN** `ki_klasse` rechnet, **THEN** ergeben 399 sm K und 400 sm H; mit `ki_hochsee_sm` 1001 ergeben 1000 sm K, mit 100 ergeben 100 sm H. Im Spiel kauft S4 für [5, 8] `schiff_kaufen(5, K)` und für [5, 10] `schiff_kaufen(5, H)`.
- **AC-15** (Logic, S4, S1, S6, Regel 4) **GIVEN** `KI-Kette`, **WHEN** die Züge +3600 bis +18 000 laufen, **THEN** gilt in dieser Reihenfolge (jeder Zug genau ein Kommando; das bei +3600 gekaufte Schiff wird erst bei +7200 zugeteilt):

| Zug | Kommando | Rechnung | `kasse` danach |
| ---- | ---- | ---- | ---- |
| +3600 | `schiff_kaufen(5, K)`, `quelle` 20 971 522 | [5, 6] auf Stufe 2: Bedarf 2, zugeteilt 1, frei 0; 7 200 000 + 1 600 000 ≤ 30 000 000 | 22 800 000 |
| +7200 | `schiffszahl_setzen(20 971 520, 2)` | S1: frei 1, Fehlbestand 1 | 22 800 000 |
| +10 800 | `linie_kaufen([5, 7], 0)`, `quelle` 20 971 523 | S6: `offen(7)` 120; 9 200 000 + 3 200 000 | 20 800 000 |
| +14 400 | `schiff_kaufen(5, K)`, `quelle` 20 971 524 | S4: 220 sm < 400; 7 200 000 + 3 200 000 | 13 600 000 |
| +18 000 | `schiffszahl_setzen(20 971 523, 1)` | S1 | 13 600 000 |

- **AC-16** (Logic, S1, `fehlbestand`, `ki_soll`) **GIVEN** Linien und Schiffe von Besitzer 2 über das `KI-Double`, **WHEN** S1 rechnet, **THEN** gilt: Bedarf 2, zugeteilt 1, frei 3 → Fehlbestand 1, Soll 2; Bedarf 5, zugeteilt 1, frei 2 → Fehlbestand 4, Soll 3; Bedarf 1, zugeteilt 3, frei 2 → Fehlbestand 0, S1 greift nicht, das Soll sinkt nicht; zwei Linien mit Fehlbestand 2 (`quelle` 20 971 520 und 20 971 523) und frei 1 → `schiffszahl_setzen(20 971 520, zugeteilt + 1)`. `soll_unveraendert` und `zu_wenig_schiffe` kommen nie vor.
- **AC-17** (Logic, S5, `ki_last_teu`; vorläufig: Seam `wartend_setzen`, Open Question 3) **GIVEN** `KI-Welt` und die Linie [5, 6] (K, Stufe 0, `im_takt`), **WHEN** ein Zug mit wartenden TEU nach eigenem Wegplan in Richtung 5 → 6 läuft, **THEN** greift S5 bei 179 TEU nicht und gibt bei 180 TEU `takt_setzen(20 971 520, 1)`; auf Stufe 3 oder in einer anderen Lage als `im_takt` greift S5 nicht; bei zwei Linien mit 180 und 200 TEU bekommt die mit 200 das Kommando, bei Gleichstand die kleinere `quelle`. Die Formel ergibt 180 (K, 1500), 450 (H, 1500), 60 (K, 500), 600 (H, 2000); eine H-Linie greift bei 449 nicht, bei 450 schon.
- **AC-18** (Logic, S2 Bei Stau, S3, S8) **GIVEN** `KI-Welt`, ab +3500 einen erzwungenen Kai-Engpass an Hafen 5 (kais 1) und Seam `kasse` 4 599 999 bei +3500, **WHEN** die Züge +3600 bis +10 800 laufen, **THEN** gilt: +3600: S3 ist nicht gedeckt (3 000 000 + 1 600 000), S2 gibt `grundsatz_setzen(bei_stau, kurz_laden)`, `grundsatz_seit` (Bei Stau) wird +3600; +7200: S2 greift nicht (Fach steht schon auf `kurz_laden`, kein `kommando_pruefen` dafür), S3 und S7 sind nicht gedeckt, S8 gibt für den ersten solchen Kauf (S3) `kredit_aufnehmen(1)`; +10 800: S3 gibt `kai_kaufen(5, 2)`, `kasse` danach 1 600 000.
- **AC-19** (Logic, S2 Beim Laden, Reihenfolge, Am Kai) **GIVEN** `KI-Welt` mit erzwungenem Kai-Engpass an 5 bei kais 4 (`kais_max`) und einem Engpass mit Grund Umstieg ab +3500, **WHEN** die Züge +3600 und +7200 laufen, **THEN** gibt +3600 `grundsatz_setzen(bei_stau, kurz_laden)` und +7200 `grundsatz_setzen(beim_laden, direkt)`; je Zug ändert sich höchstens ein Fach. Über 8 Tage `KI-Lauf` gibt die KI nie `grundsatz_setzen(am_kai, …)`.
- **AC-20** (Logic, `ki_ruhe_s`) **GIVEN** `KI-Welt`, `kais` an 5 per Seam auf 4 und einen Kai-Engpass an 5 von +25 000 bis +54 000, **WHEN** die Züge bis +111 600 laufen, **THEN** gibt +25 200 `grundsatz_setzen(bei_stau, kurz_laden)` (`grundsatz_seit` 1 794 121 200); die Züge +57 600 bis +108 000 nehmen die Wahl nicht zurück (bei +108 000 erst 82 800 s); +111 600 gibt `grundsatz_setzen(bei_stau, voll_laden)` (86 400 s, ≥).
- **AC-21** (Logic, `ki_reserve`) **GIVEN** `KI0`, **WHEN** `ki_reserve` rechnet, **THEN** ergibt 1 K 1 600 000; 2 K und 1 H 8 400 000; `ki_reserve_tage` 0 ergibt 0; 150 H bei 10 Tagen 3 900 000 000 ohne Überlauf. Im Spiel greift S4 mit Flotte 1 K bei `kasse` 8 800 000 und bei 8 799 999 nicht; das gerade gekaufte Schiff zählt nicht mit.
- **AC-22** (Logic, `kredit_luecke`) **GIVEN** `KI-Welt` nach AC-8 (Flotte 1 K, Rahmen 3 600 000, `schuld` 0) und bei +3700 `offen(7)` 120 per Seam, **WHEN** der Zug +7200 mit per Seam gesetzter `kasse` läuft, **THEN** gilt: 7 300 000 → `kredit_aufnehmen(3 500 000)`; 7 200 000 → `kredit_aufnehmen(3 600 000)` (Lücke gleich Rahmen); 7 199 999 → Lücke 3 600 001, Ruhe; 4 000 000 → Lücke 6 800 000, Ruhe. Im Fall 7 200 000 gibt der Zug +10 800 `linie_kaufen([5, 7], 0)`, `kasse` danach 8 800 000. `rahmen_ueberschritten` kommt nie vor, es gibt keinen Teilkredit.
- **AC-23** (Logic, Kredit ohne Ziel) **GIVEN** den Fall 7 300 000 aus AC-22 (bei +7200 `kasse` 10 800 000, `schuld` 3 500 000) und einen Seam, der bei +7300 die Ladung an 5 und 7 entfernt, **WHEN** die Züge +10 800 bis +18 000 laufen, **THEN** ist jeder Ruhe: S6 hat kein Ziel, S7 braucht 12 400 000 > 10 800 000, die S8-Lücke 1 600 000 übersteigt den freien Rahmen 100 000. Die KI gibt kein `kredit_tilgen`; getilgt wird nur am Stichtag +21 600 nach Wirtschaft Regel 9.
- **AC-24** (Logic, Dispo; vorläufig: Betriebskosten-Formel der Wirtschaft, Open Question 5) **GIVEN** `KI-Welt` mit `ki_reserve_tage` 0, Kai-Engpass an 5 (kais 1) und Bei Stau schon auf `kurz_laden` (vom `KI-Double` bei +100), **WHEN** der Zug +3600 läuft, **THEN** gilt je per Seam gesetzter `kasse`: bei −1 ist das Konto im Dispo, es folgen Ruhe, 0 `kauf_vorpruefen`, kein `kredit_aufnehmen`; bei 0 folgt `kredit_aufnehmen(3 000 000)`. **GIVEN** Szenario `IN`, **THEN** ist `kasse` bei +3600 4 000 000, nach +21 600 3 800 000, nach +410 400 200 000 und nach +453 600 −200 000; die 43 Züge von +453 600 bis +604 800 geben nur Kommandos aus S1, S2 oder S5 oder Ruhe.
- **AC-25** (Logic, Stichtag in derselben Sekunde) **GIVEN** `KI-Welt` nach AC-8 und einen Seam bei +20 000, **WHEN** der Stichtag +21 600 (Betriebskosten −200 000) und der Zug +21 600 laufen, **THEN** sieht der Zug bei gesetzten 12 600 000 die Kasse 12 400 000 und gibt `region_erschliessen(5)`, `kasse` danach 1 600 000; bei gesetzten 12 599 999 sieht er 12 399 999 und gibt `kredit_aufnehmen(1)`, der Zug +25 200 gibt dann `region_erschliessen(5)`. Kein Kauf der KI scheitert in der wiederholten Prüfung.
- **AC-26** (Logic, Grenzen erreicht) **GIVEN** `KI-Welt` mit 12 Linien von Besitzer 2, `kais` 4 an allen ihren Häfen, 150 Schiffen, allen Regionen erschlossen, `offen` 500 an einem freien Ziel und `kasse` 1 000 000 000 (über `ki_reserve` der 150 Schiffe, 240 000 000, damit kein Kauf schon an der Reserve scheitert), **WHEN** 24 Züge laufen, **THEN** gibt kein Zug `linie_kaufen`, `kai_kaufen`, `schiff_kaufen`, `region_erschliessen` oder `kredit_aufnehmen`; jedes Kommando stammt aus S1, S2 oder S5; E bleibt unverändert.
- **AC-27** (Logic, Prüfung abgelehnt) **GIVEN** `KI-Kette` mit `SR-Double`, das für `schiff_anlegen` `flotte_max` liefert, **WHEN** der Zug +3600 läuft, **THEN** wird S4 abgelehnt und die Leiter geht weiter: S6 gibt `linie_kaufen([5, 7], 0)` mit `quelle` 20 971 522 (die Ablehnung verbraucht keinen Zähler). Das Log enthält kein `schiff_kaufen` von Besitzer 2; E bleibt unverändert.
- **AC-28** (Logic, Regel 10) **GIVEN** `KI-Kette` und einen Seam, der in der Sekunde +3600 nach Phase 60 und vor dem Sekundenende `kasse` 7 199 999 setzt, **WHEN** die Sekunde endet, **THEN** entsteht kein Schiff und keine Kaufzeile; `kasse` bleibt 7 199 999, E bleibt unverändert.
- **AC-29** (Logic, Regel 8) **GIVEN** die Läufe aus `KI-Lauf`, `KI-Kette` und AC-18 bis AC-26, **WHEN** das Log von Besitzer 2 gelesen wird, **THEN** enthält es kein `linie_aufloesen`, kein `kredit_tilgen`, kein `grundsatz_setzen(am_kai, …)` und kein `schiffszahl_setzen` mit einem Soll unter dem aktuellen `schiffe_zugeteilt`.

**Determinismus, Nachholen, Fork und Kontrollverlauf (Regel 9, Kern)**

- **AC-30** (Logic, Regel 9) **GIVEN** `KI-Lauf`, **WHEN** er zweimal läuft, **THEN** ergeben beide dieselbe Folge von KI-Kommandos (Zeitstempel, Art, Nutzdaten, Log-Index) und dasselbe P; das Zufallsprotokoll zählt während aller 192 `ki_zug` 0 Aufrufe; der letzte Zufallsindex bleibt für jede Ereignisart mit Quelle `q(K2)` bei −1.
- **AC-31** (Integration, Unabhängigkeit von Anwesenheit, Säule 4) **GIVEN** `KI-Lauf`, **WHEN** er einmal live bis +691 200 läuft und einmal ab einem Spielstand bei +0 per Nachholen in Zeitscheiben, **THEN** enthalten beide genau 192 Züge (+3600 bis einschließlich +691 200), dieselbe KI-Kommandofolge und dasselbe P; dasselbe gilt für eine dritte Variante mit Tab-Schließen bei +100 000 und +400 000.
- **AC-32** (Logic; erfüllt Kern AC-19 für die echte KI) **GIVEN** `KI-Kette`, **WHEN** der Kern von +3000 bis zur Uhr +10 000 pausiert und danach nachholt, **THEN** läuft in Laden und Pausiert kein `ki_zug`; das Nachholen gibt bei +3600 und +7200 dieselben Kommandos wie AC-15; KI-Kommandos werden in Nachholen und Live angenommen, ein Kommando von Besitzer 1 im Nachholen bekommt `nicht_live` ohne Vormerkung.
- **AC-33** (Logic; erfüllt Kern AC-57) **GIVEN** Szenario `IN` mit echter KI, **WHEN** die Sekunde +3600 läuft, **THEN** gibt die KI `region_erschliessen(2)` (in `IN-Welt` stehen die Regionen 2, 4, 5 und 6 bei 100 sm gleich, Region 1 kommt zuletzt); ihr Log-Index liegt vor dem von `region_erschliessen(2)` des Besitzers 1 in derselben Sekunde; beide Käufe wirken.
- **AC-34** (Logic; erfüllt Kern AC-34 und Regel 9 im Prognose-Fork) **GIVEN** `KI-Kette` live bei +3000, **WHEN** ein Fork bis +18 000 rechnet und verworfen wird, **THEN** enthält der Fork dieselben fünf KI-Kommandos wie AC-15 (bei `aufkommen` 0 hängt die KI nicht vom `prognose_seed` ab); ein zweiter Fork mit demselben Startzustand und Seed ergibt dieselben Kommandos; Log-Länge, Ereignisstrom und E des Hauptverlaufs bleiben unverändert.
- **AC-35** (Integration; erfüllt Kern AC-35 und AC-36 mit echter KI und Nachweis AC-58; vorläufig: Fixture `KV-1`) **GIVEN** `KI-Welt` mit Region 4 bei +3600 und Seam `kasse` 20 000 000 bei +3700, Welt-Ladung 140 TEU an 7 mit Ziel 5, einen Eingriff X von Besitzer 1 (ID 1, `takt_setzen` auf seiner Startlinie) bei +4000, dessen Wirkung ein Seam nur im Hauptverlauf nachbildet: bei +5000 setzt er die Welt-Ladung an 7 auf 100 TEU (40 TEU geladen), und keinen Erklärwert über `ursache_min_pm`, **WHEN** der Kontrollverlauf ohne X rechnet, **THEN** ist im Hauptverlauf `offen(7)` bei +7200 100 und die KI gibt `region_erschliessen(5)`; im Kontrollverlauf ist `offen(7)` 140 und die KI gibt `linie_kaufen([5, 7], 0)`, abweichend vom Log; je Sekunde laufen die neu berechneten KI-Kommandos vor den übernommenen Spielerkommandos; E bleibt unverändert; der Nachweis hat `ursache` 0, der Satz nennt nur das Was.
- **AC-36** (Logic; erfüllt Kern AC-55) **GIVEN** `KI-Kette` und `schiff_kaufen(1, K)` von Besitzer 1 bei +3000 (`quelle` 8 388 608), **WHEN** ein Kontrollverlauf ohne dieses Kommando rechnet, **THEN** haben die KI-Objekte in beiden Verläufen dieselbe `quelle` (Schiff 20 971 522, Linie 20 971 523, Schiff 20 971 524); die KI zieht in beiden keinen Zufall, „dieselbe Ziehung“ ist für sie leer.
- **AC-37** (Logic, Laufnummern erschöpft) **GIVEN** Besitzer 2 hat Laufnummer 2^23 − 1 seines Bereichs 1 vergeben (letzte `quelle` 25 165 823) und S4 möchte kaufen, **WHEN** der Zug läuft, **THEN** lehnt `kommando_pruefen` mit `quelle_erschoepft` ab, es entsteht kein Stammobjekt, die Leiter läuft weiter (etwa S7), E bleibt unverändert.
- **AC-38** (Logic, Stufe 1) **GIVEN** die Besitzer 2, 3 und 4 mit Konten `q(K2)` < `q(K3)` < `q(K4)` und `ki_heimathaefen` [2 → 5, 3 → 7, 4 → 9], **WHEN** die Sekunde +3600 läuft, **THEN** laufen drei `ki_zug` in der Reihenfolge 2, 3, 4; jeder gibt höchstens ein Kommando; die Log-Indizes steigen in derselben Reihenfolge; je Besitzer gibt es höchstens ein Kaufkommando.

**Querschnitt zu anderen GDDs**

- **AC-39** (Integration; erfüllt Liniennetz und Takt AC-92 und den zweiten Teil von Investitionen AC-10) **GIVEN** echten Kern, Liniennetz, Schiffe, Fracht, Wirtschaft und Investitionen, **WHEN** Szenario `IN` 7 Tage, `KI-Kette` bis +18 000 und `KI-Lauf` 8 Tage laufen, **THEN** enthält in jedem Lauf das Log je Sekunde höchstens ein Kaufkommando von Besitzer 2; in `IN` genau eines bei +3600; in `KI-Kette` drei bei +3600, +10 800 und +14 400 mit nur Nicht-Käufen dazwischen; kein Kauf der KI bleibt ohne Wirkung.
- **AC-40** (Logic; erfüllt Investitionen AC-11 mit echter KI) **GIVEN** `KI-Kette`, **WHEN** die KI bei +3600 ihr erstes Stammobjekt kauft, **THEN** hat es die `quelle` 20 971 522, und die Nutzdaten des Log-Eintrags enthalten sie. `region_erschliessen` aus AC-8 vergibt keine `quelle`; die erste Linie in AC-11 hat deshalb ebenfalls 20 971 522.
- **AC-41** (Logic; erfüllt Brennpunkte AC-7, Prognose AC-4, Nachweis AC-29 und AC-49) **GIVEN** `KI-Kette`, bei +3000 `region_erschliessen(2)` von Besitzer 1 (Hafen 3 liegt in Region 2) und bei +7300 `linie_kaufen([1, 3], 0)` von Besitzer 1, **WHEN** Log, Brennpunkte, Prognose und Nachweis gelesen werden, **THEN** tragen alle fünf KI-Kommandos die Eingriffs-ID 0; `schiffszahl_setzen(20 971 520, 2)` erscheint nicht in der Maßnahmenliste von Besitzer 1; Prognose startet für KI-Kommandos 0 Läufe (`Kern-Double` zählt 0 Forks); der Nachweis legt für KI-Kommandos keinen Eintrag an; das Kommando von Besitzer 1 trägt eine ID ungleich 0.
- **AC-42** (Logic, Regel 8; erfüllt Brennpunkte AC-30) **GIVEN** `KI-Lauf` und das Leseprotokoll, **WHEN** die 24 Züge des ersten Tages laufen, **THEN** nennt jeder Lesezugriff der KI Besitzer 2 oder 0 (Welt-Ladung), einzige Ausnahme ist die Heimatregion von Besitzer 1; es gibt keinen Zugriff auf Prognose, Nachweis, Besuche oder Anwesenheit; die Brennpunkt-Liste von Besitzer 1 ist vor und nach jedem Zug gleich. Ist die Heimatregion von Besitzer 1 leer, bleibt es bei diesem einen Lesezugriff (AC-49).
- **AC-43** (Logic, Regel 11, fehlender Schlüssel `ki`) **GIVEN** den Lauf aus AC-20, **WHEN** er bei +60 000 gespeichert, geladen und fortgesetzt wird, **THEN** enthält der Schlüssel `ki` v1 `grundsatz_seit` (Bei Stau 1 794 121 200, Beim Laden 0), die Rücknahme kommt genau bei +111 600 und P ist gleich wie im ungeteilten Lauf. **GIVEN** denselben Spielstand ohne Schlüssel `ki`, **THEN** setzt die Migration 0, und schon der erste Zug nach dem Laden nimmt `kurz_laden` zurück. **GIVEN** eine Welt ohne KI-Konto, **THEN** wird in 24 h kein `ki_zug` geplant und kein Besitzer 2 entsteht.
- **AC-49** (Logic, Edge Case leere Heimatregion; Gegenstück zu AC-8) **GIVEN** `KI-Welt` ohne Ladung und ein Double der Lesesicht `identitaet_lesen()`, das für Besitzer 1 `heimatregion` leer liefert, **WHEN** der Zug +3600 läuft, **THEN** gibt er `region_erschliessen(1)`, weil Region 1 mit 150 sm am nächsten liegt und nicht mehr übergangen wird; am Sekundenende ist `kasse` 4 000 000; das Leseprotokoll zeigt für Besitzer 1 nur den Zugriff auf `heimatregion`.

**Rechenbudget**

- **AC-44** (Logic) **GIVEN** alle Läufe aus AC-8 bis AC-43 und das Aufrufprotokoll, **WHEN** je Zug gezählt wird, **THEN** ruft kein Zug mehr als 8 `kommando_pruefen` und mehr als 4 `kauf_vorpruefen`; die KI erzeugt je Sekunde höchstens `besitzer_ki` Ereignisse und je Tag genau 86 400 / `ki_takt_s` = 24 je KI-Besitzer.
- **AC-45** (Integration, Performance; vorläufig bis zum Zeitraffer-Spike) **GIVEN** Fixture `KI-Voll` (12 KI-Linien, 12 Häfen) auf dem Referenzgerät des Kernbudgets (`q_ns` 11 574) im Web-Build, **WHEN** 8 Tage nachgeholt werden (192 Züge), **THEN** liegt das 99. Perzentil von `ki_zug_us` unter `c_max_us`, und kein einzelner Zug überschreitet `c_max_us`. Planwert sind ein 99. Perzentil ≤ 380 µs und eine Summe ≤ 72 960 µs; ein 99. Perzentil zwischen 380 µs und `c_max_us` ist im Messbau eine Warnung, kein Fehlschlag. Ein Zug über `c_max_us` lässt den Messbau durchfallen und ist ein Befund für `technical-director`. Eine automatische Änderung gibt es nicht.

**Visual und UI**

- **AC-46** (Visual) **GIVEN** den Web-Build mit dem Zustand nach AC-15 (KI-Linien [5, 6] und [5, 7]) und einer Linie von Besitzer 1, **WHEN** die Karte bei 390 × 844 gezeigt wird, **THEN** hat der Mittelpixel jeder KI-Linie `#9C9888` und die KI-Linie ist 2 dp breit, die eigene Route 3 bis 5 dp (Karte und Netzdarstellung, Regel 8, Ebenen 3 und 4; Open Question 6); die KI-Rümpfe haben die gedämpfte Knochenweiß-Stufe; an KI-Linien gibt es kein Zinnober, kein Messing und keine Nachweis-Kerbe. Nachweis: `production/qa/evidence/ki-reederei-fremd1-[datum].png` mit Freigabe der Lead-Rolle.
- **AC-47** (UI) **GIVEN** denselben Zustand, **WHEN** eine KI-Linie angetippt wird, **THEN** zeigt die Infokarte „Südkreuz“, die Hafenfolge „Santos – Dakar“, Takt und Schiffszahl und wörtlich „Fremde Linie. Keine Maßnahmen, keine Prognose. Welt-Ladung lädt, wer zuerst kommt.“; Playwright zählt in der Karte 0 Elemente mit der Rolle `button`. Nachweis: `production/qa/evidence/ki-reederei-infokarte-[datum].png`.
- **AC-48** (UI) **GIVEN** den Lauf AC-22 im Fall 7 200 000 (`region_erschliessen(4)`, `kredit_aufnehmen`, `linie_kaufen([5, 7], 0)`), **WHEN** das Logbuch geöffnet wird, **THEN** zeigt es genau zwei KI-Zeilen, „Südkreuz erschließt Afrika.“ und „Südkreuz eröffnet Santos – Dakar.“; für den Kredit gibt es keine Zeile. Nachweis: `production/qa/evidence/ki-reederei-logbuch-[datum].png`.

**Zahl der Kriterien:** 49, davon 40 Logic, 4 Integration (AC-31, AC-35, AC-39, AC-45), 1 Config (AC-7), 1 Visual (AC-46), 2 UI (AC-47, AC-48). Jede Regel 1 bis 11, jede Stufe S1 bis S8, jede Formel und jeder Edge Case hat mindestens ein Kriterium; „gleiche Hafenfolge bei Spieler und KI“ prüft Liniennetz und Takt (`linie_doppelt` je Besitzer).

## Open Questions

Offen seit 2026-11-16. Die Nummern sind die, auf die die Acceptance Criteria mit „vorläufig: Open Question n“ verweisen. „Bis“ nennt den Punkt im Plan, vor dem die Frage geklärt sein muss.

| Nr. | Frage | Zuständig | Bis | Hängt daran |
| ---- | ---- | ---- | ---- | ---- |
| 1 | ~~Welche `quelle` hat das KI-Konto, und welche Kennung bekommt die Ereignisart `ki_zug`?~~ Beantwortet durch ADR-0005 (Proposed, fest mit Accepted): `ki_zug` hat die Ereignisart-ID 30 und die Phase 60. Das Konto bekommt die reservierte letzte Laufnummer des Besitzers: `quelle = besitzer · 2^23 + (2^23 − 1)`, also 16 777 215 für Besitzer 1 und 25 165 823 für Besitzer 2 (= `q(K2)`). Kein Zähler vergibt diese Nummer, also verschiebt sich keine Start- und keine Kauf-`quelle`. | `technical-director` mit `systems-designer` | Beantwortet 2026-11-24 (ADR-0005, Proposed) | AC-1 und alle Kriterien mit `q(K2)` |
| 2 | Nachzug im Simulationskern: Ablehnungsgrund `quelle_erschoepft`, wenn der Bereich 1 der Laufnummern eines Besitzers erschöpft ist; die Leiter läuft weiter, ohne Fehlerzähler (Entscheidung des Nutzers, 2026-11-16). | `systems-designer` | erledigt 2026-11-16 | AC-37 |
| 3 | Seam in Fracht und Nachfrage: `wartend_setzen(linie, richtung, teu)` für eigene Ladung nach Wegplan. Fracht nennt bisher nur Seams für Welt-Ladung. | `qa-lead` mit `systems-designer` | vor den ersten KI-Tests | AC-17 |
| 4 | Nachzug in Wirtschaft und Abrechnung: Scheitert die wiederholte Prüfung eines KI-Kaufs, gibt es keine Wirkung und keinen Fehlerzähler (Investitionen und Netzstile Regel 3). Wirtschaft beschreibt Buchung, Dispo und Fehlerzähler + 1 und widerspricht sich dabei selbst. | `economy-designer` | erledigt 2026-11-16 | AC-28, Regel 10 |
| 5 | Betriebskosten und Dispo im Langlauf: AC-24 rechnet die Kasse von Szenario `IN` mit der Betriebskosten-Formel der Wirtschaft nach. Stimmen die Werte nach der Abrechnung je Stichtag und nach Zinsen, wenn Wirtschaft nachgezogen ist? | `economy-designer` | nach Open Question 4 | AC-24 |
| 6 | Breite der KI-Linie auf der Karte: Das GDD verlangt nur „schmaler als die eigene“. Das Maß legt Karte und Netzdarstellung fest. | `art-director` mit `ux-designer` | beantwortet 2026-11-16: 2 dp in Fremd 1 (Karte und Netzdarstellung, Regel 3) | AC-46 |
| 7 | Ist Santos–Durban in den echten Weltdaten unter 400 sm? Sonst braucht die zweite KI-Linie einen Hochseefrachter und kommt erst um Tag 30 (Edge Cases, Frühpfad). | `systems-designer` | beim Bau der Weltdaten | Frühpfad, Formel `ki_klasse` |
| 8 | Liegt die KI wirklich etwa 12 Tage hinter einem aktiven Spieler (Frühpfad)? Prüfen mit einem Langlauf im Spike oder im Playtest; erst dann `ki_schwelle_teu`, `ki_reserve_tage` und `ki_last_pm` nachstellen. Bestätigt der Langlauf den Rückstand, entscheidet der Nutzer bei Prüfpunkt A zwischen stärkerem Heimathafen und der Rolle „Kartenbelebung“ für den Test (Cross-Review D6). | `game-designer` | Prüfpunkt A | Säule 4, Rolle „Maßstab und Marktdruck“ |
| 9 | Messwert `ki_zug_us` auf dem Referenzgerät (Budget 380 µs je Zug, 9 ‰ der Rechenzeit). Ein Wert über `c_max_us` ist ein Befund; im MVP teilt die KI den Zug nicht vorsorglich, nach einem Befund entscheidet der `technical-director` (Formulas, ADR-0005 Abschnitt 11). | `performance-analyst` an `technical-director` | im Zeitraffer-Spike | AC-45 |
| 10 | Stufe 1 mit drei KI-Reedereien: Heimathäfen der Besitzer 3 und 4 in `ki_heimathaefen`, Wirkung auf `besitzer_anz` und `flotte_max` (bei vier Besitzern ergibt Schiffe und Reisen eine Obergrenze von 133 statt 150) und ob KI-Besitzer auch nach dem Weltstart entstehen können. | `game-designer` mit `systems-designer` | vor dem Design von Stufe 1 | AC-38, Regel 1 |
| 11 | Nachzüge in freigegebenen GDDs (Tabelle in Dependencies, dazu Open Question 2 und 4; der Systemindex ist erledigt). Jeder Nachzug braucht die Freigabe des Nutzers. | Nutzer, umgesetzt von `producer` | erledigt 2026-11-16 | Dependencies |
