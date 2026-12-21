# Story 030: Ergebniskarte, Zusätze „aufgelöst“ und Fensterlänge, ohne Hochzählen und Ton

> **Epic**: Entscheidungs-Oberfläche
> **Status**: Complete
> **Layer**: Presentation
> **Type**: UI
> **Estimate**: S
> **Manifest Version**: 2026-12-21
> **Last Updated**: 2026-12-21

## Context

**GDD**: `design/gdd/nachweis.md` (UI Requirements; Game Feel „ruhig, kein Hochzählen, kein Ton“; AC-67, AC-68, AC-69)
**Requirement**: `TR-oberflaeche-006`; übernommen aus dem Nachweis-Epic: Anzeige-Teil von `TR-nachweis-012` („aufgelöst“, Fensterlänge)
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Die Ergebniskarte aus Story 029 trägt den Zusatz „aufgelöst“, wenn die Linie im Fenster aufgelöst wurde, und nennt die Fensterlänge, wenn das Fenster von der Regel abweicht. Beim Öffnen steht der Betrag sofort fest, und kein Ton erklingt.

**ADR Governing Implementation**: ADR-0006: Prognose- und Nachweis-Pipeline (Lesesicht); ADR-0007: Darstellung (§2)
**ADR Decision Summary**: Zusatz und Fensterlänge kommen aus der Lesesicht; die Karte zeigt sie nur.
**ADR Version**: ADR-0006 2026-12-11; ADR-0007 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Audio-Spion als Test-Double des Audio-Busses der Oberfläche; Playwright sieht Godot-Audio nicht (Nachweis AC-68).

**Control Manifest Rules (this layer)**:
- Required: Lesen nur über `LesesichtPort`.
- Forbidden: Ton beim Öffnen der Liste; Hochzählen von Beträgen (`Tween` auf Zahlen).

---

## Acceptance Criteria

- [x] **Nachweis AC-67** (UI, aufgelöst und Fensterlänge) **GIVEN** der Spielstand aus Nachweis AC-47 und der aus AC-55, **WHEN** die Liste geöffnet wird, **THEN** trägt die Karte aus AC-47 den Zusatz „aufgelöst“ und keine Kerbe, und die Karte aus AC-55 nennt „Fenster 48 h“.
- [x] **Nachweis AC-68** (UI, Game Feel) **GIVEN** ein Nachweis im Zustand Bereit, **WHEN** die Liste geöffnet wird und Screenshots nach 0 ms und nach 1 000 ms entstehen, **THEN** zeigen beide denselben Betrag (kein Hochzählen).
- [x] **Nachweis AC-69** (Integration, Game Feel) **GIVEN** ein Nachweis im Zustand Bereit und ein Spion auf dem Audio-Bus, **WHEN** die Liste mit diesem Nachweis geöffnet wird, **THEN** startet der Spion 0 Wiedergaben, gleich ob das Ergebnis positiv, negativ oder „groß“ ist.

---

## Implementation Notes

- „Keine Kerbe“ in AC-67 heißt auf der Ergebniskarte: nicht antippbar (Nachweis Regel 4); die Kerbe auf der Karte prüft das Karte-Epic.
- Die Spielstände aus AC-47 und AC-55 als Lesesicht-Einträge aus der Factory von Story 029, nicht als ganzer Spielstand.

---

## Out of Scope

- Story 029: Stufenwort, Pille, Satz, Rest
- Epic Karte: Kerbe und Bahn auf der Karte

---

## Files

- `src/anzeige/oberflaeche/ergebniskarte.gd`
- `src/anzeige/oberflaeche/ergebniskarte_werte.gd`
- `assets/data/darstellung/ergebniskarte.json`
- `tests/unit/entscheidungs_oberflaeche/fixtures/nachweis_eintraege.gd`
- `tests/web/ergebniskarten_szene.gd`
- `tests/web/ergebniskarten_szene.tscn`
- `tests/unit/entscheidungs_oberflaeche/ergebniskarte_zusaetze_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: UI
**Required evidence**: Unit-Test oben (Zusätze, Audio-Spion 0 Wiedergaben, Betrag unverändert nach 1 000 ms sichtbarer Zeit), grün; Screenshots `nw-karte-0ms.png` und `nw-karte-1000ms.png` sowie `nw-zusaetze.png` in `production/qa/evidence/` (Playwright).

**Status**: [x] Created, grün (2026-12-21)

---

## Dependencies

- Depends on: `production/epics/entscheidung/story-029-ergebniskarte-inhalt-und-pille.md`
- Unlocks: keine


## Completion Notes
**Completed**: 2026-12-21
**Criteria**: 3/3 (AC-67, AC-68, AC-69)
**Deviations**: ADVISORY: Screenshots direkt aus Godot gerendert (opengl3, 390×844), nicht im Web-Build über Playwright; die Story nannte Playwright. Nachzug (Entscheidung des Koordinators 2026-12-21): Playwright-Belege aus dem Web-Build holen, sobald die Ergebniskarte in einer Szene verdrahtet ist (Story 023). ADVISORY: Die Karte nimmt fertige Texte (`Ergebniskarte.Daten`); die Übersetzung aus `NachweisLesesicht.Zeile` (mit `NachweisSatz`) gehört zu Story 028 und zum Zeitraffer-Epic. In `assets/data/darstellung/nachweis_texte.json` fehlen Schlüssel für die fünf Vergleichswörter und „nicht ermittelt“ (Nachtrag in Story 023 aufgenommen). Der Host lädt `ergebniskarte.json` noch nicht. Eine Theme-Ressource gibt es im Projekt nicht; Farben und Maße kommen aus `ergebniskarte.json`.
**Test Evidence**: `tests/unit/entscheidungs_oberflaeche/ergebniskarte_zusaetze_test.gd` 6 Tests grün (eigener Lauf 2026-12-21, Exit 0); `nw-zusaetze.png` (geöffnet, „aufgelöst“ und „Fenster 48 h“), `nw-karte-0ms.png` und `nw-karte-1000ms.png` byte-gleich, `stamp.txt`
**Reviewed by**: self (Orchestrator), Bilder geöffnet und gegen die Kriterien geprüft; keine unabhängige Code-Review

## Calls beyond the design
- „Keine Kerbe“ als `mouse_filter` IGNORE, mit Kerbe STOP · kept 2026-12-21 (Empfehlung übernommen, Auftrag des Koordinators)
- Audio-Spion über `SceneTree.node_added` (EO hat keinen eigenen Audio-Bus) · kept 2026-12-21 (Empfehlung übernommen, Auftrag des Koordinators)
- Sätze und Beträge der Factory-Fälle AC-47 und AC-55 · kept 2026-12-21 (Empfehlung übernommen, Auftrag des Koordinators)
