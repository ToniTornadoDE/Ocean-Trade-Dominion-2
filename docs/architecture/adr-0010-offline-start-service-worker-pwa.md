# ADR-0010: Offline-Start, Service Worker und PWA-Manifest

## Status

Accepted

> **Accepted am 2026-12-19 durch den Nutzer** (ausdrückliche Bestätigung im Chat, „Ja, alle drei“ für ADR-0009, ADR-0010 und ADR-0012). Die unten genannten Prüfschritte 5.5 und 5.6 liefen vor der Annahme nicht und bleiben als Folgearbeit offen.

> **Wer den Status ändern darf:** der Nutzer, oder `technical-director` auf ausdrückliche Bestätigung des Nutzers. Entwurf durch `technical-director` nach Entscheidung des Nutzers vom 2026-12-14.
>
> **Nicht gelaufene Prüfschritte des Skills `/architecture-decision`:** Schritt 5.5 (Engine-Spezialist) und Schritt 5.6 (strategische TD-Prüfung als eigener Agent) liefen nicht, weil der Entwurf ohne Agent-Werkzeug entstand.

## Date

2026-12-14

## Last Verified

2026-12-23 — Nachtrag Build-Kennung statt Prüfsumme für HTML-Seiten (Entscheidung 7, Risks; Anlass: Der Proxy vor der öffentlichen Adresse ändert die `index.html` bei jedem Abruf, Story web-plattform/011). Status bleibt Accepted; vom Nutzer am 2026-12-23 freigegeben („Ja, Build-Kennung“). Geprüft mit echten Builds in Chrome gegen einen lokalen Server, der HTML bei jedem Abruf ändert; nicht über die öffentliche Adresse und nicht am Gerät.

2026-12-23 — Nachtrag Prüfsummen und lückenhafter Cache (Entscheidungen 4 und 7, Rollback plan, Risks; Anlass: Der Worker der Vorlage mischte im Chromium-Test Dateien zweier Builds, Story web-plattform/011). Status bleibt Accepted; vom Nutzer am 2026-12-23 freigegeben („Alle Empfehlungen“ auf die Frage, ob jedes Update per Prüfsumme geprüft wird). Geprüft mit Attrappen in Chromium, nicht mit einem echten Build und nicht am Gerät.

2026-12-23 — Nachtrag Übergang ohne Service Worker (Entscheidung 2, Migration Plan; Anlass: Die Live-Seite braucht App-Name, Symbol und App-Modus, der Service Worker ist noch nicht gebaut). Status bleibt Accepted; vom Nutzer am 2026-12-23 freigegeben („Ja, nachtragen“). Am Gerät nicht geprüft.

2026-12-14 — Überarbeitung nach dem Review (godot-specialist): Service Worker der Vorlage erneut gelesen (`CACHED_FILES` aus `___GODOT_CACHE___`, `CACHEABLE_FILES` aus `___GODOT_OPT_CACHE___`, `install` lädt nur `CACHED_FILES`). Zuvor am selben Tag Entwurf: Export-Optionen im Editor-Binary 4.7.2 und der Service Worker aus `web_nothreads_release.zip` gelesen; Verhalten am Gerät nicht geprüft.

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
| **Verification Required** | O2 bis O6 unten (O1 belegt, O5 teilweise). |

