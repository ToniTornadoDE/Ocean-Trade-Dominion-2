# Prognose

> **Status**: Approved (Blocker des Design-Reviews und des Re-Reviews vom 2026-11-14 behoben, vom Nutzer am 2026-11-14 freigegeben)
> **Author**: Nutzer + Claude (design-system)
> **Last Updated**: 2026-12-08 (UX-Nachzüge L1 aus `design/ux/brennpunkt.md`, KO3 aus `design/ux/kontor.md` und IV7 aus `design/ux/investieren.md`, entschieden vom Nutzer 2026-12-07 und 2026-12-08); zuvor 2026-12-06 (Folge-Änderungen aus ADR-0001 bis ADR-0008, freigegeben vom Nutzer); zuvor 2026-11-23 (veraltete Vorläufig-Tags bereinigt, Gate-Check Lauf 3); zuvor 2026-11-23 (Cross-Review D5: eigene Nachweis-Grenze für Investitionen); zuvor 2026-11-22 (Warnungen aus dem Cross-Review: A6); zuvor 2026-11-22 (Status-Zellen „Designed“ auf Approved; zuvor 2026-11-21 (Nachzüge im Kern eingetragen; Cross-GDD-Review K3, W1))
> **Last Verified**: 2026-11-14
> **Implements Pillar**: Säule 3 (Jeder Eingriff zeigt sich)
> **Creative Director Review (CD-GDD-ALIGN)**: übersprungen (Lean-Modus)

## Summary

Die Prognose rechnet jede angebotene Maßnahme in einer abgezweigten Kopie der Welt bis zu 48 Stunden voraus und vergleicht sie mit dem Weiter-wie-bisher. Der Spieler sieht keine Zahl, sondern Richtung, Stärke und Zeitpunkt („Plus · groß · lohnt ab morgen“). Die Angabe reift in wenigen Sekunden nach, und nach dem Bestätigen bleibt sie als Messing-Strichelung auf der Karte stehen, bis der Nachweis sie einlöst. Damit trägt sie Säule 3: Jeder Eingriff zeigt sich, schon bevor er wirkt.

> **Quick reference** — Layer: `Feature` · Priority: `MVP` · Key deps: `Simulationskern, Wirtschaft und Abrechnung, Brennpunkte und Maßnahmen, Nachweis, Weltdaten, Spielstand`

## Overview

Die Prognose sagt dem Spieler vor dem Bestätigen, was eine Maßnahme voraussichtlich bringt. Öffnet er einen Brennpunkt, rechnet sie jede angebotene Maßnahme in einer Zustandskopie des Simulationskerns (Fork) ein Stück in die Zukunft. Dann vergleicht sie diese Zukunft mit dem Verlauf ohne die Maßnahme. Sie stellt damit dieselbe Frage, die der Nachweis später beantwortet. Sie zeigt keine Summe, sondern eine Richtung, eine Stufe als Wort und den Zeitpunkt, ab dem sich die Maßnahme lohnt. Auf der Karte erscheint das als Messing-Strichelung, im Sheet als Wort. Der Spieler bedient die Prognose nicht. Sie erscheint, sobald er eine Maßnahme ansieht, und rechnet weiter, solange er abwägt. Ohne sie wäre jeder Eingriff ein Blindflug, und der Nachweis hätte keine Erwartung, an der er sich messen lässt (Säule 3, Jeder Eingriff zeigt sich). Die Prognose ändert nie den Hauptverlauf und schreibt nichts ins Log. Für jede bestätigte Maßnahme hält sie ihre Erwartung fest, damit die Test-Messung sie später mit dem Nachweis vergleichen kann.

## Player Fantasy

**Das Gefühl ist Abwägen mit Gespür.** Der Spieler legt zwei oder drei Hebel nebeneinander und sieht, wohin jeder zeigt und wie stark, etwa „groß, lohnt ab morgen“ gegen „mittel, lohnt sofort“. Die Prognose nimmt ihm die Entscheidung nicht ab. Sie gibt Richtung und Gewicht, aber keine Summe, die „höchste Zahl wählen“ zur besten Strategie machen würde (Säule 3, Design test). Wer bestätigt, setzt eine kleine Wette auf das eigene Urteil.

Der Moment, auf den alles zielt, kommt am nächsten Morgen. Die Messing-Strichelung vom Abend steht noch auf der Karte, und der Nachweis schließt sie zur durchgezogenen Linie. Der Spieler soll wissen wollen, ob seine Wette aufgegangen ist („Spieler schauen morgens zuerst, ob ihre Prognose vom Vorabend eingetroffen ist“, Konzept). Dafür muss die Prognose meistens recht haben. Sie darf aber nicht so genau sein, dass der Nachweis nichts mehr zu erzählen hat.

Die Prognose bleibt ruhig. Sie erscheint ohne Warten, reift nach, wenn sie länger rechnet, und drängt nie (Säule 4). Eine Maßnahme, die heute ein Minus bringt und sich morgen lohnt, soll lesbar sein und nicht abschrecken. Das Konzept nennt die Ablehnung solcher Maßnahmen als Designrisiko.

## Detailed Design

### Core Rules

`systems-designer` und `game-designer` nicht konsultiert (Lean-Modus); vor der Produktion manuell prüfen.

**Kandidaten und Lauf**

1. Ein **Prognose-Lauf** rechnet für eine Menge von Kandidaten. Ein Kandidat ist ein fertiges Spielerkommando, das eine Maßnahme wäre (`takt_setzen`, `schiffszahl_setzen`, `grundsatz_setzen`; Brennpunkte und Maßnahmen Regel 1). Er hat ein absolutes Ziel. Die Prognose erzeugt keine Kandidaten und prüft sie nicht. Die liefernde Oberfläche hat sie vorher mit `kommando_pruefen` geprüft (Brennpunkte und Maßnahmen Regeln 3 und 9).
2. Kandidaten kommen von vier Orten (Entscheidung des Nutzers, 2026-11-14; vierter Ort: UX-Spec `investieren.md`, IV7, Entscheidung des Nutzers 2026-12-08, wie Entscheidungs-Oberfläche Regel 14):
   - aus dem geöffneten Brennpunkt-Sheet: die angebotenen, nicht gesperrten Maßnahmen, höchstens `massnahmen_je_brennpunkt` (3; Brennpunkte und Maßnahmen Regel 12). Liefert die Oberfläche mehr, rechnet die Prognose die ersten `massnahmen_je_brennpunkt` in Lieferreihenfolge (Design-Review 2026-11-14);
   - aus dem Grundsätze-Blatt: genau die gewählte Änderung;
   - aus dem Linien-Panel: genau die gewählte Änderung;
   - aus „Nach dem Schiffskauf“: genau die gewählte Änderung (`schiffszahl_setzen`). Der Kauf selbst bekommt weiter keine Prognose, nur die anschließende Schiffszahl.

   Es läuft höchstens ein Lauf zugleich. Öffnet der Spieler eine andere Oberfläche, wird der alte Lauf verworfen. Investitionen (`schiff_kaufen`, `linie_kaufen`, `kai_kaufen`, `region_erschliessen`; Investitionen und Netzstile), `linie_aufloesen` (Liniennetz und Takt) und KI-Kommandos bekommen keine Prognose (Entscheidung des Nutzers, 2026-11-14).
3. Ein Lauf legt vom selben Stand einen **Basis-Fork** ohne Kandidaten an und je Kandidat einen **Kandidaten-Fork** (Simulationskern Regel 25). Bei 3 Kandidaten sind das 4 Forks. Im Kandidaten-Fork wirkt das Kommando in der Startsekunde als Prognose-Kommando (Simulationskern Regel 13). Lehnt der Fork das Kommando ab, gilt der Kandidat als „nicht prognostizierbar“ (Edge Cases).
4. **Prognose-Seed.** Alle Forks eines Laufs ziehen ihren Zufall aus einem eigenen Seed. Er wird aus Spiel-Seed, Startsekunde und Log-Länge abgeleitet (Formulas). Den Seed des Hauptverlaufs nutzen sie nicht (Entscheidung des Nutzers, 2026-11-14). So zeigt die Differenz die Wirkung der Maßnahme und keinen Blick auf die echten Zufallszüge. Basis und Kandidaten teilen dieselben Ziehungen. Gleicher Stand ergibt dieselbe Prognose. Für diese Regel ist ein Nachzug im Simulationskern nötig (Open Questions).

**Messung**

5. **Messwert.** Gemessen wird das Betriebsergebnis (BE) des Spielers, also Erlöse minus Betriebskosten, gezählt ab dem Start des Laufs. Die Definition ist dieselbe wie im Nachweis (Nachweis, Overview; Wirtschaft und Abrechnung Regel 13). Käufe, Kredit, Zinsen und Tilgung zählen nicht. Die Wirkung eines Kandidaten an einem Messpunkt ist `delta = BE(Kandidat) − BE(Basis)`.
6. **Messpunkte und Horizont.** Jeder Fork rechnet bis `horizont_s` = `fenster_max_s` (172 800 s, 48 h). Messpunkte liegen bei 1, 4, 12, 24 und 48 h (`messpunkte_s`); an jedem wird `delta` je Kandidat festgehalten. Die Forks rechnen reihum, Messpunkt für Messpunkt: Erst erreichen alle Forks den ersten Messpunkt, dann den zweiten. So stehen alle Kandidaten immer auf derselben Spielzeit.
7. **Stufe.** Jeder Messpunkt bekommt aus `delta` und den Erlösen der Basis eine Richtung: Plus, Minus oder kaum Wirkung. Bei Plus und Minus kommt eine Stärke dazu: klein, mittel oder groß. Die Schwellen sind relativ zu den Erlösen der Basis, mindestens zum Betrieb eines Schiffs, wie `basis` im Nachweis (Formulas, `basis_m`; Entscheidung des Nutzers, 2026-11-14). Es gibt höchstens 3 Stärken (Brennpunkte und Maßnahmen, Visual/Audio; Entscheidung des Nutzers, 2026-11-14). Der Nachweis übernimmt Stufen und Schwellen.
8. **Lohnt ab.** Das ist der früheste Messpunkt, ab dem die Richtung an diesem und allen späteren erreichten Messpunkten Plus ist. Gibt es keinen solchen Messpunkt, entfällt die Angabe. Vor dem Horizont ist sie vorläufig.
9. **Anzeige.** Je Kandidat zeigt die Oberfläche die Stufe des spätesten erreichten Messpunkts und „lohnt ab“, sobald es bestimmbar ist. Sie zeigt nie Zahl, Betrag oder Prozent (Säule 3). Vor dem ersten Messpunkt steht ab 150 ms „wird gerechnet“ (Brennpunkte und Maßnahmen, Game Feel). Die endgültige Prognose ist die Stufe am Horizont.

**Gültigkeit und Budget**

10. Ein Lauf gilt für den Stand bei seinem Start (Simulationskern Regel 25; Entscheidung des Nutzers, 2026-11-14). Dass die Spielzeit weiterläuft, startet ihn nicht neu. Neu gestartet wird er nur in zwei Fällen: wenn der Spieler eine Maßnahme bestätigt und noch Kandidaten offen sind, und wenn er die Oberfläche neu öffnet oder den Katalog neu liest. Schließt der Spieler die Oberfläche, wird der Lauf verworfen. Geht der Kern auf Pausiert oder fällt er wegen Rückstand von Live zurück nach Nachholen, verwirft er alle Forks, auch die der Abschlüsse (Simulationskern, Edge Cases; ADR-0001, Entscheidung 3; ADR-0006). Nach einem Rückfall bei offener Oberfläche bleiben die Kandidaten erhalten: Der Lauf geht nach Wartet und startet beim nächsten Wechsel auf Live vom dann aktuellen Stand neu.
11. **Budget.** Die Prognose rechnet nur in Live und nur in den Zeitscheiben, die der Kern ihr zuteilt (Simulationskern Regel 25; ADR-0001, Entscheidung 3; ADR-0006, Abschnitt 1). Je Bild rechnen zuerst die Live-Ereignisse, dann die Prognose, zuletzt die Kontrollverläufe des Nachweises. Innerhalb des Prognose-Budgets rechnen zuerst die Abschlüsse, der älteste zuerst, danach der sichtbare Lauf. Bis zur Erstanzeige des sichtbaren Laufs (erste Stufe, Zustand Reift) bekommt die Prognose das ganze Restbudget nach den Live-Ereignissen. Ab der Erstanzeige erhalten die Kontrollverläufe mindestens den Anteil `kontroll_anteil_min` des Restbudgets, solange Kontrollaufträge offen sind; die Prognose bekommt den Rest. Laufen nur Abschlüsse ohne sichtbaren Lauf, gilt der Mindestanteil `kontroll_anteil_min` sofort. Die Erstanzeige gilt je Lauf: Nach jedem Neustart (Regel 10) bekommt die Prognose bis zur ersten Stufe des neuen Laufs wieder das ganze Restbudget. So steht der Nachweis während des Planens nicht dauernd auf „wird gerechnet“, und die Prognose wird um höchstens diesen Anteil langsamer. So ist eine bestätigte Maßnahme möglichst schnell fertig gerechnet, bevor der Spieler die App schließt. Der neue Lauf nach einem Bestätigen zeigt so lange „wird gerechnet“ (Entscheidung des Nutzers, 2026-11-14).

