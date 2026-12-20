# Story 003: Modulhülle des Nachweises, `NachweisPort` und Anmeldung durch den Host

> **Epic**: Nachweis
> **Status**: Complete
> **Layer**: Feature
> **Type**: Integration
> **Estimate**: M (etwa 1 Tag)
> **Manifest Version**: 2026-12-19
> **Last Updated**: 2026-12-20 (umgesetzt, In Review)

## Context

**GDD**: `design/gdd/nachweis.md` (Interactions with Other Systems; Regel 6, letzter Satz: Eintrag in `verwaltung`)
**Requirement**: `TR-nachweis-010` (Persistenz in `verwaltung`, Format der Fensterdaten); Aufrufweg aus `TR-nachweis-004`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Der Kern ruft den Nachweis nur über `NachweisPort` (`src/kern/ports/nachweis_port.gd`); heute gibt es dafür nur das Test-Double `TestNachweis`. Der Host kann schon einen Port anmelden (`Host.nachweis_anmelden`, host/010), bekommt im Produktionsstart aber keinen. Diese Story legt die Klasse `Nachweis` unter `src/systeme/nachweis/` an, die alle Port-Methoden umsetzt, und lässt den Host sie vor dem Laden anmelden. Fachlogik folgt in den Stories 006 bis 018; hier entstehen Hülle, Fensterdaten-Format und Anmeldung.

**ADR Governing Implementation**: ADR-0006: Prognose- und Nachweis-Pipeline (§3 „Aufrufweg“, Wirkung der Aufrufe); ADR-0001: Simulationskern (Entscheidung 3, Key Interfaces `NachweisPort`); ADR-0005: Fachsystem-Modulvertrag (§7 Zeile Nachweis)
**ADR Decision Summary**: Der Nachweis implementiert `NachweisPort`; der Host meldet ihn vor dem Start des Ladens mit `Kern.nachweis_anmelden` an, höchstens einmal. Der Nachweis ist kein registriertes Fachsystem und hat keinen Zustandsabschnitt; seine Fensterdaten holt der Kern mit `fensterdaten_lesen()` und gibt sie nach dem Laden mit `zuruecksetzen(fensterdaten)` zurück, nach der Gründung mit `zuruecksetzen(null)`. Kein Aufruf ändert Simulationszustand oder Prüfsumme.
**ADR Version**: 2026-12-11 (ADR-0006); 2026-12-13 (ADR-0001); 2026-12-11 (ADR-0005)

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: `NachweisPort` ist `@abstract` (4.5); jede abstrakte Methode braucht eine Umsetzung mit explizitem `return` (4.7).

**Control Manifest Rules (Feature)**:
- Required: Nachweis implementiert `NachweisPort`; die Meldung `kommando_angenommen` ist ein Port-Aufruf und kein Hook des `Fachsystem`-Vertrags; der Nachweis ist kein registriertes Fachsystem und hat keinen Zustandsabschnitt (ADR-0006 §3, ADR-0005 §7).
- Required: Kontrollaufträge stehen in den Verwaltungsdaten und gehören nicht zur Prüfsumme.
- Forbidden: Der Nachweis sendet nie Kommandos und prüft keine (ADR-0005 §7, ADR-0001 Entscheidung 2).

---

## Acceptance Criteria

*Aus ADR-0006 §3 und `design/gdd/nachweis.md` (Regel 6), auf diese Story zugeschnitten:*

- [ ] **AC-1 Hülle.** `Nachweis` (`src/systeme/nachweis/nachweis.gd`) erbt von `NachweisPort` und setzt alle elf Methoden um. Ohne Fenster und ohne Aufträge liefert `naechste_grenze_s()` −1, `fensterdaten_lesen()` `null` („keine Fensterdaten“; der Kern schreibt den Platz-Abschnitt `fenster` nur bei einem Dictionary), und `kommando_angenommen` liefert eine leere Liste. Der Nachweis erbt nicht von `Fachsystem` und registriert keinen Abschnitt.
- [ ] **AC-2 Anmeldung.** Im Produktionsstart erzeugt der Host einen `Nachweis` und meldet ihn mit `Kern.nachweis_anmelden` an, bevor das Laden startet. Ein Integrationstest prüft die Reihenfolge Anmeldung vor `laden_starten` und dass eine zweite Anmeldung den Start scheitern lässt (`Host.FEHLER_NACHWEIS`).
- [ ] **AC-3 Fensterdaten im Rundlauf.** GIVEN ein Nachweis mit Fensterdaten, WHEN `zuruecksetzen(fensterdaten_lesen())` auf einem neuen Nachweis läuft, THEN liefert dessen `fensterdaten_lesen()` denselben Wertbaum (Dictionary mit `auftraege`, sobald ein Auftrag offen ist). `zuruecksetzen(null)` leert alle Fensterdaten. `fensterdaten_lesen()` ändert nichts. Die Liste `auftraege` enthält nur Paare `[t_z, eingriff_id]` der Aufträge, die der Nachweis noch offen führt (Format aus der Port-Doku, simulationskern/054 AC-B15).
- [ ] **AC-4 Keine Kommandos.** Ein Architektur-Scan findet in `src/systeme/nachweis/` keinen Bezug auf `KommandoPort`, `kommando_senden` oder `kommando_pruefen` und keinen Schreibzugriff auf Zustandsabschnitte.

