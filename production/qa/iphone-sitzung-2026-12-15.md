# iPhone-Sitzung: Golden-Run, Takt, Gerätebudget, Fracht, Sichtbarkeit

Voraussetzung: iPhone und Rechner im selben WLAN (Rechner 192.168.1.109). Beim ersten Aufruf
je Port warnt Safari vor dem Zertifikat (selbst signiert): "Details anzeigen", dann "Diese Website
besuchen". Nur Port 8943 kommt durch die Firewall. Teil A (Abschnitte 1, 3, 4, 5) läuft auf einem Server, Teil B (Abschnitt 6) danach auf einem anderen; der Koordinator schaltet um. Gesamtdauer etwa 60 bis 75 Minuten.

## 1. Golden-Run (043, AC-49 und AC-50, Safari-Teil)

- URL: https://192.168.1.109:8943/?szene=golden
- Tippen: nur die URL in Safari öffnen (nicht Chrome auf dem iPhone). Warten, nichts weiter tippen.
- Dauer: Laden etwa 30 s, Rechnen wenige Sekunden. Insgesamt unter 2 Minuten.
- Ablesen: Die Seite zeigt "Golden-Run fertig (safari)", breite_64, "murmur3 alle gleich", je Seed
  Summe und E, am Ende "Upload: OK <Dateiname>".
  - Gut: E ist 0 bei allen drei Seeds, murmur3 alle gleich: true, breite_64 9223372036854775807.
  - Erwartete Summen (neue Headless-Referenz, Commit 40e039bd): Seed 1: 2300200898415983591, Seed 20261213: 2539061654195117746, Seed 4294967295: 599065849719620370. Alle neun System-Zähler 0.
  - "Upload: FEHLER" oder "KEINE ANTWORT": Anzeige abfotografieren.
- Ergebnis auf dem Rechner: Ordner /tmp/claude-1000/s/404529434412/scratchpad/geraet/protokoll-golden/
  (Datei *-golden-safari-*.json). Headless-Referenz: .../geraet/headless.json

## 2. Heap-Messung (019)

Erledigt am 2026-12-15 (69 730 304 Byte). Nicht wiederholen.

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

## 5. Fracht-Messung (fracht/029)

- URL: https://192.168.1.109:8943/?szene=fracht30
- Tippen: nur die URL in Safari öffnen, Safari im Vordergrund lassen. Die Szene setzt `messbau` selbst (Testbau-Export).
- Dauer: Anzeige "Tag n von 30"; am Rechner 10 bis 15 s, am iPhone länger.
- Ablesen: Urteil (UNTER c_max_us / DURCHGEFALLEN / KEINE WERTE), je Art die Anzahl, Summe, Maximum und Mittel,
  am Ende "Upload: OK <Datei>".
  - Bei KEINE WERTE die Zeilen "Startfehler" und "Sonde" abfotografieren.
- Ergebnis auf dem Rechner: Ordner `protokoll` des Servers.

## 6. Sichtbarkeit und Stromsparmodus (host/022 und host/023), Teil B

Erst nach Teil A; der Koordinator startet dafür den Server der Testseite aus `prototypes/host-visibilitychange-2026-12/` auf Port 8943.

- URL: https://192.168.1.109:8943/
- 022, Stichprobe mit 9 Wechseln (Nutzerentscheidung vom 2026-12-15): Fall wählen, "Neuer Wechsel" tippen, Seite verlassen, nach etwa 5 s zurückkehren. Je 3 Wechsel für `tab_verlassen` (anderer Tab), `app_wechseln` (Home-Bildschirm) und `bildschirm_sperren` (Seitentaste).
- 023: Seite sichtbar lassen, Bildschirm nicht sperren. Stromsparmodus aus, "30 s messen". Dann Stromsparmodus in den Einstellungen an, Auswahl auf "an", noch einmal mindestens 30 s messen.
- Dauer: etwa 7 Minuten.
- Ergebnis auf dem Rechner: `prototypes/host-visibilitychange-2026-12/ergebnisse/`.
