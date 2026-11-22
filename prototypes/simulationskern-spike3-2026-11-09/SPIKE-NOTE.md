# PROTOTYPE - NOT FOR PRODUCTION

# Spike-Notiz: Simulationskern-Spike 3, Spielstand (2026-11-09)

## Frage

Ist ein bestätigtes Spielerkommando auf dem iPhone 18 Pro beim nächsten Start noch vorhanden, wenn der Tab sofort danach geschlossen wird, und welcher Speicherweg kann diese Bestätigung liefern?

## Ergebnis

**PARTIAL.** AC-53 ist mit IndexedDB direkt (Weg B) erfüllt. Die 8-Tage-Nachprüfung am 2026-11-22 fand nach 13 Tagen alle Marken in Tab und App, auf beiden Wegen (siehe unten). Eine Löschung im Tab trat nicht ein.

| Kriterium | Ergebnis |
| ---- | ---- |
| AC-53 Tab direkt nach dem Kommando geschlossen, Weg B | JA, 10 von 10 |
| Offene Frage Sichtbarkeitssignal | Teilweise: `visibilitychange` kommt an, `freeze` und `resume` nie. Das Einfrieren selbst wurde nicht isoliert geprüft. |
| Offene Frage Trennung Tab und Home-Screen-App | JA, getrennt |
| Offene Frage 7-Tage-Löschung und `persist()` | `persist()` beantwortet (Tab nein, App ja); nach 13 Tagen keine Löschung, weder im Tab noch in der App (Nachprüfung 2026-11-22) |
| Offene Frage Speichermangel | NICHT GEMESSEN |

### Zählungen

Weg A ist `user://` mit `FileAccess`, Weg B ist IndexedDB direkt über `JavaScriptBridge`. Das Versuchsprotokoll liegt auf dem Server, damit ein verlorener Zähler nicht wie ein verlorener Eintrag aussieht. Offene Versuche am Ende: 0.

| Versuch | Wie | iPhone A | iPhone B | Chromium A (Kurztest) | Chromium B (Kurztest) |
| ---- | ---- | ---- | ---- | ---- | ---- |
| Neu laden nach `oncomplete` von B | automatisch | 30 / 30 | 30 / 30 | 0 / 2 | 2 / 2 |
| Neu laden im selben Aufruf | automatisch | 30 / 30 | 30 / 30 | 0 / 2 | 0 / 2 |
| Tab schließen nach „gespeichert“ | von Hand | 10 / 10 | 10 / 10 | 1 / 1 | 1 / 1 |
| Safari weggewischt nach „gespeichert“ | von Hand | 3 / 3 | 3 / 3 | 1 / 1 | Gegenprobe, siehe unten |

Der Kurztest in Chromium ist eine Funktionsprüfung in der VM und ergibt kein Urteil.

**Dauer bis „gespeichert“:** Mittel aus 100 aufeinanderfolgenden Transaktionen auf dem iPhone 2,44 ms (244 ms gesamt, Timer-Auflösung 1 ms). Chromium in der VM: 152,2 ms. Beide melden `durability: strict`; ob WebKit dabei wirklich bis auf den Datenträger schreibt, zeigt dieser Spike nicht.

### Signale beim Verlassen (iPhone, Safari-Tab)

| Signal | ausgelöst | Schreibvorgang erhalten |
| ---- | ---- | ---- |
| `visibilitychange` hidden | 74 | 8 |
| `pagehide` | 68 | 0 |
| `visibilitychange` visible | 3 | 3 |
| `freeze`, `resume` | 0 | 0 |

„Ausgelöst“ zählt ein `localStorage`-Zähler im Signal; „erhalten“ zählt die Einträge, die eine im selben Signal gestartete IndexedDB-Transaktion hinterlassen hat. Die Zahlen mischen automatische und manuelle Versuche.

### Speicher: Tab und App

| Prüfung | Safari-Tab | Home-Screen-App |
| ---- | ---- | ---- |
| `persist()` | false | true |
| `persisted()` beim Senden | false | true |
| `display-mode: standalone` | nein | ja |
| `navigator.standalone` | false | true |
| Marke aus dem Tab sichtbar | ja | nein, weder in A noch in B |
| belegter Speicher (`estimate`) | 331 986 Byte | 320 Byte |
| Quota | 41 231 686 042 Byte | 41 231 686 042 Byte |

Die App hat trotz selbst signiertem Zertifikat geladen.

**Gegenprobe:** In Chromium wurde nach der Bestätigung der Weg-B-Eintrag gelöscht. Die Seite meldete dafür `b: false`, Weg A `a: true`. Der Kurztest liefert ausdrücklich `NICHT GEMESSEN (Kurztest)` statt eines Urteils, und fehlende Versuche ergeben `NICHT GEMESSEN (0 von 10)`.

**Belege:** `ergebnisse/20261109-143422-911694.json` (iPhone, Tab), `ergebnisse/20261109-143504-682402.json` (iPhone, App), `ergebnisse/ledger.jsonl` (Protokoll aller Versuche), `ergebnis-iphone.png`, `chromium-390x844.png`. `ergebnisse/20261109-141156-197151.json` ist der Kurztest in Chromium und zählt nicht.

## Befunde für die Produktion

