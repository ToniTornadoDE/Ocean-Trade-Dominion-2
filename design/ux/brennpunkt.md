# UX Spec: Brennpunkt

> **Status**: Ready for Review
> **Author**: Nutzer + Claude (`/ux-design`, `ux-designer`-Linse; Lean-Modus)
> **Last Updated**: 2026-12-08 (Stufe und Schalter „Darstellung“ aus `design/accessibility-requirements.md`)
> **Journey Phase(s)**: jeder Besuch, Kern der Kernschleife: nach dem Zeitraffer abwägen und eingreifen (keine Journey-Map; siehe `hauptbildschirm.md`, HB-OQ-1)
> **Platform Target**: wie `design/ux/hauptbildschirm.md`: Web-Export für iPhone Safari, nur Hochformat, nur Touch mit einem Finger
> **Template**: UX Spec
> **Quellen**: `design/gdd/entscheidungs-oberflaeche.md` (17), `design/gdd/brennpunkte-und-massnahmen.md` (9), `design/gdd/prognose.md` (10), `design/gdd/karte-und-netzdarstellung.md` (15), `design/gdd/nachweis.md` (N18), `design/art/art-bible.md`
> **Mockups**: `design/ux/mockups/brennpunkt-*.png`
> **Baut auf**: `design/ux/hauptbildschirm.md` (Schriftrollen, Zonen, Pille, Druckzustand)

Diese Spec deckt drei Teile ab: die Brennpunktliste, das Brennpunkt-Sheet und die Prognose-Zeile. Die Prognose-Zeile gilt auch im Grundsätze-Blatt (Spec `kontor`), im Linien-Panel (Spec `panels`) und in „Nach dem Schiffskauf“ (Spec `investieren`); diese Specs verweisen hierher. Wortlaute und Inhalte gehören Brennpunkte und Maßnahmen und der Prognose; diese Spec legt Form, Ort und Ablauf fest.

---

## Purpose & Player Need

**Brennpunktliste.** Der Spieler sieht auf einen Blick, wo es klemmt, höchstens drei Orte (`brennpunkt_max`), und was er in diesem Besuch schon bearbeitet hat. Die Liste ist der Weg zum natürlichen Stopp des Besuchs: Ist alles bearbeitet, steht dort „Alles bearbeitet. Das Netz läuft.“ (9 Regel 11).

**Brennpunkt-Sheet.** Der Spieler wägt am Ort ab und gibt mit zwei Tipps eine Maßnahme: wählen, dann bestätigen (17 Regel 10). Vor dem Bestätigen steht die Prognose als Wort, nie als Zahl (Säule 3). Es gibt höchstens drei Maßnahmen (Säule 2, N = 3). Was keine Maßnahme ist (Kai bauen, Schiff kaufen, direkte Linie, größere Klasse), steht als Verweis auf Investitionen da.

Der Spieler kommt an und will wissen: *Was hilft hier, und was würde es bringen?* Ohne diese Oberflächen hätte die Simulation keine Hände (17, Overview).

---

## Player Context on Arrival

- **Wann:** meist direkt nach dem Zeitraffer. Die Folge öffnet die Liste von selbst, wenn N > 0, nach dem Abrechnungsbogen (17 Regel 18). Sonst öffnet der Spieler sie über die Pille „N Brennpunkte“ oder tippt den Ort auf der Karte an.
- **Davor:** Er hat in der Rückkehr gesehen, was geschah, und auf der Karte die Engpass-Marken.
- **Stimmung:** Abwägen mit der Hand am Hebel, ohne Druck (9, Game Feel). Ein Brennpunkt läuft nie ab, und kein Zähler läuft herunter (Säule 4).
- **Freiwillig oder geschickt:** Die Liste kommt in der Folge von selbst; das Sheet öffnet immer der Spieler.

*Annahme:* keine Journey-Map (`hauptbildschirm.md`, HB-OQ-1).

---

## Navigation Position

- Ruhe → **Brennpunktliste (Ebene 1)** → **Brennpunkt-Sheet (Ebene 2)** → Investieren-Blatt oder Hafen-Panel (Ebene 2; der Stapel rückt nach: das Sheet wird Ebene 1, die Liste schließt; 17 Regel 5).
- Karte → **Brennpunkt-Sheet (Ebene 1)** → Investieren-Blatt oder Hafen-Panel (Ebene 2).
- Einstieg T2-1 (19) öffnet das Sheet und ersetzt den Stapel.

Mockup: `design/ux/mockups/brennpunkt-block1.png`.

---

## Entry & Exit Points

**Eingänge**

| Von | Auslöser | Der Spieler bringt mit |
| ---- | ---- | ---- |
| Hauptbildschirm | Pille „N Brennpunkte“ oder „Brennpunkte“ | Liste, Ebene 1 |
| Folge nach dem Zeitraffer | N > 0, nach dem Bogen oder ohne Bogen (17 Regel 18) | Liste, Ebene 1 |
| Brennpunktliste | Tipp auf einen Eintrag | Sheet, Ebene 2, Fokus auf der Karte |
| Karte | Treffer Brennpunkt (17 Regel 17) | Sheet, Ebene 1, Fokus |
| Einstieg T2-1 (19) | „Weiter ›“ | Sheet ersetzt den Stapel |
| Investieren-Blatt, Hafen-Panel | „‹ Zurück“ | Sheet; der Lauf der Prognose startet neu (17 Regel 15) |

**Ausgänge**

| Nach | Auslöser | Hinweis |
| ---- | ---- | ---- |
| bleibt im Sheet | „Maßnahme bestätigen“, angenommen | **sendet ein Kommando** (`takt_setzen`, `schiffszahl_setzen`, `grundsatz_setzen`) und bekommt eine Eingriffs-ID. Der Eintrag trägt „Maßnahme gesetzt“ (K1) |
| Investieren-Blatt (Ebene 2) | Verweis „Kai bauen ›“, „Schiff kaufen ›“, „Größere Klasse ›“, „Direkte Linie planen ›“ oder „Investieren ›“ | Eintrag vorbelegt, Bestätigungsstreifen offen; „Direkte Linie planen“ öffnet Linie anlegen (17 Regel 8). Spec `investieren` |
| Hafen-Panel (Ebene 2) | „Hafen ansehen“ (nur Sheet eines Hafens) | Spec `panels` |
| Brennpunkt-Sheet (Ebene 2) | Tipp auf einen Listeneintrag | – |
| Brennpunktliste | „‹ Zurück“ im Sheet auf Ebene 2 | eine Wahl ist verworfen |
| Hauptbildschirm | Griff ziehen, Kartentreffer „leer“, Systemgeste in Ebene 1 | eine Wahl ist verworfen, nichts gesendet |
| anderes Sheet | Kartentreffer | ersetzt den Stapel |

