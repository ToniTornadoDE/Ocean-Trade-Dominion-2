# Story 002: Zeitformeln `reise_s`, `liegezeit_s` und `halt_s`

> **Epic**: Schiffe und Reisen
> **Status**: Complete
> **Layer**: Core
> **Type**: Logic
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-13

## Context

**GDD**: `design/gdd/schiffe-und-reisen.md` (Formulas: Reisedauer, Liegezeit, Planungswert Halt)
**Requirement**: `TR-schiffe-???` (kein Registry-Eintrag nennt die Zeitformeln; sie speisen die Ereigniszeiten aus `TR-schiffe-003` und werden im Bericht als offener Punkt geführt)
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Alle Zeiten im System sind ganze Sekunden. `reise_s` bestimmt `t_ankunft`, `liegezeit_s` das Liegezeitende, `halt_s` ist der Planungswert, den Liniennetz und Takt statt der 7200 s liest. Die Formeln sind reine Funktionen ohne Zustand.

**ADR Governing Implementation**: ADR-0001: Simulationskern: Ausführung, Kommandos, Fork und Rechenrangfolge
**ADR Decision Summary**: Alle Rechnung im Kern und in den Systemen ist ganzzahlig; Halbe runden von null weg über `rund_div`, und Fließkomma ist verboten.
**ADR Version**: 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Keine post-cutoff APIs. `rund_div` kommt aus dem Epic `simulationskern` (`src/kern/festkomma.gd`); die Formeln runden immer über `rund_div`, nie über eine Ganzzahldivision.

**Control Manifest Rules (this layer)**:
- Required: Gameplay-Werte aus Regeldaten (Story 001), nie als Literale
- Forbidden: Fließkomma in Fachsystemen
- Guardrail: Keine Methode länger als 40 Zeilen, Zyklomatik höchstens 10

---

## Acceptance Criteria

*Aus `design/gdd/schiffe-und-reisen.md`:*

- [x] **AC-1** GIVEN die Eingaben der Tabelle in AC-1 (unter anderem 670 sm, Geschwindigkeit 1200, Faktor 500; 30 sm, 3000, 200; 31 sm, 800, 250), WHEN `reise_s = rund_div(distanz · 360 · zeit_faktor_pm, geschwindigkeit)` rechnet, THEN gilt die Ergebnisspalte (100500, 6500, 720, 1200000, 3488, 844).
- [x] **AC-2** GIVEN die Eingaben der Tabelle in AC-2 (unter anderem 100 TEU gelöscht und 80 geladen; 2000 und 2000 mit `grund_s` 3600 und `je_teu_s` 20), WHEN `liegezeit_s = grund_s + je_teu_s · (geloescht_teu + geladen_teu)` rechnet, THEN gilt die Ergebnisspalte (1200, 1206, 2280, 2640, 4800, 600, 83600).
- [x] **AC-3** GIVEN die Eingaben der Tabelle in AC-3 (unter anderem Kapazität 25 bei Füllung 310 und 309), WHEN `halt_s = grund_s + je_teu_s · rund_div(2 · kapazitaet · fuell_plan_pm, 1000)` rechnet, THEN gilt die Ergebnisspalte (1920, 3000, 1296, 1290, 624, 83600).

---

## Implementation Notes

- Eine Klasse `SchiffeFormeln` mit drei reinen Funktionen, die ihre Eingaben als Parameter bekommen; die Regeldaten aus Story 001 und die Weltdaten liest der Aufrufer, nicht die Formel.
- Das Produkt `distanz · 360 · zeit_faktor_pm` liegt höchstens bei 1000 · 360 · 1000 und ist weit unter 2^63; eine Klemme ist nicht nötig, weil Weltdaten Werte außerhalb der Bereiche ablehnt.
- Die Halbe-Fälle (31 · 360 · 250 / 800 = 3487,5 und 25 · 2 · 310 / 1000 = 15,5) prüfen die Rundung von null weg und sind Pflichtfälle des Tests.

---

## Out of Scope

- Story 003: Bezugsklasse und `schiffe_bedarf`
- Story 004: `e_schiff_max` und `flotte_grenze`
- Story 015 bis 020: Nutzung der Zeiten beim Planen von Ereignissen

---

## Files

- `src/systeme/schiffe/schiffe_formeln.gd`
- `tests/unit/schiffe/schiffe_formeln_zeit_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/schiffe/schiffe_formeln_zeit_test.gd` — must exist and pass

**Status**: [x] Erstellt, grün (Suite 1176/1176)

---

## Dependencies

- Depends on: `story-001-regeldaten-schiffe-pruefen.md`; `production/epics/simulationskern/story-002-festkomma-arithmetik.md` (`rund_div`)
- Unlocks: `story-003-bezugsklasse-fuer-planung.md`, `story-004-flottengrenze-formeln.md`, `story-014-zuteilung-vorschau.md`, `story-015-zuteilen-ueberfuehrung-und-wendehafen.md`
- Vermerk 2026-12-13 (technical-director): Die Abhängigkeit auf das ganze Epic `simulationskern` ist auf die Stories eingeengt, die diese Story fachlich braucht. Grund: `rund_div` liefert Kern-Story 002. Die Epic-Kante hielt die Story bis zum Abschluss aller Kern-Stories bis 043 gesperrt.

---

## Completion Notes

**Completed**: 2026-12-13
- `SchiffeFormeln` (`src/systeme/schiffe/schiffe_formeln.gd`): `reise_s`, `liegezeit_s`, `halt_s` als reine statische Funktionen. `reise_s` und `halt_s` nehmen einen `Fehlerzaehler` und reichen ihn an `Festkomma.rund_div` weiter (Signatur der Kern-Story 002).
- Tests `tests/unit/schiffe/schiffe_formeln_zeit_test.gd`: AC-1 (6 Zeilen), AC-2 (7), AC-3 (6), beide Halbe-Fälle, Division durch null.
- Review (Selbstprüfung, Kernphasen): typisiert, Doc-Kommentare, keine Literale außer den GDD-Konstanten 360 und 1000 (benannt), kein Fließkomma, Methoden unter 40 Zeilen. Keine Befunde.
- Offen: Kein `TR-schiffe-???`-Eintrag in der Registry.

### Unabhängiges Review und story-done (2026-12-13)
- Review: APPROVED WITH SUGGESTIONS. Alle 19 Zeilen aus AC-1 bis AC-3 stimmen mit den GDD-Tabellen überein und sind im Test belegt; beide Halbe-Fälle und Division durch 0 sind geprüft. Typisierung und Doc-Kommentare in Ordnung.
- Behoben: Konstanten `E_ETAPPE` und `TAG_S` (Story 004) standen mitten in der Datei und stehen jetzt oben bei den anderen Konstanten.
- Hinweis: `reise_s` und `halt_s` multiplizieren ohne Sättigung. Mit den GDD-Obergrenzen (1000 · 360 · 1000) bleibt das weit unter 2^63; kein Befund.
- story-done: COMPLETE WITH NOTES, Status bleibt Complete. Reviewed by: lead-programmer (unabhängig). Eigene Entscheidungen: keine über das Design hinaus.
- Suite 1258/1258 grün.
