# Beleg: WebKit-Rollback-Test, Fall B und Auswertung (Spielstand-Story 003)

Status: gerätefreier Teil umgesetzt; **20 Versuche mit Wegwischen am iPhone, Beobachtung des zweiten Tabs und die Auswertung: wartet auf Gerät.**

## Gerätefrei erledigt
- Brücke (`tests/web/rollback_bruecke.js`): `fallBStart` (eine Transaktion auf `plaetze`: Wächter 2, neuer Block rund 5 MB zweimal, dann billige Lesezugriffe, damit die Transaktion `halten` ms offen bleibt), Marke `fallB` in `klein` (`leseMarker`, `schreibeMarker`, `markeFertig`), `beanspruchen` für den zweiten Tab.
- Ablauf (`tests/web/testgeruest_rollback.gd`): jeder Seitenaufruf bewertet den offenen Versuch und beginnt den nächsten; Startzeile mit Startzeitpunkt wird vom Server bestätigt, bevor das Schreiben beginnt.
- Logik mit Tests: `tests/unit/spielstand/spielstand_rollback_fall_b_test.gd`.
- Auswertung: `auswerten.py --fall beide`.

## Anleitung für den Gerätelauf (iPhone, Safari)
Voraussetzung wie Fall A (Export `Testbau`, Server mit HTTPS, Firewall-Freigabe durch den Nutzer).
1. `https://<Rechner>:8943/?szene=rollback&fall=b` öffnen (Standard: 20 Versuche, 10 s offen). Warten auf `AUFBAU OK`.
2. Die Anzeige zeigt „Versuch N von 20, Start …“ und `>>> JETZT SAFARI WEGWISCHEN <<<`. Safari im App-Wechsler nach oben wegwischen, solange diese Zeile steht (die Transaktion bleibt 10 s offen; läuft sie durch, zählt der Versuch nicht).
3. Safari neu starten, dieselbe URL öffnen (Adressleiste, nicht „Zuletzt geschlossen“, falls der Tab sonst nicht lädt). Die Seite bewertet den Versuch („Platz A = alt/neu, bestanden“) und beginnt den nächsten. Weiter, bis die Anzeige `FALL B ENDE` zeigt (20 gezählte Versuche).
4. Ein Befund (`FALL B BEFUND`) beendet den Lauf sofort: nicht weitermachen, dem Koordinator melden.
5. Neuer Lauf nach Ende: `&neu=1` anhängen.
6. **Zweiter Tab (offene Frage 484):** Versuch mit `&halten=60000` starten, sofort einen zweiten Safari-Tab mit `…?szene=rollback&fall=b&tab=zwei` öffnen und dort die angezeigte Wartezeit ablesen. Danach im ersten Tab weiterwischen. Mehrmals wiederholen, Zeilen `fall_b_tab2` liegen im Protokoll.
7. Auswerten: `python3 -I tools/versuchsprotokoll-server/auswerten.py --protokoll "$PROTOKOLL" --fall beide`.

Grenzen: Ein Wisch kurz nach `oncomplete`, aber vor dem Marken-Update, gilt als „unterbrochen“ mit neuem Block; das ist erlaubt (neuer Block, Wächter 2). Der Startzeitpunkt steht in `start_ms` der Zeilen.

## Chromium-Vorlauf (Ersatz, kein WebKit-Beleg)
`&ersatz=neuladen` lädt die Seite 300 ms nach Transaktionsbeginn neu. Das ist ein Ersatz für das Wegwischen: Chromium rollt zurück, der Lauf belegt nur, dass Marke, Bewertung, Protokoll und Auswertung zusammenarbeiten. Zeilen tragen `ersatz: true`; `auswerten.py` zählt sie nur mit `--ersatz`.
Ergebnis des Vorlaufs: siehe Abschnitt "Chromium-Vorlauf mit Ersatz" unten (3 von 3, kein WebKit-Beleg).

## Gerätelauf (auszufüllen)
| Feld | Wert |
|---|---|
| Gerät | wartet auf Gerät |
| iOS-Version | wartet auf Gerät |
| Safari-Version | wartet auf Gerät |
| Datum | wartet auf Gerät |
| Lauf-ID Fall B | wartet auf Gerät |
| Ergebnis Fall B | wartet auf Gerät (Soll: 20 von 20, alter oder neuer Block, nie Mischung) |
| Anteil alt / neu | wartet auf Gerät |
| Zweiter Tab: Wartezeit beim Beanspruchen | wartet auf Gerät |
| Ausgabe `auswerten.py --fall beide` | wartet auf Gerät |

## Auswertung beider Fälle (Story 002 und 003)
| Fall | Ergebnis |
|---|---|
| A (50 Abbrüche) | wartet auf Gerät |
| B (20 Wegwischen) | wartet auf Gerät |

Satz: **wartet auf Gerät** (einzutragen: „bestanden“ oder „Befund“; ein Gesamturteil „offen“ ist kein Ergebnis).

Bei „Befund“ meldet `/dev-story` dem Nutzer, dass ADR-0002 erneut geöffnet werden muss; alle weiteren Stories des Epics bleiben liegen. Der ADR-Status wird nur vom Nutzer geändert. Rollback-Entscheid: nicht Teil dieser Story, vom Nutzer einzutragen: ______

## Chromium-Vorlauf mit Ersatz (2026-12-12, gerätefrei)

Lauf über das Playwright-Plugin in Chromium, Server HTTP 127.0.0.1:8942, URL `?szene=rollback&fall=b&ersatz=neuladen&versuche=3&halten=3000&neu=1`. Die Seite lud sich je Versuch mitten in der offenen Transaktion neu. Konsole: dreimal `Versuch N bewertet: Platz A = alt, Wächter 1, bestanden, zählt`, dann `ROLLBACK_FALL_B: ENDE - 3 von 3 unterbrochenen Versuchen bewertet, Lauf 1797116005`. `auswerten.py --fall b --ersatz --soll 3`: `BESTANDEN, unterbrochen und bestanden 3 von 3 (alter Block 3, neuer Block 0), Befunde 0`, Exit 0. Laufzeit etwa 5 s je Versuch. Screenshot: `production/qa/evidence/story-003-rollback-fall-b/01-chromium-fall-b-ersatz-neuladen.png`.

Der Ersatz `ersatz=neuladen` ist nur ein Ersatz für das Wegwischen und belegt nichts über WebKit. Der Rollback-Entscheid bleibt offen bis zum Gerätelauf.
