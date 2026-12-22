# Evidence: karte/018 (Rümpfe je Zustand, Dichte-Stufen, Heckwelle)

Stand 2026-12-22. Web-Testbau (Preset „Testbau“), Chromium headless über das Playwright-Plugin, Viewport 390 × 844 (CSS-Pixel
= dp), eigener statischer Server auf eigenem Port, gezielt per PID beendet. Route `?szene=karte_zeichenliste&fall=r18_<fall>`
(Beleg-Skript `tests/web/karte/karte_ruempfe_beleg.gd`): echte `Karte` mit Fake-Welt (sieben Häfen, eigene Route
Hamburg–Rotterdam–Lissabon–Dakar in Minze, KI-Linie Santos–New York), Safe Area 47/34, `leiste_h` 72. Zusatz `_lupe<q>`
vergrößert die Ansicht dreifach um Rumpf `q` (Control-Skalierung, Zeichenliste unverändert). Klassen: „1“ Küstenfrachter,
„2“ Hochseefrachter (`rumpf_klassen` in `assets/data/darstellung/karte.json`).

| Bild | Kriterium | Inhalt |
|---|---|---|
| `sr-zustaende.png` | Schiffe AC-49 | Eigen: Fährt Küsten (1) und Hochsee (2), Überführung Dakar→Kapstadt (3), `ausscheidend` in Fahrt (4), Wartet auf Kai Hamburg (5), Am Kai Rotterdam (6), Wartet auf Abfahrt Lissabon (7), Unzugeteilt Dakar (8); fremd fahrend (9), fremd unzugeteilt (11, nicht gezeichnet). Reduzierte Bewegung. |
| `karte-018/sr-zustaende-lupe-hochsee.png` | AC-49 | Hochseefrachter gefüllt Knochenweiß, 22 × 8 dp, Laderaum-Trenner in Petrol. |
| `karte-018/sr-zustaende-lupe-ueberfuehrung.png` | AC-49 | Überführung als Umriss (Kontur 1,5 dp Knochenweiß, innen Petrol) mit Querstrich. |
| `karte-018/sr-zustaende-lupe-unzugeteilt.png` | AC-49 | Unzugeteilt (Hochsee) als Umriss mit Querstrich; darunter die Überführung. |
| `sr-heckwelle.png` | AC-51 | Fährt, Überführung, `ausscheidend` in Fahrt je 3 Marken; Am Kai und fremder Rumpf ohne. Bewegung an. |
| `karte-018/sr-heckwelle-lupe-route.png` | AC-51 | Striche 2 × 4 dp in Petrol auf der Route hinter dem Heck, ausblendend. |
| `karte-018/sr-heckwelle-lupe-ueberfuehrung.png` | AC-51 | Punkte 2 dp in Knochen-Zwei hinter der Überführung. |
| `sr-heckwelle-reduziert.png` | AC-52 | Reduzierte Bewegung: keine Marke, alle Rümpfe sichtbar. |
| `sr-heckwelle-zeitraffer.png` | AC-52 | Lauf (`lauf(true)`, `t_lauf(0)`): keine Marke, Rümpfe sichtbar. |

Konsole (`KARTE_BELEG_018`, Auszug):

```text
fall=r18_zustaende rumpf quelle=6 ebene=7 gefuellt farbe=ece4d4 mass=22x8 segmente=2
fall=r18_zustaende rumpf quelle=8 ebene=7 umriss farbe=ece4d4 mass=22x8 segmente=2
fall=r18_zustaende rumpf quelle=9 ebene=8 gefuellt farbe=9c9888 mass=22x8 segmente=2
fall=r18_zustaende rumpf quelle=3 ebene=9 umriss farbe=ece4d4 mass=22x8 segmente=2
fall=r18_zustaende rumpf quelle=4 ebene=9 umriss farbe=ece4d4 mass=14x6 segmente=1
fall=r18_heckwelle welle quelle=1 marken=3 form=welle_strich farbe=0c3440 groesse=4 strich=2 abstand_hinter_mitte=11.4,19.4,27.4
fall=r18_heckwelle welle quelle=3 marken=3 form=welle_punkt farbe=c8c0b0 groesse=2 strich=0 abstand_hinter_mitte=15.4,23.4,31.4
fall=r18_heckwelle_reduziert welle keine
fall=r18_heckwelle_zeitraffer welle keine
```

Kein Rumpf in Hausfarbe (`#40D0B0`), Zinnober, Messing oder Glow.

## Offen

- **AC-50 (Dichte-Stufen 1 bis 3):** Die Karte setzt stehende Rümpfe noch auf den Hafenkern. Kette „Wartet auf Kai“,
  Kai-Platz, Abfahrtsreihe, Reede-Feld und Ziffern je Stufe (Ergebnis der Platzwahl, Story 005) zeichnet keine Ebene;
  deshalb fehlen `sr-dichte-1.png` bis `sr-dichte-3.png`. Die stehenden Rümpfe im Beleg stehen je an eigenem Hafen.
- **Fremde Rümpfe gemustert** (Rückfall ohne Farbton, Schiffe Visual): kein Muster, nur Fremd 1.
- **Sign-off `art-director`:** offen (Lean-Lauf); die Heckwellen-Form hat der art-director laut GDD nie geprüft.
- **iPhone-Lauf** (150 Rümpfe, Ruhe der Heckwelle): Story 023.
