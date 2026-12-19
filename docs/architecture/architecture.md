# Ocean Trade Dominion — Master Architecture

## Document Status

- **Version:** 1 (Entwurf)
- **Last Updated:** 2026-12-11 (Re-Review R1 und R2 aus `architecture-review-2026-12-11.md`: `NachweisPort` ersetzt `FensterGrenzePort`, `KernEinstellungen` in der Zeile Simulationskern der Module Ownership); zuvor 2026-12-11 (Befund I2 aus `architecture-review-2026-12-11.md`: `FensterGrenzePort` in der Zeile Simulationskern der Module Ownership); zuvor 2026-12-09 (Nachzug UX-Review 2026-12-09: Geräte-Speicher im Web-Plattform-Bündel, TR-oberflaeche-013, Zahl der TR-IDs); zuvor 2026-12-06 (Ergänzungen aus dem Architektur-Review `docs/architecture/architecture-review-2026-12-06.md`: Zahl der TR-IDs, Leerlauf nach ADR-0003, Web-Plattform-Bündel); zuvor 2026-11-23
- **Engine:** Godot 4.7.2 (`.godot-sdk/`, nur Web-Exportvorlagen), GDScript, Web-Export, Compatibility-Renderer
- **Referenzgerät:** iPhone mit Safari (Tab und Home-Screen-App)
- **GDDs Covered:** alle 20 Approved-MVP-GDDs aus `design/gdd/systems-index.md`: Simulationskern, Weltdaten, Spielstand, Liniennetz und Takt, Fracht und Nachfrage, Schiffe und Reisen, Engpass und Grundsätze, Wirtschaft und Abrechnung, Brennpunkte und Maßnahmen, Prognose, Nachweis, Investitionen und Netzstile, KI-Reederei, Ereignisse, Karte und Netzdarstellung, Zeitraffer/Rückkehr/Logbuch, Entscheidungs-Oberfläche, Reederei-Identität, Einstieg, Test-Messung
- **ADRs Referenced:** ADR-0001 bis ADR-0008 (alle Accepted am 2026-12-11, gemeinsame Freigabe des Nutzers; siehe „Required ADRs“)
- **Technical Requirements Baseline:** `docs/architecture/tr-baseline-vorlaeufig.md`, 228 TR-IDs plus TR-kern-001 bis TR-kern-014 aus ADR-0001, zusammen 242, davon 1 entfallen (TR-investitionen-007; TR-oberflaeche-013 neu am 2026-12-09); die IDs sind seit dem Architektur-Review vom 2026-12-06 fest und stehen in `docs/architecture/tr-registry.yaml`
- **TD-ARCHITECTURE:** 2026-11-23 — skipped — lean mode
- **LP-FEASIBILITY:** 2026-11-23 — skipped — lean mode
- **Messpunkte:** Die offenen Messungen stehen in `production/estimates/pruefpunkt-a-messliste.md` (Commit ed9fe58). Dieses Dokument und die ADRs verweisen nur darauf und kopieren die Liste nicht.

## Engine Knowledge Gap Summary

Das Sprachmodell kennt Godot etwa bis 4.3. Die Versionen 4.5, 4.6 und 4.7 liegen nach dem Wissensstand; maßgeblich ist `docs/engine-reference/godot/`.

| Bereich | Risiko | Wirkung auf diese Architektur |
|---|---|---|
| GDScript-Sprache (4.5–4.7) | HOCH | Überschreibungen erben typisierte Rückgaben und brauchen ein explizites `return`; `@abstract` und variadische Argumente sind verfügbar; das Schreiben eines Elements eines Packed-Arrays ruft keinen Setter mehr. Der Modulvertrag (ADR-0005) nutzt `@abstract` für Fachsystem-Basisklassen. |
| Web-Export | HOCH | Nur Single-Thread-Export (`thread_support=false`): alle Rechenarbeit läuft in Zeitscheiben im Hauptthread. HTTPS ist auf dem iPhone Pflicht. `user://` bestätigt das Schreiben nicht und ist für Spielstände ungeeignet; der Spielstand nutzt eine eigene IndexedDB über `JavaScriptBridge` (ADR-0002). JavaScriptBridge-Callbacks müssen als Referenz gehalten werden. `pagehide` und `visibilitychange` sind unzuverlässig (Spike 3: 0 von 68 Schreibvorgängen bei `pagehide`). |
| JSON und Zahlen | HOCH | Godots JSON liest Zahlen als Float (Spike 1). Regeldaten dürfen Zahlen nicht als JSON-Zahl tragen (ADR-0004). int64-Werte gehen nie als JS-Zahl über die `JavaScriptBridge`, nur als Byte-Puffer (ADR-0002). |
| Eingabe (4.6+) | MITTEL | Maus und Tastatur nutzen `DEVICE_ID_MOUSE` und `DEVICE_ID_KEYBOARD`, nicht Gerät 0; doppelter Fokus seit 4.6. Betrifft Karte und Entscheidungs-Oberfläche (ADR-0007). |
| Leerlauf und Zeichnen | MITTEL | `low_processor_mode` zeichnete im Spike 2 Bilder/s im Leerlauf und 60 Bilder/s beim Ziehen. Er verträgt sich nicht ohne Weiteres mit Rechenscheiben, die je Bild verteilt werden (ADR-0003). |
| Speicher-Messung | MITTEL | `OS.get_static_memory_usage()` liefert im Web 0. Speicher wird als WASM-Heap-Spitze gemessen (`project.yaml`: `memory_measure: wasm_heap_peak`, ADR-0008). |
| Barrierefreiheit (AccessKit, 4.5+) | MITTEL | Nicht Teil dieser ADR-Runde; im späteren Web-Plattform-Bündel. |
| WebKit-IndexedDB | NICHT BELEGBAR | Ob WebKit abgebrochene Transaktionen vollständig zurückrollt, ist ungeprüft. ADR-0002 ist mit der Klausel „WebKit-Rollback-Test“ als Risikoannahme Accepted (2026-12-11). |