> **Geprüft am 2026-12-14 (Editor-Binary 4.7.2 und Exportvorlage):** Die Optionen `progressive_web_app/enabled`, `ensure_cross_origin_isolation_headers`, `offline_page`, `display`, `orientation`, `icon_144x144`, `icon_180x180`, `icon_512x512` und `background_color` existieren. Der Service Worker der Vorlage antwortet für Navigation und die exportierten Dateien zuerst aus dem Cache (Cache-first) und fällt bei fehlenden Dateien ohne Netz auf die Offline-Seite zurück. Der Cache-Name ist `<Projektname>-sw-cache-` plus `___GODOT_VERSION___`; der Export füllt den Platzhalter mit einem Wert je Export (O1, im Review belegt). Der Update-Weg ruft `skipWaiting()`, `clients.claim()` und lädt alle Fenster neu.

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
   - **Nachtrag 2026-12-23, Übergang bis zum Service Worker:** Solange der Service Worker nicht gebaut ist, bleibt `progressive_web_app/enabled=false`. Bis dahin gilt ein handgeschriebenes Manifest: `web/pwa/index.manifest.json` mit den Icons 144, 180 und 512 px im selben Ordner. Die Shell `web/shell.html` bindet es ein, `tools/build/web-build.sh` kopiert Manifest und Icons in den Bau und bricht ab, wenn der Link oder ein Icon fehlt. Werte wie im Export: `display: standalone`, `orientation: portrait`, `start_url: ./index.html`.
   - **Folge:** Die App startet in dieser Zeit nicht ohne Netz.
   - **Ende des Übergangs:** Wer die PWA-Option nach Entscheidung 1 einschaltet, entfernt im selben Schritt den Manifest-Link aus der Shell und das handgeschriebene Manifest. Danach gilt Entscheidung 2 wieder ohne Ausnahme.
3. **Alles, was offline gebraucht wird, steht in der Dateiliste des Exports.** Eigenes JavaScript steht inline in der Shell (ADR-0009 §1); zusätzliche Dateien außerhalb des Exports gibt es nicht.
4. **Update nur an einem sicheren Punkt.** Der Host hört auf `JavaScriptBridge.pwa_update_available`. Er ruft `pwa_update()` nie selbst. Die Oberfläche zeigt einen ruhigen Hinweis („Neue Version bereit“). Erst wenn der Spieler ihn bestätigt, löst der Kern eine Sicherung aus; nach deren `oncomplete` ruft der Host `pwa_update()`. Ohne Bestätigung gilt die neue Version beim nächsten Kaltstart, sofern der Service Worker dann wechselt (O3). Text und Ort des Hinweises sind eine Design-Entscheidung und gehen als GDD-Folge an den Nutzer.
   - **Abfrage beim Start (Review K2):** Der Host fragt zusätzlich im `_ready` einmal `JavaScriptBridge.pwa_needs_update()` ab. `pwa_update_available` meldet einen beim Start schon wartenden Worker asynchron über `getRegistration()`; ist das Signal da noch nicht verbunden, geht die Meldung verloren. Beide Wege führen in denselben Hinweis, und der Hinweis erscheint höchstens einmal.
   - **Nachtrag 2026-12-23, „Was ist neu“** (Einstieg Regel 14, vom Nutzer freigegeben): „Neue Version bereit“ kommt vor dem Update, „Was ist neu“ nach dem Neustart. Beide sind getrennt.
   - **Zweites Fenster:** `pwa_update()` lädt alle Fenster desselben Ursprungs neu, auch ein zweites Fenster („woanders geöffnet“). Das ist zulässig, weil ein zweites Fenster nach ADR-0002 nie schreibt (nach gescheitertem Beanspruchen kein Schreiben bis zum Neuladen, ADR-0002 §17). Es verliert also keine Sicherung.
