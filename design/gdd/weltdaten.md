# Weltdaten

> **Status**: Approved (Re-Review vom 2026-11-09, Verdikt APPROVED; Empfehlungen offen im Review-Log)
> **Author**: Nutzer + Agenten
> **Last Updated**: 2026-12-06 (Folge-Änderungen aus ADR-0001 bis ADR-0008, freigegeben vom Nutzer); zuvor 2026-11-22 (Warnungen aus dem Cross-Review: W10, I1); zuvor 2026-11-22 (veraltete Vorläufig-Vermerke bereinigt, Gate-Check Technical Setup Lauf 2); zuvor 2026-11-22 (Status-Zellen „Designed“ auf Approved; zuvor 2026-11-21 (Nachzug Nachweis; Kopf an Review-Log und Systemindex angeglichen))
> **Last Verified**: 2026-11-08
> **Implements Pillar**: Indirekt Säule 3 (Jeder Eingriff zeigt sich) und Säule 5 (Meine Reederei)

## Summary

Weltdaten sind der feste Katalog der Spielwelt: 12 Häfen in 6 Regionen auf einer Weltkarte, die Distanzen zwischen ihnen und zwei Schiffsklassen. Spieler bedienen das System nie direkt, spüren aber seine Folgen: Eine sichtbar längere Strecke ist auch länger, und Prognose und Nachweis rechnen auf jedem Gerät gleich. Es besteht, damit alle Fachsysteme dieselben geprüften Zahlen lesen und die Karte den Regeln nicht widerspricht.

> **Quick reference** — Layer: `Foundation` · Priority: `MVP` · Key deps: `None`

## Overview

Weltdaten sind der unveränderliche Katalog der Spielwelt: die Weltkarte mit ihren Regionen, die Häfen, die Distanzen zwischen ihnen und die Schiffsklassen. Das System enthält nur Daten und keine Regeln; es rechnet nichts und ändert sich zur Laufzeit nicht. Die Fachsysteme der Simulation (Liniennetz und Takt, Fracht und Nachfrage, Schiffe und Reisen, Investitionen und Netzstile) lesen daraus die Regeldaten, die Karte liest nur, wo und wie etwas zu zeichnen ist. Alles, was sich im Spiel ändert, etwa ausgebaute Kais oder wartende Fracht, gehört den Fachsystemen und liegt im Spielstand. Die Regeldaten sind Teil der Regeldaten des Simulationskerns: Ihre Version steht im Spielstand, und eine neue Version gilt nach dem Laden für die ganze Abwesenheit. Spieler bedienen das System nie direkt; es sorgt dafür, dass Prognose und Nachweis auf jedem Gerät mit denselben Entfernungen und Klassenwerten rechnen. Wie die Daten gespeichert und geladen werden, legt eine noch zu schreibende Architekturentscheidung (ADR) fest.

## Detailed Design

### Core Rules

Alle Werte in diesem Abschnitt sind Strukturvorgaben; die Zahlen selbst folgen in den Formulas. Die Häfen sind eine Entscheidung des Nutzers vom 2026-11-08: Sie verteilen sich über alle Weltregionen und ersetzen die Ozeane des Konzepts durch Regionen.

**Aufbau**

1. Weltdaten bestehen aus zwei getrennten Teilen. **Regeldaten** bestimmen die Simulation oder kennzeichnen ihre Einträge und zählen zu den Regeldaten des Simulationskerns (Klasse A). **Darstellungsdaten** bestimmen nur das Bild; sie gehören weder zur Prüfsumme noch zur Regeldaten-Version.
2. Weltdaten ändern sich zur Laufzeit nicht. Fachsysteme lesen sie und schreiben nie hinein. Ein neuer Stand entsteht nur mit einem neuen Build.
3. Die Einheiten des Katalogs sind Regionen, Häfen, Distanzen und Schiffsklassen. Das MVP hat 6 Regionen, 12 Häfen, 66 Distanzen und 2 Schiffsklassen.

**Kennungen und Reihenfolge**

4. Regionen, Häfen und Schiffsklassen haben stabile ganzzahlige Kennungen ab 1. Neue Einträge erhalten neue Kennungen, eine Kennung wird nie wiederverwendet, auch nicht nach dem Entfernen eines Eintrags; das Bauwerkzeug führt dazu die Liste aller je vergebenen Kennungen. Spielstände und Kommando-Logs verweisen dauerhaft auf diese Kennungen. Der Leser beantwortet mit `hat_kennung(art, id)`, ob es einen Eintrag gibt; was bei einer fehlenden Kennung geschieht, steht in den Edge Cases.
5. Listen werden immer aufsteigend nach Kennung durchlaufen, Distanzen aufsteigend nach dem Paar (`hafen_a`, `hafen_b`). Der Lader sortiert immer danach; die Reihenfolge in der Datei hat keine Bedeutung (Entscheidung des Nutzers). Wer die Weltdaten durchläuft, nutzt diese Reihenfolge; ungeordnete Container sind im Kern verboten.

**Werte**

6. Jeder Zahlenwert der Regeldaten ist eine Ganzzahl mit festgelegter Einheit und `skala` (siehe Feldtabelle). Ein nicht ganzzahliger Wert macht die Regeldaten ungültig. Es zählt der Wert, nicht die Schreibweise: 65.0 gilt als 65, 65.5 ist ungültig. Das hält die Regel unabhängig davon, ob das Datenformat Ganzzahlen unterscheidet.
7. Namen sind Textschlüssel (`name_key`) nach dem Muster `[a-z][a-z0-9_.]*`, etwa `hafen.hamburg`, nie feste Texte. Der Schlüssel zählt zu den Regeldaten, die Texte der Sprachfassungen nicht: Ein neuer Text braucht keine neue Regeldaten-Version (Entscheidung des Nutzers). Das MVP liefert nur Deutsch; abweichende Namen wie Genua/Genoa entstehen später über die Sprachfassungen.
8. Eine Distanz ist ein Spielmaß in Seemeilen (`sm`), frei gesetzt und nicht der realen Entfernung nachgebaut. Je ungeordnetem Hafenpaar gibt es genau eine Zeile mit `hafen_a` < `hafen_b`, die Tabelle ist lückenlos und damit symmetrisch. Die beiden Häfen sind verschieden, die Distanz liegt zwischen 30 und 1000 `sm`. Es gibt keinen Seewege-Graphen und in den Regeldaten keine Wegpunkte.
9. Kein Umweg ist kürzer als die Direktfahrt: Für je drei Häfen gilt die Dreiecksregel aus den Formulas. Ohne sie könnte ein Hub die Direktlinie allein durch die Datentabelle schlagen.
10. Alle festen Werte einer Schiffsklasse stehen in ihrer Zeile, auch Kaufpreis und Betriebskosten (Entscheidung des Nutzers). Welche Zahlen dort stehen und was sie bewirken, legt Wirtschaft und Abrechnung fest; dessen GDD bestimmt auch die `skala` der Geldwerte.

**Bindung von Karte und Distanz**

