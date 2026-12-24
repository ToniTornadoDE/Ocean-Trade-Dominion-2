# Schiffe und Reisen

> **Status**: Approved (Review vom 2026-11-12, vom Nutzer freigegeben; Empfehlungen des Reviews eingearbeitet)
> **Author**: Nutzer + Agenten
> **Last Updated**: 2026-12-24 (Regeln 2 und 5, AC-15, AC-35 und AC-49: Das Startschiff legt beladen ab; Kielwasser, Eröffnungsfahrt, Kisten der Ladung, Schaukeln, Ring bei Ankunft und Ablegen in Visual/Audio und Game Feel, AC-52; Entscheidung des Nutzers 2026-12-24, neuer Einstieg); zuvor 2026-12-23 (Verweis auf die Ausnahme für kurze Strecken bei der Dichte-Tabelle und in AC-50, Entscheidung des Nutzers 2026-12-23); zuvor 2026-12-22 (Regeln 2, 5 und 11, Zustandstabelle, AC-15 und AC-35: Das Startschiff legt bei der Gründung sofort ab, Entscheidung des Nutzers 2026-12-22); zuvor 2026-12-22 (Lesesicht um `t_abfahrt` ergänzt, AC-46; Entscheidung des Nutzers 2026-12-22 zur Zeitzeile); zuvor 2026-12-08 (UX-Nachzüge aus `panels.md` P1, P5, P8 und Z2 sowie `investieren.md` IV1, Entscheidungen des Nutzers 2026-12-07 und 2026-12-08); zuvor 2026-12-06 (Folge-Änderungen aus ADR-0001 bis ADR-0008, freigegeben vom Nutzer); zuvor 2026-11-23 (veraltete Vorläufig-Tags bereinigt, Gate-Check Lauf 3); zuvor 2026-11-22 (Warnungen aus dem Cross-Review: W8, A2, A7); zuvor 2026-11-22 (Tag-Liste: Entscheidung bis Kern-ADR offen; Status-Zellen „Designed“ auf Approved; zuvor 2026-11-21 (Nachzug Nachweis: Zähler `wartezeit_kai_s`, Regel 20, AC-63))
> **Last Verified**: 2026-11-09
> **Implements Pillar**: Säule 1 (Läuft von selbst)

## Summary

Schiffe und Reisen bewegt die Flotte zwischen den Häfen: Es teilt Schiffe Linien zu, rechnet Reise- und Liegezeiten, löscht und lädt am Kai und meldet Abfahrten an den Takt. Der Spieler steuert nur die Schiffszahl je Linie, nie ein einzelnes Schiff.

> **Quick reference** — Layer: `Core` · Priority: `MVP` · Key deps: `Simulationskern, Weltdaten, Liniennetz und Takt, Fracht und Nachfrage`

## Overview

Schiffe und Reisen bewegt die Flotte jeder Reederei. Ein Schiff gehört genau einem Besitzer, hat eine Klasse aus den Weltdaten und ist höchstens einer Linie zugeteilt, deren Hafenfolge es als Pendel immer wieder abfährt: Es legt an, löscht und lädt, holt an den Wendehäfen bei Liniennetz und Takt seine Abfahrtszeit ab, wartet bei Bedarf auf Reede und fährt den nächsten Abschnitt. Die Dauer jeder Fahrt ergibt sich aus Distanz und Geschwindigkeit; jede Etappe ist ein fest geplantes Ereignis im Simulationskern, deshalb dauern Reisen reale Stunden und laufen beim Nachholen genauso wie live. Das System legt fest, wie viel Ladung ein Schiff aufnimmt und wo es sie abgibt; welche Ladung wartet, kommt von Fracht und Nachfrage, in welcher Reihenfolge geladen wird, von Engpass und Grundsätze.

Einzelne Schiffe steuert niemand; Spieler und KI-Reederei teilen nur Schiffe Linien zu. Der Spieler erlebt das System als sichtbar fahrende Rümpfe in gleichmäßigem Abstand und als Schiffe, die über Nacht angekommen sind. Ohne dieses System gäbe es weder Transport noch Stau, und die Takte aus Liniennetz und Takt hätten nichts, das sie einhalten könnte.

## Player Fantasy

Der Spieler ist Reeder, nicht Kapitän. Er sieht seine Rümpfe in gleichmäßigem Abstand über die Karte ziehen und weiß: Das ist mein Takt, und er hält. Er greift nie nach einem einzelnen Schiff, sondern ändert eine Zahl, und Stunden später stehen die Schiffe dort, wo der Plan sie braucht. Das gewünschte Gefühl beim Öffnen am Morgen: „Über Nacht sind meine Schiffe angekommen, abgelegt und weitergefahren, ohne dass ich etwas tun musste.“ Ein Stau am Kai ist sichtbar, aber kein Alarm; er zeigt, wo das Netz eine neue Regel braucht (Säule 1).

## Detailed Design

`game-designer` und `systems-designer` nicht konsultiert — Lean-Modus. Geprüft im Design-Review vom 2026-11-12 (Lean, ohne Spezialisten).

### Core Rules

**Schiff**

1. Ein Schiff ist ein Stammobjekt (Simulationskern Regel 16) mit `quelle`, `besitzer`, `klasse`, `linie` (0 heißt unzugeteilt), `hafen`, `richtung`, `abschnitt`, `zustand`, `t_start`, `t_ankunft`, `t_abfahrt`, `planungsnummer`, `ausscheidend` und Liste der Posten. `abschnitt` ist der Index in der Hafenfolge, und `planungsnummer` beginnt bei 0. Eine Reise ist ein Bewegungsobjekt mit dem Schiff als Stammobjekt und gilt für genau einen Abschnitt von Hafen zu Hafen.
2. Neue Schiffe entstehen nur über `schiff_anlegen` an einem Hafen und sind zunächst unzugeteilt. `schiff_anlegen` ist kein eigenes Kommando, sondern Teilprüfung und Teilwirkung von `schiff_kaufen` aus Investitionen und Netzstile; das legt Ort, Erlaubnis und Preis (`kaufpreis` der Klasse) fest (Nachzug 2026-11-14). Einzige Ausnahme ist der Startzustand: Investitionen und Netzstile Regel 15 legt das Startschiff mit `schiff_anlegen` an und teilt es im selben Schritt mit `schiffszahl_setzen(linie, 1)` der Startlinie zu; dabei ruft Schiffe und Reisen `linie_bedient(linie, ja)` (Fracht und Nachfrage Regel 15), und das Startschiff legt sofort ab (Regel 5), mit dem Posten der Startladung an Bord, den Investitionen und Netzstile übergibt (Entscheidung des Nutzers 2026-12-24, neuer Einstieg). Der Aufbau ruft diese Teilwirkungen ohne Kommando-Log (Cross-Review W8).
3. Niemand steuert ein einzelnes Schiff, einen Zielhafen oder eine einzelne Abfahrt. Der einzige Hebel ist die Schiffszahl einer Linie (Entscheidung des Nutzers).

**Zuteilung**

4. `schiffszahl_setzen(linie, soll)` setzt die Zahl der zugeteilten Schiffe. Bei höherem Soll werden zuerst ausscheidende Schiffe dieser Linie zurückgeholt, nach aufsteigender `quelle`. Danach folgen unzugeteilte Schiffe desselben Besitzers, geordnet nach der kürzesten Distanz zum näheren Wendehafen (zum eigenen Hafen 0), bei Gleichstand nach aufsteigender `quelle`. Ausscheidende Schiffe zählen nicht in `schiffe_zugeteilt`; `soll_unveraendert` vergleicht mit diesem Wert. Steigt `schiffe_zugeteilt` einer Linie von 0 auf mindestens 1 oder fällt es auf 0, gleich aus welchem Grund, ruft Schiffe und Reisen im selben Schritt `linie_bedient(linie, ja/nein)` bei Fracht und Nachfrage.
5. Ein zugeteiltes Schiff fährt ohne Ladung per Direktfahrt zum näheren Wendehafen, bei gleicher Distanz zum ersten Hafen der Linie (Überführung). Liegt es dort schon, fragt es sofort den Kai an. Seine Richtung wird so gesetzt, als käme es auf der Linie an diesem Wendehafen an; der Wechsel in Regel 11 führt dann in die Linie hinein. Ein Schiff, das so neu an den Kai geht, hat eine volle Liegezeit. Einzige Ausnahme ist das Startschiff bei der Gründung (Investitionen und Netzstile Regel 15, Entscheidung des Nutzers 2026-12-22): Es fragt keinen Kai an und lädt nicht, sondern reserviert die Abfahrt in die Linie hinein und legt in der Gründungssekunde ab. An Bord ist dabei genau der mit der Startzuteilung übergebene Posten (Fracht und Nachfrage Regel 16), oder nichts, wenn keiner übergeben wird (Entscheidung des Nutzers 2026-12-24, neuer Einstieg). Am zweiten Hafen löscht es ihn wie jede Ladung. Alle späteren Liegezeiten dieses Schiffs bleiben.
6. Bei niedrigerem Soll scheiden Schiffe in dieser Reihenfolge aus: wartet auf Abfahrt (späteste reservierte Zeit zuerst), wartet auf Kai, am Kai, Überführung, fährt; innerhalb einer Gruppe die größte `quelle` zuerst. Wartende auf Abfahrt und auf Kai sind sofort unzugeteilt; wer die Kai-Warteschlange verlässt, ruft `kai_verlassen`. Schiffe am Kai oder in Fahrt werden `ausscheidend` und sind nach dem Ende der Liegezeit oder am Ende des Abschnitts unzugeteilt.
7. Ein unzugeteiltes Schiff liegt auf Reede in seinem Hafen und belegt keinen Kai.

**Umlauf**

8. Ein Schiff fährt die Hafenfolge seiner Linie bis zum letzten Hafen und über dieselben Häfen zurück. Jeder Abschnitt ist die Direktfahrt aus den Weltdaten; seine Dauer steht in den Formulas.
9. Bei der Ankunft gibt das Schiff den Hafen an und ruft bei Engpass und Grundsätze `kai_anfragen`. Bei der Antwort `am_kai` geht es an den Kai, bei `warten` in die Warteschlange. Die Reihenfolge der Warteschlange bestimmt Engpass und Grundsätze; weist es einen Kai zu, ruft es im selben Schritt `kai_zugewiesen(schiff)`, und das Schiff ist Am Kai und beginnt die Liegezeit (Regel 10). Die Lade-Reihenfolge wendet Fracht und Nachfrage an (`lade_regeln`), nicht dieses System.
10. Zu Beginn der Liegezeit stehen Löschen und Laden fest: Es werden die Posten gelöscht, die hier aussteigen; dann fragt das Schiff so viel Ladung an, wie Platz frei ist. Am Wendehafen gilt dafür die Richtung der nächsten Abfahrt; bei `frei` 0 entfällt die Anfrage. Gültig ist ein Posten, dessen Ausstiegshafen auf der Linie in Fahrtrichtung nach dem aktuellen Hafen liegt; am Wendehafen zählt die Richtung der nächsten Abfahrt. Was danach am Hafen eintrifft, nimmt erst das nächste Schiff mit. Die Liegezeit steht in den Formulas (Grundzeit plus Menge; Entscheidung des Nutzers).
11. Am Ende der Liegezeit gibt das Schiff den Kai frei. Jede Abfahrt läuft über das Ereignis `abfahrt` in Phase 30, außer der ersten Abfahrt des Startschiffs, die im Aufbau des Startzustands geschieht (Regel 5); bis dahin ist das Schiff „Wartet auf Abfahrt“. Am Zwischenhafen legt es in derselben Sekunde ab, ohne Takt (Liniennetz Regel 7). Am Wendehafen wechselt es die Richtung und ruft `abfahrt_reservieren` auf; es wartet auf Reede, bis `t_abfahrt` erreicht ist, und belegt keinen Kai (Liniennetz Regel 12). Es legt auch teilweise oder ganz leer ab.
12. Beim Ablegen am Wendehafen ruft es `abfahrt_erfolgt` auf. Eine Überführung ist eine Reise mit eigenem Zählerwert.
13. Jedes geplante Abfahrtsereignis trägt die `planungsnummer` des Schiffs. Ein Ereignis mit veralteter Nummer tut nichts.
14. Bei `takt_geaendert` ruft das System je Richtung `abfahrten_neu(linie, richtung, n)` auf, mit den Wartenden geordnet nach bisheriger `t_abfahrt` und danach `quelle`. Jedes Schiff übernimmt seine neue Zeit, erhöht die `planungsnummer` und plant neu.
15. Verlässt ein Schiff auf Reede die Linie, ohne dass sie aufgelöst wird, ruft das System im selben Schritt `abfahrt_storniert(linie, richtung, n)` auf, einmal je Richtung nach allen Abgängen des Kommandos, und übernimmt die neuen Zeiten wie in Regel 14.
16. Bei `linie_aufgeloest` sind Schiffe auf Reede oder in der Kai-Warteschlange sofort unzugeteilt (aus der Warteschlange mit `kai_verlassen`), ihre Abfahrten verfallen ohne Storno. Schiffe am Kai, in Überführung oder in Fahrt werden `ausscheidend`. Eine Reise oder Überführung endet am Ende ihres Abschnitts, also am nächsten Hafen der Folge beziehungsweise am Ziel der Überführung.

**Ladung**

17. Ein Posten besteht aus Kennung, Menge in TEU und Ausstiegshafen. Das Schiff kennt das Endziel nicht; ob ein Posten am Ausstiegshafen am Ziel ist oder umgeladen wird, entscheidet Fracht und Nachfrage (Entscheidung des Nutzers: Ziel, Umladen möglich).
18. Die Summe der Posten überschreitet nie `kapazitaet` der Klasse; einzige Ausnahme ist eine gesunkene `kapazitaet` (Edge Cases).
19. Wird ein Schiff unzugeteilt und hat noch Posten, gehen sie im selben Schritt an Fracht und Nachfrage am aktuellen Hafen zurück.

**Zähler** (Nachzug Nachweis, Entscheidung des Nutzers 2026-11-21)

