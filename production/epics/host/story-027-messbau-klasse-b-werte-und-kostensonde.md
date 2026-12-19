# Story 027: Messbau lädt Klasse-B-Werte und baut die Kostensonde

> **Epic**: Host
> **Status**: Complete
> **Layer**: Foundation
> **Type**: Integration
> **Estimate**: M (etwa 1 Tag)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-19 (Abschluss nach Chromium-Lauf des Messbau-Exports); 2026-12-19 (Messszene und Messbau-Start gebaut, AC-3 wartet auf den Chromium-Lauf; zuvor 2026-12-17 AC-1 und AC-2 umgesetzt; zuvor 2026-12-16 angelegt durch producer, Planung Sprint 21; Befunde B18 und B8, Einordnung S20-A3)

## Context

**GDD**: keines; Anforderungen aus `design/gdd/simulationskern.md` und ADR-0003
**Requirement**: `TR-kern-013`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Befund B18 (`production/sprints/sprint-020-td-befunde.md`): Der Host lädt `assets/data/regeldaten/kern_klasse_b.json` nirgends, die Kostensonde entsteht im Spiel nicht, und das Messbau-Preset schließt `tests/*` aus, sodass Messszenen nur im Testbau laufen. Messwerte aus dem Testbau tragen Invariantenprüfung und Seams mit und sind für Budgets nicht gültig. Dazu B8: 058 AC-8 hat keinen Messwert am echten Fracht, weil der Host `einreihen_messung_setzen` im Messbau nicht einschaltet.

**Entscheidung des technical-director (S20-A3):** `tests/*` kommt nicht ins Messbau-Preset. Die Messszenen, die im Messbau laufen sollen, wandern unter den Code-Root (Vorschlag `src/host/messbau/`), geschützt durch das Feature-Tag `messbau` wie `MessbauSteuerung`.

**ADR Governing Implementation**: ADR-0003 („Messbau an“, Startfehler); ADR-0001 (Nachtrag Klasse-B-Werte); ADR-0008 (Messinfrastruktur)
**ADR Decision Summary**: Der Host liest die Klasse-B-Werte des Kerns beim Start und gibt sie vor dem ersten `zeit_pruefen()` über die vorgesehenen Setter weiter; ein fehlender Wert ist ein Startfehler mit Grund. Messungen gelten nur aus dem Messbau-Export, nicht aus dem Testbau.
**ADR Version**: 2026-12-14 (ADR-0003, Last Verified); 2026-12-13 (ADR-0001, Last Verified); 2026-12-07 (ADR-0008, Last Verified)

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Export-Presets und Feature-Tags im Web-Export; vor dem Bau `docs/engine-reference/godot/` prüfen.

---

## Acceptance Criteria

- [x] **AC-1** Der Host liest `kern_klasse_b.json` beim Start und übergibt die Werte über die vorgesehenen Setter vor dem ersten `zeit_pruefen()`. Fehlt die Datei, scheitert der Start mit Grund.
- [x] **AC-2** Im Messbau erzeugt der Host die `EreignisKostenSonde` und schaltet `einreihen_messung_setzen(true)`. Im Spieler-Preset gibt es weder Sonde noch Uhrlesung.
- [x] **AC-3** Die Messszenen laufen aus dem Messbau-Export (ohne `tests/*`), belegt durch einen Chromium-Lauf über das Playwright-Plugin `playwright@claude-plugins-official` mit Nachweis in `production/qa/evidence/`.

---

## Implementation Notes

- AC-1 und AC-2 sind headless testbar; AC-3 braucht einen Web-Export und Chromium, aber kein Gerät.
- Diese Story ist Voraussetzung für das Fracht-Profil (B21) und für `simulationskern/044`.
- `src/host/host_start.gd` wird auch von engpass/037 geändert; nicht parallel bauen.

---

## Out of Scope

- Profil von `fracht_entsteht` (eigene Fracht-Story, nach dieser)
- Messung am iPhone
- Änderungen an `design/` und `docs/`

---

## Files

