# Einstieg

> **Status**: Approved (Re-Review vom 2026-11-20, Rest-Blocker danach behoben, vom Nutzer am 2026-11-20 freigegeben); Nachzug UX-Review 2026-12-09; Nachzug UX-Spec `einstieg.md` 2026-12-10
> **Author**: Nutzer + Claude (`/design-system`)
> **Last Updated**: 2026-12-23 (neue Regel 14 „Was ist neu“ mit AC-26 bis AC-29; Regeln 2 und 9, Zustand Bereit, Interactions und Edge Cases ergänzt; Entscheidung des Nutzers 2026-12-23); zuvor 2026-12-22 (Regel 7: Das Startschiff fährt in Schritt 3 schon, Entscheidung des Nutzers 2026-12-22); zuvor 2026-12-22 (Visual/Audio: weicher Rand der Abdeckung 6 dp statt 16 dp; Regel 7, Edge Case und AC-17: Schritt 4 ohne Frachtpunkte zeigt den Heimathafen mit neuem Ersatztext, Entscheidung des Nutzers 2026-12-22); zuvor 2026-12-22 (Regel 4 und Zustand „Ohne Speicher“: Teil 1 läuft auch ohne Speicher, Entscheidung des Nutzers 2026-12-22 (EI-UX-OQ-13)); zuvor 2026-12-11 (Nachzug ADR-Ergänzungen vor Accepted, Entscheidungen des Nutzers 2026-12-11: Regel 2, Zeile L10, Auslöser um das zweimal gescheiterte Beanspruchen der Generation erweitert (ADR-0002 §17); Regel 4 Welt-Seed vom Host (ADR-0001 Entscheidung 7)); zuvor 2026-12-10 (UI Requirements, Textkarte: höchstens drei Sätze statt ein bis zwei, Entscheidung des Nutzers 2026-12-10 (EI-UX-OQ-1), Abgleich UX-Review `design/ux/reviews/einstieg-review-log.md`, Befund 7); zuvor am selben Tag (Nachzug UX-Spec `design/ux/einstieg.md`, Entscheidung des Nutzers 2026-12-10: Regel 5 und AC-6 Textkarte in T2-2 über der Knopfzeile des Sheets, sie deckend (EI-UX-OQ-2); Regel 7 ohne Speicher kein Schritt 6 (EI-UX-OQ-7); Regel 10 T2-1 je Art ein ganzer Text, Satz über die Ecke nur bei Engpass (EI-UX-OQ-1), T2-2 „so wirkt“ (EI-UX-OQ-6)); zuvor 2026-12-09 (Nachzug UX-Review `design/ux/spielstand.md`, SP-OQ-1: Regel 4 und AC-2 nennen „Speichern nicht möglich“ als Sheet statt Dialog (SP4)); zuvor 2026-12-08 (Barrierefreiheit verweist auf BF2 A, reduzierte Bewegung auf den Schalter „Darstellung“, BF3 B; zuvor am selben Tag Nachzüge aus den UX-Specs: Barrierefreiheit auf feste Mindestgrößen und 130 % angeglichen (W2), „Speichern nicht möglich“ und Import als Sheet statt Dialog (SP4); Entscheidungen des Nutzers 2026-12-08); zuvor 2026-12-06 (L10: Gründung ohne Speicher, Welt im Arbeitsspeicher, Entscheidung des Nutzers); zuvor 2026-11-23 (Cross-Review D5: eigene Nachweis-Grenze für Investitionen); zuvor 2026-11-22 (Warnungen aus dem Cross-Review: W16, I7, W3); zuvor 2026-11-22 (Status-Zellen „Designed“ auf Approved; zuvor 2026-11-20)
> **Last Verified**: 2026-11-19
> **Implements Pillar**: Säule 2 (Tiefe in einfacher Hand)
> **Creative Director Review (CD-GDD-ALIGN)**: übersprungen — Lean-Modus

## Summary

Einstieg bringt den Spieler bei jedem Start auf den richtigen Bildschirm und führt ihn beim ersten Mal wie ein Lotse ins Spiel: im Safari-Tab zuerst zur Installation als Home-Screen-App, dann zur Gründung der Reederei und in Teil 1 durch Heimathafen, Startlinie, Küstenfrachter, wartende Fracht und Leiste. Teil 2 wartet auf den ersten echten Brennpunkt und zeigt, dass vor dem Bestätigen die Prognose steht. Einstieg gibt keine Kommandos; sein Fortschritt liegt im Abschnitt `einstieg` außerhalb der Prüfsumme und zieht beim Umzug in die App mit.

> **Quick reference** — Layer: `Polish` · Priority: `MVP` · Key deps: `Spielstand, Karte und Netzdarstellung, Entscheidungs-Oberfläche, Reederei-Identität, Brennpunkte und Maßnahmen`

## Overview

Einstieg führt den Spieler vom ersten Öffnen bis zum ersten bearbeiteten Brennpunkt und bringt ihn bei jedem späteren Start auf den richtigen Bildschirm. Technisch ist er die Ablaufsteuerung beim Start. Er liest das Ladeergebnis von Spielstand (abschließende Liste in Regel 2) und ob das Spiel im Safari-Tab oder als Home-Screen-App läuft. Danach zeigt er den passenden Bildschirm: im Tab zuerst die Installationsanleitung, bei leerem Speicher das Gründungsblatt von Reederei-Identität, bei einem Fehler die Meldung von Spielstand, sonst die Karte. Nach der Gründung führt er in zwei Teilen. Teil 1 zeigt in wenigen Schritten Heimathafen, Startlinie, Küstenfrachter, wartende Fracht und die Leiste. Teil 2 wartet, bis die Simulation den ersten echten Brennpunkt meldet, und führt dann durch Brennpunkt, Prognose und Maßnahme. Dafür ruft Einstieg die Abdeckung und den Führungsring der Karte und öffnet Oberflächen der Entscheidungs-Oberfläche. Er gibt keine eigenen Kommandos und ändert die Simulation nicht.

Für den Spieler fühlt es sich an wie ein Lotse an Bord: Einer zeigt, nichts wird abgefragt außer der Gründung. Ohne Einstieg stünde ein neuer Spieler ohne Erklärung vor einer Seekarte, und im Safari-Tab ginge sein Stand womöglich nach einigen Tagen verloren, weil er den Weg zur Installation nicht kennt.

Mockups: `.playwright-mcp/ei-kontext.png`, `.playwright-mcp/ei-overview.png`, `.playwright-mcp/ei-overview-entwurf.png`. Entscheidungen des Nutzers (2026-11-18): Anleitung zur Installation vor der ersten Gründung im Tab; Einstieg in zwei Teilen, weil die Startwelt anfangs keinen Brennpunkt hat (Liniennetz und Takt AC-87, Brennpunkte und Maßnahmen Formulas).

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
4. **Nach der Gründung.** Den Welt-Seed der neuen Welt erzeugt der Host, in Tests kommt er aus der Fixture (Simulationskern Regel 26). Bestätigt Spielstand beide Plätze der neuen Welt und geht der Kern nach Live (Spielstand, Edge Case „neue Welt angelegt“), übernimmt Einstieg nach dem Abgleiten des Blatts (Identität, Game Feel). Ist `teil1_fertig` false, beginnt Teil 1; sonst Ruhe bei 17. Ohne Speicher beginnt Teil 1, sobald der Kern Live ist und das Blatt abgeglitten ist. (Entscheidung des Nutzers 2026-12-22) Scheitert das Schreiben, bleibt Einstieg beim Ladebildschirm mit dem Sheet „Speichern nicht möglich“ (UX-Spec `spielstand.md`, SP4, Entscheidung des Nutzers 2026-12-08) und danach dem Hinweisband; kein Bedienelement öffnet das Blatt bis zum Neuladen (Identität, Zustand Schreiben gescheitert).

