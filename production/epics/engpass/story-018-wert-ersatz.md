# Story 018: `wert_ersatz` für die Wahl `wertvoll`

> **Epic**: Engpass und Grundsätze
> **Status**: Ready
> **Layer**: Core
> **Type**: Logic
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: wird von /dev-story gesetzt

## Context

**GDD**: `design/gdd/engpass-und-grundsaetze.md` (Formulas `wert_ersatz`; Regel 7 Beim Laden `wertvoll`; AC-7)
**Requirement**: `TR-engpass-004`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

`wert_ersatz` ist `erloes_je_teu(herkunft, ziel)` aus Wirtschaft und Abrechnung (reine Funktion). Es zählt die Herkunft, nicht der aktuelle Hafen. Er ist der Ordnungswert bei `wertvoll`. Die Matrix kennt die Richtung Engpass → Wirtschaft (`erloes_je_teu`, lesend); Fracht darf Wirtschaft nur mit `fracht_abgeliefert` rufen.

**ADR Governing Implementation**: ADR-0005: Fachsystem-Modulvertrag (§8)
**ADR Decision Summary**: Engpass liest `erloes_je_teu` lesend und als reine Funktion über `WirtschaftApi`; keine weiteren Richtungen.
**ADR Version**: 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Keine nach dem Wissensstand neuen APIs betroffen.

**Control Manifest Rules (this layer)**:
- Required: Abhängigkeit `WirtschaftApi` per Konstruktor
- Forbidden: konkrete Klasse von Wirtschaft; Fließkomma
- Guardrail: Aufruf ist wirkungsfrei

---

## Acceptance Criteria

*Aus `design/gdd/engpass-und-grundsaetze.md`, auf diese Story zugeschnitten:*

- [ ] **AC-7** GIVEN an Hafen 2 Welt-Ladung 2→3 und 2→4 und Ladung von b 1→3, WHEN `wert_ersatz` gelesen wird, THEN ist er 12 000, 8 000 und 17 000 (`erloes_grund` 2 000, `erloes_je_sm` 50; Distanzen 200, 120 und 300 sm); es zählt die Herkunft, nicht der aktuelle Hafen.
- [ ] GIVEN `erloes_je_sm` 0, WHEN zwei Ladungen verglichen werden, THEN haben beide denselben `wert_ersatz`, und `warten_seit` und Kennung entscheiden.

---

## Implementation Notes

- Das Wirtschaft-Double aus Story 004 liefert `erloes_je_teu`, denn `WA-Double` aus Fracht deckt es nicht ab, und Epic `wirtschaft` hat noch keine Stories.
- **Offen:** Die Matrix nennt für Fracht → Engpass nur `lade_regeln`. Wie Fracht den `wert_ersatz` je Ladung erhält (zusätzliche Methode `wert_ersatz(herkunft, ziel)` der `EngpassApi`, oder ein Feld in `LadeRegeln`), ist nicht entschieden. Diese Story liefert die Berechnung als reine Funktion in Engpass; die Form des Zugangs klärt `technical-director` (siehe Bericht).

---

## Out of Scope

- Story 027: Wirkung von `wertvoll` beim Laden (AC-18)
- Epic `wirtschaft`: `erloes_je_teu` selbst

---

## Files

- `src/systeme/engpass/engpass.gd`
- `tests/unit/engpass/engpass_wert_ersatz_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/engpass/engpass_wert_ersatz_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/engpass/story-004-testgeruest-fixtures-und-doubles.md`, `production/epics/engpass/story-017-lade-regeln.md`
- Unlocks: `production/epics/engpass/story-027-integration-beim-laden-wahlen.md`
