# ADR-0008: Test- und Messinfrastruktur

## Status

Accepted (2026-12-11)

> **Freigabe:** Der Nutzer hat am 2026-12-11 alle acht ADRs der ersten Runde gemeinsam freigegeben (gemeinsam wegen der gegenseitigen Typabhängigkeiten, Architektur-Review 2026-12-11, Befund I7). Vorher wurden die blockierenden Befunde I1 bis I5 und R1 behoben (Commits 24e22d57 und 10790f2c).
>
> **Wer den Status ändern darf:** der Nutzer, oder `technical-director` auf ausdrückliche Bestätigung des Nutzers. Kein anderer Agent und kein Skill allein.

## Date

2026-11-23

## Last Updated

2026-12-23 — Nachtrag Budget der Test-Messung (§7; Anlass: messung/story-014, TR-messung-008). Status bleibt Accepted; vom Nutzer freigegeben am 2026-12-23.

2026-12-12 — Befund R3: Web-Testbauten laufen im Preset `testbau` mit Testgerüst-Szene unter `tests/web/` (§6, ADR-0003 §1). Status bleibt Accepted.

2026-12-11, zweiter Nachtrag — Befunde R2 und R4 aus dem Re-Review in `docs/architecture/architecture-review-2026-12-11.md` (Abschnitt „Nachtrag: Re-Review der Korrekturen“): `KernEinstellungen` ist in ADR-0001 Key Interfaces festgelegt und Parameter von `Kern._init`, das Testgerüst übergibt es (Abschnitt 3); die Messbau-Steuerung hat Klasse und Pfad `src/host/messbau_steuerung.gd`, der Scan nimmt genau diesen Pfad aus (Abschnitt 6); Sonden außerhalb des Kerns hängen an der Messbau-Steuerung, das Testgerüst darf `messbau` nur mit `testbau = false` setzen (Abschnitt 7). Status bleibt Proposed.

2026-12-11 — Befund I1 aus dem Architektur-Review (`docs/architecture/architecture-review-2026-12-11.md`): Testbau und Messbau sind getrennte Schalter (`KernEinstellungen.testbau` und `KernEinstellungen.messbau`); Abschnitt 6 (Seams an `testbau`, Messbau-Seam an `messbau`, Ausnahme „Messbau-Steuerung“ im Scan), Abschnitt 7 (Sonden an `messbau`, `testbau` im Messbau aus), Implementation Guidelines, Risks und Performance Implications. Status bleibt Proposed.

2026-12-07 — Ergebnisse aus `/test-setup` nachgetragen (Commits b2a2a1f und f632d7e): gdUnit4 6.2.3, Exit-Codes, frischer Klon, `@abstract`-Fakes, CI über `tools/ci/run-tests.sh`. Status bleibt Proposed.

2026-12-06 — Ergänzungen aus dem Architektur-Review (`docs/architecture/architecture-review-2026-12-06.md`): Sonde für das 100-ms-Antwortbudget auf Tippen (Abschnitt 7; Budget in ADR-0007 Abschnitt 5). Status bleibt Proposed.

## Last Verified

2026-12-07 (Verification Required, Punkte 1 bis 3, gegen Godot 4.7.2 headless mit gdUnit4 6.2.3); davor 2026-11-23

## Decision Makers

lead-programmer (Agent, Entwurf); Nutzer entscheidet über Accepted

## Summary

Das Projekt hat noch kein Testgerüst (weder `addons/` noch `tests/`), aber die Approved-GDDs verlangen deterministische Tests, einen Fake-Host, einen Golden-Run in Chrome und Safari und Messungen auf dem iPhone, die ohne gemeinsame Regeln nicht vergleichbar wären. Dieses ADR legt gdUnit4 headless als Testläufer fest, trennt Unit-, Integrations-, Golden-Run- und Gerätemessungen, definiert die Fakes (Uhr, Scheibenbudget, Sichtbarkeit, Speicher), die Test-Seams und die Sonden für Scheibenzeit und WASM-Heap und verweist für die Messungen selbst nur auf die Messliste.

## Engine Compatibility

| Field | Value |
|-------|-------|
| **Engine** | Godot 4.7.2 (Web-Export, `thread_support=false`; headless auf Linux für Tests) |
| **Domain** | Core |
| **Layer** | Foundation |
| **Knowledge Risk** | HIGH (Web-Export und GDScript 4.5 bis 4.7 liegen nach dem Wissensstand; gdUnit4 6.2.3 ist seit b2a2a1f installiert und headless geprüft) |
| **References Consulted** | `docs/engine-reference/godot/VERSION.md`, `docs/engine-reference/godot/breaking-changes.md`, `docs/engine-reference/godot/current-best-practices.md`, `docs/engine-reference/godot/modules/web-export.md` (Abschnitte Export-Preset, Secure Context, JavaScriptBridge); Spike-Notizen `prototypes/simulationskern-spike*-2026-11-09/` und `prototypes/netz-web-spike-2026-11-08/` |
| **Post-Cutoff APIs Used** | `@abstract` für die Port-Basisklassen, von denen die Fakes erben (4.5); `JavaScriptBridge` mit gehaltener Callback-Referenz für die Heap-Sonde (Web, dokumentiert) |
| **Verification Required** | (1) **Geprüft am 2026-12-06:** gdUnit4 **6.2.3** läuft mit Godot 4.7.2 (Quell-Tarball vom Tag v6.2.3, unter `addons/gdUnit4/`, Commit b2a2a1f). (2) **Geprüft am 2026-12-06:** `commands.test` ist `tools/ci/run-tests.sh` (Commit f632d7e); es führt zuerst `--import` aus. Ein frischer Klon ohne `.godot/` läuft damit grün. Die Exit-Codes 0 (Erfolg), 100 (Testfehler), 101 (Orphans) und 105 (Parse-Fehler, ohne Hänger am `debug>`-Prompt) sind belegt. Meldet gdUnit4 „No test cases found“ bei Exit 0, gibt das Skript 3 zurück. (3) **Geprüft am 2026-12-07:** Eine `@abstract`-Port-Basisklasse parst; Fakes als konkrete Unterklassen (`FakeUhr extends UhrPort` unter `tests/support/fakes/`) und innere Klassen in der Testsuite funktionieren, `is UhrPort` stimmt, `mock(FakeUhr)` und `spy(FakeUhr.new())` gehen. `mock()` direkt auf die abstrakte Basisklasse scheitert mit dem Parse Error „Cannot call the parent class' abstract function“. Noch **zu prüfen**: (4) Die WASM-Heap-Sonde (Abschnitt 6) liefert im Safari-Tab und in der Home-Screen-App einen Wert; `project.yaml` führt sie als „ungeprüft“. (5) Playwright-Chromium startet den HTTPS-Web-Build des Spikes. |

