# Story 027: Journal vor Wirkung

> **Epic**: Simulationskern
> **Status**: Complete
> **Layer**: Foundation
> **Type**: Integration
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-13

## Context

**GDD**: `design/gdd/simulationskern.md` (Regeln 11 und 26)
**Requirement**: `TR-kern-003`, `TR-kern-011`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Ein Spielerkommando geht vor seiner Wirkung in das Journal. Bis zur Bestätigung rechnet der Kern nicht weiter und nimmt kein weiteres Kommando an: Ein zweites wird mit `wartet_auf_sicherung` abgelehnt und nicht vorgemerkt. Scheitert das Schreiben, lautet die Ablehnung `nicht_gesichert`, das Kommando wirkt nicht, und alle Vormerkungen verfallen. KI-Kommandos gehen ohne Journal direkt nach der Prüfung in das Log.

**ADR Governing Implementation**: ADR-0002: Spielstand und Speicher-Port (§3, §6, Journal); ADR-0001 Entscheidung 2
**ADR Decision Summary**: Journal-Einträge werden angehängt, bevor ein Spielerkommando wirkt; ein Schreiben gilt erst bei Bestätigung als erfolgt. Die Prüfung der Generation und der Eintrag liegen in derselben Transaktion.
**ADR Version**: 2026-12-12 (ADR-0002), 2026-12-11 (ADR-0001)

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Der Speicher antwortet asynchron; der Kern wartet über Zustand und `bild()`, nicht über `await` auf einer Engine-Uhr. **Befund K1 (Commit 99de8804):** Der Journal-Eintrag trägt das Kommando als Wertbaum mit der Kommandoart als Namen (Text), nie als Nummer.

**Control Manifest Rules (this layer)**:
- Required: Journal-Einträge werden angehängt, bevor ein Spielerkommando wirkt
- Required: Journal und Kommando-Log kodieren die Kommandoart als Namen (Text), nie als Nummer
- Forbidden: ein Schreiben vor `oncomplete` als bestätigt behandeln; Wirkung vor Bestätigung

---

## Acceptance Criteria

*Aus `design/gdd/simulationskern.md`:*

- [ ] **AC-18** GIVEN ein Stub-System lehnt Kommando A ab und nimmt B an, WHEN beide eintreffen, THEN liefert A einen Grund und lässt Log und Prüfsumme unverändert, B erhält den nächsten Log-Index unverändert, und das Spielerkommando liegt beim Rücksprung im Fake-Speicher.
- [ ] **AC-60** GIVEN ein Fake-Speicher, dessen Journal-Schreiben scheitert, WHEN ein gültiges Spielerkommando eintrifft, THEN lautet die Ablehnung `nicht_gesichert`, und Log, alle Zähler und Prüfsumme bleiben unverändert.
- [ ] **AC-74** GIVEN ein offener Journal-Eintrag, WHEN ein zweites Spielerkommando eintrifft, THEN lautet die Ablehnung `wartet_auf_sicherung`, und Vormerkungen, Log, Zähler und Prüfsumme bleiben unverändert.

---

## Implementation Notes

- Zu AC-60: Jeder Fehlerfall-Test enthält die Gegenprobe ohne Fehler (Fake-Speicher normal).
- Die Reihenfolge ist Prüfen, Vormerken, Journal schreiben, Bestätigung, Annahme, Wirkung, Log (Regel 11). Die Reihenfolge beim ersten Eingriff eines Besuchs (Zwischenstand, Nachweis-Aufrufe) kommt in Story 037 und 038.
- Ein Test liest nach der Bestätigung den Journal-Eintrag aus dem Fake und prüft, dass die Art als Text vorliegt.

---

## Out of Scope

- Story 028: Frist, „Sichern hängt“
- Story 030: Wiedergabe aus dem Journal
- Spielstand-Epic: der echte Journal-Speicher

---

## Files

