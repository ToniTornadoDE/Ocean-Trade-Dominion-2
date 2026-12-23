# Story 030: Lesesichten je Schiff, je Linie und je Besitzer

> **Epic**: Schiffe und Reisen
> **Status**: Complete
> **Layer**: Core
> **Type**: Logic
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-14

## Context

**GDD**: `design/gdd/schiffe-und-reisen.md` (Vertrag mit dem Simulationskern: Lesesicht für die UI; AC-46)
**Requirement**: `TR-schiffe-010`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Die Lesesicht liefert je Schiff `quelle`, `besitzer`, `klasse`, `linie`, `zustand`, `ausscheidend`, `hafen`, `ziel_hafen`, `richtung`, `t_start`, `t_ankunft`, `ladung_teu`; je Linie `schiffe_zugeteilt`; je Besitzer die Flotte je Klasse und `wartezeit_kai_s(t)`. Leser sind Liniennetz, Engpass, Wirtschaft, Nachweis, Karte und Entscheidungs-Oberfläche. Das Lesen ändert nichts.

**ADR Governing Implementation**: ADR-0005: Fachsystem-Modulvertrag (§3 Lesesichten, §7 Lesewege)
**ADR Decision Summary**: Eine Lesesicht ist eine unveränderliche Unterklasse von `Lesesicht` mit `snapshot_id` und `gueltig_ab_s`, enthält nur Werte oder tiefe Kopien; ein Schreibversuch in eine Rückgabe ändert die Prüfsumme nicht.
**ADR Version**: 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Tiefe Kopien mit `duplicate(true)` bei Array und Dictionary; flaches `duplicate()` auf verschachtelten Werten ist verboten. Ob Packed-Arrays als Rückgabe Referenz oder Kopie liefern, ist am Build 4.7.2 zu prüfen; der Vertrag verlangt in jedem Fall tiefe Kopien.

**Control Manifest Rules (this layer)**:
- Required: Lesesicht mit `snapshot_id` und `gueltig_ab_s`; Werte oder tiefe Kopien
- Forbidden: Referenzen auf Zustandsobjekte; Zwischenspeichern einer Sicht aus dem `LesesichtRegister`
- Guardrail: Schreiben in die Rückgabe lässt die Prüfsumme unverändert

---

## Acceptance Criteria

*Aus `design/gdd/schiffe-und-reisen.md`:*

- [x] **AC-46** GIVEN H in Fahrt von Hafen 2 nach 3, `hin`, `t_start` T, 180 TEU, WHEN die Lesesicht gelesen wird, THEN enthält sie genau `quelle`, `besitzer`, `klasse`, `linie`, `zustand`, `ausscheidend`, `hafen`, `ziel_hafen` 3, `richtung` `hin`, `t_start` T, `t_ankunft` T + 20000, `ladung_teu` 180, dazu je Linie `schiffe_zugeteilt` und je Besitzer die Flotte je Klasse und `wartezeit_kai_s`; P und E bleiben unverändert, und die Protokolle der Doubles bleiben leer.
- [x] GIVEN eine gelesene Sicht, WHEN der Test in ihre Listen schreibt, THEN bleibt die Prüfsumme gleich, und eine zweite Lesung liefert die ursprünglichen Werte.
- [x] GIVEN Schiffe mit gesetztem `ausscheidend`, WHEN `schiffe_zugeteilt` der Linie gelesen wird, THEN zählen ausscheidende Schiffe nicht mit.

---

## Implementation Notes

- `ziel_hafen` ist der Hafen am Ende der laufenden Reise; bei nicht fahrenden Schiffen der aktuelle Hafen.
- Die Sicht für `wartezeit_kai_s` ruft die Lesefunktion aus Story 009 mit der Zeit des Snapshots.
- Die Sicht enthält keine Posten, nur `ladung_teu`.
- `zuteilung_vorschau` liegt bei Story 014 und kommt als Methode dieser Sicht an.

---

## Out of Scope

- Story 014: `zuteilung_vorschau`
- Epic `liniennetz`: Lesesicht `lage`
- Epic für Karte und Entscheidungs-Oberfläche: Darstellung

---

## Files

- `src/systeme/schiffe/schiffe_lesesicht.gd`
- `src/systeme/schiffe/zuteilung_ziel.gd`
- `tests/unit/schiffe/schiffe_lesesicht_test.gd`
- `tests/integration/schiffe/schiffe_vorschau_gegen_kommando_test.gd`
- geändert: `src/systeme/schiffe/schiffe_zuteilung.gd`, `src/systeme/schiffe/zuteilung_vorschau.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/schiffe/schiffe_lesesicht_test.gd` — must exist and pass

**Status**: [x] Created, 8 Tests grün (Unit) + 1 Integrationstest

---

## Dependencies

