# Accessibility Requirements

> **Status**: Committed · Approved (UX-Review 2026-12-09, Freigabe des Nutzers)
> **Author**: Nutzer + ux-designer
> **Last Updated**: 2026-12-24 (Belebte Karte: Lichtblitze, Reduzierte Bewegung, Kontrast Text, System 15, Testplan; Entscheidung des Nutzers 2026-12-24, neuer Einstieg); zuvor 2026-12-09 (Nachzug UR2 in 17 und Palette erledigt: 11,64:1 in der Art Bible belegt, 17 nennt 5,25:1 bis 11,64:1); zuvor 2026-12-09 (UX-Review: Einhand-Test korrigiert, Feld „Bewegung reduzieren“ (UR2), Speicherfehler der Geräte-Einstellung (UR4), Wortlaut-Nachzüge); zuvor 2026-12-08
> **Accessibility Tier Target**: Standard, Touch-Zuschnitt (Entscheidung BF1)
> **Platform(s)**: iOS (Safari, Home-Screen-App über den Godot-Web-Export), Hochformat, nur Touch. Android ist nicht geprüft.
> **External Standards Targeted**:
> - WCAG 2.1 Level AA mit Ausnahme SC 1.4.4 (siehe Known Intentional Limitations)
> - Game Accessibility Guidelines, Stufen Basic und Intermediate, soweit sie für Touch ohne Ton gelten
> - Xbox Accessibility Guidelines (XAG): No
> - PlayStation Accessibility (Sony Guidelines): No
> - Apple Accessibility Guidelines: Partial (Trefferflächen, Kontrast, reduzierte Bewegung; VoiceOver nicht im MVP)
> **Accessibility Consultant**: None engaged
> **Linked Documents**: `design/gdd/systems-index.md`, `design/gdd/entscheidungs-oberflaeche.md` (17), `design/art/art-bible.md` (Abschnitt 4), `design/ux/hauptbildschirm.md`, `design/ux/brennpunkt.md`, `design/ux/panels.md`, `design/ux/kontor.md`, `design/ux/investieren.md`, `design/ux/spielstand.md`, `design/ux/interaction-patterns.md`
> **Mockups**: `design/ux/mockups/barrierefreiheit-block1.png`, `barrierefreiheit-block2.png`, `barrierefreiheit-block3.png`
> **Mockup-Stand 2026-12-09**: Das Erratum ist behoben. `barrierefreiheit-block1.png` und `barrierefreiheit-block3.png` zeigen das Feld „Bewegung reduzieren“ (UR2) mit Segmenten von 44 dp und der Lesezeile „Gilt nur auf diesem Gerät.“ (`design/ux/kontor.md`, Darstellung-Sheet). Die Bilder bei 130 % bleiben unverändert, weil BF-OQ-5 offen ist.
> **Template**: Accessibility Requirements

> **Warum dieses Dokument.** Die UX-Specs tragen ihre Zugänglichkeit je Screen. Hier stehen die Zusagen für das ganze Projekt, die Matrix über alle Systeme, der Testplan und die Audits. Widerspricht ein Feature einer Zusage hier, ändert sich das Feature, nicht die Zusage, außer der Producer genehmigt eine Revision.
>
> **Wann aktualisieren:** nach jedem `/gate-check`, nach jedem Audit und wenn ein System in `systems-index.md` dazukommt.

---

## Accessibility Tier Definition

### Tier Definitions

| Tier | Kernzusage | Aufwand |
|------|-----------|---------|
| **Basic** | Kritischer Text lesbar. Kein Merkmal hängt an Farbe allein. Lautstärke je Kanal. Spielbar ohne Risiko durch Lichtblitze. | gering, vor allem Designregeln |
| **Standard** | Basic, dazu Neubelegung der Eingaben, Untertitel mit Sprecher, einstellbare Textgröße, mindestens ein Modus für Farbfehlsicht, keine Zeiteingabe ohne Verlängerung. | mittel |
| **Comprehensive** | Standard, dazu Screenreader für Menüs, Mono-Ton, Hilfsmodi, versetzbare HUD-Elemente, reduzierte Bewegung, sichtbare Hinweise für jeden wichtigen Ton. | hoch |
| **Exemplary** | Comprehensive, dazu volle Untertitel-Anpassung, Hochkontrast, Hilfen gegen kognitive Last, haptischer Ersatz für Töne, externes Audit. | sehr hoch |

### This Project's Commitment

**Target Tier**: Standard, Touch-Zuschnitt (Entscheidung des Nutzers 2026-12-08, BF1)

