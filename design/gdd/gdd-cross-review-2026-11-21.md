# Cross-GDD Review Report

- **Datum:** 2026-11-21
- **Skill:** `/review-all-gdds` (full)
- **GDDs geprüft:** 20 von 20 vorhandenen
- **Nicht gelesen:** keins. Gelesen wurde nach Abschnitten. Die Lücken stehen unter „Abdeckung und Abweichungen“.
- **Fokus:** full, also Konsistenz, Design-Theorie und Szenarien
- **Geprüfte Systeme:** Simulationskern, Weltdaten, Liniennetz und Takt, Fracht und Nachfrage, Schiffe und Reisen, Engpass und Grundsätze, Wirtschaft und Abrechnung, Spielstand, Brennpunkte und Maßnahmen, Prognose, Nachweis, Investitionen und Netzstile, KI-Reederei, Ereignisse (klein), Karte und Netzdarstellung, Zeitraffer/Rückkehr/Logbuch, Entscheidungs-Oberfläche, Reederei-Identität, Einstieg, Test-Messung
- **Säulen:** aus `design/gdd/game-concept.md`, denn ein eigenes `game-pillars.md` gibt es nicht.
- **Registry:** `design/registry/entities.yaml` dient als Vergleichsbasis.

## Abdeckung und Abweichungen vom Skill

Die 20 GDDs umfassen zusammen 1,4 MB. Die Abschnitte passen deshalb nicht als Text in einen Agenten-Prompt. Abweichend vom Skill lief der Review so:

- **Phase 2 auf fünf Agenten verteilt.** Jeder Agent (game-designer) prüfte einen Ausschnitt:
  - Fundament
  - Kernkette
  - Entscheiden und Messen
  - Wachsen und Gegenspieler
  - Darstellung
- **Arbeitsweise der Agenten.** Jeder las die Abschnitte selbst mit `offset/limit` und prüfte Verweise in die übrigen GDDs per Grep.
- **Prüfung 2a.** Die Gegenseitigkeit der Abhängigkeiten hat der Koordinator selbst per Skript geprüft.
- **Phasen 3 und 4.** Dafür lief je ein eigener Agent.
- **Gegenprüfung.** Jeden Befund mit BLOCKING hat der Koordinator gegen den Wortlaut der Datei geprüft.

Jeder Agent hat gemeldet, welche Abschnitte er gelesen hat. Nicht oder nur stichprobenhaft geprüft wurden:

- Wirtschaft: AC-19 und folgende
- Brennpunkte: Formeln, Tuning Knobs und ACs im Detail
- Prognose: ACs im Detail
- Entscheidungs-Oberfläche: Formeln sowie Visual/UI
- Zeitraffer: Formeln F1–F8
- Karte: Visual und Game Feel
- Liniennetz: Visual und UI
- Einstieg: Open Questions
- Ereignisse: Visual und UI
- Simulationskern: Formeln der Klassen A und B im Einzelnen

Eine Balance-Prüfung gegen Daten war nicht möglich. `assets/data/` ist leer (NOT ASSESSED, keine Daten). Verglichen wurden nur Werte zwischen den GDDs und der Registry.

---

## Konsistenz

### Blocking (vor der Architektur zu lösen)

#### K1 Nachweis: drei verschiedene Zeitpunkte für Bereit → Gesehen

Dies ist Schwerpunkt 1 des Auftrags. Der Widerspruch wirkt über das GDD hinaus.

`nachweis.md` nennt drei Zeitpunkte:

- **A, beim Öffnen:** Zeile 77 „→ Gesehen beim ersten Öffnen danach“, dazu AC-38 (Zeile 674) und AC-56 Teil 1 (Zeile 698).
- **B, im Auslöser der Folge:** Zeile 365 „0. Auslöser | Übergang Bereit → Gesehen“ und Zeile 383 „Schritte 1 bis 3 laufen sofort; der Nachweis ist ab dann Gesehen“.
- **C, am Ende des Schließens:** Zeile 384 „der Zustand bleibt Bereit, bis die Karte das Schließen gezeigt hat“.

Dazu kommt ein zweiter Widerspruch. Die Zustandstabelle (Zeile 77) zeigt für Bereit „Linie mit Kerbe“. Nach den Zeilen 366 und 384 sowie AC-62b (Zeile 710) steht in Bereit aber noch die Strichelung.

Wer auf welchen Zeitpunkt baut:

- **Einstieg** baut ausdrücklich auf B. Belege: Regel 9 (`einstieg.md:82` „Nachweis wechselt schon im Auslöser nach Gesehen“), der Edge Case in Zeile 160, AC-9, AC-19 und der Registry-Wert `einstieg_nachweis_warten_ms` 2 000 ms („nach Nachweis → Gesehen“).
- **Logbuch** lässt die Folge nach dem Halbblatt laufen (`zeitraffer-rueckkehr-logbuch.md:251`, AC-30). Siehe auch S1.
- **Karte** liest „Bereit oder Gesehen“ als einen einzigen Fall (Zeilen 120, 367 und 512).
- **Test-Messung** hängt nicht am Zeitpunkt (Regel 5, AC-21).

Lesart C hat ein eigenes Risiko. „Schließen gezeigt“ ist ohne Animation nicht definiert. Das betrifft diese Fälle:

- reduzierte Bewegung (Zeile 374)
- Bahn außerhalb des Ausschnitts (Zeile 375)
- Tipp auf das Schlussbild (Zeile 373)
- Fenster nur mit Kaikauf (Zeile 345)
- nur „nicht ermittelt“ (Zeile 369)
- aufgelöste Linie (Zeile 342)

In diesen Fällen bliebe ein Fenster dauerhaft Bereit, und Einstieg Teil 2 bliebe gesperrt.

Die Optionen (die Entscheidung liegt beim Nutzer):

- **(a) Gesehen ab Schritt 0.** Das ist die kleinste Änderung; Einstieg und Logbuch stimmen damit schon.
  - Zeile 77, neuer Wortlaut: „Bereit | Ergebnis liegt vor, Folge noch nicht gezeigt | Strichelung in Stufe `sp` (ohne Vorstrich: nichts) | → Gesehen im Auslöser der Folge (Visual/Audio, Schritt 0), auch wenn die Folge ohne Animation endet“
  - Zeile 384, Spalte Liste: „der Zustand bleibt Bereit, bis die Folge beginnt“
  - AC-38 und AC-56 Teil 1: „Öffnen“ wird zu „Beginn der Folge“.
- **(b) Gesehen erst am Schlussbild.** Das ist Option (a) aus dem Einstieg-Review-Log, Zeile 199.
  - Schritt 0 wird zu „Beginn der Folge (Zustand bleibt Bereit)“.
  - Neuer Schritt 4: „Übergang Bereit → Gesehen, sobald das Schlussbild aller Bahnen des Fensters steht; ohne Animation (reduzierte Bewegung, Tipp, Bahn außerhalb, keine Bahn, nur ‚nicht ermittelt‘) im selben Bild wie der Auslöser“.
  - Nachzug an Einstieg: Die 2 000 ms entfallen, und die Registry wird angepasst.
