# ADR-0012: Build und Auslieferung (Build-Befehl, Brotli, Cache, HTTPS-Zertifikat)

## Status

Proposed

> **Wer den Status ändern darf:** der Nutzer, oder `technical-director` auf ausdrückliche Bestätigung des Nutzers. Entwurf durch `technical-director` nach Entscheidung des Nutzers vom 2026-12-14.
>
> **Nicht gelaufene Prüfschritte des Skills `/architecture-decision`:** Schritt 5.5 (Engine-Spezialist) und Schritt 5.6 (strategische TD-Prüfung als eigener Agent) liefen nicht, weil der Entwurf ohne Agent-Werkzeug entstand. Für den Server-Teil zusätzlich `devops-engineer` prüfen lassen.

## Date

2026-12-14

## Last Verified

2026-12-14 — Entwurf. `project.yaml` (`commands.build` ist `[TO BE CONFIGURED]`), Exportvorlagen in `.godot-sdk/editor_data/export_templates/` und Spike-Server `prototypes/simulationskern-spike3-2026-11-09/server.py` gelesen.

## Decision Makers

technical-director (Agent, Entwurf); Nutzer entscheidet über Accepted und über den Ort der öffentlichen Auslieferung

## Summary

Es gibt keinen Build-Befehl, kein `export_presets.cfg` im Hauptprojekt und nur einen Spike-Server mit `no-store` und selbst signiertem Zertifikat. Diese ADR legt ein Build-Skript fest, das je Preset headless exportiert, Brotli und gzip vorkomprimiert und eine Build-Kennung setzt, dazu Cache-Regeln (immer neu prüfen statt lange cachen, weil Godot die Dateinamen festlegt) und ein Zertifikat aus einer lokalen Zertifizierungsstelle für Gerätetests; der Ort der öffentlichen Auslieferung bleibt eine Entscheidung des Nutzers.

## Engine Compatibility

| Field | Value |
|-------|-------|
| **Engine** | Godot 4.7.2 |
| **Domain** | Core (Build, Auslieferung) |
| **Layer** | Foundation |
| **Knowledge Risk** | MEDIUM — Export über die Kommandozeile ist älter als der Stichtag; Web-Export-Verhalten 4.7 siehe `web-export.md` |
| **References Consulted** | `project.yaml` (`commands`, `performance`), `docs/engine-reference/godot/modules/web-export.md` (MIME, Dateinamen, Kompression, HTTPS), Spike-Notizen 1 und 3, `server.py` aus Spike 3, ADR-0003 §1, ADR-0008 |
| **Post-Cutoff APIs Used** | Keine. |
| **Verification Required** | B1 bis B5 unten. |

## ADR Dependencies

| Field | Value |
|-------|-------|
| **Depends On** | ADR-0003 (drei Web-Presets, HTTPS-Pflicht, Single-Thread), ADR-0008 (Build-Kennung als Host-Eingang, Testbau und Messbau) — beide Accepted |
| **Enables** | ADR-0010 (Cache-Header, Zertifikat, Cache-Name je Build); Prüfpunkt-A-Messungen am Gerät; `commands.build` in `project.yaml` |
| **Blocks** | Jeder Gerätetest mit Produktionscode; Release |
| **Ordering Note** | Vor ADR-0010 annehmen. |

## Context

### Problem Statement

Die Spikes wurden von Hand exportiert und mit einem Python-Server ohne Cache ausgeliefert. Für die Produktion braucht es einen wiederholbaren Build, kleine Downloads (index.wasm 39,5 MB roh, 9 MB gzip), Cache-Regeln, die zu einem Service Worker passen, und HTTPS, dem das iPhone vertraut.

### Constraints

- Godot verbietet das Umbenennen der exportierten Dateien (`web-export.md`); Inhalts-Hashes im Dateinamen gibt es also nicht.
- `.wasm` muss als `application/wasm` kommen.
- Auf dem iPhone startet der Build nur über HTTPS (Spike 1); Service Worker brauchen ein voll vertrautes Zertifikat (ADR-0010, O4).
- Das Zertifikat in `prototypes/simulationskern-spike3-2026-11-09/cert/` bleibt unverändert (Spike-Bestand, per `.gitignore` nicht versioniert).
- Keine Schlüssel im Repository.