**Rationale**: Ocean Trade Dominion ist ein ruhiges Netz-Spiel für kurze Besuche am iPhone, einhändig, ohne Ton und ohne Sprache im MVP. Die Struktur nimmt die größten motorischen Hürden schon weg: kein Zeitdruck (Konzept, Design-Test „kein ablaufendes Zeitfenster“), keine Mehrfinger-Geste, kein Halten, nur Tippen und Ziehen mit einem Finger. Die Last liegt beim Sehen (kleine Karte, Zustände über Farbe und Form, Blendung im Freien) und beim Verstehen (Prognose, Nachweis, Abrechnung). Standard deckt das ab. Mehrere Standard-Punkte greifen auf diesem Gerät nicht und gelten als N/A: Neubelegung der Eingaben (nur Touch, keine Belegung), Untertitel (keine Sprache), Lautstärke je Kanal (kein Ton bis System 26, Alpha). Comprehensive scheitert im MVP am Screenreader: Ob AccessKit (Godot 4.5) im Web-Export trägt, ist nicht belegt (17 OQ-3). Basic würde reduzierte Bewegung und Einhand-Bedienung nur als Wunsch führen; beides ist in 17 und allen Specs schon zugesagt.

**Über der Stufe (in scope)**:
- **Reduzierte Bewegung** (eigentlich Comprehensive): Spielschalter in Kontor → „Darstellung“, Feld „Bewegung reduzieren“ mit System / An / Aus (BF3 B, UR2), weil ungeprüft ist, ob Safari `prefers-reduced-motion` im Web-Export meldet (Zeitraffer OQ-5).
- **Einhand-Bedienung**: alles Bedienbare unter `daumen_oben` (17, Für alle Oberflächen).
- **Graustufen-Tauglichkeit** statt Farbmodus: Jeder Zustand trägt Form oder Wort; das ersetzt einen eigenen Modus für Farbfehlsicht (Art Bible, Farbfehlsicht).

**Unter der Stufe (out of scope)**, alle auch in Known Intentional Limitations:
- **Einstellbare Textgröße** (Standard): Systemgröße oder Feld „Textgröße“ im Darstellung-Sheet, Stufen 100 bis 200 % (`textgroesse_stufen`; 17 Regel 25, ersetzt BF2 A am 2026-12-14). 130 % gilt nur noch als untere Prüfstufe (`hauptbildschirm.md` W2). Die Schriften auf der Karte (Hafennamen, Zahlen) bleiben fest (17 Regel 25, Entscheidung des Nutzers 2026-12-23).
- **Screenreader** (Comprehensive): nicht im MVP, bis Alpha (17 OQ-3).

---

## Visual Accessibility

Grundlage: Art Bible Abschnitt 4 (Kontraste per Skript nach WCAG, 2026-11-08) und `hauptbildschirm.md` Accessibility. Mockup: `barrierefreiheit-block1.png`.

| Feature | Target Tier | Scope | Status | Implementation Notes |
|---------|-------------|-------|--------|---------------------|
| Mindestschrift Bedien-Text | Standard | alle Sheets, Panels, Blätter, Leiste | Spezifiziert | Titel 17, Feld 15, Neben 13 dp, nie unter 12 dp (Hafenname). Schrift schrumpft nie (17). |
| Mindestschrift Karte | Standard | Hafennamen, Zahlen auf der Karte | Spezifiziert | 12 dp; bei Platzmangel wandert, bricht oder kürzt der Name, die Größe bleibt (Art Bible, Platzwahl). |
| Textgröße einstellbar | Standard | – | Spezifiziert (17 Regel 25, ersetzt BF2 A, 2026-12-14) | Systemgröße oder Feld „Textgröße“ im Darstellung-Sheet, Stufen 100 bis 200 % (`textgroesse_stufen`). Bisher: feste Größen, 130 % als Reserve (BF2 A, W2); die folgenden Angaben zu 130 % gelten nur noch als untere Prüfstufe. Das Mockup verfehlt das Kriterium noch (BF-OQ-5). Die Leiste hält 130 % nicht (Pille „3 Brennpunkte“). Die Schriften auf der Karte (Hafennamen, Zahlen) bleiben fest (17 Regel 25, Entscheidung des Nutzers 2026-12-23). |
| Kontrast Text | Standard | aller Text | Spezifiziert | mindestens 4,5:1. Palette: 5,25:1 bis 11,64:1 (Knochenweiß auf Petrol-Tief 11,64; Knochen-Zwei auf Petrol-Hoch 5,25; Art Bible, UI-Palette; 17 UI Requirements). Über der Belebung der Karte behält jeder Hafenname in jeder Phase mindestens 4,5:1 gegen seine Kontur (Karte Regeln 17 und 24, AC-51, AC-62). |
| Kontrast Bedienelemente | Standard | Umrisse, Marken (WCAG 1.4.11) | Spezifiziert | mindestens 3:1. Zinnober-Marke 3,56:1 auf Petrol-Grund; auf Petrol-Hoch (Land) nur 2,54:1, dort ist die Kante in Knochenweiß Pflicht (Art Bible, Grenzwerte; `brennpunkt.md`). Küstenlinie 3,14:1 trägt keine Bedienung. |
| Farbfehlsicht | Standard | alle farbcodierten Zustände | Spezifiziert, ohne eigenen Modus | Form und Strichart tragen jede Unterscheidung (Audit unten). Simulation Machado 1,0 im Mockup; Test mit Betroffenen offen. |
| Farbe nie allein | Basic | ganze UI und Karte | Spezifiziert | siehe Audit-Tabelle. |
| UI-Skalierung, Browser-Zoom | Standard | – | N/A, Lücke | Ein Gerätetyp, Layout in dp an Safe Area, geprüft auf 390 × 844, 375 × 667, 320 × 568. Browser-Zoom und Doppeltipp-Zoom sind gesperrt (Karte); das verfehlt WCAG 1.4.4 und steht in Known Intentional Limitations. |
| Hochkontrast | Comprehensive | – | Nicht geplant | Palette liegt schon bei mindestens 5,25:1 für Text. |
| Helligkeit, Gamma | Basic | – | N/A | Gerät regelt die Helligkeit; Blendung im Freien braucht einen Gerätetest (Art Bible). |
| Lichtblitze | Basic | alle Übergänge | Spezifiziert | Kein Blitz, kein Puls, kein Glow (17 Game Feel, Liniennetz). Keine Fläche wechselt mehr als 3-mal je Sekunde. Das Leuchtfeuer der Karte dreht sich einmal in 9 s mit weichem Rand und blinkt nie (Entscheidung des Nutzers 2026-12-24, neuer Einstieg). Kein Warnbildschirm nötig. |
| Reduzierte Bewegung | Comprehensive (hier zugesagt) | alle Übergänge, Heckwelle, Kielwasser, Belebung der Karte, Zeitraffer-Lauf, Eröffnungsfahrt | Spezifiziert | Feld „Bewegung reduzieren“ in Kontor → „Darstellung“: System (Vorgabe) / An / Aus (BF3 B, UR2). Kann der Geräte-Speicher die Wahl nicht schreiben, wirkt sie trotzdem sofort und gilt bis zum Neuladen; die Lesezeile lautet dann „Gilt nur bis zum Neuladen.“ (UR4). „An“: jeder Übergang springt ins Schlussbild, Heckwelle und Kielwasser aus, kein Zeitraffer-Lauf (Zeitraffer Regel 9), keine Kamerafahrt und keine geraffte Eröffnungsfahrt (Karte Regel 21). Die Belebung der Karte steht still; Möwen, Lichtkegel, Laufstriche und Hafenring entfallen, eigene Rümpfe stehen gerade (Karte Regeln 17 und 23). Damit ist das Feld zugleich der Schalter zum Anhalten dauerhafter Bewegung (WCAG 2.2.2) (Entscheidung des Nutzers 2026-12-24, neuer Einstieg). Zeitziele für die erste Antwort gelten unverändert. |
| Untertitel | Basic, Standard, Comprehensive | – | N/A | Keine Sprache im Spiel. |

