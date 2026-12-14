# Story 026: Log-Wiedergabe: entfernter Hafen und fehlender Kauf

> **Epic**: Liniennetz und Takt
> **Status**: Ready
> **Layer**: Core
> **Type**: Integration
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: wird von /dev-story gesetzt

## Context

**GDD**: `design/gdd/liniennetz-und-takt.md` (Edge Cases „Kommandos und Spielstand“; AC-53, AC-54)
**Requirement**: `TR-liniennetz-004`, `TR-liniennetz-002`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Wird ein Kommando aus dem Log wiedergegeben, kann sein Hafen inzwischen aus den Weltdaten entfernt sein, oder in einem Kontrollverlauf fehlt das vorangegangene `linie_kaufen`. Diese Story belegt, dass das Liniennetz beides ohne Absturz und ohne Zählerstand-Änderung behandelt: Das Kommando wird verworfen oder abgelehnt, der Eingriff lautet „nicht ermittelt (Regeländerung)“, das Laden scheitert nicht. Die Kommandoart steht im Log als Name (Befund K1), die Wiedergabe löst sie über die Anmeldung auf.

**ADR Governing Implementation**: ADR-0002: Spielstand und Speicher-Port (Kommando-Format im Journal und Log); ADR-0005 §4
**ADR Decision Summary**: Journal und Log kodieren die Kommandoart als Namen, nicht als Nummer; eine spätere Umnummerierung bricht keinen Spielstand. Die Wiedergabe prüft jedes Kommando erneut gegen den aktuellen Zustand.
**ADR Version**: 2026-12-12

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Keine Besonderheiten über die gemeinsamen Regeln hinaus.

**Control Manifest Rules (this layer)**:
- Required: Kommandoart im Journal und Log als Name; Prüfung beim erneuten Anwenden
- Forbidden: Eine Nummer als Schlüssel im Log
- Guardrail: E bleibt bei verworfenen oder abgelehnten Kommandos der Wiedergabe unverändert

---

## Acceptance Criteria

*Aus `design/gdd/liniennetz-und-takt.md`, auf diese Story zugeschnitten:*

- [ ] **AC-53** GIVEN ein geloggtes `linie_kaufen` mit Häfen [1, 3], Hafen 3 ist entfernt, WHEN die Wiedergabe es erreicht, THEN wird es verworfen, es entsteht keine Kaufzeile, E bleibt unverändert, der Eingriff lautet „nicht ermittelt (Regeländerung)“ und das Laden scheitert nicht.
- [ ] **AC-54 (Wiedergabeteil)** GIVEN ein Kontrollverlauf ohne `linie_kaufen`, gefolgt vom geloggten `takt_setzen`, WHEN er rechnet, THEN wird `takt_setzen` mit `linie_unbekannt` abgelehnt und E bleibt unverändert.
- [ ] Das geloggte `takt_setzen` und `linie_aufloesen` tragen die Kommandoart als Name `takt_setzen` beziehungsweise `linie_aufloesen`; eine Wiedergabe mit geänderter Nummernzuordnung in den Regeldaten liefert dieselbe Wirkung.

---

## Implementation Notes

*Aus den Edge Cases der GDD und ADR-0002 Befund K1:*

- Das Liniennetz liefert die Prüfung; das Verwerfen und die Eingriffsmarkierung gehören dem Kern und dem Nachweis. Die Story prüft das Zusammenspiel am Fixture und ändert Kernlogik nicht.
- AC-53 betrifft ein Kommando von Investitionen (`linie_kaufen`), dessen Teilprüfung `hafen_unbekannt` im Liniennetz entsteht; der Test belegt diesen Weg.

---

## Out of Scope

- Epic `investitionen`: `linie_kaufen`
- Epic `simulationskern`: Wiedergabe und Eingriffsmarkierung selbst

---

## Files

- `tests/integration/liniennetz/liniennetz_log_wiedergabe_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/liniennetz/liniennetz_log_wiedergabe_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/liniennetz/story-004-zustandsabschnitt-schreiben-lesen.md`, `production/epics/liniennetz/story-024-sr-double-und-szenario-lt.md`, `production/epics/simulationskern/story-030-laden-und-journal-wiedergabe.md`, `production/epics/simulationskern/story-033-kontrollverlauf-regel-17.md` (Log-Wiedergabe, Kontrollverlauf), `production/epics/spielstand/story-033-kern-journal-log.md` (Journal-Format)
- Unlocks: None
- Vermerk 2026-12-13 (technical-director): Die Abhängigkeit auf das ganze Epic `simulationskern` ist auf die Stories eingeengt, die diese Story fachlich braucht. Grund: Die Wiedergabe aus dem Log liefert Kern-Story 030, den Kontrollverlauf aus AC mit fehlendem Kauf Kern-Story 033. Die Epic-Kante hielt die Story bis zum Abschluss aller Kern-Stories bis 043 gesperrt.
- Vermerk 2026-12-14 (technical-director): Die Epic-Kante ist auf die Stories eingeengt, die diese Story fachlich braucht. Grund: Das Journal-Format im Kern liefert Spielstand-Story 033. Die Epic-Kante hielt die Story bis zum Abschluss aller Stories des Ziel-Epics gesperrt.
