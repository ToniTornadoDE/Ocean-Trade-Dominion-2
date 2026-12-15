# Story 029: Neue Regeldaten wirken erst ab der nächsten Reise oder Liegezeit

> **Epic**: Schiffe und Reisen
> **Status**: Complete
> **Layer**: Core
> **Type**: Integration
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-15

## Context

**GDD**: `design/gdd/schiffe-und-reisen.md` (Edge Cases „Daten und Grenzen“; AC-40)
**Requirement**: `TR-schiffe-011`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Beim Laden mit anderen Regeldaten bleiben bereits geplante Ankünfte und Liegezeitenden bestehen. Neue Werte gelten ab der nächsten Reise oder Liegezeit. Eine gesunkene `kapazitaet` lässt Posten an Bord (Story 018). Sinkt `flotte_max` unter den Bestand, bleibt der Bestand, und `schiff_anlegen` wird abgelehnt (Story 010).

**ADR Governing Implementation**: ADR-0002: Spielstand und Speicher-Port (§9 Feste Ladereihenfolge, Schritt 7); ADR-0004: Regeldaten, Weltdaten und Datenformat (§9 Regeldaten-Deploy)
**ADR Decision Summary**: Der Kern übernimmt den Zustand zu Schritt 7 der Ladereihenfolge; bei anderer Regeldaten-Version gelten neue Werte erst ab dann, geplante Ereignisse bleiben. Ein Deploy mit neuer `regeldaten_version` verwirft nur Zwischenstände und offene Kontrollverläufe.
**ADR Version**: 2026-12-12 (ADR-0002), 2026-11-23 (ADR-0004)

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Keine post-cutoff APIs. Der Test nutzt den Fake-Speicher und die Fake-Regeldaten des Epics `simulationskern` und `spielstand`.

**Control Manifest Rules (this layer)**:
- Required: Regeldaten werden nur gelesen; Zustand speichert abgeleitete Zeiten, nicht die Regeldaten
- Forbidden: Neuberechnung geplanter Ereignisse beim Laden
- Guardrail: Ladereihenfolge nach ADR-0002 §9

---

## Acceptance Criteria

*Aus `design/gdd/schiffe-und-reisen.md`:*

- [x] **AC-40** GIVEN S1 in Fahrt mit `t_ankunft` X und S2 Am Kai mit Liegezeitende Y, WHEN Regeldaten mit `zeit_faktor_pm` 250 und `grund_s` 600 geladen werden, THEN bleiben X und Y; die nächste Reise von K über 200 sm dauert 15000 s, die nächste leere Liegezeit 600 s.
- [x] GIVEN ein Spielstand, der mit den Regeldaten `S1` gespeichert wurde, WHEN er mit geänderten Regeldaten geladen wird und ein Schiff später ankommt, THEN stimmen die geplanten Ereignisse mit den gespeicherten Zeiten überein, und die Prüfsumme nach dem Laden gleicht der vor dem Speichern.

---

## Implementation Notes

- Schiffe speichert `t_ankunft`, `t_abfahrt` und das Liegezeitende, nicht die Formelparameter; deshalb ändert ein Wechsel der Regeldaten nur künftig gerechnete Zeiten.
- Die Wiederaufnahme der geplanten Ereignisse nach dem Laden macht der Kern (Warteschlange im Zustand); diese Story prüft nur, dass Schiffe nichts neu plant.

---

## Out of Scope

- Story 001: Prüfung der Werte
- Story 010: `flotte_max` unter dem Bestand
- Story 018: gesunkene `kapazitaet`
- Epic `spielstand`: der Ladevorgang selbst

---

## Files

- `tests/integration/schiffe/schiffe_regeldaten_wechsel_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/schiffe/schiffe_regeldaten_wechsel_test.gd` — must exist and pass

**Status**: [x] Erstellt, 4 Tests grün

---

## Dependencies

- Depends on: `story-001-regeldaten-schiffe-pruefen.md`, `story-008-zustandsabschnitt-schreiben-lesen-kopieren.md`, `story-018-ladung-pruefen-und-zurueckgeben.md`, `story-021-umlauf-durchlauf.md`; `production/epics/spielstand/story-010-ladepipeline-plaetze-lesen.md`, `production/epics/spielstand/story-030-kern-laden-uebernahme.md` (Ladepipeline), `production/epics/simulationskern/story-010-fake-speicher.md`, `production/epics/simulationskern/story-041-regeldaten-aenderung-beim-laden.md` (Fake-Speicher, geänderte Regeldaten beim Laden)
- Unlocks: `story-031-determinismus-standardszenario.md`
- Vermerk 2026-12-13 (technical-director): Die Abhängigkeit auf das ganze Epic `simulationskern` ist auf die Stories eingeengt, die diese Story fachlich braucht. Grund: Die Story prüft geänderte Regeldaten beim Laden; das liefert Kern-Story 041, den Fake-Speicher Kern-Story 010. Die Epic-Kante hielt die Story bis zum Abschluss aller Kern-Stories bis 043 gesperrt.
- Vermerk 2026-12-14 (technical-director): Die Epic-Kante ist auf die Stories eingeengt, die diese Story fachlich braucht. Grund: Die Ladepipeline liefern Spielstand-Story 010 (Plätze lesen) und 030 (Kern-Laden). Die Epic-Kante hielt die Story bis zum Abschluss aller Stories des Ziel-Epics gesperrt.

## Completion Notes
**Completed**: 2026-12-15
**Criteria**: 2/2 passing
**Deviations**: None. Advisory: Der Test stellt Ereignisse über `ereignis_behandeln` aus `geplante_ereignisse()` zu, nicht über die echte `EreignisWarteschlange`; Schiffe plant beim Laden nichts, die Wiederaufnahme ist Sache des Kerns (Implementation Notes).
**Test Evidence**: `tests/integration/schiffe/schiffe_regeldaten_wechsel_test.gd` (4 Tests; AC-40 = `test_neue_regeldaten_wirken_erst_ab_naechster_reise_und_liegezeit`; Gegenprobe mit alten Regeldaten; zweites AC = `test_laden_mit_anderen_regeldaten_plant_nichts_neu_und_haelt_den_abschnitt` und `test_pruefsumme_nach_laden_gleicht_der_vor_dem_speichern`). Gesamtsuite: 3075 Fälle, 0 Fehler, Exit 0.
**Reviewed by**: self, no independent review (Engine-Helfer nicht gestartet)

## Calls beyond the design
- Szenario: S1 fährt Hafen 2 nach 3 (X = T+1000), S2 Am Kai in Hafen 2 (Y = T+500), danach 200 sm nach Hafen 3 · kept 2026-12-15
- Prüfsumme über `Pruefsumme.ueber_abschnitte` mit nur dem Abschnitt `schiffe` · kept 2026-12-15
