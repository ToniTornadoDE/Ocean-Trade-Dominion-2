# Story 007: Kommando `region_erschliessen` und Erschließung im Zustand

> **Epic**: Investitionen und Netzstile
> **Status**: Complete
> **Layer**: Feature
> **Type**: Logic
> **Estimate**: M (4 bis 8 h)
> **Manifest Version**: 2026-12-19
> **Last Updated**: 2026-12-20 (angelegt mit `/create-stories investitionen`)

## Context

**GDD**: `design/gdd/investitionen-und-netzstile.md` (Regeln 6, 10, 18; Kommandotabelle Zeile `region_erschliessen`; Edge Cases „Erschließung und Weltdaten“; AC-13 Regionsteil, AC-17, AC-19, AC-25)
**Requirement**: `TR-investitionen-001`, `TR-investitionen-002`, `TR-investitionen-003`, `TR-investitionen-009`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

`region_erschliessen` ist das einzige Kaufkommando, dessen Ziel dieses System selbst hält. Die Prüfung lautet `region_unbekannt`, `region_erschlossen`, dann `kauf_pruefen` mit `region_preis(n)`; die Wirkung bucht `kauf_buchen(region)` und trägt die Region sortiert in die Liste des Besitzers ein. Eingriffs-ID 0, keine `quelle`. Die Story klärt auch, wie entfernte Regionen im Zustand bleiben, aber nicht in n zählen.

**ADR Governing Implementation**: ADR-0005: Fachsystem-Modulvertrag (§2 Zustandsabschnitt, §4 Prüfung und Anwendung); ADR-0002 (Abschnitt in der Prüfsumme)
**ADR Decision Summary**: Jedes System schreibt seinen Abschnitt in fester, dokumentierter Feldreihenfolge, derselbe Code schreibt Prüfsumme und Wertbaum. Prüfung wirkungsfrei, Anwendung wiederholt die Prüfung und wirkt in Phase 255.
**ADR Version**: ADR-0005 2026-12-11; ADR-0002 2026-12-16

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Zustand nie in Packed-Arrays über einen Setter beobachten (seit 4.7 läuft der Setter beim Schreiben eines Elements nicht).

**Control Manifest Rules (this layer)**:
- Required: Feste Feldreihenfolge im Abschnitt; `abschnitt_lesen` läuft auf einer Kopie und gibt bei Scheitern `false` zurück.
- Forbidden: `kommando_pruefen` ändert nie Zustand oder Zähler.
- Guardrail: Jede Prüfkette hat einen Test je Grund und einen Fall mit zwei Verstößen.

---

## Acceptance Criteria

*Aus `design/gdd/investitionen-und-netzstile.md`, auf diese Story zugeschnitten:*

- [ ] **AC-17** GIVEN den Startzustand und `kasse` 10 000 000, WHEN Besitzer 1 `region_erschliessen(2)` gibt, THEN ist `kasse` 4 000 000, die Kaufzeile 6 000 000, `erschlossen(1, 3)` und `erschlossen(1, 4)` sind wahr, `erschlossen(2, 3)` ist falsch, und der Preis der nächsten Region ist 10 800 000. `region_erschliessen(2)`, `(1)` und `(99)` lauten danach `region_erschlossen`, `region_erschlossen` und `region_unbekannt`. Erschließt Besitzer 2 danach Region 1, zahlt er 6 000 000, weil n je Besitzer zählt. Es gibt kein Kommando, das eine Erschließung zurücknimmt.
- [ ] **AC-13** (Regionsteil) GIVEN `kasse` 134 217 600 (Seam), WHEN Besitzer 1 die Regionen 2, 3, 4, 5 und 6 nacheinander erschließt, THEN zahlt er 6 000 000, 10 800 000, 19 440 000, 34 992 000 und 62 985 600. `kasse` ist danach 0, die Kaufzeile 134 217 600. Jedes weitere `region_erschliessen` lautet `region_erschlossen`.
- [ ] **AC-19** GIVEN Besitzer 1 mit den Regionen 1, 2 und 3, WHEN eine Regeldaten-Version Region 3 entfernt und Region 7 mit zwei Häfen ergänzt, THEN bleibt die Kennung 3 im Abschnitt `investitionen` und in P, zählt aber nicht in n; der nächste Regionspreis ist 10 800 000 statt 19 440 000. Region 7 ist für alle Besitzer nicht erschlossen und zu diesem Preis kaufbar.
- [ ] **AC-25** GIVEN zwei Zustände, in denen Besitzer 1 die Regionen 3 und 2 beziehungsweise 2 und 3 erschlossen hat, WHEN gespeichert wird, THEN sind Abschnitt `investitionen` (Version 1) und P bitgleich: je Besitzer eine aufsteigende Liste der Regionskennungen. Kais, Schiffe und Linien stehen nicht darin. Erschließt Besitzer 1 zusätzlich Region 4, unterscheidet sich P. Speichern und Laden ergibt denselben Abschnitt.

