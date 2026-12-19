# Story 003: Hausfarben-Daten, Schlüsselliste `hausfarben` und `name_max`

> **Epic**: Reederei-Identität
> **Status**: Ready
> **Layer**: Core
> **Type**: Logic
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-16
> **Last Updated**: 2026-12-19 (angelegt durch `/create-stories identitaet`)

## Context

**GDD**: `design/gdd/reederei-identitaet.md` (Regel 5; Formulas `name_live`, „Grenzen geprüft“; AC-Fixture `RI-Daten`)
**Requirement**: `TR-identitaet-003` (Hausfarbe als Schlüssel, Hex aus den Darstellungsdaten)
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Die Datei `assets/data/darstellung/hausfarben.json` fehlt bisher; der Host liest sie schon (`Host.PFAD_HAUSFARBEN`), und `HausfarbenLeser` (weltdaten/013) liest ihr Format. Die Schlüsselliste `hausfarben` gehört als Klasse A in den Regeldaten-Abschnitt `identitaet`; nur die Hex-Werte sind Darstellungsdaten. `name_max` (Spanne 16 bis 32, Start 24) braucht einen Datenort und eine Ladeprüfung, die mindestens 16 verlangt.

**ADR Governing Implementation**: ADR-0004 §1 (Dateitabelle, Format von `hausfarben.json`), §4 „Ausnahme Hausfarben“ (Schlüsselliste Klasse A im Abschnitt `identitaet`); ADR-0004 §2 (Klasse B, gemeinsame Prüfung)
**ADR Decision Summary**: Hex-Werte stehen nur in `hausfarben.json` (`{"hausfarben": {"<schluessel>": "#RRGGBB"}}`), gehen nie in Abdruck, Version oder Prüfsumme. Die Schlüsselliste ist Regeldaten Klasse A des Systems `identitaet`. Klasse-B-Werte stehen in `stellschrauben/vorgaben.json` und `stellschrauben.json` und werden zusammen mit Klasse A geprüft.
**ADR Version**: 2026-11-23 (ADR-0004)

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Godots JSON liest Zahlen als Float; Zahlen stehen als Text und gehen durch den eigenen Ganzzahl-Parser (ADR-0004).

**Control Manifest Rules (Core / Foundation)**:
- Required: Drei Datenklassen in getrennten Dateien; Formate von `hausfarben.json` und `regeldaten_quelle.json` nach ADR-0004 §1.
- Forbidden: Darstellungsdaten gehen nie in Abdruck, Version oder Prüfsumme ein; ein Hausfarben-Hex-Wert gelangt nie in Zustand, Prüfsumme oder Zwischenstand.
- Guardrail: keiner.

---

## Acceptance Criteria

- [ ] **AC-1 Hex-Datei.** `assets/data/darstellung/hausfarben.json` enthält genau die sieben Schlüssel `minze`, `blattgruen`, `himmel`, `kornblume`, `violett`, `orchidee`, `rose` mit den Hex-Werten der Hausfarben-Palette der Art Bible (darunter `minze` `#40D0B0`, `himmel` `#58B0F0`, `violett` `#B884F0`); `HausfarbenLeser.aus_text` liest sie ohne Protokolleintrag.
- [ ] **AC-2 Schlüsselliste Klasse A.** Der Regeldaten-Abschnitt `identitaet` trägt `hausfarben` als Liste dieser sieben Schlüssel in dieser Reihenfolge (über die Quelldatei und das Bauwerkzeug, neue `regeldaten_version`); die Ladeprüfung lehnt eine leere Liste und doppelte Schlüssel ab. Jeder Schlüssel der Liste hat einen Eintrag in `hausfarben.json`, sonst ein Protokolleintrag (nicht blockierend, Rückfall Minze greift in Story 004).
- [ ] **AC-3 `name_max`.** `name_max` steht mit Startwert 24 als Klasse-B-Wert in `stellschrauben/vorgaben.json` und `stellschrauben.json`; die Ladeprüfung lehnt Werte unter 16 und über 32 ab, und `IdentitaetRegeldaten` (oder ein eigener Klasse-B-Träger) liefert den Wert.

---

## Implementation Notes

- **Eigene Entscheidung beim Anlegen (2026-12-19, zur Prüfung; keine Rückfrage des Skills, nicht vom Nutzer bestätigt):** Datenort von `name_max`. Das GDD sagt „data file“ und „gehören nicht zu Klasse A“ (Formulas) und spricht zugleich von der „Ladeprüfung der Regeldaten“. Gewählt: Klasse B in den Stellschrauben (ADR-0004 §1: Klasse B betrifft nur Annahme oder Anzeige, nicht Zustand oder Prüfsumme). Alternative wäre ein Klasse-A-Wert im Abschnitt `identitaet`; das würde die Regeldaten-Version an eine reine Eingabegrenze koppeln.
- `assets/data/regeldaten/**` gehört Bahn D (wie story-001 AC-5): AC-2 läuft dort seriell, mit neuer Regeldaten-Version und Nachzug von `abdruecke.json` und `tests/integration/weltdaten/weltdaten_mvp_bestand_test.gd`.
- Die Hex-Werte aus `design/art/art-bible.md`, Abschnitt Hausfarben-Palette, übernehmen; nicht schätzen. Fehlt dort ein Wert, ist das ein Befund an art-director, kein Vorgabewert.
- `ki_name` ist nicht Teil dieser Story: Er gehört dem Epic KI-Reederei (Klasse B) und existiert noch nicht (siehe Story 007).

---

## Out of Scope

- Story 004: `hausfarbe_hex` in der Lesesicht, Rückfall Minze, Verdrahtung des `HausfarbenLeser` in `identitaet`.
- Story 007: Anwendung von `name_max` in den Namensformeln.

---

## Files

- `assets/data/darstellung/hausfarben.json` (neu)
- `assets/data/regeldaten/quelle/regeldaten_quelle.json`, erzeugte `regeldaten.json` und `abdruecke.json` (Bahn D)
- `assets/data/stellschrauben/vorgaben.json`, `assets/data/stellschrauben/stellschrauben.json`
- `src/systeme/identitaet/identitaet_regeldaten.gd`, `src/welt/lader.gd` (Ladepfad `identitaet`)
- `tests/unit/identitaet/identitaet_regeldaten_test.gd` (erweitern), `tests/unit/identitaet/identitaet_hausfarben_daten_test.gd` (neu)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/identitaet/identitaet_hausfarben_daten_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/identitaet/story-001-modulhuelle-abschnitt-und-startzustand.md`
- Unlocks: Story 004, Story 007
