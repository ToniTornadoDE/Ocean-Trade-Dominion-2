# Wirtschaft und Abrechnung

> **Status**: Approved
> **Author**: Nutzer + Claude (economy-designer, systems-designer, qa-lead)
> **Last Updated**: 2026-12-24 (Visual/Audio und Game Feel: Erlös der Eröffnungsfahrt auf der Karte; Entscheidung des Nutzers 2026-12-24, neuer Einstieg); zuvor 2026-12-22 (Regel 9: Stichtage erscheinen in der Ortszeit des Geräts, gerechnet wird weiter in Weltzeit; Entscheidung des Nutzers 2026-12-22, „Ja“); zuvor 2026-12-08 (UX-Nachzüge aus `kontor.md` KO4 bis KO8, KO11, KZ1, KZ2, KZ4 und `investieren.md` IV5, Entscheidungen des Nutzers 2026-12-07 und 2026-12-08); zuvor 2026-12-06 (Folge-Änderungen aus ADR-0001 bis ADR-0008, freigegeben vom Nutzer); zuvor 2026-11-23 (veraltete Vorläufig-Tags bereinigt, Gate-Check Lauf 3); zuvor 2026-11-22 (Warnungen aus dem Cross-Review: W6, W9, W19, D1, D3); zuvor 2026-11-22 (Status-Zellen „Designed“ und „nicht entworfen“ auf Approved; zuvor 2026-11-21 (Cross-Review S1-b; Nachzüge Zeitraffer, Rückkehr, Logbuch und Nachweis))
> **Last Verified**: 2026-11-13
> **Implements Pillar**: Säule 4 (Kurzer Besuch, volle Wirkung), Säule 5 (Meine Reederei), Säule 3 (Jeder Eingriff zeigt sich)

## Summary

Wirtschaft und Abrechnung führt das Geld jeder Reederei. Abgelieferte Fracht bringt Erlöse nach Grundbetrag und Direktdistanz; Betriebskosten, Zinsen und Tilgung rechnet zweimal täglich ein Stichtag um 06:00 und 18:00 Weltzeit ab. Der Spieler wägt nur ab, wann er investiert und wie viel Kredit er nimmt; Konkurs gibt es nicht.

> **Quick reference** — Layer: `Core` · Priority: `MVP` · Key deps: `Simulationskern, Weltdaten, Fracht und Nachfrage, Schiffe und Reisen`

## Overview

Wirtschaft und Abrechnung führt das Geld jeder Reederei. Jede abgelieferte Ladung bringt einen Erlös aus einem Grundbetrag und einem Betrag je Seemeile der Direktdistanz von Herkunft zu Ziel aus den Weltdaten. Jedes Schiff kostet einen festen Betrag je Tag, ob es fährt oder auf Reede liegt, und beim Kauf seinen Kaufpreis. Beide Werte stehen in der Zeile seiner Klasse in den Weltdaten, ihre Zahlen legt dieses GDD fest. Erlöse und Kosten sammeln sich in der laufenden Periode im Hauptbuch. Das Hauptbuch ist je Besitzer und Art verdichtet. Zweimal täglich, um 06:00 und 18:00 Weltzeit, bucht ein Stichtag den Saldo der Periode auf die Kasse (Gutschrift am Stichtag, Entscheidung des Nutzers). Der Stichtag ist ein Ereignis im Terminkalender des Simulationskerns und läuft beim Nachholen genau wie live. Eine Abrechnung kann deshalb nicht verpasst werden, und wer seltener kommt, verliert nichts (Säule 4).

Ausgeben darf der Spieler jederzeit, aber nur aus der Kasse. Was gekauft wird, entscheidet Investitionen und Netzstile; Wirtschaft liefert Preis, Deckungsprüfung und Buchung. Fällt die Kasse an einem Stichtag unter null, wird das Minus automatisch zum Dispo. Daneben kann der Spieler bis zu einem Rahmen bewusst Kredit aufnehmen, um früher zu investieren. Zinsen fallen nur am Stichtag an und sind gedeckelt, damit Abwesenheit keine Spirale auslöst. Es gibt keinen Konkurs und keine Zwangsverkäufe.

Für den Spieler ist die Abrechnung der Takt des Geldes: Zweimal am Tag sieht er, was sein Netz verdient hat, und entscheidet, wohin das Geld geht. Ohne dieses System gäbe es keinen Grund, zwischen Investitionen abzuwägen, und Prognose und Nachweis hätten keinen gemeinsamen Maßstab in Geld. Die KI-Reederei rechnet nach denselben Regeln.

## Player Fantasy

„Mein Netz hat über Nacht verdient.“ Der Spieler ist Reeder, der Bilanz zieht, nicht Buchhalter. Er öffnet morgens, und die Abrechnung um 06:00 ist schon gelaufen, auch während er schlief (Säule 4). Ein Blick zeigt den Saldo der Nacht, den Verlauf über die letzten Perioden und was die Kasse jetzt erlaubt. Es gibt keine Belege und keine Einzelbuchungen, nur die Frage „Wohin mit dem Geld?“. Diese Frage führt direkt zu Investitionen, und dort entsteht der eigene Netzstil (Säule 5).

Darunter wirkt das System indirekt: Geld ist der gemeinsame Maßstab, in dem Prognose und Nachweis zeigen, ob ein Eingriff sich lohnt (Säule 3). Der Kredit ist ein Hebel für das eigene Netz („Ich setze auf meine Linie“): Wer ihn nutzt, wächst schneller. Er bleibt gedeckelt, damit aus dem Hebel nie eine Sorge wird, die nur Anwesenheit lindert. Dass volles Ausschöpfen fast immer richtig ist, ist hingenommen; `zins_bp` bleibt 100 und wird im Spike gemessen (Entscheidung des Nutzers, 2026-11-22, Cross-Review D1).

`creative-director` nicht konsultiert (Lean-Modus); vor der Produktion manuell prüfen.

## Detailed Design

### Core Rules

**Konto**

1. Jeder Besitzer ab 1 (Spieler und KI-Reederei) hat genau ein Konto. Das Konto ist ein Stammobjekt (Simulationskern Regel 16) mit `quelle`, `besitzer`, `kasse`, `schuld`, der laufenden Periode, dem Hauptbuch und den Kaufmarken der Periode. Es entsteht mit dem Besitzer im Startzustand und hat dann `kasse` = `startkapital` und `schuld` = 0. Die Welt (Besitzer 0) hat kein Konto. Die `quelle` des Kontos ist die reservierte letzte Laufnummer des Besitzers in Bereich 1: `quelle = besitzer · 2^23 + (2^23 − 1)`, also 16 777 215 für Besitzer 1 und 25 165 823 für Besitzer 2 (ADR-0005 Abschnitt 6). Kein Zähler vergibt diese Nummer; das Konto verschiebt deshalb keine andere `quelle`.
2. Alle Geldwerte sind Ganzzahlen in der Einheit Geld mit der `skala` aus den Formulas. Alle Divisionen nutzen `rund_div`; `ab_div` gilt nur an den in den Formulas genannten Stellen. Es gibt kein Fließkomma (Simulationskern Regeln 7 und 8). Spieler und KI-Reederei rechnen nach denselben Regeln und Werten.
3. `kasse` darf negativ werden, aber nur durch einen Stichtag (Regel 9). Ein Kauf oder eine Tilgung führt nie unter null; einzige Ausnahme ist ein Programmfehler in `kauf_buchen` (Edge Cases, Kauf). Ist `kasse` negativ, heißt dieser Betrag Dispo.

**Laufende Periode**

4. Eine Periode reicht von einem Stichtag bis zum nächsten. Die erste Periode eines Kontos beginnt mit seiner Anlage. Die laufende Periode sammelt Erlöse, abgelieferte TEU, Käufe, Kreditaufnahmen und Tilgungen.
5. **Erlös.** Meldet Fracht und Nachfrage `fracht_abgeliefert(besitzer, herkunft, ziel, menge)`, rechnet Wirtschaft den Erlös nach den Formulas aus Herkunft, Ziel und Menge. Er kommt sofort in die laufende Periode des Besitzers, nicht in die Kasse.
6. **`erloes_je_teu(herkunft, ziel)`** ist eine reine Funktion ohne Zustandsänderung; sie erhöht auch keinen Fehlerzähler. Fehlt das Paar oder ist Herkunft gleich Ziel, liefert sie nur den Grundanteil. Den Fehlerzähler erhöht allein der Pfad von `fracht_abgeliefert` (Regel 5, Edge Cases). Prognose, Engpass und Grundsätze („wertvolle Fracht zuerst“) und die Oberfläche können damit den Wert einer Ladung lesen.

**Ausgeben**

7. **Kauf.** Wirtschaft entscheidet nicht, was gekauft wird; das tut das auslösende System, im MVP Investitionen und Netzstile. In der Prüfung seines Kommandos ruft es `kauf_pruefen(besitzer, betrag)`. Die Antwort ist in dieser Reihenfolge `betrag_ungueltig` (Betrag ≤ 0), `kein_konto` (Besitzer 0 oder ohne Konto), `kasse_reicht_nicht` (`kasse` < `betrag`) oder `ok`. Nimmt der Kern das Kommando an, ruft es in der Wirkung `kauf_buchen(besitzer, betrag, art, klasse)`. `art` ist `schiff` oder eine Investitionsart, die Investitionen und Netzstile festlegt (`linie`, `kai`, `region`; Nachzug 2026-11-14); `klasse` gilt nur bei `schiff`. Der Betrag geht sofort von der Kasse ab und als Kaufzeile in die laufende Periode. Findet `kauf_buchen` einen Betrag ≤ 0, einen Besitzer ohne Konto oder bei `schiff` eine unbekannte Klasse, bucht es nichts und erhöht den Fehlerzähler um 1. Ist `art` ein Schiff, vermerkt das Konto die Klasse und die Kaufsekunde als Kaufmarke für die Betriebskosten (Regel 9). Den Kaufpreis eines Schiffs liest das auslösende System aus `kaufpreis` seiner Klasse in den Weltdaten; Preise anderer Investitionen legt Investitionen und Netzstile fest.
8. **Kredit.** Mit `kredit_aufnehmen(betrag)` erhöhen sich `kasse` und `schuld` sofort um `betrag`, solange `schuld` danach höchstens den Kreditrahmen erreicht. Der Rahmen ist ein Anteil des Flottenwerts, der Summe von `kaufpreis` über alle eigenen Schiffe (Formulas). Mit `kredit_tilgen(betrag)` sinken `kasse` und `schuld` sofort um `betrag`; dafür muss `kasse` ≥ `betrag` und `schuld` ≥ `betrag` sein. Beide Kommandos gehören Wirtschaft und Abrechnung, Spieler und KI nutzen sie gleich.

**Stichtag**

9. Jedes Konto hat genau ein geplantes Ereignis `stichtag` in Phase 50 mit dem Konto als Quelle, um 06:00 und um 18:00 Weltzeit. Der Spieler sieht beide Zeiten in der Ortszeit seines Geräts, in Deutschland also 07:00 und 19:00 im Winter, 08:00 und 20:00 im Sommer; Uhrzeiten in den Beispielen und Kriterien dieses GDDs gelten für den Versatz 0. Damit läuft es nach allen Ereignissen von Fracht (Phasen 5 und 10) und Schiffe und Reisen (Phasen 20 bis 40) derselben Sekunde und vor allen Kommandos dieser Sekunde (Phase 255). Eine Ablieferung in der Stichtagssekunde gehört noch zur endenden Periode, ein Kauf in dieser Sekunde schon zur neuen. Der Stichtag führt diese Schritte in fester Reihenfolge aus:
   1. **Betriebskosten.** Jedes eigene Schiff kostet `betriebskosten_tag` seiner Klasse, anteilig je Sekunde, die es in der Periode im Besitz war, ob es fährt, wartet oder auf Reede liegt. Die Flotte je Klasse liest Wirtschaft am Stichtag aus der Lesesicht von Schiffe und Reisen; Schiffe aus Kaufmarken zählen erst ab ihrer Kaufsekunde (Formulas).
   2. **Saldo.** Saldo = Erlöse der Periode − Betriebskosten. Er geht auf die Kasse.
   3. **Zinsen.** Zinsbasis ist `schuld` plus Dispo nach Schritt 2. Die Zinsen sind ein Anteil der Zinsbasis je Periode, höchstens ein Anteil der Erlöse der Periode (Deckel, Formulas). Sie gehen von der Kasse ab.
   4. **Tilgung.** Ist der Saldo positiv, `schuld` > 0 und `kasse` > 0, geht ein fester Anteil des Saldos in die Tilgung, höchstens `schuld` und höchstens `kasse`. Ein Dispo sinkt ohne eigenen Schritt, weil der Saldo direkt auf die Kasse geht.
   5. **Hauptbuch.** Die Periode wird als Zeilen je Art abgelegt (Regel 11). Gibt es danach mehr als `perioden_max` Perioden, geht die älteste je Art in die Summe seit Spielbeginn ein und entfällt.
   6. **Neue Periode.** Zähler und Kaufmarken werden geleert, und der nächste `stichtag` wird geplant.
10. Ein Stichtag ist ein Ereignis des Simulationskerns und läuft im Nachholen, im Live-Betrieb, in Forks und in Kontrollverläufen gleich (Simulationskern Regel 20). Eine Abrechnung kann deshalb nicht verpasst werden; nach einer Abwesenheit von 30 Stunden laufen beim Öffnen alle zwei bis drei Stichtage dieser Zeit nacheinander (Säule 4).

**Hauptbuch**

