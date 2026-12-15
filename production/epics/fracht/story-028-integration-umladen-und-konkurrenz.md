# Story 028: Integration: Umladen, Konkurrenz und Audio-Stille

> **Epic**: Fracht und Nachfrage
> **Status**: Complete
> **Layer**: Core
> **Type**: Integration
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-15

## Context

**GDD**: `design/gdd/fracht-und-nachfrage.md` (Regeln 7 bis 11; AC-50, AC-52, AC-54)
**Requirement**: `TR-fracht-007`, `TR-fracht-008`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Die Story prüft mit dem echten System Schiffe und Reisen den Weg einer Ladung über einen Umstieg, die Erhaltung der TEU-Summe, die Konkurrenz zweier Besitzer um dieselbe Welt-Ladung in einer Sekunde und dass Fracht und Nachfrage keinen Ton spielt.

**ADR Governing Implementation**: ADR-0005: Fachsystem-Modulvertrag (§5 Phasen und Ereignisreihenfolge, §8 Matrix); ADR-0008: Test- und Messinfrastruktur
**ADR Decision Summary**: Innerhalb einer Sekunde ordnet der Kern Ereignisse nach Zeit, Phase, Quelle und Nummer; Fachaufrufe sind synchron. Integrationstests nutzen echte Systeme mit Fakes an den Rändern.
**ADR Version**: ADR-0005 2026-12-11 · ADR-0008 2026-12-07

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Der Audio-Bus wird über das Protokoll des Fakes geprüft; Fracht besitzt keine Audio-Abhängigkeit.

**Control Manifest Rules (this layer)**:
- Required: Ereignisreihenfolge des Kerns bestimmt, wer zuerst lädt
- Forbidden: Audio, `Node` in Fracht
- Guardrail: Summe aller wartenden, fahrenden und abgelieferten TEU gleich der Summe aller erzeugten TEU

---

## Acceptance Criteria

*Aus `design/gdd/fracht-und-nachfrage.md`:*

- [x] **AC-50** GIVEN Netz `WP`, je ein K von Besitzer 1 auf L und auf M, an Hafen 2 eine Welt-Ladung nach 5 mit 40 TEU, WHEN die Simulation läuft, bis die Ladung abgeliefert ist, THEN fährt sie auf L bis 3, wartet dort mit `besitzer` 1, fährt auf M bis 5, und `WA-Double` protokolliert genau einmal `fracht_abgeliefert(1, 2, 5, 40)`; die Summe aller wartenden, fahrenden und abgelieferten TEU ist an jedem Zeitpunkt gleich der Summe aller erzeugten TEU.
- [x] **AC-52** GIVEN Netz `WP`, an Hafen 5 Welt-Ladung nach 6 (A 90 TEU, `warten_seit` T − 1000; B 60 TEU, T − 500), ein K von Besitzer 2 auf N und ein K von Besitzer 1 auf Q `rueck`, beide laden in T, das Schiff von Besitzer 2 nach Ereignisreihenfolge zuerst, WHEN beide `ladung_holen` mit `frei` 120 rufen, THEN bekommt Besitzer 2 A ganz und 30 TEU von B, Besitzer 1 die übrigen 30 TEU von B; an Hafen 5 wartet nichts nach 6.
- [x] **AC-54** GIVEN einen Verlauf über 2 Spieltage mit Entstehung, Laden, Umladen und Ablieferung, WHEN der Audio-Bus protokolliert wird, THEN spielt Fracht und Nachfrage keinen einzigen Ton.

---

## Implementation Notes

- Die Erhaltungssumme wird nach jedem Ereignis des Verlaufs geprüft, nicht nur am Ende; dafür dient eine `invarianten()`-Prüfung des Moduls im Testbau.

---

## Out of Scope

- Story 027: Laden, Teilen und Rückgabe
- Story 029: Wegplan bei Linienänderungen

---

## Files

- `tests/integration/fracht/fracht_umladen_test.gd`
- `tests/integration/fracht/fracht_konkurrenz_test.gd`
- `tests/integration/fracht/fracht_audio_stille_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/fracht/fracht_umladen_test.gd` OR playtest doc

**Status**: [x] Erstellt: `fracht_umladen_test.gd` (AC-50), `fracht_audio_stille_test.gd` (AC-54), `fracht_konkurrenz_test.gd` (AC-52)

---

## Dependencies

