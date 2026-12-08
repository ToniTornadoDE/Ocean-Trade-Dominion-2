# Interaction Pattern Library

> **Status**: Ready for Review
> **Author**: Nutzer + ux-designer
> **Last Updated**: 2026-12-08
> **Quellen**: `design/gdd/entscheidungs-oberflaeche.md` (17), UX-Specs `hauptbildschirm.md`, `brennpunkt.md`, `panels.md`, `kontor.md`, `investieren.md`, `spielstand.md`, `design/accessibility-requirements.md`, `design/art/art-bible.md`
> **Mockups**: `design/ux/mockups/patterns-block1.png` (Grundform, PB1), `patterns-block2.png` (Rahmen und Eingabe), `patterns-block3.png` (Bestätigung und Lesen)
> **Template**: Interaction Pattern Library

---

## Overview

Diese Bibliothek sammelt die Muster, die die sechs UX-Specs zu System 17 schon benutzen, und legt sie einmal fest. Eine neue Oberfläche wählt ihre Bauteile hier und erfindet keine eigenen. Weicht eine Spec ab, gilt das Muster; die Abweichung wird als Nachzug in der Spec geführt.

Gemeinsamer Rahmen für alle Muster:

- **Plattform.** iPhone im Hochformat, nur Touch, ein Finger. Kein Ton, keine Haptik im MVP.
- **Daumenbereich.** Alles Bedienbare liegt unter `daumen_oben` (17 Regel 1, Formel `daumen_oben`). Darüber stehen nur Lesezeilen und vier Ansichts-Elemente: Hinweisband, Griff, „‹ Zurück“, Reiter.
- **Maße.** Trefferfläche mindestens 44 × 44 dp. Knöpfe 48 dp. Einträge 48 dp in Sheets ohne Felder, sonst `zeile_h` (60, auf schmalen Bildern 80; PB1 A).
- **Farbe.** Petrol-Hoch als Fläche, Knochenweiß als Text, Knochen-Zwei als Nebentext und Umriss. Messing nur für Prognose, Zinnober nur für die Engpass-Marke. Kein Zustand hängt an Farbe allein (`accessibility-requirements.md`).
- **Bewegung.** Ease-out, kein Federn, kein Tipp-Echo. Mit reduzierter Bewegung springt jeder Übergang ins Schlussbild.
- **Texte.** Wortlaute gehören dem besitzenden System; 17 legt Ort und Ablauf fest.

---

## Pattern Catalog

| Nr. | Muster | Kategorie | Kurz | Benutzt in |
| ---- | ---- | ---- | ---- | ---- |
| R1 | Sheet mit Griff | Rahmen | Fläche von unten, höchstens 2 Ebenen | alle |
| R2 | Zurück auf Ebene 2 | Navigation | „‹ Zurück“ führt zur Herkunft | alle mit Ebene 2 |
| R3 | Leiste | Navigation | drei Pillen am unteren Rand | Hauptbildschirm |
| R4 | Hinweisband | Rückmeldung | ein Band oben, öffnet Menü Spielstand | Hauptbildschirm, Spielstand |
| R5 | Reiter | Navigation | wechselt den Inhalt eines Blatts | Kontor (Grundsätze) |
| E1 | Eintrag | Eingabe | Zeile mit Pfeil, öffnet eine Oberfläche | alle |
| E2 | Verweis | Navigation | Eintrag in ein anderes System | Brennpunkt, Panels, Kontor |
| E3 | Wahl-Feld | Eingabe | Maßnahme wählen, dann bestätigen | Brennpunkt, Kontor, Panels |
| E4 | Stufen-Chips | Eingabe | vier Stufen statt Zahleneingabe | Panels, Kontor, Investieren |
| E5 | Zähler | Eingabe | Zielzahl mit − und + | Panels, Investieren |
| E6 | Knopfzeile | Eingabe | höchstens 2 Knöpfe, Primär rechts | alle |
| E7 | Textfeld über der Tastatur | Eingabe | einziges Feld mit Tastatur | Spielstand |
| E8 | Hafenwahl auf der Karte | Eingabe | Häfen per Tipp auf die Karte | Investieren |
| E9 | Segment-Schalter | Eingabe | Geräte-Einstellung mit sofortiger Wirkung | Kontor → Darstellung |
| B1 | Bestätigungsstreifen | Modal | Rückfrage im Sheet vor Kauf und Unumkehrbarem | Investieren, Panels, Spielstand |
| B2 | Rettungs-Eintrag | Eingabe | „Diese Welt zuerst exportieren“ vor Unumkehrbarem | Spielstand |
| B3 | Senden-Zustand | Rückmeldung | Druckzustand, „Wird gesichert“, Tipps verfallen | alle mit Kommando |
| B4 | Kerbe als Bestätigung | Rückmeldung | V-Kerbe und Wort nach Erfolg | Brennpunkt, Kontor, Spielstand |
| L1 | Lesezeile und Grund-Zeile | Datenanzeige | Kopfzeilen über `daumen_oben` | alle |
| L2 | Prognose-Zeile | Datenanzeige | Muster plus Wort unter dem Feldnamen | Brennpunkt, Panels, Kontor, Investieren |
| L3 | Gesperrt mit Grund | Rückmeldung | 40 % plus Satz, „Netz holt auf“ | alle |
| L4 | Fokus auf der Karte | Overlay | Ort freistellen, Rest dämpfen | Brennpunkt |
| L5 | Band im Sheet | Rückmeldung | Umriss-Band mit „!“ und Satz | Kontor (Dispo) |
| L6 | Leerzustand | Datenanzeige | Lesezeile statt leerer Liste | Brennpunkt, Panels, Kontor |

