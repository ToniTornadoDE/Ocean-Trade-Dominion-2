# UX Spec: Kontor

> **Status**: Approved (freigegeben vom Nutzer am 2026-12-14)
> **Author**: Nutzer + Claude (`/ux-design`, `ux-designer`-Linse; Lean-Modus)
> **Last Updated**: 2026-12-24 („Einstieg wiederholen“ zeigt den Rückblick der Eröffnung statt der Schritte ab 1: Navigation, Interaction Map, Events; Entscheidung des Nutzers 2026-12-24, neuer Einstieg); zuvor 2026-12-23 (zehnter Kontor-Eintrag „Was ist neu“ nach Einstieg Regel 14; die Mockups `kontor-block1.png` bis `-block3.png` zeigen noch 9 Einträge; Entscheidung des Nutzers 2026-12-23); zuvor 2026-12-14 (Freigabe durch den Nutzer: neunter Kontor-Eintrag „Spielstand“ ausdrücklich genannt; Feld im Darstellung-Sheet 80 dp auf allen Bildern; Wortlaut des Dispo-Bands auf Wirtschaft und Abrechnung verwiesen; Petrol-Pille „Weiter“ und Platzhalter-Schrift als Klarstellungen); zuvor 2026-12-10 (OQ-PJ-7 aus `design/player-journey.md`: Journey Phase(s) und Player Context auf die Journey-Map verwiesen und abgeglichen); zuvor 2026-12-09 (Entscheidung des Nutzers 2026-12-09: Systemgeste im Bogen der Folge wirkt wie Griff und „Weiter“ (UR18, KZ4); KO-OQ-7, KO-OQ-9 und KO-OQ-11 erledigt); zuvor 2026-12-09 (UX-Review: UR2–UR4, Darstellung-Zustände; Feld „Bewegung reduzieren“, zweizeiliger Chip-Betrag, Geräte-Speicher ohne Schreibrecht; veraltete Verweise auf 17 nachgezogen); zuvor 2026-12-08 (Nachzug aus `design/accessibility-requirements.md`: Eintrag und Sheet „Darstellung“, BF3 B; Kredit und Tilgen schließen zur Herkunft, KZ1; Zugänglichkeitsstufe festgelegt)
> **Journey Phase(s)**: jeder Besuch: nach den Brennpunkten oder wenn die Kasse auffällt; der Abrechnungsbogen nach einem Stichtag in der Folge (`design/player-journey.md`, Phasen 2 „Orientierung“ bis 5 „Gewohnheit“)
> **Platform Target**: wie `design/ux/hauptbildschirm.md`: Web-Export für iPhone Safari, nur Hochformat, nur Touch mit einem Finger
> **Template**: UX Spec
> **Quellen**: `design/gdd/entscheidungs-oberflaeche.md` (17), `design/gdd/wirtschaft-und-abrechnung.md`, `design/gdd/engpass-und-grundsaetze.md`, `design/gdd/prognose.md`, `design/gdd/zeitraffer-rueckkehr-logbuch.md`, `design/gdd/einstieg.md`, `design/art/art-bible.md`
> **Mockups**: `design/ux/mockups/kontor-*.png`
> **Baut auf**: `design/ux/hauptbildschirm.md` (Leiste, Zonen, Folge), `design/ux/brennpunkt.md` (Feld, Prognose-Zeile, Feldhöhe, Knopftext), `design/ux/panels.md` (Stufen-Chips, scrollende Liste, Bestätigungsstreifen)

Diese Spec deckt sieben Oberflächen ab: Kontor, Abrechnungsbogen, Kredit-Sheet, Tilgen-Sheet, Grundsätze-Blatt, Darstellung-Sheet und Dispo-Band (17 Regeln 8, 13, 18, 22, 24). Inhalte und Wortlaute gehören den Fachsystemen; diese Spec legt Form, Ort und Ablauf fest.

---

## Purpose & Player Need

**Kontor.** Der Spieler will wissen: *Wie steht die Kasse, wann ist der nächste Stichtag, und wo geht es zu Geld, Regeln und Spielstand?* Der Kopf trägt Kasse, nächsten Stichtag und, wenn nötig, das Dispo-Band; die Liste führt weiter. Das Kontor sendet kein Kommando (17 Regel 8).

**Abrechnungsbogen.** Der Spieler will wissen: *Was hat die Reederei seit dem letzten Mal verdient, und wohin geht der Trend?* Kasse, Saldo seit dem letzten Besuch, Erlöse, Betrieb, Zinsen, Tilgung, offene Schuld und der Verlauf der gehaltenen Perioden (Wirtschaft und Abrechnung, UI Requirements). Von hier geht es zu Investieren und Kredit.

**Kredit-Sheet, Tilgen-Sheet.** Der Spieler will Geld leihen oder zurückzahlen, ohne zu tippen: je ein Feld aus vier Stufen-Chips (25, 50, 75, 100 %), keine Tastatur (17 Regel 13).

**Grundsätze-Blatt.** Der Spieler will festlegen, wie seine Reederei sich am Kai, beim Laden und bei Stau verhält. Ein Wechsel ist eine Maßnahme mit Prognose (Engpass und Grundsätze, Brennpunkte und Maßnahmen).

**Darstellung-Sheet.** Der Spieler will Bewegung reduzieren können, unabhängig von der Systemeinstellung: ein Feld „Bewegung reduzieren“ mit System / An / Aus, wirkt sofort, nur auf diesem Gerät, kein Kommando (17 Regel 24, BF3 B).

**Dispo-Band.** Der Spieler soll sachlich erfahren, dass die Kasse unter null ist und was das bedeutet, ohne Schuldton (Wirtschaft und Abrechnung).

Ohne diese Oberflächen hätte der Spieler keinen Ort für Geld und Regeln seiner Reederei; die Brennpunkte zeigten nur einzelne Stellen des Netzes.

---

## Player Context on Arrival

- **Kontor:** freiwillig, aus der Leiste. Meist nach den Brennpunkten oder wenn die Kasse auffällt. Neugier oder Planung, kein Zeitdruck (Säule 4).
- **Abrechnungsbogen:** geschickt, in der Folge nach dem Zeitraffer, wenn nach `neu_ab_s` mindestens ein Stichtag lag (17 Regel 18). Der Spieler will das Ergebnis sehen, bevor er weitermacht. Sonst freiwillig über den Kontor-Eintrag „Abrechnung“.
- **Kredit, Tilgen:** freiwillig, aus Kontor oder Bogen; oft nach einer schwachen Periode oder vor einem Kauf.
- **Grundsätze-Blatt:** freiwillig aus dem Kontor oder aus dem Hafen-Panel („Kurz laden einstellen“), dann mit einem Engpass vor Augen.

*Journey:* Der erste Abrechnungsbogen ist ein Critical Moment in Phase 2 „Orientierung“, mit einer Ankunft, die interessiert, aber noch ohne Aufgabe ist, und dem Ziel „besonnener Stolz am Kontortisch“; das Grundsätze-Blatt gehört zu Phase 4 „Tiefenentdeckung“ (OQ-PJ-5), der Bogen in Phase 5 „Gewohnheit“ zur täglichen Neugier auf die Abrechnung (`design/player-journey.md`, Phasen 2, 4 und 5, Critical Moments „Erster Abrechnungsbogen“ und „Erster Grundsatz-Wechsel als Maßnahme“).

---

## Navigation Position

- Leiste → **Kontor (Ebene 1)** → Abrechnungsbogen, Investieren, Grundsätze-Blatt, Kredit, Tilgen, Darstellung, Was ist neu oder Menü Spielstand (Ebene 2).
- Kontor → „Logbuch“ → das Blatt von 16 mit Filter „Alle“ ersetzt den Stapel (17 Regel 8; KO9).
- Kontor → „Einstieg wiederholen“ → der Stapel schließt, der Einstieg zeigt den Rückblick der Eröffnung, Szenen E2 bis E4, im Tab mit Speicher danach E5 (Einstieg Regel 13) (Entscheidung des Nutzers 2026-12-24, neuer Einstieg).
- Folge nach dem Zeitraffer → **Abrechnungsbogen (Ebene 1)** → „Weiter“ → Brennpunktliste; „Investieren“, „Kredit“ → Ebene 2.
- Hafen-Panel → „Kurz laden einstellen“ → **Grundsätze-Blatt (Ebene 2)**, Reiter Bei Stau.

Mockup: `design/ux/mockups/kontor-block1.png` (Stand 2026-12-09: 9 Einträge mit „Darstellung“, „5 weitere“, Kredit schließt nach der Annahme zur Herkunft, KZ1; die frühere Errata zu Block 1 ist behoben).

---

## Entry & Exit Points

**Eingänge**

