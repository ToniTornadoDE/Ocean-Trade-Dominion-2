# Story 012: Platzschreiben — Bestätigung, eine Transaktion, „nicht gesichert“

> **Epic**: Spielstand
> **Status**: Complete
> **Layer**: Foundation
> **Type**: Integration
> **Estimate**: S
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-13

## Context

**GDD**: `design/gdd/spielstand.md`
**Requirement**: `TR-spielstand-005`, `TR-spielstand-006`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0002: Spielstand und Speicher-Port (§3, §6); ADR-0003 (Frist nur sichtbare Zeit)
**ADR Decision Summary**: Ein Schreiben gilt erst bei `oncomplete` als bestätigt; höchstens eine Platztransaktion ist offen, auch nach Ablauf von `platz_frist_ms`. Nach Fristablauf gilt „nicht gesichert“, die Transaktion bleibt offen, eine zweite beginnt nicht.
**ADR Version**: 2026-12-12

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Asynchron über das Signal `fertig` des Adapters; Auftrags-IDs sind Zähler unter 2^31.

**Control Manifest Rules (Foundation)**:
- Required: Ein Schreiben gilt erst bei `oncomplete` als bestätigt.
- Required: Höchstens eine Platztransaktion ist offen; ein Platz wird nur am Ereignisrand und nur ohne offenen Journal-Eintrag geschrieben.
- Forbidden: Nie ein Schreiben vor `oncomplete` als bestätigt behandeln.

---

## Acceptance Criteria

*From GDD `design/gdd/spielstand.md`, scoped to this story:*

- [x] **AC-16** GIVEN `FS` meldet `oncomplete`, `onerror` beziehungsweise `onabort`, WHEN ein Platz geschrieben wird, THEN lautet der Status bestätigt, gescheitert beziehungsweise gescheitert; vor `oncomplete` wechselt er nie auf gesichert, und das Protokoll zeigt eine Transaktion je Platz; außer dem Beanspruchen umfasst jede Transaktion genau einen Store.
- [x] **AC-19** GIVEN ein offener Journal-Eintrag beziehungsweise ein laufendes Platzschreiben innerhalb der Frist, WHEN `platz_faellig` sonst wahr wäre, THEN beginnt kein Schreiben; am ersten Ereignisrand nach dem Ende des Hindernisses beginnt es, und das Protokoll zeigt nie zwei gleichzeitig offene Platztransaktionen.

---

## Implementation Notes

- Das Schreiben eines Platzes nutzt die Formeln aus Story 011 und den Kodierer aus Story 006 und 007; scheitert das Kodieren, gilt das Platzschreiben als gescheitert und „nicht gesichert“ ist gesetzt (Story 007).
- Ergebniswert `speicher_voll` des Adapters wird hier durchgereicht; die Anzeige folgt in Story 038.
- Die Prüfung, ob zwei Plätze bestätigt sind, bevor Journal-Einträge entfallen (Regel 9), liegt in Story 013.

---

## Out of Scope

- Story 013: Journal anhängen und kürzen.
- Story 021: Gründung (zwei Plätze nacheinander).
- Story 032: Verstecken-Versuch und Nachholen mit dem Kern.

---

## Files

- `src/spielstand/spielstand.gd` (`sichtbare_zeit_setzen`, `platz_schreiber_bauen`, `platz_schreiber`)
- `src/spielstand/platz_schreiber.gd`
- `tests/integration/spielstand/spielstand_platzschreiben_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/spielstand/spielstand_platzschreiben_test.gd` — must exist and pass

**Status**: [x] `tests/integration/spielstand/spielstand_platzschreiben_test.gd`, 9 Tests, grün

---

## Dependencies

- Depends on: `production/epics/spielstand/story-005-fake-adapter-fehlerinjektion.md`, `production/epics/spielstand/story-007-wertbaum-einbindung.md`, `production/epics/spielstand/story-011-sicherungsformeln.md`; `production/epics/simulationskern/story-005-ports-uhr-scheibe-speicher.md` (`SpeicherPort`, `PlatzKopf`)
- Unlocks: Story 013, 020, 022, 032

---

## Completion Notes

**Completed**: 2026-12-13
- `PlatzSchreiber` (neu): baut mit `PlatzFormat.bauen`, wählt Platz und Nummer nach `SicherungRegeln`, schreibt eine Transaktion auf den Store `plaetze`. `nicht_gesichert()` = gescheitert oder `platz_frist_abgelaufen`; `schreiben` liefert -1 bei offener Transaktion (auch nach Fristablauf) oder `eintrag_offen`.
- `Spielstand.sichtbare_zeit_setzen(ms)` (ADR-0003 §6, V7): merkt den Stand, gibt ihn an den Schreiber weiter; der Beginn eines Schreibens merkt sich den zuletzt gemeldeten Stand.
- Offen: `eintrag_offen` setzt erst Story 013 (hier nur Feld). `PlatzKopf` bleibt vorläufig (4 Felder). `lade_pipeline.gd` unverändert.
- Verbleibende Platzfarbe nach Fehlschlag: nächster Versuch trifft denselben Platz, weil die Nummern nur bei `ok` fortgeschrieben werden.
- Suite: 701 Tests, 1 Fehler fremd (`spielstand_bruecke_smoke_test`, `idb_bruecke.js` von story-026 in Arbeit).

**Review 2026-12-13 (unabhängig)**: Code-Review APPROVED WITH SUGGESTIONS, story-done COMPLETE. Keine Änderung nötig. Hinweise (ADVISORY): (1) `Spielstand.platz_schreiber_bauen` trennt den `fertig`-Anschluss des ersetzten Schreibers nicht und beginnt dessen Auftrags-IDs wieder bei 1; bei einem Ersatz auf demselben Adapter hören zwei Schreiber zu. Story 013/020 klärt die Lebensdauer. (2) Beim Kodierfehler meldet `geschrieben` schon innerhalb von `schreiben`, bevor die ID zurückkehrt. (3) Der Test-Pfad in `## Files` stimmt (tests/integration/spielstand/).