## Technical Requirements Baseline

Die 228 Anforderungen stehen mit Zeilenverweisen in `docs/architecture/tr-baseline-vorlaeufig.md`; mit TR-kern-001 bis TR-kern-014 aus ADR-0001 sind es 242 IDs, davon 1 entfallen (TR-investitionen-007). `/architecture-review` hat am 2026-12-06 die IDs festgelegt und `docs/architecture/tr-registry.yaml` gefüllt. Die Kausal-Tag-Anforderungen sind seit dff2672 aus den GDDs und der Baseline entfernt (ADR-0001, Abschnitt Tags).

## System Layer Map

```
┌───────────────────────────────────────────────────────────────────────────┐
│ PRESENTATION   Karte und Netzdarstellung · Zeitraffer/Rückkehr/Logbuch ·  │
│                Entscheidungs-Oberfläche · Reederei-Identität (UI) ·      │
│                Einstieg                                                   │
├───────────────────────────────────────────────────────────────────────────┤
│ FEATURE        Brennpunkte und Maßnahmen · Prognose · Nachweis ·          │
│                Investitionen und Netzstile · KI-Reederei · Ereignisse ·   │
│                Test-Messung                                               │
├───────────────────────────────────────────────────────────────────────────┤
│ CORE           Liniennetz und Takt · Fracht und Nachfrage ·               │
│                Schiffe und Reisen · Engpass und Grundsätze ·              │
│                Wirtschaft und Abrechnung                                  │
├───────────────────────────────────────────────────────────────────────────┤
│ FOUNDATION     Simulationskern · Weltdaten/Regeldaten-Lader · Spielstand  │
│                · Host (Uhr, Sichtbarkeit, Scheibenbudget, Hauptschleife)  │
├───────────────────────────────────────────────────────────────────────────┤
│ PLATFORM       Godot 4.7.2 Web (Single-Thread, Compatibility) · WebKit/   │
│                Safari · IndexedDB · JavaScriptBridge · Service Worker     │
└───────────────────────────────────────────────────────────────────────────┘
```

**Warum so geschnitten.** Der Simulationskern ist die Stelle, an der Determinismus, Nachholen, Fork und Speichern zusammenlaufen; er darf nichts von Engine, Szene oder Oberfläche wissen (Konzept-Bedingung 1). Deshalb liegen Kern, Regeldaten-Lader und Spielstand in der Foundation, aber getrennt: Der Kern definiert die Ports, der Host und der Spielstand füllen sie. Der Host ist die einzige Schicht, die Godot-Knoten, Uhr und Browser-Ereignisse kennt.

Die fünf Core-Systeme sind die Fachlogik des Liniennetzes. Sie rufen sich innerhalb eines Ereignisses synchron auf (zum Beispiel Schiffe → Liniennetz `abfahrt_reservieren`), wie die GDDs es festlegen; das ist erlaubt, weil sie alle im selben Kernschritt und im selben Zustand laufen.

Die Feature-Systeme bauen darauf auf: Entscheiden (Brennpunkte, Prognose, Nachweis, Investitionen), Gegenspieler (KI-Reederei), Störungen (Ereignisse) und Messung. Prognose und Nachweis brauchen den Fork des Kerns.

Presentation liest nur Lesesichten (Snapshots) und den Ereignisstrom. Sie schreibt nie in den Zustand. Das gilt für den Spielzustand; geprüfte, unveränderliche Wertobjekte der Konfiguration ohne Zustand übergibt der Host beim Aufbau (`NachweisSchliesszeiten` an Einstieg und Karte nach ADR-0013, `IdentitaetGruendungsdaten` nur an das Gründungsblatt nach ADR-0014; Nachtrag 2026-12-19). Der einzige Schreibweg ist der Kommando-Port, und den benutzt nur die Entscheidungs-Oberfläche.

**Zu Index-Zeile 39 (A15).** Der Index sagt „Spielstand hängt vom Simulationskern ab“. Das bleibt richtig: Der Kern definiert den Port `SpeicherPort` (Schnittstelle, keine Implementierung), der Spielstand implementiert ihn samt Schema, und der Host verdrahtet beide. Der Kern hängt damit nur von seiner eigenen Schnittstelle ab, nie vom Spielstand. Die Abhängigkeit „hart“ in der Kern-Tabelle meint den Port, nicht das Modul (ADR-0001, ADR-0002).

