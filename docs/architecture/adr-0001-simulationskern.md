# ADR-0001: Simulationskern: Ausführung, Kommandos, Fork und Rechenrangfolge

## Status

Accepted (2026-12-11)

> **Freigabe:** Der Nutzer hat am 2026-12-11 alle acht ADRs der ersten Runde gemeinsam freigegeben (gemeinsam wegen der gegenseitigen Typabhängigkeiten, Architektur-Review 2026-12-11, Befund I7). Vorher wurden die blockierenden Befunde I1 bis I5 und R1 behoben (Commits 24e22d57 und 10790f2c).
>
> **Revisionsklausel „Messung an Prüfpunkt A“ (Entscheidung des Nutzers 2026-12-10):** Die Messungen der D5-Rechenzeit, der Dauerlast und der Prognose-Laufzeit (S2-b) an Prüfpunkt A (`production/estimates/pruefpunkt-a-messliste.md`) können diese ADR erneut öffnen. Verfehlt eine Messung ihr Budget, wird die ADR überarbeitet und erneut freigegeben oder durch eine neue ADR ersetzt.
>
> **Wer den Status ändern darf:** der Nutzer, oder `technical-director` auf ausdrückliche Bestätigung des Nutzers. Kein anderer Agent und kein Skill allein.

## Date

2026-11-23

## Last Updated

2026-12-21 — Folge-Änderung aus ADR-0007 §3a: Der Hauptverlauf führt den Ring `LogbuchZusammenfassungen`, ein `KernFork` nicht (Entscheidung 4, Nachtrag). Status bleibt Accepted; Nachtrag vom Nutzer freigegeben am 2026-12-21 („A“, Saldo über den Hook).

2026-12-20 — Nachtrag ADR-0015 (Schnittstellen des Nachweises): `NachweisPort` mit geänderter Signatur `kommando_angenommen(…, sichten)` und den neuen Methoden `kontrolle_gestartet` und `besuch_begonnen` (Key Interfaces); Abschnitt `fenster` Version 3 mit Eintrag `kontrolle`, persistierte Zwischenstände und bestätigt gezählte Versuche (Entscheidung 3, „Fensterzustand im Platz“); Klarstellung zur Drosselung (Entscheidung 3); `KernFork.aus_stand` (Entscheidung 4). Der Satz aus dem Nachtrag 2026-12-16 zu Aufträgen ohne Zwischenstand nach dem Laden gilt nur noch für verdrängte Zwischenstände und Plätze der Version 2. Status bleibt Accepted; Nachtrag vom Nutzer freigegeben am 2026-12-20 („Ja, 4a und 3c“).

2026-12-16 — Nachtrag Fensterzustand im Platz (Entscheidung 3, neuer Absatz nach „Fensterdaten und Neuladen“, präzisiert „Bestätigte Zielzeit“; Befund B11 und B11-F, TD-Einordnung `production/sprints/sprint-021-td-fensterzustand.md`; Variante A der Nutzerfrage, dort §4 als Variante B2 geführt): Der Kern sichert `t_z`, `fenster_max_s`, den letzten Eingriff und `t_ende` des offenen Fensters im eigenen Abschnitt `fenster` (Version 2, ADR-0002 §8), getrennt von den Fensterdaten des Nachweises, und baut das Fenster beim Laden daraus auf. Unabhängig davon wertet die Wiedergabe in Schritt 11 (ADR-0002 §9) die Journal-Marke `zwischenstand_hier` aus; `zielzeit_bestaetigt`, das Feststellen des Öffnens und `Fenster.oeffnen` folgen erst nach der Wiedergabe. Umsetzung: simulationskern/story-067. Status bleibt Accepted; vom Nutzer freigegeben am 2026-12-16.

2026-12-14 — Nachtrag Verworfene Journal-Kommandos (Entscheidung 2; Abweichung des Codes, Commit 8f96f2d4, simulationskern/story-054 Teil C, AC-B14 und AC-B16): Ein Journal-Kommando (Quelle 1), das zur Laufzeit abgelehnt wird, bleibt mit seinem Log-Index im Log, trägt `Kommando.verworfen` und wirkt auch im Replay nicht; das Log führt `Kommando.quelle`, wenn sie nicht 0 ist. Abweichung von simulationskern/story-041, Entscheidung (4) („ungültig heißt kein Log-Eintrag“), bestätigt gegen den Platzhalter (story-055 AC-B9); Abschnitt `log` Version 2; Besitz-Zähler bleiben beim Verwerfen vorgeschoben. Status bleibt Accepted; vom Nutzer freigegeben am 2026-12-14.

2026-12-14 — Nachtrag Journal-Kommandos unter geänderten Regeldaten (Entscheidung 1, Absatz „Terminkalender-Lauf“; Abweichung des Codes, simulationskern/story-050 Teil D, Review Sprint 14): Beim Einspielen des Journals nach einem Wechsel der `regeldaten_version` laufen Kommandos mit Quelle 1 (`EreignisLauf.QUELLE_JOURNAL`) als Letztes ihrer Sekunde (Simulationskern AC-69); sonst bleibt Quelle 0. Offen: Persistenz der Quelle für Replays aus dem Log (simulationskern/story-054 AC-B16). Status bleibt Accepted; freigegeben vom Nutzer am 2026-12-14.

2026-12-14 — Nachtrag Platzhalter-Kommandos (Entscheidung 2, Review spielstand/story-046): Platzhalter unter `log_beginn` tragen einen eigenen Marker, werden nie gespeichert, und jeder Leser des Kern-Logs überspringt sie. Umsetzung spielstand/story-047 AC-B8. Status bleibt Accepted; Nachtrag freigegeben vom Nutzer am 2026-12-14.

2026-12-14 — Nachtrag Eingriff ohne Kontingentplatz (Entscheidung 6, Review simulationskern/story-035): Ein Eingriff ohne Platz erhält keinen Kontrollverlauf und keinen Aufruf `kontrolle_nicht_ermittelt`; „nicht ermittelt“ ergibt sich beim Nachweis, weil nie ein Halt gemeldet wird. Abweichung vom Wortlaut von Simulationskern AC-39 und AC-81. Status bleibt Accepted; Nachtrag freigegeben vom Nutzer am 2026-12-14.

2026-12-13 — Nachtrag Klasse-B-Werte (Review simulationskern/story-019): Klasse-B-Werte, die der Kern liest (zunächst `live_rueckstand_max_s`), erreichen ihn bis zur Zusammenführung des Kerns über den vorläufigen Setter `Kern.rueckstand_max_setzen(sekunden: int)`; der Host bzw. das Testgerüst liest den Wert aus der Klasse-B-Datei (ADR-0004 Stufe 5) und ruft den Setter vor dem ersten `zeit_pruefen()`. Der `KommandoDienst` erhält denselben Wert beim Erzeugen; beide Kopien müssen übereinstimmen, bis die Zusammenführung sie vereint. Der Wert wirkt nur auf Annahme und Zustand (Klasse B), nie auf Prüfsumme oder Zustand. Keine Änderung einer Entscheidung. Status bleibt Accepted; Nachtrag vom Nutzer freigegeben am 2026-12-13.

2026-12-13 — Nachtrag V7 (Entscheidung der Schnittstelle der sichtbaren Fristen, vor `host/story-014`): Der Host meldet den Stand seines Zählers sichtbarer Zeit je Iteration mit `Kern.sichtbare_zeit_setzen(ms: int)`; der Kern vergleicht selbst mit `journal_frist_ms`. Kein neuer Port, `UhrPort` bleibt unverändert. Betroffen: Entscheidung 1, Zeile `UhrPort` der Port-Tabelle. Umsetzung: host/story-014 und simulationskern/story-028. Status bleibt Accepted; Nachtrag vom Nutzer freigegeben am 2026-12-13.

2026-12-13 — Nachtrag V4 (Sprint 4): Zeit-API (Klasse `Spielzeit` fest, Zeitmethoden des `Kern` als vorläufiges Gerüst), die vier Felder von `PlatzKopf` (`spielzeit_s`, `schema_version`, `regeldaten_version`, `journal_basis`), Schnittstelle des Terminkalender-Laufs `EreignisLauf` mit der Höchstzahl je Sekunde als Konstruktorwert aus Klasse A, Zeiger auf `Kennungen` und `Besitz` (ADR-0005 §6), jeweils nach dem Stand von Code und Tests (simulationskern/story-005, -013, -015, -017). Betroffen: Entscheidung 1 (neue Absätze „Zeit“, „Kopf eines Platzes“, „Terminkalender-Lauf“), Key Interfaces. Benannte Abweichungen: Der Sekundenzähler liegt noch im Lauf statt im Zustand; die Höchstzahl kommt heute nur im Test aus einer Datendatei, mit roher JSON-Zahl. Die Zeile `UhrPort` (Fristen, V7) bleibt unberührt. Status bleibt Accepted; Nachtrag vom Nutzer freigegeben am 2026-12-13.

2026-12-13 — Nachtrag V4a (Berichtigung, spielstand/story-021): `PlatzKopf.journal_basis` ist die niedrigste Generation, deren Journal-Einträge der schreibende Tab übernommen und noch nicht in den Zustand eingearbeitet hat (Simulationskern Regel 26; ADR-0002 §1, §16: bei der Gründung gleich der neuen Generation), kein Log-Index. Die Wörter „Log-Index, ab dem das Journal nach diesem Platz gilt“ im Absatz „Kopf eines Platzes“ und im Code-Kommentar von `PlatzKopf` (`src/kern/ports/platz_kopf.gd`) sind überholt; der Kommentar ist noch anzupassen. Das Feld gehört mit seinem Format ADR-0002 (Platzkopf, §1), darum gilt dort der Wortlaut. Status bleibt Accepted; Nachtrag vom Nutzer freigegeben am 2026-12-13.

2026-12-12 — Satz an der Zeile `UhrPort` der Port-Tabelle (Entscheidung 1): Der Port bleibt für die sichtbaren Fristen unverändert; der Weg folgt in einem späteren Nachtrag vor `host/story-014` (ADR-0005 §14; Gate-Check Production 2026-12-12, „Accepted Risks“). Status bleibt Accepted.

2026-12-12 — Kommentar an `sichtbarkeit_setzen` (Key Interfaces): Beim Verstecken schreibt der Kern Platz und `zuletzt_aktiv`; Klarstellung zu ADR-0003 §6. Status bleibt Accepted.

2026-12-11, zweiter Nachtrag — Befunde R1, R2 und R7 aus dem Re-Review in `docs/architecture/architecture-review-2026-12-11.md` (Abschnitt „Nachtrag: Re-Review der Korrekturen“): Der Port `FensterGrenzePort` ist durch `NachweisPort` ersetzt, den einzigen Weg des Kerns zum Nachweis, mit Grenze, Sichern, bestätigter Zielzeit, Zwischenstand, Annahme, Halt des Kontrollverlaufs, endgültig „nicht ermittelt“, Zurücksetzen und Lesen der Fensterdaten (Entscheidung 1 Port-Tabelle, Entscheidung 2 Zeile Nachweis, Entscheidung 3 mit fester Aufrufreihenfolge beim ersten Eingriff, Entscheidung 7, Key Interfaces mit Port-Klasse und `KontrollAuftrag`); `Kern.fenster_grenze_anmelden` heißt jetzt `nachweis_anmelden`. `KernEinstellungen` ist als Klasse festgelegt und Parameter von `Kern._init` (Entscheidung 1, Key Interfaces). Wortlaut: Satz zum Register in Entscheidung 4, Typ `Snapshot` mit Verweis auf ADR-0007. Status bleibt Proposed.

2026-12-11, Nachtrag — Blockierende Befunde I2 und I3 aus `docs/architecture/architecture-review-2026-12-11.md`: Aufrufweg des Hakens `fensterende_erreicht` über den neuen Port `FensterGrenzePort` mit gespeicherter Grenze und festen Abfragestellen (Entscheidung 3, Port-Tabelle, Key Interfaces `fenster_grenze_anmelden`); Kern und `KernFork` lesen mitten in der Rechnung über je ein eigenes `LesesichtRegister` statt über einen Snapshot (Entscheidung 4, Key Interfaces). Status bleibt Proposed.

2026-12-11 — Folgeänderungen aus ADR-0002 §15/§16, ADR-0004 §4, ADR-0006 §2/§3 und ADR-0007 §3: Port `PrognosePort` (Entscheidung 1, Key Interfaces); `KommandoPort` als einziger Weg, der den Simulationszustand ändert; Haken `fensterende_erreicht` in der Ereignisschleife des Hauptverlaufs (Entscheidung 3); `KernFork` mit `halt_setzen`, `am_halt` und denselben Lesesichten, `HausfarbenLeser` als geteilte Referenz (Entscheidung 4); neue Entscheidung 7 „Gründung einer neuen Welt“ mit Ausnahme für den Startzustand in Entscheidung 2 und den Guidelines. Status bleibt Proposed. Davor 2026-12-10 — Uhrweg I1 aus dem Architektur-Review 2026-12-10 (Weg a): `UhrPort` hat auch den Spielstand als Abnehmer; Befund E1 berichtigt (Packed-Array-Setter 4.7 statt 4.5+). Davor 2026-12-06 — Ergänzungen aus dem Architektur-Review (`docs/architecture/architecture-review-2026-12-06.md`): Überlauf je Sekunde nach t + 1 (Entscheidung 1), `zeitraffer_us` beim Abonnieren (W-E), Zeile S2-b an Entscheidung 3 angeglichen (K2), Wortlaut zum entschiedenen Hinweis vor dem Bestätigen (Entscheidung 3, Zwischenstände). Status bleibt Proposed.

## Last Verified

