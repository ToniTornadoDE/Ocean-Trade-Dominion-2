# Story 019: Abschnitt `wirtschaft` Version 1 schreiben, lesen und kopieren

> **Epic**: Wirtschaft und Abrechnung
> **Status**: Complete
> **Layer**: Core
> **Type**: Integration
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-16

## Context

**GDD**: `design/gdd/wirtschaft-und-abrechnung.md` (Core Rule 12; Edge Case „Wenn ein Spielstand geladen wird“; AC-38, AC-39)
**Requirement**: `TR-wirtschaft-007`, `TR-wirtschaft-002`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Die Story schreibt den Zustand in den Abschnitt `wirtschaft` (Version 1) und liest ihn wieder: je Konto `kasse`, `schuld`, laufende Periode, Kaufmarken, Hauptbuch der letzten `perioden_max` Perioden, Summe seit Spielbeginn und Sekunde des nächsten Stichtags. Alles gehört zur Prüfsumme. Beim Laden wird nichts neu gerechnet; das nächste `stichtag`-Ereignis steht im Terminkalender des Kerns. int64-Werte durchlaufen nie eine JS-Zahl.

**ADR Governing Implementation**: ADR-0005: Fachsystem-Modulvertrag (§2 Zustandsabschnitt); ADR-0002: Spielstand und Speicher-Port (§8 Laden)
**ADR Decision Summary**: Jedes System schreibt und liest seinen Abschnitt in fester, im Code dokumentierter Feldreihenfolge über `AbschnittSchreiber`; derselbe Code schreibt in Prüfsumme und Wertbaum. `abschnitt_lesen` läuft auf einer Kopie, migriert Version für Version und gibt bei Scheitern `false` zurück.
**ADR Version**: ADR-0005 2026-12-11 · ADR-0002 2026-12-12

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Der Schreiber nutzt nur Ganzzahl, Text, Bytes, Liste mit Länge und Tabelle mit aufsteigenden Schlüsseln. Ganzzahlen sind 64 Bit; der WebKit-Rollback-Test aus ADR-0002 ist offen.

**Control Manifest Rules (this layer)**:
- Required: feste Feldreihenfolge als Kommentar an `abschnitt_schreiben`; Listen aufsteigend nach `quelle`
- Forbidden: Abgeleitetes im Abschnitt; Neuberechnung beim Laden
- Guardrail: `kopieren()` hält die Größenordnung des Spike-Forks (442 KB, 0,56 ms)

---

## Acceptance Criteria

*Aus `design/gdd/wirtschaft-und-abrechnung.md`:*

- [x] **AC-38** GIVEN ein Konto mit Zeilen und Kaufmarken, WHEN je genau ein Feld geändert wird (`kasse`, `schuld`, die Erlöse der laufenden Periode, eine Kaufmarke, eine Summe seit Spielbeginn, die Sekunde des nächsten Stichtags), THEN ändert sich P.
- [x] **AC-39** GIVEN den Zustand aus AC-21 bei +30 000, WHEN er gespeichert und geladen wird, THEN ist P gleich, es wird nichts neu gerechnet, `stichtag` +64 800 steht genau einmal in `geplante_ereignisse` von Wirtschaft (der Terminkalender des Kerns folgt aus Kern Story 030), und der Abschnitt heißt `wirtschaft`, Version 1.
- [x] GIVEN einen Abschnitt mit `kasse` = 2^63−1 und einer Summe nahe 2^63−1, WHEN er geschrieben und gelesen wird, THEN sind die Werte bitgleich (Test auf Bitverlust, ADR-0002 §8).
- [x] GIVEN `perioden_max` 14 und volle Hauptbücher für zwei Konten, WHEN der Abschnitt geschrieben wird, THEN hat jedes Konto höchstens 84 Zeilen plus sechs Summen; `kopieren()` liefert eine tiefe Kopie, deren Änderung den Abschnitt des Originals nicht ändert.

---

## Implementation Notes