**Schritte**

5. **Ein Schritt** ist ein gezeigtes Element mit einer Textkarte. Für ein Element der Karte ruft Einstieg den Zustand „Einstieg“ der Karte mit diesem Element (Abdeckung neutral und höher, Führungsring; Karte, Zustände); die Karte liefert sein Rechteck. Für ein Element der Leiste, des Hinweisbands oder eines Sheets ruft Einstieg „Hervorheben“ bei 17 (Nachzug 17); die Karte bleibt dann im Zustand „Einstieg“ ohne Ring, außer in T2-2: Dort ruft 17 mit dem Sheet den Fokus, und der letzte Ruf gilt (Karte, Zustände; Regel 10). Die Textkarte ist Knochenweiß mit Petrol-Text und liegt immer im Daumenbereich unter `daumen_oben` (17, Formulas): über der Leiste, oder bei offenem Sheet über der Knopfzeile des Sheets, sie deckend, damit die hervorgehobene Prognose-Zeile frei bleibt (UX-Spec `einstieg.md`, EI-UX-OQ-2, Entscheidung des Nutzers 2026-12-10). Sie trägt links „Überspringen“ und rechts „Weiter ›“, im letzten Schritt eines Teils statt „Weiter ›“ das Schlusswort des Teils.

   **Element im Bild.** Steht der Ausschnitt beim Beginn eines Teils in der Nahsicht, ruft Einstieg vor dessen erstem Schritt der Karte „Welt“ (Karte Regel 4: In der Übersicht liegt die ganze Welt in der Kartenfläche, ohne Ziehen). Während eines Schritts verschiebt niemand die Karte (Regel 6), also liegt jedes Element der Karte im Bild. Teil 1 nach der Gründung und nach dem Laden beginnt ohnehin in der Übersicht (Karte, Zustände: Start jedes Besuchs); der Ruf betrifft „Einstieg wiederholen“ und Teil 2 (Review 2026-11-19, Blocker 3).
6. **Eingaben.** Solange ein Schritt steht, wirken nur die Knöpfe der Textkarte. Tipps auf Karte, Leiste, Band und Sheet sind ohne Wirkung; der Querformat-Hinweis von 17 liegt trotzdem über allem. Einstieg gibt keine Kommandos an den Kern und liest nur Lesesichten.

**Teil 1**

7. **Schritte von Teil 1.** Texte sind vorläufig und gehören in die UX-Spezifikation; Werte in geschweiften Klammern kommen aus der genannten Lesesicht.

| Nr | Element | Wer zeigt | Text (vorläufig) | Quelle der Werte |
| ---- | ---- | ---- | ---- | ---- |
| 1 | Heimathafen | Karte | „{Hafen}, dein Heimathafen. Hier beginnt die Reederei {Name}.“ | Reederei-Identität `identitaet_lesen()` |
| 2 | Startlinie (eigene Linie mit kleinster `quelle`) | Karte | „Deine erste Linie: {Hafen A}–{Hafen B}. Die Ringe am Hafen zeigen den Takt.“ | Liniennetz und Takt |
| 3 | Rumpf des Startschiffs | Karte | „Dein Küstenfrachter. Er fährt die Linie hin und zurück, im Takt.“ | Schiffe und Reisen |
| 4 | Frachtpunkte am Heimathafen | Karte | „Hier wartet Fracht. Jeder Punkt steht für {teu_je_punkt} TEU.“ | Karte (`teu_je_punkt`) |
| 5 | Leiste | 17 | „Braucht dich das Netz, zeigt es hier Brennpunkte. Im Kontor: Kasse {Kasse} und Spielstand.“ | Wirtschaft und Abrechnung (Konto); Anzeigebetrag `rund_div(roh, 100)` nach Wirtschaft (Formulas, UI Requirements), also 100 000 bei `startkapital` 10 000 000; Währungszeichen offen (Wirtschaft, Open Questions) |
| 6 | Hinweisband „Probe im Browser“, nur im Tab und nicht ohne Speicher | 17 | „Im Browser bleibt dein Stand womöglich nur einige Tage. Über dieses Band ziehst du in die App um.“ | – |

   Der letzte Schritt (5 in der App, 6 im Tab) trägt „Los geht’s“. Ohne Speicher (L10) entfällt Schritt 6 auch im Tab; Teil 1 hat dann 5 Schritte, und Schritt 5 trägt „Los geht’s“, weil das Band „Speichern nicht möglich“ keinen Umzug-Weg hat (UX-Spec `einstieg.md`, EI-UX-OQ-7, Entscheidung des Nutzers 2026-12-10). Ist am Heimathafen `punkte` = 0 (weniger als `teu_je_punkt` TEU wartend; Karte Regel 10), zeigt Schritt 4 den Heimathafen als Element, mit demselben Rechteck und Ring wie Schritt 1, und dem Text „Wartet hier Fracht, stehen Punkte am Hafen. Jeder Punkt steht für {teu_je_punkt} TEU.“ (Entscheidung des Nutzers 2026-12-22, Variante B; vorher der leere Platz der Frachtpunkte)

   Für die Schritte 3 und 4 liefert die Karte Rechtecke für den Rumpf des Startschiffs und für die Frachtpunkte des Heimathafens, bei leerem Platz für den Platz der Frachtpunkte; im Zustand „Einstieg“ bleibt genau dieses Element frei (Karte, Pflichten und Zustände; Nachzug N9, Entscheidung des Nutzers 2026-11-20). Das Startschiff legt bei der Gründung ab (Investitionen und Netzstile Regel 15, Entscheidung des Nutzers 2026-12-22); Schritt 3 zeigt deshalb den fahrenden Rumpf, und der Text bleibt.
8. **Ende von Teil 1.** „Los geht’s“ oder „Überspringen“ setzt `teil1_fertig` auf true und beendet den Ruf an Karte und 17 (Abdeckung blendet in 200 ms aus, Karte, Zustände). Danach ist 17 in Ruhe.

**Teil 2**

9. **Beginn.** Steht „Was ist neu“ an oder offen (Regel 14), beginnt kein Teil. Teil 2 beginnt, sobald alle Bedingungen gelten: `teil1_fertig` true, `teil2_fertig` false, 17 in Ruhe (kein Sheet, keine Folge, kein Lauf, keine Rückkehr-Ansicht und kein Logbuch von 16; Cross-Review W16), Einstieg in Bereit (also nicht in Teil 1), kein Nachweis in Bereit (Nachweis, Zustände; dessen Folge läuft zuerst), kein Nachweis im Schließen, der Kern in Live, und die Lesesicht von Brennpunkte und Maßnahmen meldet mindestens einen nicht bearbeiteten Brennpunkt mit mindestens einer annehmbaren Maßnahme (Brennpunkte und Maßnahmen Regeln 3 und 11). Einstieg prüft das zu vier Zeitpunkten: bei jedem Eintritt in Ruhe, bei jeder Änderung der Brennpunktliste in Ruhe, am Ende von Teil 1 (Regel 8, auch nach „Einstieg wiederholen“) und wenn das Schließen eines Nachweises beendet ist (Review 2026-11-19, Blocker 2). Gezeigt wird der erste solche Brennpunkt in der Reihenfolge der Liste (Brennpunkte und Maßnahmen Regel 7).

   **Schließen abwarten.** Nachweis wechselt schon im Auslöser nach Gesehen (Nachweis, Visual/Audio, Folge Schritt 0); danach laufen noch Halten, Schließen und Kerbe auf der Karte. Ein Nachweis gilt deshalb ab dem Wechsel nach Gesehen für `einstieg_nachweis_warten_ms` als „im Schließen“. Der Wert ist die Obergrenze aus Nachweis: Halten 400 ms plus höchstens 1 600 ms ab Schritt 2 für zwei Fenster, also 2 000 ms. Bei reduzierter Bewegung zeigt Nachweis nur das Schlussbild, und die Wartezeit ist 0 ms (Nachweis, Visual/Audio). Einstieg liest `schliessen_halten_ms` und `schliessen_max_ms` (zwei Fenster) aus der Regeldatei von Nachweis (Cross-Review W3); ab dem dritten Fenster zeigt Nachweis nur das Schlussbild, die Wartezeit bleibt daher 2 000 ms und rechnet die Summe; ändert Nachweis sie, folgt die Wartezeit. Dasselbe gilt am Prüfzeitpunkt „Ende von Teil 1“ und für den Beginn von Teil 1 (Edge Cases): Steht dann ein Nachweis in Bereit oder im Schließen, beginnt kein Teil, bevor das Schließen beendet ist (Re-Review 2026-11-20, Restblocker, Option b).
