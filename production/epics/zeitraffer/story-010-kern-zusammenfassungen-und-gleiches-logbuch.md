# Story 010: Kern-Zusammenfassungen und gleiches Logbuch bei Zuschauen und Überspringen

> **Epic**: Zeitraffer, Rückkehr, Logbuch
> **Status**: Blocked — BLOCKED: Die Logbuch-Zusammenfassungen des Kerns und ihr Leseweg fehlen in ADR-0007 (Key Interfaces nennen keine Methode an `LesesichtPort` oder `EreignisstromPort`); ein ADR-Nachtrag mit Freigabe des Nutzers ist nötig (`/architecture-decision`), danach Story auf Ready setzen
> **Layer**: Presentation
> **Type**: Integration
> **Estimate**: L (mehrere Tage)
> **Manifest Version**: 2026-12-20
> **Last Updated**: 2026-12-21

## Context

**GDD**: `design/gdd/zeitraffer-rueckkehr-logbuch.md` (Regeln 17 und 18, Edge Case „überspringt statt zuzuschauen“); `design/gdd/simulationskern.md` (Regel 24, AC-31)
**Requirement**: `TR-zeitraffer-008`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Abrechnungs-, Ereignis- und KI-Zeilen entstehen aus den Logbuch-Zusammenfassungen des Kerns, unabhängig vom Puffer, und gehen deshalb beim Überspringen nicht verloren. Der Kern hat diese Zusammenfassungen noch nicht (simulationskern/story-024, Umschnitt 2026-12-14: AC-31 Teil „Logbuch-Zusammenfassungen gleich“ geht als AC-B1 an dieses Epic). ADR-0007 §3 und ADR-0005 §7 nennen „Zusammenfassungen“ als Lesung des Zeitraffers, legen aber weder Inhalt, Ort im Kern noch Methode fest. Diese Story baut sie, sobald der Nachtrag das regelt.

**ADR Governing Implementation**: ADR-0007: Darstellung: Lesesichten, Ereignisstrom, Render-on-Demand (§3); ADR-0005: Fachsystem-Modulvertrag (§7, Zeile Zeitraffer); ADR-0001: Simulationskern (Regel 21, Scheiben enden nur zwischen Ereignissen)
**ADR Decision Summary**: Die Zeilen des Logbuchs kommen aus den Zusammenfassungen des Kerns, nicht aus dem Strom und unabhängig vom Puffer; deshalb ergeben Zuschauen und Überspringen ein byte-gleiches `logbuch` (ZR AC-13). Prüfsumme und Zusammenfassungen ändern sich durch die Rechengrenze nicht. Offen: Schnittstelle der Zusammenfassungen.
**ADR Version**: ADR-0007 2026-12-11; ADR-0005 2026-12-11; ADR-0001 2026-12-13

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Kern-Teil in GDScript ohne post-cutoff API; Kosten je Scheibe im Budget des Kerns halten.

**Control Manifest Rules (this layer)**:
- Required: Logbuch-Zeilen kommen aus den Zusammenfassungen des Kerns, nicht aus dem Strom und unabhängig vom Puffer.
- Forbidden: Forks schreiben nie in Strom oder Zusammenfassungen des Hauptverlaufs.
- Forbidden: Keine Fassade „Besuchsdienst“ zwischen Kern und Zeitraffer.

---

## Acceptance Criteria

*From GDD `design/gdd/zeitraffer-rueckkehr-logbuch.md` und dem Übertrag aus simulationskern/story-024, scoped to this story:*

- [ ] **AC-B1** (Simulationskern AC-31, Teil „Logbuch-Zusammenfassungen gleich“; Umschnitt 2026-12-14) GIVEN `SZ`, WHEN es mit Zeitraffer-Abnehmer und mit Überspringen läuft, THEN sind die Logbuch-Zusammenfassungen gleich.
- [ ] **AC-13** (Regel 18, Determinismus) GIVEN `SZ` über 14 h, WHEN einmal zugeschaut und einmal bei 30 % getippt wird, THEN sind der Abschnitt `logbuch` byte-gleich und die Prüfsumme des Simulationszustands gleich; `logbuch` geht in diese Prüfsumme nicht ein.

---

## Implementation Notes

*Nach dem ADR-Nachtrag aus dessen Implementation Guidelines ergänzen. Bis dahin nur, was ADR-0007 §3 schon festlegt:*

- Inhalt laut GDD Regel 17: je Stichtag des Spielers eine Abrechnung mit Saldo der Periode; je Ereignis „Angekündigt“, „Begonnen“, „Beendet“; KI `linie_kaufen` und `region_erschliessen` (Besitzer, Region bzw. Hub/Ziel). Kein Kredit, keine Spielerkommandos.
- Der Kern sammelt unabhängig von einem Abnehmer und vom Puffer; headless darf er sammeln, der Zeitraffer liest nur im Web-Bau.
- Fragen für den Nachtrag: Methode und Rückgabetyp; Obergrenze im Kern bis zum Abholen; ob der Kern Zusammenfassungen verwirft, sobald der Zeitraffer sie in `logbuch` übernommen hat; Saldo je Periode aus Wirtschaft oder Kern.
- Die Übernahme in `logbuch` geht über die Eingangsschnittstelle aus Story 009.

---

## Out of Scope

- Story 009: Haltung F7.
- Story 016: Darstellung der Zeilen.

---

## Files

- Kern-Teil unter `src/kern/` (geplant; Datei nach ADR-Nachtrag, Freigabe des Koordinators nötig, weil der Kern geteilt ist)
- `src/anzeige/zeitraffer/logbuch_quelle.gd` (geändert)
- `tests/integration/zeitraffer/logbuch_gleich_bei_ueberspringen_test.gd` (neu)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/zeitraffer/logbuch_gleich_bei_ueberspringen_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: ADR-0007-Nachtrag zu den Zusammenfassungen (noch nicht geschrieben); `production/epics/zeitraffer/story-005-abnehmer-am-ereignisstrom-und-tipp.md`, `production/epics/zeitraffer/story-009-logbuch-haltung-und-verworfen.md`
- Unlocks: `production/epics/zeitraffer/story-014-rueckkehr-halbblatt-inhalt-und-groesse.md`, `production/epics/zeitraffer/story-016-logbuch-filter-eintragsarten-und-nur-lesen.md`
