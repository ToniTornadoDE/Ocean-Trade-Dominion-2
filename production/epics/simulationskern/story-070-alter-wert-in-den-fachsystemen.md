# Story 070: Die Fachsysteme setzen `Wirkung.alter_wert`, und kein Eingriff bucht Erlös

> **Epic**: Simulationskern
> **Status**: Ready
> **Layer**: Foundation
> **Type**: Integration
> **Estimate**: M (etwa 1 Tag)
> **Manifest Version**: 2026-12-19 (ADR-0015 vom 2026-12-20 ist jünger als dieses Manifest; das Control Manifest ist noch nicht erneuert, die Regeln unten stammen deshalb direkt aus ADR-0015)
> **Last Updated**: 2026-12-20 (angelegt nach ADR-0015, Migration Plan Schritt 2)

## Context

**GDD**: `design/gdd/nachweis.md` (Regel 6; UI Requirements, Tabelle der Sätze „Was“; AC-31, AC-73), `design/gdd/investitionen-und-netzstile.md` (Regel 9: `linie_aufloesen` erstattet nichts)
**Requirement**: `TR-nachweis-001` (Eintrag mit „alt/neu“ und `erl_ti`)
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Nach ADR-0015 Lücke 1 (Option 1a) trägt das besitzende Fachsystem den Wert seines Ziels unmittelbar vor der Wirkung in `Wirkung.alter_wert` ein. Der Nachweis liest `erl_ti` nach der Wirkung aus dem Register; das ist nur richtig, solange kein Eingriff in seiner eigenen Wirkung Erlös bucht. Diese Story setzt `alter_wert` in den vier besitzenden Systemen und sichert die Invariante mit einem Testbau-Test je Eingriffsart.

**Warum im Epic Simulationskern (Begründung der Zuordnung):** Die Story ist eine gemeinsame Story über vier Systeme (Liniennetz, Schiffe, Engpass, Investitionen), wie ADR-0015 sie neben „einer Story je besitzendem System“ zulässt. Das Feld `alter_wert` gehört zum Vertrag `kommando_anwenden` aus ADR-0005 §4, den der Kern führt (`src/kern/wirkung.gd`, angelegt in Story 069). Die Invariante „kein Eingriff bucht Erlös“ ist eine Vertragsregel des Kerns über alle Eingriffsarten und braucht einen Testbau mit echter Wirtschaft; die Testbau-Unterstützung liegt im Kern (`src/kern/kern.gd`, `src/kern/kern_einstellungen.gd`). Im Epic Liniennetz läge nur ein Teil der Änderungen (`takt_setzen`, `linie_aufloesen`); Schiffe, Engpass und Investitionen wären dort Fremdarbeit. Die Änderungen in `src/systeme/` bleiben je System klein (ein Feld setzen vor der Änderung).

**ADR Governing Implementation**: ADR-0015: Schnittstellen des Nachweises (Lücke 1 = 1a, Implementation Guidelines); ADR-0005: Fachsystem-Modulvertrag (§4 `kommando_anwenden`, `Wirkung`)
**ADR Decision Summary**: Das besitzende System setzt `Wirkung.alter_wert` vor der Änderung seines Zustands und liest dafür nichts außerhalb des eigenen Zustands. Kein Eingriff bucht in seiner eigenen Wirkung Erlös; ein Testbau-Test prüft das je Eingriffsart. Schlägt der Test für eine Eingriffsart fehl, gilt für `erl_ti` Option 1c als Rückfall; der alte Wert bleibt bei 1a.
**ADR Version**: 2026-12-20 (ADR-0015); 2026-12-20 (Nachtrag in ADR-0005)

**Engine**: Godot 4.7.2 | **Risk**: LOW
**Engine Notes**: Keine Engine-API nach dem Stichtag. `src/systeme` nutzt kein `float`.

**Control Manifest Rules (Foundation / Core, aus ADR-0015 bis zur Erneuerung des Manifests)**:
- Required: Ein besitzendes Fachsystem setzt `Wirkung.alter_wert` vor der Änderung seines Zustands.
- Forbidden: Das System liest für `alter_wert` nichts außerhalb des eigenen Zustands. Kein Eingriff bucht in seiner eigenen Wirkung Erlös.

---

