# iPhone-Sitzung: Golden-Run (simulationskern/043) und Heap-Messung (host/019)

Voraussetzung: iPhone und Rechner im selben WLAN (Rechner 192.168.1.109). Beim ersten Aufruf
je Port warnt Safari vor dem Zertifikat (selbst signiert): "Details anzeigen", dann "Diese Website
besuchen". Die beiden Server laufen schon.

## 1. Golden-Run (043, AC-49 und AC-50, Safari-Teil)

- URL: https://192.168.1.109:8943/?szene=golden
- Tippen: nur die URL in Safari öffnen (nicht Chrome auf dem iPhone). Warten, nichts weiter tippen.
- Dauer: Laden etwa 30 s, Rechnen wenige Sekunden. Insgesamt unter 2 Minuten.
- Ablesen: Die Seite zeigt "Golden-Run fertig (safari)", breite_64, "murmur3 alle gleich", je Seed
  Summe und E, am Ende "Upload: OK <Dateiname>".
  - Gut: E ist 0 bei allen drei Seeds, murmur3 alle gleich: true, breite_64 9223372036854775807.
  - Erwartete Summe (Headless-Referenz, alle drei Seeds): 1189712182773864908.
  - "Upload: FEHLER" oder "KEINE ANTWORT": Anzeige abfotografieren.
- Ergebnis auf dem Rechner: Ordner /tmp/claude-1000/s/404529434412/scratchpad/geraet/protokoll-golden/
  (Datei *-golden-safari-*.json). Headless-Referenz: .../geraet/headless.json

## 2. Heap-Messung (019, AC-2)

- URL: https://192.168.1.109:8945/
- Tippen: nur die URL öffnen, dann 20 s warten. Das Spiel selbst bleibt leer oder zeigt den Host; das ist egal.
- Dauer: Laden etwa 30 s plus 15 s bis zur Meldung, zusammen unter 1 Minute.
- Ablesen: oben links grüne Schrift "Heap-Höchststand: N Byte (X MiB)" und "Upload: OK <Datei>".
  - Gut: N größer 0 (zu erwarten sind einige zehn MiB).
  - N gleich 0 oder keine Einblendung: Weg nicht tragfähig; Anzeige abfotografieren.
- Ergebnis auf dem Rechner: .../geraet/protokoll-heap/ (Datei *-heap-*.json mit heap_bytes und user_agent).

## 3. `_process`-Takt (host/020)

- URL: https://192.168.1.109:8943/?szene=takt
- Tippen: nur die URL in Safari öffnen, dann Safari im Vordergrund lassen (Bildschirm nicht sperren, nicht wechseln).
- Dauer: Laden etwa 30 s, dann 4 Fälle zu je 13 s, zusammen rund 90 s.
- Ablesen: Die Seite zeigt je Fall "Median N/s, min, max, rAF M/s" und ein Urteil. Am Ende "Upload: OK <Datei>".
  - Fälle: `low_an_ohne_zeichnen_max0`, `low_an_mit_zeichnen_max0` (Urteil "voller Takt" oder "nicht voller Takt"),
    `..._deckel` (max_fps 10; Urteil "drosselt" oder "drosselt nicht").
  - Gut/erwartet: kein Sollwert; "nicht voller Takt" bei "ohne Zeichnen" löst Story 021 aus. Anzeige abfotografieren.
- Ergebnis auf dem Rechner: Ordner `protokoll` des Servers, Datei `*-takt-safari-*.json`.

## 4. Gerätebudget 7000 Ereignisse (schiffe/033, AC-61)

- URL: https://192.168.1.109:8943/?szene=budget
- Tippen: nur die URL öffnen, Safari im Vordergrund lassen.
- Dauer: Laden etwa 30 s, Warmlauf plus 5 Läufe, dann der Teil SR über 7 Tage; zusammen rund 1 bis 2 Minuten.
- Ablesen: "Wanduhr Median ... ms, Max ... ms" (Soll höchstens 1000), "Langsame Bilder ... Max je Lauf" (Soll höchstens 3),
  "Alle 7000 gelaufen: true", je Lauf eine Zeile, dazu `ereignisse_pro_tag` und `anteil_schiffe_pm` aus SR.
  Der Rückstand ist "nicht gemessen" (das Fixture hat keinen Kern). Am Ende "Upload: OK <Datei>".
- Ergebnis auf dem Rechner: Datei `*-budget-gesamt-safari-*.json` mit allen 5 Läufen, Median, Maximum und SR-Zählung.
  Die Schwellen sind "Vorschlag, nicht entschieden".

Beide Szenen liegen im Testbau-Export. `--root` für alle vier Seiten dieser Sitzung (Takt, Budget und Golden-Run):
/tmp/claude-1000/s/404529434412/scratchpad/geraet2/ (Preset Testbau, Stand nach Commit 40e039bd). Der Golden-Run
rechnet dort die neue Summe (Seed 1: 2300200898415983591); die Referenz oben in Abschnitt 1 gilt für den älteren Build.

## 5. Fracht-Messung (fracht/029)

- URL: https://192.168.1.109:8943/?szene=fracht30
- Tippen: nur die URL in Safari öffnen, Safari im Vordergrund lassen. Die Szene setzt `messbau` selbst (Testbau-Export).
- Dauer: Anzeige "Tag n von 30"; am Rechner 10 bis 15 s, am iPhone länger.
- Ablesen: Urteil (UNTER c_max_us / DURCHGEFALLEN / KEINE WERTE), je Art die Anzahl, Summe, Maximum und Mittel,
  am Ende "Upload: OK <Datei>".
  - Bei KEINE WERTE die Zeilen "Startfehler" und "Sonde" abfotografieren.
- Ergebnis auf dem Rechner: Ordner `protokoll` des Servers.

Server laufen mit PID 26303 (Golden-Run, Ports 8942/8943) und PID 26304 (Heap, Ports 8944/8945).
Ist die Seite nicht erreichbar: Firewall des Rechners prüfen (nicht geändert).
