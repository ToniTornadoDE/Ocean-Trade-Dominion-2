# ADR-0010: Offline-Start, Service Worker und PWA-Manifest

## Status

Proposed

> **Wer den Status ändern darf:** der Nutzer, oder `technical-director` auf ausdrückliche Bestätigung des Nutzers. Entwurf durch `technical-director` nach Entscheidung des Nutzers vom 2026-12-14.
>
> **Nicht gelaufene Prüfschritte des Skills `/architecture-decision`:** Schritt 5.5 (Engine-Spezialist) und Schritt 5.6 (strategische TD-Prüfung als eigener Agent) liefen nicht, weil der Entwurf ohne Agent-Werkzeug entstand.

## Date

2026-12-14

## Last Verified

2026-12-14 — Entwurf. Export-Optionen im Editor-Binary 4.7.2 und der Service Worker aus `web_nothreads_release.zip` gelesen; Verhalten am Gerät nicht geprüft.

## Decision Makers

technical-director (Agent, Entwurf); Nutzer entscheidet über Accepted

## Summary

Die Home-Screen-App soll auch ohne Netz starten, und die Spikes haben keinen Service Worker geprüft. Diese ADR nutzt Godots eingebaute PWA-Option (Manifest, Icons, Service Worker mit Cache-first, Offline-Seite) ohne Cross-Origin-Isolation-Header und erlaubt ein Update nur an einem sicheren Punkt nach bestätigter Sicherung, nie automatisch mitten im Spiel.

## Engine Compatibility

| Field | Value |
|-------|-------|
| **Engine** | Godot 4.7.2 |
| **Domain** | Core (Plattform Web, Auslieferung) |
| **Layer** | Foundation |
| **Knowledge Risk** | HIGH — Web-Export nach dem Stichtag; PWA-Verhalten auf iOS nur aus Dokumentation, nicht gemessen |
| **References Consulted** | `docs/engine-reference/godot/modules/web-export.md` (Abschnitt PWA, `JavaScriptBridge.pwa_needs_update`, `pwa_update`, Signal `pwa_update_available`); `godot.service.worker.js` und `godot.offline.html` aus `web_nothreads_release.zip` (4.7.2); Spike-3-Notiz (Manifest, getrennter Speicher Tab/App); ADR-0002, ADR-0003 |
| **Post-Cutoff APIs Used** | Keine neue API aus 4.5 bis 4.7. Tragend: Export-Optionen `progressive_web_app/*` und `JavaScriptBridge.pwa_*` (dokumentiert für 4.7, im Web nicht gemessen). |
| **Verification Required** | O1 bis O5 unten. |

> **Geprüft am 2026-12-14 (Editor-Binary 4.7.2 und Exportvorlage):** Die Optionen `progressive_web_app/enabled`, `ensure_cross_origin_isolation_headers`, `offline_page`, `display`, `orientation`, `icon_144x144`, `icon_180x180`, `icon_512x512` und `background_color` existieren. Der Service Worker der Vorlage antwortet für Navigation und die exportierten Dateien zuerst aus dem Cache (Cache-first) und fällt bei fehlenden Dateien ohne Netz auf die Offline-Seite zurück. Der Cache-Name ist `<Projektname>-sw-cache-` plus `___GODOT_VERSION___`; womit der Export diesen Platzhalter füllt, ist **nicht** geprüft (O1). Der Update-Weg ruft `skipWaiting()`, `clients.claim()` und lädt alle Fenster neu.

## ADR Dependencies

| Field | Value |
|-------|-------|
| **Depends On** | ADR-0003 (Export-Presets, Single-Thread, HTTPS-Pflicht), ADR-0002 (Sicherung gilt erst nach `oncomplete`; ein Neuladen darf nur nach bestätigter Sicherung kommen) — beide Accepted; ADR-0009 (Shell bindet Manifest und Service Worker ein) und ADR-0012 (Cache-Header, Zertifikat) — beide **Proposed** |
| **Enables** | Offline-Start der Home-Screen-App; Einstieg-Anleitung (TR-einstieg-004) |
| **Blocks** | Stories zum Offline-Start und zur Update-Anzeige; Release-Build |
| **Ordering Note** | Erst ADR-0009 und ADR-0012 annehmen, dann diese ADR. |

## Context

### Problem Statement

Das Spiel ist für lange Partien in der Home-Screen-App gedacht (nur dort ist `persist()` wahr, Spike 3). Ohne Service Worker startet die App ohne Netz nicht. Mit Service Worker entsteht eine neue Gefahr: Ein Update lädt die Seite neu und könnte eine Sicherung abbrechen oder eine alte Seite mit einem neuen Build mischen.

