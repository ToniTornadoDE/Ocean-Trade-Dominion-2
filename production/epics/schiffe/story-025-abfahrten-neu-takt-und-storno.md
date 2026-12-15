# Story 025: Abfahrten neu planen bei Taktwechsel und Storno

> **Epic**: Schiffe und Reisen
> **Status**: Complete
> **Layer**: Core
> **Type**: Integration
> **Estimate**: S (bis 4 h, oberer Rand)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-15

## Context

**GDD**: `design/gdd/schiffe-und-reisen.md` (Core Rules 13 bis 15; Edge Cases „Takt während der Liegezeit“; AC-28, AC-29)
**Requirement**: `TR-schiffe-003`, `TR-schiffe-002`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Bei `takt_geaendert` ruft das System je Richtung `abfahrten_neu(linie, richtung, n)` bei Liniennetz, mit den Wartenden geordnet nach bisheriger `t_abfahrt` und danach `quelle`. Jedes Schiff übernimmt seine neue Zeit, erhöht die `planungsnummer` und plant neu. Das alte Ereignis tut später nichts. Dieselbe Übernahme der neuen Zeiten gilt nach `abfahrt_storniert` (Story 022). Schiffe, die noch Am Kai liegen, haben keine Reservierung und reservieren am Ende der Liegezeit nach dem neuen Takt.

**ADR Governing Implementation**: ADR-0005: Fachsystem-Modulvertrag (§5, §8 Meldungen als direkte Aufrufe)
**ADR Decision Summary**: `takt_geaendert` ist ein direkter synchroner Aufruf von Liniennetz an Schiffe und kein Kern-Ereignis; ein Kommando in Phase 255 mit Ergebnis t führt zur Abfahrt in Phase 30 der nächsten Sekunde, weil der Kern kleinere Schlüssel ablehnt.
**ADR Version**: 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Keine post-cutoff APIs. Die Zuordnung der neuen Zeiten ist eine Sortierung mit stabilem Vergleich über `t_abfahrt` und `quelle`; die Einfügefolge darf keine Rolle spielen.

**Control Manifest Rules (this layer)**:
- Required: `takt_geaendert` als Aufruf über `SchiffeApi`; Zuordnung unabhängig von der Einfügefolge
- Forbidden: Meldung als Kern-Ereignis; Löschen geplanter Ereignisse
- Guardrail: E bleibt bei zulässigen Wechseln unverändert

---

## Acceptance Criteria

*Aus `design/gdd/schiffe-und-reisen.md`:*

- [x] **AC-28** GIVEN Stufe 1, `letzte_gefahren` beider Richtungen 1794100000, Wartende S1 `hin` auf 1794143200, S2 `hin` auf 1794186400, S3 `zurueck`, alle mit `planungsnummer` 4, WHEN in Sekunde 1794110000 `takt_setzen` auf Stufe 3 angenommen ist, THEN kommen `abfahrten_neu(L, hin, 2)` und `abfahrten_neu(L, zurueck, 1)` genau einmal; S1 hat 1794121600, S2 1794143200, S3 1794121600, alle `planungsnummer` 5. Bei 1794143200 legt nur S2 ab, das alte Ereignis von S1 tut nichts, bei 1794186400 geschieht nichts, E bleibt unverändert, und die Zuordnung folgt bisheriger `t_abfahrt`, dann `quelle`, unabhängig von der Einfügefolge.
- [x] **AC-29** GIVEN S1 Am Kai an Hafen 1 mit Liegezeitende T + 1000 und `letzte_abfahrt` `hin` T, WHEN bei T + 100 von Stufe 3 auf Stufe 1 gewechselt wird, THEN ist S1 nicht unter den wartenden Schiffen, seine `planungsnummer` bleibt, und bei T + 1000 reserviert es T + 43200.
- [x] **AC-30 (Teil Übernahme)** GIVEN der Storno aus Story 022, WHEN `abfahrt_storniert` die neuen Zeiten liefert, THEN übernimmt S1 seine Zeit mit erhöhter `planungsnummer` und legt dort genau einmal ab.

---

## Implementation Notes

- `n` ist die Zahl der wartenden Schiffe der Richtung; Liniennetz liefert die Zeiten in der Reihenfolge der Wartenden.
- Wartend im Sinne dieser Story sind Schiffe in Wartet auf Abfahrt. Schiffe Am Kai, in Fahrt oder in Wartet auf Kai bekommen keine neue Zeit.
- Die Regel zur Kommandosekunde (`t_abfahrt` gleich aktuelle Sekunde) prüft Story 027.

---

## Out of Scope

- Story 022: Auswahl und Wirkung des Storno-Auslösers beim Senken
- Story 026: Auflösung der Linie (ohne Storno)
- Story 027: Phasen und Kommandosekunde

---

## Files

