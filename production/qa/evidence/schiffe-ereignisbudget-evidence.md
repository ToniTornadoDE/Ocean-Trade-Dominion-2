# Ereignisbudget je System und `flotte_max` (Story schiffe/034, TR-schiffe-009)

Stand: 2026-12-19. **Status: Headless-Teil geliefert; Gerätemessung nicht gemessen, vom Nutzer am 2026-12-15 als erfolgreich angenommen.** Es gibt keine Gerätewerte.
Gerätemessung trägt der Koordinator ein.

## Headless-Lauf (nur Regressionshinweis, kein Beleg; ADR-0008 §7)

Test: `tests/integration/schiffe/schiffe_ereignisbudget_test.gd`, 2026-12-19. Echter Kern mit den produktiven
Fachsystemen (`HostSysteme`, `HostStart`), Messbau an, Sonde `EreignisKostenSonde` mit Wanduhr des Rechners
(`Time.get_ticks_usec`), Debug-Bau headless (`-d`). Daten aus `assets/data/`, `c_max_us` 2000, `messschwelle_us` 10000.
Last: 7 Spieltage live in Schritten zu 1 h, zwei Reedereien mit je einer Linie und 60 Schiffen (Teilwirkungen der
echten Systeme). Warmlauf plus 5 Läufe; die Zählung ist in allen Läufen gleich (deterministisch), nur die Zeiten schwanken.

Die Last ist **nicht** die Last aus Story 032 und nicht `SR` mit Doubles: `SR` (`SrLauf`) ruft die Handler ohne
Sonde, und die Last 3500 Schiffe hat keinen Kern. Der Kernlauf zeigt die echte Verdrahtung mit echten Handlern.

| Lauf | Art | Anzahl | Summe µs | Maximum µs | Mittel µs |
|---|---|---|---|---|---|
| 1 | `liegezeit_ende` | 228 | 1 054 591 | 9879 | 4625 |
| 1 | `abfahrt` | 110 | 270 682 | 3641 | 2460 |
| 1 | `ankunft` | 108 | 704 142 | 11 759 | 6519 |
| 2 | `liegezeit_ende` | 228 | 1 053 267 | 11 110 | 4619 |
| 2 | `abfahrt` | 110 | 264 397 | 3476 | 2403 |
| 2 | `ankunft` | 108 | 708 538 | 17 797 | 6560 |
| 3 | `liegezeit_ende` | 228 | 1 038 110 | 9460 | 4553 |
| 3 | `abfahrt` | 110 | 272 231 | 5268 | 2474 |
| 3 | `ankunft` | 108 | 695 982 | 13 732 | 6444 |
| 4 | `liegezeit_ende` | 228 | 1 038 756 | 11 151 | 4555 |
| 4 | `abfahrt` | 110 | 267 913 | 3850 | 2435 |
| 4 | `ankunft` | 108 | 687 794 | 11 542 | 6368 |
| 5 | `liegezeit_ende` | 228 | 1 022 462 | 9477 | 4484 |
| 5 | `abfahrt` | 110 | 263 760 | 2851 | 2397 |
| 5 | `ankunft` | 108 | 693 505 | 12 656 | 6421 |

- Alle drei Arten liegen über der Messschwelle (Summe >= 10 000 µs); der Mittelwert ist damit "gemessen".
- Die Sonde misst den ganzen Aufruf (Behandlung, Folgeplan, Strom), im Debug-Bau eines Desktop-Rechners, mit
  parallelen Prozessen. Die Mittel 2,4 bis 6,5 ms je Ereignis liegen weit über dem Rest von 30,6 µs. Der Wert sagt
  nichts über das iPhone; er zeigt nur, dass die Größenordnung des Debug-Baus nicht als Maß taugt.
- Maximum über `c_max_us` 2000 µs: in allen 5 Läufen für alle drei Arten (`durchgefallen()`). Das ist ein
  Desktop-Debug-Hinweis, nach AC-4 kein Urteil; Fracht fiel im Desktop-Lauf ebenso durch und lag in Safari unter der
  Grenze (`fracht-ereignisbudget.md`).

## Flottengrenze neben `flotte_max` (AC-3)

Test `test_ac3_flotte_grenze_neben_flotte_max_aus_den_regeldaten` (Rechnung, keine Zeit):

| Größe | Wert |
|---|---|
| `ereignisse_pro_tag` (Platzhalter) | 26 000 |
| `anteil_schiffe_pm` (Regeldaten) | 700 |
| `besitzer_anz` | 2 |
| `e_schiff_max` (ungünstigster MVP-Fall) | 34 |
| `flotte_grenze` | 267 |
| `flotte_max` (Regeldaten) | 150 |

`flotte_max` 150 liegt unter `flotte_grenze` 267: kein Befund aus der Rechnung. Der gemessene Wert aus Story 033
(`ereignisse_pro_tag` 40,4, Zählwert aus `SR` über 7 Tage, `schiffe-geraetebudget-evidence.md`) ist ein Mittel über
7 Schiffe, keine Last; er ersetzt den Platzhalter erst nach Entscheidung des `technical-director` und wird hier nicht
in `flotte_grenze` eingesetzt. Die Entscheidung über `flotte_max` liegt beim `technical-director`; der Test ändert
den Datenwert nicht.

## Offen: Gerätemessung am iPhone (AC-1, AC-2, AC-4)

- **AC-1**: 5 Läufe nach Warmlauf mit dem Messbau auf dem iPhone, Last aus Story 032, `SR` mit echten Handlern.
  Dazu fehlt eine Messseite im Testbau, die die Sonde je Art ausgibt (wie `?szene=fracht30`); Story 034 schreibt
  keinen neuen Sensor, die Seite gehört dem Epic `host`. Die Dateien `schiffe-ereignisbudget-lauf-1.json` bis `-5.json`
  fehlen.
- **AC-2**: Anteil von Schiffe in µs je Ereignis und in Prozent der 30,6 µs: **nicht gemessen**, keine Zahl
  eingetragen. Der Bericht schlägt keine Aufteilung auf andere Systeme vor.
- **AC-4**: Ob ein Einzelereignis am Gerät `c_max_us` überschreitet, ist offen. Safari löst nur 1000 µs auf; ein
  Maximum unter 2000 µs ist dort schwer zu belegen (siehe Fracht-Evidenz).
