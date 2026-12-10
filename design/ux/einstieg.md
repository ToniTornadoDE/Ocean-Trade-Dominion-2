# UX Spec: Einstieg

> **Status**: In Design
> **Author**: Nutzer + Claude (`/ux-design`, `ux-designer`-Linse; Lean-Modus)
> **Last Updated**: 2026-12-10 (Entscheidung des Nutzers 2026-12-10: Empfehlungen zu EI-UX-OQ-1, -2, -4, -5, -6 und -7 übernommen; T2-1 je Art ein ganzer Satz, Textkarte in T2-2 deckt die Knopfzeile des Sheets, T2-2-Text „so wirkt“, Titel „Deine Reederei“, Namensfeld als Ausnahme nach E7 mit Maßen des Gründungsblatts, ohne Speicher kein Schritt 6; Nachzüge in 19, 18 und 17); zuvor 2026-12-10 (Entwurf; schließt nach Freigabe OQ-PJ-6 in `design/player-journey.md`)
> **Journey Phase(s)**: Phase 1 „Erster Kontakt“ (Besuch 1, Tag 0: Installationsanleitung, Gründungsblatt, Einstieg Teil 1) und Beginn von Phase 3 „Erste Meisterschaft“ (Einstieg Teil 2 beim ersten echten Brennpunkt) (`design/player-journey.md`, Phasen 1 und 3, Critical Moments)
> **Platform Target**: wie `design/ux/hauptbildschirm.md`: Web-Export (Godot 4.7.2) für iPhone Safari, Tab und Home-Screen-App; nur Hochformat; nur Touch mit einem Finger
> **Template**: UX Spec
> **Quellen**: `design/gdd/einstieg.md` (19), `design/gdd/reederei-identitaet.md` (18), `design/gdd/entscheidungs-oberflaeche.md` (17), `design/gdd/spielstand.md` (S), `design/gdd/karte-und-netzdarstellung.md` (15), `design/player-journey.md`, `design/accessibility-requirements.md`, `design/art/art-bible.md` Abschnitte 2 bis 4, `design/registry/entities.yaml`
> **Mockups**: `design/ux/mockups/einstieg-block1.png` (Laden, Anleitung, Gründungsblatt mit den Maßen vom 2026-12-10), `einstieg-block2.png` (Teil 1), `einstieg-block3.png` (Teil 2, Variante A nach Entscheidung des Nutzers 2026-12-10, T2-1 für die Art Engpass). Bei Abweichungen gelten Wireframes und Tabellen dieser Spec
> **Baut auf**: `design/ux/hauptbildschirm.md` (Leiste, Zonen, Schriftrollen, Hinweisband, Hervorhebung), `design/ux/brennpunkt.md` (Brennpunkt-Sheet, Prognose-Zeile, Feldhöhe), `design/ux/spielstand.md` (Menü Spielstand, Sheet „Speichern nicht möglich“, Umzug), `design/ux/interaction-patterns.md` (R1, R4, E6, E7, L1, L3)

Diese Spec deckt die Bildschirme von Einstieg ab: Ladebildschirm, Installationsanleitung (beim Start und aus dem Menü Spielstand), Meldebildschirm und Uhr-Rückfrage in ihrer Form, die Textkarte mit Schrittanzeige und Ziel-Hervorhebung für Teil 1 und Teil 2 sowie den Platz des Gründungsblatts im Ablauf (19, UI Requirements). Das Gründungsblatt selbst gehört Reederei-Identität; diese Spec zeigt es nur im Ablauf des Einstiegs. Ablauf, Bedingungen und Zustände gehören dem GDD; diese Spec legt Texte, Form, Ort und Maße fest (19 Regel 7: „Texte sind vorläufig und gehören in die UX-Spezifikation“).

**Kennzeichnung.** „Spec-Entscheidung“ heißt: Das GDD lässt die Frage offen, diese Spec entscheidet sie und nennt den Grund. Wo die Spec dem GDD widersprechen müsste, steht stattdessen eine Open Question mit Empfehlung.

---

## Purpose & Player Need

**Installationsanleitung.** Der Spieler öffnet das Spiel zum ersten Mal, meist im Safari-Tab (`player-journey.md`, Phase 1). Er muss erfahren, dass sein Stand nur in der App dauerhaft sicher ist, und wie er sie installiert. Ein Install-Knopf ist auf iOS nicht möglich (19 Regel 3). Ohne die Anleitung bleibt er im Tab, und Safari kann den Stand löschen, ohne dass ein Hinweis möglich ist (`player-journey.md`, Critical Moments; 19 Edge Cases).

**Gründungsblatt im Ablauf.** Der Spieler gibt seiner Reederei Name und Hausfarbe; der Heimathafen ist im MVP fest Hamburg (18 Summary). Es ist die einzige Abfrage des Einstiegs (19 Overview). Emotionaler Kern: „Das ist meine Reederei.“ (`player-journey.md`, Critical Moments).

**Textkarte, Teil 1.** Der Spieler fragt: *„Was ist das hier, und muss ich mich jetzt um etwas kümmern?“* (`player-journey.md`, Phase 1). Ein Lotse zeigt in 5 Schritten (im Tab 6, im Tab ohne Speicher 5) Heimathafen, Startlinie, Küstenfrachter, wartende Fracht und Leiste (19 Regel 7). Danach muss der Spieler mindestens sagen können, wofür Frachtpunkte und die Pille „Brennpunkte“ stehen (19 AC-24).

**Textkarte, Teil 2.** Beim ersten echten Brennpunkt fragt der Spieler: *„Was hilft hier, und was würde es bringen?“* (`player-journey.md`, Phase 3; `brennpunkt.md`). Der Lotse zeigt die Marke und die Prognose-Zeile und lässt dann los: Der Spieler wählt selbst oder schließt (19 Regeln 10, 11).

Gefühl über alle Bildschirme: ein Lotse, der zeigt und wartet; nichts drängt, nichts läuft von allein weiter (19 Game Feel).

---

## Player Context on Arrival

- **Ladebildschirm:** bei jedem Start, vor allem anderen (19 Regel 1).
- **Installationsanleitung:** Erster Start im Tab, Speicher leer (19 Regel 2, L3); oder später im Tab über Menü Spielstand → „In die App umziehen“ (19 Regel 3; `spielstand.md`, Navigation). Stimmung: neugierig und vorsichtig skeptisch; der Spieler kennt mobile Reedereispiele mit Timern (`player-journey.md`, Phase 1).
- **Gründungsblatt:** direkt nach der Anleitung („Im Browser probieren“) oder beim ersten Start in der App (L2), nach L10 ohne Speicher, oder aus der Meldung über „Neue Welt“ (19 Regel 2; 18 Regel 2).
- **Teil 1:** direkt nach dem Abgleiten des Gründungsblatts, wenn `teil1_fertig` false ist (19 Regel 4); später auch beim ersten Eintritt in Ruhe nach einem Abbruch (19 Edge Cases) oder über Kontor → „Einstieg wiederholen“ (19 Regel 13). Der Spieler sieht die Startlinie schon in seiner Hausfarbe (18 Visual).
- **Teil 2:** frühestens im Besuch nach der Gründung, vielleicht erst Tage später (19 OQ-4; `player-journey.md`, OQ-PJ-1). Der Spieler kommt aus Lauf, Rückkehr und Folge (16, 17 Regel 18) und ist in Ruhe. Stimmung: aufmerksam, „zum ersten Mal klemmt etwas“ (`player-journey.md`, Phase 3).
- **Freiwillig oder geschickt:** Alles außer „Einstieg wiederholen“ kommt von selbst. Jeder Schritt außer T2-2 lässt sich überspringen (19 Regeln 5, 10).

---

## Navigation Position

Einstieg ist die Ablaufsteuerung vor und über dem Hauptbildschirm; er hat keine eigene Ebene im Stapel von 17 (19 Overview).

- Start: **Ladebildschirm** → genau ein Bildschirm nach 19 Regel 2: Karte (L1), **Gründungsblatt** (L2, L10 nach dem Sheet „Speichern nicht möglich“), **Installationsanleitung** (L3), **Meldebildschirm** (L4 bis L7), **Uhr-Rückfrage** (L8, L9).
- **Installationsanleitung** → „Im Browser probieren“ → **Gründungsblatt** → **Teil 1** → Ruhe (Hauptbildschirm).
- Ruhe → (Bedingung 19 Regel 9) → **Teil 2**: T2-1 über der Karte → Brennpunkt-Sheet als Ebene 1 mit T2-2 → Sheet bleibt offen.
- Kontor → „Einstieg wiederholen“ → Stapel schließt → **Teil 1** ab Schritt 1 → ggf. **Teil 2** (19 Regel 13).
- Menü Spielstand (nur Tab) → „In die App umziehen“ → **Installationsanleitung, Variante Menü** als Ebene 2 (Spec-Entscheidung: rückt nach 17 Regel 5 nach wie jeder Menü-Eintrag; `spielstand.md`, Navigation).

---

## Entry & Exit Points

**Eingänge**

| Von | Auslöser | Bildschirm | Quelle |
| ---- | ---- | ---- | ---- |
| Start der App oder des Tabs | Öffnen, Neuladen | Ladebildschirm | 19 Regel 1 |
| Ladebildschirm | Ergebnis L3 (leer, Tab) | Installationsanleitung, Variante Start | 19 Regel 2 |
| Ladebildschirm | L2 (leer, App) | Gründungsblatt mit „Spielstand importieren“, ohne „Abbrechen“ | 19 Regel 2; 18 Regel 2 |
| Ladebildschirm | L10 (IndexedDB fehlt) | Sheet „Speichern nicht möglich“ (`spielstand.md`, SP4), dann Gründungsblatt | 19 Regel 2 |
| Installationsanleitung | „Im Browser probieren“ | Gründungsblatt | 19 Regel 3 |
| Gründungsblatt | Bestätigung beider Plätze, Kern Live, Blatt abgeglitten | Teil 1, Schritt 1 (wenn `teil1_fertig` false) | 19 Regel 4 |
| Ruhe | Bedingung 19 Regel 9 an einem der vier Prüfzeitpunkte | Teil 2, T2-1 | 19 Regel 9 |
| Ruhe (erster Eintritt) | gültiger Stand mit `teil1_fertig` false | Teil 1, Schritt 1 | 19 Edge Cases |
| Kontor | „Einstieg wiederholen“ | Teil 1, Schritt 1 | 19 Regel 13 |
| Menü Spielstand (Tab) | „In die App umziehen“ | Installationsanleitung, Variante Menü | 19 Regel 3; `spielstand.md` |

**Ausgänge**

