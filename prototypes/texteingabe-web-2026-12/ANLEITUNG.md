# PROTOTYPE - NOT FOR PRODUCTION

# Anleitung Spike P6 (Texteingabe im Web-Build)

## Bauen

`export_presets.beispiel.cfg` ist in `godot/` als `export_presets.cfg` abgelegt (die Datei steht in `.gitignore`; bei Verlust die Beispieldatei kopieren).

```bash
cd prototypes/texteingabe-web-2026-12/godot
G=../../../.godot-sdk/Godot_v4.7.2-stable_linux.x86_64
timeout 300 $G --headless --path . --export-release "HtmlFeld" <ordner-1>/index.html   # experimental_virtual_keyboard=false
timeout 300 $G --headless --path . --export-release "LineEdit" <ordner-2>/index.html   # experimental_virtual_keyboard=true
```

Ausliefern mit einem beliebigen statischen Server. Auf dem iPhone braucht der Build HTTPS (siehe `docs/engine-reference/godot/modules/web-export.md`,
Abschnitt Secure context); der Server aus `prototypes/host-visibilitychange-2026-12/server.py` (HTTP und HTTPS) liefert jeden Ordner aus.

## URL-Parameter

- `modus=html` (Standard): Die Knöpfe öffnen und schließen ein HTML-Feld über dem Canvas. In einem Build mit `experimental_virtual_keyboard=false` (Ordner `HtmlFeld`).
- `modus=lineedit`: Ein Godot-`LineEdit` an derselben Stelle; die Knöpfe geben ihm Fokus oder nehmen ihn. In einem Build mit `experimental_virtual_keyboard=true` (Ordner `LineEdit`).
- `typ=input` (Standard) oder `typ=textarea`: Art des HTML-Felds (nur `modus=html`).

Beispiele: `index.html?modus=html`, `index.html?modus=html&typ=textarea`, `index.html?modus=lineedit`.

## Oberfläche (Godot-Koordinaten = CSS-Pixel bei 390×844)

| Element | Rechteck x, y, Breite × Höhe | Mitte |
|---|---|---|
| Knopf „Feld öffnen“ | 10, 130, 180×48 | 100, 154 |
| Knopf „Feld schließen“ | 200, 130, 180×48 | 290, 154 |
| Feldplatz (HTML-Feld oder LineEdit) | 20, 240, 350×44 | 195, 262 |
| Canvas-Tippfläche (grau) | 10, 600, 370×200 | 195, 700 |

## Konsolenzeilen (alle mit Präfix `SPIKE13 `)

| Zeile | Bedeutung |
|---|---|
| `start ua=… dpr=… canvas=…  standalone=…` | Gerät, Pixeldichte, Canvasrechteck, Home-Screen-App ja/nein |
| `tastatur_hoehe=<n> grund=<start\|nach_oeffnen\|vv_resize\|vv_scroll> inner=<b>x<h> vv=<b>x<h> offsetTop=… scale=…` | `window.innerHeight − visualViewport.height − visualViewport.offsetTop` (roh, auch negativ) |
| `godot_start modus=… typ=… web=…` | Godot ist gestartet, Modus aus der URL |
| `knopf_oeffnen modus=…`, `knopf_schliessen modus=…` | Knopf angekommen |
| `feld_offen typ=… autocapitalize=words autocorrect=off spellcheck=false aktiv=INPUT` | HTML-Feld angelegt und fokussiert |
| `eingabe typ=… wert="…" len=<n> codepoints=U+… inputType=… data=…` | `input`-Ereignis des HTML-Felds; Umlaute, `’` (U+2019), Einfügen (`inputType=insertFromPaste`), Diktat (`insertFromDictation` oder `insertText`) |
| `composition_start`, `composition_ende data=…`, `einfuegen len=<n>` | IME, Diktat, Einfügen |
| `feld_fokus aktiv=…`, `feld_blur im_dom=…`, `feld_blur_nach_200ms im_dom=… aktiv=…` | Fokusverlust des Felds und Zustand 200 ms danach |
| `canvas_tipp art=<maus\|touch> pos=x,y feld_im_dom=<true\|false>`, `canvas_tipp_nach_300ms feld_im_dom=… aktiv=…` | Tipp auf die graue Fläche: Blieb das Feld im DOM? |
| `feld_geschlossen wert="…" aktiv=CANVAS` | Feld entfernt und `canvas.focus()` gerufen; `aktiv=CANVAS` heißt, der Fokus liegt wieder am Canvas |
| `taste n=<n> keycode=… phys=… unicode=… text="…"` | Eine Taste ist bei Godot angekommen (`_input`) |
| `lineedit_fokus_an`, `lineedit_fokus_aus`, `lineedit_text wert="…" len=… codepoints=U+…` | Gegenprobe `LineEdit` |
| `virtual_keyboard_get_height=<n>` | `DisplayServer.virtual_keyboard_get_height()`, nur bei Änderung |

Das Statuslabel oben zeigt `tastatur_hoehe`, `virtual_keyboard_get_height` und den Feldwert, damit ein Screenshot den Wert enthält (AC-2).

## Ablauf Chromium (390×844, Playwright)

Chromium meldet keine Bildschirmtastatur; `tastatur_hoehe` bleibt dort 0, und `visualViewport` ändert sich nur durch `setViewportSize`. Geprüft wird der Fokuspfad, nicht die Tastaturhöhe.

1. `<ordner-1>/index.html?modus=html` öffnen, warten bis `SPIKE13 godot_start` erscheint. Erwartet: `start …` und `tastatur_hoehe=0 grund=start`.
2. Klick auf (100, 154), dann `SPIKE13 feld_offen … autocapitalize=words autocorrect=off spellcheck=false aktiv=INPUT`.
3. Eingaben mit `page.keyboard.type`: `Ärger Öl Übung ß`, danach `’` (U+2019), dann Einfügen von 30 Zeichen (Zwischenablage setzen, `Control+V`). Je Eingabe eine Zeile `eingabe …` mit den Codepoints.
4. Klick auf (195, 700) (Tippfläche). Erwartet: `feld_blur`, `canvas_tipp … feld_im_dom=…`, `canvas_tipp_nach_300ms … feld_im_dom=…`. Der Wert von `feld_im_dom` ist der Befund zu „schließt ein Tipp aufs Canvas das Feld ungewollt“.
5. Klick auf (195, 262), dann (290, 154) („Feld schließen“). Erwartet: `feld_geschlossen wert=… aktiv=CANVAS`.
6. Tasten `Space`, `Escape`, `a` drücken. Erwartet: je eine Zeile `taste n=…` (P10: Tasten kommen nach dem Schließen bei Godot an).
7. Wiederholen mit `typ=textarea`.
8. Gegenprobe: `<ordner-2>/index.html?modus=lineedit`. Klick auf (195, 262) oder (100, 154), `Ärger’` tippen. Erwartet: `lineedit_fokus_an`, `lineedit_text …`, `virtual_keyboard_get_height=0`. Danach Klick auf (195, 700): `lineedit_fokus_aus`.
9. Screenshot je Schritt 2, 4, 6 und 8 (Statuslabel sichtbar).

Gerätelauf iPhone und Android: Nutzervorgabe „nicht gemessen, vom Nutzer am 2026-12-15 als erfolgreich angenommen“.
