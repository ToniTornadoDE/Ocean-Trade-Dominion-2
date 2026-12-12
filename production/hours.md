# Stundenliste

Hier stehen die Personenstunden des Entwicklers, getrennt nach Topf. Agenten-Laufzeit zählt nicht.

**Deckel:**
- Bau: 300 h. Technical Setup und Spikes zählen mit.
- Design: 90 h.
- Stopp am 31. Oktober 2027.

**Prüfpunkt A:** 40 h Bau, gezählt ab dem Ende von Technical Setup (Entscheidung vom 2026-11-21).

**Ende Technical Setup: 2026-12-13 (Nutzerentscheidung 2026-12-12).** Grundlage sind die Accepted Risks und Concern 5 in `production/gate-checks/gate-check-production-2026-12-12.md`. Arbeit bis einschließlich 2026-12-13 zählt in den Topf Setup. Ab 2026-12-14 läuft der Zähler „Prüfpunkt A, ab Setup-Ende“, er beginnt mit 0.

**Grenze für Technical Setup:** Erreicht der Topf Setup 35 h, prüft der Nutzer neu, ob der Plan noch hält (Entscheidung vom 2026-11-22, Producer-Concern 3 aus `production/gate-checks/gate-check-technical-setup-2026-11-22.md`).

**Pflege:**
- Claude schlägt den Eintrag am Ende jeder Sitzung vor, der Nutzer bestätigt ihn.
- Einmal pro Woche wird die Liste mit den Zeitstempeln der Transkripte abgeglichen.

Schätzung: `production/estimates/mvp-estimate-2026-11-21.md`.

**Nachtrag vom 2026-12-12:** Die Zeilen ab 2026-12-06 (abends) bis 2026-12-12 sind nachgetragen und aus dem Git-Log geschätzt. Gezählt ist nur die Personenzeit, also die Zeit, in der die Person liest, entscheidet und freigibt. Die Laufzeit der Agenten zwischen den Freigaben zählt nicht. Grundlage je Zeile sind das Zeitfenster der Commits und die Zahl der Freigaben darin. Die Werte sind auf halbe Stunden gerundet und sollen von der Person geprüft und bei Bedarf korrigiert werden. Architektur-Reviews, ADR-Annahme, Control Manifest, Gate-Checks, Epics, Stories und Sprint-Plan stehen im Topf Setup. UX-Specs, UX-Reviews, Player Journey, Accessibility und Pattern Library stehen im Topf Design.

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
| 2026-12-06 (abends) | Setup | 1,0 | Nachgetragen, geschätzt aus Git-Log. Commits 21:45 bis 22:18: `b2a2a1f` gdUnit4, Testordner und CI; `6875c64` Architektur-Review mit 241 TR-IDs; `09adeac`, `f632d7e`, `d22f836` kleine Korrekturen; `2c51ee1` ADR-Ergänzungen aus dem Review; `f0487e7` Folgepunkte des Reviews (Welt im Speicher ohne IndexedDB). |
| 2026-12-06 (abends) | Design | 1,0 | Nachgetragen, geschätzt aus Git-Log. `9e32834` (22:16): UX-Spec Hauptbildschirm mit Mockups, Freigabe in vier Blöcken über den Tag. Die Zeile vom 2026-12-06 oben (`da925e4`, `dff2672`, `cfb3d9f`) ist hier nicht noch einmal gezählt. |
| 2026-12-07 | Setup | 0,5 | Nachgetragen, geschätzt aus Git-Log. Commits 19:55 bis 20:01: zweites Architektur-Review, drei ADR-Formulierungslücken, Ergebnisse des Test-Setups in ADR-0008. |
| 2026-12-07 | Design | 1,0 | Nachgetragen, geschätzt aus Git-Log. Commits 19:55 bis 20:50: UX-Specs Brennpunkte mit Prognoselinie sowie Hafen-, Linien- und Schiffspanels, je mit Mockups. |
| 2026-12-08 | Design | 2,5 | Nachgetragen, geschätzt aus Git-Log. Commit 06:43 (UX-Spec Kontor) und Commits 21:47 bis 22:30: UX-Specs Investieren und Spielstand, Accessibility-Anforderungen, Pattern Library mit Mockups, Folge-Änderungen an GDDs und UX-Specs. |
| 2026-12-09 | Design | 2,0 | Nachgetragen, geschätzt aus Git-Log. Commits 08:32 (UX-Reviews, Freigabe von fünf UX-Dokumenten) und 19:13 bis 20:55: Entscheidungen zu den Review-Folgen in GDDs, Specs und ADR-0002, Mockups aufgefrischt, Player Journey als Entwurf und Freigabe. |
| 2026-12-10 | Design | 1,0 | Nachgetragen, geschätzt aus Git-Log. Commits 20:16 bis 21:06: UX-Spec Einstieg mit Mockups, zwei UX-Review-Läufe mit Nacharbeit, Freigabe, Verknüpfung mit der Player Journey. |
| 2026-12-10 | Setup | 1,0 | Nachgetragen, geschätzt aus Git-Log. Commits 22:06 bis 22:36: Gate-Check Technical Setup (FAIL), Entscheidung zum ADR-Weg bis Prüfpunkt A, Architektur-Review, Entscheidung zum Uhrpfad (I1). |
| 2026-12-11 | Setup | 2,0 | Nachgetragen, geschätzt aus Git-Log. Commits 13:23 bis 13:49 (offene ADR-Punkte, Nutzerentscheidungen in die GDDs), 16:26 (Architektur-Review) und 21:53 bis 22:34 (Fixes I1 bis I5, Re-Review, Fixes R1 bis R7, Annahme von ADR-0001 bis ADR-0008). |
| 2026-12-12 | Setup | 3,0 | Nachgetragen, geschätzt aus Git-Log. Commit 15:30 (Control Manifest) und Commits 21:56 bis 22:53: ADR-Widersprüche, Entscheidung zum Invariantenbruch nach dem Laden, Gate-Check Lauf 2, Stage Pre-Production, Foundation- und Core-Epics, Entscheidungen R3 und K1, 290 Stories, Sprint-Plan 001 mit QA-Plan, Gate-Check Production, Stage Production. |

## Stand

| Topf | Verbraucht | Deckel | Rest |
|---|---|---|---|
| Design | 26,0 | 90 | 64,0 |
| Bau, davon Setup 10,5 und Spikes 2,1 | 12,6 | 300 | 287,4 |
| Prüfpunkt A, ab Setup-Ende (ab 2026-12-14) | 0 | 40 | 40 |
| Setup (Auslöser für neue Prüfung) | 10,5 | 35 | 24,5 |

Der Setup-Topf hat den Auslöser von 35 h nicht erreicht (Stand 2026-12-12). Bis zum Setup-Ende am 2026-12-13 bleiben 24,5 h Abstand; Arbeit am 2026-12-13 wird noch in den Topf Setup gebucht.
