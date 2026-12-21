# ADR-0013: Schließzeiten des Nachweises für die Darstellung

## Status

Accepted (2026-12-19)

> **Annahme:** Angenommen am 2026-12-19 auf ausdrückliche Bestätigung des Nutzers. Die Prüfschritte 5.5 und 5.6 von /architecture-decision liefen nicht und sind offen.
>
> **Stand des Laders bei der Annahme (2026-12-19):** Der getrennte Rückfall je Gruppe, den Entscheidung 2 verlangt, besteht im Arbeitsstand schon (`Lader._GRUPPEN`, `_gruppe_pruefen`; Gruppen Brennpunkte, Identität und Prognose, prognose/story-002 und identitaet/story-003). Die Sätze „Heute fällt `_klasse_b` bei einem Fehler die ganze aktive Datei auf die Vorgaben zurück“ (Entscheidung 2), „`_klasse_b` muss je Gruppe zurückfallen“ (Negative) und das erste Risiko beschreiben damit einen älteren Stand. Die Umsetzung fügt eine weitere Gruppe nach dem vorhandenen Muster hinzu (`production/epics/nachweis/story-001-schliesszeiten-klasse-b-und-lader.md`).
>
> **Wer den Status ändern darf:** der Nutzer, oder `technical-director` auf ausdrückliche Bestätigung des Nutzers. Kein anderer Agent und kein Skill allein. Annahme über `/architecture-decision accept ADR-0013`.
>
> **Nicht gelaufene Prüfschritte des Skills `/architecture-decision`:** Schritt 5.5 (Engine-Spezialist) und Schritt 5.6 (TD-ADR als eigener Agent) liefen nicht, weil der Entwurf als Subagent ohne Agent-Werkzeug entstand. Die Entscheidung nutzt keine Engine-API nach dem Stichtag (nur `RefCounted`, `JSON.parse_string` und den vorhandenen `Ganzzahl`-Parser); das Risiko einer fehlenden Engine-Prüfung ist gering. Vor der Annahme kann `godot-specialist` die Key Interfaces prüfen.

## Date

2026-12-19

## Last Updated

2026-12-21 — Nachtrag zu Entscheidung 4: Die Entscheidungs-Oberfläche wird dritte Empfängerin von `NachweisSchliesszeiten` (EO Regel 18, AC-22; EO-Story 010). Anlass: Wird ein Nachweis bei offenem Halbblatt Bereit, läuft seine Folge erst nach dem Schließen des Halbblatts, und Karte AC-43 gibt dafür weder 16 noch 17 eine Meldung; die EO hat ohne die Werte nichts, worauf sie warten kann. Kein GDD ändert sich. Status bleibt Accepted; Nachtrag vom Nutzer freigegeben am 2026-12-21 („A“).

## Last Verified

2026-12-19 — gelesen: ADR-0004 §1, §4, Diagramm und Key Interfaces; ADR-0005 §3, §7 und offene Frage 2; ADR-0007 Abschnitte 1, 2 und 8, Key Interfaces (Seam der Karte, „Darstellung → Host“) und Implementation Guidelines; `architecture.md` Schichtregel „Presentation liest nur Lesesichten (Snapshots) und den Ereignisstrom“; `control-manifest.md` Presentation Layer Rules (Ausschnitt); `design/gdd/einstieg.md` Regel 9, Edge Cases, AC-9; `design/gdd/nachweis.md` Tuning Knobs und Visual/Audio („Schließen der Striche“); `design/gdd/karte-und-netzdarstellung.md` Zustände (Rückkehr-Einsetzen, Nachweis-Folge); `design/registry/entities.yaml` (drei Werte); `src/welt/lader.gd` (`_klasse_b`), `src/welt/welt_schema.gd` (`BRENNPUNKTE_STELLSCHRAUBEN`), `src/welt/lade_befund.gd`, `src/host/host.gd` (Lesen der Stellschrauben), `assets/data/stellschrauben/*.json`.

## Decision Makers

technical-director (Agent, Entwurf); der Nutzer entscheidet über Accepted.

## Summary

Der Einstieg soll für Regel 9 („Schließen abwarten“) die Klasse-B-Werte `schliessen_halten_ms` und `schliessen_max_ms` des Nachweises lesen, aber ADR-0004 gibt die Stellschrauben nur an Kern, Host und Spielstand, und ADR-0005 §7 erlaubt dem Einstieg nur Lesesichten und den Kern-Status (ADR-0005, offene Frage 2). Entschieden wird: Die Werte bleiben Klasse B in den Stellschrauben-Dateien und werden vom Lader geprüft; der Lader baut daraus ein schmales, unveränderliches Wertobjekt `NachweisSchliesszeiten`, und der Host reicht es als Eingabe an die Darstellungsteile, die es brauchen (Einstieg und Karte), nicht über den Kern und nicht über eine Lesesicht.