## Decision

### 1. Build-Befehl

- `tools/build/web-build.sh <preset>` mit `<preset>` aus `spieler`, `messbau`, `testbau` (ADR-0003 §1):
  1. Godot aus `$GODOT` oder `.godot-sdk/` (wie `tools/ci/run-tests.sh`).
  2. `"$GODOT" --headless --path . --export-release "<Preset-Name>" build/web/<preset>/index.html` (für `testbau` `--export-debug`).
  3. Build-Kennung (Git-Kurzhash und UTC-Zeit) in die Datei schreiben, die ADR-0008 für die Build-Kennung vorsieht, und — falls O1 aus ADR-0010 es verlangt — in den Cache-Namen des Service Workers.
  4. Vorkomprimieren: `brotli -q 11` und `gzip -9 -k` für `.wasm`, `.pck`, `.js`, `.html`, `.json` (Dateien `.br` und `.gz` neben dem Original).
  5. Größen von `index.wasm` und `index.pck` roh, gzip und Brotli ausgeben und gegen `performance.download_gzip_mb` und `wasm_raw_mb` aus `project.yaml` vergleichen. Das Skript meldet die Zahlen, es urteilt nicht.
- Vorschlag für `project.yaml`: `commands.build: "tools/build/web-build.sh spieler"` (diese ADR ändert `project.yaml` nicht).
- Vorbedingung: `export_presets.cfg` mit den drei Presets im Hauptprojekt. Es fehlt heute; die erste Host-Story legt es an.
- Ein eigenes, verkleinertes Export-Template (Empfehlung der Godot-Doku für mobile Ziele) ist **nicht** Teil dieser Entscheidung. Erst messen (B2), dann bei Bedarf eine eigene ADR.

### 2. Server und Header

| Datei | `Cache-Control` | Weitere Header |
|---|---|---|
| `index.html`, `index.service.worker.js`, `index.manifest.json`, Offline-Seite | `no-cache` | — |
| `index.wasm`, `index.pck`, `index.js`, Worklets, Icons | `no-cache` (mit `ETag`, also 304 ohne Download, wenn unverändert) | `.wasm`: `Content-Type: application/wasm` |
| alle vorkomprimierten | wie oben | `Content-Encoding: br` bzw. `gzip`, `Vary: Accept-Encoding` |

- **Warum kein langes Cachen:** Die Dateinamen sind fest; ein `immutable` würde ein neues Build hinter dem alten verstecken. Den schnellen Start liefert der Service Worker (ADR-0010), nicht der HTTP-Cache.
- Keine COOP/COEP-Header (Single-Thread).
- **Entwicklung und Gerätetest:** ein statischer Server, der vorkomprimierte Dateien ausliefert. Empfehlung: Caddy mit `file_server { precompressed br gzip }` und den Headern oben. Rückfall: den Spike-Server zu einem Server unter `tools/build/` ausbauen, der `.br`/`.gz` wählt. Die Wahl prüft `devops-engineer` (B3).
- **Öffentliche Auslieferung:** Entscheidung des Nutzers. Optionen: (a) statischer Hoster mit automatischem Zertifikat und Brotli, (b) eigener Server mit Caddy und Let's-Encrypt-Zertifikat, (c) vorerst keine öffentliche Auslieferung, nur Heimnetz. Empfehlung für jetzt: (c), bis Prüfpunkt A bestanden ist.

### 3. HTTPS-Zertifikat für Gerätetests

- Eine lokale Zertifizierungsstelle (z. B. mit `mkcert`) erzeugt ein Server-Zertifikat für die Heimnetz-Adresse. Das Wurzelzertifikat wird einmal als Profil auf dem iPhone installiert und unter „Einstellungen › Allgemein › Info › Zertifikatsvertrauenseinstellungen“ voll vertraut.
- Schlüssel und Zertifikat liegen außerhalb des Repositorys oder in einem per `.gitignore` ausgeschlossenen Ordner unter `tools/build/`. Nie einchecken.
- Das Spike-Zertifikat unter `prototypes/simulationskern-spike3-2026-11-09/cert/` bleibt unverändert und wird nicht weiterverwendet.
- Die Firewall-Regel für den HTTPS-Port (Spike 1) gehört in die Anleitung des Skripts.