- `src/systeme/schiffe/schiffe_abfahrten_neu.gd`
- `src/systeme/schiffe/schiffe_system.gd` (Erweiterung: `takt_geaendert` ruft `SchiffeAbfahrtenNeu`)
- `src/systeme/schiffe/schiffe_zuteilung.gd` (Teil AC-30: `_stornieren` übernimmt die Zeiten)
- `tests/integration/schiffe/schiffe_senken_anwenden_test.gd` (Teil AC-30: Fake liefert Zeiten)
- `tests/integration/schiffe/schiffe_abfahrten_neu_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/schiffe/schiffe_abfahrten_neu_test.gd` — must exist and pass

**Status**: [x] Created, passes (6 Tests)

---

## Dependencies

- Depends on: `story-020-abfahrt-ereignis-und-reise.md`, `story-022-senken-anwenden-und-linie-bedient.md`; `production/epics/liniennetz/story-014-takt-setzen-wirkung.md`, `production/epics/liniennetz/story-015-abfahrten-neu-taktwechsel.md`, `production/epics/liniennetz/story-017-abfahrt-storniert.md` (`takt_geaendert`, `abfahrten_neu`, `abfahrt_storniert`)
- Unlocks: `story-027-phasen-und-kommandosekunde.md`
- Vermerk 2026-12-13 (technical-director): Die Abhängigkeit auf das ganze Epic `liniennetz` ist auf die Stories eingeengt, die diese Story wirklich braucht (API, Lesesicht, Meldung oder fertiges System laut Klammerangabe). Das ganze Epic enthielt Stories, die selbst wieder auf diese Story warten, und schloss damit einen Zyklus im Abhängigkeitsgraphen.

## Completion Notes (Teil AC-30, Übernahme nach `abfahrt_storniert`)
**Stand**: Teil 1 von 2. Status bleibt In Progress: AC-28 und AC-29 (`takt_geaendert`, `abfahrten_neu`, `schiffe_abfahrten_neu.gd`) sind offen.
**Criteria**: AC-30 (Teil Übernahme) belegt durch `test_ac30_uebernahme_der_zeiten_aus_abfahrt_storniert` und `test_ac30_lieferung_falscher_laenge_aendert_nichts_und_meldet_fehler` in `tests/integration/schiffe/schiffe_senken_anwenden_test.gd` (vorher rot gesehen). Gesamtsuite 3033 Tests, 0 Fehler, Exit 0.
**Own calls**: Wartende der Richtung werden nach `t_abfahrt`, dann `quelle` sortiert und bekommen die gelieferten Zeiten der Reihe nach; `planungsnummer` +1. Leere Lieferung ändert nichts (Fakes ohne Zeiten); andere Länge ändert nichts und meldet `schiffe_storno_zeiten_unpassend`. Die Zusammenführung von `_unzuteilen` und `SchiffeAusscheidenEnde.beenden` blieb aus (`_unzuteilen` enthält Warteschlange und Zähler, nicht klein).
**Reviewed by**: self (code-review und story-done Phasen, kein Helper), APPROVED.

## Completion Notes
**Completed**: 2026-12-15
**Criteria**: 3/3 passing (AC-28, AC-29 neu; AC-30 Teil Übernahme aus Teil 1)
**Deviations**: None
**Test Evidence**: `tests/integration/schiffe/schiffe_abfahrten_neu_test.gd` (6 Tests; vorher rot gesehen). AC-28: `test_ac28_taktwechsel_uebernimmt_zeiten_je_richtung_und_alte_ereignisse_tun_nichts`, `test_ac28_lieferung_falscher_laenge_aendert_nichts_und_meldet_fehler`. AC-29: `test_ac29_am_kai_bleibt_unberuehrt_und_reserviert_nach_neuem_takt`. Zusätzlich: ohne Wartende kein Aufruf, andere Linien unberührt, ohne Verdrahtung nichts. Gesamtsuite 3039 Tests, 0 Fehler, Exit 0.
**Reviewed by**: self, no independent review (code-review und story-done Phasen, kein Helper), APPROVED

## Calls beyond the design
- Richtung ohne Wartende löst keinen `abfahrten_neu`-Aufruf aus (`SchiffeAbfahrtenNeu._richtung`); Liniennetz liefert bei n = 0 ohnehin leer · kept 2026-12-15
- Leere Lieferung ändert nichts; andere Länge ändert nichts und meldet `schiffe_abfahrten_neu_zeiten_unpassend` (wie `_stornieren`, `schiffe_storno_zeiten_unpassend`) · kept 2026-12-15
- `takt_geaendert` ohne verdrahtetes Liniennetz oder Lesesicht tut nichts, ohne Fehler · kept 2026-12-15
- Zeit des Aufrufs ist `LesesichtRegister.laufzeit_s()` · kept 2026-12-15
- AC-29 braucht keinen Code: Am Kai ist nie wartend, `liegezeit_ende` reserviert über `abfahrt_reservieren` nach dem dann geltenden Takt; der Test belegt das gegen einen Fake, die Zahl T + 43200 selbst rechnet Liniennetz.
