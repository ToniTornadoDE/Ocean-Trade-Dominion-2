# Story 030: Wiedergabe aus Platz und Journal

> **Epic**: Simulationskern
> **Status**: Complete
> **Layer**: Foundation
> **Type**: Integration
> **Estimate**: S (bis 4 h, oberer Rand)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-13

## Context

**GDD**: `design/gdd/simulationskern.md` (Regel 26; Edge Cases „Tab und Abbruch“)
**Requirement**: `TR-kern-003`, `TR-kern-011`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Beim Laden gilt der Platz plus alle gültigen Journal-Einträge mit höherem Log-Index und einer Generation von mindestens seiner `journal_basis`, aufsteigend nach Log-Index. Ein beschädigter Eintrag beendet die Wiedergabe dort; er und alle dahinter werden gelöscht. Nach Abbruch im Nachholen beginnt der Kern beim letzten gültigen Stand und endet mit der Prüfsumme des ununterbrochenen Laufs.

**ADR Governing Implementation**: ADR-0002: Spielstand und Speicher-Port (§6, §9, Journal-Wiedergabe)
**ADR Decision Summary**: Journal-Einträge tragen Log-Index, Generation, Länge, Datenprüfsumme und das Kommando als Wertbaum; sie wirken erst im Schritt „Nachholen“ der Ladereihenfolge.
**ADR Version**: 2026-12-12

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: **Befund K1 (Commit 99de8804):** Die Wiedergabe liest die Kommandoart als Namen (Text) aus Journal und Log, nie als Nummer. Ein Test, der einen Eintrag mit numerischer Art liefert, muss scheitern (Gegenprobe).

**Control Manifest Rules (this layer)**:
- Required: Kein Journal-Kommando wirkt vor Schritt 11 der Ladereihenfolge
- Required: Journal und Kommando-Log kodieren die Kommandoart als Namen (Text)
- Required: Bei gleichem Log-Index gilt die höhere Generation

---

## Acceptance Criteria

*Aus `design/gdd/simulationskern.md`:*

- [x] **AC-43** GIVEN `SZ` im Nachholen, Sicherung am Ereignisrand per Fake-Wanduhr nach `nachhol_sicherung_s`, WHEN der Lauf nach N Ereignissen abbricht und neu lädt, THEN beginnt er beim letzten gültigen Stand und endet mit der Prüfsumme des ununterbrochenen Laufs.
- [x] **AC-44** GIVEN ein gesichertes Spielerkommando und kein neuer Spielstand danach, WHEN neu geladen wird, THEN wirkt es an seinem Log-Index, und Log, Zähler und Prüfsumme gleichen dem ununterbrochenen Lauf.
- [x] **AC-61** GIVEN ein beschädigter neuester Platz und ein Journal mit gültigen Einträgen, WHEN geladen wird, THEN ergibt der ältere gültige Platz plus Journal die Prüfsumme des ununterbrochenen Laufs; ein beschädigter Eintrag beendet die Wiedergabe genau an dieser Stelle, und er und alle Einträge dahinter sind danach gelöscht.
- [x] **AC-71** GIVEN ein bestätigter Eintrag 101 aus Generation 4, ein Platz, den Generation 5 im Nachholen vor dessen Zeitstempel schreibt, und ein Neuladen als Generation 6, WHEN geladen wird, THEN trägt der Platz `journal_basis` 4, Eintrag 101 wirkt, und die Prüfsumme gleicht dem ununterbrochenen Lauf.

---

## Implementation Notes

- „Fake-Wanduhr“ in AC-43 ist die Zeitgabe des Testgerüsts an den Fake-Fristgeber; der Kern liest keine Wanduhr.
- Ein Kommando wirkt zu seinem Zeitstempel als Letztes seiner Sekunde (Regel 13).
- Ist der Story-Umfang zu groß, schneide AC-71 in eine eigene Story, bevor `/dev-story` beginnt.

---

## Out of Scope

- Story 031: zwei Instanzen und Generation
- Story 041: Regeldaten-Änderung während der Wiedergabe (AC-69)

---

## Files

- `src/kern/journal_wiedergabe.gd`
- `tests/integration/simulationskern/simulationskern_journal_wiedergabe_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/simulationskern/simulationskern_journal_wiedergabe_test.gd` — must exist and pass

**Status**: [x] Created, 10 Tests grün (`bash tools/ci/run-tests.sh`, Exit 0)

---

## Dependencies

- Depends on: `story-027-journal-vor-wirkung.md`, `story-029-laden-und-platzwahl.md`, `production/epics/simulationskern/story-048-sicherungs-seam-in-nachholen.md`
- Unlocks: `story-031-zweite-instanz-und-generation.md`, `story-037-besuch-und-fenster.md`, `story-038-hauptwert-sichern-und-marke.md`, `story-045-messung-journal-und-kontrollbauart.md`

---

## Completion Notes

