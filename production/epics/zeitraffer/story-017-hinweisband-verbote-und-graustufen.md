# Story 017: Hinweisband, Verbote und Graustufen

> **Epic**: Zeitraffer, Rückkehr, Logbuch
> **Status**: Blocked — BLOCKED: UX-Spec wartet auf Freigabe — `design/ux/zeitraffer.md` (Status In Review, Commit 1d6c6de0); Status bleibt Blocked, bis der Nutzer die Spec freigibt
> **Layer**: Presentation
> **Type**: Visual/Feel
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-20
> **Last Updated**: 2026-12-21

## Context

**GDD**: `design/gdd/zeitraffer-rueckkehr-logbuch.md` (Regel 20, Interactions Zeile Test-Messung, Visual/Audio Requirements)
**Requirement**: `TR-zeitraffer-008` (Darstellung der Listen); Querschnitt ohne eigenen TR
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*
**UX Spec**: `design/ux/zeitraffer.md` (Status In Review, wartet auf Freigabe durch den Nutzer; Mockups `design/ux/mockups/zeitraffer-*.png`)

Querschnittsprüfung aller Screens dieses Systems, wenn Lauf, Aufholen, Halbblatt und Logbuch stehen: „nicht gesichert“ zeigt nur das Hinweisband von 17, ohne eigene Pille; kein Bild trägt Prozentzeichen, Tageszähler, Quote oder Serie; alle Glyphen sind in Graustufen unterscheidbar.

**ADR Governing Implementation**: ADR-0007: Darstellung: Lesesichten, Ereignisstrom, Render-on-Demand (§2: Meldungen des Spielstands über dessen Lesesicht)
**ADR Decision Summary**: Meldungen, die dem Spielstand gehören, liest die EO über dessen Lesesicht und zeigt sie im Hinweisband; der Zeitraffer zeigt keine eigene Meldung.
**ADR Version**: ADR-0007 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Graustufen-Aufnahme per Playwright im Web-Build (CSS-Filter auf dem Canvas), nicht im Spielcode.

**Control Manifest Rules (this layer)**:
- Required: Meldungen des Spielstands über dessen Lesesicht (EO).
- Forbidden: Kein Kern-Status über die Spielstand-Lesesicht.

---

## Acceptance Criteria

*From GDD `design/gdd/zeitraffer-rueckkehr-logbuch.md`, scoped to this story:*

- [ ] **AC-27** (UI, Regel 20) GIVEN der Spielstand meldet „nicht gesichert“, THEN steht über Halbblatt und Logbuch das Hinweisband „Nicht gesichert“ von 17, und im Kopf von Halbblatt und Logbuch steht keine Pille und kein Zinnober (UX-Spec `spielstand.md`, SP-OQ-5, Entscheidung des Nutzers 2026-12-08).
- [ ] **AC-33** (UI, Verbote) GIVEN eine Welt mit 10 Besuchen, WHEN Lauf, Aufholen, Halbblatt und Logbuch aufgenommen werden, THEN zeigt kein Bild ein Prozentzeichen, einen Tageszähler, eine Quote oder eine Serie (Test-Messung AC-23).
- [ ] **AC-36** (Visual, Abnahme durch den Lead) GIVEN `zr-graustufen.png` von Rückkehr-Ansicht und Logbuch, THEN sind alle Glyphen ohne Farbe unterscheidbar.

---

## Implementation Notes

- Hinweisband „Nicht gesichert“ gehört der EO (Regel 21) und liegt über Halbblatt und Logbuch; Werte in `src/anzeige/hinweisband_werte.gd`. Prüfen, dass Halbblatt und Logbuch das Band nicht verdecken (Z-Ordnung).
- AC-33 als Text-Scan der sichtbaren Labels je Screen (Playwright: Seitentext bzw. Canvas-Screenshot mit Sichtprüfung); Liste der verbotenen Muster in der Testfixture.
- AC-36: Lead-Sign-off im Beleg.

---

## Out of Scope

- Story 014 und 016: Aufbau von Halbblatt und Logbuch.

---

## Files

- `production/qa/evidence/zr-nicht-gesichert.png`, `production/qa/evidence/zr-graustufen.png` (Belege)
- `production/qa/evidence/story-017-hinweisband-verbote-und-graustufen-evidence.md` (Beleg mit Sign-off)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Visual/Feel
**Required evidence**:
- Visual/Feel: `production/qa/evidence/zr-graustufen.png` + sign-off in `production/qa/evidence/story-017-hinweisband-verbote-und-graustufen-evidence.md`; dazu Screenshots für AC-27 und AC-33

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: UX-Spec Zeitraffer (`design/ux/zeitraffer.md`, In Review, wartet auf Freigabe); `production/epics/zeitraffer/story-011-lauf-streifen-und-karte-im-lauf.md`, `production/epics/zeitraffer/story-014-rueckkehr-halbblatt-inhalt-und-groesse.md`, `production/epics/zeitraffer/story-016-logbuch-filter-eintragsarten-und-nur-lesen.md`
- Unlocks: None