- **Journal über IndexedDB direkt (Empfehlung).** Regel 26 verlangt, dass das Kommando erst nach dem Speichern wirkt. Nur Weg B liefert mit `oncomplete` eine Bestätigung. Die Entscheidung gehört ins Spielstand-GDD.
- **`user://` liefert keine Bestätigung.** Laut Godot-Quelltext 4.7.2 setzt `FileAccess.close()` nur `idb_needs_sync`; `main_loop_iterate` startet den Sync im nächsten Bild, und GDScript erfährt das Ende nicht. Auf dem iPhone ging trotzdem nichts verloren. Das belegt keine Sicherheit: `location.reload()` beendet die Seite nicht hart, und in den Handversuchen profitierte A von der Wartezeit auf B. In Chromium fehlten nach dem Neuladen alle 4 Einträge von A.
- **Unbestätigte Einträge in B überlebten auf dem iPhone 30 von 30.** Darauf darf man nicht bauen; in Chromium gingen beide verloren.
- **Beim Verlassen sichern reicht nicht.** Bei `pagehide` blieb kein einziger Schreibvorgang erhalten, bei hidden 8 von 74. Die Sicherungspunkte im GDD („Tab versteckt“) sind nur ein zusätzlicher Versuch; Wichtiges muss vorher bestätigt sein.
- **`freeze` und `resume` kamen nicht.** Das Spiel kann sich unter iOS nicht auf diese Signale verlassen.
- **Installieren startet mit leerem Speicher.** Wer vom Tab zur App wechselt, sieht seine Daten nicht. Export und Import sind dafür Pflicht, wie im Konzept vorgesehen.
- **Dauerspiel nur in der App.** Nur dort antwortet `persist()` mit true. Das passt zur WebKit-Angabe, die Home-Screen-Nutzung als Kriterium nennt.
- **Eigene Datenbank nötig.** Weg B braucht eine von Godots `/userfs` getrennte Datenbank; `JavaScriptBridge` ist Web-eigener Code, der einen Fake-Speicher für Tests und einen Ersatz für andere Ziele braucht.
- **Web-Manifest:** Ein handgeschriebenes `manifest.json` mit `display: standalone` genügt für die App. Godots PWA-Option war nicht nötig.

## Nicht geprüft

Speichermangel, Android, zwei Spielstandplätze und Generationen (Logik für den Fake-Speicher), Größe eines echten Spielstands. Die Seite kann nicht feststellen, ob ein Handversuch den Tab wirklich geschlossen hat; das stützt sich auf die Durchführung durch den Nutzer. Einfrieren und Wiederaufnehmen ohne Schließen wurden nicht eigens geprüft.

## 8-Tage-Nachprüfung

Marken: im Safari-Tab `marke_tab` (gesetzt 2026-11-09 14:34), in der App `marke_app` (14:35). Beide wurden am 2026-11-22 um 21:47 bis 21:50 geöffnet, also nach 13 Tagen. Laut Nutzer wurde Safari in der Pause an 7 oder mehr Tagen für andere Seiten genutzt, und die Spike-Seite war in der Zeit nicht geöffnet. Gleiches Gerät, gleicher Build `s3-2`, gleiches Zertifikat.

| Kontext | Weg A (`user://`) | Weg B (IndexedDB) | `persisted()` | Ergebnisdatei |
| ---- | ---- | ---- | ---- | ---- |
| Safari-Tab | Marke da | `marke_tab` = 1794231260912, unverändert | false | `ergebnisse/20261122-214721-281394.json` |
| Home-Screen-App | Marke da | `marke_app` = 1794231302150, unverändert | true | `ergebnisse/20261122-215007-480822.json` |

Die Zähler im Tab liefen auf den alten Werten weiter (`visibility_hidden` 74 auf 77), der Speicher wurde also gelesen und nicht neu angelegt. Zwei weitere Tab-Ergebnisse um 21:48 und 21:49 entstanden, weil die App zuerst über Safari statt über das Home-Symbol geöffnet wurde; sie zeigen dasselbe.

**Deutung:** Unter diesen Bedingungen hat Safari 27.2 auf iOS 18.7 den Tab-Speicher ohne `persist()` nicht gelöscht. Das ist eine einzelne Beobachtung auf einem Gerät mit grob geschätzten Nutzungstagen. Sie widerlegt die 7-Tage-Regel nicht: WebKit kann sie anders zählen oder in späteren Versionen wieder anwenden. Für die Produktion bleibt deshalb der Schutz aus Konzept und Spielstand-GDD nötig (Hinweisband im Tab, Export und Import, Dauerspiel nach Installation). Der Befund senkt nur das Risiko, dass ein Probespieler im Tab nach einer Woche alles verliert.

## Bau-Zeit

Rund 70 Minuten laut Zeitstempeln von der Freigabe bis zum iPhone-Ergebnis, einschließlich der Handversuche des Nutzers. Zählt als Bau gegen Prüfpunkt A.

## Nächster Schritt

Spike abgeschlossen. Die Werte aus allen drei Spikes können mit eigener Freigabe ins Spielstand-GDD, den Systemindex (Risikozeile Spielstand) und das Konzept. Der Speicherweg ist im Spielstand-GDD entschieden (IndexedDB direkt).
