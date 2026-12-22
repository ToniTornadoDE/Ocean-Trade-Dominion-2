# Brennpunkte und Maßnahmen

> **Status**: Approved (Re-Review 2026-11-13, vom Nutzer freigegeben; Empfehlungen offen); Nachzug UX-Review 2026-12-09
> **Author**: Nutzer + Agenten
> **Last Updated**: 2026-12-09 (Nachzug UX-Review `design/ux/brennpunkt.md`, BP-OQ-11 (d): Visual/Audio und UI Requirements mit der Reihenfolge der Kopf-Lesezeilen aus UR8 und dem Satz zur Folge im Kopf aus UR9; Entscheidungen des Nutzers 2026-12-09); zuvor 2026-12-08 (UX-Nachzüge K1–K7 und L1 aus `design/ux/brennpunkt.md` sowie IV1/IV2 aus `design/ux/investieren.md`, entschieden vom Nutzer 2026-12-06 bis 2026-12-08); zuvor 2026-12-06 (Folge-Änderungen aus ADR-0001 bis ADR-0008, freigegeben vom Nutzer); zuvor 2026-11-23 (veraltete Vorläufig-Tags bereinigt, Gate-Check Lauf 3); zuvor 2026-11-23 (Cross-Review D5: eigene Nachweis-Grenze für Investitionen); zuvor 2026-11-22 (Warnungen aus dem Cross-Review: I5, A3, A7, S3-a); zuvor 2026-11-22 (Status-Zellen „Designed“ auf Approved; zuvor 2026-11-22 (Statuszeilen Prognose und Nachweis; zuvor Nachzug Zeitraffer, Rückkehr, Logbuch))
> **Last Verified**: 2026-11-13
> **Implements Pillar**: Säule 1 (Läuft von selbst), Säule 3 (Jeder Eingriff zeigt sich), Säule 2 (Tiefe in einfacher Hand)

## Summary

Brennpunkte und Maßnahmen ist der Ort, an dem der Spieler ins laufende Netz eingreift. Das System liest bei jedem Blick bis zu drei Stellen, an denen das eigene Netz klemmt oder Schiffe verschwendet (Engpass, Frachtberg, Linie aus dem Takt, leere Linie), und bietet an jeder höchstens drei konkrete Maßnahmen mit Prognose an: einen anderen Takt, eine andere Schiffszahl oder einen anderen Grundsatz. Jede Maßnahme ist genau ein Spielerkommando mit eigener Eingriffs-ID, damit Prognose und Nachweis zeigen können, was sie bewirkt (Säulen 1 und 3).

> **Quick reference** — Layer: `Feature` · Priority: `MVP` · Key deps: `Simulationskern, Liniennetz und Takt, Engpass und Grundsätze, Schiffe und Reisen, Fracht und Nachfrage`

## Overview

Brennpunkte und Maßnahmen ist der Ort, an dem der Spieler ins laufende Netz eingreift. Ein **Brennpunkt** ist eine Stelle im eigenen Netz, an der etwas klemmt: ein Engpass aus Engpass und Grundsätze (Grund Kai oder Umstieg), ein Frachtberg aus Fracht und Nachfrage oder eine Linie, deren Schiffe nicht im Takt fahren, aus Liniennetz und Takt. Das System speichert Brennpunkte nicht. Es liest sie bei jedem Blick aus den Lesesichten dieser Systeme, so wie die Lage einer Linie gelesen wird. Ein Brennpunkt bleibt, bis das Problem gelöst ist, und bietet eine kleine Zahl konkreter Maßnahmen an.

Eine **Maßnahme** ist genau ein Spielerkommando mit eigener Eingriffs-ID, angeboten an einem Brennpunkt (Simulationskern Regeln 11 und 15; Entscheidung des Nutzers, 2026-11-13). Es gibt drei Arten: ein anderer Takt einer Linie (`takt_setzen`), eine andere Schiffszahl einer Linie (`schiffszahl_setzen`) oder ein anderer Grundsatz der Reederei (`grundsatz_setzen`). Vor dem Bestätigen zeigt jede Maßnahme eine Prognose in Stufen. Danach bekommt sie einen eigenen Nachweis aus dem Kontrollverlauf, der genau dieses Kommando weglässt (Kern Regeln 17 bis 19). Ein Grundsatz-Wechsel ist damit eine Maßnahme wie jede andere. Kaikauf, neue Schiffe und neue Linien sind keine Maßnahmen, sondern Investitionen; ein Brennpunkt kann nur auf sie verweisen. Spieler und KI-Reederei nutzen dieselben Kommandos.

Der Spieler erlebt dabei Abwägen mit der Hand am Hebel. Er tippt einen Brennpunkt an, die Karte tritt zurück, und er vergleicht zwei oder drei Hebel mit ihrer Prognose, bevor er einen bestätigt (Art Bible, Brennpunkt mit Prognose). Ohne dieses System gäbe es keinen Ort, an dem Säule 1 spielbar wird („Ein Engpass wird nur durch eine Regeländerung gelöst“), und keinen Eingriff, den Prognose und Nachweis lesbar machen (Säule 3).

## Detailed Design

### Core Rules

`game-designer` nicht konsultiert — Lean-Modus. Vor der Produktion von Hand prüfen.

**Maßnahme**

1. Eine **Maßnahme** ist ein Spielerkommando einer der drei Arten `takt_setzen` (Liniennetz und Takt), `schiffszahl_setzen` (Schiffe und Reisen) oder `grundsatz_setzen` (Engpass und Grundsätze). Jede Maßnahme trägt genau eine eigene Eingriffs-ID, die der Kern in `kommando_senden` vormerkt, wenn das Kommando dort die Prüfung besteht, und mit der Bestätigung vergibt; `kommando_pruefen` vergibt keine (Simulationskern Regeln 11 und 15; Entscheidung des Nutzers, 2026-11-13). Das gilt unabhängig davon, wo der Spieler das Kommando gibt: am Brennpunkt, im Grundsätze-Blatt oder im Linien-Panel (Entscheidung des Nutzers). Ein Bündel mehrerer Kommandos unter einer ID gibt es nicht. Der Kern führt keine eigene Markierung: Ein Kommando ist genau dann eine Maßnahme, wenn es eine dieser drei Arten hat, dem Spieler gehört und eine Eingriffs-ID ungleich 0 trägt (Design-Review, 2026-11-13).
2. Kommandos der KI-Reederei sind keine Maßnahmen und tragen die Eingriffs-ID 0. Investitions-Kommandos (`schiff_kaufen`, `linie_kaufen`, `kai_kaufen`, `region_erschliessen`) gehören Investitionen und Netzstile und sind keine Maßnahmen dieses Systems; `linie_kaufen` und `kai_kaufen` tragen eine Eingriffs-ID, die anderen ID 0; `linie_aufloesen` (Kommando von Liniennetz und Takt, ID nach Investitionen und Netzstile) trägt ebenfalls eine Eingriffs-ID (Investitionen und Netzstile Regeln 7 und 8, Nachzug 2026-11-14). Ein Brennpunkt verweist nur auf sie.
3. Prüfung, Wirkung und Ablehnungsgründe einer Maßnahme gehören dem System, das das Kommando besitzt. Dieses System fügt keine eigene Prüfung hinzu und hat keine eigenen Kommandos. Damit es nur Annehmbares anbietet, fragt es den Kern mit `kommando_pruefen(kommando)` ohne Wirkung; die Antwort ist die Prüfung des besitzenden Systems (Lesezugriff; Entscheidung des Nutzers, 2026-11-13). Dieses System sendet nie ein Kommando. Es erzeugt die Maßnahmen als fertige Kommandos (Kandidaten). Bestätigt der Spieler einen Kandidaten, sendet ihn die Entscheidungs-Oberfläche über `KommandoPort`; angenommene Kommandos liest dieses System über die Log-Lesesicht (Regel 11; ADR-0001, Entscheidung 2; ADR-0005).
4. Hat das laufende Fenster schon `eingriffe_nachweis_max` Maßnahmen (Kern, Start 3; Investitionen mit ID zählen nicht mit, sie haben die eigene Grenze `investitionen_nachweis_max`, Kern Regel 18; Entscheidung des Nutzers, 2026-11-22, Cross-Review D5), wirkt jede weitere Maßnahme normal, bekommt aber keinen eigenen Kontrollverlauf; ihr Ergebnis zählt zum Rest „Zusammenspiel/Markt“ (Kern Regel 18). Vor dem Bestätigen steht dann der Hinweis „Ohne eigenen Nachweis“. Das Planen wird nie gesperrt (Säule 4; Entscheidung des Nutzers).

**Brennpunkte**

5. Ein Brennpunkt ist kein gespeicherter Zustand, sondern wird je Besitzer gelesen, wie die Engpassliste und die Lage einer Linie. Es gibt vier Arten (Entscheidung des Nutzers):

| Art | Ort | Liegt vor, wenn | Quelle |
| ---- | ---- | ---- | ---- |
| Engpass | Hafen | der Hafen steht in der Engpassliste des Besitzers (Grund Kai, Umstieg oder beide) | Engpass und Grundsätze, Regeln 13 und 14 |
| Frachtberg | Hafen, Linie | an einem Hafen einer eigenen Linie warten mindestens `frachtberg_teu` TEU, die als Nächstes mit dieser Linie fahren würden (`wartend_hl`, Formulas; ohne Richtung, Entscheidung des Nutzers) | Fracht und Nachfrage, Lesesicht Regel 14 (je Hafen und Ziel, erste Linie des Wegplans) |
| Linie aus dem Takt | Linie | die Lage der eigenen Linie ist `hinkt` oder `unterbesetzt` | Liniennetz und Takt, Lage |
| Leere Linie | Linie | die eigenen Schiffe der Linie in Fahrt sind im Mittel unter `leer_schwelle_pm` gefüllt und an keinem ihrer Häfen gilt `wartend_hl ≥ frachtberg_teu` (Formulas) | Schiffe und Reisen (`ladung_teu`, `kapazitaet`), Fracht und Nachfrage |

6. Ein Ort trägt höchstens einen Brennpunkt je Art. Ist ein Hafen Engpass, entfällt ein Frachtberg am selben Hafen; ist eine Linie aus dem Takt, entfällt „leere Linie“ für dieselbe Linie. Warten Schiffe einer Linie an einem Hafen auf einen Kai, der in der gemeldeten Engpassliste mit Grund Kai steht (Engpass und Grundsätze Regel 15, wartende Schiffe je Linie), entfällt „Linie aus dem Takt“ für sie; ein Stau unter `stau_dauer_s` ist noch kein Engpass und verdeckt nichts, damit kein Befund ohne Brennpunkt bleibt; der Stau erscheint als Engpass, und „+1 Schiff“ würde ihn verschärfen (Entscheidung des Nutzers, 2026-11-13). Der stärkere Befund verdeckt so den schwächeren.
7. **Liste.** Die Lesesicht meldet je Besitzer höchstens `brennpunkt_max` Brennpunkte (3; Entscheidung des Nutzers), zuerst die Engpässe in der Reihenfolge der Engpassliste, dann die anderen nach ihrer Schwere (Formulas), bei Gleichstand nach Art (Frachtberg, Linie aus dem Takt, leere Linie), dann nach der kleineren Hafenkennung und zuletzt nach der kleineren `quelle` der Linie; Arten ohne Hafen ordnen nur nach `quelle`. Ein Frachtberg ist je (Hafen, Linie) ein eigener Brennpunkt: Liegen an einem Hafen zwei Linien über der Schwelle, sind es zwei Brennpunkte (Entscheidung des Nutzers, 2026-11-13). Weitere Brennpunkte zählen nur zur Gesamtzahl; die Oberfläche zeigt „und N weitere“. Engpass und Grundsätze begrenzt die Engpässe schon auf `engpass_max`; `brennpunkt_max` ist nie größer als `engpass_max`.
8. Ein Brennpunkt bleibt in der Liste, solange seine Bedingung gilt. Er verschwindet von selbst, sobald sie nicht mehr gilt, gleich ob durch eine Maßnahme, eine Investition oder den Lauf des Netzes. Er läuft nie ab und kostet nichts, wenn er liegen bleibt (Säule 4).

**Maßnahmen am Brennpunkt**

9. Jeder Brennpunkt bietet höchstens `massnahmen_je_brennpunkt` Maßnahmen (Start 3) aus seinem Katalog, in der Reihenfolge der Tabelle. Angeboten wird nur, was das besitzende System gerade annehmen würde (`kommando_pruefen`, Regel 3); eine Maßnahme, die nur an `zu_wenig_schiffe` scheitert, erscheint gesperrt mit dem Verweis auf den Schiffskauf (Investitionen und Netzstile). Eine gesperrte Maßnahme geht nicht an die Prognose, zählt aber zu `massnahmen_je_brennpunkt`.

