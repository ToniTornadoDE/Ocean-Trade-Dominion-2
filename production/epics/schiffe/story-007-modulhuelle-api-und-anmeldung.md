# Story 007: Modulhülle `Schiffe`, `SchiffeApi` und Anmeldung beim Kern

> **Epic**: Schiffe und Reisen
> **Status**: Ready
> **Layer**: Core
> **Type**: Logic
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: wird von /dev-story gesetzt

## Context

**GDD**: `design/gdd/schiffe-und-reisen.md` (Detailed Design: Vertrag mit dem Simulationskern; Kommandos; Interactions)
**Requirement**: `TR-schiffe-003`, `TR-schiffe-004`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Das System tritt beim Kern nur als Unterklasse von `Fachsystem` auf. Diese Story baut die Hülle: Schlüssel `schiffe`, Version 1, die Ereignisarten `liegezeit_ende`, `abfahrt` und `ankunft` nur als Namen, die Kommandoart `schiffszahl_setzen` nur als Name, die Anmeldung über `modul_registrieren` an der dritten Stelle der Systemordnung und die abstrakte Schnittstelle `SchiffeApi`, die andere Systeme rufen (`kai_zugewiesen`, `schiff_anlegen`). Fachlogik kommt in den Folgestories.

**ADR Governing Implementation**: ADR-0005: Fachsystem-Modulvertrag (§1, §4, §5, §8)
**ADR Decision Summary**: Jedes Fachsystem erbt von `Fachsystem`, meldet Arten nur mit Namen an und erhält seine Abhängigkeiten per Konstruktor als schmale `*Api`-Objekte, nur in den Richtungen der Matrix. Journal und Kommando-Log kodieren die Kommandoart als Namen, nie als Nummer (Befund K1, 2026-12-12).
**ADR Version**: 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: `@abstract` steht als Annotation in eigener Zeile vor `class_name`; abstrakte Methoden haben keinen Rumpf. Jede Überschreibung mit typisierter Rückgabe hat in allen Pfaden ein explizites `return` (4.7). `mock()` nie auf `SchiffeApi` selbst.

**Control Manifest Rules (this layer)**:
- Required: Jedes Fachsystem erbt von `Fachsystem`; Abhängigkeiten per Konstruktor, nur als `*Api`
- Required: Ereignisarten und Kommandoarten nur mit Namen; IDs, Phasen und Nummern stehen nie im Code
- Forbidden: Kein Fachsystem nennt eine konkrete Klasse eines anderen; kein `OS`, `Time`, `Engine`, `Node`
- Forbidden: Godot-Signale, `call_deferred`, Autoloads, Ereignisbus

---

## Acceptance Criteria

*Aus `design/gdd/schiffe-und-reisen.md` (AC-12, Vertrag mit dem Simulationskern) und ADR-0005:*

- [ ] **AC-12** GIVEN die Kommandoregistrierung, WHEN sie gelesen wird, THEN enthält `kommandoarten()` für dieses System genau `&"schiffszahl_setzen"`; `schiff_anlegen` ist kein Eintrag. `schiffszahl_setzen` nimmt kein einzelnes Schiff, keinen Zielhafen und keine Abfahrt entgegen, und Spieler und KI nutzen denselben Eintrag.
- [ ] GIVEN die Hülle, WHEN `schluessel()`, `version()` und `ereignisarten()` gelesen werden, THEN sind sie `&"schiffe"`, 1 und genau `&"liegezeit_ende"`, `&"abfahrt"`, `&"ankunft"`; der Quelltext enthält weder die Phasen 20, 30, 40 noch die Nummer 10 der Kommandoart.
- [ ] GIVEN die Hülle und Testsysteme für die übrigen acht Stellen, WHEN sie in beliebiger Reihenfolge über `Kern.modul_registrieren` angemeldet werden, THEN steht `schiffe` in der Systemordnung an dritter Stelle, und der Start gelingt.
- [ ] GIVEN der Konstruktor, WHEN der Quelltext des Systems gescannt wird, THEN nennt er nur `LiniennetzApi`, `FrachtApi` und `EngpassApi` sowie `Lesesicht`-Klassen und keine konkrete Klasse eines anderen Fachsystems. Die Umsetzung des Ports `UmlaufQuelle` aus Story 035 ist die einzige weitere Port-Klasse eines anderen Systems, die Schiffe nennen darf; die Matrix in ADR-0005 §8 kennt diese Richtung noch nicht (offener Punkt für den `technical-director`).

---

## Implementation Notes