- `src/host/host_start.gd`, `src/host/messbau_steuerung.gd`, `src/host/messbau/` (neu, Messszenen), `export_presets.cfg` (Messbau-Preset)
- `tests/integration/host/host_klasse_b_test.gd` (neu), `tests/integration/host/host_messbau_steuerung_test.gd`, `tests/integration/host/host_messbau_szene_test.gd` (neu)
- Neu (2026-12-19): `src/host/messbau/messbau_start.gd/.tscn`, `src/host/messbau/messbau_klasse_b_szene.gd/.tscn`, `project.godot` (`run/main_scene.messbau`)
- Nachweis: `production/qa/evidence/host-messbau-klasse-b-evidence.md`

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/host/host_klasse_b_test.gd` — must exist and pass
- Chromium-Lauf aus dem Messbau-Export: `production/qa/evidence/host-messbau-klasse-b-evidence.md`

**Status**: Integrationstests `tests/integration/host/host_klasse_b_test.gd` und `host_messbau_szene_test.gd` grün; Chromium-Nachweis `production/qa/evidence/host-messbau-klasse-b-evidence.md` (AC-3, `"urteil":"OK"`)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Dependencies

- Depends on: `production/epics/simulationskern/story-047-messbau-kosten-je-ereignisart.md` (Complete); seriell nach `production/epics/engpass/story-037-wirtschaftapi-ueber-apis-verdrahten.md` wegen `src/host/host_start.gd` (keine fachliche Abhängigkeit)
- Unlocks: `production/epics/simulationskern/story-044-messung-nachholen-und-scheibe.md` (Messbau als Voraussetzung, keine harte Kante)

---

## Completion Notes (2026-12-17, dev-story)

**Umgesetzt (AC-1, AC-2):**
- `src/host/host_klasse_b.gd` (neu, `HostKlasseB`): liest und prüft `kern_klasse_b.json`; im Spieler-Lauf entfernt es `messschwelle_us`/`c_max_us` aus dem Block (keine Sonde, keine Uhrlesung), im Messbau sind sie Pflicht; ruft die Setter `uhr_plausibel_setzen` und `nachhol_sicherung_setzen`, wenn der Block die Werte trägt.
- `src/host/host.gd`: neues Feld `Eingaben.kern_klasse_b_roh`, Fehlerart `FEHLER_KERN_KLASSE_B`, `Ergebnis.fehler_grund`; Übergabe an `Kern.klasse_b_uebernehmen` direkt nach dem Kernbau (vor Systemstart, Laden, Gründung, `zeit_pruefen`); im Messbau `kosten_sonde().einreihen_messung_setzen(true)` (B8).
- Test: `tests/integration/host/host_klasse_b_test.gd` (13 Fälle, grün); `host_spielstart_test.gd` übergibt jetzt die echte Datei.

**Entscheidungen:**
- Leerer Text ist nur bei `systeme_starten == true` (echter Spielstart) ein Startfehler; sonst bleibt der alte Weg, damit ältere Host-Tests laufen.
- `assets/data/regeldaten/kern_klasse_b.json` trug nur die Sondenwerte; `Kern.klasse_b_uebernehmen` verlangt mehr. Die Datei wurde um die vorläufigen Werte aus `tests/fixtures/simulationskern/kern_regeln.json` ergänzt (Journal, Besuch, Fenster, Takt, Nachweis, Rückstand). Die Tests von weltdaten/029 und fracht lesen nur die zwei Sondenschlüssel.

**Offen:**
- AC-3: Web-Export Messbau, Chromium-Lauf über Playwright-Plugin und Nachweis `production/qa/evidence/host-messbau-klasse-b-evidence.md`. Auch fehlend: Messszenen unter `src/host/messbau/` (noch keine Messszene vorhanden).
- Prüfen im Export: Die Presets Spieler und Messbau haben `include_filter="src/*.js"`; ob `kern_klasse_b.json` im Export liegt (JSON als Ressource unter `all_resources`), ist ungeprüft. `export_presets.cfg` wurde nicht angefasst.

### Nachbesserung nach Review (2026-12-17)

- **Asset**: `nachweis_vorlauf_us` auf 2000000 (GDD Z. 498, ADR-0001); `uhr_plausibel_s` = 8640000 (GDD Z. 477) und `nachhol_sicherung_s` = 30 (GDD Z. 478) aufgenommen. **Abweichung**: Die Test-Fixture `tests/fixtures/simulationskern/kern_regeln.json` trägt `nachweis_vorlauf_us` weiter als 2000 (Bahn K, nicht angefasst).
- **Pflicht**: `HostKlasseB.lesen` verlangt `uhr_plausibel_s` und `nachhol_sicherung_s`; fehlt einer oder ist er ungültig, scheitert der Start mit Grund (zwei Fehlertests).
- **Lücke**: Der Kern hat keine Getter für beide Werte, `src/kern` ist tabu. Die Wirkung im Kern ist nicht belegt; der Test belegt nur die gelesenen Dateiwerte und den fehlerfreien Start.
- **Reihenfolge**: Der Test belegt nur, dass die Sonde direkt nach `starten()` steht (ohne Bild, ohne `zeit_pruefen`); die Reihenfolge vor `laden_starten` ergibt sich aus dem Code in `Host.starten`.
- **Bewusst offen** (Kern fordert sie nicht; Quelle ist je ein eigenes Epic oder der Messlauf, Prüfpunkt A): `reserve_us`, `budget_*` (Scheibenbudget, liegt in `HostScheiben.Werte`), `puffer_max` (Strom, hängt am Epic Ereignisse und Darstellung), `nachhol_budget_us`, `prognose_erstanzeige_us`, `horizont_s` (Prognose-Epic). Ohne sie baut der Kern keinen Strom und keine Prognose.
- **Quelle `messschwelle_us` = 10000**: Weder GDD noch ADR nennen den Wert. Er stammt aus der Test-Fixture `kern_regeln.json` (Story simulationskern/047) und ist vorläufig, nicht am Referenzgerät gemessen.
- **Leerer Text**: Er scheitert nur bei `systeme_starten == true`. Den Produktivaufrufer, der `kern_klasse_b_roh` mit `HostKlasseB.laden()` setzt, liefert einstieg/001.
- Spieler-Lauf ohne Uhrlesung: Ohne Sonde (`kosten_sonde()` ist null) gibt es keinen Aufruf, der die Uhr liest; im Messbau liefert `einreihen_beginnen()` einen Startwert (Gegenprobe im selben Test).

### Messszene und Messbau-Start (2026-12-19, dev-story Bahn E)

- **Neu** `src/host/messbau/`: `messbau_start.tscn` ist im Messbau die Hauptszene (`run/main_scene.messbau` in `project.godot`, wie `run/main_scene.testbau`). Ohne Parameter wechselt sie in `host.tscn` (Spiel wie im Spieler, nur mit Tag `messbau`); `?szene=klasse_b` wechselt in `messbau_klasse_b_szene.tscn`. Die Szene startet den Host, prüft Klasse-B-Datei, Sonde, `einreihen_messung`, Tag und Fehlen von `tests/*` und druckt `MESSBAU_KLASSE_B {json}` mit `urteil` `OK` oder `FEHLER`.
- **Export-Preset**: `export_presets.cfg` unverändert. Messbau und Spieler schließen `tests/*` aus; `export_filter="all_resources"` nimmt die `.json` mit (Beleg: Spieler-Export lief laut einstieg/001 ohne Startfehler). Die Messszenen liegen unter `src/`, also im Export.
- **Entscheidung**: `project.godot` wurde angefasst (eine Zeile), damit der Messbau eine Messszene wählen kann, ohne `host.gd` zu ändern. `host.gd` unverändert.
- Test: `host_messbau_szene_test.gd` (8 Fälle, grün).
- **AC-3 offen**: Export `Messbau`, Chromium, Konsolenzeile `MESSBAU_KLASSE_B` mit `"urteil":"OK"` unter `/index.html?szene=klasse_b` (Koordinator).

Abschluss (Koordinator, 2026-12-19): Messbau-Export in Chromium: `?szene=klasse_b` meldet `MESSBAU_KLASSE_B` mit `"urteil":"OK"` und allen Werten wie erwartet; ohne Parameter startet das Spiel ohne Fehler; im Spieler-Export wirkt `?szene=klasse_b` nicht (`host-messbau-klasse-b-evidence.md`). Unabhängiges Review: APPROVED WITH SUGGESTIONS. Übernommen: Die Berichtszeile nennt jetzt `fehler_grund` (Test `test_bericht_nennt_den_grund_eines_startfehlers`, ohne den Fix rot gesehen). Geprüft: `einreihen_beginnen()` liest nur die Uhr und ändert keinen Zustand. Folgepunkte: Spieler-Preset schließt `src/host/messbau/*` und `addons/gdUnit4/*` nicht aus (erreichbar sind die Messszenen dort nicht, Feature-Tag). Safari am iPhone: nicht gemessen, vom Nutzer am 2026-12-15 als erfolgreich angenommen. Status Complete.
