# Story 002: Eigener Abschnitt `einstieg` und Ladebeginn im Produktionsstart

> **Epic**: Einstieg
> **Status**: Complete
> **Layer**: Presentation
> **Type**: Integration
> **Estimate**: M (etwa 1 Tag)
> **Manifest Version**: 2026-12-16
> **Last Updated**: 2026-12-19 (umgesetzt, In Review)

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

- [x] **AC-1 Quelle.** `EinstiegFortschritt` (unter `src/anzeige/einstieg/`) implementiert `EigenabschnittQuelle` mit Schlüssel `&"einstieg"`, Version 1 und den Werten `teil1_fertig`, `teil2_fertig`. Ein Platz ohne Abschnitt `einstieg` lädt mit false, false; `neue_welt_wert()` liefert die Werte unverändert.
- [x] **AC-2 Prüfsummen (GDD AC-12).** Zwei sonst gleiche Plätze, einmal mit false, false und einmal mit true, true, haben dieselbe Prüfsumme des Simulationszustands und verschiedene Datenprüfsummen. Ein Export mit true, true bringt beim Import true, true.
- [x] **AC-3 Produktionsstart.** Der Host meldet die Quelle in der Reihenfolge aus ADR-0003 §2 vor `Host.laden_beginnen` an und ruft danach `laden_beginnen` genau einmal. Ein Integrationstest über die Hauptszene (FakeAdapter, leerer Speicher) belegt, dass `Spielstand.geladen` genau einmal mit einem Code aus L1 bis L10 kommt und die Quelle ihren Wert erst nach gelungenem Laden erhält.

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

**Status**: [x] Erstellt, grün (Einzelläufe, Gesamtsuite beim Koordinator)

- `tests/unit/einstieg/einstieg_fortschritt_test.gd`: 10 Fälle grün (AC-1, AC-2, Roundtrip über echten Platz, neue Welt).
- `tests/integration/einstieg/einstieg_ladebeginn_test.gd`: 7 Fälle grün (AC-3 mit L2 und mit L1 über die Hauptszene, Referenzen, Pipeline-Lebensdauer).
- Regression einzeln grün: einstieg_produktionsstart (10), host_anmeldungen (16), host_spielstart (6), host_verdrahtung (12), host_messbau_steuerung (10), host_hauptschleife (10), host_klasse_b (16), weltdaten_ladefehler_start (4), host_speicher_sonde (16), host_gruendung (18).

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Dependencies

- Depends on: `production/epics/einstieg/story-001-hauptszene-startet-fachsysteme.md`, `production/epics/spielstand/story-009-eigenabschnitte.md` (Complete)
- Unlocks: Stories 004, 010

---

## Completion Notes

**Dateien**: `src/anzeige/einstieg/einstieg_fortschritt.gd` (neu), `src/host/host_laden.gd` (neu), `src/host/host.gd`, `src/spielstand/speicher_bruecke.gd` (Hook `lader_setzen`), beide Tests oben.

**Entscheidungen**
- Wertbaum kennt kein bool: Abschnitt ist die Tabelle `{teil1_fertig: 0|1, teil2_fertig: 0|1}` (ADR-0002 §7). `migrieren` liefert `null` (Version 1, kein Vorgänger).
- `AC-3` fordert `geladen` aus der Hauptszene, aber `SpeicherBruecke.laden_starten` war leer. Darum neu `HostLaden` (Pipeline, `laden_auswerten`, `lade_ergebnis_bauen`, Quellen nur bei L1 vor dem Signal) und der Hook `SpeicherBruecke.lader_setzen`. `Host._ready` ruft nach `starten` einmal `laden_beginnen` (nur Produktionsstart).
- Das Signal `geladen` liegt am `SpeicherPort` (Brücke), nicht am `Spielstand`; der Test hört an der Brücke.
- Nachweis: `laden_beginnen` braucht keinen Nachweis-Port, kein Halt nötig; `eingaben.nachweis` bleibt `null`.
- Die Hauptszene meldet nur `einstieg` an (`logbuch`, `messung` gehören eigenen Epics).

**Abweichungen**: Pfad `src/anzeige/einstieg/` wie in der Story (nicht `src/einstieg/`). Änderung in `src/spielstand/speicher_bruecke.gd` ist klein, aber nötig für AC-3.

**Offene Punkte**
- `AbschnittMigration.ausfuehren` meldet L4 für einen reservierten Abschnitt ohne angemeldete Quelle (`messung`, `logbuch`), obwohl ADR-0002 §15 „Ohne Quelle“ den Wert behalten will. Heute schreibt niemand solche Plätze; muss vor den Epics logbuch/messung (spielstand) geklärt werden.
- L3 (leer im Tab) entsteht nicht: `lade_ergebnis_bauen` liefert bei leer immer L2 (Tab/App-Erkennung, spielstand/028).
- Fachabschnitt-Migration der Systeme ist die Identität (`HostLaden.ModulAbschnitt`); `RegeldatenPruefer` ist der Standard (immer gültig).
- Gründung der neuen Welt und Schreiben nicht verdrahtet (Story 010/004).

**Nachbesserung nach Review**
- `HostLaden` hält die Pipeline als Member bis `fertig` (Web-Adapter asynchron; ein Callable hält keine Referenz) und gibt sie danach aufgeschoben frei. Die Brücke wird nur schwach gehalten (WeakRef); das Callable der Brücke hält ohnehin keine Referenz, der Lader lebt über `Host.Ergebnis.lader`.
- Neuer Adapter-Injektionspunkt `Host.Eingaben.adapter_fabrik` (Vorgabe: heutiges Verhalten). Damit belegt der Hauptszenen-Test L1: ein echter Platz im FakeAdapter, die Quelle erhält den Wert genau einmal, vor `geladen`.
- Änderung an `src/spielstand/speicher_bruecke.gd`: nur der Hook `lader_setzen` und der Aufruf in `laden_starten`.
- **GDD-Befund**: Einstieg Regel 12 spricht von bool; gespeichert wird Ganzzahl 0/1 (ADR-0002 §7, der Wertbaum kennt kein bool). GDD nicht geändert.
- Testzahlen: Unit 10, Integration 7, alle einzeln grün.

- **Abschluss (Koordinator, 2026-12-19):** Unabhängiges Review ohne BLOCKING; Nachbesserung (Pipeline-Lebensdauer, WeakRef, L1 über die Hauptszene mit `adapter_fabrik`, schärfere Tests, Doc-Kommentare) umgesetzt. Gesamtsuite 3413 Testfälle grün, Exit-Code 0.
