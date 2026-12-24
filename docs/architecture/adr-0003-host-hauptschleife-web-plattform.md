# ADR-0003: Host, Hauptschleife und Web-Plattform

## Status

Accepted (2026-12-11)

> **Freigabe:** Der Nutzer hat am 2026-12-11 alle acht ADRs der ersten Runde gemeinsam freigegeben (gemeinsam wegen der gegenseitigen Typabhängigkeiten, Architektur-Review 2026-12-11, Befund I7). Vorher wurden die blockierenden Befunde I1 bis I5 und R1 behoben (Commits 24e22d57 und 10790f2c).
>
> **Revisionsklausel „Messung an Prüfpunkt A“ (Entscheidung des Nutzers 2026-12-10):** Die Messungen der Dauerlast und des Web-Verhaltens (E4, E5) an Prüfpunkt A (`production/estimates/pruefpunkt-a-messliste.md`) können diese ADR erneut öffnen. Verfehlt eine Messung ihr Budget, wird die ADR überarbeitet und erneut freigegeben oder durch eine neue ADR ersetzt.
>
> **Wer den Status ändern darf:** der Nutzer, oder `technical-director` auf ausdrückliche Bestätigung des Nutzers. Kein anderer Agent und kein Skill allein.

## Date

2026-11-23

## Last Verified

2026-12-24 — Nachtrag „Vorlauf der Gründung“ (§2; neuer Einstieg): Der Host setzt `vorlauf_s` in der `Gruendung`. Status bleibt Accepted; Nachtrag vom Nutzer freigegeben am 2026-12-24 („Ja“). Davor: 2026-12-22 — Nachtrag „Nachholen auf langsamen Geräten“ (§4; Anlass: 48 Stunden Nachholen dauerten bei 4-fach gebremster CPU rund 55 s, weil der Kern je Bild nur 1 bis 2 Ereignisse rechnete). Entscheidung des Nutzers 2026-12-22; Status bleibt Accepted.

2026-12-22 — Nachtrag „Lange Bilder zählen gekürzt“ (§6, Punkt „Fristen“; Anlass: Bei Bildern über etwa 300 ms lief `journal_frist_ms` ab, obwohl der Speicher arbeitete, und der Kern sperrte bis zum Neuladen). Status bleibt Accepted; Nachtrag vom Nutzer freigegeben am 2026-12-22.

2026-12-14 — Nachtrag Startfehler (Sprint 17 V1, Entscheidung TD 2026-12-14, Key Interfaces): `Host.starten` meldet Startfehler über `Ergebnis.fehler` als einzigen maschinenlesbaren Weg und zusätzlich genau einmal je Fehler an die injizierbare Senke `Eingaben.fehler_senke` (`func(art: StringName) -> void`, Standard `push_error`). Startfehler gehen nie über `Kern.fehler_melden` oder einen `FehlerPort`, weil E in der Prüfsumme steht. Umsetzung: host/story-015 AC-B1. Status bleibt Accepted; **vom Nutzer freigegeben am 2026-12-14**.

2026-12-13 — Nachtrag V7 (Entscheidung der Schnittstelle der sichtbaren Fristen, vor `host/story-014`): Der Host meldet je Iteration den Stand seines Zählers sichtbarer Zeit mit `Kern.sichtbare_zeit_setzen(ms)` und `Spielstand.sichtbare_zeit_setzen(ms)`; Kern und Spielstand vergleichen selbst mit `journal_frist_ms`, `platz_frist_ms` und `nachhol_sicherung_s`. Kein neuer Port, `UhrPort` bleibt unverändert (§6, Punkt „Fristen“). Umsetzung: host/story-014; Anwendung in simulationskern/story-028, spielstand/story-012, -032 und simulationskern/story-030. Status bleibt Accepted; Nachtrag vom Nutzer freigegeben am 2026-12-13.

2026-12-13 — Nachtrag V6 (Klarstellung nach Code, keine neue Entscheidung): Quelle des Zeitzonenversatzes ist `HostEingaenge.zeitzone_versatz_s()` mit `Date.getTimezoneOffset` im Web (Vorzeichen umgekehrt, sonst 0), wie TR-messung-002 verlangt und host/story-005 umgesetzt hat; der bisherige Wortlaut `Time.get_time_zone_from_system()` ist ersetzt (§3). Status bleibt Accepted; Nachtrag vom Nutzer freigegeben am 2026-12-13.

2026-12-12 — Festlegung aus dem Nachtrag zu ADR-0005 (§14; Gate-Check Production 2026-12-12, „Accepted Risks“): `UhrPort` bleibt für die sichtbaren Fristen unverändert; der Weg, auf dem Kern und Spielstand den Ablauf erfahren, folgt in einem späteren Nachtrag vor `host/story-014` (§6, Punkt „Fristen“). Keine Änderung einer Entscheidung. Status bleibt Accepted.

2026-12-12 — Befund R3 aus dem Re-Review (`architecture-review-2026-12-11.md`): drittes Web-Export-Preset `testbau` mit Testgerüst-Szene unter `tests/web/` (§1). Ergänzung ohne Änderung einer bestehenden Entscheidung; der Host übergibt `testbau` weiter immer als `false`. Status bleibt Accepted.

2026-12-12 — Klarstellung aus dem Gate-Check Pre-Production (TD-Empfehlung 2): Beim Verstecken schreibt der Kern Platz und `zuletzt_aktiv`, angestoßen durch `Kern.sichtbarkeit_setzen(false)`; der Host ruft `SpeicherPort` nicht selbst auf (§6). Keine Änderung einer Entscheidung. Status bleibt Accepted.

2026-12-11, zweiter Nachtrag (Befunde R1, R2 und R4 aus dem Re-Review in `docs/architecture/architecture-review-2026-12-11.md`, Abschnitt „Nachtrag: Re-Review der Korrekturen“: Anmeldung des `NachweisPort` mit `Kern.nachweis_anmelden` statt `FensterGrenzePort`, §2; `KernEinstellungen` als Parameter von `Kern._init`, §2; Messbau-Steuerung `src/host/messbau_steuerung.gd`, §1 und Key Interfaces; Status bleibt Proposed); davor 2026-12-11, Nachtrag (Befunde I1 und I2 aus `docs/architecture/architecture-review-2026-12-11.md`: Messbau setzt den eigenen Schalter `messbau`, `testbau` bleibt im Messbau aus, §1; Anmeldung des `FensterGrenzePort` vor dem Laden, §2; Status bleibt Proposed); davor 2026-12-11 (Folgeänderungen aus ADR-0002 §15/§16, ADR-0004 §4 und ADR-0007 §5: Messbau-Preset in §1; in §2 `HausfarbenLeser`, Anmeldung der `EigenabschnittQuelle` und Host-Teil der Gründung; Key Interfaces; Status bleibt Proposed); davor 2026-12-10 (Uhrweg I1, §2 und §3); davor 2026-11-23

## Decision Makers

godot-specialist (Agent, Entwurf); Nutzer entscheidet über Accepted

## Summary

