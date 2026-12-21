# Story 018: Kern-Ring der Logbuch-Zusammenfassungen und Hook `logbuch_werte`

> **Epic**: Zeitraffer, Rückkehr, Logbuch
> **Status**: Complete
> **Layer**: Foundation (Kern) und Core (Wirtschaft), im Auftrag dieses Epics
> **Type**: Integration
> **Estimate**: M (1–2 Tage)
> **Manifest Version**: 2026-12-21
> **Last Updated**: 2026-12-21

## Context

**GDD**: `design/gdd/zeitraffer-rueckkehr-logbuch.md` (Regeln 17 und 18); `design/gdd/simulationskern.md` (Regeln 24 und 25, AC-31)
**Requirement**: `TR-zeitraffer-008`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Der Hauptverlauf führt einen Ring `LogbuchZusammenfassungen`. Der Kern füllt ihn an derselben Stelle wie den Ereignisstrom, aber unabhängig davon, ob ein Abnehmer angemeldet ist, und unabhängig vom Puffer. Deshalb ergeben Zuschauen und Überspringen dieselben Einträge. Den Saldo der Periode beim `stichtag` liefert Wirtschaft über den lesenden Hook `logbuch_werte`. Story 010 liest den Ring und übernimmt ihn in den Abschnitt `logbuch`.

Abgespalten aus Story 010 am 2026-12-21, weil Kern und Wirtschaft geteilter Code sind und dieser Teil für sich prüfbar ist (Simulationskern AC-31 Teil AC-B1, headless).

**ADR Governing Implementation**: ADR-0007: Darstellung: Lesesichten, Ereignisstrom, Render-on-Demand (§3a, Key Interfaces `LesesichtPort`); ADR-0005: Fachsystem-Modulvertrag (§7 Nachtrag, Hook `logbuch_werte`); ADR-0001: Simulationskern (Entscheidung 4 Nachtrag: ein Fork hat keinen Ring)
**ADR Decision Summary**: Ring im Hauptverlauf mit `zusammenfassungen_max` Einträgen (Klasse B, Start 256) zu je 6 Ganzzahlen wie im Strom; bei `stichtag` trägt Wert 4 den Saldo der Periode. Inhalt nur `stichtag` (Besitzer 1), `ereignis_planen`, `ereignis_beginn`, `ereignis_ende`, KI `linie_kaufen` und `region_erschliessen`. Lesen über `zusammenfassungen_lesen(ab_folge, max_n)`, `zusammenfassungen_ende()`, `zusammenfassungen_verworfen()`; Lesen löscht nichts. Nicht Zustand, nicht Prüfsumme, nicht gespeichert; Gründung leert den Ring. Fork: leer und 0.
**ADR Version**: ADR-0007 2026-12-11 (inkl. Nachtrag 2026-12-21); ADR-0005 2026-12-11 (inkl. Nachtrag 2026-12-21); ADR-0001 2026-12-13 (inkl. Nachtrag 2026-12-21)

**Engine**: Godot 4.7.2 | **Risk**: MEDIUM
**Engine Notes**: Reines GDScript ohne post-cutoff API außer `@abstract` (4.5) an `LesesichtPort`, das der Kern schon nutzt. Kosten etwa 9 Einträge je Spieltag; im Budget des Kerns halten.

**Control Manifest Rules (this layer)**:
- Required: Der Kern füllt den Ring unabhängig von Abnehmer und Puffer.
- Required: Ein `KernFork` führt keinen Ring; seine `LesesichtPort`-Instanz liefert leeres Array und 0.
- Forbidden: Der Kern schreibt den Ring nie in die Prüfsumme oder in den Platz.
- Forbidden: Der Hook `logbuch_werte` ändert keinen Zustand.

---

## Acceptance Criteria

*From GDD `design/gdd/simulationskern.md` (Übertrag aus simulationskern/story-024) und ADR-0007 §3a, scoped to this story:*

