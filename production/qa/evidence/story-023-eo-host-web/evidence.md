# Beleg: Entscheidungs-Oberfläche im echten Host, Web (EO-Story 023), Zwischenstand

Stand 2026-12-22. Testbau (Web-Export, Preset „Testbau“, vorübergehend mit `assets/data/darstellung/*.json` und Fixtures), Route `?szene=einstieg_produkt` (echter Host mit `produktions_eingaben`, echte Startwelt). Chromium über das Playwright-Plugin, Viewport 390 × 844, Klicks per `page.mouse.click` auf den Canvas. Weg: „Im Browser probieren“, Gründungsblatt „Nordlicht“, Minze, „Reederei gründen“.

| Bild | Inhalt | Befund |
|---|---|---|
| `eo-ruhe.png` | Ruhe nach der Gründung: Karte mit Startwelt, Leiste „Brennpunkte · Kontor · Nah“ | Leiste ohne Zahl offener Brennpunkte (frische Welt). Hafennamen als Schlüssel (`hafen.hamburg`) kommen von der Karte. |
| `eo-brennpunktliste-leer.png` | Tipp auf „Brennpunkte“ | „Alles bearbeitet. Das Netz läuft.“ **Fehler:** Die Liste ersetzt die Leiste als nackte Zeile ohne Sheet-Fläche und ohne linken Rand. **Fehler:** Danach schließt weder Escape noch ein Tipp auf die Karte die Liste. |
| `eo-kontor-web.png` | Tipp auf „Kontor“ | Kopf „Kontor · Kasse 100 000 · Nächster Stichtag 06:00“, acht Einträge. **Fehler:** Sheet-Fläche halb durchsichtig (Karte scheint durch), Kopf ohne linken Rand, kein Griff. |
| `eo-investieren-web.png` | Kontor → Investieren | „Neue Linie · Kai kaufen · Nächste Region“, ohne Kopf (Kasse, Netzstil). |
| `eo-hafenwahl-web.png` | Investieren → Kai kaufen | Hafenwahl mit „Abbrechen“ und gesperrtem „Weiter“. **Fehler:** Ein Tipp auf Hamburg kommt nicht an; die Karte hebt keine wählbaren Häfen hervor (`Karte.hafenwahl` noch leer, karte/012). |

**Hauptbefund:** Im echten Host erreicht kein Tipp auf die Karte die Oberfläche (Hafen, Linie): weder in Ruhe noch in der Hafenwahl. Ursache offen (vermutlich ein voll flächiger Knoten mit `MOUSE_FILTER_STOP` über der Karte).

Nicht belegt: Brennpunkt-Sheet (frische Welt ohne Brennpunkt), Querformat, kleines Gerät (320 × 568), AC-44.

Prüfsummen: `stamp.txt`.
