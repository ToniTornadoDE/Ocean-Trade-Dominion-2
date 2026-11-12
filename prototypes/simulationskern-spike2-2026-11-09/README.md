# PROTOTYPE - NOT FOR PRODUCTION

# Simulationskern-Spike 2: Budgets (2026-11-09)

**Status:** concluded

**Hypothese:** GDScript im Web-Build erfüllt auf dem iPhone 18 Pro die Budgets aus `design/gdd/simulationskern.md`: 48 Stunden Nachholen unter 2 Sekunden reine Rechenzeit, Nachholtempo über 1, erste Prognose-Anzeige unter 100 ms; die Kosten von vollem und begrenztem Kontrollverlauf werden gemessen (AC-51, AC-52, AC-54).

**Bezug:** 26 000 Ereignisse je Tag, Entscheidung des Nutzers. Gemessen werden auch 8 700 und 2 900. Die Zahl entspricht 120 Schiffen mit dreimal so vielen Ereignissen je Schiff wie im Ersatzlauf; der Faktor ist eine Annahme.

**Nicht geprüft:** echte Fachsysteme, echtes Rendering (`render_us` bleibt der Platzhalter 6000), Spielstand und Journal (Spike 3). Alle Zeiten sind eine Untergrenze. Die Größe der Ballast-Tabellen (3000 Ladungen, 5000 Buchungen) ist eine Annahme. Das begrenzte Fenster von 14 400 s ist gesetzt, weil `fenster_max_s` keinen Wert hat.

**Messverfahren:** ein Warmlauf, dann 5 Läufe beim Nachholen und bei der Prognose, 3 Läufe beim Kontrollverlauf und beim Lauf in Scheiben; berichtet werden Median und Maximum. Werte unter dem Zehnfachen der Timer-Auflösung gelten als NICHT GEMESSEN.

**Starten** (aus diesem Ordner):

```bash
../../.godot-sdk/Godot_v4.7.2-stable_linux.x86_64 --headless --path . --import
```

```bash
../../.godot-sdk/Godot_v4.7.2-stable_linux.x86_64 --headless --path .
```

```bash
../../.godot-sdk/Godot_v4.7.2-stable_linux.x86_64 --headless --path . --export-release Web build/index.html
```

```bash
python3 server.py 8942 8943 CERT.pem KEY.pem
```

Am iPhone braucht es HTTPS und die `ufw`-Regel für Port 8943. Stromsparmodus aus, Bildschirm an, Tab im Vordergrund.

**Befunde:** Ergebnis PARTIAL. Mit künstlichen Ereignissen hält der Kern auf dem iPhone 18 Pro alle Budgets ein (48 h nachholen 414 ms, erste Prognose 7 ms) und lässt bei 26 000 Ereignissen je Tag 30,6 µs je Ereignis für die Fachsysteme frei. Der Nutzer wählt für den Kontrollverlauf die begrenzte Bauart mit Deckel 48 Stunden (1 683 ms). Details und Grenzen stehen in `SPIKE-NOTE.md`.
