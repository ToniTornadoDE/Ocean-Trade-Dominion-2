# ADR-0004: Regeldaten, Weltdaten und Datenformat

## Status

Accepted (2026-12-11)

> **Freigabe:** Der Nutzer hat am 2026-12-11 alle acht ADRs der ersten Runde gemeinsam freigegeben (gemeinsam wegen der gegenseitigen Typabhängigkeiten, Architektur-Review 2026-12-11, Befund I7). Vorher wurden die blockierenden Befunde I1 bis I5 und R1 behoben (Commits 24e22d57 und 10790f2c).
>
> Das Startbudget der Regeldaten-Prüfung ist vorläufig und wird gemessen; die Messung ist keine Bedingung dieser Freigabe.
>
> **Wer den Status ändern darf:** der Nutzer, oder `technical-director` auf ausdrückliche Bestätigung des Nutzers. Kein anderer Agent und kein Skill allein.

## Date

2026-11-23

## Last Verified

2026-11-23

## Last Updated

2026-12-22 — Nachtrag 2026-12-22, freigegeben vom Nutzer: Küstenlinien kommen als `assets/data/darstellung/kuesten.json` in den Export; die Karte liest sie über `Darstellung.kuesten()`. Betroffen: Abschnitt 1 (Dateitabelle, Nachtrag zu `kuesten.json`). Korrigiert den Nachtrag vom 2026-12-13, nach dem `kuesten.json` nur im Quellordner lag (Anlass: Karte story-016). Status bleibt Accepted.

2026-12-19 — Nachtrag zu Abschnitt 5 und Implementation Guidelines: Klasse-B-Dateien werden je Gruppe angenommen oder abgelehnt, so wie der Lader es umsetzt; Invarianten nur innerhalb einer Gruppe oder gegen Klasse A. Status bleibt Accepted; Nachtrag und die Verweise auf ADR-0013/0014 in ADR-0004, ADR-0005 und ADR-0007 vom Nutzer freigegeben am 2026-12-19.

2026-12-19 — Verweise auf ADR-0013 und ADR-0014 (beide Accepted am 2026-12-19) in Abschnitt 4, Abschnitt 5, Diagramm und Implementation Guidelines angehängt. Die Entscheidungen dieser ADR sind nicht umgeschrieben; die Ausnahmen und Erweiterungen stehen in den beiden neuen ADRs. Status bleibt Accepted.

2026-12-13 — Nachtrag zu Abschnitt 1 (Dateitabelle): Format von `hausfarben.json` nach `src/welt/hausfarben_leser.gd` (weltdaten/story-013), geprüft gegen Abschnitt 4 (Ausnahme Hausfarben) und Abschnitt 5 Stufe 6. Status bleibt Accepted; Nachtrag vom Nutzer freigegeben am 2026-12-13.

2026-12-13 — Nachtrag zu Abschnitt 1 (Dateitabelle): Format von `weltkarte.json` nach `src/welt/darstellung.gd` (weltdaten/story-012), geprüft gegen Weltdaten GDD Regel 11, Formeln (Kartenlänge) und Edge Cases. Status bleibt Accepted; Nachtrag vom Nutzer freigegeben am 2026-12-13.

2026-12-13 — Nachtrag zu Abschnitt 1 (Dateitabelle): Formate von `abdruecke.json` und `kennungen.json` nach `tools/weltdaten/versionspeicher.gd` (weltdaten/story-021). Status bleibt Accepted; Nachtrag vom Nutzer freigegeben am 2026-12-13.

2026-12-13 — Nachtrag V2 (Sprint 4): Mantel von `regeldaten.json` mit `regeldaten_version` im Bündel und `abdruck` im Abschnitt, Listenschlüssel des Abschnitts `welt`, Normalisierung und Sortierregel des Abdrucks (nur Listen aus lauter Tabellen werden sortiert, Fix aus Commit 3b96e075), Schnittstellen von `Regeldaten`, `WeltLeser`, `Abdruck` und `AbdruckHelfer` nach dem Stand von Code und Tests (weltdaten/story-002, -003, -007). Betroffen: Abschnitt 1 (neuer Unterabschnitt „Aufbau von `regeldaten.json`“), Abschnitt 3, Key Interfaces. Offen: `WeltSchema` und Fixture `M` führen `regeldaten_version` noch im Abschnitt; Angleichung mit dem Lader (weltdaten/story-008). Status bleibt Accepted; Nachtrag vom Nutzer freigegeben am 2026-12-13.

2026-12-13 — Nachtrag, freigegeben vom Nutzer am 2026-12-14: Formate von `kuesten.json` und `regeldaten_quelle.json` nach `tools/weltdaten/werkzeug_lauf.gd` (weltdaten/story-022); Küstenlinien in eigener Datei statt `weltkarte.json`. Status bleibt Accepted.

2026-12-12 — Bereinigung nach dem Control Manifest: Regel für Bruchwerte (Tausendstel, Endung `_milli`) in Abschnitt 2, Anlass `rumpf_fps` (ADR-0007 Abschnitt 5). Keine Änderung an Grammatik oder Parser. Status bleibt Accepted.

2026-12-11 — Quelle von `hausfarbe_hex` für `identitaet_lesen()` entschieden (Architektur-Review 2026-12-10, Z.95; ADR-0005 offene Frage 3): Abschnitte 1, 4 und 5, Diagramm, Key Interfaces, Implementation Guidelines, Validation Criteria, GDD Requirements Addressed, Related. Status bleibt Proposed.

## Decision Makers

technical-director (Agent, Entwurf); Nutzer entscheidet über Accepted.

## Summary

Regeldaten (Klasse A), Stellschrauben (Klasse B) und Darstellungsdaten brauchen ein Format, das Ganzzahlen verlustfrei liest, einen prüfbaren Fingerabdruck und eine Ladeprüfung, die Klasse A und B gemeinsam prüft; Godots JSON liest jede Zahl als Float und scheidet deshalb als Zahlenträger aus. Entschieden wird JSON als Container, in dem jede Zahl als Text-String steht und ein eigener Ganzzahl-Parser sie liest, ein SHA-256-Abdruck je Regeldaten-Abschnitt über eine kanonische, sortierte Kodierung, unveränderliche Leser mit `hat_kennung`, eine feste Prüfreihenfolge über A, B-Vorgaben und B-Datei und ein Bauwerkzeug in headless GDScript.

## Engine Compatibility

| Field | Value |
|-------|-------|
| **Engine** | Godot 4.7.2 (`.godot-sdk/`, Web-Export) |
| **Domain** | Core (Daten, Laden) |
| **Layer** | Foundation |
| **Knowledge Risk** | HIGH für das JSON-Verhalten (in Spike 1 belegt, in der Engine-Referenz nicht dokumentiert); MEDIUM für den Rest |
| **References Consulted** | `docs/engine-reference/godot/VERSION.md`, `docs/engine-reference/godot/breaking-changes.md`, `docs/engine-reference/godot/current-best-practices.md`, `docs/engine-reference/godot/modules/web-export.md`, `prototypes/simulationskern-spike-2026-11-09/SPIKE-NOTE.md` (L32: JSON liest Zahlen als Float; L34: SHA-256 mit `HashingContext` im Web) |
| **Post-Cutoff APIs Used** | `@abstract` (4.5) für die Leser-Schnittstelle; typisierte Rückgaben bei Überschreibungen mit explizitem `return` (4.7). `JSON`, `FileAccess` und `HashingContext` sind älter. |
| **Verification Required** | (1) `JSON.parse` in 4.7.2 liefert JSON-Strings unverändert als `String` und unterscheidet sie per `typeof` von Zahlen. (2) `HashingContext` SHA-256 liefert im Web, in Chromium und headless denselben Abdruck für dieselben Bytes (Spike 1 belegt die Funktion, nicht den Abgleich mit dem Bauwerkzeug). (3) Die Dateien unter `assets/data/` landen ohne Import-Umwandlung im Export (Exportfilter für `*.json`). |

> **Note**: Knowledge Risk ist HIGH. Bei einem Engine-Upgrade ist das JSON-Verhalten neu zu prüfen; bei Abweichung wird diese ADR Superseded und neu geschrieben.

## ADR Dependencies

| Field | Value |
|-------|-------|
| **Depends On** | ADR-0001 (Simulationskern: Klasse-A-/B-Begriff, Konstruktor `Kern._init(..., regeln: Regeldaten)`, Invariante der Nachweis-Kontingente; Datei `docs/architecture/adr-0001-simulationskern.md`, Proposed) |
| **Enables** | ADR-0002 (Ladereihenfolge Schritt 1, `hat_kennung` in Migrationen), ADR-0005 (Regeldaten-Abschnitt je Fachsystem, Prüfhaken), ADR-0006 (Verhalten bei Regeldaten-Wechsel), ADR-0008 (Fixtures `M`, `K`, `D`, `U`, Bauwerkzeug-Tests) |
| **Blocks** | Epic Weltdaten; jedes Fachsystem, das Regeldaten liest; das Bauwerkzeug |
| **Ordering Note** | Diese ADR hängt nicht von ADR-0002 ab; so entsteht kein Kreis. Der kanonische Wertbaum-Kodierer (`src/gemeinsam/wertbaum/`) wird hier genutzt und in ADR-0002 beschrieben; er ist ein eigenes Modul ohne Abhängigkeiten. |

## Context

### Problem Statement

