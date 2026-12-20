# Story 025: Integration: Messung mit echter Wirtschaft, Stichtag und KI-Reaktion

> **Epic**: Nachweis
> **Status**: Ready
> **Layer**: Feature
> **Type**: Integration
> **Estimate**: M (etwa 1 Tag)
> **Manifest Version**: 2026-12-19
> **Last Updated**: 2026-12-20 (angelegt mit /create-stories, Review lean)

## Context

**GDD**: `design/gdd/nachweis.md` (Regeln 3 bis 5; Edge Cases „Stichtag“, „KI-Reederei reagiert“; AC-50, AC-51, AC-58)
**Requirement**: `TR-nachweis-003` (Messwerte je Verlauf sekundengenau aus Haupt- und Kontrollverlauf)
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Mit echtem Kern und echter Wirtschaft muss `ergebnis_BE` genau der Hauptbuchdifferenz von Haupt- und Kontrollverlauf über dasselbe Fenster entsprechen, ein Stichtag darf keinen Sprung erzeugen, und eine KI-Reaktion im Kontrollverlauf steckt im Ergebnis. Die Wirtschaft liefert dafür `wert_kumuliert` (wirtschaft/030, deren AC-4 den Stichtag schon für die Lesesicht prüft); hier geht es um den Weg durch den Nachweis.

**ADR Governing Implementation**: ADR-0006: Prognose- und Nachweis-Pipeline (§3 Messen, Halt auf der Sekundengrenze); ADR-0001: Simulationskern (Entscheidung 3 und 4, Kontrollverlauf mit Welt-Seed und KI-Kommandos)
**ADR Decision Summary**: Haupt- und Kontrollverlauf werden mit derselben Funktion gemessen, an derselben übergebenen Sekunde; der Kontrollverlauf rechnet KI-Kommandos neu und zieht mit dem Welt-Seed. Ein Ereignisrand mitten in der Sekunde `t_ende` ist kein Messpunkt.
**ADR Version**: 2026-12-11 (ADR-0006); 2026-12-13 (ADR-0001)

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Headless mit echtem Kern und Fake-Scheibe; bitgleiche Ergebnisse Chrome/Safari prüft der Golden-Run des Kerns.

**Control Manifest Rules (Feature)**:
- Required: Messen mit einer einzigen Funktion `messwerte_lesen` für Haupt- und Kontrollverlauf mit übergebener Sekunde.
- Forbidden: Ein Kontrollrechner rechnet nie über seine `HaltMarke` hinaus.

---

## Acceptance Criteria

*Aus `design/gdd/nachweis.md` (AC-50, AC-51, AC-58), auf diese Story zugeschnitten:*

- [ ] **AC-1 Hauptbuchdifferenz (GDD AC-50).** GIVEN NW-1 mit echtem Kern und echter Wirtschaft und E1 `schiffszahl_setzen(A, 3)`, WHEN das Fenster nach 28 800 s endet und der Kontrollverlauf fertig ist, THEN ist `ergebnis_BE` gleich (Erlöse − Betrieb) aus dem Hauptbuch des Hauptverlaufs minus demselben aus dem Kontrollverlauf über dasselbe Fenster.
- [ ] **AC-2 Stichtag (GDD AC-51).** GIVEN ein Stichtag in Sekunde t_s, WHEN `betriebskosten` über den Nachweis bei t_s − 1, t_s vor und nach der Stichtagsbuchung und t_s + 1 gelesen wird, THEN sind die Werte in t_s gleich, und der Abstand zweier aufeinanderfolgender Sekunden ist bei einem K höchstens 10. Dieselbe Maßnahme 1 s vor und 1 s nach dem Stichtag liefert bei gleicher Fensterlänge und unveränderter Lage dasselbe `ergebnis_BE`.
- [ ] **AC-3 KI-Reaktion (GDD AC-58).** GIVEN E1 und eine KI-Reederei, die im Kontrollverlauf anders handelt (Kern AC-35), und kein Erklärwert erreicht `ursache_min_pm`, WHEN das Fenster fertig wird, THEN ist `ursache` = 0, und der Satz nennt nur das Was.

---

## Implementation Notes

- Testaufbau wie Story 024. Für AC-2 eignen sich die Testvektoren aus wirtschaft/030 (Stichtag 21 600: 199 991, 200 000, 200 000, 200 009).
- AC-3 hängt am Satz (Story 016); bis Story 007 entschieden ist, prüft der Test nur `ursache` = 0 und den Baustein ohne Warum.

---

## Out of Scope

- Story 026: Verdrängung; Story 027: Nachholen.

---

## Files

- `tests/integration/nachweis/nachweis_messung_echt_test.gd` (neu)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/nachweis/nachweis_messung_echt_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/nachweis/story-009-halt-nicht-ermittelt-und-freigabe.md`, `production/epics/nachweis/story-013-formel-erklaerwert-rang.md`, `production/epics/nachweis/story-016-satz-was-warum-und-zusaetze.md`, `production/epics/wirtschaft/story-030-lesesicht-wert-kumuliert-und-testvektor-anteiliger-betrieb.md`
- Unlocks: None
