# Story 058: Folgeplan nach Kommandos und über Systemgrenzen einreihen

> **Epic**: Simulationskern
> **Status**: Complete
> **Layer**: Foundation
> **Type**: Logic
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-15 (Sprint 19: alle AC belegt, Gesamtsuite 3138 Fälle grün)

## Context

**GDD**: `design/gdd/simulationskern.md` (Regeln 4 bis 8, 13, 16); `design/gdd/schiffe-und-reisen.md` (AC-14)
**Requirement**: `TR-kern-005`, `TR-schiffe-002`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Angelegt am 2026-12-14 nach dem Befund aus schiffe/015. Der Folgeplan aus Story 056 reiht die Einträge aus `geplante_ereignisse()` nur nach einem Ereignis ein, und nur für das System, dem das Ereignis gehört (`_folge_einreihen`, `src/kern/ereignis_lauf.gd` ab Z. 235). Nach `kommando_anwenden` (Z. 275) reiht der Lauf nichts ein; Story 056 schließt das ausdrücklich aus. Folgen:

- `schiffszahl_setzen` plant bei Schiffe ein `ankunft`. Es steht erst in der Schlange, wenn danach ein anderes Schiffe-Ereignis läuft.
- Synchrone Fachaufrufe (ADR-0005 §8) ändern den Plan eines anderen Systems als des Besitzers: `takt_setzen` und `linie_aufloesen` (Liniennetz) rufen `takt_geaendert` und `linie_aufgeloest` bei Schiffe; Investitionen ruft `schiff_anlegen` bei Schiffe; ein Ereignis von Ereignisse ruft `Fracht.nachfrage_faktor`. Diese Pläne reiht heute niemand ein.

Die Lücke ist still: E steigt nicht, es fehlt nur ein Ereignis.

**ADR Governing Implementation**: ADR-0005 §1 (Nachtrag 2026-12-14 „Folgeplan nach Kommandos und über Systemgrenzen“, vom Nutzer freigegeben am 2026-12-15; baut auf dem freigegebenen Nachtrag zum Folgeplan vom 2026-12-14 auf); ADR-0001 Entscheidung 1 (Terminkalender-Lauf) und Nachweis-Schritt 5
**ADR Decision Summary**: Nach jedem Ereignis und jedem angewendeten Kommando fragt der Lauf `geplante_ereignisse()` aller angemeldeten Systeme in Systemordnung und reiht nach den Regeln aus Story 056 ein (Identität nicht in der Schlange, Schlüssel größer als der laufende). Das geschieht vor `abschluss_nach_aufruf` und vor dem Kommando-Haken.
**ADR Version**: 2026-12-14 (ADR-0005, Nachtrag freigegeben am 2026-12-15)

**Engine**: Godot 4.7.2 | **Risk**: MEDIUM
**Engine Notes**: Keine Post-Cutoff-API; Ganzzahlen, vorhandener Identitätsindex der Warteschlange.

**Control Manifest Rules (this layer)**:
- Required: Ganzzahlen; Fehler nur über FehlerPort; im Kern kein Node, Time, OS, Engine, JavaScriptBridge
- Guardrail: ein Ereignis überschreitet `c_max_us` nicht

---

## Acceptance Criteria

