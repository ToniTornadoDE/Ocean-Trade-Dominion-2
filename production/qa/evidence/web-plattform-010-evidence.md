# Evidence web-plattform/010: Tippflächen für Datei sichern, Datei wählen und Text kopieren

**Lauf**: 2026-12-22. Web-Export Preset „Testbau“ (Debug, Codestand von 5f2c6f76), Szene `?szene=tippflaechen`, statischer Server auf dem eigenen Rechner, Chromium über das Playwright-Plugin, 390×844. Die Szene nutzt die echte `WebPlattform` und druckt jedes Signal in die Konsole. Die Tippflächen im Spielstand-Sheet gibt es noch nicht (Epic Entscheidungs-Oberfläche).

`navigator.share` und `navigator.canShare` fehlen in diesem Chromium. Das Teilen-Menü ist deshalb **nicht echt gemessen**: `share` und `canShare` waren gestellt.

| Fall | Erwartet | Ergebnis |
|---|---|---|
| Lage | drei durchsichtige Elemente über den Rechtecken, oberstes Element am Tipp-Punkt | Deckkraft 0, 20/40/350×80, 20/140/350×80, 20/240/350×80; oberstes Element ja |
| „Datei sichern“ ohne Teilen | echter Download, `ok` | `otd-2026-12-22.otd`, Bytes `0, 255, 10, 13, 128` unverändert; ein `ok` |
| „Text kopieren“ | 12 500 Zeichen in der Zwischenablage, `ok` | 12 500 Zeichen, gleich; ein `ok` |
| Klick auf „Datei wählen“ | Dateidialog öffnet sich | Dialog bei jedem von fünf Klicks |
| Datei gewählt | Inhalt bytegleich, `ok` | 5 Byte, SHA-256 gleich |
| Dieselbe Datei noch einmal | wieder ein `ok` | ein `ok` |
| Leere Datei | `ok` ohne Daten | `ok`, 0 Byte |
| 4 194 304 Byte (Grenze) | `ok`, bytegleich | 4 194 304 Byte, SHA-256 gleich |
| 4 194 305 Byte | `zu_gross`, keine Daten | `zu_gross`, 0 Byte |
| Dialog abgebrochen (`cancel`-Ereignis gestellt) | `abgebrochen` | `abgebrochen` |
| Teilen gelingt (gestellt) | `ok`, kein Download | `ok`, 0 Downloads |
| Teilen vom Spieler abgebrochen (gestellt, `AbortError`) | `abgebrochen`, kein Download | `abgebrochen`, 0 Downloads |
| Teilen abgelehnt (gestellt, `NotAllowedError`) | Download als Rückfall, `ok` | `ok`, 1 Download |
| Aufruf in der Geste | `navigator.userActivation.isActive` beim Aufruf von `share` | in allen drei Fällen wahr |
| Zwei Tipps während einer laufenden Kopie, dann Fläche entfernt | genau ein Ergebnis | ein `ok`, kein Element mehr im Dokument |
| Ohne `navigator.clipboard` | `gescheitert` | `gescheitert` |
| Fokus nach den Tipps | Canvas; Taste kommt bei Godot an | Canvas; Taste gemeldet |

Die Dateien wurden nach dem Öffnen des Dialogs in einem zweiten Lauf direkt am `<input>` gesetzt, weil der Dialog das Plugin anhält. Konsole ohne Fehler. Screenshot: `web-plattform-010-szene.png` (am Ende des Laufs, 600×844; Rechtecke der Szene, die Flächen selbst sind durchsichtig).

**Gerätelauf iPhone (P11 bis P16):** nicht gemessen.