20. Je Besitzer führt das System den Zähler `wartezeit_kai_s` aus drei ganzen Zahlen: `wz_summe`, `wz_n` (eigene Schiffe im Zustand Wartet auf Kai) und `wz_t` (Sekunde der letzten Änderung). Tritt ein Schiff dieses Besitzers in Wartet auf Kai ein oder aus, gilt zuerst `wz_summe` += `wz_n` · (t − `wz_t`) und `wz_t` = t, danach ändert sich `wz_n` um 1. Der Zähler gehört zum Abschnitt `schiffe` und zur Prüfsumme und sinkt nie. Nachweis liest ihn (Formel `wartezeit_kai_s`).

**Kommandos** (Simulationskern Regeln 11 bis 14)

| Kommando | Nutzdaten | Wirkung | Ablehnungsgründe |
| ---- | ---- | ---- | ---- |
| `schiff_anlegen` (Teilprüfung von `schiff_kaufen`) | Hafen, Klasse, von der Prüfung vorgemerkte `quelle` | neues unzugeteiltes Schiff | `hafen_unbekannt`, `klasse_unbekannt`, `flotte_max` |
| `schiffszahl_setzen` | Linie, Soll | Zuteilung nach Regeln 4 bis 6 | `linie_unbekannt`, `nicht_besitzer`, `linie_aufgeloest`, `soll_ungueltig`, `soll_unveraendert`, `zu_wenig_schiffe` |

Bei mehreren Fehlern gilt der zuerst genannte Grund. `zu_wenig_schiffe` lehnt das ganze Kommando ab, es gibt keine Teilzuteilung. Spieler und KI nutzen dieselben Kommandos. Kosten und Erlaubnis entscheidet das auslösende System. Die Prüfung ist ohne Wirkung; der Kern ruft sie auch über `kommando_pruefen` auf. Brennpunkte und Maßnahmen zeigt eine Maßnahme, die nur an `zu_wenig_schiffe` scheitert, gesperrt (Nachzug 2026-11-13).

### States and Transitions

| Zustand | Bedeutung | Kai | Übergang |
| ---- | ---- | ---- | ---- |
| Unzugeteilt | liegt auf Reede | nein | → Überführung, Am Kai oder Wartet auf Kai durch `schiffszahl_setzen`; → Fährt nur beim Startschiff im Startzustand (Regel 5) |
| Überführung | fährt leer zum Wendehafen | nein | → Am Kai oder Wartet auf Kai bei Ankunft; → Unzugeteilt, wenn `ausscheidend` |
| Fährt | Abschnitt der Linie | nein | → Am Kai oder Wartet auf Kai bei Ankunft; → Unzugeteilt, wenn `ausscheidend` |
| Wartet auf Kai | auf Reede in der Warteschlange | nein | → Am Kai bei `kai_zugewiesen`; → Unzugeteilt durch Regeln 6, 16 |
| Am Kai | löscht und lädt | ja | → Fährt (Zwischenhafen oder Abfahrt jetzt); → Wartet auf Abfahrt (Abfahrt später); → Unzugeteilt, wenn `ausscheidend` |
| Wartet auf Abfahrt | auf Reede, reserviert | nein | → Fährt bei `t_abfahrt`; → Unzugeteilt durch Regeln 6, 16 |

### Interactions with Other Systems

Alle MVP-Systeme dieser Tabelle sind Approved (Stand 2026-11-23).

| System | Liest oder ruft | Bekommt | Besitzer der Schnittstelle |
| ---- | ---- | ---- | ---- |
| Simulationskern | Vertrag unten | Zustandsschlüssel, Kommandoprüfung | Kern |
| Weltdaten | Distanzen, `kapazitaet`, `geschwindigkeit`, `hat_kennung` | | Weltdaten |
| Liniennetz und Takt | ruft `abfahrt_reservieren`, `abfahrt_erfolgt`, `abfahrten_neu`, `abfahrt_storniert`, liest die Hafenfolge | `takt_geaendert`, `linie_aufgeloest`; gibt `schiffe_zugeteilt` und Planungswerte | Liniennetz (Aufrufe), Schiffe (Zuteilung, Planungsnummer) |
| Fracht und Nachfrage | ruft `ladung_holen(hafen, linie, richtung, frei)`, `ladung_abgeben`, `ladung_zurueck`, `linie_bedient(linie, bedient)` | Posten | Schiffe (Schnittstelle), Fracht (Inhalt) |
| Engpass und Grundsätze | ruft `kai_anfragen` (Antwort `am_kai` oder `warten`), `kai_freigeben`, `kai_verlassen` | Rückruf `kai_zugewiesen(schiff)` | Engpass |
| Investitionen und Netzstile | ruft `schiff_anlegen` als Teil von `schiff_kaufen`; gibt kein `schiffszahl_setzen` | Ablehnungsgrund | Schiffe |
| Brennpunkte und Maßnahmen | gibt `schiffszahl_setzen`, liest Lesesicht | Ablehnungsgrund | Schiffe |
| KI-Reederei | dieselben Kommandos, Lesesicht | Ablehnungsgrund | Kern, Schiffe |
| Wirtschaft und Abrechnung | liest Flotte je Klasse | Lesesicht | Schiffe |
| Nachweis | liest `wartezeit_kai_s` je Besitzer (Regel 20) | Lesesicht | Schiffe |
| Karte und Netzdarstellung, Entscheidungs-Oberfläche | Lesesicht | | Schiffe |

#### Vertrag mit dem Simulationskern

Der Kern ist Approved; die Regelnummern beziehen sich auf den freigegebenen Stand.

| Vertragspunkt | Festlegung |
| ---- | ---- |
| Ereignisarten, Phasen (Regel 5) | `liegezeit_ende`, Phase 20; `abfahrt`, Phase 30; `ankunft`, Phase 40. Innerhalb einer Sekunde wird also zuerst ein Kai frei, dann legen Schiffe ab, dann kommen Schiffe an |
| Zufallsindizes (Regel 9) | Keine Ziehungen, Reisen und Liegezeiten sind fest |
| Stammobjekte (Regel 16) | Schiff, Besitzer 0 bis 255. Bereich 0 aus Spielerkommandos, Bereich 1 aus KI-Kommandos und Startzustand |
| Bewegungsobjekte, Eltern-Quelle | Reise: Kennung aus der `quelle` des Schiffs und einem Zähler je Schiff |
| Zustandsschlüssel (Regel 26) | `schiffe`, Version 1, Schiffe aufsteigend nach `quelle` |
| Fork (Regel 25) | Der gesamte Zustand liegt unter dem Schlüssel |
| Lesesicht für die UI | Je Schiff `quelle`, `besitzer`, `klasse`, `linie`, `zustand`, `ausscheidend`, `hafen`, `ziel_hafen`, `richtung`, `t_start`, `t_ankunft`, `t_abfahrt`, `ladung_teu`; je Linie `schiffe_zugeteilt`; je Besitzer die Flotte je Klasse und `wartezeit_kai_s(t)` (Regel 20); `zuteilung_vorschau(linie, soll)` liefert die Zahl der betroffenen Schiffe und die früheste Ankunft nach Regeln 4 bis 6, ohne den Zustand zu ändern. `t_abfahrt` ist die voraussichtliche nächste Abfahrt (Entscheidung des Nutzers 2026-12-22): Wartet auf Abfahrt die reservierte Zeit; Am Kai das Ende der Liegezeit, am Wendehafen frühestens die nächste freie Abfahrt des Takts in der neuen Richtung; sonst und bei ausscheidenden Schiffen keine Zeit |

## Formulas

`systems-designer` hat die Formeln vorgeschlagen. Alle Zahlen sind gerechnet, nichts ist gemessen. Ob sich die Zeiten gut anfühlen, zeigt erst ein Spieltest.

### Reisedauer

The `reise_s` formula is defined as:

`reise_s = rund_div(distanz · 360 · zeit_faktor_pm, geschwindigkeit)`

**Variables:**

| Variable | Type | Range | Source | Description |
| ---- | ---- | ---- | ---- | ---- |
| distanz | int (sm) | 30 bis 1000 | Weltdaten | Direktfahrt des Abschnitts oder der Überführung |
| geschwindigkeit | int (`skala` 100) | 300 bis 3000 | Weltdaten | Küstenfrachter 1200, Hochseefrachter 1800 |
| zeit_faktor_pm | int (‰) | 200 bis 1000, Start 500 | data file | Spielzeit gegen reale Fahrzeit (Entscheidung des Nutzers) |

**Output Range:** 720 bis 1 200 000 s. Eine Klemme ist nicht nötig, weil Weltdaten Werte außerhalb der Bereiche ablehnt. Im MVP bei 500: 6500 bis 100 500 s.

**Example:** 670 sm, Küstenfrachter: `rund_div(670 · 360 · 500, 1200)` = 100 500 s (27,9 h). 65 sm, Hochseefrachter: 6500 s.

### Liegezeit

The `liegezeit_s` formula is defined as:

`liegezeit_s = grund_s + je_teu_s · (geloescht_teu + geladen_teu)`

**Variables:**

| Variable | Type | Range | Source | Description |
| ---- | ---- | ---- | ---- | ---- |
| grund_s | int (s) | 600 bis 3600, Start 1200 | data file | Anlegen, Festmachen, Ablegen |
| je_teu_s | int (s) | 2 bis 20, Start 6 | data file | Dauer je bewegtem TEU |
| geloescht_teu | int (TEU) | 0 bis `kapazitaet` | Regel 10 | Zu Beginn der Liegezeit gelöscht |
| geladen_teu | int (TEU) | 0 bis `kapazitaet` | Regel 10 | Zu Beginn der Liegezeit geladen |

**Output Range:** `grund_s` bis `grund_s + je_teu_s · 2 · kapazitaet`. Im MVP 1200 bis 2640 s (Küstenfrachter) und 1200 bis 4800 s (Hochseefrachter).

**Example:** 100 TEU gelöscht, 80 TEU geladen: 1200 + 6 · 180 = 2280 s.

### Planungswert Halt

Planung kennt die spätere Ladung nicht. Darum rechnet `halt_s` mit einer angenommenen Füllung und ersetzt die 7200 s aus Liniennetz und Takt.

The `halt_s` formula is defined as:

`halt_s = grund_s + je_teu_s · rund_div(2 · kapazitaet · fuell_plan_pm, 1000)`

**Variables:**

| Variable | Type | Range | Source | Description |
| ---- | ---- | ---- | ---- | ---- |
| kapazitaet | int (TEU) | 20 bis 2000 | Weltdaten | Küstenfrachter 120, Hochseefrachter 300 |
| fuell_plan_pm | int (‰) | 300 bis 1000, Start 500 | data file | Angenommene mittlere Füllung, nur für die Planung |

`grund_s` und `je_teu_s` wie bei `liegezeit_s`.

**Output Range:** Im MVP 1920 s (Küstenfrachter) und 3000 s (Hochseefrachter).

**Example:** Hochseefrachter: 1200 + 6 · `rund_div(2 · 300 · 500, 1000)` = 3000 s.

### Ereignislast und Flottengrenze

Eine Etappe erzeugt `e_etappe` = 3 Ereignisse: `ankunft`, `liegezeit_ende`, `abfahrt`. Die Konstante ersetzt die vorläufige 4 aus Liniennetz und Takt. `flotte_grenze` ist eine Entwurfsgrenze für den Datenwert `flotte_max`, keine Laufzeitformel; sie geht nicht in den Zustand.

The `flotte_grenze` formula is defined as:

`etappe_min_s = reise_s + grund_s`

`e_schiff_max = (e_etappe · 86400 + etappe_min_s − 1) / etappe_min_s`

`flotte_grenze = ereignisse_pro_tag · anteil_schiffe_pm / (1000 · besitzer_anz · e_schiff_max)`

**Variables:**

| Variable | Type | Range | Source | Description |
| ---- | ---- | ---- | ---- | ---- |
| e_etappe | int | 3 | constant | Ereignisse je Etappe |
| ereignisse_pro_tag | int | 0 bis 10^6, Platzhalter 26 000 | Simulationskern | Vorläufige Ereignisdichte |
| anteil_schiffe_pm | int (‰) | 500 bis 900, Annahme 700 | data file | Anteil der Schiffe an den Ereignissen |
| besitzer_anz | int | 2 im MVP | calculated | Spieler und KI-Reederei |
| flotte_max | int | 1 bis 267 (`flotte_grenze` im ungünstigsten MVP-Fall), Start 150 | data file | Schiffe je Besitzer, Ablehnung `flotte_max` |

**Output Range:** `e_schiff_max` 3 bis 34 mit MVP-Werten, über die erlaubten Bereiche 1 bis 197; `flotte_grenze` 267 im ungünstigsten MVP-Fall. Der Takt deckelt die Abfahrten zusätzlich auf 72 Ereignisse je Linie und Tag.

**Example:** 65 sm, Hochseefrachter: 266 899 / 7700 = 34 Ereignisse je Schiff und Tag; 18 200 / 68 = 267. Ein Schiff erzeugt höchstens 2 Ereignisse je Sekunde (`liegezeit_ende` und `abfahrt`), ein Burst von 300 Schiffen also höchstens 600; die Grenze des Kerns ist 7000.

### Wartezeit am Kai

The `wartezeit_kai_s` formula is defined as:

`wartezeit_kai_s(b, t) = wz_summe_b + wz_n_b · (t − wz_t_b)`

**Variables:**

| Variable | Type | Range | Source | Description |
| ---- | ---- | ---- | ---- | ---- |
| b | int | 0 bis 255 | Kern | Besitzer |
| t | int | `wz_t_b` bis 2^33 − 1 | Kern | Spielsekunde des Lesens |
| wz_summe_b | int | 0 bis 2^63 − 1 | Zustand `schiffe` | aufgelaufene Schiffssekunden bis `wz_t_b` |
| wz_n_b | int | 0 bis `flotte_max` | Zustand `schiffe` | eigene Schiffe in Wartet auf Kai |
| wz_t_b | int | 0 bis 2^33 − 1 | Zustand `schiffe` | Sekunde der letzten Änderung von `wz_n_b` |

**Output Range:** 0 bis 2^63 − 1; der Wert sinkt nie (Regel 20).

