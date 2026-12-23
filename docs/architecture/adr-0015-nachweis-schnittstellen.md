# ADR-0015: Schnittstellen des Nachweises: alter Wert, Rechenbeginn, Anzeigequittung und persistierte Zwischenstände

## Status

Accepted (2026-12-20)

> **Freigabe:** Der Nutzer hat am 2026-12-20 entschieden: „Ja, 4a und 3c“. Damit gelten für Lücke 4 die Option 4a (Zwischenstände, Aufträge und Versuchszähler werden persistiert) und für Lücke 3 die Option 3c (Quittung der Karte über den Host); die Lücken 1 und 2 gelten wie empfohlen (1a, 2a, 3a). Der Entwurf vom selben Tag ist in dieser Datei aufgegangen.
>
> **Wer den Status ändern darf:** der Nutzer, oder `technical-director` auf ausdrückliche Bestätigung des Nutzers. Kein anderer Agent und kein Skill allein.

## Date

2026-12-20

## Last Verified

2026-12-23 — Nachtrag „Versuchsmarke je Auftrag“ (Lücke 4, Regeln 3 und 4, Schnittstelle, Key Interfaces; Anlass: Die Marke kannte nur den zuletzt begonnenen Auftrag. Stürzten zwei Aufträge immer ab, begann die Zählung des ersten von vorn, und `kontroll_versuche_max` griff nie). Die Marke in `klein` ist jetzt eine Liste; ein alter Eintrag mit 24 Byte bleibt lesbar. Der Code folgt in einem eigenen Commit. Status bleibt Accepted; Nachtrag vom Nutzer freigegeben am 2026-12-23 („ja, alle 5“).

2026-12-23 — Nachtrag „Import und vorhandene Zwischenstände“ (Lücke 4, Regel 7; Anlass: nachweis/story-023; der Text beschreibt jetzt das vorhandene Verhalten, der Code ist unverändert). Status bleibt Accepted; vom Nutzer freigegeben am 2026-12-23.

2026-12-22 — Nachtrag „Löschen erst nach zwei bestätigten Plätzen“ (Lücke 4, Regel 6; Anlass: Nach einem Absturz oder Neuladen fehlte der Ausgangsstand eines schon fertigen Vergleichs, Commit 8a726ac7). Status bleibt Accepted; Nachtrag vom Nutzer freigegeben am 2026-12-22.

2026-12-22 — Nachtrag „Bausteine der Ergebniskarte“ (Abschnitt „Nachtrag 2026-12-22“; Anlass: Felder 3 bis 5 der Ergebniskarte, GDD Nachweis Edge Cases „kürzer als ein Umlauf“ und „noch kein Schiff zugeteilt“, Sonderbausteine, AC-42, AC-46, AC-63): Die Lesesicht trägt Bausteine statt fertiger Sätze; neue Festwerte `umlauf_s`, Merker `ohne_schiff` und `ergebnis_v` im Eintrag; Fensterdaten Version 2 mit Migration aus Version 1. Status bleibt Accepted; Nachtrag vom Nutzer freigegeben am 2026-12-22 („1-7: Ja“).

2026-12-20 — gegen ADR-0001 (Entscheidung 3, Nachtrag 2026-12-16, Key Interfaces), ADR-0002 (Kopf „Enables“, §9 Schritte 7 und 11, Nachtrag „Kontrollverwaltung beim Laden“ nach TD 2026-12-14), ADR-0005 (§3, §4, §7), ADR-0006 (§3), ADR-0007 (§1, §2, Key Interfaces „Darstellung → Host“); GDD Nachweis (Regeln 6 und 13, States and Transitions, Formel `basis`, Edge Case „Tab während eines Kontrollverlaufs geschlossen“, AC-38, AC-53, AC-56, AC-73); GDD Simulationskern (Regeln 17 und 26, Edge Cases Z.402 und Z.428, AC-17, AC-37, AC-72); TR-nachweis-001, -006, -008; Code-Stand von `src/kern/ports/nachweis_port.gd`, `src/kern/wirkung.gd`, `src/kern/kontroll_auftrag.gd`, `src/kern/zwischenstand_ablauf.gd`, `src/kern/kontroll_verwaltung.gd`, `src/kern/nachweis_vorlauf.gd`, `src/kern/kontrollverlauf.gd`, `src/kern/ereignis_lauf.gd`, `src/kern/kern.gd` und `src/anzeige/einstieg/teil2_bedingung.gd`.

## Decision Makers

Ausarbeitung: technical-director (2026-12-20) auf Anfrage aus den Blockaden der Nachweis-Stories 007, 018, 019 und 023. Entscheidung: Nutzer (2026-12-20, „Ja, 4a und 3c“).

## Summary

Vier Schnittstellen zwischen Kern, Darstellung, Spielstand und Nachweis fehlen, und vier Stories des Epics Nachweis sind deshalb blockiert. Entschieden wird: (1) das besitzende Fachsystem meldet den alten Wert in `Wirkung`, und `kommando_angenommen` erhält das `LesesichtRegister` für `erl_ti`; (2) ein neuer Port-Aufruf `kontrolle_gestartet` meldet den Beginn eines Versuchs; (3) der Kern meldet `besuch_begonnen`, und die Darstellung quittiert den Beginn der Schließ-Folge über den Host; (4) Zwischenstände, Kontrollaufträge und Versuchszähler werden persistiert, wie es ADR-0006 §3 und TR-nachweis-008 schon verlangen.

## Engine Compatibility

| Field | Value |
|-------|-------|
| **Engine** | Godot 4.7.2 |
| **Domain** | Core |
| **Layer** | Core |
| **Knowledge Risk** | HIGH (Godot 4.5 bis 4.7 nach dem Stichtag des Modells) |
| **References Consulted** | `docs/engine-reference/godot/VERSION.md` |
| **Post-Cutoff APIs Used** | Keine. Alle Änderungen sind reines GDScript über `RefCounted`; `@abstract` ist schon in ADR-0005 festgelegt. |
| **Verification Required** | Lücke 4: Größe und Schreibdauer eines Zwischenstand-Datensatzes in IndexedDB im Web-Build (Prüfpunkt A, Messliste); Rundreise Zwischenstand → Bytes → `KernFork` mit gleicher `zustand_pruefsumme`. |

## ADR Dependencies

| Field | Value |
|-------|-------|
| **Depends On** | ADR-0001, ADR-0002, ADR-0005, ADR-0006, ADR-0007 (alle Accepted). Für 4a zusätzlich: die echte Formel `log_beginn = min(log_ende, min(z.log_start), min(a.log_start))` aus Spielstand Regel 14 (heute laut ADR-0002 Nachtrag 2026-12-14 noch VORLÄUFIG) und simulationskern/055 AC-B7 (Zufallszustand in der Prüfsummen-Sicht) |
| **Enables** | Nachweis-Stories 007, 016, 017 (über 007), 018, 019, 020, 022, 023; Einstieg/009 (Aufrufer von `Teil2Bedingung.nachweis_gesehen`) |
| **Blocks** | Nachweis 007, 018 AC-1, 019 und 023 warten auf die Umsetzungs-Stories des Kerns, des Spielstands und des Hosts (Migration Plan) |
| **Ordering Note** | Die Entscheidung berührt neben Core auch Feature (Nachweis) und Presentation (Karte, Einstieg). Lücke 2 hängt für AC-53 an Lücke 4: Ein persistierter Zustand „Wird gerechnet“ nützt nichts, solange der Kern die Aufträge nach dem Laden mit `zwischenstand_fehlt` beendet. Die Port-Änderungen der Lücken 1 bis 3 gehören in eine Story, damit die sechs Test-Doubles von `NachweisPort` nur einmal angepasst werden. |

## Form: neue ADR statt Nachtrag zu ADR-0006

Bevorzugt war ein Nachtrag zu ADR-0006. Das passt nicht sauber, weil ADR-0006 §3 die Port-Signaturen nur verweist: `NachweisPort` und `KontrollAuftrag` stehen in ADR-0001 Key Interfaces. Die vier Lücken berühren zusätzlich ADR-0005 §4 (Vertrag von `Wirkung`), ADR-0007 §2 (Schreibweg der Darstellung) und ADR-0002 (Spielstand-Format, `SpeicherPort`, Nachtrag „Kontrollverwaltung beim Laden“). Ein Nachtrag zu ADR-0006 müsste vier andere Accepted-ADRs mitändern. Die Entscheidung steht deshalb in einer eigenen ADR; die betroffenen ADRs tragen seit 2026-12-20 je einen kurzen Nachtrag mit Verweis (Abschnitt „Übernahme in bestehende ADRs“).

## Context

### Problem Statement

Die Stories 007, 018, 019 und 023 des Epics Nachweis sind mit derselben Begründung blockiert: Die Schnittstelle aus ADR-0001 Key Interfaces liefert dem Nachweis nicht, was GDD Nachweis, TR-nachweis-001, -006 und -008 und ADR-0006 §3 verlangen.

1. **Alter Wert und `erl_ti`.** `kommando_angenommen(kommando, log_index, zeit, wirkung)` kommt nach der Wirkung und ohne Register. `Wirkung` trägt nur `betrag`, `Kommando.nutzdaten` nur den neuen Wert. GDD Regel 6 und ADR-0006 §3 („Auftrag“) verlangen alten und neuen Wert je Auftrag und `erl_ti` je Eingriff. `KontrollAuftrag.alter_wert` existiert schon, aber niemand kann es füllen.
2. **Keine Quelle für „Wird gerechnet“.** Kein Port-Aufruf meldet den Beginn eines Kontrollverlaufs; `KontrollAuftrag.status` kennt nur `offen`, `fertig` und `nicht_ermittelt`. TR-nachweis-006 und GDD AC-38 verlangen den Übergang Wartet → Wird gerechnet.
3. **Kein Weg für Gesehen und Im Logbuch.** Den Auslöser der Schließ-Folge kennt nur die Karte, das Besuchsende nur der Kern. Die Darstellung schreibt nie (ADR-0007 §2), und `NachweisPort` meldet kein Besuchsende. `Teil2Bedingung.nachweis_gesehen()` (einstieg/009) wartet schon auf diesen Wechsel.
4. **Neuladen beendet offene Aufträge.** Nach jedem Laden eines anderen Standes baut der Kern eine leere `KontrollVerwaltung` und beendet jeden Auftrag aus den Fensterdaten mit `kontrolle_nicht_ermittelt(…, &"zwischenstand_fehlt")` (`Kern._auftraege_nach_laden_melden`, simulationskern/054 AC-B15, 067 „Grenzfall“). TR-nachweis-008, ADR-0006 §3 („Neuladen oder Absturz: Neustart ab dem Zwischenstand, Versuch + 1“) und GDD AC-53 verlangen persistierte Zwischenstände und Versuchszähler.