Der Web-Build von „Ocean Trade Dominion“ läuft in einem einzigen Thread, und Rechnen, Zeichnen, Sichern und Eingabe teilen sich den Hauptthread. Diese ADR legt fest, dass ein einziger Host-Knoten die Hauptschleife besitzt, den knotenfreien Kern aus `_process` mit einem gemessenen Scheibenbudget treibt, Uhr, Sichtbarkeit, Drosselung und Akku erkennt und den Leerlauf über Render-on-Demand regelt, ohne die Rechenarbeit auszuhungern.

## Engine Compatibility

| Field | Value |
|-------|-------|
| **Engine** | Godot 4.7.2 (`.godot-sdk/`, Web-Exportvorlagen) |
| **Domain** | Core (Hauptschleife, Zeit, Plattform/Web) |
| **Layer** | Foundation |
| **Knowledge Risk** | HIGH — Web-Export und das Verhalten von `low_processor_mode` im Browser liegen nach dem Wissensstand des Modells (etwa 4.3) bzw. sind nur durch Spikes belegt |
| **References Consulted** | `docs/engine-reference/godot/VERSION.md`, `breaking-changes.md`, `deprecated-apis.md`, `current-best-practices.md`, `modules/web-export.md`; `prototypes/netz-web-spike-2026-11-08/SPIKE-NOTE.md` und `main.gd`; `prototypes/simulationskern-spike2-2026-11-09/SPIKE-NOTE.md`; Spike-3-Befunde über `tr-baseline-vorlaeufig.md` und `web-export.md`; `docs/architecture/architecture.md`; `docs/architecture/adr-0001-simulationskern.md` |
| **Post-Cutoff APIs Used** | Keine neue API aus 4.5 bis 4.7 ist tragend. Tragend sind ältere APIs mit Web-Verhalten, das nach dem Cutoff liegt oder nur gemessen ist: der Single-Thread-Export (`variant/thread_support=false`, ab 4.3), `JavaScriptBridge.create_callback` (Referenz muss gehalten werden, Spike 3) und `application/run/low_processor_mode` im Web (Spike 1). `@abstract` (4.5) wird für `UhrPort` und `ScheibenPort` genutzt, wie in ADR-0001 festgelegt. |
| **Verification Required** | (1) Läuft `_process` im Web-Export mit `low_processor_mode=true` im vollen `requestAnimationFrame`-Takt, auch wenn nichts gezeichnet wird? **Zu prüfen.** (2) Drosselt `Engine.max_fps` die Hauptschleife im Web? **Zu prüfen.** (3) Läuft ein `visibilitychange`-Callback aus `JavaScriptBridge` synchron, bevor Safari den Tab einfriert? **Zu prüfen.** (4) Drosselt der Stromsparmodus von iOS `requestAnimationFrame` auf 30 Hz? **Zu prüfen.** (5) Dauerlast laut Messliste. |

> **Geprüft am 2026-11-23 im installierten Godot 4.7.2 (headless):** `OS.low_processor_usage_mode` (true bei gesetzter Projekteinstellung), `OS.low_processor_usage_mode_sleep_usec` (Standard 6900), `Engine.max_fps` (Standard 0), `Node.process_priority`, `Time.get_unix_time_from_system()`, `Time.get_ticks_usec()` und `JavaScriptBridge` existieren. Das Verhalten im Browser ist damit nicht geprüft.

## ADR Dependencies

| Field | Value |
|-------|-------|
| **Depends On** | ADR-0001 (Simulationskern: definiert `UhrPort`, `ScheibenPort`, die Rangfolge der Rechenarbeit und das Signal `gedrosselt`); ADR-0002 (Spielstand: `SpeicherPort`, den der Host verdrahtet und beim Verstecken anstößt); ADR-0004 (Klasse-B-Datei, in der die neuen Host-Werte stehen) |
| **Enables** | ADR-0007 (Render-on-Demand und Bildkosten der Darstellung); ADR-0006 (Zurückstellen der Kontrollverläufe bei Drosselung); ADR-0008 (Host-seitige Messung: Wanduhr, Zeitzone, Build-Kennung); spätere ADRs „Web-Plattform-Bündel“ und „Offline-Start, Service Worker und PWA-Manifest“ |
| **Blocks** | Epic „Host und Hauptschleife“ sowie jede Story, die im Web-Build rechnet, zeichnet oder sichert |
| **Ordering Note** | Der Bau bis Prüfpunkt A stützt sich auf diesen Entwurf (Entscheidung des Nutzers vom 2026-11-23 zur Kern-ADR, sinngemäß übertragen). Accepted erst nach der Dauerlast-Messung. ADR-0001 wird parallel geschrieben; bei Abweichungen gilt ADR-0001 für die Rangfolge und diese ADR für Takt, Uhr und Erkennung. |

## Context

### Problem Statement

Der Web-Export läuft ohne Threads. Nachholen, Prognose, Kontrollverläufe, Zeichnen, Eingabe und das Sichern in IndexedDB teilen sich deshalb einen Hauptthread. Gleichzeitig will die Karte im Leerlauf kaum zeichnen, um Akku zu sparen (Render-on-Demand), während der Kern sein Scheibenbudget „je Bild“ verteilt. Dieser Widerspruch (W6 in `tr-baseline-vorlaeufig.md`) muss vor dem Bau des Hosts entschieden sein. Dazu kommen Safaris grobe Zeitauflösung, ein unzuverlässiges Verstecken-Signal und das Fehlen einer Battery API auf dem Referenzgerät.

### Current State

Es gibt noch keinen Produktionscode. Die Spikes zeigen:

- Spike 1 (`netz-web-spike`): `run/low_processor_mode=true` ergab im Leerlauf 2 gezeichnete Bilder je Sekunde und 60 FPS beim Ziehen. Der Spike-Code ruft selbst alle 0,5 s `queue_redraw()` auf und zählt `Engine.get_frames_drawn()`. Gezählt wurden also Zeichnungen; `_process` lief weiter, aber wie oft, wurde nicht gemessen.
- Spike 2: Bildzeit 16 641 µs, Scheibenbudget 8 641 µs, längste Scheibe 9 ms, 0 von 149 Scheiben über der Grenze. Der Timer in Safari löst 1 000 µs auf.
- Spike 3: Beim Verlassen bleiben Schreibvorgänge kaum erhalten (`pagehide` 0 von 68, `visibilitychange` 8 von 74; `freeze` und `resume` kamen nie).

### Constraints

- Nur Single-Thread-Export (`variant/thread_support=false`), denn Threads brauchen COOP/COEP-Header und sind ungeprüft (Spike 1, O6).
- Nur der Compatibility-Renderer (WebGL 2.0); Forward+ und Mobile laufen im Web nicht.
- HTTPS ist Pflicht: Auf dem iPhone startet der Build über HTTP nicht (Spike 1).
- Der Kern darf `Node`, `Time`, `OS`, `Engine` und `JavaScriptBridge` nicht verwenden (ADR-0001).
- Im versteckten Tab laufen `_process` und `_physics_process` nicht.
- Safari bietet keine Battery API.
- Die Zeitbox der Messliste gilt; diese ADR fügt der Messliste nichts hinzu.

### Requirements