| Art | Katalog (Ziel-Linie siehe Regel 10) | Verweis auf Investitionen |
| ---- | ---- | ---- |
| Engpass, Grund Kai | 1. `schiffszahl_setzen` −1, nie unter 1, auf der Linie mit den meisten Schiffen in der Warteschlange; 2. `takt_setzen` eine Stufe länger auf der Linie mit dem kürzesten Takt unter den Linien mit Schiffen in der Warteschlange; 3. `grundsatz_setzen(bei_stau, kurz_laden)`, wenn er nicht gilt | Kai bauen |
| Engpass, Grund Umstieg | 1. `schiffszahl_setzen` +1 auf der Weiterlinie, höchstens bis `schiffe_bedarf`; 2. `takt_setzen` eine Stufe dichter auf der Weiterlinie; 3. `grundsatz_setzen(beim_laden, direkt)`, wenn er nicht gilt | direkte Linie, größere Klasse (Hochseefrachter kaufen) |
| Frachtberg | 1. `schiffszahl_setzen` +1 auf der Linie, höchstens bis `schiffe_bedarf` (Entscheidung des Nutzers); 2. `takt_setzen` eine Stufe dichter auf der Linie | Schiff kaufen |
| Linie aus dem Takt | 1. `schiffszahl_setzen` +1, höchstens bis `schiffe_bedarf`; 2. `takt_setzen` eine Stufe länger (entfällt bei `unterbesetzt`, dort ist der Takt schon der längste) | Schiff kaufen |
| Leere Linie | 1. `schiffszahl_setzen` −1, nie unter 1; 2. `takt_setzen` eine Stufe länger | keiner |

   Am Kai-Grundsatz wird nie angeboten, weil er nur bestimmt, wer wartet (Engpass Regel 13). Ein Engpass mit beiden Gründen nutzt den Katalog seines schwereren Grunds.
10. **Ziel-Linie.** „Weiterlinie“ ist die eigene Linie mit dem größten `wartend_hl` am Hafen (Formulas). Bei Gleichstand gewinnt die kleinere `quelle`; dasselbe gilt für „meiste Schiffe in der Warteschlange“ und „kürzester Takt“. So ist jede Auswahl eindeutig und deterministisch.
11. **Bearbeitet.** Ein Brennpunkt gilt im laufenden Besuch als bearbeitet, wenn in diesem Besuch eine Maßnahme angenommen wurde, die eine Ziel-Linie oder ein Fach seines Katalogs ändert; dazu zählt jede Maßnahme auf diese Linie, auch eine andere als die angebotene (Entscheidung des Nutzers, 2026-11-13). Als passende Maßnahme zählt auch ein angenommener Kauf am Hafen des Brennpunkts: `kai_kaufen` an diesem Hafen oder `linie_kaufen` mit diesem Hafen in der Hafenfolge; beide tragen eine Eingriffs-ID und stehen im Log (Entscheidung des Nutzers, 2026-11-22, Cross-Review S3-a). Das wird aus dem Log des Besuchs gelesen, nicht gespeichert. Ein bearbeiteter Brennpunkt bleibt sichtbar, solange seine Bedingung gilt, und trägt „Maßnahme gesetzt“. Sind alle gemeldeten Brennpunkte bearbeitet oder ohne gültige Maßnahme (Edge Cases; ein Brennpunkt mit nur gesperrten Einträgen zählt dazu), oder gibt es keine, ist der natürliche Stopp des Besuchs erreicht (Konzept, Kernschleife).
12. **Prognose.** Für den geöffneten Brennpunkt reicht dieses System die angebotenen Maßnahmen als fertige Kommandos an die Prognose. Prognose rechnet sie im Fork; dieses System rechnet nichts vorher.
13. **Determinismus.** Keine Zufallsziehungen, keine Ereignisse, kein eigener Zustandsschlüssel; jede Auswahl endet mit Hafenkennung oder `quelle`; Divisionen über `rund_div` (Simulationskern Regeln 7 und 8).
14. **Kosten und Zeitpunkt.** Maßnahmen kosten kein Geld und haben keine Sperrfrist; der Spieler kann sie jederzeit im Zustand Live geben (Entscheidung des Nutzers, 2026-11-13; Säule 4). Ihre Wirkung kostet nur Zeit, etwa die Überführung eines Schiffs oder das Messfenster der Lage.

### States and Transitions

Je Brennpunkt, gelesen, nicht gespeichert:

| Zustand | Bedingung | Übergang |
| ---- | ---- | ---- |
| Keiner | Bedingung nach Regel 5 gilt nicht | → Gemeldet oder Weitere, sobald sie gilt |
| Weitere | Bedingung gilt, Rang über `brennpunkt_max` | → Gemeldet, wenn ein höherer Brennpunkt wegfällt; → Keiner |
| Gemeldet | Bedingung gilt, Rang bis `brennpunkt_max` | → Bearbeitet nach einer passenden Maßnahme im Besuch; → Weitere; → Keiner |
| Bearbeitet | gemeldet und im laufenden Besuch eine passende Maßnahme oder ein passender Kauf angenommen (Regel 11) | → Gemeldet beim nächsten Besuch, wenn die Bedingung noch gilt; → Keiner |

Je Maßnahme im Bottom Sheet:

| Zustand | Bedeutung | Übergang |
| ---- | ---- | ---- |
| Angeboten | gültig, mit Prognose | → Gewählt bei Tipp |
| Gesperrt | scheitert nur an `zu_wenig_schiffe` | keiner; Verweis auf Schiffskauf |
| Gewählt | Prognose sichtbar, Knopf „Maßnahme bestätigen“ | → Wird gesichert beim Bestätigen; → Angeboten bei anderer Wahl |
| Wird gesichert | Kommando geprüft, Journal schreibt (Kern Regel 11) | → Angenommen; → Abgelehnt (`nicht_gesichert`) |
| Angenommen | Kommando im Log mit Eingriffs-ID | Brennpunkt → Bearbeitet |
| Abgelehnt | Grund des besitzenden Systems | → Angeboten oder entfällt nach neuer Lesung |

### Interactions with Other Systems

| System | Liest oder ruft | Bekommt | Besitzer der Schnittstelle |
| ---- | ---- | ---- | ---- |
| Simulationskern | erzeugt die Maßnahmen als fertige Kommandos (Kandidaten) und sendet nie; ruft `kommando_pruefen` (wirkungsfrei); liest über die Log-Lesesicht die angenommenen Spielerkommandos des laufenden Besuchs und die Besuchsgrenze, dazu `eingriffe_nachweis_max` | Eingriffs-ID oder Ablehnungsgrund | Kern (Approved) |
| Engpass und Grundsätze | Engpassliste, Gründe, Lesesicht je Hafen, geltende Grundsätze; gibt `grundsatz_setzen` | Ablehnungsgrund | Engpass |
| Liniennetz und Takt | Lage, `takt_stufe`, `schiffe_bedarf`, Linien je Hafen; gibt `takt_setzen` | Ablehnungsgrund | Liniennetz |
| Schiffe und Reisen | `schiffe_zugeteilt`, Schiffe in Fahrt mit `ladung_teu`, Flotte unzugeteilt; gibt `schiffszahl_setzen` | Ablehnungsgrund | Schiffe |
| Fracht und Nachfrage | wartende TEU je Hafen und Ziel, erste Linie des Wegplans je Besitzer, Hafen und Ziel | | Fracht |
| Weltdaten | `kapazitaet` je Klasse | | Weltdaten |
| Prognose | bekommt die angebotenen Maßnahmen des geöffneten Brennpunkts | Stufen je Maßnahme | Prognose |
| Nachweis | liest Eingriffs-ID und Kommando jeder Maßnahme | | Kern, Nachweis |
| Investitionen und Netzstile | wird verlinkt (Kai bauen, Schiff kaufen, direkte Linie, größere Klasse) | | Investitionen |
| KI-Reederei | nutzt die Lesesicht nicht, sie liest Engpass und Grundsätze direkt; ihre Kommandos sind keine Maßnahmen | | Brennpunkte |
| Karte und Netzdarstellung, Entscheidungs-Oberfläche | Lesesicht: Brennpunktliste, Gesamtzahl, Katalog je Brennpunkt als fertige Kommandos, Zustand Bearbeitet, Hinweis „Ohne eigenen Nachweis“; die Entscheidungs-Oberfläche sendet den bestätigten Kandidaten über `KommandoPort`, der Kern vergibt die Eingriffs-ID bei der Annahme in `kommando_senden`; `kommando_pruefen` vergibt keine (Regel 1) | | Brennpunkte |

## Formulas

Formeln von `systems-designer` vorgeschlagen (Lean-Modus, Abschnitt mit hohem Umsetzungsrisiko), Startwerte nicht gemessen. Alle Werte sind Ganzzahlen, alle Divisionen nutzen `rund_div`, nichts davon ist gespeichert (Simulationskern Regeln 7 und 8). Alle Schwere-Werte liegen auf einer Skala mit 1000 an der Schwelle, wie `schwere_pm` in Engpass und Grundsätze.

### wartend_hl

The wartend_hl formula is defined as:

`wartend_hl = Σ wartend(h, z)` über alle Ziele z, für die der Wegplan des Besitzers b an Hafen h als erste Linie L nennt

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| wartend(h, z) | int (TEU) | 0 bis `deckel_teu` je Paar plus Umsteiger | Fracht und Nachfrage, Lesesicht Regel 14 (je Hafen und Ziel; Welt-Ladung und Ladung von b) | Am Hafen h wartende TEU mit Ziel z |
| erste Linie | Kennung | Linie oder „kein Weg“ | Fracht und Nachfrage, Lesesicht Regel 14 (je Besitzer, Hafen und Ziel) | Erste Linie des Wegplans von b |
| wartend_hl | int (TEU) | 0 bis etwa 1800 | calculated | Am Hafen h wartende TEU, die als Nächstes mit Linie L fahren würden |

**Output Range:** 0 bis etwa 1800 im MVP (drei Ziele am Deckel). Ladung mit „kein Weg“ zählt zu keiner Linie. Die Richtung entfällt, weil die Lesesicht sie je Hafen nicht liefert (Entscheidung des Nutzers, 2026-11-13).
**Example:** In Rotterdam warten 150 TEU nach Hamburg und 90 TEU nach New York. Der Wegplan nennt für Hamburg Linie Nord, für New York Linie Atlantik. `wartend_hl` ist für Nord 150, für Atlantik 90.

### frachtberg_teu

The frachtberg_teu formula is defined as:

`frachtberg_teu = rund_div(kap_bezug * frachtberg_pm, 1000)`; ein Frachtberg liegt vor, wenn `wartend_hl >= frachtberg_teu`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| kap_bezug | int (TEU) | 120 oder 300 | Weltdaten `kapazitaet` der Bezugsklasse der Linie (Liniennetz und Takt, Formulas: Klasse mit den meisten zugeteilten Schiffen, bei Gleichstand die langsamere, ohne Schiffe Küstenfrachter) | Ladung einer Abfahrt |
| frachtberg_pm | int (‰) | 1000 bis 2000, Start 1500 | data file | Wie viele Schiffsladungen warten müssen |
| frachtberg_teu | int (TEU) | 120 bis 600 | calculated | Schwelle je Linie |

**Output Range:** Beim Startwert 180 TEU (Küstenfrachter) oder 450 TEU (Hochseefrachter). Ladeprüfung: `rund_div(300 * frachtberg_pm, 1000)` darf `deckel_teu` (600) und `umstieg_grenze_teu` (600) nicht überschreiten; bei 2000 ist das mit 600 gerade erfüllt. Die Grenze `frachtberg_pm ≤ 2000` gilt ausdrücklich, weil `rund_div(300 * 2001, 1000)` = 600 die Prüfung sonst noch bestünde; Regeldaten mit Verstoß werden abgelehnt, die alten bleiben gültig (Entscheidung des Nutzers, 2026-11-13). Der Frachtberg meldet sich so vor dem Umstieg-Engpass.
**Example:** Linie Nord mit Küstenfrachtern: Schwelle 180. In Rotterdam warten für Nord 210 TEU, also ein Frachtberg.

**Begründung:** Ein fester TEU-Wert passt nicht zu zwei Klassen. Der Bezug auf eine Abfahrt bleibt gleich, wenn sich der Takt ändert; der Brennpunkt verschwindet also nur durch abgebaute Ladung, nicht durch Umrechnung. Anderthalb Ladungen heißen: Es passt nicht mehr in die nächste Abfahrt.

### leere_linie

The leere_linie formula is defined as:

`fuellung_pm = rund_div(1000 * Σ ladung_teu, Σ kapazitaet)` über die Schiffe der Linie in Fahrt; leere Linie, wenn `n_fahrt >= leer_min_schiffe` und `fuellung_pm < leer_schwelle_pm` und an keinem Hafen der Linie `wartend_hl >= frachtberg_teu` gilt

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| ladung_teu | int (TEU) | 0 bis `kapazitaet` | Schiffe und Reisen, Lesesicht | Beladung je Schiff |
| kapazitaet | int (TEU) | 120 oder 300 | Weltdaten | Kapazität der Klasse des Schiffs |
| n_fahrt | int | 0 bis Flotte | calculated | Schiffe der Linie im Zustand Fahrt auf einem Abschnitt der Linie, ohne Überführung, ohne `ausscheidend` |
| leer_min_schiffe | int | 2 bis 4, Start 2 | data file | Mindestzahl Schiffe in Fahrt |
| leer_schwelle_pm | int (‰) | 100 bis 400, Start 250 | data file | Füllung, unter der die Linie als leer gilt |
| fuellung_pm | int (‰) | 0 bis 1000 | calculated | Füllung, nach Kapazität gewichtet |