---

## Patterns

### Rahmen und Navigation

Mockups: `patterns-block1.png` (Sheet-Anatomie), `patterns-block2.png` (R3 bis R5).

### R1 Sheet mit Griff

**Category**: Rahmen
**Used In**: alle sechs Specs

**Description**: Jede Oberfläche außer Karte und Leiste ist ein Sheet, das von unten über Karte und Leiste fährt. Die Karte bleibt oben sichtbar. Der Abrechnungsbogen ist die einzige Abwandlung: Papier statt Petrol, fest ab `bogen_oben`.

**Specification**:
- Petrol-Hoch, Radius 12 oben, Griff 36 × 5 dp in einer Griffzone 12 dp.
- Aufbau von oben: Griff, Titelzeile 44, Lesezeilen, `daumen_oben`, Felder (höchstens 3), Liste, Knopfzeile 64.
- Höhe folgt dem Inhalt, oben begrenzt durch `sheet_oben`, unten mindestens `sheet_min` 240. Wird der Kopf zu hoch, scrollt er; die Bedienung bleibt stehen.
- Stapel höchstens 2 Ebenen (17 Regel 5). Ebene 1 aus Leiste, Kartentreffer oder Folge; Ebene 2 aus Ebene 1.
- Schließen: Griff ziehen ab `zieh_zu`, Tipp auf leere Karte (schließt den Stapel), Systemgeste. Keiner dieser Wege sendet etwas.
- Öffnen 200 ms ease-out; Loslassen unter `zieh_zu` fährt in 150 ms zurück. Reduzierte Bewegung: sofort.

**When to Use**: jede Oberfläche, die Zustand zeigt oder ein Kommando anbietet.
**When NOT to Use**: Rückfragen (B1 statt eigener Ebene); Hinweise ohne Inhalt (R4); ganzseitige Dialoge gibt es nicht.

**Reference**: `patterns-block1.png`, `brennpunkt.md` Layout.

### R2 Zurück auf Ebene 2

**Category**: Navigation
**Used In**: alle Ebene-2-Oberflächen

**Description**: „‹ Zurück“ links in der Titelzeile führt immer zu der Oberfläche, aus der die Ebene 2 geöffnet wurde.

**Specification**:
- Nur auf Ebene 2; Trefferfläche 44 × 44; Rolle Feld.
- Öffnet Ebene 2 einen Verweis, rückt der Stapel nach: Die alte Ebene 2 wird Ebene 1 (17 Regel 5).
- Liegt über `daumen_oben` als eines der vier Ansichts-Elemente; sendet nie ein Kommando.
- Während „Wird gesichert“, „Wird ersetzt …“ und „Wird angelegt …“ wirkungslos.

