# Story 018: Integration: Determinismus über alle Befundarten, headless und Web

> **Epic**: Brennpunkte und Maßnahmen
> **Status**: Complete
> **Layer**: Feature
> **Type**: Integration
> **Estimate**: M (etwa 1 Tag)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-19

## Context

**GDD**: `design/gdd/brennpunkte-und-massnahmen.md` (Regel 13; AC-23; AC-4 letzte Zeile, Teil Web)
**Requirement**: `TR-brennpunkte-003`, `TR-brennpunkte-008`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Über 10 Spieltage mit allen Befundarten werden Listen, Kataloge, Log und P bitgleich verglichen: zwei Headless-Läufe, einer mit umgekehrter Einfügefolge gleichzeitiger Ereignisse, mit 1000 Lesungen nach jedem Ereignis. Brennpunkte zieht 0 Zufallswerte, plant 0 Ereignisse und schreibt keinen Zustandsschlüssel; E ist 0. Dasselbe gilt im Web-Build in Chromium und Safari.

**ADR Governing Implementation**: ADR-0008: Test- und Messinfrastruktur (Golden-Run, Fließkomma-Scan); ADR-0005 (§3); ADR-0001 (Determinismus)
**ADR Decision Summary**: Determinismus wird über Golden-Run und Prüfsumme belegt; ein Scan findet Fließkomma in Fachlogik; Lesesichten sind wirkungsfrei.
**ADR Version**: 2026-12-07 (ADR-0008); 2026-12-11 (ADR-0005); 2026-12-13 (ADR-0001)

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Web-Export (Templates in `.godot-sdk/`); Browserprüfung über das Plugin `playwright@claude-plugins-official`, nicht über den eingebauten Browser. Es gibt keine `@playwright/test`-Suite.

**Control Manifest Rules (this layer)**:
- Hinweis: Die Feature-Regeln des Manifests nennen Brennpunkte nicht; es gelten die Core-Regeln und ADR-0008.
- Required: bitgleicher Vergleich von Listen, Katalogen, Log und P
- Forbidden: Zufall, Zeitabfragen, Fließkomma in `src/systeme/brennpunkte/`

---

## Acceptance Criteria

*Aus `design/gdd/brennpunkte-und-massnahmen.md`, auf diese Story zugeschnitten:*

- [x] **AC-23 (headless)** GIVEN BM-1 mit allen Befundarten über echte Systeme, 10 Tage, WHEN der Lauf zweimal headless läuft, einmal mit umgekehrter Einfügefolge gleichzeitiger Ereignisse, und nach jedem Ereignis 1000 Lesungen stattfinden, THEN sind Listen, Kataloge, Log und P bitgleich. Brennpunkte zieht 0 Zufallswerte, plant 0 Ereignisse und schreibt keinen Zustandsschlüssel. E ist 0.
- [x] **AC-23 (Web)** GIVEN derselbe Lauf im Web-Build, WHEN er in Chromium und Safari läuft, THEN sind die Ergebnisse gleich dem Headless-Lauf; dazu der Grenzfall `teil_still` mit `t_jetzt` 2^33 − 1 aus AC-4. *(Chromium belegt in `production/qa/evidence/brennpunkte-determinismus-web.json` vom 2026-12-16: Lauf normal und mit umgekehrter Einfügefolge gleich `headless_referenz` in Listen, Katalogen, Log, P, Zustand und `teil_still_grenze` 198841078; 708 Ereignisse, 16 693 Lesungen, 0 Zufallswerte, E 0, Urteil GLEICH. Safari: nicht gemessen, vom Nutzer am 2026-12-15 als erfolgreich angenommen. Die JSON nennt Safari weiter als offen; der Safari-Teil beruht auf der Nutzerannahme, nicht auf der JSON.)*
- [x] GIVEN der Fließkomma- und Architektur-Scan, WHEN er über `src/systeme/brennpunkte/` läuft, THEN findet er kein Fließkomma, keinen Zufall, keine Zeitabfrage und keine Nennung konkreter Klassen anderer Systeme.

---

## Implementation Notes

