# ADR-0012: Build und Auslieferung (Build-Befehl, Brotli, Cache, HTTPS-Zertifikat)

## Status

Accepted

> **Accepted am 2026-12-19 durch den Nutzer** (ausdrückliche Bestätigung im Chat, „Ja, alle drei“ für ADR-0009, ADR-0010 und ADR-0012). Die unten genannten Prüfschritte 5.5 und 5.6 liefen vor der Annahme nicht und bleiben als Folgearbeit offen. Der Ort der öffentlichen Auslieferung bleibt eine offene Entscheidung des Nutzers.

> **Wer den Status ändern darf:** der Nutzer, oder `technical-director` auf ausdrückliche Bestätigung des Nutzers. Entwurf durch `technical-director` nach Entscheidung des Nutzers vom 2026-12-14.
>
> **Nicht gelaufene Prüfschritte des Skills `/architecture-decision`:** Schritt 5.5 (Engine-Spezialist) und Schritt 5.6 (strategische TD-Prüfung als eigener Agent) liefen nicht, weil der Entwurf ohne Agent-Werkzeug entstand. Für den Server-Teil zusätzlich `devops-engineer` prüfen lassen.

## Date

2026-12-14

## Last Verified

2026-12-14 — Überarbeitung nach dem Review (godot-specialist): `tools/build/build_kennung.sh`, `export_presets.cfg` und `.gitignore` gelesen; §1 an den vorhandenen Exportweg angepasst. Zuvor am selben Tag Entwurf: `project.yaml` (`commands.build` ist `[TO BE CONFIGURED]`), Exportvorlagen in `.godot-sdk/editor_data/export_templates/` und Spike-Server `prototypes/simulationskern-spike3-2026-11-09/server.py` gelesen.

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
| **References Consulted** | `project.yaml` (`commands`, `performance`), `docs/engine-reference/godot/modules/web-export.md` (MIME, Dateinamen, Kompression, HTTPS), Spike-Notizen 1 und 3, `server.py` aus Spike 3, ADR-0003 §1, ADR-0008, `tools/build/build_kennung.sh` (Host-Story 003), `export_presets.cfg` |
| **Post-Cutoff APIs Used** | Keine. |
| **Verification Required** | B1 bis B7 unten. |

## ADR Dependencies

| Field | Value |
|-------|-------|
| **Depends On** | ADR-0003 (drei Web-Presets, HTTPS-Pflicht, Single-Thread), ADR-0008 (Build-Kennung als Host-Eingang, Testbau und Messbau) — beide Accepted |
| **Enables** | ADR-0010 (Cache-Header, Zertifikat, Vorcache-Schritt aus Entscheidung 7, Weiterleitung der Startadresse); Prüfpunkt-A-Messungen am Gerät; `commands.build` in `project.yaml` |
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

