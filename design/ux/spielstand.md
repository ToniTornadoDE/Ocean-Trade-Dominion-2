# UX Spec: Spielstand

> **Status**: Approved (UX-Review 2026-12-09, Freigabe des Nutzers)
> **Author**: Nutzer + Claude (`/ux-design`, `ux-designer`-Linse; Lean-Modus)
> **Last Updated**: 2026-12-10 (OQ-PJ-7 aus `design/player-journey.md`: Journey Phase(s) und Player Context auf die Journey-Map verwiesen und abgeglichen); zuvor 2026-12-10 (Nachzug UX-Spec `einstieg.md`, Entscheidung des Nutzers 2026-12-10 (EI-UX-OQ-14): solange keine Welt angelegt oder geladen ist, bewirkt ein Tipp auf ein Band nichts, auch in Zustand 5; ergänzt in Entry & Exit, Interaction Map, SP-1); zuvor 2026-12-09 (SP-OQ-8, SP-OQ-9, SP-OQ-11 und SP-OQ-12 geschlossen nach Entscheidungen des Nutzers 2026-12-09: gleiche Sicherungszeit ohne „älter“, Sicherungszeit 0 als „unbekannt“, Neuladen nach gescheitertem Ersetzen, Dateiname des Rohexports, keine Stand-Zeile ohne Speicher; GDD-Nachzug in S); zuvor am selben Tag (UX-Review: UR10, UR15, Tastatur, Fehlerzustände; dazu Localization, ACs, Open Questions, Mockup-Errata); zuvor 2026-12-08 (Stufe und Schalter „Darstellung“ aus `design/accessibility-requirements.md`)
> **Journey Phase(s)**: jeder Besuch (Bänder), Umzug vom Browser in die App, Gerätewechsel, Neuanfang (`design/player-journey.md`, Phasen 1 „Erster Kontakt“ bis 5 „Gewohnheit“; Critical Moment „Installationsanleitung im Safari-Tab“, Anti-Pattern „Stand geht im Tab verloren“)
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

- **Aus dem Band („Probe im Browser“, „Exportiert, weiter in der App“, „Nicht gesichert“, „Speicher voll“, „Speichern nicht möglich“):** beunruhigt oder neugierig; er will wissen, was das Band bedeutet und was er tun soll. Das Menü nennt den Grund im Kopf.
- **Aus dem Kontor:** ruhig und gezielt; meist für einen Export vor dem Gerätewechsel oder für einen Neuanfang.
- **Beim Umzug:** der Spieler hat im Browser gespielt und will in die App. Er braucht zwei Dinge in der richtigen Reihenfolge: erst exportieren, dann installieren, dann in der App importieren.
- **Stimmung:** vorsichtig. Hier gehen Stände verloren oder werden gerettet; nichts darf überraschen, nichts drängt (Säule 4).

*Journey:* Der Weg aus dem Tab beginnt in Phase 1 „Erster Kontakt“, mit einer Ankunft, die neugierig und vorsichtig skeptisch ist, und dem Ziel Vertrauen („Mein Stand ist sicher, wenn ich installiere.“); die Bänder begleiten danach jede Phase bis Phase 5 „Gewohnheit“ (`design/player-journey.md`, Phase 1, Critical Moments, Anti-Pattern „Stand geht im Tab verloren“).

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
| Hauptbildschirm | Tipp auf ein Hinweisband | Menü Spielstand, Ebene 1 | jedes Band (SP1); Kopf nennt den Grund; im Zustand Einstieg wirkt der Tipp nicht (17); ebenso nicht, solange keine Welt angelegt oder geladen ist, etwa über Gründungsblatt, Meldebildschirm oder Ladebildschirm in Zustand 5 (`einstieg.md`, Entscheidung des Nutzers 2026-12-10 (EI-UX-OQ-14)) |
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
| Vergleich | Neuladen | „Ersetzen“ im Bestätigungsstreifen | **beansprucht eine neue Generation, schreibt beide Plätze und das Journal, dann Neuladen** (S Regel 17); unumkehrbar |
| Gründungsblatt (Neue Welt) | Neuladen bzw. neue Welt | „Reederei gründen“, dann Bestätigung im Streifen | **beansprucht eine neue Generation**; unumkehrbar (SP3) |
| alle | Hauptbildschirm | Griff ziehen, Kartentreffer, Systemgeste in Ebene 1 | nichts geschrieben |

Unumkehrbar sind nur „Ersetzen“ beim Import und die Bestätigung von Neue Welt. Beide laufen über den Bestätigungsstreifen mit dem Export-Angebot davor (17 Regel 7, S Regel 1).

---

## Layout Specification

