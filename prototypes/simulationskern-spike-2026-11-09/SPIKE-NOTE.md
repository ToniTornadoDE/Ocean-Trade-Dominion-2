# PROTOTYPE - NOT FOR PRODUCTION

# Spike-Notiz: Simulationskern-Spike 1, Bitgleichheit (2026-11-09)

## Frage

Rechnet GDScript im Web-Build bitgleich zur Headless-Referenz?

## Ergebnis

**PARTIAL.** Die Bitgleichheit ist für den geprüften Umfang belegt. AC-50 ist nur an einem Ersatzlauf geprüft, weil der echte Kern noch nicht existiert. Godot 4.7.2 mit GDScript bleibt für den Kern tragfähig.

| Kriterium | Ergebnis |
| ---- | ---- |
| AC-49 Sonde, MurmurHash3-Testvektoren, Bereichsgrenzen | JA in Chromium und Safari |
| AC-50 drei Seeds mit festem Log, E = 0 | JA am Ersatzlauf `lauf.gd`; NICHT GEMESSEN am Szenario `SZ` |

| Ziel | Sonden gleich zur Referenz |
| ---- | ---- |
| Headless, Linux, zwei Läufe | 9 von 9 |
| Chromium 157, Web-Build | 9 von 9 |
| Safari 27.2, iPhone 18 Pro mit iOS 27.2 (Referenzgerät) | 9 von 9 |

Belege: `ergebnisse/` (je Web-Ziel eine Datei), `ergebnis-3-ziele.png`, `chromium-390x844.png`. Die Sonden-Werte sind über beide Web-Ziele Zeichen für Zeichen gleich. Die Prüfsummen der Seeds 1, 20261109 und 4294967295 lauten 3574907883824787108, 3485258957454703987 und 510086190706548963.

**Referenz:** `referenz.py` ist eine eigene Python-Umsetzung mit unbegrenzten Ganzzahlen; `mmh3` war nicht installiert. Sie stimmt mit 13 publizierten MurmurHash3-x86-32-Vektoren überein.

**Gegenprobe:** In einer Kopie wurden ein Referenzwert und eine Basislinie verfälscht. Die Seite meldete `NEIN` genau bei `rund_div` und `lauf`, der Exit-Code war 1. Vor dem Schreiben der Basislinie meldeten die drei Basislinien-Sonden `NICHT GEMESSEN`, nicht `JA`.

## Befunde für die Produktion

- **Godot-JSON liest jede Zahl als `float`.** `9007199254740993` wird zu `9007199254740992.0`, `4611686018427387903` zu `4611686018427387904.0`. Das ist auf allen Zielen gleich, aber verlustbehaftet. Seed, Schlüssel und Prüfsumme müssen als Text oder binär gespeichert werden; die Stringify-Seite schreibt große `int` korrekt.
- **Timer-Auflösung:** 1 µs headless, 100 µs in Chromium, 1000 µs in Safari auf dem iPhone. Einzelne Scheiben lassen sich auf dem Referenzgerät nicht messen. Spike 2 muss über viele Ereignisse mitteln; Werte unter der Auflösung gelten als nicht gemessen.
- **`HashingContext` mit SHA-256 läuft im Web-Export** und ist bitgleich zu Python.
- **`Dictionary`-Reihenfolge** war auf allen Zielen gleich (Einfügefolge, erneutes Einfügen ans Ende). Regel 8 des GDD bleibt trotzdem sinnvoll.
- **Web-Threads:** Im Build mit `variant/thread_support=false` nicht verfügbar. Ein Build mit Threads wurde nicht geprüft.
- **User-Agent:** Safari meldet `iPhone OS 18_7` zusammen mit `Version/27.2`. Die iOS-Angabe im User-Agent ist eingefroren. Die Angabe „iOS 18.7“ in `prototypes/netz-web-spike-2026-11-08/SPIKE-NOTE.md` stammt vermutlich daher und ist nicht verlässlich.
- **Firewall:** Die VM braucht eine `ufw`-Regel für den HTTPS-Port, sonst erreicht das iPhone den Server nicht.

## Nicht geprüft

Budgets und Nachholen (AC-51, AC-52), Kontrollverläufe (AC-54), Journal und Sichtbarkeit (AC-53), Verteilung von MurmurHash3 bei echten Eingaben, Android, Build mit Threads. Die Laufzeit des Ersatzlaufs (17 393 Ereignisse: 129 ms iPhone, 362 ms Chromium in der VM, 191 ms headless) ist nicht bewertet: Die Ereignisse sind künstlich und liefern höchstens eine Untergrenze, und die Fachsysteme fehlen.

## Bau-Zeit

Rund 40 Minuten laut Zeitstempeln vom Zuschnitt bis zum iPhone-Ergebnis. Zählt als Bau gegen Prüfpunkt A.

## Nächster Schritt

Investigate further: Spike 2 zu den Budgets, danach Spike 3 zum Spielstand. Werte im GDD und der Haken im Konzept werden erst mit eigener Freigabe geändert.
