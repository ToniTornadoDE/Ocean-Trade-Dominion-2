# Evidence web-plattform/008: Geräte-Speicher `otd.geraet.v1`

**Lauf**: 2026-12-21. Web-Export Preset „Spieler“ (Debug, Stand e06d27e0 plus uncommittete Arbeit anderer Sessions im Arbeitsbaum) in einen Scratchpad-Ordner, eigener statischer Server auf 127.0.0.1 (gezielt per PID beendet), Chromium headless über das Playwright-Plugin, 390×844, `prefers-reduced-motion: reduce` vor dem Start emuliert. Mitschnitt: Ein Init-Skript umhüllt `otdPlattform.melden` und `rueckrufSetzen` und protokolliert jede Rohmeldung des Skripts samt der Angabe, ob der Rückruf von GDScript schon angemeldet war (Spalte „Rückruf“). Was `WebPlattform` daraus macht, belegen die headless Tests; aus dem Browser ist die Lage in GDScript nicht lesbar.

| Schritt | Erwartet | Ergebnis |
|---|---|---|
| `geraetLesen` ohne Eintrag | `""` | `""` |
| `geraetSchreiben` | true, danach lesbar | true; Wert `{"v":1,"bewegung_reduzieren":"an","textgroesse":150}` gelesen |
| Seite neu laden | Wert bleibt | gleicher Wert nach dem Neuladen |
| `setItem` wirft (`QuotaExceededError`, per Skript-Zusatz) | false, alter Wert bleibt | false; alter Wert unverändert |
| `getItem` wirft (`SecurityError`) | `""` | `""` |

Der Lauf ruft die Skript-Funktionen direkt; den Weg über `WebBruecke` (`JavaScriptObject.call`, synchron) ruft im Spiel noch kein Abnehmer. Schlüsselprüfung, werfender Speicher und Trennung vom Spielstand (strukturell: der Schlüssel steht in `src/` nur in `web_plattform.gd`, der Adapter kennt keinen `SpeicherPort`) belegt `tests/integration/web_plattform/plattform_web_geraet_test.gd`. Nach dem Lauf wurde der Eintrag entfernt.

**Gerätelauf iPhone (AC-4, P9):** nicht gemessen (privater Modus, Neustart der Home-Screen-App).
