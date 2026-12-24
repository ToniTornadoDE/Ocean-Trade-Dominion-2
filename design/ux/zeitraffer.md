# UX Spec: Zeitraffer, Rückkehr, Logbuch

> **Status**: Approved (freigegeben vom Nutzer am 2026-12-21; `/ux-review` nicht gelaufen)
> **Author**: Nutzer + Claude (`/ux-design`, `ux-designer`-Linse; Lean-Modus). Der Nutzer hat am 2026-12-21 angewiesen, ohne Rückfrage weiterzuarbeiten. Alle Entscheidungen dieser Spec sind deshalb Empfehlungen des Entwurfs und als solche markiert (ZR-UX-E1 bis E8). Die Freigabe bleibt beim Nutzer.
> **Last Updated**: 2026-12-24 (Abgrenzung zur Eröffnungsfahrt: States, ZR-UX-12; Entscheidung des Nutzers 2026-12-24, neuer Einstieg); zuvor 2026-12-21
> **Journey Phase(s)**: Beginn jedes Besuchs; Schlüsselerlebnis „erster Zeitraffer“ in Phase 2 „Orientierung“ (`design/player-journey.md`, Key experience; Tabelle der kritischen Momente)
> **Platform Target**: wie `design/ux/hauptbildschirm.md`: Web-Export für iPhone Safari, nur Hochformat, Touch mit einem Finger; im Web zusätzlich Tastatur (Leertaste, Escape)
> **Template**: UX Spec
> **Quellen**: `design/gdd/zeitraffer-rueckkehr-logbuch.md` (16), `design/gdd/karte-und-netzdarstellung.md` (15), `design/gdd/nachweis.md`, `design/gdd/ereignisse.md`, `design/gdd/ki-reederei.md`, `design/gdd/wirtschaft-und-abrechnung.md`, `design/gdd/entscheidungs-oberflaeche.md` (17), `design/art/art-bible.md`
> **Mockups**: `design/ux/mockups/zeitraffer.html`, `design/ux/mockups/zeitraffer-*.png`
> **Baut auf**: `design/ux/hauptbildschirm.md` (Zonen, `safe_o`, `safe_u`, Hinweisband, Leiste), `design/ux/interaction-patterns.md` (R1, R4, E9, L6, B4), `design/accessibility-requirements.md`

Diese Spec deckt vier Oberflächen ab: Lauf (mit Warten), Aufholen, Rückkehr-Halbblatt und Logbuch. Inhalte, Reihenfolge und Wortlaute gehören GDD 16 und den Fachsystemen (Nachweis, Ereignisse (klein), KI-Reederei, Wirtschaft und Abrechnung); diese Spec legt Form, Ort, Maße und Ablauf fest. Die Karte im Lauf und die Einsetz-Folge zeichnet die Karte (15); hier steht nur, was der Zeitraffer davon erwartet.

---

## Purpose & Player Need

Der Spieler war weg und will in wenigen Sekunden wissen, was sein Netz ohne ihn getan hat und ob er etwas tun muss. Der Lauf zeigt die Abwesenheit als Fahrtenschreiber: gerafft, gerichtet, mit Beleg. Danach liest er im Halbblatt ab, was geschah. Das Logbuch hält dieselbe Liste 7 Tage nachlesbar.

Ohne diese Oberflächen fände er ein verändertes Netz ohne Geschichte vor (16 Overview). Säule 1 (Das Netz lebt) würde nur behauptet, und der Nachweis (Säule 3) hätte keinen Ort zum Nachlesen. Das Gefühl ist „den Fahrtenschreiber aus dem Kasten ziehen: Neugier mit Beleg“ (Art Bible Abschnitt 2).

---

## Player Context on Arrival

- **Wann:** bei jedem „Öffnen“ des Kerns, also nach einer Pause von mindestens `besuch_pause_s` (16 Regel 1). Die erste Rückkehr nach der Gründung ist das Schlüsselerlebnis der Phase Orientierung (`design/player-journey.md`).
- **Stimmung:** neugierig, leicht skeptisch gegenüber Timern (Zielspieler). Er erwartet keine Pflicht: Abwesenheit kostet nie Substanz (Säule 4).
- **Was davor war:** Die Seite wurde geöffnet oder kam aus dem Hintergrund zurück. Lief ein Logbuch, schließt es ohne Übergang (16 AC-31).
- **Was er gerade nicht will:** eine Zusammenfassung als Pop-up vor der Karte, Hochzählen, Jubel, Ton (16 Game Feel). Das Netz kommt zuerst.
- **Ohne Lauf:** Abwesenheit unter `lauf_min_s` (Start 1800 s), reduzierte Bewegung oder Logbuch-Aufruf aus der Leiste. Dann kommt er direkt in Aufholen, Halbblatt oder Logbuch.

