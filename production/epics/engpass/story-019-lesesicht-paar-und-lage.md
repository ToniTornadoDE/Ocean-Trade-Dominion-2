# Story 019: Lesesicht je (Besitzer, Hafen): Felder, Lage und Bremse

> **Epic**: Engpass und Grundsätze
> **Status**: Ready
> **Layer**: Core
> **Type**: Logic
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: wird von /dev-story gesetzt

## Context

**GDD**: `design/gdd/engpass-und-grundsaetze.md` (Regeln 13 und 15, States and Transitions; AC-25 Teil Felder, AC-26)
**Requirement**: `TR-engpass-008`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Ein Engpass ist kein gespeicherter Zustand, sondern wird gelesen. Diese Story baut die Lesesicht je (Besitzer, Hafen) mit `kais`, `belegt`, `stau_seit`, wartender Ladung von b (aus der Lesesicht von Fracht), der Auskunft, ob die Bremse greift, `kai_last_pm` und `kais_noetig`, dazu die Lage Frei, Voll, Stau, Kai-Engpass und den Bremszustand Offen oder Gebremst.

**ADR Governing Implementation**: ADR-0005: Fachsystem-Modulvertrag (§3 Lesesichten); ADR-0007 (§1 Lesesichten als einziger Leseweg der Darstellung)
**ADR Decision Summary**: Eine Lesesicht ist eine schreibgeschützte Unterklasse von `Lesesicht` mit `snapshot_id` und `gueltig_ab_s`, enthält nur Werte oder tiefe Kopien und ist eine reine Funktion des Snapshots.
**ADR Version**: 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Tiefe Kopien mit `duplicate(true)` bei Array und Dictionary; ein flaches `duplicate()` auf verschachtelten Werten ist verboten (4.5).

**Control Manifest Rules (this layer)**:
- Required: Lesesicht ohne Wirkung auf Zähler, Zufallsindex und Fehlerzähler; Schreibversuch in die Rückgabe ändert die Prüfsumme nicht
- Forbidden: Referenzen auf Zustandsobjekte in der Lesesicht; Zwischenspeichern einer Register-Lesesicht
- Guardrail: Lesen kostet nur Rechnung aus dem Zustand

---

## Acceptance Criteria

*Aus `design/gdd/engpass-und-grundsaetze.md`, auf diese Story zugeschnitten:*

- [ ] **AC-26** GIVEN 1 Kai, WHEN gelesen wird, THEN ist die Lage Frei bei `belegt` 0, Voll bei 1 ohne Wartende, Stau bei 21599 s, Kai-Engpass bei 21600 s; die Bremse ist Offen bei w 599 und Gebremst bei 600. `engpass` speichert keinen Engpass.
- [ ] **AC-25 (Teil Felder)** GIVEN Hafen 3, `jetzt` T + 32400, 1 Kai belegt, `stau_seit` T, w(3) 780, Linien Z (8 Anläufe, Halt 1920 s), WHEN gelesen wird, THEN enthält die Lesesicht `kais` 1, `belegt` 1, `stau_seit` T, w 780, Bremse ja, `kai_last_pm` 178, `kais_noetig` 1.
- [ ] GIVEN eine Lesesicht, WHEN ein Test in ihre Rückgabe schreibt, THEN bleibt die Prüfsumme gleich; Lesungen ändern P, E und die Protokolle nicht.

---

## Implementation Notes

- Klasse `EngpassPaarSicht` (Unterklasse von `Lesesicht`) in `engpass_lesesicht.gd`. `anlaeufe_tag` summiert `besuche_je_umlauf · rund_div(86400, takt_s)` über die Linien des Besitzers am Hafen aus der Liniennetz-Lesesicht; `halt_s` kommt aus Schiffe und Reisen (Bezugsklasse der Linie).
- Wartende Ladung von b kommt aus der Fracht-Lesesicht. Wie Engpass diese Lesesicht erhält (`LesesichtRegister` im Verlauf, `LesesichtPort` sonst), ist nach ADR-0005 §7 nicht für Engpass geregelt; **offener Punkt** im Bericht. Im Test liefert `FN-Double` sie.
- Die Formeln stammen aus Story 002.

---

## Out of Scope

- Story 020: Warteschlange in Reihenfolge, Markierung, Zahl wartender Schiffe je Linie
- Story 021: Engpassliste je Besitzer

---

## Files

- `src/systeme/engpass/engpass_lesesicht.gd`
- `tests/unit/engpass/engpass_lesesicht_paar_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/engpass/engpass_lesesicht_paar_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/engpass/story-002-formeln-schwere-last-liegezeit.md`, `production/epics/engpass/story-008-kai-anfragen.md`, `production/epics/engpass/story-004-testgeruest-fixtures-und-doubles.md`
- Unlocks: `production/epics/engpass/story-020-lesesicht-warteschlange-und-linien.md`, `production/epics/engpass/story-021-lesesicht-engpassliste.md`
