# Story 001: Regeldaten `ereignisse` laden und prüfen (Prüfungen 1 bis 7)

> **Epic**: Ereignisse (klein)
> **Status**: Complete
> **Layer**: Feature
> **Type**: Logic
> **Estimate**: M (etwa 1 Tag)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-14

## Context

**GDD**: `design/gdd/ereignisse.md` (Core Rules 5 und 6; Formulas „Startliste der Anlässe“; AC-22 bis AC-24)
**Requirement**: `TR-ereignisse-005`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Der Lader liest den Regeldaten-Teil des Systems: Anlassliste, `vorlauf_s`, `nachlauf_s`, `ereignis_takt_s`, `streu_pm` sowie die Schrittweiten. Er prüft ihn mit den Prüfnummern 1 bis 7 der GDD. Prüfung 1 ist die Querprüfung Klasse A gegen Klasse B (INV-2): `vorlauf_s` > `horizont_s`. Verletzt `vorlauf_s` sie schon gegen die Vorgabe von `horizont_s`, ist das ein Datenfehler. Verletzt erst die aktive Klasse-B-Datei sie, wird diese ganz abgelehnt; dann gelten die Vorgaben, und ein Protokolleintrag entsteht. Prüfung 7 ist nur eine Warnung.

**ADR Governing Implementation**: ADR-0004: Regeldaten, Weltdaten und Datenformat (§5 und §6, Querprüfung INV-2)
**ADR Decision Summary**: Regeldaten Klasse A und Stellschrauben Klasse B. Die Ladeprüfung meldet den ersten Verstoß mit Prüfnummer und korrigiert keinen Wert. Zahlen liest ein eigener Ganzzahl-Parser, nicht der JSON-Zahlenpfad.
**ADR Version**: 2026-11-23

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Keine JSON-Zahlen als `float` übernehmen; den Ganzzahl-Parser aus Weltdaten nutzen (ADR-0004, Engine Compatibility HIGH für JSON-Verhalten).

**Control Manifest Rules (this layer)**:
- Required: IDs und Phasen nur aus der Regeldatei, nie im Code (Core Layer Rules „Ereignisse, Phasen, IDs“)
- Forbidden: Kein Wert wird beim Laden korrigiert; kein `OS`, `Time`, `Engine`
- Guardrail: Teil der Ladezeit (`load_first_ms` 3 000), ungemessen

---

## Acceptance Criteria

*Aus `design/gdd/ereignisse.md`, auf diese Story zugeschnitten:*

- [x] **AC-22** GIVEN `EV-R0` mit `horizont_s` 172 800, WHEN die Regeldaten mit `vorlauf_s` 172 800, 172 801, 604 800 oder 604 801 geladen werden, THEN sind 172 800 und 604 801 ein Datenfehler mit Prüfnummer 1; 172 801 und 604 800 werden angenommen.
- [x] **AC-23** GIVEN `EV-R0` mit genau einer Änderung, WHEN die Regeldaten geladen werden, THEN gilt jede der 24 Zeilen der Tabelle in AC-23 der GDD (Prüfungen 2 bis 6): „Fehler“ ist ein Datenfehler mit der genannten Prüfnummer, „angenommen“ lädt ohne Fehler. Jede Zeile ist ein eigener Testfall.
- [x] **AC-24** GIVEN `EV-R0`, aber alle Flauten mit Gewicht 0 (im zweiten Fall alle Schübe), WHEN die Regeldaten geladen werden, THEN werden sie in beiden Fällen angenommen, und genau eine Warnung steht im Entwicklerprotokoll.

---

## Implementation Notes

- „Datenfehler“ heißt: erster Verstoß mit Prüfnummer, der Kern lädt nicht, es entsteht keine Welt.
- Prüfung 2: Richtung nur Schub oder Flaute; Schub f_min > 1000, Flaute f_max < 1000, beide in 250 bis 3000 einschließlich; f_min ≤ f_max.
- Prüfung 3: Schrittweiten > 0, Spanne durch Schritt teilbar, Grenzen aus der Tabelle (f_schritt ≤ 500, d_schritt 3 600 bis 86 400, d_min und d_max als Vielfache).
- Prüfung 4: Gewichte ≥ 0, G > 0, Schlüssel eindeutig. Prüfung 5: `ereignis_takt_s` 21 600 bis 259 200, `streu_pm` ≤ 900. Prüfung 6: `nachlauf_s` ≥ 0, Weltdaten mit mindestens einem Hafen.
- Der zweite Fall der Querprüfung (aktive Klasse-B-Datei verletzt INV-2) folgt dem Muster von ADR-0004 §6: Datei ganz abgelehnt, Vorgaben gelten, Protokolleintrag. Ein eigener Testfall dafür gehört in diese Story.
- Die Anlassliste wird in Schlüsselreihenfolge gehalten (Grundlage für `kum` in Story 005).

---

## Out of Scope

- Story 005: Formeln, die die Regeldaten nutzen
- Story 013: Regeldaten-Wechsel beim Laden eines Spielstands (AC-32)

---

## Files

