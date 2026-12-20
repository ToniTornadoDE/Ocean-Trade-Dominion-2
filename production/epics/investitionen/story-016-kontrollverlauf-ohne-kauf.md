# Story 016: Kontrollverlauf ohne Kauf und abgelehnte Käufe im Kontrollverlauf

> **Epic**: Investitionen und Netzstile
> **Status**: Ready
> **Layer**: Feature
> **Type**: Integration
> **Estimate**: L (mehrere Tage)
> **Manifest Version**: 2026-12-19
> **Last Updated**: 2026-12-20 (angelegt mit `/create-stories investitionen`)

## Context

**GDD**: `design/gdd/investitionen-und-netzstile.md` (Regeln 3, 7, 8, 11; Edge Cases „Nachweis und Kontrollverlauf“; AC-32, AC-33)
**Requirement**: `TR-investitionen-003`, `TR-investitionen-006`, `TR-investitionen-008`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Ein Kontrollverlauf rechnet ohne einen Eingriff. Fehlt ein Linien- oder Kaikauf, entfallen Kaufzeile und Netzänderung, und die Kasse der Kontrolle ist genau um den Preis höher. Fehlt eine Maßnahme und reicht dort die Kasse für einen späteren geloggten Kauf nicht, lehnt der Kern den Kauf schon in der Prüfung ab, ohne E. Weil „erschlossen“ nur vorgeprüft wird, läuft eine geloggte Linie auch ohne die Erschließung im Kontrollverlauf.

**ADR Governing Implementation**: ADR-0001: Simulationskern (Kontrollverläufe, Entscheidung 5); ADR-0006 (§3 Kontrollaufträge); ADR-0005 (§4 Ablehnung im Kontrollverlauf ohne E)
**ADR Decision Summary**: Der Kontrollverlauf startet aus dem Zwischenstand und rechnet ohne den Eingriff; ein geloggtes Kommando, dessen Prüfung dort scheitert, wird abgelehnt, und E bleibt gleich. Stabile Kennungen sichern, dass Stammobjekte in beiden Verläufen dieselbe `quelle` haben.
**ADR Version**: ADR-0001 2026-12-13; ADR-0006 2026-12-11; ADR-0005 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Keine Besonderheiten.

**Control Manifest Rules (this layer)**:
- Required: Kontrollaufträge je Fenster: je Investition mit Platz ein Verlauf ohne sie.
- Forbidden: Ein Kontrollrechner rechnet nie über seine `HaltMarke` hinaus; der Nachweis schätzt nie einen Wert.
- Guardrail: Kontrollverlauf über 48 h wartet auf Messung A (ADR-0006 Performance Implications).

---

## Acceptance Criteria

*Aus `design/gdd/investitionen-und-netzstile.md`, auf diese Story zugeschnitten:*

- [ ] **AC-32** GIVEN Szenario `IN` ohne KI, WHEN ein Kontrollverlauf ohne `linie_kaufen` von +7200 bis +86 400 rechnet, THEN ist seine `kasse` um genau 2 000 000 höher als im Hauptverlauf, die Linie [1, 3] fehlt dort, das Schiff aus Tag 2 hat in beiden Verläufen dieselbe `quelle`, und E bleibt unverändert. Ohne `kai_kaufen` von +10 800 ist die Differenz 3 000 000. `region_erschliessen` und `schiff_kaufen` werden in keinem Kontrollverlauf weggelassen.
- [ ] **AC-33** GIVEN `kasse` 6 150 000 bei +0, eine Maßnahme des `MA-Double` mit ID m bei +60 und das `FA-Double`, das nur bei wirksamer Maßnahme 400 TEU 1→2 abliefert (2 100 000), WHEN bei +25 200 `region_erschliessen(2)` und bei +28 800 `linie_kaufen([1, 3], 0)` geloggt sind und der Kontrollverlauf ohne m rechnet, THEN ist im Hauptverlauf `kasse` nach dem Stichtag 8 050 000 und nach beiden Käufen 50 000. Im Kontrollverlauf ist `kasse` 5 950 000, `region_erschliessen` wird mit `kasse_reicht_nicht` abgelehnt, E bleibt unverändert, und `linie_kaufen` läuft trotzdem: Die Linie [1, 3] entsteht ohne erschlossene Region 2, `kasse` ist 3 950 000.

---

## Implementation Notes

*Aus ADR-0001, ADR-0006 §3 und ADR-0005 §4:*

- Kontrollverlauf und stabile Kennungen gibt es schon (simulationskern/033, simulationskern/034); die Story prüft das Verhalten der Kaufkommandos darin und ergänzt in Investitionen nur, was dafür fehlt.
- Der Nachweis selbst (Messwerte, Ergebnis je Eingriff) gehört dem Nachweis-Epic; hier zählen nur Kasse, Netz, `quelle` und E der Verläufe.

---

## Out of Scope

- Nachweis-Epic: Messwerte und Ergebnis je Eingriff, „Einmalig gezahlt“.
- Story 011: Kontingent `investitionen_nachweis_max` (AC-16).

---

## Files

- `tests/integration/investitionen/investitionen_kontrollverlauf_test.gd` (neu)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/investitionen/investitionen_kontrollverlauf_test.gd`

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/investitionen/story-011-kommandoregistrierung-und-eingriffs-ids.md`, `production/epics/simulationskern/story-033-kontrollverlauf-regel-17.md`, `production/epics/simulationskern/story-034-kennungen-im-kontrollverlauf.md`, `production/epics/simulationskern/story-035-kontingente-ergebnis-und-rest.md`
- Unlocks: None
