# UX Spec: Panels

> **Status**: Approved (freigegeben vom Nutzer am 2026-12-14)
> **Author**: Nutzer + Claude (`/ux-design`, `ux-designer`-Linse; Lean-Modus)
> **Last Updated**: 2026-12-24 (Eingang zum Linien-Panel über die Zielkarte von Einstieg, „Takt ändern“ und „Schiff zuteilen“: Player Context, Navigation, Eingänge, States, Interaction Map, neu PN-17; Entscheidung des Nutzers 2026-12-24, neuer Einstieg); zuvor 2026-12-22 (Entscheidung des Nutzers 2026-12-22: Eingang zum Linien-Panel über „Zur Linie“ im Sheet mit den Ergebniskarten); zuvor 2026-12-14 (Freigabe durch den Nutzer: PN-OQ-11 entschieden, „Zur Linie ›“ beim ausscheidenden Schiff, solange die Linie besteht; Infokarte Fremde Linie und Platzhalter-Schrift als bekannte offene Punkte); zuvor 2026-12-10 (OQ-PJ-7 aus `design/player-journey.md`: Journey Phase(s) und Player Context auf die Journey-Map verwiesen und abgeglichen); zuvor 2026-12-09 (Entscheidungen des Nutzers 2026-12-09: UR16 grenzt den Sprung des Kopfs aus UR14 ab, `liste_min` als Höhe des Eintrags (UR17); PN-OQ-12 erledigt); zuvor 2026-12-09 (UX-Review: N18, UR5–UR7); zuvor 2026-12-08 (Grenze von „+“ nach Z2; Stufe und Schalter „Darstellung“ aus `design/accessibility-requirements.md`)
> **Journey Phase(s)**: jeder Besuch: auf der Karte nachsehen, bevor oder nachdem eingegriffen wird (`design/player-journey.md`, Phasen 1 „Erster Kontakt“ bis 5 „Gewohnheit“, Schwerpunkt Phase 4 „Tiefenentdeckung“)
> **Platform Target**: wie `design/ux/hauptbildschirm.md`: Web-Export für iPhone Safari, nur Hochformat, nur Touch mit einem Finger
> **Template**: UX Spec
> **Quellen**: `design/gdd/entscheidungs-oberflaeche.md` (17), `design/gdd/engpass-und-grundsaetze.md`, `design/gdd/fracht-und-nachfrage.md`, `design/gdd/ereignisse.md`, `design/gdd/liniennetz-und-takt.md`, `design/gdd/schiffe-und-reisen.md`, `design/gdd/ki-reederei.md`, `design/gdd/karte-und-netzdarstellung.md`, `design/gdd/investitionen-und-netzstile.md`, `design/gdd/nachweis.md` (N18), `design/gdd/einstieg.md` (19), `design/art/art-bible.md`
> **Mockups**: `design/ux/mockups/panels-*.png`
> **Baut auf**: `design/ux/hauptbildschirm.md` (Schriftrollen, Zonen, Pille, Druckzustand), `design/ux/brennpunkt.md` (Feld, Prognose-Zeile, Feldhöhe nach Bildbreite, Knopftext)

Diese Spec deckt vier Oberflächen ab: Hafen-Panel, Linien-Panel, Schiffs-Panel und die Infokarte einer fremden Linie (17 Regel 8). Inhalte und Wortlaute gehören den Fachsystemen; diese Spec legt Form, Ort und Ablauf fest.

---

## Purpose & Player Need

**Hafen-Panel.** Der Spieler will wissen: *Was ist an diesem Hafen los?* Fracht, Kai, Schiffe, Linien und ein laufendes oder angekündigtes Ereignis stehen an einem Ort. Von hier geht es weiter zu den Maßnahmen eines Brennpunkts, zum Kaikauf, zum Grundsatz „Kurz laden“, zu einer Linie oder einem Schiff. Das Panel sendet kein Kommando (17 Regel 8).

**Linien-Panel.** Der Spieler will wissen: *Läuft diese Linie im Takt, und was ändere ich?* Er liest Lage, Takt und Schiffszahl und ändert Takt oder Schiffszahl über zwei Felder mit Prognose-Zeile. Das Auflösen der Linie läuft im Bestätigungsstreifen (17 Regel 7).

**Schiffs-Panel.** Der Spieler will wissen: *Wo ist dieses Schiff, was lädt es, wann kommt es an?* Nur lesen; „Zur Linie“ führt zu seiner Linie.

**Fremde Linie.** Der Spieler will wissen: *Wem gehört das?* Eine Infokarte ohne Knöpfe erklärt, dass er hier nichts steuern kann (KI-Reederei, UI Requirements).

Ohne diese Oberflächen könnte der Spieler die Karte nicht befragen; er sähe Zustände, aber nicht ihren Grund.

---

## Player Context on Arrival

- **Wann:** in jedem Besuch, meist vor oder nach dem Bearbeiten der Brennpunkte. Der Spieler tippt auf der Karte etwas an, das ihm auffällt, oder kommt aus einem Brennpunkt-Sheet („Hafen ansehen“).
- **Stimmung:** Neugier statt Auftrag. Er will verstehen, bevor er eingreift. Kein Zeitdruck (Säule 4).
- **Freiwillig oder geschickt:** immer freiwillig. Das Spiel öffnet keines dieser Panels von selbst. Auch Einstieg (19) öffnet keines von selbst: Er ruft die Karte und in Teil 2 über 17 das Brennpunkt-Sheet (Einstieg, Regeln 5 und 10). Das Linien-Panel öffnet er nur, wenn der Spieler auf der Zielkarte „Takt ändern“ oder „Schiff zuteilen“ tippt (17 Regel 27; Einstieg Regeln 6, 15 und 16) (Entscheidung des Nutzers 2026-12-24, neuer Einstieg).
- **Aus der Zielkarte:** Der Spieler kommt mit einem Vorschlag, oft in seinen ersten Minuten: Er soll den Takt verdichten oder einer Linie ohne Schiff eines geben. Das Panel steht wie nach einem Kartentreffer, ohne Vorauswahl; Stufe und Zahl wählt er selbst.

*Journey:* Hafen- und Linien-Panel sind wichtigste Oberflächen in Phase 4 „Tiefenentdeckung“, mit einer Ankunft, bei der die eigene Arbeitsweise steht und ihre Grenzen sichtbar werden, und der Frage „Wohin wächst mein Netz, und gibt es einen besseren Weg?“; die fremde Linie belebt die Karte schon ab Phase 2 „Orientierung“ (`design/player-journey.md`, Phasen 2 und 4, Critical Moments „Erstes angekündigtes Ereignis“ und „KI-Reederei wird Maßstab“).

---

## Navigation Position

- Karte → **Hafen-Panel (Ebene 1)** → Linien- oder Schiffs-Panel (Ebene 2; der Stapel rückt nach, 17 Regel 5).
- Karte → **Linien-Panel (Ebene 1)** → Schiffs-Panel (Ebene 2).
- Zielkarte von Einstieg → „Takt ändern“ oder „Schiff zuteilen“ → **Linien-Panel (Ebene 1)** (17 Regel 27) (Entscheidung des Nutzers 2026-12-24, neuer Einstieg).
- Brennpunkt-Sheet → **Hafen-Panel (Ebene 2)**.
- Schiffs-Panel → „Zur Linie“ → **Linien-Panel (Ebene 2)**; das Schiffs-Panel wird Ebene 1.
- Karte → **Fremde Linie (Ebene 1)**; von dort geht es nicht weiter.

Mockup: `design/ux/mockups/panels-block1.png`. Errata (behoben im Bild vom 2026-12-09): Das frühere Bild „Hafen-Panel“ zeigte den Eintrag „Kai kaufen“. Es gilt „Kai bauen“, der Verweis wie im Brennpunkt-Sheet (17 AC-33, Investitionen und Netzstile, Verweise aus Brennpunkten); „Kai kaufen“ ist der Eintrag im Investieren-Blatt und der Titel seines Streifens (`investieren.md`, IV-3).

---

## Entry & Exit Points

**Eingänge**

