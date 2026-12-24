# UX Spec: Einstieg

> **Status**: Approved (vom Nutzer am 2026-12-10 freigegeben nach UX-Review Lauf 1 und Lauf 2; offen bleiben EI-UX-OQ-3, -8 bis -13 und -15 bis -17)
> **Author**: Nutzer + Claude (`/ux-design`, `ux-designer`-Linse; Lean-Modus)
> **Last Updated**: 2026-12-24 (erstes Ziel „Dichterer Takt“, zweites Schiff im Ziel Fernlinie, Zielzeile in der Nahsicht ausgeblendet: Wireframes 9 und 9b, Texte der Ziele, Interaction Map, Data Requirements, EI-UX-AC-36 und -38, EI-UX-OQ-18 und -19 erledigt; Entscheidung des Nutzers 2026-12-24, neuer Einstieg); zuvor 2026-12-24 (neuer Einstieg: Eröffnung mit Kopfzeile statt der Schritte 1 bis 5, Zielkarte und Zielzeile, Rückblick; Wireframes 4, 4b, 5, neu 9 und 10, Layout Zones, Texte, States, ACs, neu EI-UX-AC-31 bis -40, EI-UX-OQ-18 bis -20; Entscheidung des Nutzers 2026-12-24, neuer Einstieg); zuvor 2026-12-23 („Was ist neu“ nach 19 Regel 14: Navigation, Eingänge, Ausgänge, States, EI-UX-AC-30; Entscheidung des Nutzers 2026-12-23); zuvor 2026-12-22 (Schritt 4 ohne Frachtpunkte: Ring um den Heimathafen, neuer Ersatztext; EI-UX-OQ-17 erledigt, weicher Rand 6 dp; Entscheidung des Nutzers 2026-12-22); zuvor 2026-12-10 (UX-Review Lauf 2 eingearbeitet, `design/ux/reviews/einstieg-review-log.md`, letzter Lauf: Blocker 1 und Hinweis 2 nach Entscheidung des Nutzers 2026-12-10 (EI-UX-OQ-14, entschieden und erledigt): Solange keine Welt angelegt oder geladen ist, bewirkt ein Tipp auf jedes Hinweisband nichts; Wireframe 1, States, Interaction Map, EI-UX-AC-27 (bei leerem Speicher, L10, Schreibfehler der neuen Welt); Nachzug in S (Regel 18, UI Requirements, Meldungen), 17 (Regel 21), `hauptbildschirm.md` und `spielstand.md`; Hinweis 3 Zeilen des Satzes je Grund und Fixture, L4 auf 320 × 568 mit 3 Zeilen und `sheet_oben` 321,5, Localization; Hinweis 4 als EI-UX-OQ-16; Hinweis 5 Kern als Quelle von Datum und Uhrzeit, Localization-Zeile für den Satz nach „Nein“; Hinweis 6 weicher Rand zwischen Rechteck und Ring, Ring über voller Abdeckung, 6,48:1 gilt (Nachzug 19 als EI-UX-OQ-17); Status bleibt In Design); zuvor 2026-12-10 (UX-Review Lauf 1 eingearbeitet, `design/ux/reviews/einstieg-review-log.md`: Blocker 1 Meldebildschirm und Uhr-Rückfrage als Sheets von 17 über dem Ladebildschirm mit Wireframes 7 und 8, Inventar, Zuständen L4 bis L9, Interaktion und EI-UX-AC-23 bis -26, Nachzug Gaps in `interaction-patterns.md`; Blocker 2 Band „Probe im Browser“ im Tab ab dem Start, ohne Wirkung bis zur Welt, Entscheidung des Nutzers 2026-12-10, EI-UX-AC-27; Blocker 3 Variante Menü ohne Speicher mit gesperrtem „Exportieren“, EI-UX-AC-28; Hinweise 5 und 7 bis 14 eingearbeitet (T2-2 dämpft das Sheet, höchstens drei Sätze mit Nachzug in 19 UI Requirements, ein Maß in EI-UX-AC-11, Auslöser ohne Speicher mit EI-UX-AC-29, HB-OQ-5 als Besitzer, Musterbezüge in EI-UX-OQ-10, Kontraste gerechnet, Textkarte 155 dp, Richtzahlen ergänzt); Hinweise 4 und 6 betreffen nur Mockups; Status bleibt In Design); zuvor 2026-12-10 (Entscheidung des Nutzers 2026-12-10: Empfehlungen zu EI-UX-OQ-1, -2, -4, -5, -6 und -7 übernommen; T2-1 je Art ein ganzer Satz, Textkarte in T2-2 deckt die Knopfzeile des Sheets, T2-2-Text „so wirkt“, Titel „Deine Reederei“, Namensfeld als Ausnahme nach E7 mit Maßen des Gründungsblatts, ohne Speicher kein Schritt 6; Nachzüge in 19, 18 und 17); zuvor 2026-12-10 (Entwurf; schließt nach Freigabe OQ-PJ-6 in `design/player-journey.md`)
> **Journey Phase(s)**: Phase 1 „Erster Kontakt“ (Besuch 1, Tag 0: Installationsanleitung, Gründungsblatt, Eröffnung, erstes Ziel), Phase 2 „Orientierung“ (Ziele) und Beginn von Phase 3 „Erste Meisterschaft“ (Einstieg Teil 2 beim ersten echten Brennpunkt) (`design/player-journey.md`, Phasen 1 und 3, Critical Moments)
> **Platform Target**: wie `design/ux/hauptbildschirm.md`: Web-Export (Godot 4.7.2) für iPhone Safari, Tab und Home-Screen-App; nur Hochformat; nur Touch mit einem Finger
> **Template**: UX Spec
> **Quellen**: `design/gdd/einstieg.md` (19), `design/gdd/reederei-identitaet.md` (18), `design/gdd/entscheidungs-oberflaeche.md` (17), `design/gdd/spielstand.md` (S), `design/gdd/karte-und-netzdarstellung.md` (15), `design/player-journey.md`, `design/accessibility-requirements.md`, `design/art/art-bible.md` Abschnitte 2 bis 4, `design/registry/entities.yaml`
> **Mockups**: `design/ux/mockups/einstieg-block1.png` (Laden, Anleitung, Gründungsblatt; Band im Tab ab dem Start), `einstieg-block2.png` (früherer Teil 1, seit 2026-12-24 ersetzt; nur Schritt 6 gilt noch, jetzt E5), `einstieg-block3.png` (Teil 2, Variante A nach Entscheidung des Nutzers 2026-12-10, T2-1 für die Art Engpass), `einstieg-block4.png` (Meldung L4 und L7, Uhr-Rückfrage L8 und nach „Nein“, Anleitung aus dem Menü ohne Speicher; Stand UX-Review Lauf 1). Bei Abweichungen gelten Wireframes und Tabellen dieser Spec
> **Baut auf**: `design/ux/hauptbildschirm.md` (Leiste, Zonen, Schriftrollen, Hinweisband, Hervorhebung), `design/ux/brennpunkt.md` (Brennpunkt-Sheet, Prognose-Zeile, Feldhöhe), `design/ux/spielstand.md` (Menü Spielstand, Sheet „Speichern nicht möglich“, Umzug), `design/ux/interaction-patterns.md` (R1, R4, E6, E7, L1, L3)

Diese Spec deckt die Bildschirme von Einstieg ab: Ladebildschirm, Installationsanleitung (beim Start und aus dem Menü Spielstand), Meldebildschirm und Uhr-Rückfrage (Sheets von 17 über dem Ladebildschirm, 19 Visual/Audio; Wireframes 7 und 8), die Eröffnung mit Kopfzeile und Textkarte, die Zielkarte und die Zielzeile, die Textkarte mit Schrittanzeige für Teil 2 sowie den Platz des Gründungsblatts im Ablauf (19, UI Requirements). Das Gründungsblatt selbst gehört Reederei-Identität; diese Spec zeigt es nur im Ablauf des Einstiegs. Ablauf, Bedingungen und Zustände gehören dem GDD; diese Spec legt Texte, Form, Ort und Maße fest (19 Regel 7: „Texte sind vorläufig und gehören in die UX-Spezifikation“).

**Kennzeichnung.** „Spec-Entscheidung“ heißt: Das GDD lässt die Frage offen, diese Spec entscheidet sie und nennt den Grund. Wo die Spec dem GDD widersprechen müsste, steht stattdessen eine Open Question mit Empfehlung.

---

## Purpose & Player Need

**Installationsanleitung.** Der Spieler öffnet das Spiel zum ersten Mal, meist im Safari-Tab (`player-journey.md`, Phase 1). Er muss erfahren, dass sein Stand nur in der App dauerhaft sicher ist, und wie er sie installiert. Ein Install-Knopf ist auf iOS nicht möglich (19 Regel 3). Ohne die Anleitung bleibt er im Tab, und Safari kann den Stand löschen, ohne dass ein Hinweis möglich ist (`player-journey.md`, Critical Moments; 19 Edge Cases).

**Gründungsblatt im Ablauf.** Der Spieler gibt seiner Reederei Name und Hausfarbe; der Heimathafen ist im MVP fest Hamburg (18 Summary). Es ist die einzige Abfrage des Einstiegs (19 Overview). Emotionaler Kern: „Das ist meine Reederei.“ (`player-journey.md`, Critical Moments).

**Eröffnung, Teil 1** (Entscheidung des Nutzers 2026-12-24, neuer Einstieg). Der Spieler fragt: *„Was ist das hier, und muss ich mich jetzt um etwas kümmern?“* (`player-journey.md`, Phase 1). Er tippt „Leinen los“ und sieht in etwa 17 Sekunden, was das Spiel ausmacht: Ladung an Bord, Fahrt, Ankunft, Einnahmen (19 Regel 7). Im Tab folgt der Hinweis auf den begrenzten Speicher (E5).

**Ziele** (Entscheidung des Nutzers 2026-12-24, neuer Einstieg). Danach fragt er: *„Und jetzt?“* Die Zielkarte nennt immer genau einen nächsten Schritt mit Stand (19 Regeln 15 und 16). Vor dem ersten Brennpunkt erklärt sie auch, wofür Frachtpunkte und die Pille „Brennpunkte“ stehen (19 AC-24).

**Textkarte, Teil 2.** Beim ersten echten Brennpunkt fragt der Spieler: *„Was hilft hier, und was würde es bringen?“* (`player-journey.md`, Phase 3; `brennpunkt.md`). Der Lotse zeigt die Marke und die Prognose-Zeile und lässt dann los: Der Spieler wählt selbst oder schließt (19 Regeln 10, 11).

Gefühl über alle Bildschirme: „Leinen los“, dann ein Lotse, der zeigt und wartet; nichts drängt. Von allein laufen nur Beladen und Fahrt, beide überspringbar (19 Game Feel).

---

## Player Context on Arrival

- **Ladebildschirm:** bei jedem Start, vor allem anderen (19 Regel 1).
- **Installationsanleitung:** Erster Start im Tab, Speicher leer (19 Regel 2, L3); oder später im Tab über Menü Spielstand → „In die App umziehen“ (19 Regel 3; `spielstand.md`, Navigation). Stimmung: neugierig und vorsichtig skeptisch; der Spieler kennt mobile Reedereispiele mit Timern (`player-journey.md`, Phase 1).
- **Meldebildschirm und Uhr-Rückfrage:** beim Start nach L4 bis L9 (19 Regel 2), die Uhr-Rückfrage auch mitten im Besuch, wenn der Kern beim Übergang nach Nachholen eine unplausible Uhr findet (19 Edge Cases, Unterbrechungen). Stimmung: verunsichert, „ist mein Spiel weg?“; der erste Satz sagt deshalb, dass der Stand unverändert ist, wo das stimmt.
- **Gründungsblatt:** direkt nach der Anleitung („Im Browser probieren“) oder beim ersten Start in der App (L2), nach L10 ohne Speicher, oder aus der Meldung über „Neue Welt“ (19 Regel 2; 18 Regel 2).
- **Teil 1 (Eröffnung):** direkt nach dem Abgleiten des Gründungsblatts, bei jeder neuen Welt (19 Regel 4). Nach dem Laden läuft sie nie nach (19 Edge Cases). Als Rückblick über Kontor → „Einstieg wiederholen“ (19 Regel 13). (Entscheidung des Nutzers 2026-12-24, neuer Einstieg)
- **Ziele:** in Ruhe, direkt nach der Eröffnung als Karte, in späteren Besuchen als Zeile (19 Regel 16). Stimmung: „Das kann ich als Nächstes tun“, ohne Frist.
- **Teil 2:** frühestens im Besuch nach der Gründung, vielleicht erst Tage später (19 OQ-4; `player-journey.md`, OQ-PJ-1). Der Spieler kommt aus Lauf, Rückkehr und Folge (16, 17 Regel 18) und ist in Ruhe. Stimmung: aufmerksam, „zum ersten Mal klemmt etwas“ (`player-journey.md`, Phase 3).
- **Freiwillig oder geschickt:** Alles außer „Einstieg wiederholen“ kommt von selbst. Überspringen lassen sich E2, E3 und T2-1; die Zielkarte klappt mit „Später“ oder „Zur Karte“ ein (19 Regeln 7, 10, 16).

---

## Navigation Position

Einstieg ist die Ablaufsteuerung vor und über dem Hauptbildschirm; er hat keine eigene Ebene im Stapel von 17 (19 Overview).

- Start: **Ladebildschirm** → genau ein Bildschirm nach 19 Regel 2: Karte (L1), **Gründungsblatt** (L2, L10 nach dem Sheet „Speichern nicht möglich“), **Installationsanleitung** (L3), **Meldebildschirm** (L4 bis L7, L12), **Uhr-Rückfrage** (L8, L9).
- **Installationsanleitung** → „Im Browser probieren“ → **Gründungsblatt** → **Teil 1** (E1 bis E4, im Tab E5) → Ruhe (Hauptbildschirm) mit **Zielkarte**.
- Ruhe → Zielkarte → „Takt ändern“ oder „Schiff zuteilen“ → Linien-Panel von 17; „Investieren“ → Investieren-Blatt von 17; „Ansehen“ → Brennpunktliste von 17; „Später“, „Zur Karte“ → **Zielzeile** → Tipp → Zielkarte (19 Regel 16).
- Ruhe → (Bedingung 19 Regel 9) → **Teil 2**: T2-1 über der Karte → Brennpunkt-Sheet als Ebene 1 mit T2-2 → Sheet bleibt offen.
- Ruhe (erster Eintritt), neue Version → Sheet **„Was ist neu“** → „Weiter“ → Ruhe (19 Regel 14).
- Kontor → „Einstieg wiederholen“ → Stapel schließt → **Rückblick** (E2 bis E4, im Tab E5) → ggf. **Teil 2** (19 Regel 13).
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
| Ladebildschirm | L4 bis L7, L12 (gescheitert) | Meldebildschirm (Wireframe 7) | 19 Regel 2 |
| Ladebildschirm | L8 (Uhr unplausibel), L9 (Ungültige Geräteuhr) | Uhr-Rückfrage (Wireframe 8) | 19 Regel 2 |
| Karte, ein Schritt oder ein Sheet | Kern wechselt nach Laden mit Uhr-Rückfrage | Ladebildschirm mit Uhr-Rückfrage; ein Schritt endet, Werte unverändert | 19 Edge Cases (Unterbrechungen) |
| Gründungsblatt | Bestätigung beider Plätze, Kern Live, Blatt abgeglitten | Teil 1, E1 (bei jeder Gründung) | 19 Regel 4 |
| Gründungsblatt (ohne Speicher, L10) | Kern Live, Blatt abgeglitten; keine Platzbestätigung, weil nichts geschrieben wird (Spec-Entscheidung, Nachzug in 19 offen: EI-UX-OQ-13) | Teil 1, E1 | 19 Edge Cases „IndexedDB fehlt“; 18 States „Gegründet ohne Platzbestätigung“ |
| Ruhe | Bedingung 19 Regel 9 an einem der vier Prüfzeitpunkte | Teil 2, T2-1 | 19 Regel 9 |
| Ruhe (erster Eintritt) | gültiger Stand mit `teil1_fertig` false | im Tab mit Speicher nur E5, danach Zielkarte; in der App sofort Zielkarte | 19 Edge Cases |
| Ruhe | ein Ziel ist offen | Zielkarte oder Zielzeile | 19 Regel 16 |
| Ruhe (erster Eintritt) | gültiger Stand mit `teil1_fertig` true, Version höher als die gemerkte | Sheet „Was ist neu“ (Ebene 1), vor Teil 2 | 19 Regel 14 |
| Kontor | „Einstieg wiederholen“ | Rückblick ab E2 | 19 Regel 13 |
| Kontor | „Was ist neu“ | Sheet „Was ist neu“ (Ebene 2), alle Versionen | 19 Regel 14; `kontor.md` |
| Menü Spielstand (Tab) | „In die App umziehen“ | Installationsanleitung, Variante Menü | 19 Regel 3; `spielstand.md` |

**Ausgänge**

| Von | Nach | Auslöser | Hinweis |
| ---- | ---- | ---- | ---- |
| Installationsanleitung (Start) | Gründungsblatt | „Im Browser probieren“ | einziger Knopf (19 Regel 3) |
| Installationsanleitung (Start) | Home-Bildschirm von iOS | Spieler folgt den drei Schritten | das Spiel sieht das nicht; die App startet mit leerem Speicher (L2) |
| Installationsanleitung (Menü, mit Speicher) | Export (`spielstand.md`) | „Exportieren“ | Export als Ebene 2; „‹ Zurück“ führt zur Anleitung. Ohne Speicher ist „Exportieren“ gesperrt (Wireframe 2c) |
| Installationsanleitung (Menü) | Menü Spielstand | „Schließen“ oder „‹ Zurück“ | nichts geschrieben |
| Meldebildschirm | Export-Sheet (`spielstand.md`, SL1; bei L6 Zustand 3 Rohexport) | „Exportieren ›“ bzw. „Rohexport ›“ | Export als Ebene 2; „‹ Zurück“, Griff und Systemgeste führen zur Meldung zurück, nie auf den leeren Ladebildschirm (Spec-Entscheidung) |
| Meldebildschirm | Ladebildschirm, neue Verteilung | „Neu laden“ | Seite lädt neu (19 States: Meldung → Laden) |
| Meldebildschirm (L4 bis L6) | Gründungsblatt mit „Abbrechen“ | „Neue Welt“ | „Abbrechen“ führt zur Meldung zurück; nach „Reederei gründen“ folgt der Bestätigungsstreifen „Neue Welt“ von Spielstand (18 Regel 2, AC-19, AC-20) |
| Uhr-Rückfrage (L8) | Ladebildschirm, Kern holt nach, dann Verteilung | „Ja, stimmt“ | Antwort an Spielstand; **unumkehrbar**, die Spielzeit kann danach nicht zurück (Kern, Edge Cases Uhr) |
| Uhr-Rückfrage (L8) | Uhr-Rückfrage im Zustand „Nein“ (Hinweis ohne Knöpfe) | „Nein“ | Antwort an Spielstand; der Kern rechnet nicht und fragt beim nächsten Start erneut (Spec-Entscheidung zum Bild danach, EI-UX-OQ-15) |
| Uhr-Rückfrage (L9, nach „Nein“) | – | keiner | nur durch neues Öffnen des Spiels (19 UI Requirements: „bei ungültiger Uhr keine“) |
| Gründungsblatt | Import-Sheet (S Regel 16) | „Spielstand importieren“ | Abbrechen führt zurück aufs Blatt (19 Edge Cases) |
| E2, E3 | E4, Schlussbild | „Überspringen“ | nie über E4 hinaus (19 Regel 7) |
| Teil 1 | Ruhe mit Zielkarte | „Weiter ›“ in E4, im Tab „Los geht’s“ in E5 | **setzt `teil1_fertig` true** (19 Regel 8) |
| Zielkarte | Linien-Panel (Ebene 1) | „Takt ändern“ (Startlinie), „Schiff zuteilen“ (Linie ohne Schiff) | öffnet nur, ohne Vorauswahl; das Kommando gibt der Spieler dort (19 Regel 6) |
| Zielkarte | Investieren-Blatt (Ebene 2 über Kontor) | „Investieren“ | öffnet nur; das Kommando gibt der Spieler dort (19 Regel 6) |
| Zielkarte Z2 | Brennpunktliste | „Ansehen“ | nur, wenn die Liste nicht leer ist |
| Zielkarte | Zielzeile | „Später“, „Zur Karte“ | nichts geschrieben |
| T2-1 | Brennpunkt-Sheet mit T2-2 | „Ansehen“ | Sheet ersetzt den Stapel (19 Regel 10) |
| T2-1 | Ruhe | „Überspringen“ | **setzt `teil2_fertig` true** (19 Regel 11) |
| T2-2 | Brennpunkt-Sheet, volle Kontrolle | „Verstanden“ | **setzt `teil2_fertig` true**; Sheet bleibt offen (19 Regel 11) |
| „Was ist neu“ (Ebene 1) | Ruhe | „Weiter“, Griff, Tipp auf die freie Karte, Systemgeste | die Version ist seit dem Öffnen gemerkt (19 Regel 14) |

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
y=47   │ ╭──────────────────────────────────╮ │
       │ │ (!) Probe im Browser · …       › │ │  nur im Tab (S Regel 18), REF 47–79,
