# PROTOTYPE - NOT FOR PRODUCTION

# Simulationskern-Spike 3: Spielstand (2026-11-09)

**Status:** concluded (Nachtrag zur 8-Tage-Probe frühestens am 2026-11-17)

**Hypothese:** Ein Spielerkommando, dessen IndexedDB-Transaktion auf dem iPhone 18 Pro `oncomplete` gemeldet hat, ist beim nächsten Start noch vorhanden, auch wenn der Tab direkt danach geschlossen wird (AC-53). `user://` kann diese Bestätigung nicht liefern, weil `FileAccess.close()` in Godot 4.7.2 den Sync nur vormerkt und das Spiel über sein Ende nicht informiert (`platform/web/os_web.cpp`).

**Protokoll:** Das Versuchsprotokoll liegt auf dem Server, nicht im geprüften Speicher. Jeder Versuch hat eine eigene ID.

| Art | Versuche | Ablauf |
| ---- | ---- | ---- |
| Neu laden, bestätigt | 30, automatisch | Weg A und B schreiben; Neuladen nach `oncomplete` von B. Weg A bekommt dadurch etwas Zeit zum Sync. |
| Neu laden, sofort | 30, automatisch | Weg A und B schreiben; Neuladen im selben Aufruf. Schlechtester Fall für A; B ist unbestätigt. |
| Tab schließen | 10, von Hand | Warten auf „gespeichert“, dann Tab schließen. A profitiert von der Wartezeit. |
| Weggewischt | 3, von Hand | Warten auf „gespeichert“, dann Safari im App-Umschalter wegwischen. |

Außerdem: Mittel aus 100 Schreibvorgängen mit `durability: strict`, Signale beim Verlassen (ausgelöst gegen gespeichert), `persisted()` und `persist()`, Vergleich von Safari-Tab und Home-Screen-App über Marken.

**8-Tage-Nachprüfung:** Frühestens am 2026-11-17 Tab und App wieder öffnen; bis dahin die Seite nicht aufrufen. Die 7-Tage-Regel zählt Tage mit Safari-Nutzung ohne Interaktion mit der Seite, daher in der Pause Safari an den meisten Tagen auf anderen Seiten nutzen und die Tage grob festhalten. Das Zertifikat in `cert/` gilt 60 Tage und bleibt bis dahin unverändert, weil die Home-Screen-App keine Zertifikatswarnung anzeigen kann.

**Nicht geprüft:** zwei Spielstandplätze und Generationen, Speichermangel, Android.

**Starten** (aus diesem Ordner):

```bash
../../.godot-sdk/Godot_v4.7.2-stable_linux.x86_64 --headless --path . --import
```

```bash
../../.godot-sdk/Godot_v4.7.2-stable_linux.x86_64 --headless --path . --export-release Web build/index.html
```

```bash
python3 server.py 8942 8943 cert/cert.pem cert/key.pem
```

Am iPhone braucht es HTTPS und die `ufw`-Regel für Port 8943.

**Befunde:** Ergebnis PARTIAL. AC-53 ist mit IndexedDB direkt erfüllt (Tab geschlossen 10 von 10, Bestätigung im Mittel nach 2,44 ms). `user://` hat auf dem iPhone nichts verloren, liefert aber keine Bestätigung. Schreibvorgänge beim Verlassen kommen meist nicht an (`pagehide` 0 von 68). Safari-Tab und Home-Screen-App haben getrennte Speicher, und nur die App erhält `persist()`. Offen ist die 8-Tage-Pause. Details und Grenzen stehen in `SPIKE-NOTE.md`.