| Oberfläche | Von | Auslöser | Hinweis |
| ---- | ---- | ---- | ---- |
| Kontor | Leiste | Pille „Kontor“ | Ebene 1 |
| Abrechnungsbogen | Folge | Ende der Rückkehr, mindestens ein Stichtag seit `neu_ab_s` | Ebene 1, mit „Weiter“ (17 Regel 18) |
| Abrechnungsbogen | Kontor | Eintrag „Abrechnung“ | Ebene 2, ohne „Weiter“ (KO5) |
| Kredit-Sheet | Kontor, Abrechnungsbogen | Eintrag „Kredit“ bzw. Knopf „Kredit“ | Ebene 2 |
| Tilgen-Sheet | Kontor, Abrechnungsbogen | Eintrag „Tilgen“ (nur bei offener Schuld) | Ebene 2 (KO8; 17 Regel 8, Wirtschaft und Abrechnung, UI Requirements) |
| Grundsätze-Blatt | Kontor | Eintrag „Grundsätze der Reederei“ | Ebene 2, Reiter Am Kai (Vorschlag) |
| Grundsätze-Blatt | Hafen-Panel | „Kurz laden einstellen“ | Ebene 2, Reiter Bei Stau |
| Darstellung-Sheet | Kontor | Eintrag „Darstellung“ | Ebene 2 (BF3 B) |
| Dispo-Band | – | Kasse unter null | steht im Kopf von Kontor und Bogen, nie über der Karte (17 Regel 22) |
| alle | Ebene 2 darüber | „‹ Zurück“ | – |

**Ausgänge**

| Von | Nach | Auslöser | Hinweis |
| ---- | ---- | ---- | ---- |
| Kontor | Ebene 2 (Bogen, Investieren, Grundsätze, Kredit, Tilgen, Darstellung, Was ist neu, Spielstand) | Listeneintrag | – |
| Kontor | Logbuch-Blatt von 16 | „Logbuch“ | ersetzt den Stapel |
| Kontor | Einstieg, Rückblick | „Einstieg wiederholen“ | schließt den Stapel |
| Abrechnungsbogen (Folge) | Brennpunktliste oder Ruhe | „Weiter“, Griff, Systemgeste | 17 Regel 18, KZ4, UR18 |
| Abrechnungsbogen | Investieren-Blatt, Kredit-Sheet, Tilgen-Sheet (Ebene 2) | „Investieren“, „Kredit“, „Tilgen“ (nur bei offener Schuld) | Spec `investieren`; KO8 |
| Kredit-Sheet | Herkunft (Kontor oder Bogen) | Primärknopf, angenommen | **sendet `kredit_aufnehmen`**; das Sheet schließt zur Herkunft (KZ1) |
| Tilgen-Sheet | Herkunft (Kontor oder Bogen) | Primärknopf, angenommen | **sendet `kredit_tilgen`**; das Sheet schließt zur Herkunft (KZ1) |
| Grundsätze-Blatt | bleibt | „Grundsatz setzen“, angenommen | **sendet `grundsatz_setzen`** |
| alle | Hauptbildschirm | Griff ziehen, Kartentreffer „leer“, Systemgeste in Ebene 1 | eine Wahl ist verworfen, nichts gesendet; der Bogen der Folge am Griff oder per Systemgeste wie „Weiter“ (KZ4, UR18) |
| alle | anderes Panel oder Sheet | Kartentreffer | ersetzt den Stapel |

Unumkehrbar ist hier nichts: Ein Kredit lässt sich tilgen, ein Grundsatz zurückstellen. Darum gibt es keinen Bestätigungsstreifen (17 Regel 7); jedes Kommando braucht zwei Tipps (wählen, bestätigen).

---

## Layout Specification

Mockup: `design/ux/mockups/kontor-block2.png` (Stand 2026-12-09: 9 Einträge, Kopf von Kredit und Tilgen endet an `daumen_oben`). Kontor, Kredit, Tilgen, Grundsätze-Blatt und Darstellung sind Sheets nach 17 (Formeln `sheet_oben`, `daumen_oben`); der Abrechnungsbogen ist ein Bogen ab `bogen_oben`. Es gelten aus `brennpunkt.md`: Feld, Prognose-Zeile, Feldhöhe nach Bildbreite (K10), Knopftext (K9); aus `panels.md`: Stufen-Chips, scrollender Kopf, scrollende Liste. Entschieden vom Nutzer am 2026-12-07: Bogen A („Weiter“ allein), Reiter unter `daumen_oben` (R B), Satz zur Folge im Kopf (F).

### ASCII Wireframe

**Kontor (Referenz 390 × 844)**

```
├──────────── ═ ───────────────┤ sheet_oben 463,7
│ Kontor                       │ Titel 44
│ Kasse 141 002 · Stichtag …   │ Lesezeilen 18
│ Schuld 33 702                │
│ ┌ ! Kasse unter null. … ┐    │ Dispo-Band, nur im Dispo
╞══════════════════════════════╡ daumen_oben 555,7
│ Abrechnung · Stichtag …    › │ Liste, Einträge 48, scrollt
│ Logbuch                    › │
│ Investieren                › │
│ Grundsätze · Bei Stau: …   › │
│ … scrollt · 6 weitere        │
└──────────────────────────────┘
```

**Abrechnungsbogen (Folge)**

```
│ Karte (Einsatz)              │
├══════════════════════════════┤ bogen_oben 231
│▌ Abrechnung    Stichtag 06:00│ Petrol-Kopf 44, Hausfarben-Kennung
│ Kasse               141 002  │ Zeilen und Verlauf,
│ seit letztem Besuch  +5 002  │ scrollen bis daumen_oben
│ … Erlöse, Betrieb, Zinsen …  │
│ ▆ ▇ ▢ ▆ ▇ ▅ ▇  Verlauf       │
╞══════════════════════════════╡ daumen_oben 555,7
│ Investieren                › │ Einträge 48
│ Kredit · frei 36 000       › │
│ Tilgen · offen 33 702      › │ nur bei offener Schuld
│ [         Weiter         ]   │ nur in der Folge
└──────────────────────────────┘
```

**Grundsätze-Blatt**

```
├──────────── ═ ───────────────┤
│ ‹ Zurück  Grundsätze …       │
│ Kurz laden: Warten weitere … │ Satz zur Folge (F)
│ Feste Regeln: Umsteige-…     │
╞══════════════════════════════╡ daumen_oben 510
│ (Am Kai)(Beim Laden)(Bei Stau)│ Reiter 56 (R B)
│ ╭ Voll laden · gilt jetzt  ╮ │ Wahlen als Felder, 60/80
│ ╭ Kurz laden · 60 TEU      ╮ │
│ ╰ ┅ Plus · klein · …       ╯ │
│ (frei)                       │ Platz für die dritte Wahl
│ [   Grundsatz setzen     ]   │
└──────────────────────────────┘
```

**Darstellung-Sheet (Referenz 390 × 844)**

```
├──────────── ═ ───────────────┤
│ ‹ Zurück  Darstellung        │ Titel 44
╞══════════════════════════════╡ daumen_oben 555,7
│ Bewegung reduzieren          │ Feld 80 auf allen Bildern: Name 18
│                              │ + Segmente 44 + Abstand
│ (▓System▓)(  An  )(  Aus  )  │ Segmente 44 (E9), gewählt gefüllt
│ Textgröße                    │ Feld 80, nur wenn die Systemgröße
│ (100)(115)(130)(150)(175)(200)│ nicht lesbar ist (17 Regel 25);
│                              │ Stufen-Chips 52 (E4)
│ Gilt nur auf diesem Gerät.   │ Lesezeile für beide Felder; ohne Speicher:
└──────────────────────────────┘ „Gilt nur bis zum Neuladen.“
```

**Kredit, Tilgen:** Kopf mit Lesezeilen, darunter ein Feld aus vier Stufen-Chips (68 dp) und der Primärknopf. Ab sieben Stellen steht der Betrag auf 320 × 568 zweizeilig im Chip, ohne Prozentzeile (UR3):

```
│╭───────╮╭───────╮╭───────╮╭───────╮│ 320 × 568, Rahmen 5 000 000
││   1   ││   2   ││   3   ││   5   ││ Millionengruppe
││250 000││500 000││750 000││000 000││ Rest, ganz
│╰───────╯╰───────╯╰───────╯╰───────╯│ keine Prozentzeile
```

Im Kopf steht dann als letzte Lesezeile „Stufen: 25 · 50 · 75 · 100 % des Rahmens“ (UR13).

### Layout Zones

| Oberfläche | Fixture | `daumen_oben` | Herleitung |
| ---- | ---- | ---- | ---- |
| Kontor, Bogen, Kredit, Tilgen | REF 390 × 844 | 555,7 | Drittel 254,3; kein Feld (Kontor, Bogen) bzw. `bedien_h` 68 + 64 = 132 < Drittel (Kredit, Tilgen) |
| | SE 375 × 667 | 451,3 | Drittel 215,7 |
| | 320 × 568 | 385,3 | Drittel 182,7 |
| Darstellung | REF / SE / 320 | 555,7 / 451,3 / 385,3 | `bedien_h` = 1 Feld 80 auf allen drei Bildern (Feldname 18 + Segmente 44 + Abstand; Entscheidung des Nutzers 2026-12-14, KO-OQ-8), keine Knopfzeile; mit der Lesezeile zum Speicherort (18) 98 dp. Mit dem Feld „Textgröße“ (80, nur wenn die Systemgröße nicht lesbar ist; 17 Regel 25) 80 + 80 + 18 = 178 dp. Beides liegt unter dem Drittel 254,3 / 215,7 / 182,7, darum bleibt `daumen_oben` beim Drittel (BF3 B; auf 320 knapp, 4,7 dp Rest) |
| Grundsätze-Blatt | REF | 510 | `bedien_h` = Reiter 56 + 3 · 60 + 64 = 300, nach dem größten Reiter (Am Kai, 3 Wahlen) |
| | SE | 307 | 56 + 3 · 80 + 64 = 360 (K10: längste Prognose-Zeile passt nicht) |
| | 320 | 208 | 360; über dem Sheet mindestens 80 dp Kopf, Karte darüber |

