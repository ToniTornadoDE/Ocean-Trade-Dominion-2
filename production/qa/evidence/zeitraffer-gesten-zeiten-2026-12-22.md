# Gesten der Blätter und Zeiten im Rückkehr-Blatt im Web-Bau (2026-12-22)

Anlass: Befunde 3 und 5 im Nachtrag von `eo-tippen-2026-12-22.md`. Bau „Testbau“ aus dem Stand `6ad5ff74` plus
den Änderungen dieses Fixes, Szene `einstieg_produkt`, Chromium über Playwright, 390 × 844, Touch-Ereignisse über das
DevTools-Protokoll. Eingriff des Prüfers: Die Browser-Uhr (`Date`) wurde vorgestellt.

| Bild | Gezeigt |
|---|---|
| `zeitraffer-gesten-zeiten-2026-12-22/rueckkehr-20-min.png` | Gründung um 05:50, 20 min Abwesenheit, neu geladen: „Seit So 05:50“, „20 min“ (vorher „8 min“) |
| `zeitraffer-gesten-zeiten-2026-12-22/neuladen-ohne-zweites-blatt.png` | Blatt 400 s offen und nicht bestätigt, 10 s später neu geladen: kein zweites Blatt |
| `zeitraffer-gesten-zeiten-2026-12-22/halbblatt-hochgezogen.png` | Halbblatt folgt dem Finger nach oben (70 dp); losgelassen federt es zurück |
| `zeitraffer-gesten-zeiten-2026-12-22/logbuch-am-griff-gezogen.png` | Logbuch „Neu“ nach Hochziehen um 160 dp, am Griff 60 dp nach unten gezogen; langsam losgelassen federt es zurück |
| `zeitraffer-gesten-zeiten-2026-12-22/logbuch-gewischt-geschlossen.png` | Logbuch nach unten gewischt: geschlossen, Leiste wieder da |

Ebenfalls gesehen: Wischen nach oben am Halbblatt öffnet das Logbuch, Wischen nach unten schließt das Halbblatt.

**Nicht geprüft:** echtes Handy. Der Rechner war ausgelastet, die Bilder dauerten 60 bis 160 ms.

**Prüffalle:** Wartet das Skript auf jede Quittung von `Input.dispatchTouchEvent`, dauert ein „Wischen“ rund 1 s und gilt zu
Recht als langsames Ziehen. Die Ereignisse müssen ohne Warten gesendet werden.
