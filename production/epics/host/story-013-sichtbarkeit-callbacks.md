# Story 013: Sichtbarkeit, Callbacks und Sicherungsanstoß über den Kern

> **Epic**: Host
> **Status**: Ready
> **Layer**: Foundation
> **Type**: Integration
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: —

## Context

**GDD**: `design/gdd/simulationskern.md` (Zustandstabelle Pausiert; Edge Cases „Tab und Abbruch“) und `design/gdd/zeitraffer-rueckkehr-logbuch.md`
**Requirement**: `TR-zeitraffer-010`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

**ADR Governing Implementation**: ADR-0003: Host, Hauptschleife und Web-Plattform
**ADR Decision Summary**: Der Host meldet sich über `JavaScriptBridge` an `document.visibilitychange` und `pagehide` an und hält die Callbacks als Felder. Im Callback selbst ruft er `Kern.sichtbarkeit_setzen(false)`; der Kern geht nach Pausiert und **schreibt** Platz und `zuletzt_aktiv` über `SpeicherPort`. Der Host ruft `SpeicherPort` dafür nicht selbst. Bei Sichtbar ruft er `sichtbarkeit_setzen(true)`.
**ADR Version**: 2026-12-12

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: `JavaScriptBridge.create_callback` muss in einem Feld gehalten werden, sonst wird die Referenz freigegeben und der Callback nie gerufen; jede Callback-Funktion hat genau einen `Array`-Parameter. Ob der Callback in Safari vor dem Einfrieren läuft, ist **zu prüfen** (Story 022).

**Control Manifest Rules (this layer)**:
- Required: Im Callback selbst `Kern.sichtbarkeit_setzen(false)`, nicht erst im nächsten Bild.
- Required: Callbacks als Felder halten; genau ein `Array`-Parameter.
- Forbidden: Der Host ruft `SpeicherPort` nicht selbst; Sichern beim Verstecken ist nie der einzige Weg, Daten zu bestätigen.

---

## Acceptance Criteria

- [ ] Ein eingespeistes Versteckt-Signal ruft `Kern.sichtbarkeit_setzen(false)` genau einmal, ohne weitere Iteration (Test mit Fake-Kern, Aufruf-Protokoll, kein `_process` dazwischen).
- [ ] Der Host ruft in diesem Fall `SpeicherPort` nicht; ein Scan-Test belegt, dass `src/host/` keinen Aufruf von `SpeicherPort` enthält (Ausnahme: die Verdrahtung in Story 009/010).
- [ ] Ein Sichtbar-Signal ruft `sichtbarkeit_setzen(true)`; `ist_sichtbar()` (Story 011) folgt dem Zustand.
- [ ] Die Callbacks liegen in Feldern des Host und haben genau einen `Array`-Parameter; ein Test prüft die Signatur.
- [ ] Headless fehlt die Anmeldung stillschweigend nicht: Der Host meldet beim Start, ob er sich angemeldet hat (Log-Zeile), damit „nicht angemeldet“ von „angemeldet“ unterscheidbar ist.

---

## Implementation Notes

- Die Anbindung an `JavaScriptBridge` liegt hinter einer kleinen Klasse `HostSichtbarkeit` (`src/host/host_sichtbarkeit.gd`), die im Test ein Signal einspeist (ADR-0003 §6: „Tests dürfen das Signal einspeisen“).
- Zwei Ereignisse (`visibilitychange` und `pagehide`) können kurz hintereinander kommen; mehrfaches Versteckt-Signal ist für den Kern ungefährlich, der Host meldet aber nur Zustandswechsel.
- Das Verhalten des Kerns bei besuch_pause_s (neues „Öffnen“) liegt im Kern (AC-40, Epic Simulationskern); der Host liefert nur den Wechsel.
- **Entscheidung TD 2026-12-14 (Sprint 17 V1):** Eine fehlende Anmeldung der Sichtbarkeits-Callbacks ist **kein** Startfehler: Sie setzt kein `Ergebnis.fehler`, ruft weder `fehler_senke` noch einen `FehlerPort` und lässt den Start gelingen (headless ist sie der Normalfall). Die Log-Zeile aus dem letzten AC geht über eine injizierbare Callable (Muster `protokoll_senke`), damit der Test sie ohne `print` prüft. Tritt in dieser Story ein echter Startfehler hinzu, setzt sie ihn über die Hilfe aus host/015 AC-B1. Grund und Verworfenes: host/015, „Entscheidung TD 2026-12-14 (Sprint 17 V1)“.

---

## Out of Scope

- Lücken-Erkennung und Fristen: Story 014
- Messung, ob der Callback vor dem Einfrieren läuft: Story 022
- Der Zustand Pausiert und die Sicherung im Kern (Epic Simulationskern)

---

## Files

- `src/host/host_sichtbarkeit.gd`
- `src/host/host.gd`
- `tests/integration/host/host_sichtbarkeit_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**: `tests/integration/host/host_sichtbarkeit_test.gd` — must exist and pass.

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/host/story-008-host-knoten-hauptschleife.md`, `production/epics/host/story-011-host-dienste-fuer-darstellung.md`; `production/epics/simulationskern/story-019-zustandsmaschine-und-annahmeregeln.md`, `production/epics/simulationskern/story-050-kern-zusammenfuehrung-fork-strom-sonde.md` (`sichtbarkeit_setzen`, Zustand Pausiert)
- Unlocks: `production/epics/host/story-014-luecken-erkennung-und-fristen.md`, `production/epics/host/story-022-spike-visibilitychange-safari.md`
- Vermerk 2026-12-14 (technical-director): Die Epic-Kante ist auf die Stories eingeengt, die diese Story fachlich braucht. Grund: Zustandsmaschine mit Pausiert liefert Kern-Story 019, `sichtbarkeit_setzen` im zusammengeführten Kern Story 050. Die Epic-Kante hielt die Story bis zum Abschluss aller Stories des Ziel-Epics gesperrt.
