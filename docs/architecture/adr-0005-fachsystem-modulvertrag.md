# ADR-0005: Fachsystem-Modulvertrag

## Status

Accepted (2026-12-11)

> **Freigabe:** Der Nutzer hat am 2026-12-11 alle acht ADRs der ersten Runde gemeinsam freigegeben (gemeinsam wegen der gegenseitigen Typabhängigkeiten, Architektur-Review 2026-12-11, Befund I7). Vorher wurden die blockierenden Befunde I1 bis I5 und R1 behoben (Commits 24e22d57 und 10790f2c).
>
> **Wer den Status ändern darf:** der Nutzer, oder `technical-director` auf ausdrückliche Bestätigung des Nutzers. Kein anderer Agent und kein Skill allein.

## Date

2026-11-23

## Last Verified

2026-12-24 — Nachträge „Vorlauf“ (§1) und „Startladung“ (§8, Matrix; neuer Einstieg). Status bleibt Accepted; Nachtrag vom Nutzer freigegeben am 2026-12-24 („Ja“). Davor: 2026-12-11 (Folgeänderungen gegen die Fassungen vom 2026-12-11 von ADR-0002 §15 und §16, ADR-0004 §4, ADR-0006 §2 und §3 sowie ADR-0007 §3 geprüft); davor 2026-11-23

## Last Updated

2026-12-21 — Folge-Änderung aus dem Nachtrag zu ADR-0013 Entscheidung 4: Die Entscheidungs-Oberfläche erhält `NachweisSchliesszeiten` als Eingabe des Hosts (§7, Nachtrag 2026-12-19). Status bleibt Accepted; Nachtrag vom Nutzer freigegeben am 2026-12-21 („A“).

2026-12-21 — Folge-Änderung aus ADR-0007 §3a (Logbuch-Zusammenfassungen): optionaler, rein lesender Hook `logbuch_werte(ereignis)` an der Basisklasse (§7, Key Interfaces); Wirtschaft und Abrechnung implementiert ihn für `stichtag`. Status bleibt Accepted; Nachtrag vom Nutzer freigegeben am 2026-12-21 („A“, Saldo über den Hook).

2026-12-20 — Nachtrag zu §8: Investitionen → Reederei-Identität (`identitaet_lesen()`, nur `spieler_heimathafen`), damit der Heimathafen des Spielers nicht mehr fest Hafen 1 ist. **vom Nutzer freigegeben am 2026-12-20.**

2026-12-20 — Nachtrag ADR-0015 (Lücke 1): `Wirkung.alter_wert`, vom besitzenden System vor der Änderung gesetzt (§4, Key Interfaces); `kommando_angenommen` des `NachweisPort` mit Register des Hauptverlaufs (§7, Zeile Nachweis). Status bleibt Accepted; Nachtrag vom Nutzer freigegeben am 2026-12-20 („Ja, 4a und 3c“).

2026-12-19 — Offene Frage 2 als entschieden durch ADR-0013 vermerkt; Verweis zur Lesewege-Tabelle in Abschnitt 7 angehängt. Die Entscheidungen dieser ADR sind nicht umgeschrieben. Status bleibt Accepted.

2026-12-16 — Nachtrag zu §1 und §8, Zugang Engpass → Wirtschaft (S20-A7, Befund aus engpass/018 und host/025). **vom Nutzer freigegeben am 2026-12-16.** (1) Befund: Engpass erhält die `WirtschaftApi` für `wert_ersatz` nicht über `apis_verdrahten`, sondern nach `Kern.starten` über die Setzmethode `wirtschaft_setzen` des Hosts. Fork-Kopien erhalten sie gar nicht; dort ist `wert_ersatz` immer 0, und die Wahl `wertvoll` ordnet im Fork anders als im Hauptverlauf. (2) Entscheidung: Engpass holt die `WirtschaftApi` wie jede andere fremde API im Hook `apis_verdrahten(register)` über das `ApiRegister` (Zeile Engpass → Wirtschaft der Matrix). Das gilt für den Hauptverlauf und für jede Fork-Kopie. Eine Setzmethode des Hosts für fremde Fachsystem-APIs gibt es nicht; eine Test-Naht ohne Register ist erlaubt, wird aber nur von Tests gerufen. (3) Im Spielerbau ist eine fehlende `WirtschaftApi` ein Startfehler wie jede andere fehlende API der Matrix; der Rückfall „`wert_ersatz` ist 0“ gilt nur in Tests, die Engpass ohne Wirtschaft bauen. (4) Die Matrix und die Begründung zu `wert_ersatz` bleiben inhaltlich unverändert. Herkunft: `production/sprints/sprint-020-adr-entwuerfe.md`, Nachtrag 1. Status bleibt Accepted.

2026-12-16 — Nachtrag zu §1 und §7 (Einordnung B4 und B12 in `production/sprints/sprint-020-td-befunde.md`). **vom Nutzer freigegeben am 2026-12-16.** (1) Verlegen eines Termins (§1): Ein eingereihter Eintrag wird über den Folgeplan nicht verlegt. Ein System, das die Zeit eines Termins ändern will, dessen Identität `(art, quelle, nummer)` schon in der Schlange steht, vergibt dem neuen Termin eine neue Nummer und erkennt den alten Eintrag beim Eintreffen an der Nummer als veraltet; es behandelt ihn ohne Wirkung und ohne Fehlerzähler (Muster Schiffe, `planungsnummer`). Ein Eintrag, der später als geplant eintrifft, gilt nicht deshalb als veraltet, weil der Kern Einträge wegen `ereignisse_je_sekunde_max` in eine spätere Sekunde verschiebt. Feste Nummern (zum Beispiel 0) sind nur zulässig, solange das System die Zeit eines eingereihten Termins nie ändert. (2) Diagnose (§1): Im Testbau meldet der Kern einen Folgeplan-Eintrag, dessen Identität in der Schlange steht und dessen Zeit von der geplanten Zeit des eingereihten Eintrags abweicht, als Diagnose `folgeplan_verlegung_verworfen` mit Art und Quelle. Eine Verschiebung durch `ereignisse_je_sekunde_max` zählt nicht als Abweichung. Die Diagnose ändert weder E noch Prüfsumme noch Schlange; Spieler- und Messbau prüfen nicht und haben keine Kosten. (3) Besuchsgrenze (§7, Nachtrag 2026-12-15, Punkt 3): Zum Besuch gehört die längste Folge von Spielerkommandos ohne Platzhalter am Ende des Logs, in der der Abstand zwischen zwei Kommandos und der Abstand des letzten zu `zuletzt_aktiv` jeweils kleiner als `besuch_pause_s` sind. Journal-Kommandos zählen nicht zur Ableitung, liegen aber nach ihr, weil der Kern sie erst nach der Ableitung an das Log anhängt; sie gehören damit immer zum laufenden Besuch. Herkunft: `production/sprints/sprint-020-adr-entwuerfe.md`, Nachtrag 2. Status bleibt Accepted.

2026-12-14 — Nachtrag zu §3 und §8 (Entscheidung TD 2026-12-14 (Review S17), engpass/010 und engpass/022). **vom Nutzer freigegeben am 2026-12-15.** (1) Befund: Das `LesesichtRegister` ist noch ein Platzhalter. `sicht()` liefert immer null, `KernLesesichten` überschreibt nur `laufzeit_s`, und kein Fachsystem meldet eine Lesesicht an (auch `LiniennetzLesesicht` nicht). Damit erhält `SchiffeSystem` im echten Kern für `sicht(&"liniennetz")` immer null, und die Auswahl beim Erhöhen (schiffe/012) bleibt außerhalb der Tests leer. Simulationskern Story 008 regelt nur das Befüllen des `ApiRegister` (`Kern.api_anmelden`). (2) Entscheidung: Jedes Fachsystem liefert seine Lesesicht über einen optionalen Hook der Basisklasse `Fachsystem` (Vorschlag `lesesicht() -> Lesesicht`, Standardrumpf null). Das Register eines Verlaufs fragt bei `sicht(schluessel)` das Modul dieses Verlaufs mit dem Zustandsschlüssel `schluessel` und baut die Sicht zum Zeitpunkt des Aufrufs, ohne Zwischenspeicher. Jeder `KernFork` hat sein eigenes Register über seine eigenen Kopien. Die genaue Signatur legt die Umsetzungs-Story fest. (3) Die Umsetzung braucht eine neue Story im Epic Simulationskern („`LesesichtRegister` befüllen“), anzulegen durch den producer. Sie blockiert engpass/022 (AC-B1 und Invariante `belegt`) und die echte Wirkung von schiffe/011 und schiffe/012. (4) Matrix §8: Engpass liest die Lesesicht von Schiffe über das Register (`zustand` und `hafen` je Schiff), um Fehlaufrufe für ein Schiff am Kai zu erkennen (GDD Engpass, Edge Case „Fehlaufrufe“). Schnittstellenvertrag: Schiffe ruft `kai_anfragen` vor dem Wechsel nach Am Kai oder Wartet auf Kai und `kai_freigeben` vor dem Wechsel aus Am Kai. Status bleibt Accepted.

2026-12-14 — Nachtrag zu §1 (Entscheidung TD 2026-12-14 in ereignisse/007, Befund Bahn V): (1) Folgeplan: Der optionale Hook `geplante_ereignisse() -> Array[Ereignis]` eines mit `Kern.ereignisplan_anmelden` angemeldeten Systems wird Vertrag. Der Kern reiht ihn bei der Gründung ein und nach jedem Ereignis des Systems jeden Eintrag, dessen Identität `(art, quelle, nummer)` nicht in der Warteschlange steht, dessen Schlüssel größer als der laufende ist (das laufende Ereignis selbst fällt damit weg; es steht nach dem Entnehmen nicht mehr in der Schlange, sodass ein späterer Eintrag derselben Identität als Folgetermin gilt, angeglichen an Commit fa9c5e25); die Identität ist unter den gleichzeitig geplanten Einträgen eines Systems eindeutig, ein eingereihter Eintrag wird darüber nicht verlegt, und ein gelaufener Eintrag erscheint danach nicht mehr in `geplante_ereignisse()`, außer mit späterem Schlüssel als Folgetermin. (2) `Gruendung.stammobjekt_vergeben(besitzer, bereich)` vergibt während `startzustand_anlegen` Stammobjekte aus dem `Besitz` der neuen Welt; außerhalb liefert sie `KEINE_QUELLE` und erhöht E. Umsetzung: simulationskern/story-056. **vom Nutzer freigegeben am 2026-12-14.** Status bleibt Accepted.

2026-12-14 — Nachtrag zu §1 (Entscheidung TD 2026-12-14, Befund schiffe/015). **vom Nutzer freigegeben am 2026-12-15.** Der Kern reiht den Folgeplan nicht nur nach jedem Ereignis, sondern auch nach jedem angewendeten Kommando ein. In beiden Fällen fragt er `geplante_ereignisse()` **aller** mit `Kern.ereignisplan_anmelden` angemeldeten Systeme in Systemordnung, nicht nur des Systems, dem das Ereignis oder Kommando gehört, weil synchrone Fachaufrufe (§8) den Plan eines anderen Systems ändern. Die Regeln Identität nicht in der Schlange und Schlüssel größer als der laufende gelten unverändert. Nach einem Kommando ist der laufende Schlüssel der des Kommandos (Phase 255), ein Eintrag in derselben Sekunde entfällt ohne E. Das Einreihen geschieht vor `abschluss_nach_aufruf` und vor dem Kommando-Haken des Nachweises. Ein verworfenes Journal-Kommando reiht nichts ein. Beim Laden bleibt es beim Nichteinreihen. Kosten je Schritt O(Summe der Planlängen), gemessen nach §12. Umsetzung: simulationskern/story-058. Status bleibt Accepted.

2026-12-15 — Nachtrag zu §7, Log-Lesesicht (Koordinator, Befund brennpunkte/011). **vom Nutzer freigegeben am 2026-12-15.** (1) Befund: Die Log-Lesesicht reicht für Brennpunkte Regel 11 nicht. `LogEintrag` trägt Art, Besitzer, Eingriffs-ID und Betrag, aber nicht, worauf das Kommando wirkt (Linie, Hafen, Hafenfolge, Grundsatz, Takt); die Besuchsgrenze gibt es nicht als Log-Index; und `log_lesen` ist nur im Fork umgesetzt, ein Fachsystem erreicht den `LesesichtPort` ohnehin nicht. (2) Inhalt: `LogEintrag` erhält `nutzdaten: Dictionary`, eine tiefe Kopie (`duplicate(true)`) der Nutzdaten des angenommenen Kommandos, ohne den vom Kern eingetragenen Schlüssel `neue_quellen` (§6); die Eingriffs-ID steht wie bisher im eigenen Feld. Die Kopie entsteht beim Lesen; die Lesesicht bleibt unveränderlich. (3) Besuchsgrenze: `besuch_log_beginn() -> int` ist der Log-Index des ersten Eintrags, der zum laufenden Besuch gehört, gleich der Länge des Logs in dem Moment, in dem `Besuch.oeffnen_feststellen` ein Öffnen feststellt. Der Wert ist abgeleitet und wird nicht gespeichert. Setzt nach dem Laden derselbe Besuch fort (kein Öffnen), leitet der Kern ihn aus dem Log ab wie `Besuch.laden` den Eingriff: Zum Besuch gehört die längste Folge von Spielerkommandos ohne Platzhalter am Ende des Logs, in der der Abstand zwischen zwei Kommandos und der Abstand des letzten zu `zuletzt_aktiv` jeweils kleiner als `besuch_pause_s` sind. Journal-Kommandos zählen nicht zur Ableitung, liegen aber nach ihr, weil der Kern sie erst nach der Ableitung an das Log anhängt; sie gehören damit immer zum laufenden Besuch (Wortlaut ersetzt durch Nachtrag 2026-12-16, vom Nutzer freigegeben am 2026-12-16). Diese Ableitung kann einen Besuch mit einer langen Pause ohne Kommando kürzer schätzen; ein Brennpunkt gilt dann früher wieder als gemeldet, nie fälschlich als bearbeitet. Ohne Öffnen seit dem Start und ohne Log ist der Wert 0. (4) Leseweg für Fachsysteme: `LesesichtRegister` erhält `log_lesen(ab_index, max_n) -> Array[LogEintrag]` und `besuch_log_beginn() -> int`. Sie lesen das Log des eigenen Verlaufs. Im Fork ist das das Log des Forks, und `besuch_log_beginn` ist der Wert des Hauptverlaufs beim Erzeugen des Forks. Der `LesesichtPort` des Hauptverlaufs erhält `besuch_log_beginn()` mit derselben Bedeutung. Nur Brennpunkte und die Test-Messung lesen das Log; die KI liest es weiterhin nicht (Tabelle Lesewege). (5) Kosten: `log_lesen` liefert höchstens `max_n` Einträge; Brennpunkte liest nur ab `besuch_log_beginn`. Umsetzung: neue Story im Epic Simulationskern („Log-Lesesicht mit Nutzdaten und Besuchsgrenze“), danach brennpunkte/011. Status bleibt Accepted.

2026-12-13 — Nachtrag zu §6 (Review simulationskern/story-018): Nutzdaten-Schlüssel, mit denen ein Kommando neue Stammobjekte und Eingriffs-IDs anfordert, so wie `src/kern/kommando_dienst.gd` sie liest. Status bleibt Accepted; Nachtrag vom Nutzer freigegeben am 2026-12-13.

**Nachtrag vom 2026-12-13, freigegeben vom Nutzer am 2026-12-14 (Abweichung des Codes, Story simulationskern/036).** Die Basisklasse `Fachsystem` hat einen achten Hook mit Standardrumpf: `fork_verdrahten(port: KommandoPort)`. `KernFork.erzeugen` ruft ihn für jede Kopie, nachdem der Fork seinen `KommandoPort` gebaut hat; ein Kommandos sendendes System (KI) verdrahtet sich darin auf den Port des Forks, weil die Kopie sonst an den Port des Originals sendet und der Kontrollverlauf (GDD Regel 17: KI-Kommandos entstehen im Fork neu) den Hauptverlauf beschreiben würde. Der Hauptverlauf ruft den Hook nie. Das widerspricht dem Satz „genau sieben Hooks“ in Abschnitt 1 und der Hook-Liste in den Key Interfaces. Offen: Freigabe oder eine andere Verdrahtung (zum Beispiel Port als Argument von `kopieren`).

2026-12-13 — Nachtrag V7 (Entscheidung der Schnittstelle der sichtbaren Fristen, vor `host/story-014`): Der Host meldet je Iteration den Stand seines Zählers sichtbarer Zeit an Kern und Spielstand (`sichtbare_zeit_setzen(ms)`); beide vergleichen selbst mit den Fristen aus Klasse B. Kein neuer Port, `UhrPort` bleibt unverändert; Fachsysteme sind nicht betroffen. Betroffen: Abschnitt 14. Umsetzung: host/story-014. Status bleibt Accepted; Nachtrag vom Nutzer freigegeben am 2026-12-13.