## Module Ownership

Code-Wurzel `src/` (Godot), Tests unter `tests/unit/<system>/` und `tests/integration/<system>/`.

| Modul | Pfad | Besitzt | Stellt bereit | Verbraucht | Engine-APIs (Risiko) |
|---|---|---|---|---|---|
| Simulationskern | `src/kern/` | Ereigniswarteschlange, Spielzeit, PRNG-Zustand, Kommando-Log, Journal-Auftrag, Eingriffs-IDs, Besitzer und `quelle`, Zustand Laden/Nachholen/Live/Pausiert, Fork, Zwischenstände, Kontrollverläufe | `KommandoPort`, `LesesichtPort`, `EreignisstromPort`, Fork-API, Modul-Registrierung | `SpeicherPort`, `UhrPort`, `ScheibenPort` (vom Host injiziert); `NachweisPort` (vom Nachweis implementiert, vom Host mit `Kern.nachweis_anmelden` angemeldet; einziger Weg Kern → Nachweis; ADR-0001 Entscheidung 3 und Key Interfaces, ADR-0006 §3; 2026-12-11, Re-Review R1, ersetzt `FensterGrenzePort`); `KernEinstellungen` (vom Host bzw. Testgerüst in `Kern._init`; Re-Review R2); Regeldaten | nur `RefCounted`, `PackedByteArray`, `PackedInt64Array` (NIEDRIG); keine Knoten, kein `Time`, kein `OS` |
| Gemeinsamer Wertbaum-Kodierer | `src/gemeinsam/wertbaum/` | kanonische Kodierung für Prüfsumme, Abdruck und Spielstand | Kodieren/Dekodieren | nichts | keine (NIEDRIG) |
| Regeldaten/Weltdaten | `src/welt/` | Regeldaten (Klasse A), Darstellungsdaten, Klasse-B-Stellschrauben, Abdruck | unveränderliche Lese-Objekte, `hat_kennung`, Ladeprüfung | Dateien aus `assets/data/` | `FileAccess` (NIEDRIG), eigener Zahlenparser statt JSON-Zahlen (ADR-0004) |
| Spielstand | `src/spielstand/` | Schema `LWSS`, Plätze, Journal-Store, Generation, Migrationen, Export `LWEX` | Implementierung von `SpeicherPort`, Export/Import | Kern-Zustandsblöcke je Abschnitt | `JavaScriptBridge` (HOCH), IndexedDB, Fake-Speicher headless |
| Host | `src/host/` | Hauptschleife, Uhr, Sichtbarkeit, Scheibenbudget, Leerlaufmodus, Drosselungs-Erkennung | `UhrPort`, `ScheibenPort`, Lebenszyklus | Kern, Spielstand, Presentation | `Node._process`, `OS.low_processor_usage_mode`, `JavaScriptBridge` (HOCH) |
| Core-Fachsysteme | `src/systeme/<system>/` (`liniennetz`, `fracht`, `schiffe`, `engpass`, `wirtschaft`) | je ihren Zustandsabschnitt | Kommando-Prüfung ihrer Kommandoarten, Lesesichten, synchrone Fachaufrufe | Kern-Modulvertrag, Regeldaten | keine (Kernlogik, `RefCounted`) |
| Feature-Fachsysteme | `src/systeme/<system>/` (`brennpunkte`, `prognose`, `nachweis`, `investitionen`, `ki`, `ereignisse`, `messung`) | je ihren Abschnitt bzw. `verwaltung` | Lesesichten, Kommandoarten (Investitionen), Fork-Aufträge (Prognose, Nachweis) | Kern, Core-Lesesichten | keine |
| Presentation | `src/anzeige/<screen>/` (`karte`, `zeitraffer`, `oberflaeche`, `identitaet`, `einstieg`) | Szenen, Darstellungszustand (Kamera, Auswahl) | Darstellung, Eingabe | Lesesichten, Ereignisstrom, `KommandoPort` (nur Oberfläche) | `Control`, `CanvasItem`, Eingabe 4.6+ (MITTEL) |

**Kommando-Sender (A9, vollständig).** Kommandos erreichen den Kern nur über den `KommandoPort` (`kommando_pruefen`, `kommando_senden`).

- **Entscheidungs-Oberfläche:** die einzige Spieler-Front. Sie sendet alle Spielerkommandos und ruft `kommando_pruefen` beim Öffnen und bei jedem neuen Snapshot. Sie liest keinen Kernzustand, nur Lesesichten und den Kern-Status über `LesesichtPort`.
- **KI-Reederei:** sendet ihre Kommandos innerhalb des Kerns über dieselbe Kommando-API (Konzept-Bedingung 4), mit Eingriffs-ID 0.
- **Prognose:** sendet Kandidaten-Kommandos nur in ihre eigenen Forks, nie in Live.
- **Nachweis:** sendet nicht. Im Kontrollverlauf spielt der Kern die geloggten Spielerkommandos ohne den gemessenen Eingriff selbst ab (Kern Regel 17).
- **Testgerüst:** sendet über den Port nur in Testbauten. Test-Messung sendet nie (Test-Messung AC-1/AC-2), sie liest nur.

