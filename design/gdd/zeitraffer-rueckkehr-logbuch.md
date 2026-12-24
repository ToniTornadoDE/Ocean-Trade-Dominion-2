# Zeitraffer, Rückkehr, Logbuch

> **Status**: Approved (Re-Review vom 2026-11-18, vom Nutzer am 2026-11-18 freigegeben)
> **Author**: Nutzer + Claude (`/design-system`)
> **Last Updated**: 2026-12-24 (Abgrenzung zur Eröffnungsfahrt: Regeln 1 und 18a, Dependencies, AC-2, neu AC-40; Entscheidung des Nutzers 2026-12-24, neuer Einstieg); zuvor 2026-12-22 (Ortszeit: alle gezeigten Zeiten, Tagesgruppen und Zeitstriche folgen der Ortszeit des Geräts, neues AC-39; Entscheidung des Nutzers 2026-12-22, „Ja“); zuvor 2026-12-22 (Regel 3 neue Fassung: an den Kern geht der ungekappte F2-Wert, damit der Kern im Halt weiterrechnet; neuer Wert `strom_max_n` in F6, 512, Bereich 64 bis 4096, ersetzt das offene `max_n` in Regel 6 und Interactions; beides vom Nutzer freigegeben am 2026-12-22, „1-7: Ja“); zuvor 2026-12-11 (Nachzug ADR-Ergänzungen vor Accepted, Entscheidungen des Nutzers 2026-12-11: Regel 18, bei einer neuen Welt beginnt `logbuch` leer (ADR-0002 §15)); zuvor 2026-12-08 (Regel 20, Visual/Audio, UI, AC-27: „Nicht gesichert“ nur als Hinweisband, keine Pille; UX-Spec `spielstand.md`, SP-OQ-5, Entscheidung des Nutzers); zuvor 2026-12-06 (Regel 3 und Interactions: `abonnieren(zeitraffer_us)`, freigegeben vom Nutzer); zuvor 2026-12-06 (Folge-Änderungen aus ADR-0001 bis ADR-0008, freigegeben vom Nutzer); zuvor 2026-11-22 (Warnungen aus dem Cross-Review: A4, A10, I1, I8, W2, I11); zuvor 2026-11-21 (Nachzüge Cross-GDD-Review, zuletzt S1-b; Nachzüge in Simulationskern, Nachweis, Wirtschaft, Ereignisse, Brennpunkte eingetragen)
> **Last Verified**: 2026-11-18
> **Creative Director Review (CD-GDD-ALIGN)**: übersprungen — Lean-Modus
> **Implements Pillar**: Säule 1 (Das Netz lebt); Säule 3 (Jeder Eingriff zeigt sich); Säule 4 (Kurzer Besuch, volle Wirkung)

## Summary

Zeitraffer, Rückkehr, Logbuch trägt den Beginn jedes Besuchs: Ein Lauf von 2 bis 5 Sekunden spielt die Abwesenheit auf einem knochenweißen Logstreifen ab, danach nennt ein Halbblatt, was seither geschah (Nachweise, Abrechnungen, Ereignisse, Züge der KI), und das Logbuch hält es 7 Tage nachlesbar. Ohne das System fände der Spieler ein verändertes Netz ohne Geschichte vor; es macht Säule 1 sichtbar und gibt dem Nachweis seinen Ort. Es ist rein lesend und bremst nur das Nachholen auf die gezeigte Stunde.

> **Quick reference** — Layer: `Presentation` · Priority: `MVP` · Key deps: `Simulationskern, Karte und Netzdarstellung, Nachweis, Spielstand, Entscheidungs-Oberfläche; weich: Wirtschaft und Abrechnung, Ereignisse (klein), KI-Reederei, Brennpunkte und Maßnahmen`

## Overview

Zeitraffer, Rückkehr, Logbuch trägt den Beginn jedes Besuchs. Beim Öffnen spielt es die Zeit seit dem letzten Besuch als kurzen Lauf ab: Links steht ein knochenweißer Logstreifen mit Gesamtzeit, Zeitstrichen, Ankünften und einem Läufer mit der aktuellen Stunde, rechts zeigt die Karte das gestauchte Netz. Danach fährt der Streifen hinaus, die Karte setzt ihre Marken ein, und die Rückkehr-Ansicht nennt in einem Halbblatt, was seit dem letzten Besuch geschah: Nachweise je Fenster, Abrechnungen, Ereignisse und Züge der KI-Reederei. Das Logbuch ist dieselbe Liste mit dem Filter „Alle“ und hält die letzten `nachweis_fenster_max` Fenster.

Technisch ist das System ein reiner Abnehmer. Es liest den Ereignisstrom über `EreignisstromPort` und die Logbuch-Zusammenfassungen sowie den Kern-Status über `LesesichtPort` (Simulationskern Regeln 22 und 24; ADR-0007) und die Lesesichten von Nachweis, Wirtschaft und Abrechnung, Ereignisse (klein), KI-Reederei und Spielstand. Die Karte steuert es nur über den Ruf „Lauf“, die Zeit des gezeigten Stands und die Meldung „Ende“; die Karte zeichnet, dieses System zeichnet nur Streifen und Listen. Es gibt kein Kommando ab und wirkt nicht auf die Simulation.

Ohne das System fände der Spieler ein verändertes Netz ohne Geschichte vor. Säule 1 (Das Netz lebt) wäre nur behauptet, und der Nachweis (Säule 3) hätte keinen Ort, an dem er nach dem Besuch nachlesbar bleibt. Das Gefühl ist das Herausziehen des Fahrtenschreibers aus dem Kasten: Neugier mit Beleg (Art Bible). Weil Rückkehr-Ansicht und Logbuch eine Liste sind, kostet die erste Kürzung des Konzepts („Logbuch in die Rückkehr-Ansicht ziehen“) fast nichts.

## Detailed Design

### Core Rules

`ux-designer` und die übrigen Rollen der Routing-Tabelle nicht konsultiert (Lean-Modus); vor der Produktion manuell prüfen.

**Besuchsbeginn**

1. Ein Lauf beginnt nur, wenn der Kern „Öffnen“ meldet, also nach einer Pause ≥ `besuch_pause_s` (Simulationskern Regel 17). Eine kurze Rückkehr im selben Besuch startet keinen Lauf; die Karte springt ohne Übergang (Karte und Netzdarstellung, Edge Cases). Bei einer neu angelegten Welt gibt es weder Lauf noch Rückkehr-Ansicht. Das gilt auch, wenn der Kern vor Live den Vorlauf der Gründung rechnet (Einstieg Regel 4): Der Vorlauf ist keine Abwesenheit und kein „Öffnen“. Ist die Spielzeit des geladenen Stands kleiner als Gründungszeit plus `vorlauf_s` (Investitionen und Netzstile, Formulas, aus dem Heimathafen abgeleitet), hat das Spiel im Vorlauf geschlossen, auch nach einer Sicherung mitten darin (Spielstand Regel 7): Die Welt war nie Live, und dieser Start gilt als neue Welt, ohne Lauf und Rückkehr-Ansicht. Seltener Fall: Eine Welt aus der Zeit vor dem Vorlauf, deren letzter Stand in diesem ersten Abschnitt liegt, ist nicht zu unterscheiden; ihr fehlen beim nächsten Start einmal Lauf und Rückkehr-Ansicht, die Einträge bleiben im Logbuch unter „Alle“. Die Eröffnungsfahrt, die der Spieler danach sieht, gehört Einstieg (Regel 7) und Karte und Netzdarstellung (Regel 21); sie nutzt weder Streifen noch Ereignisstrom noch Zustände dieses Systems (Entscheidung des Nutzers 2026-12-24, neuer Einstieg).
2. Beim Öffnen gilt `abw_s` = Zielzeit − Spielzeit des geladenen Stands. Liegt `abw_s` unter `lauf_min_s`, entfällt der Lauf, und die Rückkehr-Ansicht folgt direkt (Formulas).

**Lauf**

3. Das System meldet sich mit `EreignisstromPort.abonnieren(zeitraffer_us)` als Abnehmer an (Formulas F6; der Kern bemisst daraus `ereignis_puffer`, Simulationskern Formel `ereignis_puffer`, ADR-0007 §3) und ruft die Karte in die Darstellung Lauf. Der Lauf dauert `lauf_ms` Wanduhrzeit (Formulas, höchstens 5 000 ms). Die gezeigte Zeit `t_lauf` wächst gleichmäßig vom geladenen Stand bis zur Zielzeit; das System gibt sie je Bild an die Karte. An den Kern meldet es je Bild mit `t_lauf_melden` den ungekappten Wert von F2, also `t0 + ab_div(abw_s · e_ms, lauf_ms)` ohne die Kappung an `t_fertig` (Regel 4). Grund: Der Kern beginnt eine Scheibe nur, solange seine Spielzeit unter dem gemeldeten Wert liegt (Simulationskern Regel 24). Hält der Läufer an `t_fertig` (Regel 5), wäre ein gekappter Wert gleich `t_fertig`; der Kern rechnete nicht weiter, und der Lauf bliebe im Halt stehen. Außerhalb des Halts sind beide Werte gleich. (Neue Fassung 2026-12-22, freigegeben vom Nutzer.)
4. **Rechengrenze** (Entscheidung des Nutzers; im Kern Simulationskern Regel 24): Solange ein Abnehmer angemeldet ist, rechnet der Kern höchstens bis zum zuletzt gemeldeten `t_lauf` plus eine Scheibe. `t_lauf` ist ein Wert, den ein beliebiger Abnehmer meldet; der Kern hängt nicht von diesem System ab (ADR-0007, Abschnitt 3). So zeigt der Snapshot, den die Karte liest, den Stand zur gezeigten Stunde. Prüfsumme und Logbuch-Zusammenfassungen ändern sich dadurch nicht, weil Scheiben nur zwischen Ereignissen enden (Simulationskern Regel 21, AC-31).
5. **Läufer hält.** Liegt die letzte fertige Scheibe vor `t_lauf`, bleibt der Läufer dort stehen und die Lauf-Uhr ruht. Der Streifen unter dem Läufer ist getönt; nach `warte_hinweis_ms` erscheint „Netz holt auf …“. Sobald gerechnet ist, läuft der Läufer im Lauftempo weiter. Beim Referenzbudget tritt das erst ab rund 2,6 Tagen Abwesenheit auf (Formulas, F5).
6. **Streifen.** Oben steht die Gesamtzeit, darunter die Zeitstriche (Formulas), Ankunftspunkte je Ankunft eines eigenen Schiffs, Ereignis-Klammern je während der Abwesenheit aktivem Ereignis (höchstens zwei Spuren, Ereignisse (klein)) und je Stichtag eine Stichtags-Marke (Strich 10 × 4 dp am linken Rand). Der Läufer trägt Wochentag und Uhrzeit von `t_lauf`. Jedes Zeichen erscheint, wenn der Läufer es erreicht; das System entnimmt es dabei dem Puffer, im Pull-Verfahren mit `entnehmen(strom_max_n)` je Bild und nicht über ein Signal je Ereignis (ADR-0007, Abschnitt 3; `strom_max_n` in F6). Außer Gesamtzeit und Läufer-Uhr steht im Streifen kein Text; Sätze wie „06:00 Abrechnung + 94 400“ stehen in der Rückkehr-Ansicht (beantwortet die Fragen von Wirtschaft und Abrechnung und Ereignisse (klein) Open Question 8).
7. **Tippen beendet den Lauf sofort.** Die Karte meldet „Tipp im Lauf“; ein Tipp auf den Streifen wirkt ebenso. Das System meldet sich mit `abmelden()` als Abnehmer ab (der Kern leert den Puffer, die Grenze aus Regel 4 entfällt), und der Streifen fährt hinaus. Ist der Kern noch nicht in Live, folgt der Zustand Aufholen: Der zuletzt gezeigte Stand steht gedämpft mit „Netz holt auf · {gerechnete Zeit} von {Zielzeit}“, danach das Schlussbild.
8. **Im Lauf gibt es keine andere Eingabe** (Entscheidung des Nutzers). Leiste und Sheets der Entscheidungs-Oberfläche sind aus, Zoom und Ziehen werden ignoriert, die Karte bleibt in der Übersicht. Planen beginnt mit der Rückkehr-Ansicht; „Maßnahme bestätigen“ bleibt bis Live gesperrt (Brennpunkte und Maßnahmen, AC-26).
9. **Reduzierte Bewegung.** Kein Lauf und kein Streifen. Falls nötig folgt zuerst Aufholen, dann Schlussbild und Rückkehr-Ansicht.
10. **Ende.** Der Lauf endet, wenn `t_lauf` die Zielzeit erreicht und der Kern Live meldet. Erreicht `t_lauf` die Zielzeit und ist der Kern dabei nach Nachholen zurückgefallen (Rückstand über `live_rueckstand_max_s` während des Laufs), geht das System wie beim Tippen (Regel 7) von selbst nach Aufholen: Es meldet sich als Abnehmer ab, und der Kern rechnet bis zur Uhr (Entscheidung des Nutzers 2026-12-22). Das System meldet der Karte „Ende“, der Streifen fährt in 150 ms nach links hinaus, und die Karte setzt ein: Marken und Frachtpunkte in 200 ms, dann die Nachweis-Folge (Karte und Netzdarstellung, Engpass und Grundsätze, Nachweis). Auch ohne Lauf, also nach Aufholen oder wenn kein Lauf nötig war (Zustände, Ruhe), meldet das System der Karte „Ende“, sobald der Kern Live meldet. Die Karte setzt dann ebenso ein und meldet „Ende der Einsetz-Folge“ (Karte und Netzdarstellung, Zustand Rückkehr-Einsetzen; Cross-Review K4).

