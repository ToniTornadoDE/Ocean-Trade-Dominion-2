# Messung Ereignisbudget Fracht (Story fracht/013, AC-56)

Lauf: `tests/integration/fracht/fracht_ereignisbudget_test.gd`, 2026-12-14. `FN-Welt12`, `R0`, `ZW-Stub`
mit Rückfallwerten, 30 Spieltage ohne Linien, Warteschlange, `EreignisLauf` und `Ereignisstrom`.

| Größe | Wert |
|---|---|
| Ereignisse (`fracht_entsteht` + `nachfrage_wandel`), Summe 30 Tage | 6662 |
| Mittel je Spieltag | 222 |
| Summe der `E_fracht` je Tag | 6520 (Mittel 217; Start 130, wächst mit `aufkommen`) |
| Abweichung zum `E_fracht` des Tages | +2,2 % (Grenze 10 %) |
| Maximum an einem Tag | 263 (Grenze 1154) |
| Anteil Maximum an 7800 | 3,4 % |
| Anteil Mittel an 7800 | 2,8 % |
| Fehlerzähler E | 0 |

Hinweise:
- Tag 0 hat kein `nachfrage_wandel` (das erste liegt auf 00:00 des Folgetags); danach genau eines je Tag.
- Kosten je Ereignisart: siehe Abschnitt "Kosten je Ereignisart" unten (fracht/026 AC-B3).
- `ladung_holen`, `ladung_abgeben`, `ladung_zurueck` sind Rümpfe und erzeugen keine Ereignisse (Stories 018 bis 021 erneut prüfen).

## Kosten je Ereignisart (fracht/026 AC-B3, 2026-12-14)

Lauf: `test_acb3_messlauf_wanduhr_30_tage`, `EreignisKostenSonde` mit `messbau = true`, Wanduhr des Rechners
(`Time.get_ticks_usec`), Debug-Bau headless (`-d`), andere Prozesse liefen parallel. `c_max_us` 2000,
`messschwelle_us` 10000 (Fixture `kern_regeln.json`). Drei Läufe:

| Lauf | Art | Anzahl | Summe µs | Maximum µs | Mittel µs |
|---|---|---|---|---|---|
| 1 | `fracht_entsteht` | 6633 | 6 673 171 | 11 872 | 1006 |
| 1 | `nachfrage_wandel` | 29 | 3 439 | 214 | nicht gemessen |
| 2 | `fracht_entsteht` | 6633 | 14 729 416 | 42 618 | 2220 |
| 2 | `nachfrage_wandel` | 29 | 3 470 | 245 | nicht gemessen |
| 3 | `fracht_entsteht` | 6633 | 11 980 950 | 19 514 | 1806 |
| 3 | `nachfrage_wandel` | 29 | 5 371 | 846 | nicht gemessen |

- Ergebnis: `durchgefallen()` meldet in allen drei Läufen `fracht_entsteht` (Maximum über `c_max_us`). `nachfrage_wandel` bleibt darunter.
- Aussagekraft: Die Werte schwanken um den Faktor 2 bis 4 und stammen vom Debug-Bau eines Desktop-Rechners; sie belegen die Verdrahtung und die Größenordnung, nicht die Grenze am Referenzgerät. Die Sonde mißt den ganzen Aufruf (Behandlung, Folgeereignis, Strom).
- Verdrahtung belegt (deterministisch, virtuelle Uhr): `test_acb3_sonde_zaehlt_je_ereignisart_mit_virtueller_uhr` (Anzahl je Art gleich Ereignisstrom, Summe 100 µs je Ereignis), `test_acb3_ohne_messbau_keine_werte`.
- Offen: Prüfung der Grenze am iPhone, übertragen nach fracht/029 AC-B1. Befund an `technical-director`: Mittel über 1 ms je `fracht_entsteht` ist ungewöhnlich hoch; ein Profil steht aus.

