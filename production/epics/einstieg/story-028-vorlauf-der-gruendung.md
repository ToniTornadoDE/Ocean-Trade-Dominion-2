# Story 028: Erste Fahrt und Besuchsgrenzen nach dem Vorlauf

> **Epic**: Einstieg
> **Status**: Blocked — BLOCKED: wartet auf die sechs Stories zum Vorlauf unter Dependencies und auf `adr-vorschlag-a.md` und `adr-vorschlag-c.md` (Notizordner des Koordinators, 2026-12-24), Freigabe durch den Nutzer
> **Layer**: Presentation
> **Type**: Integration
> **Estimate**: M
> **Manifest Version**: 2026-12-21
> **Last Updated**: 2026-12-24 (angelegt)

## Context

**GDD**: `design/gdd/einstieg.md` (Regel 4; Nachzug N10; AC-4, AC-30)
**UX**: `design/ux/einstieg.md` (Flow)
**Requirement**: `TR-einstieg-007`; Vorlauf: keine TR-ID; Nachtrag im Register steht aus (EPIC.md, Untraced Requirements)
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Den Vorlauf selbst bauen Simulationskern, Investitionen und die übrigen Fachsysteme. Diese Story prüft sein Ergebnis im Zusammenspiel und setzt die Besuchsgrenzen des Logbuchs auf den Live-Moment. (Entscheidung des Nutzers 2026-12-24, neuer Einstieg)

**ADR Governing Implementation**:
ADR-0001: Simulationskern. Der Host orchestriert die Gründung; der Kern baut den Startzustand, der Spielstand schreibt ihn (Entscheidung 7). (Version 2026-12-13)
ADR-0002: Spielstand und Speicher-Port. Eigene Abschnitte `einstieg` und `logbuch` liegen außerhalb der Simulationsprüfsumme (§15); bei L10 wird nichts geschrieben (§17). (Version 2026-12-23)

**Engine**: Godot 4.7.2 | **Risk**: MEDIUM

---

## Acceptance Criteria

- [ ] **AC-1 Erste Fahrt (GDD AC-30).** Nach Live ist die Spielzeit der Gründungszeitpunkt, das Startschiff liegt in Rotterdam am Kai, 120 TEU sind abgeliefert, und der Kern hat kein Spielerkommando erhalten.
- [ ] **AC-2 Reihenfolge (GDD AC-4).** Vor Live erscheint keine Szene und kein Zeichen des Aufholens; bis dahin steht das Bild der Gründung. Danach beginnt der Einstieg.
- [ ] **AC-3 Nicht „neu“ (`design/gdd/zeitraffer-rueckkehr-logbuch.md`, AC-2 und AC-40).** Der Vorlauf löst weder Lauf noch Rückkehr-Ansicht aus, und nach 14 h Abwesenheit enthält „Neu“ weder die erste Ankunft noch einen Stichtag aus dem Vorlauf.
- [ ] **AC-4 Neustart im Vorlauf (Zeitraffer AC-2).** Schließt das Spiel im Vorlauf, vor oder nach einer Sicherung mitten darin, und startet 2 h später, erscheinen weder Lauf noch Rückkehr-Ansicht.

---

## Implementation Notes

- Ein geladener Stand mit Spielzeit kleiner als Gründungszeit plus `vorlauf_s` war nie Live: wie eine neue Welt behandeln, ohne Lauf und Rückkehr-Ansicht (`design/gdd/zeitraffer-rueckkehr-logbuch.md`, Regel 1). Das Fenster schließt der Platz am Ende des Vorlaufs (`design/gdd/spielstand.md`, AC-46).
- Besuchsgrenzen und Kassenstände am Ende des Vorlaufs setzen, bevor der Platz dort geschrieben wird; in früheren Plätzen stehen sie noch nicht.

---

## Out of Scope

- Rechnen des Vorlaufs, Startladung, KI-Uhr, Gründungszeit im Platz (Stories unter Dependencies)
- Bild und Texte (029)

---

## Files

- `src/host/host_gruendung.gd`, dazu die Stelle im Host, die den Abschnitt `logbuch` einer neuen Welt anlegt
- `tests/integration/host/host_gruendung_vorlauf_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- `tests/integration/host/host_gruendung_vorlauf_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/fracht/story-033-startladung.md`, `production/epics/investitionen/story-018-startladung-und-vorlauf.md`, `production/epics/ki/story-019-erster-zug-nach-dem-vorlauf.md`, `production/epics/schiffe/story-037-startschiff-legt-beladen-ab.md`, `production/epics/simulationskern/story-079-vorlauf-der-gruendung.md`, `production/epics/spielstand/story-055-gruendungszeit-mit-vorlauf.md`
- Unlocks: `production/epics/einstieg/story-029-eroeffnung-im-spiel.md`
