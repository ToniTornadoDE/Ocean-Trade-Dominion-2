# Meldung bei gescheitertem Lesen (L12, EI-UX-AC-23)

Datum: 2026-12-22. Web-Export „Spieler“ aus `d2429018` plus Änderung, Chromium über Playwright, 390 × 844 (Safe Area
47/34 dp) und 375 × 568 (20/0 dp). Die App ist über `matchMedia` nachgestellt. Ablauf: Welt gründen, neu starten und dabei
die Lese-Transaktion von IndexedDB für einen Store abbrechen.

| Prüfung | Ergebnis |
| ---- | ---- |
| Lesen von `plaetze`, `journal` oder `klein` scheitert (App), `plaetze` (Tab) | Meldung mit Titel, Grund-Zeile, Satz und nur „Neu laden“ in voller Breite |
| Plätze A und B, `zuletzt_aktiv` | byte-gleich, auch nach Verstecken und Zurückkehren (Prüfsumme vorher und nachher) |
| „Neu laden“, sobald der Speicher wieder antwortet | Die gegründete Welt steht wieder da |

Bilder: `ei-meldung-l12.png`, `ei-meldung-l12-375x568.png`.

Geschrieben wird nur beim Beanspruchen, also vor dem Lesen und bei jedem Start gleich (ADR-0002): `generation` und zwei
`waechter`; die Marken `ersetzen_offen` und `import_geladen` werden gelöscht. Folge: Scheitert das Lesen beim ersten Start
nach einem Import, kennt der nächste Start die Marke `import_geladen` nicht mehr. Aus dem Code gelesen, nicht nachgestellt.

Der Integrationstest `test_l12_zeigt_die_meldung_nur_mit_neu_laden_und_schreibt_nichts` belegt je Store, dass kein
Auftrag zum Schreiben, Löschen oder Ersetzen folgt.

Nicht geprüft: echtes iPhone; Journal mit Einträgen (die frische Welt hat keine).