**Bestätigen und Ablage**

12. **Abschluss.** Nimmt der Kern einen bestätigten Kandidaten an und hat die Maßnahme einen eigenen Nachweis, rechnen dessen Kandidaten-Fork und der Basis-Fork als Abschluss bis zum Horizont weiter. Der Abschluss gehört zur Eingriffs-ID der angenommenen Maßnahme. Die übrigen Forks des Laufs fallen weg. Wird das Kommando abgelehnt oder ist es `nicht_gesichert`, gibt es keinen Abschluss. Eine angenommene Maßnahme ohne eigenen Nachweis bekommt ebenfalls keinen Abschluss; ihr Ablage-Eintrag endet beim Bestätigen (Edge Cases; Entscheidung des Nutzers, 2026-11-14). Es laufen höchstens `abschluesse_max` Abschlüsse zugleich. Kommt ein weiterer hinzu, endet der älteste laufende als „Abgelegt unvollständig“ (Design-Review 2026-11-14).
13. **Ablage** je Eingriffs-ID (Entscheidung des Nutzers, 2026-11-14). Sie enthält:
    - die Art des Kommandos;
    - `delta` und die Erlöse der Basis `erl(Basis)` an jedem erreichten Messpunkt;
    - die Stufe am spätesten erreichten Messpunkt;
    - „lohnt ab“;
    - ob die Maßnahme einen eigenen Nachweis hat;
    - ob der Abschluss vollständig ist.

    Die Ablage wächst mit jedem Messpunkt. Sie liegt in den Verwaltungsdaten des Spielstands unter dem Schlüssel `prognose` mit eigener Version. Zur Prüfsumme gehört sie nicht (Simulationskern Regel 26, Spielstand Regeln 6 und 12). Höchstens `ablage_max` Einträge werden gehalten. Beim Überlauf fällt zuerst der älteste Eintrag ohne eigenen Nachweis weg, danach der älteste überhaupt (Entscheidung des Nutzers, 2026-11-14).
14. **Sichtbare Erwartung.** Bei Maßnahmen mit eigenem Nachweis bleibt die Messing-Strichelung bis zum Nachweis stehen (Brennpunkte und Maßnahmen, Bestätigte Prognose; bestätigt vom Nutzer, 2026-11-14). Sie zeigt die Stufe am letzten erreichten Messpunkt, der höchstens so lang ist wie die Spielzeit seit der Annahme. Ist das Nachweis-Fenster schon beendet, zählt die Spielzeit nur bis zu seinem Ende (Formel `strich_m`). Vor dem ersten solchen Messpunkt steht kein Strich. Lag die Annahme weniger als einen Messpunkt vor dem Fensterende, zeigt der Strich nach dem Fensterende die Stufe des ersten Messpunkts, sobald dieser in der Ablage liegt (wie `sp` im Nachweis; W1 des Cross-GDD-Reviews, Entscheidung des Nutzers, 2026-11-21). So zeigt die Karte beim Nachweis genau die Stufe, mit der der Nachweis vergleicht (Nachweis, Formel `vergleich`, `sp`; Entscheidung des Nutzers nach dem Re-Review, 2026-11-14). Die Stufe am Horizont bleibt dem Sheet vorbehalten (Regel 9). Endet der Abschluss unvollständig, entfällt die stehende Strichelung, und der Nachweis erscheint später ohne Vorstrich. So zeigt die Karte nie eine Erwartung, die der Nachweis „ohne Prognose“ nennt (Entscheidung des Nutzers, 2026-11-14). Gezeichnet wird sie von Karte und Netzdarstellung.
15. **Keine Wirkung nach außen.** Die Prognose schreibt nie in Log, Journal oder Ereignisstrom. Sie vergibt keine Eingriffs-IDs im Hauptverlauf, erhöht keinen Fehlerzähler des Hauptverlaufs und hält keinen Simulationszustand. Nach dem Laden gibt es weder Lauf noch Abschluss, nur die Ablage. Abschlüsse, die vor dem Laden noch liefen, sind darin als unvollständig vermerkt.

### States and Transitions

**Lauf**

| Zustand | Bedeutung | Übergang |
| ---- | ---- | ---- |
| Ruht | kein Lauf | → Rechnet, wenn eine Oberfläche Kandidaten liefert und der Kern in Live ist; → Wartet, wenn er nicht in Live ist |
| Wartet | Kandidaten liegen vor, der Kern ist nicht in Live; noch keine Forks; Anzeige „wird gerechnet“ | → Rechnet beim Wechsel auf Live, mit der Startsekunde dieses Wechsels; → Ruht beim Schließen der Oberfläche; liefert eine andere Oberfläche Kandidaten, ersetzen sie die wartenden, und der Zustand bleibt Wartet; Pausiert ändert nichts, weil es keine Forks gibt |
| Rechnet | Forks angelegt, noch kein Messpunkt erreicht | → Reift am ersten Messpunkt; → Verworfen |
| Reift | Stufe sichtbar, Horizont noch nicht erreicht | → Fertig am Horizont; → Verworfen |
| Fertig | alle Forks am Horizont, Anzeige endgültig | → Ruht beim Schließen der Oberfläche; → Verworfen, wenn eine andere Oberfläche Kandidaten liefert, der Kern pausiert oder wegen Rückstand nach Nachholen zurückfällt |
| Verworfen | Oberfläche geschlossen, neuer Lauf, Kern pausiert oder Rückfall nach Nachholen | → Ruht; nach einem Rückfall bei offener Oberfläche → Wartet (Regel 10) |

Bestätigt der Spieler in Rechnet, Reift oder Fertig, geht der angenommene Kandidat in einen Abschluss. Offene Kandidaten bekommen einen neuen Lauf (Regel 10).

**Abschluss (je Eingriffs-ID)**

| Zustand | Bedeutung | Übergang |
| ---- | ---- | ---- |
| Läuft | Basis- und Kandidaten-Fork rechnen weiter, vor dem sichtbaren Lauf; ab der Erstanzeige (ohne sichtbaren Lauf sofort) teilt die Prognose ihr Budget mit den Kontrollverläufen (Regel 11) | → Abgelegt vollständig am Horizont; → Abgelegt unvollständig |
| Abgelegt vollständig | alle Messpunkte in der Ablage | Endzustand |
| Abgelegt unvollständig | Kern pausiert, Rückfall nach Nachholen, Tab geschlossen, Neuladen oder Überlauf von `abschluesse_max`; die Messpunkte bis dahin bleiben, die stehende Strichelung entfällt (Regel 14) | Endzustand |

### Interactions with Other Systems

| System | Hinein in die Prognose | Heraus aus der Prognose | Eigentümer der Schnittstelle |
| ---- | ---- | ---- | ---- |
| Simulationskern | Fork mit Prognose-Seed, Scheibenbudget, Signal Pausiert | Prognose-Kommando im Fork | Kern (Regel 25) |
| Brennpunkte und Maßnahmen | Kandidaten des Sheets, Annahme mit Eingriffs-ID, Hinweis „Ohne eigenen Nachweis“ | Stufe und „lohnt ab“ je Kandidat | Prognose (Schnittstelle Lauf) |
| Entscheidungs-Oberfläche | Kandidat aus Grundsätze-Blatt, Linien-Panel und „Nach dem Schiffskauf“ (IV7) | Stufe, „lohnt ab“, Zustand des Laufs | Prognose |
| Wirtschaft und Abrechnung | Lesesicht im Fork: Erlöse und Betriebskosten | nichts | Wirtschaft |
| Nachweis | Definition des Messwerts; Annahmezeit t_i und Fensterende t_ende für `strich_m` | Stufen und Schwellen, Ablage | Nachweis (Messwert), Prognose (Stufen und Schwellen) |
| Spielstand | Verwaltungsabschnitt `prognose` beim Laden | Ablage beim Sichern | Spielstand; Simulationskern Regel 26 |
| Karte und Netzdarstellung | nichts | Stufe, Stärke, Bahn der bestätigten Strichelung | Prognose |
| Test-Messung | nichts | Ablage für die Trefferquote | Prognose |

## Formulas

Alle Werte sind Ganzzahlen. Geld ist eine Rohzahl mit `skala_geld` = 100 (Wirtschaft und Abrechnung). Divisionen nutzen `rund_div`, und das Vorzeichen wird außen gesetzt (Simulationskern Regeln 7 und 8). `wert_kumuliert`, `basis` und `stufe` stammen aus dem Nachweis. Hier werden sie auf Forks und Messpunkte angewandt, damit beide Systeme dieselben Stufen zeigen. Die Schwellen besitzt die Prognose (Entscheidung des Nutzers, 2026-11-14). `systems-designer` konsultiert.

### prognose_seed

The prognose_seed formula is defined as:

`s1 = zufall_wert(welt_seed, start_s >> 32, ART_PROGNOSE_SEED, start_s & 0xFFFFFFFF)`; `prognose_seed = zufall_wert(s1, 0, ART_PROGNOSE_SEED, log_laenge)`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| welt_seed | int | 0 bis 2^32−1 | calculated | Seed der Welt im Zustand (Simulationskern, `zufall_wert`) |
| start_s | int | 0 bis 2^40 | calculated | Startsekunde des Laufs |
| log_laenge | int | 0 bis 2^32−1 | calculated | Länge des Kommando-Logs beim Start |
| ART_PROGNOSE_SEED | int | 65535 | constant | Reservierte Ereignisart-ID (Simulationskern Regel 25; bestätigt vom Nutzer, 2026-11-21) |
| s1 | int | 0 bis 2^32−1 | calculated | Zwischenwert |
| prognose_seed | int | 0 bis 2^32−1 | calculated | Ersetzt `welt_seed` in allen Forks des Laufs |

**Output Range:** 0 bis 2^32−1. Es gibt keine neue Hash-Konstante: `zufall_wert` wird zweimal als reine Funktion aufgerufen, weil `index` nur 32 Bit fasst. Der Zustand ändert sich dabei nicht. Die eigene Ereignisart trennt den Seed von allen Ziehungen des Hauptverlaufs.
**Example:** welt_seed 123456789, start_s 1794096000, log_laenge 42. Daraus folgt s1 = zufall_wert(123456789, 0, 65535, 1794096000), dann prognose_seed = zufall_wert(s1, 0, 65535, 42). Den Zahlenwert liefert der Testvektor aus dem Spike.

### erl und be am Messpunkt

The be formula is defined as:

`erl(f, m) = wert_kumuliert(erloes, start_s + m) − wert_kumuliert(erloes, start_s)`; `be(f, m) = wert_kumuliert(betriebsergebnis, start_s + m) − wert_kumuliert(betriebsergebnis, start_s)`, jeweils im Fork f

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| f | enum | Basis, Kandidat 1 bis n | calculated | Fork |
| m | int | Wert aus `messpunkte_s` | data file | Messpunkt in s ab Start |
| wert_kumuliert | int | ±(2^63−1) | calculated | Formel des Nachweises, im Fork gelesen |
| erl | int | 0 bis 9·10^15 | calculated | Erlöse seit Laufstart |
| be | int | ±9·10^15 | calculated | Betriebsergebnis seit Laufstart |

**Output Range:**
- Gemessen wird in der Sekunde start_s + m, nachdem alle Ereignisse dieser Sekunde gelaufen sind (Konvention aus Simulationskern Regel 17).
- Ein Stichtag in dieser Sekunde ist schon eingearbeitet.
- Eine Periode, die über den Messpunkt reicht, zählt anteilig über `betrieb_periode` mit Periodenende t (Wirtschaft und Abrechnung).
- Käufe, Kredit, Zinsen und Tilgung zählen nie. Ein Kandidat mit mehr Schiffen trägt deren Betriebskosten, aber keinen Kaufpreis.
- Ein gesättigter Summand macht den Messpunkt ungültig (`wert_gueltig`, Nachweis).

**Example:** 1 Küstenfrachter, 65 sm, Füllung 50 % (Wirtschaft und Abrechnung: im Tagesmittel 23 320 Geld Erlös und 8 000 Geld Betrieb, roh 2 332 000 und 800 000), Basis-Fork. Die Tabelle zeigt Rohwerte. Das Beispiel ist illustrativ und nimmt linear verteilte Erlöse an. Im Spiel bucht Wirtschaft den Erlös je Ablieferung (Wirtschaft und Abrechnung Regel 5), `erl` steigt also in Stufen, und ohne Ablieferung bis zum Messpunkt ist es 0. Nur der Betrieb wächst je Sekunde.