Unumkehrbar ist nur das Bestätigen. Eine Maßnahme kostet nichts und lässt sich mit einer neuen Maßnahme zurücknehmen; eine Rückfrage gibt es deshalb nicht (9, Game Feel).

---

## Layout Specification

Mockups: `design/ux/mockups/brennpunkt-block2-optionen.png` (Optionen L, K4, K5, K6), `design/ux/mockups/brennpunkt-block2.png` (Entwurf). Im Optionen-Mockup trägt „kaum Wirkung“ fälschlich ein punktiertes Muster, „Linie Süd · Hinkt“ fälschlich eine Raute, und der bearbeitete Eintrag ist ganz grau; es gilt die Tabelle unten. Schrift im Mockup: Liberation Sans als Platzhalter (wie `hauptbildschirm.md`). Schriftrollen, Pille, Druckzustand und Zonen gelten wie in `hauptbildschirm.md`.

Entscheidungen des Nutzers (2026-12-07):

- **L1 · Felder immer zweizeilig.** Name und Prognose-Zeile passen auf 358 dp meist nicht nebeneinander („Nord: 1 Schiff weniger“ mit „Plus · groß · lohnt ab morgen“ braucht 354 dp von 327). Jedes Maßnahmen-Feld hat deshalb zwei Zeilen: oben der Name, darunter die Prognose-Zeile. Für diese Spec gilt `zeile_h` = 60 (Feld 56 dp plus 4 dp Abstand; auf schmalen Bildern 80, siehe Layout Zones; 17 Regel 16 erlaubt den Umbruch, `zeile_h` liegt im Bereich 48 bis 60). „vorläufig“ steht als „ · vorläufig“ am Ende der Prognose-Zeile, nicht als eigene Zeile.
- **K4 A · Wahl als Umriss.** Ein gewähltes Feld hat einen Umriss von 3 dp in Knochenweiß statt 1,5 dp in Knochen-Zwei. Keine Füllung, kein Farbwechsel; Muster und Messing bleiben sichtbar.
- **K5 A · „Ohne eigenen Nachweis“ im Kopf.** Der Hinweis steht als unterste Lesezeile des Kopfs, am selben Ort wie die N18-Warnung (17 Regel 10). Stehen beide, stehen sie untereinander; die Reihenfolge ist offen (Open Questions).
- **K6 C · Gesperrtes Feld gemischt.** Der Name steht mit 40 % Deckkraft, der Grund („Kein freies Schiff“) voll in Knochen-Zwei (5,25:1 auf Petrol-Hoch). Kein Strichmuster, das Feld ist nicht bedienbar. Der Verweis „Schiff kaufen“ steht in der Knopfzeile; mit einem zweiten Verweis heißt der Knopf „Investieren ›“ (17 Formel `bedien_h`).

### ASCII Wireframe

Referenz 390 × 844 dp. Brennpunkt-Sheet von Rotterdam aus der Liste (Ebene 2), mit „Hafen ansehen“, einem gesperrten Feld, ohne Wahl.

```text
y=0    ┌──────────────────────────────────────┐
       │ 9:41                          ●●● ▮  │  Safe Area oben (47)
       │        ◎ Hamburg                     │
       │    ◆   ◎ Rotterdam   (Fokus)         │  Karte, Fokus auf dem Brennpunkt
       │  ◎ New York                          │
y=426  │╭────────────── ═══ ─────────────────╮│  sheet_oben; Griff 12 dp
       ││ ‹ Zurück  Rotterdam · Engpass · Kai ││  Titelzeile 44
       ││ Stau seit 9 h · 4 Schiffe warten …  ││  Beleg (Lesezeile 24)
y=506  ││- - - - - - - - - - - - - - - - - - -││  daumen_oben
       ││   Hafen ansehen                   › ││  Listenbereich, 60
       ││ ╭─────────────────────────────────╮ ││
       ││ │ Nord: 1 Schiff mehr        (40 %)│ ││  Feld gesperrt, 56 + 4
       ││ │ Kein freies Schiff              │ ││
       ││ ╰─────────────────────────────────╯ ││
       ││ ╭─────────────────────────────────╮ ││
       ││ │ Bei Stau: kurz laden            │ ││  Feld, 56 + 4
       ││ │ ┄┄┄ Plus · mittel · lohnt ab …  │ ││  Prognose-Zeile mit Muster
       ││ ╰─────────────────────────────────╯ ││
       ││ ╭─────────────────────────────────╮ ││
       ││ │ Süd: Takt 12 h statt 6 h        │ ││
       ││ │ ┄·┄ Minus · klein               │ ││
       ││ ╰─────────────────────────────────╯ ││
       ││ ╭──────────────╮ ╭────────────────╮ ││
       ││ │ Investieren ›│ │Maßnahme bestät.│ ││  Knopfzeile 48 + rand_unten 16
y=810  │╰──────────────╯─╰────────────────╯──╯│
y=844  └──────────────────────────────────────┘  Safe Area unten (34)
```

Brennpunktliste (Ebene 1), Referenz:

```text
y=534  ╭────────────── ═══ ─────────────────╮  sheet_oben
       │ Brennpunkte                         │  Titelzeile 44
y=556  │- - - - - - - - - - - - - - - - - - -│  daumen_oben 555,7
       │ ◆ Rotterdam · Engpass · Kai       › │  Eintrag 60: Ort · Art,
       │   4 Schiffe warten                  │  darunter der Beleg
       │   Hamburg · Frachtberg            › │  bearbeitet: Zeile 2 Kerbe
       │   ⌄ Maßnahme gesetzt                │  und Text in Knochen-Zwei
       │   Linie Süd · Hinkt               › │
       │   2 Abfahrten verspätet             │
       │   und 2 weitere                     │  Folgezeile 24, nicht bedienbar
y=810  ╰─────────────────────────────────────╯
```

### Layout Zones

Alle Werte nach den Formeln von 17 (`daumen_oben`, `bedien_h`, `sheet_oben`). Listeneinträge sind 60 dp hoch, `liste_min` = 60. Die Feldhöhe `zeile_h` hängt von der Bildbreite ab (K10, Entscheidung des Nutzers 2026-12-07): 17 prüft beim Öffnen, ob die längste mögliche Prognose-Zeile in Zeile 2 passt. Passt sie und passt jeder Feldname in Zeile 1 (K11), gilt `zeile_h` 60 (zwei Zeilen), sonst 80 (drei Zeilen; Name, dann die Prognose-Zeile auf zwei Zeilen). Die Höhe gilt für alle Felder des Sheets und ändert sich beim Nachreifen nicht.

