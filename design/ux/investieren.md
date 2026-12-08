# UX Spec: Investieren

> **Status**: Ready for Review
> **Author**: Nutzer + Claude (`/ux-design`, `ux-designer`-Linse; Lean-Modus)
> **Last Updated**: 2026-12-08 (Nachzug aus `design/ux/interaction-patterns.md` und `design/accessibility-requirements.md`: „Kaufen“ als Knochenweiß-Fläche, E6; Linien-Einträge nach dem Schiffskauf auf `zeile_h`, PB1 A; Schalter für reduzierte Bewegung, BF3 B; Zugänglichkeitsstufe festgelegt)
> **Journey Phase(s)**: Besuche mit Geld in der Kasse oder mit einem Engpass, den nur ein Kauf löst (keine Journey-Map; siehe `hauptbildschirm.md`, HB-OQ-1)
> **Platform Target**: wie `design/ux/hauptbildschirm.md`: Web-Export für iPhone Safari, nur Hochformat, nur Touch mit einem Finger
> **Template**: UX Spec
> **Quellen**: `design/gdd/entscheidungs-oberflaeche.md` (17), `design/gdd/investitionen-und-netzstile.md`, `design/gdd/liniennetz-und-takt.md`, `design/gdd/schiffe-und-reisen.md`, `design/gdd/karte-und-netzdarstellung.md`, `design/gdd/wirtschaft-und-abrechnung.md`, `design/gdd/brennpunkte-und-massnahmen.md`, `design/gdd/prognose.md`, `design/art/art-bible.md`
> **Mockups**: `design/ux/mockups/investieren-*.png`
> **Baut auf**: `design/ux/hauptbildschirm.md`, `design/ux/brennpunkt.md` (Feld, Prognose-Zeile, Feldhöhe, Knopftext), `design/ux/panels.md` (Bestätigungsstreifen, Stufen-Chips, Zähler), `design/ux/kontor.md` (Einstieg aus Kontor und Bogen, Dispo)

Diese Spec deckt fünf Oberflächen ab: Investieren-Blatt, Bestätigungsstreifen beim Kauf, Linie anlegen mit Hafenwahl, Region erschließen und „Nach dem Schiffskauf“ (17 Regeln 7, 8, 14, 19). Der Bestätigungsstreifen gilt hier für Käufe; für `linie_aufloesen` siehe `panels.md`, für „Neue Welt“ und „Ersetzen“ die Spec `spielstand`. Inhalte, Preise und Wortlaute gehören den Fachsystemen; diese Spec legt Form, Ort und Ablauf fest.

---

## Purpose & Player Need

**Investieren-Blatt.** Der Spieler will wissen: *Was kann ich kaufen, was kostet es, und reicht die Kasse?* Schiffe, Linien, Kais und Regionen stehen mit Preis in einer Liste; ein Eintrag, den die Kasse nicht deckt, sagt, wie viel fehlt (IV5). Der Netzstil steht als Wort (Investitionen und Netzstile, UI-1).

**Bestätigungsstreifen.** Vor jedem Kauf sieht der Spieler Preis, Kasse danach, ob der Kauf einen eigenen Nachweis bekommt, und bei Kai und Region „nicht rückbaubar“. Ein Kauf braucht zwei Tipps (17 Regel 7).

**Linie anlegen.** Der Spieler wählt 2 bis 4 Häfen direkt auf der Karte, dann den Takt, dann kauft er (17 Regel 19).

**Region erschließen.** Der Spieler sieht auf der Karte, welche Häfen eine Region bringt, bevor er kauft.

**Nach dem Schiffskauf.** Ein neues Schiff liegt unzugeteilt auf Reede und kostet Betrieb. Der Spieler kann es gleich einer Linie geben, mit Prognose, oder „Später“ wählen (Investitionen und Netzstile, UI-4; 17 Regel 14).

Ohne diese Oberflächen könnte der Spieler sein Netz nicht wachsen lassen; Maßnahmen allein verschieben nur, was er schon hat.

---

## Player Context on Arrival

- **Aus Kontor oder Bogen:** freiwillig, mit Geld in der Kasse und einem Plan; oft nach einer guten Abrechnung.
- **Aus einem Brennpunkt oder dem Hafen-Panel:** gezielt, mit einem Engpass vor Augen („Kai bauen“, „Schiff kaufen“, „Größere Klasse“, „Direkte Linie planen“). Der Spieler erwartet den passenden Kauf schon vorbereitet.
- **Stimmung:** ruhig und abwägend. Käufe sind die größten und meist unumkehrbaren Eingriffe des Spiels; kein Zeitdruck (Säule 4).

*Annahme:* keine Journey-Map (`hauptbildschirm.md`, HB-OQ-1).

---

## Navigation Position

