# UX Spec: Hauptbildschirm

> **Status**: Approved (UX-Review 2026-12-09, Freigabe des Nutzers); alle Abschnitte vom Nutzer freigegeben 2026-12-06
> **Author**: Nutzer + Claude (`/ux-design`, `ux-designer`-Linse; Lean-Modus)
> **Last Updated**: 2026-12-24 (Belebte Karte und Eröffnungsfahrt: Information Hierarchy, States, Transitions, Accessibility, HB-11, neu HB-18, HB-19, HB-OQ-13 und HB-OQ-14, Zielkarte und Zielzeile; Entscheidung des Nutzers 2026-12-24, neuer Einstieg); zuvor 2026-12-22 (Zeitzeile oben, Variante A, Entscheidung des Nutzers 2026-12-22: Layout Zones, Component Inventory, Information Hierarchy, States, Data Requirements, Transitions, Accessibility, Localization, HB-11, neu HB-14 bis HB-17); zuvor 2026-12-10 (OQ-PJ-7 aus `design/player-journey.md`: Journey Phase(s) und Player Context auf die Journey-Map verwiesen und abgeglichen; HB-OQ-1 erledigt; neu HB-OQ-12); zuvor 2026-12-10 (Nachzug UX-Spec `einstieg.md`, Entscheidung des Nutzers 2026-12-10 (EI-UX-OQ-14): solange keine Welt angelegt oder geladen ist, bewirkt ein Tipp auf das Band nichts; ergänzt in Layout Zones, Interaction Map, HB-2, HB-5); zuvor 2026-12-09 (Nachzug `pille_b` in 17 erledigt; Kontrast Knochenweiß auf Petrol-Tief 11,64:1 in der Art Bible belegt); zuvor 2026-12-09 (UX-Review: Null-Regeln, Muster-IDs, UR1); davor 2026-12-08 (HB-OQ-2 und HB-OQ-6 erledigt; Schalter für reduzierte Bewegung nach BF3 B)
> **Journey Phase(s)**: jeder Besuch, Normalzustand zwischen den Eingriffen (`design/player-journey.md`, Phasen 1 „Erster Kontakt“ bis 5 „Gewohnheit“)
> **Platform Target**: Web-Export (Godot 4.7.2) für iPhone Safari, Tab und Home-Screen-App; nur Hochformat; nur Touch, ein Finger; keine Tastatur, kein Gamepad, keine Maus als Zielgerät
> **Template**: UX Spec
> **Quellen**: `design/gdd/entscheidungs-oberflaeche.md` (17), `design/gdd/karte-und-netzdarstellung.md` (15), `design/gdd/zeitraffer-rueckkehr-logbuch.md` (16), `design/gdd/einstieg.md` (19), `design/gdd/spielstand.md`, `design/art/art-bible.md` Abschnitte 1–4
> **Mockups**: `design/ux/mockups/hauptbildschirm-*.png`

Diese Spec deckt den Zustand Ruhe von 17 ab: Karte im Vollbild, Leiste unten, Hinweisband oben, Querformat-Hinweis, dazu die Schriftrollen für alle Oberflächen von 17 und die Schriftgröße der Hafennamen (17 OQ-6, Karte OQ-9). Sie ist die gemeinsame Spec für 17 und die Karte (UX Flag beider GDDs). Sheets, Panels und Blätter stehen in den Specs `brennpunkt`, `panels`, `kontor`, `investieren` und `spielstand`.

---

## Purpose & Player Need

Der Spieler kommt an und will wissen: **Läuft mein Netz, und wo muss ich eingreifen?** Der Hauptbildschirm beantwortet das in drei Sekunden (Art Bible, Prinzip 3). Die Leiste nennt die Zahl offener Brennpunkte, die Karte zeigt die Engpass-Marken. Von hier erreicht der Spieler jeden Eingriff mit einem Daumen: über die Pillen Brennpunkte, Kontor und Nah/Welt oder mit einem Tipp auf die Karte. Der Hauptbildschirm sendet selbst kein Kommando (17, Overview).

Ohne ihn hätte der Besuch keinen Anfang und kein Ende. Säule 4 (kurzer Besuch, volle Wirkung) braucht einen ruhigen Grundzustand, an dem man ablesen kann, dass nichts zu tun ist. Säule 2 (Tiefe in einfacher Hand) braucht einen festen Ort für den Einstieg in jeden Eingriff.

---

## Player Context on Arrival

- **Wann:** bei jedem Besuch, 3 bis 10 Minuten lang, oft unterwegs, mit einer Hand, im Hochformat (17, Overview).
- **Was davor war:** Der Spieler war weg. Lauf und Rückkehr (16) haben gezeigt, was geschah. Danach kam die Folge nach dem Zeitraffer (17 Regel 18): Nachweis-Folge, Abrechnungsbogen, Brennpunktliste, je nach Lage. Beim ersten Besuch kommt er aus dem Gründungsblatt (18) und aus Einstieg Teil 1 (19).
- **Stimmung:** ruhig und neugierig, nicht in Zeitnot. Die Simulation läuft weiter, aber nichts verlangt eine Antwort in Sekunden.
- **Freiwillig oder geschickt:** Das Spiel schickt den Spieler nur am Ende der Folge hierher. Sonst kommt er von selbst zurück, indem er ein Sheet schließt.

*Journey:* Der Hauptbildschirm in Ruhe ist wichtigste Oberfläche in Phase 1 „Erster Kontakt“ und Phase 5 „Gewohnheit“; die Ankunft ist beim ersten Besuch neugierig und vorsichtig skeptisch, in Phase 2 „Orientierung“ interessiert, aber noch ohne Aufgabe, und in Phase 5 kompetent und routiniert (`design/player-journey.md`, Phasen 1, 2 und 5; zum ersten Besuch siehe HB-OQ-12).

---

## Navigation Position

Der Hauptbildschirm ist die Wurzel. Er ist der Zustand Ruhe von 17 (17, States and Transitions). Alle anderen Oberflächen liegen als Ebene 1 oder Ebene 2 darüber, höchstens zwei Ebenen (17 Regel 5). Es gibt kein Hauptmenü.

Weg beim Start: Laden (19) → Lauf (16), falls nötig → Folge (17 Regel 18), falls nötig → **Hauptbildschirm**.

Mockup: `design/ux/mockups/hauptbildschirm-block1.png`.

---

## Entry & Exit Points

**Eingänge**

| Von | Auslöser | Der Spieler bringt mit |
| ---- | ---- | ---- |
| Start oder Besuch ohne Lauf | Abwesenheit unter `lauf_min_s` und kein neuer Eintrag (16, Edge Cases) | Übersicht; die Leiste ist sofort da |
| Folge nach dem Zeitraffer (17 Regel 18) | letzter Schritt geschlossen oder „Weiter“, nichts mehr offen; oder kein Schritt nötig | Übersicht, Zahl N in der Leiste |
| Ebene 1 oder 2 | Griff ziehen, Kartentreffer „leer“, Systemgeste Zurück in Ebene 1 (17 Regel 6, Edge Cases) | Ausschnitt bleibt, wie er war (Nah oder Welt) |
| Einstieg (19) | Schritt endet | Zustand Ruhe |
| Querformat | Gerät wieder im Hochformat (17 Regel 23) | vorheriger Zustand |

**Ausgänge**

