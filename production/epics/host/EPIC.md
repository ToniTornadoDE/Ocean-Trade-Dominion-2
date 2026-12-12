# Epic: Host

> **Layer**: Foundation
> **GDD**: keines; Anforderungen aus `design/gdd/simulationskern.md` (Uhr, Scheibenbudget, Sichtbarkeit) und ADR-0003
> **Architecture Module**: `src/host/` (Host)
> **Status**: Ready
> **Stories**: Not yet created — run `/create-stories host`

## Overview

Dieses Epic baut unter `src/host/` die einzige Schicht, die Godot-Knoten, Uhr und Browser-Ereignisse kennt. Ein einziger Host-Knoten besitzt die Hauptschleife, treibt den knotenfreien Kern aus `_process` mit einem gemessenen Scheibenbudget und injiziert `UhrPort` und `ScheibenPort` (ADR-0003). Er erkennt Sichtbarkeit, Drosselung und Akku, regelt den Leerlauf über `low_processor_mode` und `Engine.max_fps`, ohne offene Rechenarbeit auszuhungern, und verdrahtet Kern, Spielstand und Presentation. Als Schnittstelle zu anderen Epics liefert er den Welt-Seed (TR-kern-015), das Budget für das Nachholen in Zeitscheiben (TR-kern-008, TR-kern-013) und den Sicherungsanstoß beim Verstecken (TR-spielstand-005, TR-spielstand-006); diese Anforderungen stehen in den Epics `simulationskern` und `spielstand`. Das Web-Plattform-Bündel (Zoom, Safe Area, Bildschirmtastatur, AccessKit, PWA) gehört **nicht** zu diesem Epic.

## Governing ADRs

| ADR | Decision Summary | Engine Risk |
|-----|------------------|-------------|
| ADR-0003: Host, Hauptschleife und Web-Plattform | Ein Host-Knoten besitzt die Hauptschleife, treibt den Kern aus `_process` mit einem Scheibenbudget in Wanduhr-µs des Hauptthreads, liefert Uhr, Sichtbarkeit, Drosselung und Akku und regelt den Leerlauf über Render-on-Demand. Accepted (2026-12-11) mit Revisionsklausel „Messung an Prüfpunkt A“ (Dauerlast, Web-Verhalten E4, E5). | HIGH |

## GDD Requirements

| TR-ID | Requirement | ADR Coverage |
|-------|-------------|--------------|
| TR-messung-002 | Host-Eingänge: Wanduhr UTC, Zeitzonen-Offset (Web: `Date.getTimezoneOffset`, Vorzeichen umgekehrt, fehlt er, gilt 0) und Build-Kennung. Der Kern sieht keine Wanduhr. | ADR-0003 ✅ |
| TR-zeitraffer-010 | Sichtbarkeit: Ist der Tab im Lauf kürzer als `besuch_pause_s` versteckt, ruhen Lauf-Uhr und Rechnen. Ist er länger versteckt, beginnt ein neues „Öffnen“ einen neuen Lauf ab `t_lauf`, und `gesehen_bis_s` rückt nicht vor. | ADR-0003 ✅ |
| TR-messung-009 | Der Export-Build muss eine Versionskennung (≤ 32 B) setzen, die das Spiel zur Laufzeit lesen kann. | ADR-0003 ⚠️ teilweise: ADR-0003 benennt die Build-Kennung als Host-Eingang (weiter in ADR-0008), aber wie der Export sie setzt, regelt keine ADR; „Build und Auslieferung“ nennt sie nicht. |

Abdeckung: 2 von 3 Anforderungen sind durch Accepted-ADRs voll gedeckt, 1 nur teilweise (Quelle: `docs/architecture/requirements-traceability.md`, Stand 2026-12-11).

Diese drei TR-IDs gehören fachlich zu Messung und Zeitraffer; ihre Umsetzung liegt im Host-Code, deshalb stehen sie hier, und die späteren Epics von Messung und Zeitraffer führen sie nicht erneut auf. Entscheidung vom 2026-12-12: TR-nachweis-007, TR-prognose-008, TR-karte-003, TR-karte-010 und TR-schiffe-008 zeigen zwar auch auf ADR-0003, gehören aber in die Epics ihrer Systeme (Nachweis, Prognose, Karte, Schiffe). Der Host liefert dafür nur den Rahmen: Scheibenbudget, Bildkosten, `zeichnen_angekuendigt` und den Stillstand im versteckten Tab.

## Untraced Requirements

⚠️ 1 requirement in host have no full Accepted-ADR coverage. Its stories will be written with no governing ADR for the missing part. Run `/architecture-decision` first if they need a decision, or go on and accept the gap.

- **TR-messung-009** (⚠️ teilweise): Wie der Export-Build die Versionskennung setzt, entscheidet keine ADR. Passende Stelle ist die geplante ADR „Build und Auslieferung“ (`architecture.md`, Abschnitt „Später“).

## Offene Punkte vor Stories

- **R3, dritter Web-Preset für den Testbuild:** Der Abbruchtest am iPhone erreicht heute kein Export-Preset. Der dritte Web-Preset muss vor der ersten Spielstand-Story in ADR-0003 §1 eingetragen werden; der Host besitzt Export und Auslieferung nach ADR-0003 §1 (Gate-Check 2026-12-12, Bedenken 3).
- **Web-Plattform-Bündel nicht in diesem Epic:** Zoom und Gesten, Safe Area, Bildschirmtastatur, AccessKit und PWA (Web-Manifest, Service Worker, Offline-Start) brauchen eine eigene ADR vor den Presentation-Epics. Dazu gehören auch TR-einstieg-003 und TR-einstieg-004, deren Text oder ADR-Zuordnung zwar den Host nennt, die aber diesem Bündel zugeordnet sind.
- **Ungemessene Budgets:** `draw_call_limit` (heute `null`) und `memory_ceiling_mb` (512 als Annahme) in `project.yaml` werden aus dem ersten Bau-Profil gesetzt (Gate-Check 2026-12-12, Bedenken 5).
- **Prüfungen aus ADR-0003 am Build:** Verhalten von `_process` mit `low_processor_mode=true` im Web, Drosselung über `Engine.max_fps`, synchroner `visibilitychange`-Callback vor dem Einfrieren in Safari und 30-Hz-Drosselung im iOS-Stromsparmodus sind noch zu prüfen. Die Grenzwerte der Revisionsklausel „Messung an Prüfpunkt A“ fehlen in `production/estimates/pruefpunkt-a-messliste.md`.

Erledigte Klarstellung: Beim Verstecken ruft der Host `Kern.sichtbarkeit_setzen(false)` und ruft `SpeicherPort` nicht selbst auf; den Platz und `zuletzt_aktiv` schreibt nur der Kern (Commit 3395718b, ADR-0003 §6).

## Definition of Done

- Every story implemented, reviewed and closed with `/story-done`
- Every requirement listed above verified against ADR-0003 and the cited sections of design/gdd/simulationskern.md
- Logic and Integration stories have passing tests in the test root (`tests/unit/host/`, `tests/integration/host/`)
- Visual/Feel and UI stories have retained screenshots in `production/qa/evidence/`
  (a lead sign-off too for Visual/Feel)
