# ADR-0007: Darstellung: Lesesichten, Ereignisstrom, Render-on-Demand

## Status

Accepted (2026-12-11)

> **Freigabe:** Der Nutzer hat am 2026-12-11 alle acht ADRs der ersten Runde gemeinsam freigegeben (gemeinsam wegen der gegenseitigen Typabhängigkeiten, Architektur-Review 2026-12-11, Befund I7). Vorher wurden die blockierenden Befunde I1 bis I5 und R1 behoben (Commits 24e22d57 und 10790f2c).
>
> Die Platzwahl-Verteilung wird beim Bau der Karte gemessen und bestätigt; das ist keine Bedingung dieser Freigabe.
>
> **Wer den Status ändern darf:** der Nutzer, oder `technical-director` auf ausdrückliche Bestätigung des Nutzers. Kein anderer Agent und kein Skill allein.

## Date

2026-11-23

## Last Updated

2026-12-22 — Nachtrag in §3 „Besitzer je Zeichenart“: Wert 3 = 1 gilt nur für Ankunftspunkt und Stichtags-Marke; Ereignis-Beginn und -Ende werden auch mit Besitzer 0 zur Klammer, die Klammer eines beim Laden schon aktiven Ereignisses kommt aus der Lesesicht von Ereignisse (klein). Status bleibt Accepted; Nachtrag vom Nutzer freigegeben am 2026-12-22 („1-7: Ja“).

2026-12-21 — Nachtrag §3a „Logbuch-Zusammenfassungen des Kerns“: Ring `LogbuchZusammenfassungen` im Hauptverlauf (nicht im Fork), Inhalt, Format mit Saldo bei `stichtag`, drei Lesemethoden an `LesesichtPort` (Key Interfaces), Obergrenze `zusammenfassungen_max` 256, nicht Zustand und nicht Prüfsumme, Übernahme vor jedem Sichern (Implementation Guidelines). Folge-Änderungen ADR-0005 §7 (Hook `logbuch_werte`) und ADR-0001 Entscheidung 4. Status bleibt Accepted; Nachtrag vom Nutzer freigegeben am 2026-12-21 („A“, Saldo über den Hook).

2026-12-20 — Nachtrag ADR-0015 (Lücke 3, Option 3c): Quittung `nachweis_folge_begonnen(t_z)` der Karte an den Host als einzige, abgeschlossene Ausnahme vom Grundsatz „Die Darstellung schreibt nie“ (§2, Key Interfaces). Status bleibt Accepted; Nachtrag vom Nutzer freigegeben am 2026-12-20 („Ja, 4a und 3c“).

2026-12-19 — Verweise auf ADR-0013 und ADR-0014 (beide Accepted am 2026-12-19) an Abschnitt 1 und an die Implementation Guidelines angehängt. Die Entscheidungen dieser ADR sind nicht umgeschrieben. Status bleibt Accepted.

2026-12-12, Bereinigung nach dem Control Manifest (Wortlaut, ohne Änderung einer Entscheidung): `LesesichtPort` und `EreignisstromPort` als `@abstract` wie von ADR-0001 verlangt (Key Interfaces); veraltete Sätze zur Eigenabschnitt-Schnittstelle (Abschnitt 2, jetzt ADR-0002 §15) und zu den Kommandoart-Nummern (Abschnitt 3, jetzt ADR-0005 Abschnitt 4) ersetzt; Ablage von `rumpf_fps` als `rumpf_fps_milli` (Abschnitt 5, ADR-0004 Abschnitt 2). Status bleibt Accepted.

2026-12-11 (Nachtrag 3) — Befunde R4, R6 und R7 aus dem Re-Review in `docs/architecture/architecture-review-2026-12-11.md` (Abschnitt „Nachtrag: Re-Review der Korrekturen“): Typ `Snapshot` in den Key Interfaces festgelegt (R7); Regel der Oberfläche zur Anforderungsnummer der Prognose in den Implementation Guidelines (R6, Gegenstück zu ADR-0006 §2); Messbau-Steuerung mit Pfad `src/host/messbau_steuerung.gd` in §5 (R4). Status bleibt Proposed.

2026-12-11 (Nachtrag 2) — Befund I1 aus `docs/architecture/architecture-review-2026-12-11.md`: Der Seam `KarteSeams.zeichnen_erzwingen` hängt am eigenen Schalter `messbau`, nicht an `testbau` (§5 Bauausschluss, Key Interfaces, Folge-Änderung ADR-0003). Status bleibt Proposed.

2026-12-11 (Nachtrag) — Folgeänderungen aus ADR-0002 §16, ADR-0004 §4 und ADR-0006 §2: Implementation Guidelines zur Hausfarbe (nur über `identitaet_lesen().hausfarbe_hex`, Rückfall Minze) und zum `PrognosePort` (nur die Entscheidungs-Oberfläche); Key Interfaces „Darstellung → Host“ um `gruendung_bestaetigen` ergänzt (ADR-0001 Entscheidung 7, ADR-0003 §2). Status bleibt Proposed. Am selben Tag davor: Offene Punkte aus dem Architektur-Review 2026-12-10 (Z.98, Z.221–222) nach Weg (a) geschlossen: Abschnitt 3 entscheidet den Inhalt des Ereignisstroms (alle Ereignisse des Hauptverlaufs, von den Kommandos nur die KI-Kommandos `linie_kaufen` und `region_erschliessen`) und die Belegung der 6 Werte; Abschnitt 5 entscheidet das erzwungene Zeichnen für Schiffe AC-62 über `KarteSeams.zeichnen_erzwingen(an)` nur im Messbau. Key Interfaces, TR-Tabelle, Validation Criteria und Folge-Änderungen nachgezogen. Status bleibt Proposed. Davor 2026-12-09 — Nachzug UX-Review 2026-12-09 (EO Regel 24, AC-46; UR2, UR4): Abschnitt 8 nennt den Geräte-Speicher für Geräte-Einstellungen mit dem Fall „Schreiben scheitert“, das Feld „Bewegung reduzieren“ als Quelle der reduzierten Bewegung sowie Schriftskalierung und Querformat aus dem Architektur-Review 2026-12-07; Tabelle der TRs um TR-oberflaeche-013, TR-oberflaeche-011, TR-einstieg-010, TR-karte-011 und TR-zeitraffer-011 ergänzt. Davor 2026-12-06 — Ergänzungen aus dem Architektur-Review (`docs/architecture/architecture-review-2026-12-06.md`): Signatur `abonnieren(zeitraffer_us)` (W-E), Inhalt des Ereignisstroms (Abschnitt 3), 100-ms-Antwortbudget auf Tippen und Messweise von Schiffe AC-62 (Abschnitt 5, W-D), Verweis auf den Schreibweg der Darstellung in die Abschnitte `einstieg`, `logbuch` und `messung` (Abschnitt 2, ADR-0005 Abschnitt 7). Status bleibt Proposed.

## Last Verified

