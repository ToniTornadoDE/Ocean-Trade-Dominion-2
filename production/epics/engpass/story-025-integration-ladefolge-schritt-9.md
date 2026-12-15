# Story 025: Integration: Kai-Zuweisung als Schritt 9 der Ladefolge

> **Epic**: Engpass und Grundsätze
> **Status**: Complete
> **Layer**: Core
> **Type**: Integration
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-15

## Context

**GDD**: `design/gdd/engpass-und-grundsaetze.md` (Edge Case „neue Regeldaten ändern `start_kais`“; Formulas, Absatz Regeldaten außerhalb des Bereichs)
**Requirement**: `TR-engpass-009`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Die Story prüft die Einbindung in die Ladefolge: Die Zuweisung (Story 023) läuft als Schritt 9 nach der Übernahme des Spielstands und dem Neubau des Fracht-Wegplans (Schritt 8), vor der Invarianten-Prüfung (Schritt 10) und bevor die Journal-Einträge wirken. Regeldaten außerhalb des Bereichs lassen das Spiel nicht starten, beide Plätze bleiben unberührt, einen Rückfall gibt es nicht. Zu den GDD-ACs gibt es dafür kein eigenes Kriterium; die ACs stammen aus dem Edge Case und ADR-0002 §9.

**ADR Governing Implementation**: ADR-0002: Spielstand und Speicher-Port (§9); ADR-0004 (§5)
**ADR Decision Summary**: Ladefolge in fester Reihenfolge; ungültige Regeldaten Klasse A beenden den Start ohne Schreiben, einen Rückfall auf alte Regeldaten gibt es nicht.
**ADR Version**: 2026-12-12

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Keine nach dem Wissensstand neuen APIs betroffen.

**Control Manifest Rules (this layer)**:
- Required: Reihenfolge der Schritte 7 bis 11; ein scheiternder Abschnitt lässt das ganze Laden scheitern
- Forbidden: Zuweisung vor dem Wegplan oder nach der Invarianten-Prüfung
- Guardrail: Ableitung nach dem Laden zählt zur Ladezeit

---

## Acceptance Criteria

*Aus dem Edge Case der GDD und ADR-0002 §9 (kein GDD-AC):*

- [x] GIVEN einen Spielstand mit Wartenden an Hafen 2 und neue Regeldaten mit höherem `start_kais`, WHEN geladen wird, THEN protokolliert das Aufrufprotokoll Schritt 8 (Wegplan) vor Schritt 9 (Zuweisung mit `kai_zugewiesen`) vor Schritt 10 (Invarianten) vor dem Wirken der Journal-Einträge.
- [x] GIVEN ein zugewiesenes Schiff, WHEN `kai_zugewiesen` im Schritt 9 läuft, THEN lädt es über das echte Fracht den Wegplan des Besitzers.
- [x] GIVEN Regeldaten mit `umstieg_grenze_teu` 599 bei `kapazitaet_max` 300, WHEN das Spiel startet, THEN startet es nicht, und beide Plätze bleiben unberührt.
- [x] **AC-B1** (Koordinator 2026-12-14 nach Empfehlung, aus engpass/006) Beim Lesen des Abschnitts `engpass` mit Welt gilt eine gespeicherte Kai-Abweichung, die gleich `start_kais` des Hafens ist, als ungültig (oder wird verworfen, wie das GDD es festlegt); belegt mit einem Stand, dessen Abweichung `start_kais` entspricht.
- [x] **AC-B2** (Review Sprint 14, aus engpass/006) `Engpass.abschnitt_lesen` nimmt Nicht-Kanonisches an, das `abschnitt_schreiben` nie erzeugt: einen Besitzer mit reiner Standardwahl, dieselbe (`quelle`, Schiff)-Folge in anderer Schiff-Ordnung, doppelte Schiffe in einer Warteschlange. Belegt: Lesen lehnt diese Formen ab (oder das GDD erlaubt sie, dann Test auf Bytegleichheit nach Schreiben), plus je ein Fehlerfall für `kais` unter 1, `belegt` unter 0, `stau_seit` unter -1, Besitzer 0 und 256 und `hafen` ab 2^32.
---

## Implementation Notes

