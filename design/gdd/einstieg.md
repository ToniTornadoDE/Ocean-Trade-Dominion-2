# Einstieg

> **Status**: Approved (Re-Review vom 2026-11-20, Rest-Blocker danach behoben, vom Nutzer am 2026-11-20 freigegeben); Nachzug UX-Review 2026-12-09; Nachzug UX-Spec `einstieg.md` 2026-12-10
> **Author**: Nutzer + Claude (`/design-system`)
> **Last Updated**: 2026-12-24 (erstes Ziel „Dichterer Takt“, das zweite Schiff geht in die Fernlinie ein, Zielzeile in der Nahsicht ausgeblendet: Regeln 6, 15 und 16, Formel `ziel_fortschritt`, Edge Cases, AC-33, AC-34, AC-36, AC-37, OQ-10 entschieden; Entscheidung des Nutzers 2026-12-24, neuer Einstieg); zuvor 2026-12-24 (neuer Einstieg: Eröffnungsfahrt statt der Schritte 1 bis 5, danach immer genau ein Ziel; Regeln 4 bis 9, 12, 13 geändert, Regeln 15 bis 17, Formulas und Tuning Knobs neu, AC-30 bis AC-39 neu; Entscheidung des Nutzers 2026-12-24, neuer Einstieg); zuvor 2026-12-23 (neue Regel 14 „Was ist neu“ mit AC-26 bis AC-29; Regeln 2 und 9, Zustand Bereit, Interactions und Edge Cases ergänzt; Entscheidung des Nutzers 2026-12-23); zuvor 2026-12-22 (Regel 7: Das Startschiff fährt in Schritt 3 schon, Entscheidung des Nutzers 2026-12-22); zuvor 2026-12-22 (Visual/Audio: weicher Rand der Abdeckung 6 dp statt 16 dp; Regel 7, Edge Case und AC-17: Schritt 4 ohne Frachtpunkte zeigt den Heimathafen mit neuem Ersatztext, Entscheidung des Nutzers 2026-12-22); zuvor 2026-12-22 (Regel 4 und Zustand „Ohne Speicher“: Teil 1 läuft auch ohne Speicher, Entscheidung des Nutzers 2026-12-22 (EI-UX-OQ-13)); zuvor 2026-12-11 (Nachzug ADR-Ergänzungen vor Accepted, Entscheidungen des Nutzers 2026-12-11: Regel 2, Zeile L10, Auslöser um das zweimal gescheiterte Beanspruchen der Generation erweitert (ADR-0002 §17); Regel 4 Welt-Seed vom Host (ADR-0001 Entscheidung 7)); zuvor 2026-12-10 (UI Requirements, Textkarte: höchstens drei Sätze statt ein bis zwei, Entscheidung des Nutzers 2026-12-10 (EI-UX-OQ-1), Abgleich UX-Review `design/ux/reviews/einstieg-review-log.md`, Befund 7); zuvor am selben Tag (Nachzug UX-Spec `design/ux/einstieg.md`, Entscheidung des Nutzers 2026-12-10: Regel 5 und AC-6 Textkarte in T2-2 über der Knopfzeile des Sheets, sie deckend (EI-UX-OQ-2); Regel 7 ohne Speicher kein Schritt 6 (EI-UX-OQ-7); Regel 10 T2-1 je Art ein ganzer Text, Satz über die Ecke nur bei Engpass (EI-UX-OQ-1), T2-2 „so wirkt“ (EI-UX-OQ-6)); zuvor 2026-12-09 (Nachzug UX-Review `design/ux/spielstand.md`, SP-OQ-1: Regel 4 und AC-2 nennen „Speichern nicht möglich“ als Sheet statt Dialog (SP4)); zuvor 2026-12-08 (Barrierefreiheit verweist auf BF2 A, reduzierte Bewegung auf den Schalter „Darstellung“, BF3 B; zuvor am selben Tag Nachzüge aus den UX-Specs: Barrierefreiheit auf feste Mindestgrößen und 130 % angeglichen (W2), „Speichern nicht möglich“ und Import als Sheet statt Dialog (SP4); Entscheidungen des Nutzers 2026-12-08); zuvor 2026-12-06 (L10: Gründung ohne Speicher, Welt im Arbeitsspeicher, Entscheidung des Nutzers); zuvor 2026-11-23 (Cross-Review D5: eigene Nachweis-Grenze für Investitionen); zuvor 2026-11-22 (Warnungen aus dem Cross-Review: W16, I7, W3); zuvor 2026-11-22 (Status-Zellen „Designed“ auf Approved; zuvor 2026-11-20)
> **Last Verified**: 2026-11-19
> **Implements Pillar**: Säule 2 (Tiefe in einfacher Hand)
> **Creative Director Review (CD-GDD-ALIGN)**: übersprungen — Lean-Modus

## Summary

Einstieg bringt den Spieler bei jedem Start auf den richtigen Bildschirm und führt ihn beim ersten Mal wie ein Lotse ins Spiel: im Safari-Tab zuerst zur Installation als Home-Screen-App, dann zur Gründung der Reederei und in Teil 1 auf die erste Fahrt: Leinen los, Beladen, Fahrt im Zeitraffer, Ankunft mit Erlös. Danach steht immer genau ein nächstes Ziel mit Fortschritt auf dem Hauptbildschirm: dichterer Takt, erster Brennpunkt, erste Fernlinie mit eigenem Schiff. Teil 2 wartet auf den ersten echten Brennpunkt und zeigt, dass vor dem Bestätigen die Prognose steht. (Entscheidung des Nutzers 2026-12-24, neuer Einstieg) Einstieg gibt keine Kommandos; sein Fortschritt liegt im Abschnitt `einstieg` außerhalb der Prüfsumme und zieht beim Umzug in die App mit.

> **Quick reference** — Layer: `Polish` · Priority: `MVP` · Key deps: `Spielstand, Karte und Netzdarstellung, Entscheidungs-Oberfläche, Reederei-Identität, Brennpunkte und Maßnahmen`

## Overview

Einstieg führt den Spieler vom ersten Öffnen bis zum ersten bearbeiteten Brennpunkt und bringt ihn bei jedem späteren Start auf den richtigen Bildschirm. Technisch ist er die Ablaufsteuerung beim Start. Er liest das Ladeergebnis von Spielstand (abschließende Liste in Regel 2) und ob das Spiel im Safari-Tab oder als Home-Screen-App läuft. Danach zeigt er den passenden Bildschirm: im Tab zuerst die Installationsanleitung, bei leerem Speicher das Gründungsblatt von Reederei-Identität, bei einem Fehler die Meldung von Spielstand, sonst die Karte. Nach der Gründung führt er in zwei Teilen. Teil 1 ist die Eröffnung: Der Spieler schickt sein erstes Schiff los und sieht es in Sekunden in Rotterdam ankommen. Diese Fahrt hat die Simulation wirklich gerechnet; die Eröffnung zeigt sie nur. Danach nennt eine Zielkarte immer genau einen nächsten Schritt. (Entscheidung des Nutzers 2026-12-24, neuer Einstieg) Teil 2 wartet, bis die Simulation den ersten echten Brennpunkt meldet, und führt dann durch Brennpunkt, Prognose und Maßnahme. Dafür ruft Einstieg die Abdeckung und den Führungsring der Karte und öffnet Oberflächen der Entscheidungs-Oberfläche. Er gibt keine eigenen Kommandos und ändert die Simulation nicht.

Für den Spieler fühlt es sich an wie ein Lotse an Bord: Einer zeigt, nichts wird abgefragt außer der Gründung, und nach der ersten Fahrt ist immer klar, was als Nächstes lohnt. Ohne Einstieg stünde ein neuer Spieler ohne Erklärung vor einer Seekarte, und im Safari-Tab ginge sein Stand womöglich nach einigen Tagen verloren, weil er den Weg zur Installation nicht kennt.

Mockups: `.playwright-mcp/ei-kontext.png`, `.playwright-mcp/ei-overview.png`, `.playwright-mcp/ei-overview-entwurf.png`. Entscheidungen des Nutzers (2026-11-18): Anleitung zur Installation vor der ersten Gründung im Tab; Einstieg in zwei Teilen, weil die Startwelt anfangs keinen Brennpunkt hat (Liniennetz und Takt AC-87, Brennpunkte und Maßnahmen Formulas). Entscheidungen des Nutzers 2026-12-23 und 2026-12-24: erste Fahrt sofort, danach immer ein nächster Schritt, belebte Karte. Die Belebung der Karte gehört Karte und Netzdarstellung.

## Detailed Design

`game-designer`, `ux-designer`, `ui-programmer`, `art-director` und `technical-artist` nicht konsultiert — Lean-Modus. Vor der Produktion von Hand prüfen. Mockups: `.playwright-mcp/ei-dd-fragen.png`, `.playwright-mcp/ei-dd-screens.png`.

### Core Rules

**Start und Verteilung**

1. **Ladebildschirm.** Beim Öffnen zeigt Einstieg den Ladebildschirm, bis Spielstand eines der Ergebnisse aus Regel 2 meldet, dazu Tab oder App (Spielstand Regel 18). Der Ladebildschirm ist Petrol-Grund mit dem Schriftzug „Ocean Trade Dominion“, ohne Bewegung und ohne Bedienelement. Hinweisbänder von Spielstand dürfen darüber stehen (Entscheidungs-Oberfläche Regel 21).
2. **Verteilung.** Nach dem Ergebnis zeigt Einstieg genau einen Bildschirm. Die Liste ist abschließend (Spielstand, UI Requirements, Meldungen; Simulationskern, UI Requirements); ein anderes Ergebnis gibt es nicht (Review 2026-11-19, Blocker 4). „Neue Welt“ öffnet immer das Gründungsblatt (Identität Regel 2).

| Nr | Ergebnis von Spielstand | Tab oder App | Bildschirm | Zustand |
| ---- | ---- | ---- | ---- | ---- |
| L1 | gültig | beide | Karte; der Besuch beginnt bei Zeitraffer, Rückkehr, Logbuch (16), danach Ruhe der Entscheidungs-Oberfläche (17). Beim ersten Eintritt in Ruhe folgt gegebenenfalls „Was ist neu“ (Regel 14). Einstieg prüft danach Teil 1 (Edge Cases, „`teil1_fertig` false“) und Teil 2 (Regel 9) | Bereit |
| L2 | leer | App | Gründungsblatt von Reederei-Identität, ohne Abbrechen, mit dem Link „Spielstand importieren“ (Identität Regel 2; Edge Cases, Umzug) | Gründung |
| L3 | leer | Tab | Installationsanleitung (Regel 3) | Anleitung |
| L4 | gescheitert: Bitte aktualisieren | beide | Meldebildschirm mit Grund; Export, „Neu laden“, „Neue Welt“ | Meldung |
| L5 | gescheitert: Migration gescheitert | beide | Meldebildschirm mit Grund; Export, „Neu laden“, „Neue Welt“ | Meldung |
| L6 | gescheitert: Beide Spielstandplätze ungültig | beide | Meldebildschirm mit Grund; Rohexport, „Neu laden“, „Neue Welt“ | Meldung |
| L7 | gescheitert: Spieldaten beschädigt | beide | Meldebildschirm mit Grund; Export, „Neu laden“; kein „Neue Welt“, weil die Spieldaten fehlen, nicht der Stand | Meldung |
| L8 | Uhr unplausibel | beide | Uhr-Rückfrage: Datum der Geräteuhr mit „Ja, stimmt“ und „Nein“; die Antwort geht an Spielstand | Meldung |
| L9 | Ungültige Geräteuhr | beide | Uhr-Rückfrage nur mit dem Hinweis, ohne „Ja“ (Simulationskern, UI Requirements) | Meldung |
| L10 | Speichern nicht möglich (IndexedDB fehlt, oder das Beanspruchen der Generation scheitert auch beim zweiten Versuch mit neu geöffneter Datenbank; danach schreibt Spielstand bis zum Neuladen nie, ADR-0002 §17) | beide | Sheet „Speichern nicht möglich“ (UX-Spec `spielstand.md`, SP4, Entscheidung des Nutzers 2026-12-08), danach das Gründungsblatt wie bei „leer“; die gegründete Welt lebt nur im Arbeitsspeicher (Edge Cases) | Gründung, danach Ohne Speicher |
| L12 | gescheitert: Lesen gescheitert (der Speicher antwortet beim Start nicht oder meldet einen Lesefehler) | beide | Meldebildschirm mit dem Grund „Spielstand gerade nicht lesbar.“ und dem Satz „Der Speicher des Geräts antwortet nicht. Dein Spielstand wurde nicht verändert.“; nur „Neu laden“, kein Export (nichts ist lesbar) und kein „Neue Welt“ (der Stand kann heil sein) (Entscheidung des Nutzers 2026-12-22) | Meldung |

   Dasselbe Sheet nach einem Schreibfehler der neuen Welt ist kein Ladeergebnis; ihn regelt Regel 4.

3. **Installationsanleitung** (nur Tab, nur bei „leer“). Ein Sheet „Als App installieren“ mit dem Satz „Dein Spielstand ist nur in der App dauerhaft sicher.“ und drei Schritten für iOS Safari: Teilen-Symbol tippen, „Zum Home-Bildschirm“ wählen, Ocean Trade Dominion vom Home-Bildschirm öffnen. Auf anderen Systemen steht ein allgemeiner Text (Browser-Menü, „Zum Startbildschirm hinzufügen“); geprüft ist nur iOS (Open Questions). Das Sheet hat genau einen Knopf, „Im Browser probieren“ als Umriss-Knopf; er öffnet das Gründungsblatt im Tab. Einen Install-Knopf gibt es nicht, weil iOS keine Install-Aufforderung anbietet (Konzept: NOT SOURCEABLE). Dieselbe Anleitung erreicht der Spieler im Tab später über den Eintrag „In die App umziehen“ im Menü Spielstand; dort steht vor den drei Schritten der Export (Nachzug Spielstand).
4. **Nach der Gründung.** Den Welt-Seed der neuen Welt erzeugt der Host, in Tests kommt er aus der Fixture (Simulationskern Regel 26). Bestätigt Spielstand beide Plätze der neuen Welt und geht der Kern nach Live (Spielstand, Edge Case „neue Welt angelegt“), übernimmt Einstieg nach dem Abgleiten des Blatts (Identität, Game Feel). Danach beginnt Teil 1, bei jeder Gründung, auch wenn `teil1_fertig` schon true ist: Jede neue Welt hat ihre eigene erste Fahrt. (Entscheidung des Nutzers 2026-12-24, neuer Einstieg) Ohne Speicher beginnt Teil 1, sobald der Kern Live ist und das Blatt abgeglitten ist (Entscheidung des Nutzers 2026-12-22).

   **Vorlauf der Gründung** (Entscheidung des Nutzers 2026-12-24, neuer Einstieg). Die neue Welt entsteht zur Spielzeit `t_g` = Gründungszeitpunkt minus `vorlauf_s` (Formulas). Das Startschiff legt bei `t_g` beladen ab und kommt genau zum Gründungszeitpunkt am zweiten Hafen der Startlinie an. `t_g` ist die Gründungszeit im Platzkopf. Der Kern rechnet den Vorlauf nach der Bestätigung beider Plätze und meldet erst danach Live; so lange steht das Bild der Gründung unverändert, ohne Zeichen des Aufholens. Dieses GDD setzt nur voraus, dass bei Live die erste Fahrt gerechnet und die Ladung gelöscht ist; Startzustand, Ladung und Uhr der KI-Reedereien legen Investitionen und Netzstile, Schiffe und Reisen, Simulationskern und KI-Reederei fest. Gebaut werden kann es erst nach den ADR-Nachträgen (Dependencies, Nachzüge N10).

   Scheitert das Schreiben, bleibt Einstieg beim Ladebildschirm mit dem Sheet „Speichern nicht möglich“ (UX-Spec `spielstand.md`, SP4, Entscheidung des Nutzers 2026-12-08) und danach dem Hinweisband; kein Bedienelement öffnet das Blatt bis zum Neuladen (Identität, Zustand Schreiben gescheitert).

