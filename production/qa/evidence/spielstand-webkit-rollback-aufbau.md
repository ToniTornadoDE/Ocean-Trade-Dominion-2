# Evidenz: Spielstand-Story 001, Aufbau des Rollback-Spikes

Story: `production/epics/spielstand/story-001-testbau-aufbau.md`
Stand: 2026-12-13. Chromium-Lauf (2 Läufe) belegt, siehe unten. iPhone steht aus.

## Gebaut und geprüft

- Export des Presets `Testbau` (headless, Godot 4.7.2, Web-Templates): Exit 0. `rollback_bruecke.js` liegt im PCK, `tests/unit` nicht.
- Server `tools/versuchsprotokoll-server/server.py`: HTTP 200 für `index.html`, `application/wasm` für die WASM-Datei, HTTPS 200 mit einem Wegwerf-Zertifikat, `POST /protokoll` legt eine Datei je Versuch an; ungültige ID, kaputtes JSON und fremder Pfad ergeben 400.
- gdUnit-Suite: `tests/unit/spielstand/spielstand_rollback_aufbau_test.gd` (Prüfsumme, Block, Startparameter, Protokollzeile).

## Chromium-Lauf (Koordinator, Playwright)

Erwartet unter `http://127.0.0.1:<Port>/?szene=rollback`: Zeilen „IndexedDB geöffnet“, „Lauf-Zähler (bestätigt)“, „Platz A: alter Block, 65548 Byte, Datenprüfsumme gültig“, „Protokoll beim Server: <Datei>“ und „AUFBAU OK“. Konsole: `ROLLBACK_AUFBAU: OK`.

Screenshot: `production/qa/evidence/story-001-testbau-aufbau/01-chromium-rollback.png` (Lauf 1, Zähler 1) und `02-chromium-rollback-lauf2.png` (Lauf 2, Zähler 2), aufgenommen 2026-12-12 in Chromium über das Playwright-Plugin, Server HTTP 127.0.0.1:8942. Beide Läufe melden `ROLLBACK_AUFBAU: OK`, je eine Protokolldatei beim Server. Auffällig: Der Wächter erscheint als `1.0` statt `1` (JS-Zahl kommt als float an); für die Auswertung unkritisch, beim Code-Review glätten. iPhone-Teil wartet auf Gerät.

## iPhone

Wartet auf Gerät: Öffnen über HTTPS (`https://<Rechner>:8943/?szene=rollback`).
