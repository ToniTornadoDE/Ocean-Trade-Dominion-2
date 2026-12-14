# Story 034: Mit dem Kern — Ersetzen nach Import

> **Epic**: Spielstand
> **Status**: Complete
> **Layer**: Foundation
> **Type**: Integration
> **Estimate**: S
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-14

## Context

**GDD**: `design/gdd/spielstand.md`
**Requirement**: `TR-spielstand-013`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0002: Spielstand und Speicher-Port (§13, §18)
**ADR Decision Summary**: Das Ersetzen wartet auf einen offenen Journal-Eintrag und lehnt danach jedes Spielerkommando bis zum Neuladen ab; nach dem Neuladen gleicht die Prüfsumme der des Quellgeräts nach Wiedergabe seines Journals.
**ADR Version**: 2026-12-12

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Benötigt den echten Kern und zwei Kern-Instanzen auf `FS`.

**Control Manifest Rules (Foundation)**:
- Required: Das Ersetzen beginnt erst nach Bestätigung, Scheitern oder Fristablauf eines offenen Journal-Eintrags.
- Required: Journal-Einträge des Blocks behalten die Kommandoart als Namen (Befund K1).

---

## Acceptance Criteria

*From GDD `design/gdd/spielstand.md`, scoped to this story (Rest von AC-31 und AC-33):*

- [x] **AC-31** (Rest; `test_ac31_nach_neuladen_...`, `test_ac31_scheitert_journal_transaktion_...`, `test_ac31_zweite_kern_instanz_meldet_woanders_geoeffnet_...`) Nach dem Neuladen gleicht die Prüfsumme des Simulationszustands der des Quellgeräts nach Wiedergabe seines Journals. Scheitert die Journal-Transaktion, werden alte Einträge nicht wiedergegeben, und eine zweite Kern-Instanz meldet „woanders geöffnet“.
- [x] **AC-33** (`test_ac33_ersetzen_wartet_auf_die_bestaetigung_...`, `..._nach_scheitern_...`, `..._nach_fristablauf_...`) GIVEN ein offener Journal-Eintrag beim Bestätigen des Imports, WHEN ersetzt wird, THEN beginnt das Ersetzen erst nach Bestätigung, Scheitern oder Fristablauf des Eintrags, und danach wird jedes Spielerkommando bis zum Neuladen abgelehnt.

---

## Implementation Notes

- Die Prüfsumme des Quellgeräts entsteht im Test aus einem zweiten Kern auf einem zweiten `FS`; kein Zugriff auf Kern-Interna.

---

## Out of Scope

- Story 019, 020: Ablauf und Scheitern allein auf dem Spielstand.

---

## Files

- `tests/integration/spielstand/spielstand_kern_ersetzen_test.gd`
- `src/spielstand/ersetzen.gd`, `src/spielstand/spielstand.gd` (Warten auf offenen Eintrag, Sperre bis zum Neuladen)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/spielstand/spielstand_kern_ersetzen_test.gd` — must exist and pass

**Status**: [x] Created, 6 Tests grün; Gesamtsuite 1568 Tests, Exit 0

---

## Dependencies

- Depends on: `production/epics/spielstand/story-019-ersetzen-ablauf.md`, `production/epics/spielstand/story-020-ersetzen-scheitert.md`, `production/epics/spielstand/story-030-kern-laden-uebernahme.md`, `production/epics/spielstand/story-018-import-vergleich.md`
- Unlocks: Story 043

## Completion Notes

- Neu: `SpielstandErsetzen` wartet bei offenem Journal-Eintrag (`WARTEN`), beginnt nach Bestätigung/Scheitern oder `frist_abgelaufen()`, sperrt dann über `Spielstand.ersetzen_sperren()` (Platz und Journal, nicht `schreiben_gesperrt()`/Status). Ohne Neuladen am Ende (erster Platz scheitert) fällt die Sperre.
- Entscheidung: Die Sperre lehnt Kommandos über `Journal.anhaengen` = -1 ab; der Test-Port meldet dann sofort `gescheitert`, der Kern sagt `nicht_gesichert`. Der echte Port muss -1 genauso abbilden (offen für Port-Story).
- Entscheidung: „zweite Kern-Instanz meldet woanders geöffnet“ = alte Instanz auf demselben Speicher schreibt nach dem Beanspruchen mit älterer Generation.
- Offen: Die Verdrahtung `JournalFrist.haengt_gemeldet` -> `frist_abgelaufen()` liegt beim Host (kern.gd gesperrt, `_eigene_frist` privat); getestet ist der Aufruf direkt. Das Log fehlt im Platz (Story 046); der Test reicht das Log des Quellgeräts durch.
- Kein AC nach 046 verschoben; `kern.gd` unberührt.