## Engine Compatibility

| Field | Value |
|-------|-------|
| **Engine** | Godot 4.7.2 |
| **Domain** | Core (Datenfluss Daten → Darstellung) |
| **Layer** | Presentation |
| **Knowledge Risk** | LOW — reine GDScript-Datenklassen, JSON-Text über den vorhandenen Ganzzahl-Parser (ADR-0004 §2); keine Engine-API nach dem Stichtag |
| **References Consulted** | `docs/engine-reference/godot/VERSION.md`; ADR-0004 §2 (Zahlen als Text), §4, §5 (Prüfreihenfolge, Stufen 4 und 5); vorhandener Code in `src/welt/` und `src/host/host.gd` |
| **Post-Cutoff APIs Used** | Keine. |
| **Verification Required** | V1 bis V5 unter „Validation Criteria“. |

## ADR Dependencies

| Field | Value |
|-------|-------|
| **Depends On** | ADR-0004 (Klasse B, Stellschrauben-Dateien, Prüfstufen 4 und 5, Lader), ADR-0005 §7 (Lesewege), ADR-0007 (Darstellung liest Zustand nur über Snapshots; Host setzt beim Aufbau Eingaben der Darstellung, Vorbild `KarteSeams.messbau`) — alle Accepted |
| **Enables** | Schließ-Folge des Nachweises auf der Karte (Karte, Zustände „Rückkehr-Einsetzen“ und „Nachweis-Folge“) mit Werten aus den Daten statt aus dem Code |
| **Blocks** | `production/epics/einstieg/story-009-startbedingung-teil-2.md` (Status Blocked, wartet auf diese Entscheidung) |
| **Ordering Note** | Nach der Annahme braucht es vor oder mit story-009 eine kleine Daten- und Lader-Story: die beiden Werte in `vorgaben.json` und `stellschrauben.json`, ihre Prüfung in den Stufen 4 und 5 und das Wertobjekt im `LadeBefund` (Migration Plan, Schritt 1). |

## Context

### Problem Statement

Einstieg Regel 9 verlangt, dass Teil 2 (und am Prüfzeitpunkt „Ende von Teil 1“ auch Teil 1) erst beginnt, wenn kein Nachweis mehr „im Schließen“ ist. Ein Nachweis gilt ab dem Wechsel nach Gesehen für `einstieg_nachweis_warten_ms` als im Schließen. Diese Wartezeit ist kein eigener Wert: Sie ist laut GDD die Summe aus `schliessen_halten_ms` (400) und `schliessen_max_ms` für zwei Fenster (1 600), also 2 000 ms, und „ändert Nachweis sie, folgt die Wartezeit“. Einstieg liest die beiden Werte nach dem GDD „aus der Regeldatei von Nachweis“ (Cross-Review W3).

Beide Werte sind Klasse B (Nachweis, Tuning Knobs: „Alle Werte sind Klasse B“). Nach ADR-0004 gehen die Stellschrauben vom Lader nur an Kern, Host und Spielstand (Diagramm), und ADR-0005 §7 gibt dem Einstieg nur Lesesichten und den Kern-Status. Einen Leseweg gibt es damit nicht (ADR-0005, offene Frage 2; `architecture.md`, Open Questions, Termin „vor `/create-epics` der Presentation-Schicht“). Story einstieg/009 ist deshalb Blocked.

Die Frage ist größer als der Einstieg. Die Schließ-Folge selbst zeichnet die Karte (Nachweis, Visual/Audio: „Gezeichnet wird von Karte und Netzdarstellung (15) und von Zeitraffer, Rückkehr, Logbuch (16)“; Karte, Zustände „Rückkehr-Einsetzen“ und „Nachweis-Folge“). Auch die Karte braucht `schliessen_halten_ms` und die Obergrenze `schliessen_max_ms`, und auch für sie gibt es heute keinen Weg. Der Nachweis selbst, ein Kern-naher Teil ohne Fachsystem-Vertrag, rechnet mit keinem der beiden Werte. Ihre einzigen Verbraucher sind Darstellungsteile.

### Constraints

