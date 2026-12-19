# Story 008: Forks eines Laufs anlegen

> **Epic**: Prognose
> **Status**: Complete
> **Layer**: Feature
> **Type**: Logic
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: 2026-12-19 (umgesetzt, In Review)

## Context

**GDD**: `design/gdd/prognose.md` (Regeln 3 und 4; Edge Case „Fork lehnt Kandidaten ab“; AC-6, AC-7, AC-10)
**Requirement**: `TR-prognose-001`, `TR-prognose-002`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Ein Lauf legt vom selben Stand einen Basis-Fork ohne Kandidaten und je Kandidat einen Kandidaten-Fork an. Im Kandidaten-Fork wirkt das Kommando in der Startsekunde als Prognose-Kommando über die Kommando-Schnittstelle des eigenen Forks. Alle Forks eines Laufs teilen `prognose_seed`.

**ADR Governing Implementation**: ADR-0006: Prognose- und Nachweis-Pipeline (§2); ADR-0005: Fachsystem-Modulvertrag (§7, Prognose sendet nur in die Kommando-Schnittstelle des eigenen Forks); ADR-0001: Simulationskern (Entscheidung 4)
**ADR Decision Summary**: Ein Lauf legt n + 1 Forks an; das Kandidatenkommando wirkt nur im eigenen Fork, nie im Hauptverlauf. Prognose-Forks ziehen mit dem Ersatz-Seed.
**ADR Version**: 2026-12-11 (ADR-0006); 2026-12-11 (ADR-0005); 2026-12-13 (ADR-0001)

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: `Fachsystem.kopieren()` (ADR-0005) für die tiefe Kopie; keine Threads.

**Control Manifest Rules (Feature)**:
- Required: Prognose-Lauf mit n + 1 Forks (ADR-0006 §2).
- Forbidden: Die Prognose schreibt nie in Log, Journal oder Ereignisstrom des Hauptverlaufs.
- Guardrail: höchstens 4 Lauf-Forks (ADR-0006 §4).

---

## Acceptance Criteria

- [ ] **AC-1 n + 1 Forks (GDD AC-6).** Bei 3 Kandidaten legt der `Kern-Double` 4 Forks vom selben Stand an (1 Basis, 3 Kandidaten). Jedes Kandidatenkommando wirkt in der Startsekunde als Prognose-Kommando, die Basis erhält kein Kommando.
- [ ] **AC-2 Ablehnung im Fork (GDD AC-7).** Lehnt der Fork Kandidat 2 ab, meldet Kandidat 2 „keine Prognose“ ohne Stufe und ohne `delta`. Die Kandidaten 1 und 3 rechnen normal, und Bestätigen bleibt möglich; für Kandidat 2 entsteht weder Abschluss noch Ablage-Eintrag.
- [ ] **AC-3 Gemeinsamer Seed (GDD AC-10).** Bei 3 Kandidaten erhalten alle 4 Forks denselben `prognose_seed` (Startsekunde und Log-Länge des Stands bei der Verarbeitung der Warteschlange). Keiner erhält `welt_seed`, und der Zufallszähler des Hauptverlaufs bleibt unverändert.

---

## Implementation Notes

- Zeitpunkt: Die Forks entstehen beim Verarbeiten der Warteschlange zu Beginn von `Kern.bild()`, also aus dem Live-Stand am Ende der Hauptverlaufs-Scheibe des vorigen Bildes, an einem Ereignisrand (ADR-0006 §2, „Zeitpunkt“).
- Jeder neue Fork erhält die Brennpunkte-Adapter über die Fabrik aus Story 001.

---

## Out of Scope

- Story 009: reihum rechnen über die Messpunkte
- Story 010: Start nur in Live, sonst Wartet

---

## Files

