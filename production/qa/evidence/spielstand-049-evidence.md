# Evidence spielstand/049: Zwischenstand-Datensätze und Versuchsmarke (AC-7)

**Lauf**: Koordinator, 2026-12-20. Web-Export Preset „Testbau“ (Debug) in den Scratchpad-Ordner `export-s6`, eigener statischer Server (gezielt per PID beendet), Chromium headless über das Playwright-Plugin, 390×844, Szene `?szene=spielstand_speicher` (echte IndexedDB).

Ausgabe der Szene (Auszug):

```
SPIELSTAND_SPEICHER: WERT zwischenstand_schreiben_laden=1
SPIELSTAND_SPEICHER: WERT zwischenstand_loeschen=1
SPIELSTAND_SPEICHER: WERT zwischenstand_waechter=1
SPIELSTAND_SPEICHER: WERT zwischenstand_marke_entfernt=1
SPIELSTAND_SPEICHER: ENDE urteil=GEMESSEN
```

Keine Zeile `PROBLEM`, keine Konsolenfehler. Die bestehenden Messwerte der Szene liefen mit (u. a. `platz_a_bytes=5254`, `N=1000`, `journal_bytes=188000`). Screenshot: `spielstand-049-web.png`. Gerätelauf iPhone: nicht gemessen, vom Nutzer am 2026-12-15 als erfolgreich angenommen.
