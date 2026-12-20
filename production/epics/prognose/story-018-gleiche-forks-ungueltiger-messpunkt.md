# Story 018: Gleiche Forks und ungültiger Messpunkt

> **Epic**: Prognose
> **Status**: Complete
> **Layer**: Feature
> **Type**: Logic
> **Estimate**: S
> **Manifest Version**: 2026-12-16
> **Last Updated**: 2026-12-20 (umgesetzt, In Review)

## Context

**GDD**: `design/gdd/prognose.md` (Edge Cases „Kandidat und Basis gleich“, „Wert an einem Messpunkt ungültig“; AC-40, AC-41)
**Requirement**: `TR-prognose-004`, `TR-prognose-010`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Sind Kandidat und Basis an allen Messpunkten gleich, ist die Stufe überall 0, „lohnt ab“ entfällt, und es gibt keinen Strich. Ist ein Wert an einem Messpunkt ungültig (gesättigte Summe, `wert_gueltig`), misst der Lauf dort nicht weiter: dieser und alle späteren Messpunkte gelten als nicht erreicht, die Ablage setzt „ungültig“ und „unvollständig“.

**ADR Governing Implementation**: ADR-0006: Prognose- und Nachweis-Pipeline (§3, gesättigte Summanden setzen `gueltig` auf falsch; §2 Ablage)
**ADR Decision Summary**: Gesättigte Summanden machen einen Messwert ungültig; der Rechner schätzt nie einen Wert.
**ADR Version**: 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: keine Engine-API über GDScript hinaus.

**Control Manifest Rules (Feature)**:
- Required: Gesättigte Summanden setzen `gueltig` auf falsch.

---

## Acceptance Criteria

- [x] **AC-1 Gleiche Forks (GDD AC-40).** Ist `be` eines Kandidaten an allen Messpunkten gleich der Basis, gilt nach dem fertigen Lauf `stufe_idx` 0 an allen Punkten, `lohnt_ab` entfällt, und es wird kein Strich gemeldet.
- [x] **AC-2 Ungültiger Messpunkt (GDD AC-41).** Meldet der `WA-Double` bei einem Abschluss `wert_gueltig` = falsch ab Messpunkt 12 h, misst der Abschluss dort nicht weiter, und r = 2. Die Stufe kommt von 4 h, `lohnt_ab` wird aus den ersten 2 Messpunkten gerechnet, und der Ablage-Eintrag trägt die Flags „ungültig“ und „unvollständig“.

---

## Implementation Notes

- Kumulierte Summen fallen nie; ab dem ersten ungültigen Messpunkt sind alle späteren ungültig. r zählt nur die gültigen.

---

## Out of Scope

- Story 020: Sättigung in der echten Wirtschaft-Lesesicht

---

## Files

- `src/systeme/prognose/formeln/messung.gd` (`messpunkt_gueltig`), `src/systeme/prognose/prognose_lauf_rechner.gd`, `src/systeme/prognose/prognose_abschluss.gd`, `src/systeme/prognose/prognose.gd` (`Lauf.ungueltig`); `prognose_ablage.gd` unverändert (`ungueltig_setzen` bestand)
- `tests/unit/prognose/prognose_sonderfaelle_test.gd` (neu), `tests/integration/prognose/prognose_sonderfaelle_lauf_test.gd` (neu)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/prognose/prognose_sonderfaelle_test.gd` — must exist and pass

**Status**: [x] Created, grün. Zusätzlich Integrationstest mit echtem Kern.

## Completion Notes

- Die Dateinamen `prognose_lauf.gd` und `prognose_ablage.gd` der Story gibt es nicht bzw. brauchen keine Änderung; der Lauf-Rechner heißt `prognose_lauf_rechner.gd`, der Abschluss `prognose_abschluss.gd`.
- Ungültig bei Basis oder irgendeinem Kandidaten stoppt den ganzen Lauf (`erreicht` ist für alle Kandidaten gemeinsam). Ablage-Format unverändert (Flag-Bit bestand).
- - AC-2: Der Integrationstest lässt Lauf und Abschluss mit einem Raten-Double laufen. Die Stufe -2 und die Deltas kommen aus dem Produktionscode (r = 2); `lohnt_ab` entfällt hier, weil beide gültigen Stufen ≤ 0 sind (j* = r). „Gleiche Forks“ heißt im Test gleiches `be` über die Raten, nicht gleiches Kommando; eine Positivkontrolle (Wirkung ergibt Delta, Stufe und Strich) steht daneben.
- Frage an das Design (Folgearbeit): `ungueltig` gilt für alle Kandidaten eines Laufs (gemeinsames `erreicht`), und der Lauf bleibt danach in „reift“ bzw. „vorläufig“ stehen. Soll ein ungültiger Kandidat die anderen ausbremsen, und wie zeigt die Oberfläche den Lauf, der nie den Horizont erreicht?
- Folgearbeit für Story 020: `PrognoseWertQuelle.wert_gueltig` unterscheidet nicht zwischen „gesättigt“ und „Sekunde nicht lesbar“ (`PrognoseWirtschaftQuelle` meldet beides falsch). Ein Timing-Fall endet daher heute still als „ungültig“. Dafür braucht es eine Unterscheidung in der Quelle und eine Meldung mit eigener Art über den Fehler-Port; die Prognose hat laut Code-Kommentar (ADR-0008) heute keinen. Nicht umgesetzt.
- Formal-Review und story-done nicht gelaufen; Koordinator.

---

## Dependencies

- Depends on: `production/epics/prognose/story-017-stehende-strichelung.md`
- Unlocks: None
- Abschluss (Koordinator, 2026-12-20): Unabhängiges Review CHANGES REQUESTED (AC-2-Unit-Test tautologisch, AC-1 ohne Strich-Prüfung, fehlende Positivkontrolle, AC-2 nur Größen); behoben mit Raten-Double über den echten Kern. Prognose-Suiten (unit, integration) im Lauf des Koordinators ohne Fehler. Offene Designfragen und Folgearbeit in den Completion Notes: ungueltig gilt für alle Kandidaten, Lauf bleibt danach in reift bzw. vorläufig; nicht lesbar vs. gesättigt (Story 020).
