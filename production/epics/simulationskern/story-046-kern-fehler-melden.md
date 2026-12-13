# Story 046: `Kern.fehler_melden` als einzige Meldestelle für Fehlaufrufe

> **Epic**: Simulationskern
> **Status**: Ready
> **Layer**: Foundation
> **Type**: Logic
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: wird von /dev-story gesetzt

## Context

**GDD**: `design/gdd/simulationskern.md` (Detailed Rules Regel 7; Edge Cases „If der Fehlerzähler größer als 0 ist“)
**Requirement**: `TR-kern-???` — kein Registereintrag deckt Regel 7 (TR-kern-001 nennt Regeln 1–5). Wie Story 002 hilfsweise unter `TR-kern-001` (ganzzahlig, deterministisch) geführt.
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Fachsysteme melden Fehlaufrufe (unbekannte oder aufgelöste Linie, erschöpfter Zähler, ungültiger Besitzer) über eine einzige Methode des Kerns: `Kern.fehler_melden(art, schluessel)`. Der Zustand bleibt, der Fehlerzähler E des Verlaufs steigt um 1. Kein Fachsystem führt dafür einen eigenen Zähler; nur Ereignisse hat den Zähler F, und F zählt nicht in E. Liniennetz Story 012 braucht diese Methode als erste.

**ADR Governing Implementation**: ADR-0005: Fachsystem-Modulvertrag (§8 letzter Absatz „Fehlaufrufe“, §13 doppelter Fehlerzähler)
**ADR Decision Summary**: Fehlaufrufe lassen den Zustand unverändert und erhöhen E über die einzige Methode `Kern.fehler_melden(art, schluessel)`. Kein System führt einen eigenen Zähler außer Ereignisse (F). F zählt nicht zusätzlich in E; die CI prüft E und alle System-Zähler einzeln über `fehlerzaehler() -> int`.
**ADR Version**: 2026-12-11 (ADR-0005)

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Keine Signale, kein `call_deferred`, keine Autoloads (ADR-0005 §8). E sättigt bei 2^63−1; der Wert darf im Web-Build keine JS-Zahl durchlaufen.

**Control Manifest Rules (this layer)**:
- Required: Fehlaufrufe über die einzige Methode `Kern.fehler_melden(art, schluessel)`; F nie in E
- Forbidden: eigener Fehlerzähler in einem Fachsystem außer Ereignisse; Godot-Signale oder Ereignisbus für Meldungen
- Guardrail: E liegt im Zustand (Abschnitt `kern`) und in der Prüfsumme; Forks zählen eigenständig

---

## Acceptance Criteria

*Aus ADR-0005 §8 und §13 sowie `design/gdd/simulationskern.md` (Regel 7, Edge Cases Fehlerzähler):*

- [ ] **AC-1** GIVEN ein gestarteter Kern mit E = 0 und ein Testsystem, WHEN das Testsystem `fehler_melden(&"test_fehlaufruf", 42)` ruft, THEN ist E = 1, und alle Zustandsabschnitte außer dem Zähler sind wertgleich zum Stand davor.
- [ ] **AC-2** GIVEN E = 2^63−2, WHEN zweimal `fehler_melden` gerufen wird, THEN ist E = 2^63−1 und bleibt dort (Sättigung, kein Überlauf).
- [ ] **AC-3** GIVEN zwei gleiche Läufe, von denen einer einen Fehlaufruf meldet, WHEN die Prüfsumme gebildet wird, THEN unterscheiden sich die Prüfsummen; ohne Meldung sind sie gleich (E gehört zum Abschnitt `kern`).
- [ ] **AC-4** GIVEN drei Meldungen mit verschiedener Art und verschiedenem Schlüssel, WHEN der Host den ersten Fehler abfragt, THEN liefert der Kern Art und Schlüssel der ersten Meldung; spätere Meldungen überschreiben ihn nicht. Art und Schlüssel liegen nicht in der Prüfsumme.
- [ ] **AC-5** GIVEN zwei Verläufe mit je eigenem `Fehlerzaehler` (zwei Kern-Instanzen oder Hauptverlauf und Kopie), WHEN ein System nur im zweiten meldet, THEN steigt nur dessen E; das E des ersten bleibt 0.
- [ ] **AC-6** GIVEN ein Testsystem mit eigenem `fehlerzaehler()` = 3 (Muster Ereignisse, F), WHEN der Kern E meldet, THEN ist E unverändert 0; `fehlerzaehler()` des Systems und E sind einzeln abfragbar (ADR-0005 §13, Alternative 4 verworfen).
- [ ] **AC-7** GIVEN der Quelltext unter `src/systeme/`, WHEN der Architektur-Scan läuft, THEN erhöht kein Fachsystem außer `ereignisse` einen eigenen Fehlerzähler, und kein Fachsystem ruft `Fehlerzaehler.erhoehen()` direkt; Meldungen laufen über `fehler_melden`.

