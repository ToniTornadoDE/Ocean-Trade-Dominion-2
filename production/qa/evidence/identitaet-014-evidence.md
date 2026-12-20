# Evidence identitaet/014: Namensfeld mit Bildschirmtastatur

**Lauf**: Koordinator, 2026-12-20. Web-Export Preset „Testbau“ (Debug) mit `web/shell.html` in einen Scratchpad-Ordner, eigener statischer Server (gezielt per PID beendet), Chromium headless über das Playwright-Plugin, 320×568. Route `?szene=gruendungsblatt&plattform=web` (die Testszene baut dafür eine echte `WebPlattform`). Die Bildschirmtastatur ist in Chromium nachgestellt: `visualViewport.height` auf 568 − 230 gesetzt und `resize` ausgelöst; das Skript meldet daraus `tastatur 230`.

Drei Läufe; die ersten beiden fanden Fehler, die vor dem Abschluss behoben wurden:

1. Lauf 1: Kein Meldungsweg vom Skript nach Godot (Bug in `WebBruecke`, behoben in f8909c7c, web-plattform/003); Blatt 368 breit statt 320 (Regression durch den ScrollContainer); HTML-Feld verlor sofort den Fokus an Godots eigenes IME-Element.
2. Lauf 2: Breite und Fokus in Ordnung; mit Tastatur behielt das Blatt seine Höhe 419 (Offsets vom Einflug-Tween eingefroren), Titel und Feld lagen über dem Bildrand.
3. Lauf 3 (Abnahme):

| Schritt | Erwartet | Ergebnis |
|---|---|---|
| Blatt geöffnet, 320×568 | Blatt ≤ 320 breit, Tupfen 4 + 3, Zähler im Bild | `blatt=[P: (0, 149), S: (320, 419)] spalten=4`; Screenshot `identitaet-014-320x568-ohne-tastatur.png` |
| Tipp aufs Namensfeld | HTML-`<input>` über dem Feld, behält den Fokus | `focusout CANVAS → focusin INPUT`, Fokus bleibt; Rechteck am Feld |
| Eingabe „Nordlicht“ | jede Änderung kommt als Text an, Zähler 9/24, Knopf aktiv | neun `TEXT`-Zeilen bis `TEXT Nordlicht`; Screenshot zeigt `9 / 24` und aktiven Knopf |
| Tastatur 230 | Blatt im freien Bereich (≤ 338 hoch, Oberkante ≥ 0), Feld und Knopf sichtbar, Knopf über der Tastatur | `LAGE_NACH blatt=[P: (0, 0), S: (320, 338)] knopf=[P: (16, 290), S: (280, 48)]`; HTML-Feld bei y = 15; Titel ausgescrollt, Bildlaufleiste sichtbar; Screenshot `identitaet-014-320x568-tastatur.png` |
| Enter | `bestaetigt`, Feld geschlossen | `BEENDET bestaetigt`, kein `<input>` mehr im DOM |
| Konsole | keine Fehler | 0 Fehler, 0 Warnungen |

Beim Tastaturwechsel ersetzt das Blatt das HTML-Feld einmal (focusout/focusin); in Chromium bleiben Wert und Fokus erhalten. Ob iOS dabei die Tastatur kurz schließt, ist nur auf dem Gerät prüfbar (Completion Notes). Gerätelauf iPhone (AC-1, Umlaute und Apostroph, echte Tastatur): nicht gemessen, vom Nutzer am 2026-12-15 als erfolgreich angenommen.
