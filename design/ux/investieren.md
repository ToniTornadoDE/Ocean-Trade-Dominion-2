# UX Spec: Investieren

> **Status**: Approved (freigegeben vom Nutzer am 2026-12-14)
> **Author**: Nutzer + Claude (`/ux-design`, `ux-designer`-Linse; Lean-Modus)
> **Last Updated**: 2026-12-24 (Eingang über „Investieren“ der Zielkarte von Einstieg und Weg zur ersten Fernlinie: Player Context, Navigation, Eingänge, States, Interaction Map, neu IV-15; Entscheidung des Nutzers 2026-12-24, neuer Einstieg); zuvor 2026-12-14 (Freigabe durch den Nutzer: Linien-Vorschau im Takt-Schritt; Wortlaute von Region und Nach dem Schiffskauf auf Investitionen und Netzstile verwiesen; Platzhalter-Schrift als bekannter offener Punkt); zuvor 2026-12-10 (OQ-PJ-7 aus `design/player-journey.md`: Journey Phase(s) und Player Context auf die Journey-Map verwiesen und abgeglichen); zuvor 2026-12-09 (Entscheidungen des Nutzers 2026-12-09 zu IV-OQ-7 und IV-OQ-8: Nachweis-Zeile nur bei Eingriffs-ID ungleich 0 mit Reihenfolge nach UR8, Kerbe bei Kai und Linie in Knochen-Zwei, Region nur „Gekauft: …“; IV-OQ-6 erledigt); zuvor 2026-12-09 (UX-Review: UR12, N18, Kerbe); zuvor 2026-12-08 (Nachzug aus `design/ux/interaction-patterns.md` und `design/accessibility-requirements.md`: „Kaufen“ als Knochenweiß-Fläche, E6; Linien-Einträge nach dem Schiffskauf auf `zeile_h`, PB1 A; Schalter für reduzierte Bewegung, BF3 B; Zugänglichkeitsstufe festgelegt)
> **Journey Phase(s)**: Besuche mit Geld in der Kasse oder mit einem Engpass, den nur ein Kauf löst (`design/player-journey.md`, Phasen 2 „Orientierung“ und 4 „Tiefenentdeckung“)
> **Platform Target**: wie `design/ux/hauptbildschirm.md`: Web-Export für iPhone Safari, nur Hochformat, nur Touch mit einem Finger
> **Template**: UX Spec
> **Quellen**: `design/gdd/entscheidungs-oberflaeche.md` (17), `design/gdd/investitionen-und-netzstile.md`, `design/gdd/liniennetz-und-takt.md`, `design/gdd/schiffe-und-reisen.md`, `design/gdd/karte-und-netzdarstellung.md`, `design/gdd/wirtschaft-und-abrechnung.md`, `design/gdd/brennpunkte-und-massnahmen.md`, `design/gdd/prognose.md`, `design/gdd/einstieg.md` (19), `design/art/art-bible.md`
> **Mockups**: `design/ux/mockups/investieren-*.png`
> **Baut auf**: `design/ux/hauptbildschirm.md`, `design/ux/brennpunkt.md` (Feld, Prognose-Zeile, Feldhöhe, Knopftext), `design/ux/panels.md` (Bestätigungsstreifen, Stufen-Chips, Zähler), `design/ux/kontor.md` (Einstieg aus Kontor und Bogen, Dispo)

Diese Spec deckt fünf Oberflächen ab: Investieren-Blatt, Bestätigungsstreifen beim Kauf, Linie anlegen mit Hafenwahl, Region erschließen und „Nach dem Schiffskauf“ (17 Regeln 7, 8, 14, 19). Der Bestätigungsstreifen gilt hier für Käufe; für `linie_aufloesen` siehe `panels.md`, für „Neue Welt“ und „Ersetzen“ die Spec `spielstand`. Inhalte, Preise und Wortlaute gehören den Fachsystemen; diese Spec legt Form, Ort und Ablauf fest.

---

## Purpose & Player Need

**Investieren-Blatt.** Der Spieler will wissen: *Was kann ich kaufen, was kostet es, und reicht die Kasse?* Schiffe, Linien, Kais und Regionen stehen mit Preis in einer Liste; ein Eintrag, den die Kasse nicht deckt, sagt, wie viel fehlt (IV5). Der Netzstil steht als Wort (Investitionen und Netzstile, UI-1).

**Bestätigungsstreifen.** Vor jedem Kauf sieht der Spieler Preis, Kasse danach, bei Linie und Kai, ob der Kauf einen eigenen Nachweis bekommt, und bei Kai und Region „nicht rückbaubar“. Ein Kauf braucht zwei Tipps (17 Regel 7).

**Linie anlegen.** Der Spieler wählt 2 bis 4 Häfen direkt auf der Karte, dann den Takt, dann kauft er (17 Regel 19).

**Region erschließen.** Der Spieler sieht auf der Karte, welche Häfen eine Region bringt, bevor er kauft.

**Nach dem Schiffskauf.** Ein neues Schiff liegt unzugeteilt auf Reede und kostet Betrieb. Der Spieler kann es gleich einer Linie geben, mit Prognose, oder „Später“ wählen (Investitionen und Netzstile, UI-4; 17 Regel 14).

Ohne diese Oberflächen könnte der Spieler sein Netz nicht wachsen lassen; Maßnahmen allein verschieben nur, was er schon hat.

---

## Player Context on Arrival

- **Aus Kontor oder Bogen:** freiwillig, mit Geld in der Kasse und einem Plan; oft nach einer guten Abrechnung.
- **Aus einem Brennpunkt oder dem Hafen-Panel:** gezielt, mit einem Engpass vor Augen („Kai bauen“, „Schiff kaufen“, „Größere Klasse“, „Direkte Linie planen“). Der Spieler erwartet den passenden Kauf schon vorbereitet.
- **Aus der Zielkarte von Einstieg:** mit einem Ziel, meist der ersten Fernlinie. Der Spieler weiß, was ihm noch fehlt (Region, Linie, Schiff), und die Kasse deckt den nächsten Kauf, sonst steht der Knopf „Investieren“ nicht da (Einstieg Regel 15). Das Blatt wählt ihm nichts vor (17 Regel 27) (Entscheidung des Nutzers 2026-12-24, neuer Einstieg).
- **Stimmung:** ruhig und abwägend. Käufe sind die größten und meist unumkehrbaren Eingriffe des Spiels; kein Zeitdruck (Säule 4).

*Journey:* Die erste Ankunft liegt in Phase 2 „Orientierung“, interessiert, aber noch ohne Aufgabe, mit der Frage „Wohin mit dem Geld?“ und dem Ziel „Jede Unterschrift ist sofort auf der Karte zu sehen.“; in Phase 4 „Tiefenentdeckung“ kommen Linie anlegen und Region erschließen dazu, wenn die Grenzen der eigenen Arbeitsweise sichtbar werden (`design/player-journey.md`, Phasen 2 und 4, Critical Moments „Erster Kauf“ und „Erste neue Region“).

---

## Navigation Position

- Kontor, Abrechnungsbogen (Eintrag „Investieren“), Hafen-Panel („Kai bauen“), Brennpunkt-Sheet (Verweis) → **Investieren-Blatt (Ebene 2)**.
- Zielkarte von Einstieg → „Investieren“ → **Investieren-Blatt (Ebene 2)** mit dem Kontor als Ebene 1 (17 Regeln 8 und 27) (Entscheidung des Nutzers 2026-12-24, neuer Einstieg).
- Im Blatt: **Bestätigungsstreifen** (keine eigene Ebene), Zustand **Linie anlegen** (Hafenwahl → Takt → Streifen), **Region** (Streifen, Karte zeigt die Häfen).
- Nach angenommenem `schiff_kaufen` ersetzt **Nach dem Schiffskauf (Ebene 2)** das Blatt (17 Tabelle der Oberflächen).

**Weg zur ersten Fernlinie** (Entscheidung des Nutzers 2026-12-24, neuer Einstieg). Die Zielkarte führt über dieses Blatt, der Spieler kauft jeden Teil selbst (Einstieg Regel 15):

1. „Nächste Region“ → Streifen → „Kaufen“. Das Blatt bleibt offen, die Häfen der Region sind wählbar.
2. „Neue Linie“ → Hafenwahl → Takt → Streifen → „Kaufen“. Ohne freies Schiff entsteht die Linie ohne Schiffe.
3. Schiff kaufen → **Nach dem Schiffskauf** → die Fernlinie wählen → „Schiffszahl setzen“.

Region, Linie und Schiff dürfen in verschiedenen Besuchen gekauft werden; reicht die Kasse nicht weiter, schließt der Spieler das Blatt. In Ruhe nennt die Zielkarte dann den nächsten offenen Teil. Ist schon ein Schiff frei, führt sie mit „Schiff zuteilen“ zum Linien-Panel der Fernlinie statt hierher (`panels.md`).

Mockup: `design/ux/mockups/investieren-block1.png`.

---

## Entry & Exit Points

**Eingänge**

| Von | Auslöser | Blatt öffnet | Hinweis |
| ---- | ---- | ---- | ---- |
| Kontor | Eintrag „Investieren“ | Liste | Ebene 2 |
| Abrechnungsbogen | Eintrag „Investieren“ | Liste | Ebene 2 (`kontor.md`, KO7) |
| Zielkarte von Einstieg | „Investieren“ | Liste, ohne Vorauswahl | Ebene 2 mit dem Kontor als Ebene 1; nichts gesendet (17 Regel 27) (Entscheidung des Nutzers 2026-12-24, neuer Einstieg) |
| Hafen-Panel | „Kai bauen“ | Eintrag Kai dieses Hafens, Streifen offen | Ebene 2 |
| Brennpunkt-Sheet | „Kai bauen“, „Schiff kaufen“, „Größere Klasse“ | passender Eintrag, Streifen offen | Ebene 2; „Größere Klasse“ = Hochseefrachter (17 Regel 8) |
| Brennpunkt-Sheet | „Direkte Linie planen“ | Zustand Linie anlegen, Hafen des Brennpunkts als Hafen 1 | Ebene 2 |
| Brennpunkt-Sheet | „Investieren ›“ (mehrere Verweise) | Liste mit den Verweisen oben | Ebene 2 |
| Ebene 2 darüber | „‹ Zurück“ | – | – |