**Rückkehr-Ansicht**

11. Das Halbblatt fährt hoch, sobald die Nachweis-Folge geendet hat, ohne bereiten Nachweis nach dem Einsetzen der Marken. Ein Tipp auf die Karte während der Folge zeigt sofort das Schlussbild; das Halbblatt folgt direkt.
12. **Inhalt.** Kopf „Seit {Wochentag Uhrzeit von `neu_ab_s`}“, Unterzeile „{Abwesenheit} · {N} Fenster“. „Seit dem letzten Besuch“ heißt in diesem GDD immer: nach `neu_ab_s` (Regel 18a). Block NACHWEIS: die Fenster, die seit dem letzten Besuch fertig wurden oder noch rechnen, in Reihenfolge und Form nach Nachweis (älteres oben, „Nachweis wird gerechnet“ an seinem Platz). Block VERLAUF: die Logbuch-Zeilen seit dem letzten Besuch, chronologisch. Leere Blöcke entfallen. Sind beide leer, erscheint kein Halbblatt, und die Leiste der Entscheidungs-Oberfläche folgt direkt; die Ruhezeile steht dann nur im Logbuch unter „Neu“ (UI Requirements).
13. **Knopf.** Unten steht „Weiter“. Knopf und Wischen nach unten wirken gleich (Entscheidung des Nutzers, Abgleich mit der Entscheidungs-Oberfläche am 2026-11-18): Das Halbblatt schließt, und das System meldet der Entscheidungs-Oberfläche „Ende der Rückkehr“. Was dann folgt (Abrechnungsbogen, falls ein Stichtag lag, danach die Brennpunktliste, sonst Ruhe), legt deren Regel 18 fest; dieses System ruft keine ihrer Oberflächen selbst. Gibt es kein Halbblatt (Regel 12), meldet das System „Ende der Rückkehr“ direkt nach der Einsetz-Folge.
14. **Größe.** Das Halbblatt ist höchstens `blatt_hoehe_max` hoch, die Liste scrollt darin; Hochziehen macht es zum Logbuch mit Filter „Neu“; dieses Logbuch trägt den Merker `aus_rueckkehr` (nur im Speicher, nicht im Spielstand). Beim Schließen eines solchen Logbuchs meldet das System „Ende der Rückkehr“, genau wie Knopf und Wischen in Regel 13; ein über „Logbuch öffnen“ gerufenes Logbuch meldet beim Schließen nichts. „Ende der Rückkehr“ geht je Besuch höchstens einmal hinaus. Es meldet seine Oberkante an die Karte, damit sie den Auto-Versatz wie bei Sheets der Entscheidungs-Oberfläche anwendet (Karte und Netzdarstellung Regel 7).
15. Die Rückkehr-Ansicht erscheint einmal je Besuch; danach steht ihr Inhalt im Logbuch unter „Neu“.

**Logbuch**

16. Das Logbuch ist dieselbe Liste mit dem Filter „Neu“ oder „Alle“. Die Entscheidungs-Oberfläche ruft es mit „Logbuch öffnen“ und besitzt den Einstieg. „Neu“ zeigt den Inhalt der Rückkehr-Ansicht. „Alle“ zeigt alle gehaltenen Einträge, nach Tagen gruppiert und chronologisch, und öffnet am Ende beim neuesten Eintrag; Fenster stehen an ihrem Fensterbeginn (Nachweis, Reihenfolge in der Liste 1).
17. **Eintragsarten.**
    - Nachweis-Fenster: Lesesicht Nachweis, Form der Ergebniskarte nach Nachweis.
    - Abrechnung: je Stichtag „06:00 Abrechnung + 94 400“, der Saldo der Periode (Lesesicht Wirtschaft und Abrechnung).
    - Ereignis: „Angekündigt“, „Begonnen“, „Beendet“ mit Winkel-Glyphe (Ereignisse (klein), UI Requirements).
    - KI: „Südkreuz eröffnet …“ und „Südkreuz erschließt …“ (KI-Reederei).

    Eigene Eingriffe erscheinen nur über ihren Nachweis, nicht als eigene Zeile.
18. **Haltung.** Abrechnungs-, Ereignis- und KI-Zeilen entstehen aus den Logbuch-Zusammenfassungen des Kerns, unabhängig vom Puffer (Simulationskern Regel 24), und gehen deshalb auch beim Überspringen nicht verloren. Das System legt sie unter einem eigenen Spielstand-Abschnitt `logbuch` ab, höchstens `logbuch_zeilen_max`; die älteste fällt zuerst. `logbuch` ist Darstellung, kein Simulationszustand (Entscheidung des Nutzers): Wie `verwaltung` und `messung` gehört er nicht zur Prüfsumme des Simulationszustands, wohl aber zur Datenprüfsumme des Platzes (Spielstand Regel 6). Bei einer neuen Welt beginnt `logbuch` leer (ADR-0002 §15). Headless und im Golden-Run gibt es ihn nicht. Nachweis-Fenster kopiert es nicht, sondern liest sie bei jedem Öffnen aus Nachweis, der die letzten `nachweis_fenster_max` hält.
18a. **Besuchsgrenze** (Entscheidung des Nutzers, Review 2026-11-18). Der Abschnitt `logbuch` hält neben den Zeilen zwei Spielzeiten und zwei Kassenstände:
    - `gesehen_bis_s`: bis wohin der Spieler das Netz zuletzt gesehen hat. Erscheint die Rückkehr-Ansicht (Halbblatt sichtbar oder, ohne Halbblatt, Ende der Einsetz-Folge), springt es auf die Zielzeit. Danach rückt es in Ruhe und Logbuch bei jedem Sichern des Spielstands auf die aktuelle Spielzeit vor. In Lauf, Warten, Aufholen und Einsetzen steht es still.
    - `neu_ab_s`: die Grenze dieses Besuchs. Bei „Öffnen“ gilt `neu_ab_s` := `gesehen_bis_s`, bevor der Lauf beginnt; bis zum nächsten „Öffnen“ ändert es sich nicht.
    - `kasse_gesehen`: `kasse` von Besitzer 1 (Lesesicht Wirtschaft und Abrechnung, Regel 13) in dem Moment, in dem `gesehen_bis_s` gesetzt wird. Es rückt nur zusammen mit `gesehen_bis_s` vor.
    - `kasse_neu_ab`: Bei „Öffnen“ gilt `kasse_neu_ab` := `kasse_gesehen`, zusammen mit `neu_ab_s`.
    Kopf „Seit …“, Block VERLAUF, Block NACHWEIS und der Filter „Neu“ lesen nur `neu_ab_s`. Ein abgebrochener Besuch (Tab im Lauf über `besuch_pause_s` versteckt) erreicht die Rückkehr-Ansicht nie und rückt `gesehen_bis_s` deshalb nicht vor. Fehlt der Abschnitt `logbuch`, gelten beide Spielzeiten als `t0`, und beide Kassenstände fehlen. Bei einer neuen Welt stehen beide Spielzeiten auf dem Moment, in dem sie Live geht, und beide Kassenstände auf der Kasse dieses Moments, nicht auf dem Beginn des Vorlaufs. So gelten die erste Ankunft und ein Stichtag im Vorlauf nie als „neu“; unter „Alle“ stehen sie im Logbuch (Entscheidung des Nutzers 2026-12-24, neuer Einstieg). `zuletzt_aktiv` des Spielstands bestimmt nur den Besuchsbeginn (Regel 1), nicht diese Grenze. Das System bietet `neu_ab_s` und `kasse_neu_ab` als Lesung an. Die Entscheidungs-Oberfläche liest beide für ihre Folge (deren Regel 18) und für den Abrechnungsbogen: Saldo seit letztem Besuch = `kasse` − `kasse_neu_ab` (Wirtschaft und Abrechnung, UI Requirements). Fehlt `kasse_neu_ab`, entfällt die Angabe (Entscheidung des Nutzers, 2026-11-21, Cross-Review S1-b).
19. **Nur lesen.** Kein Eintrag ist ein Befehl. Ergebniskarten reagieren wie in Nachweis (Tipp zeigt die Bahn, Tipp auf die Kerbe öffnet die Karten der Linie). Abrechnungs-, Ereignis- und KI-Zeilen sind im MVP nicht antippbar.
20. Meldet der Spielstand „nicht gesichert“, zeigt das nur das Hinweisband „Nicht gesichert“ von 17 (Entscheidungs-Oberfläche Regel 21); es bleibt über Halbblatt und Logbuch sichtbar. Halbblatt und Logbuch tragen dafür keine eigene Pille (UX-Spec `spielstand.md`, SP-OQ-5, Entscheidung des Nutzers 2026-12-08).

