# Evidence: spielstand/037 Band „Probe im Browser“ am iPhone

Handlauf am iPhone: nicht gemessen, vom Nutzer am 2026-12-15 als erfolgreich angenommen.

## Chromium (Koordinator, 2026-12-19)

Export „Testbau“, Route `index.html?szene=spielstand_band`, Playwright-Plugin `playwright@claude-plugins-official`, Viewport 390 × 844, frischer Browserkontext je Fall.

| Fall | Konsole | Bild |
|------|---------|------|
| Tab (ohne Emulation) | `ANZEIGEART tab`, `PERSIST angefragt=nein gewaehrt=nein`, `BAND steht`, `ENDE BESTANDEN`; Tipp auf die Pille: `TIPP 1` | `spielstand-band-tab.png`, `spielstand-band-tab-tipp.png` |
| App (`display-mode: standalone` per Init-Skript emuliert) | `ANZEIGEART app`, `PERSIST angefragt=ja gewaehrt=ja`, `BAND fehlt`, `ENDE BESTANDEN` | `spielstand-band-app.png` |

Keine Fehler in der Konsole. Das Band ist hier in der Testszene nach UX R4 gezeichnet; das endgültige Band zeichnet das Presentation-Epic aus `SpielstandLesesicht`.