| Von | Nach | Auslöser | Hinweis |
| ---- | ---- | ---- | ---- |
| Installationsanleitung (Start) | Gründungsblatt | „Im Browser probieren“ | einziger Knopf (19 Regel 3) |
| Installationsanleitung (Start) | Home-Bildschirm von iOS | Spieler folgt den drei Schritten | das Spiel sieht das nicht; die App startet mit leerem Speicher (L2) |
| Installationsanleitung (Menü) | Export (`spielstand.md`) | „Exportieren“ | Export als Ebene 2; „‹ Zurück“ führt zur Anleitung |
| Installationsanleitung (Menü) | Menü Spielstand | „Schließen“ oder „‹ Zurück“ | nichts geschrieben |
| Gründungsblatt | Import-Sheet (S Regel 16) | „Spielstand importieren“ | Abbrechen führt zurück aufs Blatt (19 Edge Cases) |
| Teil 1 | Ruhe | „Los geht’s“ oder „Überspringen“ | **setzt `teil1_fertig` true** (19 Regel 8) |
| T2-1 | Brennpunkt-Sheet mit T2-2 | „Weiter ›“ | Sheet ersetzt den Stapel (19 Regel 10) |
| T2-1 | Ruhe | „Überspringen“ | **setzt `teil2_fertig` true** (19 Regel 11) |
| T2-2 | Brennpunkt-Sheet, volle Kontrolle | „Verstanden“ | **setzt `teil2_fertig` true**; Sheet bleibt offen (19 Regel 11) |

Einstieg sendet nie ein Kommando an den Kern (19 Regel 6). Unumkehrbar ist für den Spieler nichts: Die Fortschrittswerte lassen sich über „Einstieg wiederholen“ wieder abspielen (19 Regel 13).

---

## Layout Specification

Referenz 390 × 844 dp (Safe Area 47/34). Weitere Fixtures: iPhone SE 375 × 667 (20/0), klein 320 × 568 (20/0) (`hauptbildschirm.md`, Layout Zones). Schriftrollen wie `hauptbildschirm.md`: Titel 17 dp, Feld 15 dp, Nebentext 13 dp, Zeilenhöhe 1,3; die Textkarte entspricht der Rolle Feld (19 Visual/Audio: „Text 15 sp, Titel fett“; `hauptbildschirm.md`, Schriftrollen). Schrift im Mockup: Liberation Sans als Platzhalter (HB-OQ-3).

Feste Maße aus der Registry und den Specs, auf die diese Spec rechnet:

| Name | REF | SE | 320 × 568 | Quelle |
| ---- | ---- | ---- | ---- | ---- |
| `rand_ui` | 16 | 16 | 16 | `entities.yaml` |
| `daumen_oben` ohne Felder (Drittel) | 555,7 | 451,3 | 385,3 | `spielstand.md`, Layout Zones |
| Oberkante Leiste (`H − leiste_gesamt`) | 738 | 595 | 496 | `hauptbildschirm.md` |
| `sheet_min` | 240 | 240 | 240 | `entities.yaml` |
| Hinweisband | 47–79, Treffer bis 91 | 20–52 | 20–52 | `hauptbildschirm.md` |

### ASCII Wireframe

**1 · Ladebildschirm (alle Fixtures)**

```text
y=0    ┌──────────────────────────────────────┐
       │                                      │  Petrol-Grund #0C3440, ganzflächig
       │                                      │
y≈422  │          L I N I E N W E R K         │  Schriftzug mittig, Knochenweiß,
       │                                      │  gesperrt gesetzt
       │                                      │  kein Bedienelement, keine Bewegung
y=844  └──────────────────────────────────────┘
```

Hinweisbänder von Spielstand dürfen über dem Ladebildschirm stehen (19 Regel 1). Schriftzug: Spec-Entscheidung 28 dp halbfett, Laufweite +15 %, Mittelpunkt in der Bildmitte (19 Visual/Audio nennt nur „gesperrt gesetzt“).

**2 · Installationsanleitung, Variante Start (Tab, leer; REF)**

```text
y=0    ┌──────────────────────────────────────┐
       │ 9:41                          ●●● ▮  │  Safe Area oben (47)
       │          L I N I E N W E R K         │  Ladebildschirm bleibt dahinter
y≈470  │╭────────────────────────────────────╮│  sheet_oben (Richtwert, Kopf misst)
       ││ Linienwerk installieren             ││  Titelzeile 44, kein Griff
       ││ Dein Spielstand ist nur in der App  ││  Lesezeile, Rolle Feld
       ││ dauerhaft sicher.                   ││
       ││ (1) Tippe auf das Teilen-Symbol [⍐].││  Schritt 44, Ziffer im Kreis 24
       ││ (2) Wähle „Zum Home-Bildschirm“.    ││  Schritt 44
       ││ (3) Öffne Linienwerk vom            ││  Schritt 44 (bricht um)
       ││     Home-Bildschirm.                ││
       ││ Im Browser bleibt dein Stand        ││  Lesezeile, Rolle Nebentext,
       ││ womöglich nur einige Tage.          ││  Knochen-Zwei
y=555,7││- - - - - - - - - - - - - - - - - - -││  daumen_oben
y=746  ││ ╭─────────────────────────────────╮ ││
       ││ │       Im Browser probieren      │ ││  Umriss-Knopf 48, volle Breite
y=794  ││ ╰─────────────────────────────────╯ ││  rand_unten 16
y=810  │╰────────────────────────────────────╯│
y=844  └──────────────────────────────────────┘  Safe Area unten (34)
```

**2b · Installationsanleitung, Variante Menü (Tab, Ebene 2; REF)**

```text
y≈420  ╭─────────────── ═══ ──────────────────╮  sheet_oben; Griff 12
       │ ‹ Zurück  Linienwerk installieren    │  Titelzeile 44
       │ Dein Spielstand ist nur in der App   │
       │ dauerhaft sicher.                    │
       │ Exportiere zuerst deinen Stand. In   │  Lesezeile Export-Hinweis
       │ der App holst du ihn mit „Spielstand │  (Spec-Entscheidung)
       │ importieren“ zurück.                 │
       │ (1) Tippe auf das Teilen-Symbol [⍐]. │
       │ (2) Wähle „Zum Home-Bildschirm“.     │
       │ (3) Öffne Linienwerk vom Home-Bild.. │  bricht um, nie gekürzt
y=555,7│- - - - - - - - - - - - - - - - - - - │  daumen_oben
y=746  │ ╭──────────────╮ ╭────────────────╮  │
       │ │  Schließen   │ │  Exportieren   │  │  Knopfzeile E6: sekundär links,
y=794  │ ╰──────────────╯ ╰────────────────╯  │  primär rechts
y=810  ╰──────────────────────────────────────╯
```

**3 · Gründungsblatt im Ablauf (erster Start, leer; REF)** — Form und Inhalt gehören 18; hier nur, wie es im Einstieg erscheint, mit den Maßen aus Layout Zones (Entscheidung des Nutzers 2026-12-10, EI-UX-OQ-5).

```text
y=0    ┌──────────────────────────────────────┐
       │ (!) Probe im Browser · …           › │  nur im Tab: Band (über der Abdeckung)
       │   Karte, Abdeckung 82 %              │
       │      ◜ Hamburg ◝                     │  offener Führungsring um Hamburg
y=439  │╭────────────────────────────────────╮│  Blatt Knochenweiß, Petrol-Text
       ││ Deine Reederei                      ││  Titelzeile 44 (Titel nach 18)
y=483  ││ ╭───────────────────────────╮ 0 / 24││  Namensfeld 48, Platzhalter „Name der
       ││ │ Name der Reederei         │       ││  Reederei“, Zähler; über daumen_oben:
y=531  ││ ╰───────────────────────────╯       ││  Ausnahme nach E7 (Tastatur)
y=539  ││ Gib deiner Reederei einen Namen.    ││  Hinweiszeile 24 (erst nach Antippen)
y=555,7││- - - - - - - - - - - - - - - - - - -││  daumen_oben (Drittel)
y=563  ││ Hausfarbe: Minze                    ││  Lesezeile 24
y=587  ││ (✓)( )( )( )( )( )( )               ││  7 Tupfen 40, Treffer je 48 × 48
y=635  ││ Heimathafen: Hamburg                ││  Lesezeile 24
y=659  ││ Name und Farbe gelten für diese Welt││  Satz zur Endgültigkeit, 2 Zeilen
       ││ und lassen sich später nicht ändern.││
y=710  ││ ╭─────────────────────────────────╮ ││
       ││ │        Reederei gründen         │ ││  Primärknopf 48 volle Breite,
y=758  ││ ╰─────────────────────────────────╯ ││  gesperrt 40 %, bis der Name gilt
y=766  ││       Spielstand importieren        ││  Link-Zeile 44 (nur bei leerem Speicher)
y=810  │╰────────────────────────────────────╯│
y=844  └──────────────────────────────────────┘
```

Auf 320 × 568 stehen die Tupfen in zwei Reihen (4 + 3), weil 7 × 48 = 336 dp nicht in 320 − 2 · `rand_ui` = 288 dp passen (Spec-Entscheidung; 18 UI Requirements verlangt 48 × 48 dp je Tupfen). Auf SE und 320 × 568 liegt `daumen_oben` des Blatts höher als das Drittel (Layout Zones, Gründungsblatt).

**4 · Textkarte, Teil 1, Schritt 4 „Wartende Fracht“ (Tab, REF)**

```text
y=0    ┌──────────────────────────────────────┐
       │ 9:41                          ●●● ▮  │
y=47   │ ╭──────────────────────────────────╮ │
       │ │ (!) Probe im Browser · …       › │ │  Band über der Abdeckung, ohne Wirkung
y=79   │ ╰──────────────────────────────────╯ │
       │░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░│  Abdeckung Petrol-Grund 82 %
       │░░░░░░░░░░ ◜ ●●● ◝ ░░░░░░░░░░░░░░░░░░░│  offener Ring (Oval) um die
       │░░░░░░░░░░ ◟ Hamburg ░░░░░░░░░░░░░░░░░│  Frachtpunkte, Lücke 60° oben rechts,
       │░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░│  6 dp Abstand; Element freigestellt
       │░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░│
y=575  │ ╭──────────────────────────────────╮ │  Textkarte Knochenweiß, Radius 12
       │ │ Wartende Fracht            4 / 6 │ │  Titel 15 fett · Schrittanzeige 13
       │ │ Hier wartet Fracht. Jeder Punkt  │ │  Text 15, Petrol
       │ │ steht für 120 TEU.               │ │
y=666  │ │ ╭────────────╮  ╭──────────────╮ │ │
       │ │ │Überspringen│  │   Weiter ›   │ │ │  Knopfzeile 48: Text-Knopf links,
y=714  │ │ ╰────────────╯  ╰──────────────╯ │ │  Petrol-Pille rechts
y=730  │ ╰──────────────────────────────────╯ │  8 dp über der Leiste
y=738  ├──────────────────────────────────────┤  Leiste liegt über der Abdeckung
       │ ╭───────────╮ ╭──────────╮ ╭────────╮│  (19 Visual/Audio); Tipps ohne
       │ │Brennpunkte│ │  Kontor  │ │  Nah   ││  Wirkung (19 Regel 6)
y=810  │ ╰───────────╯ ╰──────────╯ ╰────────╯│
y=844  └──────────────────────────────────────┘
```

