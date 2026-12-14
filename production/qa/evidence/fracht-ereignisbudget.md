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
