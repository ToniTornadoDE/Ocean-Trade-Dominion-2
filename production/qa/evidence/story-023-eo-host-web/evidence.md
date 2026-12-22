# Beleg: Entscheidungs-Oberfläche im echten Host, Web (EO-Story 023), Zwischenstand

Stand 2026-12-22, zweiter Lauf nach 2aec3e33. Testbau (Web-Export, Preset „Testbau“, vorübergehend mit `assets/data/darstellung/*.json` und Fixtures), Route `?szene=einstieg_produkt` (echter Host mit `produktions_eingaben`, echte Startwelt). Chromium über das Playwright-Plugin in einem Kontext mit `hasTouch`/`isMobile`, Viewport 390 × 844, Tipps per `page.touchscreen.tap`. Die Karte nimmt nach ADR-0007 §7 keine echte Maus an; der erste Lauf mit `page.mouse.click` erreichte darum keine Kartentreffer (kein Fehler). Weg: „Im Browser probieren“, Gründungsblatt „Nordlicht“, Minze, „Reederei gründen“.

| Bild | Inhalt |
|---|---|
| `eo-ruhe.png` | Ruhe nach der Gründung: Karte mit Startwelt, Leiste „Brennpunkte · Kontor · Nah“. |
| `eo-hafen-hamburg.png` | Tipp auf Hamburg: Karte abgedeckt, Hamburg hervorgehoben, Hafen-Panel als deckendes Sheet (Petrol-Hoch, Radius 12, Griff) mit Kais, Kai-Last, Wartend und Aufteilung eigen/Welt/fremd. |
| `eo-brennpunktliste-leer.png` | Tipp auf „Brennpunkte“ in frischer Welt: Sheet mit Griff und Rand, „Alles bearbeitet. Das Netz läuft.“ Escape schließt die Liste, danach steht wieder die Leiste. |
| `eo-kontor-web.png` | Tipp auf „Kontor“: deckendes Sheet mit Griff, Kopf „Kontor · Kasse 100 000 · Nächster Stichtag 06:00“ mit Rand, acht Einträge. |

Offen:
- Namen erscheinen als Schlüssel (`hafen.hamburg`), in der Karte wie im Panel; die Übersetzung der Hafennamen fehlt im Testbau.
- Brennpunkt-Sheet (frische Welt ohne Brennpunkt), Querformat, kleines Gerät (320 × 568), AC-44.

Prüfsummen: `stamp.txt`.