**4b · Textkarte, Teil 1, Schritt 5 „Leiste“ (App, REF)**

```text
y=575  │ ╭──────────────────────────────────╮ │
       │ │ Leiste                     5 / 5 │ │
       │ │ Braucht dich das Netz, zeigt es  │ │
       │ │ hier Brennpunkte. Im Kontor:     │ │
       │ │ Kasse 100 000 und Spielstand.    │ │  3 Zeilen → Karte beginnt bei 555
y=666  │ │ ╭────────────╮  ╭──────────────╮ │ │
       │ │ │Überspringen│  │  Los geht’s  │ │ │  Schlusswort statt „Weiter ›“
y=730  │ ╰──────────────────────────────────╯ │
y=734  │ ┏━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━┓│  Hervorhebung von 17: geschlossener
       │ ┃╭───────────╮ ╭──────────╮ ╭──────╮┃│  Umriss Knochenweiß 2 dp, 4 dp Abstand
       │ ┃│Brennpunkte│ │  Kontor  │ │ Nah  │┃│  um die Pillenreihe, Radius 26
       │ ┗━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━┛│
y=844  └──────────────────────────────────────┘
```

Bei drei Textzeilen ist die Karte 175 dp hoch (Oberkante 555); damit 4 dp Luft zur Hervorhebung bleiben, rückt die Hervorhebung nicht, sondern die Textkarte endet 8 dp über der Leiste und der Umriss liegt in diesen 8 dp (Spec-Entscheidung: Abstand Umriss–Pille 4 dp, Linie 2 dp, 2 dp Luft zur Karte).

**5 · Teil 2, T2-1 „Marke“ (REF, Art Engpass)**

```text
       │░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░│  Abdeckung 82 %
       │░░░░░░░░░ ◜ ◆ ◝ Rotterdam ░░░░░░░░░░░░│  Marke in Zinnober (echt), offener
       │░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░│  Ring Knochenweiß, Kreis
y=575  │ ╭──────────────────────────────────╮ │
       │ │ Brennpunkt                 1 / 2 │ │
       │ │ Dein erster Brennpunkt. Eine Ecke│ │  Text je Art (`ei_t2_art_<art>`,
       │ │ auf der Karte heißt: hier stockt │ │  Tabelle unten); der Satz über die
       │ │ etwas. In Rotterdam ist ein      │ │  Ecke nur bei Engpass (Raute),
       │ │ Engpass.                         │ │  sonst „Hier stockt etwas.“
y=666  │ │ ╭────────────╮  ╭──────────────╮ │ │
       │ │ │Überspringen│  │   Weiter ›   │ │ │
y=730  │ ╰──────────────────────────────────╯ │
y=738  ├──────────────────────────────────────┤  Leiste, ohne Hervorhebung
```

Der Ring ist um einen Hafen (Engpass, Frachtberg) ein Kreis, um eine Linie (Hinkt, Unterbesetzt, Fährt fast leer) ein Oval um das Rechteck der Linie (19 Visual/Audio, Führungsring). Gerufen wird der Brennpunkt als Element; die Karte liefert sein Rechteck (Karte, Element-Rechtecke). Raute und Zinnober trägt nur der Engpass (`brennpunkt.md`, Component Inventory; Brennpunkte und Maßnahmen, Visual/Audio „Die vier Arten auf der Karte“). Auf REF hat jeder Text von T2-1 2 bis 3 Zeilen (das ASCII-Bild bricht enger um als die Karte).

**6 · Teil 2, T2-2 „Prognose-Zeile“ (Brennpunkt-Sheet eines Hafens, REF, `zeile_h` 60)**

```text
y=426  │╭────────────── ═══ ─────────────────╮│  sheet_oben (brennpunkt.md)
       ││ ◆ Rotterdam · Engpass · Kai         ││  Titelzeile, Ebene 1 ohne „‹ Zurück“
       ││ Stau seit 9 h · 4 Schiffe warten …  ││  Beleg
y=506  ││- - - - - - - - - - - - - - - - - - -││  daumen_oben
       ││   Hafen ansehen                   › ││  60
       ││ ╭─────────────────────────────────╮ ││  Feld 1 (erste annehmbare Maßnahme)
       ││ │ Kurz laden                      │ ││
       ││ │┏━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━┓ │ ││  Hervorhebung von 17: Umriss 2 dp
       ││ │┃┄┄┄ Plus · mittel · lohnt ab …┃ │ ││  Knochenweiß um Zeile 2, Abstand 4,
       ││ │┗━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━┛ │ ││  Radius 6; Messing bleibt (echt)
y=626  ││ ╰─────────────────────────────────╯ ││
y=635  ││ ╭─────────────────────────────────╮ ││  Textkarte liegt über Feld 2, Feld 3
       ││ │ Prognose                  2 / 2 │ ││  und der Knopfzeile des Sheets, sie
       ││ │ Vor dem Bestätigen steht die    │ ││  deckend (EI-UX-OQ-2, entschieden)
       ││ │ Prognose: so wirkt die Maßnahme │ ││
       ││ │ voraussichtlich. Wähle selbst,  │ ││
       ││ │ oder schließe.                  │ ││  3 Zeilen auf REF (Karte breiter als
y=746  ││ │                 ╭─────────────╮ │ ││  das ASCII-Bild); mehr → Text scrollt
       ││ │                 │ Verstanden  │ │ ││  „Verstanden“ am Ort von „Weiter ›“
y=810  │╰─┴─────────────────┴─────────────┴─┴╯│  Unterkante = Unterkante Sheet
y=844  └──────────────────────────────────────┘
```

### Layout Zones

**Textkarte, Lage (alle Schritte außer T2-2).** Breite B − 2 · `rand_ui`, seitlich `rand_ui` 16. Unterkante 8 dp über der Oberkante der Leiste: REF 730, SE 587, 320 × 568 488 (19 Regel 5: „über der Leiste“). Innenrand 16 dp. Aufbau von oben: Titelzeile 20 dp (Titel links, Schrittanzeige rechts), 4 dp, Text (Zeilen à 19,5 dp), 12 dp, Knopfzeile 48 dp, 16 dp.

| Text | Höhe der Karte | Oberkante REF / SE / 320 | Knöpfe REF / SE / 320 |
| ---- | ---- | ---- | ---- |
| 2 Zeilen | 155,5 | 574,5 / 431,5 / 332,5 | 666–714 / 523–571 / 424–472 |
| 3 Zeilen | 175 | 555 / 412 / 313 | wie oben |
| Obergrenze (Spec-Entscheidung) | Text höchstens 6 Zeilen, darüber scrollt der Text in der Karte | – | Knöpfe bleiben unten |

Alle Knöpfe liegen unter `daumen_oben` (555,7 / 451,3 / 385,3), auch bei 130 %: Die Karte wächst nur nach oben, die Knopfzeile bleibt (19 UI Requirements, Barrierefreiheit; AC-6).

**Textkarte, Lage in T2-2 (Entscheidung des Nutzers 2026-12-10, EI-UX-OQ-2; 19 Regel 5: „über der Knopfzeile des Sheets, sie deckend“).** Die Karte liegt in Ebene über dem Sheet; ihre Unterkante ist die Unterkante des Sheets (H − `safe_u`: 810 / 667 / 568), ihre Knopfzeile deckt die Knopfzeile des Sheets. Ihre Oberkante bleibt mindestens 8 dp unter der Unterkante der hervorgehobenen Prognose-Zeile samt Umriss; reicht der Platz nicht, scrollt der Text in der Karte.

| Fixture | Hervorhebung endet | Knopfzeile Karte | Oberkante bei 3 Zeilen | Luft |
| ---- | ---- | ---- | ---- | ---- |
| REF, Sheet eines Hafens, `zeile_h` 60 | 618 | 746–794 | 635 | 17 dp |
| SE, `zeile_h` 80 | 439 | 603–651 | 492 | 53 dp |
| 320 × 568, `zeile_h` 80 | 340 | 504–552 | 393 | 53 dp |

Feldmaße aus `brennpunkt.md`, Layout Zones (`daumen_oben` 506 / 303 / 204; „Hafen ansehen“ 60; Feld 56 bzw. 76 + 4).

**Installationsanleitung.** Sheet nach 17 (R1) ohne Felder: `bedien_h` 0, `daumen_oben` = Drittel. Knopfzeile 48 + `rand_unten` 16 an der Unterkante. Kopf: Titelzeile 44; Lesezeile Sicherheit (Rolle Feld, 2 Zeilen); drei Schrittzeilen je mindestens 44 dp (Ziffernkreis 24 dp Umriss Knochen-Zwei, Text Rolle Feld, bricht um); Lesezeile Haltbarkeit (Rolle Nebentext). Richtwert `sheet_oben` REF etwa 470, 320 × 568 etwa 204; reicht der Platz nicht, scrollt der Kopf (17 Formel `sheet_oben`). Variante Start: kein Griff, kein Schließen außer dem Knopf (Spec-Entscheidung; es gibt keine Karte zum Antippen, und ein Zuziehen ließe einen leeren Ladebildschirm zurück).

**Gründungsblatt (Entscheidung des Nutzers 2026-12-10, EI-UX-OQ-5).** Inhalt, Reihenfolge und Elementmaße gehören 18 (UI Requirements); diese Spec legt die Lage bei geschlossener Tastatur fest. Bei offener Tastatur gelten 18 UI Requirements und 17 Regel 13 (`interaction-patterns.md` E7).

- **Bedienbereich, fest unten** (wie 17 Regel 1), von unten: Link-Zeile „Spielstand importieren“ 44 dp bis H − `safe_u`, 8 dp, Knopf „Reederei gründen“ 48 dp, 12 dp, Satz zur Endgültigkeit 2 Zeilen à 19,5 dp (39), Heimathafen 24, Tupfen 48 (auf 320 × 568 zwei Reihen, 96). Zusammen **223 dp**, auf 320 × 568 **271 dp**.
- **Kopf** darüber: Titelzeile 44 („Deine Reederei“), Namensfeld 48, 8 dp, Hinweiszeile 24 (Platz auch vor dem ersten Antippen), Hausfarbe 24; zusammen 148 dp. Oberkante des Blatts = H − `safe_u` − Bedienbereich − 148.
- **`daumen_oben` des Blatts** nach 17 Formel `daumen_oben`: H − `safe_u` − max(Drittel, Bedienbereich). Abweichend von 17 Formel `bedien_h` (Felder plus Knopfzeile) zählt der Bedienbereich hier von der Oberkante der Tupfen bis H − `safe_u`, mit den Lesezeilen Heimathafen und Endgültigkeit und der Link-Zeile, weil 18 sie unter die Tupfen ordnet. Reicht das Drittel nicht, wächst der Daumenbereich wie im Brennpunkt-Sheet (506 / 303 / 204); so liegt die Tupfenreihe auf jedem Fixture unter `daumen_oben`.
- **Namensfeld über `daumen_oben`:** Ausnahme von 17 Regel 1 nach Muster E7. Ein Tipp aufs Feld öffnet die Tastatur, und die Tastatur ersetzt den Daumenbereich (17 Regel 13); das Feld löst kein Kommando aus.