y=79   │ ╰──────────────────────────────────╯ │  Tipp ohne Wirkung bis zur Welt
y≈422  │         OCEAN TRADE DOMINION         │  Schriftzug mittig, Knochenweiß,
       │                                      │  gesperrt gesetzt
       │                                      │  kein Bedienelement, keine Bewegung
y=844  └──────────────────────────────────────┘
```

Hinweisbänder von Spielstand dürfen über dem Ladebildschirm stehen (19 Regel 1). Im Safari-Tab steht das Band „Probe im Browser“ ab dem Start (S Regel 18), also schon über dem Ladebildschirm (REF 47–79, SE und 320 × 568 20–52; `hauptbildschirm.md`), und ebenso über Anleitung, Gründungsblatt, Meldebildschirm und Uhr-Rückfrage. Solange keine Welt angelegt oder geladen ist, bewirkt ein Tipp auf **jedes** Hinweisband nichts, wie während eines Einstieg-Schritts: auf „Probe im Browser“, auf „Speichern nicht möglich“ nach L10 über dem Gründungsblatt und nach einem gescheiterten Schreiben der neuen Welt über dem Ladebildschirm, auf „Exportiert, weiter in der App“ nach einem Export aus der Meldung und auf jedes andere Band, auch über Meldebildschirm und Uhr-Rückfrage (Entscheidung des Nutzers 2026-12-10, Review-Befund 2 aus Lauf 1; erweitert auf alle Bänder: Entscheidung des Nutzers 2026-12-10 (EI-UX-OQ-14)). „Keine Welt“ heißt: Ladebildschirm, Anleitung (Variante Start), Gründungsblatt vor dem Gründen, Meldebildschirm, Uhr-Rückfrage und der Ladebildschirm nach gescheitertem Schreiben bis zum Neuladen. Nach der Gründung ohne Speicher (L10) läuft die Welt im Arbeitsspeicher; dort öffnet der Tipp nach Teil 1 das Menü Spielstand ohne Speicher (`spielstand.md`, UR15). Schriftzug: Spec-Entscheidung 28 dp halbfett, Laufweite +15 %, Mittelpunkt in der Bildmitte (19 Visual/Audio nennt nur „gesperrt gesetzt“).

**2 · Installationsanleitung, Variante Start (Tab, leer; REF)**

```text
y=0    ┌──────────────────────────────────────┐
       │ 9:41                          ●●● ▮  │  Safe Area oben (47)
y=47   │ ╭──────────────────────────────────╮ │
       │ │ (!) Probe im Browser · …       › │ │  Band ab dem Start (S Regel 18),
y=79   │ ╰──────────────────────────────────╯ │  Tipp ohne Wirkung bis zur Welt
       │         OCEAN TRADE DOMINION         │  Ladebildschirm bleibt dahinter
y≈470  │╭────────────────────────────────────╮│  sheet_oben (Richtwert, Kopf misst)
       ││ Als App installieren                ││  Titelzeile 44, kein Griff
       ││ Dein Spielstand ist nur in der App  ││  Lesezeile, Rolle Feld
       ││ dauerhaft sicher.                   ││
       ││ (1) Tippe auf das Teilen-Symbol [⍐].││  Schritt 44, Ziffer im Kreis 24
       ││ (2) Wähle „Zum Home-Bildschirm“.    ││  Schritt 44
       ││ (3) Öffne Ocean Trade Dominion vom  ││  Schritt 44 (bricht um)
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

**2b · Installationsanleitung, Variante Menü (Tab mit Speicher, Ebene 2; REF)**

```text
y≈420  ╭─────────────── ═══ ──────────────────╮  sheet_oben; Griff 12
       │ ‹ Zurück  Als App installieren       │  Titelzeile 44
       │ Dein Spielstand ist nur in der App   │
       │ dauerhaft sicher.                    │
       │ Exportiere zuerst deinen Stand. In   │  Lesezeile Export-Hinweis
       │ der App holst du ihn mit „Spielstand │  (Spec-Entscheidung)
       │ importieren“ zurück.                 │
       │ (1) Tippe auf das Teilen-Symbol [⍐]. │
       │ (2) Wähle „Zum Home-Bildschirm“.     │
       │ (3) Öffne Ocean Trade Dominion vom ..│  bricht um, nie gekürzt
y=555,7│- - - - - - - - - - - - - - - - - - - │  daumen_oben
y=746  │ ╭──────────────╮ ╭────────────────╮  │
       │ │  Schließen   │ │  Exportieren   │  │  Knopfzeile E6: sekundär links,
y=794  │ ╰──────────────╯ ╰────────────────╯  │  primär rechts
y=810  ╰──────────────────────────────────────╯
```

**2c · Installationsanleitung, Variante Menü ohne Speicher (Tab, L10, Ebene 2; REF)** — Review-Befund 3, Spec-Entscheidung des Nutzers 2026-12-10. Der Eintrag „In die App umziehen“ bleibt im Menü frei (`spielstand.md`, UR15); die Anleitung zeigt statt des Export-Hinweises den Satz zum leeren Fenster, und „Exportieren“ ist nach L3 gesperrt.

```text
y≈396  ╭─────────────── ═══ ──────────────────╮  sheet_oben (Richtwert, Kopf misst)
       │ ‹ Zurück  Als App installieren       │  Titelzeile 44
       │ Dein Spielstand ist nur in der App   │  Lesezeile Sicherheit (Rolle Feld)
       │ dauerhaft sicher.                    │
       │ In diesem Fenster ist nichts         │  Lesezeile statt Export-Hinweis,
       │ gesichert. In der App beginnst du    │  Rolle Nebentext (Spec-Entscheidung)
       │ mit einer neuen Welt.                │
       │ (1) Tippe auf das Teilen-Symbol [⍐]. │
       │ (2) Wähle „Zum Home-Bildschirm“.     │
       │ (3) Öffne Ocean Trade Dominion vom ..│
y=555,7│- - - - - - - - - - - - - - - - - - - │  daumen_oben
y=722  │     In diesem Fenster wird nichts …  │  Grund nach L3 (im Bild ganz, einzeilig), 24 dp, Rolle
y=746  │ ╭──────────────╮ ╭────────────────╮  │  Nebentext Knochenweiß, rechtsbündig
       │ │  Schließen   │ │  Exportieren   │  │  „Exportieren“ 40 %, ohne Wirkung
y=794  │ ╰──────────────╯ ╰────────────────╯  │
y=810  ╰──────────────────────────────────────╯
```

Der Grund steht als eigene Zeile direkt über der Knopfzeile, weil unter ihr nur `rand_unten` liegt (L3: „darunter oder am Knopf“; Spec-Entscheidung). Er läuft über die volle Innenbreite, rechtsbündig unter dem Ende von „Exportieren“, und ist auf allen Fixtures einzeilig (40 Zeichen, etwa 224 dp in Rolle Nebentext; 320 × 568 hat 288 dp). Die Zeile zählt zum Bedienbereich: Knopfzeile 64 + Grund 24 = 88 dp, weit unter dem Drittel; `daumen_oben` bleibt 555,7 / 451,3 / 385,3. Lage REF: Grund 722–746, Knöpfe 746–794; SE 579–603 und 603–651; 320 × 568 480–504 und 504–552.

**3 · Gründungsblatt im Ablauf (erster Start, leer; REF)** — Form und Inhalt gehören 18; hier nur, wie es im Einstieg erscheint, mit den Maßen aus Layout Zones (Entscheidung des Nutzers 2026-12-10, EI-UX-OQ-5).

```text
y=0    ┌──────────────────────────────────────┐
       │ (!) Probe im Browser · …           › │  nur im Tab: Band (über der Abdeckung),
       │                                      │  Tipp ohne Wirkung bis zur Welt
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

**4 · Eröffnung, E3 „Fahrt“ (App, REF)** (Entscheidung des Nutzers 2026-12-24, neuer Einstieg)

```text
y=0    ┌──────────────────────────────────────┐
y=47   │ Do 00:02 · Zeitraffer    Kasse 100 000│  Kopfzeile der Eröffnung, 24 dp,
y=71   ├──────────────────────────────────────┤  immer eine Zeile (Layout Zones)
       │                                      │
       │   Hamburg ●                          │  Ausschnitt mit beiden Häfen,
       │            ╲                         │  keine Abdeckung, kein Ring;
       │             ▶                        │  Bild gehört der Karte (Regel 21)
       │               ╲                      │
       │                ● Rotterdam           │
y=555,5│ ╭──────────────────────────────────╮ │  Textkarte wie bisher
       │ │ Leinen los nach Rotterdam        │ │  Titel ohne Schrittanzeige
       │ │ In echt dauert das fast drei     │ │
       │ │ Stunden. Heute siehst du es im   │ │
       │ │ Zeitraffer.                      │ │
y=666  │ │ ╭────────────╮                   │ │  nur „Überspringen“; bei reduzierter
       │ │ │Überspringen│                   │ │  Bewegung rechts „Weiter ›“
y=730  │ ╰──────────────────────────────────╯ │
y=738  ├──────────────────────────────────────┤  Leiste ohne Wirkung
```

E1 trägt „Leinen los“ rechts, E4 „Weiter ›“ rechts; beide haben links keinen Knopf. In E4 zeigt die Kopfzeile „Do 01:20“ und „Kasse 100 000 + 6 300“.

**4b · Eröffnung im Tab** (Entscheidung des Nutzers 2026-12-24, neuer Einstieg): Das Band „Probe im Browser“ bleibt bei 47–79. Die Kopfzeile steht darunter bei 79–103 (SE und 320 × 568: 52–76). E5 zeigt die Übersicht unter der Abdeckung, der Umriss von 17 umgibt das Band, die Textkarte steht unten mit „Los geht’s“ rechts.

**5 · Teil 2, T2-1 „Marke“ (REF, Art Engpass)**

```text
       │░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░│  Abdeckung 82 %
       │░░░░░░░░░ ◜ ◆ ◝ Rotterdam ░░░░░░░░░░░░│  Marke in Zinnober (echt), offener
       │░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░│  Ring Knochenweiß, Kreis
y=555,5│ ╭──────────────────────────────────╮ │  3 Zeilen (2 Zeilen: 575)
       │ │ Brennpunkt                 1 / 2 │ │
       │ │ Dein erster Brennpunkt. Eine Ecke│ │  Text je Art (`ei_t2_art_<art>`,
       │ │ auf der Karte heißt: hier stockt │ │  Tabelle unten); der Satz über die
       │ │ etwas. In Rotterdam ist ein      │ │  Ecke nur bei Engpass (Raute),
       │ │ Engpass.                         │ │  sonst „Hier stockt etwas.“
y=666  │ │ ╭────────────╮  ╭──────────────╮ │ │
       │ │ │Überspringen│  │   Ansehen    │ │ │
y=730  │ ╰──────────────────────────────────╯ │
y=738  ├──────────────────────────────────────┤  Leiste, ohne Hervorhebung
```

Der Ring ist um einen Hafen (Engpass, Frachtberg) ein Kreis, um eine Linie (Hinkt, Unterbesetzt, Fährt fast leer) ein Oval um das Rechteck der Linie (19 Visual/Audio, Führungsring). Gerufen wird der Brennpunkt als Element; die Karte liefert sein Rechteck (Karte, Element-Rechtecke). Raute und Zinnober trägt nur der Engpass (`brennpunkt.md`, Component Inventory; Brennpunkte und Maßnahmen, Visual/Audio „Die vier Arten auf der Karte“). Auf REF hat jeder Text von T2-1 2 bis 3 Zeilen (das ASCII-Bild bricht enger um als die Karte).

**6 · Teil 2, T2-2 „Prognose-Zeile“ (Brennpunkt-Sheet eines Hafens, REF, `zeile_h` 60)**

```text
y=426  │╭────────────── ═══ ─────────────────╮│  sheet_oben (brennpunkt.md)
       ││ ◆ Rotterdam · Engpass · Kai         ││  Titelzeile, Ebene 1 ohne „‹ Zurück“;
       ││ ░ Sheet außer Zeile 2 von Feld 1 ░  ││  unter Abdeckung 82 % (Layout Zones)
       ││ Stau seit 9 h · 4 Schiffe warten …  ││  Beleg
y=506  ││- - - - - - - - - - - - - - - - - - -││  daumen_oben
       ││   Hafen ansehen                   › ││  60
       ││ ╭─────────────────────────────────╮ ││  Feld 1 (erste annehmbare Maßnahme)
       ││ │ Kurz laden                      │ ││
       ││ │┏━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━┓ │ ││  Hervorhebung von 17: Umriss 2 dp
       ││ │┃┄┄┄ Plus · mittel · lohnt ab …┃ │ ││  Knochenweiß um Zeile 2, Abstand 4,
       ││ │┗━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━┛ │ ││  Radius 6; Messing bleibt (echt)
y=626  ││ ╰─────────────────────────────────╯ ││
y=635,5││ ╭─────────────────────────────────╮ ││  Textkarte liegt über Feld 2, Feld 3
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

**7 · Meldebildschirm, Beispiel L4 „Bitte aktualisieren“ (Tab, REF)** — Sheet von 17 über dem Ladebildschirm (19 Visual/Audio; Review-Befund 1). Maße in Layout Zones, Texte je Grund in Component Inventory.

```text
y=0    ┌──────────────────────────────────────┐
       │ 9:41                          ●●● ▮  │
y=47   │ ╭──────────────────────────────────╮ │
       │ │ (!) Probe im Browser · …       › │ │  nur im Tab; Tipp ohne Wirkung
y=79   │ ╰──────────────────────────────────╯ │
y≈422  │         OCEAN TRADE DOMINION         │  Ladebildschirm dahinter, unverändert
y=570  │╭────────────────────────────────────╮│  sheet_oben = H − safe_u − sheet_min
       ││ Laden gescheitert                   ││  Titelzeile 44, kein Griff, kein „‹ Zurück“
y=614  ││ Bitte aktualisieren.                ││  Grund-Zeile 24, Knochenweiß, Feld halbfett
y=638  ││ Dein Spielstand stammt aus einer    ││  Satz Rolle Feld, 3 Zeilen à 19,5
       ││ neueren Version von Ocean Trade     ││
       ││ Dominion. Er bleibt unverändert.    ││  (ASCII bricht enger als 358 dp)
y=677  ││                                     ││  Luft ≥ 8
y=698  ││ Exportieren                       › ││  Eintrag E1, 48, Trennlinie oben
y=746  ││ ╭───────────────╮ ╭───────────────╮ ││
       ││ │   Neue Welt   │ │   Neu laden   │ ││  Knopfzeile E6: links Umriss (kein
y=794  ││ ╰───────────────╯ ╰───────────────╯ ││  Zinnober), rechts Primär-Fläche
y=810  │╰────────────────────────────────────╯│  rand_unten 16
y=844  └──────────────────────────────────────┘
```

L6 trägt den Eintrag „Rohexport ›“ statt „Exportieren ›“. L7 hat keinen Knopf „Neue Welt“; „Neu laden“ nimmt die volle Breite (E6). In der App fehlt das Band, sonst gleich.

**8 · Uhr-Rückfrage, L8 „Uhr unplausibel“ (App, REF)** — Sheet von 17 über dem Ladebildschirm (19 Visual/Audio).

```text
y=0    ┌──────────────────────────────────────┐
y≈422  │         OCEAN TRADE DOMINION         │  Ladebildschirm dahinter
y=570  │╭────────────────────────────────────╮│  sheet_oben (sheet_min)
       ││ Stimmt das Datum?                   ││  Titelzeile 44, kein Griff
y=614  ││ Uhr unplausibel.                    ││  Grund-Zeile 24
y=638  ││ 10. Dezember 2026, 14:32            ││  Datumszeile 24, Rolle Titel 17 fett
y=662  ││ Das zeigt die Uhr deines Geräts.    ││  Satz Rolle Feld, 3 Zeilen à 19,5
       ││ Stimmt es, rechnet das Netz die     ││
       ││ ganze Zeit nach. Die Spielzeit kann ││
       ││ danach nicht zurück.                ││  (ASCII bricht enger als 358 dp)
y=720,5││                                     ││
y=746  ││ ╭───────────────╮ ╭───────────────╮ ││
       ││ │     Nein      │ │[Icon]Ja,stimmt│ ││  links Sekundär (Umriss), rechts
y=794  ││ ╰───────────────╯ ╰───────────────╯ ││  Primär als Umriss mit Icon (E6,
y=810  │╰────────────────────────────────────╯│  unumkehrbar), kein Zinnober
y=844  └──────────────────────────────────────┘
```

**8b · Uhr-Rückfrage, L9 „Ungültige Geräteuhr“ und Zustand nach „Nein“ (REF)** — R1 ohne Knopfzeile und ohne Griff; es gibt keine Aktion (19 UI Requirements: „bei ungültiger Uhr keine“).

```text
y=570  │╭────────────────────────────────────╮│  sheet_oben (sheet_min)
       ││ Geräteuhr prüfen                    ││  Titelzeile 44
y=614  ││ Ungültige Geräteuhr.                ││  Grund-Zeile 24 (nach „Nein“:
y=638  ││ Dein Gerät meldet ein Datum, mit    ││  „Uhr unplausibel.“), Satz Rolle Feld
       ││ dem Ocean Trade Dominion nicht      ││  3 Zeilen
       ││ rechnen kann.                       ││
       ││ Stell die Uhr richtig und öffne     ││
       ││ Ocean Trade Dominion neu.           ││
y=810  │╰────────────────────────────────────╯│  kein Bedienelement
```

**9 · Zielkarte, Z1 (REF)** (Entscheidung des Nutzers 2026-12-24, neuer Einstieg)

```text
y=537,5│ ╭──────────────────────────────────╮ │  Knochenweiß, Radius 12; Karte darüber
       │ │ Fahr doppelt so oft              │ │  bleibt bedienbar, keine Abdeckung
       │ │ ▬▬▬▬▬▬▬ ▭▭▭▭▭▭▭ ▭▭▭▭▭▭▭ ▭▭▭▭▭▭▭  │ │  vier Segmente 6 dp: gefüllt oder Umriss
       │ │ Die nächste Abfahrt ab Hamburg   │ │
       │ │ ist frühestens Do 22:37. Alle 12 │ │  Text, höchstens drei Sätze; kein Balken,
       │ │ statt 24 Stunden kostet nichts.  │ │  weil der Wechsel nichts kostet
y=666  │ │ ╭────────────╮  ╭──────────────╮ │ │
       │ │ │   Später   │  │ Takt ändern  │ │ │
y=730  │ ╰──────────────────────────────────╯ │
```

**9b · Zielkarte, Z3 (REF)** (Entscheidung des Nutzers 2026-12-24, neuer Einstieg)

```text
y=503,5│ ╭──────────────────────────────────╮ │
       │ │ Dein Ziel: die erste Fernlinie   │ │
       │ │ ▬▬▬▬▬▬▬ ▬▬▬▬▬▬▬ ▬▬▬▬▬▬▬ ▭▭▭▭▭▭▭  │ │
       │ │ Hamburg – New York mit eigenem   │ │
       │ │ Schiff kostet 152 000. Den Anfang│ │
       │ │ macht die Region für 60 000.     │ │
       │ │ 106 300 von 152 000 · offen 6 300│ │  Lesezeile 13 dp
       │ │ █████████████████████            │ │  Balken 6 dp
y=666  │ │ ╭────────────╮  ╭──────────────╮ │ │
       │ │ │ Zur Karte  │  │ Investieren  │ │ │
y=730  │ ╰──────────────────────────────────╯ │
```

