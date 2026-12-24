# Interaction Pattern Library

> **Status**: Approved (UX-Review 2026-12-09, Freigabe des Nutzers)
> **Author**: Nutzer + ux-designer
> **Last Updated**: 2026-12-24 (neu L8 Zielkarte, L9 Zielzeile, L10 Segmente, L11 Fortschrittsbalken, L12 Kopfzeile der Eröffnung; Animation Standards und Lücken-Tabelle; Entscheidung des Nutzers 2026-12-24, neuer Einstieg); zuvor 2026-12-23 (R1 und E6: „Was ist neu“ unter „Used In“; Entscheidung des Nutzers 2026-12-23); zuvor 2026-12-10 (PB-OQ-5 erledigt nach OQ-PJ-7 aus `design/player-journey.md`); zuvor 2026-12-09 (Nachzug UX-Review `investieren.md`: B4 gilt auch für Käufe von Kai und Linie, Kerbe in Knochen-Zwei, IV-OQ-8, BP-OQ-10; neues Muster L7 Nachweis-Warnung aus dem Panels-Review; Entscheidung des Nutzers 2026-12-09); zuvor 2026-12-09 (UX-Review: Animation/Sound Standards, Zustände je Muster, Q1/Q2; Nutzerentscheidungen UR2, UR7, UR12); zuvor 2026-12-08
> **Quellen**: `design/gdd/entscheidungs-oberflaeche.md` (17), UX-Specs `hauptbildschirm.md`, `brennpunkt.md`, `panels.md`, `kontor.md`, `investieren.md`, `spielstand.md`, `design/accessibility-requirements.md`, `design/art/art-bible.md`
> **Mockups**: `design/ux/mockups/patterns-block1.png` (Grundform, PB1), `patterns-block2.png` (Rahmen und Eingabe), `patterns-block3.png` (Bestätigung und Lesen)
> **Mockup-Stand 2026-12-09**: Das Erratum ist behoben. `patterns-block1.png` zeigt PB1 als entschieden (A: Einträge in Sheets mit Feldern `zeile_h`). `patterns-block3.png` zeigt zusätzlich L7 (Nachweis-Warnung) und B4 (Kerbe bei Käufen in Knochen-Zwei); `patterns-block2.png` zeigt E9 mit dem Feld „Bewegung reduzieren“.
> **Template**: Interaction Pattern Library

---

## Overview

Diese Bibliothek sammelt die Muster, die die sechs UX-Specs zu System 17 schon benutzen, und legt sie einmal fest. Eine neue Oberfläche wählt ihre Bauteile hier und erfindet keine eigenen. Weicht eine Spec ab, gilt das Muster; die Abweichung wird als Nachzug in der Spec geführt.

Gemeinsamer Rahmen für alle Muster:

- **Plattform.** iPhone im Hochformat, nur Touch, ein Finger. Kein Ton, keine Haptik im MVP.
- **Daumenbereich.** Alles Bedienbare liegt unter `daumen_oben` (17 Regel 1, Formel `daumen_oben`). Darüber stehen nur Lesezeilen und genau drei Ansichts-Elemente: Hinweisband, Griff, „‹ Zurück“. Die Reiter (R5) liegen als eigene Zeile direkt unter `daumen_oben` (17 Regel 1, Entscheidung R).
- **Maße.** Trefferfläche mindestens 44 × 44 dp. Knöpfe 48 dp. Einträge 48 dp in Sheets ohne Felder, sonst `zeile_h` (60, auf schmalen Bildern 80; PB1 A). Ausnahme: „Hafen ansehen“ und die Einträge des Linien-Panels bleiben 60 dp hoch; `liste_min` ist die Höhe des jeweiligen Eintrags (17, UR17).
- **Farbe.** Petrol-Hoch als Fläche, Knochenweiß als Text, Knochen-Zwei als Nebentext und Umriss. Messing nur für Prognose, Zinnober nur für die Engpass-Marke. Kein Zustand hängt an Farbe allein (`accessibility-requirements.md`).
- **Bewegung.** Ease-out, kein Federn, kein Tipp-Echo. Alle Dauern, die Unterbrechungsregel und reduzierte Bewegung stehen in den Animation Standards.
- **Texte.** Wortlaute gehören dem besitzenden System; 17 legt Ort und Ablauf fest.
- **Textgröße.** Feste Schriftrollen, die Schrift schrumpft nie. Jedes Muster hält 130 % als Reserve ohne Bruch (BF2 A); die Prüfung auf 320 × 568 ist offen (BF-OQ-5). Die Leiste hält 130 % nicht.
- **Screenreader.** Im MVP nicht vorgesehen; Lesesicht und AccessKit im Web-Export sind offen (17 OQ-3, HB-OQ-9). Die Muster nennen deshalb keine Screenreader-Rollen.
- **Je Muster** stehen unter der Spezifikation drei Zeilen: **Zustände**, **Accessibility** und **Umsetzung**. Godot-Knotentypen nennen weder 17 noch die Specs; die Umsetzung verweist auf die Formeln von 17 und auf PB-OQ-4.

---

## Pattern Catalog

| Nr. | Muster | Kategorie | Kurz | Benutzt in |
| ---- | ---- | ---- | ---- | ---- |
| R1 | Sheet mit Griff | Rahmen | Fläche von unten, höchstens 2 Ebenen; Variante ohne Knopfzeile | alle; ohne Knopfzeile: Fremde Linie, Darstellung |
| R2 | Zurück auf Ebene 2 | Navigation | „‹ Zurück“ führt zur Herkunft | alle mit Ebene 2 |
| R3 | Leiste | Navigation | drei Pillen am unteren Rand | Hauptbildschirm |
| R4 | Hinweisband | Rückmeldung | ein Band oben, öffnet Menü Spielstand | Hauptbildschirm, Spielstand |
| R5 | Reiter | Navigation | wechselt den Inhalt eines Blatts | Kontor (Grundsätze) |
| E1 | Eintrag | Eingabe | Zeile mit Pfeil, öffnet eine Oberfläche | alle |
| E2 | Verweis | Navigation | Eintrag in ein anderes System | Brennpunkt, Panels, Kontor |
| E3 | Wahl-Feld | Eingabe | Maßnahme wählen, dann bestätigen | Brennpunkt, Kontor, Panels, Investieren |
| E4 | Stufen-Chips | Eingabe | vier Stufen statt Zahleneingabe | Panels, Kontor, Investieren |
| E5 | Zähler | Eingabe | Zielzahl mit − und + | Panels, Investieren |
| E6 | Knopfzeile | Eingabe | höchstens 2 Knöpfe, Primär rechts | alle |
| E7 | Textfeld über der Tastatur | Eingabe | eines der zwei Sheets mit Tastatur | Spielstand, Gründungsblatt (18) |
| E8 | Hafenwahl auf der Karte | Eingabe | Häfen per Tipp auf die Karte | Investieren |
| E9 | Segment-Schalter | Eingabe | Geräte-Einstellung mit sofortiger Wirkung | Kontor → Darstellung |
| B1 | Bestätigungsstreifen | Modal | Rückfrage im Sheet vor Kauf und Unumkehrbarem | Investieren, Panels, Spielstand |
| B2 | Rettungs-Eintrag | Eingabe | „Diese Welt zuerst exportieren“ vor Unumkehrbarem | Spielstand |
| B3 | Senden-Zustand | Rückmeldung | Druckzustand, „Wird gesichert“, Tipps verfallen | alle mit Kommando |
| B4 | Kerbe als Bestätigung | Rückmeldung | V-Kerbe und Wort nach Erfolg | Brennpunkt, Kontor, Spielstand, Investieren (Kai, Linie) |
| L1 | Lesezeile und Grund-Zeile | Datenanzeige | Kopfzeilen über `daumen_oben` | alle |
| L2 | Prognose-Zeile | Datenanzeige | Muster plus Wort unter dem Feldnamen | Brennpunkt, Panels, Kontor, Investieren |
| L3 | Gesperrt mit Grund | Rückmeldung | 40 % plus Satz, „Netz holt auf“ | alle |
| L4 | Fokus auf der Karte | Overlay | Ort freistellen, Rest dämpfen | Brennpunkt |
| L5 | Band im Sheet | Rückmeldung | Umriss-Band mit „!“ und Satz | Kontor, Abrechnungsbogen (Dispo) |
| L6 | Leerzustand | Datenanzeige | Lesezeile statt leerer Liste | Brennpunkt, Panels, Kontor |
| L7 | Nachweis-Warnung (N18) | Rückmeldung | Lesezeile mit Nachweis-Zeichen vor dem Bestätigen eines Eingriffs | Brennpunkt, Panels, Kontor, Investieren |
| L8 | Zielkarte | Datenanzeige | ein nächstes Ziel über der Leiste, sperrt nichts | Einstieg |
| L9 | Zielzeile | Datenanzeige | eingeklappte Zielkarte, eine Zeile | Einstieg |
| L10 | Segmente | Datenanzeige | vier Schritte, Fläche oder Umriss | Einstieg |
| L11 | Fortschrittsbalken | Datenanzeige | Anteil eines Preises mit Zahlen | Einstieg |
| L12 | Kopfzeile der Eröffnung | Datenanzeige | gezeigte Zeit und Kasse, immer einzeilig | Einstieg |

**Ausgeschlossene Standard-Muster.** Diese Muster der Vorlage gibt es in 17 nicht; jedes hat einen Ersatz.