Alle Fachsysteme lesen Regeln aus Daten statt aus Code (Coding Standards, Architekturprinzip 5). Regeldaten bestimmen Zustand und Prüfsumme; jede Abweichung zwischen Geräten bricht den Determinismus. Godots JSON liest jede Zahl als Float: `9007199254740993` wird `9007199254740992.0` (Spike 1). Weltdaten Regel 6 verlangt, dass 65.0 als 65 gilt und 65.5 ungültig ist, und lässt offen, wie das Format das unterscheidet (Weltdaten Open Questions). Format, Ladeweg, Abdruck-Verfahren und Bauwerkzeug sind vor dem Gate Technical Setup zu entscheiden (Weltdaten Open Questions).

Dazu kommt ein Querproblem (Widerspruch W9 in `tr-baseline-vorlaeufig.md`): Mehrere Invarianten verbinden Werte der Klasse A mit Werten der Klasse B. Eine Änderung der Klasse-B-Datei kann so eine Invariante brechen, ohne dass die Regeldaten-Version steigt.

### Current State

Es gibt keine Datendateien und keinen Lader. Weltdaten legt Inhalt, Felder, Wertebereiche und die Prüfreihenfolge `abdruck` … `distanz_tabelle` fest. Der Kern legt fest, welche Werte Klasse A und welche Klasse B sind (Simulationskern, Tuning Knobs). Spike 1 hat SHA-256 über `HashingContext` im Web erfolgreich laufen lassen.

### Constraints

- Kein Fließkomma in Regeldaten und Zustand (Kern Regel 7, Weltdaten Regel 6).
- Regeldaten werden mit dem Build ausgeliefert; alte Regeldaten liegen nie bei (Kern Edge Cases „andere Regeldaten“).
- Die Prüfung läuft beim Start im Hauptthread und zählt zur Startzeit (Weltdaten, TR-weltdaten-011). `project.yaml`: `load_cached_ms` 1000.
- Wachstum auf 25 Häfen und 300 Distanzen ist vorgesehen (Weltdaten Edge Cases).
- Das Bauwerkzeug läuft offline; Toleranzband, Dreiecksregel, Land, Knick und Hafenabstand werden nie auf dem Gerät geprüft (Weltdaten Regel 12).

### Requirements

- Ganzzahlen bis int64 ohne Verlust lesen; 65.0 gilt als 65, 65.5 ist `nicht_ganzzahlig`; nie runden, nie klemmen.
- Regeldaten, Klasse-B-Stellschrauben und Darstellungsdaten getrennt; Darstellungsdaten außerhalb von Abdruck, Version und Prüfsumme.
- Abdruck je `regeldaten_version`; der Build bricht ab, wenn sich der Inhalt bei gleicher Version ändert; der Lader prüft denselben Abdruck; Reihenfolge in der Datei ist bedeutungslos.
- Feste Prüfreihenfolge; ein Verstoß der Klasse A erzeugt kein Regeldaten-Objekt, und das Spiel startet nicht.
- Unveränderliche Leser; `hat_kennung(art, id)` für alle Fachsysteme.
- Gemeinsame Prüfung von Klasse A und B mit festgelegter Folge bei Verstoß.

## Decision

### 1. Drei Datenklassen in getrennten Dateien

| Datei | Klasse | Inhalt | Version und Abdruck | In der Prüfsumme |
|---|---|---|---|---|
| `assets/data/regeldaten/regeldaten.json` | A | Regeldaten aller Systeme, ein Abschnitt je System: `welt`, `kern`, `liniennetz`, `fracht`, `schiffe`, `engpass`, `wirtschaft`, `ereignisse`, `ki`, `investitionen` und weitere | eine `regeldaten_version` für das Bündel; ein Abdruck je Abschnitt | ja, über den Zustand |
| `assets/data/stellschrauben/vorgaben.json` | B | Vorgaben aller Klasse-B-Werte; vom Build gegen Klasse A geprüft | keine | nein |
| `assets/data/stellschrauben/stellschrauben.json` | B | aktive Klasse-B-Werte; dieselben Schlüssel wie die Vorgaben | keine | nein |
| `assets/data/darstellung/weltkarte.json` | Darstellung | Hafenlagen, Namensseite, Bögen | keine | nein |
| `assets/data/darstellung/kuesten.json` | Darstellung | Küstenlinien (Umrisse der Landmassen); Nachtrag 2026-12-22 | keine | nein |
| `assets/data/darstellung/hausfarben.json` | Darstellung | Hex-Wert je Hausfarben-Schlüssel nach der Art Bible (Reederei-Identität Regel 5) | keine | nein |
| `assets/data/regeldaten/abdruecke.json` | Bauwerkzeug | Liste aus Version und Abdruck je Abschnitt für jede je gebaute Version | — | — |
| `assets/data/regeldaten/kennungen.json` | Bauwerkzeug | alle je vergebenen Kennungen je Art (Weltdaten Regel 4) | — | — |

(Nachtrag 2026-12-13, Review weltdaten/story-021) **Formate der beiden Bauwerkzeug-Dateien**, wie `tools/weltdaten/versionspeicher.gd` sie liest und schreibt:

- `abdruecke.json`: `{"versionen": [{"regeldaten_version": "<Ganzzahl als Text>", "abdruecke": {"<abschnitt>": "<64 Hex klein>"}}]}`. Versionen werden als Ganzzahl verglichen (`"1.0"` gleich `"1"`). Bei einer bekannten Version muss die Menge der Abschnitte gleich sein und jeder Abdruck gleich bleiben; ein geänderter, neuer oder fehlender Abschnitt bricht den Build ab. Eine neue Version wird angehängt, alte Einträge werden nie überschrieben. Ob eine Version kleiner als die bisher höchste abgelehnt wird, entscheidet weltdaten/story-022.
- `kennungen.json`: `{"kennungen": {"region"|"hafen"|"klasse": {"<id>": "aktiv"|"entfernt"}}}`. Verschwindet eine Kennung aus den Daten, wird sie `entfernt`; taucht eine entfernte Kennung wieder auf, bricht der Build ab (Weltdaten Regel 4). Doppelte oder nicht ganzzahlige Kennungen brechen ab. Distanzen haben keine Kennung und stehen nicht in der Datei.
- Eine fehlende Datei gilt als leer. Bei einem Fehler bleibt der alte Inhalt unverändert.

(Nachtrag 2026-12-13, Review weltdaten/story-012) **Format von `weltkarte.json`**, wie `Darstellung.aus_text(roh, welt)` in `src/welt/darstellung.gd` es liest. Küstenlinien liest eine spätere Story; `hausfarben.json` hat ein eigenes Format (Story 013).

- Aufbau: `{"haefen": [{"id", "karte_x", "karte_y", "namen_seite"}], "distanzen": [{"hafen_a", "hafen_b", "boegen": [{"a": P, "k": P, "b": P}]}]}` mit `P = {"x": "<Ganzzahl als Text>", "y": "<Ganzzahl als Text>"}`. Alle Zahlen sind Texte nach der Grammatik aus Abschnitt 2 und laufen über `Ganzzahl.lesen`; `namen_seite` ist `"land"` oder `"see"`.
- Bereiche in dp (GDD Formeln, Kartenlänge): Hafenlage und Endpunkte `a`, `b` mit x 0 bis 390 und y 0 bis 844, Kontrollpunkt `k` mit x −250 bis 650 und y −200 bis 1100.
- Ein Paar hat einen oder zwei Bögen (GDD Regel 11). Eine gerade Strecke ist ein Bogen mit `k` gleich `a`. Eine leere Liste, mehr als zwei Bögen, ein fehlendes oder doppeltes Paar, ein Paar ohne Eintrag und jeder Feld-, Typ- oder Bereichsfehler machen das Paar fehlerhaft: leere Bogenliste (Gerade), Paar in `darstellungsfehler()`, Protokolleintrag der Stufe 6 mit Art `darstellung_fehlerhaft`, Abschnitt `darstellung`, Feld `boegen` und Kennung `a:b`.
- Ein Hafen ohne gültigen oder mit doppeltem Eintrag hat keine Lage (`hat_lage` ist false) und bleibt in den Regeldaten; Protokollart `darstellung_fehlerhaft`, Feld `haefen`, Kennung `id`. Fehlt die Datei ganz oder ist sie kein JSON-Objekt, steht jedes Paar in `darstellungsfehler()`, und das Protokoll erhält einen Eintrag der Art `darstellung_fehlt`.
- Der Verbindungspunkt zweier Bögen ist `b` des ersten und `a` des zweiten Bogens. Dass beide gleich sind und der Knick höchstens `knick_max` beträgt, prüft das Bauwerkzeug (GDD Regel 11), nicht der Leser.
- Der Leser bekommt die Häfen und Paare aus `WeltLeser` (`haefen()`, `distanz_paare()`). Er liest nur und berührt weder Regeldaten noch Abdruck. Der Anschluss an `RegeldatenLader` und `LadeBefund.darstellung` folgt in einer späteren Story.

(Nachtrag 2026-12-13, Review weltdaten/story-013) **Format von `hausfarben.json`**, wie `HausfarbenLeser.aus_text(roh, protokoll)` in `src/welt/hausfarben_leser.gd` es liest; `Darstellung.aus_text(roh, welt, hausfarben_roh)` reicht den Text durch.

