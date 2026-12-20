# Web-Plattform 002: Browser-Lauf der eigenen Shell (AC-4)

Stand: 2026-12-20. **Status: ERLEDIGT.** Der Browser-Lauf lief am 2026-12-20 durch den Koordinator im Chromium über das Playwright-Plugin (Ergebnis unten).

## Aufbau des Laufs
- Zwei Debug-Exporte des Testbau-Presets vom gleichen Stand in temporären Ordnern: einer mit der eigenen Shell, einer mit der Standard-Shell als Vergleich. Der Export mit eigener Shell enthielt `<script id="otd-plattform">` genau einmal, der Vergleich keinmal (per grep geprüft). Die Exporte und die lokalen Server sind nicht Teil der Evidenz und wurden danach beendet.
- Prüfschritte (Chromium, 390×844): Konsolen beider Seiten vergleichen; `meta[name=viewport]` enthält `viewport-fit=cover`; `Object.keys(window.otdPlattform)` ergibt `rueckrufSetzen`, `melden`; Screenshot des laufenden Spiels.

## Ergebnis
Gemessen vom Koordinator am 2026-12-20 im Chromium über das Playwright-Plugin, Viewport 390×844, Testbau-Export mit der eigenen Shell und als Vergleich mit der Standard-Shell.

- Viewport-Meta: `width=device-width, initial-scale=1, maximum-scale=1, user-scalable=no, viewport-fit=cover`.
- `Object.keys(window.otdPlattform)` ergibt `["rueckrufSetzen", "melden"]`; `#otd-plattform` ist genau einmal im Dokument.
- Konsole mit eigener Shell: 4 Meldungen, 0 Fehler, 0 Warnungen (Engine-Version, OpenGL ES 3.0, Build-Konfiguration, „Testgerüst bereit“). Mit der Standard-Shell ebenfalls 4 Meldungen, 0 Fehler, 0 Warnungen. Kein neuer Fehler.
- Screenshot: `production/qa/evidence/web-plattform-002-chromium.png`.
- Konsolenauszug mit eigener Shell: `production/qa/evidence/web-plattform-002-konsole.txt`.
- Gerät (iPhone): nicht gemessen, vom Nutzer am 2026-12-15 als erfolgreich angenommen. Das ist eine Annahme des Nutzers, keine Messung, und gilt nicht als Evidenz.