| Nach | Auslöser | Hinweis |
| ---- | ---- | ---- |
| Brennpunktliste (Ebene 1) | Pille „N Brennpunkte“ beziehungsweise „Brennpunkte“ | auch bei N = 0; die Liste zeigt dann „Alles bearbeitet. Das Netz läuft.“ |
| Kontor (Ebene 1) | Pille „Kontor“ | – |
| bleibt auf dem Hauptbildschirm | Pille „Nah“ beziehungsweise „Welt“ | nur Ruf an die Karte, Wechsel in 250 ms (Karte Regel 5) |
| Sheet (Ebene 1) | Kartentreffer Brennpunkt, Hafen, eigene Linie, fremde Linie (17 Regel 17) | Leiste wird verdeckt |
| Menü Spielstand (Ebene 1) | Tipp auf das Hinweisband (17 Regel 21) | gilt für jedes Band (Entscheidung W1) |
| Lauf (16) | neuer Besuch, etwa App aus dem Hintergrund | Leiste blendet in 150 ms aus |
| Zustand Einstieg (19) | ein Schritt steht | keine Eingabe an 17 |

Kein Ausgang ist unumkehrbar. Der Hauptbildschirm sendet kein Kommando.

---

## Layout Specification

Mockups: `design/ux/mockups/hauptbildschirm-block2-optionen.png` (Optionen D1, D2, W3), `design/ux/mockups/hauptbildschirm-block2.png` (Entwurf). Die Schrift im Mockup ist Liberation Sans (Arial-Maße) als Platzhalter. Die Schriftfamilie ist offen, weil Art Bible Abschnitt 7 fehlt (Open Questions).

Entscheidungen des Nutzers (2026-12-06): **D1** Die Leiste hat ein eigenes Band (Option A). **D2** Es gelten die Schriftrollen „Lesbar“ (Option B). **W3** Steht ein Hinweisband, ist der gesperrte Rand oben 44 dp statt 24 dp.

### ASCII Wireframe

Referenz 390 × 844 dp, Safari-Tab mit Hinweisband, 3 offene Brennpunkte, Übersicht.

```text
y=0    ┌──────────────────────────────────────┐
       │ 9:41                          ●●● ▮  │  Safe Area oben (47)
y=47   │ ╭──────────────────────────────────╮ │
       │ │ (!) Probe im Browser · …       › │ │  Hinweisband 32 dp, Treffer bis y=91
y=79   │ ╰──────────────────────────────────╯ │
y=91   │┊ - - - - - - - - - - - - - - - - - -┊│  kf_oben (mit Band); ohne Band y=71
       │┊          ◎ Hamburg                 ┊│
       │┊      ◆   ◎ Rotterdam               ┊│  ◆ Engpass-Marke (Karte)
       │┊  ◎ New York          Schanghai ◎   ┊│
       │┊                                   ┊│  Kartenfläche: Tipp;
       │┊        ◎ Dakar             ◆      ┊│  Ziehen nur in der Nahsicht
       │┊                        Singapur ◎ ┊│
       │┊     ◎ Santos   ◆ ◎ Durban          ┊│  ┊ = gesperrte Ränder 20 dp
       │┊  ◎ Buenos Aires        Perth ●     ┊│
y=738  ├──────────────────────────────────────┤  Leistenband Petrol-Tief, Kante 1 dp
       │ ╭───────────╮ ╭──────────╮ ╭────────╮│
       │ │3 Brennpkte│ │  Kontor  │ │  Nah   ││  drei Pillen, je 114 × 44 dp
       │ ╰───────────╯ ╰──────────╯ ╰────────╯│  (links gefüllt, da N > 0)
y=810  │              ────────                │  Safe Area unten (34)
y=844  └──────────────────────────────────────┘
```

### Layout Zones

| Zone | Maß auf der Referenz | Besitzer | Geste | Quelle |
| ---- | ---- | ---- | ---- | ---- |
| Safe Area oben | 0 bis `safe_o` (47) | Gerät | keine | Karte, UI Requirements |
| Hinweisband | sichtbar `safe_o` bis `safe_o` + 32 (47–79), Treffer bis `safe_o` + 44 (91); seitlich `rand_ui` 16 | 17 | Tipp öffnet Menü Spielstand; ohne Welt keine Wirkung (`einstieg.md`, Entscheidung des Nutzers 2026-12-10 (EI-UX-OQ-14)) | 17 Regel 21 |
| Zeitzeile | 0 bis `safe_o` + `rand_oben` (0–71) über die ganze Breite; der Text steht in den 24 dp unter der Safe Area, seitlich `rand_ui` 16 | 17 | keine | 17 Regel 26 |
| Rand oben | `rand_oben` 24 dp unter der Safe Area; **steht ein Band, 44 dp** (W3) | Karte | keine | Karte Regel 14; W3 |
| Ränder seitlich | je `rand_seite` 20 dp | Karte | keine | Karte Regel 14 |
| Kartenfläche | `kf_oben` (71, mit Band 91) bis `H − leiste_gesamt` (738) | Karte | Tipp; Ziehen nur in der Nahsicht | Karte Regel 3 |
| Leiste | `H − leiste_gesamt` bis H: 72 + `safe_u` = 106 dp (738–844) | 17 | Tipp auf Pillen | 17 Formel `leiste_gesamt` |
| Daumenbereich | ab `daumen_oben` 555,7 abwärts; gilt für Sheets, nicht für die Ruhe | 17 | – | 17 Formel `daumen_oben` |

Werte auf den anderen Fixtures: iPhone SE 375 × 667 (20/0): Leiste 72 dp, `kf_oben` 44 (mit Band 64); 320 × 568 (20/0): Leiste 72 dp, Pillen 90,7 dp. Alle Maße sind Startwerte der GDDs und ändern sich nur dort.

**Folge von W3 für andere Formeln.** `kf_oben` steigt bei stehendem Band um 20 dp. Daran hängen die Untergrenze von `sheet_oben` (`kf_oben + karte_rest`) und `bogen_oben` (`kf_oben + einsatz_h`) in 17 sowie `massstab_ue` der Karte. Die GDDs sind nachgezogen (HB-OQ-6). Kommt ein Band hinzu oder fällt es weg, rechnen Karte und 17 mit dem neuen `kf_oben`. Die Karte wechselt dabei ohne Übergang auf den neuen Maßstab, so wie bei einer Änderung des Bildmaßes (Karte OQ-10, Entscheidung des Nutzers 2026-12-08).

### Component Inventory