11. Die Darstellungsdaten enthalten je Hafen die Lage auf der Karte und je Hafenpaar einen oder zwei aneinandergesetzte Bögen, damit Linien ums Land führen (Entscheidung des Nutzers). Das ist reines Bild, kein Wegpunkt der Simulation. Zwei Bögen nutzt die Arbeit an der Karte nur, wo einer allein Land kreuzen oder das Toleranzband verfehlen würde, etwa weil die Dreiecksregel die Distanz deckelt. Das ist eine Arbeitsregel; das Werkzeug prüft nur die gesetzten Bögen (Entscheidung des Nutzers). Die Gesamtlänge ist die Kartenlänge des Paars. Zwei Bögen stoßen ohne sichtbaren Knick aneinander: Am Verbindungspunkt weichen die Richtungen vom ersten Kontrollpunkt zum Verbindungspunkt und vom Verbindungspunkt zum zweiten Kontrollpunkt höchstens um `knick_max` voneinander ab (Entscheidung des Nutzers), denn die Art Bible reserviert Ecken auf der Karte für die Nachweis-Kerbe und die Engpass-Marke.
12. Die Distanz eines Paars darf nur innerhalb des Toleranzbands aus den Formulas von seiner Kartenlänge abweichen (Entscheidung des Nutzers). Das sichert, dass eine deutlich längere Strecke auf der Karte auch länger aussieht. Die Prüfung läuft beim Bauen der Daten, nicht auf dem Gerät des Spielers. Toleranzband und Dreiecksregel gelten ohne Vorrang: Lassen sie sich nicht gemeinsam erfüllen, scheitert der Build, und der Bogen wird neu gesetzt.

**Prüfung und Version**

13. Bevor der Kern lädt, prüft der Lader der Weltdaten die Regeldaten in dieser Reihenfolge und meldet den ersten Verstoß mit Art und Kennung: `abdruck` (Fingerabdruck passt nicht), `tabelle_leer`, `feld_fehlt`, `nicht_ganzzahlig`, `bereich` (Zahlenwert außerhalb seines Bereichs, ohne Kennungen), `kennung` (doppelt oder kleiner 1), `verweis` (nicht auflösbar), `region_ohne_hafen`, `distanz_tabelle` (Zeile fehlt oder doppelt, `hafen_a` ≥ `hafen_b`). Ein einziger Verstoß macht die Regeldaten ungültig. Den Inhalt der Weltdaten prüft nur dieser Lader; der Simulationskern vergleicht für sie nur die Version und prüft seine eigenen Regeldaten wie Phasen selbst.
14. Jede Änderung an den Regeldaten verlangt eine neue Regeldaten-Version. Jeder Abschnitt der Regeldaten trägt einen eigenen Abdruck: SHA-256 über die kanonische Kodierung des Abschnitts (Spielstand Regel 5), ausgegeben als 64 Hex-Zeichen in Kleinbuchstaben. Vor dem Kodieren wird normalisiert: Ein gültiger Zahlen-String wird zur Ganzzahl, und Listen von Einträgen werden sortiert, damit die Reihenfolge in der Datei keine Rolle spielt (ADR-0004 Abschnitt 3). Der Build speichert je Version die Abdrücke aller Abschnitte und bricht ab, wenn sich der Inhalt eines Abschnitts bei gleicher Version ändert; dieselben Abdrücke rechnet und prüft der Lader mit demselben Code (Entscheidung des Nutzers). Der Abdruck des Abschnitts `welt` deckt genau die Regeldaten der Weltdaten. Die Phasen des Kerns und die Regeldaten der anderen Systeme decken die Abdrücke ihrer eigenen Abschnitte, zum Beispiel `kern`. Version und Abdrücke selbst zählen nicht dazu. Eine Änderung an den Darstellungsdaten verlangt nie eine; sie berührt keinen Spielstand.
15. Was der Spieler besitzt oder erschlossen hat, steht nicht in den Weltdaten. Regionen sind die Einheit, in der Investitionen und Netzstile erschließen; der Zustand dazu gehört Investitionen und Netzstile.

**Felder**

| Eintrag | Feld | Art | Einheit, `skala` | Bedeutung |
| ---- | ---- | ---- | ---- | ---- |
| Welt | `regeldaten_version`, `abdruck` | Kopf | Ganzzahl, Text | Version des Regeldaten-Bündels und Abdruck des Abschnitts `welt` (Regel 14) |
| Region | `id`, `name_key` | Regeldaten | Kennung, Textschlüssel | Einheit der Erschließung |
| Hafen | `id`, `name_key`, `region_id` | Regeldaten | Kennung, Textschlüssel, Verweis | Ein Hafen gehört zu genau einer Region |
| Hafen | `start_kais` | Regeldaten | Anzahl, `skala` 1 | Kais zu Spielbeginn; Ausbau und Obergrenze regelt Investitionen und Netzstile |
| Distanz | `hafen_a`, `hafen_b`, `distanz` | Regeldaten | Verweise, `sm`, `skala` 1 | Direktfahrt, eine Zeile je Paar |
| Schiffsklasse | `id`, `name_key` | Regeldaten | Kennung, Textschlüssel | |
| Schiffsklasse | `kapazitaet` | Regeldaten | TEU, `skala` 1 | Ladung je Schiff |
| Schiffsklasse | `geschwindigkeit` | Regeldaten | Knoten, `skala` 100 | Fahrtgeschwindigkeit |
| Schiffsklasse | `kaufpreis`, `betriebskosten_tag` | Regeldaten | Geld, `skala` durch Wirtschaft und Abrechnung | Feste Klassenkosten |
| Hafen | `karte_x`, `karte_y`, `namen_seite` | Darstellung | dp im Referenzraum 390 × 844; `land` oder `see` | Lage und Seite des Namens (Art Bible, „Beschriftung und Freiraum“) |
| Distanz | `boegen` | Darstellung | dp | Ein oder zwei Bögen mit je einem Kontrollpunkt, bei zwei zusätzlich der Verbindungspunkt |
| Welt | Küstenlinien | Darstellung | geschlossene Kurvenzüge, dp | Je Landmasse ein geschlossener Umriss; was über den Kartenrand reicht, schließt außerhalb des Bildes. Häfen liegen auf der Küste; Europa und Asien sind eine Landmasse (Umrisse freigegeben 2026-12-22) |

**Inhalt des MVP**

Die Mitte der Karte ist der Atlantik (Entscheidung des Nutzers); der Pazifik liegt am Rand, eine direkte Pazifik-Strecke gibt es nicht.

| Region | Häfen (Kennung) |
| ---- | ---- |
| 1 Europa | Hamburg (1), Rotterdam (2) |
| 2 Nordamerika | New York (3), Savannah (4) |
| 3 Südamerika | Santos (5), Buenos Aires (6) |
| 4 Afrika | Dakar (7), Durban (8) |
| 5 Asien | Singapur (9), Schanghai (10) |
| 6 Ozeanien | Sydney (11), Perth (12) |

Die beiden Schiffsklassen heißen vorläufig Küstenfrachter (1) und Hochseefrachter (2).

### States and Transitions

Weltdaten haben zur Laufzeit keine Zustände. Nur das Laden kennt zwei Ergebnisse:

| Ergebnis | Bedingung | Folge |
| ---- | ---- | ---- |
| gültig | Alle Prüfungen aus Regel 13 bestanden | Fachsysteme lesen die Regeldaten; es gibt danach keinen Übergang mehr |
| ungültig | Mindestens ein Verstoß gegen Regel 13 | Das Spiel startet nicht, kein Spielstand wird berührt (siehe Edge Cases) |

### Interactions with Other Systems

Weltdaten liefern nur und empfangen nichts. Die lesenden GDDs sind Approved und legen ihre Schnittstellen dort fest.