Die Systeme Liniennetz (`takt_setzen`, `linie_aufloesen`), Schiffe (`schiffszahl_setzen`), Engpass (`grundsatz_setzen`), Wirtschaft (`kredit_aufnehmen`, `kredit_tilgen`) und Investitionen (`linie_kaufen`, `kai_kaufen`, `schiff_kaufen`, `region_erschliessen`) sind keine Sender. Sie **besitzen** ihre Kommandoarten, das heißt, sie prüfen sie und führen sie aus. Brennpunkte erzeugt die Kandidaten für Maßnahmen und erhält angenommene Kommandos als Meldung (Kern Z.106), um Maßnahmen zu zählen; gesendet wird von der Oberfläche.

## Data Flow

### 1. Bild-Schleife (Live)

```
Host._process(delta)
  ├─ UhrPort.jetzt() → Zielzeit
  ├─ Kern.scheibe(budget_us)         # Live-Ereignisse bis Zielzeit
  │    └─ danach Restbudget: Kontrollverlauf-Anteil, Prognose-Fork (Rangfolge ADR-0001)
  ├─ Kern.snapshot_wenn_neu() → Lesesichten (unveränderlich, Snapshot-ID)
  ├─ Presentation liest Snapshot; Karte zeichnet nur bei neuem Snapshot/Übergang/Ziehen
  └─ low_processor_mode dauerhaft an; Leerlauf (keine Rechenarbeit offen) → Engine.max_fps = leerlauf_takt_fps, offene Arbeit → Engine.max_fps = 0 (ADR-0003)
```

Synchron, im Hauptthread. Der Kern hält keine Godot-Referenzen; Lesesichten sind Kopien oder unveränderliche Objekte.

### 2. Kommando-Pfad

```
Oberfläche ──kommando_pruefen──▶ Kern ──▶ besitzendes Fachsystem (wirkungsfreie Prüfung) ──▶ Ergebnis
Oberfläche ──kommando_senden──▶ Kern: Prüfung → Log-Index → Journal-Auftrag an SpeicherPort
                                          ◀── oncomplete (Bestätigung) ──┘
                                  Kern wendet Kommando in Phase 255 an → Meldung an Brennpunkte/Nachweis
Oberfläche wartet auf Bestätigung (EO L77); nach journal_frist_ms 2000 ohne Bestätigung: Pausiert, „Sichern hängt“
```

### 3. Laden und Nachholen

```
Start → Regeldaten laden (Klasse A + B gemeinsam geprüft, ADR-0004)
      → Generation beanspruchen → Plätze lesen, gültigen wählen (Prüfsumme)
      → Formatmigration → Abschnitts-Migrationen mit hat_kennung
      → Journal ab journal_basis anhängen (wirkt noch nicht)
      → Abgeleitetes neu bauen (Fracht-Wegplan, Kai-Zuweisung) → Invarianten über Systemgrenzen
        (11 Schritte, verbindlich in ADR-0002 Abschnitt 9)
      → Kern Zustand Nachholen: Journal-Kommandos wirken an ihrem Log-Index; Zeitscheiben bis Uhrzeit
           └─ fällige Kontrollverläufe laufen im Nachweis-Vorlauf mit (S1-c, ADR-0001/0006)
      → Live; Zeitraffer spielt den Ereignisstrom mit Gegendruck t_lauf ab
```

### 4. Sichern

Der Kern sichert am Ereignisrand: bei jedem Kommando (Journal), alle `nachhol_sicherung_s` im Nachholen, beim Wechsel nach Pausiert. Plätze werden abwechselnd geschrieben; Bestätigung erst auf `oncomplete` der IndexedDB-Transaktion. Headless nutzt der Kern einen Fake-Speicher.

### 5. Fork (Prognose und Kontrollverlauf)

```
Kern.fork(art, seed_ersatz) → tiefe Kopie aller Zustandsabschnitte (Spike 2: 442 KB, 0,56 ms)
                            + geteilte Referenz auf unveränderliche abgeleitete Objekte (Fracht-Wegplan)
Fork rechnet in Restbudget-Scheiben, sendet eigene Kommandos, liefert Ergebnis an Prognose/Nachweis, wird verworfen
```

### 6. Ereignisstrom zum Zeitraffer

Der Kern bietet einen `EreignisstromPort`: Der Zeitraffer abonniert Ereignisse des Nachholens und meldet seinen Abspielstand `t_lauf` als Gegendruck zurück. Das ist ein deklarierter Port, keine Abhängigkeit des Kerns vom Zeitraffer (Folge-Änderung Kern L111/L114).

### 7. Messung

Test-Messung liest das Kommando-Log und die Zähler über eine deklarierte Log-Lesesicht des `LesesichtPort`, nicht über Kern-Interna (Folge-Änderung Test-Messung L61).

## API Boundaries

Pseudocode in GDScript-Notation; die verbindlichen Signaturen legen die ADRs fest.