**Output Range:** Unter `leer_min_schiffe` gibt es keine Aussage und keinen Brennpunkt; die Division geht deshalb nie durch 0. Größtes Produkt 1000 · Flotte · 300, weit unter 2^63. Die Wartebedingung nutzt die rohe Schwelle, nicht die Brennpunktliste, damit ein durch Regel 6 verdeckter Frachtberg die Linie nicht fälschlich leer macht.
**Example:** Zwei Küstenfrachter mit 20 und 40 TEU: `rund_div(60000, 240)` = 250, nicht unter 250, kein Brennpunkt. Mit zusammen 50 TEU: 208, leere Linie.

**Begründung:** Gelesen wird nur der Moment, ohne Historie. Gegen Flattern wirken die Summe über mehrere Schiffe, die Mindestzahl 2 und die Wartebedingung.

### schwere_frachtberg

The schwere_frachtberg formula is defined as:

`schwere_frachtberg = rund_div(wartend_hl * 1000, frachtberg_teu)`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| wartend_hl | int (TEU) | `frachtberg_teu` bis etwa 1800 | calculated | siehe oben |
| frachtberg_teu | int (TEU) | 120 bis 600 | calculated | Schwelle |

**Output Range:** 1000 bis etwa 15 000.
**Example:** 360 TEU bei Schwelle 180 ergeben 2000.

### schwere_takt

The schwere_takt formula is defined as:

`schwere_takt = max` über beide Richtungen und die drei Teile, wobei jeder Teil nur zählt, wenn seine Bedingung in der `lage`-Formel von Liniennetz und Takt erfüllt ist, sonst 0:
- `teil_mittel = rund_div(summe * 1000000, anzahl * takt_s * (1000 + lage_schwelle_pm))` bei `anzahl = N`
- `teil_frueh = rund_div(min(abstaende) * 1000000, takt_s * (1000 + lage_schwelle_pm))` bei `anzahl >= 1`
- `teil_still = rund_div((t_jetzt − letzte_abfahrt) * 1000, 2 * takt_s)` bei `letzte_abfahrt ≠ KEINE`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| summe, anzahl, abstaende, N | int | siehe Liniennetz | Liniennetz und Takt, Fenster `abstaende` je Richtung | Fensterwerte |
| takt_s | int (s) | 21 600 bis 86 400 | Liniennetz und Takt, `takt_stufen_s` | Soll-Abstand |
| lage_schwelle_pm | int (‰) | 200 bis 400, Start 250 | Liniennetz und Takt (data file) | Toleranz |
| t_jetzt, letzte_abfahrt | int (s) | 0 bis 2^33 − 1; −1 für `KEINE` | Kern, Liniennetz | Stillstandsprüfung |

**Output Range:** Jeder Teil normiert die Schwelle seiner Lage-Bedingung auf 1000; eine Überschreitung ergibt also mindestens 1000. Der Stillstandsteil wächst ohne Grenze. Größtes Produkt rund 6,9 · 10^16, unter 2^63.
**Example:** Fenster aus Liniennetz und Takt (zwei ausgefallene Abfahrten, Summe 172 800, 6 Einträge, Takt 21 600): `rund_div(172800000000, 162000000)` = 1067. Stillstand 60 000 s: `rund_div(60000000, 43200)` = 1389.

### schwere_leer

The schwere_leer formula is defined as:

`schwere_leer = 1000 + rund_div((leer_schwelle_pm − fuellung_pm) * 1000, leer_schwelle_pm)`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| fuellung_pm | int (‰) | 0 bis `leer_schwelle_pm` − 1 | calculated | Füllung der Linie |
| leer_schwelle_pm | int (‰) | 100 bis 400 | data file | Schwelle |

**Output Range:** 1001 bis 2000. Die leere Linie ist damit meist der schwächste Befund; das ist gewollt, denn sie blockiert nichts.
**Example:** Füllung 208 bei Schwelle 250: 1000 + `rund_div(42000, 250)` = 1168.

**Vergleichbarkeit:** 1000 heißt je Art etwas anderes (anderthalb Ladungen, Lage-Schwelle überschritten, Füllung an der Schwelle). Die gemeinsame Ordnung nach Regel 7 ist grob gewollt.

### Katalog-Grenzen

Keine eigene Formel, nur Festlegungen:
- `takt_stufen_s` ist [86 400, 43 200, 28 800, 21 600]. „Eine Stufe länger“ ist der vorige Eintrag, „eine Stufe dichter“ der nächste. Am Rand entfällt die Maßnahme.
- „+1 Schiff“ (Frachtberg, Linie aus dem Takt, Umstieg): angeboten nur bei `schiffe_zugeteilt < schiffe_bedarf`, Ziel `schiffe_zugeteilt + 1` (Entscheidung des Nutzers, 2026-11-13). Mehr Schiffe als der Takt braucht warten nur auf ihre Abfahrt.
- „−1 Schiff“: angeboten nur bei `schiffe_zugeteilt >= 2`, Ziel `schiffe_zugeteilt − 1`.

## Edge Cases

`systems-designer` nicht konsultiert — Lean-Modus. Vor der Produktion von Hand prüfen.

**Lesung und Liste**

- **If die Reederei keine eigene Linie hat**: Es gibt keine Brennpunkte, die Liste ist leer und der natürliche Stopp ist sofort erreicht. Ein Kai-Engpass ohne Linie kann nicht entstehen, weil nur zugeteilte Schiffe den Kai anfragen.
- **If sich die Lesung ändert, während der Spieler die Liste ansieht**: Die Lesesicht ist immer aktuell. Die Oberfläche übernimmt eine neue Liste aber nur beim Öffnen der Liste, beim Schließen eines Sheets und nach jeder angenommenen Maßnahme, damit nichts unter dem Daumen springt.
- **If ein Brennpunkt verschwindet, während sein Sheet offen ist**: Das Sheet bleibt offen und zeigt „Hier klemmt nichts mehr.“ (`bm_geloest`). Felder, Verweise und Primärknopf sind gesperrt, der Prognose-Lauf ist verworfen. Fokus und Freistellung bleiben, bis der Spieler das Sheet schließt. Es gilt die Entscheidungs-Oberfläche (Edge Cases, AC-27; UX-Spec `brennpunkt.md`, K7, Entscheidung des Nutzers 2026-12-06).
- **If die Bezugsklasse einer Linie wechselt**: `frachtberg_teu` springt mit ihr (etwa von 180 auf 450 TEU), und ein Frachtberg kann ohne abgebaute Ladung verschwinden oder erscheinen. Das ist gewollt: Die Schwelle misst Schiffsladungen.
- **If die Füllung einer Linie um `leer_schwelle_pm` pendelt**: „Leere Linie“ erscheint und verschwindet mit den Abfahrten. Es gibt bewusst keine Historie; `leer_min_schiffe` und die Summe über alle Schiffe in Fahrt dämpfen das. Das Pendeln ändert nur die Liste, nie den Zustand.
- **If eine Linie aufgelöst wird**: Sie trägt keinen Brennpunkt mehr (Lage `KEINE`, keine Schiffe in Fahrt). Ladung, deren Wegplan sie nannte, zählt nach dem neuen Wegplan von Fracht und Nachfrage.
- **If an einem Hafen Ladung mit „kein Weg“ wartet**: Sie zählt zu keinem `wartend_hl` und erzeugt keinen Brennpunkt. Abhilfe ist eine neue Linie über Investitionen und Netzstile; dieses System verweist nicht darauf, weil es keinen Ort dafür gibt.

**Katalog**

- **If kein Katalog-Eintrag eines Brennpunkts gültig ist** (Takt am Rand, Schiffszahl am Bedarf oder bei 1, Grundsatz gilt schon): Das Sheet zeigt nur den Verweis auf Investitionen und den Satz „Hier hilft gerade keine Maßnahme.“. Ein solcher Brennpunkt zählt für den natürlichen Stopp wie ein bearbeiteter (ergänzt Regel 11).
- **If keine Ziel-Linie bestimmbar ist** (am Umstieg-Hafen ist kein `wartend_hl` größer als 0, oder am Kai wartet kein Schiff mit Linie): Die Einträge mit Ziel-Linie entfallen; der Grundsatz-Eintrag und der Verweis bleiben.
- **If dieselbe Maßnahme an zwei Brennpunkten angeboten wird** (gleiche Linie, gleicher Zielwert oder gleicher Grundsatz): Beide zeigen sie. Wird sie an einem bestätigt, gelten beide Brennpunkte als bearbeitet (Regel 11), und am zweiten entfällt der Eintrag, weil das Kommando nun `unveraendert` wäre.
- **If zwei Brennpunkte gegenläufige Maßnahmen auf derselben Linie anbieten** (Kai-Engpass „−1 Schiff“ in Rotterdam, Umstieg „+1 Schiff“ in Singapur auf derselben Linie): Beide bleiben angeboten. Bestätigt der Spieler beide, ist jede eine eigene Maßnahme mit eigener ID; die spätere setzt den Wert, und der Nachweis rechnet beide getrennt (Kern Regel 18).
- **If ein Grundsatz bestätigt wird**: Er gilt im ganzen Netz (Engpass Regel 7). Jeder Brennpunkt, dessen Katalog dieses Fach nennt, gilt als bearbeitet, auch an anderen Häfen.
- **If ein Engpass zwei Gründe hat**: Er nutzt nur den Katalog des schwereren Grunds (Regel 9). Bei gleicher Schwere gilt Kai, wie in Engpass und Grundsätze Regel 13.

**Bestätigen**

- **If sich der Zustand zwischen Prognose und Bestätigen ändert**: Jede Maßnahme trägt einen absoluten Zielwert (Soll-Schiffszahl, Stufe, Wahl), nie „+1“. Das besitzende System prüft ihn neu; ist er inzwischen erreicht, kommt `soll_unveraendert`, `takt_unveraendert` oder `wahl_unveraendert`, und das Sheet liest den Katalog neu.
- **If der Kern nicht in Live ist** (Nachholen, Pausiert, Zeitraffer läuft): Spielerkommandos werden nicht angenommen (Kern Regel 13). Liste und Sheets sind lesbar, der Knopf „Maßnahme bestätigen“ ist gesperrt und nennt den Grund („Netz holt auf“). Während des Zeitraffers gibt es keine Eingabe, auch kein Planen (Zeitraffer, Rückkehr, Logbuch, Regel 8).
- **If der Spieler erneut tippt, während das Journal noch sichert**: Der Knopf ist ab dem ersten Tipp gesperrt. Kommt doch ein zweites Kommando an, lehnt der Kern es mit `wartet_auf_sicherung` ab (Kern Regel 11).
- **If das Sichern scheitert** (`nicht_gesichert`): Die Maßnahme wirkt nicht und bekommt keine ID. Das Sheet bleibt mit derselben Wahl offen und zeigt den Text des Kerns am Knopf (Entscheidungs-Oberfläche Regel 11).
- **If der Spieler eine Maßnahme zurücknimmt** (etwa den Takt wieder auf die alte Stufe setzt): Das ist eine neue Maßnahme mit neuer ID, kein Löschen. Beide bekommen ihren Nachweis; zusammen ergeben sie etwa null.

**Nachweis-Grenze**

- **If das Fenster schon `eingriffe_nachweis_max` Maßnahmen hat**: Weitere Maßnahmen wirken und tragen den Hinweis „Ohne eigenen Nachweis“ (Regel 4). Investitionen mit ID zählen nicht mit (Cross-Review D5). Ein neuer Besuch schließt das alte Fenster (Kern Regel 17), die Zählung beginnt neu.
- **If der Spieler viele kleine Maßnahmen setzt, um mehr Nachweise zu bekommen**: Das bringt nichts, weil nur `eingriffe_nachweis_max` Maßnahmen je Fenster einen Kontrollverlauf haben. Es kostet auch nichts; es gibt keine Strafe für viele Eingriffe (Säule 4).

**KI-Reederei**

- **If die KI-Reederei zieht**: Sie nutzt diese Lesesicht nicht, sondern liest die Engpassliste von Engpass und Grundsätze direkt (KI-Reederei Regel 7). Ihre Kommandos sind keine Maßnahmen (ID 0) und erscheinen nie in der Liste des Spielers.

## Dependencies

**Vorgelagert** (dieses System liest sie oder gibt ihnen Kommandos)

| System | Art | Schnittstelle | Status |
| ---- | ---- | ---- | ---- |
| Simulationskern | hart | Kommandos mit Eingriffs-ID und Ablehnung (Regeln 11 bis 15), Live-Zustand (Regel 13), Besuch und Fenster (Regel 17), `eingriffe_nachweis_max` (Regel 18), Determinismus (Regeln 7 und 8), `kommando_pruefen` ohne Wirkung (Regel 14), Log des laufenden Besuchs | Approved; nennt dieses System mit diesen Schnittstellen (Nachzug 2026-11-13) |
| Engpass und Grundsätze | hart | Engpassliste mit Gründen und `schwere_pm`, `engpass_max`, Lesesicht je Hafen, geltende Grundsätze, wartende Schiffe je Linie; Kommando `grundsatz_setzen` | Approved; nennt dieses System |
| Liniennetz und Takt | hart | Lage mit Fensterwerten, `takt_stufe`, `takt_stufen_s`, `schiffe_bedarf`, `lage_schwelle_pm`, Bezugsklasse, Linien je Hafen; Kommando `takt_setzen` | Approved; nennt dieses System |
| Schiffe und Reisen | hart | `schiffe_zugeteilt`, Schiffe mit `zustand`, `linie`, `ladung_teu`, `ausscheidend`, unzugeteilte Flotte; Kommando `schiffszahl_setzen` | Approved; nennt dieses System |
| Fracht und Nachfrage | hart | Lesesicht Regel 14: wartende TEU je Hafen und Ziel, erste Linie des Wegplans je Besitzer, Hafen und Ziel | Approved; nennt dieses System in Dependencies (Nachzug 2026-11-13) |
| Weltdaten | weich | `kapazitaet` je Klasse für `frachtberg_teu` und `fuellung_pm` | Approved; nennt dieses System (Nachzug 2026-11-13) |