- Spielzeit in ganzen Sekunden ab UTC-Epoche, nur über die injizierte Uhr (Kern Regeln 1 bis 3).
- Scheibenbudget je Bild nach `scheiben_budget_us = clamp(frame_us − render_us − reserve_us, budget_min_us, budget_max_us)` (Kern, Formulas); eine Scheibe darf höchstens `scheiben_budget_us + c_max_us` dauern (AC-52).
- Versteckter Tab: Kern nach Pausiert und sofortiger Sicherungsversuch (Kern Edge Cases „Tab und Abbruch“); die Journal-Frist zählt nur sichtbare Zeit (Kern Regel 11, AC-78).
- Render-on-Demand der Karte: `welle_fps` 10, `rumpf_fps` 1, 0 ohne Bewegung (KN Regel 16, AC-8, AC-33).
- Kontrollverläufe werden bei Drosselung oder niedrigem Akku zurückgestellt (ADR-0001, Entscheidung 3).

## Decision

### 1. Export und Auslieferung

- Export-Preset: `variant/thread_support=false`, `variant/extensions_support=false`, Renderer Compatibility.
- **Messbau-Preset (2026-12-11, ADR-0007 §5):** Ein zweites Web-Export-Preset für Messungen am Gerät trägt das Feature-Tag `messbau`. Der Host liest beim Start `OS.has_feature("messbau")` und übergibt daraus den Schalter `messbau` an Kern (`KernEinstellungen.messbau`, ADR-0008 §7) und Karte (`KarteSeams`, ADR-0007 §5). Im Spieler-Preset fehlt das Tag. **Messbau und Testbau sind getrennt (2026-12-11, Architektur-Review 2026-12-11, I1):** Im Messbau setzt der Host `KernEinstellungen.testbau = false`. Der Schalter `messbau` schaltet nur die Sonden aus ADR-0008 §7 (darunter die Kosten je Ereignisart, ADR-0005 Abschnitt 11) und den Seam `KarteSeams.zeichnen_erzwingen` frei, keine Invariantenprüfung nach jedem Ereignis oder Kommando, keinen Prüfsummenvergleich um `kommando_pruefen` und keinen anderen Seam. Der Host übergibt `testbau` immer als `false` (Spieler-Preset und Messbau); nur das Testgerüst übergibt `true`. Der Host setzt nie beide Schalter zugleich.
- **Testbau-Preset (2026-12-12, Architektur-Review 2026-12-11, R3):** Ein drittes Web-Export-Preset für Web-Testbauten trägt das Feature-Tag `testbau`. Seine Hauptszene ist eine Testgerüst-Szene unter `tests/web/`, nicht `Host`; das Preset nimmt `tests/web/` in den Export auf, die beiden anderen Presets schließen `tests/` aus. Die Testgerüst-Szene erzeugt Kern, Spielstand-Adapter und Fakes selbst und übergibt `KernEinstellungen.testbau = true` und `messbau = false`. Der Host übergibt `testbau` weiterhin immer als `false`; er ist in diesem Preset nicht die Hauptszene. Das Preset trägt Spielstand AC-38 (Web-Testbau mit Fake-Uhr gegen den IndexedDB-Adapter) und den Abbruchtest am iPhone (ADR-0002, Klausel „WebKit-Rollback-Test“). Der Golden-Run im Browser nutzt dieses Preset, wenn er einen Seam braucht, sonst das Spieler-Preset (ADR-0008 §5). Auslieferung wie alle Presets nur über HTTPS.
- **Messbau-Steuerung (2026-12-11, Re-Review R4; ADR-0008 §6 und §7):** Die Messbau-Steuerung ist die Klasse `MessbauSteuerung` in `src/host/messbau_steuerung.gd`. Der Host erzeugt sie nur bei `OS.has_feature("messbau")`, also nur, wenn er auch `KernEinstellungen.messbau = true` setzt. Sie hält die Sonden außerhalb des Kerns (Speicher-Sonde über `JavaScriptBridge`, Antwortzeit-Sonde an der Darstellung, ADR-0008 §7) und ruft als einziger Code außerhalb von `KarteSeams` `KarteSeams.zeichnen_erzwingen` (ADR-0007 §5). Sonden außerhalb des Kerns lesen `KernEinstellungen.messbau` nicht selbst; es gibt sie nur, wenn die Steuerung existiert, und die Steuerung entsteht nur im Messbau. Sie liegt im Host, weil nur der Host `OS` und `JavaScriptBridge` nutzen darf (§2).
- Auslieferung nur über HTTPS, auch für jeden Test am iPhone.
- Ein Web-Manifest mit `display: standalone` wird für die Home-Screen-App gebraucht (Spike 3: ein handgeschriebenes `manifest.json` genügte). Diese ADR benennt das nur. Service Worker, Offline-Start, Godots PWA-Option, Brotli und Cache-Busting gehören in die spätere ADR „Offline-Start, Service Worker und PWA-Manifest“.

### 2. Der Host ist der einzige Ort für Knoten, Uhr und Plattform

- Ein einziger Knoten `Host` (`src/host/host.gd`) ist die Wurzel der Hauptszene. Er besitzt die Hauptschleife und ist der einzige Code mit Zugriff auf `Time`, `OS`, `Engine` und `JavaScriptBridge`. Der Spielstand-Adapter aus ADR-0002 nutzt `JavaScriptBridge` ebenfalls, aber nur für IndexedDB.
- Der Host erzeugt Regeldaten, Spielstand-Adapter und Kern (`RefCounted`, ohne Knoten) und injiziert `HostUhr` (implementiert `UhrPort`) und `HostScheiben` (implementiert `ScheibenPort`). Dieselbe `HostUhr`-Instanz erhält auch der Spielstand (ADR-0002 §1, I1). Mit den Regeldaten übergibt der Host dem Kern den `HausfarbenLeser` aus `Darstellung.hausfarben()` (ADR-0004 §4), nie den Leser `Darstellung` selbst. Als letzten Parameter von `Kern._init` übergibt er eine `KernEinstellungen`-Instanz mit `testbau = false` und `messbau` aus dem Feature-Tag (§1; ADR-0001 Key Interfaces; 2026-12-11, Re-Review R2); dieselbe Instanz erhalten die Fachsysteme im Konstruktor.
- **Eigene Abschnitte (2026-12-11, ADR-0002 §15):** Bevor der Kern das Laden startet (`laden_starten`), meldet der Host beim Spielstand mit `eigenabschnitt_anmelden` die `EigenabschnittQuelle` von Einstieg, von Zeitraffer, Rückkehr, Logbuch (nur im Web-Build, nicht headless und nicht im Golden-Run) und von der Test-Messung an.
- **Port des Nachweises (2026-12-11, Architektur-Review 2026-12-11, I2; seit dem Re-Review R1 `NachweisPort` statt `FensterGrenzePort`; ADR-0001 Entscheidung 3, ADR-0006 §3):** Ebenfalls vor dem Start des Ladens meldet der Host den Nachweis, der `NachweisPort` implementiert, mit `Kern.nachweis_anmelden(port)` beim Kern an, genau einmal. So erreichen schon das erste Nachholen, die Wiedergabe der Eingriffe und `zuruecksetzen` nach dem Laden den Nachweis. Im Testgerüst übernimmt das Testgerüst diese Anmeldung.
- **Gründung (2026-12-11, ADR-0001 Entscheidung 7, ADR-0002 §16):** Die Bestätigung im Gründungsblatt oder im Bestätigungsstreifen „Neue Welt“ ruft `gruendung_bestaetigen(name, hausfarbe, heimathafen)`. Der Host merkt die Gründung vor, erzeugt den Welt-Seed (`Crypto.generate_random_bytes`, 4 Byte als int), setzt `vorlauf_s` aus der reinen Funktion von Investitionen (Fahrzeit der Startlinie zum gewählten Heimathafen, 0 ohne Startlinie; Nachtrag 2026-12-24) und ruft zu Beginn des nächsten `_process`, vor `Kern.bild()`, `Kern.welt_gruenden(gruendung)`. Die Hauptschleife läuft dabei weiter; die Sperre liegt im Kern, der bis `welt_angelegt` in Laden bleibt und Spielerkommandos ablehnt. Ist schon eine Gründung vorgemerkt oder offen, liefert der Dienst false.
- Der Host setzt `process_priority` auf einen niedrigeren Wert als jeder Darstellungsknoten. So läuft seine Kern-Scheibe in jedem Bild vor der Darstellung, und die Darstellung liest den Snapshot dieses Bildes.
- Je Bild ruft der Host in `_process` genau einmal `Kern.bild()` auf (ADR-0001). Danach liest die Darstellung über `LesesichtPort` (ADR-0007).