Mockup: `design/ux/mockups/spielstand-block2.png`. Menü, Export, Import, Vergleich und Neue Welt sind Sheets nach 17 (Formeln `sheet_oben`, `daumen_oben`). Tastatur haben nach 17 Regel 13 genau zwei Sheets: „Text einfügen“ und das Gründungsblatt (Namensfeld, Reederei-Identität; Muster E7). Im Menü Spielstand ist „Text einfügen“ das einzige; das Gründungsblatt erreicht der Spieler hier über Neue Welt, sein Feld gehört Reederei-Identität. Es gelten aus `panels.md` der Bestätigungsstreifen (Z3), aus `investieren.md` der Eintrag direkt über dem Streifen (IV14), aus `kontor.md` die Kerbe nach Erfolg (KO2). Entschieden vom Nutzer am 2026-12-08: Export als zwei Einträge (SL1 A), Textfeld über der Tastatur (SL2 A), Export-Eintrag über dem Streifen (SL3 A), „Abbrechen“ links in der Knopfzeile des Gründungsblatts (SL4 A).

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
│ otd-2026-12-08.otd    │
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
│ Import · 1 Tag 2 h · … älter │ „älter“: frühere Sicherungszeit (UR10)
╞══════════════════════════════╡ daumen_oben
│ Diese Welt zuerst exportieren›│ Eintrag 48 (liste_min, wie IV14; B2)
│ Diese Welt ersetzen?         │ Streifen (Z3, B1)
│ Danach lädt das Spiel neu.   │
│ Nicht rückgängig zu machen.  │ Satz zur Unumkehrbarkeit (B1, SL3 A)
│ [Abbrechen]  [ Ersetzen ]    │ Ausführen als Umriss, kein Zinnober
└──────────────────────────────┘
```

**Neue Welt (SP3, SL4 A):** Gründungsblatt von Reederei-Identität mit Knopfzeile „Abbrechen“ links, „Reederei gründen“ rechts; danach Streifen wie beim Vergleich: Kopf „Neue Welt“ mit Name, Farbe, Hafen der neuen Reederei, Eintrag „Diese Welt zuerst exportieren“, Streifen „Diese Welt ersetzen?“ mit dem Satz zur Unumkehrbarkeit (B1), Knopfzeile „Abbrechen“ / „Neue Welt“ (Umriss).

### Layout Zones

| Oberfläche | `bedien_h` | `liste_min` | `daumen_oben` REF / SE / 320 | Herleitung |
| ---- | ---- | ---- | ---- | ---- |
| Menü, Export, Import | 0 | 0 | 555,7 / 451,3 / 385,3 | Drittel; keine Felder (17 Formel `daumen_oben`, KO13) |
| Vergleich, Neue Welt (Streifen) | 64 | 48 | 555,7 / 451,3 / 385,3 | 64 + 48 = 112 < Drittel |
| Gründungsblatt | nach Reederei-Identität, Knopfzeile 64 | – | – | Felder und Ablauf gehören Identität; nur die Knopfzeile liegt hier fest |
| Text einfügen | 96 + 64 = 160 über der Tastatur | 0 | Oberkante der Tastatur − 160 | Tastatur ersetzt den Daumenbereich; Höhe meldet das System |

- **Menü.** Kopf: Titel 44, aus dem Band zuerst der Grund des Bands (SP1), dann der Stand (letzte bestätigte Sicherung, Spielzeit, „App“ oder „Browser“). Bei „Nicht gesichert“ steht statt der Zeit „Nicht gesichert“ (S). Ohne Speicher steht keine Stand-Zeile; die Grund-Zeile genügt (Entscheidung des Nutzers 2026-12-09, SP-OQ-9). Einträge 48 dp in der Reihenfolge Exportieren, Importieren, In die App umziehen, Messung teilen, Neue Welt; im Browser mit Messung 5 Einträge, sichtbar 4,96 (REF), 4,16 (SE), 3,47 (320); der Rest scrollt.
- **Export (SL1 A).** Kopf: Stand und Dateiname `otd-JJJJ-MM-TT.otd` (S). Zwei Einträge; ein Tipp löst Download oder Kopie direkt aus, weil Safari das nur aus einer Geste erlaubt (ADR-0002). Ohne gültigen Platz steht ein Eintrag „Rohexport“; die Datei heißt `otd-roh-JJJJ-MM-TT.otd` (S Regel 15; Entscheidung des Nutzers 2026-12-09, SP-OQ-12).
- **Import.** Kopf: „Ein Stand ersetzt diese Welt erst nach Bestätigung.“ Zwei Einträge: „Datei wählen“ (Dateiauswahl von iOS), „Text einfügen“.
- **Text einfügen (SL2 A, Muster E7).** Eigenes Sheet; seine Unterkante folgt der Oberkante der Tastatur. Textfeld 96 dp, Monospace 13 dp, darunter die Knopfzeile „Abbrechen“ / „Prüfen“. Einfügen über das System (Langdruck, „Einsetzen“). Auf 320 × 568 bleibt über dem Feld mindestens der Titel sichtbar; die Lesezeile scrollt.
- **Vergleich (SL3 A).** Beide Stände als Lesezeilen im Kopf (L1): Spielzeit und Sicherungszeit (als Datum und Uhrzeit angezeigt). Spielzeit heißt überall in dieser Spec die Dauer seit der Gründung der Welt; ohne bekannte Gründungszeit steht „unbekannt“ (S Regel 4; Entscheidung des Nutzers 2026-12-22). „älter“ trägt der Stand mit der früheren Sicherungszeit; die Sicherungszeit ist ein Feld im Platzkopf (Unix-Sekunden nach Geräteuhr; Entscheidung des Nutzers UR10, 2026-12-09; GDD-Nachzug SP-OQ-8). Die Spielzeit entscheidet nicht. Bei gleicher Sicherungszeit trägt kein Stand „älter“; eine Sicherungszeit 0 (Platz aus älterer Formatversion ohne das Feld) steht als „unbekannt“ (S Regeln 4 und 16; Entscheidung des Nutzers 2026-12-09, SP-OQ-8). Unter `daumen_oben` der Rettungs-Eintrag „Diese Welt zuerst exportieren“ (B2; öffnet Export, kehrt zum Vergleich zurück), darunter der Streifen (B1) mit dem Satz „Nicht rückgängig zu machen.“ und die Knopfzeile (E6).
- **Gründungsblatt (SL4 A).** „Abbrechen“ links in der Knopfzeile unter `daumen_oben` statt oben rechts.

### Component Inventory

| Element | Oberfläche | Form | Quelle |
| ---- | ---- | ---- | ---- |
| Hinweisband | Hauptbildschirm | Muster R4 | `hauptbildschirm.md`, SP1 |
| Grund-Zeile | Menü aus dem Band, Import nach Fehler | Muster L1 (Grund-Zeile) | SP1, SZ1 |
| Stand-Zeile | Menü, Export | Muster L1: Zeit der letzten bestätigten Sicherung, Spielzeit, Ort | Zeit aus S UI Requirements; Spielzeit und Ort sind ein Zusatz dieser Spec (SP2); ohne Speicher entfällt sie (SP-OQ-9) |
| Menü-Eintrag | Menü | Muster E1, 48 dp | 17 Regel 8 |
| Gesperrter Eintrag | Menü ohne Speicher (UR15) | Muster L3: Name 40 %, Grund als Satz darunter | UR15 |
| Export-Eintrag | Export | Muster E1; nach Erfolg Muster B4 („Gesichert als Datei“ bzw. „Kopiert“) | SL1 A, KO2 |
| Import-Eintrag | Import | Muster E1, „Datei wählen“, „Text einfügen“ | S |
| Textfeld | Text einfügen | Muster E7, Höhe 96 dp, Monospace 13 dp | SL2 A, 17 Regel 13 |
| „Prüfen“, „Abbrechen“ | Text einfügen | Knopfzeile E6; „Prüfen“ ohne Text gesperrt (L3) | S Regel 16 |
| Vergleichszeilen | Vergleich | zwei Lesezeilen (L1), Name fett, „älter“ als Wort nach Sicherungszeit | S Regel 16, UR10 |
| „Diese Welt zuerst exportieren“ | Vergleich, Neue Welt | Muster B2 über dem Streifen | SL3 A, IV14 |
| Bestätigungsstreifen | Vergleich, Neue Welt | Muster B1 mit Satz „Nicht rückgängig zu machen.“; Ausführen als Umriss mit Icon | 17 Regel 7, SL3 A |
| Senden-Zustand | Vergleich, Neue Welt | Muster B3 („Wird ersetzt …“, „Wird angelegt …“) | S AC-31 |
| „Abbrechen“ | Gründungsblatt (Neue Welt) | Sekundärknopf links in der Knopfzeile E6 | SL4 A |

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
| Ohne Speicher (UR15) | IndexedDB fehlt (S Edge Case „IndexedDB nicht verfügbar“; Einstieg, Zustand Ohne Speicher), Menü aus dem Band „Speichern nicht möglich“ oder aus dem Kontor | Kopf nennt den Grund als Grund-Zeile. „Exportieren“, „Importieren“ und „Neue Welt“ sind gesperrt (L3) und tragen jeweils den Grund „In diesem Fenster wird nichts gesichert.“ im Eintrag; ohne gesicherte Bytes hat der Export nach S Regel 15 keine Quelle. Der Link „Spielstand importieren“ auf dem Gründungsblatt ist ebenso gesperrt. Eine Stand-Zeile gibt es nicht; die Grund-Zeile genügt. Entscheidung des Nutzers UR15, 2026-12-09 (ersetzt UR11), und Entscheidung des Nutzers 2026-12-09 zur Stand-Zeile (SP-OQ-9); Text vorläufig, gehört S (SP-OQ-2) |

**Export**

| Zustand / Variante | Auslöser | Was sich ändert |
| ---- | ---- | ---- |
| Standard | Eintrag „Exportieren“ | Stand und Dateiname im Kopf; zwei Einträge |
| 2 · Exportiert | Download oder Teilen-Menü angestoßen | Kerbe und „Gesichert als Datei“ in der Unterzeile; im Browser wechselt das Band auf „Exportiert, weiter in der App“ ohne Bewegung (S) |
| Kopiert | „Als Text kopieren“ | Kerbe und „Kopiert · 1 336 Zeichen“ |
| Export gescheitert | Download oder Kopie vom System abgelehnt | Satz als erste Kopfzeile, Einträge bleiben (Wortlaut offen, SP-OQ-2) |
| 3 · Rohexport | kein gültiger Platz | ein Eintrag „Rohexport sichern / teilen“, Kopf nennt den Grund; Datei `otd-roh-JJJJ-MM-TT.otd` (S Regel 15; Entscheidung des Nutzers 2026-12-09, SP-OQ-12) |

**Import**

| Zustand / Variante | Auslöser | Was sich ändert |
| ---- | ---- | ---- |
| Standard | Eintrag „Importieren“ | Kopf „Ein Stand ersetzt diese Welt erst nach Bestätigung.“; zwei Einträge |
| Text einfügen, leer | „Text einfügen“ | Textfeld leer, „Prüfen“ gesperrt |
| Text eingefügt | Einsetzen | Zeichenzahl als Lesezeile, „Prüfen“ frei |
| Dateiauswahl abgebrochen | Spieler schließt die Dateiauswahl von iOS ohne Wahl | Import-Sheet wie vorher; nichts ändert sich, nichts geprüft |
| Wird geprüft | Datei gewählt oder „Prüfen“ | Import lädt den Block in eine Kopie (S Regel 16); Eintrag „Datei wählen“ bzw. Knopf „Prüfen“ im Senden-Zustand (B3), Tipps verfallen; nichts wird geschrieben. Wortlaut offen (SP-OQ-2) |
| Fehler (SZ1 A) | Prüfung scheitert | Grund als erste Kopfzeile des Import-Sheets: „Datei beschädigt.“ bzw. „Bitte aktualisieren.“; Einträge bleiben; nichts geändert |
| Schon geladen (SZ1 A) | bytegleich | Kopf „Schon geladen. Dieser Stand ist schon da.“; 0 Schreibvorgänge (S AC-30) |
| Leerer Speicher | Import aus dem Gründungsblatt | kein Vergleich, kein Streifen; nach bestandener Prüfung lädt der Stand direkt (S AC-29) |
| Vergleich | Prüfung bestanden, Speicher nicht leer | Vergleichszeilen im Kopf, Stand mit der früheren Sicherungszeit mit „älter“ (UR10); Eintrag „Diese Welt zuerst exportieren“, Streifen |
| Vergleich, gleiche Sicherungszeit | beide Stände mit derselben Sicherungszeit | Vergleichszeilen wie oben, aber kein Stand trägt „älter“ (S Regel 16; Entscheidung des Nutzers 2026-12-09, SP-OQ-8) |
| 4 · Ersetzen läuft | „Ersetzen“ | Knopf „Wird ersetzt …“ (B3), „Abbrechen“ 40 %; alle Tipps verfallen; wartet auf einen offenen Journal-Eintrag; beansprucht eine neue Generation, schreibt beide Plätze und das Journal; danach Neuladen (S Regel 17, AC-31) |
| Ersetzen scheitert | Abbruch nach dem ersten Platz oder gescheiterte Journal-Transaktion (S Edge Cases, AC-32) | Das Spiel lädt automatisch neu (Entscheidung des Nutzers 2026-12-09, SP-OQ-11; S Edge Cases, AC-32). Der importierte Stand gilt, weil er die höhere Sicherungsnummer trägt; die Einträge des Blocks fehlen. Nach dem Neuladen meldet das Spiel, dass Einträge fehlen und ein erneuter Import desselben Blocks sie nachholt; den Text liefert `writer` (SP-OQ-2) |
| Netz holt auf (SZ2 A) | Kern nicht Live | Kopfzeile „Netz holt auf“; „Ersetzen“ bleibt frei |

**Neue Welt**

| Zustand / Variante | Auslöser | Was sich ändert |
| ---- | ---- | ---- |
| Gründungsblatt | Eintrag „Neue Welt“ | Blatt von Reederei-Identität; Kopf „Die alte Welt läuft weiter, bis du bestätigst.“; Knopfzeile „Abbrechen“ / „Reederei gründen“ (SL4 A) |
| Bestätigung | „Reederei gründen“ | Streifen mit Name, Farbe, Hafen im Kopf, Eintrag „Diese Welt zuerst exportieren“, „Abbrechen“ / „Neue Welt“ (Umriss) |
| Abgelehnt im Streifen | „Abbrechen“ | zurück aufs Blatt, Eingaben bleiben (Identität) |
| Abgebrochen auf dem Blatt | „Abbrechen“ | alte Welt wie vorher; Menü |
| Wird angelegt | „Neue Welt“ | Knopf „Wird angelegt …“; kein Abbrechen mehr (Identität) |
| 5 · Speichern nicht möglich | Schreibfehler beim Anlegen der neuen Welt | Die Generation ist schon gestiegen, die Eingaben sind verworfen (Reederei-Identität, Zustand Schreiben gescheitert). Ladebildschirm ohne Welt, darüber das Sheet „Speichern nicht möglich“ mit Satz und „Verstanden“ (SP4); danach Ladebildschirm mit Hinweisband, ohne Welt; bis zum Neuladen öffnet nichts das Gründungsblatt (Einstieg Regel 4 und Zustand Ohne Speicher; S Edge Case „neue Welt angelegt“). Die alte Karte erscheint nicht mehr (Mockup-Errata) |

---

## Interaction Map

Eingabe: nur Touch, ein Finger. Tastatur im Menü Spielstand nur in „Text einfügen“; das Gründungsblatt über Neue Welt hat das Namensfeld von Reederei-Identität (17 Regel 13: zwei Sheets mit Tastatur).

| Element | Geste | Sofortige Rückmeldung | Ergebnis |
| ---- | ---- | ---- | ---- |
| Hinweisband | Tipp | Druckzustand (hauptbildschirm.md); ohne Welt keiner (`einstieg.md`, Entscheidung des Nutzers 2026-12-10 (EI-UX-OQ-14)) | Menü Spielstand, Ebene 1 (SP1); im Zustand Einstieg wirkungslos; ohne Welt wirkungslos (`einstieg.md`, Entscheidung des Nutzers 2026-12-10 (EI-UX-OQ-14)) |
| Menü-Eintrag | Tipp | Druckzustand | Export, Import, Anleitung, Messung teilen oder Gründungsblatt |
| „Datei sichern / teilen“ | Tipp | Druckzustand | Download bzw. Teilen-Menü von iOS, im selben Tipp (ADR-0002) |
| „Als Text kopieren“ | Tipp | Druckzustand | Text in die Zwischenablage |
| „Datei wählen“ | Tipp | Druckzustand | Dateiauswahl von iOS; nach Wahl Prüfung; ohne Wahl geschlossen ändert sich nichts |
| Gesperrter Eintrag (Ohne Speicher) | Tipp | keine | nichts; der Grund steht im Eintrag (L3, UR15) |
| „Text einfügen“ | Tipp | Druckzustand | Sheet „Text einfügen“, Tastatur öffnet |
| Textfeld | Tipp, Langdruck | Cursor, Menü des Systems | Text eingeben oder einsetzen |
| „Prüfen“ | Tipp | Druckzustand | Prüfung; Ergebnis Vergleich, direkter Import oder Grund im Kopf |
| „Diese Welt zuerst exportieren“ | Tipp | Druckzustand | Export; „‹ Zurück“ führt zum Vergleich bzw. Streifen |
| „Ersetzen“ | Tipp | Druckzustand bis zum Neuladen | beansprucht eine neue Generation, schreibt beide Plätze und das Journal, lädt neu (S Regel 17) |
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
| Prüfergebnis und Vergleichsdaten des Imports | Spielstand (Regeln 16, 17) | lesen | Kennung, Version, Prüfsumme; Spielzeit, Sicherungszeit aus dem Platzkopf (UR10, SP-OQ-8) |
| Speicher verfügbar | Spielstand (Edge Case „IndexedDB nicht verfügbar“) | lesen | sperrt Export, Import und Neue Welt (UR15) |
| Zustand des Kerns | `LesesichtPort.kern_status()` | lesen | Hinweis „Netz holt auf“ |
| Text im Textfeld, gewählte Datei | 17 | eigener Zustand | nur im offenen Sheet |
| Ersetzen | Spielstand | **schreiben** (neue Generation, beide Plätze, Journal, Neuladen; S Regel 17) | kein Spielkommando |
| Neue Welt | Spielstand, Reederei-Identität | **schreiben** (neue Generation) | kein Spielkommando |

---

## Events Fired

| Aktion des Spielers | Signal | Daten |
| ---- | ---- | ---- |
| „Datei sichern / teilen“ | Export an Spielstand; Teilen-Menü, sonst Download, über die Tippfläche des Plattform-Ports (ADR-0009 §13) | Block, Dateiname |
| „Als Text kopieren“ | Export als Text | Base64 |
| „Prüfen“, Datei gewählt | Import prüfen | Bytes |
| „Ersetzen“ | Import ersetzen | geprüfter Block |
| „In die App umziehen“ | Ruf an Einstieg | Installationsanleitung |
| „Messung teilen“ | Ruf an Test-Messung | Sheet „Messung teilen“ |
| „Neue Welt“ | Ruf an Reederei-Identität, dann Spielstand | Gründungsdaten |
| „Datei wählen“ | keins; öffnet die Dateiauswahl von iOS. Erst die gewählte Datei löst „Import prüfen“ aus | – |
| „Abbrechen“ (Streifen, Knopfzeile, Gründungsblatt) | keins; schließt nur, nichts wird geschrieben | – |
| „Diese Welt zuerst exportieren“ | keins; öffnet Export als Ebene 2. Erst ein Export-Eintrag sendet | – |
| „Verstanden“ | keins; schließt das Sheet, das Band zeigt Spielstand ohnehin | – |

Keine Analytik im MVP, kein Ton.

---

## Transitions & Animations

| Übergang | Dauer und Kurve | Reduzierte Bewegung |
| ---- | ---- | ---- |
| Menü öffnet (Ebene 1 oder 2) | 200 ms von unten wie `brennpunkt.md` | sofort |
| Export, Import, Vergleich als Ebene 2 | 150 ms Überblendung (17 Visual/Audio) | sofort |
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
- [x] Jedes Ziel misst mindestens 44 × 44 dp: Einträge 48, Knöpfe 48, Band 32 mit Trefferfläche 44, Textfeld 96.
- [x] Unumkehrbares braucht mindestens zwei Tipps: „Ersetzen“ nach Eintrag, Prüfung und Streifen; Neue Welt nach Blatt und Streifen.
- [x] Download und Kopie laufen im Tipp des Spielers (ADR-0002).
- [x] Tastatur im Menü Spielstand nur in „Text einfügen“; das zweite Sheet mit Tastatur ist das Gründungsblatt über Neue Welt (17 Regel 13, AC-18).
- [x] Schließen auf drei Wegen: Griff, Karte, Systemgeste; keiner schreibt. Während „Wird ersetzt …“ und „Wird angelegt …“ wirken sie nicht.
- [ ] Systemgeste Zurück: Technik im Web-Export offen (17 OQ-2, HB-OQ-5).

---

## Accessibility

Grundlage: Stufe Standard, Touch-Zuschnitt (`design/accessibility-requirements.md`, BF1; HB-OQ-2 erledigt). Farben wie `brennpunkt.md`; neu ist nur das Textfeld (Knochenweiß auf Petrol-Hoch, 7,51:1).

| Punkt | Umsetzung hier | Prüfung |
| ---- | ---- | ---- |
| Trefferflächen | mindestens 44 × 44 dp (Checkliste) | Mockup Block 4 |
| Text | Knochenweiß 7,51:1, Knochen-Zwei 5,25:1 auf Petrol-Hoch; Textfeld Monospace 13 dp | wie `brennpunkt.md` |
| Inaktive Elemente | „Prüfen“ ohne Text, „Abbrechen“ während des Ersetzens 40 %, von WCAG 1.4.3 ausgenommen | – |
| Zustand nie nur über Farbe | Band mit Icon und Wort; „älter“ als Wort; Kerbe und Wort nach Export; „Ersetzen“ und „Neue Welt“ als Umriss mit Icon, kein Zinnober | Graustufen, Mockup Block 4 |
| Unumkehrbares | Export-Angebot vor jeder Bestätigung (B2); der Streifen trägt den Satz „Nicht rückgängig zu machen.“ (B1, SL3 A, Mockup Block 2) | S Regel 1 |
| Textgröße | feste Größen; das Layout hält 130 % als Reserve (BF2 A, W2) | Build mit Schriftrollen × 1,3 auf 320 × 568 (SP-16) |
| Reduzierte Bewegung | alle Übergänge springen | Schalter Kontor → „Darstellung“: System (Vorgabe, folgt der Systemeinstellung) / An / Aus (BF3 B) |
| Kein Zeitdruck | keine Zeitgrenze; das Band wartet | – |
| Screenreader | im MVP nicht vorgesehen (HB-OQ-9) | – |

---

## Localization Considerations

- **Quelltext Deutsch.** Texte gehören S (Menü, Export, Import, Meldungen, Bänder; ausdrücklich vorläufig), Reederei-Identität (Gründungsblatt, Neue Welt) und Einstieg (Anleitung). Neu und ohne Besitzer: Grund-Zeile des Menüs, „Gesichert als Datei“, „Kopiert“, „Diese Welt zuerst exportieren“, „Wird ersetzt …“, „Wird angelegt …“, „Nicht rückgängig zu machen.“, der Ladezustand beim Prüfen (SP-OQ-2). Neu und vorläufig nach UR15: „In diesem Fenster wird nichts gesichert.“ als Grund an „Exportieren“, „Importieren“ und „Neue Welt“; der Text gehört S (SP-OQ-2, SP-OQ-9). Neu nach den Entscheidungen des Nutzers 2026-12-09: die Meldung nach gescheitertem Ersetzen (Text von `writer`, SP-OQ-11) und „unbekannt“ für die Sicherungszeit 0 (SP-OQ-8); beide gehören S (SP-OQ-2).
- **Richtzahlen auf 320 × 568** (Zeichen, deutsch; Richtwert bis zur Schriftfamilie, PB-OQ-3). Maßgeblich bleiben die dp-Maße und die Umbruchregeln; die Zahlen sagen nur, wann eine Übersetzung eng wird. Übersetzungen sind oft bis zu 40 % länger (`hauptbildschirm.md`, `brennpunkt.md`).
  - Eintrag, Name: etwa 32 Zeichen einzeilig; längster deutscher Name „Diese Welt zuerst exportieren“ (29), mit +40 % 41. Was ein zu langer Name tut, ist offen (SP-OQ-10).
  - Eintrag, Unterzeile: etwa 34 Zeichen (wie `investieren.md`); „Datei wählen oder Text einfügen“ (31) und der Grund „In diesem Fenster wird nichts gesichert.“ (40) brechen schon deutsch um oder werden zu lang (SP-OQ-10).
  - Grund-Zeile und Stand-Zeile: etwa 42 Zeichen je Zeile; sie brechen um und scrollen im Kopf (L1). „Nicht gesichert. Neues seit 06:12 fehlt noch.“ hat 45.
  - Streifentitel (17 dp fett): etwa 28 Zeichen; „Diese Welt ersetzen?“ (20) hält +40 %.
  - Knopf halber Breite: etwa 16 Zeichen; „Reederei gründen“ (16) ist deutsch schon am Rand. Längere Texte brechen nach K9 zweizeilig im 48-dp-Knopf um (`brennpunkt.md`, 17 AC-44).
  - Bandtext: etwa 34 Zeichen; „Exportiert, weiter in der App“ (29) hält +40 % nicht und endet dann mit „…“ (R4).
  - Dateiname: `otd-2026-12-08.otd` passt in die Lesezeile des Export-Kopfs (25 Zeichen, wie Mockup Block 4); `otd-roh-2026-12-08.otd` hat 29.
- **Schreibweise.** S schreibt „Schon geladen“ und „schon geladen“, „Nicht gesichert“ und „nicht gesichert“; diese Spec nutzt die Großschreibung am Satzanfang (SP-OQ-3).
- **Datum und Zeit** nach Gebietsschema; im Vergleich auf 320 × 568 ohne Jahr. Dateiname `otd-JJJJ-MM-TT.otd` bleibt in jeder Sprache gleich (S).
- **Zahlen.** „1 Tag“, „3 Tage“, „1 336 Zeichen“ brauchen Einzahl, Mehrzahl und Tausendertrennung.
- **Band** einzeilig, gekürzt mit „…“ (`hauptbildschirm.md`); der volle Satz steht im Kopf des Menüs.

---

## Acceptance Criteria

Fixtures wie in 17 (`EO_REF`, `EO_SE`, `EO_KLEIN`, `FAKE_LS`, `FAKE_KERN`). Für den Speicher ein `FAKE_SPEICHER` nach ADR-0002. UI-Prüfungen mit Playwright im Web-Build; Belege nach `production/qa/evidence/`.

- [ ] **SP-1 (Band)** Im Browser-Tab steht „Probe im Browser“; ein Tipp öffnet das Menü als Ebene 1 mit Grund-Zeile im Kopf. Dasselbe gilt für „Exportiert, weiter in der App“, „Nicht gesichert“, „Speicher voll“ und „Speichern nicht möglich“, also für alle fünf Bänder (SP1, 17 Regel 21). Im Zustand Einstieg wirkt der Tipp nicht. Solange keine Welt angelegt oder geladen ist (Ladebildschirm, Installationsanleitung beim Start, Gründungsblatt vor dem Gründen, auch nach L10, Meldebildschirm, Uhr-Rückfrage und Ladebildschirm in Zustand 5; Prüfung in `einstieg.md`, EI-UX-AC-27), wirkt der Tipp auf kein Band (Entscheidung des Nutzers 2026-12-10 (EI-UX-OQ-14)).
- [ ] **SP-2 (Menü)** Im Tab mit `messung_aktiv` hat das Menü 5 Einträge in der Reihenfolge Exportieren, Importieren, In die App umziehen, Messung teilen, Neue Welt; in der App ohne Messung 3. Die Liste beginnt bei `daumen_oben` 555,7 (`EO_REF`) bzw. 385,3 (`EO_KLEIN`).
- [ ] **SP-3 (Export)** Mit der Geräteuhr des Fixtures auf dem 2026-12-08 (lokale Zeit) öffnet „Datei sichern / teilen“ im selben Tipp das Teilen-Menü (ohne Teilen: den Download) mit `otd-2026-12-08.otd` (ADR-0009 §13); danach Kerbe und „Gesichert als Datei“. Im Tab wechselt das Band auf „Exportiert, weiter in der App“.
- [ ] **SP-4 (Text)** „Als Text kopieren“ legt 1 336 Zeichen für einen Block von 1 000 Byte in die Zwischenablage (S AC-11).
- [ ] **SP-5 (Rohexport)** Mit zwei ungültigen Plätzen bietet Export nur „Rohexport sichern / teilen“.
- [ ] **SP-6 (Tastatur)** Im Menü Spielstand und seinen Sheets (Menü, Export, Import, Vergleich, Streifen) öffnet nur „Text einfügen“ die Tastatur. Ausgenommen ist das Gründungsblatt, das Neue Welt öffnet; sein Namensfeld gehört Reederei-Identität (17 Regel 13, AC-18). In „Text einfügen“ liegen Textfeld und Knopfzeile ganz über ihr auf allen drei Fixtures. „Prüfen“ ist ohne Text gesperrt.
- [ ] **SP-7 (Fehler)** Ein abgeschnittener Text zeigt „Datei beschädigt.“ als erste Kopfzeile des Import-Sheets, die Einträge bleiben, `FAKE_SPEICHER` hat 0 Schreibvorgänge. Ein bytegleicher Block zeigt „Schon geladen.“ (SZ1 A).
- [ ] **SP-8 (Vergleich)** Mit vorhandenem Stand zeigt der Vergleich beide Stände. Hat der Import die frühere Sicherungszeit und die längere Spielzeit, trägt der Import „älter“; hat er die spätere Sicherungszeit und die kürzere Spielzeit, trägt der Stand auf dem Gerät „älter“ (UR10); bei gleicher Sicherungszeit trägt keiner „älter“ (SP-OQ-8). Darunter stehen „Diese Welt zuerst exportieren“ und der Streifen mit „Abbrechen“ / „Ersetzen“ (Umriss). „Abbrechen“ schreibt nichts.
- [ ] **SP-9 (Ersetzen)** „Ersetzen“ zeigt „Wird ersetzt …“, schreibt Platz A, Platz B und eine Journal-Transaktion in dieser Reihenfolge und lädt neu (S AC-31). Mit Kern nicht Live bleibt „Ersetzen“ frei (SZ2 A).
- [ ] **SP-10 (Leer)** Aus dem Gründungsblatt bei leerem Speicher lädt ein gültiger Import ohne Vergleich (S AC-29).
- [ ] **SP-11 (Neue Welt)** „Neue Welt“ öffnet das Gründungsblatt mit „Abbrechen“ links unten (SL4 A); „Reederei gründen“ öffnet den Streifen mit Export-Eintrag; „Abbrechen“ im Streifen führt aufs Blatt mit den Eingaben zurück; ohne Bestätigung bleiben die Plätze bytegleich (S AC-14).
- [ ] **SP-12 (Farbe, Belege)** In Graustufen-Screenshots sind Band, „älter“, Kerbe und Umriss-Knöpfe unterscheidbar. Screenshots `sp-menue-tab.png`, `sp-menue-app.png`, `sp-export.png`, `sp-exportiert.png`, `sp-rohexport.png`, `sp-text.png`, `sp-fehler.png`, `sp-vergleich.png`, `sp-ersetzen.png`, `sp-neue-welt.png`, `sp-klein.png` liegen in `production/qa/evidence/`.
- [ ] **SP-13 (Ohne Speicher)** Mit `FAKE_SPEICHER` ohne IndexedDB öffnet ein Tipp auf das Band „Speichern nicht möglich“ das Menü; der Kopf nennt den Grund, eine Stand-Zeile fehlt (SP-OQ-9). „Exportieren“, „Importieren“ und „Neue Welt“ stehen mit 40 % und dem Grund „In diesem Fenster wird nichts gesichert.“ im Eintrag; ein Tipp darauf öffnet nichts, es entsteht kein Download, und `FAKE_SPEICHER` hat 0 Schreibvorgänge. Der Link „Spielstand importieren“ auf dem Gründungsblatt ist gesperrt (UR15).
- [ ] **SP-14 (Ersetzen scheitert)** Bricht `FAKE_SPEICHER` das Ersetzen nach dem ersten Platz ab beziehungsweise lässt er die Journal-Transaktion scheitern, lädt das Spiel automatisch neu, und der importierte Stand gilt ohne die Einträge des Blocks. Nach dem Neuladen erscheint die Meldung, dass Einträge fehlen und ein erneuter Import sie nachholt (geprüft wird, dass sie erscheint, nicht ihr Wortlaut). Ein zweiter Import desselben Blocks bringt sie zurück (S AC-32, SP-OQ-11).
- [ ] **SP-15 (Leistung)** Auf `EO_REF` beginnt das Menü bei 20 Tipps auf Band beziehungsweise Kontor-Eintrag jedes Mal höchstens 33 ms nach dem Tipp zu öffnen und fährt in 200 ms ein, bei reduzierter Bewegung sofort. Eigener Zielwert dieser Spec, übertragen von 17 AC-40 (dort Sheet nach Kartentreffer).
- [ ] **SP-16 (130 %)** Im Build mit Schriftrollen × 1,3 auf 320 × 568 sind Menü, Export, Import, „Text einfügen“ und Vergleich ohne abgeschnittenen Bedientext und ohne Überlappung; Einträge, Streifen und Knopfzeile liegen weiter unter `daumen_oben` bzw. über der Tastatur (BF2 A, W2). Beleg `sp-130.png`.
- [ ] **SP-17 (Neue Welt scheitert)** Scheitert das Schreiben der neuen Welt, steht der Ladebildschirm ohne Welt mit dem Sheet „Speichern nicht möglich“; nach „Verstanden“ bleibt der Ladebildschirm mit Band, und kein Bedienelement öffnet das Gründungsblatt (Einstieg AC-4).

---

## Open Questions

| Nr. | Frage | Besitzer | Klären bis |
| ---- | ---- | ---- | ---- |
| SP-OQ-1 | Erledigt (2026-12-09 geprüft): Die Nachzüge aus SP1–SP5, SL1–SL4, SZ1 und SZ2 stehen in S (Regel 1; UI Requirements: Menü, Meldungen, Vorrang der Bänder), in 17 (Tabelle der Oberflächen; Regeln 12, 13, 21; AC-18) und in Reederei-Identität („Abbrechen“ links in der Knopfzeile; Streifen statt Dialog). Rest: Einstieg Regel 4 und AC-2 sagen noch „Dialog ‚Speichern nicht möglich‘“ statt Sheet (SP4). | `game-designer` | vor `/create-epics` |
| SP-OQ-2 | Wortlaut und Besitzer der neuen Texte (Grund-Zeile, „Gesichert als Datei“, „Kopiert“, „Diese Welt zuerst exportieren“, „Wird ersetzt …“, „Wird angelegt …“, „Nicht rückgängig zu machen.“, Ladezustand beim Prüfen, Export gescheitert). Neu und vorläufig nach UR15: „In diesem Fenster wird nichts gesichert.“ als Grund an „Exportieren“, „Importieren“ und „Neue Welt“; der Text gehört S. Neu nach SP-OQ-11 (Entscheidung des Nutzers 2026-12-09): die Meldung nach gescheitertem Ersetzen, dass Einträge fehlen und ein erneuter Import sie nachholt; Text von `writer`, Ort der Meldung mit dem Text festzulegen. Neu nach SP-OQ-8: die Anzeige „unbekannt“ für die Sicherungszeit 0. | `writer`, Spielstand | vor `/create-epics` |
| SP-OQ-3 | Schreibweise „Schon geladen“ / „Nicht gesichert“ in S vereinheitlichen. | Spielstand | vor `/create-epics` |
| SP-OQ-4 | Erledigt (2026-12-09 geprüft): 17 Regel 21 nennt jetzt alle fünf Bänder in derselben Vorrangfolge wie S und `hauptbildschirm.md`. | – | – |
| SP-OQ-5 | „Nicht gesichert“ als Band und zugleich als Pille im Kopf von Halbblatt und Logbuch (Zeitraffer): beides oder nur das Band? | Zeitraffer, `ux-designer` | vor dem ersten UI-Spike |
| SP-OQ-6 | Höhe der Tastatur im Web-Export (`visualViewport`) und Verhalten des Sheets beim Drehen der Tastatur-Vorschläge. | `ui-programmer` | vor dem ersten UI-Spike |
| SP-OQ-7 | Erledigt (2026-12-09 geprüft): Die Pattern-Bibliothek führt die Muster als L1 (Grund-Zeile), E7 (Textfeld über der Tastatur) und B2 (Rettungs-Eintrag); diese Spec verweist darauf. Rest in der Bibliothek: E7 nennt noch „90 bis 96 dp“ und „das einzige Sheet mit Tastatur“. | `ux-designer` | mit der nächsten Überarbeitung der Bibliothek |
| SP-OQ-8 | Erledigt (Entscheidung des Nutzers 2026-12-09): S führt das Feld „Sicherungszeit“ direkt nach der Spielzeit im Platzkopf (Regel 4, AC-03: elf int64-Felder, 92 Byte), und „älter“ ist der Stand mit der früheren Sicherungszeit (Regel 16). Bei gleicher Sicherungszeit trägt kein Stand „älter“. Ein Platz älterer Formatversion ohne das Feld erhält bei der Formatmigration 0, angezeigt als „unbekannt“. Das Ersetzen nach S Regel 17 übernimmt die Sicherungszeit des Blocks, nicht die Geräteuhr. `platz_st.bin` und `export_st.lws` entstehen neu (S Acceptance Criteria, Fixtures). | – | – |
| SP-OQ-9 | Erledigt (Entscheidung des Nutzers 2026-12-09): Der GDD-Nachzug aus UR15 (ersetzt UR11) steht in S Edge Case „IndexedDB nicht verfügbar“ und UI Requirements (Export, Import und Neue Welt gesperrt mit Grund, Kopf nennt den Grund; Link „Spielstand importieren“ des Gründungsblatts gesperrt); S Regel 15 braucht keine neue Quelle, da der Export gesperrt ist. Ohne Speicher gibt es im Menü keine Stand-Zeile, die Grund-Zeile genügt; nachgezogen in S UI Requirements und AC-34. | – | – |
| SP-OQ-10 | Was tut ein Eintragsname oder eine Unterzeile, die auf 320 × 568 nicht in eine Zeile passt (umbrechen und wachsen, kürzen oder kürzeres Wort)? Betrifft schon deutsch den Grund aus UR15 (40 Zeichen). | `ux-designer`, `localization-lead` | vor dem ersten UI-Spike |
| SP-OQ-11 | Erledigt (Entscheidung des Nutzers 2026-12-09): Scheitert das Ersetzen nach dem ersten Platz oder scheitert die Journal-Transaktion, lädt das Spiel automatisch neu. Danach meldet es, dass Einträge fehlen und ein erneuter Import sie nachholt; den Text liefert später `writer` (SP-OQ-2). Nachgezogen in S Edge Cases und AC-32. | – | – |
| SP-OQ-12 | Erledigt (Entscheidung des Nutzers 2026-12-09): Der Rohexport heißt `otd-roh-JJJJ-MM-TT.otd` wie im Mockup Block 3; nachgezogen in S Regel 15 und AC-27. | – | – |

**Mockup-Errata (2026-12-09), behoben im Mockup-Stand vom 2026-12-09.** Die Blöcke 1 bis 4 sind neu gezeichnet; wo ein Mockup weiter abweicht, gilt diese Spec.

- **Vergleich (UR10).** Block 2 und Block 3 markieren den Stand mit der früheren Sicherungszeit als „älter“, auch den Import 08.12. 05:50 vor dem Stand des Geräts (06:12). Block 3 zeigt zusätzlich zwei Plätze mit gleicher Sicherungszeit „unbekannt“ (Zeit 0) ohne „älter“.
- **Streifen (SL3 A).** Bild 4 und SZ2 in Block 3 sowie der Streifen in Block 4 tragen „Danach lädt das Spiel neu.“ und „Nicht rückgängig zu machen.“
- **Block 3, Bild 5.** Nach „Speichern nicht möglich“ steht der Ladebildschirm ohne Welt (Platzhalterfläche).
- **Ohne Speicher (UR15).** Block 3 zeigt das Menü mit gesperrtem Export, Import und Neue Welt, Grund „In diesem Fenster wird nichts gesichert.“, ohne Stand-Zeile.
- **Block 4, Menü.** Reihenfolge Exportieren, Importieren, In die App umziehen, Messung teilen, Neue Welt.
- **Icons (B1).** „Ersetzen“ und „Neue Welt“ sind Umriss mit Icon. Die Zeichen sind Platzhalter, weil keine Spec ein Icon festlegt.
- **Block 4, Text.** Text einfügen nennt Feld 96 dp; der Dateiname `otd-2026-12-08.otd` hat 25 Zeichen.
- **Neue-Welt-Streifen.** Block 1 zeigt den Weg Gründungsblatt, dann Streifen mit „Diese Welt zuerst exportieren“; Block 3 zeigt den Streifen einzeln. SP-12 erwartet weiter den Beleg `sp-neue-welt.png` aus dem Build.

**Bereits entschieden (Nutzer, 2026-12-08):**

- **SP1, Ziel eines Tipps aufs Band.** S (UI Requirements) gibt jedem Band ein Ziel: „Probe im Browser“ öffnet die Anleitung, „Speicher voll“ den Export, „Nicht gesichert“ nichts. 17 Regel 21: jedes Band öffnet das Menü Spielstand. Entschieden: 17 gilt; der Kopf des Menüs nennt den Grund des Bands. Nachzug in S.
- **SP2, Inhalt des Menüs.** 17 (Tabelle der Oberflächen) nennt Stand, Export, Import, Neue Welt; S nennt zusätzlich „Messung teilen“ und „In die App umziehen“. Entschieden: wie S; der Stand steht als Lesezeile im Kopf, nicht als Eintrag. Nachzug in 17.
- **SP3, Reihenfolge bei Neue Welt.** S (Regel 1, UI Requirements, AC-14) bietet den Export an, sobald Neue Welt gewählt ist; Reederei-Identität und Einstieg öffnen zuerst das Gründungsblatt und fragen erst danach. Entschieden: Blatt zuerst, dann Bestätigungsstreifen mit „Erst exportieren“. Nachzug in S.

**Entschieden in Block 2 (2026-12-08):** SL1 A, SL2 A, SL3 A, SL4 A (Nachzug in Reederei-Identität: „Abbrechen“ links unten). Daraus:

- **SP4, Dialog oder Streifen.** S nennt Export, Import und „Speichern nicht möglich“ Dialoge; Identität den „Dialog ‚Neue Welt‘“. 17 Regel 7: Rückfragen sind Bestätigungsstreifen im Sheet, keine eigene Ebene. Diese Spec folgt 17 (Sheets und Streifen). Nachzug in S und Identität.
- **SP5, Tastatur und `daumen_oben`.** 17 regelt `daumen_oben` nicht für ein Sheet mit Tastatur. Diese Spec: Textfeld und Knopfzeile direkt über der Tastatur. Nachzug in 17 (Regel 13 oder Formel `daumen_oben`).

**Entschieden in Block 3 (2026-12-08):** SZ1 A Grund im Kopf des Import-Sheets statt Meldung mit „Schließen“ (Nachzug in S, UI Requirements); SZ2 A Ersetzen und Neue Welt bleiben frei, solange das Netz aufholt, weil sie kein Spielkommando senden (Nachzug in 17 Regel 12).

**Entschieden im UX-Review (Nutzer, 2026-12-09):**

- **UR10, Sicherungszeit.** Der Platzkopf bekommt ein Feld „Sicherungszeit“ (Unix-Sekunden nach Geräteuhr); „älter“ ist der Stand mit der früheren Sicherungszeit. GDD-Nachzug SP-OQ-8.
- **UR15 (ersetzt UR11), ohne Speicher.** Ohne IndexedDB sind im Menü Spielstand Export, Import und Neue Welt gesperrt, jeweils mit dem Grund „In diesem Fenster wird nichts gesichert.“ im Eintrag; der Kopf nennt den Grund. Frühere Fassung UR11 (Export frei) ist verworfen, weil S Regel 15 ohne gesicherte Bytes keine Exportquelle kennt. GDD-Nachzug SP-OQ-9.

**Entschieden nach dem UX-Review (Entscheidung des Nutzers 2026-12-09):**

- **SP-OQ-8, Sicherungszeit im Einzelnen.** Bei gleicher Sicherungszeit trägt kein Stand „älter“; ein Platz älterer Formatversion ohne das Feld erhält bei der Migration 0, angezeigt als „unbekannt“; das Ersetzen übernimmt die Sicherungszeit des Blocks, nicht die Geräteuhr; das Feld steht direkt nach der Spielzeit.
- **SP-OQ-9, Stand-Zeile ohne Speicher.** Ohne Speicher gibt es im Menü keine Stand-Zeile, die Grund-Zeile genügt.
- **SP-OQ-11, Ersetzen scheitert.** Das Spiel lädt automatisch neu und meldet danach, dass Einträge fehlen und ein erneuter Import sie nachholt; den Text liefert `writer`.
- **SP-OQ-12, Rohexport.** Die Datei heißt `otd-roh-JJJJ-MM-TT.otd`.

**Nachzüge aus 2026-12-08 erledigt** (SP-OQ-1, SP-OQ-4, SP-OQ-7); **Nachzüge aus 2026-12-09 erledigt** (SP-OQ-8, SP-OQ-9, SP-OQ-11, SP-OQ-12). **Noch offen:** SP-OQ-2, SP-OQ-3, SP-OQ-5, SP-OQ-6, SP-OQ-10.