- **Eine Quelle.** Die Wartezeit des Einstiegs muss der Folge auf der Karte folgen (Einstieg Regel 9). Zwei Kopien desselben Werts in verschiedenen Dateien sind ausgeschlossen.
- **Klasse B bleibt Klasse B.** Nachweis und Registry führen beide Werte als Klasse B mit Besitzer Nachweis. Eine Umklassifizierung wäre eine GDD-Änderung an einem Approved-GDD.
- **Lesesichten sind Snapshot-Daten.** Eine Lesesicht trägt `snapshot_id` und `gueltig_ab_s` und gilt für genau einen Stand (ADR-0005 §3). Eine Konstante der Animation hat dort keinen Zustand, den sie abbildet.
- **Dateizugriff nur im Host.** Der Lader bekommt Texte, `FileAccess` ruft nur der Host (ADR-0004, Key Interfaces). Darstellungsteile lesen keine Dateien selbst; Ausnahmen wie `einstieg_texte.json` sind Darstellungstexte, keine Klasse-B-Werte.
- **Testbarkeit.** Regel 9 ist reine Zustandslogik über Fakes (story-009); die Werte müssen sich ohne Host und ohne Datei injizieren lassen (Coding Standards: Dependency Injection).

### Requirements

- TR-einstieg-009: Einstieg kennt die Wartezeit aus den Werten des Nachweises.
- Die Karte erhält dieselben Werte für die Schließ-Folge (Nachweis, Visual/Audio, Tabelle „Schließen der Striche“).
- Fehlerhafte Werte werden beim Start erkannt wie jede andere Stellschraube (ADR-0004 §5, Stufen 4 und 5).
- Kein neuer Weg in den Kern, kein neuer Port, kein Wert im Zustand oder in der Prüfsumme.

## Decision

### 1. Die Werte bleiben Klasse B in den Stellschrauben-Dateien

`schliessen_halten_ms` und `schliessen_max_ms` stehen in `assets/data/stellschrauben/vorgaben.json` (Vorgaben) und `assets/data/stellschrauben/stellschrauben.json` (aktive Werte), mit denselben Schlüsseln wie in GDD und Registry. Zahlen stehen als Text nach ADR-0004 §2:

```json
"schliessen_halten_ms": "400",
"schliessen_max_ms": ["1000", "1600"]
```

`schliessen_max_ms` ist eine Liste aus genau zwei Texten: Index 0 ist die Obergrenze ab Schritt 2 für ein Fenster, Index 1 für zwei Fenster (Nachweis, Tuning Knobs; ab dem dritten Fenster zeigt der Nachweis nur das Schlussbild). Der Schlüssel bleibt der Name aus GDD und Registry; eine Aufteilung in zwei Schlüssel ist nicht vorgesehen. ADR-0004 §2 verlangt nur, dass jeder Zahlenwert als JSON-String steht; eine Liste solcher Strings ist damit zulässig (Listen kommen in den Daten schon vor, etwa `boegen` in `weltkarte.json`). Der Lader liest jeden Eintrag einzeln mit `Ganzzahl.lesen`; die bisherige Prüfung der Klasse B kennt nur Skalare und wird für diese Gruppe um die Liste erweitert.

### 2. Der Lader prüft sie als eigene Gruppe in den Stufen 4 und 5

Der Lader prüft die beiden Werte nach demselben Muster wie die Stellschrauben von Brennpunkte und Maßnahmen, aber als **eigene Gruppe** mit eigener Schema-Tabelle (`WeltSchema.NACHWEIS_SCHLIESSZEITEN`):

| Schlüssel | Einheit | Bereich (Nachweis, sichere Spanne) |
|---|---|---|
| `schliessen_halten_ms` | ms | 250 bis 600 |
| `schliessen_max_ms[0]` | ms | 700 bis 1 600 |
| `schliessen_max_ms[1]` | ms | 1 200 bis 2 400 |

- Querbedingung: `schliessen_max_ms[1]` ≥ `schliessen_max_ms[0]` (zwei Fenster dauern nicht kürzer als eines).
- **Stufe 4 (Vorgaben):** fehlt ein Schlüssel, ist ein Text keine Ganzzahl, hat die Liste nicht genau zwei Einträge oder liegt ein Wert außerhalb des Bereichs, ist das ein Verstoß der Vorgaben: Das Spiel startet nicht (ADR-0004 §5).
- **Stufe 5 (aktive Datei):** derselbe Fehler in `stellschrauben.json` führt zu einem Protokolleintrag, und **nur diese Gruppe** fällt auf die Vorgaben zurück. Die Brennpunkte-Gruppe bleibt davon unberührt, und umgekehrt. Heute fällt `_klasse_b` bei einem Fehler die ganze aktive Datei auf die Vorgaben zurück; mit einer zweiten Gruppe in derselben Datei wäre das eine stille Kopplung, die diese Entscheidung ausschließt.
- Unbekannte Schlüssel einer anderen Gruppe stören die Prüfung nicht (der Lader prüft je Gruppe nur deren Pflichtfelder; so verhält er sich heute schon).

### 3. Ein schmales Wertobjekt `NachweisSchliesszeiten`