### 3. Uhr

- `HostUhr.jetzt_s()` liefert `int(floor(Time.get_unix_time_from_system()))`, also ganzzahlige Sekunden ab UTC-Epoche. Plausibilität und Rückfrage bleiben im Kern (Kern Edge Cases „Uhr“).
- Der Host übergibt dieselbe `HostUhr` an Kern und Spielstand (Entscheidung des Nutzers 2026-12-10, Uhrweg I1). Der Spielstand liest daraus Sicherungszeit, `t_uhr` und, mit dem Zeitzonenversatz ~~aus `Time.get_time_zone_from_system()`~~ vom Host (Nachtrag 2026-12-13, siehe nächster Punkt), das lokale Datum des Exports.
- **Zeitzonenversatz (Nachtrag 2026-12-13, Klarstellung nach host/story-005).** Den Versatz liefert nicht `HostUhr`, sondern `HostEingaenge.zeitzone_versatz_s()` in `src/host/host_eingaenge.gd`. Im Web liest die Klasse `new Date().getTimezoneOffset()` über `JavaScriptBridge.eval` und gibt `-round(Minuten) · 60` Sekunden zurück, also Osten positiv (+120 min ergibt −7 200 s, −60 min ergibt +3 600 s). Außerhalb des Webs (headless, Desktop) gilt 0. Kein Zahlenwert, NaN, Inf oder ein Betrag über 1 440 Minuten gilt als Unsinn und ergibt ebenfalls 0. Die Quelle ist über den Konstruktor injizierbar, damit Tests ohne Browser laufen. Begründung: TR-messung-002 schreibt für das Web ausdrücklich `Date.getTimezoneOffset` mit umgekehrtem Vorzeichen und 0 als Rückfall vor; die Story ist danach gebaut und mit 18 Tests in `tests/unit/host/host_eingaenge_test.gd` grün. Der frühere Wortlaut mit `Time.get_time_zone_from_system()` widersprach diesem TR; Code und TR gelten. Ob `Time.get_time_zone_from_system()` im Web denselben Wert liefern würde, ist nicht geprüft und für diese Entscheidung nicht nötig.
- In Tests ersetzt eine Fake-Uhr die `HostUhr`, für Kern und Spielstand dieselbe.

### 4. Scheibenbudget mit Einheit Wanduhr-µs des Hauptthreads

- `HostScheiben.messen_us()` liefert `Time.get_ticks_usec()`, eine monotone Wanduhr. Eine getrennte CPU-Zeit gibt es im Web nicht (ADR-0001, „Einheit aller Budgets“).
- `HostScheiben.budget_us()` rechnet die Kern-Formel. `frame_us` ist der Median der Abstände der letzten 30 Hauptschleifen-Durchläufe. `render_us` ist ein Klasse-B-Wert mit zwei Fällen: `render_us` (Platzhalter 6 000) für Bilder, die zeichnen, und `render_leer_us` (Platzhalter 1 000, neu) für Bilder ohne Zeichnen. Ob ein Bild zeichnet, meldet die Darstellung im Bild davor (ADR-0007, „Bildkosten“).
- Die Darstellung kann für das nächste Bild zusätzliche Kosten anmelden (`bildkosten_anmelden(us)`, ADR-0007). Der Host zieht sie vom Budget ab, aber nie unter `budget_min_us`.
- **Überzugsregel:** Liegt der Median der Bildabstände über ein Fenster von 60 Bildern mehr als `reserve_us` über dem Soll-Takt, senkt der Host das Budget schrittweise um `reserve_us` bis höchstens `budget_min_us`. Hält das Fenster wieder, steigt das Budget schrittweise zurück. Das gleicht den ungemessenen Anteil von Rendering und Browser aus.
- (Nachtrag 2026-12-22, Entscheidung des Nutzers 2026-12-22) **Nachholen auf langsamen Geräten:** Nur im Zustand Nachholen ist das Budget mindestens `min(frame_us / nachhol_bild_teiler, nachhol_bild_max_us)` (Startwerte 3 und 150 000, Klasse B, aus den Daten). Angemeldete Bildkosten und die Überzugsregel mindern nur die Kern-Formel, nicht diesen Teil, denn die gemessene Bildzeit enthält sie schon. Der Host meldet den Zustand vor jeder Scheibe mit `HostScheiben.nachholen_melden(ja: bool)`; `ScheibenPort` bleibt unverändert. Bei 60 Hz liegt der Teil mit 5 555 µs unter der Kern-Formel, schnelle Geräte rechnen wie zuvor. Das Ergebnis ist gleich, weil es nicht davon abhängt, wo eine Scheibe endet. Die Obergrenze hält Bilder unter `sichtbar_luecke_ms` (§6), solange die übrige Bildzeit und das letzte Ereignis zusammen unter 850 ms bleiben. Der Nachweis-Vorlauf erhält weiter `vorlauf_anteil` vom Budget. Preis: Bilder werden während des Nachholens auf langsamen Geräten um bis zur Hälfte länger. Verworfen: `budget_min_us` erhöhen (gälte auch in Live und auf schnellen Geräten) und nur die Überzugsregel aussetzen (das Budget bliebe bei 10 ms).
- **Folge der Safari-Auflösung von 1 ms:** Eine einzelne Scheibe kann wegen der Rundung bis zu 1 000 µs länger dauern, als der Timer anzeigt. Deshalb muss `reserve_us` mindestens 1 000 µs betragen (der Platzhalter 2 000 erfüllt das). Für die Messung gilt: Einzelne Scheiben unter 10 ms gelten wie in Spike 2 als nicht gemessen. Budgettreue und Kosten je Ereignis werden über Summen gemessen, etwa die Wanduhr-Summe vieler Scheiben geteilt durch die Zahl der Ereignisse. Bei einem Fenster von 10 s mit rund 5 s Rechenzeit liegt der Rundungsfehler unter 1 %.

