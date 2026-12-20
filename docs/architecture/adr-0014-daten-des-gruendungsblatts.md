# ADR-0014: Daten des Gründungsblatts aus den geprüften Startdaten

## Status

Accepted (2026-12-19)

> **Annahme:** Angenommen am 2026-12-19 auf ausdrückliche Bestätigung des Nutzers. Die Prüfschritte 5.5 und 5.6 von /architecture-decision liefen nicht und sind offen.
>
> **Wer den Status ändern darf:** der Nutzer, oder `technical-director` auf ausdrückliche Bestätigung des Nutzers. Kein anderer Agent und kein Skill allein. Annahme über `/architecture-decision accept ADR-0014`.
>
> **Nicht gelaufene Prüfschritte des Skills `/architecture-decision`:** Schritt 5.5 (Engine-Spezialist) und Schritt 5.6 (TD-ADR als eigener Agent) liefen nicht, weil der Entwurf als Subagent ohne Agent-Werkzeug entstand. Die Entscheidung nutzt keine Engine-API nach dem Stichtag (nur `RefCounted`, `PackedStringArray` und vorhandene Leser); das Risiko einer fehlenden Engine-Prüfung ist gering. Vor der Annahme kann `godot-specialist` die Key Interfaces prüfen.
>
> **Verhältnis zu ADR-0013 (beim Entwurf Proposed, seit 2026-12-19 Accepted):** geprüft wurde, ob ADR-0013 zu einem allgemeinen Muster „Host übergibt geprüfte Darstellungswerte“ erweitert werden kann. Verworfen (Alternative 1): Dieser Fall braucht eine Ausnahme von zwei Accepted-Regeln, ADR-0013 braucht keine. Beide ADRs nutzen dasselbe Muster, hängen aber nicht voneinander ab und können getrennt angenommen werden.

## Date

2026-12-19

## Last Verified

2026-12-20 — für den Nachtrag gelesen: `src/systeme/identitaet/identitaet_gruendungsdaten.gd` (Signatur von `bauen`), `src/welt/regeldaten.gd` (Z. 41: `abschnitt` liefert außer für `welt` immer `null`; Eigenschaft `welt`), `src/welt/lade_befund.gd` (`identitaet_regeldaten`, `identitaet_stellschrauben`), `src/host/host.gd` (Bau von `Darstellung`).

## Last Updated

2026-12-20 — Nachtrag Signatur von `bauen` und Herkunft der Eingaben (§2, §3, Diagramm, Key Interfaces; Anlass: Review von identitaet/story-008). Die Signatur folgt dem Code: `bauen(regeldaten: IdentitaetRegeldaten, welt: WeltLeser, hausfarben: HausfarbenLeser, name_max: int, ki_vergleichsformen: PackedStringArray)`. Grund: `Regeldaten.abschnitt(&"identitaet")` liefert `null` (`src/welt/regeldaten.gd`, Z. 41), denn Schlüsselliste der Hausfarben und `spieler_heimathafen` liegen seit identitaet/story-003 im geprüften Wertobjekt `IdentitaetRegeldaten` im `LadeBefund` (`LadeBefund.identitaet_regeldaten`); den `name_key` des Hafens liefert der `WeltLeser` aus `LadeBefund.regeln.welt`. Inhaltlich ändert sich nichts: Die Daten kommen weiter aus dem geprüften Lader, und keine Entscheidung dieser ADR wird umgeschrieben. Betroffene Stories: identitaet/story-008 (Code schon so, Vermerk nachgezogen), identitaet/story-010 (Host übergibt `IdentitaetRegeldaten` und `WeltLeser` aus dem `LadeBefund`). Status bleibt Accepted; vom Nutzer freigegeben am 2026-12-20 (Option A).

2026-12-19 — gelesen: ADR-0004 §1 (Dateitabelle, Format von `hausfarben.json`), §4 („Ausnahme Hausfarben“, letzter Satz), Diagramm, Key Interfaces und Implementation Guidelines; ADR-0007 Status, Key Interfaces („Darstellung → Host“) und Implementation Guidelines; ADR-0011 Entscheidungen 5 und 6; ADR-0013 vollständig; `design/gdd/reederei-identitaet.md` Core Rules 1 bis 7, Formulas (`name_max`, `ki_namen`), Edge Cases (Heimathafen, Apostroph), Dependencies, Visual/Audio (Tupfen), AC-Fixture `RI-Daten`, AC-1, AC-4, AC-8, AC-12, AC-15, AC-22; `production/epics/identitaet/story-003`, `-004`, `-007`, `-008`, `-010`; `docs/architecture/control-manifest.md` Zeilen 60, 92, 160, 311, 381, 463, 464, 487; `src/host/host.gd` (Dateipfade, `Darstellung.aus_text`, `LadeBefund`); `tests/unit/einstieg/einstieg_architektur_scan_test.gd` (verbotene Ladepfade) und `tests/unit/simulationskern/simulationskern_architektur_scan_systeme_test.gd` (fremde Klassen je Fachsystem).

## Decision Makers

technical-director (Agent, Entwurf); der Nutzer entscheidet über Accepted.

## Summary

