# Story 067: Laden baut das Nachweis-Fenster wieder auf, und ein Öffnen beendet es an der Zielzeit

> **Epic**: Simulationskern
> **Status**: Complete
> **Layer**: Foundation
> **Type**: Integration
> **Estimate**: M (etwa 1 Tag)
> **Manifest Version**: 2026-12-16
> **Last Updated**: 2026-12-19 (umgesetzt, In Review; angelegt 2026-12-16 angelegt durch technical-director nach Nutzerfreigabe Variante A „Abschnitt `fenster` v2“; Befund B11 und B11-F, Einordnung `production/sprints/sprint-021-td-fensterzustand.md`)

## Context

**GDD**: `design/gdd/simulationskern.md` (Besuch und Fenster, Regel 17, Zustände Laden und Nachholen, Regel 26)
**Requirement**: `TR-kern-012`, `TR-kern-006`, `TR-spielstand-008`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Befund B11 (Fenster) aus simulationskern/065: Nach einem Laden mit Öffnen öffnet kein Fenster mit der Zielzeit. Der Kern legt bei jedem Laden ein neues, geschlossenes `Fenster` an; den Fensterzustand (`t_z`, `max_s`, letzter Eingriff, `t_ende`) sichert er nicht im Platz, `_fenster_abschnitt_anhaengen` sichert nur die opaken Fensterdaten des Nachweises. Dazu Befund B11-F: `ZwischenstandAblauf.wiedergeben` hat in `src/` keinen Aufrufer; die Journal-Wiedergabe in Schritt 11 (`JournalWiedergabe.anwenden`, `RegelWechsel.journal_anwenden`) wertet die Marke `zwischenstand_hier` nicht aus. Steht der erste Eingriff eines Besuchs nur im Journal hinter `log_ende`, entsteht das Fenster auf keinem Ladeweg. Außerdem läuft `_laden_oeffnen_feststellen` heute in Schritt 7, also vor der Wiedergabe.

**ADR Governing Implementation**: ADR-0001 Entscheidung 3 (Absatz „Fensterzustand im Platz“, Nachtrag 2026-12-16; „Bestätigte Zielzeit“, „Erster Eingriff eines Besuchs“); ADR-0002 §8 (Abschnitt `fenster`, Version 2, Nachtrag 2026-12-16) und §9 Schritte 7 und 11 (Nachtrag 2026-12-16)
**ADR Decision Summary**: Der Kern sichert den Fensterzustand im eigenen Abschnitt `fenster` Version 2 als `{kern: [t_z, max_s, letzter_eingriff_s, t_ende], nachweis: <Fensterdaten>}`; ohne offenes Fenster ist `kern` leer. Der Abschnitt zählt nicht zur Prüfsumme; die Migration 1 → 2 packt den alten Wert nur ein. Beim Laden baut der Kern das Fenster in Schritt 7 auf, die Wiedergabe in Schritt 11 wertet die Marke `zwischenstand_hier` aus wie live, danach folgen `zielzeit_uebernehmen`, `Besuch.oeffnen_feststellen`, `Fenster.oeffnen` und erst dann die erste Abfrage der Grenze.
**ADR Version**: 2026-12-13 (ADR-0001, Last Verified; Nachtrag 2026-12-16); 2026-12-16 (ADR-0002, Last Verified; Nachtrag 2026-12-16)

**Engine**: Godot 4.7.2 | **Risk**: MEDIUM
**Engine Notes**: Keine Post-Cutoff-API; headless. Risiko MEDIUM wegen der Ladereihenfolge und des Abschnittsformats, nicht wegen der Engine.

---

## Acceptance Criteria