### 5. W6: Zeichnen gegen Rechnen

**Entscheidung.** Rechnen und Zeichnen werden getrennt geregelt. Die Hauptschleife läuft, solange Rechenarbeit offen ist, im vollen Takt des Browsers (`requestAnimationFrame`, auf dem Referenzgerät 60 Hz). Das Zeichnen folgt nur dem Bedarf der Darstellung (Render-on-Demand). Nur ohne offene Arbeit gilt Leerlauf.

- `application/run/low_processor_mode=true` bleibt dauerhaft gesetzt. Damit zeichnet Godot nur, wenn sich etwas geändert hat, also nach `queue_redraw()`, nach einer Änderung an einem `Control` oder während eines Tweens. Die Karte ruft `queue_redraw()` nur nach den Regeln aus ADR-0007 auf.
- **Offene Arbeit** heißt: Kern im Zustand Nachholen, Nachweis-Vorlauf, laufende Prognose, offener Kontrollverlauf, angemeldeter Ereignisstrom-Abnehmer oder Live mit Rückstand nach der Scheibe. Der Host liest das aus dem Kern-Status (`LesesichtPort`, Feld `arbeit_offen`; Ergänzung zu ADR-0001).
- **Mit offener Arbeit** setzt der Host `Engine.max_fps = 0`. Jede Iteration bekommt eine Scheibe, auch ohne Zeichnen. In Bildern ohne Zeichnen gilt `render_leer_us`, das Budget steigt also bis `budget_max_us`.
- **Ohne offene Arbeit (Leerlauf)** setzt der Host `Engine.max_fps = leerlauf_takt_fps`. Der Startwert ist 0, also kein Deckel. Grund: Die Eingabe wird erst in der nächsten Iteration verarbeitet. Ein Deckel von 10 Hz könnte die Treffer-Meldung um bis zu 100 ms verzögern, und KN AC-34 und EO verlangen sie im selben bzw. nächsten Bild. Der Akku-Gewinn steckt im Nicht-Zeichnen, nicht im Nicht-Iterieren. Ein Deckel wird erst nach der Akku-Messung (KN OQ-5, Prüfpunkt A) erwogen.
- `OS.low_processor_usage_mode_sleep_usec` trägt die Entscheidung im Web nicht. Der Wert schläft zwischen zwei Iterationen auf Desktop-Plattformen (Standard 6 900 µs). Im Web treibt nach dem Kenntnisstand des Modells `requestAnimationFrame` die Schleife, und der Schlafwert wirkt dort nicht. **Zu prüfen.** Headless und in Tests treibt kein Host den Kern, deshalb ist der Wert dort ohne Bedeutung.
- **Rückfallregel, falls Prüfung (1) scheitert:** Zeigt die Messung, dass `_process` mit `low_processor_mode` im Web nicht im vollen Takt läuft, schaltet der Host `OS.low_processor_usage_mode` zur Laufzeit auf `false`, solange Arbeit offen ist, und danach wieder auf `true`. Dann zeichnet Godot in diesen Bildern jedes Mal; der Host rechnet in dieser Zeit mit `render_us` statt mit `render_leer_us`.
- **Folge für die Wartezeit:** Bei 8,6 ms Budget je 16,6-ms-Bild dauern 1 683 ms Rechenzeit rund 3,2 s Wanduhr (Spike 2). Der schlimmste Fall des Kerns, 72 s Rechenzeit je 48 h (Kern Z.498), braucht bei vollem Budget rund 140 s Wanduhr bei sichtbarem Tab. Ein Leerlauf mit 1 Bild/s würde daraus über zwei Stunden machen. Das ist der Grund, warum Leerlauf nur ohne offene Arbeit gilt.

### 6. Sichtbarkeit

- Der Host meldet sich beim Start über `JavaScriptBridge` an `document.visibilitychange` und zusätzlich an `pagehide` an. Die Callbacks aus `JavaScriptBridge.create_callback` hält er als Felder, sonst werden sie freigegeben und nie gerufen. Jeder Callback nimmt genau einen `Array`-Parameter.
- **Versteckt:** Im Callback selbst, nicht erst im nächsten Bild, ruft der Host `Kern.sichtbarkeit_setzen(false)`. Der Kern geht damit nach Pausiert (eine laufende Scheibe gibt es dann nicht, weil JavaScript-Ereignisse nur zwischen zwei Iterationen laufen). Derselbe Aufruf stößt die Sicherung an: Der **Kern** schreibt Platz und `zuletzt_aktiv` über `SpeicherPort` (ADR-0001 Key Interfaces `sichtbarkeit_setzen`, ADR-0002); der Host ruft `SpeicherPort` dafür nicht selbst auf. Ob der Callback noch vor dem Einfrieren läuft, ist **zu prüfen**.
- **Unzuverlässigkeit (Spike 3):** Bei `pagehide` blieben 0 von 68 Schreibvorgängen erhalten, bei `visibilitychange` 8 von 74; `freeze` und `resume` kamen nie. Das Sichern beim Verstecken ist deshalb nur ein Zusatzversuch. Alles, was einen geschlossenen Tab überleben muss (Journal, Generation, `zuletzt_aktiv`, Zielzeit eines endenden Fensters), ist vorher bestätigt (Kern Regel 26, Spielstand-Sicherungspunkte).
- **Lücken-Erkennung als zweiter Weg:** Liegt zwischen zwei Iterationen mehr als `sichtbar_luecke_ms` (neu, Platzhalter 1 000), behandelt der Host das wie Versteckt und wieder Sichtbar. Der Kern holt dann mit neuer Zielzeit nach. So wird auch ein verpasstes Ereignis erkannt.
- **Sichtbar:** `Kern.sichtbarkeit_setzen(true)`; der Kern geht mit neuer Zielzeit nach Nachholen (Kern-Zustandstabelle).
- **Fristen:** `journal_frist_ms`, `platz_frist_ms` und `nachhol_sicherung_s` misst der Host nur in sichtbarer Zeit mit `Time.get_ticks_msec()`. `UhrPort` bleibt dafür unverändert; wie Kern und Spielstand den Ablauf dieser Fristen erfahren, regelt ein späterer Nachtrag vor `host/story-014` (ADR-0005 §14, Nachtrag 2026-12-12).
  (Nachtrag 2026-12-13, V7) **Weg des Ablaufs:** Der Host führt einen Zähler sichtbarer Zeit `sichtbare_zeit_ms()` (ganze ms, beginnt beim Start mit 0, steigt nur bei sichtbarem Tab mit `Time.get_ticks_msec()`, steht im Zustand Versteckt und während einer Lücke über `sichtbar_luecke_ms` still, wird nicht gespeichert). Einmal je Iteration, vor der Scheibe des Kerns, meldet er den Stand, zuerst mit `Spielstand.sichtbare_zeit_setzen(ms: int)`, dann mit `Kern.sichtbare_zeit_setzen(ms: int)`. Eine Frist, die innerhalb einer Iteration beginnt, merkt sich den zuletzt gemeldeten Stand; die Messung ist damit um höchstens eine Iteration grob. Das ist zulässig, weil alle Fristen um Größenordnungen länger sind als eine Iteration. Der Host entscheidet nicht über den Ablauf: Den Beginn einer Frist (Absenden eines Journal-Eintrags, Start einer Platztransaktion, Beginn des Nachholens) kennen nur Kern und Spielstand. Sie merken sich den Zählerstand am Beginn und vergleichen selbst mit `journal_frist_ms`, `platz_frist_ms` bzw. `nachhol_sicherung_s` · 1000 aus Klasse B; so rechnet schon `SicherungRegeln.platz_frist_abgelaufen(schreibt, t_sichtbar_ms, t_start_ms, platz_frist_ms)` (`src/spielstand/sicherung_regeln.gd`). Kein neuer Port; `UhrPort` und `ScheibenPort` bleiben unverändert. In Tests ruft das Testgerüst `sichtbare_zeit_setzen` direkt mit gewählten Werten auf (Fake-Fristgeber, deterministisch). Verworfen: ein Aufruf `frist_abgelaufen(art)` des Hosts, weil der Host dafür Beginn und Ende jeder Frist zurückgemeldet bekommen müsste; ein eigener Lese-Port, weil er ein neuer Port mit Injektion in Kern und Spielstand wäre; ein Feld in den Scheiben-Aufrufen, weil es `ScheibenPort` ändert und den Spielstand nicht erreicht. Umsetzung: `host/story-014` (Zähler und Meldung), `simulationskern/story-028` (`journal_frist_ms`), `spielstand/story-012` (`platz_frist_ms`), `spielstand/story-032` und `simulationskern/story-030` (`nachhol_sicherung_s`).
  (Nachtrag 2026-12-22) **Lange Bilder:** Die Annahme, alle Fristen seien um Größenordnungen länger als eine Iteration, gilt bei langen Bildern nicht: Eine Bestätigung braucht mehrere Bilder, weil der Browser die Schritte einer Transaktion zwischen den Bildern zustellt. Auf `journal_frist_ms` und `platz_frist_ms` zählen deshalb je Iteration höchstens `frist_bild_max_ms` (Startwert 100, Klasse B, aus den Daten). Der Zähler `sichtbare_zeit_ms()` des Hosts und `nachhol_sicherung_s` bleiben unverändert; Kern und Spielstand kürzen den Zuwachs zwischen zwei Meldungen selbst. Preis: Bei langen Bildern erscheint ein echter Ausfall später (bei 700 ms je Bild nach etwa 14 s). Ein falsches „gesichert“ kann nicht entstehen, weil nur die Bestätigung freigibt. Verworfen: die Frist erhöhen (verschiebt nur die Schwelle), den gemeinsamen Zähler kürzen (das Nachholen sicherte seltener) und die Sperre bei später Bestätigung aufheben (bricht die Regel „nur durch Neuladen“).