**When to Use**: jede Ebene 2.
**When NOT to Use**: Ebene 1 (dort schließen Griff, Karte, Systemgeste); als Abbruch einer Rückfrage („Abbrechen“ in B1).

### R3 Leiste

**Category**: Navigation
**Used In**: Hauptbildschirm

**Description**: Drei Pillen am unteren Rand sind der einzige ständige Zugang: Brennpunkte, Kontor, Nah/Welt.

**Specification**:
- Pillen 44 dp hoch auf Petrol-Tief. „N Brennpunkte“ bei N > 0 gefüllt Knochenweiß, bei N = 0 Umriss.
- Nah/Welt zeigt das Ziel des nächsten Tipps.
- Verdeckt, solange ein Sheet offen ist oder der Zeitraffer läuft.
- Schmales Bild: Die Brennpunkte-Pille nimmt ihre Textbreite, die anderen teilen den Rest, je mindestens 44 dp. Die Schrift schrumpft nie.

**When to Use**: nur auf dem Hauptbildschirm.
**When NOT to Use**: als Reiter in Sheets (R5).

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

### R5 Reiter

**Category**: Navigation
**Used In**: Kontor (Grundsätze-Blatt: Am Kai, Beim Laden, Bei Stau)

**Description**: Pillen wechseln den Inhalt eines Blatts zwischen gleichrangigen Teilen.

**Specification**:
- Drei Pillen 44 dp in einer Zeile 56 dp unter `daumen_oben`; aktiver Reiter gefüllt.
- Ansicht, keine Wahl: Ein Wechsel sendet nichts und hebt keine Wahl auf einem anderen Reiter auf.
- Ein Verweis darf das Blatt auf einem bestimmten Reiter öffnen („Kurz laden einstellen“ → Bei Stau).

**When to Use**: höchstens 3 gleichrangige Teile eines Blatts.
**When NOT to Use**: Wahl einer Stufe (E4); Navigation zwischen Oberflächen (E1).

### Eingabe

Mockup: `patterns-block2.png`.

### E1 Eintrag

**Category**: Eingabe
**Used In**: alle Specs

**Description**: Eine Zeile mit Name, optionaler Unterzeile und Pfeil „›“ öffnet eine andere Oberfläche.

**Specification**:
- Höhe 48 dp in Sheets ohne Felder; in Sheets mit Feldern `zeile_h` (60, schmal 80), damit Felder und Liste ein Raster teilen (PB1 A, 17 `liste_min`).
- Name Rolle Feld, Unterzeile Rolle Nebentext mit dem Stand (Saldo, Preis, Zeit). Trennlinie 1 dp Knochen-Zwei 25 %.
- Nicht verfügbar: Name 40 %, Grund in der Unterzeile, kein Pfeil.
- Lange Listen scrollen im Listenbereich, „scrollt · N weitere“ am unteren Rand.

**When to Use**: jeder Weg zu einer anderen Oberfläche.
**When NOT to Use**: eine Wahl (E3, E4); ein Kommando (E6).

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

### E3 Wahl-Feld

**Category**: Eingabe
**Used In**: Brennpunkt-Sheet, Grundsätze-Blatt, Linien-Panel, Nach dem Schiffskauf

**Description**: Ein Feld ist ein Kommando, das eine Maßnahme ist. Der Spieler wählt, liest die Prognose und bestätigt mit dem Primärknopf.

**Specification**:
- (`zeile_h` − 4) dp hoch, Radius 22, Umriss 1,5 dp Knochen-Zwei; immer zweizeilig: Name, darunter Prognose-Zeile (L2). Passt der Name nicht, wird das Feld dreizeilig, gekürzt wird nie.
- Tipp wählt: Umriss 3 dp Knochenweiß, keine Füllung. Zweiter Tipp hebt auf. Höchstens eine Wahl je Sheet.
- Gesperrt (L3): Name 40 %, Grund als Satz voll darunter.
- Gesetzt (B4): Kerbe und „Maßnahme gesetzt“ in Zeile 2. Geltende Wahl: Name 40 %, „gilt jetzt“, nicht wählbar.
- Höchstens 3 Felder je Screen (17 Regel 3).

**When to Use**: jede Maßnahme mit Prognose.
**When NOT to Use**: Beträge und Stufen (E4); Käufe (Eintrag plus B1).

