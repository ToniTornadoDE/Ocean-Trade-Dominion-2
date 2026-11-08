# PROTOTYPE - NOT FOR PRODUCTION

# Netz-Web-Spike (2026-11-08)

**Status:** concluded

**Hypothese:** Ein Godot-4.7.2-Web-Build mit Netz in Stufe-1-Dichte (25 Häfen, 12 Linien) läuft stabil und einhändig bedienbar auf einem echten iPhone.

**Nicht geprüft:** Android, Installation als Home-Screen-App, PWA, Spielstand über 8 Tage, Spaß.

**Starten** (aus dem Projekt-Root):

```bash
.godot-sdk/Godot_v4.7.2-stable_linux.x86_64 --headless --path prototypes/netz-web-spike-2026-11-08 --import
```

```bash
.godot-sdk/Godot_v4.7.2-stable_linux.x86_64 --headless --path prototypes/netz-web-spike-2026-11-08 --export-release Web build/index.html
```

Der Build braucht HTTPS (Secure Context); ein einfacher HTTP-Server genügt nicht.

**Befunde:** siehe `SPIKE-NOTE.md`. Auf einem iPhone mit iOS 18.7 läuft der Build im Safari-Tab stabil und lässt sich einhändig bedienen; Godot bleibt. Beleg: `iphone-ios18.7-v2.png`.
