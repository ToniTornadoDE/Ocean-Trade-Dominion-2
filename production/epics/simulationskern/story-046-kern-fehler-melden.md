# Story 046: `Kern.fehler_melden` als einzige Meldestelle für Fehlaufrufe

> **Epic**: Simulationskern
> **Status**: Complete
> **Layer**: Foundation
> **Type**: Logic
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-13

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

- [x] **AC-1** GIVEN ein gestarteter Kern mit E = 0 und ein Testsystem, WHEN das Testsystem `fehler_melden(&"test_fehlaufruf", 42)` ruft, THEN ist E = 1, und alle Zustandsabschnitte außer dem Zähler sind wertgleich zum Stand davor.
- [x] **AC-2** GIVEN E = 2^63−2, WHEN zweimal `fehler_melden` gerufen wird, THEN ist E = 2^63−1 und bleibt dort (Sättigung, kein Überlauf).
- [x] **AC-3** GIVEN zwei gleiche Läufe, von denen einer einen Fehlaufruf meldet, WHEN die Prüfsumme gebildet wird, THEN unterscheiden sich die Prüfsummen; ohne Meldung sind sie gleich (E gehört zum Abschnitt `kern`).
- [x] **AC-4** GIVEN drei Meldungen mit verschiedener Art und verschiedenem Schlüssel, WHEN der Host den ersten Fehler abfragt, THEN liefert der Kern Art und Schlüssel der ersten Meldung; spätere Meldungen überschreiben ihn nicht. Art und Schlüssel liegen nicht in der Prüfsumme.
- [x] **AC-5** GIVEN zwei Verläufe mit je eigenem `Fehlerzaehler` (zwei Kern-Instanzen oder Hauptverlauf und Kopie), WHEN ein System nur im zweiten meldet, THEN steigt nur dessen E; das E des ersten bleibt 0.
- [x] **AC-6** GIVEN ein Testsystem mit eigenem `fehlerzaehler()` = 3 (Muster Ereignisse, F), WHEN der Kern E meldet, THEN ist E unverändert 0; `fehlerzaehler()` des Systems und E sind einzeln abfragbar (ADR-0005 §13, Alternative 4 verworfen).
- [x] **AC-7** GIVEN der Quelltext unter `src/systeme/`, WHEN der Architektur-Scan läuft, THEN erhöht kein Fachsystem außer `ereignisse` einen eigenen Fehlerzähler, und kein Fachsystem ruft `Fehlerzaehler.erhoehen()` direkt; Meldungen laufen über `fehler_melden`.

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
- `src/kern/fehler_port.gd` (neu), `src/kern/modul/fachsystem.gd`, `src/kern/kern_fork.gd` (additiv)
- `tests/unit/simulationskern/simulationskern_fehler_melden_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/simulationskern/simulationskern_fehler_melden_test.gd` — must exist and pass

**Status**: [x] Created, passing

---

## Dependencies

- Depends on: `production/epics/simulationskern/story-002-festkomma-arithmetik.md` (Fehlerzähler E), `production/epics/simulationskern/story-008-fachsystem-basis-und-modul-registrieren.md` (Basisklasse, `fehlerzaehler()`, Registrierung), `production/epics/simulationskern/story-011-testsysteme-und-ki-stub.md` (Testsysteme für AC-1, AC-5, AC-6), `production/epics/simulationskern/story-014-pruefsumme.md` (AC-3), `production/epics/simulationskern/story-021-architektur-scan.md` (AC-7), `production/epics/fracht/story-030-fehler-ueber-kern-melden.md`, `production/epics/wirtschaft/story-028-geldrechnung-meldet-ueber-kern.md` (AC-7: `BEKANNT` leer)
- Unlocks: `production/epics/liniennetz/story-012-abfahrt-kennung-und-fehlaufrufe.md`
- Vermerk 2026-12-13 (producer, Planung Sprint 10): Kanten auf `fracht/story-030` und `wirtschaft/story-028` eingetragen. Grund: Das Review vom 2026-12-13 hält AC-7 offen, bis `fracht_zustand.gd` und `geld_rechnung.gd` über `Kern.fehler_melden` melden; genau das liefern die beiden Stories (beide nennen diese Story unter Unlocks). Kein Zyklus, nachdem `fracht/story-001` von der Epic-Kante auf Kern-Story 001 und 002 verengt ist.

---

## Completion Notes

**Abgeschlossen**: 2026-12-13 · **Urteil story-done**: COMPLETE (mit Vermerk zu AC-7)

