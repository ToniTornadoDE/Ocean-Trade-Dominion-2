# Epic: Entscheidungs-Oberfläche

> **Layer**: Presentation
> **GDD**: design/gdd/entscheidungs-oberflaeche.md
> **Architecture Module**: `src/anzeige/oberflaeche/` (Presentation, Bildschirm Oberfläche; System-ID in `docs/architecture/tr-registry.yaml`: `oberflaeche`)
> **Status**: Ready
> **Stories**: Not yet created — run `/create-stories entscheidung`
> **Control Manifest**: Version 2026-12-20
> **Governing ADRs**: ADR-0005, ADR-0006, ADR-0007, ADR-0009; dazu ADR-0003 und ADR-0008
> **Engine Risk**: HIGH (ADR-0005, ADR-0006, ADR-0007, ADR-0009 HIGH; Godot 4.7.2, Knowledge Risk HIGH laut `docs/engine-reference/godot/VERSION.md`; Eingabe mit doppeltem Fokus seit 4.6)
> **Requirements covered by Accepted ADRs**: 13 / 13

Slug und System-ID weichen voneinander ab: Der Ordner heißt `entscheidung`, TR-IDs, Code und Tests heißen `oberflaeche` (`TR-oberflaeche-*`, `src/anzeige/oberflaeche/`, `tests/unit/oberflaeche/`, `tests/integration/oberflaeche/`).

## Overview

Dieses Epic baut unter `src/anzeige/oberflaeche/` alles, was der Spieler außer der Karte anfasst: die Leiste am unteren Rand mit drei Knöpfen (Brennpunkte, Kontor, Nah/Welt), den Sheet-Stapel mit höchstens zwei Ebenen, die Panels für Hafen und Linie, Kontor, Investieren, Kredit und Tilgen, Grundsätze, Darstellung, den Abrechnungsbogen und die Hinweise am Bildrand. Die Oberfläche ist der einzige Ort, an dem Spielerkommandos entstehen. Sie liest nur Lesesichten über `LesesichtPort` und den Kern-Status über `kern_status()` (ADR-0007 §2, ADR-0005 §7). Jedes Kommando prüft sie vor der Anzeige mit `kommando_pruefen` oder `kauf_vorpruefen` und sendet es erst nach dem Bestätigen über `KommandoPort`. Danach wartet sie auf die Journal-Bestätigung; es ist immer nur ein Kommando unterwegs. Die Prognose steuert sie über `PrognosePort` (ADR-0006 §2): höchstens drei Kandidaten, Verwerfen beim Schließen und Überdecken, genau ein neuer Lauf je Bestätigen. Die Karte meldet Treffer; die Oberfläche entscheidet, was sich öffnet, ruft die Karte für Nah, Welt, Fokus, Linienfilter, Hafenauswahl und Hafenwahl und meldet jede Sheet-Oberkante. Safe Area, Systemgeste Zurück, Tastatur nur in zwei Feldern, Querformat-Hinweis und Geräte-Speicher für „Bewegung reduzieren“ und Textgröße kommen aus dem Web-Plattform-Bündel (ADR-0009). Alle Maße folgen den sieben Formeln des GDD (`leiste_gesamt`, `pille_b`, `daumen_oben`, `bedien_h`, `sheet_oben`, `bogen_oben`, `zieh_zu`); Bedienelemente liegen unter `daumen_oben`.

Risiken: Der getrennte Touch-Fokus von Godot 4.6 (GDD OQ-9) und die Journal-Bestätigung unter Last (OQ-10) sind am Gerät zu prüfen. Wortlaute und Ablehnungstexte gehören den Fachsystemen; die Oberfläche hat nur eigene Schlüssel mit Präfix `eo_`.

## Governing ADRs

| ADR | Decision Summary | Engine Risk |
|-----|------------------|-------------|
| ADR-0005: Fachsystem-Modulvertrag | Lesesichten der Fachsysteme, Sender und Lesewege (§7): nur die Oberfläche sendet, Fachsysteme besitzen ihre Kommandoarten. Deckt TR-oberflaeche-001 und -002 (mit ADR-0007). | HIGH |
| ADR-0006: Prognose- und Nachweis-Pipeline | `PrognosePort` mit `lauf_anfordern` und `lauf_verwerfen` (§2), Sonderfall „ein Bestätigen, genau ein neuer Lauf“ (EO Regel 15). Deckt TR-oberflaeche-005. | HIGH |
| ADR-0007: Darstellung: Lesesichten, Ereignisstrom, Render-on-Demand | Lesesichten als einziger Leseweg, `kern_status()`, `kommando_pruefen` und `kommando_senden`, Warten auf das Journal (§2); offene Sheets als Darstellungszustand (§1); Antwortbudgets und doppelter Fokus (§5, §7); Vorgaben für reduzierte Bewegung und Geräte-Einstellungen (§8). Deckt TR-oberflaeche-001 bis -004, -006, -010 und -012. | HIGH |
| ADR-0009: Web-Plattform-Bündel | Safe Area `safe_o`/`safe_u` (§4), Systemgeste Zurück (§5), Geräte-Speicher (§8), Bildschirmtastatur nur bei „Import als Text“ und im Namensfeld (§9; W4 aufgelöst 2026-12-14), Querformat (§12). Deckt TR-oberflaeche-007, -008, -009, -011 und -013. | HIGH |
| ADR-0003: Host, Hauptschleife und Web-Plattform | Host liefert Bildmaß, Sichtbarkeit und Plattformlage an die Darstellung. Keine eigene TR dieses Epics. | HIGH |
| ADR-0008: Test- und Messinfrastruktur | gdUnit4 headless, Fakes (`FAKE_KARTE`, `FAKE_LS`, `FAKE_KERN`), Test-Seams. Keine eigene TR dieses Epics. | HIGH |

