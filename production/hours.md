# Stundenliste

Hier stehen die Personenstunden des Entwicklers, getrennt nach Topf. Agenten-Laufzeit zählt nicht.

**Deckel:**
- Bau: 300 h. Technical Setup und Spikes zählen mit.
- Design: 90 h.
- Stopp am 31. Oktober 2027.

**Prüfpunkt A:** 40 h Bau, gezählt ab dem Ende von Technical Setup (Entscheidung vom 2026-11-21).

**Grenze für Technical Setup:** Erreicht der Topf Setup 35 h, prüft der Nutzer neu, ob der Plan noch hält (Entscheidung vom 2026-11-22, Producer-Concern 3 aus `production/gate-checks/gate-check-technical-setup-2026-11-22.md`).

**Pflege:**
- Claude schlägt den Eintrag am Ende jeder Sitzung vor, der Nutzer bestätigt ihn.
- Einmal pro Woche wird die Liste mit den Zeitstempeln der Transkripte abgeglichen.

Schätzung: `production/estimates/mvp-estimate-2026-11-21.md`.

| Datum | Topf | Stunden | Notiz |
|---|---|---|---|
| 2026-11-08 | (vor Gate) | 3,0 | Konzepttag mit Prototypen, Netz-Web-Spike und Engine-Setup. Zählt nicht gegen einen Deckel. |
| 2026-11-08 bis 2026-11-21 | Design | 15,0 | Rekonstruiert aus Transkripten, Spanne 12 bis 18 h. Festgelegt vom Nutzer am 2026-11-21. |
| 2026-11-09 | Bau | 2,1 | Spikes Simulationskern 1 bis 3 (40 + 17 + 70 Min). |
| 2026-11-21 | Setup | 0,5 | `bdd745f`: Web-Export-Referenz und Leistungsbudgets. Rekonstruiert. |
| 2026-11-21 | Setup | 0,5 | `/estimate` für das MVP. Vom Nutzer bestätigt. |
| 2026-11-21 (ab 22:41) bis 2026-11-22 | Design | 2,0 | Nachzüge aus dem Cross-Review, Status-Zellen, Tag-Listen, Safari-Recheck, Gate-Check Technical Setup Lauf 2. Vom Nutzer genannt. |
| 2026-11-22 (ab 22:30) bis 2026-11-23 | Design | 1,0 | Warnungen des Cross-Reviews eingeordnet und behoben, D5, Gate-Check Lauf 3. Vom Nutzer genannt. |
| 2026-11-23 bis 2026-11-24 | Setup | 2,0 | `/create-architecture`: Architektur-Dokument und ADR-0001 bis ADR-0008 als Entwurf. Vom Nutzer bestätigt am 2026-12-06. |
| 2026-12-06 | Design | 0,5 | Freigaben der GDD-Folge-Änderungen je GDD, AC `preis_abweichend`, Ort der N18-Warnung nach Mockup. Vom Nutzer bestätigt. |

## Stand

| Topf | Verbraucht | Deckel | Rest |
|---|---|---|---|
| Design | 18,5 | 90 | 71,5 |
| Bau, davon Setup 3,0 und Spikes 2,1 | 5,1 | 300 | 294,9 |
| Prüfpunkt A, ab Setup-Ende | 0 | 40 | 40 |
| Setup (Auslöser für neue Prüfung) | 3,0 | 35 | 32,0 |