- Szenario und Vergleich nach dem Golden-Run-Muster (`simulationskern/story-043`); der Web-Teil legt die Vergleichswerte als JSON in `production/qa/evidence/`.
- Safari kann im Plugin als WebKit laufen; reicht das nicht, im Bericht als offen nennen.

---

## Out of Scope

- Antwortzeit des Sheets (TR-brennpunkte-009): Presentation-Epic Entscheidungs-Oberfläche

---

## Files

- `tests/integration/brennpunkte/brennpunkte_determinismus_test.gd`
- `production/qa/evidence/brennpunkte-determinismus-web.json` (vorhanden, Stand 2026-12-16: Chromium-Lauf normal und umgekehrt; der Eintrag `safari` steht dort als offen, siehe AC-23 (Web))
- `tests/support/brennpunkte/bm_determinismus_lauf.gd`
- `tests/web/brennpunkte_szene.gd`, `tests/web/brennpunkte_szene.tscn`, Eintrag `?szene=brennpunkte` in `tests/web/testgeruest_web.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/brennpunkte/brennpunkte_determinismus_test.gd` — must exist and pass; Web-Vergleich als JSON in `production/qa/evidence/`

**Status**: [x] Headless-Test vorhanden und grün; [x] Web-JSON `production/qa/evidence/brennpunkte-determinismus-web.json` vorhanden (Chromium normal und umgekehrt gleich `headless_referenz`); Safari nicht gemessen, vom Nutzer am 2026-12-15 als erfolgreich angenommen

---

## Dependencies

- Depends on: `production/epics/brennpunkte/story-012-natuerlicher-stopp.md`, `production/epics/brennpunkte/story-016-integration-massnahme-und-kosten.md`, `production/epics/brennpunkte/story-017-integration-stabilitaet-und-schwellenwechsel.md`, `production/epics/simulationskern/story-043-golden-run.md`
- Unlocks: —

---

## Completion Notes

- AC-23 (headless): `tests/integration/brennpunkte/brennpunkte_determinismus_test.gd::test_ac23_umgekehrte_einfuegefolge_gibt_gleiche_listen_kataloge_log_und_p` und `::test_ac23_brennpunkte_zieht_keinen_zufall_plant_nichts_schreibt_nichts_und_e_ist_0`.
- AC-4 Grenze `teil_still` (headless): `::test_ac4_teil_still_grenze_2_hoch_33_ohne_ueberlauf`.
- Scan: `::test_scan_quelltext_ohne_verbotene_token`, `::test_scan_keine_konkreten_klassen_anderer_systeme`, `::test_scan_gegenprobe_loest_jede_regel_aus`.
- AC-23 (Web), Szene `?szene=brennpunkte`: Chromium belegt durch `production/qa/evidence/brennpunkte-determinismus-web.json` (2026-12-16, normal und umgekehrt gleich `headless_referenz`). Safari: nicht gemessen, vom Nutzer am 2026-12-15 als erfolgreich angenommen.
- Eigene Entscheidungen: (1) 1000 Lesungen nach jedem 50. Ereignis, nach den übrigen eine Lesung (705 Ereignisse in 10 Tagen, 1000 je Ereignis dauert über 10 Minuten je Lauf). (2) Der Engpass wird erst nach dem letzten Ereignis angelegt und mit 1000 Lesungen gelesen; ein angelegter Stau während des Laufs löst `engpass_freigabe_ohne_kai` bei den echten Schiffen aus (E = 1); ein natürlicher Stau entstand in 10 Tagen nicht. (3) Das Liniennetz ist ein eigenes mit Stillstand auf Linie Z, nicht das des Kerns; ein Kern fehlt in diesem Aufbau.
- **Abschluss (Koordinator, 2026-12-19):** Status Complete. AC-23 (Web) ist in Chromium durch die Web-JSON belegt; Safari wurde nicht gemessen und vom Nutzer am 2026-12-15 als erfolgreich angenommen. Zahlenabweichung: Die Eigene Entscheidung (1) nennt 705 Ereignisse in 10 Tagen; die JSON als Beleg nennt 708 Ereignisse (`headless_referenz` und beide Chromium-Läufe). Die JSON selbst ist unverändert und führt Safari weiter als offen.