2026-12-24 — Nachtrag „Vorlauf der Gründung“ (Entscheidung 7, Punkte 2 und 4; neuer Einstieg): Die Welt entsteht um `vorlauf_s` vor der Bestätigung, der Kern rechnet den Vorlauf vor Live nach. Status bleibt Accepted; Nachtrag vom Nutzer freigegeben am 2026-12-24 („Ja“). Davor: 2026-12-13 — Nachtrag Uhr-Plausibilität (Review simulationskern/story-020): Der Klasse-B-Wert `uhr_plausibel_s` erreicht den Kern nach demselben Muster wie `live_rueckstand_max_s` über den vorläufigen Setter `Kern.uhr_plausibel_setzen(sekunden: int)`; Host bzw. Testgerüst (`SzFabrik.sz_bauen`) rufen ihn vor `starten()`. Der Wert wirkt nur im Kern, der `KommandoDienst` erhält ihn nicht. Ein Uhrsprung genau auf der Schwelle gilt als plausibel. Status bleibt Accepted; Nachtrag vom Nutzer freigegeben am 2026-12-13.

2026-12-11 (gegen ADR-0002 §15 bis §16, ADR-0004 §4, ADR-0006 §2 und §3, ADR-0007 §3; GDDs Simulationskern Regel 26 und Zustandstabelle, Spielstand Regel 1 und Edge Cases „neue Welt“, Reederei-Identität Regeln 2 und 8, States, Einstieg Regeln 2 und 4); davor 2026-11-23

## Decision Makers

Nutzer (Entscheidungen zu S1-c, Tag-Listen, Zustandskopie und KI-Schwelle am 2026-11-23); Architektur-Entwurf in der Session `/create-architecture`. TD-ARCHITECTURE und LP-FEASIBILITY im Lean-Modus übersprungen.

## Summary

Der Simulationskern muss headless, deterministisch und im Single-Thread-Web gleichzeitig nachholen, live rechnen, Prognosen forken und Kontrollverläufe für den Nachweis rechnen. Entschieden wird: Der Kern ist reines GDScript ohne Knoten hinter Ports, die der Host injiziert, und hat einen einzigen Kommando-Port. Eine feste Rechenrangfolge teilt jedes Bildbudget auf Live, Nachweis-Vorlauf, Prognose und Kontrollverläufe auf. Die Zustandskopie ist eine tiefe Kopie aller Abschnitte, und die Kausal-Tag-Listen entfallen im MVP.

## Abdeckung der Pflichtpunkte

Diese Tabelle ist die Prüfliste für „fertig“. Quelle der Punkte: `production/gate-checks/gate-check-technical-setup-2026-11-23.md` (angenommene Risiken) und der Auftrag zu `/create-architecture`.

| Punkt | Inhalt | Abschnitt | Status |
|---|---|---|---|
| S1-c | Kontrollverläufe nur neben Live gegen Nachweis Z.250/AC-55 | Entscheidung 3, „Nachweis-Vorlauf“ | entschieden (Nutzer, Option A) |
| S2-a | `zwischenstand_max` 2 gegen Nachweis Z.252 | Entscheidung 3, „Zwischenstände“ | entschieden; GDD-Folge |
| S2-b | Rangfolge Live → Nachweis-Vorlauf → Prognose → Kontrollverlauf, Mindestanteil `kontroll_anteil_min` für Kontrollverläufe, „wird gerechnet“ beim Planen | Entscheidung 3, „Rangfolge“ | entschieden; Laufzeit wartet auf Messung A |
| A9 | vollständige Kommando-Sender und Lesewege | Entscheidung 2 | entschieden |
| A15 | Richtung Spielstand ↔ Kern | Entscheidung 1, „Ports“ | entschieden |
| Tag-Listen | bauen oder streichen | Entscheidung 5 | entschieden (Nutzer: streichen) |
| Invariante | `eingriffe_nachweis_max` + `investitionen_nachweis_max` ≤ 5 | Entscheidung 6 | entschieden; Prüfung in ADR-0004 |
| Akku/Drosselung | Kontrollverläufe zurückstellen, schlimmster Fall 72 s je 48 h | Entscheidung 3, „Drosselung“ | entschieden; Erkennung in ADR-0003 |
| Zustandskopie | Fork als Konzept-Bedingung | Entscheidung 4 | entschieden (Nutzer: Bedingung 11); GDD-Folge |
| D5-Rechenzeit | sechs Kontrollverläufe ≈ 2 525 ms je 48 h (hochgerechnet) | Performance Implications | wartet auf Messung A |
| KI-Zug gegen `c_max_us` | Schwelle 3800 µs gegen 2000 µs | Entscheidung 3, „Ereignisgrenze“ | entschieden (Nutzer); Details ADR-0005 |

## Engine Compatibility

| Field | Value |
|-------|-------|
| **Engine** | Godot 4.7.2 (Web-Export, Single-Thread) |
| **Domain** | Core |
| **Layer** | Foundation |
| **Knowledge Risk** | HIGH (GDScript 4.5–4.7 nach dem Wissensstand des Modells) |
| **References Consulted** | `docs/engine-reference/godot/VERSION.md`, `breaking-changes.md`, `current-best-practices.md`, `modules/web-export.md`; Spikes `prototypes/simulationskern-spike-2026-11-09/`, `-spike2-`, `-spike3-` |
| **Post-Cutoff APIs Used** | `@abstract` (4.5) für Port-Klassen; typisierte Rückgaben bei Überschreibungen mit explizitem `return` (4.7) |
| **Verification Required** | Bitgleichheit Chrome/Safari im Golden-Run (Spike 1 bestanden, mit vollen Fachsystemen erneut); Packed-Array-Elementschreiben ohne Setter (4.7) darf keine Zustandsänderung verlieren; Messungen an Prüfpunkt A |

## ADR Dependencies

| Field | Value |
|-------|-------|
| **Depends On** | None (Grund-ADR) |
| **Enables** | ADR-0002 (Spielstand), ADR-0003 (Host), ADR-0005 (Modulvertrag), ADR-0006 (Prognose/Nachweis), ADR-0007 (Darstellung), ADR-0008 (Tests) |
| **Blocks** | Epics Simulationskern und alle Fachsystem-Epics |
| **Ordering Note** | ADR-0004 (Regeldaten) ist parallel; der Kern liest Regeldaten nur über deren unveränderliche Leser. |

## Context

### Problem Statement

Der Kern ist das Fundament aller 20 MVP-Systeme. Sieben Punkte aus dem Gate-Check Technical Setup sind als Risiken angenommen und müssen vor Accepted entschieden sein. Der wichtigste: Nach Kern Regel 25 (Z.97) laufen Kontrollverläufe nur neben Live. Ein Fenster, das in der Abwesenheit oder durch das Öffnen endet, zeigt sein Ergebnis dann erst mitten im Besuch. Das widerspricht Nachweis Z.250 und AC-55.

### Current State

Es gibt keinen Produktionscode. Drei Spikes belegen:
- bitgleiche Rechnung (Spike 1);
- 8,0 µs je künstlichem Ereignis, 414 ms für 48 h Nachholen, 7 ms erste Prognose-Anzeige, Zustandskopie 442 KB in 0,56 ms, voller Kontrollverlauf 1 683 ms (Spike 2);
- IndexedDB-Bestätigung im Mittel nach 2,44 ms und 0 von 68 Schreibvorgängen bei `pagehide` (Spike 3).

### Constraints

- Web-Export nur Single-Thread: Alle Arbeit läuft in Zeitscheiben im Hauptthread.
- Determinismus: nur Ganzzahlen und Festkomma, PRNG je Ziehung, keine ungeordneten Container (Konzept-Bedingung 5).
- Safari-Timer löst 1 ms auf; Budgets unter 1 ms sind einzeln nicht messbar.
- Stopp-Datum 31. Oktober 2027; Design-Stunden begrenzt.

### Requirements

- Nachholen bis 48 h innerhalb `nachhol_budget_us` 2 000 000 µs Wanduhr; erste Prognose-Anzeige unter `prognose_erstanzeige_us` 100 000 µs.
- Kein Bild über `scheiben_budget_us` + `c_max_us`.
- Ergebnis je Eingriff als Differenz zu einem Kontrollverlauf (Kern Regeln 17–19).
- Kontrollverläufe für Fenster, die in der Abwesenheit enden, möglichst beim Öffnen fertig (Nachweis Z.250, AC-55).

## Decision

### Entscheidung 1: Aufbau und Ports

Der Kern liegt unter `src/kern/` und besteht aus `RefCounted`-Klassen ohne Knoten, ohne `Time`, `OS` und `JavaScriptBridge`. Der Host treibt ihn aus `_process` (ADR-0003).

Der Kern definiert diese Ports als `@abstract`-Klassen:

| Port | Richtung | Implementiert von |
|---|---|---|
| `KommandoPort` | hinein, einziger Weg, der den Simulationszustand ändert (Ausnahme: Startzustand einer neuen Welt, Entscheidung 7) | Kern selbst; genutzt von Entscheidungs-Oberfläche, intern von KI, in Forks von Prognose und Nachweis |
| `PrognosePort` | hinein, Steuerung ohne Zustandsänderung; Anforderungen wirken zu Beginn des nächsten `bild()` | Kern selbst; nur von der Entscheidungs-Oberfläche genutzt (ADR-0006 §2) |
| `LesesichtPort` | hinaus, unveränderliche Snapshots, Kern-Status, Log-Lesesicht | Kern selbst |
| `EreignisstromPort` | hinaus, mit Gegendruck `t_lauf`; beim Abonnieren übergibt der Abnehmer `zeitraffer_us`, daraus bemisst der Kern `ereignis_puffer` (Kern Z.369, Z.458; Signatur in ADR-0007 Abschnitt 3) | Kern selbst; genutzt vom Zeitraffer |
| `NachweisPort` | hinaus (Kern ruft, nur der Hauptverlauf und der Planer, nie ein Fork): einziger Weg des Kerns zum Nachweis, mit nächster Fenstergrenze, Sichern des Hauptwerts, bestätigter Zielzeit, Zwischenstand, Annahme eines Spielerkommandos, Halt eines Kontrollverlaufs, endgültig „nicht ermittelt“, Zurücksetzen und Lesen der Fensterdaten (Entscheidung 3; 2026-12-11, Re-Review R1, ersetzt `FensterGrenzePort` aus I2) | Nachweis (ADR-0006 §3); vom Host bzw. Testgerüst vor dem Laden mit `nachweis_anmelden` angemeldet; ohne Anmeldung keine Grenze und keine Kontrollaufträge |
| `SpeicherPort` | hinaus (Kern ruft) | Spielstand (ADR-0002); Fake-Speicher headless |
| `UhrPort` | hinein (Kern ruft; ebenso der Spielstand, ADR-0002 §1) | Host: dieselbe `HostUhr` für Kern und Spielstand (Entscheidung des Nutzers 2026-12-10, I1); Fake-Uhr in Tests. Der Port bleibt für die sichtbaren Fristen (`journal_frist_ms`, `platz_frist_ms`, `nachhol_sicherung_s`, ADR-0003 §6) unverändert; wie Kern und Spielstand deren Ablauf erfahren, regelt ein späterer Nachtrag vor `host/story-014` (ADR-0005 §14, 2026-12-12). (Nachtrag 2026-12-13, V7) Weg der Fristen: Der Host meldet einmal je Iteration, vor der Scheibe des Kerns, den Stand seines Zählers sichtbarer Zeit mit `Kern.sichtbare_zeit_setzen(ms: int)`. Kein neuer Port, `UhrPort` und `ScheibenPort` bleiben unverändert. Der Spielstand erhält denselben Stand mit `Spielstand.sichtbare_zeit_setzen(ms: int)` unmittelbar davor (ADR-0003 §6). Zuständigkeit: Der Kern prüft `journal_frist_ms` (Absenden eines Journal-Eintrags bzw. des kleinen Eintrags mit der Zielzeit) und `nachhol_sicherung_s` (Beginn des Nachholens); der Spielstand prüft `platz_frist_ms` (Start einer Platztransaktion) und `nachhol_sicherung_s` für seine Sicherungspunkte. Der Kern merkt sich den Zählerstand am Beginn und vergleicht selbst mit dem Wert aus Klasse B; er liest dabei keine Uhr, gemessen wird nur im Host (ADR-0003 §6). In Tests ruft das Testgerüst `sichtbare_zeit_setzen` direkt (Fake-Fristgeber). Umsetzung: `host/story-014` (Zähler und Meldung), `simulationskern/story-028` (Journal-Frist, „Sichern hängt“), `simulationskern/story-030` (`nachhol_sicherung_s`) |
| `ScheibenPort` | hinein (Kern ruft): Budget dieses Bildes, Wanduhr, Drosselzustand | Host (ADR-0003); Fake in Tests |

**A15, Richtung Spielstand ↔ Kern:** Der Kern hängt nur von seiner eigenen Schnittstelle `SpeicherPort` ab. Der Spielstand implementiert sie und kennt das Schema der Abschnitte. Der Host verdrahtet beide beim Start. Die Index-Zeile 39 („Spielstand hängt vom Simulationskern ab“) bleibt richtig. Die Angabe „hart“ in der Kern-Tabelle meint den Port, nicht das Modul.

**Bauschalter `KernEinstellungen` (2026-12-11, Re-Review R2).** Der Kern erfährt nur über ein Objekt `KernEinstellungen` (Key Interfaces), ob ein Testbau oder ein Messbau läuft; `OS.has_feature` ist im Kern verboten (Kern AC-02). Der Host bzw. das Testgerüst erzeugt es und übergibt es in `Kern._init`. `testbau` setzt nur das Testgerüst (ADR-0008 §6), `messbau` der Host aus dem Feature-Tag `messbau` (ADR-0003 §1). Sind `testbau` und `messbau` zugleich gesetzt, ist das ein Programmfehler, und der Start scheitert. Fachsysteme erhalten dieselbe Instanz im Konstruktor vom Host bzw. Testgerüst und lesen sie nur (ADR-0005 Implementation Guidelines). Kein Code ändert die Werte nach dem Start.