- Kontor, Abrechnungsbogen (Eintrag „Investieren“), Hafen-Panel („Kai bauen“), Brennpunkt-Sheet (Verweis) → **Investieren-Blatt (Ebene 2)**.
- Im Blatt: **Bestätigungsstreifen** (keine eigene Ebene), Zustand **Linie anlegen** (Hafenwahl → Takt → Streifen), **Region** (Streifen, Karte zeigt die Häfen).
- Nach angenommenem `schiff_kaufen` ersetzt **Nach dem Schiffskauf (Ebene 2)** das Blatt (17 Tabelle der Oberflächen).

Mockup: `design/ux/mockups/investieren-block1.png`.

---

## Entry & Exit Points

**Eingänge**

| Von | Auslöser | Blatt öffnet | Hinweis |
| ---- | ---- | ---- | ---- |
| Kontor | Eintrag „Investieren“ | Liste | Ebene 2 |
| Abrechnungsbogen | Eintrag „Investieren“ | Liste | Ebene 2 (`kontor.md`, KO7) |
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

Mockup: `design/ux/mockups/investieren-block2.png`. Investieren-Blatt, Takt-Schritt, Region und Nach dem Schiffskauf sind Sheets nach 17 (Formeln `sheet_oben`, `daumen_oben`); die Hafenwahl hält das Sheet auf `sheet_min` (17 Regel 19). Es gelten aus `brennpunkt.md`: Feld, Prognose-Zeile, Feldhöhe nach Bildbreite (K10), Knopftext (K9); aus `panels.md`: Stufen-Chips mit Bedarf (T), Bestätigungsstreifen ersetzt Liste und Felder (Z3), scrollende Liste. Entschieden vom Nutzer am 2026-12-08: Hafen im Streifen (H A), Takt als eigener Schritt (T A), Nach dem Schiffskauf mit Linienliste und einem Feld (NS A). Der Netzstil steht als Wort in der Kopfzeile des Blatts.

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

```
│ ‹ Zurück  Investieren        │
╞══════════════════════════════╡ daumen_oben
│ Hafen: Rotterdam · ändern  › │ Eintrag 48, nur Schiff und Kai (H A, IV14)
│ Feederschiff kaufen?         │ Streifen ersetzt die Liste (Z3)
│ Preis 72 000 · Kasse danach …│
│ Liegt danach frei auf Reede …│
│ Nachweis: ja                 │ bzw. „Ohne eigenen Nachweis“
│ [Abbrechen]   [  Kaufen  ]   │ Knopfzeile 64
└──────────────────────────────┘
```

**Linie anlegen: Hafenwahl → Takt → Streifen**

