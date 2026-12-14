# Story 007: Weltplan, erste Planung und `ereignis_planen`

> **Epic**: Ereignisse (klein)
> **Status**: Ready
> **Layer**: Feature
> **Type**: Logic
> **Estimate**: M (etwa 1 Tag)
> **Manifest Version**: 2026-12-12
> **Last Updated**: wird von /dev-story gesetzt

## Context

**GDD**: `design/gdd/ereignisse.md` (Core Rules 1, 3, 4 und 9; Edge Case „kein Hafen frei“; AC-8, AC-10, AC-11)
**Requirement**: `TR-ereignisse-001`, `TR-ereignisse-003`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

In `startzustand_anlegen` legt das System das Stammobjekt Weltplan an (Besitzer 0, Bereich 1, nach den Häfen), setzt k = 0 und plant das erste `ereignis_planen` zur Startsekunde. `ereignis_planen` zieht fünf Werte, wählt unter den freien Häfen, legt (W, k) als Angekündigt an, plant `ereignis_beginn` zu `jetzt + vorlauf_s` und die nächste Planung zu `jetzt + abstand_s`. Ohne freien Hafen entsteht kein Ereignis; die Ziehungen laufen trotzdem.

**ADR Governing Implementation**: ADR-0005: Fachsystem-Modulvertrag (§1 Hooks, §5, §6); ADR-0001 (Terminkalender)
**ADR Decision Summary**: `quelle = besitzer · 2^23 + laufnummer`; Ereignisse werden nur über den Kern geplant; Ziehungen nur über `zufall_wert` mit streng steigendem Index.
**ADR Version**: 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Keine Post-Cutoff-API; Ganzzahl-Rechnung.

**Control Manifest Rules (this layer)**:
- Required: Hooks in Systemordnung; Lesen über das `LesesichtRegister` des Verlaufs
- Forbidden: Planen abhängig von Spielerzustand; Fließkomma
- Guardrail: ein Ereignis überschreitet `c_max_us` nicht

---

## Acceptance Criteria

*Aus `design/gdd/ereignisse.md`, auf diese Story zugeschnitten:*

- [ ] **AC-8** GIVEN `FN-Welt12` und `EV-R0`, WHEN die Welt in Sekunde S angelegt wird, THEN gibt es genau ein Stammobjekt Weltplan mit Besitzer 0 und Bereich 1, seine `quelle` ist größer als die jedes Hafens, k ist 0, die Liste ist leer, F ist 0, und `ereignis_planen` ist für S geplant. Am Ende von S steht (W, 0) als Angekündigt im Zustand, mit Beginn S + 176 400.
- [ ] **AC-10** GIVEN `FN-Welt12`, `EV-R0`, k = 5, angekündigte Ereignisse an den Häfen 1, 2 und 3 und `ZW-Stub` mit 40 → 2 555 591 991, 41 → 2 555 591 991, 42 → 1 234 567 890, 43 → 3 000 000 000, 44 → 3 000 000 000, WHEN in S `ereignis_planen` mit k = 5 läuft, THEN entsteht (W, 5) mit Hafen 9, Anlass `hafenstreik`, Faktor 550, Beginn S + 176 400, Dauer 172 800, Zustand Angekündigt; k ist 6; `ereignis_planen` ist für S + 103 550 und `ereignis_beginn` (W, 5) für S + 176 400 geplant; der Stub zeigt genau die Indizes 40 bis 44; F bleibt unverändert.
- [ ] **AC-11** GIVEN alle 12 Häfen gesperrt, k = 7 und w_t (Index 60) = 0, WHEN in S geplant wird, THEN entsteht kein Ereignis, die Liste bleibt gleich, k ist 8, die nächste Planung liegt bei S + 43 200, der Stub zeigt die Indizes 56 bis 60, und F bleibt unverändert. Ein Vergleichslauf mit freiem Hafen 4 zeigt dasselbe Stub-Protokoll und dieselbe nächste Planung.

---

## Implementation Notes

- Reihenfolge in `ereignis_planen`: erst Aufräumen (Story 008 füllt es), dann alle fünf Ziehungen, dann Hafenwahl, dann Anlegen und Planen.
- Die Sperre liest nur den eigenen Zustand (Angekündigt oder Aktiv).
- Ereignisse tragen keine Tag-Liste (AC-9 der Kern-GDD, ADR-0005 §10).

---

## Out of Scope

- Story 008: Aufräumen, Beginn, Ende
- Story 010: Verteilung (AC-13), Höchstzahl (AC-30), k-Grenze (AC-31)

---

## Files

- `src/systeme/ereignisse/ablauf/ereignis_planung.gd`
- `src/systeme/ereignisse/ereignisse.gd` (Hooks und Ereignisrumpf)
- `tests/unit/ereignisse/ereignisse_planen_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/ereignisse/ereignisse_planen_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/ereignisse/story-004-formeln-index-und-hafenwahl.md`, `production/epics/ereignisse/story-005-formeln-anlass-faktor-abstand.md`, `production/epics/ereignisse/story-006-zustandsabschnitt-schreiben-lesen.md`, `production/epics/simulationskern/story-015-besitzer-quelle-und-eingriffs-id.md`, `production/epics/simulationskern/story-042-welt-gruenden.md`
- Unlocks: `production/epics/ereignisse/story-008-beginn-ende-und-aufraeumen.md`, `production/epics/ereignisse/story-012-testvektor-und-statische-pruefung.md`