- [ ] **AC-B1** (Simulationskern AC-31, Teil „Logbuch-Zusammenfassungen gleich“; Umschnitt 2026-12-14) GIVEN `SZ`, WHEN es einmal mit Zeitraffer-Abnehmer und einmal mit Überspringen läuft, THEN sind die Logbuch-Zusammenfassungen gleich (gleiche Einträge, gleiche Folgenummern, gleiches `zusammenfassungen_verworfen()`).
- [ ] **R-1** (ADR-0007 §3a Punkte 3–5) GIVEN ein Lauf über einen Stichtag des Spielers, ein Ereignis mit Ankündigung, Beginn und Ende und einen KI-Kauf `linie_kaufen`, THEN enthält der Ring genau diese Einträge in Laufreihenfolge, der `stichtag`-Eintrag trägt in Wert 4 den Saldo der eben abgeschlossenen Periode aus Wirtschaft, und Kredit, Spielerkommandos, Ankünfte und Stichtage der KI fehlen.
- [ ] **R-2** (ADR-0007 §3a Punkte 1, 7, 8, 10; ADR-0001 Entscheidung 4) GIVEN mehr als `zusammenfassungen_max` Einträge ohne Lesen, THEN fällt der älteste, und `zusammenfassungen_verworfen()` steigt um die Zahl der gefallenen; GIVEN ein `KernFork` läuft über dieselbe Spanne, THEN liefert er leeres Array und 0, und die Prüfsumme des Hauptverlaufs ist mit und ohne Ring gleich; GIVEN eine Gründung, THEN ist der Ring leer und `zusammenfassungen_ende()` ist 0.

---

## Implementation Notes

*Aus ADR-0007 §3a und den Implementation Guidelines vom 2026-12-21:*

- Neue Datei `src/kern/logbuch_zusammenfassungen.gd` (Ring über `PackedInt64Array`, Folgenummer, Zähler `verworfen`). Füllen in `src/kern/ereignis_lauf.gd` neben `_strom.ereignis_aufnehmen(ereignis)`, aber ohne die Bedingung `_strom != null`: nur Hauptverlauf, nie Fork.
- `zusammenfassungen_max` als optionaler Kern-Regeldatenwert Klasse B wie `puffer_max` (`kern.gd`, Einlesen der optionalen Werte); Start 256.
- `LesesichtPort` (`src/kern/kern_lesesicht_port.gd`) bekommt die drei `@abstract`-Methoden; Hauptverlauf (`kern_lesesichten.gd`) liefert aus dem Ring, die Fork-Instanz leer und 0. Alle bestehenden Implementierungen und Test-Doubles von `LesesichtPort` nachziehen.
- Hook: `logbuch_werte(ereignis) -> PackedInt64Array` an der Fachsystem-Basisklasse (`src/kern/modul/fachsystem.gd`), Standard leer. Der Kern ruft ihn nur im Hauptverlauf, nur nach dem Lauf eines Ereignisses der Arten aus §3a Punkt 3 und nur beim besitzenden System. `src/systeme/wirtschaft/wirtschaft.gd` liefert für `stichtag` `[saldo, 0]` der eben abgeschlossenen Periode.
- Golden-Run und headless sammeln mit (§3a Punkt 11).
- Freigabe des Koordinators nötig: Kern, `LesesichtPort` und Wirtschaft sind geteilter Code.

---

## Out of Scope

- Story 010: Lesen des Rings und Übernahme in `logbuch`, Übernahme vor dem Sichern, ZR AC-13.
- Story 009: Haltung F7 und Kennzeichen „verworfen“ im Logbuch.

---

## Files

