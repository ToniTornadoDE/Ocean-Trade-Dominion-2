# Beleg: Gesten-Sperre im Safari-Tab (Story karte/024, KN AC-35)

Stand 2026-12-22. **Der Gerätelauf am iPhone steht aus.** Hier steht nur der Vorlauf in Desktop-Chromium (Playwright,
Touch-Emulation über CDP `Input.dispatchTouchEvent`, Kontext mit `hasTouch` und `isMobile`).

Szene `?szene=karte_zeichenliste&fall=kn_gesten` (`tests/web/karte/karte_kn_beleg.gd`): `KN_M`; jede Meldung der Karte
(Signale `treffer`, `ausschnitt_zustand`, `element_rechtecke`, `tipp_im_lauf`, `einsetz_folge_beendet`) schreibt
`KARTE_MELDUNG <signal>` in die Konsole und zählt `window.__karteMeldungen`. Ein Marker `window.__neuGeladen` zeigt ein
Neuladen.

| Schritt | `visualViewport.scale` | Neu geladen | Meldungen der Karte |
|---|---|---|---|
| Start | 1 | nein | 0 |
| Pinch (zwei Finger, unten) | 1 | nein | 0 |
| Doppeltipp (unten) | 1 | nein | 0 |
| Ziehen von oben nach unten | 1 | nein | 0 |
| Wischen vom linken Rand | 1 | nein | 0 |
| Gegenprobe: ein Tipp auf Hamburg | – | – | 1 (`treffer hafen [1]`) |

Bild: `karte-024/kn-gesten-chromium.png`.

Grenzen des Vorlaufs:

- Desktop-Chromium zoomt bei emulierten Touch-Ereignissen ohnehin nicht und kennt kein Pull-to-Refresh und kein
  Zurück-Wischen; der Vorlauf belegt nur, dass die Karte dabei nichts meldet und nichts neu lädt.
- Pinch und Doppeltipp lagen unter der Kartenfläche (Leiste). In der Kartenfläche meldet die Karte nach jedem Loslassen
  eines einzelnen Fingers einen Tipp (Story 008); ein Doppeltipp auf die Karte gibt also zwei `treffer`. Ob AC-35
  „meldet nichts“ das ausschließt, ist offen (Frage an Design).
- **Befund für das Web-Plattform-Epic:** Die Shell `web/shell.html` setzt nur `touch-action: none` auf `body`. ADR-0009 §3
  verlangt `touch-action: none; overscroll-behavior: none` auf `html`, `body` und `#canvas` und `preventDefault()` für
  `gesturestart`, `gesturechange`, `dblclick` und mehrfingriges `touchmove`. Gemessen: `html` und `#canvas` `touch-action:
  auto`, `overscroll-behavior: auto`; kein Handler für `gesturestart` im Repo. Ohne diese Sperren wird AC-35 am iPhone
  voraussichtlich scheitern. Gehört nicht der Karte (Control Manifest: Sperren gehören der Shell und `WebPlattform`).

## Wiederholung nach den Shell-Sperren (2026-12-22, Chromium)

Die Nachweis-Session hat die Sperren aus ADR-0009 §3 in `web/shell.html` nachgezogen (f067029e). Der Befund oben ist
damit erledigt. Vorlauf mit einem danach exportierten Testbau wiederholt (Playwright, CDP `Input.dispatchTouchEvent`):

| Prüfung | Ergebnis |
|---|---|
| `touch-action` / `overscroll-behavior` auf `html`, `body`, `#canvas` | je `none` / `none` (vorher `html` und `#canvas` `auto`) |
| `dblclick` und `gesturestart` am Canvas | beide `defaultPrevented` |
| Pinch, Doppeltipp (unten), Ziehen von oben, Wischen vom linken Rand | `visualViewport.scale` 1, kein Neuladen, 0 Meldungen der Karte |

Bild: `karte-024/kn-gesten-chromium-shell-gesperrt.png`. Vorläufige Design-Vorgabe: Ein Doppeltipp auf die Karte darf zwei
`treffer` melden, solange der Browser nicht zoomt. Am iPhone: **nicht gemessen** (Gerätelauf unten weiter offen).

## Anleitung für den Lauf am iPhone

1. Testbau ausliefern wie in `karte-023-evidence.md`, Schritt 1 und 2.
2. Safari-Tab: `https://<host>:<port>/index.html?szene=karte_zeichenliste&fall=kn_gesten`.
3. Je Geste einmal: mit zwei Fingern auf der Karte pinchen, doppelt tippen, vom oberen Rand nach unten ziehen, vom linken
   Rand nach rechts wischen.
4. Nach jeder Geste prüfen: Seite nicht vergrößert, nicht neu geladen (die Karte steht weiter, kein Ladebild), keine
   Zeile `KARTE_MELDUNG` (Web-Inspektor über Mac oder Zähler `window.__karteMeldungen`). Bildschirmfotos als
   `karte-024/kn-gesten-iphone-<geste>.png`.
5. Ergebnis hier unter „Gerätelauf“ mit Datum, iOS- und Safari-Version eintragen.

## Gerätelauf

Offen.
