# Story 012: Kommando `kredit_tilgen`

> **Epic**: Wirtschaft und Abrechnung
> **Status**: Complete
> **Layer**: Core
> **Type**: Logic
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-14

## Context

**GDD**: `design/gdd/wirtschaft-und-abrechnung.md` (Core Rule 8; Kommandotabelle; AC-18, AC-19)
**Requirement**: `TR-wirtschaft-006`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

`kredit_tilgen(betrag)` senkt `kasse` und `schuld` sofort um `betrag`. Die Prüfkette lehnt in dieser Reihenfolge ab: `betrag_ungueltig`, `keine_schuld`, `schuld_kleiner` (Betrag größer als `schuld`), `kasse_reicht_nicht` (`kasse` < `betrag`). Die Wirkung bucht in die Zeile `tilgung` der laufenden Periode; automatische Tilgung am Stichtag geht in dieselbe Zeile (Story 015). Die KI gibt dieses Kommando nie, nutzt aber dieselben Regeln.

**ADR Governing Implementation**: ADR-0005: Fachsystem-Modulvertrag (§4 Kommandos, §7 Sender)
**ADR Decision Summary**: Jede Kommandoart gehört genau einem besitzenden System; Spieler und KI nutzen dieselbe Schnittstelle; Wirtschaft besitzt die Kommandoarten, sendet aber nie.
**ADR Version**: ADR-0005 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Kommandoart als Name, nicht als Nummer (Befund K1).

**Control Manifest Rules (this layer)**:
- Required: Prüfreihenfolge der GDD-Tabelle; ein Test je Grund und ein Fall mit zwei Verstößen
- Forbidden: Wirtschaft sendet nie ein Kommando
- Guardrail: Eine Ablehnung ändert Log, P und E nicht

---

## Acceptance Criteria

*Aus `design/gdd/wirtschaft-und-abrechnung.md`:*

- [x] **AC-18** GIVEN (schuld, kasse, betrag) = (1 000 000, 10 000 000, 1 000 000), (0, 10 000 000, 0), (0, 10 000 000, 100), (1 000 000, 500 000, 2 000 000), (1 000 000, 500 000, 600 000), (200 000, −100 000, 100 000), WHEN `kredit_tilgen` geprüft wird, THEN sind die Ergebnisse angenommen (danach `kasse` 9 000 000 und `schuld` 0), `betrag_ungueltig`, `keine_schuld`, `schuld_kleiner`, `kasse_reicht_nicht` und `kasse_reicht_nicht` (Dispo); bei mehreren Fehlern gilt der zuerst genannte Grund; jede Ablehnung lässt Log, P und E unverändert.
- [x] **AC-19** GIVEN Spieler (Besitzer 1) und KI (Besitzer 2) mit gleichem Zustand, WHEN beide dieselben Kommandos aus AC-17 und AC-18 geben, THEN sind Ergebnisse und Kontowerte gleich.

---

## Implementation Notes

- Wirkung: `kasse` und `schuld` sinken um `betrag`, die Zeile `tilgung` der Periode steigt (eine Zeile je Periode und Art).
- Die Prüfkette ist reine Funktion des Kontos; keine Weltdaten, keine Lesesicht.
- Dass die KI nie `kredit_tilgen` sendet, ist Sache des Epics `ki`; Wirtschaft unterscheidet im Kommando nicht nach Sender.

---

## Out of Scope

- Story 015: automatische Tilgung und die gemeinsame Zeile (AC-24)
- Presentation-Epic: Tilgen-Sheet (AC-50, AC-53)

---

## Files

- `src/systeme/wirtschaft/wirtschaft.gd` (Prüfung und Wirkung `kredit_tilgen`)
- `tests/unit/wirtschaft/wirtschaft_kredit_tilgen_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/wirtschaft/wirtschaft_kredit_tilgen_test.gd` — must exist and pass

**Status**: [x] `tests/unit/wirtschaft/wirtschaft_kredit_tilgen_test.gd` angelegt, 7 Tests grün

---

## Dependencies

- Depends on: `production/epics/wirtschaft/story-011-kredit-aufnehmen.md`
- Unlocks: `production/epics/wirtschaft/story-013-pruefketten-wirkungsfrei-und-log-mit-namen.md`, `production/epics/wirtschaft/story-015-stichtag-hauptbuch-und-neue-periode.md`

---

## Completion Notes

- Umgesetzt: `GRUND_KEINE_SCHULD`, `GRUND_SCHULD_KLEINER`, `FEHLER_TILGUNG`, `_kredit_tilgen_grund`, `_kredit_tilgen_anwenden` in `wirtschaft.gd`; `kommando_pruefen` und `kommando_anwenden` leiten `kredit_tilgen` dorthin.
- Entscheidung: `kein_konto` steht in der Kette nach `betrag_ungueltig` und vor `keine_schuld` (wie bei `kredit_aufnehmen`); das GDD nennt es für `kredit_tilgen` nicht. Ohne Konto ist die Kette sonst nicht definiert.
- Nutzdaten ohne Ganzzahl-Betrag gelten als `betrag_ungueltig` (wie bei Story 011).
- Offen: Gesamtsuite grün mit kern.gd aus HEAD bestätigen, dann Complete. Gesamtsuite: Exit 100 durch fremde Suiten (spielstand_import_pruefen, spielstand_ersetzen_scheitert, spielstand_kern_laden, liniennetz_kommandos_am_kern); alle Wirtschaft-Suiten grün. Prüfung gegen `kern.gd` aus HEAD nicht gelaufen.

*(Koordinator 2026-12-14: Status Complete. Alle Wirtschaft-Suiten sind grün; die roten Suiten der Gesamtsuite gehören den parallelen Bahnen spielstand/046 und liniennetz/012. Die Gesamtsuite läuft vor dem Push des Sprints erneut.)*
