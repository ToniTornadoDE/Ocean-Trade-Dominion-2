# Story 007: Kaikapazität und Belegung lesen

> **Epic**: Engpass und Grundsätze
> **Status**: Ready
> **Layer**: Core
> **Type**: Logic
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: wird von /dev-story gesetzt

## Context

**GDD**: `design/gdd/engpass-und-grundsaetze.md` (Regeln 1 und 2; Edge Cases „keine Schiffe“, „neue Regeldaten ändern `start_kais`“; AC-9 Teil 1)
**Requirement**: `TR-engpass-001`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Die Story baut die Auflösung der Kaikapazität: Sie gehört dem Paar (Besitzer, Hafen), hat keine eigene `quelle` und ist `start_kais` des Hafens, solange der Zustand keine Abweichung hält. Dazu gehört die Regel, dass ein Paar ohne Schiffe keinen Eintrag im Zustand hat, und dass die Welt (Besitzer 0) keine Kais hat.

**ADR Governing Implementation**: ADR-0005: Fachsystem-Modulvertrag (§6 Ausnahme Kaikapazität, §2)
**ADR Decision Summary**: Stammobjekte tragen `quelle = besitzer · 2^23 + laufnummer`; die Kaikapazität ist die dokumentierte Ausnahme ohne eigene `quelle`.
**ADR Version**: 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Keine nach dem Wissensstand neuen APIs betroffen.

**Control Manifest Rules (this layer)**:
- Required: Weltdaten über die Weltdaten-API (`start_kais`), nie aus Literalen
- Forbidden: Zustandsobjekt in einer Lesesicht; Fließkomma
- Guardrail: Lesen ändert weder Zustand noch Zähler

---

## Acceptance Criteria

*Aus `design/gdd/engpass-und-grundsaetze.md`, auf diese Story zugeschnitten:*

- [ ] **AC-9 (Teil 1)** GIVEN `E0` und ein neuer Zustand, WHEN die Kaikapazität gelesen wird, THEN hat Besitzer 1 an Hafen 5 2 Kais, sonst 1, Besitzer 0 keine, und `engpass` hat keinen Eintrag für Paare ohne Schiffe.
- [ ] GIVEN eine gespeicherte Abweichung an (1, 3) von 3 Kais, WHEN `start_kais` an Hafen 3 durch neue Regeldaten auf 2 steigt, THEN bleibt die Abweichung gültig; ohne Abweichung gilt der neue Wert sofort.
- [ ] GIVEN `belegt` über der neuen Kaizahl, WHEN gelesen wird, THEN bleibt `belegt` unverändert, und neue Zuweisungen gibt es erst bei `belegt < kais`.

---

## Implementation Notes

- Methode `kais_von(besitzer, hafen) -> int`: Abweichung, sonst `start_kais` aus der Weltdaten-API, für Besitzer 0 gleich 0.
- Ein Eintrag entsteht erst bei der ersten Anfrage eines Schiffs oder einer Abweichung; ein Eintrag mit `belegt` 0, leerer Warteschlange und ohne Abweichung wird nicht gehalten, damit der Zustand bitgleich zum neuen Zustand bleibt.

---

## Out of Scope

- Story 012: `kais_setzen`
- Story 023: Zuweisung beim Laden nach gestiegenem `start_kais`

---

## Files

- `src/systeme/engpass/engpass.gd`
- `tests/unit/engpass/engpass_kaikapazitaet_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/engpass/engpass_kaikapazitaet_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/engpass/story-005-datenmodell-kai-paar-und-grundsaetze.md`, `production/epics/engpass/story-004-testgeruest-fixtures-und-doubles.md`
- Unlocks: `production/epics/engpass/story-008-kai-anfragen.md`, `production/epics/engpass/story-012-kais-setzen-wirkung.md`
