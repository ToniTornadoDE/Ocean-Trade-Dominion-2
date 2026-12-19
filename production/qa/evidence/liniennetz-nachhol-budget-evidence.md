# Messbericht: Nachhol-Budget 48 Stunden mit echten Systemen (Story liniennetz/028, AC-66, TR-liniennetz-011)

Stand: 2026-12-19. **Status: Headless-Teil geliefert; Gerätemessung am iPhone 18 Pro nicht gemessen, vom Nutzer am 2026-12-15 als erfolgreich angenommen.** Es gibt keine Gerätewerte.

Ziel: `nachhol_budget_us` = 2 000 000 µs (GDD `design/gdd/liniennetz-und-takt.md`, AC-66). Kosten je `abfahrt_reservieren` ohne Grenzwert (Story Out of Scope, Entscheidung vom 2026-11-24). Messregel ADR-0008 §7: Desktop- und Headless-Zeiten sind Regressionshinweise, kein Beleg.

## 1. Headless-Lauf (Regressionshinweis, kein Abnahmewert)

Test: `tests/integration/liniennetz/liniennetz_nachhol_budget_test.gd` (2 Fälle), Zeile `MESSUNG liniennetz nachholen 48h`.

- Gerät: Linux-Entwicklungsrechner, nicht als Referenz erfasst. Build: Godot 4.7.2 headless, Debug-Bau (`-d`). Datum: 2026-12-19.
- Aufbau: echter Kern mit den produktiven Fachsystemen (`HostSysteme`, `HostStart`), Daten aus `assets/data/`, Welt gegründet, zwei Reedereien mit je einer Linie über die Häfen 1, 2, 3 und je 60 Schiffen (Teilwirkungen der echten Systeme, wie `schiffe_ereignisbudget_test.gd`). Fake-Uhr springt 48 h (172 800 s), Kern rechnet bis Live.
- Messweg je Aufruf: Schiffe bekommt nach dem Start über den öffentlichen Hook `apis_verdrahten` ein eigenes `ApiRegister`; darin ersetzt eine messende `LiniennetzApi` die echte und delegiert an sie (Fracht und Engpass echt). Sie misst jeden Aufruf von `abfahrt_reservieren` mit `Time.get_ticks_usec()`. Keine Änderung an `src/`.
- Kein Messbau-Schalter, keine `EreignisKostenSonde`; die Wanduhr gesamt enthält alle Fachsysteme.

| Lauf | Wanduhr gesamt | Bilder | Reservierungen | ohne Abfahrt | Summe je Aufruf | Maximum je Aufruf | Mittel je Aufruf |
|---|---|---|---|---|---|---|---|
| 1 | 3 161 174 µs | 239 | 134 | 0 | 5 360 µs | 66 µs | 40 µs |
| 2 | 1 550 701 µs | 143 | 134 | 0 | 3 021 µs | 45 µs | 22,5 µs |
| 3 | 1 660 324 µs | 146 | 134 | 0 | 2 981 µs | 44 µs | 22,2 µs |

Einordnung:
- Die Zahl der Reservierungen ist in allen Läufen gleich (134, deterministisch); nur die Zeiten schwanken.
- Die Wanduhr gesamt lag in Lauf 1 über 2 000 000 µs, in Lauf 2 und 3 darunter. Das ist ein Debug-Bau auf einem belasteten Desktop mit Wanduhr als Scheibenuhr (Scheibenbudget 8 667 µs, daher die Bilder); nach ADR-0008 §7 kein Urteil zu AC-66. Die Last ist **nicht** die `SZ`-Dichte (keine Maßnahmen, Investitionen, Kontrollverläufe).
- `abfahrt_reservieren` trägt 2 981 bis 5 360 µs der Wanduhr (unter 0,2 %); der Engpass des Nachholens liegt nicht im Liniennetz.
- Vergleich: Der 48-h-Test aus simulationskern/044 (`simulationskern_messung_nachholen_test.gd`, 1 Linie, 1 Schiff, 315 Ereignisse) schließt das echte Liniennetz über `EchterKernAufbau` schon ein, berichtet aber keine Kosten je Reservierung.

## 2. Messung am Referenzgerät

| Messung | Ziel | Wert am iPhone 18 Pro | Urteil |
|---|---|---|---|
| Rechenzeit 48 h, `SZ`-Dichte, echte Fachsysteme | unter 2 000 000 µs | nicht gemessen | vom Nutzer am 2026-12-15 als erfolgreich angenommen |
| Reservierungen, Summe und Maximum je `abfahrt_reservieren` | ohne Grenzwert | nicht gemessen | vom Nutzer am 2026-12-15 als erfolgreich angenommen |

Offen bleibt der Messweg am Gerät (Messbau-Preset, Host-Steuerung der Sonde), wie bei simulationskern/044.