**Schritte**

5. **Ein Schritt** ist ein gezeigtes Element mit einer Textkarte. Schritte sind E5, T2-1 und T2-2. Die Szenen E1 bis E4 der Eröffnung nutzen dieselbe Textkarte, aber weder Abdeckung noch Führungsring (Regel 7). Die Zielkarte ist kein Schritt und sperrt nichts (Regel 16). (Entscheidung des Nutzers 2026-12-24, neuer Einstieg) Für ein Element der Karte ruft Einstieg den Zustand „Einstieg“ der Karte mit diesem Element (Abdeckung neutral und höher, Führungsring; Karte, Zustände); die Karte liefert sein Rechteck. Für ein Element der Leiste, des Hinweisbands oder eines Sheets ruft Einstieg „Hervorheben“ bei 17 (Nachzug 17); die Karte bleibt dann im Zustand „Einstieg“ ohne Ring, außer in T2-2: Dort ruft 17 mit dem Sheet den Fokus, und der letzte Ruf gilt (Karte, Zustände; Regel 10). Die Textkarte ist Knochenweiß mit Petrol-Text und liegt immer im Daumenbereich unter `daumen_oben` (17, Formulas): über der Leiste, oder bei offenem Sheet über der Knopfzeile des Sheets, sie deckend, damit die hervorgehobene Prognose-Zeile frei bleibt (UX-Spec `einstieg.md`, EI-UX-OQ-2, Entscheidung des Nutzers 2026-12-10). Sie trägt links „Überspringen“ und rechts „Weiter ›“, im letzten Schritt eines Teils statt „Weiter ›“ das Schlusswort des Teils.

   **Element im Bild.** Steht der Ausschnitt beim Beginn eines Teils in der Nahsicht, ruft Einstieg vor dessen erstem Schritt der Karte „Welt“ (Karte Regel 4: In der Übersicht liegt die ganze Welt in der Kartenfläche, ohne Ziehen). Während eines Schritts verschiebt niemand die Karte (Regel 6), also liegt jedes Element der Karte im Bild. Der Ruf betrifft Teil 2 und Szene E5 (Review 2026-11-19, Blocker 3). Den Ausschnitt der Szenen E1 bis E4 legt Regel 7 fest.
6. **Eingaben.** Solange ein Schritt oder eine Szene der Eröffnung steht, wirken nur die Knöpfe der Textkarte. Tipps auf Karte, Leiste, Band und Sheet sind ohne Wirkung; der Querformat-Hinweis von 17 liegt trotzdem über allem. Einstieg gibt keine Kommandos an den Kern und liest nur Lesesichten. Das gilt auch für die Ziele: „Takt ändern“, „Schiff zuteilen“, „Investieren“ und „Ansehen“ öffnen nur ein Sheet von 17; das Kommando gibt der Spieler dort. (Entscheidung des Nutzers 2026-12-24, neuer Einstieg)

**Teil 1**

7. **Die Eröffnung** (Entscheidung des Nutzers 2026-12-24, neuer Einstieg). Teil 1 hat vier Szenen und im Tab mit Speicher einen Schritt. Sie ersetzt die früheren Schritte 1 bis 5. Texte gehören in die UX-Spezifikation; Werte in geschweiften Klammern kommen aus der genannten Lesesicht.

| Nr | Szene | Bild | Text (Titel / Satz) | Ende |
| ---- | ---- | ---- | ---- | ---- |
| E1 | Bereit | Übersicht; das Startschiff steht am Ort zur Zeit `t_g`, also im Heimathafen | „{Hafen A} wartet auf dich“ / „Deine Reederei {Name} ist gegründet: ein Schiff, eine Linie, {Kasse} in der Kasse.“ | „Leinen los“ |
| E2 | Beladen | Ausschnitt mit beiden Häfen, am Heimathafen geht die Ladung an Bord | „Deine erste Fahrt“ / „{Hafen A} belädt deinen Küstenfrachter.“ | von selbst nach `eroeffnung_beladen_ms`, oder „Überspringen“ |
| E3 | Fahrt | das Schiff fährt die Startlinie, die Kopfzeile zählt die Zeit mit | „Leinen los nach {Hafen B}“ / „In echt dauert das fast drei Stunden. Heute siehst du es im Zeitraffer.“ | von selbst nach `eroeffnung_fahrt_ms`, oder „Überspringen“ |
| E4 | Ankunft | derselbe Ausschnitt, am zweiten Hafen geht die Ladung an Land; danach steht „+ {Erlös}“ als fertiger Betrag am Hafen und in der Kopfzeile | „Angekommen in {Hafen B}“ / „Die Ladung geht an Land und bringt Einnahmen. In die Kasse kommen sie mit der nächsten Abrechnung.“ | „Weiter ›“ |
| E5 | Hinweisband „Probe im Browser“, nur im Tab und nicht ohne Speicher | Schritt nach Regel 5 | „Im Browser bleibt dein Stand womöglich nur einige Tage. Über dieses Band ziehst du in die App um.“ | „Los geht’s“ |

   {Hafen A} und {Hafen B} sind die Häfen der Startlinie, {Name} kommt aus `identitaet_lesen()`. {Kasse} und {Erlös} liest Einstieg genau einmal, im ersten Snapshot nach Live, und hält sie für die Eröffnung fest: `kasse` von Besitzer 1 und als {Erlös} die Summe seiner Hauptbuch-Zeilen der Art Erlös, beide als `rund_div(roh, 100)`. Die Erlöse der laufenden Periode sagen nur, ob dieser Betrag noch offen ist: Sind sie 0, steckt er schon in der Kasse; dann fehlt das „+“ in der Kopfzeile, E4 trägt den Ersatztext, und nur am Hafen steht weiter „+ {Erlös}“. Die Zeiten kommen aus `t_start` und `t_ankunft` des Startschiffs, die Menge aus den abgelieferten TEU von Besitzer 1, nicht aus `ladung_teu`: Dort steht schon die Rückladung. Kein Betrag steht fest im Text oder Code. Mit den Startwerten sind es 100 000 und 6 300 (Formulas).

   **Karte.** Einstieg ruft „Eröffnungsfahrt“ mit Schiff und beiden Häfen, je Bild die gezeigte Zeit, dazu „Umschlag“ mit Hafen, Richtung, Anteil und Menge in TEU, „Erlös zeigen“ und „Ende“ (Karte und Netzdarstellung Regel 21). Die Menge sind die abgelieferten TEU von Besitzer 1 im ersten Snapshot nach Live, mit den Startwerten 120. Im Rückblick ist diese Summe längst weitergewachsen; dort gilt `startladung_teu` aus den Regeldaten (Investitionen und Netzstile Regel 15). Ausschnitt, Kamerafahrt, Kran und Form des Betrags gehören der Karte.

   **Nur Gerechnetes.** Die Eröffnung zeigt die erste Fahrt, die der Vorlauf wirklich gerechnet hat: dasselbe Schiff, dieselben Häfen, dieselbe Ankunft. Der Erlös steht als „+“ neben der Kasse und wird nie zu ihr addiert, bis der Stichtag ihn bucht. Während der Eröffnung läuft die echte Welt weiter; danach zeigt die Karte ihren aktuellen Stand ohne Übergang der Schiffe. Der Lauf von System 16 kommt nicht vor (Zeitraffer Regel 1).

   **Überspringen** in E2 oder E3 springt sofort ins Schlussbild von E4, nie darüber hinaus. So sieht jeder Spieler Ankunft und Erlös, und im Tab folgt E5 immer. E1, E4 und E5 haben kein „Überspringen“.

   **Reduzierte Bewegung.** Es gibt keine Kamerafahrt; der Ausschnitt steht sofort. E2 und E3 sind je ein Standbild (Ladung an Bord; Schiff auf halber Strecke), E4 zeigt sofort das Schlussbild mit „+ {Erlös}“. Nichts läuft von selbst weiter: E2 und E3 tragen zusätzlich „Weiter ›“.

   **Was aus den früheren Schritten wird.** Heimathafen, Startlinie und Küstenfrachter (1 bis 3) zeigt die Fahrt selbst. Frachtpunkte und Leiste (4 und 5) erklärt der Zieltext zu Z2 (Regel 15). Der Satz zu den Taktringen entfällt. Das Hinweisband (6) bleibt als E5, weil es vor Datenverlust warnt.
8. **Ende von Teil 1.** „Weiter ›“ in E4 (App, oder ohne Speicher), „Los geht’s“ in E5 oder ein Abbruch nach den Edge Cases setzt `teil1_fertig` auf true und beendet die Rufe an Karte und 17. Danach ist 17 in Ruhe, und die Zielkarte erscheint (Regel 16). (Entscheidung des Nutzers 2026-12-24, neuer Einstieg)

**Teil 2**

9. **Beginn.** Steht „Was ist neu“ an oder offen (Regel 14), beginnt kein Teil. Teil 2 beginnt, sobald alle Bedingungen gelten: `teil1_fertig` true, `teil2_fertig` false, 17 in Ruhe (kein Sheet, keine Folge, kein Lauf, keine Rückkehr-Ansicht und kein Logbuch von 16; Cross-Review W16), Einstieg in Bereit (also nicht in Teil 1), kein Nachweis in Bereit (Nachweis, Zustände; dessen Folge läuft zuerst), kein Nachweis im Schließen, der Kern in Live, und die Lesesicht von Brennpunkte und Maßnahmen meldet mindestens einen nicht bearbeiteten Brennpunkt mit mindestens einer annehmbaren Maßnahme (Brennpunkte und Maßnahmen Regeln 3 und 11). Einstieg prüft das zu vier Zeitpunkten: bei jedem Eintritt in Ruhe, bei jeder Änderung der Brennpunktliste in Ruhe, am Ende von Teil 1 (Regel 8) und des Rückblicks (Regel 13) und wenn das Schließen eines Nachweises beendet ist (Review 2026-11-19, Blocker 2). Gezeigt wird der erste solche Brennpunkt in der Reihenfolge der Liste (Brennpunkte und Maßnahmen Regel 7).

   **Schließen abwarten.** Nachweis wechselt schon im Auslöser nach Gesehen (Nachweis, Visual/Audio, Folge Schritt 0); danach laufen noch Halten, Schließen und Kerbe auf der Karte. Ein Nachweis gilt deshalb ab dem Wechsel nach Gesehen für `einstieg_nachweis_warten_ms` als „im Schließen“. Der Wert ist die Obergrenze aus Nachweis: Halten 400 ms plus höchstens 1 600 ms ab Schritt 2 für zwei Fenster, also 2 000 ms. Bei reduzierter Bewegung zeigt Nachweis nur das Schlussbild, und die Wartezeit ist 0 ms (Nachweis, Visual/Audio). Einstieg liest `schliessen_halten_ms` und `schliessen_max_ms` (zwei Fenster) aus der Regeldatei von Nachweis (Cross-Review W3); ab dem dritten Fenster zeigt Nachweis nur das Schlussbild, die Wartezeit bleibt daher 2 000 ms und rechnet die Summe; ändert Nachweis sie, folgt die Wartezeit. Dasselbe gilt am Prüfzeitpunkt „Ende von Teil 1“ und für den Beginn von Teil 1 (Edge Cases): Steht dann ein Nachweis in Bereit oder im Schließen, beginnt kein Teil, bevor das Schließen beendet ist (Re-Review 2026-11-20, Restblocker, Option b).
10. **Schritte von Teil 2.**

| Nr | Element | Wer zeigt | Text (vorläufig) |
| ---- | ---- | ---- | ---- |
| T2-1 | Marke des Brennpunkts, Knopf „Ansehen“ statt „Weiter ›“ (Entscheidung des Nutzers 2026-12-24, neuer Einstieg) | Karte | je Art ein ganzer Text mit eigenem Schlüssel `ei_t2_art_<art>` (UX-Spec `einstieg.md`, Tabelle „T2-1 je Art“; EI-UX-OQ-1, Entscheidung des Nutzers 2026-12-10). Engpass: „Dein erster Brennpunkt. Eine Ecke auf der Karte heißt: hier stockt etwas. In {Hafen} ist ein Engpass.“ Die anderen Arten tragen keine Raute; bei ihnen steht statt des Satzes über die Ecke „Hier stockt etwas.“, etwa „Dein erster Brennpunkt. Hier stockt etwas. {Linie} fährt nicht im Takt.“ |
| T2-2 | Prognose-Zeile der ersten Maßnahme im Brennpunkt-Sheet | 17 | „Vor dem Bestätigen steht die Prognose: so wirkt die Maßnahme voraussichtlich. Wähle selbst, oder schließe.“ (UX-Spec `einstieg.md`, EI-UX-OQ-6, Entscheidung des Nutzers 2026-12-10) |

   „Ansehen“ in T2-1 öffnet über 17 das Brennpunkt-Sheet dieses Brennpunkts als Ebene 1 mit Fokus, wie ein Kartentreffer; der Ruf ersetzt einen offenen Stapel (17, Edge Cases). Die Marke darf ihre Signalfarbe tragen, weil der Brennpunkt echt ist (Art Bible, Einstieg). T2-2 trägt „Verstanden“ und kein „Überspringen“. Liefert die Karte für die Marke kein Rechteck, steht T2-1 ohne Ring (Karte im Zustand „Einstieg“ ohne Element), der Text nennt den Ort, und „Ansehen“ öffnet das Sheet trotzdem; T2-2 folgt wie sonst. T2-1 wird nie übersprungen.
11. **Ende von Teil 2.** „Verstanden“ in T2-2 oder „Überspringen“ in T2-1 setzt `teil2_fertig` auf true und beendet die Hervorhebung. Nach „Verstanden“ bleibt das Brennpunkt-Sheet offen, und der Spieler hat volle Kontrolle: Er bestätigt eine Maßnahme oder schließt das Sheet. Einstieg wählt nie eine Maßnahme und bestätigt nie. Mit `teil2_fertig` ist auch Ziel Z2 erfüllt (Regel 15).