---

## Implementation Notes

- E existiert schon als `Fehlerzaehler` in `src/kern/fehlerzaehler.gd` (Story 002), im Zustand und nicht statisch. `fehler_melden` erhöht genau diesen Zähler des Verlaufs, in dem der Aufruf läuft.
- **Offener Punkt (technical-director):** `Fachsystem` hat heute keinen Weg zum Kern. Wie ein System `fehler_melden` erreicht (Senke über `ApiRegister` in `apis_verdrahten`, eigener Port oder Injektion im Konstruktor), legt diese Story nicht fest. Sie muss im Fork die Senke des Fork-Verlaufs liefern, nicht die des Hauptverlaufs. Bis dahin reicht Wirtschaft den Zähler des Kerns durch (`production/epics/wirtschaft/story-002-saettigende-geldrechnung.md`, Zeile 96); bei einer Umstellung ändert sich dort nur die Signatur.
- Den ersten Fehler (Art, Schlüssel) hält der Kern als Verwaltungsdatum außerhalb der Prüfsumme; der Host protokolliert ihn lokal (GDD Edge Cases). Ein Fork merkt seinen eigenen ersten Fehler.
- Ein Fehlerzähler über 0 erzeugt keine Spielermeldung (GDD, UI Requirements).
- `art` ist ein `StringName`, `schluessel` ein `int` (zum Beispiel `quelle` oder Kennung); weicht ein Aufrufer ab, entscheidet die Story des Aufrufers nicht, sondern meldet es hier nach.

---

## Out of Scope

- Story 026: Verdrahtung der Senke im `KernFork` (AC-5 prüft die Unabhängigkeit hier mit zwei Verläufen)
- Story 043: Golden-Run-Bericht mit E und allen System-Zählern
- Zähler F des Systems Ereignisse (Epic `ereignisse`)
- Meldungen der Fachsysteme selbst (deren Stories)

---

## Files

- `src/kern/kern.gd` (Methode `fehler_melden`, Abfrage erster Fehler)
- `src/kern/fehlerzaehler.gd` (falls der erste Fehler dort mitgeführt wird)
- `tests/unit/simulationskern/simulationskern_fehler_melden_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/simulationskern/simulationskern_fehler_melden_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/simulationskern/story-002-festkomma-arithmetik.md` (Fehlerzähler E), `production/epics/simulationskern/story-008-fachsystem-basis-und-modul-registrieren.md` (Basisklasse, `fehlerzaehler()`, Registrierung), `production/epics/simulationskern/story-011-testsysteme-und-ki-stub.md` (Testsysteme für AC-1, AC-5, AC-6), `production/epics/simulationskern/story-014-pruefsumme.md` (AC-3), `production/epics/simulationskern/story-021-architektur-scan.md` (AC-7)
- Unlocks: `production/epics/liniennetz/story-012-abfahrt-kennung-und-fehlaufrufe.md`
