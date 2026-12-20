# Story 019: Zustände Gesehen und Im Logbuch

> **Epic**: Nachweis
> **Status**: Blocked — BLOCKED: Für die Übergänge Bereit → Gesehen (Auslöser der Folge auf der Karte) und Gesehen → Im Logbuch (Ende des Besuchs) legt keine ADR einen Weg zum Nachweis fest. Die Darstellung schreibt nie (ADR-0007, ADR-0005 §7), und `NachweisPort` meldet kein Besuchsende. Entscheidung durch technical-director nötig (`/architecture-decision`, Nachtrag zu ADR-0006 §3 oder ADR-0007)
> **Layer**: Feature
> **Type**: Integration
> **Estimate**: M (etwa 1 Tag, nach der Entscheidung)
> **Manifest Version**: 2026-12-19
> **Last Updated**: 2026-12-20 (angelegt mit /create-stories, Review lean)

## Context

**GDD**: `design/gdd/nachweis.md` (States and Transitions, Zeilen Bereit, Gesehen, Im Logbuch; AC-38 Teil Gesehen und Im Logbuch, AC-56)
**Requirement**: `TR-nachweis-006` (Zustandsautomat je Eintrag)
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Bereit wird Gesehen im Auslöser der Folge (Visual/Audio, „Schließen der Striche“, Schritt 0), auch wenn die Folge ohne Animation endet; Gesehen wird Im Logbuch, wenn der Besuch endet. Den Auslöser kennt nur die Darstellung (Karte), das Besuchsende nur der Kern (`Besuch`). Der Einstieg wartet heute schon auf den Wechsel nach Gesehen (`Teil2Bedingung.nachweis_gesehen`, einstieg/009), ohne dass ein Weg dafür besteht.

**ADR Governing Implementation**: ADR-0006: Prognose- und Nachweis-Pipeline (§3 Aufrufweg); ADR-0007: Darstellung (Lesesichten als einziger Leseweg, kein Schreiben); ADR-0005: Fachsystem-Modulvertrag (§7 Zeilen Karte, Zeitraffer/Logbuch)
**ADR Decision Summary**: Der Kern ruft den Nachweis nur über die zehn Methoden von `NachweisPort`; keine davon meldet Besuchsende oder Auslöser der Folge. Die Darstellung liest nur über `LesesichtPort` und schreibt nicht.
**ADR Version**: 2026-12-11 (ADR-0006); 2026-12-11 (ADR-0007); 2026-12-11 (ADR-0005)

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Keine Engine-API nach dem Stichtag.

**Control Manifest Rules (Feature / Presentation)**:
- Forbidden: Die Darstellung schreibt nie in Kernzustand oder Verwaltungsdaten (ADR-0007).

---

## Acceptance Criteria

*Aus `design/gdd/nachweis.md` (AC-38, AC-56), auf die Nachweis-Seite zugeschnitten:*

- [ ] **AC-1 Gesehen (GDD AC-56, erster Teil).** GIVEN ein Nachweis auf Bereit, WHEN die App geöffnet wird und die Folge beginnt (Schritt 0), THEN ist er Gesehen und meldet die Kerbe, bis der Besuch endet (Pause ≥ `besuch_pause_s`). Endet die Folge ohne Animation (reduzierte Bewegung, Bahn außerhalb, keine Bahn), ist er im selben Bild Gesehen.
- [ ] **AC-2 Im Logbuch (GDD AC-56, zweiter Teil; AC-38 Rest).** WHEN der nächste Besuch beginnt, THEN ist der Eintrag Im Logbuch, und die Lesesicht meldet keine Kerbe mehr. Mit Story 018 durchläuft ein Eintrag alle sieben Zustände in der Reihenfolge von GDD AC-38.
- [ ] **AC-3 Fertig im Besuch (GDD AC-56, dritter Teil).** GIVEN ein Fenster wird während eines Besuchs fertig und die Karte ist frei, THEN ist der Nachweis sofort Gesehen; ist ein Panel offen, bleibt er Bereit, bis es schließt und die Folge beginnt.

---

## Implementation Notes

- Der Auslöser der Folge und „Karte frei“ gehören dem Presentation-Epic Karte und Netzdarstellung (noch ohne Epic); diese Story baut nur die Nachweis-Seite, sobald der Weg entschieden ist.
- Nach der Entscheidung die Abhängigkeit zum Einstieg prüfen: `Teil2Bedingung.nachweis_gesehen` erwartet genau einen Aufruf je Wechsel.

---

## Out of Scope

- Schließ-Folge auf der Karte und GDD AC-74 (Presentation).

---

## Files

- `src/systeme/nachweis/nachweis_zustand.gd`
- je nach Entscheidung `src/kern/ports/nachweis_port.gd` oder ein neuer Weg im Host
- `tests/integration/nachweis/nachweis_gesehen_logbuch_test.gd` (neu)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/nachweis/nachweis_gesehen_logbuch_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/nachweis/story-018-zustandsautomat-und-fenster-halten.md`
- Unlocks: None