11. Eine Hauptbuch-Zeile ist ein Bewegungsobjekt mit dem Konto als Stammobjekt (Simulationskern Regel 16): Besitzer, Periodennummer, Art, Betrag, TEU (nur bei `erloes`). Arten sind `erloes`, `betrieb`, `zins`, `kauf`, `kredit` und `tilgung`. Beträge sind immer positiv; die Art bestimmt die Richtung. `erloes` und `kredit` erhöhen die Kasse, `betrieb`, `zins`, `kauf` und `tilgung` senken sie. Je Periode und Art gibt es höchstens eine Zeile; Arten ohne Betrag entfallen. Automatische Tilgung am Stichtag und manuelle Tilgung per Kommando gehen gemeinsam in die eine Zeile `tilgung`. Die Summe seit Spielbeginn hält je Art einen Betrag und die TEU.
12. **Zustand.** Abschnitt `wirtschaft`, Version 1: je Konto `kasse`, `schuld`, laufende Periode, Kaufmarken, Hauptbuch der letzten `perioden_max` Perioden, Summe seit Spielbeginn und der Index des nächsten Stichtags. Alles gehört zur Prüfsumme.
13. **Lesesicht.** Je Konto: `kasse`, `schuld`, Kreditrahmen, Zustand (gedeckt oder im Dispo), Erlöse und TEU der laufenden Periode, die bisher aufgelaufenen Betriebskosten zur Anzeige, Zeitpunkt des nächsten Stichtags, die Hauptbuch-Zeilen der letzten Perioden, die Summen seit Spielbeginn und je Schiffsklasse, ob die Kasse den `kaufpreis` deckt. Prognose und Nachweis lesen dieselben Werte; welcher Wert ein Eingriffsergebnis misst, legt der Nachweis fest.

**Kommandos** (Simulationskern Regeln 11 bis 14)

| Kommando | Nutzdaten | Wirkung | Ablehnungsgründe |
| ---- | ---- | ---- | ---- |
| `kredit_aufnehmen` | Betrag | `kasse` und `schuld` steigen sofort | `betrag_ungueltig`, `rahmen_ueberschritten` |
| `kredit_tilgen` | Betrag | `kasse` und `schuld` sinken sofort | `betrag_ungueltig`, `keine_schuld`, `schuld_kleiner`, `kasse_reicht_nicht` |

`betrag_ungueltig` heißt Betrag ≤ 0. Bei mehreren Fehlern gilt der zuerst genannte Grund. Käufe sind keine eigenen Kommandos von Wirtschaft; sie laufen in den Kommandos des auslösenden Systems (Regel 7).

### States and Transitions

| Zustand | Bedeutung | Käufe | Übergang |
| ---- | ---- | ---- | ---- |
| Gedeckt | `kasse` ≥ 0 | erlaubt, wenn `kasse` ≥ Preis | → Im Dispo, wenn ein Stichtag `kasse` unter 0 bringt; sonst nur durch einen Programmfehler in `kauf_buchen` (Fehlerzähler + 1) |
| Im Dispo | `kasse` < 0; Schiffe fahren weiter, Betrieb läuft | gesperrt (`kasse_reicht_nicht`) | → Gedeckt, wenn ein Stichtag oder `kredit_aufnehmen` `kasse` auf ≥ 0 bringt |

Unabhängig davon hat das Konto einen Kredit (`schuld` > 0) oder keinen. Es gibt keinen Konkurs, keine Zwangsverkäufe und keine Stilllegung (Säule 4).

### Interactions with Other Systems

| System | Richtung | Daten | Besitzer der Schnittstelle |
| ---- | ---- | ---- | ---- |
| Simulationskern | Wirtschaft nutzt | Ereignis `stichtag` (Phase 50), Konto als Stammobjekt, Hauptbuch-Zeilen als Bewegungsobjekte, Zustand `wirtschaft`, Kommandoprüfung | Kern |
| Weltdaten | Wirtschaft liest | Distanzen; `kaufpreis` und `betriebskosten_tag` je Klasse | Weltdaten (Felder), Wirtschaft (Zahlen, `skala`) |
| Fracht und Nachfrage | Fracht meldet | `fracht_abgeliefert(besitzer, herkunft, ziel, menge)` | Fracht |
| Schiffe und Reisen | Wirtschaft liest | Flotte je Klasse und Besitzer (Lesesicht) | Schiffe |
| Investitionen und Netzstile | ruft Wirtschaft | `kauf_pruefen`, `kauf_buchen` | Wirtschaft |
| Engpass und Grundsätze | liest | `erloes_je_teu` (vorläufig, für „wertvolle Fracht zuerst“) | Wirtschaft |
| Prognose | liest im Fork | Lesesicht, `erloes_je_teu` | Wirtschaft |
| Nachweis | liest | Lesesicht in Haupt- und Kontrollverlauf | Wirtschaft (Werte), Nachweis (Wahl des Werts) |
| KI-Reederei | Kommandos, liest | `kredit_aufnehmen`, Lesesicht; die KI gibt nie `kredit_tilgen`, sie tilgt nur automatisch am Stichtag (Regel 9) | Wirtschaft |
| Entscheidungs-Oberfläche, Zeitraffer und Logbuch | lesen | Lesesicht, Stichtage als Ereignisse im Ereignisstrom; Zeitraffer merkt `kasse` an der Besuchsgrenze und liefert `kasse_neu_ab` für den Bogen | Wirtschaft (Werte), Zeitraffer (Grenze) |

Alle MVP-Systeme dieser Tabelle sind Approved (Stand 2026-11-23).

`economy-designer`, `systems-designer` und `game-designer` nicht konsultiert (Lean-Modus); vor der Produktion manuell prüfen.

## Formulas

Alle Formeln sind ganzzahlig und nutzen `rund_div` aus dem Simulationskern. `ab_div(a, b)` ist die abrundende Ganzzahldivision für a ≥ 0 und b > 0 wie in Fracht und Nachfrage. In Wirtschaft gilt sie nur an zwei Stellen, beide mit b = 43 200: Index des nächsten Stichtags und Periodennummer. Alle anderen Divisionen nutzen `rund_div`.

**Geld.** Geld hat `skala_geld` = 100 (Entscheidung des Nutzers). Gespeichert wird das Hundertfache, also 72 000,00 Geld als 7 200 000. Alle Bereiche in den Variablentabellen gelten für diese Rohzahlen. Summen in Konto, Hauptbuch und Summe seit Spielbeginn sättigen bei ±(2^63−1) und erhöhen den Fehlerzähler (Simulationskern Regel 7).

**Wertebereiche beim Laden der Regeldaten.** `kaufpreis` ≤ 10^12, `betriebskosten_tag` ≤ 10^9, `erloes_grund + erloes_je_sm · 1000` ≤ 10^9, `startkapital` ≤ 10^12, `menge` je Ablieferung ≤ 10^4 und Schiffe je Besitzer ≤ 1000 (`flotte_max` 150 aus Schiffe und Reisen liegt darunter). Mit diesen Grenzen läuft keine Formel unten über.

### Startwerte (Entscheidung des Nutzers, Startwerte des economy-designer)

| Wert | Geld | Rohzahl | Quelle |
| ---- | ---- | ---- | ---- |
| `erloes_grund` | 20,00 je TEU | 2 000 | Regeldaten Wirtschaft |
| `erloes_je_sm` | 0,50 je TEU und sm | 50 | Regeldaten Wirtschaft |
| `kaufpreis` Küstenfrachter (1) | 72 000 | 7 200 000 | Weltdaten, Zeile der Klasse |
| `betriebskosten_tag` Küstenfrachter (1) | 8 000 | 800 000 | Weltdaten, Zeile der Klasse |
| `kaufpreis` Hochseefrachter (2) | 240 000 | 24 000 000 | Weltdaten, Zeile der Klasse |
| `betriebskosten_tag` Hochseefrachter (2) | 26 000 | 2 600 000 | Weltdaten, Zeile der Klasse |
| `startkapital` | 100 000 | 10 000 000 | Regeldaten Wirtschaft |
| `zins_bp` | 1 % je Periode | 100 | Regeldaten Wirtschaft |
| `zinsdeckel_pm` | 15 % des Periodenerlöses | 150 | Regeldaten Wirtschaft |
| `tilgung_pm` | 30 % des positiven Saldos | 300 | Regeldaten Wirtschaft |
| `rahmen_pm` | 50 % des Flottenwerts | 500 | Regeldaten Wirtschaft |
| `perioden_max` | 14 Perioden (7 Tage) | 14 | Regeldaten Wirtschaft |

**Begründung.** Das Preisverhältnis H zu K ist 3,3 und liegt zwischen dem Leistungsvorteil des Hochseefrachters von 3,1 (65 sm) und 3,7 (670 sm) aus Schiffe und Reisen. Damit ist H auf langen Strecken knapp vorn, K auf kurzen. Der Grundanteil macht auf 65 sm 38 % des Erlöses aus und auf 670 sm 6 %, damit Zubringer tragen. Die Gewinnschwelle liegt für beide Klassen nahe 20 % Füllung. Gerechnet ist mit einer Startflotte von 1 Küstenfrachter (Konzept: „ein Frachter, eine Linie“, Entscheidung des Nutzers). Mit `startkapital` ist ein zweiter Küstenfrachter sofort möglich. Der Kreditrahmen beträgt mit dem Startschiff 36 000 Geld und nach dem Kauf des zweiten Küstenfrachters 72 000 Geld. Handrechnung des economy-designer, Ergebnis je Schiff und Tag in Geld:

| Fall | Erlös | Ergebnis | Amortisation |
| ---- | ---- | ---- | ---- |
| K, 65 sm, 50 % Füllung | 23 320 | 15 320 | 4,7 Tage |
| K, 670 sm, 50 % | 17 960 | 9 960 | 7,2 Tage |
| H, 65 sm, 50 % | 71 620 | 45 620 | 5,3 Tage |
| H, 670 sm, 50 % | 65 710 | 39 710 | 6,0 Tage |
| H, 670 sm, 100 % | 128 155 | 102 155 | 2,35 Tage |

Die Werte sind vorläufig. Säule 5 (Hub gegen Direkt gleichwertig) ist damit nicht belegt; im gleichseitigen Rechenbeispiel des economy-designer liegt der Hub 14 % hinter Direkt. Das prüft ein Zeitraffer-Spike mit echter Weltgeometrie (Open Questions).

### Erlös

The erloes formula is defined as:

`erloes_je_teu(h, z) = erloes_grund + erloes_je_sm · distanz(h, z)`; `erloes = menge · erloes_je_teu(herkunft, ziel)`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| menge | int | 1 bis 10^4 | calculated | TEU der Ablieferung aus `fracht_abgeliefert` |
| erloes_grund | int | 0 bis 10^8 | data file | Grundbetrag je TEU, Start 2 000 |
| erloes_je_sm | int | 0 bis 10^6 | data file | Betrag je TEU und Seemeile, Start 50 |
| distanz | int | 30 bis 1000 (sm) | data file (Weltdaten) | Direktdistanz von Herkunft zu Ziel |
| erloes | int | 0 bis 10^13 | calculated | Erlös der Ablieferung |

**Output Range:** 0 bis 10^13, kein Überlauf, keine Division. Im MVP liegt `erloes_je_teu` zwischen 3 500 (30 sm) und 52 000 (1000 sm). Ist herkunft = ziel oder fehlt das Paar, ist `distanz` 0 und der Erlös nur der Grundanteil. Die Funktion `erloes_je_teu` bleibt dabei rein; den Fehlerzähler erhöht nur die Buchung im Pfad von `fracht_abgeliefert` um 1.
**Example:** Hamburg nach Rotterdam, 65 sm: `erloes_je_teu` = 2 000 + 50 · 65 = 5 250 (52,50 Geld). 30 TEU über 400 sm: 30 · (2 000 + 20 000) = 660 000 (6 600,00 Geld).

### Nächster Stichtag

The naechster_stichtag formula is defined as:

`k = ab_div(t + 21600, 43200)`; `naechster_stichtag(t) = 43200 · k + 21600`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| t | int | 0 bis 2^40 | calculated | Weltzeit in Sekunden |
| k | int | 0 bis 2^40 / 43200 | calculated | Index des nächsten Stichtags |
| naechster_stichtag | int | 21600 bis t + 43200 | calculated | Sekunde des nächsten Stichtags |

**Output Range:** immer größer als t und höchstens t + 43 200. Das Ergebnis liegt modulo 86 400 stets bei 21 600 (06:00) oder 64 800 (18:00). In der Stichtagssekunde selbst liefert die Formel den folgenden Stichtag; so plant Schritt 6 des Stichtags ohne Sonderfall.
**Example:** t = 0 ergibt 21 600. t = 21 599 ergibt 21 600. t = 21 600 ergibt 64 800. t = 64 800 ergibt 108 000, also 06:00 des Folgetags.

### Betriebskosten der Periode

The betrieb_periode formula is defined as:

`dauer = t_e − t_s`; `sekunden_c = max(0, n_c · dauer − Σ_{m ∈ Marken(c)} (t_m − t_s))`; `betrieb_periode = rund_div(Σ_c sekunden_c · betriebskosten_tag_c, 86400)`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| t_s | int | 0 bis 2^40 | calculated | Beginn der Periode: Anlage des Kontos oder voriger Stichtag |
| t_e | int | t_s + 1 bis 2^40 | calculated | Stichtagssekunde |
| dauer | int | 1 bis 43 200 | calculated | Länge der Periode |
| n_c | int | 0 bis 1000 | Lesesicht Schiffe und Reisen | Eigene Schiffe der Klasse c am Stichtag, einschließlich der Käufe der Periode |
| t_m | int | t_s bis t_e − 1 | calculated | Kaufsekunde einer Kaufmarke der Klasse c |
| sekunden_c | int | 0 bis 4,32 · 10^7 | calculated | Schiffssekunden der Klasse c in der Periode |
| betriebskosten_tag_c | int | 0 bis 10^9 | data file (Weltdaten) | Kosten je Schiff und Tag |
| betrieb_periode | int | 0 bis 5 · 10^14 | calculated | Betriebskosten der Periode |

**Output Range:** 0 bis 5 · 10^14; größtes Zwischenprodukt 4,3 · 10^16, kein Überlauf. Gerundet wird einmal je Konto und Periode auf der Summe aller Klassen; das Ergebnis hängt nicht von der Reihenfolge der Klassen ab. Passen Lesesicht und Kaufmarken nicht zusammen, gilt für die Klasse c `sekunden_c` = 0, und der Fehlerzähler steigt um 1. Nicht zusammen passen sie, wenn es mehr Kaufmarken der Klasse c gibt als `n_c` oder wenn `sekunden_c` rechnerisch negativ wäre. Schiffe des Startzustands haben keine Kaufmarke und zählen ab `t_s` der ersten Periode. Die angezeigten aufgelaufenen Betriebskosten nutzen dieselbe Formel mit `t_e` = jetzt.
**Example:** Volle Periode, 1 Küstenfrachter: rund_div(43 200 · 800 000, 86 400) = 400 000 (4 000 Geld). Zwei Küstenfrachter, einer davon 10 800 s nach `t_s` gekauft: `sekunden` = 2 · 43 200 − 10 800 = 75 600, `betrieb_periode` = rund_div(75 600 · 800 000, 86 400) = 700 000.