| Fixture | Oberkante Blatt | Namensfeld | Tupfen | Knopf | Link | `daumen_oben` Drittel | `daumen_oben` des Blatts |
| ---- | ---- | ---- | ---- | ---- | ---- | ---- | ---- |
| REF 390 × 844 | 439 | 483–531 | 587–635 | 710–758 | 766–810 | 555,7 | 555,7 (Drittel 254,3 ≥ 223) |
| SE 375 × 667 | 296 | 340–388 | 444–492 | 567–615 | 623–667 | 451,3 | 444 (223 > 215,7) |
| 320 × 568 | 149 | 193–241 | 297–393 (4 + 3) | 468–516 | 524–568 | 385,3 | 297 (271 > 182,7) |

Gibt es „Abbrechen“ (alte Welt, „Laden gescheitert“; 18 UI Requirements), fehlt die Link-Zeile: Die Knopfzeile „Abbrechen“ / „Reederei gründen“ endet `rand_unten` 16 über H − `safe_u`, der Bedienbereich misst 187 dp (320 × 568: 235). Oberkante des Blatts 475 / 332 / 185, Tupfen ab 623 / 480 / 333, `daumen_oben` des Blatts 555,7 / 451,3 / 333.

**Führungsring und Abdeckung** gehören der Karte (15, Ebenen 13 und 14); Form nach 19 Visual/Audio: Knochenweiß 2 dp, Lücke 60° oben rechts, 6 dp Abstand; Abdeckung Petrol-Grund 82 %, weicher Rand 16 dp.

### Component Inventory

| Element | Ort | Form | Inhalt | Bedienbar | Muster |
| ---- | ---- | ---- | ---- | ---- | ---- |
| Ladebildschirm | Vollbild | Petrol-Grund `#0C3440`, Schriftzug Knochenweiß 28 dp halbfett, gesperrt | „Linienwerk“ | nein | neu: Vollbild-Zustand (`interaction-patterns.md`, Gaps) |
| Anleitung, Sheet | unten | Petrol-Hoch `#184C58`, Radius 12 oben; Variante Start ohne Griff | – | Variante Menü: Griff, „‹ Zurück“ | R1, R2 |
| Titelzeile | Kopf | 44 dp, Rolle Titel | „Linienwerk installieren“ | „‹ Zurück“ nur Variante Menü | R2 |
| Satz zur Sicherheit | Kopf | Lesezeile Rolle Feld, Knochenweiß | „Dein Spielstand ist nur in der App dauerhaft sicher.“ | nein | L1 |
| Export-Hinweis (nur Menü) | Kopf | Lesezeile Rolle Nebentext | „Exportiere zuerst deinen Stand. In der App holst du ihn mit „Spielstand importieren“ zurück.“ | nein | L1 |
| Schrittzeile | Kopf | ≥ 44 dp; Ziffer 13 dp im Kreis 24 dp (Umriss 1,5 Knochen-Zwei), Text Rolle Feld; Teilen-Symbol als Umriss-Icon 16 dp im Text | iOS: „Tippe auf das Teilen-Symbol [⍐].“, „Wähle „Zum Home-Bildschirm“.“, „Öffne Linienwerk vom Home-Bildschirm.“ Sonst: „Öffne das Menü des Browsers.“, „Wähle „Zum Startbildschirm hinzufügen“.“, „Öffne Linienwerk vom Startbildschirm.“ | nein | L1 (nummeriert, neu) |
| Haltbarkeit | Kopf | Lesezeile Rolle Nebentext, Knochen-Zwei | „Im Browser bleibt dein Stand womöglich nur einige Tage.“ | nein | L1 |
| „Im Browser probieren“ | Knopfzeile | Umriss-Knopf 48 dp, volle Breite, Radius 24, 1,5 dp Knochen-Zwei | „Im Browser probieren“ | ja | E6 (ein Knopf) |
| „Schließen“, „Exportieren“ | Knopfzeile (Menü) | sekundär links, primär rechts (Knochenweiß-Fläche, Petrol-Text) | – | ja | E6 |
| Gründungsblatt | unten, Lage nach Layout Zones | nach 18 | nach 18; Titel „Deine Reederei“ (`identitaet.titel`, EI-UX-OQ-4) | ja | E7 (Namensfeld als Ausnahme über `daumen_oben`), Tupfen (Gaps) |
| Link „Spielstand importieren“ | unter „Reederei gründen“ | Textzeile 44 dp, Rolle Feld, Petrol, unterstrichen; ohne Speicher 40 % mit Grund (`spielstand.md`, UR15) | „Spielstand importieren“ | ja | E1 (Textform) |
| Textkarte | über der Leiste; T2-2 über der Knopfzeile des Sheets | Knochenweiß `#ECE4D4`, Radius 12, Innenrand 16, Schatten keiner | Titel, Schrittanzeige, Text | Knöpfe | neu: Textkarte (Gaps) |
| Titel der Karte | Kartenkopf links | Rolle Feld fett, Petrol | Tabelle unten | nein | – |
| Schrittanzeige | Kartenkopf rechts | Rolle Nebentext 13 dp, Petrol 75 % (Spec-Entscheidung; Kontrast siehe Accessibility) | „n / N“ | nein | neu |
| „Überspringen“ | Knopfzeile links | Text-Knopf 48 dp hoch, halbe Breite, Rolle Feld normal, Petrol, kein Umriss | „Überspringen“ | ja | E6 (Textform) |
| „Weiter ›“, Schlusswort | Knopfzeile rechts | Pille 48 dp, halbe Breite, Fläche Petrol-Grund, Text Knochenweiß fett | „Weiter ›“, „Los geht’s“, „Verstanden“ | ja | E6 (umgekehrte Farben) |
| Führungsring | Karte, Ebene 14 | offener Bogen 2 dp Knochenweiß | – | nein | L4 (Variante) |
| Hervorhebung 17 | Leiste, Band, Prognose-Zeile | geschlossener Umriss 2 dp Knochenweiß, 4 dp Abstand | – | nein | neu (HB-OQ-7) |
| Abdeckung | Karte | Petrol-Grund 82 % | – | nein (Tipps verfallen) | L4 (Variante) |

**Titel und Texte der Schritte** (Texte wörtlich aus 19 Regeln 7 und 10; T2-1 je Art und T2-2 nach Entscheidung des Nutzers 2026-12-10, EI-UX-OQ-1 und -6, in 19 Regel 10 nachgezogen; Titel und Anzeige sind Spec-Entscheidungen)

| Nr | Titel | Text | Schlusswort |
| ---- | ---- | ---- | ---- |
| 1 | Heimathafen | „{Hafen}, dein Heimathafen. Hier beginnt die Reederei {Name}.“ | – |
| 2 | Startlinie | „Deine erste Linie: {Hafen A}–{Hafen B}. Die Ringe am Hafen zeigen den Takt.“ | – |
| 3 | Küstenfrachter | „Dein Küstenfrachter. Er fährt die Linie hin und zurück, im Takt.“ | – |
| 4 | Wartende Fracht | „Hier wartet Fracht. Jeder Punkt steht für {teu_je_punkt} TEU.“; bei `punkte` = 0: „Hier sammelt sich wartende Fracht. Jeder Punkt steht für {teu_je_punkt} TEU.“ | – |
| 5 | Leiste | „Braucht dich das Netz, zeigt es hier Brennpunkte. Im Kontor: Kasse {Kasse} und Spielstand.“ | „Los geht’s“ in der App |
| 6 (nur Tab, nicht ohne Speicher) | Probe im Browser | „Im Browser bleibt dein Stand womöglich nur einige Tage. Über dieses Band ziehst du in die App um.“ | „Los geht’s“ |
| T2-1 | Brennpunkt | je Art ein ganzer Text, Tabelle „T2-1 je Art“ | – |
| T2-2 | Prognose | „Vor dem Bestätigen steht die Prognose: so wirkt die Maßnahme voraussichtlich. Wähle selbst, oder schließe.“ | „Verstanden“, kein „Überspringen“ |

**T2-1 je Art** (Entscheidung des Nutzers 2026-12-10, EI-UX-OQ-1). Jede Art hat einen eigenen Schlüssel mit dem ganzen Text; nichts wird aus Teilen zusammengesetzt. Den Satz über die Ecke trägt nur der Engpass, weil nur er die gekerbte Zinnober-Raute trägt (`brennpunkt.md`, Component Inventory); die anderen Arten haben auf der Karte kein Warnzeichen (Brennpunkte und Maßnahmen, Visual/Audio). Die Arten und ihre Wörter folgen den Schlüsseln `bm_art_*` (Brennpunkte und Maßnahmen, UI Requirements). Jeder Text nennt den Ort, auch ohne Rechteck (19 Regel 10).

| Art (Wort in der Liste) | Kartenbeleg | Schlüssel | Text |
| ---- | ---- | ---- | ---- |
| Engpass (Kai, Umstieg oder beide) | Raute 16 dp in Zinnober, dazu Kette oder Frachtpunkte | `ei_t2_art_engpass` | „Dein erster Brennpunkt. Eine Ecke auf der Karte heißt: hier stockt etwas. In {Hafen} ist ein Engpass.“ |
| Frachtberg | Frachtpunkte, ab 720 TEU mit Zahl | `ei_t2_art_frachtberg` | „Dein erster Brennpunkt. Hier stockt etwas. In {Hafen} türmt sich Fracht für {Linie}.“ |
| Linie aus dem Takt, Lage `hinkt` („Hinkt“) | Lücke gegen die Stundenmarken | `ei_t2_art_hinkt` | „Dein erster Brennpunkt. Hier stockt etwas. {Linie} fährt nicht im Takt.“ |
| Linie aus dem Takt, Lage `unterbesetzt` („Unterbesetzt“) | weniger Rümpfe als Stundenmarken | `ei_t2_art_unterbesetzt` | „Dein erster Brennpunkt. Hier stockt etwas. {Linie} hat zu wenige Schiffe für ihren Takt.“ |
| Leere Linie („Fährt fast leer“) | im Ruhebetrieb keiner | `ei_t2_art_leer` | „Dein erster Brennpunkt. Hier stockt etwas. {Linie} fährt fast leer.“ |