2026-12-12, Nachtrag aus dem Gate-Check Pre-Production zu Production (Abschnitt „Accepted Risks“ in `production/gate-checks/gate-check-production-2026-12-12.md`, vom Nutzer am 2026-12-12 freigegeben). (1) Die Matrix in Abschnitt 8 erhält vier fehlende Pfade: Liniennetz liest `umlauf_s` bei Schiffe über den Port `UmlaufQuelle`; Fracht liest `wert_ersatz(herkunft, ziel)` über die `EngpassApi`; Investitionen ruft bei Schiffe zusätzlich die Teilwirkung `schiffszahl_setzen(linie, 1)` im Startzustand; Engpass liest die Fracht-Lesesicht (wartende Ladung) über das `LesesichtRegister`. Die Erzwingung lässt die in der Matrix genannten Port-Klassen zu. (2) Fremde Fachsystem-APIs kommen nicht mehr per Konstruktor, sondern in zwei Phasen über den neuen Hook `apis_verdrahten(register)` (Abschnitte 1 und 8, Key Interfaces, Implementation Guidelines); das löst die Zyklen Engpass ↔ Schiffe und Liniennetz ↔ Schiffe. Jeder `KernFork` verdrahtet jede Kopie genau einmal mit seinem eigenen Register; wie das Register befüllt wird, ist offen für Simulationskern Story 008. Neue Typen: `ApiRegister`, `Ladekontext`. (3) Neuer Hook `nach_laden(ladekontext)` für Schritt 9 der Ladefolge (ADR-0002 §9); die Basisklasse hat damit sieben Hooks (Abschnitte 1 und 2, Key Interfaces). (4) Testordner sind Testwurzel plus Epic-Name; der Scan-Test liegt unter `tests/unit/simulationskern/` (Abschnitt 8, Implementation Guidelines). (5) `UhrPort` bleibt für die sichtbaren Fristen unverändert (Abschnitt 14). Offener Punkt: der Name `nach_fork_ableiten()` in Abschnitt 2 widerspricht der Basisklasse (Abschnitt 14). Status bleibt Accepted.

2026-12-12 — Befund K1: Journal und Log tragen die Kommandoart als Namen (Abschnitt 4, ADR-0002). Status bleibt Accepted.

2026-12-12, Entscheidung des Nutzers: Ein Invariantenverstoß nach dem Laden lässt das Laden gelingen, E steigt um 1 je Verstoß, der Host protokolliert den ersten Fall (Abschnitt 9, Alternative 5 verworfen, Risks). Status bleibt Accepted.

2026-12-12, Bereinigung nach dem Control Manifest (Wortlaut, ohne Änderung einer Entscheidung): Registrierungsmethode heißt wie in ADR-0001 `modul_registrieren` (Abschnitt 1); Lesesichten verlangen tiefe Kopien mit `duplicate(true)` bzw. `duplicate_deep()` statt `duplicate()` (Abschnitt 3, Engine Compatibility, Key Interfaces, Implementation Guidelines). Status bleibt Accepted.

2026-12-11, zweiter Nachtrag: Befunde R1, R2 und R5 aus dem Re-Review in `docs/architecture/architecture-review-2026-12-11.md` (Abschnitt „Nachtrag: Re-Review der Korrekturen“). R1: Zeile Nachweis in Abschnitt 7 nennt alle Aufrufe des Kerns über `NachweisPort` (ADR-0001 Key Interfaces), auch `kommando_angenommen`; weiterhin kein Hook in `Fachsystem`. R2: Fachsysteme erhalten `KernEinstellungen` im Konstruktor (Implementation Guidelines). R5: Nutzerliste des `LesesichtRegister` vollständig (Abschnitt 3). Status bleibt Proposed.

2026-12-11, Nachtrag: Befunde aus `docs/architecture/architecture-review-2026-12-11.md`. I1: Kosten je Ereignisart hängen an `KernEinstellungen.messbau`, im Messbau ist `testbau` aus (Abschnitte 9 und 11, Diagramm, Implementation Guidelines). I2: Zeile Nachweis in Abschnitt 7 nennt den Aufruf über `FensterGrenzePort` (ADR-0006 §3); kein neuer Hook in `Fachsystem`. I3: `LesesichtRegister` als Klasse festgelegt (Abschnitt 3, Key Interfaces). I5: Zeile Prognose in Abschnitt 7 nennt die Nummer des selbst gestarteten Laufs (ADR-0006 §2). Status bleibt Proposed.

2026-12-11: Folgeänderungen aus ADR-0002, ADR-0004, ADR-0006 und ADR-0007 (Stand 2026-12-11). Offene Fragen 1 und 3 sind beantwortet (Schnittstelle `EigenabschnittQuelle` nach ADR-0002 §15; `HausfarbenLeser` nur für `identitaet` nach ADR-0004 §4). Abschnitt 1 erhält den optionalen Hook `startzustand_anlegen` für die Gründung (ADR-0001 Entscheidung 7). Abschnitt 4 erhält feste Kommandoart-Nummern (Vorschlag) für den Ereignisstrom (ADR-0007 §3). In Abschnitt 7 sind die Zeilen Prognose und Nachweis ergänzt (ADR-0006 §2 und §3), dazu der Fließtext zu den eigenen Abschnitten und die Regel zum `HausfarbenLeser`. Key Interfaces und die TR-Tabelle sind nachgezogen. Status bleibt Proposed.

2026-12-06: Ergänzungen aus dem Architektur-Review (`architecture-review-2026-12-06.md`, W-B, W-C, eigene Abschnitte außerhalb der Prüfsumme). Geändert sind Abschnitt 7 (Prognose-Ablage für den Nachweis, `kauf_vorpruefen`, Schreibweg in `einstieg`, `logbuch` und `messung`, Zeile Test-Messung präzisiert), die Tabelle „GDD Requirements Addressed“ und die Liste „Offene Fragen aus dem Architektur-Review“. Eine neue Entscheidung enthält diese Ergänzung nicht.

## Decision Makers

lead-programmer (Agent, Entwurf); Nutzer entscheidet über Accepted

## Summary

Die Fachsysteme (Liniennetz, Fracht, Schiffe, Engpass, Wirtschaft, Investitionen, KI, Ereignisse) hängen heute nur über Prosa in 20 GDDs am Simulationskern; es fehlen eine gemeinsame Basisklasse, eine zentrale Liste der Ereignisart-IDs und Phasen, eine vollständige Sender-Liste und eine Regel, welches System welches andere synchron aufrufen darf. Dieses ADR legt eine `@abstract`-Basisklasse `Fachsystem` (RefCounted, ohne Knoten) mit Zustandsabschnitt, unveränderlichen Lesesichten, Kommandoarten mit wirkungsfreier Prüfung und Ereignisarten mit Phase fest, schreibt die Ereignisart-Liste mit `ki_zug` in Phase 60 fest, ordnet die synchronen Fachaufrufe in einer Richtungsmatrix und fügt eine Invarianten-Prüfung über Systemgrenzen hinzu.

## Engine Compatibility

| Field | Value |
|-------|-------|
| **Engine** | Godot 4.7.2 (Web-Export, `thread_support=false`, Compatibility-Renderer) |
| **Domain** | Core |
| **Layer** | Core |
| **Knowledge Risk** | HIGH (GDScript 4.5 bis 4.7 liegt nach dem Wissensstand des Sprachmodells; `docs/engine-reference/godot/VERSION.md`) |
| **References Consulted** | `docs/engine-reference/godot/VERSION.md`, `docs/engine-reference/godot/breaking-changes.md`, `docs/engine-reference/godot/current-best-practices.md` (Abschnitte GDScript 4.5+ und 4.7), `docs/engine-reference/godot/modules/web-export.md` (Abschnitte Export-Preset, Secure Context, JavaScriptBridge) |
| **Post-Cutoff APIs Used** | `@abstract` für Klassen und Methoden (4.5); typisierte Rückgabe bei Überschreibungen mit explizitem `return` (4.7); Schreiben eines Packed-Array-Elements ruft keinen Setter mehr (4.7). Variadische Argumente (4.5) werden bewusst nicht verwendet. |
| **Verification Required** | (1) `@abstract` in der dokumentierten Form (Annotation in eigener Zeile vor `class_name`, abstrakte Methoden ohne Rumpf) parst im Build 4.7.2 und verhindert `Fachsystem.new()`. (2) Eine Überschreibung mit typisierter Rückgabe ohne `return` im Pfad wird vom Parser abgelehnt. (3) Ob Packed-Arrays als Rückgabewert Referenz oder Kopie liefern, ist am Build zu prüfen; der Vertrag verlangt in jedem Fall tiefe Kopien in Lesesichten: `duplicate(true)` bei Array und Dictionary, `duplicate_deep()` bei verschachtelten `Resource`-Bäumen (4.5, `docs/engine-reference/godot/deprecated-apis.md`). (4) `make_read_only()` steht nicht in den Engine-Referenzdateien und ist vermutlich flach; es ist keine tragende Annahme dieses ADR. (5) Schreiben in eine Lesesicht-Rückgabe ändert die Prüfsumme nicht (Kern AC-33, Weltdaten AC-19). |

> **Note**: Knowledge Risk ist HIGH. Dieses ADR muss bei einem Engine-Upgrade neu geprüft werden.

## ADR Dependencies

| Field | Value |
|-------|-------|
| **Depends On** | ADR-0001 (Simulationskern: Ports, Terminkalender, Kommando-Pfad, Fork; wird parallel geschrieben, hier nur verwiesen); ADR-0004 (Regeldaten: Datei der Ereignisarten, Klasse A und B) |
| **Enables** | ADR-0006 (Prognose und Nachweis nutzen `Fachsystem.kopieren()` und die Fork-Regeln); ADR-0007 (Darstellung liest nur die hier festgelegten Lesesichten); ADR-0008 (Seams und Fehlerzähler-Prüfung) |
| **Blocks** | Epics und Stories der Core-Systeme (Liniennetz, Fracht, Schiffe, Engpass, Wirtschaft) sowie der zustandshaltenden Feature-Systeme (Investitionen, KI, Ereignisse) |
| **Ordering Note** | ADR-0001 und ADR-0004 müssen vor diesem ADR Accepted sein oder gleichzeitig. Das Ereignisbudget je System wird in der jeweiligen Story über ihre Abnahmekriterien gemessen: Die Story, die `flotte_max` festlegt, misst es mit dem Werkzeug aus ADR-0008 (Nutzerentscheidung vom 2026-11-24: nicht in der Messliste) |

## Context

### Problem Statement

Der Kern kennt Ereignisarten, Phasen, Zustandsschlüssel und Kommandoarten nur als Daten, die „die Systeme beim Start“ liefern (Kern Z.440). Jedes der acht zustandshaltenden Fachsysteme ist in einem eigenen Approved-GDD beschrieben und nennt dort seine Aufrufe an die Nachbarn. Es gibt aber keine Stelle, die festlegt, wie ein Fachsystem sich beim Kern anmeldet, wie sein Zustand in feste Feldreihenfolge gelangt, wie es Kommandos prüft und anwendet, welche Ereignisart-ID und Phase es bekommt und wer wen synchron aufrufen darf. Zwei Punkte sind in den GDDs offen oder widersprüchlich: die Phase des KI-Zugs (Wirtschaft nennt 60, Liniennetz spricht von Phase 255) und die vollständige Liste der Kommando-Sender (Kern Z.103 bis Z.112 hat keine Zeile für die Entscheidungs-Oberfläche). Die Entscheidung muss vor dem ersten Core-Epic fallen, weil die Ereignisart-IDs jede Zufallsziehung bestimmen und sich danach nur mit Regeldaten-Version und neuen Seeds ändern lassen (Kern Z.501).

### Current State

Es gibt noch keinen Produktionscode. Die Spikes vom 2026-11-09 (`prototypes/simulationskern-spike*`) rechnen mit künstlichen Ereignissen und haben weder Fachsysteme noch einen Modulvertrag. Spike 2 misst 8,0 µs Kernkosten je Ereignis auf dem iPhone und lässt 30,6 µs je Ereignis für alle Fachsysteme übrig. `docs/architecture/architecture.md` legt Module, Schichten und Ports fest und verweist für den Modulvertrag auf dieses ADR.

### Constraints

- Single-Thread-Web-Export: alle Fachsystem-Arbeit läuft im Hauptthread innerhalb von Rechenscheiben. Eine Scheibe dauert höchstens `scheiben_budget_us` + `c_max_us` (Kern Z.289).
- Determinismus: nur Ganzzahlen, keine Iteration über ungeordnete Container, keine Godot-Signale mit Verbindungsreihenfolge im Kern (Kern Regeln 7 und 8; Master-Architektur, Prinzip 1).
- Der Kern kennt keine Knoten, kein `Time`, kein `OS`; ein Architektur-Scan prüft das (Kern AC-02).
- Abhängigkeiten werden injiziert, keine statischen Singletons für Spielzustand (`coding-standards.md`).
- Alle Approved-GDDs bleiben unverändert; Widersprüche werden gemeldet, nicht stillschweigend aufgelöst.
- Nutzerentscheidung 2026-11-23: Kausal-Tag-Listen entfallen; die Befund-Schwelle der KI wird an `c_max_us` gekoppelt.

### Requirements

- Jedes Fachsystem hat genau einen Zustandsschlüssel mit Version und eine feste Feldreihenfolge (Kern Regel 26).
- Kommandoprüfung ist wirkungsfrei, deterministisch und liefert den ersten Grund in fester Reihenfolge (Kern Regel 14).
- Lesesichten sind unveränderlich; Schreiben in eine Rückgabe ändert den Zustand nicht.
- Die Ereignisart-IDs und Phasen stehen an genau einer Stelle und stimmen mit den GDDs überein.
- Synchrone Fachaufrufe sind nur in den Richtungen erlaubt, die die GDDs festlegen, und sind testbar erzwungen.
- Querwerte, die zwei Systeme halten, werden systemübergreifend geprüft.

## Decision

### 1. Basisklasse und Registrierung

Jedes Fachsystem erbt von `Fachsystem`, einer abstrakten Klasse in `src/kern/modul/fachsystem.gd`. Die Klasse erbt von `RefCounted`, hat keinen Bezug zu Knoten und ist die einzige Form, in der ein System beim Kern auftritt. Abstrakt sind die Methoden, ohne die der Kern nicht arbeiten kann (Schlüssel, Version, Zustandsabschnitt schreiben und lesen, Kopie, Ereignisarten, Kommandoarten, Prüfung, Anwendung, Ereignis behandeln). Optionale Hooks (Ableitung nach Laden, Abschluss nach Aufruf, Invarianten, Fehlerzähler, Test-Seams) haben Standardrümpfe. **Nachtrag 2026-12-12:** Die Basisklasse hat genau sieben Hooks mit Standardrumpf: `startzustand_anlegen`, `nach_laden_ableiten`, `abschluss_nach_aufruf`, `invarianten`, `fehlerzaehler`, dazu neu `apis_verdrahten` und `nach_laden` (Key Interfaces). Test-Seams sind keine Hooks der Basisklasse; sie liegen in der Seam-Klasse des Systems (ADR-0008 §6).

Der Kern führt eine feste Liste der Systeme in der Reihenfolge der **Systemordnung**; die Reihenfolge der Registrierung zählt nicht. Die Ordnung ist eine Konstante im Kern-Modul und lautet: `identitaet`, `liniennetz`, `schiffe`, `engpass`, `fracht`, `wirtschaft`, `investitionen`, `ki`, `ereignisse`. Sie bestimmt die Reihenfolge, in der Abschnitte geschrieben, Ableitungen nach dem Laden gerechnet und Invarianten geprüft werden. Ein System, das in der Ordnung fehlt oder doppelt vorkommt, lässt den Start scheitern. Der Host oder das Testgerüst registriert die Systeme über `Kern.modul_registrieren(modul: Fachsystem)` (ADR-0001 Key Interfaces); der Kern prüft beim Start, dass jede Ordnungsstelle genau einmal besetzt ist.

Systeme erhalten ihre Abhängigkeiten per Konstruktor, und zwar nur als schmale API-Objekte (Abschnitt 8). Kein System hält eine Referenz auf die konkrete Klasse eines anderen Systems.

**Verdrahtung in zwei Phasen (Nachtrag 2026-12-12).** Für die APIs anderer Fachsysteme ersetzt diese Regel das „per Konstruktor“ des vorigen Absatzes und aus Abschnitt 8. Ports und Objekte des Hosts (zum Beispiel `KernEinstellungen`, Regeldaten, Weltdaten-API, `HausfarbenLeser`) bleiben Konstruktor-Abhängigkeiten.

1. **Bauen.** Der Host bzw. das Testgerüst baut alle Fachsysteme ohne fremde Fachsystem-APIs und registriert sie mit `modul_registrieren`.
2. **Verdrahten.** Beim Start, nach der Prüfung der Systemordnung, ruft der Kern in Systemordnung bei jedem System genau einmal den Hook `apis_verdrahten(register)` auf. Das `ApiRegister` (Key Interfaces) gibt jedem System nur die APIs und Port-Objekte heraus, die die Matrix in Abschnitt 8 diesem System als Aufrufer erlaubt; eine Anfrage außerhalb der Matrix ist ein Startfehler.