5. **Spielstände über Versionen hinweg** lädt ADR-0002 (Formatversion und Migration). Diese ADR fügt dort nichts hinzu, verlangt aber, dass jeder Release-Build einen Spielstand des Vorgängers lädt (Validierung unten).
6. **Cache-Name je Build — entfällt.** O1 ist beantwortet: Der Export füllt `CACHE_VERSION` mit einem Wert je Export (zwei Probe-Exporte: `'1797274878|2050022'` und `'1797274882|2117870'`). Das Build-Skript schreibt keinen Cache-Namen. Folge: Jeder Export, auch ohne Änderung, erzeugt ein Update.
7. **`index.wasm` und `index.pck` beim Install vorladen (Review K1).** Der Worker der Vorlage lädt bei `install` nur `CACHED_FILES` (`index.html`, `index.js`, Offline-Seite, Icons, Worklets). `index.wasm` und `index.pck` stehen nur in `CACHEABLE_FILES` und kommen erst beim ersten Abruf in den Cache; `activate` löscht den alten Cache. Wird ein neuer Worker ohne Netz aktiv (etwa: Update im Hintergrund installiert, App geschlossen, Kaltstart im Flugmodus), fehlen beide Dateien, und der Start endet auf der Offline-Seite.
   - **Keine Export-Option dafür.** Die geprüfte Liste der Optionen `progressive_web_app/*` (oben) enthält keine Option, weitere Dateien beim Install zu laden. Geprüft ist nur diese Liste und der Worker der Vorlage, nicht der Quelltext des Exporters.
   - **Eigener Schritt:** Das Build-Skript (ADR-0012 §1 Schritt 4) hängt nach dem Export `"index.wasm"` und `"index.pck"` an die Liste `CACHED_FILES` in `index.service.worker.js` an, **vor** der Kompression, damit `.br` und `.gz` die Änderung enthalten. Findet es die Zeile nicht genau einmal, bricht es ab.
   - **Wirkung:** Ein neuer Worker gilt erst als installiert, wenn beide Dateien geladen sind (`cache.addAll` scheitert sonst als Ganzes). Scheitert der Download, bleibt der alte Worker mit vollständigem Cache aktiv.
   - **Kosten:** Das Update lädt den ganzen Build im Hintergrund (etwa 10 MB komprimiert). Während der Installation liegen alter und neuer Cache nebeneinander, kurz etwa 80 MB unkomprimiert im Speicherkontingent.
   - **Bewusster Widerspruch zu ADR-0012 K3:** Dort entfällt die Nachbearbeitung des Cache-Namens. Dieser Schritt ist die einzige verbleibende Nachbearbeitung einer Exportdatei; er ist eng (eine Zeile), prüft sich selbst und ist an O6 gebunden. Scheitert O6, ist der Rückfall Alternative 1 (eigener Service Worker).
   - **Nachtrag 2026-12-23, Prüfsumme je Datei:** Vorladen allein verhindert keine Mischung. Wechselt der Server während der Installation von Build B auf Build C, legt der Worker der Vorlage Dateien aus B und C in denselben Cache, und der nächste Start läuft damit. Das Build-Skript schreibt deshalb die SHA-256-Summe jeder Datei aus `CACHED_FILES` in den Worker. `install` lädt jede Datei mit `new Request(datei, { cache: 'no-cache', integrity: 'sha256-…' })`. Passt eine Datei nicht zu ihrem Build, scheitert die Installation, und der alte Build läuft weiter. Beim nächsten Update-Abgleich versucht es der Browser neu.
   - **Nachtrag 2026-12-23, Build-Kennung für HTML-Seiten:** Für die Startseite `index.html` und die Offline-Seite `index.offline.html` gilt die Prüfsumme aus dem vorigen Punkt nicht mehr. Der Proxy vor der öffentlichen Adresse fügt bei jedem Abruf ein eigenes Skript in HTML-Seiten ein; vier Abrufe der `index.html` hatten vier verschiedene Summen. Die Installation wäre dort immer gescheitert, und das Spiel hätte nie ohne Netz gestartet.
     - Das Build-Skript schreibt in beide Seiten `<meta name="otd-build" content="<Build-Kennung>">`. `install` lädt sie mit `cache: 'no-cache'` und prüft, ob genau die Kennung seines Builds darin steht. Fehlt sie oder ist sie anders, scheitert die Installation, und der alte Build läuft weiter.
     - Alle anderen Dateien behalten ihre Prüfsumme. Die Seiten werden zuerst geprüft; bei einer falschen Kennung kommt keine Datei in den Cache.
     - **Folge, vom Nutzer angenommen:** Eine Änderung am Inhalt dieser zwei Seiten bei gleicher Kennung fällt nicht auf. Im Cache liegt die Seite samt dem Einschub des Proxys.
   - **Nachtrag 2026-12-23, lückenhafter Cache:** Fehlt beim Start eine Datei im Cache, holt der Worker der Vorlage nur die fehlenden Dateien vom Server und mischt sie mit den alten. Stattdessen verwirft der Worker dann seinen ganzen Cache und lädt alles vom Server. Der Spielstand ist davon nicht berührt; er liegt in IndexedDB, nicht im Cache.
     - **Folge:** Danach startet das Spiel nicht mehr ohne Netz, bis das nächste Update installiert ist. Mit Netz startet es normal.
     - Fehlt eine Datei und es gibt kein Netz, erscheint wie bisher die Offline-Seite, und der Cache bleibt liegen.
   - **Umfang der Nachbearbeitung:** Das Build-Skript ändert damit drei Stellen im Worker statt einer: die Liste `CACHED_FILES`, das `addAll` in `install` und den Zweig für fehlende Dateien. Kommt eine Stelle nicht genau einmal vor, bricht es ab.
   - **Nicht abgedeckt:** Der allererste Start läuft ohne Worker. Wechselt der Server genau während dieses Ladens den Build, kann dieser eine Start gemischt sein. Das ist auch ohne Service Worker so; Neuladen behebt es.
