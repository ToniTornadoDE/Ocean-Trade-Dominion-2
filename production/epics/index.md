# Epics Index

Last Updated: 2026-12-16
Engine: Godot 4.7.2

Die Epics sind gegen das Control Manifest in der Version 2026-12-12 (`docs/architecture/control-manifest.md`) geschrieben. Stories übernehmen diese Version.

| Epic | Layer | System | GDD | Stories | Status |
|------|-------|--------|-----|---------|--------|
| [Simulationskern](simulationskern/EPIC.md) | Foundation | simulationskern | design/gdd/simulationskern.md | 67 stories (65 Complete, 2 Ready) | Ready |
| [Weltdaten](weltdaten/EPIC.md) | Foundation | weltdaten | design/gdd/weltdaten.md | 30 stories (29 Complete, 1 In Progress) | Ready |
| [Spielstand](spielstand/EPIC.md) | Foundation | spielstand | design/gdd/spielstand.md | 47 stories (37 Complete, 2 In Progress, 8 Ready) | Ready |
| [Host](host/EPIC.md) | Foundation | host | keines; Anforderungen aus design/gdd/simulationskern.md und ADR-0003 | 27 stories (26 Complete, 1 Ready) | Ready |
| [Liniennetz und Takt](liniennetz/EPIC.md) | Core | liniennetz | design/gdd/liniennetz-und-takt.md | 29 stories (28 Complete, 1 Ready) | Ready |
| [Fracht und Nachfrage](fracht/EPIC.md) | Core | fracht | design/gdd/fracht-und-nachfrage.md | 31 stories (30 Complete, 1 In Progress) | Ready |
| [Schiffe und Reisen](schiffe/EPIC.md) | Core | schiffe | design/gdd/schiffe-und-reisen.md | 36 stories (35 Complete, 1 Ready) | Ready |
| [Engpass und Grundsätze](engpass/EPIC.md) | Core | engpass | design/gdd/engpass-und-grundsaetze.md | 37 stories (37 Complete) | Ready |
| [Wirtschaft und Abrechnung](wirtschaft/EPIC.md) | Core | wirtschaft | design/gdd/wirtschaft-und-abrechnung.md | 29 stories (26 Complete, 3 Ready) | Ready |
| [Ereignisse (klein)](ereignisse/EPIC.md) | Feature | ereignisse | design/gdd/ereignisse.md | 16 stories (16 Complete) | Ready |
| [Brennpunkte und Maßnahmen](brennpunkte/EPIC.md) | Feature | brennpunkte | design/gdd/brennpunkte-und-massnahmen.md | 20 stories (19 Complete, 1 In Progress) | Ready |
| [Investitionen und Netzstile](investitionen/EPIC.md) | Feature | investitionen | design/gdd/investitionen-und-netzstile.md | 1 story (1 Complete; Rest: /create-stories) | Ready |
| [Nachweis](nachweis/EPIC.md) | Feature | nachweis | design/gdd/nachweis.md | Not yet created | Ready |
| [Prognose](prognose/EPIC.md) | Feature | prognose | design/gdd/prognose.md | Not yet created | Ready |
| [KI-Reederei](ki/EPIC.md) | Feature | ki | design/gdd/ki-reederei.md | 1 story (1 Complete; Rest: /create-stories) | Ready |
| [Reederei-Identität](identitaet/EPIC.md) | Core | identitaet | design/gdd/reederei-identitaet.md | 1 story (1 Complete; Rest: /create-stories) | Ready |
| [Test-Messung](messung/EPIC.md) | Feature | messung | design/gdd/test-messung.md | Not yet created | Ready |
| [Einstieg](einstieg/EPIC.md) | Presentation | einstieg | design/gdd/einstieg.md | 10 stories (2 Complete, 6 Ready, 2 Blocked; Manifest 2026-12-16) | Ready |

**Zählweise (2026-12-16).** Die Spalte Stories zählt die Story-Dateien je Epic-Ordner und deren eigene Statuszeile, weil die Tabellen `## Stories` in mehreren EPIC.md-Dateien hinter den Story-Dateien zurückliegen (zum Beispiel führt die Tabelle im Simulationskern 58 Zeilen mit 8 Complete, im Ordner liegen 62 Dateien mit 60 Complete). Die Spalte Status übernimmt die Statuszeile im Kopf jeder EPIC.md; dort steht überall noch Ready, auch bei Epics, deren Stories alle Complete sind. Über alle Epics sind es 365 Story-Dateien, davon 344 Complete, 5 In Progress und 16 Ready.

**Übertrag an noch nicht angelegte Epics.** Zeitraffer, Rückkehr, Logbuch: AC-B1 aus simulationskern/story-024 (AC-31, Logbuch-Zusammenfassungen gleich bei Abnehmer und Überspringen; Umschnitt 2026-12-14).
