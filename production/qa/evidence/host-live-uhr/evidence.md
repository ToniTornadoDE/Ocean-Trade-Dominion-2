# Beleg: In Live folgt die Spielzeit der Uhr

Commit des Fixes: `1c62b78b`. Bezug: `design/gdd/simulationskern.md` (Zustandstabelle Live), ADR-0003 §2.

Aufbau: Web-Export „Spieler“ in Chromium (Playwright, 430 × 900), neue Welt gegründet, danach keine Eingabe.
Die Browseruhr (`Date.now`) lief ab dann 25 s lang 60-fach, also rund 25 Minuten Spielzeit. Beide Builds liefen
gleichzeitig mit denselben Schritten.

| Bild | Build | Beobachtung |
|---|---|---|
| `01-vor-dem-fix.png` | `0221679` (öffentlicher Build) | Nach 25 Minuten Uhrzeit pixelgleich zum Start: Das Schiff steht. |
| `02-mit-fix-start.png` | `1c62b78` | Start: Schiff auf der Strecke zwischen Hamburg und Rotterdam. |
| `03-mit-fix-nach-25-min-spielzeit.png` | `1c62b78` | Das Schiff hat ohne Eingabe die Strecke verlassen und liegt bei Hamburg. |

Grenzen: Die Uhr war beschleunigt. Bei unbeschleunigter Uhr war nach 40 s auf der Karte keine Bewegung zu sehen;
die Fahrt ist dafür zu langsam. Welche Zustände der Kern im Browser durchlief, wurde nicht mitgeschrieben; ein
Bild mit mehr als 83 ms Dauer kann kurz ins Nachholen geführt haben. Ein iPhone wurde nicht geprüft.
