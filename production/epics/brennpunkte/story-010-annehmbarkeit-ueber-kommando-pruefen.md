# Story 010: Nur Annehmbares anbieten: `kommando_pruefen`, Gesperrt, keine Ziel-Linie

> **Epic**: Brennpunkte und Maßnahmen
> **Status**: Complete
> **Layer**: Feature
> **Type**: Logic
> **Estimate**: M (etwa 1 Tag)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-15

## Context

**GDD**: `design/gdd/brennpunkte-und-massnahmen.md` (Regeln 3 und 9; Edge Cases „kein Katalog-Eintrag gültig“, „keine Ziel-Linie“; AC-8 Teil Gründe, AC-17, AC-18)
**Requirement**: `TR-brennpunkte-002`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Jeder Katalog-Eintrag wird über `KommandoPort.kommando_pruefen` wirkungsfrei geprüft; die Antwort ist die Prüfung des besitzenden Systems. Ein Eintrag, der nur an `zu_wenig_schiffe` scheitert, steht im Zustand Gesperrt mit Verweis auf den Schiffskauf und zählt zu `massnahmen_je_brennpunkt`. Ein Eintrag mit anderem Grund fehlt. Ohne bestimmbare Ziel-Linie entfallen die Einträge mit Ziel-Linie; Grundsatz und Verweis bleiben. Sind alle Einträge ungültig, meldet die Lesesicht „keine gültige Maßnahme“. Brennpunkte fügt keinen eigenen Grund hinzu. Höchstens 9 Prüfaufrufe je Lesung.

**ADR Governing Implementation**: ADR-0005: Fachsystem-Modulvertrag (§4, §7)
**ADR Decision Summary**: `kommando_pruefen` ist wirkungsfrei: keine Vormerkung, kein Zähler, kein Log, kein Journal, keine Ereignisse. Brennpunkte ruft es höchstens 9-mal je Lesung und sendet nie.
**ADR Version**: 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Gründe als `StringName` des besitzenden Systems unverändert weiterreichen.

**Control Manifest Rules (this layer)**:
- Hinweis: Die Feature-Regeln des Manifests nennen Brennpunkte nicht; es gelten die Core-Regeln zu Kommandos.
- Required: Prüfung über `KommandoPort.kommando_pruefen`; Prüfsumme samt Zählern vor und nach jedem Aufruf gleich
- Forbidden: eigener Ablehnungsgrund; `kommando_senden`; Aufruf konkreter Prüfklassen anderer Systeme

---

## Acceptance Criteria

*Aus `design/gdd/brennpunkte-und-massnahmen.md`, auf diese Story zugeschnitten:*

- [x] **AC-17** GIVEN FB(1, A) mit 2/3 Schiffen und `SR-Double` lehnt `schiffszahl_setzen(A, 3)` mit `zu_wenig_schiffe` ab, THEN steht der Eintrag im Zustand Gesperrt mit Verweis auf Schiff kaufen, und kein Kommando erreicht den Kern. Lehnt das Double mit einem anderen Grund ab, fehlt der Eintrag. Log und P bleiben unverändert. Der gesperrte Eintrag zählt zu `massnahmen_je_brennpunkt`. Hat ein Brennpunkt nur gesperrte Einträge, gilt er als ohne gültige Maßnahme.
- [x] **AC-18** GIVEN jeder Fall einzeln, THEN gilt: Ein Umstieg-Engpass an Hafen 2 mit `wartend_hl` 0 für alle Linien bietet nur `grundsatz_setzen(beim_laden, direkt)` und den Verweis. Ein Kai-Engpass, in dessen Warteschlange nur Schiffe ohne Linie stehen, bietet nur den Grundsatz und den Verweis. Ist auch der Grundsatz schon gesetzt, meldet die Lesesicht „keine gültige Maßnahme“.
- [x] **AC-8 (Teil Gründe)** GIVEN `SR-Double` lehnt mit `zu_wenig_schiffe` und `LT-Double` mit `takt_unveraendert` ab, WHEN die Einträge gelesen werden, THEN trägt die Lesesicht genau diese Gründe ohne eigenen Zusatzgrund, und Log, P und E bleiben unverändert.
- [x] GIVEN drei Brennpunkte mit je drei Einträgen, WHEN einmal gelesen wird, THEN protokollieren die Kommando-Doubles höchstens 9 Aufrufe von `kommando_pruefen` und 0 von `kommando_senden` (TR-brennpunkte-002).

