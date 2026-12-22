# Beleg: Geführter Einstieg, Ist-Stand am 2026-12-22

Code-Stand: `0645c938`. `src/` und `assets/` sind gegenüber `f88be730` unverändert.

## Ergebnis

Ein neuer Spieler sieht nach „Reederei gründen“ sofort die normale Karte mit der Leiste, im Tab dazu das Band „Probe im Browser“. Es gibt keine Textkarte, keine Abdeckung und keinen Führungsring. Auch nach einem Neustart beginnt keine Führung.

- App: `einstieg-ist-nach-gruendung-app.png`
- Tab: `einstieg-ist-nach-gruendung-tab.png`

## Messung

Echte Hauptszene `src/host/host.tscn`, headless, `FakeAdapter`, je einmal in App und Tab, Bildgrößen 390 × 844, 375 × 667, 375 × 568 und 320 × 568. Alle acht Läufe stimmen überein.

| Fall | Zustand des Einstiegs | `teil1_beginnt` | Hörer an `teil1_beginnt` | `teil1_fertig` |
|---|---|---|---|---|
| Nach der Gründung, Kern Live | `teil1`, bleibt so | einmal gemeldet | 0 | false |
| Neustart mit diesem Stand (L1) | `bereit` | nie gemeldet | 0 | false |
| Ohne Speicher (L10) nach der Gründung, nur 390 × 844 | `ohne_speicher` | nie gemeldet | nicht gezählt | false |

In `src/` ruft niemand `EinstiegFortschritt.teil1_setzen`, `teil2_setzen`, `Einstieg.teil2_bedingung_bauen`, `Host.teil2_bedingung_setzen` oder `Oberflaeche.hervorheben`. `Oberflaeche.einstieg_wiederholen_gewuenscht` hat keinen Hörer.

## Soll und Ist

| Regel (GDD) | Soll | Ist |
|---|---|---|
| 5 Schritt | Element mit Textkarte, Abdeckung, Ring | Karte kann Abdeckung, Ring und Rechteck (`Karte.einstieg`). Textkarte fehlt. Der Umriss um Leiste und Band fehlt: `Oberflaeche.hervorheben` meldet nur ein Signal, gezeichnet wird nichts. |
| 6 Eingaben | nur die Knöpfe der Textkarte wirken | Sperre `EINSTIEG` ist da, wird nur von den Meldungen genutzt |
| 7 Schritte Teil 1 | 5 Schritte, im Tab 6 | fehlt |
| 8 Ende Teil 1 | `teil1_fertig` true, danach Ruhe | fehlt |
| 9 Beginn Teil 2 | Bedingung mit vier Prüfzeitpunkten | Logik `Teil2Bedingung` ist da, der Host baut sie nicht. Ohne `teil1_fertig` gälte sie nie. |
| 10, 11 Schritte und Ende Teil 2 | T2-1, T2-2, `teil2_fertig` | fehlt |
| 12 Abschnitt | Werte im Platz, Export und Import | ist da, die Werte werden nie gesetzt |
| 13 Wiederholen | Kontor-Eintrag startet Teil 1 | Kontor-Eintrag meldet ein Signal, danach geschieht nichts |

## Lage der Elemente (EI-UX-OQ-9)

Gemessen direkt nach der Gründung in der Übersicht, App, Heimathafen 1 (Hamburg). Unterkante des tiefsten der vier Kartenelemente gegen die Oberkante der Textkarte bei drei Zeilen:

| Bild | tiefstes Element (Linie) | Oberkante Textkarte |
|---|---|---|
| 390 × 844 | 199 dp | 555,5 dp |
| 375 × 667 | 150 dp | 412,5 dp |
| 375 × 568 und 320 × 568 | 131 dp | 313,5 dp |

Für Hamburg verdeckt die Textkarte also kein Element. Andere Heimathäfen sind nicht gemessen.

Am Heimathafen warten direkt nach der Gründung 0 TEU. Ein neuer Spieler sieht in Schritt 4 deshalb den Text „Hier sammelt sich wartende Fracht. …“.

## Offene Punkte zwischen GDD und UX-Spec

1. **Teil 1 ohne Speicher (L10).** UX-Spec und EI-UX-AC-29: Teil 1 mit 5 Schritten beginnt ohne Platzbestätigung. GDD Regel 7 nennt die 5 Schritte ohne Speicher ebenfalls. GDD Regel 4 verlangt aber die Bestätigung beider Plätze, und die Zustandstabelle führt aus „Ohne Speicher“ nur zu „Laden“. Der Nachzug im GDD steht aus (EI-UX-OQ-13). Folge: Story 016 ist blockiert.
2. **Weicher Rand der Abdeckung.** GDD Visual/Audio: 16 dp wie im Fokus. UX-Spec: nur in den 6 dp zwischen Element und Ring (EI-UX-OQ-17). Betrifft die Karte, blockiert Teil 1 nicht.
3. **EI-UX-AC-6, Schritt 4.** Das Kriterium nennt „Hier wartet Fracht. …“. In einer neuen Welt warten 0 TEU, dann gilt nach GDD Regel 7 der Ersatztext. Der Test braucht dafür einen Stand mit mindestens 120 TEU.
4. **Anforderungsregister.** `TR-einstieg-001` bis `-010` enthalten keine Anforderung für Schrittfolge, Textkarte, Teil-2-Schritte und Wiederholen.
