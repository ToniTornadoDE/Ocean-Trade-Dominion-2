# Evidence: karte/002 Zeichenliste mit fester Ebenenfolge

Stand 2026-12-21. Testbau (Web-Export, Preset „Testbau“) im Scratchpad, Chromium headless über das Playwright-Plugin,
Viewport 390 × 844, Gerätepixelverhältnis 1, eigener statischer Server (gezielt per PID beendet).

Szene: `tests/web/karte_zeichenliste_szene.tscn`, Route `?szene=karte_zeichenliste` (Zusatz `&nah=1`). Die echte `Karte`
zeichnet in `_draw` nur aus ihrer Zeichenliste; die Elemente kommen aus der Fixture `tests/fixtures/karte/kn_m_zeichenarten.gd`
(je Ebene 1 bis 14 ein Element, absichtlich ungeordnet), die Transformation hat die Werte von `KN_REF`
(Maßstab 0,790, Versatz (40,9, 71)). Farben setzt die Szene je Ebene nach Art Bible; die Abdeckung (Ebene 13) ist
durchsichtig, damit die Ebenen darunter sichtbar bleiben.

| Bild | Inhalt |
|---|---|
| `kn-zeichenliste-uebersicht.png` | Übersicht: Meer-Fläche der Fixture als Welt-Rechteck (40,9 bis 349 × 71 bis 738), Küste, fremde Linie grau unter eigener Route Minze, Häfen mit Ring, Messing-Bahn, Rümpfe, Frachtpunkt, Namen, Engpass-Marke, Führungsring oben. Ebenenfolge sichtbar: Namen über Routen, Führungsring über allem. |
| `kn-zeichenliste-nah.png` | Gleiche Zeichenliste mit `nah_faktor` 2: Positionen doppelt so weit vom Versatz, Strichstärken, Rumpflängen, Ringgröße und Schrift (12 dp) unverändert (Regel 6, AC-18). |

Konsole: `KARTE_ZEICHENLISTE eintraege=18 faktor=2.000` (Nah), ohne Fehler.

Hinweis: Im Spiel zeichnet die Karte bisher nur das Meer (Ebene 1, Petrol-Grund über dem ganzen Bild); weitere Zeichenarten
liefern die Stories 004 und folgende. Ein Lauf als native Godot-Fenster-App blieb auf diesem Rechner nach dem Laden hängen
(X-Anzeige), daher der Web-Testbau.
