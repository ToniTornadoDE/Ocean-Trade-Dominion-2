# Story 003: prognose_seed nach der GDD-Formel

> **Epic**: Prognose
> **Status**: Complete
> **Layer**: Feature
> **Type**: Logic
> **Estimate**: S
> **Manifest Version**: 2026-12-16
> **Last Updated**: 2026-12-19 (angelegt mit /create-stories, Review lean)

## Context

**GDD**: `design/gdd/prognose.md` (Regel 4; Formel `prognose_seed`; AC-8, AC-9)
**Requirement**: `TR-prognose-002`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Der Kern hat heute `KernFork.prognose_seed(welt_seed, prognose_nr)` als einstufigen Aufruf `zufall_wert(welt_seed, 0, ART_PROGNOSE_SEED, prognose_nr)`. Die GDD verlangt zwei Stufen mit Startsekunde und Log-Länge: `s1 = zufall_wert(welt_seed, start_s >> 32, ART_PROGNOSE_SEED, start_s & 0xFFFFFFFF)`, dann `prognose_seed = zufall_wert(s1, 0, ART_PROGNOSE_SEED, log_laenge)`. Ohne Anpassung ist GDD AC-9 (Zweig `start_s >> 32`) nicht erfüllbar.

**ADR Governing Implementation**: ADR-0005: Fachsystem-Modulvertrag (§5, reine Zufallsfunktion); ADR-0001: Simulationskern (Entscheidung 4, Ersatz-Seed); ADR-0006 (Kontrollverläufe mit Welt-Seed, Prognose-Forks mit Ersatz-Seed)
**ADR Decision Summary**: Ein Fork kann einen Ersatz-Seed erhalten, der in allen Ziehungen des Forks den Welt-Seed ersetzt. Die Ableitung ist eine reine Funktion unter der reservierten Ereignisart `ART_PROGNOSE_SEED` = 65535 und ändert weder Zufallsindex noch Fehlerzähler.
**ADR Version**: 2026-12-11 (ADR-0005); 2026-12-13 (ADR-0001); 2026-12-11 (ADR-0006)

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Ganzzahl-Pflicht (int64); Schiebe- und Maskenoperationen ohne Fließkomma.

**Control Manifest Rules (Feature)**:
- Required: Prognose-Forks ziehen mit dem Ersatz-Seed, Kontrollverläufe mit dem Welt-Seed (ADR-0006 Implementation Guidelines).
- Forbidden: Kein System meldet `ART_PROGNOSE_SEED` für eigene Ziehungen an (Kern Regel 25).

---

## Acceptance Criteria

- [ ] **AC-1 Formel (GDD-Formel `prognose_seed`).** Die Ableitung folgt der zweistufigen GDD-Formel mit `welt_seed`, `start_s` und `log_laenge`. `KernFork.prognose_seed` bekommt diese Signatur, oder die Prognose führt die Formel selbst und der alte Helfer entfällt; vorhandene Aufrufer und Tests werden angepasst. Zufallsindex und Fehlerzähler ändern sich beim Rechnen nicht.
- [ ] **AC-2 Beziehungen (GDD AC-8).** Mit welt_seed 123456789, start_s 1794096000 und log_laenge 42 sind zwei Rechnungen bitgleich, ungleich `welt_seed` und liegen in 0 bis 2^32−1. Die Prüfsumme P des Kerns ist danach unverändert. Den absoluten Wert prüft der Test erst, wenn der Testvektor vorliegt (Prognose OQ-1); bis dahin steht im Test kein erfundener Wert.
- [ ] **AC-3 Empfindlichkeit (GDD AC-9).** Ändert man nur log_laenge 42 gegen 43 oder nur start_s 5 gegen 2^32 + 5, ergibt jedes Paar zwei verschiedene Seeds.

---

## Implementation Notes

- `zufall_wert` wird zweimal als reine Funktion aufgerufen, weil `index` nur 32 Bit fasst; keine neue Hash-Konstante (GDD Formel).
- Der Seed gehört zum Stand bei der Verarbeitung der Warteschlange (ADR-0006 §2, „Zeitpunkt“): Startsekunde und Log-Länge dieses Stands.

---

## Out of Scope

- Story 008: alle Forks eines Laufs erhalten denselben Seed (GDD AC-10)
- Story 019: Determinismus zweier Läufe (GDD AC-11, AC-12)

---

## Files

- `src/kern/kern_fork.gd` (`prognose_seed`)
- `src/systeme/prognose/formeln/prognose_seed.gd` (neu, falls die Formel im Modul liegt)
- `tests/unit/prognose/prognose_seed_test.gd` (neu)
- vorhandene Aufrufer von `KernFork.prognose_seed`: `tests/integration/simulationskern/simulationskern_fork_test.gd`, `tests/integration/ereignisse/ereignisse_nachweis_prognose_test.gd` (angepasst)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/prognose/prognose_seed_test.gd` — must exist and pass

**Status**: [x] Erstellt, grün (`tests/unit/prognose/prognose_seed_test.gd`, 7 Fälle). Gewählt ist die erste Option aus AC-1: `KernFork.prognose_seed(welt_seed, start_s, log_laenge)`; `Kern.log_laenge()` liefert den nächsten Log-Index. Ein absoluter Wert fehlt bis zum Testvektor (Prognose OQ-1).

---

## Dependencies

- Depends on: None
- Wartet auf (ohne Story, nicht blockierend): Testvektor für `prognose_seed` (Prognose OQ-1, Nutzer und Simulationskern)
- Unlocks: `production/epics/prognose/story-008-forks-anlegen.md`

Abschluss (Koordinator, 2026-12-19): Unabhängiges Review APPROVE ohne BLOCKING. Nachgezogen durch den Koordinator: `Kern.log_laenge()` liefert jetzt `_log.groesse()` wie die GDD („Länge des Kommando-Logs beim Start“) und baut keine Maschine mehr; die leere Zeile `_seed()` im Test ist entfernt; der AC-1-Test sagt, dass er bis zum Testvektor (OQ-1) nur die Zusammensetzung prüft. Nachlauf: `prognose_seed_test` 7, `tests/integration/prognose` 11, `simulationskern_fork_test` 9, `ereignisse_nachweis_prognose_test` 2, alle grün. Offen: absoluter Testvektor (OQ-1); `log_laenge` bei 2^32 Einträgen praktisch unerreichbar. Status Complete.