- **Slider.** Beträge und Stufen wählt der Daumen über Stufen-Chips oder den Zähler, nicht durch Ziehen (17 Regel 13; E4, E5).
- **Dropdown / Select.** Wahlen stehen sichtbar als Felder unter `daumen_oben`, höchstens 3 je Screen (17 Regeln 1 und 3; E3, E4).
- **Grid Item.** Im Hochformat stehen Einträge einspaltig im Listenbereich (17 Regel 1; E1).
- **Tooltip.** Touch kennt kein Überfahren; Erklärungen stehen als Lesezeile oder Grund am Element (L1, L3).
- **Progress Bar.** Kein Spinner, keine Bewegung in Ruhe; Warten zeigt Text („Wird gesichert“, „wird gerechnet“; 17 Visual/Audio; B3, L2). Der Balken L11 zeigt einen Preis, kein Warten.
- **Toast / Notification.** Kein Toast, kein Jubel; Erfolg zeigt die Kerbe am Ort (B4), Spielstand-Zustände das Hinweisband (R4), Ereignisse das Logbuch.
- **Modal / Confirmation Dialog.** Rückfragen klappen als Streifen im Sheet auf, ohne eigene Ebene (17 Regel 7; B1).
- **Input Field.** Keine Tastatur (17 Regel 13); einzige Ausnahme ist E7.
- **Tab Bar.** Die Leiste (R3) ist der einzige ständige Zugang; Teile eines Blatts wechseln die Reiter (R5).
- **Scroll Container.** Kein eigenes Muster: Es scrollen nur der Listenbereich und der Kopf, mit dem Schwung des Systems und Gummiband an den Enden (17 Regel 1, Game Feel; R1, E1).

---

## Patterns

### Rahmen und Navigation

Mockups: `patterns-block1.png` (Sheet-Anatomie), `patterns-block2.png` (R3 bis R5).

### R1 Sheet mit Griff

**Category**: Rahmen
**Used In**: alle sechs Specs; „Was ist neu“ (`einstieg.md`), aus dem Kontor ohne Knopfzeile

**Description**: Jede Oberfläche außer Karte und Leiste ist ein Sheet, das von unten über Karte und Leiste fährt. Die Karte bleibt oben sichtbar. Der Abrechnungsbogen ist die einzige Abwandlung: Papier statt Petrol, fest ab `bogen_oben`.

**Specification**:
- Petrol-Hoch, Radius 12 oben, Griff 36 × 5 dp in einer Griffzone 12 dp.
- Aufbau von oben: Griff, Titelzeile 44, Lesezeilen, `daumen_oben`, Felder (höchstens 3), Liste, Knopfzeile 64.
- Höhe folgt dem Inhalt, oben begrenzt durch `sheet_oben`, unten mindestens `sheet_min` 240. Wird der Kopf zu hoch, scrollt er; die Bedienung bleibt stehen.
- Stapel höchstens 2 Ebenen (17 Regel 5). Ebene 1 aus Leiste, Kartentreffer, Folge oder Hinweisband (17 States); Ebene 2 aus Ebene 1.
- Schließen: Griff ziehen ab `zieh_zu`, Tipp auf leere Karte (schließt den Stapel), Systemgeste. Keiner dieser Wege sendet etwas.
- Öffnen, Schließen, Zurückfedern und Ebenenwechsel: Dauern in den Animation Standards.
- **Variante ohne Knopfzeile.** Ein Sheet ohne Kommando hat keine Knopfzeile; es schließt nur über Griff, Karte und Systemgeste. Infokarte fremde Linie: Titel und Lesezeilen über `daumen_oben`, darunter nichts; ein Tipp auf die Karte wirkt nicht (`panels.md` Fremde Linie, Layout, PN-12). Darstellung-Sheet: ein Feld mit Segment-Schalter (E9) und eine Lesezeile, kein Kommando (`kontor.md` Darstellung).

**When to Use**: jede Oberfläche, die Zustand zeigt oder ein Kommando anbietet.
**When NOT to Use**: Rückfragen (B1 statt eigener Ebene); Hinweise ohne Inhalt (R4); ganzseitige Dialoge gibt es nicht.

**Zustände**: geschlossen; öffnet (200 ms); offen; folgt dem Finger beim Ziehen (1:1); federt zurück unter `zieh_zu`; schließt; Ebene 2 mit „‹ Zurück“; Senden (B3) und Gesperrt (L3) liegen über der Ebene und ändern den Stapel nicht (17 States).
**Accessibility**: Griffzone über die ganze Kopffläche, Ziehen statt Treffen; jedes Element darin mindestens 44 × 44. Der Kopf scrollt bei 130 %, Bedienung und Titelzeile bleiben stehen.
**Umsetzung**: Höhe und Lage aus den Formeln `sheet_oben`, `sheet_min`, `daumen_oben`, `bedien_h`, `liste_min` und `zieh_zu` (17 Formulas); 17 meldet der Karte die Sheet-Oberkante. Theme-Szene: PB-OQ-4.

**Reference**: `patterns-block1.png`, `brennpunkt.md` Layout.

### R2 Zurück auf Ebene 2

**Category**: Navigation
**Used In**: alle Ebene-2-Oberflächen

**Description**: „‹ Zurück“ links in der Titelzeile führt immer zu der Oberfläche, aus der die Ebene 2 geöffnet wurde.

**Specification**:
- Nur auf Ebene 2; Trefferfläche 44 × 44; Rolle Feld.
- Öffnet Ebene 2 einen Verweis, rückt der Stapel nach: Die alte Ebene 2 wird Ebene 1 (17 Regel 5).
- Liegt über `daumen_oben` als eines der drei Ansichts-Elemente (Hinweisband, Griff, „‹ Zurück“; 17 Regel 1); sendet nie ein Kommando.
- Während „Wird gesichert“, „Wird ersetzt …“ und „Wird angelegt …“ wirkungslos.

**When to Use**: jede Ebene 2.
**When NOT to Use**: Ebene 1 (dort schließen Griff, Karte, Systemgeste); als Abbruch einer Rückfrage („Abbrechen“ in B1).

**Zustände**: frei; Druckzustand (Fläche Knochen-Zwei); wirkungslos während Senden und Spielstand-Schreiben (B3). Ein offener Streifen, eine Wahl oder die Hafenwahl dieses Sheets sind nach dem Tipp verworfen.
**Accessibility**: Trefferfläche 44 × 44; Zeichen „‹“ und Wort, nie Icon allein. Gleiche Wirkung über die Systemgeste.
**Umsetzung**: Stapelregel 17 Regel 5; Übergang in den Animation Standards.

### R3 Leiste

**Category**: Navigation
**Used In**: Hauptbildschirm

**Description**: Drei Pillen am unteren Rand sind der einzige ständige Zugang: Brennpunkte, Kontor, Nah/Welt.

**Specification**:
- Pillen 44 dp hoch auf Petrol-Tief. „N Brennpunkte“ bei N > 0 gefüllt Knochenweiß, bei N = 0 Umriss.
- Nah/Welt zeigt das Ziel des nächsten Tipps.
- Verdeckt, solange ein Sheet offen ist oder der Zeitraffer läuft.
- Die drei Pillen sind gleich breit (`pille_b`). Nur wenn der Text der Brennpunkte-Pille nicht in `pille_b` passt, nimmt sie Textbreite + 2 · 12 dp; Kontor und Nah/Welt teilen den Rest, je mindestens 44 dp (`hauptbildschirm.md` Layout). Die Schrift schrumpft nie.

**When to Use**: nur auf dem Hauptbildschirm.
**When NOT to Use**: als Reiter in Sheets (R5).

**Zustände**: Brennpunkte gefüllt (N > 0) oder Umriss (N = 0); Druckzustand (Fläche Knochen-Zwei, solange der Finger liegt); verdeckt bei offenem Sheet und im Lauf; aus und ein in 150 ms.
**Accessibility**: Pillen 44 dp hoch, je mindestens 44 dp breit; offen oder nicht zeigt die Zahl im Text, nicht nur die Füllung. Die Leiste hält 130 % nicht (`accessibility-requirements.md`, Pille „3 Brennpunkte“).
**Umsetzung**: Höhe `leiste_h` (72 dp plus Safe Area; 17 Regel 1), Breite `pille_b`.

### R4 Hinweisband

**Category**: Rückmeldung
**Used In**: Hauptbildschirm, Spielstand

**Description**: Ein Band oben unter der Safe Area meldet einen Zustand des Spielstands, der Handeln braucht oder empfiehlt.

**Specification**:
- Pille 32 dp, Trefferfläche 44, Petrol-Hoch mit Kante Küstenlinie, Icon und Wort; Druckzustand Petrol-Grund mit Kante 2 dp Knochen-Zwei.
- Immer nur ein Band, nach Vorrang: Speichern nicht möglich, Speicher voll, Nicht gesichert, Exportiert, Probe im Browser.
- Jeder Tipp öffnet das Menü Spielstand als Ebene 1 mit dem Satz des Bands als Grund-Zeile (SP1).
- Text wechselt ohne Bewegung; einzeilig, zu langer Text endet mit „…“.

**When to Use**: Zustände des Spielstands.
**When NOT to Use**: Spielereignisse (Logbuch, Brennpunkte); Hinweise im Sheet (L5).