---

## Navigation Position

Lauf, Aufholen und Halbblatt stehen vor dem Hauptbildschirm in Ruhe; sie gehören keiner Ebene der Entscheidungs-Oberfläche an. Bis „Ende der Rückkehr“ ist die Leiste aus (`hauptbildschirm.md`, HB-10).

```
Öffnen (Kern) ─► Lauf ─► (Warten) ─► Ende ─► Einsetz-Folge (15) ─► Halbblatt ─► „Ende der Rückkehr“ ─► Folge 17 Regel 18
            │      └─ Tipp ─► Aufholen ─┘
            └─ reduzierte Bewegung / abw_s < lauf_min_s ─► Aufholen (falls nötig) ─► Einsetz-Folge ─► Halbblatt
Leiste „Logbuch öffnen“ (17) ─► Logbuch (Ebene 1, Filter „Alle“)
Halbblatt hochziehen ─► Logbuch (Filter „Neu“, Merker aus_rueckkehr)
```

Das Logbuch ist ein Sheet der Ebene 1 über dem Hauptbildschirm (R1). Die Entscheidungs-Oberfläche besitzt den Einstieg „Logbuch öffnen“ (16 Regel 16).

---

## Entry & Exit Points

| Eintritt | Auslöser | Ziel | Quelle |
|---|---|---|---|
| Lauf | „Öffnen“, `abw_s` ≥ `lauf_min_s`, keine reduzierte Bewegung | Lauf, erstes Bild höchstens 100 ms nach „Öffnen“ | 16 Regeln 1–3, Game Feel |
| Aufholen | Tipp im Lauf vor Live; oder reduzierte Bewegung bzw. kein Lauf, solange der Kern nicht Live ist | Aufholen | 16 Regeln 7, 9 |
| Halbblatt | Ende der Nachweis-Folge; ohne bereiten Nachweis Ende der Einsetz-Folge | Halbblatt | 16 Regel 11 |
| Logbuch „Alle“ | „Logbuch öffnen“ (17) | Logbuch, am Ende beim neuesten Eintrag | 16 Regel 16 |
| Logbuch „Neu“ | Halbblatt über 30 % Zusatzhöhe hochgezogen oder nach oben gewischt | Logbuch, Merker `aus_rueckkehr` | 16 Regel 14, Game Feel |

| Austritt | Auslöser | Folge | Quelle |
|---|---|---|---|
| Lauf → Ende | `t_lauf` = Zielzeit und Kern Live | Streifen 150 ms hinaus, „Ende“ an die Karte | 16 Regel 10 |
| Lauf → Aufholen | Tipp auf Karte oder Streifen, Leertaste, Escape | `abmelden()`, Streifen fährt im nächsten Bild an | 16 Regel 7 |
| Aufholen → Ende | Kern Live | „Ende“ an die Karte | 16 Regel 10 |
| Halbblatt → Ende der Rückkehr | „Weiter“, Wischen nach unten, Escape | Halbblatt schließt in 200 ms; Meldung höchstens 100 ms nach Tipp oder Wischende | 16 Regel 13 |
| Kein Halbblatt | NACHWEIS und VERLAUF leer | „Ende der Rückkehr“ direkt nach der Einsetz-Folge | 16 Regel 12 |
| Logbuch schließen | Griff nach unten, Wischen nach unten, Escape | mit `aus_rueckkehr`: „Ende der Rückkehr“ (einmal je Besuch); sonst nichts | 16 Regel 14 |
| Logbuch → Lauf | „Öffnen“ bei offenem Logbuch | Logbuch schließt ohne Übergang | 16 AC-31 |

---

## Layout Specification

Referenz 390 × 844 dp, `safe_o` 47, `safe_u` 34 (`hauptbildschirm.md`). Alle Werte sind Startwerte, am Gerät zu prüfen (16 Visual/Audio Requirements). Mockups: `zeitraffer-1-lauf.png` bis `zeitraffer-7-lauf-40-tage.png`, Übersicht `zeitraffer-uebersicht.png`.

### ASCII Wireframe