| Oberfläche | Von | Auslöser | Ruf an die Karte |
| ---- | ---- | ---- | ---- |
| Hafen-Panel | Karte | Treffer Hafen; ein Rumpf ohne Linie (Überführung, Reede) trifft den nächsten Hafen (Karte Regel 15) | Hafenauswahl |
| Hafen-Panel | Brennpunkt-Sheet eines Hafens | „Hafen ansehen“ (liegt am Hafen ein Brennpunkt, meldet die Karte den Brennpunkt) | Hafenauswahl |
| Linien-Panel | Karte | Treffer eigene Linie, auch über einen Rumpf | Linienfilter |
| Linien-Panel (Ebene 1) | Zielkarte von Einstieg | „Takt ändern“: Startlinie, ersatzweise die eigene aktive Linie mit Schiff und kleinster `quelle` (`einstieg.md`, Interaction Map; 17 Regel 27) (Entscheidung des Nutzers 2026-12-24, neuer Einstieg) | Linienfilter |
| Linien-Panel (Ebene 1) | Zielkarte von Einstieg | „Schiff zuteilen“: eigene Linie ohne Schiff, beim Ziel Fernlinie die Fernlinie, bei mehreren die mit der kleinsten `quelle` (`einstieg.md`, Interaction Map; 17 Regel 27) (Entscheidung des Nutzers 2026-12-24, neuer Einstieg) | Linienfilter |
| Linien-Panel | Hafen-Panel | Eintrag in „Linien je Hafen“ | Linienfilter |
| Linien-Panel | Schiffs-Panel | „Zur Linie“ | Linienfilter |
| Linien-Panel (Ebene 2) | Sheet mit den Ergebniskarten | „Zur Linie“ unter der Karte; Umriss-Knopf wie im Schiffs-Panel, volle Breite, mindestens 48 dp hoch (Entscheidung des Nutzers 2026-12-22) | Linienfilter |
| Schiffs-Panel | Linien-Panel | Eintrag in „Schiffe dieser Linie“ | keiner |
| Schiffs-Panel | Hafen-Panel | Eintrag der Schiffsliste | keiner |
| Fremde Linie | Karte | Treffer fremde Linie | keiner |
| alle | Ebene 2 darüber | „‹ Zurück“ | wie beim Öffnen |

**Ausgänge**

| Von | Nach | Auslöser | Hinweis |
| ---- | ---- | ---- | ---- |
| Hafen-Panel | Brennpunkt-Sheet | „Maßnahmen ansehen“ | Spec `brennpunkt` |
| Hafen-Panel | Investieren-Blatt (Ebene 2) | Kaikauf | 17 Regel 8; Spec `investieren` |
| Hafen-Panel | Grundsätze-Blatt (Ebene 2), Reiter Bei Stau | „Kurz laden einstellen“ | Spec `kontor` |
| Hafen-Panel | Linien- oder Schiffs-Panel (Ebene 2) | Listeneintrag | – |
| Linien-Panel | bleibt | „Takt setzen“ oder „Schiffszahl setzen“, angenommen | **sendet ein Kommando** (`takt_setzen`, `schiffszahl_setzen`) |
| Linien-Panel | Hauptbildschirm | „Linie auflösen“ im Bestätigungsstreifen, angenommen | **sendet `linie_aufloesen`**, nicht umkehrbar. nach der Annahme schließt der Stapel, weil die Linie nicht mehr besteht (Z1, Open Questions) |
| Linien-Panel | Schiffs-Panel (Ebene 2) | Eintrag in „Schiffe dieser Linie“ | – |
| Schiffs-Panel | Linien-Panel | „Zur Linie“ | – |
| alle | Hauptbildschirm | Griff ziehen, Kartentreffer „leer“, Systemgeste in Ebene 1 | eine Wahl ist verworfen, nichts gesendet |
| alle | anderes Panel oder Sheet | Kartentreffer | ersetzt den Stapel |

Unumkehrbar sind nur der Kaikauf (Spec `investieren`) und das Auflösen einer Linie; beide laufen über den Bestätigungsstreifen. Takt und Schiffszahl lassen sich mit einer neuen Maßnahme zurücknehmen.

---

## Layout Specification

Mockup: `design/ux/mockups/panels-block2.png`. Errata (behoben im Bild vom 2026-12-09): Die früheren Bilder des Linien-Panels zeigten „Schiffe dieser Linie · 4 Schiffe ›“ als einen Sammeleintrag. Es gilt das Wireframe unten: „Schiffe dieser Linie“ ist der Name der Liste, jedes Schiff ist ein eigener Eintrag, der das Schiffs-Panel öffnet (17 Regel 8 und Edge Cases, lange Listen; PN-11). Alle vier Oberflächen sind Sheets nach 17 (Formel `sheet_oben`, `daumen_oben`). Es gelten aus `brennpunkt.md`: Feld (zweizeilig, gewählt, gesperrt, gesetzt), Prognose-Zeile, Feldhöhe nach Bildbreite (K10), Knopftext (K9). Entschieden vom Nutzer am 2026-12-07: H1 A, T Stufen-Chips, P8 A, A letzter Listeneintrag.

### ASCII Wireframe

**Hafen-Panel (Referenz 390 × 844)**

```
┌──────────────────────────────┐
│ Karte (Fokus Hafen)          │
├──────────── ═ ───────────────┤ sheet_oben (kf_oben + karte_rest)
│ ‹ Zurück  Rotterdam · Kai    │ Titel (nur Ebene 2 mit Zurück)
│ ⌃ Mehr Fracht · endet in 20 h│ Lesezeilen, scrollen im Kopf
│ Wartend 1 240 TEU · …        │
│ Kais: 1, belegt 1 · …        │
│ …                          ▐ │ Scrollbalken
╞══════════════════════════════╡ daumen_oben 556
│ Maßnahmen ansehen          › │ Listenbereich, scrollt in sich
│ Kai bauen                  › │
│ Kurz laden einstellen      › │
│ Linie Nord · hinkt         › │
│ … scrollt · 3 weitere        │
└──────────────────────────────┘
```

**Linien-Panel**

```
├──────────── ═ ───────────────┤
│ Linie Nord · hinkt           │ Titel
│ Soll 6 h, Ist 12 h · …       │ Lesezeilen
│ ⋎ Damit bleibt der Nachweis …│ N18-Warnung, nur bei Wahl
╞══════════════════════════════╡ daumen_oben 474
│ Feeder · hin, 180 TEU      › │ Liste: Schiffe der Linie,
│ … Linie auflösen             │ zuletzt „Linie auflösen“
│ ╭ 24 h │ 12 h │ 8 h │ 6 h ╮  │ Feld Takt (96)
│ ╰ ┅ Plus · klein · lohnt bald╯│
│ ╭ − │ 4 → 6 Schiffe │ + │Bedarf╮│ Feld Schiffszahl (116)
│ │ Vorschau-Satz              │ │
│ ╰ ┅ Plus · mittel · …       ╯│
│ [   Schiffszahl setzen    ]  │ Primärknopf (knopf_zone 64)
└──────────────────────────────┘
```

**Schiffs-Panel** und **Fremde Linie**: Titel und Lesezeilen über `daumen_oben`; darunter beim Schiffs-Panel nur der Umriss-Knopf „Zur Linie ›“, bei der Fremden Linie nichts.

### Layout Zones

| Oberfläche | Fixture | `daumen_oben` | Felder | Herleitung |
| ---- | ---- | ---- | ---- | ---- |
| Hafen-Panel, Schiffs-Panel, Fremde Linie | REF 390 × 844 | 555,7 | – | `daumen_h` = Drittel 254,3 (kein Feld) |
| | SE 375 × 667 | 451,3 | – | Drittel 215,7 |
| | 320 × 568 | 385,3 | – | Drittel 182,7 |
| Linien-Panel | REF | 474 | Takt 96, Schiffszahl 116 | `bedien_h` 96 + 116 + 64 = 276, + `liste_min` 60 = 336 |
| | SE | 291 | 116, 136 | längste Prognose-Zeile 323 dp passt nicht (K10): je Feld +20; 376 |
| | 320 | 192 | 116, 136 | 376; über dem Sheet bleiben 112 dp Karte (siehe BP-OQ-3) |

