# Story 023: Ablauf der Eröffnung

> **Epic**: Einstieg
> **Status**: In Review
> **Layer**: Presentation
> **Type**: Logic
> **Estimate**: M
> **Manifest Version**: 2026-12-21
> **Last Updated**: 2026-12-24 (gebaut, In Review)

## Context

**GDD**: `design/gdd/einstieg.md` (Regeln 5, 7 und 8; AC-7, AC-8, AC-17, AC-31)
**UX**: `design/ux/einstieg.md` (Tabelle „Titel und Texte der Szenen und Schritte“; EI-UX-AC-6, -33)
**Requirement**: `TR-einstieg-007`; `TR-einstieg-013`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Die Szenen E1 bis E5 als Ablauf ohne Bild: Folge, Dauer, Texte, Werte und die Rufe an die Karte, geprüft mit Fakes. (Entscheidung des Nutzers 2026-12-24, neuer Einstieg)

**ADR Governing Implementation**:
ADR-0007: Darstellung, Lesesichten, Ereignisstrom. Darstellung liest je Bild einen Snapshot über Lesesichten (§2); Einstieg hält nie `KommandoPort`; die Eingabe sperrt die zentrale `EingabeSperre` (§7). (Version 2026-12-24)

**Engine**: Godot 4.7.2 | **Risk**: LOW

---

## Acceptance Criteria

- [ ] **AC-1 Folge (GDD AC-7).** Aus Kasse 10 000 000 und Hauptbuch-Erlös 630 000 entstehen E1 bis E4 mit den Werten aus GDD AC-7. E2 endet nach 3 400 ms, E3 nach weiteren 9 000 ms, E1 und E4 warten auf den Tipp. Im Tab mit Speicher folgt E5. Ändert sich die Kasse währenddessen, bleiben die gezeigten Werte.
- [ ] **AC-2 Überspringen (GDD AC-8, EI-UX-AC-33).** „Überspringen“ gibt es nur in E2 und E3; es führt im nächsten Bild ins Schlussbild von E4, und `teil1_fertig` bleibt false. Erst „Weiter ›“ in E4 (App) oder „Los geht’s“ in E5 (Tab) meldet das Ende.
- [ ] **AC-3 Ohne Erlös (GDD AC-31).** Eine Kasse von 9 950 000 erscheint als 99 500. Ist der Erlös der laufenden Periode 0, fehlt das „+“ in den Werten der Kopfzeile, E4 trägt den Ersatztext, und der Ruf „Erlös zeigen“ nennt weiter den Hauptbuch-Betrag.
- [ ] **AC-4 Rufe (GDD AC-17).** `FAKE_KARTE` erhält Beginn, gezeigte Zeit, Umschlag, Erlös und Ende in dieser Reihenfolge; „Umschlag“ nennt 120 TEU aus den abgelieferten TEU, auch wenn `ladung_teu` im Fake einen anderen Wert hat; die gezeigte Zeit läuft nie rückwärts und folgt GDD Formulas `eroeffnung_zeit`. Fehlt ein Hafen-Rechteck, laufen Texte und Knöpfe gleich.

---

## Implementation Notes

- Neue Klasse neben `einstieg_teil1.gd`; die alte bleibt bis Story 029 im Spiel und fällt dort weg.
- Dauern kommen aus den Regeldaten (GDD Tuning Knobs), die Zeit kommt als `delta` herein, nie aus der Uhr.
- Betrag und Kasse nur aus der Lesesicht lesen, nie rechnen oder fest eintragen.
- **Gebaut 2026-12-24:** Texte und Dauern stehen zusammen im Objekt `eroeffnung` von `einstieg_texte.json`, weil sie reine Darstellung sind (GDD Tuning Knobs, Klasse B). `eroeffnung_anschluss.gd` ist die Naht für 029: Der Host liest dort die Lesesichten einmal und setzt die Rufe an die Karte um (karte/034). `bereit_zeigen` setzt das Schiff vor der Kamerafahrt, `beginnen` startet sie.
- Zeigt der erste Snapshot keine abgeschlossene erste Fahrt, entfällt die Eröffnung (GDD Edge Cases); das prüft `beginnen`.

---

## Out of Scope

- Bild der Fahrt (karte/034), Kopfzeile (024), Einbau im Host (029), Rückblick (033)

---

## Files

- `src/anzeige/einstieg/eroeffnung.gd`, `eroeffnung_anschluss.gd`, `eroeffnung_werte.gd`, `assets/data/darstellung/einstieg_texte.json`
- `tests/unit/einstieg/einstieg_eroeffnung_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- `tests/unit/einstieg/einstieg_eroeffnung_test.gd` — must exist and pass

**Status**: [x] `tests/unit/einstieg/einstieg_eroeffnung_test.gd`: 21 Tests bestehen (2026-12-24)

---

## Dependencies

- Depends on: None
- Unlocks: `production/epics/einstieg/story-029-eroeffnung-im-spiel.md`