**Zustände**: kein Band; ein Band nach Vorrang; Druckzustand; ohne Wirkung im Einstieg-Schritt (17 States).
**Accessibility**: Trefferfläche 44; Icon und Wort, nie Farbe allein. Einziges Muster, das mit „…“ kürzt; der volle Satz steht als Grund-Zeile im Menü Spielstand.
**Umsetzung**: liest die Lesesicht des Spielstands (17 Regel 21); Textwechsel ohne Bewegung.

### R5 Reiter

**Category**: Navigation
**Used In**: Kontor (Grundsätze-Blatt: Am Kai, Beim Laden, Bei Stau)

**Description**: Pillen wechseln den Inhalt eines Blatts zwischen gleichrangigen Teilen.

**Specification**:
- Drei Pillen 44 dp in einer Zeile 56 dp unter `daumen_oben`; aktiver Reiter gefüllt.
- Ansicht, keine Wahl: Ein Wechsel sendet nichts. Eine bestehende Wahl und ihr Prognose-Lauf sind nach dem Wechsel verworfen (`kontor.md` KZ3); die Höhe des Daumenbereichs bleibt.
- Ein Verweis darf das Blatt auf einem bestimmten Reiter öffnen („Kurz laden einstellen“ → Bei Stau).

**When to Use**: höchstens 3 gleichrangige Teile eines Blatts.
**When NOT to Use**: Wahl einer Stufe (E4); Navigation zwischen Oberflächen (E1).

**Zustände**: aktiv (gefüllt); inaktiv (Umriss); Druckzustand; Wechsel ohne Übergang.
**Accessibility**: Reiter 113 × 44 dp; aktiv zeigt Füllung und Lage, Text immer sichtbar. Ein zu langes Wort bricht im Reiter zweizeilig um, der Reiter wächst nicht (`kontor.md` Lokalisierung).
**Umsetzung**: Der Daumenbereich richtet sich nach dem Reiter mit den meisten Wahlen (17 Regel 1, Formel `daumen_oben`).

### Eingabe

Mockup: `patterns-block2.png`.

### E1 Eintrag

**Category**: Eingabe
**Used In**: alle Specs

**Description**: Eine Zeile mit Name, optionaler Unterzeile und Pfeil „›“ öffnet eine andere Oberfläche.

**Specification**:
- Höhe 48 dp in Sheets ohne Felder; in Sheets mit Feldern `zeile_h` (60, schmal 80), damit Felder und Liste ein Raster teilen (PB1 A). Ausnahme: „Hafen ansehen“ und die Einträge des Linien-Panels bleiben 60 dp hoch. 17 `liste_min` ist die Höhe des jeweiligen Eintrags (UR17).
- Name Rolle Feld, Unterzeile Rolle Nebentext mit dem Stand (Saldo, Preis, Zeit). Trennlinie 1 dp Knochen-Zwei 25 %.
- Nicht verfügbar: Name 40 %, Grund in der Unterzeile, kein Pfeil.
- Lange Listen scrollen im Listenbereich, „scrollt · N weitere“ am unteren Rand.

**When to Use**: jeder Weg zu einer anderen Oberfläche.
**When NOT to Use**: eine Wahl (E3, E4); ein Kommando (E6).

**Zustände**: Ruhe; Druckzustand (Fläche Knochen-Zwei 25 % hinter dem Eintrag, UR7); nicht verfügbar (L3); gesetzt (Kerbe, B4); gekauft („Gekauft: …“, IZ1). Rückt der Stapel nach, blendet das neue Sheet in 150 ms über (Animation Standards).
**Accessibility**: ganze Zeile tippbar, Höhe 48 oder `zeile_h`; „›“ und Unterzeile tragen den Zustand, nicht die Farbe. Bei 130 % brechen Name und Unterzeile um; Einträge wachsen nicht (`kontor.md` Lokalisierung), der Listenbereich scrollt.
**Umsetzung**: Listenbereich nach `liste_min` und `daumen_oben` (17 Formulas); Scrollen mit Schwung und Gummiband (17 Game Feel).

### E2 Verweis

**Category**: Navigation
**Used In**: Brennpunkt („Kai bauen“, „Schiff kaufen“), Panels („Maßnahmen ansehen“, „Kurz laden einstellen“), Kontor (Investieren)

**Description**: Ein Eintrag, der in ein anderes System führt und dort die passende Stelle schon öffnet.

**Specification**:
- Form wie E1, Unterzeile nennt Art und Preis („Verweis · 40 000“).
- Öffnet als Ebene 2; ein Verweis aus Ebene 2 lässt den Stapel nachrücken.
- Ein Verweis zu einem Kauf öffnet das Investieren-Blatt mit offenem Bestätigungsstreifen.
- Zählt nicht zu den 3 Maßnahmen eines Screens (17 Regel 3).
- Ein Verweis als Sekundärknopf in der Knopfzeile trägt „›“ („Kai bauen ›“).

**When to Use**: wenn die Lösung in einem anderen System liegt.
**When NOT to Use**: Navigation im selben System (E1).

**Zustände**: wie E1; als Sekundärknopf wie E6.
**Accessibility**: wie E1; Art und Preis stehen als Text in der Unterzeile.
**Umsetzung**: Stapelregel 17 Regel 5 (Nachrücken).

### E3 Wahl-Feld

**Category**: Eingabe
**Used In**: Brennpunkt-Sheet, Grundsätze-Blatt, Linien-Panel, Nach dem Schiffskauf

**Description**: Ein Feld ist ein Kommando, das eine Maßnahme ist. Der Spieler wählt, liest die Prognose und bestätigt mit dem Primärknopf.

**Specification**:
- (`zeile_h` − 4) dp hoch, Radius 22, Umriss 1,5 dp Knochen-Zwei; immer zweizeilig: Name, darunter Prognose-Zeile (L2). Passt ein Name oder die längste Prognose-Zeile nicht, wird das Feld dreizeilig: `zeile_h` 80 gilt dann für alle Felder des Sheets (K10, K11). Gekürzt wird nie; im offenen Sheet ändert sich die Höhe nicht (17 Regel 16).
- Tipp wählt: Umriss 3 dp Knochenweiß, keine Füllung. Zweiter Tipp hebt auf. Höchstens eine Wahl je Sheet.
- Gesperrt (L3): Name 40 %, Grund als Satz voll darunter.
- Gesetzt (B4): Kerbe und „Maßnahme gesetzt“ in Zeile 2. Geltende Wahl: Name 40 %, „gilt jetzt“, nicht wählbar.
- Höchstens 3 Felder je Screen (17 Regel 3).

**When to Use**: jede Maßnahme mit Prognose.
**When NOT to Use**: Beträge und Stufen (E4); Käufe (Eintrag plus B1).

**Zustände**: Ruhe (Umriss 1,5 dp Knochen-Zwei); Druckzustand (Füllung Knochen-Zwei, solange der Finger liegt; Loslassen außerhalb ist kein Tipp; 17 Game Feel); gewählt; gesperrt; gesetzt; geltende Wahl („gilt jetzt“); abgelehnt (Grund in Zeile 2, Wahl bleibt). Alle Wechsel ohne Übergang.
**Accessibility**: Feld 56 oder 76 dp hoch, volle Breite. Gewählt ist ein dickerer Umriss, gesperrt 40 % plus Satz, gesetzt Kerbe plus Wort: nie Farbe allein. Bei 130 % wird das Feld dreizeilig nach K10.
**Umsetzung**: Feldhöhe aus `zeile_h` je Bildbreite beim Öffnen, Lage aus `bedien_h` (17 Regel 16, Formulas). Prüfen vor dem Zeigen: 17 Regel 9.

### E4 Stufen-Chips

**Category**: Eingabe
**Used In**: Takt (Linien-Panel, Linie anlegen), Kredit und Tilgen (Kontor)

**Description**: Vier Chips in einem Feld ersetzen jede Zahleneingabe (17 Regel 13).

**Specification**:
- Chips 52 dp hoch, gleich breit: etwa 80 × 52, auf 320 etwa 66 × 52 (innen etwa 63 dp; `investieren.md`, `kontor.md` Accessibility). Wert groß, darunter Bedarf oder Prozent; ab sieben Stellen auf 320 × 568 steht ein Betrag zweizeilig ohne Prozentzeile (`kontor.md`, UR3).
- Gewählt: Umriss 3 dp. Geltende Stufe: 40 % mit „gilt“, nicht wählbar.
- Ein Feld mit Chips zählt als eine Maßnahme.
- Wahl startet die Prognose neu (17 Regel 15).

**When to Use**: Werte mit wenigen sinnvollen Stufen.
**When NOT to Use**: Ziel-Anzahlen, die schrittweise wachsen (E5).

**Zustände**: Ruhe; Druckzustand (Füllung Knochen-Zwei); gewählt (Umriss 3 dp); geltend (40 % mit „gilt“); gesperrt (40 % mit Grund als Lesezeile, `kontor.md` KZ2).
**Accessibility**: Chip mindestens 63 × 52 sichtbar. Gewählt ist Umriss, geltend ein Wort. Bei 130 % brechen Kurzformen nicht um; jede Sprache braucht eine Kurzform, die in 63 dp passt (PN-OQ-5).
**Umsetzung**: Ein Feld mit Chips zählt als eine Maßnahme (17 Regel 3); Feldhöhe nach 17 Regel 16 (Takt 96 dp im Linien-Panel) und der jeweiligen Spec (Kredit 68 dp, `kontor.md`).