- `src/kern/journal_weg.gd`
- `src/kern/kommando_dienst.gd` (additiv: Parameter `journal`, Signal `kommando_entschieden`, Grund `wartet_auf_sicherung`/`nicht_gesichert`)
- `src/kern/pruef_ergebnis.gd` (additiv: Feld `offen`)
- `tests/integration/simulationskern/simulationskern_journal_vor_wirkung_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/simulationskern/simulationskern_journal_vor_wirkung_test.gd` — must exist and pass

**Status**: [x] Created, 10 Tests grün

---

## Dependencies

- Depends on: `story-010-fake-speicher.md`, `story-018-kommando-log-und-annahme.md`, `story-019-zustandsmaschine-und-annahmeregeln.md`
- Unlocks: `story-028-journal-frist-und-sichern-haengt.md`, `story-029-laden-und-platzwahl.md`, `story-030-laden-und-journal-wiedergabe.md`

## Completion Notes
**Completed**: 2026-12-13
**Criteria**: 3/3 passing (AC-18, AC-60, AC-74 durch `simulationskern_journal_vor_wirkung_test.gd`)
**Deviations**: Keine zur ADR. Offene Punkte (advisory): (1) Scheitert `kommando_einreihen` (`nicht_planbar`) erst nach bestätigtem Journal-Eintrag, bleibt der Eintrag im Journal; (2) `Kern` verdrahtet Dienst und JournalWeg noch nicht (Zusammenführung, spätere Story); (3) "Beanspruchen gescheitert gilt als nicht_gesichert" (Regel 26) gehört zu Story 029; (4) Frist und "Sichern hängt" sind Story 028.
**Test Evidence**: `tests/integration/simulationskern/simulationskern_journal_vor_wirkung_test.gd`, 10 Tests; Suite `bash tools/ci/run-tests.sh`: 980 Fälle, Exit 0
**Reviewed by**: Selbstreview nach /code-review-Kernphasen (kein Subagent)

**Unabhängiges Review 2026-12-13**: Befund (BLOCKING, behoben): Ein KI-Kommando wurde bei offenem Spielereintrag angenommen und bekam denselben vorgemerkten Log-Index; die späte Bestätigung scheiterte dann in `kommando_einreihen` (`nicht_planbar`, Fehlerzähler +1), obwohl der Eintrag bestätigt im Journal stand. Fix: `wartet_auf_sicherung` gilt für jedes Kommando (`kommando_dienst.gd` `_zustandsgrund`); Test `test_ki_kommando_wartet_beim_offenen_eintrag_und_stiehlt_den_log_index_nicht` ersetzt den alten, der die Annahme festschrieb. Das Fehlschlagen gegen den alten Code ist nur durch Ablaufanalyse belegt, nicht durch Lauf. Offen (advisory): (a) `kommando_einreihen` nach bestätigtem Journal bleibt unlösbar ohne Vorabprüfung der Planbarkeit, praktisch nur bei Spielzeit am Maximum erreichbar; (b) `PruefErgebnis.offen` hat `angenommen=false` mit leerem Grund, Aufrufer müssen `offen` zuerst prüfen; (c) `journal_anhaengen` liefert -1 nicht definiert, `JournalWeg` würde dann nie abschließen (Story 028 Frist fängt das ab).

## Calls beyond the design
- `PruefErgebnis.offen` (true, solange die Journal-Antwort aussteht) und Signal `KommandoDienst.kommando_entschieden` für späte Antworten; `src/kern/pruef_ergebnis.gd`, `src/kern/kommando_dienst.gd` · kept 2026-12-13
- Jede Antwort außer `ok` (auch `woanders_geoeffnet`, `speicher_voll`) lautet `nicht_gesichert`; `src/kern/journal_weg.gd` · kept 2026-12-13
- `wartet_auf_sicherung` gilt auch für `kommando_pruefen`, nach dem Zustandsgrund; `src/kern/kommando_dienst.gd` · kept 2026-12-13
- Solange ein Eintrag offen ist, läuft `_live_nachfuehren` nicht (Kern rechnet nicht weiter) · kept 2026-12-13
