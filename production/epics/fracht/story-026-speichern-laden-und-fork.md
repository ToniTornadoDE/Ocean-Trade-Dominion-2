# Story 026: Speichern, Laden und Fork

> **Epic**: Fracht und Nachfrage
> **Status**: In Progress
> **Layer**: Core
> **Type**: Integration
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-14

## Context

**GDD**: `design/gdd/fracht-und-nachfrage.md` (Regel 13; AC-45, AC-48)
**Requirement**: `TR-fracht-005`, `TR-fracht-012`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Die Story belegt, dass ein gespeicherter und in einer frischen Instanz geladener Verlauf mit wartenden und fahrenden Ladungen und aktivem Faktor denselben Verlauf liefert wie ein Lauf ohne Speichern, und dass ein Fork der Prognose den Hauptverlauf nicht verändert, den Zustand `fracht` aber vollständig mitführt.

**ADR Governing Implementation**: ADR-0002: Spielstand und Speicher-Port (§8 Abschnitte, §9 Ladefolge); ADR-0001: Simulationskern (Entscheidung 3 und 4 Fork)
**ADR Decision Summary**: Der Spielstand legt jeden Abschnitt bytegleich und versioniert ab; der Fork ist eine tiefe Kopie aller Abschnitte mit eigenem Lesesicht-Register.
**ADR Version**: ADR-0002 2026-12-12 · ADR-0001 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Headless läuft der Fake-Speicher; IndexedDB im Browser ist nicht Gegenstand dieser Story (ADR-0002 Klausel „WebKit-Rollback-Test“).

**Control Manifest Rules (this layer)**:
- Required: `kopieren()` führt `fracht` vollständig mit; Wegplan wird im Fork neu abgeleitet oder geteilt
- Forbidden: gemeinsame veränderliche Referenzen zwischen Original und Fork
- Guardrail: `kopieren()` hält die Größenordnung des Spike-Forks (442 KB, 0,56 ms)

---

## Acceptance Criteria

*Aus `design/gdd/fracht-und-nachfrage.md`:*

- [x] **AC-45** [auf Fracht-Ebene belegt: `test_ac45_*`, frische Instanz mit Abschnitt und Schlangenkopie; über den echten Kern erst mit AC-B2] GIVEN den Verlauf aus AC-42 bis T + 43 200 mit wartenden und fahrenden Ladungen und aktivem Faktor an Hamburg, WHEN gespeichert, in einer frischen Instanz geladen und bis T + 216 000 weitergerechnet wird, THEN sind Ladungsliste und P gleich einem Lauf ohne Speichern.
- [x] **AC-48** [auf Fracht-Ebene belegt: `test_ac48_*`, `kopieren()` mit Schlangenkopie; Fork-Test im echten Kern erst mit AC-B2] GIVEN den Verlauf aus AC-42 bei T + 43 200 und P0 im Hauptverlauf, WHEN ein Fork 24 Stunden vorausrechnet und verworfen wird, THEN ist P im Hauptverlauf weiter P0, keine Ladung des Hauptverlaufs hat sich geändert, und der Stand `fracht` im Fork am Ende gleicht dem des Hauptverlaufs 24 Stunden später, wenn dort keine Kommandos kamen.

---
- [ ] **AC-B1** (Review Sprint 14, aus fracht/012) `Fracht.kopieren` teilt `_zufall` (Callable auf ein RefCounted, das die Kopie nicht am Leben hält) mit dem Original. Belegt: ein Fork zieht aus einer eigenen, gleich geseedeten Quelle (Index-Folge gleich dem Hauptverlauf), liefert auch nach Freigabe der Quelle des Hauptverlaufs gleiche Ergebnisse oder meldet den Fehler, und `zufall.call` mit nicht-ganzzahligem Ergebnis (`int(null)` = 0) wird erkannt.
- [ ] **AC-B2** (aus fracht/013 AC-B4, Koordinator 2026-12-14) `fracht_entsteht` im echten Kern: `zufall_setzen` an `Kern.zufall_zustand().ziehen(...)` und `zufall_rein_setzen` an `Zufall.zufall_wert` gebunden (je Fork neu), `regionen_setzen` aus den Weltdaten, `geplante_ereignisse()` beim Start und Laden eingereiht. Belegt über einen Kernstart mit `welt_gruenden`, in dem an einem Hafen eine Ladung entsteht, das Folgeereignis eingereiht ist und `nachfrage_wandel` an zwei Folgetagen wirkt.
- [x] **AC-B4** [UMGESETZT 2026-12-14: `Fracht.nach_laden`, Fehlerart `fracht_entsteht_doppelt`; vier Tests `test_b4_*` in `fracht_speichern_laden_test.gd`, Mutationsprobe rot] (aus simulationskern/055 AC-B1, Entscheidung TD 2026-12-14) Nach dem Laden stellt Fracht `_entsteht_s` aus den eingereihten `fracht_entsteht` der Lesesicht am `Ladekontext` wieder her (in `nach_laden`), und die Invariante „genau ein `fracht_entsteht` je Hafen“ hält. Test mit geladenem Stand: `naechstes_entsteht_s(h)` gleich dem Lauf ohne Speichern für jeden Hafen; je Hafen genau ein eingereihtes `fracht_entsteht`; eine verletzte Invariante (zwei Ereignisse an einem Hafen im Stand) wird gemeldet.
- [ ] **AC-B3** (Kostenteil von fracht/013 AC-56) Im Messbau meldet ein 30-Tage-Lauf je Ereignisart Anzahl, Summe und Maximum der Kosten ohne Überschreitung von `c_max_us`; Ergebnis in `production/qa/evidence/fracht-ereignisbudget.md`.