- Depends on: `story-009-wartezeit-zaehler.md`, `story-014-zuteilung-vorschau.md`; `production/epics/simulationskern/story-006-ports-kommando-lesesicht-strom-nachweis.md`, `production/epics/simulationskern/story-008-fachsystem-basis-und-modul-registrieren.md` (`Lesesicht`, `LesesichtRegister`)
- Unlocks: `story-028-zustandsuebergaenge-gesamt.md`; Epic `wirtschaft` (liest die Flotte je Klasse)
- Vermerk 2026-12-13 (technical-director): Die Abhängigkeit auf das ganze Epic `simulationskern` ist auf die Stories eingeengt, die diese Story fachlich braucht. Grund: `LesesichtPort` liefert Kern-Story 006, das Register Kern-Story 008. Die Epic-Kante hielt die Story bis zum Abschluss aller Kern-Stories bis 043 gesperrt.

---

## Completion Notes
**Completed**: 2026-12-14
**Criteria**: 3/3 passing (AC-46 `test_ac46_schiff_in_fahrt_traegt_alle_felder`; Schreibtest `test_schreiben_in_die_rueckgabe_aendert_nichts`; ausscheidend `test_ausscheidende_zaehlen_nicht_zu_schiffe_zugeteilt`). Dazu aus Story 014: AC-47 Teil 2 `test_vorschau_und_kommando_liefern_dieselben_schiffe_und_fruehste_ankunft`.
**Deviations**: Advisory: Die Sicht ist als `SchiffeLesesicht.aufbauen(...)` gebaut, aber noch nicht im `LesesichtRegister` eingehängt (kein Hook im Kern; ADR-0005-Nachtrag §3/§8 ist offen). Die Prüfsummen-Unveränderlichkeit ist mit Abschnitts-Bytes belegt, nicht über den Kern. Die Protokolle der Doubles (P, E) sind im Unit-Test nicht angeschlossen, weil die Sicht keinen Nachbarn kennt.
**Test Evidence**: `tests/unit/schiffe/schiffe_lesesicht_test.gd` (8 Tests), `tests/integration/schiffe/schiffe_vorschau_gegen_kommando_test.gd` (1 Test). Gesamtsuite 2736 Fälle, 0 Fehler, Exit 0.
**Reviewed by**: self, no independent review (Phasen von /code-review und /story-done gelesen und ausgeführt, kein Helper-Agent)

## Calls beyond the design
- Die Sicht hält eine private tiefe Kopie des Abschnitts (`kopieren()`); jede Rückgabe (`schiffe()`, `schiff()`, `flotte()`) ist neu. · `src/systeme/schiffe/schiffe_lesesicht.gd` · kept 2026-12-14
- `ziel_hafen` fahrender Schiffe folgt der Regel von `SchiffeAnkunft`; ohne Linie in der Liniennetz-Sicht ist er 0 (unbekannt). · kept 2026-12-14
- `flotte(besitzer)` zählt alle Zustände je Klasse, auch ausscheidende. · kept 2026-12-14
- Ziel- und Reiseregel steht einmal in `ZuteilungZiel`; `ZuteilungVorschau.FEHLER` entfällt (Marken `ZuteilungZiel.KEIN_ZIEL`, `FEHLER`). · kept 2026-12-14

## Nachtrag 2026-12-23: Zielhafen im echten Kern

**Befund:** Fahrende Schiffe lagen auf der Karte still neben dem Starthafen. `SchiffeSystem.lesesicht` baute die Sicht ohne Liniennetz (simulationskern/057), deshalb war `ziel_hafen` fahrender Schiffe im Snapshot immer 0, gegen AC-46. Die Tests der Karte und dieser Story übergeben die Liniennetz-Sicht oder den Zielhafen selbst und sahen das nicht.

**Behebung:** Die Sicht liest das Liniennetz über das Register des Verlaufs. Fragt das Liniennetz seinerseits nach den Schiffen, greift die vorhandene Zyklus-Sperre des Registers. Damit stimmt am Wendehafen auch `t_abfahrt` nach dem Takt der neuen Richtung.

**Kosten** (Desktop unter Last, keine Gerätemessung): eine Sicht meist 0,17 bis 0,25 ms statt 0,02 ms, höchstens 0,68 ms. Ein Fork über 7 Tage lag mit und ohne Behebung im selben Bereich (4,3 bis 8,1 s gegen 4,3 bis 6,9 s).

**Belege:** `schiffe_lesesicht_zielhafen_test.gd` (Snapshot und Fork) und `host_schiff_faehrt_test.gd` (echte Hauptszene: Rumpf rückt in acht Schritten nach der Formel `rumpf_ort` vor, mit Heckwelle), beide ohne die Behebung rot. Browser: Tipplauf-Teil `fahrt`, Uhr der Seite vorgestellt, `production/qa/evidence/karte-schiff-faehrt-*-2026-12-23.png` (start, nach 67 und nach 133 Minuten); Einstieg Schritt 3: `einstieg-schritt-3-fahrendes-schiff-2026-12-23.png`.