| System | Liest aus den Weltdaten | Besitzer der Schnittstelle |
| ---- | ---- | ---- |
| Simulationskern | Liest den Inhalt nicht. Er versioniert die Regeldaten als Ganzes und meldet Abweichungen beim Laden; keine Kernlogik kennt Häfen oder Distanzen | Kern (Version), Weltdaten (Inhalt) |
| Liniennetz und Takt | Häfen, Distanzen | Weltdaten |
| Fracht und Nachfrage | Häfen, Regionen; Nachfragewerte führt es selbst je Kennung | Weltdaten |
| Schiffe und Reisen | Distanzen, `kapazitaet`, `geschwindigkeit` | Weltdaten; die Reisedauer-Formel gehört Schiffe und Reisen |
| Engpass und Grundsätze | `start_kais` als Ausgangswert der Kaikapazität | Weltdaten |
| Wirtschaft und Abrechnung | `kaufpreis`, `betriebskosten_tag` | Weltdaten (Felder), Wirtschaft (Zahlen, `skala`) |
| Investitionen und Netzstile | Regionen, Häfen, Schiffsklassen | Weltdaten |
| Reederei-Identität | Häfen für die Wahl des Heimathafens | Weltdaten |
| Fortschritt (Alpha) | Regionen, Häfen, Schiffsklassen | Weltdaten |
| Brennpunkte und Maßnahmen | `kapazitaet` je Klasse | Weltdaten |
| Karte und Netzdarstellung | Nur Darstellungsdaten und Namen | Weltdaten |
| Jedes System mit Kennungen im Zustand oder in Kommandos | `hat_kennung(art, id)`; es prüft seine Kennungen selbst (Edge Cases) | Weltdaten (Abfrage), Fachsystem (Prüfung) |

Das Format und der Ladeweg sind Gegenstand einer eigenen ADR.

## Formulas

Alle Zahlen sind vorläufig. Die Regeldaten sind Ganzzahlen und gehören zu Klasse A des Simulationskerns. Die Prüfformeln laufen nur beim Bauen der Daten, nie auf dem Gerät des Spielers, und ändern keinen Zustand. `sm_je_dp`, `toleranz_pm`, `segmente`, `sehne_min`, `hafen_freiraum` und `knick_max` sind Konstanten des Bauwerkzeugs; eine Änderung an ihnen verlangt für sich keine neue Regeldaten-Version. Die Reisedauer gehört Schiffe und Reisen und wird hier nur für eine Plausibilitätsprüfung angenommen.

### Kartenlänge

The kartenlaenge formula is defined as:

`kartenlaenge = rundung(100 · Σ_Bögen Σ_{i=0..segmente−1} |Q(t_{i+1}) − Q(t_i)|)` mit `Q(t) = (1−t)²·A + 2(1−t)t·K + t²·B` und `t_i = i/segmente`

**Variables:**

| Variable | Type | Range | Source | Description |
| ---- | ---- | ---- | ---- | ---- |
| A, B | Punkt (int, dp) | x 0 bis 390, y 0 bis 844 | data file | Anfang und Ende eines Bogens: Hafenlage oder Verbindungspunkt; außerhalb bricht der Build ab |
| K | Punkt (int, dp) | x −250 bis 650, y −200 bis 1100 | data file | Kontrollpunkt des Bogens, darf außerhalb des Bildes liegen |
| segmente | int | 64 | constant | Teilstücke je Bogen |
| sehne_min | int | 40 | constant | Kleinster erlaubter Abstand der beiden Häfen in dp |
| hafen_freiraum | int | 14 | constant | Umkreis um einen Hafen in dp, in dem die Landprüfung entfällt |
| knick_max | int | 5 | constant | Größte Richtungsabweichung in Grad am Verbindungspunkt zweier Bögen |
| rundung | Funktion | — | constant | Nächste Ganzzahl, x,5 aufwärts: `floor(x + 0,5)` |
| kartenlaenge | int | 4000 bis 200000 | calculated | Länge in 0,01 dp, Summe über einen oder zwei Bögen |

**Output Range:** 4000 bis 200000. Die Länge ist nie kleiner als die Sehne. Liegt K auf der Strecke oder auf einem Endpunkt, ist der Bogen gerade. Liegt K in Verlängerung der Strecke hinter einem Endpunkt, läuft die Kurve über und zurück; das Werkzeug warnt. Fließkomma ist hier zulässig, weil nur das Werkzeug rechnet: IEEE-754-Double, nur `+ − × /` und `sqrt`, feste Summationsreihenfolge, einmaliges Runden auf Ganzzahl. Wegen `distanz` ≤ 1000 ist bei `toleranz_pm` 150 ab einer Länge von 117648 kein gültiger Wert mehr möglich; solche Längen scheitern am Toleranzband.

**Example:** Hamburg (192, 102), Rotterdam (175, 160), K = (160, 120): Länge 67,1 dp, also `kartenlaenge` = 6710.

### Toleranzband

The distanz_band formula is defined as:

`(1000 − toleranz_pm) · sm_je_dp · kartenlaenge ≤ 100000 · distanz ≤ (1000 + toleranz_pm) · sm_je_dp · kartenlaenge`

**Variables:**

| Variable | Type | Range | Source | Description |
| ---- | ---- | ---- | ---- | ---- |
| distanz | int (sm) | 30 bis 1000 | data file | Distanz des Paars |
| sm_je_dp | int | 1 | constant | Globaler Maßstab; die Reisezeit steuert die Geschwindigkeit, nicht der Maßstab |
| toleranz_pm | int | 0 bis 300 | constant | Erlaubte Abweichung in Promille, Vorschlag 150 |
| kartenlaenge | int | 4000 bis 200000 | calculated | Ergebnis der Formel kartenlaenge |

**Output Range:** wahr oder falsch; falsch bricht den Build ab. Eine Strecke sieht garantiert länger aus als eine andere, wenn ihre Distanz mehr als `(1000 + toleranz_pm) / (1000 − toleranz_pm)`-mal so groß ist; bei 150 Promille ist das das 1,35-Fache, bei 100 Promille das 1,22-Fache, bei 200 Promille das 1,5-Fache.

**Example:** Dakar–Durban mit `kartenlaenge` 33670: Das Band reicht von 287 bis 387 `sm`, 335 ist zulässig.

### Dreiecksregel

The dreiecksregel formula is defined as:

`distanz(a, c) ≤ distanz(a, b) + distanz(b, c)` für alle paarweise verschiedenen Häfen a, b, c

**Variables:**

| Variable | Type | Range | Source | Description |
| ---- | ---- | ---- | ---- | ---- |
| distanz(x, y) | int (sm) | 30 bis 1000 | data file | Zeile des Paars (min, max) |
| a, b, c | int | Kennungen der Häfen | data file | Drei verschiedene Häfen |

**Output Range:** wahr oder falsch; falsch bricht den Build ab. Gleichheit ist erlaubt. Bei 12 Häfen sind es 660 Prüfungen (66 Paare mal 10 Zwischenhäfen), die Summe bleibt höchstens 2000.

**Example:** Rotterdam–Dakar 185 und Dakar–Santos 220 ergeben 405, also darf Rotterdam–Santos höchstens 405 `sm` lang sein.

### Startwert einer Distanz

The distanz_start formula is defined as:

`distanz_start = rund_div(sm_je_dp · kartenlaenge, 100)`, danach von Hand auf 5 gerundet und, wo nötig, nach der Dreiecksregel gesenkt

**Variables:**

| Variable | Type | Range | Source | Description |
| ---- | ---- | ---- | ---- | ---- |
| sm_je_dp | int | 1 | constant | Globaler Maßstab |
| kartenlaenge | int | 4000 bis 200000 | calculated | Ergebnis der Formel kartenlaenge |
| distanz_start | int (sm) | 30 bis 1000 | calculated | Vorbelegung vor der Handarbeit |

**Output Range:** Ab `toleranz_pm` 13 liegt der berechnete Wert im Toleranzband. Von Hand darf abgewichen werden für die Dreiecksregel, für lesbare Zahlen und für die Spielbalance, immer innerhalb des Bands; auch das Runden auf 5 und das Senken nach der Dreiecksregel müssen im Band bleiben, sonst scheitert der Build.