### E5 Zähler

**Category**: Eingabe
**Used In**: Schiffszahl (Linien-Panel, Nach dem Schiffskauf)

**Description**: − und + verändern eine Zielzahl; die Anzeige zeigt aktuell und Ziel.

**Specification**:
- Anzeige „4 → 6 Schiffe“; − und + sichtbar 44 × 40, Trefferfläche 48 × 48 bis an den Feldrand; „Auf Bedarf“ 84 × 48 setzt das Ziel auf den Bedarf.
- Wahl besteht, solange Ziel ≠ aktuell; Ziel zurück auf aktuell hebt sie auf (17 Regel 10).
- Grenzen sperren − oder + mit Grund (L3).

**When to Use**: Anzahlen mit Bedarf als Bezug.
**When NOT to Use**: Werte mit festen Stufen (E4).

**Zustände**: Ziel = aktuell (keine Wahl); Ziel ≠ aktuell (Wahl); Druckzustand auf −, + und „Auf Bedarf“ (Füllung Knochen-Zwei); − oder + gesperrt an der Grenze mit Grund (Z2).
**Accessibility**: Trefferfläche 48 × 48 bis an den Feldrand; die Anzeige „4 → 6“ trägt Ziel und Stand als Text.
**Umsetzung**: Grenzen liefert Schiffe und Reisen (17 Regel 10); Feldhöhe 116 dp im Linien-Panel (17 Regel 16).

### E6 Knopfzeile

**Category**: Eingabe
**Used In**: alle Sheets mit Kommando oder Rückfrage; „Was ist neu“ nach einem Update (nur „Weiter“)

**Description**: Unten im Sheet, wo vorher die Leiste lag, stehen höchstens zwei Knöpfe.

**Specification**:
- Zone 64 dp, Knöpfe 48 dp, Radius 24. Sekundär links (Umriss Knochen-Zwei), Primär rechts.
- Primär ist die Gegenfarbe der Fläche: auf Petrol-Hoch Knochenweiß-Fläche mit Petrol-Text halbfett, auf dem Papier des Bogens Petrol-Fläche.
- Unumkehrbares (Auflösen, Neue Welt, Ersetzen): Primär als Umriss mit Icon, kein Zinnober (17 Regel 7).
- Primär ohne Wahl gesperrt (40 %); nicht live mit „Netz holt auf“ (L3). Knopftexte brechen auf schmalen Bildern zweizeilig um.
- „Abbrechen“ steht immer links. Ohne Sekundärknopf nimmt der Primärknopf die volle Breite („Weiter“ im Bogen; Brennpunkt-Sheet ohne Verweis).

**When to Use**: jedes Kommando und jede Rückfrage.
**When NOT to Use**: Navigation (E1); mehr als zwei Aktionen (dann Einträge).

**Zustände**: frei; Druckzustand (Füllung Knochen-Zwei); gesperrt (40 %); „Netz holt auf“; Senden und „Wird gesichert“ (B3); Text des Kerns bei `nicht_gesichert`.
**Accessibility**: Knöpfe 48 dp, halbe oder volle Breite. Unumkehrbar zeigt ein Icon, nicht eine Farbe. Bei 130 % brechen Knopftexte zweizeilig um, der Knopf bleibt 48 dp.
**Umsetzung**: Zone 64 dp in `bedien_h` (17 Formulas).

### E7 Textfeld über der Tastatur

**Category**: Eingabe
**Used In**: Spielstand („Text einfügen“); Reederei-Identität (Name im Gründungsblatt)

**Description**: Eines der zwei Sheets mit Tastatur: „Text einfügen“ (Spielstand) und das Gründungsblatt (Reederei-Identität; 17 Regel 13). Die Tastatur ersetzt den Daumenbereich.

**Specification**:
- Unterkante des Sheets folgt der Oberkante der Tastatur; Textfeld 96 dp und Knopfzeile direkt darüber (17 Regel 13, SL2 A).
- Umriss 1,5 dp Knochenweiß, Monospace 13 dp für Codes; Zeichenzahl als Lesezeile.
- Primär („Prüfen“) ohne Text gesperrt.
- Titel bleibt sichtbar; der Kopf scrollt, wenn der Platz fehlt.

**When to Use**: Text, der nicht anders entstehen kann (Import, Name).
**When NOT to Use**: Zahlen (E4, E5), Häfen (E8).

**Zustände**: leer („Prüfen“ gesperrt); Text eingefügt (Zeichenzahl als Lesezeile, „Prüfen“ frei); wird geprüft (B3, Tipps verfallen); Ergebnis oder Grund im Kopf (`spielstand.md` States). Das Sheet folgt der Tastatur mit deren Bewegung.
**Accessibility**: Feld volle Breite, 96 dp hoch; Einfügen über das System (Langdruck, „Einsetzen“). Bei 130 % scrollen die Lesezeilen; auf 320 × 568 bleibt die Titelzeile sichtbar.
**Umsetzung**: `daumen_oben` gilt hier nicht; an seiner Stelle steht die Oberkante der Tastatur minus Textfeld und Knopfzeile (17 Regel 13).

**Reference**: `spielstand-block4.png`.

### E8 Hafenwahl auf der Karte

**Category**: Eingabe
**Used In**: Investieren (Linie anlegen, Schiff, Kai)

**Description**: Das Sheet sinkt auf `sheet_min`, die Karte darüber nimmt Tipps auf Häfen an.

**Specification**:
- Gewählte Häfen tragen Ziffern (Linie) oder einen Ring (Schiff, Kai).
- Ein Tipp auf leere Karte schließt hier nicht (17 Regel 6, 19).
- In der Hafenwahl wählt nur die Karte, keine Liste. Linie: Ein Tipp hängt einen Hafen an, ein erneuter Tipp auf denselben Hafen nimmt ihn heraus; anders lässt er sich nicht entfernen (UR12). Ein Hafen (Schiff, Kai): Ein Tipp auf einen anderen Hafen ersetzt die Wahl (IV-5).
- Im Streifen steht der gewählte Hafen als Eintrag unter `daumen_oben` („Hafen: X · ändern ›“, IV14); er öffnet die Hafenwahl erneut.
- Trefferradius 22 dp; liegen zwei Häfen im Radius, gewinnt der nähere.

**When to Use**: Wahl eines Orts.
**When NOT to Use**: alles ohne Ortsbezug.

**Zustände**: leer (Aufforderung im Kopf, „Weiter“ gesperrt); vorbelegt (Hafen des Brennpunkts); 1 bis 4 Häfen; nicht wählbar (hohl); nur zeigen (Region, Treffer wirken nicht).
**Accessibility**: Trefferradius 22 dp (44-dp-Ziel). Gewählt zeigt Ziffer oder Ring, hohl zeigt nicht wählbar: Form, nicht Farbe. Die gewählten Häfen stehen zusätzlich als Text im Kopf.
**Umsetzung**: Ruf „Hafenwahl“ an die Karte (17 Regel 19); Sheet fest auf `sheet_min`.

**Reference**: `investieren-block2.png`.

### E9 Segment-Schalter

**Category**: Eingabe
**Used In**: Kontor → „Darstellung“ (Feld „Bewegung reduzieren“: System / An / Aus; UR2)

**Description**: Zwei oder drei Segmente stellen eine Geräte-Einstellung, die sofort wirkt.

**Specification**:
- Segmente 44 dp hoch, je mindestens 44 dp breit; genau eines gefüllt Knochenweiß.
- Wirkt sofort, kein Bestätigen, nur auf diesem Gerät.
- Vorgabe zuerst („System“).
- Gewählt: Segment gefüllt Knochenweiß mit Petrol-Grund-Text halbfett wie der Primärknopf (`kontor.md` Darstellung).

**When to Use**: Einstellungen, die kein Spielkommando sind.
**When NOT to Use**: jede Maßnahme oder jeder Kauf (E3, E4 mit Knopfzeile).

**Zustände**: ein Segment gewählt; Druckzustand (Füllung Knochen-Zwei); Lesezeile „Gilt nur auf diesem Gerät.“ oder „Gilt nur bis zum Neuladen.“ (UR4).
**Accessibility**: Segmente 44 dp hoch, je mindestens 44 dp breit; gewählt ist Füllung plus halbfetter Text. Längere Texte brechen um, Segmente wachsen nicht (`kontor.md` Lokalisierung).
**Umsetzung**: kein Kommando an den Kern; 17 und Karte lesen den Wert beim nächsten Übergang aus dem Geräte-Speicher (17 Regel 24, `kontor.md`).

### Bestätigung und Rückmeldung

Mockup: `patterns-block3.png`.

### B1 Bestätigungsstreifen

**Category**: Modal
**Used In**: Investieren (Kauf), Linien-Panel (Auflösen), Spielstand (Ersetzen, Neue Welt)

**Description**: Eine Rückfrage klappt im unteren Teil des offenen Sheets auf. Sie ist keine eigene Ebene und kein Dialog (17 Regel 7, SP4).

