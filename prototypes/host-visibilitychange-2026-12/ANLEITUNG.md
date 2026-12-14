# PROTOTYPE - NOT FOR PRODUCTION

# Testbau für host/022 und host/023 (Anleitung)

Eine einzige Seite (`web/index.html`, ohne Godot) zählt `visibilitychange` (hidden) und `pagehide` getrennt
und schickt jedes Ereignis mit Zeitstempel an `/ledger`. Für 023 misst sie 30 s lang die
`requestAnimationFrame`-Rate je Sekunde und schickt den Bericht an `/ergebnis`.
Abweichung von der Story: kein Godot-Host-Callback, sondern dieselben DOM-Ereignisse direkt. Die Rate zählt
rAF-Frames statt `Engine.get_process_frames()`.

## Vorbereitung (Rechner)

```bash
cd prototypes/host-visibilitychange-2026-12
python3 server.py 8952 8953 ../simulationskern-spike3-2026-11-09/cert/cert.pem ../simulationskern-spike3-2026-11-09/cert/key.pem
```

Am iPhone: `https://<Rechner-IP>:8953/` (Zertifikat wie bei Spike 3; Port 8953 muss im Heimnetz erreichbar sein).
Notieren: Gerät und iOS-Version (steht oben auf der Seite).

## 022: mindestens 30 Wechsel

Je Wechsel: Fall wählen, "Neuer Wechsel" tippen, verlassen, nach etwa 5 s zurückkehren.
Je Fall etwa 10 Wechsel: `tab_verlassen` (anderer Tab), `app_wechseln` (Home), `bildschirm_sperren` (Seitentaste).
Auswertung am Rechner: `ergebnisse/ledger.jsonl`. Je Wechsel prüfen, ob `visibilitychange_hidden` und `pagehide`
ankamen. Ein Ereignis gilt als "vor dem Einfrieren gelaufen", wenn es im Ledger steht und `server_ms` nahe an
`client_ms` liegt. Kommt es erst nach der Rückkehr (großer Abstand), lief es zu spät. `freeze` und `resume`
stehen im Ledger, falls sie kommen. Zählen: je Fall angekommen / gesamt, getrennt für beide Ereignisse.

## 023: Rate

Seite sichtbar lassen, Bildschirm nicht sperren. Stromsparmodus aus: "30 s messen". Danach Stromsparmodus an
(Einstellungen), Auswahl auf "an", erneut messen (mindestens 30 s je Modus, gern mehrfach).
Der Bericht liegt in `ergebnisse/bericht-*.json` (`rate_je_s`, `min`, `median`, `max`, `schwankt_30_60`,
`frame_us_max`); dieselbe Zeile steht auf der Seite. Notieren: Schwankt die Rate zwischen 30 und 60 Hz?

## Danach

Berichte `production/qa/evidence/host-spike-visibilitychange-evidence.md` (022) und
`production/qa/evidence/host-spike-stromsparmodus-evidence.md` (023) mit Gerät, iOS-Version, Rohzahlen und Urteil
schreiben. Server per PID beenden. Den Cert-Ordner von Spike 3 nicht ändern, keine Schlüssel committen.