**Example:**

| Paar | Kartenlänge (dp) | `distanz` | Band |
| ---- | ---- | ---- | ---- |
| Hamburg–Rotterdam | 67,1 | 65 | 58 bis 77 |
| New York–Savannah | 72,7 | 75 | 62 bis 83 |
| Santos–Buenos Aires | 101,1 | 100 | 86 bis 116 |
| Rotterdam–New York | 112,4 | 110 | 96 bis 129 |
| Sydney–Perth | 116,5 | 115 | 100 bis 133 |
| Singapur–Schanghai | 152,5 | 150 | 130 bis 175 |
| Durban–Singapur | 157,5 | 155 | 134 bis 181 |
| Rotterdam–Dakar | 186,8 | 185 | 159 bis 214 |
| Dakar–Santos | 218,9 | 220 | 187 bis 251 |
| Singapur–Perth | 241,8 | 240 | 206 bis 278 |
| Dakar–Durban | 336,7 | 335 | 287 bis 387 |

### Wertebereiche

| Feld | Erlaubt | Vorläufiger Wert | Quelle |
| ---- | ---- | ---- | ---- |
| `distanz` | 30 bis 1000 `sm` | im MVP 65 bis 855 (Karte freigegeben 2026-12-14) | Formel `distanz_start` |
| `kapazitaet` | 20 bis 2000 TEU | Küstenfrachter 120, Hochseefrachter 300 | Schätzung, Schiffe und Reisen prüft |
| `geschwindigkeit` | 300 bis 3000 (`skala` 100) | Küstenfrachter 1200, Hochseefrachter 1800 | Schätzung, Schiffe und Reisen prüft |
| `start_kais` | 1 bis 4 | 1 in allen Häfen | Prototyp mit einem Kai als Engpass; die Obergrenze besitzt Investitionen und Netzstile |
| `kaufpreis`, `betriebskosten_tag` | legt Wirtschaft und Abrechnung fest | K 7 200 000 / 800 000, H 24 000 000 / 2 600 000 (roh, `skala_geld` 100) | GDD Wirtschaft und Abrechnung |

**Plausibilität, nur als Annahme:** Mit 1 `sm` je Knoten und Stunde dauert die kürzeste Strecke (65 `sm`) 5,4 Stunden mit dem Küstenfrachter und 3,6 mit dem Hochseefrachter, die längste (855 `sm`) 71,3 und 47,5 Stunden. Sollen kurze Strecken schneller sein, setzt Schiffe und Reisen einen Zeitfaktor.

**Probelauf vom 2026-11-08** auf der Beispielkarte, kein endgültiger Stand: Von den 66 Paaren sind 10 gerade über Wasser möglich, 47 mit einem Bogen und 9 nur mit zwei Bögen. Bei 2 Paaren (Savannah–Schanghai, Rotterdam–Singapur) deckelt die Dreiecksregel die Distanz, und selbst der kürzeste einzelne Bogen verfehlt das Band; auch sie brauchen zwei Bögen, ob das genügt, bestätigt erst der Lauf des Bauwerkzeugs. Die Bogenführung im Einzelnen legt die Arbeit an der Karte fest.

## Edge Cases

**Beim Bauen der Daten**

- **If eine Distanz außerhalb des Toleranzbands liegt**: Der Build bricht ab und nennt Paar, Kartenlänge und erlaubten Bereich. Das gilt auch, wenn nur die Darstellungsdaten geändert wurden; die Regeldaten-Version bleibt dann gleich.
- **If die Dreiecksregel verletzt ist**: Der Build bricht ab und nennt die drei Häfen und beide Summen.
- **If sich Toleranzband und Dreiecksregel für ein Paar nicht gemeinsam erfüllen lassen**: Der Build bricht an der jeweils verletzten Regel ab, denn das Werkzeug prüft nur die gesetzten Werte. Der Bogen oder die Hafenlage wird neu gesetzt; eine Ausnahme von einer der Regeln gibt es nicht.
- **If ein Bogen über Land führt**: Der Build bricht ab und nennt das Paar. Für die Prüfung wird jeder Umriss in `segmente` Strecken je Kurvenstück zerlegt. Jedes Teilstück des Bogens wird an den Kreisen mit `hafen_freiraum` um die beiden Häfen des Paars abgeschnitten, weil Häfen an der Küste liegen; ein Teilstück ganz im Kreis entfällt. Der Rest verstößt, wenn er eine Kante des Umrisses schneidet oder berührt oder ganz im Umriss liegt. So fällt auch ein Bogen zwischen zwei Häfen derselben Landmasse auf, der den Kreis schon im Land verlässt und die Küste nie schneidet. Die Karte soll an keiner Stelle falsch wirken (Entscheidung des Nutzers).
- **If ein Umriss nicht geschlossen ist oder sich selbst schneidet**: Der Build bricht ab und nennt die Landmasse.
- **If zwei Bögen mit einem Knick über `knick_max` aneinanderstoßen oder ein Kontrollpunkt auf dem Verbindungspunkt liegt**: Der Build bricht ab und nennt Paar und Winkel.
- **If auch zwei Bögen nicht übers Wasser kommen**: Der Build bricht ab; Hafenlage oder Küste werden angepasst. Drei Bögen sind nicht erlaubt.
- **If zwei Häfen näher als `sehne_min` beieinanderliegen**: Der Build bricht ab. Ringe und Namen hätten sonst keinen Platz.
- **If ein Kontrollpunkt in Verlängerung der Strecke hinter einem Hafen liegt**: Der Build läuft weiter und warnt, weil die Kurve über den Hafen hinaus und zurück verliefe.
- **If ein `name_key` in der Texttabelle fehlt oder nicht dem Muster aus Regel 7 folgt**: Der Build bricht ab.
- **If eine Hafenlage oder ein Verbindungspunkt außerhalb des Referenzraums liegt**: Der Build bricht ab und nennt den Punkt.

**Beim Laden**

- **If die Regeldaten ungültig sind (Regel 13)**: Das Spiel startet nicht und zeigt „Spieldaten beschädigt. Dein Spielstand ist unberührt. Hilft neu laden nicht, behebt es ein Update.“ Beide Spielstandplätze bleiben bytegleich, Art des Verstoßes und Kennung stehen im Protokoll. Der Fall entsteht nur durch einen fehlerhaften Build oder einen beschädigten Cache, weil die Regeldaten mit dem Build ausgeliefert werden. Toleranzband und Dreiecksregel werden beim Laden nicht wiederholt; den Abdruck erhalten nur Daten, die der Build geprüft hat.
- **If eine Tabelle leer ist, eine Region keinen Hafen hat, eine Distanzzeile fehlt oder doppelt ist oder `hafen_a` ≥ `hafen_b` gilt**: Die Regeldaten sind ungültig, wie im vorigen Fall.
- **If ein Wert außerhalb seines Bereichs liegt, etwa `geschwindigkeit` 0 oder `start_kais` 0**: Die Regeldaten sind ungültig. Es gibt keine Klemme auf den nächsten erlaubten Wert, weil sie auf jedem Gerät still anders rechnen könnte.
- **If die Darstellungsdaten fehlen oder fehlerhaft sind**: Die Simulation läuft weiter, weil sie nur die Regeldaten liest. Die Karte zeichnet betroffene Strecken als gerade Linie zwischen den Häfen, und das Protokoll erhält einen Eintrag. Fehlt die Lage eines Hafens, erscheint er nicht auf der Karte, bleibt aber in Listen wählbar. Fehlerhaft heißt: Feld fehlt, falscher Typ, außerhalb des Bereichs oder mehr als zwei Bögen. Der Leser liefert dann eine leere Bogenliste, das bedeutet Gerade, und führt das Paar in `darstellungsfehler`.
- **If zur Laufzeit ein Text fehlt, etwa durch einen beschädigten Cache**: Der Build sichert die Texte, ihr Inhalt zählt aber nicht zum Fingerabdruck. Die Anzeige nennt dann Art und Kennung wie „Hafen 3“ und schreibt einen Protokolleintrag; ein roher Schlüssel erscheint nicht.