**Ausgänge**

| Von | Nach | Auslöser | Hinweis |
| ---- | ---- | ---- | ---- |
| Liste | Streifen | Tipp auf einen Eintrag | nichts gesendet |
| Streifen | Liste | „Abbrechen“ | nichts gesendet |
| Streifen | bleibt bzw. Nach dem Schiffskauf | „Kaufen“, angenommen | **sendet `schiff_kaufen`, `kai_kaufen`, `linie_kaufen` oder `region_erschliessen`**; unumkehrbar |
| Linie anlegen | Liste | „Abbrechen“ | nichts gekauft |
| Linie anlegen | Herkunft | „‹ Zurück“ | Kontor, Bogen oder Brennpunkt-Sheet (Ebene 1) |
| Nach dem Schiffskauf | bleibt bzw. Herkunft | „Schiffszahl setzen“ angenommen bzw. „Später“ | **sendet `schiffszahl_setzen`** bzw. nichts |
| alle | Hauptbildschirm | Griff ziehen, Kartentreffer „leer“, Systemgeste in Ebene 1 | nichts gekauft; in der Hafenwahl wertet 17 Kartentreffer anders (Regel 19) |

Unumkehrbar sind Kai, Region, Linie (auflösen gibt nichts zurück) und Schiff. Darum geht jeder Kauf über den Bestätigungsstreifen.

---

## Layout Specification

Mockup: `design/ux/mockups/investieren-block2.png`. *Mockup-Stand 2026-12-09:* Die Errata sind behoben. Das Bild „H A · Hafen im Streifen“ zeigt beim Schiffskauf keine Nachweis-Zeile mehr, und die Hafenwahl zeigt den Satz „Nochmal tippen entfernt.“ (UR12). Investieren-Blatt, Takt-Schritt, Region und Nach dem Schiffskauf sind Sheets nach 17 (Formeln `sheet_oben`, `daumen_oben`); die Hafenwahl hält das Sheet auf `sheet_min` (17 Regel 19). Es gelten aus `brennpunkt.md`: Feld, Prognose-Zeile, Feldhöhe nach Bildbreite (K10), Knopftext (K9); aus `panels.md`: Stufen-Chips mit Bedarf (T), Bestätigungsstreifen ersetzt Liste und Felder (Z3), scrollende Liste. Entschieden vom Nutzer am 2026-12-08: Hafen im Streifen (H A), Takt als eigener Schritt (T A), Nach dem Schiffskauf mit Linienliste und einem Feld (NS A). Der Netzstil steht als Wort in der Kopfzeile des Blatts.

### ASCII Wireframe

**Investieren-Blatt (Referenz 390 × 844)**

```
├──────────── ═ ───────────────┤ sheet_oben
│ ‹ Zurück  Investieren        │ Titel 44
│ Kasse 141 002 · Netzstil: …  │ Lesezeile 18
╞══════════════════════════════╡ daumen_oben 555,7
│ ◆ Kai in Rotterdam         › │ Verweise zuerst (nur aus „Investieren ›“)
│ Feederschiff               › │ Einträge 48, Gruppe in der Unterzeile
│   Schiffe · 72 000           │
│ Hochseefrachter            › │ nicht gedeckt: gedimmt,
│   Schiffe · 240 000 · fehlen │ „fehlen N“ (IV5)
│ Neue Linie · Kai · Region  › │
│ … scrollt · N weitere        │
└──────────────────────────────┘
```

**Bestätigungsstreifen (Kauf)**

Beispiel Schiffskauf. Die Nachweis-Zeile („Nachweis: ja“ bzw. „Ohne eigenen Nachweis“) und die Nachweis-Warnung stehen nur bei Kommandos mit einer Eingriffs-ID ungleich 0, in dieser Spec also bei Linie und Kai; für `linie_aufloesen` gilt dasselbe im Streifen von `panels.md`. `schiff_kaufen` und `region_erschliessen` tragen die Eingriffs-ID 0 und zeigen keine Nachweis-Zeile; den Nachweis des Schiffs trägt erst `schiffszahl_setzen` (Investitionen und Netzstile Regeln 7 bis 9, AC-16; IV-OQ-7, Entscheidung des Nutzers 2026-12-09). Stehen Nachweis-Warnung und „Ohne eigenen Nachweis“ zugleich, steht die Warnung oben und „Ohne eigenen Nachweis“ darunter, wie im Kopf der Sheets (UR8; `interaction-patterns.md` L7).

```
│ ‹ Zurück  Investieren        │
╞══════════════════════════════╡ daumen_oben
│ Hafen: Rotterdam · ändern  › │ Eintrag 48, nur Schiff und Kai (H A, IV14)
│ Feederschiff kaufen?         │ Streifen ersetzt die Liste (Z3)
│ Preis 72 000 · Kasse danach …│
│ Liegt danach frei auf Reede …│ keine Nachweis-Zeile (ID 0)
│ [Abbrechen]   [  Kaufen  ]   │ Knopfzeile 64
└──────────────────────────────┘
```

**Linie anlegen: Hafenwahl → Takt → Streifen**

```
│ Karte, gewählte Häfen mit    │
│ Ziffer, nicht wählbare hohl  │
├──────────── ═ ───────────────┤ H − safe_u − sheet_min
│ ‹ Zurück  Neue Linie · Häfen │
│ 1 Rotterdam · 2 Dakar        │ Lesezeile, keine Entfernen-Einträge
│ Nochmal tippen entfernt.     │ (UR12)
│ [Abbrechen] [Weiter: Takt …] │
└──────────────────────────────┘
│ ‹ Zurück  Neue Linie · Takt  │ Kopf: Häfenfolge, Preis
│ ─ Rotterdam → Dakar · 12 h   │ Linien-Vorschau, etwa 94 dp,
│   2 Schiffe nötig            │ nur lesen
╞══════════════════════════════╡ daumen_oben (Takt)
│ (24 h)(12 h)(8 h)(6 h)       │ Feld 96: Stufen-Chips mit Ringen
│ Frei: 1 Schiff · fehlt 1     │ und Bedarf (panels.md T)
│ [‹ Häfen]     [  Weiter  ]   │
└──────────────────────────────┘
```

**Nach dem Schiffskauf**

```
│ Neues Feederschiff           │ Ebene 2, ohne „‹ Zurück“
│ Frei auf Reede in … · Betrieb│
╞══════════════════════════════╡ daumen_oben
│ Linie Nord · 4 Schiffe · …  ›│ Linienliste, Fehlbedarf zuerst
│ Linie West · 2 Schiffe · …  ›│ scrollt, mindestens liste_min
│ ╭ Linie Nord · 4 → 5 Schiffe╮│ ein Feld, Prognose-Zeile
│ ╰ ┅ Plus · mittel · …       ╯│
│ [ Später ] [Schiffszahl setzen]│
└──────────────────────────────┘
```

**Region:** Kopf „‹ Zurück · Westafrika“; Karte zeigt die Häfen der Region hohl mit Namen („Hafenwahl, nur zeigen“, Treffer wirken nicht); darunter der Streifen mit „nicht rückbaubar“.

### Layout Zones

| Oberfläche | `bedien_h` | `liste_min` | `daumen_oben` REF / SE / 320 | Herleitung |
| ---- | ---- | ---- | ---- | ---- |
| Blatt (Liste) | 0 | 0 | 555,7 / 451,3 / 385,3 | Drittel; keine Felder (KO13) |
| Streifen (Kauf, Region) | 64 | 0; Schiff und Kai 48 | 555,7 / 451,3 / 385,3 | nur Knopfzeile (17 Formel `bedien_h`); Text als Lesezeilen; mit Hafen-Eintrag 64 + 48 = 112 < Drittel |
| Hafenwahl | 64 | 0 | Sheet fest `sheet_min` 240: Oberkante 570 / 427 / 328 | 17 Regel 19 |
| Takt | 96 + 64 = 160 | 0 | 555,7 / 451,3 / 385,3 | 160 < Drittel auf allen drei Bildern |
| Nach dem Schiffskauf | 60 + 64 = 124 (SE, 320: 80 + 64 = 144) | `zeile_h` 60 (SE, 320: 80; PB1 A) | 555,7 / 443 / 344 | REF: 124 + 60 = 184 < 254,3; SE: 144 + 80 = 224 > 215,7; 320: 224 > 182,7 |