- Headless gibt es kein Sichtbarkeitssignal und damit keinen Zustand Pausiert. Tests dürfen das Signal einspeisen (Kern, States).

### 7. Akku und Drosselung

Der Host meldet den Zustand `gedrosselt` über `ScheibenPort.gedrosselt()` an den Kern. Der Kern stellt dann Kontrollverläufe und Nachweis-Vorlauf zurück, ohne einen Versuch zu zählen; Hauptverlauf und Prognose laufen weiter (ADR-0001, Entscheidung 3). Kontrollverläufe rechnen ohnehin nur bei sichtbarem Tab, weil der versteckte Tab den Kern pausiert.

`gedrosselt` ist wahr, wenn eine der folgenden Bedingungen gilt:

1. **Durchsatz-Proxy (alle Browser, auch Safari).** Der Host misst über ein Fenster von `drossel_fenster_s` (Y, Platzhalter 10 s) die Wanduhr-Summe aller Kern-Scheiben und die Zahl der dabei gerechneten Ereignisse. Daraus ergibt sich `us_je_ereignis` des Fensters. Referenz ist der beste (kleinste) Fensterwert des laufenden Besuchs. Liegt der aktuelle Wert bei mindestens `drossel_faktor_pm` Promille der Referenz (Platzhalter 1 500, also das 1,5-Fache), gilt das Gerät als gedrosselt. Die Messung über Summen umgeht die 1-ms-Auflösung von Safari (Abschnitt 4).
2. **30-Hz-Deckel.** Liegt `frame_us` über das ganze Fenster bei mindestens 30 000 µs, wertet der Host das als Stromsparmodus. Dass iOS dann `requestAnimationFrame` auf 30 Hz senkt, ist **zu prüfen**.
3. **Battery API (nur wo vorhanden, etwa Chromium).** Der Host fragt `navigator.getBattery()` über `JavaScriptBridge` ab und hört auf `levelchange` und `chargingchange`. Unter `akku_min_pm` (Platzhalter 200, also 20 %) und ohne Laden gilt `gedrosselt`. Der Akkustand kommt als JavaScript-Zahl und wird an der Grenze in Promille als `int` umgerechnet.

**Aufheben.** Nach `drossel_pause_s` (Platzhalter 120 s) gibt der Host Kontrollverläufe für ein Probefenster frei. Liegt der Durchsatz dann unter der Schwelle, endet `gedrosselt`. Bei der Battery API endet der Zustand mit Laden oder einem Stand ab `akku_min_pm`.

**Grenzen des Proxys.** Die Kosten je Ereignis schwanken mit der Ereignisart. Ein Fenster von 10 s glättet das, kann aber eine echte Drosselung unter 50 % übersehen oder eine teure Phase für eine Drosselung halten. Die Dauerlast-Messung an Prüfpunkt A liefert die Daten für `drossel_faktor_pm` und `drossel_fenster_s`. Die Referenz gilt nur je Besuch; ein über Besuche gespeicherter Wert ist eine offene Frage.

### Architecture Diagram

```
 Browser (rAF, visibilitychange, pagehide, getBattery)
     │  JavaScriptBridge (Callbacks als Felder gehalten)
     ▼
 ┌──────────────────────────── Host (Node, process_priority niedrig) ───────────────┐
 │ _process(delta):                                                                │
 │   1 Takt messen (frame_us, Median 30)      5 Kern.bild()                         │
 │   2 Sichtbarkeit / Lücke prüfen            6 Fristen (nur sichtbare Zeit)        │
 │   3 Drossel-Fenster auswerten              7 arbeit_offen → Engine.max_fps       │
 │   4 budget_us = Formel − Bildkosten                                              │
 │ HostUhr ──UhrPort──▶  Kern  ◀──ScheibenPort── HostScheiben (budget, messen,      │
 │                       │                         gedrosselt)                      │
 │ Spielstand-Adapter ◀──SpeicherPort──┘                                            │
 └───────────────────────────────────────────────────────────────────────────────┘
     │ danach im selben Bild
     ▼
 Darstellung (ADR-0007): liest Snapshot, zeichnet nur bei Bedarf (low_processor_mode)
```

### Key Interfaces

