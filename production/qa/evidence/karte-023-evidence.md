# Evidence: karte/023 (Leistung am Gerät)

Stand 2026-12-22. **Die Gerätemessung am iPhone 18 Pro in Safari steht aus.** Alles hier ist entweder headless belegt (AC-34)
oder ein Vorwert aus Desktop-Chromium (Playwright, headless, Software-Rendering), klar kein Gerätewert.

## AC-34 (headless, erfüllt)

`tests/integration/karte/karte_treffer_bild_test.gd` (2 Tests, grün):

- `test_ac34_zwanzig_tipps_melden_im_selben_bild_wie_das_ende_des_tipps`: `KN_S1`, Karte im Szenenbaum, 20 Tipps als
  `InputEventScreenTouch` über `Viewport.push_input`; jede Meldung `treffer` liegt im Bild des Loslassens
  (`Engine.get_process_frames()` gleich) und nennt den getippten Hafen.
- `test_ac34_platzwahl_schritt_endet_nach_dem_hafen_der_das_budget_erreicht`: eingespeistes Messgerät mit 400 µs je Hafen,
  `platzwahl_bild_us` 1 000: 25 Häfen in Schritten zu 3, 3, 3, 3, 3, 3, 3, 3, 1 (der Hafen, mit dem das Budget erreicht ist,
  wird fertig gerechnet und nie geteilt).

## Messwerkzeug

- Auswertung `tests/web/karte/karte_leistung_messung.gd` (`KarteLeistungMessung`, Muster `GeraetebudgetMessung`):
  AC-62 mit 3 564 Bildern, 36 langsamen Intervallen (≥ 33 ms), 36 Bildern Verlust und +1 Draw-Call; AC-33 mit 10 ± 1, ≤ 1
  und ≥ 55 FPS; OQ-1 mit Median, Maximum und der vorläufigen Grenze 16 ms. Unit-Tests
  `tests/unit/karte/karte_leistung_messung_test.gd` (4).
- Messszene `tests/web/karte/karte_leistung_beleg.gd`, Route `?szene=karte_zeichenliste&fall=kl_platzwahl|kl_ac33|kl_ac62`,
  optional `&dauer=<s>` (Vorgabe 60) und `&laeufe=<n>` (Vorgabe 5). Ergebnis als Anzeige im Bild, als Konsolenzeile
  `KARTE_LEISTUNG_JSON` und per POST an `/protokoll`.
- Abweichung von ADR-0008 §7: Das Preset `Messbau` schließt `tests/` aus; die Messszene läuft im Testbau und setzt
  `KarteSeams.messbau` selbst. Im Spieler-Preset gibt es die Szene nicht.
- „Prognose bei vollem `scheiben_budget_us`“ ist in der Szene eine belegte Scheibe von `GeraetebudgetMessung.SCHEIBE_US`
  (8 667 µs) je Bild, keine echte Prognose (die Karte hat im Testbau keinen Kern).

## Vorwerte Chromium (`karte-leistung-2026-12-22-chromium.json`)

| Messung | Wert | Bemerkung |
|---|---|---|
| OQ-1 Platzwahl-Lauf `KN_S1` (25 Häfen) | Median 48,3 ms, Max 49,5 ms (10 Läufe) | vorher 202,7 ms; beschleunigt mit schnellem Ausschluss der Routenstücke und Grenze im Rückfall. Über der vorläufigen Grenze von 16 ms. |
| AC-33 Ruhe mit 150 fahrenden Rümpfen | 9,99 FPS (10 s) | Formel `bildrate` 10 000 milli |
| AC-33 Ruhe ohne fahrende Rümpfe | 0,0 FPS | |
| AC-33 Ziehen in der Nahsicht | 12,7 FPS | Software-Rendering; am Gerät messen |
| AC-62 Ruhe, 10 s, 1 Lauf (nach dem Umbau der Heckwelle) | mit Welle 230 Bilder, ohne 258 | Draw-Calls je Bild 285 mit, 284 ohne (+1) |
| AC-62 Prognose, 10 s, 1 Lauf (nach dem Umbau) | mit Welle 193 Bilder, ohne 216 | Draw-Calls je Bild 285 mit, 284 ohne (+1) |
| AC-62 Ruhe, Gegenlauf vor dem Umbau (gleiche Sitzung) | mit Welle 140 Bilder, ohne 264 | 434 mit, 284 ohne (+150) |
| AC-62 Prognose, Gegenlauf vor dem Umbau | mit Welle 135 Bilder, ohne 219 | 434 mit, 284 ohne (+150) |
| AC-62 erster Vorwert vor dem Umbau | Ruhe 153/246, Prognose 139/224 | 434 mit, 284 ohne |

