# Story 022: Senken anwenden: sofort unzugeteilt, `kai_verlassen`, Ladung zurück

> **Epic**: Schiffe und Reisen
> **Status**: Complete
> **Layer**: Core
> **Type**: Integration
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-15

## Context

**GDD**: `design/gdd/schiffe-und-reisen.md` (Core Rules 4, 6, 7, 15, 19; AC-18 Teil 1, AC-30, AC-32 Teil 2)
**Requirement**: `TR-schiffe-002`, `TR-schiffe-004`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Bei niedrigerem Soll sind Schiffe in Wartet auf Abfahrt und Wartet auf Kai sofort unzugeteilt und liegen auf Reede. Wer die Kai-Warteschlange verlässt, ruft `kai_verlassen`. Hat ein Schiff Posten, gehen sie im selben Schritt über `ladung_zurueck` an Fracht am aktuellen Hafen zurück. Fällt `schiffe_zugeteilt` auf 0, ruft das System `linie_bedient(linie, nein)`. Verlässt ein Schiff auf Reede die Linie, ohne dass sie aufgelöst wird, ruft es im selben Schritt `abfahrt_storniert` (Story 025).

**ADR Governing Implementation**: ADR-0005: Fachsystem-Modulvertrag (§4 Anwendung, §8 Fachaufrufe)
**ADR Decision Summary**: Das Kommando wirkt in Phase 255 nach allen Ereignissen der Sekunde; Schiffe ruft Fracht, Engpass und Liniennetz synchron in den Richtungen der Matrix.
**ADR Version**: 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Keine post-cutoff APIs. Das Ereignis des Schiffs bleibt im Terminkalender; es tut später nichts, weil die `planungsnummer` veraltet ist (Story 020).

**Control Manifest Rules (this layer)**:
- Required: Alle Rückgaben und Meldungen im selben Schritt wie die Zustandsänderung
- Forbidden: Teilzuteilung; Löschen geplanter Ereignisse
- Guardrail: Keine Methode länger als 40 Zeilen

---

## Acceptance Criteria

*Aus `design/gdd/schiffe-und-reisen.md`:*

- [x] **AC-18 (Teil 1)** GIVEN das Aufgebot aus AC-17 (S4 Wartet auf Kai, S5 und S6 Wartet auf Abfahrt) und `soll` 0, WHEN das Kommando wirkt, THEN sind S4, S5, S6 sofort unzugeteilt, und `kai_verlassen` kommt genau einmal für S4.
- [x] **AC-32 (Teil 2)** GIVEN ein Schiff Wartet auf Abfahrt mit 80 TEU an Hafen 1, WHEN es unzugeteilt wird, THEN gehen die 80 TEU im selben Schritt über `ladung_zurueck` an Hafen 1, und `ladung_teu` ist 0. Für Wartet auf Kai gilt dasselbe.
- [x] **AC-30** GIVEN `takt_s` 21600, `letzte_gefahren` 1794090000, Wartende S1 auf 1794111600 und S2 auf 1794133200, WHEN bei 1794095000 `soll` um 1 gesenkt wird, THEN wird S2 unzugeteilt, `abfahrt_storniert(L, hin, 1)` wird im selben Schritt gerufen, S1 behält 1794111600 mit erhöhter `planungsnummer` und legt dort genau einmal ab, das alte Ereignis von S2 tut nichts, und E bleibt unverändert.
- [x] GIVEN `schiffe_zugeteilt` fällt von 1 auf 0, WHEN das Kommando wirkt, THEN protokolliert `FN-Double` genau ein `linie_bedient(L, nein)`.

---

## Implementation Notes

- `abfahrt_storniert` ruft das System einmal je Richtung nach allen Abgängen des Kommandos; die Neuzuordnung der Zeiten übernimmt Story 025.
- Das Schiff liegt nach dem Unzugeteiltwerden auf Reede in seinem Hafen und belegt keinen Kai (Regel 7).
- Die Auswahl der Schiffe liefert Story 013; das Markieren als `ausscheidend` für Schiffe am Kai oder in Fahrt Story 023.

---

## Out of Scope

- Story 023: `ausscheidend`, Zurückholen
- Story 025: Neuzuordnung der Abfahrtszeiten
- Story 026: Auflösung der Linie

---

## Files