Das Gründungsblatt braucht Daten, die keine Lesesicht liefert: die Hex-Werte aller sieben Hausfarben-Tupfen, `name_max`, die Vergleichsformen der KI-Namen und den Heimathafen; vor der ersten Welt ist `identitaet_lesen()` leer, und auch mit Welt zeigt sie nur die eine gewählte Farbe, während ADR-0007 und ADR-0004 §4 Hex-Werte in der Darstellung nur über `identitaet_lesen().hausfarbe_hex` erlauben. Entschieden wird: Eine reine Funktion des Moduls `identitaet` baut nach dem Laden einmal ein unveränderliches Wertobjekt `IdentitaetGruendungsdaten` aus Regeldaten, `HausfarbenLeser` und Stellschrauben, der Host reicht es beim Aufbau an das Gründungsblatt, und dieses Objekt ist die einzige, auf das Gründungsblatt begrenzte Ausnahme von der Hex-Regel.

## Engine Compatibility

| Field | Value |
|-------|-------|
| **Engine** | Godot 4.7.2 |
| **Domain** | Core (Datenfluss Daten → Darstellung) |
| **Layer** | Presentation (Empfänger), Core (Erbauer im Modul `identitaet`) |
| **Knowledge Risk** | LOW — reine GDScript-Datenklasse und eine statische Funktion über vorhandene Leser; keine Engine-API nach dem Stichtag |
| **References Consulted** | `docs/engine-reference/godot/VERSION.md`; ADR-0004 §1, §4; ADR-0011 Entscheidung 5; vorhandener Code in `src/welt/` und `src/host/host.gd` |
| **Post-Cutoff APIs Used** | Keine. |
| **Verification Required** | V1 bis V6 unter „Validation Criteria“. |

## ADR Dependencies

| Field | Value |
|-------|-------|
| **Depends On** | ADR-0004 (Datenklassen, `HausfarbenLeser`, Klasse B), ADR-0007 (Lesewege der Darstellung, `gruendung_bestaetigen`), ADR-0011 (Vergleichsform der KI-Namen beim Laden) — alle Accepted. ADR-0013 ist Vorbild, keine Abhängigkeit. |
| **Enables** | Gründungsblatt im Produktweg des Hosts (Reederei-Identität Regeln 2 bis 7) für alle drei Fälle: leerer Speicher, „neue Welt“ aus einer bestehenden Welt, „neue Welt“ nach gescheitertem Laden |
| **Blocks** | `production/epics/identitaet/story-010-gruendungsblatt-an-host-und-einstieg.md` (Status Blocked, wartet auf diese Entscheidung) |
| **Ordering Note** | Story-010 wartet nur auf die Annahme dieser ADR, nicht auf ADR-0013. Fachlich braucht der Erbauer die Schlüsselliste und `name_max` aus identitaet/003 und die Ableitung des Heimathafen-Namens aus identitaet/004; beide sind Ready. `ki_name` fehlt noch (Epic KI-Reederei); bis dahin ist die Liste der Vergleichsformen leer (Entscheidung 3). |

## Context

### Problem Statement

Das Gründungsblatt (Reederei-Identität Regeln 2 bis 7, AC-1) zeigt beim Öffnen sieben Tupfen in den Hausfarben, einen Zähler „n / name_max“, den Heimathafen „Hamburg“ und prüft den Namen gegen die KI-Namen. Dafür braucht es:

- die Schlüsselliste `hausfarben` (Klasse A, Abschnitt `identitaet`, Reihenfolge der Tupfen) und zu jedem Schlüssel den Hex-Wert (Darstellungsdaten, `hausfarben.json`),
- `name_max` (16 bis 32, Start 24; Datenort laut identitaet/003 Klasse B, dort noch als eigene Entscheidung zur Prüfung markiert),
- die KI-Namen in Vergleichsform (`ki_name`, Klasse B des Epics KI-Reederei; ADR-0011 Entscheidung 5),
- `spieler_heimathafen` (Klasse A) als Zahl für `Host.gruendung_bestaetigen(name, hausfarbe, heimathafen)` und seinen Namen über `name_key` der Weltdaten.

Die Darstellung liest Spielzustand nur über Lesesichten (ADR-0007 §1). Vor der ersten Welt ist `identitaet_lesen()` leer; nach gescheitertem Schreiben bleibt sie bis zum Neuladen leer. Und selbst mit Welt liefert sie nur die Farbe der bestehenden Reederei, nicht die Palette. Die Implementation Guidelines von ADR-0007 sagen zugleich: „Die Darstellung **muss** die Hausfarbe über `identitaet_lesen().hausfarbe_hex` lesen und **darf nie** selbst Schlüssel in Hex umrechnen“, und ADR-0004 §4 schließt mit „Die Karte und alle anderen Darstellungsknoten lesen die Hausfarbe nur über `identitaet_lesen()`, nie aus der Farbtabelle.“ Das Control Manifest (Presentation, Zeile 463) übernimmt die Regel. Einen erlaubten Weg zu den Daten des Blatts gibt es damit nicht; story-010 ist Blocked.

Story 008 baut den Zustand des Blatts schon gegen ein injiziertes Wertobjekt und bleibt von der Frage frei. Offen ist nur, wer dieses Objekt baut und auf welchem Weg es zum Blatt kommt.

### Constraints