### Current State

Spike 3 nutzte ein handgeschriebenes `manifest.json` ohne Service Worker; `progressive_web_app/enabled=false` in allen Spike-Presets. Ein Offline-Start wurde nie geprüft.

### Constraints

- Single-Thread-Export: keine COOP/COEP-Header nötig; der Service Worker darf sie nicht erzwingen.
- Service Worker laufen nur in einem sicheren Kontext; ein selbst signiertes Zertifikat muss auf dem iPhone voll vertraut sein (ADR-0012).
- Der Browser darf den PWA-Cache bei Platzmangel oder langer Nichtnutzung räumen (`web-export.md`).
- Tab und App haben getrennte Speicher und getrennte Caches (Spike 3).

### Requirements

- TR-einstieg-004: Manifest mit `display: standalone`, kein Install-Knopf.
- Kein Neuladen mitten in einer unbestätigten Sicherung (ADR-0002).

## Decision

1. **Godots PWA-Option** in allen Web-Presets: `progressive_web_app/enabled=true`, `display` = Standalone, `orientation` = Hochformat, `background_color` aus der Hausfarbe des Titels, drei Icons (144, 180, 512 px). `ensure_cross_origin_isolation_headers=false`, weil der Export einzelthreadig ist. Die Offline-Seite (`offline_page`) ist eine eigene, deutschsprachige HTML-Datei mit dem Hinweis, einmal mit Netz zu starten.
2. **Kein handgeschriebenes Manifest mehr.** Das Manifest aus dem Export ersetzt das Spike-Manifest. Fehlen dort Felder, die iOS braucht (z. B. `apple-touch-icon`), trägt die Shell aus ADR-0009 sie nach.
3. **Alles, was offline gebraucht wird, steht in der Dateiliste des Exports.** Eigenes JavaScript steht inline in der Shell (ADR-0009 §1); zusätzliche Dateien außerhalb des Exports gibt es nicht.
4. **Update nur an einem sicheren Punkt.** Der Host hört auf `JavaScriptBridge.pwa_update_available`. Er ruft `pwa_update()` nie selbst. Die Oberfläche zeigt einen ruhigen Hinweis („Neue Version bereit“). Erst wenn der Spieler ihn bestätigt, löst der Kern eine Sicherung aus; nach deren `oncomplete` ruft der Host `pwa_update()`. Ohne Bestätigung gilt die neue Version beim nächsten Kaltstart, sofern der Service Worker dann wechselt (O3). Text und Ort des Hinweises sind eine Design-Entscheidung und gehen als GDD-Folge an den Nutzer.
5. **Spielstände über Versionen hinweg** lädt ADR-0002 (Formatversion und Migration). Diese ADR fügt dort nichts hinzu, verlangt aber, dass jeder Release-Build einen Spielstand des Vorgängers lädt (Validierung unten).
6. **Cache-Name je Build.** Wechselt der Cache-Name nicht mit jedem Export (O1), setzt das Build-Skript aus ADR-0012 nach dem Export die Build-Kennung in den Cache-Namen des Service Workers. Das ist dann ein festgelegter Nachbearbeitungsschritt, keine Handarbeit.

## Alternatives Considered

### Alternative 1: Eigener Service Worker
- **Pro:** volle Kontrolle über Strategie und Update.
- **Contra:** mehr Code, eigene Dateiliste, eigene Fehler; Godots `pwa_*`-API passt dann nicht mehr.
- **Verworfen**, solange O1 bis O4 den eingebauten Weg bestätigen. Scheitert er, ist das der Rückfall.

### Alternative 2: Kein Service Worker, nur Manifest (Stand Spike 3)
- **Pro:** nichts kann veralten.
- **Contra:** kein Start ohne Netz; die App wirkt auf dem Schiff oder in der Bahn kaputt.
- **Verworfen**, bleibt aber Rückfall, falls der Service Worker auf iOS mehr schadet als nützt.

### Alternative 3: Automatisches Update sofort
- **Contra:** Neuladen mitten in einer Sicherung; widerspricht ADR-0002.
- **Verworfen.**

## Consequences

### Positive
- Start ohne Netz nach dem ersten Laden; schneller Start aus dem Cache.
- Kaum eigener Code; Godot pflegt Dateiliste und Update-API.

### Negative
- Ein alter Build kann länger laufen, wenn der Spieler das Update nie bestätigt.
- Bei geräumtem Cache startet die App ohne Netz nicht (dann Offline-Seite).
- Der Service Worker macht Fehler im Cache hartnäckig; das Build-Skript muss den Cache-Namen sicher wechseln.

