# Rechenbudget `ki_zug_us` (Story ki/018, AC-45, Open Question 9)

Stand: 2026-12-21. Planwert: 99. Perzentil <= 380 us je Zug, Summe <= 72 960 us für 8 Tage Nachholen (192 Züge).

## Gerät (Referenzgerät, Web-Build)

**Nicht gemessen, vom Nutzer am 2026-12-15 als erfolgreich angenommen.** Open Question 9 bleibt offen
(`performance-analyst` an `technical-director`, im Zeitraffer-Spike). AC-45 ist nur headless verdrahtet.

## Headless-Hinweis (kein Beleg)

Test `tests/integration/ki/ki_rechenbudget_test.gd`, Fixture `KI-Voll` (12 Linien von Besitzer 2, 12 Häfen), Messbau an,
echte Wanduhr als Uhr der Sonde, Godot headless mit Debugger auf dem Desktop, 8 Tage in einem Sprung nachgeholt:

| Größe | Wert |
|---|---|
| Züge (`ki_zug`, Sonde) | 192 |
| Summe | 83 974 907 us |
| Maximum | 848 629 us |
| Mittel | 437 369 us |

Einordnung: Alle Ereignisarten des Laufs liegen im Hinweislauf über `c_max_us` (auch `ereignis_planen`, `abfahrt`,
`ankunft`); der Wert spiegelt den Debug-Lauf des Desktops, nicht das Gerät. Die Sonde hält nur Anzahl, Summe und
Maximum, ein 99. Perzentil gibt es daher nicht (Lücke, siehe Story). Der Test prüft keine Zeit; er prüft Zählung (192),
Zustand und den verdrahteten Durchfall bei einem künstlich teuren Zug (Skript-Uhr, `c_max_us` aus der Klasse-B-Datei).
Ein Befund für den `technical-director` entsteht erst aus einer Messung am Gerät.
