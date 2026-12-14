# Story 005: Datenmodell Schiff, Posten, Zustand und Reise

> **Epic**: Schiffe und Reisen
> **Status**: Complete
> **Layer**: Core
> **Type**: Logic
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-13

## Context

**GDD**: `design/gdd/schiffe-und-reisen.md` (Core Rules 1, 17, 18; States and Transitions; Edge Cases „`kapazitaet` sinkt“)
**Requirement**: `TR-schiffe-001`, `TR-schiffe-002`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Ein Schiff ist ein Stammobjekt mit allen Feldern aus Regel 1, ohne Tag-Liste. Ein Posten besteht aus Kennung, Menge in TEU und Ausstiegshafen. Eine Reise ist ein Bewegungsobjekt, dessen Kennung aus der `quelle` des Schiffs und einem Zähler je Schiff besteht. Diese Story legt nur die Datentypen und die einfache Ladungsrechnung an.

**ADR Governing Implementation**: ADR-0005: Fachsystem-Modulvertrag (§2 Zustandsabschnitt, §10 Tag-Listen entfallen)
**ADR Decision Summary**: Fachsysteme tragen, kopieren und geben keine Tags zurück; Listen von Stammobjekten liegen aufsteigend nach `quelle`. Die Zustandsfelder stehen in einer im Code dokumentierten festen Reihenfolge.
**ADR Version**: 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Zustand in Packed-Arrays wird nie über einen Setter beobachtet (seit 4.7 läuft der Setter beim Schreiben eines Elements nicht mehr). Änderungsverfolgung steht in ausdrücklichen Methoden.

**Control Manifest Rules (this layer)**:
- Required: Stammobjekte aufsteigend nach `quelle`
- Forbidden: Kein Fachsystem trägt, kopiert oder gibt Tags zurück
- Guardrail: Keine Methode länger als 40 Zeilen, Zyklomatik höchstens 10

---

## Acceptance Criteria

*Aus `design/gdd/schiffe-und-reisen.md` (Regeln 1, 17, 18, AC-7 Feldteil, AC-34):*

- [x] GIVEN ein neu erzeugtes Schiff, WHEN seine Felder gelesen werden, THEN hat es `quelle`, `besitzer`, `klasse`, `linie` 0, `hafen`, `richtung`, `abschnitt`, `zustand` Unzugeteilt, `t_start`, `t_ankunft`, `t_abfahrt`, `planungsnummer` 0, `ausscheidend` falsch und keine Posten, und es hat kein Feld für Tags.
- [x] GIVEN die sechs Zustände Unzugeteilt, Überführung, Fährt, Wartet auf Kai, Am Kai und Wartet auf Abfahrt, WHEN sie als Aufzählung geprüft werden, THEN gibt es genau diese sechs, und der Wert „Am Kai“ ist der einzige mit Kai.
- [x] **AC-34 (Teil)** GIVEN ein Schiff mit 110 TEU an Bord und `kapazitaet` 100, WHEN `frei` gelesen wird, THEN ist es 0 (`max(0, kapazitaet − Ladung)`) und alle Posten bleiben an Bord; nach dem Löschen von 60 TEU ist `frei` 50.

---

## Implementation Notes

- Klassen: `Schiff`, `Posten`, `SchiffZustand` (Aufzählung), `ReiseKennung` (Wert aus `quelle` und Zähler). Ganzzahlen nur.
- Der Reisezähler je Schiff beginnt bei 0 und zählt jede Reise und jede Überführung einzeln hoch; er ist 32 Bit breit (2^32 Reisen je Schiff). Was bei Erschöpfung geschieht, regelt Story 020.
- `ladung_teu` ist die Summe der Mengen der Posten. Die Summe überschreitet `kapazitaet` nie; einzige Ausnahme ist die gesunkene `kapazitaet` (Edge Case).

---

## Out of Scope

- Story 008: Schreiben und Lesen des Zustandsabschnitts
- Story 010: Anlegen neuer Schiffe
- Story 018: Prüfung gelieferter Posten gegen `frei`