| Element | Zone | Form | Inhalt | Bedienbar | Muster |
| ---- | ---- | ---- | ---- | ---- | ---- |
| Hinweisband | oben | Pille 32 dp hoch, Breite B − 2 · `rand_ui`, Radius 16, Petrol-Hoch `#184C58`, Kante 1 dp Küstenlinie `#648084`, Umriss-Icon „Hinweis“ 16 dp, Pfeil „›“ rechts | Text des Spielstands in Rolle Band; einzeilig, am Ende mit „…“ gekürzt, der volle Text steht im Menü Spielstand | ja, 44 dp Trefferhöhe | R4 Hinweisband |
| Zeitzeile | oben, nur ohne Band | Deckende Fläche Petrol-Tief `#082C38`, unten eine Kante 1 dp in Petrol-Hoch, wie das Leistenband. Sie deckt Land und Küstenlinie, die in Safe Area und Rand ragen | links Wochentag und Uhrzeit in Ortszeit („Di 22:14“), rechts das nächste Ereignis der eigenen Flotte (Texte unter der Tabelle) | nein | – |
| Leistenband | unten | Fläche Petrol-Tief `#082C38`, oben eine Kante 1 dp in Petrol-Hoch, Höhe `leiste_gesamt` | – | nein; Tipps zwischen den Pillen bleiben ohne Wirkung | R3 Leiste |
| Pille Brennpunkte | Leiste links | 44 dp hoch, Breite `pille_b`, Radius 22. Bei N > 0 Knochenweiß-Fläche mit Petrol-Text, bei N = 0 Umriss 1,5 dp Knochen-Zwei mit Knochenweiß-Text | „1 Brennpunkt“, „N Brennpunkte“, bei N = 0 „Brennpunkte“ (eigener Schlüssel `eo_leiste_brennpunkte`, Einzahl und Mehrzahl) | ja | R3 Leiste (Pille gefüllt oder Umriss) |
| Pille Kontor | Leiste Mitte | Umriss wie oben | „Kontor“ (`eo_leiste_kontor`) | ja | R3 Leiste |
| Pille Nah/Welt | Leiste rechts | Umriss wie oben | „Nah“ in der Übersicht, „Welt“ in der Nahsicht (`eo_leiste_nah`, `eo_leiste_welt`) | ja | R3 Leiste |
| Karte | Vollbild unter allem | GDD 15 | GDD 15 | ja (Treffer an 17) | – |
| Querformat-Hinweis | Vollbild über allem | Petrol-Grund, Text mittig in Rolle Titel, Knochenweiß | „Ocean Trade Dominion läuft im Hochformat. Bitte das Gerät drehen.“ (`eo_querformat`) | nein | – |

**Texte der Zeitzeile** (17 Regel 26). Rechts steht das früheste Ereignis, Abfahrt oder Ankunft:

| Zeit bis zum Ereignis | Abfahrt | Ankunft |
| ---- | ---- | ---- |
| dieselbe Minute | „Küstenfrachter legt jetzt ab“ | „Küstenfrachter jetzt in Rotterdam“ |
| unter 60 Minuten | „Küstenfrachter legt in 12 min ab“ | „Küstenfrachter in 12 min in Rotterdam“ |
| heute | „Küstenfrachter legt um 23:40 ab“ | „Küstenfrachter in Rotterdam um 23:40“ |
| anderer Tag | „Küstenfrachter legt Mi 22:26 ab“ | „Küstenfrachter in Rotterdam Mi 00:56“ |

Passt der Text nicht neben die Uhrzeit, entfällt die Schiffsklasse („Abfahrt Mi 22:26“, „Rotterdam Mi 00:56“). Reicht auch das nicht, wird nur der Hafenname mit „…“ gekürzt; die Zeit steht immer ganz da. Ohne kommendes Ereignis steht nur die Uhrzeit.

Die Leiste zeigt nie mehr als diese drei Pillen. Die Pillen sind gleich breit, außer im Edge Case von 17 (Text passt nicht in `pille_b`): Dann bekommt die Brennpunkte-Pille die Breite ihres Texts plus 2 · 12 dp Innenrand, und Kontor und Nah/Welt teilen sich den Rest, jede mindestens 44 dp. Im Mockup braucht „3 Brennpunkte“ in 13 dp 109 dp. Das passt auf der Referenz in 114 dp, auf 320 dp nicht (90,7). Die Messung hängt von der noch offenen Schriftfamilie ab.

**Schriftrollen** (gelten für alle Oberflächen von 17 und für die Karte; beantwortet 17 OQ-6 für das MVP und Karte OQ-9)

| Rolle | Größe | Schnitt und Farbe | Verwendung |
| ---- | ---- | ---- | ---- |
| Titel | 17 dp | halbfett, Knochenweiß | Titelzeile jedes Sheets, Panels und Blatts; Querformat-Hinweis |
| Feld | 15 dp | normal, Knochenweiß; Primärknopf halbfett in Petrol | Maßnahmen-Felder, Listeneinträge, Knöpfe |
| Nebentext | 13 dp | normal, Knochen-Zwei | Beleg, Lesezeilen, Prognose-Zeile, Gründe gesperrter Felder |
| Pille | 13 dp | normal; Farbe nach Zustand der Pille | Leiste, alle drei Pillen gleich |
| Band | 13 dp | normal, Knochenweiß | Hinweisband |
| Zeitzeile | 13 dp | Uhrzeit halbfett, Knochenweiß; Ereignis normal, Knochen-Zwei | Zeitzeile |
| Hafenname | 12 dp | normal, Knochen-Zwei | Karte: Hafennamen und Ziffern der Ringstapel |

Es gibt keine Schrift unter 12 dp. Die Zeilenhöhe ist 1,3 × Schriftgröße. Die Schrift schrumpft nie, auch nicht in der Übersicht der Karte (Karte Regel 6). Lange Texte brechen um. Nur das Hinweisband kürzt, weil es einzeilig bleiben muss. Die Textkarte von Einstieg (19, 15 sp) entspricht der Rolle Feld. Diese Werte gehören als Daten in die Theme-Datei, nicht in den Code.

### Information Hierarchy

1. **Ist etwas zu tun?** Engpass-Marken auf der Karte und die Zahl in der Brennpunkte-Pille. Die Pille ist nur bei N > 0 gefüllt; sie ist dann die einzige helle Fläche der Leiste.
2. **Läuft es?** Das eigene Netz (Routen, Taktringe) und die fahrenden Rümpfe (Art Bible, Hero-Formen Rang 2 und 3).
3. **Ist der Spielstand sicher?** Das Hinweisband, nur wenn Spielstand eins meldet.
4. **Was kann ich als Nächstes tun?** Zielkarte oder Zielzeile von 19, solange ein Ziel offen ist (`einstieg.md`, Regel 16) (Entscheidung des Nutzers 2026-12-24, neuer Einstieg).
5. **Wie spät ist es, und was kommt als Nächstes?** Die Zeitzeile, leise und ohne eigene Bewegung.
6. **Werkzeuge:** Kontor und Nah/Welt als Umriss-Pillen.
7. **Orientierung:** Hafennamen, fremde Linien, Küste.
8. **Leben:** die Belebung der Karte (Wellen, Brandung, Wolken, Möwen, Fischerboote, Leuchtfeuer; in der Nahsicht Kran und Container). Sie sagt nichts aus und liegt unter allem anderen (Karte Regeln 17 bis 20). Am eigenen Netz kommen schaukelnde Rümpfe, Laufstriche auf der Linie und ein Ring bei Ankunft und Ablegen dazu (Karte Regel 23).

Ist nichts zu tun, gibt es kein Zeichen, das etwas verlangt; nur Rümpfe und die leise Belebung bewegen sich (Art Bible, Prinzip 3) (Entscheidung des Nutzers 2026-12-24, neuer Einstieg).

---

## States & Variants

Mockup: `design/ux/mockups/hauptbildschirm-block3.png` (Stand 2026-12-09: mit Druckzustand des Bands und der Pille bei fehlender Lesesicht, UR1).