- Aufbau: `{"hausfarben": {"<schluessel>": "#RRGGBB"}}`. Der Wert ist `#` und genau sechs Hex-Ziffern, Groß- oder Kleinschreibung; der Leser ändert die Schreibweise nicht. Die Schlüsselliste bleibt Regeldaten des Systems `identitaet` (Abschnitt 4).
- Ein Eintrag mit anderem Wert oder Typ wird verworfen; `hex` liefert dafür `""`, die übrigen Einträge bleiben lesbar. Protokolleintrag der Stufe 6 mit Art `darstellung_fehlerhaft`, Abschnitt `darstellung`, Feld `hausfarben` und Kennung gleich dem Schlüssel.
- Ein leerer Text, kein JSON-Objekt oder ein fehlendes oder falsch geformtes `hausfarben` gilt als fehlende Datei: jeder Schlüssel liefert `""`, ein Protokolleintrag mit Art `darstellung_fehlt` und Kennung `hausfarben`. Nie blockierend.
- Das Protokoll der Hausfarben steht getrennt in `Darstellung.hausfarben_protokoll()` (Kopie); `Darstellung.protokoll()` der Karte bleibt unverändert. Der Anschluss an `RegeldatenLader` folgt mit dem Host.

(Nachtrag vom 2026-12-13, freigegeben vom Nutzer am 2026-12-14; Review weltdaten/story-022) **Formate der Quelldateien des Bauwerkzeugs `kuesten.json` und `regeldaten_quelle.json`**, wie `tools/weltdaten/werkzeug_lauf.gd` sie liest (`tools/weltdaten/README.md`). Beide liegen im Quellordner (Standard `assets/data/regeldaten/quelle`), nicht im Export. Weicht ab von der Dateitabelle: Küstenlinien stehen dort in `weltkarte.json`, das Werkzeug liest sie aus einer eigenen Datei `kuesten.json`.

- `kuesten.json`: `{"umrisse": [{"name": "<Landmasse>", "stuecke": [{"a": P, "k": P, "b": P}]}]}` mit `P = {"x": "<Ganzzahl als Text>", "y": "<Ganzzahl als Text>"}`. Jedes Stück ist ein Bézier-Bogen, das Ende eines Stücks ist der Anfang des nächsten. Eine leere Liste ist erlaubt. Ein Eintrag ohne Liste `stuecke` oder ein Punkt ohne ganzzahlige Texte bricht den Build ab; die Umrissprüfung selbst macht `Umriss.umriss_pruefen`.
- `regeldaten_quelle.json`: `{"regeldaten_version": "<Ganzzahl als Text>", "welt": {...}, "<weiteres System>": {...}}`. Jeder Abschnitt außer der Version muss ein Objekt sein und wird mit Abdruck in den Mantel von `regeldaten.json` gebaut. Der Abschnitt `welt` führt `haefen` und `regionen` und `schiffsklassen` (je mit `id` und Namensschlüssel) und `distanzen` (`hafen_a` kleiner als `hafen_b`, `distanz` als Text); fehlt eine dieser Listen oder der Abschnitt, bricht der Build ab.
- Entscheidung des Werkzeugs, die ADR-0004 offen ließ: Eine Version unter der höchsten in `abdruecke.json` gebauten ist ein Verstoß, sofern die Abdrücke nicht dem vorhandenen Stand entsprechen.

(Nachtrag 2026-12-22, freigegeben vom Nutzer; Anlass Karte story-016) **`kuesten.json` im Export und `Darstellung.kuesten()`.** Ersetzt den Satz „nicht im Export“ des Nachtrags vom 2026-12-13 für `kuesten.json`; `regeldaten_quelle.json` bleibt nur im Quellordner.

- Das Bauwerkzeug schreibt die geprüften Umrisse als `assets/data/darstellung/kuesten.json`, im selben atomaren Lauf wie die übrigen Ausgabedateien: Bei einem Verstoß schreibt es keine Datei. Das Format ist das der Quelldatei (oben). Die Datei ist Darstellung: keine Version, kein Abdruck, nicht in der Prüfsumme.
- `Darstellung.aus_text(roh, welt, hausfarben_roh, kuesten_roh)` nimmt den Text der Datei als weiteren, optionalen Parameter. `Darstellung.kuesten()` liefert die Umrisse als Kopie, jeder Umriss mit Namen und Bézier-Stücken in Karten-dp. Die Karte liest Küste und Land nur über diese Funktion, nie aus der Datei selbst.
- Fehlt die Datei, ist sie leer, kein JSON-Objekt oder ohne Liste `umrisse`, ist `kuesten()` leer, und ein Eintrag der Art `darstellung_fehlt`, Feld `kuesten`, kommt ins Protokoll der Stufe 6. Ein Umriss mit Feld-, Typ- oder Bereichsfehler entfällt allein, Art `darstellung_fehlerhaft`, Feld `kuesten`, Kennung gleich dem Namen. Nie blockierend: Die Karte zeichnet dann kein Land an dieser Stelle.
- Ob ein Umriss geschlossen und überschneidungsfrei ist, prüft das Bauwerkzeug (`Umriss.umriss_pruefen`), nicht der Leser.

Ob ein Wert Klasse A oder B ist, entscheidet allein die Definition des Kerns: Klasse A ändert Zustand oder Prüfsumme, Klasse B betrifft nur Rechenzeit, Speicher, Annahme oder Anzeige. Texte der Sprachfassungen liegen außerhalb dieser Dateien unter `assets/data/texte/`; ihr Format legt die spätere Lokalisierungs-ADR fest.

**Aufbau von `regeldaten.json` (Nachtrag 2026-12-13).** Festgelegt in weltdaten/story-003 (Entscheidungen 1 bis 3), übernommen von weltdaten/story-007; das Auspacken des Mantels setzt der Lader in weltdaten/story-008 um, bis dahin baut kein Code den Mantel.

- **Mantel:** Die Datei ist ein Bündel `{"regeldaten_version": "1", "welt": {...}, "kern": {...}, ...}`. Die `regeldaten_version` steht genau einmal, auf oberster Ebene des Bündels. Jeder Abschnitt ist eine Tabelle unter dem Schlüssel seines Systems.
- **Ort des Abdrucks:** Jeder Abschnitt trägt seinen Abdruck selbst, als Text unter dem Schlüssel `abdruck` auf oberster Ebene des Abschnitts, zum Beispiel `"welt": {"abdruck": "<64 Hex-Zeichen>", "regionen": [...], ...}`.
- **Listenschlüssel des Abschnitts `welt`:** `regionen`, `haefen`, `distanzen` und `schiffsklassen`. Die Felder eines Eintrags stehen in `WeltSchema.EINTRAEGE` (`src/welt/welt_schema.gd`) unter den Einträgen `region`, `hafen`, `distanz` und `schiffsklasse`.
- **Drei Namen für die Schiffsklasse sind Absicht:** Listenschlüssel `schiffsklassen`, Schema-Eintrag `schiffsklasse`, Art `&"klasse"` in `WeltLeser.hat_kennung` und `WeltLeser.feld`. Die Namen werden nicht vereinheitlicht, denn Datei, Tests und Aufrufer der Fachsysteme hängen an ihnen.
- **Abweichung im Code (erledigt 2026-12-13 durch weltdaten/story-008, Commit 2e9f34b9: `WeltSchema` führt `regeldaten_version` nicht mehr im Abschnitt `welt`; die Fixture `M` bleibt als „Abschnitt samt Kopf“, der Lader-Test packt sie in den Mantel):** `WeltSchema.EINTRAEGE[&"welt"]` führt `regeldaten_version` noch als Feld des Abschnitts, und die Fixture `M` (`tests/fixtures/weltdaten/welt_mini.gd`) legt `regeldaten_version` und `abdruck` neben die Listen, ohne Mantel. Der Mantel gilt. Die Fixture gilt als „Inhalt des Abschnitts samt Kopf“; `Abdruck.rechnen` ergibt für sie und für den Abschnitt aus dem Mantel denselben Wert (Abschnitt 3). Schema und Fixture werden mit dem Lader (weltdaten/story-008) angeglichen oder dort ausdrücklich als Abschnitt samt Kopf geführt.

### 2. Zahlenformat: JSON-Container, Zahlen als Text

Die Dateien sind JSON. Godot liest damit Struktur, Schlüssel und Texte. **Jeder Zahlenwert steht als JSON-String**, zum Beispiel `"distanz": "65"`. Ein eigener Ganzzahl-Parser liest ihn.

**Grammatik eines Zahlen-Strings:**

```
zahl := ["-"] ziffern ["." nullen]
ziffern := "0" | ziffer_1_9 { ziffer }
nullen := "0" { "0" }
```

- Erlaubt sind also `65`, `-3`, `0`, `65.0` und `65.000`. `65.0` ergibt die Ganzzahl 65.
- Nicht erlaubt sind `65.5`, `6.5e1`, `+65`, `065`, ` 65`, `65.` und der leere String. Jeder dieser Fälle ergibt `nicht_ganzzahlig`.
- `-0` ergibt 0.
- **Bruchwerte** (2026-12-12). Die Grammatik kennt keine Dezimalstellen. Ein Wert, den ein GDD als Bruch führt, steht in der Datei als Ganzzahl in Tausendsteln; der Schlüssel trägt die Endung `_milli`. Beispiel: `rumpf_fps` 1 Bild/s (Karte und Netzdarstellung, Tuning Knobs) steht als `"rumpf_fps_milli": "1000"`, sein Bereich 0,2 bis 2 als 200 bis 2 000. Der Leser rechnet nur ganzzahlig damit (ADR-0007 Abschnitt 5).
- Der Parser akkumuliert Ziffer für Ziffer in int64 und prüft vor jedem Schritt, ob `wert · 10 + ziffer` den Bereich −2^63 bis 2^63−1 verlässt. Ein Überlauf ergibt `bereich`. Der Parser nutzt kein `to_float`, kein `to_int` und keine Float-Zwischenwerte.
- Ein Feld, dessen Wert nach `typeof` kein `String` ist, also eine rohe JSON-Zahl, ein Wahrheitswert oder `null`, ergibt `nicht_ganzzahlig`. Das Bauwerkzeug schreibt nie rohe Zahlen; eine rohe Zahl in der Datei ist ein Defekt.