- **320 × 568 ohne Felder.** Es gilt das untere Drittel (182,7, `daumen_oben` 385,3), wie in `brennpunkt.md` und `panels.md`; 17 nennt im Beispiel der Formel und in AC-3 jetzt ebenfalls 385,3 (KO13, erledigt).
- **Kontor.** Kopf 80 dp (Titel 44, zwei Lesezeilen 18) wie 17 AC-5; `sheet_oben` 463,7 auf REF. Mit Dispo-Band wächst der Kopf, das Sheet steigt bis zur Grenze von `sheet_oben`; darüber scrollt der Kopf. Einträge 48 dp (`zeile_h` aus 17); sichtbar 4 und ein angeschnittener (17: 4,96).
- **Abrechnungsbogen.** Oben fest bei `bogen_oben` = `kf_oben` + 160: REF 231, SE und 320 204 (17 Formel `bogen_oben`). Der Petrol-Kopf (44 dp) steht fest; Zeilen und Verlauf scrollen zwischen Kopf und `daumen_oben`. Unter `daumen_oben` liegen die Einträge (Investieren, Kredit, Tilgen nur bei offener Schuld) und in der Folge die Knopfzeile mit „Weiter“. Auf 320 sind 3 · 48 + 64 = 208 > 182,7: die Liste scrollt, „Weiter“ steht fest.
- **Kredit, Tilgen.** Ein Feld aus vier Stufen-Chips (Chips 52, Feld 68), keine Prognose-Zeile (17 Regel 16), Knopfzeile 64. Auf 320 × 568 (Chip innen etwa 63 dp) passen bei 15 dp höchstens sechs Stellen. Hat ein Betrag des Felds sieben oder mehr Stellen, stehen alle vier Beträge zweizeilig: Zeile 1 die Millionengruppe („1“), Zeile 2 der Rest („250 000“); der Betrag bleibt ganz, die Prozentzeile entfällt in diesem Feld, die Chip-Höhe bleibt 52 (UR3, Nutzerentscheidung 2026-12-09). Damit die Stufe nicht nur über die Lage des Chips lesbar ist, zeigt der Kopf dann als letzte Lesezeile „Stufen: 25 · 50 · 75 · 100 % des Rahmens“ (UR13, Entscheidung des Nutzers 2026-12-09); mit Prozentzeile im Chip entfällt diese Lesezeile.
- **Darstellung.** Kopf mit Titel; unter `daumen_oben` ein Feld „Bewegung reduzieren“ mit drei Segmenten (E9), darunter die Lesezeile zum Speicherort. Keine Knopfzeile. Das Feld misst auf allen drei Bildern 80 dp: Feldname 18 und Segmente 44 ergeben 62 dp und passen nicht in 60 (Befund aus KO-OQ-8). Die Ausnahme gilt nur für dieses Feld; `zeile_h` aus 17 Regel 16 bleibt für alle anderen Felder 60 bzw. 80 (Grundsätze-Blatt, Nach dem Schiffskauf). Das Mockup `kontor-darstellung.png` zeigt noch die Höhe 60.
- **Darstellung, Feld „Textgröße“ (17 Regel 25, Entscheidung des Nutzers 2026-12-14).** Kann das Spiel die Textgröße des Systems nicht auslesen (iOS im Web), steht direkt unter „Bewegung reduzieren“ ein zweites Feld „Textgröße“ als Stufen-Wahl: Stufen-Chips (E4, 52 dp) mit den Stufen aus `textgroesse_stufen` (Startwert 100, 115, 130, 150, 175, 200 %). Feldhöhe 80 auf allen Bildern (Name 18 + Chips 52 + Abstand). Sechs Chips in einer Zeile messen auf 320 × 568 je etwa 45 dp breit und halten damit 44 × 44. Die Wahl wirkt sofort, ohne Kommando und ohne Bestätigen, auf alle Schriftrollen und die Textkarte von Einstieg; sie ist eine Geräte-Einstellung wie „Bewegung reduzieren“ (17 Regel 24). Beide Felder teilen die eine Lesezeile darunter: „Gilt nur auf diesem Gerät.“ bzw. „Gilt nur bis zum Neuladen.“ (UR4). Ist die Systemgröße lesbar, fehlt das Feld; das Sheet sieht dann aus wie ohne Regel 25. Die gewählte Stufe ist gefüllt wie ein gewähltes Segment (E9), damit die geltende Größe ohne Umriss-Wahl lesbar ist. Kein Mockup zeigt das Feld bisher.
- **Grundsätze-Blatt.** Reiter als Zeile direkt unter `daumen_oben` (R B; im Daumenbereich, nicht im Kopf). Darunter die Wahlen als Felder (zweizeilig: Name; Prognose-Zeile oder „gilt jetzt“), Höhe 60 oder 80 nach K10. Die Höhe des Daumenbereichs richtet sich nach dem größten Reiter; ein Reiter mit weniger Wahlen lässt den Platz frei, beim Wechsel springt nichts. Der Kopf trägt den Satz zur Folge (F), die festen Regeln und nach einer Annahme „Gilt ab der nächsten Zuweisung.“ (KO2); er scrollt, wenn er nicht passt.

### Component Inventory

| Element | Oberfläche | Form | Quelle |
| ---- | ---- | ---- | ---- |
| Sheet, Griff, Ebene 2 | Kontor, Kredit, Tilgen, Grundsätze, Darstellung | Sheet nach 17 Regel 4 | R1, R2 |
| Kopfzeilen Kasse, Stichtag, Schuld | Kontor | Lesezeilen 18 dp, Nebentext 13 | 17 Regel 8, L1 |
| Dispo-Band | Kontor, Bogen | Umriss-Band mit Icon „!“ und Satz; Knochenweiß im Kontor, Petrol im Bogen; keine Signalfarbe | 17 Visual/Audio, KO6, L5 |
| Kontor-Eintrag | Kontor | 48 dp, Name, Unterzeile mit Stand (Stichtag und Saldo, geltender Grundsatz, freier Rahmen, offene Schuld), › | 17 Regel 8, E1 |
| Bogen-Kopf | Bogen | Petrol-Band 44 dp, Kennung in Hausfarbe, „Abrechnung“, Stichtag rechts; „‹ Zurück“ nur als Ebene 2 | 17 Visual/Audio |
| Bogen-Zeilen | Bogen | Kasse 17 fett, übrige 13; Beträge rechtsbündig, echtes Minus, keine Farbe für Gewinn oder Verlust | Wirtschaft und Abrechnung |
| Verlauf | Bogen | Balken um eine Nulllinie, plus gefüllt Petrol, minus Umriss; bis `perioden_max` 14 | Wirtschaft und Abrechnung |
| Bogen-Einträge | Bogen | Investieren, Kredit, Tilgen als Listeneinträge 48 dp | KO8, KO11, E1 |
| Darstellung-Sheet | Darstellung | Titel „Darstellung“ im Kopf; ein Feld „Bewegung reduzieren“ mit Segment-Schalter System / An / Aus (Segmente 44 dp; gewählt gefüllt Knochenweiß mit Petrol-Grund-Text halbfett wie der Primärknopf, E6), darunter eine Lesezeile „Gilt nur auf diesem Gerät.“ bzw. „Gilt nur bis zum Neuladen.“ (UR4); keine Knopfzeile, kein Kommando | BF3 B, UR2, `interaction-patterns.md` E9 |
| „Weiter“ | Bogen in der Folge | Petrol-Pille volle Breite, Primär, Text Knochenweiß. Bewusste Umkehrung von E6 (Knochenweiß-Fläche mit Petrol-Text): auf dem Papier-Bogen in Knochenweiß wäre eine Knochenweiß-Fläche nicht als Knopf erkennbar; Primär bleibt sie durch Füllung, Breite und Lage | KO7, 17 Regel 18, E6 |
| Stufen-Chips | Kredit, Tilgen | vier Chips 52 dp: Betrag, darunter Prozent; ab sieben Stellen auf 320 × 568 Betrag zweizeilig ohne Prozent (UR3); gewählt Umriss 3 dp; gesperrt 40 % mit Grund als Lesezeile | 17 Regel 13, `panels.md`, E4, L3 |
| Primärknopf | Kredit, Tilgen, Grundsätze | Text des Systems („Kredit aufnehmen“, „Tilgen“, „Grundsatz setzen“); ohne Wahl gesperrt; Senden wie B3 | 17 Regel 10, KO4, E6, B3 |
| Reiter | Grundsätze | drei Pillen 44 dp in einer Zeile; aktiver Reiter gefüllt Knochenweiß (Ansicht, keine Wahl) | R B, R5 |
| Wahl-Feld | Grundsätze | Feld wie `brennpunkt.md`; geltende Wahl: Name 40 %, „gilt jetzt“, nicht wählbar; nach Annahme Kerbe | Engpass und Grundsätze, E3, B4 |