| Zustand / Variante | Auslöser | Was sich ändert |
| ---- | ---- | ---- |
| Ruhe, N > 0 (Standard) | gemeldete Brennpunkte ohne gesetzte Maßnahme | Pille links gefüllt, „1 Brennpunkt“ oder „N Brennpunkte“ |
| Ruhe, N = 0 (leer) | keine offenen Brennpunkte | alle drei Pillen als Umriss, links „Brennpunkte“; die Karte zeigt keine Marke. Ein Tipp öffnet trotzdem die Liste mit „Alles bearbeitet. Das Netz läuft.“ |
| Nahsicht | Tipp auf „Nah“ | rechte Pille zeigt „Welt“; Ziehen auf der Karte ist möglich |
| Hinweisband | Spielstand meldet ein Band | ein Band oben nach Vorrang (W1); `rand_oben` 44 dp (W3). Wechselt der Vorrang, tauscht der Text ohne Bewegung |
| Zeitzeile | kein Band | Die Zeile steht. Mit Band entfällt sie, weil das Band denselben Platz braucht (Entscheidung des Nutzers 2026-12-22). Ebenso entfällt sie im Lauf (der Logstreifen zeigt die Zeit), unter der Sperre des Spielstands und ohne geladene Welt. Über einem offenen Sheet bleibt sie stehen; im Einstieg liegt sie unter dessen Abdeckung |
| Sheet offen (Ebene 1 oder 2) | Pille, Band oder Kartentreffer | die Leiste ist vom Sheet verdeckt (17 Regel 2); das Band bleibt sichtbar (17 Edge Cases). Gestaltung in den Specs der Sheets |
| Lauf (16) | neuer Besuch mit Lauf | Leiste aus; Karte in Petrol-Tief ohne Namen; 17 nimmt keine Eingabe an |
| Folge | Ende der Rückkehr (17 Regel 18) | Nachweis-Folge auf der freien Karte mit Leiste, dann öffnen Bogen und Liste als Ebene 1 von selbst |
| Einstieg: Hervorheben | ein Schritt von 19 steht | Abdeckung 82 % über der Karte (19); das gerufene Element trägt einen geschlossenen Knochenweiß-Umriss 2 dp im Radius des Elements (19, Visual/Audio; Abstand zum Element im Mockup 4 dp, Wert von 19 offen); die Textkarte steht über der Leiste. Tipps auf Leiste und Band bleiben ohne Wirkung (17, Zustand Einstieg) |
| Eröffnungsfahrt (19) | einmal nach der Gründung | Karte nah auf Start- und Zielhafen, Startschiff gerafft, Belebung an; die Textkarte von 19 steht unten mit „Überspringen“; Leiste und Karte nehmen keine Eingabe an (Karte Regel 21; Ablauf in `einstieg.md`) (Entscheidung des Nutzers 2026-12-24, neuer Einstieg). In E1 bis E4 steht die Kopfzeile der Eröffnung am Ort der Zeitzeile, mit Hinweisband direkt darunter; die Zeitzeile fehlt so lange (`einstieg.md`, Layout Zones). Zu Beginn (E1) steht noch die Übersicht |
| Zielkarte und Zielzeile (19) | Ruhe, solange ein Ziel offen ist | Unterkante 8 dp über der Leiste (730 / 587 / 488), Breite B − 32; die Zielzeile ist 44 dp hoch. Karte und Leiste daneben nehmen Eingaben an, die Belebung läuft weiter. In der Nahsicht ist die Zielzeile ausgeblendet, Kartenfläche und Platzwahl bleiben unverändert (HB-OQ-14). Unter jedem Sheet, im Lauf und in der Rückkehr fehlen beide (`einstieg.md`, Regel 16) (Entscheidung des Nutzers 2026-12-24, neuer Einstieg) |
| Querformat | Gerät quer | Petrol-Grund über allem, Hinweis in Rolle Titel; keine Eingabe; Stapel, Wahl und Simulation bleiben (17 Regel 23) |
| Kleines Bild (320 dp) | Bildbreite unter 380 dp und Text passt nicht | Brennpunkte-Pille so breit wie ihr Text plus 24 dp, die beiden anderen teilen den Rest (17 Edge Cases) |

**Nicht sichtbar auf diesem Bildschirm:** Der Zustand „Kern nicht Live“ und „Senden“ betreffen nur die Primärknöpfe in Sheets (17 Regeln 11, 12). Die Leiste bleibt in beiden bedienbar, Ansehen ist immer möglich (Säule 4). Ein Ladezustand gehört Einstieg (Ladebildschirm). Einen Fehlerzustand hat der Hauptbildschirm nicht; Meldungen des Spielstands erscheinen als Band.

---

## Interaction Map

Eingabe: nur Touch, ein Finger (Karte Regel 14: nur der erste Finger zählt). Kein Gamepad, keine Tastatur, keine Maus als Zielgerät.

| Element | Geste | Sofortige Rückmeldung | Ergebnis |
| ---- | ---- | ---- | ---- |
| Pille Brennpunkte | Tipp | Druckzustand: Fläche Knochen-Zwei, solange der Finger liegt (17, Game Feel) | Brennpunktliste öffnet als Ebene 1 in 200 ms und deckt die Leiste (Spec `brennpunkt`) |
| Pille Kontor | Tipp | Druckzustand | Kontor öffnet als Ebene 1 (Spec `kontor`) |
| Pille Nah/Welt | Tipp | Druckzustand; der Text wechselt beim Loslassen auf das Ziel des nächsten Tipps | Ruf „Nah“ oder „Welt“ an die Karte, Wechsel in 250 ms (Karte Regel 5) |
| Hinweisband | Tipp in der 44-dp-Trefferfläche | Druckzustand: Fläche Petrol-Grund `#0C3440` mit Kante 2 dp Knochen-Zwei (Knochenweiß auf Küstenlinie hätte nur 3,35:1; geändert nach der Kontrastprüfung in Block 4); ohne Welt keiner (`einstieg.md`, Entscheidung des Nutzers 2026-12-10 (EI-UX-OQ-14)) | Menü Spielstand als Ebene 1 (Spec `spielstand`); solange keine Welt angelegt oder geladen ist, nichts (`einstieg.md`, Entscheidung des Nutzers 2026-12-10 (EI-UX-OQ-14)) |
| Karte | Tipp | keine eigene; die Antwort ist Abdeckung oder Sheet (Karte, Game Feel) | Treffer nach 17 Regel 17; „leer“ ohne Sheet tut nichts |
| Karte | Ziehen (nur Nahsicht) | Karte folgt 1:1 | Ausschnitt verschiebt sich, ohne Schwung |
| Leistenband, gesperrte Ränder | jede | keine | nichts |
| Systemgeste Zurück | Wischen vom Rand | keine | in Ruhe nichts; die App wird nie verlassen (17 Edge Cases; Technik: 17 OQ-2) |

- Loslassen außerhalb des Elements ist kein Tipp.
- Doppeltipp, Langdruck und Pinch haben keine Wirkung. Browser-Zoom ist gesperrt (Karte, UI Requirements).
- Ein Tipp während eines Übergangs setzt den Übergang ans Ende und gilt im Endzustand (17, Game Feel).
- Im Lauf, im Querformat und bei stehendem Einstieg-Schritt nimmt 17 keine Eingabe an.
- In der Nachweis-Folge (17 Regel 18) zeigt ein Tipp auf die Karte das Schlussbild und kürzt die Wartezeit ab; ein Kartentreffer beendet die Folge und wirkt wie in Ruhe (17 Edge Cases). Was ein Pillen-Tipp in dieser Zeit tut, regeln weder 17 noch diese Spec (HB-OQ-11).
- Kein Ton, keine Haptik im MVP (17, Audio).

Ziele der Navigation: `design/ux/brennpunkt.md`, `design/ux/kontor.md`, `design/ux/spielstand.md`.

---

## Data Requirements