```
LAUF                                   RÜCKKEHR-HALBBLATT                 LOGBUCH
┌────┬─────────────────────────┐      ┌──────────────────────────┐      ┌──────────────────────────┐
│14 h│  [Hinweisband 17, nur    │      │                          │      │ [Hinweisband 17, falls]  │
│ ─  │   bei Status]            │      │      Karte (Schlussbild,  │      ├──────────── ▬ ───────────┤ 91
│ ─ •│                          │      │      Auto-Versatz)        │      │ Logbuch                  │
│ ─ •│    Karte, gestaucht       │      │                          │      │ letzte 7 Tage            │
│ │• │    (keine Namen, Marken, │      ├──────────── ▬ ───────────┤ 464  │ ( Neu | Alle )           │
│ │  │     Frachtpunkte)         │      │ Seit Mo 19:40            │      │ ••• Ältere Einträge …    │
│ ▬ •│                          │      │ 14 h · 2 Fenster          │      │ GESTERN                  │
│━━━━┿■[Di 06:40]               │      │ NACHWEIS                 │      │ ◠ 06:00 Abrechnung + …   │
│ ─ •│                          │      │ ┌ Ergebniskarte ────────┐ │      │ ⌒ 11:00 Südkreuz eröff…  │
│ ─ •│                          │      │ Nachweis wird gerechnet  │      │ HEUTE                    │
│    │      (Netz holt auf …)   │      │ VERLAUF  (scrollt)       │      │ ┌ Ergebniskarte ────────┐ │
│    │                          │      │ ( Weiter )               │      │ ◠ 06:00 Abrechnung + …   │
└────┴─────────────────────────┘      └──────────────────────────┘      └──────────────────────────┘
 56 dp                                                                    
```

### Layout Zones

| Zone | Lage (dp) | Inhalt | Quelle |
|---|---|---|---|
| Streifen | x 0–56, y 0–844 (volle Höhe, unter der Statuszeile des Geräts durch) | Knochenweiß; Gesamtzeit, Zeitstriche, Zeichen, Lochung | 16 Regel 6, Visual |
| Gesamtzeit | x 4, y 54 (unter `safe_o`), 13 dp fett, links der Lochung | „14 h“, „3 T 4 h“ kurz „3 T“, „40 T“ | 16 UI Wortlaute |
| Zeitachse | y 88 (Abfahrt) bis y 810 (Zielzeit) | Zeit wächst nach unten, linear | ZR-UX-E1 |
| Lochung | x 47, Ø 6, ab y 66 alle 42 dp | Petrol-Tief | 16 Visual |
| Zeichen-Spalten im Streifen | Striche ab x 0; Ankunftspunkte x 14–25 (zwei versetzte Reihen); Ereignis-Klammern x 32 und x 38 (zwei Spuren); Stichtags-Marke x 0 | alles Petrol | ZR-UX-E2 |
| Läufer | Linie 2 dp über x 0–56, Zunge 8 × 8 dp bei x 56–64 | Petrol, Zunge Knochenweiß | 16 Visual |
| Läufer-Etikett | an der Zunge, x 64, Höhe 22, vertikal mittig zur Linie | Pille Knochenweiß, „Di 06:40“ 12 dp fett Petrol | ZR-UX-E3 |
| Karte im Lauf | x 56–390; gestaucht nach 15 | gezeichnet von der Karte | 15, 16 Regel 3 |
| Pille „Netz holt auf …“ | Höhe 32, mittig über dem Kartenteil, Unterkante 16 dp über `safe_u` (y 762–794) | Knochenweiß, Petrol-Text | 16 Visual; ZR-UX-E4 |
| Aufholen-Decke und Pille | Decke volle Fläche; Pille mittig auf y 406–438 | Petrol-Tief 55 %; zwei Weltzeiten | 16 Visual |
| Halbblatt | Oberkante 844 − min(Inhalt, 380) = frühestens 464; Griff 40 × 4 bei y +6 | R1, Petrol-Hoch, Radius 12 | 16 Regel 14 |
| Halbblatt-Kopf | 16 dp seitlich; Titel 44 hoch, Unterzeile 18 | „Seit Mo 19:40“ / „14 h · 2 Fenster“ | 16 Regel 12 |
| Halbblatt-Liste | unter dem Kopf bis Oberkante der Knopfzeile (y 746) | Blöcke NACHWEIS, VERLAUF; scrollt | 16 Regeln 12, 14 |
| Knopfzeile | 64 hoch über `safe_u` (y 746–810); eine Primärpille volle Breite | „Weiter“ | 16 UI; E6 |
| Logbuch | Oberkante 91 (unter dem Treffer des Hinweisbands, `safe_o` + 44) bis 844 | R1 volle Höhe | ZR-UX-E5 |
| Logbuch-Kopf | Titel 44, Unterzeile 18, Segment-Schalter 36 hoch, 200 breit | „Logbuch“ / „letzte 7 Tage“ / „Neu | Alle“ | 16 UI; E9 |
| Logbuch-Liste | ab y 216 bis 810 | Tagesköpfe und Zeilen | 16 Regel 16 |