- **Kopf.** Beginnt bei `sheet_oben` und reicht bis `daumen_oben`. Passen die Lesezeilen nicht, scrollt der Kopf in sich; ein Scrollbalken zeigt es (H1 A, 17 Formel `sheet_oben`). Der Titel scrollt nie mit. Auf 320 × 568 bleibt auch ein zweizeiliger Titel stehen, die Lesezeilen scrollen darunter im Kopf, und ein Hinweis „scrollt“ zeigt, dass mehr Inhalt kommt (UR6, Entscheidung des Nutzers 2026-12-09).
- **N18-Warnung.** Besteht im Linien-Panel eine Wahl und meldet die Lesesicht `verdraengt_bei_naechstem_eingriff`, steht die Warnung als unterste Lesezeile des Kopfs über `daumen_oben`. Sie ist eine Kopfzeile; `daumen_oben` ändert sich nicht (17 Regel 10). Erscheint sie, springt der Kopf ohne Animation an sein Ende, sodass die Warnung direkt über `daumen_oben` steht; der Spieler kann danach wieder nach oben scrollen (UR14, Entscheidung des Nutzers 2026-12-09). Im Linien-Panel gibt es keinen Hinweis „Ohne eigenen Nachweis“; die Warnung ist hier immer die unterste Lesezeile, der Sprung an das Ende zeigt sie also immer. Stehen in einem Sheet Warnung und Hinweis zugleich und reicht der Platz nicht, springt der Kopf auf die Warnung, nicht an sein Ende (UR16, Entscheidung des Nutzers 2026-12-09; 17 Regel 10, `brennpunkt.md`).
- **Listenbereich.** Beginnt bei `daumen_oben` und endet über den Feldern oder dem Knopf. Er zeigt mindestens einen Eintrag (`liste_min` 60, die Höhe eines Eintrags; UR17) und scrollt in sich; der letzte sichtbare Platz trägt unten „scrollt · N weitere“ mit Verlauf. Kein Eintrag wird über `daumen_oben` gezeichnet.
- **Felder und Knopfzeile** liegen fest am unteren Rand über `safe_u`; sie scrollen nie.
- **Feldhöhen.** Takt 96 dp (Chipzeile 52 + Prognose-Zeile), Schiffszahl 116 dp (Zählerzeile 40 + Vorschau-Satz zweizeilig + Prognose-Zeile). Passt die längste Prognose-Zeile nicht in eine Zeile, wächst das Feld um 20 dp; die Höhe gilt je Bildbreite fest (K10, BP-OQ-2 hiermit für Panels beantwortet).

### Component Inventory

Muster-IDs aus `design/ux/interaction-patterns.md`; hier steht nur, was die Panels darüber hinaus festlegen.

| Element | Oberfläche | Muster | Form hier | Quelle |
| ---- | ---- | ---- | ---- | ---- |
| Sheet, Griff, Titel, „‹ Zurück“ | alle | R1, R2 | „‹ Zurück“ nur auf Ebene 2 | 17 Regel 5 |
| Lesezeile | alle | L1 | 24 dp, Nebentext 13; bricht um; scrollt im Kopf unter dem Titel (Layout Zones, UR6) | 17 |
| Ereignis-Zeile | Hafen | L1 | erste Lesezeile, Winkel ⌃/⌄ + Name fett + Restdauer | Ereignisse |
| N18-Warnung | Linie | L1 | unterste Lesezeile des Kopfs, nur bei Wahl und `verdraengt_bei_naechstem_eingriff`; Nachweis-Zeichen (offener Strich mit V-Knick, Knochenweiß) + Hinweistext des Nachweises, Nebentext Knochenweiß, bis 2 Zeilen; kein Zinnober, kein Messing; sperrt nichts | 17 Regel 10, Nachweis N18 |
| Verweis-Eintrag | Hafen | E2 | 60 dp: „Maßnahmen ansehen“ (nur bei Brennpunkt), „Kai bauen“, „Kurz laden einstellen“ | 17 Regel 8, P6 |
| Linien-Eintrag | Hafen | E1 | Name · Lage; öffnet Linien-Panel Ebene 2; höchstens 12 | Liniennetz |
| Schiffs-Eintrag | Hafen, Linie | E1 | Name · Zustand, Ladung; öffnet Schiffs-Panel Ebene 2. Im Linien-Panel bilden die Einträge die Liste „Schiffe dieser Linie“ | Schiffe und Reisen |
| „Linie auflösen“ | Linie | E1 | letzter Listeneintrag, ohne Pfeil, Umriss-Icon; öffnet den Bestätigungsstreifen | A, 17 Regel 7 |
| Bestätigungsstreifen | Linie | B1 | ersetzt Liste und Felder (Z3); „Auflösen“ als Umriss-Knopf mit Icon | 17 Regel 7 |
| Feld Takt | Linie | E3, E4, L2 | vier Chips ≈ 80 × 52: Abstand, Ringe, Schiffsbedarf; geltende Stufe 40 % mit „gilt“, nicht wählbar | T, Liniennetz AC-69 |
| Feld Schiffszahl | Linie | E3, E5, L2 | „Auf Bedarf“; Anzeige „4 → 6 Schiffe“; Vorschau-Satz. Grenzen: − bei 0, + bei aktuell + freie Schiffe mit dem Grund des Systems (`zu_wenig_schiffe`, Z2), höchstens `flotte_max` | P8 A, Schiffe und Reisen AC-58 |
| Gesperrt mit Grund | Linie | L3 | Grund am Zähler, „Netz holt auf“ am Primärknopf | 17 Regeln 9, 12 |
| Primärknopf | Linie | E6, B3 | „Takt setzen“ oder „Schiffszahl setzen“, je nach Wahl; ohne Wahl gesperrt; höchstens eine Wahl je Panel | 17 Regel 10 |
| Gesetzt | Linie | B4 | Kerbe und „Maßnahme gesetzt“ im Feld | 17 Regel 11 |
| „Zur Linie ›“ | Schiff | E6 | Umriss-Knopf volle Breite in der Knopfzeile; fehlt bei Schiff ohne Linie | 17 Regel 8 |
| Infokarte | Fremde Linie | – (Lücke der Bibliothek) | Sheet ohne Knopfzeile, nur Lesezeilen | KI-Reederei, 17 Regel 8 |
| Linienzeichen | Fremde Linie | – | Strich in Fremd 1 `#9C9888` vor der Hafenfolge | KI-Reederei |

### Information Hierarchy

1. **Titel**: Was ist das, und in welcher Lage? („Rotterdam · Kai“, „Linie Nord · hinkt“).
2. **Lesezeilen** in fester Reihenfolge nach der Frage des Spielers (UR7, Entscheidung des Nutzers 2026-12-09: diese Reihenfolge gilt; die Fachsysteme dürfen sie später ändern). Hafen: Ereignis, Fracht und Nachfrage, Ziele, Kai, wartende Schiffe, Umsteiger, „Hilft hier“, Schiffe je Zustand, Fußzeile. Linie: Takt Soll/Ist, Umlauf, Wartend hin/zurück, wartende Schiffe (Engpass und Grundsätze, 17 Regel 8), bei Wahl zuletzt die N18-Warnung. Schiff: Linie und Richtung (oder „Scheidet aus der Linie X aus“), Ziel und Ankunft, Ladung.
3. **Liste**: Wohin geht es weiter (Verweise vor Linien vor Schiffen).
4. **Felder und Knopf**: Was ändere ich (nur Linien-Panel).

Zurückgestellt ist nichts: Was nicht in den Kopf passt, ist durch Scrollen erreichbar.

---

## States & Variants

Mockup: `design/ux/mockups/panels-block3.png` (Bilder 1 bis 8; Stand 2026-12-09: Schiffe als Einzeleinträge, `daumen_oben` im Streifen 474). Nachweis-Warnung (N18): `design/ux/mockups/panels-n18.png` (Referenz: ohne Wahl, Takt gewählt, Schiffszahl gewählt, Streifen) und `design/ux/mockups/panels-n18-klein.png` (320 × 568, zweizeiliger Titel, Kopf an seinem Ende). Entscheidungen des Nutzers (2026-12-07): Z1 Stapel schließt nach dem Auflösen, Z2 Zähler sperrt an der Grenze, Z3 Streifen ersetzt Liste und Felder; übrige Zustände wie im Mockup. Senden, Wird gesichert, Abgelehnt, Nicht gesichert, Nicht Live, Keine Prognose und Lesesicht fehlt gelten wie in `brennpunkt.md` (States & Variants) und werden hier nur genannt, wo die Panels abweichen.

**Linien-Panel**

