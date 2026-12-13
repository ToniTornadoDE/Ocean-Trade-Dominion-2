# Story 022: Lesesicht je Linie

> **Epic**: Liniennetz und Takt
> **Status**: Ready
> **Layer**: Core
> **Type**: Logic
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: wird von /dev-story gesetzt

## Context

**GDD**: `design/gdd/liniennetz-und-takt.md` (Vertrag: Lesesicht für die UI; AC-64)
**Requirement**: `TR-liniennetz-008`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Karte, Brennpunkte, Fracht, Engpass und die Oberfläche lesen das Liniennetz nur über eine Lesesicht. Diese Story baut `LiniennetzLesesicht` mit allen Feldern je Linie und stellt sie im `LesesichtRegister` bereit. Sie setzt die Ergebnisse der Stories 013, 019 bis 021 zu einer unveränderlichen Sicht zusammen.

**ADR Governing Implementation**: ADR-0005: Fachsystem-Modulvertrag (§3, §7)
**ADR Decision Summary**: Eine Lesesicht ist eine Unterklasse von `Lesesicht` mit schreibgeschützter Schnittstelle, trägt `snapshot_id` und `gueltig_ab_s` und enthält nur Werte oder tiefe Kopien; ein Schreibversuch in eine Rückgabe ändert die Prüfsumme nicht.
**ADR Version**: 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Tiefe Kopie: `duplicate(true)` bei `Array` und `Dictionary`, `duplicate_deep()` bei verschachtelten `Resource`-Bäumen; ein flaches `duplicate()` auf verschachtelten Werten ist verboten. Ob Packed-Arrays als Rückgabe Referenz oder Kopie liefern, ist am Build 4.7.2 zu prüfen (ADR-0005, Verification Required 3).

**Control Manifest Rules (this layer)**:
- Required: Lesesicht aus dem Register trägt `snapshot_id` −1 und gilt nur bis zum Ende des Aufrufs
- Forbidden: Zwischenspeichern einer Register-Lesesicht; Referenzen auf Zustandsobjekte in der Sicht
- Guardrail: Berechnete Sichten haben keine Wirkung auf Zähler, Zufallsindex oder Fehlerzähler

---

## Acceptance Criteria

*Aus `design/gdd/liniennetz-und-takt.md`, auf diese Story zugeschnitten:*

- [ ] **AC-64** GIVEN eine Linie, WHEN die Lesesicht gelesen wird, THEN enthält sie je Linie `quelle`, `besitzer`, `haefen`, `status`, `takt_h`, `abfahrten_je_tag`, `ist_abstand_h` je Richtung, `lage`, `lage_grund`, `frei_ab` je Richtung, `schiffe_bedarf`, `schiffe_bedarf_je_stufe` und je Hafen die anlaufenden Linien; die Prüfsumme bleibt unverändert; bei Stufe 3 und dem Fenster aus AC-21 sind `takt_h` 6, `abfahrten_je_tag` 4 und `ist_abstand_h` 7.
- [ ] `frei_ab = max(t_jetzt, letzte_abfahrt + takt_s)`, bei `letzte_abfahrt = KEINE` gleich `t_jetzt`; `_h`-Felder sind `rund_div(s, 3600)`, `KEINE` bleibt `KEINE`.
- [ ] Eine aufgelöste Linie liefert `lage` und `lage_grund` als `KEINE`.
- [ ] GIVEN eine Rückgabe, WHEN der Leser ihre Listen verändert, THEN bleibt die Prüfsumme des Systems gleich.

---

## Implementation Notes

*Aus ADR-0005 §3:*

- Die Sicht liest nur Zustand und die Lesesicht von Schiffe und Reisen (`schiffe_zugeteilt`) über das Register; sie ruft nichts mit Wirkung.
- Je Hafen die anlaufenden Linien als sortierte Liste der `quelle`; Besitzer-Einschränkung der Leser gilt nach der Tabelle „Lesewege“ in ADR-0005 §7.
- Die Zahl wartender Schiffe je Linie (Engpass-Eingabe laut Matrix, Liniennetz → Engpass) kommt von Schiffe und Reisen, nicht aus diesem System; dieses Epic liefert dafür nichts außer der Linienkennung.
- Der Cache je `snapshot_id` ist erlaubt, der Cache der Register-Sicht nicht.

---

## Out of Scope

- Darstellung (Karte, Panel, Ringe, Stundenmarken): Presentation-Epics
- Story 021: Rechnung `schiffe_bedarf`
- Story 019 und 020: Rechnung `lage`

---

## Files

- `src/systeme/liniennetz/lesesicht/liniennetz_lesesicht.gd`
- `tests/unit/liniennetz/liniennetz_lesesicht_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/liniennetz/liniennetz_lesesicht_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/liniennetz/story-013-abfahrt-erfolgt-und-abstaende.md`, `production/epics/liniennetz/story-020-lage-stillstand-und-grund.md`, `production/epics/liniennetz/story-021-schiffe-bedarf-und-vorschau.md`, `production/epics/simulationskern/story-006-ports-kommando-lesesicht-strom-nachweis.md`, `production/epics/simulationskern/story-008-fachsystem-basis-und-modul-registrieren.md` (`Lesesicht`, `LesesichtRegister`)
- Unlocks: `production/epics/liniennetz/story-027-architektur-scan.md`
- Vermerk 2026-12-13 (technical-director): Die Abhängigkeit auf das ganze Epic `simulationskern` ist auf die Stories eingeengt, die diese Story fachlich braucht. Grund: `LesesichtPort` liefert Kern-Story 006, das Register im Modulvertrag Kern-Story 008. Die Epic-Kante hielt die Story bis zum Abschluss aller Kern-Stories bis 043 gesperrt.
