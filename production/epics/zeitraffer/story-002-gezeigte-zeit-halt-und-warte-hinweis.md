# Story 002: Gezeigte Zeit, Halt des Läufers und Warte-Hinweis

> **Epic**: Zeitraffer, Rückkehr, Logbuch
> **Status**: Complete
> **Layer**: Presentation
> **Type**: Logic
> **Estimate**: M (etwa 1 Tag)
> **Manifest Version**: 2026-12-21
> **Last Updated**: 2026-12-21

## Context

**GDD**: `design/gdd/zeitraffer-rueckkehr-logbuch.md` (Regeln 3 und 5, Formulas F2 und F5, Zustände Lauf und Warten)
**Requirement**: `TR-zeitraffer-005`, `TR-zeitraffer-004`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Die Lauf-Uhr `e_ms` wächst je Bild um die Bildzeit, und `t_lauf` folgt F2. Liegt die letzte fertige Scheibe vor dem ungekappten Wert, hält der Läufer auf `t_fertig`, die Lauf-Uhr ruht, und nach `warte_hinweis_ms` erscheint „Netz holt auf …“. Die Story baut die Uhr als testbare Klasse mit injizierter Zeitquelle und einem `Fake-Kern`, der Scheiben nach Vorgabe fertig meldet.

**ADR Governing Implementation**: ADR-0007: Darstellung: Lesesichten, Ereignisstrom, Render-on-Demand (§3, Pull mit Gegendruck); ADR-0005: Fachsystem-Modulvertrag (§7, „Netz holt auf“)
**ADR Decision Summary**: Der Zeitraffer meldet je Bild `t_lauf` an den Kern und liest Nachholfortschritt und Live aus `kern_status()`. Der Kern rechnet höchstens eine Scheibe über `t_lauf`; fehlt die Scheibe, wartet die Anzeige. Die Darstellung hält die Lauf-Uhr als Darstellungszustand, nie Spielzustand.
**ADR Version**: ADR-0007 2026-12-11; ADR-0005 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Keine post-cutoff API. Bildzeit aus `delta` in ganze Millisekunden wandeln; keine Fließkomma-Summen über viele Bilder (Drift).

**Control Manifest Rules (this layer)**:
- Required: Die Darstellung darf Darstellungszustand halten (Lauf-Uhr), aber nie Spielzustand.
- Required: Den Kern-Status liest sie über `LesesichtPort.kern_status()`.
- Forbidden: Darstellung nutzt nie Kern-Interna.

---

## Acceptance Criteria

*From GDD `design/gdd/zeitraffer-rueckkehr-logbuch.md`, scoped to this story:*

- [ ] **AC-5** (Regel 3, F2) GIVEN ein `Fake-Kern`, der sofort fertig ist, `abw_s` 50 400 und `lauf_ms` 5 000, WHEN `e_ms` 2 750 ist, THEN ist `t_lauf` = t0 + 27 720; WHEN `e_ms` 5 000 ist, THEN ist `t_lauf` die Zielzeit.
- [ ] **AC-7** (Regel 5, F2) GIVEN ein `Fake-Kern` mit `t_fertig` = t0 + 10 000, WHEN der ungekappte Wert darüber liegt, THEN steht der Läufer auf `t_fertig`, `e_ms` wächst nicht, und der Hinweis erscheint bei 600 ms, nicht bei 599 ms. WHEN die nächste Scheibe fertig ist, THEN läuft der Läufer weiter.

---

## Implementation Notes

*Derived from ADR-0007 §3 and GDD F2/F5:*

- F2: `t_lauf = min(t0 + ab_div(abw_s · e_ms, lauf_ms), t_fertig)`. Das Produkt `abw_s · e_ms` erreicht 4,3 · 10¹⁰ und braucht 64 Bit (TR-zeitraffer-004). `ab_div` aus `src/kern/festkomma.gd`.
- `e_ms` wächst nur, solange der ungekappte Wert ≤ `t_fertig` ist; sonst ruht die Uhr (Zustand Warten). `t_fertig` ist das Ende der letzten fertigen Scheibe; die Klasse erhält es über eine schmale Lesefunktion, im Spiel aus dem Snapshot bzw. `kern_status()`, im Test vom `Fake-Kern`.
- Der Warte-Hinweis zählt Wanduhr-Millisekunden seit Beginn des Halts gegen `warte_hinweis_ms` aus der Regeldatei (Story 001); ≥ Schwelle zeigt ihn.
- F5 ist abgeleitet und keine Stellschraube; kein Code dafür.
- Uhr und Zeitquelle werden injiziert (Coding Standards: DI statt Singleton).

---

## Out of Scope

- Story 005: `t_lauf_melden` an den echten Kern und Entnahme.
- Story 011: Zeichnen von Läufer, Tönung und Hinweistext.

---

## Files

- `src/anzeige/zeitraffer/lauf_uhr.gd`
- `tests/unit/zeitraffer/lauf_uhr_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/zeitraffer/lauf_uhr_test.gd` — must exist and pass

**Status**: [x] Created and passing (2026-12-21)

---

## Dependencies

- Depends on: `production/epics/zeitraffer/story-001-regeldaten-laufdauer-und-zeitraffer-us.md`
- Unlocks: `production/epics/zeitraffer/story-005-abnehmer-am-ereignisstrom-und-tipp.md`, `production/epics/zeitraffer/story-011-lauf-streifen-und-karte-im-lauf.md`

## Completion Notes
**Completed**: 2026-12-21
**Criteria**: 2/2 passing (AC-5, AC-7)
**Deviations**: /dev-story und /story-done von Hand in der Zeitraffer-Session (autonomer Auftrag des Nutzers vom 2026-12-21); kein separater /code-review-Lauf; Checkpoint `active.md` nicht ersetzt, weil mehrere Sessions ihn teilen
**Test Evidence**: tests/unit/zeitraffer/lauf_uhr_test.gd (8 Fälle, grün)
**Run result**: N/A — Zeitrechnung ohne eigenen Bildschirm; Läufer und Hinweis werden mit Story 011 sichtbar
**Reviewed by**: lean (QL-Gates übersprungen)

## Calls beyond the design
- Wanduhr und t_fertig als injizierte Callables (Vorbild HostSichtbareZeit), ohne gültige Uhr Time.get_ticks_msec (lauf_uhr.gd _init) · kept 2026-12-21
- Bildzeit aus der Differenz zweier Uhrstände statt delta, negative Differenz zählt 0 (lauf_uhr.gd bild) · kept 2026-12-21
- Prüfung vor dem Schritt: das Bild über t_fertig hinaus wächst noch einmal, danach steht der Läufer genau auf t_fertig (lauf_uhr.gd bild) · kept 2026-12-21
- Warte-Hinweis zählt Wanduhr-ms wie die Story; ob sichtbare Zeit wie im Einstieg gelten soll, ist offen (lauf_uhr.gd bild) · kept 2026-12-21
- Lauf und Warten als bool wartet(), keine eigene Übergangstabelle (Zustände liegen in Story 004) · kept 2026-12-21