- Längste Prognose-Zeile: Muster 24 + Abstand 6 + „Plus · mittel · lohnt ab einem halben Tag“ 232 + „ · vorläufig“ 61 = 323 dp (Liberation Sans 13 dp; mit der endgültigen Schrift neu messen).
- Platz in Zeile 2: B − 2 · `rand_ui` − 2 · 16 Innenrand − 3 dp Umriss = B − 67. Referenz 323 (passt), iPhone SE 308, 320 dp 253 (beide 80).

| Fall | Referenz 390 × 844 (`zeile_h` 60) | iPhone SE 375 × 667 (80) | 320 × 568 (80) |
| ---- | ---- | ---- | ---- |
| Sheet eines Hafens (mit „Hafen ansehen“): `bedien_h` + `liste_min` | 3 · 60 + 64 + 60 = 304 | 3 · 80 + 64 + 60 = 364 | 364 |
| … `daumen_oben` | 810 − 304 = **506** | 667 − 364 = **303** | 568 − 364 = **204** |
| … `sheet_oben` (Kopf 68) | 810 − (12 + 68 + 304) = **426** | 667 − 444 = **223** | gekappt auf `daumen_oben` − 12 − 68 = **124** |
| … mit Hinweis „Ohne eigenen Nachweis“ (Kopf 116) | **378** | **223**; Lesezeilen scrollen | **124**; Lesezeilen scrollen |
| Sheet einer Linie (kein Listeneintrag): `bedien_h` | 244 < Drittel 254,3 → `daumen_oben` **555,7**, `sheet_oben` **486** | 304 → **363**, **283** | 304 → **264**, **184** |
| Brennpunktliste, 3 Einträge + Folgezeile | `daumen_oben` **555,7**, `sheet_oben` **534** | **451,3**, **395** | **385,3**, **328** |

Gilt `sheet_oben` an der unteren Grenze, scrollen nur die Lesezeilen des Kopfs zwischen Titelzeile und `daumen_oben` (17 Formel `sheet_oben`). Titelzeile, Felder und Knopfzeile scrollen nie. Die Karte erhält `sheet_oben` für den Fokus (Karte, `auto_versatz`).

**Folgen für 17 (Nachzug).**

- `daumen_h` erreicht auf iPhone SE und 320 × 568 364 dp und liegt damit über dem Bereich 150 bis 320 dp aus 17 (Formel `daumen_oben`, Output Range).
- Auf 320 × 568 bleiben über dem Sheet eines Hafens nur 80 dp Karte (`kf_oben` 44 bis 124), weniger als `karte_rest` 200. Die Formel `sheet_oben` erlaubt das über `min(…)`; ob der Fokus dann sichtbar bleibt, klärt die Karte (Open Questions).
- Die Beispiele in 17 (Rotterdam 448 und 554 dp) rechnen mit `zeile_h` 48. Ob die Feldhöhe nach Bildbreite für alle Oberflächen mit Feldern gilt, klären die Specs `panels` und `kontor` (Open Questions).

**Knopftext (K9, Entscheidung des Nutzers 2026-12-07).** „Maßnahme bestätigen“ braucht 158 dp; die halbe Breite ist 175 (Referenz), 167,5 (SE) und 140 dp (320), abzüglich Innenrand. Passt ein Knopftext nicht in eine Zeile, bricht er im 48-dp-Knopf zweizeilig um (Zeilenhöhe 1,15). Die Schrift schrumpft nie, die Knopfzeile bleibt gleich. Nachzug in 17 Edge Cases.

### Component Inventory

| Element | Ort | Form | Inhalt | Bedienbar | Muster |
| ---- | ---- | ---- | ---- | ---- | ---- |
| Sheet | unten, ab `sheet_oben` | Petrol-Hoch `#184C58`, Radius 12 oben, Griff 36 × 5 dp Knochen-Zwei in 12 dp Griffzone | – | Griff und Kopf ziehen (`zieh_zu`) | Sheet (17) |
| Titelzeile | Kopf | 44 dp; „‹ Zurück“ links nur in Ebene 2 (Treffer 44 × 44), Titel Rolle Titel; ein langer Titel bricht in eine zweite Zeile um (2 · 22 dp passen in 44 dp), erst danach wird mit „…“ gekürzt | „Ort · Art · Fach“ aus 9; Liste: „Brennpunkte“ | „‹ Zurück“ ja | Titelzeile |
| Beleg | Kopf, Lesezeile | 24 dp, Rolle Nebentext | Beleg-Zeile aus 9 („Stau seit 9 h · 4 Schiffe warten am Kai“) | nein | Lesezeile |
| N18-Warnung | Kopf, unterste Lesezeile, nur bei Wahl und `verdraengt_bei_naechstem_eingriff` | Nachweis-Zeichen (Knochenweiß) + Text Rolle Nebentext Knochenweiß, bis 2 Zeilen | Hinweistext des Nachweises | nein | Lesezeile mit Zeichen |
| Hinweis „Ohne eigenen Nachweis“ | Kopf, unterste Lesezeile, sobald die Grenze erreicht ist | Umriss-Icon „Hinweis“ 16 dp + Text Rolle Nebentext Knochenweiß, bis 2 Zeilen (48 dp) | `bm_ohne_nachweis` | nein | Lesezeile mit Icon |
| „Hafen ansehen“ | Listenbereich | Eintrag `zeile_h`, Rolle Feld, Pfeil „›“, Trennlinie 1 dp Knochen-Zwei 25 % | – | ja | Listeneintrag |
| Maßnahmen-Feld | Felder, höchstens 3 | (`zeile_h` − 4) × (B − 32) dp, also 56 oder 76 dp hoch, Radius 22, Umriss 1,5 dp Knochen-Zwei; zweizeilig: Name Rolle Feld, darunter Prognose-Zeile | Name aus 9, Prognose-Zeile aus 10 | ja (wählen) | **Feld** |
| Feld gewählt | Felder | Umriss 3 dp Knochenweiß, sonst gleich | – | ja (Wahl aufheben) | Feld |
| Feld gesperrt | Felder | Name 40 % Deckkraft, darunter Grund Rolle Nebentext Knochen-Zwei voll, kein Strichmuster | Grund des besitzenden Systems („Kein freies Schiff“, `bm_kein_schiff`) | nein | Feld |
| Feld „Maßnahme gesetzt“ | Felder | Kerbe + „Maßnahme gesetzt“ in Zeile 2, Knochen-Zwei | – | ja (neue Wahl) | Feld |
| Prognose-Zeile | Zeile 2 des Felds | Muster 24 × 4 dp (Plus 6/4 Messing, Minus 6/2/2/2 Messing; bei „kaum Wirkung“ kein Muster, der Platz bleibt leer, Prognose Visual/Audio), 6 dp Abstand, Wörter Rolle Nebentext Knochenweiß; „ · vorläufig“ in Knochen-Zwei am Ende; vor dem ersten Messpunkt ab 150 ms „wird gerechnet“ in Knochen-Zwei ohne Muster | Wörter der Prognose (10); nie Zahl, Betrag oder Prozent | nein | **Prognose-Zeile** |
| Verweis-Knopf | Knopfzeile links, halbe Breite | Umriss-Knopf 48 dp, Radius 24, 1,5 dp Knochen-Zwei | ein Verweis: sein Text („Kai bauen ›“, „Schiff kaufen ›“); mehrere: „Investieren ›“ | ja | Knopf sekundär |
| Primärknopf | Knopfzeile rechts, halbe Breite (ohne Verweis volle Breite) | Knochenweiß-Fläche 48 dp, Petrol-Text halbfett; gesperrt 40 % | „Maßnahme bestätigen“; nicht Live „Netz holt auf“; senden „Wird gesichert“ | ja, ohne Wahl gesperrt | Knopf primär |
| Listeneintrag Brennpunkt | Liste | `zeile_h`; links 14 dp Raute (Engpass-Marke) nur bei der Art Engpass, sonst leer (Zinnober nur Engpass, Art Bible); Zeile 1 „Ort · Art“ Rolle Feld, Zeile 2 Beleg Rolle Nebentext, Pfeil „›“ | aus 9 | ja | Listeneintrag |
| Eintrag bearbeitet | Liste | Zeile 1 unverändert, Raute bleibt, solange die Bedingung gilt; Zeile 2 Kerbe + „Maßnahme gesetzt“ in Knochen-Zwei statt Beleg, ohne Gewichtswechsel (9, Visual/Audio) | – | ja | Listeneintrag |
| Folgezeile | Liste, unter dem letzten Eintrag | 24 dp, Rolle Nebentext Knochen-Zwei, eingerückt wie der Text | „und N weitere“ (`bm_weitere`) | nein | Lesezeile |
| Leere Liste | Kopf | Lesezeile | „Alles bearbeitet. Das Netz läuft.“ (`bm_alles_bearbeitet`) | nein | Lesezeile |