10. **Schritte von Teil 2.**

| Nr | Element | Wer zeigt | Text (vorläufig) |
| ---- | ---- | ---- | ---- |
| T2-1 | Marke des Brennpunkts | Karte | je Art ein ganzer Text mit eigenem Schlüssel `ei_t2_art_<art>` (UX-Spec `einstieg.md`, Tabelle „T2-1 je Art“; EI-UX-OQ-1, Entscheidung des Nutzers 2026-12-10). Engpass: „Dein erster Brennpunkt. Eine Ecke auf der Karte heißt: hier stockt etwas. In {Hafen} ist ein Engpass.“ Die anderen Arten tragen keine Raute; bei ihnen steht statt des Satzes über die Ecke „Hier stockt etwas.“, etwa „Dein erster Brennpunkt. Hier stockt etwas. {Linie} fährt nicht im Takt.“ |
| T2-2 | Prognose-Zeile der ersten Maßnahme im Brennpunkt-Sheet | 17 | „Vor dem Bestätigen steht die Prognose: so wirkt die Maßnahme voraussichtlich. Wähle selbst, oder schließe.“ (UX-Spec `einstieg.md`, EI-UX-OQ-6, Entscheidung des Nutzers 2026-12-10) |

   „Weiter ›“ in T2-1 öffnet über 17 das Brennpunkt-Sheet dieses Brennpunkts als Ebene 1 mit Fokus, wie ein Kartentreffer; der Ruf ersetzt einen offenen Stapel (17, Edge Cases). Die Marke darf ihre Signalfarbe tragen, weil der Brennpunkt echt ist (Art Bible, Einstieg). T2-2 trägt „Verstanden“ und kein „Überspringen“. Liefert die Karte für die Marke kein Rechteck, steht T2-1 ohne Ring (Karte im Zustand „Einstieg“ ohne Element), der Text nennt den Ort, und „Weiter ›“ öffnet das Sheet trotzdem; T2-2 folgt wie sonst. T2-1 wird nie übersprungen.
11. **Ende von Teil 2.** „Verstanden“ in T2-2 oder „Überspringen“ in T2-1 setzt `teil2_fertig` auf true und beendet die Hervorhebung. Nach „Verstanden“ bleibt das Brennpunkt-Sheet offen, und der Spieler hat volle Kontrolle: Er bestätigt eine Maßnahme oder schließt das Sheet. Einstieg wählt nie eine Maßnahme und bestätigt nie.

**Fortschritt und Wiederholen**

12. **Abschnitt `einstieg`.** Der Fortschritt liegt als eigener Abschnitt im Platz, neben `verwaltung` und `messung`: `teil1_fertig` und `teil2_fertig` (je bool), Version 1. Er gehört nicht zur Prüfsumme des Simulationszustands, wohl aber zur Datenprüfsumme des Platzes (Nachzug Spielstand Regel 6). Einstieg setzt die Werte sofort im Speicher; gesichert werden sie mit dem nächsten Platz (Spielstand Regel 7). Der Abschnitt reist mit Export und Import und wird bei einer neuen Welt in deren ersten Platz übernommen, wie `messung` (Nachzug Spielstand Regel 1). Fehlt er beim Laden, legt Einstieg ihn mit false und false an.
13. **Wiederholen.** Der Kontor-Eintrag „Einstieg wiederholen“ (Nachzug 17) schließt den Stapel und zeigt Teil 1 ab Schritt 1. Gilt danach die Bedingung aus Regel 9 ohne die Anforderung `teil2_fertig` false, folgt Teil 2. Wiederholen ändert `teil1_fertig` und `teil2_fertig` nicht.

**Nach einem Update**

14. **Was ist neu** (Entscheidung des Nutzers 2026-12-23). Beim ersten Eintritt in Ruhe nach L1 zeigt Einstieg über 17 das Sheet „Was ist neu“, wenn die Version des Spiels höher ist als die im Geräte-Speicher gemerkte. Fehlt der Wert, zeigt es nur die aktuelle Version, sonst alle seitdem erschienenen, neueste oben. Die Version wird beim Öffnen gemerkt; gelingt das nicht, öffnet das Sheet nicht von selbst. Bei „leer“ (L2, L3) und bei `teil1_fertig` false merkt Einstieg die Version ohne Sheet. Bei L4 bis L10 und L12 geschieht nichts. Version und Text stehen zusammen in `assets/data/darstellung/neuigkeiten.json`; der oberste Eintrag ist die aktuelle Version. Versionen werden als Zahlen verglichen (0.10.0 ist neuer als 0.9.0). Der gemerkte Wert gehört nicht zum Spielstand und nicht zum Export (17 Regel 24). Das Sheet sendet kein Kommando, und das Spiel läuft weiter.

### States and Transitions

| Zustand | Was zu sehen ist | Übergang |
| ---- | ---- | ---- |
| Laden | Ladebildschirm (Regel 1) | → Verteilung nach dem Ergebnis von Spielstand (Regel 2): L1 → Bereit; L2 → Gründung; L3 → Anleitung; L4 bis L9 und L12 → Meldung; L10 → Gründung nach dem Sheet „Speichern nicht möglich“ |
| Anleitung | Installationsanleitung, nur Tab und leer | → Gründung mit „Im Browser probieren“ |
| Gründung | Gründungsblatt von 18 | → Wartet auf Live nach „Reederei gründen“ und Bestätigung; → vorheriger Zustand bei Abbrechen (nur wenn es eine Welt oder eine Meldung gab) |
| Meldung | Meldebildschirm oder Uhr-Rückfrage (Regel 2) | → Laden nach Neuladen oder Antwort; → Gründung über „Neue Welt“ |
| Wartet auf Live | Blatt gleitet ab, Karte | → Teil 1, wenn `teil1_fertig` false; sonst → Bereit. Schreibfehler → Ohne Speicher |
| Ohne Speicher | Nach L10: Karte mit Hinweisband „Speichern nicht möglich“; der Kern läuft weiter, jedes Spielerkommando wird mit `nicht_gesichert` abgelehnt (Spielstand, Edge Case „IndexedDB nicht verfügbar“, AC-34). Nach einem Schreibfehler der neuen Welt (Regel 4): Ladebildschirm mit Hinweisband, ohne Welt. Der Zustand heißt so, weil Spielstand einen eigenen Zustand „Gesperrt“ hat | Nach L10 → Teil 1, wenn `teil1_fertig` false (Regel 4), danach zurück nach Ohne Speicher (Entscheidung des Nutzers 2026-12-22); → Laden nur durch Neuladen |
| Teil 1 | Schritt 1 bis 5 (6 im Tab) | → Bereit nach „Los geht’s“ oder „Überspringen“; danach sofort Prüfung von Regel 9 |
| Bereit | Karte gehört 16 und 17; Einstieg prüft die Bedingungen von Teil 1 und Teil 2 | → „Was ist neu“ beim ersten Eintritt in Ruhe (Regel 14), danach zurück nach Bereit; → Teil 1 beim Eintritt in Ruhe, wenn `teil1_fertig` false (Edge Cases), oder über „Einstieg wiederholen“; → Teil 2 zu den vier Prüfzeitpunkten aus Regel 9; → Gründung über „Neue Welt“ im Menü Spielstand (Identität Regel 2) |
| Teil 2 | T2-1, T2-2 | → Bereit nach „Verstanden“ oder „Überspringen“ |

