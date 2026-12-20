# Story 007: Alter Wert und `erl_ti` im Eintrag

> **Epic**: Nachweis
> **Status**: Ready
> **Layer**: Feature
> **Type**: Logic
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-19
> **Last Updated**: 2026-12-20 (angelegt mit /create-stories, Review lean; am selben Tag nach ADR-0015 angepasst)

## Context

**GDD**: `design/gdd/nachweis.md` (Regel 6; Formel `basis`, Variable `t_i, erl_ti`; Edge Case Rücknahme; AC-31, AC-73)
**Requirement**: `TR-nachweis-001` (Eintrag mit „alt/neu“ und `erl_ti`)
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Der Eintrag braucht den alten Wert des Ziels (für den Satz „von {alt} auf {neu}“ und die Erkennung der Rücknahme) und die kumulierten Erlöse des Spielers in der Sekunde der Annahme (`erl_ti`, für die Basis je Eingriff). Bis 2026-12-20 lieferte die Port-Schnittstelle beides nicht. ADR-0015 (Lücke 1, Option 1a) legt den Weg fest: Das besitzende Fachsystem trägt den alten Wert in `Wirkung.alter_wert` ein (simulationskern/070), und `kommando_angenommen` erhält das `LesesichtRegister` des Hauptverlaufs als `sichten` (simulationskern/069); der Nachweis liest `erl_ti` daraus nach der Wirkung. Das ist zulässig, weil kein Eingriff in seiner eigenen Wirkung Erlös bucht (Invariante mit Testbau-Test in simulationskern/070).

**ADR Governing Implementation**: ADR-0015: Schnittstellen des Nachweises (Lücke 1 = 1a); ADR-0006: Prognose- und Nachweis-Pipeline (§3 „Auftrag“: alter und neuer Wert je Auftrag); ADR-0001: Simulationskern (Key Interfaces `NachweisPort`, Entscheidung 3 Reihenfolge)
**ADR Decision Summary**: Je Auftrag werden alter und neuer Wert gespeichert. Der Kern ruft `kommando_angenommen` nach der Wirkung jedes angenommenen Spielerkommandos; nur vor dem ersten Eingriff eines Besuchs kommen `fensterende_erreicht` und `zwischenstand_angelegt` mit dem Register des Hauptverlaufs. Seit ADR-0015 kommt der alte Wert aus `Wirkung.alter_wert` und `erl_ti` aus dem Register `sichten` an `kommando_angenommen`, für jeden Eingriff eines Besuchs.
**ADR Version**: 2026-12-20 (ADR-0015); 2026-12-11 (ADR-0006); 2026-12-20 (ADR-0001, Nachtrag nach ADR-0015)

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Keine Engine-API nach dem Stichtag.

**Control Manifest Rules (Feature)**:
- Required: Je Auftrag alter und neuer Wert (ADR-0006 §3).
- Forbidden: Der Nachweis schätzt nie einen Wert; eine Lesesicht aus dem Register darf nicht zwischengespeichert werden (ADR-0005 §3).

---

## Acceptance Criteria

*Aus `design/gdd/nachweis.md` (AC-31, AC-73), auf diese Story zugeschnitten:*

- [ ] **AC-1 Alter Wert (GDD AC-31).** GIVEN ein angenommenes `takt_setzen(A, 24 h → 12 h)`, WHEN der Eintrag angelegt wird, THEN enthält er den alten Wert 24 h, und der zurückgegebene `KontrollAuftrag` trägt ihn in `alter_wert`. Dasselbe gilt für `schiffszahl_setzen` und `grundsatz_setzen`.
- [ ] **AC-2 `erl_ti` des ersten Eingriffs.** GIVEN E1 ist der erste Eingriff eines Besuchs in Sekunde `t_z`, WHEN der Eintrag angelegt wird, THEN ist `erl_ti` gleich `erloes` aus den Messwerten am Zwischenstand.
- [ ] **AC-3 `erl_ti` eines späteren Eingriffs (GDD AC-73).** GIVEN ein Fenster ab `t_z` = 0 und E2 bei `t_2` = 7 200 mit Erlösen seit `t_z` von 400 000, WHEN der Eintrag von E2 angelegt wird, THEN ist `erl_t2` − Erlöse bei `t_z` = 400 000, gelesen in der Sekunde 7 200 vor oder unabhängig von der Wirkung von E2.

---

## Implementation Notes

- Entschieden mit ADR-0015, Option 1a: Der alte Wert kommt aus `Wirkung.alter_wert`, gesetzt vom besitzenden Fachsystem vor der Wirkung (simulationskern/070); `erl_ti` liest der Nachweis aus dem Register `sichten`, das `kommando_angenommen` seit simulationskern/069 erhält. Die Lesesicht aus dem Register wird nie über den Aufruf hinaus gehalten (ADR-0005 §3).
- Rückfall nur für `erl_ti`: Schlägt der Testbau-Test „kein Eingriff bucht Erlös“ in simulationskern/070 für eine Eingriffsart fehl, gilt für `erl_ti` Option 1c (Aufruf vor der Wirkung); der alte Wert bleibt bei 1a.
- Die Formel `basis` (Story 010) nimmt `erl_ti` als Eingabe und hängt nicht von dieser Story ab; die Sätze (Stories 016, 017) und die Integration mit echtem Kern brauchen sie.

---

## Out of Scope

- Story 006: übriger Inhalt des Eintrags.
- Story 017: Erkennung der Rücknahme aus altem und neuem Wert.

---

## Files

- `src/systeme/nachweis/nachweis.gd`, `src/systeme/nachweis/nachweis_eintrag.gd`
- `tests/unit/nachweis/nachweis_eintrag_alt_und_erloes_test.gd` (neu)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/nachweis/nachweis_eintrag_alt_und_erloes_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/nachweis/story-006-eintrag-und-kontrollauftraege.md`, `production/epics/simulationskern/story-069-port-erweiterung-nachweis.md`, `production/epics/simulationskern/story-070-alter-wert-in-den-fachsystemen.md`
- Unlocks: `production/epics/nachweis/story-016-satz-was-warum-und-zusaetze.md`, `production/epics/nachweis/story-017-ruecknahme.md`