### Information Hierarchy

Sheet:

1. **Wo und was klemmt?** Titel „Ort · Art“ und der Fokus auf der Karte.
2. **Was bringt welche Maßnahme?** Die Prognose-Zeilen der Felder, als Wort und Muster.
3. **Wahl und Bestätigen.** Umriss der Wahl, dann der Primärknopf als einzige helle Fläche.
4. **Beleg und Hinweise.** Beleg-Zeile, N18-Warnung, „Ohne eigenen Nachweis“.
5. **Alternativen.** Verweis-Knopf, „Hafen ansehen“.

Liste:

1. **Wo ist noch etwas offen?** Einträge ohne „Maßnahme gesetzt“; die Raute zeigt die Engpässe.
2. **Was ist schon bearbeitet?** Kerbe und „Maßnahme gesetzt“ in Zeile 2.
3. **Gibt es mehr?** „und N weitere“.

Die Zahl der offenen Brennpunkte steht nicht in der Liste, sondern in der Leiste (Pille).

---

## States & Variants

Mockup: `design/ux/mockups/brennpunkt-block3.png` (Bilder 1 bis 11, K9, K10). Entscheidungen des Nutzers (2026-12-07): Zustände wie im Mockup; K9 und K10 stehen unter Layout Zones.

**Brennpunkt-Sheet**

| Zustand / Variante | Auslöser | Was sich ändert |
| ---- | ---- | ---- |
| 1 · Geöffnet, Lauf rechnet | Sheet öffnet, die Prognose hat noch keinen Messpunkt | Zeile 2 jedes Felds bleibt leer; ab 150 ms steht „wird gerechnet“ in Knochen-Zwei, ohne Muster, ohne Spinner (10 Regel 9). Primärknopf gesperrt, weil keine Wahl besteht |
| 2 · Prognose reift | erster Messpunkt erreicht (10, Reift) | Zeile 2 zeigt Muster und Wörter, dahinter „ · vorläufig“ in Knochen-Zwei. Am Horizont entfällt „vorläufig“ ohne Übergang. Stufenwechsel springen ohne Tween (10, Game Feel) |
| Gewählt | Tipp auf ein Feld | Umriss 3 dp Knochenweiß; Primärknopf frei. Ein zweiter Tipp auf dasselbe Feld hebt die Wahl auf, ein Tipp auf ein anderes Feld wechselt sie (höchstens eine Wahl, 17 Regel 10) |
| Gewählt, N18-Warnung | Wahl besteht und `verdraengt_bei_naechstem_eingriff` ist wahr | Warnung als unterste Lesezeile des Kopfs (17 Regel 10); sperrt nichts |
| Grenze erreicht | `eingriffe_nachweis_max` Maßnahmen im Fenster | „Ohne eigenen Nachweis: …“ als unterste Lesezeile des Kopfs (K5); sperrt nichts |
| 3 · Senden | Tipp auf „Maßnahme bestätigen“ | Primärknopf im Druckzustand (Fläche Knochen-Zwei), alle Eingaben gesperrt. Nach `sichern_verzug_ms` (100 ms): Umriss-Knopf mit „Wird gesichert“ (`bm_sichern`) (17 Regel 11, K2) |
| 4 · Angenommen | Kern bestätigt im Journal | Sheet bleibt offen (K1). Das Feld trägt Kerbe und „Maßnahme gesetzt“ (`bm_gesetzt`) in Zeile 2, die Wahl ist aufgehoben, der Primärknopf gesperrt. Die übrigen Felder rechnen neu und zeigen so lange „wird gerechnet“ (nach Abschlüssen etwa 1,6 s je Abschluss, 10 Game Feel) |
| 5 · Abgelehnt | Kern lehnt mit Grund ab | Grund des besitzenden Systems als Satz in Zeile 2 des gewählten Felds, Knochenweiß, an Stelle der Prognose; die Wahl bleibt. Ohne Bewegung, kein Rot (K3; 17 Visual/Audio). Beim nächsten Snapshot prüft 17 das Feld neu |
| 6 · Nicht gesichert | Kern meldet `nicht_gesichert` | Text des Kerns am Primärknopf, Knochenweiß; Wahl bleibt (17 Regel 11). Spielstand zeigt sein Hinweisband (`hauptbildschirm.md`, W1) |
| 7 · Kern nicht Live | `kern_status()` ist nicht Live | Liste und Sheet bleiben lesbar. Primärknopf gesperrt mit „Netz holt auf“ (`bm_nicht_live`). Die Prognose wartet: Zeile 2 zeigt „wird gerechnet“. Eine Wahl bleibt; ist der Kern wieder Live, prüft 17 sie neu und gibt den Knopf frei |
| 8 · Keine Prognose | der Fork lehnt einen Kandidaten ab | Zeile 2 „keine Prognose“ in Knochen-Zwei, ohne Muster. Wählen und Bestätigen bleiben möglich (10 Edge Cases) |
| Feld nach Snapshot nicht mehr annehmbar | neuer Snapshot, `kommando_pruefen` lehnt ab | Feld gesperrt mit Grund (K6); war es gewählt, ist die Wahl aufgehoben. Der Lauf startet neu (17 Edge Cases) |
| Lesesicht fehlt | Lesesicht eines Fachsystems fehlt oder ist ungültig | Betroffene Zeile entfällt; abhängige Felder gesperrt mit „Das geht gerade nicht.“ (`eo_nicht_verfuegbar`) |
| 9 · Brennpunkt gelöst | Brennpunkt verschwindet bei offenem Sheet | „Hier klemmt nichts mehr.“ (`bm_geloest`) als Lesezeile statt des Belegs. Felder, Verweis-Knopf, „Hafen ansehen“ und Primärknopf auf 40 %, nicht bedienbar; der Lauf ist verworfen. Fokus bleibt bis zum Schließen (K7) |
| 10 · Keine Maßnahme | kein Kandidat annehmbar | „Hier hilft gerade keine Maßnahme.“ (`bm_keine_massnahme`) als Lesezeile unter dem Beleg. Keine Felder, kein Lauf. Verweis-Knopf bedienbar, Primärknopf gesperrt; „Hafen ansehen“ bleibt |
| Sheet einer Linie | Brennpunkt an einer Linie | ohne „Hafen ansehen“; `liste_min` 0 (Layout Zones) |
| Aus der Karte (Ebene 1) | Kartentreffer | ohne „‹ Zurück“ |
| Schmales Bild | B − 67 < längste Prognose-Zeile | Felder dreizeilig, `zeile_h` 80 (K10); Knopftexte brechen um (K9) |
| Querformat | Gerät quer | Hinweis über allem (17 Regel 23); Sheet und Wahl bleiben |
| Einstieg-Schritt | 19 hat einen Schritt offen | Tipps ohne Wirkung; ein Ruf von 19 kann das Sheet öffnen und ersetzt den Stapel |