### Color-as-Only-Indicator Audit

| Location | Color Signal | What It Communicates | Non-Color Backup | Status |
|----------|-------------|---------------------|-----------------|--------|
| Karte, Engpass | Zinnober | Eingriff nötig | Raute mit Knochenweiß-Kante, mindestens 16 dp | Gelöst (Karte) |
| Karte, Routen | Hausfarbe gegen Fremd 1 bis 3 | eigene gegen fremde Linie | eigene Route mit Taktringen und Stundenmarken; fremde Linie 2 dp ohne Ringe | Gelöst (Karte AC-28) |
| Prognose | Messing | vorausgerechnet, nicht gefahren | gestrichelt, eigene Bahn 3 dp Abstand | Gelöst (Prognose, Brennpunkte) |
| Nachweis | Knochenweiß | festgehalten | durchgezogen mit V-Kerbe | Gelöst (Nachweis) |
| Hausfarbe Blattgrün gegen Messing | Grün, Gelb | eigene Route gegen Prognose | Strichart und eigene Bahn; Helligkeit 1,05:1, also nur Form | Gelöst (Brennpunkte) |
| Leiste, Brennpunkte | Füllung | N > 0 gegen N = 0 | gefüllt gegen Umriss, Zahl im Text | Gelöst (HB) |
| Auswahl in Listen | Knochenweiß-Füllung | gewählt | Umriss beziehungsweise Text „gewählt“ (17 Visual) | Gelöst (17) |
| Gesperrte Knöpfe | 40 % Deckkraft | nicht bedienbar | Text nennt den Grund („Netz holt auf“, Ablehnungstext) | Gelöst (17 Regel 12) |
| Hinweisband | Petrol-Hoch | Spielstand-Hinweis | Icon und Wort | Gelöst (HB) |
| Vergleich „älter“ | – | älterer Stand | Wort „älter“ | Gelöst (Spielstand-Spec) |
| Hausfarbe der Reederei | 7 Farben (Identität) | Besitz | eigene Route mit Taktringen und Stundenmarken, fremde Linie 2 dp ohne Ringe; Name im Panel | Offen: jede der 7 Hausfarben gegen die Töne Fremd 1 bis 3 in Farbfehlsicht prüfen (BF-OQ-3) |

---

## Motor Accessibility