**10 · Zielzeile (REF)** (Entscheidung des Nutzers 2026-12-24, neuer Einstieg)

```text
y=686  │ ╭──────────────────────────────────╮ │  44 dp, ganze Zeile tippbar
       │ │ Ziel: Erste Fernlinie   35 % ›   │ │
y=730  │ ╰──────────────────────────────────╯ │
```

### Layout Zones

**Kopfzeile der Eröffnung** (Entscheidung des Nutzers 2026-12-24, neuer Einstieg). Sie steht in E1 bis E4 am Ort der Zeitzeile von 17 und ersetzt sie dort; mit Hinweisband steht sie direkt darunter. Deckende Fläche Petrol-Tief wie die Zeitzeile, 24 dp, seitlich 16 dp, Rolle Nebentext 13 dp, Uhrzeit und Kasse halbfett. Links Zeit, rechts Geld, mindestens 12 dp Abstand.

**Immer eine Zeile, nie Umbruch, nie Auslassungspunkte.** Reicht die Breite (REF 358, SE 343, 320 × 568 288 dp) nicht, entfallen Teile in dieser Reihenfolge, bis es passt: erstens „ · Zeitraffer“, zweitens das Wort „Kasse“, drittens die ganze Zeitangabe. Gemessen wird der gesetzte Text mit der größten Breite der Szene, damit in E3 nichts springt.

| Szene | Links | Rechts |
| ---- | ---- | ---- |
| E1, E2 | „{Tag} {Uhrzeit}“ zur Zeit `t_g` | „Kasse {Kasse}“ |
| E3 | „{Tag} {Uhrzeit} · Zeitraffer“ | „Kasse {Kasse}“ |
| E4 | „{Tag} {Uhrzeit}“ der Ankunft | „Kasse {Kasse} + {Erlös}“; ohne Erlös „Kasse {Kasse}“ |
| Rückblick | „Rückblick“ | – |

**Textkarte in E1 bis E4.** Lage und Maße wie unten; kein Ring, keine Abdeckung, keine Schrittanzeige.

**Zielkarte** (Entscheidung des Nutzers 2026-12-24, neuer Einstieg). Lage und Breite wie die Textkarte, Unterkante 730 / 587 / 488. Höhe bei n Textzeilen: 16 + 20 + 8 + 6 + 8 + n · 19,5 + 12 + 48 + 16 = 134 + n · 19,5 dp, mit Balken 34 dp mehr. Mit Balken und 3 Zeilen 226,5 dp, mit 4 Zeilen 246 dp (320 × 568: Oberkante 242). Höchstens 6 Textzeilen, dann scrollt der Text. Alle Knöpfe liegen wie bei der Textkarte.

**Zielzeile.** 44 dp hoch, Breite B − 32, Unterkante wie die Zielkarte: 686–730 / 543–587 / 444–488. Links „Ziel: {Kurzname}“, rechts der Stand; reicht die Breite nicht, entfällt der Stand. In der Nahsicht der Karte ist sie ausgeblendet; eine offene Zielkarte bleibt stehen, bis der Spieler sie einklappt (Entscheidung des Nutzers 2026-12-24, neuer Einstieg).

Karte und Leiste bleiben neben Zielkarte und Zielzeile bedienbar. Was darunter liegt, ist verdeckt; ein Tipp auf die Fläche trifft nie die Karte. Die Kartenfläche (`kf_unten`) bleibt unverändert (EI-UX-OQ-18).

**Textkarte, Lage (alle Szenen und Schritte außer T2-2).** Breite B − 2 · `rand_ui`, seitlich `rand_ui` 16. Unterkante 8 dp über der Oberkante der Leiste: REF 730, SE 587, 320 × 568 488 (19 Regel 5: „über der Leiste“). Innenrand 16 dp. Aufbau von oben: Titelzeile 20 dp (Titel links, Schrittanzeige rechts), 4 dp, Text (Zeilen à 19,5 dp), 12 dp, Knopfzeile 48 dp, 16 dp. Höhe der Karte bei n Textzeilen: 16 + 20 + 4 + n · 19,5 + 12 + 48 + 16 = 116 + n · 19,5 dp (2 Zeilen 155, 3 Zeilen 174,5, 6 Zeilen 233; nachgerechnet nach Review-Befund 13, die Tabelle nannte vorher 155,5 und 175).

| Text | Höhe der Karte | Oberkante REF / SE / 320 | Knöpfe REF / SE / 320 |
| ---- | ---- | ---- | ---- |
| 2 Zeilen | 155 | 575 / 432 / 333 | 666–714 / 523–571 / 424–472 |
| 3 Zeilen | 174,5 | 555,5 / 412,5 / 313,5 | wie oben |
| Obergrenze (Spec-Entscheidung) | Text höchstens 6 Zeilen, darüber scrollt der Text in der Karte | – | Knöpfe bleiben unten |

Alle Knöpfe liegen unter `daumen_oben` (555,7 / 451,3 / 385,3), auch bei 130 %: Die Karte wächst nur nach oben, die Knopfzeile bleibt (19 UI Requirements, Barrierefreiheit; AC-6).

**Textkarte, Lage in T2-2 (Entscheidung des Nutzers 2026-12-10, EI-UX-OQ-2; 19 Regel 5: „über der Knopfzeile des Sheets, sie deckend“).** Die Karte liegt in Ebene über dem Sheet; ihre Unterkante ist die Unterkante des Sheets (H − `safe_u`: 810 / 667 / 568), ihre Knopfzeile deckt die Knopfzeile des Sheets. Ihre Oberkante bleibt mindestens 8 dp unter der Unterkante der hervorgehobenen Prognose-Zeile samt Umriss; reicht der Platz nicht, scrollt der Text in der Karte.

| Fixture | Hervorhebung endet | Knopfzeile Karte | Oberkante bei 3 Zeilen | Luft |
| ---- | ---- | ---- | ---- | ---- |
| REF, Sheet eines Hafens, `zeile_h` 60 | 618 | 746–794 | 635,5 | 17,5 dp |
| SE, `zeile_h` 80 | 439 | 603–651 | 492,5 | 53,5 dp |
| 320 × 568, `zeile_h` 80 | 340 | 504–552 | 393,5 | 53,5 dp |

Feldmaße aus `brennpunkt.md`, Layout Zones (`daumen_oben` 506 / 303 / 204; „Hafen ansehen“ 60; Feld 56 bzw. 76 + 4). Ein Maß für alle Fixtures (Review-Befund 8): Die Oberkante der Karte liegt nie über der Unterkante des Umrisses + 8 dp, also 626 / 447 / 348 dp.

**Sheet in T2-2 gedämpft (Spec-Entscheidung, Review-Befund 5; so im Mockup Block 3).** Solange T2-2 steht, liegt über dem Brennpunkt-Sheet dieselbe Abdeckung wie über der Karte: Petrol-Grund `#0C3440` mit 82 %, ohne weichen Rand an den Sheet-Kanten. Frei bleiben nur die hervorgehobene Prognose-Zeile samt Umriss (4 dp Abstand, Radius 6) und die Textkarte, die ohnehin darüber liegt. Gedämpft sind also Griff, Titelzeile, Beleg, „Hafen ansehen“, der Rest von Feld 1 und, unter der Karte, Feld 2, Feld 3 und die Knopfzeile. Kontrast wie bei der Karte: Der Umriss Knochenweiß gegen die Abdeckung über Petrol-Hoch hat 9,96:1, im ungünstigsten Fall über einer Knochenweiß-Fläche 6,48:1 (Accessibility). Nach „Verstanden“ fällt die Dämpfung mit der Karte weg (Transitions).

**Installationsanleitung.** Sheet nach 17 (R1) ohne Felder: `bedien_h` 0, `daumen_oben` = Drittel. Knopfzeile 48 + `rand_unten` 16 an der Unterkante. Kopf: Titelzeile 44; Lesezeile Sicherheit (Rolle Feld, 2 Zeilen); drei Schrittzeilen je mindestens 44 dp (Ziffernkreis 24 dp Umriss Knochen-Zwei, Text Rolle Feld, bricht um); Lesezeile Haltbarkeit (Rolle Nebentext). Richtwert `sheet_oben` REF etwa 470, 320 × 568 etwa 204; reicht der Platz nicht, scrollt der Kopf (17 Formel `sheet_oben`). Variante Start: kein Griff, kein Schließen außer dem Knopf (Spec-Entscheidung; es gibt keine Karte zum Antippen, und ein Zuziehen ließe einen leeren Ladebildschirm zurück).

**Installationsanleitung, Variante Menü ohne Speicher (Wireframe 2c).** Kopf wie Variante Menü, die Lesezeile Export-Hinweis ist durch den Satz zum leeren Fenster ersetzt (Rolle Nebentext). Bedienbereich von unten: `rand_unten` 16, Knopfzeile 48, Grund-Zeile 24 (L3); zusammen 88 dp, unter dem Drittel, also `daumen_oben` 555,7 / 451,3 / 385,3. Grund REF 722–746 / SE 579–603 / 320 × 568 480–504; Knöpfe 746–794 / 603–651 / 504–552.

**Meldebildschirm und Uhr-Rückfrage (Wireframes 7, 8, 8b; Spec-Entscheidung zur Form nach 19 Visual/Audio: „Sheets von 17“).** Sheet nach R1 als Ebene 1 über dem Ladebildschirm, Petrol-Hoch `#184C58`, Radius 12 oben, **ohne Griff** und ohne Schließen außer den Knöpfen, wie die Anleitung, Variante Start: Unter dem Sheet liegt keine Karte, ein Zuziehen ließe einen leeren Ladebildschirm zurück. Keine Felder, `liste_min` 0, `daumen_oben` = Drittel (555,7 / 451,3 / 385,3).

- **Kopf von oben:** Titelzeile 44 (Rolle Titel); Grund-Zeile 24 (L1, Knochenweiß, Rolle Feld halbfett statt Nebentext wie in L1, Spec-Entscheidung: auf diesen Bildschirmen ist der Grund die Hauptaussage; in EI-UX-OQ-10 geführt); nur Uhr-Rückfrage L8: Datumszeile 24 (Rolle Titel 17 dp fett); Satz in Rolle Feld, Knochenweiß, Zeilen à 19,5 dp; darunter mindestens 8 dp Luft.
- **Bedienbereich von unten:** `rand_unten` 16, Knopfzeile 48 (E6); beim Meldebildschirm darüber der Eintrag „Exportieren ›“ bzw. „Rohexport ›“ 48 dp (E1, ohne Felder 48 dp), direkt auf der Knopfzeile. L9 und der Zustand nach „Nein“ haben keinen Bedienbereich, nur `rand_unten` (R1, Variante ohne Knopfzeile).
- **Höhe** nach 17 Formel `sheet_oben`: Inhalt = Kopf + Luft 8 + Bedienbereich, mindestens `sheet_min` 240. Bei kurzem Inhalt gilt `sheet_min`; der Kopf beginnt dann an der Oberkante, der Bedienbereich bleibt unten, die Luft liegt dazwischen.

| Bildschirm | Inhalt REF (Satzzeilen) | `sheet_oben` REF / SE / 320 | Eintrag REF / SE / 320 | Knöpfe REF / SE / 320 |
| ---- | ---- | ---- | ---- | ---- |
| Meldung, Satz 2 Zeilen (L5 bis L7 auf allen Fixtures; L4 auf REF und SE) | 44 + 24 + 39 + 8 + 48 + 64 = 227 → 240 | 570 / 427 / 328 | 698–746 / 555–603 / 456–504 | 746–794 / 603–651 / 504–552 |
| Meldung, Satz 3 Zeilen (L4 auf 320 × 568; jeder Grund bei langer Sprache) | 44 + 24 + 58,5 + 8 + 48 + 64 = 246,5 | 563,5 / 420,5 / 321,5; L4 deutsch 570 / 427 / 321,5 | wie oben | wie oben |
| Uhr-Rückfrage L8, Satz 3 Zeilen | 44 + 24 + 24 + 58,5 + 8 + 64 = 222,5 → 240 | 570 / 427 / 328 | – | 746–794 / 603–651 / 504–552 |
| L9, nach „Nein“, Satz bis 3 Zeilen | 44 + 24 + 58,5 + 16 = 142,5 → 240 | 570 / 427 / 328 | – | – |

**Zeilen des Satzes je Grund** (Rolle Feld, etwa 6,5 dp je Zeichen, Umbruch nach ganzen Wörtern; Zeichen je Zeile REF etwa 55, SE etwa 52, 320 × 568 etwa 44; UX-Review Lauf 2, Hinweis 3):

| Grund | Zeichen | REF | SE | 320 × 568 |
| ---- | ---- | ---- | ---- | ---- |
| L4 | 87 | 2 | 2 | 3 |
| L5 | 84 | 2 | 2 | 2 |
| L6 | 74 | 2 | 2 | 2 |
| L7 | 75 | 2 | 2 | 2 |
| L8 | 121 | 3 | 3 | 3 |
| L8 nach „Nein“ | 95 | 2 | 2 | 3 |
| L9 | 115 | 3 | 3 | 3 |

Nur L4 auf 320 × 568 ändert damit einen Wert: `sheet_oben` 321,5 statt 328 (Satz 3 Zeilen, Inhalt 246,5 dp). Uhr-Rückfrage, L9 und der Zustand nach „Nein“ bleiben bei `sheet_min` 240. Eintrag und Knöpfe liegen unten verankert und ändern sich nicht.

Kopf auf REF, Meldung L4: Titel 570–614, Grund 614–638, Satz 638–677. Auf 320 × 568 L4: Titel 321,5–365,5, Grund 365,5–389,5, Satz 389,5–448, Luft bis 456. Uhr-Rückfrage L8: Titel 570–614, Grund 614–638, Datum 638–662, Satz 662–720,5. Eintrag und Knöpfe liegen auf allen Fixtures unter `daumen_oben` (Eintrag ab 698 / 555 / 456 gegen 555,7 / 451,3 / 385,3). Die Knöpfe sind halbe Breite: REF (358 − 8) / 2 = 175 dp, 320 × 568 (288 − 8) / 2 = 140 dp, Abstand 8 dp (Spec-Entscheidung wie Variante Menü). Im Tab steht über allem das Band (REF 47–79); es berührt das Sheet auf keinem Fixture. Bei 130 % wächst der Kopf nach oben bis `sheet_oben` nach 17 und scrollt dann; Eintrag und Knopfzeile bleiben stehen.

**Gründungsblatt (Entscheidung des Nutzers 2026-12-10, EI-UX-OQ-5).** Inhalt, Reihenfolge und Elementmaße gehören 18 (UI Requirements); diese Spec legt die Lage bei geschlossener Tastatur fest. Bei offener Tastatur gelten 18 UI Requirements und 17 Regel 13 (`interaction-patterns.md` E7).

- **Bedienbereich, fest unten** (wie 17 Regel 1), von unten: Link-Zeile „Spielstand importieren“ 44 dp bis H − `safe_u`, 8 dp, Knopf „Reederei gründen“ 48 dp, 12 dp, Satz zur Endgültigkeit 2 Zeilen à 19,5 dp (39), Heimathafen 24, Tupfen 48 (auf 320 × 568 zwei Reihen, 96). Zusammen **223 dp**, auf 320 × 568 **271 dp**.
- **Kopf** darüber: Titelzeile 44 („Deine Reederei“), Namensfeld 48, 8 dp, Hinweiszeile 24 (Platz auch vor dem ersten Antippen), Hausfarbe 24; zusammen 148 dp. Oberkante des Blatts = H − `safe_u` − Bedienbereich − 148.
- **`daumen_oben` des Blatts** nach 17 Formel `daumen_oben`: H − `safe_u` − max(Drittel, Bedienbereich). Abweichend von 17 Formel `bedien_h` (Felder plus Knopfzeile) zählt der Bedienbereich hier von der Oberkante der Tupfen bis H − `safe_u`, mit den Lesezeilen Heimathafen und Endgültigkeit und der Link-Zeile, weil 18 sie unter die Tupfen ordnet. Reicht das Drittel nicht, wächst der Daumenbereich wie im Brennpunkt-Sheet (506 / 303 / 204); so liegt die Tupfenreihe auf jedem Fixture unter `daumen_oben`.
- **Namensfeld über `daumen_oben`:** Ausnahme von 17 Regel 1 nach Muster E7. Ein Tipp aufs Feld öffnet die Tastatur, und die Tastatur ersetzt den Daumenbereich (17 Regel 13); das Feld löst kein Kommando aus.
- **Namensvergleich.** Der Vergleich mit anderen Namen (auch `ki_name`) behandelt `’` (U+2019, iOS setzt ihn automatisch) und `'` (U+0027) gleich, dazu Groß- und Kleinschreibung und ß/ss (Reederei-Identität Regel 3, `name_vergleich`, AC-22; Entscheidung des Nutzers 2026-12-14). Das Feld zeigt und speichert den Namen wie eingegeben.

| Fixture | Oberkante Blatt | Namensfeld | Tupfen | Knopf | Link | `daumen_oben` Drittel | `daumen_oben` des Blatts |
| ---- | ---- | ---- | ---- | ---- | ---- | ---- | ---- |
| REF 390 × 844 | 439 | 483–531 | 587–635 | 710–758 | 766–810 | 555,7 | 555,7 (Drittel 254,3 ≥ 223) |
| SE 375 × 667 | 296 | 340–388 | 444–492 | 567–615 | 623–667 | 451,3 | 444 (223 > 215,7) |
| 320 × 568 | 149 | 193–241 | 297–393 (4 + 3) | 468–516 | 524–568 | 385,3 | 297 (271 > 182,7) |

Gibt es „Abbrechen“ (alte Welt, „Laden gescheitert“; 18 UI Requirements), fehlt die Link-Zeile: Die Knopfzeile „Abbrechen“ / „Reederei gründen“ endet `rand_unten` 16 über H − `safe_u`, der Bedienbereich misst 187 dp (320 × 568: 235). Oberkante des Blatts 475 / 332 / 185, Tupfen ab 623 / 480 / 333, `daumen_oben` des Blatts 555,7 / 451,3 / 333.

**Führungsring und Abdeckung** gehören der Karte (15, Ebenen 13 und 14); Form nach 19 Visual/Audio: Knochenweiß 2 dp, Lücke 60° oben rechts, 6 dp Abstand; Abdeckung Petrol-Grund 82 %. **Lage des weichen Rands (Spec-Entscheidung, UX-Review Lauf 2, Hinweis 6; Nachzug in 19: EI-UX-OQ-17):** Der weiche Rand liegt ganz innerhalb des Rings: Die Deckkraft steigt vom Rand des gezeigten Elements selbst (0 %) linear über 6 dp auf 82 %; Fremdes innerhalb des Rechtecks bleibt abgedeckt, und am Ring und außerhalb gilt die volle Deckkraft (Bezug auf das Element statt auf das Rechteck klargestellt 2026-12-22). Der Ring liegt damit außerhalb des weichen Rands, beidseits über 82 % Abdeckung, und der Kontrast aus Accessibility (6,48:1 über Knochenweiß) gilt an jeder Stelle des Rings. Das Element selbst bleibt ganz frei. Die 16 dp des Fokus (Brennpunkte und Maßnahmen) bleiben unberührt.

### Component Inventory

