# ADR-0002: Spielstand und Speicher-Port

## Status

Accepted (2026-12-11)

> **Freigabe:** Der Nutzer hat am 2026-12-11 alle acht ADRs der ersten Runde gemeinsam freigegeben (gemeinsam wegen der gegenseitigen Typabhängigkeiten, Architektur-Review 2026-12-11, Befund I7). Vorher wurden die blockierenden Befunde I1 bis I5 und R1 behoben (Commits 24e22d57 und 10790f2c).
>
> **Klausel „WebKit-Rollback-Test“ als Risikoannahme (Entscheidung des Nutzers 2026-12-10):** Ob WebKit eine abgebrochene IndexedDB-Transaktion vollständig zurückrollt (W3C IndexedDB 3.0, §2.7.1), ist NOT SOURCEABLE. Der Nutzer nimmt dieses Risiko an. Als Absicherung gelten das Journal, die zwei Plätze im Wechsel und die Datenprüfsumme je Platz. Der Abbruchtest am iPhone (Abschnitt „Validation Criteria“) bleibt geplant; scheitert er, wird diese ADR erneut geöffnet.
>
> **Wer den Status ändern darf:** der Nutzer, oder `technical-director` auf ausdrückliche Bestätigung des Nutzers. Kein anderer Agent und kein Skill allein.

## Date

2026-11-23

## Last Verified

2026-12-24 — Nachträge „Gründungssekunde“ (§7) und „Besuchsgrenzen nach dem Vorlauf“ (§15; neuer Einstieg): Das Format ändert sich nicht. Status bleibt Accepted; Nachtrag vom Nutzer freigegeben am 2026-12-24 („Ja“). Davor: 2026-12-23 — Nachtrag „Versuchsmarke je Auftrag“ (§9, Key Interfaces; Wortlaut in ADR-0015 Lücke 4, Regeln 3 und 4): Der Eintrag `kontroll_versuch` in `klein` trägt eine Liste mit einem Satz je Auftrag statt nur den zuletzt begonnenen Versuch. Platzformat, Schlüssel und Transaktionen bleiben gleich; ein alter Eintrag mit 24 Byte ist eine Liste mit einem Satz und braucht keine Migration. Der Code folgt in einem eigenen Commit. Status bleibt Accepted; Nachtrag vom Nutzer freigegeben am 2026-12-23 („ja, alle 5“).

2026-12-22 — Nachtrag Gründungszeit im Kopf (§7, Formatversion 2; Anlass: Export und Vergleich zeigten „20809 Tage“ statt des Alters der Welt). Status bleibt Accepted; Nachtrag vom Nutzer freigegeben am 2026-12-22.

2026-12-22 — Nachtrag „Besuchssatz der Gründung im Gründungsplatz“ (§15; Anlass: Befund aus messung/007 AC-26, der Besuch der Gründung ging verloren, wenn der Tab vor dem nächsten Sicherungspunkt schloss): `neue_welt_wert()` der Test-Messung trägt nach dem Weltwechsel den ersten Besuchssatz der neuen Welt; beim Übergang nach Live entsteht kein zweiter. Status bleibt Accepted; Nachtrag vom Nutzer freigegeben am 2026-12-22 („1-7: Ja“).

2026-12-22 — Nachtrag „Import-Marke und Neuladen nach dem Ersetzen“ (§19; Anlass: Test-Messung Regel 3 und AC-27, Story messung/007; Entscheidungsvorlage der Messung-Session vom 2026-12-22, Variante A und Weg 1): Marke `import_geladen` im Store `journal`, Merkmal `LadeErgebnis.import_geladen` bei L1, Neuladen über eine Neulade-Callable des Hosts, Import-Weg im Produkt (§9 Schritte 2 und 3, §13, §18, Key Interfaces). Klarstellung in ADR-0009 §5. Status bleibt Accepted; Nachtrag vom Nutzer freigegeben am 2026-12-22 („1-7: Ja“).

2026-12-20 — Nachtrag ADR-0015 (Lücke 4, Option 4a): Zwischenstand-Datensätze `zwischenstand/<t_z>` im Store `plaetze`, Marke `kontroll_versuch` in `klein`, Abschnitt `fenster` Version 3 mit Eintrag `kontrolle`, Ergänzungen an `SpeicherPort` und `LadeStand` (§8, §9, Key Interfaces). Der Nachtrag „Kontrollverwaltung beim Laden“ (TD 2026-12-14) ist für Aufträge mit gesichertem Zwischenstand durch ADR-0015 ersetzt. Status bleibt Accepted; Nachtrag vom Nutzer freigegeben am 2026-12-20 („Ja, 4a und 3c“).

2026-12-16 — Nachtrag Abschnitt `fenster` Version 2 und Marke im Journal (§8, §9 Schritte 7 und 11; Befund B11 und B11-F, simulationskern/story-067; Variante A der Nutzerfrage, in `production/sprints/sprint-021-td-fensterzustand.md` §4 als Variante B2 geführt): Der Abschnitt `fenster` gehört dem Kern, zählt nicht zur Prüfsumme und trägt ab Version 2 `{kern: [t_z, max_s, letzter_eingriff_s, t_ende], nachweis: …}`; die Migration 1 → 2 packt den alten Wert nur ein. Unabhängig davon und immer geltend wertet Schritt 11 die Journal-Marke `zwischenstand_hier` aus, und `Fenster.oeffnen` folgt erst nach der Wiedergabe. Status bleibt Accepted; vom Nutzer freigegeben am 2026-12-16.

2026-12-14 — Nachtrag Auftrags-ID unter 0 (Sprint 17 V3, Entscheidung TD 2026-12-14, Key Interfaces `SpeicherPort`): Liefert `platz_schreiben`, `journal_anhaengen` oder `welt_anlegen` eine ID unter 0, hat der Speicher den Auftrag nicht angenommen; der Kern behandelt das sofort wie die Antwort `gescheitert`, es folgt kein Signal. Die Produktions-Brücke `SpeicherBruecke` hat keinen `FehlerPort` (E steht in der Prüfsumme, Speicherausfall ist kein Simulationszustand) und protokolliert jeden solchen Pfad an eine Diagnose-Senke. Umsetzung: fracht/story-026 AC-B5 (Sprint 17, S17-01b). Status bleibt Accepted; **vom Nutzer freigegeben am 2026-12-14**.

2026-12-14 — Nachtrag Welt-Seed und Zufallszustand im Abschnitt `kern` (§6; Abweichung des Codes, Commits d2efda98 und 08a6725c, simulationskern/story-054 Teile A und D): `KernAbschnitt.VERSION` ist 3; Welt-Seed nur in der Platz-Sicht, die Indexliste des Zufallszustands ab der Umsetzung von simulationskern/story-055 AC-B7 auch in der Prüfsummen-Sicht (Entscheidung TD 2026-12-14); beim Laden behält der Kern seine `KontrollVerwaltung` nur, wenn er genau den laufenden Stand neu lädt (simulationskern/story-055 AC-B6). Status bleibt Accepted; vom Nutzer freigegeben am 2026-12-14.

2026-12-14 — Nachtrag Log-Grenzen im Abschnitt `kern` (§6, Review spielstand/story-046): `log_ende` und `log_beginn` stehen im Abschnitt `kern` des Platzes, damit sie einen leeren Abschnitt `log` überstehen; `log_beginn` bleibt VORLÄUFIG bis zur GDD-Formel. Umsetzung spielstand/story-047 (AC-B1, AC-B2, AC-B7). Status bleibt Accepted; Nachtrag freigegeben vom Nutzer am 2026-12-14.

2026-12-13 — Nachtrag Export (§13): Kopf `LWEX` 44 Byte, Rohexport `LWRO`, Herkunft von Log-Ende und Generation. Status bleibt Accepted; Nachtrag vom Nutzer freigegeben am 2026-12-13.

2026-12-13 — Nachtrag Formatversionen (§7): altes Format ohne Sicherungszeit = Formatversion 0, neuere Version ergibt „Bitte aktualisieren“ auch neben gültigem älterem Platz. Status bleibt Accepted; Nachtrag vom Nutzer freigegeben am 2026-12-13.

2026-12-13 — Nachtrag V8 (Entscheidung zum offenen Punkt aus V5): `SpeicherAdapter` erhält `@abstract func oeffnen(auftrag_id: int) -> void`, asynchron mit Ergebnis über `fertig` wie die übrigen Aufträge; `&"ok"` oder `&"gescheitert"`, die Brückenantwort `keine_datenbank` wird auf `&"gescheitert"` abgebildet (Key Interfaces). Abweichung vom Code: `FakeAdapter.oeffnen()` ist heute synchron und liefert `bool`; spielstand/story-027 stellt ihn mit dem IdbAdapter um. Status bleibt Accepted; Nachtrag vom Nutzer freigegeben am 2026-12-13.

2026-12-13 — Nachtrag V5 nach Sprint 4 (Klarstellung nach Code und Belegen, keine neue Entscheidung): Byte-Weg über die Brücke ist Base64 in beiden Richtungen, weil Godot 4.7.2 einen `PackedByteArray` an JS als `undefined` übergibt (§5, Beleg `production/qa/evidence/spielstand-pruefbruecke-puffer.md`); Wächter gegen leere Puffer bei `Marshalls.raw_to_base64` (§5, Implementation Guidelines); 16-Byte-Journal-Schlüssel auf Chromium und iPhone (iOS 27.2.1) belegt (§2, Beleg `production/qa/evidence/spielstand-pruefbruecke-schluessel.md`); Brücken-Skript `idb_bruecke.js` mit `window.LWBruecke`, Antwortformat, Laden zur Laufzeit aus `res://` und Export-Filter `src/*.js` (§1, §3, Beleg `production/qa/evidence/spielstand-bruecke-oeffnen.md`); Antwortformat von `lesen_alle` und Ergebniswert `speicher_voll` im `SpeicherAdapter` (Key Interfaces); Datenprüfsumme nach `src/spielstand/daten_pruefsumme.gd` (§7). Engine Compatibility „Verification Required“, Risks und Validation Criteria an den Stand angeglichen. Status bleibt Accepted; Nachtrag vom Nutzer freigegeben am 2026-12-13.

2026-12-12 — Befund K1 entschieden: Journal und Log kodieren die Kommandoart als Namen, nicht als Nummer (§3 Journal, Abschnitt Kommando-Format). Ergänzung ohne Änderung einer bestehenden Entscheidung. Status bleibt Accepted.

2026-12-12, Bereinigung nach dem Control Manifest (Wortlaut, ohne Änderung einer Entscheidung): Engine Compatibility, Ordering Note, Risks und Testskizze nennen den Abbruchtest nicht mehr „Bedingung für Accepted“, sondern als Klausel „WebKit-Rollback-Test“ wie im Status. Status bleibt Accepted.

2026-12-11, zweiter Nachtrag, **vom Nutzer freigegeben am 2026-12-15** (Befund R1 b aus dem Re-Review in `docs/architecture/architecture-review-2026-12-11.md`, Abschnitt „Nachtrag: Re-Review der Korrekturen“: `LadeErgebnis` trägt `zuletzt_aktiv` und `zielzeit` aus dem Store `klein`, §9 Schritt 3 liest sie, Key Interfaces; damit erfährt der Nachweis die bestätigte Zielzeit auch nach dem Laden, ADR-0001 Entscheidung 3; Status bleibt Proposed); davor 2026-12-11, Nachtrag (Befund I4 aus `docs/architecture/architecture-review-2026-12-11.md`: Nach der Gründung erhält jede `EigenabschnittQuelle` den Wert der neuen Welt über `laden`, vor dem Signal `welt_angelegt`, §15, §16 Schritt 4, Key Interfaces; Status bleibt Proposed); davor 2026-12-11 (offene Punkte vor Accepted geschlossen: Schnittstelle der eigenen Abschnitte `einstieg`, `logbuch`, `messung` über `EigenabschnittQuelle`, §15; Gründungsweg `welt_anlegen` im `SpeicherPort`, §16, TR-identitaet-007; gescheitertes Beanspruchen bei geöffneter Datenbank als L10 ohne Speicher für die ganze Sitzung, §17; Träger der Meldung „Einträge fehlen“ als Marke `ersetzen_offen` im Store `journal`, §18, I2; Key Interfaces, Risks, GDD Requirements Addressed und GDD-Folge-Änderungen nachgezogen; Entwurf `technical-director`, Freigabe durch den Nutzer offen); davor 2026-12-10 (Uhrweg I1, Weg a: Spielstand erhält `HostUhr` über `UhrPort`, §1, §7, Key Interfaces; Entscheidung des Nutzers 2026-12-10); davor 2026-12-09 (Nachzug Spielstand Regel 4: Feld Sicherungszeit im Kopf `LWSS` nach der Spielzeit, elf int64-Felder, 92 Byte, in Abschnitten 5 und 7; Entscheidung des Nutzers 2026-12-09); davor 2026-12-06 (Ergänzungen aus dem Architektur-Review: fehlende IndexedDB, fehlender Abschnitt, zu neue Abschnittsversion); davor 2026-11-23

## Decision Makers

technical-director (Agent, Entwurf); Nutzer entscheidet über Accepted.

## Summary

Der Spielstand muss Kommandos so sichern, dass ein bestätigtes Kommando einen sofort geschlossenen Safari-Tab übersteht, und den Zustand bytegleich, versioniert und ohne Bitverlust bei int64 ablegen. Entschieden wird eine eigene IndexedDB über `JavaScriptBridge` mit den Stores `klein`, `journal` und `plaetze`, zwei Plätzen im Wechsel, Append-Journal, Generations-Wächter in derselben Transaktion, dem Binärformat `LWSS` und dem Export `LWEX`; der Spielstand implementiert den `SpeicherPort` des Kerns, und headless tritt ein Fake-Speicher an die Stelle der Datenbank.

## Engine Compatibility

| Field | Value |
|-------|-------|
| **Engine** | Godot 4.7.2 (`.godot-sdk/`, Web-Export, `thread_support=false`) |
| **Domain** | Core (Speicher, Plattform-Brücke Web) |
| **Layer** | Foundation |
| **Knowledge Risk** | HIGH. Web-Export und `JavaScriptBridge` sind laut `architecture.md` HOCH; GDScript 4.5 bis 4.7 ist HOCH. |
| **References Consulted** | `docs/engine-reference/godot/VERSION.md`, `docs/engine-reference/godot/modules/web-export.md`, `docs/engine-reference/godot/breaking-changes.md`, `docs/engine-reference/godot/current-best-practices.md`, `prototypes/simulationskern-spike3-2026-11-09/SPIKE-NOTE.md`, `prototypes/simulationskern-spike-2026-11-09/SPIKE-NOTE.md` |
| **Post-Cutoff APIs Used** | `@abstract` (4.5) für `SpeicherPort` und `SpeicherAdapter`; typisierte Rückgaben bei Überschreibungen mit explizitem `return` (4.7). `JavaScriptBridge`, `HashingContext` und `Marshalls` sind älter, ihr Web-Verhalten ist aber nur teilweise belegt. |
| **Verification Required** | (1) Rollback abgebrochener Transaktionen in WebKit (Abbruchtest am iPhone; seit Accepted als Risiko angenommen, Klausel „WebKit-Rollback-Test“ im Status; scheitert er, wird diese ADR erneut geöffnet). (2) Übergabe eines `PackedByteArray` von GDScript an JavaScript; belegt ist nur die Richtung JS → GDScript (`js_buffer_to_packed_byte_array`). (3) Binäre IndexedDB-Schlüssel (ArrayBuffer) und `DataView.getBigInt64` in Safari 27.2. (4) Base64-Auffüllung von `Marshalls.raw_to_base64` (Spielstand AC-11). (5) Laden des Brücken-Skripts aus `res://` im Export. **Stand (Nachtrag 2026-12-13):** (2) entschieden: Ein `PackedByteArray` kommt in JS als `undefined` an, auf Chromium und iPhone (iOS 27.2.1); es gilt Base64 (§5, `production/qa/evidence/spielstand-pruefbruecke-puffer.md`). (3), (4) und (5) bestanden auf Chromium und iPhone (iOS 27.2.1): 16-Byte-Schlüssel in numerischer Ordnung mit Text-Schlüsseln davor, `getBigInt64` bis 2^63−1, Base64-Längen 0, 4, 4, 4, 8, 1336 für n = 0, 1, 2, 3, 4, 1000, Laden zur Laufzeit über `FileAccess.get_file_as_string("res://…")` und `JavaScriptBridge.eval` (`production/qa/evidence/spielstand-pruefbruecke-schluessel.md`). Offen bleibt (1). |

> **Note**: Knowledge Risk ist HIGH. Bei einem Engine-Upgrade ist diese ADR neu zu prüfen; bei Abweichung wird sie Superseded und neu geschrieben.

## ADR Dependencies