„Einstieg offen“ heißt für andere Systeme (Nachweis, Karte): Einstieg ist in Teil 1 oder Teil 2.

### Interactions with Other Systems

| System | Richtung | Was fließt | Besitzer der Schnittstelle |
| ---- | ---- | ---- | ---- |
| Spielstand (8) | liest, gibt | liest Ladeergebnis, Grund, Tab oder App, Meldungen; gibt „neue Welt“, Import-Auftrag aus der Meldung, Antwort auf die Uhr-Rückfrage; Abschnitt `einstieg` zum Sichern | Spielstand (Ladezustand), Einstieg (Abschnitt) |
| Reederei-Identität (18) | ruft, liest | öffnet das Gründungsblatt in den drei Fällen von Identität Regel 2; liest Name und Heimathafen | Identität (Blatt), Einstieg (Ablauf) |
| Karte und Netzdarstellung (15) | ruft, erhält | Ruf „Einstieg“ mit Element (Hafen, Linie, Rumpf, Frachtpunkte eines Hafens, Brennpunkt-Marke) oder ohne Element; Ende des Rufs; Karte liefert das Rechteck; Ruf „Welt“ vor dem ersten Schritt eines Teils, wenn der Ausschnitt in der Nahsicht steht (Regel 5); Rechtecke auch für Rumpf und Frachtpunkte (N9) | Karte |
| Entscheidungs-Oberfläche (17) | ruft | „Hervorheben“ für Leiste, Hinweisband, Prognose-Zeile im Brennpunkt-Sheet; Brennpunkt-Sheet öffnen (ersetzt den Stapel); liest den Zustand Ruhe; Kontor-Eintrag „Einstieg wiederholen“; Sheet „Was ist neu“ öffnen, gemerkte Version lesen und schreiben (Regel 14) | 17 (Nachzug) |
| Zeitraffer, Rückkehr, Logbuch (16) | liest | Lauf und Rückkehr-Ansicht laufen; Teil 2 wartet darauf | 16 |
| Brennpunkte und Maßnahmen (9) | liest | Brennpunktliste, bearbeitet, annehmbare Maßnahmen, Art und Ort | Brennpunkte |
| Prognose (10) | indirekt | Prognose-Zeile über 17; Einstieg liest keine Prognose | Prognose |
| Liniennetz und Takt, Schiffe und Reisen, Wirtschaft und Abrechnung | liest | Startlinie, Startschiff, Kasse für die Texte von Teil 1 | jeweils das Fachsystem |
| Investitionen und Netzstile (12) | indirekt | Startzustand (Regel 15), den Teil 1 zeigt | Investitionen |
| Nachweis (11) | liest, wird gelesen | Einstieg liest den Zustand jedes Nachweises (Bereit oder Gesehen) für Regel 9; Nachweis liest „Einstieg offen“ und hält seine Folge an | Nachweis (Zustand), Einstieg („Einstieg offen“) |
| Test-Messung | keine | Einstieg schreibt nichts in `messung`; Besuchsbeginn kommt von Spielstand | – |

## Edge Cases

Mockups: `.playwright-mcp/ei-edge-import.png`, `.playwright-mcp/ei-edge-text.png`.

**Start und Umzug**

- **If die App zum ersten Mal startet und der Spieler seinen Stand aus dem Tab mitbringen will** (Speicher leer, Tab und App getrennt): Das Gründungsblatt trägt bei leerem Speicher, in App und Tab, unter „Reederei gründen“ den Link „Spielstand importieren“. Er öffnet den Import-Sheet von Spielstand (Regel 16); gelingt der Import, lädt das Spiel neu, und die Verteilung zeigt die Karte (Entscheidung des Nutzers, 2026-11-19; Nachzug Reederei-Identität Regel 2). Bricht der Spieler den Import ab, steht wieder das Blatt.
- **If Safari den Speicher des Tabs gelöscht hat**: Spielstand meldet „leer“ (Spielstand, Edge Cases), und Einstieg zeigt wieder die Installationsanleitung. Einen Hinweis auf den Verlust gibt es nicht, weil sich die Löschung nicht von einem ersten Start unterscheiden lässt.
- **If IndexedDB fehlt** (privates Fenster, blockierter Speicher): Spielstand meldet „Speichern nicht möglich“ (Regel 2, L10). Einstieg zeigt das Sheet (UX-Spec `spielstand.md`, SP4, Entscheidung des Nutzers 2026-12-08) und danach das Gründungsblatt wie bei „leer“ (Entscheidung des Nutzers, 2026-12-06). Nach „Reederei gründen“ lebt die Welt nur im Arbeitsspeicher: Spielstand schreibt keine Plätze, der Kern läuft weiter und lehnt jedes Spielerkommando mit `nicht_gesichert` ab, und das Hinweisband bleibt bis zum Neuladen stehen (Zustand „Ohne Speicher“ mit Karte; Spielstand AC-34). Regel 4 („Scheitert das Schreiben“) gilt hier nicht, weil kein Schreiben versucht wird.
- **If ein gültiger Stand mit `teil1_fertig` false lädt** (Teil 1 abgebrochen, bevor ein Platz geschrieben war, oder Stand ohne Abschnitt `einstieg`): Teil 1 beginnt beim ersten Eintritt in Ruhe, nach Lauf, Folge und dem Schließen eines Nachweises (Regel 9, „Schließen abwarten“). Ohne diese Regel bliebe Teil 2 für immer gesperrt (Regel 2).

**Unterbrechungen**

- **If der Tab während eines Schritts versteckt wird und der Spieler zurückkehrt**: Beginnt 16 einen Lauf oder zeigt die Rückkehr-Ansicht, endet der Schritt ohne Änderung von `teil1_fertig` und `teil2_fertig`. Der Teil beginnt beim nächsten Eintritt in Ruhe wieder mit seinem ersten Schritt (Teil 2 nur, wenn die Bedingung aus Regel 9 noch gilt). Beginnt kein Lauf, steht derselbe Schritt weiter.
- **If der Kern während eines Schritts Live verlässt**: Bei Nachholen bleibt der Schritt stehen; in T2-2 zeigt 17 „Netz holt auf“ am Primärknopf (17, Zustand Gesperrt). Bei Laden mit Uhr-Rückfrage endet der Schritt, und Einstieg zeigt die Rückfrage (Zustand Meldung); die Werte bleiben unverändert.
- **If ein anderer Tab die Generation beansprucht** („woanders geöffnet“): Die Sperre von Spielstand liegt über allem, der Schritt endet, die Werte bleiben unverändert.
- **If das Gerät während eines Schritts quer gehalten wird**: Der Querformat-Hinweis von 17 liegt über allem; im Hochformat steht derselbe Schritt wieder.
- **If der Spieler das Spiel während Teil 1 schließt**: Die Werte sind nicht gesetzt; Teil 1 beginnt beim nächsten Start nach dem Eintritt in Ruhe von vorn (Edge Case oben).

