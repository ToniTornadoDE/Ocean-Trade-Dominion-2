# Tab oder App im echten Start (GDD Spielstand Regel 18, AC-39)

Datum: 2026-12-22. Web-Export „Spieler“, Chromium über Playwright, 390 × 844, Safe Area 47/34 dp. Die App ist nachgestellt:
`matchMedia` meldet `display-mode: standalone`. `navigator.storage.persist` ist mit einem Zähler umhüllt.

## Fehler

Der Host fragt die Anzeigeart ab, bevor er die Datenbank öffnet. Der `IdbAdapter` lud das Brücken-Skript aber erst beim
Öffnen und antwortete bis dahin fest mit „Tab“. Der Beleg zu Story 037 zeigte das nicht, weil seine Testszene zuerst öffnet.
Seit der Korrektur laden `anzeigeart_abfragen`, `persist_anfragen` und `speicher_schaetzen` das Skript selbst.

## Ergebnis

Je Fall ein erster Start mit leerem Speicher, eine Gründung und ein Neuladen.

| Bau | Art | `persist()` je Start | Erster Bildschirm | Band „Probe im Browser“ auf der Karte |
| ---- | ---- | ---- | ---- | ---- |
| `3d61c645` | App | 0 | „Als App installieren“ | steht |
| `3d61c645` | Tab | 0 | „Als App installieren“ | steht |
| mit Korrektur | App | 1 | Gründungsblatt | fehlt |
| mit Korrektur | Tab | 0 | „Als App installieren“ | steht |

Bilder nach der Korrektur: `spielstand-anzeigeart-app-start.png`, `spielstand-anzeigeart-app-karte.png`,
`spielstand-anzeigeart-tab-start.png`, `spielstand-anzeigeart-tab-karte.png`. Die Browserkonsole blieb ohne Fehler.

Nicht geprüft: echtes iPhone; ob der Browser `persist()` gewährt.
