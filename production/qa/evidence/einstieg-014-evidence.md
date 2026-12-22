# Führung im Spiel: Teil 1, Teil 2, Wiederholen (einstieg/012 bis 021)

Datum: 2026-12-22. Web-Export „Spieler“ mit dem `src`-Stand von `24aa02e7` (ohne `f69564e3`), Chrome headless mit Software-Zeichnung,
Faktor 3, frischer Browserkontext je Lauf, Touch-Ereignisse. Größen: 390 × 844 (Safe Area 47/34), 375 × 667 und 320 × 568 (20/0).
App-Modus, Safe Area, Verstecken und Uhr sind nachgestellt. Fortschritt geprüft am Abschnitt `einstieg` des gespeicherten Platzes.

## Ergebnis

| Fall | 390 × 844 | 375 × 667 | 320 × 568 |
| ---- | ---- | ---- | ---- |
| Teil 1 im Tab (6 Schritte) und in der App (5 Schritte), Schritt 4 mit Heimathafen | bestanden | bestanden | bestanden |
| Neuladen in Schritt 3: `teil1_fertig` 0, es beginnt wieder Schritt 1 | bestanden | nicht geprüft | bestanden |
| „Überspringen“ in Teil 1: gespeichert, nach Neuladen kein Schritt | bestanden | nicht geprüft | bestanden |
| Stand ohne Abschnitt `einstieg`: Teil 1 beginnt, danach gespeichert | bestanden | nicht geprüft | bestanden |
| Teil 2 nach 48 Stunden Abwesenheit, ausgelöst durch einen echten Frachtberg | bestanden | bestanden | bestanden |
| Neuladen in T2-1 und in T2-2: `teil2_fertig` 0, es beginnt wieder T2-1 | bestanden | bestanden | bestanden |
| Tipp auf die gesperrte Knopfzeile in T2-2 ändert nichts | bestanden | bestanden | bestanden |
| „Verstanden“: Sheet bleibt offen, gespeichert, nach Neuladen kein Teil 2 | bestanden | bestanden | bestanden |
| „Überspringen“ in T2-1: gespeichert, nach Neuladen kein Teil 2 | bestanden | bestanden | bestanden |
| Textgröße 130 und 200 % in „Darstellung“, dann „Einstieg wiederholen“: 5 Schritte, beide Werte unverändert | bestanden | nicht geprüft | bestanden |

Für den Stand ohne Abschnitt `einstieg` gründete ein zweiter Export, der diesen Abschnitt nicht anmeldet; der Prüfbau lud dessen Platz.
Teil 2 im Tab: nur T2-1 und T2-2 bei 390 × 844. Teil 1 ohne Speicher lief bei 390 × 844 und 320 × 568 in Tab und App, mit einem Export vom
Stand vor `4b4f35fe` (Schritt 4 noch mit altem Text); `ei-schritt-5-ohne-speicher.png` stammt daher.

## Bilder

- `ei-schritt-1.png` bis `ei-schritt-6.png` (Tab), `ei-schritt-1-app.png` bis `ei-schritt-5-app.png`, `ei-schritt-4-klein.png`
- `ei-t2-1.png`, `ei-t2-2.png`, `ei-t2-verstanden.png` (App), `ei-t2-1-tab.png`, `ei-t2-2-tab.png`, `ei-t2-2-se.png`, `ei-t2-1-klein.png`, `ei-t2-2-klein.png`
- `ei-klein-130.png`, `ei-gross-200.png` (390 × 844), `ei-klein-200.png`, `ei-schritt-5-ohne-speicher.png`, `ei-alter-stand.png`

## Befunde

1. **019 AC-2 ist nur teilweise erfüllt.** Der Frachtberg bietet eine einzige Maßnahme. Die Prognose-Zeile steht dann so tief, dass darunter keine
   Textkarte passt. Die Karte steht über der Zeile, verdeckt den Namen der Maßnahme und lässt die Knopfzeile sichtbar (gedämpft und gesperrt).
   Mit drei Maßnahmen gilt die Lage der Spec; das belegt nur der Integrationstest.
2. Bei 320 × 568 ist das Brennpunkt-Sheet breiter als das Bild, Maßnahmentext und Umriss ragen links und rechts hinaus (`ei-t2-2-klein.png`).
   Das Blatt „Darstellung“ ragt dort bei 200 % ebenso hinaus. Beides gehört der Entscheidungs-Oberfläche.
3. Bei 320 × 568 und 200 % deckt die Textkarte in den Schritten 2 bis 4 einen Teil des Rings (`ei-klein-200.png`), und der Titel „Küstenfrachter“
   bricht mitten im Wort. Bei 390 × 844 bleibt der Ring frei.
4. „Überspringen“ wächst nicht mit der Textgröße, weil es sonst nicht in eine Zeile passt.
5. Konsole: `SpeicherBruecke: journal_kuerzen nicht angenommen (-1)` nach der Rückkehr, bekannt aus `eo-tippen-2026-12-22.md`, ohne sichtbare Folge.
   Keine Seitenfehler. In dem früheren Lauf ohne Speicher einmal „Cannot read properties of null (reading 'width')“, nicht untersucht.

Nicht geprüft: echtes iPhone, Safari, VoiceOver, der Playtest (021 AC-2 und AC-3).
