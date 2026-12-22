# Evidence: karte/010 bis 013 (Ausschnitt, Abdeckung, Auto-Versatz, Einstieg)

Stand 2026-12-22. Testbau (Web-Export, Preset „Testbau“) im Scratchpad, Chromium headless über das Playwright-Plugin,
Viewport 390 × 844, eigener statischer Server auf eigenem Port (gezielt per PID beendet).

Route `?szene=karte_zeichenliste&fall=<fall>` (Beleg-Skript `tests/web/karte_abdeckung_beleg.gd`): echte `Karte` mit
kleiner Fake-Welt (sechs Häfen, eigene Linien Hamburg–Rotterdam–Lissabon und Rotterdam–Dakar in Minze, fremde Linie
Lissabon–Santos, ein fahrender eigener Rumpf), Safe Area 47/34, `leiste_h` 72, reduzierte Bewegung an (Schlussbild sofort).
Der knochenweiße Kasten unten steht für das Sheet von 17.

| Bild | Story | Inhalt |
|---|---|---|
| `kn-uebersicht.png` | 010 | Übersicht, `massstab_ue`, Welt mittig in der Kartenfläche. |
| `kn-nah-rotterdam.png` | 010 | Tipp auf Rotterdam, dann „Nah“: Maßstab ×2, Rotterdam waagrecht in der Mitte (x 195), senkrecht am oberen Rand der Welt geklemmt. |
| `kn-fokus-rotterdam-sheet.png` | 011 | Fokus auf den Brennpunkt Rotterdam mit Sheet ab 520: Abdeckung 70 % auf Routen, Häfen, Namen; Rotterdam frei; `dy` 0, weil das Rechteck schon über dem Sheet liegt. |
| `kn-fokus-dakar-auto-versatz.png` | 011 | Fokus auf Dakar mit Sheet ab 420: Karte um −103 dp verschoben, Name Dakar endet 16 dp (`fokus_luft`) über dem Sheet. |
| `kn-hafenauswahl-rotterdam.png` | 012 | Hafenauswahl Rotterdam: Rotterdam und die eigenen Routen, die es anlaufen, frei; Rumpf, fremde Linie, andere Häfen abgedeckt. |
| `kn-hafenwahl-waehlen.png` | 012 | Hafenwahl „Wählen“ mit Folge Dakar, Hamburg und Santos nicht erschlossen: alle Häfen frei, Ziffern 1 und 2, Santos hohl, Routen abgedeckt. |
| `kn-einstieg-hamburg.png` | 013 | Einstieg Hafen Hamburg: neutrale Abdeckung 82 %, nur Kern und Name frei, offener Führungsring (2 dp, Lücke oben rechts) um das Rechteck samt Ringstapel und Name. |

Konsole je Fall `KARTE_BELEG fall=… art=… nah=… dy=… rechteck=…`, ohne Fehler (z. B. `fall=versatz art=fokus dy=-103.2`,
`fall=einstieg rechteck=[P: (183.9, 138.9), S: (125.7, 46.8)]`).

Befunde:

- Die Namen stehen weit vom Kern ab (Platzwahl-Abstand plus Namensbreite); das gehört zur Platzwahl (Story 005/017), nicht zu
  diesen Stories.
- Die Abdeckung hat noch keinen weichen Rand (Aussehen: Story 016, AC-29). Frachtpunkte und Engpass-Marke zeichnet die Karte
  noch nicht.
- Übergänge (250 ms, 200 ms) sind nur in den Integrationstests belegt; der Beleg zeigt Schlussbilder.
