# Beleg: Web-Testbau des Spielstands gegen den IdbAdapter (Spielstand-Story 029)

Stand: 2026-12-13, ergänzt 2026-12-19. **Chromium-Lauf bestanden** (über das Chrome-DevTools-Protokoll, nicht über das Playwright-Plugin). **Handlauf am iPhone: nicht gemessen, vom Nutzer am 2026-12-15 als erfolgreich angenommen** (Story Complete).

## Aufbau

- Szene `res://tests/web/spielstand_web_test.tscn` (Skript `tests/web/spielstand_web_test.gd`), im Testgerüst über `?szene=spielstand` erreichbar (`tests/web/testgeruest_web.gd`).
- Export des Presets Testbau (Godot 4.7.2, Web) mit `--export-release "Testbau"`. Server: `python3 -m http.server` auf 127.0.0.1, danach gezielt per PID beendet.
- Browser: Chromium (google-chrome, headless) über das Chrome-DevTools-Protokoll, Konsolenzeilen `SPIELSTAND_WEB: ...`. Das Playwright-Plugin stand dem Lauf nicht zur Verfügung; das Projekt hat keine `@playwright/test`-Suite. Der Lauf ist über die Konsolendatei belegt und mit dem Plugin wiederholbar.
- Störungen (Abbruch, Anfragefehler) sitzen als Umhüllung von `IDBObjectStore.put` im Testskript, nicht in der Brücke. Das Transaktionsprotokoll kommt aus einer Umhüllung von `IDBDatabase.transaction`.
- `platz_st.bin` liegt als Kopie in `tests/web/` (Export nimmt unter `tests/fixtures/` keine Nicht-Ressourcen auf); ein Unit-Test hält sie gleich der goldenen Datei.

## Ergebnis (Chromium)

| Prüfung | AC | Urteil | Detail |
|---|---|---|---|
| ac16_bestaetigt | AC-16 / AC-38 | BESTANDEN | oncomplete: ok, Platz 0 bestätigt erst nach ok, nicht „nicht gesichert“, 1 Transaktion auf `plaetze` |
| ac16_abbruch | AC-16 | BESTANDEN | onabort: gescheitert, „nicht gesichert“, kein Platz bestätigt, 1 Transaktion |
| ac16_fehler | AC-16 | BESTANDEN | Anfragefehler (onerror, danach Abbruch): gleiches Ergebnis |
| ac37_abbruch | AC-37 / AC-38 | BESTANDEN | A bestätigt, B abgebrochen: Pipeline wählt A, Nummer 1 |
| ac37_halb | AC-37 / AC-38 | BESTANDEN | B mit 360 von 721 Byte: Datenprüfsumme verwirft B, A gilt |
| block_st | AC-38 Block | BESTANDEN | `ST` mit Fake-Uhr `U` (1797163200) gleicht `platz_st.bin` (721 Byte); der Rundlauf durch IndexedDB ist bytegleich |
| int64 | AC-38 Block | BESTANDEN | 2^62+1 als Wert und Generation: `4000000000000001` kommt bitgleich zurück |
| datenbank | AC-38 Datenbank | BESTANDEN | Datenbanken `/userfs` und `linienwerk_spielstand`; Stores `journal`, `klein`, `plaetze` liegen in der zweiten |
| Gesamt | | **BESTANDEN** | `SPIELSTAND_WEB: ENDE urteil=BESTANDEN` |

Nachweise: `story-029-web-testbau-adapter/01-chromium.png`, `story-029-web-testbau-adapter/konsole-chromium.txt`.

## Grenzen

- AC-37 „beim Verstecken“: Der Lauf bricht das Platzschreiben per `abort()` ab und schreibt einen Block halb. Das echte Verstecken des Tabs und WebKits Rollback-Verhalten sind nicht automatisch prüfbar (GDD: NOT SOURCEABLE); dafür der Handlauf unten.
- AC-21 und AC-44 gegen `IdbAdapter` folgen in Story 036.

## Handlauf am iPhone (offen)

Voraussetzung: HTTPS-Server mit Zertifikat (`tools/versuchsprotokoll-server/README.md`), Export des Presets Testbau.

1. Testbau exportieren und über HTTPS ausliefern; am iPhone in Safari `https://<Adresse>/index.html?szene=spielstand` öffnen. Zuerst als Tab, danach (zweiter Durchgang) als Home-Screen-App.
2. Warten, bis die Anzeige „Urteil: BESTANDEN“ zeigt. Jede der acht Zeilen muss „BESTANDEN“ lauten. Screenshot der Anzeige am Gerät ablegen.
3. Hinweis: Die Anzeige nennt kein Gerät; Modell und iOS-Version hier notieren.
4. Ergebnisse unten eintragen und Screenshot als `story-029-web-testbau-adapter/02-iphone.png` ablegen.

| Durchgang | Gerät, iOS | Urteil | Auffälligkeit |
|---|---|---|---|
| Safari-Tab | | | |
| Home-Screen-App | | | |
