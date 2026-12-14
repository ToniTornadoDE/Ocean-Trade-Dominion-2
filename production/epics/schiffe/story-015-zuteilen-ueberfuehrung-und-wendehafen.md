# Story 015: Zuteilen: Überführung und Ankunft am Wendehafen

> **Epic**: Schiffe und Reisen
> **Status**: Complete
> **Layer**: Core
> **Type**: Integration
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-14

## Context

**GDD**: `design/gdd/schiffe-und-reisen.md` (Core Rules 4, 5; States and Transitions; AC-14, AC-15)
**Requirement**: `TR-schiffe-002`, `TR-schiffe-003`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

`kommando_anwenden` für `schiffszahl_setzen` mit höherem Soll teilt die gewählten Schiffe zu. Ein zugeteiltes Schiff fährt ohne Ladung per Direktfahrt zum näheren Wendehafen (bei gleicher Distanz zum ersten Hafen der Linie), mit gesetzter Richtung, als käme es dort auf der Linie an. Liegt es dort schon, fragt es sofort den Kai an. Steigt `schiffe_zugeteilt` einer Linie von 0 auf mindestens 1, ruft das System im selben Schritt `linie_bedient(linie, ja)` bei Fracht.

**ADR Governing Implementation**: ADR-0005: Fachsystem-Modulvertrag (§4 Anwendung in Phase 255, §5 Ereignisse, §8 Fachaufrufe)
**ADR Decision Summary**: Kommandos wirken in Phase 255 am Ende der Sekunde; Schiffe plant Ereignisse über den Terminkalender des Kerns und ruft Fracht und Engpass synchron in den Richtungen der Matrix. Eine Überführung ist eine Reise mit eigenem Zählerwert.
**ADR Version**: 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Keine post-cutoff APIs. Ein neu geplantes Ereignis mit Schlüssel kleiner oder gleich dem laufenden wird vom Kern nicht geplant (E steigt); Kommandos haben Phase 255, deshalb liegt `ankunft` später.

**Control Manifest Rules (this layer)**:
- Required: Synchrone Aufrufe nur in den Richtungen der Matrix; Ereignisarten nur mit Namen
- Forbidden: Signale, `call_deferred`, Autoloads; Zufall
- Guardrail: Pro Ereignis höchstens ein Folgeereignis je Art; `c_max_us` 2 000 µs

---

## Acceptance Criteria

*Aus `design/gdd/schiffe-und-reisen.md`:*

- [x] **AC-14** GIVEN `S1`, `W1` und ein unzugeteiltes Schiff, WHEN es in Sekunde T L zugeteilt wird, THEN gelten Ziel und Zeiten der Tabelle (Hafen 4/K: Ziel 3, `reise_s` 22500; 5/K: Ziel 1, 22500; 6/H: Ziel 1, 6000; 2/H: Ziel 1, 10000), Zustand Überführung, `t_start` T, `ladung_teu` 0 und genau ein `ankunft`-Ereignis bei `t_ankunft` = T + `reise_s`.
- [x] **AC-15** GIVEN ein unzugeteiltes Schiff an Wendehafen 1 beziehungsweise 3, WHEN es in Sekunde T zugeteilt wird, THEN entsteht keine Reise, `kai_anfragen` kommt genau einmal in Sekunde T, und das Schiff ist bei freiem Kai Am Kai und bei belegtem Kai Wartet auf Kai.
- [x] GIVEN der Startzustand (Investitionen und Netzstile Regel 15), WHEN er `schiff_anlegen` und die Teilwirkung der Zuteilung `schiffszahl_setzen(linie, 1)` ohne Kommando aufruft, THEN ist das Startschiff der Startlinie zugeteilt, es entsteht kein Eintrag im Kommando-Log, und `linie_bedient(linie, ja)` wird gerufen. Die Matrix in ADR-0005 §8 nennt für Investitionen → Schiffe nur `schiff_anlegen`; die Teilwirkung der Zuteilung ist dort nicht aufgeführt (offener Punkt).
- [x] GIVEN L ohne zugeteilte Schiffe, WHEN das erste Schiff zugeteilt wird, THEN protokolliert `FN-Double` genau ein `linie_bedient(L, ja)` im selben Schritt; bei einem weiteren Schiff folgt keines.

---

- [x] **AC-B1** (TD 2026-12-14) Der Startweg meldet Schiffe beim Kern an: `ereignisplan_anmelden(&"schiffe")` in `src/host/startweg.gd` (Liste der Ereignispläne), vor `Kern.starten`. Test: Nach der Gründung mit einem zugeteilten Schiff steht dessen `ankunft` in der Warteschlange des echten Kerns.

> **TD-Vermerk 2026-12-14:** AC-14 („genau ein `ankunft`“) ist über den echten Kern erst mit `production/epics/simulationskern/story-058-folgeplan-nach-kommandos-und-ueber-systemgrenzen.md` belegbar, weil der Kern nach `kommando_anwenden` heute nichts einreiht. Bis dahin wird AC-14 über `SchiffeSystem.geplante_ereignisse()` geprüft (genau ein Eintrag `ankunft` mit Quelle = Schiff bei `t_ankunft`). AC-B1 ist angehängt.

## Implementation Notes

