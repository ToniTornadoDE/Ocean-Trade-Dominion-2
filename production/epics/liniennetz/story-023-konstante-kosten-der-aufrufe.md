# Story 023: Konstante Kosten von Reservierung und `abfahrt_erfolgt`

> **Epic**: Liniennetz und Takt
> **Status**: Complete
> **Layer**: Core
> **Type**: Logic
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-14

## Context

**GDD**: `design/gdd/liniennetz-und-takt.md` (Acceptance Criteria „Leistung“; AC-65)
**Requirement**: `TR-liniennetz-011`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Für `abfahrt_reservieren` gibt es kein belegtes µs-Budget je Aufruf; der Kern nennt nur den vorläufigen Mittelwert 38 µs je Ereignis über alle Fachsysteme. Diese Story belegt deshalb die abgeleitete Eigenschaft: Der Aufruf berührt unabhängig von Linienzahl und Zahl bisheriger Reservierungen konstant viele Felder. Das Zählen geschieht im Test über einen Zugriffszähler, nicht über eine Zeitmessung.

**ADR Governing Implementation**: ADR-0008: Test- und Messinfrastruktur (Sonden und Test-Seams); Budgetrahmen in ADR-0005 §12
**ADR Decision Summary**: Tests laufen headless mit gdUnit4 und Test-Seams; ein Budget je System gibt es nicht, jede Story misst ihren Anteil über ihre Kriterien. Bei fehlendem belegtem Budget wird kein µs-Wert erfunden.
**ADR Version**: 2026-12-07

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Der Zugriffszähler ist ein Test-Seam am Zustandscontainer; er ist im Produktionsbau ein leerer Rumpf ohne Kosten.

**Control Manifest Rules (this layer)**:
- Required: Fachsysteme je Ereignis teilen sich Rest 30,6 µs über alle Systeme; keine Aufteilung je System
- Forbidden: Erfundene µs-Grenzen im Test
- Guardrail: Der Test bricht, wenn die Zahl berührter Felder mit der Linienzahl wächst

---

## Acceptance Criteria

*Aus `design/gdd/liniennetz-und-takt.md`, auf diese Story zugeschnitten:*

- [x] **AC-65** GIVEN ein Zugriffszähler im Test und 1 beziehungsweise 12 Linien mit 0 beziehungsweise 100 Reservierungen, WHEN eine Reservierung oder ein `abfahrt_erfolgt` läuft, THEN berührt der Aufruf in allen Fällen dieselbe Zahl an Feldern: die einer Linie und Richtung, bei `abfahrt_erfolgt` zusätzlich ein Fenster mit höchstens N Einträgen.
- [x] Der Test nennt die gemessene Feldzahl in der Ausgabe, damit eine Änderung auffällt.

---

## Implementation Notes

*Aus ADR-0008 und ADR-0005 §12:*

- Der Zähler wird über eine kleine Schnittstelle `ZugriffsZaehler` in den Zustandscontainer eingehängt; im Test zählt er, im Spiel ist er ein Null-Objekt. Er darf Bitgleichheit und Prüfsumme nie beeinflussen.
- Die Linienfindung läuft über ein Dictionary mit Schlüssel `quelle`, nicht über eine lineare Suche; der Test belegt das mit 12 Linien.
- Die Nachhol-Messung auf Zielgerät steht in Story 028.

---

## Out of Scope

- Story 028: Nachhol-Budget auf dem Zielgerät
- Ein µs-Budget je `abfahrt_reservieren`: nicht belegt, nicht erfunden (offener Punkt des Epics)

---

## Files

- `src/systeme/liniennetz/liniennetz_zustand.gd` (Seam)
- `tests/unit/liniennetz/liniennetz_konstante_kosten_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/liniennetz/liniennetz_konstante_kosten_test.gd` — must exist and pass

**Status**: [x] `tests/unit/liniennetz/liniennetz_konstante_kosten_test.gd` besteht (5 Tests)

---

## Dependencies

- Depends on: `production/epics/liniennetz/story-011-abfahrt-reservieren-zeit.md`, `production/epics/liniennetz/story-013-abfahrt-erfolgt-und-abstaende.md`
- Unlocks: `production/epics/liniennetz/story-028-nachhol-budget-messung.md`

---

## Completion Notes

**Abgeschlossen**: 2026-12-14. Ein AC (AC-65) plus Ausgabe-Kriterium erfüllt.

- Seam: `LiniennetzZustand.ZugriffsZaehler` (Null-Objekt, leerer Rumpf), `ZaehlenderZugriff` (Test), `zaehler_setzen()`. Gezählt werden `hat`, `linie`, `setzen` und Durchläufe (`quellen`/`linien`, je Linie). Der Zähler wird nie kopiert, geschrieben oder geprüfsummt.
- Test: Container-Zugriffe (4 bei `abfahrt_reservieren`, 3 bei `abfahrt_erfolgt`) und geänderte Felder (2 bzw. 7 inkl. Fenster N=6) sind in den Fällen 1/0, 1/100, 12/0, 12/100 gleich; die Ausgabe nennt beide Zahlen.
- **Eigene Entscheidung**: Feldzugriffe im Linien-Objekt selbst (Lesen) zählt der Seam nicht, denn dafür müsste `liniennetz.gd` (gesperrt) oder `Linie` geändert werden. Ersatz: Container-Zugriffe plus Feldvergleich vor/nach dem Aufruf (geschriebene Felder, Fenstereinträge einzeln).
- **AC-B1 (offen, optional)**: Echte Lesezähler je Feld bräuchten Zugriffs-Hooks in `liniennetz.gd`/`linie.gd`; nicht nötig für AC-65, nur falls Story 028 es fordert.
- Offen: Nachhol-Messung auf Zielgerät (Story 028).