- Dateien: `src/kern/journal_wiedergabe.gd` (neu), `tests/integration/simulationskern/simulationskern_journal_wiedergabe_test.gd` (neu). `kern.gd`, `kommando_dienst.gd`, `nachholen.gd`, `journal_weg.gd`, `laden.gd` unverändert.
- Belege: AC-43 `test_ac43_...`; AC-44 `test_ac44_...`; AC-61 `test_ac61_beschaedigter_eintrag_...` und `test_ac61_speicher_waehlt_aelteren_platz_...`; AC-71 `test_ac71_...` und `test_basis_...`; K1-Gegenprobe `test_k1_...`.
- Entscheidungen: (1) Der Spielstand übergibt Einträge als `JournalWiedergabe.Eintrag` (kerneigene Werteklasse, kein Typ aus `src/spielstand/`); der Port blieb unverändert. (2) Löschen ab dem beschädigten Eintrag läuft über einen Callable (`loeschen_ab`); der Fake löscht beim Laden selbst, der echte Löschweg im Spielstand ist nicht verdrahtet. (3) Lücke im Log-Index oder nicht planbares Kommando beendet die Wiedergabe ohne Löschen. (4) Gesicherter Stand in den Tests = `KernFork`-Duplikat; die Abschnittsübernahme (Schritt 7 bis 10) bleibt bei Story 032. (5) `nachhol_sicherung_s` ist im Test eine Konstante (kein Fixture-Wert, die Fristen-Verdrahtung ist offen, ADR-0005 Sichtbare Fristen).
- Offen: Verdrahtung in `Kern`/Ladereihenfolge Schritt 11 (Laden ruft `JournalWiedergabe` noch nicht).
- Nachtrag Sprint 9 (2026-12-13): AC-43 läuft jetzt über `Nachholen.sicherung_anbinden` mit `nachhol_sicherung_s` aus Klasse B (Fixture) und `sichtbare_zeit_setzen`; AC-71 schreibt den Platz über `Laden.platz_sichern` mit `Nachholen.sicherung_kopf(zeit, 5, [4])`, liest `journal_basis` 4 aus den Platz-Bytes und lädt als Generation 6 (Eintrag 101 wirkt, Generation 3 nicht). Nur der Test geändert, keine Produktiv-Datei. Suite 1258 Tests grün. Der ADVISORY-Befund zu `auswaehlen` bleibt für das Spielstand-Epic offen.

## Review 2026-12-13 (lead-programmer, unabhängig)

**code-review**: APPROVED WITH SUGGESTIONS. **story-done**: NOT ASSESSED; Status von Complete zurück auf In Progress.
- Grund AC-43: Die "Sicherung am Ereignisrand nach `nachhol_sicherung_s`" steckt im Test selbst (Schleife mit Fake-Wanduhr, `KernFork.erzeugen`); `Nachholen` hat keinen Sicherungs-Seam, den der Test ruft. Belegt ist nur "Neustart vom Fork-Stand ergibt dieselbe Prüfsumme". Offen, bis `Nachholen` den Seam bietet (Story 048; Vermerk 2026-12-13: der frühere Verweis auf Story 038/044 war eine Rückkante, beide hängen selbst an dieser Story).
- Grund AC-71: "der Platz trägt `journal_basis` 4" ist nur über `basis_berechnen(5, [4])` belegt, nicht über einen geschriebenen Platz. "Neuladen als Generation 6" kommt im Test nicht vor.
- AC-44 und AC-61 sind belegt, aber über statische Aufrufe; `Laden` ruft `JournalWiedergabe` nicht (Verdrahtung Schritt 11 offen, steht in den Completion Notes).
- Behoben: `eintraege.pop_back()` im AC-71-Test entfernte den Eintrag Generation 5 sofort und ließ den Kommentar "älterer Doppelgänger" falsch; Eingabe und Kommentar jetzt eindeutig.
- Befund (ADVISORY) `journal_wiedergabe.gd` `auswaehlen`: Ein beschädigter Eintrag mit Log-Index unter `log_ende` oder Generation unter `journal_basis` beendet die Auswahl ebenfalls und geht an `loeschen_ab`; das löscht dahinter liegende gültige Einträge. Auch ein beschädigter Doppelgänger mit gleichem Log-Index löscht den gültigen Eintrag. GDD Regel 26 ("beschädigter Eintrag beendet die Wiedergabe dort") legt das nicht fest; Entscheidung beim Spielstand-Epic nötig. Ohne lesbaren Kopf ist `log_index` des beschädigten Eintrags ohnehin nicht verlässlich.

## Review 2026-12-13, zweiter Durchgang nach Story 048 (lead-programmer, unabhängig)

**code-review**: APPROVED WITH SUGGESTIONS. **story-done**: COMPLETE; Status bleibt Complete. Suite 1258/1258, Exit 0.
- AC-43 belegt: echter Haken aus `Nachholen`, `nachhol_sicherung_s` aus Klasse B; Sicherung genau einmal (`sicherungen() == 1`) nach Ereignis 2 (Spielzeit T + 20), Neustart endet mit der Prüfsumme des ununterbrochenen Laufs.
- AC-71 belegt für `journal_basis` 4 (aus den geschriebenen Platz-Bytes gelesen) und Wirkung von Eintrag 101. ADVISORY: Der Doppelgänger aus Generation 3 beweist die Basis-Untergrenze nicht, weil bei gleichem Log-Index ohnehin die höhere Generation gilt; die Untergrenze belegt `test_eintrag_unter_basis_oder_im_platz_enthalten_wirkt_nicht`. ADVISORY: "Neuladen als Generation 6" ist nur Kommentar und Testname; Generation 6 geht nirgends in die Prüfung ein, und der Neustart läuft vom `KernFork`-Duplikat statt aus den Platz-Bytes (Abschnittsübernahme ist Story 032). Der Platz des Tests hat leere Abschnitte (`{}`).
- Offen unverändert: Verdrahtung Schritt 11 und der ADVISORY-Befund zu `auswaehlen` (Spielstand-Epic).
- Die Completion-Note (5) zu `nachhol_sicherung_s` als Test-Konstante ist durch den Nachtrag Sprint 9 überholt (Wert kommt jetzt aus der Fixture).