| Field | Value |
|-------|-------|
| **Depends On** | ADR-0001 (Simulationskern; definiert `SpeicherPort`, Journal-Pflicht und Zustände, Datei `docs/architecture/adr-0001-simulationskern.md`, Proposed). ADR-0004 (Regeldaten, Weltdaten und Datenformat; der Regeldaten-Lader läuft vor dem Laden des Spielstands und liefert `hat_kennung`, Proposed). |
| **Enables** | ADR-0005 (Modulvertrag: Abschnitt, Version, Migrationen und Post-Load-Haken je Fachsystem), ADR-0006 (Persistenz von Zwischenständen und Kontrollaufträgen in `verwaltung`), ADR-0008 (Fake-Speicher als Testmittel) |
| **Blocks** | Epic Spielstand; jede Story, die Spielerkommandos annimmt (Journal-Pflicht aus Kern Regel 11); Export und Import im Einstieg |
| **Ordering Note** | ADR-0004 hängt nur von ADR-0001 ab, nicht von dieser ADR; so entsteht kein Kreis. Seit Accepted (2026-12-11) sind die zugehörigen Stories nicht mehr blockiert; der Abbruchtest bleibt als Klausel „WebKit-Rollback-Test“ offen. |

## Context

### Problem Statement

Säule 4 verlangt, dass Abwesenheit nie Substanz kostet. Der Kern nimmt ein Spielerkommando erst an, wenn sein Journal-Eintrag bestätigt ist (Kern Regel 11 und 26). Im Web gibt es nur einen Hauptthread, und das Verlassen der Seite liefert auf dem iPhone kein verlässliches Signal (Spike 3: 0 von 68 Schreibvorgängen bei `pagehide`, 8 von 74 bei `visibilitychange`). Der Speicherweg, das Format und die Ladereihenfolge müssen vor dem Bau des Spielstands feststehen, weil jedes Fachsystem seinen Abschnitt und seine Migrationen danach baut.

### Current State

Es gibt keinen Produktionscode. Spike 3 hat zwei Wege verglichen: `user://` mit `FileAccess` (Weg A) und IndexedDB direkt über `JavaScriptBridge` (Weg B). Nur Weg B liefert mit `oncomplete` eine Bestätigung; AC-53 bestand mit 10 von 10, im Mittel 2,44 ms bis `oncomplete`. Spike 1 belegt, dass Godots JSON jede Zahl als Float liest. Die Brücke des Spikes hat nur kleine Marken und Zeitstempel übertragen, keine Byteblöcke.

### Constraints

- Single-Thread-Web: Kodieren, Prüfsumme und Brückenaufrufe laufen im Hauptthread am Ereignisrand (ADR-0001).
- Safari auf dem iPhone ist das Referenzgerät; HTTPS ist Pflicht; Tab und Home-Screen-App haben getrennte Speicher.
- Der Kern darf `JavaScriptBridge`, `OS` und `Time` nicht kennen (ADR-0001, Entscheidung 1).
- int64-Werte bis 2^63−1 kommen im Zustand vor (Wirtschaft, Kern-Zähler) und dürfen nie eine JS-Zahl (53 Bit Mantisse) durchlaufen.
- Keine Threads, kein `SharedArrayBuffer`; `freeze` und `resume` kommen unter iOS nicht an.
- Ladezeit-Budget aus `project.yaml`: `load_cached_ms` 1000 und `load_first_ms` 3000. Der Spielstand hat daran einen Anteil, der noch nicht gemessen ist.

### Requirements

- Bestätigung eines Schreibens erst bei `oncomplete` der Transaktion (Spielstand Regel 3).
- Generations-Wächter gegen einen zweiten Tab; Prüfung und Schreiben in derselben Transaktion (Kern Regel 26, Spielstand Regel 3).
- Bytegleicher Block für denselben Zustand auf jedem Gerät, ohne Bitverlust über 2^53 (Spielstand Regel 5).
- Versionierte Abschnitte je System mit Migration beim Laden; ein scheiternder Abschnitt lässt das ganze Laden scheitern (Spielstand Regel 12).
- Export und Import als portabler Block, unabhängig von Regeldaten und laufendem Kern (Spielstand Regeln 15 bis 17).
- Gleiche Schnittstelle headless und in Tests über einen steuerbaren Fake-Speicher (Spielstand Regel 2, AC-38).

## Decision

### 1. Schichten und Ports

Der Kern definiert den Port `SpeicherPort` (ADR-0001). Der Spielstand unter `src/spielstand/` implementiert ihn. Er enthält Schema, Kodierung, Platzwahl, Journal-Logik, Migrationsablauf sowie Export und Import. Den rohen Speicher spricht er über eine eigene Schnittstelle `SpeicherAdapter` an. Diese hat zwei Implementierungen: `IdbAdapter` für den Web-Build und `FakeAdapter` für headless, CI und Tests. Der Host wählt den Adapter über `OS.has_feature("web")` und verdrahtet Spielstand und Kern beim Start.

**Uhr (I1, Entscheidung des Nutzers 2026-12-10).** Der Host injiziert dieselbe `HostUhr` (`UhrPort`, ADR-0001 und ADR-0003 §3), die auch der Kern erhält, in den Spielstand. Der Spielstand liest daraus:

- die Sicherungszeit im Kopf `LWSS` (§7); er setzt sie selbst beim Bauen des Platzes, der Kern übergibt sie nicht im `PlatzKopf`;
- die Wanduhr `t_uhr` der Formel `platz_faellig` (Spielstand Regel 7);
- mit dem Zeitzonenversatz, den der Host beim Export übergibt (TR-messung-002), das lokale Datum im Dateinamen des Exports (Spielstand Regel 15).

Die Prüfung „Uhr unplausibel“ bleibt im Kern. Der Spielstand schreibt einen Platz nur auf Verlangen des Kerns, also nach bestandener Prüfung. Beim Ersetzen (Regel 17) übernimmt er die Sicherungszeit aus dem Block. Liegt ein Uhrwert außerhalb 0 bis 2^33−1 (Wertebereich von `t_uhr`, Spielstand Formeln), schreibt der Spielstand 0 („unbekannt“). In Tests ersetzt die Fake-Uhr `U` die `HostUhr`.

Plattformcode liegt nur in `src/spielstand/adapter/idb_adapter.gd` und im Brücken-Skript `src/spielstand/adapter/idb_bruecke.js`. Kein anderes Modul ruft `JavaScriptBridge` für den Spielstand.

**Brücken-Skript (Nachtrag 2026-12-13).** `src/spielstand/adapter/idb_bruecke.js` legt einmalig `window.LWBruecke` an. Stand Spielstand-Story 025 bietet es `antwortAn(cb)` (setzt den Callback für alle Antworten), `oeffnen(auftragId)` (öffnet `otd_spielstand` in Version 1, legt fehlende Stores an und meldet `ok` oder `keine_datenbank`; `onblocked` gilt nicht als Fehler, §17), `schliessen()` (schließt die Verbindung für das Wiederöffnen nach §17) und `beanspruchen(auftragId, ersetzenMarke)` (§4, §18). `schreiben`, `loeschen_bis` und `lesen_alle` folgen in Story 026 nach denselben Regeln. Das Skript enthält nur Übersetzung, keine Platzwahl, Migration oder Prüfsumme. Es wird nicht in die Seite eingebettet: Der Adapter liest es zur Laufzeit mit `FileAccess.get_file_as_string("res://src/spielstand/adapter/idb_bruecke.js")` und führt es einmal mit `JavaScriptBridge.eval` aus. Weil der Export-Filter `all_resources` nur Ressourcen ins Paket nimmt, tragen alle drei Web-Presets in `export_presets.cfg` `include_filter="src/*.js"` (Commit c3f6d4aa). Belege: `production/qa/evidence/spielstand-pruefbruecke-schluessel.md` (Laden aus `res://`, Chromium und iPhone iOS 27.2.1) und `production/qa/evidence/spielstand-bruecke-oeffnen.md` (Öffnen und Beanspruchen, Chromium).

### 2. Eigene IndexedDB mit drei Stores

Die Datenbank heißt `otd_spielstand` und ist von Godots `/userfs` getrennt. Sie hat drei Object Stores:

| Store | Inhalt | Schlüssel |
|---|---|---|
| `klein` | Generationseintrag, `zuletzt_aktiv`, Zielzeit eines endenden Fensters | Text (`generation`, `zuletzt_aktiv`, `zielzeit`) |
| `journal` | Wächterkopie der Generation; Marke `ersetzen_offen` eines laufenden Ersetzens (§18); Journal-Einträge | Wächter: Text `waechter`. Marke: Text `ersetzen_offen`. Einträge: ArrayBuffer aus Log-Index und Generation, je 8 Byte Big Endian |
| `plaetze` | Wächterkopie der Generation; Platz A und Platz B | Text `waechter`, `A`, `B` |

Alle Werte sind ArrayBuffer. Text-Schlüssel ordnet IndexedDB vor allen binären Schlüsseln ein; `waechter` und `ersetzen_offen` liegen daher vor jedem Journal-Eintrag, und das Lesen der Einträge, das Kürzen und der Export überspringen beide Text-Schlüssel. Die Journal-Schlüssel sind binär, damit die Sortierung der Datenbank der Reihenfolge nach Log-Index entspricht, ohne dass ein Log-Index je eine JS-Zahl wird. Big Endian sorgt dafür, dass die byteweise Ordnung der Schlüssel der numerischen Ordnung nicht negativer Werte gleicht.

**Journal-Schlüssel (Nachtrag 2026-12-13).** Ein Journal-Schlüssel ist 16 Byte lang: zuerst der Log-Index, dann die Generation, je 8 Byte Big Endian (`AdapterFormat.journal_schluessel`, `AdapterFormat.JOURNAL_SCHLUESSEL_LAENGE`). Damit ordnet IndexedDB nach Log-Index und bei gleichem Log-Index nach Generation. Der Prüftest Brücke B hat das auf Chromium und auf dem iPhone (iOS 27.2.1, Safari) bestanden: 169 gestreut eingefügte Schlüssel aus 13 Werten bis 2^63−1 kamen numerisch aufsteigend zurück, die Text-Schlüssel `ersetzen_offen` und `waechter` davor (`production/qa/evidence/spielstand-pruefbruecke-schluessel.md`). Im Store `journal` gilt jeder Schlüssel mit 16 Byte als Eintrag und jeder andere als Text-Schlüssel.

Jede Transaktion außer dem Beanspruchen umfasst genau einen Store. So reiht IndexedDB ein Platzschreiben nie vor einen Journal-Eintrag (W3C §2.7.2, Spielstand Regel 2). Jede Lese-Schreib-Transaktion wird mit `durability: 'strict'` geöffnet; fehlt die Option, öffnet die Brücke sie ohne, wie im Spike. (Nachtrag 2026-12-13: Chromium meldet für alle angefragten Lese-Schreib-Transaktionen `durability=strict`; ob Safari die Option meldet, ist nicht geprüft, `production/qa/evidence/spielstand-bruecke-oeffnen.md`.)

### 3. Bestätigung und Callback-Referenzen

Ein Schreiben gilt erst als bestätigt, wenn die Transaktion `oncomplete` meldet. `onerror` und `onabort` gelten als gescheitert. Die Brücke ruft GDScript über Callbacks zurück, die `IdbAdapter` mit `JavaScriptBridge.create_callback` anlegt und als Mitgliedsvariablen hält, solange der Adapter lebt. Jeder Callback hat genau einen Parameter vom Typ `Array`. Jedes Schreiben trägt eine Auftrags-ID, einen Zähler unter 2^31, der als JS-Zahl über die Brücke gehen darf.

**Antwortformat der Brücke (Nachtrag 2026-12-13).** Die Brücke ruft für jeden Auftrag den Callback aus `LWBruecke.antwortAn` mit genau einem Array `[auftragId, ergebnis, datenBase64]` auf. `ergebnis` ist ein Text aus den Ergebniswerten des `SpeicherAdapter` (Key Interfaces) oder beim Öffnen `ok`/`keine_datenbank`. `datenBase64` trägt die Antwortbytes als Base64 (§5) und ist der leere Text, wenn der Auftrag keine Daten liefert oder scheitert. Die Antwort kommt erst bei `oncomplete`; `onabort` meldet `speicher_voll`, wenn der Fehler `QuotaExceededError` heißt, sonst `gescheitert`.

### 4. Wächter: Lesen und Schreiben in derselben Transaktion

Jede Transaktion auf `plaetze` oder `journal` liest zuerst die Wächterkopie ihres Stores; jede Transaktion auf `klein` liest zuerst den Generationseintrag. Der Vergleich und das `put` stehen im Brücken-Skript im `onsuccess` der Leseanfrage, in derselben Transaktion. Es gibt keinen Rundweg nach GDScript zwischen Lesen und Schreiben, weil IndexedDB eine Transaktion festschreibt, sobald keine Anfrage mehr offen ist. Ist der gelesene Wert höher als die eigene Generation, bricht die Brücke die Transaktion mit `abort()` ab, ohne zu schreiben, und meldet `woanders_geoeffnet`. Der Spielstand geht dann nach Gesperrt.

Das Beanspruchen der Generation ist die einzige Transaktion über alle drei Stores. Sie liest den Generationseintrag, erhöht ihn um 1 und schreibt Generationseintrag und beide Wächterkopien.

### 5. int64 über die Brücke nur als Byte-Puffer

Kein int64-Wert geht als JS-Zahl über die Brücke. Das gilt für Generation, Log-Index, Sicherungsnummer, Spielzeit, Sicherungszeit und alle Zustandswerte.

- **GDScript → JS:** ~~Der Adapter übergibt Blöcke als `PackedByteArray`. Ob Godot 4.7.2 ein `PackedByteArray` als Argument eines `JavaScriptObject`-Aufrufs in einen JS-Puffer wandelt, ist nicht belegt. Der Ausweichweg ist Base64-Text; der Prüftest entscheidet vor dem Bau, welcher Weg gilt.~~ **(Nachtrag 2026-12-13, entschieden durch den Prüftest aus „Verification Required“ (2))** Der Adapter übergibt Bytes als Base64-Text (`Marshalls.raw_to_base64`), den die Brücke mit `atob` in ein `Uint8Array` wandelt. Grund: Godot 4.7.2 übergibt einen `PackedByteArray` als Argument eines `JavaScriptObject`-Aufrufs nicht als Puffer; in JS kommt `undefined` an. Der Pufferweg scheiterte auf Chromium und auf dem iPhone (iOS 27.2.1) gleich in Runde 1, der Base64-Weg bestand auf beiden je 100 von 100 Rundwege bytegleich mit 2^62+1 und 2^63−1 (`production/qa/evidence/spielstand-pruefbruecke-puffer.md`). Die Auffüllung von `raw_to_base64` stimmt im Web mit headless überein (Längen 0, 4, 4, 4, 8, 1336 für n = 0, 1, 2, 3, 4, 1000; `production/qa/evidence/spielstand-pruefbruecke-schluessel.md`).
- **Leerer Puffer (Nachtrag 2026-12-13):** `Marshalls.raw_to_base64` mit leerem Puffer liefert zwar `""`, schreibt aber die Engine-Fehlerzeile `ERROR: Condition "ret.is_empty()" is true` (core_bind.cpp:1352). Der Adapter ruft `raw_to_base64` deshalb nie mit einem leeren Puffer auf, sondern übergibt dann direkt den leeren Text (Wächter).
- **JS → GDScript:** ~~Die Brücke liefert `ArrayBuffer` oder `Uint8Array`; der Adapter wandelt sie mit `JavaScriptBridge.js_buffer_to_packed_byte_array`.~~ **(Nachtrag 2026-12-13)** Die Brücke liefert Antwortbytes ebenfalls als Base64-Text im dritten Feld der Antwort (§3); der Adapter dekodiert ihn zu `PackedByteArray`. Der leere Text heißt „keine Daten“; der Adapter dekodiert ihn nicht, sondern liefert einen leeren `PackedByteArray`, weil das Verhalten der Dekodierung bei leerem Text nicht geprüft ist. Damit gilt in beiden Richtungen ein Weg, und der Adapter enthält nur diese Übersetzung.
- **Vergleiche in JS:** Die Brücke vergleicht Generationen mit `DataView.getBigInt64` als BigInt, nie als Number. (Nachtrag 2026-12-13: belegt auf Chromium und iPhone bis 2^63−1, darunter 2^53 und 2^53+1; das Beanspruchen erhöht 2^53+1 genau und scheitert bei 2^63−1 oder einem beschädigten Eintrag, ohne zu schreiben.)

### 6. Zwei Plätze, Journal und Generation

Es gelten Kern Regel 26 und Spielstand Regeln 7 bis 10 ohne Änderung:

- Zwei Plätze werden im Wechsel geschrieben; der Platz mit der niedrigeren Sicherungsnummer wird überschrieben, ein ungültiger zuerst. Höchstens eine Platztransaktion ist offen, auch nach Ablauf von `platz_frist_ms`.
- Journal-Einträge werden angehängt, bevor ein Spielerkommando wirkt. Ein Eintrag trägt Log-Index, Generation, Länge, Datenprüfsumme und das Kommando als Wertbaum; die Kommandoart steht darin als Name (Text, etwa `takt_setzen`), nie als Nummer (2026-12-12, K1). Einträge entfallen erst, wenn beide Plätze sie enthalten und beide bestätigt sind.
- Jeder Platz trägt `journal_basis`. Beim Laden gelten Einträge hinter dem Log-Ende des Platzes mit einer Generation von mindestens `journal_basis`, bei gleichem Log-Index die höhere Generation.
- Jeder Tab beansprucht beim Laden eine eigene Generation (Zweit-Tab-Regel). Der ältere Tab scheitert am Wächter und geht nach Gesperrt mit „woanders geöffnet“.

