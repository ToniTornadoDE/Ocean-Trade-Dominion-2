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

Server laufen mit PID 26303 (Golden-Run, Ports 8942/8943) und PID 26304 (Heap, Ports 8944/8945).
Ist die Seite nicht erreichbar: Firewall des Rechners prüfen (nicht geändert).