**Warum dieses Format.** Es erfüllt Weltdaten Regel 6 unmittelbar: „65.0 gilt als 65, 65.5 ungültig“ ist eine Regel der Grammatik und mit Weltdaten AC-14 prüfbar. Es nutzt den robusten JSON-Leser der Engine für alles außer Zahlen. Das Bauwerkzeug und jede andere Sprache können es schreiben. Der Parser ist klein, ohne Engine-Abhängigkeit und vollständig einheitentestbar.

### 3. Abdruck-Verfahren

- **Verfahren:** SHA-256 über `HashingContext`, Ausgabe als 64 Hex-Zeichen in Kleinbuchstaben.
- **Umfang:** ein Abdruck je Abschnitt der Regeldaten. Der Abdruck des Abschnitts `welt` deckt genau die Regeldaten der Weltdaten (Weltdaten Regel 14); die Abdrücke der anderen Abschnitte decken deren Regeldaten, zum Beispiel die Phasen im Abschnitt `kern`. `regeldaten_version` und die Abdrücke selbst zählen nicht dazu.
- **Eingabe:** die kanonische Kodierung des Abschnitts als Wertbaum nach Spielstand Regel 5, mit dem Kodierer aus `src/gemeinsam/wertbaum/`. Vorher wird normalisiert:
  - Ein Zahlen-String, der die Grammatik erfüllt und in int64 passt, wird zur Ganzzahl. So haben `"65"` und `"65.0"` denselben Abdruck.
  - Jeder andere Wert bleibt, wie er ist, als Text. So kann der Fixture-Helfer `mit_abdruck(roh)` auch ungültigen Inhalt wie `"65.5"` mit einem gültigen Abdruck versehen (Weltdaten AC-14 bis AC-18).
  - Listen von Einträgen werden nach der kanonischen Kodierung jedes Eintrags sortiert. Das braucht keine gültige Kennung und macht die Reihenfolge in der Datei bedeutungslos (Weltdaten AC-11, AC-13).
- **Normalisierung und Sortierregel im Einzelnen (Nachtrag 2026-12-13).** So setzen es `src/welt/abdruck.gd` und `tests/unit/weltdaten/weltdaten_abdruck_test.gd` um (weltdaten/story-003, Entscheidungen 2, 4 und 5):
  - **Ausgenommen:** Nur die Schlüssel `regeldaten_version` und `abdruck` *auf oberster Ebene des Abschnitts* zählen nicht. Ein gleichnamiger Schlüssel tiefer im Abschnitt zählt mit. Damit ergibt der Abschnitt aus dem Mantel denselben Abdruck wie die flache Fixture `M` (Test `test_abschnitt_aus_buendel_ergibt_denselben_abdruck`).
  - **Zahlen:** Ein Text (`String` oder `StringName`), den `Ganzzahl.lesen` annimmt, wird zur Ganzzahl. `"65"`, `"65.0"` und `"65.000"` haben daher denselben Abdruck; `"65.5"` bleibt Text und hat einen anderen.
  - **Defekte:** Fließkommazahl, Wahrheitswert und `null` werden zu einem Text mit Artmarke, `"<Art>Wert"` nach `type_string`. Eine rohe JSON-Zahl liest Godot 4.7 mit `JSON.parse_string` als Fließkommazahl (geprüft mit 4.7.2: `65` wird `float` 65.0). Sie wird also zu Text und hat einen anderen Abdruck als `"65"`; der Lader meldet sie in Stufe 2 als `nicht_ganzzahlig` (Abschnitt 2).
  - **Tiefe:** Inhalt ab der Tiefe `WertbaumKodierer.MAX_TIEFE` wird zum Text `"<zu_tief>"`. So wirft `rechnen` nie und liefert für jede Eingabe einen Abdruck.
  - **Schlüssel:** Tabellenschlüssel laufen über `str()` und werden Text.
  - **Sortierung:** Nur eine Liste, die vollständig aus Tabellen besteht (eine Liste von Einträgen), wird sortiert, in jeder Tiefe. Schlüssel ist die kanonische Kodierung jedes normalisierten Eintrags, verglichen Byte für Byte mit `WertbaumKodierer.bytes_kleiner`; bei gleichem Anfang steht der kürzere Eintrag zuerst. Jede andere Liste, etwa eine Werteliste wie `takt_stufen_s`, behält ihre Reihenfolge, denn die Reihenfolge kann Bedeutung tragen (Brennpunkte und Maßnahmen: „eine Stufe länger“ ist der vorige Eintrag). Das ist die Korrektur aus Commit 3b96e075; Beleg ist der Test `test_reihenfolge_einer_liste_aus_werten_aendert_den_abdruck`. Die Formulierung „Listen von Einträgen“ im Punkt darüber meint genau diese Listen aus lauter Tabellen.
  - **Ausgabe:** SHA-256 über die Bytes der kanonischen Kodierung, als 64 Hex-Zeichen in Kleinbuchstaben (`hex_encode`). Der leere Text `""` kommt nur bei einem Kodierfehler zurück, den die Regeln oben nicht zulassen.
  - **Fixture-Helfer:** `AbdruckHelfer.mit_abdruck(roh)` in `tests/fixtures/weltdaten/abdruck_helfer.gd` liefert eine tiefe Kopie mit gesetztem `abdruck` und lässt die Eingabe unverändert; `mit_abdruck_text(json)` ist die Textvariante für Lader-Tests.
- **Build:** Das Bauwerkzeug rechnet die Abdrücke. Ist für eine bestehende `regeldaten_version` in `abdruecke.json` ein anderer Abdruck eingetragen, bricht der Build ab.
- **Lader:** Der Lader rechnet dieselben Abdrücke mit demselben Code und vergleicht sie mit den Einträgen in `regeldaten.json`.

### 4. Unveränderliche Leser und `hat_kennung`

Der Lader liefert ein Objekt `Regeldaten` (RefCounted) mit je einem Leser je Abschnitt. Ein Leser gibt nur Ganzzahlen, `StringName` oder Kopien zurück; Listen gibt er als `PackedInt64Array` oder als neue Arrays aus. Eine Änderung an einer Rückgabe ändert den Katalog nicht (Weltdaten AC-19). Kein Leser hat einen Setter. Listen werden aufsteigend nach Kennung durchlaufen, Distanzen nach (`hafen_a`, `hafen_b`).

`Regeldaten.welt.hat_kennung(art: StringName, id: int) -> bool` beantwortet für `&"region"`, `&"hafen"` und `&"klasse"`, ob ein Eintrag existiert. Die Fachsysteme rufen sie in ihren Migrationen und bei der Prüfung von Kommandos (ADR-0002, Schritte 5 und 11).

Darstellungsdaten liest ein eigener Leser `Darstellung`. Er gehört nicht zu `Regeldaten` und wird nicht an den Kern übergeben.

**Ausnahme Hausfarben (2026-12-11).** Die Lesesicht `identitaet_lesen()` liefert `hausfarbe_hex` aus den Darstellungsdaten, auch mit dem Rückfall Minze (Reederei-Identität Regel 10, Edge Case „Schlüssel unbekannt“, AC-9, AC-10). Dafür erhält der Kern genau einen schmalen Leser `HausfarbenLeser`, nie den Leser `Darstellung`:

- `Darstellung.hausfarben()` gibt einen `HausfarbenLeser` zurück. Er hat nur `hex(schluessel: StringName) -> String` und liefert für einen unbekannten Schlüssel den leeren String. Er hat keinen Setter und gibt keinen Container heraus.
- Der Host übergibt ihn beim Aufbau des Kerns zusammen mit `Regeldaten`. Der Kern reicht ihn nur an das System `identitaet` weiter. Kein anderes Fachsystem hält ihn. Ein Fork der Prognose und ein Kontrollverlauf erhalten dieselbe unveränderliche Referenz.
- Die Schlüsselliste `hausfarben` bleibt Regeldaten (Klasse A, Abschnitt des Systems `identitaet`). Nur die Hex-Werte sind Darstellungsdaten.
- Den Rückfall Minze `#40D0B0` hält das System `identitaet` als eigene Konstante. Er greift, wenn der Schlüssel fehlt, der Eintrag ungültig ist oder die Datei fehlt.
- Der Hex-Wert entsteht nur beim Lesen. Er geht nie in Zustand, Prüfsumme, Zwischenstand, Abdruck oder `regeldaten_version` ein. Die KI-Reederei liest aus `identitaet_lesen()` nur `heimatregion` (ADR-0005 Abschnitt 7).

Die Karte und alle anderen Darstellungsknoten lesen die Hausfarbe nur über `identitaet_lesen()`, nie aus der Farbtabelle.

> **Nachtrag 2026-12-19 (Ausnahme, siehe ADR-0014):** Das Gründungsblatt liest die Hex-Werte seiner Tupfen aus `IdentitaetGruendungsdaten.hausfarbe_hex` (ADR-0014 Entscheidung 5). Außerhalb des Kerns gibt der Host den `HausfarbenLeser` zusätzlich an die statische Funktion `IdentitaetGruendungsdaten.bauen` des Moduls `identitaet`; einen anderen Empfänger gibt es nicht (ADR-0014 Entscheidungen 2 und 4).

### 5. Feste Prüfreihenfolge beim Laden