---

## Implementation Notes

- Zustände eines Eintrags in der Lesesicht: Angeboten, Gesperrt (mit Grund und Verweis); fehlende Einträge erscheinen nicht.
- Die Anzeige des Grunds am Knopf nach dem Bestätigen (AC-8, Sheet) gehört zur Entscheidungs-Oberfläche.

---

## Out of Scope

- Story 013: Neuprüfung beim Bestätigen (`*_unveraendert`)
- Darstellung Gesperrt (K6, `bm_kein_schiff`) und „Hier hilft gerade keine Maßnahme.“ (`bm_keine_massnahme`): Presentation-Epic Entscheidungs-Oberfläche (AC-32, AC-33)

---

## Files

- `src/systeme/brennpunkte/brennpunkt_katalog.gd` (geändert: `geprueft`, `ohne_gueltige_massnahme`, `weiterlinie` nur mit `wartend_hl` > 0)
- `src/systeme/brennpunkte/katalog_eintrag.gd` (geändert: `Zustand`, `grund`)
- `tests/unit/brennpunkte/brennpunkte_annehmbarkeit_test.gd` (neu)
- `tests/unit/brennpunkte/doubles/kern_double.gd` (geändert: `pruefung_je_art_setzen`)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/brennpunkte/brennpunkte_annehmbarkeit_test.gd` — must exist and pass

**Status**: [x] Created and passing

---

## Dependencies

- Depends on: `production/epics/brennpunkte/story-009-katalog-und-ziel-linie.md`, `production/epics/simulationskern/story-019-zustandsmaschine-und-annahmeregeln.md`
- Unlocks: `production/epics/brennpunkte/story-011-bearbeitet-aus-dem-besuchslog.md`, `production/epics/brennpunkte/story-013-kandidaten-und-neupruefung.md`

## Completion Notes
**Completed**: 2026-12-15
**Criteria**: 4/4 passing (AC-17, AC-18, AC-8 Teil Gründe, 9-Aufrufe-Grenze durch `brennpunkte_annehmbarkeit_test.gd`)
**Deviations**: Advisory: `geprueft` nimmt `regeln` und `kommandos: KommandoPort` als Parameter. AC-8 Teil Gründe: `takt_unveraendert` gehört zur Neuprüfung beim Bestätigen (Story 013); in dieser Lesung fehlt ein mit einem anderen Grund als `zu_wenig_schiffe` abgelehnter Eintrag (AC-17). Der Test belegt deshalb: Grund `zu_wenig_schiffe` unverändert, kein Zusatzgrund, kein Senden.
**Test Evidence**: `tests/unit/brennpunkte/brennpunkte_annehmbarkeit_test.gd`; Gesamtsuite 2869 Fälle, 0 Fehler, Exit 0
**Reviewed by**: self, Phasen von /code-review (APPROVED WITH SUGGESTIONS; Engine-Helfer nicht gestartet), kein unabhängiger Reviewer
**Run result**: N/A — Logic-Story ohne sichtbare Ausgabe

## Calls beyond the design
- `weiterlinie` liefert 0 (keine Ziel-Linie), wenn keine Linie am Hafen `wartend_hl` > 0 hat; vorher wählte sie die kleinste Linie mit 0 (AC-18). Datei: `brennpunkt_katalog.gd` · kept 2026-12-15
- Gesperrte Einträge zählen zum Deckel `massnahmen_je_brennpunkt`, kein Nachrücken · kept 2026-12-15
- Der Verweis `schiff_kaufen` wird einem gesperrten Eintrag angehängt, falls er fehlt · kept 2026-12-15