Der Lader legt das Ergebnis als `LadeBefund.nachweis_schliesszeiten` ab, ein unveränderliches `RefCounted` nach dem Muster des `HausfarbenLeser` (ADR-0004 §4, „schmaler Leser statt ganzer Container“): nur Getter, keine Setter, nur Ganzzahlen, kein Zugriff auf andere Stellschrauben. Es trägt nur die Werte des Nachweises und kennt keine Regel des Einstiegs oder der Karte.

### 4. Der Host reicht das Wertobjekt an die Darstellung

Der Host liest die Stellschrauben-Dateien schon (`host.gd`) und reicht sie als Wertobjekt beim Aufbau an die Darstellung weiter:

- an den **Einstieg** (Regel 9, „Schließen abwarten“, und der Prüfzeitpunkt „Ende von Teil 1“),
- an die **Karte** (Schließ-Folge in „Rückkehr-Einsetzen“ und „Nachweis-Folge“), sobald deren Epic sie braucht,
- an die **Entscheidungs-Oberfläche** (Nachtrag 2026-12-21; EO Regel 18 und AC-22, Halbblatt-Satz): Sie wartet ab dem Wechsel eines Nachweises nach Gesehen mit derselben Formel wie Einstieg Regel 9 (`halten_ms()` + `max_zwei_fenster_ms()`, bei reduzierter Bewegung 0), weil EO Regel 18 dieselben Datenwerte verlangt. Die Formel gehört der EO, nicht dem Wertobjekt. Der Host übergibt das Objekt beim Aufbau wie an den Einstieg (`einstieg.gd`, Aufbau). Status bleibt Accepted; Nachtrag vom Nutzer freigegeben am 2026-12-21 („A“).
- an **Zeitraffer, Rückkehr, Logbuch** nur, wenn eine ihrer Stories einen der Werte braucht (Nachweis, Tuning Knobs, Spalte „Zu hoch“: Halbblatt). Diese ADR schafft dafür keinen zweiten Weg; es ist dasselbe Objekt.

Der Kern, die Fachsysteme, der Nachweis und der Spielstand erhalten das Objekt nicht. Es geht nicht über den `LesesichtPort`, nicht über einen Snapshot und nicht in Zustand, Prüfsumme, Zwischenstand, Abdruck oder `regeldaten_version`.

**Architektonische Einordnung.** Keine Accepted-ADR regelt bisher ausdrücklich, dass der Host der Darstellung beim Aufbau Konfiguration übergibt. Verboten ist es nicht: ADR-0007 verbietet der Darstellung nur Kern-Interna, den Spielstand-Adapter und `JavaScriptBridge` (Implementation Guidelines) und kennt mit `KarteSeams.messbau` („vom Host beim Aufbau gesetzt“) schon eine solche Eingabe. Im Code gibt es das Muster bereits ohne ADR (`AnleitungWerte`, `LadebildschirmWerte`: „Der Host liest … und reicht den Text weiter“). Diese ADR gibt das Muster für Klasse-B-Werte erstmals architektonisch frei, beschränkt auf unveränderliche, geprüfte Wertobjekte ohne Zustand. Die Schichtregel in `architecture.md` („Presentation liest nur Lesesichten (Snapshots) und den Ereignisstrom“) meint den Spielzustand; sie erhält einen klarstellenden Zusatz (Folge-Änderungen).

Damit erweitert diese ADR zwei Lesewege, ohne ihren Grundsatz zu ändern: Die Zeile „Einstieg“ in ADR-0005 §7 erhält „`NachweisSchliesszeiten` als Eingabe des Hosts“, und das Diagramm in ADR-0004 erhält die Zeile „Stellschrauben (B, Nachweis-Schließzeiten) → Host → Einstieg, Karte“. Die Darstellung liest den **Zustand** weiter nur über Snapshots (ADR-0007 §1); die Schließzeiten sind kein Zustand, sondern eine Konstante der Laufzeit, wie die Darstellungswerte, die der Host heute schon übergibt.

### 5. Die Wartezeit des Einstiegs wird abgeleitet, nicht gespeichert

`einstieg_nachweis_warten_ms` bekommt **keinen** Datenschlüssel. Der Einstieg rechnet sie aus dem Wertobjekt, denn Regel 9 legt sie als Summe fest und verlangt, dass sie der Änderung des Nachweises folgt:

```
warten_ms = 0                                                    bei reduzierter Bewegung
warten_ms = schliessen_halten_ms + schliessen_max_ms[1]          sonst (Startwerte: 400 + 1 600 = 2 000)
```

