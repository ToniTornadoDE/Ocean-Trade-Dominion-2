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

## Nachtrag 2026-12-23: Versuchsmarken als Liste (ADR-0015 Regeln 3 und 4)

**Lauf**: Web-Export Preset „Testbau“ (Debug), eigener statischer Server, Chromium über das Playwright-Plugin, Szene `?szene=spielstand_speicher` (echte IndexedDB).

```
SPIELSTAND_SPEICHER: WERT zwischenstand_schreiben_laden=1
SPIELSTAND_SPEICHER: WERT zwischenstand_loeschen=1
SPIELSTAND_SPEICHER: WERT zwischenstand_waechter=1
SPIELSTAND_SPEICHER: WERT zwischenstand_marke_entfernt=1
SPIELSTAND_SPEICHER: ENDE urteil=GEMESSEN
```

Keine Zeile `PROBLEM`. Vier Konsolenfehler, alle zum Web-Manifest `index.manifest.json` (404); der Export stürzte nach dem fertigen Paket beim Beenden mit Signal 11 ab, Paket- und Wasm-Größe stimmen mit den Angaben in `index.html` überein. Screenshot: `spielstand-049-web-2026-12-23.png`. Dass eine leere Liste den Eintrag löscht, prüft `spielstand_zwischenstand_datensatz_test.gd`; gegen die echte IndexedDB belegt ist das Löschen selbst (`zwischenstand_loeschen`). Gerätelauf: nicht gemessen.