## GDD Requirements

| TR-ID | Requirement | ADR Coverage |
|-------|-------------|--------------|
| TR-oberflaeche-001 | 17 liest keinen Kernzustand direkt, nur Lesesichten über `LesesichtPort` und `kern_status()`; Kommandos über `KommandoPort`, 17 ist die einzige Darstellungskomponente mit Zugriff darauf. | ADR-0005 §7, ADR-0007 §2 ✅ |
| TR-oberflaeche-002 | Jedes Maßnahmen-Feld wird beim Öffnen und bei jedem neuen Snapshot mit `kommando_pruefen` geprüft, bei gleicher Snapshot-ID nicht erneut; jeder Kauf mit `kauf_vorpruefen`; wirkungsfrei, keine Eingriffs-ID. | ADR-0007 §2, ADR-0005 §7 ✅ |
| TR-oberflaeche-003 | Senden über `kommando_senden`; danach keine Eingabe bis Journal-Bestätigung oder `nicht_gesichert`; ein Kommando unterwegs; nach `sichern_verzug_ms` 100 ms „Wird gesichert“. | ADR-0007 §2 ✅ |
| TR-oberflaeche-004 | Kern-Status über `kern_status()`; nicht Live: alle Primärknöpfe gesperrt („Netz holt auf“), Ansehen bleibt; nach Rückkehr zu Live neu prüfen; Meldungen des Spielstands über dessen Lesesicht. | ADR-0007 §2 ✅ |
| TR-oberflaeche-005 | Prognose-Steuerung: Kandidaten (≤ 3), Öffnen, Schließen, Wahl, „Katalog neu lesen“; Verwerfen beim Schließen oder Überdecken; Neustart nur bei geänderter Kandidatenliste, nach dem Bestätigen und beim erneuten Öffnen; ein Bestätigen ergibt genau einen neuen Lauf. | ADR-0006 §2 ✅ |
| TR-oberflaeche-006 | Sheet-Stapel mit höchstens 2 Ebenen, rückt nach; bei jedem Öffnen, Wechsel, Höhenwechsel und Schließen geht `sheet_oben` an die Karte. | ADR-0007 §1 ✅ (Vertrag) |
| TR-oberflaeche-007 | Safe-Area-Maße `safe_o`, `safe_u` aus iOS Safari und Home-Screen-App für `leiste_gesamt`, `daumen_oben`, `massstab_ue`. | ADR-0009 §4 ✅ |
| TR-oberflaeche-008 | Systemgeste Zurück: Ebene 2 wie „‹ Zurück“, Ebene 1 wie Schließen, Ruhe ohne Wirkung; Seite wird nie verlassen oder neu geladen. | ADR-0009 §5 ✅ |
| TR-oberflaeche-009 | Keine Bildschirmtastatur außer bei „Import als Text“ und im Namensfeld des Gründungsblatts; Beträge über Stufen-Chips, Häfen über die Karte. | ADR-0009 §9 ✅ |
| TR-oberflaeche-010 | Wahl im nächsten Bild sichtbar (≤ 16 ms); Sheet beginnt ≤ 33 ms nach dem Kartentreffer, fährt in 200 ms ein; Griff folgt dem Finger 1:1. | ADR-0007 §5, §7 ✅ |
| TR-oberflaeche-011 | Querformat: Vollbild-Hinweis über allem, keine Eingabe; Sheets und Wahl bleiben, Simulation läuft weiter. | ADR-0009 §12 ✅ |
| TR-oberflaeche-012 | Texte über Sprachschlüssel der besitzenden Systeme, eigene mit Präfix `eo_`; Druckzustand und Wahl mit doppeltem Fokus (Godot 4.6) offen. | ADR-0007 §7 ✅ |
| TR-oberflaeche-013 | Geräte-Einstellungen in eigenem Geräte-Speicher außerhalb des Spielstands, nicht im Export, bleiben bei „Neue Welt“ und Import; Rückfall „System“; scheitert das Schreiben, gilt die Wahl bis zum Neuladen („Gilt nur bis zum Neuladen.“). | ADR-0009 §8 ✅ |

