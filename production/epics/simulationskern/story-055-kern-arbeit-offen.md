# Story 055: Kern meldet `arbeit_offen`

> **Epic**: Simulationskern
> **Status**: Ready
> **Layer**: Foundation
> **Type**: Integration
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-14

## Context

**GDD**: `design/gdd/simulationskern.md` (Zeitscheiben, Host-Eingänge)
**Requirement**: W6 nach ADR-0003 §5 (Ergänzung zu ADR-0001)
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Angelegt am 2026-12-14 in der Planung von Sprint 15. Lücke aus `tools/produktion/story_graph.py`: Keine Kern-Story lieferte `arbeit_offen`, deshalb hing `host/story-012` (Leerlaufmodus) am ganzen Epic Simulationskern (Vermerk des technical-director vom 2026-12-14 in host/012). Das Feld `KernStatus.arbeit_offen` existiert (`src/kern/kern_status.gd`), wird aber nirgends gesetzt.

**ADR Governing Implementation**: ADR-0001: Simulationskern (Signatur `arbeit_offen()`, LesesichtPort `kern_status()`); ADR-0003 §5: Host, Hauptschleife und Web-Plattform
**ADR Decision Summary**: Offene Arbeit heißt: Kern im Zustand Nachholen, Nachweis-Vorlauf, laufende Prognose, offener Kontrollverlauf, angemeldeter Ereignisstrom-Abnehmer oder Live mit Rückstand nach der Scheibe. Der Host liest das aus dem Kern-Status und hält dann vollen Takt; Leerlauf gilt nur bei `arbeit_offen == false`.
**ADR Version**: 2026-12-14 (ADR-0001), 2026-12-12 (ADR-0003)

**Engine**: Godot 4.7.2 | **Risk**: MEDIUM

**Control Manifest Rules (this layer)**:
- Required: Ganzzahlen; Fehler nur über FehlerPort; im Kern kein Node, Time, OS, Engine, JavaScriptBridge
- Required: Mit offener Arbeit (`kern_status().arbeit_offen`) setzt der Host `Engine.max_fps = 0` (Host-Seite: host/012)

---

## Acceptance Criteria

- [ ] **AC-1** `Kern.arbeit_offen() -> bool` steht mit der Signatur aus ADR-0001 im Kern. Je Fall aus ADR-0003 §5 belegt ein Test `true`: Nachholen, Nachweis-Vorlauf, laufende Prognose, offener Kontrollverlauf, angemeldeter Ereignisstrom-Abnehmer (Auslegung siehe Implementation Notes) und Live mit Rückstand nach der Scheibe.
- [ ] **AC-2** In Live ohne Rückstand, ohne Prognose, ohne Kontrollverlauf und ohne Abnehmer sowie im Zustand Pausiert liefert `arbeit_offen()` `false`.
- [ ] **AC-3** `kern_status()` (LesesichtPort) füllt `KernStatus.arbeit_offen` mit demselben Wert wie `arbeit_offen()`; ein Test prüft beide Wege für mindestens einen Fall `true` und einen Fall `false`.
- [ ] **AC-4** Der Wert gilt für den Zustand nach der Scheibe: Endet das Nachholen in einem Aufruf von `bild()`, meldet der Kern direkt danach `false`; beginnt ein Nachholen (zum Beispiel nach dem Laden), meldet er direkt danach `true`. So kann der Host in derselben Iteration umschalten (host/012, AC 3).

---
- [ ] **AC-B1** (Befund aus fracht/013, Koordinator 2026-12-14) Fachsysteme erhalten nach dem Laden eine Lesesicht auf ihre eingereihten Ereignisse (oder einen Hook mit den geplanten Ereignissen), damit Fracht `_entsteht_s` und die Invariante „genau ein `fracht_entsteht` je Hafen“ wiederherstellen kann; Test mit geladenem Stand.

