# Story 010: `FakeSpeicher` mit Fehlermodi

> **Epic**: Simulationskern
> **Status**: Complete
> **Layer**: Foundation
> **Type**: Logic
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-13

## Context

**GDD**: `design/gdd/simulationskern.md` (Acceptance Criteria: AC-41, AC-45, AC-60, AC-61, AC-66, AC-73, AC-75, AC-77, AC-78)
**Requirement**: `TR-kern-003`, `TR-kern-011`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Die Integrationstests zum Speichern und Laden brauchen einen Speicher, der Fehler gezielt erzeugt. `FakeSpeicher` erbt von `SpeicherPort` und führt Generation, Plätze und Journal wie der echte Speicher, ohne Festplatte. Der Spielstand-Epic baut den `FakeAdapter` für seine eigene Logik; das ist ein anderer Baustein (er sitzt hinter dem echten `SpeicherPort`). Diese Story baut den Fake auf der Kern-Seite des Ports. Es gibt kein GDD-AC für den Fake; ADR-0008 §3 verlangt einen Unit-Test je Modus.

**ADR Governing Implementation**: ADR-0008: Test- und Messinfrastruktur (§3 Fake-Host); Verhalten des Speichers: ADR-0002
**ADR Decision Summary**: `FakeSpeicher` hat dieselbe Schnittstelle wie der IndexedDB-Adapter und kennt die Modi normal, scheitern, nie antworten, verspätet bestätigen und Platz beschädigen. Zwei Kern-Instanzen können sich einen Fake teilen.
**ADR Version**: 2026-12-07 (ADR-0008), 2026-12-12 (ADR-0002)

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Konkrete Unterklasse einer `@abstract`-Basisklasse; `mock()` nie auf `SpeicherPort` selbst. Asynchrone Rückmeldungen laufen als vom Test gesteuerte Rückrufe, nicht über echte Zeit.

**Control Manifest Rules (this layer)**:
- Required: Jeder Fehlerfall-Test für einen Fake-Speicher-Modus enthält die Gegenprobe ohne Fehler
- Required: Der Fake führt Generation, Plätze und Journal wie der echte Speicher
- Forbidden: Dateisystem, Netzwerk, Datenbank in Unit-Tests

---

## Acceptance Criteria

*Aus ADR-0008 §3 (kein GDD-AC für den Fake selbst):*

- [ ] Jeder Modus ist je Aufruf einstellbar: normal (bestätigt sofort), scheitern (Journal- oder Platz-Schreiben), nie antworten, verspätet bestätigen, Platz beschädigen.
- [ ] Zwei Kern-Instanzen können einen `FakeSpeicher` teilen; eine höhere Generation einer Instanz ist für die andere beim nächsten Versuch sichtbar.
- [ ] Der Fake beansprucht beim Laden die nächsthöhere Generation, hält das Journal mit Log-Index und Generation je Eintrag und löscht einen beschädigten Eintrag samt allen dahinter.
- [ ] Je Modus gibt es einen Unit-Test mit Gegenprobe ohne Fehler.

---

## Implementation Notes

- Der Fake wird nicht aus dem Spielstand-Epic importiert, damit die Kern-Tests nicht von dessen Reihenfolge abhängen. Prüfe vor Beginn, ob das Spielstand-Epic ein gemeinsames Stück liefert, und verweise dann darauf (offener Punkt im Abschlussbericht).
- Die Zustände des Fakes sind sichtbar für Tests (Journal lesen, Plätze lesen, Bytegleichheit prüfen), damit „beide Plätze bleiben bytegleich“ (AC-42, AC-46) prüfbar ist.

---

## Out of Scope

- Spielstand-Epic: `FakeAdapter`, echte Platzkodierung (`LWSS`)

---

## Files

- `tests/support/fakes/fake_speicher.gd`
- `tests/unit/simulationskern/simulationskern_fake_speicher_test.gd`

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**:
- Logic: `tests/unit/simulationskern/simulationskern_fake_speicher_test.gd` — must exist and pass

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `story-005-ports-uhr-scheibe-speicher.md`
- Unlocks: `story-019-zustandsmaschine-und-annahmeregeln.md`, `story-027-journal-vor-wirkung.md`, `story-029-laden-und-platzwahl.md`

## Completion Notes
**Completed**: 2026-12-13
**Criteria**: 4/4 passing (`simulationskern_fake_speicher_test.gd`, Suite grün)
**Deviations**: Advisory: (1) ADR-0008 §3 skizziert 4 Modi, die Prosa 5, der Fake hat 8 (zusätzlich WOANDERS_GEOEFFNET, NICHT_VERFUEGBAR, SPEICHER_VOLL; Obermenge, die ADR-Skizze nennt nur die Form). (2) `journal_kuerzen(log_ende)` ist exklusiv (entfernt Index < log_ende; `log_ende` = nächster freier Index laut Spielstand-GDD); der Port-Doc-Kommentar sagt nur "bis". (3) Die Prüfung "beide Plätze enthalten sie" (Regel 9) macht der Fake nicht, sie gehört dem Spielstand. (4) Der Port-Doc-Kommentar nennt `speicher_voll`; der Fake hatte keinen Modus dafür, ergänzt im Review (`SPEICHER_VOLL`; bei `welt_anlegen` meldet er `gescheitert`, weil `welt_angelegt` den Wert nicht kennt). (5) Modi, die für eine Aufrufart nichts bedeuten (z. B. BESCHAEDIGEN auf KLEIN), fielen still auf NORMAL; jetzt `assert`. Offen: Gemeinsames Stück mit dem Spielstand-Epic (`FakeAdapter`) gibt es nicht, der Fake steht für sich.
**Test Evidence**: `tests/unit/simulationskern/simulationskern_fake_speicher_test.gd`
**Reviewed by**: lead-programmer (manuelles /code-review: APPROVED WITH SUGGESTIONS, ohne Engine-Helfer)

## Calls beyond the design
- `journal_kuerzen` entfernt Einträge unter `log_ende` (exklusiv) · kept 2026-12-13
- Plätze wählt der Fake selbst (ungültiger, sonst niedrigere Sicherungsnummer), weil `platz_schreiben` keinen Platz übergibt · kept 2026-12-13
- `SPEICHER_VOLL` bei `welt_anlegen` meldet `gescheitert` · kept 2026-12-13
