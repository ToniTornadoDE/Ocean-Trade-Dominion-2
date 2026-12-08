# UX Spec: Spielstand

> **Status**: Ready for Review
> **Author**: Nutzer + Claude (`/ux-design`, `ux-designer`-Linse; Lean-Modus)
> **Last Updated**: 2026-12-08 (Stufe und Schalter „Darstellung“ aus `design/accessibility-requirements.md`)
> **Journey Phase(s)**: jeder Besuch (Bänder), Umzug vom Browser in die App, Gerätewechsel, Neuanfang (keine Journey-Map; siehe `hauptbildschirm.md`, HB-OQ-1)
> **Platform Target**: wie `design/ux/hauptbildschirm.md`: Web-Export für iPhone Safari, nur Hochformat, nur Touch mit einem Finger
> **Template**: UX Spec
> **Quellen**: `design/gdd/spielstand.md` (S), `design/gdd/entscheidungs-oberflaeche.md` (17), `design/gdd/einstieg.md`, `design/gdd/reederei-identitaet.md`, `design/gdd/zeitraffer-rueckkehr-logbuch.md`, `docs/architecture/adr-0002-spielstand-und-speicher-port.md`, `design/art/art-bible.md`
> **Mockups**: `design/ux/mockups/spielstand-*.png`
> **Baut auf**: `design/ux/hauptbildschirm.md` (Hinweisband, Vorrang W1), `design/ux/panels.md` (Bestätigungsstreifen, Z3), `design/ux/kontor.md` (Eintrag „Spielstand“), `design/ux/investieren.md` (Eintrag über dem Streifen, IV14)

Diese Spec deckt das Menü Spielstand und seine Abläufe ab: Stand, Export, Import (Datei und Text), Ersetzen, Umzug in die App, Messung teilen und Neue Welt (17 Tabelle der Oberflächen, Regeln 7, 13, 21; S, UI Requirements). Die Hinweisbänder selbst (Form, Vorrang) legt `hauptbildschirm.md` fest; hier steht, wohin sie führen. Ladebildschirm, Meldebildschirm, Uhr-Rückfrage, Installationsanleitung und Gründungsblatt gehören Einstieg und Reederei-Identität; diese Spec nutzt sie und legt nur die Wege dorthin fest. Inhalte und Wortlaute gehören den Fachsystemen; S nennt seine Texte ausdrücklich vorläufig.

---

## Purpose & Player Need

**Menü Spielstand.** Der Spieler will wissen: *Ist mein Spiel sicher, und wie nehme ich es mit?* Der Kopf zeigt, wann zuletzt gesichert wurde, wie lange die Welt läuft und wo sie liegt (App oder Browser). Darunter liegen die Wege: Exportieren, Importieren, In die App umziehen (nur im Browser), Messung teilen (nur bei aktiver Messung), Neue Welt (SP2).

**Export.** Der Spieler sichert seinen Stand als Datei oder als Text, um ihn in die App, auf ein anderes Gerät oder in ein Backup zu bringen. Export geht immer, auch wenn Speichern oder Laden gescheitert ist (S Regel 15).

**Import.** Der Spieler holt einen Stand herein. Bevor etwas ersetzt wird, sieht er beide Stände nebeneinander und kann den alten zuerst exportieren (S Regeln 16, 17).

**Neue Welt.** Der Spieler fängt neu an. Die alte Welt ist danach nicht zurückzuholen; darum gründet er erst die neue Reederei und bestätigt dann, mit dem Angebot, die alte vorher zu exportieren (SP3).

Ohne diese Oberflächen verlöre ein Spieler im Browser seinen Stand, sobald Safari den Speicher löscht, und könnte nie das Gerät wechseln.

---

## Player Context on Arrival

- **Aus dem Band („Probe im Browser“, „Nicht gesichert“, „Speicher voll“, „Speichern nicht möglich“):** beunruhigt oder neugierig; er will wissen, was das Band bedeutet und was er tun soll. Das Menü nennt den Grund im Kopf.
- **Aus dem Kontor:** ruhig und gezielt; meist für einen Export vor dem Gerätewechsel oder für einen Neuanfang.
- **Beim Umzug:** der Spieler hat im Browser gespielt und will in die App. Er braucht zwei Dinge in der richtigen Reihenfolge: erst exportieren, dann installieren, dann in der App importieren.
- **Stimmung:** vorsichtig. Hier gehen Stände verloren oder werden gerettet; nichts darf überraschen, nichts drängt (Säule 4).

*Annahme:* keine Journey-Map (`hauptbildschirm.md`, HB-OQ-1).

---

## Navigation Position

- Hinweisband → **Menü Spielstand (Ebene 1)**, für jedes Band (SP1, 17 Regel 21).
- Kontor → Eintrag „Spielstand“ → **Menü Spielstand (Ebene 2)**.
- Im Menü: **Exportieren**, **Importieren** (mit Vergleich und Bestätigungsstreifen „Ersetzen“), **In die App umziehen** (öffnet die Installationsanleitung von Einstieg), **Messung teilen** (Sheet von Test-Messung), **Neue Welt** (öffnet das Gründungsblatt von Reederei-Identität, danach Bestätigungsstreifen; SP3). Jeder davon ersetzt die Ebene, auf der das Menü steht, oder rückt nach 17 Regel 5 nach.
- Gründungsblatt bei leerem Speicher → Link „Spielstand importieren“ → Import (Einstieg).