### Component Inventory

| Baustein | Muster | Neu? | Anmerkung |
|---|---|---|---|
| Logstreifen mit Läufer und Etikett | — | neu (nur hier) | statisch gezeichnet je Bild; Zeichen werden beim Erreichen gesetzt, nicht eingeblendet |
| Pille „Netz holt auf …“ | Pille (Art Bible UI-Formgrammatik) | nein | wie Status-Pillen |
| Decke Aufholen | — | neu (nur hier) | Petrol-Tief 55 % |
| Halbblatt | R1 Sheet mit Griff | nein | Höhe nach Inhalt, höchstens 380 |
| Ergebniskarte | aus Nachweis | nein | unverändert (Nachweis, Die Ergebniskarte) |
| Zeile „Nachweis wird gerechnet“ | aus Nachweis | nein | Knochen-Zwei, ohne Spinner |
| Logbuch-Zeile (48 dp) | L1 Lesezeile, abgewandelt | Variante | Glyphe 26 dp, Zeit, Text; nicht antippbar |
| Glyphen Abrechnung, Ereignis, KI, Lochung | — | neu (Zitate vorhandener Formen) | 16 Visual, Glyphen-Tabelle |
| Primärpille „Weiter“ | E6 Knopfzeile | nein | eine Pille, volle Breite |
| Segment-Schalter „Neu | Alle“ | E9 | nein | Wechsel ohne Animation |
| Leerzustand / Ruhezeile | L6 | nein | nur im Logbuch unter „Neu“ |
| Hinweisband | R4 (gehört 17) | nein | bleibt über Halbblatt und Logbuch sichtbar |

### Information Hierarchy

1. **Lauf:** Läufer mit Uhrzeit (wo stehen wir), dann die Karte (was tut das Netz), dann die Zeichen im Streifen (was geschah), zuletzt die Gesamtzeit.
2. **Halbblatt:** Kopf „Seit …“ (welcher Zeitraum), dann NACHWEIS (was haben meine Eingriffe gebracht), dann VERLAUF (was geschah sonst), dann „Weiter“. Drei-Sekunden-Blick: Kerbe, erster Eintrag und „Weiter“ sind 3 s nach Lauf-Ende sichtbar (Nachweis AC-71).
3. **Logbuch:** Filter, dann Tag, dann Zeit, dann Text.

---

## States & Variants

| Zustand | Bild | Mockup | Regeln |
|---|---|---|---|
| Lauf | Streifen, Läufer läuft linear, gelaufener Teil 8 % Petrol | `zeitraffer-1-lauf.png` | 16 Regeln 3, 6 |
| Warten | Läufer steht, Teil unter dem Läufer 18 % Petrol-Tief; nach `warte_hinweis_ms` Pille | `zeitraffer-2-warten.png` | 16 Regel 5 |
| Aufholen | Decke 55 %, Pille mit zwei Weltzeiten | `zeitraffer-3-aufholen.png` | 16 Regel 7 |
| Rückkehr-Halbblatt | Kopf, NACHWEIS, VERLAUF, „Weiter“ | `zeitraffer-4-rueckkehr.png` | 16 Regeln 11–14 |
| Halbblatt nur VERLAUF / nur NACHWEIS | leerer Block entfällt samt Kopfzeile | — | 16 Regel 12 |
| Kein Halbblatt | beide Blöcke leer: nichts erscheint, Leiste folgt | — | 16 Regel 12 |
| Logbuch „Alle“ | Tagesköpfe, chronologisch, unten der neueste Eintrag | `zeitraffer-5-logbuch-alle.png` | 16 Regel 16 |
| Logbuch „Neu“ leer | Ruhezeile „Ruhige Fahrt. Nichts Besonderes seit {Zeit}.“ | `zeitraffer-6-logbuch-neu-leer.png` | 16 UI |
| „Ältere Einträge nicht gehalten“ | erste Zeile von VERLAUF bzw. des Logbuchs „Alle“, Glyphe drei Lochungspunkte, Text Knochen-Zwei | `zeitraffer-5-logbuch-alle.png` | 16 F7, Edge Cases |
| Lange Abwesenheit | Strichregel F3, ab 7 Tagen keine Stichtags-Marken, „40 T“ | `zeitraffer-7-lauf-40-tage.png` | 16 F3, F4 |
| Nicht gesichert | Hinweisband von 17 über allem; keine Pille im Kopf | `zeitraffer-6-logbuch-neu-leer.png` | 16 Regel 20 |
| Neue Welt | nichts von dieser Spec: kein Streifen, kein Aufholen, kein Halbblatt. Die Eröffnungsfahrt mit eigener Kopfzeile gehört `einstieg.md` (Entscheidung des Nutzers 2026-12-24, neuer Einstieg) | — | 16 Regel 1 |
| Reduzierte Bewegung | kein Streifen; Aufholen (falls nötig), Halbblatt ohne Fahrt (0 ms) | — | 16 Regel 9 |