> **Note**: Knowledge Risk ist HIGH. Dieses ADR muss bei einem Engine-Upgrade neu geprüft werden.

## ADR Dependencies

| Field | Value |
|-------|-------|
| **Depends On** | ADR-0001 (Ports `UhrPort` und `ScheibenPort`, Kommando- und Fork-Schnittstelle; wird parallel geschrieben, hier nur verwiesen); ADR-0002 (`SpeicherPort`, Fake-Speicher mit gleicher Schnittstelle); ADR-0003 (Sichtbarkeitssignal des Hosts) |
| **Enables** | Alle Stories mit Testnachweis (Logic, Integration); ADR-0005 (Seams, Fehlerzähler-Prüfung, Scan-Tests); ADR-0006 (Kontrollverlauf-Tests) |
| **Blocks** | Die erste Story mit Testnachweis nach `coding-standards.md`; der Golden-Run an Prüfpunkt A |
| **Ordering Note** | Der gdUnit4-Teil (Installation, Befehl, Verzeichnisse, Namen) hängt von keinem anderen ADR ab und kann vor allem Code entstehen. Die Fakes brauchen die Port-Schnittstellen aus ADR-0001 und ADR-0002. Die Messungen selbst stehen in `production/estimates/pruefpunkt-a-messliste.md`; dieses ADR kopiert sie nicht. |

## Context

### Problem Statement

`coding-standards.md` verlangt Verification-driven Development: Tests zuerst bei Gameplay-Systemen, Logic-Stories nur mit bestandenem automatisierten Test, Visual- und UI-Stories mit einem behaltenen Screenshot. Die Approved-GDDs setzen ein Testgerüst voraus, das noch niemand definiert hat: Fixture `SZ` mit Fake-Uhr, Testsystemen und KI-Stub (Kern Z.558), Fake-Speicher mit Fehler- und Hängemodi (Kern AC-60, AC-73, AC-75, AC-77), Test-Seams (Ereignisse TR-ereignisse-011, KI Z.448, Fracht TR-fracht-006), Golden-Run in Chrome und auf einem echten iPhone (Kern AC-49, AC-50) und Architektur-Scans (Kern AC-02, Test-Messung AC-2). Ohne gemeinsame Regeln bauen die Systeme eigene Fakes, und Messwerte aus Safari (Timer-Auflösung 1 ms) sind nicht vergleichbar.

### Current State

Es gibt weder `addons/gdUnit4` noch ein Verzeichnis `tests/`. `project.yaml` enthält den Testbefehl (`commands.test`) und `memory_measure: "wasm_heap_peak"` (ungeprüft). Die Spikes haben ihre Messungen mit `Time.get_ticks_usec()` und einem eigenen HTTPS-Server (`server.py`, legt gesendete Ergebnisse unter `ergebnisse/` ab) gemacht. Auf dem Referenzgerät iPhone 18 Pro (Safari 27.2) löst der Timer 1 000 µs auf; Messwerte unter 10 ms gelten nach dem Spike-2-Verfahren als „nicht gemessen“. `OS.get_static_memory_usage()` liefert im Web 0.

### Constraints

- Der Kern ist headless, deterministisch und ruft weder `Time` noch `OS` auf; alle Fakes werden injiziert (Kern AC-02).
- Tests sind deterministisch: keine Zufallssaat, keine zeitabhängigen Assertions, isoliert, ohne Reihenfolgeabhängigkeit (`coding-standards.md`, Testing Standards).
- Unit-Tests rufen keine externen APIs, Datenbanken oder Dateisysteme (Fake-Speicher statt IndexedDB).
- Nutzervorgabe: Browser-, UI- und E2E-Prüfungen laufen mit dem Plugin `playwright@claude-plugins-official`; hat ein Projekt eine `@playwright/test`-Suite, laufen automatisierte E2E-Tests dort.
- Der Build ist nur als Web-Export mit HTTPS prüfbar; auf dem iPhone startet er über HTTP nicht (Web-Export-Referenz).
- Playwright steuert **nicht** iOS Safari auf einem echten Gerät. Dessen WebKit ist nicht der Safari des Referenzgeräts.
- Messungen stehen in `production/estimates/pruefpunkt-a-messliste.md` und werden dort nicht geändert.

### Requirements

- Ein Befehl führt alle Unit- und Integrationstests headless aus und liefert einen Exit-Code, den die CI auswerten kann.
- Fake-Uhr, Fake-Scheibenbudget, Fake-Sichtbarkeit und Fake-Speicher mit allen Modi, die die ACs verlangen.
- Nachholen in einem Aufruf ergibt dieselbe Prüfsumme wie sekundenweises Rechnen (Kern AC-30, Ereignisse AC-18).
- Golden-Run: drei Seeds, Prüfsumme und Fehlerzähler in Chrome, Safari (echtes Gerät) und headless gleich.
- Sonden für Scheibenzeit und Speicher, die im Web funktionieren.

## Decision

### 1. Testläufer: gdUnit4 headless

Tests laufen mit gdUnit4 im Headless-Modus. Der Befehl steht in `project.yaml` (`commands.test`) und lautet, mit dem Godot-Programm aus `.godot-sdk/` als `godot` geschrieben:

```
godot --headless -s -d --remote-debug tcp://127.0.0.1:0 res://addons/gdUnit4/bin/GdUnitCmdTool.gd -a res://tests --ignoreHeadlessMode
```

Exit-Codes (geprüft am 2026-12-06, siehe Engine Compatibility): 0 alle Tests bestanden, 100 mindestens ein Test fehlgeschlagen, 101 Orphan-Nodes entdeckt, 105 Parse-Fehler in einem Skript. Die CI behandelt jeden Wert außer 0 als Fehlschlag; sie schaltet weder Tests ab noch ignoriert sie 101 (`coding-standards.md`, CI/CD Rules). Orphans vermeiden die Tests mit `auto_free(...)` (`.claude/rules/test-standards.md`); die Kern- und Fachsystem-Klassen sind `RefCounted` und erzeugen keine Orphans.