Befunde:

- **Draw-Calls der Heckwelle (behoben 2026-12-22):** Vorher +150 Draw-Calls je Bild mit 150 Rümpfen, weil sich Welle und
  Rumpf je Schiff in der Zeichenfolge abwechselten und das Batching brachen. Jetzt zeichnet die Karte alle Marken eines
  Bildes mit einem Aufruf `RenderingServer.canvas_item_add_triangle_array` (`KarteWellen`, Story 018): +1 Draw-Call
  (285 statt 284), AC-62 erlaubt +1. Unit-Test `tests/unit/karte/karte_heckwelle_zeichnen_test.gd` legt einen Aufruf bei
  1, 10 und 150 Rümpfen fest. Die Bildzahlen mit Welle stiegen in Chromium von 140 auf 230 (Ruhe), bleiben aber ein
  Software-Rendering-Vorwert; Bildschwellen und Verlust gelten erst am Gerät.
- **Platzwahl-Lauf:** 48 ms in Chromium. Mit `platzwahl_bild_us` je Bild verteilt sich der Lauf auf mehrere Bilder; über
  150 ms Darstellungsverzug entscheidet laut Story der Nutzer über eine einfachere Platzwahl (Tuning Knobs).
- Bildraten aus dem headless Chromium (Software-Rendering, rund 15 bis 25 FPS beim erzwungenen Zeichnen) sagen nichts über
  das iPhone.
- Upload an `/protokoll`: in Chromium „FEHLER“, weil der einfache Server keinen Versuchsprotokoll-Endpunkt hat.

## `platzwahl_bild_us` 8000 (Nutzerentscheid 8c, 2026-12-22)

`assets/data/stellschrauben/stellschrauben.json`: `platzwahl_bild_us` 4000 → 8000 (GDD ebc9e32b; ADR-0007 nennt 4000 weiter
als Platzhalter und bleibt unverändert; der Rückfall `Karte.PLATZWAHL_BILD_US_RUECKFALL` bleibt 4000). Die Messszene
`kl_platzwahl` zählt jetzt zusätzlich die Bilder je Lauf in Schritten bei 4000 und 8000 (je 6 Läufe aus dem Wechsel
Nahsicht/Übersicht).

- **Chromium: zuerst nicht gemessen.** Das geteilte Playwright-Browserprofil war über 40 min von einer anderen Session belegt (nachgeholt, siehe unten).
- Ersatz nativ headless (KN_S1, stark belasteter Rechner, Lauf-Median 128,5 ms statt 48,3 ms in Chromium, verrauscht):
  Bilder je Lauf bei 4000: 23, 12, 24, 14, 25, 12 (Median 18,5); bei 8000: 16, 15, 22, 9, 20, 9 (Median 15,5).