| Element | Ort | Form | Inhalt | Bedienbar | Muster |
| ---- | ---- | ---- | ---- | ---- | ---- |
| Ladebildschirm | Vollbild | Petrol-Grund `#0C3440`, Schriftzug Knochenweiß 28 dp halbfett, gesperrt | „Ocean Trade Dominion“ | nein | neu: Vollbild-Zustand (`interaction-patterns.md`, Gaps) |
| Anleitung, Sheet | unten | Petrol-Hoch `#184C58`, Radius 12 oben; Variante Start ohne Griff | – | Variante Menü: Griff, „‹ Zurück“ | R1, R2 |
| Titelzeile | Kopf | 44 dp, Rolle Titel | „Als App installieren“ | „‹ Zurück“ nur Variante Menü | R2 |
| Satz zur Sicherheit | Kopf | Lesezeile Rolle Feld, Knochenweiß | „Dein Spielstand ist nur in der App dauerhaft sicher.“ | nein | L1 |
| Export-Hinweis (nur Menü, mit Speicher) | Kopf | Lesezeile Rolle Nebentext | „Exportiere zuerst deinen Stand. In der App holst du ihn mit „Spielstand importieren“ zurück.“ | nein | L1 |
| Schrittzeile | Kopf | ≥ 44 dp; Ziffer 13 dp im Kreis 24 dp (Umriss 1,5 Knochen-Zwei), Text Rolle Feld; Teilen-Symbol als Umriss-Icon 16 dp im Text | iOS: „Tippe auf das Teilen-Symbol [⍐].“, „Wähle „Zum Home-Bildschirm“.“, „Öffne Ocean Trade Dominion vom Home-Bildschirm.“ Sonst: „Öffne das Menü des Browsers.“, „Wähle „Zum Startbildschirm hinzufügen“.“, „Öffne Ocean Trade Dominion vom Startbildschirm.“ | nein | L1 (nummeriert, neu) |
| Haltbarkeit | Kopf | Lesezeile Rolle Nebentext, Knochen-Zwei | „Im Browser bleibt dein Stand womöglich nur einige Tage.“ | nein | L1 |
| „Im Browser probieren“ | Knopfzeile | Umriss-Knopf 48 dp, volle Breite, Radius 24, 1,5 dp Knochen-Zwei | „Im Browser probieren“ | ja | E6 (ein Knopf) |
| „Schließen“, „Exportieren“ | Knopfzeile (Menü) | sekundär links, primär rechts (Knochenweiß-Fläche, Petrol-Text) | – | ja | E6 |
| Satz zum leeren Fenster (nur Menü ohne Speicher, L10) | Kopf, statt Export-Hinweis | Lesezeile Rolle Nebentext | „In diesem Fenster ist nichts gesichert. In der App beginnst du mit einer neuen Welt.“ (Spec-Entscheidung, Review-Befund 3) | nein | L1 |
| Grund am Knopf „Exportieren“ (nur Menü ohne Speicher) | Zeile 24 dp direkt über der Knopfzeile, rechtsbündig | Rolle Nebentext, Knochenweiß, volle Deckkraft; „Exportieren“ 40 % | „In diesem Fenster wird nichts gesichert.“ (Satz von S, UI Requirements, wie beim Import; `spielstand.md`, UR15) | „Exportieren“ ohne Wirkung | L3 |
| Meldebildschirm, Sheet | unten, über dem Ladebildschirm | Petrol-Hoch, Radius 12 oben, ohne Griff | – | nur Eintrag und Knöpfe | R1 (ohne Griff, siehe EI-UX-OQ-10) |
| Titel der Meldung | Kopf | Titelzeile 44, Rolle Titel | „Laden gescheitert“ (Spec-Entscheidung: Name des Zustands bei S und 18) | nein | R2 ohne „‹ Zurück“ |
| Grund-Zeile | erste Lesezeile | 24 dp, Knochenweiß, Rolle Feld halbfett | je Grund, Tabelle „Meldung und Uhr-Rückfrage je Grund“ | nein | L1 (Grund-Zeile) |
| Satz zur Meldung | Kopf | Rolle Feld, Knochenweiß, bricht um | je Grund, Tabelle unten | nein | L1 |
| „Exportieren ›“ bzw. „Rohexport ›“ | über der Knopfzeile | Eintrag 48 dp, Trennlinie 1 dp Knochen-Zwei 25 % oben | „Exportieren“ (L4, L5, L7), „Rohexport“ (L6) (`spielstand.md`, Zeile Meldebildschirm; 19 Regel 2) | ja | E1 |
| „Neue Welt“ | Knopfzeile links (L4 bis L6) | Umriss-Knopf 48 dp, Radius 24, 1,5 dp Knochen-Zwei, kein Zinnober (19 Visual/Audio) | „Neue Welt“ | ja | E6 (Sekundär) |
| „Neu laden“ | Knopfzeile rechts; L7 volle Breite | Primär: Knochenweiß-Fläche, Petrol-Text halbfett | „Neu laden“ | ja | E6 |
| Uhr-Rückfrage, Sheet | wie Meldebildschirm | wie Meldebildschirm; L9 und nach „Nein“ ohne Knopfzeile | – | L8: zwei Knöpfe | R1 (ohne Griff; ohne Knopfzeile) |
| Datumszeile (nur L8) | unter der Grund-Zeile | 24 dp, Rolle Titel 17 dp fett, Knochenweiß | Datum und Uhrzeit der Geräteuhr nach Gebietsschema, etwa „10. Dezember 2026, 14:32“ | nein | L1 |
| „Nein“ | Knopfzeile links (L8) | Sekundär, Umriss Knochen-Zwei | „Nein“ | ja | E6 |
| „Ja, stimmt“ | Knopfzeile rechts (L8) | Primär als Umriss mit Icon für Unumkehrbares, kein Zinnober (Spec-Entscheidung nach E6: Die Spielzeit kann danach nicht zurück; Icon wie bei „Neue Welt“ und „Ersetzen“, Art Bible Abschnitt 7 offen) | „Ja, stimmt“ | ja | E6 (unumkehrbar) |
| Gründungsblatt | unten, Lage nach Layout Zones | nach 18 | nach 18; Titel „Deine Reederei“ (`identitaet.titel`, EI-UX-OQ-4) | ja | E7 (Namensfeld als Ausnahme über `daumen_oben`), Tupfen (Gaps) |
| Link „Spielstand importieren“ | unter „Reederei gründen“ | Textzeile 44 dp, Rolle Feld, Petrol, unterstrichen; ohne Speicher 40 % mit Grund (`spielstand.md`, UR15) | „Spielstand importieren“ | ja | E1 (Textform) |
| Textkarte | über der Leiste; T2-2 über der Knopfzeile des Sheets | Knochenweiß `#ECE4D4`, Radius 12, Innenrand 16, Schatten keiner | Titel, Schrittanzeige, Text | Knöpfe | neu: Textkarte (Gaps) |
| Titel der Karte | Kartenkopf links | Rolle Feld fett, Petrol | Tabelle unten | nein | – |
| Schrittanzeige | Kartenkopf rechts | Rolle Nebentext 13 dp, Petrol 75 % (Spec-Entscheidung; Kontrast siehe Accessibility) | „n / N“ | nein | neu |
| „Überspringen“ | Knopfzeile links | Text-Knopf 48 dp hoch, halbe Breite, Rolle Feld normal, Petrol, kein Umriss | „Überspringen“ | ja | E6 (Textform) |
| „Weiter ›“, Schlusswort | Knopfzeile rechts | Pille 48 dp, halbe Breite, Fläche Petrol-Grund, Text Knochenweiß fett | „Leinen los“, „Weiter ›“, „Los geht’s“, „Ansehen“, „Verstanden“ | ja | E6 (umgekehrte Farben) |
| Kopfzeile der Eröffnung | oben, Layout Zones | Fläche Petrol-Tief, 24 dp, 13 dp Schrift | Zeit, Kasse, Erlös | nein | wie Zeitzeile (17) |
| Zielkarte | über der Leiste | wie Textkarte, dazu Segmente und Balken | Tabelle „Texte der Ziele“ | Knöpfe | L8 Zielkarte |
| Segmente | Zielkarte unter dem Titel | vier Balken 6 dp hoch, 6 dp Abstand; erfüllt: Fläche Petrol; offen: Umriss 1,5 dp | erste Fahrt, Z1, Z2, Z3 | nein | L10 Segmente |
| Fortschrittsbalken | Zielkarte Z3 | 6 dp, Umriss 1,5 dp, Füllung Petrol | `ziel_fortschritt` (19 Formulas) | nein | L11 Fortschrittsbalken |
| Zielzeile | über der Leiste | Knochenweiß, Radius 12, 44 dp | Kurzname, Stand, „›“ | ja, ganze Zeile | E1 (Variante) |
| Führungsring | Karte, Ebene 14; nur T2-1 | offener Bogen 2 dp Knochenweiß | – | nein | L4 (Variante) |
| Hervorhebung 17 | Band (E5), Prognose-Zeile (T2-2) | geschlossener Umriss 2 dp Knochenweiß, 4 dp Abstand | – | nein | neu (HB-OQ-7) |
| Abdeckung | Karte | Petrol-Grund 82 % | – | nein (Tipps verfallen) | L4 (Variante) |

**Titel und Texte der Szenen und Schritte** (E1 bis E5 nach 19 Regel 7 (Entscheidung des Nutzers 2026-12-24, neuer Einstieg); T2-1 je Art und T2-2 nach Entscheidung des Nutzers 2026-12-10, EI-UX-OQ-1 und -6)

| Nr | Titel | Text | Knopf links / rechts |
| ---- | ---- | ---- | ---- |
| E1 | „{Hafen A} wartet auf dich“ | „Deine Reederei {Name} ist gegründet: ein Schiff, eine Linie, {Kasse} in der Kasse.“ | – / „Leinen los“ |
| E2 | „Deine erste Fahrt“ | „{Hafen A} belädt deinen Küstenfrachter.“ | „Überspringen“ / – |
| E3 | „Leinen los nach {Hafen B}“ | „In echt dauert das fast drei Stunden. Heute siehst du es im Zeitraffer.“ | „Überspringen“ / – |
| E4 | „Angekommen in {Hafen B}“ | „Die Ladung geht an Land und bringt Einnahmen. In die Kasse kommen sie mit der nächsten Abrechnung.“ | – / „Weiter ›“ |
| E4 ohne offenen Erlös | wie E4 | „Die Ladung geht an Land. Die Einnahmen sind schon in deiner Kasse.“ | – / „Weiter ›“ |
| E4 im Rückblick | wie E4 | „So begann deine Reederei. Die Ladung geht an Land und bringt Einnahmen.“ | – / „Weiter ›“ |
| E5 (nur Tab, nicht ohne Speicher) | „Probe im Browser“ | „Im Browser bleibt dein Stand womöglich nur einige Tage. Über dieses Band ziehst du in die App um.“ | – / „Los geht’s“ |
| T2-1 | „Brennpunkt“ | je Art ein ganzer Text, Tabelle „T2-1 je Art“ | „Überspringen“ / „Ansehen“ |
| T2-2 | „Prognose“ | „Vor dem Bestätigen steht die Prognose: so wirkt die Maßnahme voraussichtlich. Wähle selbst, oder schließe.“ | – / „Verstanden“ |

Bei reduzierter Bewegung tragen E2 und E3 rechts zusätzlich „Weiter ›“.

**Texte der Ziele** (19 Regeln 15 bis 17 (Entscheidung des Nutzers 2026-12-24, neuer Einstieg); je höchstens drei Sätze, je Zeile ein eigener Schlüssel `ei_ziel_*`)

| Ziel, Stufe | Bedingung | Titel | Text | Knopf links / rechts |
| ---- | ---- | ---- | ---- | ---- |
| Z1 a | Ein Schiff der Startlinie wartet auf Abfahrt, noch mehr als 2 Stunden | „Fahr doppelt so oft“ | „Dein Schiff wartet in {Hafen} noch über {Stunden} Stunden auf die nächste Abfahrt. Alle {Takt_neu} statt {Takt_alt} Stunden kostet nichts.“ | „Später“ / „Takt ändern“ |
| Z1 a | sonst, die nächste freie Abfahrt ab dem ersten Hafen der Linie liegt in der Zukunft (`frei_ab`) | „Fahr doppelt so oft“ | „Die nächste Abfahrt ab {Hafen} ist frühestens {Tag} {Uhrzeit}. Alle {Takt_neu} statt {Takt_alt} Stunden kostet nichts.“ | „Später“ / „Takt ändern“ |
| Z1 a | sonst | „Fahr doppelt so oft“ | „Deine Linie fährt alle {Takt_alt} Stunden. Alle {Takt_neu} Stunden kostet nichts.“ | „Später“ / „Takt ändern“ |
| Z1 b | keine eigene aktive Linie | „Bring dein Netz in Fahrt“ | „Du hast gerade keine eigene Linie. Eine neue kostet {Linie_Preis}.“ | „Zur Karte“ / „Investieren“, nur wenn die Kasse die Linie deckt |
| Z1 c | eigene aktive Linien, keine mit Schiff | „Bring dein Netz in Fahrt“ | „Deine Linie hat kein Schiff, deshalb fährt nichts. Teile ihr eines zu.“ | „Zur Karte“ / „Schiff zuteilen“ |
| Z1 erfüllt | einmal; aus Stufe (a) auf den halben Abstand, Bedarf gedeckt | „Alle {Stunden} Stunden eine Abfahrt“ | „Die Ringe am Hafen zeigen den dichteren Takt. Dein Schiff fährt jetzt doppelt so oft.“ | – / „Weiter ›“ |
| Z1 erfüllt | einmal; sonst, Bedarf gedeckt | „Alle {Stunden} Stunden eine Abfahrt“ | „Die Ringe am Hafen zeigen den Takt. So wartet deine Fracht kürzer auf die nächste Abfahrt.“ | – / „Weiter ›“ |
| Z1 erfüllt | einmal; `schiffe_bedarf` größer als die zugeteilten Schiffe | „Dein Takt: alle {Stunden} Stunden“ | „Dafür braucht die Linie {Bedarf} Schiffe, zugeteilt: {Zahl}. Bis dahin fährt sie seltener.“ | – / „Weiter ›“ |
| Z2 | Liste leer | „Dein erster Brennpunkt“ | „Gerade hakt es nirgends. Stockt etwas, steht es unten unter Brennpunkte. Wartende Fracht siehst du am Hafen: Jeder Punkt steht für {teu_je_punkt} TEU.“ | – / „Zur Karte“ |
| Z2 | Liste nicht leer, Teil 2 beginnt nicht | „Dein erster Brennpunkt“ | „In der Liste steht ein Brennpunkt. Sieh nach, was dort stockt.“ | „Später“ / „Ansehen“ |
| Z3 a | nur Heimatregion, Kasse deckt die Region nicht | „Dein Ziel: die erste Fernlinie“ | „{Hafen A} – {Fernhafen} mit eigenem Schiff kostet {Summe}. Dein Netz verdient auch, während du weg bist.“ | „Zur Karte“ / – |
| Z3 a | nur Heimatregion, Kasse deckt die Region | „Dein Ziel: die erste Fernlinie“ | „{Hafen A} – {Fernhafen} mit eigenem Schiff kostet {Summe}. Den Anfang macht die Region für {Region_Preis}.“ | „Zur Karte“ / „Investieren“ |
| Z3 b | weitere Region offen, kein freies Schiff | „Dein Ziel: die erste Fernlinie“ | „{Region} steht dir offen. Es fehlen noch die Linie für {Linie_Preis} und das Schiff für {Schiff_Preis}.“ | „Zur Karte“ / „Investieren“, nur wenn die Kasse die Linie deckt |
| Z3 b | weitere Region offen, ein Schiff ist frei | „Dein Ziel: die erste Fernlinie“ | „{Region} steht dir offen. Es fehlt noch die Linie für {Linie_Preis}.“ | „Zur Karte“ / „Investieren“, nur wenn die Kasse die Linie deckt |
| Z3 c | Fernlinie ohne Schiff, keines frei | „Dein Ziel: die erste Fernlinie“ | „Deine Fernlinie steht. Ihr fehlt noch ein Schiff, ein Küstenfrachter kostet {Schiff_Preis}.“ | „Zur Karte“ / „Investieren“, nur wenn die Kasse das Schiff deckt |
| Z3 d | Fernlinie ohne Schiff, eines frei | „Dein Ziel: die erste Fernlinie“ | „Deine Fernlinie steht, und ein Schiff ist frei. Teile es ihr zu, dann fährt es los.“ | „Später“ / „Schiff zuteilen“ |
| Alle erfüllt | einmal | „Deine erste Fernlinie fährt“ | „Ab hier führst du dein Netz selbst. Unter Brennpunkte steht, wo es hakt.“ | – / „Weiter ›“ |
| Ohne Speicher | L10 | „Hier nur zum Zuschauen“ | „In diesem Fenster wird nichts gesichert. Kaufen und Ändern geht deshalb hier nicht. Öffne das Spiel als App oder in einem normalen Fenster.“ | – / „Zur Karte“ |

**Woher die Werte kommen.** {Stunden} der Wartezeit ist die Zahl der vollen Stunden, die sicher überschritten sind (`(t_abfahrt − jetzt − 1) / 3600`, abgerundet); {Tag} {Uhrzeit} kommt aus `frei_ab` in Ortszeit. {Takt_alt} ist die geltende Stufe der Linie, {Takt_neu} die nächste dichtere (24 und 12). Beim Erfüllt-Text ist {Stunden} der neue Abstand aus `takt_h`. {Region} ist die erschlossene weitere Region mit der kleinsten Kennung. Preise und {Summe} kommen aus den Lesesichten. Der Text wird beim Erscheinen und danach höchstens einmal je Spielminute neu gebildet.

Lesezeile über dem Balken, nur Z3: „{bezahlt + Kasse} von {Summe}“, höchstens {Summe}; ist ein Erlös offen, folgt „ · offen {Erlös}“. Er zählt nicht in den Balken.

Kurznamen der Zielzeile: „Dichterer Takt“, „Erster Brennpunkt“, „Erste Fernlinie“, ohne Speicher „Nur zum Zuschauen“ ohne „Ziel:“. Stand: bei Z1 a „kostenlos“, bei Z1 b „Linie fehlt“, bei Z1 c „Schiff zuteilen“; bei Z2 „gerade ruhig“ oder „Ansehen“; bei Z3 `ziel_fortschritt` in ganzen Prozent, abgerundet, bei Z3 d „Schiff zuteilen“.

**Abweichung vom Entwurf.** Vorlage für Z1 bis Z3 ist Variante A des Zielvergleichs vom 2026-12-24 (Takt, Erfüllt-Text, Brennpunkt, Fernlinie). Vier Stellen weichen ab, damit jeder Text stimmt:
- „über 17 Stunden“ steht nur da, wenn das Schiff wirklich wartet. Direkt nach der Ankunft liegt es noch in Rotterdam; dann nennt die Karte die nächste Abfahrt ab Hamburg.
- „Der zweite Ring“ heißt „Die Ringe“, weil die Karte bei engen Häfen einen Ring mit Ziffer zeichnet (Karte, `ringe_ueberlappen`).
- „Dein Netz verdient das auch“ heißt „Dein Netz verdient auch“; ob die Summe zusammenkommt, hängt vom Netz ab.
- Ein Segment ist erst gefüllt, wenn sein Ziel erfüllt ist; der Entwurf füllt schon das laufende.

Aus dem ersten Entwurf entfallen die Szenen b5 bis b8 (Kauf des zweiten Schiffs, Stau am Kai, „Abfahrten versetzen“): Der erste Brennpunkt ist ein Frachtberg, und ein zweites Schiff fährt mit dem Starttakt nicht öfter (19 Regel 15, OQ-4, OQ-10).

**T2-1 je Art** (Entscheidung des Nutzers 2026-12-10, EI-UX-OQ-1). Jede Art hat einen eigenen Schlüssel mit dem ganzen Text; nichts wird aus Teilen zusammengesetzt. Den Satz über die Ecke trägt nur der Engpass, weil nur er die gekerbte Zinnober-Raute trägt (`brennpunkt.md`, Component Inventory); die anderen Arten haben auf der Karte kein Warnzeichen (Brennpunkte und Maßnahmen, Visual/Audio). Die Arten und ihre Wörter folgen den Schlüsseln `bm_art_*` (Brennpunkte und Maßnahmen, UI Requirements). Jeder Text nennt den Ort, auch ohne Rechteck (19 Regel 10).

| Art (Wort in der Liste) | Kartenbeleg | Schlüssel | Text |
| ---- | ---- | ---- | ---- |
| Engpass (Kai, Umstieg oder beide) | Raute 16 dp in Zinnober, dazu Kette oder Frachtpunkte | `ei_t2_art_engpass` | „Dein erster Brennpunkt. Eine Ecke auf der Karte heißt: hier stockt etwas. In {Hafen} ist ein Engpass.“ |
| Frachtberg | Frachtpunkte, ab 720 TEU mit Zahl | `ei_t2_art_frachtberg` | „Dein erster Brennpunkt. Hier stockt etwas. In {Hafen} türmt sich Fracht für {Linie}.“ |
| Linie aus dem Takt, Lage `hinkt` („Hinkt“) | Lücke gegen die Stundenmarken | `ei_t2_art_hinkt` | „Dein erster Brennpunkt. Hier stockt etwas. {Linie} fährt nicht im Takt.“ |
| Linie aus dem Takt, Lage `unterbesetzt` („Unterbesetzt“) | weniger Rümpfe als Stundenmarken | `ei_t2_art_unterbesetzt` | „Dein erster Brennpunkt. Hier stockt etwas. {Linie} hat zu wenige Schiffe für ihren Takt.“ |
| Leere Linie („Fährt fast leer“) | im Ruhebetrieb keiner | `ei_t2_art_leer` | „Dein erster Brennpunkt. Hier stockt etwas. {Linie} fährt fast leer.“ |