### Befund zu Lücke 4: Widerspruch zwischen Accepted-Texten

Lücke 4 ist zum Teil keine neue Frage, sondern ein Widerspruch zwischen Texten, die beide Accepted sind:

- **Für Persistenz:** ADR-0006 §3 („Vor dem ersten Eingriff eines Besuchs serialisiert der Kern den Zustand als Zwischenstand. Er legt ihn … in die Verwaltungsdaten“, mit Speicherabschätzung 2 × 442 KB), ADR-0006 §3 „Unterbrechungen“, ADR-0002 Kopf („Enables ADR-0006 (Persistenz von Zwischenständen und Kontrollaufträgen in `verwaltung`)“), GDD Simulationskern Regel 26 und AC-17 (Zwischenstände und Versuchszähler als Teil des Spielstands), Kern Edge Case Z.402 („ein Versuchszähler im Spielstand begrenzt das“), TR-nachweis-008.
- **Gegen Persistenz:** ADR-0002, Nachtrag „Kontrollverwaltung beim Laden“ (Entscheidung TD 2026-12-14, simulationskern/055 AC-B6), und ADR-0001, Nachtrag 2026-12-16, letzter Satz zu verdrängten Zwischenständen; beide haben das Verhalten des Codes festgeschrieben, ohne ADR-0006 §3 und TR-nachweis-008 anzupassen.

**Folge im Spiel (aus der Codelage abgeleitet, nicht im Browser gemessen):** Der Kern schreibt beim Verstecken einen Platz (ADR-0001 Key Interfaces, `sichtbarkeit_setzen`) und an jedem Sicherungspunkt. Nach einem Eingriff liegt deshalb fast immer ein Platz vor, der jünger ist als der Zwischenstand. Wird der Tab danach geschlossen oder vom Browser beendet, was auf Mobilgeräten zwischen zwei Besuchen die Regel ist, kann die Wiedergabe den Zwischenstand nicht neu anlegen (Kern Regel 17 greift nur, wenn der Platz älter ist). Alle Aufträge des Fensters enden dann mit „Zwischenstand fehlt“. Der Nachweis funktioniert im heutigen Stand also nur, wenn der Tab zwischen Eingriff und nächstem Öffnen nicht neu geladen wird.

### Constraints

- `src/kern` nutzt kein `Node`, `Time`, `OS`, `Engine` und kein `JavaScriptBridge`; Host-Objekte kommen als Konstruktor-Abhängigkeiten.
- `src/systeme` (also auch der Nachweis) nutzt kein `float`.
- Kein Port-Aufruf ändert Simulationszustand, Prüfsumme P oder einen Zähler unter P (ADR-0001 Entscheidung 3). Zwischenstände, Aufträge, Versuchszähler und Nachweis-Zustände sind Verwaltungsdaten (Kern Regel 26).
- Lesesichten aus dem `LesesichtRegister` gelten nur für den laufenden Aufruf und werden nie zwischengespeichert (ADR-0005 §3).
- Die Darstellung liest nur über Snapshots und sendet nur über die Entscheidungs-Oberfläche Kommandos (ADR-0007 §1, §2).
- Speicher: höchstens `zwischenstand_max` = 2 Zwischenstände (ADR-0001 Entscheidung 4 zählt sie schon im Budget).

### Requirements

- TR-nachweis-001: Eintrag mit „alt/neu“ und `erl_ti`; der Annahme-Pfad muss diese Daten liefern.
- TR-nachweis-006: Zustandsautomat Offen → Wartet → Wird gerechnet → Bereit → Gesehen → Im Logbuch → Verworfen; „Wird gerechnet“ übersteht Neuladen.
- TR-nachweis-008: Neustart ab Zwischenstand höchstens `kontroll_versuche_max` Mal; Zwischenstände und Versuchszähler persistiert.
- GDD Nachweis AC-38, AC-53, AC-56, AC-73.

## Decision

### Lücke 1: Alter Wert und `erl_ti`

**Optionen**

| Option | Beschreibung | Vorteile | Nachteile |
|---|---|---|---|
| **1a (gewählt)** | Das besitzende Fachsystem trägt den alten Wert in `Wirkung.alter_wert` ein, bevor es den Wert ändert. `kommando_angenommen` erhält zusätzlich das `LesesichtRegister` des Hauptverlaufs; der Nachweis liest `erl_ti` daraus nach der Wirkung. | Der alte Wert kommt von dem System, das ihn ändert: eine Quelle, kein neuer Leseweg, keine Kenntnis fremder Felder im Nachweis. `Wirkung` liegt nicht in P und wird nicht gespeichert. Gilt in Live und Wiedergabe, weil beide über den Haken in `EreignisLauf._kommando_ausfuehren` laufen. Doubles mit `Wirkung.new()` brechen nicht (Vorgabe 0). Das Register an `kommando_angenommen` gleicht diesen Aufruf den übrigen an („`sichten` ist bei allen Aufrufen außer `kontrolle_am_halt` das Register des Hauptverlaufs“). | Ergänzt den Vertrag `kommando_anwenden` aus ADR-0005 §4 und betrifft vier Systeme (Liniennetz, Schiffe, Engpass, Investitionen). `erl_ti` nach der Wirkung ist nur richtig, solange kein Eingriff in seiner eigenen Wirkung Erlös bucht; das braucht eine Invariante mit Test. Die Signaturänderung bricht alle sechs Implementierungen von `NachweisPort`. |
| 1b | Die Prüfung des Kommandos legt den alten Wert in `Kommando.nutzdaten` ab (wie `NUTZ_EINGRIFF`, `NUTZ_NEUE_QUELLEN`). | Kein neuer Port-Aufruf; Vorbilder existieren. | Ändert Journal- und Log-Bytes und damit das Spielstand-Format. Der Wert müsste vor dem Journal-Schreiben feststehen, die Wirkung läuft aber erst danach; zwischen Prüfung und Wirkung können Ereignisse derselben Sekunde den Wert ändern. `erl_ti` bleibt ungelöst. |
| 1c | Ein zweiter Haken in `EreignisLauf._kommando_ausfuehren` ruft vor `kommando_anwenden` einen neuen Port-Aufruf `eingriff_vor_wirkung(kommando, log_index, zeit, sichten)`; der Nachweis liest alten Wert und `erl_ti` aus dem Register. | Beide Werte aus einem Stand genau vor der Wirkung; `erl_ti` ohne Invariante. | Der Nachweis muss je Kommandoart wissen, wo der alte Wert steht, und bräuchte einen Leseweg zur Engpass-Lesesicht (fehlt in ADR-0005 §7, Zeile Nachweis). Zwei Port-Aufrufe je Eingriff, deren Werte der Nachweis bis zum zweiten zwischenhalten muss. |

**Entscheidung: 1a.** Das System, das den Wert ändert, kennt ihn unmittelbar vor der Änderung am sichersten, und der Nachweis braucht keinen Leseweg in fremde Felder. `erl_ti` nach der Wirkung lässt GDD AC-73 ausdrücklich zu („gelesen … vor oder unabhängig von der Wirkung“); die Invariante „kein Eingriff bucht in seiner Wirkung Erlös“ wird mit einem Test gesichert. Nach dem heutigen Code bucht `Wirtschaft.kommando_anwenden` nur Kredit und Tilgung, `Wirtschaft.kauf_buchen` bucht Käufe als Zeile `KAUF` und nicht als Erlös, und `linie_aufloesen` erstattet nichts (Investitionen und Netzstile Regel 9). Schlägt der Test für eine Eingriffsart fehl, gilt für `erl_ti` Option 1c als Rückfall; der alte Wert bleibt bei 1a.

**Schnittstelle**

```gdscript
# src/kern/wirkung.gd (Ergänzung, ADR-0005 §4)
## Wert des Ziels unmittelbar vor der Wirkung, vom besitzenden System gesetzt (Nachweis Regel 6):
## takt_setzen: Takt in s; schiffszahl_setzen: Schiffszahl; grundsatz_setzen: Grundsatz-Code;
## Käufe und linie_aufloesen: Bedeutung laut Nachweis UI Requirements (Satz), sonst 0.
var alter_wert: int = 0

# src/kern/ports/nachweis_port.gd (Änderung, ADR-0001 Key Interfaces)
## Meldet ein angenommenes Spielerkommando nach seiner Wirkung (Live und Wiedergabe). [param sichten] ist das
## Register des Hauptverlaufs; Lesesichten daraus gelten nur in diesem Aufruf (ADR-0005 §3).
@abstract func kommando_angenommen(kommando: Kommando, log_index: int, zeit: int, wirkung: Wirkung,
		sichten: LesesichtRegister) -> Array[KontrollAuftrag]
```

Aufrufer ist weiter nur `ZwischenstandAblauf._angenommen_melden`; es hält das Register des Hauptverlaufs schon (`_sichten`).

**Betroffene Dateien:** `src/kern/wirkung.gd`, `src/kern/ports/nachweis_port.gd`, `src/kern/zwischenstand_ablauf.gd`; die `kommando_anwenden`-Wege in `src/systeme/liniennetz/` (`TaktSetzenWirkung`, `LinieAufloesenWirkung`), `src/systeme/schiffe/schiffe_system.gd`, `src/systeme/engpass/`, `src/systeme/investitionen/`.

