# ADR-0007: Darstellung: Lesesichten, Ereignisstrom, Render-on-Demand

## Status

Proposed

> **Who may move this to `Accepted`: the user, or `technical-director` on the
> user's explicit confirmation. No other agent, and no skill on its own.**
>
> Bedingung laut `architecture.md` („Required ADRs“): Nutzerfreigabe. Die Platzwahl-Verteilung wird beim Bau der Karte gemessen und bestätigt.

## Date

2026-11-23

## Last Verified

2026-11-23

## Decision Makers

godot-specialist (Agent, Entwurf); Nutzer entscheidet über Accepted

## Summary

Die Darstellungsschicht (Karte, Zeitraffer, Entscheidungs-Oberfläche, Identität, Einstieg) braucht feste Lesewege zum Kern, ohne in den Zustand zu schreiben, und sie muss im Single-Thread-Web neben dem Rechnen in ein 16,6-ms-Bild passen. Entschieden ist: Die Darstellung liest je Bild genau einen unveränderlichen Snapshot mit Snapshot-ID über `LesesichtPort` und den Ereignisstrom über `EreignisstromPort`, nur die Entscheidungs-Oberfläche schreibt über `KommandoPort`, die Karte zeichnet nur bei Bedarf, und die Platzwahl läuft in Schritten über mehrere Bilder mit gekürzter Kern-Scheibe.

## Engine Compatibility

| Field | Value |
|-------|-------|
| **Engine** | Godot 4.7.2 (`.godot-sdk/`, Web-Export) |
| **Domain** | UI / Input / Rendering |
| **Layer** | Presentation |
| **Knowledge Risk** | HIGH — Eingabe-Geräte-IDs (4.7) und doppelter Fokus (4.6) liegen nach dem Wissensstand des Modells |
| **References Consulted** | `docs/engine-reference/godot/VERSION.md`, `breaking-changes.md`, `deprecated-apis.md`, `current-best-practices.md`, `modules/web-export.md`; `docs/architecture/architecture.md`; `docs/architecture/tr-baseline-vorlaeufig.md` Teil C und Spike-Befunde; `docs/architecture/adr-0001-simulationskern.md`; `docs/architecture/adr-0003-host-hauptschleife-web-plattform.md`; GDD-Abschnitte aus `simulationskern.md`, `karte-und-netzdarstellung.md`, `zeitraffer-rueckkehr-logbuch.md`, `entscheidungs-oberflaeche.md` |
| **Post-Cutoff APIs Used** | `InputEvent.DEVICE_ID_MOUSE` (32) und `InputEvent.DEVICE_ID_KEYBOARD` (16), seit 4.7; doppelter Fokus seit 4.6 mit `Control.grab_focus(hide_focus)` und `Control.has_focus(ignore_hidden_focus)`; `Control.focus_behavior_recursive` (4.5, rekursives Sperren); `Control.accessibility_live` (Typ `AccessibilityServer.AccessibilityLiveMode` seit 4.7); 2D-Linien ohne Antialiasing-Saum (4.7, Verhaltensänderung). Die Namen und Werte sind im installierten 4.7.2 headless geprüft (2026-11-23); ihr Verhalten im Web ist nicht geprüft. |
| **Verification Required** | (1) Dauer der Platzwahl am Referenzgerät (KN OQ-1). (2) Echter Wert von `render_us` (Spike 2 nutzte den Platzhalter 6 000). (3) Ob der doppelte Fokus Druckzustand und Wahl wie in EO beschrieben zeigt (EO OQ-9, UI-Spike). (4) Ob aus Touch nachgebildete Maus-Ereignisse im Web `DEVICE_ID_EMULATION` (−1) tragen. Alle vier sind **zu prüfen**. |

## ADR Dependencies