**Log-Grenzen im Abschnitt `kern` (Nachtrag vom 2026-12-14, freigegeben vom Nutzer am 2026-12-14; Review spielstand/story-046).** Der Kern schreibt `log_ende` und `log_beginn` als Einträge in den Abschnitt `kern` des Platzes, nicht nur implizit über den Abschnitt `log`. Grund: Ein leerer Abschnitt `log` ist nach Spielstand Regel 14 der Normalfall, sobald `log_beginn` der GDD-Formel folgt; `LogAbschnittLeser` kann `log_ende` daraus nicht ableiten, `LadeStand.log_ende` bliebe 0, und `JournalWiedergabe.auswaehlen` würde Einträge unter dem echten Log-Ende doppelt einspielen, weil sie dann nur noch nach `journal_basis` filtert. Beim Laden liest `lade_stand_bauen` beide Werte aus dem Abschnitt `kern`; der Abschnitt `log` trägt nur noch die Kommandos von `log_beginn` bis `log_ende`. `log_beginn` ist VORLÄUFIG der Index des ersten geschriebenen Eintrags, bis der Kern die Startindizes der Zwischenstände und offenen Aufträge schreibt und die Formel `min(log_ende, min(z.log_start), min(a.log_start))` (Regel 14) gilt. Die Änderung am Abschnitt `kern` erhöht dessen Abschnittsversion nach §8. Umsetzung: spielstand/story-047 (AC-B1, AC-B2, AC-B7; B2 vor oder mit B1).

**Welt-Seed und Zufallszustand im Abschnitt `kern` (Nachtrag vom 2026-12-14, vom Nutzer freigegeben am 2026-12-14; Abweichung des Codes, Commits d2efda98 und 08a6725c, simulationskern/story-054 Teile A und D).** §6 und Spielstand Regeln 7 bis 10 nennen Seed und Zufall nicht; der Code hat sie nach Empfehlung in den Abschnitt `kern` gelegt.

- **Inhalt.** Die Gründung setzt den Welt-Seed (0 bis 2^32 − 1) und startet den Zufallszustand neu (`kern.gd`, Seed aus `Gruendung.welt_seed()`; Gründungsablauf §16). Der Kern schreibt beide als eine Liste `[welt_seed, quelle, ereignisart, letzter_index, …]` (`ZufallZustand.als_liste`) in den Abschnitt `kern`, vor den Log-Grenzen (`KernAbschnitt.schreiben`). Beim Laden übernimmt `KernAbschnitt.lesen` beide in den `LadeStand`, der Kern danach in `_auf_laden_bereit`. Ein Seed außerhalb des Bereichs oder eine unlesbare Liste lässt das Lesen des Abschnitts scheitern und damit das Laden (§8).
- **Seed nur im Platz, Zufall auch in der Prüfsumme (geändert durch Entscheidung TD 2026-12-14, simulationskern/story-055 AC-B7; Umsetzung offen).** Der Welt-Seed steht nur in der Platz-Sicht, wie die Log-Grenzen: Er ist Eingabe wie das Log, und im Prognose-Fork wäre der wirksame Seed der Ersatz-Seed. Die Indexliste des Zufallszustands (`ZufallZustand.als_liste()`) geht dagegen in die Prüfsumme ein, weil sie nach Kern Regel 26 aus Startzustand, Seed, Log und Regeldaten folgt und keine Verwaltungsangabe ist. Ort in der Wortfolge: in `Kern.abschnitte_schreiben(false)` im Abschnitt `kern` an der Stelle der Zufalls-Liste der Platz-Sicht, ohne führenden Seed; in `KernFork.zustand_pruefsumme` als eigener Schreiber direkt nach dem Besitz, vor den Fachsystemen. Das Speicherformat bleibt gleich, `KernAbschnitt.VERSION` bleibt 3; alle Prüfsummen ändern sich einmal, Golden-Run-Referenzen sind danach neu zu erzeugen. Die Prüfsumme über die Fachsystem-Abschnitte für das Behalten der Kontrollverwaltung (unten) ist nicht betroffen. Bis zur Umsetzung gilt im Code noch: Die Prüfsummen-Sicht lässt Seed und Zufall weg, ein abweichender Zufallszustand zeigt sich erst in den Prüfsummen der Zustände, die er danach erzeugt. Ein Verlauf für Fork und Kontrollverlauf erhält Seed und Zufall aus dem laufenden Kern (`Kern._verlauf_bauen`), nicht aus dem Platz.
- **Version 3.** `KernAbschnitt.VERSION` ist 3 (vorher 2). Version 3 bündelt zwei Änderungen: die Zufalls-Liste (d2efda98, AC-B13) und eine Prüfsumme, die nicht mehr an `log_beginn` und `log_ende` hängt (08a6725c, AC-B17). Weil das Versionswort in die Prüfsumme eingeht, ändert der Sprung die Prüfsumme jedes Abschnitts `kern`; Golden-Run- und Prüfsummen-Referenzen sind mit diesem Stand neu zu erzeugen.
- **Ältere Plätze.** Für `kern` gibt es keinen Migrationsschritt 2 → 3 nach §8. Ein Abschnitt der Version 1 oder 2 wird toleriert: Fehlt die Liste, gilt `welt_seed` −1 und `zufall` null; der Kern behält dann seinen aktuellen Seed und startet einen neuen `ZufallZustand` (`kern.gd`, `_auf_laden_bereit`). Das weicht von §8 ab, der eine Migrationskette verlangt. Es ist tragbar, solange Plätze älterer Versionen nur aus Builds ohne Zufall im Kern stammen; vor dem ersten Release, das Plätze von Spielern trägt, ersetzt ein Migrationsschritt 2 → 3 den toleranten Leser.
- **Kontrollverwaltung beim Laden (08a6725c, Bezug §9 Schritt 7; eingeschränkt durch Entscheidung TD 2026-12-14, simulationskern/story-055 AC-B6).** Der Kern behält seine `KontrollVerwaltung` (`Kern._verwaltung_behalten`) nur, wenn er genau den Stand neu lädt, auf dem er läuft: gleiche `regeldaten_version`, gleiche Spielzeit, gleiches `log_ende` und gleiche Prüfsumme wie der laufende Zustand. Nur dann sind ihre Zwischenstände Forks derselben Zeitlinie und ihre `log_starts` Indizes desselben Logs. Sonst baut er eine neue, leere Verwaltung, ruft `zuruecksetzen(fensterdaten)` auch mit `null` und meldet die Aufträge der alten Verwaltung nicht einzeln, weil sie zur alten Zeitlinie gehören. Aufträge, die nur in den Fensterdaten des Nachweises stehen und in der Verwaltung keinen Zwischenstand haben, meldet der Kern als `kontrolle_nicht_ermittelt` mit `&"zwischenstand_fehlt"` (AC-B15). Bei geänderter Version gilt §9 Schritt 7 unverändert: neue, leere Verwaltung, `zuruecksetzen` und `&"regeldaten_geaendert"` je verworfenem Auftrag.
  - **Ersetzt durch ADR-0015 (Nachtrag 2026-12-20):** „Sonst baut er eine neue, leere Verwaltung“ und die Meldung `zwischenstand_fehlt` für Aufträge aus den Fensterdaten gelten nicht mehr allgemein. Der Kern baut die neue Verwaltung aus `fenster.kontrolle` und den Zwischenstand-Datensätzen; `zwischenstand_fehlt` gilt nur bei fehlendem, beschädigtem oder abweichendem Datensatz, bei `log_beginn` über dem `eingriff_log_index`, bei verdrängten Zwischenständen und bei Plätzen der Version 2. Das Behalten der laufenden Verwaltung beim Neuladen desselben Standes bleibt. Status bleibt Accepted; Nachtrag vom Nutzer freigegeben am 2026-12-20 („Ja, 4a und 3c“).
- **Überholter Wortlaut.** Der Code-Kommentar „Der Kern hält keinen eigenen Zufallszustand (Story spielstand/030)“ ist in `src/kern/kern_abschnitt.gd` schon ersetzt; Stories, die ihn zitieren, sind mit der Freigabe dieses Nachtrags überholt.
- **Offen (übertragen nach simulationskern/story-055 AC-B2).** Der erste Platz einer neuen Welt trägt den Abschnitt `kern` mit Seed und Zufall noch nicht (`GruendungAblauf.kern_hilfen_setzen`, Haken `kern_werte`, ungebunden; §16). Bis dahin zieht ein Laden direkt nach der Gründung einen neuen Zufall statt denselben wie der ununterbrochene Lauf. Lade- und Spielstand-Weg (`Kern._auf_laden_bereit`, `Spielstand._kern_uebernehmen`) haben noch keinen eigenen Test.

### 7. Binärformat `LWSS`

Das Format folgt Spielstand Regeln 4 bis 6:

- Kopf: Kennung `LWSS` (4 Byte), dann zwölf int64-Felder in 8 Byte Little Endian: Formatversion, Schema-Version, Regeldaten-Version, Generation, `journal_basis`, Sicherungsnummer, Spielzeit, Sicherungszeit, Gründungszeit, Länge, Datenprüfsumme, Anzahl der Abschnitte. Der Kopf ist 100 Byte lang (bis Formatversion 1 elf Felder und 92 Byte). Die Sicherungszeit (Unix-Sekunden aus dem `UhrPort` des Spielstands, §1; beim Ersetzen aus dem Block übernommen) dient nur dem Vergleich beim Import; ein Platz älterer Formatversion ohne dieses Feld erhält bei der Formatmigration 0 (Spielstand Regeln 4, 16 und 17, Entscheidung des Nutzers 2026-12-09).
- Abschnitte aufsteigend nach Schlüssel in UTF-8-Byte-Reihenfolge, jeder mit Schlüssel, Version, Länge und Inhalt.
- Wertbaum aus fünf Arten mit Typmarke: 0 Ganzzahl, 1 Text, 2 Bytes, 3 Liste, 4 Tabelle. Tabellen haben nur Ganzzahl- oder nur Text-Schlüssel und sind sortiert. Fließkomma und gemischte Schlüssel lassen das Kodieren scheitern.
- Datenprüfsumme nach Formel `daten_pruefsumme`, mit dem Prüfsummenfeld als Nullen und vorangestelltem Längenwort.
- **Datenprüfsumme im Code (Nachtrag 2026-12-13).** Die Formel liegt in `src/spielstand/daten_pruefsumme.gd` (`DatenPruefsumme`). Das „vorangestellte Längenwort“ sind genau zwei 32-Bit-Wörter mit der Bytelänge, das niederwertige zuerst; danach folgt je vier Byte ein Wort in Little Endian, das letzte mit Nullbytes aufgefüllt. Gerechnet wird mit `Pruefsumme.ueber_woerter`, also ohne zweiten Algorithmus, nur mit Ganzzahlen und mit einem Ergebnis unter 2^62. `DatenPruefsumme.fuer_platz` zählt die 8 Byte des Prüfsummenfelds als Nullen. `PlatzFormat.bauen` (`src/spielstand/platz_format.gd`) baut Kopf und Abschnitte und setzt die Datenprüfsumme zuletzt mit `encode_s64` an `PlatzFormat.OFFSET_PRUEFSUMME` ein. Der Wert ist nicht die Prüfsumme des Simulationszustands, weil er auch `verwaltung`, `messung` und die Kopffelder deckt.
- **Formatversionen (Nachtrag 2026-12-13, Klarstellung nach Code, keine neue Entscheidung).** Das Format ohne Sicherungszeit (zehn int64-Felder, Kopf 84 Byte) trägt die Formatversion 0; die Formatversion 1 (bis zum Nachtrag 2026-12-22 `PlatzFormat.FORMAT_VERSION`) trägt elf Felder (Kopf 92 Byte). `FormatMigration` (`src/spielstand/format_migration.gd`) erkennt Version 0, prüft die alte Datenprüfsumme, fügt die Sicherungszeit 0 ein, setzt die Formatversion auf `PlatzFormat.FORMAT_VERSION`, rechnet Länge und Datenprüfsumme neu und lässt den Rumpf bytegleich; der Block im Store bleibt unverändert. Grund für 0 statt einer Verschiebung des aktuellen Formats: `platz_st.bin` und die Prüfsummen-Referenz bleiben gültig. Jede Version über `FORMAT_VERSION` ergibt „Bitte aktualisieren“ (§9), auch wenn der andere Platz gültig und älter ist; jede negative Version ist ein beschädigter Platz. Status bleibt Accepted; Nachtrag vom Nutzer freigegeben am 2026-12-13.
- **Gründungszeit, Formatversion 2 (Nachtrag 2026-12-22, vom Nutzer freigegeben am 2026-12-22).** Das Feld steht direkt nach der Sicherungszeit und trägt die Spielzeit der Gründung in Unix-Sekunden. Das ist die Gründungssekunde `t_g` (ADR-0001 Entscheidung 7), also um `vorlauf_s` früher als die Bestätigung im Gründungsblatt. (Nachtrag 2026-12-24) Der Kern liefert sie bei der Gründung, danach ändert sie sich nie; beim Ersetzen kommt sie aus dem Block. Sie steht nur im Kopf, zählt also nicht zur Prüfsumme der Simulation und ändert keine Golden-Run-Referenz. Die Anzeige rechnet Spielzeit minus Gründungszeit. `FormatMigration` hebt Version 1 auf 2 und setzt dabei 0; Version 0 läuft über Version 1. Die Formatmigration kennt die Abschnitte nicht, deshalb folgt die Rückrechnung aus Welt-Seed und Ereignisplanung erst nach dem Lesen der Abschnitte, einmal je Laden, solange der Wert 0 ist. Nur ein eindeutiges Ergebnis wird übernommen und mit der nächsten Sicherung geschrieben; sonst bleibt 0, angezeigt als „unbekannt“. Ein Build mit Formatversion 1 lehnt einen Platz der Version 2 mit „Bitte aktualisieren“ ab. Nicht gewählt: nur zurückrechnen (falsch nach geänderten Ereignis-Regeln) und ein Datum statt der Dauer (das Alter der Welt fehlt).

Der Kodierer für den Wertbaum liegt in `src/gemeinsam/wertbaum/`, weil auch der Abdruck der Regeldaten ihn nutzt (ADR-0004). Er hängt von keinem anderen Modul ab. Dieser Pfad ist eine Ergänzung der Tabelle „Module Ownership“ in `architecture.md`.

### 8. Versionierte Abschnitte und Migration

> **Nachtrag 2026-12-20 (ADR-0015):** Der Abschnitt `fenster` hat ab Version 3 zusätzlich den Kern-eigenen Eintrag `kontrolle` (Zwischenstände, Aufträge mit Versuchszähler, Status und Halt, Fensterenden); die Migration 2 → 3 legt ihn leer an. Zwischenstände selbst stehen nicht im Platz, sondern je in einem eigenen, einmal geschriebenen Datensatz im Platzformat ohne Eigenabschnitte. Status bleibt Accepted; Nachtrag vom Nutzer freigegeben am 2026-12-20 („Ja, 4a und 3c“).

Jedes Fachsystem meldet seinen Abschnitt mit Schlüssel, Version und einer Kette von Migrationen `n → n+1` an (Vertrag in ADR-0005). Die Formatversion des Kopfes migriert der Spielstand selbst und vor allen Abschnitten. Migrationen laufen auf einer Kopie des dekodierten Wertbaums. Beide Plätze bleiben bytegleich, bis die erste Sicherung nach dem Laden den älteren überschreibt (Spielstand Regel 13). Eine Migration, die Kennungen der Weltdaten hält, prüft sie über `hat_kennung` aus ADR-0004.

Für jeden Abschnitt prüft der Spielstand beim Laden die Fälle aus Spielstand Regel 12 (geprüft durch Spielstand AC-23):

- **Version kleiner als im Build:** Die Migrationen des Systems laufen Schritt für Schritt bis zur aktuellen Version.
- **Version größer als im Build:** Das Laden scheitert mit „Bitte aktualisieren“. Das gilt für jeden Abschnitt, auch für `messung` (Test-Messung, Edge Cases) und für den Eintrag `prognose` in `verwaltung` (Prognose Regel 13). Ein unbekannter Schlüssel scheitert ebenso. Der Spielstand geht nach „Laden gescheitert“, der Kern bleibt in Laden, und kein System ist teilweise geladen (Kern Edge Cases, Kern AC-46). Nach dem Scheitern schreibt der Spielstand nichts mehr; beide Plätze bleiben bytegleich. Die in Schritt 2 beanspruchte Generation bleibt bestehen, weil das Beanspruchen vor dem Lesen der Plätze liegt. Einstieg zeigt das Ergebnis als L4 (Einstieg Regel 2).
- **Abschnitt `messung`, `einstieg` oder `logbuch` fehlt:** Der Spielstand legt ihn leer an, weil er kein Simulationszustand ist. Was leer heißt, legt das besitzende GDD fest. Fehlt der Eintrag `prognose` in `verwaltung`, wird er ohne Einträge angelegt.
- **Abschnitt eines Fachsystems fehlt:** Das System legt seinen Startzustand nur an, wenn seine Migration das für die gespeicherte Schema-Version ausdrücklich vorsieht; sonst scheitert die Migration und damit das ganze Laden. Ein fehlender Abschnitt ist also kein eigener Ausweg neben der Migrationskette, sondern ein Fall, den die Migration des Systems ausdrücklich abdecken muss. Beispiel mit vorgesehener Migration: Fehlt der Schlüssel `ki`, setzt die Migration den Startzustand (`grundsatz_seit` 0 je KI-Besitzer). Fehlt der Welt auch das KI-Konto, bleibt sie ohne KI; eine KI wird nie nachträglich angelegt (KI-Reederei Regel 11, Edge Cases, AC-43). Beispiel ohne vorgesehene Migration: Ein Platz ohne `identitaet` lädt nicht (Reederei-Identität, Edge Cases).

