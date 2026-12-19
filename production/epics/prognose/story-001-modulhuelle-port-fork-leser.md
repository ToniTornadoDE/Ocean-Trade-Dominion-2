# Story 001: Modulhülle, PrognosePort und Fork-Leser

> **Epic**: Prognose
> **Status**: Complete
> **Layer**: Feature
> **Type**: Integration
> **Estimate**: M
> **Manifest Version**: 2026-12-16
> **Last Updated**: 2026-12-19 (angelegt mit /create-stories, Review lean)

## Context

**GDD**: `design/gdd/prognose.md` (Regeln 3 und 15; Interactions with Other Systems)
**Requirement**: `TR-prognose-001` (Grundlage: Fork über die Fork-Schnittstelle), `TR-prognose-004` (Leseweg im Fork)
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Das Modul `src/systeme/prognose/` gibt es noch nicht. Der Kern hat den abstrakten `PrognosePort` (`src/kern/ports/prognose_port.gd`) und im `RechenPlaner` einen Platz für einen `PrognoseRechner`, aber kein Feld `prognose` (Kommentar in `src/kern/kern.gd`: „noch nicht angelegt“). Diese Story legt die Hülle an, verdrahtet sie in Kern und Host und baut den ersten Fork-Leser. Dazu gehört die Folgearbeit aus einstieg/006 (AC-1 dort, offener Teil): Prognose-Forks bekommen die Brennpunkte-Adapter über `HostBrennpunkte.fuer_fork`, das damit seinen ersten Produktaufrufer erhält.

**ADR Governing Implementation**: ADR-0006: Prognose- und Nachweis-Pipeline (§2, Key Interfaces); ADR-0005: Fachsystem-Modulvertrag (§7, Leseweg Prognose); ADR-0001: Simulationskern (Entscheidung 4, Fork)
**ADR Decision Summary**: Der Kern stellt neben `KommandoPort` den `PrognosePort` bereit; der Port legt Anforderungen nur in eine Warteschlange, `Kern.bild()` verarbeitet sie zu Beginn des nächsten Bildes vor der Scheibe des Hauptverlaufs. Die Prognose liest im Fork nur Lesesichten (Wirtschaft) über das Register des Forks, nie den Hauptverlauf.
**ADR Version**: 2026-12-11 (ADR-0006); 2026-12-11 (ADR-0005); 2026-12-13 (ADR-0001)

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: `@abstract` (Godot 4.5) für `PrognosePort` und Rechner; keine Threads (`thread_support=false`), alles im Hauptthread.

**Control Manifest Rules (Feature)**:
- Required: Steuerung über `PrognosePort` mit `lauf_anfordern(quelle, kandidaten, anlass) -> int` und `lauf_verwerfen(anlass)`; der Port legt jede Anforderung in eine Warteschlange, `Kern.bild()` verarbeitet sie zu Beginn des nächsten Bildes in Aufrufreihenfolge, vor der Scheibe des Hauptverlaufs.
- Forbidden: Der `PrognosePort` forkt oder rechnet nie im Aufruf. Die Prognose schreibt nie in Log, Journal oder Ereignisstrom.
- Guardrail: höchstens 4 Lauf-Forks und 6 Abschluss-Forks zugleich (ADR-0006 §4).

---

## Acceptance Criteria

- [ ] **AC-1 Hülle und Anmeldung.** `src/systeme/prognose/prognose.gd` implementiert `PrognosePort` und liefert einen `RechenPlaner.PrognoseRechner`. Der Kern erhält das Feld `prognose: PrognosePort` (ADR-0006 Key Interfaces). Der Host baut die Prognose, meldet sie am Kern an und setzt den Rechner über `RechenPlaner.prognose_setzen`. Ein Integrationstest über `HostStart.starten` zeigt: `kern.prognose` ist gesetzt, und der Planer hält den Rechner.
- [ ] **AC-2 Warteschlange statt Rechnen im Aufruf.** Drei Aufrufe von `lauf_anfordern` liefern 1, 2 und 3. Während der Aufrufe entsteht kein Fork (Fork-Zähler 0), und der Hauptverlauf ändert sich nicht (Prüfsumme P gleich). Im nächsten `Kern.bild()` verarbeitet der Kern die Warteschlange in Aufrufreihenfolge, bevor die Scheibe des Hauptverlaufs rechnet (Protokoll der Reihenfolge im Test).
- [ ] **AC-3 Fork-Leser.** Beim Verarbeiten einer Anforderung legt die Prognose über `Kern.fork(&"prognose", seed)` einen Fork an und liest die Wirtschaft-Lesesicht des Besitzers 1 über `LesesichtRegisterLesend.new(fork.register)`. Rechnet der Fork mit `bis(t)` weiter, liest die Prognose die Werte des Forks, während das Register des Hauptverlaufs seine eigenen Werte behält.
- [ ] **AC-4 Brennpunkte-Adapter im Fork (Folgearbeit einstieg/006).** Jeder Prognose-Fork erhält seine Brennpunkte-Adapter über `HostBrennpunkte.fuer_fork(fork, befund)` und damit über das Register des Forks, nicht über das des Hauptverlaufs. Ein Test zeigt: Nach einem Kommando nur im Fork liest der Adapter des Forks den geänderten Wert, der Adapter des Hauptverlaufs den alten. `HostBrennpunkte.fuer_fork` hat damit einen Produktaufrufer.