**Betroffene Stories:** Nachweis 007 (entblockt; AC-1 und AC-3 prüfbar), 016 und 017 (über 007). Neu: eine Kern-Story „Port-Erweiterung Nachweis“ (zusammen mit den Lücken 2 und 3) und eine Story je besitzendem System für `alter_wert` oder eine gemeinsame Story.

**Folgen für bestehende Tests:** Die Signaturänderung bricht alle Implementierungen von `NachweisPort`: `tests/support/testsysteme/test_nachweis.gd`, `tests/integration/host/host_anmeldungen_test.gd`, `tests/integration/simulationskern/simulationskern_welt_gruenden_test.gd`, `tests/unit/host/host_gruendung_test.gd`, `tests/unit/simulationskern/simulationskern_spielzeit_test.gd` und `tests/unit/simulationskern/simulationskern_ports_hinaus_test.gd`. Der letzte prüft auch die Zahl der Argumente und muss die neue Signatur erwarten. Kern-ACs bleiben inhaltlich gleich. Neu: ein Test je Eingriffsart, dass `alter_wert` dem Wert vor der Wirkung entspricht, und die Invariante zu `erl_ti` (Wirtschaft-Lesesicht `wert_kumuliert(erloes)` vor und nach der Wirkung gleich, Testbau).

### Lücke 2: Quelle für „Wird gerechnet“

**Optionen**

| Option | Beschreibung | Vorteile | Nachteile |
|---|---|---|---|
| **2a (gewählt)** | Neuer Port-Aufruf `kontrolle_gestartet(t_z, ohne_eingriff, versuch)`, gerufen in `KontrollVerwaltung.versuch_starten` nach dem Zählen des Versuchs und vor der Rechnung; mit 4a erst nach der Bestätigung der Versuchsmarke (Regel 3 dort), damit nie ein Start gemeldet wird, der nicht stattfand. | Genau eine Aufrufstelle, weil Nachweis-Vorlauf und Kontrollrechner neben Live beide `NachweisVorlauf` und damit `versuch_starten` nutzen. Die Regel „nur Hauptverlauf und Planer rufen den Port“ bleibt gewahrt. Der Nachweis kann „gestartet“ in seinen Fensterdaten persistieren; mit Lücke 4 übersteht der Zustand das Neuladen. Zurückstellen wegen Drosselung ruft nichts und ändert nichts. | Ein elfter Port-Aufruf; die sechs Test-Doubles brauchen eine Methode mehr. |
| 2b | „Wird gerechnet“ als abgeleiteter Zustand „fällig und nicht freigegeben“. | Keine Schnittstellenänderung. | Der Halt wird im selben Moment gesetzt, in dem der Hauptwert gesichert wird. „Wartet“ fiele damit weg, und GDD AC-38 („ohne Zustand auszulassen“) wäre verletzt. Ein Fenster, das hinter einem älteren wartet oder gedrosselt ist, zeigte fälschlich „Nachweis wird gerechnet“. |
| 2c | Der Nachweis liest `versuche > 0` am `KontrollAuftrag`, den er selbst angelegt und an den Kern zurückgegeben hat. | Keine neue Methode. | Beruht auf geteilter Objektreferenz über die Port-Grenze (Aliasing). Nach dem Laden entstehen neue Objekte, und der Zusammenführungsweg aus ADR-0001 („fachliche Felder neu, versuche, status und halt bleiben“) macht die Identität nicht verbindlich. „Versuche und Status führt nur der Kern“ würde stillschweigend zu einem Leseweg. |

**Entscheidung: 2a.** Der Nachweis erfährt den Beginn genau dort, wo der Kern ihn festlegt, und der Zustand hängt an einem Ereignis statt an einer Ableitung, die „Wartet“ verschluckt. Der erste Aufruf je Fenster schaltet alle Einträge des Fensters von Wartet auf Wird gerechnet; weitere Aufrufe (spätere Aufträge, neue Versuche) ändern nichts.

**Klarstellung zur Drosselung (kein Nutzerentscheid).** ADR-0001 Entscheidung 3 schreibt „Zurückstellen zählt keinen Versuch. Der Nachweis zeigt dann ‚wird gerechnet‘“, Story 018 AC-3 schreibt „Zurückstellen … lässt den Zustand unverändert“. Die GDD-Tabelle löst das auf: „Wartet“ heißt „Kontrollverlauf noch nicht gestartet“, und die Drosselung ist in der Zeile „Wird gerechnet“ beschrieben. Vorschlag für die Übernahme: Ein Fenster in „Wartet“ bleibt bei Drosselung in „Wartet“; ein Fenster in „Wird gerechnet“ bleibt dort. Der Satz in ADR-0001 wird so gelesen, dass ein schon rechnendes Fenster bei Drosselung weiter „wird gerechnet“ zeigt.

**Schnittstelle**

```gdscript
# src/kern/ports/nachweis_port.gd (neu, ADR-0001 Key Interfaces)
## Meldet den Beginn eines Versuchs für den Auftrag (t_z, ohne_eingriff), nachdem der Kern ihn gezählt (mit 4a: bestätigt geschrieben) hat und bevor
## der Kontrollverlauf rechnet. [param versuch] ist der Zählerstand ab 1. Zurückstellen wegen Drosselung meldet nichts.
## Idempotent je Fenster; der Kern ruft es nach dem Laden für jeden offenen Auftrag mit versuche > 0 erneut (Lücke 4, Regel 8).
## Ändert keinen Simulationszustand.
@abstract func kontrolle_gestartet(t_z: int, ohne_eingriff: int, versuch: int) -> void
```

`KontrollPlaner.verlaeufe_rechnen` baut Kontrollverläufe ohne `versuch_starten`; es wird nur in `tests/integration/simulationskern/simulationskern_kontingente_test.gd` genutzt und meldet weiterhin nichts. Ein Kommentar dort muss das festhalten.

**Betroffene Dateien:** `src/kern/ports/nachweis_port.gd`, `src/kern/kontroll_verwaltung.gd` (`versuch_starten`), `src/kern/kontroll_auftrag.gd` (Kommentar zu `status`, unverändert drei Werte), später `src/systeme/nachweis/nachweis_zustand.gd`.

**Betroffene Stories:** Nachweis 018 (AC-1 entblockt), 022 (Feld „gestartet“ je Fenster in den Fensterdaten), 023 (über Lücke 4).

**Folgen für bestehende Tests:** Dieselben sechs Implementierungen wie bei Lücke 1 brauchen die neue Methode; `simulationskern_ports_hinaus_test.gd` prüft sie zusätzlich. Kern-ACs zu Versuchen (Kern AC-37, `simulationskern_zwischenstaende_versuche_test.gd`) bleiben gleich; neu ist ein Test, dass `versuch_starten` genau einmal je gezähltem Versuch meldet und bei `null`-Rückgabe (Halt fehlt, Zwischenstand fehlt, Versuche erschöpft) nicht meldet.

### Lücke 3: Gesehen und Im Logbuch

Die zwei Übergänge haben verschiedene Quellen und werden getrennt gelöst.

**Gesehen → Im Logbuch (Besuchsende)**

| Option | Beschreibung | Vorteile | Nachteile |
|---|---|---|---|
| **3a (gewählt)** | Neuer Port-Aufruf `besuch_begonnen(spielzeit_s)`; der Kern ruft ihn, wenn `Besuch.oeffnen_feststellen` ein Öffnen feststellt. | Der Kern ist der einzige, der das Besuchsende sicher kennt (es zeigt sich erst beim nächsten Öffnen nach mindestens `besuch_pause_s`). Ein Neuladen innerhalb desselben Besuchs ruft nichts, der Zustand Gesehen bleibt erhalten. | Ein weiterer Port-Aufruf. |
| 3b | Der Nachweis vergleicht eine Besuchsnummer aus der Lesesicht des Kerns. | Kein neuer Aufruf. | `Besuch.nummer()` zählt nur seit dem Anlegen der Instanz, und der Kern baut bei jedem Laden einen neuen `Besuch`. Nach einem Neuladen im selben Besuch spränge der Eintrag fälschlich auf Im Logbuch. `KernStatus.oeffnen_seit` ist eine Wanduhrsekunde und übersteht das Laden nicht als Besuchskennung. |

**Bereit → Gesehen (Auslöser der Schließ-Folge)**

| Option | Beschreibung | Vorteile | Nachteile |
|---|---|---|---|
| **3c (gewählt)** | Die Karte meldet den Beginn der Folge (Schritt 0) dem Host mit `nachweis_folge_begonnen(t_z)`; der Host gibt die Meldung an den Nachweis weiter. Der Nachweis setzt alle Einträge des Fensters von Bereit auf Gesehen und meldet den Wechsel genau einmal über ein Signal, das der Host an `Teil2Bedingung.nachweis_gesehen()` bindet. | Folgt dem bestehenden Muster „Darstellung → Host“ aus ADR-0007 Key Interfaces (`gruendung_bestaetigen`). Der Zustandsautomat bleibt an einer Stelle im Nachweis (TR-nachweis-006), und die Lesesicht liefert Karte, Logbuch und Test-Messung denselben Zustand. Die Meldung berührt weder Kernzustand noch P; sie wirkt nur auf Verwaltungsdaten des Nachweises. Fälle ohne Animation (reduzierte Bewegung, Bahn außerhalb, keine Bahn) melden im selben Bild. | Schwächt den Grundsatz „Die Darstellung schreibt nie“ zu einer eng begrenzten Quittung ab; ADR-0007 §2 braucht dafür einen Nachtrag. |
| 3d | „Gesehen“ gehört der Darstellung: Zeitraffer/Logbuch führt eine Marke je Fenster im eigenen Abschnitt `logbuch` (ADR-0002 §15) und rechnet den angezeigten Zustand aus Nachweis-Lesesicht und Marke. | Die Darstellung schreibt nur in ihren eigenen Abschnitt. | Zwei Quellen für einen Zustand: Der Nachweis kennt Gesehen nicht, die Test-Messung und die Lesesicht des Nachweises sähen einen anderen Zustand als die Karte. Widerspricht TR-nachweis-006 (Automat je Eintrag im Nachweis). Im Logbuch hinge zusätzlich an beiden Seiten. |
| 3e | Der Kern setzt Gesehen beim ersten Öffnen nach Bereit. | Kein Schreibweg aus der Darstellung. | Verfehlt GDD AC-56 Teil 3: Wird ein Fenster im Besuch fertig, hängt Gesehen an „Karte frei“ und am Schließen eines Panels; das weiß nur die Darstellung. |