| Feature | Target Tier | Scope | Status | Implementation Notes |
|---------|-------------|-------|--------|---------------------|
| Neubelegung der Eingaben | Standard | – | N/A | Nur Touch, keine Belegung. Externe Tastatur im Web: Escape schließt, Leertaste beendet den Lauf (Zeitraffer); keine Pflicht. |
| Wechsel der Eingabeart | Standard | – | N/A | eine Eingabeart. |
| Einhand-Bedienung | Standard (hier zugesagt) | alle Bedienelemente | Spezifiziert | Alles Bedienbare unter `daumen_oben` (REF 555,7; SE 451,3; 320 × 568 385,3). Darüber nur Lesezeilen, Griff, „‹ Zurück“, Hinweisband (17 Regel 1). |
| Trefferflächen | Standard | alle Ziele | Spezifiziert | mindestens 44 × 44 dp; Einträge und Knöpfe mindestens 48 dp; Feldhöhe je UX-Spec (`zeile_h` 60 oder 80 dp; im Linien-Panel Takt 96 und Schiffszahl 116 dp, 17 Regel 16); Band 32 dp mit Trefferfläche 44. |
| Halten statt Drücken | Standard | – | Erfüllt | Kein Halten. Langdruck nur im Textfeld „Text einfügen“ (System). |
| Schnelle Eingaben | Standard | – | Erfüllt | keine Folge schneller Tipps. |
| Zeitfenster | Standard | – | Erfüllt | Keine Eingabe mit Frist. Nichts verfällt, weil der Spieler fehlt (Konzept, Design-Test). Ein Stichtag zieht nur die Abrechnung. |
| Mehrfinger-Gesten | Standard | Karte | Erfüllt | Kein Pinch: „Nah“/„Welt“ in der Leiste wechselt den Maßstab, ein Finger verschiebt (Karte Regel 5, 14). Ein zweiter Finger wird ignoriert. |
| Ziehen | Standard | Griff der Sheets | Erfüllt mit Alternative | Jedes Sheet schließt auch per Tipp auf die Karte, „‹ Zurück“ oder Systemgeste. Kein Inhalt verlangt Ziehen. |
| Präzision | Standard | Kartentreffer | Spezifiziert | Trefferradius `r_hafen` und `r_linie` 22 dp (44-dp-Ziel); liegen zwei Häfen im Radius, gewinnt der nähere (Karte). Tipp: unter 12 dp Weg und 500 ms. |
| Unumkehrbares | Standard | Kauf, Ersetzen, Neue Welt | Spezifiziert | mindestens zwei Tipps, Bestätigungsstreifen mit „Abbrechen“ links (17 Regel 7). |
| Zielhilfe, Bewegungshilfen, Plattform-Hilfen | Standard | – | N/A | keine Zielsteuerung, keine Figur. |
| HUD versetzen | Comprehensive | – | Nicht geplant | Leiste fest unten für den Daumen. |

---

## Cognitive Accessibility

Mockup: `barrierefreiheit-block2.png`. Das Spiel kennt keine Frist und keinen Verlust durch Abwesenheit; die kognitive Last liegt im Lesen von Prognose, Nachweis und Abrechnung.

| Feature | Target Tier | Scope | Status | Implementation Notes |
|---------|-------------|-------|--------|---------------------|
| Schwierigkeit | Standard | – | N/A im MVP | Kein Kampf, keine Reaktionszeit. Die Schwierigkeit liegt in Netzentscheidungen; keine Stellschraube für den Spieler. Fortschritt (21, Alpha) kann das ändern. |
| Pause | Basic | Simulation | N/A, bewusst | Die Welt läuft weiter, auch bei geschlossener App (Konzept). Nichts verlangt Anwesenheit: kein Verfall, kein Zeitfenster, Stau bremst auf ein stabiles Niveau. Pause wäre ohne Nutzen. |
| Einstieg wiederholen | Standard | Einstieg (19) | Spezifiziert | Kontor → „Einstieg wiederholen“ startet Teil 1 erneut (Einstieg Regel 13). Jeder Schritt hat „Überspringen“. |
| Aktuelles Ziel | Standard | Brennpunkte (9) | Spezifiziert | Pille „N Brennpunkte“ in der Leiste, ein Tipp zur Liste; jeder Eintrag nennt Ort, Art und Grund als Text. |
| Zustand als Wort | Standard | Prognose, Nachweis, Brennpunkte, Spielstand | Spezifiziert | Jede Prognose nennt Richtung, Größe und Zeit („Plus · groß · lohnt ab morgen“); Nachweis, Gesperrt, „Netz holt auf“, „Nicht gesichert“ stehen als Wort. Muster und Farbe kommen nur dazu. |
| Lesezeit | Standard | alle Hinweise | Erfüllt | Nichts mit Inhalt verschwindet von selbst. Bänder bleiben bis zur Lösung; Rückkehr und Folge warten auf „Weiter“; „Hier klemmt nichts mehr“ bleibt im offenen Sheet. |
| Begrenzte Auswahl | Standard | jede Oberfläche | Spezifiziert | Höchstens 3 Maßnahmen je Screen (17 Regel 3), höchstens 2 Ebenen im Stapel (17 Regel 5), höchstens 3 Brennpunkte (`brennpunkt_max`). |
| Unumkehrbares erklärt | Standard | Kauf, Ersetzen, Neue Welt | Spezifiziert | Der Bestätigungsstreifen nennt die Folge im Satz („Danach lädt das Spiel neu.“); vor dem Ersetzen steht „Diese Welt zuerst exportieren“. |
| Rückkehr nach Abwesenheit | Standard | Zeitraffer, Rückkehr, Logbuch (16) | Spezifiziert | Rückkehr-Liste mit Zeitraum und Kasse im Kopf; Logbuch hält 7 Tage. Mit reduzierter Bewegung kein Lauf, sofort die Liste. |
| Kognitive Last je System | Comprehensive | alle Systeme | Dokumentiert | siehe Per-Feature Accessibility Matrix; Prüfauslöser bei mehr als 4 gleichzeitig verfolgten Dingen. |
| Navigationshilfen | Standard | Karte | Spezifiziert | „Nah“/„Welt“ wechselt den Maßstab; Brennpunkt-Sheet rückt den Ort frei (Fokus). Kein Wegpunkt nötig. |