- **Die Ausnahme hängt am Blatt, nicht an „ohne Welt“.** Das Blatt öffnet auch über „neue Welt“ aus einer bestehenden Welt und nach gescheitertem Laden (Story 008 AC-4). Dort ist die Lesesicht nicht leer, beschreibt aber die alte Welt. Eine Regel „solange keine Welt besteht“ würde diese Fälle wieder blockieren.
- **Eine Quelle für Schlüssel, Hex und Rückfall.** ADR-0004 §4: Den Rückfall Minze `#40D0B0` hält das System `identitaet` als eigene Konstante; die Schlüsselliste ist Regeldaten von `identitaet`. Die Darstellung rechnet nie selbst Schlüssel in Hex um.
- **Schmaler Leser statt ganzer Container** (ADR-0004 §4). Die Darstellung erhält weder `Darstellung` noch `HausfarbenLeser` noch `LadeBefund`.
- **Kein Weg durch den Kern.** Der Kern bleibt bis `welt_angelegt` in Laden; bei `gescheitert` bleibt er mit leeren Lesesichten bis zum Neuladen in Laden (ADR-0001 Entscheidung 7, ADR-0002 §16). Ein Hex-Wert geht nie in Zustand, Prüfsumme oder Zwischenstand (ADR-0004 Implementation Guidelines).
- **Dateizugriff nur im Host** (ADR-0004, Key Interfaces).
- **Testbarkeit.** Story 008 prüft den Zustand des Blatts headless mit injizierten Daten; der Erbauer muss sich ohne Host und ohne Datei aus Fixtures (`RI-Daten`) prüfen lassen.

### Requirements

- TR-identitaet-007: Das Gründungsblatt stellt die Gründungsparameter bereit (Name, Hausfarbe, Heimathafen).
- TR-identitaet-006: Die Namensformeln laufen mit `name_max` und den KI-Vergleichsformen als Eingabe (Story 007).
- Reederei-Identität AC-1 (Öffnen mit „0 / 24“, `minze` gewählt, „Hamburg“) und AC-15 (Tupfen in Hausfarbe mit Farbname).
- Kein neuer Weg in den Kern, kein neuer Port, kein Wert in Zustand oder Prüfsumme.

## Decision

### 1. Ein Wertobjekt `IdentitaetGruendungsdaten`

Das Gründungsblatt erhält genau ein unveränderliches `RefCounted` mit nur Gettern und Kopien als Rückgabe:

- `hausfarben_schluessel()`: die Schlüsselliste aus dem Abschnitt `identitaet` in ihrer Reihenfolge (Reihenfolge der Tupfen),
- `vorwahl_schluessel()`: der vorausgewählte Tupfen, `minze` (GDD Regel 2: „Minze ist vorausgewählt“; AC-1). Der Schlüssel kommt aus derselben Konstante des Moduls wie der Rückfall, nicht aus der Position in der Liste; die Darstellung führt `minze` nicht selbst,
- `hausfarbe_hex(schluessel)`: fertiger Hex-String je Schlüssel der Liste, mit dem Rückfall Minze schon angewandt,
- `name_max()`: `int`,
- `ki_vergleichsformen()`: `PackedStringArray`, leer zulässig,
- `heimathafen()`: `spieler_heimathafen` als `int`, unverändert für `gruendung_bestaetigen`,
- `heimathafen_name_key()`: `StringName`; leer, wenn der Hafen in den Weltdaten fehlt (das Blatt zeigt dann „—“, wie AC-12 für Leser).

Das Objekt trägt keine Texte. Farbnamen („Hausfarbe: Minze“), den Heimathafen-Namen und alle Texte des Blatts löst das Blatt über Textschlüssel auf (Weltdaten Regel 7, Muster `einstieg_texte.json`). Es trägt auch nicht den Fall „mit oder ohne Abbrechen“: Das ist eine Angabe beim Öffnen, keine geprüfte Datenquelle.

Die Klasse liegt im Modul `identitaet` (`src/systeme/identitaet/`), wie die Lesesicht-Typen, die die Darstellung über `identitaet_lesen()` erhält. So hängt die Darstellung von einem Typ des Moduls ab, aber kein Typ des Moduls von der Darstellung. Das Blatt nennt den Typ nur über seinen `class_name`; es lädt keine Datei aus `src/systeme/` per `preload` oder `load` (Muster des Architektur-Scans des Einstiegs, `VERBOTENE_PFADE`). Der Scan der Fachsysteme (`simulationskern_architektur_scan_systeme_test.gd`) ist nicht betroffen: Der Erbauer nennt nur Typen aus `src/welt/` und keine Klasse eines anderen Fachsystems.

### 2. Gebaut wird es von einer reinen Funktion des Moduls `identitaet`

`IdentitaetGruendungsdaten.bauen(...)` ist statisch, ohne Zustand und ohne Kern. Eingaben sind die geprüften Regeldaten von Identität als `IdentitaetRegeldaten` (Schlüsselliste und `spieler_heimathafen`), der `WeltLeser` (`name_key` des Hafens), der `HausfarbenLeser`, `name_max` und die KI-Vergleichsformen. Für jeden Schlüssel ruft die Funktion `HausfarbenLeser.hex`; liefert er `""`, setzt sie die Minze-Konstante des Moduls ein, dieselbe, die die Lesesicht nutzt (Story 004). Den Namen des Heimathafens leitet sie mit derselben Funktion ab wie die Lesesicht (Story 004, Vorschlag „reine Funktion neben der Lesesicht“). *(Nachtrag 2026-12-20: Die Eingaben sind `IdentitaetRegeldaten` und `WeltLeser` statt eines `Regeldaten`-Objekts, weil `Regeldaten.abschnitt(&"identitaet")` `null` liefert; inhaltlich gleich, siehe Last Updated.)*