### Zinsen

The zinsen formula is defined as:

`zinsbasis = schuld + max(0, −kasse_nach_saldo)`; `zinsen = min(rund_div(zinsbasis · zins_bp, 10000), rund_div(erloese_periode · zinsdeckel_pm, 1000))`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| schuld | int | 0 bis 10^15 | calculated | Offener Kredit |
| kasse_nach_saldo | int | −10^15 bis 10^15 | calculated | Kasse nach Schritt 2 des Stichtags |
| zinsbasis | int | 0 bis 2 · 10^15 | calculated | Kredit plus Dispo |
| zins_bp | int | 0 bis 2000 | data file | Zins je Periode in Zehntelpromille, Start 100 |
| erloese_periode | int | 0 bis 10^15 | calculated | Summe der Erlöse der Periode |
| zinsdeckel_pm | int | 0 bis 1000 | data file | Höchstanteil der Erlöse in Promille, Start 150 |
| zinsen | int | 0 bis `erloese_periode` | calculated | Zinsen der Periode |

**Output Range:** 0 bis `zinsdeckel_pm` / 1000 der Periodenerlöse, nie negativ. Größtes Produkt 4 · 10^18, kein Überlauf. Die Zinsen dürfen die Kasse unter null drücken. Ohne Erlöse sind die Zinsen 0; Leerlauf ist zinsfrei (Entscheidung des Nutzers). Ein Dispo wächst dann nur um die Betriebskosten, linear und ohne Zinseszins (Säule 4). `zins_bp` nutzt Zehntelpromille, weil 0,1 % je Periode als kleinste Stufe zu grob wäre.
**Example:** `schuld` 3 600 000 (36 000 Geld), kein Dispo, Erlöse der Periode 1 166 000: Zins rund_div(3 600 000 · 100, 10 000) = 36 000, Deckel rund_div(1 166 000 · 150, 1000) = 174 900, `zinsen` = 36 000 (360 Geld).

### Tilgung

The tilgung formula is defined as:

`tilgung = 0`, wenn `saldo` ≤ 0 oder `schuld` = 0 oder `kasse_nach_zinsen` ≤ 0; sonst `tilgung = min(rund_div(saldo · tilgung_pm, 1000), schuld, kasse_nach_zinsen)`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| saldo | int | −5 · 10^14 bis 10^15 | calculated | Erlöse minus Betriebskosten der Periode, vor Zinsen |
| tilgung_pm | int | 0 bis 1000 | data file | Tilgungsanteil am Saldo, Start 300 |
| schuld | int | 0 bis 10^15 | calculated | Offener Kredit |
| kasse_nach_zinsen | int | −10^15 bis 10^15 | calculated | Kasse nach Schritt 3 |
| tilgung | int | 0 bis `schuld` | calculated | Betrag, der von Kasse und Schuld abgeht |

**Output Range:** 0 bis min(`schuld`, `kasse_nach_zinsen`); danach gilt `kasse` ≥ 0 und `schuld` ≥ 0. Größtes Produkt 10^18. Ein sehr kleiner Saldo ergibt Tilgung 0.
**Example:** Erlöse 1 166 000, Betrieb 400 000, also `saldo` 766 000; `schuld` 3 600 000, Kasse nach Zinsen 5 000 000: min(229 800, 3 600 000, 5 000 000) = 229 800.

### Kreditrahmen

The kreditrahmen formula is defined as:

`flottenwert = Σ_c n_c · kaufpreis_c`; `kreditrahmen = rund_div(flottenwert · rahmen_pm, 1000)`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| n_c | int | 0 bis 1000 | Lesesicht Schiffe und Reisen | Eigene Schiffe der Klasse c |
| kaufpreis_c | int | 0 bis 10^12 | data file (Weltdaten) | Kaufpreis der Klasse |
| flottenwert | int | 0 bis 10^15 | calculated | Summe der Kaufpreise der eigenen Schiffe |
| rahmen_pm | int | 0 bis 800 | data file | Rahmenanteil in Promille, Start 500 |
| kreditrahmen | int | 0 bis 8 · 10^14 | calculated | Höchste erlaubte `schuld` |

**Output Range:** 0 bis 8 · 10^14, kein Überlauf. `kredit_aufnehmen` ist erlaubt, wenn `schuld + betrag` ≤ `kreditrahmen`. `rahmen_pm` muss unter 1000 bleiben: Wer mit Kredit ein Schiff kauft, erhöht damit den Rahmen und kann erneut leihen. Unter 1000 schrumpft diese Schleife geometrisch, ab 1000 wäre sie ohne Eigenkapital unbegrenzt. Die Regeldaten erlauben deshalb höchstens 800.
**Example:** Startflotte 1 Küstenfrachter: rund_div(7 200 000 · 500, 1000) = 3 600 000 (36 000 Geld). Mit 1 H und 2 K: Flottenwert 38 400 000, Rahmen 19 200 000.

### Periodennummer

The periode_nr formula is defined as:

`periode_nr = ab_div(t_stichtag, 43200) + 1`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| t_stichtag | int | 21 600 bis 2^40 | calculated | Sekunde des Stichtags |
| periode_nr | int | 1 bis 2^40 / 43 200 + 1 | calculated | Nummer der Periode, die an diesem Stichtag endet |
| perioden_max | int | 2 bis 100 | data file | Zahl der gehaltenen Perioden, Start 14 |

**Output Range:** Die Nummer ist für alle Konten gleich, auch für ein später angelegtes Konto, dessen erste Periode dann verkürzt ist. Je Konto bestehen höchstens `perioden_max` · 6 Hauptbuch-Zeilen, im MVP 84, plus sechs Summen. In Schritt 5 des Stichtags entstehen die Zeilen von `periode_nr` (nur Beträge ≠ 0), danach werden alle Zeilen mit einer Nummer ≤ `periode_nr` − `perioden_max` in die Summe seit Spielbeginn gefaltet und gelöscht. Invariante: Summe seit Spielbeginn plus alle gehaltenen Zeilen ergibt je Art die Summe aller Buchungen.
**Example:** Der Stichtag bei t = 108 000 hat `periode_nr` 3. Mit `perioden_max` 14 verlässt beim Stichtag mit `periode_nr` 15 die Periode 1 das Hauptbuch.

`economy-designer` und `systems-designer` konsultiert (Lean-Modus, Pflicht bei Formulas).

## Edge Cases

**Zeit und Reihenfolge**

- **If eine Ablieferung in der Stichtagssekunde liegt**: Sie zählt zur endenden Periode, weil Schiffe und Reisen in den Phasen 20 bis 40 vor dem Stichtag in Phase 50 läuft.
- **If ein Kauf oder Kredit in der Stichtagssekunde kommt**: Er gehört zur neuen Periode, weil Kommandos in Phase 255 nach dem Stichtag wirken. Die Kaufmarke hat `t_m` = `t_s` der neuen Periode; das Schiff zählt dort voll und in der alten Periode gar nicht.
- **If mehrere Konten denselben Stichtag haben**: Die Stichtage laufen nach aufsteigender `quelle` des Kontos (Simulationskern Regel 5). Kein Konto liest Werte eines anderen; die Reihenfolge ändert kein Ergebnis.
- **If eine Abwesenheit mehrere Stichtage überspannt**: Das Nachholen führt alle Stichtage dieser Zeit nacheinander aus, jeden mit der Flotte und den Erlösen seiner eigenen Sekunde. Nichts verfällt, und kein Stichtag wird übersprungen (Säule 4). Ab `uhr_plausibel_s` des Simulationskerns (100 Tage) fragt der Kern vorher nach; bestätigt der Spieler, laufen auch alle 200 und mehr Stichtage dieser Zeit.
- **If die Geräteuhr falsch steht oder zurückspringt**: Wirtschaft liest nur die Spielzeit des Kerns; Stichtage folgen ihr. Eine zurückgestellte Uhr erzeugt keine doppelte Abrechnung, weil die Spielzeit nie rückwärts läuft (Simulationskern Regel 3).
- **If ein Konto mitten in einer Periode angelegt wird (etwa eine spätere KI-Reederei)**: Seine erste Periode reicht von der Anlage bis zum nächsten Stichtag und ist verkürzt; `periode_nr` ist dieselbe wie bei allen anderen Konten.

**Konto und Kasse**

- **If ein Konto keine Schiffe hat**: Betriebskosten 0, Flottenwert 0, Kreditrahmen 0. `kredit_aufnehmen` lehnt mit `rahmen_ueberschritten` ab. Ohne Erlöse sind die Zinsen 0. Im Kredit-Sheet sind dann alle Chips gesperrt, „Der Kreditrahmen reicht dafür nicht.“ steht als Lesezeile, der Kontor-Eintrag „Kredit“ bleibt bedienbar (UX-Spec `kontor.md`, KZ2, Entscheidung des Nutzers 2026-12-08).
- **If eine Periode keine Erlöse hat, aber Schuld oder Dispo bestehen**: Die Zinsen sind 0, weil der Deckel 0 ist (Entscheidung des Nutzers: Leerlauf zinsfrei). Die Betriebskosten laufen weiter.
- **If ein Netz dauerhaft Verlust macht**: Der Dispo wächst je Periode um den negativen Saldo, linear und ohne Zinseszins, weil die Zinsen höchstens einen Anteil der Erlöse betragen. Es gibt keine Untergrenze der Kasse, keinen Konkurs und keine Stilllegung (Entscheidung des Nutzers). Käufe bleiben gesperrt, bis ein Stichtag oder ein Kredit die Kasse auf mindestens 0 bringt.
- **If der Spieler im Dispo Kredit aufnimmt**: Erlaubt, solange `schuld + betrag` ≤ `kreditrahmen`. Bleibt die Kasse danach negativ, bleibt das Konto im Dispo, und Käufe bleiben gesperrt.
- **If der Spieler im Dispo tilgen will**: `kredit_tilgen` lehnt mit `kasse_reicht_nicht` ab, weil `kasse` < `betrag`. Ein Dispo sinkt nur durch positive Salden oder Kredit. Im Tilgen-Sheet sind dann alle Chips gesperrt, „Die Kasse reicht dafür nicht.“ steht als Lesezeile, der Kontor-Eintrag „Tilgen“ bleibt bedienbar (KZ2).
- **If der Kreditrahmen unter die Schuld sinkt**: Im MVP sinkt der Flottenwert nie, weil es keinen Verkauf gibt. Eine neue Regeldaten-Version mit kleinerem `kaufpreis` oder `rahmen_pm` kann den Rahmen senken. Dann gibt es keine Zwangstilgung: `kredit_aufnehmen` lehnt mit `rahmen_ueberschritten` ab, Zinsen und automatische Tilgung laufen normal weiter.
- **If eine Summe 2^63−1 erreicht**: Sie sättigt, der Fehlerzähler steigt (Simulationskern Regel 7). Mit den Wertebereichen der Formulas ist das im MVP ausgeschlossen; am ehesten trifft es die Summe seit Spielbeginn.

**Kauf**

- **If ein Kommando mehrere Käufe bündelt**: Das auslösende System ruft `kauf_pruefen` einmal mit der Summe aller Beträge und danach `kauf_buchen` je Kauf. Es gibt keine Teilkäufe.
- **If `kauf_buchen` eine Kasse unter dem Betrag vorfindet**: Das kann nur ein Programmfehler sein: Investitionen und Netzstile wiederholt vor `kauf_buchen` die ganze Prüfung (dort Regel 3). Wird `kauf_buchen` trotzdem mit zu kleiner Kasse gerufen (Programmfehler), bucht es die Kaufzeile, der Fehlerzähler steigt um 1, und das Konto ist im Dispo (Regel 3, AC-15). Scheitert diese wiederholte Prüfung bei einem KI-Kauf, ruft es `kauf_buchen` nicht: Der Kauf bleibt ohne Wirkung, ohne Buchung und ohne Fehlerzähler (Investitionen und Netzstile Regel 3, KI-Reederei Regel 10). Ein Stichtag derselben Sekunde läuft in Phase 50 vor dem Zug der KI in Phase 60; die KI prüft also schon gegen die gesenkte Kasse.
- **If ein Kauf in einem Fork der Prognose geprüft wird**: Prüfung und Buchung laufen im Fork mit dessen Kasse; der Hauptverlauf bleibt unberührt (Simulationskern Regel 25).

**Erlös**

- **If `fracht_abgeliefert` mit Besitzer 0 oder einem Besitzer ohne Konto kommt**: Es wird nichts gebucht, und der Fehlerzähler steigt um 1. Nach Fracht und Nachfrage Regel 7 hat abgelieferte Ladung immer den Besitzer des Schiffs, der Fall ist also ein Programmfehler.
- **If Herkunft gleich Ziel ist oder das Paar in den Weltdaten fehlt**: `distanz` gilt als 0, der Erlös ist nur der Grundanteil. Bei einer Ablieferung steigt der Fehlerzähler um 1; ein Aufruf von `erloes_je_teu` allein ändert ihn nicht.

**Daten und Zustand**

- **If Lesesicht der Flotte und Kaufmarken nicht zusammenpassen** (mehr Kaufmarken als Schiffe einer Klasse oder rechnerisch negative Sekunden): `sekunden_c` wird für diese Klasse auf 0 gesetzt, der Fehlerzähler steigt um 1 (Formulas, Betriebskosten).
- **If eine neue Regeldaten-Version `kaufpreis` oder `betriebskosten_tag` ändert**: Der Stichtag rechnet die ganze laufende Periode mit den Werten, die beim Stichtag gelten. Bereits gebuchte Käufe bleiben unverändert. Der Flottenwert folgt sofort den neuen Kaufpreisen.
- **If ein Spielstand geladen wird**: Kasse, Schuld, Periode, Kaufmarken und Hauptbuch kommen aus dem Abschnitt `wirtschaft`; es wird nichts neu gerechnet. Das nächste `stichtag`-Ereignis steht im Terminkalender des Kerns.

**Abhängige Systeme**