Die Verdrahtung läuft vor dem Laden und vor der Gründung, also vor `startzustand_anlegen` (Investitionen ruft dort schon Teilwirkungen von Liniennetz und Schiffe) und vor `nach_laden_ableiten`. Ein zweiter Aufruf von `apis_verdrahten` bei demselben System ist ein Startfehler. Die Regel löst die Konstruktor-Zyklen Engpass ↔ Schiffe (`kai_zugewiesen`) und Liniennetz ↔ Schiffe; eine eigene Verdrahtungsmethode je System (etwa `schiffe_verdrahten(api)`) gibt es nicht.

**Fork.** `kopieren()` liefert eine unverdrahtete Kopie. Jeder `KernFork` verdrahtet jede seiner Kopien genau einmal mit seinem eigenen `ApiRegister`, das nur die Kopien desselben Forks herausgibt; keine Kopie hält eine API des Hauptverlaufs oder eines anderen Forks (vgl. ADR-0001 Entscheidung 4). Die Regel „genau einmal je Instanz“ gilt auch hier.

**Keine Setzmethode des Hosts (Nachtrag 2026-12-16, vom Nutzer freigegeben am 2026-12-16; S20-A7).** Engpass holt die `WirtschaftApi` wie jede andere fremde API im Hook `apis_verdrahten(register)` über das `ApiRegister` (Zeile Engpass → Wirtschaft der Matrix). Das gilt für den Hauptverlauf und für jede Fork-Kopie. Eine Setzmethode des Hosts für fremde Fachsystem-APIs gibt es nicht; eine Test-Naht ohne Register ist erlaubt, wird aber nur von Tests gerufen. Im Spielerbau ist eine fehlende `WirtschaftApi` ein Startfehler wie jede andere fehlende API der Matrix; der Rückfall „`wert_ersatz` ist 0“ gilt nur in Tests, die Engpass ohne Wirtschaft bauen.

**Offen für Simulationskern Story 008:** wie das `ApiRegister` mit den API- und Port-Objekten der Systeme befüllt wird (etwa durch das Modul selbst oder durch Host bzw. Testgerüst). Das ADR legt nur die Schnittstelle zum Abrufen und die Prüfung gegen die Matrix fest.

**Startzustand einer neuen Welt (2026-12-11).** Bei der Gründung (ADR-0001 Entscheidung 7) ruft der Kern in Systemordnung den optionalen Hook `startzustand_anlegen(gruendung, lesesichten)` jedes Systems auf. Der Standardrumpf legt einen leeren Abschnitt in der aktuellen Version an. Die Gründungsdaten (Name, Hausfarben-Schlüssel, Heimathafen) wertet nur `identitaet` aus; es steht in der Systemordnung zuerst und legt seinen Abschnitt damit als Erstes an (Reederei-Identität Regel 8, Kern Regel 26). `vorlauf_s` ist kein Merkmal der Reederei: Die KI-Reederei liest es im Hook und plant ihren ersten Zug auf die erste volle Stunde nach `t_g + vorlauf_s`. Kein anderes System wertet es aus. (Nachtrag 2026-12-24) Alle anderen Systeme lesen den Heimathafen nur über `identitaet_lesen()`. Investitionen baut im Hook den Startzustand nach Investitionen Regel 15 und ruft dafür die Teilwirkungen von Liniennetz und Schiffe ohne Kommando-Log auf (Abschnitt 8). Danach laufen die Ableitungen `nach_laden_ableiten` in Systemordnung wie nach dem Laden, sodass etwa der Fracht-Wegplan erst nach dem Startnetz entsteht. Der Hook ist kein Kommando und schreibt nicht ins Log.

**Folgeplan und Stammobjekte bei der Gründung (Nachtrag 2026-12-14, vom Nutzer freigegeben am 2026-12-14; ereignisse/007, simulationskern/story-056).** Ein System, das Ereignisse aus seinem eigenen Zustand plant, meldet sich vor dem Start mit `Kern.ereignisplan_anmelden(schluessel)` an und bietet `geplante_ereignisse() -> Array[Ereignis]`: alle künftig geplanten Einträge, jeder mit einer im System eindeutigen Identität `(art, quelle, nummer)`. Der Kern reiht sie bei der Gründung ein und nach jedem Ereignis des Systems jeden Eintrag, dessen Identität nicht in der Warteschlange steht, dessen Schlüssel größer als der laufende ist (das laufende Ereignis selbst fällt damit weg; es steht nach dem Entnehmen nicht mehr in der Schlange, sodass ein späterer Eintrag derselben Identität als Folgetermin gilt, angeglichen an Commit fa9c5e25); die Phase kommt aus `ereignisphasen()`. Die Identität ist nicht die Zeit, weil die Höchstzahl je Sekunde Einträge verschiebt. Die Identität ist nur unter den gleichzeitig geplanten Einträgen eindeutig: Ein Folgetermin darf die Identität des eben gelaufenen Ereignisses tragen (Fracht: `fracht_entsteht` mit Quelle = Hafen und `nummer` 0). Ein System nimmt einen gelaufenen Eintrag aus `geplante_ereignisse()` heraus oder liefert ihn nur noch mit Schlüssel kleiner oder gleich dem laufenden; sonst reiht der Kern ihn erneut ein. **Verlegen eines Termins (Nachtrag 2026-12-16, vom Nutzer freigegeben am 2026-12-16; B4).** Ein eingereihter Eintrag wird über den Folgeplan nicht verlegt. Ein System, das die Zeit eines Termins ändern will, dessen Identität `(art, quelle, nummer)` schon in der Schlange steht, vergibt dem neuen Termin eine neue Nummer und erkennt den alten Eintrag beim Eintreffen an der Nummer als veraltet; es behandelt ihn ohne Wirkung und ohne Fehlerzähler (Muster Schiffe, `planungsnummer`). Ein Eintrag, der später als geplant eintrifft, gilt nicht deshalb als veraltet, weil der Kern Einträge wegen `ereignisse_je_sekunde_max` in eine spätere Sekunde verschiebt. Feste Nummern (zum Beispiel 0) sind nur zulässig, solange das System die Zeit eines eingereihten Termins nie ändert. Im Testbau meldet der Kern einen Folgeplan-Eintrag, dessen Identität in der Schlange steht und dessen Zeit von der geplanten Zeit des eingereihten Eintrags abweicht, als Diagnose `folgeplan_verlegung_verworfen` mit Art und Quelle. Eine Verschiebung durch `ereignisse_je_sekunde_max` zählt nicht als Abweichung. Die Diagnose ändert weder E noch Prüfsumme noch Schlange; Spieler- und Messbau prüfen nicht und haben keine Kosten. Beim Laden reiht der Kern nichts ein (die Schlange kommt aus dem Abschnitt `kern`). Neue Stammobjekte im Startzustand vergibt ein System über `gruendung.stammobjekt_vergeben(besitzer, bereich)`; der Kern bindet die Methode nur während der Hooks an den `Besitz` der neuen Welt, damit der Zähler im Abschnitt `kern` steigt (§6). Einen Zugriff auf `Besitz` über `apis_verdrahten` gibt es nicht, weil die Gründung `Besitz` ersetzt.

### 2. Zustandsabschnitt: Schlüssel, Version, feste Feldreihenfolge

Jedes System legt seinen Zustand unter einem eigenen Schlüssel (`StringName`) mit eigener Versionsnummer ab (Kern Regel 26). Die Serialisierung läuft über einen `AbschnittSchreiber`, in den das System seine Felder in einer **festen, im Code dokumentierten Reihenfolge** schreibt: Ganzzahl, Text, Bytes, Liste (mit Länge), Tabelle (Schlüssel aufsteigend). Der Schreiber hat zwei Senken: die Prüfsumme des Kerns (Wortfolge, Kern AC-16) und den Wertbaum des Spielstands (Kodierung und Format legt ADR-0002 fest). Das System schreibt in beide Senken denselben Code. Listen von Stammobjekten liegen aufsteigend nach `quelle`, Paare nach (Besitzer, Hafen), wie die jeweiligen GDDs es verlangen.

Zwei Methoden gehören dazu: `abschnitt_schreiben(schreiber)` und `abschnitt_lesen(leser, version) -> bool`. Das Lesen läuft auf einer Kopie, gibt bei Scheitern `false` zurück und lässt den Spielstand unverändert; ein scheiternder Abschnitt lässt das ganze Laden scheitern (Kern Z.403, Spielstand Regel 12). Migrationen sind Sache des Systems und laufen in `abschnitt_lesen`, Version für Version.

**Abgeleitetes** (Fracht-Wegplan, Caches) gehört nicht in den Abschnitt. Es wird in `nach_laden_ableiten(lesesichten)` und `nach_fork_ableiten()` neu aufgebaut oder, wenn es unveränderlich ist, zwischen Original und Fork geteilt (Master-Architektur, Datenfluss 5). Die Reihenfolge dieser Aufrufe ist die Systemordnung; ein System darf in der Ableitung nur Lesesichten früherer Systeme lesen. Das schließt die Lücke aus Teil A, Widerspruch 3 der Baseline (keine zentrale Post-Load-Reihenfolge).

**Hook `nach_laden(ladekontext)` (Nachtrag 2026-12-12).** Nur beim Laden, nicht nach der Gründung und nicht nach einem Fork, ruft der Kern nach allen `nach_laden_ableiten` in Systemordnung bei jedem System den Hook `nach_laden(ladekontext)` auf. Der Standardrumpf ist leer. Der Hook trägt Schritt 9 der Ladefolge (ADR-0002 §9): Engpass weist nach gestiegenem `start_kais` Kais zu und ruft für jedes zugewiesene Schiff `kai_zugewiesen` bei Schiffe. Er läuft damit nach dem Fracht-Wegplan (Schritt 8) und vor der Invarianten-Prüfung (Schritt 10). Anders als in `nach_laden_ableiten` darf ein System in `nach_laden` auch Lesesichten späterer Systeme lesen (Engpass liest die Fracht-Lesesicht) und Fachaufrufe der Matrix ausführen, denn alle Ableitungen sind dann fertig.

**Eintritt der Kern-Hooks.** Nach jedem abgeschlossenen Aufrufbaum, also nach jedem Ereignis und nach jedem Kommando, ruft der Kern in Systemordnung `abschluss_nach_aufruf()`. Fracht nutzt das für den Wegplan: Mehrere Meldungen (`linie_aufgeloest`, `linie_bedient(nein)`) setzen nur eine Schmutzmarke; der Wegplan wird beim ersten Lesen oder spätestens im Hook genau einmal neu gerechnet. Das Ergebnis hängt so nicht von der Reihenfolge der Meldungen ab (Fracht Regel 8), und der Test-Seam `wegplan_rechnungen` zählt die Neuberechnungen. Die Schmutzmarke wird in Methoden gesetzt, nie in einem Setter auf einem Packed-Array (siehe Implementation Guidelines).

### 3. Lesesichten

Eine Lesesicht ist ein Objekt einer Unterklasse von `Lesesicht` (RefCounted) mit schreibgeschützter Schnittstelle. Sie trägt die Snapshot-ID und die Spielzeit, für die sie gilt (Kern Regel 23). Lesesichten enthalten ausschließlich Werte oder tiefe Kopien (`duplicate(true)` bei Array und Dictionary, `duplicate_deep()` bei verschachtelten `Resource`-Bäumen), nie Referenzen auf Zustandsobjekte des Systems. Ein Bild liest alle Ebenen aus demselben Snapshot (Karte AC-13). Lesesichten dürfen je Snapshot-ID zwischengespeichert werden; wer eine neue Snapshot-ID sieht, baut neu auf.

**`LesesichtRegister` (2026-12-11, Architektur-Review 2026-12-11, I3).** Innerhalb der Rechnung eines Verlaufs, also mitten in einer Scheibe, gibt es keinen Snapshot. Dort lesen Hooks und Kern-Aufrufer über ein `LesesichtRegister` (Key Interfaces). Jeder Verlauf hat genau ein Register: der Hauptverlauf des Kerns und jeder `KernFork` ein eigenes (ADR-0001 Entscheidung 4). Das Register liest den aktuellen Stand seines Verlaufs zum Zeitpunkt des Aufrufs und hat keinen Snapshot-Zwischenspeicher. Eine Lesesicht aus dem Register trägt `snapshot_id` = −1 und `gueltig_ab_s` gleich der Laufzeit des Verlaufs; sie gilt nur bis zum Ende des Aufrufs, in dem sie gelesen wurde, und **darf nicht** zwischengespeichert werden. Das Register erzeugt keinen Snapshot und erhöht keine `snapshot_id`; die Snapshot-Regel aus ADR-0007 (ein Snapshot je Bild am Ende der Scheibe) bleibt unberührt. Nutzer sind unter anderem die Hooks `startzustand_anlegen` und `nach_laden_ableiten`, `messwerte_lesen` des Nachweises (über `fensterende_erreicht`, `zwischenstand_angelegt` und `kontrolle_am_halt`, ADR-0006 §3), der KI-Zug (Abschnitt 7, Zeile KI-Reederei), die Invarianten nach jedem Ereignis und Kommando im Testbau (Abschnitt 9) und die lesenden synchronen Fachaufrufe der Matrix (Abschnitt 8). Jeder Leser innerhalb der Rechnung eines Verlaufs, auch die KI und die Invarianten, liest über das Register dieses Verlaufs; in einem `KernFork` also über dessen Register, nie über das des Hauptverlaufs (2026-12-11, Re-Review R5). Die Darstellung liest nie über das Register, sondern nur über `LesesichtPort` (ADR-0007).

Die Lesesichten, die die GDDs verlangen, sind je System die Menge der **lesenden** Methoden aus den Dependencies-Tabellen; dieses ADR führt keine Methodenliste fort. Es legt nur fest, wie sie beschaffen sind und wer sie lesen darf (Abschnitt 7).

Berechnete Lesesichten ohne Zustand (Brennpunkte, Prognose-Stufen, Engpass-Liste, `lage`, `bedarf_vorschau`, `zuteilung_vorschau`) sind reine Funktionen des Snapshots: gleiche Eingabe, gleiche Antwort, keine Wirkung auf Zähler, Zufallsindex oder Fehlerzähler.

### 4. Kommandoarten, wirkungsfreie Prüfung, feste Ablehnungsreihenfolge

> **Nachtrag 2026-12-20 (ADR-0015, Lücke 1):** `kommando_anwenden` liefert in `Wirkung` neben `betrag` den Wert `alter_wert`: den Wert des Ziels unmittelbar vor der Wirkung, gesetzt vom besitzenden System, ohne etwas außerhalb des eigenen Zustands zu lesen (Vorgabe 0). Kein Eingriff darf in seiner eigenen Wirkung Erlös buchen; ein Testbau-Test prüft das je Eingriffsart. Status bleibt Accepted; Nachtrag vom Nutzer freigegeben am 2026-12-20 („Ja, 4a und 3c“).

Jede Kommandoart gehört genau einem besitzenden System. Das System meldet sie über `kommandoarten()` an; der Kern bildet daraus eine Zuordnung Art zu System und lässt doppelte Arten beim Start scheitern. Die Arten laut GDDs:

| Kommandoart | Besitzendes System | Eingriffs-ID |
|---|---|---|
| `takt_setzen`, `linie_aufloesen` | Liniennetz | `takt_setzen`: Maßnahme (ID, wenn der Sender sie anfordert); `linie_aufloesen`: Investition mit ID |
| `schiffszahl_setzen` | Schiffe | Maßnahme (ID auf Anforderung) |
| `grundsatz_setzen` | Engpass | Maßnahme (ID auf Anforderung) |
| `kredit_aufnehmen`, `kredit_tilgen` | Wirtschaft | nie |
| `linie_kaufen`, `kai_kaufen` | Investitionen | immer, Kontingent `investitionen_nachweis_max` |
| `schiff_kaufen`, `region_erschliessen` | Investitionen | nie (ID 0) |

`linie_anlegen`, `schiff_anlegen` und `kais_setzen` sind keine Kommandoarten, sondern Teilprüfung und Teilwirkung der Kaufkommandos (Liniennetz und Schiffe Dependencies, Engpass Regel 6). KI-Kommandos tragen immer die Eingriffs-ID 0.

**Kommandoart-Nummern (2026-12-11, ADR-0007 §3).** Jede Kommandoart erhält eine feste Nummer von 0 bis 65 535. Die Nummern stehen als Klasse A in derselben Regeldatei wie die Ereignisart-IDs (Abschnitt 5) und werden dort wie diese geprüft: Der Lader lehnt die Datei ab, wenn eine Nummer oder ein Name doppelt vorkommt oder eine von einem System angemeldete Kommandoart fehlt. Im Ereignisstrom erscheint eine Kommandoart als 65 536 + Nummer (ADR-0007 §3, Wert 1); so überschneidet sie sich nie mit einer Ereignisart-ID. Die Nummern sind ein **Vorschlag dieses ADR** und werden mit Accepted fest, in Blöcken je System wie die Ereignisart-IDs:

| Nummer | Kommandoart | Besitzendes System |
|---|---|---|
| 1 | `takt_setzen` | Liniennetz |
| 2 | `linie_aufloesen` | Liniennetz |
| 10 | `schiffszahl_setzen` | Schiffe |
| 20 | `grundsatz_setzen` | Engpass |
| 30 | `kredit_aufnehmen` | Wirtschaft |
| 31 | `kredit_tilgen` | Wirtschaft |
| 40 | `linie_kaufen` | Investitionen |
| 41 | `kai_kaufen` | Investitionen |
| 42 | `schiff_kaufen` | Investitionen |
| 43 | `region_erschliessen` | Investitionen |