| m | erl(Basis) | Betrieb | be(Basis) |
| ---- | ---- | ---- | ---- |
| 3 600 | 97 167 | 33 333 | 63 834 |
| 14 400 | 388 667 | 133 333 | 255 334 |
| 43 200 | 1 166 000 | 400 000 | 766 000 |
| 86 400 | 2 332 000 | 800 000 | 1 532 000 |
| 172 800 | 4 664 000 | 1 600 000 | 3 064 000 |

### delta

The delta formula is defined as:

`delta(k, m) = clamp(be(k, m) − be(Basis, m), −deckel, +deckel)`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| k | int | 1 bis `massnahmen_je_brennpunkt` | calculated | Kandidat |
| deckel | int | 9·10^15 | constant | Klemme wie im Nachweis, unter 2^53 |
| delta | int | ±deckel | calculated | Wirkung des Kandidaten am Messpunkt |

**Output Range:** ±deckel. Im Spiel greift die Klemme nie. Bei einem nicht prognostizierbaren Kandidaten entfällt delta.
**Example:** Kandidat „zweites Schiff“, illustrativ. Mehr Erlös: 0 / 100 000 / 500 000 / 1 300 000 / 2 800 000. Mehr Betrieb: 33 333 / 133 333 / 400 000 / 800 000 / 1 600 000. Daraus folgt delta = −33 333 / −33 333 / +100 000 / +500 000 / +1 200 000.

### basis_m

The basis_m formula is defined as:

`basis_m = max(min(erl(Basis, m), deckel), max(1, rund_div(m · bk_min, 86 400)))`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| erl(Basis, m) | int | 0 bis 9·10^15 | calculated | Erlöse des Basis-Forks bis m |
| bk_min | int | 1 bis 10^9, Start 800 000 | calculated | Kleinstes `betriebskosten_tag` aller Schiffsklassen (Weltdaten) |
| basis_m | int | 1 bis deckel | calculated | Bezug der Stufe; wie `basis` im Nachweis, mit Basis-Fork statt Kontrollverlauf (Entscheidung des Nutzers, 2026-11-14) |

**Output Range:** Der Wert ist mindestens der Betrieb eines Schiffs der günstigsten Klasse über m und wegen `max(1, …)` nie 0, auch bei `bk_min` = 1 und kurzen Messpunkten (wie `basis_boden` im Nachweis). Erlöse sind nie negativ, eine negative Basis gibt es nicht.
**Example:** m 3 600: max(97 167, 33 333) = 97 167. Ohne Erlös bei m 172 800: 1 600 000.

### stufe

The stufe formula is defined as:

`d = min(|delta|, deckel)`; `ebene = [d·1000 ≥ stufe_klein_pm · basis_m] + [d·1000 ≥ stufe_mittel_pm · basis_m] + [d·1000 ≥ stufe_gross_pm · basis_m]`; `stufe_idx = sign(delta) · ebene`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| d | int | 0 bis deckel | calculated | Betrag der Wirkung |
| stufe_klein_pm | int | 10 bis 50, Start 20 | data file | Ab hier klein, darunter kaum Wirkung; gemeinsam mit Nachweis, Eigentümer Prognose |
| stufe_mittel_pm | int | 50 bis 150, Start 80 | data file | Ab hier mittel; gemeinsam mit Nachweis |
| stufe_gross_pm | int | 120 bis 400, Start 200 | data file | Ab hier groß; gemeinsam mit Nachweis |
| ebene | int | 0 bis 3 | calculated | Anzahl erreichter Schwellen |
| stufe_idx | int | −3 bis +3 | calculated | Vorzeichen ist die Richtung, 0 heißt kaum Wirkung, 1 bis 3 ist die Stärke |

**Output Range:** −3 bis +3. Die Formel kommt ohne Division aus; das größte Produkt (9·10^18) liegt unter 2^63−1. Die Schwellen müssen streng ansteigen. Zu den Startwerten: 2 % sind das Rauschen, das bei gemeinsamem Seed nach auseinanderlaufenden Pfaden bleibt. 8 % sind spürbar, 20 % sind „ein Fünftel mehr“. Die Werte sind vorläufig und werden per Simulation gegen die Verteilung von |delta| / basis_m geprüft. Frühe Messpunkte springen stärker, weil eine einzelne Lieferung dort viel ausmacht.
**Example:** Werte von oben, also mit der linearen Annahme; die Schwelle ist pm · basis_m / 1000, gerundet. Hat die Basis bis 1 h noch nichts abgeliefert, greift der Boden (33 333). Dann sinken die Schwellen bei 1 h, die Stufe bleibt hier aber −3:

| m | delta | basis_m | Schwellen klein / mittel / groß | stufe_idx |
| ---- | ---- | ---- | ---- | ---- |
| 1 h | −33 333 | 97 167 | 1 943 / 7 773 / 19 433 | −3 |
| 4 h | −33 333 | 388 667 | 7 773 / 31 093 / 77 733 | −2 |
| 12 h | +100 000 | 1 166 000 | 23 320 / 93 280 / 233 200 | +2 |
| 24 h | +500 000 | 2 332 000 | 46 640 / 186 560 / 466 400 | +3 |
| 48 h | +1 200 000 | 4 664 000 | 93 280 / 373 120 / 932 800 | +3 |

Die Tabelle rundet die Schwellen nur zur Anschauung. Maßgeblich ist der Vergleich `d·1000 ≥ pm·basis_m` ohne Division: Bei basis_m = 97 167 ergibt d = 1 943 noch Ebene 0, erst d = 1 944 ergibt Ebene 1.

### lohnt_ab

The lohnt_ab formula is defined as:

`j* = max{ j ∈ 1..r : stufe_idx_j ≤ 0 }` (0, wenn es kein solches j gibt); `lohnt_ab = messpunkte_s[j* + 1]`, wenn j* < r, sonst entfällt die Angabe

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| r | int | 0 bis 5 | calculated | Erreichte Messpunkte; wegen der Reihum-Rechnung immer die ersten r |
| stufe_idx_j | int | −3 bis +3 | calculated | Stufe am Messpunkt j |
| j* | int | 0 bis r | calculated | Letzter Messpunkt ohne Plus |
| lohnt_ab | int | ein Wert aus `messpunkte_s` oder entfällt | calculated | Ab hier durchgehend Plus |

**Output Range:** Bei r = 0 entfällt die Angabe. Bis r = 5 ist sie vorläufig und kann sich nach vorn oder hinten verschieben.
**Example:** −3, −2, +2, +3, +3 ergibt j* = 2, also „lohnt ab 12 h“. Bei r = 3 lautet die Angabe gleich, ist aber vorläufig.

### strich_m

The strich_m formula is defined as:

`strich_m = max{ m ∈ messpunkte_s : m erreicht, m ≤ min(t, t_ende) − t_i }`; gibt es keinen solchen Messpunkt, gilt nach dem Fensterende (t ≥ t_ende) der erste Messpunkt, sobald er in der Ablage liegt (wie `sp` im Nachweis); sonst steht kein Strich. Die Stufe des Strichs ist `stufe_idx` an `strich_m`.

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| t | int | 0 bis 2^40 | calculated | Aktuelle Spielzeit im Hauptverlauf |
| t_i | int | 0 bis 2^40 | calculated | Spielzeit der Annahme des Eingriffs i (wie `t_i` im Nachweis; `t_z` ist dort der Zwischenstand) |
| t_ende | int | t_i bis 2^40 oder offen | calculated | Ende des Nachweis-Fensters (Simulationskern Regel 17); solange das Fenster offen ist, gilt t |
| m erreicht | bool | – | calculated | Der Messpunkt liegt in der Ablage |
| strich_m | int | ein Wert aus `messpunkte_s` oder keiner | calculated | Messpunkt, dessen Stufe die Karte zeigt |

**Output Range:** Ein Messpunkt oder keiner. Solange das Fenster läuft, gibt es in der ersten Stunde nach der Annahme keinen. Nach dem Ende des Fensters ändert sich `strich_m` nur noch, wenn der Abschluss einen Messpunkt nachliefert, der vor dem Fensterende liegt. Nach dem Fensterende entspricht der Wert immer dem Messpunkt von `sp` im Nachweis, auch wenn der Eingriff weniger als 1 h vor dem Fensterende lag.
**Example:** Stufen −3, −2, +2, +3, +3, Annahme bei t_i. Bei t_i + 1 800 steht kein Strich, bei t_i + 3 600 Minus · groß, bei t_i + 36 000 (10 h) Minus · mittel (4 h), bei t_i + 172 800 Plus · groß. Endet das Fenster bei t_i + 36 000, bleibt der Strich bis zum Nachweis bei Minus · mittel; das ist `sp`.

### lauf_rechenzeit

The lauf_rechenzeit formula is defined as:

`lauf_us(m) = (n + 1) · (fork_us + rund_div(m · q_ns, 1000))`; `lauf_wand_us(m) = ⌈lauf_us(m) / scheiben_budget_us⌉ · frame_us`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| n | int | 1 bis 3 | calculated | Kandidaten; der Lauf hat n + 1 Forks |
| m | int | Wert aus `messpunkte_s` | data file | Spielzeit, bis zu der alle Forks gerechnet haben |
| fork_us | int | Platzhalter 10 000, gemessen 561 | calculated | Kosten einer Zustandskopie (Simulationskern) |
| q_ns | int | Platzhalter 11 574, Spike-Schätzung 2 407 | calculated | Rechendichte (Simulationskern) |
| scheiben_budget_us | int | 8 667 | calculated | Budget je Bild (Simulationskern) |
| frame_us | int | 16 667 | calculated | Bildzeit (Simulationskern) |

**Output Range:** Der Wert ist eine Obergrenze für den Fall, dass die Prognose das ganze Scheibenbudget bekommt. Live-Ereignisse gehen vor, und laufende Abschlüsse rechnen vor dem sichtbaren Lauf (Regel 11). Ein Abschluss mit 2 Forks braucht bis zum Horizont etwa 1,6 s mit Spike-Werten und etwa 7,7 s mit Platzhaltern. Er wächst linear mit n + 1 und m. Die Kernformel `prognose_rechenzeit` rechnet einen Fork; der Faktor n + 1 kommt hier dazu.
**Example:**

| Annahme (4 Forks) | Bis zum ersten Messpunkt (1 h) | Bis Fertig (48 h) |
| ---- | ---- | ---- |
| Platzhalter | 206 664 µs, 24 Bilder, etwa 0,40 s | 8 039 948 µs, 928 Bilder, etwa 15,5 s |
| Spike | 36 904 µs, 5 Bilder, etwa 83 ms | 1 665 964 µs, 193 Bilder, etwa 3,2 s |

Die Erstanzeige unter `prognose_erstanzeige_us` (100 ms) hält nur mit den Spike-Werten. Bis zum ersten Messpunkt steht ab 150 ms „wird gerechnet“. Ob das reicht, klärt Prüfpunkt A (Open Questions).

### ablage_groesse

The ablage_groesse formula is defined as:

`eintrag_byte = 4 + 5 · 1 + 5 · 8 + 5 · 8 = 89`; `ablage_byte = ablage_max · eintrag_byte`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| eingriffs_id | int | 4 Byte | calculated | Eingriffs-ID der Maßnahme |
| Art, erreicht, stufe_idx, Index von lohnt_ab, Flags | int | je 1 Byte | calculated | Flags: eigener Nachweis, vollständig, ungültig |
| delta, erl(Basis) | int | je 5 · 8 Byte | calculated | Je Messpunkt |
| ablage_max | int | 128 bis 512, Start 256 | data file | Höchstzahl der Einträge |

**Output Range:** 89 Byte je Eintrag binär. Als Text sind es etwa 300 Byte; das Godot-JSON verträgt die Werte, weil alle unter 2^53 liegen.
**Example:** Die Test-Messung braucht im schlimmsten Fall 14 Tage · 4 Besuche · 3 Eingriffe mit Nachweis = 168 Einträge. Bei `ablage_max` = 256 sind das 22 784 Byte binär, etwa 80 KB als Text. Die übrigen 88 Einträge reichen für Maßnahmen ohne eigenen Nachweis.

## Edge Cases

`systems-designer` nicht konsultiert (Lean-Modus); vor der Produktion manuell prüfen.

**Kandidat und Lauf**

- **If der Fork einen Kandidaten ablehnt** (zum Beispiel weil das Ziel im Fork schon erreicht ist): Der Kandidat zeigt „keine Prognose“, ohne Messing und ohne Stufe. Bestätigen bleibt möglich, weil das Planen nie gesperrt wird (Säule 4). Es entsteht weder ein Abschluss noch ein Eintrag in der Ablage.
- **If Kandidat und Basis an allen Messpunkten gleich sind:** `stufe_idx` ist 0, angezeigt wird „kaum Wirkung“ ohne Strich.
- **If der Kern nicht in Live ist** (Laden, Nachholen): Es startet kein Lauf, der Zustand ist Wartet. Die Oberfläche zeigt „wird gerechnet“, bis Live erreicht ist. Dann startet der Lauf vom aktuellen Stand.
- **If der Spieler die Wahl im Grundsätze-Blatt, im Linien-Panel oder in „Nach dem Schiffskauf“ schnell wechselt:** Jede neue Wahl verwirft den alten Lauf und startet einen neuen (Regel 2).
- **If der Spieler dieselbe Oberfläche schließt und wieder öffnet:** Der neue Lauf hat eine neue Startsekunde und damit einen neuen Seed. Eine Stufe nahe an einer Schwelle kann dadurch kippen. Das ist gewollt: Die Prognose ist eine Schätzung, und der Spieler kann so keine echten Zufallszüge auslesen.