- Die Wartezeit hängt nicht von der Zahl der bereiten Fenster ab: Ab dem dritten Fenster zeigt der Nachweis nur das Schlussbild, die Obergrenze für zwei Fenster bleibt daher die längste mögliche Folge (Einstieg Regel 9; Nachweis, „Drei und mehr bereite Fenster“).
- „Reduzierte Bewegung“ ist eine Geräte-Einstellung außerhalb des Spielstands (Entscheidungs-Oberfläche, Kontor → „Darstellung“). Sie kommt nicht aus den Stellschrauben und wird dem Einstieg getrennt übergeben.
- Die Formel gehört dem Einstieg (Besitzer der Regel 9), nicht dem Wertobjekt. Die Karte rechnet ihre eigene Folge aus denselben Werten nach Nachweis, Visual/Audio.

### Architecture Diagram

```
 assets/data/stellschrauben/vorgaben.json ─┐
 assets/data/stellschrauben/stellschrauben.json ─┤  (Host liest die Texte)
                                                 ▼
                                     src/welt/lader.gd
                                      ├─ Stufe 4/5: Gruppe Brennpunkte  ─▶ brennpunkte_regeln ─▶ Kern
                                      └─ Stufe 4/5: Gruppe Nachweis-Schließzeiten
                                              │   (Fehler aktiv: nur diese Gruppe → Vorgaben + Protokoll)
                                              ▼
                                   LadeBefund.nachweis_schliesszeiten  (NachweisSchliesszeiten, unveränderlich)
                                              │
                                            Host (Aufbau)
                                   ┌──────────┼──────────────────────┐
                                   ▼          ▼                      ▼
                               Einstieg     Karte          (Zeitraffer, nur bei Bedarf)
                            warten_ms =   Schließ-Folge
                            halten + max[1]
                            (0 bei reduzierter Bewegung)

 Kern, Fachsysteme, Nachweis, Spielstand: erhalten das Objekt nicht.
 LesesichtPort, Snapshot, Zustand, Prüfsumme: unberührt.
```

### Key Interfaces

```gdscript
# src/welt/nachweis_schliesszeiten.gd (neu)
## Geprüfte Schließzeiten des Nachweises (Klasse B, Nachweis Tuning Knobs) für die Darstellung.
## Unveränderlich; der Lader baut es nach Stufe 4 und 5 (ADR-0013). Keine Regel des Einstiegs oder der Karte.
class_name NachweisSchliesszeiten extends RefCounted
func _init(p_halten_ms: int, p_max_ein_fenster_ms: int, p_max_zwei_fenster_ms: int) -> void
## `schliessen_halten_ms`: Halten der Prognose vor dem Schließen.
func halten_ms() -> int
## `schliessen_max_ms[0]`: Obergrenze ab Schritt 2 für ein Fenster.
func max_ein_fenster_ms() -> int
## `schliessen_max_ms[1]`: Obergrenze ab Schritt 2 für zwei Fenster zusammen.
func max_zwei_fenster_ms() -> int

# src/welt/lade_befund.gd (Erweiterung)
## Geltende Schließzeiten des Nachweises: aktive Datei, sonst Vorgaben dieser Gruppe; null nur bei verstoss_a.
var nachweis_schliesszeiten: NachweisSchliesszeiten = null

# src/welt/welt_schema.gd (Erweiterung)
const NACHWEIS_SCHLIESSZEITEN: Dictionary  # Bereiche wie in Entscheidung 2

# Einstieg (story-009): Injektion statt Dateizugriff; Fakes in Tests
# src/anzeige/einstieg/teil2_bedingung.gd
func _init(schliesszeiten: NachweisSchliesszeiten, ...) -> void
## Wartezeit nach dem Wechsel eines Nachweises nach Gesehen (Einstieg Regel 9, ADR-0013 Entscheidung 5).
func warten_ms(bewegung_reduziert: bool) -> int
```

Die genaue Signatur des Einstiegs legt story-009 fest; verbindlich ist nur, dass das Wertobjekt injiziert wird und `warten_ms` der Formel aus Entscheidung 5 folgt.

### Implementation Guidelines

- Die Darstellung **muss** die Schließzeiten nur über `NachweisSchliesszeiten` erhalten, das der Host beim Aufbau übergibt. Sie **darf nie** `stellschrauben.json` oder `vorgaben.json` selbst lesen und nie einen der Werte im Code als Konstante führen.
- `einstieg_nachweis_warten_ms` **darf nie** als eigener Datenschlüssel oder als Konstante entstehen; sie wird nach Entscheidung 5 gerechnet.
- Der Kern, die Fachsysteme, der Nachweis und der Spielstand **dürfen** `NachweisSchliesszeiten` **nie** halten. Die Werte **dürfen nie** in eine Lesesicht, einen Snapshot, den Zustand oder eine Prüfsumme eingehen.
- Der Lader **muss** die Gruppe Nachweis-Schließzeiten getrennt von der Gruppe Brennpunkte prüfen und zurückfallen lassen (Entscheidung 2).
- Tests des Einstiegs **müssen** ein `NachweisSchliesszeiten` aus einer Fixture- oder Factory-Funktion bauen (Testing Standards: keine Inline-Zahlen außer bei Grenzwerttests); die Werte 400 und 1 600 sind dort Grenzwerte der Formel.
- Die Wartezeit läuft in sichtbarer Zeit der Darstellung, nicht in Spielzeit. Die Zeitquelle wird injiziert, damit Tests deterministisch bleiben (Testing Standards, Determinismus).