| Zustand / Variante | Auslöser | Was sich ändert |
| ---- | ---- | ---- |
| Ohne Wahl | Panel öffnet | Takt-Feld zeigt „Takt wählen“, Schiffszahl-Feld „Bedarf N“. Kein Lauf der Prognose (17 Regel 14); Primärknopf „Takt setzen“ gesperrt |
| Aus der Zielkarte | „Takt ändern“ oder „Schiff zuteilen“ | wie „Ohne Wahl“: keine Stufe und keine Zahl vorgewählt, nichts gesendet. Die Zielkarte ist ausgeblendet, solange der Stapel offen ist, und kommt mit Ruhe wieder (17 Regel 27) (Entscheidung des Nutzers 2026-12-24, neuer Einstieg) |
| Linie vor dem Öffnen aufgelöst | Tipp auf „Takt ändern“, die Linie besteht nicht mehr | 17 öffnet nichts und bleibt in Ruhe; Einstieg bestimmt sein Ziel mit dem nächsten Snapshot neu (17 Edge Cases) (Entscheidung des Nutzers 2026-12-24, neuer Einstieg) |
| Takt gewählt | Tipp auf einen Chip | Chip mit Umriss 3 dp; Prognose-Zeile im Takt-Feld; Primärknopf „Takt setzen“ frei. Zweiter Tipp hebt auf, Tipp auf einen anderen Chip wechselt. Eine Wahl im Schiffszahl-Feld ist verworfen (eine Wahl je Panel, 17 Regel 10) |
| Schiffszahl gewählt | Ziel ≠ aktuell über −, + oder „Auf Bedarf“ | Feld mit Umriss 3 dp, Anzeige „4 → 6 Schiffe“, Vorschau-Satz, Prognose-Zeile; Primärknopf „Schiffszahl setzen“. Ziel zurück auf aktuell hebt die Wahl auf (P8). Eine Takt-Wahl ist verworfen |
| Nachweis-Warnung (N18) | Wahl besteht (Takt oder Schiffszahl) und die Lesesicht meldet `verdraengt_bei_naechstem_eingriff` | Warnung als unterste Lesezeile des Kopfs über `daumen_oben`: Nachweis-Zeichen und Hinweistext des Nachweises („Damit bleibt der Nachweis ab {Wochentag} {Uhrzeit} ohne Ergebnis.“). Sie sperrt nichts und kostet keinen Tipp; der Primärknopf bleibt frei. Erscheint sie, springt der Kopf ohne Animation an sein Ende, damit sie auch auf 320 × 568 sichtbar ist (UR14, Entscheidung des Nutzers 2026-12-09). Ohne Wahl oder nach Aufheben der Wahl entfällt sie (17 Regel 10, Nachweis N18) |
| 3 · Zähler an der Grenze | Ziel = aktuell + freie Schiffe, oder Ziel = 0 | + beziehungsweise − mit 40 %, ohne Wirkung. An der oberen Grenze steht der Grund des Systems („Nur 2 freie Schiffe.“, `zu_wenig_schiffe`) als Zeile 1 des Vorschau-Satzes in Knochenweiß (Z2) |
| „Auf Bedarf“ nicht möglich | Bedarf = aktuell oder Bedarf > aktuell + frei | „Auf Bedarf“ gesperrt; bei zu wenig Schiffen springt es auf die Grenze und zeigt den Grund |
| Geltende Stufe | immer | Chip der geltenden Stufe 40 %, „gilt“, nicht wählbar (Liniennetz AC-69, `takt_unveraendert` entsteht so nicht) |
| 1 · Senden | Tipp auf den Primärknopf | wie `brennpunkt.md` Zustand 3; das nicht gewählte Feld und die Liste sind bis zur Antwort gesperrt |
| 2 · Angenommen | Kern bestätigt | Panel bleibt offen. Takt: die neue Stufe ist die geltende („gilt“), Zeile 2 trägt Kerbe und „Maßnahme gesetzt“. Schiffszahl: die Zahl ist die neue aktuelle, Zeile 2 trägt Kerbe und „Maßnahme gesetzt“. Lesezeilen folgen beim nächsten Snapshot |
| 4 · Abgelehnt | Kern lehnt ab (etwa weil sich die Zahl freier Schiffe geändert hat) | Grund in Knochenweiß an Stelle des Vorschau-Satzes oder der Prognose-Zeile; Wahl bleibt; ohne Bewegung (P2) |
| Nicht Live | `kern_status()` nicht Live | Primärknopf „Netz holt auf“, gesperrt (P4); Wahl bleibt |
| 5 · Bestätigungsstreifen | Tipp auf „Linie auflösen“ | Streifen ersetzt Liste und Felder (Z3): Titel „Linie Nord auflösen?“, Text von Liniennetz und Takt mit Zahl der Schiffe und „danach unzugeteilt“ (AC-73). Knopfzeile: „Abbrechen“ links, „Auflösen“ rechts als Umriss-Knopf mit Icon, kein Zinnober (17 Regel 7). Eine Wahl ist verworfen |
| Streifen mit Nachweis-Warnung (N18) | Streifen offen und die Lesesicht meldet `verdraengt_bei_naechstem_eingriff` | Warnung als Zeile im Text des Streifens, mit Nachweis-Zeichen und Hinweistext; „Auflösen“ bleibt frei (17 Regel 7 und 10, B1) |
| Streifen abgebrochen | „Abbrechen“ | Panel wie vor dem Streifen, ohne Wahl |
| Aufgelöst | Kern bestätigt `linie_aufloesen` | Der Stapel schließt (Z1); die Karte zeigt die Schiffe als unzugeteilt. Nichts bleibt von der Linie offen |
| Linie verschwindet bei offenem Panel | nur über den Spielstand denkbar (Laden, neuer Besuch) | Der Stapel schließt (17 Edge Cases, neuer Besuch) |
| Linie ohne Schiffe | aktuell 0 | Liste zeigt nur „Linie auflösen“; − gesperrt |
| 7 · Schmales Bild | 320 × 568 oder SE | Felder 116 und 136 dp (Layout Zones), `daumen_oben` 192 auf 320. Der Kopf ist dort 80 dp hoch (`sheet_oben` 112 bis `daumen_oben` 192); Platz für eine Lesezeile, der Rest scrollt dort. Erscheint die N18-Warnung, springt der Kopf an sein Ende, wo sie als unterste Lesezeile steht (UR14, Entscheidung des Nutzers 2026-12-09; zum Sprung bei zugleich stehendem Hinweis „Ohne eigenen Nachweis“ UR16, 17 Regel 10). Ein zweizeiliger Titel bleibt stehen; die Lesezeilen scrollen darunter, der Hinweis „scrollt“ zeigt mehr Inhalt (UR6). Chips 63 dp breit: Ringe und Bedarf untereinander, Schrift 12. Bei Schriftrollen × 1,3 (Reserve 130 %, BF2 A) bricht kein Chip-Text ab und nichts überlappt (Localization, PN-16) |

**Hafen-Panel**

| Zustand / Variante | Auslöser | Was sich ändert |
| ---- | ---- | ---- |
| Mit Brennpunkt | 9 meldet einen Brennpunkt am Hafen | erster Listeneintrag „Maßnahmen ansehen“; Titel „Rotterdam · Kai“ (Art des Engpasses) |
| 6 · Ohne Brennpunkt | kein Brennpunkt | „Maßnahmen ansehen“ fehlt, die übrigen Verweise rücken nach oben; Titel nur der Name |
| Ereignis läuft / angekündigt | Ereignisse, Lesesicht | erste Lesezeile mit Winkel ⌃ (läuft, „endet in …“) oder ⌄ (angekündigt, „beginnt in …“), Name fett |
| Kein Ereignis | – | Zeile entfällt |
| Aufteilung mit Wert 0 | eine Zeile der Hafenaufteilung (Am Kai, Wartet auf Kai, Wartet auf Abfahrt, Frei auf Reede, freie Schiffe je Klasse) hat den Wert 0 | Zeile entfällt (Schiffe und Reisen, UI Requirements, AC-57; UR5, Entscheidung des Nutzers 2026-12-09) |
| Leere Angabe | jede andere Lesezeile ohne Angabe, etwa kein „Hilft hier“ | Zeile bleibt mit „–“; die Reihenfolge der übrigen Zeilen ändert sich nie |
| Kaikauf nicht möglich | Investitionen meldet Grund | „Kai bauen“ bleibt Eintrag; der Grund steht im Investieren-Blatt, nicht hier |
| Viele Linien und Schiffe | mehr Einträge als Platz | Liste scrollt in sich, „scrollt · N weitere“ (17 Edge Cases) |
| Ebene 2 | aus „Hafen ansehen“ | mit „‹ Zurück“ |

**Schiffs-Panel**

| Zustand / Variante | Auslöser | Was sich ändert |
| ---- | ---- | ---- |
| Zugeteilt | Schiff fährt für eine Linie | Lesezeilen Linie und Richtung, Ziel und Ankunft, Ladung; Umriss-Knopf „Zur Linie ›“ |
| 8 · Unzugeteilt | Reede, Überführung oder Linie aufgelöst | ohne „Zur Linie“; Lesezeilen sagen, wo es liegt oder wohin es die laufende Reise beendet: auf Reede „Frei auf Reede in Hafen X“ ohne Richtungszeile (Schiffe und Reisen AC-57) |
| Ausscheidend | `ausscheidend` (nach dem Senken der Schiffszahl) | Lesezeilen „Scheidet aus der Linie X aus“ und „Danach frei auf Reede in Hafen X“; mit Ladung dazu „Ladung geht bei Ankunft zurück an den Hafen.“ (Schiffe und Reisen, UI Requirements, AC-57). Besteht die Linie noch (Schiffszahl gesenkt, Schiffe und Reisen Regel 6), steht der Umriss-Knopf „Zur Linie ›“; die Lesezeile „Scheidet aus der Linie X aus“ ist der Hinweis, ein eigener Knopftext entfällt. Nach `linie_aufgeloest` (Schiffe und Reisen Regel 16) steht kein „Zur Linie“, die Lesezeilen bleiben (PN-OQ-11, entschieden 2026-12-14) |
| Zustand ändert sich bei offenem Panel | neuer Snapshot | Lesezeilen folgen ohne Übergang |