## Risks

- **Cache-Name wechselt nicht je Build** (O1). *Gegenmaßnahme:* Nachbearbeitung im Build-Skript (Entscheidung 6).
- **iOS registriert den Service Worker bei nicht voll vertrautem Zertifikat nicht** (O4). *Gegenmaßnahme:* Zertifikat aus einer lokalen Zertifizierungsstelle, die auf dem iPhone als vertrauenswürdig aktiviert ist (ADR-0012).
- **`pwa_update()` lädt die Seite neu, bevor der Host weitermachen kann.** *Gegenmaßnahme:* Aufruf erst nach `oncomplete`.

## Offene Punkte (Prüfvorgaben)

| Nr | Frage | Prüfweg |
|---|---|---|
| O1 | Womit füllt der Export `___GODOT_VERSION___` im Service Worker: Engine-Version oder Wert je Export? | Zweimal exportieren und den Cache-Namen vergleichen (`diff` der beiden `index.service.worker.js`) |
| O2 | Startet die Home-Screen-App im Flugmodus nach einem Start mit Netz? Und nach einem Neustart des iPhone? | Gerätelauf |
| O3 | Wechselt der Service Worker in der iOS-App bei einem Kaltstart ohne `pwa_update()`? Meldet `pwa_update_available` das neue Build? | Gerätelauf mit zwei Builds |
| O4 | Registriert Safari den Service Worker mit dem Testzertifikat aus der lokalen Zertifizierungsstelle? | Gerätelauf |
| O5 | Fügt der Export `apple-touch-icon` und Status-Leisten-Meta ein, oder muss die Shell das tun? | Export ansehen |

## GDD Requirements Addressed

| GDD System | Requirement | How This ADR Addresses It |
|------------|-------------|--------------------------|
| einstieg.md | TR-einstieg-004: Manifest mit `display: standalone`, kein Install-Knopf | Entscheidung 1 und 2 |
| spielstand.md | Sicherung gilt nach `oncomplete` (ADR-0002) | Entscheidung 4: Update erst nach bestätigter Sicherung |

## Performance Implications

- **Load Time**: Start aus dem Cache statt Netz (Spike: 784 ms aus dem HTTP-Cache; mit Service Worker zu messen).
- **Speicher**: Der Cache hält eine Kopie des Builds (gzip etwa 10 MB, unkomprimiert etwa 40 MB laut `project.yaml`); zählt gegen das Speicherkontingent des Ursprungs.
- **Network**: Nach dem ersten Laden nur die Prüfung des Service Workers.

## Migration Plan

Kein Bestandscode. Spike-Manifest bleibt im Spike.

**Rollback plan**: `progressive_web_app/enabled=false` und ein Manifest in der Shell (Stand Spike 3). Ein bereits installierter Service Worker muss dann mit einem leeren Ersatz-Worker abgemeldet werden; das Build-Skript hält dafür eine Vorlage bereit.

## Validation Criteria

- O1 bis O5 geprüft.
- Offline-Start am iPhone in der App gelungen.
- Update-Test: Build N läuft, Build N+1 wird ausgeliefert; ohne Bestätigung kein Neuladen; mit Bestätigung erst Sicherung (`oncomplete`), dann Neuladen; Spielstand von N lädt in N+1.

## Related

- ADR-0002, ADR-0003 §1, ADR-0009 §1, ADR-0012
- `docs/engine-reference/godot/modules/web-export.md` (PWA)

## Review 2026-12-14 (godot-specialist)

Prüfung gegen die Exportvorlage 4.7.2 (`godot.service.worker.js`, `godot.js`, `godot.html`) und zwei Probe-Exporte eines leeren Projekts mit `progressive_web_app/enabled=true` im Scratchpad. Kein Gerätelauf. Zeilenangaben beziehen sich auf den Stand vor diesem Abschnitt.

**Urteil: CONCERNS.** Der eingebaute PWA-Weg ist richtig gewählt. Zwei Lücken im Update- und Offline-Weg (K1, K2) müssen vor Accepted in die ADR.