8. **Startadresse (Review K3).** Der Worker beantwortet eine Navigation nur sicher offline, wenn die URL im Cache liegt; `/` liegt dort nicht. Die App startet über `start_url: ./index.html` aus dem Export und ist damit gedeckt. Für den Tab nennt die Anleitung (Einstieg) die Adresse mit `/index.html`, und der Server leitet `/` auf `/index.html` weiter (ADR-0012 §2).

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
- Der Service Worker macht Fehler im Cache hartnäckig. Der Cache-Name wechselt je Export (O1); ein Fehler bleibt also nur bis zum nächsten bestätigten Update.
- Der Vorcache-Schritt (Entscheidung 7) ist eine Nachbearbeitung einer Exportdatei und muss bei jeder Engine-Aktualisierung abgeglichen werden.

## Risks

- **`index.wasm` und `index.pck` fehlen offline nach einem Update** (Review K1). Ohne Vorcache kommen beide erst beim ersten Abruf in den Cache, und `activate` löscht den alten Cache. *Gegenmaßnahme:* Vorcache im Build-Skript (Entscheidung 7); Testfall O6.
- **Dateien zweier Builds gemischt** (Nachtrag 2026-12-23). *Gegenmaßnahme:* Prüfsumme je Datei, Build-Kennung für die zwei HTML-Seiten und Verwerfen eines lückenhaften Caches (Entscheidung 7).
- **Zurückschalten auf ein Release ohne Worker-Datei wirkt nicht** (Nachtrag 2026-12-23). Antwortet der Server auf `index.service.worker.js` mit 404, bleibt der installierte Worker aktiv und liefert weiter den neuen Build. *Gegenmaßnahme:* Ersatz-Worker in jedem Build ohne PWA-Option, ausgeliefert vor dem ersten Build mit Worker (Rollback plan).
- **Update-Meldung geht beim Start verloren** (Review K2). *Gegenmaßnahme:* Abfrage `pwa_needs_update()` im `_ready` (Entscheidung 4).
- **iOS registriert den Service Worker bei nicht voll vertrautem Zertifikat nicht** (O4). *Gegenmaßnahme:* Zertifikat aus einer lokalen Zertifizierungsstelle, die auf dem iPhone als vertrauenswürdig aktiviert ist (ADR-0012).
- **`pwa_update()` lädt die Seite neu, bevor der Host weitermachen kann.** *Gegenmaßnahme:* Aufruf erst nach `oncomplete`.

## Offene Punkte (Prüfvorgaben)

| Nr | Frage | Prüfweg |
|---|---|---|
| O1 | **Beantwortet (Review 2026-12-14):** Wert je Export, nicht nur die Engine-Version. Entscheidung 6 entfällt. | Zwei Probe-Exporte, `diff` der Worker |
| O2 | Startet die Home-Screen-App im Flugmodus nach einem Start mit Netz? Und nach einem Neustart des iPhone? Startet der Tab über `/` (Weiterleitung) und über `/index.html` offline? | Gerätelauf |
| O3 | Wechselt der Service Worker in der iOS-App bei einem Kaltstart ohne `pwa_update()`? Meldet `pwa_update_available` das neue Build? Erscheint der Hinweis auch, wenn der neue Worker schon beim Start wartet (Abfrage im `_ready`)? | Gerätelauf mit zwei Builds |
| O4 | Registriert Safari den Service Worker mit dem Testzertifikat aus der lokalen Zertifizierungsstelle? | Gerätelauf |
| O5 | **Teilweise beantwortet (Review 2026-12-14):** Der Export fügt `apple-touch-icon` und den Manifest-Link über `$GODOT_HEAD_INCLUDE` ein, aber kein `apple-mobile-web-app-status-bar-style`. Offen: Braucht die App das Meta (Darstellung der Statusleiste); dann setzt es die Shell aus ADR-0009. | Gerätelauf, Statusleiste in der App ansehen |
| O6 | **wasm/pck beim Install gecacht?** Build N mit Netz starten, Build N+1 ausliefern, App starten, bis der neue Worker installiert ist, App schließen, Flugmodus, Kaltstart. Erwartet: Build N+1 startet ohne Offline-Seite. Gegenprobe ohne Vorcache-Schritt: Start endet auf der Offline-Seite. Zusätzlich: Scheitert der Download im Install (Netz mitten im Update trennen), startet Build N weiter offline. | Gerätelauf mit zwei Builds; vorher B7 aus ADR-0012 |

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

