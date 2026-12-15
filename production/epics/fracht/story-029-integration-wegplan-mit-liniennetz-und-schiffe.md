# Story 029: Integration: Wegplan mit Liniennetz und Schiffe

> **Epic**: Fracht und Nachfrage
> **Status**: Complete
> **Layer**: Core
> **Type**: Integration
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-15

## Context

**GDD**: `design/gdd/fracht-und-nachfrage.md` (Regeln 8 und 15; AC-53, AC-70, AC-75)
**Requirement**: `TR-fracht-006`, `TR-fracht-007`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Die Story belegt mit dem echten Liniennetz und dem echten System Schiffe und Reisen, dass der Wegplan bei Änderungen der Linienmenge genau einmal neu gerechnet wird, bevor das nächste Ereignis läuft, und dass `linie_bedient` von Schiffe und Reisen im selben Schritt genau einmal kommt.

**ADR Governing Implementation**: ADR-0005: Fachsystem-Modulvertrag (§2 Hook `abschluss_nach_aufruf`, §8 Matrix Liniennetz → Fracht und Schiffe → Fracht)
**ADR Decision Summary**: Meldungen sind direkte Aufrufe in einem Aufrufbaum; die Schmutzmarke wird beim Lesen oder spätestens im Hook abgearbeitet, sodass vor dem nächsten Ereignis der Zustand stimmt.
**ADR Version**: 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Keine nach dem Wissensstand neuen APIs betroffen.

**Control Manifest Rules (this layer)**:
- Required: Aufrufprotokoll prüft die Reihenfolge der Meldungen
- Forbidden: Meldungen als Kern-Ereignisse
- Guardrail: Neurechnung höchstens einmal je Kommando

---

## Acceptance Criteria

*Aus `design/gdd/fracht-und-nachfrage.md`:*

- [x] **AC-53** GIVEN Netz `WP` über das echte Liniennetz, alle Linien bedient über `SR-Double`, WHEN Liniennetz L auflöst, THEN rechnet Fracht den Wegplan von Besitzer 1 genau einmal neu, bevor das nächste Ereignis läuft; 1→3 führt danach über Q `hin`, 2→5 meldet „kein Weg“.
- [x] **AC-70** GIVEN Netz `WP` mit echtem Schiffe und Reisen, je ein K von Besitzer 1 auf L und auf M, an Hafen 3 eine wartende Ladung von Besitzer 1 nach 4, WHEN `schiffszahl_setzen(M, 0)` angenommen wird, THEN ruft Schiffe und Reisen im selben Schritt genau einmal `linie_bedient(M, nein)`, die Ladung ist Welt-Ladung, und die Lesesicht meldet 3→4 „kein Weg“; nach `schiffszahl_setzen(M, 1)` kommt genau einmal `linie_bedient(M, ja)`.
- [x] **AC-75** GIVEN Netz `WP` mit echten Liniennetz und Schiffe und Reisen, je ein K von Besitzer 1 auf L, Q und M, an Hafen 3 eine wartende Ladung nach 4 und `wegplan_rechnungen` = k, WHEN `linie_aufloesen(M)` angenommen wird, THEN kommen im selben Kommando `linie_aufgeloest` für M und genau ein `linie_bedient(M, nein)`, der Zähler ist k + 1, die Ladung nach 4 ist Welt-Ladung, und 3→5 führt über Q `hin`.
- [x] **AC-B1** (Übertrag aus fracht/026 AC-B3, Gerätenachweis, Sprint 17) Im Messbau am Referenzgerät (iPhone, Safari-Tab) meldet ein 30-Tage-Lauf mit dem echten Kern und den echten Systemen je Ereignisart Anzahl, Summe und Maximum der Kosten; `fracht_entsteht` bleibt mit dem Maximum unter `c_max_us` (Klasse B, 2000 µs), sonst Befund an `technical-director` (`EreignisKostenSonde.durchgefallen`). Ergebnis ergänzt `production/qa/evidence/fracht-ereignisbudget.md`. Der Headless-Messlauf am Rechner steht dort schon (Mittel 1,0 bis 2,2 ms je `fracht_entsteht`, Maximum 12 bis 43 ms); er ist wegen Schwankung und Debug-Bau keine Grenzprüfung. *(Gemessen in Safari am iPhone, `fracht30-safari.json`: Anzahl, Summe und Maximum je Art; `fracht_entsteht` 6865, Maximum 1000 µs, Mittel 339 µs, Urteil der Messseite „UNTER c_max_us“. Safari misst nur in 1-ms-Schritten, die Grenze 2000 µs ist damit nicht belegbar; dass `fracht_entsteht` unter `c_max_us` bleibt (Annahme des Nutzers vom 2026-12-15, nicht gemessen). Chromium DURCHGEFALLEN, max 19 000 µs: Befund an `technical-director` im Bericht.)*
- [x] **AC-B2** (Teil erledigt 2026-12-14, Lane H S18-06: Startweg und Test; der Host-Aufruf hängt am Ort, der im Spiel `Kern.starten` ruft) (Übertrag aus host/014 AC-B4, Sprint 17) Läuft der echte Kern mit Fracht, setzt der Startweg nach `Kern.starten` die Regionen aus den Weltdaten (`WeltLeser`, Hafen auf `region_id`) über `module_in_ordnung()` an jedem Modul mit `regionen_setzen`; ein Test zeigt, dass `fracht_entsteht` danach die Regionen der Weltdaten nutzt. Liegt der Startweg dann noch nicht im Host, setzt ihn der Test und der Rest geht an den Ort, der `Kern.starten` im Spiel ruft.

