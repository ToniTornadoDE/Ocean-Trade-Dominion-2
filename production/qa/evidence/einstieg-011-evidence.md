# Meldungen nach dem Laden (einstieg/011)

# Teil 1: L4 bis L7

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

# Teil 2 und 3: Uhr-Rückfrage, „Speichern nicht möglich“, „Einträge fehlen“

Gleicher Aufbau, neuer Web-Export aus HEAD `e566e334` plus den Dateien dieser Teile. Jeder Fall steht in 390 × 844 und mit
dem Zusatz `-375x568` in 375 × 568. Die Browserkonsole blieb in allen Fällen ohne Fehler.

| Fall | Auslöser | Bild |
| ---- | ---- | ---- |
| L8 | Welt gegründet, Geräteuhr mitten im Besuch um 200 Tage vor | `ei-uhr-l8.png` |
| L8 nach „Nein“ | Tipp auf „Nein“ | `ei-uhr-nein.png` |
| L9 | Geräteuhr 100 Jahre zurück | `ei-uhr-l9.png` |
| L10 | `indexedDB.open` wirft | `ei-l10.png` |
| Gründung gescheitert | Schreiben der Plätze scheitert mit `QuotaExceededError` | `ei-gruendung-gescheitert.png`, danach `ei-gruendung-gescheitert-danach.png` |
| Einträge fehlen | Marke `ersetzen_offen` mit der Generation der Plätze in IndexedDB gelegt, dann neu geladen | `ei-eintraege-fehlen.png` |

## Geprüft

- L8 erscheint mitten im Besuch und nach dem Neuladen wieder; „Ja, stimmt“ führt in das Nachholen.
- „Verstanden“ führt bei L10 zum Gründungsblatt, bei „Einträge fehlen“ zur Karte und nach gescheiterter Gründung zum
  Ladebildschirm mit dem Band „Speichern nicht möglich“.
- L8 über dem offenen Export (Nachtrag, Bau aus `494cbef5` plus Korrektur): Vorher lagen zwei HTML-Knöpfe über dem
  Spielbild, unter der Rückfrage keiner mehr. „Nein“ wirkte, ein Download startete nicht. Bis zur Korrektur blieben diese
  Knöpfe unsichtbar aktiv.
- Nur im Integrationstest: Nach „Nein“ und richtig gestellter Uhr bleibt „Geräteuhr prüfen“ stehen, erst ein neuer Start
  führt zur Karte. L8 bei der Rückkehr aus dem Hintergrund liegt über dem Zeitraffer.

Nicht geprüft: echtes iPhone; ein echter abgebrochener Import (die Marke wurde von Hand gelegt);
L8 über dem offenen Textfeld des Imports.

## Befund außerhalb der Story: Die App gilt im Web immer als Tab

Mit nachgestelltem `display-mode: standalone` steht „Probe im Browser“ über L4 bis L6, und bei leerem Speicher erscheint
„Als App installieren“. Der Host ruft `SpeicherUmgebung.pruefen()`, bevor `IdbAdapter.oeffnen()` das Brücken-Skript lädt.
Ohne Brücke antwortet `IdbAdapter.anzeigeart_abfragen()` fest mit „Tab“; die Abfrage an den Browser findet nie statt. Damit
entfällt auch `persist()`. Der L7-Weg dieser Story öffnet zuerst und erkennt die App (`ei-meldung-l7-app.png`).

Behoben am 2026-12-22, Beleg: `spielstand-anzeigeart-host.md`.