**Nachgelagert** (lesen dieses System)

| System | Art | Schnittstelle | Status |
| ---- | ---- | ---- | ---- |
| Prognose | hart | angebotene Maßnahmen des geöffneten Brennpunkts als fertige Kommandos; rechnet je Maßnahme im Fork | Approved (Prognose Regeln 1, 7, 9) |
| Nachweis | hart | Definition „Maßnahme“: jede mit eigener Eingriffs-ID; Kommando und ID je Maßnahme | Approved (Nachweis Regeln 1 und 6) |
| Karte und Netzdarstellung | hart | Brennpunktliste, Art und Ort für Marke und Messing-Strichelung | Approved |
| Entscheidungs-Oberfläche | hart | Liste, Gesamtzahl, Katalog je Brennpunkt, Zustände, Hinweis „Ohne eigenen Nachweis“, Verweise | Approved |
| Investitionen und Netzstile | weich | wird verlinkt (Kai bauen, Schiff kaufen, direkte Linie, größere Klasse) | Approved |
| KI-Reederei | keine | nutzt die Lesesicht nicht; ihre Kommandos sind keine Maßnahmen | Approved (`design/gdd/ki-reederei.md`) |
| Einstieg | hart für Teil 2 | Liste, „bearbeitet“, annehmbare Maßnahme; erster Brennpunkt mit Prognose im Onboarding | Approved |
| Zeitraffer, Rückkehr, Logbuch | weich | Sperre der Planung im Lauf (dessen Regel 8); die Zahl der Brennpunkte liest die Entscheidungs-Oberfläche | Approved (Nachzug 2026-11-21) |
| Spielstand | hart für dieses System, falls es Zustand hält | eigener Abschnitt nach Spielstand Regel 6; „bearbeitet“ liest dieses System aus dem Log des Besuchs, nicht aus einem Abschnitt | Approved |

**Antworten auf offene Fragen anderer GDDs** (Entscheidungen des Nutzers, 2026-11-13)

| GDD und Frage | Antwort |
| ---- | ---- |
| Liniennetz und Takt: Welche Maßnahme bei `unterbesetzt`? | Schiffe statt Takt: „+1 Schiff“ bis `schiffe_bedarf`; „Takt länger“ entfällt, weil die Stufe schon die längste ist (Regel 9) |
| Liniennetz und Takt: Darf ein Takt jederzeit geändert werden, was kostet es? | Jederzeit im Zustand Live, ohne Geld und ohne Sperrfrist; das gilt für alle drei Arten von Maßnahmen (Regel 14) |
| Liniennetz und Takt: Stillstand auf `unterbesetzt` gegen Stau | Warten Schiffe der Linie auf einen Kai (Lesesicht Engpass), entfällt der Brennpunkt „Linie aus dem Takt“; der Stau erscheint als Engpass (Regel 6) |
| Engpass und Grundsätze: Ist ein Grundsatz-Wechsel eine Maßnahme? | Ja, jeder `grundsatz_setzen` des Spielers, mit eigener ID, Prognose und Nachweis (Regel 1) |
| Engpass und Grundsätze: Wie ordnet der Nachweis einen Grundsatz-Wechsel zu? | Über den Kontrollverlauf ohne genau dieses Kommando (Kern Regeln 17 bis 19); Tags sind dafür nicht nötig |
| Systemindex: „Maßnahme“ definieren | Overview und Regel 1 |

**Systemindex:** Zeile 9 nennt Simulationskern, Liniennetz und Takt, Engpass und Grundsätze sowie Schiffe und Reisen. In Phase 5 kommen Fracht und Nachfrage und Weltdaten hinzu. Prognose (10), Karte (15) und Entscheidungs-Oberfläche (17) nennen dieses System schon; bei Nachweis (11) fehlt es.

## Tuning Knobs

Auf Wunsch des Nutzers aufgenommen (bei `standard` sonst entfallen). `systems-designer` nicht eigens konsultiert — Lean-Modus; die Werte stammen aus seinem Formel-Vorschlag. Alle Stellschrauben sind Klasse B im Sinn des Simulationskerns und stehen in der Klasse-B-Datei (ADR-0004). Sie bestimmen nur, was die Lesesicht dem Spieler anbietet, nicht den Verlauf: Die KI-Reederei nutzt die Lesesicht nicht (Interactions; KI-Reederei), und eine Maßnahme wirkt erst, wenn der Spieler sie bestätigt. Dann steht sie mit allen Werten im Log, und ein Kontrollverlauf spielt sie aus dem Log nach, ohne Brennpunkte neu zu lesen. Eine Änderung erhöht deshalb die Regeldaten-Version nicht und verwirft keine Zwischenstände (Simulationskern Edge Cases „andere Regeldaten“; ADR-0004, W8).

| Stellschraube | Start | Sicherer Bereich | Zu hoch | Zu niedrig | Wirkt auf |
| ---- | ---- | ---- | ---- | ---- | ---- |
| `brennpunkt_max` | 3 (Entscheidung des Nutzers, Art Bible Abschnitt 2) | 1 bis `engpass_max` | Liste wird lang, natürlicher Stopp rückt weg (Säule 2) | Wichtige Brennpunkte bleiben unter „und N weitere“ | Regel 7, Liste, natürlicher Stopp |
| `massnahmen_je_brennpunkt` | 3 (Prototyp: 2 bis 3) | 2 bis 3 | Sheet passt nicht in den Daumenbereich; Prognose rechnet mehr Forks je geöffnetem Brennpunkt | Keine echte Abwägung | Regel 9, Sheet, Prognose-Budget |
| `frachtberg_pm` | 1500 | 1000 bis 2000 | Fracht läuft vor der Meldung in den Deckel; über 2000 liegt die Schwelle beim Hochseefrachter über `deckel_teu` und `umstieg_grenze_teu` | Jeder normale Rückstau zwischen zwei Abfahrten meldet sich | `frachtberg_teu`, leere Linie |
| `leer_schwelle_pm` | 250 | 100 bis 400 | Normale Asymmetrie zwischen Richtungen meldet sich | Leere Linie erscheint praktisch nie | `leere_linie`, `schwere_leer` |
| `leer_min_schiffe` | 2 | 2 bis 4 | Kleine Linien melden nie „leer“ | Ein einzelnes Schiff lässt den Brennpunkt flattern | `leere_linie` |

**Zusammenhänge**

- `brennpunkt_max` darf `engpass_max` (Engpass und Grundsätze, 3) nicht übersteigen, weil die Engpassliste nur so viele Engpässe liefert.
- Die Ladeprüfung prüft `frachtberg_pm` ≤ 2000 und `brennpunkt_max` ≤ `engpass_max` gemeinsam mit den Regeldaten der Klasse A (ADR-0004, Abschnitt 6). Verletzt nur die aktive Klasse-B-Datei eine Bedingung, wird die ganze Datei abgelehnt, die Vorgaben gelten, ein Protokolleintrag nennt Bedingung und Werte, und das Spiel startet. Verletzen schon die Vorgaben oder die Regeldaten der Klasse A sie, sind die Regeldaten ungültig: Das Spiel startet nicht und zeigt „Spieldaten beschädigt …“ wie in den Weltdaten (Edge Cases). Alte Regeldaten werden nicht mitgeliefert, einen Rückfall auf sie gibt es nicht.
- `massnahmen_je_brennpunkt` × Forks der Prognose muss in deren Budget passen (unter 100 ms auf günstigem Gerät, Systemindex High-Risk). Gerechnet wird nur für den geöffneten Brennpunkt (Regel 12).
- `frachtberg_pm` und `deckel_teu` hängen zusammen: `rund_div(300 · frachtberg_pm, 1000) ≤ deckel_teu` und `≤ umstieg_grenze_teu`. Wer `deckel_teu` senkt, muss `frachtberg_pm` mitprüfen.
- `leer_schwelle_pm` und `frachtberg_pm` wirken gemeinsam auf die leere Linie, weil sie keinen Frachtberg auf der Linie zulässt.

**Von anderen GDDs, hier nur gelesen:** `engpass_max`, `schwere_pm` (Engpass und Grundsätze); `eingriffe_nachweis_max`, `investitionen_nachweis_max` (Simulationskern); `lage_schwelle_pm`, `takt_stufen_s` (Liniennetz und Takt); `deckel_teu` (Fracht und Nachfrage); `kapazitaet` (Weltdaten).

## Visual/Audio Requirements

`art-director` konsultiert. Alle dp- und ms-Werte sind Startwerte. Gezeichnet wird von Karte und Netzdarstellung und von der Entscheidungs-Oberfläche; dieses GDD legt nur die Bedeutung fest. Die Engpass-Marke regelt Engpass und Grundsätze, die Frachtpunkte regelt Fracht und Nachfrage, Lücken und Stundenmarken regelt Liniennetz und Takt, die Rumpf-Zustände regelt Schiffe und Reisen.

**Grundsatz** (Art Bible Abschnitte 1 bis 3): Dieses System bringt **kein eigenes Kartenzeichen** mit. Ein Brennpunkt zeigt sich über Zeichen, die ohnehin auf der Karte stehen. Der Fokus entsteht durch Wegnehmen. Messing erscheint nur an der gewählten oder bestätigten Maßnahme, Zinnober nur als Engpass-Marke. Es gibt kein Pulsieren, kein Glühen, kein Häkchen und keine Jubelform.

**Die vier Arten auf der Karte (Ruhebetrieb)**

| Art | Ort | Kartenbeleg | Warnzeichen | Wort in der Liste |
| ---- | ---- | ---- | ---- | ---- |
| Engpass | Hafen | Rhombus 16 dp, dazu Kette (Kai) oder Frachtpunkte (Umstieg) | Engpass-Marke (gehört Engpass und Grundsätze) | „Engpass · Kai“ oder „Engpass · Umstieg“ |
| Frachtberg | Hafen, Linie | Frachtpunkte, ab 720 TEU mit Zahl (Fracht und Nachfrage) | keins | „Frachtberg“ |
| Linie aus dem Takt | Linie | Lücke gegen die Stundenmarken; bei `unterbesetzt` weniger Rümpfe als Marken | keins | „Hinkt“ oder „Unterbesetzt“ |
| Leere Linie | Linie | im Ruhebetrieb keiner; im Fokus fehlen die Frachtpunkte an ihren Häfen | keins | „Fährt fast leer“ |

- Die leere Linie bleibt auf der Karte still, weil sie Verschwendung anzeigt und keinen Stau (Prinzip 3). Hohle Rümpfe sind für sie nicht zulässig: Der Umriss heißt in Schiffe und Reisen „zählt nicht zum Takt“.
- Ein Brennpunkt jenseits von `brennpunkt_max` sieht auf der Karte aus wie ein gemeldeter. Nur die Liste trennt sie mit „und N weitere“ in Knochen-Zwei `#C8C0B0`.

**Fokus des gewählten Brennpunkts**

| Ort | Bleibt frei | Abgedeckt |
| ---- | ---- | ---- |
| Hafen (Engpass) | Hafenkern, Ringe, Marke, Frachtpunkte, Name, Kette, Kai-Bereich bis 31 dp; die Routen der Katalog-Linien bis zum jeweils nächsten Hafen | alles andere im Netz |
| Linie (Takt, leer) | ganze Route mit Ringen, Stundenmarken, Rümpfen und Hafennamen | alles andere im Netz |
| Frachtberg (Hafen und Linie) | Hafen wie oben und ganze Route der Linie | alles andere im Netz |

- **Abdeckung** (Entscheidung des Nutzers, 2026-11-13): Petrol-Grund `#0C3440` mit 70 % Deckkraft nur über den Netz-Ebenen (Routen, Rümpfe, Punkte, Namen, fremde Linien). Küste und Land bleiben unberührt; so schneidet kein Kreisrand in die Landfläche (offener Punkt der Art Bible, Brennpunkt mit Prognose). Die Freistellung hat einen weichen Rand von 16 dp.
- Im Fokus zeigen die Häfen der Linie nur die Frachtpunkte, deren Wegplan diese Linie nennt (Linienansicht aus Fracht und Nachfrage). Bei der leeren Linie ist das Fehlen dieser Punkte der Beleg.
- Bei der Linie aus dem Takt stehen ihre Stundenmarken mit voller Deckkraft. Weil 25 % Abweichung kaum sichtbar sind, nennt das Sheet Soll und Ist („Soll 6 h, Ist 12 h“).
- Ohne gewählte Maßnahme gibt es kein Messing.

**Prognose**