**Frischer Klon.** Ein frischer Klon hat keinen `.godot/`-Ordner. Der Lauf muss deshalb **zuerst** `godot --headless --import` ausführen und erst danach den Testbefehl; sonst schlagen Skript-Klassen-Auflösungen fehl. Die Reihenfolge steht in `tools/ci/run-tests.sh`, das `commands.test` aufruft (Commit f632d7e). Das Skript wertet „No test cases found“ als Fehlschlag (Exit 3). Die CI (`.github/workflows/tests.yml`) nutzt keine fertige gdUnit4-Action: Sie lädt Godot 4.7.2, prüft das Archiv gegen SHA-512 und ruft dasselbe Skript auf. So läuft lokal und in der CI derselbe Weg, und 101 zählt sicher als Fehlschlag. Auf GitHub lief die CI grün (Run 48635970499, belegt im Gate-Check vom 2026-12-10).

**Installation.** gdUnit4 wird unter `addons/gdUnit4/` abgelegt und in `project.godot` aktiviert. Installiert ist Version **6.2.3** (Quell-Tarball vom Tag v6.2.3, sha256 `42dc61721b1b6bc40dac0ff34a71d2b0811ca92109add0b923ad01f96f04abf8`; Commit b2a2a1f).

### 2. Verzeichnisse und Namen

- Unit-Tests: `tests/unit/<system>/`, Integrationstests: `tests/integration/<system>/` (`directory-structure.md`).
- Testdateien heißen `<system>_<feature>_test.gd`, Testfunktionen `test_<szenario>_<erwartung>()` (`.claude/rules/test-standards.md`). Jeder Test hat Arrange, Act und Assert.
- Fixtures liegen unter `tests/fixtures/<system>/`, zum Beispiel `tests/fixtures/simulationskern/` mit `SZ` (Kern Z.558). Ein Fixture ist eine Konstantendatei oder eine Fabrikfunktion; Testdaten stehen nicht verstreut als Magic Numbers im Test (Ausnahme: Grenzwerttests).
- Gemeinsame Testhilfen (Fakes, Seam-Zugriff, Prüfsummen-Vergleich) liegen unter `tests/support/`. Sie enthalten **keine** Testfälle und werden nur von `tests/` geladen, nie von `src/`.
- Browser- und Golden-Run-Prüfungen liegen unter `tests/integration/web/`. gdUnit4 liest dort nur `*_test.gd`; Playwright-Dateien (`*.spec.ts`) bleiben unberührt. Ob eine `@playwright/test`-Suite angelegt wird, entscheidet der Nutzer, sobald ein Web-Build existiert; bis dahin laufen Browser-Prüfungen interaktiv über das Playwright-Plugin (zu klären).
- Schwellen (`c_max_us`, Budgets) liest ein Test aus der Klasse-B-Datei, nie aus einer Konstante im Test (Kern Z.558).

### 3. Fake-Host

Der Host injiziert in den Kern Uhr, Scheibenbudget und Speicher (ADR-0001, ADR-0002); Tests injizieren Fakes derselben Schnittstellen, die von den abstrakten Port-Klassen erben. Die Fakes leben in `tests/support/fakes/`. Die Bauschalter übergibt das Testgerüst wie der Host als `KernEinstellungen` an `Kern._init` (ADR-0001 Key Interfaces; 2026-12-11, Re-Review R2).

- **Fake-Uhr (`FakeUhr`)** erbt von `UhrPort`. Sie liefert eine vom Test gesetzte ganzzahlige Sekunde und kann springen, auch rückwärts und auf ungültige Werte (−1, 2^33), wie Kern AC-01, AC-25 und AC-26 es verlangen.
- **Fake-Scheibenbudget (`FakeScheibe`)** erbt von `ScheibenPort`. Es arbeitet **ereigniszählend, nicht zeitmessend**: `messen_us()` liefert eine virtuelle Zeit, die um einen vom Test gesetzten Betrag je Aufruf oder je Ereignis wächst, und `budget_us()` einen festen Wert. Dadurch enden Scheiben an derselben Stelle wie im Test vorgesehen (Kern AC-30: Scheibenenden nach 1, 7 und allen Ereignissen) und der Test hängt nicht von der Rechengeschwindigkeit ab.
- **Fake-Sichtbarkeit (`FakeSichtbarkeit`)** speist das Signal „Tab sichtbar“ oder „versteckt“ in den Kern ein (Kern Z.97: „Tests dürfen das Signal einspeisen“; AC-24, AC-78). Die Form des Einspeisens legt ADR-0003 fest; dieses ADR verlangt nur, dass sie ohne Host möglich ist. Ohne Fake gibt es im Headless-Lauf keinen Zustand Pausiert.
- **Fake-Speicher (`FakeSpeicher`)** erbt von `SpeicherPort` und hat dieselbe Schnittstelle wie der IndexedDB-Adapter (TR-spielstand-001). Er kennt diese Modi, jeweils einstellbar je Aufruf: **normal** (bestätigt sofort), **scheitern** (Journal-Schreiben oder Platz-Schreiben schlägt fehl; Kern AC-60, AC-41), **nie antworten** (Kern AC-73, AC-77), **verspätet bestätigen** (Kern AC-75, AC-78) und **Platz beschädigen** (Kern AC-61). Zwei Kern-Instanzen können sich **einen** Fake-Speicher teilen, um Generation und „woanders geöffnet“ zu prüfen (Kern AC-45, AC-66). Der Fake führt Generation, Plätze und Journal wie der echte Speicher und legt nichts auf die Festplatte.

Die Fakes sind selbst getestet (ein Unit-Test je Modus), damit ein Fehler im Fake nicht als Fehler im Kern gelesen wird.

### 4. Determinismus-Tests

