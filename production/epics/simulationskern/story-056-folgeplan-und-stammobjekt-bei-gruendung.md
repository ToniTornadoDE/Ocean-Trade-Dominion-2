# Story 056: Folgeplan nach Identität und Stammobjekt bei der Gründung

> **Epic**: Simulationskern
> **Status**: Complete
> **Layer**: Foundation
> **Type**: Logic
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-14 (abgeschlossen; angelegt durch technical-director, Entscheidung TD 2026-12-14 in ereignisse/007)

## Context

**GDD**: `design/gdd/simulationskern.md` (Regeln 7, 8, 16); `design/gdd/ereignisse.md` (Regeln 1, 3, 7, 8, 9; AC-8, AC-10)
**Requirement**: `TR-ereignisse-001`, `TR-ereignisse-003`, `TR-kern-005`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Angelegt am 2026-12-14 nach dem Befund von Bahn V zu ereignisse/007. Der Folgeplan aus Commit 04d1e4be (`Kern.ereignisplan_anmelden`, `EreignisLauf._folge_einreihen`, `src/kern/ereignis_lauf.gd` Z. 220–228) reiht nach einem Ereignis nur spätere Einträge gleicher Art **und** gleicher Quelle ein. Damit wird `ereignis_beginn` nach `ereignis_planen` nie eingereiht (ereignisse/007 AC-10, ereignisse/008), und bei mehreren offenen Einträgen mit Quelle W wird doppelt eingereiht; `EreignisWarteschlange.planen` weist Duplikate nicht ab. Außerdem hat `startzustand_anlegen` keinen Weg zu `Besitz` (ereignisse/007 AC-8).

**ADR Governing Implementation**: ADR-0005 §1 (Nachtrag 2026-12-14, vom Nutzer freigegeben am 2026-12-14); ADR-0001 Entscheidung 1 (Terminkalender-Lauf) und Entscheidung 7 (Gründung)
**ADR Decision Summary**: Folgeplan reiht nach Identität `(art, quelle, nummer)` ein, was noch nicht in der Schlange steht und später als das laufende Ereignis liegt; `Gruendung.stammobjekt_vergeben` vergibt Stammobjekte nur während `startzustand_anlegen` aus dem `Besitz` der neuen Welt.
**ADR Version**: 2026-12-14 (ADR-0005, Nachtrag offen)

**Engine**: Godot 4.7.2 | **Risk**: MEDIUM
**Engine Notes**: Keine Post-Cutoff-API; Ganzzahlen, `Dictionary` als Index.

**Control Manifest Rules (this layer)**:
- Required: Ganzzahlen; Fehler nur über FehlerPort; im Kern kein Node, Time, OS, Engine, JavaScriptBridge
- Guardrail: ein Ereignis überschreitet `c_max_us` nicht

---

## Acceptance Criteria

- [x] **AC-1** (Folgeplan nach Identität) Nach jedem Ereignis eines Systems im Folgeplan reiht `EreignisLauf` jeden Eintrag aus `geplante_ereignisse()` ein, der (a) mit seiner Identität `(art, quelle, nummer)` nicht in der Warteschlange steht, (b) nicht das laufende Ereignis ist und (c) einen Schlüssel größer als den des laufenden hat. Die Phase kommt je Art aus `ereignisphasen()` (der Lauf erhält die Tabelle vom Kern); fehlt sie, meldet der Kern `ereignisphase_fehlt` wie `_plan_einreihen`. Einträge, die (a), (b) oder (c) verletzen, entfallen ohne Fehlerzähler. **Abweichung zu (b)** (umgesetzt 2026-12-14): Eine Identitätssperre für das laufende Ereignis gibt es nicht. Das laufende Ereignis fällt über (c) weg (sein Schlüssel ist nicht größer als der laufende); ein späterer Eintrag derselben Identität wird eingereiht, weil Fracht seinen Folgetermin mit gleicher Art, Quelle und `nummer` 0 plant (`test_acb2_*`). Tests mit einem Testsystem:
  - Nach Ereignis X (Art `x`) erscheint ein später geplantes Ereignis der Art `y` derselben Quelle in der Schlange (heute nicht).
  - Zwei offene Einträge gleicher Art und Quelle W mit `nummer` 3 und 4: nach einem weiteren Ereignis steht jeder genau einmal in der Schlange (heute doppelt).
  - Ein Eintrag, der wegen der Höchstzahl je Sekunde verschoben wurde (`zeit` + 1 in der Schlange, alte Zeit in `geplante_ereignisse()`), wird nicht ein zweites Mal eingereiht.
  - Ein Eintrag mit Schlüssel kleiner oder gleich dem laufenden erhöht E nicht.