**Spielstände und neue Versionen**

- **If der Zustand eines Fachsystems auf eine Kennung verweist, die es nicht mehr gibt**: Jedes Fachsystem, das Kennungen unter seinem Spielstand-Schlüssel hält, prüft sie beim Laden über `hat_kennung`. Der Kern kennt keine Häfen und kann das nicht. Ohne Migration meldet das Fachsystem eine gescheiterte Migration, und es gilt der Fall „Migration gescheitert“ des Simulationskerns: Der Spielstand bleibt unverändert, die Fehlermeldung bietet den Export an. Einträge werden deshalb nur zusammen mit einer Migration entfernt.
- **If ein Kommando in Log oder Journal auf eine Kennung verweist, die es nicht mehr gibt**: Das Fachsystem, das das Kommando ausführt, behandelt es als ungültig, und es gilt die Regel des Simulationskerns für andere Regeldaten: Das Kommando wird verworfen, der Fehlerzähler bleibt unverändert, sein Eingriff lautet „nicht ermittelt (Regeländerung)“. Das Laden scheitert daran nicht.
- **If eine neue Regeldaten-Version Häfen, Regionen oder Klassen ergänzt**: Bestehende Kennungen bleiben gültig, die neuen Einträge sind sofort lesbar. Ob sie erschlossen sind, entscheidet Investitionen und Netzstile.
- **If eine neue Version eine Distanz ändert, während ein Schiff auf dieser Strecke fährt**: Weltdaten liefern ab dem Laden nur den neuen Wert. Die laufende Reise behält ihre geplante Ankunft; der neue Wert gilt ab der nächsten Reise (Schiffe und Reisen, Edge Case „beim Laden andere Regeldaten“).

**Regelgrenzen**

- **If der Umweg über einen Zwischenhafen genau so lang ist wie die Direktfahrt**: Das ist erlaubt. Welche Fahrt gewählt wird, entscheidet Liniennetz und Takt.
- **If ein Hafenpaar über den Pazifik näher wäre**: Die Karte kennt keinen Weg über den Rand. Die Strecke führt über Atlantik oder Indik und ist entsprechend lang (Entscheidung des Nutzers zur Kartenmitte).
- **If die Werte für Kaufpreis oder Betriebskosten noch nicht festgelegt sind**: Das GDD Wirtschaft und Abrechnung muss sie vor dem ersten Build mit Schiffsklassen liefern; leere Felder machen die Regeldaten ungültig.
- **If Stufe 1 auf 25 Häfen wächst**: Es sind 300 Distanzen und 6900 Prüfungen der Dreiecksregel. Beides läuft nur beim Bauen und belastet das Gerät nicht.

## Dependencies

Weltdaten hängen von keinem anderen System ab. Alle lesenden GDDs sind Approved; ihre Schnittstellen sind dort festgelegt. Jedes dieser GDDs muss Weltdaten als Abhängigkeit nennen.

| System | Richtung | Art | Schnittstelle | Status im Index |
| ---- | ---- | ---- | ---- | ---- |
| Simulationskern | Vertrag, keine Code-Abhängigkeit | hart | Regeldaten sind Teil seines Regeldaten-Bündels; er versioniert sie, liest den Inhalt aber nicht | keine Kante nötig, siehe Simulationskern |
| Liniennetz und Takt | liest Weltdaten | hart | Häfen, Distanzen | vorhanden |
| Fracht und Nachfrage | liest Weltdaten | hart | Häfen, Regionen | vorhanden |
| Schiffe und Reisen | liest Weltdaten | hart | Distanzen, `kapazitaet`, `geschwindigkeit` | vorhanden |
| Engpass und Grundsätze | liest Weltdaten | hart | `start_kais` | vorhanden |
| Wirtschaft und Abrechnung | liest Weltdaten, liefert die Zahlen | hart | `kaufpreis`, `betriebskosten_tag` und deren `skala` | vorhanden |
| Investitionen und Netzstile | liest Weltdaten | hart | Regionen, Häfen, Schiffsklassen, `kaufpreis` | Approved |
| Karte und Netzdarstellung | liest Weltdaten | hart | Darstellungsdaten, Namen | vorhanden |
| Reederei-Identität | liest Weltdaten | weich | Häfen für den Heimathafen | vorhanden |
| Fortschritt (Alpha) | liest Weltdaten | weich | Regionen, Häfen, Schiffsklassen | vorhanden |
| Brennpunkte und Maßnahmen | liest Weltdaten | weich | `kapazitaet` je Klasse (Frachtberg-Schwelle, Füllung) | vorhanden (Nachzug 2026-11-13) |
| Ereignisse (klein) | liest Weltdaten | hart | Häfen | Approved (Nachzug 2026-11-16) |
| KI-Reederei | liest Weltdaten | hart | Regionen, Häfen, Distanzen (Hub, `ki_klasse`), `kaufpreis`, `betriebskosten_tag`, `kapazitaet` | Approved (Nachzug 2026-11-16) |
| Nachweis | liest Weltdaten | hart | `betriebskosten_tag` je Klasse für `basis_boden` (Formel `basis`) | Approved (Nachzug 2026-11-21) |
| Spielstand | prüft vor dem Laden über den Lader der Weltdaten | hart für das Laden, nicht für den Export | Ergebnis der Regeldaten-Prüfung vor dem Laden; bei ungültigen Regeldaten bleibt der Export der Plätze erreichbar (UI Requirements, Edge Cases) | Approved |

Außerdem gilt: Die Art Bible (Küsten, Hafenzeichen, Namensregeln) setzt die Grenzen der Darstellungsdaten. Die Weltkarte hat das Konzept geändert: Regionen statt Ozeane, 12 Häfen im MVP.

## Tuning Knobs

Regeldaten-Werte brauchen bei jeder Änderung eine neue Regeldaten-Version (Regel 14), Werkzeug-Konstanten nicht. `systems-designer` nicht konsultiert — Lean-Modus, die Knobs machen einander nicht wirkungslos.

