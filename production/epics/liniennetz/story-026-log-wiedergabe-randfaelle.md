# Story 026: Log-Wiedergabe: entfernter Hafen und fehlender Kauf

> **Epic**: Liniennetz und Takt
> **Status**: Complete
> **Layer**: Core
> **Type**: Integration
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-14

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

- [x] **AC-53** GIVEN ein geloggtes `linie_kaufen` mit Häfen [1, 3], Hafen 3 ist entfernt, WHEN die Wiedergabe es erreicht, THEN wird es verworfen, es entsteht keine Kaufzeile, E bleibt unverändert, der Eingriff lautet „nicht ermittelt (Regeländerung)“ und das Laden scheitert nicht.
- [x] **AC-54 (Wiedergabeteil)** GIVEN ein Kontrollverlauf ohne `linie_kaufen`, gefolgt vom geloggten `takt_setzen`, WHEN er rechnet, THEN wird `takt_setzen` mit `linie_unbekannt` abgelehnt und E bleibt unverändert.
- [x] Das geloggte `takt_setzen` und `linie_aufloesen` tragen die Kommandoart als Name `takt_setzen` beziehungsweise `linie_aufloesen`; eine Wiedergabe mit geänderter Nummernzuordnung in den Regeldaten liefert dieselbe Wirkung.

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

**Status**: [x] Created, 5 Tests grün

---

## Dependencies

- Depends on: `production/epics/liniennetz/story-004-zustandsabschnitt-schreiben-lesen.md`, `production/epics/liniennetz/story-024-sr-double-und-szenario-lt.md`, `production/epics/simulationskern/story-030-laden-und-journal-wiedergabe.md`, `production/epics/simulationskern/story-033-kontrollverlauf-regel-17.md` (Log-Wiedergabe, Kontrollverlauf), `production/epics/spielstand/story-033-kern-journal-log.md` (Journal-Format)
- Unlocks: None
- Vermerk 2026-12-13 (technical-director): Die Abhängigkeit auf das ganze Epic `simulationskern` ist auf die Stories eingeengt, die diese Story fachlich braucht. Grund: Die Wiedergabe aus dem Log liefert Kern-Story 030, den Kontrollverlauf aus AC mit fehlendem Kauf Kern-Story 033. Die Epic-Kante hielt die Story bis zum Abschluss aller Kern-Stories bis 043 gesperrt.
- Vermerk 2026-12-14 (technical-director): Die Epic-Kante ist auf die Stories eingeengt, die diese Story fachlich braucht. Grund: Das Journal-Format im Kern liefert Spielstand-Story 033. Die Epic-Kante hielt die Story bis zum Abschluss aller Stories des Ziel-Epics gesperrt.

---

## Completion Notes

**Vorgezogen in Sprint 17** (S17-Bahn N), vor dem Abschluss der Kern-Stories bis 043; Grundlage liniennetz/024 (ce09c0e5) und liniennetz/025 (4773c75c).

**Test**: `tests/integration/liniennetz/liniennetz_log_wiedergabe_test.gd` (5 Tests, keine Produktionsänderung).
- AC-53: `test_ac53_kauf_mit_entferntem_hafen_wird_verworfen_e_und_zustand_bleiben_laden_scheitert_nicht`; Gegenprobe `test_ac53_gegenprobe_derselbe_kauf_mit_vorhandenem_hafen_legt_die_linie_an`
- AC-54 (Wiedergabeteil): `test_ac54_kontrollverlauf_ohne_kauf_lehnt_takt_setzen_mit_linie_unbekannt_ab_e_bleibt`
- AC-3 (Name): `test_log_traegt_takt_setzen_und_linie_aufloesen_als_name_und_wiedergabe_gleicht_dem_live_lauf`, `test_eintrag_mit_nummer_als_art_wird_nicht_wiedergegeben`

**Entscheidungen**:
- `linie_kaufen` gehört Investitionen (noch nicht gebaut): ein Test-Double `KaufDouble` im Testfile besetzt die Stelle `investitionen`, prüft über `linie_anlegen_pruefen` des Liniennetzes und legt über `linie_anlegen` an. Entfernter Hafen = Weltdaten ohne Hafen 3.
- AC-53 läuft über `RegelWechsel.journal_anwenden` (Verwurf zur Laufzeit, Marke `verworfen` im Log, Meldung `kontrolle_nicht_ermittelt` mit Grund `regeldaten_geaendert`); der Eingriff „nicht ermittelt (Regeländerung)“ ist diese Meldung am Nachweis.
- Die Regeldaten kennen keine Nummernzuordnung der Kommandoarten; „geänderte Nummernzuordnung“ ist daher nicht darstellbar. Belegt wird: Journal trägt die Art als Text, eine Nummer als Art ist nicht lesbar, Wiedergabe gleicht dem Live-Lauf.
- Test-first: Da die Story keine Produktionslogik ändert, war der Test von Anfang an grün. Die Gegenprobe (Hafen vorhanden -> Kaufzeile) belegt, dass der Test den Unterschied sieht. Eine Mutationsprobe am Kern lief nicht.

**Suite (2026-12-14)**: `tools/ci/run-tests.sh` Exit 105 wegen fremder Parse-Fehler (`Wegplan` nicht gefunden, `tests/unit/fracht/fracht_wegplan_test.gd`, ungetrackte Dateien der Bahn F, noch ohne Klassen-Cache). Eigene Datei einzeln grün (5/5).

**Unabhängiges Review (2026-12-14, Sprint 17 Teil B)**: ADVISORY. Das dritte Kriterium („geänderte Nummernzuordnung in den Regeldaten“) ist nicht wörtlich belegt, weil die Regeldaten keine Nummernzuordnung kennen. Belegt ist die Ersatzaussage: Art als Text im Log, eine Nummer als Art wird nicht gelesen, die Wiedergabe gleicht dem Live-Lauf. GDD/Story-Wortlaut ist anzupassen (Design-Entscheidung, nicht hier).