Mockup: `design/ux/mockups/spielstand-block1.png`.

---

## Entry & Exit Points

**Eingänge**

| Von | Auslöser | Öffnet | Hinweis |
| ---- | ---- | ---- | ---- |
| Hauptbildschirm | Tipp auf ein Hinweisband | Menü Spielstand, Ebene 1 | jedes Band (SP1); Kopf nennt den Grund; im Zustand Einstieg wirkt der Tipp nicht (17) |
| Kontor | Eintrag „Spielstand“ | Menü Spielstand, Ebene 2 | `kontor.md` |
| Gründungsblatt (leerer Speicher) | „Spielstand importieren“ | Import | Einstieg; Abbrechen führt zurück aufs Blatt |
| Sperre über der Karte („Woanders geöffnet“, „Sichern hängt“) | „Exportieren“ | Export | S; die Sperre bleibt darunter |
| Meldebildschirm beim Laden | „Exportieren“ bzw. Rohexport | Export | Einstieg; S Regel 15 |
| Ebene 2 darüber | „‹ Zurück“ | – | – |

**Ausgänge**

| Von | Nach | Auslöser | Hinweis |
| ---- | ---- | ---- | ---- |
| Menü | Export, Import, Anleitung, Messung teilen, Gründungsblatt | Tipp auf einen Eintrag | nichts geschrieben |
| Export | bleibt | „Datei sichern / teilen“, „Als Text kopieren“ | Download bzw. Kopie nur aus dem Tipp (ADR-0002); im Browser danach Band „Exportiert, weiter in der App“ |
| Import | Vergleich | Datei gewählt oder Text eingefügt, Prüfung bestanden | nichts geschrieben |
| Vergleich | Neuladen | „Ersetzen“ im Bestätigungsstreifen | **schreibt beide Plätze und das Journal, dann Neuladen**; unumkehrbar |
| Gründungsblatt (Neue Welt) | Neuladen bzw. neue Welt | „Reederei gründen“, dann Bestätigung im Streifen | **beansprucht eine neue Generation**; unumkehrbar (SP3) |
| alle | Hauptbildschirm | Griff ziehen, Kartentreffer, Systemgeste in Ebene 1 | nichts geschrieben |

Unumkehrbar sind nur „Ersetzen“ beim Import und die Bestätigung von Neue Welt. Beide laufen über den Bestätigungsstreifen mit dem Export-Angebot davor (17 Regel 7, S Regel 1).

---

## Layout Specification

Mockup: `design/ux/mockups/spielstand-block2.png`. Menü, Export, Import, Vergleich und Neue Welt sind Sheets nach 17 (Formeln `sheet_oben`, `daumen_oben`); „Text einfügen“ ist das einzige Sheet mit Tastatur (17 Regel 13). Es gelten aus `panels.md` der Bestätigungsstreifen (Z3), aus `investieren.md` der Eintrag direkt über dem Streifen (IV14), aus `kontor.md` die Kerbe nach Erfolg (KO2). Entschieden vom Nutzer am 2026-12-08: Export als zwei Einträge (SL1 A), Textfeld über der Tastatur (SL2 A), Export-Eintrag über dem Streifen (SL3 A), „Abbrechen“ links in der Knopfzeile des Gründungsblatts (SL4 A).

### ASCII Wireframe

**Menü Spielstand (Referenz 390 × 844, aus dem Band)**

```
│ ⓘ Speicher voll · Exportieren ›│ Hinweisband (hauptbildschirm.md)
│ Karte                        │
├──────────── ═ ───────────────┤ sheet_oben
│ Spielstand                   │ Titel 44 („‹ Zurück“ nur als Ebene 2)
│ Speicher voll. Neues wird …  │ Grund des Bands (SP1), nur aus dem Band
│ Gesichert 06:12 · 3 Tage 4 h │ Stand: letzte Sicherung, Spielzeit, Ort
╞══════════════════════════════╡ daumen_oben 555,7
│ Exportieren                › │ Einträge 48
│ Importieren                › │
│ In die App umziehen        › │ nur im Browser
│ Messung teilen             › │ nur bei messung_aktiv
│ Neue Welt                  › │
└──────────────────────────────┘
```

**Exportieren (SL1 A)**

```
│ ‹ Zurück  Exportieren        │
│ Stand 06:12 · 3 Tage 4 h     │
│ linienwerk-2026-12-08.lws    │
╞══════════════════════════════╡ daumen_oben
│ Datei sichern / teilen     › │ Tipp: Download bzw. Teilen-Menü
│ Als Text kopieren          › │ Tipp: Kopie, Unterzeile Zeichenzahl
└──────────────────────────────┘
```

**Text einfügen (SL2 A)**