- **Blatt.** Kopf 62 dp (Titel 44, eine Lesezeile 18). Einträge 48 dp in der Reihenfolge Schiffe, Linien, Kais, Regionen (Investitionen und Netzstile, UI-1); die Gruppe steht in der Unterzeile, keine Zwischenüberschriften. Sichtbar 4,96 Einträge auf REF, 4,16 auf SE, 3,47 auf 320 (sichtbar `daumen_h` − `rand_unten`, 17); der Rest scrollt. Verweise aus dem Brennpunkt-Sheet stehen oben mit zitierter Raute (17 Regel 8).
- **Streifen.** Er ersetzt die Liste (Z3). Bei Schiff und Kai steht direkt unter `daumen_oben` der Eintrag „Hafen: X · ändern ›“ (48 dp, `liste_min`, wie „Hafen ansehen“; H A, IV14); ein Tipp darauf öffnet die Hafenwahl mit einem Hafen. Darunter stehen Titel und Text des Streifens und die Knopfzeile. Auf 320 scrollt der Text, wenn er nicht passt; die Knopfzeile steht fest.
- **Hafen bei Schiff und Kai (H A).** Ist der Hafen bekannt (Verweis, Hafen-Panel, „Kai bauen“), öffnet der Streifen direkt. Aus Kontor oder Bogen öffnet zuerst die Hafenwahl mit genau einem Hafen; ein Treffer wählt, „Weiter“ öffnet den Streifen. Ein Kaikauf ist immer +1. Häfen mit 4 Kais sind beim Kaikauf nicht wählbar (hohl).
- **Hafenwahl.** Sheet fest auf `sheet_min` (17 Regel 19). Kopf: Aufforderung, die gewählten Häfen in ihrer Reihenfolge als Lesezeile („1 Rotterdam · 2 Dakar“) und darunter der Satz „Nochmal tippen entfernt.“; auf der Karte Ziffern. Einen Hafen entfernt der Spieler nur durch erneutes Antippen auf der Karte (Liniennetz und Takt); es gibt keine Entfernen-Einträge (UR12, Entscheidung des Nutzers 2026-12-09). Knopfzeile: „Abbrechen“ links, „Weiter: Takt wählen“ rechts, frei bei 2 bis 4 Häfen.
- **Takt (T A).** Ein Feld 96 dp aus vier Stufen-Chips 24/12/8/6 h mit Ringen und Schiffsbedarf, darunter die Bedarf-Zeile (wie `panels.md` T). Kopf: Häfenfolge, Preis „unabhängig von der Länge“. Knopfzeile: „‹ Häfen“ links (Auswahl bleibt), „Weiter“ rechts öffnet den Streifen.
- **Linien-Vorschau im Takt-Schritt (Entscheidung des Nutzers 2026-12-14).** Zwischen Kopf und `daumen_oben` bleibt auf REF etwa 94 dp frei. Dort steht eine Vorschau der künftigen Linie als Lesezone, über `daumen_oben` und darum ohne Treffer (17 Regel 1). Inhalt von oben: Linienzeichen (Strich) vor der Häfenfolge in gewählter Reihenfolge („Rotterdam → Dakar“); Takt: ohne Wahl „Takt wählen“, mit Wahl die gewählte Stufe („12 h“); darunter der Schiffsbedarf dieser Stufe („2 Schiffe nötig“). Eine neue Linie hat noch keinen geltenden Takt; darum steht nur die gewählte Stufe (IV-OQ-12). Die Vorschau wechselt mit jeder Wahl ohne Übergang. Daten: gewählte Häfen und Takt-Stufe (17, eigener Zustand), Bedarf je Takt-Stufe (Liniennetz und Takt, Data Requirements). Auf SE und 320 ist der freie Raum kleiner: Passt die Vorschau nicht, entfällt zuerst die Bedarf-Zeile (sie steht ohnehin im Takt-Feld), dann die ganze Vorschau; der Kopf scrollt nicht ihretwegen. Farbe und Form des Linienzeichens einer noch nicht gekauften Linie sind offen (IV-OQ-12).
- **Region.** Kopf mit Regionsname; Streifen mit Preis, Kasse danach, wählbaren Häfen, Preis der nächsten Region und „Nicht rückbaubar.“. Inhalt und Wortlaut des Streifens (Häfen und Preis der Region) gehören Investitionen und Netzstile (UI Requirements, UI-5); diese Spec übernimmt ihn, sobald er dort steht (IV-OQ-2).
- **Nach dem Schiffskauf (NS A).** Kopf: Klasse, Ort, „kostet Betrieb“. Inhalt und Wortlaut des Kopfs gehören Investitionen und Netzstile (UI Requirements, UI-4); diese Spec übernimmt ihn, sobald er dort steht (IV-OQ-2). Listenbereich mit den eigenen Linien (bis 12), Fehlbedarf zuerst, dann nach Nähe; mindestens ein Eintrag hoch (`liste_min`). Ein Tipp wählt die Linie; das eine Feld darunter zeigt „4 → 5 Schiffe“ mit Prognose-Zeile (genau ein Kandidat, 17 Regel 14). Knopfzeile: „Später“ links, „Schiffszahl setzen“ rechts.

### Component Inventory

| Element | Oberfläche | Form | Quelle (Muster) |
| ---- | ---- | ---- | ---- |
| Kopfzeile Kasse und Netzstil | Blatt | Lesezeile 18 dp; Netzstil als Wort „zu klein“, „Direkt“, „gemischt“, „Hub“ | Investitionen und Netzstile, UI-1 |
| Kauf-Eintrag | Blatt | 48 dp, Name, Unterzeile „Gruppe · Preis“; nicht gedeckt: Name 40 %, „fehlen N“ (IV5) | 17 Regel 8 (E1; nicht gedeckt L3) |
| Verweis-Eintrag | Blatt | 48 dp mit zitierter Raute, Unterzeile „Verweis · Preis“ | 17 Regel 8 (E2) |
| Hafen-Eintrag | Streifen Schiff, Kai | Listeneintrag 48 dp unter `daumen_oben`, „Hafen: X“, Unterzeile „ändern“, › | H A, IV14 (E1) |
| Bestätigungsstreifen | Kauf, Region | Titel 17 fett; Zeilen 13: Preis und Kasse danach, Folge, Nachweis-Zeile nur bei Linie und Kai, „Nicht rückbaubar.“ bei Kai und Region | 17 Regel 7, `panels.md` Z3 (B1) |
| Nachweis-Warnung | Streifen Linie, Kai | Zeile 13 im Text des Streifens: Nachweis-Zeichen (offener Strich mit V-Knick, Knochenweiß) und Hinweistext des Nachweises; kein Zinnober, kein Messing; nur bei `verdraengt_bei_naechstem_eingriff` = wahr; steht über der Nachweis-Zeile (UR8) | 17 Regel 10; Nachweis N18 (L7) |
| Kerbe nach Kauf | Blatt, nur Kai und Linie | V-Kerbe 16 × 10 dp in Knochen-Zwei mit Wort in der Unterzeile, bis zur nächsten Wahl: beim Kai im Eintrag des Kaufs, bei einer Linie im neuen Linien-Eintrag; eine Region bekommt keine Kerbe, nur die Kopfzeile „Gekauft: …“ | Investitionen und Netzstile, Game Feel (IZ1; B4; IV-OQ-8, Entscheidung des Nutzers 2026-12-09) |
| „Kaufen“ | Streifen | Primärknopf rechts, Knochenweiß-Fläche mit Petrol-Text halbfett (Gegenfarbe auf Petrol-Hoch); keine Signalfarbe | 17 Regel 10, `interaction-patterns.md` E6 |
| Hafenwahl-Sheet | Linie, Schiff, Kai | Sheet `sheet_min`; Karte mit Ziffern (Linie) bzw. einem Ring (Schiff, Kai); Kopf mit den gewählten Häfen als Lesezeile und „Nochmal tippen entfernt.“ (Linie), keine Entfernen-Einträge | 17 Regel 19; UR12 (E8; GDD-Nachzug erledigt, IV-OQ-6) |
| Takt-Feld | Linie anlegen | vier Stufen-Chips 52 dp mit Ringen und Bedarf in einem Feld 96 dp | `panels.md` T (E4) |
| „‹ Häfen“ | Takt | Sekundärknopf links | 17 Regel 19 |
| Linien-Eintrag | Nach dem Schiffskauf | `zeile_h` (60, auf SE und 320 80; PB1 A), Name, Unterzeile „N Schiffe · Bedarf M“ | Investitionen und Netzstile, UI-4 (E1) |
| Schiffszahl-Feld | Nach dem Schiffskauf | Feld wie `brennpunkt.md`, „Linie · 4 → 5 Schiffe“, Prognose-Zeile; gesetzt: Kerbe und „Maßnahme gesetzt“ | 17 Regel 14 (B4) |
| „Später“ | Nach dem Schiffskauf | Sekundärknopf links; sendet nichts | Investitionen und Netzstile, UI-4 |

### Information Hierarchy

1. **Blatt:** was die Kasse hergibt (Kasse), wie das Netz steht (Netzstil), dann die Käufe mit Preis; was nicht gedeckt ist, sagt, wie viel fehlt.
2. **Streifen:** was gekauft wird und wo, Preis und Kasse danach, Folge, bei Linie und Kai der Nachweis und gegebenenfalls die Nachweis-Warnung, ob unumkehrbar.
3. **Linie anlegen:** welche Häfen in welcher Folge, dann welcher Takt und wie viele Schiffe er braucht, dann der Preis.
4. **Nach dem Schiffskauf:** wo das Schiff liegt und dass es Betrieb kostet, welche Linie es braucht, was es dort bringt.

---

## States & Variants

Mockup: `design/ux/mockups/investieren-block3.png` (Bilder 1 bis 6, IZ1 bis IZ3). *Mockup-Stand 2026-12-09:* Das Erratum ist behoben; Schiff und Region zeigen keine Nachweis-Zeile mehr. Das Mockup zeigt zusätzlich die Kerbe nach Käufen (IZ1 A): Kai im Eintrag des Kaufs, Linie am neuen Linien-Eintrag, Region nur mit „Gekauft: …“. Entscheidungen des Nutzers (2026-12-08): IZ1 A zurück zur Liste, IZ2 A Sheet bleibt mit Kerbe, IZ3 A Eintrag „Neue Linie“. Senden, Nicht gesichert, Nicht Live und Lesesicht fehlt gelten wie in `brennpunkt.md` (States & Variants) und werden hier nur genannt, wo Investieren abweicht.