- [ ] **AC-1 Platz-Weg.** Ein Platz, gesichert mit offenem Fenster (`t_z`, `max_s`, letzter Eingriff, ohne festes Ende), trägt den Abschnitt `fenster` Version 2 mit diesen vier Werten im Eintrag `kern`. Nach einem Kaltstart mit leerer Verwaltung geladen, gilt `Fenster.ist_offen()`, und `t_z()`, `max_s()` und `grenze_s()` sind gleich wie vor dem Sichern. Der letzte Eingriff ist ebenfalls gleich, beobachtet über ein Öffnen knapp unter und knapp über `fenster_min_s`. Ein Platz mit geschlossenem Fenster trägt `kern: []` und lädt mit geschlossenem Fenster.
- [ ] **AC-2 Journal-Weg (B11-F).** Steht der erste Eingriff eines Besuchs nur im Journal hinter `log_ende`, legt die Wiedergabe in Schritt 11 den Zwischenstand und das Fenster an wie live: `zwischenstand_angelegt` und das Fenster mit dem Wert der Marke, nicht mit dem aktuellen Klasse-B-Wert. Bei geänderten Regeldaten entfällt die Neuanlage (Story 041). Ein Fenster aus dem Platz schließt ein Journal-Eingriff eines späteren Besuchs (Form (b)), genau wie live. Die Wiedergabe fragt `naechste_grenze_s()` nicht. Der Beleg läuft über `Kern.laden_starten`, nicht über `ZwischenstandAblauf` direkt.
- [ ] **AC-3 Reihenfolge und Wirkung.** Nach einem Laden mit `uhr − zuletzt_aktiv ≥ besuch_pause_s` und offenem Fenster läuft genau diese Folge: Wiedergabe, `zielzeit_uebernehmen`, `Besuch.oeffnen_feststellen`, `Fenster.oeffnen(zielzeit)`, erste Abfrage `naechste_grenze_s()`. Liegt die Zielzeit mindestens `fenster_min_s` nach dem letzten Eingriff, endet das Fenster an `min(zielzeit, grenze_s)`. Die Zielzeit geht über `JournalFrist.klein_schreiben`, und erst nach der Bestätigung erhält der Nachweis `zielzeit_bestaetigt` genau einmal. Setzt derselbe Besuch fort, geschieht nichts (065 AC-3 bleibt gültig).
- [ ] **AC-4 Mehrfacher Kaltstart.** Ablauf: Laden, ohne neuen Eingriff sichern, ein zweites Mal laden (zwei Kaltstarts innerhalb desselben offenen Fensters). Der zweite Platz trägt im Eintrag `fenster.kern` dieselben vier Werte wie der erste. Danach ist das Fenster weiter offen und hat dieselben Werte wie in AC-1. `log_beginn` folgt unverändert der heutigen Formel.
- [ ] **AC-5 Prüfsumme und Altbestand.** Die Prüfsumme ist mit und ohne Fensteraufbau gleich, und keine Golden-Prüfsumme ändert sich (`fenster` zählt nicht, ADR-0001: „Kein Aufruf ändert Simulationszustand oder Prüfsumme“). Ein Platz mit `fenster` Version 1 oder ohne Abschnitt lädt über die Migration 1 → 2 ohne Fehler mit geschlossenem Fenster wie heute; die Migration packt nur ein. Ein Abschnitt `fenster` mit Version 3 ergibt „Bitte aktualisieren“. Der Test aus 065 „geschlossen, kein zweites Öffnen“ ist auf das neue Verhalten umgestellt und im Completion-Abschnitt genannt. Die Gesamtsuite ist grün.

Grenzfall, ausdrücklich ausgenommen: Ein Fenster mit verdrängtem Zwischenstand (dritter Zwischenstand) erhält nach dem Laden keinen Kontrollverlauf. Seine Aufträge enden mit `zwischenstand_fehlt` wie heute (AC-B15).

---

## Implementation Notes

- `Kern.FENSTER_VERSION` wird 2. `_fenster_abschnitt_anhaengen` schreibt `{kern: …, nachweis: fensterdaten_lesen()}`; die Fensterdaten des Nachweises bleiben für den Kern opak, er liest darin nichts.
- `AbschnittMigration._fenster` erhält den Schritt 1 → 2: `{kern: [], nachweis: <Wert der Version 1>}`. Keine Ableitung aus Log oder `klein`.
- Schritt 11: Die Wiedergabe in `Kern._nachholen_beginnen` muss die Marke `zwischenstand_hier` (`ZwischenstandAblauf.NUTZ_MARKE`) auswerten, über `ZwischenstandAblauf.wiedergeben` oder eine gleichwertige Stelle in `JournalWiedergabe` bzw. `RegelWechsel`. Die Wiedergabe fragt die Grenze nicht.
- **Offener Punkt zur Reihenfolge (TD, 2026-12-16):** `JournalWiedergabe.anwenden` reiht die Journal-Kommandos heute nur ein (`EreignisLauf.kommando_einreihen`); sie wirken erst im Nachholen an ihrem Zeitstempel. „Nach der Wiedergabe“ in ADR-0001 Entscheidung 3 meint den Abschluss des Einreihens bzw. der Auswertung der Marken, nicht das Ende des Nachholens. Vor der Umsetzung klären und im Completion-Abschnitt festhalten: (a) wo die Marke ausgewertet wird, wenn das markierte Kommando erst im Nachholen wirkt; (b) dass ein aus dem Platz aufgebautes Fenster sein Ende Form (a) (`t_z + max_s`) im Nachholen nicht verpasst, weil die erste Abfrage der Grenze erst nach `Fenster.oeffnen` kommt. Weicht die Umsetzung vom ADR-Wortlaut ab, hält die Story an und meldet an technical-director.
- `_laden_oeffnen_feststellen` wandert hinter die Wiedergabe; der Kommentar „VORLÄUFIG ohne Wirkung“ aus 065 entfällt.
- Story 028 „Fall 2“ zusätzlich über `Kern.laden_starten` belegen, wenn der Aufwand klein bleibt; sonst im Completion-Abschnitt als offen nennen.
- `tests/support/**` gehört in Sprint 21 Bahn E. Die Story schreibt dort nicht; braucht sie einen Helfer, liegt er in der Testdatei selbst oder sie hält an und meldet.