{Hafen} ist der Hafen des Brennpunkts, {Linie} der Name der Linie („Linie Nord“), wie im Titel des Brennpunkt-Sheets („Hamburg · Frachtberg · Linie Nord“). Länge auf 320 × 568 mit „Rotterdam“ und „Linie Nord“: 2 bis 3 Zeilen; ein Hafenname über etwa 12 Zeichen kann beim Engpass eine 4. Zeile ergeben, dann beginnt die Karte 19,5 dp höher (Layout Zones, Obergrenze 6 Zeilen).

Beispielwerte der Startwelt: {Hafen A} „Hamburg“, {Hafen B} „Rotterdam“, {Fernhafen} „New York“, {teu_je_punkt} „120“, {Erlös} „6 300“, {Schiff_Preis} „72 000“, {Region_Preis} „60 000“, {Linie_Preis} „20 000“, {Summe} „152 000“, {Kasse} „100 000“ (Anzeigebetrag von `startkapital` 10 000 000; Währungszeichen offen, 19 Regel 7).

**Schrittanzeige (Spec-Entscheidung).** „n / N“ steht nur noch in Teil 2 („1 / 2“, „2 / 2“). E1 bis E5 tragen keine: Die Szenen laufen von selbst, und eine Zählung ließe sie wie eine Prüfung wirken. (Entscheidung des Nutzers 2026-12-24, neuer Einstieg)

**Meldung und Uhr-Rückfrage je Grund** (Review-Befund 1). Die Grund-Zeile übernimmt den Namen der Meldung wörtlich aus S (UI Requirements, Meldungstabelle) und dem Kern (UI Requirements), mit Punkt. L7 übernimmt den ganzen Text aus Weltdaten (Edge Cases, UI Requirements, AC-22) wörtlich: Der erste Satz steht als Grund-Zeile, der Rest als Satz, zusammen genau der Text von Weltdaten. Aktionen nach 19 Regel 2 und UI Requirements. Titel und alle übrigen Sätze sind Spec-Entscheidungen; sie versprechen nichts, was keine Quelle deckt (etwa nicht, dass „Neu laden“ eine neue Version holt).

| Nr | Titel | Grund-Zeile (Quelle) | Satz | Eintrag | Knopfzeile links / rechts |
| ---- | ---- | ---- | ---- | ---- | ---- |
| L4 | Laden gescheitert | „Bitte aktualisieren.“ (Kern, S) | „Dein Spielstand stammt aus einer neueren Version von Ocean Trade Dominion. Er bleibt unverändert.“ (Kern: „Spielstand ist neuer als der Build“) | „Exportieren ›“ | „Neue Welt“ / „Neu laden“ |
| L5 | Laden gescheitert | „Migration gescheitert.“ (Kern, S) | „Dein Spielstand ließ sich nicht auf diese Version übertragen. Er bleibt unverändert.“ (Kern: „Fehlermeldung, Spielstand unverändert“) | „Exportieren ›“ | „Neue Welt“ / „Neu laden“ |
| L6 | Laden gescheitert | „Beide Spielstandplätze ungültig.“ (Kern, S) | „Nichts wurde überschrieben. Der Rohexport sichert die Daten, wie sie sind.“ (erster Satz wörtlich Kern) | „Rohexport ›“ (S Regel 15; `spielstand.md` Zustand 3) | „Neue Welt“ / „Neu laden“ |
| L7 | Laden gescheitert | „Spieldaten beschädigt.“ (Weltdaten) | „Dein Spielstand ist unberührt. Hilft neu laden nicht, behebt es ein Update.“ (wörtlich Weltdaten) | „Exportieren ›“ (Weltdaten: „Spielstand exportieren“) | – / „Neu laden“ volle Breite; kein „Neue Welt“ (19 Regel 2) |
| L12 | Laden gescheitert | „Spielstand gerade nicht lesbar.“ (Entscheidung des Nutzers 2026-12-22) | „Der Speicher des Geräts antwortet nicht. Dein Spielstand wurde nicht verändert.“ (ebenso) | – | – / „Neu laden“ volle Breite; kein Export, kein „Neue Welt“ (19 Regel 2) |
| L8 | Stimmt das Datum? | „Uhr unplausibel.“ (Kern, S) | Datumszeile „{Datum}, {Uhrzeit}“, dann „Das zeigt die Uhr deines Geräts. Stimmt es, rechnet das Netz die ganze Zeit nach. Die Spielzeit kann danach nicht zurück.“ (Kern, Edge Cases Uhr) | – | „Nein“ / „Ja, stimmt“ (19 UI Requirements) |
| L8 nach „Nein“ | Geräteuhr prüfen | „Uhr unplausibel.“ | „Stell die Uhr deines Geräts richtig und öffne Ocean Trade Dominion neu. Bis dahin rechnet das Netz nicht.“ (Kern: „bei Nein rechnet er nicht und fragt beim nächsten Start erneut“) | – | keine (Spec-Entscheidung, EI-UX-OQ-15) |
| L9 | Geräteuhr prüfen | „Ungültige Geräteuhr.“ (Kern, S) | „Dein Gerät meldet ein Datum, mit dem Ocean Trade Dominion nicht rechnen kann. Stell die Uhr richtig und öffne Ocean Trade Dominion neu.“ | – | keine (19: „bei ungültiger Uhr keine“) |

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

Meldebildschirm und Uhr-Rückfrage:
1. **Was ist los?** Grund-Zeile.
2. **Ist mein Stand weg?** Der Satz, wo es stimmt mit „unverändert“ bzw. „unberührt“; bei L8 zuerst das Datum.
3. **Sichern:** „Exportieren ›“ als Eintrag direkt über den Knöpfen.
4. **Weiter:** „Neu laden“ bzw. „Ja, stimmt“ rechts; „Neue Welt“ und „Nein“ links als Umriss.

---

## States & Variants

| Zustand / Variante | Auslöser | Was sich ändert | Quelle |
| ---- | ---- | ---- | ---- |
| **Tab** | `display-mode` nicht `standalone` | Bei leerem Speicher zuerst die Anleitung (L3); Hinweisband „Probe im Browser“ steht ab dem Start (S Regel 18), auch über Ladebildschirm, Anleitung, Gründungsblatt, Meldebildschirm und Uhr-Rückfrage; solange keine Welt angelegt oder geladen ist, bewirkt ein Tipp darauf nichts, wie während eines Schritts (Entscheidung des Nutzers 2026-12-10, Review-Befund 2); dasselbe gilt für jedes andere Band ohne Welt (Zeile „Ohne Welt: jedes Band“; Entscheidung des Nutzers 2026-12-10 (EI-UX-OQ-14), nachgezogen in S, 17, `hauptbildschirm.md` und `spielstand.md`); Teil 1 endet mit E5 (ohne Speicher mit E4); Menü Spielstand hat „In die App umziehen“ | 19 Regeln 2, 3, 7 |
| **Installierte App** | `display-mode: standalone` | Keine Anleitung; bei leerem Speicher direkt das Gründungsblatt mit „Spielstand importieren“ (L2); Teil 1 endet mit E4; kein Band „Probe im Browser“ | 19 Regel 2, Edge Cases Umzug |
| **E1 bis E4** | nach jeder Gründung | Kopfzeile und Textkarte über der belebten Karte; E2 und E3 enden von selbst, E1 und E4 warten auf den Tipp | 19 Regel 7 (Entscheidung des Nutzers 2026-12-24, neuer Einstieg) |
| **E5** | Tab mit Speicher, nach E4 | Übersicht unter Abdeckung, Umriss um das Band, „Los geht’s“ | 19 Regel 7 |
| **Hafen ohne Rechteck** | Karte liefert für einen Hafen der Eröffnung keins | Szene läuft in der Übersicht; Texte und Knöpfe gleich | 19 Edge Cases |
| **E4 ohne offenen Erlös** | Erlöse der laufenden Periode sind 0 | kein „+“ in der Kopfzeile, Ersatztext; am Hafen steht der Betrag | 19 Edge Cases |
| **Zielkarte** | Ruhe; nach Teil 1, bei neuem Ziel im laufenden Besuch oder nach Tipp auf die Zielzeile | Wireframe 9; Karte und Leiste bedienbar | 19 Regel 16 |
| **Zielzeile** | Ruhe in der Übersicht; jeder spätere Besuch, nach „Später“ oder „Zur Karte“ | Wireframe 10 | 19 Regel 16 |
| **Ziel ausgeblendet** | Sheet, Lauf, Rückkehr, Folge, Szene, Schritt, „Was ist neu“ | weder Karte noch Zeile | 19 Regel 16 |
| **Zielzeile in der Nahsicht** | Der Spieler geht in die Nahsicht | Die Zeile fehlt, eine offene Zielkarte bleibt; in der Übersicht steht die Zeile wieder | 19 Regel 16; EI-UX-OQ-18 (Entscheidung des Nutzers 2026-12-24, neuer Einstieg) |
| **Alle Ziele erfüllt** | 19 Regel 15 | einmal der Schlusstext, danach nichts mehr | 19 Regel 16 |
| **T2-1 ohne Rechteck** | Karte liefert für die Marke keins | Karte ohne Ring; Text nennt den Ort; „Ansehen“ öffnet das Sheet trotzdem | 19 Regel 10 |
| **Überspringen in E2, E3** | „Überspringen“ | sofort Schlussbild von E4 mit Erlös; `teil1_fertig` bleibt false bis zum Ende | 19 Regeln 7, 8 |
| **Überspringen in T2-1** | „Überspringen“ | Abdeckung aus, `teil2_fertig` true, kein Sheet | 19 Regel 11 |
| **Abbruch durch Lauf** | Tab versteckt, bei Rückkehr meldet der Kern „Öffnen“ | E1 bis E4: Die Eröffnung endet. In der App und ohne Speicher wird `teil1_fertig` true; im Tab mit Speicher bleibt es false, bis E5 in Ruhe beendet ist. E5 und Teil 2: Werte unverändert, neu beim nächsten Eintritt in Ruhe. Ohne „Öffnen“: E1 bleibt, E2 bis E4 zeigen das Schlussbild von E4, ein Schritt steht weiter | 19 Edge Cases |
| **Neuladen in der Eröffnung** | App oder Tab während Teil 1 geschlossen | Die Eröffnung läuft nicht nach; im Tab E5, dann das aktuelle Ziel. Teil 2 beginnt wie sonst neu. Keine Lesezeile dazu (Spec-Entscheidung) | 19 Edge Cases |
| **Gründungsblatt geschlossen** | App schließt bei offenem Blatt | Eingabe verloren; nächster Start zeigt wieder Anleitung (Tab) bzw. Blatt (App) | 18 Edge Cases |
| **Speicher gelöscht (Safari)** | Spielstand meldet „leer“ | Anleitung wie beim ersten Start, ohne Hinweis auf den Verlust | 19 Edge Cases |
| **Ohne Speicher (L10)** | IndexedDB fehlt | Sheet „Speichern nicht möglich“ (SP4), dann Gründungsblatt; Link „Spielstand importieren“ gesperrt (40 %, Grund „In diesem Fenster wird nichts gesichert.“); danach Teil 1, sobald der Kern Live ist und das Blatt abgeglitten ist; eine Platzbestätigung gibt es nicht, weil nichts geschrieben wird (Spec-Entscheidung nach Review-Befund 9; 18 States „Gegründet ohne Platzbestätigung“; Nachzug in 19 Regel 4: EI-UX-OQ-13); Band „Speichern nicht möglich“ statt „Probe im Browser“, in App und Tab; über dem Gründungsblatt bewirkt ein Tipp darauf nichts, nach der Gründung läuft die Welt im Arbeitsspeicher, und nach Teil 1 öffnet der Tipp das Menü Spielstand ohne Speicher (UR15; Entscheidung des Nutzers 2026-12-10 (EI-UX-OQ-14)). E5 entfällt auch im Tab, weil das Band keinen Umzug-Weg hat (Entscheidung des Nutzers 2026-12-10, EI-UX-OQ-7). Danach steht statt eines Ziels die Karte „Hier nur zum Zuschauen“ (19 Regel 17) | 19 Edge Cases, Regel 7; `spielstand.md` UR15 |
| **Schreiben der neuen Welt scheitert** | Regel 4 | Ladebildschirm mit Sheet „Speichern nicht möglich“, dann mit Band; ein Tipp auf das Band bewirkt nichts (Entscheidung des Nutzers 2026-12-10 (EI-UX-OQ-14)); kein Teil 1, kein Weg zum Blatt bis zum Neuladen | 19 Regel 4; `spielstand.md` Zustand 5 |
| **Ohne Welt: jedes Band** | ein Hinweisband steht, solange keine Welt angelegt oder geladen ist: Ladebildschirm, Anleitung (Variante Start), Gründungsblatt vor dem Gründen, Meldebildschirm, Uhr-Rückfrage, Ladebildschirm nach gescheitertem Schreiben bis zum Neuladen | Ein Tipp auf das Band bewirkt nichts, ohne Druckzustand; das gilt für „Probe im Browser“, „Speichern nicht möglich“ (nach L10, nach gescheitertem Schreiben), „Exportiert, weiter in der App“ (Export aus der Meldung im Tab) und jedes andere Band. Mit der ersten angelegten oder geladenen Welt öffnet der Tipp wieder das Menü Spielstand (S, Meldungen), außer während eines Schritts (19 Regel 6) | Entscheidung des Nutzers 2026-12-10 (EI-UX-OQ-14); S Regel 18, UI Requirements; 17 Regel 21 |
| **Band mit Aktion während eines Schritts** | „Speicher voll“ oder „Nicht gesichert“ erscheint | Schritt bleibt; Band über der Abdeckung, Tipp ohne Wirkung. Nach dem Ende des Schritts oder der Szene ist der Export wieder erreichbar (Spec-Entscheidung, beantwortet 19 OQ-9) | 19 Regel 6 |
| **Kern nicht Live** | Nachholen | Schritt bleibt; in T2-2 zeigt der verdeckte Primärknopf „Netz holt auf“ (unsichtbar unter der Karte, sichtbar nach „Verstanden“) | 19 Edge Cases; `brennpunkt.md` Zustand 7 |
| **Uhr-Rückfrage, „woanders geöffnet“** | Kern lädt mit Rückfrage; Sperre von Spielstand | Schritt endet sofort, Werte unverändert; Rückfrage bzw. Sperre steht. Die Rückfrage steht auch mitten im Besuch über dem Ladebildschirm, der Karte und Stapel deckt (Spec-Entscheidung: der Kern steht in Laden; EI-UX-OQ-15) | 19 Edge Cases |
| **Anleitung, Menü ohne Speicher** | Tab, L10, Menü Spielstand → „In die App umziehen“ | Satz „In diesem Fenster ist nichts gesichert. In der App beginnst du mit einer neuen Welt.“ statt des Export-Hinweises; „Exportieren“ 40 % ohne Wirkung, Grund „In diesem Fenster wird nichts gesichert.“ direkt über der Knopfzeile; „Schließen“ und „‹ Zurück“ wie sonst (Wireframe 2c; Spec-Entscheidung des Nutzers 2026-12-10, Review-Befund 3; `spielstand.md` und S unverändert, der Menü-Eintrag bleibt frei) | `spielstand.md` UR15; L3 |
| **Meldung L4, L5** | gescheitert: Bitte aktualisieren, Migration gescheitert | Meldebildschirm mit Grund und Satz, „Exportieren ›“, „Neue Welt“ / „Neu laden“ (Wireframe 7) | 19 Regel 2 |
| **Meldung L6** | Beide Spielstandplätze ungültig | wie L4, Eintrag „Rohexport ›“; das Export-Sheet öffnet im Zustand Rohexport | 19 Regel 2; S Regel 15 |
| **Meldung L7** | Spieldaten beschädigt | wie L4 ohne „Neue Welt“; „Neu laden“ volle Breite | 19 Regel 2; Weltdaten |
| **Uhr-Rückfrage L8** | Uhr unplausibel | Datum der Geräteuhr, Satz, „Nein“ / „Ja, stimmt“ (Wireframe 8) | 19 Regel 2; Kern |
| **Uhr-Rückfrage nach „Nein“** | „Nein“ in L8 | Titel „Geräteuhr prüfen“, Grund „Uhr unplausibel.“, Satz zum Richtstellen; keine Knöpfe, bis das Spiel neu geöffnet wird (Spec-Entscheidung, EI-UX-OQ-15) | Kern Edge Cases Uhr |
| **Uhr-Rückfrage L9** | Ungültige Geräteuhr | Titel „Geräteuhr prüfen“, Grund, Satz; keine Knöpfe (Wireframe 8b) | 19 Regel 2, UI Requirements |
| **Meldung, Gründungsblatt offen** | „Neue Welt“ in L4 bis L6 | Blatt mit „Abbrechen“ (Layout Zones, Gründungsblatt); „Abbrechen“ führt zur Meldung zurück | 18 Regel 2, AC-19, AC-20 |
| **Prognose rechnet in T2-2** | erster Messpunkt fehlt | Umriss um „wird gerechnet“; Text der Karte gleich | 19 Edge Cases |
| **Brennpunkt verschwindet vor „Ansehen“** | Liste ändert sich in T2-1 | Schritt endet ohne `teil2_fertig`; nächster passender Brennpunkt ab T2-1 oder Ruhe | 19 Edge Cases |
| **Bewegung reduzieren** | Kontor → „Darstellung“ → „Bewegung reduzieren“ An oder System mit Systemwert | Abdeckung, Ring, Karte und Übergänge sofort im Endzustand; E2 und E3 als Standbild mit „Weiter ›“, Ausschnitt ohne Kamerafahrt, E4 sofort mit Erlös; Wartezeit nach Nachweis 0 ms | 19 Visual/Audio, Regel 9; BF3 B |
| **Querformat** | Gerät quer | Hinweis von 17 über allem; im Hochformat derselbe Schritt, eine Szene läuft an derselben Stelle weiter | 19 Edge Cases |
| **Kleines Gerät 320 × 568** | B = 320 | Textkarte und Zielkarte 288 dp breit, Text 256 dp (etwa 39 Zeichen je Zeile): Zielkarten bis 5 Zeilen; E1, E4, E5, T2-2 und T2-1 bei Engpass, Frachtberg und Unterbesetzt haben 3 Zeilen, T2-1 bei Hinkt und Fährt fast leer 2 Zeilen; Karte endet bei 488, Knöpfe 424–472; Tupfen in zwei Reihen; Anleitungsschritte brechen auf 2 Zeilen um | Layout Zones |
| **Größere Schrift (bis 200 %)** | Textgröße nach 17 Regel 25 (Systemgröße oder Feld „Textgröße“; Testbuild × 1,3 bis × 2,0) | Karte wächst auch über 130 % nach oben, Text höchstens 6 Zeilen, dann Scrollen in der Karte; Knopfzeile unverändert; „Überspringen“ und „Los geht’s“ stehen ungekürzt (brechen nach K9 im Knopf um) | 19 UI Requirements; BF2 A |
| **Was ist neu** | erster Eintritt in Ruhe nach einem Update | Sheet R1 mit Titel, Version und Datum, den Neuerungen (ohne eigene Überschrift) und dem Abschnitt „Behoben“; der Text scrollt, „Weiter“ (E6) steht fest unten. Bei mehreren verpassten Versionen stehen sie untereinander, neueste oben. Folgt der Textgröße bis 200 % | 19 Regel 14 |
| **Rückblick** | Kontor → „Einstieg wiederholen“ | Stapel schließt; E2 bis E4 mit „Rückblick“ in der Kopfzeile, ohne Kasse und „+“; im Tab E5; Werte und Ziele unverändert | 19 Regel 13 |

---

## Interaction Map

Eingabe: nur Touch, ein Finger (`hauptbildschirm.md`).