- Die Feldreihenfolge steht als Kommentar an `abschnitt_schreiben`; Konten aufsteigend nach `quelle`, Zeilen nach Periodennummer und Art.
- `abschnitt_lesen(leser, version)` kennt nur Version 1 und lehnt jede andere mit `false` ab (keine Migration, ADR-0002 §8); das Verhalten bei fehlendem oder unbekanntem Abschnitt entscheidet der Spielstand (Epic `spielstand`), nicht Wirtschaft.
- Beim Laden werden Kasse, Schuld und Hauptbuch nicht abgeleitet; der Kern stellt den Terminkalender selbst wieder her (Kern Story 030), Wirtschaft plant keinen zweiten Stichtag.
- Das Verhalten wird über den Fake-Speicher des Kerns geprüft (Epic `simulationskern`, Story 010).

---

## Out of Scope

- Story 022: Kopie im Fork und Kontrollverlauf
- Story 023: Regeldaten-Version beim Laden
- Story 016: Invarianten nach dem Laden

---

## Files

src/systeme/wirtschaft/wirtschaft.gd (abschnitt_schreiben, abschnitt_lesen, _konto_lesen, kopieren)
tests/integration/wirtschaft/wirtschaft_abschnitt_test.gd

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/wirtschaft/wirtschaft_abschnitt_test.gd` OR playtest doc

**Status**: [x] `tests/integration/wirtschaft/wirtschaft_abschnitt_test.gd` (9 Fälle, grün)

---

## Dependencies

- Depends on: `production/epics/wirtschaft/story-015-stichtag-hauptbuch-und-neue-periode.md`, `production/epics/wirtschaft/story-017-ereignis-stichtag.md`, `production/epics/simulationskern/story-001-wertbaum-kodierer.md`, `production/epics/simulationskern/story-010-fake-speicher.md`, `production/epics/simulationskern/story-014-pruefsumme.md`
- Unlocks: `production/epics/wirtschaft/story-022-fork-und-kontrollverlauf.md`, `production/epics/wirtschaft/story-023-regeldatenwechsel-beim-laden.md`

## Completion Notes

**Abschluss 2026-12-16 (Koordinator)**: Unabhängiges Review durch `cavecrew-reviewer`: APPROVE, 0 blockierende Befunde; alle Hinweise behoben (strengere Leseprüfung, 8 Ablehnungstests, Kommentare). Der Engine-Helfer aus /code-review lief nicht. Gesamtsuite 3269 Fälle, 0 Fehlschläge. Status Complete.
**Stand**: In Review, 2026-12-16 (kein Abschluss auf Complete: Engine-Reviewer-Helfer lief nicht, siehe unten)
**Criteria**: 4/4 durch Tests belegt
**Deviations**: keine zur ADR. Das Format von `abschnitt_schreiben` war vorher ein Platzhalter (nur Besitzer, Kasse, Schuld); Version 1 ist jetzt komplett inkl. `stichtag_s`.
**Test Evidence**: `tests/integration/wirtschaft/wirtschaft_abschnitt_test.gd` (9 Fälle); Gesamtsuite 3261 Fälle, 0 Fehler, 0 Failures.
**Reviewed by**: self, no independent review (/code-review ohne Engine-Helfer: NOT ASSESSED)
**Offen**: Kern-Wiederherstellung der Warteschlange (Kern 030) wird hier nicht erneut getestet; geprüft ist, dass Wirtschaft nach dem Laden je Konto genau einen `stichtag` meldet. Status in `EPIC.md` und `sprint-status.yaml` nicht angefasst (Vorgabe).

## Calls beyond the design
- Konten werden aufsteigend nach `quelle` geschrieben; beim Lesen sind nicht aufsteigende oder doppelte Konten ein Fehler (`wirtschaft.gd`, `abschnitt_lesen`) · kept 2026-12-16
- Kaufmarken stehen in Buchungsreihenfolge, die Klasse als Text (`wirtschaft.gd`, `abschnitt_schreiben`) · kept 2026-12-16
- Eine doppelte Hauptbuchzeile (Periode, Art) oder ungültige Art macht den Abschnitt unlesbar (`_konto_lesen`) · kept 2026-12-16