### E4 Stufen-Chips

**Category**: Eingabe
**Used In**: Takt (Linien-Panel, Linie anlegen), Kredit und Tilgen (Kontor)

**Description**: Vier Chips in einem Feld ersetzen jede Zahleneingabe (17 Regel 13).

**Specification**:
- Chips 52 dp hoch, gleich breit (etwa 80 dp, auf 320 etwa 63), Wert groß, darunter Bedarf oder Prozent.
- Gewählt: Umriss 3 dp. Geltende Stufe: 40 % mit „gilt“, nicht wählbar.
- Ein Feld mit Chips zählt als eine Maßnahme.
- Wahl startet die Prognose neu (17 Regel 15).

**When to Use**: Werte mit wenigen sinnvollen Stufen.
**When NOT to Use**: Ziel-Anzahlen, die schrittweise wachsen (E5).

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

### E6 Knopfzeile

**Category**: Eingabe
**Used In**: alle Sheets mit Kommando oder Rückfrage

**Description**: Unten im Sheet, wo vorher die Leiste lag, stehen höchstens zwei Knöpfe.

**Specification**:
- Zone 64 dp, Knöpfe 48 dp, Radius 24. Sekundär links (Umriss Knochen-Zwei), Primär rechts.
- Primär ist die Gegenfarbe der Fläche: auf Petrol-Hoch Knochenweiß-Fläche mit Petrol-Text halbfett, auf dem Papier des Bogens Petrol-Fläche.
- Unumkehrbares (Auflösen, Neue Welt, Ersetzen): Primär als Umriss mit Icon, kein Zinnober (17 Regel 7).
- Primär ohne Wahl gesperrt (40 %); nicht live mit „Netz holt auf“ (L3). Knopftexte brechen auf schmalen Bildern zweizeilig um.
- „Abbrechen“ steht immer links. Ohne Sekundärknopf nimmt der Primärknopf die volle Breite („Weiter“ im Bogen; Brennpunkt-Sheet ohne Verweis).

**When to Use**: jedes Kommando und jede Rückfrage.
**When NOT to Use**: Navigation (E1); mehr als zwei Aktionen (dann Einträge).

### E7 Textfeld über der Tastatur

**Category**: Eingabe
**Used In**: Spielstand („Text einfügen“); Reederei-Identität (Name im Gründungsblatt)

**Description**: Das einzige Sheet mit Tastatur. Die Tastatur ersetzt den Daumenbereich.

**Specification**:
- Unterkante des Sheets folgt der Oberkante der Tastatur; Textfeld 90 bis 96 dp und Knopfzeile direkt darüber (17 Regel 13, SL2 A).
- Umriss 1,5 dp Knochenweiß, Monospace 13 dp für Codes; Zeichenzahl als Lesezeile.
- Primär („Prüfen“) ohne Text gesperrt.
- Titel bleibt sichtbar; der Kopf scrollt, wenn der Platz fehlt.

**When to Use**: Text, der nicht anders entstehen kann (Import, Name).
**When NOT to Use**: Zahlen (E4, E5), Häfen (E8).

**Reference**: `spielstand-block4.png`.

### E8 Hafenwahl auf der Karte

**Category**: Eingabe
**Used In**: Investieren (Linie anlegen, Schiff, Kai)

**Description**: Das Sheet sinkt auf `sheet_min`, die Karte darüber nimmt Tipps auf Häfen an.

**Specification**:
- Gewählte Häfen tragen Ziffern (Linie) oder einen Ring (Schiff, Kai).
- Ein Tipp auf leere Karte schließt hier nicht (17 Regel 6, 19).
- Unter `daumen_oben` steht der Hafen als Eintrag („Hafen: X · ändern ›“, IV14); Häfen sind auch über Listen wählbar.
- Trefferradius 22 dp; liegen zwei Häfen im Radius, gewinnt der nähere.

**When to Use**: Wahl eines Orts.
**When NOT to Use**: alles ohne Ortsbezug.

**Reference**: `investieren-block2.png`.

### E9 Segment-Schalter

**Category**: Eingabe
**Used In**: Kontor → „Darstellung“ (Bewegung)

