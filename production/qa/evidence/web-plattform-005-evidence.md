# Evidence web-plattform/005: Safe Area

**Lauf**: 2026-12-21. Web-Export Preset „Spieler“ (Debug, Stand e06d27e0 plus uncommittete Arbeit anderer Sessions im Arbeitsbaum) in einen Scratchpad-Ordner, eigener statischer Server auf 127.0.0.1 (gezielt per PID beendet), Chromium headless über das Playwright-Plugin, 390×844, `prefers-reduced-motion: reduce` vor dem Start emuliert. Mitschnitt: Ein Init-Skript umhüllt `otdPlattform.melden` und `rueckrufSetzen` und protokolliert jede Rohmeldung des Skripts samt der Angabe, ob der Rückruf von GDScript schon angemeldet war (Spalte „Rückruf“). Was `WebPlattform` daraus macht, belegen die headless Tests; aus dem Browser ist die Lage in GDScript nicht lesbar.

| Schritt | Erwartet | Ergebnis |
|---|---|---|
| Anmelden des Rückrufs | eine Meldung `safe` mit vier Werten ≥ 0 | `["safe", {"o":0,"r":0,"u":0,"l":0}, -1]`, Rückruf angemeldet (Chromium am Desktop hat keine Safe Area) |
| Drehen auf 844×390 und zurück | Meldung nur bei geändertem Wert | keine neue Meldung `safe` (Werte unverändert 0); `resize` meldete nur `tastatur` 0 |

**Adapter:** Umrechnung, Meldung nur bei Änderung, ungültige Werte: `tests/integration/web_plattform/plattform_web_safe_area_test.gd`. Skript-Teil: `plattform_shell_presets_test.gd`.

**Gerätelauf iPhone (AC-3, P2, P3):** nicht gemessen. Werte über 0 im Hochformat und Änderung beim Drehen sind damit nicht belegt; `DisplayServer.get_display_safe_area()` nicht verglichen.