**Elemente**

- **If die Karte für ein Element von Teil 1 kein Rechteck liefert** (etwa Linie aufgelöst): Einstieg überspringt diesen Schritt ohne Text und zeigt den nächsten. Ist es der letzte Schritt, endet der Teil wie mit dem Schlusswort. In der Übersicht liegt jedes vorhandene Element im Bild (Regel 5). Für T2-1 gilt Regel 10: kein Überspringen, Sheet öffnet trotzdem.
- **If am Heimathafen `punkte` = 0 ist** (weniger als `teu_je_punkt` TEU): Schritt 4 zeigt den Heimathafen mit dem Ersatztext aus Regel 7.
- **If der Brennpunkt aus T2-1 vor „Weiter ›“ verschwindet**: Der Schritt endet ohne `teil2_fertig`; Einstieg prüft Regel 9 neu und zeigt, falls vorhanden, den nächsten passenden Brennpunkt ab T2-1.
- **If der Brennpunkt nach dem Öffnen des Sheets verschwindet oder seine Maßnahme nicht mehr annehmbar ist**: Das regelt 17 am Sheet. T2-2 bleibt stehen, bis „Verstanden“ getippt ist.
- **If die Prognose der ersten Maßnahme in T2-2 noch rechnet**: 17 hebt die Zeile im Zustand des Laufs hervor; der Text bleibt gleich.
- **If im Fenster schon `eingriffe_nachweis_max` Maßnahmen liegen**: Das Sheet zeigt „Ohne eigenen Nachweis“ (Brennpunkte und Maßnahmen Regel 4). Teil 2 läuft unverändert.

**Gleichzeitigkeit**

- **If die Bedingung von Teil 2 gilt, während ein Nachweis in Bereit auf die freie Karte wartet**: Erst läuft die Folge des Nachweises (Nachweis, Zustände), danach beginnt Teil 2, sobald das Schließen beendet ist, also `einstieg_nachweis_warten_ms` nach dem Wechsel nach Gesehen (Regel 9). So sieht der Spieler kein Ergebnis, das hinter einer Abdeckung wartet.
- **If während Teil 1 ein Brennpunkt entsteht**: Teil 1 läuft zu Ende; Teil 2 beginnt am Ende von Teil 1, ohne auf eine weitere Änderung der Liste zu warten (Regel 9).
- **If „Einstieg wiederholen“ gewählt wird und kein passender Brennpunkt besteht**: Nur Teil 1 läuft; danach Ruhe.
- **If eine neue Welt angelegt wird, während beide Teile fertig sind**: Kein Teil läuft; die Werte reisen mit in den ersten Platz (Regel 12).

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

- **If die Textgröße des Systems nicht lesbar ist und der Spieler beim ersten Start noch nichts eingestellt hat**: Ladebildschirm, Anleitung, Gründungsblatt und Teil 1 laufen mit 100 %, weil das Kontor erst nach der Gründung erreichbar ist. Stellt der Spieler danach in „Darstellung“ eine größere Stufe ein, gilt sie sofort auch für eine stehende Textkarte und für „Einstieg wiederholen“. Die Stufe liegt im Geräte-Speicher, nicht im Abschnitt `einstieg`; Export, Import und „Neue Welt“ ändern sie nicht.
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
| Liniennetz und Takt (3), Schiffe und Reisen (5), Wirtschaft und Abrechnung (7) | weich | Startlinie, Startschiff, Kasse für die Texte von Teil 1 | Approved; alle drei nennen Einstieg (Schiffe seit N7) |
| Investitionen und Netzstile (12) | weich | Startzustand (Regel 15), den Teil 1 zeigt | Approved; nennt Einstieg |
| Prognose (10) | indirekt | Prognose-Zeile über 17 | Approved; nennt Einstieg (weich) |
| Simulationskern (1) | indirekt | Zustand Live, Uhr-Rückfrage über Spielstand | Approved |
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
| N8 | Art Bible | Abschnitt 2, Einstieg: „nichts wird abgefragt“ um „außer der Gründung“ ergänzen (schon von Identität offen) |

## Visual/Audio Requirements

`art-director`-Linse angewendet (Lean-Modus; der Ring ist der Träger des Einstiegs). Mockup: `.playwright-mcp/ei-visual.png`. Grundlage: Art Bible, Abschnitt 2 „Einstieg (Onboarding)“ und „Speicher-Warnung im Tab“.

**Abdeckung.** Petrol-Grund `#0C3440` mit 82 % Deckkraft (Entscheidung des Nutzers, 2026-11-19) auf den Ebenen der Karte, neutral ohne Freistellung, weicher Rand 6 dp: Die Deckkraft steigt vom Rand des gezeigten Elements selbst (0 %) linear über 6 dp auf volle 82 %; Fremdes innerhalb des Rechtecks bleibt abgedeckt. Der Ring steht 6 dp außerhalb des Rechtecks und liegt damit überall auf voller Abdeckung (Entscheidung des Nutzers 2026-12-22; UX-Spec `einstieg.md`, EI-UX-OQ-17). Der Fokus (Brennpunkte und Maßnahmen) behält 16 dp. 82 % liegt über den 70 % von Fokus und Linienfilter, damit sich Einstieg von einem Brennpunkt unterscheidet (Art Bible, Tabelle „Unterscheidung auf einen Blick“: abgedeckt, lokal mittel). Freigestellt ist nur das gezeigte Element mit dem Ring; ein Element der Leiste oder des Bands liegt ohnehin über der Abdeckung.

**Führungsring** (Karte Ebene 14; Form legt dieses GDD fest, Karte Visual). Ein offener Bogen in Knochenweiß `#ECE4D4`, Linienstärke 2 dp, Lücke 60° oben rechts, 6 dp Abstand zum Rechteck des Elements. Um einen Hafen oder Rumpf ist er ein Kreis, um eine Linie oder Frachtpunkte ein Oval um das Rechteck. Die offene Form unterscheidet ihn von Taktringen (geschlossen) und vom Prognose-Bogen (Messing) (Entscheidung des Nutzers, 2026-11-19). Auf Leiste, Hinweisband und Sheet-Zeile hebt 17 hervor: derselbe Knochenweiß-Umriss mit 2 dp im Radius des Elements, geschlossen, weil Pillen und Band keine Kreise sind.

**Textkarte.** Knochenweiß-Fläche mit Petrol-Text, Radius 12 dp, Text 15 sp, Titel fett; „Weiter ›“ fett rechts, „Überspringen“ normal links, beide mindestens 44 × 44 dp. Ladebildschirm: Petrol-Grund, Schriftzug „Ocean Trade Dominion“ in Knochenweiß, gesperrt gesetzt. Installationsanleitung, Meldebildschirm und Uhr-Rückfrage sind Sheets von 17 (Petrol-Hoch mit Knochenweiß-Text). Destruktive Aktionen („Neue Welt“) tragen den Umriss-Knopf ohne Zinnober (Art Bible, Abschnitt 4).

**Farbe.** Keine Signalfarbe in Teil 1, Anleitung und Ladebildschirmen. In T2-1 trägt die Marke ihr Zinnober und in T2-2 die Prognose-Zeile ihr Messing, weil beide echt sind (Art Bible, Einstieg). Das Hinweisband bleibt Petrol-Hoch mit Umriss-Icon, nie Zinnober.

**Bewegung.** Abdeckung ein in 200 ms (Karte); der Ring blendet danach in 150 ms ein; die Textkarte fährt in 150 ms von unten ein. Beim Schrittwechsel blendet der Ring in 200 ms vom alten zum neuen Element über, und der Text tauscht ohne Bewegung. Am Ende blendet die Abdeckung in 200 ms aus. Kein Pulsieren, kein Federn, keine Bewegung im Stand. Reduzierte Bewegung (Schalter Kontor → „Darstellung“, Vorgabe „System“; Entscheidungs-Oberfläche, Visual/Audio; `design/accessibility-requirements.md`, BF3 B): alles sofort im Endzustand.