## Alternatives Considered

### Alternative 1: Nur gzip, Kompression durch den Server zur Laufzeit
- **Contra:** Brotli spart laut Godot-Doku mehr; Laufzeit-Kompression von 40 MB kostet Server-Zeit bei jedem Abruf.
- **Verworfen.**

### Alternative 2: Langes Cachen mit Abfrage-Parameter (`index.wasm?v=…`)
- **Contra:** Die Shell von Godot lädt die Dateien selbst; der Parameter müsste in Godots Loader eingreifen. Der Service Worker gleicht Dateien über die URL ab.
- **Verworfen.**

### Alternative 3: Selbst signiertes Zertifikat wie im Spike
- **Contra:** Safari zeigt eine Warnung; ob ein Service Worker damit registriert, ist offen; jede Woche neues Bestätigen.
- **Verworfen** für den Produktions-Build; bleibt im Spike.

## Consequences

### Positive
- Ein Befehl je Preset, gleicher Weg lokal und in CI.
- Kleinere Downloads ohne Server-Rechenzeit.
- Gerätetests mit voll vertrautem Zertifikat, Voraussetzung für ADR-0010.

### Negative
- `brotli` und Caddy (oder ein eigener Server) als neue Werkzeuge.
- Jeder Start prüft alle Dateien beim Server nach, wenn kein Service Worker greift (304-Antworten, kleine Kosten).

## Risks

- **Brotli bringt weniger als erwartet** oder der Download bleibt über 10 MB. *Gegenmaßnahme:* Messung B2; danach Entscheidung über ein eigenes Template.
- **Safari nutzt `.br` nicht** (fehlendes `Vary` oder falscher `Content-Type`). *Gegenmaßnahme:* B4.

## Offene Punkte (Prüfvorgaben)

| Nr | Frage | Prüfweg |
|---|---|---|
| B1 | Läuft `--export-release` headless mit den Vorlagen aus `.godot-sdk/` ohne Editor-Import-Lauf? | Erster Lauf des Skripts in sauberem Klon |
| B2 | Größe von `index.wasm` und `index.pck` mit Brotli -q 11 gegen gzip -9 | Ausgabe des Skripts |
| B3 | Caddy oder eigener Python-Server? | `devops-engineer` |
| B4 | Lädt Safari am iPhone die Brotli-Fassung (`Content-Encoding: br` im Web-Inspector oder Server-Log)? | Gerätelauf |
| B5 | Vertraut iOS dem Zertifikat der lokalen Zertifizierungsstelle im Tab und in der App? | Gerätelauf (gemeinsam mit ADR-0010 O4) |

## GDD Requirements Addressed

| GDD System | Requirement | How This ADR Addresses It |
|------------|-------------|--------------------------|
| — | Keine GDD-Anforderung direkt; trägt die Ladezeit-Ziele `load_first_ms`, `load_cached_ms` und `download_gzip_mb` aus `project.yaml` und die HTTPS-Pflicht aus ADR-0003 | §1 Schritt 5, §2, §3 |
| einstieg.md | TR-einstieg-004 (mittelbar: Auslieferung des Manifests) | §2 Header für das Manifest |

## Performance Implications

- **Load Time**: Brotli soll den ersten Download unter `download_gzip_mb` 10 halten; Messung B2.
- **Network**: Folgeaufrufe ohne Service Worker kosten nur 304-Antworten.

## Migration Plan

Kein Bestandscode. `server.py` und das Spike-Zertifikat bleiben im Spike.

**Rollback plan**: Nur gzip; Spike-Server mit HTTPS. Beides ist heute schon belegt.

## Validation Criteria

- `tools/build/web-build.sh spieler` erzeugt in einem sauberen Klon `build/web/spieler/` mit `.br` und `.gz`.
- B1 bis B5 geprüft.
- Am iPhone: Start über HTTPS ohne Warnung, `.wasm` mit `Content-Encoding: br`.

