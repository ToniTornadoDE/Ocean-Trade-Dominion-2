# Evidence: karte/022 (Nachweis auf der Karte: Grundsatz-Bogen, Graustufen, Drei-Sekunden-Blick, Kerbe)

Stand 2026-12-22. Aufbau wie `karte-021-evidence.md` (Route `?szene=karte_zeichenliste&fall=r22_<fall>`, Beleg-Skript
`tests/web/karte/karte_bahnen_beleg.gd`). Belegt ist nur der Karten-Anteil; Liste, Ergebniskarte und Sheet gehören der EO,
die Rückkehr-Ansicht dem Zeitraffer-Epic.

| Bild | Kriterium | Inhalt |
|---|---|---|
| `nw-grundsatz-bogen.png`, `karte-022/nw-grundsatz-bogen-lupe-hamburg.png` | Nachweis AC-65 (Karte) | Gesehener Nachweis `grundsatz_setzen`: knochenweißer Bogen 3 dp um den Heimathafen Hamburg mit einer V-Kerbe in der Bogenmitte, nach außen (Kennung = Log-Position 3). Der gleichzeitige `kai_kaufen` hat keine Bahn. Offen: Kaikauf-Karte „Einmalig gezahlt: …“ (EO). |
| `nw-graustufen.png`, `karte-022/nw-graustufen-lupe-hamburg.png` | AC-70 (Karte) | Graustufen: auf A Messing-Strichelung +2 (gestrichelt), auf B die Nachweislinie durchgezogen mit V-Kerbe; Unterscheidung über gestrichelt gegen durchgezogen mit Kerbe. Offen: die fünf Karten der Liste (EO). |
| `nw-drei-sekunden.png` | AC-71 (Karte) | Bereites Fenster, `ende()` ohne reduzierte Bewegung, Bild 3 019 ms danach: Folge beendet (`phase=0`), Schlussbild mit Nachweislinie und Kerbe. Offen: Eintrag des Fensters in der Rückkehr-Ansicht (System 16) und der echte Zeitraffer davor. |
| `nw-kerbe-treffer.png`, `karte-022/nw-kerbe-treffer-lupe.png` | AC-72 (Karte) | Kerbe in der Mitte von A, eigener Rumpf darunter. Tipps entlang der Bahn: 21 dp → `kerbe [0]` (gewinnt über Rumpf und Linie), 23 dp → `eigene_linie [10]`. Die beiden kleinen Marken zeigen die Tipp-Orte. Offen: Sheet mit Ergebniskarte (EO Story 028). |

Konsole (`KARTE_BELEG_021`, Auszug):

```text
fall=r22_bogen bahn=3600 striche=1 strich=3.0 farbe=ece4d4 laengen=[50.0]
fall=r22_bogen kerbe mitte=(90.69477, 161.9937) kennung=3
fall=r22_grau bahn=5 striche=23 strich=3.0 farbe=d4a848 laengen=[6.0]
fall=r22_grau bahn=3600 striche=1 strich=3.0 farbe=ece4d4 laengen=[229.0]
fall=r22_drei ende_bis_bild_ms=3019 phase=0
fall=r22_treffer tipp_dp=21 art=kerbe kennungen=[0]
fall=r22_treffer tipp_dp=23 art=eigene_linie kennungen=[10]
```

Unit-Test: `tests/unit/karte/karte_bahnen_test.gd` (`test_ac72_kerbe_trifft_bei_21_dp_nicht_bei_23`).

## Offen

- EO: Liste und Ergebniskarten (AC-65 Kaikauf-Text, AC-70 fünf Karten), Sheet auf Treffer Kerbe (AC-72, EO Story 028).
- Zeitraffer: Rückkehr-Ansicht mit dem Eintrag des Fensters (AC-71).
- Sign-off: nicht verlangt (UI), Bilder retained.

**Nachtrag 2026-12-23 (Gegenstücke belegt, Karten-Bilder neu aufgenommen; Spieler-Bau aus d6d90261):**

| Bild | Kriterium | Inhalt |
|---|---|---|
| `nw-kaikauf-echtes-spiel.png`, `nw-karte-echtes-spiel.png` | AC-65 | Spieler-Bau. Kaikauf-Karte: „Einmalig gezahlt: 30 000,00 Geld“ klein unter dem Betrag. Karte aus einem Lauf mit Kaikauf, Grundsatz und Takt: Bogen mit Kerbe um Hamburg (Grundsatz) und Linie mit Kerbe (Takt), der Kaikauf hat keine Bahn. `nw-kaikauf-einmalig.png` zeigt dieselbe Karte einzeln. |
| `nw-fuenf-karten.png`, `nw-fuenf-karten-graustufen.png` | AC-70 | Plus gefüllt, Minus Umriss, „kaum Wirkung“ Umriss mit Wort, Rest mit gestricheltem Rand, „nicht ermittelt“ nur Wort; in Graustufen unterscheidbar. Strichelung gegen Nachweislinie: `nw-graustufen.png`. |
| `nw-rueckkehr-3000ms-echtes-spiel.png` | AC-71 | Spieler-Bau, Spielstand mit bereitem Fenster geöffnet, Aufnahme 2 900 ms nach Erscheinen der Rückkehr-Ansicht ausgelöst: Nachweislinie und Bogen mit Kerbe im Schlussbild, Eintrag „Fenster ab Mi 08:56 · 26 h“. |
| `karte-022/nw-tipp-21dp.png`, `karte-022/nw-tipp-23dp.png` | AC-72 | Kerbe über einem Rumpf: 21 dp öffnet das Sheet mit der Ergebniskarte, 23 dp nicht (dort öffnet sich das Linien-Panel; es ist im Bild leer, weil die Beleg-Szene keine Liniendaten liefert). |

Beobachtung zu AC-71: Ist das Fenster beim Öffnen noch nicht gerechnet, steht zuerst „Nachweis wird gerechnet“, und die
Nachweislinie erscheint erst nach „Weiter“. Das Kriterium setzt ein bereites Fenster voraus. Offen ist nur die Bildabnahme.

**Nachtrag 2026-12-24 (Testbau zu 59644698):** `nw-grundsatz-bogen.png`, `nw-drei-sekunden.png`, `nw-kerbe-treffer.png`,
`nw-graustufen.png` und `karte-022/nw-tipp-21dp.png`, `-23dp.png` neu aufgenommen. Einzige Änderung: „Lissabon“ steht jetzt auf Höhe
seines Hafens. Die Lupen sind pixelgleich geblieben.
