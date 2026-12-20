# Story 018: Zustandsautomat bis Bereit und Halten von `nachweis_fenster_max` Fenstern

> **Epic**: Nachweis
> **Status**: Complete
> **Layer**: Feature
> **Type**: Logic
> **Estimate**: M (etwa 1 Tag)
> **Manifest Version**: 2026-12-19
> **Last Updated**: 2026-12-20 (umgesetzt, In Review)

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

- [x] **AC-1 Offen bis Bereit (GDD AC-38, erster Teil).** GIVEN ein Eingriff, WHEN nacheinander Annahme, Fensterende (Hauptwert gesichert), Beginn der Rechnung des ersten Kontrollverlaufs des Fensters und Freigabe des Fensters eintreten, THEN steht der Eintrag nacheinander auf Offen, Wartet, Wird gerechnet und Bereit, ohne einen Zustand auszulassen. Ein Eintrag mit „nicht ermittelt“ durchläuft dieselben Zustände.
- [x] **AC-2 Halten und Verwerfen (GDD AC-37).** GIVEN 21 gehaltene Fenster (`nachweis_fenster_max` aus Story 004), WHEN das 22. fertig wird, THEN entfällt das älteste Fenster mit allen Einträgen, es bleiben 21, und seine Einträge stehen vor dem Entfallen auf Verworfen.
- [x] **AC-3 Kein Rücksprung.** Kein Zustand springt zurück: Ein zweites Fensterende, ein zweites Öffnen oder ein erneuter Halt ändert einen Eintrag auf Bereit nicht. Zurückstellen der Kontrollverläufe wegen Drosselung lässt den Zustand unverändert: Ein Fenster in Wartet bleibt dort, ein Fenster in Wird gerechnet bleibt dort (Klarstellung zur Drosselung in ADR-0015 Lücke 2). Weitere Aufrufe von `kontrolle_gestartet` für dasselbe Fenster (spätere Aufträge, neue Versuche) ändern nichts.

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

**Status**: [x] `tests/unit/nachweis/nachweis_zustand_test.gd`, 10 Fälle grün. Gruppen: tests/unit/nachweis, tests/integration/nachweis, tests/unit/simulationskern (mit Architektur-Scan), tests/unit/prognose grün.
AC-1: `test_ac1_*` (vier Fälle); AC-2: `test_ac2_*` (drei Fälle); AC-3: `test_ac3_*` (drei Fälle).

---

## Dependencies

- Depends on: `production/epics/nachweis/story-004-stellschrauben-klasse-b.md`, `production/epics/nachweis/story-009-halt-nicht-ermittelt-und-freigabe.md`, `production/epics/simulationskern/story-069-port-erweiterung-nachweis.md`
- Unlocks: `production/epics/nachweis/story-019-gesehen-und-im-logbuch.md`, `production/epics/nachweis/story-020-lesesicht-des-nachweises.md`, `production/epics/nachweis/story-022-fensterdaten-im-spielstand.md`

---

## Completion Notes

- Zustand je Fenster (`NachweisFenster.zustand`, Invariante: alle Einträge eines Fensters teilen ihn, ADR-0015 Lücke 2a); `Nachweis.eintrag_zustand(id)` liest ihn. **Doku-Abweichung zu TR-nachweis-006** („Zustandsautomat je Eintrag“): Der Automat läuft je Fenster. `NachweisEintrag` blieb unverändert.
- Übergänge: Hauptwert gesichert oder `haupt_entfaellt` -> Wartet; `kontrolle_gestartet` -> Wird gerechnet (nur ab Wartet, vorher ignoriert); Freigabe -> Bereit. `zustand_anheben` geht Schritt für Schritt (`zustandsfolge` belegt es): „nicht ermittelt“ ohne gemeldeten Start läuft über Wird gerechnet nach Bereit (GDD Zeile 81). Nie zurück.
- Verwerfen (Entscheidung des Koordinators nach GDD Zeile 79 und Regel 15): `Nachweis.fenster_begrenzen()` zählt alle gehaltenen Fenster. Bei mehr als `fenster_max()` entfällt das älteste Fenster (kleinstes `t_z`) im Zustand Im Logbuch, vorher auf Verworfen, mit Einträgen, Plan und offenen Paaren. Ein Fenster unter Im Logbuch wird nie verworfen; das Limit kann dann vorübergehend überschritten sein. Läuft nach jeder Freigabe; Story 019 muss es nach dem Setzen auf Im Logbuch erneut rufen. Gesehen und Im Logbuch setzt erst 019, die Tests heben sie direkt an.
- `haupt_entfaellt` setzt das Verwerfen nicht: Es trifft nur Fenster in Im Logbuch, die längst am Ende sind. Verdrahtung von `haupt_entfaellt` bleibt offen für Kern/Host (Story 026).
- Offen: Ohne Stellschrauben gilt keine Grenze (nur Tests; der Host setzt sie immer). Die Test-Messung muss ihre Werte vor dem Verwerfen übernommen haben (Epic Test-Messung).
- Folgearbeit Story 026: Verwaiste Verweise auf der Kern-Seite (Kontrollaufträge in `kontroll_verwaltung` für verworfene Fenster) bereinigen.
- Offen: 019 (Gesehen, Im Logbuch), 022/023 (Persistenz der Zustände).
- Abschluss (Koordinator, 2026-12-20): Unabhängiges Review CHANGES REQUESTED (Verwerfen aus Bereit, Sprung Wartet nach Bereit); behoben: gezählt werden alle gehaltenen Fenster, verworfen wird nur das älteste im Logbuch, Zustände rücken lückenlos vor, kontrolle_gestartet erst ab Wartet. Eigene Läufe grün: unit und integration nachweis, unit simulationskern, unit prognose. Folgearbeit: Story 019 ruft fenster_begrenzen nach IM_LOGBUCH, Kern-Aufträge verworfener Fenster und haupt_entfaellt (Story 026), TR-nachweis-006 nennt Zustand je Eintrag.