**Fremde Linie**

| Zustand / Variante | Auslöser | Was sich ändert |
| ---- | ---- | ---- |
| Standard | Kartentreffer | Name der KI-Reederei, Linienzeichen Fremd 1, Hafenfolge, Takt und Schiffszahl, Satz „Fremde Linie. Keine Maßnahmen, keine Prognose. Welt-Ladung lädt, wer zuerst kommt.“ Keine Knöpfe |
| Linie der KI aufgelöst bei offener Karte | neuer Snapshot | Karte bleibt bis zum Schließen; Lesezeilen zeigen den letzten Stand (Vorschlag, Open Questions) |

Für alle vier: Querformat, Einstieg-Schritt und neuer Besuch wie `brennpunkt.md`.

---

## Interaction Map

Eingabe: nur Touch, ein Finger, wie `hauptbildschirm.md`.

| Element | Geste | Sofortige Rückmeldung | Ergebnis |
| ---- | ---- | ---- | ---- |
| Listeneintrag (Verweis, Linie, Schiff) | Tipp | Druckzustand: Fläche Knochen-Zwei 25 % (UR7, Entscheidung des Nutzers 2026-12-09; vormals BP-OQ-8) | Ziel-Oberfläche als Ebene 2; der Stapel rückt nach (17 Regel 5) |
| „Maßnahmen ansehen“ | Tipp | Druckzustand | Brennpunkt-Sheet als Ebene 2 |
| „Kai bauen“ | Tipp | Druckzustand | Investieren-Blatt als Ebene 2 mit dem Kai dieses Hafens und offenem Bestätigungsstreifen |
| „Kurz laden einstellen“ | Tipp | Druckzustand | Grundsätze-Blatt als Ebene 2, Reiter Bei Stau |
| „Takt ändern“, „Schiff zuteilen“ (Zielkarte von Einstieg) | Tipp | Druckzustand (`einstieg.md`) | Linien-Panel als Ebene 1 ohne Wahl; kein Kommando (17 Regel 27) (Entscheidung des Nutzers 2026-12-24, neuer Einstieg) |
| Takt-Chip | Tipp | Druckzustand, dann Umriss 3 dp | wählt die Stufe; zweiter Tipp hebt auf |
| Chip „gilt“ | Tipp | keine | nichts |
| − / + | Tipp | Druckzustand | Ziel −1 / +1; jeder Tipp zählt (P8); an der Grenze ohne Wirkung |
| „Auf Bedarf“ | Tipp | Druckzustand | Ziel = Bedarf, höchstens bis zur Grenze |
| Primärknopf | Tipp | Druckzustand bis zur Antwort | sendet `takt_setzen` oder `schiffszahl_setzen` |
| „Linie auflösen“ | Tipp | Druckzustand | öffnet den Bestätigungsstreifen (150 ms) |
| „Auflösen“ im Streifen | Tipp | Druckzustand bis zur Antwort | sendet `linie_aufloesen`; nach Annahme schließt der Stapel |
| „Abbrechen“ im Streifen | Tipp | Druckzustand | Streifen zu (150 ms) |
| „Zur Linie ›“ | Tipp | Druckzustand | Linien-Panel als Ebene 2; das Schiffs-Panel wird Ebene 1 |
| „‹ Zurück“, Griff, Karte, Systemgeste | wie `brennpunkt.md` | | eine Wahl oder ein offener Streifen ist verworfen, nichts gesendet |
| Kopf mit Lesezeilen | Wischen senkrecht | scrollt | nur Ansicht; am oberen Ende des Kopfs zieht der Griff das Sheet |
| Lesezeilen, Infokarte | Tipp | keine | nichts |

- Während Senden verfallen alle Tipps (17 Edge Cases).
- Langdruck auf − oder + zählt nicht schneller (Vorschlag; kein Zeitdruck, Säule 4).

---

## Data Requirements

| Daten | Quelle | Lesen/Schreiben | Hinweis |
| ---- | ---- | ---- | ---- |
| Kai, Stau, „Hilft hier“, Grundsatz | Engpass und Grundsätze, Lesesicht | lesen | Hafen-Panel |
| Wartende Schiffe der Linie | Engpass und Grundsätze, Lesesicht | lesen | Linien-Panel (17 Regel 8) |
| `verdraengt_bei_naechstem_eingriff`, Hinweistext | Nachweis über `LesesichtPort` | lesen | Linien-Panel, nur bei Wahl oder offenem Streifen (17 Regel 10, Nachweis N18, AC-77) |
| Wartend, Ziele, Nachfrage | Fracht und Nachfrage, Lesesicht | lesen | Hafen-Panel; wartend je Richtung im Linien-Panel |
| Ereigniszeile | Ereignisse, Lesesicht Regel 13 | lesen (weich) | fehlt sie, entfällt die Zeile |
| Linien je Hafen, Takt, Ist-Abstand, Lage | Liniennetz und Takt, Lesesicht | lesen | |
| Schiffe je Zustand, Schiffsliste, Schiffszahl, Bedarf, freie Schiffe, Vorschau-Satz | Schiffe und Reisen, Lesesicht | lesen | freie Schiffe bestimmen die Grenze des Zählers (Z2) |
| Brennpunkt am Hafen | Brennpunkte und Maßnahmen | lesen | nur ob es ihn gibt |
| Infokarte | KI-Reederei (`ki_name`, Linie) | lesen (weich) | |
| Annehmbarkeit | `KommandoPort.kommando_pruefen` | lesen (wirkungsfrei) | je Chip und Zielzahl beim Öffnen und je Snapshot |
| Prognose | Prognose | lesen | nur bei Wahl (17 Regel 14) |
| Zustand des Kerns | `LesesichtPort.kern_status()` | lesen | |
| Wahl, Zielzahl, Streifen offen | 17 | eigener Zustand | nur im offenen Panel |
| Bestätigte Maßnahme oder Auflösung | `KommandoPort.kommando_senden` | **schreiben** (ein Kommando) | `takt_setzen`, `schiffszahl_setzen`, `linie_aufloesen` |

---

## Events Fired

| Aktion des Spielers | Signal | Daten |
| ---- | ---- | ---- |
| Hafen- oder Linien-Panel öffnet | Ruf an die Karte | Hafenauswahl bzw. Linienfilter (Entry & Exit) |
| Wahl, Aufheben, Wechsel | Kandidat an die Prognose; Vorschau an die Karte | gewählte Änderung |
| Primärknopf, „Auflösen“ | Kommando an den Kern | `takt_setzen`, `schiffszahl_setzen`, `linie_aufloesen` |
| Schließen, Ersetzen des Stapels | Ende des Fokus an die Karte | – |

Keine Analytik im MVP, kein Ton.

---

## Transitions & Animations

| Übergang | Dauer und Kurve | Reduzierte Bewegung |
| ---- | ---- | ---- |
| Panel öffnet, Fokus der Karte | wie `brennpunkt.md` (100 ms erstes Bild, 200 ms Fokus) | sofort |
| Stapel rückt nach | 150 ms Überblendung (17 Visual/Audio, „Ebene 2 ersetzt Ebene 1 und zurück“; UR7, Entscheidung des Nutzers 2026-12-09; vormals BP-OQ-8) | sofort |
| Bestätigungsstreifen auf und zu | 150 ms (17 Visual/Audio) | sofort |
| Stapel schließt nach dem Auflösen | 150 ms nach unten | sofort |
| Wahl, Zielzahl, „gilt“ wechselt | ohne Übergang | – |
| Lesezeilen, Listeneinträge ändern sich mit dem Snapshot | ohne Übergang | – |

Kein Federn, kein Pulsieren, kein Tipp-Echo (17 Game Feel).

---

## Input Method Completeness Checklist

Mockup: `design/ux/mockups/panels-block4.png` (Stand 2026-12-09: Bild 4 mit Hinweis „scrollt“ nach UR6). Unterstützt ist nur Touch, wie `hauptbildschirm.md`. Tastatur, Gamepad und Maus entfallen.