| Knob | Startwert | Sicherer Bereich | Zu hoch | Zu niedrig | Art |
| ---- | ---- | ---- | ---- | ---- | ---- |
| `distanz` je Paar | 65 bis 855 `sm` | innerhalb des Bands | Fahrten über mehrere Tage, wenig Ereignisse je Besuch | Zu viele Ankünfte, Besuche werden hektisch | Regeldaten |
| `geschwindigkeit` Küstenfrachter | 1200 | 800 bis 1600 | Klassen werden gleich | Lange Strecken wirken endlos | Regeldaten |
| `geschwindigkeit` Hochseefrachter | 1800 | 1400 bis 2400 | Kurze Strecken verlieren Gewicht | Kein Vorteil zum Küstenfrachter | Regeldaten |
| `kapazitaet` Küstenfrachter | 120 TEU | 50 bis 250 | Fracht wartet nie | Frachtberge schon zu Beginn | Regeldaten |
| `kapazitaet` Hochseefrachter | 300 TEU | 150 bis 500 | Eine Linie reicht für alles | Kein Grund zum Aufrüsten | Regeldaten |
| `start_kais` | 1 | 1 bis 2 | Kein früher Engpass | unter 1 ungültig | Regeldaten |
| `kaufpreis`, `betriebskosten_tag` | K 7 200 000 / 800 000, H 24 000 000 / 2 600 000 | legt Wirtschaft und Abrechnung fest | siehe dort | siehe dort | Regeldaten |
| `toleranz_pm` | 150 | 50 bis 250 | Karte und Distanz laufen auseinander | Dreiecksregel oft nicht erfüllbar | Werkzeug |
| `segmente` | 64 | 32 bis 128 | Nur längere Bauzeit | Längen werden ungenau | Werkzeug |
| `sehne_min` | 40 dp | 30 bis 60 | Weniger Freiheit bei der Hafenlage | Ringe und Namen überlappen | Werkzeug |
| `hafen_freiraum` | 14 dp | 8 bis 20 | Bögen dürfen sichtbar über Land starten | Häfen an der Küste lassen sich kaum anfahren | Werkzeug |
| `knick_max` | 5 Grad | 2 bis 15 | Sichtbarer Knick, verwechselbar mit der Nachweis-Kerbe | Auf ganzen dp kaum noch zu setzen | Werkzeug |
| `sm_je_dp` | 1 | nur 1 | Alle Distanzen wären neu zu setzen | wie zu hoch | Werkzeug |

Zusammenhänge: `distanz` und `geschwindigkeit` wirken gemeinsam auf die Reisedauer aus Schiffe und Reisen. `toleranz_pm` begrenzt, wie weit `distanz` bewegt werden kann. Alle Werte sind vorläufig, bis ein Testlauf mit der Kernschleife vorliegt.

## Visual/Audio Requirements

Weltdaten zeigen nichts und spielen nichts ab; sie liefern die Grundlage der Karte. Gezeichnet wird in Karte und Netzdarstellung. Küstenlinien, Hafenzeichen und Hafennamen folgen der Art Bible (Abschnitt 3, „Umgebung“, „Formale Unterscheidung der Netzzeichen“, „Beschriftung und Freiraum“; Abschnitt 4, Primärpalette). Es gibt keine Hafen- oder Stadtansichten. Die Darstellungsdaten gelten im Referenzraum 390 × 844 dp. Eigene Assets entstehen hier nur als Küstenlinien, und deren Form gehört zur Arbeit an der Karte.

## Game Feel

Weltdaten haben kein eigenes Spielgefühl. Sie beeinflussen es an zwei Stellen:

- **Lesbarkeit der Karte:** Eine Strecke, deren Distanz mehr als das 1,35-Fache einer anderen beträgt, sieht immer länger aus (Toleranzband, Regel 12).
- **Start:** Die Prüfung der Regeldaten zählt zur Startzeit. Das Budget legt die ADR zum Datenformat fest.

## UI Requirements

Weltdaten besitzen keine Oberfläche. Namen erscheinen über `name_key` in Karte und Listen der lesenden Systeme. Das System liefert eine Meldung; Lade- und Speichermeldungen erreichen den Bildschirm wie beim Simulationskern über den Spielstand. Text und Layout sind vorläufig und gehören in die UX-Spezifikation.

| Meldung | Zustand | Inhalt | Aktion |
| ---- | ---- | ---- | ---- |
| Spieldaten beschädigt | Laden | „Spieldaten beschädigt. Dein Spielstand ist unberührt. Hilft neu laden nicht, behebt es ein Update.“ Beide Spielstandplätze bleiben unberührt | Neu laden; Spielstand exportieren |

## Cross-References

Alle genannten GDDs existieren und sind Approved.

| Dieses GDD | Bezieht sich auf | Inhalt | Status |
| ---- | ---- | ---- | ---- |
| Regeln 1 und 14, Interactions | `design/gdd/simulationskern.md` | Klasse A, Regeldaten-Version, neue Version gilt für die ganze Abwesenheit | vorhanden |
| Regeln 5 und 6, `distanz_start` | `design/gdd/simulationskern.md` | Ganzzahlen, geordnete Durchläufe, `rund_div` | vorhanden |
| Edge Cases, Spielstände und neue Versionen | `design/gdd/simulationskern.md` | Gescheiterte Migration lässt den Spielstand unberührt | vorhanden |
| Overview, Inhalt des MVP | `design/gdd/game-concept.md` | Weltkarte mit Regionen statt Ozeanen | vorhanden |
| Darstellungsdaten | `design/art/art-bible.md` | Küsten, Hafenzeichen, Beschriftung und Freiraum | vorhanden |
| Abhängigkeiten | `design/gdd/systems-index.md` | Kanten zu den lesenden Systemen | vorhanden |
| Edge Cases, entfernte Kennung | `design/gdd/simulationskern.md` | „Migration gescheitert“ für Zustände, Regel für andere Regeldaten für Kommandos | vorhanden |
| Edge Cases, entfernte Kennung | Liniennetz und Takt, Fracht und Nachfrage, Schiffe und Reisen, Investitionen und Netzstile, Reederei-Identität | Jedes prüft seine Kennungen beim Laden und beim Ausführen von Kommandos | offen |
| Regel 10, Wertebereiche | Wirtschaft und Abrechnung | Werte, `skala` und Bereiche von `kaufpreis` und `betriebskosten_tag` | vorhanden (Wirtschaft und Abrechnung, Tuning Knobs, Approved) |
| UI Requirements, Meldung | Spielstand | Export der Plätze, auch ohne gültige Regeldaten | offen |
| Regel 15, `start_kais` | Investitionen und Netzstile | Erschließung der Regionen, Obergrenze der Kais | vorhanden (Approved): Erschließung je Besitzer und Region, Heimatregion offen ab Start; `kais_max` 4 gehört Investitionen und Netzstile (Regeln 10, 13, 15) |
| Plausibilität, Edge Case laufende Reise | Schiffe und Reisen | Reisedauer-Formel, Zeitfaktor, Umgang mit geänderter Distanz (Edge Case „beim Laden andere Regeldaten“) | vorhanden |
| `start_kais` | Engpass und Grundsätze | Ausgangswert der Kaikapazität | vorhanden (Approved) |
| Regel 8, Edge Case gleicher Umweg | Liniennetz und Takt | Häfen, Distanzen, Fahrtwahl | offen |
| Interactions | Fracht und Nachfrage | Nachfragewerte je Kennung (Startwerte `aufkommen` und `anziehung` in der Regeldatei von Fracht und Nachfrage) | vorhanden |
| Regel 11, Edge Cases Darstellung | Karte und Netzdarstellung | Zeichnen, Ersatzlinie, Screenshot-Abnahme | offen |
| Interactions | Reederei-Identität | Häfen für den Heimathafen | vorhanden (Reederei-Identität Regel 6, Approved; Nachzug 2026-11-21) |
| Interactions | Fortschritt | Regionen, Häfen, Schiffsklassen | offen |

## Acceptance Criteria

Kriterien von `qa-lead`, anschließend um die Entscheidungen des Nutzers ergänzt. Fixtures liegen in `tests/fixtures/weltdaten/`: `M` (`welt_mini.gd`) ist ein kleiner Katalog als konstante Daten, der in den Lader injiziert wird und kein Dateisystem braucht: 2 Regionen (Häfen 1 und 2 in Region 1, Häfen 3 und 4 in Region 2), Häfen 1 bis 4 auf den Ecken (100,100), (160,100), (100,180), (160,180), gerade Bögen, Distanzen 60, 80 und 100, 2 Klassen mit Platzhaltern für Geld. `K` ist eine rechteckige Landmasse von (100,100) bis (200,500) mit den Häfen 1 (100,200) und 2 (100,400) am Ufer sowie 3 (50,300) und 4 (250,300) im Wasser. `D` hat die Häfen (100,100), (100,285) und (100,505) mit geraden Bögen. `U` hat die Häfen 1 (100,100), 2 (100,240) und 3 (100,170), den Bogen 1–2 mit Kontrollpunkt (230,170), also Länge 19957 und Band 170 bis 229, und `distanz` 70 auf den Paaren 1–3 und 2–3. `toleranz_pm`, `sehne_min`, `hafen_freiraum` und die Bereiche sind benannte Schwellen derselben Fixtures.