**Fortschritt und Wiederholen**

12. **Abschnitt `einstieg`.** Der Fortschritt liegt als eigener Abschnitt im Platz, neben `verwaltung` und `messung`: `teil1_fertig` und `teil2_fertig` (je bool), Version 1. Er gehört nicht zur Prüfsumme des Simulationszustands, wohl aber zur Datenprüfsumme des Platzes (Nachzug Spielstand Regel 6). Einstieg setzt die Werte sofort im Speicher; gesichert werden sie mit dem nächsten Platz (Spielstand Regel 7). Der Abschnitt reist mit Export und Import und wird bei einer neuen Welt in deren ersten Platz übernommen, wie `messung` (Nachzug Spielstand Regel 1). Fehlt er beim Laden, legt Einstieg ihn mit false und false an. Die Ziele aus Regel 15 stehen nicht im Abschnitt; Einstieg leitet sie aus Lesesichten und `teil2_fertig` ab. Der Abschnitt bleibt deshalb bei Version 1. (Entscheidung des Nutzers 2026-12-24, neuer Einstieg)
13. **Wiederholen.** Der Kontor-Eintrag „Einstieg wiederholen“ (Nachzug 17) schließt den Stapel und zeigt die Eröffnung als **Rückblick** (Entscheidung des Nutzers 2026-12-24, neuer Einstieg): E2, E3, E4 und im Tab mit Speicher E5, ohne E1. Die Kopfzeile zeigt „Rückblick“ statt Uhrzeit und Kasse, und E4 zeigt kein „+“, weil der Erlös von damals längst gebucht ist. Die Häfen sind der Heimathafen und der nächstgelegene Hafen seiner Region (Investitionen und Netzstile Regel 15), auch wenn die Startlinie aufgelöst ist. Gilt danach die Bedingung aus Regel 9 ohne die Anforderung `teil2_fertig` false, folgt Teil 2. Wiederholen ändert weder `teil1_fertig` und `teil2_fertig` noch die Ziele.

**Ziele**

15. **Immer genau ein Ziel** (Entscheidung des Nutzers 2026-12-24, neuer Einstieg). Das aktuelle Ziel ist das erste nicht erfüllte aus `ziel_reihenfolge` (Tuning Knobs). Ob ein Ziel erfüllt ist, liest Einstieg bei jedem neuen Snapshot neu; gespeichert wird nichts. Ein später liegendes Ziel kann früher erfüllt sein; es wird dann übersprungen.

| Nr | Ziel | Erfüllt, wenn | Fortschritt |
| ---- | ---- | ---- | ---- |
| Z1 | Dichterer Takt | eine eigene aktive Linie mit mindestens einem zugeteilten Schiff dichter als alle 24 Stunden fährt, also `takt_h · 3600 < takt_stufen_s[start_takt_stufe]` gilt | keiner; der Wechsel kostet nichts |
| Z2 | Erster Brennpunkt, gleich welcher Art (im Entwurf „erster Engpass“) | `teil2_fertig` true ist | keiner; es gibt nichts zu messen |
| Z3 | Erste Fernlinie mit eigenem Schiff | eine eigene aktive Linie mit mindestens einem zugeteilten Schiff Häfen in mindestens zwei Regionen hat | bezahlte Teile und Kasse gegen Region, Linie und Schiff zusammen (Formulas, `ziel_fortschritt`) |

   Vier Segmente zeigen den Gesamtstand: die erste Fahrt und die drei Ziele. Ein Segment ist gefüllt, wenn sein Ziel erfüllt ist; das erste ist nach Teil 1 immer gefüllt.

   **Z1 in Stufen.** Vorgeschlagen wird die nächste dichtere Stufe, 12 statt 24 Stunden; erfüllt ist Z1 auch mit 8 oder 6 Stunden. (a) Eine eigene aktive Linie hat ein Schiff: „Takt ändern“ öffnet das Linien-Panel der Startlinie; gibt es sie nicht mehr oder hat sie kein Schiff, gilt die eigene aktive Linie mit Schiff und der kleinsten `quelle`. Den Takt setzt der Spieler dort selbst. (b) Es gibt keine eigene aktive Linie mehr: Der Text nennt den Preis einer neuen, und „Investieren“ öffnet das Blatt, sobald die Kasse ihn deckt. (c) Es gibt eigene aktive Linien, aber keine hat ein Schiff: Der Text sagt, dass nichts fährt, und „Schiff zuteilen“ öffnet das Linien-Panel der mit der kleinsten `quelle`. Ein dichter Takt ohne Schiff erfüllt Z1 nicht. Der Grund für Z1 ist gemessen: Beim Starttakt wartet das Schiff nach der ersten Rundreise etwa 17,5 Stunden in Hamburg; mit Takt 12 Stunden steht die Kasse nach vier Tagen bei 137 408 bis 159 558 statt bei 105 008 bis 114 833, ohne dass der Spieler etwas bezahlt (echter Kern, Paket A, 2026-12-24).

   **Ehrliche Texte.** Ein Zieltext nennt nur, was die Lesesichten belegen; das gilt besonders für Zeiten. Z1 nennt eine Wartezeit nur, wenn das Schiff der Linie wirklich auf Abfahrt wartet (`t_abfahrt`), sonst die nächste freie Abfahrt ab dem Heimathafen (`frei_ab`), sonst keine Zeit. Er verspricht keinen Betrag. Der Erfüllt-Text nennt den Takt, den der Spieler gewählt hat, und sagt „doppelt so oft“ nur bei 12 Stunden. Braucht die Stufe mehr Schiffe, als die Linie hat (`schiffe_bedarf`, bei 6 Stunden zwei), sagt er das. Preise kommen immer aus den Lesesichten. Offene Erlöse zählen nie zur Kasse; sie stehen getrennt als „offen“.

   **Z2 ohne echten Brennpunkt.** Solange die Brennpunktliste leer ist, sagt die Zielkarte genau das: Gerade hakt es nirgends, und so meldet sich der erste Brennpunkt. Sie zeigt keine Raute, keinen Ort, keine Zeitangabe und keinen Fortschritt. Meldet die Liste einen Brennpunkt und gelten die Bedingungen aus Regel 9, beginnt Teil 2. Meldet sie einen, ohne dass Regel 9 gilt (etwa ohne annehmbare Maßnahme), verweist die Karte mit „Ansehen“ auf die Brennpunktliste von 17. Ein Engpass wird nie vorgetäuscht. Welche Art zuerst kommt, legt der Einstieg nicht fest. In 32 Läufen über 96 Stunden war es immer ein Frachtberg auf der Startlinie, nie ein Engpass am Kai, auch nicht mit zwei Schiffen; er kam beim Starttakt 7:00 bis 34:50 Stunden nach Live. Mit Takt 12 Stunden, also nach Z1, kam er in vier von acht Welten gleich früh (7:00 bis 10:00) und in den anderen vier erst nach 33:50 bis 81:00 Stunden (gemessen am echten Kern, Paket A, 2026-12-24). Das Ziel heißt deshalb „Erster Brennpunkt“, und kein Text nennt eine Zeit. Die Szenen b7 und b8 des Entwurfs (Stau in Rotterdam, „Abfahrten versetzen“, „Zweiter Kai“) werden nicht gebaut; den ersten Brennpunkt erklärt Teil 2 mit seinem Text je Art (Regel 10).

   **Z3 in Stufen.** (a) Nur die Heimatregion ist erschlossen: Ziel ist `ziel_fernhafen` (New York), nötig sind Region, Linie und Schiff, mit den Startwerten 60 000 + 20 000 + 72 000 = 152 000. (b) Eine weitere Region ist erschlossen, aber es gibt keine eigene aktive Linie mit Häfen in zwei Regionen (Fernlinie): Nötig sind noch Linie und Schiff. (c) Die Fernlinie besteht, hat kein Schiff, und kein Schiff ist frei: Nötig ist das Schiff. (d) Die Fernlinie hat kein Schiff, aber eines ist frei: Der Text verlangt nur die Zuteilung, und „Schiff zuteilen“ öffnet das Linien-Panel der Fernlinie. Ein freies Schiff ist ein eigenes Schiff ohne Linie, das nicht ausscheidet; es zählt in jeder Stufe als bezahlt. Verschiebt der Spieler stattdessen ein Schiff von einer anderen Linie, ist Z3 ebenso erfüllt. „Investieren“ steht nur da, wenn die Kasse den nächsten Kauf deckt: Region, dann Linie, dann Schiff. In Stufe (a) zeichnet die Karte eine gestrichelte Vorschau vom Heimathafen zum Ziel.

   **Das zweite Schiff** ist kein eigenes Ziel mehr und geht in Z3 auf. Auf der Startlinie bringt es nichts: `schiffe_bedarf` ist dort auf den Stufen 24, 12 und 8 Stunden 1, und eine zweite Linie in der Heimatregion lehnt der Kern ab (`linie_doppelt`).
16. **Zielkarte und Zielzeile** (Entscheidung des Nutzers 2026-12-24, neuer Einstieg). Die Zielkarte steht in Ruhe über der Leiste und sperrt nichts: Karte, Leiste und Band bleiben bedienbar. Sie hat zwei Formen.
   - **Karte:** Titel, vier Segmente, höchstens drei Sätze, nur bei Z3 ein Balken, bis zu zwei Knöpfe. Sie erscheint nach Teil 1, wenn im laufenden Besuch ein neues Ziel beginnt, und nach einem Tipp auf die Zielzeile. „Später“ oder „Zur Karte“ klappt sie zur Zielzeile ein.
   - **Zielzeile:** eine Zeile mit dem Kurznamen des Ziels und dem Stand. Jeder spätere Besuch beginnt mit ihr. Ein Tipp öffnet die Karte. In der Nahsicht ist sie ausgeblendet, damit sie keinen Hafen verdeckt; in der Übersicht steht sie wieder da. Eine offene Zielkarte bleibt auch in der Nahsicht stehen, bis der Spieler sie einklappt.

   Wird ein Ziel im laufenden Besuch erfüllt, zeigt die Karte zuerst einmal den Erfüllt-Text dieses Ziels mit „Weiter ›“, danach das nächste Ziel. Bei Z2 entfällt er, weil Teil 2 selbst der Abschluss ist. Sind alle Ziele erfüllt, zeigt sie im selben Besuch einmal den Schlusstext; danach erscheint weder Karte noch Zeile. Während Sheet, Lauf, Rückkehr, Folge, Szene, Schritt oder „Was ist neu“ steht, ist beides ausgeblendet. Ein Ziel hält keine Folge eines anderen Systems auf und zählt nicht als „Einstieg offen“.
17. **Ohne Speicher** (Entscheidung des Nutzers 2026-12-24, neuer Einstieg). Die Eröffnung läuft wie sonst, ohne E5. Danach gibt es keine Ziele, weil der Kern jedes Spielerkommando mit `nicht_gesichert` ablehnt. Statt des Ziels sagt die Karte, dass hier nichts gekauft oder geändert werden kann und wie der Spieler richtig beginnt. Sie zeigt keine Segmente, keinen Balken und keinen Kaufknopf und lässt sich zur Zielzeile einklappen. Teil 2 beginnt hier nie, weil keine Maßnahme annehmbar ist.

**Nach einem Update**

14. **Was ist neu** (Entscheidung des Nutzers 2026-12-23). Beim ersten Eintritt in Ruhe nach L1 zeigt Einstieg über 17 das Sheet „Was ist neu“, wenn die Version des Spiels höher ist als die im Geräte-Speicher gemerkte. Fehlt der Wert, zeigt es nur die aktuelle Version, sonst alle seitdem erschienenen, neueste oben. Die Version wird beim Öffnen gemerkt; gelingt das nicht, öffnet das Sheet nicht von selbst. Bei „leer“ (L2, L3) und bei `teil1_fertig` false merkt Einstieg die Version ohne Sheet; das prüft er, bevor er `teil1_fertig` nach dem Laden setzt (Edge Cases). Bei L4 bis L10 und L12 geschieht nichts. Version und Text stehen zusammen in `assets/data/darstellung/neuigkeiten.json`; der oberste Eintrag ist die aktuelle Version. Versionen werden als Zahlen verglichen (0.10.0 ist neuer als 0.9.0). Der gemerkte Wert gehört nicht zum Spielstand und nicht zum Export (17 Regel 24). Das Sheet sendet kein Kommando, und das Spiel läuft weiter.

### States and Transitions

| Zustand | Was zu sehen ist | Übergang |
| ---- | ---- | ---- |
| Laden | Ladebildschirm (Regel 1) | → Verteilung nach dem Ergebnis von Spielstand (Regel 2): L1 → Bereit; L2 → Gründung; L3 → Anleitung; L4 bis L9 und L12 → Meldung; L10 → Gründung nach dem Sheet „Speichern nicht möglich“ |
| Anleitung | Installationsanleitung, nur Tab und leer | → Gründung mit „Im Browser probieren“ |
| Gründung | Gründungsblatt von 18 | → Wartet auf Live nach „Reederei gründen“ und Bestätigung; → vorheriger Zustand bei Abbrechen (nur wenn es eine Welt oder eine Meldung gab) |
| Meldung | Meldebildschirm oder Uhr-Rückfrage (Regel 2) | → Laden nach Neuladen oder Antwort; → Gründung über „Neue Welt“ |
| Wartet auf Live | Blatt gleitet ab, Karte | → Teil 1, bei jeder Gründung (Regel 4). Schreibfehler → Ohne Speicher |
| Ohne Speicher | Nach L10: Karte mit Hinweisband „Speichern nicht möglich“; der Kern läuft weiter, jedes Spielerkommando wird mit `nicht_gesichert` abgelehnt (Spielstand, Edge Case „IndexedDB nicht verfügbar“, AC-34). Nach einem Schreibfehler der neuen Welt (Regel 4): Ladebildschirm mit Hinweisband, ohne Welt. Der Zustand heißt so, weil Spielstand einen eigenen Zustand „Gesperrt“ hat | Nach L10 → Teil 1 (Regel 4), danach zurück nach Ohne Speicher mit der Ersatzkarte aus Regel 17 (Entscheidungen des Nutzers 2026-12-22 und 2026-12-24); → Laden nur durch Neuladen |
| Teil 1 | Szenen E1 bis E4, im Tab mit Speicher Schritt E5; als Rückblick ohne E1 (Regel 13) | → Bereit nach „Weiter ›“ in E4 oder „Los geht’s“ in E5; danach sofort Prüfung von Regel 9. „Überspringen“ führt nur nach E4 |
| Bereit | Karte gehört 16 und 17; in Ruhe steht Zielkarte oder Zielzeile (Regel 16); Einstieg prüft die Bedingung von Teil 2 | → „Was ist neu“ beim ersten Eintritt in Ruhe (Regel 14), danach zurück nach Bereit; → Schritt E5 allein beim Eintritt in Ruhe, wenn `teil1_fertig` false ist und das Spiel im Tab läuft (Edge Cases); → Teil 1 als Rückblick über „Einstieg wiederholen“; → Teil 2 zu den vier Prüfzeitpunkten aus Regel 9; → Gründung über „Neue Welt“ im Menü Spielstand (Identität Regel 2) |
| Teil 2 | T2-1, T2-2 | → Bereit nach „Verstanden“ oder „Überspringen“ |