- **(c) Eigener Zustand „Schließt“** zwischen Bereit und Gesehen.
  - Einstieg liest dann „kein Nachweis in Bereit oder Schließt“.
  - Die Karte zeichnet nach dem Zustand.
  - Betroffen sind Nachweis, Einstieg, Karte, Logbuch und Registry.

#### K2 Spielstand: Die Abschnitte `logbuch` und `prognose` außerhalb der Prüfsumme sind nicht zugelassen

- `spielstand.md:35` (Regel 6) nennt genau vier eigene Abschnitte außerhalb der Prüfsumme: `log`, `verwaltung`, `messung` und `einstieg`.
- `simulationskern.md:83` (Regel 26) zählt jeden Systemschlüssel zum Simulationszustand.
- `zeitraffer-rueckkehr-logbuch.md:64` (Regel 18) legt dagegen `logbuch` als „Darstellung, kein Simulationszustand“ außerhalb der Prüfsumme ab. AC-13 verlangt das ebenfalls. Zeile 389 nennt dazu „Nachzug offen“.
- `prognose.md:70` legt die Ablage „in den Verwaltungsdaten … unter dem Schlüssel `prognose`“ ab. Zeile 343 nennt „Nachzug offen“. Nachweis liest diesen Schlüssel (`nachweis.md:55`).
- Nach `spielstand.md:54` (Regel 12) scheitert die Migration, wenn ein Abschnitt fehlt. Nur `messung` wird leer angelegt. Das Logbuch „beginnt leer“ (Zeitraffer, Zeile 258), Spielstand sieht das aber nicht vor.

Die Optionen:

- **(a)** Spielstand Regel 6 und Kern Regel 26 um `logbuch` und `prognose` erweitern. Spielstand Regel 12 bekommt einen einheitlichen leeren Anlegefall für `einstieg`, `logbuch` und `prognose`.
- **(b)** Beide als Unterschlüssel von `verwaltung` führen.
- **(c)** `logbuch` zum Simulationszustand zählen; Zeitraffer AC-13 wird dann angepasst.

#### K3 Prognose-Seed: Der Kern definiert ihn nicht

- `prognose.md:118` und `:128`: `prognose_seed` „ersetzt `welt_seed` in allen Forks des Laufs“, mit der Ereignisart `ART_PROGNOSE_SEED`. Zeile 343 nennt „Nachzug offen“.
- `simulationskern.md:82` (Regel 25) beschreibt den Fork nur als „unabhängige Kopie des Zustands“.
- Regel 9 (Zeile 51) leitet jede Ziehung aus dem Welt-Seed ab.
- KI-Reederei (Zeile 69) und Fracht verlassen sich im Fork auf den abweichenden Seed.

Die Optionen:

- **(a)** Kern Regel 25 nachziehen: Ein Fork darf einen Ersatz-Seed tragen, und `ART_PROGNOSE_SEED` wird reserviert.
- **(b)** Die Prognose rechnet ohne eigenen Seed; dann sind Prognose, KI und Fracht anzupassen.

#### K4 Karte: Zwei Leistungen, die Zeitraffer/Rückkehr/Logbuch braucht, fehlen

- Zeitraffer Regel 14 (`zeitraffer-rueckkehr-logbuch.md:51`): Das Halbblatt meldet seine Oberkante an die Karte, damit sie den Auto-Versatz anwendet.
- Zeitraffer Zeile 91 sowie die Regeln 11 und 13 erwarten von der Karte die Meldung „Ende der Einsetz-Folge“.
- Die Karte kennt beides nicht:
  - Regel 7 (`karte-und-netzdarstellung.md:39`) kennt nur die Sheet-Oberkante von 17.
  - Interactions (Zeile 125), Ruf-Eingänge (Zeile 488) und der Zustand Rückkehr-Einsetzen (Zeile 100) nennen weder die Halbblatt-Oberkante noch die Meldung.
  - Für die Rückkehr ist kein Fokus-Rechteck definiert, obwohl Zeitraffer AC-21 „Nachweisbahn über der Oberkante“ verlangt.
- Zeitraffer nennt selbst „Nachzug offen“ (Zeilen 266 und 383).

Die Optionen:

- **(a)** Nachzug an der Karte in Regel 7, Zustand Zeile 100, Interactions und Ruf-Eingänge. Fokus-Rechteck sind die Bahnen der bereiten Nachweise.
- **(b)** Zeitraffer leitet das Ende der Folge selbst aus den Dauern in Nachweis ab.

#### K5 KI-Reederei: Die Regel für eine leere Heimatregion des Spielers fehlt

Eintritt nur bei einem Regeldaten-Update, das Hafen 1 entfernt.

- `reederei-identitaet.md:152`: „Wie die KI mit leerer Heimatregion umgeht, regelt ihr GDD.“ Dazu Zeile 217 („Nachzug offen“) und OQ 5.
- `ki-reederei.md` hat dazu keine Regel. Die Heimatregion wird aber in S7 (Zeile 45), Regel 8 (Zeile 62) und AC-42 (Zeile 527) gebraucht.

Die Optionen:

- **(a)** Edge Case in KI-Reederei: „Leere Heimatregion = keine Region wird nachrangig behandelt.“
- **(b)** Eine Ladeprüfung verbietet, den Heimathafen zu entfernen.
- **(c)** Reederei-Identität setzt einen Ersatzwert.

### Systematischer Befund: Nachzüge in Approved GDDs nicht ausgeführt

K2, K3, K4 und K5 haben eine gemeinsame Ursache. Ein GDD hat einen Nachzug an einem anderen, bereits Approved GDD angekündigt, und dieser Nachzug wurde nie eingetragen. Ausdrücklich als „Nachzug offen“ markiert sind:

| GDD | Anzahl |
|---|---|
| `zeitraffer-rueckkehr-logbuch.md` | 9 |
| `nachweis.md` | 6 |
| `reederei-identitaet.md` | 6 |
| `prognose.md` | 4 |

Die Ziele dieser Nachzüge sind Simulationskern, Spielstand, Karte, Wirtschaft, Weltdaten, Liniennetz, Schiffe und Reisen, Engpass, Investitionen, KI-Reederei und Art Bible.

Die Empfehlung lautet: alle Nachzüge in einem Sammeldurchgang abarbeiten, mit Freigabe des Nutzers je GDD.

### Warnungen

**Abhängigkeiten (2a, Schwerpunkt 2)**

Die Gegenseitigkeit der Dependencies-Tabellen wurde per Skript geprüft. Fast alle einseitigen Paare werden im Fließtext erwähnt; es fehlt dann nur die Tabellenzeile.

Ganz ohne Gegenerwähnung sind:

- Spielstand ↔ Reederei-Identität: Spielstand nennt den Abschnitt `identitaet` nirgends. Das ist zugleich ein Nachzug aus `reederei-identitaet.md:221`.
- Spielstand ↔ Schiffe und Reisen
- Spielstand ↔ Brennpunkte
- Simulationskern, Zeitraffer und Entscheidungs-Oberfläche ↔ Reederei-Identität
- Test-Messung ↔ Zeitraffer

