# Story 011: Formeln `stufe` und `vergleich` und Wahl des Messpunkts für `sp`

> **Epic**: Nachweis
> **Status**: Complete
> **Layer**: Feature
> **Type**: Logic
> **Estimate**: M (etwa 1 Tag)
> **Manifest Version**: 2026-12-19
> **Last Updated**: 2026-12-20 (umgesetzt, In Review)

## Context

**GDD**: `design/gdd/nachweis.md` (Regeln 8 und 10; Formeln `stufe` und `vergleich`; AC-13 bis AC-18, AC-73 Teil `sp`)
**Requirement**: `TR-nachweis-015` (`sp` neu aus `delta` und `erl(Basis)` rechnen); `TR-nachweis-011` (Ganzzahl, Schwellen)
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Das Ergebnis wird in dieselben Stufen mit denselben Schwellen eingeteilt wie die Prognose. `sp` rechnet der Nachweis selbst aus `delta` und `erl(Basis)` des gewählten Messpunkts der Ablage, nie aus einer dort gespeicherten Stufe. Der Messpunkt ist der letzte erreichte, der höchstens `t_ende − t_i` liegt; bei kürzerem Fenster der erste, falls erreicht. Diese Story baut die reinen Formeln; das Lesen der echten Ablage beim Fertigstellen folgt in Story 012.

**ADR Governing Implementation**: ADR-0006: Prognose- und Nachweis-Pipeline (§2 Ablage `prognose`, §3); ADR-0005: Fachsystem-Modulvertrag (§7 Leseweg Prognose-Ablage); ADR-0008 (Fließkomma-Scan)
**ADR Decision Summary**: Der Nachweis liest beim Fertigstellen die Prognose-Ablage der Eingriffs-ID ohne eigene Kopie und rechnet `sp` neu. Alle Formeln sind Ganzzahl ohne Division in `stufe`.
**ADR Version**: 2026-12-11 (ADR-0006); 2026-12-11 (ADR-0005); 2026-12-07 (ADR-0008)

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Größtes Produkt `d · 1000` ≤ 9 · 10^18 < 2^63 − 1; Schwelle · `basis` ≤ 3,6 · 10^18.

**Control Manifest Rules (Feature / Global)**:
- Forbidden: Fließkomma; Division außer `rund_div` und `ab_div`.

---

## Acceptance Criteria

*Aus `design/gdd/nachweis.md` (AC-13 bis AC-18, AC-73), auf diese Story zugeschnitten:*

- [x] **AC-1 Stufe (GDD AC-13, AC-14).** Bei `basis` 1 575 000 und Schwellen 20/80/200 ‰ gilt: 630 000 → +3; 100 000 → +1; 31 499 / 31 500 → 0 / +1; 125 999 / 126 000 → +1 / +2; 314 999 / 315 000 → +2 / +3; −126 000 / −125 999 → −2 / −1; 0 → 0. Rest 25 000 bei `basis` 1 500 000 ergibt Ebene 0.
- [x] **AC-2 Ohne Überlauf (GDD AC-15).** Bei `basis` = 9 · 10^15 und `ergebnis` = ±2^61 ist `d` = 9 · 10^15 und `stufe_idx` = +3 bzw. −3; kein Produkt läuft über.
- [x] **AC-3 Vergleich (GDD AC-16).** Für (sp, se) gilt (vergleich, abstand): (+2, +3) → (+1, +1); (+3, +3) → (0, 0); (+3, +1) → (−1, −2); (+1, −1) → (2, −2); (−1, −3) → (+1, −2); (0, +2) → (+1, +2); (−2, 0) → (−1, +2); (0, 0) → (0, 0); (keine, +2) → (9, entfällt).
- [x] **AC-4 Messpunkt und `sp` (GDD AC-17, AC-18, AC-73).** GIVEN eine Ablage mit allen fünf Messpunkten, WHEN `sp` für die Längen 28 800, 1 800, 86 399 und 172 800 s gewählt wird, THEN stammt er aus den Messpunkten 14 400, 3 600, 43 200 und 172 800. Für E2 aus GDD AC-73 (Länge 21 600) stammt er aus 14 400. Mit `delta` = 100 000 und `erl(Basis)` = 1 575 000 ergibt die Formel `stufe` `sp` = +1; eine in der Ablage gespeicherte Stufe wird nicht genutzt.

---

## Implementation Notes