„Einstieg offen“ heißt für andere Systeme (Nachweis, Karte): Einstieg ist in Teil 1 (auch als Rückblick) oder Teil 2. Zielkarte und Zielzeile zählen nicht dazu.

### Interactions with Other Systems

| System | Richtung | Was fließt | Besitzer der Schnittstelle |
| ---- | ---- | ---- | ---- |
| Spielstand (8) | liest, gibt | liest Ladeergebnis, Grund, Tab oder App, Meldungen; gibt „neue Welt“, Import-Auftrag aus der Meldung, Antwort auf die Uhr-Rückfrage; Abschnitt `einstieg` zum Sichern | Spielstand (Ladezustand), Einstieg (Abschnitt) |
| Reederei-Identität (18) | ruft, liest | öffnet das Gründungsblatt in den drei Fällen von Identität Regel 2; liest Name und Heimathafen | Identität (Blatt), Einstieg (Ablauf) |
| Karte und Netzdarstellung (15) | ruft, erhält | Ruf „Einstieg“ mit Element (Hafen, Linie, Rumpf, Frachtpunkte eines Hafens, Brennpunkt-Marke) oder ohne Element; Ende des Rufs; Karte liefert das Rechteck; Ruf „Welt“ vor dem ersten Schritt eines Teils, wenn der Ausschnitt in der Nahsicht steht (Regel 5); Rechtecke auch für Rumpf und Frachtpunkte (N9). Neu: Rufe der Eröffnungsfahrt nach Karte Regel 21 (Beginn, gezeigte Zeit, Umschlag mit Menge in TEU, Erlös, Ende); Ruf „Vorschau“ mit zwei Häfen für Z3 (N11) | Karte |
| Entscheidungs-Oberfläche (17) | ruft | „Hervorheben“ für Leiste, Hinweisband, Prognose-Zeile im Brennpunkt-Sheet; Brennpunkt-Sheet öffnen (ersetzt den Stapel); liest den Zustand Ruhe; Kontor-Eintrag „Einstieg wiederholen“; Sheet „Was ist neu“ öffnen, gemerkte Version lesen und schreiben (Regel 14); Investieren-Blatt, Linien-Panel und Brennpunktliste öffnen, Zielkarte und Zielzeile in Ruhe über der Leiste (Regel 16, N12) | 17 (Nachzug) |
| Zeitraffer, Rückkehr, Logbuch (16) | liest | Lauf und Rückkehr-Ansicht laufen; Teil 2 wartet darauf | 16 |
| Brennpunkte und Maßnahmen (9) | liest | Brennpunktliste, bearbeitet, annehmbare Maßnahmen, Art und Ort | Brennpunkte |
| Prognose (10) | indirekt | Prognose-Zeile über 17; Einstieg liest keine Prognose | Prognose |
| Liniennetz und Takt, Schiffe und Reisen, Wirtschaft und Abrechnung | liest | Startlinie, Startschiff, Schiffe ohne Linie, Linien mit Häfen, Takt (`takt_h`), nächster freier Abfahrt (`frei_ab`), `schiffe_bedarf` und zugeteilten Schiffen, voraussichtliche Abfahrt des Schiffs (`t_abfahrt`), Kasse, Hauptbuch-Zeilen der Art Erlös und Erlöse der laufenden Periode | jeweils das Fachsystem |
| Investitionen und Netzstile (12) | liest | Startzustand (Regel 15) mit Vorlauf, erschlossene Regionen, `linie_preis`, `region_preis(n)`, `start_takt_stufe`; Preis des Küstenfrachters aus den Weltdaten | Investitionen |
| Nachweis (11) | liest, wird gelesen | Einstieg liest den Zustand jedes Nachweises (Bereit oder Gesehen) für Regel 9; Nachweis liest „Einstieg offen“ und hält seine Folge an | Nachweis (Zustand), Einstieg („Einstieg offen“) |
| Test-Messung | keine | Einstieg schreibt nichts in `messung`; Besuchsbeginn kommt von Spielstand | – |

## Formulas

Alle Formeln sind Anzeige. Sie ändern weder Zustand noch Prüfsumme und nutzen `rund_div` aus dem Simulationskern. (Entscheidung des Nutzers 2026-12-24, neuer Einstieg)

### vorlauf_s

`vorlauf_s = reise_s(Startlinie, Küstenfrachter)`; `t_g = t_gruendung − vorlauf_s`

| Variable | Type | Range | Source | Description |
| ---- | ---- | ---- | ---- | ---- |
| reise_s | int | 720 bis 1 200 000 | Schiffe und Reisen, Formulas | Dauer der Etappe der Startlinie |
| t_gruendung | int | 0 bis 2^33 − 1 | Simulationskern, `jetzt_s()` bei der Gründung | Gründungszeitpunkt |

**Output Range:** mit den Weltdaten des MVP genau 9 750 s (65 sm, 2 h 42 min). Der Wert ist abgeleitet und kein eigener Tuning Knob; sonst käme das Schiff nicht zum Gründungszeitpunkt an.
**Example:** Gründung Do 01:20:00 ergibt `t_g` Mi 22:37:30.

### eroeffnung_zeit

`t_bild = t_g + rund_div(vorlauf_s · min(ms, eroeffnung_fahrt_ms), eroeffnung_fahrt_ms)`; der Anteil der Fahrt ist `min(ms, eroeffnung_fahrt_ms) / eroeffnung_fahrt_ms`

`ms` ist die sichtbare Zeit seit Beginn von E3 (0 bis `eroeffnung_fahrt_ms`). In E2 steht die Uhr auf `t_g`, in E4 auf `t_g + vorlauf_s`.
**Example:** 4 500 ms von 9 000 ergeben den Anteil 0,5 und `t_g` + 4 875 s, also Mi 23:58.

### Erlös der ersten Fahrt (Rechenbeispiel)

Den Erlös rechnet Wirtschaft und Abrechnung; Einstieg liest ihn nur. Mit 120 TEU über 65 sm: 120 · (20,00 + 0,50 · 65) = 6 300 Geld. Er entsteht bei der Ankunft, weil Schiffe und Reisen zu Beginn der Liegezeit löscht (dort Regel 10).

### ziel_fortschritt

`summe = preis_region + preis_linie + preis_schiff`; `ziel_fortschritt_pm = rund_div(1000 · (bezahlt + min(max(kasse, 0), summe − bezahlt)), summe)`

Die Formel gilt nur für Z3; Z1 und Z2 haben keinen Fortschritt.

| Variable | Type | Range | Source | Description |
| ---- | ---- | ---- | ---- | ---- |
| preis_region | int | 1 bis 10^13 | Investitionen und Netzstile, `region_preis(1)`, der Preis der ersten zugekauften Region | Rohzahl; Startwert 60 000 Geld |
| preis_linie | int | 1 bis 10^12 | Investitionen und Netzstile, `linie_preis` | Rohzahl; Startwert 20 000 Geld |
| preis_schiff | int | 1 bis 10^13 | Weltdaten, `kaufpreis` des Küstenfrachters, der günstigsten Klasse | Rohzahl; Startwert 72 000 Geld |
| bezahlt | int | 0 bis `summe` | Summe aus `preis_region`, wenn eine weitere Region erschlossen ist, `preis_linie`, wenn eine Fernlinie besteht, und `preis_schiff`, wenn ein eigenes Schiff frei ist | schon gekaufte Teile |
| kasse | int | −10^15 bis 10^15 | Wirtschaft und Abrechnung, Lesesicht | ohne offene Erlöse |

**Output Range:** 0 bis 1000. In Stufe (d) ist der Balken voll. Kein Kauf eines der drei Teile zum genannten Preis senkt ihn; kauft der Spieler etwas anderes oder teilt er das freie Schiff einer anderen Linie zu, darf er sinken.
**Example:** 106 300 in der Kasse von 152 000 ergeben 699. Nach dem Kauf der Region bleiben 46 300, und (60 000 + 46 300) / 152 000 ergibt wieder 699. Mit einem freien Schiff und 38 000 in der Kasse ergibt (72 000 + 38 000) / 152 000 den Wert 724.

## Edge Cases

Mockups: `.playwright-mcp/ei-edge-import.png`, `.playwright-mcp/ei-edge-text.png`.

**Start und Umzug**

- **If die App zum ersten Mal startet und der Spieler seinen Stand aus dem Tab mitbringen will** (Speicher leer, Tab und App getrennt): Das Gründungsblatt trägt bei leerem Speicher, in App und Tab, unter „Reederei gründen“ den Link „Spielstand importieren“. Er öffnet den Import-Sheet von Spielstand (Regel 16); gelingt der Import, lädt das Spiel neu, und die Verteilung zeigt die Karte (Entscheidung des Nutzers, 2026-11-19; Nachzug Reederei-Identität Regel 2). Bricht der Spieler den Import ab, steht wieder das Blatt.
- **If Safari den Speicher des Tabs gelöscht hat**: Spielstand meldet „leer“ (Spielstand, Edge Cases), und Einstieg zeigt wieder die Installationsanleitung. Einen Hinweis auf den Verlust gibt es nicht, weil sich die Löschung nicht von einem ersten Start unterscheiden lässt.
- **If IndexedDB fehlt** (privates Fenster, blockierter Speicher): Spielstand meldet „Speichern nicht möglich“ (Regel 2, L10). Einstieg zeigt das Sheet (UX-Spec `spielstand.md`, SP4, Entscheidung des Nutzers 2026-12-08) und danach das Gründungsblatt wie bei „leer“ (Entscheidung des Nutzers, 2026-12-06). Nach „Reederei gründen“ lebt die Welt nur im Arbeitsspeicher: Spielstand schreibt keine Plätze, der Kern läuft weiter und lehnt jedes Spielerkommando mit `nicht_gesichert` ab, und das Hinweisband bleibt bis zum Neuladen stehen (Zustand „Ohne Speicher“ mit Karte; Spielstand AC-34). Regel 4 („Scheitert das Schreiben“) gilt hier nicht, weil kein Schreiben versucht wird.
- **If ein gültiger Stand mit `teil1_fertig` false lädt** (Eröffnung durch Schließen oder Neuladen abgebrochen, oder Stand ohne Abschnitt `einstieg`): Die Eröffnung läuft nicht nach, weil die Welt weitergelaufen ist und der Erlös gebucht sein kann. Beim ersten Eintritt in Ruhe steht im Tab mit Speicher nur Schritt E5; danach, in der App sofort, setzt Einstieg `teil1_fertig` auf true und zeigt das aktuelle Ziel. Die Fahrt bleibt über „Einstieg wiederholen“ erreichbar. (Entscheidung des Nutzers 2026-12-24, neuer Einstieg)
- **If ein bestehender Stand aus der Zeit vor dem neuen Einstieg lädt**: Mit `teil1_fertig` true kommt keine Eröffnung. Die Ziele gelten nach dem Stand der Welt: Wer schon eine Linie dichter als alle 24 Stunden fährt, sieht Z1 nie; wer alles erfüllt hat, sieht weder Zielkarte noch Zielzeile. Bestehende Welten werden nicht zurückdatiert. (Entscheidung des Nutzers 2026-12-24, neuer Einstieg)

**Unterbrechungen**

- **If der Tab während einer Szene E1 bis E4 versteckt wird** (Entscheidung des Nutzers 2026-12-24, neuer Einstieg): Kehrt der Spieler zurück, ohne dass der Kern „Öffnen“ meldet, steht in E1 weiter E1, sonst das Schlussbild von E4 (Karte Regel 21). Meldet der Kern „Öffnen“, endet die Eröffnung, und der Besuch läuft wie jeder andere (Zeitraffer Regel 1). In der App und ohne Speicher wird `teil1_fertig` true. Im Tab mit Speicher bleibt es false, bis E5 beim Eintritt in Ruhe beendet ist, wie nach dem Laden.
- **If der Tab während eines Schritts versteckt wird und der Spieler zurückkehrt**: Beginnt 16 einen Lauf oder zeigt die Rückkehr-Ansicht, endet der Schritt ohne Änderung von `teil1_fertig` und `teil2_fertig`. E5 und Teil 2 beginnen beim nächsten Eintritt in Ruhe neu (Teil 2 nur, wenn die Bedingung aus Regel 9 noch gilt). Beginnt kein Lauf, steht derselbe Schritt weiter.
- **If in den Vorlauf ein Stichtag fällt** (bei 9 750 s von 43 200 s in etwa 23 % der Gründungen) (Entscheidung des Nutzers 2026-12-24, neuer Einstieg): Die Kasse enthält dann schon anteilige Betriebskosten und liegt unter dem Startkapital, mit den Startwerten um höchstens 903 (gemessen am echten Kern, Paket A, 2026-12-24). Die Eröffnung zeigt den gelesenen Wert.
- **If die Ankunft genau in die Sekunde eines Stichtags fällt** (Entscheidung des Nutzers 2026-12-24, neuer Einstieg): Der Erlös ist schon gebucht, die laufende Periode hat keinen. Die Kopfzeile von E4 zeigt kein „+“, und der Text sagt, dass die Einnahmen schon in der Kasse sind.
- **If der erste Snapshot nach Live keine abgeschlossene erste Fahrt zeigt** (Programmfehler oder Welt ohne Vorlauf) (Entscheidung des Nutzers 2026-12-24, neuer Einstieg): Die Eröffnung entfällt, `teil1_fertig` wird true, der Fehler steht im Protokoll, und das aktuelle Ziel erscheint. Einstieg erfindet keine Fahrt.
- **If der Kern während einer Szene oder eines Schritts Live verlässt**: Bei Nachholen bleibt der Schritt stehen; in T2-2 zeigt 17 „Netz holt auf“ am Primärknopf (17, Zustand Gesperrt). Bei Laden mit Uhr-Rückfrage endet der Schritt, und Einstieg zeigt die Rückfrage (Zustand Meldung); die Werte bleiben unverändert.
- **If ein anderer Tab die Generation beansprucht** („woanders geöffnet“): Die Sperre von Spielstand liegt über allem, der Schritt endet, die Werte bleiben unverändert.
- **If das Gerät während eines Schritts quer gehalten wird**: Der Querformat-Hinweis von 17 liegt über allem; im Hochformat steht derselbe Schritt wieder.
- **If der Spieler das Spiel während Teil 1 schließt**: Es gilt „If ein gültiger Stand mit `teil1_fertig` false lädt“.