Der Lader meldet jeweils den ersten Verstoß mit Stufe, Art, Abschnitt, Feld und Kennung.

| Stufe | Prüfung | Bei Verstoß |
|---|---|---|
| 1 | Klasse A, je Abschnitt in Schlüsselreihenfolge (UTF-8-Bytes): `abdruck`. | Klasse A ungültig: kein `Regeldaten`-Objekt, Spiel startet nicht, „Spieldaten beschädigt …“, beide Plätze bytegleich, Export erreichbar (Weltdaten Edge Cases, AC-22). |
| 2 | Klasse A, Inhalt je Abschnitt. Im Abschnitt `welt` genau die Reihenfolge aus Weltdaten Regel 13: `tabelle_leer`, `feld_fehlt`, `nicht_ganzzahlig`, `bereich`, `kennung`, `verweis`, `region_ohne_hafen`, `distanz_tabelle`. In den anderen Abschnitten `feld_fehlt`, `nicht_ganzzahlig`, `bereich`, dann die eigenen Prüfungen des Systems in der Reihenfolge seines GDD. | wie Stufe 1 |
| 3 | Querbedingungen innerhalb der Klasse A, etwa `vorlauf_s` ≤ 604 800 (Ereignisse), jede Stufe von `takt_stufen_s` teilt 86 400 (Liniennetz). | wie Stufe 1 |
| 4 | Vorgabe-Datei der Klasse B: Felder, Grammatik, Bereiche, Invarianten innerhalb B und gegen Klasse A. | Wie Stufe 1. Ein Verstoß hier ist ein Defekt im Build oder im Cache, weil der Build dieselbe Prüfung ausführt. |
| 5 | Aktive Klasse-B-Datei: Felder, Grammatik, Bereiche, Invarianten innerhalb B und gegen Klasse A. | Die ganze Klasse-B-Datei wird abgelehnt. Die Vorgaben gelten. Ein Protokolleintrag nennt Stufe, Invariante und Werte. Das Spiel startet. |
| 6 | Darstellungsdaten. | Nie blockierend: leere Bogenliste, Paar in `darstellungsfehler`, Protokolleintrag (Weltdaten Edge Cases, AC-27). Ein Hausfarben-Eintrag, der nicht `#` und sechs Hex-Ziffern ist, wird verworfen und protokolliert; `hex` liefert dafür den leeren String. |

Eine Klasse-B-Datei wird nur ganz angenommen oder ganz abgelehnt, nie feldweise. Das hält die Invarianten einfach: Entweder gilt ein geprüfter Satz aus der Datei, oder es gilt der geprüfte Satz der Vorgaben.

> **Nachtrag 2026-12-19 (Erweiterung, siehe ADR-0013 Entscheidung 2):** Die Gruppe Nachweis-Schließzeiten (`schliessen_halten_ms`, `schliessen_max_ms`) wird in Stufe 4 und 5 als eigene Gruppe geprüft; ein Fehler in der aktiven Datei lässt nur diese Gruppe auf die Vorgaben zurückfallen.
>
> **Nachtrag 2026-12-19 (Rückfall je Gruppe, vom Nutzer freigegeben am 2026-12-19):** Die Regel „ganz angenommen oder ganz abgelehnt“ gilt je **Gruppe** der Klasse B, nicht je Datei. Gruppen sind heute, in der Reihenfolge der Prüfung: Brennpunkte und Maßnahmen, Reederei-Identität (`name_max`), Prognose und Nachweis-Schließzeiten (ADR-0013). So setzt es `src/welt/lader.gd` um (prognose/story-002, identitaet/story-003).
>
> - **Stufe 4:** Verletzt eine Gruppe der Vorgabe-Datei eine Bedingung, ist das wie bisher ein Verstoß wie Stufe 1 (`verstoss_a`).
> - **Stufe 5:** Verletzt eine Gruppe der aktiven Datei eine Bedingung, gelten für diese Gruppe die Vorgaben, und `protokoll` erhält einen Eintrag der Stufe 5. Die anderen Gruppen bleiben aktiv. Ist die aktive Datei kein lesbares Objekt, gelten für alle Gruppen die Vorgaben.
> - **Invarianten:** Eine Invariante darf nur Felder derselben Gruppe, Felder der Klasse A oder Werte verbinden, die der Host dem Lader vor der Prüfung setzt (heute `fenster_max_s` und `eingriffe_nachweis_max` aus `kern_klasse_b.json`). Eine Invariante über zwei Gruppen ist verboten, weil ein Rückfall nur einer Gruppe sie sonst brechen könnte. Eine neue Gruppe braucht eine Story, die sie im Lader anlegt.
> - Die Zeile „Bei Verstoß“ der Stufe 5 in der Tabelle und der Satz darüber gelten mit dieser Lesart: „Klasse-B-Datei“ heißt dort „Gruppe der Klasse-B-Datei“.

### 6. Pflicht-Invarianten über Klasse A und B

| Nr. | Invariante | Klassen | Quelle |
|---|---|---|---|
| INV-1 | `eingriffe_nachweis_max` + `investitionen_nachweis_max` ≤ 5, `eingriffe_nachweis_max` ≥ 2, `investitionen_nachweis_max` ≥ 1 | B, B | Kern Tuning Knobs, ADR-0001 Entscheidung 6 |
| INV-2 | `vorlauf_s` > `horizont_s` | A (Ereignisse), B (Prognose) | Ereignisse Regel 6, Prüfung 1 |
| INV-3 | `abschluesse_max` ≥ `eingriffe_nachweis_max` | Prognose, B | Prognose, Prüfung beim Laden |

Weitere Querbedingungen aus den GDDs prüft der Lader in derselben Stufe:

- Der letzte Wert von `messpunkte_s` ist gleich `horizont_s` und gleich `fenster_max_s` (Prognose, Prüfung beim Laden).
- `brennpunkt_max` ≤ `engpass_max` und `frachtberg_pm` ≤ 2000 (Brennpunkte und Maßnahmen).
- `platz_frist_ms` ≥ `journal_frist_ms` (Spielstand, Formel `platz_frist_abgelaufen`).
- Neue Klasse-B-Werte liegen in Vorgaben und aktiver Klasse-B-Datei:
  - aus ADR-0001: `nachweis_vorlauf_us`, `vorlauf_anteil`, `kontroll_anteil_min`. `vorlauf_anteil` gilt nur im Nachholen, `kontroll_anteil_min` nur in Live; eine Summengrenze ist nicht nötig. Jeder der beiden Anteile muss zwischen 0 und 100 % liegen.
  - aus ADR-0003: `render_leer_us`, `leerlauf_takt_fps`, `sichtbar_luecke_ms`, `drossel_fenster_s`, `drossel_faktor_pm`, `drossel_pause_s`, `akku_min_pm`.
  - aus ADR-0007: `platzwahl_bild_us`.
  - aus ADR-0002 (Vorschlag, wartet auf den Nutzer): `journal_eintraege_max`.
  Für alle prüft der Lader die sicheren Bereiche aus der jeweiligen ADR.
- `tags_je_objekt_max` entfällt (ADR-0001, Tag-Listen gestrichen) und kommt in keiner Datei vor.

Wo eine Invariante einen Klasse-A-Wert mit einem Klasse-B-Wert verbindet, gilt: Verletzt Klasse A die Invariante schon gegen die Vorgaben, ist Klasse A ungültig (Stufe 3 oder 4). Verletzt erst die aktive Klasse-B-Datei sie, wird diese abgelehnt (Stufe 5). Ereignisse AC-22 bleibt damit erfüllt: `vorlauf_s` 172 800 bei `horizont_s` 172 800 ist ein Datenfehler der Regeldaten.

**AC-Vorschläge** (Pfad `tests/unit/weltdaten/`, Fixtures in `tests/fixtures/weltdaten/`; Regeldaten `R1_M`, Vorgaben `B0` mit `eingriffe_nachweis_max` 3, `investitionen_nachweis_max` 2, `abschluesse_max` 3, `horizont_s` 172 800, `vorlauf_s` 176 400 in `R1_M`):

- **AC-RD-01** (Logic, INV-1) **GIVEN** `R1_M` und `B0`, **WHEN** die aktive Klasse-B-Datei die Paare (3, 2), (4, 1), (2, 3), (3, 3), (1, 2), (4, 0) und (5, 1) für (`eingriffe_nachweis_max`, `investitionen_nachweis_max`) trägt, **THEN** werden (3, 2), (4, 1) und (2, 3) angenommen; (3, 3), (1, 2), (4, 0) und (5, 1) lassen die Datei ablehnen, die Werte aus `B0` gelten, das Spiel startet, und je Fall entsteht genau ein Protokolleintrag mit `INV-1` und den Werten.
- **AC-RD-02** (Logic, INV-2) **GIVEN** `R1_M` mit `vorlauf_s` 176 400, **WHEN** die aktive Klasse-B-Datei `horizont_s` 176 399 beziehungsweise 176 400 trägt, **THEN** wird 176 399 angenommen, und 176 400 lässt die Datei ablehnen; es gilt `horizont_s` 172 800 aus `B0`. **WHEN** stattdessen `R1_M` `vorlauf_s` 172 800 trägt, **THEN** ist Klasse A ungültig, es entsteht kein `Regeldaten`-Objekt, und das Spiel startet nicht.
- **AC-RD-03** (Logic, INV-3) **GIVEN** `R1_M` und `B0`, **WHEN** die aktive Klasse-B-Datei `abschluesse_max` 2 bei `eingriffe_nachweis_max` 3 beziehungsweise `abschluesse_max` 3 bei `eingriffe_nachweis_max` 3 trägt, **THEN** wird die erste Datei abgelehnt und die zweite angenommen.
- **AC-RD-04** (Logic, Ganzheit) **GIVEN** eine aktive Klasse-B-Datei mit einem einzigen verletzten Feld und sonst geänderten gültigen Werten, **WHEN** geladen wird, **THEN** gilt kein einziger Wert dieser Datei; alle Werte kommen aus `B0`.
- **AC-RD-05** (Integration, Build) **GIVEN** eine Vorgabe-Datei, die INV-1 verletzt, **WHEN** der Build läuft, **THEN** bricht er ab und nennt die Invariante; **WHEN** dieselbe Datei an der Prüfung des Builds vorbei geladen wird, **THEN** startet das Spiel nicht.
- **AC-RD-06** (Logic, Zahlen-Grammatik) **GIVEN** die Strings `"65"`, `"65.0"`, `"65.000"`, `"-0"`, `"65.5"`, `"6.5e1"`, `"+65"`, `"065"`, `""`, die rohe JSON-Zahl 65 und `"9223372036854775808"`, **WHEN** der Parser sie liest, **THEN** ergeben die ersten drei 65 und `"-0"` 0; die nächsten sechs ergeben `nicht_ganzzahlig`, der letzte `bereich`. `"9223372036854775807"` ergibt 2^63−1 bitgleich.

