# Story 011: Offline-Start mit Service Worker und sicherem Update

> **Epic**: Web-Plattform
> **Status**: In Progress (Ersatz-Worker und Build-Schritt fertig; die PWA-Option bleibt aus, bis ein Bau mit Ersatz-Worker live war)
> **Layer**: Foundation
> **Type**: Integration
> **Estimate**: M (etwa 1 bis 2 Tage; dazu der Gerätelauf durch den Nutzer)
> **Manifest Version**: 2026-12-19
> **Last Updated**: 2026-12-23 (angelegt; Worker der Vorlage mit Attrappen geprüft, Nachtrag zu ADR-0010 freigegeben und eingetragen; Build-Kennung und Ersatz-Worker umgesetzt, Browser-Lauf mit echten Bauen grün)

## Context

**GDD**: `design/gdd/einstieg.md` (App auf dem Home-Bildschirm), `design/gdd/spielstand.md` (Sicherung gilt nach `oncomplete`)
**Requirement**: TR-einstieg-004 (Manifest aus dem Export); der Offline-Start selbst hat keine eigene TR-ID und folgt aus ADR-0010

Die App startet heute nicht ohne Netz. Der Export kann einen Service Worker mitliefern, `progressive_web_app/enabled` steht aber in allen Presets auf `false`, und es gilt das Übergangs-Manifest `web/pwa/index.manifest.json`.

**ADR Governing Implementation**: ADR-0010 (Entscheidungen 1, 2, 4, 7, 8, Rollback plan), ADR-0012 §1 und §2 (Build, Header), ADR-0002 (Sicherung), ADR-0009 §1 und §2 (Shell, Port)
**ADR Decision Summary**: Godots PWA-Option mit Cache-first; `index.wasm` und `index.pck` beim Install vorladen; Update nur nach Bestätigung und bestätigter Sicherung, sonst beim nächsten Kaltstart; ein leerer Ersatz-Worker schaltet einen installierten Worker wieder ab.
**ADR Version**: 2026-12-23

**Engine**: Godot 4.7.2 | **Risk**: HIGH (PWA-Verhalten auf iOS nicht gemessen, O2 bis O6)

---

## Acceptance Criteria

- [ ] **AC-1 Export.** Alle Web-Presets exportieren mit `progressive_web_app/enabled=true`, Standalone, Hochformat, drei Icons, deutscher Offline-Seite und `ensure_cross_origin_isolation_headers=false`. Manifest-Link in der Shell und handgeschriebenes Manifest entfallen im selben Schritt (Entscheidungen 1 und 2).
- [ ] **AC-2 Offline.** Nach einem Start mit Netz startet das Spiel bei abgeschaltetem Server und zeigt dieselbe Welt.
- [ ] **AC-3 Vorladen.** Ein neuer Worker gilt erst als installiert, wenn alle Dateien seines Baus geladen sind. Scheitert eine, startet der alte Bau weiter, auch ohne Netz (Entscheidung 7).
- [ ] **AC-4 Nie gemischt.** Ein Start mit aktivem Worker verwendet nur Dateien eines Baus. Das gilt auch, wenn der Server während der Installation auf einen dritten Bau wechselt und wenn eine Datei im Cache fehlt. (ADR-0010 Entscheidung 7, Nachtrag 2026-12-23)
- [ ] **AC-5 Update ohne Bestätigung.** Bau A läuft, Bau B wird ausgeliefert: kein Neuladen von selbst. Nach dem Schließen aller Fenster startet B, auch ohne Netz (Entscheidung 4, O6).
- [ ] **AC-6 Update mit Bestätigung.** Der Host meldet ein wartendes Update höchstens einmal, über `pwa_update_available` oder die Abfrage `pwa_needs_update()` im `_ready`. Nach der Bestätigung kommt erst die Sicherung mit `oncomplete`, dann `pwa_update()`. Scheitert die Sicherung, gibt es kein Update.
- [ ] **AC-7 Spielstand.** Der Stand aus Bau A lädt in Bau B. Der Worker liest und löscht nie IndexedDB oder `localStorage`.
- [ ] **AC-8 Zurück.** Wechsel von B zurück auf A gelingt mit und ohne Service Worker in A.
- [ ] **AC-9 Abschalten.** Der Ersatz-Worker löscht nur die Caches des Spiels und meldet sich ab. Er lädt keine Seite neu und berührt keinen Spielstand. Ein Bau ohne PWA-Option liefert ihn als `index.service.worker.js` aus. Die Schritte stehen in `tools/deploy/README.md`, bevor ein Bau mit Worker live geht.
- [ ] **AC-10 Gerät.** O2 bis O6 aus ADR-0010 am iPhone. Diesen Lauf macht der Nutzer. Stand: nicht gemessen.

---

## Befund 2026-12-23: Worker der Vorlage mit Attrappen

Geprüft in Chromium gegen einen lokalen Server mit den Headern aus dem nginx-Entwurf: Worker aus `web_nothreads_release.zip` (4.7.2) mit dem Vorcache aus Entscheidung 7, kleine Textdateien statt eines echten Baus. Kein Godot-Bau, kein iOS.