2026-12-24 — Nachträge „Belebung“ und „Eröffnungsfahrt“ (§5; neuer Einstieg): Takt der Zier und die Fahrt im Zeitraffer als weitere Zeichenfälle. Status bleibt Accepted; Nachtrag vom Nutzer freigegeben am 2026-12-24 („Ja“). Davor: 2026-12-11 (Inhalt des Ereignisstroms gegen ZR, KI-Reederei und Ereignisse (klein); Seams gegen ADR-0008 §6; im Nachtrag Hausfarbe gegen ADR-0004 §4 und Reederei-Identität Edge Cases, `PrognosePort` gegen ADR-0006 §2, Gründungsweg gegen ADR-0002 §16)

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

> **Nachtrag 2026-12-19 (Erweiterung, siehe ADR-0013 und ADR-0014):** Spielzustand liest die Darstellung weiter nur über Snapshots. Geprüfte, unveränderliche Wertobjekte der Konfiguration ohne Zustand übergibt der Host beim Aufbau: `NachweisSchliesszeiten` an Einstieg und Karte (ADR-0013 Entscheidung 4) und `IdentitaetGruendungsdaten` nur an das Gründungsblatt (ADR-0014 Entscheidung 4).

### 2. Schreiben nur über die Entscheidungs-Oberfläche

- Die Entscheidungs-Oberfläche (EO) ist die einzige Darstellungskomponente mit Zugriff auf `KommandoPort`.
- EO ruft `kommando_pruefen` beim Öffnen eines Sheets und bei jeder neuen `snapshot_id`, solange ein Sheet offen ist (EO Regel 9). Bei unveränderter `snapshot_id` prüft EO nicht erneut.
- Nach `kommando_senden` sperrt EO alle Primärknöpfe, bis `kommando_bestaetigt` oder `kommando_abgelehnt` eintrifft (EO Regel 11). Nach `sichern_verzug_ms` zeigt EO „Wird gesichert“. Es ist immer nur ein Kommando unterwegs.
- Den Kern-Status (Laden, Nachholen, Live, Pausiert und Gründe wie „Sichern hängt“ oder „woanders geöffnet“) liest EO über `LesesichtPort.kern_status()`, nicht über den Spielstand. Meldungen, die dem Spielstand gehören (etwa „nicht gesichert“ als Band), liest EO weiter über die Lesesicht des Spielstands. Das ist eine **Folge-Änderung Kern Z.458**.
- Karte, Zeitraffer, Identität (UI) und Einstieg erhalten keine Referenz auf `KommandoPort`. Ein Architektur-Scan prüft das (KN AC-12).
- `KommandoPort` ist der einzige Schreibweg in den Simulationszustand. Die Spielstand-Abschnitte `einstieg`, `logbuch` und `messung` sind Darstellung, kein Simulationszustand; sie liegen außerhalb der Prüfsumme des Simulationszustands und in der Datenprüfsumme (TR-einstieg-006, TR-zeitraffer-007, TR-messung-003, TR-messung-004). Wer, wann und wohin beim Schreibweg der Darstellung in diese Abschnitte beschreibt ADR-0005 Abschnitt 7; die Schnittstelle zum Spielstand ist `EigenabschnittQuelle` nach ADR-0002 §15. Diese ADR regelt ihn nicht (Architektur-Review 2026-12-07, V3).

> **Nachtrag 2026-12-20 (ADR-0015, Lücke 3):** Neben dem `KommandoPort` der EO gibt es genau eine weitere Meldung der Darstellung mit Wirkung außerhalb der Darstellung: Die Karte meldet den Beginn der Schließ-Folge (Schritt 0, auch ohne Animation) mit `Host.nachweis_folge_begonnen(t_z)`; der Host gibt sie im selben Bild an den Nachweis weiter, der Bereit auf Gesehen setzt. Die Meldung berührt weder Kernzustand noch Prüfsumme, nur Verwaltungsdaten des Nachweises, und ist idempotent. Die Liste ist abgeschlossen; die Karte hält keine Referenz auf den Nachweis (Architektur-Scan). Status bleibt Accepted; Nachtrag vom Nutzer freigegeben am 2026-12-20 („Ja, 4a und 3c“).

### 3. Zeitraffer über `EreignisstromPort` mit Gegendruck

- Der Zeitraffer meldet sich beim Lauf-Beginn als Abnehmer an (`abonnieren(zeitraffer_us)`) und meldet je Bild `t_lauf_melden(t_lauf)` (ZR Regel 3 und 4, Kern Regel 24).
- **`zeitraffer_us` beim Abonnieren (W-E).** Der Zeitraffer übergibt mit `abonnieren` die Abspieldauer `zeitraffer_us` = `lauf_ms` · 1000, also 2 000 000 bis 5 000 000; 0 bedeutet Überspringen (ZR F6, Kern Z.376). Der Kern bemisst damit den Puffer nach `ereignis_puffer = 0, wenn zeitraffer_us = 0; sonst min(N_e, puffer_max)` (Kern Z.369). Kern Z.458 nennt `zeitraffer_us` als Wert, den der Zeitraffer an den Kern gibt; ohne diesen Parameter erreichte er den Kern nicht.
- Er entnimmt Ereignisse im Pull-Verfahren je Bild (`entnehmen(max_n)` als `PackedInt64Array`, 6 Werte je Ereignis), nicht über ein Signal je Ereignis. So bleibt die Bildzeit begrenzt.
- Ein Tipp, Überspringen oder reduzierte Bewegung führt zu `abmelden()`; der Kern leert den Puffer und hebt die Grenze auf (ZR Regel 7).
- Der Kern hängt dabei nicht vom Zeitraffer ab: `EreignisstromPort` ist ein Port des Kerns, und `t_lauf` ist ein Wert, den ein beliebiger Abnehmer meldet. Das ist eine **Folge-Änderung Kern L111 und L114**.
- Das Signal „Öffnen“ und den Nachholfortschritt liest der Zeitraffer aus `kern_status()`.

**Inhalt des Ereignisstroms.** Der Strom gibt die Ereignisse des Hauptverlaufs geordnet aus (Kern Regel 24). Forks schreiben nicht hinein (Kern Regel 25, AC-34). Ereignisse (klein) Regel 14 bestätigt das für die eigenen Arten („wie alle Kern-Ereignisse“). Die GDDs verlangen namentlich diese Einträge:

| Eintrag | Besitzer | Wofür der Abnehmer ihn liest | Fundstelle |
|---|---|---|---|
| `ankunft` (Phase 40) | Schiffe und Reisen | Ankunftspunkt je Ankunft eines eigenen Schiffs im Streifen | ZR Regel 6; Schiffe Z.110 |
| `ereignis_planen`, `ereignis_beginn`, `ereignis_ende` | Ereignisse (klein) | Ankündigung, Beginn und Ende; Ereignis-Klammer im Streifen (höchstens zwei Spuren) | Ereignisse Regel 14 (Z.38), AC-17, AC-21, AC-27; ZR Regel 6, Z.96, Z.275 (TR-ereignisse-009) |
| `stichtag` (Phase 50, Quelle ist das Konto, 06:00 und 18:00) | Wirtschaft und Abrechnung | Stichtags-Marke im Streifen, nur bis 7 Tage Abwesenheit | Wirtschaft Regel 9 (Z.54), Z.100, Z.338; ZR Regel 6, Z.173 (TR-wirtschaft-009) |
| KI-Kommandos `linie_kaufen` und `region_erschliessen` | KI-Reederei | kein Zeichen im Streifen und keine Zeile aus dem Strom (siehe unten, „Kommandos im Strom“); sie stehen im Strom, weil KI und ZR es verlangen | KI Z.364; ZR Z.97, Z.276 (TR-ki-011) |