| Field | Value |
|-------|-------|
| **Depends On** | ADR-0001 (Ports `LesesichtPort`, `EreignisstromPort`, `KommandoPort`, Snapshot-Regel); ADR-0003 (Host-Takt, Render-on-Demand, `bildkosten_anmelden`, `zeichnen_angekuendigt`); ADR-0005 (Lesesichten der Fachsysteme); ADR-0002 (Journal-Bestätigung, auf die die Oberfläche wartet) |
| **Enables** | Spätere ADR „Web-Plattform-Bündel“; ADR-0008 (Log-Lesesicht für die Test-Messung) |
| **Blocks** | Epics der Presentation-Schicht: Karte und Netzdarstellung, Zeitraffer/Rückkehr/Logbuch, Entscheidungs-Oberfläche, Reederei-Identität (UI), Einstieg |
| **Ordering Note** | Die Platzwahl-Verteilung gilt vorläufig, bis die Messung beim Bau der Karte sie bestätigt. Das Web-Plattform-Bündel muss vor `/create-epics` der Presentation-Schicht entschieden sein (KN OQ-4, EO OQ-1 und OQ-2). |

## Context

### Problem Statement

Mehrere Approved-GDDs widersprechen sich bei den Lesewegen: Der Kern sagt, Karte und Oberfläche lesen ihn nicht und Statusmeldungen laufen über den Spielstand (Kern Z.458), die Oberfläche aber sendet Kommandos direkt und erhält „Zustand Live“ (EO L145, W1). Der Zeitraffer „gibt an den Kern nichts“ (Kern L111), meldet aber `t_lauf` als Rechengrenze (W2). Die Test-Messung liest das Kern-Log (TM L61, W3). Dazu passen Platzwahl (bis 16 ms) und Rechenscheibe (8,6 ms) nicht gemeinsam in ein 16,6-ms-Bild (O2).

### Current State

Es gibt keinen Produktionscode. `architecture.md` legt die Ports und die vollständige Sender-Liste fest; diese ADR macht daraus verbindliche Regeln für die Darstellung.

### Constraints

- Single-Thread-Web: Darstellung und Kern teilen sich den Hauptthread (ADR-0003).
- Die Darstellung darf nie in den Zustand schreiben (KN AC-12, Architektur-Invarianten).
- iOS liefert Touch-IDs wie `-160538692`; ein Finger darf nie als Index 0 angenommen werden (Spike 1).
- Mit 4.7 melden Maus und Tastatur nicht mehr Gerät 0 (`breaking-changes.md`).

### Requirements

- Ein Bild, ein Snapshot: alle Ebenen eines Bildes aus demselben Snapshot (KN Regel 2, AC-13).
- Render-on-Demand: `welle_fps` 10, `rumpf_fps` 1, 0 ohne Bewegung; beim Ziehen mindestens 55 FPS (KN Regel 16, AC-8, AC-33).
- Treffer-Meldung im selben Bild wie das Ende des Tipps (KN AC-34); Wahl im nächsten Bild sichtbar (EO L434).
- Kein Bild des Zeitraffer-Laufs über 33 ms (ZR AC-35, vorläufig).
- Prüfen beim Öffnen und bei jedem Snapshot; nach dem Senden Warten auf die Journal-Bestätigung (EO Regeln 9 und 11).

## Decision

### 1. Lesen nur über Snapshots

- Nach `Kern.bild()` (ADR-0003, Host läuft zuerst) holt jeder Darstellungsknoten in seinem `_process` genau einmal `LesesichtPort.snapshot()` und liest in diesem Bild nur aus diesem Objekt.
- Ein Snapshot ist unveränderlich und trägt eine streng steigende `snapshot_id: int`. Der Kern baut ihn nur neu, wenn sich der Zustand seit dem letzten Snapshot geändert hat (`snapshot_wenn_neu`, `architecture.md` Data Flow 1).
- Lesesichten der Fachsysteme (ADR-0005) liefern Kopien oder Packed Arrays. Ein Schreiben in eine Rückgabe ändert den Zustand nicht (KN AC-12, Kern AC-33).
- Die Darstellung darf Darstellungszustand halten (Kamera, Auswahl, offene Sheets, Lauf-Uhr), aber nie Spielzustand.

### 2. Schreiben nur über die Entscheidungs-Oberfläche

