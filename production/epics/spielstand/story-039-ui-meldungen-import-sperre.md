# Story 039: Meldungen zu Import und Sperre — Screenshots je Meldung

> **Epic**: Spielstand
> **Status**: Ready
> **Layer**: Foundation
> **Type**: UI
> **Estimate**: S
> **Manifest Version**: 2026-12-12
> **Last Updated**: wird von /dev-story gesetzt

## Context

**GDD**: `design/gdd/spielstand.md`
**Requirement**: `TR-spielstand-013`, `TR-spielstand-007`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0002: Spielstand und Speicher-Port (§4, §13, §18); die Darstellung folgt ADR-0007
**ADR Decision Summary**: „Woanders geöffnet“ erscheint als Sperre über der Karte, „Bitte aktualisieren“, „Datei beschädigt“ und „Schon geladen“ als Grund-Zeile im Kopf des Import-Sheets, „Einträge fehlen“ als Sheet nach dem Neuladen über der Karte (Träger ist die Marke `ersetzen_offen`).
**ADR Version**: 2026-12-12

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Test-Schalter lösen die Meldungen aus; Chromium über das Playwright-Plugin.

**Control Manifest Rules (Foundation)**:
- Required: Meldungen, die dem Spielstand gehören, laufen über dessen Lesesicht.
- Required: Die Information „Einträge fehlen“ übersteht das Neuladen.

---

## Acceptance Criteria

*From GDD `design/gdd/spielstand.md`, scoped to this story (AC-40 Teil 2):*

- [ ] **AC-40** (Teil) Je Meldung „Bitte aktualisieren“, „Datei beschädigt“, „Woanders geöffnet“, „Schon geladen“, „Einträge fehlen“ und der Import-Vergleich liegt ein Screenshot in `production/qa/evidence/`, und Ort und Aktion entsprechen der Tabelle Meldungen in den UI Requirements.
- [ ] **AC-32** (Anzeige) Nach dem automatischen Neuladen erscheint die Meldung „Einträge fehlen“ als Sheet über der Karte (geprüft wird, dass sie erscheint, nicht ihr Wortlaut).

---

## Implementation Notes

- Der Wortlaut ist vorläufig; Anzeigetexte groß, der Status im Fließtext klein (GDD AC-40).
- „Einträge fehlen“ nutzt `LadeErgebnis.eintraege_fehlen` aus Story 020.
- UX-Spec `design/ux/spielstand.md` benennt für „Einträge fehlen“ keinen Ort; maßgeblich ist die Tabelle Meldungen im GDD.

---

## Out of Scope

- Story 038: Sicherungsmeldungen.
- Menü Spielstand (UX SP-2 bis SP-17), siehe Abschlussbericht.

---

## Files

- `src/spielstand/spielstand_lesesicht.gd`
- `tests/web/spielstand_meldungen_import_test.gd`
- `production/qa/evidence/spielstand-meldung-eintraege-fehlen.png` (und je ein weiterer für die übrigen fünf)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: UI
**Required evidence**:
- UI: je ein gespeicherter Screenshot je Meldung in `production/qa/evidence/`.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/spielstand/story-038-ui-meldungen-sicherung.md`, `production/epics/spielstand/story-018-import-vergleich.md`, `production/epics/spielstand/story-020-ersetzen-scheitert.md`, `production/epics/spielstand/story-035-kern-waechter-zwei-instanzen.md`
- Unlocks: None
