# Story 027: Integration mit Schiffe: Laden, Teilen und Rückgabe

> **Epic**: Fracht und Nachfrage
> **Status**: Complete
> **Layer**: Core
> **Type**: Integration
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-15

## Context

**GDD**: `design/gdd/fracht-und-nachfrage.md` (Regeln 9 bis 11; AC-49, AC-51)
**Requirement**: `TR-fracht-007`, `TR-fracht-008`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Die Story prüft `ladung_holen`, `ladung_abgeben` und `ladung_zurueck` mit dem echten System Schiffe und Reisen: Ein Küstenfrachter lädt eine geteilte Ladung und liefert sie am Ziel ab, und ein unzugeteiltes Schiff gibt seine Posten genau einmal zurück.

**ADR Governing Implementation**: ADR-0005: Fachsystem-Modulvertrag (§8 Matrix: Schiffe → Fracht, Fracht → Wirtschaft); ADR-0008: Test- und Messinfrastruktur (Integrationstests mit echten Systemen)
**ADR Decision Summary**: Fachsysteme rufen sich synchron nur in den Richtungen der Matrix; ein Aufrufprotokoll-Test prüft die Matrix im Standardszenario.
**ADR Version**: ADR-0005 2026-12-11 · ADR-0008 2026-12-07

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Keine nach dem Wissensstand neuen APIs betroffen.

**Control Manifest Rules (this layer)**:
- Required: echtes System über `modul_registrieren`; `WA-Double` für Wirtschaft
- Forbidden: Aufrufe außerhalb der Matrix
- Guardrail: Aufrufe erzeugen keine Ereignisse

---

## Acceptance Criteria

*Aus `design/gdd/fracht-und-nachfrage.md`:*

- [x] **AC-49** GIVEN Netz `WP` mit echtem Schiffe und Reisen, einem Küstenfrachter K (`kapazitaet` 120) von Besitzer 1 auf L, an Hafen 1 eine Welt-Ladung nach 3 mit 150 TEU, WHEN K an Hafen 1 in Richtung `hin` lädt, THEN fährt ein Teil mit 120 TEU und neuer Kennung, 30 TEU warten mit alter Kennung und `warten_seit`, und K hat `ladung_teu` 120; WHEN K an Hafen 3 ankommt, THEN protokolliert `WA-Double` genau einmal `fracht_abgeliefert(1, 1, 3, 120)`.
- [x] **AC-51** GIVEN Netz `WP`, ein K von Besitzer 1 auf L mit 60 TEU Posten (Ziel 3), WHEN das Schiff an Hafen 2 unzugeteilt wird, THEN kommt `ladung_zurueck(2, posten)` genau einmal, die Ladung wartet an Hafen 2 mit `besitzer` 1, und ein anderes K von Besitzer 1 auf L lädt sie dort.

---

## Implementation Notes

- Die Stories der Epics `schiffe` und `liniennetz` entstehen parallel; dieser Test läuft erst, wenn deren Lade- und Abgabe-Aufrufe bereit sind.
- Wirtschaft bleibt ein Double (`WA-Double`), weil das GDD nur die Meldung prüft.

---

## Out of Scope

- Story 028: Umladen, Konkurrenz und Audio
- Story 029: Wegplan bei Linienänderungen mit echten Systemen

---

## Files

- `tests/integration/fracht/fracht_schiffe_laden_test.gd` (3 Tests)
- `tests/support/fracht/fracht_schiffe_aufbau.gd` (neu: Aufbau mit `WaDouble` und aufzeichnender `FrachtApi`-Hülle; nutzt `EngpassSchiffeAufbau` unverändert)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/fracht/fracht_schiffe_laden_test.gd` OR playtest doc

**Status**: [x] Created, grün (Gesamtsuite 3090 Tests, Exit 0)

---

## Dependencies

- Depends on: `production/epics/fracht/story-019-ladung-holen-regeln-und-teilen.md`, `production/epics/fracht/story-021-ladung-zurueck.md`; `production/epics/schiffe/story-031-determinismus-standardszenario.md` (echtes Schiffe und Reisen; Story 031 setzt alle fachlichen Schiffe-Stories voraus), `production/epics/liniennetz/story-025-determinismus-live-nachholen-fork.md`, `production/epics/liniennetz/story-027-architektur-scan.md` (echtes Liniennetz)
- Unlocks: `production/epics/fracht/story-028-integration-umladen-und-konkurrenz.md`
- Vermerk 2026-12-14 (technical-director): Die Epic-Kante ist auf die Stories eingeengt, die diese Story fachlich braucht. Grund: Der Test braucht die echten Systeme. Stellvertreter wie bei liniennetz/028: schiffe/031 für Schiffe, liniennetz/025 und 027 für Liniennetz. Die Epic-Kante hielt die Story bis zum Abschluss aller Stories des Ziel-Epics gesperrt.

---

## Completion Notes

**Abgeschlossen**: 2026-12-15. Beide ACs belegt, Gesamtsuite `tools/ci/run-tests.sh`: 3090 Tests, 0 Fehler, Exit 0.

- AC-49 Teil 1: `test_ac49_teilladung_faehrt_mit_neuer_kennung_und_rest_wartet_mit_alter`. Teil 2: `test_ac49_ankunft_an_hafen_3_meldet_genau_eine_ablieferung` (Stand direkt nach der ersten Ankunft an Hafen 3, danach fährt das Schiff die Linie weiter und lädt die 30 TEU).
- AC-51: `test_ac51_unzugeteiltes_schiff_gibt_posten_genau_einmal_zurueck_und_anderes_k_laedt`.
- Falsifizierung: falsche Erwartungen (`ladung_zurueck` 2, Menge 121) liessen den Test rot werden, danach entfernt.
- Eigene Entscheidungen: (1) AC-51 braucht ein zweites zugeteiltes K, damit die Linie bedient bleibt; sonst wird die Ladung nach Regel 7 und 15 zur Welt-Ladung (`besitzer` 0). Das Tragschiff hat die größere Quelle und scheidet zuerst aus. (2) Ein Schiff Am Kai wird `ausscheidend` und gibt die Posten erst am Ende der Liegezeit zurück (`SchiffeAusscheidenEnde`), nicht im selben Aufruf. Der Test prüft `ladung_zurueck` genau einmal über den ganzen Lauf. (3) Die 30-TEU-Restladung in AC-49 hat `besitzer` 0 und bleibt mit alter Kennung und `warten_seit` = T liegen.
- Offen/Notizen: Engine-Review-Helfer lief nicht (Subagent); Review der Phasen 3 bis 7 selbst, ADR-0005-Matrix nicht per Aufrufprotokoll geprüft (gehört zu Story 028/Matrix-Test). Aufrufe erzeugen keine Ereignisse: nicht eigens geprüft.
