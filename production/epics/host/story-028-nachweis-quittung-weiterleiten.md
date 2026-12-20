# Story 028: Host leitet `nachweis_folge_begonnen` weiter und bindet `gesehen` an den Einstieg

> **Epic**: Host
> **Status**: Ready
> **Layer**: Foundation
> **Type**: Integration
> **Estimate**: S (etwa ein halber Tag)
> **Manifest Version**: 2026-12-19 (ADR-0015 vom 2026-12-20 ist jünger als dieses Manifest; das Control Manifest ist noch nicht erneuert, die Regeln unten stammen deshalb direkt aus ADR-0015)
> **Last Updated**: 2026-12-20 (angelegt nach ADR-0015, Migration Plan Schritt 5)

## Context

**GDD**: `design/gdd/nachweis.md` (States and Transitions, Bereit → Gesehen; AC-56), `design/gdd/einstieg.md` (Regel 9)
**Requirement**: `TR-nachweis-006` (Zustandsautomat je Eintrag)
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Nach ADR-0015 Lücke 3 (Option 3c) meldet die Karte den Beginn der Schließ-Folge dem Host mit `nachweis_folge_begonnen(t_z)`, und der Host gibt die Meldung im selben Bild an `Nachweis.folge_begonnen(t_z)` weiter. Der Nachweis meldet den Wechsel nach Gesehen genau einmal über sein Signal `gesehen(t_z)`, das der Host an `Teil2Bedingung.nachweis_gesehen()` (einstieg/009) bindet. Diese Story baut nur die Host-Seite und prüft sie gegen ein Nachweis-Double; `folge_begonnen` und das Signal selbst baut nachweis/019.

**ADR Governing Implementation**: ADR-0015: Schnittstellen des Nachweises (Lücke 3 = 3c, Schnittstelle „Darstellung → Host“); ADR-0007: Darstellung (§2, Key Interfaces „Darstellung → Host“ mit Nachtrag 2026-12-20)
**ADR Decision Summary**: `Host.nachweis_folge_begonnen(t_z)` ist die einzige Meldung der Karte an den Nachweis (abgeschlossene Liste). Die Meldung wirkt nur auf Verwaltungsdaten des Nachweises, nicht auf Kernzustand oder Prüfsumme. Die Darstellung hält keine Referenz auf den Nachweis.
**ADR Version**: 2026-12-20 (ADR-0015); 2026-12-20 (Nachtrag in ADR-0007)

**Engine**: Godot 4.7.2 | **Risk**: LOW
**Engine Notes**: Signalbindung im Host (`Node`); keine Engine-API nach dem Stichtag.

**Control Manifest Rules (Foundation / Presentation, aus ADR-0015 bis zur Erneuerung des Manifests)**:
- Required: Die Darstellung erreicht den Nachweis nur über `Host.nachweis_folge_begonnen`.
- Forbidden: Die Darstellung hält keine Referenz auf den Nachweis.

---

## Acceptance Criteria

- [ ] **AC-1 Weiterleitung.** GIVEN ein angemeldetes Nachweis-Double mit `folge_begonnen(t_z) -> bool` und Signal `gesehen(t_z)`, WHEN `Host.nachweis_folge_begonnen(7200)` gerufen wird, THEN ruft der Host im selben Aufruf genau einmal `folge_begonnen(7200)` am Double.
- [ ] **AC-2 Bindung an den Einstieg.** GIVEN das Double sendet `gesehen(7200)` einmal, THEN ruft der Host genau einmal `Teil2Bedingung.nachweis_gesehen()`. Sendet das Double nichts (zweite Meldung für dasselbe Fenster, unbekannte `t_z`), kommt kein Aufruf.
- [ ] **AC-3 Ohne Nachweis.** Ohne angemeldeten Nachweis bleibt `Host.nachweis_folge_begonnen(t_z)` ohne Wirkung und ohne Fehlerzählung.
- [ ] **AC-4 Keine Wirkung auf den Kern.** `zustand_pruefsumme` und die Fehlerzähler sind vor und nach einer Weiterleitung gleich.
- [ ] **AC-5 Keine Referenz der Darstellung.** Der Architektur-Scan (ADR-0007 §2) prüft, dass keine Datei unter `src/anzeige/` den Nachweis (`src/systeme/nachweis/`) referenziert.

---

## Implementation Notes

- Vorbild ist `gruendung_bestaetigen` (ADR-0007 Key Interfaces „Darstellung → Host“).
- Der Aufrufer auf der Karte gehört dem Presentation-Epic Karte und Netzdarstellung (noch ohne Epic) und ist nicht Teil dieser Story.
- Die Bindung entsteht dort, wo der Host den Nachweis anmeldet (nachweis/003) und `Teil2Bedingung` hält (einstieg/009).

---

## Out of Scope

- nachweis/019: `Nachweis.folge_begonnen`, Signal `gesehen` und Zustandswechsel.
- Schließ-Folge auf der Karte (Presentation).

---

## Files

- `src/host/host.gd`
- `tests/unit/host/host_nachweis_quittung_test.gd` (neu)
- Architektur-Scan der Darstellung (bestehender Scan-Test, erweitert)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/unit/host/host_nachweis_quittung_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/nachweis/story-003-modulhuelle-port-und-anmeldung.md`, `production/epics/einstieg/story-009-startbedingung-teil-2.md`
- Unlocks: `production/epics/nachweis/story-019-gesehen-und-im-logbuch.md`
