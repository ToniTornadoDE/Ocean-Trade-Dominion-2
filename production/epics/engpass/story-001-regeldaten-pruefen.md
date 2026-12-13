# Story 001: Regeldaten von Engpass prüfen

> **Epic**: Engpass und Grundsätze
> **Status**: Complete
> **Layer**: Core
> **Type**: Logic
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-13

## Context

**GDD**: `design/gdd/engpass-und-grundsaetze.md` (Formulas `stau_dauer_s`, `umstieg_grenze_teu`, `kurz_teu`; AC-1, AC-3, AC-4)
**Requirement**: `TR-engpass-009`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Engpass liest `stau_dauer_s`, `umstieg_grenze_teu` und `kurz_teu` aus den Regeldaten. Die Story baut den schreibgeschützten Zugriff und die Prüfung der Wertebereiche. Ein Wert außerhalb seines Bereichs macht die Regeldaten ungültig: Das Spiel startet nicht, einen Rückfall auf alte Regeldaten gibt es nicht. Eine Warnung lehnt nicht ab. Die Story hängt nur am Regeldaten-Schema und kann zuerst laufen.

**ADR Governing Implementation**: ADR-0004: Regeldaten, Weltdaten und Datenformat (§5)
**ADR Decision Summary**: Spielregelwerte stehen in den Regeldaten, werden beim Laden gegen ihre Bereiche geprüft und im Code nie als Literale wiederholt. Regeldaten außerhalb des Bereichs sind ungültig, es gibt keinen Rückfall auf alte Regeldaten.
**ADR Version**: 2026-11-23

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: JSON-Verhalten ist HIGH (ADR-0004): Zahlen aus JSON kommen als `float` an und werden im Lader vor der Weitergabe in `int` gewandelt; das System sieht nur `int`.

**Control Manifest Rules (this layer)**:
- Required: Konfigurationswerte kommen aus Regeldaten, nie aus Literalen im Code
- Forbidden: Fließkomma-Typen und -Literale in Fachsystemen
- Guardrail: Jede Prüfung hat einen Test mit je einem Fall pro verletzter Grenze

---

## Acceptance Criteria

*Aus `design/gdd/engpass-und-grundsaetze.md`, auf diese Story zugeschnitten:*

- [x] **AC-1** GIVEN `kapazitaet_max` 300, WHEN Regeldaten mit `stau_dauer_s` 21600, 9600 und 9599 geladen werden, THEN werden alle angenommen, nur 9599 warnt (2 · (1200 + 6 · 600) = 9600).
- [x] **AC-3** GIVEN `kapazitaet_max` 300, WHEN `umstieg_grenze_teu` 600 beziehungsweise 599 geladen wird, THEN wird 600 angenommen, 599 abgelehnt, und die alten Regeldaten bleiben gültig.
- [x] **AC-4 (Teil Warnung)** GIVEN `kapazitaet_min` 120, WHEN `kurz_teu` 120 geladen wird, THEN erzeugt die Prüfung eine Warnung und lehnt nicht ab.
- [x] GIVEN je ein Wert knapp außerhalb seines Bereichs (`stau_dauer_s` 7199 und 86401, `umstieg_grenze_teu` 6001, `kurz_teu` 0 und 301), WHEN geprüft wird, THEN liefert die Prüfung einen Fehler mit dem Namen des verletzten Werts.

---

## Implementation Notes

*Aus ADR-0004 §5 und den Formulas der GDD:*

- Eine Klasse `EngpassRegeldaten` (`RefCounted`) hält `stau_dauer_s`, `umstieg_grenze_teu` und `kurz_teu` als `int`. Bereiche: `stau_dauer_s` 7200 bis 86400 (Start 21600), `umstieg_grenze_teu` 240 bis 6000 (Start 600, mindestens `2 · kapazitaet_max`), `kurz_teu` 1 bis 300 (Start 60).
- Die Prüfung ist eine reine Funktion mit zwei getrennten Listen: Fehler (lehnen ab) und Warnungen (lehnen nicht ab). Die Warnung für `stau_dauer_s` gilt bei `stau_dauer_s < 2 · (grund_s + je_teu_s · 2 · kapazitaet_max)`; die für `kurz_teu` bei `kurz_teu ≥ kapazitaet_min`.
- `grund_s` und `je_teu_s` (Schiffe und Reisen) sowie `kapazitaet_max` und `kapazitaet_min` (Weltdaten) kommen als Parameter, nie als Literale.
- `kais_max` und `start_kais` prüft nicht dieses Epic (AC-5 gehört Investitionen und Netzstile, `start_kais` den Weltdaten). `engpass_max` ist eine benannte Konstante 3 (Art Bible Abschnitt 2), kein Regeldatenwert.
- Prüfgrenzen sind benannte Konstanten der Prüfung, keine Spielwerte. Die Regeldaten `E0` (Datei, siehe Files) halten die Testwerte des GDD.

---

## Out of Scope

*Handled by neighbouring stories — do not implement here:*

- Epic `weltdaten`: Regeldaten-Schema und Lader (`production/epics/weltdaten/story-006-regeldaten-schema.md`)
- Story 002: die Formeln selbst, auch `liegezeit_kurz_s`
- Story 025: der Start-Abbruch bei ungültigen Regeldaten im Gesamtablauf

---

## Files

- `src/systeme/engpass/engpass_regeldaten.gd`
- `tests/unit/engpass/engpass_regeldaten_test.gd`
- `tests/fixtures/engpass_und_grundsaetze/regeldaten_e0.json`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/engpass/engpass_regeldaten_test.gd` — must exist and pass

**Status**: [x] Created, 26 Tests grün

---

## Dependencies

- Depends on: `production/epics/weltdaten/story-006-regeldaten-schema.md`
- Unlocks: `production/epics/engpass/story-002-formeln-schwere-last-liegezeit.md`, `production/epics/engpass/story-004-testgeruest-fixtures-und-doubles.md`

---

## Completion Notes
**Completed**: 2026-12-13
**Criteria**: 4/4 passing
**Deviations**: Advisory: Die Prüfung meldet alle Verstöße als Namensliste, nicht nur den ersten mit Stufe/Art/Abschnitt/Feld (ADR-0004 §5). Stufe und Art ordnet der Lader (weltdaten/008, Story 025) zu.
**Test Evidence**: `tests/unit/engpass/engpass_regeldaten_test.gd` (26 Tests), Fixture `tests/fixtures/engpass_und_grundsaetze/regeldaten_e0.json`
**Reviewed by**: lead-programmer, unabhängiges Review nach SKILL.md (APPROVED WITH SUGGESTIONS); kein Engine-Helfer
**Run result**: N/A — Logic-Story, nichts Sichtbares

## Calls beyond the design
- `EngpassRegeldaten.pruefen(...)` (7 Ganzzahl-Parameter) und `aus_abschnitt(...)` (liest Strings per `Ganzzahl.lesen`); Ergebnis ist die innere Klasse `Pruefung` mit `fehler`, `warnungen`, `regeldaten` (null bei Fehler) · kept 2026-12-13
- Ein Wert, der einen Fehler hat, erzeugt keine Warnung · kept 2026-12-13
- `umstieg_grenze_teu < 2 * kapazitaet_max` ist ein Fehler unter dem Namen `umstieg_grenze_teu` · kept 2026-12-13
- Kein Eintrag in `Regeldaten.abschnitt()`: das gehört dem Lader (weltdaten/008) · kept 2026-12-13
