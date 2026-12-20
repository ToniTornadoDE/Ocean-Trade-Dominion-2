# Story 026: Integration: Neuer Besuch während „Wird gerechnet“ und Verdrängung

> **Epic**: Nachweis
> **Status**: Complete
> **Layer**: Feature
> **Type**: Integration
> **Estimate**: M (etwa 1 Tag)
> **Manifest Version**: 2026-12-19
> **Last Updated**: 2026-12-20 (umgesetzt, In Review)

## Context

**GDD**: `design/gdd/nachweis.md` (Edge Cases „neuer Besuch, während ein Fenster noch Wird gerechnet ist“, „dritter Zwischenstand“; AC-54, AC-76)
**Requirement**: `TR-nachweis-016` (Verdrängung über `zwischenstand_max`); `TR-nachweis-007` (das älteste Fenster zuerst, ein rechnendes Fenster rechnet im neuen Besuch zuerst weiter)
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Die Kern-Seite ist gebaut (Verdrängung und Reihenfolge in `KontrollVerwaltung`, simulationskern/036 und 039). Diese Story prüft mit echtem Kern auf NW-1, dass der Nachweis daraus die richtigen Ergebnisse und die richtige Reihenfolge in der Lesesicht macht.

**ADR Governing Implementation**: ADR-0006: Prognose- und Nachweis-Pipeline (§3 „Reihenfolge“, „Verdrängung (S2-a)“); ADR-0001: Simulationskern (Entscheidung 3)
**ADR Decision Summary**: Es bleibt bei `zwischenstand_max` 2. Ein dritter Zwischenstand macht alle offenen Aufträge des ältesten Fensters „nicht ermittelt“ (Zwischenstand fehlt); fertige behalten ihr Ergebnis; das Fenster wird atomar freigegeben. Der neue Eingriff wird normal angenommen. Das älteste Fenster rechnet zuerst.
**ADR Version**: 2026-12-11 (ADR-0006); 2026-12-13 (ADR-0001)

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Headless mit echtem Kern und Fake-Scheibe.

**Control Manifest Rules (Feature)**:
- Required: Reihenfolge der Kontrollverläufe: ältestes Fenster zuerst, im Fenster in Log-Reihenfolge, der Verlauf ohne alle zuletzt.
- Forbidden: Nie mehr als ein Kontrollrechner gleichzeitig.

---

## Acceptance Criteria

*Aus `design/gdd/nachweis.md` (AC-54, AC-76), auf diese Story zugeschnitten:*

- [x] **AC-1 Neuer Besuch (GDD AC-54).** GIVEN Fenster F1 steht auf „Wird gerechnet“ und ist das einzige offene Fenster, WHEN ein neuer Besuch beginnt und der Spieler E4 bestätigt, THEN wird E4 angenommen und öffnet F2, F1 rechnet zuerst weiter, und die Lesesicht liefert F1 mit „Nachweis wird gerechnet“ vor F2.
- [x] **AC-2 Verdrängung (GDD AC-76).** GIVEN NW-1 mit echtem Kern, F1 mit E1 und E2 sowie F2 mit E3, alle mit offenen Aufträgen, wobei der Verlauf von E1 schon fertig ist, WHEN in einem neuen Besuch E5 bestätigt wird, THEN wird E5 angenommen und öffnet F3; es gibt genau 2 Zwischenstände (F2 und F3); der Auftrag von E2 und der Verlauf ohne alle von F1 lauten „nicht ermittelt“ mit „Zwischenstand fehlt“, E1 behält sein Ergebnis, und die Lesesicht gibt alle Ergebnisse von F1 im selben Lesevorgang frei.

---

## Implementation Notes

- AC-1 braucht den Zustand „Wird gerechnet“ (Story 018, offener Punkt zur Quelle).
- Der Hinweis vor dem Verdrängen ist Story 021.

---

## Out of Scope

- Story 021: Hinweis vor dem Bestätigen (GDD AC-77).