---

## Auditory Accessibility

Im MVP spielt das Spiel keine Töne und nutzt keine Haptik (17, Visual/Audio; Entscheidung des Nutzers 2026-11-17). Audio (26) kommt zur Alpha.

| Feature | Target Tier | Scope | Status | Implementation Notes |
|---------|-------------|-------|--------|---------------------|
| Untertitel | Basic | – | N/A | keine Sprache. |
| Untertitel für Geräusche | Comprehensive | – | N/A im MVP | Keine Information hängt an Ton. Regel für Audio (26): Jeder Ton begleitet einen sichtbaren Zustand, der allein reicht. |
| Mono | Comprehensive | – | N/A im MVP | Ab Alpha mit System 26 prüfen. |
| Lautstärke je Kanal | Basic | – | N/A im MVP | Ab Alpha: Musik, Geräusche, UI getrennt, Vorgabe aus; Ort Kontor → „Darstellung“ oder eigener Eintrag (BF-OQ-4). |
| Richtungston | Comprehensive | – | N/A | keine räumlichen Töne. |
| Hohe Frequenzen | Standard | – | N/A im MVP | Ab Alpha mit System 26. |

### Gameplay-Critical SFX Audit

| Sound Effect | What It Communicates | Visual Backup | Caption Required | Status |
|-------------|---------------------|--------------|-----------------|--------|
| keiner im MVP | – | – | – | 17, Einstieg und Engpass melden Signale (Sheet geöffnet, Kommando, Schritt gezeigt), die Audio (26) später aufgreifen kann; jedes hat schon einen sichtbaren Zustand. |

---

## Platform Accessibility API Integration

| Platform | API / Standard | Features Planned | Status | Notes |
|----------|---------------|-----------------|--------|-------|
| iOS Safari, Home-Screen-App | VoiceOver über AccessKit (Godot 4.5+) im Web-Export | Vorleser für Sheets, Listen, Rückkehr, Nachweis | Nicht im MVP | Ob AccessKit im Web-Export trägt, ist nicht belegt (17 OQ-3, HB-OQ-9). Nachweis und Zeitraffer beschreiben die Vorlese-Reihenfolge schon; sie gilt als Vorgabe für später, nicht als MVP-Pflicht. |
| iOS Safari | `prefers-reduced-motion` | reduzierte Bewegung, Wert „System“ | Zu prüfen | Ob der Web-Export den Wert liest, ist offen (Zeitraffer OQ-5). Der Spielschalter „An“/„Aus“ wirkt unabhängig davon (BF3 B). |
| iOS Safari | Dynamic Type (Textgröße) | keine | Nicht lesbar | NOT SOURCEABLE in `docs/engine-reference/godot/` (HB-OQ-4); daher feste Größen (BF2 A). |
| Android | TalkBack | – | N/A | Android im MVP nicht geprüft. |
| Web mit Tastatur | – | Escape schließt, Leertaste beendet den Lauf | Spezifiziert (Zeitraffer) | Keine Pflicht; kein volles Tastatur-Bedienkonzept. |
| Xbox, PlayStation, Steam | – | – | N/A | keine Zielplattform. |

---

## Per-Feature Accessibility Matrix

Die 20 MVP-Systeme aus `systems-index.md`. „Addressed“ heißt: Die Belange sind im GDD oder in einer UX-Spec geregelt. Systeme ohne eigene Oberfläche zeigen sich über 15 und 17.