- Die Entscheidungs-Oberfläche (EO) ist die einzige Darstellungskomponente mit Zugriff auf `KommandoPort`.
- EO ruft `kommando_pruefen` beim Öffnen eines Sheets und bei jeder neuen `snapshot_id`, solange ein Sheet offen ist (EO Regel 9). Bei unveränderter `snapshot_id` prüft EO nicht erneut.
- Nach `kommando_senden` sperrt EO alle Primärknöpfe, bis `kommando_bestaetigt` oder `kommando_abgelehnt` eintrifft (EO Regel 11). Nach `sichern_verzug_ms` zeigt EO „Wird gesichert“. Es ist immer nur ein Kommando unterwegs.
- Den Kern-Status (Laden, Nachholen, Live, Pausiert und Gründe wie „Sichern hängt“ oder „woanders geöffnet“) liest EO über `LesesichtPort.kern_status()`, nicht über den Spielstand. Meldungen, die dem Spielstand gehören (etwa „nicht gesichert“ als Band), liest EO weiter über die Lesesicht des Spielstands. Das ist eine **Folge-Änderung Kern Z.458**.
- Karte, Zeitraffer, Identität (UI) und Einstieg erhalten keine Referenz auf `KommandoPort`. Ein Architektur-Scan prüft das (KN AC-12).

### 3. Zeitraffer über `EreignisstromPort` mit Gegendruck

- Der Zeitraffer meldet sich beim Lauf-Beginn als Abnehmer an (`abonnieren`) und meldet je Bild `t_lauf_melden(t_lauf)` (ZR Regel 3 und 4, Kern Regel 24).
- Er entnimmt Ereignisse im Pull-Verfahren je Bild (`entnehmen(max_n)` als `PackedInt64Array`, 6 Werte je Ereignis), nicht über ein Signal je Ereignis. So bleibt die Bildzeit begrenzt.
- Ein Tipp, Überspringen oder reduzierte Bewegung führt zu `abmelden()`; der Kern leert den Puffer und hebt die Grenze auf (ZR Regel 7).
- Der Kern hängt dabei nicht vom Zeitraffer ab: `EreignisstromPort` ist ein Port des Kerns, und `t_lauf` ist ein Wert, den ein beliebiger Abnehmer meldet. Das ist eine **Folge-Änderung Kern L111 und L114**.
- Das Signal „Öffnen“ und den Nachholfortschritt liest der Zeitraffer aus `kern_status()`.

### 4. Log-Lesesicht für die Test-Messung

- Die Test-Messung liest Käufe mit Spielzeit über `LesesichtPort.log_lesen(ab_index, max_n)`, eine Lesesicht mit Kopien der Log-Einträge (`architecture.md` Data Flow 7). Sie sendet nichts.
- Der Architektur-Scan aus TM AC-2 unterscheidet Lesen (`log_lesen`) und Schreiben (`KommandoPort`). Das ist eine **Folge-Änderung TM L61**.

### 5. Render-on-Demand der Karte

- `application/run/low_processor_mode` ist dauerhaft an (ADR-0003). Die Karte ruft `queue_redraw()` nur in diesen Fällen auf:
  - neue `snapshot_id` mit sichtbarer Änderung;
  - ein Übergang läuft (Tween);
  - ein Finger zieht;
  - Bewegungstakt im Leerlauf nach der Formel `bildrate` (KN): `welle_fps` mit eigenem fahrendem Rumpf im Bild, sonst `rumpf_fps` bei irgendeinem fahrenden Rumpf, sonst 0.
- Den Bewegungstakt rechnet die Karte als ganzzahligen Abstand in Millisekunden (`1000 / welle_fps` bzw. `1000 / rumpf_fps`) und zählt ihn mit der Bildzeit `delta`. Ob `rumpf_fps` als Dezimalwert in der Datendatei stehen darf, regelt ADR-0004.
- Zwischen zwei Snapshots interpoliert die Karte nur fahrende Rümpfe (KN Regel 9).
- **Zusammenspiel mit ADR-0003:** Die Karte weiß im Bild N, ob sie im Bild N+1 zeichnen wird (Ziehen, Übergang, Takt fällig). Sie meldet das mit `Host.zeichnen_angekuendigt(true)`. Der Host rechnet dann mit `render_us` statt `render_leer_us`. Ein Rechentakt ohne Zeichnen bleibt Sache des Hosts; die Karte erzwingt nie ein Bild, um den Kern rechnen zu lassen.
- Im versteckten Tab zeichnet die Karte nichts, weil die Schleife steht. Nach der Rückkehr und bei einem Snapshot, der in der Zeit zurückspringt, erscheint das neue Bild ohne Übergang (KN Edge Cases).

### 6. Platzwahl gegen Rechenscheibe