- Die Prognose hat dieselbe Formel als `PrognoseStufe.stufe_idx` (`src/systeme/prognose/formeln/stufe.gd`, prognose/005) mit derselben Klemme `deckel`. Wiederverwenden oder eine eigene Funktion schreiben ist eine Entscheidung für `/dev-story`; in beiden Fällen gelten die Tabellen oben, und die Schwellen kommen als Parameter (Story 004), nicht als eigene Daten.
- Die Basis von `sp` nutzt `erl(Basis)` und die Länge des gewählten Messpunkts (Formel `basis`, Story 010).
- Die Wörter der Stufen und Vergleiche („Plus · mittel“, „wie prognostiziert“) gehören in die String-Tabelle (Story 016), nicht in diese Formeln.

---

## Out of Scope

- Story 012: Ablage beim Fertigstellen lesen, „ohne Prognose“, Festschreiben.

---

## Files

- `src/systeme/nachweis/formeln/nachweis_stufe.gd` (neu)
- `src/systeme/nachweis/formeln/nachweis_vergleich.gd` (neu)
- `tests/unit/nachweis/nachweis_stufe_und_vergleich_test.gd` (neu)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/nachweis/nachweis_stufe_und_vergleich_test.gd` — must exist and pass

**Status**: [x] `tests/unit/nachweis/nachweis_stufe_und_vergleich_test.gd` angelegt, grün (tests/unit/nachweis 6 Suiten, tests/unit/simulationskern 39 Suiten inkl. Architektur-Scans und fehler_melden, 0 Failures)

---

## Dependencies

- Depends on: `production/epics/nachweis/story-010-formeln-fenster-delta-und-basis.md`, `production/epics/prognose/story-005-formel-stufe.md`
- Unlocks: `production/epics/nachweis/story-012-prognose-ablage-beim-fertigstellen.md`, `production/epics/nachweis/story-015-fertigstellen-rest-und-zusammen.md`

---

## Completion Notes

**Fertig**: AC-1 bis AC-4 mit Tests in `nachweis_stufe_und_vergleich_test.gd` (11 Fälle grün).

**Dateien**: `src/systeme/nachweis/formeln/nachweis_stufe.gd` (`NachweisStufe.stufe_idx`, `betrag`), `nachweis_vergleich.gd` (`NachweisVergleich.vergleich`, `abstand`, `messpunkt_index`, `sp`), Test. Alle drei neu.

**Entscheidungen**:
- Eigene Stufenfunktion statt `PrognoseStufe` (Architektur-Scan: keine Klasse eines anderen Systems). Klemme über `NachweisBasis.DECKEL`.
- `vergleich(sp, se, hat_prognose)` und `abstand(sp, se)` getrennt (kein Vector2i); „keine Prognose“ ist ein Parameter, kein Sentinel.
- `messpunkt_index(laenge_s, erreicht, messpunkte_s)` gibt −1 („ohne Prognose“) zurück, wenn der benötigte Messpunkt (letzter höchstens `laenge_s`, sonst der erste) nicht erreicht ist; ein früherer erreichter ersetzt ihn nicht (GDD AC-44 „Abschluss endete vor dem benötigten Messpunkt“).
- `sp` rechnet `basis` mit der Länge des Messpunkts über `NachweisBasis.basis`; die Schwellen sind Parameter (Verdrahtung mit `Nachweis.schwellen_lesen()` bei Story 012/015, in `nachweis.gd` nicht angefasst).

**Widersprüche**: Die GDD-Formel `sp` sagt „letzter erreichter Messpunkt, der höchstens `t_ende − t_i` liegt“; AC-44 verlangt „ohne Prognose“, wenn der benötigte Messpunkt fehlt. Umgesetzt ist die Lesart von AC-44. **Offene GDD-Frage**: Welche Lesart gilt, ist im GDD zu klären (Formel `sp` gegen AC-44); das GDD ist nicht geändert.

**Offen**: Die Messpunktlängen (3 600, 14 400, 43 200, 86 400, 172 800 s) sind Parameter `messpunkte_s` von `messpunkt_index`; es gibt keine Konstante mehr. `sp` bekommt die Länge `messpunkte_s[index]` vom Aufrufer. Aufgabe für Story 015: die Messpunkte aus den Regeldaten über den Host verdrahten. Lesen der Ablage und Festschreiben (Story 012).
- Abschluss (Koordinator, 2026-12-20): Unabhängiges Review CHANGES REQUESTED (Messpunkte hart kodiert); behoben, Messpunkte kommen jetzt als Parameter. Ergänzter Test fand und behob den Fall leeres Messpunkt-Array. Eigene Läufe grün: unit nachweis, unit simulationskern (Scans). Offene GDD-Frage: Formel sp gegen AC-44 (umgesetzt nach AC-44). Verdrahtung der Messpunkte über den Host folgt mit Story 015.