### Information Hierarchy

1. **Kontor:** Kasse, dann Stichtag und Schuld, dann das Dispo-Band; danach die Wege, in der Reihenfolge von 17 Regel 8.
2. **Bogen:** Kasse, Saldo seit dem letzten Besuch, nächster Stichtag; dann die Posten der Periode; dann der Verlauf; dann die Wege und „Weiter“.
3. **Kredit, Tilgen:** wie viel geht (Rahmen bzw. Schuld), was kostet es (Zins, Deckel), dann der Betrag.
4. **Grundsätze:** was die gewählte Wahl bewirkt (Satz zur Folge), welche Wahl gilt, was sie bringt (Prognose).

---

## States & Variants

Mockup: `design/ux/mockups/kontor-block3.png` (Bilder 1 bis 7; Stand 2026-12-09: 9 Einträge, „5 weitere“). Entscheidungen des Nutzers (2026-12-08): KZ1 zurück zur Herkunft, KZ2 Chips gesperrt mit Grund, KZ3 Reiterwechsel verwirft die Wahl, KZ4 Griff wie „Weiter“. Senden, Wird gesichert, Abgelehnt, Nicht gesichert, Nicht Live und Lesesicht fehlt gelten wie in `brennpunkt.md` (States & Variants).

**Kontor**

| Zustand / Variante | Auslöser | Was sich ändert |
| ---- | ---- | ---- |
| Standard | Leiste „Kontor“ | Kopf: Kasse, nächster Stichtag, Schuld; 10 Einträge in dieser Reihenfolge: Abrechnung, Logbuch, Investieren, Grundsätze der Reederei, Kredit, Tilgen, Darstellung, Einstieg wiederholen, Was ist neu (Unterzeile „Version 0.1.0“), Spielstand. „Spielstand“ ist der zehnte und letzte Eintrag (17 Regel 8, Tabelle der Oberflächen, Zeile Kontor; BF3 B) |
| Ohne Schuld | Schuld 0 | „Tilgen“ fehlt, 9 Einträge; Kopfzeile Schuld entfällt |
| Im Dispo | Kasse unter null | Dispo-Band als unterste Lesezeile des Kopfs, Satz in Knochenweiß (KO6) |
| Neuer Stand | Rückkehr aus Kredit oder Tilgen, neuer Snapshot | Kasse, Schuld und Unterzeilen zeigen den neuen Stand, ohne Übergang, ohne Hochzählen (Block 3, Bild 3) |
| Stichtag im Besuch | ein Stichtag fällt in den offenen Besuch | Kopf und Unterzeilen folgen; kein Bogen öffnet von selbst (erst in der nächsten Folge) |

**Abrechnungsbogen**

| Zustand / Variante | Auslöser | Was sich ändert |
| ---- | ---- | ---- |
| In der Folge | Ende der Rückkehr, Stichtag seit `neu_ab_s` | Ebene 1, Knopfzeile „Weiter“ (17 Regel 18) |
| Aus dem Kontor | Eintrag „Abrechnung“ | Ebene 2, „‹ Zurück“ im Petrol-Kopf, keine Knopfzeile |
| 1 · Mehrere Stichtage | mehr als ein Stichtag seit dem letzten Besuch | ein Bogen (17 Edge Cases); Kopf rechts „3 Stichtage · zuletzt 06:00“; Saldo seit letztem Besuch über alle; Posten der letzten Periode (AC-48); Verlauf mit allen gehaltenen Perioden bis `perioden_max` |
| Saldo fehlt | `kasse_neu_ab` fehlt | Zeile „seit letztem Besuch“ entfällt (Zeitraffer, Rückkehr, Logbuch) |
| 2 · Im Dispo | Kasse unter null | Dispo-Band oberste Zeile, Umriss, Satz in Petrol; „Investieren“ bleibt Eintrag mit Grund in der Unterzeile; das Investieren-Blatt sperrt die Käufe (Spec `investieren`) |
| Ohne Schuld | Schuld 0 | Eintrag „Tilgen“ fehlt; Zeilen Zinsen, Tilgung, Schuld zeigen 0 |
| Nur eine Periode | erster Stichtag der Welt | Verlauf mit einem Balken |
| KZ4 · per Griff oder Systemgeste geschlossen | Griff oder Systemgeste Zurück in der Folge | wie „Weiter“: die Folge geht zur Brennpunktliste oder in Ruhe (17 Regel 18, Edge Cases, AC-45; Systemgeste: UR18, Entscheidung des Nutzers 2026-12-09). Ein Kartentreffer beendet die Folge (17 Edge Cases) |

**Kredit-Sheet, Tilgen-Sheet**

| Zustand / Variante | Auslöser | Was sich ändert |
| ---- | ---- | ---- |
| Ohne Wahl | Sheet öffnet | vier Chips mit Betrag und Prozent; Knopf gesperrt |
| Gewählt | Tipp auf einen Chip | Umriss 3 dp, Knopf frei; zweiter Tipp hebt auf |
| Senden | Knopf | wie `brennpunkt.md` Zustand 3; Kasse und Schuld ändern sich erst nach der Bestätigung des Journals (Wirtschaft und Abrechnung) |
| 3 · Angenommen | Kern bestätigt | das Sheet schließt zur Herkunft, Kontor oder Bogen zeigt den neuen Stand (KZ1). Kein eigener Text |
| Abgelehnt | Kern lehnt ab | Grund des Systems in Knochenweiß als unterste Lesezeile („Der Kreditrahmen reicht dafür nicht.“); Wahl bleibt; ohne Bewegung |
| Betrag ab sieben Stellen | 320 × 568, ein Chip-Betrag mit sieben oder mehr Stellen | alle vier Chips zeigen den Betrag zweizeilig (Millionengruppe, Rest), ganz; die Prozentzeile entfällt im Feld; Chip-Höhe 52 bleibt (UR3); der Kopf zeigt als letzte Lesezeile „Stufen: 25 · 50 · 75 · 100 % des Rahmens“ (UR13) |
| Stichtag bei offenem Sheet | Stichtag im Besuch | Chips rechnen neu; eine Wahl bleibt auf ihrer Stufe (Prozent), der Betrag folgt (Wirtschaft und Abrechnung, AC-55) |
| 4 · Kredit ohne Rahmen | freier Rahmen 0 | Chips 40 %, „0“; Grund „Der Kreditrahmen reicht dafür nicht.“ als Lesezeile; Knopf gesperrt. Der Kontor-Eintrag bleibt bedienbar (KZ2) |
| 5 · Tilgen im Dispo | min(Schuld, Kasse) ≤ 0 | Chips 40 % ohne Betrag („–“); Grund „Die Kasse reicht dafür nicht.“; Knopf gesperrt (KZ2) |
| Nicht Live | Kern nicht Live | Knopf „Netz holt auf“, gesperrt; Wahl bleibt |

**Grundsätze-Blatt**

| Zustand / Variante | Auslöser | Was sich ändert |
| ---- | ---- | ---- |
| Ohne Wahl | Blatt öffnet | Reiter Am Kai (aus dem Kontor) oder Bei Stau (aus dem Hafen-Panel). Geltende Wahl Name 40 % und „gilt jetzt“, nicht wählbar; die anderen ohne Zeile 2 bis zur Wahl. Kopf: Satz zur Folge der geltenden Wahl, feste Regeln (F) |
| Gewählt | Tipp auf eine Wahl | Umriss 3 dp; Prognose-Zeile im Feld (genau ein Kandidat, 17 Regel 14); Kopf zeigt den Satz zur Folge der gewählten Wahl; Knopf frei |
| Nachweis-Warnung | Wahl besteht, `verdraengt_bei_naechstem_eingriff` | Warnung als unterste Lesezeile des Kopfs (17 Regel 10) |
| Grenze erreicht | `eingriffe_nachweis_max` | „Ohne eigenen Nachweis: …“ als Lesezeile (K5) |
| 6 · Angenommen | Kern bestätigt | Feld: Kerbe und „Maßnahme gesetzt“; Kopf: „Gilt ab der nächsten Zuweisung.“ (KO2); Blatt bleibt offen, Wahl aufgehoben. Beim nächsten Öffnen trägt die neue Wahl „gilt jetzt“ |
| Abgelehnt | Kern lehnt ab | Grund in Zeile 2 des gewählten Felds; Wahl bleibt |
| 7 · Reiterwechsel | Tipp auf einen anderen Reiter | eine Wahl ist verworfen, der Lauf der Prognose auch (KZ3). Der neue Reiter zeigt seine Wahlen, die Höhe des Daumenbereichs bleibt |
| Reiter mit zwei Wahlen | Bei Stau | der Platz der dritten Wahl bleibt frei |
| Nicht Live | Kern nicht Live | wie `brennpunkt.md` Zustand 7 |

**Darstellung-Sheet**

Mockup: `design/ux/mockups/kontor-darstellung.png` (Standard „System“, „An“ gewählt, Druckzustand, „Gilt nur bis zum Neuladen.“, 320 × 568; KO-OQ-8).