| Element | Geste | Sofortige Rückmeldung | Ergebnis |
| ---- | ---- | ---- | ---- |
| „Leinen los“ | Tipp | Druckzustand: Fläche Petrol-Hoch | E2 beginnt, erste Bewegung höchstens 100 ms nach Finger hoch |
| „Weiter ›“ | Tipp | Druckzustand: Fläche Petrol-Hoch, solange der Finger liegt (Spec-Entscheidung, analog 17 Game Feel) | E4: E5 oder Ende von Teil 1; Zielkarte: nächstes Ziel; bei reduzierter Bewegung nächste Szene |
| „Ansehen“ (T2-1) | Tipp | Druckzustand | Brennpunkt-Sheet öffnet ≤ 33 ms nach Finger hoch |
| „Takt ändern“ (Zielkarte Z1 a) | Tipp | Druckzustand | Linien-Panel der Startlinie, ersatzweise der eigenen aktiven Linie mit Schiff und kleinster `quelle`, ohne Vorauswahl; kein Kommando |
| „Investieren“ (Zielkarte) | Tipp | Druckzustand | Investieren-Blatt von 17; kein Kommando |
| „Schiff zuteilen“ (Zielkarte Z1 c, Z3 d) | Tipp | Druckzustand | Linien-Panel der eigenen Linie ohne Schiff, bei Z3 d der Fernlinie, bei mehreren der mit der kleinsten `quelle`; kein Kommando |
| „Ansehen“ (Zielkarte) | Tipp | Druckzustand | Brennpunktliste von 17 |
| „Später“, „Zur Karte“ | Tipp | Druckzustand wie „Überspringen“ | Zielkarte wird in 150 ms zur Zielzeile |
| Zielzeile | Tipp | Druckzustand: Fläche Knochen-Zwei 25 % | Zielkarte |
| „Los geht’s“ | Tipp | Druckzustand | Teil 1 endet, `teil1_fertig` true, Abdeckung 200 ms aus |
| „Überspringen“ | Tipp | Druckzustand: Fläche Knochen-Zwei 25 % hinter dem Text (wie UR7) | E2, E3: Schlussbild von E4; T2-1: Teil 2 endet (19 Regeln 7, 11). Keine Rückfrage (Spec-Entscheidung) |
| „Verstanden“ | Tipp | Druckzustand | `teil2_fertig` true; Karte und Hervorhebung weg; Sheet offen, Knopfzeile des Sheets sichtbar |
| Karte, Leiste, Band, Sheet | jede | keine | nichts, solange eine Szene oder ein Schritt steht (19 Regel 6); neben Zielkarte und Zielzeile wie sonst |
| „Im Browser probieren“ | Tipp | Druckzustand | Gründungsblatt (200 ms von unten) |
| „Exportieren“ (Anleitung, Menü) | Tipp | Druckzustand | Export-Sheet als Ebene 2 (`spielstand.md`) |
| „Schließen“, „‹ Zurück“ (Anleitung, Menü) | Tipp | Druckzustand | Menü Spielstand |
| Griff (nur Menü-Variante) | Ziehen | folgt 1:1 | über `zieh_zu` schließt der Stapel (R1) |
| „Exportieren“ (Anleitung, Menü ohne Speicher) | Tipp | keine | nichts; der Grund steht schon über der Knopfzeile (L3) |
| Link „Spielstand importieren“ | Tipp | Druckzustand: Text unterstrichen 2 dp | Import-Sheet; ohne Speicher keine Wirkung |
| Jedes Hinweisband vor der Welt („Probe im Browser“, „Speichern nicht möglich“, „Exportiert, weiter in der App“ und jedes andere; über Ladebildschirm, Anleitung, Gründungsblatt vor dem Gründen, Meldebildschirm, Uhr-Rückfrage und dem Ladebildschirm nach gescheitertem Schreiben) | Tipp | keine | nichts, bis eine Welt angelegt oder geladen ist; danach öffnet es das Menü Spielstand (S, Meldungen), nach L10 das Menü ohne Speicher (UR15) (Entscheidung des Nutzers 2026-12-10; für alle Bänder Entscheidung des Nutzers 2026-12-10 (EI-UX-OQ-14)) |
| „Exportieren ›“ bzw. „Rohexport ›“ (Meldung) | Tipp | Druckzustand: Fläche Knochen-Zwei 25 % (E1) | Export-Sheet als Ebene 2 mit „‹ Zurück“ (`spielstand.md`, SL1; L6 Zustand 3); „‹ Zurück“, Griff und Systemgeste führen zur Meldung |
| „Neu laden“ (Meldung) | Tipp | Druckzustand | Seite lädt neu; Ladebildschirm, neue Verteilung (19 States) |
| „Neue Welt“ (Meldung L4 bis L6) | Tipp | Druckzustand: Füllung Knochen-Zwei | Gründungsblatt mit „Abbrechen“ (200 ms von unten); weiter nach 18 Regel 2 mit dem Bestätigungsstreifen von Spielstand |
| „Ja, stimmt“ (L8) | Tipp | Druckzustand | Antwort Ja an Spielstand; Sheet schließt 150 ms, Ladebildschirm bleibt, bis der Kern nachgeholt hat und die Verteilung folgt; keine Rückfrage, das Sheet selbst ist die Rückfrage |
| „Nein“ (L8) | Tipp | Druckzustand | Antwort Nein an Spielstand; das Sheet wechselt ohne Bewegung in den Zustand nach „Nein“ (Wireframe 8b) |
| Meldebildschirm, Uhr-Rückfrage: Kopf, leerer Ladebildschirm | jede | keine | nichts; kein Griff, Systemgeste ohne Wirkung (Spec-Entscheidung: ein Zuziehen ließe einen leeren Ladebildschirm zurück) |
| Schrittanzeige, Titel, Text | jede | keine | nichts; längerer Text scrollt senkrecht |
| Systemgeste Zurück | Wischen vom Rand | keine | in einem Schritt ohne Wirkung (Spec-Entscheidung: wie ein Tipp außerhalb, 19 Regel 6). Die Technik des Abfangens besitzt HB-OQ-5 in `hauptbildschirm.md` (17 OQ-2); diese Spec führt dazu keine eigene Frage (Review-Befund 10) |

- Loslassen außerhalb eines Knopfs ist kein Tipp. Doppeltipp, Langdruck und Pinch haben keine Wirkung.
- Ein Tipp während einer Überblendung setzt sie ans Ende; der Tipp gilt im Endzustand (19 Game Feel).
- Zeitgeber nur in E2 und E3 (19 Tuning Knobs): Alles andere steht, bis der Spieler tippt (19 Game Feel, „Kein Selbstlauf“).

---

## Data Requirements

| Daten | Quelle | Lesen/Schreiben | Hinweis |
| ---- | ---- | ---- | ---- |
| Ladeergebnis L1 bis L10, Grund | Spielstand | lesen | Verteilung (19 Regel 2); Grund-Zeile der Meldung |
| Datum und Uhrzeit der Geräteuhr | Simulationskern (UI Requirements, Meldung „Uhr unplausibel“: „Angezeigtes Datum“) | lesen | Datumszeile der Uhr-Rückfrage, Format nach Gebietsschema |
| Antwort auf die Uhr-Rückfrage (Ja, Nein) | Spielstand | **geben** | 19 Interactions; kein Kommando an den Kern (19 Regel 6) |
| Gültiger Platz vorhanden | Spielstand | lesen | Eintrag „Exportieren“ oder „Rohexport“ (L6) |
| Tab oder App (`display-mode`) | Spielstand (Regel 18) | lesen | Anleitung, E5 |
| System iOS oder anderes | Host | lesen | Text der Anleitung; Erkennung offen (19 OQ-1) |
| `name`, `heimathafen` | Reederei-Identität, `identitaet_lesen()` | lesen | E1 |
| Startlinie (eigene Linie mit kleinster `quelle`), Hafennamen | Liniennetz und Takt | lesen | Eröffnung, Z3 (Häfen und Regionen eigener Linien) |
| Startschiff | Schiffe und Reisen | lesen | Eröffnung; Zustand und `t_abfahrt` für Z1; Schiffe ohne Linie und `schiffe_zugeteilt` für Z3 |
| `teu_je_punkt` (120) | Karte | lesen | Z2 |
| Kasse, Hauptbuch-Zeilen der Art Erlös und Erlöse der laufenden Periode als Anzeigebetrag `rund_div(roh, 100)` | Wirtschaft und Abrechnung | lesen | Eröffnung (einmal gelesen, 19 Regel 7), Ziele (je Snapshot) |
| Je eigener Linie `status`, `takt_h`, `frei_ab`, `schiffe_bedarf`; `start_takt_stufe` | Liniennetz und Takt, Investitionen und Netzstile | lesen | Z1 |
| `kaufpreis`, `region_preis(n)`, `linie_preis`, erschlossene Regionen | Weltdaten, Investitionen und Netzstile | lesen | Z3; `linie_preis` auch Z1 b |
| `t_g`, `vorlauf_s` | Gründung (Host), Schiffe und Reisen | lesen | Kopfzeile, gezeigte Zeit (19 Formulas) |
| Element-Rechtecke | Karte | lesen | Ring, Lage |
| Brennpunktliste, Ort, Art, annehmbar | Brennpunkte und Maßnahmen | lesen | Teil 2 |
| Ruhe, Lauf, Folge, Nachweis-Zustand, Kern Live | 17, 16, Nachweis, Kern | lesen | Bedingung Regel 9 |
| Bewegung reduzieren | Geräte-Einstellung (Kontor → Darstellung) | lesen | Übergänge, Wartezeit |
| `teil1_fertig`, `teil2_fertig` | Abschnitt `einstieg` | **schreiben** (sofort im Speicher, gesichert mit dem nächsten Platz) | 19 Regel 12; kein Kommando |
| aktueller Schritt, N | Einstieg | eigener Zustand | nicht gespeichert; das aktuelle Ziel wird abgeleitet (19 Regel 15) |

---

## Events Fired

| Aktion | Signal | Daten |
| ---- | ---- | ---- |
| Szene oder Schritt erscheint | „Schritt gezeigt“ (für Audio 26) | Teil, Nummer, Element |
| „Weiter ›“ in E4, „Los geht’s“, „Überspringen“ in T2-1, „Verstanden“ | „Teil beendet“; Ende des Rufs an Karte und 17 | Teil, Art des Endes (Schlusswort oder Überspringen) |
| Schrittwechsel | Ruf „Einstieg“ mit Element an die Karte bzw. „Hervorheben“ an 17 | Element |
| E1 bis E4 | Rufe der Eröffnungsfahrt an die Karte (Karte Regel 21) | Schiff, Häfen, gezeigte Zeit, Umschlag mit Menge in TEU, Erlös, Ende |
| Ziel wird erfüllt | „Ziel erfüllt“ (für Audio 26) | Ziel |
| „Takt ändern“, „Schiff zuteilen“, „Investieren“, „Ansehen“ (Zielkarte) | Ruf an 17: Linien-Panel, Investieren-Blatt bzw. Brennpunktliste öffnen | Linie bei „Takt ändern“ und „Schiff zuteilen“, sonst – |
| Beginn von E5 oder Teil 2 in Nahsicht | Ruf „Welt“ an die Karte | – |
| „Ansehen“ in T2-1 | Ruf an 17: Brennpunkt-Sheet öffnen (ersetzt den Stapel) | Brennpunkt |
| „Im Browser probieren“ | Ruf an Reederei-Identität: Blatt öffnen | Fall „leer“ |
| „Exportieren“ (Anleitung, Menü) | Ruf an Spielstand: Export öffnen | – |
| „Exportieren ›“, „Rohexport ›“ (Meldung) | Ruf an Spielstand: Export öffnen | Art (Export, Rohexport) |
| „Neu laden“ (Meldung) | Neuladen der Seite über den Host | – |
| „Neue Welt“ (Meldung) | Ruf an Reederei-Identität: Blatt öffnen | Fall „Laden gescheitert“ (mit „Abbrechen“) |
| „Ja, stimmt“, „Nein“ (Uhr-Rückfrage) | Antwort an Spielstand | Ja oder Nein |
| Werte gesetzt | Abschnitt `einstieg` an Spielstand | `teil1_fertig`, `teil2_fertig` |

Keine Analytik im MVP; die Test-Messung schreibt nichts aus Einstieg (19 Interactions). Kein Ton, keine Haptik (19 Visual/Audio, Audio).

---

## Transitions & Animations

| Übergang | Dauer und Kurve | Reduzierte Bewegung | Quelle |
| ---- | ---- | ---- | ---- |
| Ladebildschirm | ohne Bewegung | – | 19 Regel 1 |
| Ladebildschirm → Anleitung | Sheet 200 ms von unten, ease-out | sofort | 17; Spec |
| Ladebildschirm → Meldebildschirm, Uhr-Rückfrage | Sheet 200 ms von unten, ease-out; mitten im Besuch zuerst Ladebildschirm ohne Bewegung über Karte und Stapel | sofort | 17; Spec |
| Uhr-Rückfrage L8 → nach „Nein“ | Titel, Grund, Satz tauschen ohne Bewegung, Knopfzeile entfällt, Sheet bleibt auf `sheet_min` | – | Spec |
| Uhr-Rückfrage → „Ja, stimmt“ | Sheet schließt 150 ms | sofort | 17 |
| Meldung → Export (Ebene 2) | 150 ms Überblendung | sofort | `interaction-patterns.md`, Animation Standards |
| T2-2: Dämpfung des Sheets | mit der Hervorhebung 150 ms ein; nach „Verstanden“ mit der Textkarte aus | sofort | Spec (Review-Befund 5) |
| Anleitung → Gründungsblatt | Anleitung schließt 150 ms, Blatt 200 ms von unten | sofort | 18 Game Feel |
| Blatt gleitet ab, Abdeckung aus | 250 ms | sofort | 18 Game Feel |
| E1 → E2 | Kamerafahrt 800 ms (Karte Regel 21); Text tauscht ohne Bewegung | Ausschnitt steht sofort | 19 Regel 7 |
| E2, E3, E4 | 3 400, 9 000, 4 400 ms (19 Tuning Knobs); E4 bleibt danach stehen | Standbilder, weiter per Tipp | 19 Regel 7 |
| E4 → E5 oder Ruhe | Karte fährt 800 ms zur Übersicht, Textkarte und Kopfzeile sofort aus | sofort | Karte Regel 21 |
| Zielkarte erscheint, Zielzeile ↔ Zielkarte | 150 ms, ease-out | sofort | Spec |
| Balken, Segmente | ohne Bewegung, kein Hochzählen | – | Wirtschaft, Visual/Audio |
| Beginn von E5 oder T2-1 | Abdeckung ein 200 ms, dann Ring 150 ms, Textkarte 150 ms von unten | sofort | 19 Visual/Audio |
| Schrittwechsel | Ring 200 ms Überblendung; Text, Titel, Anzeige ohne Bewegung | sofort | 19 Visual/Audio |
| Hervorhebung von 17 | 150 ms Einblenden | sofort | `interaction-patterns.md` |
| T2-1 → T2-2 | Textkarte und Ring sofort aus; Sheet 200 ms von unten mit Fokus; danach Hervorhebung 150 ms und Textkarte 150 ms von unten an ihrem neuen Ort (Spec-Entscheidung) | sofort | 19 Regel 10; `brennpunkt.md` |
| Ende von E5 oder Teil 2 | Abdeckung 200 ms aus, Karte gleichzeitig aus (Spec-Entscheidung) | sofort | 19 Regel 8 |
| Druckzustand | im nächsten Bild | – | 19 Game Feel |

Textkarte, Kopfzeile, Zielkarte und Zielzeile pulsieren und federn nie und bewegen sich nicht im Stand (19 Visual/Audio). Für die Karte gilt ihre Regel 17.

---

## Input Method Completeness Checklist

Unterstützt ist nur Touch, wie `hauptbildschirm.md`. Tastatur, Gamepad und Maus sind keine Zielgeräte.

**Touch**

- [x] Jeder Knopf der Textkarte liegt unter `daumen_oben` auf allen Fixtures, auch in T2-2 und bei 130 % (Layout Zones; 19 AC-6).
- [x] Jedes Ziel misst mindestens 44 × 44 dp: Knöpfe der Karte 48 hoch und halbe Breite (REF 155 dp, 320 dp 120 dp), Link 44, Knöpfe der Anleitung 48, Tupfen 48 × 48.
- [x] Der Druckzustand ist sichtbar, solange der Finger liegt; Loslassen außerhalb ist kein Tipp.
- [x] Ein Finger genügt; kein Ziehen nötig (Griff nur in der Menü-Variante, mit „Schließen“ als Alternative).
- [x] Kein Zeitdruck: keine Frist; E2 und E3 laufen von selbst weiter, ihr Text steht bei reduzierter Bewegung bis zum Tipp und ist über den Rückblick wiederholbar.
- [x] Ein Schritt sperrt alle anderen Eingaben; der Querformat-Hinweis liegt über allem.
- [x] Das Namensfeld des Gründungsblatts liegt über `daumen_oben`; es gilt als Ausnahme von 17 Regel 1 nach E7, weil beim Tippen die Tastatur den Daumenbereich belegt. Tupfen, Knopf und Link liegen unter `daumen_oben` des Blatts (Layout Zones; EI-UX-OQ-5, entschieden 2026-12-10).
- [x] Meldebildschirm und Uhr-Rückfrage: Eintrag und Knöpfe liegen auf allen Fixtures unter `daumen_oben` (Layout Zones), jedes Ziel 48 dp hoch, Knöpfe halbe Breite 175 / 140 dp.
- [ ] Systemgeste Zurück: Technik offen; Besitzer ist HB-OQ-5 in `hauptbildschirm.md` (Safe Area und Abfangen der Systemgeste, 17 OQ-2), keine eigene Frage dieser Spec.

**VoiceOver / AccessKit (nicht MVP, Vorgabe für später)**

- [ ] Fokus-Reihenfolge der Textkarte: Titel, Schrittanzeige („Schritt 1 von 2“), Text, „Weiter“, „Überspringen“ (19 UI Requirements: „liest Titel und Text der Textkarte und dann ‚Weiter‘“). Der Pfeil „›“ wird nicht vorgelesen.
- [ ] Solange ein Schritt steht, sind Karte, Leiste, Band und Sheet aus dem Fokusbaum genommen, außer dem hervorgehobenen Element als Lesetext; kein Fokus auf gesperrte Elemente.
- [ ] Anleitung: Titel, Satz, Schritte 1 bis 3, Haltbarkeit, Knopf. Das Teilen-Symbol hat den Vorlesetext „Teilen-Symbol“.
- [ ] Ist AccessKit im Web-Export aktiv, ohne dass das MVP es pflegt, darf kein Fokus auf Elemente unter der Abdeckung fallen (EI-UX-OQ-8).

---

## Accessibility

Grundlage: Stufe Standard, Touch-Zuschnitt (`design/accessibility-requirements.md`, BF1).