---

## Interaction Map

| Ort | Geste / Taste | Zustand | Wirkung |
|---|---|---|---|
| Karte oder Streifen | Tipp | Lauf, Warten | Lauf endet sofort: `abmelden()`, Streifen fährt im nächsten Bild an; Aufholen, falls nicht Live |
| überall | Ziehen, Zoomen, Tipp auf den Ort der Leiste | Lauf, Warten, Aufholen | keine Wirkung; Ausschnitt bleibt Übersicht (16 Regel 8) |
| Tastatur | Leertaste, Escape | Lauf, Warten | wie Tipp |
| Tastatur | Escape | Aufholen | keine Wirkung (ZR-UX-E6) |
| Karte | Tipp | Nachweis-Folge | Schlussbild sofort, Halbblatt folgt direkt (16 Regel 11) |
| „Weiter“ | Tipp | Halbblatt | Halbblatt schließt, „Ende der Rückkehr“ |
| Halbblatt | Wischen nach unten | Halbblatt | wie „Weiter“ |
| Halbblatt (Griff oder Kopf) | Ziehen nach oben | Halbblatt | folgt 1:1; Loslassen über 30 % Zusatzhöhe oder Wischen nach oben öffnet Logbuch „Neu“, sonst Rückfedern 200 ms |
| Tastatur | Escape | Halbblatt, Logbuch | schließt (wie „Weiter“ bzw. Griff nach unten) |
| Ergebniskarte | Tipp | Halbblatt, Logbuch | Karte zeigt die Bahn; Tipp auf die zitierte Kerbe öffnet die Karten der Linie (Nachweis) |
| Abrechnungs-, Ereignis-, KI-Zeile | Tipp | Halbblatt, Logbuch | keine Wirkung, kein Druckzustand (16 Regel 19) |
| „Neu | Alle“ | Tipp | Logbuch | Filter wechselt, Antwort höchstens 100 ms, ohne Animation |
| Logbuch (Griff) | Ziehen oder Wischen nach unten | Logbuch | schließt; mit `aus_rueckkehr` folgt „Ende der Rückkehr“ |
| Hinweisband | Tipp | alle außer Lauf | öffnet das Menü Spielstand (17); im Lauf keine Wirkung (ZR-UX-E7) |

---

## Data Requirements

| Daten | Quelle | Wofür |
|---|---|---|
| Zielzeit, Spielzeit des geladenen Stands, Kern-Zustand (Öffnen, Live), gerechnete Zeit | `LesesichtPort.kern_status()` | Gesamtzeit, Lauf-Ende, Warten, Aufholen-Pille |
| Ereignisstrom (6 Werte je Eintrag) | `EreignisstromPort.entnehmen(max_n)` | Ankunftspunkte (Besitzer 1), Klammern, Stichtags-Marken (Besitzer 1) |
| Logbuch-Zusammenfassungen | `LesesichtPort` nach ADR-0007-Nachtrag (Entwurf 2026-12-21, offen) | Abrechnungs-, Ereignis-, KI-Zeilen |
| Ergebniskarten, „Nachweis wird gerechnet“, Fensterzahl | Lesesicht Nachweis | Block NACHWEIS, Unterzeile |
| „Beendet“ ohne `ereignis_ende` | Lesesicht Ereignisse (klein) | Ausnahme-Zeile (16 UI) |
| Namen von Häfen, Regionen, KI-Reedereien | Weltdaten, Lesesicht KI-Reederei | Zeilentexte |
| `logbuch` (Zeilen, `gesehen_bis_s`, `neu_ab_s`, Kennzeichen „verworfen“) | eigener Abschnitt | Kopf „Seit …“, Filter „Neu“, erste Zeile „Ältere Einträge …“ |
| Status „nicht gesichert“ | Spielstand über 17 | nur Hinweisband |
| Reduzierte Bewegung | Feld „Bewegung reduzieren“ (Geräte-Einstellungen, ADR-0007 §8) | Lauf entfällt |

---

## Events Fired