## Alternatives Considered

### Alternative 1: Die Lesesicht des Nachweises trägt die Werte

- **Description**: Der Nachweis erhält die beiden Stellschrauben vom Kern und legt sie in seine Lesesicht; Einstieg und Karte lesen sie über `LesesichtPort` wie den Zustand Bereit oder Gesehen.
- **Pros**: Passt wörtlich zu ADR-0005 §7 („Einstieg: Lesesichten“); kein neuer Eingang am Einstieg.
- **Cons**: Eine Konstante der Animation steht in jedem Snapshot, obwohl sie keinen Stand abbildet (ADR-0005 §3: Lesesicht gilt je Snapshot). Der Nachweis ist kein Fachsystem und hat heute keinen Weg zu den Stellschrauben; er müsste Werte halten, mit denen er nie rechnet. Der Kern-Pfad (Kern, Fork, Kontrollverlauf) würde Anzeigewerte mittragen, und jeder Test des Einstiegs bräuchte eine gefälschte Nachweis-Lesesicht nur für zwei Zahlen.
- **Rejection Reason**: Zieht einen reinen Anzeigewert durch den Kern und vermischt Zustand mit Konfiguration; mehr Kopplung als nötig.

### Alternative 2: Eigene Darstellungs-Datendatei

- **Description**: Eine Datei unter `assets/data/darstellung/` (etwa `nachweis_folge.json`) trägt die Werte; der Host liest sie und reicht sie wie `AnleitungWerte` weiter.
- **Pros**: Folgt dem Muster der Darstellungswerte; kein Eingriff in den Lader der Klasse B.
- **Cons**: Nur für den Einstieg wäre es eine Kopie der Werte der Karte und bricht „ändert Nachweis sie, folgt die Wartezeit“. Als gemeinsame Datei für Einstieg und Karte nimmt sie die Werte aus der Klasse B heraus: Das widerspricht Nachweis, Tuning Knobs („Alle Werte sind Klasse B“, Besitzer Nachweis) und der Registry und wäre eine Änderung am Approved-GDD. Die Bereichsprüfung der Stufen 4 und 5 mit Rückfall auf Vorgaben ginge verloren oder müsste nachgebaut werden.
- **Rejection Reason**: Entweder zwei Quellen oder eine GDD-Änderung; beides vermeidet die gewählte Lösung.

### Alternative 3: Der Host reicht die ganze Stellschrauben-Sammlung an die Darstellung

- **Description**: Wie die gewählte Lösung, aber der Einstieg erhält den ganzen `LadeBefund` oder alle Stellschrauben.
- **Pros**: Kein neues Wertobjekt.
- **Cons**: Die Darstellung sähe Werte des Kerns und der Brennpunkte, die sie nicht braucht; der Grundsatz „schmaler Leser statt ganzer Container“ aus ADR-0004 §4 wäre gebrochen, und Tests müssten einen vollen Befund bauen.
- **Rejection Reason**: Zu breiter Zugriff; das schmale Objekt kostet eine kleine Klasse.

## Consequences

### Positive

- Story einstieg/009 kann nach der Annahme gegen ein injiziertes Objekt implementiert werden; die Fakes bleiben.
- Eine Quelle für Einstieg und Karte; eine Änderung am Nachweis wirkt auf beide.
- Die Werte werden beim Start geprüft wie jede andere Stellschraube, mit Rückfall auf die Vorgaben.
- Kern, Lesesichten und Snapshots bleiben frei von Anzeigewerten; ADR-0005 §3 und ADR-0007 §1 gelten unverändert.
- Die Karte erhält mit derselben Entscheidung ihren Weg; die nächste offene Frage dieser Art entsteht nicht.

### Negative

- Der Lader wird um eine zweite Klasse-B-Gruppe erweitert, und `_klasse_b` muss je Gruppe zurückfallen statt für die ganze Datei. Das ist eine kleine Umstellung an geprüftem Code.
- Der Einstieg hat einen Eingang mehr; der Host muss ihn beim Aufbau setzen.
- Zwei Accepted-ADRs (0004 und 0005) brauchen kleine Folge-Nachträge im Wortlaut (unten).

### Neutral

- Die Formel der Wartezeit steht im Einstieg, nicht im Wertobjekt. Die Karte rechnet ihre Folge selbst.

## Risks

