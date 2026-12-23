# Beleg: Sheet auf den Treffer Kerbe (EO-Story 028)

Stand 2026-12-23, Web-Export „Spieler“, echter Host und echte Karte, Chromium über Playwright, 390 × 844, Faktor 2. Weg: Schiffszahl der Linie Hamburg – Rotterdam auf 0, 49 h Abwesenheit, Rückkehr-Blatt schließen.

- `nw-kerbe-sheet.png`: Ein Tipp auf die Kerbe in der Bahn öffnet das Sheet mit der Ergebniskarte und „Zur Linie“.
- `nw-kerbe-daneben.png`: Ein Tipp 60 dp darunter öffnet nichts.

Die Grenze 21 und 23 dp, auch über einem Rumpf, prüft `test_ac72_kerbe_trifft_bei_21_dp_nicht_bei_23` (`tests/unit/karte/karte_bahnen_test.gd`), nicht dieses Bild.

„Liste → Karte“, gleicher Weg, aus der Nahsicht:

- `liste-karte-1-nah.png`: Das Sheet liegt über der Nahsicht.
- `liste-karte-2-gewischt.png`: 60 dp Wischen auf der Ergebniskarte ändert nichts.
- `liste-karte-3-bahn.png`: Nach dem Tipp auf die Ergebniskarte zeigt die Karte die Übersicht, die Bahn liegt im freien Teil.
- `liste-karte-4-danach.png`: Nach dem Schließen steht die Nahsicht an derselben Stelle.

Das Sheet ist hier schon niedriger als das halbe Bild; dass ein höheres auf die Hälfte geht, prüft `test_liste_karte_tipp_zeigt_bahn_des_eingriffs_ueber_dem_halben_sheet` (320 × 568, zwei Karten).
