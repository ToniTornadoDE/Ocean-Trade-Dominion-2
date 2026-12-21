# Story 007: Prognose-Steuerung und Prognose-Zeile

> **Epic**: Entscheidungs-Oberfläche
> **Status**: Complete
> **Layer**: Presentation
> **Type**: Logic
> **Estimate**: M
> **Manifest Version**: 2026-12-21
> **Last Updated**: 2026-12-21 (angelegt, `/create-stories entscheidung`)

## Context

**GDD**: `design/gdd/entscheidungs-oberflaeche.md` (Regeln 3, 14, 15, 16; AC-10, AC-19, AC-20); übernommen aus `design/gdd/prognose.md` AC-43 (Übertrag im Epic Prognose)
**Requirement**: `TR-oberflaeche-005`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Die Oberfläche liefert der Prognose höchstens drei Kandidaten und meldet Öffnen, Schließen, Wahl und „Katalog neu lesen“ über `PrognosePort`. Je Kandidat steht in Zeile 2 die Prognose als Wort, nie als Zahl.

**ADR Governing Implementation**: ADR-0006: Prognose- und Nachweis-Pipeline (§2)
**ADR Decision Summary**: `PrognosePort` im Kern mit `lauf_anfordern` und `lauf_verwerfen`, abgearbeitet zu Beginn des nächsten Bildes; ein Bestätigen ergibt genau einen neuen Lauf (Sonderfall EO Regel 15, 2026-12-11); die EO merkt sich die letzte Anforderungsnummer und zeigt keine ältere Prognose-Lesesicht.
**ADR Version**: 2026-12-11 (Nachtrag ADR-0015 vom 2026-12-20 ändert §2 für die EO nicht)

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Messing-Strichmuster als Dekoration für AccessKit; Screenreader liest nur die Zeile (Prognose AC-43).

**Control Manifest Rules (this layer)**:
- Required: Nur die EO hält `PrognosePort`; Anforderungsnummer merken, kleinere Lesesichten nicht anzeigen.
- Forbidden: Zahlen, Beträge oder Prozent in der Prognose-Zeile.
- Guardrail: Wörter als Sprachschlüssel aus den Daten.

---

## Acceptance Criteria

- [x] **AC-10** (Regel 3) **GIVEN** `FAKE_LS` mit einem Brennpunkt, dessen Katalog 4 annehmbare Maßnahmen liefert, **WHEN** das Brennpunkt-Sheet öffnet, **THEN** zeigt es genau 3 Maßnahmen-Felder in Lieferreihenfolge. Kein Screen aus Regel 8 zeigt mehr als 3 Maßnahmen-Felder.
- [x] **AC-19** (Regeln 14, 15) **GIVEN** `BM_R` mit `Stufen-Double`, **WHEN** das Sheet öffnet, dann ein Snapshot mit gleichem Katalog und danach ein Snapshot mit geändertem Ziel einer Maßnahme eintrifft, **THEN** protokolliert der Double genau 2 Läufe (Öffnen, zweiter Snapshot) und einmal „Katalog neu lesen“. Öffnet das Hafen-Panel als Ebene 2, ist der Lauf verworfen; nach „‹ Zurück“ startet ein dritter.
- [x] **AC-20** (Regel 16) **GIVEN** der `Stufen-Double` gibt „Plus · groß · lohnt ab morgen“, „Minus · mittel“ und „kaum Wirkung“ vor, **WHEN** das Sheet von `BM_R` gezeichnet wird, **THEN** steht je Feld in Zeile 2 unter dem Maßnahmennamen genau dieser Text hinter einem Messing-Strichmuster, und kein Text im Sheet enthält eine Ziffer außer in Titel, Beleg und Maßnahmennamen. Liefert der Double 200 ms nichts, steht „wird gerechnet“. Ist eine Stufe vorläufig, endet die Zeile auf „ · vorläufig“ (L1). Die Felder sind auf `EO_REF` 60 dp, auf `EO_SE` und `EO_KLEIN` 80 dp hoch (`zeile_h`), und die Höhe ändert sich nicht, wenn die Stufen nachreifen (K10). Ein Maßnahmenname, der nicht in Zeile 1 passt, macht alle Felder des Sheets 80 dp hoch und wird nicht gekürzt (K11).
- [x] **Prognose AC-43** (UI) **GIVEN** die Messpunkte 3 600 / 14 400 / 43 200 / 86 400 / 172 800 als `lohnt_ab`, **WHEN** die Zeile gebaut wird, **THEN** lauten die Wortformen „lohnt sofort“ / „lohnt bald“ / „lohnt ab einem halben Tag“ / „lohnt ab morgen“ / „lohnt ab übermorgen“. Die Zustände Reift, Rechnet und Fork-Ablehnung zeigen „vorläufig“, „wird gerechnet“ (ohne Spinner) und „keine Prognose“. Alle Wörter kommen als Sprachschlüssel aus den Daten, und der Screenreader liest die Zeile vor, während das Muster als Dekoration gilt.