**Audio.** Im MVP spielt Einstieg keine Töne und nutzt keine Haptik, wie 17. Es meldet die Signale „Schritt gezeigt“ und „Teil beendet“, damit das spätere Audio-System (26) sie aufgreifen kann.

**Assets.** Keine eigenen Bilder. Das Teilen-Symbol der Anleitung ist ein Umriss-Icon im Stil von Art Bible Abschnitt 7 (noch nicht ausgearbeitet).

## Game Feel

Gefühl: ein Lotse, der zeigt und wartet. Nichts drängt, nichts läuft von allein weiter.

| Ziel | Wert | Messung |
| ---- | ---- | ---- |
| „Weiter ›“ bis neuer Schritt | Überblendung beginnt im nächsten Bild nach Finger hoch (höchstens 16 ms bei 60 Bildern/s) | Bildaufnahme am Referenzgerät |
| Kein Selbstlauf | Ein Schritt bleibt stehen, bis der Spieler tippt; kein Zeitgeber | Test: Schritt steht nach 10 min unverändert |
| T2-1 „Weiter ›“ bis Sheet | Sheet beginnt höchstens 33 ms danach, wie nach einem Kartentreffer (17, Game Feel) | Zeitstempel gegen erstes Bild |
| Teil 1 Dauer | ohne Lesen unter 10 s, mit Lesen etwa 30 bis 45 s (5 bis 6 Schritte) | Richtwert ohne Kriterium; Zeitnahme nebenbei im Playtest von AC-24 |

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
| Textkarte | Schritte von Teil 1 und Teil 2 | Titel, höchstens drei Sätze (Entscheidung des Nutzers 2026-12-10 (EI-UX-OQ-1), Abgleich UX-Review) | „Überspringen“, „Weiter ›“ beziehungsweise Schlusswort |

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
| Regel 7 | `design/gdd/investitionen-und-netzstile.md` Regel 15; `design/gdd/fracht-und-nachfrage.md` Formulas (Startlinie Hamburg–Rotterdam); `design/registry/entities.yaml` `startkapital`, `teu_je_punkt` | Startzustand, Werte der Texte | vorhanden (Approved) |
| Regel 10; T2-2 | `design/gdd/prognose.md` Dependencies | Prognose-Zeile über 17 | vorhanden (Approved); Nachzug N5 eingearbeitet |
| Regel 9; States „Einstieg offen“; Edge Case Nachweis | `design/gdd/nachweis.md` Zustände Bereit und Gesehen, Visual/Audio, Folge Schritt 0 | Nachweis wartet auf freie Karte | vorhanden (Approved); Nachzug N6 eingearbeitet |
| Edge Case Safari-Löschung | `design/gdd/test-messung.md` Edge Cases; Testprotokoll | Test läuft in der App | vorhanden (Approved) |
| Overview, Regel 3, Visual/Audio | `design/art/art-bible.md` Abschnitt 2 „Einstieg (Onboarding)“, „Speicher-Warnung im Tab“, Tabelle „Unterscheidung“; Abschnitt 4 | Textkarte, Ring, Abdeckung, keine Signalfarbe, Umriss-Knopf | vorhanden; Nachzug N8 eingearbeitet („außer der Gründung“) |
| Overview, Regel 3 | `design/gdd/game-concept.md` Onboarding curve, MVP-Punkte 9 und 10, Web-Speicher, Install-Aufforderung NOT SOURCEABLE | zwei Teile, Installation, Tab als Probe | vorhanden |
| Regel 3 | `prototypes/simulationskern-spike3-2026-11-09/SPIKE-NOTE.md` | `display-mode: standalone`, getrennte Speicher, `persist()` | vorhanden |

## Acceptance Criteria

Mockup: `.playwright-mcp/ei-ac.png`.

`qa-lead`-Linse angewendet (Lean-Modus, Abschnitt mit hohem Risiko). Formulas entfällt (keine eigene Zahlenregel), daher stammen die Kriterien aus Detailed Design und Edge Cases. Fakes: `FAKE_SPIELSTAND` (Ladeergebnis, Grund, Tab oder App, verzögerte Bestätigungen), `FAKE_KARTE` (Rufe, Rechteck oder keines), `FAKE_17` (Zustand, Rufe), `FAKE_BRENNPUNKTE` (Liste). Logic-Kriterien laufen automatisiert in `tests/unit/einstieg/`, Integration in `tests/integration/einstieg/`; jedes UI-Kriterium braucht einen Screenshot in `production/qa/evidence/`.

**Start und Verteilung**

- **AC-1** (UI, Regel 1) **GIVEN** `FAKE_SPIELSTAND` meldet sein Ergebnis erst nach 2 s, **WHEN** das Spiel startet, **THEN** steht der Ladebildschirm mit „Ocean Trade Dominion“ ohne Bedienelement, und Screenshots nach 0,5 s und 1,5 s sind pixelgleich.
- **AC-2** (Logic, Regel 2) **GIVEN** `FAKE_SPIELSTAND`, **WHEN** er nacheinander die Ergebnisse L1 bis L10 und L12 aus Regel 2 meldet, jedes mit „beide“ einmal im Tab und einmal in der App, **THEN** zeigt Einstieg je Fall genau den Bildschirm und Zustand der Zeile. „Neue Welt“ steht genau bei L4, L5 und L6; L6 bietet Rohexport statt Export; L9 hat kein „Ja“; L12 hat nur „Neu laden“; L10 zeigt das Sheet „Speichern nicht möglich“ und danach das Gründungsblatt.
- **AC-3** (UI, Regel 3) **GIVEN** Chromium ohne Emulation von `display-mode: standalone` und ein leerer Speicher, **WHEN** das Spiel startet, **THEN** steht die Installationsanleitung mit drei Schritten und genau einem Knopf „Im Browser probieren“; ein Tipp darauf öffnet das Gründungsblatt. Mit einem User-Agent ohne iOS steht der allgemeine Text; dieser Teil gilt erst nach der ADR zu OQ-1. Auf dem iPhone im Safari-Tab wird dasselbe von Hand geprüft.
- **AC-4** (Integration, Regel 4) **GIVEN** `FAKE_SPIELSTAND` bestätigt die beiden Plätze einer neuen Welt mit 1 s Verzug und `teil1_fertig` ist false, **WHEN** der Spieler gründet, **THEN** erscheint vor der zweiten Bestätigung kein Schritt und danach Schritt 1. Mit `teil1_fertig` true ist 17 danach in Ruhe. Scheitert das Schreiben, steht der Ladebildschirm mit „Speichern nicht möglich“, und kein Bedienelement öffnet das Blatt.

**Schritte und Teil 1**