- `src/systeme/schiffe/schiffe_zuteilung.gd` (Erweiterung aus Story 015)
- `src/systeme/schiffe/schiffe_system.gd` (`schiffszahl_teilwirkung`: Senken-Zweig, `_liniennetz` an `SchiffeZuteilung`)
- `tests/integration/schiffe/schiffe_senken_anwenden_test.gd`
- `tests/integration/schiffe/schiffe_senken_anwenden_test.gd.uid`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/schiffe/schiffe_senken_anwenden_test.gd` — must exist and pass

**Status**: [x] Created, passing

---

## Dependencies

- Depends on: `story-011-schiffszahl-setzen-pruefkette.md`, `story-013-auswahl-beim-senken.md`, `story-015-zuteilen-ueberfuehrung-und-wendehafen.md`, `story-018-ladung-pruefen-und-zurueckgeben.md`; `production/epics/liniennetz/story-025-determinismus-live-nachholen-fork.md`, `production/epics/liniennetz/story-027-architektur-scan.md` (echtes System), `production/epics/engpass/story-003-modulhuelle-api-und-anmeldung.md` (`EngpassApi`), `production/epics/fracht/story-002-modulgeruest-und-api.md` (`FrachtApi`)
- Unlocks: `story-023-ausscheiden-und-zurueckholen.md`, `story-025-abfahrten-neu-takt-und-storno.md`
- Vermerk 2026-12-13 (technical-director): Die Abhängigkeit auf das ganze Epic `fracht` und `liniennetz` ist auf die Stories eingeengt, die diese Story wirklich braucht (API, Lesesicht, Meldung oder fertiges System laut Klammerangabe). Das ganze Epic enthielt Stories, die selbst wieder auf diese Story warten, und schloss damit einen Zyklus im Abhängigkeitsgraphen.
- Vermerk 2026-12-13 (technical-director): Die Abhängigkeit auf das ganze Epic `engpass` ist auf `production/epics/engpass/story-003-modulhuelle-api-und-anmeldung.md` eingeengt. Diese Story braucht nur die Schnittstelle `EngpassApi`; im Test spricht sie mit dem `EG-Double` aus Story 006. Das ganze Epic enthielt Stories, die selbst auf Stories dieses Epics warten (Engpass Story 004 auf Story 006, Engpass Story 025 auf Story 017), und schloss damit Zyklen über Epic-Grenzen.

## Completion Notes
**Completed**: 2026-12-15
**Criteria**: 4/4 passing. AC-18 Teil 1 `test_ac18_senken_auf_null_macht_alle_unzugeteilt_und_ruft_kai_verlassen_einmal`; AC-32 Teil 2 `test_ac32_wartet_auf_abfahrt_gibt_ladung_zurueck`, `test_ac32_wartet_auf_kai_gibt_ladung_zurueck`; AC-30 `test_ac30_senken_um_eins_storniert_einmal_und_s2_altes_ereignis_tut_nichts`; Zähler auf 0 `test_zugeteilt_faellt_auf_null_ruft_linie_bedient_nein_einmal`; dazu `test_wartet_auf_kai_allein_ruft_kein_abfahrt_storniert`.
**Deviations**: AC-30, Teilsatz „S1 behält die Zeit mit erhöhter `planungsnummer`“: Die Übernahme der von `abfahrt_storniert` gelieferten Zeiten (Zeit und `planungsnummer` der Verbleibenden) ist Story 025 (Implementation Notes und AC-30 „Teil Übernahme“). Hier belegt: S1 behält 1794111600 und legt genau einmal ab; die Erhöhung der `planungsnummer` von S1 fehlt bis 025. Schiffe Am Kai, in Überführung und Fährt, die die Auswahl trifft, bleiben unberührt (Story 023). Das Ergebnis von `abfahrt_storniert` wird verworfen.
**Test Evidence**: `tests/integration/schiffe/schiffe_senken_anwenden_test.gd` (6 Tests, vor dem Code rot gesehen); Gesamtsuite 3024 Tests, 0 Fehler, Exit 0.
**Reviewed by**: self, kein unabhängiger Engine-Helper

## Calls beyond the design
- `abfahrt_storniert` wird nur für Richtungen gerufen, in denen ein Schiff aus Wartet auf Abfahrt ging (nicht für Wartet auf Kai, das keine Reservierung hat); `n` = verbleibende Wartende der Richtung (auch 0); Reihenfolge `hin` vor `zurueck` · kept 2026-12-15
- Beim Unzuteilen steigt die `planungsnummer` (altes Ereignis wird veraltet); `t_abfahrt` wird `Linie.KEINE` · kept 2026-12-15