Der Zustand besteht aus Abschnitten je System mit Schlüssel und Version (Kern Regel 26). Die Ereigniswarteschlange ordnet nach (Zeit, Phase, Quelle, Nummer). Kommandos haben Phase 255 und Quelle 0. Die Liste der Ereignisarten und Phasen legt ADR-0005 fest.

**Überlauf je Sekunde nach t + 1 (TR-schiffe-006, TR-ereignisse-004).** Je Spielsekunde laufen höchstens `ereignisse_je_sekunde_max` Ereignisse (7 000, vorläufig, Spike; Kern Z.417, Z.472). Kommandos zählen nicht mit, und der Sekundenzähler liegt im Zustand. Überzählige Ereignisse wandern mit unveränderter Phase, Quelle und Nummer in die nächste Sekunde t + 1, und der Fehlerzähler E steigt je Verschiebung um 1 (Kern Z.417, AC-06). Es wandern die Ereignisse, die in der Schlüsselreihenfolge zuletzt kommen: In Schiffe AC-60 laufen bei 3 501 Schiffen alle 3 501 Ereignisse der Phase 20 und 3 499 der Phase 30; die beiden `abfahrt`-Ereignisse der größten `quelle` wandern nach t + 1, und diese Schiffe haben `t_start` t + 1. Ein verschobenes Ereignis wirkt in der tatsächlichen Sekunde; ein verschobenes `ereignis_beginn` plant sein Ende ab dieser Sekunde, ein verschobenes `ereignis_planen` schiebt die ganze folgende Kette nach hinten (Ereignisse Z.208). Das Überschreiten ist ein Fehlerfall des Kerns, die CI schlägt an (Kern Z.472, Ereignisse Z.208). Nur in diesem Fall kann ein Kontrollverlauf andere Ereignisse sehen als der Hauptverlauf (Ereignisse Regel 10, Z.208, AC-25). Der Testbau kann die Höchstzahl einstellen (ADR-0008 Abschnitt 6). Der endgültige Wert wird vor dem ersten Golden-Run mit echten Systemen gemessen (Kern Z.472, Z.679).

**Terminkalender-Lauf (Nachtrag 2026-12-13, simulationskern/story-017).** Die Regel oben setzt `EreignisLauf` (`src/kern/ereignis_lauf.gd`) um. Der Lauf arbeitet die `EreignisWarteschlange` in Schlüsselreihenfolge bis einschließlich der Zielzeit ab und rückt danach die Spielzeit auf die Zielzeit vor; die Spielzeit steht nur auf einer Ereigniszeit oder der Zielzeit. Ein Kommando wird mit Phase 255, Quelle 0 und dem Log-Index als Nummer eingereiht und läuft als Letztes seiner Sekunde. (Nachtrag vom 2026-12-14, freigegeben vom Nutzer am 2026-12-14; simulationskern/story-050 Teil D, Review Sprint 14.) **Ausnahme Journal unter geänderten Regeldaten:** Spielt der Kern nach einem Wechsel der `regeldaten_version` das Journal ein, reiht er dessen Kommandos mit Quelle 1 (`EreignisLauf.QUELLE_JOURNAL`), Phase 255 und dem neuen Log-Index als Nummer ein. Sie laufen damit nach jedem Kommando derselben Sekunde mit Quelle 0, auch nach einem KI-Kommando mit höherem Log-Index (Simulationskern AC-69, „Letztes seiner Sekunde“); ohne die eigene Quelle wäre das nur durch Umnummerieren der Log-Indizes erreichbar. Bei unveränderten Regeldaten bleibt Quelle 0 für alle Kommandos. Der Schlüssel ist eine Funktion der Eingaben, steht mit der Quelle in der Warteschlange des Abschnitts `kern` und geht in die Prüfsumme ein; Speichern und Laden sind damit stabil. Das Log führt die Quelle nicht: Ein Replay nur aus dem Log (Golden-Run mit `log_voll`, Kontrollverlauf, Fork aus dem Hauptlog) reiht diese Kommandos mit Quelle 0 ein und kann bei einem KI-Kommando derselben Sekunde eine andere Prüfsumme ergeben. Bis die Quelle im Abschnitt `log` als eigenes Feld oder über eine Regeländerungs-Marke im Platz mitgeführt wird (simulationskern/story-054 AC-B16), gilt Reproduzierbarkeit aus dem Log nur ohne Regeländerung. Nach jedem Ereignis und jedem Kommando ruft der Lauf `abschluss_nach_aufruf()` aller Systeme in Systemordnung. Die Höchstzahl `ereignisse_je_sekunde_max` ist ein Klasse-A-Wert; der Lauf erhält sie im Konstruktor und hält keine eigene Konstante, ein Wert unter 1 gilt als 1. Über diesen Konstruktorwert stellt auch der Testbau die Höchstzahl ein. Quelle im Spiel wird der Abschnitt `kern` der Regeldaten (ADR-0004 Abschnitt 1); einen Leser dafür hat `Regeldaten` noch nicht.

Zwei Abweichungen vom Text oben sind benannt und bleiben bis zu ihren Stories bestehen:

- Der Sekundenzähler (`sekunde_zaehler()`, `ereignisse_in_sekunde()`) liegt im Lauf, noch nicht in einem Zustandsabschnitt und nicht in der Prüfsumme (story-017, Hinweis 3). Der Satz „der Sekundenzähler liegt im Zustand“ bleibt die Vorgabe; eine spätere Story legt den Abschnitt an.
- „Aus der Datendatei“ gilt heute nur im Test: `tests/unit/simulationskern/simulationskern_terminkalender_test.gd` liest den Wert aus `tests/fixtures/simulationskern/kern_regeln.json`, dort als rohe JSON-Zahl unter `klasse_a`, gelesen mit `int()`. Das widerspricht ADR-0004 Abschnitt 2 (Zahlen als Text, nur über `Ganzzahl.lesen`). Für den Spielpfad gilt ADR-0004; die Fixture wird auf das Textformat umgestellt, spätestens wenn der Leser des Abschnitts `kern` entsteht.

**Zeit (Nachtrag 2026-12-13, simulationskern/story-005 und -013).** Fest sind die Ports `UhrPort.jetzt_s()` (Wanduhr in ganzen Sekunden seit der Unix-Epoche) und `ScheibenPort` (Key Interfaces) sowie die Klasse `Spielzeit` (`src/kern/spielzeit.gd`). Sie liest keine Uhr selbst; der Uhrwert kommt als Parameter. Regeln: gültig ist 0 bis 2^33 − 1 (`Spielzeit.MAX_S`); die Spielzeit läuft nie rückwärts; Zielzeit = max(Spielzeit, Uhr); Abwesenheit = max(0, Uhr − Spielzeit). Bei ungültiger Uhr gelten Zielzeit = Spielzeit und Abwesenheit 0, der Kern meldet den Grund `&"ungueltige_geraeteuhr"` und rechnet nicht. Ein angenommenes Kommando trägt die Spielzeit, nie die Uhr. Die Zeitmethoden des `Kern` selbst (Key Interfaces, „Zeitgerüst“) sind vorläufig; die Stories 019, 020 und 023 ersetzen oder bündeln sie hinter Laden und Nachholen.

**Kopf eines Platzes (Nachtrag 2026-12-13, simulationskern/story-005).** Beim Schreiben eines Platzes und bei der Gründung übergibt der Kern dem `SpeicherPort` neben den Abschnitten ein Objekt `PlatzKopf` (`src/kern/ports/platz_kopf.gd`) mit genau den vier Werten, die allein der Kern kennt: `spielzeit_s`, `schema_version`, `regeldaten_version` (die Version des Bündels nach ADR-0004 Abschnitt 1, nicht ein Abdruck) und `journal_basis` (Log-Index, ab dem das Journal nach diesem Platz gilt). Generation, Sicherungsnummer, Länge und Prüfsumme setzt der Spielstand selbst; die Sicherungszeit übergibt der Kern nicht (ADR-0002 §1). Die Signaturen des `SpeicherPort` gehören ADR-0002. Spielstand-Stories (spielstand/story-012) und Kern-Stories 029 und 042 dürfen die Felder schärfen; eine Änderung braucht einen Nachtrag hier.

### Entscheidung 2: Kommandos, Sender und Lesewege (A9)

Alle Zustandsänderungen von außen laufen über `KommandoPort.kommando_pruefen` (wirkungsfrei) und `kommando_senden`. Die einzige Ausnahme ist der Startzustand einer neuen Welt (Entscheidung 7); er entsteht ohne Kommando-Log (Investitionen Regel 15). Die vollständige Liste:

| Wer | Sendet | Liest | Bemerkung |
|---|---|---|---|
| Entscheidungs-Oberfläche | alle Spielerkommandos; `kommando_pruefen` beim Öffnen und bei jedem neuen Snapshot; Steuerung der Prognose über `PrognosePort` (kein Kommando, ADR-0006 §2) | Lesesichten, Kern-Status (Live, Pausiert, „Sichern hängt“, „woanders geöffnet“) | einzige Spieler-Front; liest keinen Kernzustand direkt |
| KI-Reederei | KI-Kommandos über dieselbe API im Kern, Eingriffs-ID 0 | Lesesichten im Kern | Konzept-Bedingung 4 |
| Prognose | Kommandos nur in den eigenen Fork | Fork-Ergebnis | nie in Live |
| Nachweis | sendet nicht; legt Kontrollaufträge an und liefert sie dem Kern als Rückgabe von `NachweisPort.kommando_angenommen` (Entscheidung 3; 2026-12-11, Re-Review R1). Der Kern legt sie in `verwaltung` ab, führt Versuche und Status und baut daraus die Kontrollrechner. Der Kern spielt im Kontrollverlauf die geloggten Spielerkommandos ohne den gemessenen Eingriff selbst ab (Kern Regel 17, ADR-0005) | Kontrollverlauf-Ergebnis über `kontrolle_am_halt`, Log | nie in Live |
| Brennpunkte | sendet nicht | Meldung über angenommene Kommandos (Kern Z.106) | zählt Maßnahmen |
| Karte, Identität (Anzeige), Einstieg | senden nicht | Lesesichten | — |
| Zeitraffer | sendet nicht | `EreignisstromPort`, meldet `t_lauf` zurück | — |
| Test-Messung | sendet nie (Test-Messung AC-1/AC-2) | Log-Lesesicht, Zähler | Testgerüst sendet nur in Testbauten |

Liniennetz, Schiffe, Engpass, Wirtschaft und Investitionen **besitzen** ihre Kommandoarten: Sie prüfen und führen aus, senden aber nicht. Die Sätze „Karte und EO lesen den Kern nicht“ (Kern Z.446/Z.456/Z.458) werden als GDD-Folge-Änderung so umformuliert: Die EO sendet über `KommandoPort` und liest den Status über `LesesichtPort`; keine Anzeige liest Kern-Interna.

**Platzhalter-Kommandos unter `log_beginn` (Nachtrag vom 2026-12-14, freigegeben vom Nutzer am 2026-12-14; Review spielstand/story-046).** Nach dem Laden füllt der Kern das Kommando-Log unter `log_beginn` mit Platzhaltern auf (`Kern._auf_laden_bereit`), damit Log-Indizes und Listenpositionen übereinstimmen. Heute sind das `Kommando.new()` mit `besitzer` 0 und leerer `art`; sicher ist das nur, solange jeder Leser `besitzer` 0 überspringt. Entscheidung: Ein Platzhalter trägt einen eigenen Marker (zum Beispiel `Kommando.PLATZHALTER` oder ein Zugriff `KommandoLog.ab(beginn)`, der nur echte Einträge liefert). Ein Platzhalter wird nie gespeichert: Er gerät weder in `KommandoLog.als_wertbaum` noch in den Abschnitt `log`, ein Journal, das Zwischenstand-Replay oder einen Kontrollverlauf. Jeder Leser des Kern-Logs überspringt ihn am Marker, nicht am Besitzer. Umsetzung und Test: spielstand/story-047 AC-B8 (`src/kern/kern.gd`, `src/kern/kommando_log.gd`).

**Verworfene Journal-Kommandos und Quelle im Log (Nachtrag vom 2026-12-14, vom Nutzer freigegeben am 2026-12-14; Abweichung des Codes, Commit 8f96f2d4, simulationskern/story-054 Teil C, AC-B14 und AC-B16).** Ein Journal-Kommando, das nach einem Wechsel der `regeldaten_version` eingespielt wird, prüft der Kern nicht mehr beim Laden gegen das Fachsystem, sondern zum Zeitpunkt seines Laufs: `RegelWechsel.journal_anwenden` prüft beim Einspielen nur Besitzer und Art, und `EreignisLauf` ruft für jedes Kommando mit Quelle 1 (`EreignisLauf.QUELLE_JOURNAL`) unmittelbar vor der Wirkung die Vorprüfung, die der Kern mit `EreignisLauf.journal_pruefung_setzen` anhängt. Lehnt sie ab, gilt:

- Das Kommando bleibt mit seinem schon vergebenen Log-Index im Log und trägt `Kommando.verworfen = true`. Es wirkt nie, erhöht E nicht, und der Haken nach der Wirkung läuft nicht; der Nachweis erhält dafür also kein `kommando_angenommen` und legt keinen Kontrollauftrag an. Die Vorprüfung (`RegelWechsel`) trägt den Verwurf im Log nach und meldet ihn dem Nachweis, wenn das Kommando einen Eingriff trägt: `kontrolle_nicht_ermittelt(t_z, eingriff_id, &"regeldaten_geaendert")` mit dem Zeitstempel als `t_z`, wie in simulationskern/story-041 Entscheidung (4).
- Das Log schreibt den Schlüssel `verworfen` (Wert `true`) nur an einem verworfenen Kommando und den Schlüssel `quelle` nur, wenn `Kommando.quelle` nicht 0 ist (`KommandoLog.ab`). Logs ohne Journal-Kommando unter geänderten Regeldaten bleiben damit bytegleich. `JournalWiedergabe.kommando_lesen` liest beide Schlüssel als optional; ein anderer Typ gilt als nicht vorhanden. Die Kopie (`KommandoLog.kopiere_kommando`) übernimmt beide Felder.
- Bei einem Replay aus dem Log (Golden-Run mit `log_voll`, Kontrollverlauf, Zwischenstand-Replay) entscheidet die gespeicherte Marke: Ein Kommando mit `verworfen` läuft nicht und wird nicht erneut geprüft. Ein Kommando mit `quelle` 1 wird mit Quelle 1 eingereiht und hält damit dieselbe Reihenfolge in seiner Sekunde wie im Hauptverlauf.
- Ein verworfenes Kommando ist kein Platzhalter (Absatz oben): Es wird gespeichert, im Abschnitt `log` und im Platz geführt, und jeder Leser des Logs sieht es. Wer Kommandos zählt oder anzeigt (Brennpunkte, Test-Messung, Logbuch), überspringt es an der Marke `verworfen`.

**Abweichung.** simulationskern/story-041, Entscheidung (4), sagt: „ungültig heißt kein Log-Eintrag, kein E“. Der Code behält den Eintrag mit Marke. Grund: Die Warteschlange trägt den Log-Index als Nummer im Schlüssel (`EreignisLauf.kommando_einreihen`), und das Kommando ist beim Einspielen schon mit diesem Index eingereiht. Ein Entfernen zur Laufzeit verschöbe die Indizes aller folgenden Einträge, damit die Schlüssel der Warteschlange, die Log-Starts der Zwischenstände und Kontrollaufträge und `log_ende`. Die Folgen von Entscheidung (4) „kein E“ und „Meldung an den Nachweis“ bleiben erhalten; nur „kein Log-Eintrag“ entfällt.

**Folge für den Nachtrag „Journal unter geänderten Regeldaten“ (Entscheidung 1, Absatz „Terminkalender-Lauf“).** Mit der Freigabe dieses Nachtrags sind dort die Sätze „Das Log führt die Quelle nicht: …“ und „Bis die Quelle im Abschnitt `log` … mitgeführt wird (simulationskern/story-054 AC-B16), gilt Reproduzierbarkeit aus dem Log nur ohne Regeländerung“ sowie unter „Last Updated“ der Satz „Offen: Persistenz der Quelle für Replays aus dem Log“ überholt: Das Log führt die Quelle als eigenes Feld. Bis zur Freigabe gilt der freigegebene Wortlaut.

**Format.** Die zwei optionalen Schlüssel ändern das Kommando-Format in Log und Abschnitt `log` (ADR-0002 §8, Absatz zum Kommando-Format, Befund K1). Die Abschnittsversion von `log` steigt mit 8f96f2d4 nicht. Ein älterer Build, der einen neueren Platz liest, würde ein verworfenes Kommando beim Replay ausführen; das ist nur tragbar, solange kein Build einen Platz eines neueren Builds lädt. Entscheidung technical-director 2026-12-14 (simulationskern/story-055 AC-B9): Die Abschnittsversion von `log` steigt auf 2. Der Build schreibt immer Version 2 und liest Version 1 und 2; Version 1 heißt „ohne `quelle` und `verworfen`“, die Migration ist leer. Ein älterer Build meldet bei einem Platz mit `log` Version 2 „Bitte aktualisieren“ (ADR-0002 §7, §8), statt ein verworfenes Kommando auszuführen. Ein Hochzählen nur bei vorhandenen Schlüsseln ist verworfen.

**Platzhalter statt `verworfen` geprüft und verworfen (simulationskern/story-055 AC-B9, Entscheidung TD 2026-12-14).** Ein Platzhalter hält einen Index nicht über Sichern und Laden: Er wird nie gespeichert, `KommandoLog.ab` endet am ersten Platzhalter nach einem echten Eintrag, und der Kern füllt beim Laden Platzhalter nur unter `log_beginn` auf. Die Folgeeinträge rückten nach dem Laden um eine Position vor. Ein Platzhalter verliert zudem Zeitstempel, Eingriffs-ID und Nutzdaten, die ein Replay für die Besitz-Zähler braucht. Die Abweichung von simulationskern/story-041 Entscheidung (4) ist damit bestätigt.

**Besitz-Zähler beim Verwerfen.** `KommandoDienst.kommando_wiedergeben` schiebt beim Einspielen den Eingriffszähler und die Laufnummern der `neue_quellen` vor. Das Verwerfen zur Laufzeit nimmt das nicht zurück: Alle Journal-Kommandos sind vor dem Lauf eingespielt, und ein Zurücknehmen könnte Nummern doppelt vergeben. Nummern bleiben eindeutig, nicht lückenlos. Jeder Leser, der aus dem Log nachspielt, ruft `kommando_wiedergeben` auch für ein Kommando mit `verworfen` und lässt nur die Wirkung aus. Beleg: Test an der Prüfsumme (Hauptverlauf, Platz nach Sichern und Laden, Replay aus `log_voll` gleich), simulationskern/story-055 AC-B9.

**Offen (übertragen nach simulationskern/story-055 AC-B4).** (1) Ein Fork erbt die Vorprüfung nicht (`EreignisLauf.duplizieren`); ein Fork, der vor dem Lauf eines Journal-Kommandos mit Quelle 1 abzweigt, würde ein im Hauptverlauf verworfenes Kommando ausführen. Bis `journal_pruefung_setzen` vererbt wird, ist ein solcher Fork nicht verlässlich. (2) AC-B16 ist am echten Kern zusätzlich über die Prüfsumme zu belegen. (3) Liefert `RegelWechsel.schlange_neu` null, meldet der Kern noch keinen Startfehler über den `FehlerPort`.

### Entscheidung 3: Rechenarbeit und Rangfolge (S1-c, S2-a, S2-b, Drosselung)

**Arbeiter.** Je Bild teilen sich vier Arbeiter das Budget, das `ScheibenPort.budget_us()` liefert:

1. **Hauptverlauf** — Nachholen oder Live-Ereignisse bis zur Zielzeit.
2. **Nachweis-Vorlauf** — fällige Kontrollverläufe während des Zustands Nachholen (neu, S1-c).
3. **Prognose** — ein Fork mit Ersatz-Seed (Prognose Regel 4).
4. **Kontrollverläufe** — neben Live, der älteste zuerst, nacheinander, nie parallel.

**Nachweis-Vorlauf (S1-c, Entscheidung des Nutzers vom 2026-11-23).** Ein Kontrollverlauf braucht nur den Zwischenstand, die geloggten Spielerkommandos bis zur Zielzeit und den Welt-Seed. Er hängt nicht vom Fortschritt des Hauptverlaufs ab. Deshalb gilt:

- Ein Kontrollauftrag ist **fällig**, sobald die Zielzeit seines Fensters feststeht. Das ist beim Öffnen der Fall (die Zielzeit steht bestätigt in `zuletzt_aktiv` und `zielzeit`, Regel 17; der Nachweis erfährt sie über `NachweisPort.zielzeit_bestaetigt`, 2026-12-11, Re-Review R1) oder wenn die Grenze aus `fenster_max_s` in der Abwesenheit liegt.
- Im Zustand Nachholen bekommt der Nachweis-Vorlauf je Bild den Anteil `vorlauf_anteil` des Budgets (vorläufig 50 %). Insgesamt bekommt er höchstens `nachweis_vorlauf_us` Wanduhr je Öffnen (vorläufig 2 000 000 µs, Klasse B).
- Ist das Vorlauf-Budget verbraucht oder sind alle fälligen Aufträge fertig, bekommt der Hauptverlauf wieder das ganze Budget. Was übrig ist, rechnet neben Live weiter.
- Die Ladeanzeige läuft bis Live weiter. Live kommt also um höchstens `nachweis_vorlauf_us` später. Dafür steht das Ergebnis beim Übergang nach Live meist schon fest.
- Kern Regel 25 Z.97 („nur neben Live“) wird als GDD-Folge-Änderung angepasst.

**Rangfolge in Live (S2-b).**

- Zuerst kommen die Live-Ereignisse.
- Vom Restbudget erhält die Prognose bis zur Erstanzeige alles.
- Danach erhalten Kontrollverläufe mindestens den Anteil `kontroll_anteil_min` (vorläufig 25 %, Klasse B), solange Aufträge offen sind. Die Prognose bekommt den Rest.
- Ohne laufende Prognose erhalten Kontrollverläufe das ganze Restbudget.

So bleibt der Nachweis nicht während des ganzen Planens auf „wird gerechnet“ stehen. Die Prognose wird um höchstens `kontroll_anteil_min` langsamer. Ob 15,5 s je Prognose-Lauf (Platzhalter) zutreffen, misst Prüfpunkt A. Danach werden `kontroll_anteil_min` und `vorlauf_anteil` gesetzt.

**Zwischenstände (S2-a).**

- `zwischenstand_max` bleibt 2. Der älteste Auftrag rechnet zuerst.
- Entsteht ein dritter Zwischenstand, gelten alle offenen Aufträge des ältesten Fensters als „nicht ermittelt“ (ADR-0006; die Ergebnisse eines Fensters erscheinen nur gemeinsam, Nachweis Regel 7). Das entspricht Nachweis Z.252 („das alte rechnet zuerst weiter“), solange nur zwei offen sind.
- Den Hinweis vor dem Bestätigen eines Eingriffs, der einen Auftrag verdrängen würde, hat der Nutzer am 2026-12-06 nach Mockup entschieden (Nachweis Z.508, EO Regel 10). Die EO zeigt „Damit bleibt der Nachweis ab {Wochentag} {Uhrzeit} ohne Ergebnis.“ dort, wo der Eingriff bestätigt wird: im Sheet mit Primärknopf als unterste Lesezeile des Kopfs über `daumen_oben`, im Bestätigungsstreifen als Zeile seines Texts. Der Hinweis sperrt nichts und kostet keinen Tipp. Der Kern liefert dafür in der Lesesicht `verdraengt_bei_naechstem_eingriff` das betroffene Fenster; bei nur einem offenen Fenster meldet sie nichts (Nachweis AC-77, TR-nachweis-017).

**Rückfall und Unterbrechung.**

- **Rückfall Live → Nachholen wegen Rückstand (W7):** Die Prognose wird verworfen, weil ihr Stand veraltet. Kontrollverläufe pausieren am Ereignisrand und rechnen im Nachweis-Vorlauf weiter.
- **Versteckter Tab:** Der Kern geht nach Pausiert. Kontrollverläufe behalten ihren Fortschritt im Speicher (Kern Z.396).
- **Geschlossener Tab oder Absturz:** Ein Kontrollverlauf startet beim nächsten Besuch neu ab seinem Zwischenstand und zählt einen Versuch, höchstens `kontroll_versuche_max` 3 (Kern Z.398). Kern Z.422 („setzt beim nächsten Besuch fort“) wird als GDD-Folge an diesen Wortlaut angeglichen.
- Der Nachweis-Vorlauf senkt die Zahl der Abbrüche, weil fällige Läufe meist im selben Besuch enden.

**Drosselung und Akku.**

- Meldet `ScheibenPort` den Zustand `gedrosselt` (Erkennung in ADR-0003), werden Kontrollverläufe und Nachweis-Vorlauf zurückgestellt. Das gilt für Durchsatz unter dem Referenzwert und, wo es eine Battery API gibt, für einen Akkustand unter 20 % ohne Laden.
- Zurückstellen zählt keinen Versuch. Der Nachweis zeigt dann „wird gerechnet“.
- *Nachtrag 2026-12-20 (ADR-0015, Lücke 2):* Gemeint ist ein Fenster, das schon in „Wird gerechnet“ steht. Ein Fenster in „Wartet“ bleibt bei Drosselung in „Wartet“, weil `kontrolle_gestartet` erst beim ersten gezählten Versuch kommt. Status bleibt Accepted; Nachtrag vom Nutzer freigegeben am 2026-12-20 („Ja, 4a und 3c“).
- Hauptverlauf und Prognose laufen weiter.
- Kontrollverläufe rechnen nur bei sichtbarem Tab. Der schlimmste Fall der GDD, 72 s Rechenzeit je 48 h (Kern Z.498), verteilt sich damit nur auf Zeiten ohne Drosselung.

**Ereignisgrenze.**

- Kein Ereignis darf `c_max_us` überschreiten. Das besitzende System teilt große Arbeit.
- Für die KI gilt die Entscheidung des Nutzers vom 2026-11-23: Die Befund-Schwelle von `ki_zug_us` wird an `c_max_us` gekoppelt statt an 3800 µs. Das ist eine Folge-Änderung in KI-Reederei Z.284, AC-45 und Z.560; Details in ADR-0005.

