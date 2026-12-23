# Story 023: Der Host verdrahtet die Prognose mit dem Nachweis

> **Epic**: Prognose
> **Status**: In Review
> **Layer**: Feature
> **Type**: Integration
> **Estimate**: S (wenige Stunden)
> **Manifest Version**: 2026-12-21
> **Last Updated**: 2026-12-23 (umgesetzt, In Review)

## Context

**GDD**: `design/gdd/prognose.md` (Regeln 12 und 13, AC-31, AC-33, AC-35), `design/gdd/nachweis.md` (Regel 2; Edge Case „bestätigt, bevor die Prognose fertig war“)
**Requirement**: `TR-prognose-010` (Ablage je Eingriffs-ID), `TR-nachweis-015` (der Nachweis liest beim Fertigstellen die Ablage)
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Story 013 hat den Abschluss gebaut, den Aufruf `Prognose.nachweis_verdrahten` aber dem Host überlassen, und der Host ruft ihn nie. Im echten Spiel endet deshalb jede Prognose mit dem Bestätigen: Es gibt keinen Abschluss, der Ablage-Eintrag trägt die Kommandoart 0 und bleibt bei den Messpunkten stehen, die bis dahin fertig waren. Fehlt der Messpunkt, den der Nachweis zur Fensterlänge braucht, lautet das Ergebnis „ohne Prognose“. Diese Story bindet die Abfrage. Die Regel steht schon in GDD und ADR, es kommt keine neue hinzu.

**ADR Governing Implementation**: ADR-0006: Prognose- und Nachweis-Pipeline (§2 „Bestätigen“); ADR-0005: Fachsystem-Modulvertrag (§7 Leseweg zur Prognose-Ablage)
**ADR Decision Summary**: Trifft die Meldung `kommando_angenommen` einen Kandidaten, wird daraus der Abschluss mit dieser Eingriffs-ID. Systeme kennen einander nicht; der Host bindet die Quellen.
**ADR Version**: 2026-12-20 (ADR-0006); 2026-12-20 (ADR-0005)

**Engine**: Godot 4.7.2 | **Risk**: LOW
**Engine Notes**: Ein Methoden-Callable hält nur die Objekt-ID; die Bindung erzeugt keinen Zyklus Kern, Prognose, Nachweis.

**Control Manifest Rules (Feature)**:
- Forbidden: Klassen eines anderen Systems im Code eines Systems (der Host ist kein System).

---

## Acceptance Criteria

- [x] **AC-1 Früh bestätigt, trotzdem verglichen.** GIVEN der echte Host-Start und eine Maßnahme, die nach dem ersten von fünf Messpunkten bestätigt wird, WHEN das Fenster nach 48 h fertig wird, THEN hat der Eintrag des Nachweises eine Prognose, und der Vergleich ist nicht „ohne Prognose“.
- [x] **AC-2 Abschluss und Ablage (GDD AC-31, AC-35).** Nach der Annahme läuft genau ein Abschluss mit der Eingriffs-ID; am Ende trägt der Eintrag die Nummer der Kommandoart aus den Regeldaten, „eigener Nachweis“, „vollständig“ und alle Messpunkte.
- [x] **AC-3 Kein Platz, kein Abschluss (GDD AC-33).** Die Maßnahme nach der letzten mit Platz bekommt keinen Abschluss. Prognose und Eintrag des Nachweises sagen je Maßnahme dasselbe; Investitionen zählen getrennt.
- [x] **AC-4 Reine Abfrage.** Die Abfrage belegt keinen Platz und legt keinen Eintrag an.

---

## Implementation Notes

- Reihenfolge: Der Kern meldet eine Annahme zuerst der Prognose, dann dem Nachweis (`ZwischenstandAblauf._angenommen_melden`). Der Eintrag fehlt also noch, wenn die Prognose fragt. `Nachweis.hat_eigenen_nachweis` rechnet deshalb mit dem Plan des Fensters plus dieser Maßnahme und demselben Planer.
- Die Bindung steht nach `HostStart.starten`: Der Nachweis wird vor dem Laden angemeldet, die Prognose entsteht erst beim Start der Systeme.