```gdscript
# src/kern/ports/kommando_port.gd — einzige Schreibschnittstelle
class_name KommandoPort extends RefCounted
func kommando_pruefen(kommando: Kommando) -> PruefErgebnis      # wirkungsfrei, deterministisch
func kommando_senden(kommando: Kommando) -> KommandoAuftrag       # liefert Log-Index; Bestätigung später
signal kommando_bestaetigt(log_index: int)
signal kommando_abgelehnt(log_index: int, grund: StringName)

# src/kern/ports/speicher_port.gd — vom Spielstand implementiert, vom Host injiziert
@abstract class_name SpeicherPort extends RefCounted
@abstract func platz_schreiben(nummer: int, daten: PackedByteArray, generation: int) -> void
@abstract func journal_anhaengen(eintrag: PackedByteArray, generation: int) -> void
@abstract func laden() -> LadeErgebnis
signal geschrieben(auftrag_id: int, ok: bool)

# src/kern/ports/uhr_port.gd und scheiben_port.gd — vom Host injiziert
@abstract class_name UhrPort extends RefCounted
@abstract func jetzt_s() -> int                 # ganzzahlige Spielzeit ab UTC-Epoche
@abstract class_name ScheibenPort extends RefCounted
@abstract func budget_us() -> int               # Rechenbudget dieses Bildes
@abstract func messen_us() -> int               # monotone Wanduhr für Scheibenende
```

**Invarianten der Grenzen.**

- Presentation ruft nur `LesesichtPort`, `EreignisstromPort` und (nur Oberfläche) `KommandoPort`.
- Fachsysteme kennen keine Godot-Knoten, keine Uhr und keinen Browser. Ihre Zeit ist die Spielzeit des Kerns.
- Lesesichten sind unveränderlich oder Kopien; Schreiben in eine Rückgabe ändert den Zustand nicht (Weltdaten AC-19, Karte AC-12).
- Kein System iteriert über ungeordnete Container im Kern (Konzept-Bedingung 5).
- Werte, die zwei Systeme halten (Engpass `belegt` gegen Schiffe „Am Kai“, Fracht bediente Linien gegen `schiffe_zugeteilt`, Kaufmarken gegen Flotte), prüft eine Invarianten-Prüfung über Systemgrenzen nach dem Laden und in Testbauten nach jedem Ereignis (ADR-0005).

## ADR Audit

Unter `docs/architecture/` lag vor dieser Runde kein ADR. Es gibt nichts zu prüfen; alle Entscheidungen entstehen mit ADR-0001 bis ADR-0008.

## Required ADRs

### Diese Runde (alle Accepted am 2026-12-11, gemeinsame Freigabe des Nutzers)

| ADR | Titel | Schicht | Freigabe und Klausel |
|---|---|---|---|
| ADR-0001 | Simulationskern: Ausführung, Kommandos, Fork und Rechenrangfolge | Foundation | Nutzerfreigabe mit Revisionsklausel „Messung an Prüfpunkt A“ (D5-Rechenzeit, Dauerlast, Prognose-Laufzeit; Entscheidung des Nutzers 2026-12-10) |
| ADR-0002 | Spielstand und Speicher-Port | Foundation | Offene Punkte vor Accepted geschlossen; Nutzerfreigabe mit Klausel „WebKit-Rollback-Test“ als Risikoannahme (Entscheidung des Nutzers 2026-12-10) |
| ADR-0003 | Host, Hauptschleife und Web-Plattform | Foundation | Nutzerfreigabe mit Revisionsklausel „Messung an Prüfpunkt A“ (Dauerlast, Web-Verhalten E4, E5; Entscheidung des Nutzers 2026-12-10) |
| ADR-0004 | Regeldaten, Weltdaten und Datenformat | Foundation | Nutzerfreigabe |
| ADR-0005 | Fachsystem-Modulvertrag | Core | Nutzerfreigabe |
| ADR-0006 | Prognose- und Nachweis-Pipeline (Kontrollverläufe) | Feature | Offene Punkte vor Accepted geschlossen; Nutzerfreigabe mit Revisionsklausel „Messung an Prüfpunkt A“ (D5, Prognose-Laufzeit; Entscheidung des Nutzers 2026-12-10) |
| ADR-0007 | Darstellung: Lesesichten, Ereignisstrom, Render-on-Demand | Presentation | Nutzerfreigabe |
| ADR-0008 | Test- und Messinfrastruktur | Foundation | Nutzerfreigabe |

### Später (vor `/create-epics` der betroffenen Schicht)

- **Web-Plattform-Bündel:** Zoom und Gesten sperren, Safe Area, Systemgeste Zurück, iOS-Erkennung, `prefers-reduced-motion`, Bildschirmtastatur (Namensfeld des Gründungsblatts gegen EO „Import als Text“), AccessKit, Schriftskalierung mit der Systemschrift bis 200 % (TR-einstieg-010: Quelle der Systemschriftgröße im Web und Weg in das Theme) und Erkennung des Querformats mit Vollbild-Hinweis ohne Eingabe (TR-oberflaeche-011) sowie der Geräte-Speicher für Geräte-Einstellungen wie „Bewegung reduzieren“, außerhalb des Spielstands und mit Rückfall bis zum Neuladen, wenn das Schreiben scheitert (TR-oberflaeche-013, EO Regel 24; Nachzug 2026-12-09). Die ersten beiden Punkte hat das Architektur-Review vom 2026-12-06 hier zugeordnet, den Geräte-Speicher das UX-Review vom 2026-12-09; keine bestehende ADR deckt sie.
- **Offline-Start, Service Worker und PWA-Manifest** (ungeprüft in allen Spikes).
- **Text und Lokalisierung:** Unicode-NFC und Casefolding für die Namensprüfung (Identität O10, in GDScript ungeprüft).
- **Build und Auslieferung:** Build-Befehl in `project.yaml` fehlt; Brotli, Cache, HTTPS-Zertifikat.

