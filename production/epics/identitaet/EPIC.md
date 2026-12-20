# Epic: Reederei-Identität

> **Layer**: Core
> **GDD**: design/gdd/reederei-identitaet.md
> **Architecture Module**: `src/systeme/identitaet/` (Fachsystem Reederei-Identität, Stelle `identitaet` der `Kern.SYSTEMORDNUNG`)
> **Status**: Ready
> **Stories**: 14 angelegt (Stand 2026-12-20 nach den Statuszeilen der Story-Dateien: 11 Complete, 3 Ready, 0 Blocked); Tabelle unter „Stories“
> **Control Manifest**: Version 2026-12-12
> **Governing ADRs**: ADR-0002, ADR-0004, ADR-0005, ADR-0008
> **Engine Risk**: HIGH (alle governing ADRs HIGH; Godot 4.7.2, Knowledge Risk HIGH laut `docs/engine-reference/godot/VERSION.md`)
> **Requirements**: TR-identitaet-001 bis TR-identitaet-009 (`docs/architecture/tr-registry.yaml`, beim Anlegen der Stories frisch lesen)
> **Angelegt**: 2026-12-15 durch technical-director (Befund host/024 AC-2, Lücke A: Stelle `identitaet` ohne Produktionsklasse; Epic fehlte, obwohl das GDD existiert)

## Overview

Dieses Epic baut unter `src/systeme/identitaet/` das Fachsystem, das bei der Anlage der Welt als Erstes den Abschnitt `identitaet` (Version 1: `name`, `hausfarbe`, `heimathafen`) anlegt (GDD Regel 8) und ihn über `identitaet_lesen()` für Investitionen und KI-Reederei bereitstellt. Der Heimathafen kommt aus dem Regeldaten-Wert `spieler_heimathafen` (Klasse A, GDD Regel 6). Ein geladener Platz ohne Abschnitt `identitaet` scheitert beim Laden (GDD Edge Cases, keine Migration). Eingabe, Normalisierung und Gültigkeit des Namens (GDD Formulas) sowie das Gründungsblatt folgen in späteren Stories.

## Governing ADRs

| ADR | Decision Summary | Engine Risk |
|-----|------------------|-------------|
| ADR-0002: Spielstand und Speicher-Port | Zustandsabschnitte, Migration und Ladefolge; fehlender Abschnitt `identitaet` lässt das Laden scheitern. | HIGH |
| ADR-0004: Regeldaten, Weltdaten und Datenformat | `spieler_heimathafen` als Regeldaten Klasse A mit Ladeprüfung. | HIGH |
| ADR-0005: Fachsystem-Modulvertrag | `@abstract`-Basisklasse `Fachsystem`, Stelle `identitaet` in der Systemordnung, Abschnitt, Lesesicht, Startzustand. | HIGH |
| ADR-0008: Test- und Messinfrastruktur | gdUnit4 headless, Fakes, Golden-Run. | HIGH |

## Stories

| # | Story | Type | Status | ADR |
|---|-------|------|--------|-----|
| 001 | Modulhülle `Identitaet`, Abschnitt `identitaet` v1 und Startzustand | Integration | Complete | ADR-0005, ADR-0002 |
| 002 | Ladeprüfung des Abschnitts `identitaet` | Logic | Complete | ADR-0005, ADR-0002 |
| 003 | Hausfarben-Daten, Schlüsselliste `hausfarben` und `name_max` | Logic | Complete | ADR-0004 |
| 004 | Lesesicht mit `hausfarbe_hex`, Rückfall Minze und entferntem Heimathafen | Logic | Complete | ADR-0004, ADR-0005, ADR-0001 |
| 005 | Abschnitt zuerst, in der Prüfsumme und bytegleich in Zwischenstand, Fork und Kontrollverlauf | Integration | Complete | ADR-0005, ADR-0001, ADR-0006, ADR-0008 |
| 006 | Modul `UnicodeNamen` mit NFC, Casefolding und erzeugten Tabellen | Logic | Complete | ADR-0011 |
| 007 | Namensformeln `name_live`, `name_normalisiert`, `name_gueltig` | Logic | Complete | ADR-0011 |
| 008 | Zustand des Gründungsblatts (headless) mit `IdentitaetGruendungsdaten` | Logic | Complete | ADR-0014, ADR-0007, ADR-0011 |
| 009 | Szene des Gründungsblatts: Layout, Tupfen, Bewegung | UI | Complete | ADR-0007, ADR-0009 |
| 010 | Gründungsblatt an Host und Einstieg anschließen (Platzhalter ablösen) | Integration | Ready (seit 2026-12-19, ADR-0014 Accepted) | ADR-0014, ADR-0003, ADR-0001, ADR-0002, ADR-0007 |
| 011 | Abbrechen und die Wege über „neue Welt“ | Integration | Ready | ADR-0007, ADR-0002, ADR-0001 |
| 012 | Import übernimmt die Identität ohne Blatt | Integration | Complete | ADR-0002, ADR-0005 |
| 013 | Spike P6: Texteingabe im Web-Build auf iPhone und Android | Integration | Complete | ADR-0009 |
| 014 | Namensfeld mit Bildschirmtastatur und Blatt über der Tastatur | UI | Ready (seit 2026-12-20; Depends on web-plattform/001 und /003, Entscheidung des Nutzers Option A) | ADR-0009, ADR-0011 |

Hinweis 2026-12-19: Die Stories 002 bis 014 nutzen das Control Manifest in der Version 2026-12-16 (der Kopf oben nennt noch 2026-12-12). Sie stützen sich zusätzlich auf ADR-0001, ADR-0003, ADR-0006, ADR-0007, ADR-0009 und ADR-0011, die die Liste „Governing ADRs“ oben nicht nennt.

Hinweis 2026-12-19 (technical-director): Nach der Annahme von ADR-0014 sind die Stories 008 und 010 auf die Manifest-Version 2026-12-19 gehoben. Story 008 legt `IdentitaetGruendungsdaten` mit `bauen` an, Story 010 verdrahtet es im Host. Die Tabelle oben führt bei 002, 003, 005 und 007 noch Ready, die Story-Dateien stehen auf In Review.

## Definition of Done

Alle Stories Complete, Abschnitt `identitaet` in Prüfsumme und Spielstand, `identitaet_lesen()` von Investitionen und KI genutzt.
