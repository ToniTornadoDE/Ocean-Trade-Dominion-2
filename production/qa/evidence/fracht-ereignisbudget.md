# Messung Ereignisbudget Fracht (Story fracht/013, AC-56)

Lauf: `tests/integration/fracht/fracht_ereignisbudget_test.gd`, 2026-12-14. `FN-Welt12`, `R0`, `ZW-Stub`
mit Rückfallwerten, 30 Spieltage ohne Linien, Warteschlange, `EreignisLauf` und `Ereignisstrom`.

| Größe | Wert |
|---|---|
| Ereignisse (`fracht_entsteht` + `nachfrage_wandel`), Summe 30 Tage | 6662 |
| Mittel je Spieltag | 222 |
| Summe der `E_fracht` je Tag | 6520 (Mittel 217; Start 130, wächst mit `aufkommen`) |
| Abweichung zum `E_fracht` des Tages | +2,2 % (Grenze 10 %) |
| Maximum an einem Tag | 263 (Grenze 1154) |
| Anteil Maximum an 7800 | 3,4 % |
| Anteil Mittel an 7800 | 2,8 % |
| Fehlerzähler E | 0 |

Hinweise:
- Tag 0 hat kein `nachfrage_wandel` (das erste liegt auf 00:00 des Folgetags); danach genau eines je Tag.
- Kosten je Ereignisart (`c_max_us`) misst der Messbau auf dem Gerät (ADR-0008 §7); der Headless-Lauf zählt
  nur Ereignisse. Der Teil "Anzahl, Summe, Maximum der Kosten" von AC-56 bleibt offen (Befund unten).
- `ladung_holen`, `ladung_abgeben`, `ladung_zurueck` sind Rümpfe und erzeugen keine Ereignisse (Stories 018 bis 021 erneut prüfen).
