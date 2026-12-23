# Evidence: karte/019 (Frachtpunkte: Stufen, Umriss, Besitz, Platzmangel)

Stand 2026-12-22. Web-Testbau (Preset „Testbau“), Chromium headless über das Playwright-Plugin, Viewport 390 × 844, eigener
statischer Server auf eigenem Port, gezielt per PID beendet. Route `?szene=karte_zeichenliste&fall=r19_<fall>` (Beleg-Skript
`tests/web/karte/karte_fracht_beleg.gd`): echte `Karte` mit Fake-Welt, Safe Area 47/34, `leiste_h` 72, reduzierte Bewegung.
Die Namen der Häfen nennen im Beleg die Menge (`TEU` bzw. `gesamt/ohne Weg`). Zusatz `_lupe<h>`: dreifach um Hafen `h`.

| Bild | Kriterium | Inhalt |
|---|---|---|
| `fn-punkte-stufen.png`, `karte-019/fn-punkte-stufen-lupe-1304.png` | Fracht AC-57 | 0 und 119 TEU: kein Punkt; 120: 1; 240: 2; 360: 3; 600: 5; 720: 5 + „720“; 1304: 5 + „1300“. Kreise 5 dp Knochen-Zwei (`#c8c0b0`), Radius 30 dp um den Kern (≥ 3 dp vom äußersten Ring bei 19 dp), 7 dp Bogenlänge zwischen den Mitten. |
| `fn-umriss.png`, `karte-019/fn-umriss-lupe-600-300.png` | AC-58 | 600/0: 5 gefüllt; 600/300: 2 gefüllt + 3 Umriss; 1300/120: 4 + 1 Umriss + „1300“; 360/360: 3 Umriss; 720/240: 3 + 2 Umriss + „720“. Gefüllte zuerst, Umriss Kontur 1,5 dp, innen Petrol. Kein Zinnober, Messing, keine Hausfarbe, kein Pulsieren. |
| `fn-besitz-gezaehlt.png`, `karte-019/fn-besitz-gezaehlt-lupe.png` | AC-59 | Rotterdam mit Welt-, eigener und fremder Ladung je 120 TEU aus der echten `FrachtLesesicht`: 3 Punkte, alle Knochen-Zwei. Ohne Wegplan im Beleg sind sie Umriss (kein Weg im eigenen Netz). |
| `fn-platzmangel.png`, `karte-019/fn-platzmangel-lupe.png` | AC-60 | Rotterdam mit 720 TEU, zwölf fremde Linien in allen Sektoren: Platzwahl `fracht_form` `eins`, 1 Punkt + „720“. |

Konsole (`KARTE_BELEG_019`, Auszug):

```text
fall=r19_stufen hafen=7 gefuellt=5 umriss=0 zahl=720 farbe=c8c0b0 r=30.0 sektor=0 form=fuenf name_sektor=0
fall=r19_stufen hafen=8 gefuellt=5 umriss=0 zahl=1300 farbe=c8c0b0 r=30.0 sektor=0 form=fuenf name_sektor=2
fall=r19_umriss hafen=3 gefuellt=4 umriss=1 zahl=1300 farbe=c8c0b0 r=30.0 sektor=0 form=fuenf name_sektor=0
fall=r19_besitz hafen=1 gefuellt=0 umriss=3 zahl= farbe=c8c0b0 r=30.0 sektor=0 form=fuenf name_sektor=0
fall=r19_platzmangel hafen=1 gefuellt=1 umriss=0 zahl=720 farbe=c8c0b0 r=30.0 sektor=0 form=eins name_sektor=0
```

## Offen und Befunde

- **AC-60 Engpass-Marke:** Die Karte zeichnet die Engpass-Marke noch nicht (Stories 025/026); „der Name weicht zuerst“ ist
  nicht sichtbar: Name und Zahl überlappen im Platzmangel-Bild.
