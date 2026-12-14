# Story 019: Lesesicht je (Besitzer, Hafen): Felder, Lage und Bremse

> **Epic**: Engpass und Grundsätze
> **Status**: Complete
> **Layer**: Core
> **Type**: Logic
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-14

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

- [x] **AC-26** GIVEN 1 Kai, WHEN gelesen wird, THEN ist die Lage Frei bei `belegt` 0, Voll bei 1 ohne Wartende, Stau bei 21599 s, Kai-Engpass bei 21600 s; die Bremse ist Offen bei w 599 und Gebremst bei 600. `engpass` speichert keinen Engpass.
- [x] **AC-25 (Teil Felder)** GIVEN Hafen 3, `jetzt` T + 32400, 1 Kai belegt, `stau_seit` T, w(3) 780, Linien Z (8 Anläufe, Halt 1920 s), WHEN gelesen wird, THEN enthält die Lesesicht `kais` 1, `belegt` 1, `stau_seit` T, w 780, Bremse ja, `kai_last_pm` 178, `kais_noetig` 1.
- [x] GIVEN eine Lesesicht, WHEN ein Test in ihre Rückgabe schreibt, THEN bleibt die Prüfsumme gleich; Lesungen ändern P, E und die Protokolle nicht.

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
- `src/systeme/engpass/engpass.gd` (nur `sicht_quelle_setzen` und `paar_sicht`)
- `tests/unit/engpass/engpass_lesesicht_paar_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/engpass/engpass_lesesicht_paar_test.gd` — must exist and pass

**Status**: [x] `tests/unit/engpass/engpass_lesesicht_paar_test.gd` (9 Fälle, grün)

---

## Dependencies

- Depends on: `production/epics/engpass/story-002-formeln-schwere-last-liegezeit.md`, `production/epics/engpass/story-008-kai-anfragen.md`, `production/epics/engpass/story-004-testgeruest-fixtures-und-doubles.md`
- Unlocks: `production/epics/engpass/story-020-lesesicht-warteschlange-und-linien.md`, `production/epics/engpass/story-021-lesesicht-engpassliste.md`

## Completion Notes
**Completed**: 2026-12-14
**Criteria**: 3/3 passing (AC-26, AC-25 Teil Felder, Schreibschutz/Prüfsumme)
**Deviations**: ADVISORY: `engpass.gd` trägt zusätzlich `sicht_quelle_setzen` und `paar_sicht` (Einstieg der Lesesicht; in `## Files` ergänzt). Die Folge S1, S2, Gründe und Schwere aus AC-25 sind Stories 020 und 021.
**Test Evidence**: `tests/unit/engpass/engpass_lesesicht_paar_test.gd`
**Reviewed by**: self, `/code-review` als Phasen ohne Engine-Helfer (Agent-Tool nicht verfügbar); kein unabhängiges Review
**Gesamtsuite**: 2571 Fälle, 1 Fehlschlag in `tests/unit/fracht/fracht_besitz_rueckfall_test.gd::test_ac37_aufloesen_der_einzigen_linie` (fremde Bahn F, nicht geändert); Engpass-Tests 131/131 grün.
**Offener Punkt**: Wie Engpass die Lesesichten von Fracht und Liniennetz erhält (ADR-0005 §7 regelt es nicht für Engpass). Bis dahin liefert `EngpassPaarSicht.Quelle` (Setter `Engpass.sicht_quelle_setzen`) die Werte; ohne Quelle sind sie 0.

## Calls beyond the design
- `LinienAnlauf` (besuche_je_umlauf, takt_s, halt_s) als Quelle je Linie; `anlaeufe_tag` summiert je Linie `besuche · rund_div(86400, takt_s)` · kept 2026-12-14
- Verschiedene `halt_s` je Linie: Last aus der Summe der Anlaufzeiten (`kai_last_pm`/`kais_noetig` mit Anläufen 1 und Summe als Halt), kein gerundeter Mittelwert; `anlaeufe_tag` bleibt die Summe der Anläufe · kept 2026-12-14
- Hafen ohne Kais: `kai_last_pm` 0, Lage Voll; eigener Fehlerzähler im Bau, damit Lesen E nicht ändert · kept 2026-12-14
- Lagenamen `Lage {FREI, VOLL, STAU, KAI_ENGPASS}`, `Bremse {OFFEN, GEBREMST}` · kept 2026-12-14