| Ereignis | An | Wann |
|---|---|---|
| `abonnieren(zeitraffer_us)` | Kern | Lauf-Beginn |
| `t_lauf_melden(t_lauf)` | Kern | jedes Bild im Lauf |
| `abmelden()` | Kern | Tipp, Leertaste, Escape, reduzierte Bewegung, Lauf-Ende |
| „Lauf“ / gezeigte Zeit / „Ende“ | Karte (15) | Lauf-Beginn / jedes Bild / Lauf-Ende bzw. Live ohne Lauf |
| Oberkante des Halbblatts | Karte (15) | bei jeder Höhenänderung (Auto-Versatz, 15 Regel 7) |
| „Ende der Rückkehr“ | Entscheidungs-Oberfläche (17) | genau einmal je Besuch: „Weiter“, Wischen, Escape, Schließen des Logbuchs mit `aus_rueckkehr`, oder ohne Halbblatt nach der Einsetz-Folge |
| Abschnitt `logbuch` | Spielstand (`EigenabschnittQuelle`) | bei jedem Sichern |
| Ansage über Live-Region | Vorleser | einmal je Lauf |

Kein Ereignis dieser Oberflächen ist ein Kommando (16 Regel 19, ADR-0005 Nicht-Sender).

---

## Transitions & Animations

| Übergang | Dauer, Kurve | Reduzierte Bewegung |
|---|---|---|
| Streifen herein bei Lauf-Beginn | 150 ms ease-out, zugleich staucht die Karte | entfällt |
| Läufer | linear, Bildrate des Geräts; kein Sprung über mehr als 2 Zeitstriche zwischen zwei Bildern | entfällt |
| Zeichen erreicht | 0 ms | entfällt |
| Pille „Netz holt auf …“ | 150 ms Deckkraft | 0 ms |
| Streifen hinaus (Ende oder Tipp) | 150 ms ease-in; bei Tipp Beginn im nächsten Bild | 0 ms |
| Decke Aufholen | 150 ms | 0 ms |
| Halbblatt hoch / zu | 250 ms ease-out / 200 ms ease-in | 0 ms |
| Halbblatt zum Logbuch | folgt dem Finger, dann 200 ms ease-out auf 91 (ZR-UX-E8) | 0 ms |
| Filterwechsel, neue Zeilen | 0 ms | – |
| Logbuch schließt bei „Öffnen“ | 0 ms | 0 ms |

Quelle: 16 Visual/Audio Requirements, Game Feel; `interaction-patterns.md` Animation Standards.

---

## Input Method Completeness Checklist

- [x] Touch: jede Aktion mit einem Finger (Tipp, Ziehen, Wischen).
- [x] Tastatur im Web: Lauf beenden (Leertaste, Escape), Halbblatt und Logbuch schließen (Escape). Filter und Ergebniskarten über den Fokus-Weg aus `hauptbildschirm.md` (Tab, Enter).
- [x] Keine Mehrfinger-Geste nötig; Zoomen im Lauf ist wirkungslos, nicht verlangt.
- [x] Maus im Desktop-Web: Klick wie Tipp, Mausrad scrollt die Listen.
- [ ] Gamepad: nicht unterstützt (Projekt-Plattform).

---

## Accessibility

Stufe Standard, Touch-Zuschnitt (`design/accessibility-requirements.md`).

- **Vorleser im Lauf:** einmal über `accessibility_live` „Zeitraffer, 14 Stunden. Tippen zum Beenden.“; Zeichen im Streifen werden nicht einzeln gelesen (16 UI). Bei Warten keine weitere Ansage; die Pille „Netz holt auf …“ wird höchstens einmal gesagt.
- **Rückkehr und Logbuch:** Liste in Reihenfolge; Glyphen als Wort („Abrechnung“, „Ereignis“, „Nachweis“, „Mitbewerber“, „Ältere Einträge nicht gehalten“).
- **Kontrast:** Streifen Petrol auf Knochenweiß 10,51:1; Zeit Knochen-Zwei 5,25:1; Text Knochenweiß 7,51:1 (16 Visual).
- **Farbfehlsicht und Graustufen:** Eintragsarten nur über die Form der Glyphe unterscheidbar; kein Farbcode (16 AC-36).
- **Tippziele:** Zeilen 48 dp, „Weiter“ 44 dp hoch volle Breite, Segment 36 dp mit Treffer 44 dp.
- **Reduzierte Bewegung:** Lauf und Streifen entfallen, alle Fahrten 0 ms.
- **Schriftskalierung:** Zeilen wachsen in der Höhe, Ereignistexte brechen um und werden nicht gekürzt; das Halbblatt bleibt bei 380 dp und scrollt.
- **Verbote:** kein Prozentzeichen, kein Tageszähler, keine Quote, keine Serie (16 AC-33).

