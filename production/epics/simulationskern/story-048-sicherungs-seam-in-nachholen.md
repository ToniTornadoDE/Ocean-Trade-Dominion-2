# Story 048: Sicherungs-Seam in `Nachholen`

> **Epic**: Simulationskern
> **Status**: Complete
> **Layer**: Foundation
> **Type**: Integration
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-13

## Context

**GDD**: `design/gdd/simulationskern.md` (Edge Cases „If der Tab im Nachholen geschlossen wird oder abstürzt“; Tuning Knobs `nachhol_sicherung_s`; AC-43)
**Requirement**: `TR-kern-011`, `TR-kern-008`; Spielstand-Seite `TR-spielstand-005`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Während des Nachholens wird alle `nachhol_sicherung_s` (30, vorläufig, Klasse B) Sekunden sichtbarer Zeit am Ereignisrand gesichert, damit ein langer Nachholauf nach einem Abbruch nicht von vorn beginnt. `Nachholen` (Story 023) hat dafür heute keinen Haken; der Test von Story 030 sichert in einer eigenen Schleife mit Fake-Wanduhr. Diese Story baut den Haken in `Nachholen`. Sie ist die Lücke L1 aus `production/sprints/sprint-009.md` und löst den versteckten Zyklus um Story 030 (Review 2026-12-13 nannte „Story 038/044“, die beide selbst an 030 hängen).

**ADR Governing Implementation**: ADR-0001: Simulationskern (Port-Tabelle Zeile `UhrPort`, Nachtrag 2026-12-13, V7); ADR-0003 §6 (Fristen); ADR-0002 §6 und §10 (Plätze, Kodieren am Ereignisrand)
**ADR Decision Summary**: Der Host meldet je Iteration den Stand der sichtbaren Zeit mit `Kern.sichtbare_zeit_setzen(ms)`. Der Kern merkt sich den Stand beim Beginn des Nachholens und vergleicht selbst mit `nachhol_sicherung_s` · 1000 aus Klasse B; er liest keine Uhr. Ein Platz wird nur am Ereignisrand und ohne offenen Journal-Eintrag geschrieben, über `SpeicherPort.platz_schreiben`.
**ADR Version**: 2026-12-11 (ADR-0001, Nachtrag 2026-12-13), 2026-12-12 (ADR-0002, ADR-0003)

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Kein `Time` im Kern, keine Signale. Die Scheibenuhr des `ScheibenPort` ist nicht die Fristuhr; der Seam vergleicht nur die gemeldete sichtbare Zeit.

**Control Manifest Rules (this layer)**:
- Required: Frist in sichtbarer Zeit, gemessen nur im Host; der Kern vergleicht mit dem Klasse-B-Wert
- Required: Budgets und Sicherungen nur an Ereignisrändern; eine Scheibe endet nie mitten in einem Ereignis
- Forbidden: `Time` im Kern; Konfigurationswerte als Zahl im Code

---

## Acceptance Criteria

*Aus ADR-0001 (V7), ADR-0002 §6 und §10 sowie `design/gdd/simulationskern.md` (Edge Cases, AC-43):*