**Sichern des Hauptwerts am Fensterende (ADR-0006 §3, 2026-12-11).** Die Ereignisschleife des Hauptverlaufs ruft `fensterende_erreicht(t_ende, -1, sichten)` über den `NachweisPort` (Form (a); 2026-12-11, Re-Review R1; Signaturen unter Key Interfaces), bevor sie ein Ereignis mit Zeit > `t_ende` eines offenen Fensters ausführt oder ihre Laufzeit ohne Ereignis über `t_ende` hinaus vorrückt. Das gilt im Nachholen wie in Live und innerhalb der laufenden Scheibe: Eine Scheibe endet nie zwischen dem letzten Ereignis von `t_ende` und diesem Aufruf. Forks rufen den Port nie; sie halten an ihrer `HaltMarke` (Entscheidung 4).
- **Aufrufweg (2026-12-11, I2; Port seit dem Re-Review R1).** Der Kern kennt nur den Port `NachweisPort`, nie die Klasse des Nachweises. Der Nachweis implementiert ihn; der Host bzw. das Testgerüst meldet ihn vor dem Start des Ladens mit `Kern.nachweis_anmelden(port)` an (ADR-0003 §2). Höchstens einer ist angemeldet; ein zweiter ist ein Programmfehler und lässt den Start scheitern. Ohne Anmeldung (Tests ohne Nachweis) gibt es keine Grenze und keine Kontrollaufträge. Nur der Hauptverlauf und der Planer des Kerns rufen den Port, nie ein Fork. Kein Aufruf ändert Simulationszustand, Prüfsumme oder einen Zähler unter der Prüfsumme; der Nachweis schreibt nur seine Fensterdaten. `sichten` ist bei allen Aufrufen außer `kontrolle_am_halt` das `LesesichtRegister` des Hauptverlaufs (ADR-0005 Abschnitt 3).
- **Grenze ohne Abfrage je Ereignis.** Der Kern speichert den Wert von `naechste_grenze_s()` (−1: keine Grenze) und vergleicht je Ereignis und je Vorrücken der Laufzeit nur mit dieser Zahl. Neu fragt er nach `zuruecksetzen` (nach dem Laden und nach der Gründung), nach `zielzeit_bestaetigt`, nach jedem `kommando_angenommen` und nach jedem Aufruf von `fensterende_erreicht`. Andere Stellen, an denen sich die Grenze ändert, gibt es nicht.
- **Erster Eingriff eines Besuchs (Form (b); 2026-12-11, Re-Review R1).** Vor dem ersten Eingriff eines Besuchs legt der Kern einen Zwischenstand an (Kern Regel 17, ADR-0006 §3). Im Hauptverlauf gilt dafür diese Reihenfolge, in Live wie bei der Wiedergabe geloggter Eingriffe im Nachholen; `log_index` ist der Log-Index dieses Eingriffs:
  1. Alle Ereignisse der Sekunde t, deren KI-Kommandos und die Spielerkommandos mit kleinerem Log-Index laufen.
  2. `fensterende_erreicht(t, log_index, sichten)` sichert ein offenes altes Fenster (Form (b)); ist keines offen oder sein Hauptwert schon gesichert, bleibt der Aufruf ohne Wirkung.
  3. `zwischenstand_angelegt(t, log_index, sichten)`, und der Kern serialisiert den Zwischenstand. Beide lesen nur denselben Stand; ihre Reihenfolge untereinander ist frei. Entfällt die Neuanlage bei der Wiedergabe wegen geänderter Regeldaten (Kern Regel 17, Edge Cases), entfällt auch dieser Aufruf.
  4. Die Wirkung des Eingriffs (`kommando_anwenden`, ADR-0005).
  5. `kommando_angenommen(kommando, log_index, t, wirkung)`; der Kern legt die zurückgegebenen Kontrollaufträge in `verwaltung` ab.
  6. Der Kern fragt `naechste_grenze_s()` neu.

  Für weitere Eingriffe desselben Besuchs entfallen die Schritte 2 und 3; für jedes andere angenommene Spielerkommando, auch ohne Eingriffs-ID, gelten nur die Schritte 4 bis 6. Den Aufruf in Schritt 5 erhält der Nachweis nur über den Port; er ist kein Hook des `Fachsystem`-Vertrags (ADR-0005 Abschnitt 7).
- **Bestätigte Zielzeit (2026-12-11, Re-Review R1).** Stellt der Kern ein Öffnen fest, das ein Fenster beendet (Kern Regel 17), werden `zuletzt_aktiv` und `zielzeit` über `SpeicherPort.klein_schreiben` geschrieben, und der Kern rechnet erst nach der Bestätigung. Unmittelbar nach der Bestätigung ruft er `zielzeit_bestaetigt(t_ziel)` und fragt dann `naechste_grenze_s()` neu. Nach dem Laden ruft er `zielzeit_bestaetigt` mit dem Wert aus `LadeErgebnis.zielzeit` (ADR-0002 Key Interfaces), wenn er ≥ 0 ist, und zwar nach `zuruecksetzen` und vor der ersten Abfrage der Grenze. `zielzeit_bestaetigt` wirkt nur auf ein offenes Fenster mit `t_z` < `t_ziel` und noch ohne festes `t_ende`; ein Fenster mit festem `t_ende` behält es (Nachweis AC-55). Ein alter Wert in `klein` aus einem früheren Öffnen trifft deshalb kein später geöffnetes Fenster.
- **Fensterdaten und Neuladen (2026-12-11, Re-Review R1).** Der Nachweis hält seine Fensterdaten selbst (Werte an `t_z`, `t_ende`, Hauptwert, Ergebnisse). Beim Bauen eines Platzes am Ereignisrand holt der Kern sie mit `fensterdaten_lesen()` und legt sie mit den Zwischenständen und Kontrollaufträgen in `verwaltung` ab (Kern Regel 26). Nach dem Laden übergibt er sie mit `zuruecksetzen(fensterdaten)`, nach `welt_gruenden` mit `zuruecksetzen(null)` (Entscheidung 7), jeweils bevor er `naechste_grenze_s()` zum ersten Mal fragt. Der Nachweis ist kein `Fachsystem` und hat keinen Zustandsabschnitt (ADR-0005 Abschnitt 7); dieser Weg ersetzt für ihn `abschnitt_schreiben` und `abschnitt_lesen`.
- **Fensterzustand im Platz (Nachtrag vom 2026-12-16, vom Nutzer freigegeben am 2026-12-16; simulationskern/story-067, Befund B11 und B11-F).** Der Kern sichert den Zustand des offenen Fensters selbst, getrennt von den Fensterdaten des Nachweises: `t_z`, das festgeschriebene `fenster_max_s`, den letzten Eingriff des Besuchs (`letzter_eingriff_s`) und ein festes `t_ende` (−1 ohne). Ort ist der eigene Abschnitt `fenster` ab Version 2: `{kern: [t_z, max_s, letzter_eingriff_s, t_ende], nachweis: <Fensterdaten des Nachweises>}` (ADR-0002 §8). Ohne offenes Fenster ist `kern` leer. Für den Absatz „Fensterdaten und Neuladen“ gilt damit: Die Fensterdaten des Nachweises stehen im Abschnitt `fenster` (Eintrag `nachweis`), nicht in `verwaltung`; dieser Nachtrag legt das so fest und schließt die bekannte Abweichung des Codes. Beim Laden (ADR-0002 §9) gilt diese Folge:
  1. Schritt 7: Der Kern baut das Fenster aus `fenster.kern` auf, danach ruft er `zuruecksetzen(fensterdaten)`.
  2. Schritt 11: Die Wiedergabe des Journals wertet die Marke `zwischenstand_hier` aus. Für einen markierten Eintrag legt sie Zwischenstand und Fenster an wie live (Schritte 1 bis 5 der Folge „Erster Eingriff eines Besuchs“), mit dem Wert der Marke, nicht mit dem aktuellen Klasse-B-Wert. Ein späterer erster Eingriff schließt ein Fenster aus dem Platz wie live (Form (b)). Bei geänderter Regeldaten-Version entfällt die Neuanlage (Kern Regel 17). Schritt 6 der Folge, die Abfrage `naechste_grenze_s()`, entfällt bei dieser Wiedergabe.
  3. Nach der Wiedergabe: `zielzeit_bestaetigt` mit `LadeErgebnis.zielzeit` über `Fenster.zielzeit_uebernehmen`, dann `Besuch.oeffnen_feststellen(uhr)`, bei einem Öffnen `Fenster.oeffnen(zielzeit)`.
  4. Erst dann fragt der Kern `naechste_grenze_s()` zum ersten Mal und holt nach.

  Das präzisiert den Absatz „Bestätigte Zielzeit“: „nach `zuruecksetzen` und vor der ersten Abfrage der Grenze“ heißt beim Laden „nach der Wiedergabe in Schritt 11“. Der Fensterzustand ist kein Simulationszustand und geht nicht in die Prüfsumme ein (Key Interfaces, `NachweisPort`). Die Fensterdaten des Nachweises liest der Kern weiterhin nicht. Ein verdrängter Zwischenstand wird beim Laden nicht neu angelegt; seine Aufträge enden mit `zwischenstand_fehlt` (AC-B15). *(Nachtrag 2026-12-20: Das gilt weiter für verdrängte Zwischenstände. Für alle übrigen Aufträge ist die Folge „nach dem Laden `zwischenstand_fehlt`“ aus AC-B15 durch ADR-0015 ersetzt; siehe den Nachtrag-Absatz vor „Kontrollverläufe“.)*
- **Nachtrag 2026-12-20 (ADR-0015, Lücken 2 bis 4).** Für den Absatz „Fensterzustand im Platz“ gilt ab jetzt: Der Abschnitt `fenster` hat ab Version 3 den Kern-eigenen Eintrag `kontrolle` mit Zwischenständen (`t_z`, `eingriff_log_index`, Abdruck), Aufträgen (Schlüssel, `versuche`, Status, Halt) und Fensterenden. Jeder Zwischenstand wird einmal als eigener Datensatz `zwischenstand/<t_z>` im Platzformat geschrieben. Beim Laden baut der Kern die Verwaltung aus `fenster.kontrolle`; „Zwischenstand fehlt“ gilt nur noch, wenn der Datensatz fehlt, beschädigt ist, vom Abdruck abweicht oder `log_beginn` über seinem `eingriff_log_index` liegt, bei verdrängten Zwischenständen und bei Plätzen der Version 2. Ein Versuch rechnet erst, wenn seine Marke in `klein` bestätigt ist; danach ruft der Kern `kontrolle_gestartet`, nach dem Laden erneut für jeden offenen Auftrag mit `versuche` > 0. In beiden Öffnen-Wegen ruft der Kern `besuch_begonnen(spielzeit_s)` unmittelbar nach einem festgestellten Öffnen und vor `Fenster.oeffnen`; im Ladeweg ist das Schritt 3 der Folge oben. Einzelheiten: ADR-0015, Regeln zu 4a. Status bleibt Accepted; Nachtrag vom Nutzer freigegeben am 2026-12-20 („Ja, 4a und 3c“).
- **Kontrollverläufe (2026-12-11, Re-Review R1).** Der Planer baut die Kontrollrechner aus den `KontrollAuftrag`-Einträgen in `verwaltung` und spielt die Verläufe selbst ab. Die `HaltMarke` eines Auftrags setzt der Kern, sobald `t_ende` seines Fensters feststeht, aus denselben Werten, die er an `zielzeit_bestaetigt` bzw. `fensterende_erreicht` übergibt; alle drei Quellen von `t_ende` (Zielzeit, Grenze `fenster_max_s` aus der Marke des Zwischenstands, neuer Eingriff) kennt er selbst. Am Halt eines Kontrollverlaufs ruft er `kontrolle_am_halt(t_z, ohne_eingriff, t_ende, fork.register)` mit dem Register des `KernFork`; der Nachweis liest dort `messwerte_lesen` und legt den Wert im Fenster ab. Danach setzt der Kern den Status des Auftrags auf fertig und verwirft die Arbeitskopie (ADR-0006 §3). Endet ein Auftrag auf Kernseite endgültig ohne Wert, ruft der Kern `kontrolle_nicht_ermittelt(t_z, ohne_eingriff, grund)`: bei der Verdrängung durch einen dritten Zwischenstand (`&"zwischenstand_fehlt"`), nach `kontroll_versuche_max` Versuchen (`&"versuche_erschoepft"`) und nach dem Laden mit anderer Regeldaten-Version für jeden verworfenen Auftrag (`&"regeldaten_geaendert"`, nach `zuruecksetzen`; ADR-0002 §9 Schritt 7). Die Gründe „Grenze erreicht“ und „Wert ungültig“ erkennt der Nachweis selbst (Nachweis Regel 12). So kann der Nachweis jedes Fenster nach Nachweis Regel 7 freigeben. **Zusammenführen:** Der Schlüssel eines Auftrags ist (`t_z`, `eingriff_id`). Liefert `kommando_angenommen` einen Auftrag mit schon bekanntem Schlüssel, übernimmt der Kern nur die fachlichen Felder (Kommando-Art, Ziel, alter und neuer Wert, Betrag); `versuche`, `status` und `halt` behält er.

**Einheit aller Budgets (W3).** Alle `*_us`-Budgets sind Wanduhr-Mikrosekunden des Hauptthreads, gemessen über `ScheibenPort.messen_us()`. Im Web gibt es keine getrennte CPU-Zeit.

Die drei Kostenangaben des Kerns je Kontrollverlauf haben verschiedene Grundlagen:
- etwa 420 ms aus Spike-Werten (Z.476);
- 2 s als Platzhalter (Z.498);
- 1 683 ms gemessen mit künstlichen Ereignissen (Z.477).

Die gültige Zahl liefert Prüfpunkt A (Messliste).

### Entscheidung 4: Zustandskopie (Fork)