| Zustand / Variante | Auslöser | Was sich ändert |
| ---- | ---- | ---- |
| Standard | Eintrag „Darstellung“, Speicher ohne Eintrag | Feld „Bewegung reduzieren“, Segment „System“ gewählt (Vorgabe); Lesezeile „Gilt nur auf diesem Gerät.“ |
| Gewählt | Tipp auf ein Segment | das Segment ist gefüllt Knochenweiß, Text Petrol-Grund halbfett wie der Primärknopf (E6, 10,51:1); die anderen ungefüllt; die Wahl wirkt sofort, ab dem nächsten Übergang, ohne Kommando und ohne Bestätigen (BF3 B) |
| Eintrag fehlt oder ungültig | Geräte-Speicher leer oder Wert unbekannt | Segment „System“ gewählt (17 Regel 24) |
| Mit Feld „Textgröße“ | Systemgröße nicht lesbar (17 Regel 25) | zweites Feld unter „Bewegung reduzieren“, Stufe aus dem Geräte-Speicher, sonst 100 %; ein Tipp auf eine Stufe wirkt sofort auf alle Schriftrollen; die Lesezeile gilt für beide Felder |
| Ohne Feld „Textgröße“ | Systemgröße lesbar | nur „Bewegung reduzieren“ und die Lesezeile |
| Speicher nicht beschreibbar | der Geräte-Speicher kann die Wahl nicht schreiben | die Wahl wirkt sofort und gilt bis zum Neuladen; die Lesezeile lautet „Gilt nur bis zum Neuladen.“ statt „Gilt nur auf diesem Gerät.“ (UR4, Nutzerentscheidung 2026-12-09) |

**Dispo-Band**

| Zustand | Auslöser | Was sich ändert |
| ---- | ---- | ---- |
| sichtbar | Kasse unter null | im Kopf von Kontor (Knochenweiß) und Bogen (Petrol); nie über der Karte. Den Wortlaut des Satzes legt Wirtschaft und Abrechnung fest (UI Requirements, Zeile Dispo-Band, und das AC zum Dispo-Band in Acceptance Criteria); diese Spec übernimmt ihn unverändert |
| verschwindet | Kasse wieder ≥ 0 | beim nächsten Snapshot, ohne Übergang |

---

## Interaction Map

Eingabe: nur Touch, ein Finger, wie `hauptbildschirm.md`.

| Element | Geste | Sofortige Rückmeldung | Ergebnis |
| ---- | ---- | ---- | ---- |
| Kontor-Eintrag | Tipp | Druckzustand (BP-OQ-8) | Ebene 2; „Logbuch“ ersetzt den Stapel; „Einstieg wiederholen“ schließt ihn und startet den Rückblick |
| Segment „System“, „An“, „Aus“ im Feld „Bewegung reduzieren“ | Tipp | Segment gefüllt | wirkt sofort, nur auf diesem Gerät (ohne Speicher bis zum Neuladen, UR4); kein Kommando, kein Bestätigen (BF3 B) |
| Bogen-Eintrag | Tipp | Druckzustand | Investieren-Blatt, Kredit- oder Tilgen-Sheet als Ebene 2; in der Folge wird der Bogen Ebene 1 |
| „Weiter“ | Tipp | Druckzustand | Folge geht weiter (17 Regel 18) |
| Stufen-Chip | Tipp | Druckzustand, dann Umriss 3 dp | wählt den Betrag; zweiter Tipp hebt auf |
| Chip gesperrt | Tipp | keine | nichts |
| Primärknopf | Tipp | Druckzustand bis zur Antwort | sendet `kredit_aufnehmen`, `kredit_tilgen` oder `grundsatz_setzen` |
| Reiter | Tipp | aktiver Reiter gefüllt | Ansicht wechselt; eine Wahl ist verworfen (KZ3) |
| Wahl-Feld | Tipp | Druckzustand, dann Umriss | wählt; zweiter Tipp hebt auf |
| Wahl „gilt jetzt“ | Tipp | keine | nichts |
| Kopf, Bogen-Zeilen | Wischen senkrecht | scrollt | nur Ansicht |
| „‹ Zurück“, Griff, Karte, Systemgeste | wie `brennpunkt.md` | | eine Wahl ist verworfen, nichts gesendet; Bogen der Folge per Griff oder Systemgeste wie „Weiter“ (KZ4, UR18) |

- Während Senden verfallen alle Tipps.
- Kein Langdruck, keine Tastatur (17 Regel 13).

---

## Data Requirements

| Daten | Quelle | Lesen/Schreiben | Hinweis |
| ---- | ---- | ---- | ---- |
| Kasse, Schuld, nächster Stichtag, Dispo | Wirtschaft und Abrechnung, Lesesicht Konto | lesen | Kontor-Kopf, Bogen |
| Perioden (Erlöse mit TEU, Betrieb mit Schiffszahl, Zinsen, Tilgung), Verlauf | Wirtschaft und Abrechnung, Lesesicht Perioden | lesen | bis `perioden_max` |
| `neu_ab_s`, `kasse_neu_ab` | Zeitraffer, Rückkehr, Logbuch (Regel 18a) | lesen | Saldo, Stichtage seit dem letzten Besuch |
| freier Rahmen, Zinssatz, Deckel, Chipbeträge | Wirtschaft und Abrechnung (Formulas) | lesen | Beträge rechnet das System (`rund_div`) |
| geltende Grundsätze, Wahlen, Satz zur Folge, feste Regeln | Engpass und Grundsätze | lesen | Unterzeile des Kontor-Eintrags, Blatt |
| Prognose | Prognose | lesen | nur Grundsätze, nur bei Wahl |
| `verdraengt_bei_naechstem_eingriff`, Hinweis „Ohne eigenen Nachweis“ | Nachweis, Brennpunkte und Maßnahmen | lesen | nur Grundsätze |
| Annehmbarkeit | `KommandoPort.kommando_pruefen` | lesen (wirkungsfrei) | je Chip und Wahl |
| Zustand des Kerns | `LesesichtPort.kern_status()` | lesen | |
| Wahl, aktiver Reiter | 17 | eigener Zustand | nur im offenen Sheet |
| Bewegung reduzieren (System / An / Aus) | 17, Geräte-Speicher (17 Regel 24) | lesen und schreiben | Geräte-Einstellung, nicht im Spielstand, nicht im Export; bleibt bei „Neue Welt“ und Import (BF3 B); fehlt der Eintrag oder ist er ungültig: „System“; scheitert das Schreiben: gilt bis zum Neuladen (UR4) |
| Kredit, Tilgung, Grundsatz | `KommandoPort.kommando_senden` | **schreiben** (ein Kommando) | `kredit_aufnehmen`, `kredit_tilgen`, `grundsatz_setzen` |

---

## Events Fired

| Aktion des Spielers | Signal | Daten |
| ---- | ---- | ---- |
| „Logbuch“ | Ruf „Logbuch öffnen“ an 16 | Filter „Alle“ |
| „Einstieg wiederholen“ | Ruf an Einstieg (19) | Rückblick ab Szene E2 |
| Segment „Bewegung reduzieren“ im Darstellung-Sheet | kein Signal an den Kern; 17 und Karte lesen den neuen Wert beim nächsten Übergang | System, An, Aus |
| „Weiter“, Griff im Bogen der Folge | Folge weiter (17 Regel 18) | – |
| Wahl eines Grundsatzes | Kandidat an die Prognose | Fach, Wahl |
| Primärknopf | Kommando an den Kern | `kredit_aufnehmen`, `kredit_tilgen`, `grundsatz_setzen` |
| Kontor, Kredit, Tilgen, Grundsätze, Darstellung öffnen bzw. schließen | Sheet geöffnet, Sheet geschlossen (17 Audio) | im MVP ohne Ton |
| Antwort des Kerns auf ein Kommando | Kommando angenommen, Kommando abgelehnt (17 Audio) | im MVP ohne Ton |
| Abrechnungsbogen öffnet (Folge oder Kontor) | Bogen geöffnet (17 Audio) | im MVP ohne Ton |

Tipps auf Bogen-Einträge, Reiter und Stufen-Chips senden kein eigenes Signal: Bogen-Einträge öffnen ein Sheet (dessen Signal „Sheet geöffnet“ genügt), Reiter wechseln nur die Ansicht, Chips sind eine Wahl im offenen Sheet ohne Prognose (17 Regel 16). Die Signale meldet 17, damit Audio (26, Alpha) sie ohne Änderung an 17 belegen kann. Keine Analytik im MVP, kein Ton.

---

## Transitions & Animations

| Übergang | Dauer und Kurve | Reduzierte Bewegung |
| ---- | ---- | ---- |
| Kontor öffnet | 200 ms von unten, ease-out | sofort |
| Bogen öffnet | 250 ms von unten (17 Visual/Audio) | sofort |
| Ebene 2, Rückkehr zur Herkunft (KZ1) | 150 ms Überblendung (17 Visual/Audio) | sofort |
| Reiterwechsel | ohne Übergang | – |
| Kasse, Schuld, Verlauf ändern sich | ohne Übergang, ohne Hochzählen (Wirtschaft und Abrechnung) | – |
| Dispo-Band erscheint, verschwindet | ohne Übergang | – |

Kein Federn, kein Pulsieren, kein Tipp-Echo (17 Game Feel).

---

## Input Method Completeness Checklist