Im Strom stehen davon nur `linie_kaufen` (65 576) und `region_erschliessen` (65 579) der KI (ADR-0007 §3). Journal und Log kodieren die Art als Namen, nicht als Nummer (ADR-0002, 2026-12-12, Befund K1). Deshalb bricht eine spätere Umnummerierung keinen Spielstand; sie ändert dann nur den Ereignisstrom, der nie gespeichert wird.

**Prüfreihenfolge.** `kommando_pruefen(kommando)` des Kerns arbeitet in dieser Reihenfolge und liefert den ersten Verstoß: (1) Kern-Zustand (`nicht_live`, `wartet_auf_sicherung`); (2) die Prüfung des besitzenden Systems, dessen Ablehnungsgründe in der Reihenfolge der Tabelle des jeweiligen GDD stehen; (3) zuletzt `quelle_erschoepft`, wenn das Kommando ein Stammobjekt in einem erschöpften Bereich anlegen würde (Kern, Edge Case „Wert verlässt Bereich“; KI AC-79). `nicht_gesichert` entsteht erst beim Journal-Schreiben nach bestandener Prüfung (Kern Regel 11). Die Ablehnungsgründe eines Systems sind eine geordnete Liste von `StringName`-Konstanten im System; die Prüffunktion ist eine Kette in genau dieser Reihenfolge, und jede Kette hat einen Test, der je Grund einen Fall nur mit diesem Verstoß und einen Fall mit zwei Verstößen enthält.

**Wirkungsfreiheit.** `kommando_pruefen` eines Systems ändert keinen Zustand, keinen Zähler, keinen Zufallsindex, keinen Fehlerzähler und plant keine Ereignisse. Teilprüfungen anderer Systeme (Investitionen → Wirtschaft `kauf_pruefen`, → Liniennetz `linie_anlegen`-Prüfung) laufen als synchrone Fachaufrufe nach Abschnitt 8 und sind ebenfalls wirkungsfrei. Ein Test in Testbauten bildet die Prüfsumme samt aller Zähler vor und nach jedem `kommando_pruefen` und vergleicht sie (Kern AC-18, Brennpunkte Z.33).

**Anwendung.** `kommando_anwenden(kommando) -> Wirkung` wiederholt die vollständige Prüfung, führt die Wirkung aus und liefert eine `Wirkung` mit dem gezahlten Betrag (für den Nachweis, Baseline Teil B W12). Die Anwendung läuft in Phase 255 am Ende der Sekunde; bei einem Scheitern der wiederholten Prüfung gilt Investitionen Regel 3: Spieler im Hauptverlauf E+1, KI ohne E, im Kontrollverlauf Ablehnung ohne E.

### 5. Ereignisarten, Phasen und die zentrale Liste

Ein System meldet seine Ereignisarten über `ereignisarten()` mit **Namen** an. Die numerischen **IDs und Phasen** stehen nicht im Code, sondern in der Regeldatei der Ereignisarten (Klasse A, Format nach ADR-0004), weil die Phase je Ereignisart „aus Daten kommt“ (Kern Regel 5) und eine Änderung der Phase die Warteschlange neu schlüsselt (Kern Z.406). Dieses ADR legt den **Inhalt** der Datei fest. Der Lader lehnt die Datei ab, wenn eine ID oder ein Name doppelt vorkommt, eine Phase außerhalb von 0 bis 254 liegt (255 ist für Kommandos reserviert, Kern AC-46), die ID 65535 vergeben wird, oder ein von einem System angemeldeter Name in der Datei fehlt (oder umgekehrt, ausgenommen reservierte Einträge).

Die **ereignisart-ID teilen sich geplante Ereignisse und Zufallsziehungen**: `zufall_wert(welt_seed, quelle, ereignisart, index)` (Kern Z.143) nimmt dieselbe Nummer 0 bis 65535. Deshalb stehen auch Ziehungsarten ohne Ereignis in der Liste.

| ID | Name | System | geplant | Phase | Ziehungen (Index) |
|---|---|---|---|---|---|
| 1 | `nachfrage_wandel` | Fracht | ja, täglich 00:00 Weltzeit | 5 | nein |
| 2 | `fracht_entsteht` | Fracht | ja, je Hafen | 10 | ja (3n, 3n+1, 3n+2) |
| 3 | `fracht_start` | Fracht | nein | – | ja (0) |
| 4 | `nachfrage_phase` | Fracht | nein | – | ja (0) |
| 10 | `liegezeit_ende` | Schiffe | ja | 20 | nein |
| 11 | `abfahrt` | Schiffe | ja | 30 | nein |
| 12 | `ankunft` | Schiffe | ja | 40 | nein |
| 20 | `stichtag` | Wirtschaft | ja, je Konto 06:00 und 18:00 | 50 | nein |
| 30 | `ki_zug` | KI-Reederei | ja, je KI-Konto stündlich | 60 | nein |
| 40 | `ereignis_planen` | Ereignisse | ja | 3 | ja (8k+i, fünf Ziehungen je Planung) |
| 41 | `ereignis_beginn` | Ereignisse | ja | 4 | nein |
| 42 | `ereignis_ende` | Ereignisse | ja | 4 | nein |
| 65535 | `ART_PROGNOSE_SEED` | Kern (reserviert) | nein | – | reine Funktion, keine Ziehung (Kern Regel 25) |
| – | Kommandos | Kern | – | 255 | Quelle 0, Nummer = Log-Index |

Liniennetz, Engpass und Investitionen haben keine Ereignisarten und ziehen keinen Zufall. Die IDs 1 bis 42 sind ein **Vorschlag dieses ADR**; mit Accepted werden sie fest, und jede spätere Änderung mischt alle Ziehungen neu (Kern Z.501) und braucht neue Regeldaten-Version. Die IDs sind in Blöcken je System vergeben, damit Ergänzungen die Nachbarn nicht berühren. Die Phasen lassen Lücken (3, 4, 5, 10, 20, 30, 40, 50, 60), damit spätere Arten dazwischen passen. `ereignis_planen` (3) und `ereignis_beginn`/`ereignis_ende` (4) laufen vor Fracht (Ereignisse Regel 2, AC-29), `stichtag` (50) nach allen Schiffs-Ereignissen und vor `ki_zug` (60).

**Phase von `ki_zug`: 60.** Es gibt hier keinen echten Widerspruch, sondern zwei Aussagen über verschiedene Dinge. Das **Ereignis** `ki_zug` läuft in Phase 60 (KI Regel 3 und AC-2, Wirtschaft Z.54 und Z.296). Im Zug prüft die KI ihr Kommando über `kommando_pruefen`; besteht es, ist es angenommen, erhält sofort seinen Log-Index (daher vor jedem Spielerkommando derselben Sekunde, Kern Regel 13 und AC-57) und **wirkt** am Ende der Sekunde in Phase 255 (Liniennetz Z.55, Investitionen AC-10). Die Aussage „KI-Kommandos wirken in Phase 255“ bezieht sich auf die Wirkung, nicht auf die Phase des Ereignisses. Phase 255 für ein Ereignis wäre außerdem ausgeschlossen (reserviert für Kommandos, Kern Z.134). Mit 60 sieht die KI die Kasse nach dem Stichtag (KI Edge Case, Wirtschaft Z.296). Die offene Frage der Master-Architektur („Phase des KI-Zugs“) ist damit entschieden; KI OQ 1 (Kennung der Ereignisart) beantwortet die Tabelle mit ID 30.

### 6. Besitzer und IDs

`quelle = besitzer · 2^23 + laufnummer` mit Besitzer 0 bis 255 und Laufnummer 0 bis 2^23−1 (Kern Regel 16). Besitzer 0 ist die Welt, Besitzer 1 der Spieler, **Besitzer 2 bis 4 belegt die KI-Reederei** (MVP: 2; Stufe 1: 2 bis 4; KI Regel 1). Die Besitzer 5 bis 255 bleiben reserviert für spätere menschliche Spieler und Rivalen (Baseline Teil B, W11); wer sie vergibt, entscheidet die Gemeinsame-Welt-Planung, nicht ein Fachsystem. Bit 22 der Laufnummer trennt Bereich 0 (Stammobjekte aus Spielerkommandos) von Bereich 1 (Startzustand, Ereignisse, KI-Kommandos).

**Quelle des Kontos.** Das Konto jedes Besitzers ≥ 1 entsteht im Startzustand (Wirtschaft Regel 1). Es bekommt keine Laufnummer aus einem Zähler, sondern die reservierte letzte Laufnummer: `quelle(Konto) = besitzer · 2^23 + (2^23 − 1)`, also 16 777 215 für Besitzer 1 und 25 165 823 für Besitzer 2. Kein Zähler vergibt diese Nummer; Bereich 1 endet damit eine Nummer früher. So verschiebt das Konto keine `quelle` eines Start- oder Kaufobjekts, und alle Zahlen in den Approved-GDDs bleiben gültig. Die Stichtage mehrerer Konten laufen weiter nach aufsteigender `quelle` (Wirtschaft Z.278), also nach Besitzer. Folge-Änderung: Kern Regel 16 nennt die Reservierung. Das beantwortet KI OQ 1 (Teil `quelle`). (Geändert am 2026-11-24: Die erste Fassung legte das Konto als erstes Stammobjekt fest, eine zweite hinter den Startzustand; beides hätte `quelle`-Werte in mehreren Approved-GDDs verschoben.)

(Nachtrag 2026-12-13) **Anforderung neuer IDs im Kommando.** Ein Kommando meldet neue Stammobjekte und Eingriffs-IDs über Text-Schlüssel seiner Nutzdaten, wie es `KommandoDienst` (simulationskern/story-018) umsetzt: `stammobjekte_neu` (Ganzzahl, Anzahl neuer Stammobjekte, vom Sender gesetzt), `neue_quellen` (Liste der vorgemerkten Quellen, vom Kern eingetragen, nie vom Sender) und `eingriff_anfordern` (Ganzzahl, 1 = anfordern, fehlt oder 0 = nicht anfordern; nur Spielerkommandos; der Kern trägt die vergebene Eingriffs-ID ein; Nachtrag 2026-12-22, vom Nutzer freigegeben: vorher „Wahrheitswert“, den das Journal nicht kodieren kann). Besitzer 1 vergibt Stammobjekte in Bereich 0, alle anderen Besitzer in Bereich 1. Fachsysteme senden genau diese Namen. Die Typprüfung der Nutzdaten bleibt Sache des Zielsystems.

### 7. Kommando-Sender und Lesewege (A9, präzisiert)

Kommandos erreichen den Kern nur über den `KommandoPort` (`kommando_pruefen`, `kommando_senden`). Die Master-Architektur nennt vier Sender-Gruppen; dieses ADR trennt **Prüfer**, **Sender** und **Nicht-Sender** und gibt Besitzer, Zeitpunkt und Eingriffs-ID an.

| Akteur | `kommando_pruefen` | `kommando_senden` | Wann, wohin | Besitzer, Eingriffs-ID |
|---|---|---|---|---|
| Entscheidungs-Oberfläche | ja, beim Öffnen und bei jedem neuen Snapshot | ja, alle Spielerkommandos | nur Kern-Zustand Live, Hauptverlauf, mit Journal | Besitzer 1; ID laut Kommandoart; wartet auf Bestätigung |
| Brennpunkte und Maßnahmen | ja, höchstens 9 Aufrufe je Lesung (Lesesicht) | nie | erzeugt die fertigen Kommandos der Maßnahmen als Kandidaten; die Oberfläche sendet sie | Kandidat trägt Besitzer 1; die ID vergibt der Kern bei der Annahmeprüfung in `kommando_senden` (Kern Regel 11, „vormerken“ in Brennpunkte Regel 1); `kommando_pruefen` vergibt keine ID |
| KI-Reederei | ja, höchstens 8 je Zug | ja, im `ki_zug`, höchstens eines je Zug | Nachholen, Live, jeder Fork, jeder Kontrollverlauf; ohne Journal | Besitzer 2 bis 4; ID 0 |
| Prognose | ja, im Fork | ja, **nur** in die Kommando-Schnittstelle des eigenen Forks | nie im Hauptverlauf; Prognose-Kommando in der Startsekunde | Besitzer 1; ID wie beim Kandidaten |
| Nachweis | nein | nein | Kontrollverläufe spielt der Kern selbst ab (geloggte Spielerkommandos an ihrem Log-Index); der Nachweis liefert nur Wert und Fenster | – |
| Testgerüst unter `tests/` | ja | ja | nur in Testbauten | beliebig |

Nicht-Sender, die ausdrücklich nie `kommando_senden` aufrufen: Test-Messung (das System `messung`, siehe unten), Einstieg, Karte, Zeitraffer/Rückkehr/Logbuch, Reederei-Identität, Spielstand (die Wiedergabe aus Journal und Log ist Kern-intern), Liniennetz, Schiffe, Engpass, Wirtschaft, Fracht, Investitionen und Ereignisse (sie **besitzen** ihre Arten oder haben keine, senden aber nicht).

Der Kern nimmt Spielerkommandos nur im Zustand Live an (Kern Regel 13). Ein Fork hat eine eigene Instanz der Schnittstelle; ein Aufruf an die Schnittstelle des Hauptverlaufs aus einem Fork ist ausgeschlossen, weil der Fork nur die Referenz auf seine eigene Instanz erhält.

**Lesewege.** Alle Leser erhalten Lesesichten über den `LesesichtPort` des Kerns oder, für die Kern-Statusmeldung, über denselben Port.

> **Nachtrag 2026-12-19 (Erweiterung, siehe ADR-0013 und ADR-0014):** Zusätzlich zu den Zeilen der Tabelle erhalten Einstieg und Karte `NachweisSchliesszeiten` als Eingabe des Hosts (ADR-0013 Entscheidung 4; seit dem Nachtrag 2026-12-21 auch die Entscheidungs-Oberfläche), und das Gründungsblatt (Identität, UI) erhält `IdentitaetGruendungsdaten` als Eingabe des Hosts (ADR-0014 Entscheidung 4). Beides ist Konfiguration ohne Zustand, kein Leseweg über den `LesesichtPort`.

> **Nachtrag 2026-12-20 (ADR-0015):** In der Zeile Nachweis gilt `kommando_angenommen(kommando, log_index, zeit, wirkung, sichten)` mit dem Register des Hauptverlaufs; dazu kommen die Port-Aufrufe `kontrolle_gestartet` und `besuch_begonnen`. Die Karte erreicht den Nachweis nur über die Quittung `Host.nachweis_folge_begonnen` (ADR-0007, Nachtrag 2026-12-20). Status bleibt Accepted; Nachtrag vom Nutzer freigegeben am 2026-12-20 („Ja, 4a und 3c“).