- **Nachholen gleich Sekunde für Sekunde.** Ein Test rechnet `SZ` einmal sekundenweise live und einmal als Nachholen mit Scheibenenden nach 1, 7 und allen Ereignissen und vergleicht Prüfsumme, E und alle System-Fehlerzähler (Kern AC-30, Ereignisse AC-18, AC-27, AC-28). Für Systeme mit eigenem Abschnitt gilt dasselbe als Einzeltest mit Testsystemen.
- **Speichern und Laden.** Laden in eine frische Instanz ergibt denselben Verlauf (Fracht AC-45, Kern AC-44 und AC-43).
- **Reihenfolge-Unabhängigkeit.** Zwei Zustände mit umgekehrter Einfügefolge haben dieselbe Prüfsumme (Kern AC-10).
- **Fork.** Ein Fork ändert Log-Länge, Ereignisstrom und E des Hauptverlaufs nicht (Kern AC-34, Prognose AC-39).
- **Bekannte Antworten.** Murmur-Testvektoren und `rund_div`-Tabellen sind Konstantendateien (Kern AC-07, AC-11, AC-16).
- **Fehlerzähler.** Der Lauf von `SZ` meldet E und jeden System-Zähler (`Fachsystem.fehlerzaehler()`, ADR-0005) einzeln; jeder Wert über 0 lässt den Test scheitern. Die CI prüft **beide**, Kern-Zähler E und Ereignisse-Zähler F (ADR-0005, Abschnitt 13). Tests, die einen Zähler absichtlich erhöhen, tragen die Markierung `erwartet_fehler` im Namen der Testsuite und sind ausgenommen (Kern Z.426).
- **Architektur-Scans.** Ein Test liest den Quelltext und prüft: im Kern 0 Wanduhr-Aufrufe, 0 Fließkomma-Typen, -Literale und transzendente Funktionen, 0 UI-Bezüge (Kern AC-02); im Nachweis 0 Fließkomma (Nachweis AC-48); im System Messung 0 Aufrufe der Kommando-Schnittstelle (Test-Messung AC-2, Kern-Schreiber); in Fachsystemen keine konkrete Klasse eines anderen Systems und keine Tags (ADR-0005). Der Scan unterscheidet lesenden und schreibenden Zugriff auf das Log (Baseline Teil C, W3).

Zufall in Tests: Es gibt keinen freien Zufall. Der Welt-Seed ist Teil des Fixtures; Tests, die Zufall brauchen, nutzen den reinen `ZW-Stub` der GDDs (reihenfolgeunabhängige Funktion von Quelle, Art und Index; Fracht Z.374).

### 5. Golden-Run: Chrome und Safari auf Bitgleichheit

Der Golden-Run prüft Kern AC-49 und AC-50: Sonde 2^62 + (2^62 − 1), die Murmur-Testvektoren und Bereichsgrenzen sowie drei feste Seeds mit festem Log. Die Prüfsummen und E müssen je Seed in allen Zielen gleich sein.

- **Referenz:** der Headless-Lauf mit dem Godot-Programm (kein Browser). Er schreibt ein Ergebnis-JSON mit Seed, Prüfsumme, E, System-Zählern, Ereignisanzahl und Build-Kennung. Die Prüfsumme steht als Text (Godot-JSON liest Zahlen als Float, Spike 1).
- **Chrome:** Playwright startet Chromium gegen den HTTPS-Web-Build, liest das Ergebnis aus der Seite und vergleicht es mit der Referenz. Das ist automatisierbar.
- **Safari auf dem iPhone:** Playwright kann das echte Gerät **nicht** steuern. Der Lauf folgt dem Spike-Muster: Ein HTTPS-Server liefert den Build aus, die Seite sendet ihr Ergebnis-JSON an den Server, der es unter `ergebnisse/` ablegt (Spike 1, `server.py`); ein Mensch öffnet die Seite am Gerät. Der Vergleich mit der Referenz ist wieder automatisch. Playwrights WebKit-Build ist höchstens ein Näherungswert und **kein Nachweis** für AC-49 und AC-50.
- **Logmodus:** Der Golden-Run braucht das vollständige Log (`log_voll`, Spielstand TR-spielstand-011).
- Vor dem ersten Golden-Run muss `ereignisse_je_sekunde_max` festgelegt sein (Kern Z.466).

### 6. Test-Seams

Seams sind Hilfsmethoden, die nur ein Testbau nutzt, um Zustand zu setzen oder Verläufe zu protokollieren. Sie liegen im jeweiligen System unter einer Klasse `<System>Seams`, nicht in den fachlichen Methoden. Der Kern kennt keinen Testbau-Schalter aus der Engine: **Der Host oder das Testgerüst übergibt `KernEinstellungen.testbau`** beim Start (ADR-0005, Abschnitt 9); der Host übergibt immer `false` (Spieler-Preset und Messbau), nur das Testgerüst übergibt `true` (2026-12-11, I1). Im Browser läuft das Testgerüst als Hauptszene des Web-Export-Presets `testbau` (Szene unter `tests/web/`, ADR-0003 §1; 2026-12-12, R3); so erreichen Web-Testbauten wie Spielstand AC-38 und der Abbruchtest am iPhone `testbau = true`, ohne dass der Host den Schalter setzt. Außerhalb des Testbaus liefern Seams sofort ohne Wirkung zurück.

**Testbau und Messbau sind getrennt (2026-12-11, Architektur-Review 2026-12-11, I1).** Es gibt zwei Schalter. `KernEinstellungen.testbau` setzt nur das Testgerüst; an ihm hängen alle Seams dieser Tabelle, die Invariantenprüfung nach jedem Ereignis und Kommando (ADR-0005 Abschnitt 9) und der Prüfsummenvergleich vor und nach `kommando_pruefen` (ADR-0005 Abschnitt 4). `KernEinstellungen.messbau` (und derselbe Schalter an `KarteSeams`) setzt der Host aus dem Feature-Tag `messbau` des Messbau-Presets (ADR-0003 §1); an ihm hängen nur die Sonden aus Abschnitt 7 und die Messbau-Seams, heute allein `KarteSeams.zeichnen_erzwingen` (ADR-0007 §5). Im Messbau ist `testbau` aus, damit die Messungen das Spiel ohne Testlast messen. Der Host setzt nie beide Schalter zugleich, und kein Testbau-Seam wirkt im Messbau.

Ein Scan-Test prüft, dass `src/` keine Seam-Methode außerhalb der Seam-Klassen nennt. Ausnahme ist allein die Datei `src/host/messbau_steuerung.gd` (Klasse `MessbauSteuerung`, ADR-0003 §1; 2026-12-11, Re-Review R4), die einen Messbau-Seam aufruft (heute `zeichnen_erzwingen`, ADR-0007 §5); sie ruft keine Testbau-Seams.

Die von den GDDs verlangten Seams (nicht abschließend):

