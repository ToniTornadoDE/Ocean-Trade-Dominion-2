# Beleg: Ruhe, Brennpunkt-Sheet, kleines Gerät, Querformat (EO-Story 023)

Stand 2026-12-23, Web-Export (Godot 4.7.2), Chromium über Playwright, Faktor 2. Zwei Quellen:

- **Spiel**: Preset „Spieler“, echter Host mit echter Startwelt, bedient mit dem Tipplauf (`tools/web/tipplauf`), Safe Area 47/34 dp nachgestellt.
- **Szene**: Preset „Testbau“, `?szene=eo_oberflaeche&fall=…` (echte Oberfläche, Fake-Lesesichten, Fake-Karte ohne Bild), Safe Area 0.

| AC | Bild | Quelle | Befund |
|---|---|---|---|
| AC-35 | `eo-ruhe-drei-brennpunkte.png` | Szene `ruhe` | Drei Pillen, nichts überlappt. Mit Zahl misst die erste Pille 118 dp, die anderen je 112 dp: „3 Brennpunkte“ passt in der Platzhalter-Schrift nicht in ein Drittel. **Abweichung von „gleicher Breite“.** |
| AC-35 | `eo-ruhe.png` | Spiel | Ohne Brennpunkte sind die Pillen gleich breit, liegen über der Safe Area, und kein Kartenelement liegt in der Leiste. |
| AC-36 | `eo-brennpunkt.png` | Szene `brennpunkt` | Alle Bedienelemente liegen unter `daumen_oben` (magentafarbene Linie), die Prognose steht als Wort ohne Zahl, Zinnober nur als zitierte Marke. |
| AC-39 | `eo-querformat.png` | Spiel, 844 × 390 | Hinweis über der abgedunkelten Ansicht. Die Karte scheint dunkel durch; „nur den Hinweis“ ist damit eng gelesen nicht erfüllt. |
| AC-39 | `eo-klein.png` | Szene `klein`, 320 × 568 | Alle drei Felder, „Hafen ansehen“ und die Knopfzeile ohne Überlappung. |
| AC-44 | `eo-klein-geteilt.png` | Szene `geteilt`, 320 × 568 | „Maßnahme bestätigen“ zweizeilig im 48-dp-Knopf, Schrift 16 wie bei 390 × 844. |

Konsole der Szene: `brennpunkt` 390 × 844 `daumen_oben=480.0 knopf_zeilen=1 schrift=16 knopf_h=48.0`; `klein` 320 × 568 `daumen_oben=204.0`; `geteilt` 320 × 568 `daumen_oben=204.0 knopf_zeilen=2 schrift=16 knopf_h=48.0`.

`daumen_oben` ist 480 statt der 506 aus AC-36: In der Platzhalter-Schrift passt die längste Prognose-Zeile (318 dp) nicht in den Platz (293 dp), darum sind die Felder nach K10 80 dp hoch statt 60. Mit der endgültigen Schrift (BP-OQ-4) neu messen.

`eo-hafen-hamburg.png`, `eo-brennpunktliste-leer.png` und `eo-kontor-web.png` stammen vom 2026-12-22 und zeigen einen älteren Stand.
