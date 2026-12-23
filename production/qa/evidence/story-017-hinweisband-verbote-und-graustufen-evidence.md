# Evidence: Story 017, Hinweisband, Verbote und Graustufen

> **Story**: `production/epics/zeitraffer/story-017-hinweisband-verbote-und-graustufen.md` (Visual/Feel)
> **GDD**: `design/gdd/zeitraffer-rueckkehr-logbuch.md` (Regel 20, UI Requirements "Verbote", AC-27, AC-33, AC-36)
> **Engine**: Godot 4.7.2 (`.godot-sdk/Godot_v4.7.2-stable_linux.x86_64`)
> **Datum**: 2026-12-22
> **Status**: Bilder vom Nutzer abgenommen am 2026-12-23

## Belege

| Datei | Inhalt |
|---|---|
| `story-017-hinweisband-verbote-und-graustufen/zr-nicht-gesichert.png` | Rückkehr-Halbblatt (Satz `ac54`, links) und Logbuch (Satz "alle", rechts), je 390 x 844, mit dem unveränderten Hinweisband "Nicht gesichert" von 17 obenauf |
| `story-017-hinweisband-verbote-und-graustufen/zr-graustufen.png` | drei Ansichten ohne Band in Graustufen (Luminanz nach Rec. 709, per `Image` in der Belegszene): Halbblatt, Logbuch ans Ende gescrollt, Logbuch am Anfang mit dem Hinweis (drei Punkte) |

Erzeugt mit der Belegszene `tests/web/zeitraffer_beleg_017_szene.tscn`:

```
.godot-sdk/Godot_v4.7.2-stable_linux.x86_64 --path . --resolution 390x844 --write-movie <tmp>/f.png --fixed-fps 30 --quit-after 60 res://tests/web/zeitraffer_beleg_017_szene.tscn -- --satz=nicht_gesichert|graustufen --ziel=<pfad.png>
```

## AC-27: "Nicht gesichert" nur im Hinweisband

- Das Band zeichnet `src/anzeige/oberflaeche/hinweisband.gd` (System 17, EO Regel 21). Es wird unverändert benutzt. Der Zeitraffer bekommt keinen eigenen Schalter, denn nach ADR-0007 §2 zeigt er keine eigene Meldung.
- Platz: Das Band endet bei `safe_o + treffer_hoehe` = 47 + 44 = 91 dp. Das Logbuch beginnt bei `logbuch.oberkante` = 91 dp. Das Halbblatt beginnt bei Höchsthöhe (45 %) bei 464 dp. Die Flächen überlappen nicht.
- Kopf: Über Titel und Unterzeile liegen nur `Kopf` und `Unterzeile`. Sie haben keine Kinder (also keine Pille) und stehen in Knochenweiß oder Knochenweiß zwei (also kein Zinnober). Kein Label der Blätter enthält "gesichert".
- Test: `tests/unit/zeitraffer/hinweisband_platz_test.gd` (6 Fälle, grün).
- Echter Host (2026-12-22, Web-Testbau, Szene `einstieg_produkt`, Playwright, 390 x 844): Das Band bleibt über Halbblatt und Logbuch sichtbar, ohne Überdeckung. Die Köpfe zeigen keine Pille und kein Zinnober. Belege im Unterordner: `zr-017-ac27-host-halbblatt-nicht-gesichert-web.png` und `zr-017-ac27-host-logbuch-nicht-gesichert-web.png`.
- Herstellung: Die Abwesenheit entsteht durch eine verschobene `Date`-Uhr im Browser. „Nicht gesichert“ entsteht durch einen `UnknownError` beim Schreiben in die IndexedDB `otd_spielstand`. Das Logbuch ist über das Kontor geöffnet, nicht durch Hochziehen.
- Neu aufgenommen am 2026-12-23 nach TD-004 (65aab594): Die Pille liegt bei 47 bis 79 dp statt 53 bis 85. Web-Bau „Spieler“ aus diesem Stand, Playwright, 390 x 844. Das Schreiben in die IndexedDB scheitert hier erst nach dem Laden. Die Bilder `zr-nicht-gesichert.png` und `zr-nicht-gesichert-web.png` zeigen noch die alte Lage.

## AC-33: Verbote