Die Regel „Scheitert ein einziger Abschnitt, scheitert der ganze Ladevorgang“ gilt unverändert. Ein fehlender Abschnitt mit vorgesehener Migration scheitert nicht, ein fehlender Abschnitt ohne sie scheitert.

**Abschnitt `fenster`, Version 2 (Nachtrag vom 2026-12-16, vom Nutzer freigegeben am 2026-12-16; simulationskern/story-067, Befund B11).** Der Abschnitt `fenster` gehört dem Kern (`Kern.FENSTER_SCHLUESSEL`, `Kern.FENSTER_VERSION`) und zählt nicht zur Prüfsumme (nicht in `Pruefsumme.ZAEHLENDE_ABSCHNITTE`). Ab Version 2 ist er eine Tabelle mit zwei Text-Schlüsseln:

- `kern`: die Liste `[t_z, fenster_max_s, letzter_eingriff_s, t_ende]`, alle Ganzzahlen, `t_ende` −1 ohne festes Ende; ohne offenes Fenster die leere Liste.
- `nachweis`: die Fensterdaten des Nachweises als Wertbaum wie in Version 1 (ADR-0001 Entscheidung 3, Nachtrag 2026-12-16).

Die Migration 1 → 2 (`AbschnittMigration._fenster`) legt `{kern: [], nachweis: <Wert der Version 1>}` an. Sie packt den alten Wert nur ein und leitet nichts ab. Das ist eine echte Kette nach diesem Abschnitt, keine Toleranz. Ein Platz der Version 1 lädt deshalb mit geschlossenem Fenster, wie vor diesem Nachtrag; fehlt der Abschnitt, gilt dasselbe. Eine Version über 2 ergibt „Bitte aktualisieren“. Weil der Abschnitt nicht zählt, ändert der Versionssprung keine Prüfsumme und keine Golden-Run-Referenz. Nicht gewählt wurde der Fensterzustand im Abschnitt `kern` (Version 3 → 4), weil dessen Versionswort in die Prüfsumme eingeht (§6).

Kommandos im Journal und im Log tragen das Format ihres Builds. Die Kommandoart kodieren beide als Namen, nicht als Kommandoart-Nummer aus ADR-0005 Abschnitt 4; die Nummer gilt nur im Ereignisstrom, der nie gespeichert wird (2026-12-12, Befund K1). Ändert ein Build das Format einer Kommandoart, liefert das besitzende System eine Kommando-Migration; den Vertrag dafür legt ADR-0005 fest.

### 9. Feste Ladereihenfolge

> **Nachtrag 2026-12-22 (§19):** Das Beanspruchen in Schritt 2 liest und löscht zusätzlich die Marke `import_geladen`; nach Schritt 3 setzt der Spielstand daraus `LadeErgebnis.import_geladen`. Status bleibt Accepted; vom Nutzer freigegeben am 2026-12-22.

> **Nachtrag 2026-12-20 (ADR-0015):** In Schritt 3 bis 6 liest der Spielstand zusätzlich die Datensätze `zwischenstand/<t_z>` (Datenprüfsumme geprüft) und die Marke `kontroll_versuch` aus `klein` in den `LadeStand` (seit dem Nachtrag 2026-12-23 eine Liste mit einem Satz je Auftrag, ADR-0015 Regel 4). In Schritt 7 baut der Kern die Kontrollverwaltung aus `fenster.kontrolle`; dekodiert wird ein Zwischenstand erst, wenn ein Auftrag seines Fensters fällig ist. In Schritt 11 hat ein durch die Wiedergabe neu angelegter Zwischenstand Vorrang vor einem gleichnamigen Datensatz. Status bleibt Accepted; Nachtrag vom Nutzer freigegeben am 2026-12-20 („Ja, 4a und 3c“).

Der Auftrag nannte die Reihenfolge Regeldaten-Lader → Platzwahl → Journal-Wiedergabe → Migrationen → Wegplan → Kai-Zuweisung → Invarianten. Die Prüfung gegen die GDDs ergibt drei Abweichungen; diese ADR legt deshalb die folgende, GDD-konforme Reihenfolge fest:

| Schritt | Was | Quelle |
|---|---|---|
| 1 | Regeldaten-Lader prüft Klasse A und B gemeinsam (ADR-0004). Bei ungültiger Klasse A: Ende, „Spieldaten beschädigt“, nichts wird geschrieben, auch keine Generation; Export liest nur. | Spielstand Regel 11, Weltdaten Regel 13, AC-22 |
| 2 | Generation beanspruchen (einzige Mehr-Store-Transaktion). Lässt sich die Datenbank nicht öffnen, weil IndexedDB fehlt (privates Fenster, blockierter Speicher), scheitert dieser Schritt: Das Laden endet mit dem Ergebnis „Speichern nicht möglich“ (Einstieg L10, Port-Wert `nicht_verfuegbar`, siehe Key Interfaces). Es wird nichts geschrieben und kein Platz gelesen. Nach dem Dialog öffnet Einstieg das Gründungsblatt wie bei „leer“; die gegründete Welt lebt nur im Arbeitsspeicher, Spielstand schreibt keine Plätze, und der Kern geht ohne Platzbestätigung nach Live und rechnet weiter (Entscheidung des Nutzers vom 2026-12-06; Spielstand Edge Case „IndexedDB nicht verfügbar“, AC-34). Jedes Spielerkommando wird mit `nicht_gesichert` abgelehnt. Einstieg geht in den Zustand „Ohne Speicher“ mit Karte und Hinweisband, den nur ein Neuladen verlässt. Schritt 1 läuft vorher; bei ungültiger Klasse A gilt daher „Spieldaten beschädigt“ und nicht L10. Öffnet sich die Datenbank, scheitert aber das Beanspruchen selbst, gilt nach einem Wiederholversuch ebenfalls L10 (§17). Das Beanspruchen liest und löscht außerdem die Marke `ersetzen_offen` (§18). | Kern Regel 26, Spielstand Regel 11, AC-22; Spielstand Edge Cases „IndexedDB nicht verfügbar“, AC-34; Einstieg Regel 2 (L10), States, Edge Cases; §17, §18 |
| 3 | Beide Plätze lesen; je Platz Kennung, Formatversion, Länge und Datenprüfsumme prüfen; Platz wählen (höchste Sicherungsnummer, dann höhere Generation, dann Platz A). Außerdem den Store `klein` lesen (`lesen_alle`) und `LadeErgebnis.zuletzt_aktiv` und `LadeErgebnis.zielzeit` füllen, je −1, wenn der Eintrag fehlt (2026-12-11, Re-Review R1 b). Der Kern ruft mit `zielzeit` nach dem Laden `NachweisPort.zielzeit_bestaetigt` (ADR-0001 Entscheidung 3); welches Fenster der Wert trifft, entscheidet der Nachweis. | Spielstand Regel 11, AC-45; Kern Regel 17 |
| 4 | Formatmigration des Kopfes und der Kodierung, vor allen Abschnitten. | Spielstand Edge Cases, AC-25 |
| 5 | Abschnitte prüfen und migrieren, auf einer Kopie, mit `hat_kennung`. Ein Abschnitt scheitert, alles scheitert. Fehlende Abschnitte und zu neue Versionen regelt Abschnitt 8. | Spielstand Regel 12, Weltdaten Edge Cases, AC-25 Weltdaten |
| 6 | Journal lesen: Einträge ab `journal_basis` auswählen, bei erster beschädigter Stelle abschneiden, an den Kern anhängen. Die Einträge **wirken hier noch nicht**. | Kern Regel 26, Spielstand Regel 11 |
| 7 | Kern übernimmt den Zustand. Bei anderer Regeldaten-Version als im Platz: neue Warteschlangenschlüssel bei geänderten Phasen, Zwischenstände und offene Kontrollverläufe verwerfen (ADR-0006). Den Fensterzustand baut der Kern aus dem Abschnitt `fenster` (Eintrag `kern`, §8) auf, danach ruft er `zuruecksetzen(fensterdaten)` (Nachtrag vom 2026-12-16, vom Nutzer freigegeben am 2026-12-16; simulationskern/story-067). | Kern Edge Cases „andere Regeldaten“; ADR-0001 Entscheidung 3 |
| 8 | Abgeleitetes neu bauen: Fracht-Wegplan je Besitzer. | Fracht Edge Cases (FN:241), TR-fracht-006 |
| 9 | Kai-Zuweisung bei gestiegenem `start_kais`, mit Rückruf `kai_zugewiesen` in Schiffe. Sie kommt nach dem Wegplan, weil ein Schiff am Kai über Fracht lädt und Fracht dafür den Wegplan braucht. | Engpass Edge Cases (EG:280), TR-engpass-009 |
| 10 | Invarianten-Prüfung über Systemgrenzen (ADR-0005): Engpass `belegt` gegen Schiffe „Am Kai“, bediente Linien gegen `schiffe_zugeteilt`, Kaufmarken gegen Flotte. Die Folge eines Verstoßes legt ADR-0005 §9 fest: Laden gelingt, Fehlerzähler E steigt, Protokoll (Entscheidung des Nutzers 2026-12-12). | Engpass Edge Cases, Fracht Regel 15, Wirtschaft (WA:195) |
| 11 | Kern geht nach Nachholen. Die Journal-Einträge aus Schritt 6 wirken jetzt an ihrem Log-Index und Zeitstempel. Die Wiedergabe wertet die Marke `zwischenstand_hier` aus und legt Zwischenstand und Fenster unmittelbar vor dem markierten Eintrag an wie live, mit dem Wert der Marke; bei geänderter Regeldaten-Version entfällt die Neuanlage. Nach der Wiedergabe folgen `zielzeit_bestaetigt` mit `LadeErgebnis.zielzeit`, das Feststellen des Öffnens (`Besuch.oeffnen_feststellen`) und bei einem Öffnen `Fenster.oeffnen`; erst dann fragt der Kern die Grenze und holt nach. Diese Pflicht gilt unabhängig vom Format des Abschnitts `fenster` (Nachtrag vom 2026-12-16, vom Nutzer freigegeben am 2026-12-16; Befund B11-F, simulationskern/story-067). | Kern Regeln 11, 17, 20 bis 22; ADR-0001 Entscheidung 3 |

**Die drei Abweichungen vom Auftrag:**

- Der Auftrag stellt die Journal-Wiedergabe vor die Migrationen. Spielstand Regel 11 und TR-spielstand-008 verlangen erst Migration, dann Journal. Ein Kommando kann nur auf dem migrierten Zustand mit den neuen Regeldaten wirken; sonst kann ein Fachsystem auch kein Kommando mit entfernter Kennung verwerfen (Weltdaten AC-29). Diese ADR trennt daher „Journal anhängen“ (Schritt 6) von „Kommandos wirken“ (Schritt 11).
- Der Auftrag nennt das Beanspruchen der Generation nicht. Kern Regel 26 verlangt es vor dem Lesen der Plätze (Schritt 2).
- Der Auftrag nennt die Formatmigration nicht. Spielstand Edge Cases und AC-25 verlangen sie vor den Abschnittsmigrationen (Schritt 4).

### 10. Kodieren am Ereignisrand

Der Kern verlangt das Schreiben eines Platzes nur am Ereignisrand und nur ohne offenen Journal-Eintrag (Spielstand Regel 8). Der Spielstand kodiert den Platz dort im Hauptthread und misst die Dauer mit der Wanduhr aus `ScheibenPort.messen_us()`. Die Dauer ist eine offene Messung (Spielstand AC-42, Open Questions).

Liegt das gemessene Maximum über `c_max_us` (2000 µs, Kern Tuning), gilt dieser Ausweichweg: Am Ereignisrand wird eine Zustandskopie angelegt, wie beim Fork (Spike 2: 442 KB in 0,561 ms). Die Kopie wird dann in Scheiben aus dem Restbudget kodiert, nach Live und vor Prognose. Der Kern rechnet derweil weiter. Der Platz trägt die Spielzeit der Kopie. Eine zweite Platztransaktion beginnt erst, wenn diese bestätigt oder gescheitert ist. Der Kern behält dafür den Anteil `kodier_anteil` (Klasse B, vorläufig 25 %) des Durchlaufbudgets zurück; je Scheibe gilt `c_max_us`.

**Ausnahme Verstecken:** Beim Verstecken des Tabs laufen keine Bilder mehr. Der Kern verwirft dort ein offenes Kodieren und schreibt den aktuellen Stand in einem Zug, auch über `c_max_us` (Messwert des Zugs: Story spielstand/040); ein abgebrochener letzter Platz wiegt schwerer als ein langes Ereignis beim Verstecken (Entscheidung des Nutzers, Story 048).

### 11. Journal-Obergrenze (Vorschlag, braucht GDD-Änderung)

Scheitert das Platzschreiben dauerhaft, wächst das Journal heute ohne Grenze (Spielstand Formel `wiedergabe_max`, Edge Cases). Diese ADR schlägt eine Klasse-B-Stellschraube `journal_eintraege_max` vor, vorläufig 1024:

- Erreicht das Journal diese Zahl, lehnt der Kern jedes weitere Spielerkommando mit `nicht_gesichert` ab. Die Meldung „nicht gesichert“ nennt den Weg zum Export.
- Zuschauen bleibt möglich; ein später bestätigter Platz löst die Grenze nach Spielstand Regel 9 wieder.
- Begründung: Ohne Grenze wachsen Ladezeit (Wiedergabe je Eintrag ist eine Messgröße) und Speicher unbegrenzt. 1024 Spielerkommandos ohne einen einzigen bestätigten Platz deuten auf einen Defekt, nicht auf normales Spiel.

**Widerspruch:** Spielstand Edge Cases und Open Questions halten fest: „Eine harte Grenze gibt es im MVP nicht (Entscheidung des Nutzers, 2026-11-13)“, mit Wiedervorlage an Prüfpunkt A. Die Grenze gilt deshalb erst, wenn der Nutzer die GDD-Folge-Änderung freigibt. Bis dahin baut der Spielstand den Zähler und protokolliert das Überschreiten, lehnt aber nichts ab.

### 12. `user://` wird verworfen

`user://` mit `FileAccess` liefert keine Bestätigung: `FileAccess.close()` setzt nur `idb_needs_sync`, der Sync startet im nächsten Bild, und GDScript erfährt sein Ende nicht. Godot liest `/userfs` nur beim Start, ein zweiter Tab bliebe unsichtbar. In Chromium fehlten nach dem Neuladen alle 4 Einträge (Spike 3). Für den Spielstand ist `user://` verboten.

### 13. Export `LWEX` und Import

Der Exportblock beginnt mit `LWEX` (4 Byte). Danach folgen als int64 Little Endian: Formatversion, Länge, Datenprüfsumme, Länge des Platzes und Anzahl der Journal-Einträge. Dann folgen der Platz bytegleich und je Journal-Eintrag Länge und Bytes. Der Export arbeitet auf den zuletzt bestätigten oder geladenen Bytes im Speicher des Tabs. Er braucht weder Regeldaten noch Kern (Spielstand Regel 15). Datei und Base64-Text entstehen aus demselben Block; `JavaScriptBridge.download_buffer` läuft nur aus einem Tipp heraus. Import und Ersetzen folgen Spielstand Regeln 16 und 17.

> **Nachtrag 2026-12-22 (§19):** Wer den Import im Produkt anstößt, wie das Spiel nach dem Ersetzen neu lädt und wie der neue Lauf den Import erkennt, regelt §19. Status bleibt Accepted; vom Nutzer freigegeben am 2026-12-22.

