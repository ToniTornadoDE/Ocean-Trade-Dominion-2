# Story 009: `kai_freigeben` und Zuweisung Schiff für Schiff

> **Epic**: Engpass und Grundsätze
> **Status**: Ready
> **Layer**: Core
> **Type**: Logic
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: wird von /dev-story gesetzt

## Context

**GDD**: `design/gdd/engpass-und-grundsaetze.md` (Regel 4; AC-11, AC-20 Schlusssatz)
**Requirement**: `TR-engpass-002`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

`kai_freigeben(schiff, hafen)` senkt `belegt` um 1 und weist danach zu, solange `belegt < kais` und die Warteschlange nicht leer ist: Das nächste Schiff verlässt die Warteschlange, `belegt` steigt um 1, und im selben Schritt folgt der Rückruf `kai_zugewiesen(schiff)` an Schiffe. Erst danach wählt das System das nächste Schiff; ein zugewiesenes Schiff sieht also die noch Wartenden. Ist die Warteschlange leer, gilt `stau_seit` gleich `KEINE`. Die Wahl des nächsten Schiffs nutzt hier nur `zuerst_da` (früheste `anfrage_t`, dann kleinere `quelle`); die anderen Ordnungen folgen in Story 013 und 014 über eine Naht `naechstes_schiff`.

**ADR Governing Implementation**: ADR-0005: Fachsystem-Modulvertrag (§8 Wiedereintritt)
**ADR Decision Summary**: Der Aufruf Schiffe → Engpass `kai_freigeben` löst im selben Schritt `kai_zugewiesen` bei Schiffe aus; das ist der einzige erlaubte Wiedereintritt. Im Rückruf folgt kein `kai_anfragen` für dasselbe Paar. Die Tiefengrenze von 4 Ebenen ist ein Test-Invariant.
**ADR Version**: 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Keine nach dem Wissensstand neuen APIs betroffen.

**Control Manifest Rules (this layer)**:
- Required: Zustand ist vor jedem Rückruf konsistent (Schiff aus der Warteschlange, `belegt` erhöht)
- Forbidden: Signale und `call_deferred` für `kai_zugewiesen`; `kai_zugewiesen` als Kern-Ereignis
- Guardrail: Tiefe des Aufrufbaums höchstens 4 Ebenen

---

## Acceptance Criteria

*Aus `design/gdd/engpass-und-grundsaetze.md`, auf diese Story zugeschnitten:*

- [ ] **AC-11** GIVEN Hafen 2 mit 1 Kai, S1 am Kai, S2 und S3 wartend seit T, WHEN in T + 100 `kai_freigeben(S1)` kommt, THEN protokolliert `SR-Double` genau ein `kai_zugewiesen(S2)` in T + 100, `belegt` ist 1, `stau_seit` bleibt T. Nach `kai_freigeben(S2)` folgt `kai_zugewiesen(S3)`, `stau_seit` ist `KEINE`.
- [ ] **AC-20 (Teil Zuweisung)** GIVEN zwei freie Plätze nach einer Erhöhung und zwei Wartende, WHEN zugewiesen wird, THEN sieht das erste zugewiesene Schiff im Rückruf den zweiten Wartenden noch in der Warteschlange.
- [ ] GIVEN ein Rückruf, der im Aufrufbaum eine fünfte Ebene erreichen würde, WHEN der Testbau läuft, THEN bricht er ab; ein `kai_anfragen` im Rückruf für dasselbe Paar wird als Fehlaufruf behandelt.

---

## Implementation Notes

- Zuweisung als Schleife: Schiff wählen, aus der Warteschlange nehmen, `belegt += 1`, Rückruf; danach erst die nächste Wahl.
- Das Protokoll von `SR-Double` (Story 004) hält jedes `kai_zugewiesen` mit der Sekunde.
- Die Naht `naechstes_schiff(paar, jetzt) -> Anfrage` hat in dieser Story die Ordnung `zuerst_da`.

---

## Out of Scope

- Story 013: Ordnungen `dichter_takt` und `wenig_arbeit`
- Story 014: Alterssicherung
- Story 026: Phasenfolge mit dem echten Schiffe-Epic
- `production/epics/schiffe/story-017-kai-zugewiesen-loeschen-und-laden.md`: Verhalten von Schiffe im Rückruf `kai_zugewiesen` (löscht und lädt erst dann; im Rückruf kein `kai_anfragen` für dasselbe Paar; Tiefe höchstens 4). Diese Story liefert die Gegenseite: Zustand vor dem Rückruf konsistent

---

## Files

- `src/systeme/engpass/engpass.gd`
- `tests/unit/engpass/engpass_kai_freigeben_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/engpass/engpass_kai_freigeben_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/engpass/story-008-kai-anfragen.md`
- Unlocks: `production/epics/engpass/story-010-kai-verlassen-und-fehlaufrufe.md`, `production/epics/engpass/story-012-kais-setzen-wirkung.md`, `production/epics/engpass/story-013-grundsatz-am-kai-ordnung.md`