- Dateien: `src/systeme/schiffe/schiffe_system.gd` (Klasse `SchiffeSystem extends Fachsystem`) und `src/systeme/schiffe/api/schiffe_api.gd` (`@abstract`), nach dem Muster des Epics `liniennetz`.
- Erlaubte Aufrufe von Schiffe (Matrix, ADR-0005 §8): Liniennetz (`abfahrt_reservieren`, `abfahrt_erfolgt`, `abfahrten_neu`, `abfahrt_storniert`), Fracht (`ladung_holen`, `ladung_abgeben`, `ladung_zurueck`, `linie_bedient`), Engpass (`kai_anfragen`, `kai_freigeben`, `kai_verlassen`). Die Rückrufe `kai_zugewiesen`, `takt_geaendert` und `linie_aufgeloest` bietet `SchiffeApi` an.
- Die Methoden der Hülle, die noch keine Fachlogik haben, sind Rümpfe mit explizitem `return`. Sie werden von den Folgestories gefüllt.
- Der Kern lehnt beim Start doppelte Kommandoarten ab; ein Test bildet das mit einem zweiten System nach, das `schiffszahl_setzen` meldet.

---

## Out of Scope

- Story 008: `abschnitt_schreiben`, `abschnitt_lesen` und `kopieren`
- Story 011: Prüfkette von `schiffszahl_setzen`
- Story 015 bis 026: Ereignisbehandlung und die Rückrufe

---

## Files

- `src/systeme/schiffe/schiffe_system.gd`
- `src/systeme/schiffe/api/schiffe_api.gd`
- `tests/unit/schiffe/schiffe_modulhuelle_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/schiffe/schiffe_modulhuelle_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `story-005-datenmodell-schiff-posten-reise.md`; `production/epics/simulationskern/story-008-fachsystem-basis-und-modul-registrieren.md`, `production/epics/simulationskern/story-011-testsysteme-und-ki-stub.md` (`Fachsystem`, `modul_registrieren`, Testsysteme); `production/epics/liniennetz/story-005-modulhuelle-api-und-anmeldung.md` (`LiniennetzApi`), `production/epics/fracht/story-002-modulgeruest-und-api.md` (`FrachtApi`)
- Unlocks: `story-008-zustandsabschnitt-schreiben-lesen-kopieren.md`, `story-010-schiff-anlegen.md`, `story-011-schiffszahl-setzen-pruefkette.md`
- Vermerk 2026-12-13 (technical-director): Die Abhängigkeit auf das ganze Epic `simulationskern` ist auf die Stories eingeengt, die diese Story fachlich braucht. Grund: `Fachsystem` und `modul_registrieren` liefert Kern-Story 008, die Testsysteme Kern-Story 011. Die Epic-Kante hielt die Story bis zum Abschluss aller Kern-Stories bis 043 gesperrt.
- Vermerk 2026-12-13 (technical-director): Die Abhängigkeit auf Epic `engpass` ist gestrichen. Sie bildete mit `production/epics/engpass/story-003-modulhuelle-api-und-anmeldung.md` einen Zyklus, obwohl diese Story `EngpassApi` weder nennt noch aufruft: `SchiffeApi` deklariert `kai_zugewiesen(schiff)` ohne Bezug auf `EngpassApi`, und alle Aufrufe von Schiffe an Engpass liegen in den Stories 015 bis 026 (Out of Scope), die über Story 006 auf Engpass Story 003 warten. Die Richtung Engpass Story 003 → diese Story bleibt bestehen, denn die Engpass-Hülle holt im Hook `apis_verdrahten` eine typisierte `SchiffeApi`. Die Hülle dieser Story holt `EngpassApi` noch nicht; das geschieht in der ersten Story, die Engpass aufruft (Story 016). Die Formulierung „per Konstruktor“ in ADR Decision Summary, Control Manifest Rules und AC 3 ist seit dem Nachtrag vom 2026-12-12 zu ADR-0005 §1 überholt: APIs anderer Fachsysteme holt ein System im Hook `apis_verdrahten(register)` über das `ApiRegister`, der Konstruktor erhält nur Ports und Objekte des Hosts. Der Scan aus AC 3 gilt als Obergrenze für den gesamten Quelltext des Systems. Aus demselben Grund sind die Abhängigkeiten auf die ganzen Epics `liniennetz` und `fracht` auf deren API-Stories eingeengt, denn Liniennetz Story 028 wartet auf das ganze Epic `schiffe` und Fracht Story 019 auf das ganze Epic `engpass`.