| Daten | Quelle | Lesen/Schreiben | Aktualisierung | Fehlt oder ungültig | Hinweis |
| ---- | ---- | ---- | ---- | ---- | ---- |
| Zahl N der gemeldeten Brennpunkte ohne gesetzte Maßnahme | Brennpunkte und Maßnahmen (9), Lesesicht über `LesesichtPort` | lesen | je Snapshot | Die Pille hält den letzten gültigen Wert von N, bis ein neuer Snapshot gültig ist. Erst nach einem Neuladen ohne gültigen Wert zeigt sie den Umriss „Brennpunkte“ (Entscheidung des Nutzers UR1, 2026-12-09) | Die Zahl wechselt ohne Bewegung (Transitions) |
| Spielzeit, eigene Schiffe mit voraussichtlicher Abfahrt und Ankunft | Kern (Snapshot), Schiffe und Reisen, Lesesicht | lesen | beim Erscheinen der Zeile, danach je Spielminute | Ohne Lesesicht steht nur die Uhrzeit | Anzeige in Ortszeit; umgerechnet wird nur in `Ortszeit` |
| Ausschnitt-Zustand (Übersicht oder Nahsicht) | Karte (15), Meldung an 17 | lesen | bei jeder Meldung der Karte | Es gilt die Übersicht, der Grundzustand jedes Besuchs (Karte Regel 4); die Pille zeigt „Nah“ | bestimmt „Nah“ oder „Welt“ |
| anstehende Meldung für das Band, mit Vorrang | Spielstand, Lesesicht der Meldungen | lesen | bei jeder Meldung des Spielstands | Kein Band ohne Meldung. Fehlt die Lesesicht oder ist sie ungültig, entfällt das Band, wie jede Zeile ohne Lesesicht (17 Edge Cases). Das blendet auch „Speichern nicht möglich“ und „Nicht gesichert“ aus; das Menü Spielstand zeigt den Grund weiter (`spielstand.md`) | Text und Auslöser gehören dem Spielstand; der Vorrang steht hier (W1) |
| Lauf, Rückkehr, Ende der Rückkehr | Zeitraffer, Rückkehr, Logbuch (16) | lesen (Meldung) | bei jeder Meldung von 16 | Der Lauf beginnt mit „Öffnen“ des Kerns (16 Regel 1); 16 meldet „Ende der Rückkehr“ genau einmal und spätestens nach 100 ms (16 AC-20), sonst bliebe die Leiste aus | blendet die Leiste aus und ein |
| stehender Einstieg-Schritt, Ruf „Hervorheben“ | Einstieg (19) | lesen (Ruf) | bei jedem Ruf von 19 | Ohne Ruf steht kein Schritt; der Zustand ist Ruhe ohne Sperre | sperrt die Eingabe |
| Ausrichtung, Bildmaß, Safe Area | Host (Web-Export) | lesen | bei jeder Änderung von Ausrichtung oder Bildmaß | offen: Safe-Area-Maße im Web (17 OQ-1, HB-OQ-5) | Bei neuem Bildmaß wechselt die Karte ohne Übergang auf den neuen Maßstab |

Der Hauptbildschirm schreibt nichts und sendet kein Kommando. Er braucht keinen eigenen Zustand außer „Nah/Welt“, und den meldet die Karte.

---

## Events Fired

| Aktion des Spielers | Signal | Daten |
| ---- | ---- | ---- |
| Tipp auf Pille Brennpunkte, Pille Kontor oder Band | „Sheet geöffnet“ (17, Audio; für System 26, Alpha) | welche Oberfläche |
| Tipp auf Nah/Welt | Ruf an die Karte; kein Signal | Ziel Nah oder Welt |
| Tipp auf die Karte | Treffer der Karte an 17 (Karte Regel 15) | Art, Kennung, Bildpunkt |
| alles andere | keins | – |

Keine Analytik im MVP. Die Test-Messung zählt Besuche und Eingriffe, keine Tipps (Test-Messung, Overview). Keine Aktion dieses Bildschirms ändert gespeicherten Zustand.

---

## Transitions & Animations

| Übergang | Dauer und Kurve | Reduzierte Bewegung |
| ---- | ---- | ---- |
| Leiste aus und ein (Lauf) | 150 ms, ease-out (17, Visual/Audio) | sofort |
| Sheet öffnet und deckt die Leiste | 200 ms von unten, ease-out | sofort |
| Sheet schließt, Leiste wieder frei | 150 ms | sofort |
| Nah ↔ Welt | 250 ms, ease-in-out (Karte) | sofort |
| Band erscheint, wechselt, geht | ohne Bewegung (Spielstand, Visual/Audio) | – |
| Zahl N ändert sich | ohne Bewegung | – |
| Zeitzeile: Text wechselt, Zeile kommt oder geht | ohne Bewegung, höchstens ein Textwechsel je Spielminute | – |
| Hervorhebung von 19 | 150 ms Einblenden (Einstieg, Bewegung) | sofort |
| Querformat-Hinweis | sofort | – |
| Belebung der Karte | dauerhaft in Ruhe, langsam und weich; steht still unter Sheet, Fokus, Einstieg und Folge; im Fokus und Einstieg blendet sie in 200 ms auf 30 % (Karte Regel 17) | steht still; Möwen, Lichtkegel, Kielwasser, Laufstriche und Hafenring entfallen, Rümpfe stehen gerade |
| Kamerafahrt der Eröffnungsfahrt | 800 ms, ease-in-out (Karte Regel 21) | entfällt |

Alle Kurven sind ease-out oder ease-in-out, nie federnd (17, Game Feel). Kein Bedienelement und kein Zeichen pulsiert oder glüht, und es gibt keinen Spinner. In Ruhe bewegen sich nur fahrende Rümpfe und die Belebung der Karte; Leiste, Band, Zeitzeile, Zielkarte und Zielzeile bewegen sich nie von selbst (Art Bible, Prinzip 3) (Entscheidung des Nutzers 2026-12-24, neuer Einstieg).

---

## Input Method Completeness Checklist

Mockup: `design/ux/mockups/hauptbildschirm-block4.png` (Stand 2026-12-09: offene und erledigte OQs wie unten). Unterstützt ist nur Touch. Tastatur, Gamepad und Maus sind keine Zielgeräte; ihre Blöcke entfallen.

**Touch**

- [x] Jedes bedienbare Element ist mit einem Finger erreichbar (Interaction Map).
- [x] Jedes Ziel misst mindestens 44 × 44 dp: Pillen 114 × 44 (auf 320 dp mindestens 44 breit), Band 44 dp Trefferhöhe, Kartenziele `r_hafen`/`r_linie` 22 dp (Karte).
- [x] Der Druckzustand ist sichtbar, solange der Finger liegt.
- [x] Loslassen außerhalb des Elements ist kein Tipp.
- [x] Nur der erste Finger zählt; Pinch, Doppeltipp und Langdruck sind wirkungslos.
- [x] Ein stehender Einstieg-Schritt sperrt die Eingabe an 17; der Querformat-Hinweis liegt über allem.
- [ ] Systemgeste Zurück: Das Verhalten steht fest (in Ruhe ohne Wirkung), die Technik im Web-Export nicht (17 OQ-2, ADR). Siehe Open Questions.

---

## Accessibility

Festgelegt ist die Stufe Standard mit Touch-Zuschnitt (`design/accessibility-requirements.md`, BF1, Entscheidung des Nutzers 2026-12-08). Dazu gelten die Vorgaben der GDDs (17, UI Requirements).