- [x] **AC-1** GIVEN `SZ` im Nachholen, Beginn bei sichtbarer Zeit t0 und `nachhol_sicherung_s` aus der Klasse-B-Datei, WHEN der Fake-Fristgeber t0 + `nachhol_sicherung_s` · 1000 − 1 beziehungsweise t0 + `nachhol_sicherung_s` · 1000 meldet, THEN ruft `Nachholen` den Sicherungs-Haken im ersten Fall nicht und im zweiten genau einmal, am nächsten Ereignisrand.
- [x] **AC-2** GIVEN ein Haken, der beim Aufruf die Zahl der gerechneten Ereignisse und `laufender_schluessel()` festhält, WHEN er feuert, THEN liegt kein Ereignis halb gerechnet vor (`laufender_schluessel()` ist null), und die Spielzeit ist die des zuletzt abgeschlossenen Eintrags.
- [x] **AC-3** GIVEN eine Sicherung bei sichtbarer Zeit t1, WHEN danach weitere `nachhol_sicherung_s` · 1000 − 1 ms beziehungsweise `nachhol_sicherung_s` · 1000 ms gemeldet werden, THEN feuert der Haken im ersten Fall nicht erneut, im zweiten ein zweites Mal (der Vergleich beginnt nach jeder Sicherung neu).
- [x] **AC-4** GIVEN ein offener (gesendeter, unbestätigter) Journal-Eintrag zum Zeitpunkt der Fälligkeit, WHEN der Ereignisrand erreicht ist, THEN wird kein Platz geschrieben (Zähler des `FakeSpeicher` unverändert); die Sicherung folgt am ersten Ereignisrand nach der Bestätigung.
- [x] **AC-5** GIVEN derselbe Nachholauf einmal mit und einmal ohne angehängten Haken, mit Scheibenenden nach 1, 7 und allen Ereignissen, WHEN beide die Zielzeit erreichen, THEN sind Prüfsumme, E und Spielzeit gleich (der Haken ändert keinen Zustand).
- [x] **AC-6** GIVEN Generation 5 im Nachholen und ein übernommener, noch nicht eingearbeiteter Journal-Eintrag aus Generation 4, WHEN der Haken über den `SpeicherPort` einen Platz schreibt, THEN trägt der geschriebene Platz-Kopf `journal_basis` 4 und die Spielzeit des Ereignisrands; ohne offenen Eintrag trägt er `journal_basis` 5.
- [x] **AC-7** GIVEN Abwesenheit 0 (0 Scheiben) beziehungsweise ein Kern außerhalb von Nachholen, WHEN sichtbare Zeit über `nachhol_sicherung_s` · 1000 gemeldet wird, THEN feuert der Haken nie; ein Fork bekommt keinen Haken und schreibt nie in den Speicher.

---

## Implementation Notes

- Grundlage ist der vorhandene Rückruf `_nach_ereignis` in `src/kern/nachholen.gd` (`_ereignis_nachbereiten`); der Seam darf darauf aufsetzen oder einen eigenen Haken anbieten. Entscheidung beim Umsetzen, nicht hier.
- `nachhol_sicherung_s` fehlt in `tests/fixtures/simulationskern/kern_regeln.json`. Als Klasse-B-Text (`"30"`) ergänzen und mit `Ganzzahl.lesen` lesen, wie `journal_frist_ms` (Story 028) und `c_max_us` (Story 047).
- AC-6 nutzt `JournalWiedergabe.basis_berechnen` aus `src/kern/journal_wiedergabe.gd` (Code von Story 030, headless vorhanden). Das ist Nutzung von Code, keine Abhängigkeit vom Abschluss von 030; 030 hängt an dieser Story.
- Nach dieser Story schließt Story 030 selbst AC-43 (Test ruft den Seam statt der eigenen Schleife) und AC-71 (geschriebener Platz aus AC-6 plus Neuladen als Generation 6). Beides bleibt in 030.
- Die Verdrahtung in `kern.gd` (Ladereihenfolge Schritt 11, Wechsel Nachholen → Live) gehört Story 049.

---

## Out of Scope

- Story 030: AC-43 und AC-71 selbst belegen
- Story 049: Verdrahtung von `Nachholen` im `Kern`
- Spielstand-Epic: Sicherungspunkte auf Spielstand-Seite (`nachhol_sicherung_s` für die Platztransaktion, `spielstand/story-032`)
- Host-Epic: Zähler der sichtbaren Zeit (`host/story-014`)

---

## Files

