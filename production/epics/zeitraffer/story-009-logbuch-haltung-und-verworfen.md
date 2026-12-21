# Story 009: Logbuch-Haltung und Kennzeichen „verworfen“

> **Epic**: Zeitraffer, Rückkehr, Logbuch
> **Status**: Complete
> **Layer**: Presentation
> **Type**: Logic
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-21
> **Last Updated**: 2026-12-21

## Context

**GDD**: `design/gdd/zeitraffer-rueckkehr-logbuch.md` (Regel 18, Formulas F7, Edge Cases „mehr Zeilen als `logbuch_zeilen_max`“, „Ereigniszeile nach `nachlauf_s`“, „Spielstand ohne `logbuch`“)
**Requirement**: `TR-zeitraffer-007`, `TR-zeitraffer-008`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Die Story baut die Haltungsregel F7: Eine Zeile bleibt, wenn sie höchstens `logbuch_alter_s` alt ist und zu den neuesten `logbuch_zeilen_max` gehört; die älteste fällt zuerst. Fiel seit dem letzten Besuch eine Zeile, setzt das System das Kennzeichen „verworfen“, und VERLAUF beginnt mit „Ältere Einträge nicht gehalten“. Getestet wird gegen gefälschte Zusammenfassungen; die echten liefert Story 010.

**ADR Governing Implementation**: ADR-0007: Darstellung: Lesesichten, Ereignisstrom, Render-on-Demand (§3, Logbuch aus Zusammenfassungen); ADR-0002 (§15)
**ADR Decision Summary**: Logbuch-Zeilen kommen aus den Zusammenfassungen des Kerns, nicht aus dem Strom und unabhängig vom Puffer. Nachweis-Fenster kopiert das Logbuch nicht, es liest sie bei jedem Öffnen aus dem Nachweis.
**ADR Version**: ADR-0007 2026-12-11; ADR-0002 2026-12-20

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Keine post-cutoff API.

**Control Manifest Rules (this layer)**:
- Required: Logbuch-Zeilen kommen aus den Zusammenfassungen des Kerns, nicht aus dem Strom und unabhängig vom Puffer.

---

## Acceptance Criteria

*From GDD `design/gdd/zeitraffer-rueckkehr-logbuch.md`, scoped to this story:*

- [ ] **AC-11** (F7, Edge Cases) GIVEN 200 Zusammenfassungen über 10 Tage, WHEN der Besuch beginnt, THEN hält `logbuch` höchstens 128 Zeilen, alle höchstens 604 800 s alt und die neuesten, das Kennzeichen „verworfen“ ist gesetzt, und die erste Zeile von VERLAUF lautet „Ältere Einträge nicht gehalten“.
- [ ] **AC-25** (Regel 18, Edge Cases) GIVEN ein Ereignis, das länger als `nachlauf_s` vorbei ist, THEN bleibt seine Zeile im Logbuch. GIVEN ein Spielstand ohne Schlüssel `logbuch`, THEN ist das Logbuch leer, und die Nachweis-Fenster stehen trotzdem.

---

## Implementation Notes

- F7: `zeile_halten = (t_zeile ≥ jetzt − logbuch_alter_s)` und unter den neuesten `logbuch_zeilen_max`; `jetzt` = Spielzeit beim Laden oder Schreiben des Schlüssels. Werte aus der Regeldatei (Story 001).
- Kennzeichen „verworfen“: gesetzt, wenn eine Zeile mit `t_zeile` > `neu_ab_s` fällt; „Ältere Einträge nicht gehalten“ als Textschlüssel, erste Zeile der VERLAUF-Liste (Listenmodell, gezeichnet in Story 014).
- Ereigniszeilen bleiben unabhängig von der Lesesicht von Ereignisse (klein); nur das „Beendet“ eines abgelehnten Ereignisses ohne `ereignis_ende` liest das Logbuch aus deren Lesesicht (ADR-0007 §3).
- AC-25 Teil 2: Das Listenmodell holt Nachweis-Fenster über `LesesichtPort.nachweis_lesen(snapshot)`; im Test ein Nachweis-Double mit 2 Fenstern bei leerem `logbuch`.
- Zusammenfassungen im Test als gefälschte Liste über eine schmale Eingangsschnittstelle; dieselbe Schnittstelle bedient später Story 010.

---

## Out of Scope

- Story 010: echte Zusammenfassungen aus dem Kern.
- Story 014 und 016: Zeichnen der Listen.

---

## Files

- `src/anzeige/zeitraffer/logbuch_haltung.gd`
- `src/anzeige/zeitraffer/logbuch_liste.gd`
- `tests/unit/zeitraffer/logbuch_haltung_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/zeitraffer/logbuch_haltung_test.gd` — must exist and pass

**Status**: [x] Created and passing (2026-12-21)

---

## Dependencies

- Depends on: `production/epics/zeitraffer/story-007-abschnitt-logbuch-als-eigenabschnitt.md`
- Unlocks: `production/epics/zeitraffer/story-010-kern-zusammenfassungen-und-gleiches-logbuch.md`, `production/epics/zeitraffer/story-014-rueckkehr-halbblatt-inhalt-und-groesse.md`, `production/epics/zeitraffer/story-016-logbuch-filter-eintragsarten-und-nur-lesen.md`

## Completion Notes
**Completed**: 2026-12-21
**Criteria**: 2/2 passing (AC-11, AC-25)
**Deviations**: /dev-story und /story-done von Hand in der Zeitraffer-Session (autonomer Auftrag des Nutzers vom 2026-12-21); kein separater /code-review-Lauf; Checkpoint `active.md` nicht ersetzt, weil mehrere Sessions ihn teilen
**Test Evidence**: tests/unit/zeitraffer/logbuch_haltung_test.gd (10 Fälle, grün); Zeitraffer-Suiten 117 Fälle grün
**Run result**: N/A — Haltung und Listenmodell ohne eigenen Bildschirm; das Logbuch zeigt Story 016
**Reviewed by**: lean (QL-Gates übersprungen)

## Calls beyond the design
- Eingang eintraege_aufnehmen(neue: Array[LogbuchQuelle.Zeile], jetzt_s, t0_s) nimmt fertige Zeilen an; das Übersetzen der 6 Werte gehört zu Story 010 (logbuch_haltung.gd) · kept 2026-12-21
- halten(jetzt_s, t0_s) wendet F7 beim Laden ohne neue Zeilen an · kept 2026-12-21
- „Neueste“ nach Position bei chronologischer Eingabe; Alter je Zeile geprüft · kept 2026-12-21
- Ein ungültiger Stapel wird ganz abgelehnt (UNGUELTIG = -1, push_error), die Quelle bleibt unverändert · kept 2026-12-21
- Hinweis-Textschlüssel zr.aeltere_nicht_gehalten (logbuch_liste.gd), Texttabelle fehlt noch · kept 2026-12-21
- VERLAUF zeigt nur Zeilen mit zeit > neu_ab_s; NACHWEIS zeigt alle Fenster ungefiltert, der Filter „seit dem letzten Besuch“ gehört zu Story 014 · kept 2026-12-21
- Das Kennzeichen „verworfen“ löscht die Haltung nie; das Zurücksetzen beim Öffnen gehört zur Besuchsgrenze (Story 008) · kept 2026-12-21