- `tools/build/web-build.sh <preset>` mit `<preset>` aus `spieler`, `messbau`, `testbau` (ADR-0003 §1). Das Skript bildet daraus die Preset-Namen `Spieler`, `Messbau` und `Testbau` aus `export_presets.cfg`. Ablauf:
  1. Godot aus `$GODOT` oder `.godot-sdk/` (wie `tools/ci/run-tests.sh`).
  2. Ausgabeordner `build/web/<preset>/` leeren und neu anlegen, damit keine alten `.br`- und `.gz`-Dateien liegen bleiben. Fehlt `build/.gdignore`, legt das Skript die Datei an (zusätzlicher Schutz für einen Editor, der das Repository öffnet; nicht tragend, siehe „Ausgabeordner“ unten).
  3. Export über den vorhandenen Weg `tools/build/build_kennung.sh export <Preset-Name> build/web/<preset>/index.html` (Host-Story 003). `web-build.sh` ruft diesen Weg auf und baut ihn nicht ein zweites Mal. Der Weg kopiert das Projekt in einen temporären Ordner, schreibt die Build-Kennung als Projekteinstellung `otd/build_kennung` in die `project.godot` der Kopie, führt dort `"$GODOT" --headless --path . --import` aus und exportiert erst danach mit `--export-release`.
     - **Import vor dem Export ist Pflicht** (Review K2). Ein gescheiterter Import bricht den Build ab. Heute verwirft `build_kennung.sh` das Ergebnis des Imports (`>/dev/null 2>&1 || true`); die Story ändert das. Ausnahme wie beim Export: Godot stürzt nach vollständigem Lauf beim Beenden ab (Smoke-Bericht Story 002), und das Protokoll zeigt den Abschluss.
     - **Build-Kennung vor dem Export** (Review K3). Sie steht damit im `.pck` und ist offline vorhanden. Keine Datei mit der Kennung kommt erst nach dem Export in den Ausgabeordner, denn sie stünde nicht in den Cache-Listen des Service Workers.
     - **Keine Nachbearbeitung des Cache-Namens** (Review K3). Der Cache-Name des Service Workers wechselt schon mit jedem Export (ADR-0010, O1 belegt). Die frühere Fassung dieses Schritts entfällt.
     - `testbau` braucht `--export-debug`. `build_kennung.sh` exportiert heute immer mit `--export-release`; die Story ergänzt einen Parameter.
  4. Nur wenn das Preset `progressive_web_app/enabled=true` trägt: der Vorcache-Schritt aus ADR-0010 Entscheidung 7 (`index.wasm` und `index.pck` in die Install-Liste `CACHED_FILES` von `index.service.worker.js`). Das ist die **einzige** Nachbearbeitung einer Exportdatei. Sie läuft vor Schritt 5, damit `.br` und `.gz` den geänderten Worker enthalten. Findet das Skript die erwartete Zeile `const CACHED_FILES = [...]` nicht genau einmal, bricht es ab. **Nachtrag 2026-12-23 (ADR-0010 Entscheidung 7):** Derselbe Schritt schreibt die Prüfsummen der Dateien in den Worker und ändert den Zweig für fehlende Dateien; es sind drei Stellen im Worker, jede muss genau einmal vorkommen. Er läuft nach allen anderen Änderungen an den Exportdateien, damit die Summen stimmen. Die zwei HTML-Seiten bekommen statt einer Summe die Build-Kennung als `<meta name="otd-build">`. Ohne PWA-Option legt das Skript stattdessen den Ersatz-Worker als `index.service.worker.js` in den Ausgabeordner (ADR-0010, Rollback plan).
  5. Vorkomprimieren: `brotli -q 11` und `gzip -9 -k` für `.wasm`, `.pck`, `.js`, `.html`, `.json` (Dateien `.br` und `.gz` neben dem Original).
  6. Größen von `index.wasm` und `index.pck` roh, gzip und Brotli ausgeben und gegen `performance.download_gzip_mb` und `wasm_raw_mb` aus `project.yaml` vergleichen. Das Skript meldet die Zahlen, es urteilt nicht.
  7. Probe auf Verunreinigung: Das Skript sucht in `index.pck` nach dem Pfadteil `build/web/`. Findet es ihn, bricht es ab, denn dann steckt ein früherer Build im Paket.
- **Ausgabeordner (Review K1).** Gewählt ist ein Zielpfad außerhalb von `res://` des exportierenden Projekts, dazu `exclude_filter`. Der Export läuft in der temporären Kopie; `build/web/<preset>/` liegt im Repository, aber außerhalb der Kopie. Damit ein früherer Build trotzdem nie in die Kopie gelangt, gelten zwei unabhängige Sperren:
  - `build_kennung.sh` schließt `./build` beim Kopieren aus (`tar --exclude=./build`). Dieser Ausschluss fehlt heute; die Story ergänzt ihn.
  - Alle drei Presets tragen `build/*` im `exclude_filter`. Das greift auch bei einem Export aus dem Editor im Repository selbst.
  - *Verworfen als tragende Maßnahme:* eine versionierte `build/.gdignore`. `.gitignore` schließt `build/` aus (Z. 39); ohne `!`-Ausnahme käme die Datei nie in einen sauberen Klon, und `rm -rf build` löscht sie. Deshalb legt das Skript sie nur als Zusatzschutz selbst an.
  - *Verworfen:* ein Zielordner außerhalb des Repositorys. Er hängt am Dateisystem des Rechners und macht den Weg lokal und in CI ungleich.