**Entscheidung: Die Platzwahl läuft in Schritten über mehrere Bilder, und in jedem dieser Bilder wird die Kern-Scheibe um denselben Betrag gekürzt.**

- Ändert ein neuer Snapshot die Geometrie (KN Regel 11), startet die Karte im nächsten Bild einen Platzwahl-Lauf für diesen Snapshot.
- Je Bild rechnet sie Häfen in derselben festen Reihenfolge wie ein Lauf am Stück, bis `platzwahl_bild_us` (neu, Klasse B der Darstellung, Platzhalter 4 000 µs) verbraucht ist. Ein Hafen wird nie geteilt. Das Ergebnis muss mit dem eines Laufs am Stück übereinstimmen; ein Test prüft das.
- Im Bild davor meldet die Karte `Host.bildkosten_anmelden(platzwahl_bild_us)`. Der Host kürzt das Kern-Budget, aber nie unter `budget_min_us` (ADR-0003).
- Bis der Lauf fertig ist, zeichnet die Karte weiter den alten Snapshot samt alter Platzwahl. Erst dann wechselt sie auf den neuen Snapshot und die neue Platzwahl. So gilt „Ein Bild, ein Snapshot“ für die Karte weiter.
- Kommt während eines Laufs ein weiterer Snapshot mit geänderter Geometrie, beginnt der Lauf für den neuesten Snapshot neu.
- **Rechnung mit Platzhaltern:** 16 ms Platzwahl ergeben 4 Bilder. Die Karte liegt dann höchstens rund 5 Bilder (etwa 83 ms) hinter dem Snapshot, den die EO schon zeigt. Das ist kürzer als der Platzwahl-Übergang von 150 ms (KN Regel 11 und Übergangstabelle).
- In einem Bild mit Platzwahl-Schritt ersetzt der Schritt einen gleich großen Teil der Kern-Scheibe. Die Summe aus Rendering, Kern-Scheibe, Platzwahl und Reserve bleibt deshalb so groß wie in einem Bild ohne Platzwahl. Der Zeitraffer-Lauf hält so auch die 33-ms-Grenze (ZR AC-35).
- **Messbedarf:** Dauer eines Platzwahl-Laufs am Referenzgerät (KN OQ-1), echter Wert von `render_us`, Zahl der Bilder über 16,6 ms beim Bestätigen einer neuen Linie. Gemessen wird beim Bau der Karte; die Messliste bleibt unverändert.

### 7. Eingabe (Godot 4.6 und 4.7)

- Die Karte verarbeitet Berührungen als `InputEventScreenTouch` und `InputEventScreenDrag`. Sie merkt sich die `index` des ersten Fingers beim Aufsetzen und ignoriert alle anderen (KN Regel 14).
- Ereignisse werden nach Typ erkannt. Wo Maus und Tastatur getrennt werden müssen, vergleicht der Code `event.device` mit `InputEvent.DEVICE_ID_MOUSE` bzw. `InputEvent.DEVICE_ID_KEYBOARD`, nie mit `0` (`deprecated-apis.md`).
- `input_devices/pointing/emulate_mouse_from_touch` bleibt an (Standard), weil die `Control`-Knoten der EO Berührungen über nachgebildete Maus-Ereignisse erhalten. Die Karte verwirft Maus-Ereignisse mit `event.device == InputEvent.DEVICE_ID_EMULATION`, damit kein Tipp doppelt zählt. Dass Web-Touch diese ID trägt, ist **zu prüfen**.
- **Doppelter Fokus (4.6):** Wahl und Druckzustand der EO sind eigener Darstellungszustand, kein Godot-Fokus. Der Fokusring dient nur der Tastatur (Leertaste und Escape beim Zeitraffer, ZR Zugänglichkeit). Wo Code den Fokus setzt, ohne ihn anzuzeigen, nutzt er `grab_focus(true)`. Das Verhalten am Gerät klärt der UI-Spike (EO OQ-9).
- **Eingabe-Sperre:** Ein zentraler Knoten `EingabeSperre` in der Darstellung regelt den Vorrang der Sperren aus Lauf, Querformat, Einstieg-Schritt, Senden und „woanders geöffnet“ (O11, EO Zustandstabelle). Gesperrte Bereiche setzen `focus_behavior_recursive` bzw. `mouse_filter` rekursiv; die genaue Vorrangfolge übernimmt der Knoten aus EO, Abschnitt „Lauf, Querformat und ein stehender Einstieg-Schritt“.
- Die Live-Region des Zeitraffers nutzt `Control.accessibility_live` (ZR Zugänglichkeit). Ob AccessKit im Web wirkt, gehört in das Web-Plattform-Bündel.