- Endet ein abgelehntes Ereignis ohne `ereignis_ende` im Strom, liest das Logbuch „Beendet“ aus der Lesesicht von Ereignisse (klein) (Ereignisse Z.210, ZR Z.368).
- Die Zeilen des Logbuchs kommen aus den Zusammenfassungen des Kerns, nicht aus dem Strom und unabhängig vom Puffer (Kern Regel 24, ZR Regel 18). Deshalb ergeben Zuschauen und Überspringen ein byte-gleiches `logbuch` (ZR AC-13, TR-zeitraffer-008).
- **Entscheidung: Was im Strom steht (2026-12-11, Architektur-Review 2026-12-10, Weg (a)).** Im Strom stehen alle Ereignisse des Hauptverlaufs (Kern Regel 24), auch Arten ohne namentlichen Abnehmer, und von den Kommandos **nur** die KI-Kommandos `linie_kaufen` und `region_erschliessen` (KI Z.364, ZR Z.97 und Z.276). Spielerkommandos und alle übrigen KI-Kommandos (`kredit_aufnehmen`, `takt_setzen`, `schiffszahl_setzen`, `schiff_kaufen`, `kai_kaufen` und weitere) stehen nicht im Strom. Kommandos aus einem Fork stehen ebenso wenig darin wie dessen Ereignisse (Kern Regel 25, KI AC-34).
- **Kommandos im Strom: Abnehmer-Zweck.** Der Zeitraffer liest die beiden KI-Kommandos für keine sichtbare Ausgabe: Der Streifen zeigt keine KI-Zeichen (ZR Regel 6), und die KI-Zeilen von Rückkehr-Ansicht und Logbuch („Südkreuz erschließt Afrika.“, „Südkreuz eröffnet Santos – Dakar.“) entstehen aus den Zusammenfassungen des Kerns, unabhängig vom Puffer (ZR Regel 18, KI Z.413, KI AC-48). Diese ADR erfindet keinen Zweck. Die beiden Einträge bleiben im Strom, weil zwei Approved-GDDs sie verlangen und die Kosten klein sind: höchstens ein KI-Zug je KI-Konto und Stunde (`ki_zug`), also wenige Einträge zu 48 Bytes je Spielstunde. Kommandos zählen nicht gegen `ereignisse_je_sekunde_max` (ADR-0001). Der Ausschluss von `kredit_aufnehmen` passt zu KI AC-48 („für den Kredit gibt es keine Zeile“). Ob die beiden Einträge bleiben oder samt Wortlaut in ZR Z.97/Z.276 und KI Z.364 entfallen, ist eine Nutzerentscheidung; bis dahin gilt „bleiben“.
- **Folge-Änderung Kern Regel 24:** Regel 24 spricht nur von Ereignissen, der Kern schreibt aber auch die beiden KI-Kommandos in den Strom (siehe „GDD-Folge-Änderungen“).
- **Die 6 Werte je Eintrag.** Ein Eintrag besteht aus 6 Ganzzahlen in einem gepackten Array, `bytes_je_ereignis` 48 (Kern Z.378). Die Abnehmer brauchen laut GDDs die Spielsekunde, die Art und eine Kennung (Ereignisse AC-17: Folge „(Sekunde, Art, Kennung)“; AC-21: Kennung „(W, 5)“) sowie für `ankunft` den Besitzer, weil nur eigene Schiffe einen Punkt erhalten (ZR Regel 6). Der Ordnungsschlüssel der Warteschlange ist (Zeit, Phase, Quelle, Nummer) (Kern Regel 5).
- **Entscheidung: Belegung der 6 Werte (2026-12-11; vorher Vorschlag in dieser ADR).**

  | Wert | Bedeutung | Regel |
  |---|---|---|
  | 0 | Spielsekunde t | wie im Ordnungsschlüssel |
  | 1 | Art | Ereignis: Ereignisart-ID nach ADR-0005 §5 (0 bis 65 535). Kommando: 65 536 + Kommandoart-Nummer. Die beiden Bereiche überschneiden sich so nie. |
  | 2 | `quelle` des betroffenen Stammobjekts | 0, wenn die Art kein Stammobjekt hat |
  | 3 | `besitzer` | 0 für die Welt (ADR-0005 §6) |
  | 4, 5 | artabhängige Nutzwerte | 0, wenn die Tabelle unten nichts nennt |

  | Art | Wert 2 | Wert 3 | Wert 4 | Wert 5 |
  |---|---|---|---|---|
  | `ankunft` | `quelle` des Schiffs | Besitzer des Schiffs | Hafen | 0 |
  | `ereignis_planen`, `ereignis_beginn`, `ereignis_ende` | `quelle` des Weltplans (W) | 0 | Ereignisnummer k; Beginn und Ende desselben Ereignisses tragen dasselbe (W, k) und bilden so die Klammer | 0 |
  | `stichtag` | `quelle` des Kontos | Besitzer des Kontos | 0 | 0 |
  | `linie_kaufen` (KI) | `quelle` der neuen Linie (KI AC-40) | KI-Besitzer (2 bis 4) | Hub | Ziel |
  | `region_erschliessen` (KI) | 0 (vergibt keine `quelle`, KI AC-40) | KI-Besitzer (2 bis 4) | Region | 0 |
  | alle übrigen Ereignisarten | `quelle` des Stammobjekts, das die Warteschlange als Quelle führt | dessen Besitzer | 0 | 0 |

  Phase und Nummer stehen nicht im Eintrag, weil der Strom schon geordnet ist. Weil jedes Konto einen eigenen Stichtag hat, stehen je Stichtag ein Eintrag je Konto im Strom (Spieler und jede KI). Der Zeitraffer zeichnet nur Einträge mit Wert 3 = 1 als Stichtags-Marke bzw. Ankunftspunkt (ZR Regel 6, „eigene“). Die Kommandoart-Nummern legt ADR-0005 Abschnitt 4 fest (Tabelle „Kommandoart-Nummern“, fest seit Accepted); im Strom steht 65 536 + Nummer, also `linie_kaufen` als 65 576 und `region_erschliessen` als 65 579.

  > **Nachtrag 2026-12-22, freigegeben vom Nutzer (Besitzer je Zeichenart).** Der Satz „Der Zeitraffer zeichnet nur Einträge mit Wert 3 = 1“ gilt nur für die Zeichenarten, die ZR Regel 6 an „eigene“ bindet: Ankunftspunkt (`ankunft`) und Stichtags-Marke (`stichtag`). Ereignisse gehören der Welt und tragen Wert 3 = 0 (Tabelle oben); mit einer Prüfung auf Wert 3 = 1 entstünde nie eine Ereignis-Klammer. Der Zeitraffer prüft den Besitzer deshalb je Zeichenart: `ereignis_beginn` und `ereignis_ende` werden mit jedem Besitzer, also auch mit Besitzer 0, zur Klammer (ZR Regel 6, „je während der Abwesenheit aktivem Ereignis“). Ein Ereignis, das beim geladenen Stand schon aktiv ist, hat keinen `ereignis_beginn` im Strom; seine Klammer beginnt am Lauf-Beginn und kommt aus der Lesesicht von Ereignisse (klein) zum Snapshot des geladenen Stands (Ereignisse Regel 13, ZR Dependencies). Ein `ereignis_ende` im Strom schließt sie über dieselbe Kennung (W, k). Belegung der 6 Werte und Inhalt des Stroms bleiben unverändert.

