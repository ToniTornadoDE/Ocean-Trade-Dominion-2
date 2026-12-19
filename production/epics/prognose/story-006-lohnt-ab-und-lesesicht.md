# Story 006: lohnt_ab und Lesesicht je Kandidat

> **Epic**: Prognose
> **Status**: Complete
> **Layer**: Feature
> **Type**: Logic
> **Estimate**: S
> **Manifest Version**: 2026-12-16
> **Last Updated**: 2026-12-19 (angelegt mit /create-stories, Review lean)

## Context

**GDD**: `design/gdd/prognose.md` (Regeln 8 und 9; Formel `lohnt_ab`; AC-24, AC-25, AC-26)
**Requirement**: `TR-prognose-013`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

„Lohnt ab“ ist der früheste Messpunkt, ab dem die Richtung an diesem und allen späteren erreichten Messpunkten Plus ist; vor dem Horizont ist die Angabe vorläufig. Die Lesesicht der Prognose im Snapshot liefert je Kandidat Stufe des spätesten erreichten Messpunkts, „lohnt ab“, den Zustand des Laufs und die Anforderungsnummer, nie Zahl, Betrag oder Prozent.

**ADR Governing Implementation**: ADR-0005: Fachsystem-Modulvertrag (§3 und §7, Lesesicht der Prognose); ADR-0006: Prognose- und Nachweis-Pipeline (§2, Rückmeldung an die Oberfläche)
**ADR Decision Summary**: Rückmeldung an die Oberfläche nur über die Lesesicht der Prognose im Snapshot: je Kandidat Stufe, „lohnt ab“, Laufzustand und Anforderungsnummer. Berechnete Lesesichten sind reine Funktionen ohne Wirkung.
**ADR Version**: 2026-12-11 (ADR-0005); 2026-12-11 (ADR-0006)

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Lesesicht nach dem Vertrag aus ADR-0005 (`Lesesicht`, `LesesichtPort`).

**Control Manifest Rules (Feature)**:
- Required: Rückmeldung an die Oberfläche nur über die Lesesicht der Prognose im Snapshot (Stufe, „lohnt ab“, Laufzustand, Anforderungsnummer).

---

## Acceptance Criteria

- [ ] **AC-1 lohnt_ab (GDD AC-24).** Für die Folgen −3,−2,+2,+3,+3 / +1,+1,+1,+1,+1 / +1,−1,+1,+1,+1 / +3,+3,+3,+3,0 / −1,−1,−1,−1,−1 bei r = 5 gilt lohnt_ab = 43 200 / 3 600 / 43 200 / entfällt / entfällt, jeweils nicht vorläufig.
- [ ] **AC-2 Vorläufig (GDD AC-25).** Bei r = 0 entfällt die Angabe. Bei r = 3 mit −3, −2, +2 gilt 43 200 mit der Kennzeichnung „vorläufig“.
- [ ] **AC-3 Lesesicht (GDD AC-26).** Bei einem Lauf mit r = 2 und den Stufen −3, −2 liefert die Lesesicht die Stufe −2, keinen Wert für „lohnt ab“, den Zustand Reift, die Anforderungsnummer des Laufs und weder Betrag noch Zahl noch Prozent.

---

## Implementation Notes

- `j* = max{ j ∈ 1..r : stufe_idx_j ≤ 0 }` (0 ohne solches j); `lohnt_ab = messpunkte_s[j* + 1]`, wenn j* < r, sonst entfällt die Angabe.
- Die Lesesicht liefert den Index des Messpunkts oder den Sprachschlüssel, nicht den Text; die Wortformen baut die Entscheidungs-Oberfläche (GDD AC-43).
- Die Lesesicht kann in dieser Story mit einem gesetzten Laufergebnis geprüft werden; der Lauf-Rechner kommt in Story 009.

---

## Out of Scope

- Wortformen, Screenreader und Screenshots (GDD AC-42, AC-43): Presentation-Epic der Entscheidungs-Oberfläche
- Story 017: stehende Strichelung für die Karte

---

## Files

- `src/systeme/prognose/formeln/lohnt_ab.gd` (neu)
- `src/systeme/prognose/prognose_lesesicht.gd` (neu)
- `tests/unit/prognose/prognose_lohnt_ab_lesesicht_test.gd` (neu)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/prognose/prognose_lohnt_ab_lesesicht_test.gd` — must exist and pass

**Status**: [x] Erstellt, grün (`tests/unit/prognose/prognose_lohnt_ab_lesesicht_test.gd`). `PrognoseLohntAb.rechnen(stufen, messpunkte_s)` und `PrognoseLesesicht.aus_lauf(...)` bzw. `leer(...)`. Die Verdrahtung über das LesesichtRegister (Hook `lesesicht(register)`, Test über `LesesichtRegisterLesend`) ist AC-4 von Story 009.

---

## Dependencies

- Depends on: `production/epics/prognose/story-001-modulhuelle-port-fork-leser.md`, `production/epics/prognose/story-005-formel-stufe.md`
- Unlocks: `production/epics/prognose/story-009-lauf-rechner-reihum.md`, `production/epics/prognose/story-015-ablage-inhalt-ueberlauf.md`

Abschluss (Koordinator, 2026-12-19): Unabhängiges Review CHANGES REQUESTED (Verdrahtung der Lesesicht nirgends beauftragt). Behoben: Story 009 trägt jetzt AC-4 für die Verdrahtung über das LesesichtRegister. ADVISORY-Punkte umgesetzt: `leer()` mit Kandidaten für Wartet, Zustand per assert, `gueltig_ab_s` als Parameter, Felder nur über Getter und Kopien (Rot-Probe gesehen), Prüfung zu kurzer Schlüssellisten, Testnamen. Dabei gefunden: `aus_lauf` ohne Kandidaten lieferte `fertig`, jetzt `ruht`. Nachlauf Koordinator: `prognose_lohnt_ab_lesesicht_test` 16 grün; in `tests/unit/prognose` ist nur der neue, noch rote Test von Story 008 (in Arbeit) nicht grün. Status Complete.