**Elemente**

- **If die Karte für einen Hafen der Eröffnung kein Rechteck liefert**: Die Szene läuft in der Übersicht; Text und Knöpfe bleiben. Für T2-1 gilt Regel 10: kein Überspringen, Sheet öffnet trotzdem.
- **If der Brennpunkt aus T2-1 vor „Ansehen“ verschwindet**: Der Schritt endet ohne `teil2_fertig`; Einstieg prüft Regel 9 neu und zeigt, falls vorhanden, den nächsten passenden Brennpunkt ab T2-1.
- **If der Brennpunkt nach dem Öffnen des Sheets verschwindet oder seine Maßnahme nicht mehr annehmbar ist**: Das regelt 17 am Sheet. T2-2 bleibt stehen, bis „Verstanden“ getippt ist.
- **If die Prognose der ersten Maßnahme in T2-2 noch rechnet**: 17 hebt die Zeile im Zustand des Laufs hervor; der Text bleibt gleich.
- **If im Fenster schon `eingriffe_nachweis_max` Maßnahmen liegen**: Das Sheet zeigt „Ohne eigenen Nachweis“ (Brennpunkte und Maßnahmen Regel 4). Teil 2 läuft unverändert.

**Gleichzeitigkeit**

- **If die Bedingung von Teil 2 gilt, während ein Nachweis in Bereit auf die freie Karte wartet**: Erst läuft die Folge des Nachweises (Nachweis, Zustände), danach beginnt Teil 2, sobald das Schließen beendet ist, also `einstieg_nachweis_warten_ms` nach dem Wechsel nach Gesehen (Regel 9). So sieht der Spieler kein Ergebnis, das hinter einer Abdeckung wartet.
- **If während Teil 1 ein Brennpunkt entsteht**: Teil 1 läuft zu Ende; Teil 2 beginnt am Ende von Teil 1, ohne auf eine weitere Änderung der Liste zu warten (Regel 9).
- **If „Einstieg wiederholen“ gewählt wird und kein passender Brennpunkt besteht**: Nur der Rückblick läuft; danach Ruhe.
- **If eine neue Welt angelegt wird, während beide Teile fertig sind**: Die Eröffnung läuft (Regel 4), Teil 2 nicht; die Werte reisen mit in den ersten Platz (Regel 12). Z2 gilt als erfüllt, weil der Spieler Brennpunkte schon kennt; Z1 und Z3 beginnen neu. (Entscheidung des Nutzers 2026-12-24, neuer Einstieg)

**Ziele** (Entscheidung des Nutzers 2026-12-24, neuer Einstieg)

- **If die Kasse im Dispo ist**: Der Balken steht auf 0, und der fehlende Betrag ist Preis minus Kasse, also mehr als der Preis.
- **If der Spieler die einzige Fernlinie auflöst, ihr alle Schiffe nimmt oder keine eigene Linie mit Schiff mehr dichter als alle 24 Stunden fährt**: Z3 beziehungsweise Z1 ist wieder offen; beim nächsten Eintritt in Ruhe steht die Zielzeile, nicht die Karte.
- **If ein Ziel erfüllt wird, während ein Sheet offen ist** (der Regelfall beim Kauf): Der Erfüllt-Text erscheint erst in Ruhe, nach Folge und Schließen eines Nachweises.
- **If zwei Ziele im selben Besuch erfüllt werden, bevor Ruhe eintritt**: Nur der Erfüllt-Text des zuletzt erfüllten Ziels erscheint.
- **If das Spiel nach dem Schreiben der neuen Welt, aber vor der Sicherung am Ende des Vorlaufs schließt** (Entscheidung des Nutzers 2026-12-24, neuer Einstieg): Der nächste Start holt ab `t_g` nach (Spielstand, Edge Cases). Lauf und Rückkehr-Ansicht von 16 entfallen, weil die Welt noch nie Live war (Zeitraffer Regel 1); danach gilt der Fall „gültiger Stand mit `teil1_fertig` false“.
- **If das Spiel zwischen Erfüllung und Erfüllt-Text geschlossen wird**: Der Text entfällt; der nächste Besuch beginnt mit der Zielzeile des nächsten Ziels.
- **If ein Kauf nicht möglich ist, obwohl die Kasse reicht** (etwa Kern in Nachholen): Das Sheet von 17 nennt den Grund; die Zielkarte wiederholt ihn nicht.
- **If der Spieler zuerst eine andere Region als die von `ziel_fernhafen` erschließt**: Z3 steht in Stufe (b) und nennt keinen Zielhafen mehr; die Vorschau entfällt.

**Speichern**

- **If der Platz mit den neuen Werten nicht geschrieben wird** (Speicher voll, „nicht gesichert“): Die Werte gelten im Speicher des Tabs weiter. Lädt das Spiel später einen älteren Platz, läuft der betroffene Teil noch einmal. Das ist hinnehmbar, weil nichts in der Simulation davon abhängt.

**Was ist neu** (Regel 14, Entscheidung des Nutzers 2026-12-23)

- **If die gemerkte Version höher ist als die des Spiels** (Auslieferung zurückgenommen): Das Sheet erscheint nicht, und der gemerkte Wert bleibt.
- **If die App geschlossen wird, bevor 17 in Ruhe ist**: Nichts ist gemerkt; das Sheet kommt beim nächsten Start.
- **If die App aus dem Hintergrund zurückkommt**: Das ist kein neuer Start; das Sheet erscheint nicht.
- **If ein zweiter Tab offen ist**: Einstieg liest den gemerkten Wert direkt vor dem Zeigen neu; wer zuerst öffnet, merkt. Der gesperrte Tab zeigt nichts.
- **If der Spieler Tab und App benutzt**: Beide haben getrennten Geräte-Speicher; jeder zeigt das Sheet einmal.
- **If importiert oder eine neue Welt angelegt wird**: Der gemerkte Wert bleibt.
- **If `neuigkeiten.json` ungültig ist**: Kein Sheet und kein Kontor-Eintrag; der Fehler steht im Protokoll, und das Spiel startet normal.

**Textgröße** (Nutzerentscheidung 2026-12-14)

- **If die Textgröße des Systems nicht lesbar ist und der Spieler beim ersten Start noch nichts eingestellt hat**: Ladebildschirm, Anleitung, Gründungsblatt und Eröffnung laufen mit 100 %, weil das Kontor erst nach der Gründung erreichbar ist. Stellt der Spieler danach in „Darstellung“ eine größere Stufe ein, gilt sie sofort auch für eine stehende Textkarte und für „Einstieg wiederholen“. Die Stufe liegt im Geräte-Speicher, nicht im Abschnitt `einstieg`; Export, Import und „Neue Welt“ ändern sie nicht.
- **If der Text einer Textkarte bei 200 % nicht in die Karte passt**: Die Karte wächst bis knapp unter `daumen_oben`, der Text scrollt in ihr, und „Überspringen“ und „Weiter ›“ bleiben unter `daumen_oben` sichtbar.

## Dependencies

Mockup: `.playwright-mcp/ei-deps.png`.

**Einstieg hängt ab von**

| System | Art | Schnittstelle | Status |
| ---- | ---- | ---- | ---- |
| Spielstand (8) | hart | Ladeergebnis „leer“, „gültig“, „gescheitert“ mit Grund; Tab oder App; Meldungen und Aktionen; Import-Sheet; Abschnitt `einstieg` im Platz | Approved; nennt Einstieg (hart für ihn, Approved; N1) |
| Karte und Netzdarstellung (15) | hart | Zustand „Einstieg“ mit Element oder ohne, Ende des Rufs, Element-Rechteck | Approved; nennt Einstieg; OQ-3 für 19 beantwortet (N4); Rechtecke und Freistellung für Rumpf und Frachtpunkte (N9) |
| Entscheidungs-Oberfläche (17) | hart | Ruhe als Zustand, „Hervorheben“, Brennpunkt-Sheet öffnen (ersetzt den Stapel), Kontor-Eintrag „Einstieg wiederholen“, Querformat-Hinweis | Approved (8a00447); nennt Einstieg; OQ-8 beantwortet (N3) |
| Reederei-Identität (18) | hart | Gründungsblatt in den drei Fällen aus Regel 2, Link „Spielstand importieren“, Lesesicht `identitaet_lesen()` | Approved; nennt Einstieg |
| Brennpunkte und Maßnahmen (9) | hart für Teil 2 | Liste, Reihenfolge, bearbeitet, annehmbare Maßnahme, Art und Ort | Approved; nennt Einstieg (hart für Teil 2, Approved; N5) |
| Zeitraffer, Rückkehr, Logbuch (16) | weich | Lauf und Rückkehr-Ansicht laufen; Teil 1 und Teil 2 warten | Approved; nennt Einstieg (weich; N7) |
| Liniennetz und Takt (3), Schiffe und Reisen (5), Wirtschaft und Abrechnung (7) | weich | Startlinie, Startschiff, Flotte, Linien, Kasse und Erlöse der laufenden Periode für Eröffnung und Ziele | Approved; alle drei nennen Einstieg (Schiffe seit N7) |
| Investitionen und Netzstile (12) | hart für die Eröffnung | Startzustand (Regel 15) mit Vorlauf und beladener erster Fahrt; Preise und erschlossene Regionen für Z3 | Approved; nennt Einstieg (N10) |
| Prognose (10) | indirekt | Prognose-Zeile über 17 | Approved; nennt Einstieg (weich) |
| Simulationskern (1) | hart für die Eröffnung | Vorlauf vor Live; Zustand Live, Uhr-Rückfrage über Spielstand | Approved; nennt Einstieg (N10) |
| Nachweis (11) | weich | Zustand Bereit oder Gesehen (Regel 9) | Approved; nennt Einstieg (weich) |

**Von Einstieg hängen ab**

| System | Art | Schnittstelle | Status |
| ---- | ---- | ---- | ---- |
| Nachweis (11) | weich | „Einstieg offen“ hält die Folge an (Nachweis, Zustände) | Approved; nennt Einstieg in Visual und Dependencies (weich; N6) |
| Karte und Netzdarstellung (15) | hart | Rufe von 19 | siehe oben |
| Test-Messung (20) | keine | Einstieg schreibt nichts in `messung` | Approved |

**Nachzüge** (Entscheidungen des Nutzers 2026-11-18 und 2026-11-19; werden nach Abschluss dieses GDD mit Rückfrage je Änderung eingearbeitet)

| Nr | GDD | Nachzug |
| ---- | ---- | ---- |
| N1 | Spielstand | Regel 6: Abschnitt `einstieg` neben `verwaltung` und `messung`, reserviert, außerhalb der Prüfsumme des Simulationszustands; Regel 1: `einstieg` wird wie `messung` in den ersten Platz der neuen Welt übernommen; Menü Spielstand: Eintrag „In die App umziehen“ nur im Tab, mit Export vor der Anleitung; Dependencies-Zeile Einstieg auf „Designed“ |
| N2 | Reederei-Identität | Regel 2: Link „Spielstand importieren“ unter „Reederei gründen“, nur bei leerem Speicher; Dependencies-Zeile Einstieg auf „Designed“ |
| N3 | Entscheidungs-Oberfläche | Ruf „Hervorheben“ für Leiste, Hinweisband und Prognose-Zeile im Brennpunkt-Sheet; Kontor-Eintrag „Einstieg wiederholen“; Ruhe als lesbarer Zustand; OQ-8 schließen; Zeile Einstieg nicht mehr „vorläufig“ |
| N4 | Karte und Netzdarstellung | OQ-3 für 19 schließen: Ruf „Einstieg“ mit Element (Hafen, Linie, Rumpf, Frachtpunkte eines Hafens, Brennpunkt-Marke) oder ohne Element; Status-Zeile Einstieg |
| N5 | Brennpunkte und Maßnahmen, Prognose, Investitionen und Netzstile, Wirtschaft und Abrechnung | Status der Zeile Einstieg von „nicht entworfen“ auf „Designed“; Brennpunkte: Art „hart für Teil 2“ |
| N6 | Nachweis | Dependencies-Zeile Einstieg: „Einstieg offen“ hält die Folge an |
| N7 | Zeitraffer, Rückkehr, Logbuch; Schiffe und Reisen | Zeile Einstieg ergänzen (weich, liest Lauf-Zustand beziehungsweise Startschiff) |
| N9 | Karte und Netzdarstellung | Eingearbeitet nach Freigabe des Nutzers (Review 2026-11-19, Blocker 3): Pflichten, Element-Rechtecke auch für Rumpf und Frachtpunkte eines Hafens samt leerem Platz; Freistellung im Zustand „Einstieg“ für diese Elemente; Interactions: 19 ruft vor einem Teil „Welt“ |
| N10 | Investitionen und Netzstile, Schiffe und Reisen, Fracht und Nachfrage, KI-Reederei, Simulationskern | Eingearbeitet (Entscheidung des Nutzers 2026-12-24, neuer Einstieg): Vorlauf der Gründung, beladene erste Abfahrt, Uhr der KI-Reedereien ab Live. Die Nachträge zu ADR-0001, -0002, -0003 und -0005 sind freigegeben und eingetragen (2026-12-24) |
| N11 | Karte und Netzdarstellung | Eingearbeitet (Entscheidung des Nutzers 2026-12-24, neuer Einstieg): Karte Regeln 21 (Eröffnungsfahrt, auch als Rückblick ohne Schiff) und 22 (Vorschau für Z3) |
| N12 | Entscheidungs-Oberfläche | Eingearbeitet (Entscheidung des Nutzers 2026-12-24, neuer Einstieg): Kopfzeile der Eröffnung statt der Zeitzeile (dort Regel 26); Zielkarte und Zielzeile in Ruhe, Rufe von 19 für Investieren-Blatt, Linien-Panel und Brennpunktliste (dort Regel 27) |
| N13 | Zeitraffer, Rückkehr, Logbuch | Eingearbeitet (Entscheidung des Nutzers 2026-12-24, neuer Einstieg): Der Vorlauf ist kein „Öffnen“; die Besuchsgrenze beginnt bei Live |
| N8 | Art Bible | Abschnitt 2, Einstieg: „nichts wird abgefragt“ um „außer der Gründung“ ergänzen (schon von Identität offen) |

## Tuning Knobs

Alle Werte sind Darstellung (Klasse B) und ändern die Simulation nicht. Die Startwerte der Zeiten stammen aus dem freigegebenen Entwurf; am Gerät zu prüfen. (Entscheidung des Nutzers 2026-12-24, neuer Einstieg)