- `src/systeme/prognose/prognose.gd` (geändert: `Lauf` mit `kandidaten_forks`, `ist_prognostizierbar`, `_lauf_anlegen`; statt neuer Datei `prognose_lauf.gd`, weil `Lauf` schon dort lag)
- `tests/integration/prognose/prognose_forks_anlegen_test.gd` (neu, 9 Tests; unter `integration`, weil er über `EchterKernAufbau` Dateien liest)
- `tests/integration/prognose/prognose_huelle_fork_leser_test.gd`, `prognose_kandidaten_lauf_test.gd` (Erwartungen auf n + 1 Forks angepasst)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/integration/prognose/prognose_forks_anlegen_test.gd` — must exist and pass

**Status**: [x] Created, 9 Tests grün

---

## Dependencies

- Depends on: `production/epics/prognose/story-003-prognose-seed.md`, `production/epics/prognose/story-007-kandidaten-filtern.md`
- Unlocks: `production/epics/prognose/story-009-lauf-rechner-reihum.md`

---

## Completion Notes

- AC-1: `Prognose._lauf_anlegen` legt den Basis-Fork ohne Kommando und je Kandidat einen Fork an; das Kandidatenkommando geht über `fork.kommandos.kommando_senden` in die Schnittstelle des eigenen Forks, Zeitstempel = Startsekunde, Log des Hauptverlaufs und Prüfsumme bleiben unverändert. `Lauf.fork` ist der Basis-Fork, `Lauf.kandidaten_forks` hält je Kandidat (gleicher Index) den Fork, `kandidaten_brennpunkte` die Adapter der Fabrik.
- AC-2: Lehnt der Fork ab (zum Beispiel `takt_unveraendert`), ist der Eintrag in `kandidaten_forks` null und `Lauf.ist_prognostizierbar(i)` false; die anderen bleiben. Abschluss und Ablage-Eintrag entstehen erst mit den Stories 013 bis 015.
- AC-3: Alle Forks ziehen mit `lauf.seed`; der Zufallszustand des Hauptverlaufs ist unverändert (Vergleich über einen Probe-Fork).
- Obergrenze ADR-0006 §4: `LAUF_FORKS_MAX` = 4 zählt jetzt lebende Forks (Basis und angenommene Kandidaten); ältere Läufe weichen, bis die Summe passt. Der Filter in `lauf_anfordern` begrenzt auf `min(massnahmen, LAUF_FORKS_MAX - 1)` Kandidaten. Die Abschluss-Forks (6) gehören zu 013 und 014 und stehen hier nicht.
- Rot-Probe: Kommando nicht an den Fork gesendet, Test-Suite rot; erste Fassung des Tests lief vor der Umsetzung rot (Parse-Fehler `kandidaten_forks`).
- Eigene Entscheidung: Rechnung der Forks je Kandidat wird auch bei Ablehnung gezählt (`forks_erzeugt`), der abgelehnte Fork wird verworfen.
- Widerspruch/offen: (1) Alle n + 1 Forks entstehen im selben Bild aus demselben Stand (ADR-0006 §2, Zeitregel); eine Verteilung auf mehrere Bilder ginge nur mit anderem Stand und ist nicht erlaubt. Bei 4 Forks je Bild und `ANFORDERUNGEN_JE_BILD` = 1 kostet ein Bild bis zu 4 Fork-Kopien; Messung (`FORK_KOSTEN_US`) und Budget gehören zu Story 012. (2) GDD Regel 2 und ADR §2 verlangen, dass eine neue Anforderung den alten Lauf ersetzt; heute weichen Läufe nur über die Fork-Obergrenze. Das gehört zu Story 011. 
- Review-Nacharbeit (2026-12-19): Der Test liegt jetzt unter `tests/integration/prognose/`. `forks_erzeugt()` heißt `forks_angelegt()` (zählt Kosten, abgelehnte Forks mit). Die Kopplung `massnahmen_je_brennpunkt + 1 <= LAUF_FORKS_MAX` ist ein `assert` in `lauf_anfordern` mit Verweis auf ADR-0006 §4 und GDD Regel 2, kein stilles `mini`. Vorstufe zu GDD Regel 2: `lauf_anfordern` ersetzt eine noch wartende Anforderung (die Nummer wird trotzdem vergeben); das Ersetzen laufender Läufe bleibt Story 011. Neue Tests: `test_neue_anforderung_ersetzt_eine_wartende`, `test_hoechstens_vier_lauf_forks_mit_angenommenen_kandidaten` (die alten Kandidaten ohne Nutzdaten werden im Fork abgelehnt, im Kommentar vermerkt); `test_neuer_lauf_ersetzt_den_alten...` heißt jetzt `test_neuer_lauf_verdraengt_den_aeltesten_bei_der_obergrenze`.
- Bildbudget: `FORK_KOSTEN_US` = 1721 (Testwelt, Einzelmessung, 2 Forks: Basis und ein Kandidat). Messung auf der realen Zustandsgröße bleibt Story 012.

Abschluss (Koordinator, 2026-12-19): Unabhängiges Review CHANGES REQUESTED (Test mit Datei-I/O unter `unit`). Behoben: Test liegt in `tests/integration/prognose/prognose_forks_anlegen_test.gd`. ADVISORY-Punkte umgesetzt: `forks_angelegt()` statt `forks_erzeugt()`, Kopplung an `LAUF_FORKS_MAX` als assert statt stillem `mini`, Variante mit angenommenen Kandidaten, Testname nach tatsächlichem Verhalten. Vorstufe zu GDD Regel 2: eine neue Anforderung ersetzt eine noch wartende; laufende Läufe ersetzt erst Story 011. Fork-Kosten auf der Testwelt 1721 µs für 2 Forks (Einzelmessung); Messung auf realer Zustandsgröße bleibt Story 012. Nachlauf Koordinator: `tests/unit/prognose` und die drei betroffenen Integrationssuiten grün. Status Complete.