**Messung**

- **If die Basis bis zu einem Messpunkt keinen Erlös hat:** Es greift der Boden aus `basis_m`. Eine einzelne Lieferung kann dann „groß“ ergeben, vor allem bei 1 h und 4 h und in neuen Netzen.
- **If ein Wert an einem Messpunkt ungültig ist** (eine Summe ist gesättigt, `wert_gueltig`): Erlöse und Betriebskosten sind kumuliert und fallen nie, deshalb bleibt eine gesättigte Summe gesättigt. Ab dem ersten ungültigen Messpunkt sind alle späteren ungültig. Der Lauf misst dort nicht weiter: Dieser und alle späteren Messpunkte gelten als nicht erreicht, r zählt nur die gültigen, und `lohnt_ab` bleibt wohldefiniert. Die Stufe kommt vom letzten gültigen Messpunkt. Die Ablage setzt im Flag-Byte das Bit „ungültig“, und der Eintrag ist unvollständig.
- **If im Fork der Fehlerzähler steigt:** Die Prognose läuft normal weiter. Der Zähler gilt nur im Fork (Simulationskern, Edge Cases), der Hauptverlauf bleibt unberührt.
- **If ein Kandidat erst Minus und später Plus bringt:** Das Sheet zeigt die Stufe des spätesten Messpunkts und „lohnt ab“. Das frühe Minus erscheint dort nur während des Nachreifens. Das ist die Antwort auf das Konzeptrisiko „Maßnahmen, die sich erst später lohnen“. Nach dem Bestätigen folgt der stehende Strich der vergangenen Spielzeit (Regel 14) und zeigt das frühe Minus, bis der Messpunkt mit Plus erreicht ist. Der Spieler hat „lohnt ab …“ im Sheet gelesen; der Strich bestätigt das zur rechten Zeit.

**Bestätigen und Abschluss**

- **If der Spieler vor dem ersten Messpunkt bestätigt:** Der Abschluss startet trotzdem. Die stehende Strichelung erscheint wie bei jeder Annahme erst, wenn seit der Annahme 1 h Spielzeit vergangen ist und der Abschluss den Messpunkt 1 h erreicht hat (Formel `strich_m`).
- **If das Ziel zwischen Prognose und Bestätigen erreicht wurde:** Das besitzende System meldet `soll_unveraendert`, `takt_unveraendert` oder `wahl_unveraendert`. Es entsteht kein Abschluss, und die Oberfläche liest den Katalog neu (Brennpunkte und Maßnahmen, Edge Cases).
- **If eine Maßnahme keinen eigenen Nachweis hat** (das Fenster hat schon `eingriffe_nachweis_max` Maßnahmen; Investitionen zählen nicht mit, Cross-Review D5): Es gibt keinen Abschluss (Regel 12). Der Ablage-Eintrag behält die bis zum Bestätigen erreichten Messpunkte und gilt als unvollständig. Es erscheint keine stehende Strichelung (Regel 14).
- **If zwischen dem Start des Laufs und dem Bestätigen Spielzeit vergeht:** Die Prognose bleibt beim Stand vom Start und wird nicht neu gestartet (Regel 10). Im Hauptverlauf wirkt die Maßnahme etwas später. Diese Abweichung fließt in die Trefferquote ein.
- **If der Kern während eines Abschlusses pausiert, wegen Rückstand von Live nach Nachholen zurückfällt oder der Tab geschlossen oder neu geladen wird:** Der Abschluss endet als „Abgelegt unvollständig“ und wird nie fortgesetzt (Regel 15). Die Messpunkte bis dahin bleiben in der Ablage. Die stehende Strichelung entfällt (Regel 14), auch nach dem Laden. Liegt der Messpunkt, den der Nachweis braucht, trotzdem in der Ablage, vergleicht der Nachweis normal; er erscheint dann ohne Vorstrich. Damit das selten passiert, rechnen Abschlüsse vor dem sichtbaren Lauf (Regel 11).
- **If ein weiterer Abschluss beginnt, während schon `abschluesse_max` laufen** (etwa weil ein neuer Besuch ein Fenster schließt, bevor alte Abschlüsse fertig sind): Der älteste laufende Abschluss endet als „Abgelegt unvollständig“, mit denselben Folgen wie beim Pausieren. Höchstens `abschluesse_max` Abschlüsse (Start 3, also 6 Forks) rechnen neben einem Lauf mit 4 Forks (Regel 12).

**Ablage**

- **If die Ablage `ablage_max` erreicht:** Zuerst entfällt der älteste Eintrag ohne eigenen Nachweis, danach der älteste überhaupt (Regel 13).
- **If das Nachweis-Fenster zwischen zwei Messpunkten endet:** Die Ablage liefert alle Messpunkte. Welcher Punkt verglichen wird, legt der Nachweis fest: der letzte Messpunkt, der höchstens so lang wie das Fenster ist (Nachweis, Formel `vergleich`).

## Dependencies

**Prognose hängt ab von**

| System | Art | Schnittstelle | Status |
| ---- | ---- | ---- | ---- |
| Simulationskern | hart | Fork mit Ersatz-Seed (`prognose_seed`, Ereignisart `ART_PROGNOSE_SEED`, Regel 25), Scheibenbudget, Signal Pausiert, Prognose-Ablage als Verwaltungsdaten (Regel 26) | Approved |
| Brennpunkte und Maßnahmen | hart | Kandidaten des Sheets, Annahme mit Eingriffs-ID, Hinweis „Ohne eigenen Nachweis“ | Approved |
| Wirtschaft und Abrechnung | hart | Lesesicht im Fork: Erlöse, Betriebskosten, `betrieb_periode` | Approved |
| Nachweis | hart | `wert_kumuliert`, `wert_gueltig`, Form der `basis`, Messwert | Approved |
| Weltdaten | hart | `bk_min`, das kleinste `betriebskosten_tag` | Approved |
| Spielstand | hart für die Ablage | Verwaltungsabschnitt `prognose` mit Version | Approved |
| Entscheidungs-Oberfläche | weich | Kandidaten aus Grundsätze-Blatt, Linien-Panel und „Nach dem Schiffskauf“; ohne sie gibt es nur Prognosen im Brennpunkt-Sheet | Approved |
| Fracht und Nachfrage, Engpass und Grundsätze, KI-Reederei, Investitionen und Netzstile, Ereignisse (klein) | weich | laufen im Fork mit ihrem ganzen Zustandsschlüssel mit; keine eigene Schnittstelle (Cross-Review A6) | Approved |

**Von Prognose hängen ab**

| System | Art | Schnittstelle | Status |
| ---- | ---- | ---- | ---- |
| Nachweis | hart | Schwellen `stufe_klein_pm`, `stufe_mittel_pm`, `stufe_gross_pm`; Ablage für `vergleich` | Approved |
| Karte und Netzdarstellung | hart | Stufe, Stärke, Bahn der stehenden Strichelung | Approved |
| Entscheidungs-Oberfläche | hart | Stufe, „lohnt ab“, Zustand des Laufs | Approved |
| Test-Messung | hart | Ablage; Vergleich über den Nachweis; Anteil unvollständiger Abschlüsse aus dem Flag „vollständig“ | Approved |
| Einstieg | weich | erster Brennpunkt mit Prognose im Onboarding | Approved |

Liniennetz und Takt, Fracht und Nachfrage, Schiffe und Reisen sowie Engpass und Grundsätze laufen im Fork nur mit. Eine eigene Schnittstelle zur Prognose haben sie nicht. Die KI-Reederei rechnet im Fork ihre Züge neu, unabhängig vom `prognose_seed` (KI-Reederei Regel 9, AC-34).

**Rückrichtung:** Simulationskern, Wirtschaft und Abrechnung, Brennpunkte und Maßnahmen, Spielstand sowie Engpass und Grundsätze nennen Prognose bereits. Weltdaten nennt Prognose im Überblick als Leser der Klassenwerte; ein Nachtrag ist dort nicht nötig. Der Systemindex, Zeile 10, bekommt Nachweis, Weltdaten und Spielstand dazu.

## Tuning Knobs

Abgeleitet aus dem Formel-Vorschlag von `systems-designer`. Alle Stellschrauben dieses GDD sind Klasse B im Sinn des Simulationskerns: Sie betreffen nur Rechenzeit, Speicher oder Anzeige, weil Forks und Ablage nie in den Zustand oder die Prüfsumme eingehen (Regel 15; Simulationskern Regel 26). Sie stehen in der Klasse-B-Datei, und eine Änderung erhöht die Regeldaten-Version nicht (ADR-0004, Abschnitt 1). Ausdrücklich gilt das für `horizont_s` und `abschluesse_max` sowie für das gelesene `eingriffe_nachweis_max` (Simulationskern, Tuning Knobs). Alle Startwerte sind vorläufig: Die Schwellen werden per Simulation gegen die Verteilung von |delta| / basis_m geprüft, die Rechenzeit an Prüfpunkt A.

| Knob | Startwert | Sicherer Bereich | Zu hoch | Zu niedrig | Wirkt auf |
| ---- | ---- | ---- | ---- | ---- | ---- |
| `horizont_s` | 172 800 | gleich `fenster_max_s` | rechnet über das Nachweis-Fenster hinaus, längere Rechenzeit | lange Nachweis-Fenster ohne passenden Messpunkt | Regel 6, `lauf_rechenzeit` |
| `messpunkte_s` | 3 600, 14 400, 43 200, 86 400, 172 800 | 2 bis 5 Punkte, streng aufsteigend, erster ≥ 900, letzter = `horizont_s`; je Punkt ein Sprachschlüssel für „lohnt …“ in denselben Daten | mehr Punkte vergrößern die Ablage; ein später erster Punkt verzögert die erste Stufe | ein früher erster Punkt lässt die Stufe stark springen | Regeln 6, 8, 9; `lohnt_ab`; `ablage_groesse` |
| `stufe_klein_pm` | 20 | 10 bis 50 | vieles erscheint als „kaum Wirkung“ | Rauschen erscheint als „klein“ | `stufe`; Nachweis |
| `stufe_mittel_pm` | 80 | 50 bis 150 | „mittel“ wird selten | fast alles wird „mittel“ | `stufe`; Nachweis |
| `stufe_gross_pm` | 200 | 120 bis 400 | „groß“ erscheint fast nie | „groß“ wird inflationär | `stufe`; Nachweis |
| `ablage_max` | 256 | 128 bis 512 | der Spielstand wächst (89 Byte je Eintrag) | die Test-Messung verliert Einträge | Regel 13; Spielstand |
| `abschluesse_max` | 3 | 1 bis 6, mindestens `eingriffe_nachweis_max` | mehr Forks zugleich, mehr Speicher, der sichtbare Lauf wartet länger | Abschlüsse brechen ab, Strichelungen entfallen | Regeln 11, 12; Edge Cases |

**Nur gelesen, nicht hier geführt:** `massnahmen_je_brennpunkt` (Brennpunkte und Maßnahmen); `eingriffe_nachweis_max`, `fenster_max_s`, `prognose_erstanzeige_us` und `kontroll_anteil_min` (Simulationskern, alle Klasse B); die Messgrößen `fork_us` und `q_ns` (Simulationskern); `bk_min` (Weltdaten). `ART_PROGNOSE_SEED` und `deckel` sind Konstanten.

**Wechselwirkungen**

- Die Rechenzeit eines Laufs wächst mit (Kandidaten + 1) · `horizont_s` · `q_ns`.
- Erster Messpunkt · (Kandidaten + 1) entscheidet, ob die erste Stufe unter `prognose_erstanzeige_us` erscheint.
- `horizont_s` muss gleich `fenster_max_s` bleiben. Ändert sich das Nachweis-Fenster, ändern sich `horizont_s` und der letzte Messpunkt mit.
- Ereignisse (klein) verlangt `vorlauf_s` > `horizont_s` (Ladeprüfung 1 dort). Wächst `horizont_s`, muss `vorlauf_s` mitwachsen, sonst lädt die Welt nicht (Nachzug 2026-11-16).
- Die drei Schwellen müssen streng ansteigen. Ein kleiner Boden (`bk_min`) macht frühe Messpunkte empfindlicher.
- Messpunktzahl · `ablage_max` bestimmt die Größe der Ablage.
- Höchstens `abschluesse_max` Abschlüsse zu je 2 Forks laufen neben einem Lauf mit bis zu `massnahmen_je_brennpunkt` + 1 Forks. Weil Abschlüsse vorgehen, verzögert jeder laufende Abschluss die erste Stufe des sichtbaren Laufs.
- Die Schwellen gelten auch im Nachweis. Ändert man sie, rechnet der Nachweis die Prognose-Stufe beim Vergleich mit den aktuellen Schwellen neu (Nachweis, Edge Cases).
- Neben `messpunkte_s` steht je Messpunkt ein Sprachschlüssel für die Wortform „lohnt …“ (Start: sofort, bald, ab einem halben Tag, ab morgen, ab übermorgen). Wer Messpunkte ändert, ändert die Schlüssel mit.