---

## Files

- `tests/integration/nachweis/nachweis_besuch_verdraengung_test.gd` (neu)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/nachweis/nachweis_besuch_verdraengung_test.gd` — must exist and pass

**Status**: [x] Erstellt, 3 Fälle grün

---

## Dependencies

- Depends on: `production/epics/nachweis/story-009-halt-nicht-ermittelt-und-freigabe.md`, `production/epics/nachweis/story-018-zustandsautomat-und-fenster-halten.md`, `production/epics/nachweis/story-020-lesesicht-des-nachweises.md`
- Unlocks: None

---

## Completion Notes

- Tests: `nachweis_besuch_verdraengung_test.gd`, 3 Fälle. AC-1: `test_ac1_neuer_eingriff_waehrend_wird_gerechnet_oeffnet_f2_und_f1_rechnet_zuerst`. AC-2: `test_ac2_dritter_zwischenstand_verdraengt_f1_und_gibt_dessen_ergebnisse_frei` (E1 fertig, E2 und ohne alle „Zwischenstand fehlt“). Zusatz: `test_verdraengung_ohne_fertigen_verlauf_gibt_f1_mit_grund_frei`.
- Aufbau: `nachweis_vorlauf_us` 1 µs, neun Tage Abwesenheit, Bilder bis zum ersten in Live; neue Besuche ohne Bild dazwischen. F2 gibt in AC-1 nicht frei: Sein Verlauf läuft bis zum Fensterende (28 800 s bzw. 172 800 s).
- Nur Doc-Kommentar an `nachweis.gd` (`haupt_entfaellt`) angeglichen. Verhalten unverändert: `haupt_entfaellt` ist für die Verdrängung nicht nötig, weil das nächste Besuchs-Fenster den Hauptwert von F1 vorher sichert (Form (b)).
- Befund: `EchterKernAufbau` und der Host rufen `Kern.kontroll_grenzen_setzen` nicht; ohne Aufruf gilt `zwischenstand_max` 1 statt 2 (ADR-0006). Der Test setzt 2 selbst.
- Weg mit festem Ende: `test_verdraengung_nach_festem_fensterende_gibt_f1_frei` (Abwesenheit 30 000 s, Zielzeit bestätigt, F1 mit festem Ende; der nächste Eingriff sichert F1 über `fensterende_erreicht(ende, -1)`, E5 verdrängt, F1 gibt frei). Die Freigabe hängt nicht.
- AC-1 belegt die Laufreihenfolge über einen mitschreibenden `Spur`-Nachweis (kein Start oder Halt von F2 vor dem letzten Start von F1). AC-2 prüft, dass F2 weder Wert noch Grund trägt. Die Klasse-A-Grenzen kommen aus der Fixture `kern_regeln.json`.
- **OFFEN (BLOCKING, eigene Bahn in host.gd):** Der Host ruft `Kern.kontroll_grenzen_setzen` im Produktivstart nicht auf; `zwischenstand_max` gilt dort als 1 statt 2. Die ACs gelten für einen Kern mit gesetzter Grenze (Test setzt sie aus der Fixture). Story erst nach dieser Behebung abschließen.
- Abschluss (Koordinator, 2026-12-20): Unabhängiges Review CHANGES REQUESTED; behoben: Test für festes Fensterende (F1 wird vom nächsten Eingriff gesichert und nach der Verdrängung freigegeben), Grenzen aus der Fixture, F2 ohne Wert und Grund geprüft, Laufreihenfolge über eine Spur belegt, Kommentar an haupt_entfaellt berichtigt. Der offene Punkt (Host ruft kontroll_grenzen_setzen nicht) ist mit 1540c473 behoben. Offen: Ladeweg über _besuch_setzt_fort ungetestet; Kommentar in nachweis_fenster.gd:28-29 nennt die Verdrängung noch. Eigener Lauf grün: nachweis_besuch_verdraengung_test (4 Fälle).