### 8. Nicht Teil dieser ADR

Die spätere ADR „Web-Plattform-Bündel“ entscheidet: Zoom und Gesten sperren (KN OQ-4), Safe Area (EO OQ-1), Systemgeste Zurück (EO OQ-2), Bildschirmtastatur (EO Regel 13 gegen das Namensfeld der Identität), iOS-Erkennung, `prefers-reduced-motion` und AccessKit im Web.

### Architecture Diagram

```
 Host._process (zuerst)  ──▶ Kern.bild() ──▶ Snapshot #n (unveränderlich)
        ▲  bildkosten_anmelden / zeichnen_angekuendigt (für Bild n+1)
        │
 ┌──────┴────────────────── Darstellung (danach, gleiches Bild) ─────────────────┐
 │ Karte ── LesesichtPort.snapshot() ── Platzwahl in Schritten ── queue_redraw?   │
 │ Zeitraffer ── EreignisstromPort: abonnieren, t_lauf_melden, entnehmen ──┐     │
 │ EO ── LesesichtPort.kern_status() ── KommandoPort: pruefen / senden      │     │
 │ Messung ── LesesichtPort.log_lesen()                                     │     │
 │ EingabeSperre ── Vorrang der Sperren                                     ▼     │
 └──────────────────────────────────────────────────── t_lauf als Gegendruck ────┘
```

### Key Interfaces

```gdscript
# vom Kern bereitgestellt (ADR-0001); Signaturen für die Darstellung
class_name LesesichtPort extends RefCounted
func snapshot() -> Snapshot                        # unveränderlich, snapshot_id streng steigend
func kern_status() -> KernStatus                   # zustand, grund, arbeit_offen, oeffnen_seit, fortschritt
func log_lesen(ab_index: int, max_n: int) -> Array[LogEintrag]   # Kopien, nur Lesen

class_name EreignisstromPort extends RefCounted
func abonnieren() -> bool
func t_lauf_melden(t_lauf: int) -> void
func entnehmen(max_n: int) -> PackedInt64Array     # 6 Werte je Ereignis
func abmelden() -> void

# Darstellung → Host (ADR-0003)
func bildkosten_anmelden(us: int) -> void
func zeichnen_angekuendigt(ja: bool) -> void
```

### Implementation Guidelines

- Jeder Darstellungsknoten **muss** in einem Bild nur aus einem einzigen Snapshot lesen.
- Nur die EO **darf** eine Referenz auf `KommandoPort` halten.
- Die Darstellung **darf nie** Kern-Interna, den Spielstand-Adapter oder `JavaScriptBridge` direkt nutzen.
- Die Karte **darf nie** je Bild oder beim Ziehen eine Platzwahl starten (KN AC-14).
- Ein Platzwahl-Schritt **muss** vorher mit `bildkosten_anmelden` angemeldet werden.
- Eingabecode **darf nie** `event.device == 0` oder Touch-Index 0 annehmen.
- Der Zeitraffer **muss** Ereignisse im Pull-Verfahren entnehmen und `t_lauf` in jedem Bild melden, solange er angemeldet ist.

## Alternatives Considered

### Alternative 1: Platzwahl am Stück, Kern-Scheibe in diesem Bild auf `budget_min_us`

- **Description**: Ein Bild rechnet die ganze Platzwahl, der Kern bekommt nur das Mindestbudget.
- **Pros**: Einfacher; kein Teilergebnis.
- **Cons**: 16 ms + 2 ms Mindestbudget + Rendering überziehen das Bild sicher; der Zeitraffer kann die 33-ms-Grenze reißen.
- **Estimated Effort**: Geringer.
- **Rejection Reason**: Hält das Bildbudget nicht.

### Alternative 2: Statusmeldungen weiter über den Spielstand (Kern Z.458 wörtlich)

