# Story 005: Ports `UhrPort`, `ScheibenPort`, `SpeicherPort`

> **Epic**: Simulationskern
> **Status**: Complete
> **Layer**: Foundation
> **Type**: Logic
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-13

## Context

**GDD**: `design/gdd/simulationskern.md` (Regeln 2, 21, 26; Interactions with Other Systems)
**Requirement**: `TR-kern-001` (Kern ohne Wanduhr, Kern kennt nur injizierte Ports); mitgedeckt `TR-kern-011`, `TR-kern-013`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Der Kern definiert die Ports, über die er Zeit, Rechenbudget und Speicher erhält. Host und Spielstand implementieren sie, Tests nutzen Fakes. Diese Story legt die drei „hinein- und hinausgehenden“ Basisklassen an. Es gibt kein GDD-Kriterium dafür; die Kriterien unten stammen aus ADR-0001 Entscheidung 1 und ADR-0002 und sind kein Ersatz für ein GDD-AC.

**ADR Governing Implementation**: ADR-0001: Simulationskern: Ausführung, Kommandos, Fork und Rechenrangfolge (Entscheidung 1, Key Interfaces); Signaturen des `SpeicherPort`: ADR-0002
**ADR Decision Summary**: Der Kern definiert seine Ports als `@abstract`-Klassen; der Spielstand implementiert `SpeicherPort`, der Host `UhrPort` und `ScheibenPort`. Der Kern hängt nur von der Schnittstelle ab.
**ADR Version**: 2026-12-11 (ADR-0001), 2026-12-12 (ADR-0002)

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: `@abstract` (4.5) für Port-Klassen; typisierte Rückgaben bei Überschreibungen mit explizitem `return` (4.7). `mock()` nie direkt auf eine `@abstract`-Basisklasse (Parse Error); Tests nutzen konkrete Fakes (Story 009, 010).

**Control Manifest Rules (this layer)**:
- Required: Der Kern definiert seine Ports als `@abstract`-Klassen unter `src/kern/ports/`
- Required: Der Kern hängt nur von seiner eigenen Schnittstelle `SpeicherPort` ab
- Forbidden: `Time`, `OS`, `Engine`, `JavaScriptBridge` im Kern

---

## Acceptance Criteria

*Aus ADR-0001 Key Interfaces und ADR-0002 (kein GDD-AC vorhanden, siehe Context):*

- [ ] `UhrPort` hat `jetzt_s() -> int`; `ScheibenPort` hat `budget_us()`, `messen_us()` und `gedrosselt()`; jede ist `@abstract` und erbt von `RefCounted`.
- [ ] `SpeicherPort` führt die Methoden des Kerns an den Spielstand aus ADR-0002 (unter anderem `welt_anlegen(abschnitte, kopf)`, `klein_schreiben`, Journal-Schreiben, Platz-Schreiben und Laden) mit den dort genannten Rückmeldungen (`welt_angelegt` mit `&"ok"`, `&"nicht_verfuegbar"`, `&"gescheitert"`, `&"woanders_geoeffnet"`).
- [ ] Ein Test-Scan findet in `src/kern/ports/` keinen Bezug auf `Node`, `Time`, `OS`, `Engine` oder `JavaScriptBridge`.

---

## Implementation Notes

- Signaturen des `SpeicherPort` sind in ADR-0002 §3 bis §16 verteilt (asynchron, Bestätigung erst bei `oncomplete`). Lies die Signaturen dort, bevor die Klasse geschrieben wird; ändere sie nicht still.
- Kommentare auf jede öffentliche Methode (Doc-Kommentar mit `##`).
- Ein konkreter Fake je Port entsteht in Story 009 und 010; hier nur die Basisklassen.

---

## Out of Scope

- Story 006: `KommandoPort`, `PrognosePort`, `LesesichtPort`, `EreignisstromPort`, `NachweisPort`
- Story 009, 010: Fakes
- Spielstand-Epic und Host-Epic: die echten Implementierungen

---

## Files

- `src/kern/ports/uhr_port.gd`
- `src/kern/ports/scheiben_port.gd`
- `src/kern/ports/speicher_port.gd`
- `src/kern/ports/platz_kopf.gd` (vorläufig)
- `src/kern/lade_ergebnis.gd`
- `src/kern/kommando.gd` (Platzhalter, Story 006 ersetzt)
- `src/welt/regeldaten.gd` (Platzhalter, Epic weltdaten ersetzt)
- `tests/unit/simulationskern/simulationskern_ports_hinein_test.gd`

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/simulationskern/simulationskern_ports_hinein_test.gd` — must exist and pass

**Status**: [x] tests/unit/simulationskern/simulationskern_ports_hinein_test.gd vorhanden, Suite grün

---

## Dependencies

- Depends on: None
- Unlocks: `story-006-ports-kommando-lesesicht-strom-nachweis.md`, `story-009-fakes-uhr-scheibe-sichtbarkeit.md`, `story-010-fake-speicher.md`, `story-022-planungsformeln.md`

## Completion Notes
**Completed**: 2026-12-13
**Criteria**: 3/3 passing (deferred: none)
**Deviations**: Keine. Hinweis: `PlatzKopf` ist vorläufig (Felder nicht durch ADR-0002 festgelegt; Story 029/042 und spielstand/story-012 schärfen sie). `src/welt/regeldaten.gd` ist Platzhalter.
**Test Evidence**: tests/unit/simulationskern/simulationskern_ports_hinein_test.gd; `bash tools/ci/run-tests.sh` Exit 0 (295 Testfälle)
**Reviewed by**: self, no independent review (Code-Review durch den Lead-Programmierer-Lauf, 2026-12-13)

## Calls beyond the design
- Kept: `PlatzKopf` mit vier Feldern (`spielzeit_s`, `schema_version`, `regeldaten_version`, `journal_basis`) in `src/kern/ports/platz_kopf.gd`; ADR nennt keine Felder. · kept 2026-12-13
