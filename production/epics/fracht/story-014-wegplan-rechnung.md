# Story 014: Wegplan rechnen

> **Epic**: Fracht und Nachfrage
> **Status**: Complete
> **Layer**: Core
> **Type**: Logic
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-14

## Context

**GDD**: `design/gdd/fracht-und-nachfrage.md` (Regel 8; AC-25, AC-26, AC-71)
**Requirement**: `TR-fracht-006`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Die Story rechnet den Wegplan eines Besitzers als reine Funktion über die bedienten Linien aus der Liniennetz-Lesesicht: für jeden Hafen und jedes Ziel die erste Linie, ihre Richtung und den Ausstiegshafen. Kriterien in Reihenfolge: wenigste Linien, kürzeste Distanzsumme, kleinere `quelle` der ersten Linie, kleinere Kennung des Ausstiegshafens. Der Plan liegt als abgeleiteter Cache außerhalb des Zustands.

**ADR Governing Implementation**: ADR-0005: Fachsystem-Modulvertrag (§2 Abgeleitetes, §3 Lesesichten); ADR-0001: Simulationskern (Ganzzahl-Pflicht)
**ADR Decision Summary**: Abgeleitetes gehört nicht in den Abschnitt; in der Ableitung liest ein System nur Lesesichten früherer Systeme. Alle Rechnungen sind ganzzahlig, Listen nach Kennung geordnet.
**ADR Version**: ADR-0005 2026-12-11 · ADR-0001 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Lesesichten liefern tiefe Kopien; keine flachen `duplicate()` auf verschachtelten Werten.

**Control Manifest Rules (this layer)**:
- Required: Wegplan nur aus Lesesichten (`LiniennetzApi`/Lesesicht), Iteration in Kennungsreihenfolge
- Forbidden: Wegplan im Zustandsabschnitt; konkrete Klasse des Liniennetzes
- Guardrail: Zeitverhalten des Neubaus ist offen; die Rechnung ist ein kürzester-Weg-Lauf über höchstens 12 Linien je Besitzer

---

## Acceptance Criteria

*Aus `design/gdd/fracht-und-nachfrage.md`:*

- [x] **AC-25** GIVEN Netz `WP`, WHEN der Wegplan von Besitzer 1 rechnet, THEN gilt die Tabelle (1→5 über Q `hin`, Ausstieg 5; 3→5 über M `hin`; 1→3 über L `hin` bei Gleichstand 300; 2→5 über L, Ausstieg 3; 2→6 über L, Ausstieg 3; 5→1 über Q `rueck`; 4→1 über M `rueck`, Ausstieg 3).
- [x] **AC-26 (Besitzer 2 und unbediente Linie)** GIVEN `WP`, WHEN der Wegplan von Besitzer 2 rechnet, THEN führt 5→6 über N `hin` mit Ausstieg 6, und für 1→3 meldet die Lesesicht „kein Weg“; mit `linie_bedient(M, nein)` führt 3→5 über Q `hin` (360 sm), und 4→1 meldet „kein Weg“.
- [x] **AC-71** GIVEN Fixture `WG`, WHEN der Wegplan von Besitzer 1 für 1→4 rechnet, THEN sind beide Wege gleich (2 Linien, 200 sm, erste Linie A); es gilt die kleinere Kennung des Ausstiegshafens (A `rueck`, Ausstieg 2). Mit vertauschter Anlegereihenfolge von B und C ist das Ergebnis dasselbe.

---

## Implementation Notes

- Eingabe: die aktiven, bedienten Linien des Besitzers mit Hafenfolge und die Distanzen aus den Weltdaten; Ausgabe: `Wegplan` mit Abfragen `erste_linie(hafen, ziel)`.
- Pendellinie läuft jeden Hafen genau einmal je Richtung; der Ausstiegshafen legt die Richtung fest.
- Die Funktion ist deterministisch und unabhängig von der Anlegereihenfolge, soweit nicht `quelle` zählt.

---

## Out of Scope

- Story 015: Wann neu gerechnet wird und der Zähler `wegplan_rechnungen`
- Story 016: Folgen für wartende Ladung
- Story 017: Neubau nach dem Laden

---

## Files

- `src/systeme/fracht/wegplan.gd` (neu)
- `tests/unit/fracht/fracht_wegplan_test.gd` (neu)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/fracht/fracht_wegplan_test.gd` — must exist and pass

**Status**: [x] `tests/unit/fracht/fracht_wegplan_test.gd` (7 Fälle, grün)

---

## Dependencies

- Depends on: `production/epics/fracht/story-001-ladung-kennung-zustand.md`, `production/epics/fracht/story-005-testgeruest-fixtures-und-doubles.md`; `production/epics/liniennetz/story-022-lesesicht-je-linie.md` (Lesesicht je Linie mit Hafenfolge); `production/epics/weltdaten/story-007-welt-leser.md` (Distanzen)
- Unlocks: Stories 015, 016, 017, 018
- Vermerk 2026-12-13 (technical-director): Die Abhängigkeit auf das ganze Epic `liniennetz` ist auf die Stories eingeengt, die diese Story wirklich braucht (API, Lesesicht, Meldung oder fertiges System laut Klammerangabe). Das ganze Epic enthielt Stories, die selbst wieder auf diese Story warten, und schloss damit einen Zyklus im Abhängigkeitsgraphen.
- Vermerk 2026-12-14 (technical-director): Die Epic-Kante ist auf die Stories eingeengt, die diese Story fachlich braucht. Grund: Distanzen liest der Welt-Leser aus Weltdaten-Story 007. Die Epic-Kante hielt die Story bis zum Abschluss aller Stories des Ziel-Epics gesperrt.

---

## Completion Notes

**Abgeschlossen**: 2026-12-14 (in Sprint 17 vorgezogen; Bahn F).

- `Wegplan.rechnen(linien: Array[LiniennetzLesesicht.LinienSicht], welt: WeltLeser) -> Wegplan`, Abfrage `erste_linie(hafen, ziel) -> Wegplan.Eintrag` (Kopie; `null` = kein Weg). Eintrag: `linie` (quelle), `richtung`, `ausstieg`, `linien`, `distanz_sm`.
- Verfahren: Etappen je Linie und Paar (i < j) in beiden Richtungen; Kosten (Linien, sm) lexikografisch je Ziel bis Stillstand relaxiert; je Hafen beste erste Etappe nach (Kosten, quelle, Ausstieg). Keine Zeit, kein Zufall, nur Ganzzahlen.
- Entscheidung: Der Aufrufer filtert aktive, bediente Linien eines Besitzers (Filter und Zähler gehören zu Story 015). Der Wegplan kennt keinen Besitzer.
- Entscheidung: Bei gleicher Kostenlage in einer Folgeetappe zählt nur die erste Etappe (nur sie wird ausgegeben). Ein Tausch von B und C in WG ändert AC-71 nicht; bei anderen Paaren darf `quelle` den Ausstieg ändern (GDD: „soweit nicht `quelle` zählt“).
- Laufzeit: je Ziel Relaxierung über alle Etappen; bei höchstens 12 Linien je Besitzer klein. Keine Messung (Zeitverhalten laut Story offen).
- Suite: `res://tests/unit/fracht` grün. Gesamtsuite zum Zeitpunkt rot durch fremden Parse-Fehler in `tests/unit/engpass/engpass_kais_setzen_pruefung_test.gd` (Bahn E), nicht von dieser Story.