- [ ] **AC-1** (nach Kommando) Nach `kommando_anwenden` reiht `EreignisLauf` die Einträge aus `geplante_ereignisse()` jedes angemeldeten Systems in Systemordnung ein, mit den Regeln (a) und (c) aus Story 056. Das geschieht vor `Ereignisstrom.kommando_aufnehmen`, vor `abschluss_nach_aufruf` und vor dem Kommando-Haken. Test: Ein Testsystem plant über ein Kommando in Sekunde T einen Eintrag bei T + 5. Er steht danach in der Schlange und läuft bei T + 5, ohne dass ein anderes Ereignis dazwischen läuft. Der Haken sieht den Eintrag schon in der Schlange.
- [ ] **AC-2** (über Systemgrenzen) Ruft ein Kommando oder Ereignis von System A synchron System B auf und plant B neu, wird der Eintrag von B eingereiht. Test mit zwei Testsystemen, je einmal für den Kommandoweg und für den Ereignisweg.
- [ ] **AC-3** (gleiche Sekunde) Ein nach einem Kommando in Sekunde T geplanter Eintrag mit Zeit T (Phase < 255) entfällt, ohne dass E steigt. Ein Eintrag bei T + 1 wird eingereiht.
- [ ] **AC-4** (Verwurf und Idempotenz) Ein verworfenes Journal-Kommando, ein Kommando mit `verworfen` und ein fehlendes Kommando reihen nichts ein. Liefert ein System denselben Eintrag nach zwei Aufrufen erneut, steht er genau einmal in der Schlange (Identitätsindex).
- [ ] **AC-5** (Fork und Prognose) Ein Kommando im `KernFork` reiht nur in die Schlange des Forks ein. Schlange und Prüfsumme des Hauptverlaufs bleiben unverändert.
- [ ] **AC-6** (Wiedergabe) Ein Live-Lauf und die Wiedergabe aus dem Log mit demselben planenden Kommando ergeben dieselbe Prüfsumme.
- [ ] **AC-7** (Gleichstand) Golden Run (simulationskern/043), `fracht_kern_anbindung_test.gd::test_acb2_*`, `simulationskern_folgeplan_test.gd` und die Prüfsummen-Fixtures laufen unverändert grün. Weicht einer ab, entscheidet der technical-director über einen neuen Golden Run, bevor die Story schließt.
- [ ] **AC-8** (Kosten) Die Kostensonde (Story 047) zeigt im Messbau den Anteil des Einreihens je Ereignis. Der Wert steht in den Completion Notes, als Beitrag zu ADR-0005 §12, ohne Grenzwert.

---

## Implementation Notes

- `_folge_einreihen(system, ereignis)` wird zu einem Einreihen über alle Schlüssel in `_folgeplan`, in der Reihenfolge von `_systeme` (Systemordnung), nicht in der Reihenfolge der Anmeldung. Der laufende Schlüssel kommt wie bisher aus `_schlange.laufender_schluessel()`; während eines Kommandos ist das der Kommandoschlüssel (Phase 255). Prüfen, dass er dort gesetzt ist.
- Im Kommandoweg direkt nach `system.kommando_anwenden(kommando)` aufrufen, auch wenn die Wirkung leer ist. Nicht in den frühen `return null`.
- `duplizieren` übernimmt `_folgeplan` und `_phasen` schon; keine Änderung am Fork nötig.
- Doc-Kommentare an `folgeplan_setzen`, `_folge_einreihen`, `Kern.ereignisplan_anmelden` und den Dateikopf von `ereignis_lauf.gd` auf die neue Regel anpassen.
- Ein Merker „Plan geändert“ je System ist ausdrücklich nicht Teil dieser Story (ADR-Nachtrag: späterer Ausweg bei Kostenproblemen).

---

## Out of Scope

- Anmeldung von Schiffe beim Kern (`ereignisplan_anmelden(&"schiffe")` im Startweg): schiffe/015 AC-B1
- Anmeldung von Wirtschaft beim Kern
- Einreihen beim Laden (bleibt aus, ADR-0005 §1)
- Migration von Spielständen, die vor der Korrektur gespeichert wurden (vor Release, keine)
- Umplanen eines schon eingereihten Eintrags über `geplante_ereignisse()`

---

## Files

- `src/kern/ereignis_lauf.gd`, `src/kern/kern.gd` (nur Doc-Kommentar)
- `tests/unit/simulationskern/simulationskern_folgeplan_kommando_test.gd` (neu), `tests/integration/simulationskern/` (Fork und Wiedergabe)
- `tests/unit/ereignisse/ereignisse_randfaelle_test.gd` (nur Fixture von `test_ac30_hoechstzahl_schiebt_planung_und_kette_rueckt_nach`, Freigabe Koordinator 2026-12-15)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: die neuen Tests grün; dazu `simulationskern_folgeplan_test.gd`, `fracht_kern_anbindung_test.gd` und Golden Run unverändert grün.

**Status**: [x] `simulationskern_folgeplan_kommando_test.gd` (16), `simulationskern_folgeplan_kommando_fork_test.gd` (3)

---

## Dependencies

