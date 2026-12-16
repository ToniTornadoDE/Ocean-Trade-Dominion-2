# Story 002: Eigener Abschnitt `einstieg` und Ladebeginn im Produktionsstart

> **Epic**: Einstieg
> **Status**: Ready
> **Layer**: Presentation
> **Type**: Integration
> **Estimate**: M (etwa 1 Tag)
> **Manifest Version**: 2026-12-16
> **Last Updated**: 2026-12-16 (angelegt durch producer, S21-A1, `/create-stories einstieg`)

## Context

**GDD**: `design/gdd/einstieg.md` (Regel 12 Fortschritt; Edge Case „`teil1_fertig` false“; AC-12)
**Requirement**: `TR-einstieg-006`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Der Abschnitt `einstieg` (Version 1, `teil1_fertig`, `teil2_fertig`) gehört weder dem Kern noch einem Fachsystem. Der Spielstand zieht ihn über die Schnittstelle `EigenabschnittQuelle` (`src/spielstand/eigenabschnitt_quelle.gd`, spielstand/009 Complete). Im Produktionsstart fehlen die Quelle des Einstiegs, ihre Anmeldung und der Ladebeginn.

**ADR Governing Implementation**: ADR-0002 §15 (`EigenabschnittQuelle`, Sichern durch Ziehen, Laden, neue Welt); ADR-0003 §2 (Anmeldung vor `laden_starten`); ADR-0005 §7 (Schreibweg in die eigenen Abschnitte)
**ADR Decision Summary**: Der Eigentümer setzt seine Werte sofort im eigenen Speicher; der Spielstand ruft beim Bau eines Platzes `wert_lesen()` jeder angemeldeten Quelle. Fehlt `einstieg` beim Laden, gilt false, false. Der erste Platz einer neuen Welt zieht `neue_welt_wert()`, beim Einstieg unverändert. Der Host meldet die Quelle mit `eigenabschnitt_anmelden` an, bevor der Kern das Laden startet. Der Abschnitt läuft nie über `SpeicherPort` oder Kern und zählt nicht zur Prüfsumme des Simulationszustands.
**ADR Version**: 2026-12-16 (ADR-0002, Last Verified); 2026-12-14 (ADR-0003); 2026-12-11 (ADR-0005)

**Engine**: Godot 4.7.2 | **Risk**: LOW
**Engine Notes**: Reines GDScript über `RefCounted`; keine Engine-API nach dem Cutoff.

---

## Acceptance Criteria

- [ ] **AC-1 Quelle.** `EinstiegFortschritt` (unter `src/anzeige/einstieg/`) implementiert `EigenabschnittQuelle` mit Schlüssel `&"einstieg"`, Version 1 und den Werten `teil1_fertig`, `teil2_fertig`. Ein Platz ohne Abschnitt `einstieg` lädt mit false, false; `neue_welt_wert()` liefert die Werte unverändert.
- [ ] **AC-2 Prüfsummen (GDD AC-12).** Zwei sonst gleiche Plätze, einmal mit false, false und einmal mit true, true, haben dieselbe Prüfsumme des Simulationszustands und verschiedene Datenprüfsummen. Ein Export mit true, true bringt beim Import true, true.
- [ ] **AC-3 Produktionsstart.** Der Host meldet die Quelle in der Reihenfolge aus ADR-0003 §2 vor `Host.laden_beginnen` an und ruft danach `laden_beginnen` genau einmal. Ein Integrationstest über die Hauptszene (FakeAdapter, leerer Speicher) belegt, dass `Spielstand.geladen` genau einmal mit einem Code aus L1 bis L10 kommt und die Quelle ihren Wert erst nach gelungenem Laden erhält.

---

## Implementation Notes

- Den Nachweis meldet der Host nach ADR-0003 §2 ebenfalls vor dem Laden an. Ein Produktions-`NachweisPort` existiert nicht (Epic Nachweis ohne Stories). Die Story legt keinen Ersatz-Port als Entscheidung fest. Braucht `laden_beginnen` den Port, hält sie an und meldet an technical-director.
- Zeitraffer und Test-Messung melden ihre Quellen in eigenen Epics an; hier nur `einstieg`.

---

## Out of Scope

- OQ-8 im GDD (alter Stand ohne Abschnitt mit gespielter Zeit als true, true): offen bei game-designer; bis dahin gilt false, false.
- „Einstieg wiederholen“ (GDD AC-13)

---

## Files

- `src/anzeige/einstieg/einstieg_fortschritt.gd` (neu)
- `src/host/host.gd` (Anmeldung der Quelle, Aufruf `laden_beginnen`)
- `tests/unit/einstieg/einstieg_fortschritt_test.gd` (neu)
- `tests/integration/einstieg/einstieg_ladebeginn_test.gd` (neu)

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/einstieg/einstieg_ladebeginn_test.gd` — must exist and pass
- Unit: `tests/unit/einstieg/einstieg_fortschritt_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Dependencies

- Depends on: `production/epics/einstieg/story-001-hauptszene-startet-fachsysteme.md`, `production/epics/spielstand/story-009-eigenabschnitte.md` (Complete)
- Unlocks: Stories 004, 010