**Entscheidung: 3a und 3c (3c vom Nutzer bestätigt am 2026-12-20).** Das Besuchsende meldet der Kern, weil nur er es kennt; den Auslöser der Folge meldet die Karte über den Host, weil nur sie ihn kennt. Der Zustand bleibt im Nachweis und wird mit dessen Fensterdaten gesichert. Die Quittung ist idempotent: Eine zweite Meldung für dasselbe Fenster, eine Meldung für ein Fenster, das nicht auf Bereit steht, oder eine unbekannte `t_z` ändert nichts und meldet nichts.

**Reihenfolge beim Öffnen.** In beiden Wegen des Kerns (`Kern._oeffnen_pruefen` und `Kern._laden_oeffnen_feststellen`) kommt `besuch_begonnen` unmittelbar nachdem `Besuch.oeffnen_feststellen` true liefert und vor `Fenster.oeffnen`. Im Ladeweg ist das nach der Wiedergabe in Schritt 11 (ADR-0001 Nachtrag 2026-12-16, Schritt 3 der Folge). Einträge auf Bereit bleiben dabei auf Bereit; sie werden Gesehen, wenn die Folge des neuen Besuchs beginnt.

**Schnittstelle**

```gdscript
# src/kern/ports/nachweis_port.gd (neu, ADR-0001 Key Interfaces)
## Meldet ein festgestelltes Öffnen (neuer Besuch, Simulationskern Regel 17), in Live und nach dem Laden.
## [param spielzeit_s] ist die Spielzeit beim Feststellen. Einträge auf Gesehen werden Im Logbuch. Ändert keinen
## Simulationszustand. Ein Neuladen ohne Öffnen ruft diesen Aufruf nicht.
@abstract func besuch_begonnen(spielzeit_s: int) -> void

# Darstellung → Host (Ergänzung ADR-0007 Key Interfaces, neben gruendung_bestaetigen)
## Die Karte hat Schritt 0 der Schließ-Folge für das Fenster t_z begonnen, auch wenn die Folge ohne Animation endet.
## Der Host gibt die Meldung im selben Bild an den Nachweis weiter. Keine Wirkung auf Kernzustand oder Prüfsumme.
func nachweis_folge_begonnen(t_z: int) -> void

# src/systeme/nachweis/nachweis.gd (Feature, vom Host gehalten; nicht über den NachweisPort)
## Setzt alle Einträge des Fensters t_z von Bereit auf Gesehen. Gibt true zurück, wenn sich etwas geändert hat.
func folge_begonnen(t_z: int) -> bool
## Genau einmal je Wechsel eines Fensters nach Gesehen; der Host bindet es an Teil2Bedingung.nachweis_gesehen().
signal gesehen(t_z: int)
```

**Betroffene Dateien:** `src/kern/ports/nachweis_port.gd`, `src/kern/kern.gd` (beide Öffnen-Wege), `src/host/host.gd` (Weiterleitung und Signalbindung), später `src/systeme/nachweis/nachweis.gd` und `nachweis_zustand.gd`; Aufrufer auf der Karte im Presentation-Epic Karte und Netzdarstellung.

**Betroffene Stories:** Nachweis 019 (entblockt; die Karten-Seite bleibt im Presentation-Epic), 020 (Lesesicht meldet Kerbe nur auf Gesehen), 022 (Zustand je Fenster in den Fensterdaten); Einstieg/009 (der Aufrufer von `nachweis_gesehen` steht damit fest); neu eine Host-Story für Weiterleitung und Bindung.

**Folgen für bestehende Tests:** Die sechs Implementierungen von `NachweisPort` brauchen `besuch_begonnen`. Kern-Tests zu Besuch und Fenster (`simulationskern_kern_besuch_fenster_test.gd`) bekommen einen Fall „ein Öffnen meldet genau einmal `besuch_begonnen`, ein Neuladen im selben Besuch meldet nichts“. `tests/unit/einstieg/einstieg_teil2_bedingung_test.gd` bleibt gleich; der Host-Test prüft die Bindung.

### Lücke 4: Neuladen während „Wird gerechnet“

**Optionen**

| Option | Beschreibung | Vorteile | Nachteile |
|---|---|---|---|
| **4a (gewählt)** | Der Kern schreibt jeden Zwischenstand einmal als eigenen Datensatz im Platzformat (LWSS, ADR-0002 §7) unter eigenem Schlüssel in den Store `plaetze`, kodiert in Scheiben. Die Kontrollaufträge mit Versuchszähler, Status und Halt sowie die Zuordnung der Zwischenstände schreibt der Kern in den Abschnitt `fenster` des Platzes (Version 3, Eintrag `kontrolle`). Den Beginn jedes Versuchs schreibt er bestätigt in `klein`, bevor gerechnet wird. | Erfüllt ADR-0006 §3, TR-nachweis-008, GDD AC-53 und Kern AC-17 wörtlich. Nutzt den vorhandenen Lade- und Prüfsummenweg; Determinismus ist prüfbar (`zustand_pruefsumme` des geladenen Forks gegen den gespeicherten Abdruck). Ein Zwischenstand ist nach dem Anlegen unveränderlich und wird nur einmal geschrieben, nicht mit jedem Platz neu kodiert. Löst nebenbei AC-B21 (`log_beginn` nach dem Laden), weil die neue Verwaltung die `log_starts` kennt. | Größter Aufwand: neue Methoden am `SpeicherPort` (Fake und IndexedDB), Bau eines `KernFork` aus einem geladenen Stand, Abschnitt `fenster` Version 3 mit Migration. Bis zu 2 × 442 KB, mit vollen Fachsystemen geschätzt bis 2 × 1,8 MB, zusätzlich in IndexedDB. |
| 4b | „Anker-Platz“: Der Spielstand überschreibt den letzten Platz, der älter ist als der älteste offene Zwischenstand, nicht, und behält das Journal ab dort. Beim Laden baut der Kern eine zweite Maschine aus dem Anker-Platz und legt die Zwischenstände durch Wiedergabe neu an, wie Kern Regel 17 es heute schon für ältere Plätze tut. | Kein neues Datenformat; nutzt den Weg aus Kern AC-72. | Ändert die Platzwahl A/B aus ADR-0002 §6 grundlegend: Solange ein Fenster offen ist, schreibt der Spielstand nur noch in einen Platz. Das Journal wächst bis zum Fensterende (Spannung zu ADR-0002 §11). Laden kostet eine zweite Maschine und das Nachrechnen vom Anker bis zum jüngsten Zwischenstand, im schlimmsten Fall mehr als `fenster_max_s`. Ein Export trägt den Anker nicht. |
| 4c | TR-nachweis-008, GDD Nachweis AC-53 und den Edge Case „Tab geschlossen“ an den Code anpassen: Nach einem Neuladen enden offene Aufträge, deren Zwischenstand nicht aus dem Journal neu entsteht, mit „Zwischenstand fehlt“. | Kein Aufwand im Kern; der heutige Code bleibt. | Nach dem Befund oben liefert der Nachweis dann nach fast jedem App-Neustart zwischen zwei Besuchen „nicht ermittelt“. Das trifft den Kern des Spielversprechens („echte Differenzen statt Schätzung“). „Versuche erschöpft“ würde praktisch unerreichbar. Ändert eine Approved-GDD und ADR-0006 §3; braucht die Freigabe des Nutzers. |

**Entscheidung: 4a (vom Nutzer bestätigt am 2026-12-20).** Die Accepted-Texte ADR-0006 §3 und TR-nachweis-008 verlangen genau das, und nur 4a hält den Nachweis über einen App-Neustart hinweg am Leben, ohne die Platzwahl des Spielstands umzubauen. Die Nachträge vom 2026-12-14 und 2026-12-16 haben den Code-Stand beschrieben, nicht das Ziel; sie werden für diesen Fall überschrieben, der Fall des verdrängten Zwischenstands bleibt.

**Regeln zu 4a**