- Der Test nutzt das Kern-Laden aus `production/epics/spielstand/story-030-kern-laden-uebernahme.md`, die Regeldatenänderung aus `production/epics/simulationskern/story-041-regeldaten-aenderung-beim-laden.md` und den Neubau des Wegplans aus `production/epics/fracht/story-017-wegplan-nach-laden-und-fork.md`; die Schiffe liefert Epic `schiffe`.
- Der Start-Abbruch bei ungültigen Regeldaten gehört im Kern zu Weltdaten und Simulationskern; dieser Test belegt nur, dass Engpass-Werte ihn auslösen (Story 001).

---

## Out of Scope

- Story 023: Zuweisungslogik
- Story 022: Invariante

---

## Files

- `tests/integration/engpass/engpass_ladefolge_schritt9_test.gd`
- `tests/unit/engpass/engpass_abschnitt_lesen_grenzen_test.gd`
- `src/systeme/engpass/engpass.gd` (nur `abschnitt_lesen`, `_paar_lesen`, Freigabe des Koordinators)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/engpass/engpass_ladefolge_schritt9_test.gd` OR playtest doc

**Status**: [x] AC 1 bis 3 und AC-B1, AC-B2 belegt

---

## Dependencies

- Depends on: `production/epics/engpass/story-023-zuweisung-bei-gestiegenem-start-kais.md`, `production/epics/engpass/story-022-invariante-belegt.md`, `production/epics/spielstand/story-030-kern-laden-uebernahme.md`, `production/epics/simulationskern/story-041-regeldaten-aenderung-beim-laden.md`, `production/epics/fracht/story-017-wegplan-nach-laden-und-fork.md`, `production/epics/schiffe/story-017-kai-zugewiesen-loeschen-und-laden.md`
- Unlocks: `production/epics/engpass/story-033-integration-speichern-laden-nachholen.md`

---

## Completion Notes (2026-12-15)

- Datei: `tests/integration/engpass/engpass_ladefolge_schritt9_test.gd` (3 Tests, grün; mit falscher Erwartung einmal rot gesehen, wieder entfernt).
- AC 1: `test_ac1_reihenfolge_8_9_10_journal` (echter Kern; Protokoll 8 Wegplan, 9 start, 9 kai_zugewiesen, 10 Invarianten; Journal-Kommando steht bei Schritt 10 noch nicht in der Schlange, danach schon).
- AC 2: `test_ac2_zugewiesenes_schiff_laedt_ueber_echtes_fracht_mit_wegplan` (keine Neurechnung des Wegplans in Schritt 9).
- AC 3: `test_ac3_regeldaten_ausserhalb_des_bereichs_starten_nicht_plaetze_unberuehrt` (Prüfung und Lader lehnen ab; Plätze A und B bytegleich). Der Kern-Start selbst wird nicht gefahren.
- AC-B1, AC-B2: `tests/unit/engpass/engpass_abschnitt_lesen_grenzen_test.gd` (12 Tests). Zuerst rot (7): `abschnitt_lesen` nahm `kais` gleich `start_kais`, Besitzer mit Standardwahlen, absteigendes Schiff bei gleicher `quelle` und doppelte Schiffe an. Fix nach Entscheid des Koordinators (GDD Regel 1 und 17) in `engpass.gd` (`abschnitt_lesen`, `_paar_lesen`); Tests unverändert, nun grün. Die Prüfung auf `start_kais` greift nur mit Weltdaten.
- Läufe: `tests/unit/engpass` und `tests/integration/engpass` 222 Tests grün; Gesamtsuite 2979 Tests, 1 fremder Rotfall (`simulationskern_architektur_scan_systeme_test`: `schiffe/schiffe_ladung.gd:Linie`, andere Bahn).

## Completion Notes
**Completed**: 2026-12-15
**Criteria**: 5/5 passing
**Deviations**: Code-Fix in `engpass.gd` (Freigabe des Koordinators), sonst keine.
**Test Evidence**: `tests/integration/engpass/engpass_ladefolge_schritt9_test.gd`, `tests/unit/engpass/engpass_abschnitt_lesen_grenzen_test.gd`
**Reviewed by**: self, no independent review (Phasen aus code-review/story-done selbst ausgeführt; kein Engine-Helfer)

## Calls beyond the design
- Prüfung `kais == start_kais` nur bei vorhandenen Weltdaten und bekanntem Hafen · kept 2026-12-15