**Specification**:
- Titel als Frage (17 dp fett), darunter Sätze des besitzenden Systems (13 dp): Preis und Kasse danach, Folge, Nachweis; bei Unumkehrbarem ein Satz, dass nichts zurückkommt.
- Knopfzeile E6: „Abbrechen“ links, Ausführen rechts. Kauf: Primär gefüllt. Auflösen, Neue Welt, Ersetzen: Umriss mit Icon, kein Zinnober.
- Mindestens zwei Tipps bis zur Ausführung (Eintrag, dann Streifen).
- Der Streifen ersetzt Listenbereich und Felder des Sheets; eine bestehende Wahl verwirft er (17 Regel 7, `panels.md` Z3).
- „Abbrechen“ klappt den Streifen zu und schreibt nichts; das Sheet steht wie vor dem Streifen, ohne Wahl (`panels.md` States).
- „‹ Zurück“, Griff und Systemgeste des Sheets mit dem Streifen verwerfen ihn, nichts wird gesendet (17 Regel 5, `panels.md` Interaction Map). Erhalten bleiben nur die Schritte im Sheet vor dem Streifen: In Linie anlegen behält „‹ Häfen“ die gewählten Häfen; „‹ Häfen“ ist ein Schritt im Sheet, kein „‹ Zurück“ nach R2 (`investieren.md`, 17 States Hafenwahl). Ausnahme B2: Nach dem Export führt „‹ Zurück“ zum offenen Streifen.
- Auf und zu: Animation Standards.
- Kopf darüber scrollt, wenn der Platz fehlt; Streifen und Knopfzeile bleiben im Daumenbereich.

**When to Use**: jeder Kauf und jede Aktion, die nicht rückgängig zu machen ist.
**When NOT to Use**: Maßnahmen mit Prognose (E3 plus Primärknopf, ohne Streifen); Geräte-Einstellungen (E9).

**Zustände**: zu; geht auf (150 ms); offen; Ausführen gesperrt (nicht gedeckt, Kasse reicht nicht; Grund als erste Zeile); Preis geändert (Satz und neuer Preis, Ausführen bleibt frei; `investieren.md` States); Senden (B3); angenommen (Streifen zu, Folge des Systems); abgelehnt (Satz als erste Zeile, Streifen bleibt offen).
**Accessibility**: Knöpfe 48 dp im Daumenbereich; unumkehrbar zeigt ein Icon und einen Satz, keine Signalfarbe. Bei 130 % scrollt der Text des Streifens, die Knopfzeile bleibt stehen.
**Umsetzung**: Zustand des Sheets, keine Ebene (17 Regel 5); Eintrag darüber mit `liste_min` (17 Regel 7).

**Reference**: `patterns-block3.png`, `investieren-block3.png`, `spielstand-block2.png`.

### B2 Rettungs-Eintrag

**Category**: Eingabe
**Used In**: Spielstand (Ersetzen, Neue Welt)

**Description**: Vor einer Aktion, die Daten verwirft, steht direkt über dem Streifen ein Eintrag, der sie vorher sichert.

**Specification**:
- Eintrag E1 mit Unterzeile „empfohlen“; öffnet die sichernde Oberfläche (Export) als Ebene 2.
- „‹ Zurück“ führt zurück zum Streifen; der Streifen bleibt offen.
- Erzwingt nichts: Der Spieler kann ohne Sichern ausführen.

**When to Use**: Ersetzen eines Spielstands, neue Welt, jede künftige Aktion mit Datenverlust.
**When NOT to Use**: Käufe (die Kasse ist kein Datenverlust).

**Zustände**: wie E1 (Druckzustand Fläche Knochen-Zwei 25 %); Unterzeile „empfohlen“.
**Accessibility**: wie E1; die Empfehlung steht als Wort, nicht als Farbe.
**Umsetzung**: 48 dp direkt unter `daumen_oben` mit `liste_min` (17 Regel 7).

### B3 Senden-Zustand

**Category**: Rückmeldung
**Used In**: alle Oberflächen mit Kommando

**Description**: Zwischen Tipp und Antwort des Kerns zeigt der Primärknopf, dass gearbeitet wird; alles andere wartet.

**Specification**:
- Sofort: Druckzustand (Fläche Knochen-Zwei). Nach `sichern_verzug_ms` (Startwert 100): Umriss mit „Wird gesichert“, damit nichts aufblitzt.
- Alle Eingaben gesperrt, Tipps verfallen; nur ein Kommando zugleich (17 Regel 11).
- Angenommen: B4. Abgelehnt: Grund als Satz am Eintrag, Wahl bleibt. `nicht_gesichert`: Text des Kerns am Knopf, Wahl bleibt.
- Spielstand-Abwandlungen: „Wird ersetzt …“, „Wird angelegt …“; dort wirken auch Griff, Karte und „‹ Zurück“ nicht.

**When to Use**: jedes Kommando an den Kern und jedes Schreiben des Spielstands.
**When NOT to Use**: Geräte-Einstellungen (wirken sofort).

**Zustände**: Druckzustand; „Wird gesichert“ nach `sichern_verzug_ms`; angenommen; abgelehnt; `nicht_gesichert`. Alle Wechsel ohne Übergang, ohne Spinner, ohne Pulsieren.
**Accessibility**: Warten zeigt ein Wort am Knopf, nicht nur die Füllung. Der Knopftext bricht bei 130 % um, der Knopf bleibt 48 dp.
**Umsetzung**: `sichern_verzug_ms` als Datenwert (Startwert 100, Bereich 50 bis 300; 17 Game Feel); ein Kommando zugleich (17 Regel 11).

### B4 Kerbe als Bestätigung

**Category**: Rückmeldung
**Used In**: Brennpunkt („Maßnahme gesetzt“), Kontor (Grundsatz gesetzt), Spielstand („Gesichert als Datei“, „Kopiert“), Investieren (Kauf von Kai und Linie, IZ1)

**Description**: Erfolg zeigt die V-Kerbe des Nachweises in Knochen-Zwei mit einem Wort, am Ort der Aktion (BP-OQ-10, Entscheidung des Nutzers 2026-12-09).

**Specification**:
- Kerbe 16 × 10 dp und Wort in Zeile 2 des Eintrags oder Felds, beide in Knochen-Zwei.
- Käufe im Investieren-Blatt: Das Blatt kehrt zur Liste zurück, die Kopfzeile „Gekauft: …“ steht oben. Beim Kai trägt der Eintrag des Kaufs die Kerbe, bei einer Linie der neue Linien-Eintrag, nicht „Neue Linie“. Kerbe und Kopfzeile stehen bis zur nächsten Wahl (Investitionen und Netzstile, Game Feel, IZ1; `investieren.md`, IV-OQ-8, Entscheidung des Nutzers 2026-12-09).
- Wahl danach aufgehoben; das Sheet bleibt offen. Ausnahmen: Kredit und Tilgen schließen nach der Annahme zur Herkunft (17 Regel 11, KZ1); nach dem Auflösen einer Linie schließt der Stapel (`panels.md` Z1).
- Hat das System einen Satz zur Wirkung („Gilt ab der nächsten Zuweisung.“), steht er als Lesezeile im Kopf (17 Regel 11).
- Kein Häkchen, kein Farbblitz, kein Toast; erscheint ohne Übergang.

**When to Use**: jede angenommene Aktion, die am Ort sichtbar bleiben soll.
**When NOT to Use**: Kauf einer Region (nur die Kopfzeile „Gekauft: …“, denn „Nächste Region“ zeigt danach die folgende Region oder fehlt); Kauf eines Schiffs (die Oberfläche wechselt zu „Nach dem Schiffskauf“; die Kerbe dort gehört zu `schiffszahl_setzen`).

**Zustände**: gesetzt (Kerbe und Wort); nach neuer Wahl wieder wählbar.
**Accessibility**: Kerbe plus Wort in Knochen-Zwei, kein Farbsignal. Das Wort bricht bei 130 % um, das Feld behält seine Höhe nach K10.
**Umsetzung**: Satz zur Wirkung vom besitzenden System (17 Regel 11).

### Lesen und Datenanzeige

### L1 Lesezeile und Grund-Zeile

**Category**: Datenanzeige
**Used In**: alle Specs

**Description**: Über `daumen_oben` stehen nur Zeilen zum Lesen. Sie erklären die Lage, bevor der Daumen handelt.

**Specification**:
- 18 bis 24 dp, Rolle Nebentext; brechen um; scrollen im Kopf, wenn `sheet_oben` erreicht ist. Titelzeile und Bedienung scrollen nie.
- Grund-Zeile: erste Lesezeile in Knochenweiß, wenn ein Band, ein Fehler oder eine Folge das Sheet geöffnet hat (SP1, SZ1).
- Leere Angabe als „–“.

**When to Use**: Stand, Beleg, Grund, Satz zur Wirkung.
**When NOT to Use**: als Bedienelement; nichts über `daumen_oben` ist tippbar außer den drei Ansichts-Elementen Hinweisband, Griff und „‹ Zurück“ (17 Regel 1).

**Zustände**: Lesezeile; Grund-Zeile (Knochenweiß); Warnung zum Eingriff mit Nachweis-Zeichen, sobald eine Wahl besteht, Ort und Reihenfolge nach L7 (17 Regel 10); leer („–“).
**Accessibility**: Kontrast mindestens 4,5:1 (Knochen-Zwei 5,25:1). Bei 130 % brechen Zeilen um und der Kopf scrollt.
**Umsetzung**: Kopfhöhe bis `sheet_oben` (17 Formulas).

### L2 Prognose-Zeile

**Category**: Datenanzeige
**Used In**: Brennpunkt, Linien-Panel, Grundsätze-Blatt, Nach dem Schiffskauf

**Description**: Zeile 2 jedes Kandidaten-Felds zeigt die Prognose als Wörter mit einem kurzen Messing-Muster davor.

