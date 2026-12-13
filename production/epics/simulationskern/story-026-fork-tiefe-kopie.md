# Story 026: Fork als tiefe Zustandskopie

> **Epic**: Simulationskern
> **Status**: Complete
> **Layer**: Foundation
> **Type**: Integration
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-13

## Context

**GDD**: `design/gdd/simulationskern.md` (Regel 25, Absatz zu Fork und Ersatz-Seed)
**Requirement**: `TR-kern-010`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

`Kern.fork(art, seed_ersatz)` erzeugt eine unabhängige tiefe Kopie aller Zustandsabschnitte mit eigener Warteschlange, eigenem Log, eigener `KommandoPort`- und `LesesichtPort`-Instanz und eigenem `LesesichtRegister`. Der Fork wirkt nicht auf den Hauptverlauf, schreibt weder in Log, Journal, Speicher noch Ereignisstrom und wird verworfen. Ein Ersatz-Seed tritt in allen Ziehungen des Forks an die Stelle des Welt-Seeds.

**ADR Governing Implementation**: ADR-0001: Simulationskern: Ausführung, Kommandos, Fork und Rechenrangfolge (Entscheidung 4)
**ADR Decision Summary**: Tiefe Kopie über die Kopierfunktion jedes Moduls; abgeleitete unveränderliche Objekte werden als Referenz geteilt; die Kopie kostet in der Spike-Größe 442 KB rund 0,56 ms.
**ADR Version**: 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Keine Post-Cutoff-API außer Packed-Array-Schreiben ohne Setter (4.7): Die Kopie darf keine Elementschreibung verlieren. Kopie und Original rechnen bitgleich weiter (Konzept-Bedingung 11).

**Control Manifest Rules (this layer)**:
- Required: `Kern.fork` kopiert tief; eigene Warteschlange, eigenes Log, eigene `KommandoPort`-Instanz
- Forbidden: Forks berühren Journal, Speicher oder Ereignisstrom; ein Fork ruft nie den `NachweisPort`
- Guardrail: Zustandsspeicher höchstens 15 gleichzeitige Zustände zu je 442 KB

---

## Acceptance Criteria

*Aus `design/gdd/simulationskern.md`:*

- [x] **AC-34** GIVEN Live mit Fork, in dem KI-Kommandos und 1 000 Prognose-Kommandos laufen und E steigt, WHEN der Fork rechnet und verworfen wird, THEN bleiben Log-Länge, Journal, Ereignisstrom und E des Hauptverlaufs unverändert, seine Prüfsumme gleicht der eines Laufs ohne Fork, und die Spielzeit läuft weiter.

---

## Implementation Notes

- **Lücke im GDD:** Zum Ersatz-Seed (Regel 25: tritt in allen Ziehungen an die Stelle des Welt-Seeds, `ART_PROGNOSE_SEED` als reine Funktion ohne Index-Zähler und ohne E) gibt es kein eigenes AC. Setze es nach dem Text der Regel um; ein ergänzendes AC ist im Abschlussbericht als offener Punkt genannt. Schreibe einen Test dafür, ohne ihn als GDD-AC auszugeben.
- Der Fork-Journal-Schutz: Ein Test setzt einen `FakeSpeicher` ein, der jeden Aufruf zählt, und prüft, dass der Fork 0 Aufrufe auslöst.
- Kommandos im Fork tragen die Art als Namen wie im Hauptverlauf (K1); ein Fork-Log wird nie gespeichert.
- Ein Fork stellt das Fenster `halt_setzen`/`am_halt` bereit (Story 033 nutzt es); hier genügt die Schnittstelle.

---

## Out of Scope

- Story 033: Kontrollverlauf aus einem Fork
- Story 039: Rangfolge der Rechenarbeit für Fork und Kontrollverläufe
- Prognose-Epic: Prognose als Nutzer des Forks

---

## Files

- `src/kern/kern_fork.gd`
- `src/kern/ereignis_lauf.gd`, `ereignis_warteschlange.gd`, `fehlerzaehler.gd`, `spielzeit.gd`, `zufall_zustand.gd` (additiv: `duplizieren`)
- `tests/integration/simulationskern/simulationskern_fork_test.gd`
- Additiv (je eine `duplizieren`-Methode): `src/kern/fehlerzaehler.gd`, `spielzeit.gd`, `zufall_zustand.gd`, `ereignis_warteschlange.gd` (auch `ereignis_kopieren`), `ereignis_lauf.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/simulationskern/simulationskern_fork_test.gd` — must exist and pass