**Example:** S1 tritt in T ein, S2 in T + 100, S1 tritt in T + 400 aus. Gelesen in T + 1000: 700 + 1 · 600 = 1 300 Schiffssekunden (AC-63).

### Folgen für die Planung

| Strecke, Klasse | `umlauf_s` | 24 h | 12 h | 6 h |
| ---- | ---- | ---- | ---- | ---- |
| 65 sm, Küstenfrachter | 23 340 | 1 | 1 | 2 |
| 65 sm, Hochseefrachter | 19 000 | 1 | 1 | 1 |
| 670 sm, Küstenfrachter | 204 840 | 3 | 5 | 10 |
| 670 sm, Hochseefrachter | 140 000 | 2 | 4 | 7 |
| 4 Häfen, 740 sm, Küstenfrachter | 233 520 | 3 | 6 | 11 |
| 4 Häfen, 740 sm, Hochseefrachter | 166 000 | 2 | 4 | 8 |

**Hinweise für andere Systeme:** Ein Kai schafft bei voller Beladung 18 Anläufe (Hochseefrachter) bis 32 Anläufe (Küstenfrachter) je Tag; ein Knotenhafen mit 12 Linien staut bei `start_kais` 1. Der Hochseefrachter transportiert auf 670 sm 3,7-mal so viel je Tag wie der Küstenfrachter (370 gegen 101 TEU, gerechnet mit `halt_s`, also 50 % Planungsfüllung), auf 65 sm 3,1-mal. Wirtschaft und Abrechnung muss das über die Kosten ausgleichen. 

**Bezugsklasse für `schiffe_bedarf` und Stundenmarken** (Entscheidung des Nutzers): `halt_s` und `reise_s` hängen von der Klasse ab. Es gilt die Klasse mit den meisten zugeteilten Schiffen der Linie, bei Gleichstand die mit der kleineren `geschwindigkeit`. Hat die Linie keine Schiffe oder gibt es sie noch nicht, gilt der Küstenfrachter.

## Edge Cases

`systems-designer` nicht konsultiert — Lean-Modus. Geprüft im Design-Review vom 2026-11-12 (Lean, ohne Spezialisten).

**Zuteilung**

- **If `soll` 0 ist**: Das ist erlaubt. Alle Schiffe scheiden nach Regel 6 aus, die Linie und ihr Takt bleiben, `schiffe_zugeteilt` ist 0.
- **If `soll` negativ ist oder `flotte_max` übersteigt**: Das Kommando wird mit `soll_ungueltig` abgelehnt.
- **If ein ausscheidendes Schiff zurückgeholt wird**: `ausscheidend` wird gelöscht. Reise, Liegezeit und geplante Ereignisse bleiben unverändert, das Schiff macht danach normal weiter.
- **If `soll` in derselben Spielsekunde gesenkt und wieder erhöht wird**: Die Kommandos gelten in Log-Reihenfolge. Das zweite holt zuerst ausscheidende Schiffe zurück. Schiffe, die sofort unzugeteilt wurden, kommen nach Regel 4 wieder an die Reihe; ihre alten Abfahrten sind storniert, sie reservieren neu.
- **If ein Kommando in dieselbe Sekunde fällt wie ein Ereignis**: Kommandos laufen in Phase 255 und wirken nach allen Ereignissen dieser Sekunde.
- **If `zu_wenig_schiffe` geprüft wird**: Es zählen die unzugeteilten Schiffe desselben Besitzers und die ausscheidenden Schiffe dieser Linie. Schiffe in Fahrt für eine andere Linie zählen nicht.
- **If ein Schiff in Überführung ausscheidet**: Die Überführung endet am Ziel, das Schiff wird dort ohne Kai unzugeteilt.

**Fahrt und Kai**

- **If ein ausscheidendes Schiff den Abschnitt mit Ladung beendet**: Es legt nicht an. Alle Posten gehen über `ladung_zurueck` an den Ankunftshafen zurück, auch solche mit anderem Ausstiegshafen; was mit ihnen geschieht, entscheidet Fracht und Nachfrage.
- **If ein Schiff am Kai `ausscheidend` wird**: Löschen und Laden stehen seit Beginn der Liegezeit fest (Regel 10). Am Ende der Liegezeit gehen geladene Posten nach Regel 19 zurück. Das Schiff kann also Ladung aufnehmen und abgeben, ohne zu fahren; das Fenster ist höchstens eine Liegezeit lang. Die zurückgegebene Ladung behält ihren Platz in der Reihenfolge (Fracht und Nachfrage Regel 11).
- **If nichts zu löschen oder zu laden ist**: `liegezeit_s` ist `grund_s`, das Schiff legt leer ab (Regel 11).
- **If `ladung_holen` mehr als `frei` liefert oder einen ungültigen Ausstiegshafen (Regel 10)**: Das Schiff nimmt die Posten in gelieferter Reihenfolge an, solange sie passen und gültig sind. Die übrigen gehen im selben Schritt über `ladung_zurueck` zurück und zählen nicht in `geladen_teu`. Der Fehlerzähler steigt um 1 je Anfrage. Regel 18 bleibt gewahrt.
- **If `liegezeit_ende` und `ankunft` in dieselbe Sekunde am selben Hafen fallen**: Phase 20 läuft vor Phase 40, das ankommende Schiff findet den freien Kai vor.
- **If `t_abfahrt` gleich der aktuellen Sekunde ist**: Kommt die Zeit aus `liegezeit_ende` (Phase 20), läuft die Abfahrt in Phase 30 derselben Sekunde. Kommt sie aus einem Kommando (Phase 255), etwa über `abfahrten_neu` oder `abfahrt_storniert`, läuft sie in Phase 30 der nächsten Sekunde, weil der Kern kleinere Schlüssel ablehnt.
- **If der Takt während der Liegezeit geändert wird**: Das Schiff hat noch keine Reservierung und reserviert am Ende nach dem neuen Takt.
- **If ein Ereignis eine veraltete `planungsnummer` trägt**: Es tut nichts (Regel 13) und zählt nicht als Fehler.

**Daten und Grenzen**

- **If beim Laden andere Regeldaten vorliegen**: Bereits geplante Ankünfte und Liegezeitenden bleiben. Neue Werte gelten ab der nächsten Reise oder Liegezeit.
- **If `kapazitaet` unter die aktuelle Ladung sinkt**: Die Posten bleiben an Bord, `frei` ist `max(0, kapazitaet − Ladung)`.
- **If `flotte_max` unter den Bestand sinkt**: Der Bestand bleibt, `schiff_anlegen` wird abgelehnt, solange der Bestand mindestens `flotte_max` beträgt.
- **If der Zähler der Reisen erschöpft ist oder `t` den Bereich des Kerns verlässt**: Es gilt der Fall des Kerns: keine Reise und kein Ereignis, der Fehlerzähler steigt um 1, das Schiff bleibt in seinem Zustand, und es gibt kein `abfahrt_erfolgt`. Bei 2^32 Reisen je Schiff praktisch unerreichbar.

## Dependencies

Alle MVP-Partner sind Approved (Stand 2026-11-23). Jedes dieser GDDs muss Schiffe und Reisen als Abhängigkeit nennen.

**Schiffe und Reisen hängt ab von**

| System | Art | Schnittstelle | Gegenstück |
| ---- | ---- | ---- | ---- |
| Simulationskern | hart | Ereignisse, Kommandos, Stamm- und Bewegungsobjekte, Zustandsschlüssel (Vertrag in Detailed Design) | Approved; nennt dieses System |
| Weltdaten | hart | Distanzen, `kapazitaet`, `geschwindigkeit`, `hat_kennung` | genannt |
| Liniennetz und Takt | hart | Hafenfolge, `abfahrt_reservieren`, `abfahrt_erfolgt`, `abfahrten_neu`, `abfahrt_storniert`; meldet `takt_geaendert`, `linie_aufgeloest` | genannt |
| Fracht und Nachfrage | hart | `ladung_holen(hafen, linie, richtung, frei)`, `ladung_abgeben`, `ladung_zurueck`, `linie_bedient`; die Schnittstelle gehört diesem GDD, der Inhalt Fracht und Nachfrage | vorhanden: Fracht und Nachfrage Regeln 9 bis 11 und 15 |
| Engpass und Grundsätze | hart | `kai_anfragen` mit Antwort `am_kai` oder `warten`, `kai_freigeben`, `kai_verlassen`, Rückruf `kai_zugewiesen`; die Lade-Reihenfolge läuft über Fracht und Nachfrage | `design/gdd/engpass-und-grundsaetze.md`, Approved |

**Von Schiffe und Reisen hängen ab**

| System | Art | Schnittstelle | Index |
| ---- | ---- | ---- | ---- |
| Liniennetz und Takt | weich, nur Lesen zur Laufzeit | `schiffe_zugeteilt`, Formeln `reise_s`, `halt_s`, Konstante `e_etappe` | vorhanden |
| Fracht und Nachfrage | hart | Posten und ihre Abgabe | vorhanden |
| Engpass und Grundsätze | hart | Zustand der Schiffe, Warteschlange | vorhanden |
| Wirtschaft und Abrechnung | hart | Flotte je Klasse | vorhanden |
| Nachweis | weich | Zähler `wartezeit_kai_s` je Besitzer (Regel 20, Formel `wartezeit_kai_s`) | Approved (Nachzug eingetragen 2026-11-21) |
| Investitionen und Netzstile | hart | ruft `schiff_anlegen` als Teil von `schiff_kaufen`; gibt kein `schiffszahl_setzen` | Approved |
| Brennpunkte und Maßnahmen | hart | gibt `schiffszahl_setzen`, liest Lesesicht | vorhanden |
| KI-Reederei | hart | dieselben Kommandos, Lesesicht | vorhanden |
| Karte und Netzdarstellung, Entscheidungs-Oberfläche | hart | Lesesicht | vorhanden |
| Einstieg | weich | Rumpf des Startschiffs als gezeigtes Element (über die Karte) | Approved |
| Spielstand | hart für dieses System | Abschnitt `schiffe` sichern und laden, Version 1, Migrationen (Spielstand Regeln 6 und 12) | Approved |

**Gegenseitige Abhängigkeiten:** Fracht und Nachfrage und Engpass und Grundsätze sind wechselseitig mit diesem GDD verbunden. Die Auflösung folgt dem Systemindex: Dieses GDD definiert die Schnittstelle, das andere füllt den Inhalt.

## Tuning Knobs

Alle Werte stehen in der Regeldatei von Schiffe und Reisen. Die Bereiche sind die erlaubten Bereiche aus Formulas, keine geprüften. Geprüft sind nur die Startwerte; das Spielgefühl zeigt der Zeitraffer bei Prüfpunkt A.

| Stellschraube | Start | Erlaubter Bereich | Wirkung im Spiel | Hängt zusammen mit |
| ---- | ---- | ---- | ---- | ---- |
| `zeit_faktor_pm` | 500 | 200 bis 1000 | wie lange Reisen in Echtzeit dauern; bei 500 dauern 670 sm 27,9 h | `reise_s`, `schiffe_bedarf`, Zeitraffer |
| `grund_s` | 1200 | 600 bis 3600 | Liegezeit ohne Ladung; höher bremst kurze Linien stärker | `liegezeit_s`, `halt_s`, Kai-Anläufe |
| `je_teu_s` | 6 | 2 bis 20 | wie stark Ladung die Liegezeit verlängert; höher macht den Kai schneller zum Engpass | `liegezeit_s`, Engpass und Grundsätze |
| `fuell_plan_pm` | 500 | 300 bis 1000 | angenommene Füllung für die Planung; höher zeigt mehr Schiffsbedarf | `halt_s`, `schiffe_bedarf` |
| `flotte_max` | 150 | 1 bis 267 | Schiffe je Besitzer; höher kostet Ereignisse und Render-Budget | `flotte_grenze`, AC-62 |
| `anteil_schiffe_pm` | 700 | 500 bis 900 | Anteil der Schiffe am Ereignisbudget; legt `flotte_grenze` fest | `ereignisse_pro_tag`, Fracht und Nachfrage (Anteil 7800) |

## Visual/Audio Requirements

`art-director` konsultiert. Alle dp- und ms-Werte sind Startwerte. Das Zeichnen gehört Karte und Netzdarstellung; dieses GDD legt die Bedeutung fest. Taktringe, Stundenmarken und Lage der Linie regelt Liniennetz und Takt.

**Grundsatz** (Art Bible Abschnitte 1 und 3): Ort, Bugrichtung und Bewegung sagen, was ein Schiff tut. Dieses System nutzt weder Zinnober noch Messing, Pulsieren oder Glow. Hausfarbe steht am Rumpf nur gedämpft auf den Kisten der Ladung (Entscheidung des Nutzers 2026-12-24, neuer Einstieg).

**Zustände auf der Karte** (Entscheidung des Nutzers: Umriss für Schiffe außerhalb des Takts)

| Zustand | Rumpf | Ort | Bug | Bewegung |
| ---- | ---- | ---- | ---- | ---- |
| Fährt | gefüllt | auf der Route | in Fahrtrichtung | fährt |
| Überführung | Umriss | Direktfahrt zum Wendehafen | in Fahrtrichtung | fährt |
| Wartet auf Kai | gefüllt | auf der ankommenden Route, außerhalb des Kai-Bereichs, Kette mit 2 dp Petrol zwischen den Körpern | zum Hafen | steht |
| Am Kai | gefüllt | auf der Route, Bug 2 dp vor dem Hafenkern, über den Ringen | zum Hafen | steht |
| Wartet auf Abfahrt | gefüllt | Reihe parallel zur Route, Mittelachse 9 dp neben ihr, den Stundenmarken abgewandt | vom Hafen weg | steht |
| Unzugeteilt | Umriss | Reede-Feld am Hafen, abseits der Routen | waagerecht, seewärts | steht |
| `ausscheidend` | Umriss | wie der Grundzustand | wie der Grundzustand | wie der Grundzustand |

