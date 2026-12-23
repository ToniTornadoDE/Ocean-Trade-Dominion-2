# Evidence: karte/020 (Frachtpunkte: Linienfilter, Schwinden, reduzierte Bewegung, Zeitraffer)

Stand 2026-12-22. Web-Testbau (Preset „Testbau“), Chromium headless über das Playwright-Plugin, Viewport 390 × 844, eigener
statischer Server auf eigenem Port, per PID beendet. Route `?szene=karte_zeichenliste&fall=r20_<fall>` (Beleg-Skript
`tests/web/karte/karte_fracht_bewegung_beleg.gd`): echte `Karte` mit Fake-Welt (Linie A Hamburg–Lissabon–Dakar und Linie B
Rotterdam–Lissabon des Spielers, fremde Linie Lissabon–Santos), Prüfhafen Lissabon mit 600 TEU, ein Schiff am Kai
(`ZUSTAND_AM_KAI`). `_halt<ms>` hält das Bild `ms` nach dem ersten Bild an, das die Änderung zeigt.

| Bild | Kriterium | Inhalt |
|---|---|---|
| `fn-linienfilter.png`, `karte-020/fn-linienfilter-lupe-lissabon.png` | Fracht AC-61 | Linienfilter auf A: an Lissabon `hin` 360 (3 Punkte, innerer Bogen 30 dp) und `rueck` 240 (2 Punkte, Bogen 37 dp); B und die fremde Linie abgedeckt. |
| `fn-linienfilter-aus.png` | AC-61 | Ruhebetrieb: Lissabon zeigt die Gesamtmenge (5 Punkte und „1200“), keine Nachfrage je Linie. |
| `fn-schwinden-000ms.png`, `fn-schwinden-100ms.png`, `fn-schwinden-200ms.png` | AC-62 | Eigenes Schiff lädt 240 (600 → 360), Lupe um Lissabon: 5 Punkte; Zwischenstand (Punkte 4 und 5 bei Deckkraft 0,22); 3 Punkte ohne Restbewegung. |
| `karte-020/fn-fremdes-schiff-lupe.png` | AC-62 | Fremdes Schiff: im ersten Bild mit der Änderung schon 3 Punkte, ohne Übergang. |
| `karte-020/fn-steigen-lupe.png` | AC-62 | 360 → 600: im ersten Bild 5 Punkte, ohne Übergang. |
| `fn-reduziert.png`, `karte-020/fn-reduziert-lupe.png` | AC-63 | Reduzierte Bewegung, eigenes Schiff: im ersten Bild 3 Punkte, ohne Übergang. |
| `fn-zeitraffer.png` | AC-63 | Im Lauf keine Frachtpunkte (`punkte=0`). |
| `fn-zeitraffer-rueckkehr.png` | AC-63 (Karte) | Ladung im Lauf auf 360, nach `ende()`: Endstand 3 Punkte, ohne Schwinden. |

Konsole (`KARTE_BELEG_020`, Auszug):

```text
fall=r20_filter hafen=3 punkte=5 deckkraft=[1.00 x5] zahl=[] radien=["30", "37"]
fall=r20_filteraus hafen=3 punkte=5 deckkraft=[1.00 x5] zahl=["1200"] radien=["30"]
fall=r20_schwinden_halt200_lupe3 t_ms=0 punkte=5 deckkraft=["1.00", "1.00", "1.00", "0.87", "0.87"]
fall=r20_schwinden_halt200_lupe3 t_ms=62 punkte=5 deckkraft=["1.00", "1.00", "1.00", "0.60", "0.60"]
fall=r20_schwinden_halt200_lupe3 t_ms=116 punkte=5 deckkraft=["1.00", "1.00", "1.00", "0.27", "0.27"]
fall=r20_schwinden_halt200_lupe3 t_ms=176 punkte=3 deckkraft=["1.00", "1.00", "1.00"]
fall=r20_fremd_halt0_lupe3 t_ms=0 punkte=3
fall=r20_steigen_halt0_lupe3 t_ms=1 punkte=5
fall=r20_reduziert_halt0 t_ms=0 punkte=3
fall=r20_zeitraffer hafen=3 punkte=0
fall=r20_rueckkehr hafen=3 punkte=3
```

