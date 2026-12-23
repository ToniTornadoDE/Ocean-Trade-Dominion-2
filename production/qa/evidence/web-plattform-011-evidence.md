# Beleg web-plattform/011: Offline-Start mit Service Worker

Stand 2026-12-23. Playwright mit Chrome, 390 × 844, gegen einen lokalen Server mit den Headern aus dem nginx-Entwurf. Der
Server fügt in jede HTML-Seite bei jedem Abruf ein anderes Skript ein, wie der Proxy vor der öffentlichen Adresse.

Drei Spieler-Builds aus `web-build.sh --sauber`: A und B mit eingeschalteter PWA-Option (nur in einer Kopie), E wie im
Repository ohne PWA-Option, also mit Ersatz-Worker. Welcher Bau läuft, zeigen die SHA-256-Summen von `index.html`
(ohne Einschub), `index.js`, `index.wasm` und `index.pck`. „Welt gleich“ heißt: gleiche Gründung, gleicher Name,
Spielzeit nicht kleiner.

| Fall | Ergebnis |
|---|---|
| Start mit Netz, danach ohne Server | A läuft, Welt gleich |
| B ausgeliefert, `index.html` mit falscher Kennung | Installation scheitert; A läuft weiter, auch ohne Server |
| B ausgeliefert, `index.pck` aus A | Installation scheitert; A läuft weiter, auch ohne Server |
| B vollständig ausgeliefert | erster Start A, B wartet, kein Neuladen von selbst; zweiter Start B, auch ohne Server |
| Zurück auf A | erster Start B, zweiter Start A |
| Umschalten bei offener Seite | nächster Start mit ganzem Bau B, keine Mischung |
| Abschalten mit E | erster Start B, zweiter Start E; kein Worker, kein Cache mehr |

Alle Prüfungen grün, die Welt blieb in jedem Fall erhalten.

**Nicht geprüft:** öffentliche Adresse mit dem echten Proxy, iPhone (ADR-0010, O2 bis O6), eine im Cache fehlende Datei mit
echten Builds (nur mit Attrappen, siehe Befund in der Story) und die Meldung „Neue Version bereit“ (AC-6).