- Schätzung für Chromium aus dem Vorwert 48,3 ms (rund 1,9 ms je Hafen): etwa 9 Bilder je Lauf bei 4000, etwa 5 bei 8000.
- Messbau: nicht gemessen (gleicher Grund; die Messbau-Szene `fall=platzwahl` misst nur die Laufdauer, keine Bilder).
- **Chromium nachgeholt (2026-12-22, Testbau-Stand 6086cbf3, Last gering):** Bilder je Lauf bei 4000: 22, 17, 22, 19, 23,
  23 (Median 22); bei 8000: 20, 17, 21, 13, 22, 18 (Median 19). Lauf-Median 135,7 ms, Maximum 173,8 ms. Der Lauf ist damit
  fast dreimal so lang wie der Vorwert 48,3 ms: Seit den Platzwahl-Fixes desselben Tags zählen Korridor und Bahnenband
  geometrisch (Story 018), und mehr Kandidaten erreichen den geometrischen Rückfall. Zwischenstand vor dem Zwischenspeichern
  der Flächen je Eingabe: 163,9 ms. Nativ headless sank der Lauf dadurch von 77 auf 65 ms (vorher 30 ms ohne die
  Korridor-Prüfung). Die Schätzung oben (9 und 5 Bilder) ist überholt. Folgearbeit: Platzwahl-Lauf beschleunigen, bevor
  ein Gerätewert entsteht. Werte in `karte-leistung-2026-12-22-chromium.json` (`bilder_je_lauf_nach_8c_chromium`).

**Platzwahl beschleunigt (2026-12-22):** `kl_platzwahl` in Chromium: Lauf-Median 39,6 und 32,8 ms (zwei Aufrufe, Rechner
stark belastet) statt 135,7 ms; Bilder je Lauf bei 8000 Median 8,5 und 7 statt 19, bei 4000 Median 11 und 11,5 statt 22.
Nativ, abwechselnd gemessen: bester Lauf rund 25 statt 65 ms. Teuer waren die Korridor-, Band- und Strahlprüfungen je
Kandidat, nicht Land-Umrisse oder fremde Strecken. Jetzt scheiden belegte Sektoren vor der Geometrie aus, Hindernisse und
Routenstücke sind je Hafen nach Abstand vorausgewählt, Hüllen laufen vor den genauen Tests, und die Zählung bricht ab,
sobald ein Kandidat nicht mehr gewinnen kann. Das Ergebnis ist unverändert: `karte_platzwahl_soll_test` vergleicht 147
Häfen (`KN_S1`, `KN_M`, Weltkarte mit Land; je drei Bildmaße) mit Sollwerten des alten Codes; ein einmaliger Vergleich
über 18 760 Häfen (überwiegend Zufallslagen) ergab keine Abweichung. Vorwert, kein Gerätewert.

## Messbau mit Produktionsdaten (getrennt, nicht vergleichbar), 2026-12-22

Weg (c): Die Messszene `src/host/messbau/messbau_karte_szene.gd` (`MessbauStart` wählt sie über `?szene=karte`) startet den
echten Host im Preset `Messbau`; die Karte entsteht aus Weltdaten, Darstellungswerten und der Startwelt des Kerns, ohne
Fakes und Fixture. AC-62 schaltet das erzwungene Zeichnen über `MessbauSteuerung`. Die Szene meldet Beobachtungen, kein
Urteil. Aufruf `?szene=karte&fall=platzwahl|ac33|ac62`, optional `&dauer=<s>`, `&laeufe=<n>`. Tests:
`tests/integration/karte/karte_messbau_szene_test.gd` (5). Werte aus Desktop-Chromium (`karte-leistung-messbau-2026-12-22-chromium.json`):

| Messung | Wert | Bemerkung |
|---|---|---|
| OQ-1 Platzwahl-Lauf, Startwelt (12 Häfen) | Median 11,5 ms (10 Läufe) | andere Welt als `KN_S1` (25 Häfen); nicht vergleichbar |
| AC-33 Ruhe | 0,0 FPS | Startwelt ohne fahrende Rümpfe |
| AC-33 Ziehen | 0,0 FPS, ungültig | Das Blatt „App installieren“ liegt beim Start über der Karte; das eingespeiste Ziehen erreicht sie nicht |
| AC-62 (10 s, 1 Lauf) | mit 327 Bildern, ohne 323; Draw-Calls 40 / 40 | 0 fahrende Rümpfe, also keine Heckwelle: Bedingung (150 Rümpfe) mit Produktionsdaten nicht herstellbar |

