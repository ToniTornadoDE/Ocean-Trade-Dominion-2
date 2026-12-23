# Story 076: Ein langes Bild zählt höchstens 100 ms auf die Speicherfristen

> **Epic**: Simulationskern
> **Status**: In Review
> **Layer**: Foundation
> **Type**: Integration
> **Estimate**: S (wenige Stunden)
> **Manifest Version**: 2026-12-21
> **Last Updated**: 2026-12-23 (umgesetzt, In Review)

## Context

**GDD**: `design/gdd/simulationskern.md` (AC-73, Tuning Knobs `frist_bild_max_ms`), `design/gdd/spielstand.md` (`platz_frist_ms`)
**Requirement**: keine eigene TR-ID; Nachtrag zu ADR-0003 §6

Eine Bestätigung des Speichers braucht mehrere Bilder, weil der Browser die Schritte einer Transaktion zwischen den Bildern zustellt. Die Fristen zählten die volle Dauer jedes Bildes. Bei Bildern über etwa 300 ms lief `journal_frist_ms` ab, obwohl der Speicher arbeitete, und der Kern sperrte bis zum Neuladen.

**ADR Governing Implementation**: ADR-0003 (§6, Nachtrag „Lange Bilder“ vom 2026-12-22, vom Nutzer freigegeben)
**ADR Decision Summary**: Je Iteration zählen höchstens `frist_bild_max_ms` auf `journal_frist_ms` und `platz_frist_ms`. Der Zähler des Hosts und `nachhol_sicherung_s` bleiben unverändert.

**Engine**: Godot 4.7.2 | **Risk**: LOW

---

## Acceptance Criteria

- [x] **AC-1** Mit `frist_bild_max_ms` 100 sperren Bilder von 700 ms den Kern erst in dem Bild, in dem die gekürzte Summe `journal_frist_ms` überschreitet. Das gilt, ob der Wert vor oder nach dem Bau der Frist gesetzt wird.
- [x] **AC-2** Dieselbe Kürzung gilt für `platz_frist_ms`, auch bei der Gründung.
- [x] **AC-3** Der Wert steht nur in `assets/data/regeldaten/kern_klasse_b.json`. Fehlt er oder ist er 0, startet der Host mit einem Fehler, der den Schlüssel nennt.
- [x] **AC-4** Bestätigt der Speicher nie, sperrt der Kern weiter, und die Gründung meldet weiter „Speichern nicht möglich“.
- [x] **AC-5** `nachhol_sicherung_s` zählt unverändert die volle sichtbare Zeit.

---

## Implementation Notes

- `JournalFrist` und `PlatzSchreiber` kürzen den Zuwachs zwischen zwei Meldungen selbst. Ohne gesetzten Wert zählt jede Meldung voll.
- `Kern` merkt sich den Wert und gibt ihn jeder neu gebauten Frist. `Spielstand`, `SpielstandGruendung` und `HostGruendung` tun dasselbe für ihren Schreiber.
- AC-5: `Kern._nachholen` ist nicht geändert; die vorhandenen Tests dazu laufen weiter.

## Test Evidence

| AC | Test |
|---|---|
| AC-1, AC-4 | `tests/unit/simulationskern/simulationskern_journal_frist_bild_test.gd`, `tests/integration/simulationskern/simulationskern_kern_gruendung_journal_test.gd` |
| AC-2, AC-4 | `tests/unit/spielstand/spielstand_platz_frist_bild_test.gd` |
| AC-3 | `tests/integration/host/host_klasse_b_test.gd` |
| AC-5 | `tests/integration/spielstand/spielstand_kern_sicherungspunkte_test.gd` (`test_ac17_…`, ohne und mit Höchstwert 100) |

Regression: `simulationskern` und `spielstand` (unit und integration) sowie `host` (unit und integration), 2144 Fälle, 0 Fehler, 0 nicht bestanden. Auf dem Stand des Commits noch einmal die Fristtests und `host`: 619 Fälle, 0 nicht bestanden. Keine volle Suite.

Regression am 2026-12-23 auf 779c51e3 plus Nachweis-Story 023: `nachweis`, `prognose`, `host`, `simulationskern`, `spielstand` (unit und integration), 2967 Fälle, 0 nicht bestanden. Keine volle Suite. Den Fall zu AC-5 trägt der Test seit dem 2026-12-23; er lief danach einzeln, grün.

### Messung im Browser

Chromium mit Software-Grafik, 390 × 844, Rückkehr nach 48 h, je ein Lauf. „Bestätigt nach“: Auftrag bis Abschluss des später bestätigten der beiden kleinen Einträge. Bilder: [Rückkehr](../../qa/evidence/simulationskern-076-frist-lange-bilder.png), [Gründung](../../qa/evidence/simulationskern-076-gruendung-platzfrist.png). „Vorher“ stammt vom Bau 124dab8.

| Fall | vorher | jetzt | bestätigt nach |
|---|---|---|---|
| ohne Bremse | läuft | läuft | 0,7 s |
| Bilder 450 ms | gesperrt | läuft | 5,5 s |
| Bilder 700 ms | gesperrt | läuft | 8,5 s |
| Bilder 900 ms | gesperrt | läuft | 10,9 s |
| CPU 6-fach gebremst, Faktor 3 | gesperrt | läuft | 3,2 s |
| Bestätigung 0,5 s zurückgehalten | nicht gemessen | läuft | |
| ein einzelnes Bild von 900 ms | läuft | läuft | |
| Tab 6 s verborgen (Signal nachgestellt) | läuft | läuft | |
| Seite 6 s angehalten, ohne Signal | läuft | läuft | |
| Bestätigung 3 s zurückgehalten, flüssige Bilder | gesperrt | gesperrt, wie gewollt | |
| Speicher bestätigt nie | gesperrt | gesperrt, wie gewollt | nie |
| Speicher bestätigt nie, Bilder 700 ms | nicht gemessen | gesperrt, wie gewollt | nie |
| Gründung, Bilder 900 ms | nicht gemessen | gegründet | |
| Gründung, Platz bestätigt nie | nicht gemessen | „Speichern nicht möglich“ | nie |
| Gründung, Platz bestätigt nie, Bilder 700 ms | nicht gemessen | „Speichern nicht möglich“ | nie |

Grenzen: Bei „Bilder 900 ms“ lief das Nachholen nach 60 s noch; alle Einträge waren bestätigt, nichts war gesperrt. Beim gebremsten Prozessor waren die Bilder am Ende um 75 ms lang, kürzer als bei der ersten Messung. Die Bildlängen 450 bis 900 ms sind künstlich.

## Files

- `src/kern/journal_frist.gd`, `src/kern/kern.gd`
- `src/spielstand/platz_schreiber.gd`, `src/spielstand/spielstand.gd`, `src/spielstand/gruendung.gd`
- `src/host/host_klasse_b.gd`, `src/host/host_gruendung.gd`, `src/host/host.gd`
- `assets/data/regeldaten/kern_klasse_b.json`

## Offen

- Echtes Telefon und iPhone: nicht gemessen. Der Wert 100 ist vorläufig.
- Preis der Regel: Ein echter Ausfall erscheint bei langen Bildern später, rechnerisch nach etwa 14 s bei 700 ms je Bild.