Damit bleibt jede Regel zur Hausfarbe an einer Stelle: Schlüsselliste, Umrechnung in Hex und Rückfall gehören dem Modul `identitaet`, wie ADR-0004 §4 es verlangt. Die Darstellung erhält fertige Hex-Strings und rechnet nie selbst um; die Regel „darf nie selbst Schlüssel in Hex umrechnen“ gilt für sie weiter wörtlich.

Die Funktion ist kein Teil des Fachsystem-Vertrags (ADR-0005): Der Kern ruft sie nie, kein `Identitaet`-Objekt hält das Ergebnis.

### 3. Herkunft der Eingaben

| Eingabe | Herkunft | Klasse |
|---|---|---|
| Schlüsselliste `hausfarben`, `spieler_heimathafen` | `LadeBefund.identitaet_regeldaten` (`IdentitaetRegeldaten`, Felder `hausfarben` und `spieler_heimathafen`; identitaet/003, AC-2; Nachtrag 2026-12-20) | A |
| `name_key` des Heimathafens | `WeltLeser` aus `LadeBefund.regeln.welt` (Nachtrag 2026-12-20) | A |
| Hex-Werte | `LadeBefund.darstellung.hausfarben()` (`HausfarbenLeser`) | Darstellung |
| `name_max` | dort, wo identitaet/003 ihn ablegt (Start: Stellschrauben) | B (laut identitaet/003) |
| KI-Vergleichsformen | Datenweg des Epics KI-Reederei; der Lader bringt `ki_name` einmal in `vergleichsform` und weist Daten außerhalb NFC ab (ADR-0011 Entscheidung 5) | B |

- Diese ADR legt den **Datenort** von `name_max` nicht fest; das Wertobjekt führt nur die Zahl. Ändert sich die Einordnung in identitaet/003, ändert sich nur die Herkunft im Host.
- Solange `ki_name` nicht existiert, übergibt der Host eine leere Liste. Das GDD nennt die Abhängigkeit weich: Ohne `ki_name` entfällt nur die Gleichheitsprüfung (Dependencies, Story 007). Weder der Erbauer noch das Blatt rechnen eine Vergleichsform selbst.

### 4. Der Host baut es einmal und reicht es an das Blatt

Der Host hat nach dem Laden den `LadeBefund` schon (`host.gd`). Er ruft `IdentitaetGruendungsdaten.bauen` einmal nach erfolgreichem Laden der Regeldaten und hält das Ergebnis bis zum Neuladen der Seite. Regeldaten, Stellschrauben und Darstellungsdaten ändern sich innerhalb einer Sitzung nicht, also gilt das Objekt für jedes Öffnen des Blatts in der Sitzung.

Der Host übergibt es beim Öffnen des Blatts (über den Einstieg oder den Weg „neue Welt“, Story 010 und 011) an das Gründungsblatt und an nichts sonst. Bei `verstoss_a` startet das Spiel nicht (ADR-0004 §5); ein Blatt gibt es dann nicht, und das Objekt wird nicht gebaut.

Der Kern, die Fachsysteme, der Nachweis, der Spielstand und die übrigen Darstellungsteile erhalten das Objekt nicht. Es geht nicht über den `LesesichtPort`, nicht über einen Snapshot und nicht in Zustand, Prüfsumme, Zwischenstand, Abdruck oder `regeldaten_version`.

### 5. Begrenzte Ausnahme von der Hex-Regel

Die Regel aus ADR-0007 (Implementation Guidelines) und ADR-0004 §4 bleibt für alle Darstellungsteile bestehen, mit genau einer Ausnahme:

> Das **Gründungsblatt** liest die Hex-Werte seiner Tupfen aus `IdentitaetGruendungsdaten.hausfarbe_hex`, in allen drei Fällen, in denen es öffnet. Jede andere Anzeige der Hausfarbe, auch die der eben gegründeten Reederei nach dem Abgleiten des Blatts, liest weiter nur `identitaet_lesen().hausfarbe_hex`.

Die Ausnahme hängt am Blatt, nicht am Zustand „ohne Welt“ (Constraints). Sie ist keine zweite Quelle der Hausfarbe: Beide Wege gehen über denselben `HausfarbenLeser` und dieselbe Minze-Konstante des Moduls `identitaet`.

**Architektonische Einordnung.** Der Fall folgt dem Muster, das ADR-0013 (beim Entwurf Proposed, seit 2026-12-19 Accepted) für Klasse-B-Werte des Nachweises vorschlägt: Der Host übergibt der Darstellung beim Aufbau ein schmales, unveränderliches Wertobjekt aus geprüften Daten, keinen Zustand. Anders als ADR-0013 mischt dieses Objekt Klasse A, Klasse B und Darstellungsdaten, und es braucht eine ausdrückliche Ausnahme von einer Accepted-Regel. Diese ADR gibt das Muster deshalb für ihren Fall selbst frei, unabhängig davon, ob ADR-0013 angenommen wird. Die Schichtregel in `architecture.md` („Presentation liest nur Lesesichten (Snapshots) und den Ereignisstrom“) meint den Spielzustand; die Palette des Blatts ist kein Zustand einer Welt, sondern eine Konstante der Sitzung.

### Architecture Diagram