Das Schwinden beginnt in der Karte etwa ein Bild vor dem ersten gemeldeten Bild (Deckkraft dort schon 0,87); es endet nach
`schwinden_ms` 200 ms in Karten-Zeit. Unit-Tests: `tests/unit/karte/karte_fracht_schwinden_test.gd` (5).

## Offen

- AC-63: Summe abgelieferter TEU in der Rückkehr-Ansicht (Zeitraffer-Epic, System 16). Fehlt in `RueckkehrHalbblatt`:
  Zeile „abgeliefert {n} TEU“; Quelle `FrachtLesesicht.abgeliefert_gesamt(besitzer)` (Rückkehr minus Besuchsgrenze). Stand
  2026-12-22: an die Zeitraffer-Session zu melden (über den Koordinator).
- AC-64: **nicht gemessen** (Stand 2026-12-22). `fn-ruhe.webm` über einen Spieltag bei 10-facher Geschwindigkeit sind
  2,4 h Wanduhr mit echtem Kern und Ereignisprotokoll; dafür gibt es keine Web-Route. Kein Gerät nötig, aber eine
  Beleg-Szene mit echtem Kern und injizierter Zeit (Bildfolge statt webm, als Abweichung). Die Karte hat bei Entstehung, Ablieferung und Wandern keinen Akzent (nur Stufenwechsel und das
  200-ms-Schwinden), belegt nur durch die Unit-Tests.
- Ladebeginn: Die Karte nimmt „eigenes Schiff am Kai“ (Lesesicht Schiffe) als Ladebeginn; ein eigenes Ladeereignis gibt es
  in der Lesesicht nicht.
- Sign-off `art-director`: offen (Lean-Lauf).

**Nachtrag 2026-12-23:** Alle Bilder neu aufgenommen.

- AC-63 erfüllt: `fn-rueckkehr-ansicht-echtes-spiel.png` (Spieler-Bau aus d6d90261, 26 h Abwesenheit) zeigt „abgeliefert 210 TEU“ in der
  Rückkehr-Ansicht und die Frachtpunkte mit dem Endstand auf der Karte.
- AC-64, mit Abweichung: `tests/integration/karte/karte_fracht_ruhe_tag_test.gd` lässt den echten Kern und die echte Karte laufen und
  prüft je Bild. Ganzer Spieltag (`KARTE_GANZER_TAG=1`): 9 755 Bilder, 45 Stufenwechsel, 12 Häfen, 0 Verstöße. In der Suite läuft ein
  Ausschnitt von 15 000 s. `fn-ruhe.webm` ist eine Aufnahme von 45 s bei echter 10-facher Geschwindigkeit mit einem Schwinden an
  New York, nicht der ganze Tag (das wären 2,4 h). Überholt durch den nächsten Punkt.
- AC-64 erfüllt, ohne Abweichung: `fn-ruhe.webm` ist jetzt die Aufnahme des ganzen Spieltags bei echter 10-facher Geschwindigkeit
  (t = 0 bis 86 400 s, Dauer 8 640 s, 390 × 844, 15,8 MB, Testbau, Fall `g_ruhe_tag` mit echtem Kern und echter Karte). Ereignisprotokoll:
  `karte-020/fn-ruhe-protokoll.txt`, 140 Zeilen mit Änderungen im Kern (Entstehung, 180 TEU abgeliefert), 39 mit Änderungen der
  Frachtpunkte, 0 Zeilen „VERSTOSS“. Das Wandern der Nachfrage läuft im Kern über 24 bis 34 Tage und hat kein eigenes Zeichen.
  Stichproben aus dem Video bei 5, 2 400, 5 400 und 8 620 s angesehen: nur Punkte, Zahlen und Schiffe ändern sich.

**Nachtrag 2026-12-24 (Testbau zu 59644698):** Alle Bilder mit Lissabon neu aufgenommen, denn die Frachtpunkte liegen jetzt auf
keiner Linie mehr (Story 019). Der Bogen steht rechts oben bei 38 dp statt 30 dp, im Linienfilter `hin` bei 38 dp und `rueck` bei
45 dp. Stufen und Übergänge wie beschrieben: 5 Punkte, Zwischenstand (Punkte 4 und 5 bei Deckkraft 0,19), 3 Punkte.
`fn-zeitraffer.png` ist pixelgleich geblieben; `fn-ruhe.webm` und das Bild aus dem echten Spiel sind nicht neu.