---

## Out of Scope

- Ableitung des Fensterzustands aus Marke und Log oder eine Änderung der `log_beginn`-Regel (in der TD-Einordnung §4 „Variante A“ genannt, nicht gewählt)
- Fensterzustand im Abschnitt `kern` (Prüfsummen-Folgen)
- Kontrollverlauf für einen verdrängten Zwischenstand
- Änderungen an `design/` und `docs/`; das Control Manifest zieht technical-director nach

---

## Files

- `src/kern/kern.gd` (Ladepfad, `_fenster_abschnitt_anhaengen`, `FENSTER_VERSION`, Reihenfolge `_laden_oeffnen_feststellen`), `src/kern/fenster.gd` (Aufbau aus dem Eintrag `kern`, Lesen für das Sichern), Wiedergabe in `src/kern/journal_wiedergabe.gd` bzw. `src/kern/zwischenstand_ablauf.gd`
- `src/spielstand/abschnitt_migration.gd` (Migration 1 → 2)
- Bestandstests, die `fenster` bzw. `FENSTER_VERSION` berühren und mit Version 2 nachzuziehen sind, falls sie Version 1 oder „Version 2 = Bitte aktualisieren“ festschreiben: `tests/unit/spielstand/spielstand_platz_versionen_test.gd`, `tests/integration/spielstand/spielstand_ersetzen_scheitert_test.gd`, `tests/integration/spielstand/spielstand_abschnitt_kern_test.gd`
- `tests/integration/simulationskern/simulationskern_laden_fenster_test.gd` (neu)
- `tests/unit/simulationskern/simulationskern_laden_oeffnen_test.gd` (Fall „geschlossen, kein zweites Öffnen“ umstellen)

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/simulationskern/simulationskern_laden_fenster_test.gd` — must exist and pass

**Status**: [x] Erstellt und grün: `tests/integration/simulationskern/simulationskern_laden_fenster_test.gd` (11 Tests) und `simulationskern_laden_fenster_echt_test.gd` (1 Test, echte Fachsysteme), je 0 Fehler

---

## Completion Notes (2026-12-19)

**Umsetzung.** `Kern.FENSTER_VERSION` = 2. `Fenster.zustand_lesen()` / `zustand_setzen()` tragen `[t_z, max_s, letzter_eingriff_s, t_ende]`. `_fenster_abschnitt_anhaengen` schreibt `{kern, nachweis}`. `LadeStand.fenster_kern` ist neu; `Spielstand.lade_stand_bauen` teilt den Abschnitt (`kern` -> `fenster_kern`, `nachweis` -> `fensterdaten`). Migration 1 -> 2 packt nur ein. Schritt 7 baut das Fenster aus `fenster_kern` auf (nicht bei geänderten Regeldaten). Schritt 11 ruft `ZwischenstandAblauf.wiedergeben` (neuer Parameter `loeschen_ab`); danach `_laden_nach_wiedergabe`: `zielzeit_uebernehmen`, `Besuch.oeffnen_feststellen`, `Fenster.oeffnen`. `_laden_oeffnen_feststellen` läuft nicht mehr in Schritt 7; der Kommentar „VORLÄUFIG“ entfällt.

**Offene Frage „wo wird die Marke ausgewertet“ (Entscheidung).** Empfehlung (a): in `ZwischenstandAblauf.wiedergeben`, gerufen aus `Kern._nachholen_beginnen` (Schritt 11), nicht erst im Nachholen. Grund: ADR-0002 §9 Schritt 11 verlangt Zwischenstand und Fenster „unmittelbar vor dem markierten Eintrag“ und `Fenster.oeffnen` „nach der Wiedergabe“, „erst dann“ Grenze und Nachholen. Der Fork des Zwischenstands braucht den Zustand an `t_z`; deshalb läuft `wiedergeben` den Lauf bis zum Zeitstempel der Marke (wie live). (b) Form (a) wird nicht verpasst: Das Fenster steht ab Schritt 7, `Fenster.oeffnen` kommt vor jeder Grenzfrage, und `Nachholen` liest `fenster_grenze_s` (festes Ende, sonst `t_z + max_s`). Keine Abweichung vom ADR-Wortlaut.

**Bei geänderten Regeldaten** bleibt das Fenster aus dem Platz geschlossen und `RegelWechsel.journal_anwenden` gilt unverändert (Neuanlage entfällt, Story 041; Nachweis ist zurückgesetzt).

**Test „geschlossen, kein zweites Öffnen“ (065, `simulationskern_laden_oeffnen_test.gd`).** Bleibt unverändert grün, weil dort kein Fensterzustand im Stand steht (Fenster geschlossen, ein Aufruf von `oeffnen`). Das neue Verhalten belegt `simulationskern_laden_fenster_test.gd` (AC-3). Bestandstests angepasst auf Version 2: `simulationskern_kern_teil_c_test.gd`, `simulationskern_kern_zusammenfuehrung_d_test.gd`.

**Beleg je AC.** AC-1: `test_ac1_platz_traegt_fensterzustand...`, `test_ac1_geschlossenes_fenster...`. AC-2: `test_ac2_journal_marke...`, `test_ac2_journal_eingriff_eines_spaeteren_besuchs...`. AC-3: `test_ac3_oeffnen_beendet...`, `test_ac3_setzt_derselbe_besuch_fort...`. AC-4: `test_ac4_zweiter_kaltstart...`. AC-5: `test_ac5_pruefsumme...`, Migration in `teil_c` (`test_fenster_migration_1_nach_2...`, Version 3 = Bitte aktualisieren, Version 2 ohne `kern` scheitert).

**Review-Nachbesserung (2026-12-19).**
- BLOCKING behoben: `ZwischenstandAblauf.wiedergeben` beendet ein offenes Fenster (auch eines aus dem Platz) vor einer Marke an dessen Grenze wie `rechnen_bis` (Form a, Log-Index -1). Test erst rot (`fensterenden` war `[[t, 0]]`), dann grün: `test_ac2_fenster_aus_dem_platz_endet_an_der_grenze_vor_einer_spaeteren_marke`.
- Reihenfolge-Assertion im AC-3-Test ist jetzt eindeutig (`ereignisse == [zielzeit]`, keine Grenzfrage beim Laden).
- Ein unlesbarer Eintrag `kern` ist Ladegrund `fenster_unlesbar` (`Fenster.zustand_gueltig`, geprüft in `_stand_pruefen`, vor jeder Änderung); getestet mit vier kaputten Formen.
- Platz-Roundtrip (`PlatzFormat.bauen`, Adapter, Pipeline, `lade_stand_bauen`, Laden): Der Decoder liefert ganze Zahlen (`TYPE_INT`); keine Normalisierung nötig. Test `test_ac1_platz_roundtrip_...`.
- Fork mit echten Systemen: `simulationskern_laden_fenster_echt_test.gd` (EchterKernAufbau) belegt den Journal-Weg: Zwischenstand, Fenster und Prüfsumme nach Laden gleich dem Live-Eingriff. Der Platz-Weg (Fenster aus dem Platz) läuft nur mit den Testsystemen; der Fork kommt dort nicht vor, weil das Fenster ohne Fork aufgebaut wird.

**Weitere Änderungen mit Quelle.**
- Fixture `tests/fixtures/simulationskern/kern_regeln.json`: `nachweis_vorlauf_us` 2000 -> 2000000 (GDD simulationskern.md um Z. 498, ADR-0001; Produktionswert `assets/data/regeldaten/kern_klasse_b.json`). Kein Test schrieb den alten Wert fest.
- Außerhalb von `src/kern`: `src/spielstand/abschnitt_migration.gd` (Migration 1 -> 2, `_fenster`) und `src/spielstand/spielstand.gd` (`lade_stand_bauen` teilt den Abschnitt in `fenster_kern` und `fensterdaten`).

**Abweichungen und offene Punkte.**
- Story 028 „Fall 2“ über `Kern.laden_starten` nicht zusätzlich belegt (offen).
- Gesamtsuite nicht gelaufen (Koordinator). Verzeichnisläufe tests/{integration,unit}/simulationskern und tests/{unit,integration}/spielstand: keine Fehler.
- Kein /code-review und kein /story-done ausgeführt (Rundenlimit); Status daher In Review.


---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Dependencies

- Depends on: `production/epics/simulationskern/story-065-laden-mit-oeffnen-stellt-besuch-fest.md` (In Review, AC-2 umformuliert am 2026-12-16; Wirkung hier), ADR-Nachträge ADR-0001 und ADR-0002 vom 2026-12-16 (freigegeben)
- Unlocks: keine

- **Abschluss (Koordinator, 2026-12-19):** Unabhängiges Review mit einem BLOCKING (Fenstergrenze vor späterer Journal-Marke), behoben und mit rot-grün-Test belegt. Gesamtsuite 3413 Testfälle grün, Exit-Code 0.
