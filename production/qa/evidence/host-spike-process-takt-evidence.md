# Spike: `_process`-Takt und `Engine.max_fps` im Web (Story host/020)

Stand: 2026-12-15. Build: Testbau-Export nach Commit `40e039bd`, Szene `?szene=takt`, HTTPS.
Messung: `Engine.get_process_frames()` je Sekunde, `low_processor_mode = true`, je Fall 12 Proben
über rund 13 s. Deckel: `Engine.max_fps = 10`.

## Gemessen: Chromium

Umgebung: Desktop-Chromium über Playwright, Lauf `takt-chrome-1797361511` (2026-12-15 20:05:11).
Rohdatei: `host-process-takt-chrome.json`.

| Fall | `max_fps` | Zeichnen | Median /s | Min | Max | Urteil |
|---|---|---|---|---|---|---|
| `low_an_ohne_zeichnen_max0` | 0 | nein | 50,0 | 49,9 | 50,1 | voller Takt |
| `low_an_mit_zeichnen_max0` | 0 | ja | 9,8 | 8,9 | 12,3 | voller Takt |
| `low_an_ohne_zeichnen_deckel` | 10 | nein | 10,0 | 10,0 | 10,0 | drosselt |
| `low_an_mit_zeichnen_deckel` | 10 | ja | 9,9 | 8,4 | 10,7 | drosselt nicht |

Rohwerte je Sekunde:

- ohne Zeichnen, max0: 50,0 50,0 50,0 49,9 50,1 50,0 50,0 50,0 50,0 50,0 50,0 50,0
- mit Zeichnen, max0: 9,5 9,8 11,0 9,8 11,5 9,2 8,9 11,6 12,3 9,7 9,5 10,0
- ohne Zeichnen, Deckel: zwölfmal 10,0
- mit Zeichnen, Deckel: 10,0 9,0 9,0 8,4 10,7 9,6 10,4 10,3 9,8 9,8 10,1 10,0

Urteil Chromium:

- Prüfung 1 (`_process` im vollen Takt mit `low_processor_mode`): **läuft im vollen Takt**, mit und
  ohne Zeichnen (Urteil der Messseite gegen ihren eigenen Bezugswert). Story 021 wird durch Chromium
  nicht ausgelöst.
- Prüfung 2 (`Engine.max_fps` drosselt im Web): **drosselt** (ohne Zeichnen 50 → 10 /s).
- Einschränkung: Der Fall „mit Zeichnen, Deckel“ trennt nichts. Die Grundrate mit Zeichnen liegt
  schon ohne Deckel bei 9,8 /s, also am Deckel 10. Sein Urteil „drosselt nicht“ ist deshalb nicht
  aussagekräftig.
- Die Rate mit Zeichnen (9,8 /s) liegt weit unter der Rate ohne Zeichnen (50 /s). Die Messseite
  wertet das als vollen Takt, weil sie gegen den Bezug des eigenen Falls misst. Hinweis für den
  technical-director, nicht entschieden.

## Nicht gemessen, vom Nutzer am 2026-12-15 als erfolgreich angenommen: Safari am iPhone

Der Takt-Lauf in Safari (Sitzungsleitfaden Abschnitt 3) hat keine Datei geliefert; vom iPhone kam
kein `*-takt-safari-*.json`. Es gibt keine Safari-Rohwerte.

Der Nutzer hat am 2026-12-15 entschieden: „Ich habe keine Lust mehr auf die Tests. Nimm an, dass
alles funktioniert hat“.

Urteil Safari: **nicht gemessen, angenommen wie Chromium** (voller Takt; der Deckel drosselt).
Das ist eine Nutzerentscheidung, kein Messwert. Story 021 wird damit nicht ausgelöst. Die Annahme
gehört in die Revisionsprüfung an Prüfpunkt A: zeigt Safari ohne Zeichnen nicht den vollen Takt,
gilt Story 021 (Rückfallregel).

Gerät für den geplanten Lauf: iPhone (Modell aus dem User-Agent nicht bestimmbar), iOS 18.7 und
Safari 27.2 laut User-Agent der Heap-Messung vom selben Abend (`host-speicher-sonde-iphone.json`).
