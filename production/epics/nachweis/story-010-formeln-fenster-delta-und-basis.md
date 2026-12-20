# Story 010: Formeln `fenster_delta`, Ergebnis und Rest je Messwert und `basis`

> **Epic**: Nachweis
> **Status**: Complete
> **Layer**: Feature
> **Type**: Logic
> **Estimate**: M (etwa 1 Tag)
> **Manifest Version**: 2026-12-19
> **Last Updated**: 2026-12-20 (angelegt mit /create-stories, Review lean)

## Context

**GDD**: `design/gdd/nachweis.md` (Regel 5; Formeln `fenster_delta und Ergebnis je Messwert` und `basis`; AC-6 bis AC-12, AC-73 Teil Basis)
**Requirement**: `TR-nachweis-003` (Messwerte am Zwischenstand und am Fensterende als Grundlage der Differenz); `TR-nachweis-011` (nur Ganzzahl). Eine eigene TR-ID für die Formeln gibt es im Register nicht.
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Aus den Messwerten an `t_z` und `t_ende` rechnet der Nachweis je Messwert die Fensterdifferenz, das Ergebnis je Eingriff und den Rest „Zusammenspiel/Markt“. Die Ergebnisformeln `eingriffs_ergebnis` und `zusammenspiel_rest` gehören dem Kern (`KontrollPlaner.ergebnis`, `ergebnisse`, `rest`, simulationskern/035) und werden hier je Messwert angewandt. Die Basis der Stufe hängt bei einem Eingriff von `t_ende − t_i` und `erl_ti` ab, beim Rest und bei „zusammen“ vom Verlauf OhneAlle über das ganze Fenster.

**ADR Governing Implementation**: ADR-0001: Simulationskern (Entscheidung 6, Ergebnis und Rest im Kern); ADR-0006: Prognose- und Nachweis-Pipeline (§3 Messen); ADR-0008: Test- und Messinfrastruktur (Fließkomma-Scan)
**ADR Decision Summary**: Ergebnis und Rest rechnet die Kernformel; der Nachweis wendet sie je Messwert an. Alle Werte sind Ganzzahlen, Divisionen laufen über `rund_div` auf Beträgen. Der Quelltext enthält keine Fließkomma-Typen und -Literale.
**ADR Version**: 2026-12-13 (ADR-0001); 2026-12-11 (ADR-0006); 2026-12-07 (ADR-0008)

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Reine int64-Rechnung; größtes Produkt im Boden `laenge_s · bk_min` ≤ 172 800 · 10^9 < 2^63.

**Control Manifest Rules (Feature / Global)**:
- Forbidden: Fließkomma; Division außer `rund_div` und `ab_div`.
- Forbidden: Der Nachweis schätzt nie einen Wert.

---

## Acceptance Criteria

*Aus `design/gdd/nachweis.md` (AC-6 bis AC-12, AC-73), auf diese Story zugeschnitten:*

- [ ] **AC-1 Fensterdifferenz (GDD AC-6, AC-7, AC-8).** GIVEN Fenster 28 800 s, E1 `takt_setzen(A, 24 h → 12 h)`, im Fenster Haupt Erlöse 2 205 000, TEU 420, Betrieb 800 000, Wartezeit 14 400 s, wartend am Ende 10; Kontrolle Erlöse 1 575 000, TEU 300, Betrieb 800 000, Wartezeit 7 200 s, wartend 6, WHEN gerechnet wird, THEN ist `ergebnis_BE` = 630 000, Δteu = +120, Δbetrieb = 0, Δws = +7 200 und Δw = +4. `fracht_wartend_teu` am Zwischenstand (50) geht nicht ein.
- [ ] **AC-2 Rest je Messwert (GDD AC-9, AC-10).** GIVEN TEU im Fenster Haupt 420, Kontrolle_1 300, Kontrolle_2 400, OhneAlle 290, THEN sind die Ergebnisse +120 und +20 und `rest_teu` = −10; Ergebnis und Rest entstehen ebenso für BE, `betriebskosten`, `wartezeit_kai_s` und `fracht_wartend_teu`. Ein in allen Verläufen gleicher Wert am Zwischenstand (0 oder 7 000 000) ändert `ergebnis_v` nicht.
- [ ] **AC-3 Basis (GDD AC-11).** Für (Länge, `erloese_fenster_x`, `bk_min`) gilt: (28 800, 1 575 000, 800 000) → Boden 266 667, Basis 1 575 000; (172 800, 0) → 1 600 000; (28 800, 100 000) → 266 667; (28 800, 2^62) → 9 · 10^15 (`deckel`); (1, 0) → 9; (28 800, 0, `bk_min` = 1) → 1.
- [ ] **AC-4 Bezug der Basis (GDD AC-12, AC-73).** GIVEN zwei Eingriffe und OhneAlle mit Erlösen 1 500 000, THEN nutzt die Basis des Rests OhneAlle. GIVEN `t_z` = 0, `t_ende` = 28 800, E2 bei `t_2` = 7 200 mit `erl_t2` − Erlöse bei `t_z` = 400 000 und Fenster-Erlösen von Kontrolle_2 ab `t_z` 1 400 000, THEN ist für E2 `laenge_s` = 21 600, `basis_boden` = 200 000, `erloese_fenster_x` = 1 000 000 und `basis` = 1 000 000; Rest und „zusammen“ rechnen mit `laenge_s` = 28 800.