- **AC-5** (Logic, Regeln 5 und 6) **GIVEN** Schritt 1 steht, **WHEN** auf Karte, Leiste und Hinweisband getippt wird, **THEN** erhalten Karte und 17 keinen Treffer und keinen Ruf; `FAKE_KARTE` hat genau einen Ruf „Einstieg“ mit dem Element Hafen 1 erhalten. In Schritt 5 erhält `FAKE_17` „Hervorheben“ für die Leiste, und die Karte steht im Zustand „Einstieg“ ohne Element.
- **AC-6** (UI, Regel 5) **GIVEN** das Referenzbild 390 × 844 dp, **WHEN** jeder Schritt von Teil 1 und Teil 2 steht, **THEN** liegt die Oberkante jedes Knopfs der Textkarte unter `daumen_oben`, auch in T2-2 bei offenem Sheet, wo die Textkarte über der Knopfzeile des Sheets liegt und sie deckt (EI-UX-OQ-2, Entscheidung des Nutzers 2026-12-10).
- **AC-7** (Logic, Regel 7) **GIVEN** eine neue Welt mit dem Namen „Nordlicht“ in der App, **WHEN** Teil 1 mit „Weiter ›“ durchlaufen wird, **THEN** zeigt er genau die Elemente Hafen 1, Linie mit kleinster `quelle`, Rumpf des Startschiffs, Frachtpunkte von Hafen 1 und Leiste; Schritt 1 nennt „Hamburg“ und „Nordlicht“, Schritt 5 die Kasse 100 000 (Anzeigebetrag von `startkapital` 10 000 000, Regel 7), und Schritt 5 trägt „Los geht’s“. Im Tab folgt Schritt 6 mit dem Hinweisband, und erst er trägt „Los geht’s“.
- **AC-8** (Logic, Regel 8) **GIVEN** Teil 1 bei Schritt 2, **WHEN** „Überspringen“ getippt wird, **THEN** ist `teil1_fertig` true, es folgt kein weiterer Schritt, `FAKE_KARTE` erhält das Ende des Rufs, und 17 ist in Ruhe. Dasselbe gilt für „Los geht’s“ im letzten Schritt.

**Teil 2**

- **AC-9** (Logic, Regel 9) **GIVEN** alle Bedingungen aus Regel 9 gelten, **WHEN** je eine davon einzeln falsch gesetzt wird (`teil1_fertig` false, `teil2_fertig` true, 17 in Folge, Lauf, Einstieg in Teil 1 nach „Einstieg wiederholen“, Nachweis in Bereit, Kern in Nachholen, kein Brennpunkt, Brennpunkt bearbeitet, keine annehmbare Maßnahme), **THEN** beginnt Teil 2 nicht; mit allen wahren beginnt er. **GIVEN** alle Bedingungen außer „kein Nachweis in Bereit“ und 17 bleibt in Ruhe, **WHEN** der Nachweis nach Gesehen wechselt, **THEN** beginnt Teil 2 nicht vor Ablauf von `einstieg_nachweis_warten_ms` (2 000 ms) und dann ohne neuen Eintritt in Ruhe; bei reduzierter Bewegung sofort. **GIVEN** ein Nachweis wird während Teil 1 Bereit, **WHEN** Teil 1 endet, **THEN** beginnt Teil 2 erst nach dessen Folge und Schließen. **GIVEN** während Teil 1 meldet die Liste einen passenden Brennpunkt, **WHEN** Teil 1 endet, **THEN** beginnt Teil 2 ohne weitere Änderung der Liste.
- **AC-10** (Logic, Regel 9) **GIVEN** `FAKE_BRENNPUNKTE` meldet zwei Brennpunkte, der erste ohne annehmbare Maßnahme, **WHEN** 17 nach Ruhe wechselt, **THEN** zeigt T2-1 die Marke des zweiten. **GIVEN** Ruhe ohne Brennpunkt, **WHEN** die Liste einen passenden Brennpunkt meldet, **THEN** beginnt Teil 2 ohne Wechsel des Zustands von 17.
- **AC-11** (Integration, Regeln 10 und 11) **GIVEN** T2-1 steht (17 in Ruhe, Regel 9), **WHEN** „Weiter ›“ getippt wird, **THEN** öffnet das Brennpunkt-Sheet dieses Brennpunkts als Ebene 1 mit Fokus, und 17 hebt die Prognose-Zeile der ersten Maßnahme hervor. **WHEN** „Verstanden“ getippt wird, **THEN** ist `teil2_fertig` true, das Sheet bleibt offen, und der Kern hat in Teil 2 kein Kommando erhalten.

**Fortschritt und Wiederholen**

- **AC-12** (Logic, Regel 12) **GIVEN** zwei sonst gleiche Plätze, einmal mit `teil1_fertig` und `teil2_fertig` false, einmal true, **WHEN** die Prüfsummen gerechnet werden, **THEN** ist die Prüfsumme des Simulationszustands gleich und die Datenprüfsumme des Platzes verschieden. Ein Export mit true und true bringt beim Import true und true; eine neue Welt übernimmt die Werte; ein Platz ohne Abschnitt `einstieg` lädt mit false und false.
- **AC-13** (Logic, Regel 13) **GIVEN** beide Werte true, **WHEN** „Einstieg wiederholen“ getippt wird, **THEN** schließt der Stapel, Teil 1 beginnt bei Schritt 1, danach folgt Teil 2 genau dann, wenn ein passender Brennpunkt besteht; beide Werte bleiben true.

**Edge Cases**

- **AC-14** (Integration, Edge Case Umzug) **GIVEN** die App mit leerem Speicher, **WHEN** das Spiel startet, **THEN** trägt das Gründungsblatt „Spielstand importieren“. Ein gültiger Block führt nach dem Neuladen zur Karte; Abbrechen im Import-Sheet führt zurück zum Blatt.
- **AC-15** (Logic, Edge Case `teil1_fertig` false) **GIVEN** ein gültiger Stand ohne Abschnitt `einstieg` und eine Abwesenheit über `lauf_min_s`, **WHEN** das Spiel startet, **THEN** läuft zuerst der Lauf von 16 und die Folge von 17, danach beginnt Teil 1 bei Schritt 1.
- **AC-16** (Logic, Edge Case Unterbrechung) **GIVEN** Teil 1 bei Schritt 3, **WHEN** der Tab versteckt wird und 16 bei der Rückkehr einen Lauf beginnt, **THEN** endet der Schritt, beide Werte bleiben false, und beim nächsten Eintritt in Ruhe beginnt Teil 1 bei Schritt 1. Beginnt kein Lauf, steht Schritt 3 weiter.
- **AC-17** (Logic, Edge Cases Elemente; Regeln 5 und 10) **GIVEN** `FAKE_KARTE` liefert für die Linie kein Rechteck, **WHEN** Schritt 1 mit „Weiter ›“ endet, **THEN** folgt Schritt 3. **GIVEN** am Heimathafen warten 0 TEU und in einem zweiten Lauf 100 TEU (`punkte` = 0, unter `teu_je_punkt` 120), **WHEN** Schritt 4 erscheint, **THEN** zeigt er in beiden Läufen den Ersatztext, und der Ruf „Einstieg“ nennt den Heimathafen als Element. **GIVEN** T2-1 und `FAKE_KARTE` liefert für die Marke kein Rechteck, **WHEN** T2-1 erscheint und „Weiter ›“ getippt wird, **THEN** steht die Textkarte ohne Ring, und danach öffnet das Sheet mit T2-2. **GIVEN** der Ausschnitt steht in der Nahsicht, **WHEN** Teil 2 beginnt, **THEN** hat `FAKE_KARTE` vor dem Ruf „Einstieg“ den Ruf „Welt“ erhalten.
- **AC-18** (Logic, Edge Case Brennpunkt verschwindet) **GIVEN** T2-1 steht, **WHEN** der Brennpunkt vor „Weiter ›“ aus der Liste fällt, **THEN** endet der Schritt, `teil2_fertig` bleibt false, und Teil 2 beginnt mit dem nächsten passenden Brennpunkt ab T2-1 oder gar nicht.
- **AC-19** (Integration, Edge Case Nachweis) **GIVEN** ein Nachweis in Bereit und die Bedingung von Teil 2, **WHEN** 17 nach Ruhe wechselt, **THEN** läuft zuerst die Folge des Nachweises bis Gesehen und das Schließen bis zur Kerbe; Teil 2 beginnt erst nach dem Schließen, und ein Screenshot beim Beginn von T2-1 zeigt die geschlossene Linie mit Kerbe unter der Abdeckung, nicht die Strichelung.
- **AC-20** (Logic, Edge Cases Unterbrechungen) **GIVEN** ein Schritt steht, **WHEN** der Kern nach Laden mit Uhr-Rückfrage wechselt beziehungsweise ein anderer Tab die Generation beansprucht, **THEN** endet der Schritt, die Rückfrage beziehungsweise die Sperre steht, und beide Werte sind unverändert.
- **AC-21** (UI, Edge Case Querformat) **GIVEN** Schritt 2 steht, **WHEN** das Gerät quer und wieder hoch gehalten wird, **THEN** liegt quer der Hinweis von 17 über allem, und hoch steht wieder Schritt 2.

