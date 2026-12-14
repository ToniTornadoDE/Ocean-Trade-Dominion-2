# Story 017: Drosselung, Battery API und Aufheben

> **Epic**: Host
> **Status**: Complete
> **Layer**: Foundation
> **Type**: Logic
> **Estimate**: S (bis 4 h)
> **Manifest Version**: 2026-12-12
> **Last Updated**: 2026-12-14

## Context

**GDD**: `design/gdd/simulationskern.md` (Edge Cases „Host meldet gedrosselt“)
**Requirement**: Drosselung nach ADR-0003 §7; kein eigenes Host-TR

**ADR Governing Implementation**: ADR-0003: Host, Hauptschleife und Web-Plattform
**ADR Decision Summary**: Wo es eine Battery API gibt (etwa Chromium), fragt der Host `navigator.getBattery()` über `JavaScriptBridge` ab, hört auf `levelchange` und `chargingchange` und meldet unter `akku_min_pm` (Platzhalter 200 ‰) ohne Laden `gedrosselt`. Nach `drossel_pause_s` (Platzhalter 120 s) gibt der Host Kontrollverläufe für ein Probefenster frei; liegt der Durchsatz dann unter der Schwelle, endet `gedrosselt`. Bei der Battery API endet der Zustand mit Laden oder einem Stand ab `akku_min_pm`.
**ADR Version**: 2026-12-12

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Callbacks aus `JavaScriptBridge.create_callback` als Felder halten, genau ein `Array`-Parameter. Der Akkustand kommt als JavaScript-Zahl und wird an der Grenze in Promille als `int` umgerechnet. Safari bietet die Battery API nicht; dort fehlt sie ohne Fehler.

**Control Manifest Rules (this layer)**:
- Required: Battery API nur, wo vorhanden; Akkustand in Promille als `int`.
- Required: Aufheben nach `drossel_pause_s` mit Probefenster.
- Forbidden: Kein Zugriff auf `JavaScriptBridge` außerhalb des Hosts.

---

## Acceptance Criteria

- [x] Mit einer injizierten Battery-Quelle (Stand 199 ‰, nicht ladend) gilt `gedrosselt`; bei 200 ‰ oder bei Laden nicht (Grenzwerte 199 und 200).
- [x] Fehlt die Battery API (Quelle meldet „nicht vorhanden“), bleibt dieser Weg ohne Wirkung und ohne Fehler; der Zustand folgt allein dem Proxy aus Story 016.
- [x] Nach `drossel_pause_s` startet ein Probefenster; liegt der Durchsatz darin unter der Schwelle, endet `gedrosselt`, sonst bleibt es und das nächste Probefenster startet nach `drossel_pause_s` (Fake-Uhr).
- [x] Der Akkustand wird beim Eintreffen in Promille umgerechnet (0,2 → 200) und als `int` gehalten.

---

## Implementation Notes

- `HostAkku` (`src/host/host_akku.gd`) kapselt `getBattery` und die Ereignisse; die Brücke ist injizierbar.
- Ob das Probefenster dem Kern Kontrollverläufe „freigibt“ oder nur den Zustand ändert, ist in ADR-0001 beschrieben; die Story setzt nur den Host-Zustand.

---

## Out of Scope

- Durchsatz-Proxy und 30-Hz-Deckel: Story 016
- Wirkung im Kern (Epic Simulationskern)
- Dauerlast-Messung (Prüfpunkt A)

---

## Files

- `src/host/host_akku.gd`
- `src/host/drosselung.gd`
- `tests/unit/host/host_drosselung_akku_test.gd`

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Logic
**Required evidence**: `tests/unit/host/host_drosselung_akku_test.gd` — must exist and pass.

**Status**: [x] `tests/unit/host/host_drosselung_akku_test.gd` — 19 Tests grün

---

## Dependencies

- Depends on: `production/epics/host/story-016-drosselung-durchsatz-proxy.md`
- Unlocks: None

---

## Completion Notes

**Completed**: 2026-12-14. Kein AC hängt am iPhone (Safari hat keine Battery API; AC-2 deckt das per Quelle „nicht vorhanden“).

**Belege**: AC-1 `test_ac1_*` (199/200, Laden, Ende, neben Proxy); AC-2 `test_ac2_*`; AC-3 `test_ac3_*` (Pause, Probefenster, Halten, Aufheben, Grenze auf das Bild); AC-4 `test_ac4_*`.

**Entscheidungen**: (1) Die Pause zählt als Summe der gemeldeten `frame_us` (wie das Fenster, ADR-0003 §4), keine Wanduhr; „Fake-Uhr“ ist der Wert von `frame_us` im Test. (2) `Drosselung.Werte` bekommt die optionalen Felder `pause_s` und `akku_min_pm` (0 = aus, bisheriges Verhalten); Schlüssel `drossel_pause_s` und `akku_min_pm`. (3) `probefenster_aktiv()` zeigt dem Host das Probefenster; was der Kern damit freigibt, ist nicht Teil der Story.

**Offen (außerhalb der Dateiliste)**: `assets/data/host/host_werte.json` und `src/host/host_werte.gd` tragen `drossel_pause_s` und `akku_min_pm` noch nicht; `src/host/host.gd` bindet `HostAkku` noch nicht an die Drosselung (Befund an Bahn H/Koordinator). Der Web-Zweig von `HostAkku` (`getBattery`, Ereignisse) ist headless nicht ausführbar und braucht einen Chromium-Lauf (nicht Teil der ACs).

**Unabhängiges Review (2026-12-14, Sprint 17 Teil B)**: Offen, nicht BLOCKING. Der Web-Zweig von `HostAkku` (JavaScriptBridge) ist headless ungeprüft. Das `getBattery().then(...)` hat keinen Ablehnungszweig: Wird das Promise abgelehnt (etwa durch Permissions-Policy), meldet `HostAkku` nie „nicht vorhanden“. Der Akku-Weg bleibt dann ohne Wirkung, was dem Fehlzustand entspricht, aber nicht geloggt wird. Prüfen im Browser-Lauf.