---

## Implementation Notes

- Kandidaten: nicht gesperrte Maßnahmen in Anzeigereihenfolge, höchstens 3 (Regel 14); Grundsätze-Blatt, Linien-Panel und „Nach dem Schiffskauf“ liefern je 1 Kandidaten bei Wahl.
- Lauf verwerfen beim Schließen und Überdecken (Ebene 2 darüber); Neustart nur bei geänderter gefilterter Kandidatenliste, nach dem Bestätigen (Prognose startet selbst) und beim erneuten Öffnen.
- Wortformen der Zeile gehören der Prognose (Sprachschlüssel); die Oberfläche setzt sie nur zusammen.
- Den Screenreader-Teil von Prognose AC-43 prüft Story 023 im Web-Build; hier nur die Zuordnung als Dekoration.

---

## Out of Scope

- Story 008: „wird gerechnet“ ab 150 ms nach dem Bestätigen (Brennpunkte AC-36)
- Story 025: Screenshot der Prognose-Zeile (Prognose AC-42)

---

## Files

- `src/anzeige/oberflaeche/prognose_steuerung.gd`
- `src/anzeige/oberflaeche/prognose_zeile.gd`
- `assets/data/darstellung/prognose_zeile.json`
- `tests/unit/entscheidungs_oberflaeche/prognose_steuerung_test.gd`
- `tests/unit/entscheidungs_oberflaeche/prognose_zeile_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: die beiden Testdateien oben, grün.

**Status**: [x] Created, grün (2026-12-21)

---

## Dependencies

- Depends on: `production/epics/entscheidung/story-005-pruefen-waehlen-senden-warten.md`
- Unlocks: `production/epics/entscheidung/story-008-brennpunktliste-und-sonderlagen.md`, `production/epics/entscheidung/story-015-grundsaetze-blatt.md`, `production/epics/entscheidung/story-017-linien-panel.md`


## Completion Notes
**Completed**: 2026-12-21
**Criteria**: 4/4 (AC-10, AC-19, AC-20, Prognose AC-43; dazu TR-oberflaeche-005)
**Deviations**: ADVISORY: Noch nicht in `oberflaeche.gd` eingehängt (Einhängepunkte im Code). Feldhöhe 60/80 dp nur mit eingesetztem Messer geprüft, nicht mit der echten Schrift (Story 023). Lücke: `KommandoWeg.snapshot(id)` nimmt keinen neuen Katalog; Neu-Lesen ohne Wahlverlust fehlt (Nachzug bei Story 008/011). Screenreader-Teil von AC-43 im Web-Build (Story 023).
**Test Evidence**: `prognose_steuerung_test.gd` und `prognose_zeile_test.gd`, 19 Tests grün; EO-Gesamtlauf 160 Tests grün (2026-12-21)
**Reviewed by**: self (Orchestrator), Bericht und Testlauf geprüft; keine unabhängige Code-Review

## Calls beyond the design
- Wertedatei `prognose_zeile.json` (`zeile_h` 60, `zeile_zuwachs` 20, `rechnet_ab_ms` 150) mit den Wörtern; eigene Schlüssel `prognose.stufe.*`, `prognose.trenner`, `prognose.vorlaeufig`, `prognose.wird_gerechnet`, `prognose.keine` · kept 2026-12-21 (Empfehlung übernommen, Auftrag des Koordinators)
- Vor `rechnet_ab_ms` bleibt Zeile 2 leer · kept 2026-12-21 (Empfehlung übernommen, Auftrag des Koordinators)
- Messing-Muster nur vor einer Stufe · kept 2026-12-21 (Empfehlung übernommen, Auftrag des Koordinators)
- „lohnt ab …“ nur bei Plus-Stufen für die längste Zeile (K10) · kept 2026-12-21 (Empfehlung übernommen, Auftrag des Koordinators)
- Listen gleich, wenn je Position `art` und `nutzdaten` gleich · kept 2026-12-21 (Empfehlung übernommen, Auftrag des Koordinators)
- Lesesicht gilt ab Nummer ≥ letzter Anforderung · kept 2026-12-21 (Empfehlung übernommen, Auftrag des Koordinators)
- Leere Kandidatenliste verwirft den Lauf mit `&"schliessen"` · kept 2026-12-21 (Empfehlung übernommen, Auftrag des Koordinators)
- Snapshots bei offener Ebene 2 ignoriert, „‹ Zurück“ liest neu · kept 2026-12-21 (Empfehlung übernommen, Auftrag des Koordinators)


## Wortlaut-Prüfung 2026-12-21
- prognose_zeile.json: alle GDD-fest außer `stufe.minus` (vorläufig). Vorläufige Wortlaute sind Vorschläge, bis GDD oder UX sie festlegen (Prüfung durch writer-Subagent, kein Widerspruch zum GDD).
