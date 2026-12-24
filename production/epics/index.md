# Epics Index

Last Updated: 2026-12-19
Engine: Godot 4.7.2

Die Epics sind gegen das Control Manifest in der Version 2026-12-12 (`docs/architecture/control-manifest.md`) geschrieben. Stories übernehmen diese Version.

| Epic | Layer | System | GDD | Stories | Status |
|------|-------|--------|-----|---------|--------|
| [Simulationskern](simulationskern/EPIC.md) | Foundation | simulationskern | design/gdd/simulationskern.md | 79 stories (73 Complete, 5 In Review, 1 Ready) | Ready |
| [Weltdaten](weltdaten/EPIC.md) | Foundation | weltdaten | design/gdd/weltdaten.md | 30 stories (30 Complete) | Ready |
| [Spielstand](spielstand/EPIC.md) | Foundation | spielstand | design/gdd/spielstand.md | 55 stories (49 Complete, 5 In Review, 1 Ready) | Ready |
| [Host](host/EPIC.md) | Foundation | host | keines; Anforderungen aus design/gdd/simulationskern.md und ADR-0003 | 28 stories (28 Complete) | Ready |
| [Liniennetz und Takt](liniennetz/EPIC.md) | Core | liniennetz | design/gdd/liniennetz-und-takt.md | 30 stories (30 Complete) | Ready |
| [Fracht und Nachfrage](fracht/EPIC.md) | Core | fracht | design/gdd/fracht-und-nachfrage.md | 33 stories (32 Complete, 1 Ready) | Ready |
| [Schiffe und Reisen](schiffe/EPIC.md) | Core | schiffe | design/gdd/schiffe-und-reisen.md | 37 stories (36 Complete, 1 Ready) | Ready |
| [Engpass und Grundsätze](engpass/EPIC.md) | Core | engpass | design/gdd/engpass-und-grundsaetze.md | 38 stories (38 Complete) | Ready |
| [Wirtschaft und Abrechnung](wirtschaft/EPIC.md) | Core | wirtschaft | design/gdd/wirtschaft-und-abrechnung.md | 31 stories (31 Complete) | Ready |
| [Ereignisse (klein)](ereignisse/EPIC.md) | Feature | ereignisse | design/gdd/ereignisse.md | 16 stories (16 Complete) | Ready |
| [Brennpunkte und Maßnahmen](brennpunkte/EPIC.md) | Feature | brennpunkte | design/gdd/brennpunkte-und-massnahmen.md | 20 stories (20 Complete) | Ready |
| [Investitionen und Netzstile](investitionen/EPIC.md) | Feature | investitionen | design/gdd/investitionen-und-netzstile.md | 18 stories (17 Complete, 1 Ready; Manifest 2026-12-19) | Ready |
| [Nachweis](nachweis/EPIC.md) | Feature | nachweis | design/gdd/nachweis.md | 32 stories (29 Complete, 3 In Review; Manifest 2026-12-19) | Ready |
| [Prognose](prognose/EPIC.md) | Feature | prognose | design/gdd/prognose.md | 24 stories (21 Complete, 2 In Review, 1 Ready; Manifest 2026-12-16) | Ready |
| [KI-Reederei](ki/EPIC.md) | Feature | ki | design/gdd/ki-reederei.md | 19 stories (18 Complete, 1 Ready; Manifest 2026-12-20) | Ready |
| [Reederei-Identität](identitaet/EPIC.md) | Core | identitaet | design/gdd/reederei-identitaet.md | 14 stories (14 Complete; Manifest 2026-12-16, Stories 008 und 010 2026-12-19) | Complete |
| [Test-Messung](messung/EPIC.md) | Feature | messung | design/gdd/test-messung.md | 14 stories (11 Complete, 2 In Review, 1 Blocked) | Ready |
| [Einstieg](einstieg/EPIC.md) | Presentation | einstieg | design/gdd/einstieg.md | 36 stories (19 Complete, 3 In Progress: 019 AC-2 teilweise, 021 wartet auf iPhone und Playtest, 022 „Was ist neu“; neuer Einstieg: 023 und 025 In Review, 024, 026 und 027 Ready, 028 bis 036 Blocked durch andere Stories; Manifest 2026-12-21) | In Progress |
| [Karte und Netzdarstellung](karte/EPIC.md) | Presentation | karte | design/gdd/karte-und-netzdarstellung.md | 42 stories (16 Done, 13 In Review, 2 In Progress, 8 Ready, 3 Blocked) | Ready |
| [Zeitraffer, Rückkehr, Logbuch](zeitraffer/EPIC.md) | Presentation | zeitraffer | design/gdd/zeitraffer-rueckkehr-logbuch.md | 19 stories (12 Complete, 7 In Review) | Ready |
| [Entscheidungs-Oberfläche](entscheidung/EPIC.md) | Presentation | oberflaeche | design/gdd/entscheidungs-oberflaeche.md | 38 stories (12 Complete, 22 In Review, 2 In Progress, 2 Ready; Manifest 2026-12-21) | Ready |
| [Web-Plattform](web-plattform/EPIC.md) | Foundation | web-plattform | keines; Anforderungen aus ADR-0009 | 10 stories (5 Complete, 5 In Review mit offenem Gerätelauf; Manifest 2026-12-21, 005 bis 009 angelegt 2026-12-21, 010 am 2026-12-22) | Ready |

**Zählweise (2026-12-16).** Die Spalte Stories zählt die Story-Dateien je Epic-Ordner und deren eigene Statuszeile, weil die Tabellen `## Stories` in mehreren EPIC.md-Dateien hinter den Story-Dateien zurückliegen (zum Beispiel führt die Tabelle im Simulationskern 58 Zeilen mit 8 Complete, im Ordner liegen 62 Dateien mit 60 Complete). Die Spalte Status übernimmt die Statuszeile im Kopf jeder EPIC.md; dort steht überall noch Ready, auch bei Epics, deren Stories alle Complete sind. Über alle Epics sind es 365 Story-Dateien, davon 344 Complete, 5 In Progress und 16 Ready.

**Übertrag an noch nicht angelegte Epics.** Zeitraffer, Rückkehr, Logbuch: AC-B1 aus simulationskern/story-024 (AC-31, Logbuch-Zusammenfassungen gleich bei Abnehmer und Überspringen; Umschnitt 2026-12-14).
