# Story 045: Ladecodes L11 `woanders_geoeffnet` und L12 `lesen_gescheitert`

> **Epic**: Spielstand
> **Status**: Complete
> **Layer**: Foundation
> **Type**: Logic
> **Estimate**: S
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-14

## Context

**GDD**: `design/gdd/spielstand.md` (Regel 11), `design/gdd/einstieg.md` (Regel 2)
**Requirement**: `TR-spielstand-008`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0002: Spielstand und Speicher-Port; ADR-0001: Simulationskern
**ADR Decision Summary**: Jeder Ausgang des Ladens hat einen festen Code, den der Kern über `Laden` auswertet.
**ADR Version**: 2026-12-14

**Engine**: Godot 4.7.2 | **Risk**: LOW

**Herkunft**: Koordinator 2026-12-14 nach Empfehlung, aus dem Review von spielstand/030. Heute tragen beide Fälle den Code `&""`; `Laden.bereit()`, `ohne_platz()` und `gescheitert()` sind dann alle false, und der Kern bleibt in Laden hängen.

**Offener GDD-Punkt**: Einstieg Regel 2 und Spielstand Regel 11 nennen für beide Fälle keinen Code. Der game-designer zieht die Codes L11 und L12 im GDD nach; bis dahin gilt diese Story.

---

## Acceptance Criteria

- [ ] **AC-1** GIVEN der Platz ist woanders geöffnet, WHEN geladen wird, THEN trägt das Ergebnis den Code L11 `woanders_geoeffnet`, `Laden.gescheitert()` ist true, der Spielstand ist gesperrt und eine Gründung liefert −1.
- [ ] **AC-2** GIVEN das Lesen des Speichers scheitert, WHEN geladen wird, THEN trägt das Ergebnis den Code L12 `lesen_gescheitert`, `Laden.gescheitert()` ist true, der Zustand ist „Laden gescheitert“ und eine Gründung ist erlaubt.
- [x] **AC-3** GIVEN alle Ladeausgänge L1 bis L12, WHEN sie ausgewertet werden, THEN trägt keiner den Code `&""`, und genau eines der Prädikate `bereit`, `ohne_platz`, `gescheitert` ist true; Ausnahme L6 (beide Plätze beschädigt), das nach AC-42 und AC-46 des Simulationskerns zugleich `ohne_platz` und `gescheitert` ist (Koordinator 2026-12-14 nach Empfehlung).

---

## Files

- `src/kern/laden.gd`
- `src/kern/gruendung_ablauf.gd`
- `src/spielstand/spielstand.gd`
- `tests/unit/spielstand/spielstand_ladecodes_test.gd`
- `src/kern/lade_ergebnis.gd` (nur Doc-Kommentare)

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/spielstand/spielstand_ladecodes_test.gd` — must exist and pass

**Status**: [x] `tests/unit/spielstand/spielstand_ladecodes_test.gd` besteht (7 Tests; Suite 1537/1537, Exit 0)

---

## Dependencies

- Depends on: `production/epics/spielstand/story-030-kern-laden-uebernahme.md`
- Unlocks: Live-Freigabe

---

## Completion Notes

**Umgesetzt (2026-12-14)**: `Spielstand.lade_ergebnis_bauen` liefert L11 (woanders geöffnet) und L12 (Lesen gescheitert) mit dem Grund gleichen Namens. `Laden.gescheitert()` zählt L11 und L12; `Laden.ohne_platz()` zählt jetzt auch L3 und L10 (GDD: beide „wie bei leer“), damit kein Code ohne Prädikat bleibt. `GruendungAblauf.laden_ausgewertet(LadeErgebnis)` sperrt bei L11 jede Gründung (-1) bis `neu_geladen()`.

**Offen, Story bleibt In Progress**
- AC-3 nur teilweise: L6 ist weiter zugleich `ohne_platz()` und `gescheitert()`, weil `simulationskern_laden_platzwahl_test` (AC-42) und `simulationskern_laden_scheitert_test` (AC-46) beides verlangen. Der Test prüft „genau eines“ für alle Codes außer L6 und sichert L6 gesondert. Entscheidung des Koordinators nötig: AC-3 für L6 lockern oder die beiden fremden Tests anpassen.
- **Entscheidung Koordinator 2026-12-14 (nach Empfehlung)**: AC-3 ist für L6 gelockert, die Tests zu AC-42 und AC-46 bleiben. Die Verdrahtung `GruendungAblauf.laden_ausgewertet(ergebnis)` in `kern.gd` übernimmt spielstand/032 als AC-B1.
- `Kern` muss nach dem Laden `GruendungAblauf.laden_ausgewertet(ergebnis)` rufen (`src/kern/kern.gd`, spielstand/032). Bis dahin sperrt nur der Spielstand (Platzschreiben, `Gruendung.welt_anlegen` -1), nicht der Kern-Ablauf.
- `src/kern/ports/speicher_port.gd` nennt noch „L1 bis L10“; GDD (Einstieg Regel 2, Spielstand Regel 11) trägt L11/L12 noch nicht nach (game-designer).