```
│ ‹ Zurück  Text einfügen      │ Sheet bis zur Oberkante der Tastatur
│ Füge den kopierten Text ein. │
│ ╭──────────────────────────╮ │ Textfeld 96, Monospace, 1 336 Zeichen
│ ╰──────────────────────────╯ │
│ [Abbrechen]   [  Prüfen  ]   │ Knopfzeile 64, direkt über der Tastatur
├──────────────────────────────┤
│ Tastatur (System)            │
└──────────────────────────────┘
```

**Vergleich vor dem Ersetzen (SL3 A)**

```
│ ‹ Zurück  Importieren        │
│ Diese Welt · 3 Tage 4 h · …  │ Vergleich als Lesezeilen im Kopf
│ Import · 1 Tag 2 h · … älter │ „älter“ ausdrücklich (S)
╞══════════════════════════════╡ daumen_oben
│ Diese Welt zuerst exportieren›│ Eintrag 48 (liste_min, wie IV14)
│ Diese Welt ersetzen?         │ Streifen (Z3)
│ Danach lädt das Spiel neu.   │
│ [Abbrechen]  [ Ersetzen ]    │ Ausführen als Umriss, kein Zinnober
└──────────────────────────────┘
```

**Neue Welt (SP3, SL4 A):** Gründungsblatt von Reederei-Identität mit Knopfzeile „Abbrechen“ links, „Reederei gründen“ rechts; danach Streifen wie beim Vergleich: Kopf „Neue Welt“ mit Name, Farbe, Hafen der neuen Reederei, Eintrag „Diese Welt zuerst exportieren“, Streifen „Diese Welt ersetzen?“, Knopfzeile „Abbrechen“ / „Neue Welt“ (Umriss).

### Layout Zones

| Oberfläche | `bedien_h` | `liste_min` | `daumen_oben` REF / SE / 320 | Herleitung |
| ---- | ---- | ---- | ---- | ---- |
| Menü, Export, Import | 0 | 0 | 555,7 / 451,3 / 385,3 | Drittel; keine Felder (17 Formel `daumen_oben`, KO13) |
| Vergleich, Neue Welt (Streifen) | 64 | 48 | 555,7 / 451,3 / 385,3 | 64 + 48 = 112 < Drittel |
| Gründungsblatt | nach Reederei-Identität, Knopfzeile 64 | – | – | Felder und Ablauf gehören Identität; nur die Knopfzeile liegt hier fest |
| Text einfügen | 96 + 64 = 160 über der Tastatur | 0 | Oberkante der Tastatur − 160 | Tastatur ersetzt den Daumenbereich; Höhe meldet das System |

- **Menü.** Kopf: Titel 44, aus dem Band zuerst der Grund des Bands (SP1), dann der Stand (letzte bestätigte Sicherung, Spielzeit, „App“ oder „Browser“). Bei „Nicht gesichert“ steht statt der Zeit „Nicht gesichert“ (S). Einträge 48 dp in der Reihenfolge Exportieren, Importieren, In die App umziehen, Messung teilen, Neue Welt; im Browser mit Messung 5 Einträge, sichtbar 4,96 (REF), 4,16 (SE), 3,47 (320); der Rest scrollt.
- **Export (SL1 A).** Kopf: Stand und Dateiname `linienwerk-JJJJ-MM-TT.lws` (S). Zwei Einträge; ein Tipp löst Download oder Kopie direkt aus, weil Safari das nur aus einer Geste erlaubt (ADR-0002). Ohne gültigen Platz steht ein Eintrag „Rohexport“ (S Regel 15).
- **Import.** Kopf: „Ein Stand ersetzt diese Welt erst nach Bestätigung.“ Zwei Einträge: „Datei wählen“ (Dateiauswahl von iOS), „Text einfügen“.
- **Text einfügen (SL2 A).** Eigenes Sheet; seine Unterkante folgt der Oberkante der Tastatur. Textfeld 96 dp, Monospace 13 dp, darunter die Knopfzeile „Abbrechen“ / „Prüfen“. Einfügen über das System (Langdruck, „Einsetzen“). Auf 320 × 568 bleibt über dem Feld mindestens der Titel sichtbar; die Lesezeile scrollt.
- **Vergleich (SL3 A).** Beide Stände als Lesezeilen im Kopf: Spielzeit und Sicherungsdatum, der ältere mit „älter“. Unter `daumen_oben` der Eintrag „Diese Welt zuerst exportieren“ (öffnet Export, kehrt zum Vergleich zurück), darunter der Streifen und die Knopfzeile.
- **Gründungsblatt (SL4 A).** „Abbrechen“ links in der Knopfzeile unter `daumen_oben` statt oben rechts.

### Component Inventory