### States and Transitions

| Zustand | Was zu sehen ist | Hinein | Hinaus |
| ---- | ---- | ---- | ---- |
| Ruhe | nichts von diesem System | Start, Schließen | → Lauf bei „Öffnen“, `abw_s` ≥ `lauf_min_s` und ohne reduzierte Bewegung; sonst → Aufholen oder Einsetzen; → Logbuch auf Ruf der Entscheidungs-Oberfläche |
| Lauf | Streifen, Karte im Lauf | Öffnen | → Warten, wenn die Scheibe fehlt; → Aufholen bei Tipp vor Live oder am Ziel, wenn der Kern nach Nachholen zurückgefallen ist (Regel 10); → Einsetzen bei Ende |
| Warten | Läufer steht, Rest getönt, Hinweis | Scheibe fehlt | → Lauf, wenn die Scheibe fertig ist; → Aufholen bei Tipp |
| Aufholen | gedämpfter Stand, Fortschrittszeile, kein Streifen | Tipp vor Live; Ziel erreicht, Kern in Nachholen zurückgefallen (Regel 10); reduzierte Bewegung vor Live | → Einsetzen, wenn der Kern Live meldet |
| Einsetzen | Folge der Karte (Marken, Nachweis) | Ende von Lauf oder Aufholen, oder Öffnen ohne Lauf; in jedem Fall geht „Ende“ an die Karte (Regel 10) | → Rückkehr, wenn die Folge endet oder getippt wird |
| Rückkehr | Halbblatt | Einsetzen | → Ruhe und Meldung „Ende der Rückkehr“ an die Entscheidungs-Oberfläche bei Knopf oder Wischen; → Logbuch „Neu“ beim Hochziehen |
| Logbuch | Vollblatt mit Filter | Ruf der Entscheidungs-Oberfläche, Hochziehen (Merker `aus_rueckkehr`) | → Ruhe beim Schließen; mit Merker `aus_rueckkehr` zusätzlich Meldung „Ende der Rückkehr“ an die Entscheidungs-Oberfläche (Regel 14) |

Ein neues „Öffnen“ bei offenem Logbuch schließt das Logbuch und startet den Lauf, ohne „Ende der Rückkehr“ zu melden; die Folge der Entscheidungs-Oberfläche kommt dann nach der nächsten Rückkehr.

### Interactions with Other Systems

| System | Richtung | Was fließt | Besitzer der Schnittstelle |
| ---- | ---- | ---- | ---- |
| Simulationskern | liest und meldet | über `EreignisstromPort`: `abonnieren(zeitraffer_us)`, `t_lauf_melden` mit dem ungekappten F2-Wert als Rechengrenze (Regel 3, Simulationskern Regel 24), `entnehmen(strom_max_n)`, `abmelden`; über `LesesichtPort`: Öffnen, Zielzeit, Nachholfortschritt und Live aus `kern_status()`, dazu die Zusammenfassungen | Simulationskern |
| Karte und Netzdarstellung | ruft und erhält | Lauf, `t_lauf`, Ende, Halbblatt-Oberkante; die Karte meldet „Tipp im Lauf“ und das Ende der Einsetz-Folge | Karte und Netzdarstellung |
| Nachweis | liest | Fenster, Zustände, Ergebniskarten | Nachweis |
| Wirtschaft und Abrechnung | liest | Stichtage im Ereignisstrom, Saldo je Periode, `kasse` von Besitzer 1 an der Besuchsgrenze (Regel 18a) | Wirtschaft und Abrechnung |
| Ereignisse (klein) | liest | Ereignisstrom, Lesesicht Regel 13, Satzbausteine | Ereignisse (klein) |
| KI-Reederei | liest | `linie_kaufen` und `region_erschliessen` der KI im Ereignisstrom | KI-Reederei |
| Brennpunkte und Maßnahmen | — | keine Lesung mehr; die Anzahl liest die Entscheidungs-Oberfläche für ihre Folge | Brennpunkte und Maßnahmen |
| Entscheidungs-Oberfläche (17) | meldet und erhält | Meldung „Ende der Rückkehr“ (startet deren Folge, Regel 18); Ruf „Logbuch öffnen“; Leiste aus in Lauf und Rückkehr; 17 liest `neu_ab_s` und `kasse_neu_ab` (Regel 18a) | Entscheidungs-Oberfläche (Folge), dieses System (Meldung) |
| Spielstand | liest und legt ab | Status „nicht gesichert“; Schlüssel `logbuch` | Spielstand (Schema), dieses System (Inhalt) |
| Test-Messung | indirekt | keine Zähler, Quoten, Prozentzeichen oder Serien auf diesen Screens (Test-Messung AC-23) | Test-Messung |

## Formulas

Alle Formeln sind ganzzahlig und nutzen `rund_div` und `ab_div` aus dem Simulationskern (Regeln 7 bis 10). Sie betreffen nur die Anzeige und ändern keinen Spielzustand; die Werte stehen in der Regeldatei dieses Systems (Klasse B, Simulationskern). Die Grenzwerte hat die `systems-designer`-Lens geprüft (Lean-Modus, in dieser Session angewendet). Zwei Befunde sind eingearbeitet: Die Strichregel der Art Bible überschreitet über 28 Tagen 28 Striche (F3), und der Läufer hält ab rund 2,6 Tagen, nicht erst ab 5 (F5).

**F1 · Laufdauer**

The `lauf_ms` formula is defined as:

`lauf_ms = lauf_min_ms + rund_div((lauf_max_ms − lauf_min_ms) · min(abw_s, lauf_voll_s), lauf_voll_s)`, nur wenn `abw_s ≥ lauf_min_s`; sonst gibt es keinen Lauf.

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| abw_s | int | 0 bis offen | calculated | Zielzeit − Spielzeit des geladenen Stands, in Sekunden |
| lauf_min_s | int | 900 bis 7200, Start 1800 | data file | Abwesenheit, unter der kein Lauf läuft; liegt über `besuch_pause_s` (300) |
| lauf_min_ms | int | 1000 bis 3000, Start 2000 | data file | kürzester Lauf |
| lauf_max_ms | int | 3000 bis 5000, Start 5000 | data file | längster Lauf; Art Bible: höchstens 5 s, unabhängig von der Abwesenheit (Säule 4) |
| lauf_voll_s | int | 3600 bis 172800, Start 43200 | data file | Abwesenheit, ab der der Lauf die volle Länge hat |

**Output Range:** `lauf_min_ms` bis `lauf_max_ms`, mit Startwerten 2 000 bis 5 000 ms. Bei `abw_s` = 0 gibt es keinen Lauf, weil `lauf_min_s` > 0 ist. `lauf_voll_s` = 0 würde durch null teilen und liegt deshalb außerhalb des Bereichs. Ist `lauf_min_ms` > `lauf_max_ms`, verwirft die Regeldaten-Prüfung die Datei.
**Example:** 6 h Abwesenheit: 2000 + 3000 · 21 600 / 43 200 = 3 500 ms. 30 min: 2000 + rund_div(3000 · 1800, 43 200) = 2 125 ms. 24 h: 5 000 ms.

**F2 · Gezeigte Zeit**

The `t_lauf` formula is defined as:

`t_lauf = min(t0 + ab_div(abw_s · e_ms, lauf_ms), t_fertig)`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| t0 | int (s) | ≥ 0 | calculated | Spielzeit des geladenen Stands |
| e_ms | int | 0 bis `lauf_ms` | calculated | Lauf-Uhr; wächst je Bild um die Bildzeit und ruht, solange der ungekappte Wert über `t_fertig` liegt (Halt des Läufers) |
| t_fertig | int (s) | t0 bis Zielzeit | calculated | Ende der letzten fertigen Scheibe (Simulationskern Regel 21) |
| abw_s, lauf_ms | int | wie F1 | calculated | |

**Output Range:** t0 bis Zielzeit. Das Produkt `abw_s · e_ms` erreicht bei 100 Tagen 8 640 000 · 5 000 = 4,3 · 10¹⁰ und braucht 64 Bit; das `int` von GDScript hat 64 Bit.
**Example:** t0 = Mo 19:40, `abw_s` 50 400 (14 h), `lauf_ms` 5 000, `e_ms` 2 750: t_lauf = t0 + 27 720 s = Di 03:22, sofern die Scheibe bis dahin fertig ist.

**F3 · Zeitstriche**

The `schritt_s` formula is defined as:

`schritt_s = 3600` wenn `abw_s ≤ 86400`; `21600` wenn `abw_s ≤ 604800`; sonst `86400 · ceil(abw_s / 2419200)`

`y(t) = y_oben + ab_div((y_unten − y_oben) · (t − t0), abw_s)`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| schritt_s | int (s) | 3600, 21600 oder ganze Tage | calculated | Abstand der Zeitstriche; Striche stehen auf vollen Vielfachen `k · schritt_s` in Ortszeit mit `t0 + versatz_s < k · schritt_s ≤ t0 + versatz_s + abw_s` (halboffen: links offen, rechts geschlossen) |
| versatz_s | int (s) | −86 400 bis 86 400 | Host | Versatz der Ortszeit gegen UTC, Osten positiv (`HostEingaenge.zeitzone_versatz_s`, ADR-0003 §3); 0 heißt Weltzeit |
| striche | int | 0 bis 28 | calculated | `ab_div(t0 + abw_s, schritt_s) − ab_div(t0, schritt_s)`; bei `abw_s` < 3 600 immer 0 |
| y_oben, y_unten | int (dp) | Start 70 und Bildhöhe − 44 | constant | erste und letzte Zeile des Streifens unter der Gesamtzeit |
| striche_max | int | 28 | constant | Art Bible, Zeitraffer |

**Output Range:** höchstens 28 Striche. Im halboffenen Intervall gilt `striche ≤ ceil(abw_s / schritt_s)`, und das ist in jeder Stufe höchstens 28: bis 86 400 s höchstens 24, bis 604 800 s höchstens 28, darüber mit `n = ceil(abw_s / 2 419 200)` höchstens `ceil(abw_s / (n · 86 400))` ≤ 28. Ein langer Strich steht um 00:00 Ortszeit, wenn `schritt_s` kleiner als ein Tag ist. Unter 3 600 s Abwesenheit gibt es keinen Strich, auch wenn das Intervall eine volle Stunde überdeckt (feste Regel, nicht aus der Formel). Die Zahl hängt von `t0` ab: 86 401 s ergeben ab 00:00 vier Striche, ab 05:59:59 fünf.
**Example:** 40 Tage: `ceil(3 456 000 / 2 419 200)` = 2, also ein Strich je 2 Tage, 20 Striche. 28 Tage: 28 Striche je Tag. Die Art-Bible-Regel „darüber je Tag“ hätte bei 40 Tagen 40 Striche ergeben; der letzte Term ist deren Ergänzung.