- Depends on: `production/epics/simulationskern/story-056-folgeplan-und-stammobjekt-bei-gruendung.md`, `production/epics/simulationskern/story-047-messbau-kosten-je-ereignisart.md` (Sonde für AC-8); Freigabe des Nachtrags zu ADR-0005 §1 „Folgeplan nach Kommandos und über Systemgrenzen“ vom 2026-12-14 (erteilt vom Nutzer am 2026-12-15)
- Unlocks: `production/epics/schiffe/story-015-zuteilen-ueberfuehrung-und-wendehafen.md` (AC-14 über den echten Kern), `production/epics/schiffe/story-025-abfahrten-neu-takt-und-storno.md` (Plan nach `takt_setzen`)

---

## Completion Notes (2026-12-15)

- Umgesetzt in `src/kern/ereignis_lauf.gd`: `_folge_einreihen()` fragt nach jedem Ereignis und jedem angewendeten Kommando alle Systeme im `_folgeplan` in Systemordnung. Im Kommandoweg steht der Aufruf vor Strom, Abschluss und Haken; verworfene und fehlende Kommandos reihen nichts ein.
- Belegt: AC-1 bis AC-4 (`simulationskern_folgeplan_kommando_test.gd`), AC-5 und AC-6 am echten `KernFork` und über `JournalWiedergabe.anwenden` (`tests/integration/simulationskern/simulationskern_folgeplan_kommando_fork_test.gd`, 3 Tests: Fork plant nur im Fork, Hauptverlauf-Schlange und Prüfsumme unverändert; zwei Läufe und Wiedergabe aus Platz plus Journal-Eintrag ergeben dieselbe Prüfsumme), AC-7 (Gesamtsuite 3138 Fälle, 0 Fehler, Exit 0, Ausgabe im Scratchpad `058-suite3.txt`), AC-8 siehe unten.
- AC-8 (Kosten, Entscheidung Koordinator): Messpunkt um `_folge_einreihen()` in `ereignis_lauf.gd`, neue Zähler `einreihen_anzahl/_summe_us/_maximum_us` in `EreignisKostenSonde`; kein Zustand, nicht in der Prüfsumme. Die Messung ist zusätzlich mit `einreihen_messung_setzen(true)` einzuschalten (nur im Messbau), weil die zusätzlichen Uhrlesungen sonst die Kosten je Art auf einer virtuellen Uhr verschieben (erste Fassung brach `ereignisse_kosten_test`). Tests: virtuelle Uhr (2 Einreihungen = 14 us), ohne Messbau 0, ohne eingeschaltete Messung unberührte Uhr. Messwert (Wanduhr, Headless, Testsysteme A/B, 300 Kommandos mit je einem Folgeeintrag, 600 Einreihungen, zwei Läufe): Summe 149 und 151 ms, rund 250 us je Einreihung, Maximum 0,8 und 4,5 ms. Das ist eine Obergrenze: Die Planliste des Testsystems wächst mit (kein Abräumen) und der Aufwand ist je Aufruf linear in ihr (bei 3000 Kommandos 2,7 ms je Aufruf). Reale Systeme liefern kurze Listen. Der echte Fracht-Messlauf (`fracht_ereignisbudget_test`) hängt keinen Folgeplan an; ein Wert am echten Fracht fehlt. Kein Budget, nur notiert (ADR-0005 §12).
- Dedupe bleibt bei der Identität `(art, quelle, nummer)` (ADR-Regel, Story-056-Tests); die Zeit steckt im Schlüsselvergleich gegen den laufenden Schlüssel.
- Fixture-Anpassung `ereignisse_randfaelle_test`: Der Test setzte `z.k = 5` an der Schlange vorbei; die alte Planung (Nummer 0) blieb stehen, der Kern reihte zusätzlich Planung 5 ein. Die Fixture ersetzt nun den Planungseintrag durch einen mit Nummer 5. Erwartungswerte unverändert.
- Code-Review (SKILL.md gelesen, Kernphasen): ohne Befund; der Messpunkt misst bei leerem Folgeplan nichts. Verbotene Wörter (Node, Time, OS, Engine, JavaScriptBridge): kein Treffer in `ereignis_lauf.gd` und `ereignis_kosten_sonde.gd`; `Time` steht nur in der Test-Wanduhr.

**Completed**: 2026-12-15 · **Criteria**: 8/8 · **Reviewed by**: self, no independent review (Kernphasen von /code-review und /story-done nach SKILL.md ausgeführt)
