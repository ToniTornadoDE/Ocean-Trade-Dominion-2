# Story 004: Verteilung L1 bis L10 nach Tab oder App

> **Epic**: Einstieg
> **Status**: Complete
> **Layer**: Presentation
> **Type**: Logic
> **Estimate**: M (etwa 1 Tag)
> **Manifest Version**: 2026-12-16
> **Last Updated**: 2026-12-19 (umgesetzt, Bahn K; angelegt 2026-12-16 durch producer, S21-A1, `/create-stories einstieg`)

## Context

**GDD**: `design/gdd/einstieg.md` (Regel 2, Tabelle L1 bis L10; States and Transitions; AC-2)
**Requirement**: `TR-einstieg-002`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Nach dem Ladeergebnis zeigt der Einstieg genau einen Bildschirm. Die Liste ist abschließend. Die echten Bildschirme (Karte, Gründungsblatt, Meldung, Uhr-Rückfrage, Anleitung) entstehen in anderen Epics oder späteren Stories; diese Story verteilt auf Platzhalter mit festen Kennungen.

**ADR Governing Implementation**: ADR-0002 Key Interfaces (`signal geladen(ergebnis: LadeErgebnis)`, `code` L1 bis L10); ADR-0007 §1 und §2
**ADR Decision Summary**: Der Spielstand meldet genau ein `LadeErgebnis` mit `code` `&"L1"` bis `&"L10"`. Die Darstellung hält den gewählten Bildschirm als Darstellungszustand und liest Meldungen des Spielstands über dessen Lesesicht, nie Kern-Interna oder den Adapter.
**ADR Version**: 2026-12-16 (ADR-0002, Last Verified); 2026-12-11 (ADR-0007)

**Engine**: Godot 4.7.2 | **Risk**: LOW
**Engine Notes**: Reine Zuordnung in GDScript; headless prüfbar.

---

## Acceptance Criteria

- [x] **AC-1 Tabelle (GDD AC-2).** Meldet ein Fake-Spielstand nacheinander L1 bis L10, jedes einmal im Tab und einmal in der App, wählt der Einstieg je Fall genau den Bildschirm und Zustand der Zeile aus Regel 2 (L2 App: Gründungsblatt mit Import-Link; L3 Tab: Anleitung; L1: Karte, Zustand Bereit; L4 bis L9: Meldung; L10: Sheet „Speichern nicht möglich“, danach Gründungsblatt).
- [x] **AC-2 Knöpfe der Meldung.** „Neue Welt“ steht genau bei L4, L5 und L6; L6 bietet Rohexport statt Export; L7 hat kein „Neue Welt“; L9 hat kein „Ja“.
- [x] **AC-3 Genau einmal.** Je Start wechselt der Einstieg genau einmal vom Ladebildschirm auf einen Bildschirm. Ein Code außerhalb von L1 bis L10 ist ein Programmfehler (Assertion im Testbau), kein Bildschirm.

---

## Implementation Notes

- Tab oder App liest der Einstieg aus dem Ladeergebnis bzw. der Lesesicht des Spielstands (`SpeicherUmgebung.ist_app` ist Spielstand-intern); der Einstieg ruft `JavaScriptBridge` nie selbst (Manifest Presentation, Forbidden).
- Die Erkennung iOS gegen andere (Text der Anleitung) gehört zu Story 008 und ist gesperrt.
- Zuordnung als Daten (Tabelle), nicht als verschachtelte Bedingungen.

---

## Out of Scope

- Echte Bildschirme: Karte, Gründungsblatt (Reederei-Identität), Meldung und Uhr-Rückfrage (Spielstand, Simulationskern UI), Anleitung (Story 008)
- L10 bis zur Gründung im Arbeitsspeicher (Story 005)

---

## Files

- `src/anzeige/einstieg/verteilung.gd` (neu, Tabelle und Zuordnung ohne Node), `src/anzeige/einstieg/einstieg.gd` (Ablaufsteuerung, neu, ohne Node)
- `tests/unit/einstieg/einstieg_verteilung_test.gd` (neu)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/einstieg/einstieg_verteilung_test.gd` — must exist and pass

**Status**: [x] Created, passing (13 Testfälle)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Dependencies

- Depends on: `production/epics/einstieg/story-002-eigenabschnitt-und-ladebeginn.md`, `production/epics/einstieg/story-003-ladebildschirm.md`
- Unlocks: Stories 005, 007, 008

---

## Completion Notes

- AC-1: `test_ac1_bildschirm_und_zustand_je_zeile_in_tab_und_app`, `test_ac1_import_link_und_folgebildschirm`, `test_ac1_einstieg_wechselt_je_code_und_modus_einmal` (L1 bis L10 je Tab und App über den echten Signalweg `SpeicherPort.geladen` -> `Ladebildschirm.beendet` -> `Einstieg`).
- AC-2: `test_ac2_knoepfe_der_meldung`. AC-3: `test_ac3_*` (genau ein Wechsel, kein Wechsel ohne Ergebnis, Code außerhalb L1 bis L10 und leerer Code sind Programmfehler).
- Nachbesserung nach Review: `Verteilung.ist_gueltig(code, ist_app)` prüft die Kombination (GDD Regel 2 und 3: L2 nur App, L3 nur Tab, Anleitung nur Tab). L2 im Tab und L3 in der App sind Programmfehler wie ein unbekannter Code (`waehlen` gibt `null`, `Einstieg` meldet `push_error` und `assert`). Tests: `test_ac1_l2_nur_app_und_l3_nur_tab`, `test_ac3_widerspruch_code_und_modus_ist_programmfehler`; die übrigen Tests prüfen je Code nur die gültigen Modi. `LadeErgebnis` trägt kein Tab-oder-App-Feld; `ist_app` kommt vom Aufrufer und steht in `Wahl.ist_app`.
- L10 trägt `folge_zustand` `&"ohne_speicher"` (GDD: „Gründung, danach Ohne Speicher“): `test_ac1_l10_folgezustand_ohne_speicher`.
- `Einstieg.ladebildschirm_verdrahten` nimmt ein Signal (`Ladebildschirm.beendet`), nicht den Control-Typ.
- Programmfehler = `push_error` plus `assert` im Testbau; `Einstieg.assert_bei_fehler = false` schaltet die Assertion nur für den Test des Fehlerwegs ab. Ein Test, der den Assert-Pfad selbst (angeschaltet) auslöst, fehlt bewusst: Er würde den Testlauf anhalten.
- Offen (Host-Verdrahtung, nicht gebaut): `ist_app` muss der Host vor dem Ladeergebnis in `Einstieg.ist_app` setzen (Quelle: Lesesicht des Spielstands, `SpeicherUmgebung.ist_app` ist intern), und `Einstieg.ladebildschirm_verdrahten(bild.beendet)` muss beim Aufbau der Hauptszene aufgerufen werden. Die echten Bildschirme hängen sich an `bildschirm_gewaehlt`. Als offener Punkt für eine Folgestory (006 oder 008).
- Noch ohne Wirkung: Texte, „Neue Welt“-Wege und Teil-1-Prüfung (L1) folgen mit den Stories 005 bis 010.

Abschluss (Koordinator, 2026-12-19): Unabhängiges Review CHANGES REQUESTED; BLOCKING Tab/App (L2 nur App, L3 nur Tab) und vier ADVISORY behoben, der Orphan-Befund war falsch (Lauf: 0 Orphans). Nachlauf 13 Testfälle grün. Host-Verdrahtung offen für eine Folgestory. Status Complete.