**Kopf, Rohexport und Herkunft der Eingaben (Nachtrag 2026-12-13, Klarstellung nach Code `src/spielstand/export.gd`, Story 016).** Der Kopf von `LWEX` ist 44 Byte lang (Kennung plus fünf int64); die Länge im Kopf zählt den ganzen Block, die Datenprüfsumme rechnet über den Block mit dem Prüfsummenfeld (Versatz 20) als Nullen. Den Rohexport ohne gültigen Platz (GDD Regel 15) legt dieser ADR bisher nicht fest. Er hat die eigene Kennung `LWRO`: Kopf 52 Byte (Kennung, dann int64 Formatversion, Länge, Datenprüfsumme, Länge von Platz A, Länge von Platz B, Anzahl der Einträge), dann Platz A, Platz B und alle gemerkten Einträge unverändert, je mit Länge, aufsteigend nach Log-Index und Generation. Der Import (Story 018) erkennt `LWRO` und lehnt ihn ab. Der Export liest nur Bytes im Speicher: Platz-Bytes und das Log-Ende je Platz meldet der Aufrufer (`platz_merken`); das Log-Ende steht nicht im `LWSS`-Kopf, sondern kommt aus dem Signal `platz_bestaetigt` des Platzschreibers beziehungsweise beim Laden aus dem Kern-Abschnitt. Log-Index und Generation eines Eintrags stammen aus seinem Schlüssel (§6, Journal-Schlüssel); weicht der Wertbaum-Kopf vom Schlüssel ab, gilt der Eintrag als beschädigt. `journal_basis` kommt aus dem gewählten Platz. Offen: Die Speisung im laufenden Betrieb (Aufruf aus `PlatzSchreiber`, `Journal` und der Ladereihenfolge) ist noch nicht verdrahtet. Status bleibt Accepted; Nachtrag vom Nutzer freigegeben am 2026-12-13.

### 14. Fake-Speicher headless

`FakeAdapter` hält die drei Stores im Speicher und bildet die Einreihung nach W3C §2.7.2 nach. Er kann jedes Schreiben verzögern, scheitern lassen, nie beantworten, abbrechen oder halb schreiben. Er kann auch eine fehlende Datenbank nachbilden, bei der schon das Öffnen scheitert (Spielstand AC-34). Er führt ein Protokoll aller Transaktionen. Golden-Run und CI nutzen ihn mit `log_voll`.

### 15. Eigene Abschnitte `einstieg`, `logbuch`, `messung` (ADR-0005 offene Frage 1)

Die drei Abschnitte gehören weder dem Kern noch einem Fachsystem (Spielstand Regel 6). Sie gehen deshalb nicht über den `SpeicherPort`: Der Kern übergibt in `platz_schreiben` nur seine Abschnitte (Fachsysteme, `log`, `verwaltung`) und kennt die drei Schlüssel nicht. Der Spielstand definiert dafür eine eigene Schnittstelle `EigenabschnittQuelle` (Abhängigkeitsumkehr: Der Spielstand liegt in Foundation, Einstieg und Zeitraffer in Presentation, die Test-Messung auf der Host-Seite). Die Eigentümer implementieren sie: Einstieg für `einstieg`, Zeitraffer, Rückkehr, Logbuch für `logbuch`, Test-Messung für `messung`. Der Host meldet jede Quelle beim Start mit `eigenabschnitt_anmelden` an. Der Spielstand nimmt nur die drei Schlüssel an; ein anderer Schlüssel oder eine zweite Quelle für denselben Schlüssel ist ein Programmfehler und lässt den Start scheitern. Die Build-Prüfung, dass kein Fachsystem einen reservierten Schlüssel anmeldet (Spielstand AC-13), bleibt davon getrennt.

- **Sichern (Ziehen statt Schieben).** Der Eigentümer setzt seine Werte sofort in seinem Speicher (Einstieg Regel 12; Zeitraffer Regel 18; Test-Messung Regel 8). Baut der Spielstand einen Platz am Ereignisrand (§10), ruft er `wert_lesen()` jeder angemeldeten Quelle auf und fügt die Ergebnisse unter ihren Schlüsseln zu den Abschnitten des Kerns. So gelangen die Abschnitte in den Platz, ohne dass der Kern sie sieht, und es entsteht kein eigener Schreibweg und kein eigener Sicherungspunkt. Im Ausweichweg aus §10 zieht der Spielstand die drei Werte am selben Ereignisrand wie die Zustandskopie und kopiert sie tief; sonst passten Abschnitte und Spielzeit des Platzes nicht zusammen. Der Wert ist ein Wertbaum nach §7; ein Fließkommawert lässt das Kodieren scheitern wie bei jedem Abschnitt.
- **Laden.** In Schritt 5 der Ladereihenfolge (§9) prüft und migriert der Spielstand die drei Abschnitte zusammen mit allen anderen auf der Kopie: Version gleich, Wert übernehmen; Version kleiner, `migrieren` der Quelle Schritt für Schritt; Version größer, „Bitte aktualisieren“ (§8); Abschnitt fehlt, `leer()` der Quelle. Liefert `migrieren` `null`, scheitert das ganze Laden (L5). `migrieren` und `leer` ändern keinen Zustand der Quelle. Erst wenn das Laden gelingt, also unmittelbar vor dem Signal `geladen` mit L1, ruft der Spielstand `laden(wert)` jeder Quelle auf. Scheitert das Laden, erhält keine Quelle einen Wert; so ist kein System teilweise geladen.
- **Ohne Quelle.** Headless und im Golden-Run gibt es `logbuch` nicht (Zeitraffer Regel 18), also keine Quelle. Enthält ein geladener Platz einen reservierten Abschnitt, für den keine Quelle angemeldet ist, behält der Spielstand den dekodierten Wert unverändert und schreibt ihn in jeden folgenden Platz zurück. Ein reservierter Schlüssel ohne Quelle ist kein unbekannter Schlüssel im Sinne von §8. Ein fehlender reservierter Abschnitt ohne Quelle wird nicht angelegt.
- **Neue Welt.** Der erste Platz der neuen Welt (§16) zieht die Werte über `neue_welt_wert()` der Quellen. Die Test-Messung liefert dabei `messung` mit dem neuen Weltwechsel (Test-Messung, Edge Cases), Einstieg liefert `einstieg` unverändert (Einstieg Regel 12, Spielstand Regel 1). Für `logbuch` regelt keine GDD die neue Welt; diese ADR legt fest, dass Zeitraffer dort den leeren Wert liefert, weil die Zeilen zur alten Welt gehören und Zeitraffer AC-2 nach einer neuen Welt die Ruhe ohne Lauf verlangt. Das ist als GDD-Folge-Änderung gemeldet.
- **Besuchsgrenzen nach dem Vorlauf (Nachtrag 2026-12-24).** Bei einer neuen Welt werden die Besuchsgrenzen im Abschnitt `logbuch` am Ende des Vorlaufs gesetzt, bevor der Spielstand dort den Platz schreibt, noch nicht in früheren Plätzen: `gesehen_bis_s` und `neu_ab_s` auf `t_g + vorlauf_s`, `kasse_gesehen` und `kasse_neu_ab` auf die Kasse dieses Moments. Gesichert werden sie mit diesem Platz (Zeitraffer, Rückkehr, Logbuch Regel 18a).
- **Die Quelle erfährt die neue Welt (2026-12-11, Architektur-Review 2026-12-11, I4).** `neue_welt_wert()` ändert wie `migrieren` und `leer` keinen Zustand der Quelle. Der Spielstand ruft es beim Bauen des Gründungsplatzes (§16 Schritt 2) genau einmal je Quelle auf und merkt sich die Werte. Meldet die Gründung `&"ok"` (nach der Bestätigung von Platz B) oder `&"nicht_verfuegbar"` (ohne Platz), ruft er unmittelbar vor dem Signal `welt_angelegt` bei jeder angemeldeten Quelle `laden(wert)` mit genau diesem Wert auf, in der Reihenfolge der Anmeldung. Erst danach meldet er `welt_angelegt`, und erst danach geht der Kern nach Live. Weil der Kern bis `welt_angelegt` in Laden bleibt und keinen Platz schreibt, zieht kein späterer Platz `wert_lesen()` aus dem alten Speicher einer Quelle; die alten `logbuch`-Zeilen und der Stand von `messung` ohne Weltwechsel kommen so nicht zurück (Zeitraffer Regel 18, Test-Messung Edge Case „neue Welt“, AC-18). Bei `&"gescheitert"` und `&"woanders_geoeffnet"` erhält keine Quelle einen Wert; sie behalten ihren bisherigen Speicher, wie bei einem gescheiterten Laden. `laden(wert)` ersetzt den Speicher der Quelle vollständig: Ein Wert, den ein Eigentümer zwischen dem Ziehen von `neue_welt_wert()` und diesem Aufruf setzt, geht verloren. Ein Eigentümer, der zur Gründung selbst einen Wert anhängt (etwa den Besuchssatz der Test-Messung für die neue Welt), hängt ihn deshalb erst nach `laden` an; das prüft die jeweilige Story.
- **Nachtrag 2026-12-22: Besuchssatz der Gründung im Gründungsplatz (vom Nutzer freigegeben am 2026-12-22, „1-7: Ja“; Status bleibt Accepted).** Bisher hängte die Test-Messung den Besuchssatz einer neuen Welt erst beim Übergang nach Live an. Er stand damit nur im Speicher der Quelle und kam erst mit dem nächsten Platz in den Speicher; schloss der Tab vorher, fehlte er (Befund aus messung/007 AC-26). Ab jetzt gilt:
  - `neue_welt_wert()` der Test-Messung liefert `messung` mit dem neuen Weltwechsel **und danach** dem ersten Besuchssatz der neuen Welt. Die Position im Weltwechsel ist die Zahl der Besuche vor diesem Satz. Ist es der erste Satz der Messung, setzt er auch Start und `person` (Test-Messung Regel 4).
  - Wanduhr, Zeitzonen-Offset, Build-Kennung, Hub und Regionen liefert der Host über eine Callable, die er der Quelle beim Aufbau gibt. Die Quelle liest selbst keine Wanduhr (ADR-0003 §2, Architektur-Scan).
  - `neue_welt_wert()` ändert weiter keinen Zustand der Quelle. Der Satz gelangt wie der Weltwechsel über `laden(wert)` in die Quelle, unmittelbar vor `welt_angelegt` (`&"ok"` oder `&"nicht_verfuegbar"`). Scheitert die Gründung, bleibt die Quelle unverändert.
  - Beim Übergang der neuen Welt nach Live entsteht kein zweiter Satz. Meldet der Kern bei diesem Übergang ein Öffnen, zählt es nicht; je Weltstart gibt es höchstens einen Satz (Test-Messung Regel 3).
  - Einstieg und Logbuch ändern sich nicht.

- **Export und Import.** Die Abschnitte stehen im Platz und reisen bytegleich mit (Spielstand Regel 15). Nach dem Ersetzen lädt das Spiel neu, und die Quellen erhalten die Werte über den normalen Ladeweg.

### 16. Gründung einer neuen Welt (TR-identitaet-007)

Der Kern ruft `welt_anlegen(abschnitte, kopf)` auf, sobald er den Startzustand mit dem Abschnitt `identitaet` gebaut hat. Auslöser ist die Bestätigung im Gründungsblatt beziehungsweise im Bestätigungsstreifen „Neue Welt“ (Reederei-Identität Regel 2; Spielstand Regel 1). Wie die Bestätigung den Kern erreicht, regelt diese ADR nicht (Folge-Änderung an ADR-0001 gemeldet). Der Spielstand führt die Gründung so aus:

1. Er beansprucht eine neue Generation g in der Mehr-Store-Transaktion aus §4. Erst dieser Schritt ändert den Speicher; Abbrechen auf dem Blatt oder im Streifen ruft `welt_anlegen` nie auf (Identität AC-13).
2. Er baut den Platz mit Generation g, `journal_basis` g, Sicherungszeit aus dem `UhrPort` (§1) und den eigenen Abschnitten nach §15.
3. Er schreibt ihn nacheinander in Platz A und Platz B, jeweils bestätigt, mit den Sicherungsnummern höchste lokale gültige plus 1 und plus 2, wie beim Ersetzen (Spielstand Regel 17). Die Nummern sind Pflicht: Begänne die neue Welt bei 1 und gelänge nur Platz A, gewänne beim nächsten Laden der alte Platz B mit seiner höheren Nummer, und die alte Welt käme still zurück. Das widerspräche Spielstand Edge Cases („neue Welt angelegt“) und Identität Edge Cases („nicht mehr zurückzuholen“).
4. Nach der zweiten Bestätigung ruft er `laden(wert)` jeder Quelle mit dem in Schritt 2 gezogenen Wert (§15, „Die Quelle erfährt die neue Welt“) und meldet danach `welt_angelegt(&"ok")`. Erst dann geht der Kern nach Live und nimmt Spielerkommandos an (Spielstand AC-15). Alte Journal-Einträge haben eine kleinere Generation und werden nicht wiedergegeben; ein Löschen ist nicht nötig.

Ergebnisse von `welt_angelegt`: `&"ok"`; `&"gescheitert"` (Beanspruchen oder ein Platz gescheitert, auch bei Speichermangel und Fristablauf), worauf Einstieg „Speichern nicht möglich“ zeigt und Identität in „Schreiben gescheitert“ geht; `&"woanders_geoeffnet"` (Wächter, §4), worauf der Spielstand nach Gesperrt geht; `&"nicht_verfuegbar"`, wenn der Spielstand ohne Speicher läuft (L10, §17). Im letzten Fall schreibt er nichts, zieht aber die Werte über `neue_welt_wert()`, ruft damit `laden(wert)` jeder Quelle und meldet dann sofort; der Kern geht ohne Platzbestätigung nach Live (§9, Schritt 2).

Sperren: Höchstens eine Gründung ist offen. Ein zweiter Aufruf, während eine läuft, liefert −1 und ändert nichts; so entsteht auch bei einem Doppeltipp genau eine Welt, zusätzlich zur Sperre im Gründungsblatt (Identität AC-13). Nach `&"gescheitert"` lehnt der Spielstand jeden weiteren Aufruf bis zum Neuladen mit −1 ab („Schreiben gescheitert“ gilt bis zum Neuladen). Ein offener Journal-Eintrag kann nicht bestehen, weil der Kern vor der Gründung keine Spielerkommandos annimmt; besteht eine Welt, ist die Gründung ein Ersetzen nach Spielstand Regel 1 und wartet wie das Ersetzen auf einen offenen Eintrag (Spielstand Edge Cases, AC-33).

### 17. Beanspruchen scheitert bei geöffneter Datenbank

Die Datenbank öffnet sich, aber die Transaktion des Beanspruchens meldet `onerror` oder `onabort` (etwa Speichermangel beim Schreiben der drei kleinen Einträge oder eine abgebrochene Verbindung der Datenbank). Dann gilt:

- Der Adapter schließt die Verbindung, öffnet die Datenbank neu und beansprucht genau einmal erneut. Ein Abbruch schreibt nichts (§4); der zweite Versuch liest den Generationseintrag neu.
- Scheitert auch der zweite Versuch, endet das Laden mit L10 „Speichern nicht möglich“, Port-Wert `&"nicht_verfuegbar"`, wie bei fehlender Datenbank (§9, Schritt 2). `LadeErgebnis.ursache` unterscheidet die Fälle nur fürs Protokoll (`&"keine_datenbank"` oder `&"beanspruchen_gescheitert"`); Bildschirm, Texte und Zustände sind dieselben. Grund: Einstieg Regel 2 nennt die Ergebnisse L1 bis L10 abschließend, und Einstieg AC-2 prüft genau diese zehn. Ein eigenes Ergebnis wäre eine GDD-Änderung. L10 ist datensicher: Es wird nichts geschrieben und kein Platz gelesen, also bleiben Plätze und Journal unberührt, und ein Neuladen findet die Welt wieder.
- **Sicherheitsregel.** Nach einem gescheiterten Beanspruchen bleibt der Spielstand für die ganze Sitzung ohne Speicher. Er versucht kein weiteres Beanspruchen und schreibt nie, auch wenn die Datenbank später wieder antwortet. Sonst könnte er die nur im Arbeitsspeicher gegründete Welt über die echte Welt auf dem Gerät schreiben. Nur ein Neuladen verlässt den Zustand (Einstieg, States „Ohne Speicher“).
- Wartet das Beanspruchen hinter einer hängenden Transaktion eines anderen Tabs, ist das kein Scheitern. Der Ladebildschirm bleibt stehen (Spielstand Edge Cases; Risks). Dasselbe gilt für `onblocked` beim Öffnen.

Folge für den Spieler: Er sieht das Sheet „Speichern nicht möglich“ und danach das Gründungsblatt, obwohl eine Welt auf dem Gerät liegt, und der Export ist gesperrt (Spielstand Edge Cases „IndexedDB nicht verfügbar“). Das ist gemeldet (GDD-Folge-Änderungen); der Fall ist selten und durch Neuladen behebbar.

**Nachtrag vom 2026-12-13, freigegeben vom Nutzer am 2026-12-14 (Abweichung des Codes, Story spielstand/022).** Zwei Punkte des Codes weichen vom Wortlaut dieser ADR ab; der Nutzer hat sie noch nicht freigegeben, bis dahin gilt der Code als bewusste Abweichung.

