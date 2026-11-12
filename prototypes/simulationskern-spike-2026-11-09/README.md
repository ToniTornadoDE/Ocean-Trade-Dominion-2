# PROTOTYPE - NOT FOR PRODUCTION

# Simulationskern-Spike 1: Bitgleichheit (2026-11-09)

**Status:** concluded

**Hypothese:** GDScript rechnet die Klasse-A-Formeln aus `design/gdd/simulationskern.md` im Web-Build bitgleich zur Headless-Referenz, in Chrome und in Safari auf dem Referenzgerät iPhone 18 Pro (AC-49, AC-50).

**Nicht geprüft:** Budgets und Kontrollverläufe (Spike 2), Spielstand und Journal (Spike 3). `lauf.gd` ist kein Kern: keine Zustandsmaschine, keine Kausal-Tags, keine Fachsysteme. Die Laufzeit im Bericht ist nicht bewertet.

**Starten** (aus diesem Ordner):

```bash
python3 referenz.py
```

```bash
../../.godot-sdk/Godot_v4.7.2-stable_linux.x86_64 --headless --path . -- --baseline
```

```bash
../../.godot-sdk/Godot_v4.7.2-stable_linux.x86_64 --headless --path . --export-release Web build/index.html
```

```bash
python3 server.py 8942 8943 CERT.pem KEY.pem
```

Der Build braucht einen Secure Context: HTTP nur auf 127.0.0.1, im Heimnetz HTTPS. Der Server liefert nur `build/` aus und legt gesendete Ergebnisse in `ergebnisse/` ab.

**Befunde:** siehe `SPIKE-NOTE.md`. Ergebnis PARTIAL: 9 von 9 Sonden sind headless, in Chromium und in Safari auf dem iPhone 18 Pro bitgleich; AC-49 ist erfüllt, AC-50 nur an einem Ersatzlauf geprüft. Godot-JSON liest `int` verlustbehaftet als `float`.