| Element | Oberfläche | Form | Quelle |
| ---- | ---- | ---- | ---- |
| Grund-Zeile | Menü aus dem Band | erste Lesezeile, Satz des Bands | SP1 |
| Stand-Zeile | Menü, Export | Lesezeile: Zeit der letzten bestätigten Sicherung, Spielzeit, Ort | S UI Requirements |
| Menü-Eintrag | Menü | 48 dp, Name, Unterzeile, › | 17 Regel 8 |
| Export-Eintrag | Export | 48 dp; nach Erfolg Kerbe und „Gesichert als Datei“ bzw. „Kopiert“ in der Unterzeile | SL1 A, KO2 |
| Import-Eintrag | Import | 48 dp, „Datei wählen“, „Text einfügen“ | S |
| Textfeld | Text einfügen | 96 dp, Umriss 1,5 dp Knochenweiß, Monospace 13 dp, Zeichenzahl als Lesezeile | SL2 A, 17 Regel 13 |
| „Prüfen“ | Text einfügen | Primärknopf rechts; ohne Text gesperrt | S Regel 16 |
| Vergleichszeilen | Vergleich | zwei Lesezeilen, Name fett, „älter“ als Wort | S Regel 17 |
| „Diese Welt zuerst exportieren“ | Vergleich, Neue Welt | Eintrag 48 dp über dem Streifen | SL3 A, IV14 |
| Bestätigungsstreifen | Vergleich, Neue Welt | Titel 17 fett, Text 13; Knopfzeile „Abbrechen“ links, „Ersetzen“ bzw. „Neue Welt“ rechts als Umriss mit Icon, kein Zinnober | 17 Regel 7 |
| „Abbrechen“ | Gründungsblatt (Neue Welt) | Sekundärknopf links in der Knopfzeile | SL4 A |

### Information Hierarchy

1. **Menü:** warum ich hier bin (Grund des Bands), ob mein Stand sicher ist (Stand), dann die Wege.
2. **Export:** welcher Stand, welcher Dateiname, dann wie.
3. **Vergleich:** welcher Stand ist welcher und welcher ist älter, dann der Rettungsweg (Export), dann die Bestätigung.
4. **Neue Welt:** wer die neue Reederei ist, dass die alte verloren geht, dann der Rettungsweg, dann die Bestätigung.

---

## States & Variants

Mockup: `design/ux/mockups/spielstand-block3.png` (Bilder 1 bis 5, SZ1, SZ2). Entscheidungen des Nutzers (2026-12-08): SZ1 A Grund im Kopf, SZ2 A Ersetzen und Neue Welt frei während des Aufholens. Wortlaute nach S (vorläufig).

**Menü Spielstand**

| Zustand / Variante | Auslöser | Was sich ändert |
| ---- | ---- | ---- |
| Standard, App | Kontor oder Band in der App | Kopf: Stand mit „App“; 3 Einträge (ohne Umzug), Messung nur bei `messung_aktiv` |
| Browser | `display-mode` nicht `standalone` | Stand mit „Browser“; Eintrag „In die App umziehen“ |
| Aus dem Band | Tipp auf ein Band | erste Kopfzeile: Satz des Bands (SP1) |
| 1 · Nicht gesichert | S Regel 10 | Kopf „Nicht gesichert. Neues seit 06:12 fehlt noch.“ statt der Zeit; Export-Unterzeile nennt den letzten gesicherten Stand |
| Speicher voll | Quota-Fehler | Kopf „Speicher voll. Neues wird nicht gesichert.“; „Exportieren“ bleibt oben |
| Netz holt auf | `kern_status` nicht Live | Kopfzeile „Netz holt auf“; alle Einträge bleiben frei (SZ2 A) |
| Gesperrt | „Woanders geöffnet“, „Sichern hängt“ | Menü nicht erreichbar; die Sperre über der Karte bietet „Exportieren“ und „Neu laden“ (S) |

**Export**

| Zustand / Variante | Auslöser | Was sich ändert |
| ---- | ---- | ---- |
| Standard | Eintrag „Exportieren“ | Stand und Dateiname im Kopf; zwei Einträge |
| 2 · Exportiert | Download oder Teilen-Menü angestoßen | Kerbe und „Gesichert als Datei“ in der Unterzeile; im Browser wechselt das Band auf „Exportiert, weiter in der App“ ohne Bewegung (S) |
| Kopiert | „Als Text kopieren“ | Kerbe und „Kopiert · 1 336 Zeichen“ |
| Export gescheitert | Download oder Kopie vom System abgelehnt | Satz als erste Kopfzeile, Einträge bleiben (Wortlaut offen, SP-OQ-2) |
| 3 · Rohexport | kein gültiger Platz | ein Eintrag „Rohexport sichern / teilen“, Kopf nennt den Grund (S Regel 15) |

**Import**

| Zustand / Variante | Auslöser | Was sich ändert |
| ---- | ---- | ---- |
| Standard | Eintrag „Importieren“ | Kopf „Ein Stand ersetzt diese Welt erst nach Bestätigung.“; zwei Einträge |
| Text einfügen, leer | „Text einfügen“ | Textfeld leer, „Prüfen“ gesperrt |
| Text eingefügt | Einsetzen | Zeichenzahl als Lesezeile, „Prüfen“ frei |
| Fehler (SZ1 A) | Prüfung scheitert | Grund als erste Kopfzeile des Import-Sheets: „Datei beschädigt.“ bzw. „Bitte aktualisieren.“; Einträge bleiben; nichts geändert |
| Schon geladen (SZ1 A) | bytegleich | Kopf „Schon geladen. Dieser Stand ist schon da.“; 0 Schreibvorgänge (S AC-30) |
| Leerer Speicher | Import aus dem Gründungsblatt | kein Vergleich, kein Streifen; nach bestandener Prüfung lädt der Stand direkt (S AC-29) |
| Vergleich | Prüfung bestanden, Speicher nicht leer | Vergleichszeilen im Kopf, älterer Stand mit „älter“; Eintrag „Diese Welt zuerst exportieren“, Streifen |
| 4 · Ersetzen läuft | „Ersetzen“ | Knopf „Wird ersetzt …“, „Abbrechen“ 40 %; alle Tipps verfallen; wartet auf einen offenen Journal-Eintrag; danach Neuladen (S AC-31) |
| Netz holt auf (SZ2 A) | Kern nicht Live | Kopfzeile „Netz holt auf“; „Ersetzen“ bleibt frei |