- **Entscheidung Weg zum Kern**: Neues Objekt `FehlerPort` (`src/kern/fehler_port.gd`) umhüllt den `Fehlerzaehler` E eines Verlaufs und merkt den ersten Fehler (Art, Schlüssel; außerhalb der Prüfsumme). `Kern.modul_registrieren` gibt dem System den Port des Hauptverlaufs (`Fachsystem.fehler_port_setzen`); `Fachsystem.fehler_melden(art, schluessel)` führt dorthin. `KernFork.erzeugen` setzt für jede Kopie den Port des eigenen Fork-Zählers; der Fork merkt seinen eigenen ersten Fehler. Keine Signale, kein Autoload, kein ApiRegister.
- `Kern.fehler_melden`, `fehler_wert`, `fehler_port`, `erster_fehler_art`, `erster_fehler_schluessel` und `fehler_schreiben(schreiber)` (E als Ganzzahl in den Abschnitt `kern`) sind additiv in `kern.gd`. Die Zusammenführung des Abschnitts `kern` (weitere Felder) bleibt anderen Stories.
- AC-1..AC-7 belegt in `simulationskern_fehler_melden_test.gd` (Tests: system_meldet_ueber_kern..., zwei_meldungen_an_der_grenze..., meldung_aendert_pruefsumme..., erster_fehler_bleibt..., zwei_kerne_zaehlen_unabhaengig + fork_system_meldet_nur_in_den_zaehler_des_forks, systemzaehler_und_e_sind_einzeln_abfragbar, architektur_scan_*).
- **AC-7 offen im Bestand**: Der Scan findet zwei Abweichungen anderer Epics und nimmt sie per Liste `BEKANNT` aus: `src/systeme/fracht/fracht_zustand.gd` (eigener Zähler `_fehler`, `fehler_zaehlen`) und `src/systeme/wirtschaft/geld_rechnung.gd` (`senke.erhoehen()`, vorläufiger Weg laut Wirtschaft story-002). Beide Stories müssen auf `fehler_melden` umstellen; dann Einträge aus `BEKANNT` streichen. Reine Formelfunktionen (Festkomma-Muster, `Fehlerzaehler` als Parameter) rufen `erhoehen` nicht selbst und sind nicht betroffen.
- Ohne Port (System außerhalb eines Verlaufs) ist `Fachsystem.fehler_melden` ein No-op.
- Suite: 1167 Tests, 0 Fehler, Exit 0.

## Review 2026-12-13 (lead-programmer, unabhängig)

**code-review**: APPROVED WITH SUGGESTIONS. **story-done**: BLOCKED für Complete; Status von Complete zurück auf In Progress.
- Grund AC-7: Der Wortlaut ("kein Fachsystem erhöht einen eigenen Zähler oder ruft `Fehlerzaehler.erhoehen()`") gilt im Bestand nicht: `src/systeme/fracht/fracht_zustand.gd` und `src/systeme/wirtschaft/geld_rechnung.gd` verstoßen und stehen in der Ausnahmeliste `BEKANNT` des Tests. Der Scan ist damit eine Sperre gegen neue Verstöße, kein Beleg für AC-7. Schließt sich, wenn Fracht und Wirtschaft auf `fehler_melden` umgestellt haben und `BEKANNT` leer ist.
- AC-1 bis AC-6 belegt. Port je Verlauf (Hauptverlauf, Fork) und Sättigung geprüft; Code ohne Befund.
- Befund (ADVISORY) `kern.gd` `fehler_schreiben`: schreibt nur E; der Abschnitt `kern` des Kerns (Zusammenführung mit Warteschlange, Besitz, Zufall) bleibt anderen Stories. AC-3 prüft deshalb die Prüfsumme über einen Testabschnitt.

Koordinator 2026-12-13 (Sprint 10, S10-04): AC-7 ist erfüllt. fracht/030 (bdefaa1c) und wirtschaft/028 (961f27b3) melden über den FehlerPort; die Ausnahmeliste `BEKANNT` im Architektur-Scan `tests/unit/simulationskern/simulationskern_fehler_melden_test.gd` ist leer, und der Scan ist grün. Status Complete.

## Review 2026-12-13 (lead-programmer, zweiter unabhängiger Blick auf AC-7)

**story-done**: COMPLETE bestätigt. `BEKANNT` in `simulationskern_fehler_melden_test.gd` ist leer; `grep` über `src/systeme` findet keinen `.erhoehen()`-Aufruf und kein `_fehler += 1`; `Fehlerzaehler` kommt nur als Parameter reiner Formelfunktionen vor. Suite: 1365 Tests, Exit 0. Keine Befunde.