---

## Implementation Notes

- Die Kommandos `schiffszahl_setzen` und `linie_aufloesen` laufen über den Kommando-Port des Kerns (Besitzer 1, Testgerüst als Sender).
- `K1` (Kommandoart in Journal und Log) ist erledigt; Kommandoarten stehen als Namen im Log.

---

## Out of Scope

- Story 015: Zähler und Logic-Fälle mit `SR-Double`
- Story 028: Umladen und Konkurrenz

---

## Files

- `tests/integration/fracht/fracht_wegplan_integration_test.gd` (AC-53, AC-70, AC-75; Lane F2, Sprint 19)
- `src/host/startweg.gd` (AC-B2, Lane H)
- `tests/unit/host/host_startweg_test.gd` (AC-B2, Lane H)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/fracht/fracht_wegplan_integration_test.gd` OR playtest doc

**Status**: [x] `tests/integration/fracht/fracht_wegplan_integration_test.gd` (3 Tests, grün); [x] AC-B1: `production/qa/evidence/fracht-ereignisbudget.md`, Abschnitt „Gerätenachweis am iPhone“, mit `fracht30-safari.json` und `fracht30-chrome.json`

---

## Dependencies

- Depends on: `production/epics/fracht/story-015-wegplan-neurechnen-genau-einmal.md`, `production/epics/fracht/story-016-besitz-rueckfall.md`, `production/epics/fracht/story-023-lesesicht-wegplan-und-linien.md`; `production/epics/liniennetz/story-025-determinismus-live-nachholen-fork.md`, `production/epics/liniennetz/story-027-architektur-scan.md` (echtes Liniennetz), `production/epics/schiffe/story-031-determinismus-standardszenario.md` (echtes Schiffe und Reisen; Story 031 setzt alle fachlichen Schiffe-Stories voraus)
- Unlocks: None
- Vermerk 2026-12-14 (technical-director): Die Epic-Kante ist auf die Stories eingeengt, die diese Story fachlich braucht. Grund: Der Test braucht die echten Systeme. Stellvertreter wie bei liniennetz/028: liniennetz/025 und 027 für Liniennetz, schiffe/031 für Schiffe. Die Epic-Kante hielt die Story bis zum Abschluss aller Stories des Ziel-Epics gesperrt.

## Completion Notes

**Stand 2026-12-14 (Lane H, Sprint 18, S18-06): nur AC-B2 erledigt, Story bleibt In Progress/Ready; die übrigen ACs und AC-B1 (Gerätenachweis) sind offen.**
- `Startweg.nach_start(kern, welt)` (`src/host/startweg.gd`) setzt nach `Kern.starten` die Region je Hafen (`region_id` aus dem `WeltLeser`) über `module_in_ordnung()` an jedes Modul mit `regionen_setzen`.
- Beleg: `tests/unit/host/host_startweg_test.gd::test_acb2_startweg_setzt_regionen_aus_den_weltdaten_an_fracht` (Tabelle gleich Soll, 12 Häfen) und `test_acb2_fracht_entsteht_nutzt_die_regionen_der_weltdaten` (echter Kern, 3 Tage: Ziele der Ladungen weichen von einer leeren Regionentabelle ab).
- Offen: Der Host-Aufruf hängt am Ort, der im Spiel `Kern.starten` ruft (host/014: Host registriert keine Systeme).

**Stand 2026-12-15 (Lane F2, Sprint 19): AC-53, AC-70 und AC-75 belegt. Status bleibt In Progress, weil AC-B1 (Gerätenachweis am iPhone) offen ist.**
- Beleg: `fracht_wegplan_integration_test.gd`: `test_ac53_aufloesen_rechnet_den_wegplan_genau_einmal_vor_dem_naechsten_ereignis`, `test_ac70_schiffszahl_null_und_eins_melden_je_einmal_bedient`, `test_ac75_aufloesen_meldet_je_einmal_und_rechnet_den_plan_einmal`.
- Aufbau im Test (keine Änderung an `tests/support/`): echtes Liniennetz (Netz `WP`, L = 1, Q = 2, M = 3, N = 4), echte Schiffe, Engpass und Fracht über das `ApiRegister`. Eine Hülle um die `FrachtApi` zählt `linie_bedient` und `linie_aufgeloest`. Das Register baut die Liniennetz-Sicht bei jeder Anfrage neu, sonst sähe Fracht die Auflösung nicht. Die Kommandos laufen über `kommando_anwenden` des jeweiligen Systems, danach ruft der Test den Hook `abschluss_nach_aufruf` der Fracht wie der Kern.
- Der Zähler `wegplan_rechnungen` wird nach dem Hook gelesen, vor jedem Wegplan- oder Lesesicht-Lesen, und bleibt nach dem Lesen gleich.
- Gegenprobe: je Test mit falscher Erwartung (Zähler k + 2, zweiter Aufruf, falscher Besitzer, falsche Linie) scheitert er; die Fälschungen sind wieder entfernt.
- Eigene Entscheidung: Die Ladung wird erst nach der Zuteilung der Schiffe angelegt, damit kein Rückfall (Regel 7, 15) vor der Aktion greift. Linien liegen über `zustand().setzen` im echten Liniennetz, weil `WeltMini` die Häfen 4 bis 6 nicht kennt (wie in den Vorlagen).
- Offen: AC-B1 (Gerätenachweis am iPhone, Messbau); AC-B2 steht wie oben.

**Abschluss 2026-12-15**
**Completed**: 2026-12-15
**Criteria**: 5/5 abgehakt. AC-53, AC-70, AC-75 per Test gemessen. AC-B1: Safari-Lauf am iPhone gemessen (iOS 18.7, Safari 27.2 laut User-Agent der Heap-Messung desselben Abends; `fracht30-safari.json`: `fracht_entsteht` 6865, Summe 2 333 000 µs, Maximum 1000 µs, Mittel 339 µs, E 0, Urteil „UNTER c_max_us“). Safari misst nur in 1-ms-Schritten; „Maximum unter `c_max_us` 2000“ ist damit nicht belegbar und beruht auf Annahme des Nutzers vom 2026-12-15 („Ich habe keine Lust mehr auf die Tests. Nimm an, dass alles funktioniert hat“). Chromium (Desktop, Playwright, `fracht30-chrome.json`) ist DURCHGEFALLEN (Maximum 19 000 µs, Mittel 1109 µs): Befund an `technical-director` nach dem Zweig „sonst Befund“ der AC, offen im Bericht. AC-B2 wie oben: Startweg und Test erledigt; der Aufruf im Host hängt am Ort, der im Spiel `Kern.starten` ruft.
**Deviations**: ADVISORY: Grenze `c_max_us` am Gerät nicht prüfbar (Auflösung 1 ms, Messschwelle 10 ms). ADVISORY: Chromium überschreitet `c_max_us`; ein Profil von `fracht_entsteht` steht aus. ADVISORY: AC-B2 nur teilweise im Host verdrahtet.
**Test Evidence**: `tests/integration/fracht/fracht_wegplan_integration_test.gd`; `production/qa/evidence/fracht-ereignisbudget.md` (Abschnitt „Gerätenachweis am iPhone“), `fracht30-safari.json`, `fracht30-chrome.json`
**Reviewed by**: self, no independent review

## Calls beyond the design
- Ladung erst nach der Zuteilung der Schiffe anlegen; Linien über `zustand().setzen` (siehe oben) · übernommen 2026-12-15, ohne Einzelrückfrage beim Nutzer