```gdscript
# src/host/host_uhr.gd
class_name HostUhr extends UhrPort
func jetzt_s() -> int                      # floor(Time.get_unix_time_from_system())

# src/host/host_scheiben.gd
class_name HostScheiben extends ScheibenPort
func budget_us() -> int                    # Kern-Formel, minus angemeldete Bildkosten, ≥ budget_min_us
func messen_us() -> int                    # Time.get_ticks_usec()
func gedrosselt() -> bool                  # Proxy, 30-Hz-Deckel, Battery API

# src/host/host.gd — Dienste für die Darstellung (ADR-0007)
func bildkosten_anmelden(us: int) -> void  # gilt für das nächste Bild
func zeichnen_angekuendigt(ja: bool) -> void  # nächstes Bild zeichnet: render_us statt render_leer_us
func ist_sichtbar() -> bool
func gruendung_bestaetigen(name: String, hausfarbe: StringName, heimathafen: int) -> bool  # §2, Gründung; false, wenn schon eine vorgemerkt oder offen ist

# src/host/messbau_steuerung.gd (2026-12-11, Re-Review R4) — nur im Messbau erzeugt (§1)
class_name MessbauSteuerung extends RefCounted
func _init(karte_seams: KarteSeams) -> void  # hält die Sonden außerhalb des Kerns (ADR-0008 §7)
func zeichnen_erzwingen(an: bool) -> void    # einziger Aufrufer von KarteSeams.zeichnen_erzwingen außerhalb von KarteSeams
```

### Implementation Guidelines

- Der Host **muss** der einzige Knoten sein, der `Kern.bild()` aufruft, und zwar genau einmal je `_process`.
- Kein Code außer Host und Spielstand-Adapter **darf** `Time`, `OS`, `Engine` oder `JavaScriptBridge` verwenden.
- `OS.get_ticks_msec()` **darf nie** verwendet werden; es gilt `Time.get_ticks_msec()` bzw. `Time.get_ticks_usec()` (`deprecated-apis.md`).
- Jeder `JavaScriptBridge.create_callback` **muss** in einem Feld gehalten werden, und jede Callback-Funktion **muss** genau einen `Array`-Parameter haben.
- Der Host **muss** das Scheibenbudget als Wanduhr-µs des Hauptthreads angeben und **darf nie** einzelne Scheiben unter 10 ms als Messwert berichten.
- Leerlauf **darf nur** gelten, wenn der Kern-Status `arbeit_offen` falsch ist.
- `variant/thread_support` **muss** `false` bleiben; ein Build mit Threads braucht eine neue ADR.
- Sichern beim Verstecken **darf nie** der einzige Weg sein, um Daten zu bestätigen.

## Alternatives Considered

### Alternative 1: `low_processor_mode` aus, immer 60 Bilder/s zeichnen

- **Description**: Die Engine zeichnet jedes Bild; das Budget bleibt konstant.
- **Pros**: Einfach; das Budget ist vorhersagbar.
- **Cons**: Widerspricht KN Regel 16 und AC-33 (Leerlauf höchstens 1 Bild/s ohne eigenen fahrenden Rumpf) und kostet Akku.
- **Estimated Effort**: Geringer.
- **Rejection Reason**: Verletzt eine Approved-GDD-Vorgabe und das Akku-Ziel.

### Alternative 2: Leerlauf mit gedrosselter Schleife (1 bis 10 Hz), auch bei offener Arbeit

- **Description**: Die Schleife läuft immer im Takt der Darstellung; der Kern rechnet je Iteration.
- **Pros**: Geringste Last.
- **Cons**: 72 s Rechenzeit würden bei 1 Hz über zwei Stunden dauern; die Eingabe wartet bis zu einer Sekunde.
- **Estimated Effort**: Ähnlich.
- **Rejection Reason**: Der Nachweis würde oft nie fertig, und EO und KN verlangen eine Antwort im nächsten Bild.

### Alternative 3: Rechnen in einem Web Worker über `JavaScriptBridge`

- **Description**: Der Kern rechnet außerhalb des Hauptthreads.
- **Pros**: Der Hauptthread bleibt frei.
- **Cons**: Der Kern ist GDScript; ein Worker bräuchte eine zweite Engine-Instanz oder einen Nachbau, und der Determinismus wäre neu zu belegen.
- **Estimated Effort**: Sehr viel höher.
- **Rejection Reason**: Unverhältnismäßig für das MVP; Threads sind ungeprüft.

### Alternative 4: Drosselung nur über die Battery API

- **Description**: Zurückstellen nur bei niedrigem Akku.
- **Pros**: Eindeutiges Signal.
- **Cons**: Safari, also das Referenzgerät, hat keine Battery API.
- **Estimated Effort**: Geringer.
- **Rejection Reason**: Wirkt auf dem Referenzgerät nie.

## Consequences

### Positive

- W6 ist aufgelöst: Rechenarbeit verhungert nicht, und das Zeichnen bleibt sparsam.
- Uhr und Plattform liegen an einer Stelle; der Kern bleibt headless testbar.
- Drosselung wirkt auch in Safari.

### Negative

- Bei offener Arbeit läuft die Schleife im vollen Takt, auch wenn nichts gezeichnet wird. Das kostet Akku, solange Nachholen, Prognose oder Kontrollverläufe laufen.
- Der Durchsatz-Proxy ist eine Heuristik mit Fehlalarmen in beide Richtungen.
- Sechs neue Klasse-B-Werte müssen gemessen und abgestimmt werden.

### Neutral

- Der Kern-Status bekommt das Feld `arbeit_offen`; das ist eine Ergänzung zu ADR-0001.
- „Je Bild“ in Kern Regel 25 heißt künftig „je Iteration der Hauptschleife“, auch ohne Zeichnen.

## Risks

- **`_process` läuft mit `low_processor_mode` im Web nicht im vollen Takt.** *Gegenmaßnahme:* Rückfallregel aus Abschnitt 5 (Modus zur Laufzeit abschalten, solange Arbeit offen ist).
- **Safari friert den Tab vor dem `visibilitychange`-Callback ein.** *Gegenmaßnahme:* Lücken-Erkennung und vorher bestätigte Daten; Sichern beim Verstecken bleibt ein Zusatzversuch.
- **Der Proxy hält eine teure Spielphase für Drosselung.** *Gegenmaßnahme:* Fenster von 10 s, Schwelle beim 1,5-Fachen, Probefenster nach `drossel_pause_s`; die Werte setzt die Dauerlast-Messung.
- **Wärme bei 140 s Volllast.** *Gegenmaßnahme:* Drosselung stellt Kontrollverläufe zurück; die Messung an Prüfpunkt A liefert die Daten.
- **Stromsparmodus senkt den Takt auf 30 Hz.** *Gegenmaßnahme:* Die Kern-Formel klemmt bei 30 Hz auf `budget_max_us`; der Host wertet das als Drosselung.

## GDD Requirements Addressed