### 3a. Logbuch-Zusammenfassungen des Kerns (Nachtrag 2026-12-21)

Anlass: §3 und ADR-0005 §7 nannten „Zusammenfassungen“, legten aber weder Inhalt noch Ort im Kern noch Lesemethode fest. Zeitraffer/010 (TR-zeitraffer-008, ZR AC-13, Simulationskern AC-31 Teil AC-B1) war deshalb blockiert.

1. **Ort.** Der Hauptverlauf führt einen Ring `LogbuchZusammenfassungen` (geplant `src/kern/logbuch_zusammenfassungen.gd`). Ein `KernFork` hat keinen; Forks schreiben nie hinein (Kern Regel 25, ADR-0001 Entscheidung 4).
2. **Füllung.** Der Kern füllt den Ring an derselben Stelle, an der er Einträge in den Ereignisstrom gibt (`ereignis_lauf.gd`, nach dem Lauf eines Ereignisses bzw. Kommandos), aber **unabhängig davon, ob ein Abnehmer angemeldet ist, und unabhängig vom Puffer des Stroms**. Deshalb ergeben Zuschauen und Überspringen dieselben Zeilen (ZR Regel 18, AC-13).
3. **Inhalt.** Nur diese Arten (ZR Regel 17):
   - `stichtag`, nur das Konto des Spielers (Besitzer 1);
   - `ereignis_planen`, `ereignis_beginn`, `ereignis_ende`;
   - die KI-Kommandos `linie_kaufen` und `region_erschliessen` (Besitzer 2 bis 4).

   Kein Kredit, keine Spielerkommandos, keine Ankünfte.
4. **Format.** 6 Ganzzahlen je Eintrag mit derselben Belegung wie im Strom (§3, Tabelle der 6 Werte), mit einer Abweichung: Bei `stichtag` trägt Wert 4 den **Saldo der Periode** (Geld roh), Wert 5 bleibt 0.
5. **Saldo (Entscheidung des Nutzers vom 2026-12-21, Wahl A).** Den Saldo kennt nur Wirtschaft und Abrechnung. Der Kern fragt nach dem Lauf eines Ereignisses einer der Arten aus Punkt 3 den optionalen Hook `logbuch_werte(ereignis) -> PackedInt64Array` des besitzenden Fachsystems ab (ADR-0005 §7 und Key Interfaces). Liefert der Hook ein leeres Array, bleiben Wert 4 und 5 wie im Strom. Wirtschaft liefert für `stichtag` `[saldo, 0]` aus der eben abgeschlossenen Periode. Der Hook liest nur und wirkt nicht auf Zustand oder Prüfsumme.
6. **Lesen.** Drei neue Methoden an `LesesichtPort` (Key Interfaces): `zusammenfassungen_lesen(ab_folge, max_n)`, `zusammenfassungen_ende()` und `zusammenfassungen_verworfen()`. Lesen löscht nichts; der Zeitraffer merkt sich die nächste Folgenummer selbst.
7. **Obergrenze.** Ring mit `zusammenfassungen_max` Einträgen (Klasse B, Kern-Regeldaten, Start 256 = 2 · `logbuch_zeilen_max`, rund 12 KB). Ist er voll, fällt der älteste Eintrag, und der Zähler `verworfen` steigt. Der Zeitraffer setzt dann das Kennzeichen „verworfen“ (ZR F7, Edge Cases).
8. **Nicht Zustand.** Der Ring gehört nicht zum Simulationszustand und nicht zur Prüfsumme und wird nicht gespeichert. Nach dem Laden entstehen die Einträge ab der Spielzeit des Platzes beim Nachholen neu, denn das Nachholen ist deterministisch.
9. **Keine Doppelten nach dem Laden.** Der Zeitraffer übernimmt vor jedem Sichern alle offenen Zusammenfassungen in `logbuch`, also in `EigenabschnittQuelle` vor der Abgabe des Abschnitts (ADR-0002 §15). Dann enthält der gesicherte Platz genau die Zeilen bis zu seiner Spielzeit, und das Nachholen erzeugt nur spätere.
10. **Neue Welt.** Bei einer Gründung leert der Kern den Ring, und die Folgenummer beginnt bei 0 (wie `logbuch`, ADR-0002 §15).
11. **Headless.** Der Kern sammelt auch headless und im Golden-Run, damit Simulationskern AC-31 und AC-B1 dort prüfbar sind; dort liest nur niemand. Die Kosten liegen bei etwa 9 Einträgen je Spieltag.

**Verworfene Alternative (B).** Der Kern legt bei `stichtag` keinen Saldo ab, und der Zeitraffer liest ihn aus einer Periodenhistorie in der Lesesicht von Wirtschaft. Das braucht eine Historie über 7 Tage (14 Perioden) im Wirtschaftszustand und ändert damit die Prüfsumme. Der Nutzer hat am 2026-12-21 A gewählt.

### 4. Log-Lesesicht für die Test-Messung

- Die Test-Messung liest Käufe mit Spielzeit über `LesesichtPort.log_lesen(ab_index, max_n)`, eine Lesesicht mit Kopien der Log-Einträge (`architecture.md` Data Flow 7). Sie sendet nichts.
- Der Architektur-Scan aus TM AC-2 unterscheidet Lesen (`log_lesen`) und Schreiben (`KommandoPort`). Das ist eine **Folge-Änderung TM L61**.

### 5. Render-on-Demand der Karte

- `application/run/low_processor_mode` ist dauerhaft an (ADR-0003). Die Karte ruft `queue_redraw()` nur in diesen Fällen auf:
  - neue `snapshot_id` mit sichtbarer Änderung;
  - ein Übergang läuft (Tween);
  - ein Finger zieht;
  - Bewegungstakt im Leerlauf nach der Formel `bildrate` (KN): `welle_fps` mit eigenem fahrendem Rumpf im Bild, sonst `rumpf_fps` bei irgendeinem fahrenden Rumpf, sonst 0.
  - Takt der Belebung nach der Formel `bildrate` (KN, `rate_zier`): `zier_fps`, solange sich Belebung nach KN Regel 17 bewegt und im Bild ist, sonst 0. Er ruft `queue_redraw()` nur auf den Zier-Knoten oder ändert nur deren Lage und Shader-Parameter, nie auf dem Knoten der Karte selbst. Einzige Ausnahme: Schaukeln stehende eigene Rümpfe (KN Regel 23), zeichnet auch die Karte in diesem Takt neu. (Nachtrag 2026-12-24)
  - Eröffnungsfahrt: Solange Einstieg die Szenen E2 bis E4 zeigt, gilt die gezeigte Zeit als Übergang (siehe unten). (Nachtrag 2026-12-24)