**F4 · Zeichendichte im Streifen**

The `punkt_zeigen` rule is defined as:

`punkt_zeigen = (y(t_ankunft) − y_letzter_punkt ≥ punkt_abstand_dp)`; `marke_zeigen = (abw_s ≤ 604800)`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| punkt_abstand_dp | int | 3 bis 8, Start 4 | data file | Mindestabstand zweier Ankunftspunkte; nähere verschmelzen mit dem zuletzt gezeichneten |
| y_letzter_punkt | int (dp) | y_oben bis y_unten | calculated | Lage des zuletzt gezeichneten Ankunftspunkts |

**Output Range:** höchstens `(y_unten − y_oben) / punkt_abstand_dp` Punkte, bei 844 dp Bildhöhe 182. Stichtags-Marken erscheinen nur bis 7 Tage Abwesenheit, also höchstens 14. Die Gesamtzeit steht kurz („14 h“, „3 Tage“, „40 T“) und berührt die Lochung nicht (offener Punkt der Art Bible).
**Example:** 14 h, 730 dp Streifen: 1 h = 52 dp; zwei Ankünfte 3 min auseinander liegen 2,6 dp auseinander und werden ein Punkt.

**F5 · Ab wann der Läufer hält** (abgeleitet, keine Stellschraube)

The `abw_halt_s` formula is defined as:

`abw_halt_s = ab_div(lauf_max_ms · 10^6 · 100, q_ns · wand_pct)`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| q_ns | int | Budgetgrenze 11 574 | calculated | Rechenzeit je Spielsekunde (Simulationskern, Formulas) |
| wand_pct | int | Start 192 | calculated | Wanduhr je Rechenzeit in Prozent; Simulationskern: 100 Tage kosten 100 s Rechnen und 192 s Wanduhr |

**Output Range:** mit Startwerten rund 225 000 s, also etwa 2,6 Tage. Darunter hält der Läufer nicht. Darüber hält er insgesamt etwa `abw_s · q_ns · wand_pct / 10^11 − lauf_max_ms` Millisekunden.
**Example:** 40 Tage: 3 456 000 · 11 574 · 192 / 10^11 ≈ 76 800 ms Wanduhr, abzüglich 5 000 ms Lauf ≈ 72 s Halt; 100 Tage ≈ 187 s. Tippen beendet jederzeit (Regel 7).

**F6 · `zeitraffer_us` an den Simulationskern**

The `zeitraffer_us` formula is defined as:

`zeitraffer_us = lauf_ms · 1000`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| lauf_ms | int | wie F1 | calculated | |
| strom_max_n | int | 64 bis 4096, Start 512 | data file | Höchstzahl der Einträge, die das System je Bild mit `entnehmen` aus dem Puffer holt (Regel 6). Rechnung zum Start: bei `ereignisse_pro_tag` 26 000 fallen in einem 5-s-Lauf ohne Halt (höchstens rund 2,6 Tage, F5) etwa 67 600 Einträge an, bei 30 Bildern je Sekunde also etwa 446 je Bild; 512 lässt Spielraum. Neuer Wert 2026-12-22, freigegeben vom Nutzer |

**Output Range:** 2 000 000 bis 5 000 000; 0 bedeutet Überspringen (Simulationskern). Der Platzhalter 20 000 000 im Simulationskern ist ersetzt (Nachzug 2026-11-21). Wegen der Rechengrenze (Regel 4) hält der Puffer im Lauf nur Ereignisse bis `t_lauf` plus eine Scheibe; ein voller Puffer tritt im Lauf nicht auf.
**Example:** 6 h Abwesenheit: 3 500 000 µs.

**F7 · Logbuch-Haltung**

The `zeile_halten` rule is defined as:

`zeile_halten = (t_zeile ≥ jetzt − logbuch_alter_s)` und die Zeile gehört zu den neuesten `logbuch_zeilen_max`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| logbuch_alter_s | int | 86 400 bis 2 592 000, Start 604 800 | data file | Horizont der Zeilen; gleich dem der 21 Nachweis-Fenster (etwa 7 Tage bei 3 Fenstern am Tag) |
| logbuch_zeilen_max | int | 32 bis 512, Start 128 | data file | Obergrenze der Zeilen im Schlüssel `logbuch` |
| zeile_bytes | int | 16 | constant | Weltzeit, Art und Bezüge einer Zeile |
| t_zeile | int (s) | ≥ 0 | calculated | Weltzeit des Ereignisses, aus dem die Zeile stammt |
| jetzt | int (s) | ≥ 0 | calculated | Spielzeit beim Laden oder Schreiben des Schlüssels `logbuch` |
| gesehen_bis_s | int (s) | ≥ 0 | stored (`logbuch`) | Spielzeit, bis zu der der Spieler das Netz zuletzt gesehen hat (Regel 18a) |
| neu_ab_s | int (s) | 0 bis `gesehen_bis_s` | stored (`logbuch`) | Grenze „seit dem letzten Besuch“ für Kopf, Blöcke und Filter „Neu“ (Regel 18a) |
| kasse_gesehen | int (Geld, roh) | wie `kasse` | stored (`logbuch`) | `kasse` von Besitzer 1 beim letzten Setzen von `gesehen_bis_s` (Regel 18a) |
| kasse_neu_ab | int (Geld, roh) | wie `kasse` | stored (`logbuch`) | Kassenstand an der Grenze `neu_ab_s`, Basis des Saldos seit letztem Besuch (Regel 18a) |

**Output Range:** 0 bis `logbuch_zeilen_max` Zeilen, höchstens 128 · 16 = 2 048 Byte, dazu 32 Byte für `gesehen_bis_s`, `neu_ab_s`, `kasse_gesehen` und `kasse_neu_ab`. Erwartet werden etwa 9 Zeilen je Tag (2 Stichtage, 3 Ereigniszeilen bei einem Ereignis je Tag, höchstens 4 KI-Zeilen), also rund 63 in 7 Tagen; die Obergrenze lässt doppelten Puffer. Bei langer Abwesenheit fallen die ältesten Zeilen (Edge Cases).
**Example:** 100 Tage Abwesenheit erzeugen rund 900 Zeilen; gehalten werden die neuesten 128 innerhalb von 7 Tagen.

**F8 · Darstellungswerte**

| Wert | Type | Range | Source | Description |
|------|------|-------|--------|-------------|
| blatt_hoehe_max | int (%) | 35 bis 60, Start 45 | data file | Höchsthöhe des Rückkehr-Halbblatts in Prozent der Bildhöhe, 380 dp bei 844 |
| warte_hinweis_ms | int | 0 bis 2000, Start 600 | data file | Verzug, bis „Netz holt auf …“ bei stehendem Läufer erscheint |
| streifen_b | int (dp) | 56 | constant | Breite des Logstreifens (Art Bible; Karte und Netzdarstellung führt ihn als Konstante dieses Systems) |
| streifen_aus_ms | int | 150 | constant | Hinausfahren des Streifens (Art Bible) |

## Edge Cases

`systems-designer` nicht konsultiert (Lean-Modus); vor der Produktion manuell prüfen.

**Öffnen und Lauf**

- **If die Abwesenheit unter `lauf_min_s` liegt und seit dem letzten Besuch kein Eintrag entstand**: Kein Lauf und kein Halbblatt; die Leiste der Entscheidungs-Oberfläche erscheint direkt. Die Ruhezeile steht nur im Logbuch unter „Neu“ (Regel 12).
- **If der Kern in Laden bleibt** (Uhr-Rückfrage, ungültiger Spielstand): Kein Lauf; das System wartet auf Nachholen. Die Rückfrage gehört Simulationskern und Spielstand.
- **If die Uhr vor der Spielzeit steht** (`abw_s` ≤ 0): Kein Lauf; die Rückkehr-Ansicht erscheint nur, wenn sie Einträge hat.
- **If der Tab im Lauf versteckt wird und vor `besuch_pause_s` zurückkehrt**: Lauf-Uhr und Rechnen ruhen (Kern Pausiert); der Lauf läuft an derselben Stelle weiter.
- **If der Tab im Lauf versteckt wird und nach `besuch_pause_s` zurückkehrt**: Das neue „Öffnen“ beendet den alten Lauf ohne Einsetz-Folge, und ein neuer Lauf beginnt mit `t0` = zuletzt gerechneter Stand (wegen Regel 4 gleich `t_lauf`). Die Rückkehr-Ansicht deckt die Zeit ab `neu_ab_s` ab; weil der abgebrochene Besuch die Rückkehr-Ansicht nie erreichte, steht `gesehen_bis_s` noch auf dem Stand des letzten Besuchs mit Rückkehr-Ansicht (Regel 18a).
- **If reduzierte Bewegung im Lauf eingeschaltet wird**: Der Lauf endet wie bei einem Tipp (Regel 7).
- **If sich das Bildmaß im Lauf ändert** (Drehung, Browserleiste, Safe Area): `y(t)` und die Stauchung werden ohne Übergang neu gerechnet; der Lauf läuft weiter.
- **If mehr als zwei Ereignisse gleichzeitig aktiv sind**: Der Streifen zeigt die Klammern der zwei frühesten Beginne; die übrigen stehen nur in der Liste (Ereignisse (klein), Visual/Audio).
- **If ein Stichtag auf derselben Höhe wie eine Ankunft liegt**: Beide werden gezeichnet; die Marke steht am linken Rand, der Punkt in der Mitte des Streifens.
- **If der Spielstand im Lauf „nicht gesichert“ meldet**: Im Streifen steht nichts; der Status steht im Hinweisband (Regel 20).

**Rückkehr und Logbuch**

- **If ein Fenster noch rechnet**: Es steht als „Nachweis wird gerechnet“ an seinem Platz. Wird es bei offenem Halbblatt Bereit, wechselt die Zeile ohne Animation zur Ergebniskarte; auf der Karte bleibt der Nachweis Bereit, bis das Halbblatt schließt. Dann läuft seine Folge auf der freien Karte, bevor die Entscheidungs-Oberfläche den ersten Schritt ihrer Folge öffnet (deren Regel 18; Nachweis, AC-56; Entscheidung des Nutzers, 2026-11-21).
- **If nach langer Abwesenheit mehr Zeilen anfallen als `logbuch_zeilen_max` oder Zeilen älter als `logbuch_alter_s` sind**: Die ältesten Zeilen fallen (F7). Fiel seit dem letzten Besuch eine Zeile, steht oben im Block VERLAUF „Ältere Einträge nicht gehalten“; das System merkt sich dafür im Schlüssel `logbuch` ein Kennzeichen.
- **If eine Ereigniszeile nicht mehr in der Lesesicht von Ereignisse (klein) steht** (`nachlauf_s` vorbei): Die Zeile bleibt im Logbuch, weil sie aus den Zusammenfassungen stammt.
- **If die Liste länger als das Halbblatt ist**: Sie scrollt im Halbblatt; der Knopf bleibt unten stehen.
- **If bei offenem Halbblatt oder offenem Logbuch ein neues „Öffnen“ kommt**: Beide schließen ohne Übergang, und der Lauf beginnt.
- **If der Kern im laufenden Besuch aus Live in Nachholen fällt** (Rückstand über `live_rueckstand_max_s`): Kein Lauf, weil kein Besuchsbeginn vorliegt. Die Sperre von „Maßnahme bestätigen“ regelt Brennpunkte und Maßnahmen.
- **If der Spieler überspringt statt zuzuschauen**: Logbuch-Zeilen und Prüfsumme sind gleich (Simulationskern AC-31); das Logbuch hängt nicht davon ab, ob getippt wurde.
- **If ein Spielstand ohne Schlüssel `logbuch` geladen wird** (Stand vor diesem System): Das Logbuch beginnt leer; Nachweis-Fenster erscheinen trotzdem, weil sie aus Nachweis gelesen werden.
- **If sich die Zahl der Brennpunkte bei offenem Halbblatt ändert**: Am Halbblatt ändert sich nichts, weil der Knopf „Weiter“ keine Zahl trägt; die Entscheidungs-Oberfläche liest die Anzahl erst beim Start ihrer Folge.

