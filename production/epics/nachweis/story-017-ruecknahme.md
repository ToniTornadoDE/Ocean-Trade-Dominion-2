# Story 017: Rücknahme erkennen und ihre Satzbausteine

> **Epic**: Nachweis
> **Status**: Ready
> **Layer**: Feature
> **Type**: Logic
> **Estimate**: M (etwa 1 Tag)
> **Manifest Version**: 2026-12-19
> **Last Updated**: 2026-12-20 (angelegt mit /create-stories, Review lean; am selben Tag nach ADR-0015 angepasst)

## Context

**GDD**: `design/gdd/nachweis.md` (Edge Cases „späterer Eingriff nimmt früheren zurück“, „zwei Eingriffe in dieselbe Richtung“; UI Requirements, Sonderbausteine Rücknahme; AC-39, AC-40)
**Requirement**: `TR-nachweis-012` (Satz in der Lesesicht)
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Setzt ein späterer Eingriff dasselbe Ziel und denselben Parameter auf den Wert vor dem früheren zurück, ist er eine Rücknahme. Beide behalten ihren Nachweis; die Sätze nutzen den Baustein „Rücknahme“: der erste „galt nur {Dauer}, dann zurückgenommen“, die Rücknahme „Ohne sie {Warum im Konjunktiv}“, der Rest „Die Rücknahme hob den ersten Eingriff auf.“ Zusammenfassen gibt es nicht. Die Kriterien gelten **vorläufig: UX-Spezifikation**.

**ADR Governing Implementation**: ADR-0007: Darstellung (Lesesichten als einziger Leseweg); ADR-0001: Simulationskern (Regel 18: jeder Eingriff mit eigenem Kontrollverlauf, kein Zusammenfassen)
**ADR Decision Summary**: Der Nachweis legt die Bausteine in seine Lesesicht; die Darstellung liest nur sie. Jeder Eingriff mit Platz behält seinen eigenen Kontrollverlauf.
**ADR Version**: 2026-12-11 (ADR-0007); 2026-12-13 (ADR-0001)

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Keine Engine-API nach dem Stichtag.

**Control Manifest Rules (Presentation / Global)**:
- Required: Die Darstellung liest Spielzustand nur über Lesesichten (ADR-0007).

---

## Acceptance Criteria

*Aus `design/gdd/nachweis.md` (AC-39, AC-40), auf diese Story zugeschnitten (vorläufig: UX-Spezifikation):*

- [ ] **AC-1 Rücknahme erkannt (GDD AC-39, Satzteil).** GIVEN E1 `takt_setzen(A, 24 h → 12 h)` und 1 800 s später E2 `takt_setzen(A, 12 h → 24 h)`, WHEN das Fenster fertig wird, THEN ist E2 als Rücknahme von E1 erkannt; der Satz von E1 nutzt „galt nur 30 min, dann zurückgenommen.“, der von E2 den Baustein „Rücknahme“ mit dem Konjunktiv nach dem Vorzeichen seines Erklärwerts, und der Rest den Satz „Die Rücknahme hob den ersten Eingriff auf.“
- [ ] **AC-2 Keine Rücknahme (GDD AC-40).** GIVEN E1 `takt_setzen(A, 24 h → 12 h)` und E2 `takt_setzen(A, 12 h → 8 h)` bzw. E2 auf Linie B, THEN nutzt kein Satz den Baustein „Rücknahme“, und der Rest trägt seine Stufe und darunter die Zeile „zusammen“ mit eigener Stufe.
- [ ] **AC-3 Kein Zusammenfassen.** In beiden Fällen von AC-1 und AC-2 behält jeder Eingriff mit Platz seinen eigenen Eintrag mit eigenem Ergebnis; die Erkennung ändert keine Zahl.

---

## Implementation Notes

- Die Erkennung braucht den alten Wert beider Eingriffe aus Story 007. Story 007 ist seit ADR-0015 (2026-12-20) nicht mehr blockiert; die Abhängigkeit läuft über 007 und dort über simulationskern/069 und 070.
- {Dauer} ist `t_2 − t_1` im Dauerformat (unter 1 h Minuten abgerundet).
- Die Zahlen von AC-39 (+10 000, −200 000, Rest +190 000, „zusammen“ 0) prüft Story 015.

---

## Out of Scope

- Story 015: Zahlen.
- Story 016: übrige Bausteine.

---

## Files

- `src/systeme/nachweis/nachweis_satz.gd`, `assets/data/darstellung/nachweis_texte.json`
- `tests/unit/nachweis/nachweis_ruecknahme_test.gd` (neu)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/nachweis/nachweis_ruecknahme_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/nachweis/story-016-satz-was-warum-und-zusaetze.md`, `production/epics/nachweis/story-007-alter-wert-und-erl-ti.md`
- Unlocks: `production/epics/nachweis/story-029-determinismus-und-architektur-scan.md`
