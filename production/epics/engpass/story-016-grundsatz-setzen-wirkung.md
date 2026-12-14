# Story 016: `grundsatz_setzen`: Wirkung

> **Epic**: Engpass und Grundsätze
> **Status**: Ready
> **Layer**: Core
> **Type**: Logic
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: wird von /dev-story gesetzt

## Context

**GDD**: `design/gdd/engpass-und-grundsaetze.md` (Regel 9; Edge Case „gleiche Sekunde“; AC-19, AC-27)
**Requirement**: `TR-engpass-007`, `TR-engpass-003`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Die Wirkung ändert einen Grundsatz des Besitzers des Kommandos. Er gilt ab der nächsten Entscheidung: Schiffe am Kai, ihre Liegezeit und schon geladene Posten bleiben unberührt. Kommandos laufen in Phase 255 nach allen Ereignissen der Sekunde.

**ADR Governing Implementation**: ADR-0005: Fachsystem-Modulvertrag (§4, §5)
**ADR Decision Summary**: `kommando_anwenden` wiederholt die Prüfung und führt die Wirkung in Phase 255 aus.
**ADR Version**: 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Keine nach dem Wissensstand neuen APIs betroffen.

**Control Manifest Rules (this layer)**:
- Required: Wirkung wiederholt die Prüfung; scheitert sie, steigt E nach den Regeln des Kerns
- Forbidden: Rückwirkung auf Schiffe am Kai oder geladene Posten
- Guardrail: Besitzer 2 bleibt unverändert, wenn Besitzer 1 setzt

---

## Acceptance Criteria

*Aus `design/gdd/engpass-und-grundsaetze.md`, auf diese Story zugeschnitten:*

- [ ] **AC-19** GIVEN S1 am Kai, wartend S2 (T, Lösch-Menge 120), S3 (T + 10, 80), S4 (T + 20, 0), WHEN in t `liegezeit_ende` von S1 und `grundsatz_setzen(am_kai, wenig_arbeit)` zusammenfallen, THEN geht in t S2 an den Kai (die Wahl gilt noch nicht), bei der nächsten Freigabe S4; Liegezeit und Posten von S1 bleiben unverändert.
- [ ] **AC-27 (Teil Wirkung)** GIVEN `bei_stau` `kurz_laden` von Besitzer 1 angenommen, WHEN gelesen wird, THEN gilt die Wahl für Besitzer 1, und die Grundsätze von Besitzer 2 sind unverändert.

---
- [ ] **AC-B1** (Review Sprint 14, aus engpass/015) Die Nutzdaten-Schlüssel `fach` und `wahl` (`Engpass.NUTZ_FACH`, `NUTZ_WAHL`) stehen im GDD nicht; Tabelle `grundsatz_setzen` (Zeile 82) um die Schlüsselnamen ergänzen lassen (game-designer) und Test gegen die dort genannten Namen.
- [ ] **AC-B2** (Review Sprint 14, aus engpass/015) `kommando_pruefen` lehnt `grundsatz_setzen` für Besitzer 0 oder außerhalb 1 bis 255 nicht ab (`EngpassZustand.besitzer_gueltig`), und `grundsaetze()` legt beim Lesen einen Eintrag an. Belegt: Wirkung und Prüfung für ungültigen Besitzer entschieden und getestet (Ablehnung oder Kern-Garantie dokumentiert); die Wirkung schreibt nur über `grundsaetze_setzen` und lässt keinen Standardeintrag im Zustand zurück, der die Kopie vom Original unterscheidet.

## Implementation Notes

- Die Wirkung schreibt nur den Namen der Wahl in `EngpassGrundsaetze` des Besitzers; es gibt keine Nachwirkung auf Warteschlangen.
- Die Gleichzeitigkeit aus AC-19 zeigt der Test mit einem Aufruf von `kai_freigeben` in der Sekunde und dem Kommando danach (Phase 255).

---

## Out of Scope

- Story 015: Prüfung
- Story 028: Wirkung von `kurz_laden` beim Laden

---

## Files

- `src/systeme/engpass/engpass.gd`
- `tests/unit/engpass/engpass_grundsatz_wirkung_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/engpass/engpass_grundsatz_wirkung_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/engpass/story-015-grundsatz-setzen-pruefkette.md`, `production/epics/engpass/story-013-grundsatz-am-kai-ordnung.md`
- Unlocks: `production/epics/engpass/story-017-lade-regeln.md`