| Punkt | Umsetzung hier | Prüfung |
| ---- | ---- | ---- |
| Trefferflächen | mindestens 44 × 44 dp | Mockup Trefferflächen |
| Textkontrast ≥ 4,5:1 | Knochenweiß auf Petrol-Tief 11,64:1; Knochen-Zwei-Umriss auf Petrol-Tief 8,14:1; Petrol auf Knochenweiß 10,51:1; Zeitzeile auf Petrol-Tief: Uhrzeit in Knochenweiß 11,64:1, Ereignis in Knochen-Zwei 8,14:1; Petrol auf Knochen-Zwei (Druck) 7,35:1; Knochenweiß auf Petrol-Hoch (Band) 7,51:1; Band gedrückt Knochenweiß auf Petrol-Grund 10,51:1; Hafenname Knochen-Zwei auf Petrol-Grund 7,35:1, über Land 5,25:1, unter Wolken und Brandung gegen seine Kontur mindestens 6,54:1 (Karte Regel 24) | per Skript nach WCAG gerechnet, 2026-12-06; Knochenweiß auf Petrol-Tief nachgerechnet und in der Art Bible (UI-Palette) ergänzt, 2026-12-09 |
| Korrektur | Der Druckzustand des Bands war in Block 3 Küstenlinie mit Knochenweiß (3,35:1, zu wenig) und ist jetzt Petrol-Grund mit Kante 2 dp Knochen-Zwei | – |
| Mindestschrift | 12 dp (Hafenname); Bedientexte 13 dp und mehr (Schriftrollen) | – |
| Zustand nie nur über Farbe | N > 0 ist eine gefüllte Fläche, N = 0 ein Umriss; Nah/Welt ändert den Text; das Band trägt Icon und Text; die Hervorhebung ist ein Umriss | Graustufen-Probe im Mockup |
| Reduzierte Bewegung | alle Übergänge springen in den Endzustand (Transitions); die Belebung der Karte steht still | Schalter Kontor → „Darstellung“: System (Vorgabe, folgt der Systemeinstellung) / An / Aus (BF3 B) |
| Leiste gegen Karte | Petrol-Tief gegen Petrol-Grund hat nur 1,11:1; die Fläche trägt keine Bedeutung, die Kante in Petrol-Hoch trennt. Im Freien am Gerät prüfen | Gerätetest |
| Screenreader | im MVP nicht vorgesehen (17 OQ-3, Karte OQ-8) | bis Alpha |
| Systemschrift | Textgröße nach 17 Regel 25 (Entscheidung des Nutzers 2026-12-14): Systemgröße, wenn lesbar, sonst Feld „Textgröße“ im Darstellung-Sheet (`kontor.md`), Stufen bis 200 %; ersetzt die frühere Festlegung „feste Größen, 130 % als Reserve“ (W2). Leiste und Zeitzeile sind davon ausgenommen (Zeitzeile: der Rand oben misst fest 24 dp; Leiste: Pille „3 Brennpunkte“; `design/accessibility-requirements.md`), ebenso die Schriften auf der Karte (Hafennamen, Zahlen; Entscheidung des Nutzers 2026-12-23). Überlänge in der Leiste fängt der Edge Case `pille_b` auf | ADR; Testplan „Leiste ausgenommen“ |

---

## Localization Considerations

- **Quelltext Deutsch.** Eine zweite Sprache (System 25) hat noch kein GDD. Alle Texte laufen über Sprachschlüssel; eigene Schlüssel tragen das Präfix `eo_` (17, UI Requirements).
- **Layout-kritisch, HOHE PRIORITÄT:** die Pille Brennpunkte. Sie muss einzeilig bleiben. „3 Brennpunkte“ braucht im Mockup 109 dp von 114 dp. Schon wenige Zeichen mehr lösen den Edge Case aus: Die Pille wächst, Kontor und Nah/Welt teilen den Rest, je mindestens 44 dp. Bei +40 % Text (etwa 153 dp) bleiben für die beiden anderen je 94,5 dp auf der Referenz und je 59,5 dp auf 320 dp. Das reicht nur, wenn deren Texte kurz bleiben. Für eine Sprache mit langem Wort braucht die Pille ein kürzeres Wort, keine kleinere Schrift.
- **Kontor, Nah, Welt:** kurz, einzeilig, sonst wie oben.
- **Hinweisband:** einzeilig; zu langer Text endet mit „…“, der volle Text steht im Menü Spielstand.
- **Zeitzeile:** einzeilig; sie kürzt in der Reihenfolge aus „Texte der Zeitzeile“.
- **Querformat-Hinweis:** bricht um, mittig, beliebig lang.
- **Längengrenzen** (Richtwerte bis zur Schriftfamilie, HB-OQ-3). Maßgeblich ist die Breite in dp, nicht die Zahl der Zeichen.

| Schlüssel | Grenze in dp (Rolle, 13 dp) | Richtzahl |
| ---- | ---- | ---- |
| `eo_leiste_brennpunkte` (Einzahl, Mehrzahl, ohne Zahl) | `pille_b` − 2 · 12 dp Innenrand: 90 dp auf der Referenz, 66,7 dp auf 320 dp; darüber greift der Edge Case `pille_b`. Die 109 dp des Mockups für „3 Brennpunkte“ sind die Pillenbreite samt Innenrand | etwa 13 Zeichen samt Ziffer auf der Referenz („3 Brennpunkte“ passt mit 85 dp), etwa 10 auf 320 dp |
| `eo_leiste_kontor`, `eo_leiste_nah`, `eo_leiste_welt` | wie oben, `pille_b` − 24 dp; wächst die Brennpunkte-Pille, nur ihr Anteil am Rest minus 24 dp | etwa 12 Zeichen, besser deutlich weniger |
| Bandtext (Rolle Band) | B − 2 · `rand_ui` minus Icon, Pfeil und Innenränder | einzeilig; was nicht passt, endet mit „…“ |
| `eo_querformat` (Rolle Titel) | keine; bricht um | – |
- **Zahlen:** N ist höchstens `brennpunkt_max` 3, immer eine Ziffer. Der Schlüssel `eo_leiste_brennpunkte` braucht Einzahl und Mehrzahl.
- **Hafennamen** gehören den Weltdaten; ihr Umbruch folgt der Platzwahl der Karte (Art Bible, Beschriftung und Freiraum).

---

## Acceptance Criteria

Fixtures wie in 17 (`EO_REF`, `EO_SE`, `EO_KLEIN`, `FAKE_KARTE`, `FAKE_LS`, `FAKE_16`, `FAKE_19`). UI-Prüfungen laufen mit Playwright im Web-Build; Belege kommen nach `production/qa/evidence/`.

