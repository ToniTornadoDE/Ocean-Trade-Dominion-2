# Evidence: karte/017 (Nahsicht, kleines Gerät, Stufe 1, Treffer auf KI-Linie)

Stand 2026-12-22. Web-Testbau (Preset „Testbau“), Chromium headless über das Playwright-Plugin, Viewport 390 × 844, eigener
statischer Server auf eigenem Port, gezielt per PID beendet. Szene wie `kn-ruhe.png` (Story 016, Beleg-Skript
`tests/web/karte/karte_ruhebild_beleg.gd`), Route `?szene=karte_zeichenliste&fall=r17_nah`: Tipp auf Rotterdam, dann
`Karte.nah()` (Maßstab · `nah_faktor` 2, Mitte Rotterdam), reduzierte Bewegung.

| Bild | Kriterium | Inhalt |
|---|---|---|
| `kn-nah.png` | AC-30 | Nahsicht um Rotterdam. Konsolenzeile `KARTE_MASSE` je Ebene und Form gleich in Übersicht (`r16_ruhe`) und Nahsicht. |

`KARTE_MASSE` (in beiden Fällen identisch, im selben Testbau gemessen):

```text
03 linie strich=2.0 · 04 linie strich=3.0 · 05 kreis groesse=10.0 · 06 linie strich=3.0
08 rumpf strich=1.5 groesse=14.0 · 09 rumpf strich=1.5 groesse=14.0 · 11 text groesse=12.0
```

Nur Positionen skalieren (Regel 6): Striche, Kern, Rumpf und Schrift bleiben in dp gleich. Hinweis: `kn-ruhe.png` stammt vom
Stand vor Story 018 (Rumpf damals als Strich in Hausfarbe); der Vergleich oben nutzt beide Fälle im heutigen Testbau.

KI-Reederei AC-47, Karten-Hälfte: Playwright zählt in beiden Fällen `getByRole('button')` = 0 (Karte ohne Element mit Rolle
`button`). Der Treffer „fremde Linie“ mit Kennung ist durch `tests/unit/karte/karte_treffer_test.gd` (Story 008) belegt.

## Offen

- **AC-31 (`kn-klein.png`):** Die Karte zeichnet Taktringe und die Ziffer bei überlappenden Ringstapeln noch nicht (Ebene 5
  zeigt nur den Hafenkern; `ring_einzeln` rechnet die Platzwahl, gezeichnet wird es nicht). Kein Bild.
- **AC-32 (`kn-stufe1.png`):** Fixture `KN_S1` fehlt, Engpass-Marken zeichnet die Karte noch nicht (Stories 025/026). Kein Bild.
- **KI-Reederei AC-47:** Die Infokarte der fremden Linie gibt es in der EO (`Oberflaeche.INFOKARTE_FREMDE_LINIE`), aber keine
  Web-Beleg-Route, die Karte, EO und eine KI-Linie zusammen zeigt (Zustand „Südkreuz“, Santos – Dakar). Bild
  `ki-reederei-infokarte-[datum].png` offen; gehört zur EO-Session oder einem Produktweg mit KI-Linie.
- **Sign-off `art-director`:** offen (Lean-Lauf).
