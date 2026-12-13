# Story 035: Umlaufzeit `umlauf_s` als Quelle für Liniennetz und Takt

> **Epic**: Schiffe und Reisen
> **Status**: Complete
> **Layer**: Core
> **Type**: Logic
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-13

## Context

**GDD**: `design/gdd/schiffe-und-reisen.md` (Formulas: Reisedauer, Planungswert Halt, Folgen für die Planung); `design/gdd/liniennetz-und-takt.md` (Formel `umlauf_s`, AC-4, AC-32 Teil `reise_s`)
**Requirement**: `TR-schiffe-???` (kein Registry-Eintrag nennt die Umlaufquelle; Schnittstelle zu `TR-liniennetz-008`, im Bericht als offener Punkt geführt)
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Liniennetz und Takt rechnet `schiffe_bedarf` und `bedarf_vorschau` aus `umlauf_s = 2 · Σ reise_s + 2 · (haefen − 1) · halt_s`. Es definiert dafür den Port `UmlaufQuelle` mit der Methode `umlauf_s(haefen, bezugsklasse)` (`production/epics/liniennetz/story-021-schiffe-bedarf-und-vorschau.md`) und nutzt in seinen Tests einen Fake. Diese Story liefert die echte Umsetzung des Ports aus den Formeln von Schiffe und Reisen und nimmt die Kriterien AC-4 und den `reise_s`-Teil von AC-32 des Liniennetz-GDD ab.

**ADR Governing Implementation**: ADR-0005: Fachsystem-Modulvertrag (§3 Lesesichten, §8 Fachaufrufe, Lesewege)
**ADR Decision Summary**: Systeme tauschen Werte nur über schmale `*Api`- und Port-Klassen; berechnete Größen sind reine Funktionen ohne Wirkung auf Zähler oder Zufallsindex.
**ADR Version**: 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Keine post-cutoff APIs. Die Umsetzung erbt vom abstrakten Port und hat bei typisierter Rückgabe in allen Pfaden ein explizites `return`.

**Control Manifest Rules (this layer)**:
- Required: Umsetzung des Ports nur über die Port-Klasse des Liniennetzes, nie über dessen konkrete Klasse
- Forbidden: Fließkomma; Zustandsänderung beim Rechnen
- Guardrail: Keine Methode länger als 40 Zeilen

---

## Acceptance Criteria

- [x] **AC-B1** (aus schiffe/003 AC-6 verschoben) GIVEN eine Linie mit einem Abschnitt von 670 sm und `takt_s` 21600, WHEN die Umlaufquelle mit der Bezugsklasse aus `Bezugsklasse.bestimmen` rechnet, THEN ergibt sich bei 2 K und 1 H zugeteilten Schiffen `umlauf_s` 204840 und Bedarf 10, bei 1 K und 2 H `umlauf_s` 140000 und Bedarf 7 (mit `reise_s`/`halt_s` aus schiffe/002).

*Aus `design/gdd/liniennetz-und-takt.md` (AC-4, AC-32 Teil `reise_s`) und `design/gdd/schiffe-und-reisen.md` (Folgen für die Planung):*

- [x] **Liniennetz AC-4** GIVEN Distanzen 1–3 = 300, 1–4 = 100, 4–3 = 200 sm, Hochseefrachter (Geschwindigkeit 1800, `halt_s` 3000) und `zeit_faktor_pm` 500, WHEN `umlauf_s` für [1, 3] und [1, 4, 3] rechnet, THEN ist es 66000 beziehungsweise 72000; der gleich lange Umweg ersetzt keinen Abschnitt.
- [x] **Liniennetz AC-32 (Teil `reise_s`)** GIVEN 670 sm, Hochseefrachter, `zeit_faktor_pm` 500, WHEN gerechnet wird, THEN ist `reise_s` 67000 und `umlauf_s` 140000.
- [x] GIVEN die sechs Strecken der Tabelle „Folgen für die Planung“ (65 sm und 670 sm, 4 Häfen mit 740 sm, je für K und H), WHEN `umlauf_s` rechnet, THEN sind die Werte 23340, 19000, 204840, 140000, 233520, 166000.
- [x] GIVEN eine Hafenfolge mit weniger als 2 Häfen oder ein unbekannter Hafen, WHEN `umlauf_s` angefragt wird, THEN liefert die Quelle den im Port festgelegten Fehlerwert, ändert keinen Zustand und lässt E unverändert.

---

## Implementation Notes

- Die Quelle nimmt die Bezugsklasse als Parameter; die Wahl der Bezugsklasse liefert Story 003. `reise_s` und `halt_s` kommen aus Story 002, Distanzen und Klassenwerte aus der Weltdaten-Lesesicht.
- Der Port lässt offen, wie ein Fehler gemeldet wird; die Umsetzung hält sich an die Festlegung in der Port-Klasse des Liniennetzes. Weicht der Port von dieser Annahme ab, gilt der Port, und der vierte Punkt oben wird angepasst.
- Die Quelle wird beim Aufbau des Systems an Liniennetz übergeben (Konstruktor oder Anmeldung, wie es die Modulhülle des Liniennetzes vorsieht). Die Zuordnung steht im Test des Hosts oder des Testgerüsts, nicht in der Quelle selbst.