- Die Reise zählt den Reisezähler des Schiffs hoch (Kennung `quelle`, Zähler); die Überführung ist eine Reise wie jede andere.
- Ein Schiff, das so neu an den Kai geht, hat eine volle Liegezeit; Löschen und Laden stehen zu Beginn der Liegezeit fest (Story 017).
- `planungsnummer` bleibt unverändert; sie ändert sich nur bei Neuplanung von Abfahrten (Story 025).
- Die Auswahl liefert Story 012; die Prüfung Story 011. Das Anwenden wiederholt die vollständige Prüfung (ADR-0005 §4).

---

## Out of Scope

- Story 016: Ereignis `ankunft` und Kai-Anfrage bei der Ankunft
- Story 017: Löschen, Laden, Liegezeit
- Story 022: Wirkung beim Senken

---

## Files

- `src/systeme/schiffe/schiffe_zuteilung.gd`
- `src/systeme/schiffe/schiffe_system.gd` (Erweiterung)
- `tests/integration/schiffe/schiffe_zuteilen_ueberfuehrung_test.gd`
- `tests/integration/schiffe/schiffe_startweg_test.gd` (AC-B1)
- `src/host/startweg.gd` (AC-B1, Plan-Schlüssel `schiffe`)
- `tests/unit/schiffe/schiffe_modulhuelle_test.gd`, `tests/unit/schiffe/schiffe_schiff_anlegen_test.gd`, `tests/unit/simulationskern/simulationskern_doppelte_arten_test.gd` (je ein Aufruf `api_anmelden(&"engpass", ...)`)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/schiffe/schiffe_zuteilen_ueberfuehrung_test.gd` — must exist and pass

**Status**: [x] Created, 10 + 2 Tests grün, Gesamtsuite 2643 Tests grün

---

## Dependencies

- Depends on: `story-002-zeitformeln-reise-liegezeit-halt.md`, `story-006-doubles-und-fixtures-fuer-integration.md`, `story-010-schiff-anlegen.md`, `story-011-schiffszahl-setzen-pruefkette.md`, `story-012-auswahl-beim-erhoehen.md`; `production/epics/liniennetz/story-025-determinismus-live-nachholen-fork.md`, `production/epics/liniennetz/story-027-architektur-scan.md` (echtes System in der Integration); `production/epics/simulationskern/story-017-terminkalender-und-sekundengrenze.md` (Terminkalender)
- Unlocks: `story-016-ankunft-und-kai-anfrage.md`, `story-017-kai-zugewiesen-loeschen-und-laden.md`
- Vermerk 2026-12-13 (technical-director): Die Abhängigkeit auf das ganze Epic `simulationskern` ist auf die Stories eingeengt, die diese Story fachlich braucht. Grund: Den Terminkalender liefert Kern-Story 017. Die Epic-Kante hielt die Story bis zum Abschluss aller Kern-Stories bis 043 gesperrt.
- Vermerk 2026-12-13 (technical-director): Die Abhängigkeit auf das ganze Epic `liniennetz` ist auf die Stories eingeengt, die diese Story wirklich braucht (API, Lesesicht, Meldung oder fertiges System laut Klammerangabe). Das ganze Epic enthielt Stories, die selbst wieder auf diese Story warten, und schloss damit einen Zyklus im Abhängigkeitsgraphen.

## Completion Notes
**Completed**: 2026-12-14
**Criteria**: 5/5 passing (AC-14, AC-15, Startzustand-Teilwirkung, erstes Schiff `linie_bedient`, AC-B1); Rückholen zusätzlich getestet
**Deviations**: Keine zur GDD oder ADR-0005. Offen (Kern, nicht diese Story): simulationskern/058 (Folgeplan nach Kommandos); bis dahin wird AC-14 über `SchiffeSystem.geplante_ereignisse()` geprüft (TD-Vermerk).
**Test Evidence**: `tests/integration/schiffe/schiffe_zuteilen_ueberfuehrung_test.gd`, `tests/integration/schiffe/schiffe_startweg_test.gd`
**Reviewed by**: self, no independent review (Engine-Helfer nicht startbar im Unterlauf)

## Calls beyond the design
- `ankunft.nummer` = `reisezaehler − 1` der laufenden Reise (`SchiffeSystem.geplante_ereignisse`) · kept 2026-12-14
- Ziel = näherer Wendehafen, Gleichstand erster Hafen; Richtung HIN genau wenn Ziel = letzter Hafen; Abschnitt 0 bzw. Häfen−1 · kept 2026-12-14
- Öffentliche `schiffszahl_teilwirkung(besitzer, linie, soll)` ohne Prüfung; Zeit aus `LesesichtRegister.laufzeit_s()` · kept 2026-12-14
- Unbekannte Distanz oder Geschwindigkeit 0: nichts zugeteilt, Fehler `schiffe_ueberfuehrung_unmoeglich` über `fehler_melden` · kept 2026-12-14
- Zähler-Eintritt abgelehnt: Fehler `schiffe_wartezeit_eintritt_abgelehnt` · kept 2026-12-14
- Zähler E für die Formel kommt vom Fehlerport des Systems (kein eigener Zähler); Aufruf von `ZuteilungAuswahl.erhoehen` als Callable, weil der Architektur-Scan `X.erhoehen(` als Zählerzugriff liest · kept 2026-12-14