---

## Files

- `src/systeme/schiffe/schiff.gd`
- `src/systeme/schiffe/posten.gd`
- `src/systeme/schiffe/schiff_zustand.gd`
- `src/systeme/schiffe/reise_kennung.gd`
- `tests/unit/schiffe/schiffe_datenmodell_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/schiffe/schiffe_datenmodell_test.gd` — must exist and pass

**Status**: [x] Created, 9 Tests grün (Suite 674/674, Exit 0)

---

## Dependencies

- Depends on: `production/epics/simulationskern/story-015-besitzer-quelle-und-eingriffs-id.md` (Besitzer und `quelle`, Stammobjekt-Regeln; Kantenverengung TD 2026-12-14, Sprint 17 V5)
- Unlocks: `story-007-modulhuelle-api-und-anmeldung.md`, `story-008-zustandsabschnitt-schreiben-lesen-kopieren.md`, `story-010-schiff-anlegen.md`

---

## Completion Notes

**Completed**: 2026-12-13
**Dateien**: wie in Files, dazu je eine `.uid`. `schiff.gd` (Schiff), `posten.gd` (Posten), `schiff_zustand.gd` (Aufzählung `SchiffZustand.Wert`, `hat_kai`), `reise_kennung.gd` (`quelle` + `zaehler`, `gueltig()`, `gleich()`).
**AC -> Test**: AC1 `test_neues_schiff_hat_startfelder`, `test_schiff_hat_kein_tag_feld`, `test_stammfelder_sind_unveraenderlich`; AC2 `test_genau_sechs_zustaende_und_nur_am_kai_hat_kai`; AC3 (AC-34 Teil) `test_ac34_gesunkene_kapazitaet_frei_null_posten_bleiben`, dazu `test_ladung_ist_summe_der_posten`; Reisekennung `test_reisekennung_*`.
**Entscheidungen**:
- `kapazitaet` steht in den Weltdaten der Klasse, nicht im Schiff: `frei(kapazitaet)` ist eine Methode mit Parameter, `ladung_teu()` eine Methode.
- Posten-`kennung` ist eine Ganzzahl (Ladungskennung aus Fracht und Nachfrage).
- Reisezähler: `Schiff.reisezaehler` ist der Wert der nächsten Kennung; die erste Reise trägt 0 (2^32 Werte). `reise_vergeben()` prüft die Erschöpfung nicht; Story 020 regelt sie, `ReiseKennung.gueltig()` liefert dann falsch.
- Feldreihenfolge im Kopfkommentar von `schiff.gd` für Story 008 festgelegt. Keine Kopierfunktion (Story 008).
- `Linie.Richtung` und `Linie.KEINE` wiederverwendet (Abhängigkeit auf `src/systeme/liniennetz/`).
**Review**: Selbstprüfung nach den Standards (Typisierung, Doc-Kommentare, keine Tags, keine verbotenen Wörter): keine Befunde. Kein getrennter /code-review-Lauf.
**Offen**: nichts am Gerät; keine Abweichung von ADR oder GDD.

**Review 2026-12-13 (unabhängig, lead-programmer)**: APPROVED WITH SUGGESTIONS. Abweichung bewertet: `frei(kapazitaet)` als Methode mit Parameter ist richtig, weil das GDD `kapazitaet` in den Weltdaten der Klasse führt (Tabelle Abhängigkeiten) und ein gespeichertes Feld abgeleiteten Zustand duplizieren würde (Manifest: Abgeleitetes gehört nicht in den Zustand); AC-34 ist mit dem Parameter vollständig prüfbar. Hinweise: (a) `reise_vergeben()` zählt über 2^32−1 hinaus weiter, `gueltig()` fängt das ab; Story 020 regelt die Erschöpfung. (b) `Schiff.klasse` ist ein `StringName`; Story 008 muss die Feldreihenfolge aus dem Kopfkommentar übernehmen. Kein ADR- oder GDD-Widerspruch.