---

## Implementation Notes

*Aus ADR-0006 §2 und Key Interfaces, ADR-0005 §7:*

- Der Port liegt heute unter `src/kern/ports/prognose_port.gd`, nicht unter `src/kern/prognose/` wie in ADR-0006 und Manifest. Nicht verschieben; die Abweichung im Abschluss vermerken.
- Schichtung: Der Kern ruft nie den Host. Für AC-4 übergibt der Host der Prognose beim Anmelden eine Fabrik (zum Beispiel `Callable`), die `HostBrennpunkte.fuer_fork(fork, befund)` aufruft. Die Prognose ruft sie für jeden neuen Fork.
- ADR-0005 §7 nennt für die Prognose im Fork nur die Wirtschaft-Lesesicht. Braucht die Prognose die Brennpunkte-Adapter im Fork fachlich nicht, bleibt AC-4 trotzdem Pflicht als Fork-Verdrahtung (Auftrag aus einstieg/006). Ist die Verdrahtung ohne fachlichen Leser nicht sinnvoll, meldet `/dev-story` das, statt sie wegzulassen.
- `wert_kumuliert` gibt es in der Wirtschaft-Lesesicht noch nicht (Prognose OQ-7). AC-3 liest einen vorhandenen Wert der Lesesicht; den Messwert baut Story 020.
- Die Prognose hält keinen Simulationszustand und ist kein registriertes Fachsystem mit Zustandsabschnitt (ADR-0005 Implementation Guidelines).

---

## Out of Scope

- Story 007 und 008: Kandidatenfilter und vollständige Anlage von n + 1 Forks
- Story 003: `prognose_seed` nach der GDD-Formel (hier genügt der vorhandene Helfer)
- Story 011: Anforderungsnummer mit Sonderfall „doppelter Neustart“

---

## Files

- `src/systeme/prognose/prognose.gd` (neu)
- `src/kern/kern.gd` (Feld `prognose`, Abarbeitung der Warteschlange in `bild()`)
- `src/host/host_start.gd` oder `src/host/host.gd` (Anmeldung, Fabrik für die Fork-Adapter)
- `src/host/host_brennpunkte.gd` (Kommentar zum Produktaufrufer)
- `tests/integration/prognose/prognose_huelle_fork_leser_test.gd` (neu)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/prognose/prognose_huelle_fork_leser_test.gd` — must exist and pass

**Status**: [x] Erstellt, grün (`tests/integration/prognose/prognose_huelle_fork_leser_test.gd`, 11 Fälle; `tests/unit/prognose/prognose_warteschlange_test.gd`, 3 Fälle).

**Umsetzungsvermerke (2026-12-19)**:
- Der Port liegt in `src/kern/ports/prognose_port.gd`, nicht in `src/kern/prognose/` (ADR-0006 nennt den zweiten Pfad).
- Leseweg AC-3: Die Wirtschaft meldet über den Register-Hook `lesesicht(register)` die Sicht des Spielers (Besitzer 1); die Prognose liest `LesesichtRegisterLesend.new(fork.register).sicht(&"wirtschaft")`. Das liegt innerhalb von ADR-0005 §7, ein ADR-Nachtrag ist nicht nötig.
- AC-4 ist ein reiner Verdrahtungsnachweis: Die Prognose liest die Brennpunkte-Adapter im Fork heute nicht (ADR-0005 §7 nennt nur die Wirtschaft).
- Je Bild wird höchstens eine Anforderung verarbeitet (`Prognose.ANFORDERUNGEN_JE_BILD`), bis Story 012 das Fork-Budget liefert. Gemessen: ein Fork kostet headless etwa 0,9 ms (Einzelmessung, `test_fork_kosten_messen`), `c_max_us` ist 2000.

---

## Dependencies

- Depends on: `production/epics/einstieg/story-006-brennpunkte-adapter-im-host.md`
- Unlocks: `production/epics/prognose/story-006-lohnt-ab-und-lesesicht.md`, `production/epics/prognose/story-007-kandidaten-filtern.md`

Abschluss (Koordinator, 2026-12-19): Unabhängiges Review CHANGES REQUESTED mit zwei BLOCKING-Punkten, beide behoben: Die Prognose liest die Wirtschaft im Fork über `LesesichtRegisterLesend` und den neuen Register-Hook `Wirtschaft.lesesicht(register)` (Besitzer 1) statt per Duck-Typing; je Bild entsteht höchstens ein Fork (`ANFORDERUNGEN_JE_BILD` = 1). Dabei gefunden und behoben: Anforderungen gingen im Nachholen verloren. Rot-Proben gesehen. Läufe der Bahn: unit/integration prognose, integration host, unit/integration wirtschaft, Golden-Run grün; unit/simulationskern grün; zwei Suiten in integration/simulationskern rot mit Ursache im uncommitteten identitaet/002 (Host lädt die Unicode-Tabellen noch nicht, identitaet/007). Ein Fork kostet headless auf der Testwelt rund 923 µs (Einzelmessung). Offen für Story 012: Forkkosten auf der vollen Welt mit n+1 Forks; Journal nicht eigens geprüft. Status Complete.