- **Description**: Die EO liest den Kern-Status aus der Spielstand-Lesesicht.
- **Pros**: Keine Folge-Änderung im Kern.
- **Cons**: Der Spielstand müsste Kern-Zustände spiegeln, die er nicht besitzt; zwei Quellen für Live.
- **Estimated Effort**: Ähnlich.
- **Rejection Reason**: Widerspricht der Port-Struktur aus `architecture.md`.

### Alternative 3: Fassade „Besuchsdienst“ zwischen Kern und Zeitraffer

- **Description**: Ein eigener Dienst vermittelt Ereignisstrom und `t_lauf`.
- **Pros**: Der Kern-Text bliebe unverändert.
- **Cons**: Zusätzliche Schicht ohne eigene Logik.
- **Estimated Effort**: Höher.
- **Rejection Reason**: Ein deklarierter Port leistet dasselbe.

## Consequences

### Positive

- W1, W2 und W3 sind aufgelöst; jeder Leseweg ist ein deklarierter Port.
- Die Karte hält „Ein Bild, ein Snapshot“ auch während der Platzwahl.
- Das Bildbudget bleibt bei Platzwahl und Zeitraffer eingehalten.

### Negative

- Die Karte liegt bei einer Geometrieänderung einige Bilder hinter der EO.
- Die Platzwahl braucht einen Test auf Gleichheit zwischen Lauf am Stück und Lauf in Schritten.

### Neutral

- Drei Folge-Änderungen in Approved-GDDs (Kern Z.458, Kern L111/L114, TM L61).

## Risks

- **Platzwahl dauert deutlich länger als 16 ms.** *Gegenmaßnahme:* Mehr Schritte; liegt die Verzögerung über 150 ms, entscheidet der Nutzer über eine einfachere Platzwahl.
- **Der doppelte Fokus zeigt beim Tippen einen Fokusring.** *Gegenmaßnahme:* `grab_focus(true)` und eigener Druckzustand; UI-Spike.
- **Nachgebildete Maus-Ereignisse tragen im Web eine andere Geräte-ID.** *Gegenmaßnahme:* Die Karte verarbeitet nur Touch-Typen; Maus nur auf dem Desktop mit `DEVICE_ID_MOUSE`.
- **Snapshot-Erzeugung ist teuer.** *Gegenmaßnahme:* Nur bei geändertem Zustand; Packed Arrays mit Copy-on-Write (Spike 2: flache Kopie 4 µs).

## GDD Requirements Addressed

| GDD System | Requirement | How This ADR Addresses It |
|------------|-------------|--------------------------|
| TR-karte-001 (provisional) | Karte liest nur Lesesichten, schreibt nie | Abschnitte 1 und 2; Architektur-Scan |
| TR-karte-002 (provisional) | Ein Bild, ein Snapshot; Interpolation nur fahrender Rümpfe | Abschnitte 1, 5 und 6 |
| TR-karte-003 (provisional) | Render-on-Demand mit `welle_fps`, `rumpf_fps`, 0 | Abschnitt 5 |
| TR-karte-004 (provisional) | Nur der erste Finger, Touch-ID merken | Abschnitt 7 |
| TR-karte-006 (provisional) | Platzwahl nur bei geänderter Geometrie, ≤ 16 ms | Abschnitt 6 |
| TR-karte-007 (provisional) | ≥ 55 FPS beim Ziehen, Treffer im selben Bild | Abschnitte 5 bis 7; Leerlauf ohne Takt-Deckel (ADR-0003) |
| TR-karte-010 (provisional) | Versteckter Tab zeichnet nichts, Rückkehr ohne Übergang | Abschnitt 5 |
| TR-zeitraffer-002 (provisional) | Abnehmer am Ereignisstrom, `t_lauf` je Bild | Abschnitt 3 |
| TR-zeitraffer-006 (provisional) | Tipp beendet den Lauf: Abnehmer ab, Puffer leer | Abschnitt 3 |
| TR-zeitraffer-009 (provisional) | Kein Lauf-Bild über 33 ms | Abschnitt 6 (gekürzte Scheibe) |
| TR-zeitraffer-012 (provisional) | Live-Region `accessibility_live` | Abschnitt 7 |
| TR-oberflaeche-001 (provisional) | 17 liest keinen Kernzustand; Live-Status | Abschnitt 2 über `kern_status()` |
| TR-oberflaeche-002 (provisional) | `kommando_pruefen` beim Öffnen und je Snapshot | Abschnitt 2 |
| TR-oberflaeche-003 (provisional) | Warten auf Journal-Bestätigung, ein Kommando unterwegs | Abschnitt 2 |
| TR-oberflaeche-004 (provisional) | Gesperrt außerhalb von Live | Abschnitt 2 |
| TR-oberflaeche-010 (provisional) | Wahl im nächsten Bild sichtbar | Abschnitte 5 und 7 |
| TR-oberflaeche-012 (provisional) | Doppelter Fokus (4.6) | Abschnitt 7 |
| TR-einstieg-008 (provisional) | Zentrale Eingabe-Sperre | Abschnitt 7, `EingabeSperre` |
| TR-messung-001 (provisional) | Messung sendet nie | Abschnitt 4 |
| TR-messung-006 (provisional) | Lesezugriff auf das Kern-Log | Abschnitt 4, `log_lesen` |
| TR-karte-005, TR-karte-009, TR-oberflaeche-007, TR-oberflaeche-008, TR-oberflaeche-009, TR-identitaet-005, TR-identitaet-009 (provisional) | Zoom, Safe Area, Zurück-Geste, Tastatur | Nicht entschieden; spätere ADR „Web-Plattform-Bündel“ |

