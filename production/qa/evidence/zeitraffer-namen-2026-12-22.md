# Namen in Rückkehr-Halbblatt und Logbuch im Web-Bau (2026-12-22)

Bau „Testbau“ aus dem sauberen Stand `78cff454`, Szene `einstieg_produkt`, Chromium über Playwright, 390 × 844. Eingriff des
Prüfers: Die Browser-Uhr (`Date`) wurde nach dem Gründen und Neuladen vorgestellt, um eine Abwesenheit nachzustellen.
Anlass: „Angekündigt: #0“ und „#2 erschließt #4.“ (`eo-tippen-2026-12-22.md`).

| Bild | Inhalt |
| ---- | ---- |
| `zeitraffer-namen-2026-12-22/logbuch-namen-host-web.png` | Neue Welt, 50 h Abwesenheit, Logbuch „Alle“: „Angekündigt: Sturmsaison in Hamburg“ (Ereignis k = 0), „Südkreuz erschließt Afrika.“, „Begonnen: …“ |
| `zeitraffer-namen-2026-12-22/halbblatt-namen-host-web.png` | Dieselbe Rückkehr, Halbblatt mit Abrechnung und Ereignis |
| `zeitraffer-namen-2026-12-22/halbblatt-umbruch-host-web.png` | Ältere Testwelt: Lange Zeile bricht um statt gekürzt zu werden |
| `zeitraffer-namen-2026-12-22/halbblatt-ereignis-ohne-lesesicht-host-web.png` | Ältere Testwelt: „Begonnen: Ereignis“, weil das Ereignis länger als `nachlauf_s` (3 Tage) vorbei ist |

Nicht im Web gesehen, nur im Test mit dem echten Host (`tests/integration/host/host_zeitraffer_namen_test.gd`): „Südkreuz eröffnet
… – ….“ und die Ergebniskarten (Linie, Kai, Grundsatz).

## Offen

- **Ereignis nach Ablauf von `nachlauf_s`:** Die Lesesicht hält ein Ereignis 3 Tage nach seinem Ende, das Logbuch seine Zeilen
  7 Tage. Danach fehlen Anlass und Hafen, und die Zeile nennt nur „Ereignis“. Dauerhaft lösbar, wenn Ereignisse über den Hook
  `logbuch_werte` Hafen und Anlass in Wert 5 der Zusammenfassung liefert; das ändert das Format in ADR-0007 §3a Punkt 4.
- **Wortlaut der Ereigniszeilen:** Ereignisse (klein), UI Requirements, verlangt zusätzlich Richtung, Zeit und Dauer
  („…, mehr Fracht ab Di 14:00 für 2 Tage“). Noch nicht gebaut.