**Investieren-Blatt**

| Zustand / Variante | Auslöser | Was sich ändert |
| ---- | ---- | ---- |
| Standard | Eintrag „Investieren“ in Kontor oder Bogen; „Investieren“ auf der Zielkarte von Einstieg (17 Regel 27) | Kopf: Kasse und Netzstil; Einträge Schiffe, Linien, Kais, Regionen |
| Mit Verweisen | „Investieren ›“ im Brennpunkt-Sheet | Verweise mit zitierter Raute oben, dann die Liste (17 Regel 8) |
| Eintrag nicht gedeckt | `kauf_vorpruefen` meldet zu wenig Kasse | Name 40 %, Unterzeile „fehlen N“ (IV5; L3); ein Tipp öffnet den Streifen mit gesperrtem „Kaufen“ |
| 1 · Kasse unter null | Dispo | alle Einträge wie „nicht gedeckt“; das Dispo-Band steht im Kopf von Kontor und Abrechnungsbogen, nicht im Blatt (17 Regel 22; KO6) |
| Alle Regionen erschlossen | `region_erschlossen` für die nächste | Eintrag „Nächste Region“ fehlt (Investitionen und Netzstile, Edge Cases) |
| Linien voll | `linien_max` | Eintrag „Neue Linie“ gedimmt, Unterzeile „Mehr Linien gehen nicht.“ |
| Gekauft (IZ1 A) | Kauf von Kai, Linie oder Region angenommen | Streifen schließt, Liste mit neuem Stand; erste Kopfzeile „Gekauft: Kai in Rotterdam (3 von 4).“; bei Kai und Linie zusätzlich die Kerbe in Knochen-Zwei (16 × 10 dp mit Wort in der Unterzeile; B4, KO2): beim Kai im Eintrag des Kaufs, bei einer Linie im neuen Linien-Eintrag, nicht in „Neue Linie“. Eine Region bekommt keine Kerbe, nur die Kopfzeile. Beides steht bis zur nächsten Wahl (Quelle: Investitionen und Netzstile, Game Feel, IZ1; IV-OQ-8, Entscheidung des Nutzers 2026-12-09) |

**Bestätigungsstreifen**

| Zustand / Variante | Auslöser | Was sich ändert |
| ---- | ---- | ---- |
| Offen | Tipp auf einen Eintrag oder „Weiter“ nach Hafenwahl bzw. Takt | Streifen ersetzt die Liste (Z3, B1); Titel, Preis, Kasse danach, Folge; Nachweis-Zeile nur bei Linie und Kai (`schiff_kaufen` und `region_erschliessen` tragen die Eingriffs-ID 0, Investitionen und Netzstile Regel 8; den Nachweis des Schiffs trägt erst `schiffszahl_setzen`); bei Kai und Region „Nicht rückbaubar.“ |
| Ohne eigenen Nachweis | nur Linie und Kai: `investitionen_nachweis_max` (2) erreicht | Zeile „Ohne eigenen Nachweis“ statt „Nachweis: ja“; steht zugleich die Nachweis-Warnung, steht sie darüber (UR8; IV-OQ-7) |
| Nachweis-Warnung | nur Linie und Kai: Lesesicht meldet `verdraengt_bei_naechstem_eingriff` = wahr | zusätzliche Zeile im Text des Streifens: Nachweis-Zeichen (offener Strich mit V-Knick, Knochenweiß) und Hinweistext des Nachweises; kein Zinnober, kein Messing; sperrt nichts, kostet keinen Tipp; steht über der Nachweis-Zeile, auch über „Ohne eigenen Nachweis“ (17 Regel 10; Nachweis N18, AC-77; UR8; L7) |
| 2 · Preis geändert | nur `linie_kaufen` und `kai_kaufen`: Ablehnung `preis_abweichend` (Investitionen und Netzstile, Kommandotabelle) | erste Zeile „Der Preis hat sich geändert.“, neuer Preis und Kasse danach; „Kaufen“ bleibt frei und sendet den neuen Preis (Investitionen und Netzstile, AC-27) |
| 3 · Kasse reicht nicht | Ablehnung, Kasse seit der Vorprüfung gesunken | erste Zeile „Die Kasse reicht dafür nicht.“; Streifen bleibt offen, „Kaufen“ gesperrt (17 Edge Cases; L3) |
| 4 · Wird gesichert | Antwort nach `sichern_verzug_ms` (100) noch offen | Knopf „Wird gesichert …“ (IV1, B3); alle Tipps verfallen |
| 6 · Abgelehnt (Linie) | Grund von Liniennetz und Takt, z. B. `linie_doppelt` | Satz als erste Zeile (IV2, kein Tipp-Echo); „Kaufen“ gesperrt, „‹ Häfen“ frei |
| Abgelehnt (sonst) | übrige Gründe | Satz des besitzenden Systems als erste Zeile, „Kaufen“ gesperrt |

**Linie anlegen**

| Zustand / Variante | Auslöser | Was sich ändert |
| ---- | ---- | ---- |
| Hafenwahl leer | „Neue Linie“ | Kopf „Tippe 2 bis 4 Häfen auf der Karte.“; „Weiter: Takt wählen“ gesperrt |
| Hafenwahl vorbelegt | „Direkte Linie planen“ | Hafen des Brennpunkts als Hafen 1 |
| 1 bis 4 gewählt | Treffer auf wählbare Häfen | Folge als Lesezeile im Kopf („1 Rotterdam · 2 Dakar“), darunter „Nochmal tippen entfernt.“; Ziffern auf der Karte; keine Entfernen-Einträge (UR12); „Weiter: Takt wählen“ ab 2 Häfen frei |
| Hafen entfernt | erneuter Treffer auf einen gewählten Hafen | Hafen fällt aus der Folge, die übrigen rücken nach; Ziffern auf der Karte neu (Liniennetz und Takt; 17 Regel 19) |
| 5 · Hafen nicht erschlossen | Treffer auf hohlen Hafen | Auswahl unverändert; Satz „Dieser Hafen ist noch nicht erschlossen.“ im Kopf (17 Edge Cases) |
| Vier gewählt | fünfter Treffer | Auswahl unverändert; Satz „Eine Linie braucht 2 bis 4 Häfen.“ (`haefen_zahl`; 17 nennt den Fall nicht, IV13) |
| Takt | „Weiter: Takt wählen“ | Feld mit vier Stufen-Chips, Bedarf-Zeile; ohne Wahl ist „Weiter“ gesperrt |
| Zu wenig freie Schiffe | gewählte Stufe braucht mehr als frei | Bedarf-Zeile „Frei: 1 Schiff · fehlt 1“; Kauf bleibt möglich; ohne freies Schiff entsteht die Linie ohne Schiffe, Lage `ohne_schiffe` (Investitionen und Netzstile, Edge Cases) |

**Region**

| Zustand / Variante | Auslöser | Was sich ändert |
| ---- | ---- | ---- |
| Offen | Eintrag „Nächste Region“ | Streifen; Karte zeigt die Häfen der Region hohl mit Namen; Treffer wirken nicht (17 Regel 19, nur zeigen) |
| Gekauft | angenommen | wie Gekauft (IZ1 A), nur mit der Kopfzeile „Gekauft: …“, ohne Kerbe (IV-OQ-8, Entscheidung des Nutzers 2026-12-09); die Häfen der Region sind ab jetzt wählbar |

**Nach dem Schiffskauf**

| Zustand / Variante | Auslöser | Was sich ändert |
| ---- | ---- | ---- |
| Standard | `schiff_kaufen` angenommen | ersetzt Ebene 2; Linienliste, Fehlbedarf zuerst; Feld leer bis zur Wahl |
| Linie gewählt | Tipp auf eine Linie | Feld „Linie · 4 → 5 Schiffe“ mit Prognose-Zeile; Karte im Linienfilter dieser Linie (17 Tabelle) |
| Wird gerechnet | Linie gewählt, die Prognose hat noch keinen Messpunkt | Zeile 2 des Felds bleibt leer; ab 150 ms steht „wird gerechnet“ in Knochen-Zwei neben einer punktierten Knochen-Zwei-Linie, ohne Spinner (17 Regel 16; wie `brennpunkt.md`, Zustand 1); die Feldhöhe ändert sich nicht |
| Gesetzt (IZ2 A) | `schiffszahl_setzen` angenommen | Feld mit Kerbe „Maßnahme gesetzt“; Kopf nennt die Linie; „Später“ wird „Fertig“; Primärknopf gesperrt |
| Keine Linie (IZ3 A) | Spieler hat keine eigene Linie | Leerzustand (L6): Kopf „Noch keine Linie. Lege eine an und gib ihr das Schiff.“; ein Eintrag „Neue Linie ›“ öffnet Linie anlegen; „Später“ volle Breite |
| Abgelehnt | Grund von Schiffe und Reisen | Satz am Feld, Primärknopf gesperrt bis zur nächsten Wahl |

---

## Interaction Map

Eingabe: nur Touch, ein Finger, wie `hauptbildschirm.md`.

