# Epic: Reederei-Identität

> **Layer**: Core
> **GDD**: design/gdd/reederei-identitaet.md
> **Architecture Module**: `src/systeme/identitaet/` (Fachsystem Reederei-Identität, Stelle `identitaet` der `Kern.SYSTEMORDNUNG`)
> **Status**: Ready
> **Stories**: 1 angelegt (story-001, Modulhülle: Complete); weitere über `/create-stories identitaet`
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

## Definition of Done

Alle Stories Complete, Abschnitt `identitaet` in Prüfsumme und Spielstand, `identitaet_lesen()` von Investitionen und KI genutzt.
