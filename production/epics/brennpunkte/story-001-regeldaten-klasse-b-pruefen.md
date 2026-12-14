# Story 001: Stellschrauben Klasse B lesen und mit Klasse A kreuzprüfen

> **Epic**: Brennpunkte und Maßnahmen
> **Status**: Ready
> **Layer**: Feature
> **Type**: Logic
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: wird von /dev-story gesetzt

## Context

**GDD**: `design/gdd/brennpunkte-und-massnahmen.md` (Tuning Knobs mit Zusammenhängen; Formulas `frachtberg_teu` Ladeprüfung; AC-37)
**Requirement**: `TR-brennpunkte-010`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Brennpunkte liest fünf Stellschrauben der Klasse B: `brennpunkt_max`, `massnahmen_je_brennpunkt`, `frachtberg_pm`, `leer_schwelle_pm` und `leer_min_schiffe`. Diese Story legt sie in Schema und Vorgaben an und baut den schreibgeschützten Zugriff. Sie ergänzt den Lader um zwei Kreuzprüfungen mit Klasse A: `frachtberg_pm` ≤ 2000 und `brennpunkt_max` ≤ `engpass_max`. Verletzt nur die aktive Klasse-B-Datei eine Bedingung, wird die ganze Datei abgelehnt. Dann gelten die Vorgaben, ein Protokolleintrag nennt Bedingung und Werte, und das Spiel startet. Verletzen schon die Vorgaben oder Klasse A eine Bedingung, sind die Regeldaten ungültig, und das Spiel startet nicht. Eine Änderung an diesen Werten erhöht die Regeldaten-Version nicht.

**ADR Governing Implementation**: ADR-0004: Regeldaten, Weltdaten und Datenformat (§5, §6)
**ADR Decision Summary**: Stellschrauben der Klasse B stehen in der Klasse-B-Datei, ändern die Regeldaten-Version nicht und verwerfen keine Zwischenstände. Kreuzprüfungen laufen im Lader gemeinsam mit Klasse A. Eine verletzende Klasse-B-Datei wird ganz abgelehnt, und die Vorgaben gelten. Alte Regeldaten liegen nie bei.
**ADR Version**: 2026-11-23

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: JSON-Verhalten ist HIGH (ADR-0004): Zahlen kommen über den eigenen Zahlenparser als `int` an; Brennpunkte sieht nie `float`.

**Control Manifest Rules (this layer)**:
- Hinweis: Die Feature-Regeln des Manifests nennen Brennpunkte nicht (gelten für Prognose, Nachweis, Planer); hier gelten die Regeln aus ADR-0004 und die Core-Regeln zu Regeldaten.
- Required: Konfigurationswerte kommen aus Regeldaten, nie aus Literalen im Code
- Forbidden: Fließkomma-Typen und -Literale
- Guardrail: Jede Kreuzprüfung hat je einen Fall für Annahme, Ablehnung der Klasse-B-Datei und ungültige Vorgaben

---

## Acceptance Criteria

*Aus `design/gdd/brennpunkte-und-massnahmen.md`, auf diese Story zugeschnitten:*

- [ ] **AC-37** GIVEN gültige Regeldaten `BM0`, WHEN Regeldaten mit `frachtberg_pm` 2001 beziehungsweise mit `brennpunkt_max` 4 bei `engpass_max` 3 geladen werden, THEN werden sie abgelehnt, ein Ladefehler wird gemeldet, und `BM0` bleibt gültig. Mit `frachtberg_pm` 2000 und `brennpunkt_max` 3 werden sie angenommen.
- [ ] GIVEN eine aktive Klasse-B-Datei mit `frachtberg_pm` 2001 und gültigen Vorgaben, WHEN geladen wird, THEN gelten alle fünf Vorgabewerte, ein Protokolleintrag nennt Bedingung und Werte, und der Start gelingt. Verletzen die Vorgaben selbst eine Bedingung, scheitert der Start (Tuning Knobs, Zusammenhänge; ADR-0004 §6).
- [ ] GIVEN zwei Ladungen, die sich nur in einer Brennpunkte-Stellschraube unterscheiden, WHEN die Regeldaten-Version gelesen wird, THEN ist sie gleich (TR-brennpunkte-010).
- [ ] Jeder der fünf Werte liegt im sicheren Bereich der Tuning-Knobs-Tabelle (1 bis `engpass_max`, 2 bis 3, 1000 bis 2000, 100 bis 400, 2 bis 4); je Grenze ein Fall.

---

## Implementation Notes

- Werte und Bereiche im Regeldaten-Schema eintragen (`weltdaten/story-006`), Kreuzprüfungen dort, wo der `RegeldatenLader` die übrigen Kreuzprüfungen führt (`weltdaten/story-008`, `-009`).
- Zugriff als schreibgeschütztes Objekt `BrennpunkteRegeln`, das die übrigen Stories per Konstruktor erhalten.
- „Spieldaten beschädigt …“ zeigt der Host wie bei den Weltdaten; diese Story liefert nur den Ladebefund.

---

## Out of Scope

- Wirkung der Werte auf Befunde: Stories 003 bis 009

---

## Files

- `src/systeme/brennpunkte/brennpunkte_regeln.gd`
- Schema- und Vorgabedateien der Regeldaten (Pfad aus `weltdaten/story-006`)
- `tests/unit/brennpunkte/brennpunkte_regeln_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/brennpunkte/brennpunkte_regeln_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/weltdaten/story-006-regeldaten-schema.md`, `production/epics/weltdaten/story-008-lader-pflichtfelder-und-abdruck.md`, `production/epics/weltdaten/story-009-lader-bereiche-kennungen-verweise.md`
- Unlocks: `production/epics/brennpunkte/story-002-testgeruest-bm1-und-doubles.md`
