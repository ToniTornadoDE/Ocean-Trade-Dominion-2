# Story 018: Zustandsautomat bis Bereit und Halten von `nachweis_fenster_max` Fenstern

> **Epic**: Nachweis
> **Status**: Ready
> **Layer**: Feature
> **Type**: Logic
> **Estimate**: M (etwa 1 Tag)
> **Manifest Version**: 2026-12-19
> **Last Updated**: 2026-12-20 (angelegt mit /create-stories, Review lean; am selben Tag nach ADR-0015 angepasst)

## Context

**GDD**: `design/gdd/nachweis.md` (States and Transitions; Regel 15; Edge Case „mehr als `nachweis_fenster_max` Fenster“; AC-37, AC-38 Teil Offen bis Bereit und Verworfen)
**Requirement**: `TR-nachweis-006` (Zustandsautomat je Eintrag); `TR-nachweis-010` (`nachweis_fenster_max` Fenster)
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Jeder Eintrag durchläuft Offen → Wartet → Wird gerechnet → Bereit → Gesehen → Im Logbuch → Verworfen; „nicht ermittelt“ ist ein Ergebnis und durchläuft dieselben Zustände ohne Kerbe. Diese Story baut die Übergänge, die der Nachweis aus den Port-Aufrufen ableiten kann (Offen, Wartet, Bereit) und das Verwerfen nach `nachweis_fenster_max` Fenstern. Gesehen und Im Logbuch hängen an der Darstellung und am Besuchsende und folgen in Story 019.

**ADR Governing Implementation**: ADR-0015: Schnittstellen des Nachweises (Lücke 2 = 2a, `kontrolle_gestartet`; Klarstellung zur Drosselung); ADR-0006: Prognose- und Nachweis-Pipeline (§3 „Fälligkeit“, „Reihenfolge“, „Unterbrechungen“: Zurückstellen wegen Drosselung zählt keinen Versuch); ADR-0005: Fachsystem-Modulvertrag (§7, Verwaltungsdaten)
**ADR Decision Summary**: Ein Auftrag ist fällig, sobald die Zielzeit seines Fensters feststeht. Ergebnisse eines Fensters werden gemeinsam freigegeben. Die Einträge liegen in den Verwaltungsdaten, außerhalb der Prüfsumme. Den Übergang Wartet → Wird gerechnet meldet der Kern mit `kontrolle_gestartet(t_z, ohne_eingriff, versuch)` beim ersten gezählten Versuch des Fensters (ADR-0015).
**ADR Version**: 2026-12-20 (ADR-0015); 2026-12-11 (ADR-0006); 2026-12-11 (ADR-0005)

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Keine Engine-API nach dem Stichtag.

**Control Manifest Rules (Feature)**:
- Required: Ergebnisse eines Fensters werden erst freigegeben, wenn alle Aufträge fertig oder endgültig „nicht ermittelt“ sind.
- Required: Kontrollaufträge stehen in den Verwaltungsdaten und gehören nicht zur Prüfsumme.

---

## Acceptance Criteria

*Aus `design/gdd/nachweis.md` (AC-37, AC-38), auf diese Story zugeschnitten:*

- [ ] **AC-1 Offen bis Bereit (GDD AC-38, erster Teil).** GIVEN ein Eingriff, WHEN nacheinander Annahme, Fensterende (Hauptwert gesichert), Beginn der Rechnung des ersten Kontrollverlaufs des Fensters und Freigabe des Fensters eintreten, THEN steht der Eintrag nacheinander auf Offen, Wartet, Wird gerechnet und Bereit, ohne einen Zustand auszulassen. Ein Eintrag mit „nicht ermittelt“ durchläuft dieselben Zustände.
- [ ] **AC-2 Halten und Verwerfen (GDD AC-37).** GIVEN 21 gehaltene Fenster (`nachweis_fenster_max` aus Story 004), WHEN das 22. fertig wird, THEN entfällt das älteste Fenster mit allen Einträgen, es bleiben 21, und seine Einträge stehen vor dem Entfallen auf Verworfen.
- [ ] **AC-3 Kein Rücksprung.** Kein Zustand springt zurück: Ein zweites Fensterende, ein zweites Öffnen oder ein erneuter Halt ändert einen Eintrag auf Bereit nicht. Zurückstellen der Kontrollverläufe wegen Drosselung lässt den Zustand unverändert: Ein Fenster in Wartet bleibt dort, ein Fenster in Wird gerechnet bleibt dort (Klarstellung zur Drosselung in ADR-0015 Lücke 2). Weitere Aufrufe von `kontrolle_gestartet` für dasselbe Fenster (spätere Aufträge, neue Versuche) ändern nichts.

---

## Implementation Notes

- **Quelle für „Wird gerechnet“:** `NachweisPort.kontrolle_gestartet(t_z, ohne_eingriff, versuch)` (ADR-0015 Lücke 2, Option 2a; im Kern gebaut in simulationskern/069). Der erste Aufruf je Fenster schaltet alle Einträge des Fensters von Wartet auf Wird gerechnet; weitere Aufrufe ändern nichts. Der Nachweis leitet den Zustand weder aus „fällig und nicht freigegeben“ noch aus `KontrollAuftrag.versuche` ab (in ADR-0015 als 2b und 2c verworfen).
- Verworfene Fenster muss die Test-Messung vorher übernommen haben (GDD Edge Case); das prüft das Epic Test-Messung.
- Die Zustände liegen in den Fensterdaten (Story 022).

---

## Out of Scope

- Story 019: Gesehen und Im Logbuch.
- Story 023: „Wird gerechnet“ übersteht Neuladen.

---

## Files

- `src/systeme/nachweis/nachweis_fenster.gd`
- `src/systeme/nachweis/nachweis_zustand.gd` (neu)
- `src/systeme/nachweis/nachweis.gd` (`kontrolle_gestartet`)
- `tests/unit/nachweis/nachweis_zustand_test.gd` (neu)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/nachweis/nachweis_zustand_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/nachweis/story-004-stellschrauben-klasse-b.md`, `production/epics/nachweis/story-009-halt-nicht-ermittelt-und-freigabe.md`, `production/epics/simulationskern/story-069-port-erweiterung-nachweis.md`
- Unlocks: `production/epics/nachweis/story-019-gesehen-und-im-logbuch.md`, `production/epics/nachweis/story-020-lesesicht-des-nachweises.md`, `production/epics/nachweis/story-022-fensterdaten-im-spielstand.md`
