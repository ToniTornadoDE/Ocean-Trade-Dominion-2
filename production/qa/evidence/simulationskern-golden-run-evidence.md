# Golden-Run: Headless, Chrome und Safari (Story simulationskern/043, AC-49 und AC-50)

Stand: 2026-12-15. Build: Testbau-Export nach Commit `40e039bd` (Prüfung der System-Zähler über
`fehlerzaehler()` und Seed in der Prüfsumme). Szene `?szene=golden`, Auslieferung über HTTPS.

## Gerät und Umgebungen

| Umgebung | Quelle | Ergebnisdatei |
|---|---|---|
| Headless (Referenz) | Szene headless, Rechner | `simulationskern-golden-run-headless.json` |
| Chrome | Desktop-Chromium über Playwright, Lauf 2026-12-15 20:03:42 | `simulationskern-golden-run-chrome.json` |
| Safari | iPhone, Safari-Tab, Upload 2026-12-15 21:21:58 (`golden-safari-1797366118`) | `simulationskern-golden-run-safari.json` |

Gerät: iPhone; das Modell ist aus dem User-Agent nicht bestimmbar. iOS 18.7 und Safari 27.2 stehen im
User-Agent `iPhone OS 18_7 … Version/27.2` der Heap-Messung vom selben Abend
(`host-speicher-sonde-iphone.json`). Die Golden-Run-Datei selbst trägt keinen User-Agent.

## Gemessen

Alle drei Umgebungen liefern je Seed dieselbe Prüfsumme (als Text), E = "0" und alle neun
System-Zähler (`engpass`, `ereignisse`, `fracht`, `identitaet`, `investitionen`, `ki`, `liniennetz`,
`schiffe`, `wirtschaft`) = "0".

| Seed | Headless | Chrome | Safari | E (alle) |
|---|---|---|---|---|
| 1 | 2300200898415983591 | 2300200898415983591 | 2300200898415983591 | 0 |
| 20261213 | 2539061654195117746 | 2539061654195117746 | 2539061654195117746 | 0 |
| 4294967295 | 599065849719620370 | 599065849719620370 | 599065849719620370 | 0 |

Sonden (AC-49), in allen drei Umgebungen gleich:

- `breite_64` = 9223372036854775807 (2^62 + (2^62 − 1))
- Bereichsgrenzen `0`, `4294967295`, `9223372036854775807`, `-9223372036854775808`
- 18 MurmurHash3-Vektoren gleich, `murmur3_alle_gleich` = true

Urteil: **AC-49 und AC-50 bestanden, gemessen.** Kein Teil dieser Story beruht auf einer Annahme.

## Ersetzte Datei

Die frühere `simulationskern-golden-run-safari.json` (Upload 19:44:02, `golden-safari-1797360242`)
stammte aus dem alten Build vor `40e039bd`: alle Seeds 1189712182773864908 und `system_zaehler` leer
(`{}`). Sie ist ungültig (Befund in den Completion Notes der Story) und wurde am 2026-12-15 durch den
Lauf von 21:21:58 überschrieben. Die Rohdatei des neuen Laufs liegt außerhalb des Repos im
Server-Protokoll `20261215-212158-555348-golden-safari-1797366118.json`.

## Grenzen

- Chrome lief als Desktop-Chromium unter Playwright, nicht auf dem iPhone.
- Die Fixture schreibt keine Referenzwerte fest; schiffe/015 und simulationskern/058 können die
  Ereignisfolge und damit die Summen verschieben. Dann muss der Golden-Run neu laufen.
