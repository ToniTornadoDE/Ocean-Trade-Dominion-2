# Story 028: Sheet mit den Ergebniskarten auf den Treffer Kerbe

> **Epic**: Entscheidungs-Oberfläche
> **Status**: Ready
> **Layer**: Presentation
> **Type**: Integration
> **Estimate**: M
> **Manifest Version**: 2026-12-20
> **Last Updated**: 2026-12-21 (angelegt, `/create-stories entscheidung`)

## Context

**GDD**: `design/gdd/entscheidungs-oberflaeche.md` (Regel 17, Zeile „Kerbe (Nachweis)“, Nachzug 2026-12-21 zu Karte Regel 15); `design/gdd/nachweis.md` (Regel 4 der Ergebniskarten; Game Feel „Tipp auf die Kerbe“, „Vorrang der Trefferflächen“; Sheet-Teil von AC-72); `design/gdd/karte-und-netzdarstellung.md` (Regel 15, Edge Case zwei Kerben)
**Requirement**: `TR-oberflaeche-006`, `TR-oberflaeche-010`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Seit dem 2026-12-21 meldet die Karte die Nachweis-Kerbe als Treffer mit höchstem Vorrang. Die Oberfläche öffnet darauf ein Sheet mit den Ergebniskarten der gemeldeten Einträge, ohne Ruf an die Karte. Liegen zwei Kerben im Trefferradius, zeigt das Sheet beide Karten. Das EO-GDD hat für diese Zeile noch kein eigenes Akzeptanzkriterium; die Kriterien unten setzen Regel 17 und die Game-Feel-Zeilen des Nachweises prüfbar um.

**ADR Governing Implementation**: ADR-0007: Darstellung (§1 Ruf-Schnittstellen, §5, §7); ADR-0006: Prognose- und Nachweis-Pipeline (Lesesicht des Nachweises)
**ADR Decision Summary**: Die Karte meldet nur Treffer; die EO entscheidet, was sich öffnet. Inhalte der Ergebniskarten kommen aus der Lesesicht des Nachweises.
**ADR Version**: ADR-0007 2026-12-11; ADR-0006 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: keine besonderen.

**Control Manifest Rules (this layer)**:
- Required: Lesen nur über `LesesichtPort`; Inhalte der Karten vom Nachweis.
- Forbidden: Ton beim Öffnen; Hochzählen von Beträgen; Kommandos aus dem Sheet.
- Guardrail: erstes Bild des Sheets ≤ 100 ms nach dem Tipp, Sheet steht nach 200 ms.

---

## Acceptance Criteria

- [ ] **Regel 17, Kerbe** **GIVEN** `FAKE_KARTE` und `FAKE_LS` mit einem bereiten Nachweis-Eintrag der Linie Nord, **WHEN** `FAKE_KARTE` den Treffer Kerbe mit der Log-Position dieses Eintrags meldet, **THEN** öffnet ein Sheet auf Ebene 1 mit genau dieser Ergebniskarte, `FAKE_KARTE` erhält keinen Ruf außer der Sheet-Oberkante, und `FAKE_KERN` erhält kein Kommando. **WHEN** der Treffer zwei Log-Positionen meldet, **THEN** zeigt das Sheet beide Karten.
- [ ] **Nachweis Game Feel „Tipp auf die Kerbe“** **GIVEN** dasselbe Sheet, **WHEN** der Treffer gemeldet wird, **THEN** steht das erste Bild des Sheets höchstens 100 ms danach, das Sheet steht nach 200 ms (bei reduzierter Bewegung ohne Übergang), und eine Karte mit Kerbe reagiert auf einen Tipp wie in Nachweis Regel 4 („Liste → Karte“); Karten ohne Kerbe reagieren nicht.
- [ ] **Nachweis AC-72** (Sheet-Teil) **GIVEN** echte Karte mit einer Kerbe, **WHEN** Tipps 21 dp und 23 dp neben die Mitte der Kerbe gesetzt werden, auch über einem Rumpf, **THEN** öffnet der erste das Sheet mit der Ergebniskarte und der zweite nicht; über dem Rumpf gewinnt die Kerbe.

---

## Implementation Notes

- Treffer-Tabelle aus Story 001 um die Zeile Kerbe erweitern (höchster Vorrang kommt von der Karte; die EO verteilt nur).
- Aussehen der Ergebniskarten (Pille, Stufenwort, Zusatz, Betrag) folgt Nachweis Regeln 8 bis 12. Die Abnahme der Kartenoptik (Nachweis AC-63, AC-63b, AC-64, AC-67, AC-68, AC-69) ist zwischen den Epics noch nicht zugeordnet; siehe EPIC.md, „Nicht übernommen“.
- Der Trefferteil von AC-72 (Radius, Vorrang) gehört karte/story-008; diese Story prüft das Öffnen.

---

## Out of Scope

- Epic Karte: Treffer-Radius und Vorrang der Kerbe (karte/story-008), Bahn auf der Karte nach „Liste → Karte“
- Epic Zeitraffer: Liste der Nachweise in Rückkehr-Ansicht und Logbuch

---

## Files

- `src/anzeige/oberflaeche/ergebniskarten_sheet.gd` (neu), `src/anzeige/oberflaeche/oberflaeche.gd`
- `tests/integration/entscheidungs_oberflaeche/ergebniskarten_sheet_test.gd` (neu)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/entscheidungs_oberflaeche/ergebniskarten_sheet_test.gd`, grün; AC-72 mit echter Karte zusätzlich als Screenshot `nw-kerbe-sheet.png` in `production/qa/evidence/`.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/entscheidung/story-001-leiste-treffer-und-eingabesperre.md`, `production/epics/entscheidung/story-004-stapel-schliessen-oberkante.md`; anderes Epic: `production/epics/karte/story-008-treffer.md`
- Unlocks: `production/epics/karte/story-022-beleg-nachweis-auf-der-karte.md` (AC-72, Teil Sheet)
