# Story 012: Ereignis `fracht_entsteht`

> **Epic**: Fracht und Nachfrage
> **Status**: Complete
> **Layer**: Core
> **Type**: Logic
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-14

## Context

**GDD**: `design/gdd/fracht-und-nachfrage.md` (Regeln 3, 4 und 5; AC-3, AC-5, AC-11, AC-12, AC-13)
**Requirement**: `TR-fracht-002`, `TR-fracht-003`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Die Story behandelt `fracht_entsteht` (Phase 10): drei Ziehungen mit Index 3n, 3n + 1 und 3n + 2, Anlegen der Ladung wartend am Hafen mit `besitzer` 0, Hochzählen von Index und Kennungszähler und Planen des nächsten Ereignisses. Der Index steigt auch ohne Ladung.

**ADR Governing Implementation**: ADR-0005: Fachsystem-Modulvertrag (§5 Ereignisarten und Zufall); ADR-0001: Simulationskern (Entscheidung 1, Regel 9 Index je Ziehung)
**ADR Decision Summary**: Zufall nur über `zufall_wert(welt_seed, quelle, art, index)` mit festem Index; Ereignisse tragen Quelle und Phase und werden in fester Ordnung abgearbeitet.
**ADR Version**: ADR-0005 2026-12-11 · ADR-0001 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Keine nach dem Wissensstand neuen APIs betroffen.

**Control Manifest Rules (this layer)**:
- Required: Ereignis nur mit Namen anmelden; Planen über den Kern-Port
- Forbidden: Zufall ohne `zufall_wert`; Index nur bei Erfolg erhöhen
- Guardrail: Ereignis bleibt unter `c_max_us`; Kosten erfasst der Messbau (Story 013)

---

## Acceptance Criteria

*Aus `design/gdd/fracht-und-nachfrage.md`:*

- [x] **AC-11** GIVEN `FN-Welt12`, `R0`, Wellen 0, Hamburg mit n = 0 und Kennungszähler 0 und `ZW-Stub` (Index 0 → 2555591991, 1 → 1234567890, 2 → 3000000000), WHEN in Sekunde T + 100 das `fracht_entsteht` von Hamburg eintritt, THEN gibt es genau eine neue Ladung (Kennung (Hamburg, 0), `herkunft` 1, `ziel` 6, `menge` 20, `besitzer` 0, `hafen` 1, `warten_seit` T + 100); das nächste Ereignis ist für T + 7651 in Phase 10 geplant; n ist 1, der Kennungszähler 1.
- [x] **AC-12** GIVEN AC-11, WHEN drei `fracht_entsteht` von Hamburg eintreten, THEN protokolliert der Stub für (Hamburg, `fracht_entsteht`) die Indizes 0 bis 8 in dieser Reihenfolge, und die Kennungen sind (Hamburg, 0), (Hamburg, 1), (Hamburg, 2).
- [x] **AC-13** GIVEN Rotterdam mit n = 4 und allen Zielen am Deckel, WHEN das Ereignis eintritt, THEN entsteht keine Ladung, der Abstand stammt aus Index 14 und ist `T_lo` (2439), das nächste Ereignis liegt bei t + 2439, n ist 5, und `w0` und `w1` (Indizes 12, 13) bleiben ungenutzt.
- [x] **AC-3** GIVEN Hamburg mit je 600 wartenden TEU für alle 11 Ziele, WHEN `fracht_entsteht` eintritt, THEN ist W = 0, es entsteht keine Ladung, alle Mengen bleiben gleich, und genau ein neues Ereignis ist geplant.
- [x] **AC-5 und AC-24** (Deckel und Faktor im Ablauf) Hamburg mit 590 wartenden TEU nach Rotterdam entsteht mit `w0` = 0 und `w1` = 1234567890 eine Ladung Hamburg → Rotterdam mit 10 TEU, und das nächste Ereignis zieht New York; ein Faktor, der zwischen zwei Ereignissen beginnt, verschiebt das geplante Ereignis nicht, wirkt aber im nächsten Abstand (T = 4200).

---

## Implementation Notes

- Reihenfolge: `ziel` (Story 006), `menge` (Story 007), `abstand_s` (Story 008) mit den drei Werten, dann Ladung anlegen, n und Zähler erhöhen, Folgeereignis planen.
- Gibt es kein Ziel (W = 0), werden `w0` und `w1` nicht verbraucht; der Index wächst trotzdem um 3.
- Die Kennung aus `quelle` des Hafens und Zähler ist die Kennung des Ursprungshafens.
- Hier gilt nur die Ereignislogik mit Stub; das Zusammenspiel mit dem echten Zufall prüft Story 025.

---

## Out of Scope

- Story 013: Einplanung bei der Gründung und die Messung des Ereignisbudgets (TR-fracht-010)
- Story 025: Determinismus und Nachholen

---

## Files

- `src/systeme/fracht/ereignisse/fracht_entsteht.gd`
- `src/systeme/fracht/fracht.gd` (Ereignisbehandlung)
- `tests/unit/fracht/fracht_entsteht_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/fracht/fracht_entsteht_test.gd` — must exist and pass

**Status**: [x] `tests/unit/fracht/fracht_entsteht_test.gd`, 7 Tests grün (AC-3, AC-5/24, AC-11, AC-12, AC-13, Fehlerfall)

---

## Dependencies

- Depends on: `production/epics/fracht/story-006-formel-ziel.md`, `production/epics/fracht/story-007-formel-menge-und-deckel.md`, `production/epics/fracht/story-008-formel-abstand-s.md`, `production/epics/fracht/story-010-nachfrage-faktor.md`, `production/epics/fracht/story-011-ereignis-nachfrage-wandel.md`; `production/epics/simulationskern/story-016-ereignisschluessel-und-warteschlange.md` (Ereignisschlüssel und Warteschlange)
- Unlocks: `production/epics/fracht/story-013-einplanung-und-ereignisbudget.md`
- Vermerk 2026-12-13 (technical-director): Die Abhängigkeit auf das ganze Epic `simulationskern` ist auf die Stories eingeengt, die diese Story fachlich braucht. Grund: Die Klammer nannte schon die Kern-Story 016. Die Epic-Kante hielt die Story bis zum Abschluss aller Kern-Stories bis 043 gesperrt.

---

## Completion Notes

- Umsetzung: `FrachtEntsteht.behandeln` (neu) und `Fracht.ereignis_behandeln`. Neue Nähte in `Fracht`: `zufall_setzen(Callable(quelle, art, index))`, `regionen_setzen`, `entsteht_planen`, `naechstes_entsteht_s`; `geplante_ereignisse()` führt `fracht_entsteht` je Hafen (Quelle = Hafen).
- Entscheidungen: Art-ID 2 nach ADR-0005 §5. Vorprobe mit `ZielWahl.waehlen(w0 = 0)` klärt W ohne Ziehung, damit `w0`/`w1` bei W = 0 ungezogen bleiben. Index n steigt immer, der Kennungszähler nur mit Ladung. Wirksames Aufkommen 0: kein Folgeereignis, `w2` nicht gezogen.
- Übertrag AC-B1 (fracht/013): Zufall-Callable an `zufall_wert` des Kerns binden (Seed der Welt, ZufallZustand-Index je Quelle und Art beachten), `regionen_setzen` aus den Weltdaten, erste Einplanung von `fracht_entsteht` über `entsteht_planen`, Einreihen von `geplante_ereignisse()`. Ein Callable hält RefCounted-Quellen nicht am Leben.