{Hafen} ist der Hafen des Brennpunkts, {Linie} der Name der Linie („Linie Nord“), wie im Titel des Brennpunkt-Sheets („Hamburg · Frachtberg · Linie Nord“). Länge auf 320 × 568 mit „Rotterdam“ und „Linie Nord“: 2 bis 3 Zeilen; ein Hafenname über etwa 12 Zeichen kann beim Engpass eine 4. Zeile ergeben, dann beginnt die Karte 19,5 dp höher (Layout Zones, Obergrenze 6 Zeilen).

Beispielwerte der Startwelt: {Hafen} „Hamburg“, {Hafen A}–{Hafen B} „Hamburg–Rotterdam“, {teu_je_punkt} „120“, {Kasse} „100 000“ (Anzeigebetrag von `startkapital` 10 000 000; Währungszeichen offen, 19 Regel 7).

**Schrittanzeige (Spec-Entscheidung).** „n / N“: N ist die Zahl der Schritte, für die die Karte beim Beginn des Teils ein Rechteck liefert (Teil 1: 5 in der App, 6 im Tab, 5 im Tab ohne Speicher; Teil 2: 2). Ohne Speicher (L10) zählt Schritt 6 nicht mit, obwohl das Band ein Rechteck liefert (EI-UX-OQ-7). Fällt ein Element während des Teils weg (19 Edge Cases, kein Rechteck), sinkt N beim nächsten Schritt ohne Bewegung; n zählt nur gezeigte Schritte. Grund: „4 / 6“ sagt dem Spieler, wie lange der Lotse noch spricht; eine Lücke („1 / 5“, dann „3 / 5“) sähe wie ein Fehler aus.

### Information Hierarchy

Textkarte:
1. **Was wird gezeigt?** Das freigestellte Element mit Ring oder Umriss.
2. **Was bedeutet es?** Der Text; er nennt das Element, damit der Ring die Bedeutung nicht allein trägt (19 UI Requirements, Barrierefreiheit).
3. **Wie geht es weiter?** „Weiter ›“ als einzige dunkle Fläche der Karte.
4. **Wie lange noch?** Schrittanzeige.
5. **Raus:** „Überspringen“ als Text ohne Fläche.

Installationsanleitung:
1. **Warum?** „Dein Spielstand ist nur in der App dauerhaft sicher.“
2. **Wie?** Drei nummerierte Schritte.
3. **Was, wenn nicht?** Haltbarkeit im Browser, leiser in Knochen-Zwei.
4. **Ausweg:** „Im Browser probieren“ als Umriss, nicht als Fläche, damit Installieren der naheliegende Weg bleibt (19 Regel 3: Umriss-Knopf).

---

## States & Variants

| Zustand / Variante | Auslöser | Was sich ändert | Quelle |
| ---- | ---- | ---- | ---- |
| **Tab** | `display-mode` nicht `standalone` | Bei leerem Speicher zuerst die Anleitung (L3); Hinweisband „Probe im Browser“ steht ab der Gründung; Teil 1 hat 6 Schritte (ohne Speicher 5, siehe unten); Menü Spielstand hat „In die App umziehen“ | 19 Regeln 2, 3, 7 |
| **Installierte App** | `display-mode: standalone` | Keine Anleitung; bei leerem Speicher direkt das Gründungsblatt mit „Spielstand importieren“ (L2); Teil 1 hat 5 Schritte; kein Band „Probe im Browser“ | 19 Regel 2, Edge Cases Umzug |
| **5 Schritte** | App | Schritt 5 trägt „Los geht’s“, Anzeige „5 / 5“ | 19 Regel 7 |
| **6 Schritte** | Tab mit Speicher | Schritt 5 trägt „Weiter ›“; Schritt 6 zeigt das Band (Hervorhebung oben, Karte unten), trägt „Los geht’s“, Anzeige „6 / 6“ | 19 Regel 7 |
| **Schritt ohne Rechteck** | Karte liefert für ein Element von Teil 1 keins | Schritt entfällt ohne Text; ist es der letzte, endet der Teil wie mit dem Schlusswort; N sinkt (Schrittanzeige) | 19 Edge Cases |
| **Schritt 4 ohne Punkte** | `punkte` = 0 am Heimathafen | Ring um den Platz der Frachtpunkte, Ersatztext | 19 Regel 7 |
| **T2-1 ohne Rechteck** | Karte liefert für die Marke keins | Karte ohne Ring; Text nennt den Ort; „Weiter ›“ öffnet das Sheet trotzdem | 19 Regel 10 |
| **Überspringen in Teil 1** | „Überspringen“ in Schritt 1 bis 5/6 | Abdeckung blendet in 200 ms aus, Karte weg, `teil1_fertig` true; sofort Prüfung von 19 Regel 9 | 19 Regeln 8, 9 |
| **Überspringen in T2-1** | „Überspringen“ | Abdeckung aus, `teil2_fertig` true, kein Sheet | 19 Regel 11 |
| **Abbruch durch Lauf** | Tab versteckt, bei Rückkehr beginnt 16 einen Lauf oder die Rückkehr-Ansicht | Schritt endet, Werte unverändert; Teil beginnt beim nächsten Eintritt in Ruhe bei Schritt 1 (Teil 2 nur, wenn Regel 9 noch gilt). Ohne Lauf steht derselbe Schritt | 19 Edge Cases |
| **Wiederaufnahme nach Schließen** | App während Teil 1 oder 2 geschlossen | Werte nicht gesetzt; beim nächsten Start Teil 1 nach Lauf, Folge und Schließen eines Nachweises ab Schritt 1. Keine Lesezeile „Weiter, wo du warst“ (Spec-Entscheidung: der Teil dauert 30 bis 45 s, ein Neubeginn kostet weniger als eine Erklärung) | 19 Edge Cases |
| **Gründungsblatt geschlossen** | App schließt bei offenem Blatt | Eingabe verloren; nächster Start zeigt wieder Anleitung (Tab) bzw. Blatt (App) | 18 Edge Cases |
| **Speicher gelöscht (Safari)** | Spielstand meldet „leer“ | Anleitung wie beim ersten Start, ohne Hinweis auf den Verlust | 19 Edge Cases |
| **Ohne Speicher (L10)** | IndexedDB fehlt | Sheet „Speichern nicht möglich“ (SP4), dann Gründungsblatt; Link „Spielstand importieren“ gesperrt (40 %, Grund „In diesem Fenster wird nichts gesichert.“); danach Teil 1; Band „Speichern nicht möglich“ statt „Probe im Browser“. Schritt 6 entfällt auch im Tab: Teil 1 hat 5 Schritte, Schritt 5 trägt „Los geht’s“, Anzeige „5 / 5“; das Band hat keinen Umzug-Weg, und der Text von Schritt 6 träfe nicht zu (Entscheidung des Nutzers 2026-12-10, EI-UX-OQ-7) | 19 Edge Cases, Regel 7; `spielstand.md` UR15 |
| **Schreiben der neuen Welt scheitert** | Regel 4 | Ladebildschirm mit Sheet „Speichern nicht möglich“, dann mit Band; kein Teil 1, kein Weg zum Blatt bis zum Neuladen | 19 Regel 4; `spielstand.md` Zustand 5 |
| **Band mit Aktion während eines Schritts** | „Speicher voll“ oder „Nicht gesichert“ erscheint | Schritt bleibt; Band über der Abdeckung, Tipp ohne Wirkung. Der Weg zum Export ist ein Tipp auf „Überspringen“ (Spec-Entscheidung, beantwortet 19 OQ-9) | 19 Regel 6 |
| **Kern nicht Live** | Nachholen | Schritt bleibt; in T2-2 zeigt der verdeckte Primärknopf „Netz holt auf“ (unsichtbar unter der Karte, sichtbar nach „Verstanden“) | 19 Edge Cases; `brennpunkt.md` Zustand 7 |
| **Uhr-Rückfrage, „woanders geöffnet“** | Kern lädt mit Rückfrage; Sperre von Spielstand | Schritt endet sofort, Werte unverändert; Rückfrage bzw. Sperre steht | 19 Edge Cases |
| **Prognose rechnet in T2-2** | erster Messpunkt fehlt | Umriss um „wird gerechnet“; Text der Karte gleich | 19 Edge Cases |
| **Brennpunkt verschwindet vor „Weiter ›“** | Liste ändert sich in T2-1 | Schritt endet ohne `teil2_fertig`; nächster passender Brennpunkt ab T2-1 oder Ruhe | 19 Edge Cases |
| **Bewegung reduzieren** | Kontor → „Darstellung“ → „Bewegung reduzieren“ An oder System mit Systemwert | Abdeckung, Ring, Karte und Übergänge sofort im Endzustand; Wartezeit nach Nachweis 0 ms | 19 Visual/Audio, Regel 9; BF3 B |
| **Querformat** | Gerät quer | Hinweis von 17 über allem; im Hochformat derselbe Schritt | 19 Edge Cases |
| **Kleines Gerät 320 × 568** | B = 320 | Textkarte 288 dp breit, Text 256 dp (etwa 39 Zeichen je Zeile): Schritte 5, 6, T2-2 und T2-1 bei Engpass, Frachtberg und Unterbesetzt haben 3 Zeilen, T2-1 bei Hinkt und Fährt fast leer 2 Zeilen; Karte endet bei 488, Knöpfe 424–472; Tupfen in zwei Reihen; Anleitungsschritte brechen auf 2 Zeilen um | Layout Zones |
| **130 %** | Schriftrollen × 1,3 (Testbuild) | Karte wächst nach oben, Text höchstens 6 Zeilen, dann Scrollen in der Karte; Knopfzeile unverändert; „Überspringen“ und „Los geht’s“ stehen ungekürzt (brechen nach K9 im Knopf um) | 19 UI Requirements; BF2 A |
| **Einstieg wiederholen** | Kontor-Eintrag | Stapel schließt; Karte ruft „Welt“, wenn Nahsicht; Teil 1 ab Schritt 1; Werte bleiben true | 19 Regeln 5, 13 |

---

## Interaction Map

Eingabe: nur Touch, ein Finger (`hauptbildschirm.md`).