- Depends on: `production/epics/fracht/story-020-ladung-abgeben-und-ablieferung.md`, `production/epics/fracht/story-027-integration-laden-teilen-rueckgabe.md`; `production/epics/schiffe/story-031-determinismus-standardszenario.md` (echtes Schiffe und Reisen; Story 031 setzt alle fachlichen Schiffe-Stories voraus), `production/epics/liniennetz/story-025-determinismus-live-nachholen-fork.md`, `production/epics/liniennetz/story-027-architektur-scan.md` (echtes Liniennetz)
- Unlocks: None
- Vermerk 2026-12-14 (technical-director): Die Epic-Kante ist auf die Stories eingeengt, die diese Story fachlich braucht. Grund: Der Test braucht die echten Systeme. Stellvertreter wie bei liniennetz/028: schiffe/031 für Schiffe, liniennetz/025 und 027 für Liniennetz. Die Epic-Kante hielt die Story bis zum Abschluss aller Stories des Ziel-Epics gesperrt.

## Files geliefert

- `tests/integration/fracht/fracht_umladen_test.gd`, `fracht_konkurrenz_test.gd`, `fracht_audio_stille_test.gd`
- `tests/support/fracht/fracht_schiffe_aufbau.gd` (erweitert: `bauen_wp`, `schiff_zuteilen_wp`, `teu_summe`, `laufen_mit_fracht`, eigener Engpass mit Welt von Schiffe und Reisen)
- `tests/support/fracht/audio_bus_protokoll.gd` (neu)

## Completion Notes

**Stand**: 2026-12-15. Gesamtsuite `tools/ci/run-tests.sh`: 3096 Tests, 0 Fehler, Exit 0. Falsifiziert: je eine falsche Erwartung (Menge 41, 31 TEU, ein gespielter Ton) liess jeden der drei Tests scheitern, danach entfernt.

- AC-50: `test_ac50_ladung_wird_ueber_umstieg_in_hafen_3_abgeliefert`. Erhaltungssumme nach jedem Ereignis geprueft (eigene Summe `teu_summe()`; ein `invarianten()` des Moduls gibt es nicht).
- AC-54: `test_ac54_fracht_spielt_in_zwei_spieltagen_keinen_ton`. Es gibt keine Audio-API im Projekt. Belegt ueber ein Protokoll-Fake im Angebot des Verlaufs (leer nach 2 Tagen mit Entstehung, Laden, Umladen, Ablieferung), die Matrix (`audio` nicht vorgesehen) und einen Quelltext-Scan von `src/systeme/fracht`.
- AC-52: `test_ac52_besitzer_zwei_laedt_aus_der_kai_warteschlange_vor_besitzer_eins` belegt Besitzer 2 zuerst. Aufbau: Besitzer 2 hat einen Kai an Hafen 5; Blocker X (Besitzer 2) haelt ihn, N (Besitzer 2) wartet (WARTET_AUF_KAI). In T endet X's `liegezeit_ende` (Phase 20), `kai_freigeben` weist N zu, N laedt A 90 + 30 B = 120 (SchiffeKai.zugewiesen -> beginnen -> ladung_holen). Q (Besitzer 1) kommt in T an (Phase 40, eigener Kai) und laedt die uebrigen 30. Der Test prueft Gleichheit der Sekunden von X-Ende und Q-Ankunft, N 120 vor Q 30, nichts wartet nach 6, keine Fehler. Die Zeit stimmt, weil Q in 3 100 TEU laedt, in 6 loescht und 100 TEU neu laedt (Liegezeit 2400 s) und X in 6 zu Qs Ankunft angelegt wird (20400 s Zyklus). Negativtest: mit Erwartung 30 statt 120 scheiterte der Test. Die Variante "Besitzer 1 zuerst" bleibt als Zusatztest.
- Eigene Entscheidungen: (1) Netz `WP` mit Linien 1 bis 4 ersetzt das Liniennetz des Engpass-Aufbaus in `bauen_wp`; (2) Engpass des Aufbaus kannte nur Haefen 1 bis 4 (`WeltMini`), `bauen_wp` ersetzt ihn durch einen mit der Welt von Schiffe und Reisen (Haefen 1 bis 6), ohne `tests/support/engpass` zu aendern; (3) ein Schiff laedt beim Zuteilen vor `linie_bedient`, also nichts: Laden braucht eine Ankunft.
- Review: Phasen 3 bis 7 von code-review selbst, kein Engine-Helfer; story-done Urteil COMPLETE. Gesamtsuite: 3097 Tests, 0 Fehler, Exit 0.