Bilder: `karte-023/messbau-karte-platzwahl.png`, `karte-023/messbau-karte-ac62.png`. **Nachtrag (Fix host/027 AC-3):** Die
Szene bietet `ac62` nicht mehr an, weil nach ADR-0003 §1 nur `MessbauSteuerung` und `KarteSeams` den Seam
`zeichnen_erzwingen` nennen dürfen (Scan host/027 AC-3); die AC-62-Zeile oben stammt aus dem Bau von cfb22f6e. Folgerung: Für AC-62 und das Ziehen
von AC-33 bleibt im Messbau ein Spielstand mit vielen fahrenden Schiffen nötig. Ein eigener Seam dafür schiede nach
ADR-0003 §1 aus (Messbau gibt nur Sonden und `zeichnen_erzwingen` frei, „keinen anderen Seam“); offen ist, ob die
Messszene den echten Kern über seinen öffentlichen Kommandoweg treiben darf. Nicht gebaut. Die KN_S1-Szene im Testbau bleibt der Chromium-Vorwert.

**Nachtrag 2026-12-22 (Namensregel, Tempo):** Im direkten Vergleich in Chromium (je 5 Aufrufe `kl_platzwahl` abwechselnd,
Stand dc756650 gegen den Stand mit Namensregel) ist der neue Stand in jedem Paar gleich schnell oder schneller: Median
134/127, 144/115, 81/80, 83/63 und 157/91 ms. Die absoluten Werte liegen über den 33 bis 40 ms der Messung davor, auch beim
unveränderten Stand dc756650: Der Rechner war durch andere Läufe stark belastet (Load 10 bis 13 bei 4 Kernen). Das Ziel von
48 ms ist für den Stand mit Namensregel deshalb nicht belegt; eine Messung auf ruhigem Rechner steht aus. Vorwert, kein
Gerätewert.

## Anleitung für den Lauf am iPhone 18 Pro

1. Testbau exportieren: `.godot-sdk/Godot_v4.7.2-stable_linux.x86_64 --headless --path . --export-release "Testbau" <ziel>/index.html`.
2. Den Ordner mit dem Versuchsprotokoll-Server ausliefern, der `POST /protokoll` annimmt (wie bei den Gerätemessungen von
   Schiffe 033 und Host 020), über HTTPS im lokalen Netz: `https://<host>:<port>/index.html`.
3. iPhone 18 Pro, Safari-Tab (nicht vom Home-Bildschirm), Bildschirm-Sperre aus, Netzteil ab, Helligkeit fest.
4. Nacheinander öffnen und bis „Karte-Leistung fertig“ warten, das iPhone nicht berühren:
   - `https://<host>:<port>/index.html?szene=karte_zeichenliste&fall=kl_platzwahl` (unter 1 min)
   - `https://<host>:<port>/index.html?szene=karte_zeichenliste&fall=kl_ac33` (3 × 60 s)
   - `https://<host>:<port>/index.html?szene=karte_zeichenliste&fall=kl_ac62` (2 Bedingungen × 2 × 6 Läufe × 60 s, rund 24 min)
5. Die Anzeige zeigt das Urteil und „Upload: OK <Datei>“. Ohne Server: Bildschirmfoto der Anzeige.
6. Die Dateien des Servers als `production/qa/evidence/karte-leistung-[datum].json` und `schiffe-ac62-[datum].json`
   ablegen und hier eintragen. Das Ziehen von AC-33 ist in der Szene eingeschoben (`InputEventScreenDrag` je Bild); ein
   Gegenlauf von Hand in der Nahsicht ist mit `fall=kn_ringe` möglich.