**Neue Welt**

| Zustand / Variante | Auslöser | Was sich ändert |
| ---- | ---- | ---- |
| Gründungsblatt | Eintrag „Neue Welt“ | Blatt von Reederei-Identität; Kopf „Die alte Welt läuft weiter, bis du bestätigst.“; Knopfzeile „Abbrechen“ / „Reederei gründen“ (SL4 A) |
| Bestätigung | „Reederei gründen“ | Streifen mit Name, Farbe, Hafen im Kopf, Eintrag „Diese Welt zuerst exportieren“, „Abbrechen“ / „Neue Welt“ (Umriss) |
| Abgelehnt im Streifen | „Abbrechen“ | zurück aufs Blatt, Eingaben bleiben (Identität) |
| Abgebrochen auf dem Blatt | „Abbrechen“ | alte Welt wie vorher; Menü |
| Wird angelegt | „Neue Welt“ | Knopf „Wird angelegt …“; kein Abbrechen mehr (Identität) |
| 5 · Speichern nicht möglich | Schreibfehler | Sheet „Speichern nicht möglich“ mit Satz und „Verstanden“ (SP4); danach Band; bis zum Neuladen öffnet nichts das Gründungsblatt (S) |

---

## Interaction Map

Eingabe: nur Touch, ein Finger; einzige Tastatur in „Text einfügen“ (17 Regel 13).

| Element | Geste | Sofortige Rückmeldung | Ergebnis |
| ---- | ---- | ---- | ---- |
| Hinweisband | Tipp | Druckzustand (hauptbildschirm.md) | Menü Spielstand, Ebene 1 (SP1); im Zustand Einstieg wirkungslos |
| Menü-Eintrag | Tipp | Druckzustand | Export, Import, Anleitung, Messung teilen oder Gründungsblatt |
| „Datei sichern / teilen“ | Tipp | Druckzustand | Download bzw. Teilen-Menü von iOS, im selben Tipp (ADR-0002) |
| „Als Text kopieren“ | Tipp | Druckzustand | Text in die Zwischenablage |
| „Datei wählen“ | Tipp | Druckzustand | Dateiauswahl von iOS; nach Wahl Prüfung |
| „Text einfügen“ | Tipp | Druckzustand | Sheet „Text einfügen“, Tastatur öffnet |
| Textfeld | Tipp, Langdruck | Cursor, Menü des Systems | Text eingeben oder einsetzen |
| „Prüfen“ | Tipp | Druckzustand | Prüfung; Ergebnis Vergleich, direkter Import oder Grund im Kopf |
| „Diese Welt zuerst exportieren“ | Tipp | Druckzustand | Export; „‹ Zurück“ führt zum Vergleich bzw. Streifen |
| „Ersetzen“ | Tipp | Druckzustand bis zum Neuladen | schreibt beide Plätze und das Journal, lädt neu |
| „Reederei gründen“ | Tipp | Druckzustand | Streifen Neue Welt |
| „Neue Welt“ (Streifen) | Tipp | Druckzustand | beansprucht die Generation, legt die Welt an |
| „Abbrechen“ | Tipp | Druckzustand | Streifen zu bzw. Blatt zu; nichts geschrieben |
| „Verstanden“ | Tipp | Druckzustand | Sheet zu, Band „Speichern nicht möglich“ |
| Kopf, Liste | Wischen senkrecht | scrollt | nur Ansicht |
| „‹ Zurück“, Griff, Karte, Systemgeste | wie `brennpunkt.md` | | nichts geschrieben; während „Wird ersetzt …“ und „Wird angelegt …“ wirkungslos |

- Kein Langdruck außer im Textfeld.

---

## Data Requirements