- [x] **AC-2** (Kosten und Gleichstand) Die Prüfung (a) ist kein Durchlauf der Schlange: `EreignisWarteschlange` führt einen Index der Identitäten, gepflegt in `planen`, `entnehmen`, `duplizieren` und beim Aufbau aus dem Abschnitt `kern` (Laden, `RegelWechsel.schlange_neu`), mit Abfrage `enthaelt(art, quelle, nummer) -> bool`. Kosten je Ereignis O(Länge von `geplante_ereignisse()`). Der Index geht nicht in Prüfsumme oder Abschnitt ein. Gleichstand: `test_acb2_*` in `tests/integration/fracht/fracht_kern_anbindung_test.gd` und der Golden Run (simulationskern/043) laufen unverändert grün; Fracht wird nicht geändert. Ein Fork-Test zeigt, dass der Index des Forks unabhängig vom Hauptverlauf ist.
- [x] **AC-3** (Stammobjekt bei der Gründung) `Gruendung.stammobjekt_vergeben(besitzer: int, bereich: int) -> int`. `GruendungAblauf` bindet sie nach dem Verwerfen der alten Welt und vor `_startzustand_anlegen` an den `Besitz` und den Fehlerzähler der neuen Welt und löst die Bindung nach den Hooks. Außerhalb liefert sie `Kennungen.KEINE_QUELLE` und erhöht E um 1. Tests: (i) Ein Testsystem ruft im Hook `stammobjekt_vergeben(0, 1)` und erhält `Kennungen` Besitzer 0, Laufnummer `BEREICH_BIT` + 0; danach zeigt `Kern.besitz().stammobjekt_vormerken(0, 1)` die nächste Nummer, und der Zählerstand steht im Abschnitt `kern` des ersten Platzes. (ii) Eine zweite Gründung vergibt wieder ab Laufnummer `BEREICH_BIT` + 0 (neuer `Besitz`). (iii) Ein Aufruf nach dem Hook liefert `KEINE_QUELLE` und E steigt um 1. Prüfen, ob die Methode in `kommando_dienst.gd` oder `Besitz` schon einen passenden Fehlerweg hat, und ihn nutzen.

---

## Implementation Notes

- Die Bedingung „gleiche Art und Quelle“ in `_folge_einreihen` entfällt ganz; der Vergleich `geplant.zeit > ereignis.zeit` wird durch (b) und (c) ersetzt, weil ein Eintrag aus der Vergangenheit in der laufenden Sekunde läuft.
- `_plan_einreihen` bei der Gründung bleibt; es darf ebenfalls über den Index laufen, muss aber nicht.
- Doc-Kommentare an `Kern.ereignisplan_anmelden`, `EreignisLauf` (Z. 77) und `_folge_einreihen` auf die neue Regel anpassen.
- Vertrag für planende Systeme (ADR-0005 §1, Nachtrag): `geplante_ereignisse()` liefert alle künftig geplanten Einträge des Systems; die Identität `(art, quelle, nummer)` ist je System eindeutig.

---

## Out of Scope

- Ereignisse-Seite (`geplante_ereignisse()` mit `nummer` = k, Weltplan anlegen): ereignisse/007 und 008
- Umplanen eines schon eingereihten Ereignisses über `geplante_ereignisse()`
- Einreihen nach Kommandos (der Folgeplan läuft nur nach Ereignissen)

---

## Files

- `src/kern/ereignis_lauf.gd`, `src/kern/ereignis_warteschlange.gd`, `src/kern/kern.gd`
- `src/kern/gruendung.gd`, `src/kern/gruendung_ablauf.gd`
- `tests/unit/simulationskern/simulationskern_folgeplan_test.gd`, `tests/integration/simulationskern/simulationskern_gruendung_stammobjekt_test.gd`

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: die beiden Testdateien oben, grün; dazu `fracht_kern_anbindung_test.gd` und Golden Run unverändert grün.

**Status**: [x] Tests grün (Gesamtsuite 2465 Fälle, Exit 0)

---

## Dependencies

- Depends on: `production/epics/simulationskern/story-016-ereignisschluessel-und-warteschlange.md`, `production/epics/simulationskern/story-042-welt-gruenden.md`, `production/epics/fracht/story-026-speichern-laden-und-fork.md` (AC-B2); Freigabe des Nachtrags zu ADR-0005 vom 2026-12-14
- Unlocks: `production/epics/ereignisse/story-007-weltplan-und-planen.md`, `production/epics/ereignisse/story-008-beginn-ende-und-aufraeumen.md`

---

## Completion Notes

**Completed**: 2026-12-14
**Criteria**: 3/3 passing (AC-1 bis AC-3 je durch Tests belegt, siehe Traceability unten)
**Deviations**: ADVISORY: Bedingung (b) ohne Identitätssperre, nur über (c); ADR-0005-Nachtrag und Story-Text gleicht der technical-director an. Der Nachtrag ist vom Nutzer am 2026-12-14 freigegeben (Commit bf90f709).
**Test Evidence**: `tests/unit/simulationskern/simulationskern_folgeplan_test.gd` (13 Fälle), `tests/integration/simulationskern/simulationskern_gruendung_stammobjekt_test.gd` (4 Fälle); `test_acb2_*` und Golden Run unverändert grün; Gesamtsuite grün.
**Reviewed by**: self, no independent review (kein Agent-Start möglich; /code-review als Selbstprüfung: Verdict APPROVED WITH SUGGESTIONS)
**Run result**: N/A — Logic-Story ohne beobachtbare Oberfläche.