In der Tabelle fehlen, im Fließtext aber erwähnt:

- Prognose nennt als Abnehmer weder Fracht, Engpass, KI-Reederei, Investitionen noch Ereignisse, obwohl diese Prognose als abhängig führen.
- Spielstand gibt Abschnitte an Liniennetz, Fracht, Schiffe, Engpass und Brennpunkte. Diese nennen Spielstand nicht als Abhängigen.
- Nachweis nennt Weltdaten, Liniennetz und Schiffe als Quelle. Die Gegenseite nennt Nachweis nicht.
- Entscheidungs-Oberfläche und Reederei-Identität nennen den Simulationskern als harte Quelle. Der Kern nennt beide nicht.
- Einstieg nennt Zeitraffer, Liniennetz und Simulationskern. Die Gegenseite nennt Einstieg nicht.
- Zeitraffer nennt KI-Reederei und Brennpunkte (weich). Die Gegenseite nennt Zeitraffer nicht in der Tabelle.

Abgleich des Systemindex mit den GDDs:

- Zeile 19 (Einstieg): Es fehlen Reederei-Identität (hart), Brennpunkte (hart für Teil 2) und die weichen Kanten.
- Zeile 5 (Schiffe): Es fehlt Engpass (hart). Unter „Circular Dependencies“ ist die Kante genannt.
- Zeile 20 (Test-Messung): Das GDD liest Investitionen, der Index nennt die Kante „weich“.
- Zeile 8 (Spielstand): Der Index führt „depends on Simulationskern“. Das GDD führt den Kern als Nutzer von Spielstand, also in umgekehrter Richtung.
- Prognose ↔ Nachweis hängen hart in beide Richtungen voneinander ab. Unter „Circular Dependencies“ fehlt das.
- Kopf: „Last Updated 2026-11-08“ ist veraltet.

**Regeln, Werte und Verweise (2b–2f)**

| Nr. | Befund | Stellen |
|---|---|---|
| W1 | `t_z` hat zwei Bedeutungen: In Prognose ist es die Annahme („wie `t_z` im Nachweis“), in Nachweis der Zwischenstand; die Annahme heißt dort `t_i`. Für einen zweiten oder dritten Eingriff im Fenster zeigt der Strich deshalb eine andere Stufe als `sp`. Beispiel: 14 400 statt 3 600 s. | `prognose.md:253`, `nachweis.md:132, 145, 189` |
| W2 | Zeitbudget der Rückkehr-Folge. Nachweis misst 1 400 ms „ab Streifenende“; die Marken mit 200 ms laufen davor (Karte Zeile 100, Zeitraffer Zeile 44); Zeitraffer AC-17 verlangt „höchstens 1 650 ms ab Lauf-Ende“. Im ungünstigsten Fall sind es 2 000 ms, bei zwei Fenstern 2 600 ms. Zusätzlich sagt Nachweis Zeile 372, dass die Marken nicht auf den Nachweis warten. | `nachweis.md:365, 372, 433`, `zeitraffer-rueckkehr-logbuch.md:330, 420`, `karte-und-netzdarstellung.md:100` |
| W3 | Einstieg liest Halten (400 ms) und die Obergrenze (1 600 ms) „als Datenwerte aus der Regeldatei von Nachweis“. Nachweis führt beide nicht als Tuning Knobs. | `einstieg.md:82`, `nachweis.md:300–322, 326` |
| W4 | Für eine Nachweis-Folge mitten im Besuch hat die Karte keinen Zustand; Rückkehr-Einsetzen beginnt nur am Lauf-Ende. | `karte-und-netzdarstellung.md:100`, `nachweis.md:383–384`, `zeitraffer-rueckkehr-logbuch.md:251` |
| W5 | Messing-Strich: Brennpunkte verlangt „höchstens 100 ms“, Prognose setzt den Strich erst am ersten Messpunkt (etwa 0,40 s). Die beiden ACs können nicht beide bestehen. Offen als Prognose OQ 4. | `brennpunkte-und-massnahmen.md:402, 623`, `prognose.md:422, 513, 585` |
| W6 | Wirtschaft: „Linien kosten im MVP nichts“ und „Regionspreise einzige Senke“ sind veraltet. Investitionen setzt `linie_preis` 2 000 000 und `kai_preis` 3 000 000. | `wirtschaft-und-abrechnung.md:314, 343`, `investitionen-und-netzstile.md:38, 118` |
| W7 | Der Erlös der ganzen Direktstrecke geht an den letzten Träger. Gestrandete Welt-Ladung nahe am Ziel lässt sich so abgreifen, auch Ladung, die die KI abgesetzt hat. | `wirtschaft-und-abrechnung.md:147, 368`, `fracht-und-nachfrage.md:35, 522` (AC-34) |
| W8 | Laut Schiffe entstehen Schiffe „nur über `schiff_anlegen` … unzugeteilt“. Investitionen Regel 15 legt das Startschiff zugeteilt an. Ob `linie_bedient` beim Start ausgelöst wird, ist offen. | `schiffe-und-reisen.md:34`, `investitionen-und-netzstile.md:35, 59` |
| W9 | Die Umstellung von `wert_ersatz` auf `erloes_je_teu` hängt noch. Bei `erloes_je_sm` = 0, was erlaubt ist, bricht die Ordnung von `wertvoll`. | `engpass-und-grundsaetze.md:46, 612`, `wirtschaft-und-abrechnung.md:154, 338` |
| W10 | Weltdaten führen `kaufpreis` und `betriebskosten_tag` als „offen“. Die Registry hat 7 200 000 / 800 000 bzw. 24 000 000 / 2 600 000, und Nachweis nutzt 800 000 als `bk_min`. | `weltdaten.md:220, 298, 341, 402` |
| W11 | Bei `lage_schwelle_pm` gilt „200 bis 400 … mindestens 1000/N“ mit N von 4 bis 8. Bei N = 4 sind 200–249 ungültig; AC-78 widerspricht sich selbst. | `liniennetz-und-takt.md:127, 145, 551` |
| W12 | `linie_anlegen` steht einmal in der Kommandotabelle und heißt einmal „kein Eintrag, sondern Teil von `linie_kaufen`“. AC-37 lässt offen, wer es auslöst. | `liniennetz-und-takt.md:51, 55, 429, 472` |
| W13 | Im Kern steht `horizont_s` als „offen … 2880“. Prognose setzt 172 800 mit Messpunkten. | `simulationskern.md:485`, `prognose.md:49, 371` |
| W14 | `leiste_h` hat zwei Besitzer. Die Karte führt den Wert „vorläufig“, Registry und 17 führen ihn als Knopf von 17. | `karte-und-netzdarstellung.md:413`, `entscheidungs-oberflaeche.md:31, 165`, `entities.yaml:1294` |
| W15 | Die Entscheidungs-Oberfläche hat keine Regel, keinen Zustand und kein AC für die Eingabesperre im Einstieg. Einstieg Regel 6 und AC-5 verlangen sie. | `einstieg.md:58`, `entscheidungs-oberflaeche.md:120, 150` |
| W16 | Ist das Logbuch offen, gilt 17 als in Ruhe. Einstieg Regel 9 schließt das Logbuch nicht aus, und Teil 2 kann über dem Logbuch beginnen. | `entscheidungs-oberflaeche.md:60, 120, 542`, `einstieg.md:80` |
| W17 | Investitionen und KI-Reederei führen Reederei-Identität noch als „nicht entworfen“ oder „vorläufig“. Reederei-Identität liefert `spieler_heimathafen` immer. | `investitionen-und-netzstile.md:245, 277, 391, 404, 491, 556`, `ki-reederei.md:348` |
| W18 | KI-Reederei und Registry beschreiben eine Wahl des Heimathafens, die es im MVP nicht gibt. | `ki-reederei.md:306`, `entities.yaml:1269`, `reederei-identitaet.md:36, 40, 158` |
| W19 | Der Zeitanker in Ereignisse ist falsch. „S = 1 794 090 000 liegt auf 00:00“ stimmt nicht: Der Wert liegt auf 22:20 (mod 86 400 = 80 400). Die übrigen GDDs nutzen 1 794 096 000. Betroffen ist AC-35. | `ereignisse.md:322, 422` |