| Fall | Ergebnis |
|---|---|
| Start ohne Server nach einem Start mit Netz | startet |
| A nach B | erster Start zeigt A, B wartet; nächster Start zeigt B, auch ohne Server |
| B zurück nach A, A mit Worker | nach zwei Starts läuft A |
| B zurück nach A, A ohne Datei `index.service.worker.js` | **bleibt dauerhaft auf B** (404 ersetzt den Worker nicht) |
| B zurück nach A, A mit Ersatz-Worker | erster Start B, zweiter A; Worker und Caches weg, `localStorage` bleibt |
| Eine Datei von B fehlt beim Install | A läuft weiter, auch ohne Server |
| Server wechselt während der Installation von B auf C | **gemischt**: nächster Start mit `index.html`, `index.js`, `index.wasm` aus B und `index.pck` aus C |
| `index.pck` fehlt im Cache von A, Server hat B | **gemischt**: `index.html` und `index.pck` aus B, Rest aus A |
| Erster Start ohne Worker, Server wechselt beim Laden | gemischt für diesen Start; besteht schon heute, unabhängig vom Worker |

Mit den zwei Ergänzungen aus dem Vorschlag unten liefen die beiden Mischfälle mit Worker ohne Mischung, alle übrigen Fälle unverändert.

## Offene Entscheidungen

1. **Erledigt: Nachtrag zu ADR-0010, Entscheidung 7**, vom Nutzer am 2026-12-23 freigegeben. Das Build-Skript ändert zwei weitere Stellen im exportierten Worker und bricht ab, wenn eine nicht genau einmal vorkommt:
   - `install` lädt jede Datei außer den zwei HTML-Seiten (Punkt 4) mit ihrer SHA-256-Prüfsumme (`new Request(datei, { cache: 'no-cache', integrity: … })`). Passt eine Datei nicht zum Bau, scheitert die Installation, und der alte Bau bleibt.
   - Fehlt beim Start eine Datei im Cache, verwirft der Worker seinen ganzen Cache und lädt alles vom Server. Ohne Netz erscheint wie bisher die Offline-Seite. Danach startet das Spiel erst mit dem nächsten Update wieder offline.
2. **Hinweis „Neue Version bereit“** (AC-6): Text und Ort entscheidet der Nutzer (ADR-0010 Entscheidung 4). Ohne Hinweis gilt der neue Bau beim nächsten Kaltstart.
3. **Reihenfolge der Auslieferung** (AC-9): Zuerst geht ein Bau ohne PWA-Option mit Ersatz-Worker live. Nur auf ihn und spätere Baue lässt sich zurückschalten; ältere Releases ohne diese Datei holen Geräte mit Worker nicht zurück.

4. **Erledigt: Build-Kennung statt Prüfsumme für `index.html` und Offline-Seite** (AC-3, AC-4, Befund 2026-12-23). Cloudflare fügt bei jedem Abruf ein eigenes Skript in die `index.html` ein. Vier Abrufe über die öffentliche Adresse hatten vier verschiedene Summen (22 268 statt 21 154 Byte), auch mit den Kopfzeilen eines Worker-Abrufs; `index.js`, Manifest und Icon kamen unverändert an. Mit einer Prüfsumme über die ganze Datei schlüge die Installation live jedes Mal fehl, und das Spiel startete nie ohne Netz. Lokale Läufe zeigen das nicht. Der Nutzer hat am 2026-12-23 entschieden: Beide Seiten tragen die Build-Kennung, die der Worker prüft; alle übrigen Dateien behalten ihre Prüfsumme (Nachtrag zu ADR-0010 Entscheidung 7).

## Out of Scope

- Erster Start ohne Worker während eines Release-Wechsels: besteht schon heute, ein Neuladen behebt ihn.
- Fenster „Was ist neu“ und Spielversion: eigene Arbeit. Der Worker führt keine eigene Versionsnummer.

## Files

- `export_presets.cfg`, `web/shell.html`, `web/pwa/`, `tools/build/web-build.sh`, `tools/deploy/README.md`
- `src/host/` (Port und Adapter für das Update), `tests/support/fakes/feste_plattform.gd`
- `tests/integration/web_plattform/plattform_manifest_test.gd` (prüft heute, dass kein Preset einen Worker exportiert, dazu Ersatz-Worker und Offline-Seite)

## Test Evidence

| AC | Beleg |
|---|---|
| AC-9 (Ersatz-Worker) | `tests/integration/web_plattform/plattform_manifest_test.gd`, Schritte in `tools/deploy/README.md` |
| AC-1, AC-6 | noch nicht geschrieben; AC-1 folgt mit dem Einschalten der PWA-Option |
| AC-2 bis AC-5, AC-7, AC-8 | Playwright-Lauf mit echten Bauen, `production/qa/evidence/web-plattform-011-evidence.md` (lokal grün; über die öffentliche Adresse offen) |
| AC-10 | Gerätelauf durch den Nutzer |