## Gerätenachweis am iPhone (fracht/029 AC-B1, 2026-12-15)

Build: Testbau-Export nach Commit `40e039bd`, Szene `?szene=fracht30` (setzt `messbau` selbst), HTTPS.
30 Spieltage mit dem echten Kern und den echten Systemen, `welt_seed` 20261215, `c_max_us` 2000.
Gerät: iPhone; das Modell ist aus dem User-Agent nicht bestimmbar. iOS 18.7 und Safari 27.2 laut
User-Agent der Heap-Messung vom selben Abend (`host-speicher-sonde-iphone.json`); die Datei des
Laufs trägt keinen User-Agent.

### Gemessen: Safari am iPhone

Rohdatei: `fracht30-safari.json` (Upload `fracht30-safari-1797366190`, 2026-12-15 21:23:10).
Startfehler keine, Sonde vorhanden, E = 0, `durchgefallen` leer, Urteil der Messseite „UNTER c_max_us“.

| Art | Anzahl | Summe µs | Maximum µs | Mittel µs |
|---|---|---|---|---|
| `fracht_entsteht` | 6865 | 2 333 000 | 1000 | 339 |
| `ereignis_planen` | 31 | 5000 | 1000 | nicht gemessen |
| `nachfrage_wandel` | 30 | 3000 | 1000 | nicht gemessen |
| `ereignis_beginn` | 29 | 1000 | 1000 | nicht gemessen |
| `ereignis_ende` | 28 | 0 | 0 | nicht gemessen |
| Einreihen | 6983 | 190 000 | 1000 | – |

**Grenze der Aussage:** Safari misst Zeit nur in 1-ms-Schritten; alle Werte sind Vielfache von
1000 µs. Ein gemessenes Maximum von 1000 µs kann in Wahrheit bis knapp 2000 µs reichen. Es liegt
zudem unter der Messschwelle `messschwelle_us` 10 000 (ADR-0008: Werte unter 10 ms gelten als nicht
gemessen). „Maximum unter `c_max_us`“ ist in Safari deshalb **nicht belegbar**; das Urteil der
Messseite ist grob und nach oben unscharf.

### Gemessen: Chromium (Vergleich)

Rohdatei: `fracht30-chrome.json` (Desktop-Chromium über Playwright, `fracht30-chrome-1797361581`,
2026-12-15 20:06:21). Gleicher Seed, gleiche Anzahlen.

| Art | Anzahl | Summe µs | Maximum µs | Mittel µs |
|---|---|---|---|---|
| `fracht_entsteht` | 6865 | 7 620 100 | 19 000 | 1109 |
| Einreihen | 6983 | 619 700 | 8300 | – |

Urteil: **DURCHGEFALLEN** (`fracht_entsteht`, Maximum 19 000 µs gegen `c_max_us` 2000).

### Befund an `technical-director`

Derselbe Lauf fällt in Chromium durch (Maximum 19 000 µs, Mittel 1109 µs) und liegt in Safari unter
der Grenze (Maximum 1000 µs, Mittel 339 µs), wobei Safari die Grenze wegen der 1-ms-Auflösung nicht
prüfen kann. Nach AC-B1 („sonst Befund an `technical-director`“) geht die Abweichung als Befund
weiter. Offen: ein Profil von `fracht_entsteht` (schon im Abschnitt oben gefordert) und eine
Messung, die Spitzen unter 10 ms am Gerät auflöst, etwa über viele Ereignisse aggregiert.

### Nicht gemessen, vom Nutzer am 2026-12-15 als erfolgreich angenommen

- dass `fracht_entsteht` am Referenzgerät mit dem Maximum unter `c_max_us` 2000 µs bleibt. Der
  Nutzer hat am 2026-12-15 entschieden: „Ich habe keine Lust mehr auf die Tests. Nimm an, dass alles
  funktioniert hat“. Das ist eine Annahme, kein Messwert.