| Daten | Quelle | Lesen/Schreiben | Hinweis |
| ---- | ---- | ---- | ---- |
| Zeit der letzten bestätigten Sicherung, Spielzeit | Spielstand | lesen | Kopf, Vergleich |
| Ort (App oder Browser) | Spielstand (`display-mode`) | lesen | Kopf, Eintrag „In die App umziehen“ |
| Zustand des Speichers (Bereit, Schreibt, Nicht gesichert, Speicher voll, Gesperrt) | Spielstand | lesen | Kopf, Bänder |
| `messung_aktiv` | Test-Messung | lesen | Eintrag „Messung teilen“ |
| Exportblock, Dateiname, Textlänge | Spielstand (Regel 15) | lesen | aus den zuletzt bestätigten Bytes |
| Prüfergebnis und Vergleichsdaten des Imports | Spielstand (Regeln 16, 17) | lesen | Kennung, Version, Prüfsumme; Spielzeit, Datum |
| Zustand des Kerns | `LesesichtPort.kern_status()` | lesen | Hinweis „Netz holt auf“ |
| Text im Textfeld, gewählte Datei | 17 | eigener Zustand | nur im offenen Sheet |
| Ersetzen | Spielstand | **schreiben** (beide Plätze, Journal, Neuladen) | kein Spielkommando |
| Neue Welt | Spielstand, Reederei-Identität | **schreiben** (neue Generation) | kein Spielkommando |

---

## Events Fired

| Aktion des Spielers | Signal | Daten |
| ---- | ---- | ---- |
| „Datei sichern / teilen“ | Export an Spielstand, `download_buffer` aus dem Tipp | Block, Dateiname |
| „Als Text kopieren“ | Export als Text | Base64 |
| „Prüfen“, Datei gewählt | Import prüfen | Bytes |
| „Ersetzen“ | Import ersetzen | geprüfter Block |
| „In die App umziehen“ | Ruf an Einstieg | Installationsanleitung |
| „Messung teilen“ | Ruf an Test-Messung | Sheet „Messung teilen“ |
| „Neue Welt“ | Ruf an Reederei-Identität, dann Spielstand | Gründungsdaten |

Keine Analytik im MVP, kein Ton.

---

## Transitions & Animations

| Übergang | Dauer und Kurve | Reduzierte Bewegung |
| ---- | ---- | ---- |
| Menü öffnet (Ebene 1 oder 2) | 200 ms von unten wie `brennpunkt.md` | sofort |
| Export, Import, Vergleich als Ebene 2 | 200 ms | sofort |
| Bestätigungsstreifen auf und zu | 150 ms (17 Visual/Audio) | sofort |
| „Text einfügen“ folgt der Tastatur | mit der Bewegung der Tastatur des Systems | wie das System |
| Band wechselt den Text | ohne Bewegung (S, `hauptbildschirm.md`) | – |
| Kerbe nach Export | ohne Übergang | – |
| Neuladen nach Ersetzen oder Neue Welt | Ladebildschirm von Einstieg | – |

Kein Federn, kein Pulsieren, kein Tipp-Echo (17 Game Feel); Hinweise bewegen sich nie (S).

---

## Input Method Completeness Checklist

Mockup: `design/ux/mockups/spielstand-block4.png`. Unterstützt ist nur Touch, wie `hauptbildschirm.md`.

**Touch**

- [x] Jedes bedienbare Element liegt unter `daumen_oben`: Menü-, Export- und Import-Einträge, „Diese Welt zuerst exportieren“, Knöpfe des Streifens und der Knopfzeilen, „Abbrechen“ im Gründungsblatt (SL4 A). Darüber liegen nur Lesezeilen, Griff, „‹ Zurück“ und das Hinweisband (17 Regel 1).
- [x] In „Text einfügen“ liegen Textfeld und Knopfzeile direkt über der Tastatur (SL2 A, SP5).
- [x] Jedes Ziel misst mindestens 44 × 44 dp: Einträge 48, Knöpfe 48, Band 32 mit Trefferfläche 44, Textfeld 90 bis 96.
- [x] Unumkehrbares braucht mindestens zwei Tipps: „Ersetzen“ nach Eintrag, Prüfung und Streifen; Neue Welt nach Blatt und Streifen.
- [x] Download und Kopie laufen im Tipp des Spielers (ADR-0002).
- [x] Tastatur nur in „Text einfügen“ (17 Regel 13, AC-18).
- [x] Schließen auf drei Wegen: Griff, Karte, Systemgeste; keiner schreibt. Während „Wird ersetzt …“ und „Wird angelegt …“ wirken sie nicht.
- [ ] Systemgeste Zurück: Technik im Web-Export offen (17 OQ-2, HB-OQ-5).

---

## Accessibility

Grundlage: Stufe Standard, Touch-Zuschnitt (`design/accessibility-requirements.md`, BF1; HB-OQ-2 erledigt). Farben wie `brennpunkt.md`; neu ist nur das Textfeld (Knochenweiß auf Petrol-Hoch, 7,51:1).

| Punkt | Umsetzung hier | Prüfung |
| ---- | ---- | ---- |
| Trefferflächen | mindestens 44 × 44 dp (Checkliste) | Mockup Block 4 |
| Text | Knochenweiß 7,51:1, Knochen-Zwei 5,25:1 auf Petrol-Hoch; Textfeld Monospace 12 bis 13 dp | wie `brennpunkt.md` |
| Inaktive Elemente | „Prüfen“ ohne Text, „Abbrechen“ während des Ersetzens 40 %, von WCAG 1.4.3 ausgenommen | – |
| Zustand nie nur über Farbe | Band mit Icon und Wort; „älter“ als Wort; Kerbe und Wort nach Export; „Ersetzen“ und „Neue Welt“ als Umriss mit Icon, kein Zinnober | Graustufen, Mockup Block 4 |
| Unumkehrbares | Export-Angebot vor jeder Bestätigung; der Satz nennt, dass nichts zurückzuholen ist | S Regel 1 |
| Reduzierte Bewegung | alle Übergänge springen | Schalter Kontor → „Darstellung“: System (Vorgabe, folgt der Systemeinstellung) / An / Aus (BF3 B) |
| Kein Zeitdruck | keine Zeitgrenze; das Band wartet | – |
| Screenreader | im MVP nicht vorgesehen (HB-OQ-9) | – |