| Element | Geste | Sofortige Rückmeldung | Ergebnis |
| ---- | ---- | ---- | ---- |
| „Weiter ›“ | Tipp | Druckzustand: Fläche Petrol-Hoch, solange der Finger liegt (Spec-Entscheidung, analog 17 Game Feel) | nächster Schritt; Ring blendet in 200 ms über, Text tauscht ohne Bewegung (19 Visual/Audio). In T2-1: Sheet öffnet ≤ 33 ms nach Finger hoch |
| „Los geht’s“ | Tipp | Druckzustand | Teil 1 endet, `teil1_fertig` true, Abdeckung 200 ms aus |
| „Überspringen“ | Tipp | Druckzustand: Fläche Knochen-Zwei 25 % hinter dem Text (wie UR7) | Teil endet; Werte nach 19 Regeln 8, 11. Keine Rückfrage (Spec-Entscheidung: „Einstieg wiederholen“ holt alles zurück) |
| „Verstanden“ | Tipp | Druckzustand | `teil2_fertig` true; Karte und Hervorhebung weg; Sheet offen, Knopfzeile des Sheets sichtbar |
| Karte, Leiste, Band, Sheet | jede | keine | nichts, solange ein Schritt steht (19 Regel 6) |
| „Im Browser probieren“ | Tipp | Druckzustand | Gründungsblatt (200 ms von unten) |
| „Exportieren“ (Anleitung, Menü) | Tipp | Druckzustand | Export-Sheet als Ebene 2 (`spielstand.md`) |
| „Schließen“, „‹ Zurück“ (Anleitung, Menü) | Tipp | Druckzustand | Menü Spielstand |
| Griff (nur Menü-Variante) | Ziehen | folgt 1:1 | über `zieh_zu` schließt der Stapel (R1) |
| Link „Spielstand importieren“ | Tipp | Druckzustand: Text unterstrichen 2 dp | Import-Sheet; ohne Speicher keine Wirkung |
| Schrittanzeige, Titel, Text | jede | keine | nichts; längerer Text scrollt senkrecht |
| Systemgeste Zurück | Wischen vom Rand | keine | in einem Schritt ohne Wirkung (Spec-Entscheidung: wie ein Tipp außerhalb, 19 Regel 6); Technik offen (HB-OQ-5) |

- Loslassen außerhalb eines Knopfs ist kein Tipp. Doppeltipp, Langdruck und Pinch haben keine Wirkung.
- Ein Tipp während einer Überblendung setzt sie ans Ende; der Tipp gilt im Endzustand (19 Game Feel).
- Kein Zeitgeber: Ein Schritt steht, bis der Spieler tippt (19 Game Feel, „Kein Selbstlauf“).

---

## Data Requirements

| Daten | Quelle | Lesen/Schreiben | Hinweis |
| ---- | ---- | ---- | ---- |
| Ladeergebnis L1 bis L10, Grund | Spielstand | lesen | Verteilung (19 Regel 2) |
| Tab oder App (`display-mode`) | Spielstand (Regel 18) | lesen | Anleitung, Zahl der Schritte |
| System iOS oder anderes | Host | lesen | Text der Anleitung; Erkennung offen (19 OQ-1) |
| `name`, `heimathafen` | Reederei-Identität, `identitaet_lesen()` | lesen | Schritt 1 |
| Startlinie (eigene Linie mit kleinster `quelle`), Hafennamen | Liniennetz und Takt | lesen | Schritt 2 |
| Startschiff | Schiffe und Reisen | lesen | Schritt 3 |
| `punkte` am Heimathafen, `teu_je_punkt` (120) | Karte | lesen | Schritt 4 |
| Kasse als Anzeigebetrag `rund_div(roh, 100)` | Wirtschaft und Abrechnung | lesen | Schritt 5 |
| Element-Rechtecke | Karte | lesen | Ring, Lage, Schrittanzeige |
| Brennpunktliste, Ort, Art, annehmbar | Brennpunkte und Maßnahmen | lesen | Teil 2 |
| Ruhe, Lauf, Folge, Nachweis-Zustand, Kern Live | 17, 16, Nachweis, Kern | lesen | Bedingung Regel 9 |
| Bewegung reduzieren | Geräte-Einstellung (Kontor → Darstellung) | lesen | Übergänge, Wartezeit |
| `teil1_fertig`, `teil2_fertig` | Abschnitt `einstieg` | **schreiben** (sofort im Speicher, gesichert mit dem nächsten Platz) | 19 Regel 12; kein Kommando |
| aktueller Schritt, N | Einstieg | eigener Zustand | nicht gespeichert (Wiederaufnahme beginnt bei 1) |

---

## Events Fired

| Aktion | Signal | Daten |
| ---- | ---- | ---- |
| Schritt erscheint | „Schritt gezeigt“ (für Audio 26) | Teil, Nummer, Element |
| „Los geht’s“, „Überspringen“, „Verstanden“ | „Teil beendet“; Ende des Rufs an Karte und 17 | Teil, Art des Endes (Schlusswort oder Überspringen) |
| Schrittwechsel | Ruf „Einstieg“ mit Element an die Karte bzw. „Hervorheben“ an 17 | Element |
| Beginn eines Teils in Nahsicht | Ruf „Welt“ an die Karte | – |
| „Weiter ›“ in T2-1 | Ruf an 17: Brennpunkt-Sheet öffnen (ersetzt den Stapel) | Brennpunkt |
| „Im Browser probieren“ | Ruf an Reederei-Identität: Blatt öffnen | Fall „leer“ |
| „Exportieren“ (Anleitung, Menü) | Ruf an Spielstand: Export öffnen | – |
| Werte gesetzt | Abschnitt `einstieg` an Spielstand | `teil1_fertig`, `teil2_fertig` |

Keine Analytik im MVP; die Test-Messung schreibt nichts aus Einstieg (19 Interactions). Kein Ton, keine Haptik (19 Visual/Audio, Audio).

---

## Transitions & Animations

| Übergang | Dauer und Kurve | Reduzierte Bewegung | Quelle |
| ---- | ---- | ---- | ---- |
| Ladebildschirm | ohne Bewegung | – | 19 Regel 1 |
| Ladebildschirm → Anleitung | Sheet 200 ms von unten, ease-out | sofort | 17; Spec |
| Anleitung → Gründungsblatt | Anleitung schließt 150 ms, Blatt 200 ms von unten | sofort | 18 Game Feel |
| Blatt gleitet ab, Abdeckung aus | 250 ms | sofort | 18 Game Feel |
| Beginn eines Teils | Abdeckung ein 200 ms, dann Ring 150 ms, Textkarte 150 ms von unten | sofort | 19 Visual/Audio |
| Schrittwechsel | Ring 200 ms Überblendung; Text, Titel, Anzeige ohne Bewegung | sofort | 19 Visual/Audio |
| Hervorhebung von 17 | 150 ms Einblenden | sofort | `interaction-patterns.md` |
| T2-1 → T2-2 | Textkarte und Ring sofort aus; Sheet 200 ms von unten mit Fokus; danach Hervorhebung 150 ms und Textkarte 150 ms von unten an ihrem neuen Ort (Spec-Entscheidung) | sofort | 19 Regel 10; `brennpunkt.md` |
| Ende eines Teils | Abdeckung 200 ms aus, Karte gleichzeitig aus (Spec-Entscheidung) | sofort | 19 Regel 8 |
| Druckzustand | im nächsten Bild | – | 19 Game Feel |

Kein Pulsieren, kein Federn, keine Bewegung im Stand (19 Visual/Audio).

---

## Input Method Completeness Checklist

Unterstützt ist nur Touch, wie `hauptbildschirm.md`. Tastatur, Gamepad und Maus sind keine Zielgeräte.

**Touch**

- [x] Jeder Knopf der Textkarte liegt unter `daumen_oben` auf allen Fixtures, auch in T2-2 und bei 130 % (Layout Zones; 19 AC-6).
- [x] Jedes Ziel misst mindestens 44 × 44 dp: Knöpfe der Karte 48 hoch und halbe Breite (REF 155 dp, 320 dp 120 dp), Link 44, Knöpfe der Anleitung 48, Tupfen 48 × 48.
- [x] Der Druckzustand ist sichtbar, solange der Finger liegt; Loslassen außerhalb ist kein Tipp.
- [x] Ein Finger genügt; kein Ziehen nötig (Griff nur in der Menü-Variante, mit „Schließen“ als Alternative).
- [x] Kein Zeitdruck: kein Selbstlauf, keine Frist.
- [x] Ein Schritt sperrt alle anderen Eingaben; der Querformat-Hinweis liegt über allem.
- [x] Das Namensfeld des Gründungsblatts liegt über `daumen_oben`; es gilt als Ausnahme von 17 Regel 1 nach E7, weil beim Tippen die Tastatur den Daumenbereich belegt. Tupfen, Knopf und Link liegen unter `daumen_oben` des Blatts (Layout Zones; EI-UX-OQ-5, entschieden 2026-12-10).
- [ ] Systemgeste Zurück: Technik offen (HB-OQ-5).

**VoiceOver / AccessKit (nicht MVP, Vorgabe für später)**

- [ ] Fokus-Reihenfolge der Textkarte: Titel, Schrittanzeige („Schritt 4 von 6“), Text, „Weiter“, „Überspringen“ (19 UI Requirements: „liest Titel und Text der Textkarte und dann ‚Weiter‘“). Der Pfeil „›“ wird nicht vorgelesen.
- [ ] Solange ein Schritt steht, sind Karte, Leiste, Band und Sheet aus dem Fokusbaum genommen, außer dem hervorgehobenen Element als Lesetext; kein Fokus auf gesperrte Elemente.
- [ ] Anleitung: Titel, Satz, Schritte 1 bis 3, Haltbarkeit, Knopf. Das Teilen-Symbol hat den Vorlesetext „Teilen-Symbol“.
- [ ] Ist AccessKit im Web-Export aktiv, ohne dass das MVP es pflegt, darf kein Fokus auf Elemente unter der Abdeckung fallen (EI-UX-OQ-8).

---

## Accessibility

Grundlage: Stufe Standard, Touch-Zuschnitt (`design/accessibility-requirements.md`, BF1).

| Punkt | Umsetzung hier | Prüfung |
| ---- | ---- | ---- |
| Trefferflächen | mindestens 44 × 44 dp (Checkliste) | Mockup |
| Text auf der Textkarte | Petrol-Grund auf Knochenweiß 10,51:1 (`brennpunkt.md`); Schrittanzeige Petrol 75 % auf Knochenweiß muss ≥ 4,5:1 erreichen, sonst volle Deckkraft | Skript nach WCAG beim Mockup |
| „Weiter ›“ | Knochenweiß auf Petrol-Grund 10,51:1 | wie oben |
| Anleitung | Knochenweiß auf Petrol-Hoch 7,51:1; Knochen-Zwei 5,25:1 | `brennpunkt.md` |
| Ring und Umriss | Knochenweiß gegen Abdeckung (Petrol-Grund 82 % über der Karte) ≥ 3:1 | Messung im Mockup |
| Zustand nie nur über Farbe | Der Text nennt jedes Element; die Schrittanzeige ist Text; der gewählte Tupfen hat Ring, Häkchen und Farbnamen (18 Visual) | Graustufen-Probe |
| Signalfarbe | keine in Teil 1, Anleitung, Ladebildschirm; Zinnober nur an der echten Marke in T2-1, Messing nur an der echten Prognose-Zeile in T2-2 | 19 Visual/Audio |
| Textgröße | feste Größen, Layout hält 130 % (BF2 A) | Build × 1,3 auf 320 × 568 |
| Reduzierte Bewegung | alles sofort; Wartezeit nach Nachweis 0 ms | Schalter „Darstellung“ (BF3 B) |
| Lesezeit | kein Selbstlauf; jeder Teil wiederholbar (Kontor → „Einstieg wiederholen“) | 19 Game Feel |
| Kognitive Last | ein Element je Schritt, höchstens 6 Schritte; ein Satz bis zwei Sätze je Karte | – |
| Screenreader | nicht im MVP (17 OQ-3); Reihenfolge oben als Vorgabe | HB-OQ-9 |

