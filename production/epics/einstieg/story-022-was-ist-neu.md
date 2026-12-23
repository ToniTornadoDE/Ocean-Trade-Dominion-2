# Story 022: Was ist neu und Version des Spiels

> **Epic**: Einstieg
> **Status**: In Progress
> **Layer**: Presentation
> **Type**: UI
> **Estimate**: M (1 bis 2 Tage)
> **Manifest Version**: 2026-12-21
> **Last Updated**: 2026-12-23 (angelegt nach Freigabe des Entwurfs durch den Nutzer)

## Context

**GDD**: `design/gdd/einstieg.md` (Regel 14; AC-26 bis AC-29), `design/gdd/entscheidungs-oberflaeche.md` (Regeln 8 und 24; AC-5, AC-8)
**UX**: `design/ux/einstieg.md` (EI-UX-AC-30), `design/ux/kontor.md` (KO-1), `design/ux/interaction-patterns.md` (R1, E6)
**Requirement**: `TR-einstieg-011`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Nach einem Update zeigt das Spiel einmal das Sheet „Was ist neu“ mit der Version. Es kommt beim ersten Eintritt in Ruhe, vor Teil 1 und Teil 2. Aus dem Kontor ist es jederzeit zu öffnen.

**Entscheidungen des Nutzers (2026-12-23)**: Fenster wie die anderen (Petrol), Zeitpunkt nach der Rückkehr, Eintrag im Kontor, Startversion 0.1.0.

**ADR Governing Implementation**: ADR-0009 §8 (Geräte-Speicher), ADR-0012 §1 (Version vor dem Export prüfen), ADR-0007 §2 (nur Lesesichten, kein Kommando)

**Engine**: Godot 4.7.2 | **Risk**: LOW

---

## Acceptance Criteria

- [ ] **AC-1 Auswahl (GDD AC-26).** Ohne gemerkten Wert zeigt das Sheet nur die aktuelle Version, mit älterem Wert alle verpassten, neueste oben, mit gleichem oder neuerem Wert erscheint es nicht. Verglichen wird als Zahl.
- [ ] **AC-2 Neulinge und Meldungen (GDD AC-27).** L2, L3 und L1 mit `teil1_fertig` false merken still. L4 bis L10 und L12 merken nichts und zeigen nichts.
- [ ] **AC-3 Zeitpunkt (GDD AC-28).** Das Sheet öffnet erst nach Lauf, Rückkehr und Folge. Gemerkt wird beim Öffnen. Solange es ansteht oder offen ist, beginnt kein Teil der Führung.
- [ ] **AC-4 Merken scheitert (GDD AC-29).** Das Sheet öffnet nicht von selbst, Teil 2 beginnt trotzdem wie sonst, und aus dem Kontor öffnet es.
- [ ] **AC-5 Geräte-Speicher.** Eine Änderung von Textgröße oder „Bewegung reduzieren“ erhält den gemerkten Wert, auch wenn ein anderer Tab ihn inzwischen erhöht hat.
- [ ] **AC-6 Kontor (EO Regel 8).** „Was ist neu“ steht zwischen „Einstieg wiederholen“ und „Spielstand“, mit „Version …“ als Unterzeile, und öffnet als Ebene 2 mit allen Versionen.
- [ ] **AC-7 Lage (EI-UX-AC-30).** Bei 390 × 844 (Test), 393 × 852, 320 × 568 und 320 × 568 mit 200 % ist „Weiter“ ganz im Bild, kein Text abgeschnitten und der letzte Punkt durch Scrollen erreichbar.
- [ ] **AC-8 Version im Bau (ADR-0012 §1).** Das Prüfskript liefert die Version und bricht nach der Tabelle in ADR-0012 ab oder warnt.

---

## Implementation Notes

- Der Zweig `was-ist-neu` hält den Spielcode, bis der Auslieferungs-Commit genannt ist.
- Ohne gültige `neuigkeiten.json` gibt es weder Sheet noch Eintrag, und das Spiel startet normal.
- Auch die laufende Prüfung von Teil 2 über `Teil2Bedingung` muss warten, nicht nur der Eintritt in Ruhe.

---

## Out of Scope

- „Neue Version bereit“ und der Service Worker (`production/epics/web-plattform/story-011-offline-start-service-worker.md`)
- Aufruf des Prüfskripts in `tools/build/web-build.sh` und Eintrag in `export_presets.cfg` (Working Session 7)

---

## Files

- `assets/data/darstellung/neuigkeiten.json`
- `src/anzeige/oberflaeche/`, `src/host/`
- `tools/build/version_pruefen.py`, `tools/build/version_pruefen_test.py`

---

## Test Evidence

**Story Type**: UI
**Required evidence**:
- `tests/unit/entscheidungs_oberflaeche/neuigkeiten_test.gd` — must exist and pass
- `tests/integration/host/host_neuigkeiten_test.gd` — must exist and pass
- `production/qa/evidence/was-ist-neu-393.png`, `was-ist-neu-320.png`, `was-ist-neu-320-200.png`

**Status**: Belege liegen vor (2026-12-23). Bilder und Tipplauf stammen aus einem Testbau, der diesen Zweig mit `main` (`6fadfc1f`) verbindet. Am 2026-12-23 lokal auf `main` übernommen; die betroffenen Testordner liefen auf dem gemeinsamen Stand.

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Dependencies

- Depends on: `production/epics/einstieg/story-018-teil-2-beginn.md`
- Unlocks: keine