---

## Localization Considerations

- **Quelltext Deutsch.** Texte gehören S (Menü, Export, Import, Meldungen, Bänder; ausdrücklich vorläufig), Reederei-Identität (Gründungsblatt, Neue Welt) und Einstieg (Anleitung). Neu und ohne Besitzer: Grund-Zeile des Menüs, „Gesichert als Datei“, „Kopiert“, „Diese Welt zuerst exportieren“, „Wird ersetzt …“, „Wird angelegt …“ (SP-OQ-2).
- **Schreibweise.** S schreibt „Schon geladen“ und „schon geladen“, „Nicht gesichert“ und „nicht gesichert“; diese Spec nutzt die Großschreibung am Satzanfang (SP-OQ-3).
- **Datum und Zeit** nach Gebietsschema; im Vergleich auf 320 × 568 ohne Jahr. Dateiname `linienwerk-JJJJ-MM-TT.lws` bleibt in jeder Sprache gleich (S).
- **Zahlen.** „1 Tag“, „3 Tage“, „1 336 Zeichen“ brauchen Einzahl, Mehrzahl und Tausendertrennung.
- **Band** einzeilig, gekürzt mit „…“ (`hauptbildschirm.md`); der volle Satz steht im Kopf des Menüs.

---

## Acceptance Criteria

Fixtures wie in 17 (`EO_REF`, `EO_SE`, `EO_KLEIN`, `FAKE_LS`, `FAKE_KERN`). Für den Speicher ein `FAKE_SPEICHER` nach ADR-0002. UI-Prüfungen mit Playwright im Web-Build; Belege nach `production/qa/evidence/`.

- [ ] **SP-1 (Band)** Im Browser-Tab steht „Probe im Browser“; ein Tipp öffnet das Menü als Ebene 1 mit Grund-Zeile im Kopf. Dasselbe gilt für „Nicht gesichert“ und „Speicher voll“ (SP1). Im Zustand Einstieg wirkt der Tipp nicht.
- [ ] **SP-2 (Menü)** Im Tab mit `messung_aktiv` hat das Menü 5 Einträge in der Reihenfolge Exportieren, Importieren, In die App umziehen, Messung teilen, Neue Welt; in der App ohne Messung 3. Die Liste beginnt bei `daumen_oben` 555,7 (`EO_REF`) bzw. 385,3 (`EO_KLEIN`).
- [ ] **SP-3 (Export)** „Datei sichern / teilen“ ruft `download_buffer` im selben Tipp mit `linienwerk-2026-12-08.lws`; danach Kerbe und „Gesichert als Datei“. Im Tab wechselt das Band auf „Exportiert, weiter in der App“.
- [ ] **SP-4 (Text)** „Als Text kopieren“ legt 1 336 Zeichen für einen Block von 1 000 Byte in die Zwischenablage (S AC-11).
- [ ] **SP-5 (Rohexport)** Mit zwei ungültigen Plätzen bietet Export nur „Rohexport sichern / teilen“.
- [ ] **SP-6 (Tastatur)** Nur „Text einfügen“ öffnet die Tastatur; Textfeld und Knopfzeile liegen ganz über ihr auf allen drei Fixtures. „Prüfen“ ist ohne Text gesperrt.
- [ ] **SP-7 (Fehler)** Ein abgeschnittener Text zeigt „Datei beschädigt.“ als erste Kopfzeile des Import-Sheets, die Einträge bleiben, `FAKE_SPEICHER` hat 0 Schreibvorgänge. Ein bytegleicher Block zeigt „Schon geladen.“ (SZ1 A).
- [ ] **SP-8 (Vergleich)** Mit vorhandenem Stand zeigt der Vergleich beide Stände, den älteren mit „älter“, darunter „Diese Welt zuerst exportieren“ und den Streifen mit „Abbrechen“ / „Ersetzen“ (Umriss). „Abbrechen“ schreibt nichts.
- [ ] **SP-9 (Ersetzen)** „Ersetzen“ zeigt „Wird ersetzt …“, schreibt Platz A, Platz B und eine Journal-Transaktion in dieser Reihenfolge und lädt neu (S AC-31). Mit Kern nicht Live bleibt „Ersetzen“ frei (SZ2 A).
- [ ] **SP-10 (Leer)** Aus dem Gründungsblatt bei leerem Speicher lädt ein gültiger Import ohne Vergleich (S AC-29).
- [ ] **SP-11 (Neue Welt)** „Neue Welt“ öffnet das Gründungsblatt mit „Abbrechen“ links unten (SL4 A); „Reederei gründen“ öffnet den Streifen mit Export-Eintrag; „Abbrechen“ im Streifen führt aufs Blatt mit den Eingaben zurück; ohne Bestätigung bleiben die Plätze bytegleich (S AC-14).
- [ ] **SP-12 (Farbe, Belege)** In Graustufen-Screenshots sind Band, „älter“, Kerbe und Umriss-Knöpfe unterscheidbar. Screenshots `sp-menue-tab.png`, `sp-menue-app.png`, `sp-export.png`, `sp-exportiert.png`, `sp-rohexport.png`, `sp-text.png`, `sp-fehler.png`, `sp-vergleich.png`, `sp-ersetzen.png`, `sp-neue-welt.png`, `sp-klein.png` liegen in `production/qa/evidence/`.