**Brennpunktliste**

| Zustand / Variante | Auslöser | Was sich ändert |
| ---- | ---- | ---- |
| Standard | 1 bis `brennpunkt_max` gemeldete Brennpunkte | Einträge in der Reihenfolge von 9 (Regel 7). Zeile 2 trägt den Beleg |
| 11 · Bearbeitet | Maßnahme für diesen Brennpunkt im Besuch angenommen | Zeile 2: Kerbe und „Maßnahme gesetzt“ in Knochen-Zwei. Der Eintrag bleibt an seinem Platz |
| 11 · Ohne Maßnahme | kein Kandidat annehmbar | Zeile 2: „Hier hilft gerade keine Maßnahme.“ |
| Weitere | mehr gemeldete Brennpunkte als `brennpunkt_max` | Folgezeile „und N weitere“ (`bm_weitere`) |
| Leer | keine gemeldeten Brennpunkte | Lesezeile „Alles bearbeitet. Das Netz läuft.“ (`bm_alles_bearbeitet`); der natürliche Stopp |
| Neuer Brennpunkt | 9 meldet ihn | die Liste übernimmt ihn erst beim Öffnen, beim Schließen eines Sheets oder nach einer angenommenen Maßnahme; nichts springt unter dem Daumen (K8) |
| Aus der Folge | Ende des Zeitraffers, N > 0 | öffnet von selbst als Ebene 1 nach dem Bogen (17 Regel 18) |

---

## Interaction Map

Eingabe: nur Touch, ein Finger, wie `hauptbildschirm.md`.

| Element | Geste | Sofortige Rückmeldung | Ergebnis |
| ---- | ---- | ---- | ---- |
| Listeneintrag | Tipp | Druckzustand: Fläche Knochen-Zwei 25 % hinter dem Eintrag (Vorschlag; 17 Game Feel nennt den Druckzustand nur für Knöpfe und Felder) | Brennpunkt-Sheet als Ebene 2, Fokus auf der Karte (200 ms) |
| Maßnahmen-Feld | Tipp | Druckzustand (Füllung Knochen-Zwei, 17 Game Feel), solange der Finger liegt; beim Loslassen Umriss 3 dp | wählt das Feld; zweiter Tipp hebt auf; ein anderes Feld wechselt die Wahl. Die Karte zeigt den Vorschau-Strich ab dem ersten Messpunkt (10) |
| Feld gesperrt | Tipp | keine | nichts |
| Primärknopf | Tipp | Druckzustand, bleibt bis zur Antwort | sendet die Wahl über `KommandoPort.kommando_senden` |
| Verweis-Knopf | Tipp | Druckzustand | Investieren-Blatt als Ebene 2 mit dem passenden Eintrag und offenem Bestätigungsstreifen; bei „Investieren ›“ mit den Verweisen oben. Der Stapel rückt nach (17 Regel 5) |
| „Hafen ansehen“ | Tipp | Druckzustand | Hafen-Panel als Ebene 2; der Stapel rückt nach |
| „‹ Zurück“ | Tipp | Druckzustand | zur Herkunft (Liste); eine Wahl ist verworfen |
| Griff oder Kopf | Ziehen nach unten | Sheet folgt 1:1 | über `zieh_zu`: Stapel schließt, Wahl verworfen, nichts gesendet; darunter fährt das Sheet in 150 ms zurück |
| Karte über dem Sheet | Tipp auf ein Ziel | – | ersetzt den Stapel (17 Regel 5); Treffer „leer“ schließt |
| Systemgeste Zurück | Wischen vom Rand | – | Ebene 2 wie „‹ Zurück“, Ebene 1 wie Schließen (17 Edge Cases) |
| Lesezeilen, Folgezeile | jede | keine | nichts; Lesezeilen scrollen nur, wenn der Kopf gekappt ist |

- Während Senden verfallen alle Tipps, auch Schließen und Kartentreffer (17 Edge Cases).
- Doppeltipp, Langdruck und Pinch haben keine Wirkung. Ein Tipp während eines Übergangs setzt ihn ans Ende.
- Eine Maßnahme braucht zwei Tipps. Es gibt keine Rückfrage (9 Game Feel).

---

## Data Requirements