**Schwerpunkt 3: offene Empfehlungen zur Karte** (aus `reviews/einstieg-review-log.md`, Zeilen 204–206)

**K-a (Warnung): AC für die Pflichten aus N9 fehlt.**

- Zeile 486 verlangt Rechtecke für:
  - Rumpf (fahrend und stehend)
  - Frachtpunkte
  - leeren Platz
- Zeile 486 sagt außerdem: Rumpf und Frachtpunkte sind keine Tipp-Ziele.
- Zustand Einstieg (Zeile 105): Frei bleibt nur das gerufene Element.
- AC-27 (Zeile 560) prüft nur das Rechteck von Hamburg.

Entwurf für ein neues AC:

> **AC-40** (Integration, Einstieg 19, Nachzug N9) **GIVEN** `KN_M`, `FAKE_19`, ein fahrender und ein stehender eigener Rumpf, Hamburg mit 360 TEU wartend und Rotterdam ohne Frachtpunkte, **WHEN** `FAKE_19` nacheinander „Einstieg“ mit dem fahrenden Rumpf, dem stehenden Rumpf, den Frachtpunkten von Hamburg, den Frachtpunkten von Rotterdam und ohne Element ruft, **THEN** liefert die Karte je ein Rechteck in Bildschirm-dp: um den Rumpf an seinem `rumpf_ort`, um die Punkte von Hamburg und für Rotterdam um den Platz, den die Platzwahl den Frachtpunkten gibt (Regel 10). Die Abdeckung liegt jeweils auf den Ebenen 3 bis 12, frei bleibt nur das gerufene Element samt Führungsring, ohne Element ist nichts frei. Ein Tipp auf Rumpf oder Frachtpunkte meldet an `FAKE_17` nur Ziele nach Regel 15 (Linie, Hafen), nie Rumpf oder Frachtpunkte.

Ergänzung zu AC-23:

> **GIVEN** die Nahsicht, **WHEN** `FAKE_19` „Welt“ ruft, **THEN** steht nach 250 ms die Übersicht.

Hinweise zum Entwurf:

- Ob der Ring einem fahrenden Rumpf folgt, ist offen (Review-Log, Zeile 207). Das AC sollte den Punkt ausklammern.
- Die Formulierung „Rotterdam ohne Frachtpunkte“ hängt an K-c.

**K-b (Info): 19 fehlt als Rufer von „Welt“.**

- Zeile 90, neuer Wortlaut: „Ruf „Welt“ von 17 oder von 19 (vor dem ersten Schritt eines Teils, Nachzug N9), 250 ms; Start jedes Besuchs“.
- Zeile 488, Ruf-Eingänge: „Einstieg und Welt (19)“.

**K-c (Warnung): Bleibt der Frachtsektor bei leerem Hafen reserviert?**

Regel 10 (Zeile 65) lässt das offen. Die Stellen zeigen in verschiedene Richtungen:

- Regel 11 (Zeile 66) legt nahe: ja, reserviert. Die Platzwahl läuft nur bei geänderter Geometrie und nie je Snapshot.
- Art Bible Zeile 252 legt nahe: nein. Dort steht „ohne Frachtpunkte 4 dp vom Ring“.
- Unscharf ist zusätzlich die Bedingung. „Keine Fracht“ und „0 TEU“ (Karte Zeile 486; Einstieg Zeilen 73 und 152 sowie AC-17) sind nicht dasselbe wie „keine Punkte“. Unter `teu_je_punkt` (120 TEU) zeigt der Hafen keinen Punkt (`fracht-und-nachfrage.md:300`).

Die Optionen:

- **Option A: reservieren.**
  - Wortlaut für Regel 10: „Die Frachtpunkte wählen ihren Sektor immer, auch bei `punkte` = 0, mit der Ausdehnung von 5 Punkten plus Zahl; der Sektor gilt dann als belegt (wie das Bahnenband).“
  - Folgen: Das Rechteck „leerer Platz“ gibt es immer, und der Ersatztext in Einstieg sowie AC-17 bleiben erreichbar. Kein Name springt.
  - Kosten: Der Name steht weiter außen, und die Art Bible (Zeile 252) braucht einen Nachzug.
- **Option B: nicht reservieren.**
  - Regel 11 braucht einen neuen Auslöser: `punkte` wechselt zwischen 0 und mehr als 0.
  - Das Rechteck „leerer Platz“ aus N9 entfällt.
  - In Einstieg werden der Ersatztext (Regel 7) und AC-17 Teil 2 unerreichbar; beide müssten gestrichen oder umgeschrieben werden.
- **In beiden Fällen** wird die Bedingung zu „`punkte` = 0 (unter `teu_je_punkt`)“, in der Karte Zeile 486 und in Einstieg Zeilen 73 und 152 sowie AC-17.
- **Nicht geprüft:** ob Hamburg direkt nach der Gründung unter 120 TEU liegt. Wenn ja, ist der leere Platz der Normalfall von Schritt 4, und Option B nimmt Teil 1 praktisch den Schritt 4.

**K-d (Info): Daten im Kopf der Karte.**

- N9 trägt in Zeile 486 das Datum 2026-11-19. Die Freigabe des Nutzers war am 2026-11-20.
- Der Kopf der Karte (Zeile 5) trägt „Last Updated 2026-11-17“.

### Info (veraltete Status, kleinere Punkte)

**Veraltete Statusangaben** („nicht entworfen“, „Designed“, „In Design“, „In Review“, „offen“) zu GDDs, die inzwischen Approved sind:

- `simulationskern.md`: 101, 430, 536, 543–550
- `weltdaten.md`: 98, 266, 329, 340–350
- `liniennetz-und-takt.md`: 84, 262, 273, 388, 398, 402–405, 418, 445, 583
- `fracht-und-nachfrage.md`: 258–264, 359–361
- `schiffe-und-reisen.md`: 250, 270, 423, 437–440
- `engpass-und-grundsaetze.md`: 57, 115, 320–332, 474–477, 493
- `wirtschaft-und-abrechnung.md`: 334–340
- `spielstand.md`: 293, 358–359
- `brennpunkte-und-massnahmen.md`: 284, 477
- `nachweis.md`: 236, 282, 293, 546–552
- `investitionen-und-netzstile.md`: 283–290, 384–385, 553
- `ki-reederei.md`: 355–362
- `ereignisse.md`: 236, 247–249, 302
- `karte-und-netzdarstellung.md`: 375, 488, 501, OQ-3 (588)
- `zeitraffer-rueckkehr-logbuch.md`: 269, 391
- `entscheidungs-oberflaeche.md`: 360, 488
- `reederei-identitaet.md`: 171, 180–181, 226–227
- Registry `entities.yaml`: 333 und 366 (`reise_s` und `halt_s` mit „Nachzug offen“)

**Kleinere Punkte:**

- Engpass nennt für `kurz_laden` einmal „etwa 16 %“ (Zeile 70) und einmal „etwa +14 %“ (Zeile 195). Nachgerechnet sind es 15,8 %.
- `kais_unveraendert` und `kais_ungueltig` sind nicht erreichbar, weil `kein_rueckbau` vorher prüft. Engpass AC-42 verlangt trotzdem einen Spielertext.
- Engpass und Spielstand haben keinen Abschnitt Tuning Knobs; bei Stufe standard ist er nicht Pflicht.
- Brennpunkte Zeile 32 nennt als Investitionen mit Eingriffs-ID nur `linie_kaufen` und `kai_kaufen`. `linie_aufloesen` fehlt.
- Entscheidungs-Oberfläche Zeile 333 verweist auf „Einstieg Regel 5“. Gemeint sind Regel 10 und 13.
- Einstieg AC-11 (Zeile 309) hat ein GIVEN („Stapel offen“), das nach den Regeln nicht eintreten kann.
- Entscheidungs-Oberfläche nennt in Regel 18 als Ende der Rückkehr nur „Knopf oder Wischen“. Zeitraffer kennt weitere Wege (Regeln 13 und 14).
- In der Registry fehlen 10 Werte von KI-Reederei und Ereignisse: `ki_reserve_tage`, `ki_hochsee_sm`, `ki_schwelle_teu`, `ki_last_pm`, `ki_ruhe_s`, `nachlauf_s`, `takt_s`, `streu_pm`, `f_schritt` und `d_schritt`.
- Bei `spieler_heimathafen` fehlt im Feld `referenced_by` das GDD Investitionen.
- Ein drittes bereites Nachweis-Fenster bei lange offenem Panel ist nicht geregelt.

---

## Game Design (Phase 3)

### Blocking

Keine.

### Warnungen

**D1: Den Kredit ganz auszuschöpfen ist fast immer richtig.**

- Die „Wette“ (`wirtschaft-und-abrechnung.md:27`) hat bei `zins_bp` 100 keinen Preis.
- Nachgerechnet: Ein Küstenfrachter auf Kredit kostet 1 440 Geld Zins je Tag und bringt rund 15 320 Ertrag je Tag. Die Gewinnschwelle steigt nur von etwa 17 % auf etwa 20 % Füllung.
- Auch beim oberen sicheren Wert 400 bleibt Kredit klar im Vorteil (Zeilen 126, 135, 358).
- Die Optionen:
  - den Zins an den Schiffsertrag koppeln (600–900)
  - Kredit nur an einen Kauf binden
  - die Fantasie auf „Hebel“ statt „Wette“ umformulieren

**D2: Der Grundsatz `wertvoll` ist `aelteste` immer mindestens gleichwertig.**

- Nichts verfällt, also kostet liegengelassene billige Fracht nichts (`fracht-und-nachfrage.md:32–33`, `engpass-und-grundsaetze.md:46`).
- Bei knapper Kapazität bringt `wertvoll` mehr als das Doppelte je Platz. Ein Beispiel ab Rotterdam: 52,50 gegen 112,50 Geld je TEU.
- Damit ist das Fach Beim Laden eine Scheinwahl.
- Die Optionen:
  - Alter kostet einen Erlösabschlag (das ist kein Verfall)
  - `aelteste` bekommt einen eigenen Nutzen
  - den Befund bewusst hinnehmen

**D3: Im 14-Tage-Test ist Hub gegenüber Direkt durchgehend schlechter.**

- Belege: Hub liegt 14 % hinter Direkt (`wirtschaft-und-abrechnung.md:141`), Kais sind in den ersten 14 Tagen nicht nötig (`investitionen-und-netzstile.md:213`), und die Umsteige-Bremse trifft nur den Hub (`engpass-und-grundsaetze.md:55`).
- Säule 5 („zwei Netzstile wirtschaftlich gleichwertig“, `game-concept.md:166`) lässt sich im Test so nicht bewerten.
- Die Optionen:
  - den Spike vorziehen
  - einen Ausgleich für den Hub einbauen
  - die Messung der Säule 5 ausdrücklich aus dem MVP-Test nehmen

**D4: Die Senke ist mit „22 Tage Ertrag“ zu hoch geschätzt.**

- Die Summe stimmt: etwa 2,66 Mio. Geld (`investitionen-und-netzstile.md:213, 317`).
- Bei Sättigung sind das aber eher 2–4 Tage Ertrag. Die Kasse wächst ohne Senke etwa ab Tag 28–35.
- Im 14-Tage-Test gibt es noch keinen Überschuss.
- Empfehlung: die Schätzung korrigieren und die Senke aus Fortschritt (Alpha) nach diesem Zeitpunkt planen.
- Der Befund beruht auf einem geschätzten mittleren Erlös von 150–250 Geld je TEU.

**D5: Ein Besuch verlangt Entscheidungen in 5–6 Systemen; die Schwelle liegt bei 4.**

- Die Systeme:
  - Brennpunkte
  - Investitionen
  - Schiffszuteilung als zweiter Schritt nach jedem Kauf (`investitionen-und-netzstile.md:43`)
  - Kredit
  - Grundsätze
  - Takt
- `eingriffe_nachweis_max` 3 zählt auch Käufe. Ein typischer Besuch (Schiff kaufen und zuteilen, Linie kaufen, zwei Brennpunkte) führt zu „Ohne eigenen Nachweis“. Das steht gegen Säule 3.
- Die Optionen:
  - Kauf und Zuteilung in einem Kommando
  - Kauf mit Kredit in einem Schritt
  - Investitionen nicht auf die Grenze anrechnen

**D6: Die KI fällt im Testfenster als Maßstab und Marktdruck aus.**