| Punkt | Umsetzung hier | Prüfung |
| ---- | ---- | ---- |
| Trefferflächen | mindestens 44 × 44 dp (Checkliste) | Mockup |
| Text auf der Textkarte | Petrol-Grund auf Knochenweiß 10,51:1 (`brennpunkt.md`); Schrittanzeige Petrol 75 % auf Knochenweiß ergibt `#446065` mit 5,35:1, also ≥ 4,5:1 (Review-Befund 12, nachgerechnet nach WCAG) | erfüllt |
| „Weiter ›“ | Knochenweiß auf Petrol-Grund 10,51:1 | wie oben |
| Anleitung | Knochenweiß auf Petrol-Hoch 7,51:1; Knochen-Zwei 5,25:1 | `brennpunkt.md` |
| Ring und Umriss | Knochenweiß gegen Abdeckung (Petrol-Grund 82 % über der Karte) ≥ 3:1. Gerechnet nach WCAG, nicht im Mockup gemessen: über dem ungünstigsten Untergrund Knochenweiß ergibt die Abdeckung `#34545B`, Ring 6,48:1; über Petrol-Hoch (gedämpftes Sheet in T2-2) `#0E3844`, Umriss 9,96:1; über Petrol-Grund 10,51:1. Der weiche Rand liegt ganz zwischen Rechteck und Ring, der Ring liegt über voller Abdeckung (Layout Zones, „Führungsring und Abdeckung“; Spec-Entscheidung, UX-Review Lauf 2, Hinweis 6; EI-UX-OQ-17); damit gilt 6,48:1 am ganzen Ring. Grund: Läge der Ring im Rand von 16 dp (Deckkraft bei 6 bis 8 dp etwa 31 bis 41 %), hätte er über Knochenweiß nur 1,80:1 bis 2,25:1 und über Knochen-Zwei 2,43:1 bis 2,95:1, also unter 3:1 (WCAG 1.4.11); ein eingetragener Randwert würde den Mangel nur belegen, nicht beheben | gerechnet; Mockup Block 2 beim nächsten Stand nachziehen |
| Meldebildschirm, Uhr-Rückfrage | Knochenweiß auf Petrol-Hoch 7,51:1; Grund-Zeile und Satz in Knochenweiß; „Neue Welt“ und „Ja, stimmt“ als Umriss ohne Signalfarbe, unumkehrbar zeigt bei „Ja, stimmt“ das Icon und der Satz „Die Spielzeit kann danach nicht zurück.“ | `brennpunkt.md`; E6 |
| „Exportieren“ gesperrt (Menü ohne Speicher) | 40 % (WCAG 1.4.3 ausgenommen), Grund in voller Deckkraft Knochenweiß 7,51:1 | L3 |
| Zustand nie nur über Farbe | Der Text nennt jedes Element; die Schrittanzeige ist Text; der gewählte Tupfen hat Ring, Häkchen und Farbnamen (18 Visual) | Graustufen-Probe |
| Signalfarbe | keine in Teil 1, Zielkarte, Zielzeile, Anleitung, Ladebildschirm; Zinnober nur an der echten Marke in T2-1, Messing nur an der echten Prognose-Zeile in T2-2 | 19 Visual/Audio |
| Textgröße | nach 17 Regel 25 (Entscheidung des Nutzers 2026-12-14): Systemgröße oder Feld „Textgröße“, bis 200 %; die Textkarte wächst nach oben, die Knopfzeile bleibt; ersetzt „feste Größen, 130 %“ (BF2 A) | Builds × 1,3 und × 2,0 auf 320 × 568; Einstieg AC-25 |
| Reduzierte Bewegung | alles sofort; Wartezeit nach Nachweis 0 ms | Schalter „Darstellung“ (BF3 B) |
| Lesezeit | Selbstlauf nur in E2 (4 Wörter und Titel, 3,4 s) und E3 (13 Wörter und Titel, 9 s); jeder Teil wiederholbar (Kontor → „Einstieg wiederholen“) | 19 Game Feel |
| Kognitive Last | ein Element je Schritt, ein Ziel zur Zeit; höchstens drei Sätze je Karte, T2-1 hat drei (Entscheidung des Nutzers 2026-12-10, EI-UX-OQ-1; Review-Befund 7; nachgezogen in 19 UI Requirements) | – |
| Screenreader | nicht im MVP (17 OQ-3); Reihenfolge oben als Vorgabe | HB-OQ-9 |

---

## Localization Considerations

- **Quelltext Deutsch.** Alle Texte dieser Spec sind deutsch und laufen über Sprachschlüssel. Vorschlag für Präfixe: `ei_` (Einstieg: Textkarte, Anleitung, Ladebildschirm). Die Texte des Gründungsblatts gehören 18 (`identitaet.*`). Die Namen der Meldungen (Grund-Zeilen) gehören Spielstand, Kern und Weltdaten; Titel und Sätze von Meldebildschirm und Uhr-Rückfrage legt diese Spec fest (`ei_meldung_*`, `ei_uhr_*`).
- **Platzhalter** {Hafen}, {Name}, {Hafen A}–{Hafen B}, {teu_je_punkt}, {Kasse}, {Linie}, {Stunden}, {Takt_alt}, {Takt_neu}, {Tag}, {Uhrzeit}, {Bedarf}, {Zahl}, {Region}, {Fernhafen} und die Preise werden eingesetzt, nie im Satz zusammengebaut. Satzstellung und Fall hängen in anderen Sprachen am Platzhalter; jede Sprache braucht ihre ganzen Sätze. T2-1 hat deshalb je Art einen eigenen ganzen Text (`ei_t2_art_engpass`, `ei_t2_art_frachtberg`, `ei_t2_art_hinkt`, `ei_t2_art_unterbesetzt`, `ei_t2_art_leer`; EI-UX-OQ-1, entschieden 2026-12-10); die Platzhalter dort sind {Hafen} und {Linie}, nie das Wort der Art.
- **Längenreserve +40 %.** Die Textkarte wächst nach oben, höchstens 6 Zeilen, dann scrollt sie; die Knopfzeile bleibt. Richtzahlen (Rolle Feld 15 dp, etwa 6,5 dp je Zeichen):

| Text | Breite auf 320 dp | Richtzahl | Längster deutscher Text |
| ---- | ---- | ---- | ---- |
| Text der Textkarte | 256 dp | etwa 39 Zeichen je Zeile, 6 Zeilen | Zielkarten: siehe EI-UX-AC-37. T2-2, 106 Zeichen (3 Zeilen; +40 % 148, 4 Zeilen); T2-1 Engpass mit „Rotterdam“ 103 Zeichen (3 Zeilen; +40 % 144, 4 Zeilen) |
| Titel der Karte (fett) | 256 dp minus Anzeige 40 dp | etwa 28 Zeichen | „Leinen los nach Rotterdam“, 25; Zielkarte ohne Anzeige „Dein Ziel: die erste Fernlinie“, 30 (etwa 35 Zeichen passen) |
| Knopf halbe Breite | 120 dp minus Innenrand 24 | etwa 14 Zeichen je Zeile, 2 Zeilen (K9) | „Überspringen“, 12 |
| Anleitungsschritt | 288 − 24 − 8 = 256 dp | 2 Zeilen à etwa 39 | „Öffne Ocean Trade Dominion vom Home-Bildschirm.“, 47 (2 Zeilen) |
| „Im Browser probieren“ | 288 dp | einzeilig | 20 |
| Titel „Als App installieren“ (Rolle Titel 17 dp) | 288 dp minus „‹ Zurück“ in der Variante Menü, etwa 200 dp | etwa 27 Zeichen (Titel, etwa 7,4 dp je Zeichen) | 20 (einzeilig); +40 % 28: in der Variante Start einzeilig, in der Variante Menü zwei Zeilen, die Titelzeile wächst von 44 auf 64 dp, nie gekürzt (Spec-Entscheidung; Titel seit 2026-12-19 „Als App installieren“ statt Spielname, weil „Ocean Trade Dominion installieren“ mit 33 Zeichen die Zeile sprengt) |
| Satz zur Sicherheit (Rolle Feld) | 288 dp | etwa 44 Zeichen je Zeile | „Dein Spielstand ist nur in der App dauerhaft sicher.“, 52 (2 Zeilen; +40 % 73, 2 Zeilen) |
| Export-Hinweis (Rolle Nebentext, etwa 5,6 dp je Zeichen) | 288 dp | etwa 51 Zeichen je Zeile | 92 (2 Zeilen; +40 % 129, 3 Zeilen) |
| Satz zum leeren Fenster (Nebentext, Menü ohne Speicher) | 288 dp | etwa 51 Zeichen je Zeile | 84 (2 Zeilen; +40 % 118, 3 Zeilen) |
| Haltbarkeit (Rolle Nebentext) | 288 dp | etwa 51 Zeichen je Zeile | „Im Browser bleibt dein Stand womöglich nur einige Tage.“, 55 (2 Zeilen; +40 % 77, 2 Zeilen) |
| Grund am gesperrten „Exportieren“ (Nebentext) | 288 dp | einzeilig bis etwa 51 Zeichen | 40 (+40 % 56: 2 Zeilen, die Zeile wächst nach oben, die Knopfzeile bleibt) |
| Titel der Meldung, Uhr-Rückfrage | 288 dp | etwa 39 Zeichen | „Stimmt das Datum?“, 17 |
| Grund-Zeile (Rolle Feld halbfett) | 288 dp | etwa 42 Zeichen | „Beide Spielstandplätze ungültig.“, 32 (+40 % 45: 2 Zeilen, Grund-Zeile 24 → 43,5 dp) |
| Satz der Meldung (Rolle Feld) | 288 dp | etwa 44 Zeichen je Zeile | L4, 87 (REF und SE 2 Zeilen, 320 × 568 3 Zeilen; +40 % 122: REF 3, 320 × 568 3 bis 4 Zeilen); Zeilen je Grund und Fixture in Layout Zones; `sheet_oben` rückt je Zeile über 240 dp Inhalt 19,5 dp nach oben (Layout Zones) |
| Satz der Uhr-Rückfrage | 288 dp | etwa 44 Zeichen je Zeile | L9, 115; L8, 121 (3 Zeilen; +40 % 170, 4 Zeilen) |
| Satz nach „Nein“ (Uhr-Rückfrage, `ei_uhr_*`) | 288 dp | etwa 44 Zeichen je Zeile | „Stell die Uhr deines Geräts richtig und öffne Ocean Trade Dominion neu. Bis dahin rechnet das Netz nicht.“, 95 (REF und SE 2 Zeilen, 320 × 568 3 Zeilen; +40 % 133: REF 3, 320 × 568 4 Zeilen; Inhalt bleibt unter `sheet_min` 240) |
| Datumszeile (Rolle Titel fett) | 288 dp | etwa 39 Zeichen | „10. Dezember 2026, 14:32“, 24; Format nach Gebietsschema |
| Knöpfe der Meldung, halbe Breite | 140 dp minus Innenrand 24 | etwa 17 Zeichen je Zeile, 2 Zeilen | „Ja, stimmt“, 10; „Neue Welt“, 9 |
| Name in E1 | – | bis 24 Zeichen (`name_max`) | E1 mit 24 Zeichen: 3 bis 4 Zeilen auf 320 |
| Kopfzeile der Eröffnung | 288 dp | eine Zeile, Kürzung nach Layout Zones | „Do 00:02 · Zeitraffer“ und „Kasse 100 000“ |

- **Begriffe des Systems.** „Zum Home-Bildschirm“ und das Teilen-Symbol sind Wortlaute von iOS und ändern sich mit der Sprache und der iOS-Version; der Text der Anleitung muss sie je Sprache aus dem System übernehmen (EI-UX-OQ-3).
- **Zahlen** mit Tausendertrennung wie im übrigen Spiel, Leerzeichen statt des Punkts im Entwurf („100 000“); Währungszeichen offen.

---

## Acceptance Criteria

Fixtures wie in 17 und 19 (`EO_REF`, `EO_SE`, `EO_KLEIN`, `FAKE_SPIELSTAND`, `FAKE_KARTE`, `FAKE_17`, `FAKE_BRENNPUNKTE`). UI-Prüfungen mit Playwright im Web-Build; Belege nach `production/qa/evidence/`.