1. **Wo der Wiederholungsweg liegt.** Der erste Punkt der Liste oben legt den Wiederholungsweg („Der Adapter schließt die Verbindung, öffnet die Datenbank neu und beansprucht genau einmal erneut“) in den Adapter. Umgesetzt ist er in `LadePipeline` (`src/spielstand/lade_pipeline.gd`, `_wiederholen`): Nach dem ersten Scheitern von `beanspruchen` (ausgenommen `woanders_geoeffnet`) ruft sie `SpeicherAdapter.schliessen()`, dann genau einmal `oeffnen`, dann genau einmal `beanspruchen`. Der Adapter bleibt ein dünner Übersetzer ohne Ablaufzustand; die Zählung „genau einmal“ und die Ursache fürs Protokoll (`keine_datenbank` bei scheiterndem Wiederöffnen, sonst `beanspruchen_gescheitert`) liegen in der Pipeline, die ohnehin die Ladereihenfolge führt. Ergebnis für den Spieler und die Sicherheitsregel bleiben unverändert.
2. **`schliessen` in der Schnittstelle von `SpeicherAdapter`.** Die Schnittstelle im Abschnitt „Key Interfaces“ (und der Nachtrag V8 zu `oeffnen`, der vom „Schließen der Verbindung im Wiederholungsweg“ spricht) nennt keine Methode zum Schließen. Der Code ergänzt `@abstract func schliessen() -> void` in `src/spielstand/adapter/speicher_adapter.gd`: synchron, ohne Antwort, ohne offene Verbindung ohne Wirkung; danach ist genau ein `oeffnen` zulässig (V8). `FakeAdapter` zählt die Aufrufe (`schliessen_zahl()`), `IdbAdapter` ruft `LWBruecke.schliessen()` (§2, Brücken-Skript).

Zu klären vor der Freigabe: bleibt der Wiederholungsweg in der Pipeline (dann Punkt 1 des Wortlauts anpassen) oder wandert er in den Adapter (dann Code umbauen, `schliessen` bliebe als interne Hilfe).

### 18. Marke `ersetzen_offen` für „Einträge fehlen“ (I2)

> **Nachtrag 2026-12-22 (§19):** Neben `ersetzen_offen` gibt es im Store `journal` die Marke `import_geladen`. Sie folgt denselben Transaktionen; das Beanspruchen liest und löscht beide. Status bleibt Accepted; vom Nutzer freigegeben am 2026-12-22.

Scheitert das Ersetzen nach dem ersten Platz oder in der Journal-Transaktion, lädt das Spiel neu und meldet danach, dass Einträge fehlen (Spielstand Edge Cases, AC-32). Ein abgeleitetes Merkmal reicht dafür nicht: Ein Importblock ohne Journal-Einträge ist zulässig, und nach dem Neuladen lässt sich aus Plätzen und Journal nicht erkennen, wie viele Einträge der Block trug. Der Träger ist deshalb eine ausdrückliche Marke.

- **Ort.** Die Marke liegt im Store `journal` unter dem Text-Schlüssel `ersetzen_offen`, nicht in `klein`. Wert: die Generation g des Ersetzens als int64, 8 Byte Big Endian. Damit fällt sie in Transaktionen, die es ohnehin gibt: Das Beanspruchen des Ersetzens umfasst alle drei Stores und schreibt sie zusammen mit der Generation, also vor dem ersten Platz. Die eine Journal-Transaktion aus Spielstand Regel 17 löscht sie zusammen mit dem alten Journal. Gelingt die Journal-Transaktion, ist die Marke weg; scheitert sie, rollt sie zurück, und die Marke bleibt. In `klein` bräuchte das Löschen eine zusätzliche Transaktion nach der Journal-Transaktion. Sie fehlt in der Reihenfolge von Spielstand AC-31 und gäbe nach einem Abbruch dazwischen eine falsche Meldung. Das weicht vom Wortlaut des Reviews („vierter Eintrag in `klein`“) bewusst ab.
- **Schreiben nur bei Einträgen.** Die Marke entsteht nur, wenn der Block mindestens einen Journal-Eintrag trägt. Ohne Einträge fehlt nach einem Scheitern nichts.
- **Lesen beim Neuladen.** Jedes Beanspruchen (§9, Schritt 2) liest die Marke, löscht sie in derselben Transaktion und gibt ihren Wert zurück. Nach Schritt 3 setzt der Spielstand `LadeErgebnis.eintraege_fehlen` auf true, wenn die Marke bestand und der gewählte Platz die Generation der Marke trägt. Trägt er eine andere Generation, ist schon der erste Platz gescheitert, die alte Welt gilt unverändert, und es fehlen keine Einträge; dann bleibt das Merkmal false.
- **Anzeige.** `eintraege_fehlen` ist ein Merkmal von L1, kein eigenes Ladeergebnis; Einstieg Regel 2 bleibt unverändert. Der Spielstand zeigt die Meldung nach dem Laden (Spielstand Regel 19); ihren Text liefert `writer`. Scheitert das Laden nach dem Neuladen (L4 bis L9), ist die Marke schon gelöscht, und die Meldung entfällt; der Hinweis aus dem Ladebildschirm hat dann Vorrang. Nur das Beanspruchen eines Ersetzens schreibt eine neue Marke; jedes Beanspruchen räumt eine alte vorher ab, auch das einer Gründung (§16).
- **Fake.** `FakeAdapter` bildet die Marke im Store `journal` nach; Spielstand AC-32 prüft sie dort.

**Nachtrag vom 2026-12-13, freigegeben vom Nutzer am 2026-12-14 (Abweichung des Codes, Story spielstand/019).** Der Wortlaut dieser ADR verlangt für das Ersetzen eine einzige Journal-Transaktion („alte Einträge löschen, Einträge des Blocks schreiben, Marke löschen“, §13 und Spielstand Regel 17) und fordert, dass jede Transaktion außer dem Beanspruchen genau einen Store umfasst (§2). Die Schnittstelle von `SpeicherAdapter` (Key Interfaces) kennt dafür keine Operation: `schreiben` legt einen Eintrag ab, `loeschen_bis` kürzt nur bis zu einem Log-Index. Der Code ergänzt deshalb den Port um `@abstract func journal_ersetzen(auftrag_id: int, schluessel: Array[PackedByteArray], werte: Array[PackedByteArray], generation: int) -> void` (`src/spielstand/adapter/speicher_adapter.gd`):

- **Wirkung.** Eine Transaktion auf dem Store `journal`: alle Journal-Einträge (16-Byte-Schlüssel) und die Marke `ersetzen_offen` löschen, die übergebenen Paare schreiben, Wächterprüfung wie bei `schreiben`. Scheitert sie, rollt alles zurück, alte Einträge und Marke bleiben (so liest Story 020 „Einträge fehlen“). Text-Schlüssel außer der Marke bleiben. Das Ergebnis kommt nur über `fertig`, ohne Daten.
- **Umsetzungen.** `FakeAdapter` (Art `journal_ersetzen` im Protokoll), `IdbAdapter` und `LWBruecke.journal_ersetzen` in `idb_bruecke.js`. Über die Brücke gehen die Paare gebündelt als ein Base64-Text (`AdapterFormat.paare_buendeln`: u32 Anzahl, je Paar u32 Länge und Schlüssel, u32 Länge und Wert, Big Endian), damit der Aufruf nur Text-Argumente braucht (§5). Die Brücke liest die Längen aus einzelnen Bytes, nicht per `getUint32`.
- **Stand der Belege.** Die Brücken-Funktion ist nur per Textprüfung abgedeckt und nicht im Browser oder auf dem iPhone gelaufen; der Beleg (Rollback und Wächter in WebKit) steht aus und gehört zur offenen „Verification Required“-Klausel (1) dieser ADR.

Zu klären vor der Freigabe: bleibt `journal_ersetzen` als eigene Operation (dann Key Interfaces und die Operationsliste in §2 ergänzen) oder wird die Transaktion über eine allgemeinere Mehrfach-Operation des Ports ausgedrückt (dann Code umbauen).

### 19. Nachtrag 2026-12-22: Import-Marke und Neuladen nach dem Ersetzen

**Vom Nutzer freigegeben am 2026-12-22** („1-7: Ja“, über die koordinierende Session). Status bleibt Accepted. Anlass: Test-Messung Regel 3 und AC-27 verlangen einen Besuchssatz, wenn ein Import geladen ist und der Kern beim selben Laden kein Öffnen gemeldet hat. Der neue Lauf nach dem Ersetzen wusste bisher nicht, dass er einen Import lädt, und keine ADR legte fest, wie das Spiel nach dem Ersetzen neu lädt.

**1. Marke `import_geladen` (Variante A der Entscheidungsvorlage).**
- **Ort und Wert.** Store `journal`, Text-Schlüssel `import_geladen`, Wert: die Generation g des Ersetzens als int64, 8 Byte Big Endian, wie `ersetzen_offen` (§18).
- **Schreiben.** Die eine Journal-Transaktion des Ersetzens (`SpeicherAdapter.journal_ersetzen`, §18 Nachtrag 2026-12-13) schreibt die Marke zusammen mit den Einträgen des Blocks und löscht dabei `ersetzen_offen`. Es kommt keine Transaktion dazu. Die Transaktion läuft auch bei einem Block ohne Journal-Einträge. Scheitert sie, rollt sie zurück, und die Marke entsteht nicht; der Spieler sieht dann „Einträge fehlen“ (§18), und die alte Welt gilt nicht als Import.
- **Lesen und Löschen.** Jedes Beanspruchen (§9 Schritt 2) liest `import_geladen` und löscht sie in derselben Transaktion, wie `ersetzen_offen`. Die Antwort des Beanspruchens ist dann 24 Byte lang: neue Generation, Wert von `ersetzen_offen` (−1, wenn sie fehlt), Wert von `import_geladen`. Ohne `import_geladen` bleibt die Antwort wie bisher 8 oder 16 Byte lang. So bleiben Brücke und Pipeline mit altem Stand verträglich.
- **Merkmal.** Nach Schritt 3 setzt der Spielstand `LadeErgebnis.import_geladen = true`, wenn die Marke bestand und der gewählte Platz ihre Generation trägt. Es ist ein Merkmal von L1, wie `eintraege_fehlen`, kein eigenes Ladeergebnis; Einstieg Regel 2 bleibt unverändert. Bei L4 bis L9 ist die Marke schon gelöscht, und das Merkmal entfällt.
- **Wirkung.** Der Host ruft bei L1 mit diesem Merkmal `HostMessung.import_geladen()`. Ob daraus ein Besuchssatz wird, entscheidet die Test-Messung: Meldet der Kern beim selben Laden ein Öffnen, entsteht genau ein Satz, sonst einer beim Übergang nach Live (Test-Messung Regel 3, AC-27).
- **Absturz.** Schließt der Tab nach dem Beanspruchen und vor dem nächsten Platz, ist die Marke weg und der Satz fehlt. Den gleichen Verlust nimmt die Test-Messung schon beim Absturz im Nachholen hin. Ein doppelter Satz entsteht nie.
- **Text-Schlüssel im Journal.** Die Journal-Wiedergabe (§9 Schritt 6) und das Kürzen (Regel 9) lesen nur die 16-Byte-Schlüssel der Einträge. Text-Schlüssel wie `waechter`, `ersetzen_offen` und `import_geladen` überspringen sie.
- **Begründung.** Eine Ableitung aus Generation, Sicherungszeit oder Inhalt trennt Import und normalen Start nicht sicher (Vorlage, Variante B). Falsche Treffer würden Besuchssätze erfinden und die Rückkehr-Tage der Test-Messung verfälschen. Die Messung bleibt bytegleich mit dem Block (Test-Messung AC-19), weil die Marke außerhalb des Platzes liegt.

**2. Neuladen nach dem Ersetzen (Weg 1).**
- `SpielstandErsetzen` meldet nach `ersetzt` mit `&"ok"` und nach dem Scheitern nach dem ersten Platz (AC-32) das Signal `neu_laden_angefordert` (§18). Der Host verbindet es mit einer **Neulade-Callable**, die er aus seinen Eingaben erhält. Im Web-Build lädt sie die Seite neu (`location.reload()` über `JavaScriptBridge`, nur im Host, ADR-0009 §2). Headless und im Test ist sie ein Fake; der Test baut danach einen neuen Host auf demselben Speicher.
- Ein Seiten-Reload leert den ganzen Zustand des Tabs, auch die JS-Rückrufe der Brücke und des Plattform-Skripts, und nimmt denselben Weg wie das Update nach ADR-0010. Ein Neustart der Szene im selben Prozess wird verworfen, weil dabei angemeldete JS-Rückrufe doppelt bestehen könnten und die Sicherheitsregel aus §17 („nur ein Neuladen verlässt den Zustand“) unklar würde.
- Scheitert das Ersetzen schon im Beanspruchen oder im ersten Platz, oder meldet es `woanders_geoeffnet`, lädt das Spiel nicht neu (Spielstand Regel 17).
- Der Host lädt erst neu, wenn kein Platz- oder Journal-Auftrag mehr offen ist. Das ist nach `ersetzt` immer der Fall, weil das Ersetzen selbst auf offene Aufträge wartet (§16, Spielstand AC-33).

**3. Import-Weg im Produkt.**
- Bisher legt außerhalb von `src/spielstand/` kein Produktionscode `SpielstandErsetzen` an, und `SpielstandExport.importieren_pruefen` ruft dort niemand auf. Der Host bietet dafür zwei Aufrufe an, die die Oberfläche (Import-Sheet, Menü Spielstand) nutzt: Prüfen eines Blocks mit den Systemen und Quellen des laufenden Spiels, danach Ersetzen mit der geprüften `ImportPruefung`. Das Ersetzen baut `SpielstandErsetzen` über den Speicher-Adapter des laufenden Spiels und verbindet `neu_laden_angefordert` mit der Neulade-Callable.
- Die Umsetzung legt eine Story im Spielstand-Epic fest. Die Anbindung der Knöpfe im Import-Sheet gehört der Oberfläche.

**Key Interfaces (Ergänzung).**

```gdscript
# src/kern/ports/lade_ergebnis.gd — Ergänzung
var import_geladen: bool        # nur bei L1: Marke import_geladen bestand, gewählter Platz trägt ihre Generation (§19)

# src/spielstand/adapter/adapter_format.gd — Ergänzung
const SCHLUESSEL_IMPORT_GELADEN: String = "import_geladen"
# Antwort von SpeicherAdapter.beanspruchen: 8 Byte Generation; 16 Byte mit ersetzen_offen;
# 24 Byte mit ersetzen_offen (−1, wenn sie fehlt) und import_geladen.
```

**Folge-Änderungen.** GDD Spielstand Regel 16 und 17: ein Satz „Nach dem Neuladen meldet der Spielstand, dass ein Import geladen ist“ (an `game-designer` gemeldet). GDD Test-Messung bleibt unverändert. `control-manifest.md` gleicht die koordinierende Session ab.

### Architecture Diagram

```
 Host ──wählt Adapter (OS.has_feature("web"))──┐
   │ verdrahtet                                 │
   ▼                                            ▼
 Kern ──SpeicherPort──▶ Spielstand (src/spielstand/)
 (ADR-0001)              ├─ Schema, Platzwahl, Journal, Migration, Export/Import
                         ├─ Kodierer LWSS / LWEX ──▶ src/gemeinsam/wertbaum/
                         └─ SpeicherAdapter (@abstract)
                              ├─ IdbAdapter ──JavaScriptBridge──▶ idb_bruecke.js
                              │      Callbacks als Mitglieder gehalten     │
                              │                                            ▼
                              │                       IndexedDB "otd_spielstand"
                              │                       ├─ klein   (Generation, zuletzt_aktiv, Zielzeit)
                              │                       ├─ journal (Wächter + Marke ersetzen_offen + Einträge, Binärschlüssel)
                              │                       └─ plaetze (Wächter + A + B)
                              └─ FakeAdapter (headless, Tests, CI)

 Transaktion (ein Store):  get(waechter) ─onsuccess─▶ BigInt-Vergleich ─▶ put(...) │ abort()
                           └──────────────── dieselbe Transaktion ────────────────┘
                           oncomplete ─▶ Callback(auftrag_id, ok) ─▶ SpeicherPort.geschrieben
```

### Key Interfaces

Die Signaturen ersetzen den Pseudocode in `architecture.md`, Abschnitt „API Boundaries“. Dort ist `laden()` synchron; IndexedDB ist asynchron, deshalb liefert der Port Ergebnisse über Signale.

