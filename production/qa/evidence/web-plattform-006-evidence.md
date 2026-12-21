# Evidence web-plattform/006: Systemgeste Zurück über den Verlaufs-Wächter

**Lauf**: 2026-12-21. Web-Export Preset „Spieler“ (Debug, Stand e06d27e0 plus uncommittete Arbeit anderer Sessions im Arbeitsbaum) in einen Scratchpad-Ordner, eigener statischer Server auf 127.0.0.1 (gezielt per PID beendet), Chromium headless über das Playwright-Plugin, 390×844, `prefers-reduced-motion: reduce` vor dem Start emuliert. Mitschnitt: Ein Init-Skript umhüllt `otdPlattform.melden` und `rueckrufSetzen` und protokolliert jede Rohmeldung des Skripts samt der Angabe, ob der Rückruf von GDScript schon angemeldet war (Spalte „Rückruf“). Was `WebPlattform` daraus macht, belegen die headless Tests; aus dem Browser ist die Lage in GDScript nicht lesbar.

| Schritt | Erwartet | Ergebnis |
|---|---|---|
| Nach dem Start, vor dem ersten Tipp | kein Wächter, keine Meldung `zurueck` | `history.length` 3, `history.state` null, 0 Meldungen |
| Erster Tipp aufs Canvas | genau ein Wächter | `history.length` 4, `history.state` `{otd: "waechter"}` |
| Zweiter Tipp | kein weiterer Wächter | `history.length` bleibt 4 |
| Zurück (`page.goBack()`) | genau eine Meldung `zurueck`, neuer Wächter, gleiche URL, kein Neuladen | 1 Meldung `["zurueck", true, -1]`, Rückruf angemeldet; `state` wieder Wächter; URL gleich; Marke im `window` erhalten |
| Zweites Zurück | wieder genau eine | insgesamt 2 Meldungen, URL gleich, Marke erhalten |
| Alt+Links | – | im headless Chromium ohne Browser-Oberfläche ohne Wirkung (keine Navigation, keine Meldung); nicht aussagekräftig |

Screenshot: `web-plattform-006-nach-zurueck.png` (Spiel nach zwei Zurück, Seite nicht neu geladen). Konsole ohne Fehler.

**Adapter:** `zurueck_geste` je Meldung genau einmal, Desktop nie: `tests/integration/web_plattform/plattform_web_zurueck_test.gd`, `tests/unit/web_plattform/plattform_desktop_test.gd`.

**Gerätelauf iPhone (AC-4, P4):** nicht gemessen.