- Test: `tests/unit/zeitraffer/verbote_test.gd` (6 Fälle, grün). Verbotsliste in `tests/fixtures/zeitraffer/verbote_017.gd`: Prozent, Tageszähler, Quote, Serie.
- Geprüft werden alle Textwerte aus `zeitraffer_bild.json` und `zeitraffer_eingabe.json`, die gebauten Label- und Button-Texte von Halbblatt und Logbuch (10 Besuche, Logbuch in "Alle" und "Neu") sowie die fertig gesetzten Texte von Lauf und Aufholen (Gesamtzeit, Aufholen-Pille, Lauf-Satz bei 5 min, 3 h, 2 und 20 Tagen).
- Selbstprüfung: Die Muster treffen verbotene Beispiele und lassen Dauer ("{n} Tage"), Menge ("{n} Fenster") und zwei Weltzeiten ("Do 22:00 von Sa 09:00") durch.
- Gegenprobe: Mit `"zr.weiter": "Weiter 100 %"` wurde `test_json_texte_ohne_verbote` rot (Exit-Code 100). Danach wurde die Datei zurückgesetzt.
- Einschränkung: Lauf und Aufholen zeichnen per `draw_string`. Für sie sind die Texte geprüft, aber nicht die Bildpixel.

## AC-36: Glyphen in Graustufen

- Test: `tests/unit/zeitraffer/glyphen_form_test.gd` (3 Fälle, grün). Die vier Eintragsarten haben vier verschiedene Formarten: Hinweis drei Punkte, Abrechnung offener Bogen, Ereignis offener Winkel, KI gefüllte halbe Scheibe. Die Stützpunkte unterscheiden sich paarweise. Abrechnung, Ereignis und KI stehen im Logbuch in derselben Farbe, sie unterscheiden sich also nur über die Form.
- Dafür liefert `LogbuchBlatt.GlyphenFeld.form()` die Geometrie, und `_draw` nutzt sie. Der Bogen ist jetzt eine Polylinie über dieselben 16 Stützpunkte wie zuvor `draw_arc(…, PI, TAU, 16, …)`. Ein pixelgenauer Vergleich mit dem alten Bild wurde nicht gemacht.
- Abweichungen im Beleg:
  - Die Story sieht die Graustufen-Aufnahme per Playwright mit CSS-Filter vor. Laut Auftrag ist sie ohne Playwright entstanden, per `Image` in der Belegszene.
  - Das Logbuch öffnet am Ende (Regel 16). Damit alle vier Glyphen im Bild stehen, zeigt der Beleg es ein zweites Mal an den Anfang gescrollt. Das Halbblatt hat keine Glyphenspalte.
  - Die Belege liegen im Unterordner der Story und nicht direkt unter `production/qa/evidence/`.
- Hinweis für die Abnahme: Bei 14 dp wirkt die halbe Scheibe (KI) wie ein flacher Balken. Sie ist unterscheidbar, aber klein.

## Sign-off (Lead)

| Feld | Eintrag |
|---|---|
| Lead | Nutzer |
| Datum | 2026-12-23 |
| AC-36 Glyphen ohne Farbe unterscheidbar (ja/nein) | ja, alle vier Zeichen |
| AC-27 Band sichtbar, Kopf ohne Pille und Zinnober (ja/nein) | ja |
| Anmerkungen | siehe unten |
| Status | Bilder abgenommen |

Vorgelegt wurde [bildabnahme-017-band-graustufen.png](story-017-hinweisband-verbote-und-graustufen/bildabnahme-017-band-graustufen.png):
vier Bilder aus dem Spiel im Browser. Frage: „Ist das Band gut zu sehen, und erkennst du die drei Zeichen auch ohne Farbe
auseinander?“ Der Nutzer stimmte der Bildabnahme zu (Antwort auf fünf vorgelegte Punkte: „ja, alle 5“, übermittelt vom
Koordinator).

Die Bilder zeigen Ereignis, Konkurrenz und Abrechnung. Das vierte Zeichen (Hinweis, drei Punkte) war nicht dabei.

Dafür wurde danach [zr-graustufen.png](story-017-hinweisband-verbote-und-graustufen/zr-graustufen.png) aus der Belegszene
vorgelegt. Frage: „Sind die drei Punkte als viertes Logbuch-Zeichen in Ordnung?“ Antwort des Nutzers vom 2026-12-23: „Ja,
passt“ (übermittelt vom Koordinator). Damit ist AC-36 abgenommen.
