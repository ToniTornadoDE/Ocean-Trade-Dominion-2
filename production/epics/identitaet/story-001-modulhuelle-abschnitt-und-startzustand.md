# Story 001: Modulhülle `Identitaet`, Abschnitt `identitaet` v1 und Startzustand

> **Epic**: Reederei-Identität
> **Status**: Complete
> **Layer**: Core
> **Type**: Integration
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-15 (umgesetzt, offen: ERLAUBT-Eintrag im Scan-Test, siehe Completion Notes)

## Context

**GDD**: `design/gdd/reederei-identitaet.md` (Regeln 6 und 8; Edge Cases „Laden und Versionen“)
**Requirement**: TR-identitaet-001 bis -009, soweit Abschnitt, Startzustand und Lesesicht betroffen (`docs/architecture/tr-registry.yaml` frisch lesen)
**ADR Governing Implementation**: ADR-0005 (§1, §2, §3, §6); ADR-0002 (Abschnitt, Laden)

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: `@abstract` (4.5) steht in eigener Zeile vor `class_name`; jede Überschreibung mit typisierter Rückgabe hat in allen Pfaden ein explizites `return` (4.7).

Entscheidung technical-director (2026-12-15): Die Stelle `identitaet` der `Kern.SYSTEMORDNUNG` wird mit einer echten Modulhülle besetzt, nicht mit einem Platzhalter und nicht über optionale Stellen im Kern. Die Hülle schreibt schon das endgültige Format v1, damit später keine Migration von einem Wegwerf-Format nötig ist. Muster: `wirtschaft/008`.

---

## Acceptance Criteria

- [x] **AC-1** `src/systeme/identitaet/identitaet.gd` erbt von `Fachsystem`, `schluessel()` ist `identitaet`, `version()` ist 1; `kommandoarten()` und `ereignisarten()` sind leer.
- [x] **AC-2** `startzustand_anlegen` legt den Abschnitt mit `name`, `hausfarbe` (aus der `Gruendung`) und `heimathafen` (aus dem Regeldaten-Wert `spieler_heimathafen`) an; ohne Gründungsparameter ein Fehler, kein stiller Vorgabewert.
- [x] **AC-3** `abschnitt_schreiben`/`abschnitt_lesen` sind bitgleich im Rundlauf; `abschnitt_lesen` mit unbekannter Version liefert `false`.
- [x] **AC-4** `IdentitaetApi` bzw. Lesesicht mit `identitaet_lesen()` (Name, Hausfarbe, Heimathafen, Heimatregion über die Weltdaten-Lesesicht); Rückgabe ist eine Kopie.
- [x] **AC-5** `spieler_heimathafen` steht als Abschnitt `identitaet` in den Regeldaten (über die Quelldatei und das Bauwerkzeug wie weltdaten/029) und wird beim Laden gegen die Hafenkennungen geprüft.
- [ ] **AC-6** Der Architektur-Scan (simulationskern/059) findet in `src/systeme/identitaet/` keine konkrete Klasse eines anderen Systems.

---

## Implementation Notes

- Abgrenzen: Namensprüfung, Normalisierung, Gründungsblatt und Ladeabbruch ohne Abschnitt sind spätere Stories.
- `assets/data/regeldaten/**` gehört Bahn D: AC-5 läuft dort, seriell nach weltdaten/030.

## Out of Scope

- Alles, was die ACs nicht nennen; Änderungen an `design/` und `docs/` laufen als Aufgaben im Sprintplan.

## Files

- `src/systeme/identitaet/**` (neu)
- `assets/data/regeldaten/quelle/regeldaten_quelle.json`, erzeugte `regeldaten.json` und `abdruecke.json` (AC-5, Bahn D)
- `tests/unit/identitaet/` (neu): `identitaet_modulhuelle_test.gd`, `identitaet_regeldaten_test.gd`
- `src/systeme/identitaet/`: `identitaet.gd`, `identitaet_regeldaten.gd`, `identitaet_lesesicht.gd`, `api/identitaet_api.gd`
- `src/welt/lader.gd`, `src/welt/lade_befund.gd` (Ladepfad `identitaet`, Feld `identitaet_regeldaten`)
- `assets/data/regeldaten/regeldaten.json`, `abdruecke.json` (Version 7)
- `tests/integration/weltdaten/weltdaten_mvp_bestand_test.gd` (Version 7)

## Test Evidence

**Story Type**: Integration
**Status**: [x] Tests grün (eigene Suiten, 66 Fälle mit weltdaten); AC-6: Koordinator trug `"identitaet": []` in `ERLAUBT` des Scan-Tests ein (2026-12-15); Scan-Test grün

## Dependencies

- Depends on: `production/epics/weltdaten/story-030-regeldaten-abschnitte-der-fachsysteme-und-ladepfad.md`, `production/epics/wirtschaft/story-008-modulhuelle-api-und-startzustand.md`
- Unlocks: `production/epics/host/story-026-spielstart-mit-echten-systemen-und-regeldaten.md`

## Completion Notes (vorläufig, Story bleibt In Progress)

- AC-1 bis AC-5 belegt durch `tests/unit/identitaet/identitaet_modulhuelle_test.gd` (ac1 bis ac4) und `identitaet_regeldaten_test.gd` (ac5, echte `regeldaten.json` Version 7, Verstöße `verweis`, `feld_fehlt`, `nicht_ganzzahlig`).
- AC-6: `test_ac6_quelltext_nennt_keine_fremde_klasse` grün. Der Scan simulationskern/059 findet keinen Verstoß in `identitaet/`, aber `test_ac2_jedes_system_hat_eine_liste...` ist rot: `ERLAUBT` kennt `identitaet` nicht. Offen: Zeile `"identitaet": [],` in `ERLAUBT` (Datei gehört nicht Bahn D).
- Gesamtsuite: 2971 Fälle, 1 Fehlschlag (eben dieser Scan-Test), Exit 100.
- Eigene Entscheidungen: Hafen aus Regeldaten, nicht aus `Gruendung.heimathafen`; Fehler bei fehlender Gründung über `fehler_melden`, Abschnitt bleibt unangelegt; Lesesicht ohne `hausfarbe_hex` (AC-4 nennt es nicht, Darstellung später); Ladeprüfung des Namens (leer, über 32 Codepunkte) und Ladeabbruch ohne Abschnitt sind spätere Stories.