- `src/kern/nachholen.gd` (Seam, additiv)
- `tests/fixtures/simulationskern/kern_regeln.json` (additiv: `nachhol_sicherung_s`, Klasse B)
- `tests/integration/simulationskern/simulationskern_nachholen_sicherung_test.gd` (neu)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/simulationskern/simulationskern_nachholen_sicherung_test.gd` — must exist and pass

**Status**: [x] Created, 9 Testfälle (AC-5 dreifach parametrisiert), grün

---

## Dependencies

- Depends on: `production/epics/simulationskern/story-023-nachholen-in-scheiben.md`
- Unlocks: `production/epics/simulationskern/story-030-laden-und-journal-wiedergabe.md` (AC-43, AC-71)

---

## Completion Notes

- `Nachholen.sicherung_anbinden(haken, frist_ms, weg)` und `sichtbare_zeit_setzen(ms)`: Seam als eigener Haken neben `_nach_ereignis` (Entscheidung). Der Haken `func(zeit_s: int)` läuft in `_ereignis_nachbereiten` nach Invarianten und `_nach_ereignis`, also am Ereignisrand. Der Vergleich nutzt den Stand beim `starten` (oder die erste Meldung danach) und danach den Stand der letzten Sicherung; `frist_ms` kommt als Parameter (Klasse B `nachhol_sicherung_s` mal 1000, vom Aufrufer gelesen, nie Zahl im Code).
- Offener Journal-Eintrag (`JournalWeg.wartet()`) hält die Sicherung zurück; sie bleibt fällig und feuert am ersten Rand nach der Bestätigung.
- `Nachholen.sicherung_kopf(zeit_s, eigene_generation, offene_generationen, regeldaten_version)` baut den Platz-Kopf mit `journal_basis` über `JournalWiedergabe.basis_berechnen`. Story 030 ruft im Haken `Laden.platz_sichern(abschnitte, Nachholen.sicherung_kopf(...), log_ende)` (AC-43, AC-71).
- Nebenänderung: `_ereignisse` zählt jetzt je Ereignis statt am Scheibenende, damit der Haken die Zahl der gerechneten Ereignisse sieht; nach jeder Scheibe unverändert.
- `nachhol_sicherung_s` als Text `"30"` in Klasse B der Fixture ergänzt.
- Fork: `kern_fork.gd` unberührt, enthält weder Haken noch `platz_schreiben` (Quelltextprüfung im Test). `kern.gd` unberührt; Verdrahtung ist Story 049.

## Review 2026-12-13 (lead-programmer, unabhängig)

**code-review**: APPROVED WITH SUGGESTIONS. **story-done**: COMPLETE; Status bleibt Complete.
- ACs 1 bis 7 sind durch Tests belegt (Grenzwerte frist-1 und frist, Neubeginn des Vergleichs, offener Journal-Eintrag, drei Scheibengrößen, Kopf mit `journal_basis` 4 und 5, Abwesenheit 0). Suite 1258/1258, Exit 0.
- Nebenänderung `_ereignisse` je Ereignis (`nachholen.gd` Zeile 158): geprüft. Nach jeder Scheibe gleicher Wert wie vorher (Zählung vorher am Scheibenende mit `gelaufen`); einziger weiterer Leser ist `simulationskern_journal_wiedergabe_test.gd` Zeile 158. AC-2 belegt den Zwischenstand (1 im Haken).
- ADVISORY: `test_fork_hat_keinen_haken_...` prüft den Fork per Quelltext-Suche; belegt nur, dass der Name fehlt, nicht das Verhalten. Reicht, solange der Fork keine Ports kennt.
- ADVISORY: `sicherung_kopf` hat `regeldaten_version = 0` als Vorgabewert; die Verdrahtung (Story 049) muss den echten Wert übergeben.
- ADVISORY: Fällt der gemeldete Zähler zurück (Host-Neustart), feuert nichts, bis er die alte Basis übersteigt. ADR V7 regelt das nicht; Entscheidung bei host/story-014.
- Kein Widerspruch zu ADR-0001 (Nachtrag V7); `Kern.sichtbare_zeit_setzen` selbst ist Story 049.