```
 regeldaten.json ─┐  stellschrauben ─┐  hausfarben.json ─┐   (Host liest die Texte)
                  ▼                  ▼                   ▼
                              src/welt/lader.gd ──▶ LadeBefund
                                                     ├─ identitaet_regeldaten (A: IdentitaetRegeldaten.hausfarben, .spieler_heimathafen)
                                                     ├─ regeln.welt (A: WeltLeser, name_key des Hafens)
                                                     ├─ stellschrauben (B: name_max; ki_name in Vergleichsform, sobald vorhanden)
                                                     └─ darstellung.hausfarben() ──▶ HausfarbenLeser ──▶ Kern ──▶ nur identitaet (unverändert)
                                                              │
                                     Host (einmal nach dem Laden)
                                                              ▼
                     IdentitaetGruendungsdaten.bauen(...)   (src/systeme/identitaet/, statisch, ohne Kern)
                       Schlüssel → hex, "" → Minze (Konstante des Moduls), name_key oder leer
                                                              │
                                                              ▼
                                         IdentitaetGruendungsdaten (unveränderlich)
                                                              │  beim Öffnen des Blatts
                                                              ▼
                                         Gründungsblatt (Zustand Story 008, Szene Story 009)
                                                              │  Bestätigung
                                                              ▼
                               Host.gruendung_bestaetigen(name_normalisiert, schluessel, heimathafen)

 Kern, Fachsysteme, Spielstand, andere Darstellungsteile: erhalten das Objekt nicht.
 LesesichtPort, Snapshot, Zustand, Prüfsumme: unberührt.
 Alle anderen Anzeigen der Hausfarbe: weiter nur identitaet_lesen().hausfarbe_hex.
```

### Key Interfaces

```gdscript
# src/systeme/identitaet/identitaet_gruendungsdaten.gd (neu)
## Geprüfte Daten des Gründungsblatts (ADR-0014): Palette mit fertigen Hex-Werten, name_max,
## KI-Vergleichsformen, Heimathafen. Unveränderlich; nur das Gründungsblatt erhält es.
class_name IdentitaetGruendungsdaten extends RefCounted

## Baut das Objekt aus geprüften Daten. Rein, ohne Kern und ohne Datei-I/O.
## [param ki_vergleichsformen] ist schon in Vergleichsform (ADR-0011 Entscheidung 5); leer zulässig.
## Nachtrag 2026-12-20: regeldaten = LadeBefund.identitaet_regeldaten, welt = LadeBefund.regeln.welt.
static func bauen(regeldaten: IdentitaetRegeldaten, welt: WeltLeser, hausfarben: HausfarbenLeser,
		name_max: int, ki_vergleichsformen: PackedStringArray) -> IdentitaetGruendungsdaten

## Schlüsselliste `hausfarben` in Reihenfolge der Tupfen (Kopie).
func hausfarben_schluessel() -> Array[StringName]
## Vorausgewählter Tupfen (`minze`, GDD Regel 2); dieselbe Konstante des Moduls wie der Rückfall.
func vorwahl_schluessel() -> StringName
## Hex-Wert des Schlüssels mit Rückfall Minze; Minze auch für einen Schlüssel außerhalb der Liste.
func hausfarbe_hex(schluessel: StringName) -> String
## Höchstlänge des Namens.
func name_max() -> int
## KI-Namen in Vergleichsform (Kopie); leer, solange `ki_name` fehlt.
func ki_vergleichsformen() -> PackedStringArray
## `spieler_heimathafen` für `Host.gruendung_bestaetigen`.
func heimathafen() -> int
## `name_key` des Heimathafens; leer, wenn der Hafen in den Weltdaten fehlt (Anzeige „—“).
func heimathafen_name_key() -> StringName
```

Die genaue Signatur des Blatts legen die Stories 008 bis 010 fest. Verbindlich ist: Das Blatt erhält dieses Objekt per Injektion, und es erhält weder `HausfarbenLeser` noch `Darstellung` noch `LadeBefund`. Das in Story 008 vorgesehene `GruendungsblattDaten` wird durch `IdentitaetGruendungsdaten` ersetzt oder führt es nur als Feld neben dem Fall „mit oder ohne Abbrechen“.

### Implementation Guidelines

- Das Gründungsblatt **muss** die Hex-Werte, die Schlüsselliste, `name_max`, die KI-Vergleichsformen und den Heimathafen nur aus `IdentitaetGruendungsdaten` lesen, das der Host übergibt.
- Kein anderer Darstellungsteil **darf** `IdentitaetGruendungsdaten` halten. Außerhalb des Gründungsblatts gilt unverändert: Hausfarbe nur über `identitaet_lesen().hausfarbe_hex`.
- Die Darstellung **darf nie** `HausfarbenLeser`, `Darstellung` oder `LadeBefund` halten und **darf nie** selbst einen Schlüssel in Hex umrechnen oder Minze als Rückfall für einen Tupfen einsetzen; das tut nur `IdentitaetGruendungsdaten.bauen`.
- Der Kern, die Fachsysteme und der Spielstand **dürfen** `IdentitaetGruendungsdaten` **nie** halten; der Kern **darf** `bauen` **nie** rufen. Die Werte **dürfen nie** in eine Lesesicht, einen Snapshot, den Zustand oder eine Prüfsumme eingehen.
- Weder der Erbauer noch das Blatt **dürfen** eine Vergleichsform der KI-Namen rechnen; sie kommt fertig aus dem Laden (ADR-0011 Entscheidung 5).
- Das Blatt **muss** `heimathafen()` unverändert an `Host.gruendung_bestaetigen` geben und **darf nie** den Heimathafen aus einer Lesesicht der alten Welt nehmen.
- Tests **müssen** das Objekt über `bauen` aus Fixtures (`RI-Daten`) oder über eine Factory bauen (Testing Standards); `#40D0B0`, `#B884F0` und 24 sind dort Grenzwerte der Akzeptanzkriterien.