- **Umriss:** Kontur 1,5 dp Knochenweiß, innen Petrol, außen der Petrol-Rand von 2 dp. Der Hochseefrachter behält seinen Querschnitt als Querstrich. Bedeutung: Dieses Schiff zählt gerade nicht zum Takt.
- **Grenze:** Überführung und `ausscheidend` in Fahrt sehen gleich aus, das Panel nennt das Wort.
- **Stau:** Die Kette „Wartet auf Kai“ bleibt immer sichtbar. Die Marke dazu gehört Engpass und Grundsätze.
- **Platzwahl:** Die Abfahrtsreihe ist ein reservierter Korridor, auch wenn sie leer ist, und zählt wie die Route. Danach gilt die Folge der Art Bible: Engpass-Marke, Frachtpunkte, Name. Das Reede-Feld wählt zuletzt und nie im Sektor der Marke. Der Kai-Bereich reicht bis 31 dp Radius.
- **Fahrende am Stau:** Ein Rumpf fährt nicht durch die Kette, sein Weg endet zu `t_ankunft` am Kettenende.
- **Überlagerung:** Stehende liegen unter Fahrenden, die feste Reihenfolge nach `quelle` verhindert Flackern.

**Klasse, Besitz, Beladung**

| Unterscheidung | Hauptmerkmal | Rückfallebene ohne Farbton |
| ---- | ---- | ---- |
| Küstenfrachter gegen Hochseefrachter | 1 gegen 2 Laderaum-Segmente | Länge 14 gegen 22 dp, Breite 6 gegen 8 dp |
| Eigen gegen fremd, auf einer Linie | volles Knochenweiß gegen Fremd 1 bis 3 | Helligkeit, Rumpfmuster, Linie 3 bis 5 gegen 2 dp, Ringe und Marken nur bei eigenen Linien |
| Eigen gegen fremd, ohne Linie | eigen ungemustert, fremd gemustert | Helligkeit und Muster |
| Beladung eigener Schiffe | Kisten auf dem Rumpf, eine je angefangene 30 TEU aus `ladung_teu` (Karte und Netzdarstellung, Regel 23) | Anzahl; das Panel nennt `ladung_teu` |

Fremde Schiffe folgen denselben Ortsregeln, sind immer gefüllt und haben keinen Umriss. Ihre Reede zeigt höchstens einen Rumpf plus Ziffer, unzugeteilte fremde Schiffe werden nicht gezeichnet.

**Dichte.** Rümpfe, Linien und Schrift schrumpfen nicht. Fahrende Rümpfe werden nie ausgedünnt, weil Abstand und Anzahl die Aussage sind.

| Stufe | Bedingung am Hafen | Kette Wartet auf Kai | Abfahrtsreihe | Reede-Feld |
| ---- | ---- | ---- | ---- | ---- |
| 1 | Korridor frei | 3 Rümpfe, ab 4 plus Ziffer | 3 Rümpfe, ab 4 plus Ziffer | 3 Rümpfe, ab 4 plus Ziffer |
| 2 | Korridor kollidiert mit Nachbarroute, Marke oder aktiver Prognose | wie Stufe 1 | 1 Rumpf plus Ziffer | 1 Rumpf plus Ziffer |
| 3 | kein Platz für Reihe oder Feld | wie Stufe 1 | Sammelziffer am Hafen, Aufteilung im Panel | in der Sammelziffer enthalten |

Die Ziffer steht in Knochen-Zwei und nennt die Gesamtzahl der Gruppe. Am Kai liegt höchstens ein Rumpf je Route, weitere stehen als Ziffer. Die Stufe hängt von Platz und Maßstab ab und wechselt nicht mit jeder Ankunft. Ein Knoten mit 12 Linien läuft sofort auf Stufe 2 oder 3. Unterschreitet eine Linie den Mindestabstand von Rumpflänge plus 2 dp, überlappen sich fahrende Rümpfe zu einer dichten Kette.

**Ausnahme für kurze Strecken** (Entscheidung des Nutzers 2026-12-23): Liegen zwei Häfen im Bild weniger als 106 dp auseinander, gilt für „Wartet auf Abfahrt“ und „Wartet auf Kai“ statt der Tabelle Karte und Netzdarstellung, Regel 10, „Kurze Strecke“. Ort und Zahl der Rümpfe stehen nur dort. Die Sammelziffer der Stufe 3 für die Abfahrtsreihe bleibt.

**Rückmeldungen** (nur eigene Schiffe; Befehle erst nach Annahme des Kommandos)

| Moment | Sichtbar, live | Im Nachholen |
| ---- | ---- | ---- |
| Ankunft | Rumpf erreicht Kai oder Kettenende, am Hafen ein leiser Ring (Karte und Netzdarstellung, Regel 23); Aufrücken der Kette 200 ms | nur Ankunftspunkte auf dem Logstreifen |
| Ablegen | Rumpf setzt sich in Bewegung; aus der Abfahrtsreihe 200 ms auf die Route | keine |
| Zuteilung | Umriss füllt sich in 200 ms bei direktem Kai; bei Überführung beim Eintreffen am Wendehafen | kommt nicht vor |
| Ausscheiden, Befehl | Füllung geht in 200 ms zum Umriss; sofort Unzugeteilte gleiten 200 ms ins Reede-Feld | kommt nicht vor |
| Ausscheiden, Abschluss | Gleiten ins Reede-Feld 200 ms, ohne Akzent | keine, Rumpf steht im Endzustand |
| Rückholung | Umriss füllt sich in 200 ms | kommt nicht vor |

Mehrere Schiffe eines Befehls wechseln gleichzeitig. Reduzierte Bewegung zeigt nur das Schlussbild. Fremde Schiffe haben keine Übergänge. Ein Schiff erzeugt bis zu 34 Ereignisse je Tag; Ankunft und Ablegen eines eigenen Schiffs zeigen nur einen leisen, einmal auslaufenden Ring am Hafen, höchstens einen je Hafen zugleich (Karte und Netzdarstellung, Regel 23). In der Eröffnungsfahrt steht dazu bei der Ankunft einmal der Erlös dieser Fahrt (Regel 21; Wirtschaft und Abrechnung, Visual/Audio) (Entscheidung des Nutzers 2026-12-24, neuer Einstieg).

**Heckwelle** (Entscheidung des Nutzers). Jeder fahrende eigene Rumpf (Fährt, Überführung, auch `ausscheidend`) zeigt hinter dem Heck drei Marken im Abstand von 8 dp, die in 1,6 s um 8 dp nach hinten wandern und dabei ausblenden. Auf der Route sind es Striche von 2 × 4 dp in Petrol (6,9:1 gegen die Hausfarbe), auf einer Überführung ohne Route Punkte von 2 dp in Knochen-Zwei. Die Phase je Rumpf ist `quelle mod 1600` ms, damit die Wellen nicht im Gleichschritt laufen. Stehende und fremde Rümpfe haben keine Welle. Kurz nach dem Ablegen gilt die Ausnahme am Starthafen in Karte und Netzdarstellung, Regel 9 (Entscheidung des Nutzers 2026-12-23). Bei reduzierter Bewegung und im Zeitraffer der Rückkehr ist sie aus, in der Eröffnungsfahrt ist sie an (Karte und Netzdarstellung, Regel 21; Entscheidung des Nutzers 2026-12-24, neuer Einstieg). Sie ist reine Darstellung ohne Einfluss auf die Simulation und zeichnet alle Rümpfe in einem Durchgang. Ob sie bei 150 Rümpfen ruhig bleibt und das Budget hält, zeigt erst der Test auf dem iPhone 18 Pro. `art-director` hat diese Form nicht geprüft.

**Kielwasser** (Entscheidung des Nutzers 2026-12-24, neuer Einstieg). Zusätzlich zur Heckwelle laufen neben jedem fahrenden eigenen Rumpf auf beiden Seiten kurze, helle Striche vom Bug schräg nach hinten und blenden dabei aus. Heckwelle und Kielwasser haben dieselbe Dauer (1,6 s) und dieselbe Phase je Rumpf (`quelle mod 1600` ms). Das Kielwasser gilt für dieselben Schiffe wie die Heckwelle, auch für Überführung und `ausscheidend` in Fahrt; stehende und fremde Rümpfe haben keines. Bei reduzierter Bewegung und im Zeitraffer der Rückkehr ist es aus, in der Eröffnungsfahrt ist es an. Es ist reine Darstellung ohne Einfluss auf die Simulation. Form, Ebene und Grenzen stehen in Karte und Netzdarstellung, Regel 20.

**Audio.** Keine eigenen Töne aus diesem System; alles ist sichtbar, das Gefühl darf nicht vom Ton abhängen. Die Entscheidung liegt bei `audio-director`. Hinweis dafür: höchstens ein Ton je Spielerbefehl, unabhängig von der Schiffszahl, nie je Ereignis.

**Nur im Spieltest zu beurteilen:** Lesbarkeit von Bugrichtung und Umriss bei 14 dp, Überstrahlen durch 150 helle Rümpfe, ob Überlappung als „dicht“ oder als Fehler wirkt, ob 3 Rümpfe plus Ziffer Stau schnell erkennbar machen.

## Game Feel

Alle ms-Werte sind Startwerte, auf dem iPhone 18 Pro zu messen.

**Zielgefühl.** Der Spieler ändert eine Planzahl und befehligt keine Einheiten. Die Antwort auf den Tipp ist sofort, die Wirkung kommt mit den Stunden.

| Moment | Ziel | Regel |
| ---- | ---- | ---- |
| Tipp auf Plus, Minus oder „Auf Bedarf“ | sichtbare Antwort in höchstens 100 ms | Ändert nur die Anzeige, erzeugt kein Kommando. Die Anzeige nennt die Folge: Schiffe von der Reede, Dauer bis zum Wendehafen |
| Ablehnung durch die Prüfung | im selben Frame wie die Antwort | Grund im Klartext, Karte unverändert, kein Zinnober |
| Annahme | Übergänge starten mit der Journal-Bestätigung (Simulationskern Regel 11) | Vorher ändert sich die Karte nicht |
| Tipp auf „Schiffszahl setzen“ bis zur Antwort des Kerns | Element ab dem ersten Tipp gesperrt; ab `sichern_verzug_ms` (Startwert 100 ms, data file, Besitzer Entscheidungs-Oberfläche Regel 11) zusätzlich „Wird gesichert“ (UX-Spec `panels.md`, P1, und `investieren.md`, IV1, Entscheidung des Nutzers 2026-12-07) | Wie Liniennetz und Takt |
| Schreiben scheitert | Grund `nicht_gesichert`, Karte unverändert | Es gilt die Meldung des Kerns |

**Gewicht.** Plus und Minus statt Schieberegler, dazu „Auf Bedarf“ als Abkürzung auf `schiffe_bedarf`. Senken fragt nicht nach, weil ausscheidende Schiffe zurückgeholt werden können. Es gibt kein Rückgängig.

**Bewegung.** Die Karte interpoliert Rümpfe linear zwischen `t_start` und `t_ankunft`, ohne Beschleunigung und ohne Einfluss auf die Simulation. Reisen dauern reale Stunden: Auf 300 dp bei 27,9 h bewegt sich ein Rumpf in 3 Minuten um 0,5 dp. Damit das Netz auch live lebt, zeigt jeder fahrende eigene Rumpf eine rein dekorative Heckwelle und ein Kielwasser (Entscheidungen des Nutzers, zuletzt 2026-12-24, neuer Einstieg; Form in Visual/Audio Requirements). Die Strecke selbst sieht der Spieler im Zeitraffer beim Besuch und einmal in der Eröffnungsfahrt. Eigene Rümpfe schaukeln sanft, ohne dass sich ihr Ort ändert (Karte und Netzdarstellung, Regel 23).

**Während der Wirkung.** Rümpfe springen nie. Reisen und Liegezeiten laufen zu Ende, eine Änderung der Schiffszahl unterbricht keine Fahrt.

**Nicht verwendet.** Kein Bildschirmwackeln, kein Hit-Stop, keine Partikel als Rückmeldung auf ein Ereignis. Heckwelle und Kielwasser melden nichts, sie begleiten nur die Fahrt (Entscheidung des Nutzers 2026-12-24, neuer Einstieg). Das Gefühl darf nicht von Haptik oder Ton abhängen.

## UI Requirements

`ux-designer` nicht konsultiert — Lean-Modus. Vor der Produktion von Hand prüfen.

Das System besitzt keine eigenen Screens. Es liefert Inhalte an Karte und Netzdarstellung sowie an die Entscheidungs-Oberfläche. Die verbindliche Form legt die UX-Spezifikation fest. Alle Bedienelemente liegen im Daumenbereich (Säule 2) und messen mindestens 44 dp (Startwert).

**Abläufe**

| Ablauf | Inhalt | Kommando |
| ---- | ---- | ---- |
| Schiffszahl ändern | Im Panel der Linie: ein Zähler mit Zielzahl aus Plus und Minus, dazu „Auf Bedarf“, Vorschau der Folge, „Schiffszahl setzen“. Die Wahl ist „Ziel ≠ aktuell“; zählt der Spieler das Ziel zurück auf die aktuelle Zahl, ist die Wahl aufgehoben (Entscheidungs-Oberfläche Regel 10; UX-Spec `panels.md`, P8, Entscheidung des Nutzers 2026-12-07). Minus sperrt bei 0. Plus sperrt bei Ziel = aktuell + freie Schiffe und nennt dann den Grund `zu_wenig_schiffe`; `flotte_max` bleibt die obere Grenze des Solls (UX-Spec `panels.md`, Z2, Entscheidung des Nutzers 2026-12-07). Ob die Lesesicht „freie Schiffe“ liefert, ist offen (UX-Spec `panels.md`, PN-OQ-3). Der Bedarf nennt `schiffe_bedarf` der aktuellen Stufe. „Auf Bedarf“ setzt das Ziel auf `schiffe_bedarf`, höchstens auf aktuell + freie Schiffe; reicht das nicht, nennt es den Grund `zu_wenig_schiffe`. Ist der Bedarf gleich der aktuellen Zahl, ist „Auf Bedarf“ gesperrt (UX-Spec `panels.md`, Z2, Entscheidung des Nutzers 2026-12-08) | `schiffszahl_setzen` |
| Schiff ansehen | „Schiffe dieser Linie“ im Panel der Linie oder die Schiffsliste im Hafen-Panel öffnet das Schiffs-Panel, von dort „Zur Linie“ (Entscheidungs-Oberfläche Regel 8) | keines |
| Hafen ansehen | Tipp auf Hafen oder Ziffer öffnet das Hafen-Panel. Die Aufteilung je Zustand und die Schiffsliste stehen im Hafen-Panel selbst, nicht in einer eigenen Ansicht (Entscheidungs-Oberfläche Regel 8; UX-Spec `panels.md`, P5, Entscheidung des Nutzers 2026-12-07) | keines |

