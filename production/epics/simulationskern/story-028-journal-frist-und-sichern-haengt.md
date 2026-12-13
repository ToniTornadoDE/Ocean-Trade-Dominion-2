# Story 028: Journal-Frist und „Sichern hängt“

> **Epic**: Simulationskern
> **Status**: Complete
> **Layer**: Foundation
> **Type**: Integration
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-13

## Context

**GDD**: `design/gdd/simulationskern.md` (Regeln 11 und 17; Edge Cases „Bestätigung eines Journal-Eintrags bleibt aus“)
**Requirement**: `TR-kern-003`, `TR-kern-012`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Bleibt die Bestätigung eines Journal-Eintrags länger als `journal_frist_ms` (2000, vorläufig) aus, geht der Kern nach Pausiert, schreibt nicht mehr und meldet „Sichern hängt“. Die Frist misst der Host in sichtbarer Zeit; im Test liefert `FakeSichtbarkeit` und ein Fake-Fristgeber das Ergebnis. Dasselbe gilt für den kleinen Eintrag mit der Zielzeit.

**ADR Governing Implementation**: ADR-0002: Spielstand und Speicher-Port (§3, §9); ADR-0003: Host, Hauptschleife und Web-Plattform (§6, Fristmessung)
**ADR Decision Summary**: `journal_frist_ms`, `platz_frist_ms` und `nachhol_sicherung_s` misst der Host nur in sichtbarer Zeit mit `Time.get_ticks_msec()`; der Kern bekommt das Ergebnis, er misst nicht selbst.
**ADR Version**: 2026-12-12 (ADR-0002, ADR-0003)

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Der Kern darf keine Uhr lesen. Der Host meldet je Iteration den Stand der sichtbaren Zeit mit `Kern.sichtbare_zeit_setzen(ms: int)` (ADR-0003 §6, ADR-0001 Port-Tabelle Zeile `UhrPort`, Nachtrag 2026-12-13, V7). Der Kern merkt sich den Stand beim Beginn der Frist und vergleicht selbst mit `journal_frist_ms`. Der Fake-Fristgeber im Test ruft `sichtbare_zeit_setzen` direkt mit festen Werten auf.

**Control Manifest Rules (this layer)**:
- Required: Frist misst nur der Host, in sichtbarer Zeit
- Required: Nach Fristablauf nur Neuladen verlässt Pausiert („Sichern hängt“)
- Forbidden: `Time` im Kern

---

## Acceptance Criteria

*Aus `design/gdd/simulationskern.md`:*

- [ ] **AC-73** GIVEN ein Fake-Speicher, der einen Journal-Eintrag nie beantwortet, WHEN `journal_frist_ms` verstreicht, THEN ist der Kern in Pausiert, schreibt nicht mehr und meldet „Sichern hängt“; beim Neuladen wirkt das Kommando genau dann, wenn sein Eintrag im Journal steht.
- [x] **AC-77** GIVEN ein Öffnen ab `fenster_min_s` und ein Fake-Speicher, der den kleinen Eintrag mit der Zielzeit nie beantwortet beziehungsweise bestätigt, WHEN die Zielzeit geschrieben wird, THEN rechnet der Kern im ersten Fall 0 Ereignisse und ist nach `journal_frist_ms` in Pausiert mit „Sichern hängt“; im zweiten endet das Fenster nach Schließen und Neuladen ohne neuen Platz an derselben Zielzeit, und der gesicherte Hauptwert ist gleich.
- [ ] **AC-78** GIVEN ein offener Journal-Eintrag, WHEN der Tab versteckt wird und der Speicher erst nach dem Wiedersichtbarwerden bestätigt, THEN rechnet der Kern dazwischen 0 Ereignisse, die Frist zählt nur sichtbare Zeit, das Kommando wirkt zuerst, und erst danach wechselt der Kern nach Nachholen, wenn der Rückstand `live_rueckstand_max_s` übersteigt; bestätigt der Speicher noch im versteckten Tab, wirkt das Kommando, und der Kern geht danach nach Pausiert.