---

## Localization Considerations

- Alle Texte über Sprachschlüssel `zr.*`; Wortlaute aus 16 UI Requirements.
- Wochentag-Kürzel und Uhrzeit nach Spielformat („Di 03:00“), in der Ortszeit des Geräts (GDD UI Requirements). Das Etikett ist für „Mi 23:59“ bei 12 dp fett bemessen (rund 62 dp); längere Kürzel anderer Sprachen wachsen nach rechts in die Karte.
- Gesamtzeit im Streifen höchstens 5 Zeichen („40 T“, „14 h“, „42 min“ wird zu „42 m“); bei längeren Einheiten anderer Sprachen gilt die Kurzform.
- Geldformat nach Wirtschaft und Abrechnung, echtes Minuszeichen U+2212.
- Zeitspalte: in Tagesgruppen 44 dp („03:00“), im Halbblatt ohne Tagesköpfe 64 dp („Mo 21:40“).

---

## Acceptance Criteria

- [ ] **ZR-UX-1 (Lauf)** Bei 14 h Abwesenheit und 50 % des Laufs ist der Streifen 56 dp breit, zeigt „14 h“ oben unter `safe_o`, das Etikett hängt an der Zunge rechts vom Streifen, Ankunftspunkte stehen nur über dem Läufer, und außer Gesamtzeit und Etikett steht kein Text im Streifen (16 AC-16).
- [ ] **ZR-UX-2 (Richtung)** Die Abfahrtszeit liegt oben (y 88), die Zielzeit unten (y 810); der Läufer bewegt sich nur nach unten.
- [ ] **ZR-UX-3 (Warten)** Hält der Läufer, ist der Teil darunter mit 18 % Petrol-Tief getönt, und nach `warte_hinweis_ms` steht die Pille „Netz holt auf …“ mit Unterkante 16 dp über `safe_u`.
- [ ] **ZR-UX-4 (Abbruch)** Ein Tipp auf Karte oder Streifen, die Leertaste oder Escape lässt den Streifen im nächsten Bild hinausfahren; vor Live folgt Aufholen mit zwei Weltzeiten und ohne Prozentzahl.
- [ ] **ZR-UX-5 (Halbblatt)** Mit 30 Einträgen ist das Halbblatt höchstens 380 dp hoch, die Liste scrollt, „Weiter“ bleibt sichtbar, Ziehen über 30 % Zusatzhöhe öffnet das Logbuch mit „Neu“ (16 AC-21).
- [ ] **ZR-UX-6 (Ende der Rückkehr)** „Weiter“, Wischen nach unten, Escape und das Schließen eines Logbuchs mit `aus_rueckkehr` senden „Ende der Rückkehr“ genau einmal je Besuch, höchstens 100 ms nach der Geste.
- [ ] **ZR-UX-7 (Logbuch)** „Alle“ öffnet am Ende; der neueste Eintrag ist ohne Scrollen sichtbar; Oberkante 91; Filterwechsel ohne Animation (16 AC-23).
- [ ] **ZR-UX-8 (Nur lesen)** Ein Tipp auf eine Abrechnungs-, Ereignis- oder KI-Zeile zeigt keinen Druckzustand und keine Wirkung (16 AC-26).
- [ ] **ZR-UX-9 (Hinweisband)** Bei „nicht gesichert“ steht das Hinweisband über Halbblatt und Logbuch; deren Köpfe tragen keine Pille (16 AC-27).
- [ ] **ZR-UX-10 (Graustufen)** In Graustufen sind die vier Glyphen und die Lochungspunkte unterscheidbar (16 AC-36).
- [ ] **ZR-UX-11 (Reduzierte Bewegung)** Kein Bild zeigt den Streifen; Halbblatt erscheint ohne Fahrt (16 AC-15).
- [ ] **ZR-UX-12 (Neue Welt)** Von „Reederei gründen“ bis zum Ende der Eröffnung zeigt kein Bild den Streifen, die Pille „Netz holt auf …“ oder das Halbblatt (16 AC-2).

QA-Screenshots nach 16 Visual: `zr-lauf.png`, `zr-warten.png`, `zr-aufholen.png`, `zr-rueckkehr.png`, `zr-rueckkehr-gerechnet.png`, `zr-logbuch-alle.png`, `zr-40-tage.png`, `zr-graustufen.png`.

---

## Mockups