- Übertrag aus simulationskern/054 (Teil D, 2026-12-14), ohne Checkbox, im gleichen Wortlaut:
  - AC-B2 (aus 054 AC-B22, Rest von AC-B13) Der erste Platz einer neuen Welt trägt den Abschnitt `kern` mit Seed und Zufall (`GruendungAblauf.kern_hilfen_setzen`, Haken `kern_werte`, heute ungebunden, weil die `BrueckenPort` in `spielstand_kern_neue_welt_test.gd` für `kern` keine Version kennt). Dazu je ein Test: Gründen, dann Laden zieht denselben Zufall wie der ununterbrochene Lauf; `Kern._auf_laden_bereit` übernimmt Seed und Zufall aus dem `LadeStand`; `Spielstand._kern_uebernehmen` füllt beide Felder.
  - AC-B3 (aus 054 AC-B23, Rest aus Teil B) Ein Kontrollauftrag, den der Nachweis erst nach dem Fensterende ablegt, erhält einen Halt; die `Nachholen`-Sicherung am Ereignisrand (`_sicherung_pruefen`) beim Aufholen in Live ist getestet; der Kern liest `live_rueckstand_max_s` aus Klasse B statt über `rueckstand_max_setzen`.
  - AC-B4 (aus 054 AC-B24, Rest aus Teil C) Ein Fork erbt die Journal-Prüfung (`journal_pruefung_setzen`); AC-B16 ist zusätzlich am echten Kern über die Prüfsumme belegt; liefert `RegelWechsel.schlange_neu` null, meldet der Kern einen Startfehler über den FehlerPort statt still auf die alte Schlange zurückzufallen.
  - AC-B5 (Rest von 054 AC-B15, Teil D) Der Kern schreibt die Fensterdaten des Nachweises (`fensterdaten_lesen`) unter `Kern.FENSTER_SCHLUESSEL` in den Platz, und die Abschnittsmigration (`AbschnittMigration`) führt den Schlüssel bis `LadePipeline.Ergebnis.migration` durch; Test: Sichern, dann Laden meldet einen nur dort stehenden Auftrag als `kontrolle_nicht_ermittelt`.

## Implementation Notes

- „Angemeldeter Ereignisstrom-Abnehmer“ steht so in ADR-0003 §5. Wörtlich gelesen hielte jeder angemeldete Abnehmer den Takt dauerhaft hoch. Vor der Umsetzung klärt technical-director die Auslegung (Empfehlung: Abnehmer angemeldet **und** Puffer nicht leer); die gewählte Auslegung steht als Vermerk in dieser Story.
- Die Live-Arbeit (`HauptRechner.hat_arbeit` in Live) liefert simulationskern/054 AC-B12; diese Story nutzt sie.
- Reine Abfrage ohne Nebenwirkung; sie ändert weder Zustand noch Prüfsumme.

---

## Out of Scope

- `Engine.max_fps` und Leerlauf im Host: host/012.
- Messung im Web: host/020.

---

## Files

- `src/kern/kern.gd`
- `src/kern/kern_status.gd`
- `tests/integration/simulationskern/simulationskern_arbeit_offen_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/simulationskern/simulationskern_arbeit_offen_test.gd` — must exist and pass.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/simulationskern/story-006-ports-kommando-lesesicht-strom-nachweis.md` (LesesichtPort, `KernStatus`), `production/epics/simulationskern/story-050-kern-zusammenfuehrung-fork-strom-sonde.md` (Planer, Strom), `production/epics/simulationskern/story-054-kern-zusammenfuehrung-rest.md` (Live-Arbeit AC-B12; `kern.gd` seriell)
- Unlocks: `production/epics/host/story-012-leerlaufmodus.md`
- Vermerk 2026-12-14 (producer, Sprint-15-Planung): Angelegt für die Lücke `arbeit_offen` aus dem Story-Graph; die Kante von host/012 ist auf diese Story verengt.