---

## Implementation Notes

- AC-77 berührt das Fenster (Story 037, 038) nur über die bestätigte Zielzeit; die Fensterlogik testen jene Stories. Hier gilt: Schreiben der Zielzeit, Warten, Frist, Pausiert.
- Der Gegenprobe-Fall (Speicher antwortet) steht in jedem Test.
- Die Frist ruht, solange der Tab versteckt ist; das Warten darf dann beliebig lange dauern.

---

## Out of Scope

- Story 027: Journal vor Wirkung
- Story 037, 038: Fenster und Hauptwert
- Host-Epic: echte Fristmessung

---

## Files

- `src/kern/journal_frist.gd` (neu)
- `src/kern/journal_weg.gd`, `src/kern/kommando_dienst.gd`, `src/kern/kern_zustand.gd` (geändert)
- `src/kern/zwischenstand_ablauf.gd` (Sperre `frist_anbinden`, Review 2026-12-13), `tests/integration/simulationskern/simulationskern_zielzeit_haengt_test.gd`
- `src/kern/kern.gd` (additiv: `journal_frist_anbinden`, `sichtbare_zeit_setzen`, Kopf von `sichtbarkeit_setzen`)
- `tests/integration/simulationskern/simulationskern_journal_frist_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/simulationskern/simulationskern_journal_frist_test.gd` — must exist and pass

**Status**: [x] Created, 12 Tests grün (Suite 1170 Tests, Exit 0)

---

## Dependencies

- Depends on: `story-009-fakes-uhr-scheibe-sichtbarkeit.md`, `story-027-journal-vor-wirkung.md`
- Unlocks: None

---

## Completion Notes

**Umgesetzt**: `JournalFrist` (sichtbare Zeit vom Host über `Kern.sichtbare_zeit_setzen(ms)`, Frist `>` `journal_frist_ms`),
`KernZustand.sichern_haengt()` (Pausiert, Grund `sichern_haengt`, sperrt `zeigen` und `zur_rueckfrage`), `JournalWeg.haengt_setzen()`
(späte Antworten zählen nicht), `KommandoDienst` meldet `kommando_entschieden` mit Grund `sichern_haengt`. Verstecken bei offenem
Eintrag wartet auf die Antwort; Nachlauf nach Bestätigung ist `Kern.zeit_pruefen` (Rückstand über Grenze -> Nachholen erst nach Wirkung).

**Entscheidungen**: (1) Review-Punkt -1: Sentinel durch `_id_da` ersetzt; -1 trifft nie eine Antwort, die Frist beendet das Warten.
(2) Kleiner Eintrag (AC-77) über `JournalFrist.klein_schreiben`; Scheitern führt ebenfalls nach „Sichern hängt“ (GDD Regel 17).
(3) Eine Frist je Wartegruppe, Start beim ersten Warten. (4) `journal_frist_ms` kommt als Konstruktorwert; der Test liest ihn seit dem Review aus `kern_regeln.json` (Klasse B, Text "2000"). Das Lesen im Kern (`Ganzzahl.lesen` im Aufbau) steht aus. (5) `JournalFrist` muss nach dem `KommandoDienst`
gebunden werden (Reihenfolge der Signale).

**Offen**: AC-77 zweiter Fall nur zum Teil belegt (Bestätigung, Neuladen mit gleicher Zielzeit, kein Platz); Schließen des Fensters und
gleicher Hauptwert gehören zu Story 037/038. „Rechnet 0 Ereignisse“ ist nur über unveränderte Spielzeit belegt; eine Sperre im
`EreignisLauf` bei offenem kleinen Eintrag liegt beim Aufrufer (Fenster-Story). Kein `Kern`-Aufbau verdrahtet `JournalWeg` selbst.

## Review 2026-12-13 (lead-programmer, unabhängig)