1. **Zwischenstand-Datensatz.** Beim Anlegen eines Zwischenstands (Schritt 3 der Reihenfolge beim ersten Eingriff) kodiert der Kern den eingefrorenen Fork im Platzformat: Abschnitte der Fachsysteme, Abschnitt `kern` mit Spielzeit, Zufallszustand, Besitz, Warteschlange und Log-Größe, ohne Eigenabschnitte (`einstieg`, `logbuch`, `messung`) und ohne Abschnitt `fenster`. Er schreibt ihn in Scheiben über den Kodier-Anteil (ADR-0002 §10) mit `zwischenstand_schreiben`. Das Eingriffs-Kommando wartet nicht auf die Bestätigung.
2. **Verwaltung im Platz.** Der Abschnitt `fenster` erhält ab Version 3 den Eintrag `kontrolle` (Kern-eigen, nicht in P): je Zwischenstand `[t_z, eingriff_log_index, abdruck]` mit `abdruck` = `KernFork.zustand_pruefsumme()`, je Auftrag `[t_z, eingriff_id, versuche, status, halt_t_s, halt_vor_log_index]` (−1 ohne Halt) und die Fensterenden der Verwaltung. Ein Platz der Version 2 lädt wie heute (Migration: `kontrolle` leer).
3. **Versuch bestätigt zählen.** `versuch_starten` zählt den Versuch, schreibt die Versuchsmarken mit `kontroll_versuche_schreiben(marken)` nach `klein` und startet die Rechnung erst nach der Bestätigung `ok`. Scheitert das Schreiben, startet in diesem Bild kein Versuch, und der Zähler wird zurückgesetzt; das zählt nicht, wie das Zurückstellen bei Drosselung. Nur so begrenzt `kontroll_versuche_max` einen Verlauf, der den Tab bei jedem Versuch abstürzen lässt (Kern Edge Case Z.402); ein nur im Speicher gezählter Versuch käme nie auf die Platte. Ohne angebundenen `SpeicherPort` (Tests) startet der Versuch sofort wie heute. (Nachtrag 2026-12-23) Die Marke in `klein` ist eine Liste mit einem Satz `[t_z, eingriff_id, versuche]` je Auftrag, der einen Versuch begonnen hat und nicht fertig ist, in Rechenfolge. Jeder Versuch schreibt die ganze Liste in einer Transaktion; es steht höchstens ein solcher Schreibvorgang aus. Ein Auftrag mit „Versuche erschöpft“ bleibt in der Liste, bis der Datensatz seines Fensters gelöscht ist (Regel 6). Ein fertiger Auftrag steht nicht darin. Die Liste hat höchstens so viele Sätze, wie `zwischenstand_max` Fenster Verläufe haben können.
4. **Laden.** Der Spielstand liest die Zwischenstand-Datensätze in derselben Lesetransaktion wie die Plätze (ADR-0002 §9) und prüft ihre Datenprüfsumme; der `LadeStand` trägt sie als Bytes. Der Kern baut die Verwaltung aus `fenster.kontrolle`. (Nachtrag 2026-12-23) Für jeden Auftrag gilt `versuche` = Maximum aus Platz und seinem Satz in der Marke. Kennt der Platz den Auftrag nicht, gilt der Satz, sobald die Wiedergabe den Auftrag ablegt; danach nicht übernommene Sätze verfallen. Eine Marke mit 24 Byte (vor dem Nachtrag) ist eine Liste mit einem Satz; eine Marke mit ungültiger Länge oder doppeltem Auftrag gilt als leer. Einen Zwischenstand dekodiert der Kern erst, wenn der erste Auftrag seines Fensters fällig ist, und vergleicht `zustand_pruefsumme` mit `abdruck`. Den Zufallszustand nimmt der Fork nur aus dem Datensatz, nie aus dem laufenden Kern (heute baut `Kern._verlauf_bauen` Forks mit dem Zufall des laufenden Kerns, ADR-0002 Nachtrag 2026-12-14); solange simulationskern/055 AC-B7 nicht umgesetzt ist, deckt `abdruck` den Zufall nicht ab, und `ZufallZustand.als_liste()` wird zusätzlich gespeichert und verglichen. Ist `log_beginn` des geladenen Platzes größer als `eingriff_log_index` des Zwischenstands, fehlen Spielerkommandos des Fensters im Log (Platzhalter, die der Kontrollverlauf überspringt); auch dann gilt `zwischenstand_fehlt`, denn sonst entstünde stillschweigend ein falsches Ergebnis. Fehlt der Datensatz, ist er beschädigt oder weicht der Abdruck ab, enden die offenen Aufträge des Fensters mit `zwischenstand_fehlt`, und eine Abweichung zählt am `FehlerPort`.
5. **Vorrang der Wiedergabe.** Legt die Wiedergabe in Schritt 11 einen Zwischenstand neu an (Platz älter als der Besuch, Kern AC-72), gilt dieser; ein gleichnamiger Datensatz wird ignoriert und mit dem neuen überschrieben.
6. **Löschen.** Der Kern löscht einen Datensatz, sobald sein Zwischenstand verdrängt ist oder alle Aufträge seines Fensters fertig oder endgültig „nicht ermittelt“ sind, bei der Gründung einer neuen Welt und beim Laden mit anderer `regeldaten_version` (dort weiter `regeldaten_geaendert`). (Nachtrag 2026-12-22) Sind alle Aufträge fertig oder endgültig „nicht ermittelt“, löscht der Kern erst, wenn zwei danach begonnene Plätze bestätigt sind, also beide Plätze das Ergebnis tragen. Ein gescheiterter Platz oder einer von vor dem Ergebnis zählt nicht. Bis dahin rechnet der Kern den Vergleich nach einem Absturz aus demselben Ausgangsstand neu. Die übrigen Anlässe löschen weiter sofort.
7. **Unverändert.** Ein verdrängter Zwischenstand wird nie neu angelegt; seine Aufträge enden mit `zwischenstand_fehlt` (simulationskern/067 „Grenzfall“). Export und Import (LWEX, ADR-0002 §13) tragen keine Zwischenstände. (Nachtrag 2026-12-23) Nach einem Import gilt Regel 4: Liegt auf dem Gerät noch ein Datensatz, der zum Abdruck des importierten Platzes passt, rechnet der Kern den Auftrag aus ihm; sonst endet er mit `zwischenstand_fehlt`. Der Behalten-Weg (`Kern._verwaltung_behalten`, gleicher Stand) bleibt als Abkürzung bestehen.
8. **„Wird gerechnet“ nach dem Laden.** Der Nachweis führt den Fensterzustand in seinen Fensterdaten; mit Regel 4 bleibt der Auftrag offen, und der Zustand bleibt „Wird gerechnet“ (GDD AC-53 erster Teil). Weil die Fensterdaten des Nachweises erst mit dem nächsten Platz auf die Platte kommen, die Versuchsmarke aber sofort in `klein` steht, ruft der Kern nach `verwaltung_laden` für jeden offenen Auftrag mit `versuche` > 0 erneut `kontrolle_gestartet(t_z, eingriff_id, versuche)`; der Aufruf ist idempotent. So steht ein Eintrag auch dann auf „Wird gerechnet“, wenn der Tab vor dem nächsten Platz geschlossen wurde. Beim nächsten Versuch kommt `kontrolle_gestartet` mit `versuch` + 1 (Lücke 2).
9. **Wartende Kommandos (Nachtrag 2026-12-20, Entscheidung des Nutzers: „A“).** Der Zwischenstand-Datensatz trägt im Abschnitt `kern` zusätzlich die Kommandos, die zum Zeitpunkt des Zwischenstands in der Warteschlange stehen und noch nicht gewirkt haben (heute `EreignisLauf._kommandos`), vollständig mit Art, Besitzer, Eingriffs-ID, Nutzdaten und Log-Index, in der Reihenfolge der Warteschlange. `KernFork.aus_stand` stellt sie wieder her, sodass der Fork aus dem Datensatz dieselben Kommandos am selben Sekundenende wirken lässt wie der eingefrorene Fork vor dem Speichern. Die Kommandos zählen in `abdruck` (`KernFork.zustand_pruefsumme()` deckt sie ab, oder sie werden zusätzlich gespeichert und verglichen, solange die Prüfsummen-Sicht sie nicht enthält). Ebenso wird `besuch_log_beginn` des Forks gespeichert, statt ihn beim Laden aus `min(vorlage, log_ende)` zu schätzen. Verworfen wurde B (der Fork verwirft wartende Kommandos): Dann wiche der Kontrollverlauf nach einem Neuladen vom Verlauf ohne Neuladen ab, ohne dass `abdruck` es bemerkt, und TR-nachweis-006 („Wird gerechnet“ übersteht Neuladen) wäre nur mit falschem Ergebnis erfüllt.

**Schnittstelle**

```gdscript
# src/kern/ports/speicher_port.gd (Ergänzung, ADR-0002 Key Interfaces)
## Schreibt einen Zwischenstand einmal unter dem Schlüssel `zwischenstand/<t_z>` im Store plaetze, mit Wächterprüfung
## in derselben Transaktion (§4). [param abschnitte] und [param kopf] wie bei platz_schreiben, ohne Eigenabschnitte.
## Ergebnis über das Signal geschrieben. In Scheiben wie platz_schreiben_in_scheiben.
func zwischenstand_schreiben_in_scheiben(t_z: int, abschnitte: Dictionary, kopf: PlatzKopf, c_max_us: int) -> int
## Löscht den Datensatz `zwischenstand/<t_z>`; ohne Datensatz ohne Wirkung.
func zwischenstand_loeschen(t_z: int) -> int          # Standardrumpf, siehe Testfolgen
## Schreibt die Versuchsmarken aller Aufträge in klein, die ganze Liste in einer Transaktion (Nachtrag 2026-12-23).
## [param marken]: je Auftrag [t_z, eingriff_id, versuche].
func kontroll_versuche_schreiben(marken: Array[PackedInt64Array]) -> int   # Standardrumpf

# src/kern/lade_stand.gd (Ergänzung)
## Zwischenstand-Datensätze des geladenen Standes: t_z -> PackedByteArray (Datenprüfsumme geprüft).
var zwischenstaende: Dictionary = {}
## Versuchsmarken aus klein, je Auftrag [t_z, eingriff_id, versuche]; leer ohne Marke (Nachtrag 2026-12-23).
var kontroll_versuche: Array[PackedInt64Array] = []

# src/kern/kern_fork.gd (Ergänzung, ADR-0001 Entscheidung 4)
## Baut einen eingefrorenen Fork aus einem dekodierten Zwischenstand; null, wenn ein Abschnitt nicht lesbar ist.
static func aus_stand(stand: LadeStand, vorlage: Verlauf) -> KernFork

# src/kern/kontroll_verwaltung.gd (Ergänzung)
## [param speicher] darf null sein (Tests): dann startet ein Versuch ohne bestätigte Marke.
func _init(zwischenstand_max_: int, kontroll_versuche_max_: int, nachweis: NachweisPort,
		speicher: SpeicherPort = null) -> void
## Eintrag `kontrolle` des Abschnitts `fenster` (Version 3) als Wertbaum; ändert nichts.
func verwaltung_lesen() -> Dictionary
## Baut Aufträge, Halte und Zuordnungen aus dem Wertbaum; Zwischenstände bleiben bis zur Fälligkeit als Bytes.
func verwaltung_laden(wert: Dictionary, zwischenstaende: Dictionary, versuch_marke: Array[int]) -> void
```

`NachweisPort.fensterdaten_lesen` verliert den Satz „Nach dem Laden endet jeder dieser Aufträge mit `kontrolle_nicht_ermittelt` (`zwischenstand_fehlt`), weil kein Zwischenstand den Neustart überlebt“. Der Schlüssel `auftraege` bleibt; der Kern meldet daraus nur noch Aufträge, die in `fenster.kontrolle` fehlen (älterer Platz).