---

## Localization Considerations

- **Quelltext Deutsch.** Alle Texte dieser Spec sind deutsch und laufen über Sprachschlüssel. Vorschlag für Präfixe: `ei_` (Einstieg: Textkarte, Anleitung, Ladebildschirm). Die Texte des Gründungsblatts gehören 18 (`identitaet.*`), die Meldungen Spielstand und Kern.
- **Platzhalter** {Hafen}, {Name}, {Hafen A}–{Hafen B}, {teu_je_punkt}, {Kasse}, {Linie} werden eingesetzt, nie im Satz zusammengebaut. Satzstellung und Fall hängen in anderen Sprachen am Platzhalter; jede Sprache braucht ihre ganzen Sätze. T2-1 hat deshalb je Art einen eigenen ganzen Text (`ei_t2_art_engpass`, `ei_t2_art_frachtberg`, `ei_t2_art_hinkt`, `ei_t2_art_unterbesetzt`, `ei_t2_art_leer`; EI-UX-OQ-1, entschieden 2026-12-10); die Platzhalter dort sind {Hafen} und {Linie}, nie das Wort der Art.
- **Längenreserve +40 %.** Die Textkarte wächst nach oben, höchstens 6 Zeilen, dann scrollt sie; die Knopfzeile bleibt. Richtzahlen (Rolle Feld 15 dp, etwa 6,5 dp je Zeichen):

| Text | Breite auf 320 dp | Richtzahl | Längster deutscher Text |
| ---- | ---- | ---- | ---- |
| Text der Textkarte | 256 dp | etwa 39 Zeichen je Zeile, 6 Zeilen | T2-2, 106 Zeichen (3 Zeilen; +40 % 148, 4 Zeilen); T2-1 Engpass mit „Rotterdam“ 103 Zeichen (3 Zeilen; +40 % 144, 4 Zeilen) |
| Titel der Karte (fett) | 256 dp minus Anzeige 40 dp | etwa 28 Zeichen | „Wartende Fracht“, 15 |
| Knopf halbe Breite | 120 dp minus Innenrand 24 | etwa 14 Zeichen je Zeile, 2 Zeilen (K9) | „Überspringen“, 12 |
| Anleitungsschritt | 288 − 24 − 8 = 256 dp | 2 Zeilen à etwa 39 | „Öffne Linienwerk vom Home-Bildschirm.“, 37 |
| „Im Browser probieren“ | 288 dp | einzeilig | 20 |
| Name in Schritt 1 | – | bis 24 Zeichen (`name_max`) | Schritt 1 mit 24 Zeichen: 3 Zeilen auf 320 |

- **Begriffe des Systems.** „Zum Home-Bildschirm“ und das Teilen-Symbol sind Wortlaute von iOS und ändern sich mit der Sprache und der iOS-Version; der Text der Anleitung muss sie je Sprache aus dem System übernehmen (EI-UX-OQ-3).
- **Zahlen** mit Tausendertrennung nach Gebietsschema („100 000“); Währungszeichen offen.

---

## Acceptance Criteria

Fixtures wie in 17 und 19 (`EO_REF`, `EO_SE`, `EO_KLEIN`, `FAKE_SPIELSTAND`, `FAKE_KARTE`, `FAKE_17`, `FAKE_BRENNPUNKTE`). UI-Prüfungen mit Playwright im Web-Build; Belege nach `production/qa/evidence/`.

- [ ] **EI-UX-AC-1 (Ladebildschirm)** Mit `FAKE_SPIELSTAND`-Verzug 2 s zeigt der Bildschirm nur Petrol-Grund `#0C3440` und „Linienwerk“ in Knochenweiß, 28 dp, mittig; Screenshots nach 0,5 s und 1,5 s sind pixelgleich.
- [ ] **EI-UX-AC-2 (Anleitung, Start)** Im Tab mit leerem Speicher steht das Sheet mit dem Titel „Linienwerk installieren“, dem Satz „Dein Spielstand ist nur in der App dauerhaft sicher.“, genau drei nummerierten Schritten, dem Satz „Im Browser bleibt dein Stand womöglich nur einige Tage.“ und genau einem Knopf „Im Browser probieren“ als Umriss, 48 dp hoch, Oberkante unter `daumen_oben`. Kein Griff; Ziehen am Kopf schließt nichts.
- [ ] **EI-UX-AC-3 (Anleitung, Menü)** Aus Menü Spielstand → „In die App umziehen“ steht die Anleitung als Ebene 2 mit „‹ Zurück“, dem Export-Hinweis über den Schritten und der Knopfzeile „Schließen“ links, „Exportieren“ rechts; „Im Browser probieren“ fehlt. „Exportieren“ öffnet das Export-Sheet.
- [ ] **EI-UX-AC-4 (Gründungsblatt im Ablauf)** In der App mit leerem Speicher steht das Blatt mit dem Titel „Deine Reederei“, ohne „Abbrechen“ und mit der 44 dp hohen Zeile „Spielstand importieren“ unter „Reederei gründen“. Auf `EO_KLEIN` stehen die 7 Tupfen in zwei Reihen (4 + 3), jeder mit 48 × 48 dp Trefferfläche. Bei geschlossener Tastatur beginnt das Blatt bei 439 / 296 / 149 dp, die Tupfen bei 587 / 444 / 297 dp, also nicht über `daumen_oben` des Blatts (555,7 / 444 / 297); das Namensfeld liegt bei 483 / 340 / 193 dp darüber (Ausnahme nach E7).
- [ ] **EI-UX-AC-5 (Lage der Textkarte)** In jedem Schritt von Teil 1 und in T2-1 endet die Textkarte 8 dp über der Leiste (730 / 587 / 488 dp) und ist B − 32 dp breit; ihre Knöpfe liegen bei 666–714 / 523–571 / 424–472 dp.
- [ ] **EI-UX-AC-6 (Texte Teil 1)** Mit der Welt „Nordlicht“ in der App zeigen die Schritte 1 bis 5 wörtlich: „Hamburg, dein Heimathafen. Hier beginnt die Reederei Nordlicht.“, „Deine erste Linie: Hamburg–Rotterdam. Die Ringe am Hafen zeigen den Takt.“, „Dein Küstenfrachter. Er fährt die Linie hin und zurück, im Takt.“, „Hier wartet Fracht. Jeder Punkt steht für 120 TEU.“, „Braucht dich das Netz, zeigt es hier Brennpunkte. Im Kontor: Kasse 100 000 und Spielstand.“, mit den Titeln aus Component Inventory.
- [ ] **EI-UX-AC-7 (Schrittanzeige)** In der App zeigen die Schritte „1 / 5“ bis „5 / 5“, im Tab „1 / 6“ bis „6 / 6“. Liefert `FAKE_KARTE` beim Beginn für die Linie kein Rechteck, zeigen die Schritte „1 / 4“ bis „4 / 4“ und die Linie erscheint nicht. Im Tab mit `FAKE_SPIELSTAND` L10 zeigen die Schritte „1 / 5“ bis „5 / 5“, und kein Schritt zeigt das Band.
- [ ] **EI-UX-AC-8 (Schlusswort)** In der App und im Tab ohne Speicher trägt Schritt 5 „Los geht’s“ statt „Weiter ›“; im Tab mit Speicher trägt Schritt 5 „Weiter ›“ und Schritt 6 „Los geht’s“. T2-2 trägt „Verstanden“ am Ort von „Weiter ›“ und kein „Überspringen“.
- [ ] **EI-UX-AC-9 (Hervorhebung 17)** In Schritt 5 umgibt ein geschlossener Knochenweiß-Umriss 2 dp die Pillenreihe mit 4 dp Abstand; in Schritt 6 das Hinweisband mit 4 dp Abstand; in T2-2 Zeile 2 des ersten nicht gesperrten Felds mit 4 dp Abstand und Radius 6.
- [ ] **EI-UX-AC-10 (Ring)** In den Schritten 1 bis 4 und T2-1 hat der Ring 2 dp, eine Lücke von 60° oben rechts und 6 dp Abstand zum Rechteck aus `FAKE_KARTE`; außer dem Element liegt die Karte unter 82 % Petrol-Grund.
- [ ] **EI-UX-AC-11 (T2-2 Lage)** Auf `EO_REF` (Sheet eines Hafens, `zeile_h` 60) beginnt die Textkarte in T2-2 nicht über 626 dp; auf `EO_SE` und `EO_KLEIN` nicht über der Unterkante von Feld 1 + 8 dp. Die Hervorhebung der Prognose-Zeile ist in keinem Fixture verdeckt. Die Knopfzeile der Karte liegt in Ebene über der Knopfzeile des Sheets und deckt sie (746–794 / 603–651 / 504–552 dp); Tipps dort erreichen das Sheet nicht.
- [ ] **EI-UX-AC-12 (Eingabe gesperrt)** Während eines Schritts lösen Tipps auf Karte, Leiste, Band und Sheet in `FAKE_17` und `FAKE_KARTE` keinen Treffer aus; nur „Weiter ›“, Schlusswort und „Überspringen“ wirken.
- [ ] **EI-UX-AC-13 (Antwortzeit)** Nach „Weiter ›“ beginnt die Überblendung des Rings im nächsten Bild (≤ 16 ms bei 60 Bildern/s); nach „Weiter ›“ in T2-1 beginnt das Sheet ≤ 33 ms später.
- [ ] **EI-UX-AC-14 (Kein Selbstlauf)** Ein Schritt steht nach 10 min unverändert (zwei Screenshots gleich).
- [ ] **EI-UX-AC-15 (Bewegung reduzieren)** Mit „Bewegung reduzieren“ An zeigt der erste Screenshot nach dem Tipp schon den Endzustand von Abdeckung, Ring und Textkarte; die Antwortzeiten aus EI-UX-AC-13 gelten unverändert.
- [ ] **EI-UX-AC-16 (130 % auf 320)** Mit Schriftrollen × 1,3 auf `EO_KLEIN` steht in T2-2 und Schritt 6 kein abgeschnittener Bedientext; die Knöpfe liegen unverändert bei 424–472 dp bzw. über der Sheet-Knopfzeile; überlanger Text scrollt in der Karte.
- [ ] **EI-UX-AC-17 (Wiederaufnahme)** Wird die App in Schritt 3 geschlossen und neu gestartet, beginnt Teil 1 nach Lauf und Folge bei „1 / 5“; `teil1_fertig` ist false.
- [ ] **EI-UX-AC-18 (Ohne Speicher)** Mit `FAKE_SPIELSTAND` L10 steht nach „Verstanden“ das Gründungsblatt; „Spielstand importieren“ steht mit 40 % und dem Grund „In diesem Fenster wird nichts gesichert.“ und öffnet nichts. Nach der Gründung im Tab hat Teil 1 5 Schritte; „Los geht’s“ in Schritt 5 beendet ihn, und das Band „Speichern nicht möglich“ wird nie hervorgehoben.
- [ ] **EI-UX-AC-19 (Band mit Aktion)** Erscheint in Schritt 2 das Band „Speicher voll“, bleibt Schritt 2 stehen, ein Tipp aufs Band öffnet nichts, und nach „Überspringen“ öffnet ein Tipp aufs Band das Menü Spielstand.
- [ ] **EI-UX-AC-20 (Farbe)** In Teil 1, Anleitung und Ladebildschirm kommt kein Pixel in Zinnober oder Messing vor, außer in der Karte unter der Abdeckung (19 Visual/Audio).
- [ ] **EI-UX-AC-21 (Belege)** Screenshots `ei-laden.png`, `ei-anleitung.png`, `ei-anleitung-menue.png`, `ei-gruendung.png`, `ei-gruendung-klein.png`, `ei-schritt-1.png` bis `ei-schritt-6.png`, `ei-t2-1.png`, `ei-t2-2.png`, `ei-t2-2-se.png`, `ei-t2-2-klein.png`, `ei-klein-130.png` liegen in `production/qa/evidence/`, im Tab und in der App, auf dem iPhone von Hand bestätigt (19 AC-23).
- [ ] **EI-UX-AC-22 (Texte Teil 2)** Mit `FAKE_BRENNPUNKTE` zeigt T2-1 je Art wörtlich den Text aus der Tabelle „T2-1 je Art“: Engpass Rotterdam „Dein erster Brennpunkt. Eine Ecke auf der Karte heißt: hier stockt etwas. In Rotterdam ist ein Engpass.“; Frachtberg Hamburg, Linie Nord „Dein erster Brennpunkt. Hier stockt etwas. In Hamburg türmt sich Fracht für Linie Nord.“; Linie Süd hinkt, unterbesetzt, fast leer mit den Texten der Tabelle. Nur der Engpass-Text enthält „Ecke“. T2-2 zeigt „Vor dem Bestätigen steht die Prognose: so wirkt die Maßnahme voraussichtlich. Wähle selbst, oder schließe.“