| System | Seam | Quelle |
|---|---|---|
| Ereignisse | `ereignisse_setzen(k, naechste_planung, liste, F)`; Lesezugriff auf k, F und Terminkalender; Schalter „`ereignis_planen` aus“ nur im Test-Fork | Ereignisse Z.321, TR-ereignisse-011 |
| Kern | einstellbare Höchstzahl je Sekunde (`ereignisse_je_sekunde_max`), Zufallsprotokoll, Zugriff auf Terminkalender | Ereignisse AC-30, KI Z.448 |
| Fracht | `wegplan_rechnungen` (Zähler), `ladung_anlegen`, `ladung_entfernen` | TR-fracht-006, KI Z.448 |
| Wirtschaft | `kasse_setzen(besitzer, betrag, phase)` | KI Z.448 |
| Engpass | `engpass_erzwingen(besitzer, hafen, grund, von, bis)`, `kais_setzen` | KI Z.448 |
| KI | Aufrufprotokoll für `kommando_pruefen` und `kauf_vorpruefen`, Leseprotokoll je Lesesicht-Zugriff mit Besitzer | KI Z.448 |
| Fachsysteme | Aufrufprotokoll für synchrone Fachaufrufe (Matrix-Test) | ADR-0005, Abschnitt 8 |
| Kern | Invariante gezielt verletzen (Seam), um die Erkennung zu prüfen | ADR-0005, Abschnitt 9 |

Neue Seams brauchen eine Zeile in dieser Tabelle oder im ADR des Systems; ein Seam ohne Test, der ihn nutzt, wird entfernt.

### 7. Sonden für Scheibenzeit und Speicher

Messungen laufen nur im Messbau und ändern keinen Zustand. Die Sonden hängen am Schalter `KernEinstellungen.messbau`, nicht an `testbau`; im Messbau ist `testbau` aus (Abschnitt 6, 2026-12-11). Sonden im Kern und in den Fachsystemen (Scheibenzeit, Kosten je Ereignisart) lesen `KernEinstellungen.messbau`. Sonden außerhalb des Kerns (Speicher-Sonde im Web-Build über `JavaScriptBridge`, Antwortzeit-Sonde an der Darstellung) lesen den Schalter nicht; sie gehören der Messbau-Steuerung `src/host/messbau_steuerung.gd`, die der Host nur bei `OS.has_feature("messbau")` erzeugt (ADR-0003 §1; 2026-12-11, Re-Review R4). Für Headless-Laufzeiten darf das Testgerüst `messbau = true` setzen, aber nur mit `testbau = false`; beide zugleich lassen den Start scheitern (ADR-0001 Entscheidung 1).

- **Scheibenzeit.** Die Sonde misst Scheibendauer und Ereigniskosten mit der Uhr des `ScheibenPort`. Im Safari-Tab des Referenzgeräts löst `Time.get_ticks_usec()` nur 1 000 µs auf (Spike 1). Deshalb gilt: Werte unter dem Zehnfachen der Auflösung (unter 10 ms) sind „nicht gemessen“; die Sonde aggregiert über viele Scheiben (Anzahl, Summe, Maximum, Median) und meldet Median und Maximum nach einem Warmlauf (Spike 2). Die Sonde meldet „nicht gemessen“, wenn die Gesamtdauer der Stichprobe unter der Schwelle bleibt. Einzelne Ereignisse, die `c_max_us` überschreiten, fallen im Messbau durch (ADR-0005, Abschnitt 11).
- **Speicher.** `OS.get_static_memory_usage()` liefert im Web 0 und ist dort unbrauchbar. Die Sonde `SpeicherSonde` hat zwei Implementierungen: Desktop und Headless nutzen `OS.get_static_memory_usage()`, der Web-Build liest den **Höchststand des WASM-Heaps**. Dafür fängt ein Head-Include-Skript `WebAssembly.instantiate` ab und liest `memory.buffer.byteLength` über `JavaScriptBridge`; der Wasm-Speicher wächst nur, der Wert ist also der Höchststand (`project.yaml`, `memory_measure: "wasm_heap_peak"`). Dieser Weg ist **ungeprüft** und im ersten Bau-Spike zu bestätigen; Callbacks halten ihre Referenz (Web-Export-Referenz). Gegen `memory_ceiling_mb` 512 (`project.yaml`) wird der Höchststand verglichen.
- **Antwortzeit auf Tippen.** Die Sonde misst je Tipp die Zeit vom Touch-Ereignis bis zum ersten Bild mit sichtbarer Antwort (FN AC-68), im Web-Build auf dem iPhone 18 Pro. Die Grenze ist 100 ms (ADR-0007 Abschnitt 5; LN AC-74, FN AC-68, Schiffe AC-58, EG AC-39, WA Z.786, BM AC Z.625). Berichtet wird das Maximum über die Tipps der jeweiligen AC (FN AC-68 und EG AC-39: 20 Tipps); die Werte liegen als JSON in `production/qa/evidence/` (FN: `fn-antwortzeit.json`). 100 ms liegen über der Schwelle von 10 ms, ein Einzelwert ist bei 1 000 µs Auflösung also „gemessen“. Wo die Sonde im Web den Zeitpunkt des Touch-Ereignisses abgreift und woran sie das erste Bild mit sichtbarer Antwort erkennt, legen weder GDD noch ADR fest; das ist **zu prüfen**.
- **Kosten je Ereignisart.** Der Messbau führt je Ereignisart Anzahl, Summe und Maximum. Die Zahlen dienen der Messung „Ereignisbudget je System“ (ADR-0005, Abschnitt 12); die Story, die `flotte_max` festlegt, misst es damit über ihre Abnahmekriterien.
- **Headless-Zeiten sind Hinweise.** Laufzeiten auf Linux-Headless gelten als Regressionshinweis, nicht als Nachweis gegen die Budgets; die Budgets des Referenzgeräts misst nur der Lauf auf dem iPhone (Kern AC-51 bis AC-54). Ein Performance-Test nennt seine Schwelle und scheitert bei Überschreitung (`.claude/rules/test-standards.md`), und seine Schwelle kommt aus der Klasse-B-Datei.
- **Test-Messung (Nachtrag 2026-12-23).** Den Text „Messung teilen“ bauen und die Eingriffe eines fertigen Fensters übernehmen laufen im Hauptthread des Hosts, ohne Scheibenplanung. Budget auf dem Referenzgerät im Messbau: Der Text aus vollen Listen steht in höchstens 100 ms; die Übernahme eines Fensters mit 3 Eingriffen kostet höchstens 1 ms. Messverfahren: 3 Warmläufe, danach 20 Läufe; die Grenze gilt für das Maximum der 20 Läufe, der Median wird mit berichtet. Weil 1 ms unter der Messschwelle von 10 ms liegt, umfasst ein Lauf der Übernahme 100 Übernahmen auf je frischem Stand, und es zählt die Laufdauer geteilt durch 100. Die Grenzen stehen in der Klasse-B-Datei der Test-Messung. Wird ein Budget verfehlt, entscheidet eine neue Fassung dieses Punkts über Blöcke oder Scheiben.