| Element | Geste | Sofortige Rückmeldung | Ergebnis |
| ---- | ---- | ---- | ---- |
| Kauf-Eintrag, Verweis | Tipp | Druckzustand | öffnet den Streifen (150 ms); bei Schiff und Kai aus Kontor, Bogen oder Zielkarte erst die Hafenwahl mit einem Hafen (H A) |
| „Investieren“ (Zielkarte von Einstieg) | Tipp | Druckzustand (`einstieg.md`) | Blatt mit der Liste als Ebene 2 über dem Kontor; „‹ Zurück“ führt zum Kontor; kein Kommando (17 Regel 27) (Entscheidung des Nutzers 2026-12-24, neuer Einstieg) |
| „Neue Linie“ | Tipp | Druckzustand | Linie anlegen, Hafenwahl |
| Hafen-Eintrag „Hafen: X · ändern ›“ | Tipp | Druckzustand | Hafenwahl mit einem Hafen; der Streifen schließt, nichts gesendet |
| Hafen auf der Karte (Hafenwahl) | Tipp | Ziffer bzw. Ring erscheint oder verschwindet | hängt an oder nimmt heraus (Linie; Entfernen nur durch erneutes Antippen, keine Entfernen-Einträge, UR12); wählt bzw. ersetzt die Wahl (ein Hafen) |
| Andere Kartentreffer (Hafenwahl) | Tipp | keine | nichts (17 Regel 19) |
| „Weiter: Takt wählen“, „Weiter“ | Tipp | Druckzustand | nächster Schritt; nichts gesendet |
| „‹ Häfen“ | Tipp | Druckzustand | zurück zur Hafenwahl, Auswahl bleibt |
| Stufen-Chip (Takt) | Tipp | Umriss 3 dp | wählt die Stufe; zweiter Tipp hebt auf |
| „Kaufen“ | Tipp | Druckzustand bis zur Antwort (B3) | sendet `schiff_kaufen`, `kai_kaufen` (`zahl` = aktuell + 1), `linie_kaufen` oder `region_erschliessen` |
| „Abbrechen“ (Streifen) | Tipp | Druckzustand | Liste; nichts gesendet |
| „Abbrechen“ (Hafenwahl, Linie) | Tipp | Druckzustand | Liste des Blatts (17 Regel 19, Edge Cases) |
| „Abbrechen“ (Hafenwahl, ein Hafen) | Tipp | Druckzustand | Ziel offen: Liste oder Streifen mit dem bisherigen Hafen (IV-OQ-10); nichts gesendet |
| Linien-Eintrag (Nach dem Schiffskauf) | Tipp | Druckzustand, Feld zeigt die Linie | wählt; zweiter Tipp auf dieselbe Linie hebt auf |
| „Schiffszahl setzen“ | Tipp | Druckzustand bis zur Antwort | sendet `schiffszahl_setzen` (gewählte Linie, aktuell + 1) |
| „Später“, „Fertig“ | Tipp | Druckzustand | schließt Ebene 2, zurück zur Herkunft; nichts gesendet |
| Liste, Kopf | Wischen senkrecht | scrollt mit Schwung (17) | nur Ansicht |
| „‹ Zurück“, Griff, Karte, Systemgeste | wie `brennpunkt.md` | | Wahl oder offener Streifen verworfen, nichts gesendet; in der Hafenwahl wertet 17 Kartentreffer nach Regel 19 |

- Während Senden verfallen alle Tipps.
- Kein Langdruck, keine Tastatur, keine Texteingabe (17 Regel 13).

---

## Data Requirements

| Daten | Quelle | Lesen/Schreiben | Hinweis |
| ---- | ---- | ---- | ---- |
| Kasse | Wirtschaft und Abrechnung, Lesesicht Konto | lesen | Kopf, „Kasse danach“, „fehlen N“ |
| Preise | `kaufpreis_von` (Investitionen und Netzstile, Formulas) | lesen | Schiff je Klasse, Linie, Kai je Zahl, nächste Region |
| Netzstil-Wort | Investitionen und Netzstile, Lesesicht Stilmaß | lesen | „zu klein“, „Direkt“, „gemischt“, „Hub“ |
| erschlossene Häfen, Regionen, Häfen der nächsten Region | Investitionen und Netzstile | lesen | Hafenwahl, Region |
| Kais je Hafen, `kais_max` | Häfen und Umschlag | lesen | „3 von 4“, nicht wählbar bei 4 |
| Nachweis-Hinweis | Nachweis (`investitionen_nachweis_max`) | lesen | nur `linie_kaufen`, `kai_kaufen`: „Nachweis: ja“ bzw. „Ohne eigenen Nachweis“ |
| Nachweis-Warnung | `LesesichtPort`, `verdraengt_bei_naechstem_eingriff`; Hinweistext von Nachweis („Hinweis vor dem Bestätigen“) | lesen | nur `linie_kaufen`, `kai_kaufen`; Zeile im Streifen bei „wahr“ (17 Regel 10, N18) |
| Bedarf je Takt-Stufe, freie Schiffe | Liniennetz und Takt, Schiffe und Reisen | lesen | Takt-Feld, Bedarf-Zeile, Linien-Vorschau |
| eigene Linien mit Schiffszahl und Bedarf | Liniennetz und Takt | lesen | Nach dem Schiffskauf |
| Prognose | Prognose | lesen | nur Nach dem Schiffskauf, nur bei Wahl |
| Annehmbarkeit | `kauf_vorpruefen`, `KommandoPort.kommando_pruefen` | lesen (wirkungsfrei) | je Eintrag und vor „Kaufen“ |
| Zustand des Kerns | `LesesichtPort.kern_status()` | lesen | |
| gewählte Häfen, Takt-Stufe, gewählte Linie, „Gekauft“-Zeile | 17 | eigener Zustand | nur im offenen Blatt; Häfenfolge und Stufe auch in der Linien-Vorschau |
| Kauf, Schiffszahl | `KommandoPort.kommando_senden` | **schreiben** (ein Kommando) | `schiff_kaufen`, `kai_kaufen`, `linie_kaufen`, `region_erschliessen`, `schiffszahl_setzen` |

- **Auslöser.** 17 liest alle Lesewerte beim Öffnen jeder Oberfläche und bei jedem neuen Snapshot; bei unveränderter Snapshot-ID prüft 17 nicht erneut (17 Regel 9). Jeder Kauf-Eintrag wird dabei mit `kauf_vorpruefen` geprüft, die Nachweis-Warnung vor dem Bestätigen gelesen (17 Regel 10).
- **Null-Verhalten.** Fehlt die Lesesicht oder ist der Kern nicht Live, gilt `brennpunkt.md` (States & Variants, „Lesesicht fehlt“, „Kern nicht Live“). Meldet die Lesesicht `verdraengt_bei_naechstem_eingriff` nicht, steht keine Warnung. Liefert die Prognose noch keinen Messpunkt, steht „wird gerechnet“ (17 Regel 16). Für die übrigen Werte nennt keine Quelle ein eigenes Null-Verhalten.

---

## Events Fired

| Aktion des Spielers | Signal | Daten |
| ---- | ---- | ---- |
| Hafenwahl öffnen, Treffer | Ruf „Hafenwahl“ an die Karte | wählbare Häfen, Gewählte in Reihenfolge; Modus Linie, ein Hafen (IV10) oder nur zeigen |
| Linie wählen (Nach dem Schiffskauf) | Ruf „Linienfilter“ an die Karte; Kandidat an die Prognose | Linie, Schiffszahl + 1 |
| „Kaufen“ | Kommando an den Kern | `schiff_kaufen` (Hafen, Klasse), `kai_kaufen` (Hafen, Zahl, Kaufpreis), `linie_kaufen` (Hafenfolge, Stufe, Kaufpreis), `region_erschliessen` (Region) |
| „Schiffszahl setzen“ | Kommando an den Kern | `schiffszahl_setzen` (Linie, Zielzahl = aktuelle Schiffszahl + 1) |

Keine Analytik im MVP, kein Ton.

---

## Transitions & Animations

| Übergang | Dauer und Kurve | Reduzierte Bewegung |
| ---- | ---- | ---- |
| Blatt öffnet als Ebene 2 | 150 ms Überblendung (17 Visual/Audio, „Ebene 2 ersetzt Ebene 1“) | sofort |
| Bestätigungsstreifen auf und zu | 150 ms (17 Visual/Audio) | sofort |
| Hafenwahl: Sheet auf `sheet_min` | 200 ms, ease-out (Vorschlag dieser Spec; 17 nennt keine Dauer für eine Höhenänderung) | sofort |
| Ziffer oder Ring auf der Karte erscheint, verschwindet | ohne Übergang (Karte) | – |
| Schritt Häfen ↔ Takt | ohne Übergang, nur der Inhalt wechselt | – |
| Nach dem Schiffskauf ersetzt Ebene 2 | ohne Übergang; 17 nennt den Fall nicht (IV-OQ-9) | – |
| Prognose-Zeile: „wird gerechnet“ → Stufe | ohne Übergang (wie `brennpunkt.md`) | – |
| Kasse, Preis, „fehlen N“ ändern sich | ohne Übergang, ohne Hochzählen | – |

Kein Federn, kein Pulsieren, kein Tipp-Echo (17 Game Feel), auch nicht bei einem Kauf.

---

## Input Method Completeness Checklist

Mockup: `design/ux/mockups/investieren-block4.png`. *Mockup-Stand 2026-12-09:* Das Erratum ist behoben; das Mockup rechnet Nach dem Schiffskauf auf 320 mit `zeile_h` 80 und `daumen_oben` 344 (PB1 A, Layout Zones). Es zeigt außerdem den Bestätigungsstreifen einer Linie mit Nachweis-Warnung über „Ohne eigenen Nachweis“ und die Hafenwahl mit „Nochmal tippen entfernt.“ Unterstützt ist nur Touch, wie `hauptbildschirm.md`.

**Touch**