**Description**: Zwei oder drei Segmente stellen eine Geräte-Einstellung, die sofort wirkt.

**Specification**:
- Segmente 44 dp hoch, je mindestens 44 dp breit; genau eines gefüllt Knochenweiß.
- Wirkt sofort, kein Bestätigen, nur auf diesem Gerät.
- Vorgabe zuerst („System“).

**When to Use**: Einstellungen, die kein Spielkommando sind.
**When NOT to Use**: jede Maßnahme oder jeder Kauf (E3, E4 mit Knopfzeile).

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
- „Abbrechen“ klappt den Streifen zu und schreibt nichts; die Eingaben davor bleiben.
- Auf und zu in 150 ms; reduzierte Bewegung: sofort.
- Kopf darüber scrollt, wenn der Platz fehlt; Streifen und Knopfzeile bleiben im Daumenbereich.

**When to Use**: jeder Kauf und jede Aktion, die nicht rückgängig zu machen ist.
**When NOT to Use**: Maßnahmen mit Prognose (E3 plus Primärknopf, ohne Streifen); Geräte-Einstellungen (E9).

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

### B4 Kerbe als Bestätigung

**Category**: Rückmeldung
**Used In**: Brennpunkt („Maßnahme gesetzt“), Kontor (Grundsatz gesetzt), Spielstand („Gesichert als Datei“, „Kopiert“)

**Description**: Erfolg zeigt die V-Kerbe des Nachweises in Knochenweiß mit einem Wort, am Ort der Aktion.

**Specification**:
- Kerbe 16 × 10 dp und Wort in Zeile 2 des Eintrags oder Felds.
- Wahl danach aufgehoben; das Sheet bleibt offen.
- Hat das System einen Satz zur Wirkung („Gilt ab der nächsten Zuweisung.“), steht er als Lesezeile im Kopf (17 Regel 11).
- Kein Häkchen, kein Farbblitz, kein Toast; erscheint ohne Übergang.

**When to Use**: jede angenommene Aktion, die am Ort sichtbar bleiben soll.
**When NOT to Use**: Käufe, die die Oberfläche wechseln (Investieren zeigt „Gekauft: …“ in der Liste, IZ1).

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
**When NOT to Use**: als Bedienelement; nichts über `daumen_oben` ist tippbar außer den vier Ansichts-Elementen.

### L2 Prognose-Zeile

**Category**: Datenanzeige
**Used In**: Brennpunkt, Linien-Panel, Grundsätze-Blatt, Nach dem Schiffskauf

**Description**: Zeile 2 jedes Kandidaten-Felds zeigt die Prognose als Wörter mit einem kurzen Messing-Muster davor.

**Specification**:
- Wörter in Knochenweiß: Richtung, Größe, Zeit („Plus · groß · lohnt ab morgen“); „ · vorläufig“ am Ende, nie eigene Zeile.
- Muster 24 × 4 dp: Plus 6/4, Minus 6/2/2/2, Messing; bei „kaum Wirkung“ kein Muster, der Platz bleibt.
- Die längste Wortform der Sprache bestimmt die Feldhöhe (K10).

**When to Use**: nur für Prognosen (Messing nur Prognose, Art Bible).
**When NOT to Use**: Ergebnisse (Nachweis, Kerbe); Beträge.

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

### L4 Fokus auf der Karte

**Category**: Overlay
**Used In**: Brennpunkt-Sheet; verwandt: Hafenauswahl, Linienfilter (Panels)

**Description**: Die Karte rückt den Ort eines offenen Sheets über dessen Oberkante und dämpft den Rest.

**Specification**:
- 17 meldet der Karte die Sheet-Oberkante; die Karte verschiebt sich (`auto_versatz`) und stellt den Ort frei.
- Endet, wenn der Stapel schließt (17 Regel 6); verschwindet der Brennpunkt, bleibt die Freistellung bis dahin.
- Reduzierte Bewegung: Schlussbild ohne Übergang.

**When to Use**: Sheets, die sich auf einen Ort beziehen.
**When NOT to Use**: Kontor, Spielstand und andere Sheets ohne Ort.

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

### L6 Leerzustand

**Category**: Datenanzeige
**Used In**: Brennpunktliste, Panels, Kontor

