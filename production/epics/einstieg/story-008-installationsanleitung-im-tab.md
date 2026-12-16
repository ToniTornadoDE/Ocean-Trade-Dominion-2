# Story 008: Installationsanleitung im Tab

> **Epic**: Einstieg
> **Status**: Blocked
> **Layer**: Presentation
> **Type**: UI
> **Estimate**: M (etwa 1 Tag)
> **Manifest Version**: 2026-12-16
> **Last Updated**: 2026-12-16 (angelegt durch producer, S21-A1, `/create-stories einstieg`)

> **BLOCKED**: ADR-0009 is Proposed — accept it with `/architecture-decision accept ADR-0009` once decided. ADR-0010 is Proposed — accept it with `/architecture-decision accept ADR-0010` once decided (ADR-0010 hängt zusätzlich an ADR-0012, ebenfalls Proposed).

## Context

**GDD**: `design/gdd/einstieg.md` (Regel 3; Open Questions OQ-1, OQ-2; AC-3)
**Requirement**: `TR-einstieg-003`, `TR-einstieg-004`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Im Tab bei leerem Speicher (L3) steht das Sheet „Linienwerk installieren“ mit dem Satz „Dein Spielstand ist nur in der App dauerhaft sicher.“ und drei Schritten für iOS Safari; auf anderen Systemen ein allgemeiner Text. Genau ein Knopf „Im Browser probieren“ öffnet das Gründungsblatt im Tab; einen Install-Knopf gibt es nicht.

**ADR Governing Implementation**: ADR-0009 §6 (iOS- und App-Erkennung, Proposed); ADR-0010 Entscheidungen 1 und 2 (Manifest `display: standalone`, Proposed); ADR-0012 §2 (Header für das Manifest, Proposed); ADR-0007 §1
**ADR Decision Summary**: Noch nicht entschieden. Nach Annahme: Der Host erkennt Tab gegen App und iOS gegen andere und reicht beides an die Darstellung; der Einstieg ruft `JavaScriptBridge` nie selbst.
**ADR Version**: 2026-12-14 (ADR-0009, ADR-0010, ADR-0012; alle Proposed)

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Web-Export, `display-mode: standalone` und `navigator.standalone` nur über den Host; Erkennung im Godot-Web-Export NOT SOURCEABLE (GDD OQ-1).

---

## Acceptance Criteria

- [ ] **AC-1 Anleitung (GDD AC-3).** In Chromium ohne Emulation von `display-mode: standalone` und mit leerem Speicher steht die Anleitung mit drei Schritten und genau einem Knopf „Im Browser probieren“; ein Tipp darauf öffnet das Gründungsblatt (Platzhalter bis Reederei-Identität).
- [ ] **AC-2 Allgemeiner Text.** Mit einem User-Agent ohne iOS steht der allgemeine Text (gilt nach Annahme von ADR-0009 §6).
- [ ] **AC-3 Belege.** Retained Screenshots `einstieg-anleitung-ios.png` und `einstieg-anleitung-allgemein.png` in `production/qa/evidence/`; der Handtest im Safari-Tab auf dem iPhone ist als offener Prüfpunkt im Evidence-Dokument vermerkt.

---

## Implementation Notes

- Texte aus den Texttabellen (writer), keine fest verdrahteten Sätze.
- Der spätere Weg „In die App umziehen“ aus dem Menü Spielstand gehört nicht in diese Story.

---

## Out of Scope

- Android-Install-Aufforderung (GDD OQ-2)
- Umzug über Export und Import, Link „Spielstand importieren“ (GDD AC-14)

---

## Files

- `src/anzeige/einstieg/anleitung.tscn`, `src/anzeige/einstieg/anleitung.gd` (neu)
- `production/qa/evidence/einstieg-008-evidence.md` (neu)

---

## Test Evidence

**Story Type**: UI
**Required evidence**:
- Retained screenshots `production/qa/evidence/einstieg-anleitung-ios.png`, `production/qa/evidence/einstieg-anleitung-allgemein.png`

**Status**: [ ] Not yet created

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Dependencies

- Depends on: `production/epics/einstieg/story-004-verteilung-l1-bis-l10.md`
- Blockiert durch: ADR-0009, ADR-0010, ADR-0012 (Proposed)
- Unlocks: keine