- [x] Jedes bedienbare Element liegt unter `daumen_oben`: Kauf-Einträge, Verweise, „Neue Linie ›“, Linien-Einträge, Takt-Chips, Felder, Knöpfe des Streifens und der Knopfzeilen (17 Regel 1). Der Hafen-Eintrag „Hafen: X · ändern ›“ liegt ebenfalls darunter (IV14). Darüber liegen nur Lesezeilen, Griff und „‹ Zurück“.
- [x] In der Hafenwahl ist die Karte das Ziel; Häfen sind Kartentreffer mit der Trefferfläche der Karte (Karte Regel 15), das Sheet steht auf `sheet_min`.
- [x] Jedes Ziel misst mindestens 44 × 44 dp: Einträge 48 dp hoch (nach dem Schiffskauf `zeile_h`, PB1 A), Takt-Chips etwa 80 × 52 (auf 320 etwa 66 × 52), Felder 60 oder 80, Knöpfe 48, „‹ Zurück“ 44 × 44.
- [x] Jeder Kauf braucht mindestens zwei Tipps (Eintrag, „Kaufen“); Linie anlegen braucht Häfen, „Weiter“, Takt, „Weiter“, „Kaufen“. Keine Tastatur (17 Regel 13).
- [x] Schließen auf drei Wegen: Griff, Karte (außer in der Hafenwahl), Systemgeste; keiner kauft.
- [x] Während Senden verfallen alle Tipps.
- [ ] Systemgeste Zurück: Technik im Web-Export offen (17 OQ-2, HB-OQ-5; IV-OQ-5).

---

## Accessibility

Grundlage: Stufe Standard, Touch-Zuschnitt (`design/accessibility-requirements.md`, BF1; HB-OQ-2 erledigt). Farben wie `brennpunkt.md` und `panels.md`; neue Farben gibt es nicht.

| Punkt | Umsetzung hier | Prüfung |
| ---- | ---- | ---- |
| Trefferflächen | mindestens 44 × 44 dp (Checkliste) | Mockup Block 4 |
| Text auf den Sheets | Knochenweiß 7,51:1, Knochen-Zwei 5,25:1 auf Petrol-Hoch | wie `brennpunkt.md` |
| Inaktive Elemente | nicht gedeckter Name, gesperrter „Kaufen“ 40 %, von WCAG 1.4.3 ausgenommen; „fehlen N“ und der Grund stehen voll lesbar daneben | – |
| Zustand nie nur über Farbe | nicht gedeckt: 40 % und Wort „fehlen“; Verweis: Raute als Form; gewählt: Umriss 3 dp; gesetzt und gekauft: Kerbe und Wort (B4); Nachweis-Warnung: Nachweis-Zeichen und Hinweistext; unumkehrbar: „Nicht rückbaubar.“ als Wort; gewählte Häfen: Ziffer; nicht erschlossene: hohl | Graustufen-Bilder, Mockup Block 4 |
| Unumkehrbare Käufe | zwei Schritte mit Streifen; „Kaufen“ ohne Signalfarbe | 17 Regel 7 |
| Reserve 130 % | Auf 320 × 568 mit Schriftrollen × 1,3 bleibt jeder Bedientext ganz lesbar, und nichts überlappt; der Streifen-Text scrollt, die Knopfzeile steht fest (BF2 A) | `design/accessibility-requirements.md`, Reserve 130 %; AC IV-14 |
| Reduzierte Bewegung | alle Übergänge springen | Schalter Kontor → „Darstellung“: System (Vorgabe, folgt der Systemeinstellung) / An / Aus (BF3 B) |
| Kein Zeitdruck | keine Zeitgrenze für Wahl, Hafenwahl oder Streifen; das neue Schiff wartet auf Reede | – |
| Screenreader | im MVP nicht vorgesehen (HB-OQ-9) | – |

---

## Localization Considerations

- **Quelltext Deutsch.** Texte gehören den Fachsystemen (Einträge, Streifen-Texte, Netzstil-Wörter, „fehlen N“: Investitionen und Netzstile, Wirtschaft und Abrechnung; Ablehnungen und Takt: Liniennetz und Takt; Nach dem Schiffskauf: Investitionen und Netzstile, Schiffe und Reisen). Diese Spec führt keinen eigenen Schlüssel ein; „Gekauft: …“ (IZ1 A) und „Noch keine Linie. …“ (IZ3 A) brauchen Schlüssel beim besitzenden System (IV-OQ-2).
- **Beträge.** Ganze Beträge mit Tausendertrennung nach Gebietsschema. In der Unterzeile eines Eintrags passen auf 320 × 568 etwa 36 Zeichen; „Schiffe · 240 000 · fehlen 1 098 998“ (36 Zeichen) passt (Mockup Block 4). Längere Übersetzungen kürzen die Gruppe, nie den Betrag.
- **Takt-Chips.** Auf 320 × 568 entfällt „Sch.“; der Bedarf steht als Ringe und Zahl. Die Einheit „h“ folgt dem Gebietsschema.
- **Knopftexte.** „Weiter: Takt wählen“ bricht auf 320 × 568 zweizeilig um (Mockup Block 4); das gilt nach K9 als zulässig, der Knopf wächst nicht.
- **Streifen-Text** bricht um; passt er nicht, scrollt er, die Knopfzeile steht fest.
- **Zahlen.** „1 Schiff“, „N weitere“, „3 von 4“ brauchen Einzahl und Mehrzahl.

---

## Acceptance Criteria

Fixtures wie in 17 (`EO_REF`, `EO_SE`, `EO_KLEIN`, `FAKE_LS`, `FAKE_KERN`, `FAKE_KARTE`). UI-Prüfungen mit Playwright im Web-Build; Belege nach `production/qa/evidence/`.