| Leser | Darf lesen | Darf nicht lesen |
|---|---|---|
| Entscheidungs-Oberfläche | Lesesichten aller Fachsysteme, darunter die wirkungsfreie Abfrage `kauf_vorpruefen` der Investitionen-Lesesicht für jeden Kaufeintrag (Oberfläche Regel 9); Kern-Status (Live, „Netz holt auf“, „wird gesichert“, „nicht gesichert“, „woanders geöffnet“) über `LesesichtPort.kern_status()` | Kernzustand, Zustandsabschnitte |
| Karte und Netzdarstellung | Lesesichten von Weltdaten, Liniennetz, Schiffe, Engpass, Fracht, Brennpunkte, Prognose, Nachweis, Ereignisse, Identität | alles andere; kein Schreiben, kein Senden (Karte AC-12) |
| Zeitraffer, Rückkehr, Logbuch | `EreignisstromPort` (An- und Abmeldung, `t_lauf`), Zusammenfassungen, Lesesichten von Wirtschaft (`kasse_neu_ab`) und Nachweis | Kernzustand |
| KI-Reederei | Lesesichten von Liniennetz, Schiffe, Fracht (Welt-Ladung), Engpass, Wirtschaft, Investitionen (einschließlich `kauf_vorpruefen`, höchstens 4 je Zug, KI Regel 5), `identitaet_lesen()` (nur `heimatregion` von Besitzer 1) | Brennpunkte, Prognose, Nachweis, Lesesicht der Ereignisse, Anwesenheit, Besuch, Log (KI Regel 11, AC-42) |
| Brennpunkte und Maßnahmen | Lesesichten von Engpass, Liniennetz, Schiffe, Fracht; **Log-Lesesicht** (angenommene Spielerkommandos des laufenden Besuchs, Besuchsgrenze) | Zustandsabschnitte |
| Prognose | Fork des Kerns; im Fork Lesesichten von Wirtschaft (`wert_kumuliert`); die eigene Lesesicht im Snapshot trägt je Kandidat Stufe und „lohnt ab“, den Zustand des Laufs und die Anforderungsnummer des Laufs: die Nummer, die `PrognosePort.lauf_anfordern` zurückgegeben hat, oder beim selbst gestarteten Lauf nach dem Bestätigen die Nummer, die die Prognose ihm aus demselben Zähler vergeben hat; eine unterdrückte Anforderung liefert die Nummer dieses Laufs (ADR-0006 §2, „Anforderungsnummer“, 2026-12-11, I5) | Hauptverlauf-Zustand außer über den Fork |
| Nachweis | Lesesichten von Wirtschaft, Fracht (wartende TEU), Schiffe (`wartezeit_kai_s`), Liniennetz (Umlauf), Investitionen; **Prognose-Ablage** (Schlüssel `prognose` in `verwaltung`, Spielstand Regel 6), beim Fertigstellen je Eingriffs-ID gelesen, ohne eigene Kopie (Nachweis Regel 6). Alle Aufrufe des Kerns an den Nachweis laufen über den Port `NachweisPort` (ADR-0001 Key Interfaces und Entscheidung 3, ADR-0006 §3; 2026-12-11, I2, erweitert nach dem Re-Review R1), den der Nachweis implementiert und der Host vor dem Laden mit `Kern.nachweis_anmelden` anmeldet: `kommando_angenommen(kommando, log_index, zeit, wirkung)` nach der Wirkung jedes angenommenen Spielerkommandos, mit den Kontrollaufträgen als Rückgabe; `fensterende_erreicht(t_ende, vor_log_index, sichten)` und `zwischenstand_angelegt(t_z, eingriff_log_index, sichten)` mit dem `LesesichtRegister` des Hauptverlaufs; `kontrolle_am_halt(t_z, ohne_eingriff, t_ende, sichten)` mit dem Register des `KernFork`; dazu `naechste_grenze_s`, `zielzeit_bestaetigt`, `kontrolle_nicht_ermittelt`, `zuruecksetzen` und `fensterdaten_lesen`. Keiner dieser Aufrufe ist ein Hook des `Fachsystem`-Vertrags; der Nachweis ist kein registriertes Fachsystem | Zustandsabschnitte |
| Test-Messung (System `messung`) | Nachweis-Lesesicht, Prognose-Ablage, Investitionen, **Log-Lesesicht** (nur lesen, Baseline Teil C W3) | jedes Schreiben in Kernzustand, Log oder Journal und jeder Aufruf von `KommandoPort` (Test-Messung AC-1 und AC-2); den eigenen Abschnitt `messung` gibt sie an den Spielstand (siehe unten) |
| Einstieg | Lesesichten, Kern-Status | Zustandsabschnitte; sendet nichts (Einstieg AC-11) |
| Spielstand | Zustandsabschnitte über `abschnitt_schreiben` des Kerns, nicht über Lesesichten | – |

**`HausfarbenLeser` (2026-12-11, ADR-0004 §4, „Ausnahme Hausfarben“).** Nur das System `identitaet` hält den `HausfarbenLeser`. Es erhält ihn beim Aufbau vom Kern und sonst keine Darstellungsdaten. Kein anderes Fachsystem und kein Leser dieser Tabelle hält ihn; die Karte und alle anderen Darstellungsknoten lesen die Hausfarbe nur über `identitaet_lesen().hausfarbe_hex`. Der Hex-Wert entsteht nur beim Lesen und geht nie in Zustand oder Prüfsumme ein.

Die **Log-Lesesicht** ist neu gegenüber der Master-Architektur-Fassung nur im Namen; sie ist dort in Datenfluss 7 bereits vorgesehen. Sie liefert angenommene Spielerkommandos mit Log-Index, Zeit, Art, Besitzer, Eingriffs-ID und gezahltem Betrag, und sie ist selbst unveränderlich.

**`kauf_vorpruefen` (Ergänzung aus dem Architektur-Review, W-C).** `kauf_vorpruefen(besitzer, kommando)` ist eine wirkungsfreie Abfrage der Investitionen-Lesesicht. Sie hängt am `LesesichtPort`, nicht am `KommandoPort`. Sie ist kein Kommando und nicht Teil von `kommando_pruefen`. Sie liest `erschlossen(besitzer, hafen)` für jeden betroffenen bekannten Hafen: bei `linie_kaufen` alle Häfen der Folge, bei `schiff_kaufen` und `kai_kaufen` den Hafen. Die Antwort lautet `ok` oder `hafen_nicht_erschlossen`. Unbekannte Kennungen lässt sie durch; das Kommando lehnt sie dann mit `hafen_unbekannt` ab (Investitionen Regel 11). Die Abfrage ändert keinen Zustand und vergibt keine Eingriffs-ID. Eine Ablehnung steht nicht im Log und erhöht den Fehlerzähler nicht (KI Edge Cases, Z.327). Aufrufer sind nur die Entscheidungs-Oberfläche und die KI-Reederei (Investitionen Z.49 und Z.105, KI Z.38 und Z.94). Die Oberfläche prüft damit jeden Kaufeintrag, bevor sie ihn zeigt (Oberfläche Regel 9). Die KI ruft sie bei Käufen vor `kommando_pruefen`, höchstens viermal je Zug in den Stufen S3, S4, S6 und S7 (KI Regel 5). Weil „erschlossen“ nur vorgeprüft wird, läuft ein geloggter Kauf im Kontrollverlauf auch dann, wenn dort eine frühere Erschließung fehlt (Investitionen Regel 11). Der Matrix in Abschnitt 8 fügt diese Ergänzung keine Zeile hinzu, weil die Lesewege der KI dort auch sonst nicht stehen (siehe offene Fragen).

**Schreibweg in die eigenen Abschnitte `einstieg`, `logbuch` und `messung` (Ergänzung aus dem Architektur-Review).** Diese drei Schlüssel sind reservierte Abschnitte des Platzes, keine Zustandsabschnitte eines Fachsystems. Meldet ein Fachsystem einen davon an, scheitert der Build (Spielstand Regel 6). Sie gehören nicht zur Prüfsumme des Simulationszustands, wohl aber zur Datenprüfsumme des Platzes (Spielstand Regel 6; Einstieg Regel 12; Zeitraffer Regel 18; Test-Messung Regel 8). Sie laufen deshalb nicht durch die Prüfsummen-Senke des `AbschnittSchreiber` (Abschnitt 2). Den Inhalt legt jeweils der Eigentümer fest: Einstieg für `einstieg`, Zeitraffer, Rückkehr, Logbuch für `logbuch`, Test-Messung für `messung` (Spielstand Regel 6). Einstieg und Zeitraffer gehören zur Darstellung (ADR-0007). Die Test-Messung ist eine Messschicht auf der Host-Seite (Test-Messung Z.18).

- **Wer und wohin.** Der Eigentümer gibt seinen Abschnitt an den Spielstand, der ihn mit dem Platz sichert und beim Laden zurückgibt (Einstieg Z.118, Zeitraffer Z.100, Test-Messung Z.94). Der Weg führt nicht über `KommandoPort` und nicht in den Kernzustand; kein Eigentümer sendet dafür ein Kommando.
- **Über welche Schnittstelle.** Seit 2026-12-11 legt ADR-0002 §15 das fest: Der Spielstand definiert `EigenabschnittQuelle`, die Eigentümer implementieren sie, und der Host meldet jede Quelle mit `eigenabschnitt_anmelden` an. Der Spielstand zieht die Werte beim Bauen eines Platzes über `wert_lesen()` und fügt sie neben die Abschnitte des Kerns; `SpeicherPort.platz_schreiben` und der Kern sehen die drei Schlüssel nicht. Die Darstellung nutzt den Spielstand-Adapter weiterhin nicht direkt (ADR-0007).
- **Wann.** Der Eigentümer setzt die Werte sofort im Speicher. Gesichert werden sie mit dem nächsten vollen Platz an den Sicherungspunkten (Spielstand Regel 7), also am Ereignisrand und ohne offenen Journal-Eintrag (Spielstand Regel 8; Einstieg Regel 12). Den Besuchssatz der Test-Messung hängt sie beim Öffnen an, also vor dem Sicherungspunkt am Ende des Nachholens (Test-Messung Z.47, TR-messung-003).
- **Laden und neue Welt.** Fehlt `einstieg` beim Laden, legt Einstieg ihn mit false und false an (Einstieg Regel 12). Fehlt `logbuch`, beginnt das Logbuch leer (Zeitraffer, Edge Cases). Eine höhere Version von `messung` als im Build lässt das Laden scheitern; bei kleinerer Version laufen die Migrationen der Test-Messung (Test-Messung, Edge Cases). Bei einer neuen Welt übernimmt der Spielstand `messung` und `einstieg` in den ersten Platz (Spielstand Regel 1). Für `logbuch` legt ADR-0002 §15 fest, dass Zeitraffer bei einer neuen Welt den leeren Wert liefert (`neue_welt_wert()`); die GDD-Folge-Änderung dazu ist in ADR-0002 gemeldet.
- **Headless.** `logbuch` gibt es headless und im Golden-Run nicht (Zeitraffer Regel 18).

> **Nachtrag 2026-12-21 (ADR-0007 §3a):** Die „Zusammenfassungen“ in der Zeile „Zeitraffer, Rückkehr, Logbuch“ der Tabelle oben sind der Ring `LogbuchZusammenfassungen` des Hauptverlaufs. Damit der Eintrag für `stichtag` den Saldo der Periode trägt, hat die Basisklasse den optionalen Hook `logbuch_werte(ereignis) -> PackedInt64Array` (Key Interfaces). Der Kern ruft ihn nur im Hauptverlauf, nur nach dem Lauf eines Ereignisses der Arten aus ADR-0007 §3a Punkt 3 und nur beim besitzenden System. Der Hook liest nur, ändert keinen Zustand und geht nicht in die Prüfsumme ein. Standard ist ein leeres Array; dann bleiben Wert 4 und 5 wie im Strom. Wirtschaft und Abrechnung liefert für `stichtag` `[saldo, 0]` aus der eben abgeschlossenen Periode. Status bleibt Accepted; Nachtrag vom Nutzer freigegeben am 2026-12-21 („A“, Saldo über den Hook).

Zwei Punkte weichen von Wortlauten ab und stehen in der Liste „Widersprüche“ weiter unten: Test-Messung ist **kein** Sender (anders als in `architecture.md`, Abschnitt „Kommando-Sender“, Zeile „Test-Messung und Testgerüst“), und Brennpunkte **sendet** nicht, sondern erzeugt Kandidaten (anders als Kern Z.106, „gibt an den Kern: Maßnahmen als Kommandos“, wenn man „gibt“ als Senden liest).

### 8. Synchrone Fachaufrufe zwischen Core-Systemen im selben Ereignis

Fachsysteme rufen sich innerhalb eines Ereignisses oder Kommandos **direkt und synchron** auf. Meldungen wie `takt_geaendert`, `linie_angelegt`, `linie_aufgeloest`, `kai_zugewiesen` sind direkte Aufrufe und **keine Ereignisarten** (Liniennetz Z.284, Baseline Teil A, Widerspruch 2). Godot-Signale, `call_deferred`, Autoloads oder ein Ereignisbus sind im Kern und in den Fachsystemen verboten, weil Verbindungsreihenfolge und Zeitpunkt die Determinismusgarantie gefährden.

Jedes System bietet seine aufrufbare Schnittstelle als abstrakte API-Klasse an (`src/systeme/<system>/api/<system>_api.gd`, zum Beispiel `LiniennetzApi`). Ein Aufrufer bekommt nur die APIs, die die Matrix erlaubt; er erhält sie seit dem Nachtrag vom 2026-12-12 nicht per Konstruktor, sondern im Hook `apis_verdrahten` über das `ApiRegister` (Abschnitt 1, „Verdrahtung in zwei Phasen“). Erlaubt sind **ausschließlich** diese Richtungen (Aufrufer → Angerufener: Aufrufe); alles, was nicht in der Matrix steht, ist verboten:

| Aufrufer → Angerufener | Aufrufe | Art | Quelle |
|---|---|---|---|
| Schiffe → Liniennetz | `abfahrt_reservieren`, `abfahrt_erfolgt`, `abfahrten_neu`, `abfahrt_storniert` | Wirkung | Liniennetz Dependencies, Schiffe Dependencies |
| Liniennetz → Schiffe | `takt_geaendert(linie)`, `linie_aufgeloest(linie)` | Meldung | ebenda |
| Liniennetz → Fracht | `linie_angelegt(linie)`, `linie_aufgeloest(linie)` | Meldung | Fracht Dependencies |
| Schiffe → Fracht | `ladung_holen`, `ladung_abgeben`, `ladung_zurueck`, `linie_bedient(linie, bedient)` | Wirkung | Fracht Regeln 9 bis 11 und 15 |
| Fracht → Engpass | `lade_regeln(besitzer, hafen)`; `wert_ersatz(herkunft, ziel)` (Nachtrag 2026-12-12) | lesend; `wert_ersatz` reine Funktion | Engpass Dependencies; Engpass Formulas `wert_ersatz`, Regel 7 (Story engpass/018) |
| Schiffe → Engpass | `kai_anfragen`, `kai_freigeben`, `kai_verlassen` | Wirkung | Engpass Regeln 3 bis 5 |
| Engpass → Schiffe | `kai_zugewiesen(schiff)` | Rückruf, **wiedereintretend** | Engpass Regel 4 |
| Fracht → Wirtschaft | `fracht_abgeliefert(besitzer, herkunft, ziel, menge)` | Meldung | Fracht Dependencies |
| Ereignisse → Fracht | `nachfrage_faktor(hafen, faktor_pm, dauer_s)` | Wirkung, kann ablehnen | Ereignisse Regel 7 |
| Investitionen → Wirtschaft | `kauf_pruefen`, `kauf_buchen` | Prüfung und Wirkung | Wirtschaft Dependencies |
| Investitionen → Liniennetz | Teilprüfung und -wirkung `linie_anlegen`, `linie_aufloesen` | Wirkung | Liniennetz Dependencies |
| Investitionen → Schiffe | Teilprüfung und -wirkung `schiff_anlegen`; im Startzustand (`startzustand_anlegen`) zusätzlich die Teilwirkung `schiffszahl_setzen(linie, 1)` ohne Kommando-Log (Nachtrag 2026-12-12), mit dem Posten der Startladung (Nachtrag 2026-12-24) | Wirkung | Schiffe Dependencies; Investitionen Regel 15 (Story schiffe/015) |
| Investitionen → Engpass | Teilprüfung und -wirkung `kais_setzen` | Wirkung | Engpass Regel 6 |
| Investitionen → Fracht | `startladung(besitzer, hafen, ziel, menge)`, nur im Startzustand (`startzustand_anlegen`), ohne Kommando-Log; liefert den Posten (Nachtrag 2026-12-24) | Wirkung | Fracht Regel 16; Investitionen Regel 15 |
| Investitionen → Reederei-Identität | `identitaet_lesen()`, nur `spieler_heimathafen` (Heimathafen von Besitzer 1), gelesen im Startzustand (`startzustand_anlegen`) und in der Prüfung, wo die Heimatregion gebraucht wird; schreibt nie (Nachtrag 2026-12-20, vom Nutzer freigegeben am 2026-12-20) | Lesen | Investitionen Regel 15 und Dependencies (Reederei-Identität, weich) |
| Engpass → Wirtschaft | `erloes_je_teu(herkunft, ziel)` | lesend, reine Funktion | Wirtschaft Dependencies |
| Wirtschaft → Schiffe | Flotte je Klasse (Lesesicht) | lesend | Wirtschaft Z.55 (Betriebskosten) |
| Liniennetz → Schiffe | `schiffe_zugeteilt` (Lesesicht) | lesend | Liniennetz Dependencies |
| Engpass → Liniennetz | `takt_h` (Lesesicht) | lesend | Engpass Dependencies |
| Liniennetz → Engpass | Zahl wartender Schiffe je Linie (Lesesicht) | lesend | Liniennetz Dependencies |
| Liniennetz → Schiffe | `umlauf_s(haefen, bezugsklasse)` über den Port `UmlaufQuelle` (definiert von Liniennetz unter `src/systeme/liniennetz/api/umlauf_quelle.gd`, umgesetzt von Schiffe) (Nachtrag 2026-12-12) | lesend, reine Funktion | Liniennetz Formulas `schiffe_bedarf` (Stories liniennetz/021, schiffe/035) |
| Engpass → Fracht | wartende Ladung je (Besitzer, Hafen) aus der Fracht-Lesesicht, gelesen über das `LesesichtRegister` des Verlaufs (Nachtrag 2026-12-12) | lesend | Engpass Regel 12, Lesesicht (Stories engpass/019, engpass/021) |

**Begründung zu `wert_ersatz` (Nachtrag 2026-12-12).** `wert_ersatz` ist eine Methode der `EngpassApi` und kein Feld in `LadeRegeln`, weil `LadeRegeln` je (Besitzer, Hafen) gilt und genau drei feste Felder hat (Engpass Regel 12), `wert_ersatz` aber von (Herkunft, Ziel) jeder einzelnen Ladung abhängt und als Feld eine Tabelle aller Paare würde. Engpass rechnet ihn aus `erloes_je_teu` von Wirtschaft (Zeile Engpass → Wirtschaft); Fracht darf Wirtschaft nur mit `fracht_abgeliefert` rufen. Engpass holt die `WirtschaftApi` dafür in `apis_verdrahten` über das `ApiRegister`, im Hauptverlauf wie in jeder Fork-Kopie; eine Setzmethode des Hosts gibt es nicht (Nachtrag 2026-12-16).

