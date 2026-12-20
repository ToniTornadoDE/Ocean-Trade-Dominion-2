# Story 015: Fertigstellen eines Fensters: Ergebnisse, Rest-Karte und „zusammen“

> **Epic**: Nachweis
> **Status**: Ready
> **Layer**: Feature
> **Type**: Logic
> **Estimate**: M (etwa 1 Tag)
> **Manifest Version**: 2026-12-19
> **Last Updated**: 2026-12-20 (angelegt mit /create-stories, Review lean)

## Context

**GDD**: `design/gdd/nachweis.md` (Regeln 2, 7, 8, 11 und 12; Edge Cases „mehr als `eingriffe_nachweis_max`“, „Ergebnis genau 0“, Rücknahme (Zahlen); AC-35, AC-39 Zahlen, AC-41, AC-43)
**Requirement**: `TR-nachweis-005` (gemeinsame Freigabe); `TR-nachweis-011` (Werte beim Fertigstellen festgeschrieben)
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Sobald ein Fenster freigegeben ist (Story 009), rechnet der Nachweis einmal alle Ergebnisse: je Eingriff `ergebnis`, `basis`, `stufe_idx`, `sp`, `vergleich`, `abstand` und `ursache`, ab zwei Eingriffen mit Kontrollverlauf den Rest „Zusammenspiel/Markt“ mit eigener Stufe und Ursache gegen OhneAlle, und darunter die Zeile „zusammen“ (`wert_haupt − wert_ohne_alle`, eingestuft mit der Basis von OhneAlle). Danach stehen die Werte fest.

**ADR Governing Implementation**: ADR-0006: Prognose- und Nachweis-Pipeline (§3 Reihenfolge und Freigabe); ADR-0001: Simulationskern (Entscheidung 6, Ergebnis und Rest)
**ADR Decision Summary**: Ergebnisse eines Fensters werden erst freigegeben, wenn alle Aufträge fertig oder endgültig „nicht ermittelt“ sind; Ergebnis und Rest folgen der Kernformel.
**ADR Version**: 2026-12-11 (ADR-0006); 2026-12-13 (ADR-0001)

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Keine Engine-API nach dem Stichtag.

**Control Manifest Rules (Feature)**:
- Required: Ergebnisse eines Fensters werden gemeinsam freigegeben (ADR-0006 §3).
- Forbidden: Der Nachweis schätzt nie einen Wert.

---

## Acceptance Criteria

*Aus `design/gdd/nachweis.md` (AC-35, AC-39, AC-41, AC-43), auf diese Story zugeschnitten:*

- [ ] **AC-1 Rest-Karte (GDD AC-35).** GIVEN zwei Eingriffe mit Kontrollverlauf und Rest-Ebene 0, WHEN das Fenster fertig ist, THEN gibt es einen Rest-Eintrag mit Stufe 0, Betrag und der Zeile „zusammen“ hinter den Eingriffen. GIVEN genau ein Eingriff mit Kontrollverlauf, THEN gibt es weder Rest noch „zusammen“.
- [ ] **AC-2 Zahlen mit Rest und „zusammen“ (GDD AC-39, Zahlenteil).** GIVEN E1 und E2 mit BE im Fenster Haupt 1 000 000, Kontrolle_1 990 000, Kontrolle_2 1 200 000, OhneAlle 1 000 000, THEN ist `ergebnis` E1 = +10 000, E2 = −200 000, Rest = +190 000 und „zusammen“ = 0 mit Stufe 0; beide Eingriffe behalten ihren eigenen Eintrag.
- [ ] **AC-3 k = 1 an der Grenze (GDD AC-41).** GIVEN `eingriffe_nachweis_max` = 1 und zwei Maßnahmen, THEN gibt es keinen Rest, E2 lautet „nicht ermittelt (Grenze erreicht)“, und der Eintrag von E2 trägt die Angabe k = 1, damit der Satz sagen kann, dass seine Wirkung unbenannt bleibt.
- [ ] **AC-4 Ergebnis 0 und Festschreiben (GDD AC-43).** GIVEN `ergebnis` = 0, THEN ist die Stufe 0, `ursache` = 0. Nach dem Fertigstellen ändern spätere Aufrufe (zweites Fertigstellen, geänderte Schwellen, neue Messwerte) keinen der festgeschriebenen Werte `sp`, `stufe_idx`, `ergebnis`, `basis`, `vergleich` und `ursache`.

---

## Implementation Notes

- Rest und „zusammen“ lauten „nicht ermittelt“, wenn OhneAlle „nicht ermittelt“ ist; der Grund ist der des Auftrags ohne alle.
- Die Plätze und k ergeben sich aus den Einträgen (Story 006); `KontrollPlaner.rest` rechnet den Rest.
- Die Wirkung der Eingriffe ohne Platz steckt im Rest, sobald k ≥ 2 ist (Edge Case); bei k = 1 bleibt sie unbenannt.

---

- Übernommen aus Story 014 (2026-12-20): Die Ergebnisrechnung ruft `NachweisErklaerwert.gueltig_je_erklaerwert` und `beitraege_gueltig` auf, sodass ein ungültiges `teu` c_teu am Eintrag auf 0 setzt; ein Test belegt GDD AC-28 am Eintrag von E1. Außerdem prüfen, ob `erl_ti_gueltig` in die Gültigkeit eingeht.

## Out of Scope

- Stories 016 und 017: Sätze und Bausteine.
- Story 020: Ausgabe in der Lesesicht.

---

## Files

- `src/systeme/nachweis/nachweis_fenster.gd`
- `src/systeme/nachweis/nachweis_fertigstellen.gd` (neu)
- `tests/unit/nachweis/nachweis_fertigstellen_test.gd` (neu)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/nachweis/nachweis_fertigstellen_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/nachweis/story-009-halt-nicht-ermittelt-und-freigabe.md`, `production/epics/nachweis/story-012-prognose-ablage-beim-fertigstellen.md`, `production/epics/nachweis/story-013-formel-erklaerwert-rang.md`, `production/epics/nachweis/story-014-wert-gueltig.md`
- Unlocks: `production/epics/nachweis/story-016-satz-was-warum-und-zusaetze.md`, `production/epics/nachweis/story-020-lesesicht-des-nachweises.md`