- Den Bewegungstakt rechnet die Karte als ganzzahligen Abstand in Millisekunden (`1000 / welle_fps` bzw. `1000 / rumpf_fps`) und zählt ihn mit der Bildzeit `delta`. `rumpf_fps` ist im GDD ein Bruchwert (0,2 bis 2). In der Datei steht er nach ADR-0004 Abschnitt 2 als Ganzzahl in Tausendsteln unter `rumpf_fps_milli` (Startwert `"1000"`, Bereich 200 bis 2 000); der Abstand ist `1 000 000 / rumpf_fps_milli` ms, ganzzahlig geteilt.
- **Belebung (Nachtrag 2026-12-24).** Bewegte Zier liegt in eigenen CanvasItems zwischen Meer und Land, zwischen Land und fremden Linien sowie zwischen eigenen Routen und Häfen (KN Regeln 17 und 23). Sie steht nicht in der Zeichenliste, liest höchstens den Snapshot und schreibt nie. Ihr Takt ist ein ganzzahliger Abstand `1000 / zier_fps` ms, gezählt mit `delta`. Sind Bewegungstakt und Zier-Takt beide aktiv, richtet sich der langsamere nach den Bildern des schnelleren; die Raten addieren sich nicht. Die Phase kommt aus einer eigenen Zier-Uhr, die nur mit `delta` läuft und als Wert an Zeichnung oder Shader geht. Die eingebaute Shader-Zeit `TIME` wird nicht verwendet, weil Tests feste Bilder brauchen. Bildrate und Akku am iPhone sind nicht gemessen (KN OQ-11).
- **Eröffnungsfahrt (Nachtrag 2026-12-24).** Solange Einstieg die Szenen E2 bis E4 zeigt, gilt die gezeigte Zeit als Übergang: Die Karte ruft `queue_redraw()` je Bild. Das Startschiff steht dabei an seinem Ort zur gezeigten Zeit, alles andere bleibt beim aktuellen Snapshot. Das ist die einzige Ausnahme von „ein Bild, ein Stand“ (KN Regeln 2 und 21). Einstieg hält weiter keinen `KommandoPort`.
- Zwischen zwei Snapshots interpoliert die Karte nur fahrende Rümpfe (KN Regel 9).
- **Zusammenspiel mit ADR-0003:** Die Karte weiß im Bild N, ob sie im Bild N+1 zeichnen wird (Ziehen, Übergang, Bewegungstakt oder Zier-Takt fällig). Sie meldet das mit `Host.zeichnen_angekuendigt(true)`. Der Host rechnet dann mit `render_us` statt `render_leer_us`. Ein Rechentakt ohne Zeichnen bleibt Sache des Hosts; die Karte erzwingt nie ein Bild, um den Kern rechnen zu lassen.
- Im versteckten Tab zeichnet die Karte nichts, weil die Schleife steht. Nach der Rückkehr und bei einem Snapshot, der in der Zeit zurückspringt, erscheint das neue Bild ohne Übergang (KN Edge Cases).
- **Antwortbudget auf Tippen: 100 ms.** Auf einen Tipp steht die sichtbare Antwort höchstens 100 ms nach dem Tipp. Gemessen wird vom Touch-Ereignis bis zum ersten Bild mit sichtbarer Antwort, im Web-Build auf dem iPhone 18 Pro; berichtet wird das Maximum, die Werte liegen als JSON in `production/qa/evidence/` (FN AC-68; EG AC-39 mit 20 Tipps). Das gilt für Stufe und Bestätigen (LN Z.330, AC-74), Hafen-Panel und Linienfilter (FN Z.332, AC-68), Plus, Minus und „Auf Bedarf“ (Schiffe Z.391, AC-58), eine Wahl im Fach (EG Z.396, AC-39), jede Schaltfläche der Wirtschaft (WA Z.392, Z.786) und das erste Bild des Brennpunkte-Sheets (BM AC Z.625). Die Antwort kommt vom Bedienelement und wartet nicht auf den Kern (LN Z.330); sie liest aus dem Snapshot des Bildes (Abschnitt 1). Ein Kommando wartet weiter auf die Journal-Bestätigung (Abschnitt 2; Schiffe AC-58). Den Messweg beschreibt ADR-0008 Abschnitt 7.
- **Schiffe AC-62 misst die Zeichen-Fähigkeit, nicht die Leerlauf-Rate (W-D).** AC-62 verlangt mit 150 eigenen fahrenden Rümpfen mit Heckwelle mindestens 3 564 Bilder in 60 s (TR-schiffe-008). Im Leerlauf zeichnet die Karte mit eigenem fahrendem Rumpf im Bild nur mit `welle_fps` (siehe oben). AC-62 misst deshalb, wie viele Bilder die Karte bei erzwungenem Zeichnen schafft, also wenn der Testaufbau sie dauerhaft zeichnen lässt (Ziehen oder erzwungenes Zeichnen). Die Leerlauf-Rate misst AC-62 nicht.
- **Entscheidung: Erzwungenes Zeichnen für AC-62 über den Seam `KarteSeams.zeichnen_erzwingen` (2026-12-11, Architektur-Review 2026-12-10, Weg (a)).** Kein simuliertes Ziehen.
  - **Signatur:** `KarteSeams.zeichnen_erzwingen(an: bool) -> void`. Die Klasse `KarteSeams` liegt unter `src/anzeige/karte/` und ist nach ADR-0008 §6 vom fachlichen Code der Karte getrennt.
  - **Wirkung bei `an = true`:** Die Karte ruft in jedem `_process` `queue_redraw()` auf und meldet in jedem Bild `Host.zeichnen_angekuendigt(true)`, sodass der Host mit `render_us` statt `render_leer_us` rechnet. Nur so misst die Bedingung „laufende Prognose bei vollem `scheiben_budget_us`“ das echte Bildbudget. Kamera, Snapshot-Regel und Interpolation bleiben unverändert; die Szene bleibt dieselbe. Bei `an = false` gilt wieder der Bewegungstakt oben.
  - **Bauausschluss:** Der Seam wirkt nur im **Messbau** (Web-Export für Messungen am Gerät, ADR-0008 §7). Der Host liest dazu beim Start ein Feature-Tag des Messbau-Export-Presets (`OS.has_feature("messbau")`) und setzt beim Aufbau der Karte den Schalter `messbau` an `KarteSeams` (wie `KernEinstellungen.messbau`, ADR-0003 §1, ADR-0008 §7). Die Karte selbst ruft `OS.has_feature` nicht auf. **Messbau, nicht Testbau (2026-12-11, Architektur-Review 2026-12-11, I1):** Der Seam hängt nur an `messbau`. Im Messbau ist `testbau` aus; die Messung von AC-62 läuft also ohne Invariantenprüfung, ohne Prüfsummenvergleich und ohne andere Seams. Im Spieler-Preset fehlt das Tag; dort kehrt `zeichnen_erzwingen` sofort ohne Wirkung zurück. Der Scan-Test aus ADR-0008 §6 prüft, dass `zeichnen_erzwingen` außerhalb von `KarteSeams` und der Messbau-Steuerung nicht genannt wird; die Ausnahme „Messbau-Steuerung“ steht seit 2026-12-11 auch in ADR-0008 §6. Die Messbau-Steuerung ist die Klasse `MessbauSteuerung` in `src/host/messbau_steuerung.gd`, die der Host nur im Messbau erzeugt (ADR-0003 §1; 2026-12-11, Re-Review R4).
  - **Seam-Zeile (nach ADR-0008 §6 „im ADR des Systems“):** Karte | `zeichnen_erzwingen(an)` | Schiffe AC-62, TR-schiffe-008.
  - **Warum kein simuliertes Ziehen:** Ziehen verschiebt die Kamera in jedem Bild; AC-62 verlangt aber „dieselbe Szene“ mit und ohne Heckwelle. Dazu bräuchte es eingespeiste Touch-Ereignisse in echtem Safari auf dem iPhone, die Playwright am Gerät nicht liefert.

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

