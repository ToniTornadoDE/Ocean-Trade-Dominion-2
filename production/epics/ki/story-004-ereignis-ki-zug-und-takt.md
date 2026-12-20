# Story 004: Ereignis `ki_zug`: erster Zug, Takt, Phase 60 und Reihenfolge mehrerer KI

> **Epic**: KI-Reederei
> **Status**: Ready
> **Layer**: Feature
> **Type**: Logic
> **Estimate**: M (4 bis 8 h)
> **Manifest Version**: 2026-12-20
> **Last Updated**: 2026-12-20

## Context

**GDD**: `design/gdd/ki-reederei.md` (Regel 3; Formel „Zeitpunkt des Zugs“ Z.103–119; Edge Case „Regeldaten wechseln“; AC-1 Z.455, AC-2 Z.456, AC-3 Z.457, AC-38 Z.522)
**Requirement**: `TR-ki-002`, `TR-ki-001` (Stufe 1, Besitzer 2 bis 4)
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Die Modulhülle aus story-001 meldet noch kein Ereignis an. Diese Story meldet `ki_zug` (Art-ID 30, Phase 60) an, trägt die Phase in die MVP-Regeldaten ein und plant den ersten Zug auf der nächsten vollen Stunde nach der Kontoanlage. Jeder Zug plant genau einen Nachfolger `ki_takt_s` später. Der Zug selbst gibt hier noch kein Kommando (Ruhe); die Prüfleiter folgt ab story-006.

**ADR Governing Implementation**: ADR-0005: Fachsystem-Modulvertrag (§5 Ereignisse, §6 Besitzer und `quelle`); ADR-0001 (Rechenrangfolge Sekunde, Phase, Quelle)
**ADR Decision Summary**: `ki_zug` hat die Ereignisart-ID 30 und die Phase 60; die Quelle ist die `quelle` des KI-Kontos (Besitzer 2: 25 165 823). Die Warteschlange ordnet nach Sekunde, Phase, Quelle.
**ADR Version**: ADR-0005 2026-12-11; ADR-0001 2026-12-13

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Typisierte Überschreibungen von `ereignisarten()`/`ereignis_ausfuehren` mit explizitem `return` in allen Pfaden (4.7); `@abstract` der Basis `Fachsystem` (4.5) nicht neu deklarieren.

**Control Manifest Rules (Core Layer)**:
- Required: Ereignisart-ID 30 `ki_zug` (Phase 60), fest mit Accepted — Z.360; Phase 255 nur für Kommandos — Z.361.
- Required: `quelle = besitzer · 2^23 + laufnummer`; Konto auf der reservierten letzten Laufnummer — Z.362.
- Forbidden: nie Godot-Signale, `call_deferred` oder Ereignisbus in Fachsystemen.

---

## Acceptance Criteria

*Aus `design/gdd/ki-reederei.md`, auf diese Story zugeschnitten:*

- [ ] **AC-1** (Z.455) GIVEN `KI0`, WHEN das KI-Konto bei +0, +3599 bzw. +3600 angelegt wird, THEN liegt der erste `ki_zug` bei +3600, +3600 bzw. +7200, mit Phase 60 und Quelle `q(K2)` = 25 165 823. Bei `t_anlage` 1 794 097 234 liegt er bei 1 794 099 600, der nächste bei 1 794 103 200. Ein erster Zug in der Anlagesekunde kommt nie vor.
- [ ] **AC-2** (Z.456) GIVEN `KI-Welt` mit Anlage bei +0, WHEN der Kern bis +86 400 rechnet, THEN gibt es genau 24 `ki_zug` (+3600 … +86 400); jeder plant genau einen Nachfolger 3600 s später. In +21 600 läuft `stichtag` (Phase 50) vor `ki_zug` (Phase 60), dieser vor jedem Spielerkommando (Phase 255).
- [ ] **AC-3** (Z.457) GIVEN `KI-Welt`, WHEN bei +5000 Regeldaten mit `ki_takt_s` 7200 geladen werden, THEN bleibt der Zug +7200 bestehen; die nächsten liegen bei +14 400, +21 600 und +28 800.
- [ ] **AC-38** (Z.522) GIVEN die Besitzer 2, 3 und 4 mit `q(K2)` < `q(K3)` < `q(K4)` und `ki_heimathaefen` [2 → 5, 3 → 7, 4 → 9], WHEN die Sekunde +3600 läuft, THEN laufen drei `ki_zug` in der Reihenfolge 2, 3, 4; jeder gibt höchstens ein Kommando; die Log-Indizes steigen in derselben Reihenfolge; je Besitzer höchstens ein Kaufkommando. (Der Kommando-Teil wird mit der Leiter aus story-006 nachgeprüft.)

---

## Implementation Notes

- `ki_erster_zug = (ab_div(t_anlage, 3600) + 1) · 3600`; `ki_naechster_zug = t_zug + ki_takt_s` mit dem beim Zug gültigen `ki_takt_s`.
- Phaseneintrag `ki_zug: 60` in der MVP-Regeldaten-Datei; ohne ihn meldet der Start `ereignisphase_fehlt` (story-001, Context).
- Ein Ereignis je KI-Besitzer mit dessen Konto-`quelle`; mehrere KI ordnet die Warteschlange über die Quelle.
- Nach dieser Story kann `ereignisse/story-014` AC-17 mit echter KI erneut laufen, sobald die Leiter Kommandos gibt (siehe story-014 dieses Epics).

---

## Out of Scope

- Prüfleiter und Kommandos (story-006 ff.); Verhalten ohne KI-Konto (AC-43, story-017).

---

## Files

- `src/systeme/ki/ki_reederei.gd` (ändern: `ereignisarten()`, Planung, Ereignis ausführen)
- `src/systeme/ki/ki_takt.gd` (neu; Formel erster/nächster Zug)
- MVP-Regeldaten-Datei (Phaseneintrag)
- `tests/unit/ki/ki_takt_test.gd` (neu), `tests/unit/ki/ki_zug_reihenfolge_test.gd` (neu)
- `tests/unit/ki/ki_modulhuelle_test.gd` (AC-1 aus story-001 „`ereignisarten()` leer“ anpassen)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/ki/ki_takt_test.gd`, `tests/unit/ki/ki_zug_reihenfolge_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/ki/story-003-regeldaten-ki-ladepruefung-und-heimathafen.md`, `production/epics/simulationskern/story-011-testsysteme-und-ki-stub.md`, `production/epics/wirtschaft/story-014-stichtag-betrieb-saldo-zinsen-tilgung.md`
- Unlocks: `production/epics/ki/story-005-lesezugriffe-und-lagebild.md`, `production/epics/ki/story-006-pruefleiter-s7-region-und-reserve.md`
