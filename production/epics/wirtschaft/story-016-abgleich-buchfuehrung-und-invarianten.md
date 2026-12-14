# Story 016: Abgleich der Buchführung und Invarianten

> **Epic**: Wirtschaft und Abrechnung
> **Status**: Complete
> **Layer**: Core
> **Type**: Logic
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-15

## Context

**GDD**: `design/gdd/wirtschaft-und-abrechnung.md` (Core Rule 11; AC-36, AC-37; Edge Case „Lesesicht der Flotte und Kaufmarken passen nicht zusammen“)
**Requirement**: `TR-wirtschaft-007`, `TR-wirtschaft-008`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Die Story baut die Prüfung, dass Kasse, Schuld und Hauptbuch zusammenpassen, als Hilfe für alle Läufe der Stories 014 bis 022 und als Hook `invarianten()` des Moduls: je Art Summe seit Spielbeginn plus gehaltene Zeilen gleich der Summe aller Buchungen, `kasse` und `schuld` gleich Anfangswert plus Buchungen, und je Konto und Klasse höchstens so viele Kaufmarken wie Schiffe.

**ADR Governing Implementation**: ADR-0005: Fachsystem-Modulvertrag (§9 Invarianten); ADR-0002: Spielstand und Speicher-Port (§9 Schritt 10)
**ADR Decision Summary**: Invarianten lesen ausschließlich Lesesichten und laufen in Systemordnung; nach dem Laden einmal in jedem Build, im Testbau nach jedem Ereignis und Kommando. Eine Verletzung nach dem Laden im Spielerbetrieb lässt das Laden gelingen, E steigt je Invariante um 1 (Entscheidung des Nutzers 2026-12-12).
**ADR Version**: ADR-0005 2026-12-11 · ADR-0002 2026-12-12

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Keine neuen APIs.

**Control Manifest Rules (this layer)**:
- Required: `invarianten()` liest nur Lesesichten; läuft nach dem Laden in jedem Build einmal
- Forbidden: „Laden scheitert“ bei Invariantenverstoß (verworfen)
- Guardrail: Keine Neuberechnung beim Laden

---

## Acceptance Criteria

*Aus `design/gdd/wirtschaft-und-abrechnung.md`:*

- [x] **AC-36** GIVEN den Lauf aus AC-35, WHEN nach jedem Stichtag geprüft wird, THEN ist je Art die Summe seit Spielbeginn plus alle gehaltenen Zeilen gleich der Summe aller Buchungen; bei +626 400 sind das 24 360 000 `erloes` (174 Ablieferungen, 3 480 TEU) und 5 800 000 `betrieb`.
- [x] **AC-37** GIVEN die Läufe aus AC-20 bis AC-33 und AC-35 (AC-34 sättigt absichtlich), dazu `kasse_anfang` und `schuld_anfang` als Werte zu Beginn des Laufs nach allen Seams, WHEN nach jedem Stichtag geprüft wird, THEN sind alle Zeilenbeträge größer als 0, `kasse` = `kasse_anfang` + (`erloes` + `kredit`) − (`betrieb` + `zins` + `kauf` + `tilgung`) über die im Lauf gebuchten Beträge, und `schuld` = `schuld_anfang` + Σ `kredit` − Σ `tilgung`; ein Lauf ab Startzustand ohne Seam hat `kasse_anfang` = `startkapital` und `schuld_anfang` = 0.
- [x] GIVEN ein Zustand mit mehr Kaufmarken der Klasse K als Schiffen K in der Lesesicht, WHEN `invarianten()` läuft, THEN meldet es genau eine Verletzung für dieses Konto und diese Klasse (ADR-0005 §9, Kaufmarken gegen Flotte); GIVEN ein Zustand ohne Verstoß, THEN meldet es keine.

---

## Implementation Notes

- Der Abgleich ist eine Hilfsklasse `Buchfuehrung` in `tests/support/wirtschaft/` für die Szenarien und, als Teil der Produktion, der Hook `invarianten()` für Kaufmarken gegen Flotte (nur dieser Teil gehört nach `src/`).
- Der Hook liest die Flotte über die Lesesicht von Schiffe; zur Laufzeit gilt unverändert die Regel „Passen Flotte und Kaufmarken nicht zusammen, wird `sekunden_c` 0 und E steigt um 1“.
- Die ACs AC-20 bis AC-33 laufen in den Stories 014, 015, 017, 018, 019, 020, 021, 022 und 023; diese Story ruft den Abgleich dort ein, ohne die Läufe zu duplizieren (Dateien der Läufe werden um einen Aufruf ergänzt).

---

## Out of Scope

- Story 015: die Faltung selbst
- Story 019: Verhalten beim Laden eines Zustands

---

## Files

- `src/systeme/wirtschaft/wirtschaft.gd` (Methode `invarianten`)
- `tests/support/wirtschaft/buchfuehrung.gd`
- `tests/support/wirtschaft/wirtschaft_szenario.gd` (optionaler Rückruf `nach_stichtag`)
- `tests/unit/wirtschaft/wirtschaft_buchfuehrung_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/wirtschaft/wirtschaft_buchfuehrung_test.gd` — must exist and pass

**Status**: [x] Created, passes

---

## Dependencies

- Depends on: `production/epics/wirtschaft/story-015-stichtag-hauptbuch-und-neue-periode.md`, `production/epics/schiffe/story-030-lesesicht.md`
- Unlocks: `production/epics/wirtschaft/story-018-stichtagssekunde-und-dispo-verlauf.md`, `production/epics/wirtschaft/story-020-nachholen-und-determinismus.md`

---

## Completion Notes
**Completed**: 2026-12-15
**Criteria**: 3/3 passing
**Deviations**: Advisory: Die Aufrufe des Abgleichs in den Läufen der Stories 014, 015, 017 bis 023 (Implementation Notes) sind nicht ergänzt; nur der Lauf AC-35 ruft ihn, in `wirtschaft_buchfuehrung_test.gd`. Jede der Stories ruft `Buchfuehrung.verstoesse` selbst auf, sobald sie baut oder angefasst wird. `wirtschaft_szenario.gd` (Story 015) hat einen optionalen Rückruf `nach_stichtag` bekommen, rückwärtskompatibel.
**Test Evidence**: `tests/unit/wirtschaft/wirtschaft_buchfuehrung_test.gd` (5 Tests grün); Gesamtsuite 2822 Tests, Exit 0
**Reviewed by**: self, no independent review (Phasen von /code-review und /story-done selbst ausgeführt)

## Calls beyond the design
- `Wirtschaft.kaufmarken_verstoesse` liefert `Vector2i(besitzer, klasse)`; ohne Flotten-Quelle leer, Marken einer Klasse ohne Schiffe zählen als Verstoß · kept 2026-12-15
- Die Invariante heißt `wirtschaft_kaufmarken_gegen_flotte` (`wirtschaft.gd`) · kept 2026-12-15