## Alternatives Considered

### Alternative 1: ADR-0013 zu einem allgemeinen Muster erweitern

- **Description**: ADR-0013 erhält eine allgemeine Entscheidung „Host übergibt der Darstellung geprüfte Wertobjekte“, mit `NachweisSchliesszeiten` und den Daten des Gründungsblatts als zwei Fällen.
- **Pros**: Das Muster stünde an einer Stelle; eine ADR weniger.
- **Cons**: ADR-0013 schließt eine Lücke, ohne eine Accepted-Regel zu brechen; dieser Fall braucht eine Ausnahme von ADR-0007 und ADR-0004 §4 und mischt drei Datenklassen. In einer ADR gebündelt, hinge die Annahme von einstieg/009 an der Hausfarben-Frage und umgekehrt. Die Gegenmaßnahmen (getrennter Rückfall je Gruppe im Lader dort, Minze-Konstante und Erbauer in `identitaet` hier) haben nichts gemeinsam außer dem Übergabeweg.
- **Rejection Reason**: Koppelt zwei unabhängige Freigaben und verwässert den klaren Schnitt von ADR-0013. Das gemeinsame Muster ist in Entscheidung 5 als Einordnung benannt.

### Alternative 2: Vorschau-Lesesicht von `identitaet` vor der Welt

- **Description**: `identitaet_lesen()` (oder eine zweite Lesesicht) liefert auch ohne Welt die Palette, `name_max` und die KI-Vergleichsformen.
- **Pros**: Passt wörtlich zur Regel „nur über `identitaet_lesen()`“; keine Ausnahme.
- **Cons**: Der Kern steht bis `welt_angelegt` in Laden und nach `gescheitert` mit leeren Lesesichten bis zum Neuladen (ADR-0001 Entscheidung 7, ADR-0002 §16); eine Lesesicht vor der Welt widerspricht dem. Eine Liste aller Hex-Werte beschreibt keinen Stand (ADR-0005 §3: Lesesicht gilt je Snapshot). `identitaet` müsste Klasse-B-Werte und KI-Namen halten, mit denen es nie rechnet, und jeder Fork trüge sie mit. Im Fall „neue Welt“ aus einer bestehenden Welt mischte die Lesesicht alte Welt und Angebot für die neue.
- **Rejection Reason**: Zieht Konfiguration durch den Kern und vermischt Zustand mit Konstanten; dasselbe Argument wie ADR-0013, Alternative 1.

### Alternative 3: Der Host reicht `HausfarbenLeser` (oder `Darstellung`) und die Einzelwerte an das Blatt

- **Description**: Der Host gibt dem Blatt den `HausfarbenLeser`, die Schlüsselliste, `name_max` und den Heimathafen einzeln; das Blatt fragt `hex` selbst ab und setzt Minze bei `""`.
- **Pros**: Kein neues Wertobjekt; Story 008 kann die Teile direkt nehmen.
- **Cons**: Die Darstellung rechnete selbst Schlüssel in Hex um und hielte eine zweite Minze-Konstante; das bricht ADR-0007 („darf nie selbst Schlüssel in Hex umrechnen“) und ADR-0004 §4 (Rückfall gehört `identitaet`). Der Leser wäre in der Darstellung, wo jeder weitere Knoten ihn nehmen könnte; der Grundsatz „schmaler Leser“ gilt dann nicht mehr. Fünf Einzeleingaben statt einer machen Tests und Host-Verdrahtung breiter.
- **Rejection Reason**: Verteilt die Regel zur Hausfarbe auf zwei Schichten.

### Alternative 4: Der Host baut das Wertobjekt aus Rohdaten selbst

- **Description**: Wie die gewählte Lösung, aber `host.gd` stellt Schlüsselliste, Hex und Rückfall zusammen.
- **Pros**: Keine Funktion im Modul `identitaet`.
- **Cons**: Der Host bräuchte die Minze-Konstante und die Ableitung des Heimathafen-Namens als Kopie; der Host ist Verdrahtung, keine Fachregel. Ohne Host ließe sich der Bau nicht testen.
- **Rejection Reason**: Zweite Quelle der Fachregel; schlechter testbar.

## Consequences

### Positive

- Story-010 kann nach der Annahme gegen ein injiziertes Objekt implementiert werden; Story 008 bleibt wie geplant headless.
- Eine Quelle für Schlüsselliste, Hex und Rückfall Minze: Lesesicht und Blatt zeigen für denselben Schlüssel denselben Wert.
- Alle drei Fälle des Blatts (leer, neue Welt aus bestehender Welt, neue Welt nach gescheitertem Laden) haben denselben Weg.
- Kern, Lesesichten und Snapshots bleiben frei von Konfiguration; ADR-0005 §3 und ADR-0007 §1 gelten unverändert.
- `ki_name` kann später ohne neue Entscheidung angeschlossen werden: nur die Eingabe des Hosts ändert sich.

### Negative

