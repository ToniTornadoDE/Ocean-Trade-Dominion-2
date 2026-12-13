# Beleg: Brücke schreiben, lesen, löschen und Bestätigung (Spielstand-Story 026)

Stand: 2026-12-13. **Chromium-Lauf bestanden.**

## Aufbau

- Export des Presets Testbau (Godot 4.7.2, Web), `src/spielstand/adapter/idb_bruecke.js` liegt im PCK (13544 Zeichen, zur Laufzeit aus `res://` geladen).
- Server: `tools/versuchsprotokoll-server/server.py` über HTTP auf 127.0.0.1:8944.
- Aufruf: `index.html?szene=bruecke`, Szene `res://tests/web/bruecke_smoke.tscn`.
- Browser: Chromium, gesteuert über das Playwright-Plugin.

## Ergebnis

| Prüfung | AC | Urteil | Detail |
|---|---|---|---|
| laden, keine_datenbank, oeffnen, beanspruchen, bigint | Story 025 | BESTANDEN | unverändert mitgelaufen |
| schreiben | AC 1 | BESTANDEN | 7 Fälle: plaetze A (2^63−1 und 2^53+1 im Wert), Wächter höher ergibt `woanders_geoeffnet` ohne Schreiben, leerer Wert, Journal-Schlüssel mit 16 Byte binär, klein, Generationseintrag in klein höher, fremder Store `gescheitert` |
| bestaetigung | AC 2 | BESTANDEN | QuotaExceededError geworfen und als Abbruchfehler: `speicher_voll`; echter `onerror` (ConstraintError) und `abort()`: `gescheitert`; jeweils alter Wert unverändert; danach `ok`, Wert in neuer Transaktion lesbar |
| loeschen_bis | AC 3 | BESTANDEN | Wächter höher: nichts gelöscht; bis Eintrag 2 einschließlich; fremder Store und 8-Byte-Grenze `gescheitert`; bis 2^63−1: nur `ersetzen_offen` und `waechter` bleiben |
| lesen_alle | AC 3 | BESTANDEN | journal mit 2 Text-Schlüsseln und 4 gestreut eingefügten Einträgen bytegleich zu `AdapterFormat.antwort_bauen`; klein; leerer Store ergibt `""`; fremder Store `gescheitert` |
| callback | AC 4 | BESTANDEN | Callback aus `JavaScriptBridge.create_callback(func(args: Array))` erhält genau ein Argument, ein Array mit 3 Feldern |
| durability | ADR §2 | BESTANDEN | 24 Lese-Schreib-Transaktionen angefragt, Browser meldet `durability=strict` |
| Gesamt | | **BESTANDEN** | `BRUECKE_SMOKE: ENDE urteil=BESTANDEN` |

AC 4 (nur `getBigInt64`) belegen zusätzlich die Unit-Tests `test_skript_vergleicht_generationen_nur_als_bigint` und `test_skript_liest_den_waechter_desselben_stores_und_bricht_ab`. Keine Engine-Fehlerzeile in der Konsole.

Nachweise: `story-026-bruecke-schreiben-lesen/01-chromium.png` und `story-026-bruecke-schreiben-lesen/konsole-chromium.txt`.

## Grenzen

- Die Quota-Fälle sind simuliert (geworfene DOMException und Abbruch mit `QuotaExceededError` als `error`); eine echte Speichergrenze ist in Chromium nicht erreichbar.
- Kein iPhone-Lauf; das AC verlangt ihn nicht. Verhaltensprüfung gegen den Adapter folgt in Story 029.