- **Version prüfen, nach Schritt 1 und vor dem Export** (Nachtrag 2026-12-23, Einstieg Regel 14; vom Nutzer freigegeben am 2026-12-23). Der oberste Eintrag in `assets/data/darstellung/neuigkeiten.json` ist die Version des Spiels. Bei fehlender oder ungültiger Datei, falsch geschriebener Version, leerem Text oder falscher Reihenfolge bricht jeder Bau ab. Ist die Version nicht höher als das letzte Tag `otd-v*` und trägt HEAD dieses Tag nicht, bricht `--sauber spieler` ab; andere Bauten warnen. Ohne Tag folgt nur ein Hinweis. `build/web/<preset>.info` erhält die Zeile `version=<Version>`. Die Build-Kennung bleibt davon unberührt.
- **Vorbedingungen.** `export_presets.cfg` mit den drei Presets liegt im Hauptprojekt. Jedes Web-Preset trägt `src/*.js` im `include_filter` (ADR-0002, Nachtrag 2026-12-13; heute erfüllt). Das Skript prüft das vor dem Export und bricht sonst ab. Die Presets tragen heute `progressive_web_app/enabled=false`; das Umstellen gehört zur Story aus ADR-0010.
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
- **Startadresse:** Der Server leitet `/` auf `/index.html` weiter. Navigation auf `/` liegt nicht im Cache des Service Workers und hätte offline keinen Rückfall (ADR-0010, Review K3).
- **Entwicklung und Gerätetest:** ein statischer Server, der vorkomprimierte Dateien ausliefert. Empfehlung: Caddy mit `file_server { precompressed br gzip }` und den Headern oben. Rückfall: den Spike-Server zu einem Server unter `tools/build/` ausbauen, der `.br`/`.gz` wählt. Die Wahl prüft `devops-engineer` (B3).
- **Öffentliche Auslieferung:** Entscheidung des Nutzers. Optionen: (a) statischer Hoster mit automatischem Zertifikat und Brotli, (b) eigener Server mit Caddy und Let's-Encrypt-Zertifikat, (c) vorerst keine öffentliche Auslieferung, nur Heimnetz. Empfehlung für jetzt: (c), bis Prüfpunkt A bestanden ist.

#### Nachtrag 2026-12-22: Öffentliche Auslieferung auf eigenem Server mit nginx und Let's Encrypt

> Entscheidung des Nutzers vom 2026-12-22: Option (b), mit nginx statt Caddy, unter `oceantradedominion.app`. Die frühere Empfehlung (c) „vorerst nur Heimnetz“ ist damit überholt. Prüfpunkt A bleibt offen und wird am öffentlichen Build gemessen.