| Ort | Form |
| ---- | ---- |
| Karte | Messing `#D4A848`, gestrichelt 6 dp an, 4 dp aus (bei Minus Strich-Punkt 6/2/2/2; Prognose, Visual/Audio), eigene Bahn 4 dp neben der Ziel-Route, Stärke 1,5, 2 oder 3 dp je Stufe (Entscheidung des Nutzers 2026-12-22: Bahnen 4 dp auseinander, Stärken 1,5 / 2 / 3 dp, damit gestapelte Bahnen nicht verschmelzen), mindestens 2 × längster Rumpf lang |
| Karte, `grundsatz_setzen` | offener Messing-Bogen um den Brennpunkt-Hafen nach Prognose; gezeichnet von Karte und Netzdarstellung (2026-11-16) |
| Sheet | Jedes Maßnahmen-Feld ist zweizeilig: oben der Name, darunter die Prognose-Zeile. Sie zeigt die Stufe als Wort in Knochenweiß `#ECE4D4` auf Petrol-Hoch `#184C58` (7,51:1), links davon ein zitiertes Strichmuster 24 × 4 dp in Messing; keine Zahlen, keine Prozente. „vorläufig“ steht als „ · vorläufig“ am Ende der Prognose-Zeile, nicht als eigene Zeile (UX-Spec `brennpunkt.md`, L1, Entscheidung des Nutzers 2026-12-07) |
| Gewählt | Umriss 3 dp in Knochenweiß statt 1,5 dp in Knochen-Zwei; keine Füllung, kein Farbwechsel (UX-Spec `brennpunkt.md`, K4, Entscheidung des Nutzers 2026-12-07) |
| Gesperrt | Name des Felds mit 40 % Deckkraft, der Grund („Kein freies Schiff“) voll in Knochen-Zwei, ohne Strichmuster; das Feld ist nicht bedienbar. Der Verweis „Schiff kaufen ›“ steht in der Knopfzeile, nicht im Eintrag; bei einem zweiten Verweis heißt der Knopf „Investieren ›“ (UX-Spec `brennpunkt.md`, K6, Entscheidung des Nutzers 2026-12-07) |
| „Ohne eigenen Nachweis“ | Unterste Lesezeile des Sheet-Kopfs, am selben Ort wie die N18-Warnung (Entscheidungs-Oberfläche Regel 10), in Knochen-Zwei, ohne Icon in Signalfarbe (UX-Spec `brennpunkt.md`, K5, Entscheidung des Nutzers 2026-12-07). Stehen beide, steht die N18-Warnung oben und „Ohne eigenen Nachweis“ darunter direkt über `daumen_oben` (UX-Spec `brennpunkt.md`, UR8, Entscheidung des Nutzers 2026-12-09) |
| Satz zur Folge | Ist eine Grundsatz-Maßnahme gewählt, steht ihr Satz zur Folge als Lesezeile im Kopf über der N18-Warnung, wie im Grundsätze-Blatt; das Feld der Maßnahme bleibt zweizeilig. Von oben nach unten enden die Lesezeilen des Kopfs so: Satz zur Folge, N18-Warnung, „Ohne eigenen Nachweis“, dann `daumen_oben`. Was davon nicht gilt, entfällt ohne Lücke. Aufheben der Wahl oder Wechsel zu einer anderen Art nimmt den Satz weg (UX-Spec `brennpunkt.md`, UR9, Entscheidung des Nutzers 2026-12-09) |

Messing steht nie auf dem Knochenweiß-Bogen (1,75:1). Zahl und Wörter der Stufen legt Prognose fest; dieses GDD verlangt höchstens 3 Stufen, damit die Stärken 2, 3 und 4 dp ausreichen.

**Bestätigen und Bearbeitet**

| Moment | Sichtbar | Dauer |
| ---- | ---- | ---- |
| Tipp | Knopf im Druckzustand, alle Eingaben gesperrt; „Wird gesichert“ erst, wenn die Antwort länger als `sichern_verzug_ms` ausbleibt (Startwert 100 ms, data file, Besitzer Entscheidungs-Oberfläche) | sofort gesperrt; Text ab 100 ms |
| Angenommen | Das Sheet bleibt offen, Fokus und Abdeckung bleiben bis zum Schließen. Das Feld trägt die zitierte Kerbe und „Maßnahme gesetzt“, die Wahl ist aufgehoben. Parallel läuft auf der Karte der Übergang des besitzenden Systems (Marken gleiten, Umriss-Rumpf in Überführung) | am Sheet ohne Übergang |
| Abgelehnt | Sheet bleibt offen, die Wahl bleibt. Der Grund des besitzenden Systems steht als Satz in Knochenweiß am Eintrag, an der Stelle der Prognose-Zeile. Nichts bewegt sich, es gibt kein Tipp-Echo und kein Rot | ohne Übergang |
| `nicht_gesichert` | Sheet bleibt offen, die Wahl bleibt; der Text des Kerns steht am Knopf in Knochenweiß. Nichts bewegt sich, kein Tipp-Echo | ohne Übergang |
| Brennpunkt verschwindet bei offenem Sheet | Text „Hier klemmt nichts mehr.“; Felder, Verweise und Primärknopf gesperrt; Freistellung bleibt bis zum Schließen (Edge Cases; K7) | ohne Übergang |

Es gilt die Entscheidungs-Oberfläche (Regel 11, Visual/Audio, Game Feel, AC-16; UX-Spec `brennpunkt.md`, K1–K3, Entscheidung des Nutzers 2026-12-06; `investieren.md`, IV1/IV2, Entscheidung des Nutzers 2026-12-08).
| Bearbeitet, Liste | Eintrag bleibt, Zusatz „Maßnahme gesetzt“ in Knochen-Zwei, ohne Gewichtswechsel | |
| Bearbeitet, Karte | keine Änderung am Brennpunkt; die Engpass-Marke bleibt, bis die Bedingung endet | |
| Bestätigte Prognose | Die Messing-Strichelung der angenommenen Maßnahme bleibt bis zum Nachweis auf ihrer Bahn stehen und schließt sich dann zur Knochenweiß-Linie des Nachweises (Entscheidung des Nutzers, 2026-11-13; Art Bible, Nachweis). Nur bei Maßnahmen mit eigenem Nachweis, also höchstens `eingriffe_nachweis_max` Bahnen. Beim Bestätigen verschwindet der Vorschau-Strich der Wahl ohne Übergang. Danach steht 1 h Spielzeit lang kein Strich. Ab dann zeigt er die Stufe an `strich_m` und folgt still der vergangenen Zeit (Prognose Regel 14) | bis zum Nachweis |

Bei reduzierter Bewegung erscheint nur das Schlussbild.

**Audio:** Keine eigenen Töne, wie bei Engpass und Grundsätze. Ein Ton beim Erscheinen eines Brennpunkts wäre ein Alarm (Säulen 1 und 4); ein Ton beim Bestätigen würde die Maßnahme feiern, bevor ihr Nachweis vorliegt, der auch negativ sein kann (Säule 3). Hinweis an `audio-director`: höchstens ein neutraler Bedienton je angenommenem Spielerbefehl, systemweit einheitlich.

**Zugänglichkeit**

- Jeder Zustand steht als Wort im Sheet oder in der Liste: Art, Grund, „Maßnahme gesetzt“, „Gesperrt“, „Ohne eigenen Nachweis“, „Hier hilft gerade keine Maßnahme.“, „Netz holt auf“, die Prognose-Stufe.
- Kein Zustand hängt an Farbe allein. Prognose (gestrichelt) und Nachweis (durchgezogen, V-Kerbe) bleiben in Graustufen unterscheidbar.
- Deuteranopie: Blattgrün `#5CC86C` gegen Messing liegt bei 1,05:1; abgesichert über Strichelung und eigene Bahn mit 4 dp Abstand.
- Die Schriftgröße schrumpft im Sheet nicht.

**Geltende Grundsätze:** Art Bible Abschnitt 1 (Visuelle Regel, Prinzipien 2 und 3), Abschnitt 2 (Brennpunkt mit Prognose, Engpass, Nachweis, Unterscheidung auf einen Blick), Abschnitt 3 (Formtabelle der Netzzeichen, Knochenweiß-Familie, Platzwahl, UI-Formgrammatik), Abschnitt 4 (Messing nur gestrichelt, Grenzwerte, Farbfehlsicht). Keine Ausnahme zur Art Bible; nötige Ergänzungen stehen unter Open Questions.

## Game Feel

**Gefühlsziel:** Abwägen mit der Hand am Hebel (Art Bible, Brennpunkt mit Prognose). Der Blick wird eng, ohne Druck. Nichts drängt: Ein Brennpunkt läuft nie ab, und es gibt keinen Zähler, der herunterläuft (Säule 4).

| Moment | Ziel | Startwert |
| ---- | ---- | ---- |
| Tipp auf Brennpunkt (Liste oder Karte) bis Sheet und Fokus stehen | unmittelbar | höchstens 100 ms bis zum ersten Bild des Sheets, Fokus-Übergang 200 ms |
| Prognose je Maßnahme | erscheint ohne Warten, darf nachreifen | Stufe innerhalb des Prognose-Budgets (unter 100 ms auf günstigem Gerät, Systemindex High-Risk); dauert es länger als 150 ms, steht „wird gerechnet“ an der Stelle der Stufe, ohne Spinner |
| Wahl einer Maßnahme | die Karte antwortet am selben Ort | Messing-Strich erscheint, sobald die Prognose den ersten Messpunkt erreicht hat, ohne Platzhalter-Strich; davor steht ab 150 ms „wird gerechnet“ (Prognose, Game Feel) |
| Bestätigen | fest, nicht feierlich | Knopf sofort gesperrt (Druckzustand); „Wird gesichert“ erst nach `sichern_verzug_ms` (Startwert 100 ms, data file, Besitzer Entscheidungs-Oberfläche), damit ein schnelles Sichern nicht flackert. Kein Tipp-Echo: Die Antwort ist der Zustand selbst, auch bei einer Ablehnung bewegt sich nichts (Entscheidungs-Oberfläche, Game Feel; UX-Spec `brennpunkt.md`, K2/K3, Entscheidung des Nutzers 2026-12-06; `investieren.md`, IV1/IV2, Entscheidung des Nutzers 2026-12-08) |
| Natürlicher Stopp | ruhiger Abschluss | Ist alles bearbeitet oder ohne Maßnahme, zeigt die Liste „Alles bearbeitet. Das Netz läuft.“; kein Sound, keine Animation |

- Einhändig: Liste, Sheet, Maßnahmen und Knöpfe liegen im unteren Daumenbereich; jedes Ziel misst mindestens 44 dp (Säule 2).
- Eine Maßnahme ist mit zwei Tipps gegeben (wählen, bestätigen). Es gibt keine Bestätigungs-Rückfrage, weil jede Maßnahme kostenlos ist und sich mit einer neuen Maßnahme zurücknehmen lässt (Regel 14, Edge Cases).
- Wischen nach unten schließt das Sheet ohne Wirkung.

## UI Requirements

`ux-designer` nicht konsultiert — Lean-Modus. Vor der Produktion von Hand prüfen.

Das System besitzt die Inhalte von Brennpunktliste und Brennpunkt-Sheet; die verbindliche Form legt die UX-Spezifikation fest (Entscheidungs-Oberfläche, Karte und Netzdarstellung).

**Abläufe**

| Ablauf | Inhalt | Kommando |
| ---- | ---- | ---- |
| Brennpunkte ansehen | Liste mit höchstens `brennpunkt_max` Einträgen: Ort, Art als Wort, Zusatz „Maßnahme gesetzt“ oder „Hier hilft gerade keine Maßnahme“; darunter „und N weitere“. Erreichbar über einen Knopf im Daumenbereich der Karte und beim Öffnen nach dem Zeitraffer | keines |
| Brennpunkt öffnen | Tipp auf Listeneintrag oder auf den Ort auf der Karte: Fokus und Bottom Sheet mit Titel, Beleg-Zeile, bis zu `massnahmen_je_brennpunkt` Maßnahmen mit Prognose, Knopfzeile mit dem Verweis auf Investitionen links und „Maßnahme bestätigen“ rechts (UX-Spec `brennpunkt.md`, K6, Entscheidung des Nutzers 2026-12-07) | keines |
| Maßnahme geben | Maßnahme wählen (Umriss 3 dp in Knochenweiß, keine Füllung; UX-Spec `brennpunkt.md`, K4, Entscheidung des Nutzers 2026-12-07), Prognose auf Karte und im Sheet, „Maßnahme bestätigen“ | `takt_setzen`, `schiffszahl_setzen` oder `grundsatz_setzen` |
| Verweis folgen | „Kai bauen“, „Schiff kaufen“, „Direkte Linie planen“ und „Größere Klasse“ öffnen den Ablauf von Investitionen und Netzstile vorbelegt (Investitionen und Netzstile UI-2, UI-3); der Brennpunkt bleibt in der Liste | keines (Investitionen) |
| Grundsätze-Blatt | bleibt wie in Engpass und Grundsätze; jeder Wechsel dort ist eine Maßnahme und zeigt Prognose und den Hinweis „Ohne eigenen Nachweis“ wie das Sheet (Regel 1) | `grundsatz_setzen` |

**Anzeige aus der Lesesicht**