Mockup: `design/ux/mockups/kontor-block4.png` (Stand 2026-12-09: Bild 4 zeigt die zweizeiligen Beträge nach UR3 und die Lesezeile „Stufen: …“ nach UR13). Unterstützt ist nur Touch, wie `hauptbildschirm.md`.

**Touch**

- [x] Jedes bedienbare Element liegt unter `daumen_oben`: Kontor- und Bogen-Einträge, „Weiter“, Stufen-Chips, Reiter, Wahl-Felder, Primärknöpfe (17 Regel 1). Darüber liegen nur Lesezeilen, Griff und „‹ Zurück“; die Reiter liegen ebenfalls darunter (R; 17 Regel 1 und AC-8 nachgezogen).
- [x] Jedes Ziel misst mindestens 44 × 44 dp: Einträge 48 dp hoch, Chips etwa 80 × 52 (auf 320 etwa 66 × 52), Segmente 44 hoch, Reiter 113 × 44, Wahl-Felder 60 oder 80, Knöpfe 48, „‹ Zurück“ 44 × 44.
- [x] Druckzustand sichtbar, solange der Finger liegt; Loslassen außerhalb ist kein Tipp.
- [x] Jedes Kommando braucht zwei Tipps (wählen, bestätigen); keine Tastatur (17 Regel 13, AC-18).
- [x] Schließen auf drei Wegen: Griff, Karte, Systemgeste; der Bogen der Folge per Griff oder Systemgeste wie „Weiter“ (KZ4, UR18).
- [x] Während Senden verfallen alle Tipps.
- [ ] Systemgeste Zurück: Technik im Web-Export offen (17 OQ-2, HB-OQ-5).

---

## Accessibility

Grundlage: Stufe Standard, Touch-Zuschnitt (`design/accessibility-requirements.md`, BF1; HB-OQ-2 erledigt). Farben auf Petrol-Hoch wie `brennpunkt.md`; neu ist der Knochenweiß-Bogen.

| Punkt | Umsetzung hier | Prüfung |
| ---- | ---- | ---- |
| Trefferflächen | mindestens 44 × 44 dp (Checkliste) | Mockup Block 4, Bild 1 |
| Text auf dem Bogen | Petrol-Grund auf Knochenweiß 10,51:1 (Zeilen, Beträge, Dispo-Satz); Unterzeilen mit 75 % Deckkraft 5,35:1; „Weiter“ Knochenweiß auf Petrol-Grund 10,51:1 | per Skript nach WCAG gerechnet, 2026-12-08 |
| Text auf den Sheets | Knochenweiß 7,51:1, Knochen-Zwei 5,25:1 auf Petrol-Hoch; gewähltes Segment Petrol-Grund auf Knochenweiß 10,51:1 | wie `brennpunkt.md` |
| Nicht-Text | Hausfarben-Kennung Messing auf Petrol-Grund 6,01:1 (Dekoration); Balken des Verlaufs Petrol-Grund auf Knochenweiß 10,51:1 | ebenso |
| Inaktive Elemente | gesperrte Chips, „gilt jetzt“-Name, gesperrter Knopf 40 % (2,53:1), von WCAG 1.4.3 ausgenommen; der Grund steht voll lesbar daneben (KZ2) | – |
| Zustand nie nur über Farbe | Plus-Periode gefüllt, Minus-Periode Umriss; Beträge mit echtem Minus; Dispo als Satz mit „!“; gewählt Umriss 3 dp; gilt 40 % und Wort; aktiver Reiter gefüllt; keine Farbe für Gewinn oder Verlust (Wirtschaft und Abrechnung) | Mockup Block 4, Bilder 2 und 3 |
| Reduzierte Bewegung | alle Übergänge springen; kein Hochzählen | Schalter Kontor → „Darstellung“ → „Bewegung reduzieren“: System (Vorgabe, folgt der Systemeinstellung) / An / Aus (BF3 B, UR2) |
| Kein Zeitdruck | keine Zeitgrenze für Wahl oder Bogen; der Bogen wartet auf „Weiter“ | – |
| Screenreader | im MVP nicht vorgesehen (HB-OQ-9); ausgelesen würden Beträge als Zahl mit Vorzeichen | – |

---

## Localization Considerations

- **Quelltext Deutsch.** Texte gehören den Fachsystemen (Kontor-Einträge und Unterzeilen: 17; Bogen, Kredit, Tilgen, Dispo-Satz, Ablehnungen: Wirtschaft und Abrechnung; Wahlen, Satz zur Folge, „Gilt ab der nächsten Zuweisung.“: Engpass und Grundsätze). Diese Spec führt keinen eigenen Schlüssel ein.
- **Beträge, HOHE PRIORITÄT.** Ganze Geldbeträge mit Tausendertrennung nach Gebietsschema, echtes Minus. In einem Chip auf 320 × 568 (innen etwa 63 dp) passen bei 15 dp höchstens sechs Stellen; „1 250 000“ liefe über (Mockup Block 4, Bild 4 zeigt die zweizeilige Lösung). Entschieden (UR3, 2026-12-09): Ab sieben Stellen steht der Betrag zweizeilig, ganz, mit Umbruch nach der Millionengruppe („1“ / „250 000“); die Prozentzeile entfällt in diesem Feld. Keine Kurzform. Umbruch in Gebietsschemata mit anderer Gruppierung: KO-OQ-10.
- **Richtzahlen in Zeichen** (Richtwert, gilt bis zur Festlegung der Schriftfamilie; gemessen an etwa 8 dp je Zeichen bei 15 dp und 7 dp bei 13 dp):

  | Text | REF 390 | 320 × 568 |
  | ---- | ---- | ---- |
  | Name eines Kontor- oder Bogen-Eintrags (15 dp) | 36 | 28 |
  | Unterzeile eines Eintrags (13 dp) | 42 | 34 |
  | Kopfzeile, Lesezeile (13 bis 15 dp) | 42 | 34 |
  | Betrag im Stufen-Chip je Zeile (15 dp) | 9 Zeichen | 6 Stellen; ab 7 Stellen zweizeilig (UR3) |
  | Segment im Darstellung-Sheet (15 dp) | 12 | 9 |

  Längere Texte brechen um; Einträge und Segmente wachsen nicht.
- **Reiter.** „Beim Laden“ ist das längste deutsche Wort (113 dp breit, Text etwa 80 dp). Eine Übersetzung, die nicht passt, bricht im Reiter zweizeilig um; der Reiter wächst nicht.
- **Satz zur Folge, Dispo-Satz** brechen um; der Kopf scrollt.
- **Wahl-Namen, Knopftexte** wie `brennpunkt.md` (K9, K11).
- **Zahlen.** „3 Stichtage“, „1 Schiff“, „N weitere“ brauchen Einzahl und Mehrzahl; Uhrzeit des Stichtags nach Gebietsschema; Währungsname und -zeichen sind offen (Wirtschaft und Abrechnung).

---

## Acceptance Criteria

Fixtures wie in 17 (`EO_REF`, `EO_SE`, `EO_KLEIN`, `FAKE_LS`, `FAKE_KERN`, `FAKE_16`, `FAKE_KARTE`). UI-Prüfungen mit Playwright im Web-Build; Belege nach `production/qa/evidence/`.

