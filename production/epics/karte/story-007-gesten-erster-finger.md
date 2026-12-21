# Story 007: Gesten: erster Finger, Tipp gegen Ziehen, kein Nachlauf

> **Epic**: Karte und Netzdarstellung
> **Status**: Ready
> **Layer**: Presentation
> **Type**: Logic
> **Estimate**: M
> **Manifest Version**: 2026-12-20
> **Last Updated**: 2026-12-21 (angelegt, `/create-stories karte`)

## Context

**GDD**: `design/gdd/karte-und-netzdarstellung.md` (Regeln 13 und 14; Edge Cases „Eingabe“; Game Feel; AC-11, AC-22, AC-39)
**Requirement**: `TR-karte-004`, Teil von `TR-karte-007` (höchstens ein Bild Versatz zum Finger)
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Die Eingabe der Karte: nur der erste Finger zählt, seine Touch-ID wird beim Aufsetzen gemerkt. Tipp unter `tipp_weg` und `tipp_dauer`, Ziehen nur in der Nahsicht 1:1 ohne Schwung, gesperrte Ränder und Freihaltezone nehmen nichts an. Ein Tipp während eines Übergangs springt ans Ende.

**ADR Governing Implementation**: ADR-0007: Darstellung (§7 Eingabe, Godot 4.6 und 4.7)
**ADR Decision Summary**: Berührungen als `InputEventScreenTouch`/`InputEventScreenDrag`; die Karte merkt sich den `index` des ersten Fingers und ignoriert alle anderen; aus Touch nachgebildete Maus-Ereignisse (`DEVICE_ID_EMULATION`) verwirft sie.
**ADR Version**: 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: `InputEvent.DEVICE_ID_MOUSE` (32), `DEVICE_ID_KEYBOARD` (16) seit 4.7; ob Web-Touch `DEVICE_ID_EMULATION` (−1) trägt, ist zu prüfen (ADR-0007 Verification Required 4). iOS liefert Touch-IDs ≠ 0 (Spike `netz-web-spike-2026-11-08`).

**Control Manifest Rules (this layer)**:
- Required: nur der `index` des ersten Fingers; Maus-Ereignisse mit `event.device == InputEvent.DEVICE_ID_EMULATION` verwerfen; `emulate_mouse_from_touch` bleibt an.
- Forbidden: `event.device == 0` oder Touch-Index 0 annehmen.

---

## Acceptance Criteria

- [ ] **AC-11** (Regel 14, Gesten) **GIVEN** eine Fake-Eingabe mit Touch-ID −160538692, **WHEN** Bewegungen von 11 und 12 dp sowie Dauern von 499 und 500 ms gesendet werden, **THEN** ist nur 11 dp bei 499 ms ein Tipp. In der Übersicht ändert Ziehen den Ausschnitt nicht, in der Nahsicht folgt er 1:1 ohne Nachlauf. Ein zweiter Finger ändert nichts.
- [ ] **AC-22** **GIVEN** einen laufenden Wechsel auf Nahsicht (nach 100 von 250 ms), **WHEN** getippt wird, **THEN** steht sofort das Endbild der Nahsicht, und der Tipp wird darin bewertet.
- [ ] **AC-39** (Game Feel) **GIVEN** Nahsicht und ein Ziehen von 100 dp, **WHEN** der Finger losgelassen wird, **THEN** ändert sich der Versatz im nächsten Bild nicht mehr (kein Schwung), und während des Ziehens weicht der Versatz höchstens ein Bild vom Finger ab.

---

## Implementation Notes

- Gesperrt: links und rechts `rand_seite` 20 dp, oben `rand_oben` 24 dp plus Safe Area (bei Hinweisband `rand_oben_band` 44), unten die Freihaltezone `leiste_h` plus Safe Area; ein Tipp genau auf der Grenze gehört dem Rand.
- Ziehen beginnt ab `tipp_weg`; Versatz = Startversatz + Fingerweg, danach Klemmung `nah_versatz` (Story 003). Kein Tween beim Loslassen.
- Pinch, Doppeltipp, Langdruck: ohne Wirkung (Browser-Sperre selbst: Web-Plattform-Epic, Beleg in Story 024).
- Zeitquelle für `tipp_dauer` injiziert (Tests ohne Wanduhr).
- Ausgang eines Tipps an Story 008 (Treffer); im Lauf an Story 014.

---

## Out of Scope

- Story 008: Bewertung des Tipps (Ziel)
- Story 024: Browser-Sperren am Gerät
- Story 023: ≥ 55 FPS beim Ziehen am Gerät

---

## Files

- `src/anzeige/karte/karte_eingabe.gd` (neu), `src/anzeige/karte/karte.gd`
- `tests/unit/karte/karte_gesten_test.gd` (neu)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/karte/karte_gesten_test.gd` — must exist and pass.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/karte/story-003-massstab-versatz-ringe.md`
- Unlocks: `production/epics/karte/story-008-treffer.md`, `production/epics/karte/story-010-nahsicht-welt-und-bildmass.md`