| System | Visual Concerns | Motor Concerns | Cognitive Concerns | Auditory Concerns | Addressed | Notes |
|--------|----------------|---------------|-------------------|------------------|-----------|-------|
| 1 Simulationskern | – | – | „Netz holt auf“ verständlich machen | – | Ja | Zustand als Wort (17 Regel 12). |
| 2 Weltdaten | Hafennamen 12 dp | – | – | – | Ja | Umbruch nach Art Bible, Platzwahl. |
| 3 Liniennetz und Takt | Route gegen fremde Linie | Hafenwahl auf der Karte | Takt als Zahl und Folge | – | Ja | Investieren-Spec: Takt als eigener Schritt. |
| 4 Fracht und Nachfrage | Frachtpunkte klein, höchstens 5 plus Zahl | – | Menge als Punktzahl | – | Ja | Zahl ergänzt die Punkte. |
| 5 Schiffe und Reisen | Rümpfe klein, Bewegung | kein Zielen auf fahrende Rümpfe | – | – | Ja | Ein Tipp auf einen Rumpf trifft seine Linie; das Schiff erreicht man über Listen im Panel (17). |
| 6 Engpass und Grundsätze | Zinnober-Raute | – | Grundsatz als Regel lesen | – | Ja | Form plus Kante; Grundsatz als Satz. |
| 7 Wirtschaft und Abrechnung | Verlauf als Balken | – | 4 Werte im Kopf: Kasse, Stichtag, Schuld, Ergebnis | – | Ja | Zahlen als Text; kontor.md. |
| 8 Spielstand | Band | – | „Nicht gesichert“, Export, Import | – | Ja | spielstand.md; Rettungs-Eintrag vor Unumkehrbarem. |
| 9 Brennpunkte und Maßnahmen | Prognose-Muster | Felder unter `daumen_oben` | bis 3 Maßnahmen mit Prognose vergleichen | – | Ja | Grenze 3 (17 Regel 3); brennpunkt.md. |
| 10 Prognose | Messing gestrichelt | – | Stufe, Richtung, Zeit | – | Ja | Wort trägt die Bedeutung (Prognose, Barrierefreiheit). |
| 11 Nachweis | Kerbe, durchgezogen | – | Vergleich Prognose gegen Ergebnis | – | Ja | Zustand als Wort (Nachweis). |
| 12 Investitionen und Netzstile | – | Kaufstreifen | Kosten gegen Kasse abwägen | – | Ja | investieren.md. |
| 13 KI-Reederei | fremde Hausfarben | – | Mitbewerber erkennen | – | Teilweise | BF-OQ-3: Hausfarben gegen Fremd-Töne in Farbfehlsicht. |
| 14 Ereignisse | – | – | Ursache verstehen | – | Ja | Logbuch-Zeile als Satz. |
| 15 Karte und Netzdarstellung | dünne Linien, Blendung, Antialiasing, dauerhafte Bewegung der Belebung | Trefferradius 22 dp, kein Pinch | Dichte der Zeichen, Ablenkung durch Belebung | – | Teilweise | Belebung liegt unter allen Zeichen, steht beim Abwägen still und lässt sich abschalten (Karte Regel 17). Gerätetest im Freien und Ringstärke offen (Karte OQ). Keine Textalternative im MVP. |
| 16 Zeitraffer, Rückkehr, Logbuch | Lauf mit Bewegung | Tipp beendet | viel Neues nach Abwesenheit | – | Ja | Reduzierte Bewegung: kein Lauf. |
| 17 Entscheidungs-Oberfläche | Schrift, Kontrast | Einhand, 44 dp | 2 Ebenen, 3 Maßnahmen | – | Ja | Grundlage dieses Dokuments. |
| 18 Reederei-Identität | 7 Hausfarben | Textfeld Name | – | – | Ja | Tastatur nur beim Namen und bei „Text einfügen“. |
| 19 Einstieg | Ring als Hervorhebung | – | neue Begriffe | – | Ja | Text nennt das Element; wiederholbar. |
| 20 Test-Messung | – | – | Teilen-Weg | – | Ja | nur bei `messung_aktiv`. |

---

## Accessibility Test Plan

Mockup: `barrierefreiheit-block3.png`. UI-Prüfungen mit Playwright im Web-Build auf den Fixtures `EO_REF` 390 × 844, `EO_SE` 375 × 667, `EO_KLEIN` 320 × 568; Belege nach `production/qa/evidence/`.