Die spätere ADR „Web-Plattform-Bündel“ entscheidet: Zoom und Gesten sperren (KN OQ-4), Safe Area (EO OQ-1), Systemgeste Zurück (EO OQ-2), Bildschirmtastatur (EO Regel 13 gegen das Namensfeld der Identität), iOS-Erkennung, `prefers-reduced-motion` und AccessKit im Web, Schriftskalierung mit der Systemschrift bis 200 % (TR-einstieg-010), Erkennung des Querformats (TR-oberflaeche-011) und den Geräte-Speicher für Geräte-Einstellungen (EO Regel 24, TR-oberflaeche-013).

Die Vorgaben der GDDs dazu stehen schon fest (UX-Review 2026-12-09, UR2, UR4):

- **Quelle der reduzierten Bewegung** ist das Feld „Bewegung reduzieren“ im Sheet „Darstellung“ (EO Regeln 8 und 24) mit System / An / Aus. „System“ ist die Vorgabe und folgt `prefers-reduced-motion`, „An“ gilt immer, „Aus“ nie. Karte, Zeitraffer und EO lesen nur den wirksamen Wert (TR-karte-011, TR-zeitraffer-011); ein Umschalten wirkt sofort beziehungsweise ab dem nächsten Übergang.
- **Geräte-Speicher:** Die Einstellung liegt außerhalb des Spielstands, steht weder im Export noch in der Welt-Datei und bleibt bei „Neue Welt“ und Import erhalten. Fehlt der Eintrag oder ist er ungültig, gilt „System“. Kann der Speicher die Wahl nicht schreiben, wirkt sie trotzdem sofort und gilt bis zum Neuladen; die Lesezeile lautet dann „Gilt nur bis zum Neuladen.“ (EO AC-46).
- **Offen für das Bündel:** Ort und Technik des Geräte-Speichers (getrennt von Plätzen und Journal des `SpeicherPort`, ADR-0002) und ob der Web-Build `prefers-reduced-motion` auf iPhone und Android zuverlässig liest und Änderungen live meldet (ZR OQ-5).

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
## Snapshot (2026-12-11, Re-Review R7): unveränderlicher Stand eines Verlaufs am Ende einer Scheibe (Abschnitt 1).
## Hauptverlauf und KernFork liefern denselben Typ (ADR-0001 Entscheidung 4).
class_name Snapshot extends RefCounted
var snapshot_id: int                               # streng steigend je Verlauf; nie −1 (−1 nur bei Lesesichten aus dem LesesichtRegister, ADR-0005 Abschnitt 3)
var spielzeit_s: int                               # Spielzeit des Stands
func sicht(schluessel: StringName) -> Lesesicht    # Lesesicht des Fachsystems mit diesem Zustandsschlüssel (ADR-0005 Abschnitt 3)

@abstract
class_name LesesichtPort extends RefCounted
@abstract func snapshot() -> Snapshot                        # unveränderlich, snapshot_id streng steigend
@abstract func kern_status() -> KernStatus                   # zustand, grund, arbeit_offen, oeffnen_seit, fortschritt
@abstract func log_lesen(ab_index: int, max_n: int) -> Array[LogEintrag]   # Kopien, nur Lesen
# Nachtrag 2026-12-21 (§3a): Logbuch-Zusammenfassungen; nur der Hauptverlauf führt sie, ein Fork liefert leer und 0.
## Kopien der Zusammenfassungen ab Folgenummer ab_folge, höchstens max_n Einträge zu 6 Werten (§3a Punkt 4).
@abstract func zusammenfassungen_lesen(ab_folge: int, max_n: int) -> PackedInt64Array
## Folgenummer hinter dem neuesten Eintrag; streng steigend je Hauptverlauf, nach einer Gründung ab 0.
@abstract func zusammenfassungen_ende() -> int
## Zahl der Einträge, die der Ring überschrieben hat, bevor sie gelesen wurden.
@abstract func zusammenfassungen_verworfen() -> int

@abstract
class_name EreignisstromPort extends RefCounted
@abstract func abonnieren(zeitraffer_us: int) -> bool        # zeitraffer_us = lauf_ms · 1000; 0 = Überspringen (Kern Z.369)
@abstract func t_lauf_melden(t_lauf: int) -> void
@abstract func entnehmen(max_n: int) -> PackedInt64Array     # 6 Werte je Eintrag (Abschnitt 3):
	# [0] t, [1] Art (Ereignisart-ID 0..65535 | 65536 + Kommandoart-Nummer),
	# [2] quelle, [3] besitzer, [4] [5] artabhängig (ankunft: Hafen; ereignis_*: k;
	# linie_kaufen: Hub, Ziel; region_erschliessen: Region; sonst 0).
	# Im Strom: alle Ereignisse des Hauptverlaufs und nur die KI-Kommandos
	# linie_kaufen und region_erschliessen.
@abstract func abmelden() -> void

# Seam der Karte (Abschnitt 5); wirkt nur im Messbau, sonst sofort ohne Wirkung
class_name KarteSeams extends RefCounted
var messbau: bool = false                          # vom Host beim Aufbau gesetzt (ADR-0003 §1); nicht testbau
func zeichnen_erzwingen(an: bool) -> void          # an: queue_redraw() und zeichnen_angekuendigt(true) je Bild