## Architecture Principles

1. **Der Kern ist headless, deterministisch und billig kopierbar.** Nur Ganzzahl- und Festkommawerte, PRNG je Ziehung aus Weltseed, Quelle, Ereignisart und Index, keine Godot-Knoten im Kern, Zustand als kopierbare Blöcke (Konzept-Bedingungen 1, 5 und neu 11).
2. **Ein Schreibweg.** Jede Zustandsänderung ist ein geprüftes Kommando im Log; Spieler und KI nutzen dieselbe API, Forks ihre eigene Instanz (Konzept-Bedingung 4).
3. **Abhängigkeiten zeigen auf Schnittstellen.** Der Kern definiert Ports, Host und Spielstand füllen sie. Plattformcode (`JavaScriptBridge`, `Time`, `OS`) liegt nur im Host und im Spielstand-Adapter.
4. **Rechnen in Zeitscheiben mit klarer Rangfolge.** Single-Thread-Web erlaubt nur Arbeit in Bildscheiben; jede Arbeit hat ein Budget mit Einheit (Wanduhr des Hauptthreads in µs) und eine Rangfolge (ADR-0001).
5. **Daten statt Code, zweimal geprüft.** Regeln und Stellschrauben kommen aus versionierten Dateien, Klasse A und Klasse B werden gemeinsam geprüft, Zahlen nie als Float gelesen.

## Entscheidungen dieser Runde zu den angenommenen Risiken des Gate-Checks

Quelle der Risiken: `production/gate-checks/gate-check-technical-setup-2026-11-23.md`. Die vollständige Abdeckung mit Abschnitt und Status steht am Anfang von ADR-0001.

| Punkt | Entscheidung | Wo | Status |
|---|---|---|---|
| S1-c | Fällige Kontrollverläufe laufen mit eigenem Budget im Nachholen mit (Nachweis-Vorlauf), der Rest neben Live | ADR-0001, ADR-0006 | Nutzer entschieden 2026-11-23 |
| S2-a | `zwischenstand_max` bleibt 2; der älteste rechnet zuerst; ein dritter macht den ältesten „nicht ermittelt“ | ADR-0006 | entschieden; Warnhinweis vor dem Bestätigen ist optionale GDD-Folge |
| S2-b | Rangfolge Live → Nachweis-Vorlauf → Prognose → Kontrollverlauf, mit garantiertem Mindestanteil `kontroll_anteil_min` für Kontrollverläufe | ADR-0001 | entschieden; Prognose-Laufzeit wird an A gemessen |
| A9 | Vollständige Sender-Liste und Lesewege (oben) | dieses Dokument, ADR-0005, ADR-0007 | entschieden |
| A15 | Port-Umkehr: Kern definiert `SpeicherPort`, Spielstand implementiert; Index bleibt „Spielstand → Kern“ | dieses Dokument, ADR-0001, ADR-0002 | entschieden |
| Tag-Listen | Entfallen im MVP; Eingriffs-ID nur in Kommando und Log | ADR-0001 | Nutzer entschieden 2026-11-23 |
| Invariante | Lader prüft `eingriffe_nachweis_max` + `investitionen_nachweis_max` ≤ 5 und Querbedingungen über Klasse A und B | ADR-0004 | entschieden |
| Akku/Drosselung | Kontrollverläufe zurückstellen bei gemessener Drosselung oder niedrigem Akku | ADR-0003, ADR-0001 | entschieden |
| Zustandskopie | Wird Konzept-Bedingung 11 | ADR-0001; Folge-Änderung `game-concept.md` | Nutzer entschieden 2026-11-23 |
| KI-Zug-Schwelle | Befund-Schwelle der KI wird an `c_max_us` gekoppelt | ADR-0005 | Nutzer entschieden 2026-11-23 |

## GDD-Folge-Änderungen

Diese Änderungen folgen aus den ADRs. Jede braucht die Freigabe des Nutzers je GDD; dieses Dokument ändert keine GDD.