**Prüfung beim Laden:** Die Stellschrauben werden beim Laden gemeinsam mit den Regeldaten der Klasse A geprüft und nie still korrigiert (ADR-0004, Abschnitte 5 und 6). Geprüft wird: Die drei Schwellen steigen streng an und liegen im sicheren Bereich; `abschluesse_max` liegt in 1 bis 6 und ist mindestens `eingriffe_nachweis_max` (INV-3); `messpunkte_s` steigt streng an und hat 2 bis 5 Punkte; der letzte Messpunkt ist gleich `horizont_s` und gleich `fenster_max_s`; jeder Messpunkt hat einen Sprachschlüssel; `vorlauf_s` aus Ereignisse (klein) ist größer als `horizont_s` (INV-2). Verletzt die aktive Klasse-B-Datei eine dieser Bedingungen, wird die ganze Datei abgelehnt, die Vorgaben gelten, ein Protokolleintrag nennt Bedingung und Werte, und das Spiel startet. Verletzen schon die Vorgaben oder die Regeldaten der Klasse A eine Bedingung, startet das Spiel nicht (ADR-0004, Stufen 3 und 4; Weltdaten Edge Cases).

## Visual/Audio Requirements

`art-director` konsultiert. Es gelten die Art Bible, Abschnitte 1 bis 4: Visuelle Regel (Form vor Farbe), Prinzip 2 (Prognose nur am Ort der Entscheidung), Prinzip 3 (Ruhe), Messing nur für Prognose und nur gestrichelt, Messing nie auf dem Knochenweiß-Bogen (1,75:1), dazu die Zeilen zur Farbfehlsicht.

| Fall | Karte | Sheet |
| ---- | ---- | ---- |
| Plus | Messing `#D4A848`, Strich 6 dp an, 4 dp aus, stumpfe Enden; Stärke 1,5, 2 oder 3 dp für klein, mittel, groß (Entscheidung des Nutzers 2026-12-22: Bahnen 4 dp auseinander, Stärken 1,5 / 2 / 3 dp, damit gestapelte Bahnen nicht verschmelzen) | Wort in Knochenweiß `#ECE4D4` auf Petrol-Hoch `#184C58` (7,51:1), daneben das zitierte Muster 24 × 4 dp |
| Minus | Messing, Strich-Punkt 6/2/2/2 dp (Periode 12 dp), gleiche Stärken (Entscheidung des Nutzers, 2026-11-14) | wie Plus, mit dem Strich-Punkt-Muster |
| Kaum Wirkung | kein Strich | nur das Wort; der Platz für das Muster bleibt leer |
| Reift (Messpunkte 1 bis 24 h) | kein Unterschied | „ · vorläufig“ in Knochen-Zwei `#C8C0B0` am Ende der Prognose-Zeile, keine eigene Zeile; es entfällt am Horizont ohne Übergang. Das Kandidaten-Feld ist immer zweizeilig: oben der Name, darunter die Prognose-Zeile (UX-Spec `brennpunkt.md`, L1, Entscheidung des Nutzers 2026-12-07) |
| Wird gerechnet, keine Prognose | kein Strich | Wort in Knochen-Zwei, ohne Spinner |
| `grundsatz_setzen` | offener Messing-Bogen um den Hafen, 4 dp außerhalb des äußersten Taktrings, mindestens 2 × längster Rumpf lang, im routenfreien Sektor gegenüber der Engpass-Marke. Aus dem Grundsätze-Blatt sitzt er am Heimathafen (Entscheidung des Nutzers, 2026-11-14) | wie oben |
| Mehrere Bahnen an einer Route | alle auf der Seite gegenüber den Stundenmarken: die erste 4 dp neben der Route, jede weitere 4 dp weiter außen. Bestätigte Bahnen liegen innen (die älteste zuerst), die gewählte außen; höchstens 3 bestätigte und 1 gewählte | – |
| Nach dem Bestätigen | Die Strichelung bleibt bis zum Nachweis stehen und zeigt die Stufe an `strich_m` (Regel 14). Erreicht die Spielzeit seit der Annahme den nächsten Messpunkt, springen Stärke und Muster ohne Übergang, auch beim Wechsel von Minus zu Plus. Nach dem Ende des Nachweis-Fensters ändert sie sich nicht mehr | – |
| Ohne Strich | Solange das Nachweis-Fenster läuft, steht in der ersten Stunde nach der Annahme kein Strich (Regel 14). War die Stufe an `strich_m` „kaum Wirkung“, wurde kein Messpunkt erreicht oder endete der Abschluss unvollständig, bleibt nichts stehen. Eine schon stehende Strichelung verschwindet beim Abbruch ohne Übergang. Der Nachweis erscheint später ohne Vorstrich (Entscheidungen des Nutzers, 2026-11-14) | – |

Zinnober, Pfeile und spitze Winkel unter 90 Grad sind nie erlaubt. Messing heißt „vorausgerechnet“, nicht „gut“; deshalb gilt es auch für Minus. In Graustufen trennt der Rhythmus die Richtungen: gleichmäßig bei Plus, lang-kurz bei Minus. Ob die Lücken von 2 dp im Freien lesbar bleiben, zeigt ein Gerätetest.

**Audio:** keiner. Ein Ton würde bei jeder Wahl und jedem Nachreifen ticken und Plus oder Minus vor dem Nachweis werten. Brennpunkte und Maßnahmen schließt eigene Töne bereits aus. `audio-director` soll das bestätigen (Open Questions).

**Nötige Ergänzungen der Art Bible:** Minus-Muster in der Formtabelle und in der Farbfehlsicht-Tabelle (Plus gegen Minus), Stapelregel für mehrere Bahnen an einer Route, Grundsatz-Bogen am Hafen samt Nachweis-Bogen, Nachweis ohne Vorstrich, Sprünge der Stufe ohne Übergang, gemeinsames Stufenvokabular für Prognose und Nachweis, Strich folgt der Spielzeit seit der Annahme mit erster Stunde ohne Strich.

## Game Feel

| Moment | Ziel | Startwert |
| ---- | ---- | ---- |
| Kandidat sichtbar bis zur ersten Stufe | erscheint ohne Warten | erste Stufe unter `prognose_erstanzeige_us` (100 ms) auf dem Referenzgerät; dauert es länger, steht ab 150 ms „wird gerechnet“ (Prüfpunkt A). Direkt nach einem Bestätigen rechnen zuerst die Abschlüsse; der neue Lauf zeigt so lange „wird gerechnet“ (etwa 1,6 s je Abschluss mit Spike-Werten, 7,7 s mit Platzhaltern) |
| Messing-Strich nach der Wahl | die Karte antwortet am selben Ort | erst, wenn der erste Messpunkt erreicht ist; ein Platzhalter-Strich würde eine Prognose zeigen, die es noch nicht gibt. Brennpunkte und Maßnahmen ist nachgezogen (2026-11-21) |
| Nachreifen | ruhig | Sprung am Messpunkt ohne Tween und ohne Hervorhebung, höchstens 5 Wechsel; fertig nach etwa 3 bis 15 s (`lauf_rechenzeit`) |
| Bestätigen | fest, nicht feierlich | wie Brennpunkte und Maßnahmen. Der Vorschau-Strich der Wahl verschwindet ohne Übergang; der stehende Strich erscheint nach 1 h Spielzeit und folgt danach still der vergangenen Zeit (Regel 14) |
| Reduzierte Bewegung | – | nichts zu ändern, weil die Prognose nie animiert |

Das Gefühl ist eine Wette mit Gespür, ohne Druck. Es gibt keine Fortschrittsanzeige der Messpunkte, weil sie zum Warten einladen würde (Säule 4).

## UI Requirements

- Jeder Kandidat zeigt die Stufe als eine Zeile: „Richtung · Stärke · lohnt …“, zum Beispiel „Plus · groß · lohnt ab morgen“. Bei Minus und bei kaum Wirkung fällt „lohnt“ weg („Minus · mittel“, „kaum Wirkung“).
- Wortformen für „lohnt“: „lohnt sofort“ (1 h), „lohnt bald“ (4 h), „lohnt ab einem halben Tag“ (12 h), „lohnt ab morgen“ (24 h), „lohnt ab übermorgen“ (48 h).
- Weitere Zustandswörter: „vorläufig“ (als „ · vorläufig“ am Ende der Zeile, L1), „wird gerechnet“, „keine Prognose“, „kaum Wirkung“.
- Keine Zahl, kein Betrag, kein Prozent (Säule 3). Alle Wörter kommen als Sprachschlüssel.
- Dieselben Stufenwörter in derselben Reihenfolge nutzt der Nachweis (Entscheidung des Nutzers, 2026-11-14).
- Orte: das Brennpunkt-Sheet (bis zu 3 Zeilen), das Grundsätze-Blatt, das Linien-Panel und „Nach dem Schiffskauf“ (je 1 Zeile für die gewählte Änderung; IV7). Die Zeile steht im Kandidaten-Feld selbst, als zweite Zeile unter dem Namen (Entscheidungs-Oberfläche Regel 16; UX-Spec `kontor.md`, KO3, und `brennpunkt.md`, L1, Entscheidung des Nutzers 2026-12-07).
- Gebaut wird die Zeile von der Entscheidungs-Oberfläche. Die Prognose liefert Stufe, „lohnt ab“ und den Zustand des Laufs.
- Barrierefreiheit: Die Bedeutung hängt nie an Farbe allein, das Wort trägt sie. Der Screenreader liest die Zeile vor, das Muster gilt als Dekoration.

> **📌 UX Flag — Prognose**: Dieses System hat UI-Anforderungen. In der Pre-Production vor den Epics `/ux-design` für die Prognose-Zeile im Brennpunkt-Sheet, im Grundsätze-Blatt und im Linien-Panel ausführen. Stories mit UI verweisen auf `design/ux/[screen].md`, nicht direkt auf dieses GDD.

## Cross-References

**Nachzug** heißt: Ein freigegebenes GDD muss seinen Text ändern. Das geschieht nur mit eigener Freigabe des Nutzers und nicht in dieser Session. Offene Nachzüge stehen zusätzlich unter Open Questions.

| Dieses GDD | Bezieht sich auf | Inhalt | Status |
|---|---|---|---|
| Regeln 3, 4, 10, 11, 15; Formeln `prognose_seed`, `lauf_rechenzeit` | `design/gdd/simulationskern.md` Regeln 7, 8, 13, 17, 25, 26; `zufall_wert`, `prognose_rechenzeit`; Tuning Knobs | Fork, Prognose-Kommando, Scheibenbudget, Pausiert, `fenster_max_s`, `prognose_erstanzeige_us`, `fork_us`, `q_ns` | vorhanden. Nachzug eingetragen 2026-11-21: Regel 25 (Ersatz-Seed, `ART_PROGNOSE_SEED`), Regel 26 (Ablage), Tuning Knobs `horizont_s` = 172 800, Hinweis n + 1 bei `prognose_rechenzeit` |
| Regeln 1, 2, 12, 14; Edge Cases; Game Feel | `design/gdd/brennpunkte-und-massnahmen.md` Regeln 1, 3, 4, 9, 12; Visual/Audio; Game Feel; Open Questions | Maßnahme, Kandidaten, `massnahmen_je_brennpunkt`, „ohne eigenen Nachweis“, Strichelung bis zum Nachweis | vorhanden. Nachzug eingetragen 2026-11-21 (Brennpunkte: Game Feel, Visual, AC-32, Open Questions) |
| Regel 5; Formeln `erl` und `be` | `design/gdd/wirtschaft-und-abrechnung.md` Regel 13; `betrieb_periode`; `skala_geld` | Lesesicht im Fork, Erlöse und Betriebskosten | vorhanden |
| Regeln 5, 7; Formeln `basis_m`, `stufe`; Edge Cases; UI | `design/gdd/nachweis.md` Overview; `wert_kumuliert`, `wert_gueltig`, `basis`, `stufe`, `vergleich` | Messwert, Basis, Schwellen, Vergleichs-Messpunkt, Stufenwörter | Approved; abgestimmt über Notizen vom 2026-11-14. Code 9 und Stufenwörter hat der Nachweis übernommen. Nachzug erledigt (Open Question 16): Halten in Stufe `sp` (Nachweis Visual/Audio), „Ohne Vorstrich“ bei unvollständigem Abschluss, `linie_kaufen` in Regel 13 nur noch als Fall ohne Prognose |
| Formel `basis_m` | `design/gdd/weltdaten.md` Schiffsklassen | `betriebskosten_tag`, daraus `bk_min` | vorhanden |
| Regel 13; Formel `ablage_groesse` | `design/gdd/spielstand.md` | Verwaltungsabschnitt `prognose` mit eigener Version | vorhanden (Spielstand Regeln 6 und 12: Eintrag `prognose` in `verwaltung`) |
| Regel 2; UI Requirements | Entscheidungs-Oberfläche | Grundsätze-Blatt, Linien-Panel, Prognose-Zeile | Approved |
| Regel 14; Visual/Audio | Karte und Netzdarstellung | Strichelung, Stapelregel, Grundsatz-Bogen | Approved |
| Regel 13 | Test-Messung | Ablage, Trefferquote über `vergleich` | Approved |
| Overview, Player Fantasy, Visual/Audio | `design/gdd/game-concept.md` Säulen 3 und 4, Design test; `design/art/art-bible.md` Abschnitte 1 bis 4 | Richtung und Zeitraum statt Summe, Messing gestrichelt, Ruhe | vorhanden; die Art Bible braucht die Ergänzungen aus Visual/Audio |

