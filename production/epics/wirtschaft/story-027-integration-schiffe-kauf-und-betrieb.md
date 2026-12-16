# Story 027: Integration: Betriebskosten und Kauf mit echtem Schiffe und Reisen

> **Epic**: Wirtschaft und Abrechnung
> **Status**: Complete
> **Layer**: Core
> **Type**: Integration
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-16

## Context

**GDD**: `design/gdd/wirtschaft-und-abrechnung.md` (Core Rules 7 und 9; Interactions with Other Systems; AC-44, AC-45)
**Requirement**: `TR-wirtschaft-008`, `TR-wirtschaft-005`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Die Story ersetzt den `SR-Lesesicht-Double` durch das echte Schiffe und Reisen. Besitzer 1 hat im Startzustand 2 K und 1 H, Besitzer 2 hat 2 H; die Stichtage rechnen die Betriebskosten aus der Lesesicht der Flotte und den Kreditrahmen aus dem Flottenwert. Ein Kauf mit Kaufmarke und `schiff_anlegen` im selben Kommando führt am Stichtag zu n_K = 2 ohne Fehlerzähler.

**ADR Governing Implementation**: ADR-0005: Fachsystem-Modulvertrag (§3 Lesewege, §8 Matrix, §9 Invarianten)
**ADR Decision Summary**: Wirtschaft liest Flotte je Klasse aus der Lesesicht von Schiffe; Kaufmarken müssen zur Flotte passen (Invariante), sonst `sekunden_c` = 0 und E+1 zur Laufzeit.
**ADR Version**: ADR-0005 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Keine neuen APIs.

**Control Manifest Rules (this layer)**:
- Required: Lesen nur über die Lesesicht; Kauf und Anlage im selben Kommando
- Forbidden: Zugriff auf konkrete Klassen von Schiffe
- Guardrail: Invariante „Kaufmarken gegen Flotte“ nach jedem Ereignis im Testbau

---

## Acceptance Criteria

*Aus `design/gdd/wirtschaft-und-abrechnung.md`:*

- [ ] **AC-44** GIVEN das echte Schiffe und Reisen, im Startzustand bei +0 Besitzer 1 mit 2 K und 1 H und Besitzer 2 mit 2 H, WHEN die Stichtage +21 600 und +64 800 laufen, THEN ist bei Besitzer 1 `betrieb` 1 050 000 und 2 100 000 und der Rahmen 19 200 000, bei Besitzer 2 `betrieb` 1 300 000 und 2 600 000 und der Rahmen 24 000 000.
- [ ] **AC-45** GIVEN 1 K von Besitzer 1, WHEN `IN-Double` bei +32 400 in einem Kommando `kauf_pruefen` ruft, `kauf_buchen` bucht und das echte `schiff_anlegen` mit K ausführt, THEN liest der Stichtag +64 800 n_K = 2, und `betrieb` ist 700 000, ohne dass E steigt.

---

## Implementation Notes

- `schiff_anlegen` ist die Teilwirkung von Schiffe (`production/epics/schiffe/story-010-schiff-anlegen.md`); die Lesesicht der Flotte liefert `production/epics/schiffe/story-030-lesesicht.md`.
- Der Startzustand mit Flotten kommt aus der Fixture `SZ` oder einem eigenen Aufbau in `tests/support/wirtschaft/`; die Startflotte je Konto legt Investitionen und Netzstile (Regel 15) fest, nicht Wirtschaft.
- Kauf und Anlage laufen in einem Kommando, damit Kaufmarke und Flotte nie auseinanderlaufen (Open Question des GDD, beantwortet: `schiff_kaufen` prüft und bucht in einem Kommando).

---

## Out of Scope

- Story 014: Rechnung mit Double
- Epic `investitionen`: das Kommando `schiff_kaufen` selbst

---

## Files

- `tests/integration/wirtschaft/wirtschaft_schiffe_betrieb_test.gd` (AC-44, AC-45, Mutationsprobe Kauf ohne Anlage)
- `tests/unit/wirtschaft/wirtschaft_echte_quellen_test.gd` (B1: 8 Fälle)
- `tests/support/wirtschaft/wirtschaft_schiffe_aufbau.gd` (Aufbau mit echtem Schiffe, echtem WeltLeser, Register)
- `src/systeme/wirtschaft/wirtschaft_weltsicht.gd` (neu, B1)
- `src/systeme/wirtschaft/wirtschaft.gd` (B1: Flotte aus dem Register, Weltsicht)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/wirtschaft/wirtschaft_schiffe_betrieb_test.gd` OR playtest doc

**Status**: [x] Created; Suite 3303 Fälle grün (2026-12-16)

---

## Dependencies

- Depends on: `production/epics/wirtschaft/story-010-kauf-pruefen-und-buchen.md`, `production/epics/wirtschaft/story-014-stichtag-betrieb-saldo-zinsen-tilgung.md`, `production/epics/wirtschaft/story-017-ereignis-stichtag.md`, `production/epics/schiffe/story-010-schiff-anlegen.md`, `production/epics/schiffe/story-030-lesesicht.md`
- Unlocks: None

---

## Completion Notes

**Abschluss 2026-12-16 (Koordinator)**: Befund B1 aus Sprint 19 ist behoben: Wirtschaft wickelt einen `WeltLeser` in `WirtschaftWeltsicht` und liest die Flotte ohne übergebene Quelle aus der Lesesicht `schiffe`. Unabhängiges Review durch `cavecrew-reviewer` forderte Änderungen (Zeitbezug der Flotte). `EreignisLauf._eintrag_abarbeiten` setzt die Spielzeit vor jedem Ereignis auf die Ereigniszeit; ein Nachholen-Test mit echtem Schiffe und Käufen gleicht dem Live-Lauf. Neue Fehlerarten: `wirtschaft_flotte_zeit` (Stichtag zu anderer Sekunde als die Laufzeit, Betrieb ohne Flotte) und `wirtschaft_flotte_ohne_sicht` (Sicht `schiffe` ohne `flotte`). Offen: Ob der Kern je einen Stichtag aus der Vergangenheit abarbeitet, entscheidet der technical-director; ein Test über `HostSysteme.bauen` gehört ins Epic Einstieg. Gesamtsuite 3309 Fälle, 0 Fehlschläge. Status Complete.

**B1 geklärt (2026-12-16).** Ursache: Wirtschaft erwartete eine duck-typed Quelle `flotte(besitzer, klasse, sekunde)` und Weltdaten mit `kaufpreis` und `klasse_bekannt`. Der Host übergibt `null` und einen `WeltLeser`; der kennt `kaufpreis` nur als `feld(...)`. Folge: Rahmen 0, Deckung und `kauf_buchen` (Klasse unbekannt) kaputt. Behoben in `src/systeme/wirtschaft/` ohne Änderung an Host, Schiffe oder Kern: bei `flotte_quelle == null` liest Wirtschaft die Lesesicht `schiffe` über das Register (`flotte(besitzer)`); ein `WeltLeser` wird in `WirtschaftWeltsicht` gewickelt. Eine übergebene Quelle hat weiter Vorrang (Bestandstests).
**Verhalten geändert:** `kaufmarken_verstoesse` liefert ohne Quelle nicht mehr leer, sondern prüft gegen die Register-Flotte.
**Offen:** `host_systeme.gd` bleibt unverändert (übergibt `null`, jetzt richtig). Ein Test gegen den echten Kern mit Host-Systemen fehlt (Epic Einstieg). AC-45 läuft ohne Kern: der Kauf ist ein Aufruf-Dreischritt im Test, E ist der Fehlerzähler des Ereignislaufs.