## Performance Implications

- **CPU**: Platzwahl höchstens `platzwahl_bild_us` je Bild; Snapshot nur bei Änderung; Zeitraffer-Entnahme im Pull-Verfahren.
- **Memory**: Ein alter und ein neuer Snapshot gleichzeitig während der Platzwahl; Ereignispuffer höchstens 3,1 MB (Kern, `ereignis_puffer`).
- **Load Time**: Keine Wirkung.
- **Network**: Keine Wirkung.

## Migration Plan

Es gibt keinen Bestandscode.

**Rollback plan**: Scheitert die Platzwahl in Schritten (etwa weil das Ergebnis vom Lauf am Stück abweicht), gilt Alternative 1 mit Mindestbudget, und der Nutzer entscheidet über die Bildüberzüge.

## Validation Criteria

- KN AC-8, AC-12, AC-13, AC-14, AC-33 und AC-34; ZR AC-6 und AC-35; EO AC-14, AC-16 und AC-17.
- AC-Vorschlag „Platzwahl in Schritten“: Für `KN_M` ergeben ein Lauf am Stück und ein Lauf mit `platzwahl_bild_us` = 1 000 dieselbe Platzwahl.
- AC-Vorschlag „Ein Kommando-Halter“: Ein Architektur-Scan findet `KommandoPort` nur unter `src/anzeige/oberflaeche/`.
- Messung beim Bau der Karte: Platzwahl-Dauer, `render_us`, Bilder über 16,6 ms beim Bestätigen einer neuen Linie.

## Related

- ADR-0001 (Simulationskern) — Ports und Snapshot-Regel.
- ADR-0003 (Host, Hauptschleife und Web-Plattform) — Takt, Render-on-Demand, Bildkosten.
- ADR-0005 (Modulvertrag) — Lesesichten der Fachsysteme.
- ADR-0008 (Test- und Messinfrastruktur) — Log-Lesesicht.
- `docs/architecture/architecture.md`; `docs/architecture/tr-baseline-vorlaeufig.md` (W1, W2, W3, W6, O2, O11)

### GDD-Folge-Änderungen (Freigabe je GDD durch den Nutzer)

- `simulationskern.md` Z.458: EO sendet über `KommandoPort` und liest den Kern-Status über `LesesichtPort`; Statusmeldungen des Spielstands bleiben beim Spielstand.
- `simulationskern.md` L111 und L114: Zeitraffer nutzt `EreignisstromPort` und meldet `t_lauf`; keine Abhängigkeit des Kerns vom Zeitraffer.
- `test-messung.md` L61: Log über `log_lesen` (Log-Lesesicht).
- `karte-und-netzdarstellung.md` Regel 11 und AC-34: Platzwahl darf über mehrere Bilder laufen; 16 ms gelten als Summe.
- `karte-und-netzdarstellung.md` Tuning: neuer Wert `platzwahl_bild_us` (Platzhalter 4 000).