---

## Out of Scope

- Stehende Strichelung auf der Karte (Regel 14): `Prognose.strich_quelle_verdrahten` ruft der Host ebenfalls nie; eigene Folgearbeit.

---

## Files

- `src/host/host.gd` (`_prognose_nachweis_binden`)
- `src/systeme/nachweis/nachweis.gd` (`hat_eigenen_nachweis`)
- `src/systeme/prognose/prognose.gd` (nur Kommentar)
- `tests/integration/host/host_prognose_nachweis_test.gd` (neu)
- `tests/unit/nachweis/nachweis_eigener_nachweis_test.gd` (neu)
- `production/qa/evidence/prognose-023-vorher.png`, `production/qa/evidence/prognose-023-nachher.png` (neu)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/host/host_prognose_nachweis_test.gd` — must exist and pass

**Status**: [x] Erstellt, grün: 4 Fälle Integration, 4 Fälle Unit

Regression am 2026-12-23 auf 779c51e3 plus Nachweis-Story 023: `nachweis`, `prognose`, `host`, `simulationskern`, `spielstand` (unit und integration), 2967 Fälle, 0 nicht bestanden. Keine volle Suite.

---

## Dependencies

- Depends on: `production/epics/prognose/story-013-abschluss-beim-bestaetigen.md`, `production/epics/nachweis/story-030-host-bindet-fertig-und-ablage-quelle.md`
- Unlocks: Strichelung am Host (Folgearbeit, noch ohne Story)

---

## Completion Notes

- Beleg vor der Änderung (echter Host-Start, `schiffszahl_setzen`, Fenster 48 h): bestätigt bei 1 von 5 Messpunkten ergibt Vergleich 9 („ohne Prognose“), Ablage mit 1 Messpunkt und Art 0. Bestätigt bei 5 von 5 Messpunkten vergleicht der Nachweis auch ohne die Bindung. Nach der Änderung haben beide Fälle 5 Messpunkte, Art 10 und einen Vergleich.
- Browser-Beleg (Web-Bau, Chromium mit Software-WebGL, 390 × 844; Schiffszahl Hamburg–Rotterdam von 1 auf 0, sofort bestätigt, 150 s offen gelassen, dann mit einer um 49 h vorgestellten Uhr neu geladen; je ein Lauf): Ohne die Bindung steht auf der Ergebniskarte „ohne Prognose“, die gesicherte Ablage hat 1 Messpunkt und Art 0 (`production/qa/evidence/prognose-023-vorher.png`). Mit der Bindung steht dort „wie prognostiziert“, die Ablage hat 5 Messpunkte, Art 10, „eigener Nachweis“ und „vollständig“ (`production/qa/evidence/prognose-023-nachher.png`). Beide Läufe sind eigene Welten, die TEU-Zahlen sind deshalb nicht vergleichbar.
- Grenze: Der Abschluss rechnet nur, solange die App offen ist. Wird sie vorher geschlossen, bleibt es bei „ohne Prognose“; im Test-Browser reichten etwa 25 s nach dem Bestätigen nicht (4 von 5 Messpunkten), 150 s reichten. Dauer auf einem echten Gerät und Wirkung auf die Bildzeit: nicht gemessen.
2690 Fälle in 13 Testordnern, 0 Fehler, 1 nicht bestanden: die Zeitmessung `test_ac51_nachholen_48h_echter_kern_unter_budget_mit_tempo_ueber_eins` (2,10 s statt höchstens 2,00 s) auf einem voll belegten Rechner. Gegenprobe im Wechsel, je vier Läufe: ohne diese Änderung 0,64 bis 4,05 s, mit ihr 0,62 bis 3,95 s; der Ausreißer kommt von der Last. Keine volle Suite