## Related

- ADR-0003 §1, ADR-0008, ADR-0010
- `project.yaml` (`commands`, `performance`), `docs/engine-reference/godot/modules/web-export.md`

## Review 2026-12-14 (godot-specialist)

Prüfung mit dem installierten Godot 4.7.2 (`--help`, zwei Probe-Exporte eines leeren Projekts im Scratchpad) und gegen ADR-0003, ADR-0008 und ADR-0010. Der Server-Teil (Caddy, `mkcert`, iOS-Vertrauen) ist nicht Engine-Gebiet und bleibt bei `devops-engineer`. Zeilenangaben beziehen sich auf den Stand vor diesem Abschnitt.

**Urteil: CONCERNS.** Der Ablauf ist richtig. K1 ist ein belegter Fehler im Zielpfad und muss vor Accepted behoben werden.

### Belegt
- `--export-release <preset> <path>`, `--export-debug` und `--import` gibt es in 4.7.2 (`--help`). Ein Export mit `variant/thread_support=false` und den Vorlagen aus `.godot-sdk/` lief headless durch, **nach** einem `--import`-Lauf.
- Dateinamen des Exports: `index.html`, `index.js`, `index.wasm`, `index.pck`, `index.service.worker.js`, `index.manifest.json`, `index.offline.html`, `index.audio.worklet.js`, `index.audio.position.worklet.js`, Icons `index.144x144.png`, `index.180x180.png`, `index.512x512.png`, `index.apple-touch-icon.png`, `index.icon.png`, `index.png`. Die Tabelle in §2 (Z. 80–82) passt dazu.

### Befunde
- **K1, Build-Ordner im Projekt (§1 Schritt 2, Z. 68):** `build/web/<preset>/` liegt unter `res://`. Im Probe-Projekt hat der Editor beim zweiten Lauf die PNGs des ersten Exports importiert (`.import`-Dateien im Ausgabeordner), und das zweite `index.pck` wuchs von 1 408 auf 81 096 Byte, weil der alte Build mit hineinkam. Gegenmaßnahme in die ADR: eine Datei `build/.gdignore` (versioniert) oder ein Zielpfad außerhalb des Projekts, zusätzlich `exclude_filter` mit `build/*` in allen Presets.
- **K2, Import vor dem Export (B1, Z. 130):** Im sauberen Klon fehlt `.godot/imported`. Der Schritt sollte ausdrücklich `"$GODOT" --headless --path . --import` vor dem Export enthalten. Ob der Export ohne ihn gelingt, ist **ungeprüft** (B1 bleibt offen).
- **K3, Schritt 3 (Z. 69):** Der Cache-Name des Service Workers wechselt schon je Export (ADR-0010, Review O1). Die Nachbearbeitung des Workers entfällt. Bleibt sie, muss sie nach der Kompression laufen und `.br`/`.gz` neu erzeugen. Die Build-Kennung aus ADR-0008 muss **vor** dem Export ins Projekt (also ins `.pck`) geschrieben werden. Eine Datei, die erst nach dem Export in den Ausgabeordner kommt, steht nicht in den Cache-Listen des Workers und fehlt offline.
- **Hinweis Kompression:** Der Service Worker speichert die Antwort nach dem Dekodieren; Brotli spart nur den Download, nicht den Cache-Platz (etwa 40 MB je Build im Cache, siehe ADR-0010).
- **Hinweis Abhängigkeit:** ADR-0002 (Nachtrag 2026-12-13) verlangt `src/*.js` im `include_filter` jedes Web-Presets. Das Build-Skript bzw. die Preset-Story sollte das als Vorbedingung nennen.
- Aussagen zu Safari (`Content-Encoding: br`, `Vary`, Zertifikatsvertrauen) und Caddy (`precompressed br gzip`) sind **ungeprüft** (B3–B5).

### Korrigiert
Nichts. Keine falschen Befehle oder Dateinamen gefunden.

### Empfehlung
CONCERNS. K1 bis K3 einarbeiten, dann Accepted möglich. Den Server-Teil prüft `devops-engineer` (B3), die Gerätepunkte B4/B5 laufen mit ADR-0010 O4.
