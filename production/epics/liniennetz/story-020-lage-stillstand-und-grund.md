# Story 020: `lage`: Stillstand, `ohne_schiffe` und `lage_grund`

> **Epic**: Liniennetz und Takt
> **Status**: Ready
> **Layer**: Core
> **Type**: Logic
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: wird von /dev-story gesetzt

## Context

**GDD**: `design/gdd/liniennetz-und-takt.md` (Formulas `lage`, Output Range; Edge Cases „Abwesenheit, Pausen“, `letzte_abfahrt` in der Zukunft)
**Requirement**: `TR-liniennetz-008`, `TR-liniennetz-009`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Diese Story ergänzt Story 019 um die Stillstandsbedingung (`t_jetzt − letzte_abfahrt > 2 · takt_s`), den Vorrang von `ohne_schiffe`, den Wert `lage_grund` (`abstaende`, `stillstand`, `KEINE`) und die Wirkung eines Taktwechsels auf die Lage. `lage_grund` ist bei `hinkt` und `unterbesetzt` `abstaende`, wenn die Fenster- oder Frühurteil-Bedingung einer Richtung gilt, sonst `stillstand`; bei allen anderen Lagen `KEINE`.

**ADR Governing Implementation**: ADR-0005: Fachsystem-Modulvertrag (§3)
**ADR Decision Summary**: Lesesichten sind reine Funktionen; die Lage wird gelesen, nicht gespeichert, und ändert nie Zähler oder Fehlerzähler.
**ADR Version**: 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Stundenlauf des Tests (22 Tage) rechnet nur Ganzzahlen und braucht keine echte Zeit.

**Control Manifest Rules (this layer)**:
- Required: Reine Funktion; `t_jetzt` aus `laufzeit_s()`, nie `Time`
- Forbidden: `float`; Speichern der Lage im Abschnitt
- Guardrail: Eine in der Zukunft liegende `letzte_abfahrt` löst den Stillstand nie aus

---

## Acceptance Criteria

*Aus `design/gdd/liniennetz-und-takt.md`, auf diese Story zugeschnitten:*

- [ ] **AC-26** GIVEN `takt_s` 21600, volle Fenster im Soll, `letzte_abfahrt` 1794100000 und ein Schiff, WHEN `lage` bei `t_jetzt` 1794143200 beziehungsweise 1794143201 liest, THEN ist sie `im_takt` beziehungsweise `hinkt`; es genügt eine der beiden Richtungen.
- [ ] **AC-27** GIVEN `letzte_abfahrt` 1794100000 bei `t_jetzt` 1794090000 beziehungsweise `letzte_abfahrt` −1, ein Schiff und leeres Fenster, WHEN `lage` liest, THEN ist sie in beiden Fällen `wird_gemessen`.
- [ ] **AC-28** GIVEN 0 zugeteilte Schiffe und eine sonst erfüllte Stillstandsbedingung, WHEN `lage` liest, THEN ist sie `ohne_schiffe`.
- [ ] **AC-87** GIVEN `R1`, ein Schiff, `takt_s` 86400, Abfahrten abwechselnd `hin` und `zurueck` alle 141200 s ab Spielzeit 0, WHEN `lage` zu jeder vollen Stunde der ersten 22 Tage liest, THEN ist sie bis einschließlich Stunde 48 `wird_gemessen` und ab Stunde 49 `unterbesetzt`, mit genau einem Wechsel.
- [ ] **AC-90** GIVEN `takt_s` 21600 und ein Schiff, WHEN `lage` rechnet, THEN ist `lage_grund` bei vollem Fenster über der Schwelle `abstaende`, bei leerem Fenster und `t_jetzt − letzte_abfahrt` 43201 `stillstand`, wenn beides gilt `abstaende`, und bei `im_takt`, `wird_gemessen` und `ohne_schiffe` `KEINE`.
- [ ] **AC-47** GIVEN `letzte_abfahrt` = Kommandosekunde − 50000, n = 0, Stufe von 86400 auf 21600 und ein zugeteiltes Schiff, WHEN `lage` direkt nach dem Kommando liest, THEN ist sie `hinkt`, obwohl das Fenster leer ist.

---

## Implementation Notes

*Aus der Formel der GDD:*

- Die Rangfolge steht im Code als eine kurze Kette: `ohne_schiffe` zuerst, dann `zu_langsam` (`unterbesetzt` oder `hinkt`), dann `wird_gemessen`, sonst `im_takt`; die Aufgelöste-Linie-Lage `KEINE` liefert die Lesesicht (Story 022).
- `schiffe_zugeteilt` kommt per Parameter aus der Lesesicht von Schiffe und Reisen (vorläufig); das Liniennetz hält die Zahl nicht im Zustand. Im Test ersetzt das `SR-Double` oder ein einfacher Fake sie.
- Diese Story hat sechs Kriterien, aber sie bilden eine einzige reine Funktion; jedes Kriterium ist ein Aufruf mit festen Eingaben, nicht ein eigener Mechanismus.

---

## Out of Scope

- Story 019: Fenster- und Frühurteil
- Story 022: Lesesicht und Darstellung der Lage

---

## Files

- `src/systeme/liniennetz/lage/lage_urteil.gd`
- `src/systeme/liniennetz/lage/lage_grund.gd`
- `tests/unit/liniennetz/liniennetz_lage_stillstand_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/liniennetz/liniennetz_lage_stillstand_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/liniennetz/story-019-lage-fensterurteil.md`, `production/epics/liniennetz/story-014-takt-setzen-wirkung.md` (für AC-47)
- Unlocks: `production/epics/liniennetz/story-022-lesesicht-je-linie.md`