### 8. Messungen: nur verweisen

Die Messungen D5 (Kontrollverläufe über 48 h), Dauerlast (Akku, Wärme, Drosselung), S2-b (Prognose-Laufzeit) an Prüfpunkt A sowie D1, D3, D4, D7, G3 an B und D6, P5, G2 an C stehen mit Frage, Messweg, Art und Folge in `production/estimates/pruefpunkt-a-messliste.md`, ebenso die Zeitbox. Dieses ADR kopiert und ändert die Liste nicht. Es stellt nur die Werkzeuge bereit (Fakes, Sonden, kopfloser 14-Tage-Lauf als einmal gebauter Lauf, den die Messungen von B auslesen). Die Messungen „Ereignisbudget je System“, „Dauer des Platz-Kodierens“ und „Startbudget der Regeldaten-Prüfung“ werden in der jeweiligen Story über ihre Abnahmekriterien gemessen (Nutzerentscheidung vom 2026-11-24: nicht in der Messliste).

### 9. Browser-Prüfungen: nur Playwright

Browser-, UI- und E2E-Prüfungen verwenden das Plugin `playwright@claude-plugins-official` (MCP-Tools `mcp__plugin_playwright_playwright__*`), nicht den eingebauten Browser und nicht Chrome DevTools. Das betrifft Golden-Run in Chromium, Prüfungen am Web-Build (Start, Ladezeit, Leerlauf-Bildrate) und Screenshots für Visual- und UI-Stories (`production/qa/evidence/`, behalten). Eine `@playwright/test`-Suite wird erst angelegt, wenn ein Web-Build vorliegt; dann laufen automatisierte E2E-Tests dort. Prüfungen auf dem iPhone sind Handarbeit mit Server und Ergebnis-Upload (Abschnitt 5).

### Architecture Diagram

```
 tests/unit/<system>/        tests/integration/<system>/       tests/integration/web/
   (gdUnit4, headless)         (gdUnit4, headless, SZ)          (Playwright: Chromium)
          |                              |                              |
          +--------- tests/support/ -----+                              |
                 FakeUhr  FakeScheibe  FakeSichtbarkeit  FakeSpeicher    |
                 <System>Seams  Sonden                                   |
                          |                                              |
                          v                                              v
                 Kern + Fachsysteme (headless)  --- Prüfsumme/E/F ---> Golden-Run-Vergleich
                                                                          ^
                          iPhone Safari (Mensch öffnet Seite) -- JSON -> HTTPS-Server
```

### Key Interfaces

```gdscript
## tests/support/fakes/fake_scheibe.gd
## Zählende Scheibe: virtuelle Zeit, unabhängig von der Rechengeschwindigkeit.
class_name FakeScheibe extends ScheibenPort

var _jetzt_us: int = 0
var _je_aufruf_us: int = 100
var _budget_us: int = 8667

## Budget dieser Scheibe in Mikrosekunden (fest, vom Test gesetzt).
func budget_us() -> int:
	return _budget_us

## Virtuelle Zeit; wächst bei jedem Aufruf um den eingestellten Betrag.
func messen_us() -> int:
	_jetzt_us += _je_aufruf_us
	return _jetzt_us
```

```gdscript
## tests/support/fakes/fake_speicher.gd
## Speicher-Fake mit Modi für Fehlerfälle; teilbar zwischen zwei Kern-Instanzen.
class_name FakeSpeicher extends SpeicherPort

enum Modus { NORMAL, SCHEITERN, NIE_ANTWORTEN, VERSPAETET }

var modus: Modus = Modus.NORMAL
```

Die Signaturen von `SpeicherPort` und `ScheibenPort` legen ADR-0001 und ADR-0002 fest; die Beispiele zeigen nur die Form.

### Implementation Guidelines

- Tests **müssen** gdUnit4 headless mit dem Befehl aus `project.yaml` laufen; auf einem frischen Klon **muss** `--import` vorausgehen.
- Fakes **müssen** konkrete Unterklassen der Port-Basisklassen sein; `mock()` **darf nie** direkt auf eine `@abstract`-Port-Basisklasse angewandt werden (geprüft am 2026-12-07: Parse Error). `mock()` und `spy()` auf einen konkreten Fake sind erlaubt.
- Testdateien **müssen** `<system>_<feature>_test.gd` heißen, Funktionen `test_<szenario>_<erwartung>()`; jeder Test **muss** Arrange, Act und Assert zeigen.
- Unit-Tests **dürfen nicht** Dateisystem, Netzwerk, Datenbank, `Time` oder `OS` berühren; Uhr, Scheibe, Sichtbarkeit und Speicher **müssen** Fakes sein.
- Jeder Test **muss** seinen Zustand selbst aufbauen und abbauen; Testreihenfolge **darf nicht** zählen. Knoten **müssen** mit `auto_free` freigegeben werden.
- Der Kern und die Fachsysteme **dürfen nicht** wissen, ob ein Testbau oder ein Messbau läuft, außer über `KernEinstellungen.testbau` (nur vom Testgerüst gesetzt) und `KernEinstellungen.messbau` (vom Host aus dem Feature-Tag `messbau` gesetzt, vom Testgerüst für Headless-Laufzeiten nur mit `testbau = false`, Abschnitt 7).
- Im Messbau **muss** `testbau` aus sein; Sonden und Messbau-Seams **dürfen nur** an `messbau` hängen, Testbau-Seams, Invariantenprüfung je Ereignis und Prüfsummenvergleich **dürfen nur** an `testbau` hängen.
- Seams **müssen** in einer eigenen Klasse je System liegen und außerhalb ihres Baus (Testbau bzw. Messbau) ohne Wirkung bleiben.
- Jeder Fehlerfall-Test für einen Fake-Speicher-Modus **muss** zusätzlich den Fall ohne den Fehler enthalten (Gegenprobe), damit der Test den Fake nicht allein prüft.
- Eine Regressionsprüfung nach einem Fehler **muss** zuerst gegen den ungefixten Code scheitern (`.claude/rules/test-standards.md`).
- Messwerte unter 10 ms im Safari-Tab **dürfen nicht** als gemessen gemeldet werden; die Sonde **muss** über viele Scheiben aggregieren.
- Schwellen **müssen** aus der Klasse-B-Datei kommen, nicht aus dem Test.
- Browser-Prüfungen **müssen** über das Playwright-Plugin laufen; ein Golden-Run auf dem iPhone **muss** über Server und Ergebnis-Upload laufen, nicht über Playwright-WebKit.
- Der Golden-Run **muss** E und alle System-Zähler melden; jeder Wert über 0 ist ein Fehlschlag.
- Die Messliste **darf nicht** durch dieses Gerüst geändert oder kopiert werden.