| GDD | Stelle | Änderung |
|---|---|---|
| `game-concept.md` | Bedingung 8 | „Zuordnung über Eingriffs-ID im Kommando-Log und Kontrollverlauf“ statt Kausal-Tags |
| `game-concept.md` | nach Bedingung 10 | Neue Bedingung 11: Zustand vollständig und billig kopierbar (Fork), bitgleiches Weiterrechnen |
| `simulationskern.md` | Regel 25, Z.97 | Kontrollverläufe auch im Nachholen (Nachweis-Vorlauf mit Budget) |
| `simulationskern.md` | Regel 15, Regel 19, `tags_je_objekt_max`, AC-22, AC-58 | Tag-Listen und `tags_gekappt` streichen |
| `simulationskern.md` | Regel 25 „je Bild“ | heißt je Durchlauf der Hauptschleife; `gedrosselt` stellt Kontrollverläufe zurück (ADR-0003) |
| `simulationskern.md` | Z.426 | Fehlerzähler um die System-Zähler erweitern (ADR-0005) |
| `simulationskern.md` | Z.103–112, Z.446, Z.456, Z.458 | Entscheidungs-Oberfläche als Kommando-Sender und Status-Leser über Ports; Zeitraffer über `EreignisstromPort`; Lücken der Tabelle (Ereignisse, KI, Prognose, Nachweis, Investitionen) |
| `simulationskern.md` | Z.422 gegen Z.398 | Wortlaut „setzt fort“ an Neustart ab Zwischenstand angleichen |
| `simulationskern.md` | Tuning-Tabelle | neue Klasse-B-Werte `nachweis_vorlauf_us`, `kontroll_anteil_min` |
| `nachweis.md` | Z.250, Z.252, AC-55 | an Nachweis-Vorlauf und Verdrängung des ältesten Zwischenstands anpassen |
| Liniennetz, Schiffe, Fracht, Wirtschaft, Ereignisse, KI-Reederei, Investitionen | Tag-Felder und -Weitergabe | Tag-Listen streichen |
| `ki-reederei.md` | Z.284, AC-45, Z.560 | Befund-Schwelle = `c_max_us`; über `c_max_us` entscheidet `technical-director` (möglich: Teilen des Zugs, ADR-0005) |
| `ki-reederei.md` | OQ 1 | `ki_zug` ID 30, Phase 60; das Konto ist erstes Stammobjekt eines Besitzers (ADR-0005) |
| `spielstand.md` | Regel 11 | Ladereihenfolge nach ADR-0002 Abschnitt 9 klarstellen (Journal anhängen getrennt von Wirken) |
| `spielstand.md` | Journal | Obergrenze `journal_eintraege_max` nur, wenn der Nutzer seine Entscheidung vom 2026-11-13 („keine harte Grenze im MVP“) ändert; sonst nur zählen und protokollieren |
| `engpass-und-grundsaetze.md` | Z.121, Z.280 | Z.121 an Weltdaten angleichen (Spiel startet nicht, alte Regeldaten werden nicht mitgeliefert); Z.280 nach ADR-0002 Schritt 9 präzisieren |
| `brennpunkte-und-massnahmen.md` | Tuning-Tabelle, Z.320 | Stellschrauben auf Klasse B (W8); Z.320 an Weltdaten angleichen |
| `prognose.md` | Tuning-Tabelle | Klassen nennen: `horizont_s`, `eingriffe_nachweis_max`, `abschluesse_max` sind Klasse B; „Datenfehler“ bei B heißt „Datei abgelehnt, Vorgaben gelten“ |
| `ereignisse.md` | Regel 6 | auf die Querprüfung A gegen B verweisen (ADR-0004) |
| `weltdaten.md` | Open Questions, Regel 14 | Format und Abdruck als entschieden vermerken; Abdruck je Abschnitt (ADR-0004) |
| `karte-und-netzdarstellung.md` | Regel 11, AC-34, Tuning | Platzwahl in Schritten von `platzwahl_bild_us` über mehrere Bilder (ADR-0007) |
| `test-messung.md` | L61 | Log über Log-Lesesicht |
| `entscheidungs-oberflaeche.md` / `reederei-identitaet.md` | Tastatur | Namensfeld im Gründungsblatt erlauben (spätere Web-Plattform-ADR) |
| `systems-index.md` | Z.39 | Vermerk: Abhängigkeit über `SpeicherPort` |
| veraltete Vermerke | Engpass Z.28/318/320–322, Spielstand Z.302/479, Weltdaten Z.255/345, Zeitraffer L273, Identität L167 | nachziehen |

## Open Questions