- `src/systeme/ereignisse/regeln/ereignis_regeln.gd`
- `src/systeme/ereignisse/regeln/ereignis_regeln_pruefung.gd`
- `assets/data/regeldaten/quelle/regeldaten_quelle.json` (Abschnitt `ereignisse`, Startwerte `EV-R0`, Version 2) und die Werkzeugausgabe `assets/data/regeldaten/regeldaten.json`, `abdruecke.json`
- `src/welt/welt_schema.gd`, `src/welt/lader.gd`, `src/welt/verstoss.gd`, `src/welt/lade_befund.gd` (Schema, Einbindung, Art `regel` mit `pruefnummer`)
- `tests/fixtures/ereignisse/ev_r0.json` (Fixture `EV-R0`; diese Story legt sie an, Story 003 nutzt sie weiter)
- `tests/unit/ereignisse/ereignisse_regeln_pruefung_test.gd`
- `tests/integration/ereignisse/ereignisse_regeldaten_bestand_test.gd` (echter Bestand)
- `tests/integration/weltdaten/weltdaten_mvp_bestand_test.gd` (Abdruck-Test auf zwei Versionen angepasst)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/ereignisse/ereignisse_regeln_pruefung_test.gd` — must exist and pass

**Status**: [x] Created, passing (2026-12-14)
Echt-Bestand: `tests/integration/ereignisse/ereignisse_regeldaten_bestand_test.gd` (3 Tests, grün).

---

## Dependencies

- Depends on: `production/epics/weltdaten/story-006-regeldaten-schema.md`, `production/epics/simulationskern/story-007-kern-einstellungen.md`
- Unlocks: `production/epics/ereignisse/story-002-modulhuelle-api-und-anmeldung.md`, `production/epics/ereignisse/story-005-formeln-anlass-faktor-abstand.md`

---

## Completion Notes (dev-story, 2026-12-14)

**Stand**: AC-22 bis AC-24 durch `tests/unit/ereignisse/ereignisse_regeln_pruefung_test.gd` belegt. Status bleibt In Progress: Der Abschnitt `ereignisse` in `assets/data/regeldaten/quelle/regeldaten_quelle.json` samt Werkzeuglauf fehlt noch (gehört nach dem Merge von weltdaten/026 in diese Story, Bahn V).

**Eigene Entscheidungen**
- Abschnitt `ereignisse` ist optional (Bahn R besitzt die Quelldatei noch). Format: Kopf `vorlauf_s`, `nachlauf_s`, `ereignis_takt_s`, `streu_pm` und Liste `anlaesse` (`schluessel`, `name_key`, `richtung` `schub`/`flaute`, `f_min`, `f_max`, `f_schritt`, `d_min`, `d_max`, `d_schritt`, `gewicht`), alle Zahlen als Text.
- `f_schritt` und `d_schritt` gelten je Anlass, denn die Tabelle in AC-23 ändert sie je Anlass.
- Neue Verstoß-Art `regel` mit Feld `pruefnummer`; Prüfung 1 meldet Stufe 3, Prüfungen 2 bis 6 Stufe 2, Prüfung 7 geht als Eintrag in `protokoll`.
- `horizont_s` der Vorgabe: `RegeldatenLader.horizont_vorgabe_s` (Standard 172 800, `WeltSchema.HORIZONT_S_VORGABE`), bis die Prognose ihr Klasse-B-Format festlegt. Eine Klasse-B-Datei darf `horizont_s` als Text tragen; INV-2 gilt dann nur, wenn der Abschnitt `ereignisse` vorhanden ist.
- Prüfung 6 „Weltdaten ohne Hafen“: Der Lader meldet leere Weltdaten schon als `tabelle_leer`; der Fall wird deshalb direkt gegen `EreignisRegelnPruefung.pruefen` getestet.
- Die Ereignis-Phasen (`ereignis_planen` usw.) liest diese Story nicht; sie gehören zu Story 002.

## Übertrag abgeschlossen (dev-story S15-11, 2026-12-14)

- Abschnitt `ereignisse` (Inhalt von `ev_r0.json`) in `regeldaten_quelle.json` eingetragen; Werkzeuglauf `bauen.gd` ohne `--nur-pruefen` schrieb `regeldaten.json`, `abdruecke.json`.
- **Version 1 auf 2 erhöht**: Das Werkzeug lehnt einen neuen Abschnitt bei gleicher Version ab („Abschnitt ereignisse ist neu; Regeldaten geändert, Version erhöhen“). `abdruecke.json` führt jetzt zwei Einträge; der Abschnitt `welt` hat unverändert denselben Abdruck.
- `weltdaten_mvp_bestand_test.gd` (Bahn R): Test „Abdruck und Version“ erwartet nun zwei Versionen und prüft den letzten Eintrag. Sonst unverändert; der Byte-Gleichheits-Test ist grün.
- Neuer Test auf den echten Bestand: `tests/integration/ereignisse/ereignisse_regeldaten_bestand_test.gd` (lädt ohne Verstoß, ohne Protokolleintrag, 6 Anlässe in Schlüsselreihenfolge, Prüfungen 1 bis 7 ohne Warnung).
- Lagen, Häfen, Distanzen, Bögen unberührt. Gesamtsuite: 1983 Tests, 0 Fehler (Exit 0).
- Offen: keine. Die Werte sind die Startwerte `EV-R0` und gelten wie die Karte als vorläufig.