| Knob | Startwert | Sicherer Bereich | Wirkung | Zu hoch | Zu niedrig |
| ---- | ---- | ---- | ---- | ---- | ---- |
| `eroeffnung_beladen_ms` | 3 400 | 2 000 bis 6 000 | Dauer von E2 | zäher Beginn | Satz nicht lesbar |
| `eroeffnung_fahrt_ms` | 9 000 | 6 000 bis 14 000 | Dauer von E3 | Warten statt Staunen | zwei Sätze nicht lesbar |
| `eroeffnung_loeschen_ms` | 4 400 | 2 000 bis 6 000 | Bewegung in E4; die Szene bleibt danach stehen | „+“ kommt spät | Erlös geht unter |
| `ziel_reihenfolge` | Z1, Z2, Z3 | jede Reihenfolge der drei | welches Ziel zuerst steht | – | – |
| `ziel_fernhafen` | 3 (New York) | ein Hafen außerhalb der Heimatregion | Beispielziel von Z3 Stufe (a) | – | – |

Die Reihenfolge hat der Nutzer entschieden (OQ-10). Die Taktschwelle von Z1 ist kein eigener Knob: Sie ist `start_takt_stufe` aus Investitionen und Netzstile.

## Visual/Audio Requirements

`art-director`-Linse angewendet (Lean-Modus; der Ring ist der Träger des Einstiegs). Mockup: `.playwright-mcp/ei-visual.png`. Grundlage: Art Bible, Abschnitt 2 „Einstieg (Onboarding)“ und „Speicher-Warnung im Tab“.

**Abdeckung.** Petrol-Grund `#0C3440` mit 82 % Deckkraft (Entscheidung des Nutzers, 2026-11-19) auf den Ebenen der Karte, neutral ohne Freistellung, weicher Rand 6 dp: Die Deckkraft steigt vom Rand des gezeigten Elements selbst (0 %) linear über 6 dp auf volle 82 %; Fremdes innerhalb des Rechtecks bleibt abgedeckt. Der Ring steht 6 dp außerhalb des Rechtecks und liegt damit überall auf voller Abdeckung (Entscheidung des Nutzers 2026-12-22; UX-Spec `einstieg.md`, EI-UX-OQ-17). Der Fokus (Brennpunkte und Maßnahmen) behält 16 dp. 82 % liegt über den 70 % von Fokus und Linienfilter, damit sich Einstieg von einem Brennpunkt unterscheidet (Art Bible, Tabelle „Unterscheidung auf einen Blick“: abgedeckt, lokal mittel). Freigestellt ist nur das gezeigte Element mit dem Ring; ein Element der Leiste oder des Bands liegt ohnehin über der Abdeckung.

**Führungsring** (Karte Ebene 14; Form legt dieses GDD fest, Karte Visual). Ein offener Bogen in Knochenweiß `#ECE4D4`, Linienstärke 2 dp, Lücke 60° oben rechts, 6 dp Abstand zum Rechteck des Elements. Um einen Hafen oder Rumpf ist er ein Kreis, um eine Linie oder Frachtpunkte ein Oval um das Rechteck. Die offene Form unterscheidet ihn von Taktringen (geschlossen) und vom Prognose-Bogen (Messing) (Entscheidung des Nutzers, 2026-11-19). Auf Leiste, Hinweisband und Sheet-Zeile hebt 17 hervor: derselbe Knochenweiß-Umriss mit 2 dp im Radius des Elements, geschlossen, weil Pillen und Band keine Kreise sind.

**Textkarte.** Knochenweiß-Fläche mit Petrol-Text, Radius 12 dp, Text 15 sp, Titel fett; „Weiter ›“ fett rechts, „Überspringen“ normal links, beide mindestens 44 × 44 dp. Ladebildschirm: Petrol-Grund, Schriftzug „Ocean Trade Dominion“ in Knochenweiß, gesperrt gesetzt. Installationsanleitung, Meldebildschirm und Uhr-Rückfrage sind Sheets von 17 (Petrol-Hoch mit Knochenweiß-Text). Destruktive Aktionen („Neue Welt“) tragen den Umriss-Knopf ohne Zinnober (Art Bible, Abschnitt 4).

**Eröffnung und Ziele** (Entscheidung des Nutzers 2026-12-24, neuer Einstieg). In E1 bis E4 liegt keine Abdeckung über der Karte: Die belebte Karte ist der Inhalt. Wie Ladung, Schiff, Kielwasser und Kamera aussehen, legt Karte und Netzdarstellung fest (Regeln 17 bis 21). „+ {Erlös}“ erscheint genau einmal als fertiger Betrag und zählt nicht hoch (Wirtschaft und Abrechnung, Visual/Audio). Zielkarte und Zielzeile sind Knochenweiß mit Petrol-Text wie die Textkarte. Die Vorschau von Z3 ist gestrichelt in Messing.

**Farbe.** Keine Signalfarbe in Teil 1, Anleitung und Ladebildschirmen. Zielkarte und Zielzeile tragen kein Zinnober, auch nicht in Z2. In T2-1 trägt die Marke ihr Zinnober und in T2-2 die Prognose-Zeile ihr Messing, weil beide echt sind (Art Bible, Einstieg). Das Hinweisband bleibt Petrol-Hoch mit Umriss-Icon, nie Zinnober.

**Bewegung.** Abdeckung ein in 200 ms (Karte); der Ring blendet danach in 150 ms ein; die Textkarte fährt in 150 ms von unten ein. Beim Schrittwechsel blendet der Ring in 200 ms vom alten zum neuen Element über, und der Text tauscht ohne Bewegung. Am Ende blendet die Abdeckung in 200 ms aus. Textkarte, Ring und Zielkarte pulsieren und federn nie und bewegen sich nicht im Stand; die Bewegung der Karte in der Eröffnung ist davon ausgenommen (Entscheidung des Nutzers 2026-12-24, neuer Einstieg). Reduzierte Bewegung (Schalter Kontor → „Darstellung“, Vorgabe „System“; Entscheidungs-Oberfläche, Visual/Audio; `design/accessibility-requirements.md`, BF3 B): alles sofort im Endzustand.

**Audio.** Im MVP spielt Einstieg keine Töne und nutzt keine Haptik, wie 17. Es meldet die Signale „Schritt gezeigt“ (auch je Szene der Eröffnung), „Teil beendet“ und „Ziel erfüllt“, damit das spätere Audio-System (26) sie aufgreifen kann.

**Assets.** Keine eigenen Bilder. Das Teilen-Symbol der Anleitung ist ein Umriss-Icon im Stil von Art Bible Abschnitt 7 (noch nicht ausgearbeitet).

## Game Feel

Gefühl: „Leinen los“, und es geht los. Danach ein Lotse, der zeigt und wartet; nichts drängt. Von allein laufen nur Beladen und Fahrt, und beide lassen sich überspringen. (Entscheidung des Nutzers 2026-12-24, neuer Einstieg)

| Ziel | Wert | Messung |
| ---- | ---- | ---- |
| „Weiter ›“ bis neuer Schritt | Überblendung beginnt im nächsten Bild nach Finger hoch (höchstens 16 ms bei 60 Bildern/s) | Bildaufnahme am Referenzgerät |
| Kein Selbstlauf außer E2 und E3 | E1, E4, jeder Schritt und die Zielkarte bleiben stehen, bis der Spieler tippt | Test: E4 steht nach 10 min unverändert |
| „Leinen los“ bis erste Bewegung | höchstens 100 ms nach Finger hoch | Bildaufnahme am Referenzgerät |
| T2-1 „Ansehen“ bis Sheet | Sheet beginnt höchstens 33 ms danach, wie nach einem Kartentreffer (17, Game Feel) | Zeitstempel gegen erstes Bild |
| Teil 1 Dauer | etwa 17 s von „Leinen los“ bis zum Ende der Bewegung in E4 (Summe der drei Zeiten), übersprungen unter 5 s | Richtwert ohne Kriterium; Zeitnahme nebenbei im Playtest von AC-24 |

- **Tipp während einer Überblendung** setzt sie ans Ende; der Tipp gilt im Endzustand (wie 17).
- **Kein Tipp-Echo** außer dem Druckzustand der Knöpfe (17, Game Feel).
- **Reduzierte Bewegung:** Zeitziele für die erste Antwort gelten unverändert.

## UI Requirements

`ux-designer`-Linse angewendet (Lean-Modus, nicht eigens konsultiert). Texte sind vorläufig und gehören in die UX-Spezifikation. Alle Knöpfe liegen unter `daumen_oben` (17, Formulas).

**Bildschirme von Einstieg**

| Bildschirm | Wann | Inhalt | Aktionen |
| ---- | ---- | ---- | ---- |
| Ladebildschirm | Laden; Ohne Speicher nach einem Schreibfehler (Regel 4) | Schriftzug, ggf. Hinweisband | keine |
| Installationsanleitung | Tab und leer (Regel 3); Menü Spielstand „In die App umziehen“ | Titel, Satz zur Sicherheit, drei Schritte, Hinweis auf begrenzte Haltbarkeit im Browser | „Im Browser probieren“ (nur beim Start); im Menü stattdessen „Exportieren“ und „Schließen“ |
| Meldebildschirm | gescheitert (Regel 2) | Titel, Grund aus Spielstand | Export oder Rohexport (nicht bei L12), „Neu laden“, „Neue Welt“ nur bei L4 bis L6 (Regel 2) |
| Uhr-Rückfrage | Kern meldet Uhr unplausibel | Datum der Geräteuhr, Frage | „Ja, stimmt“, „Nein“; bei ungültiger Uhr keine |
| Kopfzeile der Eröffnung | E1 bis E4 (Entscheidung des Nutzers 2026-12-24, neuer Einstieg) | Uhrzeit und Kasse, in E4 mit „+ {Erlös}“; immer einzeilig | keine |
| Zielkarte, Zielzeile | Ruhe, solange ein Ziel offen ist (Regel 16) (Entscheidung des Nutzers 2026-12-24, neuer Einstieg) | Titel, vier Segmente, höchstens drei Sätze, Balken | je Ziel höchstens zwei Knöpfe |
| Textkarte | Szenen und Schritte von Teil 1 und Teil 2 | Titel, höchstens drei Sätze (Entscheidung des Nutzers 2026-12-10 (EI-UX-OQ-1), Abgleich UX-Review) | „Leinen los“, „Überspringen“, „Weiter ›“, „Ansehen“ beziehungsweise Schlusswort |

**Fremde Elemente, die Einstieg nutzt:** Gründungsblatt mit Link „Spielstand importieren“ (18), Import-Sheet (Spielstand), Hervorhebung und Kontor-Eintrag „Einstieg wiederholen“ (17), Ring und Abdeckung (Karte).

**Barrierefreiheit.** Im MVP gelten feste Mindestgrößen der Schriftrollen (Entscheidungs-Oberfläche, UI Requirements, Text). Die Textkarte ist so gebaut, dass ihr Text bis 130 % ohne Bruch mitwachsen kann; sie wächst dann nach oben, nie über `daumen_oben` hinaus für Knöpfe, längere Texte scrollen in der Karte. Ob und wie die Textgröße des Systems gelesen wird, klärt ein ADR (Entscheidungs-Oberfläche OQ-6; UX-Spec `hauptbildschirm.md`, W2, Entscheidung des Nutzers 2026-12-06, angeglichen am 2026-12-08; `design/accessibility-requirements.md`, BF2 A: feste Größen, 130 % als Reserve). **Textgröße, Ersatzweg** (Nutzerentscheidung 2026-12-14): Kann das Spiel die Textgröße des Systems im Web nicht auslesen (iOS; ADR-0009, P8), stellt der Spieler sie in Kontor → „Darstellung“ im Feld „Textgröße“ ein (Entscheidungs-Oberfläche Regel 25). Das Feld ist eine Geräte-Einstellung außerhalb des Spielstands wie „Bewegung reduzieren“, gilt auch für die Textkarte und alle Bildschirme von Einstieg und reicht bis 200 %. Ist die Textgröße des Systems lesbar, ist sie der Startwert (auf die nächste Stufe abgerundet, höchstens 200 %), sonst 100 %. Die Stufen sind der Tuning Knob `textgroesse_stufen` von Entscheidungs-Oberfläche (Startwert 100, 115, 130, 150, 175, 200 %); Einstieg hat keinen eigenen Wert. Über 130 % wächst die Textkarte weiter nach oben bis knapp unter `daumen_oben`, ihre Knöpfe bleiben darunter, und der Text scrollt in der Karte. Der Ring trägt die Bedeutung nicht allein: Der Text nennt das Element. Einen Screenreader sieht das MVP nicht vor (Entscheidungs-Oberfläche, Barrierefreiheit und OQ-3; Karte ohne Textalternative im MVP). Kommt er später, liest er Titel und Text der Textkarte und dann „Weiter“.

**UX-Specs:** `design/ux/einstieg.md` (Ladebildschirm, Anleitung, Meldung, Rückfrage, Textkarte, Schritte).

## Cross-References