- **If ein Engpass entsteht (Überlast, Wartezeit am Kai)**: Er kostet keine eigene Kostenart, nur entgangene Erlöse (Entscheidung des Nutzers vom 13. November 2026, Säule 4; Engpass und Grundsätze, Dependencies).
- **If Investitionen und Netzstile keine weiteren Geldsenken liefert**: Nach der Sättigung mit Schiffen wächst die Kasse ohne Grenze. Im MVP sind Regionen (`region_preis(n)`), Linien (`linie_preis`) und zusätzliche Kais (`kai_preis`) die Senken (Investitionen und Netzstile Regel 6); sind sie gekauft, liefert Fortschritt weitere Senken (Investitionen und Netzstile, Open Questions).

`systems-designer` für diesen Abschnitt nicht eigens konsultiert (Lean-Modus); seine Hinweise aus Formulas sind eingearbeitet.

## Dependencies

**Vorgelagert** (Wirtschaft kann ohne sie nicht arbeiten)

| System | Art | Schnittstelle | Gegenrichtung im anderen GDD |
| ---- | ---- | ---- | ---- |
| Simulationskern | hart | Terminkalender (`stichtag`, Phase 50), Konto als Stammobjekt, Hauptbuch-Zeilen als Bewegungsobjekte, Zustand `wirtschaft`, Kommandoprüfung, `rund_div`, Fehlerzähler | vorhanden (Interactions, Dependencies) |
| Weltdaten | hart | Distanzen; `kaufpreis` und `betriebskosten_tag` je Klasse, deren Zahlen und `skala` dieses GDD liefert (Formulas) | vorhanden (Regel 10, Dependencies) |
| Fracht und Nachfrage | hart | `fracht_abgeliefert(besitzer, herkunft, ziel, menge)` | vorhanden (Regel 10, Dependencies) |
| Schiffe und Reisen | hart | Flotte je Klasse und Besitzer aus der Lesesicht | vorhanden (Interactions, Dependencies) |

**Nachgelagert** (diese Systeme brauchen Wirtschaft)

| System | Art | Schnittstelle | Stand |
| ---- | ---- | ---- | ---- |
| Investitionen und Netzstile | hart | `kauf_pruefen`, `kauf_buchen`; liest `kaufpreis` aus den Weltdaten | Approved |
| Prognose | hart | Lesesicht im Fork, `erloes_je_teu` | Approved (Stand 2026-11-22) |
| Nachweis | hart | Lesesicht in Haupt- und Kontrollverlauf; wählt den Wert | Approved; nennt Wirtschaft |
| KI-Reederei | hart | `kredit_aufnehmen`, Lesesicht; eigenes Konto; nie `kredit_tilgen` | Approved (`design/gdd/ki-reederei.md`) |
| Entscheidungs-Oberfläche | hart | Lesesicht, Kreditkommandos | Approved |
| Engpass und Grundsätze | weich | `erloes_je_teu(herkunft, ziel)` ist der Ordnungswert `wert_ersatz` beim Grundsatz „wertvoll“ | Approved; „wertvoll“ ordnet nach `erloes_je_teu` (Engpass und Grundsätze, Formel `wert_ersatz`; Entscheidung des Nutzers vom 13. November 2026, umgesetzt 2026-11-22) |
| Zeitraffer, Rückkehr, Logbuch | weich | Stichtage als Ereignisse im Ereignisstrom; Saldo je Periode; liest `kasse`, liefert `neu_ab_s` und `kasse_neu_ab` für den Bogen (Regel 18a) | Approved |
| Spielstand | hart für ihn | Abschnitt `wirtschaft`, Version 1 | Approved (Stand 2026-11-22) |
| Einstieg | weich | Startkapital und Startflotte (1 Küstenfrachter, Annahme der Formulas) | Approved |

Liniennetz und Takt ist keine Abhängigkeit: den Preis einer Linie (`linie_preis`) legt Investitionen und Netzstile fest und bucht ihn über `kauf_buchen`, und `fracht_abgeliefert` nennt keine Linie.

**Für den Systemindex (Phase 5):** Zeile 7 nennt die vier vorgelagerten Systeme richtig. Bei Engpass und Grundsätze (Zeile 6) steht Wirtschaft seit 2026-11-22 als weiche Abhängigkeit (Cross-Review W9). Zeitraffer, Rückkehr, Logbuch (Zeile 16) bekommt Wirtschaft als weiche Abhängigkeit.

## Tuning Knobs

Alle Stellschrauben stehen in den Regeldaten; `kaufpreis` und `betriebskosten_tag` in der Zeile der Schiffsklasse der Weltdaten, die übrigen in der Regeldatei von Wirtschaft und Abrechnung. Werte als Rohzahlen mit `skala_geld` 100. „Erlaubt“ ist die harte Grenze der Lade-Prüfung, „Sicher“ die Empfehlung. Die Bereiche sind abgeleitet, nicht geprüft; das Spielgefühl prüft der Zeitraffer bei Prüfpunkt A.

| Stellschraube | Start | Erlaubt / Sicher | Wirkung im Spiel | Zu niedrig | Zu hoch | Hängt zusammen mit |
| ---- | ---- | ---- | ---- | ---- | ---- | ---- |
| `erloes_grund` | 2 000 | 0 bis 10^8 / 1 000 bis 4 000 | Wert kurzer Fracht; Anteil am Erlös auf 65 sm 38 % | Zubringer und kurze Linien lohnen nicht | Distanz wird fast egal, kurze Pendellinien dominieren | `erloes_je_sm` (gleich viel bei 40 sm) |
| `erloes_je_sm` | 50 | 0 bis 10^6 / 30 bis 80 | Wert langer Fracht | Übersee lohnt nicht, der Hochseefrachter verliert seinen Sinn | Nur lange Direktlinien zählen | `erloes_grund`, Leistungsvorteil des Hochseefrachters |
| `kaufpreis` K / H | 7 200 000 / 24 000 000 | ≤ 10^12 / Verhältnis H zu K 3,2 bis 3,5 | Investitionstempo, Amortisation 4,7 bis 7,2 Tage | Schiffe kosten fast nichts, Abwägen entfällt | Zweiter Kauf erst nach über 10 Tagen, das Spiel stockt | `rahmen_pm`, `startkapital` |
| `betriebskosten_tag` K / H | 800 000 / 2 600 000 | ≤ 10^9 / Verhältnis H zu K 3,1 bis 3,5 | Gewinnschwelle bei etwa 20 % Füllung | Fehlplanung und Schiffe auf Reede kosten fast nichts | Gewinnschwelle über 40 %, Abwesenheit führt regelmäßig in den Dispo | Säule 4, Erlösformel |
| `startkapital` | 10 000 000 | ≤ 10^12 / 7 200 000 bis 17 000 000 | Erste Entscheidung des Spielers | Unter einem Küstenfrachter kein zweites Schiff, der Start ist nur Warten | Ab zwei Küstenfrachtern entfällt die erste Abwägung | `kaufpreis` K |
| `zins_bp` | 100 | 0 bis 2000 / 50 bis 400 | Preis des Hebels auf das eigene Netz | Kredit fast gratis und immer richtig | Ab etwa 1000 (20 % je Tag) nahe am Schiffsertrag von rund 21 % je Tag, Kredit lohnt nie | `zinsdeckel_pm`, Ertrag je Schiff |
| `zinsdeckel_pm` | 150 | 0 bis 1000 / 50 bis 300 | Schutz vor einer Spirale in schwachen Perioden | Deckel greift fast immer, `zins_bp` wird wirkungslos | Eine schwache Periode frisst die Erlöse, fühlt sich wie eine Spirale an | `zins_bp`, Säule 4 |
| `tilgung_pm` | 300 | 0 bis 1000 / 100 bis 600 | Wie schnell Schulden von selbst verschwinden | Schuld und Zinsen bleiben dauerhaft | Nach jedem Stichtag ist die Kasse leer, Kaufen ist blockiert | `zins_bp` |
| `rahmen_pm` | 500 | 0 bis 800 / 300 bis 700 | Hebel: Kredit als Anteil des Flottenwerts | Kredit spielt keine Rolle | Hebelschleife 1 / (1 − r) erreicht bei 800 das Fünffache des Eigenkapitals | `kaufpreis` |
| `perioden_max` | 14 | 2 bis 100 / 6 bis 28 | Verlauf für Anzeige und Nachweis (7 Tage) | Kein Vergleich über eine Woche | Zustand und Prüfsumme wachsen um 6 Zeilen je Periode und Konto | Nachweis, UI |

**Wechselwirkungen**

- **`zinsdeckel_pm` und `zins_bp`.** Der Deckel greift, sobald die Zinsbasis größer ist als `erloese_periode · zinsdeckel_pm · 10 / zins_bp`; mit den Startwerten ist das das 15-Fache der Periodenerlöse. Darüber ist `zins_bp` wirkungslos. Ohne Erlöse sind die Zinsen immer 0.
- **`rahmen_pm` wirkt über `kaufpreis`.** Steigen die Preise, wächst der Rahmen im selben Verhältnis. Der relative Hebel bleibt, die absolute Schuld und damit die Zinslast steigen.
- **`erloes_grund` gegen `erloes_je_sm` bei Hub gegen Direkt.** Bezahlt wird die Direktdistanz, nicht der gefahrene Weg; ein Umweg über einen Hub kostet Schiffszeit ohne Erlös. Das Verhältnis beider Werte (heute 40 sm) verschiebt den Wert kurzer gegen langer Fracht. In welche Richtung es den Rückstand des Hubs von 14 % schließt, ist offen; beide Werte werden im Zeitraffer-Spike gemeinsam eingestellt (Open Questions).
- **`kaufpreis` und `betriebskosten_tag` gegen den Leistungsvorteil von 3,1 bis 3,7.** Fallen die Verhältnisse H zu K unter 3,1, dominiert der Hochseefrachter überall; steigen sie über 3,7, dominiert der Küstenfrachter überall. Heute liegen sie bei 3,33 und 3,25.
- **`tilgung_pm` und `zins_bp`.** Hohe Tilgung bei niedrigem Zins nimmt dem Kredit seinen Preis; der Hebel kostet dann nichts.

**Keine Stellschrauben:** die Stichtage 06:00 und 18:00 Weltzeit mit 21 600, 43 200 und 86 400 (Entscheidung des Nutzers), Phase 50, die Nenner 1000 und 10 000, `skala_geld` 100 (eine Änderung braucht eine Migration), die Grenzen der Lade-Prüfung einschließlich der Obergrenze 800 für `rahmen_pm`, die sechs Arten des Hauptbuchs, die Schrittfolge des Stichtags, die Sättigung bei 2^63−1 und die Startflotte von einem Küstenfrachter (Konzeptentscheidung).

`systems-designer` konsultiert (Lean-Modus; die Formeln haben gekoppelte Stellschrauben).

## Visual/Audio Requirements

Grundlage ist die Art Bible, Abschnitt 2 „Abrechnung und Investition“: besonnener Stolz am Kontortisch, papiern, abgewogen.

- **Abrechnungsbogen.** Ein Knochenweiß-Bogen deckt den Großteil des Bildes; die Karte bleibt oben als Petrol-Einsatz sichtbar. Der Bogenkopf ist ein Petrol-Band mit der Hausfarben-Kennung der Reederei. Messing erscheint hier nicht, weil Prognose auf die Karte gehört (Art Bible Prinzip 2).
- **Zahlen.** Beträge stehen in Petrol auf Knochenweiß mit gleich breiten Ziffern und echtem Minuszeichen. Gewinn und Verlust tragen keine Farbe: kein Grün, kein Rot und kein Zinnober, denn Zinnober ist nur die Engpass-Marke (Art Bible, Primärpalette). Vorzeichen und Beschriftung tragen die Aussage. Der Hexwert des Zinnobers aus der Art Bible ist Testkonstante der Pixelprüfung (AC-51).
- **Verlauf.** Der Saldo der gehaltenen Perioden erscheint als Balken um eine Nulllinie in Küstenlinie-Ton: positive Perioden gefüllt in Petrol nach oben, negative als Umriss nach unten. So liest man Verlust über die Form, nicht über die Farbe.
- **Dispo.** Ein Umriss-Band mit Icon, sachlich und ohne Schuldton. Der Satz steht im Bogen in Petrol, im Kontor in Knochenweiß; das Band trägt keine Signalfarbe und keine Füllung in Petrol-Hoch, anders als die Speicher-Warnung der Art Bible (Entscheidungs-Oberfläche, Visual/Audio; UX-Spec `kontor.md`, KO6, Entscheidung des Nutzers 2026-12-07). Kein Zinnober.
- **Karte.** Der Stichtag zeichnet nichts auf die Karte; sie gehört dem Netz. Einzige Zahl der Wirtschaft auf der Karte ist einmal je Welt der Erlös der Eröffnungsfahrt, etwa „+ 6 300“ neben dem Zielhafen, in Knochenweiß. Einstieg liest sie einmal als Summe der Hauptbuch-Zeilen der Art `erloes` (Regeln 11 und 13; nicht aus der laufenden Periode, die nach einer Ankunft genau am Stichtag leer ist) und übergibt sie der Karte; sie ist nicht der Kassenstand (Karte und Netzdarstellung, Regel 21) (Entscheidung des Nutzers 2026-12-24, neuer Einstieg). Im Zeitraffer erscheint der Stichtag als Stichtags-Marke im Streifen, ohne Text. Der Satz, etwa „06:00 Abrechnung + 94 400“, steht in der Rückkehr-Ansicht und im Logbuch. Die Form legt das GDD Zeitraffer, Rückkehr, Logbuch fest (Regeln 6 und 17).
- **Buttons.** Die Knopfzeile des Bogens trägt nur „Weiter“ als Pille in Petrol, und nur in der Folge nach dem Zeitraffer. Investieren, Kredit und Tilgen (nur bei offener Schuld) sind Listeneinträge, keine Knöpfe. Ein gesperrter Eintrag trägt den Grund in der Unterzeile (UX-Spec `kontor.md`, KO7, KO8, KO11, Entscheidung des Nutzers 2026-12-07). Im Kredit- und Tilgen-Sheet trägt der Primärknopf den Text des Systems, in der Form der Entscheidungs-Oberfläche; gesperrt hat er verminderte Deckkraft (KO4).
- **Audio.** Im MVP gibt es keine Töne für die Abrechnung. Audio ist ein Alpha-System.

Mockups: `wa-ui.png` (Abrechnungsbogen, Kredit-Sheet, Im Dispo). `art-director` nicht konsultiert (Lean-Modus, Economy); vor der Produktion manuell prüfen.

