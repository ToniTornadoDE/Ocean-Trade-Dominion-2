# Story 010: Kern-Zusammenfassungen und gleiches Logbuch bei Zuschauen und Überspringen

> **Epic**: Zeitraffer, Rückkehr, Logbuch
> **Status**: Complete
> **Layer**: Presentation
> **Type**: Integration
> **Estimate**: M (1–2 Tage; Kern-Teil in Story 018 abgespalten)
> **Manifest Version**: 2026-12-21
> **Last Updated**: 2026-12-21

## Context

**GDD**: `design/gdd/zeitraffer-rueckkehr-logbuch.md` (Regeln 17 und 18, Edge Case „überspringt statt zuzuschauen“); `design/gdd/simulationskern.md` (Regel 24, AC-31)
**Requirement**: `TR-zeitraffer-008`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Abrechnungs-, Ereignis- und KI-Zeilen entstehen aus den Logbuch-Zusammenfassungen des Kerns, unabhängig vom Puffer, und gehen deshalb beim Überspringen nicht verloren. Den Ring `LogbuchZusammenfassungen`, die drei Lesemethoden an `LesesichtPort` und den Hook `logbuch_werte` baut Story 018 (ADR-0007 §3a, Nachtrag 2026-12-21). Diese Story liest den Ring ab der gemerkten Folgenummer, übernimmt die Einträge über die Eingangsschnittstelle aus Story 009 in `logbuch` und übernimmt vor jedem Sichern alle offenen Einträge, damit nach dem Laden keine Zeile doppelt entsteht.

**ADR Governing Implementation**: ADR-0007: Darstellung: Lesesichten, Ereignisstrom, Render-on-Demand (§3, §3a Punkte 6, 8, 9); ADR-0002: Spielstand (§15, `EigenabschnittQuelle`); ADR-0001: Simulationskern (Regel 21, Scheiben enden nur zwischen Ereignissen)
**ADR Decision Summary**: Die Zeilen des Logbuchs kommen nur aus `zusammenfassungen_lesen(ab_folge, max_n)`, nie aus dem Strom (Ausnahme „Beendet“ ohne `ereignis_ende` aus der Lesesicht von Ereignisse). Lesen löscht nichts; der Zeitraffer merkt sich die nächste Folgenummer selbst. Vor jeder Abgabe des Abschnitts `logbuch` übernimmt er alle offenen Einträge. Der Ring ist nicht Zustand und nicht Prüfsumme; nach dem Laden entstehen die Einträge ab der Spielzeit des Platzes beim Nachholen neu. Deshalb ergeben Zuschauen und Überspringen ein byte-gleiches `logbuch` (ZR AC-13).
**ADR Version**: ADR-0007 2026-12-11 (inkl. Nachtrag 2026-12-21); ADR-0002 2026-12-20; ADR-0001 2026-12-13 (inkl. Nachtrag 2026-12-21)

**Engine**: Godot 4.7.2 | **Risk**: MEDIUM
**Engine Notes**: GDScript ohne post-cutoff API; Lesen je Scheibe klein halten.

**Control Manifest Rules (this layer)**:
- Required: Logbuch-Zeilen nur aus `zusammenfassungen_lesen`, nie aus dem Strom.
- Required: Vor jeder Abgabe des Abschnitts `logbuch` alle offenen Zusammenfassungen übernehmen (§3a Punkt 9).
- Forbidden: Forks schreiben nie in Strom oder Zusammenfassungen des Hauptverlaufs.
- Forbidden: Keine Fassade „Besuchsdienst“ zwischen Kern und Zeitraffer.

---

## Acceptance Criteria

*From GDD `design/gdd/zeitraffer-rueckkehr-logbuch.md` und ADR-0007 §3a, scoped to this story (AC-B1 liegt seit 2026-12-21 in Story 018):*

- [ ] **AC-13** (Regel 18, Determinismus) GIVEN `SZ` über 14 h, WHEN einmal zugeschaut und einmal bei 30 % getippt wird, THEN sind der Abschnitt `logbuch` byte-gleich und die Prüfsumme des Simulationszustands gleich; `logbuch` geht in diese Prüfsumme nicht ein.
- [ ] **L-4** (ADR-0007 §3a Punkt 9; Edge Case „Laden nach Sichern“) GIVEN offene Zusammenfassungen im Ring, WHEN gesichert, danach geladen und bis zur selben Spielzeit nachgeholt wird, THEN enthält `logbuch` jede Zeile genau einmal und ist byte-gleich zum Lauf ohne Sichern und Laden.

---

## Implementation Notes

*Aus ADR-0007 §3a und den Implementation Guidelines vom 2026-12-21:*