- [ ] **KO-1 (Kontor)** Auf `EO_REF` mit offener Schuld liegt das Kontor bei `sheet_oben` 463,7 ± 0,5 dp, die Liste beginnt bei 555,7, sie hat 10 Einträge zu 48 dp und scrollt; nach Scrollen liegt „Spielstand“ ganz unter `daumen_oben`. Ohne Schuld fehlt „Tilgen“.
- [ ] **KO-2 (Dispo)** Mit Kasse −1 010 steht der Satz des Dispo-Bands im Kopf von Kontor (Knochenweiß) und Bogen (Petrol), als Umriss-Band, nirgends über der Karte.
- [ ] **KO-3 (Bogen, Folge)** Auf `EO_REF` mit `neu_ab_s` 30 000, `kasse_neu_ab` 13 600 000 und einem Stichtag bei +64 800 meldet `FAKE_16` bei +70 000 „Ende der Rückkehr“: Der Bogen öffnet in 250 ms bei `bogen_oben` 231 und zeigt Kasse 141 002 ohne Hochzählen, „seit letztem Besuch +5 002“, nächster Stichtag 06:00, Erlöse 11 660 mit 158 TEU, Betrieb 4 000 mit 1 Schiff, Zinsen 360, Tilgung 2 298, Schuld 33 702; unter `daumen_oben` die Einträge Investieren, Kredit, Tilgen und die Knopfzeile nur mit „Weiter“. Mit 2 offenen Brennpunkten öffnet „Weiter“ die Brennpunktliste; Ziehen am Griff wirkt gleich (KZ4). (Werte wie Wirtschaft und Abrechnung AC-48.)
- [ ] **KO-4 (Bogen, Kontor)** Über „Abrechnung“ öffnet der Bogen als Ebene 2 mit „‹ Zurück“ und ohne „Weiter“.
- [ ] **KO-5 (Mehrere Stichtage)** Mit 3 Stichtagen seit `neu_ab_s`, der letzte um 06:00, und 3 gehaltenen Perioden öffnet genau ein Bogen; der Kopf rechts nennt „3 Stichtage · zuletzt 06:00“, die Zeile „seit letztem Besuch“ zeigt `kasse` − `kasse_neu_ab` über alle drei, die Posten zeigen die letzte Periode (KO-OQ-3), der Verlauf zeigt 3 Balken.
- [ ] **KO-6 (Kredit)** Mit freiem Rahmen 36 000 zeigt das Kredit-Sheet die Chips 9 000, 18 000, 27 000, 36 000 und keine Tastatur. Wahl 18 000 und „Kredit aufnehmen“ senden `kredit_aufnehmen(1 800 000)`; nach Annahme zeigt das Kontor die neue Kasse und Schuld.
- [ ] **KO-7 (Ohne Rahmen, Dispo)** Mit freiem Rahmen 0 sind alle Chips gesperrt, „Der Kreditrahmen reicht dafür nicht.“ steht als Lesezeile, der Knopf ist gesperrt. Im Dispo zeigt das Tilgen-Sheet gesperrte Chips und „Die Kasse reicht dafür nicht.“.
- [ ] **KO-8 (Stichtag offen)** Fällt ein Stichtag bei offenem Kredit-Sheet mit Wahl 50 %, bleibt die Wahl auf 50 % und der Betrag folgt dem neuen Rahmen.
- [ ] **KO-9 (Grundsätze)** Aus dem Kontor öffnet das Blatt auf Am Kai, aus „Kurz laden einstellen“ auf Bei Stau. Die Reiter liegen unter `daumen_oben` (510 auf `EO_REF`, 208 auf `EO_KLEIN`); ein Reiterwechsel ändert `daumen_oben` nicht und verwirft eine Wahl.
- [ ] **KO-10 (Grundsatz setzen)** Wahl „Kurz laden“: Umriss 3 dp, Prognose-Zeile im Feld, Satz zur Folge im Kopf. Nach Annahme zeigt das Feld Kerbe und „Maßnahme gesetzt“, der Kopf „Gilt ab der nächsten Zuweisung.“.
- [ ] **KO-11 (Farbe)** In Graustufen-Screenshots von Bogen und Grundsätze-Blatt sind Plus- und Minus-Perioden, gewählt, gilt jetzt, gesperrt und aktiver Reiter unterscheidbar.
- [ ] **KO-12 (Darstellung)** „Darstellung“ öffnet als Ebene 2 mit dem Feld „Bewegung reduzieren“ auf „System“; ein Tipp auf „An“ füllt das Segment (Knochenweiß, Text Petrol-Grund) und wirkt sofort, ohne Kommando. Danach springen alle Übergänge ins Schlussbild (Bildaufnahme alle 100 ms); die Wahl überlebt einen Neustart, „Neue Welt“ und einen Import und fehlt im Export (17 Regel 24). Mit ungültigem Speicher-Eintrag steht „System“. Kann der Speicher nicht schreiben, wirkt „An“ sofort, die Lesezeile lautet „Gilt nur bis zum Neuladen.“, und nach dem Neuladen steht wieder „System“ (UR4). Das Feld misst auf `EO_REF`, `EO_SE` und `EO_KLEIN` je 80 dp; Feldname und Segmente überlappen nicht (KO-OQ-8). Ist die Systemgröße nicht lesbar, steht darunter das Feld „Textgröße“ mit den Stufen aus `textgroesse_stufen`; ein Tipp auf „150“ vergrößert alle Schriftrollen sofort auf 150 %, die Wahl überlebt einen Neustart und fehlt im Export; auf `EO_KLEIN` liegt das Feld ganz unter `daumen_oben` 385,3. Ist die Systemgröße lesbar, fehlt das Feld (17 Regel 25).
- [ ] **KO-13 (Betrag zweizeilig)** Auf `EO_KLEIN` mit freiem Rahmen 5 000 000 zeigt das Kredit-Sheet vier Chips mit „1“ / „250 000“, „2“ / „500 000“, „3“ / „750 000“, „5“ / „000 000“, keine Prozentzeile, Chip-Höhe 52 dp; kein Betrag ist gekürzt oder abgeschnitten (UR3). Der Kopf zeigt als letzte Lesezeile „Stufen: 25 · 50 · 75 · 100 % des Rahmens“ (UR13). Mit freiem Rahmen 36 000 stehen Betrag und Prozent wie gewohnt, und die Lesezeile „Stufen: …“ fehlt.
- [ ] **KO-14 (Reserve 130 %)** Auf 320 × 568 mit allen Schriftrollen × 1,3 sind in Kontor, Bogen, Kredit, Tilgen, Grundsätze-Blatt und Darstellung kein Bedientext abgeschnitten und keine Elemente überlappt; Kopf und Liste scrollen (`design/accessibility-requirements.md`, Reserve 130 %, BF2 A).
- [ ] **KO-15 (Tippantwort)** Jeder Tipp auf Eintrag, Chip, Segment, Reiter, Wahl-Feld und Knopf zeigt innerhalb von 100 ms seinen Druckzustand bzw. seine Wahl (Wirtschaft und Abrechnung, Game Feel), gemessen im Web-Build auf `EO_REF`.
- [ ] **KO-16 (Belege)** Screenshots liegen in `production/qa/evidence/`: `ko-kontor.png`, `ko-kontor-dispo.png`, `ko-bogen-folge.png`, `ko-bogen-stichtage.png`, `ko-kredit.png`, `ko-kredit-ohne-rahmen.png`, `ko-tilgen.png`, `ko-grundsaetze.png`, `ko-grundsatz-gesetzt.png`, `ko-darstellung.png` und `ko-klein.png`. `ko-klein.png` zeigt auf `EO_KLEIN` das Kredit-Sheet mit freiem Rahmen 5 000 000 und zweizeiligen Beträgen (KO-13).

---

## Mockups

Stand 2026-12-14, zur Freigabe durch den Nutzer. Zustandsbilder je Hauptzustand, Referenz 390 × 844, gebaut aus `design/ux/mockups/kontor.html` (gemeinsame Grundlage `mockup-base.css`, `mockup-base.js`). Übersicht aller Bilder: `design/ux/mockups/kontor-uebersicht.png`. Die älteren Blockbilder (`kontor-block*.png`) bleiben gültig.

- `design/ux/mockups/kontor-standard.png`: Kontor, Standard
- `design/ux/mockups/kontor-dispo.png`: Kontor im Dispo mit Dispo-Band
- `design/ux/mockups/kontor-bogen-folge.png`: Abrechnungsbogen in der Folge mit „Weiter“
- `design/ux/mockups/kontor-kredit-gewaehlt.png`: Kredit-Sheet, Stufe gewählt
- `design/ux/mockups/kontor-tilgen-dispo.png`: Tilgen-Sheet im Dispo, Chips gesperrt mit Grund
- `design/ux/mockups/kontor-grundsaetze-gewaehlt.png`: Grundsätze-Blatt, Reiter „Beim Laden“, Wahl mit Prognose-Zeile

Schrift im Mockup: Platzhalter (Art Bible Abschnitt 7 offen). Beträge, Namen und Zeiten sind Beispielwerte.

**Bekannte offene Punkte und Klarstellungen (sperren die Freigabe nicht, Stand 2026-12-14):**

- **Schrift.** Schriftfamilie und Schriftgrößen der Mockups sind Platzhalter, weil Art Bible Abschnitt 7 offen ist. Die Richtzahlen in Zeichen (Localization) gelten bis zur Festlegung.
- **Petrol-Pille „Weiter“ auf dem Papier-Bogen.** Bewusste Umkehrung von E6, kein Fehler im Mockup (Component Inventory, „Weiter“).
- **Darstellung-Feld.** `kontor-darstellung.png` zeigt noch 60 dp; maßgeblich sind 80 dp (KO-OQ-8).

---

## Open Questions

