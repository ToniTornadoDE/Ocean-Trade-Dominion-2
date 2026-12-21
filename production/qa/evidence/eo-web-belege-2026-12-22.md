# Beleg: Web-Aufnahmen der Entscheidungs-Oberfläche (EO-Stories 015, 016, 029, 030)

Stand: 2026-12-22. Aufgenommen mit dem Playwright-Plugin (`playwright@claude-plugins-official`) in Chromium, Viewport 390 × 844 (CSS-Pixel).

## Aufbau

- Belegszenen `tests/web/hafen_panel_szene.tscn`, `tests/web/ergebniskarten_szene.tscn`, `tests/web/grundsaetze_blatt_szene.tscn`. Im Testgerüst (`tests/web/testgeruest_web.gd`) erreichbar über `?szene=eo_hafen_panel&satz=…`, `?szene=eo_ergebniskarten&satz=…` und `?szene=eo_grundsaetze`. Im Web-Build lesen die Szenen den Satz aus der URL statt aus der Kommandozeile und beenden sich nicht.
- Export: Preset „Testbau“ mit `--export-release "Testbau" <Scratchpad>/eo-web/index.html`. Für den Lauf waren im Preset vorübergehend `assets/data/darstellung/*.json` aufgenommen und `tests/unit/*` nicht ausgeschlossen, weil die Szenen Fixtures aus `tests/unit/entscheidungs_oberflaeche/fixtures/` laden. `export_presets.cfg` ist danach unverändert wiederhergestellt.
- Server: `python3 -m http.server` auf 127.0.0.1, danach gezielt per PID beendet.

## Ergebnis

| Bild | Story | Befund |
|---|---|---|
| `story-016-hafen-panel/eg-hafen-panel.png` | 016 | Engpass-Lagen lesbar (Kais, Kai-Last, Warten auf Kai, Feeder-Vorrang, Stau, Umsteiger). **Fehler:** Die Aufteilungszeile „eigen / Welt / fremd“ bricht Zeichen für Zeichen senkrecht um. |
| `story-016-hafen-panel/fn-hafen-panel.png`, `fn-hafen-fuss-vor.png`, `fn-hafen-fuss-nach.png` | 016 | Fracht-Lagen lesbar; derselbe Umbruchfehler in der Aufteilungszeile. |
| `story-029-ergebniskarte-inhalt-und-pille/nw-ergebniskarten-web.png` | 029 | Pillen (Plus · groß gefüllt, Minus · mittel und kaum Wirkung umrandet), Vergleichswort, Inhaltssatz, Fensterhinweis und Geldzeile lesbar, nichts abgeschnitten. |
| `story-030-ergebniskarte-zusaetze/nw-zusaetze-web.png` | 030 | Zusätze „aufgelöst“ und „Fenster 48 h“ lesbar, nichts abgeschnitten. |
| `story-015-grundsaetze-blatt/eg-grundsaetze-blatt-web.png` | 015 | **Fehler:** Titelzeile und Kopfzeilen überlagern die Reiter; die Zeile „Feste Regeln: …“ läuft rechts aus dem Bild (offener Punkt `liste_min()`-Lücke). Wahlfelder und Knopf „Grundsatz setzen“ lesbar. |

Prüfsummen: `stamp-web.txt` je Ordner (`.claude/scripts/review-receipts.sh hash`).

## Grenzen

- Schematische Belegszenen, nicht die eingehängte Oberfläche im Host. Aufnahmen von `eo-ruhe`, `eo-brennpunkt`, `eo-querformat`, `eo-klein` (Story 023) fehlen; dafür braucht der Web-Build eine Startwelt mit Host.
- Die Szenen sind länger als 844 px: Das Hafen-Panel `eg` ist unten abgeschnitten (Canvas, keine Seitenaufnahme möglich).
- Kein Gerätelauf.

## Nachtrag 2026-12-22 (nach den Fixes)

- `story-016-hafen-panel/fn-hafen-panel.png` neu aufgenommen nach 7ca36318: Die Aufteilungszeile steht jetzt einzeilig („eigen 120 · Welt 240 · fremd 50“), der Balken ist sichtbar. `eg-…`, `fn-hafen-fuss-vor/-nach` zeigen noch den alten Stand und werden mit dem nächsten Web-Build ersetzt.
- `story-015-grundsaetze-blatt/eg-grundsaetze-blatt-web.png` neu aufgenommen nach 43b23716 und dem Umbruch-Fix der Belegszene: Die Reiter liegen tiefer, die Kopfzeilen laufen nicht mehr rechts aus dem Bild. **Rest:** „Feste Regeln: …“ bricht bei 390 px auf zwei Zeilen um, die Geometrie reserviert aber eine Lesezeile je logischer Kopfzeile (18 dp); die zweite Zeile berührt die Reiter noch. Offen: Zeilenzahl nach Umbruch in `GrundsaetzeBlatt.sheet_zu` einrechnen.

## Nachtrag 2 (nach 8d951021)

- Story 016: alle vier Bilder neu aufgenommen; die Aufteilungszeile steht überall einzeilig, nichts bricht senkrecht um.
- Story 015: Die Belegszene misst die Kopfzeilen mit `GrundsaetzeBlatt.umbruch_zeilen` (Schrift 13 px wie `groesse_klein`) und übergibt die Zeilenzahlen an `sheet_zu` und `reiter_flaechen`. Der umgebrochene Kopf überdeckt die Reiter nicht mehr und läuft nicht aus dem Bild. **Rest:** zwischen der letzten Kopfzeile und den Reitern bleibt kein Abstand (knapp anliegend); einen echten Kopf-Zeichenknoten des Blatts in der Oberfläche gibt es noch nicht.