**Wiedereintritt.** Der Aufruf Schiffe → Engpass `kai_freigeben` löst im selben Schritt `kai_zugewiesen` bei Schiffe aus; dieser Weg ist der einzige erlaubte Wiedereintritt. Er ist so definiert: Engpass weist Schiff für Schiff zu und ruft nach jeder einzelnen Zuweisung zurück (Engpass Regel 4); Schiffe darf im Rückruf keinen weiteren Engpass-Aufruf `kai_anfragen` für dasselbe Paar (Besitzer, Hafen) auslösen. Eine Tiefengrenze im Aufrufbaum (Vorschlag: 4 Ebenen) ist ein Test-Invariant; der Testbau bricht ab, wenn sie überschritten wird.

**Erzwingung.** Ein Scan-Test unter `tests/unit/simulationskern/` (Nachtrag 2026-12-12; vorher `tests/unit/kern/`) prüft, dass kein Fachsystem eine konkrete Klasse eines anderen Fachsystems per `preload`, `load` oder `class_name`-Bezug nennt, sondern nur `*Api`- und `Lesesicht`-Klassen aus der Matrix sowie die Port-Klassen, die die Matrix nennt (bisher nur `UmlaufQuelle`, Nachtrag 2026-12-12). Die Lesewege aus Abschnitt 7 (Lesesichten anderer Systeme, für die KI und die Oberfläche auch `kauf_vorpruefen` der Investitionen-Lesesicht) sind keine Fachaufrufe nach dieser Matrix; der Scan lässt sie zu, solange sie nur `Lesesicht`-Klassen nennen (Ergänzung vom 2026-12-06). Ein zweiter Test prüft in Testbauten über ein Aufrufprotokoll, dass in `SZ` (Kern-Fixture) kein Aufrufpaar außerhalb der Matrix vorkommt.

Das Verhalten bei **Fehlaufrufen** gilt wie in den GDDs: Der Zustand bleibt, der Fehlerzähler E des Kerns steigt um 1 (Liniennetz, Engpass; Kern Regel 7). Dafür bietet der Kern eine einzige Methode `Kern.fehler_melden(art, schluessel)`, und kein System führt dafür einen eigenen Zähler außer Ereignisse (Abschnitt 13).

### 9. Invarianten-Prüfung über Systemgrenzen

Werte, die zwei Systeme halten, prüft eine Invarianten-Prüfung. Jedes System liefert über `invarianten()` eine Liste von `Invariante`-Objekten; eine Invariante liest **ausschließlich Lesesichten** und ruft keine Wirkung auf, damit sie keine neue Kopplung schafft. Die Prüfung läuft in Systemordnung. Die drei benannten Invarianten:

1. **Engpass `belegt` gegen Schiffe „Am Kai“.** Für jedes Paar (Besitzer, Hafen) ist `belegt` gleich der Zahl der Schiffe des Besitzers im Zustand Am Kai am Hafen (Engpass Regel 2 und Edge Case „Spielstand geladen“).
2. **Fracht, bediente Linien, gegen `schiffe_zugeteilt`.** Die Menge der bedienten Linien eines Besitzers in Fracht ist gleich der Menge der aktiven Linien mit `schiffe_zugeteilt` ≥ 1 (Fracht Regel 8 und 15).
3. **Wirtschaft, Kaufmarken, gegen Flotte.** Je Konto und Klasse ist die Zahl der Kaufmarken höchstens die Zahl der Schiffe dieser Klasse (Wirtschaft Edge Case „Lesesicht der Flotte und Kaufmarken passen nicht zusammen“).

**Wann.** Nach dem Laden läuft die Prüfung in jedem Build einmal. In Testbauten läuft sie zusätzlich nach jedem Ereignis und nach jedem Kommando; ein Verstoß bricht den Test ab und nennt Invariante, Systeme und Zeit. Ob der Kern in einem Testbau läuft, entscheidet **nicht** der Kern (`OS.has_feature` ist im Kern verboten, Kern AC-02): Der Host oder das Testgerüst übergibt `KernEinstellungen.testbau` beim Start; der Host übergibt immer `false`, nur das Testgerüst `true`. Im Messbau ist `testbau` aus; dort läuft die Prüfung nur nach dem Laden wie in jedem Build (2026-12-11, Architektur-Review 2026-12-11, I1; ADR-0008 §6).

**Was bei einem Verstoß nach dem Laden gilt.** Im Spielerbetrieb **gelingt das Laden**, der Fehlerzähler E steigt je verletzter Invariante um 1, und der Host protokolliert Invariante und Schlüssel des ersten Falls lokal (Kern Z.426). Begründung: Ein gültiger, nur widersprüchlicher Spielstand sperrt den Spieler sonst dauerhaft aus seiner Welt (der Export bliebe der einzige Weg), und Engpass Z.309 sagt selbst, ein solcher Stand falle „unter die Prüfsummen-Regeln des Kerns“, also unter E. Golden-Run und CI scheitern bei E > 0 ohnehin. Die Alternative „Laden scheitert“ ist im Abschnitt Alternativen beschrieben; sie ist strenger, aber wäre die einzige Stelle, an der ein lesbarer, migrierter Abschnitt allein wegen einer Querbeziehung das Laden verweigert. **Entscheidung des Nutzers vom 2026-12-12: Laden gelingt, E+1, Protokoll.**

Zur Laufzeit gilt unverändert die GDD-Regel der Wirtschaft: Passen Flotte und Kaufmarken nicht zusammen, wird `sekunden_c` der Klasse 0 und E steigt um 1.

### 10. Tag-Listen entfallen

Nach der Nutzerentscheidung vom 2026-11-23 gibt es im MVP **keine Tag-Listen**. Die Eingriffs-ID steht nur im Kommando und im Kommando-Log; Fachsysteme tragen keine Tags, geben keine Tags zurück und kopieren keine Tags in Folgeereignisse. Die Zuordnung eines Ergebnisses zu einem Eingriff läuft über den Kontrollverlauf (Kern Regel 17 bis 19), nicht über Tags. Folgen für die Signaturen: Posten (Fracht), Rückgabe von `abfahrten_neu` und `abfahrt_reservieren` (Liniennetz), `fracht_abgeliefert` und `kauf_buchen` (Wirtschaft) und Bewegungsobjekte erhalten **kein** Tag-Feld. Die Technical-Requirements-Zeilen, die Tags nennen (Baseline: TR-liniennetz-001 und -003, TR-fracht-001, -007 und -008, TR-schiffe-001, TR-wirtschaft-005, TR-investitionen-007, TR-ereignisse-002, TR-ki-004), sind insoweit überholt. Die Folge-Änderungen in den GDDs stehen im Abschnitt GDD-Folge-Änderungen.

### 11. Ein Ereignis über `c_max_us` muss das besitzende System teilen

Allgemeine Regel: Kein Ereignis darf die Kosten `c_max_us` (2 000 µs, Klasse B, Kern Z.485) überschreiten, weil eine Scheibe sonst höchstens `scheiben_budget_us` + `c_max_us` nicht mehr einhält (Kern Z.289). Ein Ereignis, das das könnte, **teilt das besitzende System**: Es verarbeitet einen Teil, merkt den Fortschritt im eigenen Zustandsabschnitt und plant ein Folgeereignis derselben Art, derselben Quelle und derselben Sekunde mit größerer Nummer. Der Schlüssel des Folgeereignisses ist dann größer als der des laufenden (Kern Regel 5), also zulässig. Das Teilen ändert das Ergebnis nicht, solange der Teilzustand in der Prüfsumme liegt.

**KI-Zug.** Die Befund-Schwelle der KI wird an `c_max_us` gekoppelt (Nutzerentscheidung 2026-11-23): Ein einzelner Zug mit `ki_zug_us` über `c_max_us` ist ein Befund für den `technical-director` (das Maximum zählt, weil die Scheibengarantie je Ereignis gilt). Ein 99. Perzentil zwischen 380 µs und `c_max_us` ist eine Warnung im Messbau. Das ersetzt die bisherige Schwelle 3 800 µs (KI Z.284, AC-45, Z.560). Das bisher vorgeschlagene Gegenmittel `ki_takt_s` 7 200 hilft für die Scheibengarantie nicht, weil es die Zahl der Züge halbiert, nicht die Kosten des einzelnen Ereignisses; ein wirksames Gegenmittel wäre das Teilen des Zugs (Prüfleiter in Stufen, Folgeereignis `ki_zug` in Phase 60 derselben Sekunde). Im MVP wird nicht vorsorglich geteilt, weil das ein neues Zustandsfeld in `ki` bräuchte und KI Regel 3, Regel 4 und AC-2 ändern würde; erst ein Befund löst die Entscheidung des `technical-director` aus. Das Budget `ki_zug_us` ≤ 380 µs (Klasse B, KI) bleibt als Planwert; zwischen 380 µs und `c_max_us` ist es eine Warnung im Messbau, über `c_max_us` ein Befund. Die Messung steht im Zeitraffer-Spike bzw. an der Stelle, an der `ki_zug_us` gemessen wird; sie steht nicht in `production/estimates/pruefpunkt-a-messliste.md`.

Der Messbau (nicht der Spielerbetrieb) erfasst, geschaltet über `KernEinstellungen.messbau` und nicht über `testbau` (2026-12-11, I1; ADR-0008 §6 und §7), je Ereignisart Anzahl, Summe und Maximum der Kosten in µs mit der vom Host injizierten Uhr; Werte unter dem Zehnfachen der Timer-Auflösung von Safari (1 000 µs) gelten als „nicht gemessen“ (Spike 2) und werden über viele Scheiben aggregiert. Ein Ereignis mit Maximum über `c_max_us` fällt im Messbau durch.

### 12. Ereignisbudget je System: offene Messung

Die Kernkosten betragen 8,0 µs je Ereignis (Spike 2, künstliche Ereignisse, iPhone), das Planungsmittel über alle Systeme 38 µs je Ereignis (`c_e_us`, Platzhalter); es bleiben 30,6 µs je Ereignis für alle Fachsysteme. `ereignisse_pro_tag` ist nur der Platzhalter 26 000; daraus folgen `flotte_max` 150 (Schiffe) und der gemeinsame Anteil 7 800 Ereignisse je Tag für Fracht, KI, Abrechnung und Ereignisse (Fracht Z.173 bis 183; Schiffe `anteil_schiffe_pm` 700 ‰). **Es gibt keine Aufteilung der 38 µs je System**, und die Messliste `production/estimates/pruefpunkt-a-messliste.md` enthält keine Zeile dafür. Nach der Nutzerentscheidung vom 2026-11-24 kommt sie nicht in die Messliste: Sie wird in der jeweiligen Story über ihre Abnahmekriterien gemessen, und zwar in der Story, die `flotte_max` festlegt. Dieses ADR legt nur das Messwerkzeug fest (Kosten je Ereignisart im Messbau, Abschnitt 11) und lässt die Zahlen leer. Das Ergebnis geht an den `technical-director`; die Aufnahme in die Messliste ist Sache des `producer`.

### 13. Doppelter Fehlerzähler: Ereignisse (F) gegen Kern (E)

Das System Ereignisse führt einen eigenen Fehlerzähler F in seinem Abschnitt (Ereignisse Regel 7 und 12); der Kern hat den Zähler E in der Prüfsumme (Kern Regel 7). **Die CI prüft beide.** Im Golden-Run und im Standardszenario `SZ` ist jeder Wert von E und jeder Wert eines System-Zählers über 0 ein Fehlschlag (Kern Z.426, erweitert). F zählt **nicht zusätzlich** in E. Dafür bietet die Basisklasse `fehlerzaehler() -> int` (Standard 0); der Golden-Run-Bericht und der CI-Lauf melden E und alle System-Zähler einzeln, und Tests, die einen Zähler absichtlich erhöhen, sind ausgenommen (Kern Z.426).

Begründung: Beides zu prüfen ändert keinen Approved-GDD-Text und keine Prüfsumme. F nach E zu melden würde jeden Ablehnungsfall von `nachfrage_faktor` in die Prüfsumme des Kerns tragen und Ereignisse Regel 7 sowie Kern Regel 7 ändern. Die Alternative steht unter Alternativen.

### 14. Testordner und sichtbare Fristen (Nachtrag 2026-12-12)

**Testordner.** Test- und Fixture-Ordner sind die Testwurzel plus Epic-Name: `tests/unit/<epic>/`, `tests/integration/<epic>/`, `tests/fixtures/<epic>/` (zum Beispiel `tests/unit/simulationskern/`, `tests/unit/engpass/`). Der Scan-Test aus Abschnitt 8 liegt in `tests/unit/simulationskern/`, nicht in `tests/unit/kern/`. Abweichende Pfade in GDDs gelten als veraltet.

**Sichtbare Fristen.** `UhrPort` bleibt unverändert; er liefert weiter nur die Spielzeit `jetzt_s()`. Wie Kern und Spielstand erfahren, dass die in sichtbarer Zeit gemessenen Fristen `journal_frist_ms`, `platz_frist_ms` und `nachhol_sicherung_s` abgelaufen sind (ADR-0003 §6), regelt ein späterer Nachtrag vor `host/story-014`.

**Sichtbare Fristen, Weg des Ablaufs (Nachtrag 2026-12-13, V7).** Der Host meldet einmal je Iteration den Stand seines Zählers sichtbarer Zeit mit `Kern.sichtbare_zeit_setzen(ms: int)` und `Spielstand.sichtbare_zeit_setzen(ms: int)` (ADR-0003 §6). Kern und Spielstand merken sich den Zählerstand am Beginn einer Frist und vergleichen selbst mit dem Wert aus Klasse B; es entsteht kein neuer Port. Fachsysteme sehen weder den Zähler noch die Fristen; der Modulvertrag (Abschnitte 1 bis 13) bleibt unverändert. Umsetzung: `host/story-014`, Anwendung in `simulationskern/story-028`, `spielstand/story-012`, `spielstand/story-032` und `simulationskern/story-030`.

**Offener Punkt aus dem Nachtrag.** Abschnitt 2 nennt neben `nach_laden_ableiten` noch `nach_fork_ableiten()`, die Basisklasse hat diese Methode aber nicht (Key Interfaces). Der Nachtrag nimmt sie nicht als Hook auf; die Basisklasse hat sieben Hooks. Ob die Ableitung nach dem Fork über `nach_laden_ableiten` läuft (so der Doc-Kommentar in Key Interfaces, „nach Laden, Gründung und Fork“) und der Name in Abschnitt 2 nur veraltet ist, klärt ein späterer Nachtrag.

### Architecture Diagram

```
                       Host (injiziert Uhr, Scheibenbudget, Speicher, KernEinstellungen.testbau/.messbau)
                                          |
                       +------------------v-------------------+
   KommandoPort  ----> |            Simulationskern            | <---- EreignisstromPort
   LesesichtPort <---- |  Terminkalender  Log  Zähler  Fork    |
                       |  Systemordnung, Ereignisart-Liste     |
                       +--+--------+--------+--------+--------+
                          | registriert (Fachsystem, @abstract)
      +-----------+-------+----+-----------+-----------+--------------+
      v           v            v           v           v              v
  Liniennetz    Schiffe      Fracht     Engpass    Wirtschaft   Investitionen / KI / Ereignisse
      ^   ^         ^   ^                ^  ^         ^              |
      |   +---------+---+--- *Api-Aufrufe nach Matrix (synchron, Abschnitt 8) ----+
      +-- Lesesichten (unveränderlich) --> Karte, Oberfläche, Zeitraffer, Brennpunkte, KI (eingeschränkt)
```

### Key Interfaces

Pseudocode in GDScript-Notation; die Signaturen sind verbindlich, die Rümpfe nicht.