Kein Bestandscode. Spike-Manifest bleibt im Spike. Seit dem Nachtrag 2026-12-23 gibt es das Übergangs-Manifest `web/pwa/index.manifest.json`; es entfällt mit dem Einschalten der PWA-Option (Entscheidung 2).

**Rollback plan**: `progressive_web_app/enabled=false` und ein Manifest in der Shell (Stand Spike 3). Ein bereits installierter Service Worker muss dann mit einem leeren Ersatz-Worker abgemeldet werden; das Build-Skript hält dafür eine Vorlage bereit.

**Nachtrag 2026-12-23, Ersatz-Worker:**

- Jeder Build ohne PWA-Option liefert den Ersatz-Worker als `index.service.worker.js` aus. Geräte ohne Worker laden die Datei nie, weil dieser Build nichts registriert.
- Der Ersatz-Worker übernimmt sofort (`skipWaiting`), löscht nur Caches mit dem Namen des Spiels und meldet sich ab. Er hat kein `fetch`, lädt keine Seite neu und greift nicht auf Spielstände zu.
- Reihenfolge: Ein Build mit Ersatz-Worker und ohne PWA-Option muss live gewesen sein, bevor der erste Build mit Service Worker live geht. Nur auf diesen und spätere Releases wirkt ein Zurückschalten. Der Spieler sieht den alten Build ab dem zweiten Start.

## Validation Criteria

- O2 bis O6 geprüft (O1 belegt).
- Testfall „Update wartet, Kaltstart offline“ (O6) am iPhone in der App bestanden.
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

## Überarbeitung 2026-12-14

Überarbeitung durch `technical-director` nach dem Review oben; Nutzervorgabe vom 2026-12-14: alle Empfehlungen übernehmen. Status bleibt **Proposed**.

- **K1 (wasm/pck offline nach Update):** Neues Risiko und neuer Testfall O6. Eine Export-Option zum Vorladen gibt es nach der geprüften Optionsliste nicht. Neue Entscheidung 7: eigener Vorcache-Schritt im Build-Skript (ADR-0012 §1 Schritt 4), vor der Kompression, mit Abbruch bei unerwartetem Worker. Das ist eine bewusste Ausnahme zum Wegfall der Nachbearbeitung in ADR-0012 K3.
- **K2 (Signal-Zeitpunkt):** Entscheidung 4 verlangt zusätzlich die Abfrage `pwa_needs_update()` im `_ready`; O3 prüft den Fall.
- **K3 (Startadresse):** Neue Entscheidung 8: App über `start_url: ./index.html`, Tab-Anleitung mit `/index.html`, Server leitet `/` auf `/index.html` weiter (ADR-0012 §2); O2 erweitert.
- **Entscheidung 6** auf „entfällt“ gesetzt, weil O1 beantwortet ist; Risiko und Folge angepasst.
- **O5** als teilweise beantwortet vermerkt.
- **Hinweis zweites Fenster:** in Entscheidung 4 festgehalten, gestützt auf ADR-0002 §17.
- **Weiter offen:** O2, O3, O4, O6 und der Rest von O5 (alle Gerätelauf). Die Presets tragen heute `progressive_web_app/enabled=false`; das Umstellen ist Story-Arbeit.
