# Evidence: identitaet/009 Szene des Gründungsblatts

Stand: Szene und headless-Geometrie fertig; Browserlauf und Screenshots stehen aus (Koordinator, Playwright).

Export (Testbau) liegt unter dem Scratchpad `export-i2/` der Bahn I2. Route: `?szene=gruendungsblatt` (Zusatz `&fall=abbrechen`, `&bewegung=reduziert`).
Einheit dp = Pixel: deviceScaleFactor 1 verwenden. Hinweis: Die Szene hat `safe_u` 0; Lagen der UX-Spec (REF) liegen auf 390 x 844 daher 34 dp tiefer (Blatt 473, Tupfen 621, Knopf 744).

Prüfschritte:
1. 390 x 844: Screenshot `identitaet-009-390x844.png`; prüfen: alles sichtbar, Petrol-Ring um jeden Tupfen, Häkchen am gewählten, Zeile "Hausfarbe: Minze", kein Zinnober/Messing (AC-1). Pixelprobe Ring `#0C3440`.
2. 320 x 568: Screenshot `identitaet-009-320x568.png`; Tupfen 4 + 3, Knopf 48 hoch (AC-2). Konsolenzeile `LAGE` nennt Rechtecke.
3. Tupfen antippen: Konsole `TUPFEN <schluessel> bis_bild_ms=..` (AC-3, <= 100 ms). Namen tippen, "Reederei gründen" tippen: `GRUEND ...`, dann `ABGLEITEN ms=.. frames=..` (soll 250 ms +-1 Frame); `EINGLEITEN ms=.. frames=..` nach Start (200 ms +-1 Frame).
4. `&fall=abbrechen`: Abbrechen links, Gründen rechts.

## Browser-Lauf (Koordinator, 2026-12-20)

Export: Testbau aus dem Scratchpad-Ordner `export-i3` (nach den Review-Fixes), Chromium headless über das Playwright-Plugin, Gerätepixelverhältnis 1, eigener statischer Server (gezielt per PID beendet).

| Bild | Inhalt |
|---|---|
| `identitaet-009-390x844.png` | Fall LEER nach dem Eingleiten: Minze gewählt mit Häkchen, Petrol-Ring um jeden Tupfen, „Hausfarbe: Minze“, „Heimathafen: Hamburg“, Knopf gesperrt, kein Hinweis |
| `identitaet-009-390x844-eingabe.png` | Nach Tipp auf Himmel und Eingabe „Nordlicht“: Häkchen bei Himmel, „Hausfarbe: Himmel“, Zähler 9 / 24, Knopf aktiv |
| `identitaet-009-390x844-abgeglitten.png` | Nach „Reederei gründen“: Blatt abgeglitten |
| `identitaet-009-320x568.png` | Fall BESTEHENDE_WELT: Tupfen 4 + 3, „Abbrechen“ links, „Reederei gründen“ vollständig lesbar (2 : 1) |

Konsole (Präfix `GRUENDUNGSBLATT:`):

- 390×844: `EINGLEITEN ms=244 soll_ms=200 frames=1 wenige_bilder=ja`; `TUPFEN himmel bis_bild_ms=13.6`; `ABGLEITEN ms=254 soll_ms=250 frames=7 wenige_bilder=nein`
- 320×568: `EINGLEITEN ms=165 soll_ms=200 frames=1 wenige_bilder=ja`
- `bewegung=reduziert`: `EINGLEITEN sofort`
- Konsole ohne Fehler.

Bewertung AC-3: Tupfen bis Bild 13,6 ms (≤ 100 ms) und Abgleiten 254 ms bei 7 Bildern (250 ms ± 1 Bild) sind belegt. Das Eingleiten läuft im Headless-Chromium beim Laden mit nur einem Bild; die Dauer ist dort nicht aussagekräftig. Messung am Gerät: nicht gemessen, vom Nutzer am 2026-12-15 als erfolgreich angenommen.