```gdscript
## src/kern/modul/fachsystem.gd
## Basisklasse jedes Fachsystems. Kein Knoten, keine Engine-Singletons.
@abstract
class_name Fachsystem extends RefCounted

## Zustandsschlüssel des Abschnitts, zum Beispiel &"liniennetz".
@abstract func schluessel() -> StringName
## Aktuelle Version des Abschnitts.
@abstract func version() -> int
## Schreibt den Abschnitt in fester Feldreihenfolge.
@abstract func abschnitt_schreiben(schreiber: AbschnittSchreiber) -> void
## Liest den Abschnitt auf einer Kopie, migriert Version für Version; false bei Scheitern.
@abstract func abschnitt_lesen(leser: AbschnittLeser, version: int) -> bool
## Tiefe Kopie des Zustands für einen Fork; unveränderliche Ableitungen dürfen geteilt werden.
@abstract func kopieren() -> Fachsystem
## Ereignisarten dieses Systems, nur Namen; IDs und Phasen kommen aus den Regeldaten.
@abstract func ereignisarten() -> Array[StringName]
## Kommandoarten, die dieses System besitzt.
@abstract func kommandoarten() -> Array[StringName]
## Wirkungsfreie Prüfung; gibt Annahme oder den ersten Grund in Tabellenreihenfolge zurück.
@abstract func kommando_pruefen(kommando: Kommando) -> PruefErgebnis
## Wiederholt die Prüfung, wendet das Kommando an und liefert die Wirkung (gezahlter Betrag; ab 2026-12-20 auch alter_wert, ADR-0015).
@abstract func kommando_anwenden(kommando: Kommando) -> Wirkung
## Behandelt ein Ereignis der eigenen Ereignisarten.
@abstract func ereignis_behandeln(ereignis: Ereignis) -> void

## Hook: Startzustand einer neuen Welt (Abschnitt 1, ADR-0001 Entscheidung 7), in Systemordnung.
## Standard: leerer Abschnitt in der aktuellen Version. Nur identitaet wertet gruendung aus.
func startzustand_anlegen(gruendung: Gruendung, lesesichten: LesesichtRegister) -> void:
	return
## Hook: Abgeleitetes neu aufbauen, nach Laden, Gründung und Fork, in Systemordnung.
func nach_laden_ableiten(lesesichten: LesesichtRegister) -> void:
	return
## Hook: nach jedem abgeschlossenen Ereignis oder Kommando (Fracht: Wegplan genau einmal).
func abschluss_nach_aufruf() -> void:
	return
## Hook (Nachtrag 2026-12-21, ADR-0007 §3a): Werte 4 und 5 des Logbuch-Eintrags zu einem eben gelaufenen Ereignis.
## Nur Hauptverlauf, nur lesend, ohne Wirkung auf Zustand und Prüfsumme. Leer: Werte wie im Ereignisstrom.
func logbuch_werte(ereignis: Ereignis) -> PackedInt64Array:
	return PackedInt64Array()
## Invarianten, die über Systemgrenzen gelten; nur Lesesichten lesen.
func invarianten() -> Array[Invariante]:
	return []
## Eigener Fehlerzähler, den die CI zusätzlich zu E prüft.
func fehlerzaehler() -> int:
	return 0
## Hook (Nachtrag 2026-12-12): einmal beim Start, in Systemordnung, vor Laden und Gründung;
## holt die APIs anderer Systeme, die die Matrix (Abschnitt 8) erlaubt. Zweiter Aufruf: Startfehler.
func apis_verdrahten(register: ApiRegister) -> void:
	return
## Hook (Nachtrag 2026-12-12): nur beim Laden, in Systemordnung, nach allen nach_laden_ableiten;
## trägt Schritt 9 der Ladefolge (ADR-0002 §9). Nicht nach Gründung oder Fork.
func nach_laden(ladekontext: Ladekontext) -> void:
	return
```

```gdscript
## src/kern/modul/api_register.gd (Nachtrag 2026-12-12)
## Gibt einem Fachsystem in apis_verdrahten die APIs und Port-Objekte anderer Systeme desselben
## Verlaufs heraus, nur in den Richtungen der Matrix. Befüllung: offen für Simulationskern Story 008.
class_name ApiRegister extends RefCounted
## API (zum Beispiel &"EngpassApi") oder Port (zum Beispiel &"UmlaufQuelle") des Systems angerufener;
## eine Anfrage außerhalb der Matrix ist ein Startfehler.
func api(angerufener: StringName, rolle: StringName) -> RefCounted

## src/kern/modul/ladekontext.gd (Nachtrag 2026-12-12)
## Eingabe des Hooks nach_laden; nur lesen.
class_name Ladekontext extends RefCounted
## Register des Hauptverlaufs nach Schritt 8.
var lesesichten: LesesichtRegister
## true, wenn die Regeldaten-Version von der im Platz abweicht (ADR-0002 §9 Schritt 7).
var regeldaten_gewechselt: bool
```

```gdscript
## src/kern/modul/lesesicht.gd
## Unveränderliche Sicht auf einen Snapshot; enthält nur Werte oder tiefe Kopien (duplicate(true), bei Resource duplicate_deep()).
class_name Lesesicht extends RefCounted

var snapshot_id: int          # −1, wenn aus einem LesesichtRegister gelesen (Abschnitt 3)
var gueltig_ab_s: int

## src/kern/modul/lesesicht_register.gd (2026-12-11, I3)
## Lesesichten aller Fachsysteme EINES Verlaufs (Hauptverlauf oder KernFork), gelesen aus dessen
## aktuellem Stand; kein Snapshot, kein Zwischenspeicher, Rückgaben nur für den laufenden Aufruf.
class_name LesesichtRegister extends RefCounted
## Lesesicht des Fachsystems mit diesem Zustandsschlüssel, zum Beispiel &"wirtschaft";
## der Aufrufer kennt nur den Lesesicht-Typ des Systems, nie dessen konkrete Klasse.
func sicht(schluessel: StringName) -> Lesesicht
## Laufzeit des Verlaufs in Spielsekunden.
func laufzeit_s() -> int
```

### Implementation Guidelines

Diese Regeln sind für `/create-control-manifest` und `/dev-story` gedacht.

- Ein Fachsystem **muss** von `Fachsystem` erben und **muss** den Zustandsabschnitt in einer im Code dokumentierten, festen Feldreihenfolge schreiben und lesen.
- `@abstract` **muss** in der dokumentierten Form stehen: Annotation in eigener Zeile vor `class_name`, abstrakte Methoden ohne Rumpf. Jede Überschreibung mit typisierter Rückgabe **muss** in allen Pfaden ein explizites `return` haben.
- Variadische Argumente **dürfen nicht** in Schnittstellen zwischen Systemen verwendet werden, damit Signaturen statisch prüfbar bleiben.
- Zustand in Packed-Arrays **darf nicht** über einen Setter beobachtet werden (Setter auf Packed-Array-Eigenschaften laufen seit 4.7 beim Schreiben eines Elements nicht mehr). Schmutzmarken und Änderungsverfolgung **müssen** in ausdrücklichen Methoden gesetzt werden.
- `kommando_pruefen` **muss** wirkungsfrei sein; es **darf nicht** Zähler, Zufallsindex, Fehlerzähler oder Ereignisse verändern.
- Ablehnungsgründe **müssen** in der Reihenfolge der GDD-Tabelle geprüft werden; der Test je System **muss** diese Reihenfolge belegen.
- Lesesichten **müssen** Werte oder tiefe Kopien liefern (`duplicate(true)` bei Array und Dictionary, `duplicate_deep()` bei verschachtelten `Resource`-Bäumen); ein flaches `duplicate()` auf verschachtelten Werten **ist verboten**; ein Schreibversuch in eine Rückgabe **darf nicht** die Prüfsumme ändern.
- Zwischen Fachsystemen **darf nur** synchron und nur in den Richtungen der Matrix (Abschnitt 8) aufgerufen werden; Godot-Signale, `call_deferred`, Autoloads und Ereignisbusse **dürfen nicht** verwendet werden.
- Kein Fachsystem **darf** eine konkrete Klasse eines anderen Fachsystems nennen; nur `*Api`, `Lesesicht` und die Port-Klassen der Matrix (bisher `UmlaufQuelle`; Nachtrag 2026-12-12).
- APIs anderer Fachsysteme **müssen** im Hook `apis_verdrahten` über das `ApiRegister` geholt werden, **nicht** im Konstruktor; der Konstruktor erhält nur Ports und Objekte des Hosts. Ein zweiter Aufruf von `apis_verdrahten` **ist** ein Startfehler (Nachtrag 2026-12-12).
- Arbeit für Schritt 9 der Ladefolge **muss** in `nach_laden` stehen, nicht in `nach_laden_ableiten`; `nach_laden` läuft nur beim Laden (Nachtrag 2026-12-12).
- Tests **müssen** unter Testwurzel plus Epic-Name liegen (`tests/unit/<epic>/`, `tests/integration/<epic>/`, `tests/fixtures/<epic>/`; Abschnitt 14).
- Kein Fachsystem **darf** `OS`, `Time`, `Engine` oder ein `Node` verwenden; Testbau- und Messbau-Schalter (`testbau`, `messbau`) kommen per `KernEinstellungen` (ADR-0001 Key Interfaces) vom Host oder vom Testgerüst; ein Fachsystem erhält dieselbe Instanz wie der Kern im Konstruktor und liest sie nur (2026-12-11, Re-Review R2).
- Kein Fachsystem **darf** Tags tragen, kopieren oder zurückgeben.
- Ein Ereignis, das `c_max_us` überschreiten kann, **muss** vom besitzenden System geteilt werden.
- Ereignisart-IDs und Phasen **dürfen nicht** im Code stehen; nur Namen.
- Jede öffentliche Methode **muss** einen Doc-Kommentar haben; keine Methode länger als 40 Zeilen, Zyklomatik höchstens 10 (`coding-standards.md`).

## Alternatives Considered

### Alternative 1: Godot-Signale oder Ereignisbus zwischen den Systemen
- **Description**: Systeme melden `takt_geaendert` und ähnliche Meldungen als Godot-Signale oder über einen Autoload-Bus; andere Systeme verbinden sich.
- **Pros**: Lose Kopplung, vertraut aus der Godot-Praxis, keine API-Klassen nötig.
- **Cons**: Verbindungsreihenfolge und Zeitpunkt der Zustellung sind ein Determinismusrisiko (Baseline Teil A, Widerspruch 2); ein Autoload ist ein statischer Singleton und verletzt „alle Abhängigkeiten injiziert“; Wiedereintritt ist nicht definiert.
- **Estimated Effort**: etwas geringer.
- **Rejection Reason**: gefährdet die Bitgleichheit, die das Spiel trägt; die GDDs legen direkte Aufrufe fest.

### Alternative 2: Meldungen als Kern-Ereignisse
- **Description**: `takt_geaendert` und ähnliche Meldungen werden als Ereignisse in den Terminkalender gestellt.
- **Pros**: Alles läuft über einen Mechanismus, Zeitraffer und Nachweis sähen jede Meldung.
- **Cons**: Jede Meldung kostet ein Ereignis aus dem Budget (7 000 je Sekunde, 38 µs im Mittel) und verschiebt die Wirkung in eine spätere Phase; die GDDs verlangen Wirkung im selben Kommando („im selben Kommando `takt_geaendert`“).
- **Estimated Effort**: höher.
- **Rejection Reason**: ändert die Semantik der Approved-GDDs und das Ereignisbudget.

### Alternative 3: Alle Fachaufrufe über eine Vermittlerklasse im Kern
- **Description**: Systeme rufen sich nur über den Kern auf, der als Vermittler die Aufrufe weiterreicht.
- **Pros**: Eine zentrale Stelle für Matrix und Protokoll.
- **Cons**: Zusätzliche Indirektion in jedem Ereignis bei einem Budget von 30,6 µs je Ereignis; der Kern müsste jede Fachschnittstelle kennen, was seine Unabhängigkeit von Fachlogik aufhebt.
- **Estimated Effort**: höher.
- **Rejection Reason**: Die Matrix lässt sich mit API-Klassen, Konstruktor-Injektion und einem Scan-Test ebenso erzwingen, ohne Laufzeitkosten.

### Alternative 4: Fehlerzähler F meldet in E
- **Description**: Die Ereignisse melden F über `Kern.fehler_melden` und erhöhen so E; die CI prüft nur E.
- **Pros**: Ein Gate, keine Systemzähler in der CI.
- **Cons**: Ändert Ereignisse Regel 7 und Kern Regel 7 (F ist laut GDD eigenständig) und trägt Ablehnungsfälle in die Prüfsumme des Kerns; jede künftige Erweiterung durch einen eigenen Zähler bräuchte dieselbe Änderung.
- **Estimated Effort**: gleich, plus GDD-Änderung.
- **Rejection Reason**: Beide Zähler zu prüfen erreicht dasselbe Sicherheitsniveau ohne GDD-Änderung.

### Alternative 5: Laden scheitert bei verletzter Invariante
- **Description**: Eine verletzte systemübergreifende Invariante nach dem Laden behandelt der Kern wie eine gescheiterte Migration: kein Laden, beide Plätze bleiben bytegleich.
- **Pros**: Strengste Auslegung von „kein teilweise geladener Zustand“ (Kern Z.403); keine Folgefehler.
- **Cons**: Sperrt den Spieler aus einer Welt, die lesbar ist; der Export bliebe als einziger Weg.
- **Estimated Effort**: gleich.
- **Rejection Reason**: verworfen durch Entscheidung des Nutzers vom 2026-12-12. Ein nur widersprüchlicher Spielstand soll den Spieler nicht aus seiner Welt sperren; es gilt E+1 mit Protokoll (Abschnitt 9).

## Consequences

### Positive
- Ein einheitlicher Vertrag; jedes Fachsystem lässt sich einzeln gegen eine Attrappe des Kerns testen.
- Die Ereignisart-Liste ist zentral, und die Phasen stimmen mit allen Approved-GDDs überein; die offene Phase von `ki_zug` ist entschieden.
- Die Sender-Liste und die Lesewege sind vollständig und prüfbar; die Lücken der Kern-Tabelle (Z.103 bis Z.112) sind benannt.
- Die Fachaufruf-Matrix macht Kopplung sichtbar und per Scan-Test erzwingbar.
- Die Invarianten-Prüfung fängt Fehler an Systemgrenzen, die kein Einzel-GDD prüft.

### Negative
- Pro System entstehen API-Klasse, Lesesicht-Klassen und Invarianten, also Mehraufwand gegenüber losem Aufruf.
- Die Systemordnung ist eine feste Liste; ein neues System ändert den Kern-Code.
- `abschluss_nach_aufruf()` und die Invariantenprüfung kosten Laufzeit; im Testbau läuft die Prüfung nach jedem Ereignis und verlangsamt Tests.
- Die IDs 1 bis 42 sind ein Vorschlag und müssen vor dem ersten Golden-Run fest sein.

### Neutral
- Die Meldungen bleiben direkte Aufrufe, wie die GDDs sie beschreiben.
- Prognose, Nachweis und Brennpunkte erhalten keinen Zustandsabschnitt über diesen Vertrag, soweit sie keinen halten (Brennpunkte: kein Abschnitt, Prognose und Nachweis: Verwaltungsdaten, ADR-0002 und ADR-0006).

## Risks

- **Die Systemordnung deckt eine Ableitungsabhängigkeit nicht ab** (zum Beispiel Engpass beim Laden neuer `start_kais` mit Rückruf in Schiffe, Engpass Z.280). Mitigation: Die Ableitung liest nur Lesesichten früherer Systeme; der Rückruf aus Engpass in Schiffe liegt in der Matrix, und Schiffe steht in der Ordnung vor Engpass. Ein Test lädt einen Stand mit erhöhtem `start_kais`.
- **Ereignisart-IDs ändern sich nach dem ersten Golden-Run.** Mitigation: Die Liste wird mit Accepted fest; Änderungen brauchen eine Regeldaten-Version.
- **Messbau misst bei Safari unter der Timer-Auflösung.** Mitigation: Aggregation über viele Scheiben, Werte unter 10 ms gelten als „nicht gemessen“.
- **Die Invariante nach dem Laden ist E+1 statt Laden-scheitert.** Mitigation: vom Nutzer am 2026-12-12 so entschieden; Golden-Run und CI scheitern bei E > 0, der Host protokolliert den ersten Fall.
- **Das Ereignisbudget je System bleibt ungemessen.** Mitigation: Das Messwerkzeug ist festgelegt (ADR-0008); die Story, die `flotte_max` festlegt, misst es über ihre Abnahmekriterien. Bis dahin bleibt `flotte_max` 150 ein Platzhalter.
- **Systeme ohne Zustand (Brennpunkte) fallen aus dem Vertrag.** Mitigation: Der Vertrag verlangt `Fachsystem` nur für Systeme mit Abschnitt, Ereignissen oder Kommandoarten.

## GDD Requirements Addressed