**Touch**

- [x] Jedes bedienbare Element liegt unter `daumen_oben`: Listeneinträge, „Linie auflösen“, Chips, −, +, „Auf Bedarf“, Primärknopf, Knöpfe des Bestätigungsstreifens, „Zur Linie ›“ (17 Regel 1). Darüber liegen nur Lesezeilen, Griff und „‹ Zurück“.
- [x] Jedes Ziel misst mindestens 44 × 44 dp: Listeneintrag 60 dp hoch, Chip etwa 80 × 52 (auf 320 etwa 66 × 52, innen etwa 63 dp), − und + sichtbar 44 × 40 mit Trefferfläche 48 × 48 bis an den Feldrand, „Auf Bedarf“ 84 × 48, Knöpfe 48 hoch, „‹ Zurück“ 44 × 44.
- [x] Druckzustand sichtbar, solange der Finger liegt; Loslassen außerhalb ist kein Tipp.
- [x] Eine Änderung braucht zwei Tipps (wählen, setzen); das Auflösen braucht zwei Tipps und den Streifen.
- [x] Schließen auf drei Wegen: Griff, Karte, Systemgeste. Die Infokarte hat keinen eigenen Knopf.
- [x] Während Senden verfallen alle Tipps.
- [ ] Systemgeste Zurück: Technik im Web-Export offen (17 OQ-2, `hauptbildschirm.md` HB-OQ-5).

---

## Accessibility

Grundlage: Stufe Standard, Touch-Zuschnitt (`design/accessibility-requirements.md`, BF1; HB-OQ-2 erledigt). Farben und Kontraste wie `brennpunkt.md` (Accessibility); hier nur, was die Panels hinzufügen.

| Punkt | Umsetzung hier | Prüfung |
| ---- | ---- | ---- |
| Trefferflächen | mindestens 44 × 44 dp (Checkliste) | Mockup Bild 1 |
| Textkontrast ≥ 4,5:1 auf Petrol-Hoch | Knochenweiß 7,51:1 (Titel, Chipzahl, Grund am Zähler); Knochen-Zwei 5,25:1 (Lesezeilen, Ringe und Bedarf, Vorschau-Satz, „gilt“-Wort) | wie `brennpunkt.md` |
| Inaktive Elemente | Chip „gilt“, gesperrtes − und + mit 40 % (2,53:1), von WCAG 1.4.3 ausgenommen; der Grund steht voll lesbar daneben | – |
| Zustand nie nur über Farbe | gewählt = Umriss 3 dp; gilt = 40 % und Wort; gesperrt = 40 % und Satz; gesetzt = Kerbe und Wort; fremde Linie = Satz, Fremd 1 nur Zeichen | Mockup Bilder 2 und 3 |
| Destruktive Aktion | „Auflösen“ als Umriss-Knopf mit Icon und Wort, kein Zinnober (17 Visual/Audio); zwei Schritte mit Streifen | – |
| Reduzierte Bewegung | alle Übergänge springen in den Endzustand | Schalter Kontor → „Darstellung“: System (Vorgabe, folgt der Systemeinstellung) / An / Aus (BF3 B) |
| Kein Zeitdruck | keine Zeitgrenze für Wahl oder Streifen; Langdruck zählt nicht schneller | – |
| Screenreader | im MVP nicht vorgesehen (HB-OQ-9); Ereignisse AC-35 verlangt einen Vorleser für den Ereignis-Winkel (P9, Open Questions) | – |

---

## Localization Considerations

- **Quelltext Deutsch.** Texte gehören den Fachsystemen (Lesezeilen, Gründe, Vorschau-Satz, Text des Streifens, Infokarte). Diese Spec führt keinen eigenen Schlüssel ein.
- **Chips, HOHE PRIORITÄT.** Ein Chip ist auf 320 etwa 66 dp breit, innen etwa 63 dp. Abstand („24 h“) und Bedarf („3 Sch.“) dürfen nicht umbrechen; jede Sprache braucht eine Kurzform, die in 63 dp bei 12 dp passt (Open Questions). Die Kurzform muss auch die Reserve 130 % halten (BF2 A, `design/accessibility-requirements.md`): auch bei Schrift 12 × 1,3 ≈ 15,6 dp muss sie in 63 dp passen (PN-16).
- **Titel.** Bricht in die zweite Zeile um, erst die dritte wird gekürzt. Auf 320 × 568 bleibt ein zweizeiliger Titel stehen; die Lesezeilen scrollen darunter im Kopf, der Hinweis „scrollt“ zeigt mehr Inhalt (UR6).
- **Richtzahlen in Zeichen** (Richtwert, gilt bis zur Festlegung der Schriftfamilie; gemessen wie in `kontor.md` an etwa 8 dp je Zeichen bei 15 dp und 7 dp bei 13 dp, 6 dp bei 12 dp):

  | Text | REF 390 | 320 × 568 |
  | ---- | ---- | ---- |
  | Titel je Zeile (15 dp) | 36 | 28 |
  | Lesezeile, N18-Warnung je Zeile (13 dp) | 42 | 34 |
  | Chip-Text je Zeile (Abstand, Bedarf; 12 dp, auf REF 13 dp) | 9 | 7 (bei 130 % 6) |
  | Listeneintrag (15 dp) | 36 | 28 |
- **Knopftexte** („Schiffszahl setzen“, „Auflösen“, „Zur Linie ›“) brechen im Knopf um (K9).
- **Prognose-Zeile und Vorschau-Satz** bestimmen die Feldhöhe je Bildbreite (K10); die Höhe ändert sich im offenen Panel nie.
- **Lesezeilen** brechen um; der Kopf scrollt.
- **Zahlen.** „N freie Schiffe“, „N Schiffe“ und „scrollt · N weitere“ brauchen Einzahl und Mehrzahl; Uhrzeiten und Dauern nach Gebietsschema.

---

## Acceptance Criteria

Fixtures wie in 17 (`EO_REF`, `EO_SE`, `EO_KLEIN`, `FAKE_LS`, `FAKE_KERN`, `FAKE_KARTE`). UI-Prüfungen mit Playwright im Web-Build; Belege nach `production/qa/evidence/`.