## Dependencies

| System | Art | Schnittstelle | Status |
| ---- | ---- | ---- | ---- |
| Simulationskern | hart | `EreignisstromPort` (`abonnieren`, `t_lauf_melden` als Rechengrenze nach Simulationskern Regel 24, `entnehmen`, `abmelden`); `LesesichtPort` (Öffnen, Zielzeit, Nachholfortschritt und Live aus `kern_status()`, Zusammenfassungen); `zeitraffer_us` (F6) | Approved; Nachzug eingetragen 2026-11-21 |
| Karte und Netzdarstellung | hart | Lauf, `t_lauf`, Ende; die Karte meldet „Tipp im Lauf“ und das Ende der Einsetz-Folge; Halbblatt-Oberkante für den Auto-Versatz | Approved |
| Nachweis | hart | Fenster je Besuch, Zustände, Ergebniskarte, Reihenfolge in der Liste | Approved |
| Spielstand | hart | Schlüssel `logbuch` (Simulationskern Regel 26), Status „nicht gesichert“ | Approved |
| Entscheidungs-Oberfläche (17) | hart, wechselseitig | Dieses System meldet „Ende der Rückkehr“ (Knopf, Wischen oder Schließen des hochgezogenen Logbuchs, Regeln 13 und 14), 17 startet seine Folge (deren Regel 18); 17 ruft „Logbuch öffnen“ und blendet seine Leiste in Lauf und Rückkehr aus; 17 liest `neu_ab_s` und `kasse_neu_ab` (Regel 18a) | Approved (2026-11-19); bestätigt den Vertrag (dort OQ-7 geschlossen) |
| Wirtschaft und Abrechnung | weich | Stichtage im Ereignisstrom, Saldo je Periode, `kasse` von Besitzer 1 an der Besuchsgrenze (Regel 18a) | Approved |
| Ereignisse (klein) | weich | Ereignisstrom (`ereignis_planen`, `ereignis_beginn`, `ereignis_ende`), Lesesicht Regel 13, Satzbausteine | Approved |
| KI-Reederei | weich | `linie_kaufen` und `region_erschliessen` der KI im Ereignisstrom, Anzeigename | Approved |
| Brennpunkte und Maßnahmen | weich | Sperre der Planung im Lauf (Regel 8); die Anzahl liest seit dem Abgleich die Entscheidungs-Oberfläche | Approved |
| Test-Messung | indirekt | keine Zähler, Quoten, Prozentzeichen oder Serien auf diesen Screens (Test-Messung AC-23) | Approved |
| Reederei-Identität | weich | `name` | Approved |
| Einstieg (19) | weich, hängt von diesem System ab | wartet Lauf und Rückkehr-Ansicht ab, bevor ein Schritt beginnt oder ein Ziel erscheint; zeigt die Eröffnungsfahrt ohne dieses System | Approved |

**Abhängig von diesem System:** Chronik (22, Alpha, weich) liest das Logbuch. Einstieg (19, weich) wartet Lauf und Rückkehr-Ansicht ab, bevor ein Schritt beginnt. Test-Messung prüft die Screens dieses Systems (AC-23).

**Gegenrichtung.** Simulationskern, Karte und Netzdarstellung, Nachweis, Wirtschaft und Abrechnung, Ereignisse (klein), KI-Reederei, Spielstand und seit dem Nachzug vom 2026-11-21 auch Brennpunkte und Maßnahmen nennen dieses System bereits. Test-Messung nennt es seit dem 2026-11-22 als indirekte Abhängigkeit (AC-23). Die Entscheidungs-Oberfläche trägt es in ihrem eigenen GDD ein.

**Kreis mit der Entscheidungs-Oberfläche.** Beide Systeme rufen sich nur über benannte Rufe, wie Karte und Netzdarstellung mit der Entscheidungs-Oberfläche. Die Schnittstelle besitzt jeweils das System, das das Blatt zeigt.

## Visual/Audio Requirements

`art-director`-Lens in dieser Session angewendet (Lean-Modus; Pflicht, weil der Spieler die Rückmeldung dieses UI-Systems liest). Alle dp- und ms-Werte sind Startwerte für 390 × 844 und am Gerät zu prüfen. Mockups: `zr-overview.png`, `zr-c-fragen.png`, `zr-formeln.png`, `zr-edge.png`, `zr-visual.png` (Skizzen der Design-Session).

**Geltende Grundsätze:** Art Bible Abschnitt 2, Zeitraffer und Rückkehr (Logstreifen, Petrol-Tief, im Lauf keine Namen, Marken oder Prognose, keine Nachziehstriche); Abschnitt 1, Prinzip 1 (vorhandene Form wählen) und Prinzip 3 (Ruhe, Drei-Sekunden-Blick); Abschnitt 3, UI-Formgrammatik (Radius 12 dp, Pillen, Winkel unter 90 Grad nur als Zitat); Abschnitt 4, UI-Palette (Knochenweiß als Fläche im UI erlaubt, Primärknopf Knochenweiß, keine Signalfarbe als Text). **Keine Ausnahme zur Art Bible**; eine Ergänzung: die Strichregel über 28 Tage (F3).

| Ereignis | Bild | Dauer und Kurve | Reduzierte Bewegung |
| ---- | ---- | ---- | ---- |
| Lauf beginnt | Streifen fährt von links herein, die Karte staucht zugleich (Karte und Netzdarstellung) | 150 ms, ease-out | entfällt |
| Läufer läuft | Linie 2 dp in Petrol über die Streifenbreite, Zunge 8 dp in Knochenweiß in die Karte, Etikett mit Wochentag und Uhrzeit (12 dp fett, Petrol auf Knochenweiß); gelaufener Teil mit 8 % Petrol getönt | linear | entfällt |
| Zeichen erreicht | Ankunftspunkt, Klammer und Stichtags-Marke erscheinen ohne Einblenden, wie vom Schreiber gesetzt | 0 ms | entfällt |
| Warten | Streifen unter dem Läufer mit 18 % Petrol-Tief getönt; nach `warte_hinweis_ms` Pille „Netz holt auf …“ (Knochenweiß, Petrol-Text) unten in der Karte | Pille 150 ms Deckkraft | ohne Übergang |
| Lauf endet | Streifen fährt nach links hinaus, der Grund wechselt auf Petrol-Grund (Art Bible) | 150 ms, ease-in | 0 ms |
| Aufholen | Karte mit Petrol-Tief zu 55 % abgedeckt, Pille mit Fortschritt in der Mitte | 150 ms | 0 ms |
| Halbblatt hoch und zu | Panel in Petrol-Hoch, Radius 12 dp, Griff 40 × 4 dp | 250 ms ease-out, 200 ms ease-in | 0 ms |
| Filterwechsel, Zeilenwechsel | ohne Animation | 0 ms | – |

**Streifen.** Fläche Knochenweiß, 56 dp breit, volle Höhe. Lochung Ø 6 dp in Petrol-Tief am rechten Rand, Abstand 42 dp. Gesamtzeit 13 dp fett links der Lochung. Zeitstriche 1 × 10 dp, langer Strich um 00:00 22 dp. Ankunftspunkt Ø 5 dp. Ereignis-Klammer 2 dp mit Winkel am Beginn (Ereignisse (klein)). Stichtags-Marke 10 × 4 dp. Alle Zeichen in Petrol (10,51:1 auf Knochenweiß).

**Listenzeilen in Halbblatt und Logbuch.** Nachweis-Fenster stehen als Ergebniskarte nach Nachweis, unverändert. Die übrigen Zeilen sind 48 dp hoch (Tippziel ≥ 44 dp): Glyphe in einer Spalte von 26 dp, Zeit 12 dp in Knochen-Zwei (5,25:1), Text 13 dp in Knochenweiß (7,51:1). Ereignistexte brechen zweizeilig um und werden nicht gekürzt. Tagesköpfe 11 dp fett in Knochen-Zwei.

**Glyphen** (Prinzip 1, vorhandene Formen):

| Eintrag | Glyphe |
| ---- | ---- |
| Nachweis | zitierte V-Kerbe 16 × 8 dp, nur wenn auf der Karte eine Kerbe steht (Nachweis) |
| Abrechnung | kleiner Bogen 14 × 8 dp in Knochen-Zwei, Zitat des Abrechnungsbogens |
| Ereignis | Winkel nach Ereignisse (klein) |
| KI | fremder Rumpf 14 dp im Fremd-Ton (KI-Reederei) |
| „Ältere Einträge nicht gehalten“ | drei Lochungspunkte |

**Farbe.** Hausfarbe kommt nie vor. Zinnober und Messing kommen nicht vor; die Ergebniskarte zeigt keine Messing-Strichelung (Nachweis). „Nicht gesichert“ steht nur im Hinweisband von 17, nicht als Pille in diesem System (Regel 20).

**Farbfehlsicht und Graustufen.** Der Streifen ist einfarbig Petrol auf Knochenweiß; die Eintragsarten unterscheiden sich durch die Form der Glyphe, nicht durch Farbe.

**Audio.** Im MVP gibt es keinen Ton; Audio ist ein Alpha-System, und auch der Nachweis hat keinen Ton.

**QA-Screenshots** (`production/qa/evidence/`): `zr-lauf.png`, `zr-warten.png`, `zr-aufholen.png`, `zr-rueckkehr.png`, `zr-rueckkehr-gerechnet.png`, `zr-logbuch-alle.png`, `zr-40-tage.png`, `zr-graustufen.png`.

## Game Feel

**Gefühlsziel:** den Fahrtenschreiber aus dem Kasten ziehen, Neugier mit Beleg (Art Bible). Der Lauf ist gerafft und gerichtet, von oben nach unten, dann steht er. Danach liest der Spieler ab; er wird nicht unterhalten. Zeitleiste: `zr-feel.png`.