- **Der Lader fällt weiter die ganze Datei zurück.** Ein Fehler in einer Gruppe würde dann die andere auf Vorgaben setzen, ohne dass es auffällt. *Gegenmaßnahme:* V2 prüft genau diesen Fall.
- **Ein Darstellungsteil führt die Werte doch als Konstante** (etwa die Karte vor ihrem Epic). *Gegenmaßnahme:* Implementation Guidelines; Scan in V5.
- **Die Formel weicht von der Folge auf der Karte ab**, wenn der Nachweis die Folge umbaut (etwa ein drittes Fenster mit Animation). *Gegenmaßnahme:* Die Formel nennt nur die beiden Werte des Nachweises; eine Änderung an der Fensterregel ist eine GDD-Änderung am Nachweis und zieht Einstieg Regel 9 nach (GDD-Abhängigkeit „weich“, Einstieg Dependencies).

## GDD Requirements Addressed

| GDD System | Requirement | How This ADR Addresses It |
|------------|-------------|--------------------------|
| `einstieg.md` | Regel 9, „Schließen abwarten“: Wartezeit aus `schliessen_halten_ms` und `schliessen_max_ms` (zwei Fenster), bei reduzierter Bewegung 0; „ändert Nachweis sie, folgt die Wartezeit“ (TR-einstieg-009) | Entscheidung 4 (Weg), Entscheidung 5 (Formel, kein eigener Schlüssel) |
| `einstieg.md` | Edge Cases „Nachweis in Bereit“ und Prüfzeitpunkt „Ende von Teil 1“; AC-9 (zweiter und dritter Teil) | dasselbe Wertobjekt für alle Prüfzeitpunkte |
| `nachweis.md` | Tuning Knobs: beide Werte Klasse B, Besitzer Nachweis, sichere Spannen | Entscheidung 1 (bleiben Klasse B), Entscheidung 2 (Bereiche aus den Spannen) |
| `nachweis.md` | Visual/Audio, „Schließen der Striche“: Halten, Obergrenze ab Schritt 2 für ein und zwei Fenster, Schlussbild ab dem dritten Fenster | Index 0 und 1 von `schliessen_max_ms`; Karte erhält dasselbe Objekt |
| `karte-und-netzdarstellung.md` | Zustände „Rückkehr-Einsetzen“ und „Nachweis-Folge“ | Entscheidung 4 (Karte als Empfänger) |
| `entscheidungs-oberflaeche.md` | Regel 18 (dieselben Datenwerte wie Einstieg Regel 9), AC-22 Halbblatt-Satz (Nachtrag 2026-12-21) | Entscheidung 4 (EO als dritte Empfängerin) |

GDD sync: drei GDDs geprüft (`einstieg.md`, `nachweis.md`, `karte-und-netzdarstellung.md`); keine Umbenennung. Die Schlüssel heißen wie in GDD und Registry. Nur der Wortlaut „aus der Regeldatei von Nachweis“ in Einstieg Regel 9 ist ungenau (die Werte stehen in den Stellschrauben, nicht in `regeldaten.json`); das ist eine Klarstellung, keine Änderung der Regel, und steht unter „Folge-Änderungen“.

## Performance Implications

- **CPU**: vernachlässigbar; drei Ganzzahlen werden einmal beim Start geprüft, die Formel ist eine Addition je Prüfung.
- **Memory**: ein Objekt mit drei Ganzzahlen.
- **Load Time**: unter dem Messrauschen; die Datei wird ohnehin gelesen. Das vorläufige Startbudget der Regeldaten-Prüfung (ADR-0004 §8) bleibt unberührt.
- **Network**: keine.

## Migration Plan

1. **Daten- und Lader-Story (neu, vor oder mit story-009):** beide Werte in `vorgaben.json` und `stellschrauben.json`; `WeltSchema.NACHWEIS_SCHLIESSZEITEN`; Prüfung als eigene Gruppe in Stufe 4 und 5 mit getrenntem Rückfall; `NachweisSchliesszeiten` und `LadeBefund.nachweis_schliesszeiten`; Unit-Tests unter `tests/unit/weltdaten/` (oder dem vorhandenen Ordner des Laders).
2. **story-009:** `teil2_bedingung.gd` erhält das Objekt per Injektion und rechnet `warten_ms` nach Entscheidung 5; Tests mit Fixture.
3. **Host-Verdrahtung:** Der Host übergibt `LadeBefund.nachweis_schliesszeiten` beim Aufbau an den Einstieg (eigene kleine Story oder Teil der Story, die Teil 2 im Host verdrahtet).
4. **Karte:** übernimmt dasselbe Objekt in ihrem Epic; bis dahin keine Änderung.

## Validation Criteria