| Daten | Quelle | Lesen/Schreiben | Hinweis |
| ---- | ---- | ---- | ---- |
| Brennpunktliste, Gesamtzahl, Zustand Bearbeitet | Brennpunkte und Maßnahmen, Lesesicht | lesen | Übernahme in die offene Liste nur zu den Zeitpunkten aus K8 |
| Titel, Beleg, Katalog als fertige Kommandos, Verweise, Hinweis „Ohne eigenen Nachweis“ | Brennpunkte und Maßnahmen, Lesesicht | lesen | je Snapshot |
| Annehmbarkeit je Feld | Kern, `KommandoPort.kommando_pruefen` | lesen (wirkungsfrei) | beim Öffnen und bei neuer Snapshot-ID (17 Regel 9) |
| Stufe, „lohnt ab“, Zustand des Laufs je Kandidat | Prognose | lesen | 17 liefert die nicht gesperrten Kandidaten in Anzeigereihenfolge (17 Regel 14) |
| `verdraengt_bei_naechstem_eingriff`, Hinweistext | Nachweis über `LesesichtPort` | lesen | nur bei Wahl |
| Zustand des Kerns und Grund | Kern, `LesesichtPort.kern_status()` | lesen | „Netz holt auf“ |
| Antwort auf ein Kommando | Kern | lesen | angenommen, Grund, `nicht_gesichert` |
| gewähltes Feld | 17 | eigener Zustand | nur im offenen Sheet; über Besuche nicht gemerkt |
| Bildbreite, Safe Area | Host | lesen | entscheidet `zeile_h` 60 oder 80 |
| bestätigte Maßnahme | Kern, `KommandoPort.kommando_senden` | **schreiben** (ein Kommando) | `takt_setzen`, `schiffszahl_setzen` oder `grundsatz_setzen`; die Eingriffs-ID vergibt der Kern |

---

## Events Fired

| Aktion des Spielers | Signal | Daten |
| ---- | ---- | ---- |
| Tipp auf Listeneintrag, „Hafen ansehen“, Verweis | „Sheet geöffnet“ (17, Audio) | welche Oberfläche |
| Wahl, Aufheben, Wechsel | Kandidaten an die Prognose; Vorschau an die Karte | Kandidat |
| „Maßnahme bestätigen“ | Kommando an den Kern | fertiges Kommando aus dem Katalog |
| Schließen, Kartentreffer | Ende des Fokus an die Karte; der Lauf ist verworfen | – |

Keine Analytik im MVP. Die Test-Messung zählt Eingriffe über das Log des Kerns, nicht über Tipps. Kein Ton (9 Audio).

---

## Transitions & Animations

| Übergang | Dauer und Kurve | Reduzierte Bewegung |
| ---- | ---- | ---- |
| Liste öffnet | 200 ms von unten, ease-out | sofort |
| Sheet öffnet, Fokus | erstes Bild höchstens 100 ms nach dem Tipp; Fokus 200 ms (9 Game Feel) | sofort |
| Stapel rückt nach (Verweis, Hafen) | wie Öffnen, 200 ms; das neue Sheet ersetzt das alte (Kurve und Ablauf nicht in 17 festgelegt, Vorschlag) | sofort |
| Schließen, Ziehen über `zieh_zu` | 150 ms nach unten | sofort |
| Ziehen unter `zieh_zu`, Loslassen | 150 ms ease-out zurück, ohne Überschießen | sofort |
| Wahl, Aufheben | ohne Übergang | – |
| Prognose: „wird gerechnet“ → Stufe, Stufenwechsel, „vorläufig“ entfällt | ohne Übergang (10) | – |
| Druckzustand → „Wird gesichert“ → „Maßnahme gesetzt“ | ohne Übergang | – |
| Gelöst, Keine Maßnahme, Abgelehnt | ohne Übergang, ohne Bewegung (K3) | – |
| Neuer Eintrag in der Liste | ohne Übergang, nur zu den Zeitpunkten aus K8 | – |

Kein Federn, kein Pulsieren, kein Spinner, kein Tipp-Echo (17 Game Feel). Die Feldhöhe ändert sich im offenen Sheet nie (K10).

---

## Input Method Completeness Checklist

Mockup: `design/ux/mockups/brennpunkt-block4.png`. Unterstützt ist nur Touch, wie `hauptbildschirm.md`. Tastatur, Gamepad und Maus entfallen.

**Touch**

- [x] Jedes bedienbare Element liegt unter `daumen_oben` und ist mit einem Finger erreichbar: Listeneinträge, „Hafen ansehen“, Felder, Verweis-Knopf, Primärknopf (17 Regel 1). Darüber liegen nur Lesezeilen, Griff und „‹ Zurück“.
- [x] Jedes Ziel misst mindestens 44 × 44 dp: Listeneintrag 60 dp hoch, Feld 56 oder 76 dp, Knöpfe 48 dp, „‹ Zurück“ 44 × 44.
- [x] Der Druckzustand ist sichtbar, solange der Finger liegt; Loslassen außerhalb ist kein Tipp.
- [x] Eine Maßnahme braucht zwei Tipps (wählen, bestätigen); kein Feld sendet beim ersten Tipp.
- [x] Schließen geht auf drei Wegen: Griff ziehen, Tipp auf die Karte, Systemgeste.
- [x] Während Senden verfallen alle Tipps.
- [ ] Systemgeste Zurück: Verhalten steht fest, die Technik im Web-Export nicht (17 OQ-2). Siehe `hauptbildschirm.md`, HB-OQ-5.

---

## Accessibility

Grundlage: Stufe Standard, Touch-Zuschnitt (`design/accessibility-requirements.md`, BF1; HB-OQ-2 erledigt).

| Punkt | Umsetzung hier | Prüfung |
| ---- | ---- | ---- |
| Trefferflächen | mindestens 44 × 44 dp (Checkliste) | Mockup |
| Textkontrast ≥ 4,5:1 auf Petrol-Hoch `#184C58` | Knochenweiß (Titel, Feldname, Prognose-Wörter, Grund bei Ablehnung) 7,51:1; Knochen-Zwei (Beleg, „wird gerechnet“, „vorläufig“, „keine Prognose“, Grund gesperrt, Folgezeile) 5,25:1; Petrol-Grund auf Knochenweiß (Primärknopf) 10,51:1; Petrol-Grund auf Knochen-Zwei (Druckzustand) 7,35:1 | per Skript nach WCAG gerechnet, 2026-12-07 |
| Nicht-Text ≥ 3:1 | Messing-Muster 4,29:1; Umriss gewählt 7,51:1, Umriss Feld 5,25:1; Raute Zinnober 2,54:1, ihr Knochenweiß-Rand 7,51:1 | ebenso |
| Inaktive Elemente | Name eines gesperrten Felds und gesperrter Primärknopf mit 40 % Deckkraft 2,53:1; inaktive Bedienelemente sind von WCAG 1.4.3 ausgenommen. Der Grund steht voll lesbar daneben (K6) | – |
| Zustand nie nur über Farbe | gewählt = Umriss 3 dp; gesperrt = 40 % und Grund als Wort; gesetzt = Kerbe und Wort; Plus gleichmäßig, Minus lang-kurz; jeder Zustand hat ein Wort (9, Zugänglichkeit) | Graustufen-Probe im Mockup |
| Prognose ohne Farbe | Das Wort trägt die Bedeutung; das Muster ist Dekoration (10, UI Requirements) | – |
| Reduzierte Bewegung | alle Übergänge springen in den Endzustand; die Prognose animiert nie | Schalter Kontor → „Darstellung“: System (Vorgabe, folgt der Systemeinstellung) / An / Aus (BF3 B) |
| Kein Zeitdruck | ein Brennpunkt läuft nie ab; keine Zeitgrenze für eine Wahl (9 Game Feel) | – |
| Screenreader | im MVP nicht vorgesehen; ausgelesen würde die Zeile als Wörter (10) | HB-OQ-9 |

