# Entscheidungs-Oberfläche

> **Status**: Approved (Re-Review vom 2026-11-19, Rest-Blocker danach behoben, vom Nutzer am 2026-11-19 freigegeben; Nachzug UX-Review 2026-12-09, vom Nutzer freigegebene Entscheidungen UR2, UR4, UR7, UR8, UR9, UR12, UR14; Entscheidungen des Nutzers 2026-12-09 UR16, UR17, UR18, UR19)
> **Author**: Nutzer + Claude (`/design-system`)
> **Last Updated**: 2026-12-24 (Regel 26: Zeitzeile weicht in der Eröffnung der Kopfzeile von Einstieg; neue Regel 27 „Ziel von Einstieg“; Zustand Ruhe, Interactions, Dependencies, Edge Case, AC-50, AC-51; Entscheidung des Nutzers 2026-12-24, neuer Einstieg); zuvor 2026-12-23 (Regel 25: Schriften auf der Karte bleiben fest, Entscheidung des Nutzers 2026-12-23); zuvor 2026-12-23 (Regel 8: Kontor-Eintrag und Sheet „Was ist neu“; Regel 24: gemerkte Version; zehn Kontor-Einträge in Regel 1, `sheet_oben`, Edge Case, AC-5, AC-8; Entscheidung des Nutzers 2026-12-23); zuvor 2026-12-22 (Zeitzeile oben, Entscheidung des Nutzers 2026-12-22: Regel 26, AC-49); zuvor 2026-12-22 (Entscheidung des Nutzers 2026-12-22: Regel 17, Knopf „Zur Linie“ im Sheet mit den Ergebniskarten); zuvor 2026-12-21 (Nachzug zu Karte Regel 15, Entscheidung des Nutzers 2026-12-21: Regel 17 Treffer Kerbe öffnet das Sheet mit den Ergebniskarten); zuvor 2026-12-11 (Nachzug ADR-Ergänzungen vor Accepted, Entscheidungen des Nutzers 2026-12-11: Regel 15 Sonderfall Bestätigen, ein Bestätigen ergibt genau einen neuen Lauf (ADR-0006 §2)); zuvor 2026-12-10 (Nachzug UX-Spec `einstieg.md`, Entscheidung des Nutzers 2026-12-10 (EI-UX-OQ-14): Regel 21 ergänzt, solange keine Welt angelegt oder geladen ist, bewirkt ein Tipp auf ein Band nichts); zuvor am selben Tag (Nachzug UX-Spec `einstieg.md`, EI-UX-OQ-5, Entscheidung des Nutzers 2026-12-10: Regel 1 nennt das Namensfeld des Gründungsblatts als Ausnahme über `daumen_oben`); zuvor 2026-12-09 (UR19: Kopf wächst auf 320 × 568 um 24 dp, damit die N18-Warnung ganz sichtbar ist, Regel 10 und Edge Case Kopf; zuvor Registry-Nachzug: `zeile_h` 60 für die zweizeiligen Einträge der Brennpunktliste aus UR17, Sichtfläche der Liste in `bedien_h` (BP-OQ-11 c); AC-47 Systemgeste im Abrechnungsbogen der Folge wie „Weiter“ (UR18); zuvor 2026-12-09 (Entscheidungen des Nutzers 2026-12-09 zu den offenen Punkten nach Commit 9627655b: Regel 10 Sprung des Kopfs auf die N18-Warnung, wenn auch „Ohne eigenen Nachweis“ steht und der Platz nicht reicht (UR16); `liste_min` ist die Höhe des jeweiligen Eintrags in Regel 7, Variablen `daumen_oben` und `bedien_h`, AC-3 (UR17); Systemgeste im Bogen der Folge wie Griff und „Weiter“ in Regel 18 und Edge Cases (UR18, KO-OQ-9); Edge Case „Kern nicht Live“ und AC-17 mit „wird gerechnet“ (BP-OQ-11 b); Regel 13 Wortlaut Hafenwahl nur über die Karte (UR12, E8); Kontrastspanne 5,25:1 bis 11,64:1 in Visual/Audio und UI Requirements (Art Bible); zuvor 2026-12-09 (Nachzug UX-Review 2026-12-09, `design/ux/reviews/`: Feld „Bewegung reduzieren“ und Schreibfehler des Geräte-Speichers in Regel 8, Regel 24, Visual/Audio, Game Feel, UI Requirements, AC-46 (UR2, UR4, KO-OQ-7); Regel 1 Kontor mit 9 Einträgen (KO-OQ-11); Regel 5 Wortlaut zur verworfenen Wahl beim Bestätigungsstreifen (Z3, PN-OQ-9); Regel 10 und `kopf_h` Reihenfolge der Kopf-Lesezeilen und Sprung des Kopfs (UR8, UR9, UR14; BP-OQ-11 d, PN-OQ-12); Regel 19 Hafenwahl ohne „entfernen“ (UR12, IV-OQ-6); Bewegung und Game Feel Nachrücken und Druckzustand Listeneintrag (UR7); `liste_min` 60 im Brennpunkt-Sheet und AC-3 (BP-OQ-11 a); Formel `pille_b` Wortlaut (`hauptbildschirm.md`); AC-1 Untergrenze); zuvor 2026-12-08 (Nachzüge aus `design/accessibility-requirements.md` und `design/ux/interaction-patterns.md`: Kontor-Eintrag und Sheet „Darstellung“, Schalter für reduzierte Bewegung (BF3 B), Tastatur im Gründungsblatt (E7, PB-OQ-1), neue Regel 24 zu Geräte-Einstellungen, Kontor mit 9 Einträgen in Formel, Edge Case, AC-5, AC-8, AC-18, neues AC-46); zuvor 2026-12-08 (Nachzüge aus den UX-Specs hauptbildschirm, brennpunkt, panels, kontor, investieren, spielstand: Regeln 1, 7, 8, 10, 11, 12, 13, 16, 19, 21, Formeln `daumen_oben`, `bedien_h`, `sheet_oben`, `bogen_oben`, Edge Cases, ACs; Entscheidungen des Nutzers 2026-12-06 bis 2026-12-08); zuvor 2026-12-06 (Regel 10: Ort der Nachweis-Warnung nach Mockup, freigegeben vom Nutzer); zuvor 2026-12-06 (Folge-Änderungen aus ADR-0001 bis ADR-0008, freigegeben vom Nutzer); zuvor 2026-11-22 (Warnungen aus dem Cross-Review: W15, A4, I1, I6, I8); zuvor 2026-11-19
> **Last Verified**: 2026-11-17
> **Implements Pillar**: Säule 2 (Tiefe in einfacher Hand); Säule 3 (Jeder Eingriff zeigt sich)

## Summary

Die Entscheidungs-Oberfläche ist der Ort, an dem der Spieler eingreift: eine Leiste mit drei Knöpfen, Sheets im Daumenbereich und höchstens drei Maßnahmen je Screen, jede mit der Prognose als Wort. Sie liest nur Lesesichten und sendet Kommandos an den Kern.

> **Quick reference** — Layer: `Presentation` · Priority: `MVP` · Key deps: `Simulationskern, Karte und Netzdarstellung, Brennpunkte und Maßnahmen, Prognose, Liniennetz und Takt, Schiffe und Reisen, Engpass und Grundsätze, Investitionen und Netzstile, Wirtschaft und Abrechnung, Spielstand`

## Overview

Mockup: `.playwright-mcp/eo-overview.png`.

Die Entscheidungs-Oberfläche ist alles, was der Spieler außer der Karte anfasst: die Leiste am unteren Rand, die Sheets, Panels und Blätter darüber und die Hinweise am Bildrand. Sie ist der einzige Ort, an dem Spielerkommandos entstehen. Sie liest die Lesesichten der Fachsysteme und die Prognose über `LesesichtPort`, dazu den Kern-Status über `kern_status()`, nie Kernzustand selbst (Entscheidung des Nutzers, 2026-11-08; ADR-0007). Jedes Kommando prüft sie vor der Anzeige mit `kommando_pruefen` und schickt es erst nach dem Bestätigen über `KommandoPort` ab. Sie ist die einzige Darstellungskomponente mit Zugriff auf diesen Port. Die Karte meldet ihr, was getroffen wurde; die Oberfläche entscheidet, was sich öffnet, und ruft die Karte für Nah oder Welt, Fokus, Linienfilter und Hafenauswahl. Wortlaute und Ablehnungstexte gehören den Fachsystemen. Dieses GDD legt Ort, Reihenfolge, Erreichbarkeit und Ablauf fest, dazu die Zahl N aus dem Design-Test von Säule 2.

Für den Spieler heißt das: Jeder Eingriff, vom Takt bis zum Kredit, liegt im unteren Drittel des Hochformats und ist mit einem Daumen erreichbar, ohne Tastatur und ohne Suchen. Ein Besuch von 3 bis 10 Minuten führt über die Leiste zu den höchstens drei Brennpunkten. Vor dem Bestätigen steht die Prognose als Wort, und der Besuch endet, wenn alles bearbeitet ist. Das Gefühl ist die Hand am Hebel, ruhig wie am Kontortisch. Ohne dieses System hätte die Simulation keine Hände: Die Fachsysteme wüssten, was möglich ist, aber der Spieler käme nicht daran.

## Detailed Design

`game-designer`, `ux-designer`, `ui-programmer`, `art-director` und `technical-artist` nicht konsultiert — Lean-Modus. Vor der Produktion von Hand prüfen. Mockups: `.playwright-mcp/eo-grundfragen.png`, `.playwright-mcp/eo-konflikte.png`, `.playwright-mcp/eo-dd.png`.

### Core Rules

**Bildschirm und Leiste**

1. **Zonen.** Die Oberfläche nutzt die Zonen der Karte (Karte und Netzdarstellung, UI Requirements). Ihr gehören die Leiste unten, alle Sheets und Bögen, das Hinweisband oben und der Querformat-Hinweis. Die Höhe der Leiste `leiste_h` (72 dp plus Safe Area unten) legt dieses GDD fest; die Karte verweist darauf (Karte, Tuning Knobs). Jedes Bedienelement misst mindestens 44 × 44 dp. Für die Lage gilt (Review-Blocker, 2026-11-18):
   - **Unter `daumen_oben`, nie darüber:** Maßnahmen-Felder mit ihren Stufen, Stufen-Chips, Primärknöpfe, die Knöpfe des Bestätigungsstreifens, Verweise, die Reiter des Grundsätze-Blatts und jeder Eintrag, der eine Oberfläche öffnet oder ein Kommando vorbereitet (Einträge von Kontor, Brennpunktliste, Investieren-Blatt, Schiffs- und Linienlisten). Die Reiter stehen als eigene Zeile direkt unter `daumen_oben`; der Daumenbereich des Blatts richtet sich nach dem Reiter mit den meisten Wahlen, damit beim Wechsel nichts springt (UX-Spec `kontor.md`, R, Entscheidung des Nutzers 2026-12-07). Die Felder und die Knopfzeile stehen fest unten (Formel `bedien_h`); alle übrigen Einträge stehen darüber in einem **Listenbereich**, dessen Oberkante nie über `daumen_oben` liegt. Passen sie nicht hinein, scrollt der Listenbereich in sich (Beispiel Kontor: 10 Einträge, sichtbar 4,96; UX-Spec `kontor.md`, KO-OQ-11; Formulas, `bedien_h`). Hat eine Oberfläche Felder und Listeneinträge, hält ihr Daumenbereich Platz für mindestens einen Eintrag frei (`liste_min`, Formel `daumen_oben`; Review-Blocker, 2026-11-19); `daumen_oben` gilt je Oberfläche. Darüber steht der Kopf; Listeneinträge stehen nie darin (Formel `sheet_oben`).
   - **Über `daumen_oben` stehen nur Lesezeilen** (Kopf, Kasse, Beleg, Dispo-Band, Text des Bestätigungsstreifens) und genau drei benannte Bedienelemente, die nur die Ansicht wechseln und nie ein Kommando auslösen: das Hinweisband (Regel 21; sein Ziel ist auch über Kontor → Spielstand erreichbar), der Griff (Regel 6; Ziehen wirkt auf der ganzen Kopffläche) und „‹ Zurück“ im Kopf (Regel 5; auch über die Systemgeste). Die Reiter des Grundsätze-Blatts stehen seit der Entscheidung R nicht mehr darüber. Ausnahme ist das Namensfeld des Gründungsblatts: Es steht über `daumen_oben`, weil beim Tippen die Tastatur den Daumenbereich belegt (Regel 13; `interaction-patterns.md` E7; UX-Spec `einstieg.md`, EI-UX-OQ-5, Entscheidung des Nutzers 2026-12-10).
2. **Leiste** (Entscheidung des Nutzers). Drei Pillen gleicher Breite, von links: Brennpunkte, Kontor, Nah beziehungsweise Welt.
   - **Brennpunkte** trägt „N Brennpunkte“, N = gemeldete Brennpunkte ohne gesetzte Maßnahme (Lesesicht Brennpunkte und Maßnahmen). Bei N > 0 ist sie der Primärknopf (Knochenweiß-Fläche), bei N = 0 ein Umriss mit „Brennpunkte“. Ein Tipp öffnet die Brennpunktliste.
   - **Kontor** öffnet das Kontor (Regel 8).
   - **Nah/Welt** ruft die Karte „Nah“ oder „Welt“ und zeigt das Ziel des nächsten Tipps (Karte Regel 5). Jeder Besuch beginnt in der Übersicht, der Knopf zeigt dann „Nah“.
   Während des Laufs (System 16) und solange ein Sheet offen ist, ist die Leiste verdeckt.
3. **N = 3** (Säule 2, Design-Test; Entscheidung des Nutzers). Ein Screen zeigt höchstens 3 Maßnahmen-Felder. Ein Feld ist ein Kommando, das eine Maßnahme ist (`takt_setzen`, `schiffszahl_setzen`, `grundsatz_setzen`; Brennpunkte und Maßnahmen Regel 1), mit seinen Stufen oder Wahlen. Verweise auf Investitionen, „‹ Zurück“, Bestätigen-Knöpfe, Käufe und `linie_aufloesen` zählen nicht. Braucht ein Screen ein viertes Feld, ersetzt oder bündelt es ein altes (Säule 2). N ist gleich `massnahmen_je_brennpunkt` 3.

**Sheets**

4. **Sheet.** Ein Sheet ist eine Fläche in Petrol-Hoch mit Knochenweiß-Text (Art Bible, UI-Palette), Radius 12 dp oben, Griff oben in der Mitte. Es fährt von unten über Karte und Leiste; sein Primärknopf liegt dort, wo die Leiste war. Die Höhe folgt dem Inhalt, begrenzt nach `sheet_oben` (Formulas). Der Abrechnungsbogen ist ein **Bogen**: Knochenweiß mit Petrol-Text und Petrol-Kopf mit Hausfarben-Kennung, Oberkante fest bei `bogen_oben`, darüber bleibt die Karte als Petrol-Einsatz sichtbar (Art Bible, „Abrechnung und Investition“).
5. **Stapel, höchstens 2 Ebenen** (Entscheidung des Nutzers). Ebene 1 öffnet aus der Leiste, aus einem Kartentreffer oder in der Folge nach dem Zeitraffer (Regel 18). Ebene 2 öffnet aus Ebene 1 und trägt links oben „‹ Zurück“. „‹ Zurück“ führt immer zu der Oberfläche, aus der die Ebene 2 geöffnet wurde. Öffnet Ebene 2 eine weitere Oberfläche (etwa einen Verweis), **rückt der Stapel nach** (Review-Blocker, 2026-11-18): die bisherige Ebene 2 wird Ebene 1, die neue Oberfläche Ebene 2, die alte Ebene 1 schließt. So bleibt der Stapel bei 2 Ebenen, und „‹ Zurück“ führt immer einen Schritt zurück. Ein Unterablauf innerhalb eines Sheets (Bestätigungsstreifen, Linie anlegen mit Hafenwahl und Takt) ist keine Ebene, sondern ein Zustand dieses Sheets; „Abbrechen“ beendet ihn und zeigt das Sheet wieder wie vorher, beim Bestätigungsstreifen ohne die Wahl, die er beim Öffnen verworfen hat (Regel 7; UX-Spec `panels.md`, Z3, PN-OQ-9), „‹ Zurück“ wirkt auch dort wie hier beschrieben und beendet ihn ohne Kauf. Ein neuer Kartentreffer ersetzt den ganzen Stapel; in der Hafenwahl gilt für Kartentreffer Regel 19. Die Leiste ist bei offenem Sheet verdeckt (Regel 2).
6. **Schließen.** Ein Sheet schließt, wenn der Spieler es am Griff nach unten zieht (mindestens `zieh_zu` dp, Formulas), auf „‹ Zurück“ tippt (nur Ebene 2) oder auf der Karte „leer“ trifft (schließt den Stapel; nicht in der Hafenwahl, Regel 19). Beim Schließen des Stapels beendet 17 Fokus, Linienfilter, Hafenauswahl oder Hafenwahl und meldet der Karte die Sheet-Oberkante H (kein Sheet).
7. **Bestätigungsstreifen.** Rückfragen vor einem Kauf (Investitionen UI-2), vor `linie_aufloesen`, vor „Neue Welt“ und vor „Ersetzen“ beim Import sind keine eigene Ebene. Sie klappen im unteren Teil des offenen Sheets auf, mit dem Inhalt des besitzenden Systems und zwei Knöpfen: Ausführen (rechts, Primär; bei Auflösen, Neue Welt und Ersetzen ein Umriss-Knopf ohne Zinnober, Art Bible) und „Abbrechen“ (links). Der Streifen ersetzt Listenbereich und Felder des Sheets; eine bestehende Wahl verwirft er (UX-Spec `panels.md`, Z3, Entscheidung des Nutzers 2026-12-07). Braucht der Streifen einen Eintrag, steht dieser 48 dp hoch direkt unter `daumen_oben` über dem Streifen; `liste_min` ist dann 48, die Höhe dieses Eintrags (UR17, Entscheidung des Nutzers 2026-12-09), so wie „Hafen ansehen“ seine 60 dp freihält: beim Schiffs- und Kaikauf „Hafen: X · ändern ›“, der die Hafenwahl mit einem Hafen öffnet (Regel 19; UX-Spec `investieren.md`, IV14, Entscheidung des Nutzers 2026-12-08), beim Ersetzen und bei Neue Welt „Diese Welt zuerst exportieren“ (Spielstand).

**Oberflächen**

8. Bestand. Inhalte, Wortlaute und Ablehnungstexte kommen aus der genannten Quelle; 17 legt Ort, Reihenfolge und Ablauf fest.

| Oberfläche | Ebene | Öffnet aus | Inhalt aus | Ruf an die Karte | Kommandos |
| ---- | ---- | ---- | ---- | ---- | ---- |
| Brennpunktliste | 1 | Leiste; Folge nach dem Zeitraffer | Brennpunkte und Maßnahmen (Liste, „und N weitere“, „Alles bearbeitet. Das Netz läuft.“) | keiner | keine |
| Brennpunkt-Sheet | 1 aus der Karte, 2 aus der Liste | Treffer Brennpunkt; Eintrag der Liste | Brennpunkte und Maßnahmen (Titel, Beleg, ≤ 3 Maßnahmen, Verweise, Hinweis „Ohne eigenen Nachweis“); Prognose (Zeile je Maßnahme) | Fokus | `takt_setzen`, `schiffszahl_setzen`, `grundsatz_setzen` |
| Hafen-Panel | 1 aus der Karte, 2 aus Brennpunkt-Sheet | Treffer Hafen; „Hafen ansehen“ im Brennpunkt-Sheet eines Hafens | Engpass und Grundsätze (Kai), Fracht und Nachfrage (wartend, Ziele), Ereignisse (Ereigniszeile), Liniennetz und Takt (Linien je Hafen), Schiffe und Reisen (Aufteilung je Zustand, Liste) | Hafenauswahl | keine; Verweise „Maßnahmen ansehen“, Kaikauf, „Kurz laden einstellen“ |
| Linien-Panel | 1 aus der Karte oder auf Ruf von Einstieg, 2 aus Hafen- oder Schiffs-Panel | Treffer eigene Linie (auch über einen Rumpf); Linien je Hafen; „Zur Linie“; „Takt ändern“ und „Schiff zuteilen“ der Zielkarte (Regel 27) | Liniennetz und Takt (Takt, Ist-Abstand, Lage), Schiffe und Reisen (Schiffszahl, Vorschau, „Schiffe dieser Linie“), Fracht und Nachfrage (wartend je Richtung), Engpass und Grundsätze (wartende Schiffe) | Linienfilter | `takt_setzen`, `schiffszahl_setzen`; `linie_aufloesen` im Bestätigungsstreifen |
| Schiffs-Panel | 2 | „Schiffe dieser Linie“; Schiffsliste im Hafen-Panel | Schiffe und Reisen | keiner | keine; „Zur Linie“ |
| Fremde Linie | 1 | Treffer fremde Linie | KI-Reederei (Infokarte, keine Knöpfe) | keiner | keine |
| Kontor | 1 | Leiste | Wirtschaft und Abrechnung (Kasse, nächster Stichtag, Dispo-Band) | keiner | keine; Einträge: Abrechnung, Logbuch (öffnet das Blatt von 16 mit Filter „Alle“ und ersetzt den Stapel), Investieren, Grundsätze der Reederei, Kredit, Tilgen (nur bei offener Schuld), Darstellung (Ebene 2, Feld „Bewegung reduzieren“ als Segment-Schalter System / An / Aus, UR2; `design/accessibility-requirements.md`, BF3 B), Einstieg wiederholen (Einstieg Regel 13), Was ist neu (Ebene 2, Unterzeile Version; Einstieg Regel 14), Spielstand |
| Was ist neu | 1 beim ersten Eintritt in Ruhe nach einem Update, 2 aus Kontor | Einstieg Regel 14; Kontor (Eintrag „Was ist neu“) | Neuigkeiten je Version, neueste oben, als Lesetext; aus Kontor alle Versionen (`assets/data/darstellung/neuigkeiten.json`) | keiner | keine; Knopfzeile nur „Weiter“ (nur auf Ebene 1) |
| Abrechnungsbogen | 1 nach dem Zeitraffer, 2 aus Kontor | Regel 18; Kontor (Eintrag „Abrechnung“) | Wirtschaft und Abrechnung | keiner | keine; Einträge Investieren, Kredit, Tilgen (nur bei offener Schuld); Knopfzeile nur „Weiter“ (nur in der Folge nach dem Zeitraffer; UX-Spec `kontor.md`, KO7, KO8, KO11) |
| Kredit-Sheet, Tilgen-Sheet | 2 | Kontor; Abrechnungsbogen | Wirtschaft und Abrechnung (vier Stufen-Chips, keine Tastatur) | keiner | `kredit_aufnehmen`, `kredit_tilgen` |
| Darstellung | 2 | Kontor | Geräte-Einstellung, kein System: Feld „Bewegung reduzieren“ mit System (Vorgabe) / An / Aus als Segment-Schalter (`interaction-patterns.md` E9), darunter die Lesezeile „Gilt nur auf diesem Gerät.“; wirkt sofort, ohne Bestätigen, nur auf diesem Gerät, nicht im Spielstand (BF3 B, Entscheidung des Nutzers 2026-12-08; Feldname UR2, Entscheidung des Nutzers 2026-12-09); scheitert das Schreiben, gilt Regel 24. Kann das Spiel die Textgröße des Systems nicht auslesen, darunter das Feld „Textgröße“ (Regel 25; Nutzerentscheidung 2026-12-14) | keiner | keine |
| Grundsätze-Blatt | 2 | Kontor; „Kurz laden einstellen“ (öffnet Reiter Bei Stau) | Engpass und Grundsätze (drei Reiter unter `daumen_oben`, Regel 1; Satz zur Folge der gewählten, ohne Wahl der geltenden Wahl als Lesezeile im Kopf, UX-Spec `kontor.md`, F); Prognose | keiner | `grundsatz_setzen` |
| Investieren-Blatt | 2 | Kontor; Kaikauf im Hafen-Panel; Verweise der Brennpunkte; „Investieren“ der Zielkarte, mit Kontor als Ebene 1 (Regel 27) | Investitionen und Netzstile UI-1, UI-2, UI-5 | Hafenwahl nur zeigen (Region) | `schiff_kaufen`, `kai_kaufen`, `region_erschliessen` im Bestätigungsstreifen |
| Linie anlegen | Zustand des Investieren-Blatts, kein eigenes Sheet (Regel 5) | „Neue Linie“ im Investieren-Blatt; „Direkte Linie planen“ (öffnet das Investieren-Blatt als Ebene 2 gleich in diesem Zustand) | Investitionen UI-3, Liniennetz und Takt (Takt, Bedarf) | Hafenwahl | `linie_kaufen` |
| Nach dem Schiffskauf | ersetzt Ebene 2 | angenommenes `schiff_kaufen` | Investitionen UI-4; Schiffe und Reisen; Prognose | Linienfilter der gewählten Linie | `schiffszahl_setzen` |
| Menü Spielstand | 1 aus dem Hinweisband, 2 aus dem Kontor | Kontor; Hinweisband | Spielstand (Stand als Lesezeile im Kopf, aus dem Hinweisband zuerst der Grund des Bands; Einträge Export, Import, Neue Welt, „Messung teilen“, „In die App umziehen“; UX-Spec `spielstand.md`, SP1, SP2, Entscheidung des Nutzers 2026-12-08) | keiner | keine Spielkommandos |

Bei einem Verweis aus einem Brennpunkt („Kai bauen“, „Schiff kaufen“, „Größere Klasse“) öffnet das Investieren-Blatt als Ebene 2 mit dem passenden Eintrag und offenem Bestätigungsstreifen; „Direkte Linie planen“ öffnet das Investieren-Blatt als Ebene 2 im Zustand Linie anlegen, mit dem Hafen des Brennpunkts als erstem Hafen. Das Brennpunkt-Sheet ist dann Ebene 1 (Regel 5); „‹ Zurück“ führt zu ihm, „Abbrechen“ zur Liste des Investieren-Blatts. Der Brennpunkt bleibt in der Liste (Brennpunkte und Maßnahmen, UI Requirements).

„Hafen ansehen“ (nur im Brennpunkt-Sheet eines Hafens; Karte Regel 15: liegt am Hafen ein Brennpunkt, öffnet 17 das Hafen-Panel aus dem Sheet) ist ein Eintrag im Listenbereich direkt über dem ersten Feld, nicht in der Knopfzeile. Der Daumenbereich dieses Sheets hält dafür `liste_min` frei; der Eintrag liegt so auf jedem Bild ganz unter `daumen_oben` (Formel `daumen_oben`; Review-Blocker, 2026-11-19).

**Kommandos**

9. **Prüfen vor dem Zeigen.** Jedes Maßnahmen-Feld prüft 17 beim Öffnen und bei jedem neuen Snapshot mit `KommandoPort.kommando_pruefen` (Simulationskern Regel 14; wirkungsfrei), bei unveränderter Snapshot-ID nicht erneut (ADR-0007, Abschnitt 2), jeden Kaufeintrag mit `kauf_vorpruefen` (Investitionen und Netzstile). Ein gesperrtes Feld ist gedimmt und trägt den Grund als Satz des besitzenden Systems am Eintrag; es gibt keinen Fehlerdialog.
10. **Wählen, dann bestätigen.** Ein Tipp wählt ein Feld oder eine Stufe (Umriss 3 dp in Knochenweiß, keine Füllung; Visual/Audio; UX-Spec `brennpunkt.md`, K4, Entscheidung des Nutzers 2026-12-07); ein zweiter Tipp auf dieselbe Wahl hebt sie auf. Die Schiffszahl ist ein Zähler mit Zielzahl: − und + ändern das Ziel, die Wahl besteht, solange das Ziel von der aktuellen Zahl abweicht, und ein Ziel zurück auf die aktuelle Zahl hebt sie auf; die Grenzen des Zählers legt Schiffe und Reisen fest (UX-Spec `panels.md`, P8, Entscheidung des Nutzers 2026-12-07). Je Sheet gibt es höchstens eine Wahl. Erst der Primärknopf („Maßnahme bestätigen“, „Schiffszahl setzen“, „Grundsatz setzen“, „Kaufen“; Texte der Fachsysteme) schickt das Kommando. Ohne Wahl ist er gesperrt. Kein Feld schickt beim ersten Tipp. Vor dem Bestätigen eines Eingriffs liest 17 über `LesesichtPort` den Wert `verdraengt_bei_naechstem_eingriff` und zeigt bei „wahr“ eine Warnung mit dem Hinweistext des Nachweises; die Warnung sperrt nichts und kostet keinen Tipp (Nachweis N18, AC-77). Ort (Entscheidung des Nutzers nach Mockup, 2026-12-06): Wird der Eingriff über den Primärknopf eines Sheets bestätigt, steht die Warnung als Lesezeile unten im Kopf über `daumen_oben`, sobald eine Wahl besteht. Von oben nach unten enden die Lesezeilen des Kopfs so: Satz zur Folge der gewählten Grundsatz-Maßnahme (nur bei dieser Wahl, aus Brennpunkte und Maßnahmen; das Feld bleibt zweizeilig), dann die N18-Warnung, dann der Hinweis „Ohne eigenen Nachweis“ direkt über `daumen_oben`; was davon nicht gilt, entfällt ohne Lücke (UX-Spec `brennpunkt.md`, K5, UR8, UR9, BP-OQ-11 d, Entscheidungen des Nutzers 2026-12-09). Erscheint die N18-Warnung im Kopf, springt der Kopf ohne Animation an sein Ende; danach kann der Spieler wieder nach oben scrollen (UX-Spec `panels.md`, UR14, PN-OQ-12, Entscheidung des Nutzers 2026-12-09). Steht zugleich der Hinweis „Ohne eigenen Nachweis“ und reicht der Platz der Lesezeilen nicht für beide (etwa im Brennpunkt-Sheet eines Hafens auf 320 × 568 und iPhone SE mit 24 dp, Formel `sheet_oben`), springt der Kopf nicht an sein Ende, sondern so, dass die N18-Warnung sichtbar ist: Sie beginnt direkt unter der Titelzeile, der Hinweis darunter darf angeschnitten sein (UX-Spec `brennpunkt.md`, UR16, Entscheidung des Nutzers 2026-12-09). Ist die Warnung höher als der Platz der Lesezeilen, mit oder ohne Hinweis, wächst der Kopf um die fehlende Höhe, auf 320 × 568 und iPhone SE höchstens um 24 dp auf 48 dp; `daumen_oben` rückt entsprechend nach unten, und die Liste darunter wird kürzer. So ist die Warnung ganz sichtbar (UR19, Entscheidung des Nutzers 2026-12-09). Wird er im Bestätigungsstreifen bestätigt (`linie_kaufen`, `kai_kaufen`, `linie_aufloesen`), steht sie als Zeile im Text des Streifens. Beide Male trägt sie das Nachweis-Zeichen (offener Strich mit V-Knick, Knochenweiß) und den Hinweistext; kein Zinnober, kein Messing.
11. **Nach dem Senden.** 17 sendet das Kommando über `KommandoPort.kommando_senden` (ADR-0001, Entscheidung 2; ADR-0007). Ab dem Senden nimmt 17 keine Eingabe an, bis der Kern das Kommando im Journal bestätigt hat (Simulationskern Regeln 11 und 26). Der Primärknopf bleibt im Druckzustand; bleibt die Antwort länger als `sichern_verzug_ms` (Startwert 100, data file, Game Feel) aus, zeigt er „Wird gesichert“ (`bm_sichern`). Dann gilt:
    - **angenommen:** Das Sheet bleibt offen. Der Eintrag trägt die V-Kerbe und „Maßnahme gesetzt“, die Wahl ist aufgehoben. Hat das besitzende System einen Satz zur Wirkung (Engpass und Grundsätze: „Gilt ab der nächsten Zuweisung.“), steht er als Lesezeile im Kopf des Blatts (UX-Spec `kontor.md`, KO2, Entscheidung des Nutzers 2026-12-07). Sind noch Kandidaten offen, startet die Prognose neu (Prognose Regel 10). Ausnahme: Kredit- und Tilgen-Sheet schließen nach der Annahme zur Herkunft (Edge Cases, KZ1).
    - **abgelehnt:** Der Grund steht als Satz am Eintrag, die Wahl bleibt.
    - **`nicht_gesichert`:** Text des Kerns am Knopf, die Wahl bleibt.
    Nur ein Kommando ist zugleich unterwegs; alle Primärknöpfe sind bis zur Antwort gesperrt.
12. **Nicht live.** 17 liest den Zustand des Kerns (Laden, Nachholen, Live, Pausiert) und seinen Grund über `LesesichtPort.kern_status()`, nicht über den Spielstand (ADR-0007, Abschnitt 2). Solange der Kern nicht Live ist, sind alle Primärknöpfe gesperrt und tragen „Netz holt auf“ (`bm_nicht_live`). Ansehen bleibt möglich (Säule 4). Nicht gesperrt sind „Ersetzen“ beim Import und „Neue Welt“ im Menü Spielstand: Sie senden kein Spielkommando und bleiben frei, solange das Netz aufholt (UX-Spec `spielstand.md`, SZ2, Entscheidung des Nutzers 2026-12-08). Meldungen, die dem Spielstand gehören, etwa das Band „Nicht gesichert“, liest 17 weiter über die Lesesicht des Spielstands (Regel 21).
13. **Keine Tastatur.** Beträge wählt der Spieler nur über Stufen-Chips (Wirtschaft und Abrechnung), Häfen nur auf der Karte in der Hafenwahl (Regel 19; `interaction-patterns.md` E8; UX-Spec `investieren.md`, UR12). Ein Textfeld gibt es nur an zwei Stellen: beim Import als Text (Spielstand) und für den Namen im Gründungsblatt (Reederei-Identität). Diese zwei Sheets, „Text einfügen“ und das Gründungsblatt, sind die einzigen mit Tastatur (`interaction-patterns.md` E7, PB-OQ-1). Für beide gilt: Seine Unterkante folgt der Oberkante der Tastatur, Textfeld und Knopfzeile (bei „Text einfügen“ „Abbrechen“ / „Prüfen“) stehen direkt darüber. Die Tastatur ersetzt dort den Daumenbereich; `daumen_oben` gilt für diese Sheets nicht, an seiner Stelle steht die Oberkante der Tastatur minus Textfeld und Knopfzeile. Auf 320 × 568 bleibt über dem Textfeld mindestens die Titelzeile sichtbar, die Lesezeilen scrollen (UX-Spec `spielstand.md`, SP5, SL2, Entscheidung des Nutzers 2026-12-08).

**Prognose**

14. **Kandidaten** (Prognose Regel 2). Das Brennpunkt-Sheet liefert seine nicht gesperrten Maßnahmen in Anzeigereihenfolge, höchstens 3. Grundsätze-Blatt, Linien-Panel und „Nach dem Schiffskauf“ liefern genau die gewählte Änderung, sobald sie gewählt ist; ohne Wahl gibt es keinen Lauf.
15. **Lauf und Neustart.** Ein Lauf startet beim Öffnen des Brennpunkt-Sheets und bei jeder neuen Wahl in den anderen drei Oberflächen. Er wird verworfen, wenn das Sheet schließt oder eine andere Oberfläche oben liegt, auch eine Ebene 2; nach „‹ Zurück“ startet er neu (Prognose Regel 10). **Katalog neu lesen** (Antwort auf Prognose Open Question 9): Bei jedem neuen Snapshot liest 17 den Katalog des offenen Brennpunkt-Sheets und prüft die Felder neu. Nur wenn sich die Kandidatenliste ändert (andere Kommandos, andere Ziele oder andere Reihenfolge), meldet 17 „Katalog neu lesen“, und der Lauf startet neu. Bleibt die Liste gleich, läuft er weiter. Sonderfall Bestätigen: Nach dem Bestätigen einer Maßnahme startet die Prognose den Lauf selbst neu (Prognose Regel 10). Meldet 17 danach „Katalog neu lesen“ und ist die Kandidatenliste nach dem Filtern gleich der dieses Laufs, startet kein zweiter Lauf; ein Bestätigen ergibt genau einen neuen Lauf (ADR-0006 §2).
16. **Prognose-Zeile.** Jedes Kandidaten-Feld ist immer zweizeilig: In Zeile 1 steht der Name der Maßnahme, in Zeile 2 die Prognose-Zeile mit den Wörtern der Prognose („Plus · groß · lohnt ab morgen“), Knochenweiß, davor ein kurzes Messing-Strichmuster (Art Bible, Signalfarben im UI; Formel `bedien_h`, Entscheidung des Nutzers). „vorläufig“ steht als „ · vorläufig“ am Ende der Prognose-Zeile, nicht als eigene Zeile (UX-Spec `brennpunkt.md`, L1, Entscheidung des Nutzers 2026-12-07). Die Feldhöhe ist je Bildbreite fest: 17 prüft beim Öffnen, ob die längste mögliche Prognose-Zeile in Zeile 2 und jeder Feldname in Zeile 1 passt. Passt beides, gilt `zeile_h` 60; sonst wird das Feld dreizeilig mit `zeile_h` 80, für alle Felder des Sheets (K10, K11). Die Höhe ändert sich im offenen Sheet nie, auch nicht beim Nachreifen der Prognose. Ein Feldname wird nie gekürzt (K11, Entscheidung des Nutzers 2026-12-07). Das gilt für alle Oberflächen mit Feldern: Ihre Feldhöhe ist je Bildbreite beim Öffnen fest und ändert sich im offenen Sheet nicht; passt die längste Prognose-Zeile nicht, wächst das Feld um eine Zeile (20 dp). Die Werte je Oberfläche stehen in ihrer UX-Spec, etwa Takt 96 und Schiffszahl 116 dp im Linien-Panel (`panels.md`) und 60 oder 80 dp im Grundsätze-Blatt (`kontor.md`) (UX-Spec `brennpunkt.md`, BP-OQ-2, Entscheidung des Nutzers 2026-12-08). Vor dem ersten Messpunkt steht ab 150 ms „wird gerechnet“ (Brennpunkte und Maßnahmen, Game Feel). Die Zeile zeigt nie Zahl, Betrag oder Prozent (Säule 3). Käufe, `linie_aufloesen` und Kredit haben keine Zeile (Prognose Regel 2).

**Karte**

17. **Treffer** (Karte Regel 15). Je Meldung der Karte gilt:

| Treffer | 17 öffnet (Ebene 1) | Ruf an die Karte |
| ---- | ---- | ---- |
| Kerbe (Nachweis) | Sheet mit den Ergebniskarten der gemeldeten Einträge (Nachweis, Game Feel „Tipp auf die Kerbe“; Nachzug 2026-12-21 zu Karte Regel 15). Unter der Karte einer eigenen, bestehenden Linie steht „Zur Linie“: Er öffnet das Linien-Panel als Ebene 2 (Entscheidung des Nutzers 2026-12-22) | keiner; „Zur Linie“ ruft den Linienfilter |
| Brennpunkt | Brennpunkt-Sheet | Fokus mit dem Brennpunkt |
| Hafen | Hafen-Panel | Hafenauswahl mit dem Hafen |
| eigene Linie | Linien-Panel | Linienfilter mit der Linie |
| fremde Linie | Infokarte fremde Linie | keiner |
| leer | schließt den Stapel; ohne Sheet nichts | Ende der Abdeckung |

Ein Tipp auf einen Rumpf trifft seine Linie (Karte Regel 15; Entscheidung des Nutzers, K1). Das Schiffs-Panel ist nur über „Schiffe dieser Linie“ und die Schiffsliste im Hafen-Panel erreichbar. In der Hafenwahl gilt Regel 19.
18. **Folge nach dem Zeitraffer** (Entscheidung des Nutzers, 4A; Abgleich mit 16 am 2026-11-18: 16 übergibt). Meldet System 16 das Ende von Lauf und Rückkehr-Ansicht, gleich ob über dessen Knopf, durch Wischen oder beim Schließen des aus der Rückkehr hochgezogenen Logbuchs (Zeitraffer Regeln 13 und 14), öffnet 17 der Reihe nach: zuerst wartet 17 die Nachweis-Folge ab, wenn beim Ende der Rückkehr ein Nachweis in Bereit liegt (er wurde bei offenem Halbblatt fertig; Zeitraffer, Edge Cases). Die Folge läuft auf der freien Karte (Nachweis, Visual/Audio). 17 öffnet den nächsten Schritt nach Halten plus Obergrenze des Schließens, gerechnet ab dem Wechsel nach Gesehen, also nach denselben Datenwerten aus der Regeldatei von Nachweis wie Einstieg Regel 9. Ein Tipp auf die Karte zeigt das Schlussbild und kürzt die Wartezeit ab. Danach folgt der Abrechnungsbogen, wenn nach `neu_ab_s` mindestens ein Stichtag lag (Lesung von 16, dessen Regel 18a; Wirtschaft und Abrechnung, UI Requirements), mit „Weiter“; danach die Brennpunktliste, wenn N > 0 ist; sonst Ruhe. Jeder Schritt lässt sich schließen, dann endet die Folge (Nachweis-Folge vor dem Bogen: Entscheidung des Nutzers, 2026-11-21). Ausnahme ist der Abrechnungsbogen der Folge: Schließt der Spieler ihn am Griff oder mit der Systemgeste Zurück, wirkt das wie „Weiter“, und die Folge geht zum nächsten Schritt (UX-Spec `kontor.md`, KZ4, UR18, Entscheidung des Nutzers 2026-12-09; Wirtschaft und Abrechnung, UI Requirements).
19. **Hafenwahl** (neuer Ruf, Entscheidung des Nutzers, K2a; Nachzug Karte; präzisiert (Review-Blocker, 2026-11-18); dritte Form „ein Hafen“: UX-Spec `investieren.md`, IV10, Entscheidung des Nutzers 2026-12-08). Der Ruf hat drei Formen.
   - **Wählen** (Linie anlegen). 17 ruft „Hafenwahl“ mit den wählbaren Häfen (erschlossen, Investitionen und Netzstile) und den gewählten in ihrer Reihenfolge. Die Karte deckt ab wie bei der Hafenauswahl, lässt wählbare Häfen frei, zeichnet nicht erschlossene hohl und gewählte mit ihrer Ziffer. Die Karte meldet Treffer wie immer (Karte Regel 15); 17 wertet sie in der Hafenwahl so: Ein Treffer **Hafen** oder ein Treffer **Brennpunkt an einem Hafen** zählt als Treffer dieses Hafens. Ist er wählbar, hängt 17 ihn an oder nimmt ihn heraus (Liniennetz und Takt, „erneutes Antippen entfernt den Hafen“); ist er nicht erschlossen, gilt Edge Cases. Ein Treffer auf einen fünften wählbaren Hafen bei 4 gewählten ändert die Auswahl nicht; im Sheet steht der Satz `haefen_zahl` von Liniennetz und Takt (IV13, Entscheidung des Nutzers 2026-12-08). Alle anderen Treffer (Brennpunkt an einer Linie, eigene oder fremde Linie, leer) ändern nichts und schließen nichts. Das Sheet bleibt auf der Mindesthöhe (`sheet_min`); der Kopf zeigt die gewählten Häfen in ihrer Reihenfolge als Lesezeile und darunter „Nochmal tippen entfernt.“. Einen Hafen entfernt der Spieler nur durch erneutes Antippen auf der Karte; es gibt keine Entfernen-Einträge (UX-Spec `investieren.md`, UR12, IV-OQ-6, Entscheidung des Nutzers 2026-12-09). Bei 2 bis 4 Häfen wird „Weiter: Takt wählen“ frei; im Schritt Takt steht links „‹ Häfen“ (zurück zur Hafenwahl, Auswahl bleibt), danach folgt der Bestätigungsstreifen des Kaufs. „Abbrechen“ (links in der Knopfzeile der Hafenwahl) beendet Linie anlegen und zeigt die Liste des Investieren-Blatts; „‹ Zurück“ führt zur Herkunft (Regel 5); Ziehen am Griff schließt den Stapel. Nichts davon kauft.
   - **Nur zeigen** (Region erschließen). Wählt der Spieler in der Liste des Investieren-Blatts „Nächste Region“, öffnet der Bestätigungsstreifen, und 17 ruft „Hafenwahl“ mit dem Merkmal „nur zeigen“ und den Häfen dieser Region. Die Karte stellt genau diese Häfen frei; sie bleiben hohl, weil sie noch nicht erschlossen sind, tragen ihre Namen und keine Ziffern. 17 wertet in dieser Form keinen Treffer aus. „Abbrechen“ oder „Kaufen“ beenden den Ruf.
   - **Ein Hafen** (Schiffs- und Kaikauf). Ist der Hafen bekannt (Verweis eines Brennpunkts, Kaikauf im Hafen-Panel), öffnet der Bestätigungsstreifen direkt. Kommt der Kauf aus Kontor oder Abrechnungsbogen oder tippt der Spieler auf „Hafen: X · ändern ›“ (Regel 7), ruft 17 „Hafenwahl“ mit genau einem wählbaren Platz. Wählbar sind beim Schiffskauf die erschlossenen Häfen, beim Kaikauf die erschlossenen Häfen mit weniger als 4 Kais; nicht wählbare stehen hohl (Investitionen und Netzstile). 17 wertet Treffer wie in der Form „Wählen“ als Treffer eines Hafens; ein Treffer auf einen wählbaren Hafen ersetzt die Wahl, alle anderen Treffer ändern nichts. Das Sheet bleibt auf `sheet_min`; „Weiter“ öffnet den Bestätigungsstreifen mit dem gewählten Hafen. Ein Kaikauf ist immer +1 Kai.
20. **Sheet-Oberkante.** Bei jedem Öffnen, Wechseln, Ändern der Höhe und Schließen meldet 17 die Oberkante `sheet_oben` an die Karte; die Karte verschiebt dann ihren Ausschnitt (Karte Regel 7).

**Hinweise**

21. **Hinweisband oben.** Die fünf Bänder des Spielstands („Speichern nicht möglich“, „Speicher voll“, „Nicht gesichert“, „Exportiert, weiter in der App“, „Probe im Browser“; Spielstand, UI Requirements) zeichnet 17 unter der Safe Area über der Karte, 32 dp hoch mit 44 dp Trefferfläche. Es steht immer nur ein Band, nach diesem Vorrang: Speichern nicht möglich > Speicher voll > Nicht gesichert > Exportiert, weiter in der App > Probe im Browser. Wechselt der Vorrang, tauscht der Text ohne Bewegung. Ein Tipp auf jedes Band öffnet das Menü Spielstand als Ebene 1; dort liegen Export und „In die App umziehen“, und der Kopf nennt den Grund des Bands (UX-Spec `hauptbildschirm.md`, W1, und `spielstand.md`, SP1, Entscheidungen des Nutzers 2026-12-06 und 2026-12-08). Solange keine Welt angelegt oder geladen ist, bewirkt ein Tipp auf ein Band nichts (Spielstand, UI Requirements, Meldungen; UX-Spec `einstieg.md`, Entscheidung des Nutzers 2026-12-10 (EI-UX-OQ-14)). Steht ein Band, ist der gesperrte Rand oben der Karte 44 dp statt `rand_oben` 24 dp, damit Band und Trefferfläche nicht in die Kartenfläche ragen (Karte Regel 14, `rand_oben_band`; UX-Spec `hauptbildschirm.md`, W3, Entscheidung des Nutzers 2026-12-06). Text und Auslöser gehören dem Spielstand.
22. **Dispo-Band** (Wirtschaft und Abrechnung). Es steht im Kopf von Kontor und Abrechnungsbogen, nicht über der Karte.
23. **Querformat.** Liegt das Gerät quer, deckt 17 das ganze Bild in Petrol-Grund ab und zeigt in Knochenweiß „Ocean Trade Dominion läuft im Hochformat. Bitte das Gerät drehen.“ Es gibt keine Eingabe. Offene Sheets und Wahlen bleiben erhalten; die Simulation läuft weiter.
24. **Geräte-Einstellungen.** Das Feld „Bewegung reduzieren“ im Sheet „Darstellung“ (Regel 8; UR2) ist eine Geräte-Einstellung und gehört 17. Sie liegt in einem eigenen Geräte-Speicher außerhalb des Spielstands, steht weder im Export noch in der Welt-Datei und bleibt bei „Neue Welt“ und „Import“ erhalten. Fehlt der Eintrag oder ist er ungültig, gilt die Vorgabe „System“. Kann der Geräte-Speicher die Wahl nicht schreiben, wirkt sie trotzdem sofort und gilt bis zum Neuladen; die Lesezeile unter dem Feld lautet dann „Gilt nur bis zum Neuladen.“ statt „Gilt nur auf diesem Gerät.“ (UX-Spec `kontor.md`, UR4, KO-OQ-7, Entscheidung des Nutzers 2026-12-09). Wie der Speicher technisch angelegt wird, regelt das geplante ADR „Web-Plattform-Bündel“ (`design/accessibility-requirements.md`, BF3 B; Entscheidung der Koordinator-Session im Auftrag des Nutzers, 2026-12-08). Im selben Geräte-Speicher liegt die zuletzt gesehene Version (Einstieg Regel 14); für sie gibt es kein Feld und keine Lesezeile.
25. **Textgröße, Ersatzweg** (Nutzerentscheidung 2026-12-14). Kann das Spiel die Textgröße des Systems im Web nicht auslesen (iOS; ADR-0009, P8), trägt das Sheet „Darstellung“ unter „Bewegung reduzieren“ ein zweites Feld „Textgröße“ als Stufen-Wahl mit den Stufen aus `textgroesse_stufen` (Tuning Knob unten). Das Feld skaliert alle Schriftrollen der Oberfläche (UI Requirements, Text) und den Text der Textkarte von Einstieg bis 200 %; es verkleinert nie unter 100 %. **Ausnahme Karte** (Entscheidung des Nutzers 2026-12-23, Variante B): Die Schriften auf der Karte, also Hafennamen und Zahlen, bleiben bei jeder Stufe fest (Hafenname 12 dp; Karte und Netzdarstellung, UI Requirements, Text); Sheets, Panels und Blätter wachsen weiter mit. Mitwachsende Namen wären bei 200 % auf 320 × 568 großteils abgekürzt und würden sich überdecken. Es ist eine Geräte-Einstellung wie „Bewegung reduzieren“ und folgt Regel 24: eigener Geräte-Speicher außerhalb des Spielstands, nicht im Export und nicht in der Welt-Datei, bleibt bei „Neue Welt“ und „Import“ erhalten, wirkt sofort ohne Bestätigen, darunter dieselbe Lesezeile „Gilt nur auf diesem Gerät.“ beziehungsweise „Gilt nur bis zum Neuladen.“. **Startwert:** Ist die Textgröße des Systems lesbar, ist sie der Startwert, abgerundet auf die nächste Stufe und höchstens 200 %; sonst 100 %. Fehlt der Eintrag im Geräte-Speicher oder ist er keine Stufe aus `textgroesse_stufen`, gilt der Startwert.
26. **Zeitzeile oben** (Entscheidung des Nutzers 2026-12-22). Solange kein Hinweisband steht, zeigt 17 im gesperrten Rand oben der Karte (`rand_oben`) eine Zeile: links Wochentag und Uhrzeit in Ortszeit, rechts das nächste Ereignis der eigenen Flotte, also die früheste voraussichtliche Abfahrt oder Ankunft aus der Lesesicht von Schiffe und Reisen; bei gleicher Zeit gilt die kleinere `quelle`. Unter 60 Minuten steht die Restzeit in Minuten, sonst die Uhrzeit, an einem anderen Tag mit Wochentag. Die Restzeit ist die Differenz der vollen Minuten, damit sie mit der Uhrzeit zugleich wechselt. Der Text wird beim Erscheinen und danach höchstens einmal je Spielminute neu gebildet; eine Änderung am Netz zeigt er spätestens zur nächsten Minute. Die Zeile hat eine deckende Fläche, nimmt keine Eingabe an und ändert `kf_oben` nicht. Mit Hinweisband, im Lauf, unter der Sperre des Spielstands und ohne geladene Welt entfällt sie. Wortlaut und Maße: UX-Spec `hauptbildschirm.md`. In den Szenen E1 bis E4 der Eröffnung von Einstieg fehlt die Zeitzeile; an ihrem Ort steht die Kopfzeile der Eröffnung (Einstieg Regel 7) (Entscheidung des Nutzers 2026-12-24, neuer Einstieg).
   - **Tuning Knob `textgroesse_stufen`** (Nutzerentscheidung 2026-12-14): Startwert [100, 115, 130, 150, 175, 200] %, data file. Sichere Spanne: erste Stufe immer 100, letzte immer 200 (Obergrenze der Nutzerentscheidung), 4 bis 7 Stufen, aufsteigend. Wirkt auf Lesbarkeit und darauf, wie oft Sheets und Textkarte scrollen; mehr als 7 Stufen passen nicht als Stufen-Wahl in eine Zeile unter `daumen_oben` (Regel 1).
27. **Ziel von Einstieg** (Entscheidung des Nutzers 2026-12-24, neuer Einstieg). In Ruhe steht über der Leiste die Zielkarte oder Zielzeile von Einstieg (dort Regel 16), solange ein Ziel offen ist. Sie ist kein Sheet, zählt nicht zum Stapel und beendet Ruhe nicht; Karte, Leiste und Hinweisband bleiben bedienbar. Mit jedem Sheet verschwindet sie und kommt mit Ruhe wieder. In der Nahsicht der Karte ist die Zielzeile ausgeblendet. Auf Ruf von Einstieg öffnet 17 das Linien-Panel einer Linie auf Ebene 1 („Takt ändern“, „Schiff zuteilen“), das Investieren-Blatt („Investieren“) oder die Brennpunktliste („Ansehen“), immer ohne Vorauswahl und ohne Kommando.

### States and Transitions

| Zustand | Was zu sehen ist | Eintritt | Austritt |
| ---- | ---- | ---- | ---- |
| Ruhe | Karte und Leiste, dazu Zielkarte oder Zielzeile von 19, solange ein Ziel offen ist (Regel 27) | Start des Besuchs ohne Folge; Stapel geschlossen | Tipp auf Leiste, Kartentreffer, Folge nach dem Zeitraffer |
| Lauf | nur Karte und Streifen von 16; Leiste verdeckt | Ruf von 16 beim Öffnen | 16 meldet Ende: Folge (Regel 18) |
| Folge | Nachweis-Folge, falls ein Nachweis bereit ist; dann Abrechnungsbogen, dann Brennpunktliste | Ende von 16 | „Weiter“, Schließen oder Kartentreffer |
| Ebene 1 | ein Sheet oder Bogen | Leiste, Kartentreffer, Folge, Hinweisband | Schließen → Ruhe; Öffnen aus dem Sheet → Ebene 2 |
| Ebene 2 | Kind-Sheet mit „‹ Zurück“ | Öffnen aus Ebene 1; Öffnen aus Ebene 2 (Stapel rückt nach, Regel 5) | „‹ Zurück“ → Herkunft (Ebene 1); Schließen → Ruhe |
| Hafenwahl | Investieren-Blatt (Ebene 2) auf Mindesthöhe, Karte im Ruf Hafenwahl | „Neue Linie“, „Direkte Linie planen“; „‹ Häfen“ im Schritt Takt | „Weiter“ → Takt und Bestätigung; „Abbrechen“ → Liste des Investieren-Blatts; „‹ Zurück“ → Herkunft (Kontor oder Brennpunkt-Sheet, Ebene 1); Ziehen → Ruhe |
| Senden | Primärknopf im Druckzustand, nach `sichern_verzug_ms` „Wird gesichert“; alle Primärknöpfe gesperrt | Bestätigen | Antwort des Kerns |
| Gesperrt | Primärknöpfe „Netz holt auf“ | Kern nicht Live | Kern Live |
| Querformat | Hinweis über allem | Gerät quer | Gerät hoch: vorheriger Zustand |
| Einstieg | Rufe von 19 (Sheet öffnen, „Hervorheben“) wirken; Tipps auf Leiste, Hinweisband und Sheet sind ohne Wirkung; der Querformat-Hinweis liegt darüber | Schritt von 19 steht (Einstieg Regel 6) | Schritt endet |

Lauf, Querformat und ein stehender Einstieg-Schritt (Einstieg Regel 6; Cross-Review W15) schließen jede Eingabe an 17 aus. Senden und Gesperrt liegen über Ebene 1 oder 2 und ändern den Stapel nicht.

### Interactions with Other Systems

| System | Richtung | Was fließt | Besitzer der Schnittstelle |
| ---- | ---- | ---- | ---- |
| Karte und Netzdarstellung (15) | gibt und erhält | 17 ruft Nah, Welt, Fokus, Linienfilter, Hafenauswahl, Hafenwahl (neu, Nachzug) und meldet die Sheet-Oberkante; die Karte meldet Treffer (Art, Kennung, Bildpunkt), Ausschnitt-Zustand und Element-Rechtecke | Karte; Ruf Hafenwahl hier vorgeschlagen |
| Brennpunkte und Maßnahmen (9) | liest | Brennpunktliste, Gesamtzahl, Katalog je Brennpunkt, Zustand Bearbeitet, Hinweis „Ohne eigenen Nachweis“, Verweise, Texte | Brennpunkte |
| Prognose (10) | gibt und erhält | 17 liefert Kandidaten und meldet Öffnen, Schließen, Wahl und „Katalog neu lesen“; die Prognose liefert je Kandidat Stufe, „lohnt ab“ und Zustand des Laufs | Prognose |
| Liniennetz und Takt (3) | liest, sendet | Lesesicht Linien; `takt_setzen`, `linie_aufloesen`; Ablehnungstexte | Liniennetz |
| Schiffe und Reisen (5) | liest, sendet | Lesesicht je Schiff und Hafen, `zuteilung_vorschau`; `schiffszahl_setzen`; Ablehnungstexte | Schiffe |
| Engpass und Grundsätze (6) | liest, sendet | Lesesicht Kai, Engpässe, Grundsätze; `grundsatz_setzen`; Texte der Wahlen, Ablehnungstexte | Engpass |
| Investitionen und Netzstile (12) | liest, sendet | Lesesicht mit Preisen und `erschlossen`, `kauf_vorpruefen`; vier Kaufkommandos | Investitionen |
| Wirtschaft und Abrechnung (7) | liest, sendet | Lesesicht Konto, Stichtage, Perioden; `kredit_aufnehmen`, `kredit_tilgen`; Ablehnungstexte | Wirtschaft |
| Simulationskern (1) | sendet, erhält, liest | über `KommandoPort`: `kommando_pruefen`, `kommando_senden` und die Antwort (angenommen, Grund, `nicht_gesichert`); über `LesesichtPort`: Snapshot und `kern_status()` (Zustand, Grund); 17 liest keinen Kernzustand außerhalb dieser Ports | Kern |
| Spielstand (8) | liest, ruft | Hinweisbänder, Menü Spielstand, Export, Import, Neue Welt | Spielstand |
| Fracht und Nachfrage (4) | liest (weich) | wartende TEU je Hafen, Ziele, je Linie und Richtung | Fracht |
| Ereignisse (14) | liest (weich) | Ereigniszeile im Hafen-Panel | Ereignisse |
| KI-Reederei (13) | liest (weich) | Infokarte fremde Linie | KI-Reederei |
| Zeitraffer, Rückkehr, Logbuch (16) | erhält und ruft | Ende von Lauf und Rückkehr-Ansicht (Knopf oder Wischen) startet die Folge; 17 blendet sich in Lauf und Rückkehr aus; 17 ruft „Logbuch öffnen“ aus dem Kontor; 17 liest `neu_ab_s` und `kasse_neu_ab` für Folge und Abrechnungsbogen (16 Regel 18a) | 16 (Approved 2026-11-18) |
| Einstieg (19) | wird gerufen | 19 darf Sheets von 17 öffnen und über den Ruf „Hervorheben“ Leiste, Hinweisband und Sheet-Zeilen hervorheben; Führungsringe zeichnet die Karte; solange ein Schritt steht, nimmt 17 keine eigene Eingabe an (Zustand Einstieg); 19 stellt in E1 bis E4 die Kopfzeile statt der Zeitzeile (Regel 26) und in Ruhe Zielkarte und Zielzeile (Regel 27) und öffnet darüber Linien-Panel, Investieren-Blatt und Brennpunktliste | 19 (Einstieg, Interactions) |

## Formulas

`systems-designer`-Linse angewendet (Lean-Modus, Abschnitt mit hohem Risiko). Mockup: `.playwright-mcp/eo-formeln.png`. Alle dp-Werte sind Startwerte für das Referenzbild 390 × 844 dp (Safe Area 47 oben, 34 unten) und am Gerät zu prüfen. Die Zonen `rand_oben` und `rand_seite` gehören der Karte.

### leiste_gesamt

The leiste_gesamt formula is defined as:

`leiste_gesamt = leiste_h + safe_u`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| leiste_h | float | 56 bis 96 | data file | Höhe der Leiste ohne Safe Area, Startwert 72 (44 dp Pille plus je 14 dp Luft) |
| safe_u | float | 0 bis 60 | calculated | Safe Area unten, vom Betriebssystem |

**Output Range:** 56 bis 156 dp. Unter 56 dp passt keine 44-dp-Pille mit 6 dp Luft. Die Karte nimmt den Wert als Freihaltezone (Karte Regel 13, `massstab_ue`).
**Example:** 72 + 34 = **106 dp**; iPhone SE mit Safe Area 0: 72 dp.

### pille_b

The pille_b formula is defined as:

`pille_b = (B − 2·rand_ui − 2·luecke) / 3`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| B | float | 320 bis 480 | calculated | Bildbreite in dp |
| rand_ui | float | 12 bis 24 | data file | Seitenrand der Oberfläche, Startwert 16 |
| luecke | float | 4 bis 12 | data file | Abstand zwischen Pillen und Zeilen, Startwert 8 |

**Output Range:** 90 bis 145 dp. Bei 320 dp Breite bleiben 90,7 dp; „3 Brennpunkte“ passt dort in 13 dp Schrift nicht (im Mockup 109 dp samt Innenrand; Schriftfamilie noch offen), es greift der Edge Case „N Brennpunkte passt nicht in `pille_b`“ (UX-Spec `hauptbildschirm.md`, UX-Review 2026-12-09).
**Example:** (390 − 32 − 16) / 3 = **114 dp**.

### daumen_oben

The daumen_oben formula is defined as:

`daumen_h = max(daumen_anteil · (H − safe_o − safe_u), bedien_h + liste_min)`
`daumen_oben = H − safe_u − daumen_h`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| H | float | 568 bis 1000 | calculated | Bildhöhe in dp |
| safe_o, safe_u | float | 0 bis 60 | calculated | Safe Area oben und unten |
| daumen_anteil | float | 0,30 bis 0,45 | data file | Anteil der nutzbaren Höhe für Bedienelemente, Startwert 1/3 („unteres Drittel“: Wirtschaft und Abrechnung, Investitionen und Netzstile, Spielstand) |
| bedien_h | float | 0 bis 304 | calculated | Höhe des festen Bedienbereichs jeder Oberfläche: ihre Felder (höchstens N) plus Knopfzeile (Formel `bedien_h`); 0 für eine Oberfläche ohne Felder und ohne Knopfzeile (KO13); alle übrigen Einträge stehen im scrollenden Listenbereich (Regel 1) |
| liste_min | float | 0 oder 48 bis 80 | calculated | Mindesthöhe des Listenbereichs (Review-Blocker, 2026-11-19): die Höhe des jeweiligen Eintrags, keine feste Zahl (UR17, Entscheidung des Nutzers 2026-12-09), wenn die Oberfläche Felder **und** mindestens einen Listeneintrag hat. Das sind 60 dp für „Hafen ansehen“ im Brennpunkt-Sheet eines Hafens, auch bei `zeile_h` 80, und für die Einträge unter „Schiffe dieser Linie“ im Linien-Panel; 48 dp für den Eintrag über dem Bestätigungsstreifen (Regel 7); `zeile_h` für die Linien-Einträge nach dem Schiffskauf (UX-Spec `investieren.md`, PB1 A). Sonst 0 (UX-Specs `brennpunkt.md`, BP-OQ-11 a, und `panels.md`) |

`daumen_h` und `daumen_oben` gelten je Oberfläche. `liste_min` sorgt dafür, dass über den Feldern immer mindestens ein Listeneintrag ganz unter `daumen_oben` Platz hat. Oberflächen ohne Felder (Kontor, Brennpunktliste, Investieren-Blatt, Hafen-Panel, Menü Spielstand) und Oberflächen ohne Listeneintrag behalten `liste_min` = 0. Für Oberflächen ohne Felder bleibt der Daumenbereich das untere Drittel (Wirtschaft und Abrechnung, Investitionen und Netzstile, Spielstand; KO13); Oberflächen mit Feldern erhalten mindestens `bedien_h` + `liste_min`.

**Output Range:** `daumen_h` liegt zwischen 150 und 364 dp, `daumen_oben` zwischen `H − safe_u − 364` und `H − safe_u − 150`. Den Höchstwert 364 erreicht das Brennpunkt-Sheet eines Hafens mit `zeile_h` 80 (3 · 80 + 64 + 60; UX-Spec `brennpunkt.md`, K10, Entscheidung des Nutzers 2026-12-07). Reicht das Drittel nicht für `bedien_h + liste_min`, wächst der Daumenbereich so weit, wie diese Summe verlangt; auf iPhone SE und 320 × 568 liegt `daumen_oben` dann über der Bildmitte. Eine Oberfläche ohne Felder behält immer das Drittel (UX-Spec `kontor.md`, KO13, Entscheidung des Nutzers 2026-12-08). Der Inhalt wird nie gekürzt und N nie unterschritten (Entscheidung des Nutzers).
**Example:** Referenz ohne Felder: 763 / 3 = 254,3, also `daumen_oben` = 810 − 254,3 = **555,7 dp**. iPhone SE (667, 20/0): 215,7 → 451,3 dp. 320 × 568 (20/0): 182,7 → **385,3 dp** (KO13). Brennpunkt-Sheet an einer Linie (3 Felder, kein Listeneintrag; `zeile_h` 60 auf der Referenz, 80 auf den beiden kleinen Bildern): Referenz `bedien_h` 244 < 254,3 → 555,7 dp; iPhone SE 304 → 363 dp; 320 × 568 304 → 264 dp. Brennpunkt-Sheet eines Hafens (`liste_min` 60): Referenz 244 + 60 = 304 > 254,3 → **506 dp**; iPhone SE 364 → 303 dp; 320 × 568 364 → 204 dp. Zwischen `daumen_oben` und dem ersten Feld (566, 363 und 264 dp) liegen dann genau 60 dp für „Hafen ansehen“.

### bedien_h

The bedien_h formula is defined as:

`bedien_h = n_felder · zeile_h + knopf_b`
`knopf_b = knopf_zone` mit Knopfzeile, sonst 0; `knopf_zone = knopf_h + rand_unten`

`n_felder` ist die Zahl der Felder der Oberfläche, höchstens N. Eine Oberfläche ohne Knopfzeile trägt für die Knopfzeile 0 bei; eine Oberfläche ohne Felder und ohne Knopfzeile hat `bedien_h` = 0; ihr Daumenbereich ist das Drittel (Formel `daumen_oben`; UX-Spec `kontor.md`, KO13, Entscheidung des Nutzers 2026-12-08).

`bedien_h` gilt für jede Oberfläche, nicht nur das Brennpunkt-Sheet (Review-Blocker, 2026-11-18): Keine Oberfläche hat mehr als N Felder (Regel 3) und mehr als eine Knopfzeile. Linien-Panel (2 Felder), Grundsätze-Blatt (1 Feld je Reiter), Kredit- und Tilgen-Sheet (1 Feld aus vier Stufen-Chips), das Darstellung-Sheet (1 Feld aus einem Segment-Schalter, keine Knopfzeile) und der Bestätigungsstreifen (nur Knopfzeile; sein Text ist Lesezeile) bleiben darunter. Kontor, Brennpunktliste, Investieren-Blatt, Hafen-Panel und Menü Spielstand haben keine Felder; ihre Einträge stehen im Listenbereich zwischen `daumen_oben` und der Knopfzeile beziehungsweise `H − safe_u − rand_unten`, sichtbar `daumen_h − rand_unten` (Referenz 238,3 dp, 4,96 Einträge zu 48 dp; iPhone SE 199,7 dp, 4,16 Einträge; in der Brennpunktliste mit Einträgen zu 60 dp 3,97 und 3,33 Einträge), und scrollen darin. Hat eine Oberfläche Felder und Listeneinträge, steht der Listenbereich zwischen `daumen_oben` und dem ersten Feld und ist mindestens `liste_min` hoch (Formel `daumen_oben`).

**Aufbau jeder Oberfläche** (Review-Blocker, 2026-11-19), von unten: Knopfzeile (oder nur `rand_unten`), Felder, Listenbereich, darüber der **Kopf**. Der untere Teil ist höchstens `daumen_h` hoch; Listeneinträge, die nicht hineinpassen, scrollen im Listenbereich. Ist der untere Teil voll, endet der Kopf genau bei `daumen_oben`. Der Kopf besteht aus der festen Titelzeile (mit „‹ Zurück“ auf Ebene 2) und den Lesezeilen darunter; nur diese Lesezeilen dürfen scrollen, und nur über `daumen_oben` (Formel `sheet_oben`).

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| N | int | 3 | constant | Maßnahmen-Felder je Screen (Regel 3, Säule 2); gleich `massnahmen_je_brennpunkt` |
| zeile_h | float | 48 bis 80 | data file | Höhe eines Felds oder Listeneintrags samt 4 dp Abstand. Oberflächen ohne Felder: Startwert 48 (44 dp Eintrag plus 4 dp). Brennpunktliste: 60, weil ihre Einträge zweizeilig sind (Zeile 1 „Ort · Art“, Zeile 2 Beleg); das folgt aus UR17, wonach `liste_min` die Höhe des jeweiligen Eintrags ist (UX-Spec `brennpunkt.md`, BP-OQ-11 c, Entscheidung des Nutzers 2026-12-09). Brennpunkt-Sheet: 60 (Feld 56 dp, zweizeilig: Name, darunter die Prognose-Zeile) oder 80 (dreizeilig), je Bildbreite beim Öffnen fest (Regel 16; UX-Spec `brennpunkt.md`, L1, K10, K11, Entscheidung des Nutzers 2026-12-07). Der Listeneintrag „Hafen ansehen“ des Sheets ist 60 dp hoch, auch bei `zeile_h` 80; `liste_min` folgt der Höhe des Eintrags, nicht `zeile_h` (UR17, Entscheidung des Nutzers 2026-12-09) |
| knopf_h | float | 44 bis 56 | data file | Höhe der Knopfzeile, Startwert 48 |
| rand_unten | float | 8 bis 24 | data file | Luft unter der Knopfzeile über der Safe Area, Startwert 16 |

Die Knopfzeile trägt den Primärknopf. Hat ein Sheet Verweise auf Investitionen, steht links in derselben Zeile ein Verweis-Knopf mit halber Breite, rechts der Primärknopf mit halber Breite (Entscheidung des Nutzers). Bei mehr als einem Verweis heißt der Knopf „Investieren ›“ und öffnet das Investieren-Blatt mit den Verweisen oben.

**Output Range:** 0 bis 304 dp; 304 = 3 · 80 + 64 (Brennpunkt-Sheet auf schmalem Bild). Mit eigener Verweis-Zeile (3 · 52 + 52 + 64 = 272 dp) passte das Brennpunkt-Sheet weder auf der Referenz (254 dp) noch auf dem iPhone SE in das Drittel; deshalb die gemeinsame Knopfzeile.
**Example:** Brennpunkt-Sheet auf der Referenz: 3 · 60 + 48 + 16 = **244 dp**; auf iPhone SE und 320 × 568 (`zeile_h` 80): 3 · 80 + 64 = 304 dp. Kontor (keine Felder, keine Knopfzeile): 0.

### sheet_oben

The sheet_oben formula is defined as:

`inhalt_h = griff_h + kopf_h + unten_h`
`unten_h = min(felder_h + liste_h + knopf_zone, daumen_h)`
`sheet_oben = clamp(H − safe_u − inhalt_h, min(kf_oben + karte_rest, daumen_oben − griff_h − kopf_min), H − safe_u − sheet_min)`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| inhalt_h | float | 0 bis H | calculated | Höhe des Inhalts der Oberfläche |
| griff_h | float | 12 | constant | Höhe der Griffzone oben |
| kopf_h | float | 44 bis H | calculated | Titelzeile (44 dp) plus alle Lesezeilen (Kasse, Beleg, Dispo-Band, Satz zur Folge einer gewählten Grundsatz-Maßnahme, Nachweis-Warnung, Hinweis „Ohne eigenen Nachweis“ in der Reihenfolge nach Regel 10, Text des Bestätigungsstreifens; UR8, UR9, BP-OQ-11 d) |
| unten_h | float | 16 bis `daumen_h` | calculated | Höhe des unteren Teils; Listeneinträge zählen höchstens bis `daumen_h` (Review-Blocker, 2026-11-19) |
| felder_h | float | 0 bis N · `zeile_h` | calculated | Höhe der Felder |
| liste_h | float | 0 bis H | calculated | Höhe aller Listeneinträge, je `zeile_h` |
| knopf_zone | float | 16 bis 80 | calculated | `knopf_h + rand_unten` mit Knopfzeile, sonst nur `rand_unten` (Formel `bedien_h`) |
| kopf_min | float | 56 bis 120 | data file | Mindesthöhe des Kopfs, Startwert 68 (Titelzeile 44 plus eine Lesezeile 24); nur auf sehr kleinen Bildern wirksam |
| kf_oben | float | 20 bis 120 | calculated | Oberkante der Kartenfläche: `safe_o + rand_oben` (Karte); steht ein Hinweisband, `safe_o + rand_oben_band` (44 dp, also 20 dp tiefer; Regel 21, UX-Spec `hauptbildschirm.md`, W3) |
| karte_rest | float | 120 bis 300 | data file | Mindesthöhe der Karte über dem Sheet, Startwert 200; damit der Fokus sichtbar bleibt (Karte, `auto_versatz`) |
| sheet_min | float | 160 bis 300 | data file | Mindesthöhe eines Sheets und Höhe in der Hafenwahl, Startwert 240 |

Weil Listeneinträge in `unten_h` höchstens bis `daumen_h` zählen, beginnt eine lange Liste immer bei `daumen_oben`, und der Kopf sitzt direkt darüber; die Karte erhält die wahre Oberkante. Wird `sheet_oben` durch die untere Grenze gekappt (Kopf höher als der Platz), scrollen nur die Lesezeilen des Kopfs zwischen Titelzeile und `daumen_oben`. Titelzeile, Felder und Knopfzeile scrollen nie; der Listenbereich scrollt nur in sich. Die untere Grenze ist `kf_oben + karte_rest`; nur wenn darunter keine `kopf_min` mehr bis `daumen_oben` Platz hätten (sehr kleines Bild), rückt sie so weit nach oben, dass `kopf_min` passt. `clamp(x, lo, hi)` begrenzt x auf [lo, hi]; ist `lo > hi`, gilt `lo`.

**Output Range:** Auf der Referenz 271 bis 570 dp, mit stehendem Hinweisband 291 bis 570 dp (`kf_oben` 91; W3). Die Karte erhält diesen Wert als `sheet_oben` (Karte, `auto_versatz`). Der Karten-Fall „passt nicht“ (`sheet_oben` < `kf_oben` + 44) tritt nie auf: `karte_rest` ist mindestens 120, und auch die gerückte Grenze liegt auf 320 × 568 bei 124 dp, unter `kf_oben` + 44 = 88 (mit Band 108). Über dem Sheet bleiben dort nur 80 dp Karte (mit Band 60 dp); ob der Fokus dann sichtbar bleibt, ist offen (Open Questions, OQ-12).
**Example:** Ein Sheet mit `inhalt_h` 314: 810 − 314 = **496 dp**. Brennpunkt an einer Linie (kein Listeneintrag) mit Titelzeile 44, Lesezeilen 26 und Beleg 24 (`kopf_h` 94) und 244 dp Feldern samt Knopfzeile (`zeile_h` 60): `inhalt_h` = 12 + 94 + 244 = 350; 810 − 350 = **460 dp**. Brennpunkt-Sheet von Rotterdam mit „Hafen ansehen“: `unten_h` = min(180 + 60 + 64, 304) = 304, `inhalt_h` = 410 → **400 dp**; der Kopf endet bei 506 = `daumen_oben`. Kontor mit 10 Einträgen (Kopf 80, keine Knopfzeile; UX-Spec `kontor.md`, KO12, mit „Darstellung“ nach BF3 B): `unten_h` = min(480 + 16, 254,3) = 254,3, `inhalt_h` = 346,3 → **463,7 dp**; die Liste beginnt bei 555,7. Dasselbe Brennpunkt-Sheet auf iPhone SE (`zeile_h` 80): 667 − 470 = 197 liegt unter der Grenze min(44 + 200, 303 − 12 − 68) = 223 → **223 dp**; auf 320 × 568: 568 − 470 = 98 unter min(244, 204 − 80) = 124 → **124 dp**. In beiden Fällen scrollen die Lesezeilen in 24 dp unter der Titelzeile. Hafenwahl: 810 − 240 = 570 dp.

### bogen_oben

The bogen_oben formula is defined as:

`bogen_oben = kf_oben + einsatz_h`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| kf_oben | float | 20 bis 120 | calculated | Oberkante der Kartenfläche (Karte); mit stehendem Hinweisband 20 dp tiefer (Regel 21, W3) |
| einsatz_h | float | 100 bis 240 | data file | Höhe des sichtbaren Karten-Einsatzes über dem Bogen, Startwert 160 (Art Bible: Karte bleibt als Petrol-Einsatz oben sichtbar) |

**Output Range:** 120 bis 340 dp. Der Bogen deckt so 60 bis 85 % der nutzbaren Höhe, „den Großteil des Bildes“ (Art Bible).
**Example:** 71 + 160 = **231 dp**; der Bogen ist 810 − 231 = 579 dp hoch, 76 % von 763. Mit stehendem Hinweisband: 91 + 160 = **251 dp**, der Bogen ist 559 dp hoch, 73 % (UX-Spec `hauptbildschirm.md`, W3, Entscheidung des Nutzers 2026-12-06).

### zieh_zu

The zieh_zu formula is defined as:

`zu = (zug ≥ min(zieh_zu_max, zieh_zu_anteil · (H − safe_u − sheet_oben)))`

**Variables:**
| Variable | Type | Range | Source | Description |
|----------|------|-------|--------|-------------|
| zug | float | 0 bis H | calculated | Weg des Fingers nach unten seit dem Aufsetzen auf Griff oder Kopf, in dp |
| zieh_zu_max | float | 60 bis 160 | data file | Größter nötiger Weg, Startwert 96 |
| zieh_zu_anteil | float | 0,2 bis 0,5 | data file | Anteil der Sheet-Höhe, Startwert 0,3 |

Unter der Schwelle fährt das Sheet beim Loslassen in 150 ms zurück. Es gibt keinen Schwung und keine Geschwindigkeitsregel (wie die Karte, Game Feel). Ziehen nach oben ändert nichts.

**Output Range:** 48 bis 160 dp. Kleine Sheets schließen mit kurzem Weg, große höchstens mit `zieh_zu_max`.
**Example:** Sheet ab 496: 0,3 · 314 = 94,2 < 96 → schließt ab **94,2 dp** Zug. Hafenwahl-Sheet (240 dp): 72 dp.

## Edge Cases

`systems-designer` nicht konsultiert — Lean-Modus. Vor der Produktion von Hand prüfen. Mockup: `.playwright-mcp/eo-edge.png`.

**Brennpunkte und Prognose**

- **If ein Brennpunkt bei offenem Sheet verschwindet**: Das Sheet bleibt offen und zeigt „Hier klemmt nichts mehr.“ (`bm_geloest`). Felder, Verweise und Primärknopf sind gesperrt, der Lauf wird verworfen. Fokus und Versatz der Karte bleiben, bis der Spieler schließt (Karte, Edge Cases). Kam das Sheet aus der Liste, steht der Eintrag dort nicht mehr.
- **If ein gewähltes Feld nach einem neuen Snapshot nicht mehr annehmbar ist**: Die Wahl wird aufgehoben, das Feld gedimmt und mit dem Grund des besitzenden Systems versehen. Die Kandidatenliste hat sich geändert, also meldet 17 „Katalog neu lesen“ und der Lauf startet neu (Regel 15).
- **If kein Kandidat eines Brennpunkts annehmbar ist**: Das Sheet zeigt „Hier hilft gerade keine Maßnahme.“ (`bm_keine_massnahme`). Der Primärknopf ist gesperrt, Verweise bleiben bedienbar. Es gibt keinen Lauf.
- **If der Spieler bestätigt, bevor die Prognose fertig ist**: Das Kommando geht ab; die Zeile zeigt „wird gerechnet“ oder die letzte erreichte Stufe. Die Prognose übernimmt den Kandidaten als Abschluss (Prognose Regel 12). 17 wartet nicht auf die Prognose.
- **If ein neuer Brennpunkt erscheint, während die Liste offen ist**: Die Liste übernimmt ihn erst beim Öffnen der Liste, beim Schließen eines Sheets oder nach einer angenommenen Maßnahme, damit nichts unter dem Daumen springt; dann in der Reihenfolge von Brennpunkte und Maßnahmen (UX-Spec `brennpunkt.md`, K8, Entscheidung des Nutzers 2026-12-06). Ein offenes Brennpunkt-Sheet bleibt unverändert.
- **If die Liste keine gemeldeten Brennpunkte enthält**: Sie zeigt „Alles bearbeitet. Das Netz läuft.“ (`bm_alles_bearbeitet`); die Pille der Leiste ist ein Umriss.

**Kommandos und Zustand des Kerns**

- **If ein Kommando unterwegs ist (Senden)**: 17 nimmt bis zur Antwort keine Eingabe an, auch kein Schließen und keinen Kartentreffer. Treffer in dieser Zeit verfallen. Die Antwort bleibt aus, bis das Journal bestätigt oder der Kern `nicht_gesichert` meldet (Simulationskern Regel 11).
- **If der Kern nicht Live ist, während eine Wahl besteht**: Die Wahl bleibt; die Prognose-Zeile zeigt „wird gerechnet“, weil die Prognose wartet (Prognose, Edge Cases „Kern nicht in Live“; UX-Spec `brennpunkt.md`, Zustand 7, BP-OQ-11 b, Entscheidung des Nutzers 2026-12-09). Der Primärknopf ist gesperrt und trägt „Netz holt auf“. Ist der Kern wieder Live, prüft 17 die Wahl neu und gibt den Knopf frei.
- **If ein neuer Besuch beginnt, während ein Sheet offen ist** (App war im Hintergrund, Besuchsgrenze des Kerns): Der Stapel schließt, jede Wahl ist verworfen, nichts wird gesendet. Es folgen Lauf und Folge (Regel 18). Die Oberfläche merkt sich keine offene Wahl über Besuche.
- **If zwei Tipps auf den Primärknopf kurz nacheinander kommen**: Der erste sendet, der zweite fällt in Senden und verfällt.
- **If ein Knopftext nicht in seinen Knopf passt** (etwa „Maßnahme bestätigen“ im halbbreiten Knopf auf 320 dp): Der Text bricht im 48-dp-Knopf zweizeilig um. Die Schrift schrumpft nicht, die Knopfzeile bleibt gleich hoch (UX-Spec `brennpunkt.md`, K9, Entscheidung des Nutzers 2026-12-07).
- **If `linie_aufloesen` angenommen ist**: Der Stapel schließt; die Linie gibt es nicht mehr, und das Linien-Panel hat keinen Gegenstand (UX-Spec `panels.md`, Z1, Entscheidung des Nutzers 2026-12-07).
- **If `kredit_aufnehmen` oder `kredit_tilgen` angenommen ist**: Das Kredit- oder Tilgen-Sheet schließt zur Herkunft (Kontor oder Abrechnungsbogen) (UX-Spec `kontor.md`, KZ1, Entscheidung des Nutzers 2026-12-08).
- **If kein freier Kreditrahmen besteht oder die Kasse im Dispo ist**: Im Kredit- beziehungsweise Tilgen-Sheet sind die Stufen-Chips gesperrt, der Grund des Systems steht als Lesezeile im Kopf; der Kontor-Eintrag bleibt bedienbar (KZ2).
- **If der Spieler im Grundsätze-Blatt den Reiter wechselt, während eine Wahl besteht**: Die Wahl ist verworfen; `daumen_oben` ändert sich nicht (KZ3).
- **If ein Kauf abgelehnt wird, weil sich die Kasse seit der Vorprüfung geändert hat**: Der Grund des besitzenden Systems steht am Eintrag („Die Kasse reicht dafür nicht.“), der Bestätigungsstreifen bleibt offen, der Kaufknopf ist gesperrt.

**Navigation und Karte**

- **If während Ebene 2 ein Kartentreffer kommt**: Der Stapel wird ersetzt (Regel 5); eine Wahl in Ebene 2 ist verworfen.
- **If in der Hafenwahl ein nicht erschlossener Hafen getroffen wird**: Die Auswahl ändert sich nicht; im Sheet steht der Satz von Liniennetz und Takt „Dieser Hafen ist noch nicht erschlossen.“ (`hafen_nicht_erschlossen`).
- **If in der Hafenwahl ein fünfter Hafen getroffen wird**: Er wird nicht angehängt; im Sheet steht „Eine Linie braucht 2 bis 4 Häfen.“ (`haefen_zahl`).
- **If in der Hafenwahl die Leiste nicht sichtbar ist und der Spieler abbrechen will**: „Abbrechen“ links in der Knopfzeile führt zur Liste des Investieren-Blatts; „‹ Zurück“ führt zur Herkunft, Ziehen am Griff schließt den Stapel. Keiner der drei Wege kauft (Regeln 5 und 19).
- **If in der Hafenwahl ein Hafen mit Brennpunkt getroffen wird** (die Karte meldet „Brennpunkt“, Karte Regel 15): 17 wertet ihn als Treffer dieses Hafens und hängt ihn an oder nimmt ihn heraus; ein Brennpunkt an einer Linie ändert nichts (Regel 19).
- **If die Systemgeste Zurück kommt** (Android, Wischen vom Rand im Browser): Sie wirkt in Ebene 2 wie „‹ Zurück“, in Ebene 1 wie Schließen und in Ruhe gar nicht; beim Abrechnungsbogen der Folge wirkt sie wie der Griff, also wie „Weiter“, und die Folge geht weiter (Regel 18, UR18); die App wird nie verlassen. Wie die Geste im Web-Export abgefangen wird, entscheidet ein ADR (Open Questions).
- **If die Bildbreite unter 380 dp liegt und „N Brennpunkte“ nicht in `pille_b` passt**: Die Brennpunkte-Pille nimmt die Breite, die ihr Text braucht; Kontor und Nah/Welt teilen sich den Rest, jede mindestens 44 dp. Die Schrift schrumpft nicht.
- **If der Kopf eines Sheets höher ist als der Platz zwischen der Grenze von `sheet_oben` und `daumen_oben`** (Formel `sheet_oben`): Nur die Lesezeilen des Kopfs scrollen, unter der festen Titelzeile und über `daumen_oben`. Titelzeile, Felder und Knopfzeile scrollen nie; Listeneinträge zählen für die Höhe nur bis `daumen_h` und scrollen im Listenbereich (Review-Blocker, 2026-11-19). Auf iPhone SE und 320 × 568 bleiben im Brennpunkt-Sheet eines Hafens 24 dp für die Lesezeilen; die Karte darüber schrumpft auf 320 × 568 dafür auf 80 dp (`kopf_min`; Open Questions, OQ-12). Erscheint dort die N18-Warnung, während auch „Ohne eigenen Nachweis“ steht, springt der Kopf auf die Warnung, nicht an sein Ende (Regel 10, UR16). Reichen die 24 dp nicht für die ganze Warnung, wächst der Kopf um die fehlende Höhe, und die Liste wird kürzer (Regel 10, UR19).
- **If eine Liste mehr Einträge hat, als im Listenbereich Platz finden** (Kontor mit 10 Einträgen, Schiffe dieser Linie, Linien je Hafen, Investieren): Der Listenbereich scrollt in sich; seine Oberkante bleibt bei `daumen_oben`, kein Eintrag steht je darüber (Regel 1). Hat die Oberfläche auch Felder, ist der Listenbereich mindestens einen Eintrag hoch (`liste_min`). Ein angeschnittener Eintrag am oberen Rand zeigt, dass mehr kommt.

**Folge, Hinweise, Gerät**

- **If nach dem Zeitraffer weder ein Stichtag lag noch Brennpunkte offen sind**: Es folgt Ruhe ohne Sheet.
- **If seit dem letzten Besuch mehrere Stichtage lagen**: Ein Abrechnungsbogen zeigt alle gehaltenen Perioden (Wirtschaft und Abrechnung, Verlauf); es gibt keinen Bogen je Stichtag.
- **If der Spieler in der Folge auf die Karte tippt**: Die Folge endet; der Treffer wirkt wie in Ruhe.
- **If der Abrechnungsbogen der Folge am Griff oder mit der Systemgeste Zurück geschlossen wird**: Das wirkt wie „Weiter“; die Folge geht zum nächsten Schritt (UX-Spec `kontor.md`, KZ4, Entscheidung des Nutzers 2026-12-08; Systemgeste: UR18, Entscheidung des Nutzers 2026-12-09).
- **If das Gerät während Senden in das Querformat dreht**: Die Antwort wird verarbeitet; der Spieler sieht sie, wenn das Gerät wieder hoch steht.
- **If ein Hinweisband und ein Sheet zugleich offen sind**: Das Band bleibt sichtbar. Steht ein Band, ist der gesperrte Rand oben 44 dp (`rand_oben_band`, Karte Regel 14), `kf_oben` liegt 20 dp tiefer, und Band samt 44-dp-Trefferfläche liegen ganz über `kf_oben`. Das Sheet beginnt frühestens bei `kf_oben + karte_rest`, der Bogen bei `bogen_oben` mit diesem `kf_oben` (UX-Spec `hauptbildschirm.md`, W3, Entscheidung des Nutzers 2026-12-06).
- **If zwei Bänder zugleich anstehen**: Es steht nur das Band mit dem höchsten Vorrang (Regel 21); fällt es weg, folgt das nächste (W1).
- **If das Einstieg-System (19) eine Oberfläche öffnet, während ein Stapel offen ist**: Der Ruf von 19 ersetzt den Stapel (Einstieg Regeln 10 und 13).
- **If das Linien-Panel für „Takt ändern“ geöffnet werden soll, die Linie aber inzwischen aufgelöst ist**: 17 öffnet nichts und bleibt in Ruhe; Einstieg bestimmt sein Ziel mit dem nächsten Snapshot neu (Regel 27; Einstieg Regel 15).
- **If die Lesesicht eines Fachsystems für eine Oberfläche fehlt oder ungültig ist**: Die betroffene Zeile entfällt; Felder, die von ihr abhängen, sind gesperrt mit „Das geht gerade nicht.“ (eigener Sprachschlüssel `eo_nicht_verfuegbar`). Die übrigen Zeilen bleiben.

**Textgröße** (Nutzerentscheidung 2026-12-14)

- **If die Textgröße des Systems nicht lesbar ist** (iOS im Web; ADR-0009, P8): Das Feld „Textgröße“ steht im Sheet „Darstellung“ mit dem Startwert 100 % (Regel 25). Der Spieler stellt die Größe dort selbst ein; sie gilt nur auf diesem Gerät.
- **If die Textgröße des Systems lesbar ist und über 200 % liegt oder zwischen zwei Stufen**: Der Startwert ist die nächste Stufe darunter, höchstens 200 %. Ein Wert unter 100 % ergibt 100 %, weil die Schrift nie schrumpft (Visual/Audio).
- **If der Geräte-Speicher die Wahl nicht schreiben kann**: Die Stufe wirkt sofort und gilt bis zum Neuladen; die Lesezeile lautet „Gilt nur bis zum Neuladen.“ (Regel 24). Danach gilt wieder der Startwert.
- **If bei 200 % eine Lesezeile oder ein Feldname nicht mehr in seine Zeile passt**: Der Text bricht um, die Feldhöhe richtet sich beim Öffnen danach (Regel 16), und die Lesezeilen über `daumen_oben` scrollen. Kein Bedienelement rückt über `daumen_oben` (Regel 1).

## Dependencies

Mockup: `.playwright-mcp/eo-deps.png`. Begriffe der Schnittstellen stehen in Detailed Design, Interactions.

**Vorgelagert**

| System | Art | Schnittstelle | Status und Gegenrichtung |
| ---- | ---- | ---- | ---- |
| Karte und Netzdarstellung (15) | hart | Treffer, Ausschnitt-Zustand, Element-Rechtecke; Rufe Nah, Welt, Fokus, Linienfilter, Hafenauswahl, Hafenwahl (neu), Sheet-Oberkante; Freihaltezone `leiste_gesamt` | Approved; nennt dieses System; Open Question 3 für 17 hier beantwortet (Formate bestätigt, Hafenwahl neu, Nachzug 1) |
| Brennpunkte und Maßnahmen (9) | hart | Brennpunktliste, Gesamtzahl, Katalog je Brennpunkt, Zustand Bearbeitet, Hinweis „Ohne eigenen Nachweis“, Verweise, Texte `bm_*` | Approved; nennt dieses System |
| Prognose (10) | hart | Stufe, „lohnt ab“, Zustand des Laufs je Kandidat; Eingänge Kandidaten, Öffnen, Schließen, „Katalog neu lesen“ | Approved; nennt dieses System; Open Question 9 hier beantwortet (Regel 15, Nachzug 4) |
| Liniennetz und Takt (3) | hart | Lesesicht Linien, `takt_setzen`, `linie_aufloesen`, Ablehnungstexte | Approved; nennt dieses System (weich) |
| Schiffe und Reisen (5) | hart | Lesesicht je Schiff und Hafen, `zuteilung_vorschau`, `schiffszahl_setzen`, Ablehnungstexte | Approved; nennt dieses System; Ablauf „Schiff ansehen“ weicht ab (K1, Nachzug 2) |
| Engpass und Grundsätze (6) | hart | Lesesicht Kai und Engpässe, Grundsätze, `grundsatz_setzen`, Texte der Wahlen | Approved; nennt dieses System |
| Investitionen und Netzstile (12) | hart | Lesesicht mit Preisen und `erschlossen`, `kauf_vorpruefen`, vier Kaufkommandos, UI-1 bis UI-5 | Approved; nennt dieses System; UI-5 weicht ab (K2a, Nachzug 3) |
| Wirtschaft und Abrechnung (7) | hart | Lesesicht Konto, Stichtage, Perioden, Deckung; `kredit_aufnehmen`, `kredit_tilgen`; Abrechnungsbogen, Kredit- und Tilgen-Sheet, Dispo-Band | Approved; nennt dieses System |
| Simulationskern (1) | hart | `KommandoPort` (`kommando_pruefen`, `kommando_senden`, Antwort und `nicht_gesichert`); `LesesichtPort` (Snapshot mit Besuchsgrenze, `kern_status()` mit Zustand Live und Grund); kein Lesen von Kernzustand außerhalb dieser Ports | Approved; nennt dieses System („keine direkte Abhängigkeit“ beim Lesen) |
| Spielstand (8) | hart | Hinweisbänder, Menü Spielstand, Export, Import, Neue Welt | Approved; nennt dieses System; Ort des Menüs hier beantwortet: Kontor → Spielstand und Hinweisband (Nachzug 4) |
| Fracht und Nachfrage (4) | weich | wartende TEU je Hafen und Ziel, je Linie und Richtung | Approved; nennt dieses System nicht (Nachzug 5) |
| Ereignisse (14) | weich | Ereigniszeile im Hafen-Panel (Lesesicht Regel 13) | Approved; nennt dieses System |
| KI-Reederei (13) | weich | Infokarte fremde Linie, `ki_name` | Approved; nennt dieses System nicht (Nachzug 5) |
| Reederei-Identität (18) | weich | `name`, Hausfarben-Kennung im Bogenkopf | Approved; nennt dieses System |

Ohne ein hartes System fehlt die zugehörige Oberfläche oder ihr Kommando; die übrigen Oberflächen laufen weiter (Edge Cases, Lesesicht fehlt). Ohne die Karte gibt es keine Treffer; Leiste, Brennpunktliste und Kontor bleiben bedienbar.

**Nachgelagert** (16 und 19 Approved; 25 ohne GDD, sein Vertrag bleibt vorläufig, bis es freigegeben ist)

| System | Art | Was es von 17 braucht |
| ---- | ---- | ---- |
| Zeitraffer, Rückkehr, Logbuch (16) | hart | Leiste und Sheets ausgeblendet in Lauf und Rückkehr; Ende der Rückkehr (Knopf, Wischen oder Schließen des hochgezogenen Logbuchs) startet die Folge (Regel 18), der Knopf ruft nicht selbst die Brennpunktliste; Einstieg „Logbuch“ im Kontor ruft „Logbuch öffnen“; 17 liest `neu_ab_s` und `kasse_neu_ab` für Folge und Abrechnungsbogen (16 Regel 18a) (GDD Approved 2026-11-18, Abgleich 2026-11-18) |
| Einstieg (19) | hart | Sheets öffnen, Leistenknöpfe hervorheben, Element-Rechtecke der Leiste; Ruf ersetzt den Stapel; Kopfzeile der Eröffnung, Zielkarte und Zielzeile (Regeln 26 und 27) |
| Zweite Sprache (25, Alpha) | weich | alle Texte über Sprachschlüssel; Pillen und Felder brechen um, statt die Schrift zu verkleinern |

**Nachzüge in anderen GDDs** (je eigene Freigabe des Nutzers in Phase 5; alle sechs erledigt am 2026-11-18)

1. **Karte und Netzdarstellung:** Ruf „Hafenwahl“ als Zustand in die Darstellungstabelle (Abdeckung wie Hafenauswahl; wählbare Häfen frei, nicht erschlossene hohl, gewählte mit Ziffer; Treffer wie bisher, 17 wertet einen Brennpunkt am Hafen als Hafen; Form „nur zeigen“ für Region erschließen; ergänzt 2026-11-18) und in Interactions und Dependencies, Zeile 17. `leiste_h` gehört 17 (Tuning Knobs, Spalte Anmerkung). Open Question 3 für 17 als beantwortet markieren.
2. **Schiffe und Reisen:** Ablauf „Schiff ansehen“: Das Schiffs-Panel öffnet über „Schiffe dieser Linie“ im Linien-Panel und die Schiffsliste im Hafen-Panel; ein Tipp auf einen Rumpf trifft seine Linie (Karte Regel 15). Absatz „Tippziel“ und AC-54 entsprechend ändern; Status-Spalte auf Designed.
3. **Investitionen und Netzstile:** UI-5: Region in der Liste des Investieren-Blatts wählen; die Karte zeigt deren Häfen (Hafenwahl nur zum Zeigen). UI-2 als Bestätigungsstreifen im Sheet. Status-Spalte auf Designed.
4. **Prognose, Spielstand, Brennpunkte und Maßnahmen, Engpass und Grundsätze, Wirtschaft und Abrechnung, Liniennetz und Takt:** Status-Spalten „nicht entworfen“ beziehungsweise „offen“ auf Designed; Prognose Open Question 9 und Spielstand „Ort des Menüs“ als beantwortet markieren.
5. **Fracht und Nachfrage, KI-Reederei:** in Dependencies eine weiche Zeile Entscheidungs-Oberfläche ergänzen (Gegenrichtung).
6. **Systemindex Zeile 17:** Depends On um Simulationskern, Karte und Netzdarstellung, Spielstand ergänzen, weich: Fracht und Nachfrage, Ereignisse (klein), KI-Reederei; Status Designed.

## Visual/Audio Requirements

`art-director`-Linse angewendet (Lean-Modus, Pflicht für UI). Mockup: `.playwright-mcp/eo-va.png`. Grundlage: Art Bible Abschnitte 1 bis 4, besonders Prinzip 3 „Ruhe ist der Normalzustand“, UI-Formgrammatik „Echo der Karte“ und UI-Palette.

**Rückmeldung je Ereignis**

| Ereignis | Bild | Art-Bible-Grund |
| ---- | ---- | ---- |
| Brennpunkt-Sheet öffnet | Sheet fährt in 200 ms von unten ein; die Karte deckt den Rest ab (Karte, Fokus), 17 legt selbst keine Abdeckung | „Fokus entsteht durch Wegnehmen, nicht durch ein zusätzliches Signal“ (Brennpunkt mit Prognose) |
| Prognose fertig | Wort in Knochenweiß in Zeile 2 des Felds, hinter einem kurzen Messing-Strichmuster (Regel 16) | Signalfarben im UI nur als zitierte Marke |
| Prognose läuft | „wird gerechnet“ in Knochen-Zwei neben einer punktierten Knochen-Zwei-Linie; kein Spinner, keine Bewegung | Prinzip 3 |
| Feld gewählt | Umriss 3 dp in Knochenweiß statt 1,5 dp in Knochen-Zwei; keine Füllung, kein Farbwechsel | Form vor Farbe (Visuelle Regel) |
| Feld gesperrt | Name mit Deckkraft 40 %, Grund des besitzenden Systems voll in Knochen-Zwei im Feld, kein Muster; ein Verweis steht in der Knopfzeile (UX-Spec `brennpunkt.md`, K6, Entscheidung des Nutzers 2026-12-07) | Zustand nie nur über Farbe |
| Senden | Primärknopf im Druckzustand; nach `sichern_verzug_ms` Umriss mit „Wird gesichert“; ohne Spinner, ohne Pulsieren | Prinzip 3, „Pulsieren und Glow ausgeschlossen“ |
| Angenommen | „Maßnahme gesetzt“ mit zitierter V-Kerbe des Nachweises am Eintrag | Nachweis-Form (Festlegungen, Nachweis) |
| Abgelehnt, `nicht_gesichert` | Text des Kerns oder Grund am Knopf beziehungsweise Eintrag, Knochenweiß; kein Rot | Zinnober nur am Engpass |
| Engpass in Liste und Sheet-Kopf | kleine gekerbte Zinnober-Raute als Zitat, nie roter Text | UI-Palette, Signalfarben |
| Destruktive Aktion (`linie_aufloesen`) | Umriss-Knopf mit Icon im Bestätigungsstreifen | „Destruktive Aktionen: kein Zinnober“ |
| Abrechnungsbogen | Knochenweiß-Bogen ab `bogen_oben`, Kopf als Petrol-Band mit Hausfarben-Kennung, Karte darüber als Petrol-Einsatz; Messing nur im Einsatz; „Weiter“ als Petrol-Pille | Abrechnung und Investition, Prinzip 2 |
| Dispo-Band | Umriss-Band mit Icon und Satz in Petrol (im Bogen) beziehungsweise Knochenweiß (im Kontor); keine Signalfarbe | Speicher-Warnung analog, kein Zinnober |
| Hinweisband (Spielstand) | Petrol-Hoch mit Knochenweiß-Text und Umriss-Icon | Einstieg, Speicher-Warnung im Tab |
| Zeitzeile | Petrol-Tief, deckend, Kante in Petrol-Hoch; Uhrzeit Knochenweiß, Ereignis Knochen-Zwei | Leiste, Ruhe als Normalzustand |
| Leiste, Brennpunkte offen | Knochenweiß-Pille mit Zahl; ohne offene Brennpunkte Umriss | Primärbutton Knochenweiß, Ruhe als Normalzustand |

**Form und Stil**

- Panels und Sheets Petrol-Hoch `#184C58`, Radius 12 dp oben; Text Knochenweiß `#ECE4D4` (7,51:1) oder Knochen-Zwei `#C8C0B0` (5,25:1). Bogen Knochenweiß mit Petrol-Text (10,51:1). Leiste Petrol-Tief `#082C38` mit Knochenweiß-Text (11,64:1; UX-Spec `hauptbildschirm.md`, Accessibility). Die Textpaare der Oberfläche liegen damit zwischen 5,25:1 und 11,64:1 (Art Bible, UI-Palette).
- Alle Knöpfe und Maßnahmen-Felder sind Pillen. Winkel unter 90 Grad nur in zitierten Marken (Engpass-Raute, V-Kerbe).
- Primärknopf Knochenweiß mit Petrol-Text; nie Hausfarbe. Hausfarbe erscheint in 17 nur als Kennung im Bogenkopf und als Linienzeichen in Listen.
- Die Schrift schrumpft nie; lange Texte brechen um (Edge Cases, Dependencies Zweite Sprache).

**Bewegung** (Rahmen der Karte: 150 bis 250 ms)

| Übergang | Dauer |
| ---- | ---- |
| Sheet öffnen | 200 ms, von unten |
| Sheet schließen, zurückfedern (`zieh_zu`) | 150 ms |
| Ebene 2 ersetzt Ebene 1 und zurück; Stapel rückt nach (Regel 5) | 150 ms Überblendung (UR7, Entscheidung des Nutzers 2026-12-09) |
| Bestätigungsstreifen auf und zu | 150 ms |
| Abrechnungsbogen öffnen | 250 ms, von unten |
| Leiste aus und ein (Zeitraffer) | 150 ms |

Reduzierte Bewegung stellt das Feld „Bewegung reduzieren“ in Kontor → „Darstellung“ (UR2): „System“ (Vorgabe) folgt der Systemeinstellung (`prefers-reduced-motion`, ob Safari sie im Web-Export meldet, ist offen: Zeitraffer OQ-5), „An“ gilt immer, „Aus“ nie (BF3 B); kann der Geräte-Speicher die Wahl nicht schreiben, gilt sie bis zum Neuladen (Regel 24, UR4). Bei reduzierter Bewegung springen alle Übergänge sofort in den Endzustand, die Heckwelle ruht, und der Zeitraffer läuft nicht ab (Zeitraffer Regel 9). Ausgeschlossen sind Pulsieren, Glow, Spinner, Zinnober als Fläche oder Text und Bewegung in Ruhe.

**Audio**

Im MVP spielt 17 keine Töne und nutzt keine Haptik (Entscheidung des Nutzers 2026-11-17; Konzept „Audio minimal“). 17 meldet die Signale Sheet geöffnet, Sheet geschlossen, Kommando angenommen, Kommando abgelehnt und Bogen geöffnet, damit Audio (26, Alpha) sie ohne Änderung an 17 mit Tönen belegen kann.

> **Asset-Spec-Hinweis:** 17 braucht außer einem Icon-Satz (Umriss: Hinweis, Dispo, Auflösen, Zurück, Griff) keine eigenen Bild-Assets; Marken werden aus den Formen der Karte zitiert.

## Game Feel

Mockup: `.playwright-mcp/eo-feel.png`. Gefühl: am Kontortisch. Wählen ist leicht und sofort, Bestätigen hat einen kurzen, spürbaren Moment, danach ist wieder Ruhe.

| Ziel | Wert | Messung |
| ---- | ---- | ---- |
| Wahl eines Maßnahmen-Felds sichtbar | im nächsten Bild nach Finger hoch (höchstens 16 ms bei 60 Bildern/s); Primärknopf im selben Bild frei | Bildaufnahme am Referenzgerät |
| Sheet nach Kartentreffer | beginnt höchstens 33 ms nach der Meldung der Karte, fährt in 200 ms ein (AC-40) | Zeitstempel Meldung gegen erstes Bild der Bewegung |
| Druckzustand | solange der Finger auf einem Knopf oder Feld liegt: Füllung Knochen-Zwei; auf einem Listeneintrag: Fläche Knochen-Zwei 25 % hinter dem Eintrag (UR7, Entscheidung des Nutzers 2026-12-09); Loslassen außerhalb ist kein Tipp | Sichtprüfung |
| Senden bis Antwort | Druckzustand bleibt; „Wird gesichert“ erst nach `sichern_verzug_ms` (Startwert 100, Bereich 50 bis 300, data file), damit der Text bei der gemessenen Bestätigung (Spike 3, im Mittel 2,44 ms) nicht aufblitzt | Bildaufnahme mit `FAKE_KERN` (AC-16) |
| Griff ziehen | Sheet folgt dem Finger 1:1, höchstens ein Bild Versatz | Bildaufnahme am Referenzgerät |
| Loslassen unter `zieh_zu` | Sheet fährt in 150 ms ease-out zurück, ohne Überschießen | Sichtprüfung |

- **Gewicht.** Kein Federn, kein Überschießen, kein Nachschwingen; alle Kurven ease-out oder ease-in-out wie auf der Karte (Karte, Game Feel).
- **Listen im Sheet** (Schiffe dieser Linie, Linien je Hafen, Investieren) scrollen mit dem Schwung des Systems und mit Gummiband nur an den Enden (Entscheidung des Nutzers 2026-11-17). Die Karte bleibt ohne Schwung.
- **Kein Tipp-Echo.** Kein Ring, Puls oder Farbblitz. Die Antwort ist der Zustand selbst: Umriss, Sheet, Text am Knopf.
- **Unterbrechung.** Ein Tipp während eines Übergangs setzt den Übergang ans Ende; die Eingabe gilt im Endzustand. Während Senden verfallen Tipps (Regel 11).
- **Reduzierte Bewegung** (Feld „Bewegung reduzieren“ in „Darstellung“ auf „An“ oder auf „System“ bei gesetzter Systemeinstellung; UR2). Alle Übergänge springen sofort in den Endzustand (Visual/Audio); die Zeitziele für die erste Antwort gelten unverändert.

## UI Requirements

`ux-designer`-Linse angewendet (Lean-Modus, nicht eigens konsultiert). Mockup: `.playwright-mcp/eo-ui.png`. Bestand und Abläufe stehen in Detailed Design (Regel 8, States and Transitions); hier stehen die Anforderungen, die für alle Oberflächen gelten, und der Zuschnitt der UX-Specs.

**Flüsse**

| Einstieg | Weg | Ende |
| ---- | ---- | ---- |
| Leiste „Brennpunkte“ | Brennpunktliste (1) → Brennpunkt-Sheet (2) → Investieren oder Hafen (ersetzt 2) | Bestätigen oder Schließen |
| Leiste „Kontor“ | Kontor (1) → Abrechnungsbogen, Investieren, Grundsätze, Kredit, Tilgen, Darstellung oder Spielstand (2); „Logbuch“ ruft das Blatt von 16 | Schließen |
| Leiste „Nah“/„Welt“ | Ruf an die Karte | kein Sheet |
| Kartentreffer | Brennpunkt, Hafen, Linie, Fremde Linie (1) → Hafen, Linie, Schiff (2) | Schließen oder Treffer „leer“ |
| „Neue Linie“ oder „Direkte Linie planen“ | Investieren-Blatt im Zustand Linie anlegen: Hafenwahl → Takt wählen → Bestätigungsstreifen | Kaufen; „Abbrechen“ → Liste des Blatts; „‹ Zurück“ → Herkunft |
| Ende des Zeitraffers | Nachweis-Folge, falls bereit → Abrechnungsbogen, falls Stichtag → Brennpunktliste, falls offen | Ruhe |
| Hinweisband | Menü Spielstand (1) | Schließen |

**Für alle Oberflächen**

- **Einhand.** Jedes Bedienelement misst mindestens 44 × 44 dp. Felder, Primärknöpfe, Knöpfe des Bestätigungsstreifens, Verweise und alle Listeneinträge liegen unter `daumen_oben`; lange Listen scrollen im Listenbereich, der neben Feldern mindestens einen Eintrag hoch ist (`liste_min`). Die Reiter des Grundsätze-Blatts liegen als Zeile darunter (R). Darüber stehen nur Lesezeilen (nur sie dürfen dort scrollen) und die drei benannten Ansichts-Elemente Hinweisband, Griff und „‹ Zurück“ (Regel 1, Formel `daumen_oben`).
- **Höchstens 3 Maßnahmen je Screen** (Regel 3, Säule 2).
- **Text.** Kontrast mindestens 4,5:1; die UI-Palette liefert 5,25:1 bis 11,64:1 (Knochen-Zwei auf Petrol-Hoch bis Knochenweiß auf Petrol-Tief; Art Bible, UI-Palette). Die Schrift schrumpft nie. Schriftrollen im MVP mit festen Größen (UX-Spec `hauptbildschirm.md`, D2 „Lesbar“, Entscheidung des Nutzers 2026-12-06): Titel 17 dp, Feld 15 dp, Nebentext 13 dp, Pille 13 dp, Band 13 dp, Hafenname 12 dp (Karte). Lange Texte brechen um.
- **Zustand nie nur über Farbe.** Gewählt, gesperrt, gesetzt und Engpass tragen jeweils eine Form oder einen Text (Visual/Audio).
- **Keine Tastatur** außer „Import als Text“ im Menü Spielstand und dem Namensfeld im Gründungsblatt (Regel 13).
- **Nur Hochformat**; im Querformat zeigt 17 nur einen Hinweis (Regel 23).
- **Reduzierte Bewegung** nach dem Feld „Bewegung reduzieren“ in Kontor → „Darstellung“, Vorgabe „System“ (Visual/Audio, BF3 B, UR2).
- **Texte** nur über Sprachschlüssel der besitzenden Systeme; eigene Schlüssel von 17 tragen das Präfix `eo_`.
- **Screenreader** im MVP nicht vorgesehen; Lesesicht und AccessKit im Web sind eine Open Question.

**Zuschnitt der UX-Specs** (Vorschlag für `/ux-design`)

| UX-Spec | Inhalt |
| ---- | ---- |
| `design/ux/hauptbildschirm.md` | Leiste, Zonen, Hinweisband, Schriftrollen; gemeinsam mit der Karte (deren UX Flag) |
| `design/ux/brennpunkt.md` | Brennpunktliste, Brennpunkt-Sheet, Prognose-Zeile, Verweise |
| `design/ux/panels.md` | Hafen-, Linien-, Schiffs-Panel, Fremde Linie |
| `design/ux/kontor.md` | Kontor (mit Einträgen Logbuch und Darstellung), Darstellung-Sheet, Abrechnungsbogen, Kredit, Tilgen, Grundsätze-Blatt, Dispo-Band |
| `design/ux/investieren.md` | Investieren-Blatt, Bestätigungsstreifen, Linie anlegen mit Hafenwahl, Nach dem Schiffskauf |
| `design/ux/spielstand.md` | Menü Spielstand, Export, Import, Neue Welt |

> **📌 UX Flag — Entscheidungs-Oberfläche**: Dieses System hat UI-Anforderungen. In Phase 4 (Pre-Production) mit `/ux-design` die UX-Specs oben anlegen, **bevor** Epics geschrieben werden. Stories mit UI zitieren `design/ux/[screen].md`, nicht dieses GDD.

## Cross-References

Mockup: `.playwright-mcp/eo-xr.png`. Abgleich mit Dependencies: alle 13 vorgelagerten GDDs stehen hier, dazu Konzept, Art Bible und das GDD Zeitraffer, Rückkehr, Logbuch (Approved). Zweite Sprache (25) hat noch kein GDD und daher keine Zeile; Einstieg (19) steht unter Nachgelagert.

| Dieses Dokument nutzt | Quelle | Art | Stelle hier |
| ---- | ---- | ---- | ---- |
| Säule 2 (Tiefe in einfacher Hand, N Maßnahmen je Screen), Säule 3 (Prognose als Wort), Hochformat, Einhandbedienung | `design/gdd/game-concept.md` | Vorgabe | Overview; Regeln 1, 3, 16; `daumen_oben` |
| UI-Formgrammatik, UI-Palette, Prinzipien 2 und 3, Brennpunkt mit Prognose, Abrechnung und Investition, Kontraste | `design/art/art-bible.md` Abschnitte 1–4 | Regel | Visual/Audio; Regeln 4, 7, 22 |
| Treffer-Tabelle (Regel 15), Rufe, `auto_versatz`, `rand_oben`, `kf_oben`, Bewegung 150–250 ms, kein Schwung | `design/gdd/karte-und-netzdarstellung.md` | Schnittstelle, Wert | Regeln 17–20; `sheet_oben`; Game Feel |
| Brennpunktliste, `brennpunkt_max` 3, `massnahmen_je_brennpunkt` 3, Katalog, Verweise, Texte `bm_*` | `design/gdd/brennpunkte-und-massnahmen.md` | Regel, Wert, Text | Regeln 3, 9, 10; Edge Cases |
| Stufe, „lohnt ab“, ein Lauf zugleich, Abschluss bei Bestätigen (Regel 12), Open Question 9 | `design/gdd/prognose.md` | Schnittstelle | Regeln 14–16 |
| Kommandos, `kommando_pruefen`, Journal-Bestätigung (Regeln 11, 26), `nicht_gesichert`, Live, Besuchsgrenze, Spike 3 (2,44 ms) | `design/gdd/simulationskern.md` | Schnittstelle, Wert | Regeln 9, 11, 12; `sichern_verzug_ms` |
| `takt_setzen`, `linie_aufloesen`, `hafen_nicht_erschlossen`, `haefen_zahl` | `design/gdd/liniennetz-und-takt.md` | Kommando, Text | Regel 19; Edge Cases |
| Lesesicht Schiff, `schiffszahl_setzen`, Ablauf „Schiff ansehen“ (AC-54) | `design/gdd/schiffe-und-reisen.md` | Schnittstelle | Regel 17 (K1); Nachzug 2 |
| Kai, Grundsätze, `grundsatz_setzen` | `design/gdd/engpass-und-grundsaetze.md` | Kommando, Text | Regel 8 (Grundsätze-Blatt) |
| UI-1 bis UI-5, `kauf_vorpruefen`, Kaufkommandos | `design/gdd/investitionen-und-netzstile.md` | Ablauf | Regeln 7, 8, 19 (K2a); Nachzug 3 |
| Abrechnungsbogen von selbst nach Stichtag (AC-48), Kredit- und Tilgen-Sheet, Dispo-Band, unteres Drittel | `design/gdd/wirtschaft-und-abrechnung.md` | Ablauf, Vorgabe | Regeln 13, 18, 22; `daumen_anteil` |
| Hinweisbänder, Menü Spielstand, unteres Drittel | `design/gdd/spielstand.md` | Ablauf | Regel 21 |
| Wartende TEU je Hafen und Linie | `design/gdd/fracht-und-nachfrage.md` | Lesesicht | Regel 8 (Hafen-, Linien-Panel) |
| Ereigniszeile (Regel 13) | `design/gdd/ereignisse.md` | Lesesicht | Regel 8 (Hafen-Panel) |
| Infokarte fremde Linie, `ki_name` | `design/gdd/ki-reederei.md` | Lesesicht | Regel 8 (Fremde Linie) |
| Rückkehr-Halbblatt, Ende der Rückkehr, „Logbuch öffnen“ | `design/gdd/zeitraffer-rueckkehr-logbuch.md` (Approved) | Schnittstelle | Regel 18; Kontor; Dependencies |
| Godot-UI: Control-Knoten, Safe Area, Dual-Focus ab 4.6 | `docs/engine-reference/godot/modules/ui.md` | Technik | Open Questions |

## Acceptance Criteria

`qa-lead`-Linse angewendet (Lean-Modus, Abschnitt mit hohem Risiko). Mockup der Abdeckung: `.playwright-mcp/eo-ac.png`.

**Fixtures.** `EO_REF`: Bild 390 × 844 dp, Safe Area 47 oben und 34 unten, alle Werte auf Startwert. `EO_SE`: 375 × 667, Safe Area 20 und 0. `EO_KLEIN`: 320 × 568, Safe Area 20 und 0. `FAKE_KARTE`: Double der Karte, das Treffer sendet und Rufe samt Sheet-Oberkante protokolliert. `FAKE_LS`: Fake-Lesesichten je Fachsystem, die Tests direkt setzen (Dependency Injection, kein Simulationskern). `FAKE_KERN`: Double von `KommandoPort` und `LesesichtPort.kern_status()` mit einstellbarer Antwort auf `kommando_pruefen`, `kauf_vorpruefen` und Kommandos (angenommen, Grund, `nicht_gesichert`), einstellbarer Verzögerung bis zur Journal-Bestätigung und Schalter Live. `Stufen-Double`: das Double der Prognose (Prognose, Acceptance Criteria), das je Kandidat Stufe, „lohnt ab“ und Zustand vorgibt und Läufe protokolliert. `FAKE_16`: Double von Zeitraffer, Rückkehr, Logbuch, das Beginn des Laufs und „Ende der Rückkehr“ meldet und „Logbuch öffnen“ protokolliert. `BM_R`: Brennpunkt „Rotterdam · Engpass · Kai“ mit drei annehmbaren Maßnahmen (`schiffszahl_setzen(Nord, 4)`, `grundsatz_setzen(bei_stau, kurz_laden)`, `takt_setzen(Süd, 43 200)`) und dem Verweis „Kai bauen“. Logic-Tests liegen unter `tests/unit/entscheidungs_oberflaeche/`, Integration unter `tests/integration/entscheidungs_oberflaeche/`, Belege unter `production/qa/evidence/`. Toleranz für dp-Werte ±0,5 dp. UI-Prüfungen laufen mit `playwright@claude-plugins-official` im Web-Build.

**Logic: Formeln (automatisiert)**

- **AC-1** (`leiste_gesamt`) **GIVEN** `EO_REF` und `EO_SE`, **WHEN** die Leiste gemessen wird, **THEN** ist sie 106 und 72 dp hoch. Mit der Untergrenze `leiste_h` = 56 bei `EO_REF` ist sie 90 dp, die Pillen sind 44 dp hoch.
- **AC-2** (`pille_b`) **GIVEN** `EO_REF` und `EO_KLEIN`, **WHEN** die Leiste aufgebaut wird, **THEN** ist jede Pille 114 dp beziehungsweise 90,7 dp breit.
- **AC-3** (`daumen_oben`) **GIVEN** `EO_REF`, `EO_SE` und `EO_KLEIN`, **WHEN** `daumen_oben` gerechnet wird, **THEN** ist er für eine Oberfläche ohne Felder 555,7, 451,3 und 385,3 dp (Drittel; KO13). Mit `daumen_anteil` = 0,30 bei `EO_REF` ist er 581,1 dp. Für das Brennpunkt-Sheet von `BM_R` (`zeile_h` 60, 80 und 80; `liste_min` 60, die Höhe von „Hafen ansehen“ auf allen drei Bildern, UR17) ist er 506, 303 und 204 dp; bei `EO_SE` und `EO_KLEIN` ist `daumen_h` 364.
- **AC-4** (`bedien_h`) **GIVEN** `BM_R` in `EO_REF`, **WHEN** das Brennpunkt-Sheet aufgebaut wird, **THEN** liegen die drei Felder und die Knopfzeile in den untersten 244 dp über der Safe Area (Oberkante des ersten Felds bei 566 dp); in der Knopfzeile stehen links „Kai bauen ›“, rechts „Maßnahme bestätigen“, je 175 dp breit.
- **AC-5** (`sheet_oben`) **GIVEN** `EO_REF`, **WHEN** ein Sheet mit `inhalt_h` 314 dp, ein Sheet mit 100 dp, das Brennpunkt-Sheet von `BM_R` (Kopf 94) und das Kontor mit 10 Einträgen (Kopf 80) öffnen, **THEN** meldet 17 an `FAKE_KARTE` die Oberkanten 496, 570, 400 und 463,7 dp; beim Kontor zählt `unten_h` 254,3 statt 496, und der Kopf endet bei 555,7. Ein Sheet mit `inhalt_h` 600 dp erhält 271 dp, bei stehendem Hinweisband 291 dp (W3). **GIVEN** `EO_KLEIN`, **WHEN** das Brennpunkt-Sheet von `BM_R` öffnet, **THEN** meldet 17 die Oberkante 124 dp; die Titelzeile steht fest, die Lesezeilen scrollen in 24 dp bis 204 dp, und Felder, „Hafen ansehen“ und Knopfzeile bewegen sich dabei nicht. Bei `EO_SE` ist die Oberkante 223 dp.
- **AC-6** (`bogen_oben`) **GIVEN** `EO_REF`, **WHEN** der Abrechnungsbogen öffnet, **THEN** liegt seine Oberkante bei 231 dp, und `FAKE_KARTE` erhält 231 als Sheet-Oberkante. Steht ein Hinweisband, sind es 251 dp (W3).
- **AC-7** (`zieh_zu`) **GIVEN** `EO_REF` mit Sheet ab 496 dp, **WHEN** der Griff 94 dp und 95 dp nach unten gezogen und losgelassen wird, **THEN** fährt das Sheet beim ersten Mal in 150 ms zurück und schließt beim zweiten Mal. Ein Sheet ab 271 dp schließt erst ab 96 dp Zug, das Hafenwahl-Sheet (ab 570 dp) schon ab 72 dp Zug.

**Logic: Regeln (automatisiert)**

- **AC-8** (Regel 1) **GIVEN** jede Oberfläche aus Regel 8 mit `FAKE_LS` in `EO_REF`, **WHEN** die Bedienelemente vermessen werden, **THEN** misst jedes mindestens 44 × 44 dp, und jedes Bedienelement liegt ganz unter `daumen_oben` außer Hinweisband, Griff und „‹ Zurück“; die Reiter des Grundsätze-Blatts liegen ganz darunter (R). Im Kontor mit 10 Einträgen (offene Schuld) beginnt der Listenbereich bei 555,7 dp, direkt unter dem Kopf, zeigt den ersten Eintrag ganz und scrollt; nach Scrollen bis zum Ende liegt „Spielstand“ ganz unter `daumen_oben`, und kein Eintrag erscheint je darüber. Dasselbe gilt in `EO_SE` mit Listenbereich ab 451,3 dp.
- **AC-9** (Regel 2) **GIVEN** `FAKE_LS` mit 3 gemeldeten Brennpunkten, davon 1 mit gesetzter Maßnahme, **WHEN** die Leiste gezeichnet wird, **THEN** steht links „2 Brennpunkte“ als Knochenweiß-Fläche, in der Mitte „Kontor“, rechts „Nah“. Mit 0 offenen steht „Brennpunkte“ als Umriss. Nach einem Tipp auf „Nah“ erhält `FAKE_KARTE` den Ruf Nah, und der Knopf zeigt „Welt“.
- **AC-10** (Regel 3) **GIVEN** `FAKE_LS` mit einem Brennpunkt, dessen Katalog 4 annehmbare Maßnahmen liefert, **WHEN** das Brennpunkt-Sheet öffnet, **THEN** zeigt es genau 3 Maßnahmen-Felder in Lieferreihenfolge. Kein Screen aus Regel 8 zeigt mehr als 3 Maßnahmen-Felder.
- **AC-11** (Regel 5) **GIVEN** das Brennpunkt-Sheet von `BM_R` in `EO_REF`, `EO_SE` und `EO_KLEIN`, **WHEN** es aufgebaut wird, **THEN** liegt „Hafen ansehen“ als Listeneintrag direkt über dem ersten Feld, 60 dp hoch, ganz unter `daumen_oben` (506 bis 566, 303 bis 363 und 204 bis 264 dp). **GIVEN** dasselbe Sheet aus der Liste (Ebene 2), **WHEN** „Hafen ansehen“ getippt und dann „‹ Zurück“ getippt wird, **THEN** rückt der Stapel nach: Das Brennpunkt-Sheet ist Ebene 1, das Hafen-Panel Ebene 2, die Brennpunktliste ist geschlossen; „‹ Zurück“ führt zum Brennpunkt-Sheet. **GIVEN** Kontor → Investieren → „Neue Linie“ mit 2 gewählten Häfen, **WHEN** „Abbrechen“ getippt wird, **THEN** zeigt das Investieren-Blatt seine Liste, `FAKE_KARTE` erhält das Ende der Hafenwahl, `FAKE_KERN` kein Kommando; **WHEN** stattdessen „‹ Zurück“, **THEN** ist das Kontor offen. Aus „Direkte Linie planen“ führt „‹ Zurück“ zum Brennpunkt-Sheet. Ein Tipp auf „Kontor“ in der Leiste ist bei offenem Stapel nicht möglich, weil die Leiste verdeckt ist; ein Kartentreffer Hafen ersetzt den Stapel durch das Hafen-Panel auf Ebene 1.
- **AC-12** (Regel 6) **GIVEN** ein offenes Linien-Panel, **WHEN** `FAKE_KARTE` „leer“ meldet, **THEN** schließt der Stapel, `FAKE_KARTE` erhält das Ende des Linienfilters und die Oberkante 844 (H).
- **AC-13** (Regel 7) **GIVEN** das Investieren-Blatt aus dem Kaikauf im Hafen-Panel (Hafen bekannt) mit annehmbarem `kai_kaufen`, **WHEN** der Eintrag getippt wird, **THEN** klappt im selben Sheet ein Bestätigungsstreifen mit Preis, Kasse danach, Nachweis-Hinweis und „nicht rückbaubar“ auf; er ersetzt den Listenbereich, direkt unter `daumen_oben` steht der Eintrag „Hafen: Rotterdam · ändern ›“ (48 dp), und der Stapel bleibt bei 2 Ebenen. „Abbrechen“ schließt nur den Streifen. **GIVEN** im Linien-Panel ist eine Schiffszahl gewählt, **WHEN** „Linie auflösen“ den Streifen öffnet, **THEN** sind Felder und Liste ersetzt und die Wahl ist verworfen (Z3). Bei `linie_aufloesen` ist der Ausführen-Knopf ein Umriss ohne Zinnober.
- **AC-14** (Regel 9) **GIVEN** `FAKE_KERN` lehnt `takt_setzen(Süd, 43 200)` mit `takt_unveraendert` ab, **WHEN** das Sheet von `BM_R` öffnet, **THEN** ist das Feld gedimmt und trägt „Dieser Takt gilt schon.“; es erscheint kein Dialog, und die Prognose erhält nur 2 Kandidaten.
- **AC-15** (Regel 10) **GIVEN** das Sheet von `BM_R`, **WHEN** „Kurz laden“ einmal, dann noch einmal getippt wird, **THEN** ist es nach dem ersten Tipp gewählt (Umriss 3 dp Knochenweiß, keine Füllung) und der Primärknopf frei, nach dem zweiten nicht mehr gewählt und der Knopf gesperrt. `FAKE_KERN` hat kein Kommando erhalten. **GIVEN** ein Linien-Panel mit 4 Schiffen, **WHEN** + und danach − getippt wird, **THEN** besteht nach + eine Wahl mit Ziel 5, nach − ist das Ziel wieder 4 und die Wahl aufgehoben (P8).
- **AC-16** (Regel 11) **GIVEN** `FAKE_KERN` mit 300 ms Verzögerung und Antwort „angenommen“, **WHEN** „Kurz laden“ gewählt und bestätigt wird, **THEN** zeigt der Knopf bis 100 ms den Druckzustand und von 100 bis 300 ms „Wird gesichert“; bei 50 ms Verzögerung erscheint der Text nie. In der ganzen Wartezeit ändern Tipps auf Felder, Griff und Karte nichts; danach trägt der Eintrag „Maßnahme gesetzt“, das Sheet ist offen, und der `Stufen-Double` protokolliert einen neuen Lauf mit 2 Kandidaten. Mit Antwort `nicht_gesichert` steht der Text des Kerns am Knopf, und die Wahl bleibt.
- **AC-17** (Regel 12) **GIVEN** eine Wahl im Linien-Panel und `FAKE_KERN` schaltet auf nicht Live, **WHEN** das Sheet gezeichnet wird, **THEN** trägt der Primärknopf „Netz holt auf“ und ist gesperrt; die Wahl bleibt, und die Prognose-Zeile zeigt „wird gerechnet“ (BP-OQ-11 b). Schaltet er zurück auf Live, ist der Knopf nach der erneuten Prüfung frei. Solange der Kern nicht Live ist, bleiben im Menü Spielstand „Neue Welt“ und „Ersetzen“ beim Import bedienbar (SZ2).
- **AC-18** (Regel 13) **GIVEN** Kredit- und Tilgen-Sheet, **WHEN** sie geöffnet werden, **THEN** gibt es genau vier Stufen-Chips und kein Textfeld; kein Bildschirm außer „Import als Text“ und dem Gründungsblatt öffnet die Tastatur. Dort stehen Textfeld und Knopfzeile direkt über der Oberkante der Tastatur, und auf `EO_KLEIN` bleibt die Titelzeile sichtbar (SP5).
- **AC-19** (Regeln 14, 15) **GIVEN** `BM_R` mit `Stufen-Double`, **WHEN** das Sheet öffnet, dann ein Snapshot mit gleichem Katalog und danach ein Snapshot mit geändertem Ziel einer Maßnahme eintrifft, **THEN** protokolliert der Double genau 2 Läufe (Öffnen, zweiter Snapshot) und einmal „Katalog neu lesen“. Öffnet das Hafen-Panel als Ebene 2, ist der Lauf verworfen; nach „‹ Zurück“ startet ein dritter.
- **AC-20** (Regel 16) **GIVEN** der `Stufen-Double` gibt „Plus · groß · lohnt ab morgen“, „Minus · mittel“ und „kaum Wirkung“ vor, **WHEN** das Sheet von `BM_R` gezeichnet wird, **THEN** steht je Feld in Zeile 2 unter dem Maßnahmennamen genau dieser Text hinter einem Messing-Strichmuster, und kein Text im Sheet enthält eine Ziffer außer in Titel, Beleg und Maßnahmennamen. Liefert der Double 200 ms nichts, steht „wird gerechnet“. Ist eine Stufe vorläufig, endet die Zeile auf „ · vorläufig“ (L1). Die Felder sind auf `EO_REF` 60 dp, auf `EO_SE` und `EO_KLEIN` 80 dp hoch (`zeile_h`), und die Höhe ändert sich nicht, wenn die Stufen nachreifen (K10). Ein Maßnahmenname, der nicht in Zeile 1 passt, macht alle Felder des Sheets 80 dp hoch und wird nicht gekürzt (K11).
- **AC-21** (Regel 17) **GIVEN** `FAKE_KARTE`, **WHEN** nacheinander Brennpunkt Rotterdam, Hafen Hamburg, eigene Linie Nord, fremde Linie und leer gemeldet werden, **THEN** öffnen Brennpunkt-Sheet (Ruf Fokus), Hafen-Panel (Ruf Hafenauswahl), Linien-Panel (Ruf Linienfilter), Infokarte ohne Knöpfe (kein Ruf), und zuletzt schließt der Stapel. Kein Treffer öffnet das Schiffs-Panel.
- **AC-22** (Regel 18) **GIVEN** `FAKE_16` meldet „Ende der Rückkehr“, seit dem letzten Besuch lag ein Stichtag, und 2 Brennpunkte sind offen, **WHEN** die Folge läuft, **THEN** öffnet zuerst der Abrechnungsbogen mit „Weiter“, nach „Weiter“ die Brennpunktliste. Ohne Stichtag öffnet direkt die Liste; ohne Stichtag und ohne offene Brennpunkte bleibt Ruhe. Vom Beginn des Laufs bis „Ende der Rückkehr“ ist die Leiste verdeckt. Der Eintrag „Logbuch“ im Kontor ersetzt den Stapel: Der Stapel ist weg, das Blatt von 16 ist offen, und `FAKE_16` protokolliert „Logbuch öffnen“ (KO9). **GIVEN** zusätzlich ein Nachweis, der bei offenem Halbblatt Bereit wurde, **WHEN** „Ende der Rückkehr“ kommt, **THEN** öffnet der Abrechnungsbogen erst nach Halten plus Obergrenze des Schließens ab dem Wechsel nach Gesehen. Mit einem Tipp auf die Karte öffnet er sofort nach dem Schlussbild.
- **AC-23** (Regel 19) **GIVEN** Linie anlegen mit wählbaren Häfen Hamburg, Rotterdam, New York, Dakar und nicht erschlossenem Savannah, **WHEN** Hamburg, New York, Savannah, Dakar, Rotterdam und noch einmal New York gemeldet werden, **THEN** erhält `FAKE_KARTE` Hafenwahl-Rufe mit den Folgen [Hamburg], [Hamburg, New York], unverändert mit Satz „Dieser Hafen ist noch nicht erschlossen.“, [Hamburg, New York, Dakar], [Hamburg, New York, Dakar, Rotterdam], [Hamburg, Dakar, Rotterdam]; „Weiter: Takt wählen“ ist ab 2 Häfen frei. Ein fünfter wählbarer Hafen bei 4 gewählten lässt die Auswahl unverändert und ergibt „Eine Linie braucht 2 bis 4 Häfen.“ (IV13). **GIVEN** Kontor → Investieren → Kai kaufen, Hamburg mit 4 Kais, **WHEN** der Eintrag getippt wird, **THEN** erhält `FAKE_KARTE` „Hafenwahl, ein Hafen“ mit Hamburg hohl; ein Treffer Rotterdam wählt Rotterdam, ein Treffer Dakar ersetzt die Wahl, ein Treffer Hamburg ändert nichts, und „Weiter“ öffnet den Bestätigungsstreifen für Dakar (IV10). **GIVEN** „Direkte Linie planen“ aus `BM_R`, **WHEN** `FAKE_KARTE` „Brennpunkt Rotterdam (Hafen)“ meldet, **THEN** wird Rotterdam herausgenommen und beim nächsten solchen Treffer wieder angehängt; ein Treffer „leer“ oder „Brennpunkt an Linie“ ändert nichts und schließt nichts. **GIVEN** Investieren mit „Nächste Region: Westafrika“, **WHEN** der Eintrag getippt wird, **THEN** erhält `FAKE_KARTE` „Hafenwahl, nur zeigen“ mit den Häfen der Region, und jeder Treffer bleibt ohne Wirkung, bis „Abbrechen“ oder „Kaufen“.
- **AC-24** (Regel 20) **GIVEN** `FAKE_KARTE` protokolliert Oberkanten, **WHEN** Brennpunkt-Sheet öffnet, Hafen-Panel als Ebene 2 folgt, „‹ Zurück“ getippt und dann geschlossen wird, **THEN** erhält die Karte 4 Meldungen in dieser Reihenfolge, die letzte mit 844.
- **AC-25** (Regel 22) **GIVEN** `FAKE_LS` mit Kasse unter null, **WHEN** Kontor und Bogen öffnen, **THEN** steht das Dispo-Band in beiden Köpfen und nirgends über der Karte.
- **AC-26** (Regel 23) **GIVEN** offenes Linien-Panel mit Wahl, **WHEN** das Bild auf 844 × 390 wechselt und zurück, **THEN** zeigt 17 dazwischen nur den Querformat-Hinweis, nimmt keine Eingabe an, und danach ist das Panel mit derselben Wahl offen; `FAKE_KERN` hat kein Kommando erhalten.

**Edge Cases (automatisiert)**

- **AC-27** **GIVEN** offenes Sheet von `BM_R`, **WHEN** `FAKE_LS` den Brennpunkt entfernt, **THEN** steht „Hier klemmt nichts mehr.“, alle Felder, der Verweis und der Primärknopf sind gesperrt, der Lauf ist verworfen, und `FAKE_KARTE` erhält kein Ende des Fokus, bis der Spieler schließt.
- **AC-28** **GIVEN** eine Wahl im Brennpunkt-Sheet, **WHEN** ein neuer Besuch beginnt, **THEN** ist der Stapel geschlossen, `FAKE_KERN` hat kein Kommando erhalten, und nach dem Lauf öffnet die Folge ohne Wahl.
- **AC-29** **GIVEN** `EO_KLEIN` mit 3 offenen Brennpunkten, **WHEN** die Leiste gezeichnet wird, **THEN** ist „3 Brennpunkte“ ungekürzt in Schriftgröße wie bei `EO_REF`, die Pille so breit wie ihr Text plus Rand, und Kontor und Nah sind je mindestens 44 dp breit.
- **AC-43** **GIVEN** die offene Brennpunktliste, **WHEN** `FAKE_LS` einen neuen Brennpunkt meldet, **THEN** bleibt die Liste unverändert, bis sie neu geöffnet, ein Sheet geschlossen oder eine Maßnahme angenommen wird; danach steht er in der Reihenfolge von Brennpunkte und Maßnahmen (K8).
- **AC-44** **GIVEN** `EO_KLEIN` und das Sheet von `BM_R`, **WHEN** es gezeichnet wird, **THEN** steht „Maßnahme bestätigen“ zweizeilig im 48-dp-Knopf in derselben Schriftgröße wie bei `EO_REF` (K9).
- **AC-45** **GIVEN** `FAKE_KERN` nimmt `linie_aufloesen` an, **WHEN** die Antwort kommt, **THEN** ist der Stapel geschlossen und `FAKE_KARTE` erhält das Ende des Linienfilters (Z1). **GIVEN** `FAKE_KERN` nimmt `kredit_aufnehmen` aus dem Kontor an, **WHEN** die Antwort kommt, **THEN** ist das Kontor offen (KZ1). **GIVEN** `FAKE_LS` ohne freien Kreditrahmen, **WHEN** das Kredit-Sheet öffnet, **THEN** sind alle Chips gesperrt, der Grund steht als Lesezeile, und der Kontor-Eintrag „Kredit“ war bedienbar (KZ2). **GIVEN** eine Wahl im Reiter Am Kai, **WHEN** auf Bei Stau gewechselt wird, **THEN** ist die Wahl verworfen und `daumen_oben` unverändert (KZ3). **GIVEN** der Abrechnungsbogen in der Folge mit 2 offenen Brennpunkten, **WHEN** er am Griff geschlossen wird, **THEN** öffnet die Brennpunktliste wie nach „Weiter“ (KZ4).
- **AC-47** (Regel 18, UR18) **GIVEN** der Abrechnungsbogen in der Folge mit 2 offenen Brennpunkten im Web-Build, **WHEN** die Systemgeste Zurück kommt, **THEN** wirkt sie wie „Weiter“: Der Bogen schließt, die Brennpunktliste öffnet, und die Seite lädt nicht neu und wird nicht verlassen. Ohne offene Brennpunkte bleibt danach Ruhe. Das ist die Ausnahme zu AC-30, wo die Geste in Ebene 1 wie Schließen wirkt und die Folge beendet (Regel 18; UX-Spec `kontor.md`, KZ4, Entscheidung des Nutzers 2026-12-09).
- **AC-46** (Regeln 8 und 24, Visual/Audio, BF3 B) **GIVEN** `EO_REF`, das Kontor offen und ein frischer Gerätespeicher, **WHEN** „Darstellung“ geöffnet wird, **THEN** steht das Feld „Bewegung reduzieren“ auf „System“ mit der Lesezeile „Gilt nur auf diesem Gerät.“, alle drei Segmente messen mindestens 44 × 44 dp und liegen unter `daumen_oben`, und kein Kommando geht an den Kern. **WHEN** „An“ gewählt und die Leiste „Kontor“ geschlossen wird, **THEN** zeigt eine Bildaufnahme alle 100 ms kein Zwischenbild; die Wahl gilt nach einem Neustart weiter, steht nicht im Export des Spielstands und bleibt nach „Neue Welt“ und nach einem Import erhalten (Regel 24). **GIVEN** ein Gerätespeicher, der nicht schreiben kann, **WHEN** „An“ gewählt wird, **THEN** wirkt die Wahl sofort, die Lesezeile lautet „Gilt nur bis zum Neuladen.“, und nach dem Neuladen steht wieder „System“ (Regel 24, UR4; `kontor.md` KO-12).
- **AC-30** **GIVEN** die Systemgeste Zurück im Web-Build, **WHEN** sie in Ebene 2, in Ebene 1 und in Ruhe kommt, **THEN** wirkt sie wie „‹ Zurück“, wie Schließen und gar nicht; die Seite lädt nicht neu und wird nicht verlassen.

**Integration**

- **AC-31** (Regel 21, Spielstand) **GIVEN** Start im Safari-Tab, **WHEN** das Hinweisband „Probe im Browser“ erscheint und getippt wird, **THEN** hat es eine Trefferfläche von mindestens 44 dp Höhe, liegt unter der Safe Area und ganz über `kf_oben` (gesperrter Rand 44 dp), und das Menü Spielstand öffnet als Ebene 1; dasselbe Menü öffnet über Kontor → Spielstand. **GIVEN** der Spielstand meldet zugleich „Nicht gesichert“ und „Probe im Browser“, **WHEN** das Band gezeichnet wird, **THEN** steht nur „Nicht gesichert“; ein Tipp öffnet das Menü, dessen Kopf den Grund des Bands nennt. Kommt „Speicher voll“ hinzu, tauscht der Text ohne Bewegung (W1, SP1).
- **AC-32** (Karte, Auto-Versatz) **GIVEN** echte Karte und Brennpunkt Rotterdam in `EO_REF`, **WHEN** das Brennpunkt-Sheet öffnet, **THEN** liegt das Fokus-Rechteck nach 200 ms ganz über der gemeldeten Oberkante (Karte AC-24).
- **AC-33** (Investitionen, Verweis) **GIVEN** `BM_R` und `kai_kaufen` annehmbar, **WHEN** „Kai bauen ›“ getippt wird, **THEN** öffnet das Investieren-Blatt als Ebene 2 mit dem Kai-Eintrag für Rotterdam und offenem Bestätigungsstreifen; nach „Kaufen“ und Annahme steht der Brennpunkt weiter in der Liste.
- **AC-34** (Investitionen UI-4) **GIVEN** ein angenommenes `schiff_kaufen`, **WHEN** die Antwort kommt, **THEN** ersetzt „Nach dem Schiffskauf“ die Ebene 2, bietet `schiffszahl_setzen` mit Prognose-Zeile an, und „Später“ schließt ohne Kommando.

**UI und Visual** (Screenshot je Fall, `production/qa/evidence/`, Web-Build auf dem iPhone 18 Pro; Sign-off `art-director` für den Bogen)

- **AC-35** `eo-ruhe.png` **GIVEN** Ruhe mit 3 offenen Brennpunkten, **WHEN** aufgenommen, **THEN** zeigt die Leiste drei Pillen gleicher Breite, keine Pille überlappt die Safe Area, und kein Kartenelement liegt in der Leiste.
- **AC-36** `eo-brennpunkt.png` **GIVEN** das Sheet von `BM_R` mit Prognose, **WHEN** aufgenommen, **THEN** liegen alle Bedienelemente einschließlich „Hafen ansehen“ unter `daumen_oben` (506 dp, Linie im Beleg eingezeichnet), die Prognose steht als Wort ohne Zahl, und Zinnober erscheint nur als zitierte Marke.
- **AC-37** `eo-bogen.png` **GIVEN** der Abrechnungsbogen nach dem Zeitraffer, **WHEN** aufgenommen, **THEN** ist er Knochenweiß mit Petrol-Text und Petrol-Kopf mit Hausfarben-Kennung, die Karte ist darüber 160 dp als Einsatz sichtbar, und Messing erscheint nur im Einsatz.
- **AC-38** `eo-hafenwahl.png` **GIVEN** Linie anlegen mit 3 gewählten Häfen und 2 nicht erschlossenen, **WHEN** aufgenommen, **THEN** sind gewählte Häfen mit Ziffer 1 bis 3, nicht erschlossene hohl, und das Sheet ist 240 dp hoch.
- **AC-39** `eo-querformat.png` und `eo-klein.png` **GIVEN** Querformat beziehungsweise `EO_KLEIN` mit offenem Brennpunkt-Sheet, **WHEN** aufgenommen, **THEN** zeigt das erste nur den Hinweis, das zweite alle 3 Felder, „Hafen ansehen“ und die Knopfzeile ohne Überlappung.

**Game Feel und Gerät** (iPhone 18 Pro, Safari-Tab und Home-Screen-App)

- **AC-40** **GIVEN** `BM_R`, **WHEN** 20 Mal ein Kartentreffer gemeldet wird, **THEN** beginnt das Sheet jedes Mal im selben oder nächsten Bild zu öffnen (höchstens 33 ms nach der Meldung).
- **AC-41** (Advisory, Spieltest) **GIVEN** 5 Testende ohne Erklärung, **WHEN** sie den Auftrag „Gib am Engpass in Rotterdam eine Maßnahme und kaufe danach einen Kai“ mit einer Hand ausführen, **THEN** schaffen es mindestens 4 ohne Hilfe und ohne die zweite Hand; die Zeiten stehen im Beleg `eo-einhand.md`.
- **AC-42** (Zustand Einstieg, Cross-Review W15) **GIVEN** `FAKE_19` meldet einen stehenden Schritt, **WHEN** auf Leiste, Hinweisband und ein offenes Sheet getippt wird, **THEN** öffnet 17 nichts, sendet kein Kommando und meldet keinen Treffer an `FAKE_KARTE`; ein Ruf „Hervorheben“ von `FAKE_19` wirkt, und der Querformat-Hinweis erscheint beim Drehen über allem.
- **AC-48** (Regel 25, Tuning Knob `textgroesse_stufen`, Edge Cases Textgröße; Nutzerentscheidung 2026-12-14) **GIVEN** ein Fake der Plattform, das keine Textgröße des Systems liefert, und ein leerer Geräte-Speicher, **WHEN** Kontor → „Darstellung“ öffnet, **THEN** steht unter „Bewegung reduzieren“ das Feld „Textgröße“ mit den Stufen 100, 115, 130, 150, 175 und 200 %, gewählt ist 100 %. **WHEN** 200 % gewählt wird, **THEN** misst die Schriftrolle Feld 30 dp statt 15 dp im nächsten Bild, ohne Bestätigen, und nach „Neue Welt“ und nach einem Import ist weiter 200 % gewählt; der Export enthält keinen Eintrag zur Textgröße. **GIVEN** das Fake liefert eine lesbare Textgröße des Systems von 160 %, **WHEN** Kontor → „Darstellung“ öffnet, **THEN** fehlt das Feld „Textgröße“ und die Darstellung gilt mit 150 % (abgerundet auf eine Stufe); liefert es 250 %, gilt 200 % (Regel 25: Feld nur, wenn die Systemgröße nicht lesbar ist; Korrektur 2026-12-14, vorher als AC-43 doppelt vergeben). **GIVEN** ein Geräte-Speicher, der nicht schreiben kann, **WHEN** 130 % gewählt wird, **THEN** gilt 130 % sofort, die Lesezeile lautet „Gilt nur bis zum Neuladen.“, und nach dem Neuladen gilt der Startwert. Screenshot `eo-textgroesse-200.png` des Brennpunkt-Sheets bei 200 % auf 390 × 844: kein Bedienelement über `daumen_oben`, kein Text abgeschnitten.
- **AC-49** (Regel 26, UX HB-14 bis HB-17) **GIVEN** `EO_REF` ohne Hinweisband, Spielzeit Di 22:14 Ortszeit und ein eigener Küstenfrachter mit voraussichtlicher Abfahrt 22:26, **WHEN** die Karte in Ruhe steht, **THEN** zeigt die Zeitzeile „Di 22:14“ und „Küstenfrachter legt in 12 min ab“, `kf_oben` bleibt 71, und ein Tipp darauf bewirkt nichts. **WHEN** ein Hinweisband erscheint, **THEN** steht die Zeile nicht mehr.
- **AC-50** (Regel 26) **GIVEN** `FAKE_19` meldet eine Szene E1 bis E4, **WHEN** die Karte steht, **THEN** zeichnet 17 keine Zeitzeile. **WHEN** die Szene endet und kein Hinweisband steht, **THEN** steht die Zeitzeile wieder da.
- **AC-51** (Regel 27) **GIVEN** Ruhe und `FAKE_19` zeigt eine Zielzeile, **WHEN** auf „Kontor“ getippt wird, **THEN** öffnet das Sheet wie sonst, und 17 meldet den Zustand Ruhe als beendet; nach dem Schließen meldet 17 wieder Ruhe. **WHEN** `FAKE_19` das Linien-Panel der Startlinie ruft, **THEN** steht es auf Ebene 1, keine Stufe ist gewählt, und `FAKE_KERN` hat kein Kommando erhalten.

**Abdeckung.** Regeln 1 bis 27 und alle 7 Formeln haben mindestens ein Kriterium; Regel 4 (Form des Sheets) und Regel 8 (Bestand) sind über AC-35 bis AC-39 und AC-8 abgedeckt. Nicht automatisch prüfbar sind „ruhig wie am Kontortisch“ (Overview) und die Einhand-Bedienung als Gefühl; dafür steht AC-41 als Spieltest.

## Open Questions

Mockup: `.playwright-mcp/eo-oq.png`. Beantwortet sind hier Karte Open Question 3 (für 17), Prognose Open Question 9 und Spielstand „Ort des Menüs“ (Dependencies, Nachzüge).

| Nr. | Frage | Besitzer | Klären bis |
| ---- | ---- | ---- | ---- |
| OQ-1 | Liefert der Godot-Web-Export die Safe-Area-Maße von iOS Safari und der Home-Screen-App (`safe_o`, `safe_u`)? Ohne sie stimmen `leiste_gesamt` und `daumen_oben` nicht. | `technical-director` (ADR) | vor `/create-epics` |
| OQ-2 | Wie wird die Systemgeste Zurück im Web abgefangen, ohne die Seite zu verlassen (Edge Cases, AC-30)? | `technical-director` (ADR) | vor `/create-epics` |
| OQ-3 | Braucht 17 eine Lesesicht für Screenreader, und trägt AccessKit (Godot 4.5) im Web-Export? | `ux-designer`, `technical-director` | bis Alpha |
| OQ-4 | Reichen 3 Maßnahmen je Screen (N = 3) im Spieltest, oder vermissen Spieler Optionen? | `game-designer` | erster MVP-Spieltest (AC-41) |
| OQ-5 | Erreicht der Daumen das untere Drittel auf großen Geräten mit einer Hand (`daumen_anteil` 1/3)? | `ux-designer` | Gerätetest vor `/create-epics` |
| OQ-6 | Welche Mindestgrößen haben die Schriftrollen, und folgt die Oberfläche der Textgröße des Systems? Mindestgrößen für das MVP beantwortet (UI Requirements, Text; UX-Spec `hauptbildschirm.md`, D2, 2026-12-06). Offen bleibt die Textgröße des Systems: Ob der Godot-Web-Export sie lesen kann, klärt ein ADR (UX-Spec `hauptbildschirm.md`, W2, HB-OQ-4). | `technical-director` (ADR) | vor `/create-epics` |
| OQ-7 | ~~Stimmt der Vertrag mit 16 (Ende der Rückkehr startet die Folge; Knopf-Beschriftung; „Logbuch öffnen“)?~~ Geschlossen 2026-11-19: GDD 16 ist seit 2026-11-18 Approved und bestätigt den Vertrag (dort Open Question 4). | `game-designer` | erledigt |
| OQ-8 | Wie ruft Einstieg (19) Oberflächen und hebt Leistenknöpfe hervor? Beantwortet (Einstieg, Interactions, 2026-11-19): Ruf ersetzt den Stapel, Ruf „Hervorheben“, Kontor-Eintrag „Einstieg wiederholen“. | `game-designer` | `/design-system` für 19 |
| OQ-9 | Zeigt der getrennte Touch-Fokus von Godot 4.6 (Dual-Focus) Druckzustand und Wahl wie beschrieben? | `ui-programmer` | erster UI-Spike |
| OQ-10 | Bleibt die Journal-Bestätigung auch unter Last unter `sichern_verzug_ms` (Spike 3 misst nur das Mittel)? | `performance-analyst` | Prüfpunkt A |
| OQ-11 | ~~Gilt die Feldhöhe nach Bildbreite (`zeile_h` 60 oder 80, Regel 16) für alle Oberflächen mit Feldern oder nur für das Brennpunkt-Sheet?~~ Beantwortet 2026-12-08: für alle Oberflächen mit Feldern, Werte je UX-Spec (Regel 16; BP-OQ-2). | `ux-designer` | erledigt |
| OQ-12 | Auf 320 × 568 bleiben über dem Brennpunkt-Sheet eines Hafens 80 dp Karte (mit Band 60 dp). Bleibt der Fokus sichtbar (Karte, `auto_versatz`)? (UX-Spec `brennpunkt.md`, BP-OQ-3) | Karte, `ux-designer` | vor `/create-epics` |