---

## Open Questions

| Nr. | Frage | Empfehlung | Besitzer | Klären bis |
| ---- | ---- | ---- | ---- | ---- |
| EI-UX-OQ-1 | ~~T2-1 „{Ort} hat {Art}.“ ergibt bei manchen Arten keinen Satz („Linie Süd hat Hinkt“; „Rotterdam hat Engpass“ ohne Artikel). Außerdem trägt nur ein Engpass die Raute; „Eine Ecke auf der Karte“ passt nicht zu einem Brennpunkt ohne Raute (`brennpunkt.md`, Component Inventory: Raute nur bei Engpass).~~ **Entschieden (Entscheidung des Nutzers 2026-12-10):** Empfehlung übernommen. Je Art ein ganzer Text mit eigenem Schlüssel (`ei_t2_art_engpass`, `_frachtberg`, `_hinkt`, `_unterbesetzt`, `_leer`); der Satz über die Ecke nur bei Engpass, sonst „Hier stockt etwas.“ **Erledigt:** Component Inventory (Tabelle „T2-1 je Art“), Wireframe 5, Localization, EI-UX-AC-22; Nachzug in 19 Regel 10. | Je Art einen ganzen Satz als Schlüssel (`ei_t2_art_engpass` usw.) und den Satz über die Ecke nur bei Engpass; sonst „Hier stockt etwas.“ Nachzug in 19 Regel 10. | `game-designer`, `writer` | erledigt |
| EI-UX-OQ-2 | ~~19 Regel 5: Die Textkarte liegt bei offenem Sheet „über dessen Primärknopf“. Liegt sie räumlich darüber, verdeckt sie auf SE und 320 × 568 die Prognose-Zeile von Feld 1.~~ **Entschieden (Entscheidung des Nutzers 2026-12-10):** Empfehlung übernommen (Variante A in `einstieg-block3.png`). Die Karte liegt in Ebene über der Knopfzeile des Sheets und deckt sie; die Prognose-Zeile bleibt frei. **Erledigt:** Layout Zones, Wireframe 6, EI-UX-AC-11; Nachzug in 19 Regel 5 und AC-6. | „über“ als Ebene lesen: Karte deckt die Knopfzeile des Sheets (Layout Zones). Wortlaut in 19 auf „über der Knopfzeile des Sheets, sie deckend“ nachziehen. | `game-designer`, `ux-designer` | erledigt |
| EI-UX-OQ-3 | Wo liegt das Teilen-Symbol in Safari der aktuellen iOS-Version, und heißt der Eintrag noch „Zum Home-Bildschirm“? Ändert sich das mit iOS, ist der Text falsch. | Am Gerät prüfen; Text ohne Ortsangabe („unten“) lassen, wie im Entwurf. | `ux-designer` am Gerät | vor dem Vertical Slice |
| EI-UX-OQ-4 | ~~Titel des Gründungsblatts fehlt in 18 (nur „Titel“).~~ **Entschieden (Entscheidung des Nutzers 2026-12-10):** Empfehlung übernommen, Titel „Deine Reederei“. **Erledigt:** Wireframe 3, Component Inventory, EI-UX-AC-4; Nachzug in 18 UI Requirements. | „Deine Reederei“ (nicht „Reederei gründen“, das ist der Knopf). Nachzug in 18. | `game-designer` | erledigt |
| EI-UX-OQ-5 | ~~Namensfeld und Tupfen des Gründungsblatts liegen bei der Reihenfolge aus 18 über `daumen_oben` (17 Regel 1).~~ **Entschieden (Entscheidung des Nutzers 2026-12-10):** Empfehlung übernommen. Das Namensfeld ist eine Ausnahme von 17 Regel 1 nach E7; der Bedienbereich des Blatts ist so gerechnet, dass die Tupfenreihe unter `daumen_oben` liegt (Tupfen ab 587 / 444 / 297 dp, `daumen_oben` des Blatts 555,7 / 444 / 297). **Erledigt:** Layout Zones, Wireframe 3, Checkliste Touch, EI-UX-AC-4; Nachzug in 18 UI Requirements und in der Liste von 17 Regel 1. | Namensfeld als E7-Ausnahme werten (Tastatur ersetzt den Daumenbereich); `bedien_h` des Blatts so rechnen, dass die Tupfenreihe unter `daumen_oben` liegt. Nachzug in 17 oder 18. | `ux-designer`, `game-designer` | erledigt |
| EI-UX-OQ-6 | ~~T2-2 „so viel bringt die Maßnahme voraussichtlich“ klingt nach einem Betrag; die Prognose zeigt nie eine Zahl (Säule 3; `player-journey.md`, Phase 3).~~ **Entschieden (Entscheidung des Nutzers 2026-12-10):** Empfehlung übernommen, T2-2 „Vor dem Bestätigen steht die Prognose: so wirkt die Maßnahme voraussichtlich. Wähle selbst, oder schließe.“ **Erledigt:** Component Inventory, Wireframe 6, Localization, EI-UX-AC-22; Nachzug in 19 Regel 10. | „so wirkt die Maßnahme voraussichtlich“. Nachzug in 19 Regel 10. | `game-designer` | erledigt |
| EI-UX-OQ-7 | ~~Schritt 6 im Tab ohne Speicher (L10): Das Band heißt dann „Speichern nicht möglich“, der Text spricht von „Probe im Browser“ und Umzug.~~ **Entschieden (Entscheidung des Nutzers 2026-12-10):** Empfehlung übernommen. Ohne Speicher (L10) entfällt Schritt 6 auch im Tab; Teil 1 hat 5 Schritte. **Erledigt:** Purpose, Schrittanzeige, States & Variants (Tab, 6 Schritte, Ohne Speicher), EI-UX-AC-7, -8, -18; Nachzug in 19 Regel 7. | Schritt 6 ohne Speicher überspringen (Band ohne Umzug-Weg); Nachzug in 19 Regel 7. | `game-designer` | erledigt |
| EI-UX-OQ-8 | Ist AccessKit im Godot-Web-Export aktiv, auch wenn das MVP keinen Screenreader vorsieht? Dann bräuchte die Sperre des Schritts einen leeren Fokusbaum. | Im UI-Spike prüfen; falls aktiv, Fokus-Reihenfolge aus der Checkliste umsetzen. | `technical-director`, `ui-programmer` | vor dem ersten UI-Spike |
| EI-UX-OQ-9 | Liegen Heimathafen, Startlinie, Startschiff und Frachtpunkte in der Übersicht auf allen Fixtures über der Oberkante der Textkarte (555 / 412 / 313 dp)? Regel 6 verbietet das Verschieben der Karte während eines Schritts. | Mit den Weltdaten im Mockup messen; liegt ein Element darunter, ruft Einstieg vor dem Teil „Welt“ mit `sheet_oben` = Oberkante der Textkarte (Karte, `auto_versatz`). Nachzug in 15 und 19. | `ux-designer`, Karte | vor dem Vertical Slice |
| EI-UX-OQ-10 | Neue Muster Textkarte, Hervorhebung, nummerierte Lesezeile, Vollbild-Zustand und Tupfen in `interaction-patterns.md` aufnehmen (PB-OQ-2). | Nach Freigabe dieser Spec. | `ux-designer` | nach Freigabe |
| EI-UX-OQ-11 | Nach Freigabe: OQ-PJ-6 schließen; 19 OQ-9 als beantwortet markieren (Band beendet keinen Schritt); HB-OQ-7 schließen (4 dp); SP-OQ-1 nachprüfen (19 Regel 4 und AC-2 nennen schon „Sheet“). | – | `ux-designer`, Nutzer | nach Freigabe |
| EI-UX-OQ-12 | Gilt für die Android-Anleitung später `beforeinstallprompt` (19 OQ-2)? Diese Spec zeigt bis dahin den allgemeinen Text. | offen lassen bis zum Spike | `ux-designer` | Prüfpunkt A |