```
│ Karte, gewählte Häfen mit    │
│ Ziffer, nicht wählbare hohl  │
├──────────── ═ ───────────────┤ H − safe_u − sheet_min
│ ‹ Zurück  Neue Linie · Häfen │
│ 1 Rotterdam · 2 Dakar        │
│ [Abbrechen] [Weiter: Takt …] │
└──────────────────────────────┘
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
- **Hafenwahl.** Sheet fest auf `sheet_min` (17 Regel 19). Kopf: Aufforderung und die gewählten Häfen in ihrer Reihenfolge; auf der Karte Ziffern. Knopfzeile: „Abbrechen“ links, „Weiter: Takt wählen“ rechts, frei bei 2 bis 4 Häfen.
- **Takt (T A).** Ein Feld 96 dp aus vier Stufen-Chips 24/12/8/6 h mit Ringen und Schiffsbedarf, darunter die Bedarf-Zeile (wie `panels.md` T). Kopf: Häfenfolge, Preis „unabhängig von der Länge“. Knopfzeile: „‹ Häfen“ links (Auswahl bleibt), „Weiter“ rechts öffnet den Streifen.
- **Region.** Kopf mit Regionsname; Streifen mit Preis, Kasse danach, wählbaren Häfen, Preis der nächsten Region und „Nicht rückbaubar.“.
- **Nach dem Schiffskauf (NS A).** Kopf: Klasse, Ort, „kostet Betrieb“. Listenbereich mit den eigenen Linien (bis 12), Fehlbedarf zuerst, dann nach Nähe; mindestens ein Eintrag hoch (`liste_min`). Ein Tipp wählt die Linie; das eine Feld darunter zeigt „4 → 5 Schiffe“ mit Prognose-Zeile (genau ein Kandidat, 17 Regel 14). Knopfzeile: „Später“ links, „Schiffszahl setzen“ rechts.

### Component Inventory

| Element | Oberfläche | Form | Quelle |
| ---- | ---- | ---- | ---- |
| Kopfzeile Kasse und Netzstil | Blatt | Lesezeile 18 dp; Netzstil als Wort „zu klein“, „Direkt“, „gemischt“, „Hub“ | Investitionen und Netzstile, UI-1 |
| Kauf-Eintrag | Blatt | 48 dp, Name, Unterzeile „Gruppe · Preis“; nicht gedeckt: Name 40 %, „fehlen N“ (IV5) | 17 Regel 8 |
| Verweis-Eintrag | Blatt | 48 dp mit zitierter Raute, Unterzeile „Verweis · Preis“ | 17 Regel 8 |
| Hafen-Eintrag | Streifen Schiff, Kai | Listeneintrag 48 dp unter `daumen_oben`, „Hafen: X“, Unterzeile „ändern“, › | H A, IV14 |
| Bestätigungsstreifen | Kauf, Region | Titel 17 fett; Zeilen 13: Preis und Kasse danach, Folge, Nachweis, „Nicht rückbaubar.“ bei Kai und Region | 17 Regel 7, `panels.md` Z3 |
| „Kaufen“ | Streifen | Primärknopf rechts, Knochenweiß-Fläche mit Petrol-Text halbfett (Gegenfarbe auf Petrol-Hoch); keine Signalfarbe | 17 Regel 10, `interaction-patterns.md` E6 |
| Hafenwahl-Sheet | Linie, Schiff, Kai | Sheet `sheet_min`; Karte mit Ziffern (Linie) bzw. einem Ring (Schiff, Kai) | 17 Regel 19 |
| Takt-Feld | Linie anlegen | vier Stufen-Chips 52 dp mit Ringen und Bedarf in einem Feld 96 dp | `panels.md` T |
| „‹ Häfen“ | Takt | Sekundärknopf links | 17 Regel 19 |
| Linien-Eintrag | Nach dem Schiffskauf | `zeile_h` (60, auf SE und 320 80; PB1 A), Name, Unterzeile „N Schiffe · Bedarf M“ | Investitionen und Netzstile, UI-4 |
| Schiffszahl-Feld | Nach dem Schiffskauf | Feld wie `brennpunkt.md`, „Linie · 4 → 5 Schiffe“, Prognose-Zeile | 17 Regel 14 |
| „Später“ | Nach dem Schiffskauf | Sekundärknopf links; sendet nichts | Investitionen und Netzstile, UI-4 |

### Information Hierarchy

1. **Blatt:** was die Kasse hergibt (Kasse), wie das Netz steht (Netzstil), dann die Käufe mit Preis; was nicht gedeckt ist, sagt, wie viel fehlt.
2. **Streifen:** was gekauft wird und wo, Preis und Kasse danach, Folge, Nachweis, ob unumkehrbar.
3. **Linie anlegen:** welche Häfen in welcher Folge, dann welcher Takt und wie viele Schiffe er braucht, dann der Preis.
4. **Nach dem Schiffskauf:** wo das Schiff liegt und dass es Betrieb kostet, welche Linie es braucht, was es dort bringt.

---

## States & Variants

Mockup: `design/ux/mockups/investieren-block3.png` (Bilder 1 bis 6, IZ1 bis IZ3). Entscheidungen des Nutzers (2026-12-08): IZ1 A zurück zur Liste, IZ2 A Sheet bleibt mit Kerbe, IZ3 A Eintrag „Neue Linie“. Senden, Nicht gesichert, Nicht Live und Lesesicht fehlt gelten wie in `brennpunkt.md` (States & Variants) und werden hier nur genannt, wo Investieren abweicht.

**Investieren-Blatt**

| Zustand / Variante | Auslöser | Was sich ändert |
| ---- | ---- | ---- |
| Standard | Eintrag „Investieren“ in Kontor oder Bogen | Kopf: Kasse und Netzstil; Einträge Schiffe, Linien, Kais, Regionen |
| Mit Verweisen | „Investieren ›“ im Brennpunkt-Sheet | Verweise mit zitierter Raute oben, dann die Liste (17 Regel 8) |
| Eintrag nicht gedeckt | `kauf_vorpruefen` meldet zu wenig Kasse | Name 40 %, Unterzeile „fehlen N“ (IV5); ein Tipp öffnet den Streifen mit gesperrtem „Kaufen“ |
| 1 · Kasse unter null | Dispo | alle Einträge wie „nicht gedeckt“; das Dispo-Band steht nur im Kontor (KO6) |
| Alle Regionen erschlossen | `region_erschlossen` für die nächste | Eintrag „Nächste Region“ fehlt (Investitionen und Netzstile, Edge Cases) |
| Linien voll | `linien_max` | Eintrag „Neue Linie“ gedimmt, Unterzeile „Mehr Linien gehen nicht.“ |
| Gekauft (IZ1 A) | Kauf von Kai, Linie oder Region angenommen | Streifen schließt, Liste mit neuem Stand; erste Kopfzeile „Gekauft: Kai in Rotterdam (3 von 4).“ bis zur nächsten Wahl (wie KO2) |

**Bestätigungsstreifen**

| Zustand / Variante | Auslöser | Was sich ändert |
| ---- | ---- | ---- |
| Offen | Tipp auf einen Eintrag oder „Weiter“ nach Hafenwahl bzw. Takt | Streifen ersetzt die Liste (Z3); Titel, Preis, Kasse danach, Folge, Nachweis; bei Kai und Region „Nicht rückbaubar.“ |
| Ohne eigenen Nachweis | `investitionen_nachweis_max` (2) erreicht | Zeile „Ohne eigenen Nachweis“ statt „Nachweis: ja“ |
| 2 · Preis geändert | Ablehnung `preis_abweichend` | erste Zeile „Der Preis hat sich geändert.“, neuer Preis und Kasse danach; „Kaufen“ bleibt frei und sendet den neuen Preis (Investitionen und Netzstile, AC-27) |
| 3 · Kasse reicht nicht | Ablehnung, Kasse seit der Vorprüfung gesunken | erste Zeile „Die Kasse reicht dafür nicht.“; Streifen bleibt offen, „Kaufen“ gesperrt (17 Edge Cases) |
| 4 · Wird gesichert | Antwort nach `sichern_verzug_ms` (100) noch offen | Knopf „Wird gesichert …“ (IV1); alle Tipps verfallen |
| 6 · Abgelehnt (Linie) | Grund von Liniennetz und Takt, z. B. `linie_doppelt` | Satz als erste Zeile (IV2, kein Tipp-Echo); „Kaufen“ gesperrt, „‹ Häfen“ frei |
| Abgelehnt (sonst) | übrige Gründe | Satz des besitzenden Systems als erste Zeile, „Kaufen“ gesperrt |

**Linie anlegen**

| Zustand / Variante | Auslöser | Was sich ändert |
| ---- | ---- | ---- |
| Hafenwahl leer | „Neue Linie“ | Kopf „Tippe 2 bis 4 Häfen auf der Karte.“; „Weiter: Takt wählen“ gesperrt |
| Hafenwahl vorbelegt | „Direkte Linie planen“ | Hafen des Brennpunkts als Hafen 1 |
| 2 bis 4 gewählt | Treffer auf wählbare Häfen | Folge im Kopf, Ziffern auf der Karte; „Weiter: Takt wählen“ frei |
| 5 · Hafen nicht erschlossen | Treffer auf hohlen Hafen | Auswahl unverändert; Satz „Dieser Hafen ist noch nicht erschlossen.“ im Kopf (17 Edge Cases) |
| Vier gewählt | fünfter Treffer | Auswahl unverändert; Satz „Eine Linie braucht 2 bis 4 Häfen.“ (`haefen_zahl`; 17 nennt den Fall nicht, IV13) |
| Takt | „Weiter: Takt wählen“ | Feld mit vier Stufen-Chips, Bedarf-Zeile; ohne Wahl ist „Weiter“ gesperrt |
| Zu wenig freie Schiffe | gewählte Stufe braucht mehr als frei | Bedarf-Zeile „Frei: 1 Schiff · fehlt 1“; Kauf bleibt möglich; ohne freies Schiff entsteht die Linie ohne Schiffe, Lage `ohne_schiffe` (Investitionen und Netzstile, Edge Cases) |

**Region**

| Zustand / Variante | Auslöser | Was sich ändert |
| ---- | ---- | ---- |
| Offen | Eintrag „Nächste Region“ | Streifen; Karte zeigt die Häfen der Region hohl mit Namen; Treffer wirken nicht (17 Regel 19, nur zeigen) |
| Gekauft | angenommen | wie Gekauft (IZ1 A); die Häfen der Region sind ab jetzt wählbar |

**Nach dem Schiffskauf**

| Zustand / Variante | Auslöser | Was sich ändert |
| ---- | ---- | ---- |
| Standard | `schiff_kaufen` angenommen | ersetzt Ebene 2; Linienliste, Fehlbedarf zuerst; Feld leer bis zur Wahl |
| Linie gewählt | Tipp auf eine Linie | Feld „Linie · 4 → 5 Schiffe“ mit Prognose-Zeile; Karte im Linienfilter dieser Linie (17 Tabelle) |
| Gesetzt (IZ2 A) | `schiffszahl_setzen` angenommen | Feld mit Kerbe „Maßnahme gesetzt“; Kopf nennt die Linie; „Später“ wird „Fertig“; Primärknopf gesperrt |
| Keine Linie (IZ3 A) | Spieler hat keine eigene Linie | Kopf „Noch keine Linie. Lege eine an und gib ihr das Schiff.“; ein Eintrag „Neue Linie ›“ öffnet Linie anlegen; „Später“ volle Breite |
| Abgelehnt | Grund von Schiffe und Reisen | Satz am Feld, Primärknopf gesperrt bis zur nächsten Wahl |

---

## Interaction Map

Eingabe: nur Touch, ein Finger, wie `hauptbildschirm.md`.

| Element | Geste | Sofortige Rückmeldung | Ergebnis |
| ---- | ---- | ---- | ---- |
| Kauf-Eintrag, Verweis | Tipp | Druckzustand | öffnet den Streifen (150 ms); bei Schiff und Kai aus Kontor oder Bogen erst die Hafenwahl mit einem Hafen (H A) |
| „Neue Linie“ | Tipp | Druckzustand | Linie anlegen, Hafenwahl |
| Hafen-Eintrag „Hafen: X · ändern ›“ | Tipp | Druckzustand | Hafenwahl mit einem Hafen; der Streifen schließt, nichts gesendet |
| Hafen auf der Karte (Hafenwahl) | Tipp | Ziffer bzw. Ring erscheint oder verschwindet | hängt an oder nimmt heraus (Linie); wählt (ein Hafen) |
| Andere Kartentreffer (Hafenwahl) | Tipp | keine | nichts (17 Regel 19) |
| „Weiter: Takt wählen“, „Weiter“ | Tipp | Druckzustand | nächster Schritt; nichts gesendet |
| „‹ Häfen“ | Tipp | Druckzustand | zurück zur Hafenwahl, Auswahl bleibt |
| Stufen-Chip (Takt) | Tipp | Umriss 3 dp | wählt die Stufe; zweiter Tipp hebt auf |
| „Kaufen“ | Tipp | Druckzustand bis zur Antwort | sendet `schiff_kaufen`, `kai_kaufen` (`zahl` = aktuell + 1), `linie_kaufen` oder `region_erschliessen` |
| „Abbrechen“ (Streifen) | Tipp | Druckzustand | Liste; nichts gesendet |
| „Abbrechen“ (Hafenwahl) | Tipp | Druckzustand | Liste des Blatts (17 Edge Cases) |
| Linien-Eintrag (Nach dem Schiffskauf) | Tipp | Druckzustand, Feld zeigt die Linie | wählt; zweiter Tipp auf dieselbe Linie hebt auf |
| „Schiffszahl setzen“ | Tipp | Druckzustand bis zur Antwort | sendet `schiffszahl_setzen` (aktuell + 1) |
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
| Nachweis-Hinweis | Nachweis (`investitionen_nachweis_max`) | lesen | „Nachweis: ja“ bzw. „Ohne eigenen Nachweis“ |
| Bedarf je Takt-Stufe, freie Schiffe | Liniennetz und Takt, Schiffe und Reisen | lesen | Takt-Feld, Bedarf-Zeile |
| eigene Linien mit Schiffszahl und Bedarf | Liniennetz und Takt | lesen | Nach dem Schiffskauf |
| Prognose | Prognose | lesen | nur Nach dem Schiffskauf, nur bei Wahl |
| Annehmbarkeit | `kauf_vorpruefen`, `KommandoPort.kommando_pruefen` | lesen (wirkungsfrei) | je Eintrag und vor „Kaufen“ |
| Zustand des Kerns | `LesesichtPort.kern_status()` | lesen | |
| gewählte Häfen, Takt-Stufe, gewählte Linie, „Gekauft“-Zeile | 17 | eigener Zustand | nur im offenen Blatt |
| Kauf, Schiffszahl | `KommandoPort.kommando_senden` | **schreiben** (ein Kommando) | `schiff_kaufen`, `kai_kaufen`, `linie_kaufen`, `region_erschliessen`, `schiffszahl_setzen` |

---

## Events Fired

| Aktion des Spielers | Signal | Daten |
| ---- | ---- | ---- |
| Hafenwahl öffnen, Treffer | Ruf „Hafenwahl“ an die Karte | wählbare Häfen, Gewählte in Reihenfolge; Modus Linie, ein Hafen (IV10) oder nur zeigen |
| Linie wählen (Nach dem Schiffskauf) | Ruf „Linienfilter“ an die Karte; Kandidat an die Prognose | Linie, Schiffszahl + 1 |
| „Kaufen“ | Kommando an den Kern | `schiff_kaufen` (Hafen, Klasse), `kai_kaufen` (Hafen, Zahl, Kaufpreis), `linie_kaufen` (Hafenfolge, Stufe, Kaufpreis), `region_erschliessen` (Region) |
| „Schiffszahl setzen“ | Kommando an den Kern | `schiffszahl_setzen` |

Keine Analytik im MVP, kein Ton.

---

## Transitions & Animations

| Übergang | Dauer und Kurve | Reduzierte Bewegung |
| ---- | ---- | ---- |
| Blatt öffnet als Ebene 2 | 200 ms wie `brennpunkt.md` | sofort |
| Bestätigungsstreifen auf und zu | 150 ms (17 Visual/Audio) | sofort |
| Hafenwahl: Sheet auf `sheet_min` | 200 ms, ease-out | sofort |
| Ziffer oder Ring auf der Karte erscheint, verschwindet | ohne Übergang (Karte) | – |
| Schritt Häfen ↔ Takt | ohne Übergang, nur der Inhalt wechselt | – |
| Nach dem Schiffskauf ersetzt Ebene 2 | ohne Übergang | – |
| Kasse, Preis, „fehlen N“ ändern sich | ohne Übergang, ohne Hochzählen | – |

Kein Federn, kein Pulsieren, kein Tipp-Echo (17 Game Feel), auch nicht bei einem Kauf.

---

## Input Method Completeness Checklist

Mockup: `design/ux/mockups/investieren-block4.png`. Unterstützt ist nur Touch, wie `hauptbildschirm.md`.

**Touch**

- [x] Jedes bedienbare Element liegt unter `daumen_oben`: Kauf-Einträge, Verweise, „Neue Linie ›“, Linien-Einträge, Takt-Chips, Felder, Knöpfe des Streifens und der Knopfzeilen (17 Regel 1). Der Hafen-Eintrag „Hafen: X · ändern ›“ liegt ebenfalls darunter (IV14). Darüber liegen nur Lesezeilen, Griff und „‹ Zurück“.
- [x] In der Hafenwahl ist die Karte das Ziel; Häfen sind Kartentreffer mit der Trefferfläche der Karte (Karte Regel 15), das Sheet steht auf `sheet_min`.
- [x] Jedes Ziel misst mindestens 44 × 44 dp: Einträge 48 dp hoch (nach dem Schiffskauf `zeile_h`, PB1 A), Takt-Chips etwa 80 × 52 (auf 320 etwa 66 × 52), Felder 60 oder 80, Knöpfe 48, „‹ Zurück“ 44 × 44.
- [x] Jeder Kauf braucht mindestens zwei Tipps (Eintrag, „Kaufen“); Linie anlegen braucht Häfen, „Weiter“, Takt, „Weiter“, „Kaufen“. Keine Tastatur (17 Regel 13).
- [x] Schließen auf drei Wegen: Griff, Karte (außer in der Hafenwahl), Systemgeste; keiner kauft.
- [x] Während Senden verfallen alle Tipps.
- [ ] Systemgeste Zurück: Technik im Web-Export offen (17 OQ-2, HB-OQ-5).

---

## Accessibility

Grundlage: Stufe Standard, Touch-Zuschnitt (`design/accessibility-requirements.md`, BF1; HB-OQ-2 erledigt). Farben wie `brennpunkt.md` und `panels.md`; neue Farben gibt es nicht.

| Punkt | Umsetzung hier | Prüfung |
| ---- | ---- | ---- |
| Trefferflächen | mindestens 44 × 44 dp (Checkliste) | Mockup Block 4 |
| Text auf den Sheets | Knochenweiß 7,51:1, Knochen-Zwei 5,25:1 auf Petrol-Hoch | wie `brennpunkt.md` |
| Inaktive Elemente | nicht gedeckter Name, gesperrter „Kaufen“ 40 %, von WCAG 1.4.3 ausgenommen; „fehlen N“ und der Grund stehen voll lesbar daneben | – |
| Zustand nie nur über Farbe | nicht gedeckt: 40 % und Wort „fehlen“; Verweis: Raute als Form; gewählt: Umriss 3 dp; gesetzt: Kerbe und Wort; unumkehrbar: „Nicht rückbaubar.“ als Wort; gewählte Häfen: Ziffer; nicht erschlossene: hohl | Graustufen-Bilder, Mockup Block 4 |
| Unumkehrbare Käufe | zwei Schritte mit Streifen; „Kaufen“ ohne Signalfarbe | 17 Regel 7 |
| Reduzierte Bewegung | alle Übergänge springen | Schalter Kontor → „Darstellung“: System (Vorgabe, folgt der Systemeinstellung) / An / Aus (BF3 B) |
| Kein Zeitdruck | keine Zeitgrenze für Wahl, Hafenwahl oder Streifen; das neue Schiff wartet auf Reede | – |
| Screenreader | im MVP nicht vorgesehen (HB-OQ-9) | – |

---

## Localization Considerations

- **Quelltext Deutsch.** Texte gehören den Fachsystemen (Einträge, Streifen-Texte, Netzstil-Wörter, „fehlen N“: Investitionen und Netzstile, Wirtschaft und Abrechnung; Ablehnungen und Takt: Liniennetz und Takt; Nach dem Schiffskauf: Investitionen und Netzstile, Schiffe und Reisen). Diese Spec führt keinen eigenen Schlüssel ein; „Gekauft: …“ (IZ1 A) und „Noch keine Linie. …“ (IZ3 A) brauchen Schlüssel beim besitzenden System (IV-OQ-2).
- **Beträge.** Ganze Beträge mit Tausendertrennung nach Gebietsschema. In der Unterzeile eines Eintrags passen auf 320 × 568 etwa 34 Zeichen; „Schiffe · 240 000 · fehlen 1 098 998“ passt (Mockup Block 4). Längere Übersetzungen kürzen die Gruppe, nie den Betrag.
- **Takt-Chips.** Auf 320 × 568 entfällt „Sch.“; der Bedarf steht als Ringe und Zahl. Die Einheit „h“ folgt dem Gebietsschema.
- **Knopftexte.** „Weiter: Takt wählen“ bricht auf 320 × 568 zweizeilig um (Mockup Block 4); das gilt nach K9 als zulässig, der Knopf wächst nicht.
- **Streifen-Text** bricht um; passt er nicht, scrollt er, die Knopfzeile steht fest.
- **Zahlen.** „1 Schiff“, „N weitere“, „3 von 4“ brauchen Einzahl und Mehrzahl.

---

## Acceptance Criteria

Fixtures wie in 17 (`EO_REF`, `EO_SE`, `EO_KLEIN`, `FAKE_LS`, `FAKE_KERN`, `FAKE_KARTE`). UI-Prüfungen mit Playwright im Web-Build; Belege nach `production/qa/evidence/`.

- [ ] **IV-1 (Blatt)** Auf `EO_REF` liegt die Liste ab `daumen_oben` 555,7 mit Einträgen zu 48 dp in der Reihenfolge Schiffe, Linien, Kais, Regionen; der Kopf zeigt Kasse und Netzstil-Wort. Auf `EO_KLEIN` beginnt sie bei 385,3 und scrollt.
- [ ] **IV-2 (Nicht gedeckt)** Mit Kasse 141 002 ist „Hochseefrachter“ gedimmt mit „fehlen 98 998“; ein Tipp öffnet den Streifen mit gesperrtem „Kaufen“.
- [ ] **IV-3 (Verweis)** „Kai bauen ›“ im Brennpunkt-Sheet von `BM_R` öffnet das Blatt als Ebene 2 mit offenem Streifen „Kai kaufen?“, Eintrag „Hafen: Rotterdam · ändern ›“ unter `daumen_oben`, Preis, Kasse danach, „Nicht rückbaubar.“ und Nachweis-Zeile (17 AC-13, AC-33).
- [ ] **IV-4 (Kaufen)** „Kaufen“ sendet `kai_kaufen(Rotterdam, aktuell + 1, Kaufpreis)` genau einmal. Nach Annahme zeigt das Blatt die Liste mit „Gekauft: Kai in Rotterdam (3 von 4).“ und der neuen Kasse (IZ1 A).
- [ ] **IV-5 (Hafen wählen)** Aus dem Kontor öffnet „Feederschiff“ die Hafenwahl mit genau einem Hafen; ein Treffer auf Hamburg wählt, ein zweiter Treffer auf Dakar ersetzt die Wahl; „Weiter“ öffnet den Streifen mit „Hafen: Dakar“.
- [ ] **IV-6 (Preis geändert)** Antwortet `FAKE_KERN` mit `preis_abweichend`, steht „Der Preis hat sich geändert.“ als erste Zeile, Preis und Kasse danach sind neu, „Kaufen“ ist frei und sendet den neuen Preis.
- [ ] **IV-7 (Kasse reicht nicht)** Antwortet `FAKE_KERN` mit dem Grund von `kauf_pruefen`, steht „Die Kasse reicht dafür nicht.“, der Streifen bleibt offen, „Kaufen“ ist gesperrt.
- [ ] **IV-8 (Linie anlegen)** Hafenwahl wie 17 AC-23; danach öffnet „Weiter: Takt wählen“ das Takt-Feld mit vier Chips und Bedarf; „‹ Häfen“ behält Rotterdam und Dakar; Stufe 12 h und „Weiter“ öffnen den Streifen; „Kaufen“ sendet `linie_kaufen([Rotterdam, Dakar], 12 h, 20 000)`.
- [ ] **IV-9 (Region)** „Nächste Region“ öffnet den Streifen und ruft „Hafenwahl, nur zeigen“ mit den Häfen der Region; Kartentreffer ändern nichts; „Kaufen“ sendet `region_erschliessen`.
- [ ] **IV-10 (Nach dem Schiffskauf)** Nach angenommenem `schiff_kaufen` ersetzt das Sheet die Ebene 2; die Linie mit dem größten Fehlbedarf steht oben; ein Tipp zeigt „4 → 5 Schiffe“ mit Prognose-Zeile; „Schiffszahl setzen“ sendet `schiffszahl_setzen`, danach Kerbe und „Fertig“ (IZ2 A). „Später“ schließt ohne Kommando (17 AC-34). Die Linien-Einträge sind `zeile_h` hoch (PB1 A). `daumen_oben` liegt auf `EO_SE` bei 443 und auf `EO_KLEIN` bei 344.
- [ ] **IV-11 (Keine Linie)** Ohne eigene Linie zeigt das Sheet den Satz im Kopf, den Eintrag „Neue Linie ›“ und „Später“ (IZ3 A); „Neue Linie ›“ öffnet die Hafenwahl.
- [ ] **IV-12 (Farbe, Belege)** In Graustufen-Screenshots sind nicht gedeckt, Verweis, gewählt, gesetzt und gesperrt unterscheidbar. Screenshots `iv-blatt.png`, `iv-blatt-verweis.png`, `iv-streifen.png`, `iv-streifen-preis.png`, `iv-streifen-kasse.png`, `iv-hafenwahl.png`, `iv-takt.png`, `iv-region.png`, `iv-nach-schiffskauf.png`, `iv-keine-linie.png`, `iv-klein.png` liegen in `production/qa/evidence/`.

---

## Open Questions

| Nr. | Frage | Besitzer | Klären bis |
| ---- | ---- | ---- | ---- |
| IV-OQ-1 | Nachzüge in den GDDs aus IV1–IV14, H, T, NS, IZ1–IZ3 (siehe unten). Diese Spec ändert keine GDD. | Nutzer, `game-designer` | vor `/create-epics` |
| IV-OQ-2 | Wortlaut und Besitzer von „Gekauft: …“, „Noch keine Linie. …“, „Hafen: X · ändern ›“ und der Streifen-Zeilen. | `writer`, Investitionen und Netzstile | vor `/create-epics` |
| IV-OQ-3 | IV6: Darstellung des neuen Schiffs auf der Karte (Knochenweiß am Heimathafen oder Umriss). | Karte und Netzdarstellung | vor dem ersten UI-Spike |
| IV-OQ-4 | Muster für die Pattern-Bibliothek: Hafenwahl mit einem Hafen, Kauf-Streifen, Schritte im Sheet. | `ux-designer` (HB-OQ-8) | nach den sechs Specs |

**Bereits entschieden (Nutzer, 2026-12-08):** In IV1 bis IV4, IV7 und IV9 gilt 17; die Fach-GDDs ziehen nach.

- **IV1, „Wird gesichert“.** Liniennetz und Takt, Schiffe und Reisen, Brennpunkte und Maßnahmen zeigen den Text ab 150 ms; 17 ab `sichern_verzug_ms` 100.
- **IV2, Ablehnung.** Liniennetz und Takt versetzt das Element um ±3 dp; 17: kein Tipp-Echo, Grund als Satz (wie P2).
- **IV3, Ansichten.** Investitionen und Netzstile führt UI-2 und UI-3 als eigene Ansichten; 17: Bestätigungsstreifen im Sheet, Linie anlegen als Zustand des Blatts.
- **IV4, Verweise.** Investitionen und Netzstile: „öffnen UI-2/UI-3 vorbelegt“; 17 Regel 8: Blatt als Ebene 2 mit passendem Eintrag und offenem Streifen, „Investieren ›“ bei mehreren Verweisen.
- **IV5, Kasse reicht nicht.** Investitionen und Netzstile: „Kasse reicht nicht“; Wirtschaft und Abrechnung: „fehlen [Betrag]“; 17: „Die Kasse reicht dafür nicht.“. Entschieden: der gedimmte Eintrag trägt „fehlen N“ in der Unterzeile; lehnt der Kern trotzdem ab, steht „Die Kasse reicht dafür nicht.“.
- **IV7, Prognose.** Prognose kennt „Nach dem Schiffskauf“ nicht als Herkunft eines Kandidaten; 17 Regel 14 schon. Prognose zieht nach.
- **IV9, Herkunft.** Investitionen und Netzstile nennt „Kasse“; 17: Kontor und Bogen (wie KO5).

**Entschieden in den Blöcken 2 bis 4 (Nutzer, 2026-12-08):** H A Hafen im Streifen, T A Takt als eigener Schritt, NS A Linienliste und ein Feld, Netzstil als Wort im Kopf; IZ1 A zurück zur Liste (damit IV8), IZ2 A Sheet bleibt mit Kerbe, IZ3 A Eintrag „Neue Linie“. Daraus folgen die Nachzüge IV10 bis IV14.

**Noch offen:** IV6, Darstellung des neuen Schiffs auf der Karte (Investitionen und Netzstile: Knochenweiß am Heimathafen; Schiffe und Reisen: Umriss); gehört der Karte (IV-OQ-3).

- **IV10, Hafenwahl mit einem Hafen.** 17 Regel 19 kennt die Hafenwahl nur für Linie anlegen (2 bis 4 Häfen) und Region (nur zeigen). H A braucht einen dritten Modus „ein Hafen“ für Schiff und Kai. Nachzug in 17.
- **IV11, Hafen beim Schiffskauf.** Kein GDD nennt, wo der Spieler den Hafen des neuen Schiffs wählt (Investitionen und Netzstile: „am Heimathafen“). Diese Spec: wählbar sind erschlossene Häfen. Nachzug in Investitionen und Netzstile.
- **IV12, Kai-Anzahl.** Kaikauf ist immer +1; ein Hafen mit 4 Kais ist nicht wählbar. Nachzug in Investitionen und Netzstile, falls dort eine Zielzahl gemeint war.
- **IV13, fünfter Hafen.** 17 Regel 19 sagt nicht, was ein Treffer auf einen fünften wählbaren Hafen tut. Diese Spec: Auswahl unverändert, Satz `haefen_zahl` von Liniennetz und Takt. Nachzug in 17.
- **IV14, Hafen-Eintrag (2026-12-08).** H A stellte „Hafen: X · ändern ›“ zuerst als Lesezeile in den Kopf; 17 Regel 1 erlaubt über `daumen_oben` nur Hinweisband, Griff, „‹ Zurück“ und Reiter. Entschieden: Eintrag 48 dp direkt unter `daumen_oben` über dem Streifen (`liste_min` wie „Hafen ansehen“). Regel 1 bleibt; 17 nennt den Eintrag in Regel 7 nach.
