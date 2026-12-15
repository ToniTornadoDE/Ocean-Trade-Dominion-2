# Story 027: Phasenreihenfolge und Kommandosekunde

> **Epic**: Schiffe und Reisen
> **Status**: Complete
> **Layer**: Core
> **Type**: Integration
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-15

## Context

**GDD**: `design/gdd/schiffe-und-reisen.md` (Vertrag mit dem Simulationskern: Phasen; Edge Cases „Kommando in derselben Sekunde“; AC-37, AC-38, AC-39)
**Requirement**: `TR-schiffe-003`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Innerhalb einer Sekunde wird zuerst ein Kai frei (`liegezeit_ende`, Phase 20), dann legen Schiffe ab (`abfahrt`, Phase 30), dann kommen Schiffe an (`ankunft`, Phase 40); Kommandos laufen in Phase 255 nach allen Ereignissen. Kommt eine Zeit aus einem Kommando und ist gleich der aktuellen Sekunde, läuft die Abfahrt in Phase 30 der nächsten Sekunde, weil der Kern kleinere Schlüssel ablehnt.

**ADR Governing Implementation**: ADR-0005: Fachsystem-Modulvertrag (§5 Ereignisarten und Phasen); ADR-0001: Simulationskern (Entscheidung 1, Ereigniswarteschlange)
**ADR Decision Summary**: Die Warteschlange ordnet nach (Zeit, Phase, Quelle, Nummer); Kommandos haben Phase 255 und Quelle 0. Phasen und IDs stehen in der Regeldatei der Ereignisarten, nie im Code.
**ADR Version**: 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Keine post-cutoff APIs. Der Test liest Phasen aus der Regeldatei der Ereignisarten, nicht aus Literalen.

**Control Manifest Rules (this layer)**:
- Required: Namen statt IDs und Phasen im Code
- Forbidden: Planung eines Ereignisses mit kleinerem oder gleichem Schlüssel
- Guardrail: E bleibt unverändert, wo das GDD es verlangt

---

## Acceptance Criteria

*Aus `design/gdd/schiffe-und-reisen.md`:*

- [x] **AC-37** GIVEN an Hafen 2 mit einem Kai in Sekunde t `liegezeit_ende` von A, `abfahrt` von B, `ankunft` von C, eingefügt in der Folge C, B, A, WHEN t läuft, THEN ist die Reihenfolge A (Phase 20), B (30), C (40), `kai_freigeben` von A kommt vor `kai_anfragen` von C, und C ist Am Kai. Kommen zwei Schiffe in derselben Sekunde an, erhält die kleinere `quelle` den Kai. Ein Reservieren in Phase 20 mit Ergebnis t führt zur Abfahrt in Phase 30 derselben Sekunde, E bleibt unverändert.
- [x] **AC-38** GIVEN L mit genau zwei Schiffen, S1 mit `ankunft` und S2 Wartet auf Abfahrt mit `abfahrt` in Sekunde t, WHEN in t `soll` 1 angenommen wird, THEN wirkt das Kommando in Phase 255 nach beiden Ereignissen: S1 (Am Kai) wird `ausscheidend`, S2 (Fährt) bleibt zugeteilt.
- [x] **AC-39** GIVEN `letzte_gefahren` −1 und ein Taktwechsel auf `takt_s` 21600 mit n = 1 in Sekunde 1794110000, WHEN `abfahrten_neu` 1794110001 liefert, THEN läuft die Abfahrt in Phase 30 von 1794110001. WHEN eine Attrappe von Liniennetz und Takt die Kommandosekunde 1794110000 liefert, THEN läuft die Abfahrt ebenfalls in Phase 30 von 1794110001, und E bleibt unverändert.

---

## Implementation Notes

- Im zweiten Fall von AC-39 plant Schiffe das Ereignis nicht bei der Kommandosekunde, sondern bei der nächsten; der Kern lehnt kleinere Schlüssel ohnehin ab, das System vermeidet den Fehler selbst.
- Die Attrappe für Liniennetz stellt die Zeit der Kommandosekunde ein; sie gehört in `tests/support/fakes/` neben die Doubles aus Story 006.

---

## Out of Scope

- Story 025: Neuplanung bei Taktwechsel
- Story 023: Ausscheiden

---

## Files

- `src/systeme/schiffe/schiffe_abfahrten_neu.gd` (geändert: Planungssekunde `maxi(zeit, t_jetzt + 1)`)
- `tests/support/fakes/liniennetz_double.gd` (neu)
- `tests/integration/schiffe/schiffe_phasen_test.gd` (neu)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/schiffe/schiffe_phasen_test.gd` — must exist and pass

**Status**: [x] `tests/integration/schiffe/schiffe_phasen_test.gd` (4 Tests, grün)

---

## Dependencies

- Depends on: `story-021-umlauf-durchlauf.md`, `story-023-ausscheiden-und-zurueckholen.md`, `story-025-abfahrten-neu-takt-und-storno.md`; `production/epics/simulationskern/story-016-ereignisschluessel-und-warteschlange.md` (Warteschlange und Schlüssel)
- Unlocks: `story-028-zustandsuebergaenge-gesamt.md`
- Vermerk 2026-12-13 (technical-director): Die Abhängigkeit auf das ganze Epic `simulationskern` ist auf die Stories eingeengt, die diese Story fachlich braucht. Grund: Warteschlange und Schlüssel liefert Kern-Story 016. Die Epic-Kante hielt die Story bis zum Abschluss aller Kern-Stories bis 043 gesperrt.

## Completion Notes
**Completed**: 2026-12-15
**Criteria**: 3/3 passing (AC-37, AC-38, AC-39), je durch `schiffe_phasen_test.gd` belegt
**Deviations**: None. Der Test nutzt die echte `EreignisWarteschlange` mit den Phasen aus `regeldaten.json` (Muster von `engpass_phasenfolge_test.gd`), nicht den ganzen Kern; das Kommando wird als Ereignis der Phase 255, Quelle 0 eingereiht und über `kommando_anwenden` ausgeführt.
**Test Evidence**: `tests/integration/schiffe/schiffe_phasen_test.gd`; Gesamtsuite 3058 Tests, 0 Fehler, Exit 0
**Reviewed by**: self, no independent review (code-review-Phasen selbst gelesen und angewandt; kein Engine-Helfer gestartet)

Rot gesehen: Der zweite Teil von AC-39 schlug vor der Korrektur fehl (`t_abfahrt` = Kommandosekunde, Kern lehnt den Schlüssel ab). AC-37 und AC-38 waren schon mit dem bestehenden Code grün; sie sichern das Verhalten ab.

## Calls beyond the design
- Korrektur als Untergrenze `maxi(zeiten[i], t_jetzt + 1)` für jede von `abfahrten_neu` gelieferte Zeit, nicht nur bei Gleichheit (`schiffe_abfahrten_neu.gd`) · kept 2026-12-15
- `LiniennetzDouble` liefert ohne Einstellung `t_jetzt` (Kommandosekunde) von `abfahrten_neu` und `t_bereit` beim Reservieren · kept 2026-12-15
- Testlinie L hat die Häfen [2, 3], damit Hafen 2 Wendehafen ist (Reservieren in Phase 20) · kept 2026-12-15
- Der Test bindet die Attrappe per `preload` ein (stabil bei veraltetem Klassen-Cache) · kept 2026-12-15
