# Story 063: Geplante Zeit eines verschobenen Eintrags festhalten (Spike)

> **Epic**: Simulationskern
> **Status**: Complete
> **Layer**: Foundation
> **Type**: Logic
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-16 (Umsetzung Bahn K, In Review; angelegt durch producer, Planung Sprint 21; Grundlage ADR-0005 Nachtrag 2026-12-16 zu §1 und §7, offene Frage 1)

## Context

**GDD**: `design/gdd/simulationskern.md` (Regeln 6 bis 10, Ereigniswarteschlange)
**Requirement**: `TR-kern-002`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Der ADR-0005-Nachtrag vom 2026-12-16 verlangt eine Testbau-Diagnose `folgeplan_verlegung_verworfen`, die eine Verschiebung durch `ereignisse_je_sekunde_max` nicht als Abweichung zählt. Heute überschreibt `EreignisLauf._nach_naechster_sekunde_verschieben` (`src/kern/ereignis_lauf.gd`) die Zeit des Eintrags (`ereignis.zeit = sekunde + 1`). Danach kennt der Kern die ursprünglich geplante Zeit nicht mehr; eine Diagnose würde jeden verschobenen Eintrag fälschlich melden (`production/sprints/sprint-020-adr-entwuerfe.md`, Nachtrag 2, offene Frage 1). Der Fix `bd63a55e` hat das nur in Wirtschaft gelöst (veraltet ist ein Stichtag erst vor `stichtag_s`), nicht im Kern.

Der Spike klärt, wie der Kern die geplante Zeit festhält, und baut den kleinsten Weg, der Prüfsumme, Spielstand und Log nicht berührt.

**ADR Governing Implementation**: ADR-0005 §1 (Nachtrag 2026-12-16 „Verlegen eines Termins“, vom Nutzer freigegeben am 2026-12-16, `3a2956ea`); ADR-0001 (Warteschlange, Determinismus)
**ADR Decision Summary**: Ein Eintrag, der später als geplant eintrifft, gilt nicht deshalb als veraltet, weil der Kern ihn wegen `ereignisse_je_sekunde_max` in eine spätere Sekunde verschiebt. Die Diagnose ändert weder E noch Prüfsumme noch Schlange; Spieler- und Messbau prüfen nicht und haben keine Kosten.
**ADR Version**: 2026-12-11 (ADR-0005, Last Verified; Nachtrag 2026-12-16)

**Engine**: Godot 4.7.2 | **Risk**: LOW
**Engine Notes**: Keine Post-Cutoff-API.

---

## Acceptance Criteria

- [x] **AC-1** Entscheidung im Completion-Abschnitt: Wo hält der Kern die geplante Zeit eines Eintrags (eigenes Feld am `Ereignis`, Vermerk in der Schlange oder anderer Weg)? Mit Begründung und den verworfenen Wegen.
- [x] **AC-2** Nach einer Verschiebung durch `ereignisse_je_sekunde_max` liefert der Kern für den Eintrag die ursprünglich geplante Zeit; ohne Verschiebung ist sie gleich `ereignis.zeit`. Unit-Test mit Höchstzahl 1 und zwei Einträgen in derselben Sekunde.
- [x] **AC-3** Die geplante Zeit geht nicht in Prüfsumme, Spielstand, Log und Schlüsselvergleich ein: Prüfsumme und Golden Run sind unverändert, die Gesamtsuite ist grün.
- [x] **AC-4** Fork-Kopie und Laden: Eine Kopie der Schlange trägt die geplante Zeit mit; nach dem Laden (Schlange aus dem Zustand neu gebaut) gilt die geplante Zeit gleich der gespeicherten Zeit. Die Abweichung ist im Completion-Abschnitt genannt, falls sie für simulationskern/064 eine Rolle spielt.

---

## Implementation Notes

- Nur Kern: `src/kern/ereignis_lauf.gd`, gegebenenfalls `src/kern/ereignis.gd` oder die Warteschlange. Fachsysteme nicht anfassen.
- Ein zusätzliches Feld muss in Fork-Kopien mitlaufen (`KernFork`), darf aber nicht serialisiert werden.

---

## Out of Scope

- Die Diagnose selbst: simulationskern/064
- Änderungen an Fachsystemen; Änderungen an `design/` und `docs/`

---

## Files

