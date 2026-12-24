# Evidence: karte/027 (Container und stehender Kran am Kai)

Stand 2026-12-24. Web-Testbau (Preset „Testbau“), Chromium über das Playwright-Plugin, Viewport 390 × 844, eigener statischer
Server auf eigenem Port. Route `?szene=karte_zeichenliste&fall=r27_<fall>` (Beleg-Skript `tests/web/karte/karte_zier_beleg.gd`):
echte `Karte` mit Fake-Welt, Safe Area 47/34, `leiste_h` 72. Zusatz `_lupe<h>`: fünffach um Kran und Kisten des Hafens `h`.

| Bild | Kriterium | Inhalt |
|---|---|---|
| `kn-kai.png` | AC-52 | Nahsicht: Hamburg 4 Kisten (120 TEU mit Weg, 240 ohne), Rotterdam 16 (900 TEU), Lissabon nur der Kran (keine Ladung). Dakar mit fremder Linie: weder Kran noch Kisten. |
| `karte-027/kn-kai-lupe-hamburg.png`, `…-lupe-rotterdam.png` | AC-52 | Form fünffach: Portal, Ausleger, kurzes Seil ohne Kiste; Stapel zu vier je Reihe in Hausfarbe und Knochen-Zwei. |
| `karte-027/kn-kai-fokus.png` | Regel 17 | Hafenauswahl: Kran und Kisten mit 30 % Deckkraft. |
| `karte-027/kn-kai-reduziert.png` | Regel 17 | Reduzierte Bewegung: unverändert, beides steht ohnehin. |
| `karte-027/kn-kai-uebersicht.png` | AC-52 | Übersicht: weder Kran noch Kisten. |

Konsole (`KARTE_BELEG_ZIER`, Auszug):

```text
fall=r27_kai kai=Hamburg kisten=4 abstand_dp=45
fall=r27_kai kai=Rotterdam kisten=16 abstand_dp=45
fall=r27_kai kai=Lissabon kisten=0 abstand_dp=45
fall=r27_kai_fokus bildrate_milli=10000 deckkraft=0.30 striche=6
```

Unit-Tests: `tests/unit/karte/karte_kai_zier_test.gd` (11 Fälle, vor dem Code geschrieben und rot gesehen; der Fall zur Suche
in Schritten kam mit ihr dazu): Zahl der Kisten, ohne Weg, nur Nahsicht und eigene Linie, Lauf, fehlende Lesesicht, Platz frei
und unabhängig von der Menge, kein Platz, gleiche Zeichenliste, Platzwahl und Treffer an 50 Punkten mit und ohne Kai-Zier,
Neuzeichnung nur bei neuer Zahl, Deckkraft. Ganze Kartentests (unit und integration): 352 Fälle, 0 Fehler, 0 Failures.

Kommando-Log und Prüfsumme prüft kein eigener Test: Die Zier liest nur Lesesichten und erzeugt weder Kommando noch Treffer.

## Befunde und offen

- Direkt am Ringstapel ist neben Name, Frachtpunkten, Reede-Feld und Route meist kein Feld frei. Die Suche rückt darum bis
  `kai_ruecken` 32 dp nach außen; im Beleg stehen Kran und Kisten 45 dp vom Hafenpunkt (Mitte zu Mitte). Regel 19 nennt keinen
  größten Abstand. Ob die Zuordnung zum Hafen klar genug ist, entscheidet die Bildabnahme.
- Der Platz folgt nur den Zeichen, nicht der Küste: Kran und Kisten können über Wasser stehen.
- In der Fixture S1 (25 Häfen mit eigener Linie) fanden alle 25 Häfen einen Platz. Die Suche läuft in Schritten mit dem Budget
  der Platzwahl; am Stück dauerte sie dort headless am Entwicklungsrechner rund 9 ms.
- Bildrate und Akku am iPhone sind nicht gemessen (Story 036).
- **Sign-off `art-director`:** offen.