---

## Implementation Notes

- Vorbild für die Hülle: `src/systeme/prognose/prognose.gd` (`Prognose extends PrognosePort`, kein Fachsystem).
- Der Host nimmt `eingaben.nachweis` heute schon an (`src/host/host.gd`, `nachweis_anmelden`); im Produktionsstart fehlt nur das Erzeugen. Die Eingaben, die der Nachweis später braucht (Stellschrauben aus Story 004, Leser der Prognose-Ablage aus Story 012), kommen über den Konstruktor, nicht über Singletons.
- Das Kontingent wendet der Kern an (`ZwischenstandAblauf._auftraege_ablegen` mit `KontrollPlaner.plaene`); der Nachweis gibt in Story 006 für jeden Eingriff einen Auftrag zurück.

---

## Out of Scope

- Story 006: Einträge und Aufträge bei `kommando_angenommen`.
- Story 008: Fensterlebenslauf (`zwischenstand_angelegt`, `fensterende_erreicht`, `zielzeit_bestaetigt`, `naechste_grenze_s`).
- Story 022: Größe und Inhalt der Fensterdaten im Spielstand.

---

## Files

- `src/systeme/nachweis/nachweis.gd` (neu)
- `src/host/host.gd` (Erzeugen und Anmelden im Produktionsstart)
- `tests/integration/nachweis/nachweis_modulhuelle_test.gd` (neu)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/nachweis/nachweis_modulhuelle_test.gd` — must exist and pass

**Status**: [x] Erstellt, 11 Fälle grün (2026-12-20)

---

## Dependencies

- Depends on: `production/epics/simulationskern/story-054-kern-zusammenfuehrung-rest.md`, `production/epics/host/story-010-host-anmeldungen-vor-dem-laden.md`
- Unlocks: `production/epics/nachweis/story-006-eintrag-und-kontrollauftraege.md`, `production/epics/nachweis/story-008-fensterlebenslauf-und-hauptwert.md`

---

## Completion Notes

- Umgesetzt: `src/systeme/nachweis/nachweis.gd` (alle zehn Port-Methoden samt `kontrolle_gestartet`, `besuch_begonnen`, `kommando_angenommen(..., wirkung, sichten)`), `Host.produktions_eingaben` setzt `e.nachweis = Nachweis.new()`; `_anmelden` meldet vor `laden_starten` an. Test: `tests/integration/nachweis/nachweis_modulhuelle_test.gd`.
- Entscheidung: `zuruecksetzen` übernimmt eine tiefe Kopie, verwirft Paare in `auftraege`, die nicht `[int, int]` sind, und leert bei Nicht-Dictionary. Weitere Schlüssel bleiben erhalten.
- Review-Änderung: `fensterdaten_lesen()` liefert `null`, solange kein Auftrag und kein weiterer Schlüssel vorliegt, sonst schriebe der Kern (`_fenster_abschnitt_anhaengen`) in jeden Platz einen leeren Abschnitt `fenster`. Der Port-Vertrag verlangt nur "ein Dictionary" fürs Format; Test-Doubles liefern ebenfalls null.
- `_ist_paar` verlangt TYPE_INT: Der Platz kodiert Zahlen binär (`PlatzKodierer`, TYPE_INT), kein JSON; der Kern prüft beim Laden selbst `is int` (`_auftraege_nach_laden_melden`). Die Ganzzahlen bleiben also Ganzzahlen.
- AC-4-Scan ist ein Rauchtest (Textsuche), kein vollständiger Architekturbeweis.
- Review und story-done: noch offen (Koordinator).
- Abschluss (Koordinator, 2026-12-20): Unabhängiges Review CHANGES REQUESTED (leerer Fenster-Abschnitt in jedem Platz; fensterdaten_lesen liefert jetzt null ohne Daten; AC-Wortlaut; Scan-Eintrag nachweis; Umbenennung der inneren Testklasse Nachweis); behoben. Volle Suite (suite-9): 4306 Fälle, 0 Fehler, Exit 0.
