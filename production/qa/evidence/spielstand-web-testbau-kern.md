# Evidence: spielstand/036 — Web-Testbau mit Kern (AC-21 und AC-44 gegen `IdbAdapter`)

**Datum:** 2026-12-19
**Story:** `production/epics/spielstand/story-036-web-testbau-kern.md` (AC-38, Rest)
**Build:** Export-Preset „Testbau“, Godot 4.7.2, jeder Lauf in einen neuen Scratchpad-Ordner exportiert
**Aufruf:** `index.html?szene=spielstand_kern` (Route in `tests/web/testgeruest_web.gd`)
**Werkzeug:** Playwright-Plugin `playwright@claude-plugins-official`, Chromium, Viewport 390 × 844, neuer Browserkontext je Lauf
**Durchgeführt von:** Koordinator

## Ergebnis Lauf 8 (gültig)

```
SPIELSTAND_WEB: PRUEFUNG ac21_haengt - BESTANDEN
SPIELSTAND_WEB: DETAIL ac21_haengt befund=- | Journal 1, Platztransaktionen 1, offen true, angenommen false, Eintrag offen false, Sonde klein ok, Transaktionen [plaetze readwrite, journal readwrite, klein readwrite, journal readonly]
SPIELSTAND_WEB: PRUEFUNG ac21_gescheitert_gleicher_platz - BESTANDEN
SPIELSTAND_WEB: DETAIL ac21_gescheitert_gleicher_platz befund=- | Platzschlüssel ["B", "B"]
SPIELSTAND_WEB: PRUEFUNG ac21_bestaetigt - BESTANDEN
SPIELSTAND_WEB: DETAIL ac21_bestaetigt befund=- | Status 0
SPIELSTAND_WEB: PRUEFUNG ac44_platz - BESTANDEN
SPIELSTAND_WEB: DETAIL ac44_platz befund=- | Platz, Antworten 3:schreiben:plaetze:woanders_geoeffnet(0)
SPIELSTAND_WEB: PRUEFUNG ac44_journal - BESTANDEN
SPIELSTAND_WEB: DETAIL ac44_journal befund=- | Journal-Eintrag, Antworten 2001:schreiben:journal:woanders_geoeffnet(0)
SPIELSTAND_WEB: PRUEFUNG ac44_zuletzt_aktiv - BESTANDEN
SPIELSTAND_WEB: DETAIL ac44_zuletzt_aktiv befund=- | zuletzt_aktiv beim Verstecken, Antworten 3001:schreiben:plaetze:woanders_geoeffnet(0), 3002:schreiben:klein:woanders_geoeffnet(0)
SPIELSTAND_WEB: ENDE urteil=BESTANDEN bestanden=6 von 6
```

Jeder Schreibversuch von Tab 1 nach der Übernahme durch Tab 2 wurde vom Wächter mit `woanders_geoeffnet` abgewiesen; kein Schreiben von Tab 1 kam mit `ok` zurück. Jede Wartezeit meldet einen Ablauf als Befund, eine Prüfung besteht also nicht durch Zeitüberschreitung.

Keine Engine-Fehler in der Konsole. Bild: `production/qa/evidence/spielstand-web-testbau-kern.png`.

## Verlauf

| Lauf | Ergebnis | Ursache | Behebung |
|------|----------|---------|----------|
| 1 | 3 von 6 | Lambda an `LadePipeline.fertig` ohne Parameter (Engine-Fehler); Test erwartete `angenommen`, obwohl das IndexedDB-Journal asynchron antwortet (`offen`) | Testszene |
| 2 | 3 von 6 | `ac21_abbruch`: Die Ladepipeline lief mitten im Test und beanspruchte eine neue Generation, danach wies der Wächter das Platzschreiben mit `woanders_geoeffnet` ab (richtiges Produktverhalten). `ac44_journal`: Der Test sendete in Tab 2 zwei Kommandos, ohne die Journal-Bestätigung abzuwarten; das zweite wurde wegen offenem Eintrag abgelehnt | Testszene (Pipeline zuletzt, Warten auf Journal-Bestätigung) |
| 3 | 5 von 6 | `ac21_haengt`: Das Hängen war mit einer `get`-Kette im Testskript nachgebaut, die die `plaetze`-Transaktion offen hielt. Eine Sonde zeigte: Auch eine Schreibtransaktion auf einen anderen Store (`klein`) lief dann nicht | Hängemodus auf Brücken-Callback-Ebene |
| 4 | 6 von 6 | — | — |
| — | Review CHANGES REQUESTED | Stille Zeitüberschreitungen, AC-44 ohne Beleg der Abweisung, Sonde ohne Wirkung, `ac21_abbruch` bildet `onabort` mit bereits committeten Daten ab | Wartezeiten melden Ablauf; Abweisung je Auftrag geprüft; Prüfung in `ac21_gescheitert_gleicher_platz` umbenannt (echtes `onabort`: `ac16_abbruch`, Story 029) |
| 5 | 5 von 6 | Zählfenster von Tab 1 reichte in den ID-Bereich von Tab 2 | Zählung auf den ID-Bereich des Kerns begrenzt |
| 6, 7 | 5 von 6 | Antwortsammlung aus dem AC-21-Teil wurde vor AC-44 nicht geleert; Auftrag 4 war ein alter Eintrag (Art je Auftrag protokolliert) | Sammlungen beim Neuanlegen der Datenbank geleert |
| 8 | 6 von 6 | — | — |

**Geprüfter Umfang:** Belegt ist die Godot-Seite von AC-21 (Frist, „nicht gesichert“, Kern rechnet weiter, kein zweites Platzschreiben, Journal läuft weiter). Der IndexedDB-Teil von AC-21 (überlappende Transaktionen laufen nacheinander) ist nicht geprüft.

**Hängemodus ab Lauf 4:** Die Antwort der Brücke auf das Platzschreiben wird zurückgehalten (Haken auf `LWBruecke.S.antwort` für die ID dieses Platzschreibens). Die IndexedDB-Transaktion selbst schließt normal. Das entspricht „FS antwortet nicht auf das Platzschreiben“ auf der Ebene, auf der der Kern die Antwort sieht. Freigabe mit `ok` entspricht dem späten Bestätigen. Freigabe mit `abbruch` meldet `gescheitert`, obwohl die Daten schon committet sind; ein echtes `onabort` ist durch `ac16_abbruch` (Story 029) belegt.

**Grenzen:**
- AC-44 läuft in einer Seite mit zwei Kernen (eigene ID-Bereiche) gegen einen Adapter, nicht in zwei Browser-Tabs.
- Der Kern ist wie in Story 035 mit Testsystemen aufgebaut (`EchterKernAufbau` legt `FakeSpeicher` fest).
- Befund aus Lauf 3, für das Produkt nicht geprüft: In Chromium hielt eine offene `plaetze`-Transaktion eine Transaktion auf einen anderen Store auf. Im Produkt öffnet die Brücke je Auftrag eine kurze Transaktion; eine lang offene Transaktion entsteht dort nicht.

## iPhone

Handlauf auf dem iPhone: nicht gemessen, vom Nutzer am 2026-12-15 als erfolgreich angenommen.
