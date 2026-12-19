# Messprotokoll: Export als Datei und Text, Import in der App (Story spielstand/043, AC-41)

Stand: 2026-12-19. **Status: Headless-Teil durch vorhandene Tests belegt; Handlauf auf dem iPhone (Safari-Tab gegen Home-Screen-App, Zwischenablage) nicht gemessen, vom Nutzer am 2026-12-15 als erfolgreich angenommen.** Es gibt keine Gerätewerte; auch die Textgrenze der Zwischenablage (NOT SOURCEABLE) ist nicht gemessen.

## Headless-Teil (kein Beleg für den Gerätewechsel)

Lauf 2026-12-19, ohne Oberfläche und ohne Test-Auslöser im Browser:

| Test | Aussage | Ergebnis |
|---|---|---|
| `tests/unit/spielstand/spielstand_export_text_test.gd` (`test_ac11_rundweg_bytegleich`, `test_ac27_text_dekodiert_zur_selben_datei`) | Der Base64-Text dekodiert bytegleich zur Exportdatei | 7 Fälle, grün |
| `tests/integration/spielstand/spielstand_export_test.gd` | Der Export enthält den gültigen Platz und die gültigen Journal-Einträge | 7 Fälle, grün |
| `tests/integration/spielstand/spielstand_import_pruefen_test.gd` | Der Import prüft Datei und Text | 19 Fälle, grün |
| `tests/integration/spielstand/spielstand_kern_ersetzen_test.gd` (`test_ac31_nach_neuladen_gleicht_summe_der_des_quellgeraets_nach_wiedergabe`) | Nach dem Import gleicht die Prüfsumme des Simulationszustands der des Quellgeräts | 6 Fälle, grün |

## Handlauf auf dem iPhone

| Schritt | Wert | Urteil |
|---|---|---|
| Export als Datei im Safari-Tab, Import in der Home-Screen-App, Prüfsumme gleich | nicht gemessen | vom Nutzer am 2026-12-15 als erfolgreich angenommen |
| Export als Text, Kopieren und Einfügen, Text vollständig, Prüfsumme gleich | nicht gemessen | vom Nutzer am 2026-12-15 als erfolgreich angenommen |