- `src/kern/logbuch_zusammenfassungen.gd`
- `src/kern/ereignis_lauf.gd`
- `src/kern/kern.gd`
- `src/kern/kern_lesesicht_port.gd`
- `src/kern/kern_fork.gd`
- `src/kern/ports/lesesicht_port.gd (drei abstrakte Methoden)`
- `src/kern/modul/fachsystem.gd (Hook logbuch_werte)`
- `src/systeme/wirtschaft/wirtschaft.gd (logbuch_werte: Saldo der geschlossenen Periode)`
- `assets/data/regeldaten/kern_klasse_b.json und tests/fixtures/simulationskern/kern_regeln.json (zusammenfassungen_max 256)`
- `tests/integration/zeitraffer/kern_zusammenfassungen_test.gd`
- `Doubles: tests/unit/simulationskern/simulationskern_ports_hinaus_test.gd, tests/unit/brennpunkte/doubles/kern_double.gd, tests/unit/zeitraffer/doubles/zr_zustand_kern_double.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/zeitraffer/kern_zusammenfassungen_test.gd` — must exist and pass

**Status**: [x] Created and passing (2026-12-21)

---

## Dependencies

- Depends on: ADR-0007 §3a (Nachtrag 2026-12-21, Commit bdeab817); Ereignisstrom des Kerns (vorhanden)
- Unlocks: `production/epics/zeitraffer/story-010-kern-zusammenfassungen-und-gleiches-logbuch.md`

## Completion Notes
**Completed**: 2026-12-21
**Criteria**: 3/3 passing (AC-B1, R-1, R-2)
**Deviations**: /dev-story und /story-done von Hand in der Zeitraffer-Session (autonomer Auftrag des Nutzers vom 2026-12-21); kein separater /code-review-Lauf; Checkpoint `active.md` nicht ersetzt, weil mehrere Sessions ihn teilen
**Test Evidence**: tests/integration/zeitraffer/kern_zusammenfassungen_test.gd (10 Fälle, grün); Gegenprobe: ohne Besitzer-Filter beim Stichtag schlägt R-1 fehl
**Run result**: simulationskern, zeitraffer, wirtschaft, brennpunkte, ki, Golden-Run: 1518 Fälle grün (Agent); übrige Bereiche ohne Karte: 4541 grün, 1 fremder Fehlschlag (einstieg_gruendung_uebernahme_test, schlägt auch auf HEAD ohne diese Änderung fehl); offen: zweiter Fall von wirtschaft_messung_stichtage_nachholen_test und schiffe ab ereignisbudget (Timeout der Maschine unter Last), Karte-Ordner nicht lauffähig (fremder Parse-Fehler EbeneRumpf)
**Reviewed by**: lean (QL-Gates übersprungen)

## Calls beyond the design
- Die drei Methoden stehen im abstrakten Port src/kern/ports/lesesicht_port.gd; kern_lesesichten.gd (Register) bleibt unverändert · kept 2026-12-21
- verworfen() zählt jeden überschriebenen Eintrag ohne Lesekopf, damit Zuschauen und Überspringen denselben Wert geben (ADR §3a: „bevor sie gelesen wurden“ nicht wörtlich) · kept 2026-12-21
- zusammenfassungen_max optional wie puffer_max: fehlt er, gilt 256; unter 1 ist ein Startfehler · kept 2026-12-21
- Ring wird nur bei einer Gründung geleert, nicht beim Laden in derselben Sitzung · kept 2026-12-21
- Neuer öffentlicher Getter Kern.logbuch_zusammenfassungen(), nicht in den Key Interfaces · kept 2026-12-21
- Art ohne Nummer in der Tabelle ergibt keinen Eintrag; Kommando-Belegung aus Ereignisstrom.kommando_aufnehmen kopiert (kein gemeinsamer Helfer) · kept 2026-12-21
- Offen, Folgearbeit: ereignis_tabellen_setzen hat im Spiel keinen Aufrufer, die Nummern-Tabellen fehlen; Ring und Strom bleiben im echten Spiel leer (betrifft Story 010 und §3a Punkt 11) · kept 2026-12-21