# Darstellung → Host (ADR-0003)
func bildkosten_anmelden(us: int) -> void
func zeichnen_angekuendigt(ja: bool) -> void
# Gründungsblatt bzw. Bestätigungsstreifen „Neue Welt“ nach der Bestätigung (ADR-0003 §2, ADR-0001 Entscheidung 7);
# merkt die Gründung für den Beginn des nächsten _process vor; false, wenn schon eine vorgemerkt ist oder läuft
func gruendung_bestaetigen(name: String, hausfarbe: StringName, heimathafen: int) -> bool
# Nachtrag 2026-12-20 (ADR-0015, Lücke 3): Karte hat Schritt 0 der Schließ-Folge für Fenster t_z begonnen;
# der Host gibt das an den Nachweis weiter. Keine Wirkung auf Kernzustand oder Prüfsumme.
func nachweis_folge_begonnen(t_z: int) -> void
```

### Implementation Guidelines

- Jeder Darstellungsknoten **muss** in einem Bild nur aus einem einzigen Snapshot lesen.
- Nur die EO **darf** eine Referenz auf `KommandoPort` halten.
- Nur die Entscheidungs-Oberfläche **darf** eine Referenz auf `PrognosePort` halten (ADR-0006 §2).
- Die Entscheidungs-Oberfläche **muss** sich die zuletzt von `PrognosePort.lauf_anfordern` erhaltene Anforderungsnummer merken. Eine Lesesicht der Prognose mit gleicher oder größerer Nummer ist aktuell und wird angezeigt (die größere stammt vom selbst gestarteten Lauf nach dem Bestätigen); eine kleinere ist veraltet und **darf nicht** angezeigt werden. Die Nummer beginnt nur nach einem Neuladen der Seite bei 1 und läuft über eine Gründung weiter (ADR-0006 §2, „Anforderungsnummer“; 2026-12-11, Re-Review R6).
- Die Darstellung **muss** die Hausfarbe über `identitaet_lesen().hausfarbe_hex` lesen und **darf nie** selbst Schlüssel in Hex umrechnen; ist die Lesesicht leer, gilt Minze `#40D0B0` (Reederei-Identität Edge Cases).
- Eine neue Welt **darf nur** über `Host.gruendung_bestaetigen` angestoßen werden, und nur aus der Bestätigung im Gründungsblatt oder im Bestätigungsstreifen „Neue Welt“; Abbrechen ruft den Dienst nie auf (Reederei-Identität AC-13).
- Die Darstellung **darf nie** Kern-Interna, den Spielstand-Adapter oder `JavaScriptBridge` direkt nutzen.
- Die Karte **darf nie** je Bild oder beim Ziehen eine Platzwahl starten (KN AC-14).
- Ein Platzwahl-Schritt **muss** vorher mit `bildkosten_anmelden` angemeldet werden.
- Eingabecode **darf nie** `event.device == 0` oder Touch-Index 0 annehmen.
- Der Zeitraffer **muss** Ereignisse im Pull-Verfahren entnehmen und `t_lauf` in jedem Bild melden, solange er angemeldet ist.
- Der Zeitraffer **muss** den Besitzer je Zeichenart prüfen: nur Ankunftspunkt und Stichtags-Marke verlangen Wert 3 = 1, Ereignis-Klammern nie (§3, Nachtrag 2026-12-22).
- Der Zeitraffer **muss** Logbuch-Zeilen nur aus `zusammenfassungen_lesen` bilden, nie aus dem Strom; Ausnahme bleibt „Beendet“ ohne `ereignis_ende` aus der Lesesicht von Ereignisse (klein) (§3a, Nachtrag 2026-12-21).
- Der Zeitraffer **muss** vor jeder Abgabe des Abschnitts `logbuch` alle offenen Zusammenfassungen übernehmen (§3a Punkt 9).
- Der Kern **darf nie** den Ring `LogbuchZusammenfassungen` in die Prüfsumme oder in den Platz schreiben (§3a Punkt 8).

> **Nachtrag 2026-12-19:** Zur Regel über die Hausfarbe gilt eine Ausnahme, siehe ADR-0014 Entscheidung 5: Das Gründungsblatt liest die Hex-Werte seiner Tupfen aus `IdentitaetGruendungsdaten.hausfarbe_hex`; jede andere Anzeige der Hausfarbe liest weiter nur `identitaet_lesen().hausfarbe_hex`. Die Schließzeiten des Nachweises erhält die Darstellung nur über `NachweisSchliesszeiten` (ADR-0013 Implementation Guidelines).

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

- Sechs Folge-Änderungen in Approved-GDDs (Kern Z.458, Kern L111/L114, TM L61, Karte Regel 11/AC-34, Karte Tuning, Zeitraffer Regel 3 und Z.92); die Liste steht unter „GDD-Folge-Änderungen“.

## Risks

- **Platzwahl dauert deutlich länger als 16 ms.** *Gegenmaßnahme:* Mehr Schritte; liegt die Verzögerung über 150 ms, entscheidet der Nutzer über eine einfachere Platzwahl.
- **Der doppelte Fokus zeigt beim Tippen einen Fokusring.** *Gegenmaßnahme:* `grab_focus(true)` und eigener Druckzustand; UI-Spike.
- **Nachgebildete Maus-Ereignisse tragen im Web eine andere Geräte-ID.** *Gegenmaßnahme:* Die Karte verarbeitet nur Touch-Typen; Maus nur auf dem Desktop mit `DEVICE_ID_MOUSE`.
- **Snapshot-Erzeugung ist teuer.** *Gegenmaßnahme:* Nur bei geändertem Zustand; Packed Arrays mit Copy-on-Write (Spike 2: flache Kopie 4 µs).

## GDD Requirements Addressed