---

**Lücke in der Matrix:** ADR-0005 §8 führt keine Richtung „Liniennetz liest `umlauf_s` bei Schiffe“. Der Port `UmlaufQuelle` verletzt die Matrix daher formal, solange das ADR nicht ergänzt ist; der Scan-Test aus §8 muss ihn bis dahin ausdrücklich zulassen. Die Story kann gebaut werden, die Ergänzung des ADR entscheidet der `technical-director`. Die Liniennetz-Story 021 hängt am selben Punkt.

---

## Out of Scope

- Epic `liniennetz`: `schiffe_bedarf`, `bedarf_vorschau`, Stundenmarken
- Story 003: Wahl der Bezugsklasse

---

## Files

- `src/systeme/schiffe/schiffe_umlauf_quelle.gd`
- `tests/unit/schiffe/schiffe_umlauf_quelle_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/schiffe/schiffe_umlauf_quelle_test.gd` — must exist and pass

**Status**: [x] `tests/unit/schiffe/schiffe_umlauf_quelle_test.gd`, 5 Tests, grün

---

## Dependencies

- Depends on: `story-002-zeitformeln-reise-liegezeit-halt.md`, `story-003-bezugsklasse-fuer-planung.md`; `production/epics/liniennetz/story-021-schiffe-bedarf-und-vorschau.md` (Port `UmlaufQuelle`); `production/epics/weltdaten/story-006-regeldaten-schema.md`, `production/epics/weltdaten/story-007-welt-leser.md` (Distanzen, Klassen)
- Unlocks: Epic `liniennetz` (echte Quelle statt Fake für `schiffe_bedarf`)
- Vermerk 2026-12-13 (producer, Planung Sprint 11): Die Abhängigkeit auf das ganze Epic `weltdaten` ist auf die Stories eingeengt, die diese Story fachlich braucht. Grund: Die Implementation Notes nennen „Distanzen und Klassenwerte aus der Weltdaten-Lesesicht“. Die Lesesicht ist Code: das Feld `geschwindigkeit` legt Weltdaten-Story 006 fest, die Zusatzleser `klassen()` und `distanz_paare` Weltdaten-Story 007. Den Datenbestand (`weltdaten/story-026`, Blocked) braucht die Story nicht, denn alle ACs rechnen mit eigenen Testdistanzen (300/100/200 sm, 670 sm, 65 sm, 740 sm). Damit ist die offene Frage „Code oder Datenbestand“ aus `production/sprints/sprint-010.md` (Abschnitt Kanten) für diese Story beantwortet. Die Epic-Kante hielt die Story hinter den Blocked- und Gerätestories des Epics (`weltdaten/story-011`, `023` bis `026`) gesperrt. Muster: Commit 135ac283 (`schiffe/story-003`).

---

## Completion Notes

**Completed**: 2026-12-13. Suite `tools/ci/run-tests.sh`: 1420 Tests, 0 Fehler, Exit 0.

- `SchiffeUmlaufQuelle extends UmlaufQuelle` (Konstruktor: `WeltLeser`, `SchiffeRegeldaten`). Zuordnung zu Liniennetz steht beim Aufbau, nicht in der Quelle.
- AC-B1, AC-4, AC-32 (`reise_s`), Tabelle und Fehlerfall: je ein Test in `schiffe_umlauf_quelle_test.gd`.
- Entscheidungen: `OHNE_KLASSE` -> `Bezugsklasse.bestimmen(welt, {})` (kleinste Geschwindigkeit); unbekannte Klasse, Distanz 0 (unbekanntes Paar, gleicher Hafen zweimal hintereinander) oder `Fehlerzaehler` > 0 -> `KEINE`. Fehlerzähler lebt nur im Aufruf.
- Offen: TR-Eintrag fehlt weiter; ADR-0005 §8 Matrix (technical-director), Scan-Test muss `UmlaufQuelle` zulassen. Verdrahtung ins Liniennetz folgt mit dem Host.

**Review 2026-12-13 (unabhängig)**: APPROVED WITH SUGGESTIONS, story-done COMPLETE. AC-B1, AC-4, AC-32 und Tabelle durch Tests belegt. Advisory: Der Absatz "Lücke in der Matrix" ist überholt, ADR-0005 Nachtrag 2026-12-12 führt `UmlaufQuelle` in der Matrix. `2 * summe + ...` ist ohne Sättigung; bei realen Distanzen unkritisch. E bleibt unverändert, weil der Fehlerzähler lokal ist; der Test prüft das nicht über einen Port.