Das Anlegen neuer Schiffe gehört Investitionen und Netzstile (`schiff_kaufen`); danach bietet die Oberfläche das Zuteilen als Maßnahme an (Investitionen und Netzstile UI-4). Ob ein Eingriff erlaubt ist und was er kostet, entscheidet das auslösende System.

**Tippziel.** Ein Rumpf hat kein eigenes Tippziel. Ein Tipp auf einen Rumpf trifft seine Linie (Karte und Netzdarstellung Regel 15) und öffnet das Panel der Linie; einzelne Schiffe erreicht der Spieler über dessen Schiffsliste (Entscheidung des Nutzers, Entscheidungs-Oberfläche K1, 2026-11-17).

**Anzeige aus der Lesesicht**

| Feld | Anzeige | Sonderfall |
| ---- | ---- | ---- |
| `klasse` | Name der Klasse als Titel | |
| `zustand`, `linie` | „Fährt auf Linie X“ | Unzugeteilt: „Frei auf Reede in Hafen X“ |
| `ausscheidend` | „Scheidet aus der Linie X aus“, dazu „Danach frei auf Reede in Hafen X“ | Mit Ladung: „Ladung geht bei Ankunft zurück an den Hafen.“ |
| `ziel_hafen`, `t_ankunft` | „Ziel“, „Ankunft in 6 h“, Stunden mit `rund_div(…, 3600)` | Unter 1 h: „unter 1 h“ |
| `ladung_teu` | „180 von 300 TEU“ | Überführung: „leer“ |
| `richtung` | „hin“ oder „zurück“ | Überführung und Unzugeteilt: keine Zeile |
| je Hafen | Am Kai, Wartet auf Kai, Wartet auf Abfahrt, Frei auf Reede; freie Schiffe je Klasse | Wert 0: Zeile entfällt |
| `zuteilung_vorschau(linie, soll)` | „2 Schiffe kommen dazu. Erstes am Wendehafen in etwa 6 h.“ | Senken: „2 Schiffe scheiden aus.“, Ankunft `KEINE`; schon am Wendehafen: Ankunft `KEINE`; ungültiges Soll: 0 Schiffe, `KEINE` |

Zustände erscheinen immer als Wort, nie nur als Form.

**Ablehnungstexte** (Sprachschlüssel, im Knochenweiß des Panels)

| Grund | Text |
| ---- | ---- |
| `zu_wenig_schiffe` | Nur N freie Schiffe. (N: unzugeteilte eigene plus ausscheidende dieser Linie; bei 1: „Nur 1 freies Schiff.“) |
| `soll_unveraendert` | Diese Schiffszahl gilt schon. |
| `flotte_max` | Mehr Schiffe gehen nicht. |
| `linie_unbekannt`, `linie_aufgeloest` | Diese Linie gibt es nicht mehr. |
| `hafen_unbekannt`, `klasse_unbekannt`, `nicht_besitzer`, `soll_ungueltig` | Das geht gerade nicht. (Im Normalbetrieb unerreichbar) |

## Cross-References

Ein Status „offen“ heißt, das andere GDD hat seinen Teil noch nicht ausdrücklich bestätigt. Der Kern ist Approved.

| Dieses GDD | Bezieht sich auf | Inhalt | Status |
| ---- | ---- | ---- | ---- |
| Vertrag mit dem Simulationskern | `design/gdd/simulationskern.md` Regeln 5, 9, 16, 25, 26, `phase` | Ereignisse, Stamm- und Bewegungsobjekte, Zustandsschlüssel, Fork | vorhanden |
| Kommandos, Game Feel | `design/gdd/simulationskern.md` Regeln 11 bis 14 | Prüfung, Journal-Bestätigung, Ablehnungsgründe | vorhanden |
| Formulas Flottengrenze | `design/gdd/simulationskern.md` `ereignisse_pro_tag`, `ereignisse_je_sekunde_max` | Ereignislast, vorläufige Werte | vorhanden |
| Formulas, Regel 8 | `design/gdd/weltdaten.md` | `distanz`, `kapazitaet`, `geschwindigkeit`, Direktfahrt | vorhanden |
| Regeln 11 bis 15 | `design/gdd/liniennetz-und-takt.md` Regeln 7, 8, 9, 10, 12 | Reservieren, Storno, Taktwechsel, Reede | vorhanden |
| Formulas `halt_s`, `reise_s`, `e_etappe` | `design/gdd/liniennetz-und-takt.md` Formulas `schiffe_bedarf` | Ersetzt die dort vorläufigen Werte, beantwortet die Bezugsklasse | vorhanden, nachgezogen am 2026-11-10 |
| Regel 3, Game Feel | `design/gdd/game-concept.md` | Keine Einzeldisposition, Zeitraffer, sichtbar fahrende Schiffe | vorhanden |
| Visual/Audio Requirements | `design/art/art-bible.md` Abschnitte 1 bis 4 | Rümpfe, Umriss-Ausnahme, Freiraum, Farbreservierung | vorhanden |
| Regeln 4, 9, 10, 16 bis 19 | `design/gdd/fracht-und-nachfrage.md` Regeln 9 bis 11 und 15 | `ladung_holen`, `ladung_abgeben`, `ladung_zurueck`, `linie_bedient`, Umladen | vorhanden |
| Regeln 9, 11, Visual/Audio | `design/gdd/engpass-und-grundsaetze.md` Regeln 2 bis 5, 13, Visual/Audio | Kai, Warteschlange, `kai_zugewiesen`, Stau-Marke | Approved |
| Hinweise in Formulas | Wirtschaft und Abrechnung | Kosten der Klassen, Ausgleich 3,7-fach | offen |
| Kommandos | Investitionen und Netzstile, Brennpunkte und Maßnahmen, KI-Reederei | `schiff_kaufen` (Teilwirkung `schiff_anlegen`), `schiffszahl_setzen`, Erlaubnis und Kosten | Brennpunkte und Maßnahmen vorhanden: `schiffszahl_setzen` jederzeit in Live, ohne Kosten; Investitionen und Netzstile Approved: `schiff_kaufen` mit `kaufpreis`, kein Verkauf; KI-Reederei Approved: dieselben Kommandos, `schiffszahl_setzen` nur nach oben (KI-Reederei Regeln 5 und 8) |
| Visual/Audio, Lesesicht | Karte und Netzdarstellung, Entscheidungs-Oberfläche | Zustände, Dichte-Stufen, Heckwelle, Panels | Approved |
| Regel 20, Formel `wartezeit_kai_s` | `design/gdd/nachweis.md` Regel 3, Formulas `erklaerwert_rang` | Zähler der Wartezeit am Kai | vorhanden (Approved); Nachzug eingetragen 2026-11-21 |

## Acceptance Criteria

`qa-lead` konsultiert; die Zahlen sind nachgerechnet, die Kriterien nicht ausgeführt, weil es noch keinen Code gibt. Performance-Schwellen mit dem Zusatz „Vorschlag“ stehen nicht im GDD und brauchen eine Entscheidung des Nutzers.

**Testvoraussetzungen**

- Fixtures in `tests/fixtures/schiffe-und-reisen/`: Häfen 1 bis 6, Kennung 99 unbekannt. Besitzer 1 ist der Spieler, Besitzer 2 die KI. Klassen: K (Küstenfrachter, `kapazitaet` 120, `geschwindigkeit` 1200), H (Hochseefrachter, 300, 1800), Kennung 99 unbekannt.
- Regeldaten `S1`: `zeit_faktor_pm` 500, `grund_s` 1200, `je_teu_s` 6, `fuell_plan_pm` 500, `flotte_max` 150, `anteil_schiffe_pm` 700.
- Distanzen `W1` in sm: 1–2 100, 1–3 300, 1–4 180, 1–5 150, 1–6 60, 2–3 200, 2–4 120, 2–5 100, 2–6 60, 3–4 150, 3–5 150, 3–6 240, 4–5 100, 4–6 120, 5–6 120. Daraus folgt `reise_s` = Distanz · 150 (K) und Distanz · 100 (H).
- Linien über das echte System Liniennetz und Takt: L = [1, 2, 3] und M = [4, 5] von Besitzer 1, N = [5, 6] von Besitzer 2, alle Stufe 3 (`takt_s` 21600), solange nichts anderes genannt ist.
- S1, S2, … sind Schiffe von Besitzer 1 mit aufsteigender `quelle`. Zahlenwerte für `quelle` stehen nur in AC-7, weil sich Linien und Schiffe je Besitzer und Bereich einen Zähler teilen (Simulationskern Regel 16).
- T ist 1794090000. E ist der Fehlerzähler des Kerns, P die Zustandsprüfsumme.
- `EG-Double` ersetzt Engpass und Grundsätze in diesen ACs: je Hafen eine einstellbare Kaizahl (Standard 1), Warteschlange in Anfragereihenfolge (wie Grundsatz `zuerst_da`), antwortet `am_kai` oder `warten`, ruft bei Freigabe `kai_zugewiesen` für das nächste wartende Schiff und protokolliert `kai_anfragen`, `kai_freigeben`, `kai_verlassen`.
- `FN-Double` ersetzt Fracht und Nachfrage in den Integrationstests dieses GDD; das echte Verhalten steht in Fracht und Nachfrage (Regeln 9 bis 11, dort AC-49): liefert voreingestellte Posten je `(hafen, linie, richtung, frei)`, Standard keine, und protokolliert `ladung_holen`, `ladung_abgeben`, `ladung_zurueck` und `linie_bedient`.
- Zustände werden, wo nichts anderes steht, am Ende der genannten Sekunde gelesen.
- Szenario `SR`: `S1`, `W1`, `EG-Double` mit 1 Kai je Hafen, `FN-Double` mit 20 TEU je Anfrage (höchstens `frei`) und dem nächsten Hafen der Richtung als Ausstiegshafen. Besitzer 1 hat K an den Häfen 1, 4, 6 und H an 2, 5; Besitzer 2 hat zwei H an Hafen 5. Tag 0: `schiffszahl_setzen` L auf 4 und N auf 2. Tag 1: L auf 2. Tag 2: `takt_setzen` L auf Stufe 1. Tag 3: L auf 5. Tag 4: `linie_aufloesen` L. Ende nach Tag 6.
- „vorläufig“ kennzeichnet nur noch Kriterien, die an einer offenen Frage, einer Messung oder einer noch fehlenden UX-Spezifikation hängen. Alle MVP-GDDs, auch der Simulationskern, sind Approved (Gate-Check Lauf 3, 2026-11-23).
- Logic liegt in `tests/unit/schiffe_und_reisen/`, Integration in `tests/integration/schiffe_und_reisen/`. UI und Visual belegen Screenshots in `production/qa/evidence/`. Web-Prüfungen laufen über `playwright@claude-plugins-official`. Messungen auf dem iPhone 18 Pro laufen über eine Messseite auf dem Gerät, ihre JSON-Ergebnisse liegen ebenfalls in `production/qa/evidence/`.

**Formeln**

- **AC-1** (Logic) **GIVEN** die Eingaben der Tabelle, **WHEN** `reise_s` rechnet, **THEN** gilt die Ergebnisspalte.

| distanz | geschwindigkeit | zeit_faktor_pm | reise_s | Prüfpunkt |
| ---- | ---- | ---- | ---- | ---- |
| 670 | 1200 | 500 | 100500 | Beispiel |
| 65 | 1800 | 500 | 6500 | Beispiel |
| 30 | 3000 | 200 | 720 | Untergrenze |
| 1000 | 300 | 1000 | 1200000 | Obergrenze |
| 31 | 800 | 250 | 3488 | 3487,5 rundet auf |
| 35 | 3000 | 201 | 844 | 844,2 rundet ab |

- **AC-2** (Logic) **GIVEN** die Eingaben der Tabelle, **WHEN** `liegezeit_s` rechnet, **THEN** gilt die Ergebnisspalte.

| grund_s | je_teu_s | geloescht_teu | geladen_teu | liegezeit_s |
| ---- | ---- | ---- | ---- | ---- |
| 1200 | 6 | 0 | 0 | 1200 |
| 1200 | 6 | 1 | 0 | 1206 |
| 1200 | 6 | 100 | 80 | 2280 |
| 1200 | 6 | 120 | 120 | 2640 |
| 1200 | 6 | 300 | 300 | 4800 |
| 600 | 2 | 0 | 0 | 600 |
| 3600 | 20 | 2000 | 2000 | 83600 |

- **AC-3** (Logic) **GIVEN** die Eingaben der Tabelle, **WHEN** `halt_s` rechnet, **THEN** gilt die Ergebnisspalte.

| kapazitaet | fuell_plan_pm | grund_s | je_teu_s | halt_s | Prüfpunkt |
| ---- | ---- | ---- | ---- | ---- | ---- |
| 120 | 500 | 1200 | 6 | 1920 | Küstenfrachter |
| 300 | 500 | 1200 | 6 | 3000 | Hochseefrachter |
| 25 | 310 | 1200 | 6 | 1296 | 15,5 rundet auf 16 |
| 25 | 309 | 1200 | 6 | 1290 | 15,45 rundet ab auf 15 |
| 20 | 300 | 600 | 2 | 624 | Untergrenze |
| 2000 | 1000 | 3600 | 20 | 83600 | Obergrenze |

- **AC-4** (Logic) **GIVEN** `etappe_min_s` aus der Tabelle, **WHEN** `e_schiff_max` mit Ganzzahldivision rechnet, **THEN** gilt die Ergebnisspalte. Die Paare direkt am Vielfachen prüfen das Aufrunden. Zusätzlich gilt `etappe_min_s` = `reise_s` + `grund_s`: aus 6500, 9750 und 100500 werden mit 1200 die Werte 7700, 10950 und 101700.

