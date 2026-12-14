# Story 054: Kern-Zusammenführung Rest: Budget, Halte, Live-Arbeit und Log-Schalter

> **Epic**: Simulationskern
> **Status**: Ready
> **Layer**: Foundation
> **Type**: Integration
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-14

## Context

**GDD**: `design/gdd/simulationskern.md` (Regeln 14, 17, 22, 24, 26; Formulas `scheiben_budget`)
**Requirement**: `TR-kern-009`, `TR-kern-010`, `TR-kern-013`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Ausgelagert aus simulationskern/story-050 an der Schnittlinie von Sprint 14 (`production/sprints/sprint-014.md`): Die Teile A bis C von 050 haben Planer, Fork, Strom und Sonde verdrahtet; die hier gesammelten Reste kamen in den Teilen A und B sowie aus spielstand/047 hinzu. Die ACs behalten ihre Nummern aus 050, damit Verweise gültig bleiben.

**ADR Governing Implementation**: ADR-0001 Entscheidungen 1, 3, 4 und 7; ADR-0002 §6
**ADR Decision Summary**: Der Kern rechnet über den `RechenPlaner` mit Budget je Anteil, setzt Halte der Kontrollaufträge selbst, meldet „woanders“ aus jeder Schreibantwort und schreibt das Log ab `log_beginn` (Regel 14).
**ADR Version**: 2026-12-14 (ADR-0001, ADR-0002)

**Engine**: Godot 4.7.2 | **Risk**: HIGH

**Control Manifest Rules (this layer)**:
- Required: Ganzzahlen; Fehler nur über FehlerPort; im Kern kein Node, Time, OS, Engine, JavaScriptBridge
- Forbidden: Forks berühren Journal, Speicher oder Ereignisstrom

## Acceptance Criteria

- [ ] **AC-B8** (Koordinator 2026-12-14, aus spielstand/047) Der Schalter `Kern.log_voll` (Standard false; true schreibt das ganze Log statt ab `log_beginn` nach Regel 14) ist für Golden-Run und CI-Bau verdrahtet oder bewusst aus `KernEinstellungen` gesteuert; ein Test belegt, dass der Golden-Run-Bau ihn so setzt, wie sk/043 es erwartet.
- [ ] **AC-B9** (Koordinator 2026-12-14, aus Teil A) Das Schreibergebnis `woanders_geoeffnet` von `welt_anlegen` erreicht `Generation` (heute hört `Generation` nur auf `geschrieben`, `GruendungAblauf` nur auf `welt_angelegt`): GIVEN eine Gründung, deren `welt_anlegen` mit „woanders“ endet, THEN geht der Kern nach Pausiert mit `GRUND_WOANDERS`, und `Generation` meldet genau einmal.
- [ ] **AC-B10** (Koordinator 2026-12-14, aus Teil B) `Nachholen.scheibe_rechnen` nimmt ein Budget je Aufruf an, damit der Hauptrechner des `RechenPlaner` seinen Anteil nicht über den Vorlauf hinaus überzieht; Test: bei `vorlauf_anteil` 50 rechnet der Hauptrechner je Scheibe höchstens die Hälfte des Budgets (Änderung in `src/kern/nachholen.gd`).
- [ ] **AC-B11** (aus Teil B) Der Kern setzt `KontrollAuftrag.halt` selbst und schließt Fenster auch im Nachholen (`rechnen_bis` bzw. Fenstergrenze), sodass AC-70 am echten Kern ohne von Hand gesetzte Halte belegt ist.
- [ ] **AC-B12** (aus Teil B) `HauptRechner.hat_arbeit` gilt auch in Live, sobald der Kern einen Live-Ereignislauf hat; dazu ein Test für die Reihenfolge Nachholen vor Kontrolle.
- [ ] **AC-B13** (aus 050 Teil C) Laden und Gründung geben den Welt-Seed an den Kern (`welt_seed_setzen` entfällt als vorläufiger Setter oder wird aus dem Ladeweg gerufen); bei der Gründung startet der Zufall neu, und der Zufallszustand steht im Spielstand, sodass ein geladener Stand denselben Zufall zieht wie der ununterbrochene Lauf.
- [ ] **AC-B14** (aus 050 AC-B5 (d)) `RegelWechsel.journal_anwenden` prüft die Gültigkeit eines Journal-Kommandos zum Zeitpunkt seines Laufs statt beim Laden (Vorprüfung im `EreignisLauf` vor `kommando_anwenden`); offen ist, wie ein dann verworfenes Kommando aus dem schon vergebenen Log-Index verschwindet (Log-Eintrag entfällt laut Story 041).
- [ ] **AC-B15** (aus 050 AC-B5 (b)) Der Kern meldet Aufträge, die nur in den Fensterdaten des Nachweises stehen, als `kontrolle_nicht_ermittelt`; dazu braucht `NachweisPort` ein festes Format der Fensterdaten, und `Spielstand.lade_stand_bauen` muss `LadeStand.fensterdaten` füllen (spielstand-Lane).

## Files

- `src/kern/kern.gd`, `src/kern/nachholen.gd`, `src/kern/kontroll_verwaltung.gd`, `src/kern/generation.gd`, `src/kern/gruendung_ablauf.gd`
- Tests unter `tests/integration/simulationskern/`

## Test Evidence

**Status**: [ ] Not yet created

## Completion Notes