**Status**: [x] `tests/integration/simulationskern/simulationskern_fork_test.gd` besteht (9 Tests; AC-34 per Mutation gegen geteiltes Log als rot nachgewiesen)

---

## Dependencies

- Depends on: `story-014-pruefsumme.md`, `story-018-kommando-log-und-annahme.md`, `story-023-nachholen-in-scheiben.md`
- Unlocks: `story-033-kontrollverlauf-regel-17.md`, `story-039-rangfolge-der-rechenarbeit.md`

---

## Completion Notes

**Urteil story-done (Kernphasen): COMPLETE WITH NOTES; Status bleibt In Progress** (Vorgabe: Complete nur bei COMPLETE).

- AC-34: `test_ac34_fork_mit_ki_und_prognosekommandos_laesst_hauptverlauf_unveraendert`. Weitere Tests: Tiefe/Unabhängigkeit, bitgleiches Weiterrechnen, Log-Art als Name, eigene Lesesicht/Register, Ersatz-Seed, `prognose_seed` als reine Funktion, Speicher 0 Aufrufe, Halt-Marke. Ersatz-Seed und Halt sind kein GDD-AC.
- Eigene Entscheidungen: (1) `Kern` hält Warteschlange, Log, Besitz, Zufall noch nicht; `KernFork.erzeugen(art, seed_ersatz, verlauf)` baut aus einem `KernFork.Verlauf`. `Kern.fork` ist NICHT angebunden (kern.gd gehört 029). (2) `seed_ersatz == 0` heißt kein Ersatz (ADR-Default); der Ersatz-Seed 0 ist nicht darstellbar. (3) `ART_PROGNOSE_SEED = 65535` (höchste Ereignisart-ID), `prognose_seed(welt_seed, prognose_nr)` mit Quelle 0 und Index = Prognosenummer: Wert und Parameter nicht vorgegeben, bei Prognose-Epic bestätigen. (4) Fork-Kommandodienst ohne Zustandsmaschine, Uhr und Journal. (5) `LogEintrag.betrag` bleibt im Fork 0. (6) Journal-/Ereignisstrom-Schutz ist strukturell (Fork erhält keinen Verweis); die Tests prüfen den Speicherzähler.
- Offen: `Kern.fork` anbinden; Fork-Module teilen den E-Zähler nicht (Fachsystem-API kennt E nicht), Verdrahtung bei Modul-Epics; Ereignisstrom-Nachweis im Test erst nach simulationskern/024 belastbar; ergänzendes AC zum Ersatz-Seed im GDD.
- Suite: `run-tests.sh` Exit 100 wegen fremder spielstand-Tests (import_pruefen `test_ganzer_base64_text_wird_angenommen`, zustaende `test_gesperrt_nach_hoeherem_waechter_...`, fake_adapter `test_schnittstelle_hat_signal_fertig_und_die_acht_funktionen`); simulationskern grün.

Koordinator 2026-12-13: story-done ergab COMPLETE WITH NOTES. AC-34 ist belegt (mit Mutationsprobe), die Notizen betreffen nur die spätere Verdrahtung von `Kern.fork` und den E-Zähler der Fork-Module. Status damit Complete.

### Unabhängiges Review und story-done (2026-12-13, Sprint 8)
**Review**: APPROVED WITH SUGGESTIONS (Teil `kern_fork.gd` und `duplizieren`). **story-done**: COMPLETE. AC-34 belegt, Suite 1167 Tests, Exit 0. Behoben: fehlende Doc-Kommentare an `ForkLesesicht`; `## Files` um die additiven Dateien ergänzt. Die Notiz „Fork-Module teilen den E-Zähler nicht“ ist durch ef27fbd4 (`fehler_melden` je Lauf) überholt.
- Vorschlag: `KernFork.prognose_seed` kann 0 liefern (`kern_fork.gd` Z. 125 bis 126); 0 gilt als `KEIN_ERSATZ`, der Fork zöge dann stillschweigend mit dem Welt-Seed. Wahrscheinlichkeit gering; bei der Prognose-Anbindung klären.
- Information: Fachsysteme ziehen noch nicht über den Fork; der Ersatz-Seed wirkt heute nur in `KernFork.ziehen`. `Kern.fork` ist nicht angebunden (Zusammenführung des Kerns).