- [ ] **PN-1 (Öffnen)** Ein Kartentreffer auf Hafen, eigene Linie oder fremde Linie zeigt Hafen-Panel, Linien-Panel oder Infokarte höchstens 100 ms später; `FAKE_KARTE` erhält Hafenauswahl, Linienfilter oder keinen Ruf.
- [ ] **PN-2 (Maße)** Auf `EO_REF` liegt `daumen_oben` beim Hafen-Panel bei 555,7 ± 0,5 dp, beim Linien-Panel bei 474; Felder 96 und 116 dp. Auf `EO_KLEIN` beim Linien-Panel 192, Felder 116 und 136. Kein Bedienelement und kein Listeneintrag liegt über `daumen_oben`.
- [ ] **PN-3 (Hafen-Kopf)** Mit 16 Lesezeilen scrollt der Kopf in sich; Titelzeile und Listenbereich bleiben stehen. Die Reihenfolge der Zeilen ist fest. Ohne „Hilft hier“ steht die Zeile mit „–“. Mit 0 Schiffen „Wartet auf Abfahrt“ fehlt diese Zeile der Hafenaufteilung; die übrigen Zeilen behalten ihre Reihenfolge (UR5).
- [ ] **PN-4 (Liste)** Mit 6 Linien und 8 Schiffen am Hafen scrollt der Listenbereich in sich und zeigt „scrollt · N weitere“; seine Oberkante bleibt bei `daumen_oben`. Ohne Brennpunkt fehlt „Maßnahmen ansehen“.
- [ ] **PN-5 (Takt)** Die geltende Stufe trägt „gilt“ und wählt nichts. Ein Tipp auf „8 h“ gibt Umriss 3 dp und gibt „Takt setzen“ frei; ein zweiter Tipp hebt beides auf. `FAKE_KERN` hat kein Kommando erhalten.
- [ ] **PN-6 (Zähler)** Bei 4 Schiffen, 2 freien und Bedarf 7 zählt + bis 6 und ist dann gesperrt mit „Nur 2 freie Schiffe.“; − zählt bis 0. Zurück auf 4 hebt die Wahl auf. „Auf Bedarf“ setzt das Ziel auf 6 und zeigt den Text zu `zu_wenig_schiffe`; bei Bedarf = aktuell ist „Auf Bedarf“ gesperrt. Bei aktuell + freie Schiffe > `flotte_max` 150 sperrt + bei 150 mit dem Grund „Mehr Schiffe gehen nicht.“ (Schiffe und Reisen AC-58, UI Requirements).
- [ ] **PN-7 (Eine Wahl)** Eine Takt-Wahl verwirft eine Schiffszahl-Wahl und umgekehrt.
- [ ] **PN-8 (Senden)** Mit `FAKE_KERN` 300 ms und „angenommen“ für `takt_setzen`: Druckzustand, dann „Wird gesichert“, danach ist „8 h“ die Stufe mit „gilt“ und das Feld zeigt Kerbe und „Maßnahme gesetzt“; das Panel bleibt offen.
- [ ] **PN-9 (Abgelehnt)** Mit Antwort `zu_wenig_schiffe` steht „Nur 1 freies Schiff.“ in Knochenweiß im Feld, die Wahl bleibt, kein Element bewegt sich (zwei Screenshots im Abstand von 200 ms sind gleich).
- [ ] **PN-10 (Auflösen)** Ein Tipp auf „Linie auflösen“ öffnet in 150 ms den Streifen mit der Zahl der Schiffe und „unzugeteilt“; eine Wahl ist verworfen; `FAKE_KERN` hat kein Kommando erhalten. „Abbrechen“ stellt das Panel ohne Wahl wieder her. „Auflösen“ sendet `linie_aufloesen`; nach Annahme ist der Stapel geschlossen.
- [ ] **PN-11 (Schiff)** Aus „Schiffe dieser Linie“ öffnet das Schiffs-Panel als Ebene 2 mit „‹ Zurück“; „Zur Linie ›“ öffnet das Linien-Panel als Ebene 2. Ein unzugeteiltes Schiff hat kein „Zur Linie“. Ein ausscheidendes Schiff mit Ladung zeigt „Scheidet aus der Linie X aus“, „Danach frei auf Reede in Hafen X“ und „Ladung geht bei Ankunft zurück an den Hafen.“; solange seine Linie besteht, steht „Zur Linie ›“ und öffnet das Linien-Panel. Ein ausscheidendes Schiff einer aufgelösten Linie hat kein „Zur Linie“ (PN-OQ-11).
- [ ] **PN-12 (Fremde Linie)** Die Infokarte hat keinen Knopf; ein Tipp auf sie wirkt nicht; sie schließt über Griff oder Karte.
- [ ] **PN-13 (Farbe)** In einem Graustufen-Screenshot sind gewählt, gilt, gesperrt, gesetzt und Plus unterscheidbar.
- [ ] **PN-14 (Belege)** Screenshots `pn-hafen.png`, `pn-hafen-ohne-bp.png`, `pn-linie.png`, `pn-takt-gewaehlt.png`, `pn-zaehler-grenze.png`, `pn-gesetzt.png`, `pn-abgelehnt.png`, `pn-streifen.png`, `pn-schiff.png`, `pn-schiff-ausscheidend.png`, `pn-fremd.png`, `pn-klein.png`, `pn-n18.png` (Fixture `EO_REF`, `FAKE_LS` wahr), `pn-n18-klein.png` (`EO_KLEIN`), `pn-n18-streifen.png`, `pn-klein-130.png` liegen in `production/qa/evidence/`.
- [ ] **PN-15 (Nachweis-Warnung, N18)** Mit `FAKE_LS` `verdraengt_bei_naechstem_eingriff` = wahr: Ohne Wahl steht keine Warnung. Nach Tipp auf „8 h“ steht sie als unterste Lesezeile des Kopfs über `daumen_oben`, mit Nachweis-Zeichen und Hinweistext; „Takt setzen“ ist frei, `daumen_oben` bleibt 474. Auf `EO_KLEIN` (320 × 568) mit zweizeiligem Titel springt der Kopf nach dem Tipp ohne Animation an sein Ende; die letzte Zeile der Warnung ist ohne Scrollen sichtbar und endet über `daumen_oben` (Beleg `pn-n18-klein.png`; UR14, im Linien-Panel ohne Hinweis „Ohne eigenen Nachweis“, daher gilt der Sprung nach UR16 hier nicht). Aufheben der Wahl nimmt sie weg. Im Streifen „Linie auflösen“ steht sie als Zeile im Text, „Auflösen“ ist frei. Mit „falsch“ steht sie nirgends.
- [ ] **PN-16 (Reserve 130 %)** Auf `EO_KLEIN` mit Schriftrollen × 1,3 (BF2 A) zeigen Linien-Panel (beide Felder, Chips mit Schrift 12) und Hafen-Panel keinen abgeschnittenen Bedientext; nichts überlappt; Titel und Felder bleiben stehen, die Lesezeilen scrollen.
- [ ] **PN-17 (Aus der Zielkarte)** Ruft `FAKE_19` das Linien-Panel der Startlinie für „Takt ändern“ oder das einer Linie ohne Schiff für „Schiff zuteilen“, steht es als Ebene 1 ohne „‹ Zurück“; keine Stufe und keine Zahl ist gewählt, der Primärknopf ist gesperrt, `FAKE_KARTE` erhält den Linienfilter und `FAKE_KERN` kein Kommando (17 AC-51). (Entscheidung des Nutzers 2026-12-24, neuer Einstieg)

---

## Mockups

Stand 2026-12-14, zur Freigabe durch den Nutzer. Zustandsbilder je Hauptzustand, Referenz 390 × 844, gebaut aus `design/ux/mockups/panels.html` (gemeinsame Grundlage `mockup-base.css`, `mockup-base.js`). Übersicht aller Bilder: `design/ux/mockups/panels-uebersicht.png`. Die älteren Blockbilder (`panels-block*.png`) bleiben gültig.

- `design/ux/mockups/panels-hafen.png`: Hafen-Panel mit Brennpunkt, Kopf scrollt
- `design/ux/mockups/panels-linie-ohne-wahl.png`: Linien-Panel ohne Wahl, Primärknopf gesperrt
- `design/ux/mockups/panels-linie-schiffszahl-n18.png`: Linien-Panel, Schiffszahl an der Grenze gewählt, N18-Warnung als unterste Kopfzeile
- `design/ux/mockups/panels-linie-aufloesen.png`: Bestätigungsstreifen „Linie Nord auflösen?“ mit Umriss-Knopf
- `design/ux/mockups/panels-schiff-zugeteilt.png`: Schiffs-Panel, zugeteilt, mit „Zur Linie ›“
- `design/ux/mockups/panels-schiff-unzugeteilt.png`: Schiffs-Panel, frei auf Reede
- `design/ux/mockups/panels-fremde-linie.png`: Infokarte Fremde Linie ohne Knöpfe

Schrift im Mockup: Platzhalter (Art Bible Abschnitt 7 offen). Beträge, Namen und Zeiten sind Beispielwerte.

**Bekannte offene Punkte (sperren die Freigabe nicht, Stand 2026-12-14):**

- **Schrift.** Schriftfamilie und Schriftgrößen der Mockups sind Platzhalter, weil Art Bible Abschnitt 7 offen ist.
- **Infokarte Fremde Linie.** `interaction-patterns.md` nennt sie nur als Beispiel der Variante „ohne Knopfzeile“ von R1; ein eigenes Muster (Infokarte ohne Bedienung, Linienzeichen Fremd 1, erklärender Satz) fehlt in der Bibliothek (Component Inventory, „Lücke der Bibliothek“). Besitzer `ux-designer`, vor `/create-epics`.
- **Ausscheidendes Schiff.** Kein Mockup zeigt das Schiffs-Panel „Ausscheidend“ mit „Zur Linie ›“ (PN-OQ-11).

---

## Open Questions