## Acceptance Criteria

Vorschlag von `qa-lead`, vom Nutzer freigegeben. Wenn nichts anderes steht, gelten das Fixture `PG-1` und die Regeldaten `P0`. Logic-Tests liegen in `tests/unit/prognose/`, Integrationstests in `tests/integration/prognose/`. UI- und Visual-Evidenz liegt als Screenshot in `production/qa/evidence/` und wird mit dem Plugin `playwright@claude-plugins-official` aufgenommen. In Logic-Tests kommt Zeit nur aus Scheibenzählungen, nie von der Wanduhr.

**Lauf und Kandidaten (Regeln 1 bis 3)**

- **AC-1** (Logic, Regel 1) **GIVEN** eine Oberfläche liefert die Kandidaten `takt_setzen(B, 2)` und `schiffszahl_setzen(A, 3)`, **WHEN** der Lauf startet, **THEN** ruft die Prognose `kommando_pruefen` kein einziges Mal auf, erzeugt keinen eigenen Kandidaten und rechnet genau diese 2 Kandidaten.
- **AC-2** (Logic, Regel 2) **GIVEN** ein Brennpunkt-Sheet mit 3 angebotenen Maßnahmen, von denen eine gesperrt ist, **WHEN** der Lauf startet, **THEN** rechnet er genau 2 Kandidaten. Bei 4 gelieferten Kandidaten werden genau die ersten 3 in Lieferreihenfolge gerechnet (`massnahmen_je_brennpunkt` = 3), der vierte nicht.
- **AC-3** (Logic, Regel 2) **GIVEN** das Grundsätze-Blatt, das Linien-Panel oder „Nach dem Schiffskauf“ mit einer gewählten Änderung, **WHEN** der Lauf startet, **THEN** rechnet er genau 1 Kandidaten. Das vorausgehende `schiff_kaufen` startet keinen Lauf (AC-4).
- **AC-4** (Logic, Regel 2) **GIVEN** die Kandidaten `schiff_kaufen`, `linie_kaufen`, `kai_kaufen`, `region_erschliessen`, `linie_aufloesen` und ein KI-Kommando (Besitzer 2), **WHEN** sie geliefert werden, **THEN** startet kein Lauf, und der `Kern-Double` zählt 0 Forks.
- **AC-5** (Logic, Regel 2) **GIVEN** ein Lauf im Zustand Reift, **WHEN** eine andere Oberfläche Kandidaten liefert, **THEN** wird der alte Lauf verworfen, seine Forks sind freigegeben, und es gibt genau 1 laufenden Lauf.
- **AC-6** (Logic, Regel 3) **GIVEN** 3 Kandidaten, **WHEN** der Lauf startet, **THEN** legt der `Kern-Double` 4 Forks vom selben Stand an (1 Basis, 3 Kandidaten). Jedes Kandidatenkommando wirkt in der Startsekunde als Prognose-Kommando, und die Basis erhält kein Kommando.
- **AC-7** (Logic, Regel 3 und Edge Case) **GIVEN** der Fork lehnt Kandidat 2 ab, zum Beispiel weil das Ziel dort schon erreicht ist, **WHEN** der Lauf rechnet, **THEN** meldet Kandidat 2 „keine Prognose“ ohne Stufe und ohne `delta`. Die Kandidaten 1 und 3 rechnen normal, und Bestätigen bleibt möglich.

**Seed und Determinismus (Regel 4, `prognose_seed`)**

- **AC-8** (Logic, `prognose_seed`) **GIVEN** welt_seed 123456789, start_s 1794096000 und log_laenge 42, **WHEN** `prognose_seed` zweimal gerechnet wird, **THEN** sind beide Werte bitgleich, ungleich `welt_seed` und liegen in 0 bis 2^32−1. Die Prüfsumme P des Kerns ist danach unverändert. Den absoluten Wert prüft dieses AC erst, wenn der Testvektor aus dem Spike vorliegt (Open Questions).
- **AC-9** (Logic, `prognose_seed`) **GIVEN** die Eingaben aus AC-8, **WHEN** jeweils nur log_laenge 42 gegen 43 oder nur start_s 5 gegen 2^32 + 5 verändert wird, **THEN** ergibt jedes Paar zwei verschiedene Seeds. Damit ist auch der Zweig `start_s >> 32` abgedeckt.
- **AC-10** (Logic, Regel 4) **GIVEN** ein Lauf mit 3 Kandidaten, **WHEN** die Forks angelegt werden, **THEN** erhalten alle 4 Forks denselben `prognose_seed`. Keiner erhält `welt_seed`, und der Zufallszähler des Hauptverlaufs bleibt unverändert.
- **AC-11** (Integration, Regel 4) **GIVEN** zwei Läufe vom identischen Stand mit gleicher Startsekunde und gleicher Log-Länge, **WHEN** beide bis zum Horizont rechnen, **THEN** sind `delta`, `stufe_idx` und `lohnt_ab` an allen 5 Messpunkten bitgleich.
- **AC-12** (Integration, Edge Case Wiederöffnen) **GIVEN** der Spieler schließt eine Oberfläche und öffnet sie 1 s später wieder, **WHEN** der neue Lauf startet, **THEN** ist seine Startsekunde um 1 höher und sein Seed ein anderer. Das Ergebnis darf vom ersten Lauf abweichen.

**Messung und Formeln (Regeln 5 und 6, `erl`/`be`, `delta`, `basis_m`)**

- **AC-13** (Logic, `erl`/`be`, nur Formel) **GIVEN** der `WA-Double` liefert für den Basis-Fork `wert_kumuliert` linear nach den Tagesmitteln von `PG-1` (2 332 000 Erlös und 800 000 Betrieb je Tag, linear gerundet) und für start_s den Wert 0, **WHEN** `erl` und `be` an den Messpunkten gerechnet werden, **THEN** gilt erl(Basis) = 97 167 / 388 667 / 1 166 000 / 2 332 000 / 4 664 000 und be(Basis) = 63 834 / 255 334 / 766 000 / 1 532 000 / 3 064 000 an 1 / 4 / 12 / 24 / 48 h. Die lineare Annahme gilt nur im Double; im Spiel prüft das AC-49.
- **AC-14** (Logic, Regel 5) **GIVEN** ein Kandidat mit +1 Schiff, Kauf, Kreditaufnahme, Zins und Tilgung im Fork, **WHEN** `be` gemessen wird, **THEN** enthält `be` die Betriebskosten des zusätzlichen Schiffs, aber keinen Kaufpreis, keinen Kredit, keinen Zins und keine Tilgung.
- **AC-15** (Logic, Messkonvention) **GIVEN** ein Stichtag fällt genau in die Sekunde start_s + 3600, **WHEN** an Messpunkt 1 h gemessen wird, **THEN** ist der Stichtag bereits eingerechnet, und die Messung liest erst nach allen Ereignissen dieser Sekunde.
- **AC-16** (Logic, `delta`) **GIVEN** den Kandidaten „zweites Schiff“ mit Mehr-Erlös 0 / 100 000 / 500 000 / 1 300 000 / 2 800 000 und Mehr-Betrieb 33 333 / 133 333 / 400 000 / 800 000 / 1 600 000, **WHEN** `delta` gerechnet wird, **THEN** gilt −33 333 / −33 333 / +100 000 / +500 000 / +1 200 000.
- **AC-17** (Logic, Klemme in `delta`) **GIVEN** der `WA-Double` liefert be(k) − be(Basis) = 9·10^15 + 1 und an einem zweiten Messpunkt −(9·10^15 + 1), **WHEN** `delta` gerechnet wird, **THEN** ergibt sich +9·10^15 beziehungsweise −9·10^15 ohne Überlauf.
- **AC-18** (Logic, `basis_m`) **GIVEN** `bk_min` 800 000, **WHEN** `basis_m` gerechnet wird, **THEN** gilt: m 3 600 mit erl 97 167 ergibt 97 167, m 3 600 mit erl 0 ergibt 33 333, m 172 800 mit erl 0 ergibt 1 600 000. Der Wert ist nie 0.
- **AC-19** (Logic, Regel 6) **GIVEN** 4 Forks mit verschiedener Rechenlast, **WHEN** der Lauf in Scheiben rechnet, **THEN** hat nach jeder Scheibe kein Fork Messpunkt j + 1 erreicht, solange ein anderer Fork Messpunkt j noch nicht erreicht hat. Alle Forks enden bei `horizont_s` = 172 800.

**Stufe und lohnt_ab (Regeln 7 bis 9, `stufe`, `lohnt_ab`)**

- **AC-20** (Logic, `stufe`) **GIVEN** die `delta`-Folge aus AC-16 und die `basis_m`-Werte aus AC-13 bei den Schwellen 20 / 80 / 200 ‰, **WHEN** `stufe_idx` gerechnet wird, **THEN** gilt −3 / −2 / +2 / +3 / +3.
- **AC-21** (Logic, Grenzen von `stufe`) **GIVEN** `basis_m` = 100 000, also exakte Schwellen 2 000 / 8 000 / 20 000, **WHEN** `stufe_idx` für d = 1 999 / 2 000 / 7 999 / 8 000 / 19 999 / 20 000 gerechnet wird, **THEN** gilt 0 / 1 / 1 / 2 / 2 / 3. Mit negativem Vorzeichen gilt 0 / −1 / −1 / −2 / −2 / −3, und `delta` = 0 ergibt 0.
- **AC-22** (Logic, Grenzen von `stufe` bei krummer Basis) **GIVEN** `basis_m` = 97 167, **WHEN** `stufe_idx` für d = 1 943 / 1 944 / 7 773 / 7 774 / 19 433 / 19 434 gerechnet wird, **THEN** gilt 0 / 1 / 1 / 2 / 2 / 3. Verglichen wird `d·1000 ≥ pm·basis_m` ohne Division und nicht mit der gerundeten Schwelle aus der Tabelle.
- **AC-23** (Logic, Überlauf in `stufe` und Prüfung beim Laden) **GIVEN** `delta` = 9·10^15 und `basis_m` = 9·10^15 mit `stufe_gross_pm` 400, **WHEN** `stufe_idx` gerechnet wird, **THEN** tritt kein Überlauf auf, und es ergibt sich +3, weil 9·10^18 ≥ 400 · 9·10^15. Dasselbe gilt für jeden zulässigen Wert von `stufe_gross_pm` (120 bis 400). Eine aktive Klasse-B-Datei mit den Schwellen 80 / 80 / 200 wird beim Laden abgelehnt; es gelten die Vorgaben, und ein Protokolleintrag nennt die verletzte Bedingung (ADR-0004, Stufe 5).
- **AC-24** (Logic, `lohnt_ab`) **GIVEN** die Folgen −3,−2,+2,+3,+3 / +1,+1,+1,+1,+1 / +1,−1,+1,+1,+1 / +3,+3,+3,+3,0 / −1,−1,−1,−1,−1, **WHEN** `lohnt_ab` bei r = 5 gerechnet wird, **THEN** gilt 43 200 / 3 600 / 43 200 / entfällt / entfällt, und die Angabe ist nicht vorläufig.
- **AC-25** (Logic, Regel 8) **GIVEN** r = 0 und danach r = 3 mit −3, −2, +2, **WHEN** `lohnt_ab` gerechnet wird, **THEN** entfällt die Angabe bei r = 0. Bei r = 3 gilt 43 200 mit der Kennzeichnung „vorläufig“.
- **AC-26** (Logic, Regel 9) **GIVEN** ein Lauf mit r = 2 und den Stufen −3, −2, **WHEN** die Lesesicht abgefragt wird, **THEN** liefert sie die Stufe −2 (spätester erreichter Messpunkt), keinen Wert für „lohnt ab“, den Zustand Reift und weder Betrag noch Zahl noch Prozent.

**Gültigkeit und Budget (Regeln 10 und 11)**