**Description**: Eine leere Liste zeigt eine Lesezeile mit dem Satz des Systems statt einer leeren Fläche.

**Specification**:
- Brennpunktliste: „Alles bearbeitet. Das Netz läuft.“; leere Angaben im Kopf als „–“.
- Keine Illustration, kein Knopf, der Arbeit erfindet.

**When to Use**: jede Liste, die leer sein kann.
**When NOT to Use**: Ladezustände (dann „Netz holt auf“, L3).

---

## Gaps & Patterns Needed

**Oberflächen ohne UX-Spec**, die neue Muster brauchen (Specs folgen, wenn die Systeme dran sind):

| Muster | Für | Quelle | Hinweis |
| ---- | ---- | ---- | ---- |
| Textkarte mit Hervorhebung (Ring, Abdeckung) | Einstieg Teil 1 und 2 | Einstieg UI Requirements | Text nennt das Element; „Überspringen“, „Weiter ›“ |
| Zeitraffer-Lauf, unterbrechbar | Zeitraffer, Rückkehr, Logbuch (16) | 16 Regeln 7 bis 9 | ein Tipp beendet; reduzierte Bewegung: kein Lauf |
| Rückkehr-Liste und Logbuch-Filter „Neu“/„Alle“ | 16 | 16 Regel 16 | prüfen, ob Filter = R5 Reiter |
| Nachweis-Folge nach dem Zeitraffer | Nachweis (11), Folge (17 Regel 18) | Nachweis UI | Reihenfolge Nachweis → Bogen → Brennpunkte |
| Infokarte ohne Knöpfe | Fremde Linie (KI-Reederei) | 17 Regel 8 | Sheet ohne Knopfzeile |
| Farbwahl-Tupfen | Gründungsblatt (18) | Identität Regel 5 | 7 Tupfen, 48 × 48 dp, genau einer gewählt |
| Ladebildschirm, Uhr-Rückfrage, Querformat-Hinweis | Einstieg, 17 Regel 23 | Einstieg, 17 | Vollbild-Zustände ohne Sheet |

**Widersprüche und Konsolidierung:**

- **E7 und 17 Regel 13.** 17 nennt „Text einfügen“ als einziges Sheet mit Tastatur; das Gründungsblatt (18) hat ein Namensfeld mit Tastatur. Nachzug in 17 Regel 13: „einzige Sheets mit Tastatur: Text einfügen und Gründungsblatt“.
- **Primärknopf in `investieren.md`.** Die Spec nennt „Kaufen“ „Petrol-Pille“, ihr Mockup zeigt Knochenweiß; es gilt E6 (Gegenfarbe der Fläche). Nachzug in `investieren.md`.
- **Eintragshöhe in `investieren.md` (PB1 A).** Linien-Einträge neben dem Schiffszahl-Feld („Nach dem Schiffskauf“) von 48 auf `zeile_h`. Nachzug in `investieren.md`.
- **Spielstand-GDD.** Dialoge werden Streifen und Sheets (B1, SP4); schon als Nachzug in `spielstand.md` geführt.

---

## Open Questions

| Nr. | Frage | Besitzer | Klären bis |
| ---- | ---- | ---- | ---- |
| PB-OQ-1 | Nachzüge aus PB1 A und den Widersprüchen oben in `investieren.md` und 17 Regel 13. Diese Bibliothek ändert keine GDD und keine Spec. | Nutzer, `ux-designer` | vor `/create-epics` |
| PB-OQ-2 | Muster der Lücken-Tabelle mit den UX-Specs für Einstieg, 16 und 18 festlegen. | `ux-designer` | mit den jeweiligen `/ux-design` |
| PB-OQ-3 | Schriftfamilie offen (HB-OQ-3); alle Maße hier gelten für die Platzhalterschrift. | `art-director` | vor dem ersten UI-Spike |
| PB-OQ-4 | Ein Godot-Theme mit diesen Mustern als Szenen (Sheet, Eintrag, Feld, Chips, Knopfzeile) vor dem ersten UI-Spike anlegen? | `ui-programmer` | vor dem ersten UI-Spike |
| PB-OQ-5 | Player Journey fehlt (`design/player-journey.md`); nach Vorlage anlegen. | `ux-designer` | vor `/ux-review` |