| Dieses GDD | Bezieht sich auf | Inhalt | Status |
| ---- | ---- | ---- | ---- |
| Regeln 1, 2, 4; Edge Cases Start | `design/gdd/spielstand.md` Regeln 16, 18, 19; States „Laden gescheitert“; Edge Cases „Speicher leer“, „neue Welt angelegt“, „IndexedDB fehlt“; UI Requirements, Meldungen | Ladeergebnis, Tab oder App, Layout der Ladebildschirme, „Speichern nicht möglich“, Import | vorhanden (Approved); Nachzug N1 eingearbeitet |
| Regel 12 | `design/gdd/spielstand.md` Regeln 1, 6, 7 | Abschnitt `einstieg` neben `messung`, Übernahme bei neuer Welt, Sicherungspunkte | Nachzug N1 eingearbeitet |
| Regel 2, Uhr-Rückfrage | `design/gdd/simulationskern.md` States (Live, Laden), UI Requirements „Uhr unplausibel“, „Ungültige Geräteuhr“ | Rückfrage mit Ja oder Nein, ohne Ja bei ungültiger Uhr | vorhanden (Approved) |
| Regeln 2, 4; Edge Case Umzug | `design/gdd/reederei-identitaet.md` Regel 2, States, Game Feel („Danach übernimmt Einstieg“) | drei Fälle des Blatts, kein Blatt nach Schreibfehler, Link „Spielstand importieren“ | vorhanden (Approved); Nachzug N2 eingearbeitet |
| Regeln 5, 8, 10; Visual/Audio | `design/gdd/karte-und-netzdarstellung.md` Ebenen 13 und 14, Zustand „Einstieg“, Interactions, AC-27, OQ-3 | Ruf mit Element, Rechteck, Abdeckung, Ring; Form des Rings legt 19 fest | vorhanden (Approved); Nachzüge N4 und N9 eingearbeitet |
| Regeln 5, 6, 9, 10, 13; Game Feel | `design/gdd/entscheidungs-oberflaeche.md` Regeln 1, 5, 18, 21; States; Edge Case „Einstieg-System“; Game Feel; Formulas `daumen_oben`; OQ-8 | Ruhe, Folge, Stapel ersetzen, Hinweisband, Daumenbereich, Zeitziele | vorhanden (Approved); Nachzug N3 eingearbeitet |
| Regel 9; Edge Cases Unterbrechungen | `design/gdd/zeitraffer-rueckkehr-logbuch.md` Regeln 1, 9; Edge Cases; Tuning `lauf_min_s` | Lauf und Rückkehr-Ansicht vor Ruhe | vorhanden (Approved); Nachzug N7 eingearbeitet |
| Regeln 9, 10, 11 | `design/gdd/brennpunkte-und-massnahmen.md` Regeln 3, 4, 5, 7, 11; Formulas `frachtberg_teu`, `leere_linie` | Reihenfolge, bearbeitet, annehmbar; Befund „kein Brennpunkt bei t = 0“ | vorhanden (Approved); Nachzug N5 eingearbeitet |
| Overview; Regel 9 | `design/gdd/liniennetz-und-takt.md` Lage, AC-87 | Startlinie bis Stunde 48 „wird_gemessen“ | vorhanden (Approved) |
| Regeln 4, 7, 15 | `design/gdd/investitionen-und-netzstile.md` Regeln 6, 15; `design/gdd/schiffe-und-reisen.md` Regel 10; `design/gdd/wirtschaft-und-abrechnung.md` Regeln 9, 13; `design/gdd/liniennetz-und-takt.md` Formulas `schiffe_bedarf`; `design/gdd/fracht-und-nachfrage.md` Formulas (Startlinie Hamburg–Rotterdam); `design/registry/entities.yaml` `startkapital`, `teu_je_punkt` | Startzustand, Vorlauf, Preise, Werte der Texte | vorhanden (Approved) |
| Regel 10; T2-2 | `design/gdd/prognose.md` Dependencies | Prognose-Zeile über 17 | vorhanden (Approved); Nachzug N5 eingearbeitet |
| Regel 9; States „Einstieg offen“; Edge Case Nachweis | `design/gdd/nachweis.md` Zustände Bereit und Gesehen, Visual/Audio, Folge Schritt 0 | Nachweis wartet auf freie Karte | vorhanden (Approved); Nachzug N6 eingearbeitet |
| Edge Case Safari-Löschung | `design/gdd/test-messung.md` Edge Cases; Testprotokoll | Test läuft in der App | vorhanden (Approved) |
| Overview, Regel 3, Visual/Audio | `design/art/art-bible.md` Abschnitt 2 „Einstieg (Onboarding)“, „Speicher-Warnung im Tab“, Tabelle „Unterscheidung“; Abschnitt 4 | Textkarte, Ring, Abdeckung, keine Signalfarbe, Umriss-Knopf | vorhanden; Nachzug N8 eingearbeitet („außer der Gründung“) |
| Overview, Regel 3 | `design/gdd/game-concept.md` Onboarding curve, MVP-Punkte 9 und 10, Web-Speicher, Install-Aufforderung NOT SOURCEABLE | zwei Teile, Installation, Tab als Probe | vorhanden |
| Regel 3 | `prototypes/simulationskern-spike3-2026-11-09/SPIKE-NOTE.md` | `display-mode: standalone`, getrennte Speicher, `persist()` | vorhanden |

## Acceptance Criteria

Mockup: `.playwright-mcp/ei-ac.png`.

`qa-lead`-Linse angewendet (Lean-Modus, Abschnitt mit hohem Risiko). Die Kriterien stammen aus Detailed Design, Formulas und Edge Cases. Fakes: `FAKE_SPIELSTAND` (Ladeergebnis, Grund, Tab oder App, verzögerte Bestätigungen), `FAKE_KARTE` (Rufe, Rechteck oder keines), `FAKE_17` (Zustand, Rufe), `FAKE_BRENNPUNKTE` (Liste). Logic-Kriterien laufen automatisiert in `tests/unit/einstieg/`, Integration in `tests/integration/einstieg/`; jedes UI-Kriterium braucht einen Screenshot in `production/qa/evidence/`.

**Start und Verteilung**

- **AC-1** (UI, Regel 1) **GIVEN** `FAKE_SPIELSTAND` meldet sein Ergebnis erst nach 2 s, **WHEN** das Spiel startet, **THEN** steht der Ladebildschirm mit „Ocean Trade Dominion“ ohne Bedienelement, und Screenshots nach 0,5 s und 1,5 s sind pixelgleich.
- **AC-2** (Logic, Regel 2) **GIVEN** `FAKE_SPIELSTAND`, **WHEN** er nacheinander die Ergebnisse L1 bis L10 und L12 aus Regel 2 meldet, jedes mit „beide“ einmal im Tab und einmal in der App, **THEN** zeigt Einstieg je Fall genau den Bildschirm und Zustand der Zeile. „Neue Welt“ steht genau bei L4, L5 und L6; L6 bietet Rohexport statt Export; L9 hat kein „Ja“; L12 hat nur „Neu laden“; L10 zeigt das Sheet „Speichern nicht möglich“ und danach das Gründungsblatt.
- **AC-3** (UI, Regel 3) **GIVEN** Chromium ohne Emulation von `display-mode: standalone` und ein leerer Speicher, **WHEN** das Spiel startet, **THEN** steht die Installationsanleitung mit drei Schritten und genau einem Knopf „Im Browser probieren“; ein Tipp darauf öffnet das Gründungsblatt. Mit einem User-Agent ohne iOS steht der allgemeine Text; dieser Teil gilt erst nach der ADR zu OQ-1. Auf dem iPhone im Safari-Tab wird dasselbe von Hand geprüft.
- **AC-4** (Integration, Regel 4) **GIVEN** `FAKE_SPIELSTAND` bestätigt die beiden Plätze einer neuen Welt mit 1 s Verzug und `teil1_fertig` ist false, **WHEN** der Spieler gründet, **THEN** erscheint vor Live keine Szene und danach E1. Zwischen der zweiten Bestätigung und Live steht weiter das Bild der Gründung, ohne „Netz holt auf …“. Mit `teil1_fertig` true gilt dasselbe (Entscheidung des Nutzers 2026-12-24, neuer Einstieg). Scheitert das Schreiben, steht der Ladebildschirm mit „Speichern nicht möglich“, und kein Bedienelement öffnet das Blatt.

**Schritte und Teil 1**

- **AC-5** (Logic, Regeln 5 und 6) **GIVEN** eine Szene E1 bis E4 steht, **WHEN** auf Karte, Leiste und Hinweisband getippt wird, **THEN** erhalten Karte und 17 keinen Treffer und keinen Ruf; `FAKE_KARTE` hat keinen Ruf „Einstieg“ erhalten. In E5 erhält `FAKE_17` „Hervorheben“ für das Hinweisband, und die Karte steht im Zustand „Einstieg“ ohne Element.
- **AC-6** (UI, Regel 5) **GIVEN** das Referenzbild 390 × 844 dp, **WHEN** jede Szene und jeder Schritt von Teil 1 und Teil 2 steht, **THEN** liegt die Oberkante jedes Knopfs der Textkarte unter `daumen_oben`, auch in T2-2 bei offenem Sheet, wo die Textkarte über der Knopfzeile des Sheets liegt und sie deckt (EI-UX-OQ-2, Entscheidung des Nutzers 2026-12-10).
- **AC-7** (Logic, Regel 7) **GIVEN** eine neue Welt „Nordlicht“ in der App, Kasse 10 000 000, Erlöse laut Hauptbuch 630 000 und Erlöse der laufenden Periode 630 000 im ersten Snapshot nach Live, **WHEN** die Eröffnung ohne Überspringen läuft, **THEN** folgen genau E1, E2, E3, E4; E1 nennt „Hamburg“, „Nordlicht“ und 100 000, E4 „Rotterdam“ und „+ 6 300“. E2 endet nach 3 400 ms, E3 nach weiteren 9 000 ms, E4 bleibt stehen. Ändert sich die Kasse währenddessen, bleiben die gezeigten Werte. Im Tab mit Speicher folgt E5. (Entscheidung des Nutzers 2026-12-24, neuer Einstieg)
- **AC-8** (Logic, Regeln 7 und 8) **GIVEN** E2 oder E3 steht, **WHEN** „Überspringen“ getippt wird, **THEN** steht im nächsten Bild das Schlussbild von E4, und `teil1_fertig` ist noch false. **WHEN** „Weiter ›“ in E4 (App) beziehungsweise „Los geht’s“ in E5 (Tab) getippt wird, **THEN** ist `teil1_fertig` true, `FAKE_KARTE` erhält das Ende des Rufs, 17 ist in Ruhe, und die Zielkarte steht. (Entscheidung des Nutzers 2026-12-24, neuer Einstieg)

**Teil 2**

- **AC-9** (Logic, Regel 9) **GIVEN** alle Bedingungen aus Regel 9 gelten, **WHEN** je eine davon einzeln falsch gesetzt wird (`teil1_fertig` false, `teil2_fertig` true, 17 in Folge, Lauf, Einstieg in Teil 1 nach „Einstieg wiederholen“, Nachweis in Bereit, Kern in Nachholen, kein Brennpunkt, Brennpunkt bearbeitet, keine annehmbare Maßnahme), **THEN** beginnt Teil 2 nicht; mit allen wahren beginnt er. **GIVEN** alle Bedingungen außer „kein Nachweis in Bereit“ und 17 bleibt in Ruhe, **WHEN** der Nachweis nach Gesehen wechselt, **THEN** beginnt Teil 2 nicht vor Ablauf von `einstieg_nachweis_warten_ms` (2 000 ms) und dann ohne neuen Eintritt in Ruhe; bei reduzierter Bewegung sofort. **GIVEN** ein Nachweis wird während Teil 1 Bereit, **WHEN** Teil 1 endet, **THEN** beginnt Teil 2 erst nach dessen Folge und Schließen. **GIVEN** während Teil 1 meldet die Liste einen passenden Brennpunkt, **WHEN** Teil 1 endet, **THEN** beginnt Teil 2 ohne weitere Änderung der Liste.
- **AC-10** (Logic, Regel 9) **GIVEN** `FAKE_BRENNPUNKTE` meldet zwei Brennpunkte, der erste ohne annehmbare Maßnahme, **WHEN** 17 nach Ruhe wechselt, **THEN** zeigt T2-1 die Marke des zweiten. **GIVEN** Ruhe ohne Brennpunkt, **WHEN** die Liste einen passenden Brennpunkt meldet, **THEN** beginnt Teil 2 ohne Wechsel des Zustands von 17.
- **AC-11** (Integration, Regeln 10 und 11) **GIVEN** T2-1 steht (17 in Ruhe, Regel 9), **WHEN** „Ansehen“ getippt wird, **THEN** öffnet das Brennpunkt-Sheet dieses Brennpunkts als Ebene 1 mit Fokus, und 17 hebt die Prognose-Zeile der ersten Maßnahme hervor. **WHEN** „Verstanden“ getippt wird, **THEN** ist `teil2_fertig` true, das Sheet bleibt offen, und der Kern hat in Teil 2 kein Kommando erhalten.

**Fortschritt und Wiederholen**

- **AC-12** (Logic, Regel 12) **GIVEN** zwei sonst gleiche Plätze, einmal mit `teil1_fertig` und `teil2_fertig` false, einmal true, **WHEN** die Prüfsummen gerechnet werden, **THEN** ist die Prüfsumme des Simulationszustands gleich und die Datenprüfsumme des Platzes verschieden. Ein Export mit true und true bringt beim Import true und true; eine neue Welt übernimmt die Werte; ein Platz ohne Abschnitt `einstieg` lädt mit false und false.
- **AC-13** (Logic, Regel 13) **GIVEN** beide Werte true, **WHEN** „Einstieg wiederholen“ getippt wird, **THEN** schließt der Stapel, der Rückblick beginnt bei E2 mit „Rückblick“ in der Kopfzeile, zeigt weder Kasse noch „+“, danach folgt Teil 2 genau dann, wenn ein passender Brennpunkt besteht; beide Werte bleiben true.

**Edge Cases**

- **AC-14** (Integration, Edge Case Umzug) **GIVEN** die App mit leerem Speicher, **WHEN** das Spiel startet, **THEN** trägt das Gründungsblatt „Spielstand importieren“. Ein gültiger Block führt nach dem Neuladen zur Karte; Abbrechen im Import-Sheet führt zurück zum Blatt.
- **AC-15** (Logic, Edge Case `teil1_fertig` false) **GIVEN** ein gültiger Stand ohne Abschnitt `einstieg` und eine Abwesenheit über `lauf_min_s`, **WHEN** das Spiel startet, **THEN** läuft zuerst der Lauf von 16 und die Folge von 17, danach zeigt der Tab nur E5 und die App keine Szene; dann ist `teil1_fertig` true, und das aktuelle Ziel steht. (Entscheidung des Nutzers 2026-12-24, neuer Einstieg)
- **AC-16** (Logic, Edge Case Unterbrechung) **GIVEN** E3 bei 4 000 ms, **WHEN** der Tab versteckt wird und ohne „Öffnen“ zurückkehrt, **THEN** steht das Schlussbild von E4, und `teil1_fertig` ist noch false. **WHEN** der Kern bei der Rückkehr „Öffnen“ meldet, **THEN** erscheint keine Szene E1 bis E4 mehr. In der App ist `teil1_fertig` true; im Tab mit Speicher steht beim Eintritt in Ruhe E5, und erst „Los geht’s“ setzt den Wert. (Entscheidung des Nutzers 2026-12-24, neuer Einstieg)
- **AC-17** (Logic, Edge Cases Elemente; Regeln 5 und 10) **GIVEN** `FAKE_KARTE` liefert für einen Hafen der Eröffnung kein Rechteck, **WHEN** E2 bis E4 laufen, **THEN** erscheinen alle Texte und Knöpfe, und die Karte bleibt in der Übersicht. **GIVEN** T2-1 und `FAKE_KARTE` liefert für die Marke kein Rechteck, **WHEN** T2-1 erscheint und „Ansehen“ getippt wird, **THEN** steht die Textkarte ohne Ring, und danach öffnet das Sheet mit T2-2. **GIVEN** der Ausschnitt steht in der Nahsicht, **WHEN** Teil 2 beginnt, **THEN** hat `FAKE_KARTE` vor dem Ruf „Einstieg“ den Ruf „Welt“ erhalten.
- **AC-18** (Logic, Edge Case Brennpunkt verschwindet) **GIVEN** T2-1 steht, **WHEN** der Brennpunkt vor „Ansehen“ aus der Liste fällt, **THEN** endet der Schritt, `teil2_fertig` bleibt false, und Teil 2 beginnt mit dem nächsten passenden Brennpunkt ab T2-1 oder gar nicht.
- **AC-19** (Integration, Edge Case Nachweis) **GIVEN** ein Nachweis in Bereit und die Bedingung von Teil 2, **WHEN** 17 nach Ruhe wechselt, **THEN** läuft zuerst die Folge des Nachweises bis Gesehen und das Schließen bis zur Kerbe; Teil 2 beginnt erst nach dem Schließen, und ein Screenshot beim Beginn von T2-1 zeigt die geschlossene Linie mit Kerbe unter der Abdeckung, nicht die Strichelung.
- **AC-20** (Logic, Edge Cases Unterbrechungen) **GIVEN** ein Schritt steht, **WHEN** der Kern nach Laden mit Uhr-Rückfrage wechselt beziehungsweise ein anderer Tab die Generation beansprucht, **THEN** endet der Schritt, die Rückfrage beziehungsweise die Sperre steht, und beide Werte sind unverändert.
- **AC-21** (UI, Edge Case Querformat) **GIVEN** E3 läuft, **WHEN** das Gerät quer und wieder hoch gehalten wird, **THEN** liegt quer der Hinweis von 17 über allem, die Szene hält an, und hoch läuft sie an derselben Stelle weiter. (Entscheidung des Nutzers 2026-12-24, neuer Einstieg)