**Was ist neu** (Regel 14)

- **AC-26** (Logic, Regel 14) **GIVEN** die Version des Spiels ist 0.3.0 und L1 mit `teil1_fertig` true, **WHEN** 17 zum ersten Mal in Ruhe ist, **THEN** zeigt das Sheet ohne gemerkten Wert nur 0.3.0, mit gemerkter 0.1.0 die Versionen 0.3.0 und 0.2.0 in dieser Reihenfolge, und mit gemerkter 0.3.0 oder 0.4.0 erscheint es nicht. Bei einer Version 0.10.0 und gemerkter 0.9.0 erscheint es.
- **AC-27** (Logic, Regel 14) **GIVEN** eine Version ohne gemerkten Wert, **WHEN** L2, L3 oder L1 mit `teil1_fertig` false eintritt, **THEN** ist die Version gemerkt, und kein Sheet erscheint. Bei L4 bis L10 und L12 ist nichts gemerkt, und kein Sheet erscheint.
- **AC-28** (Integration, Regeln 9 und 14) **GIVEN** L1 mit einer Abwesenheit über `lauf_min_s` und eine neue Version, **WHEN** Lauf, Rückkehr und Folge enden, **THEN** öffnet das Sheet erst danach, der Wert ist beim Öffnen gemerkt, und solange es offen ist, beginnt weder Teil 1 noch Teil 2. Nach dem Schließen gilt Regel 9 wie sonst. Der Kern hat kein Kommando erhalten.
- **AC-29** (Logic, Regel 14) **GIVEN** der Geräte-Speicher nimmt die Version nicht an, **WHEN** 17 zum ersten Mal in Ruhe ist, **THEN** öffnet das Sheet nicht von selbst; aus dem Kontor öffnet es.

**Querschnitt**

- **AC-22** (Integration, Regel 6) **GIVEN** zwei Läufe derselben neuen Welt mit gleichem Seed über 48 Spielstunden, einer mit Teil 1 und Teil 2 und Wiederholen, einer ohne Einstieg, **WHEN** beide enden, **THEN** sind die Prüfsummen des Simulationszustands gleich und das Kommando-Log ist gleich.
- **AC-23** (UI, Belege) **GIVEN** das Referenzbild, **WHEN** jeder Bildschirm erscheint, **THEN** liegt je ein Screenshot von Ladebildschirm, Anleitung, Meldung, Uhr-Rückfrage, Blatt mit Import-Link, Schritten 1 bis 6, T2-1 und T2-2 in `production/qa/evidence/`, im Tab und in der App, jeweils auf dem iPhone von Hand bestätigt.
- **AC-24** (Playtest) **GIVEN** fünf Personen, die das Spiel nicht kennen, **WHEN** sie Teil 1 beendet haben, **THEN** können mindestens vier ohne Hilfe sagen, wofür Frachtpunkte und die Pille „Brennpunkte“ stehen; nach Teil 2 können mindestens vier sagen, was die Prognose-Zeile vor dem Bestätigen zeigt.
- **AC-25** (UI, Barrierefreiheit „Textgröße, Ersatzweg“, Edge Cases Textgröße; Nutzerentscheidung 2026-12-14) **GIVEN** ein Fake der Plattform ohne lesbare Textgröße des Systems, ein leerer Geräte-Speicher und das Referenzbild 390 × 844, **WHEN** Teil 1 bei Schritt 1 steht, **THEN** misst der Text der Textkarte 15 sp (100 %). **WHEN** in Kontor → „Darstellung“ das Feld „Textgröße“ auf 200 % gestellt und „Einstieg wiederholen“ getippt wird, **THEN** misst der Text 30 sp, die Oberkante jedes Knopfs der Textkarte liegt unter `daumen_oben`, überlanger Text scrollt in der Karte, und `teil1_fertig` und `teil2_fertig` sind unverändert. Nach „Neue Welt“ gilt weiter 200 %. Screenshot `ei-textgroesse-200.png` in `production/qa/evidence/`.

**Lücken nach der QA-Linse:** keine Regel ohne Kriterium. Nicht automatisch prüfbar sind die Wirkung des Lotsen-Tons und die Install-Quote im Tab; die zweite steht als Frage in Open Questions.

## Open Questions

| Nr | Frage | Besitzer | Bis |
| ---- | ---- | ---- | ---- |
| OQ-1 | Erkennt der Godot-Web-Export iOS Safari zuverlässig, um zwischen iOS-Text und allgemeinem Text der Anleitung zu wählen? Kein Engine-Beleg: `docs/engine-reference/godot/modules/` hat keine `core.md`, und der Weg über den Browser ist NOT SOURCEABLE. | `technical-director` (ADR) | vor `/create-epics` |
| OQ-2 | Android: Bietet Chrome eine Install-Aufforderung (`beforeinstallprompt`), und soll die Anleitung sie nutzen? Ungeprüft (Spielstand OQ Android). | `ux-designer` mit Spike | Prüfpunkt A |
| OQ-3 | Wie viele Tab-Spieler installieren nach der Anleitung? Nicht automatisch messbar (Messung läuft im Spielstand, Tab und App getrennt). | `qa-lead` (Playtest-Frage) | Prüfpunkt C |
| OQ-4 | Wie lange dauert es in der Startwelt bis zum ersten Brennpunkt mit annehmbarer Maßnahme? Bestimmt, ob Teil 2 im zweiten oder erst in einem späteren Besuch kommt. | `systems-designer` (Golden-Run-Messung) | vor Prüfpunkt A |
| OQ-5 | Reicht die Lücke von 60° oben rechts bei dichten Hafenlagen, oder muss sie zur freien Seite zeigen (`namen_seite` der Karte)? | `art-director` am Gerät | Vertical Slice |
| OQ-6 | Nachzüge N1 bis N8 in den anderen GDDs einarbeiten (Dependencies). Erledigt am 2026-11-19 (Entscheidung des Nutzers, alle acht eingearbeitet). | Nutzer mit Claude | erledigt |
| OQ-7 | Nachzug N9 an der Karte: Rechtecke und Freistellung für Rumpf und Frachtpunkte (Regel 7)? Erledigt: freigegeben vom Nutzer („Ja, N9 eintragen“) und eingearbeitet. | Nutzer | erledigt |
| OQ-8 | Soll ein geladener Stand ohne Abschnitt `einstieg`, aber mit gespielter Zeit (Import oder Migration eines alten Stands), als `teil1_fertig` und `teil2_fertig` true gelten, statt Teil 1 und „Dein erster Brennpunkt“ zu zeigen (Regel 12; Review-Empfehlung 11)? | `game-designer` | vor `/create-epics` |
| OQ-9 | Beendet ein Hinweisband mit Aktion („Speicher voll“) einen laufenden Schritt, damit der Export erreichbar bleibt (Regel 6; Review-Empfehlung 10)? | `ux-designer` | UX-Spec |
