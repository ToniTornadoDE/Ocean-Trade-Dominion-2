# Evidence: Karte-Verdrahtung (Nachtrag zu karte/001, 004, 005)

Stand 2026-12-22. Testbau (Web-Export, Preset „Testbau“) im Scratchpad, Chromium headless über das Playwright-Plugin,
Viewport 390 × 844, eigener statischer Server auf eigenem Port (gezielt per PID beendet). Route `?szene=einstieg_produkt`
(echter Host mit `produktions_eingaben`, echte Startwelt, echte `weltkarte.json`). Weg: Anleitung „Im Browser probieren“,
Gründungsblatt mit Name „Nordlicht“, Hausfarbe Minze, „Reederei gründen“.

| Bild | Inhalt |
|---|---|
| `startwelt-gruendungsblatt.png` | Karte unter dem Gründungsblatt: Hafenkerne (Knochen-Zwei, 10 dp) und Namen nach der Platzwahl aus den Weltdaten. |
| `startwelt-nach-gruendung.png` | Nach der Gründung: alle 12 Häfen der Startwelt, eigene Linie Hamburg–Rotterdam in Hausfarbe Minze (Ebene 4), fremde Linie der KI-Reederei Santos–Buenos Aires in Fremd 1 (Ebene 3), stehende Rümpfe an Hamburg und Santos (Ebene 7), Leiste der EO darunter. |
| `startwelt-endstand-006-009.png` | Gleicher Weg mit dem Endstand nach den Stories 006, 008 und 009 (Platzwahl in Schritten, Treffer, Render-on-Demand): Namen erscheinen nach dem Lauf, Routen und Rümpfe wie oben; Konsole ohne Fehler der Karte. |

Befunde:

- Die Namen zeigen die Text-Schlüssel (`hafen.hamburg` usw.): Für Hafennamen gibt es noch keine Texttabelle. Nur
  `gruendungsblatt_texte.json` kennt „Hamburg“. Die Textquelle `HostOberflaeche.schluessel_als_text` liefert ohne Eintrag den
  Schlüssel. Bei der EO ist es genauso. Offen, bis eine Tabelle der Hafennamen existiert.
- Namen benachbarter Häfen können sich überdecken (Schanghai/Dakar, Perth/Sydney): Die Platzwahl kennt die Namen anderer
  Häfen noch nicht als Hindernis (Story 017, Abdeckung der Beschriftung).
- Der Export enthielt fremde, nicht committete Änderungen unter `src/kern/` (Zeitraffer-Session). Der Start lief ohne Fehler.

Touch (Web, Godot 4.7.2): Der Spike `prototypes/netz-web-spike-2026-11-08` belegt auf dem iPhone (iOS 18.7, Safari), dass
Web-Touch als `InputEventScreenTouch`/`InputEventScreenDrag` ankommt, mit Touch-IDs ungleich 0. Im Projekt ist
`emulate_mouse_from_touch` an (Standard). Deshalb kommen zusätzlich nachgebildete Maus-Ereignisse mit
`InputEvent.DEVICE_ID_EMULATION`, und `KarteEingabe` verwirft sie. `karte.tscn` steht jetzt auf `MOUSE_FILTER_STOP`, der
Root der EO auf `MOUSE_FILTER_IGNORE` (7ca36318). Offen: Der Spike las in `_unhandled_input`, nicht in `Control._gui_input`.
Dass die Berührung im Spiel an `Karte._gui_input` ankommt, ist am Gerät noch zu belegen. Eine sichtbare Wirkung gibt es erst
mit Story 008 (Treffer) bzw. 010 (Nahsicht).