```gdscript
# src/kern/ports/speicher_port.gd — definiert vom Kern (ADR-0001), implementiert vom Spielstand
@abstract class_name SpeicherPort extends RefCounted

signal geschrieben(auftrag_id: int, ergebnis: StringName)   # &"ok", &"gescheitert", &"woanders_geoeffnet", &"speicher_voll"
signal geladen(ergebnis: LadeErgebnis)   # Ergebnisse L1 bis L10 aus Einstieg Regel 2; L10 „Speichern nicht möglich“
                                         # (IndexedDB fehlt) heißt &"nicht_verfuegbar" (Vorschlag), siehe Ladereihenfolge Schritt 2

## Beansprucht die nächste Generation und lädt (Schritte 2 bis 6 der Ladereihenfolge).
@abstract func laden_starten(regeln: Regeldaten) -> void
## Schreibt einen Platz; der Spielstand wählt A oder B nach Regel 8.
@abstract func platz_schreiben(abschnitte: Dictionary, kopf: PlatzKopf) -> int        # Auftrags-ID
## Hängt einen Journal-Eintrag an; Wächterprüfung in derselben Transaktion.
@abstract func journal_anhaengen(log_index: int, kommando: Kommando) -> int          # Auftrags-ID
## Entfernt Einträge bis log_ende, wenn beide Plätze sie bestätigt enthalten (Regel 9).
@abstract func journal_kuerzen(log_ende: int) -> int
@abstract func klein_schreiben(schluessel: StringName, wert: int) -> int             # zuletzt_aktiv, zielzeit
@abstract func schreibt() -> bool                                                     # offene Platztransaktion
@abstract func generation() -> int
## Gründung einer neuen Welt (§16): neue Generation, Platz A und B nacheinander bestätigt.
## −1, wenn schon eine Gründung läuft oder eine gescheitert ist (bis zum Neuladen).
@abstract func welt_anlegen(abschnitte: Dictionary, kopf: PlatzKopf) -> int          # Auftrags-ID oder −1
signal welt_angelegt(auftrag_id: int, ergebnis: StringName)   # &"ok", &"gescheitert", &"woanders_geoeffnet", &"nicht_verfuegbar"

## Nachtrag 2026-12-20 (ADR-0015, Lücke 4): Ergänzungen an SpeicherPort und LadeStand; Wortlaut in ADR-0015 Key Interfaces.
# func zwischenstand_schreiben_in_scheiben(t_z: int, abschnitte: Dictionary, kopf: PlatzKopf, c_max_us: int) -> int
# func zwischenstand_loeschen(t_z: int) -> int                                    # Standardrumpf ohne Wirkung
# func kontroll_versuche_schreiben(marken: Array[PackedInt64Array]) -> int           # Standardrumpf ohne Wirkung (Nachtrag 2026-12-23)
# LadeStand: var zwischenstaende: Dictionary (t_z -> PackedByteArray), var kontroll_versuche: Array[PackedInt64Array]

# src/kern/ports/lade_ergebnis.gd — vom Kern definiert, vom Spielstand gefüllt
class_name LadeErgebnis extends RefCounted
var code: StringName            # &"L1" bis &"L10" nach Einstieg Regel 2
var grund: StringName           # bei L4 bis L9 der Grund; bei L10 &"nicht_verfuegbar"
var ursache: StringName         # nur Protokoll: &"keine_datenbank", &"beanspruchen_gescheitert" (§17), sonst &""
var eintraege_fehlen: bool      # nur bei L1: Marke ersetzen_offen bestand, gewählter Platz trägt ihre Generation (§18)
var import_geladen: bool        # nur bei L1: Marke import_geladen bestand, gewählter Platz trägt ihre Generation (§19, Nachtrag 2026-12-22)
var zuletzt_aktiv: int          # aus klein; −1, wenn nicht vorhanden (Kern Regel 17; §9 Schritt 3; Re-Review R1 b)
var zielzeit: int               # bestätigte Zielzeit eines endenden Fensters aus klein; −1, wenn keine
                                # (ADR-0001 Entscheidung 3: zielzeit_bestaetigt nach dem Laden)

# src/spielstand/eigenabschnitt_quelle.gd — vom Spielstand definiert, von Einstieg,
# Zeitraffer/Rückkehr/Logbuch und Test-Messung implementiert (§15)
@abstract class_name EigenabschnittQuelle extends RefCounted
## &"einstieg", &"logbuch" oder &"messung".
@abstract func schluessel() -> StringName
## Aktuelle Version des Abschnitts im Build.
@abstract func version() -> int
## Aktueller Wert als Wertbaum (§7); der Spielstand ruft das am Ereignisrand beim Bauen eines Platzes.
@abstract func wert_lesen() -> Variant
## Ein Migrationsschritt von_version → von_version+1 auf einer Kopie, ohne eigenen Zustand zu ändern; null bei Scheitern.
@abstract func migrieren(von_version: int, wert: Variant) -> Variant
## Wert, wenn der Abschnitt im Platz fehlt (Einstieg: false/false; Logbuch: keine Zeile; Messung: leer).
@abstract func leer() -> Variant
## Wert für den ersten Platz einer neuen Welt (Messung: mit Weltwechsel; Einstieg: unverändert; Logbuch: leer).
## Ändert keinen Zustand der Quelle (§15).
@abstract func neue_welt_wert() -> Variant
## Übernimmt den geprüften Wert und ersetzt den Speicher der Quelle; nur nach gelungenem Laden, vor dem
## Signal geladen (L1), und nach der Gründung mit dem Wert aus neue_welt_wert(), vor dem Signal
## welt_angelegt(&"ok") bzw. (&"nicht_verfuegbar") (§15, §16).
@abstract func laden(wert: Variant) -> void

# src/spielstand/spielstand.gd — Implementierung; der Host erzeugt und verdrahtet sie
func _init(uhr: UhrPort, adapter: SpeicherAdapter) -> void   # dieselbe HostUhr wie der Kern (I1)
## Der Host meldet jede Quelle vor laden_starten an; nur die drei reservierten Schlüssel, je einer.
func eigenabschnitt_anmelden(quelle: EigenabschnittQuelle) -> void

# src/spielstand/adapter/speicher_adapter.gd — intern im Spielstand
@abstract class_name SpeicherAdapter extends RefCounted
## (Nachtrag 2026-12-13) Ergebniswerte: &"ok"; &"gescheitert" (onerror, onabort, unbekannter Store,
## fehlende Datenbank); &"woanders_geoeffnet" (Wächter höher als die eigene Generation, nichts
## geschrieben, §4); &"speicher_voll" (QuotaExceededError, nichts geschrieben). Lesen meldet nie
## &"speicher_voll". Der Spielstand reicht &"speicher_voll" als gleichnamigen Wert von
## SpeicherPort.geschrieben weiter.
signal fertig(auftrag_id: int, ergebnis: StringName, daten: PackedByteArray)
## (Nachtrag 2026-12-13, V8) Öffnet die Datenbank mit den drei Stores, vor jedem anderen Auftrag,
## einmal je Verbindung. Nach dem Schließen der Verbindung im Wiederholungsweg von §17 ist genau ein
## erneutes oeffnen zulässig; die Sicherheitsregel aus §17 sperrt danach nur weiteres Beanspruchen und
## Schreiben, nicht dieses eine Wiederöffnen. Ergebniswerte von oeffnen: nur &"ok" und &"gescheitert". Asynchron wie alle Aufträge: das Ergebnis kommt über fertig(auftrag_id, …) mit
## leerem daten. &"ok" bei geöffneter Datenbank; &"gescheitert", wenn sie fehlt oder das Öffnen
## scheitert. Der IdbAdapter bildet die Brückenantwort "keine_datenbank" auf &"gescheitert" ab
## (die Liste der Ergebniswerte oben nennt die fehlende Datenbank schon dort); onblocked ist kein
## Fehler (§17). Danach scheitert jeder Auftrag mit &"gescheitert", ohne Transaktion (Spielstand AC-34).
## Umsetzung: spielstand/story-027 (IdbAdapter) zusammen mit der Umstellung von FakeAdapter.oeffnen()
## (heute synchron, -> bool) auf diese Signatur; der Fake meldet fertig noch innerhalb des Aufrufs.
## Abweichung im Code heute: src/spielstand/adapter/speicher_adapter.gd hat noch keine abstrakte
## Methode oeffnen; story-027 ergänzt sie.
@abstract func oeffnen(auftrag_id: int) -> void
## Beansprucht die nächste Generation über alle drei Stores, liest und löscht die Marke ersetzen_offen.
## ersetzen_marke true: schreibt die Marke mit der neuen Generation (§18).
## daten: neue Generation (8 Byte BE), danach der Wert der gelesenen Marke (8 Byte BE) oder nichts.
@abstract func beanspruchen(auftrag_id: int, ersetzen_marke: bool) -> void
@abstract func schreiben(auftrag_id: int, store: StringName, schluessel: PackedByteArray,
		daten: PackedByteArray, generation: int) -> void
@abstract func loeschen_bis(auftrag_id: int, store: StringName, schluessel_bis: PackedByteArray,
		generation: int) -> void
## (Nachtrag 2026-12-13) daten: Folge von Sätzen nach AdapterFormat
## (src/spielstand/adapter/adapter_format.gd), je Satz
##   [Art u8][Schlüssellänge u32 BE][Schlüssel][Wertlänge u32 BE][Wert].
## Art 0 = Text-Schlüssel (UTF-8), Art 1 = Journal-Eintrag (16-Byte-Schlüssel, §2). Art 1 gibt es
## nur im Store journal; in klein und plaetze ist jeder Satz Art 0. Alle Text-Sätze stehen vor
## allen Einträgen, die Einträge in Schlüsselreihenfolge. Die Antwort enthält auch waechter und
## ersetzen_offen als Text-Sätze; das Überspringen (§2, §18) leistet der Spielstand.
## AdapterFormat.antwort_lesen liefert null bei gekürztem Puffer, unbekannter Art oder Bytes
## nach dem letzten Satz. FakeAdapter erfüllt das Format; die Brücke muss es ab Story 026
## ebenso liefern (als ein Base64-Text, §3, §5).
@abstract func lesen_alle(auftrag_id: int, store: StringName) -> void

# src/spielstand/export.gd
func exportieren() -> PackedByteArray          # LWEX aus bestätigten Bytes, ohne Kern und Regeldaten
func dateiname(zeitzone_versatz_s: int) -> String   # lokales Datum aus UhrPort + Versatz vom Host (Regel 15)
func importieren_pruefen(block: PackedByteArray) -> ImportPruefung
```

`Dictionary` erscheint hier nur als Übergabe der Abschnitte; der Kodierer sortiert die Schlüssel nach UTF-8-Bytes, bevor er kodiert. Kein Kernzustand iteriert über ein `Dictionary` (ADR-0001).

### Implementation Guidelines

- Ein Schreiben **darf nie** vor `oncomplete` als bestätigt gelten. `onerror` und `onabort` **müssen** als gescheitert gemeldet werden. (Nachtrag 2026-12-13: Ein Abbruch mit `QuotaExceededError` **muss** als `speicher_voll` gemeldet werden; auch er gilt als nicht bestätigt.)
- (Nachtrag 2026-12-13) Bytes **müssen** in beiden Richtungen als Base64-Text über die Brücke gehen (§5). Ein `PackedByteArray` **darf nie** direkt als Argument an `JavaScriptObject` übergeben werden.
- (Nachtrag 2026-12-13) `Marshalls.raw_to_base64` **darf nie** mit einem leeren Puffer aufgerufen werden; der Adapter übergibt dann den leeren Text. Ein leerer Antworttext der Brücke **muss** ohne Dekodieren als leerer `PackedByteArray` gelten.
- (Nachtrag 2026-12-13) Das Brücken-Skript **muss** zur Laufzeit aus `res://` geladen und einmal mit `JavaScriptBridge.eval` ausgeführt werden; jedes Web-Preset **muss** `src/*.js` im `include_filter` tragen. Dieses Lesen mit `FileAccess.get_file_as_string` betrifft nur das Skript, nicht Plätze, Journal oder kleine Einträge.
- Wächterlesen und Schreiben **müssen** in derselben Transaktion liegen, im `onsuccess` der Leseanfrage im Brücken-Skript. Zwischen Lesen und Schreiben **darf es nie** einen Rundweg nach GDScript geben.
- Außer dem Beanspruchen **muss** jede Transaktion genau einen Store umfassen.
- int64-Werte **dürfen nie** als JS-Number über die Brücke gehen. Vergleiche in JS **müssen** über `DataView.getBigInt64` laufen.
- Callbacks aus `JavaScriptBridge.create_callback` **müssen** als Mitgliedsvariable gehalten werden und **müssen** genau einen Parameter `args: Array` haben.
- Der Spielstand **darf nie** `user://`, `FileAccess` oder `localStorage` für Plätze, Journal oder kleine Einträge nutzen.
- Höchstens eine Platztransaktion **darf** offen sein, auch nach Fristablauf.
- Kodieren **muss** am Ereignisrand beginnen. Ein Fließkommawert oder gemischte Tabellenschlüssel **müssen** das Kodieren scheitern lassen und System und Schlüssel protokollieren.
- Die Ladereihenfolge aus Abschnitt 9 **muss** genau so eingehalten werden. Kein Journal-Kommando **darf** vor Schritt 11 wirken.
- Migrationen **müssen** auf einer Kopie laufen. Ein scheiternder Abschnitt **muss** das ganze Laden scheitern lassen, ohne ein Byte der Plätze zu ändern.
- Jede Spielstand-Logik **muss** gegen `FakeAdapter` testbar sein; `IdbAdapter` **darf** keine Logik außer Übersetzung enthalten.
- Export und Download **müssen** aus einem Tipp des Spielers ausgelöst werden.
- Die Abschnitte `einstieg`, `logbuch` und `messung` **dürfen nie** über den `SpeicherPort` oder den Kern laufen; der Spielstand zieht sie über `EigenabschnittQuelle` (§15). Eine Quelle **darf** ihren Wert erst nach gelungenem Laden erhalten.
- Eine Gründung **muss** die Sicherungsnummern höchste lokale gültige plus 1 und plus 2 verwenden (§16).
- Nach einem gescheiterten Beanspruchen **darf** der Spielstand bis zum Neuladen **nie** schreiben (§17).
- Die Marke `ersetzen_offen` **muss** im Beanspruchen geschrieben und in der Journal-Transaktion des Ersetzens gelöscht werden; Lesen, Kürzen und Export des Journals **müssen** sie überspringen (§18).

## Alternatives Considered

### Alternative 1: `user://` mit `FileAccess`
- **Description**: Plätze und Journal als Dateien unter `user://`, Godot synchronisiert sie in seine eigene IndexedDB.
- **Pros**: Plattformneutral, kein JavaScript, gleicher Code für alle Ziele.
- **Cons**: Keine Bestätigung; `close()` setzt nur `idb_needs_sync`. Godot liest `/userfs` nur beim Start, ein zweiter Tab bleibt unsichtbar. In Chromium gingen alle 4 Einträge verloren (Spike 3).
- **Estimated Effort**: Geringer als die gewählte Lösung.
- **Rejection Reason**: Kern Regel 11 und 26 verlangen eine Bestätigung vor der Wirkung; `user://` kann sie nicht liefern.

### Alternative 2: `localStorage`
- **Description**: Plätze als Base64-Text in `localStorage`.
- **Pros**: Synchron, einfach, keine Transaktionen.
- **Cons**: Nur Text, rund ein Drittel größer; kleine Quote (meist rund 5 MB je Ursprung, für Safari nicht belegt); kein Transaktionsbegriff, also kein Wächter in derselben Transaktion; synchrones Schreiben blockiert den Hauptthread; Persistenz nach dem Schließen ist für iOS nicht belegt.
- **Estimated Effort**: Geringer als die gewählte Lösung.
- **Rejection Reason**: Kein atomarer Wächter, Größe und Dauerhaftigkeit unbelegt.

### Alternative 3: Origin Private File System (OPFS)
- **Description**: Dateien im privaten Dateisystem des Ursprungs, geschrieben über `FileSystemWritableFileStream` oder synchron im Worker.
- **Pros**: Binärdaten nativ, schnelle Schreibvorgänge, große Quote.
- **Cons**: Der synchrone Zugriff gibt es nur in einem Worker, und Worker sind im Single-Thread-Export nicht vorgesehen. Die asynchrone Variante kennt keine Transaktion über Wächter und Daten. Kein Spike hat OPFS auf dem iPhone geprüft.
- **Estimated Effort**: Höher als die gewählte Lösung, dazu ein neuer Spike.
- **Rejection Reason**: Kein atomarer Wächter, ungeprüft auf dem Referenzgerät.

## Consequences

### Positive
- Ein bestätigtes Kommando übersteht einen sofort geschlossenen Tab; das ist für Weg B gemessen (10 von 10).
- Zwei Tabs können sich nicht gegenseitig überschreiben.
- Ein halb geschriebener Platz fällt an der Datenprüfsumme auf; der andere Platz gilt.
- Gleicher Block auf jedem Gerät, ohne Bitverlust; Golden-Run und Export vergleichen Bytes.
- Der Kern bleibt frei von Plattformcode und ist headless testbar.

### Negative
- Eigener JavaScript-Code muss gepflegt werden; er hat keine Entsprechung auf anderen Zielen.
- Zwei Brückenwege (Puffer oder Base64) bleiben bis zum Prüftest offen.
- Die Ladereihenfolge ist lang und muss für jedes neue Fachsystem mit abgeleitetem Zustand erweitert werden.
- Der Ausweichweg „Kopie, dann Kodieren in Scheiben“ kostet eine weitere Zustandskopie im Speicher.

### Neutral
- Der Spielstand kennt die Inhalte der Abschnitte nicht; die Fachsysteme tragen ihre Migrationen.
- `src/gemeinsam/wertbaum/` kommt als neuer Modulpfad hinzu.

## Risks