- **AC-27** (Logic, Regel 10) **GIVEN** ein Lauf in Reift, während die Spielzeit im Hauptverlauf um 3 600 s weiterläuft, **WHEN** keine Bestätigung kommt und die Oberfläche offen bleibt, **THEN** wird der Lauf nicht neu gestartet, und seine Startsekunde bleibt gleich.
- **AC-28** (Logic, Regel 10) **GIVEN** ein Lauf mit 3 Kandidaten, **WHEN** der Spieler Kandidat 1 bestätigt, **THEN** startet ein neuer Lauf mit den 2 offenen Kandidaten vom neuen Stand. Wird die Oberfläche geschlossen, wird der Lauf verworfen. Geht der Kern auf Pausiert, sind alle Forks verworfen, auch die der Abschlüsse. Fällt der Kern wegen Rückstand von Live nach Nachholen zurück, sind ebenso alle Forks verworfen, jeder laufende Abschluss endet als „Abgelegt unvollständig“, und der Lauf steht auf Wartet; beim Wechsel auf Live startet er mit den 2 offenen Kandidaten vom neuen Stand.
- **AC-29** (Logic, Regel 11) **GIVEN** der `Kern-Double` teilt eine Scheibe von 8 667 µs zu, und es laufen ein sichtbarer Lauf und 2 Abschlüsse (Eingriffs-IDs 5 und 7), **WHEN** die Prognose rechnet, **THEN** bekommt zuerst Abschluss 5 Rechenzeit, dann Abschluss 7, dann der sichtbare Lauf. Außerhalb der zugeteilten Scheibe rechnet die Prognose nicht.
- **AC-30** (Logic, Edge Case Nicht-Live) **GIVEN** der Kern ist in Laden oder Nachholen, **WHEN** eine Oberfläche Kandidaten liefert, **THEN** startet kein Lauf, der `Kern-Double` zählt 0 Forks, der Zustand ist Wartet, und die Anzeige lautet „wird gerechnet“. Beim Wechsel auf Live startet der Lauf mit der Startsekunde dieses Wechsels.

**Bestätigen, Abschluss, Ablage (Regeln 12 bis 15, `ablage_groesse`)**

- **AC-31** (Integration, Regel 12) **GIVEN** 3 Kandidaten, **WHEN** Kandidat 2 mit eigenem Nachweis angenommen wird (Eingriffs-ID 9), **THEN** rechnen genau sein Kandidaten-Fork und der Basis-Fork als Abschluss 9 bis zum Horizont weiter. Die Forks der Kandidaten 1 und 3 sind freigegeben, und der Abschluss endet mit „Abgelegt vollständig“ und allen 5 Messpunkten.
- **AC-32** (Logic, Regel 12) **GIVEN** eine Bestätigung, **WHEN** der Kern sie ablehnt oder mit `nicht_gesichert`, `takt_unveraendert`, `soll_unveraendert` oder `wahl_unveraendert` antwortet, **THEN** gibt es keinen Abschluss und keinen Ablage-Eintrag.
- **AC-33** (Logic, Regel 12 und Edge Case) **GIVEN** das Fenster hat schon `eingriffe_nachweis_max` = 3 Maßnahmen, **WHEN** eine Maßnahme bei r = 2 angenommen wird, **THEN** entsteht kein Abschluss. Der Ablage-Eintrag enthält 2 Messpunkte, ist als „ohne eigenen Nachweis“ und „unvollständig“ markiert und meldet keine stehende Strichelung.
- **AC-34** (Logic, Regel 12 und Edge Case) **GIVEN** eine Maßnahme mit eigenem Nachweis wird bei r = 0 bestätigt, **WHEN** der Abschluss rechnet, **THEN** startet er sofort. Die Strichelung wird erst gemeldet, wenn Messpunkt 1 h erreicht ist.
- **AC-35** (Logic, Regel 13) **GIVEN** Abschluss 9 aus AC-31, **WHEN** die Ablage nach jedem Messpunkt gelesen wird, **THEN** enthält Eintrag 9 die Kommandoart, `delta` und erl(Basis) je erreichtem Messpunkt, die Stufe des spätesten Messpunkts, `lohnt_ab` sowie die Flags „eigener Nachweis“ und „vollständig“. Er wächst um genau 1 Messpunkt je Messpunkt.
- **AC-36** (Logic, Überlauf der Ablage nach Regel 13) **GIVEN** `P0-128` und eine voll gefüllte Ablage aus dem Fixture `ablage_voll_128` mit gemischten Flags, **WHEN** Eintrag 129 hinzukommt und danach weitere Einträge, bis keiner ohne eigenen Nachweis übrig ist, **THEN** fällt zuerst jeweils der älteste Eintrag ohne eigenen Nachweis weg, danach der älteste überhaupt. Die Anzahl bleibt 128.
- **AC-37** (Logic, `ablage_groesse`) **GIVEN** ein vollständiger Eintrag, **WHEN** er binär kodiert wird, **THEN** ist er 89 Byte groß. 256 Einträge ergeben 22 784 Byte. Alle Zahlen in der JSON-Fassung liegen unter 2^53 und sind nach dem Rundlauf bitgleich.
- **AC-38** (Integration, Regeln 13 und 15) **GIVEN** eine Ablage mit 3 Einträgen, darunter ein laufender Abschluss bei r = 3, **WHEN** gesichert und geladen wird, **THEN** liegt die Ablage unter dem Schlüssel `prognose` mit eigener Version in den Verwaltungsdaten. Die Prüfsumme P ist mit und ohne Ablage gleich. Nach dem Laden gibt es weder Lauf noch Abschluss, und der Eintrag mit r = 3 ist als unvollständig vermerkt.
- **AC-39** (Integration, Regel 15) **GIVEN** ein Lauf mit 3 Kandidaten und 2 Abschlüsse, die bis zum Horizont rechnen, darunter ein Fork mit steigendem Fehlerzähler, **WHEN** man vorher und nachher vergleicht, **THEN** sind Log, Journal, Ereignisstrom, ID-Zähler, Fehlerzähler E und Prüfsumme P des Hauptverlaufs unverändert.

**Edge Cases**

- **AC-40** (Logic, Edge Case gleiche Forks) **GIVEN** ein Kandidat, dessen `be` an allen Messpunkten gleich der Basis ist, **WHEN** der Lauf fertig ist, **THEN** gilt `stufe_idx` 0 an allen Punkten, `lohnt_ab` entfällt, und es wird kein Strich gemeldet.
- **AC-41** (Logic, Edge Case ungültiger Messpunkt) **GIVEN** ein Abschluss, und der `WA-Double` meldet `wert_gueltig` = falsch ab Messpunkt 12 h, **WHEN** der Abschluss dort ankommt, **THEN** misst er nicht weiter, und r = 2. Die Stufe kommt von 4 h, `lohnt_ab` wird aus den ersten 2 Messpunkten gerechnet, und der Ablage-Eintrag trägt die Flags „ungültig“ und „unvollständig“.

**UI und Visual**

- **AC-42** (UI) **GIVEN** der Web-Build mit `PG-1`, und der `Stufen-Double` gibt drei Kandidaten die Endstufen +3 mit lohnt ab 86 400, −2 und 0 vor, **WHEN** das Brennpunkt-Sheet geöffnet und der Lauf fertig ist, **THEN** stehen dort „Plus · groß · lohnt ab morgen“, „Minus · mittel“ und „kaum Wirkung“, ohne Zahl, Betrag oder Prozent. Der Screenshot liegt in `production/qa/evidence/`, ebenso je ein Screenshot vom Grundsätze-Blatt und vom Linien-Panel mit je 1 Zeile.
- **AC-43** (UI) **GIVEN** die Messpunkte 3 600 / 14 400 / 43 200 / 86 400 / 172 800 als `lohnt_ab`, **WHEN** die Zeile gebaut wird, **THEN** lauten die Wortformen „lohnt sofort“ / „lohnt bald“ / „lohnt ab einem halben Tag“ / „lohnt ab morgen“ / „lohnt ab übermorgen“. Die Zustände Reift, Rechnet und Fork-Ablehnung zeigen „vorläufig“, „wird gerechnet“ (ohne Spinner) und „keine Prognose“. Alle Wörter kommen als Sprachschlüssel aus den Daten, und der Screenreader liest die Zeile vor, während das Muster als Dekoration gilt.
- **AC-44** (Visual, vorläufig bis zu Karte und Netzdarstellung, Sign-off `art-director`) **GIVEN** auf einer Route die bestätigten Prognosen +1, +2 und −2 an `strich_m` und die gewählte Prognose +3, dazu an einem anderen Hafen ein `grundsatz_setzen` aus dem Grundsätze-Blatt, **WHEN** die Karte gezeichnet wird, **THEN** gilt alles Folgende:
  - Plus erscheint als Messing `#D4A848` mit 6/4 dp, Minus mit Strich-Punkt 6/2/2/2 dp.
  - Die Stärken sind 1,5 / 2 / 3 dp.
  - Die Bahnen liegen im Abstand von 4 dp auf der Seite gegenüber den Stundenmarken, die drei bestätigten innen, die gewählte außen.
  - Der Grundsatz-Bogen sitzt am Heimathafen.
  - Es gibt kein Zinnober, keine Pfeile und keinen Strich bei „kaum Wirkung“.
  - In Graustufen sind Plus und Minus am Rhythmus unterscheidbar.
  - Screenshots in Farbe und in Graustufen liegen in `production/qa/evidence/`.
- **AC-45** (Visual und Logic, vorläufig bis zu Karte und Netzdarstellung; Regel 14 und Audio) **GIVEN** ein bestätigter Strich mit +2 an Messpunkt 4 h und −1 an Messpunkt 12 h, **WHEN** die Spielzeit seit der Annahme 12 h erreicht, **THEN** springen Stärke und Muster ohne Tween und ohne Hervorhebung, und die Strichelung bleibt bis zum Nachweis stehen. Der `Audio-Double` registriert während Lauf, Nachreifen und Bestätigen 0 Wiedergaben.

**Leistung**

- **AC-46** (Logic, `lauf_rechenzeit`, nur Formel) **GIVEN** n = 3, `scheiben_budget_us` 8 667 und `frame_us` 16 667, **WHEN** `lauf_us` und die Bildzahl gerechnet werden, **THEN** gilt mit Platzhaltern (fork_us 10 000, q_ns 11 574): 206 664 µs und 24 Bilder bei 1 h, 8 039 948 µs und 928 Bilder bei 48 h. Mit Spike-Werten (561, 2 407) gilt: 36 904 µs und 5 Bilder bei 1 h, 1 665 964 µs und 193 Bilder bei 48 h.
- **AC-47** (Leistung, Referenzgerät, Prüfpunkt A; eigene Messung, kein CI-Gate) **GIVEN** der Web-Build auf dem Referenzgerät mit `PG-1` und 3 Kandidaten, **WHEN** das Sheet 20-mal ohne laufende Abschlüsse geöffnet wird, **THEN** liegt der Median bis zur ersten Stufe unter `prognose_erstanzeige_us` (100 ms), und „wird gerechnet“ erscheint frühestens nach 150 ms. Fertig ist der Lauf nach höchstens 15,5 s. In einem zweiten Durchgang mit 3 laufenden Abschlüssen (zusammen 10 Forks) ist jeder Abschluss vor der ersten Stufe des sichtbaren Laufs am Horizont, und je Abschluss werden höchstens 7,7 s gemessen. In beiden Durchgängen verliert die Live-Simulation keinen Frame-Takt über `frame_us`. In einem dritten Durchgang wird 20-mal eine Maßnahme mit eigenem Nachweis bestätigt und die App nach 2 s geschlossen; protokolliert wird der Anteil der Abschlüsse, die als „Abgelegt unvollständig“ enden. Die Werte werden protokolliert; Wanduhrzeiten erscheinen in keinem Unit-Test.

**Nachtrag aus dem Design-Review vom 2026-11-14**

- **AC-48** (Logic, Regeln 14 und 15, Edge Case Pausiert) **GIVEN** ein Abschluss mit eigenem Nachweis hat Messpunkt 1 h mit Stufe −3 erreicht, seit der Annahme ist 1 h Spielzeit vergangen (t ≥ t_i + 3 600), und der `Karte-Double` hat die stehende Strichelung gemeldet bekommen, **WHEN** der `Kern-Double` Pausiert signalisiert, **THEN** endet der Abschluss als „Abgelegt unvollständig“ mit r = 1, und der `Karte-Double` erhält die Meldung, dass die Strichelung entfällt. Nach Sichern und Laden über den `Spielstand-Double` meldet die Prognose für diesen Eintrag keine stehende Strichelung.
- **AC-49** (Integration, `erl`/`be`, echter Fork) **GIVEN** `PG-1` im echten Simulationskern mit echtem Wirtschaft und Abrechnung, **WHEN** der Basis-Fork bis zum Horizont rechnet, **THEN** gilt an jedem Messpunkt m: `erl(Basis, m)` ist gleich der Summe der Erlöse aller `fracht_abgeliefert` in den Sekunden start_s + 1 bis start_s + m, und `be(Basis, m)` ist gleich `erl(Basis, m)` minus den anteiligen Betriebskosten nach `betrieb_periode` über dieselben Sekunden. Zwischen zwei Ablieferungen bleibt `erl` gleich.
- **AC-50** (Logic, Regel 12, `abschluesse_max`) **GIVEN** `abschluesse_max` = 3 und drei laufende Abschlüsse mit den Eingriffs-IDs 5, 7 und 9, **WHEN** Eingriff 11 mit eigenem Nachweis angenommen wird, **THEN** endet Abschluss 5 als „Abgelegt unvollständig“ ohne stehende Strichelung, und es laufen genau die Abschlüsse 7, 9 und 11. Eine aktive Klasse-B-Datei mit `abschluesse_max` 0, 7 oder kleiner als `eingriffe_nachweis_max` wird beim Laden abgelehnt; es gelten die Vorgaben (ADR-0004, INV-3 und AC-RD-03).