Traceability: AC-1 `simulationskern_folgeplan_test.gd::test_ac1_*`; AC-2 `::test_ac2_*` plus `fracht_kern_anbindung_test.gd::test_acb2_*`; AC-3 `simulationskern_gruendung_stammobjekt_test.gd::test_ac3_*`.

Umsetzung: `EreignisWarteschlange.enthaelt` mit Index (Anzahl je Identität); `EreignisLauf.phasen_setzen` und neues `_folge_einreihen`; `Kern` bindet Phasen und Melder `ereignisphase_fehlt`; `Gruendung.stammobjekt_vergeben/binden/loesen`; `GruendungAblauf.welt_bindung_setzen`.

Review-Vorschläge (nicht umgesetzt): `Besitz.stammobjekt_vergeben` bei ungültigem Besitzer meldet über denselben Zähler; ein Test für `ereignisphase_fehlt` über den echten Kern (Melder, nicht nur Lauf) fehlt.

## Calls beyond the design
- Fork-Lauf erbt die Phasentabelle, nicht den Melder; fehlende Phase zählt E des Forks (`src/kern/ereignis_lauf.gd`) · kept 2026-12-14
- `Gruendung.loesen()` löst nur den `Besitz`, der Fehlerzähler bleibt, damit ein Aufruf nach dem Hook E erhöht (`src/kern/gruendung.gd`) · kept 2026-12-14
- Index zählt Anzahl je Identität, weil `planen` Duplikate nicht abweist (`src/kern/ereignis_warteschlange.gd`) · kept 2026-12-14
- Eintrag ohne Phase in `ereignisphasen()` wird nicht eingereiht und über `ereignisphase_fehlt` gemeldet (`src/kern/kern.gd`) · kept 2026-12-14

### Unabhängiges Review Sprint 17, Teil A (2026-12-14): APPROVED WITH SUGGESTIONS, Status Complete bleibt
- Index `(quelle << 32) + nummer` ist ganzzahlig und kollisionsfrei (quelle <= 2^31-1, nummer <= 2^32-1); er wird in `planen`, `entnehmen`, `duplizieren` gepflegt, Laden und `RegelWechsel` laufen über `planen`. Nicht in Prüfsumme oder Abschnitt. Determinismus: nur Nachschlagen, keine Iteration über Dictionary.
- ADVISORY: `ereignisphase_fehlt` ist nur im Lauf mit Stub-Melder getestet, nicht über den echten Kern (`Kern._phase_fehlt_melden`, `kern.gd` Z. 439). AC-1 sagt "meldet der Kern". Test über den echten Kern nachziehen.
- ADVISORY: `Gruendung.stammobjekt_vergeben` und der Fork-Lauf erhöhen E direkt am Zähler statt über den FehlerPort (kein erster Fehler vermerkt).

### Nachtrag Sprint 18, Lane K (2026-12-14): beide Review-Vorschläge als Tests nachgezogen
- S18-02 (AC-1, echter Kern): `tests/unit/simulationskern/simulationskern_folgeplan_kern_test.gd::test_ac1_echter_kern_meldet_ereignisphase_fehlt_ueber_den_fehlerport`. Angemeldetes System plant nach einem Ereignis eine Art ohne Phase: E = 1, `fehler_port().erste_art()` = `ereignisphase_fehlt`, `erster_schluessel()` = Quelle, Schlange leer.
- S18-03 (AC-3, Fehlerweg): `tests/integration/simulationskern/simulationskern_gruendung_stammobjekt_test.gd::test_ac3_ungueltiger_besitzer_im_hook_liefert_keine_quelle_und_erhoeht_e_um_1`. Besitzer -1 im Hook: `KEINE_QUELLE`, E = 1, Laufnummer unverändert.
- Prüfung gegen ADR-0001/ADR-0005: kein Verstoß. ADR-0005 §13 verlangt nur, dass E zählt; der FehlerPort umhüllt denselben Zähler, E ist gleich. `Besitz.stammobjekt_vergeben` und `KommandoDienst` nehmen schon einen `Fehlerzaehler`, ebenso der Fork-Lauf (`EreignisLauf` kennt nur den Zähler). Offen bleibt nur, dass die erste Fehlerart in diesen Wegen nicht vermerkt wird (Verwaltungsdatum, nicht in der Prüfsumme). `src/` unverändert; wer die Fehlerart vermerken will, braucht den Port in `Gruendung.binden` und im Fork-Lauf (eigene Entscheidung des technical-director).