### 7. Bauwerkzeug offline

Das Bauwerkzeug ist headless GDScript unter `tools/weltdaten/`. Es läuft mit dem Godot-Binärprogramm aus `.godot-sdk/` im Modus `--headless --script`. Es nutzt denselben Ganzzahl-Parser, denselben Wertbaum-Kodierer und denselben Abdruck-Code wie der Lader. So können Lader und Werkzeug beim Abdruck nicht auseinanderlaufen.

- Es prüft Toleranzband, Dreiecksregel, Land-Kollision, Knick, Hafenabstand und Referenzraum 390 × 844 dp (Weltdaten Regeln 11 und 12, Edge Cases), dazu alle Prüfungen der Stufen 1 bis 5 für Vorgaben und aktive Klasse-B-Datei.
- Es schreibt `regeldaten.json` mit Abdrücken, ergänzt `abdruecke.json` und `kennungen.json` und bricht bei jedem Verstoß mit Nennung von Paar, Häfen, Winkel oder Punkt ab.
- Werkzeug-Konstanten (`toleranz_pm`, `segmente`, `sehne_min`, `hafen_freiraum`, `knick_max`, `sm_je_dp`) liegen in `tools/weltdaten/werkzeug.json` und gehören zu keiner Datenklasse.
- Testpfad: `tests/unit/weltdaten_bau/` für Weltdaten AC-01 bis AC-12 und AC-30, AC-31.
- `tools/` ist vom Export ausgeschlossen. Die CI ruft das Werkzeug vor dem Export auf; scheitert es, scheitert der Build.

### 8. Startbudget der Regeldaten-Prüfung (vorläufig)

Weltdaten verlangt eine Zahl (TR-weltdaten-011). Vorschlag: **höchstens 100 ms** für Stufen 1 bis 6 auf dem iPhone 18 Pro mit dem MVP-Umfang (6 Regionen, 12 Häfen, 66 Distanzen, 2 Klassen und die übrigen Abschnitte), **höchstens 250 ms** beim vorgesehenen Wachstum auf 25 Häfen und 300 Distanzen. Das sind 10 beziehungsweise 25 % von `load_cached_ms` 1000.

Begründung: Die Daten umfassen wenige Kilobyte. Die teuren Prüfungen (Dreiecksregel, Geometrie) laufen nur im Bauwerkzeug. Auf dem Gerät bleiben JSON-Parsen, Ganzzahl-Parser, Sortieren, kanonisches Kodieren und SHA-256 über die Abschnitte. Der Rest der Startzeit gehört Engine-Start, Spielstand und Nachholen.

Messung: Die Timer-Auflösung in Safari auf dem iPhone beträgt 1 ms (Spike 1). Gemessen wird deshalb als Summe über 100 Prüfläufe im selben Aufruf, geteilt durch 100. Gemessen wird beim ersten Bau mit Weltdaten. Das Startbudget wird in der jeweiligen Story über ihre Abnahmekriterien gemessen, in der Story des Regeldaten-Laders. Nutzerentscheidung vom 2026-11-24: nicht in der Messliste.

### 9. Regeldaten-Deploy

Ein Deploy mit neuer `regeldaten_version` verwirft beim nächsten Laden Zwischenstände und offene Kontrollverläufe; die betroffenen Eingriffe erhalten „nicht ermittelt (Regeländerung)“ (Kern Edge Cases, Z.406; Widerspruch W15). Diese ADR benennt die Folge nur. Wie der Nachweis damit umgeht und wie die Release-Taktung das berücksichtigt, legt ADR-0006 fest. Die Trennung von Klasse A und B ist die wichtigste Gegenmaßnahme: Eine Änderung, die nur Klasse B betrifft, erhöht die Version nicht und verwirft nichts.

### Architecture Diagram

```
 offline (CI, vor dem Export)                   Gerät (Start, Hauptthread)
 ─────────────────────────────                  ───────────────────────────────────────────
 Quelle + werkzeug.json                          regeldaten.json ─┐
        │                                        vorgaben.json  ──┤
        ▼                                        stellschrauben.json ─┤
 tools/weltdaten/bauen.gd                        weltkarte.json, hausfarben.json ──┘
  ├─ Geometrie, Band, Dreieck, Land                      │
  ├─ Stufen 1–5 (gleicher Code wie Lader)                ▼
  ├─ Abdruck je Abschnitt (SHA-256)             src/welt/lader.gd
  └─▶ regeldaten.json, abdruecke.json,            ├─ JSON.parse (Struktur)
      kennungen.json                              ├─ Ganzzahl-Parser (Zahlen-Strings)
                                                  ├─ Stufe 1–3: Klasse A ──✗──▶ Spiel startet nicht
           src/gemeinsam/wertbaum/  ◀── geteilt ──┤─ Stufe 4: B-Vorgaben ─✗──▶ Spiel startet nicht
           (kanonische Kodierung)                 ├─ Stufe 5: B aktiv ────✗──▶ Vorgaben gelten + Protokoll
                                                  └─ Stufe 6: Darstellung ✗──▶ Gerade + Protokoll
                                                          │
                                                          ▼
                                     Regeldaten (unveränderlich, hat_kennung) ─▶ Kern, Fachsysteme
                                     Stellschrauben (B, geprüft)              ─▶ Kern, Host, Spielstand
                                     Darstellung                              ─▶ Karte
                                       └─ HausfarbenLeser (nur Hex je Schlüssel) ─▶ Kern ─▶ nur `identitaet`
```

> **Nachtrag 2026-12-19 zum Diagramm:** Zwei Wege kommen hinzu. „Stellschrauben (B, Nachweis-Schließzeiten) ─▶ `LadeBefund.nachweis_schliesszeiten` ─▶ Host ─▶ Einstieg, Karte“ (ADR-0013). „HausfarbenLeser ─▶ Host ─▶ `IdentitaetGruendungsdaten.bauen` ─▶ nur Gründungsblatt“ (ADR-0014). Key Interfaces: `LadeBefund` trägt zusätzlich `nachweis_schliesszeiten: NachweisSchliesszeiten` (ADR-0013 Key Interfaces).

### Key Interfaces

```gdscript
# src/welt/ganzzahl.gd
class_name Ganzzahl extends RefCounted
## Liest einen Zahlen-String nach der Grammatik aus ADR-0004. Ergebnis: ok, wert, art (&"", &"nicht_ganzzahlig", &"bereich").
static func lesen(roh: Variant) -> GanzzahlErgebnis

# src/welt/lader.gd
class_name RegeldatenLader extends RefCounted
func laden(regeldaten_roh: String, vorgaben_roh: String, stellschrauben_roh: String,
		darstellung_roh: String) -> LadeBefund
# LadeBefund: regeln (Regeldaten oder null), stellschrauben (Stellschrauben, immer gesetzt, wenn regeln gesetzt),
#             darstellung (Darstellung), verstoss_a (Verstoss oder null), protokoll (Array[Verstoss])

# src/welt/regeldaten.gd
class_name Regeldaten extends RefCounted
func _init(p_version: int = 0, p_welt: WeltLeser = null) -> void  # Nachtrag 2026-12-13: ohne Argumente leeres Objekt für Tests der Fachsysteme
func version() -> int                                      # regeldaten_version des Bündels
func abschnitt(schluessel: StringName) -> RegelLeser      # unveränderlich; null für unbekannten oder nicht geladenen Abschnitt
var welt: WeltLeser                                        # nur Getter

# src/welt/regel_leser.gd (Nachtrag 2026-12-13)
@abstract class_name RegelLeser extends RefCounted
@abstract func schluessel() -> StringName                  # Schlüssel des Abschnitts, etwa &"welt"

# src/welt/welt_leser.gd
class_name WeltLeser extends RegelLeser
static func aus_abschnitt(abschnitt: Dictionary) -> WeltLeser  # Nachtrag 2026-12-13: nur nach Prüfung durch den Lader
func schluessel() -> StringName                            # &"welt"
func hat_kennung(art: StringName, id: int) -> bool        # &"region", &"hafen", &"klasse"
func regionen() -> PackedInt64Array                        # aufsteigend, Kopie (Nachtrag 2026-12-13)
func haefen() -> PackedInt64Array                          # aufsteigend, Kopie
func klassen() -> PackedInt64Array                         # aufsteigend, Kopie (Nachtrag 2026-12-13)
func distanz_paare() -> Array[Vector2i]                    # x = hafen_a, y = hafen_b, aufsteigend, Kopie (Nachtrag 2026-12-13)
func distanz(hafen_a: int, hafen_b: int) -> int            # Vertrag hafen_a < hafen_b; Umkehrung liefert denselben Wert; 0 für unbekanntes Paar
func feld(art: StringName, id: int, feld_name: StringName) -> int  # Ganzzahlfelder; 0 für unbekannte Art, Kennung, Feld oder Textfeld

# src/welt/abdruck.gd
class_name Abdruck extends RefCounted
const AUSGENOMMEN: Array[String] = ["regeldaten_version", "abdruck"]  # nur oberste Ebene (Nachtrag 2026-12-13)
static func rechnen(abschnitt_roh: Dictionary) -> String  # 64 Hex-Zeichen; nimmt auch ungültigen Inhalt an; "" nur bei Kodierfehler

# tests/fixtures/weltdaten/abdruck_helfer.gd (Nachtrag 2026-12-13)
class_name AbdruckHelfer extends RefCounted
static func mit_abdruck(roh: Dictionary) -> Dictionary    # tiefe Kopie mit gesetztem abdruck
static func mit_abdruck_text(roh_text: String) -> String  # JSON-Text; "" für Text, der kein JSON-Objekt ist

# src/welt/darstellung.gd
class_name Darstellung extends RefCounted
func hausfarben() -> HausfarbenLeser                       # einzige Teilsicht, die an den Kern geht
func hausfarben_protokoll() -> Array[Verstoss]            # Nachtrag 2026-12-13: Stufe-6-Einträge der Hausfarben, Kopie

# src/welt/hausfarben_leser.gd
class_name HausfarbenLeser extends RefCounted
## Hex-Wert der Hausfarbe nach der Art Bible, etwa "#B884F0"; "" für einen unbekannten Schlüssel oder ungültigen Eintrag.
func hex(schluessel: StringName) -> String
```

