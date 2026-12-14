# ADR-0011: Text und Lokalisierung — Unicode-NFC und Casefolding für die Namensprüfung

## Status

Proposed

> **Wer den Status ändern darf:** der Nutzer, oder `technical-director` auf ausdrückliche Bestätigung des Nutzers. Entwurf durch `technical-director` nach Entscheidung des Nutzers vom 2026-12-14.
>
> **Nicht gelaufene Prüfschritte des Skills `/architecture-decision`:** Schritt 5.5 (Engine-Spezialist) und Schritt 5.6 (strategische TD-Prüfung als eigener Agent) liefen nicht, weil der Entwurf ohne Agent-Werkzeug entstand.

## Date

2026-12-14

## Last Verified

2026-12-14 — Entwurf; Verhalten von `String` und `TextServer` im installierten Godot 4.7.2 headless geprüft (siehe unten).

## Decision Makers

technical-director (Agent, Entwurf); Nutzer entscheidet über Accepted

## Summary

Die Namensformeln der Reederei-Identität brauchen Unicode-Buchstabenklassen, NFC-Normalisierung und Casefolding, und Godot bietet dafür kein geprüftes, deterministisches Mittel. Diese ADR legt eine eigene, reine GDScript-Funktion mit Tabellen fest, die offline aus Python `unicodedata` erzeugt, als Daten eingecheckt und gegen dieselbe Python-Referenz getestet werden; der Zeichenvorrat ist auf den erlaubten Bereich des GDD begrenzt.

## Engine Compatibility

| Field | Value |
|-------|-------|
| **Engine** | Godot 4.7.2 |
| **Domain** | Core (Text) |
| **Layer** | Core |
| **Knowledge Risk** | LOW für die Entscheidung (sie nutzt nur `String`, `PackedInt32Array` und `Dictionary`); HIGH für den verworfenen Weg über `TextServer` im Web |
| **References Consulted** | `docs/engine-reference/godot/VERSION.md`, `modules/ui.md`; `design/gdd/reederei-identitaet.md` Abschnitt Formulas (`name_live`, `name_normalisiert`, `name_gueltig`); `tr-baseline-vorlaeufig.md` O10; ADR-0001, ADR-0004, ADR-0005 |
| **Post-Cutoff APIs Used** | Keine. |
| **Verification Required** | T1 und T2 unten. |

> **Geprüft am 2026-12-14 im installierten Godot 4.7.2 (headless):** `"é" == "é"` ist `false`, `"é".length()` ist 2. `String` normalisiert also beim Vergleich nicht. `TextServer` (ICU / HarfBuzz / Graphite) bietet `string_to_lower`, `string_to_upper`, `string_to_title`, `strip_diacritics`, `is_confusable`, `spoof_check`, `is_valid_letter`, aber keine Normalisierung. `string_to_lower("STRASSE ẞ Æ")` ergibt `strasse ß æ`; das ist Kleinschreibung, kein Casefolding (Casefolding macht aus ß „ss“). `"ÄÖÜẞ".to_lower()` ergibt `äöüß`. Ob der eingebaute Typ `String` irgendeine Normalisierungsmethode hat, ließ sich headless nicht auflisten (`String` ist kein `ClassDB`-Typ; der Doctool-Lauf scheiterte). Das ändert die Entscheidung nicht (T1).

## ADR Dependencies

| Field | Value |
|-------|-------|
| **Depends On** | ADR-0004 (Tabellen sind versionierte Daten, Lader prüft sie), ADR-0005 (Ort im Fachsystem Identität), ADR-0001 (Kern-Code ohne Engine-Plattform-APIs) — alle Accepted; ADR-0003 nur mittelbar über den Host-Adapter der Texteingabe |
| **Enables** | Stories der Identität zu `name_live`, `name_normalisiert`, `name_gueltig`; ADR-0009 §9 übergibt den Text aus dem HTML-Feld an diese Funktionen |
| **Blocks** | Stories zu TR-identitaet-006 |
| **Ordering Note** | Unabhängig von ADR-0009, ADR-0010 und ADR-0012 annehmbar. |