## Game Feel

- **Ruhe statt Spielautomat.** Die Kasse steht beim Öffnen sofort mit ihrem Wert da und zählt nicht hoch. Daneben steht der Saldo seit dem letzten Besuch. Es gibt keine Jubelform, auch nicht bei großen Salden (Art Bible: Nachweis ohne Jubelform). Das gilt auch in der Eröffnungsfahrt: Der Erlös erscheint als fertiger Betrag, und der Text von Einstieg sagt, dass er erst zum nächsten Stichtag in die Kasse kommt (Regeln 5 und 9), oder, nach einer Ankunft genau am Stichtag, dass er schon darin steckt (Entscheidung des Nutzers 2026-12-24, neuer Einstieg).
- **Tippantwort.** Jede Schaltfläche reagiert innerhalb von 100 ms sichtbar, wie in Liniennetz und Takt.
- **Kredit wirkt nach der Sicherung.** Nach „Kredit aufnehmen“ oder „Tilgen“ ist der Primärknopf gesperrt, bis das Journal das Kommando bestätigt (Simulationskern Regel 11). Erst dann ändern sich Kasse und Schuld in der Anzeige, und das Sheet schließt zur Herkunft (UX-Spec `kontor.md`, KZ1, Entscheidung des Nutzers 2026-12-08). Scheitert die Sicherung, bleibt alles wie vorher, und der Grund `nicht_gesichert` erscheint.
- **Deckung live.** Ob die Kasse einen Kauf deckt, steht vor dem Tippen am Kaufziel („reicht“ oder „fehlen 420 000“); ein nicht gedeckter Kaufeintrag ist gedimmt und trägt „fehlen N“ in der Unterzeile. Ein Kauf scheitert so kaum überraschend; lehnt der Kern trotzdem ab, weil die Kasse seit der Vorprüfung gesunken ist, steht im Kauf-Streifen „Die Kasse reicht dafür nicht.“ (UX-Spec `investieren.md`, IV5, Entscheidung des Nutzers 2026-12-08).
- **Stichtag während des Besuchs.** Fällt ein Stichtag in einen laufenden Besuch, aktualisiert sich die Kasse ohne Unterbrechung; ein offenes Sheet bleibt offen und rechnet seine Werte neu.

## UI Requirements

**Screens und Teile** (Ausführung gehört Entscheidungs-Oberfläche und Zeitraffer, Rückkehr, Logbuch)

| Teil | Inhalt | Quelle |
| ---- | ---- | ---- |
| Abrechnungsbogen | Kasse, Saldo seit letztem Besuch (`kasse` − `kasse_neu_ab`, Grenze `neu_ab_s`; Zeitraffer, Rückkehr, Logbuch, Regel 18a; fehlt der Wert, entfällt die Angabe), nächster Stichtag; Erlöse mit TEU, Betrieb mit Schiffszahl, Zinsen, Tilgung, offene Schuld; Verlauf der gehaltenen Perioden; Einträge „Investieren“, „Kredit“ und „Tilgen“ (nur bei offener Schuld); in der Folge die Knopfzeile mit nur „Weiter“ (UX-Spec `kontor.md`, KO7, KO8, KO11) | Lesesicht Regel 13; `kasse_neu_ab` von Zeitraffer, Rückkehr, Logbuch |
| Kredit-Sheet | freier Rahmen, Betrag in vier Stufen (25, 50, 75, 100 % des freien Rahmens, ohne Tastatur), Zinssatz als Satz „1 % der Schuld je Abrechnung“ mit Hinweis auf den Deckel (kein Betrag), Tilgungsregel; ein Primärknopf „Kredit aufnehmen“ (KO4) | Lesesicht, Formulas |
| Tilgen-Sheet | offene Schuld, Betrag in vier Stufen (25, 50, 75, 100 % von min(Schuld, Kasse)); ein Primärknopf „Tilgen“ (KO4) | Lesesicht |
| Dispo-Band | Hinweis „Kasse unter null. Schiffe fahren weiter, Käufe warten, bis die Kasse wieder reicht.“ als Umriss-Band mit Icon im Kopf von Kontor und Bogen (KO6) | Zustand Im Dispo |
| Deckung am Kaufziel | „reicht“ oder „fehlen [Betrag]“ je Kaufziel; ein nicht gedeckter Eintrag ist gedimmt und trägt „fehlen N“ in der Unterzeile (IV5) | Lesesicht, `kaufpreis` |

**Regeln**

- Einhändig im Hochformat: alle Schaltflächen im unteren Drittel, Stufen-Chips statt Zahlentastatur (Säule 2).
- Der Spieler sieht keine Belege und keine Einzelbuchungen, nur Summen je Art und Periode (Player Fantasy).
- Beträge in ganzen Geld ohne Nachkommastellen; die `skala` 100 bleibt intern. Gerundet wird nur in der Anzeige, mit `rund_div(roh, 100)` (Halbe von null weg): −101 000 roh erscheint als −1 010. Die Stufen der Sheets rechnen auf Rohzahlen mit `rund_div(basis · p, 100)` für p = 25, 50, 75, 100 und werden danach wie jeder Betrag angezeigt.
- Der Bogen erscheint nach einer Rückkehr, wenn nach `neu_ab_s` (Zeitraffer, Rückkehr, Logbuch, Regel 18a) mindestens ein Stichtag lag; sonst ist er über den Kontor-Eintrag „Abrechnung“ erreichbar, dann ohne „Weiter“ und mit „‹ Zurück“ (Entscheidungs-Oberfläche Regel 8; UX-Spec `kontor.md`, KO5, Entscheidung des Nutzers 2026-12-07). Über `daumen_oben` stehen nur Lesezeilen (Entscheidungs-Oberfläche Regel 1).
- Wird der Bogen der Folge per Griff oder Systemgeste geschlossen, wirkt das wie „Weiter“ (UX-Spec `kontor.md`, KZ4, Entscheidung des Nutzers 2026-12-08).
- Kredit- und Tilgen-Sheet tragen je einen Primärknopf mit dem Text des Systems statt „Bestätigen“ und „Abbrechen“. „Abbrechen“ gibt es nur im Bestätigungsstreifen; zurück führen „‹ Zurück“, Griff und Systemgeste (Entscheidungs-Oberfläche Regel 10; UX-Spec `kontor.md`, KO4, Entscheidung des Nutzers 2026-12-07).
- Nach angenommenem Kredit oder Tilgen schließt das Sheet zur Herkunft (KZ1). Ohne freien Rahmen beziehungsweise im Dispo sind die Chips gesperrt, der Grund steht als Lesezeile, der Primärknopf ist gesperrt; der Kontor-Eintrag bleibt bedienbar (KZ2; beide UX-Spec `kontor.md`, Entscheidung des Nutzers 2026-12-08).
- Ablehnungen erscheinen als Satz am Sheet: `rahmen_ueberschritten` „Der Kreditrahmen reicht dafür nicht.“, `kasse_reicht_nicht` „Die Kasse reicht dafür nicht.“, `keine_schuld` „Es ist kein Kredit offen.“, `schuld_kleiner` „Der Betrag ist größer als der offene Kredit.“, `betrag_ungueltig` „Der Betrag muss größer als null sein.“. Lehnt der Kern einen Kauf trotz gedeckter Anzeige mit zu wenig Kasse ab, steht im Kauf-Streifen „Die Kasse reicht dafür nicht.“ (IV5). Mit Stufen-Chips treten die meisten Gründe nicht auf; sie bleiben für die KI und für Tests.
- Die KI-Reederei hat dieselbe Lesesicht; die Oberfläche zeigt im MVP nur das eigene Konto.

`ux-designer` nicht konsultiert (Lean-Modus).

## Cross-References

| Stelle hier | GDD | Bezug | Stand |
| ---- | ---- | ---- | ---- |
| Regeln 1, 11 | Simulationskern | Regel 16: Konto als Stammobjekt, Hauptbuch-Zeile als Bewegungsobjekt, Besitzer 0 bis 255 | vorhanden |
| Regeln 2, Formulas | Simulationskern | Regel 7 und Formulas: `rund_div`, `skala`, Sättigung, Fehlerzähler | vorhanden |
| Regel 9 | Simulationskern | Regeln 5 und 6: Terminkalender, Phase je Ereignisart, Kommandos in Phase 255 | vorhanden |
| Regel 10, Edge Cases | Simulationskern | Regeln 20 und 25: Nachholen mit denselben Regeln, Forks; `uhr_plausibel_s` | vorhanden |
| Kommandos, Game Feel | Simulationskern | Regeln 11 bis 14: Prüfung, Journal, `nicht_gesichert` | vorhanden |
| Regel 7, Formulas, Tuning Knobs | Weltdaten | Regel 10 und Feldtabelle: `kaufpreis`, `betriebskosten_tag` je Klasse; Zahlen und `skala` liefert dieses GDD | Werte hier festgelegt, Weltdaten AC-28 kann damit bestehen |
| Formulas (Erlös) | Weltdaten | Distanzen 30 bis 1000 sm, eine Zeile je Paar | vorhanden |
| Regel 5, Edge Cases | Fracht und Nachfrage | Regel 10: `fracht_abgeliefert(besitzer, herkunft, ziel, menge)`; Regel 7: abgelieferte Ladung hat immer einen Besitzer | vorhanden |
| Regel 6 | Fracht und Nachfrage | Open Questions: Wert je Ladung, Erlös je TEU | hier beantwortet (`erloes_je_teu`) |
| Formulas, Tuning Knobs | Schiffe und Reisen | Formulas, „Folgen für die Planung“: Leistungsvorteil 3,1 bis 3,7, `flotte_max` 150, Kapazitäten | vorhanden; Ausgleich hier über Kaufpreis und Betrieb |
| Regel 9, Formulas | Schiffe und Reisen | Lesesicht Flotte je Klasse und Besitzer | vorhanden |
| Regel 7 | Schiffe und Reisen | Regel 2: Kosten und Erlaubnis eines Kaufs entscheidet das auslösende System | vorhanden |
| Dependencies, Edge Cases | Engpass und Grundsätze | Grundsatz „wertvoll“ ordnet nach `erloes_je_teu` (Formel `wert_ersatz`); ein Engpass kostet nur entgangene Erlöse | umgesetzt, beides vom Nutzer entschieden |
| Visual/Audio, UI | Art Bible | Abschnitt 2 „Abrechnung und Investition“, Primärpalette (Zinnober nur Engpass), Speicher-Warnung als Muster; das Dispo-Band weicht davon bewusst ab: Umriss-Band mit Icon statt Fläche in Petrol-Hoch (Visual/Audio; UX-Spec `kontor.md`, KO6, Entscheidung des Nutzers 2026-12-08) | vorhanden |
| Overview, Edge Cases | Spielkonzept | Säulen 3, 4 und 5; „etwa zweimal täglich“ abrechnen | vorhanden |

## Acceptance Criteria

`qa-lead` konsultiert; die Zahlen sind nachgerechnet, die Kriterien nicht ausgeführt, weil es noch keinen Code gibt.

**Testvoraussetzungen**

- **Regeldaten `WA0`** sind die Startwerte: `skala_geld` 100, `erloes_grund` 2 000, `erloes_je_sm` 50. K hat `kaufpreis` 7 200 000 und `betriebskosten_tag` 800 000, H hat 24 000 000 und 2 600 000. Dazu kommen `startkapital` 10 000 000, `zins_bp` 100, `zinsdeckel_pm` 150, `tilgung_pm` 300, `rahmen_pm` 500 und `perioden_max` 14. Wo ein AC nichts anderes nennt, gilt `WA0`.
- **Regeldaten `WA-R`** prüfen die Rundung. Sie gleichen `WA0`, nur ist `betriebskosten_tag` für K und H je 43 200.
- **Fixture `W1`** liefert die Häfen 1 bis 6 und die Distanzen aus `tests/fixtures/schiffe-und-reisen/`. Daraus folgt `erloes_je_teu`: 1–2 ergibt 7 000, 1–3 ergibt 17 000, 2–3 ergibt 12 000. Kennung 99 ist ein unbekannter Hafen und eine unbekannte Klasse.
- **Besitzer:** 1 ist der Spieler, 2 die KI-Reederei, 3 ein Besitzer ohne Konto, 0 die Welt.
- **Zeit:** Der Zeitanker ist `T_W` = 1 794 096 000. Er liegt auf 00:00 Weltzeit, denn `T_W` mod 86 400 = 0 und `ab_div(T_W, 43200)` = 41 530. „+x“ bedeutet `T_W` + x. Konten entstehen bei +0, solange nichts anderes genannt ist; ihre erste Periode reicht dann bis +21 600. Der Wert 1 794 090 000 ist nicht 00:00 (Open Questions).
- **Abkürzungen:** E ist der Fehlerzähler des Kerns, P die Zustandsprüfsumme. Zustände werden am Ende der genannten Sekunde gelesen.
- **Echter Kern:** Der echte Simulationskern läuft mit den Phasen 5, 10, 20 bis 40, 50 (`stichtag`) und 255 (Kommandos). Headless ersetzt ein Fake-Speicher das Journal (Simulationskern Regel 26).
- **`SR-Lesesicht-Double`** ersetzt die Flotten-Lesesicht von Schiffe und Reisen. Die Zahl n_c ist je Besitzer und Klasse einstellbar.
- **`FA-Double`** ersetzt Fracht und Nachfrage in Logic-ACs. Es plant Ereignisse in Phase 30, die `fracht_abgeliefert(besitzer, herkunft, ziel, menge)` rufen.
- **`IN-Double`** ist ein Testkommando. Es ruft in der Prüfung `kauf_pruefen` und in der Wirkung `kauf_buchen`, und es protokolliert die Antworten.
- **Test-Seams:**
  - `kasse`, `schuld`, die Summe seit Spielbeginn und die Kaufmarken lassen sich direkt setzen.
  - `kauf_buchen` lässt sich ohne vorherige Prüfung rufen.
  - Die Bestätigung des Journals lässt sich verzögern oder scheitern lassen.
  - E und P lassen sich lesen.