- Zwei Accepted-ADRs (0004, 0007) und das Control Manifest brauchen eine Ausnahme im Wortlaut (Folge-Änderungen). Jede Ausnahme von „nur über die Lesesicht“ ist eine Stelle, an der ein späterer Darstellungsteil sich auf sie berufen kann; V5 prüft das.
- Das Modul `identitaet` erhält einen zweiten öffentlichen Typ für die Darstellung neben der Lesesicht.
- Der Host hat eine Verdrahtung mehr.

### Neutral

- Die Formeln der Namensprüfung bleiben in `namensregeln.gd` (Story 007); das Wertobjekt liefert nur deren Eingaben.

## Risks

- **Ein anderer Darstellungsteil liest Hex aus dem Wertobjekt** (etwa ein Kopf, der die Farbe vor der Lesesicht zeigen will). *Gegenmaßnahme:* Implementation Guidelines; Scan in V5.
- **Der Rückfall weicht zwischen Lesesicht und Blatt ab**, wenn eine Seite eine eigene Konstante führt. *Gegenmaßnahme:* Beide nutzen die Konstante des Moduls; V3 prüft gleiche Werte für denselben Schlüssel.
- **Die Einordnung von `name_max` ändert sich** (identitaet/003 ist eine eigene Entscheidung zur Prüfung). *Gegenmaßnahme:* Das Wertobjekt führt nur `int`; die Herkunft steht nur im Host.
- **Fehlender Hex-Eintrag zeigt zwei Minze-Tupfen.** Folge des Rückfalls nach ADR-0004 §4; der Fehler steht im Protokoll der Stufe 6 (identitaet/003 AC-2). Akzeptiert, weil der Fall ein Datenfehler ist und Farbname und Häkchen die Wahl weiter eindeutig machen (GDD Visual/Audio).

## GDD Requirements Addressed

| GDD System | Requirement | How This ADR Addresses It |
|------------|-------------|--------------------------|
| `reederei-identitaet.md` | Regel 5, Visual/Audio „Tupfen“, AC-15: sieben Tupfen in Hausfarbe, Farbname | Entscheidungen 1, 2, 5: fertige Hex-Werte im Wertobjekt, Farbname über Textschlüssel |
| `reederei-identitaet.md` | Formulas `name_live`, `name_gueltig`: `name_max` und `ki_namen` als Eingabe; Regel 4 (Hinweis „So heißt schon eine andere Reederei.“) | Entscheidungen 1, 3: `name_max`, `ki_vergleichsformen` (TR-identitaet-006) |
| `reederei-identitaet.md` | Regel 6, AC-1 „Heimathafen-Text Hamburg“, AC-12 „—“ | Entscheidung 1: `heimathafen()` und `heimathafen_name_key()` |
| `reederei-identitaet.md` | Regel 7, TR-identitaet-007: Gründungsparameter an `gruendung_bestaetigen` | Entscheidung 4: Blatt gibt `heimathafen()` unverändert weiter |
| `reederei-identitaet.md` | AC-19 (Abbrechen in den Fällen „neue Welt“) | Entscheidung 5: Ausnahme gilt in allen drei Fällen des Blatts |
| `reederei-identitaet.md` | Edge Case „Schlüssel unbekannt“, Rückfall Minze | Entscheidung 2: Rückfall im Erbauer mit der Konstante des Moduls |

GDD sync: ein GDD geprüft (`reederei-identitaet.md`); keine Umbenennung, keine Regeländerung. Die Schlüssel heißen wie in GDD und Registry (`name_max`, `ki_name`, `spieler_heimathafen`, `hausfarben`).

## Performance Implications

- **CPU**: einmal je Sitzung sieben `hex`-Abfragen und ein Hafen-Nachschlag; danach nur Getter.
- **Memory**: ein Objekt mit sieben kurzen Strings, einer Liste der KI-Namen (MVP ein Eintrag) und drei Werten.
- **Load Time**: unter dem Messrauschen; alle Dateien werden ohnehin gelesen.
- **Network**: keine.

## Migration Plan

1. **Voraussetzungen (vorhanden als Ready):** identitaet/003 (Schlüsselliste, `hausfarben.json`, `name_max`), identitaet/004 (Minze-Konstante, Ableitung des Heimathafen-Namens).
2. **Erbauer und Wertobjekt:** `src/systeme/identitaet/identitaet_gruendungsdaten.gd` mit `bauen`; Unit-Test unter `tests/unit/identitaet/` aus `RI-Daten`. Kann Teil von story-010 sein oder eine kleine eigene Story davor.
3. **Story 008:** injiziert `IdentitaetGruendungsdaten` (oder führt es als Feld) statt eigener Daten-Klasse.
4. **Story 010:** Host baut das Objekt nach dem Laden und übergibt es beim Öffnen des Blatts.
5. **KI-Reederei:** Sobald `ki_name` mit Vergleichsform aus dem Laden kommt, übergibt der Host diese Liste statt der leeren.

## Validation Criteria

