# Story 028: Integration: Regeldaten geändert ergibt „Regeln geändert“

> **Epic**: Nachweis
> **Status**: Complete
> **Layer**: Feature
> **Type**: Integration
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-19
> **Last Updated**: 2026-12-20 (Fix im Nachweis, Tests grün)

## Context

**GDD**: `design/gdd/nachweis.md` (Regel 12; Edge Case „Regeldaten zwischen Zwischenstand und Rechnung geändert“; AC-59 erster Satz)
**Requirement**: `TR-nachweis-009` (Grund „Regeln geändert“)
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Hat ein Spielstand eine andere `regeldaten_version` als der Build, verwirft der Lader Zwischenstände und offene Aufträge; der Kern meldet jeden mit `kontrolle_nicht_ermittelt(…, regeldaten_geaendert)` (simulationskern/041). Diese Story prüft mit echtem Kern, dass der Nachweis daraus „nicht ermittelt (Regeln geändert)“ macht. Der Gegenfall (Klasse-B-Änderung verwirft nichts) liegt in Story 004.

**ADR Governing Implementation**: ADR-0006: Prognose- und Nachweis-Pipeline (§3 „Regeldaten-Wechsel (W15)“); ADR-0002: Spielstand und Speicher-Port (§9 Ladefolge); ADR-0004: Regeldaten (Abdruck und `regeldaten_version`)
**ADR Decision Summary**: Bei anderer `regeldaten_version` verwirft der Lader Zwischenstände und offene Aufträge; der Kern meldet jeden verworfenen Auftrag nach `zuruecksetzen` mit Grund „Regeldaten geändert“. Ein Versionssprung kostet höchstens die offenen Nachweise von 2 Fenstern.
**ADR Version**: 2026-12-11 (ADR-0006); 2026-12-16 (ADR-0002); 2026-11-23 (ADR-0004)

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Headless mit Fake-Speicher und zwei Regeldaten-Ständen.

**Control Manifest Rules (Feature)**:
- Required: Bei Regeldaten-Wechsel verwirft der Lader Zwischenstände und offene Aufträge; Ergebnis „nicht ermittelt“ mit Grund „Regeldaten geändert“ (ADR-0006 §3).

---

## Acceptance Criteria

*Aus `design/gdd/nachweis.md` (AC-59), auf diese Story zugeschnitten:*

- [ ] **AC-1 Regeln geändert (GDD AC-59, erster Satz).** GIVEN E1 und eine Änderung der Klasse-A-Regeldaten zwischen Zwischenstand und Rechnung, WHEN der Spielstand geladen wird und der Nachweis fertig wird, THEN lautet E1 „nicht ermittelt“ mit Grund „Regeln geändert“, ohne Stufe und Betrag, und das Fenster wird freigegeben.
- [ ] **AC-2 Fertige Fenster bleiben.** GIVEN ein schon freigegebenes Fenster im selben Spielstand, THEN behält es nach dem Laden mit geänderten Regeldaten alle Ergebnisse.

---

## Implementation Notes

- Reihenfolge auf Kernseite: zuerst `zuruecksetzen(fensterdaten)`, dann je Auftrag `kontrolle_nicht_ermittelt` (`RegelWechsel.auftraege_verwerfen`).

---

## Out of Scope

- Story 004: Klasse-B-Änderung verwirft keinen Zwischenstand (AC-59 zweiter Satz).

---

## Files

- `tests/integration/nachweis/nachweis_regeldaten_geaendert_test.gd` (neu)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/nachweis/nachweis_regeldaten_geaendert_test.gd` — must exist and pass

**Status**: [x] Test angelegt und grün (3 Fälle)

---

## Dependencies

- Depends on: `production/epics/nachweis/story-009-halt-nicht-ermittelt-und-freigabe.md`, `production/epics/nachweis/story-022-fensterdaten-im-spielstand.md`, `production/epics/simulationskern/story-041-regeldaten-aenderung-beim-laden.md`
- Unlocks: None

---

## Completion Notes

- Test `tests/integration/nachweis/nachweis_regeldaten_geaendert_test.gd` (AC-1, AC-2), echter Kern, Stand mit `regeldaten_version + 1` über `laden_starten`.
- Befund 1 (behoben mit dem Patch des Koordinators): `RegelWechsel.auftraege_verwerfen` rief `zuruecksetzen(null)`; jetzt `zuruecksetzen(fensterdaten)` (kern.gd:1726 übergibt `stand.fensterdaten`). Der Test musste dazu die Fensterdaten aus dem Platz in den Stand legen (`stand_sichern` füllt sie nicht).
- Befund 2 (behoben im Nachweis): Niemand rief `haupt_entfaellt`. `Nachweis.kontrolle_nicht_ermittelt` lässt den Hauptwert des Fensters jetzt entfallen, wenn der Grund `regeldaten_geaendert` lautet (der Kern hält sein Fenster nach dem Wechsel geschlossen), und gibt bei erledigten Aufträgen frei. Unit-Test `test_regeldaten_geaendert_gibt_das_fenster_ohne_hauptwert_frei`; `test_freigabe_wartet_bei_fruehem_nicht_ermittelt…` nutzt jetzt den Grund „Zwischenstand fehlt“. Vorbehalt: Meldet `RegelWechsel.journal_anwenden` ein einzelnes zur Laufzeit verworfenes Journal-Kommando mit demselben Grund, entfällt der Hauptwert des Fensters ebenfalls; im Ladeweg mit Regelwechsel ist das Kern-Fenster geschlossen, daher gewollt.
- gdUnit läuft in dieser Umgebung fail-fast: nach dem ersten Fehlschlag laufen die restlichen Tests der Datei nicht.
- Review-Nachbesserung: `fensterende_erreicht` und `zielzeit_bestaetigt` überspringen Fenster mit entfallenem Hauptwert (`ende_erreicht()`), Unit-Test `test_fensterende_nach_entfallenem_hauptwert_sichert_keinen_hauptwert` (rot ohne den Fix, grün mit). Das Kernfenster ist beim Einspielen des Journals unter neuen Regeldaten immer geschlossen (`_maschine_bauen` baut es über `_besuch_verdrahten` neu, `zustand_setzen` ist bei `_regeln_gewechselt` übersprungen, das Journal läuft ohne `ZwischenstandAblauf`); belegt durch `test_ac1_verworfenes_journal_kommando_unter_neuen_regeln_gibt_fenster_ohne_hauptwert_frei`.
- Abschluss (Koordinator, 2026-12-20): Unabhängiges Review CHANGES REQUESTED; behoben: ein Fenster mit entfallenem Hauptwert wird nicht mehr nachträglich gesichert (fensterende_erreicht und zielzeit_bestaetigt prüfen ende_erreicht), der Journal-Weg unter neuen Regeldaten läuft bei geschlossenem Kernfenster und ist mit einem Integrationstest belegt, Kommentare auf den belegten Fall eingeschränkt. Kernteil in 8b9ba143. Offen: allgemeine Verdrahtung von haupt_entfaellt bleibt bei nachweis/026. Eigene Läufe grün: unit und integration nachweis, integration simulationskern, integration spielstand.