| Feld | Anzeige | Sonderfall |
| ---- | ---- | ---- |
| Titel | „Rotterdam · Engpass · Kai“, „Hamburg · Frachtberg · Linie Nord“, „Linie Süd · Hinkt“, „Linie West · Fährt fast leer“ | Engpass mit zwei Gründen: schwererer Grund zuerst („Kai und Umstieg“) |
| Beleg-Zeile Frachtberg | „Für Linie Nord warten 210 TEU“ | |
| Beleg-Zeile Linie aus dem Takt | „Soll 6 h, Ist 12 h“ mit `ist_abstand_h` | `unterbesetzt`: „Takt ist schon der längste“ |
| Beleg-Zeile leere Linie | „Schiffe in Fahrt zu N % gefüllt“ mit N = `rund_div(fuellung_pm, 10)` | |
| Beleg-Zeile Engpass | übernimmt die Zeilen aus Engpass und Grundsätze (Stau seit, Umsteiger) | |
| Maßnahme Schiffszahl | „Linie Nord: 1 Schiff mehr“ oder „1 Schiff weniger“ | gesperrt: „Kein freies Schiff“ im Feld; der Verweis „Schiff kaufen ›“ steht in der Knopfzeile (K6) |
| Maßnahme Takt | „Linie Nord: Takt 12 h statt 6 h“ | |
| Maßnahme Grundsatz | Name der Wahl aus Engpass und Grundsätze („Kurz laden“, „Direkte Fracht zuerst“) im zweizeiligen Feld | |
| Satz zur Folge | Satz zur Folge der gewählten Grundsatz-Maßnahme (Engpass und Grundsätze) als Lesezeile im Kopf über der N18-Warnung, nicht im Feld (UX-Spec `brennpunkt.md`, UR9, Entscheidung des Nutzers 2026-12-09) | nur bei gewählter Grundsatz-Maßnahme |
| Prognose | Stufe als Wort aus der Prognose | über 150 ms: „wird gerechnet“ |
| Hinweis Nachweis | „Ohne eigenen Nachweis: In diesem Fenster laufen schon N Maßnahmen.“ mit N = `eingriffe_nachweis_max`, als unterste Lesezeile des Kopfs direkt über `daumen_oben`, unter der N18-Warnung (K5, UR8) | nur bei erreichter Grenze |
| Knopf | „Maßnahme bestätigen“; gesperrt ohne Wahl | nicht Live: „Netz holt auf“ |

Zustände erscheinen immer als Wort. Ablehnungstexte gehören dem besitzenden System (Liniennetz und Takt, Schiffe und Reisen, Engpass und Grundsätze); `nicht_gesichert` und `wartet_auf_sicherung` dem Kern.

**Texte** (Sprachschlüssel)

| Schlüssel | Text |
| ---- | ---- |
| `bm_titel_liste` | Brennpunkte |
| `bm_weitere` | und N weitere |
| `bm_gesetzt` | Maßnahme gesetzt |
| `bm_keine_massnahme` | Hier hilft gerade keine Maßnahme. |
| `bm_geloest` | Hier klemmt nichts mehr. |
| `bm_alles_bearbeitet` | Alles bearbeitet. Das Netz läuft. |
| `bm_bestaetigen` | Maßnahme bestätigen |
| `bm_sichern` | Wird gesichert |
| `bm_nicht_live` | Netz holt auf |
| `bm_ohne_nachweis` | Ohne eigenen Nachweis: In diesem Fenster laufen schon N Maßnahmen. |
| `bm_kein_schiff` | Kein freies Schiff |
| `bm_art_frachtberg`, `bm_art_hinkt`, `bm_art_unterbesetzt`, `bm_art_leer` | Frachtberg; Hinkt; Unterbesetzt; Fährt fast leer |

## Cross-References

**Nachzug** heißt: Ein freigegebenes GDD muss Text ändern; das geschieht nur mit eigener Freigabe des Nutzers. Alle sechs Nachzüge sind am 2026-11-13 mit Freigabe des Nutzers ausgeführt. Die GDDs mit Status „offen“ existieren noch nicht und bestätigen ihren Teil beim Schreiben.

| Dieses GDD | Bezieht sich auf | Inhalt | Status |
| ---- | ---- | ---- | ---- |
| Overview, Regeln 1 bis 4, 13, 14 | `design/gdd/simulationskern.md` Regeln 7, 8, 11 bis 15, 17 bis 19, 25 | Kommando mit Eingriffs-ID, Live-Zustand, Ablehnung, Besuch und Fenster, `eingriffe_nachweis_max`, Fork für die Prognose, Determinismus | vorhanden (Approved); Nachzug ausgeführt 2026-11-13: `kommando_pruefen` (Regel 14), Eingriff statt Maßnahme (Regel 15), Log des Besuchs in Interfaces; keine eigene Markierung |
| Regeln 5 bis 7, 9, Katalog | `design/gdd/engpass-und-grundsaetze.md` Regeln 13 und 14, Grundsätze-Blatt, Open Questions | Engpassliste mit Gründen und `schwere_pm`, `engpass_max`, wartende Schiffe je Linie, `grundsatz_setzen` | vorhanden; Nachzug ausgeführt 2026-11-13: zwei Open Questions als beantwortet markieren (Grundsatz-Wechsel ist Maßnahme, Zuordnung über den Kontrollverlauf); Prüfung über `kommando_pruefen` aufrufbar |
| Regeln 5, 6, 9, 10, Formulas | `design/gdd/liniennetz-und-takt.md` Regel 1, Lage, `takt_stufen_s`, `schiffe_bedarf`, Bezugsklasse, Open Questions | Linie aus dem Takt, Takt-Maßnahmen, `quelle` | vorhanden; Nachzug ausgeführt 2026-11-13: drei Open Questions als beantwortet markieren (`unterbesetzt`, Kosten und Zeitpunkt, Stau gegen `unterbesetzt`); Prüfung über `kommando_pruefen` aufrufbar |
| Regeln 5, 9, Formulas | `design/gdd/schiffe-und-reisen.md` | `schiffe_zugeteilt`, `zustand`, `ladung_teu`, `ausscheidend`, freie Flotte, `schiffszahl_setzen`, Umriss-Rumpf | vorhanden; Nachzug ausgeführt 2026-11-13: Prüfung über `kommando_pruefen` aufrufbar |
| Regeln 5, 10, Formulas | `design/gdd/fracht-und-nachfrage.md` Regel 14, Visual/Audio „Brennpunkte ohne Engpass“ | wartende TEU je Hafen und Ziel, erste Linie des Wegplans, Frachtpunkte, `deckel_teu`, `umstieg_grenze_teu` | vorhanden; Nachzug ausgeführt 2026-11-13: Abhängigkeitszeile für dieses System |
| Formulas | `design/gdd/weltdaten.md` | `kapazitaet` je Klasse | vorhanden; Nachzug ausgeführt 2026-11-13: Abhängigkeitszeile für dieses System |
| Overview, Regel 11 | `design/gdd/game-concept.md` Säulen 1 bis 4, Kernschleife | Brennpunkt mit Prognose, natürlicher Stopp | vorhanden |
| Visual/Audio, Game Feel, UI | `design/art/art-bible.md` Abschnitte 1 bis 4 | Brennpunkt mit Prognose, Messing nur gestrichelt, Abdeckung, Nachweis, Farbfehlsicht | vorhanden; Ergänzungen unter Open Questions |
| Dependencies | `design/gdd/systems-index.md` Zeilen 9 und 11 | Abhängigkeiten dieses Systems; Nachweis | Zeile 9 in Phase 5 dieser Session; Zeile 11 nennt dieses System nicht |
| Regeln 9, 12, Visual/Audio | Prognose | angebotene Kommandos, Fork je Maßnahme, höchstens 3 Stufen als Wort | vorhanden (`design/gdd/prognose.md`, Approved; Regeln 1, 7, 9) |
| Overview, Regeln 1, 4 | Nachweis | Definition „Maßnahme“, Eingriffs-ID, Strich bleibt bis zum Nachweis | vorhanden (`design/gdd/nachweis.md`, Approved; Regeln 1 und 6) |
| Visual/Audio, UI | Karte und Netzdarstellung, Entscheidungs-Oberfläche | Fokus, Abdeckung, Prognose-Bahn, Liste, Sheet | Approved |
| Katalog, Verweise | Investitionen und Netzstile | Kai bauen, Schiff kaufen, direkte Linie, größere Klasse | vorhanden (Approved) |
| Regel 2 | KI-Reederei | KI-Kommandos sind keine Maßnahmen; die KI nutzt die Lesesicht nicht | vorhanden (Approved) |
| Edge Cases, AC-26 | `design/gdd/zeitraffer-rueckkehr-logbuch.md` Regel 8 | Planen während des Zeitraffers: nein | vorhanden (Approved) |

## Acceptance Criteria

`qa-lead` hat mitgewirkt. Die Zahlen sind nachgerechnet, die Kriterien sind noch nicht ausgeführt, weil es noch keinen Code gibt.

**Testvoraussetzungen**

- **Netz BM-1** in `tests/fixtures/brennpunkte_und_massnahmen/`: Häfen 1 bis 6, Distanzen `W1` aus `tests/fixtures/schiffe-und-reisen/`, Kennung 99 unbekannt, Klassen K (`kapazitaet` 120) und H (300). Besitzer 1 ist der Spieler und hat die Linien A = [1, 2] (`quelle` 11), B = [2, 3] (12), C = [3, 4] (13) und D = [2, 5] (14). Besitzer 2 (KI) hat N = [5, 6] (21). Ohne andere Angabe gilt für jede Linie: `takt_stufe` 3 (21600 s), 2 zugeteilte K, `schiffe_bedarf` 3, 1 freies Schiff, Lage `im_takt`, Grundsätze im Standard.
- **Regeldaten:** `BM0` mit `brennpunkt_max` 3, `massnahmen_je_brennpunkt` 3, `frachtberg_pm` 1500, `leer_schwelle_pm` 250 und `leer_min_schiffe` 2. Dazu kommen `R1` (`takt_stufen_s` [86400, 43200, 28800, 21600], `lage_schwelle_pm` 250, Fenster 6), `S1`, `E0` (`engpass_max` 3) und `eingriffe_nachweis_max` 3.
- **Doubles für Logic-ACs:**
  - `EG-Double`: Engpassliste mit Gründen und `schwere_pm`, wartende Schiffe je Linie, geltende Grundsätze.
  - `LT-Double`: Lage, Fensterwerte, `takt_stufe`, `schiffe_bedarf`, Bezugsklasse.
  - `SR-Double`: `schiffe_zugeteilt`, Schiffe mit `zustand`, `linie`, `ladung_teu`, `ausscheidend` und freie Flotte.
  - `FN-Double`: wartend(h, z) und erste Linie je (Besitzer, h, z).
  - Jedes Kommando-Double liefert einen einstellbaren Prüfungsausgang und protokolliert die Aufrufe, auch die von `kommando_pruefen`.
  - `Kern-Double`: Zustand Live/Nachholen/Pausiert, ID-Zähler, Log des Besuchs, Fensterzählung, einstellbare Sicherungsantwort und -verzögerung.
  - `Prognose-Double`: protokolliert nur die übergebenen Kommandos.
  - `WA-Double`: Kontostand.
- **Bezeichner:** P ist die Zustandsprüfsumme, E der Fehlerzähler. Ein Brennpunkt wird als (Art, Ort) geschrieben, zum Beispiel FB(1, A) für einen Frachtberg an Hafen 1 auf Linie A.
- **Vorbehalt:** keiner; `kommando_pruefen` und das Log des laufenden Besuchs stehen im Simulationskern (Regel 14, Interfaces).
- **Testorte:** Logic in `tests/unit/brennpunkte_und_massnahmen/`, Integration in `tests/integration/brennpunkte_und_massnahmen/`. Es gibt keine `@playwright/test`-Suite. Web-Prüfungen laufen über das Plugin `playwright@claude-plugins-official`, nicht über den eingebauten Browser. Screenshots (Hochformat, iPhone 18 Pro) liegen in `production/qa/evidence/`.

**Formeln**

- **AC-1** (Logic) **GIVEN** an Hafen 2 warten 150 TEU nach 3, 90 nach 5 und 40 TEU mit „kein Weg“, und die erste Linie ist für 3 B und für 5 D, **WHEN** `wartend_hl` gelesen wird, **THEN** gilt B = 150, D = 90, A = 0. Die 40 TEU zählen nirgends.
- **AC-2** (Logic) **GIVEN** die Tabelle, **WHEN** `frachtberg_teu` und der Befund gerechnet werden, **THEN** gilt die Ergebnisspalte.

| Bezugsklasse | `frachtberg_pm` | `wartend_hl` | `frachtberg_teu` | Frachtberg | Prüfpunkt |
| ---- | ---- | ---- | ---- | ---- | ---- |
| K | 1500 | 180 / 179 | 180 | ja / nein | Schwelle `>=` |
| H | 1500 | 449 / 450 | 450 | nein / ja | Hochseefrachter |
| K, 0 Schiffe | 1500 | 180 | 180 | ja | ohne Schiffe gilt Küstenfrachter |
| H | 2000 | 600 | 600 | ja | Ladeprüfung gerade erfüllt |

- **AC-3** (Logic) **GIVEN** Linie C mit den Schiffen der Tabelle und `wartend_hl` 0 an allen Häfen von C, **WHEN** `fuellung_pm` gerechnet wird, **THEN** gilt die Ergebnisspalte.