`SZ_M` ist das Standardszenario `SZ` des Simulationskerns (Seed, Fake-Uhr, Log) mit den Regeldaten `R1_M`, die `R1` um `M` als Weltdaten ergänzen, und zwei weiteren Testsystemen: `leser_test` legt bei jedem Ereignis den aktuellen Wert von d(1,2) in seinen Zustand, `kennung_test` hält Hafen 4 in seinem Zustand. `R2d` ist `R1_M` mit d(1,2) 65 statt 60, `R2h` ergänzt Hafen 5 in Region 1 mit vier Distanzen, `R2o` entfernt Hafen 4 mit seinen drei Distanzen. Alle liegen in `tests/fixtures/weltdaten/`. Die reale Datendatei liest nur die Integration.

### Bauwerkzeug

Der Testpfad folgt aus der ADR zum Datenformat, weil Sprache und Ort des Werkzeugs dort entschieden werden.

- **AC-01** (Kartenlänge) **GIVEN** A (192, 102), K (160, 120), B (175, 160), **WHEN** die Länge berechnet wird, **THEN** ist `kartenlaenge` 6710; mit K = A ist der Bogen gerade, und es ergibt sich die Sehne 6044.
- **AC-02** (Regel 12, Toleranzband) **GIVEN** `M`, Paar 1–4, Länge 10000, `toleranz_pm` 150, **WHEN** `distanz` 84, 85, 115 oder 116 gesetzt wird, **THEN** bestehen 85 und 115, und 84 und 116 brechen den Build mit Paar, Länge und Bereich ab; das gilt auch bei reiner Darstellungsänderung, und die Version bleibt dann gleich.
- **AC-03** (Regel 9, Dreiecksregel) **GIVEN** `D`, d(1,2) = 185 und d(2,3) = 220, **WHEN** d(1,3) 405 oder 406 gesetzt wird, **THEN** besteht 405, und 406 bricht den Build mit den drei Häfen und beiden Summen ab. Beide Werte liegen im Band. Die Werkzeug-Ausgabe `dreiecke_geprueft` nennt die Zahl der Prüfungen: 660 bei einem erzeugten Katalog mit 12 Häfen, 6900 bei 25.
- **AC-04** (Startwert) **GIVEN** Längen 6710 und 11650, **WHEN** `distanz_start` berechnet wird, **THEN** ergeben sich 67 und 117, jeweils im Toleranzband.
- **AC-05** (Keine Ausnahme) **GIVEN** `U`, also Band 170 bis 229 und Umwegsumme 140, **WHEN** jeder ganzzahlige Wert von 140 bis 229 gesetzt und der Build einmal mit jeder dokumentierten Option des Werkzeugs aufgerufen wird, **THEN** bricht er jedes Mal ab: 140 bis 169 am Toleranzband, 170 bis 229 an der Dreiecksregel.
- **AC-06** (Land) **GIVEN** `K`, **WHEN** der Bogen 1–2 mit Kontrollpunkt (160,300) oder der gerade Bogen 3–4 gebaut wird, **THEN** bricht der Build mit dem Paar ab; der erste bleibt ganz im Land und schneidet die Küste außerhalb der Kreise nie. **WHEN** der Bogen 1–2 mit Kontrollpunkt (40,300) oder der Bogen 1–3 mit Kontrollpunkt (110,210) gebaut wird, **THEN** läuft der Build weiter; der zweite berührt Land nur innerhalb von `hafen_freiraum`. **WHEN** der Bogen 1–3 mit Kontrollpunkt (130,230) gebaut wird, **THEN** bricht der Build ab.
- **AC-07** (Regel 11) **GIVEN** ein Paar, **WHEN** es drei Bögen oder zwei Bögen über Land hat, **THEN** bricht der Build ab; ein oder zwei Bögen über Wasser bestehen, auch wenn einer gereicht hätte.
- **AC-30** (Regel 11, Knick) **GIVEN** zwei Bögen mit Verbindungspunkt (200,200) und erstem Kontrollpunkt (100,200), **WHEN** der zweite Kontrollpunkt (300,200), (300,208) oder (300,210) ist, **THEN** bestehen die ersten beiden, und der dritte bricht den Build mit Paar und Winkel ab.
- **AC-08** (Hafenabstand) **GIVEN** zwei Häfen im Abstand von 39 beziehungsweise 40 dp, **WHEN** gebaut wird, **THEN** bricht der Build ab beziehungsweise läuft weiter.
- **AC-31** (Referenzraum) **GIVEN** ein Hafen auf x = 390 beziehungsweise 391, **WHEN** gebaut wird, **THEN** läuft der Build weiter beziehungsweise bricht ab und nennt den Punkt.
- **AC-09** (Überlauf) **GIVEN** ein Kontrollpunkt in Verlängerung der Strecke hinter einem Hafen, **WHEN** gebaut wird, **THEN** gelingt der Build, und eine Warnung nennt das Paar.
- **AC-10** (Regel 7) **GIVEN** ein `name_key`, der in der Texttabelle fehlt, oder ein fester Text wie „Hamburg“ statt eines Schlüssels, **WHEN** gebaut wird, **THEN** bricht der Build ab.
- **AC-11** (Regel 14) **GIVEN** ein gespeicherter Fingerabdruck zu Version V, **WHEN** ein Regeldaten-Wert geändert wird und V gleich bleibt, **THEN** bricht der Build ab; mit neuer Version besteht er, und bei gleicher Version bestehen auch geänderte Darstellungsdaten, geänderte Texte, Werkzeug-Konstanten und eine andere Reihenfolge in der Datei.
- **AC-12** (Regel 4) **GIVEN** die Liste aller je vergebenen Kennungen mit einer entfernten Kennung, **WHEN** diese neu vergeben wird, **THEN** bricht der Build ab.

### Logik-Einheitstests der Lade-Prüfung

Pfad `tests/unit/weltdaten/`. Ungültig heißt stets: Es entsteht kein Regeldaten-Objekt, und Art des Verstoßes und Kennung werden gemeldet. In AC-14 bis AC-18 trägt jeder verletzte Inhalt über den Fixture-Helfer `mit_abdruck(roh)` einen gültigen Abdruck; sonst bestünde ein Lader, der nur den Abdruck prüft, alle fünf Kriterien. `mit_abdruck` ruft das Verfahren des Laders direkt auf und nicht den Build, denn der Build versieht nur geprüfte Daten mit einem Abdruck. Das Verfahren nimmt deshalb auch ungültigen Inhalt an.

