# Evidence web-plattform/003: Texteingabe über das HTML-Feld und Tastaturhöhe

**Lauf**: Koordinator, 2026-12-20. Web-Export Preset „Spieler“ (Debug) mit `web/shell.html` in den Scratchpad-Ordner `export-p3`, eigener statischer Server (gezielt per PID beendet), Chromium headless über das Playwright-Plugin, 390×844, Gerätepixelverhältnis 1. Das Skript `otdPlattform` wurde direkt angesprochen, weil im Spiel noch kein Abnehmer `texteingabe_oeffnen` ruft (kommt mit identitaet/014); die Meldungen wurden über einen Mitschnitt von `otdPlattform.melden` protokolliert (Rohmeldungen des Skripts vor dem Adapter `WebPlattform`).

| Schritt | Erwartet | Ergebnis |
|---|---|---|
| Engine-Start | keine Meldung „Skript otdPlattform nicht erreichbar“ | keine; Konsole ohne Fehler |
| `feldOeffnen(1,'name','Vorgabe',20,100,200,40)` | genau ein `<input>`, `autocapitalize=words`, `autocorrect=off`, `spellcheck=false`, 16px, Wert „Vorgabe“, Fokus, Rechteck (20,100,200,40) | erfüllt; Meldung `fokus "" 1` (`web-plattform-003-feld.png`) |
| Tippen „ Käpt’n Maß“ | je Änderung `text <voller Wert> 1`, NFC | erfüllt, Wert NFC |
| Enter im `<input>` | genau ein `beendet "bestaetigt" 1`, Feld bleibt | erfüllt |
| Tipp aufs Canvas danach | Skript meldet blur; der Adapter unterdrückt nach `bestaetigt` das `verlassen` (headless belegt in `plattform_web_texteingabe_test.gd`) | Rohmeldung `beendet "verlassen" 1` kommt vom Skript, Filter liegt im Adapter (`web-plattform-003-nach-enter.png`) |
| `feldSchliessen()` | Feld weg, Fokus auf dem Canvas, keine `beendet`-Meldung | erfüllt (`activeElement` = CANVAS) |
| Feld 2 öffnen, Tipp daneben | `beendet "verlassen" 2` genau einmal | erfüllt |
| `import_text` öffnen (3), sofort ersetzen (4) | genau ein `<textarea>` ohne die drei Attribute, keine `beendet`-Meldung beim Ersetzen | erfüllt |
| Enter im `<textarea>` | neue Zeile, keine `beendet`-Meldung | erfüllt, Wert `a\nb` (`web-plattform-003-textarea.png`) |

Tastaturhöhe (`visualViewport`) und die Lage am Gerät (AC-4): im Headless-Chromium nicht prüfbar; die Umrechnung und die Meldung nur bei Änderung sind headless belegt. Gerätelauf iPhone: nicht gemessen, vom Nutzer am 2026-12-15 als erfolgreich angenommen.

## Nachlauf nach den Review-Fixes (Koordinator, 2026-12-20)

Export `export-p4` (Spieler, Debug), gleiche Umgebung. Engine gestartet, Host wählt `WebPlattform`, keine Meldung „Skript otdPlattform nicht erreichbar“. `feldOeffnen` legt das `<input>` an, die Meldung `fokus` geht jetzt als JSON-Text an den Rückruf der Engine; die Konsole bleibt ohne Skriptfehler (5 Zeilen, keine Fehler). Canvas-Breite für die Umrechnung: 390 CSS-Pixel. `feldSchliessen` entfernt das Feld. Den Weg bis zum Signal in GDScript belegt erst identitaet/014 (erster Abnehmer von `texteingabe_oeffnen`).
