# Story 008: `ereignis_beginn`, `ereignis_ende` und Aufräumen

> **Epic**: Ereignisse (klein)
> **Status**: Ready
> **Layer**: Feature
> **Type**: Logic
> **Estimate**: M (etwa 1 Tag)
> **Manifest Version**: 2026-12-12
> **Last Updated**: wird von /dev-story gesetzt

## Context

**GDD**: `design/gdd/ereignisse.md` (Core Rules 4, 7 und 8; States and Transitions; Edge Cases „Ende und Planung in derselben Sekunde“, „Fracht lehnt ab“, „`nachlauf_s` 0“; AC-12, AC-14 bis AC-16)
**Requirement**: `TR-ereignisse-006`, `TR-ereignisse-007`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

`ereignis_beginn` setzt Aktiv, ruft `nachfrage_faktor(hafen, faktor_pm, dauer_s)` bei Fracht und Nachfrage und plant `ereignis_ende`. Lehnt Fracht ab: F + 1, Dauer 0, sofort Beendet, kein `ereignis_ende`. `ereignis_ende` setzt Beendet und gibt den Hafen frei, ohne Fracht zu rufen. Jedes `ereignis_planen` entfernt vor den Ziehungen alle Ereignisse mit `ende + nachlauf_s ≤ jetzt`.

**ADR Governing Implementation**: ADR-0005: Fachsystem-Modulvertrag (§8 synchrone Fachaufrufe, §13 eigener Zähler F)
**ADR Decision Summary**: Ereignisse ruft Fracht direkt und synchron innerhalb des Ereignisses über die `FrachtApi`; F zählt nicht in E.
**ADR Version**: 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Keine Post-Cutoff-API.

**Control Manifest Rules (this layer)**:
- Required: Aufruf nur in der Matrixrichtung Ereignisse → Fracht
- Forbidden: F über `Kern.fehler_melden` melden; eigenes Kern-Ereignis fürs Aufräumen
- Guardrail: konstante Kosten je Ereignis

---

## Acceptance Criteria

*Aus `design/gdd/ereignisse.md`, auf diese Story zugeschnitten:*

- [ ] **AC-14** GIVEN den Zustand nach AC-10, WHEN S + 176 400 erreicht ist, THEN ist (W, 5) Aktiv, `FN-Double` hat in Phase 4 genau einen Aufruf `nachfrage_faktor(9, 550, 172800)` protokolliert, `ereignis_ende` (W, 5) ist für S + 349 200 geplant, und F bleibt unverändert.
- [ ] **AC-15** GIVEN AC-14, aber `FN-Double` lehnt ab, WHEN S + 176 400 läuft, THEN ist (W, 5) am Ende der Sekunde Beendet mit Dauer 0 und Ende S + 176 400, F ist um 1 gestiegen, für (W, 5) ist kein `ereignis_ende` geplant, es folgt kein weiterer Aufruf bei `FN-Double`, und Hafen 9 ist bei der nächsten Planung frei. (W, 5) steht bis S + 435 599 in der Lesesicht und ist nach der ersten Planung ab S + 435 600 aus dem Zustand entfernt.
- [ ] **AC-16** GIVEN AC-14 und Planungen alle 86 400 s, WHEN S + 349 200 läuft, THEN ist (W, 5) Beendet, Hafen 9 ist frei, und `FN-Double` protokolliert in dieser Sekunde keinen Aufruf. (W, 5) steht am Ende von S + 608 399 in der Lesesicht und ab S + 608 400 nicht mehr; im Zustand steht es bis zur ersten Planung mit jetzt ≥ S + 608 400. Mit `nachlauf_s` 0 ist (W, 5) ab S + 349 200 nicht mehr in der Lesesicht, wird bei der nächsten Planung entfernt, und `ereignis_ende` steht weiter im Ereignisstrom.
- [ ] **AC-12** GIVEN Hafen 1 Aktiv mit `ereignis_ende` bei S, die Häfen 2, 3 und 5 bis 12 gesperrt, nur Hafen 4 frei, WHEN in S geplant wird, THEN liegt das neue Ereignis für jedes w_h an Hafen 4, am Ende von S ist das Ereignis an Hafen 1 Beendet, und bei der nächsten Planung ist Hafen 1 der einzige freie Hafen und wird gewählt.

---

- [ ] **AC-B1** (Übertrag aus ereignisse/007 Teil B, Sprint 17) Der Startweg meldet Ereignisse mit `kern.ereignisplan_anmelden(&"ereignisse")` an und übergibt die Häfen der Weltdaten mit `haefen_setzen`; ein Test über den echten Kern zeigt, dass danach das erste `ereignis_planen` eingereiht wird und eine Planung einen Hafen wählt. Liegt der Startweg dann noch nicht im Host, setzt ihn der Test (wie fracht/029 AC-B2) und der Host-Teil geht an den Ort, der `Kern.starten` im Spiel ruft.

## Implementation Notes

- Die Lesesicht-Teile von AC-15 und AC-16 prüft diese Story über einen Filter auf dem Zustand (`ende + nachlauf_s > jetzt`); die Lesesicht-Klasse baut Story 009 und übernimmt die Prüfung.
- Beginn im Zustand ist die tatsächliche Laufsekunde (Grundlage für AC-30, Story 010).

---

## Out of Scope

- Story 009: Lesesicht-Klasse und Ereignisstrom
- Story 013: Ablehnung durch die echte Fracht (AC-33)

---

## Files

- `src/systeme/ereignisse/ablauf/ereignis_beginn_ende.gd`
- `src/systeme/ereignisse/ablauf/ereignis_planung.gd` (Aufräumen)
- `tests/unit/ereignisse/ereignisse_beginn_ende_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/ereignisse/ereignisse_beginn_ende_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/ereignisse/story-007-weltplan-und-planen.md`, `production/epics/fracht/story-010-nachfrage-faktor.md`
- Unlocks: `production/epics/ereignisse/story-009-lesesicht-und-ereignisstrom.md`, `production/epics/ereignisse/story-010-verteilung-hoechstzahl-und-k-grenze.md`, `production/epics/ereignisse/story-011-kosten-je-spieltag.md`