| Moment | Ziel | Startwert |
| ---- | ---- | ---- |
| Öffnen bis erstes Lauf-Bild | sofort | höchstens 100 ms ab „Öffnen“; der Lauf startet ab der ersten fertigen Scheibe (Simulationskern Regel 22) |
| Läufer | gleichmäßig wie ein Schreiber | linear, ohne Beschleunigung, Bildrate des Geräts; kein Sprung über mehr als 2 Zeitstriche zwischen zwei Bildern |
| Tipp im Lauf | Abbruch ohne Verlust | Der Streifen fährt im nächsten Bild an (höchstens 16 ms bei 60 fps); kein zweiter Tipp, keine Rückfrage |
| Lauf-Ende bis Halbblatt steht | einmal, kurz | Streifen 150 ms, Marken 200 ms, Ende der Nachweis-Folge höchstens 1 400 ms nach den Marken (Nachweis), Halbblatt 250 ms: steht höchstens 2 000 ms nach Lauf-Ende, bei zwei und mehr Fenstern höchstens 2 600 ms (ab dem dritten Fenster nur Schlussbild, Nachweis; Entscheidung des Nutzers, 2026-11-22, Cross-Review W2 und I11) |
| Drei-Sekunden-Blick (Prinzip 3) | klar, ob etwas zu tun ist | 3 s nach Lauf-Ende sind Kerbe, Eintrag und Knopf „Weiter“ sichtbar (Nachweis AC-71) |
| Halbblatt ziehen | folgt dem Finger | 1:1; Loslassen über 30 % Zusatzhöhe oder mit Wischbewegung nach oben öffnet das Logbuch, sonst federt es in 200 ms zurück |
| Knopf „Weiter“ und Wischen | Übergabe ohne Bruch | Halbblatt schließt in 200 ms; die Meldung „Ende der Rückkehr“ geht höchstens 100 ms nach dem Tipp oder dem Ende des Wischens hinaus |
| Filter „Neu“ und „Alle“ | sofort | Tippantwort höchstens 100 ms, ohne Animation |
| Aufholen nach Tipp | ehrlich, nicht hektisch | Die Fortschrittszeile aktualisiert höchstens 4-mal je Sekunde; keine Prozentzahl (Test-Messung AC-23) |

**Was es nicht gibt:** kein Hochzählen von Beträgen, keine Jubelform, kein Ton, keine Zusammenfassung als Pop-up vor der Karte. Das Netz kommt zuerst (Art Bible: Schlussbild).

**Leistung:** Der Lauf rendert in der Bildrate des Geräts und teilt das Rechenbudget mit dem Kern (`render_us`, Simulationskern Formulas). Ziel: kein Bild über 33 ms auf dem Referenzgerät; gemessen im Zeitraffer-Spike.

## UI Requirements

`ux-designer` nicht befragt (Lean-Modus). Dieses GDD legt Inhalt, Wortlaut und Reihenfolge fest; die Ausführung legt die UX-Spezifikation fest.

| Screen | Inhalt | Regel |
| ---- | ---- | ---- |
| Lauf | Streifen mit Gesamtzeit und Läufer-Uhr; Karte im Lauf | kein weiterer Text; Pille „Netz holt auf …“ nur beim Warten |
| Aufholen | gedämpfter Stand, Pille „Netz holt auf · Do 22:00 von Sa 09:00“ | zwei Weltzeiten statt Prozent |
| Rückkehr-Halbblatt | Kopf „Seit Mo 19:40“, Unterzeile „14 h · 2 Fenster“; Blöcke NACHWEIS und VERLAUF; Knopf | Knopf als Primärpille unten, immer sichtbar |
| Logbuch | Kopf „Logbuch“, Unterzeile „letzte 7 Tage“; Schalter „Neu“ und „Alle“; Tagesköpfe „HEUTE“, „GESTERN“, sonst „DI 17.11.“ | „Alle“ öffnet am Ende; Schließen über Griff oder Wischen nach unten |

**Wortlaute** (Sprachschlüssel `zr.*`, vorläufig bis zur UX-Spezifikation):

- Abwesenheit: unter 1 h „42 min“, bis 48 h „14 h“, darüber „3 Tage 4 h“, ab 7 Tagen „40 Tage“; im Streifen kurz „40 T“.
- Zeiten in der Ortszeit des Geräts wie im übrigen Spiel („Di 03:00“); innerhalb einer Tagesgruppe nur „03:00“. Tagesgruppen („HEUTE“, „GESTERN“, Wochentag) wechseln um 00:00 Ortszeit. Nur die Anzeige rechnet um; Kern, Spielstand und Stichtage bleiben bei Weltzeit (UTC). Meint dieses GDD eine gezeigte Zeit „in Weltzeit“, steht sie auf dem Bildschirm in Ortszeit.
- Der Versatz wird bei jedem Öffnen neu gelesen und gilt für alle gezeigten Zeiten. Nach einer Zeitumstellung oder einer Reise stehen ältere Einträge deshalb um den Unterschied verschoben: Eine Abrechnung, die im Sommer um 08:00 stand, steht im Winter bei 07:00. Einen Versatz je Zeitpunkt lässt ADR-0003 §3 heute nicht zu.
- Abrechnung: „Abrechnung + 94 400“ oder „Abrechnung − 12 300“, Geldformat nach Wirtschaft und Abrechnung, echtes Minuszeichen U+2212.
- Ereignis: die drei Sätze aus Ereignisse (klein), UI Requirements.
- KI: „{Name} eröffnet {Hafen} – {Hafen}.“ und „{Name} erschließt {Region}.“ (KI-Reederei).
- Nachweis: Kopf, Sätze und „Nachweis wird gerechnet“ aus Nachweis.
- Ruhezeile „Ruhige Fahrt. Nichts Besonderes seit {Zeit}.“; „Ältere Einträge nicht gehalten“; Knopf „Weiter“.

**Quelle der Ereigniszeilen.** Die Zeilen kommen aus den Zusammenfassungen (Regel 18). Ausnahme nach Ereignisse (klein), Edge Cases: Endet ein abgelehntes Ereignis ohne `ereignis_ende` im Ereignisstrom, schreibt das System die Zeile „Beendet“ beim Öffnen aus der Lesesicht. Das präzisiert den Satz in Ereignisse (klein), das Rückkehr-Logbuch lese die Lesesicht (Cross-References).

**Zugänglichkeit.**

- Lauf: Ein Vorleser sagt einmal über eine Live-Region (`accessibility_live`, Godot 4.7) „Zeitraffer, 14 Stunden. Tippen zum Beenden.“; die Zeichen im Streifen liest er nicht einzeln.
- Rückkehr: Danach liest er die Liste in Reihenfolge; Glyphen werden als Wort gesprochen („Abrechnung“, „Ereignis“, „Nachweis“, „Mitbewerber“).
- Tastatur im Web: Leertaste und Escape beenden den Lauf, Escape schließt Halbblatt und Logbuch.
- Reduzierte Bewegung: Systemeinstellung oder Spiel-Option; ob der Web-Build die Systemeinstellung liest, ist offen (Open Questions).

**Verbote.** Kein Tageszähler, keine Quote, kein Prozentzeichen, keine Serie (Test-Messung AC-23). Die Zahl der Fenster ist eine Mengenangabe, keine Quote.

> **📌 UX Flag — Zeitraffer, Rückkehr, Logbuch**: Dieses System hat UI-Anforderungen. In der Pre-Production vor den Epics `/ux-design` für Lauf, Rückkehr-Halbblatt und Logbuch ausführen; Stories verweisen dann auf `design/ux/`, nicht auf dieses GDD. Die Specs nehmen die Logbuch-Anforderungen von Nachweis, Ereignisse (klein) und KI-Reederei mit auf.

## Cross-References

**Nachzug** heißt: Ein freigegebenes GDD muss Text ändern; das geschieht nur mit eigener Freigabe des Nutzers. Offene Nachzüge stehen auch unter Open Questions.

| Dieses GDD | Bezieht sich auf | Inhalt | Status |
| ---- | ---- | ---- | ---- |
| Regeln 1, 2, Edge Cases | `design/gdd/simulationskern.md` Regel 17, `besuch_pause_s` | Besuchsbeginn | vorhanden (Approved) |
| Regeln 3 bis 7, F5, F6 | `design/gdd/simulationskern.md` Regeln 21, 22, 24, States and Transitions, Formulas (`zeitraffer_us`, `puffer_max`, `q_ns`), Zeile „Regeln 22 und 24, `zeitraffer_us`“ der offenen Punkte | Abnehmer, Überspringen, Puffer | vorhanden (Approved); Nachzug eingetragen 2026-11-21 (Rechengrenze `t_lauf` in Regel 24 und AC-80; `zeitraffer_us` = `lauf_ms` · 1000 statt Platzhalter 20 000 000; „Eingriffe während des Zeitraffers“ beantwortet: nein) |
| Regeln 3, 7, 10, 14, Edge Cases | `design/gdd/karte-und-netzdarstellung.md` Darstellung Lauf und Rückkehr-Einsetzen, Interactions, `streifen_b` | Lauf, Ende, „Tipp im Lauf“ | vorhanden (Approved); Nachzug eingetragen 2026-11-21 |
| Regeln 11, 12, 16, 17, 19, Edge Cases | `design/gdd/nachweis.md` Regel 15, Zustände, Folge, Ergebniskarte, Reihenfolge in der Liste, AC-56, AC-66, AC-71, Open Question 14 | Liste je Fenster, „Nachweis wird gerechnet“ | vorhanden (Approved); Nachzug eingetragen 2026-11-21 (Zeilen „nicht entworfen“ auf vorhanden; Open Question 14 beantwortet: Marken unabhängig, Halbblatt nach der Folge) |
| Regeln 6, 17, UI Requirements | `design/gdd/wirtschaft-und-abrechnung.md` Visual/Audio („Karte“), Open Question zum Stichtag | Stichtag | vorhanden (Approved); Nachzug eingetragen 2026-11-21 (Stichtag als Marke im Streifen, Satz in Rückkehr-Ansicht und Logbuch; Open Question beantwortet) |
| Regeln 6, 17, Edge Cases, UI Requirements | `design/gdd/ereignisse.md` Regeln 13 und 14, Edge Cases, UI Requirements, Open Question 8 | Klammer, Logbuch-Sätze | vorhanden (Approved); Nachzug eingetragen 2026-11-21 (Open Question 8 beantwortet: zwei Spuren im 56-dp-Streifen; Quelle der Zeilen sind die Zusammenfassungen, die Lesesicht nur für „Beendet“ ohne `ereignis_ende`) |
| Regel 17 | `design/gdd/ki-reederei.md` UI-Zeilen, AC-48 | KI-Zeilen | vorhanden (Approved) |
| Regeln 8, 13 | `design/gdd/brennpunkte-und-massnahmen.md` Edge Cases, AC-26, Open Question „Planen während des Zeitraffers“ | Sperre, Anzahl der Brennpunkte | vorhanden (Approved); Nachzug eingetragen 2026-11-21 (Open Question beantwortet: nein; dieses System in den Dependencies) |
| Regeln 18, 20 | `design/gdd/spielstand.md` Regel 6, Status „nicht gesichert“ | Abschnitt `logbuch` außerhalb der Prüfsumme des Simulationszustands | vorhanden (Approved); Nachzug eingetragen 2026-11-21 (Regel 6 und Regel 12) |
| UI Requirements (Verbote) | `design/gdd/test-messung.md` AC-23 | keine Zähler, Quoten, Serien | vorhanden (Approved); dieses System in die Dependencies |
| Regeln 8, 13, 16 | `design/gdd/entscheidungs-oberflaeche.md` Regel 18, Dependencies, OQ-7 | Leiste aus, Meldung „Ende der Rückkehr“, Logbuch-Einstieg | abgeglichen 2026-11-18; beide Approved, OQ-7 dort geschlossen |
| Visual/Audio, F3, F4 | `design/art/art-bible.md` Abschnitt 2, Zeitraffer und Rückkehr | Logstreifen | vorhanden; Ergänzung Strichregel über 28 Tage; offener Punkt „Gesamtzeit gegen Lochung“ beantwortet (Kurzform) |
| Overview | `design/gdd/game-concept.md` Kürzungsfolge, Feedback clarity, MVP-Punkt 6 | Logbuch in die Rückkehr-Ansicht ziehen | vorhanden |

