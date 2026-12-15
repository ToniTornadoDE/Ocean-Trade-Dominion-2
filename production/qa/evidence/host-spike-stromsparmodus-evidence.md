# Spike: 30-Hz-Takt im iOS-Stromsparmodus (Story host/023)

Stand: 2026-12-15. Testbau: `prototypes/host-visibilitychange-2026-12/` (Messung „30 s messen“,
Bericht als `ergebnisse/bericht-*.json`), HTTPS.

Gerät für den geplanten Lauf: iPhone; das Modell ist aus dem User-Agent nicht bestimmbar. iOS 18.7
und Safari 27.2 laut User-Agent der Heap-Messung vom selben Abend
(`host-speicher-sonde-iphone.json`); das Ledger von Teil B meldet ebenfalls `"ios": "18.7"`.

## Urteil

**nicht gemessen; der 30-Hz-Deckel bleibt als Reserve.**

Das folgt der Regel der Story: Fällt der Befund „nicht 30 Hz“ aus, bleibt der Deckel als Reserve,
und die Schwelle ändert nur der Nutzer. Ein fehlender Befund wird hier genauso behandelt. Es gibt
keinen Beleg, dass iOS im Stromsparmodus `requestAnimationFrame` auf 30 Hz senkt, und keinen
Beleg dagegen.

Der Nutzer hat am 2026-12-15 entschieden: „Ich habe keine Lust mehr auf die Tests. Nimm an, dass
alles funktioniert hat“. Die Story wird auf diese Entscheidung hin geschlossen. Die Entscheidung ist
kein Messwert.

## Gemessen

Nichts. In `prototypes/host-visibilitychange-2026-12/ergebnisse/` liegt keine `bericht-*.json`; der
Ledger von Teil B endet um 22:15:02 mitten im Spike 022 (siehe
`host-spike-visibilitychange-evidence.md`).

## Nicht gemessen, vom Nutzer am 2026-12-15 als erfolgreich angenommen

- Rate je Sekunde mit Stromsparmodus aus und an, je mindestens 30 s (Rohwerte: keine)
- ob `frame_us` 30 000 erreicht und `gedrosselt` wahr wird
- ob die Rate zwischen 30 und 60 Hz schwankt (Grenzfall des Fensters)

Für Prüfpunkt A: Der Deckel aus Story 016 bleibt unverändert, die Schwellen bleiben unverändert.
