# PROTOTYPE - NOT FOR PRODUCTION

# Ergebnis Spike P6 (Texteingabe im Web-Build)

**Stand:** Chromium-Lauf am 2026-12-19 durch den Koordinator (Playwright, Chromium 159, 390×844, DPR 2, Builds `spike013-1` HtmlFeld und `spike013-2` LineEdit). Gerätelauf nicht gemessen (siehe unten).

## Gerätelauf iPhone (Safari-Tab und Home-Screen-App) und Android

Nicht gemessen, vom Nutzer am 2026-12-15 als erfolgreich angenommen.

Die Punkte unten (Umlaute, `’`, Einfügen von 30 Zeichen, Diktat, `autocapitalize`/`autocorrect`, `tastatur_hoehe` gegen die sichtbare Tastatur) sind damit am Gerät nicht gemessen. Die Annahme ersetzt keinen Messwert.

## Chromium 390×844 (Playwright)

| Punkt | AC | Ergebnis |
|---|---|---|
| Attribute `autocapitalize=words`, `autocorrect=off`, `spellcheck=false` gesetzt (Zeile `feld_offen`) | AC-1 | ja, bei `input` und `textarea` (`feld_offen … aktiv=INPUT` bzw. `TEXTAREA`) |
| Umlaute und ß im HTML-Feld (Codepoints in `eingabe`) | AC-1 | ja: U+00C4, U+00D6, U+00DC, U+00DF kommen als einzelne NFC-Codepunkte an |
| `’` (U+2019) im HTML-Feld | AC-1 | ja, U+2019 bleibt erhalten (kein Ersatz durch U+0027) |
| Einfügen von 30 Zeichen (`einfuegen len=30`) | AC-1 | ja, `einfuegen len=30`, `inputType=insertFromPaste`, Feldwert danach 47 Zeichen |
| Diktat | AC-1 | am Desktop nicht prüfbar |
| `tastatur_hoehe` (Chromium: erwartet 0, keine Bildschirmtastatur) | AC-2 | 0 wie erwartet; Godot meldet bei jedem Abfragen „Virtual keyboard not supported by this display server“ (Warnung, kein Fehler) |
| Tipp aufs Canvas: `feld_im_dom` nach 300 ms | AC-2 | `feld_im_dom=1`: Der Tipp nimmt dem Feld den Fokus (`feld_blur`, `aktiv=CANVAS`), entfernt es aber nicht; der Wert bleibt erhalten. Erneuter Tipp ins Feld gibt den Fokus zurück |
| Nach dem Schließen kommen `Space`, `Escape`, `a` bei Godot an (`taste`) | AC-2, P10 | ja, `taste n=1..3` (keycode 32, 4194305, 65). Nebenbefund: `Space` löst danach den fokussierten Godot-Knopf „Feld schließen“ erneut aus |
| Gegenprobe `LineEdit` (Fokus, Text, Umlaute, `virtual_keyboard_get_height`) | AC-3 | Fokus ja, `virtual_keyboard_get_height=0`; aus „Ärger’“ kommt nur „rger“ an: `Ä` und `’` fehlen. Einschränkung: Playwright tippt Nicht-ASCII-Zeichen ohne Tastenereignis (wie Diktat oder Einfügen); genau dieser Weg geht beim `LineEdit` verloren |

## Urteil (AC-3)

**HTML-Feld bleibt Hauptweg (ADR-0009 §9 unverändert).** Im HTML-Feld kommen Umlaute, ß, `’` und Eingefügtes vollständig und als NFC an, die Attribute sind gesetzt, und nach dem Schließen gehen Tasten wieder an Godot. Das `LineEdit` verliert in Chromium jede Eingabe ohne Tastenereignis (Nicht-ASCII über `insertText`); das ist genau der Weg von Diktat, Einfügen und vielen Bildschirmtastaturen.

Folgerungen für das Produkt (Gründungsblatt):
- Ein Tipp aufs Canvas schließt das Feld nicht; das Blatt muss Schließen und Übernehmen selbst steuern (z. B. bei `blur` oder über „Fertig“).
- Nach dem Schließen den Godot-Fokus von Knöpfen nehmen, sonst löst `Space` den zuletzt fokussierten Knopf erneut aus.
- `font-size:16px` am Feld, damit iOS beim Fokus nicht zoomt.
- Die Warnung zu `virtual_keyboard_get_height` nicht pro Bild abfragen, wenn kein Gerät mit Bildschirmtastatur vorliegt.

## Anhang

Screenshots (2026-12-19, Chromium 390×844): `p6-chromium-input-schritt2-feld-offen.png`, `-schritt4-canvas-tipp.png`, `-schritt6-tasten.png`, dieselben drei für `textarea`, `p6-chromium-lineedit-schritt8.png`. Konsolenzeilen: `p6-chromium-konsole-2026-12-19.txt`.