---

## Open Questions

| Nr. | Frage | Besitzer | Klären bis |
| ---- | ---- | ---- | ---- |
| SP-OQ-1 | Nachzüge in den GDDs aus SP1–SP5, SL1–SL4, SZ1, SZ2 (siehe unten). Diese Spec ändert keine GDD. | Nutzer, `game-designer` | vor `/create-epics` |
| SP-OQ-2 | Wortlaut und Besitzer der neuen Texte (Grund-Zeile, „Gesichert als Datei“, „Kopiert“, „Diese Welt zuerst exportieren“, „Wird ersetzt …“, „Wird angelegt …“, Export gescheitert). | `writer`, Spielstand | vor `/create-epics` |
| SP-OQ-3 | Schreibweise „Schon geladen“ / „Nicht gesichert“ in S vereinheitlichen. | Spielstand | vor `/create-epics` |
| SP-OQ-4 | 17 Regel 21 nennt 3 Bänder, S und `hauptbildschirm.md` 5; Nachzug in 17. | Entscheidungs-Oberfläche | vor `/create-epics` |
| SP-OQ-5 | „Nicht gesichert“ als Band und zugleich als Pille im Kopf von Halbblatt und Logbuch (Zeitraffer): beides oder nur das Band? | Zeitraffer, `ux-designer` | vor dem ersten UI-Spike |
| SP-OQ-6 | Höhe der Tastatur im Web-Export (`visualViewport`) und Verhalten des Sheets beim Drehen der Tastatur-Vorschläge. | `ui-programmer` | vor dem ersten UI-Spike |
| SP-OQ-7 | Muster für die Pattern-Bibliothek: Grund-Zeile aus dem Band, Textfeld über der Tastatur, Rettungs-Eintrag vor unumkehrbaren Streifen. | `ux-designer` (HB-OQ-8) | nach den sechs Specs |

**Bereits entschieden (Nutzer, 2026-12-08):**

- **SP1, Ziel eines Tipps aufs Band.** S (UI Requirements) gibt jedem Band ein Ziel: „Probe im Browser“ öffnet die Anleitung, „Speicher voll“ den Export, „Nicht gesichert“ nichts. 17 Regel 21: jedes Band öffnet das Menü Spielstand. Entschieden: 17 gilt; der Kopf des Menüs nennt den Grund des Bands. Nachzug in S.
- **SP2, Inhalt des Menüs.** 17 (Tabelle der Oberflächen) nennt Stand, Export, Import, Neue Welt; S nennt zusätzlich „Messung teilen“ und „In die App umziehen“. Entschieden: wie S; der Stand steht als Lesezeile im Kopf, nicht als Eintrag. Nachzug in 17.
- **SP3, Reihenfolge bei Neue Welt.** S (Regel 1, UI Requirements, AC-14) bietet den Export an, sobald Neue Welt gewählt ist; Reederei-Identität und Einstieg öffnen zuerst das Gründungsblatt und fragen erst danach. Entschieden: Blatt zuerst, dann Bestätigungsstreifen mit „Erst exportieren“. Nachzug in S.

**Entschieden in Block 2 (2026-12-08):** SL1 A, SL2 A, SL3 A, SL4 A (Nachzug in Reederei-Identität: „Abbrechen“ links unten). Daraus:

- **SP4, Dialog oder Streifen.** S nennt Export, Import und „Speichern nicht möglich“ Dialoge; Identität den „Dialog ‚Neue Welt‘“. 17 Regel 7: Rückfragen sind Bestätigungsstreifen im Sheet, keine eigene Ebene. Diese Spec folgt 17 (Sheets und Streifen). Nachzug in S und Identität.
- **SP5, Tastatur und `daumen_oben`.** 17 regelt `daumen_oben` nicht für ein Sheet mit Tastatur. Diese Spec: Textfeld und Knopfzeile direkt über der Tastatur. Nachzug in 17 (Regel 13 oder Formel `daumen_oben`).

**Entschieden in Block 3 (2026-12-08):** SZ1 A Grund im Kopf des Import-Sheets statt Meldung mit „Schließen“ (Nachzug in S, UI Requirements); SZ2 A Ersetzen und Neue Welt bleiben frei, solange das Netz aufholt, weil sie kein Spielkommando senden (Nachzug in 17 Regel 12).

**Noch offen:** siehe SP-OQ-2 bis SP-OQ-7 in der Tabelle oben.