- **V1** `bauen` mit `RI-Daten` und einem `HausfarbenLeser` aus Fixture: `hausfarben_schluessel()` = [minze, blattgruen, himmel, kornblume, violett, orchidee, rose]; `vorwahl_schluessel()` = `minze`; `hausfarbe_hex(&"violett")` = `#B884F0`; `name_max()` = 24; `heimathafen()` = 1; `heimathafen_name_key()` ist der Schlüssel von Hamburg.
- **V2** `bauen` mit leerem `HausfarbenLeser` (fehlende Datei): jeder Schlüssel liefert `#40D0B0`. Mit Weltdaten ohne Hafen 1: `heimathafen_name_key()` leer, `heimathafen()` = 1.
- **V3** Für denselben Schlüssel und denselben Leser liefern `IdentitaetGruendungsdaten.hausfarbe_hex` und `identitaet_lesen().hausfarbe_hex` denselben Wert, auch im Rückfall.
- **V4** Story 008 AC-1 bis AC-3 laufen gegen ein über `bauen` erzeugtes Objekt ohne Host und ohne Datei; mit leerer Liste der KI-Vergleichsformen ist „südkreuz“ gültig.
- **V5** Scan: `IdentitaetGruendungsdaten` kommt nur in `src/systeme/identitaet/`, `src/host/` und `src/anzeige/identitaet/` (Gründungsblatt) vor; `HausfarbenLeser` und `LadeBefund` kommen in `src/anzeige/` nicht vor; kein Literal `#40D0B0` und kein Literal `minze` als Vorwahl in `src/anzeige/identitaet/`; kein `preload` oder `load` eines Pfads unter `src/systeme/` in `src/anzeige/`; `IdentitaetGruendungsdaten` kommt in `src/kern/` nicht vor.
- **V6** Story 010 AC-2: Die Bestätigung ruft `gruendung_bestaetigen` mit dem Heimathafen aus dem Wertobjekt, auch im Fall „neue Welt“ aus einer Welt mit anderem `heimathafen` im Zustand.

Die Entscheidung war richtig, wenn story-010 schließt ohne neue offene Frage zum Datenweg, der Anschluss von `ki_name` später nur die Eingabe des Hosts ändert, und keine weitere Ausnahme von „Hausfarbe nur über `identitaet_lesen()`“ nötig wird.

## Related

- ADR-0004 §1, §4: Datenklassen, `HausfarbenLeser`, Rückfall Minze in `identitaet`; diese ADR fügt eine begrenzte Ausnahme hinzu.
- ADR-0007, Implementation Guidelines: Hex nur über die Lesesicht; Gründung nur über `gruendung_bestaetigen`.
- ADR-0011 Entscheidung 5: Vergleichsform der KI-Namen beim Laden.
- ADR-0013 (Accepted 2026-12-19): dasselbe Übergabemuster für Klasse-B-Werte des Nachweises; keine Abhängigkeit.
- `design/gdd/reederei-identitaet.md` Regeln 2 bis 7, Formulas, Edge Cases, AC-1, AC-12, AC-15, AC-19.
- `production/epics/identitaet/story-003`, `-004`, `-007`, `-008`, `-010`.

### Folge-Änderungen an anderen Dokumenten (nicht hier geändert; erst nach der Annahme, je mit Freigabe des Nutzers)

| Dokument | Stelle | Änderung |
|---|---|---|
| ADR-0007 | Implementation Guidelines, Regel zur Hausfarbe | Zusatz: „Ausnahme: Das Gründungsblatt liest die Hex-Werte seiner Tupfen aus `IdentitaetGruendungsdaten` (ADR-0014).“ |
| ADR-0004 | §4, letzter Satz („alle anderen Darstellungsknoten …“); Diagramm | Satz um dieselbe Ausnahme ergänzen; Diagramm: „HausfarbenLeser ─▶ Host ─▶ `IdentitaetGruendungsdaten.bauen` ─▶ nur Gründungsblatt (ADR-0014)“ |
| ADR-0004 | Implementation Guidelines, „nur das System `identitaet` **darf** ihn nutzen“; §4 „Der Kern reicht ihn nur an das System `identitaet` weiter“ | Klarstellung: Außerhalb des Kerns gibt der Host den Leser zusätzlich an `IdentitaetGruendungsdaten.bauen` (Modul `identitaet`, statisch, ADR-0014); kein anderer Empfänger |
| `docs/architecture/control-manifest.md` | Presentation, Zeile 463 (Hausfarbe nur über `identitaet_lesen()`) | Ausnahme für das Gründungsblatt; neue Regeln aus den Implementation Guidelines dieser ADR (kein `HausfarbenLeser`/`LadeBefund` in der Darstellung, kein Rückfall Minze im Blatt, kein anderer Halter); Core: `identitaet` stellt `IdentitaetGruendungsdaten.bauen` bereit, der Kern ruft es nie; neue `Manifest Version` |
| `docs/architecture/architecture.md` | Schichtregel „Presentation liest nur Lesesichten (Snapshots) und den Ereignisstrom“ | Zusatz: Spielzustand nur so; geprüfte, unveränderliche Wertobjekte übergibt der Host beim Aufbau (ADR-0013, ADR-0014) |
| `docs/architecture/tr-registry.yaml` | TR-identitaet-007 | Verweis auf ADR-0014 als Datenweg der Gründungsparameter |
| `production/epics/identitaet/story-008-gruendungsblatt-zustand.md` | Implementation Notes (offener Punkt), Files | offener Punkt erledigt durch ADR-0014; Eingabe `IdentitaetGruendungsdaten` statt eigener `GruendungsblattDaten`-Klasse oder als deren Feld |
| `production/epics/identitaet/story-010-gruendungsblatt-an-host-und-einstieg.md` | Status, ADR Governing Implementation, Control Manifest Rules, Implementation Notes, Files, Dependencies | Status nur über `/architecture-decision accept ADR-0014`; siehe Bericht |