- **Kennzeichnung:** „vorläufig“ kennzeichnet nur noch Kriterien, die an einer offenen Frage, einer Messung oder einer noch fehlenden UX-Spezifikation hängen. Alle MVP-GDDs, auch der Simulationskern, sind Approved (Gate-Check Lauf 3, 2026-11-23).
- **Ablage und Nachweise:**
  - Logic-Tests liegen in `tests/unit/wirtschaft_und_abrechnung/`, Integration-Tests in `tests/integration/wirtschaft_und_abrechnung/`.
  - UI-Nachweise sind Screenshots in `production/qa/evidence/`, aufgenommen über `playwright@claude-plugins-official` im Web-Build bei 390 × 844 Hochformat.
  - Anzeigebeträge sind ganze Geld, gerundet mit `rund_div(roh, 100)`.

**Formeln**

- **AC-1** (Logic) **GIVEN** die Werte der Tabelle, **WHEN** `erloes_je_teu` und `erloes` rechnen, **THEN** gilt die Ergebnisspalte, und E bleibt gleich. Der reine Aufruf von `erloes_je_teu` erhöht E auch bei 1–1 und 1–99 nicht (Regel 6).

| herkunft–ziel | distanz | erloes_grund | erloes_je_sm | menge | erloes_je_teu | erloes | Prüfpunkt |
| ---- | ---- | ---- | ---- | ---- | ---- | ---- | ---- |
| Hamburg–Rotterdam | 65 | 2 000 | 50 | 1 | 5 250 | 5 250 | Beispiel |
| – | 400 | 2 000 | 50 | 30 | 22 000 | 660 000 | Beispiel |
| – | 30 | 2 000 | 50 | 1 | 3 500 | 3 500 | MVP-Untergrenze |
| – | 1000 | 2 000 | 50 | 1 | 52 000 | 52 000 | MVP-Obergrenze |
| – | 1000 | 0 | 10^6 | 10^4 | 10^9 | 10^13 | Bereichsgrenze |
| 1–1 | 0 | 2 000 | 50 | 10 | 2 000 | 20 000 | Herkunft = Ziel |
| 1–99 | 0 | 2 000 | 50 | 10 | 2 000 | 20 000 | Paar fehlt |

- **AC-2** (Logic) **GIVEN** t aus der Tabelle, **WHEN** `naechster_stichtag` rechnet, **THEN** gilt die Ergebnisspalte.
  - Das Ergebnis ist stets größer als t und höchstens t + 43 200.
  - Modulo 86 400 liegt es bei 21 600 oder 64 800.
  - Bei t = 0 liefert `ab_div` den Wert 21 600; ein `rund_div` lieferte 64 800.

| t | 0 | 21 599 | 21 600 | 64 799 | 64 800 | 86 399 | `T_W` | 2^40 |
| ---- | ---- | ---- | ---- | ---- | ---- | ---- | ---- | ---- |
| naechster_stichtag | 21 600 | 21 600 | 64 800 | 64 800 | 108 000 | 108 000 | `T_W` + 21 600 | 1 099 511 647 200 |

- **AC-3** (Logic) **GIVEN** t_stichtag aus der Tabelle, **WHEN** `periode_nr` rechnet, **THEN** gilt die Ergebnisspalte. Bei 21 600 liefert `ab_div` die 1; ein `rund_div` lieferte 2.

| t_stichtag | 21 600 | 64 800 | 108 000 | +21 600 | +64 800 | +108 000 | +626 400 | 1 099 511 647 200 |
| ---- | ---- | ---- | ---- | ---- | ---- | ---- | ---- | ---- |
| periode_nr | 1 | 2 | 3 | 41 531 | 41 532 | 41 533 | 41 545 | 25 451 659 |

- **AC-4** (Logic) **GIVEN** die Werte der Tabelle, **WHEN** `betrieb_periode` rechnet, **THEN** gilt die Ergebnisspalte. Vertauscht man die Reihenfolge der Klassen, bleibt jedes Ergebnis gleich.

| Regeldaten | t_s–t_e | Flotte (n_c) | Kaufmarken | betrieb_periode | E | Prüfpunkt |
| ---- | ---- | ---- | ---- | ---- | ---- | ---- |
| WA0 | +21 600 bis +64 800 | 1 K | – | 400 000 | ±0 | Beispiel, volle Periode |
| WA0 | +21 600 bis +64 800 | 2 K | K bei t_s + 10 800 | 700 000 | ±0 | Beispiel, Kauf in der Periode |
| WA0 | +21 600 bis +64 800 | 1 H | – | 1 300 000 | ±0 | Klasse H |
| WA0 | +21 600 bis +64 800 | 2 K, 1 H | – | 2 100 000 | ±0 | Summe der Klassen |
| WA0 | +0 bis +21 600 | 1 K | – | 200 000 | ±0 | erste, verkürzte Periode |
| WA0 | +30 000 bis +64 800 | 1 K | – | 322 222 | ±0 | Konto bei +30 000 angelegt; 322 222,2 rundet ab |
| WA0 | +21 600 bis +21 601 | 1 K | – | 9 | ±0 | dauer 1; 9,26 rundet ab |
| WA-R | +21 600 bis +21 601 | 1 K, 1 H | – | 1 | ±0 | Rundung auf der Summe; je Klasse gerundet ergäbe 2 |
| WA0 | +21 600 bis +64 800 | 1 K, 1 H | 2 × K bei t_s + 30 000 | 1 300 000 | +1 | mehr Marken als n_K; K gilt 0, H zählt weiter |
| WA0 | +21 600 bis +64 800 | 0 K | 1 × K bei t_s | 0 | +1 | Marke ohne Schiff, obwohl rechnerisch 0 |

- **AC-5** (Logic) **GIVEN** die Werte der Tabelle, **WHEN** `zinsen` rechnet, **THEN** gilt die Ergebnisspalte.

| schuld | kasse_nach_saldo | erloese_periode | Zins | Deckel | zinsen | Prüfpunkt |
| ---- | ---- | ---- | ---- | ---- | ---- | ---- |
| 3 600 000 | 5 000 000 | 1 166 000 | 36 000 | 174 900 | 36 000 | Beispiel |
| 3 600 000 | 5 000 000 | 100 000 | 36 000 | 15 000 | 15 000 | Deckel greift |
| 3 600 000 | −1 000 000 | 0 | 46 000 | 0 | 0 | Leerlauf zinsfrei |
| 0 | −400 000 | 1 000 000 | 4 000 | 150 000 | 4 000 | nur der Dispo nach Schritt 2 trägt |
| 0 | 400 000 | 1 000 000 | 0 | 150 000 | 0 | positive Kasse zählt nicht |
| 50 | 0 | 10^6 | 1 | 150 000 | 1 | 0,5 rundet auf |
| 49 | 0 | 10^6 | 0 | 150 000 | 0 | 0,49 rundet ab |
| 10^6 | 0 | 3 | 10 000 | 0 | 0 | Deckel 0,45 rundet ab |
| 10^6 | 0 | 4 | 10 000 | 1 | 1 | Deckel 0,6 rundet auf |

- **AC-6** (Logic) **GIVEN** die Werte der Tabelle, **WHEN** `tilgung` rechnet, **THEN** gilt die Ergebnisspalte. Danach ist `kasse` ≥ 0 und `schuld` ≥ 0.

| saldo | schuld | kasse_nach_zinsen | tilgung | Prüfpunkt |
| ---- | ---- | ---- | ---- | ---- |
| 766 000 | 3 600 000 | 5 000 000 | 229 800 | Beispiel; der Anteil am Saldo greift |
| 766 000 | 100 000 | 5 000 000 | 100 000 | `schuld` greift |
| 766 000 | 3 600 000 | 50 000 | 50 000 | `kasse` greift |
| 0 | 3 600 000 | 5 000 000 | 0 | Saldo ≤ 0 |
| −400 000 | 3 600 000 | 5 000 000 | 0 | negativer Saldo |
| 766 000 | 0 | 5 000 000 | 0 | keine Schuld |
| 766 000 | 3 600 000 | 0 | 0 | Kasse = 0 |
| 766 000 | 3 600 000 | −1 | 0 | Kasse im Dispo |
| 1 | 3 600 000 | 5 000 000 | 0 | 0,3 rundet ab |
| 2 | 3 600 000 | 5 000 000 | 1 | 0,6 rundet auf |
| 5 | 3 600 000 | 5 000 000 | 2 | 1,5 rundet auf |

- **AC-7** (Logic) **GIVEN** die Flotte der Tabelle, **WHEN** `kreditrahmen` rechnet, **THEN** gilt die Ergebnisspalte.

| Flotte | flottenwert | rahmen_pm | kreditrahmen | Prüfpunkt |
| ---- | ---- | ---- | ---- | ---- |
| 1 K | 7 200 000 | 500 | 3 600 000 | Startschiff, 36 000 Geld |
| 2 K | 14 400 000 | 500 | 7 200 000 | nach dem zweiten K, 72 000 Geld |
| 2 K, 1 H | 38 400 000 | 500 | 19 200 000 | Beispiel |
| keine | 0 | 500 | 0 | ohne Schiffe |
| 1 Schiff mit `kaufpreis` 3 | 3 | 500 | 2 | 1,5 rundet auf |

**Konto, Erlös und Kauf**

- **AC-8** (Logic) **GIVEN** die Besitzer 1 und 2 im Startzustand bei +0, **WHEN** der Zustand entsteht, **THEN** gilt:
  - Es gibt genau zwei Konten, beide mit `kasse` 10 000 000 und `schuld` 0.
  - Periode und Hauptbuch sind leer, und es gibt keine Kaufmarken.
  - Der nächste Stichtag ist +21 600.
  - Besitzer 0 hat kein Konto.
  - Die `quelle` von Konto 1 ist kleiner als die von Konto 2 (Regel 1).
- **AC-9** (Logic) **GIVEN** Konto 1 mit `kasse` 10 000 000, **WHEN** bei +100 `fracht_abgeliefert(1, 1, 3, 30)` kommt, **THEN** gilt:
  - Die laufende Periode hat Erlöse 510 000 und 30 TEU.
  - `kasse` bleibt 10 000 000 (Regel 5).
- **AC-10** (Logic) **GIVEN** drei Ablieferungen in einer Periode: (1, 1, 2, 10), (1, 1, 3, 5) und (1, 2, 3, 1). **WHEN** der Stichtag +21 600 läuft, **THEN** gilt:
  - Die Periode 41 531 hat genau eine `erloes`-Zeile mit 167 000 (70 000 + 85 000 + 12 000) und 16 TEU.
- **AC-11** (Logic) **GIVEN** `fracht_abgeliefert` mit Besitzer 0 beziehungsweise 3, **WHEN** der Aufruf kommt, **THEN** wird nichts gebucht, und E steigt je Aufruf um 1.
- **AC-12** (Logic) **GIVEN** Konto 1, **WHEN** `fracht_abgeliefert(1, 1, 1, 10)` und `fracht_abgeliefert(1, 1, 99, 10)` kommen, **THEN** gilt:
  - Jeder der beiden Aufrufe bucht 20 000 als Erlös.
  - E steigt je Aufruf um 1.
  - 1 000 Aufrufe von `erloes_je_teu(1, 1)` liefern jeweils 2 000 und lassen P und E gleich (Regel 6).
- **AC-13** (Logic) **GIVEN** die Werte der Tabelle, **WHEN** `IN-Double` `kauf_pruefen(besitzer, betrag)` ruft, **THEN** gilt die Antwortspalte. Es gilt die Reihenfolge der Gründe aus Regel 7, und P und E bleiben gleich.

| besitzer | kasse | betrag | Antwort |
| ---- | ---- | ---- | ---- |
| 1 | 10 000 000 | 7 200 000 | `ok` |
| 1 | 7 200 000 | 7 200 000 | `ok` |
| 1 | 7 199 999 | 7 200 000 | `kasse_reicht_nicht` |
| 1 | −1 | 1 | `kasse_reicht_nicht` (Dispo) |
| 1 | 10 000 000 | 0 | `betrag_ungueltig` |
| 3 | – | 0 | `betrag_ungueltig` (vor `kein_konto`) |
| 3 | – | 100 | `kein_konto` |
| 0 | – | 100 | `kein_konto` |

- **AC-14** (Logic, `IN-Double`) **GIVEN** `kasse` 10 000 000, 1 K und `SR-Lesesicht-Double` mit n_K = 2 ab dem Kauf, **WHEN** `IN-Double` bei +10 800 einen K mit `kauf_buchen(1, 7 200 000, schiff, K)` kauft, **THEN** gilt:
  - `kasse` ist sofort 2 800 000.
  - Die Kaufzeile hat 7 200 000.
  - Die Kaufmarke ist (K, +10 800).
  - Der Stichtag +21 600 bucht `betrieb` = rund_div(32 400 · 800 000, 86 400) = 300 000; danach ist `kasse` 2 500 000.
  - Ein Kauf mit einer Investitionsart, die kein `schiff` ist, legt keine Kaufmarke an.
- **AC-15** (Logic) **GIVEN** `kasse` 1 000 000, **WHEN** der Seam `kauf_buchen(1, 7 200 000, schiff, K)` ohne Prüfung ruft, **THEN** gilt:
  - Die Kaufzeile wird gebucht.
  - `kasse` ist −6 200 000, und E steigt um 1.
  - Das Konto wechselt von „Gedeckt“ nach „Im Dispo“ (Regel 3, Zustandstabelle).
- **AC-16** (Logic) **GIVEN** `kasse` 10 000 000, **WHEN** `kauf_buchen` mit den folgenden Fällen gerufen wird, **THEN** wird jeweils nichts gebucht: Kasse, Periode und Kaufmarken bleiben gleich, und E steigt je Fall um 1.
  - Betrag 0.
  - Betrag −5.
  - Besitzer 3.
  - `schiff` mit Klasse 99.

**Kommandos**

- **AC-17** (Logic) **GIVEN** die Werte der Tabelle, **WHEN** `kredit_aufnehmen` geprüft wird, **THEN** gilt die Ergebnisspalte. Es gilt der zuerst genannte Grund. Jede Ablehnung lässt Log, P und E unverändert.

| Flotte | schuld | kasse | betrag | Ergebnis | kasse / schuld danach |
| ---- | ---- | ---- | ---- | ---- | ---- |
| 1 K | 0 | 10 000 000 | 3 600 000 | angenommen | 13 600 000 / 3 600 000 |
| 1 K | 1 000 000 | 10 000 000 | 2 600 001 | `rahmen_ueberschritten` | unverändert |
| 1 K | 0 | 10 000 000 | 0 | `betrag_ungueltig` | unverändert |
| keine | 0 | 10 000 000 | −5 | `betrag_ungueltig` | unverändert |
| keine | 0 | 10 000 000 | 1 | `rahmen_ueberschritten` | unverändert |

