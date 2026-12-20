# Story 009: Werte am Halt, „nicht ermittelt“ vom Kern und Freigabe je Fenster

> **Epic**: Nachweis
> **Status**: Complete
> **Layer**: Feature
> **Type**: Logic
> **Estimate**: M (etwa 1 Tag)
> **Manifest Version**: 2026-12-19
> **Last Updated**: 2026-12-20 (umgesetzt, In Review)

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

- [x] **AC-1 Wert am Halt.** GIVEN ein Fenster mit gesichertem Hauptwert, WHEN `kontrolle_am_halt(t_z, ohne_eingriff, t_ende, sichten)` kommt, THEN legt der Nachweis `messwerte_lesen(sichten, t_ende)` für diesen Verlauf ab (`ohne_eingriff` 0: Verlauf ohne alle), und der Auftrag zählt als fertig. Ein zweiter Aufruf für denselben Verlauf ändert den Wert nicht.
- [x] **AC-2 Atomare Freigabe (GDD AC-33).** GIVEN ein Fenster mit drei Kontrollen und OhneAlle, von denen drei fertig sind, WHEN die Ergebnisse des Fensters abgefragt werden, THEN gibt es für keinen Eingriff Stufe, Betrag oder Satz. WHEN der vierte fertig wird bzw. endgültig „nicht ermittelt“ lautet, THEN sind alle Ergebnisse des Fensters im selben Lesevorgang freigegeben.
- [x] **AC-3 Gründe des Kerns (GDD AC-36).** GIVEN je ein Auftrag mit `kontrolle_nicht_ermittelt` und den Gründen `zwischenstand_fehlt`, `versuche_erschoepft` und `regeldaten_geaendert`, THEN hat jeder betroffene Eintrag keinen Wert für Stufe, Betrag, `sp`, `se` und `abstand`, aber genau diesen Grund. Mit den Gründen „Grenze erreicht“ (Story 006) und „Wert ungültig“ (Story 014) gibt es genau fünf Gründe; ein unbekannter Grund ist ein Programmfehler und wird nicht als Ergebnis abgelegt.
- [x] **AC-4 Verdrängung (Nachweis-Seite von TR-nachweis-016).** GIVEN Fenster F1 mit E1 (Verlauf fertig) und E2 sowie OhneAlle offen, WHEN der Kern für E2 und OhneAlle `zwischenstand_fehlt` meldet, THEN behält E1 sein Ergebnis, E2 und OhneAlle tragen „Zwischenstand fehlt“, und F1 ist im selben Lesevorgang vollständig freigegeben.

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
- `src/systeme/nachweis/nachweis_eintrag.gd` (Gründe)
- `tests/unit/nachweis/nachweis_freigabe_test.gd` (neu)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/nachweis/nachweis_freigabe_test.gd` — must exist and pass

**Status**: [x] `tests/unit/nachweis/nachweis_freigabe_test.gd`, 22 Fälle grün (Rot-Lauf vorher: Parse-Fehler wegen fehlender Gründe). Suiten `tests/unit/nachweis`, `tests/integration/nachweis`, `tests/unit/simulationskern` grün, Architektur-Scan grün.

---

## Dependencies

- Depends on: `production/epics/nachweis/story-008-fensterlebenslauf-und-hauptwert.md`
- Unlocks: `production/epics/nachweis/story-014-wert-gueltig.md`, `production/epics/nachweis/story-015-fertigstellen-rest-und-zusammen.md`, `production/epics/nachweis/story-018-zustandsautomat-und-fenster-halten.md`

---

## Completion Notes

**Umgesetzt** (nicht committet):
- `NachweisEintrag`: Gründe `GRUND_ZWISCHENSTAND_FEHLT`, `GRUND_VERSUCHE_ERSCHOEPFT`, `GRUND_REGELDATEN_GEAENDERT`, `GRUND_WERT_UNGUELTIG` (Story 014 setzt ihn), Listen `GRUENDE` (fünf) und `GRUENDE_KERN` (drei).
- `NachweisFenster`: Auftragsliste, Werte und Gründe je Auftrag (der erste bleibt), Flag `freigegeben`.
- `Nachweis`: `kontrolle_am_halt` und `kontrolle_nicht_ermittelt` real; `fenster_freigegeben`, `kontrollwert`, `kontrollgrund` (gesperrt bis zur Freigabe). Offene Aufträge stehen bei der Annahme in `fensterdaten_lesen().auftraege` und fallen bei Wert oder Grund heraus. Ein unbekannter Grund geht als `ART_GRUND_UNBEKANNT` an den FehlerPort und wird nicht abgelegt.
- Der Grund steht am `NachweisEintrag` erst mit der Freigabe, damit es keine Teilergebnisse gibt.

**Offen / Entscheidungen**:
- Review-Nachbesserung: Der Kern kann `nicht_ermittelt` vor dem Fensterende melden (`kontroll_verwaltung.gd:113` verdraengen, `regel_wechsel.gd:41`, `kern.gd:1801` Laden). Die Freigabe verlangt daher erledigte Aufträge UND ein Fensterende (Hauptwert gesichert oder `Nachweis.haupt_entfaellt(t_z)`). Der Aufruf `haupt_entfaellt` ist im Port nicht vorgesehen: VERDRAHTUNG OFFEN (Kern/Host, Stories 018 und 026). Ohne ihn bleibt ein Fenster ohne je gesicherten Hauptwert ungelöst.
- Ein neuer Auftrag in einem freigegebenen Fenster wird nicht geführt und als `ART_AUFTRAG_NACH_FREIGABE` gemeldet. Bei Freigabe werden Stufenwerte der Einträge mit Grund auf leer gesetzt (sp, se, abstand, ergebnis, vergleich 9).
- Der Halt gilt auch für Aufträge unbekannter Fenster (nach dem Laden, Eintraege sind noch nicht persistent, Stories 022/027): nur Streichen aus der Liste, kein Fehler.
- Verdrahtung: Der Kern ruft die beiden Methoden schon über den Port; Host-Verdrahtung ist nicht nötig. Rest und „zusammen“ (Story 015) und Gültigkeit (Story 014) rechnen aus `kontrollwert`.
- Persistenz der abgelegten Werte (Wertbaum) fehlt, bis Story 022/027.
- Abschluss (Koordinator, 2026-12-20): Unabhängiges Review CHANGES REQUESTED (Freigabe vor Fensterende möglich, da der Kern nicht_ermittelt früh melden kann); behoben, Freigabe verlangt Fensterende (Hauptwert gesichert oder haupt_entfaellt), Auftrag nach Freigabe wird gemeldet, Tests für unbekanntes Fenster, zwei Kerngründe und AC-3 mit vorbelegten Werten. Eigene Läufe grün: unit und integration nachweis, unit simulationskern, unit prognose. Folgearbeit: haupt_entfaellt über Port und Kern verdrahten (Stories 018, 026), Persistenz (022, 027).