- Sie kauft an Tag 0 eine Region und erst an Tag 13 ihre zweite Linie. Ihre Startlinie trägt sich kaum (`ki-reederei.md:21, 289, 293–300`).
- Damit fehlt die Quelle für Relatedness und Social (`game-concept.md:87, 131`).
- Die Optionen:
  - S7 hinter S8 stellen
  - einen stärkeren Heimathafen wählen
  - die Rolle der KI im MVP auf „Kartenbelebung“ zurückstufen

**D7: Die Quellen der Herausforderung versiegen, und der Kai-Engpass fehlt im Test.**

- Die Nachfrage ist ab Tag 15 stabil (`fracht-und-nachfrage.md:17`).
- Ein Kai-Engpass entsteht erst bei etwa 36 Anläufen je Tag (`investitionen-und-netzstile.md:213`).
- Damit bleiben die Fächer Am Kai und Bei Stau im Test ohne Anlass. MVP-Punkt 5 und „Nicht kürzen: Engpass mit Rückfallregel“ (`game-concept.md:334, 365`) setzen sie aber voraus.
- Die Optionen:
  - weniger `start_kais` an starken Häfen
  - Ereignisse als Auslöser für Engpässe
  - die zweite Wachstumsphase vor dem Test entscheiden

### Info

- **Unaufholbares Tief:** praktisch ausgeschlossen. Der schlimmste frühe Fall ist ab etwa Tag 3 wieder positiv. Dokumentiert ist der Ausweg nicht (`wirtschaft-und-abrechnung.md:287`).
- **Besuchstakt und Fenster:** 2–4 Besuche je Tag schneiden Fenster unter 6 h ab (`simulationskern.md:68, 476`). Das kann die Trefferquote verzerren.
- **Wachstumshebel:** Der eigentliche Hebel ist die Investition, nicht die Maßnahme. Empfehlung: im Spike den Anteil der Maßnahmen am Erlöszuwachs messen.
- **Besuchszeitpunkt:** Ein Besuch direkt nach dem Stichtag bringt grob 30–40 % mehr Netz über 14 Tage. Säule 4 lässt das zu; vor Stufe 2 sollte es beobachtet werden.
- **Säule 5:** Sie stützt sich auch auf die Chronik, und die gehört nicht zum MVP.
- **Anti-Säulen:** keine Verstöße.
- **Player Fantasies:** stimmig, durchgehend „Reeder, nicht Buchhalter/Disponent/Kapitän“. Nur 7 von 20 GDDs haben den Abschnitt Player Fantasy. Bei Stufe standard ist er nicht Pflicht, es fehlen aber Brennpunkte, Engpass und KI-Reederei.

---

## Systemübergreifende Szenarien (Phase 4)

Durchlaufen wurden vier Szenarien:

- **S1:** Rückkehr nach langer Abwesenheit
- **S2:** Maßnahme bestätigen bis zur Trefferquote
- **S3:** Investition bei offenem Fenster
- **S4:** KI und Ereignis am geteilten Hafen

### Blocker

**S1-a: Rückkehr. Wann schließt der Nachweis?** Betroffen sind Zeitraffer, Entscheidungs-Oberfläche, Nachweis und Karte.

- Zeitraffer (`zeitraffer-rueckkehr-logbuch.md:251`): Der Nachweis bleibt Bereit, „bis das Halbblatt schließt, dann läuft die Folge“.
- Entscheidungs-Oberfläche Regel 18 (`entscheidungs-oberflaeche.md:104`) öffnet nach dem Halbblatt sofort den Abrechnungsbogen und danach die Brennpunktliste.
- Nachweis (Zeilen 365 und 384) schließt erst bei freier Karte.
- Folge: Nach jeder Rückkehr mit Stichtag wird der Akzent aufgeschoben, und wie lange, ist offen. Die Ergebniskarte sagt schon „fertig“, während auf der Karte noch die Strichelung steht.
- Die Optionen:
  - **(a)** Zeitraffer auf „sobald die Karte frei ist“ ändern und den Aufschub hinnehmen.
  - **(b)** Regel 18 auf die Folge „Halbblatt zu → Nachweis-Folge → Bogen“ ändern.
  - **(c)** Die Fläche über `bogen_oben` zählt als frei.
- Hängt mit K1 zusammen und sollte mit K1 entschieden werden.

**S1-b: „Saldo seit letztem Besuch“ hat keine Grundlage.** Betroffen sind Wirtschaft, Entscheidungs-Oberfläche und Zeitraffer.

- Fundstellen: `wirtschaft-und-abrechnung.md:404` sowie AC-48 (Zeilen 755–756).
- Keine Lesesicht liefert die Kasse beim letzten Besuch, und kein System speichert diesen Wert.
- Zeitraffer besitzt `neu_ab_s` (Zeile 67), bietet es aber nicht als Lesung an.
- Das war schon eine Empfehlung im Zeitraffer-Review-Log (Zeile 49) und ist noch offen.
- Die Optionen:
  - **(a)** `neu_ab_s` als Lesung anbieten und die Kasse aus dem Hauptbuch lesen.
  - **(b)** `kasse_beim_verlassen` in den Verwaltungsdaten ablegen.
  - **(c)** Die Kennzahl wird die Summe der Perioden-Salden seit `neu_ab_s`.

### Warnungen

- **S1-c: Kontrollverläufe laufen nur neben Live** (`simulationskern.md:97`). Das Fenster des letzten Besuchs ist beim Einsetzen deshalb nie Bereit, sondern steht als „wird gerechnet“ da. Nachweis (Zeilen 250 und 371, AC-55, AC-71) setzt dagegen beim Öffnen bereite Fenster voraus.
- **S2-a: `zwischenstand_max` 2.** Der dritte Auftrag verwirft den ältesten als „nicht ermittelt“ (`simulationskern.md:422`). Nachweis sagt dagegen: „das alte rechnet zuerst weiter“ (Zeile 252). Vor dem Bestätigen erscheint keine Warnung.
- **S2-b: Reihenfolge der Rechenzeit.** Live geht vor Prognose, Prognose vor Kontrollverlauf (Kern Regel 25, AC-64). Bei 15,5 s je Prognose-Lauf bleibt der Nachweis während der ganzen Planung auf „wird gerechnet“.
- **S3-a: Kauf am Brennpunkt.** Ein Kauf über „Kai bauen“ oder „Schiff kaufen“ setzt den Brennpunkt nicht auf „Bearbeitet“ (`brennpunkte-und-massnahmen.md:65`, `entscheidungs-oberflaeche.md:69`). Der natürliche Stopp bleibt aus.
- **S3-b: Kauf im offenen Fenster.** Der Kontrollverlauf enthält den Kauf, die Prognose nicht. Der Vergleich ist dadurch verzerrt und zählt trotzdem in die Trefferquote. Außerdem belegt der Kauf einen Platz von `eingriffe_nachweis_max`.

### Info

