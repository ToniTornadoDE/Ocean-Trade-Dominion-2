# Story 034: Abrechnungsbogen nach der Rückkehr mit echten Quellen

> **Epic**: Entscheidungs-Oberfläche
> **Status**: In Review
> **Layer**: Presentation
> **Type**: Integration
> **Estimate**: S
> **Manifest Version**: 2026-12-21
> **Last Updated**: 2026-12-23 (umgesetzt)

## Context

**GDD**: `design/gdd/entscheidungs-oberflaeche.md` (Regel 18, AC-22, AC-47); `design/gdd/zeitraffer-rueckkehr-logbuch.md` (Regel 18a); `design/gdd/wirtschaft-und-abrechnung.md` (UI Requirements, Saldo seit dem letzten Besuch)
**ADR Governing Implementation**: ADR-0007 §1, ADR-0013 Entscheidung 4 mit Nachtrag 2026-12-21. Keine ADR-Änderung.

**Engine**: Godot 4.7.2 | **Risk**: LOW

Der Host übergab der Folge leere Quellen für Stichtag und Nachweis und dem Bogen keinen Kassenstand der Besuchsgrenze. Der Bogen öffnete deshalb nie von selbst.

---

## Acceptance Criteria

- [x] Lag zwischen `neu_ab_s` (Besuchsgrenze) und jetzt ein Stichtag, öffnet nach „Ende der Rückkehr“ der Abrechnungsbogen mit „Weiter“; ohne Stichtag nicht (AC-22).
- [x] Der Bogen nennt den Saldo „seit dem letzten Besuch“ aus `kasse_neu_ab`; fehlt der Wert, entfällt die Angabe.
- [x] Nur ein Nachweis, der beim Ende der Rückkehr Bereit ist, hält die Folge auf. Ein Nachweis, der im selben Besuch schon Gesehen war, verzögert den Bogen nicht (Regel 18).
- [x] Öffnet der Spieler während des Wartens auf den Nachweis selbst eine Oberfläche, endet die Folge; der Bogen ersetzt sie nicht.

---

## Out of Scope

- „Bearbeitet“ in der Zahl offener Brennpunkte
- Systemgeste am Telefon (Story 019, web-plattform/006)

---

## Test Evidence

**Required evidence**: `tests/integration/host/host_oberflaeche_folge_test.gd`, `tests/integration/entscheidungs_oberflaeche/folge_nach_zeitraffer_test.gd`; Bild des Bogens nach der Rückkehr in `production/qa/evidence/`.

**Status**: [x] Erstellt 2026-12-23. Ohne die Besuchsgrenze im Host schlagen die Host-Fälle fehl. Bilder aus dem Web-Bau (Tipplauf `bogen`): `eo-bogen-rueckkehr-390-2026-12-23.png`, `eo-bogen-rueckkehr-320-2026-12-23.png`. Nicht am Telefon geprüft.

**Eigene Festlegung**: Dass die Folge endet, wenn der Spieler während des Wartens auf den Nachweis selbst eine Oberfläche öffnet, steht so nicht im GDD.

---

## Dependencies

- Depends on: `production/epics/entscheidung/story-010-folge-nach-dem-zeitraffer.md`, `production/epics/zeitraffer/story-008-besuchsgrenze-gesehen-bis-und-neu-ab.md`
- Unlocks: None