- **Ort:** `oceantradedominion.app` auf dem vorhandenen eigenen Server. Dort läuft bereits nginx mit Let's-Encrypt-Zertifikaten (certbot, Erneuerung über `certbot.timer`). Caddy kommt nicht hinzu, weil ein zweiter Webserver auf Port 443 nicht neben nginx laufen kann.
- **Eigener vHost, eigene Ablage.** Der Build liegt in `<web-wurzel>/releases/<release-id>/`. nginx liefert `<web-wurzel>/current` aus, einen Symlink auf das aktive Release. Ablage und vHost sind von anderen Anwendungen auf dem Server getrennt. Ein Deploy setzt nur den Symlink um (atomar), ohne root und ohne Neuladen von nginx. Zurückschalten heißt: Symlink auf das vorherige Release.
- **Header** wie in der Tabelle oben: alles `no-cache` mit `ETag`; `.wasm` als `application/wasm`; vorkomprimierte Dateien mit `Content-Encoding` und `Vary: Accept-Encoding`; `/` mit `302` auf `/index.html`; keine COOP/COEP. Die `.br`- und `.gz`-Dateien selbst sind nicht direkt abrufbar (404).
- **Brotli:** nginx wählt die vorkomprimierten Dateien über `gzip_static` und `brotli_static` aus dem Debian-Paket `libnginx-mod-http-brotli-static` (Installation vom Nutzer am 2026-12-22 freigegeben). Ohne das Modul liefert der Server nur gzip; das ist zugleich der Rückfall.
- **CSP:** eigene Richtlinie für diesen vHost. Sie braucht `'unsafe-inline'` (Inline-Skripte der Shell `web/shell.html`), `'wasm-unsafe-eval'` (Wasm-Start) und `'unsafe-eval'` (`JavaScriptBridge.eval` im IndexedDB-Adapter). Sie gilt zuerst als `Content-Security-Policy-Report-Only` und wird scharf geschaltet, sobald ein Spielablauf ohne Verstoß gelaufen ist.
- **HSTS** zuerst mit `max-age=300`, verlängert nach der Testphase.
- **Quelle des Builds:** Öffentliche Builds entstehen mit `tools/build/web-build.sh --sauber` aus einem Auszug von `HEAD`, damit die Build-Kennung (ADR-0008) genau den ausgelieferten Stand nennt. `tools/deploy/deploy.sh` lehnt Builds aus einer unsauberen Arbeitskopie ab.
- **Werkzeuge:** `tools/deploy/deploy.sh` (hochladen mit SHA-256-Abgleich, aktivieren, zurückschalten, aufräumen, Header online prüfen) und die vHost-Entwürfe unter `tools/deploy/nginx/`. Server, Benutzer und Schlüssel stehen nur in der gitignorierten `tools/deploy/deploy.local.env`.
- **Proxy vor der Domain:** Vor der Domain liegt ein CDN-Proxy mit Origin-Pull-Zertifikat; er bleibt. Nach jeder Änderung am Proxy oder an der Kompression prüft `deploy.sh online` die Header erneut; `Content-Encoding: br` muss beim Browser ankommen.

**Neue Prüfpunkte:**

| Nr | Frage | Prüfweg |
|---|---|---|
| B8 | Liefert der öffentliche vHost alle Header aus §2 (br, gzip, `application/wasm`, `Vary`, `ETag`, 302 auf `/`, keine COOP/COEP, `.br` direkt 404)? | `tools/deploy/deploy.sh online` nach jedem Deploy |
| B9 | Startet der Build unter der CSP ohne Verstoß (Konsole leer im Report-Only-Lauf)? | Browserlauf (Playwright) und iPhone |
| B10 | Schaltet `deploy.sh zurueck` ohne Unterbrechung auf das vorige Release, und lädt ein Gerät danach das ältere Release? | zwei Releases, Umschalten, Abruf |

Für öffentliche Tests entfällt die lokale Zertifizierungsstelle aus §3; §3 bleibt für Tests im Heimnetz.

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
- **Ein früherer Build gerät ins `.pck`** (Review K1, im Probe-Projekt belegt). *Gegenmaßnahme:* Export aus der Kopie ohne `./build`, `exclude_filter` `build/*`, Probe in §1 Schritt 7, Prüfung B6.
- **Der Vorcache-Schritt passt nach einer Engine-Aktualisierung nicht mehr** (Zeile im Worker geändert). *Gegenmaßnahme:* Das Skript bricht ab statt still weiterzubauen; der Abgleich gehört zur Pflichtaufgabe jeder Engine-Aktualisierung (wie die Shell in ADR-0009 §1).

## Offene Punkte (Prüfvorgaben)