## Context

### Problem Statement

`name_live` erlaubt Buchstaben (Kategorie L*) aus U+0000 bis U+017F, kombinierende Akzente U+0300 bis U+036F, Ziffern, Leerzeichen und `. - & ' ’`. `laenge` zählt Codepunkte nach NFC. `name_gueltig` vergleicht mit `casefold` gegen die KI-Namen. Ohne exakte NFC- und Casefolding-Regeln sind Länge und Namensgleichheit nicht deterministisch, und ein Spieler könnte „Nordlicht“ und „NORDLICHT“ oder „Strasse“ und „Straße“ als verschiedene Namen gründen.

### Constraints

- Deterministisch und headless testbar (ADR-0008); gleicher Wert im Web-Build und im Test.
- Kein `JavaScriptBridge` im Kern oder in Fachsystemen (ADR-0001, ADR-0003 §2).
- Der Zeichenvorrat ist klein und fest (Entscheidung des Nutzers: nur lateinische Schrift im MVP).

## Decision

1. **Eigene Funktionen** in einem reinen Modul `UnicodeNamen` (statische Funktionen, keine Knoten, keine Plattform-APIs) im Fachsystem Identität:
   - `erlaubt(cp: int) -> bool`
   - `nfc(text: String) -> String`
   - `casefold(text: String) -> String`
   - `vergleichsform(text: String) -> String` = `nfc(casefold(nfd(text)))`
   - `laenge(text: String) -> int` = Anzahl Codepunkte von `nfc(text)`
2. **Algorithmus NFC** nach Unicode UAX #15, beschränkt auf den Vorrat: kanonisch zerlegen (Tabelle), kombinierende Zeichen nach ihrer Klasse `ccc` stabil sortieren (Tabelle), dann kanonisch zusammensetzen (Paartabelle). Die Paartabelle enthält jede Zusammensetzung, deren Teile im Vorrat liegen, **auch wenn das Ergebnis außerhalb von U+017F liegt** (z. B. e + U+0323 ergibt ẹ U+1EB9; e + U+0302 + U+0301 ergibt ế U+1EBF). Sonst wäre `laenge` falsch.
3. **Casefolding** nach `CaseFolding.txt`, Status C und F (volles Casefolding, ohne die türkischen T-Regeln): ß ergibt „ss“, ẞ U+1E9E ergibt „ss“, ſ U+017F ergibt „s“, İ U+0130 ergibt „i“ + U+0307, ŉ U+0149 ergibt ʼ U+02BC + „n“. Die Tabelle deckt jedes Zeichen ab, das nach NFC aus dem Vorrat entstehen kann.
4. **Tabellen als Daten:** Ein Werkzeug `tools/unicode/tabellen_erzeugen.py` erzeugt sie aus Python `unicodedata` und schreibt `assets/data/text/unicode_namen.json` mit Kopf `unicode_version` (der von Python gemeldeten Version). Der Lader prüft Kopf und Form nach ADR-0004 (Klasse A). Zahlen sind Codepunkte als Ganzzahlen.
5. **KI-Namen** werden beim Laden der Daten einmal in `vergleichsform` gebracht; der Lader weist Daten ab, deren KI-Namen nicht schon in NFC stehen.
6. **Apostrophe:** `'` U+0027 und `’` U+2019 sind nach Unicode verschiedene Zeichen und bleiben es auch nach Casefolding. Ob sie für die Gleichheit mit KI-Namen als gleich gelten sollen, ist eine Design-Frage (offener Punkt D1), keine Technik-Frage; die Funktion bekommt dafür bei Bedarf einen Schritt vor dem Casefolding.
7. **Lokalisierung im Übrigen** (Sprachschlüssel, `tr()`) ist nicht Teil dieser ADR; TR-oberflaeche-012 bleibt bei ADR-0007.

## Alternatives Considered