- **Neuladen zwischen Bestätigen und Nachweis:** konsistent geregelt.
- **KI-Zug und Ereignisse in Fork und Kontrollverlauf:** konsistent.
- **Besuchssatz der Test-Messung:** konsistent.
- **Besuchsgrenze nach einem Neuladen:** nicht ausdrücklich geregelt (`brennpunkte-und-massnahmen.md:96`, `simulationskern.md:106`).
- **`prognose_seed`:** senkt die Trefferquote an Häfen, die mit der KI geteilt sind. Die Test-Messung trennt das nicht.

---

## GDDs zur Überarbeitung markiert

| GDD | Grund | Art | Priorität |
|---|---|---|---|
| nachweis.md | K1 Zeitpunkt Gesehen, Tabelle Zeile 77, W2, W3, W5 (Gegenseite), S1-a, S1-c | Konsistenz | Blocking |
| spielstand.md | K2 Abschnitte `logbuch`, `prognose`, `identitaet`; Regel 12 | Konsistenz | Blocking |
| simulationskern.md | K2 Regel 26, K3 Prognose-Seed in Regel 25, W13 | Konsistenz | Blocking |
| karte-und-netzdarstellung.md | K4, K-a bis K-d, W4, W14 | Konsistenz | Blocking |
| zeitraffer-rueckkehr-logbuch.md | K2, K4 (Gegenseite), S1-a, W2 | Konsistenz | Blocking |
| entscheidungs-oberflaeche.md | S1-a (Regel 18), W15, W16 | Konsistenz | Blocking |
| wirtschaft-und-abrechnung.md | S1-b, W6, W7, W9, D1 | Konsistenz / Design | Blocking |
| ki-reederei.md | K5, W17, W18, D6 | Konsistenz / Design | Blocking |
| prognose.md | K3, W1 (`t_z`), W5 | Konsistenz | Warnung |
| einstieg.md | hängt an K1 und K-c, W3, W16, AC-11 | Konsistenz | Warnung |
| reederei-identitaet.md | offene Nachzüge, Status | Konsistenz | Warnung |
| investitionen-und-netzstile.md | W8, W17, D4, D5 | Konsistenz / Design | Warnung |
| ereignisse.md | W19 Zeitanker | Konsistenz | Warnung |
| liniennetz-und-takt.md | W11, W12 | Konsistenz | Warnung |
| weltdaten.md | W10 | Konsistenz | Warnung |
| schiffe-und-reisen.md | W8 | Konsistenz | Warnung |
| engpass-und-grundsaetze.md | W9, D2, D7 | Konsistenz / Design | Warnung |
| brennpunkte-und-massnahmen.md | W5, S3-a | Konsistenz | Warnung |
| fracht-und-nachfrage.md | W7, D7 | Design | Warnung |
| test-messung.md | S3-b (Kennzeichnung in der Trefferquote) | Design | Warnung |
| systems-index.md | Abhängigkeiten (2a), Kopfdatum | Konsistenz | Warnung |

## Urteil: FAIL

Gefunden wurden 7 Blocker: K1–K5 aus der Konsistenzprüfung und S1-a sowie S1-b aus den Szenarien. K5 hat geringe Eintrittswahrscheinlichkeit, fehlt aber als Regel. Die Design-Theorie ist ohne Blocker, mit 7 Warnungen.

### Was vor dem erneuten Gate-Check geändert werden muss

1. **K1 und S1-a gemeinsam entscheiden.** Festlegen, wann Gesehen gilt (Option a, b oder c) und wo die Nachweis-Folge relativ zum Abrechnungsbogen läuft. Danach Nachweis, Zeitraffer, Entscheidungs-Oberfläche, Einstieg und gegebenenfalls Karte und Registry nachziehen.
2. **K2:** Spielstand Regel 6 und 12 sowie Kern Regel 26 für `logbuch`, `prognose` und `identitaet` nachziehen.
3. **K3:** Kern Regel 25 um den Ersatz-Seed im Fork ergänzen oder die Prognose ohne eigenen Seed rechnen.
4. **K4:** Karte um die Halbblatt-Oberkante, die Meldung „Ende der Einsetz-Folge“ und das Fokus-Rechteck der Rückkehr ergänzen.
5. **K5:** Die Regel für eine leere Heimatregion festlegen.
6. **S1-b:** Die Grundlage von „Saldo seit letztem Besuch“ festlegen.
7. **Offene Nachzüge:** Die übrigen Vermerke „Nachzug offen“ (zusammen 25) als Sammel-Nachzug abarbeiten.

Alle betroffenen GDDs sind Approved. Jede Änderung braucht die Freigabe des Nutzers je GDD.

## Nachtrag 2026-11-22: Stand der Blocker

Das Urteil oben bleibt der Stand vom 2026-11-21. Alle 7 Blocker wurden danach mit Freigabe des Nutzers je GDD behoben. Der technical-director hat beim zweiten Gate-Check (`production/gate-checks/gate-check-technical-setup-2026-11-22.md`) alle 7 stichprobenartig im Text bestätigt. Ein erneuter Lauf von `/review-all-gdds` hat nicht stattgefunden.

| Blocker | Entscheidung | Commit | Stelle (Stichprobe des technical-director) |
|---|---|---|---|
| K1 | Option (a): Gesehen ab Schritt 0 | 5ed9a53 | `nachweis.md:77, 364, 382`, AC-56 |
| S1-a | Option (b): Nachweis-Folge vor dem Abrechnungsbogen | 5ed9a53 | Entscheidungs-Oberfläche Regel 18 |
| K2 | Abschnitte `logbuch`, `prognose`, `identitaet` in Prüfsumme und Reihenfolge | db13caa | `spielstand.md:35, 53–54`, Kern Regel 26 |
| K3 | Ersatz-Seed im Fork | db13caa | Kern Regel 25 |
| K5 | Option (a), Regel für leere Heimatregion | db13caa | `ki-reederei.md:45, 307` |
| K4 | Halbblatt-Oberkante, Ende der Einsetz-Folge, Fokus-Rechteck | f5b7eb9 | Karte Regel 7, Zeile 100 und 125 |
| S1-b | Option (b): `kasse_gesehen`/`kasse_neu_ab` an der Besuchsgrenze | a6e69d3 | Zeitraffer Zeile 69–70, Wirtschaft |

Punkt 7 („Nachzug offen“, 25 Stellen) ist erledigt: Der Vermerk steht in keinem GDD mehr (Folgecommits 86e2454, a209b07, 9ba0818, f9d49f1, 932eebf, 497f645, 61fc392). Nicht erledigt und weder behoben noch akzeptiert sind die Warnungen W1–W19, D1–D7, S1-c, S2-a/b und S3-a/b; ihre Fristen stehen im Gate-Bericht vom 2026-11-22.

## Einordnung der Warnungen (2026-11-22)