- **Befund Platzwahl:** Die Platzwahl (Story 005) reserviert den Frachtpunkten ein Rechteck `fracht_b × zeile_h` auf der
  Winkelhalbierenden; die Punkte liegen laut GDD auf dem Bogen (5 Punkte spannen bei 30 dp Radius rund 54°, mit Zahl mehr als
  einen Sektor). Dadurch kann die Zahl den Namen im Nachbarsektor berühren (`fn-punkte-stufen.png`, 1304 TEU). Lösung gehört
  der Platzwahl (Bogen als Platz rechnen).
- **Sign-off `art-director`:** offen (Lean-Lauf).

## AC-60 mit Engpass-Marke, Nachtrag 2026-12-22

`fn-platzmangel.png` und `karte-019/fn-platzmangel-lupe.png` neu: `r19_platzmangel` setzt Rotterdam (Hafen 1) zusätzlich
auf die Engpassliste des Spielers (`KarteFakes.FakeEngpass`, Sicht `engpass`). Die Karte zeichnet die Marke (Zinnober,
Rand Knochenweiß), 1 Punkt und die Zahl 720; der Name steht gekürzt („Rot.“).

```text
fall=r19_platzmangel hafen=1 gefuellt=1 umriss=0 zahl=720 farbe=c8c0b0 r=116.0 sektor=5 form=eins name_sektor=6 name_form=gekuerzt marke=1 marke_sektor=0 marke_rueckfall=wenigste
```

Befund, AC-60 damit **nicht erfüllt**: Punkt und Zahl stehen 116 dp vom Kern, etwa 25 px vom Nachbarhafen links unten, und
wirken diesem zugehörig. Headless gegengeprüft: ohne Engpass-Liste ebenso `eins`, Sektor 5, 116 dp. Ursache ist die Suche
nach außen der Platzwahl (Story 026, Frachtbogen; Grenze `MARKE_SCHRITTE · marke_mass`, keine Obergrenze gegen den Abstand
der Nachbarhäfen), nicht die Marke. Keine Änderung an der Platzwahl in diesem Auftrag.

**Nachtrag 2026-12-23 (AC-60 erfüllt):** Der Befund oben ist behoben. Die Suche der Platzwahl nach außen nimmt jetzt nur Plätze im
Gebiet des eigenen Hafens (`PlatzwahlHafen._platz_suchen`); Test `test_ac60_frachtpunkt_bleibt_beim_eigenen_hafen`, ohne die
Korrektur rot. `fn-platzmangel.png` und Lupe neu: Marke, 1 Punkt und „720“ stehen bei Rotterdam, der Name ist auf „Rot.“ gekürzt.
Nebenwirkung im Kunstnetz `kn_m` auf 320 × 568: Die Häfen 3 und 4 verlieren ihr Reede-Feld, Hafen 3 geht von Dichte-Stufe 1 auf 3.
Die übrigen `fn-*`-Bilder dieser Story neu aufgenommen. Offen ist nur die Bildabnahme.

**Nachtrag 2026-12-24 (Fracht auf keiner Linie, Code 7c66196e und 59644698):** Punkte und Zahl liegen auf keiner Linie, auch nicht
auf einer im Nachbarsektor. Reicht der Platz bei 30 dp nicht, rücken die fünf Punkte bis 10 dp nach außen; erst danach gilt 1 Punkt
plus Zahl. Tests: `tests/integration/karte/karte_fracht_frei_von_routen_test.gd`. Die Bilder dieser Story sind pixelgleich
geblieben (Testbau zu 59644698); sichtbar ist die Änderung in `fn-linienfilter-aus.png` (Story 020): „1200“ lag auf der Linie nach
Dakar und steht jetzt frei.
- Grenze: Im Testnetz `KN_M` auf 320 × 568 mit Leisten kreuzt an Hafen 2 jede Lage eine Linie; der Test nimmt ihn aus.
- Befund: Zeigt ein Hafen im Linienfilter nur 1 Punkt je Richtung, können sich die beiden Zahlen überdecken. In den Belegen kommt
  das nicht vor.