- [ ] **IV-1 (Blatt)** Auf `EO_REF` liegt die Liste ab `daumen_oben` 555,7 mit Einträgen zu 48 dp in der Reihenfolge Schiffe, Linien, Kais, Regionen; der Kopf zeigt Kasse und Netzstil-Wort. Auf `EO_KLEIN` beginnt sie bei 385,3 und scrollt.
- [ ] **IV-2 (Nicht gedeckt)** Mit Kasse 141 002 ist „Hochseefrachter“ gedimmt mit „fehlen 98 998“; ein Tipp öffnet den Streifen mit gesperrtem „Kaufen“.
- [ ] **IV-3 (Verweis)** „Kai bauen ›“ im Brennpunkt-Sheet von `BM_R` öffnet das Blatt als Ebene 2 mit offenem Streifen „Kai kaufen?“, Eintrag „Hafen: Rotterdam · ändern ›“ unter `daumen_oben`, Preis, Kasse danach, „Nicht rückbaubar.“ und Nachweis-Zeile (17 AC-13, AC-33). Der Streifen von „Schiff kaufen ›“ zeigt keine Nachweis-Zeile (ID 0, Investitionen und Netzstile Regel 8).
- [ ] **IV-4 (Kaufen)** „Kaufen“ sendet `kai_kaufen(Rotterdam, aktuell + 1, Kaufpreis)` genau einmal. Nach Annahme zeigt das Blatt die Liste mit „Gekauft: Kai in Rotterdam (3 von 4).“, der neuen Kasse und der Kerbe im Eintrag des Kaufs (IZ1 A; B4); beides steht bis zur nächsten Wahl.
- [ ] **IV-4a (Nachweis-Warnung)** **GIVEN** die Lage aus Nachweis AC-76/AC-77, `FAKE_LS` meldet `verdraengt_bei_naechstem_eingriff`, **WHEN** der Streifen für `kai_kaufen` oder `linie_kaufen` offen ist, **THEN** steht im Text des Streifens eine Zeile mit dem Nachweis-Zeichen (offener Strich mit V-Knick, Knochenweiß) und dem Hinweistext des Nachweises; kein Zinnober, kein Messing; „Kaufen“ bleibt frei und sendet beim ersten Tipp. Ist zugleich `investitionen_nachweis_max` erreicht, steht die Warnung über „Ohne eigenen Nachweis“ (UR8). Für `schiff_kaufen` und `region_erschliessen` erscheinen weder Nachweis-Zeile noch Warnung (17 Regel 10; Nachweis N18; IV-OQ-7).
- [ ] **IV-5 (Hafen wählen)** Aus dem Kontor öffnet „Feederschiff“ die Hafenwahl mit genau einem Hafen; ein Treffer auf Hamburg wählt, ein zweiter Treffer auf Dakar ersetzt die Wahl; „Weiter“ öffnet den Streifen mit „Hafen: Dakar“.
- [ ] **IV-6 (Preis geändert)** Antwortet `FAKE_KERN` auf `kai_kaufen` oder `linie_kaufen` mit `preis_abweichend`, steht „Der Preis hat sich geändert.“ als erste Zeile, Preis und Kasse danach sind neu, „Kaufen“ ist frei und sendet den neuen Preis.
- [ ] **IV-7 (Kasse reicht nicht)** Antwortet `FAKE_KERN` mit dem Grund von `kauf_pruefen`, steht „Die Kasse reicht dafür nicht.“, der Streifen bleibt offen, „Kaufen“ ist gesperrt.
- [ ] **IV-8 (Linie anlegen)** **GIVEN** Linie anlegen mit wählbaren Häfen Hamburg, Rotterdam, New York, Dakar und nicht erschlossenem Savannah, **WHEN** Hamburg, New York, Savannah, Dakar, Rotterdam und noch einmal New York getippt werden, **THEN** zeigt der Kopf nacheinander die Folgen [Hamburg], [Hamburg, New York], unverändert mit „Dieser Hafen ist noch nicht erschlossen.“, [Hamburg, New York, Dakar], [Hamburg, New York, Dakar, Rotterdam], [Hamburg, Dakar, Rotterdam] als Lesezeile, darunter „Nochmal tippen entfernt.“; es gibt keine Entfernen-Einträge (UR12); „Weiter: Takt wählen“ ist ab 2 Häfen frei; ein fünfter wählbarer Hafen bei 4 gewählten lässt die Auswahl unverändert mit „Eine Linie braucht 2 bis 4 Häfen.“; das Sheet ist 240 dp hoch (17 AC-23, AC-38). **GIVEN** gewählt Rotterdam und Dakar, **WHEN** der Spieler weitergeht, **THEN** öffnet „Weiter: Takt wählen“ das Takt-Feld mit vier Chips und Bedarf; „‹ Häfen“ behält Rotterdam und Dakar; Stufe 12 h und „Weiter“ öffnen den Streifen; „Kaufen“ sendet `linie_kaufen([Rotterdam, Dakar], 12 h, 20 000)`. Nach Annahme zeigt die Liste „Gekauft: …“ und die Kerbe in Knochen-Zwei im neuen Linien-Eintrag; „Neue Linie“ trägt keine (IV-OQ-8).
- [ ] **IV-9 (Region)** „Nächste Region“ öffnet den Streifen und ruft „Hafenwahl, nur zeigen“ mit den Häfen der Region; Kartentreffer ändern nichts; der Streifen hat keine Nachweis-Zeile; „Kaufen“ sendet `region_erschliessen`; nach Annahme zeigt die Liste „Gekauft: …“ ohne Kerbe (IZ1 A; IV-OQ-8).
- [ ] **IV-10 (Nach dem Schiffskauf)** Nach angenommenem `schiff_kaufen` ersetzt das Sheet die Ebene 2; die Linie mit dem größten Fehlbedarf steht oben; ein Tipp zeigt „4 → 5 Schiffe“ mit Prognose-Zeile; „Schiffszahl setzen“ sendet `schiffszahl_setzen`, danach Kerbe und „Fertig“ (IZ2 A). „Später“ schließt ohne Kommando (17 AC-34). Die Linien-Einträge sind `zeile_h` hoch (PB1 A). `daumen_oben` liegt auf `EO_SE` bei 443 und auf `EO_KLEIN` bei 344. Hat die Prognose noch keinen Messpunkt, zeigt die Prognose-Zeile ab 150 ms „wird gerechnet“ in Knochen-Zwei neben einer punktierten Linie; die Feldhöhe ändert sich dabei nicht.
- [ ] **IV-11 (Keine Linie)** Ohne eigene Linie zeigt das Sheet den Satz im Kopf, den Eintrag „Neue Linie ›“ und „Später“ (IZ3 A); „Neue Linie ›“ öffnet die Hafenwahl.
- [ ] **IV-12 (Farbe, Belege)** In Graustufen-Screenshots sind nicht gedeckt, Verweis, gewählt, gesetzt und gesperrt unterscheidbar. Screenshots `iv-blatt.png`, `iv-blatt-verweis.png`, `iv-streifen.png`, `iv-streifen-preis.png`, `iv-streifen-kasse.png`, `iv-hafenwahl.png`, `iv-takt.png`, `iv-region.png`, `iv-nach-schiffskauf.png`, `iv-keine-linie.png`, `iv-klein.png`, `iv-streifen-warnung.png`, `iv-reserve-130.png` liegen in `production/qa/evidence/`.
- [ ] **IV-13 (Reaktionszeit)** **GIVEN** iPhone 18 Pro, Safari-Tab und Home-Screen-App, **WHEN** 20 Mal ein Kauf-Eintrag, „Neue Linie“, „Hafen: X · ändern ›“ und der Eintrag „Investieren“ im Kontor getippt werden, **THEN** beginnen Streifen, Hafenwahl beziehungsweise Blatt jedes Mal im selben oder nächsten Bild zu öffnen, höchstens 33 ms nach dem Tipp. Eigener Zielwert dieser Spec, übertragen von 17 AC-40 (dort ab der Meldung der Karte); 17 Game Feel nennt für die Antwort auf einen Tipp das nächste Bild (höchstens 16 ms), Abgleich als GDD-Nachzug. Gemessen wird der Beginn des Öffnens, nicht das Ende der Bewegung.
- [ ] **IV-14 (Reserve 130 %)** Auf `EO_KLEIN` (320 × 568) mit Schriftrollen × 1,3 zeigen Blatt, Streifen, Hafenwahl, Takt und Nach dem Schiffskauf keinen abgeschnittenen Bedientext, und nichts überlappt (`design/accessibility-requirements.md`, Reserve 130 %, BF2 A).
- [ ] **IV-15 (Aus der Zielkarte)** Ruft `FAKE_19` das Investieren-Blatt, steht es als Ebene 2 mit der Liste; kein Eintrag ist gewählt, kein Streifen und keine Hafenwahl ist offen, `FAKE_KERN` hat kein Kommando erhalten. „‹ Zurück“ zeigt das Kontor (17 Regeln 8 und 27). (Entscheidung des Nutzers 2026-12-24, neuer Einstieg)

---

## Mockups

Stand 2026-12-14, zur Freigabe durch den Nutzer. Zustandsbilder je Hauptzustand, Referenz 390 × 844, gebaut aus `design/ux/mockups/investieren.html` (gemeinsame Grundlage `mockup-base.css`, `mockup-base.js`). Übersicht aller Bilder: `design/ux/mockups/investieren-uebersicht.png`. Die älteren Blockbilder (`investieren-block*.png`) bleiben gültig.

- `design/ux/mockups/investieren-blatt-verweis.png`: Blatt mit Verweis aus dem Brennpunkt-Sheet, nicht gedeckter Eintrag
- `design/ux/mockups/investieren-streifen-schiff.png`: Bestätigungsstreifen Schiffskauf mit Hafen-Eintrag, ohne Nachweis-Zeile
- `design/ux/mockups/investieren-streifen-kai.png`: Streifen Kaikauf mit Nachweis-Warnung über „Nachweis: ja“ und „Nicht rückbaubar.“
- `design/ux/mockups/investieren-hafenwahl.png`: Linie anlegen, Hafenwahl mit zwei gewählten Häfen
- `design/ux/mockups/investieren-takt.png`: Linie anlegen, Takt-Feld mit „Frei: 1 Schiff · fehlt 1“
- `design/ux/mockups/investieren-gekauft-kai.png`: Blatt nach dem Kaikauf mit Kopfzeile „Gekauft: …“ und Kerbe (IZ1 A)
- `design/ux/mockups/investieren-region.png`: Streifen Region erschließen, Häfen der Region hohl auf der Karte
- `design/ux/mockups/investieren-nach-schiffskauf.png`: Nach dem Schiffskauf, Linie gewählt, Feld mit Prognose-Zeile

Schrift im Mockup: Platzhalter (Art Bible Abschnitt 7 offen). Beträge, Namen und Zeiten sind Beispielwerte.

**Bekannte offene Punkte (sperren die Freigabe nicht, Stand 2026-12-14):**

- **Schrift.** Schriftfamilie und Schriftgrößen der Mockups sind Platzhalter, weil Art Bible Abschnitt 7 offen ist.
- **Linien-Vorschau.** `investieren-takt.png` zeigt den Raum über dem Feld noch leer; maßgeblich ist die Beschreibung in Layout Zones (IV-OQ-12).
- **Wortlaute.** Den Text des Streifens „Region erschließen“ und des Kopfs nach dem Schiffskauf legt Investitionen und Netzstile fest (UI-4, UI-5); dort stehen bisher nur Inhalte, kein Wortlaut (IV-OQ-2).

---

## Open Questions

