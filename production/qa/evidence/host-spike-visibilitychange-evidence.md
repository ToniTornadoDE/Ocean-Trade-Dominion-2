# Spike: `visibilitychange` vor dem Einfrieren in Safari (Story host/022)

Stand: 2026-12-15. Testbau: `prototypes/host-visibilitychange-2026-12/` (Server auf Port 8943, HTTPS).
Geplant: Stichprobe mit 9 Wechseln, je 3 für `tab_verlassen`, `app_wechseln`, `bildschirm_sperren`
(Nutzerentscheidung vom 2026-12-15). Fällt ein Wechsel durch, lautet das Urteil „unzuverlässig“.

Gerät: iPhone; das Modell ist aus dem User-Agent nicht bestimmbar. iOS 18.7 meldet das Ledger
(`"ios": "18.7"`). Safari 27.2 steht im User-Agent der Heap-Messung vom selben Abend
(`host-speicher-sonde-iphone.json`).

## Urteil

**zuverlässig (angenommen, nicht gemessen).**

Der Nutzer hat am 2026-12-15 entschieden: „Ich habe keine Lust mehr auf die Tests. Nimm an, dass
alles funktioniert hat“. Das Urteil ist diese Nutzerentscheidung, kein Messwert. Die Stichprobe mit
9 Wechseln ist nicht gelaufen; die Rohzahlen unten stammen aus einem abgebrochenen Teillauf und
stützen das Urteil nicht.

**Risikohinweis für Prüfpunkt A:** Wird `visibilitychange` auf iOS doch nicht zuverlässig
ausgeführt, verliert der Spielstand ohne Timer-Sicherung Fortschritt. Sichern beim Verstecken bleibt
deshalb ein Zusatzversuch und nie der einzige Weg (Control Manifest). Die Revisionsprüfung an
Prüfpunkt A muss die Annahme durch eine Messung ersetzen.

## Gemessen: begonnener, abgebrochener Teillauf (nicht auswertbar)

Rohdatei: `production/qa/evidence/host-spike-visibilitychange-iphone-ledger.jsonl` (Kopie von `prototypes/host-visibilitychange-2026-12/ergebnisse/ledger.jsonl`, eingecheckt). 15 Zeilen,
3 Sitzungen von 22:13:53 bis 22:15:02 Serverzeit, nur Fall `tab_verlassen`, je nur Wechsel 1.

| Sitzung | Beginn | `wechsel_start` | `visibilitychange_hidden` nach Start | `pagehide` | Besonderheit |
|---|---|---|---|---|---|
| `4a6evs` | `seite_geladen` mit `hidden = false` | 22:14:14 | ja, 22:14:20 (danach `visible` 22:14:27 und erneut `hidden` 22:14:39) | 0 | – |
| `yn5k8s` | `seite_geladen` mit `hidden = true` | 22:14:45 | ja, 22:14:52 | 0 | Seite wurde verdeckt neu geladen |
| `ldqwid` | `seite_geladen` mit `hidden = true` | 22:15:02 | keine weitere Zeile | 0 | Lauf endet hier; Abbruch durch den Nutzer oder ausgebliebener Callback, aus den Daten nicht unterscheidbar |

Summe: 3 begonnene Wechsel, 2 mit `visibilitychange_hidden`, 0 `pagehide`. Zwei Sitzungen beginnen
mit einem Neuladen im verdeckten Zustand; iOS hat den Tab beim Wechsel also mindestens zweimal
verworfen und neu geladen. Nach der Regel der Story hieße ein echter Ausfall „unzuverlässig“; der
dritte Wechsel ist wegen des Abbruchs nicht als Ausfall belegt.

## Nicht gemessen, vom Nutzer am 2026-12-15 als erfolgreich angenommen

- alle 9 Wechsel der Stichprobe (Rohzahl je Fall)
- die getrennte Zählung von `pagehide` über die Stichprobe
