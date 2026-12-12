# Story 038: Meldungen zur Sicherung — Screenshots je Meldung

> **Epic**: Spielstand
> **Status**: Ready
> **Layer**: Foundation
> **Type**: UI
> **Estimate**: S
> **Manifest Version**: 2026-12-12
> **Last Updated**: wird von /dev-story gesetzt

## Context

**GDD**: `design/gdd/spielstand.md`
**Requirement**: `TR-spielstand-006`, `TR-spielstand-008`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0002: Spielstand und Speicher-Port (§3, §17); die Darstellung folgt ADR-0007
**ADR Decision Summary**: Der Spielstand stellt seinen Status über eine Lesesicht bereit; „Nicht gesichert“, „Speicher voll“ und „Speichern nicht möglich“ erscheinen als Hinweisband oben (Speichern nicht möglich zuerst als Sheet), „Sichern hängt“ als Sperre über der Karte.
**ADR Version**: 2026-12-12

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Test-Schalter lösen die Meldungen aus; Chromium über das Playwright-Plugin.

**Control Manifest Rules (Foundation)**:
- Required: Meldungen, die dem Spielstand gehören, laufen über dessen Lesesicht, nie über den Kern-Status.
- Required: Anzeigetexte groß, der Status im Fließtext klein (Entscheidung des Nutzers 2026-12-08, GDD AC-40).

---

## Acceptance Criteria

*From GDD `design/gdd/spielstand.md`, scoped to this story (AC-40 Teil 1; AC-35 und AC-34 Anzeige):*

- [ ] **AC-40** (Teil) Je Meldung „Nicht gesichert“, „Speicher voll“, „Speichern nicht möglich“ und „Sichern hängt“ liegt ein Screenshot in `production/qa/evidence/`, und Ort und Aktion entsprechen der Tabelle Meldungen in den UI Requirements.
- [ ] **AC-35** (Anzeige) Bei einem Quota-Fehler zeigt das Hinweisband „Speicher voll“ statt „Nicht gesichert“, und ein Tipp darauf öffnet das Menü Spielstand mit dem Export.
- [ ] **AC-34** (Anzeige) Ohne Datenbank nennt der Kopf des Menüs den Grund „In diesem Fenster wird nichts gesichert.“ ohne Stand-Zeile; „Exportieren“, „Importieren“ und „Neue Welt“ sind gesperrt, ein Tipp öffnet nichts, es entsteht kein Download, der Link „Spielstand importieren“ ist gesperrt.

---

## Implementation Notes

- Sheet und Band zeichnet das Presentation-Epic; ohne dessen Stand zeichnet das Testgerüst ein Platzhalter-Band, der Beleg gilt dann für die Lesesicht und wird später mit dem echten Band wiederholt.
- Prüfen gegen UX-Spec `design/ux/spielstand.md` (SP-1, SP-13).

---

## Out of Scope

- Story 039: Meldungen zu Import und Sperre.
- Menü Spielstand (UX SP-2 bis SP-17), siehe Abschlussbericht.

---

## Files

- `src/spielstand/spielstand_lesesicht.gd`
- `tests/web/spielstand_meldungen_sicherung_test.gd`
- `production/qa/evidence/spielstand-meldung-nicht-gesichert.png` (und je ein weiterer für die übrigen drei)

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

- Depends on: `production/epics/spielstand/story-022-zustaende-ohne-speicher-gesperrt.md`, `production/epics/spielstand/story-037-ui-band-probe-im-browser.md`
- Unlocks: Story 039
