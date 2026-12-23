# Story 028: Sheet mit den Ergebniskarten auf den Treffer Kerbe

> **Epic**: Entscheidungs-Oberfläche
> **Status**: In Progress
> **Layer**: Presentation
> **Type**: Integration
> **Estimate**: M
> **Manifest Version**: 2026-12-21
> **Last Updated**: 2026-12-22 (Knopf „Zur Linie“, Entscheidung des Nutzers); zuvor 2026-12-22 (Umsetzung, EO-Session)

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
- [ ] **Regel 17, „Zur Linie“** (Entscheidung des Nutzers 2026-12-22) **GIVEN** das Sheet mit der Ergebniskarte einer eigenen, bestehenden Linie, **WHEN** „Zur Linie“ unter der Karte getippt wird, **THEN** liegt das Linien-Panel dieser Linie als Ebene 2 oben, die Karte erhält den Linienfilter, und „‹ Zurück“ führt zum Ergebnis. **GIVEN** eine aufgelöste Linie, ein Grundsatz oder ein Kaikauf, **THEN** fehlt der Knopf. **GIVEN** zwei Karten derselben Linie, **THEN** steht er einmal, unter der letzten. Die Tippfläche misst in 390 × 844 und 320 × 568 mindestens 44 × 44 dp und liegt ganz im Bild.

---

## Implementation Notes

- Treffer-Tabelle aus Story 001 um die Zeile Kerbe erweitern (höchster Vorrang kommt von der Karte; die EO verteilt nur).
- Das Sheet nutzt das Bauteil Ergebniskarte aus Story 029. Die Kartenoptik (Nachweis AC-63, AC-63b, AC-64, AC-67, AC-68, AC-69) belegen die Stories 029 und 030.
- Der Trefferteil von AC-72 (Radius, Vorrang) gehört karte/story-008; diese Story prüft das Öffnen.

---

## Out of Scope

- Epic Karte: Treffer-Radius und Vorrang der Kerbe (karte/story-008), Bahn auf der Karte nach „Liste → Karte“
- Epic Zeitraffer: Liste der Nachweise in Rückkehr-Ansicht und Logbuch

---

## Files

- `src/anzeige/oberflaeche/ergebniskarten_sheet.gd` (neu), `src/anzeige/oberflaeche/oberflaeche.gd`, `src/anzeige/oberflaeche/ergebniskarte.gd` (Feld `linie_id`), `src/host/host_oberflaeche.gd`
- `tests/integration/entscheidungs_oberflaeche/ergebniskarten_sheet_test.gd` (neu)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/entscheidungs_oberflaeche/ergebniskarten_sheet_test.gd`, grün; AC-72 mit echter Karte zusätzlich als Screenshot `nw-kerbe-sheet.png` in `production/qa/evidence/`.

**Status**: [~] Teilweise: `production/qa/evidence/story-028-eo-kerbe/evidence.md` („Liste → Karte“ offen)

---

## Dependencies

- Depends on: `production/epics/entscheidung/story-001-leiste-treffer-und-eingabesperre.md`, `production/epics/entscheidung/story-004-stapel-schliessen-oberkante.md`, `production/epics/entscheidung/story-029-ergebniskarte-inhalt-und-pille.md`; anderes Epic: `production/epics/karte/story-008-treffer.md`
- Unlocks: `production/epics/karte/story-022-beleg-nachweis-auf-der-karte.md` (AC-72, Teil Sheet)

---

## Completion Notes

**Stand**: 2026-12-22
**Verdict**: bleibt In Progress. ACs 1/3 voll (Regel 17, Kerbe), AC 2 bis auf „Liste → Karte“, AC-72 (Sheet-Teil) ohne Bild.
- `ErgebniskartenSheet` (`src/anzeige/oberflaeche/ergebniskarten_sheet.gd`): je gemeldeter Log-Position eine Ergebniskarte,
  beim ersten Bild gebaut, danach unverändert (kein Hochzählen, kein Tween, kein Ton); nur Karten mit Kerbe melden einen Tipp
  (`karte_angetippt`).
- Quelle im Host: `HostOberflaeche.ergebniskarten_quelle(port, satz, texte, fenster_max_s)` gleicht Log-Position über
  `log_lesen` mit der Eingriffs-ID ab und baut die Karte aus der Zeile der Nachweis-Lesesicht
  (`ErgebniskarteDatenAusFenster.zeile_daten`). Die Texte des Nachweises liest `HostOberflaeche` jetzt mit den übrigen
  Wertedateien (`PFAD_NACHWEIS_TEXTE`).
- Offen: „Liste → Karte“ (Nachweis Regel 4: Sheet auf halbe Höhe, Bahn des Eingriffs in 250 ms in den freien Teil) braucht
  einen Ruf der Karte, den es nicht gibt; an die Karte-Session gemeldet. `fenster_max_s` erreicht die Quelle seit
  2026-12-23 über `HostOberflaeche.fenster_max_s`. AC-72 mit echter Karte im Bild belegt (2026-12-23).
  Den Ruf der Karte gibt es seit 63b9adeb; im Kerbe-Sheet ist er noch nicht angeschlossen.
- Tests: `tests/integration/entscheidungs_oberflaeche/ergebniskarten_sheet_test.gd` (7); EO- und Host-Suiten 848 grün.