| GDD System | Requirement | How This ADR Addresses It |
|------------|-------------|--------------------------|
| simulationskern.md | Regeln 1 bis 3: ganzzahlige Spielzeit ab UTC-Epoche, nur injizierte Uhr | `HostUhr` liefert `floor(Time.get_unix_time_from_system())` über `UhrPort` |
| simulationskern.md | Regel 21 und Formel `scheiben_budget`: Zeitscheiben, Echtzeit misst der Host | `HostScheiben.budget_us()` und `messen_us()`, Überzugsregel, Einheit Wanduhr-µs |
| simulationskern.md | Regel 11 und AC-78: Journal-Frist ruht im versteckten Tab | Fristen zählen nur sichtbare Zeit |
| simulationskern.md | Edge Cases „Tab und Abbruch“: Pausiert und sofort sichern; `nachhol_sicherung_s` | Sichtbarkeits-Callbacks, Lücken-Erkennung, Sicherungsanstoß |
| simulationskern.md | Z.498: schlimmster Fall 72 s je 48 h | Voller Takt bei offener Arbeit, Zurückstellen bei Drosselung |
| TR-spielstand-005 | Sicherungspunkte, Zusatzversuch beim Verstecken | Abschnitt 6 |
| TR-spielstand-006 | `platz_frist_ms` nur in sichtbarer Zeit | Abschnitt 6, Fristen |
| TR-karte-003 | Render-on-Demand im Leerlauf | `low_processor_mode` dauerhaft an; Zeichnen nur bei Bedarf (Details ADR-0007) |
| TR-karte-010 | Im versteckten Tab zeichnet die Karte nichts | Versteckter Tab stoppt die Schleife; Rückkehr über Nachholen |
| TR-zeitraffer-010 | Versteckter Tab im Lauf: Lauf-Uhr und Rechnen ruhen | Kern Pausiert über `sichtbarkeit_setzen(false)` |
| TR-messung-002 | Host-Eingänge Wanduhr UTC, Zeitzone, Build-Kennung | Host ist der einzige Ort für Uhr und Plattform; Details ADR-0008 |
| TR-prognose-008 | Live verliert keinen Frame; Prognose-Wartezeit | Budget mit Reserve, voller Takt bei offener Arbeit |
| TR-nachweis-007 | Kontrollverläufe im Restbudget | Signal `gedrosselt` und voller Takt; Rangfolge in ADR-0001 |
| TR-einstieg-004 | Web-Manifest mit `display: standalone` | Nur benannt; spätere ADR „Offline-Start, Service Worker und PWA-Manifest“ |

## Performance Implications

- **CPU**: Bei offener Arbeit bis zu `budget_max_us` je Iteration, im Zustand Nachholen auf langsamen Geräten bis zu `nachhol_bild_max_us` (§4, Nachtrag 2026-12-22); im Leerlauf nur Host-Verwaltung (geschätzt unter 0,2 ms je Iteration, zu messen).
- **Memory**: Vernachlässigbar (Fenster mit 60 Werten).
- **Load Time**: Keine Wirkung.
- **Network**: Keine Wirkung.

## Migration Plan

Es gibt keinen Bestandscode. Die Spike-Projekte bleiben unverändert.

**Rollback plan**: Scheitert die Trennung von Rechnen und Zeichnen, gilt die Rückfallregel aus Abschnitt 5. Scheitert der Durchsatz-Proxy, bleibt `gedrosselt` außer bei der Battery API immer falsch, und die Kontrollverläufe laufen ungedrosselt; das entscheidet dann der Nutzer.

## Validation Criteria

- Dauerlast laut Messliste gemessen; erst danach ist Accepted möglich.
- **Zu prüfen (Host-Bau, nicht Teil der Messliste):** `_process`-Rate mit `low_processor_mode=true` im Web, mit und ohne Zeichnen, gezählt über `Engine.get_process_frames()` je Sekunde; Wirkung von `Engine.max_fps` im Web; `visibilitychange`-Callback vor dem Einfrieren; 30-Hz-Takt im Stromsparmodus. Ob diese Prüfungen in die Zeitbox der Messliste fallen, entscheidet der Nutzer.
- AC-Vorschlag „Leerlauf“: Mit `arbeit_offen` falsch und ohne Bewegung zeichnet die Karte 0 Bilder je Sekunde; mit `arbeit_offen` wahr erhält jede Iteration eine Scheibe.
- AC-Vorschlag „Sichtbarkeit“: Ein eingespeistes Versteckt-Signal bringt den Kern ohne weitere Iteration nach Pausiert, und ein Sicherungsauftrag geht an den Fake-Speicher.
- AC-Vorschlag „Drosselung“: Mit einer Fake-Wanduhr, die die Kosten je Ereignis auf das 1,5-Fache hebt, meldet `gedrosselt()` nach `drossel_fenster_s` wahr.

## Related

- ADR-0001 (Simulationskern) — definiert Ports, Rangfolge und `gedrosselt`; diese ADR hängt davon ab.
- ADR-0002 (Spielstand) — `SpeicherPort`; Sicherungsanstoß beim Verstecken.
- ADR-0004 (Regeldaten) — Klasse-B-Datei für die neuen Werte.
- ADR-0007 (Darstellung) — Render-on-Demand, Bildkosten, Platzwahl.
- `docs/architecture/architecture.md`, `docs/architecture/tr-baseline-vorlaeufig.md` (W6, O6, O9, O12)
- `production/estimates/pruefpunkt-a-messliste.md` (nur Verweis)

### Neue Klasse-B-Werte (Vorschlag)

| Name | Platzhalter | Sichere Spanne (geschätzt) | Wirkung |
|---|---|---|---|
| `render_leer_us` | 1 000 | 500 bis 3 000 | Anteil der Schleife in Bildern ohne Zeichnen |
| `nachhol_bild_teiler` | 3 | 2 bis 6 | Teil der Bildzeit für Rechnen im Zustand Nachholen (Nachtrag 2026-12-22) |
| `nachhol_bild_max_us` | 150 000 | 50 000 bis 250 000 | Obergrenze dieses Teils (Nachtrag 2026-12-22) |
| `leerlauf_takt_fps` | 0 (kein Deckel) | 0 oder 10 bis 60 | Takt der Schleife im Leerlauf; über 0 erst nach Akku-Messung |
| `sichtbar_luecke_ms` | 1 000 | 500 bis 5 000 | Lücke zwischen Iterationen, die als Verstecken gilt |
| `drossel_fenster_s` | 10 | 5 bis 60 | Fenster Y des Durchsatz-Proxys |
| `drossel_faktor_pm` | 1 500 | 1 200 bis 3 000 | Schwelle gegen die Referenz in Promille |
| `drossel_pause_s` | 120 | 30 bis 600 | Wartezeit bis zum Probefenster |
| `akku_min_pm` | 200 | 100 bis 300 | Akku-Grenze, nur mit Battery API |

### GDD-Folge-Änderungen (Freigabe je GDD durch den Nutzer)

- `simulationskern.md` Regel 25: „je Bild“ als „je Iteration der Hauptschleife, auch ohne Zeichnen“ präzisieren; Zurückstellen bei `gedrosselt` aufnehmen.
- `simulationskern.md` Tuning-Tabelle: die Werte der Tabelle oben aufnehmen.
- `simulationskern.md` Dependencies, Host-Eingänge: Eingang „Host: Drosselzustand“ ergänzen.