## Alternatives Considered

### Alternative 1: Eigener Testläufer ohne Addon
- **Description**: Ein kleines Skript im Projekt führt `test_*`-Funktionen aus, ohne gdUnit4.
- **Pros**: Keine Abhängigkeit von Addon-Version und Godot-Version, keine Frage der Kompatibilität mit 4.7.2.
- **Cons**: Eigenbau von Assertions, Reports, Orphan-Erkennung und Exit-Codes; die Projektregeln (`coding-standards.md`, `test-standards.md`) und der Befehl in `project.yaml` setzen gdUnit4 voraus.
- **Estimated Effort**: höher.
- **Rejection Reason**: Das Projekt hat gdUnit4 als Standard festgelegt; der Eigenbau dupliziert Arbeit, die das Addon leistet.

### Alternative 2: Golden-Run nur mit Playwright-WebKit statt echtem iPhone
- **Description**: Safari-Gleichheit wird mit Playwrights WebKit geprüft, das sich automatisieren lässt.
- **Pros**: Vollautomatisch, keine Handarbeit.
- **Cons**: Der WebKit-Build von Playwright ist nicht iOS Safari auf dem Referenzgerät; die Spikes fanden Safari-spezifisches Verhalten (Timer 1 ms, IndexedDB, `pagehide`), das dort nicht auftritt. Kern AC-49 und AC-50 nennen ausdrücklich „Safari auf einem echten Apple-Gerät“.
- **Estimated Effort**: geringer.
- **Rejection Reason**: Es wäre kein Nachweis für die ACs; Playwright-WebKit bleibt höchstens ein Näherungswert.

### Alternative 3: Zeitmessende Fake-Scheibe mit echter Uhr
- **Description**: Die Fake-Scheibe nutzt die echte Uhr und ein echtes Zeitbudget wie im Spielbetrieb.
- **Pros**: Näher am Betrieb.
- **Cons**: Scheibenenden hängen von Rechnerlast ab; AC-30 (Ende nach 1, 7 und allen Ereignissen) wäre nicht reproduzierbar und verletzt die Vorgabe deterministischer Tests.
- **Estimated Effort**: gleich.
- **Rejection Reason**: Tests müssen deterministisch sein.

## Consequences

### Positive
- Ein Befehl, ein Exit-Code, ein Verzeichnisaufbau für alle Systeme.
- Fakes und Seams sind einmal definiert; jedes System testet gegen dieselben Modi.
- Der Golden-Run hat einen klaren Weg für Chrome und für das echte Gerät.
- Messwerte aus Safari werden nicht überinterpretiert.

### Negative
- Der Golden-Run auf dem iPhone bleibt Handarbeit und ist nicht in die CI einbaubar.
- Seams und Fakes sind zusätzlicher Code, der selbst Tests braucht.
- gdUnit4 6.2.3 läuft mit 4.7.2 headless, lokal und in der CI auf GitHub (Run 48635970499 grün).

### Neutral
- Headless-Laufzeiten sind nur Hinweise, die Budgets bestimmt allein das Referenzgerät.
- Browser-Prüfungen laufen über das Playwright-Plugin, nicht über gdUnit4.

## Risks

- **gdUnit4 läuft nicht mit 4.7.2.** Erledigt am 2026-12-06: 6.2.3 läuft (b2a2a1f). Ursprüngliche Mitigation: Installation und Befehl sind als erste Story angelegt; bei Scheitern entscheidet der Nutzer über eine ältere Godot-Version für Tests oder Alternative 1.
- **Exit-Codes weichen ab.** Mitigation: Die CI wertet jeden Wert außer 0 als Fehlschlag, die Einzelwerte sind nur Diagnose. Die Zuordnung ist am 2026-12-06 lokal geprüft; offen ist nur der erste Lauf auf GitHub.
- **WASM-Heap-Sonde liefert nichts.** Mitigation: Prüfung im ersten Bau-Spike; Rückfall auf Browser-seitige Messung über Playwright für Chromium, am iPhone auf manuelle Ablesung.
- **Der Fake-Speicher weicht vom IndexedDB-Verhalten ab** (WebKit-Rollback ist ungeprüft, ADR-0002). Mitigation: Die Spielstand-Messungen auf dem Gerät bleiben maßgeblich; der Fake gilt nur für Logik.
- **Seams leaken in den Spielerbetrieb.** Mitigation: `KernEinstellungen.testbau`, `KernEinstellungen.messbau` und der Scan-Test; Seams ohne Wirkung außerhalb ihres Baus.
- **Zeitabhängige Tests schleichen sich ein.** Mitigation: Fake-Uhr und zählende Scheibe sind die einzigen Zeitquellen in Tests; Review und Scan.

## GDD Requirements Addressed