**Betroffene Dateien:** `src/kern/kontroll_verwaltung.gd`, `src/kern/kern.gd` (`_fenster_abschnitt_anhaengen`, `_nachweis_nach_laden`, `_auftraege_nach_laden_melden`, `_log_beginn_bestimmen`, `_besuch_verdrahten`), `src/kern/zwischenstand_ablauf.gd` (`_zwischenstand_anlegen`), `src/kern/kern_fork.gd`, `src/kern/lade_stand.gd`, `src/kern/laden.gd`, `src/kern/ports/speicher_port.gd`, `src/kern/ports/nachweis_port.gd` (Kommentar), `src/spielstand/` (Fake-Adapter, IndexedDB-Adapter, Brücke, `lade_stand_bauen`, Migration des Abschnitts `fenster`).

**Betroffene Stories:** Nachweis 023 (entblockt), 022. Neu im Simulationskern: „Verwaltung im Platz und Zwischenstand-Datensätze“ (Regeln 1, 2, 4 bis 7) und „Versuch bestätigt zählen“ (Regel 3); im Spielstand: `SpeicherPort`-Erweiterung für Fake und IndexedDB.

**Folgen für bestehende Tests und Kern-ACs**

- simulationskern/054 AC-B15 und die Tests in `tests/integration/simulationskern/simulationskern_kern_zusammenfuehrung_d_test.gd` (Z.158 `test_ac_b15_laden_meldet_nur_auftraege_aus_den_fensterdaten_nicht_ermittelt`, Z.174, Z.185, Z.218): Sie gelten weiter für einen Platz ohne `fenster.kontrolle` (Version 2) und werden so umbenannt. Neu kommt der Fall „Platz mit `kontrolle` und Datensatz: Auftrag bleibt offen und rechnet ab dem Zwischenstand“.
- `test_ac_b6_anderer_stand_baut_verwaltung_neu_ohne_alte_zwischenstaende` (Z.241): Die alten Zwischenstände im Speicher fallen weiter weg; die Erwartung „leere Verwaltung“ wird zu „Verwaltung aus dem Platz“. Der Test ist anzupassen.
- AC-B21 (Z.194, Z.209): Die Formel `log_beginn` nutzt nach dem Laden die geladenen `log_starts`; die Tests sollten unverändert grün bleiben und schärfer werden können.
- `tests/integration/simulationskern/simulationskern_kern_teil_c_test.gd` Z.239 (`test_fensterdaten_laufen_durch_die_migration_und_melden_den_auftrag_nicht_ermittelt`) und Z.256/Z.265 (Migration des Abschnitts `fenster`): Migration 2 → 3 ergänzen; der Test für Version 2 bleibt.
- `tests/integration/simulationskern/simulationskern_zwischenstaende_versuche_test.gd`: Ohne `SpeicherPort` bleibt das Verhalten gleich. Neu: Versuch startet erst nach Bestätigung, gescheitertes Schreiben zählt nicht, Marke aus `klein` hebt den Zähler nach dem Laden.
- Kern AC-37 und AC-72 bleiben inhaltlich gleich. simulationskern/067 „Grenzfall“ bleibt.
- Die zwei neuen `@abstract`-Methoden am `SpeicherPort` brechen jede Implementierung: `src/spielstand/speicher_bruecke.gd`, `tests/support/fakes/fake_speicher.gd` und die lokalen Doubles in `tests/integration/spielstand/` (`spielstand_kern_laden_test.gd`, `_waechter_test.gd`, `_neue_welt_test.gd`, `_log_abschnitt_test.gd`, `_kodieren_scheiben_test.gd`, `_sicherungspunkte_test.gd`, `_journal_log_test.gd`, `_ersetzen_test.gd`), `tests/integration/simulationskern/simulationskern_kern_teil_c_test.gd`, `tests/unit/simulationskern/` (`_ports_hinein_test.gd`, `_kodieren_scheiben_test.gd`, `_laden_oeffnen_test.gd`) und `tests/web/` (`spielstand_web_kern_test.gd`, `spielstand_web_speicher_test.gd`). **Variante:** Die neuen Methoden an `SpeicherPort` und `NachweisPort` erhalten statt `@abstract` einen Standardrumpf ohne Wirkung (Rückgabe −1 bzw. nichts); dann bricht kein Double, aber ein vergessenes Überschreiben fällt erst im Integrationstest auf. Empfohlen bleibt `@abstract` für `NachweisPort` (sechs Doubles, ein Zug) und Standardrumpf für `SpeicherPort` (17 Implementierungen, davon nur Fake und Brücke fachlich betroffen).
- Neu: Rundreise-Test Zwischenstand → Bytes → `KernFork.aus_stand` mit gleicher `zustand_pruefsumme` und gleichem Ergebnis des Kontrollverlaufs wie ohne Neuladen (Determinismus).

### Architecture Diagram

```text
                    Darstellung (Karte)
                          | nachweis_folge_begonnen(t_z)        [Lücke 3]
                          v
  Einstieg  <-- gesehen --  Host  --> Nachweis.folge_begonnen(t_z)
                                         ^
     NachweisPort (vom Kern gerufen)     |
     kommando_angenommen(..., wirkung{alter_wert}, sichten)   [Lücke 1]
     kontrolle_gestartet(t_z, ohne, versuch)                  [Lücke 2]
     besuch_begonnen(spielzeit_s)                             [Lücke 3]
                                         |
                                       Kern
       ZwischenstandAblauf -- Zwischenstand -> KontrollVerwaltung
                                                 |  versuch_starten:
                                                 |  kontroll_versuche_schreiben -> ok -> rechnen
                                                 v
                                     SpeicherPort                         [Lücke 4]
          plaetze: Platz A/B (fenster v3: kern, nachweis, kontrolle)
                   zwischenstand/<t_z>  (einmal geschrieben, LWSS)
          klein:   kontroll_versuch, je Auftrag [t_z, eingriff_id, versuche]
```

### Key Interfaces

Zusammenfassung der neuen und geänderten Signaturen (Einzelheiten in den Abschnitten oben):

```gdscript
# NachweisPort (ADR-0001 Key Interfaces): eine geänderte, drei neue Methoden
@abstract func kommando_angenommen(kommando: Kommando, log_index: int, zeit: int, wirkung: Wirkung,
		sichten: LesesichtRegister) -> Array[KontrollAuftrag]
@abstract func kontrolle_gestartet(t_z: int, ohne_eingriff: int, versuch: int) -> void
@abstract func besuch_begonnen(spielzeit_s: int) -> void

# Wirkung (ADR-0005 §4)
var alter_wert: int = 0

# Darstellung → Host (ADR-0007 Key Interfaces)
func nachweis_folge_begonnen(t_z: int) -> void

# SpeicherPort (ADR-0002 Key Interfaces)
func zwischenstand_schreiben_in_scheiben(t_z: int, abschnitte: Dictionary, kopf: PlatzKopf, c_max_us: int) -> int
func zwischenstand_loeschen(t_z: int) -> int          # Standardrumpf, siehe Testfolgen
func kontroll_versuche_schreiben(marken: Array[PackedInt64Array]) -> int   # Standardrumpf
```

### Implementation Guidelines

- Der Kern muss `kontrolle_gestartet` genau einmal je gezähltem Versuch rufen, nach dem Zählen und vor der Rechnung; er darf es bei Zurückstellen wegen Drosselung nie rufen.
- Ein besitzendes Fachsystem muss `Wirkung.alter_wert` vor der Änderung seines Zustands setzen; es darf dafür nichts außerhalb des eigenen Zustands lesen.
- Der Nachweis darf eine Lesesicht aus dem Register von `kommando_angenommen` nie über den Aufruf hinaus halten (ADR-0005 §3).
- Kein Eingriff darf in seiner eigenen Wirkung Erlös buchen; ein Testbau-Test prüft das je Eingriffsart.
- Die Darstellung darf den Nachweis nur über `Host.nachweis_folge_begonnen` erreichen; sie hält keine Referenz auf den Nachweis.
- Der Kern muss `besuch_begonnen` in beiden Öffnen-Wegen rufen, unmittelbar nach einem festgestellten Öffnen und vor `Fenster.oeffnen`; ein Laden ohne Öffnen ruft es nie.
- Ein Versuch darf erst rechnen, wenn die Marke in `klein` bestätigt ist (sobald ein `SpeicherPort` angebunden ist).
- Ein geladener Zwischenstand muss vor seiner ersten Nutzung gegen `abdruck` (und bis simulationskern/055 AC-B7 gegen die gespeicherte Zufallsliste) geprüft werden; bei Abweichung gilt `zwischenstand_fehlt`, nie eine Schätzung.
- Ein geladener Zwischenstand darf nie genutzt werden, wenn `log_beginn` größer ist als sein `eingriff_log_index`; dann gilt `zwischenstand_fehlt`.
- `kontrolle_gestartet` darf erst nach der bestätigten Versuchsmarke kommen und muss nach dem Laden für jeden offenen Auftrag mit `versuche` > 0 erneut kommen.
- Ein Zwischenstand-Datensatz wird genau einmal geschrieben und nie mit einem Platz neu kodiert.
- Keine neue Datei in `src/kern` nutzt `Node`, `Time`, `OS`, `Engine` oder `JavaScriptBridge`; kein neuer Code in `src/systeme` nutzt `float`.

## Nachtrag 2026-12-22: Bausteine der Ergebniskarte (Felder 3 bis 5)