| Schiffe in Fahrt (Klasse: `ladung_teu`) | weitere Schiffe | `fuellung_pm` | leere Linie |
| ---- | ---- | ---- | ---- |
| K: 20, K: 40 | – | 250 | nein (nicht `<`) |
| K: 20, K: 30 | – | 208 | ja |
| K: 30, H: 30 | – | 143 | ja (nach Kapazität gewichtet) |
| K: 0 | 1 K in Überführung, 1 K `ausscheidend` | – | nein (`n_fahrt` 1, keine Aussage, keine Division) |
| K: 20, K: 30 | an Hafen 3 `wartend_hl`(C) = 180 | 208 | nein (Wartebedingung) |

- **AC-4** (Logic) **GIVEN** die Tabelle, **WHEN** die Schwere gerechnet wird, **THEN** gilt die Ergebnisspalte.

| Formel | Eingabe | Ergebnis | Prüfpunkt |
| ---- | ---- | ---- | ---- |
| `schwere_frachtberg` | 360 / 180 | 2000 | Beispiel |
| `schwere_frachtberg` | 180 / 180, 181 / 180 | 1000, 1006 | Schwelle, Rundung auf |
| `schwere_leer` | `fuellung_pm` 208 / 0 / 249 | 1168 / 2000 / 1004 | Bereich 1001 bis 2000 |
| `teil_mittel` | Summe 172800, 6 Einträge, Takt 21600 | 1067 | Beispiel |
| `teil_mittel` | Summe 162000 / 162001 | 0 / 1000 | Bedingung `>` statt `rund_div` |
| `teil_frueh` | min(Abstände) 27000 / 27001, Takt 21600 | 0 / 1000 | Bedingung `>` |
| `teil_still` | Stillstand 60000 s / 43200 s / 43201 s | 1389 / 0 / 1000 | `2 · takt_s` ist nicht `>` |
| `teil_still` | `letzte_abfahrt` = `KEINE` | 0 | keine Prüfung |
| `schwere_takt` | Teile 1067 und 1389 in verschiedenen Richtungen | 1389 | max über Richtungen und Teile |
| `teil_still` | `t_jetzt` 2^33 − 1, `letzte_abfahrt` 0, Takt 21600 | ohne Überlauf, gleich in Chromium und Safari | Grenze |

- **AC-5** (Logic, Katalog-Grenzen) **GIVEN** einen Frachtberg auf A und eine leere Linie C, **WHEN** der Katalog gelesen wird, **THEN** gilt:
  - „Takt dichter“ fehlt bei `takt_stufe` 3 und zielt bei Stufe 2 auf 3.
  - „Takt länger“ fehlt bei Stufe 0 und zielt bei Stufe 1 auf 0.
  - „+1 Schiff“ erscheint bei zugeteilt/Bedarf 2/3 mit Ziel 3 und fehlt bei 3/3 und 4/3.
  - „−1 Schiff“ erscheint bei 2 zugeteilten mit Ziel 1 und fehlt bei 1.

**Maßnahme (Regeln 1 bis 4)**

- **AC-6** (Integration) **GIVEN** BM-1 mit echtem Kern, Liniennetz, Schiffe sowie Engpass und Grundsätze, **WHEN** `takt_setzen(B, 2)` am Brennpunkt, `grundsatz_setzen(bei_stau, kurz_laden)` im Grundsätze-Blatt und `schiffszahl_setzen(A, 3)` im Linien-Panel angenommen werden, **THEN** gilt jedes Kommando als Maßnahme (Art, Besitzer 1, ID ungleich 0) und trägt genau eine eigene Eingriffs-ID. Die IDs sind drei aufeinanderfolgende Werte aus dem Kern-Zähler, und keine ID ist 0. Kein Logeintrag enthält mehr als ein Kommando.
- **AC-7** (Logic) **GIVEN** die KI (Besitzer 2) gibt `schiffszahl_setzen(N, 3)` und der Spieler `linie_kaufen`, **WHEN** das Log gelesen wird, **THEN** trägt das KI-Kommando ID 0, ist keine Maßnahme und erscheint nicht in der Liste des Spielers. `linie_kaufen` trägt eine ID, zählt zum Fenster, ist aber keine Maßnahme.
- **AC-8** (Logic) **GIVEN** das System ist geladen, **WHEN** die Kommandoregistrierung gelesen wird, **THEN** registriert dieses System 0 Kommandos. **GIVEN** `SR-Double` lehnt mit `zu_wenig_schiffe` und `LT-Double` mit `takt_unveraendert` ab, **WHEN** die Maßnahmen bestätigt werden, **THEN** zeigt das Sheet genau diese Gründe ohne eigenen Zusatzgrund, und Log, P und E bleiben unverändert.
- **AC-9** (Integration; Cross-Review D5) **GIVEN** im laufenden Fenster sind 2 Maßnahmen und 1 `linie_kaufen` angenommen, **WHEN** eine weitere Maßnahme gewählt wird, **THEN** fehlt der Hinweis „Ohne eigenen Nachweis“, weil Investitionen nicht mitzählen. Ist auch diese dritte Maßnahme angenommen und wird eine vierte gewählt, liefert die Lesesicht vor dem Bestätigen den Hinweis; die Maßnahme wird angenommen, wirkt und hat eine ID. Der Kern meldet für sie keinen Kontrollverlauf. Nach Beginn eines neuen Besuchs fehlt der Hinweis wieder. Es wird nie etwas gesperrt.

**Brennpunkte (Regeln 5 bis 8)**

- **AC-10** (Logic) **GIVEN** BM-1 mit je einem Befund, **WHEN** die Liste von Besitzer 1 gelesen wird, **THEN** gilt:
  - Ein Kai-Engpass an Hafen 3 ergibt Engpass(3).
  - `wartend_hl`(2, D) = 180 ergibt FB(2, D).
  - Lage `hinkt` auf B ergibt Takt(B).
  - Lage `unterbesetzt` auf B ergibt Takt(B).
  - `fuellung_pm` 208 auf C ergibt Leer(C).
  - Lage `wird_gemessen` und `im_takt` ergeben keinen Brennpunkt.
- **AC-11** (Logic, Verdeckung) **GIVEN** jeder Fall einzeln, **THEN** gilt:
  - Engpass an Hafen 2 und `wartend_hl`(2, A) = 200 ergeben nur Engpass(2).
  - B mit `hinkt` und `fuellung_pm` 100 ergibt nur Takt(B).
  - B mit `unterbesetzt` und 1 Schiff von B in der Kai-Warteschlange an Hafen 3, der Kai-Engpass ist, ergibt Engpass(3) und keinen Takt(B).
  - B mit `unterbesetzt` und 1 Schiff von B in der Kai-Warteschlange an Hafen 3, der Stau dauert aber erst `stau_dauer_s` − 1 Sekunden, ergibt Takt(B) und keinen Engpass(3).
  - Engpass an Hafen 3, `wartend_hl`(3, C) = 180 und `fuellung_pm`(C) 208 ergeben Engpass(3), aber weder FB(3, C) noch Leer(C). Der verdeckte Frachtberg sperrt also die leere Linie.
- **AC-12** (Logic) **GIVEN** die Befunde Engpass(3), FB(1, A) mit 2000, Leer(C) mit 1168, FB(5, D) mit 1067 (`wartend_hl` 192) und Takt(B) mit 1067, **WHEN** die Liste gelesen wird, **THEN** meldet sie Engpass(3), FB(1, A), Leer(C) und die Gesamtzahl 5. Auf Rang 4 steht FB(5, D) vor Takt(B), weil bei Gleichstand die Art entscheidet. Bei zwei Engpässen aus `EG-Double` gilt deren Reihenfolge, auch wenn ein Frachtberg schwerer ist. Bei Gleichstand in Schwere und Art entscheidet die kleinere Hafenkennung, dann die kleinere `quelle`. Liegen an Hafen 2 die Linien B und D beide über der Schwelle, entstehen FB(2, B) und FB(2, D).
- **AC-13** (Logic, Zustände) **GIVEN** die Lage aus AC-12, **WHEN** Engpass(3) wegfällt, **THEN** rückt FB(5, D) auf Rang 3, und die Gesamtzahl ist 4.
- **AC-14** (Integration) **GIVEN** FB(1, A) liegt 30 Spieltage unverändert, **WHEN** die Liste täglich gelesen wird, **THEN** bleibt der Brennpunkt gemeldet, und Kontostand, P-Verlauf und Log sind gleich wie in einem Lauf ohne Lesungen. **WHEN** die Ladung ohne Maßnahme unter 180 TEU fällt, **THEN** ist er bei der nächsten Lesung weg.

**Maßnahmen am Brennpunkt (Regeln 9 und 10)**

- **AC-15** (Logic) **GIVEN** jeder Brennpunkt mit allen Einträgen gültig, **WHEN** der Katalog gelesen wird, **THEN** gilt die Tabelle in genau dieser Reihenfolge.

| Brennpunkt (Fixture) | Katalog | Verweis |
| ---- | ---- | ---- |
| Engpass Kai an Hafen 3; wartend 2 Schiffe von B und 1 von C; B auf Stufe 3, C auf Stufe 2 | `schiffszahl_setzen(B, 1)`, `takt_setzen(B, 2)`, `grundsatz_setzen(bei_stau, kurz_laden)` | Kai bauen |
| Engpass Umstieg an Hafen 2; `wartend_hl` A 100, B 300, D 300 | `schiffszahl_setzen(B, 3)`, `takt_setzen(B, …)` dichter, `grundsatz_setzen(beim_laden, direkt)` | direkte Linie |
| FB(1, A), Stufe 2 | `schiffszahl_setzen(A, 3)`, `takt_setzen(A, 3)` | Schiff kaufen |
| Takt(B) `hinkt`, Stufe 2 | `schiffszahl_setzen(B, 3)`, `takt_setzen(B, 1)` | Schiff kaufen |
| Takt(B) `unterbesetzt`, Stufe 0 | nur `schiffszahl_setzen(B, 3)` | Schiff kaufen |
| Leer(C), Stufe 2 | `schiffszahl_setzen(C, 1)`, `takt_setzen(C, 1)` | keiner |

   Für die Umstieg-Zeile braucht „dichter“ eine Stufe unter 3; das Fixture setzt B dafür auf Stufe 2, sodass das Ziel 3 ist. Bei Gleichstand von B und D gewinnt B mit der kleineren `quelle`. Mit `kurz_laden` beziehungsweise `direkt` als geltendem Grundsatz fehlt der dritte Eintrag. Kein Katalog enthält das Fach `am_kai`. Bei `massnahmen_je_brennpunkt` 2 enden die Kataloge nach dem zweiten Eintrag.
- **AC-16** (Logic) **GIVEN** an Hafen 3 hat der Kai-Grund die Schwere 1500 und der Umstieg 1300, **THEN** gilt der Kai-Katalog. Sind beide 1300, gilt ebenfalls der Kai-Katalog. Bei Umstieg 1600 gilt der Umstieg-Katalog.
- **AC-17** (Logic) **GIVEN** FB(1, A) mit 2/3 Schiffen und `SR-Double` lehnt `schiffszahl_setzen(A, 3)` mit `zu_wenig_schiffe` ab, **THEN** steht der Eintrag im Zustand Gesperrt mit Verweis auf Schiff kaufen. Kein Kommando erreicht den Kern. Lehnt das Double mit einem anderen Grund ab, fehlt der Eintrag. Die Prüfung läuft über `kommando_pruefen` ohne Wirkung; Log und P bleiben unverändert. Der gesperrte Eintrag geht nicht an das `Prognose-Double` und zählt zu `massnahmen_je_brennpunkt`. Hat ein Brennpunkt nur gesperrte Einträge, gilt er für den natürlichen Stopp als ohne gültige Maßnahme.
- **AC-18** (Logic) **GIVEN** jeder Fall einzeln, **THEN** gilt:
  - Ein Umstieg-Engpass an Hafen 2 mit `wartend_hl` 0 für alle Linien bietet nur `grundsatz_setzen(beim_laden, direkt)` und den Verweis.
  - Ein Kai-Engpass, in dessen Warteschlange nur Schiffe ohne Linie stehen, bietet nur den Grundsatz und den Verweis.
  - Ist auch der Grundsatz schon gesetzt, zeigt die Lesesicht „keine gültige Maßnahme“.

**Bearbeitet, Prognose, Determinismus, Kosten (Regeln 11 bis 14)**

- **AC-19** (Logic) **GIVEN** Engpass(3) mit Kai-Katalog, ein Kai-Engpass an Hafen 5 und Takt(B), **WHEN** im Besuch `grundsatz_setzen(bei_stau, kurz_laden)` angenommen wird, **THEN** tragen beide Engpässe „Maßnahme gesetzt“, Takt(B) nicht. **WHEN** zusätzlich `takt_setzen(B, 2)` angenommen wird, **THEN** ist auch Takt(B) bearbeitet, und der natürliche Stopp ist erreicht. Im nächsten Besuch sind alle drei wieder gemeldet, solange ihre Bedingung gilt. Der Zustand Bearbeitet steht nicht im Zustandsschlüssel. Eine angenommene `schiffszahl_setzen(B, 1)` bearbeitet Takt(B) ebenfalls, obwohl der Katalog sie nicht anbietet.
- **AC-20** (Logic) **GIVEN** FB(2, B) und Takt(B) bieten beide `schiffszahl_setzen(B, 3)`, **WHEN** die Maßnahme an FB(2, B) bestätigt wird, **THEN** sind beide bearbeitet, und am Takt(B) fehlt der Eintrag nach der neuen Lesung.
- **AC-21** (Logic) **GIVEN** jeder Fall einzeln, **THEN** gilt:
  - Ohne eigene Linie gibt es 0 Brennpunkte, und der Stopp ist sofort erreicht.
  - Gibt es nur Brennpunkte mit „keine gültige Maßnahme“, ist der Stopp ebenfalls erreicht.
  - Gibt es einen gemeldeten Brennpunkt mit gültiger Maßnahme, ist der Stopp nicht erreicht.
