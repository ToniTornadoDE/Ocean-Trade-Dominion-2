# Evidence web-plattform/004: Schriftfaktor

**Lauf**: Koordinator, 2026-12-20. Web-Export Preset „Spieler“ (Debug) mit `web/shell.html` in den Scratchpad-Ordner `export-p5`, eigener statischer Server (gezielt per PID beendet), Chromium headless über das Playwright-Plugin, 390×844, danach 320×568.

| Schritt | Erwartet | Ergebnis |
|---|---|---|
| `otdPlattform.rueckrufSetzen(...)` | sofort eine Meldung `["schrift",{"px":<Zahl>,"unterstuetzt":<bool>},-1]` als JSON-Text | `["schrift",{"px":16,"unterstuetzt":false},-1]` |
| Fenstergröße auf 320×568 ändern | weitere `schrift`-Meldung | erfüllt (zweite `schrift`-Meldung, dazu `tastatur 0`) |
| Messelement nach der Messung | kein Element mit `-apple-system-body` im DOM | 0 Elemente |
| Texteingabe aus Story 003 | Feld öffnen, Fokus, Enter ergibt `bestaetigt`, Feld bleibt bis `feldSchliessen` | erfüllt (`fokus 5`, `beendet "bestaetigt" 5`, Feld danach entfernt) |
| Konsole | keine Fehler | 0 Fehler |

Chromium kennt `-apple-system-body` nicht (`unterstuetzt: false`); der Adapter bleibt damit neutral (Faktor 1000), wie auch bei abgeschaltetem P8-Schalter (`SCHRIFT_P8_BESTAETIGT = false`). Screenshot: `web-plattform-004-shell.png`. Gerätelauf iPhone (Dynamic Type): nicht gemessen, vom Nutzer am 2026-12-15 als erfolgreich angenommen.