- **V1** Vorgaben mit `schliessen_halten_ms` außerhalb 250 bis 600, mit `schliessen_max_ms` ohne genau zwei Einträge oder mit `schliessen_max_ms[1]` < `schliessen_max_ms[0]`: Stufe-4-Verstoß, das Spiel startet nicht.
- **V2** Aktive Datei mit fehlerhaftem Nachweis-Wert und gültigen Brennpunkte-Werten: Protokolleintrag der Stufe 5; `nachweis_schliesszeiten` trägt die Vorgaben, `brennpunkte_regeln` die aktiven Werte. Und umgekehrt.
- **V3** Einstieg mit `NachweisSchliesszeiten(400, 1000, 1600)`: `warten_ms(false)` = 2 000, `warten_ms(true)` = 0; mit (500, 1000, 2000): 2 500.
- **V4** Story-009 AC-2 läuft gegen das injizierte Objekt ohne Host und ohne Datei.
- **V5** Scan über `src/anzeige/` und `src/kern/`: kein Literal `2000` oder `1600` als Wartezeit des Nachweises, kein Zugriff auf `stellschrauben.json` außerhalb von `src/host/`, kein `NachweisSchliesszeiten` in `src/kern/` oder `src/systeme/`.

Die Entscheidung war richtig, wenn story-009 schließt ohne neue offene Frage zum Leseweg, die Karte übernimmt die Schließ-Folge ohne eigene ADR, und eine Änderung von `schliessen_halten_ms` in `stellschrauben.json` ändert Folge und Wartezeit zugleich.

## Related

- ADR-0004: Klasse B, Stellschrauben-Dateien, Prüfstufen, `HausfarbenLeser` als Vorbild des schmalen Lesers.
- ADR-0005 §3 und §7, offene Frage 2: Lesesichten und Lesewege; diese ADR beantwortet die offene Frage.
- ADR-0007: Darstellung liest Zustand nur über Snapshots; diese ADR fügt eine Konstante der Laufzeit als Host-Eingabe hinzu, keinen Zustandsweg.
- `design/gdd/einstieg.md` Regel 9; `design/gdd/nachweis.md` Tuning Knobs und Visual/Audio; `design/gdd/karte-und-netzdarstellung.md` Zustände.
- `production/epics/einstieg/story-009-startbedingung-teil-2.md`.

### Folge-Änderungen an anderen Dokumenten (nicht hier geändert; erst nach der Annahme, je mit Freigabe des Nutzers)

| Dokument | Stelle | Änderung |
|---|---|---|
| ADR-0004 | Diagramm, Zeile „Stellschrauben (B, geprüft) ─▶ Kern, Host, Spielstand“ | ergänzen: „Nachweis-Schließzeiten ─▶ Host ─▶ Einstieg, Karte (ADR-0013)“; Key Interfaces: `LadeBefund.nachweis_schliesszeiten` |
| ADR-0005 | §7, Lesewege-Tabelle, Zeile „Einstieg“; offene Frage 2 | Zeile Einstieg: „Lesesichten, Kern-Status; `NachweisSchliesszeiten` als Eingabe des Hosts (ADR-0013)“; Zeile Karte entsprechend; offene Frage 2 als beantwortet markieren |
| `docs/architecture/architecture.md` | Open Questions, Zeile „Leseweg für `schliessen_halten_ms` …“ | „Entschieden: ADR-0013“ |
| `docs/architecture/architecture.md` | Schichtregel „Presentation liest nur Lesesichten (Snapshots) und den Ereignisstrom“ | Zusatz: „Spielzustand nur so; geprüfte, unveränderliche Wertobjekte der Konfiguration übergibt der Host beim Aufbau (ADR-0013)“ |
| `docs/architecture/control-manifest.md` | Presentation Layer Rules | neue Regel aus den Implementation Guidelines dieser ADR (Schließzeiten nur über `NachweisSchliesszeiten`, keine Konstante, kein eigener Schlüssel für die Wartezeit); Foundation-Regeln des Laders: getrennter Rückfall je Gruppe |
| `docs/architecture/tr-registry.yaml` | TR-einstieg-009 | Wortlaut „aus der Regeldatei des Nachweises“ → „aus den Stellschrauben des Nachweises über `NachweisSchliesszeiten` (ADR-0013)“ |
| `design/gdd/einstieg.md` | Regel 9, „aus der Regeldatei von Nachweis“ | Klarstellung: „aus den Stellschrauben (Klasse B) von Nachweis“; keine Regeländerung |
| `design/registry/entities.yaml` | `einstieg_nachweis_warten_ms` | Vermerk „abgeleitet, kein Datenschlüssel (ADR-0013)“ |
| `production/epics/einstieg/story-009-startbedingung-teil-2.md` | ADR Governing Implementation, Implementation Notes, Files, Dependencies | siehe Bericht; Status nur über `/architecture-decision accept ADR-0013` |
