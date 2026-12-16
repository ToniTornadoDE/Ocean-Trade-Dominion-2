# Story 001: Hauptszene startet die Fachsysteme

> **Epic**: Einstieg
> **Status**: Ready
> **Layer**: Presentation
> **Type**: Integration
> **Estimate**: M (etwa 1 Tag)
> **Manifest Version**: 2026-12-16
> **Last Updated**: 2026-12-16 (angelegt durch producer, S21-A1, `/create-stories einstieg`; Befunde B2, B23, B32)

## Context

**GDD**: `design/gdd/einstieg.md` (Overview: „Technisch ist er die Ablaufsteuerung beim Start“; Regel 1)
**Requirement**: `TR-einstieg-???` — kein Registry-Eintrag deckt den Produktionsaufrufer des Spielstarts; nächstliegend TR-einstieg-002. Grundlage sind die Befunde B2, B23 (`production/sprints/sprint-019.md`) und B32 (`production/sprints/sprint-020.md`).
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Heute setzt kein Produktionscode `Host.Eingaben.systeme_starten` (`src/host/host.gd`, Vorgabe `false`, Doc-Kommentar „bis der Einstieg es setzt“). Die Hauptszene `src/host/host.tscn` bindet nur `host.gd` ein, und niemand ruft `Host.starten`. Nur `tests/integration/host/host_spielstart_test.gd` setzt den Schalter. Damit startet das ausgelieferte Spiel keine Fachsysteme (B2), und der Startweg `Startweg.vor_start` und `nach_start` läuft im Spiel nie (B23, `fracht/029` AC-B2). Der Test `HostSysteme.bauen` gegen den echten Kern fehlt (B32).

**ADR Governing Implementation**: ADR-0003 §2 (Host als Wurzel der Hauptszene, Reihenfolge des Baus); ADR-0005 §1 (Systemordnung); ADR-0008 (Integrationstest headless)
**ADR Decision Summary**: Ein einziger Knoten `Host` ist die Wurzel der Hauptszene, besitzt die Hauptschleife und ist der einzige Code mit Zugriff auf `OS`, `Time`, `Engine` und `JavaScriptBridge`. Er erzeugt Regeldaten, Spielstand-Adapter und Kern und injiziert Uhr und Scheiben. Mit `systeme_starten` baut `HostSysteme.bauen` je Stelle der `Kern.SYSTEMORDNUNG` ein System, und `HostStart.starten` meldet an, ruft `Kern.starten` und den Startweg.
**ADR Version**: 2026-12-14 (ADR-0003, Last Verified); 2026-12-11 (ADR-0005); 2026-12-07 (ADR-0008)

**Engine**: Godot 4.7.2 | **Risk**: MEDIUM
**Engine Notes**: Lesen der Regeldaten aus `res://` über `FileAccess` (Rückgabetypen seit 4.4 geändert, siehe `docs/engine-reference/godot/`). Kein Post-Cutoff-API im Startpfad; headless prüfbar.

---

## Acceptance Criteria

- [ ] **AC-1 Produktionsaufrufer.** Beim Laden der Hauptszene (`run/main_scene`) baut der Host die `Host.Eingaben` mit den Regeldaten-, Vorgaben-, Stellschrauben-, Darstellungs- und Hausfarben-Texten aus den Dateien unter `res://assets/data/`, setzt `systeme_starten = true` und ruft `Host.starten` genau einmal. Kein Code unter `src/` außer dieser Stelle setzt `systeme_starten`; der Doc-Kommentar in `host.gd` nennt die neue Stelle.
- [ ] **AC-2 Start über die Hauptszene (B2, B23).** Ein Integrationstest instanziiert `src/host/host.tscn` headless (FakeAdapter, Fake-Uhr) und belegt: Jede Stelle der `Kern.SYSTEMORDNUNG` ist angemeldet, `Kern.starten` lief, `Startweg.vor_start` und `nach_start` liefen je genau einmal, und E bleibt nach mindestens 10 Scheiben 0.
- [ ] **AC-3 Echter Kern (B32).** Ein Test ruft `HostSysteme.bauen` mit dem `LadeBefund` der echten Regeldaten und startet damit einen echten `Kern` (keinen Fake): `Kern.starten` nimmt alle Systeme an, und nach dem Start meldet kein System ein Ereignis vor der Laufzeit (insbesondere kein `wirtschaft_flotte_zeit`).
- [ ] **AC-4 Startfehler.** Sind die Regeldaten beschädigt (Klasse-A-Verstoß), baut die Hauptszene keine Systeme, ruft weder `Kern.starten` noch den Startweg, und `Host.startmeldung` trägt den Wortlaut „Spieldaten beschädigt“; der Speicher bleibt unberührt.

---

## Implementation Notes

- Empfohlener Ort: `Host._ready` (ADR-0003 §2: der Host ist der einzige Ort für Plattform und Dateizugriff). Ein Knoten des Einstiegs setzt den Schalter nicht selbst; der Einstieg liest später nur das Ergebnis (offene Frage im Epic-Bericht).
- Der Ladebeginn (`eigenabschnitt_anmelden`, `nachweis_anmelden`, `laden_beginnen`) gehört zu Story 002, nicht hierher.
- `tests/support/**` gehört in Sprint 21 Bahn E; braucht die Story einen Helfer, liegt er in der Testdatei selbst.
- host/027 und engpass/037 schreiben in Sprint 21 `src/host/host_start.gd`; diese Story nur nach ihnen und auf derselben Bahn.

---

## Out of Scope

- Ladebeginn und eigener Abschnitt `einstieg` (Story 002)
- Bildschirme (Stories 003 bis 005)
- API-Anmeldung von Ereignisse und Identität (B2, zweiter Teil: Backlog, solange kein Konsument)
- Kern-Invariante „kein Ereignis vor der Laufzeit“ als Prüfung im Kern (B32, technical-director, S21-A5)

---

## Files

- `src/host/host.gd` (`_ready`, Bau der `Eingaben` aus Dateien, Doc-Kommentar zu `systeme_starten`)
- `tests/integration/einstieg/einstieg_produktionsstart_test.gd` (neu)

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/einstieg/einstieg_produktionsstart_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Dependencies

- Depends on: `production/epics/host/story-026-spielstart-mit-echten-systemen-und-regeldaten.md` (Complete)
- Wartet in Sprint 21 auf: host/027 und engpass/037 (gleiche Bahn E, `src/host/**`), keine fachliche Abhängigkeit
- Unlocks: Stories 002, 003, 006
