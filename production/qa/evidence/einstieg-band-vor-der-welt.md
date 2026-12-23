# Hinweisband vor der Welt (EI-UX-AC-27)

Datum: 2026-12-22. Web-Export „Spieler“ aus `9aef9c93` plus Korrektur, Chromium über Playwright mit Touch-Ereignissen,
390 × 844 (Safe Area 47/34 dp) und 375 × 568 (20/0 dp). Die App ist über `matchMedia` nachgestellt. Für den Ladebildschirm
öffnet IndexedDB 9 s verspätet.

Ladebildschirm, Anleitung und Abdeckung des Gründungsblatts lagen über dem Band der Oberfläche. `HostEinstiegBand` zeigt
es jetzt darüber.

| Zustand im Tab | Band | Tipp auf das Band | Bild (auch `-375x568`) |
| ---- | ---- | ---- | ---- |
| Ladebildschirm | steht | im Browser nicht getippt | `ei-band-laden.png` |
| Anleitung | steht | Bild danach pixelgleich | `ei-band-anleitung.png` |
| Gründungsblatt | steht über der Abdeckung | Bild danach pixelgleich | `ei-band-gruendungsblatt.png` |
| Karte nach der Gründung | steht (Oberfläche) | öffnet das Menü Spielstand | – |

In der App steht in keinem dieser Zustände ein Band. Nur im Integrationstest: „Speichern nicht möglich“ über dem
Gründungsblatt nach L10.

Nicht geprüft: echtes iPhone; „Exportiert, weiter in der App“; Gründungsblatt bei offener Tastatur.

Behoben am 2026-12-23 (TD-004): Die Pille lag auf 390 × 844 bei 53 bis 85 dp, jetzt liegt sie wie in der UX-Spec bei 47 bis
79, auf 375 × 667 und 320 × 568 bei 20 bis 52 (`einstieg-anleitung-schriftzug-und-band.png`). Die übrigen Bilder oben zeigen
noch die alte Lage.