- **AC-18** (Logic) **GIVEN** die Werte der Tabelle, **WHEN** `kredit_tilgen` geprüft wird, **THEN** gilt die Ergebnisspalte. Es gilt der zuerst genannte Grund. Jede Ablehnung lässt Log, P und E unverändert.

| schuld | kasse | betrag | Ergebnis | kasse / schuld danach |
| ---- | ---- | ---- | ---- | ---- |
| 1 000 000 | 10 000 000 | 1 000 000 | angenommen | 9 000 000 / 0 |
| 0 | 10 000 000 | 0 | `betrag_ungueltig` | unverändert |
| 0 | 10 000 000 | 100 | `keine_schuld` | unverändert |
| 1 000 000 | 500 000 | 2 000 000 | `schuld_kleiner` | unverändert |
| 1 000 000 | 500 000 | 600 000 | `kasse_reicht_nicht` | unverändert |
| 200 000 | −100 000 | 100 000 | `kasse_reicht_nicht` (Dispo) | unverändert |

- **AC-19** (Logic) **GIVEN** Spieler und KI mit gleichem Zustand, **WHEN** beide dieselben Kommandos aus AC-17 und AC-18 geben, **THEN** sind Ergebnisse und Kontowerte gleich (Regel 2).

**Stichtag**

- **AC-20** (Logic) **GIVEN** Konto 1 zu Beginn der Periode +21 600 bis +64 800 mit `kasse` 13 600 000, `schuld` 3 600 000 und 1 K. In der Periode wird abgeliefert: 6 TEU 1→3 (102 000) und 152 TEU 1→2 (1 064 000), zusammen 1 166 000 und 158 TEU. **WHEN** der Stichtag +64 800 läuft, **THEN** gelten die Schritte in dieser Reihenfolge:
  - **Betriebskosten:** 400 000.
  - **Saldo:** 766 000; `kasse` ist 14 366 000.
  - **Zinsen:** 36 000, der Deckel liegt bei 174 900; `kasse` ist 14 330 000.
  - **Tilgung:** 229 800; `kasse` ist 14 100 200, `schuld` ist 3 370 200.
  - **Hauptbuch:** Periode 41 532 hat genau die Zeilen `erloes` 1 166 000 (158 TEU), `betrieb` 400 000, `zins` 36 000 und `tilgung` 229 800, alle Beträge positiv.
  - **Neue Periode:** Sie ist leer, und der nächste Stichtag ist +108 000 (Regel 9).
- **AC-21** (Logic) **GIVEN** 1 K, `SR-Lesesicht-Double` mit n_K = 2 ab dem Kauf, eine Ablieferung (1, 1, 2, 10) in Phase 30 bei +21 600, einen Kauf eines K durch `IN-Double` bei +21 600 in Phase 255 und danach `kredit_aufnehmen(1 000 000)` in derselben Sekunde, **WHEN** die Sekunde +21 600 und der Stichtag +64 800 laufen, **THEN** gilt:
  - Periode 41 531 hat `erloes` 70 000 und `betrieb` 200 000, aber keine `kauf`- und keine `kredit`-Zeile.
  - Nach dem Stichtag ist `kasse` 9 870 000. `kauf_pruefen` sieht diesen Wert.
  - Danach ist `kasse` 2 670 000 und nach dem Kredit 3 670 000.
  - Die Kaufmarke hat `t_m` = +21 600 = `t_s`.
  - Periode 41 532 hat `betrieb` 800 000, `kauf` 7 200 000 und `kredit` 1 000 000.
- **AC-22** (Logic) **GIVEN** die Konten 1 und 2 mit verschiedenen Flotten und Erlösen, **WHEN** der Stichtag +21 600 einmal mit der Anlagereihenfolge 1, 2 und einmal mit 2, 1 läuft, **THEN** laufen die Stichtage nach aufsteigender `quelle`, und alle Kontowerte sind in beiden Fällen gleich.
- **AC-23** (Logic) **GIVEN** ein Konto, das bei +30 000 mit 1 K angelegt wird, **WHEN** der Stichtag +64 800 läuft, **THEN** gilt:
  - `betrieb` ist 322 222.
  - `periode_nr` ist 41 532 wie bei allen Konten.
  - Vor +64 800 bucht für dieses Konto kein Stichtag.
- **AC-24** (Logic) **GIVEN** den Ausgangszustand aus AC-20 mit manuellem `kredit_tilgen(1 000 000)` bei +30 000, **WHEN** der Stichtag +64 800 läuft, **THEN** gilt:
  - Nach dem Tilgen sind `kasse` 12 600 000 und `schuld` 2 600 000.
  - Am Stichtag sind die Zinsen 26 000 und die automatische Tilgung 229 800.
  - Danach sind `kasse` 13 110 200 und `schuld` 2 370 200.
  - Die Periode hat genau eine `tilgung`-Zeile mit 1 229 800 (Regel 11).

**Zustände und Übergänge**

- **AC-25** (Logic) **GIVEN** `kasse` 100 000, 1 K und keine Erlöse in der Periode +21 600 bis +64 800, **WHEN** der Stichtag läuft, **THEN** gilt:
  - `kasse` ist −300 000.
  - Das Konto wechselt von „Gedeckt“ nach „Im Dispo“.
  - `kauf_pruefen(1, 1)` antwortet `kasse_reicht_nicht`.
  - Die Schiffe fahren weiter.
- **AC-26** (Logic) **GIVEN** `kasse` 100 000, `schuld` 0, 1 K und Erlöse 200 000, **WHEN** der Stichtag +64 800 läuft, **THEN** gilt:
  - Der Saldo ist −200 000, die Kasse nach dem Saldo −100 000.
  - Die Zinsen sind 1 000, der Deckel liegt bei 30 000.
  - `kasse` ist −101 000, und das Konto ist „Im Dispo“.
- **AC-27** (Logic) **GIVEN** `kasse` −300 000, `schuld` 0, 1 K und Erlöse 1 160 000, **WHEN** der Stichtag +64 800 läuft, **THEN** gilt:
  - Der Saldo ist 760 000, und `kasse` ist 460 000.
  - Die Zinsen sind 0, weil die Zinsbasis nach Schritt 2 gleich 0 ist.
  - Die Tilgung ist 0, und das Konto ist „Gedeckt“.
- **AC-28** (Logic) **GIVEN** `kasse` −300 000, `schuld` 0 und 1 K, **WHEN** `kredit_aufnehmen(200 000)` kommt, **THEN** ist `kasse` −100 000, und das Konto bleibt „Im Dispo“. **WHEN** danach `kredit_aufnehmen(100 000)` kommt, **THEN** gilt:
  - `kasse` ist 0, und das Konto ist „Gedeckt“.
  - `kauf_pruefen(1, 1)` antwortet `kasse_reicht_nicht`.
  - `schuld` ist 300 000.

**Edge Cases**

- **AC-29** (Logic) **GIVEN** per Seam bei +0 `kasse` 500 000, `schuld` 3 600 000 und 1 K, ohne Erlöse, **WHEN** die Stichtage +21 600 bis +194 400 laufen, **THEN** gilt:
  - `kasse` ist nacheinander 300 000, −100 000, −500 000, −900 000 und −1 300 000.
  - Ab +64 800 ist das Konto „Im Dispo“.
  - Der Dispo wächst je volle Periode um genau 400 000.
  - Es entsteht keine `zins`- und keine `tilgung`-Zeile.
  - `schuld` bleibt 3 600 000.
  - Es gibt keinen Konkurs und keine Stilllegung.
- **AC-30** (Logic) **GIVEN** 1 K und `FA-Double` mit einer Ablieferung (1, 1, 2, 20) zu jeder vollen Stunde, je 140 000, **WHEN** 30 Stunden einmal live in Schritten und einmal als ein einziges Nachholen rechnen, **THEN** sind P und Hauptbuch je Start in beiden Läufen gleich (Regel 10).
  - **Start bei +0:** Es laufen 3 Stichtage. Die `erloes`-Zeilen sind 840 000, 1 680 000 und 1 680 000, die `betrieb`-Zeilen 200 000, 400 000 und 400 000. Am Ende ist `kasse` 13 200 000.
  - **Start bei +25 200 (07:00):** Es laufen 2 Stichtage, +64 800 und +108 000.
- **AC-31** (Integration) **GIVEN** den echten Kern, Konto 1 ab +0 und eine bestätigte Uhr-Rückfrage nach 101 Tagen (8 726 400 s), **WHEN** nachgeholt wird, **THEN** gilt:
  - Es laufen genau 202 Stichtage, der letzte bei +8 704 800 mit `periode_nr` 41 732.
  - Das Hauptbuch hält die Perioden 41 719 bis 41 732.
  - P ist gleich dem Live-Lauf.
- **AC-32** (Logic) **GIVEN** ein Konto ohne Schiffe, **WHEN** der Stichtag läuft und danach `kredit_aufnehmen(1)` kommt, **THEN** gilt:
  - Betriebskosten, Flottenwert, Kreditrahmen und Zinsen sind 0.
  - Die Antwort ist `rahmen_ueberschritten`.
- **AC-33** (Integration) **GIVEN** einen Spielstand bei +10 800 mit 1 K, `schuld` 3 600 000 und einer gebuchten `kauf`-Zeile von 7 200 000. Er wird mit einer neuen Regeldaten-Version geladen, in der K `kaufpreis` 6 000 000 und `betriebskosten_tag` 864 000 hat. **WHEN** `kredit_aufnehmen(1)` kommt und der Stichtag +21 600 ohne Erlöse läuft, **THEN** gilt:
  - Der Rahmen ist sofort 3 000 000, und die Antwort ist `rahmen_ueberschritten`.
  - `betrieb` ist rund_div(21 600 · 864 000, 86 400) = 216 000 für die ganze Periode.
  - Die `kauf`-Zeile bleibt 7 200 000.
  - Es gibt keine Zwangstilgung, und `schuld` bleibt 3 600 000.
- **AC-34** (Logic) **GIVEN** per Seam `kasse` = 2^63−1−100, ohne Schiffe, **WHEN** eine Ablieferung (1, 1, 2, 1) mit 7 000 und danach der Stichtag laufen, **THEN** ist `kasse` 2^63−1, und E steigt um 1. Dasselbe gilt für eine Summe seit Spielbeginn bei 2^63−1−100, in die eine Zeile mit 1 000 gefaltet wird. Im MVP ist der Fall nur über den Seam erreichbar.

**Hauptbuch und Zustand**

- **AC-35** (Logic) **GIVEN** das Szenario aus AC-30 ab +0, **WHEN** bis zum Stichtag +626 400 (`periode_nr` 41 545) gerechnet wird, **THEN** gilt:
  - Periode 41 531 ist gefaltet. Die Summe seit Spielbeginn ist `erloes` 840 000 (120 TEU) und `betrieb` 200 000.
  - Das Hauptbuch hält die Perioden 41 532 bis 41 545 mit 28 Zeilen.
  - `kasse` ist 28 560 000.
- **AC-36** (Logic) **GIVEN** den Lauf aus AC-35, **WHEN** nach jedem Stichtag geprüft wird, **THEN** ist je Art die Summe seit Spielbeginn plus alle gehaltenen Zeilen gleich der Summe aller Buchungen. Bei +626 400 sind das 24 360 000 `erloes` (174 Ablieferungen, 3 480 TEU) und 5 800 000 `betrieb`.
- **AC-37** (Logic) **GIVEN** die Läufe aus AC-20 bis AC-33 und AC-35 (AC-34 sättigt absichtlich), dazu `kasse_anfang` und `schuld_anfang` als Werte zu Beginn des Laufs nach allen Seams, **WHEN** nach jedem Stichtag geprüft wird, **THEN** gelten diese Abgleiche (Regel 11):
  - Alle Zeilenbeträge sind größer als 0.
  - `kasse` = `kasse_anfang` + (`erloes` + `kredit`) − (`betrieb` + `zins` + `kauf` + `tilgung`), jeweils über die im Lauf gebuchten Beträge (Summe seit Spielbeginn plus gehaltene Zeilen, abzüglich der Werte zu Beginn des Laufs).
  - `schuld` = `schuld_anfang` + Σ `kredit` − Σ `tilgung` über denselben Lauf.
  - Ein Lauf ab Startzustand ohne Seam (etwa AC-21, AC-30, AC-35) hat `kasse_anfang` = `startkapital` und `schuld_anfang` = 0.
- **AC-38** (Logic) **GIVEN** ein Konto mit Zeilen und Kaufmarken, **WHEN** je genau ein Feld geändert wird, **THEN** ändert sich P. Die Felder sind: `kasse`, `schuld`, die Erlöse der laufenden Periode, eine Kaufmarke, eine Summe seit Spielbeginn und der Index des nächsten Stichtags (Regel 12).
- **AC-39** (Logic) **GIVEN** den Zustand aus AC-21 bei +30 000, **WHEN** er gespeichert und geladen wird, **THEN** gilt:
  - P ist gleich, und es wird nichts neu gerechnet.
  - `stichtag` +64 800 steht genau einmal im Terminkalender.
  - Der Abschnitt heißt `wirtschaft`, Version 1.
- **AC-40** (Logic) **GIVEN** 1 K bei +10 800, **WHEN** die Lesesicht gelesen wird, **THEN** zeigt sie folgende Werte, und das Lesen ändert P nicht (Regel 13):
  - `kasse` 10 000 000, `schuld` 0 und den Rahmen 3 600 000.
  - Den Zustand „Gedeckt“.
  - Erlöse 0, TEU 0 und aufgelaufene Betriebskosten 100 000.
  - Den nächsten Stichtag +21 600.
  - Die Deckung „K ja“ und „H nein“.

**Determinismus**

- **AC-41** (Logic) **GIVEN** zweimal den gleichen Startzustand, das gleiche Log und die gleichen Regeldaten aus AC-30, **WHEN** beide Läufe rechnen, headless und im Web-Build (Golden-Run), **THEN** ist P gleich.
- **AC-42** (Logic, statisch) **GIVEN** den Quelltext von Wirtschaft unter `src/`, **WHEN** der Prüftest ihn durchsucht, **THEN** gilt:
  - Es gibt kein `float`, kein Fließkomma-Literal und keine Fließkomma-Funktion.
  - `/` steht nur innerhalb von `rund_div` und `ab_div`.
  - `ab_div` hat genau 2 Aufrufstellen: den Stichtags-Index und `periode_nr`.

