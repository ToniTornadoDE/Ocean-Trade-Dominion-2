# Beleg: Entscheidungs-Oberfläche im echten Host, Web (EO-Story 023), Zwischenstand

Stand 2026-12-22, dritter Lauf nach 1328b18d. Testbau (Web-Export, Preset „Testbau“, vorübergehend mit `assets/data/darstellung/*.json` und Fixtures), Route `?szene=einstieg_produkt` (echter Host mit `produktions_eingaben`, echte Startwelt). Chromium über das Playwright-Plugin in einem Kontext mit `hasTouch`/`isMobile`, Viewport 390 × 844, Tipps per `page.touchscreen.tap`. Die Karte nimmt nach ADR-0007 §7 keine echte Maus an; der erste Lauf mit `page.mouse.click` erreichte darum keine Kartentreffer (kein Fehler). Weg: „Im Browser probieren“, Gründungsblatt „Nordlicht“, Minze, „Reederei gründen“.

| Bild | Inhalt |
|---|---|
| `eo-ruhe.png` | Echter Host, Ruhe nach der Gründung: Karte mit Startwelt (Land und Küste), Namen aufgelöst. |
| `eo-hafen-hamburg.png` | Echter Host, Tipp auf Hamburg: Hafen-Panel als deckendes Sheet mit Griff, Titel „Hamburg“ (nicht mehr `hafen.hamburg`, Fix 35453088), Kartennamen ebenso aufgelöst. |
| `eo-querformat.png` | Echter Host, 844 × 390 mit offenem Hafen-Panel: Vollbild-Hinweis „Ocean Trade Dominion läuft im Hochformat. Bitte das Gerät drehen.“ über allem; das Sheet bleibt darunter stehen (AC-39, erstes Bild). |
| `eo-brennpunktliste-leer.png` | Echter Host, „Brennpunkte“ in frischer Welt: „Alles bearbeitet. Das Netz läuft.“ |
| `eo-kontor-web.png` | Echter Host, Kontor als deckendes Sheet. |
| `eo-ruhe-drei-brennpunkte.png` | Belegszene `?szene=eo_oberflaeche&fall=ruhe` (echte Oberfläche, Fake-Lesesichten, Fake-Karte ohne Bild): Leiste mit „3 Brennpunkte“, „Kontor“, „Nah“ in drei gleich breiten Feldern (AC-35). |
| `eo-brennpunkt.png` | Belegszene `fall=brennpunkt`, 390 × 844: Brennpunkt-Sheet von `BM_R`; magentafarbene Belegline bei `daumen_oben` 540 dp (ohne Safe Area; mit `safe_u` 34 ergibt die Formel 506 dp, Test `brennpunkt_sheet_masse_test.gd`). „Hafen ansehen“, drei Felder (Name, darunter Prognose als Wort ohne Zahl) und „Maßnahme bestätigen“ liegen darunter; kein Zinnober (AC-36). |
| `eo-klein.png` | Belegszene `fall=klein`, 320 × 568: alle drei Felder, „Hafen ansehen“ und der Knopf ohne Überlappung (AC-39, zweites Bild). |

Konsole der Belegszene (Playwright):
`EO_BELEG_023 fall=brennpunkt fenster=390x844 daumen_oben=540.0 daumen_quelle=sheet knopf_text="Maßnahme bestätigen" knopf_zeilen=1 schrift=16 knopf_h=48.0`;
`fall=klein fenster=320x568 daumen_oben=264.0 … knopf_zeilen=1 schrift=16 knopf_h=48.0`.

Offen:
- AC-44: „Maßnahme bestätigen“ passt bei 320 dp in Schrift 16 in eine Zeile des vollbreiten Knopfs; zweizeilig wird er nur in einer geteilten Knopfzeile (etwa mit Verweis „Schiff kaufen ›“). Gleiche Schriftgröße wie bei 390 dp ist belegt (16). Bild mit geteilter Knopfzeile fehlt.
- K10 (`zeile_h` 80 auf schmalen Bildern) ist nicht umgesetzt; `eo-klein.png` zeigt 60-dp-Felder, `daumen_oben` 264 statt 204.
- Brennpunkt-Sheet ohne Kopf (Titel „Rotterdam · Engpass · Kai“, Beleg-Zeile) und ohne Messing-Muster 24 × 4 dp vor der Stufe; Feldnamen teils vorläufig („Linie 2“, „Takt ändern statt … h“: keine Lesesicht für Liniennamen und neue Taktstunden); in der Szene erscheint der Grundsatz-Name als Schlüssel `kurz_laden`, weil sie die Werte des Grundsätze-Blatts nicht setzt (im Host gesetzt, Test vorhanden).
- Leiste und Knöpfe noch im Godot-Grundstil (graue Rechtecke, keine Pillen); Safe Area im Desktop-Chromium 0.
- Querformat: Der Hinweis liegt über der abgedunkelten Ansicht, nicht auf leerem Grund.

Prüfsummen: `stamp.txt`.