- `Kern.fork(art, seed_ersatz)` erzeugt eine tiefe Kopie aller Zustandsabschnitte, über die Serialisierungsfunktion jedes Moduls oder eine typisierte Kopierfunktion. Der Modulvertrag regelt das in ADR-0005.
- Der Fork hat eine eigene Ereigniswarteschlange, ein eigenes Kommando-Log und eine eigene `KommandoPort`-Instanz. Er schreibt nie in Journal, Speicher oder Ereignisstrom.
- **Halt und Lesesichten (ADR-0006 §3, 2026-12-11).** `KernFork` hat `halt_setzen(marke: HaltMarke)` und `am_halt() -> bool`; der Typ `HaltMarke` ist der aus ADR-0006 Key Interfaces. Ein Fork mit Marke rechnet nie über sie hinaus, auch mit Restbudget. Den `NachweisPort` ruft nie ein Fork, nur der Hauptverlauf und der Planer (Entscheidung 3). Der Fork stellt dieselben Lesesichten bereit wie der Kern: eine eigene `LesesichtPort`-Instanz und, für das Lesen mitten in der Rechnung, ein eigenes `LesesichtRegister` (ADR-0005 Abschnitt 3 und Key Interfaces), das den aktuellen Stand des Forks ohne Snapshot liest. `messwerte_lesen(sichten: LesesichtRegister, t_s)` erwartet dieses Register; am Halt eines Kontrollverlaufs übergibt der Planer es mit `kontrolle_am_halt` an den Nachweis (2026-12-11, Architektur-Review 2026-12-11, I3; Wortlaut nach Re-Review R7; ADR-0006 §3). Der Hauptverlauf hat ebenso ein eigenes Register, das der Kern an `fensterende_erreicht` und `zwischenstand_angelegt` übergibt.
- **Abgeleitete, unveränderliche Objekte** wie der Fracht-Wegplan (Fracht Z.41/241) werden nicht kopiert, sondern als Referenz geteilt. Ändert ein Kommando im Fork das Netz, baut der Fork einen neuen Wegplan für sich. Das Original bleibt unberührt.
  - Weil der Wegplan eine reine Funktion aus Weltdaten und Liniennetz ist, bleibt das deterministisch.
  - Die Kopierkosten bleiben bei der Spike-Größe (442 KB, 0,56 ms).
  - Der `HausfarbenLeser` (ADR-0004 §4) ist ebenfalls eine geteilte, unveränderliche Referenz; der Fork reicht ihn wie der Kern nur an `identitaet` weiter.
- **Speicher (W6):** Gleichzeitig leben höchstens:
  - Live;
  - 2 Zwischenstände;
  - 1 aktiver Kontrollverlauf (nacheinander);
  - bis zu 10 Prognose-Kopien (Prognose OQ 14);
  - 1 Arbeitspuffer.

  Das sind 15 Zustände zu je 442 KB, rund 6,6 MB. Mit einem Sicherheitsfaktor von 4 für volle Fachsysteme sind es rund 26 MB, deutlich unter `memory_ceiling_mb` 512. Gemessen wird die WASM-Heap-Spitze (ADR-0008).
- Die Zustandskopie wird als **Konzept-Bedingung 11** aufgenommen (Entscheidung des Nutzers vom 2026-11-23; Folge-Änderung `game-concept.md`): „Der Kernzustand ist vollständig und billig kopierbar, ohne Engine-Objekte; Kopie und Original rechnen bitgleich weiter.“

> **Nachtrag 2026-12-20 (ADR-0015, Lücke 4):** `KernFork.aus_stand(stand, vorlage)` baut einen eingefrorenen Fork aus einem geladenen Zwischenstand-Datensatz. Den Zufallszustand nimmt dieser Fork nur aus dem Datensatz, nie aus dem laufenden Kern; vor der ersten Nutzung vergleicht der Kern `zustand_pruefsumme()` mit dem gespeicherten Abdruck (bis simulationskern/055 AC-B7 zusätzlich die Zufallsliste). Status bleibt Accepted; Nachtrag vom Nutzer freigegeben am 2026-12-20 („Ja, 4a und 3c“).

> **Nachtrag 2026-12-21 (ADR-0007 §3a):** Der Hauptverlauf führt zusätzlich den Ring `LogbuchZusammenfassungen` (Kapazität `zusammenfassungen_max`, Kern-Regeldaten Klasse B, Start 256). Ein `KernFork` führt keinen und schreibt so wenig hinein wie in den Ereignisstrom; seine `LesesichtPort`-Instanz liefert für die Zusammenfassungen ein leeres Array und 0. Der Ring gehört nicht zum Zustand, wird nicht kopiert, nicht gespeichert und geht nicht in die Prüfsumme ein; bei einer Gründung leert ihn der Kern. Status bleibt Accepted; Nachtrag vom Nutzer freigegeben am 2026-12-21 („A“, Saldo über den Hook).

### Entscheidung 5: Kausal-Tag-Listen entfallen im MVP

Entscheidung des Nutzers vom 2026-11-23. Begründung: Kein MVP-System liest die Tag-Listen. Das Ergebnis eines Eingriffs kommt nach Kern Regel 19 ausschließlich aus Kontrollverläufen.

- Die Eingriffs-ID steht nur im Kommando, im Log und im Nachweis-Eintrag.
- Den gezahlten Kaufpreis legt der Nachweis bei der Annahme aus dem Kommando ab (Nachweis Regel 6, AC-31). Das Hauptbuch braucht dafür keine Tags.
- Entfallen:
  - die Tag-Liste je Ereignis, Linie, Abfahrt, Ladung und Buchung;
  - `tags_gekappt`;
  - `tags_je_objekt_max`;
  - die Tag-Anteile der Prüfsumme.
- Konzept-Bedingung 8 wird umformuliert zu „Zuordnung über Eingriffs-ID im Kommando-Log und Kontrollverlauf“.
- Folge-Änderungen betreffen Kern Regel 15 und 19 sowie Liniennetz, Schiffe, Fracht, Wirtschaft, Ereignisse, KI-Reederei und Investitionen.
- Ein späterer Server kann Tags nachrüsten. Dazu braucht es einen neuen Abschnitt in der jeweiligen Version mit Migration.

### Entscheidung 6: Invariante der Nachweis-Kontingente

`eingriffe_nachweis_max` + `investitionen_nachweis_max` ≤ 5, `eingriffe_nachweis_max` ≥ 2 und `investitionen_nachweis_max` ≥ 1. Damit laufen je Fenster höchstens 6 Kontrollverläufe. Geprüft wird beim Laden der Klasse-B-Datei, gemeinsam mit Klasse A (ADR-0004). Bei Verstoß wird die Datei abgelehnt, die Vorgaben gelten, und ein Protokolleintrag entsteht.

**Eingriff ohne Kontingentplatz (Nachtrag vom 2026-12-14, freigegeben vom Nutzer am 2026-12-14; Review simulationskern/story-035).** Ein Eingriff, der in Log-Reihenfolge keinen Platz im Kontingent `eingriffe_nachweis_max` beziehungsweise `investitionen_nachweis_max` erhält, bekommt keinen Kontrollverlauf, und der Kern ruft für ihn auch nicht `NachweisPort.kontrolle_nicht_ermittelt`: Dessen Gründe (`zwischenstand_fehlt`, `versuche_erschoepft`, `regeldaten_geaendert`) beschreiben einen Auftrag, der angelegt war und auf Kernseite endet, nicht einen, der nie geplant wurde. Der Nachweis zeigt für einen solchen Eingriff „nicht ermittelt“, weil für ihn nie ein Halt gemeldet wird; seine Wirkung bleibt im Rest „Zusammenspiel/Markt“. Das weicht vom Wortlaut von Simulationskern AC-39 und AC-81 ab, die „nicht ermittelt“ für den letzten Eingriff verlangen, ohne den Weg zu nennen; das Ergebnis für den Spieler ist dasselbe. Umgesetzt in `KontrollPlaner` (simulationskern/story-035); die Verdrahtung am Kern folgt mit simulationskern/story-050 AC-B3.

### Entscheidung 7: Gründung einer neuen Welt (2026-12-11, ADR-0002 §16)

Der Host orchestriert die Gründung; der Kern baut den Startzustand, der Spielstand schreibt ihn.

1. **Auslöser.** Die Bestätigung im Gründungsblatt oder im Bestätigungsstreifen „Neue Welt“ ruft den Host-Dienst `gruendung_bestaetigen(name, hausfarbe, heimathafen)` (ADR-0003 §2, ADR-0007 Key Interfaces). Abbrechen ruft ihn nie (Identität AC-13). Der Host merkt die Gründung vor und ergänzt den Welt-Seed, weil der Kern keinen freien Zufall nutzen darf (Entscheidung 1). Zu Beginn des nächsten `_process`, vor `bild()`, ruft er `Kern.welt_gruenden(gruendung)`.
2. **Startzustand.** Der Kern prüft, dass keine Gründung läuft; sonst liefert er −1 und ändert nichts. Er verwirft die alte Welt samt Prognose, Forks, Zwischenständen und Kontrollaufträgen und ruft `NachweisPort.zuruecksetzen(null)`, damit der Nachweis die Fensterdaten der alten Welt verwirft, bevor der Kern die Grenze neu fragt (Entscheidung 3; 2026-12-11, Re-Review R1). Er geht nach Laden und lehnt ab jetzt jedes Spielerkommando mit `nicht_live` ab (Spielstand AC-15). Er setzt die Spielzeit auf die Gründungssekunde `t_g = jetzt_s() − vorlauf_s` und den Welt-Seed. `vorlauf_s` steht in der `Gruendung` (Startwert 0; Host, ADR-0003 §2). Ist die Uhr ungültig, `vorlauf_s` negativ oder `t_g` kleiner als 0, gilt der Vorlauf 0; der Kern schreibt diesen wirksamen Wert vor den Hooks in die `Gruendung` zurück, damit alle Systeme denselben lesen. (Nachtrag 2026-12-24) Dann ruft er in Systemordnung `startzustand_anlegen` jedes Systems; `identitaet` legt seinen Abschnitt als Erstes an (Identität Regel 8, Kern Regel 26), danach baut Investitionen den Startzustand nach Regel 15 ohne Kommando-Log (ADR-0005 Abschnitt 1). Danach laufen die Ableitungen in Systemordnung wie nach dem Laden.
3. **Schreiben.** Der Kern ruft `SpeicherPort.welt_anlegen(abschnitte, kopf)` und wartet auf `welt_angelegt`. Der Host ruft `bild()` weiter in jedem `_process`; im Zustand Laden rechnet der Hauptverlauf nicht.
4. **Ergebnis.** `&"ok"`: Zielzeit ist `t_g + vorlauf_s`, unabhängig von der Dauer des Schreibens. Der Kern rechnet den Vorlauf im Zustand Nachholen und geht danach nach Live; bei `vorlauf_s` 0 sofort, mit 0 Scheiben. Der Vorlauf ist keine Abwesenheit: Er löst weder ein zusätzliches Öffnen noch einen Zeitraffer der Rückkehr aus. An seinem Ende schreibt der Kern wie nach jedem Nachholen einen Platz (Spielstand Regel 7; Nachtrag 2026-12-24). In Live (Kern-Zustandstabelle) nimmt er Spielerkommandos an. `&"nicht_verfuegbar"` (L10): ebenso nach Live, ohne Platzbestätigung; Spielerkommandos lehnt der Kern mit `nicht_gesichert` ab (Kern Regel 26). `&"gescheitert"`: Der Kern verwirft den neuen Startzustand und bleibt bis zum Neuladen in Laden mit leeren Lesesichten (Identität, Zustand „Schreiben gescheitert“). `&"woanders_geoeffnet"`: Der Kern bleibt in Laden mit Grund „woanders geöffnet“; der Spielstand geht nach Gesperrt.

Der Kern-Status meldet die Gründung über `kern_status()` als Zustand Laden mit Grund `&"gruendung"` bzw. `&"gruendung_gescheitert"`; Einstieg übernimmt nach Live (Einstieg Regel 4). Wer den Welt-Seed erzeugt, legt keine GDD fest; diese ADR legt ihn beim Host fest (`Crypto.generate_random_bytes`, 4 Byte als int 0 bis 2^32−1), Tests geben ihn im Fixture vor (ADR-0008).

### Architecture Diagram

```
                 Host (_process)                          Spielstand
   UhrPort ─────┐   │ budget_us, gedrosselt                   ▲
   ScheibenPort ┼──▶│                                          │ SpeicherPort
                    ▼                                          │
 ┌──────────────────────── Simulationskern ───────────────────┴─────┐
 │ Rangfolge je Bild:                                               │
 │  1 Hauptverlauf ─ 2 Nachweis-Vorlauf (nur Nachholen) ─           │
 │  3 Prognose (Erstanzeige zuerst) ─ 4 Kontrollverläufe (≥ Anteil) │
 │                                                                  │
 │ Zustand: Abschnitte je System ── fork() ──▶ Fork (eigene Queue,  │
 │                                             Log, KommandoPort)   │
 └─▲───────────────┬──────────────────┬────────────────────────────-┘
   │KommandoPort   │LesesichtPort     │EreignisstromPort (t_lauf ◀)
 Entscheidungs-   Karte, EO, Einstieg,   Zeitraffer
 Oberfläche       Identität, Messung
```

### Key Interfaces