| Feature | Test Method | Test Cases | Pass Criteria | Responsible | Status |
|---------|------------|------------|--------------|-------------|--------|
| Kontrast | Skript auf die Palette und auf Screenshots | alle Text- und Hintergrund-Paare, Druckzustände, Band | Text ≥ 4,5:1, Bedienkanten und Marken ≥ 3:1 | ux-designer | Palette geprüft (Art Bible 2026-11-08, HB 2026-12-06); Screenshots offen |
| Farbe nie allein | Graustufen- und Machado-Filter auf Screenshots | Hauptbildschirm, Brennpunkt-Sheet, Nachweis, Spielstand-Vergleich | jeder Eintrag der Audit-Tabelle bleibt unterscheidbar | ux-designer | Mockups bestanden; Build offen |
| Farbfehlsicht mit Betroffenen | Nutzertest | Karte mit Engpass, Prognose, Nachweis, fremder Linie | keine Rückfrage zur Bedeutung einer Farbe | producer | Not Started |
| Trefferflächen | Playwright: Bounding Box jedes bedienbaren Knotens | alle Sheets auf drei Fixtures | jede Fläche ≥ 44 × 44 dp | qa-tester | Not Started |
| Einhand | Playwright: Oberkante jedes bedienbaren Knotens | alle Sheets auf drei Fixtures | Oberkante ≥ `daumen_oben`, außer Griff, „‹ Zurück“, Band (17 Regel 1); die Reiter liegen seit Entscheidung R unter `daumen_oben` | qa-tester | Not Started |
| Reserve 130 % (BF2 A) | Build mit Schriftrollen × 1,3 | Kontor, Brennpunkt-Sheet, Panels (`design/ux/panels.md`), Sheets mit Feldern, Investieren, Spielstand auf 320 × 568 | kein abgeschnittener Bedientext, nichts überlappt; Leiste ausgenommen | ux-designer | Mockup verfehlt das Kriterium (Titel gekürzt statt umgebrochen, „Bestätigen“ statt „Maßnahme bestätigen“), siehe BF-OQ-5 |
| Reduzierte Bewegung | „Bewegung reduzieren“ auf „An“; Bildaufnahme alle 100 ms | jeder Übergang, Heckwelle, Kielwasser, Belebung, Eröffnungsfahrt, Rückkehr nach 14 h | kein Zwischenbild, stehende Belebung (Karte AC-50), kein Zeitraffer-Lauf (Zeitraffer AC-15) | qa-tester | Not Started |
| Systemwert reduzierte Bewegung | iPhone mit „Bewegung reduzieren“ in den Bedienungshilfen, Feld „Bewegung reduzieren“ auf „System“ | Safari-Tab und Home-Screen-App | Spiel verhält sich wie „An“; sonst BF-OQ-1 | godot-specialist | Not Started |
| Kein Zeitdruck | Durchsicht der GDDs und Specs | alle Hinweise, Bänder, Folgen | kein Element mit Inhalt verschwindet von selbst; keine Eingabe mit Frist | ux-designer | Durchsicht 2026-12-08 bestanden |
| Lichtblitze | Bildaufnahme | Nachweis, Zeitraffer-Lauf, Übergänge, Leuchtfeuer | keine Fläche wechselt öfter als 3-mal je Sekunde stark die Helligkeit | qa-tester | Not Started |
| Blendung im Freien | Gerätetest am Referenzgerät | Karte mit Linien, Hafennamen, Raute | Linien und Namen bei voller Helligkeit im Tageslicht lesbar | producer | Not Started |
| Tastatur im Namensfeld | manuell auf dem Gerät | Gründungsblatt, „Text einfügen“ | Feld und Knopf über der Tastatur (Identität AC-17, spielstand.md SP-6) | qa-tester | Not Started |

---

## Known Intentional Limitations

| Feature | Tier Required | Why Not Included | Risk / Impact | Mitigation |
|---------|--------------|-----------------|--------------|------------|
| Einstellbare Textgröße | Standard | Web-Export liest die iOS-Textgröße nicht (HB-OQ-4); ein eigener Schalter kostet Testaufwand auf 320 dp (BF2 A) | Spieler mit Sehschwäche lesen 13 dp Nebentext schwer | Überholt durch 17 Regel 25 (Entscheidung des Nutzers 2026-12-14): Feld „Textgröße“ bis 200 %, wenn die Systemgröße nicht lesbar ist |
| Browser-Zoom gesperrt | WCAG 1.4.4 (AA) | Pinch und Doppeltipp würden die Karte stören (Karte, Edge Cases) | Lupe des Systems bleibt der einzige Weg zu größerem Text | iOS-Zoom der Bedienungshilfen bleibt nutzbar; prüfen, ob er im Web-Export wirkt (BF-OQ-2) |
| Screenreader (VoiceOver) | Comprehensive | AccessKit im Web-Export nicht belegt (17 OQ-3) | Blinde Spieler können nicht spielen | Bis Alpha klären; Vorlese-Reihenfolgen in Nachweis und Zeitraffer stehen bereit |
| Textalternative der Karte | Comprehensive | Entscheidung des Nutzers (Karte, Zugänglichkeit) | Karte ohne Vorleser nicht erfassbar | Listen in Panels tragen alle Werte als Text |
| Eigener Farbmodus | Standard | Form und Strichart tragen jede Unterscheidung | Hausfarben ähnlich zu Fremd-Tönen | Audit-Tabelle; BF-OQ-3 |
| Pause | Basic | Welt läuft weiter; nichts verlangt Anwesenheit | gering | Design-Test des Konzepts |
| Lautstärke, Untertitel, Mono | Basic bis Comprehensive | kein Ton im MVP | – | mit Audio (26, Alpha) nachziehen |
| Android | – | im MVP nicht geprüft | unbekannt | Gerätetest vor Alpha |

---

## Audit History