- [ ] **HB-1 (Antwortzeit)** Nach einem Tipp auf eine Pille erscheint der Druckzustand im nächsten Bild (höchstens 16 ms bei 60 Bildern/s). Das Sheet beginnt höchstens 33 ms nach Finger hoch zu öffnen (wie 17 AC-40).
- [ ] **HB-2 (Navigation)** Ein Tipp auf „N Brennpunkte“ öffnet die Brennpunktliste, auf „Kontor“ das Kontor, auf das Band das Menü Spielstand, jeweils als Ebene 1; ohne Welt öffnet ein Tipp auf das Band nichts (`einstieg.md`, EI-UX-AC-27; Entscheidung des Nutzers 2026-12-10 (EI-UX-OQ-14)). Ein Tipp auf „Nah“ schickt den Ruf Nah an `FAKE_KARTE`, und die Pille zeigt danach „Welt“.
- [ ] **HB-3 (leer)** Mit N = 0 sind alle drei Pillen Umrisse, links steht „Brennpunkte“. Ein Tipp darauf zeigt „Alles bearbeitet. Das Netz läuft.“
- [ ] **HB-4 (Maße)** Auf `EO_REF` liegt die Leiste von 738 bis 844 dp, die Pillen messen 114 × 44 dp, mit 16 dp Rand und 8 dp Abstand. Auf `EO_SE` ist die Leiste 72 dp hoch. Auf `EO_KLEIN` steht „1 Brennpunkt“ ungekürzt in 13 dp, Kontor und Nah/Welt sind je mindestens 44 dp breit.
- [ ] **HB-5 (Band, Vorrang)** Meldet Spielstand „Nicht gesichert“ und „Speicher voll“ zugleich, steht nur „Speicher voll“. Mit Band liegt das Band bei `safe_o` bis `safe_o` + 32 dp; ein Tipp zwischen `safe_o` und `safe_o` + 44 öffnet das Menü Spielstand und meldet keinen Kartentreffer; solange keine Welt angelegt oder geladen ist, öffnet er nichts (Entscheidung des Nutzers 2026-12-10 (EI-UX-OQ-14)).
- [ ] **HB-6 (Schrift)** Kein Text auf dem Hauptbildschirm und in der Leiste ist kleiner als 12 dp. Pille und Band 13 dp, Hafennamen 12 dp.
- [ ] **HB-7 (Kontrast, Farbe)** Alle Textpaare dieses Bildschirms erreichen mindestens 4,5:1 (Tabelle Accessibility). In einem Graustufen-Screenshot sind N > 0 und N = 0 unterscheidbar.
- [ ] **HB-8 (Einstieg)** Ruft `FAKE_19` „Hervorheben“ für die Pille Kontor, trägt sie einen geschlossenen Umriss 2 dp in Knochenweiß. Tipps auf Leiste, Band und Karte öffnen nichts.
- [ ] **HB-9 (Querformat)** Bei 844 × 390 zeigt das Bild nur den Hinweis und nimmt keine Eingabe an. Zurück im Hochformat ist der vorherige Zustand unverändert.
- [ ] **HB-10 (Lauf)** Von Beginn des Laufs bis „Ende der Rückkehr“ (`FAKE_16`) ist die Leiste nicht sichtbar und nicht tippbar. Danach erscheint sie in 150 ms. Der Fall mit Nachweis-Folge nach dem Ende der Rückkehr ist hier nicht geprüft; die Leiste ist dann sichtbar, die Wirkung eines Pillen-Tipps ist offen (HB-OQ-11).
- [ ] **HB-11 (Ruhe)** In Ruhe ohne fahrende Rümpfe und ohne Übergang bewegt sich nur die Belebung der Karte. Mit reduzierter Bewegung sind zwei Screenshots im Abstand von 2 s innerhalb derselben Spielminute gleich. Ohne reduzierte Bewegung sind Leiste, Band, Zeitzeile, Zielkarte und Zielzeile in beiden gleich (Entscheidung des Nutzers 2026-12-24, neuer Einstieg).
- [ ] **HB-12 (Belege)** Screenshots `hb-ruhe.png`, `hb-leer.png`, `hb-band.png`, `hb-einstieg.png`, `hb-querformat.png` und `hb-klein.png` liegen in `production/qa/evidence/`. Mit reduzierter Bewegung springt jeder Übergang aus Transitions in den Endzustand.
- [ ] **HB-13 (Lesesicht fehlt)** Zeigt die Pille „3 Brennpunkte“ und liefert `FAKE_LS` danach keine oder eine ungültige Lesesicht von 9, zeigt die Pille weiter „3 Brennpunkte“. Mit dem nächsten gültigen Snapshot zeigt sie dessen Wert. Nach einem Neuladen ohne gültigen Wert zeigt sie den Umriss „Brennpunkte“ (UR1).
- [ ] **HB-14 (Zeitzeile, Inhalt)** Di 22:14, ein eigener Küstenfrachter mit voraussichtlicher Abfahrt 22:26, kein Band: links steht „Di 22:14“, rechts „Küstenfrachter legt in 12 min ab“. Kommt ein anderes eigenes Schiff früher an, steht dessen Ankunft. Fremde Schiffe zählen nicht. Ohne kommendes Ereignis steht nur die Uhrzeit.
- [ ] **HB-15 (Zeitzeile, Lage)** Auf `EO_REF` deckt die Zeile 0 bis 71 dp, der Text liegt zwischen 47 und 71 dp; auf `EO_KLEIN` deckt sie 0 bis 44 dp. `kf_oben` bleibt gleich. Auch in der Nahsicht liegt weder Land noch Küstenlinie unter dem Text sichtbar. Ein Tipp darauf bewirkt nichts.
- [ ] **HB-16 (Zeitzeile, Ruhe)** Innerhalb einer Spielminute ändert sich der Text nicht. Uhrzeit und „in N min“ wechseln im selben Bild.
- [ ] **HB-17 (Zeitzeile, Sichtbarkeit)** Mit Band, im Lauf, unter der Sperre des Spielstands und ohne geladene Welt steht die Zeile nicht. Geht das Band, steht sie ohne Bewegung wieder da.
- [ ] **HB-18 (Belebung hält an)** Öffnet ein Sheet, sind zwei Screenshots der freien Kartenfläche im Abstand von 2 s ohne fahrende Rümpfe gleich. Schließt es, bewegt sich die Belebung weiter.
- [ ] **HB-19 (Belebung stört nicht)** Ein Tipp auf eine Möwe, eine Wolke, ein Fischerboot oder einen Kran bewirkt dasselbe wie an derselben Stelle ohne Belebung. Belege: `kn-belebt.png`, `kn-belebt-nah.png`, `kn-belebt-grau.png` (Karte AC-56).

---

## Open Questions

