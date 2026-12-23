# Beleg: Brennpunktliste, Brennpunkt-Sheet, Sonderlagen, Prognose-Zeile (EO-Story 025)

Stand 2026-12-23, Web-Export (Godot 4.7.2), Chromium über Playwright, Faktor 2. Zwei Quellen:

- **Spiel**: Preset „Spieler“, echter Host mit echter Startwelt, bedient mit dem Tipplauf (`tools/web/tipplauf`), Safe Area 47/34 dp nachgestellt.
- **Szene**: Preset „Testbau“, `?szene=eo_oberflaeche&fall=…` (echte Oberfläche, Fake-Lesesichten, Fake-Karte ohne Bild), Safe Area 0.

| AC | Bild | Quelle | Befund |
|---|---|---|---|
| Brennpunkte AC-31 | `bm-brennpunktliste.png`, `bm-liste-bearbeitet.png`, `bm-liste-aktualisiert.png` | Szene | Reihenfolge, „und 2 weitere“, „Maßnahme gesetzt“ am bearbeiteten Eintrag. |
| Brennpunkte AC-31 | `spiel-liste-bearbeitet.png` | Spiel | Beide Einträge tragen nach einer Taktänderung „Maßnahme gesetzt“. |
| Brennpunkte AC-32 | `bm-sheet-brennpunkt.png`, `bm-sheet-rechnet.png` | Szene | Gesperrter Eintrag gedimmt mit Grund, Verweis „Schiff kaufen ›“, Umriss 3 dp am gewählten Feld, „Ohne eigenen Nachweis“ unten im Kopf; solange die Prognose rechnet, steht kein Strich. |
| Brennpunkte AC-32 | `spiel-sheet-gewaehlt.png` | Spiel | Derselbe Aufbau mit echten Texten. |
| Brennpunkte AC-33 | `bm-nichts-mehr.png`, `bm-keine-massnahme.png`, `bm-netz-holt-auf.png` | Szene | Die drei Sonderlagen. |
| Prognose AC-42 | `pg-zeile-brennpunkt-sheet.png` | Szene | „Plus · groß · lohnt ab morgen“, „Minus · mittel“, „kaum Wirkung“, ohne Zahl. |
| Prognose AC-42 | `pg-zeile-grundsaetze.png`, `pg-zeile-linien-panel.png` | Spiel | Je eine Prognose-Zeile („kaum Wirkung · vorläufig“). |

Weitere Bilder: `bm-folge-und-warnung.png` und `bm-warnung-320.png` (Folge-Satz, Nachweis-Warnung).

Nicht im Bild gemessen: die Grenze von 100 ms bis zum ersten Bild (AC-32).

Bekannt: Linien-Panel und Grundsätze-Blatt zeigen die Prognose nur als Wort, ohne Messing-Muster. `spiel-sheet-gewaehlt.png` entstand vor dem geschützten Leerzeichen in „24 h“; im Bild bricht die Zeile noch vor „h“ um.