**Vom Nutzer freigegeben am 2026-12-22** („1-7: Ja“, über die koordinierende Session). Status bleibt Accepted. Anlass: Drei Teile der Ergebniskarte ließen sich aus der Lesesicht nicht bilden. Es fehlten der Zusatz „Das Fenster war kürzer als ein Umlauf“ (GDD Nachweis Edge Cases, Sonderbausteine, AC-42), der Zusatz „noch kein Schiff zugeteilt“ (Edge Case Investition, AC-46) und der Satz je Zeile mit Warum und dem Rest „Dabei …“ (Sonderbausteine, AC-63). GDD Nachweis Z. 94 nennt „Stufe, Satz, Betrag, Vergleich“ als Inhalt der Lesesicht, legt aber keine Rohwerte fest; Story nachweis/016 ließ offen, ob der Nachweis fertige Sätze oder Bausteine liefert.

**1. Bausteine statt fertiger Sätze.**
- Die Lesesicht des Nachweises trägt je Zeile Bausteine mit Werten, keine fertigen Sätze. Den Satz baut die Darstellung (Adapter der Ergebniskarte) mit `NachweisSatz` und den Texten aus `nachweis_texte.json`. Die Namen von Linie, Hafen und Grundsatz liest sie aus ihren eigenen Lesesichten über `art` und `ziel` der Zeile.
- Grund: Der Nachweis kennt die Namen nicht, und Texte gehören nicht in den Simulationszustand (ADR-0005 §3). So bleibt die Lesesicht frei von Text, und Sprache oder Wortlaut ändern sich ohne Eingriff in den Kern.
- `NachweisLesesicht.Zeile.satz` bleibt leer und entfällt bei der nächsten Änderung der Lesesicht.

**2. Neue Festwerte im Eintrag.** Sie stehen fest, sobald der Eintrag `fertig` ist, wie die übrigen Festwerte.
- **`umlauf_s`** (int, Sekunden; −1 = kein Umlauf). Nur bei `takt_setzen`, `schiffszahl_setzen` und `linie_kaufen` und nur für die Linie `ziel`. Der Nachweis liest den Umlauf beim Annehmen des Eingriffs (`kommando_angenommen`) aus der Liniennetz-Lesesicht (`LinienSicht`, liniennetz/022). Am Fensterende des Hauptverlaufs (`fensterende_erreicht`) liest er ihn erneut und überschreibt den Wert, wenn die Linie dort noch besteht. Ist die Linie im Fenster aufgelöst, gilt also der Wert vom Annehmen. Bei Grundsatz, Kaikauf, `linie_aufloesen`, Rest und „zusammen“ bleibt −1, und der Zusatz entfällt (GDD Sonderbausteine: „Entfällt ohne Umlauf“).
- **Merker `ohne_schiff`** (bool). Nur bei `linie_kaufen`. Wahr, wenn die gekaufte Linie am Fensterende des Hauptverlaufs besteht und ihr kein Schiff zugeteilt ist (Liniennetz-Lesesicht, Zahl der zugeteilten Schiffe aus Schiffe und Reisen). Fehlt die Linie dort, bleibt er falsch.
- **`ergebnis_v`** (int) mit Gültigkeitsbit. Der rohe Erklärwert `ergebnis_v` des dominanten Erklärwerts (`ursache` ≠ 0), wie ihn das Fertigstellen schon rechnet (`fenster_delta(v, Haupt) − fenster_delta(v, Verlauf)`, Story 015). Auch Rest und „zusammen“ tragen ihn; daraus entsteht „Dabei …“. Bei `ursache` = 0 oder ohne gültigen Wert ist das Bit aus, und das Warum entfällt.

**3. Lesesicht.** `NachweisLesesicht.Zeile` bekommt `umlauf_s`, `ohne_schiff`, `ergebnis_v` und `ergebnis_v_da`. Die Fensterlänge steht schon in `FensterSicht.laenge_s`. Den Zusatz „kürzer als ein Umlauf“ zeigt die Darstellung, wenn `umlauf_s` > 0 und `laenge_s` < `umlauf_s` (Werte {x} = `laenge_s`, {y} = `umlauf_s` im Dauerformat). Den Zusatz „noch kein Schiff zugeteilt“ zeigt sie bei `ohne_schiff`.

**4. Ablageformat und Migration.**
- Die Fensterdaten des Nachweises (Schlüssel `version` im Nachweis-Teil, nicht die Version des Platz-Abschnitts `fenster` aus ADR-0002 §8) gehen von Version 1 auf **Version 2**.
- Version 2 erweitert den Text des Eintrags (`NachweisEintrag.zu_text`): Auf die 20 festen Felder folgen `umlauf_s` und `ergebnis_v` als Felder 21 und 22, danach die Beiträge. Das Bitfeld bekommt `ohne_schiff` (32) und `ergebnis_v` gültig (64).
- **Migration beim Laden.** Version 1 wird gelesen wie bisher: 20 feste Felder, `umlauf_s` = −1, `ohne_schiff` falsch, `ergebnis_v` ungültig. Ein alter Eintrag zeigt also keinen der neuen Zusätze und kein Warum. Er wird nicht nachgerechnet, weil die Festwerte nach `fertig` unveränderlich sind. Version 2 wird mit 22 festen Feldern gelesen. Jede andere Version bleibt „unlesbar“ wie bisher (Fehlerart `nachweis_fensterdaten_unlesbar`).
- Gesichert wird immer Version 2. Das Budget von 1 536 Byte je Fenster bleibt; die zwei Felder kosten je Eintrag höchstens 40 Zeichen. Ein Test belegt das Budget am größten Fenster der Fixtures.

**Folge-Änderungen.** GDD Nachweis Interaktionstabelle Z. 94: „Bausteine statt Satz“ (an `game-designer` gemeldet). Umsetzung in einer Story im Nachweis-Epic und im Adapter der Ergebniskarte. `control-manifest.md` gleicht die koordinierende Session ab.

## Alternatives Considered

Die Tabellen je Lücke oben nennen Vor- und Nachteile aller Optionen. Verworfen wurden:

### Alternative 1: Alter Wert in `Kommando.nutzdaten` (1b)
- **Description**: Die Prüfung legt den alten Wert in die Nutzdaten.
- **Pros**: Kein neuer Port-Aufruf.
- **Cons**: Ändert Journal- und Log-Bytes; der Wert stünde vor Ereignissen derselben Sekunde fest; `erl_ti` bleibt offen.
- **Rejection Reason**: Spielstand-Formatänderung ohne Nutzen gegenüber 1a. Option 1c (Aufruf vor der Wirkung) bleibt nur Rückfall für `erl_ti`, falls die Invariante bricht.

### Alternative 2: „Wird gerechnet“ abgeleitet oder über geteilte Referenz (2b, 2c)
- **Description**: Zustand aus „fällig und nicht freigegeben“ ableiten oder `versuche` am geteilten `KontrollAuftrag` lesen.
- **Pros**: Keine Schnittstellenänderung.
- **Cons**: 2b verschluckt „Wartet“ (GDD AC-38); 2c beruht auf Objektidentität über die Port-Grenze, die das Laden bricht.
- **Rejection Reason**: Verletzt AC-38 bzw. ist nicht verlässlich.

### Alternative 3: Besuchsende über Besuchsnummer (3b)
- **Description**: Der Nachweis vergleicht eine Besuchsnummer des Kerns.
- **Cons**: `Besuch.nummer()` beginnt bei jedem Laden neu.
- **Rejection Reason**: Ein Neuladen im selben Besuch setzte Einträge fälschlich auf Im Logbuch.

### Alternative 4: „Gesehen“ gehört der Darstellung (3d)
- **Description**: Zeitraffer/Logbuch führt die Marke „gesehen“ im eigenen Abschnitt `logbuch` und rechnet den angezeigten Zustand selbst.
- **Pros**: Die Darstellung schreibt nur in ihren eigenen Abschnitt; ADR-0007 bleibt ohne Ausnahme.
- **Cons**: Zwei Quellen für einen Zustand; Nachweis-Lesesicht und Test-Messung sähen einen anderen Zustand als die Karte; widerspricht TR-nachweis-006.
- **Rejection Reason**: Vom Nutzer am 2026-12-20 zugunsten von 3c verworfen.

### Alternative 5: Gesehen beim ersten Öffnen nach Bereit (3e)
- **Rejection Reason**: Verfehlt GDD AC-56 Teil 3 („Karte frei“, Panel offen), das nur die Darstellung kennt.

### Alternative 6: Anker-Platz statt Zwischenstand-Datensätzen (4b)
- **Description**: Der Spielstand behält den letzten Platz vor dem ältesten offenen Zwischenstand und das Journal ab dort; beim Laden legt eine zweite Maschine die Zwischenstände durch Wiedergabe neu an.
- **Pros**: Kein neues Datenformat; nutzt den Weg aus Kern AC-72.
- **Cons**: Ändert die Platzwahl A/B aus ADR-0002 §6 grundlegend; das Journal wächst bis zum Fensterende (ADR-0002 §11); Laden braucht eine zweite Maschine und Nachrechnen bis über `fenster_max_s`.
- **Rejection Reason**: Höhere Lade- und Strukturkosten als 4a; vom Nutzer am 2026-12-20 zugunsten von 4a verworfen.

### Alternative 7: GDD und TR an den Code anpassen (4c)
- **Description**: Offene Aufträge enden nach einem Neuladen mit „Zwischenstand fehlt“, wenn die Wiedergabe den Zwischenstand nicht neu anlegt; TR-nachweis-008, GDD Nachweis AC-53 und der Edge Case „Tab geschlossen“ werden geändert.
- **Pros**: Kein Aufwand im Kern.
- **Cons**: Der Nachweis liefert nach fast jedem App-Neustart zwischen zwei Besuchen „nicht ermittelt“; „Versuche erschöpft“ wird praktisch unerreichbar; ändert eine Approved-GDD und ADR-0006 §3.
- **Rejection Reason**: Trifft das Kernversprechen des Nachweises; vom Nutzer am 2026-12-20 zugunsten von 4a verworfen.

## Consequences

### Positive

- Die Stories 007, 018, 019 und 023 werden umsetzbar; 016, 017, 020 und 022 erhalten feste Eingaben.
- Der Zustandsautomat des Nachweises hat für jeden Übergang genau eine Quelle.
- Der Nachweis übersteht einen App-Neustart zwischen zwei Besuchen; „Versuche erschöpft“ wird wirksam.
- Der Widerspruch zwischen ADR-0006 §3 und den Nachträgen vom 2026-12-14 und 2026-12-16 ist aufgelöst.

