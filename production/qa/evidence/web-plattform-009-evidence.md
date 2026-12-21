# Evidence web-plattform/009: `querformat` in der Lage

**Lauf**: 2026-12-21. Web-Export Preset „Spieler“ (Debug, Stand e06d27e0 plus uncommittete Arbeit anderer Sessions im Arbeitsbaum) in einen Scratchpad-Ordner, eigener statischer Server auf 127.0.0.1 (gezielt per PID beendet), Chromium headless über das Playwright-Plugin, 390×844, `prefers-reduced-motion: reduce` vor dem Start emuliert. Mitschnitt: Ein Init-Skript umhüllt `otdPlattform.melden` und `rueckrufSetzen` und protokolliert jede Rohmeldung des Skripts samt der Angabe, ob der Rückruf von GDScript schon angemeldet war (Spalte „Rückruf“). Was `WebPlattform` daraus macht, belegen die headless Tests; aus dem Browser ist die Lage in GDScript nicht lesbar.

| Schritt | Erwartet | Ergebnis |
|---|---|---|
| 390×844 | Hochformat | Screenshot `web-plattform-009-hoch.png` |
| 844×390 | Querformat, Canvas folgt | Canvas 844 CSS-px breit, `web-plattform-009-quer.png` |
| zurück auf 390×844 | Hochformat | ohne Fehler, keine Skriptmeldung nötig (Wert kommt aus Godot) |

**Abweichung zu AC-3:** `lage_geaendert` mit `querformat` ist aus dem Browser nicht lesbar (kein Abnehmer, der den Wert zeigt). Belegt ist der Weg headless mit dem echten Produktionsstart: `tests/integration/web_plattform/plattform_host_querformat_test.gd` dreht das Fenster der Wurzel auf 844×390 und zurück, die Lage schaltet mit genau einem Signal. Regel und Adapter: `tests/unit/web_plattform/plattform_querformat_test.gd`. Den sichtbaren Hinweis liefert erst die Oberfläche (EO).

Kein Gerätelauf in dieser Story.