Entscheidung des Nutzers vom 2026-11-22. „Jetzt behoben“ heißt: Der Text ist am 2026-11-22 in den genannten GDDs geändert und mit Commit 4f00e7e eingetragen. Alle Annahmen aus dieser Umsetzung hat der Nutzer bestätigt. A9, A15, S1-c, S2-a und S2-b entscheidet die Kern-ADR. D5 und D7 hat der Nutzer nach Rückfrage entschieden (2026-11-22): D5 ist am 2026-11-23 umgesetzt (nicht in 4f00e7e), D7 ist zurückgestellt.

| ID | Einordnung | Beleg oder Frist |
|---|---|---|
| W1 | behoben (vor 2026-11-22) | `prognose.md` Formel `strich_m` (`t_i`), `nachweis.md` `basis`, `sp`, AC-73 |
| W2 | jetzt behoben, Option (a): 2 000 / 2 600 ms | Zeitraffer Game Feel und AC-17, Nachweis Schritt 0 und Game Feel |
| W3 | jetzt behoben | Nachweis Tuning Knobs `schliessen_halten_ms`, `schliessen_max_ms`; Einstieg Regel 9; Registry |
| W4 | behoben | Karte Zustand „Nachweis-Folge (im Besuch)“, AC-43 |
| W5 | behoben | Brennpunkte AC zum Messing-Strich; Prognose OQ 4 erledigt |
| W6 | jetzt behoben | Wirtschaft Edge Case Senken, Dependencies, Open Questions |
| W7 | jetzt behoben, Option (a) | Fracht Regel 7, Edge Case „letztes Schiff“, AC-34 |
| W8 | jetzt behoben (Annahme: Aufbau ohne Kommando-Log) | Schiffe Regel 2, Investitionen Regel 15 |
| W9 | jetzt behoben (Nutzerentscheidung 2026-11-13 ausgeführt) | Engpass Regel 7, Formel `wert_ersatz`, AC-7; Wirtschaft Dependencies; Index Zeile 6 |
| W10 | jetzt behoben | Weltdaten Regeldaten, Tuning Knobs, AC-28, Open Questions |
| W11 | jetzt behoben | Liniennetz `lage_schwelle_pm`, AC-78 |
| W12 | jetzt behoben | Liniennetz AC-37 |
| W13 | behoben | Kern `horizont_s` 172 800 |
| W14 | behoben | Karte `leiste_h` als Verweis; Registry-Quelle EO |
| W15 | jetzt behoben | EO Zustand Einstieg, Interactions, AC-42 |
| W16 | jetzt behoben | Einstieg Regel 9 (kein Logbuch von 16) |
| W17 | behoben | Investitionen und KI nennen Reederei-Identität Approved |
| W18 | behoben | KI Edge Case „nur über die Regeldaten“; Registry |
| W19 | jetzt behoben | Ereignisse AC-Einleitung S = 1 794 096 000; dazu Fracht AC-Einleitung (W19-b); Wirtschaft OQs geschlossen |
| A1–A8, A10–A13, A16 | jetzt behoben | Dependencies-Zeilen in Spielstand-Gegenseiten, Kern, Zeitraffer, EO, Prognose, Liniennetz, KI; Index Zeilen 5, 6, 19, Circular Prognose ↔ Nachweis |
| A5, A14, A17 | behoben beziehungsweise kein Widerspruch | Test-Messung ↔ Zeitraffer; Test-Messung führt Investitionen selbst als weich; Index-Kopf |
| A9, A15 | Kern-ADR | Kommando-Sender und Satz „Karte und EO lesen den Kern nicht“; Richtung Spielstand ↔ Kern |
| K-a bis K-d | behoben | Karte AC-40, Zeilen 90, 486, 488, Regel 10; Art Bible Zeile 252 |
| I1 | jetzt behoben (Reste) | Nachweis, Liniennetz, Zeitraffer, EO, Reederei-Identität, Engpass, Wirtschaft, Weltdaten, Registry; historische Nachzug-Listen bleiben als Protokoll |
| I2, I5, I6, I7, I8, I10 | jetzt behoben | Engpass Formel Example; Brennpunkte Regel 2; EO Edge Case und Regel 18; Einstieg AC-11; Registry |
| I3 | war bereits geregelt (vom Nutzer bestätigt) | Engpass AC-42: „Unerreichbare Gründe löst ein Test-Hook aus“ |
| I4 | akzeptiert | Tuning Knobs bei `standard` keine Pflicht |
| I9 | jetzt behoben | Ereignisse `takt_s` → `ereignis_takt_s`; 10 Registry-Einträge |
| I11 | jetzt behoben, Option (a) | Nachweis „Drei und mehr bereite Fenster“, AC-74 |
| X1 | jetzt behoben (mit W9) | Engpass Dependencies |
| D1 | jetzt behoben, Option (a): Hebel, Dominanz hingenommen | Wirtschaft Player Fantasy und Tuning Knobs; `zins_bp` im Spike messen (Prüfpunkt A) |
| D2 | akzeptiert | Engpass Edge Case; Playtest beobachtet |
| D3 | jetzt behoben, Option (a) | Konzept, Risiken; Wirtschaft OQ 1 (Spike-Messung bleibt) |
| D4 | Text jetzt behoben; Messung zurückgestellt bis Prüfpunkt A | Investitionen Edge Case, Tuning Knobs, Open Questions |
| D5 | behoben am 2026-11-23, Option (a1) nach Rückfrage: Investitionen mit ID zählen nicht gegen `eingriffe_nachweis_max`, eigene Grenze `investitionen_nachweis_max` 2; die Entscheidung vom 2026-11-14 bleibt | Kern Regel 18, Formeln, Edge Case, Tuning Knobs, AC-39, AC-81; Nachweis Regeln 2, 12, Edge Cases, AC-75; Investitionen Regeln 7, 9, Edge Case, AC-16; Brennpunkte Regel 4, Edge Cases, AC-9, AC-32; Test-Messung Regel 7; Prognose; Einstieg; Registry |
| D6 | behoben (2026-11-21); Messung zurückgestellt bis Prüfpunkt A | KI Overview, Konzept; KI OQ 8 |
| D7 | zurückgestellt bis Prüfpunkt A (Entscheidung des Nutzers, 2026-11-22): erst messen, ob der Kai-Engpass im Test fehlt | `start_kais` steht schon in allen Häfen auf 1 (Weltdaten), Option (a) entfällt |
| G1, G5, G7 | akzeptiert | – |
| G2, G3 | zurückgestellt bis Prüfpunkt A (Messung) | Test-Messung, Spike |
| G4 | zurückgestellt bis Playtest / Vertical Slice | – |
| G6 | behoben (keine Verstöße) | – |
| S1-c, S2-a, S2-b | Kern-ADR | vor Accepted der Kern-ADR |
| S3-a | jetzt behoben, Option (a) | Brennpunkte Regel 11, Zustand Bearbeitet, AC-38 |
| S3-b | jetzt behoben, Option (a) | Test-Messung Regel 5 (Status 3), Regel 7, `LWME`, AC-28 |
| P1–P4 | behoben beziehungsweise konsistent | P4: Kern Regel 17, AC-62, AC-67 |
| P5 | zurückgestellt bis Prüfpunkt A (Messung) | – |
