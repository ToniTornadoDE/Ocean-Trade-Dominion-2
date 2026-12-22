# Meldungen nach dem Laden (einstieg/011), Teil 1: L4 bis L7

Datum: 2026-12-22. Web-Export „Spieler“ aus HEAD plus den Dateien dieser Story, Chromium über Playwright mit
Touch-Ereignissen, Faktor 2. Safe Area 47/34 dp auf 390 × 844, sonst 20/0 dp. Die Plätze wurden vor dem Start direkt in
IndexedDB gelegt; für L7 trägt ein zweiter Export leere Regeldaten.

| Fall | Platz | Bild |
| ---- | ---- | ---- |
| L4, 390 × 844 | Abschnitt `identitaet` in Version 99 | `ei-meldung-l4.png` |
| L4, 375 × 568 und 320 × 568 | wie oben | `ei-meldung-klein.png`, `ei-meldung-320x568.png` |
| L5 | Zustand ohne Abschnitt `kern` | `ei-meldung-l5.png` |
| L6 | beide Plätze mit falscher Kennung | `ei-meldung-l6.png` |
| L7, Tab und App | gültiger Aufbau, Regeldaten leer | `ei-meldung-l7.png`, `ei-meldung-l7-app.png` |
| Export aus L4 | wie oben | `ei-meldung-export.png`, `ei-meldung-export-375x568.png` |
| Rohexport aus L6 nach dem Sichern | wie oben | `ei-meldung-rohexport.png` |

## Geprüft

- Export (L4, L5, L7) und Rohexport (L6) laden `otd-2026-12-22.otd` beziehungsweise `otd-roh-2026-12-22.otd` herunter.
  „‹ Zurück“ führt zur Meldung.
- Plätze vor dem Start und nach dem Export über Länge und SHA-1 gleich, in allen vier Fällen.
- L7 legt weder Generation noch Wächter an. Bei L4 bis L6 beansprucht das Laden vor der Meldung eine Generation, wie bisher.
- „Neue Welt“ öffnet das Gründungsblatt, „Abbrechen“ führt zur Meldung zurück; beide Plätze bleiben gleich.
- „Neu laden“ lud die Seite einmal neu.
- Ein Tipp auf „Probe im Browser“ ändert über der Meldung nichts.

Nicht geprüft: echtes iPhone, Teilen-Menü (Chromium lädt stattdessen herunter), „Abbrechen“ im Streifen im Browser
(nur im Integrationstest).

## Befund außerhalb der Story: Die App gilt im Web immer als Tab

Mit nachgestelltem `display-mode: standalone` steht „Probe im Browser“ über L4 bis L6, und bei leerem Speicher erscheint
„Als App installieren“. Der Host ruft `SpeicherUmgebung.pruefen()`, bevor `IdbAdapter.oeffnen()` das Brücken-Skript lädt.
Ohne Brücke antwortet `IdbAdapter.anzeigeart_abfragen()` fest mit „Tab“; die Abfrage an den Browser findet nie statt. Damit
entfällt auch `persist()`. Der L7-Weg dieser Story öffnet zuerst und erkennt die App (`ei-meldung-l7-app.png`).
