# Story 070: Die Fachsysteme setzen `Wirkung.alter_wert`, und kein Eingriff bucht Erlös

> **Epic**: Simulationskern
> **Status**: Complete
> **Layer**: Foundation
> **Type**: Integration
> **Estimate**: M (etwa 1 Tag)
> **Manifest Version**: 2026-12-19 (ADR-0015 vom 2026-12-20 ist jünger als dieses Manifest; das Control Manifest ist noch nicht erneuert, die Regeln unten stammen deshalb direkt aus ADR-0015)
> **Last Updated**: 2026-12-20 (umgesetzt, In Review)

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
- [ ] **AC-4 Käufe und `linie_aufloesen`.** *(Stand 2026-12-20: `linie_aufloesen` belegt. Kaufkommandos gibt es noch nicht; der Beleg je Kaufart folgt mit den Stories investitionen/005, 007, 008, 009 und 011. Bis dahin hält nur ein Platzhaltertest fest, dass Investitionen keine Kaufart registriert.)* Für `linie_aufloesen` und die Kaufkommandos der Investitionen trägt die Wirkung `alter_wert` = 0, weil die Sätze in `design/gdd/nachweis.md` (UI Requirements) für diese Arten keinen Platzhalter `{alt}` führen. Ein Test hält das je Art fest.
- [ ] **AC-5 Nur eigener Zustand, vor der Änderung.** In jedem der vier Systeme wird `alter_wert` gesetzt, bevor der eigene Zustand geändert wird, und nur aus dem eigenen Zustand gelesen. Ein Test je Art prüft, dass `alter_wert` auch dann den Wert vor der Wirkung trägt, wenn dieselbe Sekunde vorher ein Ereignis desselben Ziels verarbeitet hat.
- [ ] **AC-6 Invariante `erl_ti` (Testbau).** *(Stand 2026-12-20: belegt für `takt_setzen`, `schiffszahl_setzen`, `grundsatz_setzen`, `linie_aufloesen` über den echten Kern; Kaufarten zunächst nur über `Wirtschaft.kauf_buchen`, der Beleg über Kommandos folgt mit den Kaufstories oben.)* GIVEN ein Testbau mit echter Wirtschaft, WHEN je Eingriffsart (`takt_setzen`, `schiffszahl_setzen`, `grundsatz_setzen`, `linie_aufloesen`, jede Kaufart) ein Kommando angewendet wird, THEN ist `wert_kumuliert(erloes)` der Wirtschaft-Lesesicht vor und nach `kommando_anwenden` gleich. Schlägt der Test für eine Art fehl, wird die Story nicht geschlossen, sondern an technical-director eskaliert (Rückfall Option 1c für `erl_ti` nach ADR-0015).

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

**Status**: [~] Teilweise: Tests grün, Kaufarten (AC-4, AC-6) erst mit den Kaufkommandos belegbar (2026-12-20)

---

## Dependencies

- Depends on: `production/epics/simulationskern/story-069-port-erweiterung-nachweis.md`
- Unlocks: `production/epics/nachweis/story-007-alter-wert-und-erl-ti.md`

---

## Completion Notes

- Umgesetzt in `liniennetz.gd` (Takt in s, 0 bei Auflösen oder abgelehnter Wirkung), `schiffe_system.gd` (zugeteilte Schiffe), `engpass.gd` (Code = Index der Wahl in der Wahlliste ihres Fachs, Standard 0; eigene Festlegung, ADR nennt den Code nicht), `investitionen.gd` (nur Doc; die Hülle hat noch keine Kaufkommandos, `alter_wert` bleibt 0).
- Tests: `wirkung_alter_wert_test.gd` (AC-1 bis AC-5) und `eingriff_bucht_keinen_erloes_test.gd` (AC-6, echter Kern mit echter Wirtschaft, je Eingriffsart `takt_setzen`, `schiffszahl_setzen`, `grundsatz_setzen`, `linie_aufloesen`; dazu `kauf_buchen`). Invariante hält für alle vier Arten.
- Offen: Kaufkommandos der Investitionen existieren nicht; AC-4/AC-6 für Kaufarten sind nur über `kauf_buchen` belegt. Wird in der Story der Kaufkommandos nachzuziehen.
- Review (CHANGES REQUESTED) eingearbeitet: AC-6-Test war vakuös, weil der Kern ein Kommando erst nach Verlassen der Annahmesekunde anwendet; jetzt Vergleich mit einem bitgleichen Kontrollkern nach 1 s und Prüfung, dass der Eingriff gewirkt hat.
- Grundsatz-Code = Index der Wahl in der Wahlliste ihres Fachs (`EngpassZustand.*_WAHLEN`; Doc dort: nur anhängen, nie umsortieren; Test nagelt die Reihenfolge fest). Für Nachweis 007: Das Fach steht nicht im Code, es kommt aus dem Kommando.
- Folgearbeit: Kaufstories investitionen/005, 007, 008, 009, 011 müssen `alter_wert` = 0 und die Erlös-Invariante je Kaufart über Kommandos belegen; der Platzhaltertest `test_ac4_platzhalter_...` bricht dann bewusst.
- Abschluss (Koordinator, 2026-12-20): Unabhängiges Review CHANGES REQUESTED (Kaufarten ehrlich als Teilbeleg über kauf_buchen, Platzhaltertest Investitionen, AC-5 für Engpass, stabile Grundsatz-Codes, feste Erwartungswerte); behoben, dazu ein leerer AC-6-Vergleich (Eingriff wirkte nicht) durch Zwillingskern ersetzt. Volle Suite (suite-9): 4306 Fälle, 0 Fehler, Exit 0. Folgearbeit: Beleg über Kaufkommandos mit investitionen/005, 007, 008, 009, 011.