| Nr. | Frage | Besitzer | Klären bis |
| ---- | ---- | ---- | ---- |
| IV-OQ-1 | Nachzüge in den GDDs aus IV1–IV14, H, T, NS, IZ1–IZ3 (siehe unten). Diese Spec ändert keine GDD. Erledigt (Stand 2026-12-09, per Grep belegt): IV1 und IV2 in Liniennetz und Takt, Schiffe und Reisen, Brennpunkte und Maßnahmen; IV3 bis IV6, IV9, IV11, IV12 und IZ1 in Investitionen und Netzstile; IV7 in Prognose (Regel 2); IV10 und IV13 in 17 Regel 19; IV14 in 17 Regel 7. IV-OQ-6 bis IV-OQ-8 sind erledigt (2026-12-09); offen ist nur noch IV-OQ-9. | Nutzer, `game-designer` | vor `/create-epics` |
| IV-OQ-2 | Wortlaut und Besitzer von „Gekauft: …“, „Noch keine Linie. …“, „Hafen: X · ändern ›“, „Nochmal tippen entfernt.“, dem Wort neben der Kerbe nach einem Kauf und der Streifen-Zeilen. | `writer`, Investitionen und Netzstile | vor `/create-epics` |
| IV-OQ-3 | ~~IV6: Darstellung des neuen Schiffs auf der Karte.~~ Entschieden 2026-12-08: Umriss wie jedes unzugeteilte Schiff am gewählten Hafen (Investitionen und Netzstile, Visual/Audio; IV6, IV11). | Karte und Netzdarstellung | erledigt |
| IV-OQ-4 | ~~Muster für die Pattern-Bibliothek: Hafenwahl mit einem Hafen, Kauf-Streifen, Schritte im Sheet.~~ Teilweise erledigt: Hafenwahl steht als E8, Kauf-Streifen als B1 in `interaction-patterns.md`. Ein Muster „Schritte im Sheet“ (Häfen → Takt → Streifen) fehlt dort noch. | `ux-designer` (HB-OQ-8) | vor `/create-epics` |
| IV-OQ-5 | Systemgeste Zurück: Technik im Web-Export offen (Input-Checkliste; 17 OQ-2, AC-30; HB-OQ-5). | `technical-director` (ADR) | vor `/create-epics` |
| IV-OQ-6 | ~~GDD-Nachzug UR12: 17 Regel 19 (Form „Wählen“) streicht „und listet die gewählten Häfen mit ‚entfernen‘“; der Kopf zeigt die Häfen als Lesezeile mit „Nochmal tippen entfernt.“.~~ **Erledigt (2026-12-09):** 17 ist in Commit 9627655b nachgezogen; Regel 19 nennt kein „entfernen“ mehr (UR12). E8 in `interaction-patterns.md` war schon nachgezogen. | – | erledigt |
| IV-OQ-7 | ~~GDD-Nachzug Nachweis-Zeile: Investitionen und Netzstile UI-2 und Game Feel „Ehrliche Kosten“ nennen den Nachweis für jeden Kauf; offen auch, wie Warnung und „Ohne eigenen Nachweis“ zugleich stehen.~~ **Entscheidung des Nutzers 2026-12-09:** Die Nachweis-Zeile erscheint nur bei Kommandos mit Eingriffs-ID ungleich 0 (`linie_kaufen`, `kai_kaufen`, `linie_aufloesen`; Investitionen und Netzstile Regeln 7 bis 9, AC-16); `schiff_kaufen` und `region_erschliessen` zeigen keine. Gelten N18-Warnung und „Ohne eigenen Nachweis“ zugleich, steht die Warnung oben, „Ohne eigenen Nachweis“ darunter (wie UR8). Investitionen und Netzstile UI-2 und Game Feel sind nachgezogen. | – | erledigt |
| IV-OQ-8 | ~~Kerbe nach Kauf: B4 schließt Käufe aus; welcher Eintrag trägt die Kerbe bei Linie und Region?~~ **Entscheidung des Nutzers 2026-12-09:** Investitionen und Netzstile Game Feel (IZ1) gilt; B4 in `interaction-patterns.md` ist nachgezogen. Bei einer Linie trägt der neue Linien-Eintrag die Kerbe, beim Kai der Eintrag des Kaufs; eine Region bekommt keine Kerbe, nur die Kopfzeile „Gekauft: …“. Die Kerbe steht in Knochen-Zwei (BP-OQ-10). Investitionen und Netzstile Game Feel ist nachgezogen. | – | erledigt |
| IV-OQ-9 | „Nach dem Schiffskauf“ ist Ebene 2 ohne „‹ Zurück“; 17 Regel 5 gibt jeder Ebene 2 „‹ Zurück“, AC-30 lässt die Systemgeste in Ebene 2 wie „‹ Zurück“ wirken. Gilt die Ausnahme, und was tut die Systemgeste dort? Offen auch der Übergang, mit dem die Oberfläche die Ebene 2 ersetzt: 17 Visual/Audio kennt nur „Ebene 2 ersetzt Ebene 1“ (150 ms Überblendung). | Nutzer, `ux-designer` | vor `/create-epics` |
| IV-OQ-10 | „Abbrechen“ in der Hafenwahl mit einem Hafen: 17 Regel 19 regelt „Abbrechen“ nur für die Form „Wählen“. Führt es zur Liste des Blatts oder, wenn die Hafenwahl aus „Hafen: X · ändern ›“ kam, zurück zum Streifen mit dem bisherigen Hafen? | Nutzer, 17 | vor `/create-epics` |
| IV-OQ-12 | Linien-Vorschau im Takt-Schritt (2026-12-14): Welches Linienzeichen trägt eine noch nicht gekaufte Linie, und in welcher Farbe? 17 Visual/Audio erlaubt die Hausfarbe nur im Bogenkopf und als Linienzeichen in Listen; die Vorschau ist keine Liste. Keine Lesesicht nennt das Zeichen einer künftigen Linie. Bis dahin: Strich in Knochenweiß. | `art-director`, Karte und Netzdarstellung | vor dem ersten UI-Spike |
| IV-OQ-11 | IV8 ist in dieser Spec und in der Git-Historie nirgends definiert; der Verweis „IZ1 A … (damit IV8)“ zeigt vermutlich auf die Frage, wohin das Blatt nach einem Kauf zurückkehrt. Lücke: IV8 nachtragen oder den Verweis streichen. | `ux-designer` | **Erledigt (2026-12-09):** Der Verweis „damit IV8“ ist gestrichen; eine Entscheidung IV8 gibt es nicht. |

**Bereits entschieden (Nutzer, 2026-12-08):** In IV1 bis IV4, IV7 und IV9 gilt 17; die Fach-GDDs haben nachgezogen (IV-OQ-1).

- **IV1, „Wird gesichert“.** Liniennetz und Takt, Schiffe und Reisen, Brennpunkte und Maßnahmen zeigen den Text ab 150 ms; 17 ab `sichern_verzug_ms` 100. Nachzug erledigt.
- **IV2, Ablehnung.** Liniennetz und Takt versetzt das Element um ±3 dp; 17: kein Tipp-Echo, Grund als Satz (wie P2). Nachzug erledigt.
- **IV3, Ansichten.** Investitionen und Netzstile führt UI-2 und UI-3 als eigene Ansichten; 17: Bestätigungsstreifen im Sheet, Linie anlegen als Zustand des Blatts. Nachzug erledigt.
- **IV4, Verweise.** Investitionen und Netzstile: „öffnen UI-2/UI-3 vorbelegt“; 17 Regel 8: Blatt als Ebene 2 mit passendem Eintrag und offenem Streifen, „Investieren ›“ bei mehreren Verweisen. Nachzug erledigt.
- **IV5, Kasse reicht nicht.** Investitionen und Netzstile: „Kasse reicht nicht“; Wirtschaft und Abrechnung: „fehlen [Betrag]“; 17: „Die Kasse reicht dafür nicht.“. Entschieden: der gedimmte Eintrag trägt „fehlen N“ in der Unterzeile; lehnt der Kern trotzdem ab, steht „Die Kasse reicht dafür nicht.“.
- **IV7, Prognose.** Prognose kennt „Nach dem Schiffskauf“ nicht als Herkunft eines Kandidaten; 17 Regel 14 schon. Nachzug erledigt (Prognose Regel 2).
- **IV9, Herkunft.** Investitionen und Netzstile nennt „Kasse“; 17: Kontor und Bogen (wie KO5). Nachzug erledigt.

**Entschieden in den Blöcken 2 bis 4 (Nutzer, 2026-12-08):** H A Hafen im Streifen, T A Takt als eigener Schritt, NS A Linienliste und ein Feld, Netzstil als Wort im Kopf; IZ1 A zurück zur Liste, IZ2 A Sheet bleibt mit Kerbe, IZ3 A Eintrag „Neue Linie“. Daraus folgen die Nachzüge IV10 bis IV14.

**Entschieden (Nutzer, 2026-12-08):** IV6, Darstellung des neuen Schiffs auf der Karte: Umriss wie jedes unzugeteilte Schiff am gewählten Hafen (Investitionen und Netzstile, Visual/Audio). Vorher standen Knochenweiß am Heimathafen (Investitionen und Netzstile) und Umriss (Schiffe und Reisen) gegeneinander.

**Entschieden (Nutzer, 2026-12-09, UR12):** In der Hafenwahl entfernt der Spieler einen Hafen nur durch erneutes Antippen auf der Karte (Liniennetz und Takt). Der Kopf zeigt die gewählten Häfen als Lesezeile und darunter „Nochmal tippen entfernt.“; es gibt keine Entfernen-Einträge. GDD-Nachzug: IV-OQ-6, erledigt.

**Entschieden (Nutzer, 2026-12-09, IV-OQ-7 und IV-OQ-8):** Die Nachweis-Zeile steht nur bei Kommandos mit Eingriffs-ID ungleich 0; in dieser Spec sind das `linie_kaufen` und `kai_kaufen`, `linie_aufloesen` steht in `panels.md`. Gelten N18-Warnung und „Ohne eigenen Nachweis“ zugleich, steht die Warnung oben und „Ohne eigenen Nachweis“ darunter (wie UR8). Nach einem Kauf trägt beim Kai der Eintrag des Kaufs die Kerbe, bei einer Linie der neue Linien-Eintrag; eine Region bekommt keine Kerbe, nur die Kopfzeile „Gekauft: …“. Die Kerbe steht in Knochen-Zwei (BP-OQ-10). Nachgezogen sind Investitionen und Netzstile (UI-2, Game Feel) und `interaction-patterns.md` (B4, L7).

- **IV10, Hafenwahl mit einem Hafen.** 17 Regel 19 kannte die Hafenwahl nur für Linie anlegen (2 bis 4 Häfen) und Region (nur zeigen). H A braucht einen dritten Modus „ein Hafen“ für Schiff und Kai. Nachzug in 17 erledigt (Regel 19, Form „Ein Hafen“).
- **IV11, Hafen beim Schiffskauf.** Kein GDD nannte, wo der Spieler den Hafen des neuen Schiffs wählt (Investitionen und Netzstile: „am Heimathafen“). Diese Spec: wählbar sind erschlossene Häfen. Nachzug in Investitionen und Netzstile erledigt (UI Requirements).
- **IV12, Kai-Anzahl.** Kaikauf ist immer +1; ein Hafen mit 4 Kais ist nicht wählbar. Nachzug in Investitionen und Netzstile erledigt (UI Requirements).
- **IV13, fünfter Hafen.** 17 Regel 19 sagte nicht, was ein Treffer auf einen fünften wählbaren Hafen tut. Diese Spec: Auswahl unverändert, Satz `haefen_zahl` von Liniennetz und Takt. Nachzug in 17 erledigt (Regel 19, AC-23).
- **IV14, Hafen-Eintrag (2026-12-08).** H A stellte „Hafen: X · ändern ›“ zuerst als Lesezeile in den Kopf; 17 Regel 1 erlaubt über `daumen_oben` nur Hinweisband, Griff und „‹ Zurück“. Entschieden: Eintrag 48 dp direkt unter `daumen_oben` über dem Streifen (`liste_min` wie „Hafen ansehen“). Regel 1 bleibt; Nachzug in 17 Regel 7 erledigt.
