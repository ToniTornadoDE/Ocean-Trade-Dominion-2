# Evidence messung/011: Menüpunkt und Sheet „Messung teilen“

**Lauf**: 2026-12-23, Web-Export Preset „Spieler“, Bau-Prüfsumme `4a9df685d6d611fa` (Stand `c9b42ed5` plus diese Story), Tipplauf in Chrome headless, Teil `messung` bei 390 × 844 und 320 × 568: 8 Prüfungen ok, 0 falsch. Ein Konsolenfehler, eine Datei mit 404.

| AC | Beleg |
|---|---|
| AC-3 | `messung-011-menue-ohne-punkt-2026-12-23.png`: Bau mit `messung_aktiv` = 0, das Menü führt „Messung teilen“ nicht. Dieser Bau entstand vor der letzten Korrektur am Neuzeichnen des Sheets; das Menü ist davon nicht berührt. Dazu `messung_menue_eintrag_test.gd` und `messung_teilen_host_test.gd` |
| AC-23, Texttabelle und Sheet | `messung_texttabelle_scan_test.gd`, `messung_teilen_sheet_test.gd`; Bilder unten |
| AC-23, Karte, Rückkehr-Ansicht und Logbuch mit 10 Besuchen und 20 Eingriffen | nicht geprüft |
| AC-24 | Tipplauf: Der Text in der Zwischenablage ist LWME 1 ohne Log und Verwaltung; die Datei heißt `otd-messung-2026-12-23.json` und trägt denselben Text |

Bilder: `messung-011-393-2026-12-23.png` (393 × 852) und `messung-011-320-2026-12-23.png` (320 × 568), je Textgröße 100 % und 200 %: Menü Spielstand, Sheet, gescrollt, nach „Als Text kopieren“.

Auffällig bei 320 × 568 und 200 %: Der Menütitel bricht mitten im Wort („Spielstan/d“), und nach „Kopiert“ liegt die Kerbe dicht unter dem Pfeil des Eintrags. Bei 100 % zeigt das Sheet dort zuerst nur den oberen Rand der Vorschau, der Rest kommt beim Scrollen.

Tests: `tests/unit` und `tests/integration` für `entscheidungs_oberflaeche` und `messung`, 896 Fälle grün auf diesem Stand; nach dem Abgleich mit `c7488887` erneut `sheet_scrollen_test.gd` (37), `messung_teilen_sheet_test.gd` (24) und `messung_teilen_host_test.gd` (5), alle grün.

iPhone: nicht gemessen (Teilen-Menü mit `.json`, langer Text in der Zwischenablage, Download in der App).
