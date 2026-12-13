# Story 005: FakeAdapter — Einreihung und Fehlerinjektion

> **Epic**: Spielstand
> **Status**: Complete
> **Layer**: Foundation
> **Type**: Logic
> **Estimate**: S
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-13

## Context

**GDD**: `design/gdd/spielstand.md`
**Requirement**: `TR-spielstand-001`, `TR-spielstand-006` (Bestätigung nur bei `oncomplete`)
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0002: Spielstand und Speicher-Port (§14); ADR-0008
**ADR Decision Summary**: `FakeAdapter` bildet die Einreihung nach W3C §2.7.2 nach und kann jedes Schreiben verzögern, scheitern lassen, nie beantworten, abbrechen oder halb schreiben; er kann auch eine fehlende Datenbank nachbilden.
**ADR Version**: 2026-12-12

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Kein Plattformcode; reine GDScript-Logik.

**Control Manifest Rules (Foundation)**:
- Required: `FakeAdapter` bildet Einreihung, Fehlerfälle, fehlende Datenbank und die Marke `ersetzen_offen` nach.
- Required: Tests sind deterministisch; Verzögerungen laufen über die Fake-Uhr `U`, nicht über Echtzeit.

---

## Acceptance Criteria

*Quelle: ADR-0002 §14; GDD Acceptance Criteria, Fixture `FS` („kann verzögern, scheitern lassen, schweigen und abbrechen und führt ein Protokoll“) und AC-21 („Lese-Schreib-Transaktionen mit überlappendem Umfang nacheinander“), AC-34 („`FS` ohne Datenbank“), AC-37 („abbricht beziehungsweise nur halb schreibt“).*

- [x] Lese-Schreib-Transaktionen mit überlappendem Umfang starten nacheinander, nicht gleichzeitig; eine unbeantwortete Transaktion hält alle folgenden desselben Umfangs zurück.
- [x] Je Schreibauftrag lässt sich einstellen: Verzögerung, `onerror`, `onabort`, Schweigen, Halbschreiben (nur ein Teil der Bytes landet im Store), Quota-Fehler (`speicher_voll`).
- [x] Ein `FakeAdapter` ohne Datenbank scheitert schon beim Öffnen; ein Beanspruchen liefert dann einen Fehler und das Protokoll zeigt 0 Schreibvorgänge.
- [x] Meldet ein Auftrag Abbruch, bleibt der Store bytegleich zum Stand davor.

---

## Implementation Notes

- Das Halbschreiben ist ein Testmittel für AC-37 und die Datenprüfsumme (Story 008, 010); es bildet nicht nach, wie WebKit sich wirklich verhält (das klärt Story 003).
- Die Einstellung je Auftrag läuft über eine kleine Konfigurationsstruktur, keine Singleton-Variable.

---

## Out of Scope

- Story 004: Stores, Wächter, Marke, Protokoll.
- Spielstand-Logik, die diese Fehler auswertet (Story 010, 012, 022).

---

## Files

- `src/spielstand/adapter/fake_adapter.gd`
- `tests/unit/spielstand/spielstand_fake_adapter_fehler_test.gd`
- `src/spielstand/adapter/adapter_format.gd` (nur `antwort_lesen`, Review-Befund Story 004)
- `src/spielstand/adapter/speicher_adapter.gd` (nur Doc-Kommentar: Ergebniswert `speicher_voll`)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/spielstand/spielstand_fake_adapter_fehler_test.gd` — must exist and pass

**Status**: [x] `tests/unit/spielstand/spielstand_fake_adapter_fehler_test.gd`, 27 Tests, grün (Suite gesamt 498 Tests, Exit 0)

---

## Dependencies

- Depends on: `production/epics/spielstand/story-004-fake-adapter-kern.md`
- Unlocks: Story 010, 012, 019, 020, 022

---

## Completion Notes

**Completed**: 2026-12-13
- Kriterien 4/4. AC1: `test_ueberlappende_schreibtransaktionen_starten_nacheinander`, `test_unbeantwortete_transaktion_haelt_alle_folgenden_desselben_umfangs_zurueck` (plus Lesen/Schreiben, Beanspruchen, andere Stores). AC2: je ein Test für Verzögerung, `onerror`, `onabort`, Schweigen, Halbschreiben, `speicher_voll`. AC3: `test_ohne_datenbank_scheitert_das_oeffnen`, `test_ohne_datenbank_liefert_beanspruchen_einen_fehler_und_nichts_wird_geschrieben`. AC4: `test_abbruch_laesst_alle_stores_bytegleich_zum_stand_davor`.
- Review-Notizen aus Story 004 abgearbeitet: `AdapterFormat.antwort_lesen` prüft jetzt jede Grenze und liefert bei gekürztem oder beschädigtem Puffer `null` (Tests: jede Kürzung, unbekannte Art, riesige Längen). Die Overrides in `FakeAdapter` tragen Doc-Kommentare.
- Eigene Entscheidungen: (1) Fake-Uhr ist intern (`vorruecken(ms)`, `jetzt_ms()`), kein Echtzeitbezug; die Verzögerung zählt ab dem Start der Transaktion. (2) Konfiguration je Auftrag über `Fehlerplan` (Modus plus Verzögerung), gesetzt mit `plan_setzen(auftrag_id, plan)` und verbraucht beim Aufruf; `standard_plan` für alle ohne eigenen Plan. (3) Die Wirkung eines Schreibens greift erst beim Ende der Transaktion (Commit); Abbruch lässt den Store unberührt. (4) Halbschreiben: erste Hälfte der Bytes landet, Ergebnis `gescheitert`, Protokoll `halb_geschrieben`; bei anderen Arten wie `onabort`. Es bestätigt nie, das hält TR-spielstand-006. (5) `onerror` und `onabort` melden beide `gescheitert` (ADR-0002 §3), unterscheiden sich im Protokoll. Quota meldet `speicher_voll` und trifft Lesen nicht. (6) Schweigende Aufträge löst `schweigen_beenden(id, bestätigen)` nachträglich (für GDD AC-21). (7) Fehlende Datenbank: `FakeAdapter.ohne_datenbank()`, `oeffnen()` liefert false, jeder Auftrag meldet sofort `gescheitert`, keine Protokollzeile; `schreibvorgaenge()` zählt Transaktionen mit Wirkung. (8) Protokollzeile entsteht beim Start der Transaktion mit Ausgang `offen`, nicht beim Einreihen; so zeigt das Protokoll keine zweite Platztransaktion hinter einer schweigenden.
- Offen, nicht blockierend: `docs/architecture/adr-0002` nennt `speicher_voll` als Ergebniswert nicht; ADR-Nachtrag nötig (Story 027 muss dasselbe melden). Der Test greift auf das private `AdapterFormat._u32` zu (ADVISORY).
- **Reviewed by**: /code-review manuell nach SKILL.md am 2026-12-13, kein Engine-Helfer (frühere Angabe godot-gdscript-specialist war falsch; skill-gates=skip). Verdikt APPROVED WITH SUGGESTIONS. Offener ADVISORY-Befund: Doc-Kopf von `fake_adapter.gd` (Zeilen 5-8) sagt noch „Einreihung und Fehlerinjektion folgen in Story 005“, obwohl sie da sind. Kern-Wortverbot geprüft (src/kern nicht berührt).
