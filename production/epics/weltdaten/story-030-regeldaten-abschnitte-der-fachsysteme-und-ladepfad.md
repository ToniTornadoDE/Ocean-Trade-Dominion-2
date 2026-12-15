# Story 030: Regeldaten-Abschnitte von Liniennetz, Schiffe, Engpass, Fracht, Wirtschaft und ihr Ladepfad

> **Epic**: Weltdaten
> **Status**: Complete
> **Layer**: Foundation
> **Type**: Config/Data
> **Estimate**: M (4 bis 8 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-15 (angelegt durch technical-director, Entscheidung zu host/024 AC-2, Lücke C)

## Context

**GDD**: `design/gdd/weltdaten.md`; Tuning Knobs bzw. Formulas „Regeldaten (Klasse A)“ in `liniennetz-und-takt.md`, `schiffe-und-reisen.md`, `engpass-und-grundsaetze.md`, `fracht-und-nachfrage.md`, `wirtschaft-und-abrechnung.md`
**ADR Governing Implementation**: ADR-0004 (§2 Abschnitte, §5 Ladeprüfung mit Kreuzprüfungen)

**Engine**: Godot 4.7.2 | **Risk**: LOW
**Engine Notes**: Keine Post-Cutoff-API; Zahlen über den eigenen Ganzzahl-Parser, nie über JSON-Zahlen.

`regeldaten.json` trägt nur `ereignisse` und `welt`. Die fünf Klassen `LiniennetzRegeldaten`, `SchiffeRegeldaten`, `EngpassRegeldaten`, `FrachtRegeln` und `WirtschaftRegeldaten` haben je `ABSCHNITT` und `aus_abschnitt`, aber keine Datenquelle und keinen Ladepfad. Der Auftrag nannte vier; `WirtschaftRegeldaten` fehlt ebenso.

Entscheidung technical-director (2026-12-15), Muster `ereignisse` in `src/welt/lader.gd`:
- **Form:** je System ein Abschnitt auf oberster Ebene des Bündels unter seinem `ABSCHNITT`-Schlüssel (`liniennetz`, `schiffe`, `engpass`, `fracht`, `wirtschaft`), mit den Feldnamen, die das jeweilige `aus_abschnitt` liest; Zahlen als Text wie im übrigen Bündel; je Abschnitt ein `abdruck`.
- **Quelle:** Werte in `assets/data/regeldaten/quelle/regeldaten_quelle.json`; `regeldaten.json` und `abdruecke.json` erzeugt das Bauwerkzeug (wie weltdaten/029), nie von Hand. `regeldaten_version` steigt.
- **Ladepfad:** `RegeldatenLader.laden` ruft nach Stufe 2 die `aus_abschnitt` in fester Reihenfolge: `schiffe`, dann `engpass` (mit `grund_s`, `je_teu_s` aus Schiffe und Kapazität max/min aus den Schiffsklassen der Welt), `fracht` (mit den Hafenkennungen der Welt), `liniennetz`, `wirtschaft`. Ein Fehler ist ein Verstoß Klasse A mit Abschnitt und Wertname: kein Kern, kein Spielstand (host.gd, ADR-0003 §2). Die typisierten Objekte liegen am `LadeBefund` neben `ereignis_regeln`; der Host reicht sie an die Konstruktoren (host/026). Kein Fachsystem liest die Datei selbst.

---

## Acceptance Criteria

- [x] **AC-1** Die fünf Abschnitte stehen mit den Startwerten aus den GDDs in der Quelldatei; das Bauwerkzeug erzeugt `regeldaten.json` und je Abschnitt einen Abdruck. Fehlt ein Startwert im GDD, wird er als GDD-Aufgabe gemeldet, nicht geraten.
- [x] **AC-2** `RegeldatenLader.laden` liefert mit den echten Daten keinen Verstoß und am `LadeBefund` fünf Objekte ungleich `null`.
- [x] **AC-3** Je Abschnitt ein Test: ein Wert außerhalb seines Bereichs liefert einen Verstoß Klasse A mit Abschnitt und Wertname, und `befund.regeln` bleibt `null`.
- [x] **AC-4** Kreuzprüfung: `umstieg_grenze_teu < 2 · kapazitaet_max` und eine Fracht-Startwert-Kennung ohne Hafen der Welt sind Verstöße.
- [x] **AC-5** Klasse prüfen: Sind Werte eines Abschnitts laut GDD Stellschrauben Klasse B (Fracht nennt sie so), bleiben sie in der Klasse-A-Datei, wenn ADR-0004 §2 das deckt; sonst Befund an technical-director vor der Umsetzung.
- [x] **AC-6** Smoke-Check nach `production/qa/smoke-[date].md`.

## Out of Scope

- Abschnitt `identitaet` (`spieler_heimathafen`, identitaet/001 AC-5); Anmeldung der Systeme (host/026); Änderungen an `design/` und `docs/`.

## Files

- `assets/data/regeldaten/**` (Quelle, erzeugte Dateien)
- `src/welt/lader.gd`, `src/welt/lade_befund.gd`
- `tests/integration/weltdaten/` (neu: Ladepfad der Fachsystem-Abschnitte; `weltdaten_mvp_bestand_test.gd` auf die neue Version)

Geändert bzw. neu (Stand 2026-12-15):
- `assets/data/regeldaten/quelle/regeldaten_quelle.json` (fünf Abschnitte, Version 6)
- `assets/data/regeldaten/regeldaten.json`, `assets/data/regeldaten/abdruecke.json` (vom Bauwerkzeug erzeugt)
- `src/welt/lader.gd` (`_fachsysteme`, `_abschnitt`, `_fach_verstoss`), `src/welt/lade_befund.gd` (fünf Felder)
- `tests/integration/weltdaten/weltdaten_fachsystem_abschnitte_test.gd` (neu), `tests/integration/weltdaten/weltdaten_mvp_bestand_test.gd` (Version 6)

## Test Evidence

**Story Type**: Config/Data (mit Logic-Anteil im Lader: Tests BLOCKING)
**Status**: [x] AC-1 bis AC-4 durch `weltdaten_fachsystem_abschnitte_test.gd`; [x] AC-6 `production/qa/smoke-2026-12-15.md` (Abschnitt Story 030)

## Dependencies

- Depends on: `production/epics/weltdaten/story-029-regeldaten-phasen-fracht-und-kostenprobe.md`
- Bezug (keine Kante, sonst Zyklus über die Epic-Kanten der Fachsysteme auf Epic weltdaten): `production/epics/fracht/story-004-*`, `liniennetz/story-001`, `schiffe/story-001`, `engpass/story-001` (Regeldaten-Klassen, alle vorhanden)
- Unlocks: `production/epics/host/story-026-spielstart-mit-echten-systemen-und-regeldaten.md`, `production/epics/identitaet/story-001-modulhuelle-abschnitt-und-startzustand.md`

## Completion Notes (2026-12-15)

**Completed**: 2026-12-15
**Criteria**: 6/6 passing
**Deviations**: ADVISORY: `RegeldatenLader._fachsysteme` ist länger als 40 Zeilen (fünf gleichförmige Blöcke); Aufteilung später möglich. Gesamtsuite: 4 fremde Rotfälle in `simulationskern_doppelte_arten_test` (host/025, in Arbeit).
**Test Evidence**: `tests/integration/weltdaten/weltdaten_fachsystem_abschnitte_test.gd`, `production/qa/smoke-2026-12-15.md`
**Reviewed by**: self, no independent review (code-review nach SKILL.md als Selbstprüfung, kein Engine-Helfer verfügbar)

## Calls beyond the design
- Fehlende Abschnitte bleiben ungelesen, `engpass` ohne `schiffe` ist `feld_fehlt` (`src/welt/lader.gd`) · kept 2026-12-15
- Verstoß-Art aus dem Wert abgeleitet, `kennung` trägt alle Fehlernamen (`src/welt/lader.gd`) · kept 2026-12-15
- `teu_je_punkt` bleibt in Klasse A (`regeldaten_quelle.json`) · kept 2026-12-15

- Startwerte: Schiffe, Engpass, Liniennetz, Wirtschaft, Fracht-Skalare und Start-Paare aus den GDD-Tuning-Knobs (identisch mit den Fixtures); `aufkommen`, `basis` je Hafen aus der Startwerte-Tabelle des Fracht-GDD (Fixture `FnWelt12`), `aufkommen_max` = 2 x Startwert. `teu_je_punkt` 120 aus Tuning Knobs. Nichts geraten.
- AC-5: ADR-0004 Abschnitt 1 führt `fracht` als Abschnitt der Klasse-A-Datei; die Schlussregel („Klasse A ändert Zustand oder Prüfsumme") deckt `deckel_teu` usw. (sie bestimmen den Zustand). Das Fracht-GDD nennt sie „Regeldatei", nicht Klasse B. Einzige Randlage: `teu_je_punkt` ist „Stellschraube der Karte" (Anzeige); `FrachtRegeln.aus_abschnitt` liest sie aber aus dem Abschnitt, daher dort belassen. Kein ADR-Nachtrag nötig; Hinweis an technical-director, falls `teu_je_punkt` später Klasse B werden soll.
- Verstoß: Stufe 2, Art `feld_fehlt` / `nicht_ganzzahlig` / `bereich`, Abschnitt und erster Wertname; `kennung` trägt alle Fehlernamen. Abschnitt, den das Bündel nicht trägt, bleibt ungelesen (bestehende Fixtures ohne die Abschnitte laden weiter). `engpass` ohne `schiffe` ist `feld_fehlt`.
- Offen: Anschluss der Objekte an den Host (host/026).