| Frage | Klärt | Bis |
|---|---|---|
| Uhrweg des Spielstands (I1, Review 2026-12-10) | Entschieden 2026-12-10: Weg (a), der Host injiziert dieselbe `HostUhr` in Kern und Spielstand (ADR-0001 Port-Tabelle, ADR-0002 §1, ADR-0003 §3) | erledigt |
| Meldung „Einträge fehlen“ über das Neuladen (I2, Review 2026-12-10) | Entschieden 2026-12-11: Marke `ersetzen_offen` im Store `journal`, gelöscht mit der Journal-Transaktion (ADR-0002 §18) | erledigt |
| D5-Rechenzeit, Dauerlast, Prognose-Laufzeit | Messung, `production/estimates/pruefpunkt-a-messliste.md` | Prüfpunkt A |
| WebKit-Rollback abgebrochener Transaktionen | Klausel in ADR-0002, Gate = Spielstand Story 003 (`production/epics/spielstand/story-003-rollback-fall-b-auswertung.md`); Risikoannahme durch den Nutzer 2026-12-10 | Spielstand Story 003 |
| Ereignisbudget je System (Aufteilung der ~38 µs je Ereignis; `ereignisse_pro_tag` nur Platzhalter 26 000) | Die Story, die `flotte_max` festlegt, misst es mit dem Werkzeug aus ADR-0008 | wird in der jeweiligen Story über ihre Abnahmekriterien gemessen (Nutzerentscheidung vom 2026-11-24: nicht in der Messliste) |
| Dauer des Platz-Kodierens und `platz_bytes`; eventuell in Scheiben (ADR-0002, Spielstand AC-42) | Story des Spielstands | wird in der jeweiligen Story über ihre Abnahmekriterien gemessen (Nutzerentscheidung vom 2026-11-24: nicht in der Messliste) |
| Platzwahl der Karte (bis 16 ms) gegen Rechenscheibe (8,6 ms) im selben Bild | ADR-0007 legt Verteilung fest, Messung bestätigt | Bau der Karte |
| Regeldaten-Deploy verwirft offene Kontrollverläufe (Nachweis W15) | erledigt: ADR-0006 legt das Verhalten fest (Architektur-Review 2026-12-10, V6) | erledigt |
| Startbudget der Regeldaten-Prüfung (ADR-0004: vorläufig ≤ 100 ms), Budget nachgeholter Stichtage | Story des Regeldaten-Laders bzw. der Wirtschaft | wird in der jeweiligen Story über ihre Abnahmekriterien gemessen (Nutzerentscheidung vom 2026-11-24: nicht in der Messliste) |
| Phase des KI-Zugs | Entschieden mit ADR-0005 Accepted (2026-12-11): `ki_zug` Phase 60, ID 30; die KI-Kommandos wirken in Phase 255 (ADR-0005 §5) | erledigt |
| Inhalt des Ereignisstroms: ob Spielerkommandos und weitere KI-Kommandos (etwa `kredit_aufnehmen`) im Strom stehen und wofür der Zeitraffer die KI-Kommandos liest (ADR-0007 §3) | Entschieden 2026-12-11: alle Ereignisse des Hauptverlaufs, von den Kommandos nur die KI-Kommandos `linie_kaufen` und `region_erschliessen` (Wert 1 = 65 536 + Kommandonummer); Belegung der 6 Werte in ADR-0007 §3 | erledigt |
| Schnittstelle, über die Einstieg, Zeitraffer und Test-Messung ihre Abschnitte `einstieg`, `logbuch` und `messung` an den Spielstand geben (ADR-0005 §7, ADR-0002) | Entschieden 2026-12-11: Schnittstelle `EigenabschnittQuelle`, vom Host beim Spielstand angemeldet (ADR-0002 §15) | erledigt |
| Leseweg für `schliessen_halten_ms` und `schliessen_max_ms` (Klasse B des Nachweises) zum Einstieg (TR-einstieg-009) | Story des Einstiegs, mit ADR-0004 | Entschieden: ADR-0013 (Accepted 2026-12-19) |
| Quelle von `hausfarbe_hex` für `identitaet_lesen()`: ADR-0004 gibt den Leser `Darstellung` nicht an den Kern (TR-identitaet-002, -003) | Entschieden 2026-12-11: schmaler `HausfarbenLeser` an den Kern, nur für `identitaet` (ADR-0004 §4 „Ausnahme Hausfarben“); keine GDD-Änderung | erledigt |
| Steuerweg der Prognose aus der Oberfläche: Port für Öffnen, Schließen, Wahl und „Katalog neu lesen“ (TR-oberflaeche-005, ADR-0006 §2) | Entschieden 2026-12-11: `PrognosePort` im Kern mit `lauf_anfordern` und `lauf_verwerfen`, abgearbeitet zu Beginn des nächsten Bildes (ADR-0006 §2); Sonderfall „doppelter Neustart nach dem Bestätigen“ am 2026-12-11 vom Nutzer entschieden (EO Regel 15) | erledigt |
| Messpunkt der 100-ms-Sonde im Web: Zeitpunkt des Touch-Ereignisses und Erkennen des ersten Bilds mit Antwort (ADR-0007 §5, ADR-0008 §7) | Story der Test-Messung; Messung am iPhone | Prüfpunkt A |
| Erzwungenes Zeichnen im Test für Schiffe AC-62 (simuliertes Ziehen oder Test-Seam; ADR-0007 §5) | Entschieden 2026-12-11: Seam `KarteSeams.zeichnen_erzwingen(an)`, wirksam nur im Messbau (ADR-0007 §5) | erledigt |
| Beanspruchen der Generation scheitert bei geöffneter Datenbank aus anderem Grund: Ladeergebnis und Bildschirm (ADR-0002 §9) | Entschieden 2026-12-11: ein zweiter Versuch nach Neuöffnen, danach L10 „nicht verfügbar“ ohne Schreiben bis zum Neuladen (ADR-0002 §17, §9 Schritt 2); Auslöser von L10 in Einstieg und Spielstand nachgezogen (Entscheidung des Nutzers 2026-12-11) | erledigt |
| Speicher und Ladezeit (keine GDD gibt sie vor) | `project.yaml` (512 MB, 3000/1000 ms) gilt; Messung | Prüfpunkt C |