```gdscript
class_name Kern extends RefCounted
func _init(uhr: UhrPort, scheiben: ScheibenPort, speicher: SpeicherPort, regeln: Regeldaten,
		hausfarben: HausfarbenLeser, einstellungen: KernEinstellungen) -> void
		# hausfarben nur für identitaet (ADR-0004 §4); einstellungen: Entscheidung 1, Re-Review R2
func modul_registrieren(modul: Fachsystem) -> void          # ADR-0005
func bild() -> void                                          # verarbeitet zuerst die Prognose-Anforderungen (ADR-0006 §2), dann eine Bildscheibe nach Rangfolge
func zustand() -> StringName                                 # &"laden", &"nachholen", &"live", &"pausiert"
func arbeit_offen() -> bool                                  # Nachholen, Prognose oder Kontrollverlauf offen; Host hält dann vollen Takt (ADR-0003)
func sichtbarkeit_setzen(sichtbar: bool) -> void             # false: Pausiert, dann schreibt der Kern Platz und zuletzt_aktiv über SpeicherPort (ADR-0003 §6)
func fork(art: StringName, seed_ersatz: int = 0) -> KernFork
## Entscheidung 7; −1, wenn schon eine Gründung läuft oder eine gescheitert ist.
func welt_gruenden(gruendung: Gruendung) -> int
## Entscheidung 3 (2026-12-11, Re-Review R1; ersetzt fenster_grenze_anmelden aus I2): Port des Nachweises;
## vom Host bzw. Testgerüst vor dem Laden, höchstens einmal.
func nachweis_anmelden(port: NachweisPort) -> void
var kommandos: KommandoPort
var prognose: PrognosePort
var lesesichten: LesesichtPort
var ereignisstrom: EreignisstromPort

class_name Gruendung extends RefCounted   # vom Host gefüllt (Entscheidung 7)
var name: String
var hausfarbe: StringName
var heimathafen: int
var welt_seed: int                         # 0 bis 2^32−1

class_name KernFork extends RefCounted
var kommandos: KommandoPort                # eigene Instanz
var lesesichten: LesesichtPort             # eigene Instanz; snapshot() -> Snapshot wie beim Kern (Typ Snapshot: ADR-0007 Key Interfaces)
var register: LesesichtRegister            # eigenes Register, aktueller Stand des Forks (ADR-0005 Abschnitt 3); für kontrolle_am_halt
func halt_setzen(marke: HaltMarke) -> void # HaltMarke aus ADR-0006 Key Interfaces
func am_halt() -> bool

## src/kern/kern_einstellungen.gd (2026-12-11, Re-Review R2; Entscheidung 1)
## Bauschalter; vom Host bzw. Testgerüst erzeugt, an Kern._init und an die Fachsysteme übergeben, danach nur gelesen.
## testbau und messbau zugleich gesetzt: Programmfehler, der Start scheitert.
class_name KernEinstellungen extends RefCounted
var testbau: bool = false   # nur das Testgerüst setzt true (ADR-0008 §6)
var messbau: bool = false   # Host aus dem Feature-Tag messbau (ADR-0003 §1); Testgerüst nur mit testbau = false (ADR-0008 §7)

## src/kern/ports/nachweis_port.gd (2026-12-11, Re-Review R1; ersetzt FensterGrenzePort aus I2)
## Einziger Weg des Kerns zum Nachweis (Entscheidung 3). Vom Nachweis implementiert, vom Host bzw. Testgerüst
## vor dem Laden mit Kern.nachweis_anmelden() angemeldet. Nur der Hauptverlauf und der Planer des Kerns
## rufen ihn, nie ein Fork. Kein Aufruf ändert Simulationszustand oder Prüfsumme.
@abstract
class_name NachweisPort extends RefCounted
## Kleinstes feststehendes t_ende eines offenen Fensters ohne gesicherten Hauptwert; −1, wenn keines.
@abstract func naechste_grenze_s() -> int
## Form (a): vor_log_index = −1, vor dem ersten Ereignis bzw. Vorrücken nach t_ende.
## Form (b): vor_log_index = Log-Index des ersten Eingriffs eines Besuchs, vor dessen Wirkung (Schritt 2).
## Sichert den Hauptwert über messwerte_lesen(sichten, t_ende) genau einmal je Fenster; sonst ohne Wirkung.
@abstract func fensterende_erreicht(t_ende: int, vor_log_index: int, sichten: LesesichtRegister) -> void
## Die Zielzeit eines Öffnens, das ein Fenster beendet, steht bestätigt in klein (Kern Regel 17); nach dem Laden
## mit LadeErgebnis.zielzeit. Wirkt nur auf ein offenes Fenster mit t_z < t_ziel ohne festes t_ende;
## ohne Wirkung für ein Fenster mit schon festem t_ende (Nachweis AC-55).
@abstract func zielzeit_bestaetigt(t_ziel: int) -> void
## Vor jedem ersten Eingriff eines Besuchs (Schritt 3), auch ohne offenes Fenster und bei der Wiedergabe,
## aus dem Stand des neuen Zwischenstands. Der Nachweis liest messwerte_lesen(sichten, t_z) und
## hält die Werte für das Fenster, das die folgende Annahme dieses Eingriffs öffnet.
@abstract func zwischenstand_angelegt(t_z: int, eingriff_log_index: int, sichten: LesesichtRegister) -> void
## Nach der Wirkung jedes angenommenen Spielerkommandos im Hauptverlauf (Live und Wiedergabe; Schritt 5).
## Rückgabe: neue oder geänderte Kontrollaufträge des Fensters (leer, wenn keine); der Kern legt sie in verwaltung ab und
## führt sie über den Schlüssel (t_z, eingriff_id) zusammen: fachliche Felder neu, versuche, status und halt bleiben.
@abstract func kommando_angenommen(kommando: Kommando, log_index: int, zeit: int, wirkung: Wirkung) -> Array[KontrollAuftrag]
## Am Halt eines Kontrollverlaufs; sichten ist das Register des KernFork (Entscheidung 4).
## ohne_eingriff: Eingriffs-ID des weggelassenen Eingriffs, 0 für den Verlauf ohne alle.
@abstract func kontrolle_am_halt(t_z: int, ohne_eingriff: int, t_ende: int, sichten: LesesichtRegister) -> void
## Ein Auftrag endet auf Kernseite endgültig ohne Wert (Entscheidung 3, „Kontrollverläufe“; Nachweis Regel 12):
## grund: &"zwischenstand_fehlt" (Verdrängung), &"versuche_erschoepft", &"regeldaten_geaendert" (nach zuruecksetzen).
## Ergänzung zum Vorschlag des Re-Reviews; ohne sie gäbe der Nachweis ein solches Fenster nie frei (Nachweis Regel 7).
@abstract func kontrolle_nicht_ermittelt(t_z: int, ohne_eingriff: int, grund: StringName) -> void
## Nach dem Laden (fensterdaten aus verwaltung) und nach welt_gruenden (null), bevor der Kern
## naechste_grenze_s() zum ersten Mal fragt: Der Nachweis übernimmt seine Fensterdaten bzw. verwirft sie.
@abstract func zuruecksetzen(fensterdaten: Variant) -> void
## Fensterdaten als Wertbaum (ADR-0002 §7); der Kern ruft das am Ereignisrand beim Bauen eines Platzes und
## legt den Wert in verwaltung ab. Ändert nichts (Ergänzung zum Vorschlag des Re-Reviews, Gegenstück zu zuruecksetzen).
@abstract func fensterdaten_lesen() -> Variant

## Nachtrag 2026-12-20 (ADR-0015, vom Nutzer freigegeben): Änderungen an NachweisPort; Wortlaut in ADR-0015 Key Interfaces.
# @abstract func kommando_angenommen(kommando: Kommando, log_index: int, zeit: int, wirkung: Wirkung,
#         sichten: LesesichtRegister) -> Array[KontrollAuftrag]      # sichten: Register des Hauptverlaufs (Lücke 1)
# @abstract func kontrolle_gestartet(t_z: int, ohne_eingriff: int, versuch: int) -> void   # Lücke 2
# @abstract func besuch_begonnen(spielzeit_s: int) -> void                                 # Lücke 3
# fensterdaten_lesen: Der Satz „Nach dem Laden endet jeder dieser Aufträge mit zwischenstand_fehlt“ ist ersetzt (Lücke 4).

## src/kern/kontroll_auftrag.gd (2026-12-11, Re-Review R1)
## Ein Kontrollauftrag eines Fensters (ADR-0006 §3, „Auftrag“). Vom Nachweis angelegt (Rückgabe von
## kommando_angenommen), vom Kern in verwaltung abgelegt; Versuche und Status führt nur der Kern.
class_name KontrollAuftrag extends RefCounted
var t_z: int                  # Fenster: Spielzeit des Zwischenstands
var eingriff_id: int          # 0 für den Verlauf ohne alle
var kommando_art: StringName
var ziel: int                 # Linie, Grundsatz oder Investition
var alter_wert: int
var neuer_wert: int
var betrag: int               # gezahlter Betrag aus dem Kommando, bei Käufen (Nachweis Regel 6); sonst 0
var versuche: int             # bis kontroll_versuche_max
var status: StringName        # &"offen", &"fertig", &"nicht_ermittelt"
var halt: HaltMarke           # null, solange t_ende offen ist; danach setzt der Kern sie selbst aus denselben Werten,
                              # die er an zielzeit_bestaetigt bzw. fensterende_erreicht übergibt (Zielzeit oder Grenze
                              # fenster_max_s: Form (a); neuer Eingriff: Form (b) mit dessen Log-Index)

# Port-Methoden (verbindlich in ADR-0003, ADR-0005, ADR-0007)
# LesesichtPort:      snapshot(), kern_status() (zustand, grund, arbeit_offen, …), log_lesen(ab_index, max_n)
# EreignisstromPort:  abonnieren(zeitraffer_us), t_lauf_melden(t_lauf), entnehmen(max_n), abmelden()
# ScheibenPort:       budget_us(), messen_us(), gedrosselt()
# UhrPort:            jetzt_s()
# PrognosePort:       lauf_anfordern(quelle, kandidaten, anlass) -> int, lauf_verwerfen(anlass)  (ADR-0006)
# NachweisPort:       Signaturen oben (Entscheidung 3; ADR-0006 §3 verweist hierher)

## Nachtrag 2026-12-13 (V4): Zeit, Kopf eines Platzes, Terminkalender-Lauf, Kennungen (Entscheidung 1)

## src/kern/spielzeit.gd: fest
class_name Spielzeit extends RefCounted
const MAX_S: int = 8589934591                 # 2^33 − 1
func _init(start_s: int = 0) -> void          # ungültiger Start wird 0
static func ist_gueltig(sekunde: int) -> bool # 0 bis MAX_S
func sekunden() -> int
func uebernehmen(sekunde: int) -> bool        # aus geladenem Stand; false bei ungültig oder rückwärts
func zielzeit(uhr_s: int) -> int              # max(Spielzeit, Uhr); ungültige Uhr: Spielzeit
func abwesenheit(uhr_s: int) -> int           # max(0, Uhr − Spielzeit); ungültige Uhr: 0
func vorruecken_auf(sekunde: int) -> bool     # nie rückwärts; true, wenn die Spielzeit stieg

## Kern, Zeitgerüst: VORLÄUFIG (Story 013), wird durch die Stories 019, 020 und 023 ersetzt oder gebündelt
# stand_uebernehmen(spielzeit_s) -> bool, zeit_pruefen(), spielzeit_s() -> int, zielzeit_s() -> int,
# abwesenheit_s() -> int, uhr_ungueltig() -> bool, rechnet() -> bool, ja_angeboten() -> bool,
# scheiben_geplant() -> int, auf_zielzeit_vorruecken() -> bool, kommando_zeitstempel() -> int

## src/kern/ports/platz_kopf.gd: die vier Werte, die nur der Kern kennt
class_name PlatzKopf extends RefCounted
var spielzeit_s: int = 0          # Spielzeit des Platzes in Sekunden
var schema_version: int = 0       # Version des Schemas der Abschnitte
var regeldaten_version: int = 0   # Version des Bündels (ADR-0004 Abschnitt 1)
var journal_basis: int = 0        # Log-Index, ab dem das Journal nach diesem Platz gilt
# Übergabe: SpeicherPort.platz_schreiben(abschnitte, kopf) und welt_anlegen(abschnitte, kopf); Signaturen in ADR-0002

## src/kern/ereignis_lauf.gd: Terminkalender-Lauf (Story 017)
class_name EreignisLauf extends RefCounted
func _init(schlange: EreignisWarteschlange, spielzeit: Spielzeit, fehler: Fehlerzaehler,
		systeme: Array[Fachsystem], max_je_sekunde: int) -> void  # max_je_sekunde: Klasse A, mindestens 1
func ereignis_planen(ereignis: Ereignis, phase: int) -> bool       # false und E + 1, wenn nicht planbar
func kommando_einreihen(kommando: Kommando, log_index: int) -> bool # Phase 255, Quelle 0, Nummer = log_index
func bis(zielzeit_s: int) -> int              # arbeitet bis einschließlich zielzeit_s ab; Zahl der gelaufenen Einträge
func sekunde_zaehler() -> int                 # −1 vor dem ersten Lauf; gehört zum Zustand (Abschnitt folgt)
func ereignisse_in_sekunde() -> int           # ohne Kommandos

## Kennungen und Besitz: Semantik in ADR-0005 §6, hier nur die Klassen
# src/kern/kennungen.gd: class_name Kennungen, zustandslos: Grenzen (BESITZER_MAX 255, LAUFNUMMER_MAX 2^23 − 1,
#   BEREICH_BIT 2^22, QUELLE_MAX 2^31 − 1, EINGRIFF_MAX 2^32 − 1) und statische Funktionen quelle_bilden,
#   besitzer_von, laufnummer_von, bereich_von, konto_quelle, erste_laufnummer, letzte_laufnummer, *_gueltig.
# src/kern/besitz.gd: class_name Besitz, als eigener Zustandsabschnitt gedacht (ABSCHNITT_VERSION 1;
#   OFFEN, Review 2026-12-13: noch ohne Schlüssel und ohne Eintrag in Pruefsumme.ZAEHLENDE_ABSCHNITTE; ob die
#   Zähler unter `kern` oder als Abschnitt `besitz` in die Prüfsumme eingehen, entscheidet die Story, die Besitz
#   in den Kern einhängt, zusammen mit GDD-Formel `pruefsumme`) mit den Zählern für
#   Stammobjekte, Eingriffs-IDs und Bewegungsobjekte. *_vormerken ändert nichts und zählt keinen Fehler;
#   *_vergeben zählt hoch und erhöht E bei Fehlschlag; *_laden setzt Zähler beim Laden; duplizieren() für Fork
#   und Kontrollverlauf; abschnitt_schreiben(schreiber) in fester, aufsteigender Reihenfolge.
```

### Implementation Guidelines