| Nr | Frage | Prüfweg |
|---|---|---|
| B1 | Läuft der Export in einem sauberen Klon (ohne `.godot/imported`) nach dem Lauf `--headless --import` durch, und bricht ein gescheiterter Import den Build ab? Ob der Export ohne Import gelingt, ist nicht mehr gefragt: Der Import ist Pflicht. | Erster Lauf des Skripts in sauberem Klon |
| B2 | Größe von `index.wasm` und `index.pck` mit Brotli -q 11 gegen gzip -9 | Ausgabe des Skripts |
| B3 | Caddy oder eigener Python-Server? | `devops-engineer` |
| B4 | Lädt Safari am iPhone die Brotli-Fassung (`Content-Encoding: br` im Web-Inspector oder Server-Log)? | Gerätelauf |
| B5 | Vertraut iOS dem Zertifikat der lokalen Zertifizierungsstelle im Tab und in der App? | Gerätelauf (gemeinsam mit ADR-0010 O4) |
| B6 | Bleibt `index.pck` beim zweiten Build hintereinander gleich groß, und enthält es keinen Pfad unter `build/`? | Zwei Läufe des Skripts, Größe und Probe aus §1 Schritt 7 vergleichen |
| B7 | Steht nach dem Vorcache-Schritt `index.wasm` und `index.pck` in `CACHED_FILES`, und enthalten `.br` und `.gz` des Workers die Änderung? | Lauf des Skripts mit PWA-Preset (gemeinsam mit ADR-0010 O6) |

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
- B1 bis B7 geprüft.
- Zwei Builds hintereinander ergeben ein gleich großes `index.pck` ohne Pfad unter `build/`.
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

## Überarbeitung 2026-12-14

Überarbeitung durch `technical-director` nach dem Review oben; Nutzervorgabe vom 2026-12-14: alle Empfehlungen übernehmen. Status bleibt **Proposed**.

- **K1 (Ausgabeordner):** §1 legt den robusteren Weg fest: Export aus einer temporären Kopie, damit liegt das Ziel außerhalb von `res://` des exportierenden Projekts. Dazu `tar --exclude=./build` beim Kopieren und `build/*` im `exclude_filter` aller Presets. `build/.gdignore` ist nur Zusatzschutz, weil `.gitignore` `build/` ausschließt. Neue Probe in §1 Schritt 7, neues Risiko, neuer Prüfpunkt B6.
- **K2 (Import):** `--headless --import` vor dem Export ist Pflicht; ein gescheiterter Import bricht ab. B1 neu gefasst.
- **K3 (Build-Kennung, Cache-Name):** Die Nachbearbeitung des Cache-Namens entfällt. Die Kennung kommt über den vorhandenen Weg `build_kennung.sh` vor dem Export als Projekteinstellung ins `.pck`.
- **Neuer Schritt aus ADR-0010 Entscheidung 7:** Vorcache von `index.wasm` und `index.pck` im Worker, vor der Kompression. Das ist bewusst die einzige Nachbearbeitung einer Exportdatei; sie ist an ADR-0010 O6 und hier B7 gebunden.
- **Hinweis ADR-0002:** `src/*.js` im `include_filter` steht als Vorbedingung in §1; das Skript prüft sie.
- **Angeglichen an den Stand des Repositorys:** `export_presets.cfg` existiert (die frühere Aussage „fehlt heute“ war veraltet), Preset-Namen großgeschrieben, `build_kennung.sh` als vorhandener Exportweg. Offene Story-Arbeit: `tar --exclude=./build`, Abbruch bei gescheitertem Import, `--export-debug` für `testbau`, `build/*` im `exclude_filter`.
- **Startadresse:** Weiterleitung von `/` auf `/index.html` in §2 (aus ADR-0010, Review K3).
- **Weiter offen:** B1, B2, B6 und B7 (Skriptläufe), B3 (`devops-engineer`), B4 und B5 (Gerätelauf).