| GDD System | Requirement | How This ADR Addresses It |
|------------|-------------|--------------------------|
| TR-karte-001 | Karte liest nur Lesesichten, schreibt nie | Abschnitte 1 und 2; Architektur-Scan |
| TR-karte-002 | Ein Bild, ein Snapshot; Interpolation nur fahrender Rümpfe | Abschnitte 1, 5 und 6 |
| TR-karte-003 | Render-on-Demand mit `welle_fps`, `zier_fps`, `rumpf_fps`, 0 | Abschnitt 5 |
| TR-karte-004 | Nur der erste Finger, Touch-ID merken | Abschnitt 7 |
| TR-karte-006 | Platzwahl nur bei geänderter Geometrie, ≤ 16 ms | Abschnitt 6 |
| TR-karte-007 | ≥ 55 FPS beim Ziehen, Treffer im selben Bild | Abschnitte 5 bis 7; Leerlauf ohne Takt-Deckel (ADR-0003) |
| TR-karte-010 | Versteckter Tab zeichnet nichts, Rückkehr ohne Übergang | Abschnitt 5 |
| TR-engpass-010, TR-fracht-011, TR-liniennetz-012, TR-wirtschaft-010, TR-schiffe-012, TR-brennpunkte-009 | Sichtbare Antwort auf Tippen in höchstens 100 ms | Abschnitt 5, Antwortbudget; Messweg ADR-0008 Abschnitt 7 |
| TR-schiffe-008 | 150 fahrende Rümpfe mit Heckwelle ≥ 3 564 Bilder in 60 s | Abschnitt 5: misst die Zeichen-Fähigkeit bei erzwungenem Zeichnen über `KarteSeams.zeichnen_erzwingen(an)`, nur im Messbau; nicht die Leerlauf-Rate |
| TR-zeitraffer-002 | Abnehmer am Ereignisstrom, `t_lauf` je Bild | Abschnitt 3; Inhalt und Belegung der 6 Werte entschieden |
| TR-zeitraffer-003 | `zeitraffer_us` = `lauf_ms` · 1000 geht an den Kern, 0 heißt Überspringen | Abschnitt 3, `abonnieren(zeitraffer_us)` |
| TR-zeitraffer-008 | Logbuch-Zeilen aus den Zusammenfassungen, unabhängig vom Puffer | Abschnitt 3, Inhalt des Ereignisstroms |
| TR-ereignisse-009 | Alle drei Ereignisarten im Ereignisstrom | Abschnitt 3, Inhalt des Ereignisstroms; Belegung der 6 Werte entschieden (Kennung (W, k) in Wert 2 und 4) |
| TR-wirtschaft-009 | Stichtage im Ereignisstrom (Teil Ereignisstrom; die Lesesicht je Konto regelt ADR-0005) | Abschnitt 3, Inhalt des Ereignisstroms; ein Eintrag je Konto, Besitzer in Wert 3 |
| TR-ki-011 | `linie_kaufen` und `region_erschliessen` der KI im Ereignisstrom | Abschnitt 3: nur diese beiden Kommandos stehen im Strom, Wert 1 = 65 536 + Kommandoart-Nummer; Spielerkommandos und übrige KI-Kommandos nicht |
| TR-zeitraffer-006 | Tipp beendet den Lauf: Abnehmer ab, Puffer leer | Abschnitt 3 |
| TR-zeitraffer-009 | Kein Lauf-Bild über 33 ms | Abschnitt 6 (gekürzte Scheibe) |
| TR-zeitraffer-012 | Live-Region `accessibility_live` | Abschnitt 7 |
| TR-oberflaeche-001 | 17 liest keinen Kernzustand; Live-Status | Abschnitt 2 über `kern_status()` |
| TR-oberflaeche-002 | `kommando_pruefen` beim Öffnen und je Snapshot | Abschnitt 2 |
| TR-oberflaeche-003 | Warten auf Journal-Bestätigung, ein Kommando unterwegs | Abschnitt 2 |
| TR-oberflaeche-004 | Gesperrt außerhalb von Live | Abschnitt 2 |
| TR-oberflaeche-010 | Wahl im nächsten Bild sichtbar | Abschnitte 5 und 7 |
| TR-oberflaeche-012 | Doppelter Fokus (4.6) | Abschnitt 7 |
| TR-einstieg-008 | Zentrale Eingabe-Sperre | Abschnitt 7, `EingabeSperre` |
| TR-messung-001 | Messung sendet nie | Abschnitt 4 |
| TR-messung-006 | Lesezugriff auf das Kern-Log | Abschnitt 4, `log_lesen` |
| TR-karte-005, TR-karte-009, TR-oberflaeche-007, TR-oberflaeche-008, TR-oberflaeche-009, TR-identitaet-005, TR-identitaet-009 | Zoom, Safe Area, Zurück-Geste, Tastatur | Nicht entschieden; spätere ADR „Web-Plattform-Bündel“ |
| TR-karte-011, TR-zeitraffer-011, TR-oberflaeche-011, TR-oberflaeche-013, TR-einstieg-010 | Reduzierte Bewegung, Geräte-Speicher, Querformat, Schriftskalierung | Vorgaben in Abschnitt 8; Technik in der späteren ADR „Web-Plattform-Bündel“ |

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
- Antwortbudget: LN AC-74, FN AC-68, Schiffe AC-58, EG AC-39, WA Z.786 und BM AC Z.625 halten höchstens 100 ms vom Touch-Ereignis bis zum ersten Bild mit sichtbarer Antwort (Maximum).
- Schiffe AC-62 läuft im Messbau mit `KarteSeams.zeichnen_erzwingen(true)`; ein Ergebnis aus dem Leerlauf mit `welle_fps` gilt nicht als Nachweis.
- AC-Vorschlag „Seam ohne Wirkung“: Im Spieler-Preset (ohne Feature-Tag `messbau`) ändert `zeichnen_erzwingen(true)` die Zahl der gezeichneten Bilder im Leerlauf nicht.
- AC-Vorschlag „Inhalt des Stroms“: Für den Lauf aus KI AC-22 im Fall 7 200 000 mit `region_erschliessen(4)`, `kredit_aufnehmen` und `linie_kaufen([5, 7], 0)` (wie KI AC-48) enthält der Strom genau die zwei KI-Kommandos mit Wert 3 = 2, Wert 4 = 4 bzw. Werte 4 und 5 = 5 und 7, und keinen Eintrag für `kredit_aufnehmen` oder ein Spielerkommando.

## Related

- ADR-0001 (Simulationskern) — Ports und Snapshot-Regel.
- ADR-0003 (Host, Hauptschleife und Web-Plattform) — Takt, Render-on-Demand, Bildkosten.
- ADR-0005 (Modulvertrag) — Lesesichten der Fachsysteme.
- ADR-0008 (Test- und Messinfrastruktur) — Log-Lesesicht; Seam-Regeln (§6) und Messbau (§7) für `KarteSeams.zeichnen_erzwingen`.
- `docs/architecture/architecture.md`; `docs/architecture/tr-baseline-vorlaeufig.md` (W1, W2, W3, W6, O2, O11)

### Folge-Änderungen an anderen ADRs und `architecture.md` (nicht hier geändert)

- ADR-0005 §4: Kommandoarten erhalten feste Nummern (Klasse A, neben den Ereignisart-IDs), mindestens für `linie_kaufen` und `region_erschliessen`; im Strom erscheinen sie als 65 536 + Nummer (ADR-0007 §3).
- ADR-0003 (Export-Preset): ein Messbau-Preset für den Web-Export mit dem Feature-Tag `messbau`; der Host übergibt daraus den Schalter `messbau` an Kern und Karte, `testbau` bleibt im Messbau aus (ADR-0007 §5; berichtigt 2026-12-11, Architektur-Review 2026-12-11, I1).
- `architecture.md`, Open Questions: Zeilen „Inhalt des Ereignisstroms …“ und „Erzwungenes Zeichnen im Test für Schiffe AC-62 …“ als entschieden in ADR-0007 §3 bzw. §5 streichen.

### GDD-Folge-Änderungen (Freigabe je GDD durch den Nutzer)

- `simulationskern.md` Z.458: EO sendet über `KommandoPort` und liest den Kern-Status über `LesesichtPort`; Statusmeldungen des Spielstands bleiben beim Spielstand.
- `simulationskern.md` L111 und L114: Zeitraffer nutzt `EreignisstromPort` und meldet `t_lauf`; keine Abhängigkeit des Kerns vom Zeitraffer.
- `test-messung.md` L61: Log über `log_lesen` (Log-Lesesicht).
- `simulationskern.md` Regel 24 (Z.81): nach „gibt die Ereignisse des Hauptverlaufs geordnet aus“ ergänzen: „und dazu die KI-Kommandos `linie_kaufen` und `region_erschliessen`; andere Kommandos stehen nicht im Strom (ADR-0007 §3)“. Offen, Freigabe durch den Nutzer.
- `karte-und-netzdarstellung.md` Regel 11 und AC-34: Platzwahl darf über mehrere Bilder laufen; 16 ms gelten als Summe.
- `karte-und-netzdarstellung.md` Tuning: neuer Wert `platzwahl_bild_us` (Platzhalter 4 000).
- `zeitraffer-rueckkehr-logbuch.md` Regel 3 (Z.37) und Interactions (Z.92): `EreignisstromPort.abonnieren()` wird zu `abonnieren(zeitraffer_us)` (W-E, Architektur-Review 2026-12-06); Z.269 nennt `zeitraffer_us` schon als Abhängigkeit. Erledigt am 2026-12-06 (vom Nutzer freigegeben).