| etappe_min_s | 1320 | 7700 | 10950 | 86399 | 86400 | 101700 | 129599 | 129600 | 259199 | 259200 | 1203600 |
| ---- | ---- | ---- | ---- | ---- | ---- | ---- | ---- | ---- | ---- | ---- | ---- |
| e_schiff_max | 197 | 34 | 24 | 4 | 3 | 3 | 3 | 2 | 2 | 1 | 1 |

- **AC-5** (Logic) **GIVEN** `besitzer_anz` 2 und die Eingaben der Tabelle, **WHEN** `flotte_grenze` mit Ganzzahldivision rechnet, **THEN** gilt die Ergebnisspalte. Die erste Zeile unterscheidet Ganzzahldivision (267) von `rund_div` (268).

| ereignisse_pro_tag | anteil_schiffe_pm | e_schiff_max | flotte_grenze |
| ---- | ---- | ---- | ---- |
| 26000 | 700 | 34 | 267 |
| 26000 | 700 | 24 | 379 |
| 26000 | 700 | 3 | 3033 |
| 26000 | 500 | 34 | 191 |
| 26000 | 900 | 34 | 344 |
| 0 | 700 | 34 | 0 |
| 1000000 | 900 | 1 | 450000 |

- **AC-6** (Logic) **GIVEN** eine Linie mit einem Abschnitt von 670 sm, `takt_s` 21600, **WHEN** die Bezugsklasse für `schiffe_bedarf` bestimmt wird, **THEN** ist sie bei 2 K und 1 H zugeteilten Schiffen K (`umlauf_s` 204840, Bedarf 10), bei 1 K und 2 H ist sie H (`umlauf_s` 140000, Bedarf 7), bei 1 K und 1 H ist sie K (kleinere `geschwindigkeit`), ohne Schiffe und für eine noch nicht angelegte Linie ist sie K.

**Schiff und Kommandos**

- **AC-7** (Logic) **GIVEN** ein Zustand ohne Stammobjekte der Besitzer 1 und 2, **WHEN** die Teilwirkung `schiff_anlegen` mit Hafen 4 und Klasse K für Besitzer 1 und für die KI (Besitzer 2) läuft, je mit der von der Prüfung vorgemerkten `quelle`, **THEN** haben die Schiffe `quelle` 8388608 beziehungsweise 20971520. Das Schiff von Besitzer 1 hat `linie` 0, `hafen` 4, Zustand Unzugeteilt, `ausscheidend` falsch, keine Posten und alle Felder aus Regel 1. `kai_anfragen` wird nicht gerufen (Regeln 1, 2, 7).
- **AC-8** (Logic) **GIVEN** Besitzer 1 und die Fälle der Tabelle, **WHEN** `schiff_anlegen` geprüft wird, **THEN** gilt die Ergebnisspalte. Jede Ablehnung lässt Log, P und E unverändert. 150 Schiffe von Besitzer 2 sperren Besitzer 1 nicht.

| Hafen | Klasse | Bestand | Ergebnis |
| ---- | ---- | ---- | ---- |
| 99 | K | 0 | `hafen_unbekannt` |
| 1 | 99 | 0 | `klasse_unbekannt` |
| 1 | K | 150 | `flotte_max` |
| 1 | K | 149 | angenommen, Bestand 150 |
| 99 | 99 | 150 | `hafen_unbekannt` |
| 1 | 99 | 150 | `klasse_unbekannt` |

- **AC-9** (Logic) **GIVEN** die Fälle der Tabelle, **WHEN** Besitzer 1 `schiffszahl_setzen` gibt, **THEN** gilt die Ergebnisspalte. Jede Ablehnung lässt Log, P, E und alle Schiffe unverändert; bei `zu_wenig_schiffe` wird kein Schiff zugeteilt.

| Linie | Zugeteilt / unzugeteilt | soll | Ergebnis |
| ---- | ---- | ---- | ---- |
| Kennung ohne Linie | | 1 | `linie_unbekannt` |
| N (fremd) | | 1 | `nicht_besitzer` |
| eigene aufgelöste Linie | | 1 | `linie_aufgeloest` |
| L | 2 / 1 | −1 | `soll_ungueltig` |
| L | 2 / 1 | 151 | `soll_ungueltig` |
| L | 2 / 1 | 2 | `soll_unveraendert` |
| L | 2 / 1 | 4 | `zu_wenig_schiffe` |
| L | 2 / 1 | 3 | angenommen |
| L | 2 / 1 | 0 | angenommen |
| L | 2 / 148 | 150 | angenommen |

- **AC-10** (Logic) **GIVEN** die Fehlerkombinationen der Tabelle, **WHEN** `schiffszahl_setzen` geprüft wird, **THEN** gilt jeweils der zuerst genannte Grund. `soll_unveraendert` und `zu_wenig_schiffe` schließen sich aus, weil gleiches Soll keine Schiffe braucht.

| Kombination | Grund |
| ---- | ---- |
| unbekannte Linie, soll −1 | `linie_unbekannt` |
| fremde aufgelöste Linie, soll −1 | `nicht_besitzer` |
| eigene aufgelöste Linie, soll −1 | `linie_aufgeloest` |
| L, 2 zugeteilt, `flotte_max` auf 1 gesenkt, soll 2 | `soll_ungueltig`, nicht `soll_unveraendert` |
| L, 1 unzugeteilt, soll 151 | `soll_ungueltig`, nicht `zu_wenig_schiffe` |

- **AC-11** (Logic) **GIVEN** L mit 1 zugeteilten Schiff, dazu je 1 unzugeteiltes eigenes Schiff, 1 ausscheidendes Schiff von L, 1 ausscheidendes Schiff von M, 1 Schiff in Fahrt auf M und 1 unzugeteiltes Schiff von Besitzer 2, **WHEN** soll 3 beziehungsweise 4 geprüft wird, **THEN** wird soll 3 angenommen und soll 4 mit `zu_wenig_schiffe` abgelehnt.
- **AC-12** (Logic) **GIVEN** die Kommandoregistrierung, **WHEN** sie gelesen wird, **THEN** enthält sie für dieses System genau `schiffszahl_setzen`; `schiff_anlegen` ist kein Eintrag, sondern Teil von `schiff_kaufen` (Investitionen und Netzstile AC-6). `schiffszahl_setzen` nimmt kein einzelnes Schiff, keinen Zielhafen und keine Abfahrt entgegen, und Spieler und KI nutzen denselben Eintrag (Regel 3).

**Zuteilung (Regeln 4 bis 6)**

- **AC-13** (Logic) **GIVEN** L ohne Schiffe und unzugeteilt S1 an Hafen 4 (näherer Wendehafen 150 sm), S2 an 5 (150), S3 an 6 (60), S4 an 1 (0), S5 an 2 (100), **WHEN** soll 1 bis 5 in je eigenem Lauf gesetzt wird, **THEN** sind es der Reihe nach {S4}, {S4, S3}, {S4, S3, S5}, {S4, S3, S5, S1}, {S4, S3, S5, S1, S2}. **GIVEN** zusätzlich ausscheidende S6 und S7 von L und nur S4 unzugeteilt, **WHEN** soll 1, 2, 3 in je eigenem Lauf gesetzt wird, **THEN** sind es {S6}, {S6, S7}, {S6, S7, S4}.
- **AC-14** (Integration) **GIVEN** `S1`, `W1` und ein unzugeteiltes Schiff, **WHEN** es in Sekunde T L zugeteilt wird, **THEN** gelten Ziel und Zeiten der Tabelle, Zustand Überführung, `t_start` T, `ladung_teu` 0, genau ein `ankunft`-Ereignis.

| Hafen | Klasse | Distanz zu 1 / zu 3 | Ziel | reise_s | t_ankunft |
| ---- | ---- | ---- | ---- | ---- | ---- |
| 4 | K | 180 / 150 | 3 | 22500 | T + 22500 |
| 5 | K | 150 / 150 | 1 | 22500 | T + 22500 |
| 6 | H | 60 / 240 | 1 | 6000 | T + 6000 |
| 2 | H | 100 / 200 | 1 | 10000 | T + 10000 |

- **AC-15** (Integration) **GIVEN** ein unzugeteiltes Schiff an Wendehafen 1 beziehungsweise 3, **WHEN** es in Sekunde T zugeteilt wird, **THEN** entsteht keine Reise, `kai_anfragen` kommt genau einmal in Sekunde T, und das Schiff ist bei freiem Kai Am Kai und bei belegtem Kai Wartet auf Kai. **GIVEN** das Startschiff einer neuen Welt an Wendehafen 1, **WHEN** der Startzustand in Sekunde T entsteht, **THEN** ist es Fährt mit `t_start` T und genau dem mit der Startzuteilung übergebenen Posten (ohne Übergabe `ladung_teu` 0), es gab je genau ein `abfahrt_reservieren` und `abfahrt_erfolgt` und weder `kai_anfragen` noch `ladung_holen`; an den nächsten beiden Häfen hat es je eine volle Liegezeit, und seine nächste Abfahrt `hin` liegt bei T + `takt_s`.
- **AC-16** (Integration) **GIVEN** H von Hafen 6, zugeteilt in T, **WHEN** es bei T + 6000 ankommt und seine Liegezeit bei T + 7200 endet, **THEN** reserviert es in Richtung `hin`, legt nach Hafen 2 ab und hat `t_ankunft` T + 17200. **GIVEN** K von Hafen 4, **WHEN** es bei T + 22500 an Hafen 3 ankommt und die Liegezeit bei T + 23700 endet, **THEN** reserviert es in Richtung `zurueck`, legt nach Hafen 2 ab und hat `t_ankunft` T + 53700.
- **AC-17** (Logic) **GIVEN** L mit S1 Fährt, S2 Überführung, S3 Am Kai, S4 Wartet auf Kai, S5 Wartet auf Abfahrt bis T + 43200, S6 Wartet auf Abfahrt bis T + 21600, S7 Fährt, **WHEN** soll in je eigenem Lauf von 7 auf 6, 5, 4, 3, 2, 1, 0 gesenkt wird, **THEN** kommt je Lauf das nächste Schiff der Folge S5, S6, S4, S3, S2, S7, S1 hinzu.
- **AC-18** (Integration) **GIVEN** das Aufgebot aus AC-17, **WHEN** soll 0 angenommen ist, **THEN** sind S4, S5, S6 sofort unzugeteilt, `kai_verlassen` kommt genau einmal für S4, S1, S2, S3, S7 behalten ihren Zustand und sind `ausscheidend`. `schiffe_zugeteilt` ist 0, L bleibt aktiv, der Takt bleibt, und `lage` ist `ohne_schiffe`. `FN-Double` protokolliert genau ein `linie_bedient(L, nein)`.
- **AC-19** (Integration) **GIVEN** ein ausscheidendes Schiff in Fahrt mit `t_ankunft` T + 30000 und ein ausscheidendes Schiff Am Kai, **WHEN** soll bei T + 100 so erhöht wird, dass beide zurückkommen, **THEN** ist `ausscheidend` gelöscht, `t_ankunft`, Liegezeitende, `planungsnummer` und geplante Ereignisse bleiben unverändert, und beide fahren danach normal weiter.
- **AC-20** (Integration) **GIVEN** L mit S1 Fährt und S2 K an Hafen 1 Wartet auf Abfahrt bis T + 20600, `letzte_gefahren` `hin` T − 1000, **WHEN** in Sekunde T zuerst soll 0 und dann soll 2 angenommen werden, **THEN** ist S2 nach dem ersten Kommando unzugeteilt und S1 `ausscheidend`. Nach dem zweiten ist S1 nicht mehr `ausscheidend`, S2 ist nach Regel 4 wieder zugeteilt und Am Kai, und seine Liegezeit endet bei T + 1200. Es reserviert T + 20600, bei T + 20600 entstehen genau eine Reise und ein `abfahrt_erfolgt`, `t_ankunft` ist T + 35600, und E bleibt unverändert. Das erste Kommando führt zu genau einem `linie_bedient(L, nein)`, das zweite zu genau einem `linie_bedient(L, ja)` im Protokoll des `FN-Double`.

**Ausscheiden am Ende**

- **AC-21** (Integration) **GIVEN** ein ausscheidendes Schiff in Überführung von Hafen 6 zu Hafen 1 mit H, **WHEN** es bei T + 6000 ankommt, **THEN** ist es an Hafen 1 unzugeteilt, ohne `kai_anfragen`. **GIVEN** ein ausscheidendes Schiff in Fahrt mit Posten 60 TEU (Ausstieg 3) und 40 TEU (Ausstieg 1), **WHEN** es an Hafen 2 ankommt, **THEN** gehen beide Posten mit 100 TEU über `ladung_zurueck` an Hafen 2, es gibt weder `ladung_abgeben` noch `kai_anfragen` noch `abfahrt_reservieren`, und das Schiff ist mit `ladung_teu` 0 unzugeteilt.
- **AC-22** (Integration) **GIVEN** das Schiff aus AC-25 mit Liegezeitende t + 1980, **WHEN** es während der Liegezeit `ausscheidend` wird, **THEN** bleibt das Liegezeitende t + 1980, bei t + 1980 kommt `kai_freigeben` genau einmal, alle 110 TEU gehen über `ladung_zurueck` an Hafen 2 zurück, es gibt kein `abfahrt_reservieren` und kein `abfahrt`-Ereignis, und das Schiff ist unzugeteilt.

**Umlauf (Regeln 8 bis 13)**

- **AC-23** (Integration) **GIVEN** S1 mit K an Hafen 1, freie Kais, keine Ladung, `letzte_abfahrt` in beiden Richtungen −1, **WHEN** S1 in Sekunde T L zugeteilt wird, **THEN** gilt die Tabelle. Zwischen den beiden Abfahrten aus Hafen 1 liegen 94800 s (2 · 45000 + 4 · 1200). Von T bis T + 96000 laufen 5 `liegezeit_ende`, 5 `abfahrt` und 4 `ankunft`. Die Reisen tragen die Kennungen (`quelle`, 0) bis (`quelle`, 4).