Der Lader bekommt die Dateiinhalte als Text übergeben. `FileAccess` ruft nur der Host. So bleibt der Lader ohne Dateisystem testbar (Weltdaten AC-Fixtures `M`).

### Implementation Guidelines

- Zahlenwerte in Daten **dürfen nie** als JSON-Zahl geschrieben oder gelesen werden. Jeder Zahlenwert **muss** durch `Ganzzahl.lesen` laufen.
- Der Parser **darf nie** `to_float`, `to_int`, `float()` oder `int()` auf den Rohtext anwenden. Überlauf **muss** vor jedem Ziffernschritt geprüft werden.
- Leser **dürfen nie** einen Setter oder eine Referenz auf interne Container herausgeben.
- Durchläufe **müssen** aufsteigend nach Kennung beziehungsweise nach (`hafen_a`, `hafen_b`) laufen. `Dictionary`-Iteration über Regeldaten ist im Kern verboten.
- Die Prüfreihenfolge aus Abschnitt 5 **muss** genau eingehalten werden; gemeldet wird der erste Verstoß.
- Eine Klasse-B-Datei **muss** ganz angenommen oder ganz abgelehnt werden. (Nachtrag 2026-12-19: je Gruppe der Klasse B, siehe Abschnitt 5.)
- Lader und Bauwerkzeug **müssen** denselben Parser, Kodierer und Abdruck-Code nutzen.
- Darstellungsdaten **dürfen nie** in Abdruck, Version oder Prüfsumme eingehen.
- Der Kern **darf** von den Darstellungsdaten nur den `HausfarbenLeser` halten, und nur das System `identitaet` **darf** ihn nutzen. Ein Hex-Wert **darf nie** in Zustand, Prüfsumme oder Zwischenstand gelangen.
- Ein neuer Wert **muss** beim Anlegen nach der Kern-Definition als Klasse A oder B eingeordnet werden; die Einordnung steht im GDD des besitzenden Systems.
- Eine Kennung **darf nie** wiederverwendet werden; das Werkzeug **muss** `kennungen.json` prüfen.

> **Nachtrag 2026-12-19:** Zur Regel „nur das System `identitaet` **darf** ihn nutzen“ siehe ADR-0014 (der Host gibt den Leser zusätzlich an `IdentitaetGruendungsdaten.bauen`). Zur Regel „ganz angenommen oder ganz abgelehnt“ siehe ADR-0013 Entscheidung 2 (eigene Gruppe Nachweis-Schließzeiten mit getrenntem Rückfall).

## Alternatives Considered

### Alternative 1: JSON mit rohen Zahlen und Prüfung auf Ganzzahligkeit
- **Description**: Zahlen als JSON-Zahl; der Lader prüft, ob der Float ganzzahlig ist, und wandelt ihn um.
- **Pros**: Lesbare Dateien, kein eigener Parser.
- **Cons**: Godot liest jede Zahl als Float; über 2^53 gehen Bits verloren, ohne dass der Lader es bemerkt (Spike 1). Ein Wert wie 65.0000000000000001 wird still zu 65.0.
- **Estimated Effort**: Etwas geringer.
- **Rejection Reason**: Verlustbehaftet und nicht prüfbar; widerspricht Kern Regel 7 und Weltdaten Regel 6.

### Alternative 2: Eigenes Textformat (Zeilen mit Schlüssel und Wert)
- **Description**: Ein einfaches Zeilenformat mit eigenem Leser für Struktur und Zahlen.
- **Pros**: Volle Kontrolle über jedes Zeichen; keine Abhängigkeit vom JSON-Leser.
- **Cons**: Verschachtelte Listen und Tabellen (Distanzen, Anlässe, Takt-Stufen, Küstenlinien) brauchen eine eigene Grammatik und einen eigenen Leser; mehr Code, mehr Tests, keine Werkzeuge.
- **Estimated Effort**: Deutlich höher.
- **Rejection Reason**: Der Gewinn gegenüber „JSON mit Zahlen als Text“ beschränkt sich auf die Zahlen, und die löst schon der Ganzzahl-Parser.

### Alternative 3: Godots Variant-Textformat (`ConfigFile`, `.tres`, `str_to_var`)
- **Description**: Regeldaten als `ConfigFile` oder Ressource; der Variant-Parser unterscheidet `65` (int) und `65.0` (float).
- **Pros**: int64 ohne Verlust, kein eigener Parser, Editor-Unterstützung.
- **Cons**: Bindet das Format an die Grammatik der Engine, die sich zwischen Versionen ändern kann (Knowledge Risk HIGH). `65.0` ist dort ein Float und müsste wieder gesondert behandelt werden. Ein Abdruck über die Datei ist nicht reihenfolgefrei; eine kanonische Kodierung braucht es ohnehin. Ressourcen können Objekte erzeugen.
- **Estimated Effort**: Ähnlich.
- **Rejection Reason**: Engine-Bindung des Formats und kein Vorteil bei Abdruck und Prüfreihenfolge.

### Alternative 4: Klasse B als Teil der Regeldaten
- **Description**: Eine Datei, eine Version für alle Werte.
- **Pros**: Eine Prüfung, keine Querinvarianten über Dateigrenzen.
- **Cons**: Jede Änderung eines Rechenzeit-Werts erhöht die Version und verwirft Zwischenstände und offene Nachweise (W15).
- **Estimated Effort**: Geringer.
- **Rejection Reason**: Widerspricht der Klassen-Definition des Kerns.

## Consequences

### Positive
- Ganzzahlen bis int64 kommen bitgleich an; „65.0 gilt als 65, 65.5 ungültig“ ist eine Regel der Grammatik und testbar.
- Abdruck und Prüfung laufen in Lader und Werkzeug mit demselben Code.
- Ein Klasse-B-Fehler hält das Spiel nicht an; ein Klasse-A-Fehler startet es nie mit falschen Regeln.
- Änderungen an Klasse B und an Darstellungsdaten verwerfen nichts.

### Negative
- Datendateien sind weniger bequem von Hand zu pflegen, weil Zahlen in Anführungszeichen stehen.
- Ein eigener Parser muss gepflegt und getestet werden.
- Querinvarianten über A und B verteilen sich auf mehrere GDDs; der Lader muss sie alle kennen.
- Das Bauwerkzeug braucht das Godot-Binärprogramm in der CI.

### Neutral
- Texte und Lokalisierung bleiben einer späteren ADR vorbehalten.
- Die Vorgabe-Datei verdoppelt die Klasse-B-Schlüssel; der Build hält beide gleich im Schema.

## Risks

- **Godots JSON ändert die Behandlung von Strings oder Schlüsseln.** Gegenmaßnahme: Parser-Tests in der CI (AC-RD-06); Neuprüfung bei jedem Engine-Upgrade.
- **Abdruck in Werkzeug und Gerät weicht ab** (etwa durch UTF-8-Sortierung). Gegenmaßnahme: Abgleichtest headless, Chromium und iPhone mit einem goldenen Abdruck.
- **Querinvarianten fehlen in der Prüfung**, weil ein GDD sie später ergänzt. Gegenmaßnahme: ADR-0005 verlangt, dass jedes System seine Ladeprüfungen als Prüfhaken anmeldet; `/architecture-review` gleicht sie mit den GDDs ab.
- **Startbudget wird überschritten.** Gegenmaßnahme: Messung beim ersten Bau mit Weltdaten; der Abdruck kann notfalls nur beim ersten Start nach einem Update gerechnet und gecacht werden.
- **Einordnung A/B einzelner Werte ist in den GDDs widersprüchlich** (siehe GDD-Folge-Änderungen). Gegenmaßnahme: Einordnung nach der Kern-Definition in dieser ADR; Nachzug in den GDDs mit Freigabe.

