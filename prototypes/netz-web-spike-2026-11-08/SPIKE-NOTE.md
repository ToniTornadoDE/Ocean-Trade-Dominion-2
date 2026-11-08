# PROTOTYPE - NOT FOR PRODUCTION

# Spike-Notiz: Netz-Web-Spike (2026-11-08)

## Frage

Läuft ein Godot-4.7.2-Web-Build mit Netz in Stufe-1-Dichte (25 Häfen, 12 Linien) stabil und einhändig bedienbar auf einem echten iPhone?

## Ergebnis

**YES für den geprüften Umfang.** Der Nutzer hat entschieden: Godot bleibt, TypeScript bleibt nur Rückweg.

Gerät: iPhone mit iOS 18.7, Safari-Tab (Modell nicht angegeben). Bereitstellung über HTTPS im Heimnetz mit selbst signiertem Testzertifikat.

| Prüfung | Ergebnis |
| ---- | ---- |
| Start | 2650 ms beim ersten Aufruf, 784 ms aus dem Cache |
| Ziehen mit einem Daumen | Karte folgt sauber (Bewertung des Nutzers); 455 Drag-Ereignisse |
| Tippen auf Hafen und Linie | trifft |
| Schärfe von Namen und Schiffen | gut |
| 2 Minuten und App-Wechsel | läuft, Kontextverlust 0 |
| Bildrate beim Ziehen | 60 FPS |
| Bilder pro Sekunde im Leerlauf | 2 (`run/low_processor_mode=true`) |

Build-Größe: `index.wasm` 39,5 MB unkomprimiert, 9 MB mit gzip (Brotli nicht gemessen).

## Befunde für die Produktion

- **Godot-Web verlangt einen Secure Context.** Unter HTTP startet der Build auf dem iPhone nicht; die Meldung lautet: „Secure Context - Check web server configuration (use HTTPS)“. Jede Testumgebung braucht HTTPS.
- **iOS liefert Touch-IDs wie `-160538692`.** Eingabecode darf nie `index == 0` annehmen, sondern muss die ID beim Aufsetzen merken. Das war die Ursache des ersten Fehlschlags beim Ziehen.
- Render-on-Demand funktioniert im Web: Im Leerlauf werden nur 2 Bilder pro Sekunde gezeichnet.
- `OS.get_static_memory_usage()` meldet im Web 0 MB; Speicher lässt sich so nicht messen.

## Nicht geprüft

Android, Installation als Home-Screen-App, PWA und Service Worker, Spielstand über 8 Tage, Laufzeit über 2 Minuten hinaus, schwächere iPhones, Download-Zeit außerhalb des Heimnetzes. Der Teil von Prüfpunkt A zum Spielstand bleibt offen.

## Nächster Schritt

Weiter mit Godot. Offene Punkte aus „Nicht geprüft“ gehören in den nächsten Prototyp oder Prüfpunkt A.