- `src/kern/ereignis_lauf.gd`, `src/kern/ereignis.gd` (falls dort das Feld liegt)
- `src/kern/ereignis_warteschlange.gd` (Feld beim Kopieren mitnehmen)
- `tests/unit/simulationskern/simulationskern_geplante_zeit_test.gd` (neu)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/simulationskern/simulationskern_geplante_zeit_test.gd` — must exist and pass

**Status**: [x] `simulationskern_geplante_zeit_test.gd`, 8 Fälle, grün

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Dependencies

- Depends on: `production/epics/simulationskern/story-016-ereignisschluessel-und-warteschlange.md`, `production/epics/simulationskern/story-058-folgeplan-nach-kommandos-und-ueber-systemgrenzen.md` (beide Complete)
- Unlocks: `production/epics/simulationskern/story-064-diagnose-folgeplan-verlegung-verworfen.md`

---

## Completion Notes

**AC-1 Entscheidung.** Neues Feld `Ereignis.geplant_s` (Konstanten `NICHT_VERSCHOBEN` = −1, `GEPLANT_UNBEKANNT` = −2), Leser `geplante_zeit()` (liefert `zeit`, solange nie verschoben) und `geplante_zeit_bekannt()`. `EreignisLauf._nach_naechster_sekunde_verschieben` setzt das Feld bei der ersten Verschiebung auf die alte `zeit` und lässt es bei weiteren Verschiebungen stehen (bleibt die erste geplante Zeit). `EreignisWarteschlange.ereignis_kopieren` nimmt es mit (Fork, `eintraege_kopieren`, Regelwechsel). Das Fachsystem sieht den Eintrag in `ereignis_behandeln(ereignis)` und kann `ereignis.geplante_zeit()` lesen; 064 braucht keine Schnittstelle am Kern.
Warum: kleinster Weg, keine Speicherung, kein Eingriff in Schlüssel, Index, Prüfsumme. Der Abschnitt `kern` schreibt Ereignisse feldweise (`KernAbschnitt.schreiben`: Phase, zeit, art, quelle, nummer, werte), das neue Feld steht dort nicht. Version, Prüfsumme und Golden-Referenzen von `kern` bleiben unverändert; kein Anlass zum Anhalten.
Verworfen: (a) Vermerk in der Schlange (Dictionary Identität auf geplante Zeit): zweite Struktur, die bei Entnehmen, Kopieren und Regelwechsel synchron gehalten werden müsste. (b) Geplante Zeit in den Abschnitt `kern` aufnehmen: ändert Version, Prüfsumme, Golden. (c) Das Fachsystem rekonstruiert aus eigenem Plan: Wirtschaft kann das (Fix bd63a55e), der Kern liefert es sonst nicht, und die Diagnose soll systemunabhängig sein.

**AC-4 Abweichung für 064 (nach Review korrigiert).** Der Abschnitt `kern` speichert die geplante Zeit nicht. Deshalb trägt jeder Eintrag, den `KernAbschnitt.lesen` neu baut, `geplant_s = GEPLANT_UNBEKANNT` und `geplante_zeit_bekannt()` ist falsch. Die erste Fassung (geplante Zeit = gespeicherte Zeit) hätte nach jedem Laden einen Fehlalarm `folgeplan_verlegung_verworfen` für einen nur verschobenen Eintrag erlaubt, den ADR-0005 §1 (Nachtrag B4) ausschließt. Wege: Kopie (Fork, `eintraege_kopieren`, `RegelWechsel.schlange_neu`) behält den Wert; Neubau aus dem Speicher = unbekannt; ein geladener Eintrag bleibt auch nach erneuter Verschiebung unbekannt.
**Implementation-Hinweis für 064:** Einträge mit `geplante_zeit_bekannt() == false` auslassen. Folge: Nach dem Laden ist ein verpasster Fall möglich, ein Fehlalarm nicht. `geplante_zeit()` ist nur Diagnose und darf nie in Spiellogik, Kommando-Auswahl oder Zustandsänderung eingehen.

**Nachweis.** AC-2: `test_ac2_hoechstzahl_1_...`, `test_ac2_mehrfache_verschiebung_...`, `test_ac2_ohne_verschiebung_...`. AC-3: `test_ac3_geplante_zeit_aendert_den_abschnitt_kern_nicht` (Abschnittswerte und daraus gebildete Prüfsumme mit und ohne Verschiebungsvermerk gleich, sechs Felder je Eintrag). `KernFork.zustand_pruefsumme` enthält die Warteschlange nicht, deshalb wurde die Prüfsumme über den Abschnitt `kern` verglichen, nicht über den Fork plus Gesamtsuite. AC-4: `test_ac4_kopie_...`, `test_ac4_nach_dem_laden_ist_die_geplante_zeit_unbekannt`, `test_ac4_geladener_eintrag_bleibt_nach_erneuter_verschiebung_unbekannt`, `test_ac4_regelwechsel_behaelt_die_geplante_zeit`. Mutationsprobe: Feld nicht setzen bzw. beim Kopieren weglassen lässt AC-2 bzw. AC-4 scheitern.