Abdeckung: 13 von 13 Anforderungen sind durch Accepted-ADRs gedeckt. Quellen: `docs/architecture/tr-registry.yaml` (Anforderungstexte, gekürzt) und die Tabellen „GDD Requirements Addressed“ der ADRs. TR-oberflaeche-007, -008, -009, -011 und -013 stehen in `docs/architecture/requirements-traceability.md` (Stand 2026-12-11) noch auf „❌ geplant“; ADR-0009 (Accepted 2026-12-14) deckt sie seither. Kein Proposed-ADR vorhanden (15 von 15 Accepted, `adr-status.sh` 2026-12-21).

## Untraced Requirements

None.

## Offene Punkte vor Stories

- **EO OQ-1 und OQ-2** („vor `/create-epics`“, Safe Area und Systemgeste Zurück): beantwortet durch ADR-0009 §4 und §5.
- **EO OQ-5** (Daumen auf großen Geräten, `daumen_anteil` 1/3, „Gerätetest vor `/create-epics`“): weiter offen; Gerätetest beim Bau, `daumen_anteil` ist Tuning Knob. Keine Sperre (Stufe standard, Presentation).
- **EO OQ-12 / BP-OQ-3** (Fokus über dem Hafen-Sheet auf 320 × 568, „vor `/create-epics`“): weiter offen; betrifft auch die Karte (`auto_versatz`). Keine Sperre.
- **EO OQ-9** (doppelter Fokus, Godot 4.6): erster UI-Spike. **EO OQ-10** (Journal unter Last): Prüfpunkt A. **EO OQ-3** (Screenreader, AccessKit): bis Alpha. **EO OQ-4** (N = 3): erster MVP-Spieltest (AC-41).
- **UX-Specs:** `design/ux/hauptbildschirm.md`, `brennpunkt.md`, `kontor.md`, `investieren.md`, `panels.md`, `spielstand.md`, `interaction-patterns.md`.

## Schon gebaut (aus anderen Epics)

- `src/anzeige/hinweisband_werte.gd` (Spielstand-Story 037) und `src/anzeige/spielstand_meldungen_werte.gd` (Spielstand-Story 038): Werte des Hinweisbands und der Spielstand-Meldungen. Stories dieses Epics nutzen sie und bauen sie nicht neu.
- Gründungsblatt (`src/anzeige/identitaet/`) und Einstieg (`src/anzeige/einstieg/`): Epics Complete; die Oberfläche bindet nur die Rufe „Hervorheben“ und die Eingabesperre an (Einstieg TR-einstieg-008).

## An dieses Epic verwiesen (aus anderen Epics)

- **Brennpunkte und Maßnahmen:** AC-27 (Doppeltipp, `wartet_auf_sicherung`, `nicht_gesichert` am Sheet), AC-31 bis AC-36 (Liste, Sheet, Sonderlagen, Übernahmezeitpunkte der Liste, Karte im Fokus, Sicherungsablauf), Anzeige-Teile von AC-8 und AC-26, TR-brennpunkte-009 (Übernahme der Liste nur bei Öffnen, Schließen, Annahme; erstes Bild ≤ 100 ms).
- **Investitionen und Netzstile:** AC-36 und AC-37 (UI).
- **Prognose:** AC-42 und AC-43 (UI, Prognose-Zeile).
- **Nachweis:** TR-nachweis-017, Anzeige des Hinweises „Damit bleibt der Nachweis ab {Wochentag} {Uhrzeit} ohne Ergebnis.“ vor dem Bestätigen.
- **Tippantwort ≤ 100 ms:** TR-wirtschaft-010, TR-engpass-010, TR-liniennetz-012, TR-schiffe-012.
- **UI-Kriterien, die deren Epics „einem Presentation-Epic“ zuweisen:** Wirtschaft AC-48 bis AC-56, Engpass AC-33 bis AC-43, Schiffe AC-49 bis AC-58. `/create-stories entscheidung` ordnet die Teile mit Sheets, Panels und Kommandos diesem Epic zu, Zeichen auf der Karte bleiben beim Epic Karte und Netzdarstellung.

## Definition of Done

- Every story implemented, reviewed and closed with `/story-done`
- Every acceptance criterion of design/gdd/entscheidungs-oberflaeche.md (AC-1 bis AC-48) verified, dazu die oben verwiesenen Kriterien
- Logic and Integration stories have passing tests in `tests/unit/oberflaeche/` and `tests/integration/oberflaeche/`
- Visual/Feel and UI stories have retained screenshots in `production/qa/evidence/`
  (a lead sign-off too for Visual/Feel; `art-director` für den Abrechnungsbogen, AC-37)