**Nachtrag aus dem Re-Review vom 2026-11-14**

- **AC-51** (Logic, Regel 14, `strich_m`) **GIVEN** ein vollständiger Abschluss mit den Stufen −3, −2, +2, +3, +3 und der Annahme bei t_i, **WHEN** der `Karte-Double` die stehende Strichelung bei t_i + 1 800, t_i + 3 600, t_i + 36 000 und t_i + 172 800 abfragt, **THEN** meldet die Prognose keinen Strich, dann −3, dann −2, dann +3. Endet das Nachweis-Fenster bei t_i + 36 000, meldet sie bei t_i + 172 800 weiter −2, und das ist dieselbe Stufe, die der Nachweis als `sp` liest. Liegt die Annahme 1 800 s vor dem Fensterende, meldet sie vor dem Fensterende keinen Strich und danach −3, sobald Messpunkt 1 h in der Ablage liegt; das ist `sp`.
- **AC-52** (Logic, Regel 11, `kontroll_anteil_min`) **GIVEN** der `Kern-Double` teilt mit einem Fake-Budget je Scheibe 8 667 µs Restbudget zu, `kontroll_anteil_min` ist 25 %, und es laufen ein sichtbarer Lauf und ein offener Kontrollauftrag des Nachweises, **WHEN** 60 Scheiben vor und 60 Scheiben nach der ersten Stufe des Laufs gerechnet werden, **THEN** bekommt der Kontrollauftrag vor der ersten Stufe keine Rechenzeit und danach über die 60 Scheiben zusammen mindestens 25 % des Restbudgets. Ohne offenen Kontrollauftrag bekommt die Prognose das ganze Restbudget. Jeder Rechner endet an einem Ereignisrand und überschreitet sein Budget höchstens um `c_max_us`.

**Abdeckung:** Regel 1 AC-1; Regel 2 AC-2 bis AC-5; Regel 3 AC-6 und AC-7; Regel 4 AC-10 bis AC-12; Regel 5 AC-14; Regel 6 AC-19; Regel 7 AC-20 bis AC-23; Regel 8 AC-24 und AC-25; Regel 9 AC-26, AC-42 und AC-43; Regel 10 AC-27 und AC-28; Regel 11 AC-29, AC-47 und AC-52; Regel 12 AC-31 bis AC-34 und AC-50; Regel 13 AC-35 bis AC-38; Regel 14 AC-44, AC-45, AC-48 und AC-51; Regel 15 AC-38, AC-39 und AC-48. Formeln: `prognose_seed` AC-8 und AC-9; `erl`/`be` AC-13, AC-15 und AC-49; `delta` AC-16 und AC-17; `basis_m` AC-18; `stufe` AC-20 bis AC-23; `lohnt_ab` AC-24 und AC-25; `strich_m` AC-51; `lauf_rechenzeit` AC-46 und AC-47; `ablage_groesse` AC-37.

### Doubles und Fixtures

**Fixtures**

- **`PG-1`** in `tests/fixtures/prognose/`: 1 Spieler-Linie mit 1 Küstenfrachter, 65 sm und Füllung 50 %. Im Tagesmittel 2 332 000 Erlös und 800 000 Betrieb, beides roh (`skala_geld` 100). Der Erlös fällt je Ablieferung an, der Betrieb je Sekunde.
- **`P0`** (Stellschrauben der Klasse B; `bk_min` stammt aus den Regeldaten der Klasse A, `ART_PROGNOSE_SEED` ist eine Konstante): `messpunkte_s` [3600, 14400, 43200, 86400, 172800] mit den fünf Sprachschlüsseln, `horizont_s` 172 800, Schwellen 20 / 80 / 200, `ablage_max` 256, `abschluesse_max` 3, `bk_min` 800 000, `massnahmen_je_brennpunkt` 3, `eingriffe_nachweis_max` 3, `ART_PROGNOSE_SEED` 65535.
- **`P0-128`**: `P0` mit `ablage_max` 128.
- **`ablage_voll_128`**: 128 Einträge mit festen Eingriffs-IDs, abwechselnd mit und ohne eigenen Nachweis.
- **„zweites Schiff“**: Kandidat mit den Folgen für Mehr-Erlös und Mehr-Betrieb aus AC-16.

**Doubles**

- **`Kern-Double`**: Er kennt die Zustände Live, Laden, Nachholen und Pausiert und signalisiert Pausiert. Er legt Forks an und zeichnet je Fork den übergebenen Seed auf. Prognose-Kommandos nimmt er an oder lehnt sie ab, je nach Einstellung. Er teilt Scheiben mit einstellbaren µs zu und protokolliert, in welcher Reihenfolge Lauf und Abschlüsse Rechenzeit bekommen. Er führt ID-Zähler, Log, Journal, Ereignisstrom, Fehlerzähler E und Prüfsumme P zum Vergleich vorher und nachher.
- **`WA-Double`** (Lesesicht von Wirtschaft und Abrechnung im Fork): Er liefert `wert_kumuliert(erloes|betriebsergebnis, t)` je Fork und Sekunde nach Skript. `wert_gueltig` ist einstellbar, und Sättigung lässt sich erzwingen.
- **`Oberflaechen-Double`**: Er liefert Kandidaten aus Sheet, Grundsätze-Blatt, Linien-Panel oder „Nach dem Schiffskauf“ und meldet Öffnen, Schließen und das erneute Lesen des Katalogs.
- **`BM-Double`** (Brennpunkte und Maßnahmen): Er liefert die Annahme mit Eingriffs-ID, das Flag „eigener Nachweis“ und die Ablehnungsgründe `nicht_gesichert` und `*_unveraendert`.
- **`Spielstand-Double`**: Er bildet den Verwaltungsabschnitt `prognose` mit Version nach und simuliert Sichern, Laden und Neuladen.
- **`Karte-Double`**: Er zeichnet gemeldete Stufe, Stärke, Bahn und die Meldung der stehenden Strichelung auf.
- **`Audio-Double`**: Er zählt Wiedergaben.
- **`Stufen-Double`**: Er gibt der Entscheidungs-Oberfläche je Kandidat eine feste Stufe, „lohnt ab“ und den Zustand des Laufs vor, ohne Forks zu rechnen (für AC-42).
- **Gemeinsame Hilfe:** Die Zählfunktion `scheiben_bis(m)` bezieht Zeit nur aus Scheibenzählungen.

## Open Questions

| # | Frage | Eigentümer | Bis |
|---|---|---|---|
| 1 | ~~Kern-Nachzug: Fork mit Prognose-Seed; `ART_PROGNOSE_SEED` = 65535 bestätigen~~ erledigt 2026-11-21 (Kern Regel 25; 65535 vom Nutzer bestätigt). Offen: Testvektor für `prognose_seed` (AC-8 prüft bis dahin nur Beziehungen) | Nutzer und Simulationskern | vor den Epics |
| 2 | Kern-Nachzug Regel 26: Prognose-Ablage als Verwaltungsdaten außerhalb der Prüfsumme; passender Abschnitt `prognose` im Spielstand | Nutzer, Simulationskern und Spielstand | erledigt 2026-11-21 (Kern Regel 26, Spielstand Regeln 6 und 12) |
| 3 | Kern-Nachzug Tuning Knobs: Die Zeile `horizont_s` („höchstens 2880“) ist veraltet und wird 172 800; `prognose_rechenzeit` erhält den Hinweis auf den Faktor n + 1 | Nutzer und Simulationskern | erledigt 2026-11-21 (Kern Tuning Knobs und `prognose_rechenzeit`) |
| 4 | Brennpunkte-Nachzug: Der Messing-Strich erscheint erst am ersten Messpunkt statt höchstens 100 ms nach dem Tipp; dortige Open Questions 3 und 5 schließen; Bogen am Hafen statt Katalog-Linien; nach der Annahme steht 1 h lang kein Strich, danach folgt er der Spielzeit (Prognose Regel 14, `strich_m`) | Nutzer und Brennpunkte und Maßnahmen | Erledigt 2026-11-21 |
| 5 | Prüfpunkt A: Hält die erste Stufe unter `prognose_erstanzeige_us` (100 ms) mit 4 Forks und laufenden Abschlüssen? Referenzgerät wie im Simulationskern (AC-47) | `performance-analyst` | Prüfpunkt A |
| 6 | Die Schwellen 20 / 80 / 200 ‰ per Simulation gegen die Verteilung von \|delta\| / basis_m kalibrieren | `systems-designer` | vor dem Vertical Slice |
| 7 | Wirtschaft und Abrechnung: Testvektor für den anteiligen Betrieb einer Periode über einen Messpunkt (für AC-49; AC-13 nutzt nur den linearen `WA-Double`); `wert_kumuliert` in der Lesesicht nennen | Wirtschaft und Abrechnung | vor den Stories |
| 8 | ~~Scheduler-Schnittstelle des Kerns für die Reihenfolge sichtbarer Lauf, Abschlüsse, Kontrollverläufe (Regel 11, AC-29)~~ Beantwortet durch ADR-0006, Abschnitt 1: Alle Rechner teilen eine Schnittstelle. Je Bild rechnen Live, der Nachweis-Vorlauf (nur im Nachholen), die Prognose mit den Abschlüssen vor dem Lauf und zuletzt die Kontrollverläufe, ab der Erstanzeige (ohne sichtbaren Lauf sofort) mit dem Mindestanteil `kontroll_anteil_min` (Regel 11, AC-52). Verbindlich mit ADR-0006 Accepted. | Simulationskern (Architektur) | erledigt in `/create-architecture` |
| 9 | Wer meldet „Katalog neu lesen“ (Regel 10), und startet der Lauf neu, wenn die Kandidaten gleich bleiben? Beantwortet: die Entscheidungs-Oberfläche, nur bei geänderter Kandidatenliste; bei gleicher Liste kein Neustart (Entscheidungs-Oberfläche Regel 15, 2026-11-18). | Entscheidungs-Oberfläche | erledigt |
| 10 | Der Prognose-Seed hängt an der Startsekunde, deshalb kann die Stufe beim Wiederöffnen kippen. Stört das im Spiel? | Nutzer, Playtest | Vertical Slice |
| 11 | `audio-director` bestätigt, dass die Prognose keine Töne hat | `audio-director` | vor den Epics |
| 12 | Art Bible ergänzen: Minus im Strich-Punkt-Muster, Grundsatz-Bogen, Bahnen und Stapelregel | `art-director` | vor den Assets |
| 13 | UX-Specs für Prognose-Zeile sowie Karte und Netzdarstellung; bis dahin bleiben AC-42 bis AC-45 vorläufig | `ux-designer` | Pre-Production |
| 14 | Speicher der Forks: Bis zu 4 + 2 · `abschluesse_max` Zustandskopien liegen zugleich im Web-Build. Größe je Kopie und Gesamtbudget auf dem Referenzgerät beziffern (Design-Review 2026-11-14) | `performance-analyst` | Prüfpunkt A |
| 15 | Ruhigere Erstanzeige: Frühe Messpunkte springen stark (Beispiel „zweites Schiff“: Minus · groß nach 1 h, Plus · groß am Horizont). Soll die Stufe erst ab 4 h erscheinen? (Design-Review 2026-11-14) | Nutzer, Playtest | Vertical Slice |
| 16 | Nachweis-Nachzug: Schritt „Halten“ zeigt die Stufe `sp` (Prognose Regel 14, `strich_m`) statt der Stufe beim Bestätigen; „Ohne Vorstrich“ auch bei unvollständigem Abschluss; `linie_kaufen` aus Nachweis Regel 13 streichen. Notizen `prognose-review-an-nachweis-2026-11-14.md` und `prognose-rereview-an-nachweis-2026-11-14.md` (Re-Review 2026-11-14) | Nutzer und Nachweis | Erledigt (geprüft 2026-11-21) |

**Beantwortet:** Der Nachweis setzt `vergleich` = 9 nur, wenn der benötigte Messpunkt in der Ablage fehlt; eine vor dem Fertigwerden bestätigte Maßnahme mit Abschluss zählt normal. Er übernimmt die Stufenwörter („Plus · mittel“). Quelle: Notiz `nachweis-messwert-2026-11-14.md`, Punkte 11 und 12.