**Integration**

- **AC-43** (Integration) **GIVEN** Fixture `WP` mit `W1` und den echten Systemen Fracht und Nachfrage, Schiffe und Reisen sowie Liniennetz und Takt. Ein K von Besitzer 1 fährt auf L = [1, 2, 3], und an Hafen 1 liegen 120 TEU nach 3. **WHEN** K an Hafen 3 abliefert, **THEN** gilt:
  - Die Periode erhält `erloes` 120 · 17 000 = 2 040 000 mit 120 TEU.
  - `kasse` bleibt bis zum Stichtag gleich.
- **AC-44** (Integration) **GIVEN** das echte Schiffe und Reisen. Im Startzustand bei +0 hat Besitzer 1 2 K und 1 H, Besitzer 2 hat 2 H. **WHEN** die Stichtage +21 600 und +64 800 laufen, **THEN** gilt:
  - **Besitzer 1:** `betrieb` ist 1 050 000 und 2 100 000, der Rahmen 19 200 000.
  - **Besitzer 2:** `betrieb` ist 1 300 000 und 2 600 000, der Rahmen 24 000 000.
- **AC-45** (Integration) **GIVEN** 1 K von Besitzer 1, **WHEN** `IN-Double` bei +32 400 in einem Kommando `kauf_pruefen` ruft, `kauf_buchen` bucht und das echte `schiff_anlegen` mit K ausführt, **THEN** liest der Stichtag +64 800 n_K = 2, und `betrieb` ist 700 000, ohne dass E steigt.

**Fork und Kontrollverlauf**

- **AC-46** (Logic) **GIVEN** 1 K, ohne Erlöse, `SR-Lesesicht-Double` mit n_K = 2 im Fork ab dem Kauf, im Hauptverlauf n_K = 1, **WHEN** bei +10 800 ein Fork entsteht, `IN-Double` im Fork einen K kauft und der Fork bis +21 600 rechnet, **THEN** gilt:
  - Im Fork ist `kasse` 10 000 000 − 7 200 000 − 300 000 = 2 500 000.
  - Der Hauptverlauf hat bei +21 600 `kasse` 9 800 000.
  - P und Ereignisstrom des Hauptverlaufs bleiben unberührt.
- **AC-47** (Logic) **GIVEN** 1 K, ohne Erlöse, und `kredit_aufnehmen(1 000 000)` als Eingriff i bei +10 800, **WHEN** Hauptverlauf und Kontrollverlauf ohne i bis +64 800 rechnen, **THEN** gilt:
  - Der Hauptverlauf hat `kasse` 10 400 000 und `schuld` 1 000 000.
  - Der Kontrollverlauf hat `kasse` 9 400 000 und `schuld` 0.
  - Beide haben `betrieb` 200 000 und 400 000.
  - Ein Kontrollverlauf ohne Ausschluss hat dieselbe P wie der Hauptverlauf.

**Oberfläche** (Nachweis sind Screenshots in `production/qa/evidence/`)

- **AC-48** (UI) **GIVEN** den Zustand aus AC-20 nach dem Stichtag +64 800 und `neu_ab_s` = 30 000 mit `kasse_neu_ab` 13 600 000 (Zeitraffer Regel 18a), **WHEN** der Spieler bei +70 000 öffnet, **THEN** erscheint der Abrechnungsbogen von selbst. Er zeigt:
  - Die Kasse sofort als 141 002, ohne Hochzählen, und daneben den Saldo seit dem letzten Besuch + 5 002 (Kassenänderung von 13 600 000 auf 14 100 200).
  - Den nächsten Stichtag 06:00.
  - Erlöse 11 660 mit 158 TEU, Betrieb 4 000 mit 1 Schiff, Zinsen 360, Tilgung 2 298 und offene Schuld 33 702.
  - Den Verlauf der gehaltenen Perioden: positive Perioden als gefüllte Petrol-Balken nach oben, negative als Umriss nach unten.
  - Unter `daumen_oben` die Einträge „Investieren“, „Kredit“ und „Tilgen“ (offene Schuld 33 702) und die Knopfzeile mit nur „Weiter“ (KO7, KO8, KO11).

  Es gibt keine Einzelbuchungen und kein Grün, Rot oder Zinnober. Ziehen am Griff wirkt wie „Weiter“ (KZ4). Liegt seit dem letzten Besuch kein Stichtag, erscheint der Bogen nicht von selbst, ist aber über den Kontor-Eintrag „Abrechnung“ erreichbar, dann mit „‹ Zurück“ und ohne „Weiter“ (KO5).
- **AC-49** (UI) **GIVEN** 1 K, `kasse` 10 000 000, `schuld` 0 und freien Rahmen 3 600 000, **WHEN** das Kredit-Sheet öffnet, **THEN** gilt:
  - Es zeigt den freien Rahmen 36 000.
  - Es bietet die Stufen 9 000, 18 000, 27 000 und 36 000 als Chips ohne Tastatur.
  - Es zeigt Zins je Abrechnung, Deckel und Tilgungsregel sowie einen Primärknopf „Kredit aufnehmen“, ohne „Bestätigen“ und „Abbrechen“ (KO4).
  - Wahl der Stufe 18 000 und Tipp auf „Kredit aufnehmen“ senden `kredit_aufnehmen(1 800 000)`.
- **AC-50** (UI) **GIVEN** `schuld` 3 600 000 und `kasse` 2 000 000, **WHEN** das Tilgen-Sheet öffnet, **THEN** gilt:
  - Es zeigt die offene Schuld 36 000.
  - Es bietet die Stufen 5 000, 10 000, 15 000 und 20 000, also 25 bis 100 % von min(Schuld, Kasse).
  - Es zeigt einen Primärknopf „Tilgen“, ohne „Bestätigen“ und „Abbrechen“ (KO4).
- **AC-51** (UI) **GIVEN** `kasse` −101 000 (AC-26), **WHEN** der Bogen offen ist und danach das Kontor, **THEN** gilt:
  - Das Dispo-Band, ein Umriss-Band mit Icon und Satz in Petrol (KO6), zeigt wörtlich „Kasse unter null. Schiffe fahren weiter, Käufe warten, bis die Kasse wieder reicht.“
  - Die Kasse steht als −1 010 mit echtem Minuszeichen.
  - Der Screenshot enthält keinen Pixel im Zinnober-Ton der Art Bible.
  - Der Eintrag „Investieren“ nennt den Grund in der Unterzeile; die Käufe im Investieren-Blatt sind gesperrt (KO7, KO8, KO11).
  - Im Kontor steht derselbe Satz im Umriss-Band in Knochenweiß.
- **AC-52** (UI) **GIVEN** `kasse` 10 000 000, **WHEN** die Kaufziele K und H sichtbar sind, **THEN** zeigt K „reicht“ und H gedimmt „fehlen 140 000“ in der Unterzeile, beides vor dem Tippen (IV5).
- **AC-53** (UI) **GIVEN** einen Test-Seam, der die Kommandos mit den Gründen aus AC-17 und AC-18 auslöst, **WHEN** das Sheet die Ablehnung erhält, **THEN** steht der Satz am Sheet:

| Grund | Satz |
| ---- | ---- |
| `rahmen_ueberschritten` | „Der Kreditrahmen reicht dafür nicht.“ |
| `kasse_reicht_nicht` | „Die Kasse reicht dafür nicht.“ |
| `keine_schuld` | „Es ist kein Kredit offen.“ |
| `schuld_kleiner` | „Der Betrag ist größer als der offene Kredit.“ |
| `betrag_ungueltig` | „Der Betrag muss größer als null sein.“ |

  Kasse und Schuld bleiben in jedem Fall unverändert.
- **AC-54** (UI) **GIVEN** das Kredit-Sheet aus AC-49 und eine um 2 s verzögerte Journal-Bestätigung, **WHEN** der Spieler die Stufe 18 000 bestätigt, **THEN** gilt:
  - Die Schaltfläche reagiert innerhalb von 100 ms sichtbar und ist gesperrt.
  - Kasse und Schuld zeigen bis zur Bestätigung 100 000 und 0.
  - Erst nach der Bestätigung schließt das Sheet zur Herkunft, und dort zeigen sie 118 000 und 18 000 (KZ1).
  - Scheitert die Sicherung, bleiben 100 000 und 0 stehen, und der Grund `nicht_gesichert` erscheint.
- **AC-55** (UI) **GIVEN** ein offenes Kredit-Sheet mit `schuld` 3 600 000, 1 K und dem Szenario aus AC-20, **WHEN** während des Besuchs der Stichtag +64 800 läuft, **THEN** gilt:
  - Das Sheet bleibt offen.
  - Die Kasse springt ohne Unterbrechung auf 141 002.
  - Der freie Rahmen wird neu gerechnet auf rund_div(229 800, 100) = 2 298 Geld, die Stufen auf 575, 1 149, 1 724 und 2 298 (Stufenrundung nach UI Requirements).
- **AC-56** (UI) **GIVEN** den Bogen bei 390 × 844 Hochformat, **WHEN** er mit einer Hand bedient wird, **THEN** liegen alle Schaltflächen und Chips im unteren Drittel, und kein Betrag zeigt Nachkommastellen. Die Rundung prüft der Fall 322 222 roh, angezeigt als 3 222.

## Open Questions

| Frage | Zuständig | Bis wann |
| ---- | ---- | ---- |
| Sind zwei Netzstile wirtschaftlich gleichwertig (Säule 5)? Im gleichseitigen Rechenbeispiel liegt der Hub 14 % hinter Direkt. Zeitraffer-Spike mit echter Weltgeometrie, `erloes_grund` und `erloes_je_sm` gemeinsam einstellen. Säule 5 ist nicht Gegenstand des MVP-Tests (Entscheidung des Nutzers, 2026-11-22, Cross-Review D3); diese Spike-Messung bleibt. | economy-designer, Spike | vor Prüfpunkt A |
| Welche Geldsenken gibt es nach der Sättigung mit Schiffen (etwa ab Tag 14)? Ohne sie wächst die Kasse ohne Grenze. | Investitionen und Netzstile | Beantwortet: im MVP Regionen, Linien und Kais (Investitionen und Netzstile Regel 6), danach Fortschritt |
| Text in Schiffe und Reisen, „Folgen für die Planung“: 370 gegen 101 TEU je Tag gelten bei voller Füllung, nicht bei 50 % Planungsfüllung; das Verhältnis 3,7 stimmt. Korrektur mit eigener Freigabe (Entscheidung des Nutzers: zunächst nur hier vermerkt). | Nutzer, Schiffe und Reisen | beim nächsten Nachzug von Schiffe und Reisen |
| Startflotte und Startzustand der Konten (Annahme: 1 Küstenfrachter, 1 Linie) | Einstieg, Investitionen und Netzstile | Teilweise beantwortet: je Konto 1 Küstenfrachter auf 1 Linie vom Heimathafen, ohne Kosten (Investitionen und Netzstile Regel 15); die Anzeige legt Einstieg fest |
| Gibt es im MVP einen Schiffsverkauf? Dann braucht `betrieb_periode` Verkaufsmarken, und der Kreditrahmen kann unter die Schuld sinken. | Investitionen und Netzstile | Beantwortet: kein Verkauf und kein Umrüsten im MVP (Investitionen und Netzstile Regel 14) |
| ~~Welcher Wert misst das Ergebnis eines Eingriffs (Kasse, Saldo, Erlöse)?~~ | Nachweis | Beantwortet 2026-11-21: das Betriebsergebnis aus kumulierten Erlösen minus Betriebskosten im Fenster (Nachweis Regel 3, Formel `wert_kumuliert`) |
| ~~Wie erscheint der Stichtag im Zeitraffer und im Logbuch?~~ | Zeitraffer, Rückkehr, Logbuch | Beantwortet 2026-11-21: als Stichtags-Marke im Streifen, ohne Text; der Satz „06:00 Abrechnung + 94 400“ steht in Rückkehr-Ansicht und Logbuch (Zeitraffer, Rückkehr, Logbuch, Regeln 6 und 17) |
| Name der Währung und Zeichen in der Anzeige | Nutzer, writer | vor `/ux-design` |
| Wer verbindet Kauf und Anlage eines Schiffs? Vorschlag: Investitionen und Netzstile ruft in einem Kommando `kauf_pruefen`, dann `kauf_buchen` und `schiff_anlegen` (Schiffe und Reisen), damit Kaufmarke und Flotte nie auseinanderlaufen. | Investitionen und Netzstile | Beantwortet wie vorgeschlagen: `schiff_kaufen` prüft und bucht in einem Kommando, `schiff_anlegen` ist nur noch Teilwirkung (Investitionen und Netzstile Regeln 1 bis 3) |
| Zeitanker in zwei freigegebenen GDDs: Fracht und Nachfrage (AC-Einleitung) und Schiffe und Reisen (AC-Einleitung) nennen T = 1794090000 als 00:00 Weltzeit. Es gilt 1794090000 mod 86400 = 80400, also 22:20 Uhr; Mitternacht wäre 1794096000. Die ACs dieses GDD nutzen 1794096000. Korrektur dort mit eigener Freigabe (Entscheidung des Nutzers: zunächst nur hier vermerkt). | Nutzer, Fracht und Nachfrage, Schiffe und Reisen | Erledigt 2026-11-22: Fracht und Nachfrage nutzt 1794096000 (Cross-Review W19); Schiffe und Reisen nennt T ohne Uhrzeit und bleibt unverändert |
| Zeitbudget für nachgeholte Stichtage: Nach 101 Tagen laufen 202 Stichtage je Konto (AC-31). Das GDD nennt kein Budget; der Aufwand gilt als klein gegen Fracht und Schiffe, ist aber nicht gemessen. | performance-analyst, Simulationskern-Spike | vor Prüfpunkt A |
| Fixture `WP` stammt aus Fracht und Nachfrage mit dem falschen Zeitanker 1794090000. AC-43 nutzt daraus nur Häfen, Distanzen und Linien, nicht T. Nach der Korrektur dort prüfen. | qa-lead | Erledigt 2026-11-22: Zeitanker in Fracht korrigiert, AC-43 unberührt |
