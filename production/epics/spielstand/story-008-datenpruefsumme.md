# Story 008: Datenprüfsumme über den ganzen Block

> **Epic**: Spielstand
> **Status**: Complete
> **Layer**: Foundation
> **Type**: Logic
> **Estimate**: S
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-13

## Context

**GDD**: `design/gdd/spielstand.md`
**Requirement**: `TR-spielstand-010`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0002: Spielstand und Speicher-Port (§7)
**ADR Decision Summary**: Die Datenprüfsumme läuft über den ganzen Block mit Prüfsummenfeld als Null und vorangestelltem Längenwort; sie nutzt dieselbe Rechnung wie die Kern-Prüfsumme, liefert aber einen eigenen Wert und deckt auch halb geschriebene Plätze.
**ADR Version**: 2026-12-12

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Reine Ganzzahlrechnung in GDScript; Überlauf von int64 ist definiert (Zweierkomplement), das Verhalten ist durch den Referenzwert zu belegen.

**Control Manifest Rules (Foundation)**:
- Required: Nie Fließkomma in der Prüfsumme; Referenzwerte aus einer unabhängigen Implementierung (`pruefsumme_ref.txt`).
- Required: Dieselbe Rechnung wie die Kern-`pruefsumme`, kein zweiter Algorithmus.

---

## Acceptance Criteria

*From GDD `design/gdd/spielstand.md`, scoped to this story:*

- [x] **AC-06** GIVEN die Bytes `01 00 00 00 FF` mit n = 5, WHEN `daten_pruefsumme` rechnet, THEN ist w gleich [5, 0, 1, 255], h1(1) ist 1000008, und das Ergebnis gleicht dem Wert in `pruefsumme_ref.txt`.
- [x] `01 00 00 00` (n = 4) und `01 00 00 00 00` (n = 5) ergeben verschiedene Werte; der leere Block ergibt den Referenzwert für [0, 0].
- [x] Jede Änderung eines einzelnen Bytes von `platz_st.bin` ändert den Wert; ein gefülltes Prüfsummenfeld ändert ihn nicht.
- [x] **AC-05** GIVEN zwei Plätze, die sich nur in `verwaltung` oder `messung` unterscheiden, WHEN beide Prüfsummen rechnen, THEN ist die Prüfsumme des Simulationszustands (Funktion aus Kern-Story 014, kein laufender Kern nötig) gleich und die Datenprüfsumme verschieden.

---

## Implementation Notes

- Die Fixture `pruefsumme_ref.txt` ist unabhängig entstanden (GDD Fixtures); `/dev-story` prüft, ob sie schon existiert, und legt sie sonst mit einer externen Referenzrechnung an, nicht aus der eigenen Implementierung.
- Der Aufrufer liegt in Story 010 (Platzprüfung beim Laden) und Story 016 (Export).

---

## Out of Scope

- Nichts; AC-05 liegt jetzt hier, weil das GDD es unter den Logik-Einheitstests führt.

---

## Files

- `src/spielstand/daten_pruefsumme.gd`
- `tests/fixtures/spielstand/pruefsumme_ref.txt`
- `tests/unit/spielstand/spielstand_daten_pruefsumme_test.gd`
- geändert: `src/spielstand/platz_format.gd` (setzt die Prüfsumme beim Bauen), `tests/fixtures/spielstand/platz_st.bin` (neu erzeugt), `tests/unit/spielstand/spielstand_lwss_kopf_test.gd` (Erwartung Feld 9)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/spielstand/spielstand_daten_pruefsumme_test.gd` — must exist and pass

**Status**: [x] Created, passing (Suite 576 Tests, Exit 0)

---

## Dependencies

- Depends on: `production/epics/spielstand/story-006-lwss-kopf-abschnitte.md` (für `platz_st.bin`); `production/epics/simulationskern/story-014-pruefsumme.md` (Rechnung der Kern-`pruefsumme`)
- Unlocks: Story 010, 016, 018

---

## Completion Notes

**Completed**: 2026-12-13 | **Verdict**: COMPLETE WITH NOTES

- Umsetzung: `DatenPruefsumme` (`ueber_bytes`, `fuer_platz`, `woerter`) rechnet über `Pruefsumme.ueber_woerter`, kein zweiter Algorithmus. `PlatzFormat.bauen` setzt die Summe zuletzt ein; `platz_st.bin` ist neu erzeugt (nur Byte 76..83 ändern sich), Wert 329017219403967113.
- Referenz: `pruefsumme_ref.txt` neu, aus einem unabhängigen Python-Skript (Big-Int). Ein Python-Leser bestätigt die Summe im Kopf der neuen Golden-Datei.
- Eigene Entscheidungen: (1) `ueber_bytes` zählt roh, `fuer_platz` nullt das Feld bei Versatz 76; der Exportblock `LWEX` bekommt seine Variante in Story 016. (2) Blöcke unter 92 Byte rechnet `fuer_platz` unverändert. (3) `platz_format.gd` wurde knapp berührt (eine Zeile), Story 007 muss darauf aufbauen.
- V3 („sortiert“ gegen Systemordnung) betrifft nur `Pruefsumme.ueber_abschnitte`, nicht diese Story: die Datenprüfsumme rechnet über rohe Bytes.
- Reviewed by: /code-review manuell nach SKILL.md am 2026-12-13, kein Engine-Helfer (skill-gates=skip); APPROVED WITH SUGGESTIONS. Offen (ADVISORY): `fuer_platz` kopiert den ganzen Block (`duplicate`), nur zum Nullen des Felds; bei großen Plätzen vermeidbar, aber nicht heiß. Hinweis: `platz_format.gd` und `platz_st.bin` laufen jetzt in spielstand/007 weiter.