**Specification**:
- Wörter in Knochenweiß: Richtung, Größe, Zeit („Plus · groß · lohnt ab morgen“); „ · vorläufig“ in Knochen-Zwei am Ende, nie eigene Zeile (`brennpunkt.md` Layout).
- Muster 24 × 4 dp: Plus 6/4, Minus 6/2/2/2, Messing; bei „kaum Wirkung“ kein Muster, der Platz bleibt.
- Die längste Wortform der Sprache bestimmt die Feldhöhe (K10).

**When to Use**: nur für Prognosen (Messing nur Prognose, Art Bible).
**When NOT to Use**: Ergebnisse (Nachweis, Kerbe); Beträge.

**Zustände**:
- **Leer:** bis 150 ms nach dem Öffnen bleibt Zeile 2 leer.
- **Wird gerechnet:** ab 150 ms vor dem ersten Messpunkt „wird gerechnet“ in Knochen-Zwei neben einer punktierten Knochen-Zwei-Linie; kein Spinner, keine Bewegung (17 Visual/Audio, Regel 16).
- **Vorläufig:** Muster und Wörter, dahinter „ · vorläufig“ in Knochen-Zwei; am Horizont entfällt „vorläufig“ ohne Übergang.
- **Fertig:** Muster und Wörter.
- **Keine Prognose:** „keine Prognose“ in Knochen-Zwei, ohne Muster; Wählen und Bestätigen bleiben möglich (`brennpunkt.md` States).
- **Gesperrt:** statt der Zeile der Grund (L3).

Alle Wechsel ohne Übergang.
**Accessibility**: Muster und Wörter sagen dasselbe; das Messing-Muster ist nie die einzige Angabe. Bei 130 % wird das Feld dreizeilig nach K10.
**Umsetzung**: Kandidaten, Lauf und Neustart nach 17 Regeln 14 bis 16. Vorgabe für das Godot-Theme: PB-OQ-4.

### L3 Gesperrt mit Grund

**Category**: Rückmeldung
**Used In**: alle Specs

**Description**: Was nicht geht, bleibt sichtbar und sagt, warum.

**Specification**:
- Name oder Knopf 40 % Deckkraft; der Grund als Satz des besitzenden Systems in voller Deckkraft darunter oder am Knopf.
- Nicht live (Kern nicht Live): alle Primärknöpfe tragen „Netz holt auf“, Ansehen bleibt möglich (17 Regel 12). Ausnahme: „Ersetzen“ und „Neue Welt“ bleiben frei (SZ2 A).
- Gesperrte Elemente sind von WCAG 1.4.3 ausgenommen; der Grund ist es nicht.

**When to Use**: jede nicht verfügbare Maßnahme, jeder nicht gedeckte Kauf.
**When NOT to Use**: Elemente, die es in diesem Zustand gar nicht gibt (dann weglassen, etwa „Tilgen“ ohne Schuld).

**Zustände**: gesperrt mit Grund; nicht live; wieder frei ohne Übergang.
**Accessibility**: 40 % plus Satz; der Satz hat volle Deckkraft und mindestens 4,5:1. Der Grund bricht bei 130 % um.
**Umsetzung**: Prüfen vor dem Zeigen und Kernstatus nach 17 Regeln 9 und 12.

### L4 Fokus auf der Karte

**Category**: Overlay
**Used In**: Brennpunkt-Sheet; verwandt: Hafenauswahl, Linienfilter (Panels)

**Description**: Die Karte rückt den Ort eines offenen Sheets über dessen Oberkante und dämpft den Rest.

**Specification**:
- 17 meldet der Karte die Sheet-Oberkante; die Karte verschiebt sich (`auto_versatz`) und stellt den Ort frei.
- Endet, wenn der Stapel schließt (17 Regel 6); verschwindet der Brennpunkt, bleibt die Freistellung bis dahin.
- Fokus in 200 ms; reduzierte Bewegung: Animation Standards.

**When to Use**: Sheets, die sich auf einen Ort beziehen.
**When NOT to Use**: Kontor, Spielstand und andere Sheets ohne Ort.

**Zustände**: aus; Fokus läuft (200 ms); Fokus steht; bleibt nach verschwundenem Brennpunkt bis zum Schließen.
**Accessibility**: Fokus entsteht durch Wegnehmen, nicht durch ein Farbsignal (17 Visual/Audio); der Titel des Sheets nennt den Ort (`brennpunkt.md` Layout).
**Umsetzung**: `auto_versatz` und Fokus gehören der Karte; 17 meldet nur die Sheet-Oberkante (17 Regel 6).

### L5 Band im Sheet

**Category**: Rückmeldung
**Used In**: Kontor, Abrechnungsbogen (Dispo-Band)

**Description**: Ein Umriss-Band im Kopf eines Sheets meldet einen Zustand, der das ganze Blatt betrifft.

**Specification**:
- Umriss mit „!“ und Satz des besitzenden Systems; Knochenweiß im Kontor, Petrol im Bogen.
- Keine Signalfarbe, kein Schuldton; liegt über `daumen_oben` und ist kein Bedienelement.
- Wächst der Kopf, steigt das Sheet bis `sheet_oben`; darüber scrollt der Kopf.

**When to Use**: anhaltende Zustände eines Blatts (Dispo).
**When NOT to Use**: Spielstand-Zustände (R4); Ereignisse (Logbuch).

**Zustände**: kein Band; Band (Knochenweiß im Kontor, Petrol im Bogen).
**Accessibility**: Icon „!“ plus Satz, keine Signalfarbe. Bei 130 % bricht der Satz um, der Kopf wächst bis `sheet_oben`.
**Umsetzung**: Satz vom besitzenden System (Wirtschaft und Abrechnung).

### L6 Leerzustand

**Category**: Datenanzeige
**Used In**: Brennpunktliste, Panels, Kontor

**Description**: Eine leere Liste zeigt eine Lesezeile mit dem Satz des Systems statt einer leeren Fläche.

**Specification**:
- Brennpunktliste: „Alles bearbeitet. Das Netz läuft.“; leere Angaben im Kopf als „–“.
- Keine Illustration, kein Knopf, der Arbeit erfindet.

**When to Use**: jede Liste, die leer sein kann.
**When NOT to Use**: Ladezustände (dann „Netz holt auf“, L3).

**Zustände**: leer; erster Eintrag erscheint ohne Übergang.
**Accessibility**: Satz statt Fläche; bei 130 % bricht er um.
**Umsetzung**: Satz vom besitzenden System.

### L7 Nachweis-Warnung (N18)

**Category**: Rückmeldung
**Used In**: Brennpunkt (Kopf), Linien-Panel (Kopf), Kontor (Grundsätze, Kopf), Investieren (Streifen von `linie_kaufen` und `kai_kaufen`), Linien-Panel (Streifen von `linie_aufloesen`)

**Description**: Vor dem Bestätigen eines Eingriffs sagt eine Lesezeile mit dem Nachweis-Zeichen, dass ein laufender Nachweis dadurch ohne Ergebnis bleibt. Sie warnt, sperrt aber nichts.

**Specification**:
- Auslöser: Die Lesesicht meldet `verdraengt_bei_naechstem_eingriff` = wahr. 17 liest den Wert vor dem Bestätigen über `LesesichtPort` (17 Regel 10; Nachweis N18, AC-77). Meldet die Lesesicht den Wert nicht, steht keine Warnung.
- Inhalt: Nachweis-Zeichen (offener Strich mit V-Knick, Knochenweiß) und Hinweistext des Nachweises, Rolle Nebentext, bis 2 Zeilen. Kein Zinnober, kein Messing.
- Ort im Sheet: Lesezeile (L1) im Kopf über `daumen_oben`, sobald eine Wahl besteht. Ohne Wahl oder nach Aufheben der Wahl entfällt sie (`panels.md`, `brennpunkt.md`).
- Ort im Bestätigungsstreifen: Zeile im Text des Streifens, bei Kommandos mit Eingriffs-ID ungleich 0 (`linie_kaufen`, `kai_kaufen`, `linie_aufloesen`). Bei `schiff_kaufen` und `region_erschliessen` (ID 0) steht sie nie (Investitionen und Netzstile Regeln 7 bis 9; `investieren.md`, IV-OQ-7).
- Reihenfolge von oben, im Kopf wie im Streifen: Satz zur Folge (nur bei gewählter Grundsatz-Maßnahme, UR9), N18-Warnung, „Ohne eigenen Nachweis“ direkt über `daumen_oben` bzw. als letzte Nachweis-Zeile des Streifens. Was nicht gilt, entfällt ohne Lücke (17 Regel 10; `brennpunkt.md` K5, UR8; `investieren.md`, IV-OQ-7, Entscheidung des Nutzers 2026-12-09).
- Sprung des Kopfs: Erscheint die Warnung im Kopf, springt der Kopf ohne Animation so weit, dass die Warnung ganz sichtbar ist. Steht „Ohne eigenen Nachweis“ darunter und reicht der Platz nicht (320 × 568), wird der Hinweis angeschnitten, nicht die Warnung. Ist die Warnung höher als der Platz der Lesezeilen, wächst der Kopf um die fehlende Höhe, auf 320 × 568 und iPhone SE höchstens um 24 dp auf 48 dp, und die Liste wird kürzer (UR19). Danach scrollt der Spieler frei (UR14, präzisiert durch UR16 und UR19, Entscheidungen des Nutzers 2026-12-09). Im Streifen gibt es keinen Sprung; sein Text scrollt nach B1.
- `daumen_oben`, Felder und Knopfzeile ändern sich nicht. Die Warnung kostet keinen Tipp; der Primärknopf bleibt frei und sendet beim ersten Tipp.