## Acceptance Criteria

`qa-lead`-Lens in dieser Session angewendet (Lean-Modus, Pflicht für diesen Abschnitt). Logic-Tests laufen mit gdUnit4, Fake-Uhr und dem Standardszenario `SZ` des Simulationskerns; ein `Fake-Kern` liefert Scheiben nach Vorgabe. UI- und Visual-Nachweise sind Playwright-Screenshots des Web-Builds in `production/qa/evidence/`.

**Lauf und Formeln**

- **AC-1** (Logic, Regel 1) **GIVEN** ein Spielstand mit `zuletzt_aktiv` = T, **WHEN** der Tab bei T + `besuch_pause_s` − 1 sichtbar wird, **THEN** gibt es weder Lauf noch Halbblatt. **WHEN** er bei T + 7 200 sichtbar wird, **THEN** ist der Zustand Lauf.
- **AC-2** (Logic, Regel 1) **GIVEN** ein leerer Speicher, **WHEN** eine neue Welt nach Live geht, **THEN** bleibt der Zustand Ruhe, ohne Lauf und ohne Halbblatt, auch nach einem Vorlauf über `lauf_min_s` und während der ganzen Eröffnung. **GIVEN** ein geladener Stand, dessen Spielzeit um 0, 4 000 beziehungsweise 9 749 s über seiner Gründungszeit liegt, bei `vorlauf_s` 9 750, **WHEN** er 2 h später Live geht, **THEN** gilt dasselbe, und `neu_ab_s` ist der Live-Moment. Bei 9 750 s läuft er als gewöhnliche Rückkehr.
- **AC-3** (Logic, F1, Grenzen) **WHEN** `abw_s` 1 799, 1 800, 21 600, 43 200 und 8 640 000 ist, **THEN** gibt es keinen Lauf beziehungsweise ist `lauf_ms` 2 125, 3 500, 5 000 und 5 000.
- **AC-4** (Logic, F1, Regeldaten) **GIVEN** eine Regeldatei mit `lauf_min_ms` 4 000 und `lauf_max_ms` 3 000 oder mit `lauf_voll_s` 0, **WHEN** sie geladen wird, **THEN** wird sie abgelehnt.
- **AC-5** (Logic, Regel 3, F2) **GIVEN** ein `Fake-Kern`, der sofort fertig ist, `abw_s` 50 400 und `lauf_ms` 5 000, **WHEN** `e_ms` 2 750 ist, **THEN** ist `t_lauf` = t0 + 27 720; **WHEN** `e_ms` 5 000 ist, **THEN** ist `t_lauf` die Zielzeit.
- **AC-6** (Integration, Regel 4; Simulationskern AC-80) **GIVEN** `SZ` mit angemeldetem Abnehmer, **WHEN** der Lauf läuft, **THEN** liegt die Spielzeit des Kerns in jedem Bild höchstens eine Scheibe über `t_lauf`, und Prüfsumme und Zusammenfassungen am Ende gleichen dem Lauf ohne Abnehmer (Simulationskern AC-31).
- **AC-7** (Logic, Regel 5, F2) **GIVEN** ein `Fake-Kern` mit `t_fertig` = t0 + 10 000, **WHEN** der ungekappte Wert darüber liegt, **THEN** steht der Läufer auf `t_fertig`, `e_ms` wächst nicht, und der Hinweis erscheint bei 600 ms, nicht bei 599 ms. **WHEN** die nächste Scheibe fertig ist, **THEN** läuft der Läufer weiter.
- **AC-8** (Logic, F3) **GIVEN** `versatz_s` = 0 und `t0` = 0 (00:00 Weltzeit), **WHEN** `abw_s` 3 599, 86 400, 86 401, 604 800, 604 801, 2 419 200, 2 419 201, 3 456 000 und 8 640 000 ist, **THEN** ist die Zahl der Striche 0, 24, 4, 28, 7, 28, 14, 20 und 25. **GIVEN** `t0` = 21 599 (05:59:59), **WHEN** `abw_s` 86 401 ist, **THEN** sind es 5 Striche; **GIVEN** `t0` = 3 599, **WHEN** `abw_s` 3 599 ist, **THEN** sind es 0. Für eine feste Liste von 1 000 Paaren (`t0`, `abw_s`) mit `abw_s` bis 10^8 ist die Zahl nie größer als 28.
- **AC-9** (Logic, F4) **GIVEN** zwei Ankünfte, die im Streifen 2,6 dp beziehungsweise 4 dp auseinander liegen, **THEN** zeichnet der Streifen 1 beziehungsweise 2 Punkte. **GIVEN** `abw_s` 604 800 beziehungsweise 604 801, **THEN** erscheinen Stichtags-Marken beziehungsweise keine.
- **AC-10** (Logic, F6) **GIVEN** 6 h Abwesenheit, **THEN** meldet das System `zeitraffer_us` 3 500 000; **WHEN** getippt wird, **THEN** meldet es 0.
- **AC-11** (Logic, F7, Edge Cases) **GIVEN** 200 Zusammenfassungen über 10 Tage, **WHEN** der Besuch beginnt, **THEN** hält `logbuch` höchstens 128 Zeilen, alle höchstens 604 800 s alt und die neuesten, das Kennzeichen „verworfen“ ist gesetzt, und die erste Zeile von VERLAUF lautet „Ältere Einträge nicht gehalten“.

**Tippen, Sperren, Ende**

- **AC-12** (Logic, Regel 7) **GIVEN** ein Lauf und der Kern nicht in Live, **WHEN** getippt wird, **THEN** ist der Abnehmer abgemeldet, der Puffer leer, der Zustand Aufholen, die Pille zeigt beide Weltzeiten, und bei Live folgt Einsetzen. **GIVEN** der Kern in Live, **WHEN** getippt wird, **THEN** folgt direkt Einsetzen. **GIVEN** ein Lauf ohne Tipp, in dem der Kern durch einen Rückstand über `live_rueckstand_max_s` von Live nach Nachholen fällt, **WHEN** `t_lauf` die Zielzeit erreicht, **THEN** folgt Aufholen mit abgemeldetem Abnehmer, bei Live Einsetzen, und Kommandos werden danach angenommen (Regel 10).
- **AC-13** (Integration, Regel 18, Determinismus) **GIVEN** `SZ` über 14 h, **WHEN** einmal zugeschaut und einmal bei 30 % getippt wird, **THEN** sind der Abschnitt `logbuch` byte-gleich und die Prüfsumme des Simulationszustands gleich; `logbuch` geht in diese Prüfsumme nicht ein.
- **AC-14** (UI, Regel 8) **GIVEN** ein Lauf, **WHEN** gezogen, gezoomt und auf den Ort der Leiste getippt wird, **THEN** ist die Leiste der Entscheidungs-Oberfläche nicht sichtbar, der Ausschnitt bleibt Übersicht, und „Maßnahme bestätigen“ ist bis Live gesperrt (Brennpunkte und Maßnahmen AC-26).
- **AC-15** (UI, Regel 9) **GIVEN** reduzierte Bewegung, **WHEN** die App nach 14 h geöffnet wird und alle 100 ms ein Screenshot entsteht, **THEN** zeigt kein Bild den Streifen, und das Halbblatt erscheint.
- **AC-16** (Visual, Regeln 6 und 10) **GIVEN** 14 h mit 8 Ankünften, einem Ereignis und einem Stichtag, **WHEN** bei 50 % des Laufs `zr-lauf.png` entsteht, **THEN** ist der Streifen 56 dp breit und zeigt „14 h“ und das Läufer-Etikett, Ankunftspunkte stehen nur über dem Läufer, und die Karte zeigt keine Namen, Marken, Frachtpunkte oder Prognose.
- **AC-17** (Integration, Regeln 10 und 11, Game Feel) **GIVEN** ein bereites Fenster, **WHEN** der Lauf endet, **THEN** zeigen die Playwright-Zeitstempel: Streifen nach 150 ms draußen, Marken danach, Beginn des Halbblatts erst nach dem Ende der Nachweis-Folge, Halbblatt steht höchstens 2 000 ms nach Lauf-Ende; der Screenshot bei 3 000 ms zeigt Kerbe, Eintrag und Knopf (Nachweis AC-71).

**Rückkehr-Ansicht**

- **AC-18** (UI, Regel 12) **GIVEN** der Spielstand aus Nachweis AC-54, **WHEN** die Rückkehr-Ansicht erscheint, **THEN** steht der Kopf „Seit {Zeit}“ mit Unterzeile, unter NACHWEIS steht F1 mit „Nachweis wird gerechnet“ über F2, und VERLAUF ist chronologisch.
- **AC-19** (Logic, Regel 12, Edge Cases) **GIVEN** 20 min Abwesenheit ohne Eintrag, **THEN** erscheint kein Halbblatt, die Meldung „Ende der Rückkehr“ geht direkt nach der Einsetz-Folge hinaus, und das Logbuch zeigt unter „Neu“ die Ruhezeile.
- **AC-20** (Integration, Regel 13) **GIVEN** ein Halbblatt und ein Double der Entscheidungs-Oberfläche, **THEN** lautet der Knopf „Weiter“ unabhängig von der Zahl der Brennpunkte; **WHEN** getippt wird, **THEN** schließt das Halbblatt, und das Double erhält „Ende der Rückkehr“ genau einmal und höchstens 100 ms nach dem Tipp. **WHEN** stattdessen nach unten gewischt wird, **THEN** gilt dasselbe. **THEN** ruft dieses System in keinem Fall eine Oberfläche des Doubles selbst.
- **AC-21** (UI, Regel 14; Auto-Versatz (Karte Regel 7)) **GIVEN** 30 Einträge, **THEN** ist das Halbblatt höchstens 380 dp hoch (bei 844 dp), die Liste scrollt, der Knopf bleibt stehen, Ziehen über 30 % Zusatzhöhe öffnet das Logbuch mit „Neu“, und die Nachweisbahn liegt über der Oberkante.
- **AC-22** (Logic, Regel 15) **GIVEN** eine geschlossene Rückkehr-Ansicht, **WHEN** der Tab für `besuch_pause_s` − 1 Sekunden versteckt wird, **THEN** erscheint kein Halbblatt.