| Datei | Zustand |
|---|---|
| `design/ux/mockups/zeitraffer-1-lauf.png` | Lauf, Läufer bei Di 06:40, mit Ankünften, Klammer, Stichtags-Marke |
| `design/ux/mockups/zeitraffer-2-warten.png` | Warten mit Pille |
| `design/ux/mockups/zeitraffer-3-aufholen.png` | Aufholen |
| `design/ux/mockups/zeitraffer-4-rueckkehr.png` | Rückkehr-Halbblatt |
| `design/ux/mockups/zeitraffer-5-logbuch-alle.png` | Logbuch „Alle“ mit „Ältere Einträge nicht gehalten“ |
| `design/ux/mockups/zeitraffer-6-logbuch-neu-leer.png` | Logbuch „Neu“ leer, Hinweisband „Nicht gesichert“ |
| `design/ux/mockups/zeitraffer-7-lauf-40-tage.png` | Lauf nach 40 Tagen |
| `design/ux/mockups/zeitraffer-uebersicht.png` | alle Zustände |

Quelle der Bilder: `design/ux/mockups/zeitraffer.html` (nutzt `mockup-base.css` und `mockup-base.js`). Schrift ist Platzhalter.

---

## Entscheidungen des Entwurfs (ohne Rückfrage, Freigabe offen)

| ID | Entscheidung | Begründung | Alternative |
|---|---|---|---|
| ZR-UX-E1 | Zeitachse von y 88 bis y 810, linear, nach unten | 16 Game Feel „von oben nach unten“; volle Höhe ohne Statuszeile und Safe Area | Achse über die ganze Höhe 0–844 (Zeichen unter der Statuszeile schlecht lesbar) |
| ZR-UX-E2 | Feste Spalten im Streifen: Striche links, Ankünfte Mitte, Klammern rechts vor der Lochung | Zeichen überdecken sich nicht; zwei Klammer-Spuren passen (Ereignisse (klein)) | alle Zeichen in einer Spalte |
| ZR-UX-E3 | Etikett an der Zunge in der Karte, nicht im Streifen | 16 Visual: Etikett Petrol auf Knochenweiß an der Zunge; im 56-dp-Streifen ist „Mi 23:59“ zu eng | Etikett zweizeilig im Streifen |
| ZR-UX-E4 | Pille „Netz holt auf …“ mittig über dem Kartenteil | Blick bleibt beim Netz; Streifen bleibt textfrei | mittig über der ganzen Breite |
| ZR-UX-E5 | Logbuch-Oberkante 91 | Hinweisband (17) bleibt sichtbar und tippbar (16 Regel 20) | Oberkante `safe_o` 47 mit Band im Sheet |
| ZR-UX-E6 | Escape im Aufholen ohne Wirkung | Aufholen ist schon das Ende des Laufs; es gibt nichts zu schließen | Escape springt zum Schlussbild (nicht möglich vor Live) |
| ZR-UX-E7 | Hinweisband im Lauf ohne Wirkung | 16 Regel 8: im Lauf keine andere Eingabe | Tipp öffnet das Menü Spielstand und beendet den Lauf |
| ZR-UX-E8 | Halbblatt zum Logbuch: 200 ms auf Oberkante 91 | gleiche Dauer wie Rückfedern; keine neue Kurve | 250 ms wie Hochfahren |

---

## Open Questions

- **ZR-UX-OQ-1** Leseweg der Logbuch-Zusammenfassungen: hängt am ADR-0007-Nachtrag (Entwurf 2026-12-21, Freigabe durch den Nutzer offen). Diese Spec setzt nur voraus, dass die Zeilen aus dem Kern kommen.
- **ZR-UX-OQ-2** Ob der Web-Build die Systemeinstellung „Bewegung reduzieren“ liest, ist offen (16 Open Questions); bis dahin gilt das Feld der Geräte-Einstellungen.
- **ZR-UX-OQ-3** Dichte der Ankunftspunkte bei langer Abwesenheit: F4 fasst zusammen; ob über 28 Tagen überhaupt Punkte erscheinen, ist im Mockup 7 offen gelassen. Empfehlung: nach F4 zeichnen, am Gerät prüfen.
- **ZR-UX-OQ-4** Wirkung eines Tipps auf eine Pille der Leiste, wenn nach „Ende der Rückkehr“ noch die Nachweis-Folge läuft (`hauptbildschirm.md`, HB-OQ-11); gehört 17.
- **ZR-UX-OQ-5** Schrift: Platzhalter, bis Art Bible Abschnitt 7 entschieden ist. Das Etikett ist auf 12 dp fett bemessen.