- [ ] **EI-UX-AC-1 (Ladebildschirm)** Mit `FAKE_SPIELSTAND`-Verzug 2 s zeigt der Bildschirm in der App nur Petrol-Grund `#0C3440` und „Ocean Trade Dominion“ in Knochenweiß, 28 dp, mittig; im Tab steht zusätzlich nur das Band „Probe im Browser“ (EI-UX-AC-27); Screenshots nach 0,5 s und 1,5 s sind pixelgleich.
- [ ] **EI-UX-AC-2 (Anleitung, Start)** Im Tab mit leerem Speicher steht das Sheet mit dem Titel „Als App installieren“, dem Satz „Dein Spielstand ist nur in der App dauerhaft sicher.“, genau drei nummerierten Schritten, dem Satz „Im Browser bleibt dein Stand womöglich nur einige Tage.“ und genau einem Knopf „Im Browser probieren“ als Umriss, 48 dp hoch, Oberkante unter `daumen_oben`. Kein Griff; Ziehen am Kopf schließt nichts.
- [ ] **EI-UX-AC-3 (Anleitung, Menü)** Im Tab mit Speicher steht aus Menü Spielstand → „In die App umziehen“ die Anleitung als Ebene 2 mit „‹ Zurück“, dem Export-Hinweis über den Schritten und der Knopfzeile „Schließen“ links, „Exportieren“ rechts; „Im Browser probieren“ fehlt. „Exportieren“ öffnet das Export-Sheet.
- [ ] **EI-UX-AC-4 (Gründungsblatt im Ablauf)** In der App mit leerem Speicher steht das Blatt mit dem Titel „Deine Reederei“, ohne „Abbrechen“ und mit der 44 dp hohen Zeile „Spielstand importieren“ unter „Reederei gründen“. Auf `EO_KLEIN` stehen die 7 Tupfen in zwei Reihen (4 + 3), jeder mit 48 × 48 dp Trefferfläche. Bei geschlossener Tastatur beginnt das Blatt bei 439 / 296 / 149 dp, die Tupfen bei 587 / 444 / 297 dp, also nicht über `daumen_oben` des Blatts (555,7 / 444 / 297); das Namensfeld liegt bei 483 / 340 / 193 dp darüber (Ausnahme nach E7).
- [ ] **EI-UX-AC-5 (Lage der Textkarte)** In E1 bis E5 und in T2-1 endet die Textkarte 8 dp über der Leiste (730 / 587 / 488 dp) und ist B − 32 dp breit; ihre Knöpfe liegen bei 666–714 / 523–571 / 424–472 dp.
- [ ] **EI-UX-AC-6 (Texte der Eröffnung)** Mit der Welt „Nordlicht“, Kasse 100 000 und Erlös 6 300 zeigen E1 bis E4 Titel, Text und Knöpfe der Tabelle „Titel und Texte der Szenen und Schritte“ wörtlich; im Tab folgt E5. (Entscheidung des Nutzers 2026-12-24, neuer Einstieg)
- [ ] **EI-UX-AC-7 (Schrittanzeige)** T2-1 zeigt „1 / 2“, T2-2 „2 / 2“; E1 bis E5 und die Zielkarte zeigen keine Anzeige „n / N“. (Entscheidung des Nutzers 2026-12-24, neuer Einstieg)
- [ ] **EI-UX-AC-8 (Schlusswort)** In der App und im Tab ohne Speicher endet Teil 1 mit „Weiter ›“ in E4, im Tab mit Speicher mit „Los geht’s“ in E5. T2-2 trägt „Verstanden“ am Ort von „Ansehen“ und kein „Überspringen“. (Entscheidung des Nutzers 2026-12-24, neuer Einstieg)
- [ ] **EI-UX-AC-9 (Hervorhebung 17)** In E5 umgibt ein geschlossener Knochenweiß-Umriss 2 dp das Hinweisband mit 4 dp Abstand; in T2-2 Zeile 2 des ersten nicht gesperrten Felds mit 4 dp Abstand und Radius 6.
- [ ] **EI-UX-AC-10 (Ring)** In T2-1 hat der Ring 2 dp, eine Lücke von 60° oben rechts und 6 dp Abstand zum Rechteck aus `FAKE_KARTE`; außer dem Element liegt die Karte unter 82 % Petrol-Grund. In E1 bis E4 gibt es weder Ring noch Abdeckung.
- [ ] **EI-UX-AC-11 (T2-2 Lage)** Auf `EO_REF` (Sheet eines Hafens, `zeile_h` 60), `EO_SE` und `EO_KLEIN` (`zeile_h` 80) beginnt die Textkarte in T2-2 nicht über der Unterkante des Umrisses um die Prognose-Zeile + 8 dp, also nicht über 626 / 447 / 348 dp (ein Maß für alle Fixtures, Review-Befund 8). Außer der hervorgehobenen Zeile samt Umriss liegt das Sheet unter 82 % Petrol-Grund. Die Hervorhebung der Prognose-Zeile ist in keinem Fixture verdeckt. Die Knopfzeile der Karte liegt in Ebene über der Knopfzeile des Sheets und deckt sie (746–794 / 603–651 / 504–552 dp); Tipps dort erreichen das Sheet nicht.
- [ ] **EI-UX-AC-12 (Eingabe gesperrt)** Während einer Szene oder eines Schritts lösen Tipps auf Karte, Leiste, Band und Sheet in `FAKE_17` und `FAKE_KARTE` keinen Treffer aus; nur die Knöpfe der Textkarte wirken.
- [ ] **EI-UX-AC-13 (Antwortzeit)** Nach „Leinen los“ beginnt die erste Bewegung ≤ 100 ms später; nach „Ansehen“ in T2-1 beginnt das Sheet ≤ 33 ms später.
- [ ] **EI-UX-AC-14 (Selbstlauf nur in E2 und E3)** E1, E4 nach dem Ende der Bewegung, E5, T2-1, T2-2 und die Zielkarte stehen nach 10 min unverändert (Textkarte in zwei Screenshots gleich).
- [ ] **EI-UX-AC-15 (Bewegung reduzieren)** Mit „Bewegung reduzieren“ An zeigt der erste Screenshot nach dem Tipp schon den Endzustand von Abdeckung, Ring und Textkarte; die Antwortzeiten aus EI-UX-AC-13 gelten unverändert.
- [ ] **EI-UX-AC-16 (130 % auf 320)** Mit Schriftrollen × 1,3 auf `EO_KLEIN` steht in T2-2, E5 und jeder Zielkarte kein abgeschnittener Bedientext; die Knöpfe liegen unverändert bei 424–472 dp bzw. über der Sheet-Knopfzeile; überlanger Text scrollt in der Karte.
- [ ] **EI-UX-AC-17 (Neuladen)** Wird das Spiel in E3 geschlossen und neu gestartet, erscheint keine Szene; im Tab steht in Ruhe E5, danach die Zielkarte; in der App sofort die Zielkarte. (Entscheidung des Nutzers 2026-12-24, neuer Einstieg)
- [ ] **EI-UX-AC-18 (Ohne Speicher)** Mit `FAKE_SPIELSTAND` L10 steht nach „Verstanden“ das Gründungsblatt; „Spielstand importieren“ steht mit 40 % und dem Grund „In diesem Fenster wird nichts gesichert.“ und öffnet nichts. Nach der Gründung im Tab endet Teil 1 mit E4, danach steht „Hier nur zum Zuschauen“ ohne Segmente, Balken und Kaufknopf, und das Band „Speichern nicht möglich“ wird nie hervorgehoben.
- [ ] **EI-UX-AC-19 (Band mit Aktion)** Erscheint in E3 das Band „Speicher voll“, läuft die Szene weiter, die Kopfzeile rückt darunter, ein Tipp aufs Band öffnet nichts, und nach dem Ende von Teil 1 öffnet er das Menü Spielstand.
- [ ] **EI-UX-AC-20 (Farbe)** In Kopfzeile, Textkarte von E1 bis E5, Zielkarte, Zielzeile, Anleitung und Ladebildschirm kommt kein Pixel in Zinnober oder Messing vor (19 Visual/Audio).
- [ ] **EI-UX-AC-21 (Belege)** Screenshots `ei-laden.png`, `ei-anleitung.png`, `ei-anleitung-menue.png`, `ei-gruendung.png`, `ei-gruendung-klein.png`, `ei-eroeffnung-1.png` bis `ei-eroeffnung-5.png`, `ei-eroeffnung-klein.png`, `ei-ziel-1.png` bis `ei-ziel-3.png`, `ei-ziel-klein.png`, `ei-zielzeile.png`, `ei-ohne-speicher-ziel.png`, `ei-t2-1.png`, `ei-t2-2.png`, `ei-t2-2-se.png`, `ei-t2-2-klein.png`, `ei-klein-130.png`, `ei-meldung-l4.png` bis `ei-meldung-l7.png`, `ei-meldung-klein.png`, `ei-uhr-l8.png`, `ei-uhr-nein.png`, `ei-uhr-l9.png`, `ei-anleitung-menue-ohne-speicher.png` liegen in `production/qa/evidence/`, im Tab und in der App, auf dem iPhone von Hand bestätigt (19 AC-23).
- [ ] **EI-UX-AC-22 (Texte Teil 2)** Mit `FAKE_BRENNPUNKTE` zeigt T2-1 je Art wörtlich den Text aus der Tabelle „T2-1 je Art“: Engpass Rotterdam „Dein erster Brennpunkt. Eine Ecke auf der Karte heißt: hier stockt etwas. In Rotterdam ist ein Engpass.“; Frachtberg Hamburg, Linie Nord „Dein erster Brennpunkt. Hier stockt etwas. In Hamburg türmt sich Fracht für Linie Nord.“; Linie Süd hinkt, unterbesetzt, fast leer mit den Texten der Tabelle. Nur der Engpass-Text enthält „Ecke“. T2-2 zeigt „Vor dem Bestätigen steht die Prognose: so wirkt die Maßnahme voraussichtlich. Wähle selbst, oder schließe.“
- [ ] **EI-UX-AC-23 (Meldebildschirm)** Mit `FAKE_SPIELSTAND` L4, L5, L6 und L7, je im Tab und in der App, steht über dem Ladebildschirm ein Sheet ohne Griff mit dem Titel „Laden gescheitert“, der Grund-Zeile „Bitte aktualisieren.“, „Migration gescheitert.“, „Beide Spielstandplätze ungültig.“ bzw. „Spieldaten beschädigt.“ und dem Satz aus der Tabelle „Meldung und Uhr-Rückfrage je Grund“ wörtlich; bei L7 ergeben Grund-Zeile und Satz zusammen genau den Text aus Weltdaten AC-22. L4 bis L6 zeigen „Neue Welt“ links als Umriss und „Neu laden“ rechts; L7 nur „Neu laden“ in voller Breite. L6 zeigt den Eintrag „Rohexport ›“, die anderen „Exportieren ›“. L12 trägt Grund-Zeile und Satz aus derselben Tabelle, keinen Eintrag und nur „Neu laden“ in voller Breite. Auf `EO_REF` liegen Eintrag und Knöpfe bei 698–746 und 746–794 dp, auf `EO_KLEIN` bei 456–504 und 504–552 dp, also unter `daumen_oben` (555,7 / 385,3). Ziehen am Kopf und die Systemgeste schließen nichts.
- [ ] **EI-UX-AC-24 (Wege aus der Meldung)** In L4 öffnet „Exportieren ›“ das Export-Sheet als Ebene 2; „‹ Zurück“ führt zur Meldung, nie auf den leeren Ladebildschirm. In L6 öffnet „Rohexport ›“ das Export-Sheet im Zustand Rohexport. „Neue Welt“ öffnet das Gründungsblatt mit „Abbrechen“; „Abbrechen“ führt zur Meldung zurück, und beide Plätze bleiben bytegleich (18 AC-20). „Neu laden“ zeigt danach den Ladebildschirm und die Verteilung neu.
- [ ] **EI-UX-AC-25 (Uhr-Rückfrage)** Mit `FAKE_SPIELSTAND` L8 und der Geräteuhr auf dem 10. Dezember 2026, 14:32 steht ein Sheet ohne Griff mit „Stimmt das Datum?“, „Uhr unplausibel.“, der Datumszeile „10. Dezember 2026, 14:32“, dem Satz „Das zeigt die Uhr deines Geräts. Stimmt es, rechnet das Netz die ganze Zeit nach. Die Spielzeit kann danach nicht zurück.“ und den Knöpfen „Nein“ links, „Ja, stimmt“ rechts als Umriss mit Icon, ohne Zinnober; auf `EO_REF` bei 746–794 dp. „Ja, stimmt“ gibt Spielstand die Antwort Ja; „Nein“ gibt Nein, danach steht ohne Knöpfe „Geräteuhr prüfen“, „Uhr unplausibel.“ und „Stell die Uhr deines Geräts richtig und öffne Ocean Trade Dominion neu. Bis dahin rechnet das Netz nicht.“; kein Tipp löst danach etwas aus. Mit L9 steht „Geräteuhr prüfen“, „Ungültige Geräteuhr.“, der Satz aus der Tabelle und kein Knopf.
- [ ] **EI-UX-AC-26 (Uhr-Rückfrage mitten im Besuch)** Wechselt der Kern während E3 oder bei offenem Sheet nach Laden mit Uhr-Rückfrage, deckt der Ladebildschirm Karte und Stapel, die Rückfrage aus EI-UX-AC-25 steht darüber, und `teil1_fertig` und `teil2_fertig` sind unverändert (19 AC-20).
- [ ] **EI-UX-AC-27 (Band vor der Welt)** Im Tab (Chromium ohne `display-mode: standalone`) mit leerem Speicher steht das Band „Probe im Browser“ schon über dem Ladebildschirm (mit `FAKE_SPIELSTAND`-Verzug 2 s), über der Anleitung und über dem Gründungsblatt, auf `EO_REF` bei 47–79 dp; mit L4 und L8 auch über Meldebildschirm und Uhr-Rückfrage. Ein Tipp darauf öffnet in keinem dieser Bildschirme etwas, und das Bild bleibt pixelgleich. Nach der Gründung und dem Ende von Teil 1 öffnet derselbe Tipp das Menü Spielstand. In der App steht bei leerem Speicher vor der Gründung kein Band. Mit `FAKE_SPIELSTAND` L10 steht in App und Tab über dem Gründungsblatt das Band „Speichern nicht möglich“; ein Tipp darauf öffnet nichts, und das Bild bleibt pixelgleich; nach der Gründung und dem Ende von Teil 1 öffnet derselbe Tipp das Menü Spielstand ohne Speicher (`spielstand.md`, UR15). Scheitert das Schreiben der neuen Welt (19 AC-4), öffnet ein Tipp auf das Band „Speichern nicht möglich“ über dem Ladebildschirm nichts. Meldet `FAKE_SPIELSTAND` im Tab nach einem Export aus der Meldung L4 das Band „Exportiert, weiter in der App“, öffnet auch ein Tipp darauf nichts. Die Regel gilt für jedes Band, solange keine Welt angelegt oder geladen ist (Entscheidung des Nutzers 2026-12-10 (EI-UX-OQ-14)).
- [ ] **EI-UX-AC-28 (Anleitung, Menü ohne Speicher)** Im Tab mit `FAKE_SPIELSTAND` L10 öffnet Menü Spielstand → „In die App umziehen“ die Anleitung als Ebene 2 mit dem Satz „In diesem Fenster ist nichts gesichert. In der App beginnst du mit einer neuen Welt.“ statt des Export-Hinweises; „Exportiere zuerst deinen Stand“ kommt nicht vor. „Exportieren“ steht mit 40 % rechts in der Knopfzeile, direkt darüber der Grund „In diesem Fenster wird nichts gesichert.“ in voller Deckkraft (`EO_REF` 722–746 dp); ein Tipp auf „Exportieren“ öffnet nichts. „Schließen“ und „‹ Zurück“ führen ins Menü.
- [ ] **EI-UX-AC-29 (Ohne Speicher: Übergang)** Mit `FAKE_SPIELSTAND` L10 beginnt Teil 1 nach „Reederei gründen“, sobald der Kern Live ist und das Blatt abgeglitten ist, ohne dass `FAKE_SPIELSTAND` eine Platzbestätigung meldet; vor dem Abgleiten erscheint keine Szene.
- [ ] **EI-UX-AC-30 (Was ist neu)** Auf `EO_REF`, `EO_KLEIN` und `EO_KLEIN` mit Textgröße 200 % steht nach einem Update das Sheet „Was ist neu“ mit Version, Neuerungen, „Behoben“ und „Weiter“; „Weiter“ liegt ganz im Bild unter `daumen_oben`, kein Text ist abgeschnitten, und der letzte Punkt ist durch Scrollen erreichbar. Belege `was-ist-neu-393.png` (393 × 852), `was-ist-neu-320.png`, `was-ist-neu-320-200.png` in `production/qa/evidence/`.
- [ ] **EI-UX-AC-31 (Kopfzeile einzeilig)** Auf `EO_REF`, `EO_SE` und `EO_KLEIN`, mit und ohne Band, bei 100 %, 130 % und 200 % und mit Kasse 100 000 und 9 999 999, ist die Kopfzeile in E1 bis E4 genau eine Textzeile hoch, kein Zeichen ist abgeschnitten, und zwischen links und rechts liegen mindestens 12 dp. Entfällt ein Teil, dann nur in der Reihenfolge aus Layout Zones. (Entscheidung des Nutzers 2026-12-24, neuer Einstieg)
- [ ] **EI-UX-AC-32 (Kopfzeile, Werte)** In E3 läuft die Uhrzeit von `t_g` bis zur Ankunft, nie rückwärts; in E4 steht „Kasse 100 000 + 6 300“, nie „106 300“. Die Zeitzeile von 17 ist in E1 bis E4 nicht zu sehen.
- [ ] **EI-UX-AC-33 (Überspringen)** „Überspringen“ in E2 und E3 zeigt im nächsten Bild E4 mit Erlös; E1, E4 und E5 haben den Knopf nicht.
- [ ] **EI-UX-AC-34 (Reduzierte Bewegung)** Mit „Bewegung reduzieren“ An stehen E2 und E3 als Standbild mit „Weiter ›“ und warten auf den Tipp; E4 zeigt den Erlös im ersten Bild; es gibt keine Kamerafahrt.
- [ ] **EI-UX-AC-35 (Rückblick)** „Einstieg wiederholen“ zeigt E2 bis E4 mit „Rückblick“ in der Kopfzeile; in keinem Bild stehen Kasse oder „+“.
- [ ] **EI-UX-AC-36 (Texte der Ziele)** Jede Zeile der Tabelle „Texte der Ziele“ erscheint unter ihrer Bedingung wörtlich mit ihren Knöpfen; der Knopf „Investieren“ fehlt, solange die Kasse den nächsten Kauf nicht deckt. Z1 nennt eine Zeit nur, wenn die Lesesicht sie liefert; mit `t_abfahrt` 17 h 30 min voraus steht „noch über 17 Stunden“. Bei 6 Stunden und einem Schiff nennt der Erfüllt-Text den Bedarf 2 statt „doppelt so oft“.
- [ ] **EI-UX-AC-37 (Länge)** Kein Text einer Szene oder eines Ziels hat mehr als drei Sätze. Auf `EO_KLEIN` bei 100 % hat keiner mehr als 5 Zeilen und keiner scrollt.
- [ ] **EI-UX-AC-38 (Zielkarte, Lage)** Zielkarte und Zielzeile enden bei 730 / 587 / 488 dp. Ein Tipp auf die freie Karte darüber und auf jede Pille der Leiste wirkt wie ohne sie; ein Tipp auf ihre Fläche erreicht die Karte nicht. In der Nahsicht ist die Zielzeile nicht zu sehen, zurück in der Übersicht steht sie wieder da.
- [ ] **EI-UX-AC-39 (Kein vorgetäuschter Engpass)** In Z2 mit leerer Liste enthält der Bildschirm weder Raute noch Balken, und der Text nennt weder Ort noch Zeitpunkt.
- [ ] **EI-UX-AC-40 (Zustand ohne Farbe)** In Graustufen sind gefüllte und offene Segmente an Fläche gegen Umriss zu unterscheiden.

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
| EI-UX-OQ-9 | **Für Teil 1 gegenstandslos** seit 2026-12-24 (kein Ring in der Eröffnung). Bleibt für T2-1: Liegt jede Marke in der Übersicht über der Oberkante der Textkarte (555,5 / 412,5 / 313,5 dp bei drei Zeilen)? | Mit den Weltdaten messen; liegt eine darunter, ruft Einstieg „Welt“ mit `sheet_oben` = Oberkante der Textkarte. | `ux-designer`, Karte | vor dem Vertical Slice |
| EI-UX-OQ-10 | **Teilweise erledigt (2026-12-24):** Zielkarte, Zielzeile, Segmente, Fortschrittsbalken und Kopfzeile der Eröffnung stehen als L8 bis L12 in `interaction-patterns.md`. Offen: Neue Muster Textkarte, Hervorhebung, nummerierte Lesezeile, Vollbild-Zustand und Tupfen in `interaction-patterns.md` aufnehmen (PB-OQ-2). Dazu die Abweichungen von bestehenden Mustern (Review-Befund 11): der Link „Spielstand importieren“ ist als E1 geführt, E1 ist aber ein Eintrag mit Pfeil (Textform fehlt in der Bibliothek); Anleitung (Variante Start), Meldebildschirm und Uhr-Rückfrage sind Sheets ohne Griff, R1 kennt nur die Variante ohne Knopfzeile; K9 (Knopftext bricht um) steht in `brennpunkt.md`, nicht in der Musterbibliothek; der Grund als eigene Zeile über der Knopfzeile (Wireframe 2c) erweitert L3; „Ja, stimmt“ als unumkehrbare Antwort erweitert die Liste in E6; die Grund-Zeile von Meldebildschirm und Uhr-Rückfrage steht in Rolle Feld halbfett statt Nebentext (L1). | Nach Freigabe dieser Spec. | `ux-designer` | nach Freigabe |
| EI-UX-OQ-11 | Nach Freigabe: OQ-PJ-6 schließen; 19 OQ-9 als beantwortet markieren (Band beendet keinen Schritt); HB-OQ-7 schließen (4 dp); SP-OQ-1 nachprüfen (19 Regel 4 und AC-2 nennen schon „Sheet“). | – | `ux-designer`, Nutzer | nach Freigabe |
| EI-UX-OQ-12 | Gilt für die Android-Anleitung später `beforeinstallprompt` (19 OQ-2)? Diese Spec zeigt bis dahin den allgemeinen Text. | offen lassen bis zum Spike | `ux-designer` | Prüfpunkt A |
| EI-UX-OQ-13 | Ohne Speicher (L10) gibt es keine Platzbestätigung; 19 Regel 4 nennt für den Beginn von Teil 1 aber „bestätigt Spielstand beide Plätze“. Die Spec nimmt als Auslöser „Kern Live und Blatt abgeglitten“ (Entry & Exit, States, EI-UX-AC-29; 18 States „Gegründet ohne Platzbestätigung“). | In 19 Regel 4 oder Edge Case „IndexedDB fehlt“ nachziehen: „Ohne Speicher beginnt Teil 1, sobald der Kern Live ist und das Blatt abgeglitten ist.“ (Review-Befund 9) | `game-designer` | vor `/create-epics` |
| EI-UX-OQ-14 | ~~Die Entscheidung des Nutzers 2026-12-10 regelt das Band „Probe im Browser“ vor der Welt. Ohne Welt stehen aber auch andere Bänder: nach L10 „Speichern nicht möglich“ (Vorrang vor „Probe im Browser“) über dem Gründungsblatt, und nach einem Schreibfehler der neuen Welt dasselbe Band über dem Ladebildschirm (19 Regel 4; `spielstand.md` Zustand 5). Nach S öffnet ein Tipp darauf das Menü Spielstand, das dort keine Welt hat.~~ **Entschieden (Entscheidung des Nutzers 2026-12-10):** Solange keine Welt angelegt oder geladen ist, bewirkt ein Tipp auf irgendein Hinweisband nichts: „Probe im Browser“, „Speichern nicht möglich“ nach L10 und nach gescheitertem Schreiben der neuen Welt und jedes andere Band (UX-Review Lauf 2, Blocker 1 und Hinweis 2). **Erledigt:** Wireframe 1 (Text), States & Variants (Tab, Ohne Speicher, Schreiben scheitert, neue Zeile „Ohne Welt: jedes Band“), Interaction Map, EI-UX-AC-27 (bei leerem Speicher, L10, Schreibfehler, „Exportiert, weiter in der App“); Nachzug als Ergänzung in S (Regel 18; UI Requirements, Meldungen), 17 (Regel 21), `hauptbildschirm.md` (Layout Zones, Interaction Map, HB-2, HB-5) und `spielstand.md` (Entry, Interaction Map, SP-1). `spielstand.md` Zustand 5 enthält keine Gegenaussage und bleibt unverändert. | Dieselbe Regel anwenden: Tipp ohne Wirkung, solange keine Welt angelegt oder geladen ist; Nachzug in `spielstand.md` (Zustand 5) und S (Meldungen). | Nutzer, `ux-designer` | erledigt |
| EI-UX-OQ-15 | 19 regelt für die Uhr-Rückfrage nur „→ Laden nach … Antwort“ (States) und nicht, was nach „Nein“ zu sehen ist; auch nicht, worüber die Rückfrage mitten im Besuch steht. Die Spec zeigt nach „Nein“ den Hinweis ohne Knöpfe wie bei L9 (der Kern rechnet nicht und fragt beim nächsten Start erneut) und die Rückfrage stets über dem Ladebildschirm, der Karte und Stapel deckt (Spec-Entscheidungen). | In 19 States (Meldung) und UI Requirements nachziehen: nach „Nein“ Hinweis ohne Aktion bis zum neuen Öffnen; Rückfrage über dem Ladebildschirm auch mitten im Besuch. | `game-designer` | vor `/create-epics` |
| EI-UX-OQ-16 | 19 Interactions with Other Systems (Zeile Spielstand) nennt einen „Import-Auftrag aus der Meldung“; 19 Regel 2 nennt ihre Liste abschließend und gibt dem Meldebildschirm keinen Import, ebenso 19 UI Requirements. Diese Spec folgt Regel 2 (Wireframe 7, Tabelle „Meldung und Uhr-Rückfrage je Grund“). Folge für den Spieler: Nach L5 oder L6 fehlt ein direkter Weg, eine gesicherte `.lws` zurückzuholen; das Gründungsblatt über „Neue Welt“ hat keinen Import-Link, weil der Speicher nicht leer ist (18 Regel 2). Entweder streicht 19 den Satz in Interactions, oder „Importieren“ kommt in die Meldung, mindestens bei L6 (UX-Review Lauf 2, Hinweis 4). | „Importieren ›“ bei L6 in die Meldung aufnehmen, als Eintrag (E1) direkt über „Rohexport ›“; Nachzug in 19 Regel 2 und UI Requirements, der Satz in Interactions bleibt. Grund: Bei L6 sind beide Plätze ungültig, eine früher exportierte `.lws` ist der einzige Weg zurück zum Stand; ohne Eintrag müsste der Spieler erst eine Welt gründen und dann über das Menü importieren. Nicht bei L4 und L5: Der Stand bleibt unverändert und wird mit einem passenden Build wieder lesbar, ein Import würde ihn nach Bestätigung ersetzen. Nicht bei L7: Mit beschädigten Spieldaten startet das Spiel nicht, also lädt auch kein Import (Weltdaten, Edge Cases). Kosten bei L6: Inhalt 275 dp statt `sheet_min` 240, `sheet_oben` 535 / 392 / 293, Import-Eintrag 650–698 / 507–555 / 408–456, unter `daumen_oben` (555,7 / 451,3 / 385,3). Diese Spec ändert Wireframe 7 und Layout Zones erst nach der Entscheidung. | `game-designer` | vor `/create-epics` |
| EI-UX-OQ-17 | **Entschieden und erledigt (Entscheidung des Nutzers 2026-12-22): 6 dp, in 19 Visual/Audio nachgezogen.** Ursprünglich: 19 Visual/Audio nennt für die Abdeckung „weicher Rand 16 dp wie im Fokus“ und für den Ring 6 dp Abstand zum Rechteck. Läuft der Rand vom Rechteck nach außen, steht der Ring bei 6 bis 8 dp in etwa 31 bis 41 % Abdeckung und hat über Knochenweiß nur 1,80:1 bis 2,25:1, über Knochen-Zwei 2,43:1 bis 2,95:1, also unter 3:1 (UX-Review Lauf 2, Hinweis 6). Die Spec legt den weichen Rand deshalb ganz in den Abstand zwischen Rechteck und Ring (6 dp) und deckt vom Ring an mit vollen 82 % (Spec-Entscheidung; Layout Zones, Accessibility). | In 19 Visual/Audio nachziehen: „weicher Rand im Abstand zwischen Rechteck und Ring, ab dem Ring volle Deckkraft“; die 16 dp des Fokus (Brennpunkte und Maßnahmen) bleiben. Mockup Block 2 beim nächsten Stand anpassen. | `game-designer`, `art-director` | vor `/create-epics` |
| EI-UX-OQ-18 | **Entschieden und erledigt** (Entscheidung des Nutzers 2026-12-24, neuer Einstieg): In der Nahsicht ist die Zielzeile ausgeblendet; die Kartenfläche (`kf_unten`) bleibt unverändert. Layout Zones, States, EI-UX-AC-38; 19 Regel 16. HB-OQ-14 in `hauptbildschirm.md` ist ebenfalls erledigt. | – | `ux-designer`, 15, 17 | erledigt |
| EI-UX-OQ-19 | **Erledigt (2026-12-24):** 17 Regel 26 nennt die Szenen E1 bis E4; die Zeitzeile weicht dort der Kopfzeile der Eröffnung (Entwurf vom Nutzer freigegeben am 2026-12-24; HB-OQ-13 in `hauptbildschirm.md`). | – | 17 | erledigt |
| EI-UX-OQ-20 | Reichen 3,4 s für E2 und 9 s für E3 zum Lesen, auch bei 200 % Textgröße? | Im Playtest prüfen (19 AC-24). | `ux-designer` | Vertical Slice |