| GDD System | Requirement | How This ADR Addresses It |
|------------|-------------|--------------------------|
| simulationskern.md | Regel 5, Regel 26, Z.103 bis Z.112, Z.440 bis Z.456 (Systeme melden Ereignisarten, Phasen, Zustandsschlüssel) | Basisklasse `Fachsystem`, zentrale Ereignisart-Liste, Systemordnung |
| simulationskern.md | Regel 14 (Prüfung wirkungsfrei, `kommando_pruefen` einzeln aufrufbar) | Prüfreihenfolge, Wirkungsfreiheits-Test |
| simulationskern.md | Regel 16 (`quelle`, Besitzer, Bereiche) | Abschnitt 6, Quelle des KI-Kontos, Besitzer 2 bis 4 |
| simulationskern.md | Z.289, `c_max_us` (Einzelereignis teilen) | Abschnitt 11, allgemeine Regel |
| simulationskern.md | Z.426 (Fehlerzähler E in CI) | Abschnitt 13, CI prüft E und System-Zähler |
| TR-liniennetz-003 | Synchrone Aufruf-API für Schiffe (ohne Tag-Liste, insoweit überholt) | Abschnitt 8, Matrix |
| TR-liniennetz-004, TR-liniennetz-005 | Kommandoprüfung wirkungsfrei, KI-Kommandos wirken in Phase 255 | Abschnitt 4 und 5, Phase von `ki_zug` |
| TR-liniennetz-006 | Meldungen sind direkte Aufrufe, keine Ereignisart | Abschnitt 8 |
| TR-liniennetz-008 | Lesesicht je Linie, `bedarf_vorschau` ohne Zustandsänderung | Abschnitt 3 |
| TR-fracht-002, TR-fracht-003 | Ereignisse `fracht_entsteht` Phase 10, `nachfrage_wandel` Phase 5; Zufall über `zufall_wert` | Abschnitt 5, Liste |
| TR-fracht-006 | Wegplan als abgeleiteter Cache, genau einmal neu gerechnet | Abschnitt 2, `nach_laden_ableiten`, `abschluss_nach_aufruf` |
| TR-fracht-007, TR-fracht-008 | Synchrone API Fracht (ohne Tag-Liste, insoweit überholt) | Abschnitt 8, Matrix |
| TR-schiffe-003 | Ereignisarten `liegezeit_ende` 20, `abfahrt` 30, `ankunft` 40 | Abschnitt 5, Liste |
| TR-schiffe-004, TR-schiffe-009, TR-schiffe-010 | Kommandos mit Ablehnungsgründen in Reihenfolge; `flotte_max` aus Ereignisbudget; Lesesichten | Abschnitt 4, 12 und 3 |
| TR-engpass-002, TR-engpass-005 | Synchrone API, Rückruf `kai_zugewiesen`, Fehlaufrufe E+1 | Abschnitt 8, Wiedereintritt |
| TR-engpass-006, TR-engpass-009 | Zustandsschlüssel `engpass`, Paare geordnet; `start_kais` beim Laden | Abschnitt 2, Systemordnung |
| TR-wirtschaft-003, TR-wirtschaft-005, TR-wirtschaft-008 | `stichtag` Phase 50; `kauf_pruefen`/`kauf_buchen` (ohne Tags); Kaufmarken gegen Flotte | Abschnitt 5, 8 und 9 |
| TR-investitionen-002, TR-investitionen-003, TR-investitionen-004 | Prüfkette Nutzdaten, Zielsystem, `kauf_pruefen`; Wirkung wiederholt Prüfung; KI am Sekundenende | Abschnitt 4 und 8 |
| TR-investitionen-005, TR-investitionen-010 | Vormerkung der `quelle`; Startzustand in Bereich 1 in fester Reihenfolge | Abschnitt 6, Konto mit reservierter Laufnummer |
| TR-ki-002, TR-ki-003 | `ki_zug` Phase 60, Quelle = Konto; läuft in Nachholen, Live, Forks, Kontrollverläufen; ID offen | Abschnitt 5 und 6, ID 30 |
| TR-ki-004, TR-ki-006, TR-ki-008, TR-ki-009 | Höchstens ein Kommando je Zug; ohne Journal; erlaubte Lesesichten; Budget und Befund | Abschnitt 7 und 11, Befund-Schwelle `c_max_us` |
| TR-ereignisse-001 bis TR-ereignisse-003, TR-ereignisse-006, TR-ereignisse-011 | Weltplan als Quelle; Ereignisarten Phase 3 und 4; Ziehungen unter `ereignis_planen`; `nachfrage_faktor`; Test-Seams | Abschnitt 5, 8 und 13 |
| TR-brennpunkte-002, TR-brennpunkte-004 | Nur Annehmbares anbieten über `kommando_pruefen`; „bearbeitet“ aus dem Log des Besuchs | Abschnitt 4 und 7, Log-Lesesicht |
| TR-oberflaeche-001, TR-oberflaeche-002 | Oberfläche liest nur Lesesichten, prüft mit `kommando_pruefen` | Abschnitt 7, Sender und Lesewege (Widerspruch W1 der Baseline Teil C) |
| TR-messung-001 | Test-Messung sendet nie, 0 Aufrufe der Kommando-Schnittstelle | Abschnitt 7, Nicht-Sender |
| TR-nachweis-001 | Eintrag je angenommenem Spielerkommando mit Betrag | `kommando_anwenden` liefert `Wirkung`, Meldung `kommando_angenommen` (Baseline Teil B, W12) |
| TR-weltdaten-002, TR-weltdaten-004 | Weltdaten unveränderlich, geordnete Durchläufe | Lesesichten unveränderlich, feste Reihenfolge |
| TR-nachweis-015 | Nachweis liest beim Fertigstellen die Prognose-Ablage der Eingriffs-ID | Abschnitt 7, Leseweg-Tabelle, Zeile Nachweis (Review W-B) |
| TR-investitionen-008 | `kauf_vorpruefen` als eigene Vorprüfung außerhalb der Kommandoprüfung | Abschnitt 7, wirkungsfreie Abfrage der Investitionen-Lesesicht für Oberfläche und KI (Review W-C) |
| TR-einstieg-006, TR-zeitraffer-007, TR-messung-003, TR-messung-004 | Abschnitte `einstieg`, `logbuch`, `messung` außerhalb der Prüfsumme des Simulationszustands, in der Datenprüfsumme | Abschnitt 7, Schreibweg in die eigenen Abschnitte; Schnittstelle in ADR-0002 §15 (`EigenabschnittQuelle`) |
| TR-identitaet-002, TR-identitaet-003 | `identitaet_lesen()` liefert `hausfarbe_hex` aus den Darstellungsdaten, Rückfall Minze | Abschnitt 7, `HausfarbenLeser` nur in `identitaet` (ADR-0004 §4) |
| TR-ki-011 | KI-Kommandos `linie_kaufen` und `region_erschliessen` im Ereignisstrom | Abschnitt 4, Kommandoart-Nummern; Wert im Strom 65 536 + Nummer (ADR-0007 §3) |
| TR-identitaet-007 | Neue Welt mit Abschnitt `identitaet` zuerst | Abschnitt 1, Hook `startzustand_anlegen` in Systemordnung (ADR-0001 Entscheidung 7, ADR-0002 §16) |

## Performance Implications
- **CPU**: Der Vertrag selbst kostet je Ereignis einen virtuellen Aufruf `ereignis_behandeln` und je Aufrufbaum einen Aufruf `abschluss_nach_aufruf()` je System (neun Systeme). Der Betrag ist ungemessen und liegt im Budget der 30,6 µs je Ereignis für alle Fachsysteme; die Messung steht aus (Abschnitt 12). Die Invarianten-Prüfung läuft im Spielerbetrieb nur nach dem Laden; ihr Umfang folgt der Zahl der Paare (Besitzer, Hafen), im MVP 12 Häfen mal höchstens 2 Besitzer.
- **Memory**: Lesesichten kopieren Werte; sie werden je Snapshot-ID gehalten und beim nächsten Snapshot verworfen. Ein Fork kopiert alle Abschnitte (Spike 2: 442 KB, 0,56 ms mit `duplicate(true)`); `kopieren()` muss diese Größenordnung halten.
- **Load Time**: Die Ableitung nach dem Laden läuft einmal in Systemordnung. Ihre Dauer ist Teil der Ladezeit (`project.yaml`: 3 000 ms erster Start, 1 000 ms aus dem Cache) und ungemessen.
- **Network**: keine.

## Migration Plan

Es gibt keinen Produktionscode, der migriert werden müsste. Die Umsetzung folgt der Systemordnung: Zuerst `Fachsystem`, `AbschnittSchreiber`/`AbschnittLeser`, `Lesesicht`, `KernEinstellungen` und die Ereignisart-Datei im Kern; danach je Core-System eine Story. Die Scan-Tests (Matrix, Tags, Ereignisart-IDs) kommen mit der ersten Story.

**Rollback plan**: Wird der Vertrag verworfen, bleiben die GDD-Schnittstellen bestehen; die Fachsysteme fallen auf lose gekoppelte Klassen mit denselben Aufrufnamen zurück. Die Ereignisart-IDs sind dann nur noch als Datei zu pflegen. Da der Vertrag vor dem ersten Core-Epic steht, kostet das Zurückgehen nur den Kern-Teil.

## Validation Criteria

- Kern AC-02 (Scan: 0 Wanduhr, 0 Fließkomma, 0 UI-Bezug) bleibt grün mit den Fachsystemen im Kern-Lauf.
- Der Scan-Test der Aufruf-Matrix findet 0 Aufrufpaare außerhalb von Abschnitt 8 in `SZ` und im Quelltext.
- Der Prüfreihenfolge-Test belegt für jedes System je Ablehnungsgrund einen Einzel- und einen Doppel-Verstoß-Fall.
- Der Wirkungsfreiheits-Test findet nach jedem `kommando_pruefen` unveränderte Prüfsumme und Zähler.
- Die Invarianten-Prüfung findet in `SZ` nach jedem Ereignis 0 Verstöße; gezielte Verstöße (Seam) werden erkannt.
- Der Golden-Run meldet E = 0 und alle System-Zähler = 0 (ADR-0008).
- Das 99. Perzentil des KI-Zugs liegt im Messbau unter `c_max_us`; ein einzelnes Ereignis über `c_max_us` fällt durch.
- Die Ereignisart-Datei besteht die Ladeprüfung (IDs und Namen eindeutig, Phase 0 bis 254, 65535 frei).

## GDD-Folge-Änderungen und Widersprüche

Dieses ADR ändert keine GDD. Die Folge-Änderungen brauchen die Freigabe des Nutzers je GDD.

**Widersprüche zu Approved-GDDs und zur Master-Architektur (nur gemeldet):**

1. `architecture.md`, Abschnitt Kommando-Sender: „Test-Messung und Testgerüst: senden über den Port nur in Testbauten“ widerspricht `test-messung.md` AC-1 und AC-2 (0 Aufrufe der Kommando-Schnittstelle, per Scan geprüft). Dieses ADR folgt dem Approved-GDD: Nur das Testgerüst sendet. `architecture.md` ist anzupassen.
2. `simulationskern.md` Z.106 und Z.447 („Brennpunkte gibt an den Kern: Maßnahmen als Kommandos“) lässt sich als „sendet“ lesen; `brennpunkte-und-massnahmen.md` Z.53 beschreibt fertige Kandidaten, die die Oberfläche bestätigt. Dieses ADR: Brennpunkte erzeugt Kandidaten, die Oberfläche sendet.
3. `simulationskern.md` Z.458 („Statusmeldungen des Kerns laufen über den Spielstand“) gegen `entscheidungs-oberflaeche.md` L145 (Oberfläche erhält den Zustand Live vom Kern). Dieses ADR: Kern-Status über `LesesichtPort.kern_status()`.
4. `liniennetz-und-takt.md` Z.55 („KI-Kommandos wirken in Phase 255“) und `wirtschaft-und-abrechnung.md` Z.296 („KI-Zug Phase 60“) sind kein Widerspruch: Wirkung gegen Ereignisphase (Abschnitt 5).
5. `ki-reederei.md` Z.284, AC-45, Z.560 nennen den Befund über 3 800 µs; die Nutzerentscheidung vom 2026-11-23 setzt `c_max_us`.
6. `simulationskern.md` Z.426 nennt nur den Zähler E; die CI-Regel gilt hier für E und alle System-Zähler.
7. Die Messungen „Ereignisbudget je System“ und „Dauer des Platz-Kodierens“ stehen nicht in der Messliste; sie werden in der jeweiligen Story über ihre Abnahmekriterien gemessen (Nutzerentscheidung vom 2026-11-24: nicht in der Messliste).

**Offene Fragen aus dem Architektur-Review vom 2026-12-06 (nur gemeldet, nicht entschieden):**

1. **Schnittstelle für `einstieg`, `logbuch` und `messung`.** Die GDDs sagen, dass der Eigentümer seinen Abschnitt an den Spielstand gibt und dieser ihn mit dem nächsten Platz sichert. Über welche Methode oder welchen Port der Abschnitt dorthin kommt und wie er in das Dictionary `abschnitte` von `SpeicherPort.platz_schreiben` gelangt, legen weder die GDDs noch ADR-0002 fest. Die Frage gehört nach ADR-0002 (TR-einstieg-006, TR-zeitraffer-007, TR-messung-003, TR-messung-004). **Beantwortet:** Schnittstelle: ADR-0002 §15, `EigenabschnittQuelle` (2026-12-11); Abschnitt 7 ist nachgezogen.
2. **Wartezeit des Einstiegs aus den Werten des Nachweises (TR-einstieg-009).** Einstieg liest `schliessen_halten_ms` und `schliessen_max_ms` „aus der Regeldatei von Nachweis“ (Einstieg Regel 9, Z.82). Beide Werte sind Klasse B (Nachweis, Tuning Knobs: „Alle Werte sind Klasse B“), liegen also in den Stellschrauben. ADR-0004 gibt die Stellschrauben nur an Kern, Host und Spielstand weiter, nicht an die Darstellung, und Abschnitt 7 erlaubt dem Einstieg nur Lesesichten und den Kern-Status. Ein Leseweg folgt aus GDD und ADR-0004 nicht. **Entschieden durch ADR-0013 (Accepted 2026-12-19):** Die Werte bleiben Klasse B in den Stellschrauben; der Lader baut daraus `NachweisSchliesszeiten`, und der Host übergibt es beim Aufbau an Einstieg und Karte. Die Wartezeit rechnet der Einstieg daraus (ADR-0013 Entscheidung 5).
3. **Hex-Wert der Hausfarbe in `identitaet_lesen()` (TR-identitaet-002, TR-identitaet-003).** Die Lesesicht des Kern-Systems `identitaet` soll `hausfarbe_hex` aus den Darstellungsdaten liefern (Reederei-Identität Regel 10, Regel 5). ADR-0004 Abschnitt 4 übergibt den Leser `Darstellung` nicht an den Kern. Woher die Lesesicht den Hex-Wert bekommt, war offen. **Beantwortet (2026-12-11):** ADR-0004 §4, „Ausnahme Hausfarben“: `identitaet` erhält beim Aufbau den `HausfarbenLeser` und sonst keine Darstellungsdaten (Abschnitt 7, unter der Lesewege-Tabelle).
4. **Lesewege der KI und der Matrix-Scan.** Die KI liest Lesesichten anderer Fachsysteme (Abschnitt 7, jetzt auch `kauf_vorpruefen`), diese Paare stehen aber nicht in der Matrix von Abschnitt 8. Der Scan-Test in Abschnitt 8 lässt nur `*Api`- und `Lesesicht`-Klassen aus der Matrix zu. Ob die Lesewege aus Abschnitt 7 für den Scan als erlaubt gelten oder in die Matrix gehören, war offen. **Beantwortet (2026-12-07):** Abschnitt 8, „Erzwingung“, lässt sie im Scan zu, solange sie nur `Lesesicht`-Klassen nennen; sie gehören nicht in die Matrix (Architektur-Review 2026-12-07, V1).

**GDD-Folge-Änderungen:**

| GDD | Stelle | Änderung |
|---|---|---|
| `simulationskern.md` | Regel 15, `tags_je_objekt_max`, AC-22, AC-58 | Tag-Listen streichen; `tags_gekappt` entfällt |
| `simulationskern.md` | Z.103 bis Z.112, Z.446 bis Z.458 | Zeilen für Entscheidungs-Oberfläche, Ereignisse, KI (`ki_zug`, Zustand `ki`), Prognose, Nachweis, Investitionen; Log-Lesesicht; Kern-Status über `LesesichtPort` |
| `simulationskern.md` | Z.426 | CI prüft E und alle System-Zähler |
| `ki-reederei.md` | Z.284, AC-45, Z.560, OQ 1 | Befund-Schwelle `c_max_us`; Ereignisart-ID 30; `quelle` des Kontos nach Regel dieses ADR |
| Liniennetz, Fracht, Schiffe, Wirtschaft, Ereignisse, KI-Reederei, Investitionen | Tag-Felder und -Weitergabe, Signaturen mit Tags | Tag-Listen streichen |
| `liniennetz-und-takt.md` | Z.55 | Klarstellung „wirken in Phase 255“ als Wirkung des Kommandos |
| `engpass-und-grundsaetze.md` | Z.28, Z.318 | Kern-Status „In Review“ und „zu bestätigen“ nachziehen (Kaikapazität ohne `quelle`) |
| `test-messung.md` | L61 | Log-Zugriff über die Log-Lesesicht |
| `architecture.md` (kein GDD) | Abschnitt Kommando-Sender, Open Questions | Test-Messung streichen; Messlisten-Verweis berichtigen |

## Related

- ADR-0001 (`docs/architecture/adr-0001-simulationskern.md`): Ports, Terminkalender, Kommando-Pfad, Fork. Wird parallel geschrieben; dieses ADR verweist nur darauf.
- ADR-0002: Spielstand und Speicher-Port (Kodierung der Abschnitte, Reihenfolge der Plätze).
- ADR-0004: Regeldaten (Datei der Ereignisarten, Klasse A und B).
- ADR-0006: Prognose- und Nachweis-Pipeline (nutzt `kopieren()`).
- ADR-0007: Darstellung (liest die Lesesichten aus Abschnitt 3 und 7).
- ADR-0008: Test- und Messinfrastruktur (Seams, Golden-Run, Fehlerzähler-Prüfung).
- `docs/architecture/architecture.md` (Module Ownership, Kommando-Sender, API Boundaries).
- `docs/architecture/tr-baseline-vorlaeufig.md` (Teil A Widersprüche 2, 3, 4 und 19; Teil B W4, W10, W11; Teil C W1 und W3).
- `design/gdd/simulationskern.md` (Regeln 5, 9, 11 bis 17, 25, 26; Z.103 bis Z.112; Z.440 bis Z.460).
- `production/estimates/pruefpunkt-a-messliste.md` (nur Verweis auf die offene Messung).