| Date | Auditor | Type | Scope | Findings Summary | Status |
|------|---------|------|-------|-----------------|--------|
| 2026-11-08 | art-director (Skript) | Kontrast und Farbfehlsicht | Palette, Mockup Karte | alle Text-Paare ≥ 5,25:1; Blattgrün gegen Messing 1,05:1 nur über Form abgesichert | Abgeschlossen (Art Bible 4) |
| 2026-12-06 | ux-designer (Skript) | Kontrast | Hauptbildschirm, Band | Druckzustand des Bands 3,35:1 zu wenig, korrigiert auf 10,51:1 | Abgeschlossen (HB) |
| 2026-12-08 | ux-designer | Simulation Machado 1,0, Graustufen | Hauptbildschirm | Raute, Pille, Band unterscheidbar | Abgeschlossen (Block 1) |
| 2026-12-09 | UX-Review (ux-review) | Dokument-Review | ganzes Dokument | Einhand-Test korrigiert, UR2, UR4, Wortlaut-Nachzüge | Abgeschlossen |
| – | extern | – | – | kein externes Audit geplant | – |

---

## External Resources

| Resource | URL | Relevance |
|----------|-----|-----------|
| WCAG 2.1 | https://www.w3.org/TR/WCAG21/ | Kontrast, Zielgrößen, Zoom (1.4.4), Bewegung (2.3.3) |
| Game Accessibility Guidelines | https://gameaccessibilityguidelines.com | Checkliste nach Aufwand |
| Apple Human Interface Guidelines, Accessibility | https://developer.apple.com/design/human-interface-guidelines/accessibility | Zielgröße 44 pt, reduzierte Bewegung, VoiceOver |
| Coblis | https://www.color-blindness.com/coblis-color-blindness-simulator/ | Simulation auf Screenshots |
| Godot-Referenz im Repo | `docs/engine-reference/godot/` | AccessKit (4.5), Stand des Web-Exports |

---

## Open Questions

| Question | Owner | Deadline | Resolution |
|----------|-------|----------|-----------|
| BF-OQ-1: Liest der Web-Export `prefers-reduced-motion` auf iPhone (Zeitraffer OQ-5)? Davon hängt nur der Wert „System“ ab. | godot-specialist | vor dem ersten UI-Spike | offen |
| BF-OQ-2: Wirkt der Zoom der iOS-Bedienungshilfen im Web-Export, wenn Browser-Zoom gesperrt ist? | technical-director | vor dem ersten UI-Spike | offen |
| BF-OQ-3: Jede der 7 Hausfarben gegen Fremd 1 bis 3 in Farbfehlsicht prüfen. | art-director | vor der KI-Reederei-Umsetzung | offen |
| BF-OQ-4: Ort der Lautstärke-Regler ab Alpha (Kontor → „Darstellung“ oder eigener Eintrag). | ux-designer, audio-director | mit Audio (26) | offen |
| BF-OQ-5: Reicht die 130-%-Reserve auf 320 × 568 (Block 3 verfehlt das Kriterium, UX-Review 2026-12-09)? Schalter „Größere Schrift“ vor Alpha neu entscheiden. | ux-designer | vor Alpha | offen |
| BF-OQ-6: Nachzüge in GDDs und Specs (unten). Dieses Dokument ändert keine GDD. | Nutzer, game-designer | vor `/create-epics` | erledigt: „Darstellung“ steht in 17 (Regel 8, Sheet-Tabelle, Regel 24, Visual/Audio), in `kontor.md` und in Einstieg (feste Größen, 130 %); Commits 483871d9, 56f4fc91, 3ea98078; Nachzug aus UR2 und Palette erledigt (unten; Commit 9627655b und Nachzug 2026-12-09) |
| Player Journey fehlt (`design/player-journey.md`); nach Vorlage `.claude/docs/templates/player-journey.md` anlegen. | ux-designer | vor `/gate-check` Pre-Production | offen; UX-Review 2026-12-09 lief ohne Player Journey |

**Nachzüge (BF-OQ-6):**
- **Erledigt, 17 Regel 8 und `design/ux/kontor.md`:** neunter Kontor-Eintrag „Darstellung“ vor „Einstieg wiederholen“ mit Sheet (Ebene 2) und Segment-Schalter System / An / Aus (BF3 B; 483871d9, 56f4fc91).
- **Erledigt, 17 Visual/Audio:** reduzierte Bewegung nennt den Spielschalter (483871d9).
- **Erledigt, Einstieg (Barrierefreiheit):** feste Mindestgrößen, 130 % als Reserve (BF2 A; 483871d9).
- **Erledigt, `design/ux/hauptbildschirm.md` HB-OQ-2:** mit diesem Dokument erledigt.
- **Erledigt, aus UR2:** 17 Regel 8, Sheet-Tabelle, Regel 24, Visual/Audio und AC-46 nennen das Feld „Bewegung reduzieren“ und die Lesezeile „Gilt nur bis zum Neuladen.“ für den Speicherfehler (UR4) (Commit 9627655b).
- **Erledigt, Palette (2026-12-09):** Knochenweiß `#ECE4D4` auf Petrol-Tief `#082C38` ergibt nach WCAG 11,64:1 (nachgerechnet 2026-12-09) und steht jetzt in der Art Bible (Abschnitt 4, UI-Palette, Leiste). 17 nennt in UI Requirements und Visual/Audio wie dieses Dokument 5,25:1 bis 11,64:1.
