# Story 009: Werte am Halt, „nicht ermittelt“ vom Kern und Freigabe je Fenster

> **Epic**: Nachweis
> **Status**: Ready
> **Layer**: Feature
> **Type**: Logic
> **Estimate**: M (etwa 1 Tag)
> **Manifest Version**: 2026-12-19
> **Last Updated**: 2026-12-20 (angelegt mit /create-stories, Review lean)

## Context

**GDD**: `design/gdd/nachweis.md` (Regeln 7 und 12; Edge Case „dritter Zwischenstand“; AC-33, AC-36)
**Requirement**: `TR-nachweis-005` (Ergebnisse eines Fensters atomar sichtbar); `TR-nachweis-009` (fünf Gründe, nie geschätzt); Nachweis-Seite von `TR-nachweis-016` (Verdrängung)
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Am Halt eines Kontrollverlaufs ruft der Planer `kontrolle_am_halt(t_z, ohne_eingriff, t_ende, fork.register)`; endet ein Auftrag auf Kernseite ohne Wert, ruft der Kern `kontrolle_nicht_ermittelt(t_z, ohne_eingriff, grund)` mit `zwischenstand_fehlt` (auch Verdrängung), `versuche_erschoepft` oder `regeldaten_geaendert`. Diese Story legt die Werte bzw. Gründe im Fenster ab und gibt das Fenster erst frei, wenn alle Aufträge fertig oder endgültig „nicht ermittelt“ sind. Die Gründe „Grenze erreicht“ (Story 006) und „Wert ungültig“ (Story 014) entstehen im Nachweis selbst.

**ADR Governing Implementation**: ADR-0006: Prognose- und Nachweis-Pipeline (§3 „Halt auf der Sekundengrenze“, „Reihenfolge“, „Verdrängung (S2-a)“, „Unterbrechungen“, „Regeldaten-Wechsel“); ADR-0001: Simulationskern (Key Interfaces `NachweisPort`)
**ADR Decision Summary**: Am Halt liest der Nachweis `messwerte_lesen(fork.register, t_ende)` und legt den Wert im Fenster ab. Die Ergebnisse eines Fensters werden erst freigegeben, wenn alle seine Aufträge fertig oder endgültig „nicht ermittelt“ sind. Bei Verdrängung werden alle offenen Aufträge des ältesten Fensters „nicht ermittelt“ mit „Zwischenstand fehlt“; fertige behalten ihr Ergebnis.
**ADR Version**: 2026-12-11 (ADR-0006); 2026-12-13 (ADR-0001)

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Keine Engine-API nach dem Stichtag.

**Control Manifest Rules (Feature)**:
- Required: Ergebnisse eines Fensters werden erst freigegeben, wenn alle Aufträge fertig oder endgültig „nicht ermittelt“ sind (ADR-0006 §3).
- Forbidden: Der Nachweis schätzt nie einen Wert; ohne fertigen Kontrollverlauf lautet das Ergebnis „nicht ermittelt“.

---

## Acceptance Criteria

*Aus `design/gdd/nachweis.md` (AC-33, AC-36, Edge Case Verdrängung), auf diese Story zugeschnitten:*

- [ ] **AC-1 Wert am Halt.** GIVEN ein Fenster mit gesichertem Hauptwert, WHEN `kontrolle_am_halt(t_z, ohne_eingriff, t_ende, sichten)` kommt, THEN legt der Nachweis `messwerte_lesen(sichten, t_ende)` für diesen Verlauf ab (`ohne_eingriff` 0: Verlauf ohne alle), und der Auftrag zählt als fertig. Ein zweiter Aufruf für denselben Verlauf ändert den Wert nicht.
- [ ] **AC-2 Atomare Freigabe (GDD AC-33).** GIVEN ein Fenster mit drei Kontrollen und OhneAlle, von denen drei fertig sind, WHEN die Ergebnisse des Fensters abgefragt werden, THEN gibt es für keinen Eingriff Stufe, Betrag oder Satz. WHEN der vierte fertig wird bzw. endgültig „nicht ermittelt“ lautet, THEN sind alle Ergebnisse des Fensters im selben Lesevorgang freigegeben.
- [ ] **AC-3 Gründe des Kerns (GDD AC-36).** GIVEN je ein Auftrag mit `kontrolle_nicht_ermittelt` und den Gründen `zwischenstand_fehlt`, `versuche_erschoepft` und `regeldaten_geaendert`, THEN hat jeder betroffene Eintrag keinen Wert für Stufe, Betrag, `sp`, `se` und `abstand`, aber genau diesen Grund. Mit den Gründen „Grenze erreicht“ (Story 006) und „Wert ungültig“ (Story 014) gibt es genau fünf Gründe; ein unbekannter Grund ist ein Programmfehler und wird nicht als Ergebnis abgelegt.
- [ ] **AC-4 Verdrängung (Nachweis-Seite von TR-nachweis-016).** GIVEN Fenster F1 mit E1 (Verlauf fertig) und E2 sowie OhneAlle offen, WHEN der Kern für E2 und OhneAlle `zwischenstand_fehlt` meldet, THEN behält E1 sein Ergebnis, E2 und OhneAlle tragen „Zwischenstand fehlt“, und F1 ist im selben Lesevorgang vollständig freigegeben.

---

## Implementation Notes

- Rest und „zusammen“ brauchen OhneAlle; fehlt dessen Wert, lautet der Rest „nicht ermittelt“ mit dem Grund des Auftrags (Story 015 rechnet die Darstellung).
- Ein offener Auftrag führt seinen Eintrag in `fensterdaten_lesen().auftraege` als `[t_z, eingriff_id]`, bis Wert oder Grund vorliegt (Story 003, AC-3).

---

## Out of Scope

- Story 010 ff.: Rechnen der Ergebnisse aus den abgelegten Werten.
- Story 026: Verdrängung mit echtem Kern (GDD AC-76).

---

## Files

- `src/systeme/nachweis/nachweis.gd`, `src/systeme/nachweis/nachweis_fenster.gd`
- `tests/unit/nachweis/nachweis_freigabe_test.gd` (neu)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/nachweis/nachweis_freigabe_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/nachweis/story-008-fensterlebenslauf-und-hauptwert.md`
- Unlocks: `production/epics/nachweis/story-014-wert-gueltig.md`, `production/epics/nachweis/story-015-fertigstellen-rest-und-zusammen.md`, `production/epics/nachweis/story-018-zustandsautomat-und-fenster-halten.md`