- **AC-13** (Regel 5) **GIVEN** `M` in verwürfelter Reihenfolge, **WHEN** geladen und durchlaufen wird, **THEN** kommen die Kennungen aufsteigend und die Paare als (1,2), (1,3), (1,4), (2,3), (2,4), (3,4).
- **AC-14** (Regel 6) **GIVEN** `distanz` 65.5 beziehungsweise 65.0, **WHEN** geladen wird, **THEN** ist 65.5 ungültig mit der Art `nicht_ganzzahlig` und wird nicht gerundet, und 65.0 ist gültig und wird als Ganzzahl 65 gelesen.
- **AC-15** (Bereiche) **GIVEN** für jedes Zahlenfeld die Grenzen und Grenze ±1, dazu `geschwindigkeit` 0 und `start_kais` 0, **WHEN** geladen wird, **THEN** sind nur Werte im Bereich gültig; außerhalb gilt die Art `bereich`, der Wert wird nie geklemmt, und kein Ersatzwert ist lesbar.
- **AC-16** (Regeln 4 und 13) **GIVEN** eine doppelte Kennung, die Kennung 0 oder ein nicht auflösbarer Verweis, **WHEN** geladen wird, **THEN** sind die Regeldaten ungültig mit der Art `kennung`, `kennung` beziehungsweise `verweis`.
- **AC-17** (Regeln 8 und 13) **GIVEN** eine fehlende oder doppelte Distanzzeile, `hafen_a` ≥ `hafen_b`, eine leere Tabelle oder eine Region ohne Hafen, **WHEN** geladen wird, **THEN** sind die Regeldaten ungültig mit der Art `distanz_tabelle`, `tabelle_leer` beziehungsweise `region_ohne_hafen`.
- **AC-18** (Regel 10) **GIVEN** eine Klasse ohne `kaufpreis`, **WHEN** geladen wird, **THEN** sind die Regeldaten ungültig mit der Art `feld_fehlt`.
- **AC-19** (Regel 2) **GIVEN** ein gültiger Katalog, **WHEN** der Test eine Rückgabe des Lesers ändert und denselben Wert neu liest, **THEN** liefert der Leser den ursprünglichen Wert.
- **AC-20** (Regeln 1 und 15) **GIVEN** das Schema der Regeldaten, **WHEN** seine Felder aufgezählt werden, **THEN** entsprechen sie genau den Zeilen der Art Regeldaten und Kopf aus der Feldtabelle, und es gibt keine Besitz-, Wegpunkt- oder Kartenfelder.
- **AC-21** (Regel 13, Fingerabdruck) **GIVEN** `M` mit gültigem Abdruck, **WHEN** eine Distanz auf einen anderen erlaubten Wert gesetzt wird, ohne den Abdruck anzupassen, **THEN** sind die Regeldaten ungültig mit der Art `abdruck`.

### Integration

Pfad `tests/integration/weltdaten/`.

- **AC-22** (Ungültige Daten) **GIVEN** Regeldaten mit einem Verstoß und zwei gefüllte Spielstandplätze, **WHEN** das Spiel startet, **THEN** startet es nicht, zeigt „Spieldaten beschädigt. Dein Spielstand ist unberührt. Hilft neu laden nicht, behebt es ein Update.“, bietet den Export an, beide Plätze bleiben bytegleich, und das Protokoll enthält Art und Kennung.
- **AC-23** (Regel 14, Darstellung) **GIVEN** `SZ_M`, **WHEN** nur Darstellungsdaten geändert sind und geladen wird, **THEN** bleiben Prüfsumme, Zwischenstände und Regeldaten-Version gleich.
- **AC-24** (Neue Version) **GIVEN** ein Stand aus `SZ_M`, geladen mit `R2d`, **WHEN** nachgeholt wird, **THEN** legt `leser_test` ab der gespeicherten Spielzeit nur noch 65 ab. Die Folgen für Warteschlange und Eingriffe prüft AC-47 des Simulationskerns.
- **AC-25** (Entfernte Kennung im Zustand) **GIVEN** ein Stand aus `SZ_M`, dessen `kennung_test` Hafen 4 hält, geladen mit `R2o` ohne Migration, **WHEN** geladen wird, **THEN** endet das Laden im Fall „Migration gescheitert“ mit Export, und beide Plätze bleiben bytegleich.
- **AC-29** (Entfernte Kennung im Kommando) **GIVEN** ein Journal-Eintrag aus `SZ_M` mit einem Kommando auf Hafen 4, geladen mit `R2o` und einer Migration für den Zustand, **WHEN** nachgeholt wird, **THEN** wird das Kommando verworfen, E bleibt unverändert, und sein Eingriff lautet „nicht ermittelt (Regeländerung)“.
- **AC-26** (Ergänzung) **GIVEN** ein Stand aus `SZ_M`, geladen mit `R2h`, **WHEN** geladen wird, **THEN** liefert `hat_kennung` für die Häfen 1 bis 5 wahr, der Zustand von `kennung_test` ist gültig, und Hafen 5 ist über den Leser lesbar.
- **AC-27** (Darstellung fehlt) **GIVEN** fehlende Darstellungsdaten oder ein fehlerhafter Bogen, **WHEN** das Spiel startet, **THEN** ist die Prüfsumme gleich wie mit Daten, der Leser liefert für das Paar eine leere Bogenliste, das Paar steht in `darstellungsfehler`, und das Protokoll erhält einen Eintrag.
- **AC-28** (Regel 3, MVP-Inhalt) **GIVEN** die reale Datendatei, **WHEN** ihre Einträge gezählt werden, **THEN** sind es 6 Regionen, 12 Häfen, 66 Distanzen und 2 Klassen mit den Kennungen aus „Inhalt des MVP“.

### Nicht als eigenes Kriterium prüfbar

- Regel 2 („schreiben nie“) und das Verbot ungeordneter Container aus Regel 5 prüft ein Architektur-Scan wie im Simulationskern.
- Dass die Karte an keiner Stelle falsch wirkt, prüft eine Screenshot-Abnahme im GDD Karte und Netzdarstellung.
- Wie ein unsichtbarer Hafen, eine laufende Reise und die Fahrtwahl bei gleichem Umweg behandelt werden, prüfen Karte und Netzdarstellung, Schiffe und Reisen sowie Liniennetz und Takt.

## Open Questions

| Frage | Verantwortlich | Ziel |
| ---- | ---- | ---- |
| ~~Datenformat, Ladeweg, Verfahren des Fingerabdrucks, Sprache und Ort des Bauwerkzeugs samt Testpfad~~ | ADR zum Datenformat | Entschieden in ADR-0004 (Proposed, fest mit Accepted): JSON mit Zahlen als Text und eigenem Ganzzahl-Parser; Abdruck SHA-256 je Abschnitt (Regel 14); Bauwerkzeug als headless GDScript unter `tools/weltdaten/`; Testpfad `tests/unit/weltdaten_bau/` |
| ~~Lassen sich 65 und 65.0 im gewählten Format unterscheiden, oder liefert der Lader alle Zahlen als Fließkomma?~~ | Spike, danach ADR | Entschieden in ADR-0004 (Proposed, fest mit Accepted): Jeder Zahlenwert steht als JSON-String und wird ohne Fließkomma gelesen; `65` und `65.0` ergeben 65, `65.5` ergibt `nicht_ganzzahlig` (Regel 6) |
| ~~Werte, `skala` und Bereiche von `kaufpreis` und `betriebskosten_tag`~~ | GDD Wirtschaft und Abrechnung | Erledigt 2026-11-22: Wirtschaft und Abrechnung, Tuning Knobs (`kaufpreis` ≤ 10^12, `betriebskosten_tag` ≤ 10^9; Cross-Review W10) |
| Reichweiten- oder Einsatzregel je Schiffsklasse, Prüfung von `kapazitaet` und `geschwindigkeit` | GDD Schiffe und Reisen | Freigabe des GDD Schiffe und Reisen |
| Endgültige Küsten und Bögen; genügen zwei Bögen für Savannah–Schanghai und Rotterdam–Singapur? | Arbeit an der Karte, Bauwerkzeug | vor dem ersten Build mit Karte |