---

## Implementation Notes

*Aus ADR-0005 §2, §4:*

- n zählt die erschlossenen Regionen des Besitzers, die in den aktuellen Weltdaten bekannt sind; eine entfernte Kennung bleibt in der Liste und in der Prüfsumme, wird aber beim Lesen übergangen (Weltdaten, Edge Case „entfernte Kennung“). Ist n dann 0, gilt n = 1.
- Einfügen sortiert, ohne Doppelte; das Abschnittsformat v1 aus story-001 bleibt unverändert.
- `region_erschlossen` gilt auch, wenn alle Regionen erschlossen sind; dann entsteht kein Preis.
- Ab dieser Story meldet `kommandoarten()` zusätzlich `region_erschliessen` an (Nummer 43 laut ADR-0005 §4).

---

## Out of Scope

- Story 010: `erschlossen(hafen)` in der Lesesicht und `kauf_vorpruefen`.
- Story 013: Dispo-Fall für alle vier Kommandos (AC-13, zweiter Teil).

---

## Files

- `src/systeme/investitionen/investitionen.gd` (Kommandoart, Prüfung, Anwendung)
- `tests/unit/investitionen/investitionen_region_erschliessen_test.gd` (neu)
- `tests/unit/investitionen/investitionen_modulhuelle_test.gd` (erwartete Liste von `kommandoarten()` um `region_erschliessen` erweitern)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/investitionen/investitionen_region_erschliessen_test.gd` — must exist and pass

**Status**: [x] Created, passing (`tests/unit/investitionen/investitionen_region_erschliessen_test.gd`)

---

## Dependencies

- Depends on: `production/epics/investitionen/story-003-formeln-kaufpreis-regionspreis-und-stilmass.md`, `production/epics/investitionen/story-005-schiff-kaufen-und-kaufrahmen.md`, `production/epics/investitionen/story-006-startzustand-nach-regel-15.md`, `production/epics/wirtschaft/story-010-kauf-pruefen-und-buchen.md`
- Unlocks: `production/epics/investitionen/story-010-lesesicht-und-kauf-vorpruefen.md`, `production/epics/investitionen/story-011-kommandoregistrierung-und-eingriffs-ids.md`

---

## Completion Notes

- Umgesetzt in `src/systeme/investitionen/investitionen.gd`: innere Kaufart `RegionErschliessen`, `kommandoarten()` meldet `region_erschliessen`, neue Lesemethoden `bekannte_regionen_zahl`, `naechster_regionspreis`, `erschlossen(besitzer, hafen)`.
- Kaufart-Nummer `region` = 3 (`Investitionen.KAUFART_REGION`; Reihenfolge schiff 0, linie 1, kai 2, region 3) ist eine eigene Festlegung; Wirtschaft kennt nur `schiff` = 0 als Sonderfall.
- Zusätzlich angepasst: `investitionen_schiff_kaufen_test.gd` (erwartete Kommandoarten), `nachweis_eingriffe_echt_test.gd` (Wächter nur noch kai/linie), neu `nachweis_erschliessung_echt_test.gd` (GDD AC-57, Teil Region).
- ACs: AC-17, AC-13 (Regionsteil), AC-19, AC-25 durch `investitionen_region_erschliessen_test.gd` belegt.
- Folgearbeit für investitionen/008 bzw. nachweis/024: GDD AC-57 verlangt im selben Fenster zusätzlich `linie_kaufen` mit eigenem Eintrag und ohne Rest bei k = 1; das ist erst mit 008 möglich.
- Festlegung im Code: Kaufart-Nummern `kauf_buchen` schiff 0, linie 1, kai 2, region 3 (`Investitionen.KAUFART_REGION`; linie und kai sind noch nicht im Code). In Story 011 bzw. einem ADR-Nachtrag verankern.
- `RegionErschliessen` bekommt Weltdaten und drei Callables der Hülle als Parameter und greift nicht auf private Felder zu.
- Abschluss (Koordinator, 2026-12-20): Unabhängiges Review CHANGES REQUESTED (Nachweis-Test als AC-57 statt Teil Region benannt, Rücknahme-Test nur über Namen); behoben, RegionErschliessen ohne Zugriff auf private Felder der Hülle. Offen: AC-57 Teil linie_kaufen mit investitionen/008 bzw. nachweis/024; Kaufart-Nummern in Story 011 oder ADR-Nachtrag verankern. Eigene Läufe grün: unit und integration investitionen, unit simulationskern, integration host, nachweis_erschliessung_echt_test, nachweis_eingriffe_echt_test.
