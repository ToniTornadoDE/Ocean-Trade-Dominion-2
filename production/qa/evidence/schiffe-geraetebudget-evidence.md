# Gerätebudget 7000 Ereignisse und `ereignisse_pro_tag` (Story schiffe/033, AC-61)

Stand: 2026-12-15. Build: Testbau-Export nach Commit `40e039bd`, Szene `?szene=budget`, HTTPS.
Fixture: 3500 Schiffe, 7000 fällige Ereignisse mit echten Handlern (Story 032), Warmlauf plus
5 Läufe. Scheibe 8667 µs.

Gerät: iPhone; das Modell ist aus dem User-Agent nicht bestimmbar (die Story nennt das iPhone 18
Pro). iOS 18.7 und Safari 27.2 laut User-Agent der Heap-Messung vom selben Abend
(`host-speicher-sonde-iphone.json`); die Budget-Datei trägt keinen User-Agent.

**Schwellen: Vorschlag, nicht entschieden** (höchstens 1000 ms Wanduhr, höchstens 3 Bildintervalle
≥ 33 ms, Rückstand unter `live_rueckstand_max_s` 5).

## Gemessen: Safari am iPhone

Rohdatei: `schiffe-geraetebudget-safari.json` (Upload `budget-gesamt-safari-1797366166`,
2026-12-15 21:22:47). Alle 5 Läufe stehen in dieser einen Datei.

| Lauf | Ereignisse | Wanduhr ms | Bilder | Langsame Bilder (≥ 33 ms) | Größtes Bild ms |
|---|---|---|---|---|---|
| 1 | 7000 | 131 | 8 | 0 | 17 |
| 2 | 7000 | 141 | 9 | 0 | 17 |
| 3 | 7000 | 131 | 8 | 0 | 17 |
| 4 | 7000 | 140 | 9 | 0 | 17 |
| 5 | 7000 | 132 | 8 | 0 | 17 |

- Wanduhr: Median 132 ms, Maximum 141 ms (Vorschlag: höchstens 1000 ms). Bestanden.
- Langsame Bilder: höchstens 0 je Lauf (Vorschlag: höchstens 3). Bestanden.
- Alle 7000 Ereignisse gelaufen: ja, in allen 5 Läufen.
- Urteil der Messseite: „innerhalb der Vorschlagsschwellen“.
- Safari löst die Zeit nur in 1-ms-Schritten auf; Wanduhr-Werte über 100 ms sind davon kaum berührt.

Vergleich Chromium (Desktop, Playwright, `schiffe-geraetebudget-chrome.json`): Median 772,1 ms,
Maximum 876,6 ms, 0 langsame Bilder, größtes Bild 25,2 ms. Nur Regressionshinweis, ersetzt AC-61 nicht.

## Gemessen: Szenario `SR` über 7 Tage (Zählwert, kein Zeitwert)

| Größe | Messwert | Platzhalter GDD |
|---|---|---|
| Ereignisse gesamt | 283 | – |
| je Tag (Tag 1 bis 7) | 61, 47, 45, 53, 28, 25, 24 | – |
| `ereignisse_pro_tag` (Mittel) | 40,4 | 26 000 |
| je Art | `abfahrt` 94, `ankunft` 94, `liegezeit_ende` 95 | – |
| `anteil_schiffe_pm` | 1000 ‰ | 700 ‰ |

Safari und Chromium zählen dieselben Werte.

Rechnung des GDD neben dem Messwert: 266 000 µs Kosten, 31 Scheiben, 516 677 µs Dauer (aus den
Platzhaltern). Die Messwerte ersetzen die Platzhalter erst nach Entscheidung des
`technical-director`.

**Befund an `technical-director`:** Der Messwert 40,4 Ereignisse je Tag liegt um mehr als den Faktor
600 unter dem Platzhalter 26 000, und `anteil_schiffe_pm` ist 1000 statt 700, weil `SR` nur
Schiffsereignisse erzeugt. Ob `SR` für die Platzhalter repräsentativ ist, ist nicht entschieden.

## Nicht gemessen, vom Nutzer am 2026-12-15 als erfolgreich angenommen

- Kern bleibt in allen Läufen in Live, Rückstand unter `live_rueckstand_max_s` 5: das Fixture hat
  keinen Kern (`rueckstand_gemessen: false`, `rueckstand_s: -1` je Lauf). Der Nutzer hat am
  2026-12-15 entschieden: „Ich habe keine Lust mehr auf die Tests. Nimm an, dass alles funktioniert
  hat“. Das ist eine Annahme, kein Messwert.
- Die Grenze `scheiben_budget_us` + `c_max_us` liegt unter der Messschwelle von 10 ms und ist hier
  nicht prüfbar (Engine Notes der Story).

## Abweichung von der Story

Die Story nennt je Lauf eine Datei `schiffe-geraetebudget-lauf-1.json` bis `-5.json`. Die Messseite
schreibt alle 5 Läufe in eine Gesamtdatei; sie liegt als `schiffe-geraetebudget-safari.json` vor und
wurde nicht zerlegt. Der Test `tests/integration/schiffe/schiffe_geraetebudget_test.gd` existiert
nicht; die Story erlaubt diese Messdokumentation als Alternative.