| GDD System | Requirement | How This ADR Addresses It |
|------------|-------------|--------------------------|
| simulationskern.md | Z.558, AC-02, AC-30, AC-31, AC-34 (Fixture `SZ`, Scan, Nachholen gleich sekundenweise, Fork) | Abschnitte 2, 3 und 4 |
| simulationskern.md | AC-24, AC-60, AC-73, AC-75, AC-77, AC-78 (Fake-Sichtbarkeit, Fake-Speicher-Modi) | Abschnitt 3 |
| simulationskern.md | AC-45, AC-66 (zwei Instanzen, ein Speicher) | Abschnitt 3 |
| simulationskern.md | AC-49, AC-50 (Golden-Run Chrome und Safari) | Abschnitt 5 |
| simulationskern.md | AC-51 bis AC-54 (Messung auf dem Referenzgerät) | Abschnitt 7 und 8 |
| simulationskern.md | Z.426 (Fehlerzähler E in CI) | Abschnitt 4, Fehlerzähler |
| TR-ereignisse-011, TR-ereignisse-012 | Test-Seams im Kern; Nachholen gleich Sekunde für Sekunde | Abschnitt 6 und 4 |
| TR-fracht-006, TR-fracht-012 | Seam `wegplan_rechnungen`; Speichern und Laden identisch | Abschnitt 6 und 4 |
| TR-spielstand-001 | Fake-Speicher mit gleicher Schnittstelle headless und in Tests | Abschnitt 3 |
| TR-ki-008, TR-ki-009 | Leseprotokoll der KI; Messung von `ki_zug_us` auf dem Gerät | Abschnitt 6 und 7 |
| TR-messung-001 | Architektur-Scan: 0 Aufrufe der Kommando-Schnittstelle in der Messung | Abschnitt 4, Scans |
| TR-nachweis-011 | 0 Fließkomma-Typen und -Literale im Quelltext | Abschnitt 4, Scans |
| TR-karte-001 | 1 000 Bilder plus Tipps ergeben ein leeres Kommando-Log | Integrationstest unter `tests/integration/karte/` |
| TR-schiffe-007 | Gerätebudget iPhone: 7 000 Ereignisse in höchstens 1 000 ms | Abschnitt 7, Gerätemessung |
| TR-liniennetz-011 | 48 h Nachholen unter `nachhol_budget_us` auf dem iPhone | Abschnitt 7 und 8 |
| TR-prognose-012 | Keine Wirkung des Forks nach außen | Abschnitt 4, Fork |
| TR-engpass-010, TR-fracht-011, TR-liniennetz-012, TR-wirtschaft-010, TR-schiffe-012, TR-brennpunkte-009 | Sichtbare Antwort auf Tippen in höchstens 100 ms, gemessen am Gerät | Abschnitt 7, Sonde „Antwortzeit auf Tippen“; Budget in ADR-0007 Abschnitt 5 |

## Performance Implications
- **CPU**: Das Testgerüst läuft nicht im Spielerbetrieb. Die Sonden laufen nur im Messbau; ihr Eigenaufwand ist ungemessen und muss in der Messung als Fehlerquelle genannt werden. Die Invarianten-Prüfung nach jedem Ereignis (ADR-0005) verlangsamt nur Testbauten; im Messbau läuft sie nicht, weil dort `testbau` aus ist.
- **Memory**: Der Messbau führt kleine Zähler je Ereignisart. Die Heap-Sonde liest nur den Höchststand. Gegen `memory_ceiling_mb` 512 wird verglichen.
- **Load Time**: Keine Wirkung im Spielerbetrieb.
- **Network**: Der Golden-Run auf dem Gerät sendet ein kleines Ergebnis-JSON an den lokalen HTTPS-Server; kein Netz im Spielerbetrieb.

## Migration Plan

Es gibt keinen bestehenden Testcode. Reihenfolge: (1) gdUnit4 installieren und den Befehl samt `--import` verifizieren; (2) `tests/support/` mit den Fakes und ihren Selbsttests; (3) die Architektur-Scans; (4) Fixture `SZ` mit der Kern-Story; (5) Golden-Run-Seite und Ergebnis-Server nach dem Muster von Spike 1; (6) Sonden im ersten Bau-Spike. Die Spikes unter `prototypes/` bleiben unverändert und werden nicht ins Testgerüst übernommen.

**Rollback plan**: Scheitert gdUnit4 mit 4.7.2, bleibt der Testbefehl in `project.yaml` unverändert, und der Nutzer entscheidet zwischen einer anderen Testversion und einem kleinen eigenen Läufer (Alternative 1). Fakes, Seams und Scans sind vom Läufer unabhängig und bleiben erhalten.

## Validation Criteria

- Auf einem frischen Klon liefert `--import` gefolgt vom Testbefehl Exit-Code 0 mit mindestens einem Test.
- Jeder Fake-Modus hat einen bestandenen Selbsttest.
- `SZ` ergibt sekundenweise und als Nachholen gleiche Prüfsumme, E = 0 und alle System-Zähler = 0.
- Die Scans finden 0 Verstöße und scheitern an einem eingebauten Verstoß (Gegenprobe).
- Der Golden-Run liefert je Seed gleiche Prüfsummen in Headless, Chromium und Safari am Referenzgerät.
- Die WASM-Heap-Sonde liefert im Web-Build einen Wert größer 0.
- Kein Messwert unter 10 ms im Safari-Tab wird als „gemessen“ berichtet.

## GDD-Folge-Änderungen und Widersprüche

Dieses ADR ändert keine GDD und keine Datei der Messliste.

- „Ereignisbudget je System“ und „Dauer des Platz-Kodierens“ werden in der jeweiligen Story über ihre Abnahmekriterien gemessen (Nutzerentscheidung vom 2026-11-24: nicht in der Messliste).
- `architecture.md` listet für ADR-0008 die Schicht „übergreifend“; die Vorlage kennt nur Foundation, Core, Feature und Presentation. Dieses ADR führt Foundation.
- `simulationskern.md` Z.426 (Fehlerzähler in CI) ist um die System-Zähler zu erweitern (ADR-0005).
- ~~`project.yaml` führt den Testbefehl mit absolutem Pfad~~ — erledigt in f632d7e: `commands.test` ist `tools/ci/run-tests.sh`. `commands.run` und `commands.smoke` führen weiter einen absoluten Pfad.

## Related

- ADR-0001 (`docs/architecture/adr-0001-simulationskern.md`): Ports und Fork; wird parallel geschrieben, hier nur verwiesen.
- ADR-0002: Spielstand und Speicher-Port (Fake-Speicher, WebKit-Rollback ungeprüft).
- ADR-0003: Host (Sichtbarkeitssignal, Leerlauf).
- ADR-0005 (`docs/architecture/adr-0005-fachsystem-modulvertrag.md`): Seams, Invarianten, Fehlerzähler.
- `production/estimates/pruefpunkt-a-messliste.md` (Messungen, nur Verweis).
- `.claude/docs/coding-standards.md`, `.claude/rules/test-standards.md`.
- `prototypes/simulationskern-spike-2026-11-09/`, `-spike2-`, `-spike3-` (Golden-Run-Muster, Messverfahren, Server).
