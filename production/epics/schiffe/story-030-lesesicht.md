# Story 030: Lesesichten je Schiff, je Linie und je Besitzer

> **Epic**: Schiffe und Reisen
> **Status**: Ready
> **Layer**: Core
> **Type**: Logic
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: wird von /dev-story gesetzt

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

- [ ] **AC-46** GIVEN H in Fahrt von Hafen 2 nach 3, `hin`, `t_start` T, 180 TEU, WHEN die Lesesicht gelesen wird, THEN enthält sie genau `quelle`, `besitzer`, `klasse`, `linie`, `zustand`, `ausscheidend`, `hafen`, `ziel_hafen` 3, `richtung` `hin`, `t_start` T, `t_ankunft` T + 20000, `ladung_teu` 180, dazu je Linie `schiffe_zugeteilt` und je Besitzer die Flotte je Klasse und `wartezeit_kai_s`; P und E bleiben unverändert, und die Protokolle der Doubles bleiben leer.
- [ ] GIVEN eine gelesene Sicht, WHEN der Test in ihre Listen schreibt, THEN bleibt die Prüfsumme gleich, und eine zweite Lesung liefert die ursprünglichen Werte.
- [ ] GIVEN Schiffe mit gesetztem `ausscheidend`, WHEN `schiffe_zugeteilt` der Linie gelesen wird, THEN zählen ausscheidende Schiffe nicht mit.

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
- `tests/unit/schiffe/schiffe_lesesicht_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/schiffe/schiffe_lesesicht_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `story-009-wartezeit-zaehler.md`, `story-014-zuteilung-vorschau.md`; `production/epics/simulationskern/story-006-ports-kommando-lesesicht-strom-nachweis.md`, `production/epics/simulationskern/story-008-fachsystem-basis-und-modul-registrieren.md` (`Lesesicht`, `LesesichtRegister`)
- Unlocks: `story-028-zustandsuebergaenge-gesamt.md`; Epic `wirtschaft` (liest die Flotte je Klasse)
- Vermerk 2026-12-13 (technical-director): Die Abhängigkeit auf das ganze Epic `simulationskern` ist auf die Stories eingeengt, die diese Story fachlich braucht. Grund: `LesesichtPort` liefert Kern-Story 006, das Register Kern-Story 008. Die Epic-Kante hielt die Story bis zum Abschluss aller Kern-Stories bis 043 gesperrt.
