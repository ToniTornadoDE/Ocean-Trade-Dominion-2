# Story 012: Natürlicher Stopp des Besuchs

> **Epic**: Brennpunkte und Maßnahmen
> **Status**: Complete
> **Layer**: Feature
> **Type**: Logic
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-15

## Context

**GDD**: `design/gdd/brennpunkte-und-massnahmen.md` (Regel 11 letzter Satz; Edge Cases „keine eigene Linie“, „kein Katalog-Eintrag gültig“; AC-21)
**Requirement**: `TR-brennpunkte-004`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Die Lesesicht meldet, ob der natürliche Stopp des Besuchs erreicht ist. Das gilt, wenn alle gemeldeten Brennpunkte bearbeitet oder ohne gültige Maßnahme sind (ein Brennpunkt mit nur gesperrten Einträgen zählt dazu) oder wenn es keine gibt. Brennpunkte unter „weitere“ zählen nicht.

**ADR Governing Implementation**: ADR-0005: Fachsystem-Modulvertrag (§3, §7)
**ADR Decision Summary**: Reine Funktion aus Liste, Katalogstatus und Log-Lesesicht; nichts gespeichert.
**ADR Version**: 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Keine nach dem Wissensstand neuen APIs betroffen.

**Control Manifest Rules (this layer)**:
- Hinweis: Die Feature-Regeln des Manifests nennen Brennpunkte nicht; es gelten die Core-Regeln zu Lesesichten.
- Required: reine Funktion
- Forbidden: gespeicherter Stopp-Zustand

---

## Acceptance Criteria

*Aus `design/gdd/brennpunkte-und-massnahmen.md`, auf diese Story zugeschnitten:*

- [ ] **AC-21** GIVEN jeder Fall einzeln, THEN gilt: Ohne eigene Linie gibt es 0 Brennpunkte, und der Stopp ist sofort erreicht. Gibt es nur Brennpunkte mit „keine gültige Maßnahme“, ist der Stopp ebenfalls erreicht. Gibt es einen gemeldeten Brennpunkt mit gültiger Maßnahme, ist der Stopp nicht erreicht.
- [ ] **AC-19 (Teil Stopp)** GIVEN die Lage aus AC-19 nach `grundsatz_setzen(bei_stau, kurz_laden)` und `takt_setzen(B, 2)`, WHEN gelesen wird, THEN ist der Stopp erreicht.
- [ ] GIVEN ein gemeldeter Brennpunkt mit nur gesperrten Einträgen und sonst nur bearbeitete, WHEN gelesen wird, THEN ist der Stopp erreicht (AC-17 letzter Satz).

---

## Implementation Notes

- Ein Feld `stopp_erreicht: bool` der Lesesicht; die Anzeige (`bm_alles_bearbeitet`) liegt bei der Entscheidungs-Oberfläche.

---

## Out of Scope

- Darstellung des Stopps: Presentation-Epic Entscheidungs-Oberfläche

---

## Files

- `src/systeme/brennpunkte/brennpunkte_lesesicht.gd`
- `tests/unit/brennpunkte/brennpunkte_natuerlicher_stopp_test.gd`

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/brennpunkte/brennpunkte_natuerlicher_stopp_test.gd` — must exist and pass

**Status**: [x] `tests/unit/brennpunkte/brennpunkte_natuerlicher_stopp_test.gd`, 9 Testfälle, grün; Gesamtsuite Exit 0 (2026-12-15)

---

## Dependencies

- Depends on: `production/epics/brennpunkte/story-011-bearbeitet-aus-dem-besuchslog.md`
- Unlocks: `production/epics/brennpunkte/story-018-integration-determinismus.md`

## Completion Notes
**Completed**: 2026-12-15
**Criteria**: 3/3 passing (AC-21, AC-19 Teil Stopp, AC-17 letzter Satz)
**Deviations**: None. ADVISORY: Das „Feld“ `stopp_erreicht` ist eine statische reine Funktion `BrennpunkteLesesicht.stopp_erreicht(liste, sichten, regeln, kern, kommandos) -> bool`, kein Feld an einem Objekt; die Lesesicht besteht nur aus statischen Funktionen und hält nichts.
**Test Evidence**: `tests/unit/brennpunkte/brennpunkte_natuerlicher_stopp_test.gd` (9 Testfälle, grün; Gesamtsuite Exit 0)
**Reviewed by**: self, no independent review (Review-Modus lean; Engine-Prüfung ohne frischen Helfer, da kein Agent-Start möglich)
**Run result**: N/A — Logic-Story ohne sichtbare Fläche; Darstellung gehört der Entscheidungs-Oberfläche.

## Calls beyond the design
- Signatur und Ort: statische Funktion in `brennpunkte_lesesicht.gd` statt Feld; liest das Log selbst über `BrennpunkteBearbeitet.lesen(kern)` (`src/systeme/brennpunkte/brennpunkte_lesesicht.gd`) · kept 2026-12-15
- Nur `liste.eintraege` (gemeldete) zählen, „weitere“ nicht; bearbeitete Brennpunkte werden nicht geprüft (keine `kommando_pruefen`-Aufrufe für sie) · kept 2026-12-15