### Negative

- Drei neue Port-Methoden und eine geänderte; sechs Test-Doubles müssen angepasst werden.
- ADR-0007 erhält eine eng begrenzte Ausnahme vom Grundsatz „Die Darstellung schreibt nie“.
- Lücke 4 ist der größte Brocken: geschätzt zwei Kern-Stories (je L) und eine Spielstand-Story (M).
- IndexedDB trägt bis zu zwei zusätzliche Datensätze von je 0,44 bis 1,8 MB.

## Risks

- **Rundreise nicht bitgleich.** Ein aus Bytes gebauter Fork könnte von dem im Speicher abweichen. Mitigation: Abdruck-Vergleich vor jeder Nutzung, Rundreise-Test im CI, bei Abweichung `zwischenstand_fehlt` statt falscher Werte.
- **Schreibdauer im Web.** Das Kodieren eines Zwischenstands konkurriert mit Platz-Kodierung und Prognose. Mitigation: Kodier-Anteil aus ADR-0002 §10, Messung an Prüfpunkt A.
- **Speicherquote.** Mitigation: höchstens zwei Datensätze, sofortiges Löschen nach Fensterfreigabe; `speicher_voll` beim Schreiben heißt „Zwischenstand fehlt“ nach einem späteren Neuladen, nicht Spielstandverlust.
- **Invariante `erl_ti` bricht später.** Ein künftiges Kommando könnte in seiner Wirkung Erlös buchen. Mitigation: Testbau-Test je Eingriffsart; bei Verstoß Rückfall auf Option 1c.
- **Quittung missbraucht.** Weitere Darstellungs-Schreibwege könnten sich auf diese Ausnahme berufen. Mitigation: ADR-0007-Nachtrag nennt die Quittung als abgeschlossene Liste; der Architektur-Scan aus ADR-0007 §2 prüft, dass die Karte keine Referenz auf den Nachweis hält.

## GDD Requirements Addressed

| GDD System | Requirement | How This ADR Addresses It |
|------------|-------------|--------------------------|
| nachweis.md | Regel 6: alter und neuer Wert, `erl_ti` je Eintrag; AC-31, AC-73 | `Wirkung.alter_wert` vom besitzenden System; Register an `kommando_angenommen` für `erl_ti` |
| nachweis.md | States and Transitions, AC-38: Wartet → Wird gerechnet | `kontrolle_gestartet` beim ersten gezählten Versuch des Fensters |
| nachweis.md | States and Transitions, AC-56: Bereit → Gesehen, Gesehen → Im Logbuch | Quittung `nachweis_folge_begonnen` über den Host; `besuch_begonnen` vom Kern |
| nachweis.md | Edge Case „Tab geschlossen“, AC-53 | Persistierte Zwischenstände, Aufträge und bestätigt gezählte Versuche |
| simulationskern.md | Regel 26 und AC-17: Zwischenstände und Versuchszähler als Verwaltungsdaten des Spielstands | Datensätze `zwischenstand/<t_z>` und Eintrag `fenster.kontrolle`, beide außerhalb von P |
| simulationskern.md | Edge Case Z.402: Versuchszähler im Spielstand begrenzt Abbrüche | Marke `kontroll_versuch` bestätigt vor der Rechnung |
| einstieg.md | Regel 9 (über einstieg/009): Wechsel nach Gesehen als Prüfzeitpunkt | Signal `gesehen(t_z)` genau einmal je Wechsel, vom Host gebunden |

## Performance Implications

- **CPU:** Lücken 1 bis 3 sind vernachlässigbar (ein Feld, drei Aufrufe). Lücke 4 kodiert je Besuch mit Eingriff einen Zwischenstand in Scheiben (ähnlich einem Platz) und dekodiert nach einem Laden höchstens zwei, erst bei Fälligkeit im Budget des Nachweis-Vorlaufs.
- **Memory:** Bis zur Dekodierung liegen höchstens zwei Datensätze als Bytes im Speicher; dekodiert zählen sie als die zwei Zwischenstände, die ADR-0001 Entscheidung 4 schon im Budget führt.
- **Load Time:** Lesen der Datensätze in der Ladetransaktion; Dekodieren verschoben. Erwartete Zunahme der Ladezeit gering, zu messen an Prüfpunkt A.
- **Storage:** zusätzlich bis 2 × 0,44 MB (Spike) bzw. 2 × 1,8 MB (volle Fachsysteme) in IndexedDB; ein `klein`-Satz je Versuch.

## Migration Plan

1. Kern-Story „Port-Erweiterung Nachweis“: drei neue Methoden, geänderte Signatur, `Wirkung.alter_wert`, Aufrufstellen in `ZwischenstandAblauf`, `KontrollVerwaltung` und beiden Öffnen-Wegen; alle sechs Test-Doubles in einem Zug.
2. Stories der besitzenden Systeme für `alter_wert` und der Testbau-Test zur Invariante `erl_ti`.
3. Spielstand-Story: `SpeicherPort`-Erweiterung im Fake-Adapter, dann im IndexedDB-Adapter.
4. Kern-Stories zu Lücke 4: Abschnitt `fenster` Version 3 mit Migration, Datensätze, Laden, Versuch bestätigt zählen.
5. Host-Story: Weiterleitung `nachweis_folge_begonnen`, Bindung `gesehen` an `Teil2Bedingung`.
6. Danach die Nachweis-Stories 007, 018, 019, 022, 023 nach ihren Abhängigkeiten.

## Validation Criteria

- Nachweis-Stories 007, 018, 019 und 023 erreichen ihre ACs ohne weitere Schnittstellenänderung.
- GDD AC-38 und AC-56: Ein Eintrag durchläuft alle sieben Zustände in Reihenfolge, auch mit einem Neuladen im selben Besuch.
- GDD AC-53: Nach Schließen des Tabs im Zustand „Wird gerechnet“ steht der Eintrag nach dem Laden weiter dort und rechnet ab dem geladenen Zwischenstand mit demselben Ergebnis wie ohne Neuladen; drei Abbrüche führen zu „Versuche erschöpft“.
- Die Prüfsumme P ist mit und ohne die neuen Verwaltungsdaten gleich (Kern AC-17).
- Messung an Prüfpunkt A: Schreibdauer und Größe eines Zwischenstand-Datensatzes im Web-Build.

## Übernahme in bestehende ADRs (Nachträge vom 2026-12-20)

| ADR | Abschnitt | Änderung |
|---|---|---|
| ADR-0001 | Key Interfaces `NachweisPort` | Signatur `kommando_angenommen` mit `sichten`; neue Methoden `kontrolle_gestartet`, `besuch_begonnen`; Kommentar zu `fensterdaten_lesen` ohne den Satz über `zwischenstand_fehlt` nach jedem Laden |
| ADR-0001 | Entscheidung 3, „Fensterzustand im Platz“ (Nachtrag 2026-12-16) | Abschnitt `fenster` Version 3 mit `kontrolle`; `besuch_begonnen` in Schritt 3 der Ladefolge; Satz zu verdrängten Zwischenständen bleibt |
| ADR-0001 | Entscheidung 3, „Drosselung“ | Klarstellung: Ein Fenster in „Wartet“ bleibt bei Drosselung in „Wartet“ |
| ADR-0001 | Entscheidung 4 | `KernFork.aus_stand` |
| ADR-0002 | Key Interfaces `SpeicherPort`, `LadeStand`; §8; §9 Schritte 3 bis 7 | Zwischenstand-Datensätze, `kontroll_versuch` in `klein`, Abschnitt `fenster` Version 3 |
| ADR-0002 | Nachtrag „Kontrollverwaltung beim Laden“ (TD 2026-12-14) | Neue Verwaltung aus `fenster.kontrolle` statt leerer Verwaltung; `zwischenstand_fehlt` nur bei fehlendem, beschädigtem oder abweichendem Datensatz und bei Plätzen der Version 2 |
| ADR-0005 | §4, Key Interfaces | `Wirkung.alter_wert`; §7 Zeile Nachweis: `kommando_angenommen` mit Register |
| ADR-0006 | §3 „Aufrufweg“, „Unterbrechungen“ | Verweis auf diese ADR; Liste der Aufrufe um die drei neuen ergänzt |
| ADR-0007 | §2, Key Interfaces „Darstellung → Host“ | Quittung `nachweis_folge_begonnen` als einzige Meldung der Karte an den Nachweis, abgeschlossene Liste |
| TR-Register | TR-nachweis-001, -006, -008 | Wortlaut unverändert. Das Register sieht kein ADR-Feld vor (Schema im Dateikopf); die Zuordnung TR → ADR-0015 trägt `/architecture-review` in `requirements-traceability.md` nach |

## Entscheidung des Nutzers

Am 2026-12-20: „Ja, 4a und 3c“. Lücke 1 = 1a, Lücke 2 = 2a, Lücke 3 = 3a und 3c, Lücke 4 = 4a.

Am 2026-12-20 (Nachtrag): „A“ zu den wartenden Kommandos im Zwischenstand-Datensatz (Regel 9 zu 4a).

## Related

- ADR-0001 (Entscheidungen 3 und 4, Key Interfaces), ADR-0002 (§6 bis §10, §13, Nachtrag „Kontrollverwaltung beim Laden“), ADR-0005 (§3, §4, §7), ADR-0006 (§3), ADR-0007 (§1, §2), ADR-0013 (`NachweisSchliesszeiten`, Einstieg)
- `design/gdd/nachweis.md`, `design/gdd/simulationskern.md`, `design/gdd/einstieg.md`
- `production/epics/nachweis/story-007-alter-wert-und-erl-ti.md`, `story-018-zustandsautomat-und-fenster-halten.md`, `story-019-gesehen-und-im-logbuch.md`, `story-023-neuladen-waehrend-wird-gerechnet.md`
- `production/epics/simulationskern/story-054-*.md` (AC-B15, AC-B21), `story-067-*.md` („Grenzfall“)
