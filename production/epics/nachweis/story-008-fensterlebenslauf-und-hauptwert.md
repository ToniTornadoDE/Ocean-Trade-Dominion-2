# Story 008: Fensterlebenslauf und Sichern des Hauptwerts

> **Epic**: Nachweis
> **Status**: Ready
> **Layer**: Feature
> **Type**: Logic
> **Estimate**: M (etwa 1 Tag)
> **Manifest Version**: 2026-12-19
> **Last Updated**: 2026-12-20 (angelegt mit /create-stories, Review lean)

## Context

**GDD**: `design/gdd/nachweis.md` (Regel 1 mit Verweis auf Kern Regel 17; Formel `fenster_delta`, Variablen `t_z`, `t_ende`; Edge Case „neun Tage“; AC-55 letzter Satz)
**Requirement**: `TR-nachweis-004` (Hauptwert am Fensterende genau einmal gesichert, auch mitten im Nachholen); Teil „am Zwischenstand“ von `TR-nachweis-003`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Der Kern bestimmt Zwischenstand, Fensterende und Zielzeit; der Nachweis hält je Fenster die Werte am Zwischenstand und den gesicherten Hauptwert. Diese Story setzt die vier Port-Methoden des Fensters um: `zwischenstand_angelegt`, `fensterende_erreicht` (Formen (a) und (b)), `zielzeit_bestaetigt` und `naechste_grenze_s`. Ob der Kern sie richtig ruft, prüft der Kern selbst (Kern AC-63, AC-70, AC-72, simulationskern/038, 040, 067).

**ADR Governing Implementation**: ADR-0006: Prognose- und Nachweis-Pipeline (§3 „Messen am Zwischenstand und am Fensterende“, „Sichern des Hauptwerts“, „Grenze“, „Einmalig“); ADR-0001: Simulationskern (Entscheidung 3, Key Interfaces `NachweisPort`); ADR-0002: Spielstand (§9 Schritt 3, `LadeErgebnis.zielzeit`)
**ADR Decision Summary**: Am Zwischenstand liest der Nachweis die Messwerte einmal und hält sie für das Fenster, das die folgende Annahme öffnet. `fensterende_erreicht` sichert den Hauptwert genau einmal; ist kein Fenster offen oder der Hauptwert schon gesichert, kehrt der Aufruf ohne Wirkung zurück. `zielzeit_bestaetigt(t_ziel)` wirkt nur auf ein offenes Fenster mit `t_z` < `t_ziel` ohne festes `t_ende`. `naechste_grenze_s()` liefert das kleinste feststehende `t_ende` eines offenen Fensters ohne gesicherten Hauptwert, sonst −1. Ein gesicherter Hauptwert wird nie überschrieben.
**ADR Version**: 2026-12-11 (ADR-0006); 2026-12-13 (ADR-0001); 2026-12-16 (ADR-0002)

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Keine Engine-API nach dem Stichtag. Verifikation offen laut ADR-0006: bitgleiche Werte Chrome/Safari (Golden-Run des Kerns).

**Control Manifest Rules (Feature)**:
- Required: Messen mit ausdrücklich übergebener Sekunde (ADR-0006 §3).
- Forbidden: Ein gesicherter Hauptwert wird nie überschrieben.
- Forbidden: Kein Ereignisrand mitten in der Sekunde `t_ende` ist ein Messpunkt.

---

## Acceptance Criteria

*Aus ADR-0006 §3 und `design/gdd/nachweis.md` (Regel 1, AC-55), auf diese Story zugeschnitten:*

- [ ] **AC-1 Zwischenstand.** GIVEN `zwischenstand_angelegt(t_z, log_index, sichten)`, WHEN danach die Annahme des Eingriffs dieses Log-Index kommt, THEN öffnet sie ein Fenster mit `t_z` und den Messwerten an `t_z`. Ein Zwischenstand ohne folgende Annahme öffnet kein Fenster.
- [ ] **AC-2 Hauptwert genau einmal.** GIVEN ein offenes Fenster mit festem `t_ende`, WHEN `fensterende_erreicht(t_ende, -1, sichten)` (Form (a)) oder `fensterende_erreicht(t, log_index, sichten)` (Form (b)) kommt, THEN liest der Nachweis `messwerte_lesen(sichten, t_ende)` bzw. bei `t` und legt den Hauptwert im Fenster ab. Ein zweiter Aufruf, ein Aufruf ohne offenes Fenster und ein Aufruf mit anderen Werten ändern den gesicherten Hauptwert nicht.
- [ ] **AC-3 Zielzeit (GDD AC-55, letzter Satz).** `zielzeit_bestaetigt(t_ziel)` setzt `t_ende` nur für ein offenes Fenster mit `t_z` < `t_ziel` ohne festes `t_ende`. Ein zweites Öffnen mit späterer Zielzeit ändert `t_ende` und den Hauptwert nicht. Ein alter Wert mit `t_ziel` ≤ `t_z` trifft kein später geöffnetes Fenster.
- [ ] **AC-4 Grenze.** `naechste_grenze_s()` liefert das kleinste feststehende `t_ende` (aus Zielzeit oder aus `t_z` + beim Anlegen festgeschriebenem `fenster_max_s`) eines offenen Fensters ohne gesicherten Hauptwert, sonst −1. Nach dem Sichern liefert sie für dieses Fenster nichts mehr.

---

## Implementation Notes

- Reihenfolge beim ersten Eingriff eines Besuchs (ADR-0006 §3): (1) Ereignisse der Sekunde, (2) `fensterende_erreicht` Form (b), (3) `zwischenstand_angelegt`, (4) Wirkung, (5) `kommando_angenommen`, (6) Abfrage der Grenze. Form (b) schließt also das alte Fenster, bevor das neue entsteht.
- `fenster_max_s` ist Klasse B des Kerns (`kern_klasse_b.json`); der Kern legt den Wert beim Anlegen des Zwischenstands fest. Der Nachweis braucht denselben festgeschriebenen Wert für `t_ende` aus der Grenze; ob er ihn über den Host oder aus dem Fenster des Kerns bekommt, legt `/dev-story` fest.
- Die Werte am Zwischenstand gelten für alle Verläufe des Fensters (ADR-0006 §3).

---

## Out of Scope

- Story 009: Werte der Kontrollverläufe am Halt.
- Story 027: Sichern im Nachholen mit echtem Kern (GDD AC-55).

---

## Files

- `src/systeme/nachweis/nachweis.gd`
- `src/systeme/nachweis/nachweis_fenster.gd` (neu)
- `tests/unit/nachweis/nachweis_fenster_test.gd` (neu)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/nachweis/nachweis_fenster_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/nachweis/story-005-messwerte-lesen.md`, `production/epics/nachweis/story-006-eintrag-und-kontrollauftraege.md`
- Unlocks: `production/epics/nachweis/story-009-halt-nicht-ermittelt-und-freigabe.md`