- **AC-22** (Logic) **GIVEN** BM-1 mit drei Brennpunkten, **WHEN** die Liste geöffnet wird, **THEN** erhält das `Prognose-Double` 0 Aufrufe. **WHEN** FB(1, A) geöffnet wird, **THEN** erhält es genau die angebotenen Kommandos mit absolutem Ziel, also `schiffszahl_setzen(A, 3)` und nie „+1“. Dieses System rechnet dabei keinen Verlauf.
- **AC-23** (Integration) **GIVEN** BM-1 mit allen Befundarten über echte Systeme, 10 Tage, **WHEN** der Lauf zweimal headless läuft, einmal mit umgekehrter Einfügefolge gleichzeitiger Ereignisse, und nach jedem Ereignis 1000 Lesungen stattfinden, **THEN** sind Listen, Kataloge, Log und P bitgleich. Das System zieht 0 Zufallswerte, plant 0 Ereignisse und schreibt keinen Zustandsschlüssel. E ist 0. Dasselbe gilt im Web-Build in Chromium und Safari.
- **AC-24** (Integration) **GIVEN** Live, **WHEN** in derselben Spielsekunde `takt_setzen(A, 2)` und `schiffszahl_setzen(C, 1)` bestätigt werden, **THEN** werden beide angenommen, und `WA-Double` meldet keine Buchung. Unmittelbar danach wird `takt_setzen(A, 3)` angenommen (Rücknahme). Alle drei haben verschiedene IDs.

**Bestätigen und Kern (Edge Cases)**

- **AC-25** (Logic) **GIVEN** Takt(B) mit Angebot `schiffszahl_setzen(B, 3)`, **WHEN** B vor dem Bestätigen schon 3 Schiffe hat, **THEN** kommt `soll_unveraendert` des besitzenden Systems, und der Katalog wird neu gelesen. Das gilt entsprechend für `takt_unveraendert` und `wahl_unveraendert`.
- **AC-26** (Logic) **GIVEN** der Kern ist in Nachholen, Pausiert beziehungsweise Zeitraffer, **WHEN** die Liste und ein Sheet gelesen werden, **THEN** sind beide lesbar, und „Maßnahme bestätigen“ ist mit dem Grund „Netz holt auf“ gesperrt. Kein Kommando erreicht den Kern. Ein trotzdem eintreffendes Kommando lehnt der Kern mit `nicht_live` ab.
- **AC-27** (Logic) **GIVEN** das `Kern-Double` sichert mit 300 ms Verzögerung, **WHEN** zweimal getippt wird, **THEN** geht genau ein Kommando hinaus. Ein per Test-Hook eingeschleustes zweites Kommando wird mit `wartet_auf_sicherung` abgelehnt. **GIVEN** die Antwort `nicht_gesichert`, **THEN** bekommt die Maßnahme keine ID, wirkt nicht, und das Sheet bleibt mit derselben Wahl offen und zeigt den Text des Kerns am Knopf.
- **AC-28** (Integration) **GIVEN** FB(1, A) mit Bezugsklasse K und 300 TEU wartend, **WHEN** die Mehrheit der Schiffe von A auf H wechselt, **THEN** steigt die Schwelle von 180 auf 450, und der Frachtberg verschwindet ohne abgebaute Ladung. Beim Rückwechsel erscheint er wieder.
- **AC-29** (Integration) **GIVEN** FB(2, B), **WHEN** B aufgelöst wird, **THEN** trägt B keinen Brennpunkt mehr, und die Ladung zählt nach dem neuen Wegplan, gegebenenfalls als „kein Weg“ zu keiner Linie.
- **AC-30** (Logic) **GIVEN** BM-1 mit Befunden bei beiden Besitzern, **WHEN** die Lesesicht für Besitzer 2 gelesen wird, **THEN** enthält sie nur Brennpunkte von N, und die Liste von Besitzer 1 ist unverändert.

**UI und Visual**. Alle Prüfungen laufen über `playwright@claude-plugins-official`. Die Screenshots werden aufbewahrt.

- **AC-31** (UI) **GIVEN** die Lage aus AC-12, **WHEN** `bm-brennpunktliste.png` entsteht, **THEN** zeigt sie genau Engpass(3), FB(1, A) und Leer(C) in dieser Reihenfolge, dazu „und 2 weitere“. Die Liste liegt im unteren Daumenbereich, jede Zeile misst mindestens 44 dp. Ein bearbeiteter Brennpunkt trägt „Maßnahme gesetzt“ (`bm-liste-bearbeitet.png`).
- **AC-32** (UI) **GIVEN** FB(1, A) mit gesperrtem „+1 Schiff“ (AC-17) und 3 Maßnahmen im Fenster, **WHEN** das Sheet geöffnet und „Takt dichter“ gewählt wird (`bm-sheet-brennpunkt.png`), **THEN** gilt:
  - Der gesperrte Eintrag ist nicht wählbar; der Verweis „Schiff kaufen ›“ steht in der Knopfzeile (K6).
  - Der gewählte Eintrag trägt einen Umriss von 3 dp in Knochenweiß ohne Füllung (K4) und zeigt in seiner zweiten Zeile die Prognose des Doubles; der Knopf „Maßnahme bestätigen“ ist bedienbar.
  - „Ohne eigenen Nachweis“ steht als unterste Lesezeile des Kopfs (K5).
  - Der Verweis auf Investitionen ist sichtbar.
  - Das erste Bild des Sheets steht höchstens 100 ms nach dem Tipp, der Messing-Strich im ersten Bild, nachdem das Prognose-Double den ersten Messpunkt geliefert hat; vorher gibt es keinen Strich (Performance-Marken; Prognose, Game Feel). Beim gesperrten Eintrag steht der Name mit 40 % Deckkraft und der Grund voll in Knochen-Zwei, ohne Strichmuster (K6).
- **AC-33** (UI) **GIVEN** die drei Sonderlagen, **WHEN** `bm-nichts-mehr.png`, `bm-keine-massnahme.png` und `bm-netz-holt-auf.png` entstehen, **THEN** gilt:
  - Das erste Sheet zeigt „Hier klemmt nichts mehr.“; Felder, Verweise und Primärknopf sind gesperrt, und kein Kommando erreicht den Kern (K7; Entscheidungs-Oberfläche AC-27).
  - Das zweite zeigt nur „Hier hilft gerade keine Maßnahme.“ und den Verweis.
  - Das dritte zeigt den gesperrten Knopf mit „Netz holt auf“.
- **AC-34** (UI) **GIVEN** die Liste ist offen, **WHEN** per Test-Hook ein neuer Brennpunkt entsteht, **THEN** ändert sich die angezeigte Liste nicht. Sie aktualisiert sich erst beim Schließen eines Sheets, beim erneuten Öffnen oder nach einer angenommenen Maßnahme (`bm-liste-aktualisiert.png`).
- **AC-35** (Visual) **GIVEN** die Lage aus AC-12, **WHEN** `bm-karte-ruhe.png` und nach dem Öffnen von FB(1, A) `bm-karte-fokus.png` entstehen, **THEN** gilt:
  - Im Ruhebetrieb zeigt die Karte kein eigenes Brennpunkt-Zeichen; nur Engpass(3) trägt die Engpass-Marke.
  - Im Fokus liegt Petrol `#0C3440` mit 70 % Deckkraft nur über den Netz-Ebenen; Küste und Land sind unverändert. Hafen 1 und die ganze Route A bleiben frei.
  - Ohne Wahl gibt es kein Messing. Nach der Wahl liegt eine Messing-Strichelung 6 dp an, 4 dp aus auf eigener Bahn 4 dp neben Route A.
  - Bei reduzierter Bewegung erscheint nur das Schlussbild.
- **AC-36** (UI) **GIVEN** das `Kern-Double` sichert mit 50 ms beziehungsweise 300 ms, und das `Prognose-Double` antwortet nach 200 ms, **WHEN** eine Maßnahme gewählt und bestätigt wird, **THEN** zeigt der Eintrag ab 150 ms „wird gerechnet“ ohne Spinner. „Wird gesichert“ erscheint bei 50 ms nie und bei 300 ms ab `sichern_verzug_ms` (100 ms). Der Knopf ist ab dem Tipp gesperrt. Nach der Annahme ist das Sheet offen, das Feld trägt „Maßnahme gesetzt“, und die Wahl ist aufgehoben. **GIVEN** das `Kern-Double` lehnt mit einem Grund ab, **THEN** steht der Grund als Satz am Eintrag, die Wahl bleibt, und kein Element bewegt sich (K1–K3; Entscheidungs-Oberfläche AC-16).

**Regeldaten**

- **AC-37** (Logic) **GIVEN** gültige Regeldaten `BM0`, **WHEN** Regeldaten mit `frachtberg_pm` 2001 beziehungsweise mit `brennpunkt_max` 4 bei `engpass_max` 3 geladen werden, **THEN** werden sie abgelehnt, ein Ladefehler wird gemeldet, und `BM0` bleibt gültig. Mit `frachtberg_pm` 2000 und `brennpunkt_max` 3 werden sie angenommen.
- **AC-38** (Logic, Regel 11, Cross-Review S3-a) **GIVEN** ein gemeldeter Kai-Engpass an Hafen 2 und ein gemeldeter Frachtberg an Hafen 3, **WHEN** im selben Besuch `kai_kaufen(2, 2)` und `linie_kaufen([3, 4])` angenommen werden, **THEN** sind beide Brennpunkte Bearbeitet und tragen „Maßnahme gesetzt“. **GIVEN** stattdessen `kai_kaufen(4, 2)`, **THEN** bleiben beide Gemeldet. `schiff_kaufen` allein setzt nichts; erst `schiffszahl_setzen` auf die Ziel-Linie zählt wie bisher.

## Open Questions

| Frage | Verantwortlich | Ziel |
| ---- | ---- | ---- |
| Nachzüge im Simulationskern, in Engpass und Grundsätze, Liniennetz und Takt, Schiffe und Reisen, Fracht und Nachfrage sowie Weltdaten | Nutzer, je GDD einzeln freigegeben | Ausgeführt am 2026-11-13, soweit freigegeben (Blocker 1 und 2 des Design-Reviews); Stand je GDD in Cross-References |
| Systemindex Zeile 11: Nachweis hängt von diesem System ab (Definition „Maßnahme“), die Zeile nennt es nicht | Nachweis, `/map-systems` | Beim GDD Nachweis |
| Art Bible ergänzen: (1) Linie aus dem Takt im Abschnitt „Brennpunkt mit Prognose“ und genaue Zuordnung der Kartenbelege; (2) Abdeckung 70 % nur über den Netz-Ebenen, weicher Rand 16 dp (entschieden); (3) Ort der Prognose für `grundsatz_setzen` (beantwortet: offener Bogen um den Hafen, Prognose und Karte); (4) bestätigte Strichelung bleibt bis zum Nachweis (entschieden); (5) Form für die Richtung einer Prognose (beantwortet: Strichelung bei Plus, Strich-Punkt bei Minus, Prognose); (6) Umriss-Rumpf nur für „außerhalb des Takts“; (7) Abschnitt 7 UI/HUD | `art-director`, Nutzer | Vor Karte und Netzdarstellung |
| Bestätigen Prognose und Nachweis, dass die Strichelung bis zum Nachweis stehen bleibt und dass die Prognose höchstens 3 Stufen hat? | Prognose, Nachweis | Beantwortet 2026-11-21: ja; Prognose Regeln 7 und 14, Nachweis Regel 13 |
| Passen `massnahmen_je_brennpunkt` (3) Forks in das Prognose-Budget von unter 100 ms auf dem günstigen Gerät? | Prognose, Spike | Prüfpunkt A |
| Darf während des Zeitraffers schon geplant werden (wählen ohne Bestätigen)? | Zeitraffer | Beantwortet 2026-11-21: nein, im Lauf gibt es keine Eingabe (Zeitraffer, Rückkehr, Logbuch, Regel 8) |
| „Größere Klasse“ am Umstieg-Engpass hat kein Kommando; gibt es einen Klassenwechsel als Investition? | Investitionen und Netzstile | Beantwortet: kein Umrüsten; „Größere Klasse“ ist der Kauf eines Hochseefrachters mit `schiff_kaufen` (Investitionen und Netzstile Regel 14) |
| Stimmen `frachtberg_pm` 1500 und `leer_schwelle_pm` 250 im Spiel: meldet sich der Frachtberg rechtzeitig, flattert die leere Linie nicht? | Spieltest | Prüfpunkt A |
| Ein neutraler Bedienton je angenommenem Spielerbefehl, systemweit einheitlich? | `audio-director` | Bei Audio |
| Form von Brennpunktliste und Brennpunkt-Sheet | `/ux-design` | Vor den Epics |