---

## Localization Considerations

- **Quelltext Deutsch.** Texte gehören den Fachsystemen: `bm_*` (9), Wörter der Prognose (10), Gründe der besitzenden Systeme, Text des Kerns. Diese Spec führt keinen eigenen Schlüssel ein.
- **Layout-kritisch, HOHE PRIORITÄT: die Prognose-Zeile.** Ihre längste Wortform bestimmt die Feldhöhe (K10). Je Sprache misst 17 beim Öffnen die längste mögliche Zeile („Plus · mittel · lohnt ab einem halben Tag · vorläufig“, deutsch 323 dp). Eine Sprache mit +40 % braucht auf jedem Gerät `zeile_h` 80. Passt die Zeile auch in zwei Zeilen nicht, ist das ein Fehler der Übersetzung, kein Fall des Layouts (Open Questions).
- **Feldname.** Deutsch passt auf allen Fixtures in Zeile 1. Ein zu langer Name (Übersetzung) zählt wie eine zu lange Prognose-Zeile: das Feld wird dreizeilig, gekürzt wird nie (K11).
- **Titel.** Bricht in die zweite Zeile um („Rotterdam · Engpass · Kai und Umstieg“, 320 dp); erst eine dritte Zeile wird mit „…“ gekürzt.
- **Knopftexte.** Brechen im Knopf um (K9).
- **Lesezeilen** (Beleg, Hinweise, „Hier klemmt nichts mehr.“) brechen um; der Kopf wächst oder scrollt (Layout Zones).
- **Zahlen.** N in „und N weitere“ und in `bm_ohne_nachweis` ist eine Ziffer; die Schlüssel brauchen Einzahl und Mehrzahl.

---

## Acceptance Criteria

Fixtures wie in 17 (`EO_REF`, `EO_SE`, `EO_KLEIN`, `FAKE_LS`, `FAKE_KERN`, `Stufen-Double`, `BM_R`, `FAKE_KARTE`). UI-Prüfungen mit Playwright im Web-Build; Belege nach `production/qa/evidence/`.

- [ ] **BP-1 (Öffnen)** Ein Tipp auf einen Listeneintrag zeigt das erste Bild des Sheets höchstens 100 ms später; der Fokus der Karte ist nach 200 ms fertig.
- [ ] **BP-2 (Maße)** Auf `EO_REF` liegt das Sheet von `BM_R` mit „Hafen ansehen“ bei `sheet_oben` 426 ± 0,5 dp, `daumen_oben` 506, Felder 56 dp hoch. Auf `EO_SE` und `EO_KLEIN` sind die Felder 76 dp hoch, `daumen_oben` 303 beziehungsweise 204. Kein Bedienelement liegt über `daumen_oben`.
- [ ] **BP-3 (Feldhöhe fest)** Wechselt die Prognose-Zeile eines Felds von „wird gerechnet“ über „Plus · groß · lohnt ab morgen · vorläufig“ zu „Plus · groß · lohnt ab morgen“, ändert sich die Höhe keines Felds und die Lage des Primärknopfs nicht.
- [ ] **BP-4 (Wahl)** Ein Tipp auf „Kurz laden“ gibt dem Feld einen Umriss von 3 dp in Knochenweiß ohne Füllung und gibt den Primärknopf frei; ein zweiter Tipp hebt beides auf. `FAKE_KERN` hat kein Kommando erhalten.
- [ ] **BP-5 (Senden)** Mit `FAKE_KERN` 300 ms und „angenommen“: Druckzustand bis 100 ms, dann Umriss mit „Wird gesichert“, danach „Maßnahme gesetzt“ mit Kerbe am Feld; das Sheet bleibt offen, die Wahl ist aufgehoben. Mit 50 ms erscheint „Wird gesichert“ nie.
- [ ] **BP-6 (Abgelehnt)** Mit Antwort „Grund“ steht der Grund in Zeile 2 des gewählten Felds in Knochenweiß, die Wahl bleibt, kein Element bewegt sich (zwei Screenshots im Abstand von 200 ms sind gleich).
- [ ] **BP-7 (gesperrt)** Lehnt `kommando_pruefen` „1 Schiff mehr“ mit `zu_wenig_schiffe` ab, steht das Feld mit Name 40 %, „Kein freies Schiff“ in voller Deckkraft und ohne Muster; ein Tipp darauf wählt nichts. Mit „Kai bauen“ heißt der Verweis-Knopf „Investieren ›“.
- [ ] **BP-8 (Hinweise)** Bei erreichter Grenze steht „Ohne eigenen Nachweis: …“ als unterste Lesezeile des Kopfs über `daumen_oben`; der Daumenbereich ändert sich nicht.
- [ ] **BP-9 (Nicht Live)** Schaltet `FAKE_KERN` auf nicht Live, trägt der Primärknopf „Netz holt auf“ und ist gesperrt; Wahl bleibt; die Felder zeigen „wird gerechnet“.
- [ ] **BP-10 (Sonderfälle)** Entfernt `FAKE_LS` den Brennpunkt, steht „Hier klemmt nichts mehr.“, alle Bedienelemente sind auf 40 % und ohne Wirkung. Ohne annehmbaren Kandidaten steht „Hier hilft gerade keine Maßnahme.“, keine Felder, Verweis bedienbar.
- [ ] **BP-11 (Liste)** Mit 5 gemeldeten Brennpunkten zeigt die Liste 3 Einträge und „und 2 weitere“; nur Engpässe tragen die Raute. Ein bearbeiteter Eintrag zeigt Kerbe und „Maßnahme gesetzt“ in Zeile 2 und behält seinen Platz. Ein neuer Brennpunkt erscheint in der offenen Liste erst nach Schließen eines Sheets (K8).
- [ ] **BP-12 (Knopf, Text)** Auf `EO_KLEIN` steht „Maßnahme bestätigen“ ungekürzt in zwei Zeilen im 48-dp-Knopf, Schrift 15 dp. Kein Text des Sheets ist kleiner als 12 dp.
- [ ] **BP-13 (Farbe)** In einem Graustufen-Screenshot sind gewählt, gesperrt, gesetzt, Plus und Minus unterscheidbar.
- [ ] **BP-14 (Belege)** Screenshots `bp-liste.png`, `bp-liste-leer.png`, `bp-sheet.png`, `bp-gewaehlt.png`, `bp-senden.png`, `bp-gesetzt.png`, `bp-gesperrt.png`, `bp-nicht-live.png`, `bp-geloest.png`, `bp-klein.png` liegen in `production/qa/evidence/`.