## GDD Requirements Addressed

| GDD System | Requirement | How This ADR Addresses It |
|------------|-------------|--------------------------|
| weltdaten.md | TR-weltdaten-001: Regeldaten und Darstellungsdaten getrennt | Abschnitt 1 |
| weltdaten.md | TR-weltdaten-002: Weltdaten unveränderlich, Leser liefern Kopien | Abschnitt 4 |
| weltdaten.md | TR-weltdaten-003: stabile Kennungen, `hat_kennung`, Liste aller vergebenen Kennungen | Abschnitte 4 und 7 (`kennungen.json`) |
| weltdaten.md | TR-weltdaten-004: geordnete Durchläufe, Dateireihenfolge bedeutungslos | Abschnitte 3 und 4 |
| weltdaten.md | TR-weltdaten-005: Ganzzahlen, 65.0 gilt als 65, 65.5 ungültig | Abschnitt 2, AC-RD-06 |
| weltdaten.md | TR-weltdaten-006: feste Prüfreihenfolge, kein Regeldaten-Objekt bei Verstoß | Abschnitt 5 |
| weltdaten.md | TR-weltdaten-007: Abdruck je Version, Build bricht ab | Abschnitt 3 |
| weltdaten.md | TR-weltdaten-008: Bauwerkzeug offline, Sprache, Ort, Testpfad | Abschnitt 7 |
| weltdaten.md | TR-weltdaten-009, TR-weltdaten-010: Darstellungsdaten blockieren nicht; Texte außerhalb des Abdrucks | Abschnitte 1 und 5 (Stufe 6) |
| weltdaten.md | TR-weltdaten-011: Startbudget der Prüfung | Abschnitt 8 |
| weltdaten.md | TR-weltdaten-012: `hat_kennung` für entfernte Kennungen | Abschnitt 4; Ablauf in ADR-0002 |
| simulationskern.md | Tuning Knobs, Klasse A und B; TR-kern-007 (ADR-0001): Kontingente ≤ 5 | Abschnitte 1 und 6 (INV-1) |
| ereignisse.md | TR-ereignisse-005: `vorlauf_s` > `horizont_s` | Abschnitt 6 (INV-2), AC-RD-02 |
| prognose.md | TR-prognose-014: Ladeprüfung, `abschluesse_max` ≥ `eingriffe_nachweis_max`, letzter Messpunkt | Abschnitt 6 (INV-3) |
| brennpunkte-und-massnahmen.md | TR-brennpunkte-010: Ladeprüfung `frachtberg_pm`, `brennpunkt_max` | Abschnitt 6; Einordnung als GDD-Folge-Änderung |
| liniennetz-und-takt.md | TR-liniennetz-010: Regeldaten Klasse A, `takt_stufen_s` teilt 86 400 | Abschnitt 5 (Stufe 3) |
| engpass-und-grundsaetze.md | TR-engpass-009: Regeldaten außerhalb des Bereichs werden abgelehnt | Abschnitt 5 (Stufe 2) |
| investitionen-und-netzstile.md, ki-reederei.md | TR-investitionen-013, TR-ki-010: Regeldaten Klasse A mit Ladeprüfung | Abschnitte 1 und 5; Prüfhaken je System nach ADR-0005 |
| reederei-identitaet.md | TR-identitaet-002: `identitaet_lesen()` liefert `hausfarbe_hex` | Abschnitt 4 (Ausnahme Hausfarben, `HausfarbenLeser`) |
| reederei-identitaet.md | TR-identitaet-003: Schlüssel im Zustand, Hex aus den Darstellungsdaten, Rückfall Minze | Abschnitte 1, 4 und 5 (Stufe 6) |

## Performance Implications

- **CPU**: Einmal beim Start: JSON-Parsen weniger Kilobyte, Ganzzahl-Parser, Sortieren, kanonisches Kodieren, SHA-256. Vorschlag höchstens 100 ms im MVP (Abschnitt 8). Zur Laufzeit keine Kosten außer Leser-Aufrufen.
- **Memory**: Regeldaten und Darstellungsdaten im MVP unter 1 MB; die Rohtexte werden nach dem Laden freigegeben.
- **Load Time**: Anteil an `load_cached_ms` 1000 höchstens 10 % im MVP.
- **Network**: Die Dateien liegen im `.pck` und werden mit ihm geladen; keine zusätzlichen Anfragen.

## Migration Plan

Es gibt keinen bestehenden Code. Bauabfolge: Ganzzahl-Parser mit AC-RD-06; Wertbaum-Kodierer (gemeinsam mit ADR-0002); Abdruck; Lader mit Weltdaten AC-13 bis AC-21 gegen Fixture `M`; Querinvarianten AC-RD-01 bis AC-RD-05; Bauwerkzeug mit Weltdaten AC-01 bis AC-12, AC-30, AC-31; Integration Weltdaten AC-22 bis AC-29.

**Rollback plan**: Das Format ist hinter `RegeldatenLader` gekapselt. Ein Wechsel auf ein anderes Containerformat ändert nur Lader und Werkzeug, nicht die Leser. Der Abdruck hängt an der kanonischen Kodierung, nicht an der Datei; ein Formatwechsel ändert ihn deshalb nicht.

## Validation Criteria

- Weltdaten AC-01 bis AC-31 bestehen; AC-14 mit `"65.0"` und `"65.5"` nach der Grammatik aus Abschnitt 2.
- AC-RD-01 bis AC-RD-06 bestehen.
- Derselbe Abdruck entsteht im Bauwerkzeug, headless, in Chromium über Playwright (`playwright@claude-plugins-official`) und auf dem iPhone.
- Die Prüfzeit liegt im Mittel über 100 Läufe unter 100 ms auf dem iPhone 18 Pro mit MVP-Daten.
- Eine Änderung nur an Darstellungsdaten oder Klasse B ändert weder `regeldaten_version` noch Prüfsumme noch Zwischenstände (Weltdaten AC-23).
- Reederei-Identität AC-9 und AC-10 bestehen headless mit einem `HausfarbenLeser` aus einem Fixture, ohne Datei-I/O. Eine Änderung nur an `hausfarben.json` ändert die Prüfsumme nicht.

## Related

- `docs/architecture/architecture.md` (Module Ownership `src/welt/`, Architekturprinzip 5, Open Questions)
- `docs/architecture/adr-0001-simulationskern.md` (Klasse A/B, Invariante der Kontingente; Abhängigkeit)
- `docs/architecture/adr-0002-spielstand-und-speicher-port.md` (Ladereihenfolge, Wertbaum-Kodierer; hängt von dieser ADR ab)
- ADR-0005 (Prüfhaken je System), ADR-0006 (Regeldaten-Deploy und Kontrollverläufe), ADR-0008 (Fixtures und Bauwerkzeug-Tests)
- `docs/architecture/tr-baseline-vorlaeufig.md` (Teil A; W8, W9, W15)
- `design/gdd/reederei-identitaet.md` (Regeln 5 und 10, Edge Case Farbe, AC-9, AC-10)
- `design/gdd/weltdaten.md`, `design/gdd/simulationskern.md` (Tuning Knobs), `design/gdd/ereignisse.md`, `design/gdd/prognose.md`, `design/gdd/brennpunkte-und-massnahmen.md`, `design/gdd/engpass-und-grundsaetze.md`
- `production/estimates/pruefpunkt-a-messliste.md` (Messungen; nur verwiesen)
- `prototypes/simulationskern-spike-2026-11-09/SPIKE-NOTE.md`

## GDD-Folge-Änderungen

Diese ADR ändert keine GDD. Jede Änderung braucht die Freigabe des Nutzers.

| GDD | Stelle | Änderung |
|---|---|---|
| `brennpunkte-und-massnahmen.md` | Tuning Knobs (Z.308) | Stellschrauben auf Klasse B; die Begründung „weil die KI-Reederei die Lesesicht nutzt“ ist veraltet (KI-Reederei Z.62, Z.105, Z.360; W8) |
| `brennpunkte-und-massnahmen.md` | Z.320 | „die alten Regeldaten bleiben gültig“ ersetzen: Bei Klasse B wird die Datei abgelehnt und die Vorgaben gelten; alte Regeldaten liegen nie bei |
| `engpass-und-grundsaetze.md` | Formulas, Einleitung (Z.121) | „die alten Regeldaten bleiben gültig, wie in den Weltdaten“ ersetzen: Klasse A ungültig heißt, das Spiel startet nicht (Weltdaten Edge Cases) |
| `prognose.md` | Prüfung beim Laden (Z.394), AC-23, AC-50, Fixture `P0` (Z.562) | Klasse je Stellschraube nennen; `horizont_s`, `eingriffe_nachweis_max` und `abschluesse_max` sind Klasse B; „als Datenfehler abgewiesen“ heißt für Klasse B „Datei abgelehnt, Vorgaben gelten“ |
| `ereignisse.md` | Regel 6, Prüfung 1 | auf die Querprüfung A gegen B aus ADR-0004 verweisen |
| `weltdaten.md` | Open Questions (Format, Bauwerkzeug, 65 gegen 65.0), Bauwerkzeug-Testpfad | als entschieden in ADR-0004 vermerken; Testpfad `tests/unit/weltdaten_bau/` |
| `weltdaten.md` | Regel 14 | Ergänzen, dass jeder Regeldaten-Abschnitt einen eigenen Abdruck nach demselben Verfahren trägt |