---

## Implementation Notes

- Reine statische Funktionen ohne Zustand (Vorbild: `src/systeme/prognose/formeln/messung.gd`). `erl_ti` ist Eingabe; seine Herkunft klärt Story 007.
- `bk_min` ist das kleinste `betriebskosten_tag` aller Schiffsklassen (Weltdaten). Der Weg zum Nachweis (Regeldaten über den Host) wird mit dieser Story festgelegt; Tests nehmen den Wert aus dem Fixture (Story 002).
- `fracht_wartend_teu` ist ein Bestand: `fenster_delta` ist der Wert am Fensterende, keine Differenz.

---

## Out of Scope

- Story 011: Stufe und Vergleich.
- Story 014: Gültigkeit der Werte.

---

## Files

- `src/systeme/nachweis/formeln/nachweis_ergebnis.gd` (neu)
- `src/systeme/nachweis/formeln/nachweis_basis.gd` (neu)
- `tests/unit/nachweis/nachweis_fenster_delta_und_basis_test.gd` (neu)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/nachweis/nachweis_fenster_delta_und_basis_test.gd` — must exist and pass

**Status**: [x] Test liegt vor, 11 Fälle grün

---

## Dependencies

- Depends on: `production/epics/nachweis/story-002-testgeruest-nw1-und-doubles.md`, `production/epics/nachweis/story-005-messwerte-lesen.md`, `production/epics/simulationskern/story-035-kontingente-ergebnis-und-rest.md`
- Unlocks: `production/epics/nachweis/story-011-formeln-stufe-vergleich-und-messpunkt.md`, `production/epics/nachweis/story-013-formel-erklaerwert-rang.md`

---

## Completion Notes

- Umgesetzt am 2026-12-20: `NachweisErgebnis` (`fenster_delta(art, zwischen, ende)`, `ergebnis`, `ergebnisse`, `rest` als Durchreichung an `KontrollPlaner`) und `NachweisBasis` (`basis_boden`, `basis`, `laenge_eingriff`, `laenge_rest`, `erloese_fenster_eingriff`). Test: 11 Fälle grün; Architektur-Scan grün.
- `erl_ti` und `erloes_kontrolle_ende` sind kumulierte Eingaben; die Herkunft von `erl_ti` klärt Story 007. `bk_min` übergibt der Aufrufer (Weg über die Regeldaten ist offen, Tests nutzen `Nw1.bk_min()`).
- `src/systeme/prognose/formeln/messung.gd` nicht angefasst (in `git status` als geändert, fremde Bahn).

### Nacharbeit nach Review (2026-12-20)

- `fenster_delta` und `laenge_eingriff`/`laenge_rest` nehmen einen `Fehlerzaehler`: unbekannte Art und Länge außerhalb von 0 bis `fenster_max_s` zählen einen Fehler (Länge wird geklemmt). Tests dafür ergänzt.
- Rest-Erwartung je Art mit handgerechneten Literalen (BE −50, TEU −10, Betriebskosten −50, Wartezeit −100, wartend 0).
- `KontrollPlaner.rest` gibt bei weniger als zwei Ergebnissen 0 (geprüft, Kern AC-29 passt; Test `test_rest_bei_einem_eingriff_ist_null`).
- Widerspruch im GDD: `deckel` steht in der Formeltabelle `basis` als Konstante, in der AC-Regeldatenliste als Regeldatum. `NachweisBasis.DECKEL` bleibt Konstante.
- Folgearbeit: `NachweisBasis.basis`/`basis_boden` doppeln `PrognoseMessung.basis_m`; nicht umgebaut.
- Läufe: tests/unit/nachweis 15, tests/integration/nachweis 19, Architektur-, Wirtschafts- und Fracht-Ganzzahl-Scan grün.
- Abschluss (Koordinator, 2026-12-20): Unabhängiges Review CHANGES REQUESTED (unbekannte Art still 0, Rest-Erwartung BE falsch und nicht geprüft, Längen ohne Prüfung, AC-4-Zahlen, Testnamen); behoben. Einzellauf des Koordinators: 15 Fälle grün; Scans grün laut Bahn. Folgearbeit: gemeinsame Quelle für basis/basis_boden mit PrognoseMessung; DECKEL Konstante vs. AC-Regeldatenliste im GDD; Weg von bk_min über Host zum Nachweis.