## Implementation Notes

- **Entscheidung TD 2026-12-14 (Sprint 16 V1, aus simulationskern/055 AC-B1): Die Fracht-Seite liegt hier als AC-B4.** Der Kern liefert in 055 eine reine Leseabfrage auf die eingereihten Ereignisse am `Ladekontext` (nur beim Laden, Warteschlange nach einer Umrechnung bei Regeldatenwechsel). Fracht liest daraus in `nach_laden` ihre `fracht_entsteht` und füllt `_entsteht_s`; sie speichert `_entsteht_s` nicht im Abschnitt `fracht`, weil die Warteschlange die einzige Quelle bleibt. Fork: nichts zu tun, `kopieren` dupliziert `_entsteht_s`. AC-B4 startet erst, wenn die Kern-Seite von 055 AC-B1 liegt.
  - Klarstellung zu AC-B2 („`geplante_ereignisse()` beim Start und Laden eingereiht“): Eingereiht wird nur bei Start und Gründung. Beim Laden kommt die Warteschlange schon aus dem Abschnitt `kern`; ein erneutes Einreihen verdoppelte `fracht_entsteht` und `nachfrage_wandel` und bräche die Invariante aus AC-B4. Heute ruft nichts in `src/` `geplante_ereignisse()` auf.
- Die Größe von `kopieren()` wird im Test gemessen und im Bericht festgehalten; ein Grenzwert ist erst nach der Messung zu setzen (Guardrail aus ADR-0005 ist eine Größenordnung, kein Grenzwert).

---

## Out of Scope

- Story 003: Abschnittsformat und Verhalten bei fehlendem Abschnitt
- Story 017: Neubau des Wegplans

---

## Files

- `src/systeme/fracht/fracht.gd` (AC-B4, `nach_laden`)
- `tests/integration/fracht/fracht_speichern_laden_test.gd`
- `tests/integration/fracht/fracht_fork_test.gd` (nicht angelegt; AC-48 liegt vorerst in `fracht_speichern_laden_test.gd`)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/fracht/fracht_speichern_laden_test.gd` OR playtest doc

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/fracht/story-003-abschnitt-schreiben-lesen.md`, `production/epics/fracht/story-017-wegplan-nach-laden-und-fork.md`, `production/epics/fracht/story-025-determinismus-und-nachholen.md`; `production/epics/simulationskern/story-026-fork-tiefe-kopie.md` (Fork)
- Unlocks: None
- Vermerk 2026-12-13 (technical-director): Die Abhängigkeit auf das ganze Epic `simulationskern` ist auf die Stories eingeengt, die diese Story fachlich braucht. Grund: Fork liefert Kern-Story 026. Die Epic-Kante hielt die Story bis zum Abschluss aller Kern-Stories bis 043 gesperrt.

---

## Completion Notes (Zwischenstand 2026-12-14, Status bleibt In Progress)

- Umgesetzt: AC-B4 (`Fracht.nach_laden` leert `_entsteht_s` und stellt es aus `Ladekontext.eingereihte_ereignisse` wieder her; bei zwei Ereignissen an einem Hafen meldet Fracht `fracht_entsteht_doppelt` mit dem Hafen als Schlüssel und behält das frühere; `geplante_ereignisse()` wird beim Laden nicht eingereiht). Dazu AC-45 und AC-48 auf Fracht-Ebene (ohne Kern).
- Offen: AC-B1 (Zufall im Fork), AC-B2 (Kernanbindung: `zufall_setzen`/`regionen_setzen`/Einreihen bei Gründung braucht Host oder Kern, nicht in `src/systeme/fracht/`), AC-B3 (Messbau). AC-45 und AC-48 über den echten Kern hängen an AC-B2.
- Eigene Entscheidung: Fehlerart `fracht_entsteht_doppelt` (kein Eintrag in einer Liste der Fehlerarten gefunden).

### Review Sprint 16
- `Fracht.abschnitt_schreiben` und `_gruppen_lesen` in je acht Hilfsmethoden je Gruppe zerlegt; Verhalten und Bytes unverändert (Fracht-Integrationstests grün).
- `Register` und `Verlauf` der Integrationstests liegen nun in `tests/support/fracht/fracht_register.gd` und `fracht_verlauf.gd` (`FrachtRegister`, `FrachtVerlauf`); Phasenkonstanten dort.
