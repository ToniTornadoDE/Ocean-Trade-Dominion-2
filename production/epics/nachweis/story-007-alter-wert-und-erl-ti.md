# Story 007: Alter Wert und `erl_ti` im Eintrag

> **Epic**: Nachweis
> **Status**: Blocked — BLOCKED: `NachweisPort.kommando_angenommen(kommando, log_index, zeit, wirkung)` liefert weder den Wert vor der Wirkung noch ein `LesesichtRegister`; GDD Regel 6 verlangt im Eintrag den alten Wert und `erl_ti`. Für weitere Eingriffe eines Besuchs gibt es keinen Port-Aufruf vor der Wirkung. Entscheidung durch technical-director nötig (Nachtrag zu ADR-0001 Key Interfaces oder ADR-0006 §3 über `/architecture-decision`)
> **Layer**: Feature
> **Type**: Logic
> **Estimate**: S (bis 4 h, nach der Entscheidung)
> **Manifest Version**: 2026-12-19
> **Last Updated**: 2026-12-20 (angelegt mit /create-stories, Review lean)

## Context

**GDD**: `design/gdd/nachweis.md` (Regel 6; Formel `basis`, Variable `t_i, erl_ti`; Edge Case Rücknahme; AC-31, AC-73)
**Requirement**: `TR-nachweis-001` (Eintrag mit „alt/neu“ und `erl_ti`)
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Der Eintrag braucht den alten Wert des Ziels (für den Satz „von {alt} auf {neu}“ und die Erkennung der Rücknahme) und die kumulierten Erlöse des Spielers in der Sekunde der Annahme (`erl_ti`, für die Basis je Eingriff). Die Port-Schnittstelle liefert beides nicht: `Wirkung` trägt nur `betrag`, `Kommando.nutzdaten` nur den neuen Wert, und `kommando_angenommen` kommt nach der Wirkung ohne Register. Für den ersten Eingriff eines Besuchs lässt sich `erl_ti` aus dem Zwischenstand lesen (`zwischenstand_angelegt` liegt in derselben Sekunde vor der Wirkung), für spätere Eingriffe nicht.

**ADR Governing Implementation**: ADR-0006: Prognose- und Nachweis-Pipeline (§3 „Auftrag“: alter und neuer Wert je Auftrag); ADR-0001: Simulationskern (Key Interfaces `NachweisPort`, Entscheidung 3 Reihenfolge)
**ADR Decision Summary**: Je Auftrag werden alter und neuer Wert gespeichert. Der Kern ruft `kommando_angenommen` nach der Wirkung jedes angenommenen Spielerkommandos; nur vor dem ersten Eingriff eines Besuchs kommen `fensterende_erreicht` und `zwischenstand_angelegt` mit dem Register des Hauptverlaufs. Woher der Nachweis den alten Wert und `erl_ti` späterer Eingriffe nimmt, legt keine ADR fest.
**ADR Version**: 2026-12-11 (ADR-0006); 2026-12-13 (ADR-0001)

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

- Kandidaten für die Entscheidung (nicht festgelegt, nur zur Vorlage): (a) der Kern übergibt das Register des Hauptverlaufs auch an `kommando_angenommen`; (b) die Prüfung des Kommandos legt den alten Wert in `Kommando.nutzdaten` ab; (c) ein zusätzlicher Port-Aufruf vor der Wirkung. Jede Variante ändert ADR-0001 Key Interfaces oder den Kommandovertrag aus ADR-0005 §4.
- Die Formel `basis` (Story 010) nimmt `erl_ti` als Eingabe und hängt nicht von dieser Story ab; die Sätze (Stories 016, 017) und die Integration mit echtem Kern brauchen sie.

---

## Out of Scope

- Story 006: übriger Inhalt des Eintrags.
- Story 017: Erkennung der Rücknahme aus altem und neuem Wert.

---

## Files

- `src/systeme/nachweis/nachweis.gd`, `src/systeme/nachweis/nachweis_eintrag.gd`
- je nach Entscheidung `src/kern/ports/nachweis_port.gd` und `src/kern/zwischenstand_ablauf.gd`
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

- Depends on: `production/epics/nachweis/story-006-eintrag-und-kontrollauftraege.md`
- Unlocks: `production/epics/nachweis/story-016-satz-was-warum-und-zusaetze.md`, `production/epics/nachweis/story-017-ruecknahme.md`