**Was ist neu** (Regel 14)

- **AC-26** (Logic, Regel 14) **GIVEN** die Version des Spiels ist 0.3.0 und L1 mit `teil1_fertig` true, **WHEN** 17 zum ersten Mal in Ruhe ist, **THEN** zeigt das Sheet ohne gemerkten Wert nur 0.3.0, mit gemerkter 0.1.0 die Versionen 0.3.0 und 0.2.0 in dieser Reihenfolge, und mit gemerkter 0.3.0 oder 0.4.0 erscheint es nicht. Bei einer Version 0.10.0 und gemerkter 0.9.0 erscheint es.
- **AC-27** (Logic, Regel 14) **GIVEN** eine Version ohne gemerkten Wert, **WHEN** L2, L3 oder L1 mit `teil1_fertig` false eintritt, **THEN** ist die Version gemerkt, und kein Sheet erscheint. Bei L4 bis L10 und L12 ist nichts gemerkt, und kein Sheet erscheint.
- **AC-28** (Integration, Regeln 9 und 14) **GIVEN** L1 mit einer Abwesenheit über `lauf_min_s` und eine neue Version, **WHEN** Lauf, Rückkehr und Folge enden, **THEN** öffnet das Sheet erst danach, der Wert ist beim Öffnen gemerkt, und solange es offen ist, beginnt weder Teil 1 noch Teil 2. Nach dem Schließen gilt Regel 9 wie sonst. Der Kern hat kein Kommando erhalten.
- **AC-29** (Logic, Regel 14) **GIVEN** der Geräte-Speicher nimmt die Version nicht an, **WHEN** 17 zum ersten Mal in Ruhe ist, **THEN** öffnet das Sheet nicht von selbst; aus dem Kontor öffnet es.

**Eröffnung und Ziele** (Entscheidung des Nutzers 2026-12-24, neuer Einstieg)

- **AC-30** (Integration, Regeln 4 und 7) **GIVEN** eine Gründung mit den Startwerten, **WHEN** der Kern nach Live geht, **THEN** ist die Spielzeit der Gründungszeitpunkt, das Startschiff ist in Rotterdam am Kai, Besitzer 1 hat 120 TEU abgeliefert, und der gezeigte Erlös ist der Wert der Lesesicht. Der Kern hat kein Spielerkommando erhalten.
- **AC-31** (Logic, Edge Cases Stichtag) **GIVEN** ein Stichtag im Vorlauf und eine Kasse von 9 950 000, **WHEN** E1 erscheint, **THEN** nennt sie 99 500. **GIVEN** Erlöse laut Hauptbuch 630 000 und Erlöse der laufenden Periode 0, **WHEN** E4 erscheint, **THEN** steht in der Kopfzeile kein „+“, die Textkarte trägt den Ersatztext, und die Karte erhält 6 300.
- **AC-32** (UI, reduzierte Bewegung) **GIVEN** „Bewegung reduzieren“ An, **WHEN** die Eröffnung läuft, **THEN** sind je zwei Screenshots von E2 und E3 im Abstand von 1 s gleich, jede Szene wechselt nur auf Tipp, und E4 zeigt „+ {Erlös}“ im ersten Bild.
- **AC-33** (Logic, Regel 15) **GIVEN** die Tabelle, **WHEN** das aktuelle Ziel bestimmt wird, **THEN** gilt die Ergebnisspalte. „Dichtester Takt“ ist die kürzeste Stufe aller eigenen aktiven Linien mit mindestens einem zugeteilten Schiff.

| Dichtester Takt | `teil2_fertig` | Fernlinie mit Schiff | Aktuelles Ziel | Gefüllte Segmente |
| ---- | ---- | ---- | ---- | ---- |
| 24 h | false | nein | Z1 (a) | 1 |
| 24 h | true | nein | Z1 (a) | 2 |
| keine eigene Linie | false | nein | Z1 (b) | 1 |
| eine Linie auf 12 h ohne Schiff | false | nein | Z1 (c) | 1 |
| 12 h | false | nein | Z2 | 2 |
| 6 h | false | nein | Z2 | 2 |
| 12 h | true | nein | Z3 | 3 |
| 24 h | true | ja | Z1 (a) | 3 |
| 12 h | true | ja | keines | – |

- **AC-34** (Logic, Formulas `ziel_fortschritt`) **GIVEN** Z3 Stufe (a) mit 60 000, 20 000 und 72 000 ohne freies Schiff, **WHEN** die Kasse −5 000, 0, 38 000, 106 300, 152 000 und 200 000 ist, **THEN** ist der Fortschritt 0, 0, 250, 699, 1000 und 1000. **WHEN** aus 152 000 nacheinander Region, Linie und Schiff gekauft werden, **THEN** bleibt er 1000, und die Stufen sind (b), (c) und (d). Mit einem freien Schiff und Kasse 38 000 ist er in Stufe (a) 724. Offene Erlöse ändern ihn nie.
- **AC-35** (Logic, Regel 15, kein vorgetäuschter Engpass) **GIVEN** Z2 und eine leere Brennpunktliste, **WHEN** die Zielkarte steht, **THEN** nennt sie keinen Ort und keine Zeit, die Karte erhält keinen Ruf für eine Marke, und es gibt keinen Balken. **GIVEN** die Liste meldet einen Brennpunkt ohne annehmbare Maßnahme, **THEN** beginnt Teil 2 nicht, und „Ansehen“ öffnet die Brennpunktliste von 17.
- **AC-36** (Integration, Regel 16) **GIVEN** die Zielkarte steht, **WHEN** auf Karte, Leiste und Band getippt wird, **THEN** wirken die Tipps wie ohne Zielkarte. In der Nahsicht fehlt die Zielzeile, eine offene Zielkarte bleibt stehen; in der Übersicht ist die Zeile wieder da. „Später“ klappt sie zur Zielzeile ein, ein Tipp auf die Zeile öffnet sie. Bei offenem Sheet, Lauf, Rückkehr, Szene und Schritt sind beide unsichtbar. Nach einem Neustart steht die Zeile.
- **AC-37** (Integration, Regeln 6 und 16) **GIVEN** Z1 mit der Startlinie auf 24 Stunden, **WHEN** „Takt ändern“ getippt wird, **THEN** öffnet 17 das Linien-Panel der Startlinie, und der Kern hat kein Kommando erhalten. **WHEN** der Spieler dort „12 h“ wählt, „Takt setzen“ tippt und das Sheet schließt, **THEN** ist die Kasse unverändert, einmal steht der Erfüllt-Text zu Z1 und nach „Weiter ›“ Z2. **WHEN** er das Panel ohne Wahl schließt, **THEN** steht Z1 weiter da.
- **AC-38** (Logic, Regel 17) **GIVEN** L10, **WHEN** die Eröffnung endet, **THEN** steht die Ersatzkarte ohne Segmente, Balken und Kaufknopf, und Teil 2 beginnt nie.
- **AC-39** (Integration, Regeln 4 und 13) **GIVEN** beide Werte true, **WHEN** eine neue Welt gegründet wird, **THEN** läuft die Eröffnung ab E1, und danach steht Z1. **GIVEN** eine aufgelöste Startlinie, **WHEN** „Einstieg wiederholen“ getippt wird, **THEN** läuft der Rückblick Hamburg–Rotterdam vollständig.

**Querschnitt**

- **AC-22** (Integration, Regel 6) **GIVEN** zwei Läufe derselben neuen Welt mit gleichem Seed über 48 Spielstunden, einer mit Eröffnung, Zielen, Teil 2 und Wiederholen, einer ohne Einstieg (beide mit demselben Vorlauf), **WHEN** beide enden, **THEN** sind die Prüfsummen des Simulationszustands gleich und das Kommando-Log ist gleich.
- **AC-23** (UI, Belege) **GIVEN** das Referenzbild, **WHEN** jeder Bildschirm erscheint, **THEN** liegt je ein Screenshot von Ladebildschirm, Anleitung, Meldung, Uhr-Rückfrage, Blatt mit Import-Link, Szenen E1 bis E4, Schritt E5, Zielkarten Z1 bis Z3, Zielzeile, T2-1 und T2-2 in `production/qa/evidence/`, im Tab und in der App, jeweils auf dem iPhone von Hand bestätigt.
- **AC-24** (Playtest) **GIVEN** fünf Personen, die das Spiel nicht kennen, **WHEN** sie die Zielkarte zu Z2 gelesen haben, **THEN** können mindestens vier ohne Hilfe sagen, wofür Frachtpunkte und die Pille „Brennpunkte“ stehen; nach E4 können mindestens vier sagen, wann der Erlös in die Kasse kommt; nach Teil 2 können mindestens vier sagen, was die Prognose-Zeile vor dem Bestätigen zeigt.
- **AC-25** (UI, Barrierefreiheit „Textgröße, Ersatzweg“, Edge Cases Textgröße; Nutzerentscheidung 2026-12-14) **GIVEN** ein Fake der Plattform ohne lesbare Textgröße des Systems, ein leerer Geräte-Speicher und das Referenzbild 390 × 844, **WHEN** E1 steht, **THEN** misst der Text der Textkarte 15 sp (100 %). **WHEN** in Kontor → „Darstellung“ das Feld „Textgröße“ auf 200 % gestellt und „Einstieg wiederholen“ getippt wird, **THEN** misst der Text 30 sp, die Oberkante jedes Knopfs der Textkarte liegt unter `daumen_oben`, überlanger Text scrollt in der Karte, und `teil1_fertig` und `teil2_fertig` sind unverändert. Nach „Neue Welt“ gilt weiter 200 %. Screenshot `ei-textgroesse-200.png` in `production/qa/evidence/`.

**Lücken nach der QA-Linse:** keine Regel ohne Kriterium. AC-7 bis AC-39 setzen den Vorlauf aus N10 nur dort voraus, wo kein Fake die Werte liefert (AC-30). Nicht automatisch prüfbar sind die Wirkung des Lotsen-Tons und die Install-Quote im Tab; die zweite steht als Frage in Open Questions.

## Open Questions

| Nr | Frage | Besitzer | Bis |
| ---- | ---- | ---- | ---- |
| OQ-1 | Erkennt der Godot-Web-Export iOS Safari zuverlässig, um zwischen iOS-Text und allgemeinem Text der Anleitung zu wählen? Kein Engine-Beleg: `docs/engine-reference/godot/modules/` hat keine `core.md`, und der Weg über den Browser ist NOT SOURCEABLE. | `technical-director` (ADR) | vor `/create-epics` |
| OQ-2 | Android: Bietet Chrome eine Install-Aufforderung (`beforeinstallprompt`), und soll die Anleitung sie nutzen? Ungeprüft (Spielstand OQ Android). | `ux-designer` mit Spike | Prüfpunkt A |
| OQ-3 | Wie viele Tab-Spieler installieren nach der Anleitung? Nicht automatisch messbar (Messung läuft im Spielstand, Tab und App getrennt). | `qa-lead` (Playtest-Frage) | Prüfpunkt C |
| OQ-4 | **Beantwortet** (gemessen am echten Kern, Paket A, 2026-12-24): Der erste Brennpunkt kam in acht Welten mit einem Schiff 7:00 bis 34:50 Stunden nach Live, meist in Rotterdam, immer als Frachtberg. Zwei Schiffe auf Takt 24 h ändern daran nichts; mit Takt 12 h kam er in vier von acht Welten später (33:50 bis 81:00). Beim Starttakt beginnt Teil 2 damit meist im zweiten bis vierten Besuch; nach Z1 kann es in etwa jeder zweiten Welt ein bis drei Tage dauern. | `systems-designer` | erledigt |
| OQ-5 | Reicht die Lücke von 60° oben rechts bei dichten Hafenlagen, oder muss sie zur freien Seite zeigen (`namen_seite` der Karte)? | `art-director` am Gerät | Vertical Slice |
| OQ-6 | Nachzüge N1 bis N8 in den anderen GDDs einarbeiten (Dependencies). Erledigt am 2026-11-19 (Entscheidung des Nutzers, alle acht eingearbeitet). | Nutzer mit Claude | erledigt |
| OQ-7 | Nachzug N9 an der Karte: Rechtecke und Freistellung für Rumpf und Frachtpunkte (Regel 7)? Erledigt: freigegeben vom Nutzer („Ja, N9 eintragen“) und eingearbeitet. | Nutzer | erledigt |
| OQ-8 | **Für Teil 1 beantwortet** (Entscheidung des Nutzers 2026-12-24, neuer Einstieg): Nach dem Laden läuft nie eine Eröffnung (Edge Cases); Teil 2 kommt beim nächsten Brennpunkt weiter einmal. Ursprünglich: Soll ein geladener Stand ohne Abschnitt `einstieg`, aber mit gespielter Zeit (Import oder Migration eines alten Stands), als `teil1_fertig` und `teil2_fertig` true gelten, statt Teil 1 und „Dein erster Brennpunkt“ zu zeigen (Regel 12; Review-Empfehlung 11)? | `game-designer` | vor `/create-epics` |
| OQ-9 | Beendet ein Hinweisband mit Aktion („Speicher voll“) einen laufenden Schritt, damit der Export erreichbar bleibt (Regel 6; Review-Empfehlung 10)? | `ux-designer` | UX-Spec |
| OQ-10 | **Entschieden** (Entscheidung des Nutzers 2026-12-24, neuer Einstieg): Das erste Ziel ist „Dichterer Takt“, das zweite Schiff geht in das Ziel Fernlinie ein (Regel 15). Grund, gemessen am echten Kern (Paket A, 2026-12-24), Kasse vier Tage nach einem Start mit 100 000: ein Schiff mit Takt 24 h 105 008 bis 114 833, mit Takt 12 h (kostenlos) 137 408 bis 159 558; zwei Schiffe auf der Startlinie −5 180 bis 7 644 beziehungsweise 28 944 bis 50 369. | Nutzer | erledigt |
| OQ-11 | Reicht der Zieltext zu Z2, um Frachtpunkte und Leiste zu erklären, seit die Schritte 4 und 5 entfallen (AC-24)? | `ux-designer`, Playtest | Vertical Slice |