### Alternative 1: `TextServer.string_to_lower` (ICU)
- **Contra:** Kleinschreibung statt Casefolding (ß bleibt ß, geprüft); keine NFC; hängt am TextServer des Web-Builds und an dessen ICU-Daten, also an der Plattform statt am Kern; Ergebnis sprachabhängig.
- **Verworfen.**

### Alternative 2: `String.normalize("NFC")` und `toLowerCase` im Browser über `JavaScriptBridge`
- **Contra:** nur im Web-Build; headless und im Golden-Run nicht vorhanden; verletzt ADR-0001; `toLowerCase` ist kein Casefolding.
- **Verworfen.**

### Alternative 3: Nur `String.to_lower()` und keine NFC
- **Contra:** „e + Akzent“ und „é“ zählen verschieden lang und gelten als verschiedene Namen; ß gegen ss bleibt verschieden.
- **Verworfen.**

## Consequences

### Positive
- Bitgleiches Ergebnis in Web-Build, Editor und headless Test.
- Kleine Tabellen (Schätzung: unter 1 000 Einträge), schnell.
- Eine vollständige Prüfung über alle Zeichen und Zeichenpaare des Vorrats ist möglich.

### Negative
- Eigene Unicode-Logik muss gepflegt werden; ein Ausbau auf andere Schriften braucht neue Tabellen und eine neue Prüfung.
- Ein Python-Werkzeug im Bau der Daten.

## Risks

- **Fehler im eigenen Algorithmus.** *Gegenmaßnahme:* T2, vollständiger Vergleich gegen Python.
- **Python-Version ändert die Unicode-Version.** *Gegenmaßnahme:* Unicode garantiert Stabilität der Normalisierung für schon zugewiesene Zeichen; die Version steht im Dateikopf, und der Test prüft sie.

## Offene Punkte

| Nr | Frage | Prüfweg |
|---|---|---|
| T1 | Hat der eingebaute Typ `String` in 4.7.2 eine Normalisierungs- oder Casefold-Methode? | `godot --doctool` in einen leeren Ordner ausführen und `String.xml` durchsuchen. Ändert die Entscheidung nicht; nur Notiz. |
| T2 | Stimmen `nfc`, `casefold` und `vergleichsform` mit Python überein? | Unit-Test: jedes erlaubte Zeichen allein, jedes Paar Grundzeichen + Akzent, jede Folge Grundzeichen + zwei Akzente gegen eine erzeugte Referenzdatei unter `tests/unit/identitaet/` |
| D1 | Gelten `'` und `’` bei der Gleichheit mit KI-Namen als gleich? | Design-Entscheidung des Nutzers (game-designer), GDD-Folge |

## GDD Requirements Addressed

| GDD System | Requirement | How This ADR Addresses It |
|------------|-------------|--------------------------|
| reederei-identitaet.md | TR-identitaet-006: Unicode-Kategorien, NFC, Casefolding | Entscheidungen 1 bis 5 |
| reederei-identitaet.md | Formel `name_live` (`erlaubt`, `laenge` nach NFC) | `erlaubt`, `laenge` |
| reederei-identitaet.md | Formel `name_gueltig` (`casefold` gegen KI-Namen) | `vergleichsform`, Entscheidung 5 |

## Performance Implications

- **CPU**: Je Tastendruck ein Durchlauf über höchstens 32 Codepunkte; vernachlässigbar.
- **Memory**: Tabellen unter 50 KB (Schätzung).
- **Load Time**: Eine kleine JSON-Datei mehr.

## Migration Plan

Kein Bestandscode.

**Rollback plan**: Keiner nötig; die Funktionen sind hinter `UnicodeNamen` gekapselt.

## Validation Criteria

- T2 grün.
- AC-Vorschlag: `laenge("é")` = 1; `vergleichsform("Straße")` = `vergleichsform("STRASSE")`; `vergleichsform("Nordlicht")` ≠ `vergleichsform("Nordlicht’")`, solange D1 offen ist.

## Related

- ADR-0004, ADR-0005, ADR-0009 §9
- `design/gdd/reederei-identitaet.md`, `docs/architecture/tr-baseline-vorlaeufig.md` (O10)