| Sekunde | Ereignis | Hafen | Reservierung | Ziel | t_ankunft |
| ---- | ---- | ---- | ---- | ---- | ---- |
| T + 1200 | Phase 20, dann 30 | 1 | `hin`, T + 1200 | 2 | T + 16200 |
| T + 16200 | Phase 40 | 2 | | | |
| T + 17400 | Phase 20, dann 30 | 2 | keine | 3 | T + 47400 |
| T + 47400 | Phase 40 | 3 | | | |
| T + 48600 | Phase 20, dann 30 | 3 | `zurueck`, T + 48600 | 2 | T + 78600 |
| T + 78600 | Phase 40 | 2 | | | |
| T + 79800 | Phase 20, dann 30 | 2 | keine | 1 | T + 94800 |
| T + 94800 | Phase 40 | 1 | | | |
| T + 96000 | Phase 20, dann 30 | 1 | `hin`, T + 96000 | 2 | T + 111000 |

- **AC-24** (Integration) **GIVEN** 2 Kais an Hafen 1, S1 aus AC-23 und S2 mit K, das bei T + 800 zugeteilt wird, **WHEN** die Liegezeit von S2 bei T + 2000 endet, **THEN** ruft S2 `kai_freigeben`, ist Wartet auf Abfahrt mit `t_abfahrt` T + 22800 und belegt 0 Kaiplätze. Bei T + 22800 legt S2 in Phase 30 ab und hat `t_ankunft` T + 37800.
- **AC-25** (Integration) **GIVEN** K in Richtung `hin` mit Posten 60 TEU (Ausstieg 2) und 40 TEU (Ausstieg 3), **WHEN** es an Zwischenhafen 2 den Kai in Sekunde t erhält und `FN-Double` 70 TEU liefert, **THEN** kommt in Sekunde t zuerst `ladung_abgeben` für 60 TEU, dann `ladung_holen(2, L, hin, 80)`. `ladung_teu` ist 110, `liegezeit_ende` t + 1980, und ein erst bei t + 100 eintreffender Posten führt zu keinem weiteren `ladung_holen`. Ein Schiff in der Warteschlange löscht und lädt erst bei der Kai-Zuweisung. Am Wendehafen ist `richtung` die der nächsten Abfahrt.
- **AC-26** (Integration) **GIVEN** der Ablauf aus AC-23, **WHEN** die Schiffe reservieren und ablegen, **THEN** gibt es je 3 `abfahrt_reservieren` und `abfahrt_erfolgt`, keines davon an Hafen 2.
- **AC-27** (Logic) **GIVEN** ein Schiff Wartet auf Abfahrt mit `planungsnummer` 5 und ein `abfahrt`-Ereignis mit Nummer 4, **WHEN** es läuft, **THEN** bleibt der Zustand, es gibt keine Reise und kein `abfahrt_erfolgt`, und E bleibt unverändert.

**Taktwechsel, Storno, Auflösung (Regeln 14 bis 16)**

- **AC-28** (Integration) **GIVEN** Stufe 1, `letzte_gefahren` beider Richtungen 1794100000, Wartende S1 `hin` auf 1794143200, S2 `hin` auf 1794186400, S3 `zurueck`, alle mit `planungsnummer` 4, **WHEN** in Sekunde 1794110000 `takt_setzen` auf Stufe 3 angenommen ist, **THEN** kommen `abfahrten_neu(L, hin, 2)` und `abfahrten_neu(L, zurueck, 1)` genau einmal. S1 hat 1794121600, S2 1794143200, S3 1794121600, alle `planungsnummer` 5. Bei 1794143200 legt nur S2 ab, das alte Ereignis von S1 tut nichts, bei 1794186400 geschieht nichts, und E bleibt unverändert. Die Zuordnung folgt bisheriger `t_abfahrt`, dann `quelle`, unabhängig von der Einfügefolge.
- **AC-29** (Integration) **GIVEN** S1 Am Kai an Hafen 1 mit Liegezeitende T + 1000 und `letzte_abfahrt` `hin` T, **WHEN** bei T + 100 von Stufe 3 auf Stufe 1 gewechselt wird, **THEN** ist S1 nicht unter den wartenden Schiffen, seine `planungsnummer` bleibt, und bei T + 1000 reserviert es T + 43200.
- **AC-30** (Integration) **GIVEN** `takt_s` 21600, `letzte_gefahren` 1794090000, Wartende S1 auf 1794111600 und S2 auf 1794133200, **WHEN** bei 1794095000 soll um 1 gesenkt wird, **THEN** wird S2 unzugeteilt, `abfahrt_storniert(L, hin, 1)` wird im selben Schritt gerufen, S1 behält 1794111600 mit erhöhter `planungsnummer` und legt dort genau einmal ab, das alte Ereignis von S2 tut nichts, und E bleibt unverändert.
- **AC-31** (Integration) **GIVEN** L mit S1 Wartet auf Abfahrt mit 20 TEU an Hafen 1, S2 Wartet auf Kai, S3 Am Kai, S4 Fährt zu Hafen 2, **WHEN** `linie_aufgeloest` eintrifft, **THEN** sind S1 und S2 sofort unzugeteilt, `abfahrt_storniert` wird nicht gerufen, die 20 TEU gehen an Hafen 1 zurück, und das alte Abfahrtsereignis tut nichts. S3 und S4 sind `ausscheidend`, S4 ist nach Ankunft an Hafen 2 unzugeteilt, es gibt kein weiteres `abfahrt_reservieren`, und E bleibt unverändert. `FN-Double` protokolliert genau ein `linie_bedient(L, nein)`, im selben Schritt wie die Rückgabe der 20 TEU.

**Ladung (Regeln 17 bis 19)**

- **AC-32** (Integration) **GIVEN** `SR`, **WHEN** nach jedem Ereignis die Posten summiert werden, **THEN** ist die Summe nie größer als `kapazitaet`, und jeder an `ladung_abgeben` übergebene Posten hat unveränderte Kennung, Menge und Ausstiegshafen. **GIVEN** ein Schiff Wartet auf Abfahrt mit 80 TEU an Hafen 1, **WHEN** es unzugeteilt wird, **THEN** gehen die 80 TEU im selben Schritt über `ladung_zurueck` an Hafen 1, `ladung_teu` ist 0. Für Wartet auf Kai gilt dasselbe.
- **AC-33** (Integration) **GIVEN** K mit 40 TEU an Bord, nichts zu löschen, `frei` 80, **WHEN** `FN-Double` einen Posten von 90 TEU liefert, **THEN** gehen die 90 TEU im selben Schritt zurück, E steigt um 1, `ladung_teu` bleibt 40, die Liegezeit ist 1200 s. **WHEN** es stattdessen 30 TEU gültig und 20 TEU mit Ausstieg 6 liefert, **THEN** bleiben die 30 TEU an Bord, die 20 TEU gehen zurück, E steigt um 1, `ladung_teu` ist 70, die Liegezeit ist 1380 s. **GIVEN** K leer an Hafen 2 auf L in Richtung `hin`, **WHEN** `FN-Double` je 20 TEU mit Ausstieg 3, 2 und 1 liefert, **THEN** bleiben nur die 20 TEU mit Ausstieg 3 an Bord, 40 TEU gehen im selben Schritt zurück, E steigt um 1.
- **AC-34** (Integration) **GIVEN** K mit 110 TEU an Bord, davon 60 TEU mit Ausstieg 2, und Regeldaten mit `kapazitaet` 100, **WHEN** geladen wird, **THEN** bleiben alle Posten an Bord und `frei` ist 0. **WHEN** das Schiff an Hafen 2 die 60 TEU löscht, **THEN** ist `frei` 50.

**Zustände**

- **AC-35** (Integration) **GIVEN** ein Schiff im Ausgangszustand der Tabelle, **WHEN** der Auslöser eintritt, **THEN** erreicht es den Zielzustand; `kai_freigeben` und `kai_anfragen` passen zur Kai-Spalte des GDD.

| Nr. | Von | Auslöser | Nach |
| ---- | ---- | ---- | ---- |
| 1 | Unzugeteilt | Zuteilung, Hafen ist kein Wendehafen der Linie | Überführung |
| 2 | Unzugeteilt | Zuteilung am Wendehafen, Kai frei | Am Kai |
| 3 | Unzugeteilt | Zuteilung am Wendehafen, Kai belegt | Wartet auf Kai |
| 3a | Unzugeteilt | Startzuteilung bei der Gründung (Regel 5), ohne `kai_anfragen`, mit oder ohne Posten | Fährt |
| 4, 5 | Überführung | Ankunft, Kai frei beziehungsweise belegt | Am Kai beziehungsweise Wartet auf Kai |
| 6 | Überführung | Ankunft, `ausscheidend` | Unzugeteilt |
| 7, 8 | Fährt | Ankunft, Kai frei beziehungsweise belegt | Am Kai beziehungsweise Wartet auf Kai |
| 9 | Fährt | Ankunft, `ausscheidend` | Unzugeteilt |
| 10 | Wartet auf Kai | Kai-Zuweisung | Am Kai |
| 11, 12 | Wartet auf Kai | Regel 6 beziehungsweise Regel 16 | Unzugeteilt |
| 13 | Am Kai | Liegezeitende am Zwischenhafen | Fährt |
| 14 | Am Kai | Liegezeitende am Wendehafen, Abfahrt jetzt | Fährt |
| 15 | Am Kai | Liegezeitende am Wendehafen, Abfahrt später | Wartet auf Abfahrt |
| 16 | Am Kai | Liegezeitende, `ausscheidend` | Unzugeteilt |
| 17 | Wartet auf Abfahrt | `t_abfahrt` erreicht | Fährt |
| 18, 19 | Wartet auf Abfahrt | Regel 6 beziehungsweise Regel 16 | Unzugeteilt |

- **AC-36** (Integration) **GIVEN** `SR`, **WHEN** nach jedem Ereignis und Kommando jedes Schiff gelesen wird, **THEN** ist jeder Zustandswechsel eines der Paare aus AC-35, und die Zahl der Schiffe Am Kai je Hafen gleicht der Kaibelegung im `EG-Double`.

**Phasen**

- **AC-37** (Integration) **GIVEN** an Hafen 2 mit einem Kai in Sekunde t `liegezeit_ende` von A, `abfahrt` von B, `ankunft` von C, eingefügt in der Folge C, B, A, **WHEN** t läuft, **THEN** ist die Reihenfolge A (Phase 20), B (30), C (40), `kai_freigeben` von A kommt vor `kai_anfragen` von C, und C ist Am Kai. Kommen zwei Schiffe in derselben Sekunde an, erhält die kleinere `quelle` den Kai. Ein Reservieren in Phase 20 mit Ergebnis t führt zur Abfahrt in Phase 30 derselben Sekunde, E bleibt unverändert.
- **AC-38** (Integration) **GIVEN** L mit genau zwei Schiffen, S1 mit `ankunft` und S2 Wartet auf Abfahrt mit `abfahrt` in Sekunde t, **WHEN** in t soll 1 angenommen wird, **THEN** wirkt das Kommando in Phase 255 nach beiden Ereignissen: S1 (Am Kai) wird `ausscheidend`, S2 (Fährt) bleibt zugeteilt.
- **AC-39** (Integration) **GIVEN** `letzte_gefahren` −1 und ein Taktwechsel auf `takt_s` 21600 mit n = 1 in Sekunde 1794110000, **WHEN** `abfahrten_neu` 1794110001 liefert, **THEN** läuft die Abfahrt in Phase 30 von 1794110001. **WHEN** eine Attrappe von Liniennetz und Takt die Kommandosekunde 1794110000 liefert, **THEN** läuft die Abfahrt ebenfalls in Phase 30 von 1794110001, und E bleibt unverändert.

**Daten und Grenzen**

- **AC-40** (Integration) **GIVEN** S1 in Fahrt mit `t_ankunft` X und S2 Am Kai mit Liegezeitende Y, **WHEN** Regeldaten mit `zeit_faktor_pm` 250 und `grund_s` 600 geladen werden, **THEN** bleiben X und Y. Die nächste Reise von K über 200 sm dauert 15000 s, die nächste leere Liegezeit 600 s.
- **AC-41** (Logic) **GIVEN** Bestand 5 und `flotte_max` 3, **WHEN** Regeldaten geladen werden und `schiff_anlegen` läuft, **THEN** bleibt der Bestand 5, die Prüfung liefert `flotte_max` bei Bestand 5 und 3 und nimmt bei Bestand 2 an (Bestand aus Fixture gesetzt).
- **AC-42** (Logic) **GIVEN** S1 Wartet auf Abfahrt mit erschöpftem Reisezähler, **WHEN** `abfahrt` läuft, **THEN** entsteht weder Reise noch Ereignis, E steigt um 1, der Zustand bleibt. **GIVEN** K über 100 sm, **WHEN** die Abfahrt bei 8589919591 beziehungsweise 8589919592 läuft, **THEN** ist `t_ankunft` 8589934591 und geplant, beziehungsweise es wird nichts geplant, E steigt um 1, der Zustand bleibt.

**Determinismus**

- **AC-43** (Integration) **GIVEN** `SR`, **WHEN** es zweimal headless läuft, einmal mit umgekehrter Einfügefolge gleichzeitiger Ereignisse, **THEN** sind der Zustandsschlüssel `schiffe`, Log und P bitgleich, und E ist 0. Dasselbe gilt für den Web-Build in Chromium und in Safari auf dem iPhone 18 Pro.
- **AC-44** (Integration) **GIVEN** `SR`, **WHEN** es sekundenweise live, in einem Stück nachgeholt und mit Speichern und Laden am Ende von Tag 3 läuft, **THEN** ist P in allen drei Läufen gleich.
- **AC-45** (Integration) **GIVEN** `SR`, **WHEN** der Zustand gelesen wird, **THEN** liegt er unter `schiffe`, Version 1, Schiffe aufsteigend nach `quelle`, und das System hat 0 Zufallsziehungen. **WHEN** ein Fork `schiffszahl_setzen` ausführt, **THEN** bleibt P des Hauptverlaufs unverändert.

**Lesesicht**