**When to Use**: jedes Bestätigen eines Eingriffs mit eigener Eingriffs-ID, wenn die Lesesicht die Verdrängung meldet.
**When NOT to Use**: Kommandos mit Eingriffs-ID 0 (`schiff_kaufen`, `region_erschliessen`); Geräte-Einstellungen (E9); die Grenze ohne Verdrängung (dann nur „Ohne eigenen Nachweis“ als Lesezeile, L1).

**Zustände**: keine Warnung; Warnung (Wahl besteht oder Streifen offen, Wert wahr); Warnung über „Ohne eigenen Nachweis“; entfallen nach Aufheben der Wahl, nach „Abbrechen“ oder nach einem neuen Snapshot mit Wert falsch. Erscheinen und Entfallen ohne Übergang.
**Accessibility**: Zeichen plus Text, keine Signalfarbe; Kontrast wie L1. Bei 130 % bricht der Text um; der Sprung des Kopfs hält die Warnung sichtbar.
**Umsetzung**: Wert über `LesesichtPort` (17 Regel 10); Hinweistext vom Nachweis; Kopfhöhe nach `kopf_h` (17 Formulas).

**Reference**: `panels.md` (N18-Warnung, Zustand 7 · Schmales Bild), `brennpunkt.md` (K5, Komponenten N18-Warnung und „Ohne eigenen Nachweis“, BP-8), `investieren.md` (Bestätigungsstreifen, IV-4a).

---

### L8 Zielkarte

**Category**: Datenanzeige
**Used In**: Einstieg (Ziele; `einstieg.md`, Wireframes 9 und 9b)

**Description**: Eine Karte in Ruhe über der Leiste nennt genau ein nächstes Ziel und den Weg dorthin (Entscheidung des Nutzers 2026-12-24, neuer Einstieg).

**Specification**:
- Fläche Knochenweiß, Radius 12, Breite B − 32, Unterkante 8 dp über der Leiste; Höhe folgt dem Text (`einstieg.md`, Layout Zones).
- Von oben: Titel, Segmente (L10), höchstens drei Sätze, nur bei einem Ziel mit Preis Lesezeile und Balken (L11), höchstens zwei Knöpfe, Primär rechts.
- Sie ist kein Sheet und sperrt nichts: Karte, Leiste und Band bleiben bedienbar (17 Regel 27). Ihre eigene Fläche gibt keinen Tipp an die Karte weiter.
- Knöpfe öffnen nur eine Oberfläche oder klappen die Karte zur Zielzeile (L9) ein; sie senden nie ein Kommando.
- Zeiten und Preise nur aus Lesesichten; liefert keine Lesesicht den Wert, entfällt der Satz.

**When to Use**: ein nächstes Ziel, das der Spieler in Ruhe liest.
**When NOT to Use**: Rückfragen (B1), Warnungen (R4, L5), Schritte mit Eingabesperre (Textkarte von 19).

**Zustände**: offen; eingeklappt (L9); Erfüllt-Text mit „Weiter ›“; ausgeblendet unter Sheet, Lauf, Rückkehr, Folge, Szene und Schritt.
**Accessibility**: Text Petrol auf Knochenweiß; Knöpfe mindestens 44 dp hoch; bei großer Schrift wächst sie nach oben, ab 6 Zeilen scrollt der Text.
**Umsetzung**: gehört Einstieg (19 Regel 16); 17 meldet Ruhe und öffnet die Oberflächen.

---

### L9 Zielzeile

**Category**: Datenanzeige
**Used In**: Einstieg (Ziele; `einstieg.md`, Wireframe 10)

**Description**: Die eingeklappte Zielkarte: eine Zeile mit Kurzname und Stand (Entscheidung des Nutzers 2026-12-24, neuer Einstieg).

**Specification**:
- 44 dp hoch, Breite und Unterkante wie L8; links „Ziel: {Kurzname}“, rechts der Stand und „›“.
- Immer eine Zeile, nie Auslassungspunkte; reicht die Breite nicht, entfällt der Stand.
- Die ganze Zeile ist tippbar und öffnet L8. In der Nahsicht der Karte ist sie ausgeblendet.

**When to Use**: jeder spätere Besuch, solange ein Ziel offen ist.
**When NOT to Use**: Meldungen und Warnungen; mehr als ein Ziel zugleich.

**Zustände**: sichtbar; Druckzustand; ausgeblendet (Nahsicht und wie L8).
**Accessibility**: Trefferfläche 44 dp; der Stand steht als Wort oder Prozentzahl, nie nur als Farbe.
**Umsetzung**: wie L8.

---

### L10 Segmente

**Category**: Datenanzeige
**Used In**: Zielkarte (L8)

**Description**: Vier kurze Balken zeigen, wie viele der Schritte des Einstiegs geschafft sind (Entscheidung des Nutzers 2026-12-24, neuer Einstieg).

**Specification**:
- Vier gleich breite Balken, 6 dp hoch, 6 dp Abstand: erste Fahrt und die drei Ziele.
- Erfüllt: Fläche Petrol. Offen, auch das laufende Ziel: Umriss 1,5 dp.
- Kein Zählen, kein Aufleuchten; der Wechsel erscheint ohne Übergang.

**When to Use**: eine kleine, feste Zahl von Schritten.
**When NOT to Use**: Anteile und Beträge (L11); Seitenzahlen.

**Zustände**: gefüllt; offen.
**Accessibility**: Fläche gegen Umriss, in Graustufen lesbar; nicht tippbar.
**Umsetzung**: Zustand aus der Zielauswahl von Einstieg (19 Regel 15).

---

### L11 Fortschrittsbalken

**Category**: Datenanzeige
**Used In**: Zielkarte bei Z3 (L8)

**Description**: Ein Balken zeigt, welcher Teil eines Preises schon bezahlt oder in der Kasse ist (Entscheidung des Nutzers 2026-12-24, neuer Einstieg).

**Specification**:
- 6 dp hoch, Umriss 1,5 dp, Füllung Petrol, höchstens voll.
- Darüber steht immer die Lesezeile mit den Zahlen („106 300 von 152 000“); offene Erlöse stehen getrennt und zählen nicht.
- Er ändert sich nur mit dem Snapshot, ohne Übergang.

**When to Use**: ein bekannter Preis, auf den der Spieler spart.
**When NOT to Use**: Warten, Laden und Rechnen (kein Ersatz für die ausgeschlossene Progress Bar); Ziele ohne Preis.

**Zustände**: leer; teilweise; voll.
**Accessibility**: Die Zahlen tragen die Aussage, der Balken nur das Bild; Füllung gegen Umriss.
**Umsetzung**: `ziel_fortschritt` (19 Formulas).

---

### L12 Kopfzeile der Eröffnung

**Category**: Datenanzeige
**Used In**: Einstieg, Szenen E1 bis E4 (`einstieg.md`, Layout Zones)

**Description**: Eine Zeile oben nennt in der Eröffnung die gezeigte Zeit und die Kasse (Entscheidung des Nutzers 2026-12-24, neuer Einstieg).

**Specification**:
- Sie steht am Ort der Zeitzeile von 17 und ersetzt sie (17 Regel 26); mit Hinweisband direkt darunter. Fläche Petrol-Tief, 24 dp, Rolle Nebentext.
- Immer eine Zeile, nie Umbruch, nie Auslassungspunkte. Reicht die Breite nicht, entfallen der Reihe nach „ · Zeitraffer“, „Kasse“, die Zeitangabe.
- Offener Erlös steht als „+ {Erlös}“ neben der Kasse und wird nie addiert. Im Rückblick steht nur „Rückblick“.

**When to Use**: die Szenen E1 bis E4.
**When NOT to Use**: Ruhe (Zeitzeile von 17) und der Lauf von 16 (eigener Streifen).

**Zustände**: E1 und E2; E3 mit laufender Uhr; E4 mit Erlös; Rückblick.
**Accessibility**: keine Bedienung; bei großer Schrift entfallen Teile statt umzubrechen.
**Umsetzung**: gehört Einstieg (19 Regel 7).

---

## Animation Standards

Rahmen: 150 bis 250 ms, wie auf der Karte (17 Visual/Audio). Kurven ease-out oder ease-in-out; kein Federn, kein Überschießen, kein Nachschwingen (17 Game Feel). Maßgeblich sind die Dauern dieser Tabelle; wo ein Muster eine Dauer nennt, wiederholt es sie nur. „–“ heißt: Die Quelle nennt keine Kurve; es gilt der Rahmen.