| Nr. | Frage | Besitzer | Klären bis |
| ---- | ---- | ---- | ---- |
| KO-OQ-1 | Nachzüge in den GDDs aus KO1–KO11, F (siehe unten). Erledigt (2026-12-09 per Grep belegt): R (17 Regel 1, AC-8), KZ1–KZ4 (17 Edge Cases, AC-45; Wirtschaft und Abrechnung, UI Requirements, Game Feel), KO12 (17 AC-5, AC-8: 9 Einträge), KO13 (17 Formel `daumen_oben`, AC-3: 385,3). Diese Spec ändert keine GDD. | Nutzer, `game-designer` | vor `/create-epics` |
| KO-OQ-2 | ~~Beträge ab sieben Stellen im Chip auf 320 × 568.~~ **Erledigt** (UR3, Nutzer 2026-12-09): zweizeilig, ganz, Umbruch nach der Millionengruppe, ohne Prozentzeile (Layout Zones, States, KO-13). Rest: KO-OQ-10. | – | – |
| KO-OQ-3 | Zeigen die Posten im Bogen bei mehreren Stichtagen die letzte Periode (AC-48) oder die Summe seit `neu_ab_s`? Diese Spec nimmt die letzte Periode. | Wirtschaft und Abrechnung | vor `/create-epics` |
| KO-OQ-4 | Wortlaut von Kontor-Titel, Einträgen und Unterzeilen, Deckel-Hinweis, Tilgungsregel und festen Regeln; Name und Zeichen der Währung. | `writer`, Wirtschaft und Abrechnung | vor `/create-epics` |
| KO-OQ-5 | Hausfarben-Kennung im Bogen-Kopf: Form und Farbe (Messing im Mockup als Platzhalter; 17: Messing nur im Einsatz). | `art-director` | vor dem ersten UI-Spike |
| KO-OQ-6 | ~~Muster für die Pattern-Bibliothek.~~ **Erledigt:** Knochenweiß-Bogen als Abwandlung von R1, Reiter R5, Betrags-Chips E4, Dispo-Band L5, Segment-Schalter E9 (`interaction-patterns.md`). | – | – |
| KO-OQ-7 | ~~GDD-Nachzug UR2 und UR4: 17 Regel 8 (Tabelle, Kontor und Darstellung) und Regel 24 nennen den Schalter „Bewegung“; neu heißt das Feld „Bewegung reduzieren“. Regel 24 kennt den Fall „Speicher nicht beschreibbar“ noch nicht (wirkt bis zum Neuladen, Lesezeile „Gilt nur bis zum Neuladen.“). Ebenso AC-46 und `interaction-patterns.md` E9.~~ **Erledigt:** 17 Regel 8, Regel 24, Visual/Audio und AC-46 (Commit 9627655b); E9 nennt Feld und Lesezeile ebenfalls (UR2, UR4). | Nutzer, `game-designer` | erledigt |
| KO-OQ-8 | ~~Mockup Darstellung-Sheet fehlt (Standard, Gewählt, „Gilt nur bis zum Neuladen.“, 320 × 568).~~ **Erledigt (2026-12-09):** `design/ux/mockups/kontor-darstellung.png`. Das Bild zeigt einen Befund: Feldname 18 dp und Segment 44 dp ergeben 62 dp, mehr als `zeile_h` 60. **Entschieden (Nutzer, 2026-12-14):** Das Feld misst auf allen Bildern 80 dp; `daumen_oben` bleibt beim Drittel (Layout Zones, KO-12). Das Mockup zeigt noch 60. GDD-Nachzug: 17 Regel 16 nennt die Ausnahme dieses Felds noch nicht. | `ux-designer`, `game-designer` (17) | erledigt (Nachzug in 17 offen) |
| KO-OQ-9 | ~~KZ4 und Systemgeste: Wirtschaft und Abrechnung (UI Requirements) lässt den Bogen der Folge „per Griff oder Systemgeste“ wie „Weiter“ wirken; 17 Edge Cases und AC-45 nennen nur den Griff, 17 Edge Cases lässt die Systemgeste in Ebene 1 wie Schließen wirken, und 17 Regel 18 sagt „Jeder Schritt lässt sich schließen, dann endet die Folge“.~~ **Entschieden (UR18, Entscheidung des Nutzers 2026-12-09):** Die Systemgeste wirkt im Bogen der Folge wie der Griff und wie „Weiter“, die Folge geht weiter. **Erledigt:** 17 Regel 18 nennt die Ausnahme, die Edge Cases ziehen nach (Nachzug 2026-12-09); diese Spec nennt Griff und Systemgeste (Transitions, States, Interaction Map). | Nutzer, `game-designer` | erledigt |
| KO-OQ-10 | ~~Ohne Prozentzeile steht die Stufe nur über die Lage des Chips.~~ **Teil entschieden (UR13, Entscheidung des Nutzers 2026-12-09):** Der Kopf zeigt dann die Lesezeile „Stufen: 25 · 50 · 75 · 100 % des Rahmens“ (Layout Zones, States, KO-13). Offen bleibt: Umbruch in Gebietsschemata mit anderer Zifferngruppierung und ob REF und SE dieselbe Regel brauchen. | `ux-designer`, `localization-lead` | vor dem ersten UI-Spike |
| KO-OQ-11 | ~~GDD-Rest: 17 Regel 1 nennt im Beispiel „Kontor: 8 Einträge, sichtbar 4,96“; seit „Darstellung“ sind es 9.~~ **Erledigt:** 17 Regel 1 nennt 9 Einträge (Commit 9627655b). | `game-designer` | erledigt |

**Bereits entschieden (Nutzer, 2026-12-07):** In KO1, KO3 bis KO6, KO9 und KO12 gilt 17; die Fach-GDDs und AC-5/AC-8 von 17 ziehen nach.

- **KO1, „Wird gesichert“.** Engpass und Grundsätze (Game Feel, AC-40) zeigt den Text ab 150 ms; 17 ab `sichern_verzug_ms` 100. Wie K2, P1.
- **KO2, Text nach Annahme eines Grundsatzes.** Engpass und Grundsätze: „Gilt ab der nächsten Zuweisung.“; 17: Kerbe und „Maßnahme gesetzt“. Entschieden: beides. Das Feld zeigt Kerbe und „Maßnahme gesetzt“, der Satz des Systems steht als Lesezeile im Kopf des Blatts.
- **KO3, Ort der Prognose-Zeile.** Prognose (UI Requirements) setzt sie unter die gewählte Änderung; 17 Regel 16 in das Feld (zweizeilig, L1).
- **KO4, Knöpfe von Kredit und Tilgen.** Wirtschaft und Abrechnung (UI Requirements): „Bestätigen“, „Abbrechen“. 17 Regel 10: ein Primärknopf mit dem Text des Systems; „Abbrechen“ gibt es nur im Bestätigungsstreifen. Zurück führen „‹ Zurück“, Griff und Systemgeste.
- **KO5, Weg zum Bogen.** Wirtschaft und Abrechnung: „über die Kasse erreichbar“. 17 Regel 8: Kontor-Eintrag „Abrechnung“; über `daumen_oben` stehen nur Lesezeilen (Regel 1).
- **KO6, Dispo-Band.** Wirtschaft und Abrechnung (Visual/Audio, AC-51): Band in Petrol-Hoch mit Knochenweiß-Text, auch im Bogen. 17 Visual/Audio: Umriss-Band mit Icon, Satz in Petrol im Bogen, in Knochenweiß im Kontor.
- **KO9, Logbuch.** 17 AC-22 sagt „schließt den Stapel“, Regel 8 „ersetzt den Stapel“; gleiche Wirkung: der Stapel ist weg, das Blatt von 16 offen.
- **KO12, Zahl der Kontor-Einträge (nachgezogen).** 17 AC-5 und AC-8 rechneten mit 7 Einträgen bei offener Schuld und nennen jetzt 10; Regel 8 zählt seit „Einstieg wiederholen“ 8, seit „Darstellung“ (BF3 B, 2026-12-08) 9, seit „Was ist neu“ (2026-12-23) 10. Es gelten 10; die Rechnung von AC-5 bleibt gleich, weil die Liste auf `daumen_h` 254,3 gekappt wird.

- **KO7, KO8, KO11, Knöpfe des Bogens (2026-12-07).** Wirtschaft und Abrechnung: „Investieren“ primär, „Kredit“ sekundär; 17: „Weiter“ als Petrol-Pille, Tilgen auch aus dem Bogen; die Knopfzeile trägt höchstens zwei Knöpfe. Entschieden: Knopfzeile nur „Weiter“ (in der Folge); Investieren, Kredit und Tilgen als Listeneinträge. Nachzug in Wirtschaft und Abrechnung (UI Requirements, Visual/Audio).
- **R, Reiter des Grundsätze-Blatts (2026-12-07).** 17 lässt die Reiter über `daumen_oben` zu; auf 320 × 568 passen Titel und Reiter nicht in den Kopf. Entschieden: Reiter als Zeile unter `daumen_oben`, Höhe nach dem größten Reiter. Nachzug in 17 Regel 1 und AC-8 (Ausnahme der Reiter entfällt): erledigt.
- **F, Satz zur Folge (2026-12-07).** Engpass und Grundsätze: je Wahl ein Satz. Entschieden: der Satz der gewählten (ohne Wahl der geltenden) Wahl steht als Lesezeile im Kopf; Felder bleiben zweizeilig.
- **KZ1 bis KZ4 (2026-12-08).** KZ1: nach angenommenem Kredit oder Tilgen schließt das Sheet zur Herkunft. KZ2: ohne freien Rahmen bzw. im Dispo sind die Chips gesperrt, der Grund steht als Lesezeile, der Kontor-Eintrag bleibt bedienbar. KZ3: ein Reiterwechsel verwirft die Wahl. KZ4: der Bogen der Folge per Griff wirkt wie „Weiter“. Nachzug in Wirtschaft und Abrechnung (UI Requirements, Edge Cases) und 17 (Edge Cases): erledigt.
- **UR18, Systemgeste im Bogen der Folge (Entscheidung des Nutzers 2026-12-09).** Die Systemgeste Zurück wirkt im Bogen der Folge wie der Griff und wie „Weiter“; die Folge geht weiter (wie Wirtschaft und Abrechnung, UI Requirements). Nachzug in 17 Regel 18 und Edge Cases: erledigt (KO-OQ-9).
- **KO13, `daumen_oben` auf 320 × 568 ohne Felder.** 17 nannte im Text das untere Drittel (385,3), im Beispiel der Formel 360. Entschieden (2026-12-08): das Drittel gilt, wie in `brennpunkt.md` und `panels.md`. Nachgezogen: 17 nennt im Beispiel und in AC-3 385,3.