| Nr. | Frage | Besitzer | Klären bis |
| ---- | ---- | ---- | ---- |
| HB-OQ-1 | **Erledigt (2026-12-10, Journey-Map Approved am 2026-12-09):** `design/player-journey.md` liegt vor; Kopfzeile Journey Phase(s) und Player Context der sechs Specs verweisen auf die Phasen, Ankunft und Stimmung sind abgeglichen (neue Fragen aus dem Abgleich: HB-OQ-12, BP-OQ-12). Früher: Es gibt keine Journey-Map. Sie wird von Hand aus `.claude/docs/templates/player-journey.md` erstellt; dann Ankunft und Stimmung abgleichen. | Nutzer, `ux-designer` | vor `/gate-check` Pre-Production (UX-Review 2026-12-09 lief ohne Journey-Map) |
| HB-OQ-2 | **Erledigt (2026-12-08):** Stufe Standard, Touch-Zuschnitt (`design/accessibility-requirements.md`, BF1). Früher: keine Zugänglichkeitsstufe festgelegt, bis dahin WCAG 2.1 AA. | Nutzer (`/ux-design accessibility`) | vor dem Gate |
| HB-OQ-3 | Schriftfamilie offen (Art Bible Abschnitt 7 fehlt). Danach Pillenbreite und HB-4 neu messen. | `art-director` | vor dem ersten UI-Spike |
| HB-OQ-4 | ~~Liest der Godot-Web-Export die Textgröße von iOS (W2)? **NOT SOURCEABLE** in `docs/engine-reference/godot/`.~~ **Entschieden (Nutzer, 2026-12-14):** 17 Regel 25 regelt beide Fälle. Ist die Systemgröße lesbar, gilt sie (höchstens 200 %); sonst wählt der Spieler sie im Feld „Textgröße“ des Darstellung-Sheets (`kontor.md`). Ob sie lesbar ist, klärt ADR-0009 (P8). | `technical-director` (ADR-0009) | erledigt |
| HB-OQ-5 | Safe-Area-Maße im Web (17 OQ-1) und Abfangen der Systemgeste Zurück (17 OQ-2). | `technical-director` (ADR) | vor `/create-epics` |
| HB-OQ-6 | **Erledigt (2026-12-08):** W1, W2 und W3 sind in 17, Spielstand, Einstieg und Karte und Netzdarstellung eingearbeitet (Commits cd9dce82, 6dedea83 und 670a1baf). Früher: Nachzüge in den GDDs aus W1 (17 Regel 21, Spielstand-Tabelle), W2 (Einstieg, 200 %) und W3 (Karte `rand_oben`, `kf_oben`, `massstab_ue`; 17 Edge Cases, `sheet_oben`, `bogen_oben`). Diese Spec ändert keine GDD. | Nutzer, `game-designer` | vor `/create-epics` |
| HB-OQ-7 | Abstand der Hervorhebung zum Element in der Leiste; das Mockup zeigt 4 dp, 19 nennt keinen Wert. | `ux-designer` mit 19 | Spec `einstieg` |
| HB-OQ-8 | **Erledigt (2026-12-08):** Bibliothek angelegt (`design/ux/interaction-patterns.md`). Leiste ist R3, Hinweisband ist R4; R3 beschreibt die Pillen gefüllt und als Umriss mit. Früher: keine Pattern-Bibliothek; neue Muster Leiste, Pille, Hinweisband. | `ux-designer` (`/ux-design patterns`) | erledigt |
| HB-OQ-9 | Screenreader und Textalternative der Karte (17 OQ-3, Karte OQ-8). | `ux-designer`, `technical-director` | bis Alpha |
| HB-OQ-10 | Ist die Leiste im Freien von der Karte zu trennen (Petrol-Tief gegen Petrol-Grund 1,11:1, Kante 1,40:1)? | `art-director` | Gerätetest |
| HB-OQ-11 | Pillen-Tipp während der Nachweis-Folge: Die Leiste ist sichtbar (States, Folge), aber 17 Regel 18 regelt nur den Tipp auf die Karte. Öffnet ein Pillen-Tipp sein Ziel und beendet die Folge, oder bleibt er ohne Wirkung? Danach HB-10 um diesen Fall ergänzen. | Nutzer, `ux-designer` | vor `/create-epics` |
| HB-OQ-12 | Journey-Abgleich, erster Besuch: Player Context sagt, das Spiel schicke den Spieler „nur am Ende der Folge“ hierher. Die Journey führt in Phase 1 „Erster Kontakt“ nach Einstieg Teil 1 auf den Hauptbildschirm in Ruhe (`design/player-journey.md`, Phase 1, Wichtigste Oberflächen), ebenso die Eingangstabelle dieser Spec (Einstieg (19), „Schritt endet“). Soll der Satz in Player Context den Einstieg als zweiten geschickten Weg nennen? | `ux-designer` | vor `/create-epics` |
| HB-OQ-13 | In der Eröffnung (Szenen von 19) steht im Kopf Uhrzeit und Kasse, bei der Ankunft mit „+“ und dem offenen Erlös (`einstieg.md`, Regel 7), sonst weiter die Zeitzeile (HB-14). Offen ist der Nachzug in 17 Regel 26 (`einstieg.md`, N12). | `ux-designer` mit 17 und 19 | vor der Umsetzung der Eröffnungsfahrt |
| HB-OQ-14 | **Erledigt (2026-12-24, Entscheidung des Koordinators nach Empfehlung von Karte und Einstieg):** In der Nahsicht ist die Zielzeile ausgeblendet; Kartenfläche und Platzwahl bleiben unverändert (`einstieg.md`, EI-UX-OQ-18). | `ux-designer` mit 19 | erledigt |

**GDD-Nachzüge aus dem UX-Review 2026-12-09 (nicht in dieser Spec geändert):**

- ~~GDD 17, Formel `pille_b` (Output Range): Dort steht, „3 Brennpunkte“ passe auf 320 dp in 13 dp Schrift knapp. Diese Spec misst im Mockup 109 dp gegen 90,7 dp; der Text passt nicht, der Edge Case greift. Der Satz in 17 ist anzugleichen.~~ **Erledigt:** 17 nennt in der Output Range von `pille_b` 109 dp gegen 90,7 dp und den Edge Case (Commit 9627655b).
- Entity-Registry: Sie kennt `pille_b`, `daumen_oben`, `zeile_h`, `bedien_h`, `luecke` und `rand_ui` nicht. Die Werte sind dort nachzutragen.

**Bereits entschieden (2026-12-06, Nutzer):**

- **W1, Hinweisband.** GDD 17 Regel 21 nennt drei Bänder, Spielstand (UI Requirements, Meldungen) nennt fünf. Laut Spielstand öffnet „Probe im Browser“ die Installationsanleitung, laut 17 öffnet jedes Band das Menü Spielstand. Keins der beiden GDDs regelt zwei Bänder zugleich. Entscheidung: Die Spec übernimmt alle fünf Bänder von Spielstand. Jeder Tipp auf ein Band öffnet das Menü Spielstand, dort liegen Export und „In die App umziehen“. Es steht immer nur ein Band, nach Vorrang: Speichern nicht möglich > Speicher voll > Nicht gesichert > Exportiert, weiter in der App > Probe im Browser. **Nachzug für die GDDs** (nicht in dieser Spec geändert): 17 Regel 21 nennt alle fünf Bänder und den Vorrang; die Spielstand-Tabelle nennt als Aktion für „Probe im Browser“ das Menü Spielstand. Nachzug erledigt (17 Regel 21 nennt jetzt fünf Bänder und den Vorrang).
- **W2, Systemschrift.** Einstieg (UI Requirements, Barrierefreiheit) lässt den Text der Textkarte mit der Systemschrift bis 200 % wachsen. 17 OQ-6 lässt offen, ob die Oberfläche der Systemschrift folgt. Ob der Godot-Web-Export die Textgröße von iOS lesen kann, steht nicht in `docs/engine-reference/godot/`: **NOT SOURCEABLE**. Entscheidung: Im MVP gelten feste Mindestgrößen (Accessibility). Die Layouts sind so gebaut, dass sie bis 130 % ohne Bruch mitwachsen können; ausgenommen ist die Leiste, deren Überlänge der Edge Case `pille_b` auffängt (`design/accessibility-requirements.md`). Ob und wie die Systemschrift gelesen wird, klärt ein ADR. **Nachzug für Einstieg**: die 200 % angleichen.
- **W3, Band und Rand oben.** Das Hinweisband ist 32 dp hoch, seine Trefferfläche 44 dp (17 Regel 21). `rand_oben` der Karte ist 24 dp (Karte Regel 14). 17 Edge Cases sagt, das Band liege über `kf_oben`; mit diesen Maßen ragt es 8 dp, seine Trefferfläche 20 dp in die Kartenfläche. Entscheidung: Steht ein Band, ist der gesperrte Rand oben 44 dp. **Nachzug** für Karte (Regel 14, UI Requirements, `kf_oben`, `massstab_ue`) und für 17 (Edge Cases; Folgen für `sheet_oben` und `bogen_oben`). Nachzug erledigt (HB-OQ-6).
- **D1, D2.** Leiste mit eigenem Band; Schriftrollen „Lesbar“ (Layout Specification).
