# Evidence: identitaet/011 – Abbrechen und Wege zu „neue Welt“

Datum: 2026-12-20. Aufnahme durch den Koordinator mit Playwright (Chromium, Viewport 390×844), Web-Export Preset „Testbau“ (Testgerüst `?szene=gruendungsblatt&plattform=web`).

| Datei | Parameter | Protokollzeile | Beobachtung |
|---|---|---|---|
| `identitaet-011-bestehende-welt-abbrechen-links.png` | `fall=bestehende_welt` | `GRUENDUNGSBLATT: OFFEN fall=BESTEHENDE_WELT` | „Abbrechen“ links, „Reederei gründen“ rechts (gesperrt ohne Namen). |
| `identitaet-011-laden-gescheitert-abbrechen-links.png` | `fall=laden_gescheitert` | `GRUENDUNGSBLATT: OFFEN fall=LADEN_GESCHEITERT` | wie oben. |
| `identitaet-011-leer-ohne-abbrechen.png` | (kein Fall) | `GRUENDUNGSBLATT: OFFEN fall=LEER` | Kein Abbrechen, Gründen-Knopf über die volle Breite (AC-19). |

Keine Konsolenfehler. Der Produktweg (Host) baut das Blatt mit `Einstieg.gruendungsfall()`; das belegt der Integrationstest `tests/integration/identitaet/gruendungsblatt_abbrechen_test.gd`. Ein Bildschirm, der „neue Welt“ im Produkt auslöst, fehlt noch (Story-Notes), daher die Aufnahme über das Testgerüst.