## Acceptance Criteria

- [ ] **AC-1 `takt_setzen`.** GIVEN Linie A mit Takt 24 h, WHEN `takt_setzen(A, 12 h)` angewendet wird, THEN trägt die zurückgegebene Wirkung `alter_wert` = 86 400 (Takt in s vor der Wirkung), und der Takt danach ist 43 200.
- [ ] **AC-2 `schiffszahl_setzen`.** GIVEN Linie A mit 3 Schiffen, WHEN `schiffszahl_setzen(A, 5)` angewendet wird, THEN trägt die Wirkung `alter_wert` = 3.
- [ ] **AC-3 `grundsatz_setzen`.** GIVEN ein Grundsatz mit dem Code vor der Wirkung c₀, WHEN `grundsatz_setzen` einen anderen Code setzt, THEN trägt die Wirkung `alter_wert` = c₀.
- [ ] **AC-4 Käufe und `linie_aufloesen`.** Für `linie_aufloesen` und die Kaufkommandos der Investitionen trägt die Wirkung `alter_wert` = 0, weil die Sätze in `design/gdd/nachweis.md` (UI Requirements) für diese Arten keinen Platzhalter `{alt}` führen. Ein Test hält das je Art fest.
- [ ] **AC-5 Nur eigener Zustand, vor der Änderung.** In jedem der vier Systeme wird `alter_wert` gesetzt, bevor der eigene Zustand geändert wird, und nur aus dem eigenen Zustand gelesen. Ein Test je Art prüft, dass `alter_wert` auch dann den Wert vor der Wirkung trägt, wenn dieselbe Sekunde vorher ein Ereignis desselben Ziels verarbeitet hat.
- [ ] **AC-6 Invariante `erl_ti` (Testbau).** GIVEN ein Testbau mit echter Wirtschaft, WHEN je Eingriffsart (`takt_setzen`, `schiffszahl_setzen`, `grundsatz_setzen`, `linie_aufloesen`, jede Kaufart) ein Kommando angewendet wird, THEN ist `wert_kumuliert(erloes)` der Wirtschaft-Lesesicht vor und nach `kommando_anwenden` gleich. Schlägt der Test für eine Art fehl, wird die Story nicht geschlossen, sondern an technical-director eskaliert (Rückfall Option 1c für `erl_ti` nach ADR-0015).

---

## Implementation Notes

- Bedeutung von `alter_wert` je Art laut Doc-Kommentar in `src/kern/wirkung.gd` (Story 069): Takt in s, Schiffszahl, Grundsatz-Code; Käufe und `linie_aufloesen` nach den Sätzen der UI Requirements, sonst 0.
- Die Prüfung gilt in Live und Wiedergabe gleich, weil beide über den Haken in `EreignisLauf._kommando_ausfuehren` laufen; ein Test über einen echten Kern genügt für beide Wege, wenn er ein Laden mit Wiedergabe enthält.
- Nach dem heutigen Code bucht `Wirtschaft.kommando_anwenden` nur Kredit und Tilgung, und `Wirtschaft.kauf_buchen` bucht Käufe als Zeile `KAUF`, nicht als Erlös (ADR-0015 Lücke 1). AC-6 hält das fest.

---

## Out of Scope

- Story 069: Feld `alter_wert` und Port-Signatur.
- Nachweis 007: Übernahme von `alter_wert` und `erl_ti` in den Eintrag.

---

## Files

- `src/systeme/liniennetz/` (`TaktSetzenWirkung`, `LinieAufloesenWirkung`, `liniennetz.gd`)
- `src/systeme/schiffe/schiffe_system.gd`
- `src/systeme/engpass/engpass.gd`
- `src/systeme/investitionen/investitionen.gd`
- `tests/integration/simulationskern/wirkung_alter_wert_test.gd` (neu)
- `tests/integration/simulationskern/eingriff_bucht_keinen_erloes_test.gd` (neu, Testbau mit echter Wirtschaft)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/simulationskern/wirkung_alter_wert_test.gd` und `tests/integration/simulationskern/eingriff_bucht_keinen_erloes_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/simulationskern/story-069-port-erweiterung-nachweis.md`
- Unlocks: `production/epics/nachweis/story-007-alter-wert-und-erl-ti.md`