**code-review**: APPROVED WITH SUGGESTIONS. **story-done**: NOT ASSESSED/offen, Status bleibt In Progress (AC-77 Fall 2 nur zum Teil belegt).
- Behoben: `journal_frist_ms` stand als 2000 im Test (Konfigurationswert im Code). Jetzt `kern_regeln.json` (`journal_frist_ms`, Klasse B) und `SzFabrik.klasse_b_lesen`. Testzahl im Status berichtigt (12, nicht 9).
- Befund (ADVISORY) `src/kern/journal_frist.gd` `zeit_setzen`: Die Frist zählt ab dem letzten gemeldeten Stand, nicht ab dem Beginn des Wartens. Die Differenz ist höchstens eine Host-Iteration lang; die Story-Notiz "Kern merkt sich den Stand beim Beginn der Frist" (Engine Notes) trifft nur dann zu, wenn der Host je Iteration vor dem Schreiben meldet. Offen für Host-Epic.
- Befund (ADVISORY) `kern.gd` `sichtbare_zeit_setzen`: Nichts im Kern ruft `JournalFrist.klein_schreiben` (Zielzeit beim Öffnen); das gehört zu Story 037/038. AC-77 Fall 1 ("rechnet 0 Ereignisse") bleibt ohne Sperre im `EreignisLauf` nur über unveränderte Spielzeit belegt.
- Offen: Gerätenachweis entfällt (kein Gerät-AC); Wiederaufnahme, wenn 037/038 stehen.

## Abschluss 2026-12-13 (nach 037 und 038)

AC-77 Fall 2 vollständig: `Fenster.frist_anbinden(JournalFrist)` schreibt die Zielzeit über `JournalFrist.klein_schreiben`; `tests/integration/simulationskern/simulationskern_zielzeit_haengt_test.gd` belegt Fall 1 (nie beantwortet: Spielzeit unverändert, nach `journal_frist_ms` Pausiert mit `sichern_haengt`, keine Meldung an den Nachweis; Gegenprobe mit Antwort) und Fall 2 (Neuladen ohne neuen Platz: `Fenster.zielzeit_uebernehmen`, Fensterende an derselben Zielzeit, gleicher Hauptwert 11). Suite 1338 Tests, Exit 0. Review nur als Selbstprüfung. story-done: COMPLETE WITH NOTES.
**Offen (ADVISORY)**: `kern.gd` ruft `JournalFrist.klein_schreiben` beim Öffnen noch nicht selbst; das gehört in die Kern-Zusammenführung (S10-07/051, `kern.gd` ist dort gesperrt). „Rechnet 0 Ereignisse“ ist über unveränderte Spielzeit belegt, nicht über eine Sperre im `EreignisLauf`.

## Unabhängiges Review 2026-12-13 (lead-programmer, Sprint 5)

**code-review**: Engine-Prüfung (Helfer) NOT ASSESSED, kein Agent-Werkzeug im Lauf; eigene Phasen: APPROVED WITH SUGGESTIONS nach Fix. **story-done**: COMPLETE WITH NOTES, Status bleibt Complete.
- Befund (war BLOCKING, behoben) `tests/.../simulationskern_zielzeit_haengt_test.gd` Fall 1: "rechnet 0 Ereignisse" war nicht belegt. Der Test rechnete nie, und nichts sperrte das Rechnen (`JournalFrist.offen()` hatte keinen Aufrufer). Beobachtet rot (2 Fehlschläge: Spielzeit 121610 und 121620 statt T). Fix: `ZwischenstandAblauf.frist_anbinden`, `rechnen_bis` rechnet bei offener oder abgelaufener Frist nichts. Test ruft jetzt `rechnen_bis` vor und nach der Frist; Gegenprobe rechnet mit Antwort.
- ADVISORY: Das Fenster-Ende-Rechnen im echten Kern (`kern.gd`, `EreignisLauf`) hat noch keine solche Sperre; Verdrahtung gehört in 051. AC-73 und AC-78 sind nicht Gegenstand dieses Reviews (Kästchen unverändert).
