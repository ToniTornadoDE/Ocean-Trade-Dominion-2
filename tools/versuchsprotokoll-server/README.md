# Versuchsprotokoll-Server

Hilfswerkzeug für den Abbruchtest am iPhone (Spielstand-Story 001, ADR-0002,
Klausel „WebKit-Rollback-Test“). Es liefert den Export des Presets `testbau`
ohne Cache aus und schreibt je Versuch eine Datei in den Protokollordner. Es
schreibt sonst nichts. Es bringt kein Zertifikat mit: `--cert` und `--key`
sind Pfade, die du angibst. Ein Zertifikat und sein Schlüssel gehören nie in
einen Commit.

## Export (headless, Ausgabe außerhalb des Repos)

```bash
.godot-sdk/Godot_v4.7.2-stable_linux.x86_64 --headless --path . --import
mkdir -p "$AUSGABE"
.godot-sdk/Godot_v4.7.2-stable_linux.x86_64 --headless --path . --export-release Testbau "$AUSGABE/index.html"
```

## Start

```bash
python3 tools/versuchsprotokoll-server/server.py \
  --root "$AUSGABE" --protokoll "$PROTOKOLL" \
  --http-port 8942 --https-port 8943 \
  --cert /pfad/zu/cert.pem --key /pfad/zu/key.pem
```

Ohne `--cert` und `--key` läuft nur HTTP auf 127.0.0.1 (für Chromium ein
sicherer Kontext). Mit beiden lauscht HTTPS zusätzlich auf Port 8943 für das
iPhone; das iPhone braucht eine Freigabe dieses Ports in der Firewall.

## Seiten

- `http://127.0.0.1:8942/` zeigt den Platzhalter „Testgerüst bereit“.
- `http://127.0.0.1:8942/?szene=rollback` startet die Rollback-Szene.
- Am iPhone: `https://<Rechner>:8943/?szene=rollback`.

## Protokoll

`POST /protokoll` mit einem JSON-Objekt, das `versuch` (nur `A-Za-z0-9_-`, bis
80 Zeichen) trägt. Der Server legt `<Zeitstempel>-<versuch>.json` im
Protokollordner an und antwortet `{"datei": "<Name>"}`. Er überschreibt nie.
Die Zeile trägt den in IndexedDB bestätigten Lauf-Zähler (`zaehler`). Fehlt ein
Zähler, aber die Datei ist da, ging der Zähler verloren; fehlt die Datei, ging
der Eintrag verloren.

## Fall B (Story 003)

- `?szene=rollback&fall=b[&versuche=20][&halten=10000][&neu=1]`: jeder Aufruf bewertet den
  offenen Versuch (Platz A lesen, Zeile `fall_b`) und beginnt den nächsten (Startzeile
  `fall_b_start`, 5-MB-Schreibtransaktion, die `halten` ms offen bleibt). Safari währenddessen
  wegwischen und die Seite neu öffnen. `&neu=1` beginnt nach Lauf-Ende einen neuen Lauf.
- `&ersatz=neuladen`: Chromium-Ersatz, die Seite lädt sich selbst neu; Zeilen tragen
  `ersatz: true` und zählen nicht als Gerätebeleg.
- `&fall=b&tab=zwei`: zweiter Tab, misst das Beanspruchen hinter einer offenen Transaktion
  (Zeile `fall_b_tab2`).
- Auswertung: `python3 -I tools/versuchsprotokoll-server/auswerten.py --protokoll "$PROTOKOLL" --fall beide`
  (`--fall b`, `--ersatz` nur für den Chromium-Ersatz). Exit 0 nur bei „bestanden“.

## Prüftest Brücke A (Story 023)

- `?szene=puffer[&runden=100]`: je Weg (Puffer, Base64) `runden` Rundwege eines Blocks mit
  2^62+1, 2^63−1 und der Rundennummer GDScript → JS → IndexedDB → JS → GDScript; je Weg eine Zeile
  `bruecke_puffer`. Konsole: `PUFFER_BRUECKE: START|WEG|ENDE ...`.
- Auswertung: `python3 -I tools/versuchsprotokoll-server/auswerten.py --protokoll "$PROTOKOLL" --fall puffer`.
  Exit 0 nur, wenn iPhone und Chromium vorliegen und ein Weg auf beiden besteht.

## Prüftest Brücke B (Story 024)

- `?szene=schluessel`: vier Prüfungen (`laden`, `reihenfolge`, `bigint`, `laenge`), je eine Zeile
  `bruecke_schluessel`. Eigene Datenbank `linienwerk_bruecke_schluessel`. Konsole:
  `SCHLUESSEL_BRUECKE: START|PRUEFUNG|ENDE ...`.
- Auswertung: `python3 -I tools/versuchsprotokoll-server/auswerten.py --protokoll "$PROTOKOLL" --fall schluessel`.
  Exit 0 nur, wenn iPhone und Chromium vorliegen und alle vier Prüfungen auf beiden bestehen.