- **WebKit rollt eine abgebrochene Transaktion nicht vollständig zurück.** Gegenmaßnahme: Datenprüfsumme je Platz, zwei Plätze im Wechsel, Journal; Risiko vom Nutzer angenommen, Abbruchtest am iPhone bleibt geplant (Klausel „WebKit-Rollback-Test“).
- **`PackedByteArray` kommt nicht als Puffer in JS an.** Gegenmaßnahme: Base64-Weg hinter derselben Adapterfunktion; Prüftest vor dem Bau. (Nachtrag 2026-12-13: Das Risiko ist eingetreten, in JS kommt `undefined` an; Base64 gilt in beiden Richtungen, §5.)
- **Eine hängende Platztransaktion blockiert das Beanspruchen eines neuen Tabs** (NOT SOURCEABLE). Gegenmaßnahme: Ladebildschirm im neuen Tab; Beobachtung im Abbruchtest, Fall B.
- **Kodieren dauert länger als `c_max_us`.** Gegenmaßnahme: Ausweichweg aus Abschnitt 10; Messung mit Spielstand AC-42.
- **Speichermangel wird erst am Scheitern erkannt.** Gegenmaßnahme: Meldung „Speicher voll“ mit Export; Messung an Prüfpunkt A laut Spielstand Open Questions.
- **Journal wächst ohne Grenze, solange die GDD-Änderung nicht freigegeben ist.** Gegenmaßnahme: Zähler und Protokoll; Entscheidung des Nutzers an Prüfpunkt A.
- **Einfrieren unter iOS lässt die Frist ablaufen.** Gegenmaßnahme: „nicht gesichert“ endet bei späterer Bestätigung (Spielstand Edge Cases).
- **Ein gescheitertes Beanspruchen zeigt L10, obwohl eine Welt auf dem Gerät liegt** (§17). Der Spieler sieht das Gründungsblatt, der Export ist gesperrt. Gegenmaßnahme: ein Wiederholversuch mit neuer Verbindung; danach keine Schreibvorgänge bis zum Neuladen, sodass die Welt beim nächsten Laden zurückkommt; Ursache im Protokoll.
- **Die Meldung „Einträge fehlen“ entfällt, wenn das Laden nach dem Neuladen scheitert** (§18), weil das Beanspruchen die Marke schon gelöscht hat. Gegenmaßnahme: Der Ladebildschirm mit Grund und Export hat Vorrang; die Einträge holt ein erneuter Import desselben Blocks ohnehin nach.
- **Ein Zwischenfall zwischen Gründung und zweiter Bestätigung lässt nur einen Platz der neuen Welt zurück** (§16). Gegenmaßnahme: Sicherungsnummern plus 1 und plus 2, damit dieser Platz gilt; Spielstand AC-15 prüft den Fall.

## GDD Requirements Addressed

| GDD System | Requirement | How This ADR Addresses It |
|------------|-------------|--------------------------|
| simulationskern.md | Regel 26, TR-kern-011 (vergeben in ADR-0001): zwei Plätze, Journal, Generation, `journal_basis`, IndexedDB über `JavaScriptBridge`, Bestätigung bei `oncomplete` | Abschnitte 2, 3, 4 und 6 |
| simulationskern.md | Regel 11, TR-kern-003: Journal vor Wirkung, `journal_frist_ms`, `nicht_gesichert` | Abschnitt 6; Port `journal_anhaengen` mit Signal `geschrieben` |
| spielstand.md | TR-spielstand-001: eigene IndexedDB, drei Stores, Fake-Speicher | Abschnitte 1, 2 und 14 |
| spielstand.md | TR-spielstand-002, TR-spielstand-003: Binärformat `LWSS`, bytegleich, kein Bitverlust über 2^53 | Abschnitte 5 und 7 |
| spielstand.md | TR-spielstand-004: reservierte Eigenabschnitte | Abschnitt 7; Build-Prüfung im Modulvertrag (ADR-0005) |
| spielstand.md | TR-spielstand-005, TR-spielstand-006: Sicherungspunkte, Bestätigung nur bei `oncomplete`, Frist | Abschnitte 3 und 6 |
| spielstand.md | TR-spielstand-007: Generations-Wächter in derselben Transaktion | Abschnitt 4 |
| spielstand.md | TR-spielstand-008, TR-spielstand-009: Ladepipeline, Migration, Formatversion zuerst | Abschnitte 8 und 9 |
| spielstand.md | TR-spielstand-010: Datenprüfsumme | Abschnitt 7 |
| spielstand.md | TR-spielstand-011: Log ab `log_beginn`, `log_voll` | Abschnitt 14; Formel bleibt im GDD |
| spielstand.md | TR-spielstand-012, TR-spielstand-013: Export `LWEX`, Import; Meldung „Einträge fehlen“ über das Neuladen nach gescheitertem Ersetzen (AC-32) | Abschnitt 13; Abschnitt 18 (Marke `ersetzen_offen`, `LadeErgebnis.eintraege_fehlen`) |
| einstieg.md, zeitraffer-rueckkehr-logbuch.md, test-messung.md | TR-einstieg-006, TR-zeitraffer-007, TR-messung-003, TR-messung-004: eigene Abschnitte außerhalb der Prüfsumme des Simulationszustands, in der Datenprüfsumme; Sichern mit dem nächsten Platz, Rückgabe beim Laden | Abschnitt 15; Key Interfaces (`EigenabschnittQuelle`, `eigenabschnitt_anmelden`) |
| reederei-identitaet.md | TR-identitaet-007: Erst die Bestätigung beansprucht die Generation und schreibt beide Plätze; genau eine Welt; Scheitern gilt bis zum Neuladen | Abschnitt 16; Key Interfaces (`welt_anlegen`, `welt_angelegt`) |
| spielstand.md, einstieg.md | Edge Case „IndexedDB nicht verfügbar“, Einstieg Regel 2 (L10): Beanspruchen scheitert bei geöffneter Datenbank | Abschnitt 17; `LadeErgebnis.ursache` |
| spielstand.md | TR-spielstand-014: Tab oder App, `persist()` | Adapter fragt `display-mode` und `persist()` über die Brücke ab; Abschnitt 1 |
| spielstand.md | TR-spielstand-015: Kodieren am Ereignisrand, Dauer gemessen, notfalls in Scheiben | Abschnitt 10 |
| spielstand.md | Formel `wiedergabe_max`, Edge Case „dauerhaft scheiternde Plätze“ | Abschnitt 11 (Vorschlag, braucht GDD-Änderung) |
| weltdaten.md | TR-weltdaten-006: ungültige Regeldaten lassen beide Plätze bytegleich, Export bleibt | Ladereihenfolge Schritt 1; keine Generation vor gültigen Regeldaten |
| weltdaten.md | TR-weltdaten-012: entfernte Kennung in Zustand oder Kommando | Schritt 5 (`hat_kennung` in Migrationen), Schritt 11 (Kommando verworfen) |
| fracht-und-nachfrage.md | TR-fracht-006, TR-fracht-012: Wegplan nach dem Laden vor dem ersten Ereignis; Abschnitt nach Spielstand Regel 12 | Schritt 8 |
| einstieg.md | TR-einstieg-005: Fehlt IndexedDB, Gründung nur im Arbeitsspeicher, Zustand „Ohne Speicher“ mit Karte | Ladereihenfolge Schritt 2; Key Interfaces (`nicht_verfuegbar`); Abschnitt 14 (fehlende Datenbank im Fake) |
| ki-reederei.md | TR-ki-007: fehlender Schlüssel `ki` → Migration auf den Startzustand, nie nachträgliche KI | Abschnitt 8 (fehlender Abschnitt nach Spielstand Regel 12) |
| test-messung.md | TR-messung-011: Version von `messung` höher als im Build → „Bitte aktualisieren“, kleiner → Migrationen | Abschnitt 8 (zu neue Abschnittsversion nach Spielstand Regel 12) |
| engpass-und-grundsaetze.md | TR-engpass-006, TR-engpass-009: nichts neu berechnet; Zuweisung bei gestiegenem `start_kais` | Schritte 9 und 10 |
| liniennetz-und-takt.md, schiffe-und-reisen.md, wirtschaft-und-abrechnung.md | TR-liniennetz-002, TR-schiffe-005, TR-wirtschaft-002, TR-wirtschaft-007: Abschnitt mit Version, int64 in der Prüfsumme | Abschnitte 5, 7 und 8 |

## Performance Implications

- **CPU**: Journal-Eintrag im Mittel 2,44 ms bis `oncomplete` (Spike 3); das blockiert den Hauptthread nicht, weil die Bestätigung asynchron kommt. Kodieren eines Platzes und Datenprüfsumme laufen im Hauptthread; Dauer offen (Spielstand AC-42). Ausweichweg ab `c_max_us`.
- **Memory**: Ein dekodierter Platz und eine Kopie während der Migration; im Ausweichweg eine Zustandskopie mehr (Spike 2: 442 KB je Kopie mit künstlichen Systemen).
- **Load Time**: Lesen zweier Plätze, Datenprüfsumme, Migration und Journal-Auswahl zählen zu `load_cached_ms` 1000. Gemessen ist davon nichts; `platz_bytes` und die Wiedergabezeit je Eintrag sind Messgrößen.
- **Network**: Keine. Export und Import laufen lokal.

**Messungen.** Die Kodierdauer, `platz_bytes`, die Schreibdauer und `k_schreiben` (Spielstand AC-42) wird in der jeweiligen Story über ihre Abnahmekriterien gemessen. Nutzerentscheidung vom 2026-11-24: nicht in der Messliste.

## Migration Plan

Es gibt keinen bestehenden Code. Bauabfolge: Wertbaum-Kodierer mit Tests; `FakeAdapter`; Spielstand-Logik gegen den Fake (Spielstand AC-01 bis AC-37, AC-44, AC-45); Brücken-Skript und `IdbAdapter`; Prüftest der Brückenwege und Abbruchtest am iPhone; Integration mit dem Kern.

**Rollback plan**: Fällt der Abbruchtest durch und lehnt der Nutzer das Risiko ab, bleibt das Format `LWSS`; nur der Adapter wird ersetzt. In Frage kommt dann ein Copy-on-Write-Schema mit neuen Schlüsseln je Sicherungsnummer statt Überschreiben der Plätze A und B. Das ändert nur `IdbAdapter` und das Brücken-Skript, nicht den Port.

## Validation Criteria

- Spielstand AC-01 bis AC-37, AC-44 und AC-45 bestehen headless gegen `FakeAdapter`.
- Spielstand AC-38 besteht im Web-Build in Chromium über Playwright (`playwright@claude-plugins-official`) und von Hand auf dem iPhone 18 Pro.
- Prüftest Brücke: ein Block mit 2^62+1 und 2^63−1 geht GDScript → JS → IndexedDB → JS → GDScript und kommt bytegleich zurück; je Weg (Puffer und Base64) 100 Rundwege ohne Abweichung. (Nachtrag 2026-12-13: Der Pufferweg scheiterte auf Chromium und iPhone in Runde 1, der Base64-Weg bestand auf beiden 100 von 100; das Kriterium ist mit Base64 erfüllt, `production/qa/evidence/spielstand-pruefbruecke-puffer.md`.)
- Spielstand AC-42 liefert Kodierdauer, `platz_bytes` und Schreibdauer; liegt das Kodier-Maximum über `c_max_us`, wird der Ausweichweg gebaut.

**Testskizze Abbruchtest am iPhone (Klausel „WebKit-Rollback-Test“; scheitert er, wird diese ADR erneut geöffnet).** Aufbau wie Spike 3: eigener Build über HTTPS aus dem Web-Export-Preset `testbau` (ADR-0003 §1, 2026-12-12, R3), Versuchsprotokoll auf dem Server, damit ein verlorener Zähler nicht wie ein verlorener Eintrag aussieht. Platz A enthält einen bekannten alten Block mit gültiger Datenprüfsumme.

- **Fall A, ausdrücklicher Abbruch (W3C §2.7.1):** Eine Transaktion auf `plaetze` schreibt Wächter und einen neuen Block von rund 1 MB in mehreren `put`-Aufrufen und ruft vor dem Ende `tx.abort()`. Danach liest eine neue Transaktion Platz A. Bestanden heißt: 50 von 50 Mal ist der alte Block bytegleich da, und der Wächter ist unverändert.
- **Fall B, harter Abbruch:** Ein Platzschreiben von rund 5 MB läuft; der Nutzer wischt Safari während des Schreibens weg (Startzeitpunkt im Protokoll). Nach dem Neustart wird Platz A gelesen. Bestanden heißt: 20 von 20 Mal ist Platz A entweder der alte oder der neue Block mit gültiger Datenprüfsumme, nie eine Mischung. Zusätzlich wird beobachtet, ob ein zweiter Tab beim Beanspruchen hinter einer hängenden Transaktion wartet und wie lange.
- **Auswertung:** Ein Mischblock in Fall B oder ein veränderter Block in Fall A ist ein Befund. Dann bleibt die ADR Proposed, und der Rollback-Plan wird geprüft. Die Datenprüfsumme fängt einen Mischblock trotzdem ab; der Befund betrifft nur, ob der Spielstand sich darauf verlassen darf.

## Related

- `docs/architecture/architecture.md` (Ports, Module Ownership, Ladefluss, Required ADRs, Open Questions)
- `docs/architecture/adr-0001-simulationskern.md` (definiert `SpeicherPort`, Journal-Pflicht; Abhängigkeit)
- `docs/architecture/adr-0004-regeldaten-weltdaten-datenformat.md` (Regeldaten-Lader, `hat_kennung`; Abhängigkeit)
- ADR-0005 (Modulvertrag, Migrationen, Invarianten-Prüfung), ADR-0006 (Zwischenstände und Kontrollaufträge bei Regeldaten-Wechsel), ADR-0008 (Fake-Speicher in Tests)
- `docs/architecture/tr-baseline-vorlaeufig.md`, Teil A
- `design/gdd/spielstand.md`, `design/gdd/simulationskern.md` (Regeln 11, 26; Edge Cases), `design/gdd/weltdaten.md`, `design/gdd/fracht-und-nachfrage.md`, `design/gdd/engpass-und-grundsaetze.md`
- `prototypes/simulationskern-spike3-2026-11-09/SPIKE-NOTE.md`, `prototypes/simulationskern-spike-2026-11-09/SPIKE-NOTE.md`

## GDD-Folge-Änderungen

Diese ADR ändert keine GDD. Jede Änderung braucht die Freigabe des Nutzers. Am 2026-12-11 hat der Nutzer die Nachzüge zu §15 (`logbuch` leer bei neuer Welt), §17 (Auslöser von L10) und §18 (Meldungszeile „Einträge fehlen“) freigegeben; sie stehen in Einstieg, Spielstand und Zeitraffer. Die übrigen Zeilen bleiben offen.

| GDD | Stelle | Änderung |
|---|---|---|
| `spielstand.md` | Edge Case „Platzschreiben dauerhaft scheitern“, Formel `wiedergabe_max`, Open Questions | Journal-Obergrenze `journal_eintraege_max` (Klasse B, vorläufig 1024) statt „keine harte Grenze“, falls der Nutzer zustimmt |
| `spielstand.md` | Regel 11 | Klarstellen, dass „Journal anhängen“ die Einträge nur übergibt und sie erst im Nachholen wirken; Post-Load-Schritte (Regeldaten-Wechsel, Wegplan, Kai-Zuweisung, Invarianten) zwischen Übernahme und erstem Ereignis nennen |
| `spielstand.md` | Open Questions „Speicherweg“ | als entschieden in ADR-0002 vermerken |
| `engpass-und-grundsaetze.md` | Edge Case (EG:280) „beim Laden der Regeldaten“ | auf „nach der Übernahme des Spielstands, nach dem Wegplan“ präzisieren |
| `architecture.md` | API Boundaries, Module Ownership | asynchrone Signaturen des `SpeicherPort`; Pfad `src/gemeinsam/wertbaum/` (kein GDD; Dokumentpflege) |
| `zeitraffer-rueckkehr-logbuch.md` | Regel 18 oder Edge Cases | Ergänzen: „Bei einer neuen Welt beginnt `logbuch` leer.“ (§15; heute regelt keine Quelle die neue Welt) |
| `einstieg.md`, `spielstand.md` | Einstieg Regel 2, Zeile L10; Spielstand Edge Case „IndexedDB nicht verfügbar“ und UI Requirements, Meldung „Speichern nicht möglich“ | Auslöser erweitern: „IndexedDB fehlt oder das Beanspruchen der Generation scheitert auch beim zweiten Versuch“ (§17) |
| `spielstand.md` | UI Requirements, Tabelle der Meldungen | Zeile „Einträge fehlen“ ergänzen: Auslöser gescheitertes Ersetzen (Edge Cases), Ort und Aktion nach UX-Spec `spielstand.md`; heute nennen nur Edge Cases und AC-32 die Meldung (§18) |
| `spielstand.md`, `test-messung.md` | Regel 1; Test-Messung Edge Case „neue Welt“ | Klären, woher `messung` und `einstieg` kommen, wenn „Neue Welt“ aus L4 bis L6 gewählt wird und die Quellen nie geladen wurden; nach §15 liefern sie dann ihren leeren Wert, die alten Messdaten gehen verloren (nicht blockierend) |