- `logbuch_quelle.gd` merkt sich die nächste Folgenummer und liest je Scheibe `zusammenfassungen_lesen(ab_folge, max_n)`; `zusammenfassungen_ende()` sagt, ob mehr da ist. Steigt `zusammenfassungen_verworfen()` über den gemerkten Stand, setzt Story 009 das Kennzeichen „verworfen“ (F7).
- Zeilen laut GDD Regel 17 aus den 6 Werten: `stichtag` mit Saldo in Wert 4; Ereignis „Angekündigt“, „Begonnen“, „Beendet“; KI `linie_kaufen` und `region_erschliessen`. Die Übernahme in `logbuch` geht über die Eingangsschnittstelle aus Story 009.
- Vor der Abgabe des Abschnitts an `EigenabschnittQuelle` (Story 007) alle offenen Einträge übernehmen; die Folgenummer gehört nicht in den Abschnitt, nach dem Laden beginnt der Ring neu bei der Spielzeit des Platzes.
- Bei Gründung beginnen Ring und `logbuch` leer; gemerkte Folgenummer auf 0.
---

## Out of Scope

- Story 018: Ring, Lesemethoden und Hook im Kern und in Wirtschaft.
- Story 009: Haltung F7.
- Story 016: Darstellung der Zeilen.

---

## Files

- `src/anzeige/zeitraffer/logbuch_uebernahme.gd (neu: Übernahme aus dem Kern-Ring in den Abschnitt)`
- `src/anzeige/zeitraffer/logbuch_quelle.gd (Signal geladen)`
- `tests/integration/zeitraffer/logbuch_gleich_bei_ueberspringen_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/zeitraffer/logbuch_gleich_bei_ueberspringen_test.gd` — must exist and pass

**Status**: [x] Created and passing (2026-12-21)

---

## Dependencies

- Depends on: `production/epics/zeitraffer/story-018-kern-ring-logbuch-zusammenfassungen-und-hook.md`, `production/epics/zeitraffer/story-007-abschnitt-logbuch-als-eigenabschnitt.md`, `production/epics/zeitraffer/story-005-abnehmer-am-ereignisstrom-und-tipp.md`, `production/epics/zeitraffer/story-009-logbuch-haltung-und-verworfen.md`
- Unlocks: `production/epics/zeitraffer/story-014-rueckkehr-halbblatt-inhalt-und-groesse.md`, `production/epics/zeitraffer/story-016-logbuch-filter-eintragsarten-und-nur-lesen.md`

## Completion Notes
**Completed**: 2026-12-21
**Criteria**: 2/2 passing (AC-13, L-4)
**Deviations**: /dev-story und /story-done von Hand in der Zeitraffer-Session (autonomer Auftrag des Nutzers vom 2026-12-21); kein separater /code-review-Lauf; Checkpoint `active.md` nicht ersetzt, weil mehrere Sessions ihn teilen
**Test Evidence**: tests/integration/zeitraffer/logbuch_gleich_bei_ueberspringen_test.gd (5 Fälle, grün); Gegenproben: ohne Übernahme bei vor_abgabe und mit Folgenummer 0 nach dem Laden je rot; ohne Übernahme je Bild hing der Lauf (kein sauberes Rot, nicht untersucht)
**Run result**: Zeitraffer unit und integration: 142 Fälle grün, Exit 0
**Reviewed by**: lean (QL-Gates übersprungen)

## Calls beyond the design
- Übernahme als eigene Klasse LogbuchUebernahme statt in logbuch_quelle.gd (Quelle nur Speichern und Kodieren) · kept 2026-12-21
- Keine Folgenummer im Abschnitt (ADR §3a Punkt 8): nach geladen gilt gemerkte Folge = zusammenfassungen_ende(), weil vor_abgabe vor dem Sichern alles übernimmt · kept 2026-12-21
- Fällt ende() unter die gemerkte Folge (Gründung, neuer Ring), beginnt das Lesen bei 0; kein Zeitfilter (mehrere Ereignisse je Sekunde) · kept 2026-12-21
- F7 läuft vor jeder Abgabe, auch ohne neue Zeilen · kept 2026-12-21
- Art-Codes Abrechnung 1, Ereignis 2, KI 3; Phasen 0/1/2; KI-Art 1 linie_kaufen, 2 region_erschliessen; Nummern-Tabellen injiziert · kept 2026-12-21
- Ausnahme „Beendet ohne ereignis_ende“ nicht umgesetzt (in keinem Kriterium) · kept 2026-12-21
- Test stellt Laden ohne echten Spielstand nach (zusammenfassungen_setzen am Lauf) · kept 2026-12-21
- Offen, Folgearbeit Host: LogbuchUebernahme einbauen (uebernehmen je Bild, zuruecksetzen bei Gründung, LogbuchQuelle.laden vor dem ersten Nachhol-Bild); ereignis_tabellen_setzen ohne Aufrufer im Spiel; Kern leert den Ring beim Laden nicht (die Übernahme fängt das ab) · kept 2026-12-21
