# Evidence: karte/021 (Bahnen: Prognose-Strichelung und Nachweislinie)

Stand 2026-12-22. Web-Testbau (Preset „Testbau“), Chromium headless über das Playwright-Plugin, Viewport 390 × 844, eigener
statischer Server auf eigenem Port, gezielt per PID beendet. Route `?szene=karte_zeichenliste&fall=r21_<fall>` (Beleg-Skript
`tests/web/karte/karte_bahnen_beleg.gd`): echte `Karte` mit Fake-Welt (Rotterdam–Dakar = Linie A, Hamburg = Heimathafen mit
Linie B, KI-Linie Lissabon–New York), Safe Area 47/34, `leiste_h` 72, reduzierte Bewegung an. Graustufen per CSS-Filter
`grayscale(1)` auf dem Canvas. Zusatz `_lupe<h>`/`_lupek`: dreifach um Hafen `h` bzw. die Kerbe.

| Bild | Kriterium | Inhalt |
|---|---|---|
| `kn-bahnen.png`, `kn-bahnen-lupe.png` (neu aufgenommen nach Entscheidung 8a; vorher `karte-021/kn-bahnen-lupe-rotterdam.png`) | Prognose AC-44 | Auf A innen nach Eingriffs-ID: +1 (1,5 dp), +2 (2 dp), −2 (2 dp, Strich-Punkt), außen die gewählte +3 (3 dp); alle Messing `#d4a848`, Mittenabstände 5,5/9,5/13,5/17,5 dp zur Routenmitte, links in Laufrichtung. Grundsatz-Bogen (+2, 2 dp) offen um Hamburg, Radius 23 dp (4 dp außerhalb `R_STAPEL` 19), 44 dp lang, in der größten routenfreien Lücke. Kein Zinnober, keine Pfeile, kein Strich bei Stufe 0. |
| `kn-bahnen-grau.png`, `karte-021/kn-bahnen-grau-lupe-rotterdam.png` | AC-44 Graustufen | Plus gleichmäßig 6/4, Minus lang-kurz 6/2/2/2: am Rhythmus unterscheidbar (Konsole: Längen Plus `[6]`, Minus `[6, 2]`). |
| `nw-bahn-offen.png` | Nachweis AC-61 (1) | Offen, kein Messpunkt erreicht (Prognose liefert keinen Strich): auf A nichts. |
| `nw-bahn-strich.png` | AC-61 (2) | Offen mit Strich +2: Messing-Strichelung 6/4, 3 dp. |
| `nw-bahn-kerbe.png`, `karte-021/nw-bahn-kerbe-lupe.png` | AC-61 (3) | Bereit nach der Folge (`ende()`, reduzierte Bewegung): knochenweiße Linie `#ece4d4` 3 dp auf demselben Platz 0 (4,5 dp), V-Kerbe 10 × 6 dp in der Bahnmitte, von der Route weg; die Prognose-Strichelung desselben Eingriffs entfällt. |
| `nw-nicht-ermittelt.png` | AC-62 | „nicht ermittelt“ trotz Strich +2: weder Strichelung noch Linie noch Kerbe (Konsole `bahnen=0`). |

Konsole (`KARTE_BELEG_021`, Auszug):

```text
fall=r21_bahnen bahn=0 striche=23 strich=4.0 farbe=d4a848 laengen=[6.0]
fall=r21_bahnen bahn=5 striche=23 strich=2.0 farbe=d4a848 laengen=[6.0]
fall=r21_bahnen bahn=6 striche=23 strich=3.0 farbe=d4a848 laengen=[6.0]
fall=r21_bahnen bahn=7 striche=38 strich=3.0 farbe=d4a848 laengen=[6.0, 2.0]
fall=r21_bahnen bahn=8 striche=5 strich=3.0 farbe=d4a848 laengen=[6.0, 4.0]
fall=r21_offen bahnen=0
fall=r21_strich bahn=5 striche=23 strich=3.0 farbe=d4a848 laengen=[6.0]
fall=r21_kerbe bahn=3600 striche=1 strich=3.0 farbe=ece4d4 laengen=[232.0]
fall=r21_kerbe kerbe mitte=(184.7765, 374.8108) kennung=0
fall=r21_nicht bahnen=0
```

Prognose AC-45 (Sprung ohne Tween, 0 Töne) belegt der Unit-Test `tests/unit/karte/karte_bahnen_test.gd`
(`test_ac45_sprung_ohne_tween_und_ohne_ton`): +2 → −1 im nächsten Bild Stärke 3 → 2 dp und Minus-Muster, kein Zwischenstand;
die Karte hat keinen Audio-Knoten.

## Befunde und offen

- **Befund Stapelregel:** Mittenabstand 3 dp (Prognose Visual/Audio, `bahnenband` 14 dp = 4 × 3 + 2) ist kleiner als die
  Stärken 3 und 4 dp. Gestapelte Bahnen überlappen und verschmelzen zu einem Band (`kn-bahnen-lupe-rotterdam.png`); Plus und
  Minus bleiben nur einzeln gut lesbar. Klärung mit `art-director`/Nutzer (GDD unverändert umgesetzt).
- **Entscheidung 8a (Nutzer, 2026-12-22, Option C; GDD 82260295, Code 1f975600):** Bahnen 4 dp auseinander, Stärken 1,5 / 2 / 3 dp,
  `bahnenband` 18 dp (Bereich 18 bis 24, beim Laden geprüft). Neu aufgenommen: `kn-bahnen.png`, `kn-bahnen-lupe.png` (Lupe
  dreifach um Rotterdam, Fall `r21_bahnen_lupe1`); die vier Bahnen stehen getrennt, zwischen den Strichen 1,5 bis 2,25 dp Petrol.
  Konsole: Striche 1,5 (+1), 2 (+2), 2 (−2, Längen 6 und 2), 3 (gewählte +3), Bogen 2. Der Nachweis wechselt beim Schließen
  von der Stärke der Stufe auf `nachweis_strich` 3 dp, jetzt gleich der Höchststärke (`karte.gd`, Test AC-61).
- **Gewählte Prognose:** neuer Ruf `Karte.prognose_wahl(art, kennung, stufe_idx)`; die EO ruft ihn noch nicht.
- **Seite:** Bahnen links in Laufrichtung; die Stundenmarken (noch nicht gebaut) gehören auf die rechte Seite.
- **Sign-off `art-director`:** offen (Lean-Lauf).

**Nachtrag 2026-12-22 (Name am eigenen Hafen, GDD Regel 10):** Bilder dieser Story neu aufgenommen; Liste und Zahl der
gekürzten Namen in `karte-018-evidence.md`.

**Nachtrag 2026-12-24 (Testbau zu 59644698):** `kn-bahnen.png`, `kn-bahnen-lupe.png`, `kn-bahnen-grau.png`, `nw-bahn-offen.png`,
`nw-bahn-strich.png`, `nw-bahn-kerbe.png`, `nw-nicht-ermittelt.png`, `karte-021/kn-bahnen-grau-lupe-rotterdam.png` und
`karte-021/nw-bahn-kerbe-lupe.png` neu aufgenommen; sie zeigten noch Namen, Ringe und zum Teil Bahnen eines älteren Stands. Bahnen,
Kerbe und Rhythmus wie beschrieben. `karte-021/kn-bahnen-lupe-rotterdam.png` bleibt als Stand vor Entscheidung 8a. Befund: „Hamburg“
berührt den Grundsatz-Bogen um den Hafen, auch in `nw-grundsatz-bogen.png` (Story 022) und schon vor dieser Runde.