**Logbuch**

- **AC-23** (UI, Regel 16) **GIVEN** Einträge über 5 Tage, **WHEN** „Alle“ geöffnet wird, **THEN** stehen Tagesköpfe und chronologische Zeilen, der neueste Eintrag ist ohne Scrollen sichtbar, und Fenster stehen an ihrem Beginn.
- **AC-24** (UI, Regel 17, Cross-System) **GIVEN** in einer Periode der Lauf aus KI-Reederei AC-48, ein Ereignis mit Ankündigung, Beginn und Ende, ein Stichtag und eine eigene Maßnahme mit Nachweis, **WHEN** das Logbuch geöffnet wird, **THEN** zeigt es genau 1 Abrechnungszeile, 3 Ereigniszeilen, die 2 KI-Zeilen „Südkreuz erschließt Afrika.“ und „Südkreuz eröffnet Santos – Dakar.“, 1 Ergebniskarte, keine Zeile für den Kredit und keine eigene Zeile für die Maßnahme.
- **AC-25** (Logic, Regel 18, Edge Cases) **GIVEN** ein Ereignis, das länger als `nachlauf_s` vorbei ist, **THEN** bleibt seine Zeile im Logbuch. **GIVEN** ein Spielstand ohne Schlüssel `logbuch`, **THEN** ist das Logbuch leer, und die Nachweis-Fenster stehen trotzdem.
- **AC-26** (UI, Regel 19) **WHEN** auf eine Abrechnungszeile getippt wird, **THEN** geschieht nichts; **WHEN** auf eine Ergebniskarte mit Kerbe getippt wird, **THEN** zeigt die Karte die Bahn (Nachweis, Game Feel).
- **AC-27** (UI, Regel 20) **GIVEN** der Spielstand meldet „nicht gesichert“, **THEN** steht über Halbblatt und Logbuch das Hinweisband „Nicht gesichert“ von 17, und im Kopf von Halbblatt und Logbuch steht keine Pille und kein Zinnober (UX-Spec `spielstand.md`, SP-OQ-5, Entscheidung des Nutzers 2026-12-08).

**Edge Cases**

- **AC-28** **GIVEN** der Tab wird im Lauf für `besuch_pause_s` + 1 Sekunden versteckt, **WHEN** er wieder sichtbar wird, **THEN** beginnt ein neuer Lauf mit `t0` = letztes `t_lauf`, `gesehen_bis_s`, `neu_ab_s` und `kasse_neu_ab` stehen auf dem Wert vor dem abgebrochenen Besuch, und Kopf „Seit …“ sowie Block VERLAUF beginnen bei diesem Wert.
- **AC-29** **GIVEN** 3 gleichzeitig aktive Ereignisse, **THEN** zeigt der Streifen die 2 Klammern mit dem frühesten Beginn, und das dritte steht nur in der Liste.
- **AC-30** **GIVEN** ein offenes Halbblatt und ein Fenster, das Bereit wird, **THEN** wechselt die Zeile ohne Animation, und die Folge auf der Karte läuft nach dem Schließen und vor dem Abrechnungsbogen der Entscheidungs-Oberfläche.
- **AC-31** **GIVEN** ein offenes Logbuch, **WHEN** „Öffnen“ kommt, **THEN** schließt es ohne Übergang, und der Lauf beginnt.
- **AC-32** **GIVEN** die Uhr steht vor der Spielzeit, **THEN** gibt es keinen Lauf. **WHEN** im Lauf reduzierte Bewegung eingeschaltet wird, **THEN** endet der Lauf wie bei einem Tipp.

**Querschnitt**

- **AC-33** (UI, Verbote) **GIVEN** eine Welt mit 10 Besuchen, **WHEN** Lauf, Aufholen, Halbblatt und Logbuch aufgenommen werden, **THEN** zeigt kein Bild ein Prozentzeichen, einen Tageszähler, eine Quote oder eine Serie (Test-Messung AC-23).
- **AC-34** (UI, Zugänglichkeit) **GIVEN** ein aktiver Vorleser, **THEN** wird der Lauf-Satz genau einmal angesagt; Leertaste und Escape beenden den Lauf.
- **AC-35** (Performance, **vorläufig: Spike**) **GIVEN** das Referenzgerät im Web-Build und 14 h Abwesenheit, **THEN** dauert kein Bild des Laufs länger als 33 ms.
- **AC-36** (Visual, Abnahme durch den Lead) **GIVEN** `zr-graustufen.png` von Rückkehr-Ansicht und Logbuch, **THEN** sind alle Glyphen ohne Farbe unterscheidbar.
- **AC-37** (Integration, Regel 14, Blocker 1 des Reviews) **GIVEN** ein Halbblatt und ein Double der Entscheidungs-Oberfläche, **WHEN** zum Logbuch hochgezogen und das Logbuch geschlossen wird, **THEN** erhält das Double „Ende der Rückkehr“ genau einmal, beim Schließen und nicht beim Hochziehen. **GIVEN** ein Logbuch über „Logbuch öffnen“, **WHEN** es geschlossen wird, **THEN** erhält das Double nichts. **GIVEN** ein Logbuch mit Merker `aus_rueckkehr`, **WHEN** ein neues „Öffnen“ kommt, **THEN** erhält das Double nichts, und der Lauf beginnt.
- **AC-38** (Logic, Regel 18a, Blocker 3 des Reviews) **GIVEN** `gesehen_bis_s` = G und ein Besuch mit Rückkehr-Ansicht bis Zielzeit Z, **THEN** gilt nach dem Öffnen `neu_ab_s` = G, beim Erscheinen der Rückkehr-Ansicht `gesehen_bis_s` = Z, und nach jedem Sichern in Ruhe ist `gesehen_bis_s` die aktuelle Spielzeit. Bei jedem Setzen von `gesehen_bis_s` ist `kasse_gesehen` die `kasse` von Besitzer 1 in diesem Moment, und nach dem Öffnen gilt `kasse_neu_ab` = `kasse_gesehen` vor dem Öffnen. **GIVEN** ein Lauf, **THEN** ändert sich `gesehen_bis_s` bis zur Rückkehr-Ansicht nicht. **GIVEN** ein Spielstand ohne Abschnitt `logbuch`, **THEN** gilt `gesehen_bis_s` = `neu_ab_s` = `t0`, und `kasse_gesehen` und `kasse_neu_ab` fehlen.
- **AC-39** (Logic, UI Requirements, F3) **GIVEN** `versatz_s` 0, 3 600, 7 200, −18 000 und 19 800, fest vorgegeben, **WHEN** So 22:45 Weltzeit gezeigt wird, **THEN** steht „So 22:45“, „So 23:45“, „Mo 00:45“, „So 17:45“ und „Mo 04:15“; die langen Striche und die Tagesgruppen liegen auf 00:00 Ortszeit; Spielzeit, Stichtage und Prüfsumme sind in allen Fällen gleich.
- **AC-40** (Logic, Regel 18a, Entscheidung des Nutzers 2026-12-24, neuer Einstieg) **GIVEN** eine neue Welt mit Vorlauf 9 750 s, Live um T, einer Ankunft um T und einem Stichtag im Vorlauf, **WHEN** der Spieler nach 14 h zurückkehrt, **THEN** ist `neu_ab_s` nicht kleiner als T, „Neu“ enthält weder diese Ankunft noch diesen Stichtag, und der Saldo des Abrechnungsbogens beginnt bei der Kasse zur Zeit T.

**Abdeckung:** Alle 20 Regeln, Regel 18a (AC-38) und F1 bis F7 haben ein Kriterium; Regel 14 mit dem Logbuch-Weg deckt AC-37; F5 ist abgeleitet und über AC-7 und AC-35 gedeckt, F8 über AC-7 und AC-21. „Gleichmäßig wie ein Schreiber“ ist nicht automatisierbar und eine Spieltest-Frage.

## Open Questions

| # | Frage | Wer | Bis wann |
| ---- | ---- | ---- | ---- |
| 1 | ~~Nachzug Simulationskern: Rechengrenze `t_lauf` (Regel 4) in Regel 24 oder als eigene Regel; `zeitraffer_us` nach F6; Zeile „Eingriffe während des Zeitraffers“ schließen (nein, Regel 8)~~ — erledigt 2026-11-21 (Regel 24, AC-80) | `technical-director` mit `systems-designer`, Freigabe Nutzer | vor dem Code des Zeitraffer-Spikes |
| 2 | ~~Nachzug Karte und Netzdarstellung: Halbblatt-Oberkante dieses Systems für den Auto-Versatz; Meldung „Ende der Einsetz-Folge“ an dieses System~~ — erledigt 2026-11-21 | `ux-designer`, Freigabe Nutzer | vor `/ux-design` |
| 3 | Weitere Nachzüge: ~~Open Questions in Nachweis (14), Wirtschaft und Abrechnung (Stichtag), Ereignisse (klein) (8) und Brennpunkte und Maßnahmen (Planen im Zeitraffer) als beantwortet markieren; Spielstand Regel 6; dieses System in die Dependencies von Brennpunkte und Maßnahmen~~ — erledigt 2026-11-21; Test-Messung erledigt 2026-11-22 | `producer` | nächster Nachzug-Lauf |
| 4 | ~~Grenze zur Entscheidungs-Oberfläche~~ — beantwortet 2026-11-18: Knopf „Weiter“ und Wischen melden „Ende der Rückkehr“, die Folge gehört der Entscheidungs-Oberfläche (deren Regel 18). Offen bleibt nur, deren OQ-7 mit der Freigabe dieses GDD zu schließen | Session GDD Entscheidungs-Oberfläche | Freigabe dieses GDD |
| 5 | Liest der Web-Build die Systemeinstellung „reduzierte Bewegung“ (`prefers-reduced-motion`) auf iPhone und Android zuverlässig? | `godot-specialist` | Zeitraffer-Spike |
| 6 | Sind `lauf_min_s` 1 800, `lauf_voll_s` 43 200 und 5 s am Gerät richtig, auch nach 8 Tagen Test? | Spieltest | Prüfpunkt A |
| 7 | Ist die gestauchte Karte bei Dichte der Stufe 1 lesbar (offener Punkt der Art Bible)? | `art-director` | Zeitraffer-Spike |
| 8 | Bildzeit im Lauf (AC-35) und `wand_pct` auf dem Referenzgerät | `performance-analyst` | Zeitraffer-Spike |
| 9 | Ist der Halt bei sehr langer Abwesenheit zumutbar (100 Tage ≈ 3 min)? Alternative: ab einer Schwelle direkt Aufholen | Spieltest, `ux-designer` | Prüfpunkt A |
| 10 | Mehrere KI-Reedereien (Stufe 1): KI-Zeilen bündeln oder je Reederei? | `ux-designer` | vor Alpha |
