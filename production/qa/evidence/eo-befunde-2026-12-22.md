# Befunde 3 bis 7 aus dem dritten Tipplauf

Story: EO, Befunde aus `eo-tippen-2026-12-22.md` (Abschnitt „Nachtrag: dritter Tipplauf“).
Web-Export der Arbeitskopie vom 2026-12-22 (Basis `97b4c09a`, dazu die damals nicht committeten Änderungen anderer Sitzungen an
`src/host/host_spielstand_*.gd`). Chromium mit Touch-Eingaben, 390 × 844, Safe Area 47/34 gestellt. Kein Handy.

| Nr. | Ergebnis | Beleg |
|---|---|---|
| 3 | behoben: „Abbrechen“ und „Reederei gründen“ enden bei 794, also 16 dp über der Safe Area (810). Mit Tastatur zählt die Safe Area nicht doppelt. Beim ersten Start gilt dasselbe. | `eo-befunde-neue-welt.png` |
| 4 | behoben: „Kredit aufnehmen“, „Tilgen“ und „Weiter“ im Abrechnungsbogen 48 dp, Einträge der Brennpunktliste 60 dp (UX `brennpunkt.md`). | `eo-befunde-kredit.png`; Brennpunktliste, „Tilgen“ und „Weiter“ nur per Test, im Browserlauf gab es keinen Brennpunkt |
| 5 | behoben: Ein Wischer, der auf der Ergebniskarte beginnt, scrollt das Rückkehr-Blatt. Ein Wischer zählt nicht als Tipp auf die Karte. | `eo-befunde-karte-scrollt.png`; Kein-Tipp-Regel per Test |
| 6 | teilweise: Der gewählte Hafen steht jetzt als Text im Kopf (`interaction-patterns.md` E8). Die Aufforderung davor fehlt weiter, weil GDD und UX-Spec für einen einzelnen Hafen keinen Wortlaut nennen. | `eo-befunde-kai-hafen.png` |
| 7, TEU | behoben: „0 von 120 TEU“ im Schiffs-Panel und in der Schiffsliste. Der bisher leere Titel des Schiffs-Panels nennt jetzt die Klasse. | `eo-befunde-schiff.png` |
| 7, „Bedarf 1“ | unverändert: `panels.md`, Zustand „Ohne Wahl“, verlangt „Bedarf N“ im Feld Schiffszahl. | `eo-befunde-bedarf.png` |

Nebenbei gesehen, nicht geändert: Das Blatt der Hafenwahl ist rund 110 bis 140 dp hoch; UX `investieren.md` verlangt fest `sheet_min` (240 dp).
