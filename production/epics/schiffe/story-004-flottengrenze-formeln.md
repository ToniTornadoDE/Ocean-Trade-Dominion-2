# Story 004: Ereignislast und Flottengrenze `flotte_grenze`

> **Epic**: Schiffe und Reisen
> **Status**: Complete
> **Layer**: Core
> **Type**: Logic
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-13

## Context

**GDD**: `design/gdd/schiffe-und-reisen.md` (Formulas: Ereignislast und Flottengrenze)
**Requirement**: `TR-schiffe-009`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

`flotte_grenze` ist eine Entwurfsgrenze für den Datenwert `flotte_max`, keine Laufzeitformel; sie geht nicht in den Zustand. Diese Story rechnet `etappe_min_s`, `e_schiff_max` und `flotte_grenze` mit Ganzzahldivision. Sie setzt `flotte_max` nicht fest: Das tut Story 034 mit der Messung.

**ADR Governing Implementation**: ADR-0005: Fachsystem-Modulvertrag (§12 Ereignisbudget je System)
**ADR Decision Summary**: `ereignisse_pro_tag` ist nur der Platzhalter 26 000; daraus folgt `flotte_max` 150. Eine Aufteilung der 38 µs je Ereignis auf die Systeme gibt es nicht und wird in der Story gemessen, die `flotte_max` festlegt.
**ADR Version**: 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Keine post-cutoff APIs. Ganzzahldivision ist hier gewollt abschneidend (nicht `rund_div`); der Test unterscheidet 267 von 268.

**Control Manifest Rules (this layer)**:
- Required: Gameplay-Werte aus Regeldaten, nie als Literale
- Forbidden: Fließkomma in Fachsystemen
- Guardrail: Fachsysteme je Ereignis 30,6 µs für alle Systeme zusammen (Platzhalter, Messung in Story 034)

---

## Acceptance Criteria

*Aus `design/gdd/schiffe-und-reisen.md`:*

- [x] **AC-4** GIVEN `etappe_min_s` aus der Tabelle (1320, 7700, 10950, 86399, 86400, 101700, 129599, 129600, 259199, 259200, 1203600), WHEN `e_schiff_max = (3 · 86400 + etappe_min_s − 1) / etappe_min_s` mit Ganzzahldivision rechnet, THEN gilt die Ergebnisspalte (197, 34, 24, 4, 3, 3, 3, 2, 2, 1, 1); zusätzlich gilt `etappe_min_s = reise_s + grund_s` (aus 6500, 9750 und 100500 mit 1200 werden 7700, 10950 und 101700).
- [x] **AC-5** GIVEN `besitzer_anz` 2 und die Eingaben der Tabelle (26000/700/34, 26000/700/24, 26000/700/3, 26000/500/34, 26000/900/34, 0/700/34, 1000000/900/1), WHEN `flotte_grenze = ereignisse_pro_tag · anteil_schiffe_pm / (1000 · besitzer_anz · e_schiff_max)` mit Ganzzahldivision rechnet, THEN gilt die Ergebnisspalte (267, 379, 3033, 191, 344, 0, 450000); die erste Zeile unterscheidet Ganzzahldivision (267) von `rund_div` (268).

---

## Implementation Notes

- Die Konstante `e_etappe` = 3 (`ankunft`, `liegezeit_ende`, `abfahrt`) steht als benannte Konstante, nicht als Literal im Ausdruck. Liniennetz und Takt liest sie als Ersatz für die vorläufige 4.
- `ereignisse_pro_tag` stammt aus dem Kern (Platzhalter 26 000). Die Funktion bekommt es als Parameter; sie liest weder Kern noch Regeldaten.
- Ein Schiff erzeugt höchstens 2 Ereignisse je Sekunde (`liegezeit_ende` und `abfahrt`), weil `grund_s` ≥ 600 und `reise_s` ≥ 720 gelten; das prüft Story 032.

---

## Out of Scope

- Story 032: Burst-Grenze und das Verschieben nach t + 1
- Story 034: Messung der Kosten je Ereignisart und Festlegung von `flotte_max`

---

## Files

- `src/systeme/schiffe/schiffe_formeln.gd` (Erweiterung aus Story 002)
- `tests/unit/schiffe/schiffe_flottengrenze_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/schiffe/schiffe_flottengrenze_test.gd` — must exist and pass

**Status**: [x] `tests/unit/schiffe/schiffe_flottengrenze_test.gd` besteht (8 Tests)

---

## Dependencies

- Depends on: `story-002-zeitformeln-reise-liegezeit-halt.md`
- Unlocks: `story-034-ereignisbudget-je-system-und-flotte-max.md`

---

## Completion Notes

**Completed**: 2026-12-13
- `SchiffeFormeln` um `E_ETAPPE`, `TAG_S`, `etappe_min_s`, `e_schiff_max`, `flotte_grenze` erweitert. Division über `Festkomma.ab_div` (abschneidend, Division durch 0 zählt im Zähler); Zähler über `Festkomma.fest_mul(a, b, 1, fehler)` (Überlauf sättigt und zählt). Kein direktes `fehler.erhoehen()` (Architektur-Scan simulationskern/046).
- Eigene Entscheidung: Nenner 0 liefert 0 plus Fehlerzähler; bei Überlauf sättigt nur der Zähler, das Ergebnis ist `GRENZE / (1000 · besitzer_anz · e_schiff_max)`. Eingaben gelten als nicht negativ.
- Review: nur Selbstprüfung, kein volles /code-review. Fremde rote Tests (nicht angefasst): spielstand_bruecke_smoke_test, spielstand_fake_adapter_test, spielstand_ersetzen_ablauf_test.

### Unabhängiges Review und story-done (2026-12-13)
- Review: APPROVED WITH SUGGESTIONS. AC-4 (11 Zeilen plus drei `etappe_min_s`-Summen) und AC-5 (7 Zeilen, 267 gegen 268) sind im Test belegt; Nenner 0 und Zählerüberlauf sind geprüft. Kein direkter `erhoehen()`-Aufruf. Typisierung und Doc-Kommentare in Ordnung.
- Behoben: Konstanten `E_ETAPPE` und `TAG_S` an den Dateianfang verschoben (`src/systeme/schiffe/schiffe_formeln.gd`).
- Eigene Entscheidung (bestätigt): Nenner 0 liefert 0 plus Fehlerzähler; negative Eingaben sind nicht vorgesehen (`ab_div` würde abrunden). Kein Test für negative Eingaben; nicht gefordert.
- Die zuvor genannten fremden roten Tests laufen nicht mehr rot: Suite 1258/1258 grün.
- story-done: COMPLETE WITH NOTES, Status bleibt Complete. Reviewed by: lead-programmer (unabhängig).
