# Beleg: Sheet auf den Treffer Kerbe (EO-Story 028)

Stand 2026-12-23, Web-Export „Spieler“, echter Host und echte Karte, Chromium über Playwright, 390 × 844, Faktor 2. Weg: Schiffszahl der Linie Hamburg – Rotterdam auf 0, 49 h Abwesenheit, Rückkehr-Blatt schließen.

- `nw-kerbe-sheet.png`: Ein Tipp auf die Kerbe in der Bahn öffnet das Sheet mit der Ergebniskarte und „Zur Linie“.
- `nw-kerbe-daneben.png`: Ein Tipp 60 dp darunter öffnet nichts.

Die Grenze 21 und 23 dp, auch über einem Rumpf, prüft `test_ac72_kerbe_trifft_bei_21_dp_nicht_bei_23` (`tests/unit/karte/karte_bahnen_test.gd`), nicht dieses Bild.

Offen: „Liste → Karte“. `ErgebniskartenSheet.karte_angetippt` hat keinen Empfänger. Für Rückkehr-Blatt und Logbuch gibt es den Weg seit 63b9adeb (`zeitraffer.gd`, `_bei_bahn_zeigen`).