| Übergang | Dauer (ms) | Kurve | Muster | Quelle |
| ---- | ---- | ---- | ---- | ---- |
| Sheet öffnen (Ebene 1), deckt die Leiste | 200, von unten | ease-out | R1 | 17 Visual/Audio; `hauptbildschirm.md` |
| Sheet schließen, Ziehen über `zieh_zu`, Stapel schließt | 150, nach unten | – | R1 | 17 Visual/Audio; `brennpunkt.md`, `panels.md` |
| Loslassen unter `zieh_zu` (zurückfedern) | 150 | ease-out, ohne Überschießen | R1 | 17 Game Feel |
| Griff ziehen | folgt dem Finger 1:1, höchstens ein Bild Versatz | – | R1 | 17 Game Feel |
| Ebene 2 ersetzt Ebene 1 und zurück; Stapel rückt nach | 150, Überblendung | – | R1, R2, E1, E2 | 17 Visual/Audio; UR7 |
| Bestätigungsstreifen auf und zu | 150 | – | B1 | 17 Visual/Audio |
| Abrechnungsbogen öffnen | 250, von unten | – | R1 (Bogen) | 17 Visual/Audio |
| Leiste aus und ein (Lauf) | 150 | ease-out | R3 | 17 Visual/Audio; `hauptbildschirm.md` |
| Hafenwahl: Sheet auf `sheet_min` | 200 | ease-out | E8 | `investieren.md` |
| Fokus auf der Karte | 200 | – | L4 | `brennpunkt.md` (9 Game Feel) |
| Hervorhebung von 19 | 150, Einblenden | – | Einstieg Teil 2 | `hauptbildschirm.md` |
| Zielkarte wird Zielzeile und zurück | 150 | – | L8, L9 | `einstieg.md` |
| Wahl, Aufheben, Druckzustand, „Wird gesichert“, Kerbe, Prognose-Wechsel, Reiterwechsel, Text des Hinweisbands, neuer Listeneintrag, Nachweis-Warnung und Sprung des Kopfs zu ihr | ohne Übergang | – | E3–E6, R4, R5, B3, B4, L2, L6, L7 | `brennpunkt.md`, `kontor.md` Bewegung |
| „Text einfügen“ folgt der Tastatur | wie die Tastatur des Systems | wie das System | E7 | `spielstand.md` |

**Zeitziele und Verzögerungen** (keine Animation):

| Ziel | Wert | Quelle |
| ---- | ---- | ---- |
| Wahl und Druckzustand sichtbar | im nächsten Bild (höchstens 16 ms bei 60 Bildern/s) | 17 Game Feel (für die Wahl; für den Druckzustand Festlegung dieser Bibliothek) |
| Sheet beginnt nach Kartentreffer | höchstens 33 ms nach der Meldung der Karte | 17 Game Feel, AC-40 |
| „Wird gesichert“ | nach `sichern_verzug_ms` (Startwert 100, Bereich 50 bis 300) | 17 Regel 11, Game Feel |
| „wird gerechnet“ | ab 150 ms vor dem ersten Messpunkt | 17 Regel 16 |

**Unterbrechung.** Ein Tipp während eines Übergangs setzt den Übergang ans Ende; die Eingabe gilt im Endzustand. Während Senden verfallen Tipps (17 Game Feel, Regel 11).

**Reduzierte Bewegung.** Schalter Kontor → „Darstellung“ → Feld „Bewegung reduzieren“: System (Vorgabe, folgt der Systemeinstellung) / An / Aus (BF3 B, UR2). Ist sie aktiv, springen alle Übergänge sofort ins Schlussbild; es gibt kein Überblenden als Ersatz. Die Heckwelle ruht, der Zeitraffer läuft nicht ab. Die Zeitziele für die erste Antwort gelten unverändert (Folgerung dieser Bibliothek; 17 nennt sie nur ohne reduzierte Bewegung).

**Immer ausgeschlossen**: Pulsieren, Glow, Spinner, Tipp-Echo (Ring, Puls, Farbblitz), Zinnober als Fläche oder Text, Bewegung in Ruhe (17 Visual/Audio, Game Feel).

---

## Sound Standards

Im MVP spielt 17 keine Töne und nutzt keine Haptik (17 Audio, Entscheidung des Nutzers 2026-11-17). 17 meldet fünf Signale, damit Audio (System 26, Alpha) sie ohne Änderung an 17 mit Tönen belegen kann. Weitere Signale nennt 17 nicht.

| Signal von 17 | Ereignis | Muster | Ton im MVP |
| ---- | ---- | ---- | ---- |
| Sheet geöffnet | Ebene 1 oder 2 öffnet | R1 | keiner |
| Sheet geschlossen | Sheet oder Stapel schließt | R1 | keiner |
| Kommando angenommen | Antwort des Kerns: angenommen | B3, B4 | keiner |
| Kommando abgelehnt | Antwort des Kerns: abgelehnt | B3, L3 | keiner |
| Bogen geöffnet | Abrechnungsbogen öffnet | R1 (Bogen) | keiner |

Kein Zustand hängt an einem Ton; jedes Signal hat ein Bild (17 Visual/Audio).

---

## Gaps & Patterns Needed

**Oberflächen ohne UX-Spec**, die neue Muster brauchen (Specs folgen, wenn die Systeme dran sind):

| Muster | Für | Quelle | Hinweis |
| ---- | ---- | ---- | ---- |
| Textkarte mit Hervorhebung (Ring, Abdeckung) | Einstieg Teil 2; in den Szenen E1 bis E4 dieselbe Karte ohne Ring und Abdeckung | Einstieg UI Requirements | Text nennt das Element; „Überspringen“, „Weiter ›“, in T2-1 „Ansehen“ |
| Zeitraffer-Lauf, unterbrechbar | Zeitraffer, Rückkehr, Logbuch (16) | 16 Regeln 7 bis 9 | ein Tipp beendet; reduzierte Bewegung: kein Lauf |
| Rückkehr-Liste und Logbuch-Filter „Neu“/„Alle“ | 16 | 16 Regel 16 | prüfen, ob Filter = R5 Reiter |
| Nachweis-Folge nach dem Zeitraffer | Nachweis (11), Folge (17 Regel 18) | Nachweis UI | Reihenfolge Nachweis → Bogen → Brennpunkte |
| Farbwahl-Tupfen | Gründungsblatt (18) | Identität Regel 5 | 7 Tupfen, 48 × 48 dp, genau einer gewählt |
| Ladebildschirm, Querformat-Hinweis | Einstieg, 17 Regel 23 | Einstieg, 17 | Vollbild-Zustände ohne Sheet; Uhr-Rückfrage und Meldebildschirm sind Sheets von 17 über dem Ladebildschirm (Einstieg Visual/Audio; UX-Spec `einstieg.md`, Wireframes 7 und 8). Abgleich mit 19 Visual/Audio, 2026-12-10 |

**Widersprüche und Konsolidierung:**

- ~~**E7 und 17 Regel 13.**~~ **Erledigt:** 17 Regel 13 und UI Requirements nennen zwei Sheets mit Tastatur, „Text einfügen“ und das Gründungsblatt.
- ~~**Primärknopf in `investieren.md`.**~~ **Erledigt:** „Kaufen“ ist dort Knochenweiß-Fläche mit Petrol-Text nach E6 (Layout, Last Updated 2026-12-08).
- ~~**Eintragshöhe in `investieren.md` (PB1 A).**~~ **Erledigt:** Linien-Einträge „Nach dem Schiffskauf“ stehen auf `zeile_h` (Layout Zones, Layout).
- **Spielstand-GDD.** Dialoge werden Streifen und Sheets (B1, SP4); schon als Nachzug in `spielstand.md` geführt.
- **Ebene 2 in `spielstand.md`.** Die Bewegungstabelle nennt für Export, Import und Vergleich als Ebene 2 200 ms; es gilt 150 ms Überblendung (17 Visual/Audio, UR7, Animation Standards). Nachzug in `spielstand.md`.
- **Sprung des Kopfs zur N18-Warnung (UR16).** Erledigt 2026-12-09: 17 Regel 10 und `panels.md` sind nachgezogen. Das Linien-Panel hat keinen Hinweis „Ohne eigenen Nachweis“, dort springt der Kopf weiter ans Ende (UR14); sonst gilt L7.
- **Chipbreite in `panels.md`.** Die Spec nennt den Chip auf 320 „etwa 63 × 52“; 63 dp ist die Innenbreite, außen misst er etwa 66 dp (`investieren.md`, `kontor.md`, E4). Nachzug in `panels.md`.

---

## Open Questions

| Nr. | Frage | Besitzer | Klären bis |
| ---- | ---- | ---- | ---- |
| PB-OQ-1 | ~~Nachzüge aus PB1 A und den Widersprüchen oben in `investieren.md` und 17 Regel 13.~~ **Erledigt** (17 Regel 13 und UI Requirements; `investieren.md` Layout). Neue Nachzüge stehen unter „Widersprüche und Konsolidierung“. | – | – |
| PB-OQ-2 | Muster der Lücken-Tabelle mit den UX-Specs für Einstieg, 16 und 18 festlegen. | `ux-designer` | mit den jeweiligen `/ux-design` |
| PB-OQ-3 | Schriftfamilie offen (HB-OQ-3); alle Maße hier gelten für die Platzhalterschrift. | `art-director` | vor dem ersten UI-Spike |
| PB-OQ-4 | Ein Godot-Theme mit diesen Mustern als Szenen (Sheet, Eintrag, Feld, Chips, Knopfzeile) vor dem ersten UI-Spike anlegen? | `ui-programmer` | vor dem ersten UI-Spike |
| PB-OQ-5 | ~~Player Journey fehlt (`design/player-journey.md`); nach Vorlage anlegen. UX-Review 2026-12-09 lief ohne sie.~~ **Erledigt** (erledigt 2026-12-10, Journey-Map Approved am 2026-12-09; die sechs UX-Specs verweisen auf die Phasen, OQ-PJ-7). | – | – |