- Der Kern **muss** ohne Szene laufen. Er **darf nie** `Node`, `Time`, `OS`, `Engine` oder `JavaScriptBridge` verwenden.
- Jede Zustandsänderung **muss** über ein Ereignis oder ein Kommando laufen; einzige Ausnahme ist der Aufbau des Startzustands in `welt_gruenden` (Entscheidung 7). `PrognosePort` **darf nie** den Simulationszustand ändern. Fachsysteme **dürfen nie** Zustand außerhalb ihres Abschnitts schreiben, außer über die synchronen Fachaufrufe aus ADR-0005.
- Container im Zustand **müssen** geordnet durchlaufen werden: Arrays oder nach Schlüssel sortierte Durchläufe. `Dictionary`-Iteration im Kern ist verboten.
- Budgets **müssen** an Ereignisrändern geprüft werden. Eine Scheibe endet nie mitten in einem Ereignis.
- Forks **dürfen nie** Journal, Speicher oder Ereignisstrom berühren.
- Kontrollverläufe **müssen** nacheinander laufen, der älteste zuerst.
- Neue Klasse-B-Werte: `nachweis_vorlauf_us` 2 000 000, `vorlauf_anteil` 50 %, `kontroll_anteil_min` 25 %, alle vorläufig bis Prüfpunkt A. `vorlauf_anteil` gilt nur im Zustand Nachholen, `kontroll_anteil_min` nur in Live; sie wirken nie gleichzeitig, eine Summengrenze ist nicht nötig.

## Alternatives Considered

### Alternative 1: Kontrollverläufe nur neben Live, Nachweis-GDD ändern (S1-c Option B)
- **Description**: Kern Regel 25 bleibt; Nachweis zeigt beim Öffnen „wird gerechnet“.
- **Pros**: Live kommt sofort; keine neue Rangfolge im Nachholen.
- **Cons**: Der Drei-Sekunden-Blick zeigt bei Abwesenheits-Fenstern keinen Wert. Auf iPhone Safari brechen mehr Läufe ab, und „nicht ermittelt“ wird häufig.
- **Estimated Effort**: etwas geringer.
- **Rejection Reason**: Der Nutzer hat Option A gewählt (2026-11-23).

### Alternative 2: Tag-Listen bauen
- **Description**: Tags wie in den GDDs, höchstens 2 je Linie, weiter bis `erloes`/`kauf`.
- **Pros**: Grundlage für spätere Vorsortierung auf einem Server.
- **Cons**: Speicher und Rechenzeit je Ereignis, größere Prüfsumme und größerer Fork, kein Leser im MVP.
- **Estimated Effort**: höher (8 Systeme).
- **Rejection Reason**: Entscheidung des Nutzers (2026-11-23).

### Alternative 3: Kontrollverläufe parallel
- **Description**: Alle Kontrollverläufe eines Fensters gleichzeitig in Scheiben.
- **Pros**: Alle Ergebnisse erscheinen gleichzeitig.
- **Cons**: Mehr Speicher (bis 6 Arbeitskopien); kein Zeitgewinn im Single-Thread.
- **Estimated Effort**: gleich.
- **Rejection Reason**: Im Single-Thread bringt Parallelität keine Zeit, nur Speicher.

### Alternative 4: Kern als Godot-Knotenbaum
- **Description**: Fachsysteme als Knoten mit Signalen.
- **Pros**: Vertraute Godot-Muster.
- **Cons**: Nicht headless und nicht billig kopierbar; die Signalreihenfolge ist für Determinismus ungeeignet.
- **Estimated Effort**: anfangs geringer.
- **Rejection Reason**: Verstößt gegen Konzept-Bedingungen 1, 5 und 11.

## Consequences

### Positive
- Nachweis-Ergebnisse stehen nach Abwesenheit meist schon beim Übergang nach Live fest.
- Ein Schreibweg und deklarierte Lesewege: Jede Abhängigkeit ist im Code sichtbar.
- Weniger Zustand und kleinere Forks durch den Wegfall der Tags.

### Negative
- Live kommt nach Abwesenheit bis zu `nachweis_vorlauf_us` später.
- Neue Stellschrauben (`nachweis_vorlauf_us`, `vorlauf_anteil`, `kontroll_anteil_min`) brauchen Messung und Abstimmung.
- Mehrere GDD-Folge-Änderungen in Approved-GDDs; jede braucht die Freigabe des Nutzers.

### Neutral
- Die Index-Richtung Spielstand → Kern bleibt; nur die Bedeutung von „hart“ wird präzisiert.

## Risks

- **Messung A widerlegt die Hochrechnung** (sechs Verläufe deutlich über 2,5 s je 48 h): Dann reicht `nachweis_vorlauf_us` nicht für alle fälligen Läufe. *Gegenmaßnahme:* Der Rest läuft neben Live; die Werte werden nach Messung A gesetzt; diese ADR bleibt bis dahin Proposed.
- **Fork wird mit vollen Fachsystemen teuer:** *Gegenmaßnahme:* Messung der Kopie an A; geteilte unveränderliche Objekte; Speicher-Sicherheitsfaktor 4.
- **Packed-Array-Setter-Änderung (4.7)** verliert eine Änderung in einem Modul mit Setter-Logik. *Gegenmaßnahme:* Der Modulvertrag verbietet Setter-Logik in Zustandsfeldern (ADR-0005); Golden-Run.
- **Drosselungs-Erkennung irrt** und stellt zu oft zurück: *Gegenmaßnahme:* Sie stellt nur Kontrollverläufe zurück, nie den Hauptverlauf; die Schwelle ist Klasse B.

## GDD Requirements Addressed

Der Simulationskern ist in `docs/architecture/tr-baseline-vorlaeufig.md` nicht aufgeführt. Die folgenden TR-IDs sind hier vergeben; seit dem Architektur-Review vom 2026-12-06 sind sie fest und stehen in `docs/architecture/tr-registry.yaml`.

| TR-ID | GDD-Stelle | Anforderung | Wie diese ADR sie erfüllt |
|---|---|---|---|
| TR-kern-001 | Kern Regeln 1–5, Konzept-Bed. 1/5 | headless, ganzzahlig, deterministisch | Entscheidung 1, Guidelines |
| TR-kern-002 | Kern Regeln 6–10 | Ereigniswarteschlange (Zeit, Phase, Quelle, Nummer), PRNG je Ziehung | Entscheidung 1; Phasenliste ADR-0005 |
| TR-kern-003 | Kern Regeln 11–14, Konzept-Bed. 4 | Kommando-Log, Journal, `kommando_pruefen` | Entscheidung 2 |
| TR-kern-004 | Kern Regel 15 | Eingriffs-IDs | Entscheidung 5 (ohne Tags) |
| TR-kern-005 | Kern Regel 16 | Besitzer und `quelle` | Entscheidung 1; Details ADR-0005 |
| TR-kern-006 | Kern Regeln 17–19 | Ergebnis je Eingriff aus Kontrollverlauf | Entscheidung 3; Pipeline ADR-0006 |
| TR-kern-007 | Kern Regel 18, Tuning | Kontingente ≤ 5 | Entscheidung 6 |
| TR-kern-008 | Kern Regeln 20–22 | Nachholen in Zeitscheiben | Entscheidung 3 |
| TR-kern-009 | Kern Regeln 23–24 | Snapshot, Ereignisstrom mit `t_lauf` | Entscheidung 1/2; ADR-0007 |
| TR-kern-010 | Kern Regel 25 | Fork mit Ersatz-Seed, Rangfolge | Entscheidungen 3, 4 |
| TR-kern-011 | Kern Regel 26 | Speichern über eigene IndexedDB | Entscheidung 1 (Port); ADR-0002 |
| TR-kern-012 | Kern States | Laden, Nachholen, Live, Pausiert | Entscheidung 3 (Rückfall, Pausiert) |
| TR-kern-013 | Kern Tuning `c_max_us`, `scheiben_budget` | kein Bild über Budget + `c_max_us` | Entscheidung 3, Ereignisgrenze |
| TR-identitaet-007 | Identität Regeln 2, 8; Spielstand Regel 1, AC-15 | Neue Welt erst nach Bestätigung; `identitaet` zuerst; Live erst nach beiden Plätzen | Entscheidung 7; ADR-0002 §16 |
| TR-kern-014 | Kern Z.398, Z.422 | Versuche nach Abbruch | Entscheidung 3, Rückfall |
| TR-schiffe-006 | Schiffe AC-59, AC-60, Z.204 | Höchstzahl 7 000 Ereignisse je Spielsekunde; Überschuss der größten `quelle` nach t + 1, E steigt | Entscheidung 1, Überlauf je Sekunde |
| TR-ereignisse-004 | Ereignisse Z.34, Z.208, AC-25 | Kontrollverläufe sehen dieselben Ereignisse; einzige Ausnahme ist eine Verschiebung durch `ereignisse_je_sekunde_max` | Entscheidung 1, Überlauf je Sekunde |
| TR-zeitraffer-003 | ZR F6; Kern Z.369, Z.458 | `zeitraffer_us` = `lauf_ms` · 1000 geht an den Kern, 0 heißt Überspringen | Entscheidung 1, `EreignisstromPort`; Signatur ADR-0007 Abschnitt 3 |
| TR-nachweis-017 | Nachweis Z.508, AC-77; EO Regel 10 | Lesesicht `verdraengt_bei_naechstem_eingriff` für den Hinweis vor dem Bestätigen | Entscheidung 3, Zwischenstände |
| TR-nachweis (Z.250, Z.252, AC-55) | Nachweis | Ergebnis beim Öffnen; ältestes rechnet zuerst | Nachweis-Vorlauf; Zwischenstände |
| TR-prognose (Erstanzeige, Laufzeit) | Prognose AC-47, Z.282 | Erstanzeige 100 ms | Rangfolge in Live |
| TR-ki (Z.284, AC-45) | KI-Reederei | Befund-Schwelle | Ereignisgrenze |

## Performance Implications

- **CPU (Wanduhr Hauptthread):**
  - Nachholen 48 h gemessen 414 ms (nur Kern, Spike 2).
  - Sechs Kontrollverläufe hochgerechnet ≈ 2 525 ms je 48 h; Grundlage ist die Annahme aus dem Cross-Review D5, nicht gemessen.
  - Nachweis-Vorlauf höchstens `nachweis_vorlauf_us` je Öffnen.
- **Speicher:** rund 6,6 MB Zustandskopien, mit Faktor 4 rund 26 MB.
- **Ladezeit:** Live kommt um höchstens `nachweis_vorlauf_us` später.
- **Messung:** D5-Rechenzeit, Dauerlast und Prognose-Laufzeit an Prüfpunkt A laut `production/estimates/pruefpunkt-a-messliste.md`.

## Migration Plan

Kein bestehender Code. Die Spike-Prototypen werden nicht übernommen, nur ihre Erkenntnisse.

## Validation Criteria

- Golden-Run Chrome/Safari bitgleich mit allen Fachsystemen.
- AC-Vorschlag „Vorlauf“: Bei Abwesenheit 48 h mit 2 fälligen Fenstern und 6 Kontrollverläufen sind alle Ergebnisse beim Übergang nach Live fertig, wenn ihre Summe unter `nachweis_vorlauf_us` liegt. Live wird höchstens `nachweis_vorlauf_us` + ein Bild später erreicht als ohne Vorlauf.
- AC-Vorschlag „Anteil“: Bei laufender Prognose und offenem Kontrollauftrag erhält der Kontrollverlauf nach der Erstanzeige in jedem Fenster von 60 Bildern mindestens `kontroll_anteil_min` des Restbudgets.
- AC-Vorschlag „Drosselung“: Bei `gedrosselt` rechnet kein Kontrollverlauf, und der Versuchszähler bleibt unverändert.
- AC-Vorschlag „Invariante“: Eine Klasse-B-Datei mit 3 + 3 wird abgelehnt; es gelten 3 + 2, und ein Protokolleintrag entsteht (ADR-0004).
- Überlauf je Sekunde: Kern AC-06 und Schiffe AC-60 bestehen (Verschiebung nach t + 1, E steigt je Verschiebung um 1).
- AC-Vorschlag „Fork-Isolation“: 1 000 Kommandos in einem Fork ändern Prüfsumme, Journal und Ereignisstrom des Hauptverlaufs nicht.
- Messung A erfüllt: D5 ≤ `nachweis_vorlauf_us` für den typischen Fall; sonst werden die Werte angepasst, bevor Accepted gesetzt wird.

## Related Decisions

- `docs/architecture/architecture.md`
- ADR-0002 Spielstand und Speicher-Port; ADR-0003 Host; ADR-0004 Regeldaten; ADR-0005 Modulvertrag; ADR-0006 Prognose- und Nachweis-Pipeline; ADR-0007 Darstellung; ADR-0008 Tests
- `production/gate-checks/gate-check-technical-setup-2026-11-23.md`
- `design/gdd/gdd-cross-review-2026-11-21.md` (S1-c, S2-a, S2-b, A9, A15, D5)
- `production/estimates/pruefpunkt-a-messliste.md`

**Nachtrag vom 2026-12-13, freigegeben vom Nutzer am 2026-12-14 (Abweichung des Codes, Stories simulationskern/049 und 051).** Der Kern übernimmt das Laden über `Kern.laden_starten(stand_quelle: Callable)`, das einen kerneigenen `LadeStand` (`src/kern/lade_stand.gd`: Abschnitte, Kopf, Log, Journal-Einträge) liefert; die Angleichung an `PlatzFormat.Abschnitt` folgt bei spielstand/030. Warteschlange, Besitz, Zufall und E sind noch nicht im `LadeStand` (nur das vorläufige Callable `termine`). Klasse-B-Werte erreichen den Kern über `Kern.klasse_b_uebernehmen(klasse_b: Dictionary)` (liest `journal_frist_ms` selbst) und die Setter `nachhol_sicherung_setzen` und `ereignisse_je_sekunde_setzen`. Eine Gründung gilt als neuer Kern und verlässt auch „Sichern hängt“ (`KernZustand.zur_gruendung`); das GDD (Zustandstabelle, Edge Case „Bestätigung ausbleibt“) nennt dort nur Neuladen. Offen: Freigabe dieser Schnittstellen und Anpassung des GDD.