- **AC-46** (Logic) **GIVEN** H in Fahrt von Hafen 2 nach 3, `hin`, `t_start` T, 180 TEU, **WHEN** die Lesesicht gelesen wird, **THEN** enthält sie genau `quelle`, `besitzer`, `klasse`, `linie`, `zustand`, `ausscheidend`, `hafen`, `ziel_hafen` 3, `richtung` `hin`, `t_start` T, `t_ankunft` T + 20000, `t_abfahrt` keine Zeit, `ladung_teu` 180, dazu je Linie `schiffe_zugeteilt` und je Besitzer die Flotte je Klasse und `wartezeit_kai_s`. P und E bleiben unverändert, die Protokolle der Attrappen bleiben leer. Liegt H Am Kai im Wendehafen, das Ende der Liegezeit bei T + 1200 und die nächste freie Abfahrt der neuen Richtung bei T + 60000, ist `t_abfahrt` T + 60000; im Zwischenhafen T + 1200.
- **AC-47** (Logic) **GIVEN** L ohne Schiffe, K an Hafen 6 und K an Hafen 4, **WHEN** in T `zuteilung_vorschau(L, 2)` tausendmal gelesen wird, **THEN** liefert sie jedes Mal 2 Schiffe und früheste Ankunft T + 9000; P, Log, E und alle Zähler bleiben unverändert, die Protokolle der Attrappen bleiben leer. Das anschließende Kommando ergibt 2 Überführungen mit kleinstem `t_ankunft` T + 9000.
- **AC-48** (Logic) **GIVEN** L mit 3 zugeteilten Schiffen, **WHEN** `zuteilung_vorschau(L, 1)` gelesen wird, **THEN** liefert sie 2 betroffene Schiffe, und P bleibt unverändert. Die früheste Ankunft ist `KEINE`.

**UI und Visual** (Screenshots im Hochformat des iPhone 18 Pro)

- **AC-49** (Visual) **GIVEN** eine Szene mit je einem eigenen Schiff je Zustand, einem ausscheidenden in Fahrt und einem fremden auf einer Linie, **WHEN** der Screenshot `sr-zustaende.png` entsteht, **THEN** sind Fährt, Wartet auf Kai, Am Kai, Wartet auf Abfahrt und das fremde Schiff gefüllt, Überführung, Unzugeteilt und `ausscheidend` sind Umriss mit Kontur in Knochenweiß. Der Hochseefrachter behält im Umriss seinen Querstrich. Kein Rumpf trägt Zinnober, Messing oder Glow; Hausfarbe steht nur gedämpft auf den Kisten gefüllter eigener Rümpfe mit Ladung (Karte und Netzdarstellung, Regel 23).
- **AC-50** (Visual) **GIVEN** per Fixture erzwungene Dichte-Stufen, **WHEN** die Screenshots `sr-dichte-1.png` bis `sr-dichte-3.png` entstehen, **THEN** gilt die Tabelle; die Ziffer nennt immer die Gesamtzahl der Gruppe, am Kai steht höchstens ein Rumpf je Route. Bei 150 fahrenden eigenen Rümpfen sind alle 150 gezeichnet. Die Tabelle gilt für Häfen, die im Bild mindestens 106 dp auseinander liegen; darunter gilt Karte und Netzdarstellung, Regel 10 und AC-46.

| Stufe | Schiffe je Gruppe | Kette Wartet auf Kai | Abfahrtsreihe | Reede-Feld |
| ---- | ---- | ---- | ---- | ---- |
| 1 | 3 | 3 Rümpfe, keine Ziffer | 3 Rümpfe, keine Ziffer | 3 Rümpfe, keine Ziffer |
| 1 | 4 | 3 Rümpfe, Ziffer 4 | 3 Rümpfe, Ziffer 4 | 3 Rümpfe, Ziffer 4 |
| 2 | 4 | 3 Rümpfe, Ziffer 4 | 1 Rumpf, Ziffer 4 | 1 Rumpf, Ziffer 4 |
| 3 | 4 | 3 Rümpfe, Ziffer 4 | Sammelziffer 8 am Hafen | in der Sammelziffer enthalten |

- **AC-51** (Visual) **GIVEN** live eigene Rümpfe in Fährt, in Überführung und `ausscheidend` in Fahrt, dazu stehende und fremde fahrende Rümpfe, **WHEN** der Screenshot `sr-heckwelle.png` entsteht, **THEN** tragen die drei eigenen fahrenden Rümpfe je 3 Marken im Abstand von 8 dp, auf der Route Striche von 2 × 4 dp in Petrol, auf der Überführung Punkte von 2 dp in Knochen-Zwei. Stehende und fremde Rümpfe tragen keine.
- **AC-52** (Visual) **GIVEN** dieselbe Szene, **WHEN** bei reduzierter Bewegung (`sr-heckwelle-reduziert.png`) und im Zeitraffer der Rückkehr (`sr-heckwelle-zeitraffer.png`) aufgenommen wird, **THEN** ist in beiden Bildern keine Marke zu sehen, die Rümpfe bleiben sichtbar.
- **AC-53** (Logic) **GIVEN** `SR`, **WHEN** es einmal mit Heckwelle und einmal ohne läuft, **THEN** ist P gleich. Die Phase der Heckwelle je Rumpf ist `quelle mod 1600` ms.
- **AC-54** (UI) **GIVEN** ein fahrender Rumpf der Linie Nord, **WHEN** auf seine Mitte getippt wird, **THEN** meldet die Karte den Treffer eigene Linie Nord, und das Panel der Linie öffnet; ein Schiffs-Panel öffnet nicht. **GIVEN** das Panel der Linie Nord, **WHEN** „Schiffe dieser Linie“ und dann ein Schiff getippt wird, **THEN** öffnet dessen Schiffs-Panel; dasselbe gilt für die Schiffsliste im Hafen-Panel. Beleg: `sr-schiff-ansehen.png`.
- **AC-55** (UI) **GIVEN** das Panel der Linie und das Schiffs-Panel, **WHEN** die Größen gemessen werden, **THEN** messen Plus, Minus, „Auf Bedarf“, „Schiffszahl setzen“ und „Zur Linie“ je mindestens 44 × 44 dp. Beleg: `sr-tippflaechen.png` mit eingeblendeten Rahmen.
- **AC-56** (UI) **GIVEN** die Fälle der Tabelle, **WHEN** das Kommando abgelehnt wird, **THEN** steht der Text im Knochenweiß des Panels, die Karte gleicht dem Bild davor, kein Zinnober erscheint, P bleibt unverändert. Unerreichbare Gründe werden per Test-Hook ausgelöst. Beleg: `sr-ablehnung-[grund].png`.

| Grund | Text |
| ---- | ---- |
| `zu_wenig_schiffe` (0 zugeteilt, 2 frei, soll 3) | Nur 2 freie Schiffe. |
| `zu_wenig_schiffe` (0 zugeteilt, 1 frei, soll 3) | Nur 1 freies Schiff. |
| `soll_unveraendert` | Diese Schiffszahl gilt schon. |
| `flotte_max` | Mehr Schiffe gehen nicht. |
| `linie_unbekannt`, `linie_aufgeloest` | Diese Linie gibt es nicht mehr. |
| `hafen_unbekannt`, `klasse_unbekannt`, `nicht_besitzer`, `soll_ungueltig` | Das geht gerade nicht. |

- **AC-57** (UI) **GIVEN** das Schiffs-Panel, **WHEN** die Fälle je Screenshot belegt werden, **THEN** gilt: Fährt zeigt „Fährt auf Linie X“ und „hin“ oder „zurück“. Unzugeteilt zeigt „Frei auf Reede in Hafen X“ ohne Richtungszeile. `ausscheidend` mit Ladung zeigt „Scheidet aus der Linie X aus“, „Danach frei auf Reede in Hafen X“ und „Ladung geht bei Ankunft zurück an den Hafen.“ Bei 21600 s Restzeit steht „Ankunft in 6 h“, bei 3599 s „unter 1 h“. Bei Ladung steht „180 von 300 TEU“, bei Überführung „leer“ ohne Richtungszeile. In der Hafenaufteilung entfallen Zeilen mit Wert 0. Bei Vorschau 2 und früheste Ankunft in 21600 s steht „2 Schiffe kommen dazu. Erstes am Wendehafen in etwa 6 h.“, beim Senken um 2 „2 Schiffe scheiden aus.“
- **AC-58** (UI) **GIVEN** das Panel der Linie, **WHEN** Plus, Minus oder „Auf Bedarf“ getippt wird, **THEN** ändert sich die Zielzahl, Log, P und Karte bleiben unverändert; die Wahl besteht nur bei Ziel ≠ aktuell, Ziel zurück auf aktuell hebt sie auf (UX-Spec `panels.md`, P8). Minus sperrt bei 0, Plus bei Ziel = aktuell + freie Schiffe mit dem Text zu `zu_wenig_schiffe` (UX-Spec `panels.md`, Z2), höchstens aber bei `flotte_max` 150, „Auf Bedarf“ setzt `schiffe_bedarf` der aktuellen Stufe, höchstens aktuell + freie Schiffe; bei 4 Schiffen, 2 freien und Bedarf 7 ist das Ziel 6 und der Text zu `zu_wenig_schiffe` steht, bei Bedarf = aktuell ist „Auf Bedarf“ gesperrt (UX-Spec `panels.md`, Z2, Entscheidung des Nutzers 2026-12-08). Erst „Schiffszahl setzen“ erzeugt ein Kommando, die Karte ändert sich erst nach der Journal-Bestätigung. Bei reduzierter Bewegung erscheint nur das Schlussbild.

**Performance**

- **AC-59** (Integration, Spike-Wert 7000) **GIVEN** 2 × 150 Schiffe am Zwischenhafen mit `liegezeit_ende` in derselben Sekunde t, **WHEN** t läuft, **THEN** laufen in t genau 600 Ereignisse, keines wird verschoben, E bleibt unverändert. **GIVEN** `SR`, **THEN** erzeugt kein Schiff mehr als 2 Ereignisse je Sekunde, weil `grund_s` ≥ 600 und `reise_s` ≥ 720 gelten.
- **AC-60** (Integration, Spike-Wert 7000) **GIVEN** per Fixture 3500 Schiffe mit `liegezeit_ende` in t am Zwischenhafen, **WHEN** t läuft, **THEN** laufen 7000 Ereignisse in t, und E bleibt unverändert. **GIVEN** 3501 Schiffe, **THEN** laufen in t 3501 Ereignisse in Phase 20 und 3499 in Phase 30, die beiden `abfahrt`-Ereignisse der größten `quelle` wandern nach t + 1, E steigt um 2, und diese Schiffe haben `t_start` t + 1.
- **AC-61** (Integration, Messung am Gerät, Spike-Wert 7000; Schwellen Vorschlag) **GIVEN** das iPhone 18 Pro, Safari, Web-Build, das Fixture mit 3500 Schiffen aus AC-60 und echte Ereignis-Handler, **WHEN** die 7000 Ereignisse fällig werden, gemessen in 5 Läufen nach einem Warmlauf, Median und Maximum berichtet, **THEN** bleibt der Kern in allen Läufen in Live, der Rückstand bleibt unter `live_rueckstand_max_s` 5, alle 7000 Ereignisse sind nach höchstens 1000 ms Wanduhr abgearbeitet, und im Messfenster liegen höchstens 3 Bildintervalle bei 33 ms oder mehr. Rechnerisch ergeben die Platzhalter 266000 µs, 31 Scheiben und 516677 µs. Die Grenze `scheiben_budget_us` + `c_max_us` ist hier nicht prüfbar, weil sie unter der Messschwelle von 10 ms liegt.
- **AC-62** (Visual, Messung am Gerät; Schwellen Vorschlag) **GIVEN** das iPhone 18 Pro, Safari, 150 eigene fahrende Rümpfe, **WHEN** dieselbe Szene je 5-mal nach einem Warmlauf 60 s lang mit und ohne Heckwelle läuft, einmal im Ruhezustand und einmal mit laufender Prognose bei vollem `scheiben_budget_us`, **THEN** gilt je Bedingung mit Heckwelle: mindestens 3564 Bilder in 60 s, höchstens 36 Intervalle bei 33 ms oder mehr, höchstens 36 Bilder weniger als ohne Heckwelle, und die Draw-Calls je Bild steigen um höchstens 1. JSON je Lauf in `production/qa/evidence/`.
- **AC-63** (Logic, Regel 20, Formel `wartezeit_kai_s`) **GIVEN** S1 von Besitzer 1 tritt in T in Wartet auf Kai ein, S2 von Besitzer 1 in T + 100, S1 verlässt die Warteschlange in T + 400, **WHEN** in T + 1000 gelesen wird, **THEN** ist `wartezeit_kai_s` von Besitzer 1 gleich 1 300 (400 + 900); ein Schiff von Besitzer 2 in der Warteschlange ändert den Wert nicht. Der Zähler liegt unter `schiffe`, Version 1, und geht in P ein.

## Open Questions

| Frage | Verantwortlich | Ziel |
| ---- | ---- | ---- |
| Kai-Zahl, Reihenfolge, Position in der Warteschlange | Engpass und Grundsätze | Beantwortet: Engpass und Grundsätze Regeln 1 bis 8 |
| Kosten der Klassen, Ausgleich der 3,7-fachen Leistung | Wirtschaft und Abrechnung | Beim GDD Wirtschaft und Abrechnung |
| Zoom, Kartenmaßstab, Kollisionskriterium und Hysterese der Dichte-Stufen | Karte und Netzdarstellung | Beantwortet 2026-11-16: Karte und Netzdarstellung, Regeln 4, 5, 11 und Formel `dichte_stufe` |
| `ereignisse_pro_tag`, `anteil_schiffe_pm`, Render-Budget messen; Schwellen in AC-61 und AC-62 sind Vorschläge | Spike oder Prüfpunkt A | Vor der Produktion |
| Beleg für 100 ms, 200 ms und „Rümpfe springen nie“ braucht eine Aufnahme mit Frame-Zeiten | UX-Spezifikation, QA | Vor der Produktion |
| Töne für Spielerbefehle | `audio-director` | Bei Audio |
| Zeitfaktor, Liegezeit, Umriss bei 14 dp, Heckwelle, Überlappung | Spieltest | Prüfpunkt A |