---

## Open Questions

| Nr. | Frage | Besitzer | Klären bis |
| ---- | ---- | ---- | ---- |
| BP-OQ-1 | Nachzüge in den GDDs aus K1–K11 und L1 (siehe unten). Diese Spec ändert keine GDD. | Nutzer, `game-designer` | vor `/create-epics` |
| BP-OQ-2 | Gilt die Feldhöhe nach Bildbreite (`zeile_h` 60/80) für alle Oberflächen mit Feldern? | `ux-designer` | Specs `panels`, `kontor` |
| BP-OQ-3 | 320 × 568: Über dem Sheet eines Hafens bleiben 80 dp Karte. Bleibt der Fokus sichtbar (Karte, `auto_versatz`)? | Karte, `ux-designer` | vor `/create-epics` |
| BP-OQ-4 | Schriftfamilie offen; die Messungen (323 dp, 158 dp, 320 dp) mit der endgültigen Schrift wiederholen. | `art-director` (HB-OQ-3) | vor dem ersten UI-Spike |
| BP-OQ-5 | Reihenfolge, wenn N18-Warnung und „Ohne eigenen Nachweis“ zugleich stehen. | `ux-designer` | vor `/ux-review` |
| BP-OQ-6 | Wortlaut des Kerns bei `nicht_gesichert` am Knopf (Länge, Sprachschlüssel). | Simulationskern | vor `/create-epics` |
| BP-OQ-7 | Was gilt, wenn eine Übersetzung der Prognose-Zeile auch in zwei Zeilen nicht passt? | Lokalisierung (System 25) | mit System 25 |
| BP-OQ-8 | Druckzustand eines Listeneintrags und Dauer des Nachrückens im Stapel: in 17 nicht festgelegt, hier Vorschlag. | `ux-designer`, 17 | vor `/ux-review` |
| BP-OQ-9 | Muster dieser Spec für die Pattern-Bibliothek: Feld (zweizeilig, gewählt, gesperrt, gesetzt), Prognose-Zeile, Folgezeile. | `ux-designer` (HB-OQ-8) | nach den sechs Specs |

**Bereits entschieden (Nutzer, 2026-12-06 und 2026-12-07):**

- **K1–K3, Ablauf beim Bestätigen.** Brennpunkte und Maßnahmen (Visual/Audio, Game Feel) lässt das Sheet nach der Annahme zufahren, zeigt „Wird gesichert“ ab 150 ms und versetzt den Knopf bei Ablehnung um ±3 dp. 17 (Regel 11, Visual/Audio, Game Feel, AC-16) lässt das Sheet offen mit „Maßnahme gesetzt“, zeigt den Text ab `sichern_verzug_ms` 100 ms und bewegt nichts. Entscheidung: **17 gilt.** Nachzug für Brennpunkte und Maßnahmen.
- **K7, Brennpunkt verschwindet bei offenem Sheet.** Brennpunkte und Maßnahmen (Edge Cases): Maßnahmen bleiben wählbar. 17 (Edge Cases, AC-27): Felder, Verweise und Primärknopf gesperrt, „Hier klemmt nichts mehr.“ Entscheidung: **17 gilt.** Nachzug für Brennpunkte und Maßnahmen.
- **K8, neuer Brennpunkt bei offener Liste.** 17 (Edge Cases): Die Liste übernimmt ihn beim nächsten Snapshot. Brennpunkte und Maßnahmen (Edge Cases): erst beim Öffnen der Liste, beim Schließen eines Sheets und nach einer angenommenen Maßnahme, damit nichts unter dem Daumen springt. Entscheidung: **Brennpunkte und Maßnahmen gilt.** Nachzug für 17 Edge Cases.
- **L1, Feldform (2026-12-07).** Maßnahmen-Felder sind immer zweizeilig, `zeile_h` 60 (auf schmalen Bildern 80, K10); „vorläufig“ steht als „ · vorläufig“ am Ende der Prognose-Zeile. Nachzug für 17: Regel 16 (zweite Zeile „vorläufig“), Beispiele der Formeln `daumen_oben` und `sheet_oben`.
- **K4, Wahl (2026-12-07).** 17 Regel 10 und Brennpunkte und Maßnahmen sagen „gefüllt“, 17 Visual/Audio „Umriss 3 dp“. Entscheidung: **Umriss 3 dp Knochenweiß, keine Füllung.** Nachzug für 17 Regel 10 und Brennpunkte und Maßnahmen.
- **K5, Ort „Ohne eigenen Nachweis“ (2026-12-07).** Brennpunkte und Maßnahmen (Visual/Audio) will eine Zeile über dem Knopf. Entscheidung: **unterste Lesezeile des Kopfs**, wie die N18-Warnung (17 Regel 10). Nachzug für Brennpunkte und Maßnahmen.
- **K6, gesperrtes Feld (2026-12-07).** Brennpunkte und Maßnahmen: Knochen-Zwei ohne Muster, Verweis im Eintrag. 17: Deckkraft 40 %, Grund rechts. Entscheidung: **Name 40 %, Grund voll in Knochen-Zwei, kein Muster, Verweis in der Knopfzeile.** Nachzug für beide GDDs.
- **K9, Knopftext (2026-12-07).** Passt ein Knopftext nicht in den halbbreiten Knopf, bricht er im Knopf um. Nachzug für 17 Edge Cases.
- **K10, Länge der Prognose-Zeile (2026-12-07).** Feldhöhe je Bildbreite fest: 60, oder 80, wenn die längste Wortform nicht in Zeile 2 passt. Nachzug für 17 (Output Range von `daumen_h`).
- **K11, langer Feldname (2026-12-07).** Passt ein Feldname nicht in Zeile 1, wird das Feld dreizeilig wie bei K10 (`zeile_h` 80 für alle Felder des Sheets); gekürzt wird nie. Nachzug für 17 Regel 16.