### Belegt (Export- bzw. Quelltextprobe, nicht am Gerät)
- **O1 beantwortet:** Zwei Exporte nacheinander ergaben `CACHE_VERSION = '1797274878|2050022'` und `'1797274882|2117870'`. Der Wert wechselt je Export (Zeitstempel), nicht nur mit der Engine-Version. Entscheidung 6 (Z. 79) und ADR-0012 §1 Schritt 3 (Cache-Name nachbearbeiten) sind damit **nicht nötig**; Empfehlung: Entscheidung 6 auf „entfällt, O1 belegt“ setzen. Folge: Jeder Export, auch ohne Änderung, erzeugt ein Update.
- **O5 teilweise beantwortet:** Der Export fügt `<link rel="apple-touch-icon" href="index.apple-touch-icon.png"/>` und `<link rel="manifest" href="index.manifest.json">` über `$GODOT_HEAD_INCLUDE` ein. Meta-Tags für die Statusleiste (`apple-mobile-web-app-status-bar-style`) fügt er **nicht** ein; die Shell aus ADR-0009 muss sie bei Bedarf setzen.
- Manifest aus dem Export: `display: standalone` (`progressive_web_app/display=1`), `orientation: portrait` (`=2`), `start_url: ./index.html`, drei Icons. TR-einstieg-004 ist damit technisch gedeckt.
- Registrierung: `index.js` ruft `navigator.serviceWorker.register` nach `callMain` (nicht die Shell). `install` ruft **kein** `skipWaiting`; ein neuer Worker wartet, bis `pwa_update()` die Nachricht `update` schickt oder kein Fenster mehr offen ist. `pwa_update()` tut nichts (Rückgabe 1), solange `GodotPWA.hasUpdate` falsch ist. Das passt zu Entscheidung 4.
- `JavaScriptBridge.pwa_update_available`, `pwa_needs_update`, `pwa_update` existieren in 4.7.2 (`ClassDB`).

### Befunde
- **K1, Offline nach Update (Entscheidung 4 und O2/O3):** Der Worker lädt bei `install` nur `CACHED_FILES` (`index.html`, `index.js`, Offline-Seite, Icons, Worklets). `index.wasm` und `index.pck` stehen nur in `CACHEABLE_FILES` und kommen erst beim ersten Abruf in den Cache. `activate` löscht den alten Cache samt altem `.wasm`/`.pck`. Wird der neue Worker aktiv, während kein Netz da ist (etwa Kaltstart der App im Flugmodus nach einem im Hintergrund geladenen Update), fehlen `.wasm` und `.pck`, und der Start endet auf der Offline-Seite. Die ADR muss das als Risiko führen und O2/O3 um genau diesen Fall erweitern. Gegenmaßnahme prüfen: nach `pwa_update()` mit Netz sofort neu laden (geschieht durch `pwa_update`), und den Fall „Update wartet, Kaltstart offline“ am Gerät testen.
- **K2, Zeitpunkt des Signals (Entscheidung 4, Z. 77):** `pwa_update_available` meldet auch einen beim Start schon wartenden Worker, aber asynchron über `getRegistration()`. Verbindet der Host das Signal erst spät, kann die Meldung verloren gehen. Der Host sollte im `_ready` zusätzlich einmal `pwa_needs_update()` abfragen. Bitte in Entscheidung 4 aufnehmen.
- **K3, Startadresse:** Der Worker beantwortet Navigation nur dann sicher offline, wenn die URL im Cache liegt. Mit vollem Cache und Aufruf über `/` statt `index.html` gibt es keinen Rückfall auf die Offline-Seite (der Rückfall greift nur, wenn Cache-Einträge fehlen). Die App startet über `start_url: ./index.html` und ist damit gedeckt; für den Tab sollte die Anleitung `…/index.html` nennen oder der Server `/` auf `index.html` umleiten. **Ungeprüft am Gerät.**
- **Hinweis:** `pwa_update()` lädt alle Fenster desselben Ursprungs neu, auch einen zweiten Tab („woanders geöffnet“ nach ADR-0002). Entscheidung 4 sichert nur das eigene Fenster. Die ADR sollte festhalten, dass ein zweites Fenster nie schreibt (ADR-0002), sonst ist das eine Lücke.
- **Abhängigkeit:** Hängt an ADR-0009 (Shell) und ADR-0012 (Zertifikat, Header), beide Proposed; die Reihenfolge in Z. 48 ist richtig.
- Aussagen zu iOS (Cache-Räumung, Registrierung mit lokaler Zertifizierungsstelle) sind **ungeprüft** (O2–O4).

### Korrigiert
Nichts. Keine falschen API- oder Optionsnamen gefunden.

### Empfehlung
CONCERNS. Vor Accepted K1 und K2 einarbeiten, Entscheidung 6 auf „entfällt“ setzen (O1 belegt) und O5 als teilweise beantwortet vermerken. Danach Gerätelauf O2–O4.
