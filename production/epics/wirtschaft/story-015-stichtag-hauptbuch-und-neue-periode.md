# Story 015: Stichtag, Schritte 5 und 6: Hauptbuch, Falten und neue Periode

> **Epic**: Wirtschaft und Abrechnung
> **Status**: Ready
> **Layer**: Core
> **Type**: Logic
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: wird von /dev-story gesetzt

## Context

**GDD**: `design/gdd/wirtschaft-und-abrechnung.md` (Core Rules 9 und 11; Formulas „Periodennummer“; AC-10, AC-24, AC-34, AC-35)
**Requirement**: `TR-wirtschaft-001`, `TR-wirtschaft-002`, `TR-wirtschaft-007`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Die Story ergänzt `stichtag_rechnen` um die Schritte 5 und 6: Die Periode wird als Zeilen je Art in das Hauptbuch gelegt (nur Beträge ≠ 0), danach wird alles mit einer Nummer ≤ `periode_nr − perioden_max` je Art in die Summe seit Spielbeginn gefaltet und gelöscht, Zähler und Kaufmarken werden geleert, und der Index des nächsten Stichtags wird gesetzt. Automatische und manuelle Tilgung gehen gemeinsam in die eine Zeile `tilgung`.

**ADR Governing Implementation**: ADR-0002: Spielstand und Speicher-Port (int64 ohne Bitverlust, Größe des Abschnitts); ADR-0005: Fachsystem-Modulvertrag (§6 Bewegungsobjekte, §10 keine Tags)
**ADR Decision Summary**: Hauptbuch-Zeilen sind Bewegungsobjekte ohne Tags; Summen sättigen bei ±(2^63−1) und melden über `Kern.fehler_melden`.
**ADR Version**: ADR-0002 2026-12-12 · ADR-0005 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Zeilen liegen in typisierten `Array`s; die Faltung läuft nach aufsteigender Periodennummer und Art, damit sie deterministisch bleibt.

**Control Manifest Rules (this layer)**:
- Required: Feste Reihenfolge der Schritte; Listen aufsteigend nach Schlüssel
- Forbidden: Tags in Zeilen; ungeordnete Container
- Guardrail: Höchstens `perioden_max` · 6 Zeilen plus sechs Summen je Konto (84 im MVP)

---

## Acceptance Criteria

*Aus `design/gdd/wirtschaft-und-abrechnung.md`:*

- [ ] **AC-10** GIVEN drei Ablieferungen (1, 1, 2, 10), (1, 1, 3, 5) und (1, 2, 3, 1) in einer Periode, WHEN der Stichtag +21 600 rechnet, THEN hat die Periode 41 531 genau eine `erloes`-Zeile mit 167 000 (70 000 + 85 000 + 12 000) und 16 TEU.
- [ ] **AC-24** GIVEN den Ausgangszustand aus AC-20 (`kasse` 13 600 000, `schuld` 3 600 000, 1 K, Erlöse 1 166 000) mit manuellem `kredit_tilgen(1 000 000)` bei +30 000, WHEN der Stichtag +64 800 rechnet, THEN sind nach dem Tilgen `kasse` 12 600 000 und `schuld` 2 600 000, die Zinsen am Stichtag 26 000, die automatische Tilgung 229 800, danach `kasse` 13 110 200 und `schuld` 2 370 200, und die Periode hat genau eine `tilgung`-Zeile mit 1 229 800.
- [ ] **AC-34** GIVEN per Seam `kasse` = 2^63−1−100, ohne Schiffe, WHEN eine Ablieferung (1, 1, 2, 1) mit 7 000 und danach der Stichtag laufen, THEN ist `kasse` 2^63−1, und E steigt um 1; dasselbe gilt für eine Summe seit Spielbeginn bei 2^63−1−100, in die eine Zeile mit 1 000 gefaltet wird.
- [ ] **AC-35** GIVEN das Szenario aus AC-30 (Story 020) ab +0 und Rechnung bis zum Stichtag +626 400 (`periode_nr` 41 545), WHEN gerechnet wird, THEN ist die Periode 41 531 gefaltet, die Summe seit Spielbeginn ist `erloes` 840 000 (120 TEU) und `betrieb` 200 000, das Hauptbuch hält die Perioden 41 532 bis 41 545 mit 28 Zeilen, und `kasse` ist 28 560 000.

---

## Implementation Notes

- Schritt 5: Zeilen mit `periode_nr = ab_div(t_stichtag, 43200) + 1` (Story 003); die Arten sind `erloes`, `betrieb`, `zins`, `kauf`, `kredit`, `tilgung`; TEU nur bei `erloes`.
- Faltung: alle Zeilen mit Nummer ≤ `periode_nr − perioden_max` je Art in die Summe seit Spielbeginn (Betrag und bei `erloes` TEU), dann löschen. Invariante: Summe seit Spielbeginn plus alle gehaltenen Zeilen ergibt je Art die Summe aller Buchungen (geprüft in Story 016).
- Schritt 6: Periode leeren, Kaufmarken leeren, `t_s` = `t_e`, nächster Stichtag über `naechster_stichtag(t_e)`; in der Stichtagssekunde liefert die Formel den folgenden Stichtag, daher kein Sonderfall.
- Alle Summen laufen über `GeldRechnung` (Story 002); der AC-34-Test nutzt die Seams aus Story 007.
- Die Szenarien AC-30 und AC-35 teilen sich ein Hilfsszenario in `tests/support/wirtschaft/`.

---

## Out of Scope

- Story 016: Abgleich Kasse und Schuld gegen die Buchungen
- Story 017: Ereignisbehandlung
- Story 019: Abschnitt

---

## Files

- `src/systeme/wirtschaft/wirtschaft.gd` (Schritte 5 und 6)
- `tests/unit/wirtschaft/wirtschaft_hauptbuch_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/wirtschaft/wirtschaft_hauptbuch_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/wirtschaft/story-012-kredit-tilgen.md`, `production/epics/wirtschaft/story-014-stichtag-betrieb-saldo-zinsen-tilgung.md`
- Unlocks: `production/epics/wirtschaft/story-016-abgleich-buchfuehrung-und-invarianten.md`, `production/epics/wirtschaft/story-017-ereignis-stichtag.md`, `production/epics/wirtschaft/story-019-abschnitt-schreiben-und-lesen.md`
