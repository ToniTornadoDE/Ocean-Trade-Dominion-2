# Beleg: Abrechnungsbogen, Hafenwahl, gesperrte Käufe (EO-Story 024)

Stand 2026-12-23, Web-Export (Godot 4.7.2), Chromium über Playwright, Faktor 2. Zwei Quellen:

- **Spiel**: Preset „Spieler“, echter Host mit echter Startwelt, bedient mit dem Tipplauf (`tools/web/tipplauf`), Safe Area 47/34 dp nachgestellt.
- **Szene**: Preset „Testbau“, `?szene=eo_oberflaeche&fall=…` (echte Oberfläche, Fake-Lesesichten, Fake-Karte ohne Bild), Safe Area 0.

| AC | Bild | Quelle | Befund |
|---|---|---|---|
| AC-37 | `eo-bogen.png`, `eo-bogen-320.png`, `eo-bogen-ebene-2.png`, `eo-bogen-schuld.png` | Spiel, nach 24 h Abwesenheit; Ebene 2 aus dem Kontor; Schuld als Szene | Knochenweiß mit Petrol-Text, Petrol-Kopf mit Kennung in Hausfarbe, 160 dp Karte über dem Bogen, kein Messing auf dem Bogen. `eo-bogen-ist.png` zeigt den Stand vor dem Umbau. |
| KO-15 | `eo-bogen-druck.png` | Spiel, 320 × 568, Finger liegt auf „Weiter“ | Druckzustand: Fläche Knochen-Zwei, Text Petrol. |
| AC-38 | `eo-hafenwahl.png` | Spiel | Gewählte Häfen mit Ziffern, nicht erschlossene hohl. Das Sheet beginnt bei 570 dp und ist über der Safe Area 240 dp hoch. |
| Investitionen AC-36 | `in-kauf-gesperrt-nachholen.png`, `in-kauf-gesperrt-pausiert.png` | Szene `kauf_nachholen`, `kauf_pausiert` | „Kaufen“ gesperrt mit „Netz holt auf“. Konsole: `Abbrechen:frei,Netz holt auf:gesperrt gesendet=0`. Beide Zustände zeigen denselben Text, die Bilder sind deshalb gleich. Dass ein Ausführen in Nachholen und Pausiert kein Kommando sendet, prüft `test_streifen_ausserhalb_von_live_gesperrt_mit_text_und_sendet_nicht` (`bestaetigungsstreifen_test.gd`); die Szene tippt nicht. |
| Investitionen AC-37 | `in-haefen-hohl.png` | Spiel, Startzustand | Häfen 3 bis 12 hohl, Hamburg und Rotterdam gefüllt. |
| Investitionen AC-37 | `in-kasse-deckt-nicht.png` | Szene `kasse_knapp`, Kasse 2 999 999 | Beide Schiffe, Kai und Region gedimmt mit „fehlen N“, ohne Zinnober. „Neue Linie“ ist gedeckt. Der Preis der Region ist ein Beispielwert der Szene. |

Die Bildabnahme von AC-37 steht in `production/qa/evidence/eo-bogen-evidence.md`. Offen: Ein Tipp auf „Kai kaufen“ oder „Nächste Region“ ohne Deckung zeigt den Satz zur Kasse; die UX-Spec `investieren.md` (Zustand „Eintrag nicht gedeckt“) verlangt den Streifen mit gesperrtem „Kaufen“ wie bei den Schiffen.
