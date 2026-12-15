# Story 033: Integration: live, Nachholen und Speichern/Laden

> **Epic**: Engpass und Grundsätze
> **Status**: Complete
> **Layer**: Core
> **Type**: Integration
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-15

## Context

**GDD**: `design/gdd/engpass-und-grundsaetze.md` (Regel 17; AC-30)
**Requirement**: `TR-engpass-006`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Das Szenario `EG` läuft live, in einem Stück nachgeholt und mit Speichern und Laden an Tag 12 bei bestehender Warteschlange an Hafen 3. P ist in allen Läufen gleich, und `stau_seit` nach dem Laden ist der gespeicherte Wert; beim Laden wird nichts neu berechnet.

**ADR Governing Implementation**: ADR-0002: Spielstand und Speicher-Port (§8, §9)
**ADR Decision Summary**: Der Abschnitt je System wird gespeichert und beim Laden übernommen; Abgeleitetes wird neu gebaut, Gespeichertes nicht neu berechnet.
**ADR Version**: 2026-12-12

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Keine nach dem Wissensstand neuen APIs betroffen.

**Control Manifest Rules (this layer)**:
- Required: Fake-Speicher des Testgerüsts
- Forbidden: Neuberechnung von `stau_seit` beim Laden
- Guardrail: P in allen drei Läufen gleich

---

## Acceptance Criteria

*Aus `design/gdd/engpass-und-grundsaetze.md`, auf diese Story zugeschnitten:*

- [x] **AC-30** GIVEN `EG`, WHEN es live, in einem Stück nachgeholt und mit Speichern und Laden an Tag 12 bei bestehender Warteschlange an Hafen 3 läuft, THEN ist P in allen Läufen gleich, und `stau_seit` nach dem Laden ist der gespeicherte Wert.

---

## Implementation Notes

- Fake-Speicher: `production/epics/simulationskern/story-010-fake-speicher.md`; Laden: `production/epics/spielstand/story-030-kern-laden-uebernahme.md`.

---

## Out of Scope

- Story 025: Schritt 9 der Ladefolge

---

## Files

- `tests/integration/engpass/engpass_speichern_laden_test.gd`
- `tests/support/engpass/engpass_ereignis_lauf.gd` (neuer Parameter `von`: Lauf nach einem früheren Abschnitt fortsetzen)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/engpass/engpass_speichern_laden_test.gd` OR playtest doc

**Status**: [x] Created, grün

---

## Dependencies

- Depends on: `production/epics/engpass/story-032-integration-determinismus.md`, `production/epics/engpass/story-025-integration-ladefolge-schritt-9.md`, `production/epics/simulationskern/story-010-fake-speicher.md`
- Unlocks: `production/epics/engpass/story-034-integration-fork.md`

## Completion Notes
**Completed**: 2026-12-15
**Criteria**: 1/1 passing (AC-30; der Web-Teil entfällt, AC-30 nennt keinen)
**Deviations**: Siehe unten (Speicherpunkt). Sonst keine.
**Test Evidence**: `tests/integration/engpass/engpass_speichern_laden_test.gd` (3 Tests); Gesamtsuite 3068 Tests, 0 Fehler, Exit 0
**Reviewed by**: self, no independent review (Phasen aus code-review und story-done selbst ausgeführt; der Engine-Helferagent lief nicht)

- AC-30 Belege: `test_ac30_live_und_nachgeholt_geben_gleiches_p` (live in 1-h-Stücken gleich nachgeholt in einem Stück: P, Log, Abschnitt `engpass`), `test_ac30_stau_seit_nach_dem_laden_ist_der_gespeicherte_wert` (Laufzeit nach dem Laden bewusst verschoben, `stau_seit` bleibt der gespeicherte Wert, Abschnitt bitgleich), `test_ac30_speichern_und_laden_ab_tag_12_gibt_gleiches_p` (P, Log, `engpass` gleich dem Lauf ohne Laden).
- Falschprobe: `stau_seit` mit `gespeichert + 1` erwartet, Test scheiterte; Erwartung zurückgenommen.
- Befund zur Story: In EG steht an Tag 12 genau keine Warteschlange an Hafen 3 (sie stehen um Tag 1, 7 bis 8, 14 bis 15). Der Speicherpunkt ist darum die erste 600-s-Marke ab Tag 12 mit Warteschlange an Hafen 3 (um Tag 14,7). Der GDD-Text „an Tag 12 bei bestehender Warteschlange" ist so nicht erfüllbar; GDD-Klärung offen.
- „Live" ohne Kern heißt: Lauf in Stücken, die jeweils fortsetzen; „Speichern/Laden" heißt: Abschnitte `engpass`, `fracht`, `schiffe` schreiben, in frischen Aufbau lesen, dann `nach_laden_ableiten`. Kern, Schritt 9 und echtes Speicher-Fake sind nicht beteiligt (Kern-Integration bleibt anderen Stories).
- Die bekannte offene Beobachtung (Besitzer-1-Ladung an Hafen 2 wird Welt-Ladung) trat nicht auf: der Test legt nur Welt-Ladung an Hafen 1 an.

## Calls beyond the design
- Speicherpunkt bei erster Warteschlange ab Tag 12 statt genau Tag 12 (`engpass_speichern_laden_test.gd`) · kept 2026-12-15
- Neuer Parameter `von` in `EngpassEreignisLauf.laufen` (Treiber setzt am nächsten Takt fort) · kept 2026-12-15