| Nr. | Frage | Besitzer | Klären bis |
| ---- | ---- | ---- | ---- |
| PN-OQ-1 | ~~Nachzüge in den GDDs aus P1–P8, A, Z1–Z3 (siehe unten).~~ **Erledigt:** Liniennetz und Takt (P1–P4, A), Schiffe und Reisen (P1, P5, P8, Z2), Engpass und Grundsätze (P1, P6, P7) und 17 (Regel 7: Z3; Regel 10: P8; Edge Cases: Z1) nennen die Festlegungen (siehe unten). | Nutzer, `game-designer` | erledigt |
| PN-OQ-2 | P9: Ereignisse AC-35 verlangt einen Vorleser für den Ereignis-Winkel; 17 sieht im MVP keinen Screenreader vor. | Nutzer, `accessibility-specialist` | mit HB-OQ-9 |
| PN-OQ-3 | Liefert die Lesesicht von Schiffe und Reisen „freie Schiffe“ (unzugeteilte plus ausscheidende dieser Linie) und den Bedarf je Takt-Stufe? Z2 und die Chips brauchen beides. | Schiffe und Reisen, Liniennetz | vor `/create-epics` |
| PN-OQ-4 | ~~320 × 568: Ein zweizeiliger Titel lässt im Kopf des Linien-Panels keine Lesezeile sichtbar.~~ **Entschieden (UR6, 2026-12-09):** Der Titel bleibt stehen, die Lesezeilen scrollen im Kopf, ein Hinweis „scrollt“ zeigt mehr Inhalt (Layout Zones, Zustand 7). | `ux-designer` | erledigt |
| PN-OQ-5 | Kurzformen je Sprache für Chips („3 Sch.“) in 63 dp. | Lokalisierung (System 25) | mit System 25 |
| PN-OQ-6 | ~~Reihenfolge der Lesezeilen im Hafen-Panel ist Vorschlag dieser Spec.~~ **Entschieden (UR7, 2026-12-09):** Die Reihenfolge gilt (Information Hierarchy); die Fachsysteme dürfen sie später ändern. | `game-designer` | erledigt |
| PN-OQ-7 | Infokarte einer KI-Linie, die bei offener Karte aufgelöst wird: zeigt bis zum Schließen den letzten Stand (Vorschlag). | KI-Reederei | vor `/create-epics` |
| PN-OQ-8 | ~~Muster für die Pattern-Bibliothek: Stufen-Chips, Zähler mit Ziel, Bestätigungsstreifen (destruktiv), scrollender Kopf.~~ **Erledigt:** `interaction-patterns.md` führt E4, E5, B1 und den scrollenden Kopf in R1 und L1 (Component Inventory). Offen bleibt nur „Infokarte ohne Knöpfe“, die die Bibliothek als Lücke führt (Gaps & Patterns Needed). | `ux-designer` | Infokarte: mit PB-OQ-2 |
| PN-OQ-9 | **Erledigt (2026-12-09):** B1 ist an Z3 angeglichen (`interaction-patterns.md`, UX-Review Lauf 1). Früher: Pattern B1 sagte „Abbrechen … die Eingaben davor bleiben“; Z3 und 17 Regel 7 verwerfen eine Wahl beim Öffnen des Streifens, „Abbrechen“ zeigt das Panel ohne Wahl. B1 an Z3 angleichen. | `ux-designer` (Pattern-Bibliothek) | vor `/create-epics` |
| PN-OQ-10 | GDD-Nachzug, hier nicht geändert: 17 Regel 5 sagt, „Abbrechen“ zeige das Sheet „wieder wie vorher“; Regel 7 (Z3) verwirft eine Wahl. Regel 5 auf „wie vorher, ohne Wahl“ angleichen. | Nutzer, `game-designer` (17) | vor `/create-epics` |
| PN-OQ-11 | ~~Ausscheidendes Schiff: Zeigt das Schiffs-Panel „Zur Linie ›“, solange es noch für die Linie fährt? Schiffe und Reisen und 17 regeln es nicht.~~ **Entschieden (Nutzer, 2026-12-14):** Ja, solange die Linie besteht. Begründung: Nach dem Senken der Schiffszahl (Schiffe und Reisen Regel 6) bleibt die Linie, und das Schiff kann über eine höhere Schiffszahl zurückgeholt werden (Schiffe und Reisen, Edge Case „ausscheidendes Schiff zurückgeholt“); der Weg zum Linien-Panel ist dann der Weg zur Rücknahme. Den Hinweis trägt die vorhandene Lesezeile „Scheidet aus der Linie X aus“ (Schiffe und Reisen, UI Requirements). Nach `linie_aufgeloest` (Regel 16) gibt es keine Linie mehr, darum kein „Zur Linie“. Schiffe und Reisen widerspricht nicht, es schweigt; Nachzug dort (UI Requirements) und in 17 (Tabelle der Oberflächen, Schiffs-Panel) offen. | Schiffe und Reisen, `game-designer` (17) | erledigt (GDD-Nachzug offen) |
| PN-OQ-12 | ~~320 × 568: Die N18-Warnung als unterste Lesezeile kann im Kopf weggescrollt sein.~~ **Entschieden (UR14, 2026-12-09):** Erscheint die Warnung, springt der Kopf ohne Animation an sein Ende; sie steht direkt über `daumen_oben` (Layout, States, PN-15). Steht zugleich „Ohne eigenen Nachweis“ (nur Brennpunkt-Sheet) und reicht der Platz nicht, springt der Kopf auf die Warnung (UR16, Entscheidung des Nutzers 2026-12-09). **Erledigt:** 17 Regel 10 nennt UR14 (Commit 9627655b) und UR16 (Nachzug 2026-12-09). | `ux-designer`, 17 Regel 10 | erledigt |

**Bereits entschieden (Nutzer, 2026-12-07):** In P1 bis P7 gilt 17; die Fach-GDDs ziehen nach. P8, A und Z1 bis Z3 sind neue Festlegungen dieser Spec mit Nachzügen in den genannten GDDs. **Alle Nachzüge sind erledigt** (Stand 2026-12-09, per Grep belegt): Liniennetz und Takt nennt P1 bis P4 und A (Header, AC-69, AC-72, AC-73, AC-75, UI Requirements), Schiffe und Reisen P1, P5, P8 und Z2 (Header, UI Requirements, AC-58), Engpass und Grundsätze P1, P6 und P7 (Header, UI Requirements), 17 Z3 in Regel 7, P8 und N18 in Regel 10 und Z1 in den Edge Cases.

- **P1, „Wird gesichert“.** Liniennetz und Takt (Game Feel, AC-75), Schiffe und Reisen (Game Feel) und Engpass und Grundsätze (Game Feel) zeigen den Text ab 150 ms. 17 Regel 11 zeigt ihn ab `sichern_verzug_ms` 100. Wie K2 in `brennpunkt.md`.
- **P2, Ablehnung.** Liniennetz und Takt (Visual/Audio, AC-76) versetzt das Bedienelement um ±3 dp. 17 (Game Feel, Visual/Audio): kein Tipp-Echo, der Grund steht als Text. Wie K3.
- **P3, Takt.** Liniennetz und Takt (AC-69, AC-72) spricht von einer eigenen Ansicht „Takt ändern“. 17 Regel 8: Feld `takt_setzen` im Linien-Panel.
- **P4, Nicht Live.** Liniennetz und Takt nennt „Das geht erst, wenn das Netz wieder aktuell ist.“ 17 Regel 12: Primärknopf „Netz holt auf“. Der Satz von Liniennetz und Takt bleibt Ablehnungstext, falls ein Kommando trotzdem ankommt.
- **P5, Aufbau Hafen-Panel.** Schiffe und Reisen (UI Requirements) öffnet die Aufteilung je Zustand als eigene Ansicht und von dort die Schiffsliste. 17 Regel 8: beides im Hafen-Panel.
- **P6, Knöpfe im Hafen-Panel.** Engpass und Grundsätze (UI Requirements) nennt Knöpfe, den Kaikauf „als dritten“. 17: Verweise als Einträge im Listenbereich, keine Felder.
- **P7, Engpassliste.** Engpass und Grundsätze (UI Requirements): ein Tipp öffnet das Hafen-Panel. 17: Die Brennpunktliste öffnet das Brennpunkt-Sheet (Spec `brennpunkt`).

- **P8, Schiffszahl (2026-12-07).** Schiffe und Reisen (UI Requirements, AC-58): Plus und Minus zählen weiter. 17 Regel 10: ein zweiter Tipp hebt die Wahl auf. Entschieden: Zähler mit Zielzahl; die Wahl ist „Ziel ≠ aktuell“, Ziel zurück auf aktuell hebt sie auf. Nachzug (erledigt) in 17 Regel 10.
- **A, „Linie auflösen“ (2026-12-07).** In den GDDs ohne Ort. Entschieden: letzter Eintrag im Listenbereich des Linien-Panels. Nachzug (erledigt) in Liniennetz und Takt (UI Requirements).
- **Z1, nach dem Auflösen (2026-12-07).** In den GDDs offen. Entschieden: der Stapel schließt. Nachzug (erledigt) in 17 (Edge Cases).
- **Z2, Grenze des Zählers (2026-12-07).** Entschieden: + sperrt bei Ziel = aktuell + freie Schiffe mit dem Grund `zu_wenig_schiffe`, − bei 0. Nachzug (erledigt) in Schiffe und Reisen (UI Requirements); Lesesicht siehe PN-OQ-3.
- **Z3, Bestätigungsstreifen (2026-12-07).** Entschieden: der Streifen ersetzt Liste und Felder und verwirft eine Wahl. Nachzug (erledigt) in 17 Regel 7.

**Noch offen:** P9, siehe PN-OQ-2.
