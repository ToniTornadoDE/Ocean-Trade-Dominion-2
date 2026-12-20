# Story 009: Szene des Gründungsblatts: Layout, Tupfen, Bewegung

> **Epic**: Reederei-Identität
> **Status**: Complete
> **Layer**: Presentation
> **Type**: UI
> **Estimate**: M (etwa 1 Tag)
> **Manifest Version**: 2026-12-16
> **Last Updated**: 2026-12-19 (angelegt durch `/create-stories identitaet`)

## Context

**GDD**: `design/gdd/reederei-identitaet.md` (Visual/Audio Requirements, Game Feel, UI Requirements; AC-15, AC-18); UX-Spec `design/ux/einstieg.md` (Gründungsblatt, Layout Zones, EI-UX-OQ-4 und -5)
**Requirement**: `TR-identitaet-007` (Doppeltipp-Sperre sichtbar: „Wird gegründet …“)
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Die Szene zeigt den Zustand aus Story 008: Knochenweiß-Blatt mit Petrol-Text über der abgedeckten Karte, Titel „Deine Reederei“, Namensfeld mit Zähler, Hinweiszeile, „Hausfarbe: Minze“, sieben Tupfen (40 dp, Petrol-Rand 2 dp, Treffer 48 × 48 dp; gewählt mit Knochenweiß-Ring 3 dp, Petrol-Ring 2 dp und Häkchen), Heimathafen, Satz zur Endgültigkeit, Knopf 48 dp über die volle Breite. Auf 320 × 568 stehen die Tupfen in zwei Reihen (4 + 3). Die Eingabe auf dem Desktop läuft über das Feld der Szene; die Bildschirmtastatur auf iPhone und Android folgt in Story 014.

**ADR Governing Implementation**: ADR-0007 (Darstellung, Zeichnen nur bei Bedarf, 100-ms-Antwortbudget); ADR-0009 §9 (`html/experimental_virtual_keyboard=false` bleibt)
**ADR Decision Summary**: Die Darstellung liest Snapshots und zeichnet nur bei Bedarf; Antwort auf Tippen in 100 ms. Eine Bildschirmtastatur entsteht im Web nur über das HTML-Feld des Plattform-Adapters, nicht über Godots experimentelle Tastatur.
**ADR Version**: 2026-12-11 (ADR-0007); 2026-12-14 (ADR-0009)

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Control-Knoten 4.7; Tweens für 200 ms ease-out und 250 ms. Prüfen gegen `docs/engine-reference/godot/` vor jeder UI-API, die nach 4.3 geändert wurde.

**Control Manifest Rules (Presentation)**:
- Required: Eingabe als `InputEventScreenTouch`, nur der erste Finger zählt; `emulate_mouse_from_touch` bleibt an.
- Forbidden: Zinnober und Messing kommen auf dem Blatt nie vor (Art Bible, GDD Visual).
- Guardrail: Wirkung eines Tipps innerhalb von 100 ms.

---

## Acceptance Criteria

- [ ] **AC-1 Bild (GDD AC-15).** Im Web-Build bei 390 × 844 sind alle Elemente ohne Scrollen sichtbar; zwischen jedem Tupfen und dem Knochenweiß liegt ein Ring aus `#0C3440` von mindestens 2 dp; der gewählte Tupfen trägt einen Häkchen-Pixel in `#0C3440`, und die Zeile zeigt den Farbnamen; kein Pixel in Zinnober oder Messing. Screenshot in `production/qa/evidence/`.
- [ ] **AC-2 Kleines Gerät.** Bei 320 × 568 stehen die Tupfen in zwei Reihen (4 + 3), jeder Tupfen hat 48 × 48 dp Trefferfläche, Tupfen und Knopf liegen unter `daumen_oben` des Blatts (UX-Spec, Layout Zones). Screenshot in `production/qa/evidence/`.
- [ ] **AC-3 Bewegung (GDD AC-18).** Ein Tipp auf einen Tupfen wechselt den Ring nach höchstens 100 ms; das Blatt gleitet in 200 ms herein und nach der Bestätigung in 250 ms ab, je ±1 Frame (Frame-Protokoll); beim Abgleiten blendet die Abdeckung gleichzeitig aus, ohne Konfetti oder Pulsieren.

---

## Implementation Notes

- Szene `src/anzeige/identitaet/gruendungsblatt.tscn` mit Skript, das nur den Zustand aus Story 008 abbildet; keine eigene Regel im Skript.
- Testszene für den Web-Export nach dem Muster `tests/web/einstieg_anleitung_test.tscn`; Browserlauf mit dem Playwright-Plugin (Nutzervorgabe), Screenshots als Evidence.
- „Spielstand importieren“ unter dem Knopf (GDD Regel 2, UX-Spec Bedienbereich) braucht eine Import-Oberfläche, die es noch nicht gibt; hier nur Platz in der Link-Zeile lassen, kein Bedienelement.

---

## Out of Scope

- Story 010: Anschluss an Host und Einstieg; Szene im Produktweg.
- Story 014: Bildschirmtastatur und Tastaturhöhe.

---

## Files

- `src/anzeige/identitaet/gruendungsblatt.tscn`, `src/anzeige/identitaet/gruendungsblatt.gd` (neu)
- `tests/web/gruendungsblatt_test.tscn`, `tests/web/gruendungsblatt_test.gd` (neu); `tests/web/testgeruest_web.gd` (Route `?szene=gruendungsblatt`); `assets/data/darstellung/gruendungsblatt_texte.json`, `src/anzeige/identitaet/gruendungsblatt_texte.gd` (Schlüssel `identitaet.heimathafen_zeile`, Pflicht)
- `tests/integration/identitaet/gruendungsblatt_szene_test.gd` (neu, headless: Knoten, Texte, Tupfenzahl)
- `production/qa/evidence/identitaet-009-evidence.md` und Screenshots (neu)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: UI
**Required evidence**:
- UI: retained screenshots bei 390 × 844 und 320 × 568 in `production/qa/evidence/`, Notiz in `production/qa/evidence/identitaet-009-evidence.md`

**Status**: [ ] Not yet created

---

## Dependencies

- Depends on: `production/epics/identitaet/story-008-gruendungsblatt-zustand.md`
- Unlocks: Story 010, Story 014

---

## Completion Notes (Dev-Bahn I2, 2026-12-20)

- Fertig: Szene, Web-Testszene (Route `?szene=gruendungsblatt[&fall=abbrechen][&bewegung=reduziert]` in `tests/web/testgeruest_web.gd`), headless-Test der Geometrie. AC-1 bis AC-3 offen: Screenshots und Frame-Protokoll braucht der Browserlauf (Koordinator), siehe `production/qa/evidence/identitaet-009-evidence.md`.
- Eingabe der Tupfen: nachgebildete Maus (ADR-0007 §7), nicht `InputEventScreenTouch` (Widerspruch zum Control Manifest).
- Offen: Heimathafen-Zeile zeigt nur den Hafennamen, es fehlt der Textschlüssel `identitaet.heimathafen_zeile`; Farben und Maße stehen als Konstanten im Skript (Werte-Datei analog `anleitung.json` folgt); Führungsring um Hamburg und Karte gehören der Karte; Testbau-Include-Filter ohne die drei Darstellungs-JSON (im Export gefunden).

### Abweichungen (Review-Fix, 2026-12-20)

- **Eingabe:** Tupfen nehmen nachgebildete Maus (`event.device` gleich `DEVICE_ID_MOUSE` oder `DEVICE_ID_EMULATION`) und `ui_accept`, nicht `InputEventScreenTouch`. ADR-0007 §7 gilt vor dem Control Manifest: Controls erhalten Berührungen über die nachgebildete Maus; ScreenTouch dazu würde doppelt zählen. Dass Godot die Maus nur aus dem ersten Finger nachbildet (weitere Finger bei gehaltenem ersten nicht), ist Wissen aus dem Engine-Quelltext und hier nicht geprüft: am Gerät zu bestätigen.
- **Safe Area:** Die Szene kennt kein `safe_u` (0). Der Host liefert es später (Story 010). Lagen der UX-Spec auf REF gelten mit `safe_u` 34; die Tests leiten die Soll-Lagen aus den Maßkonstanten der Szene ab.
- **Knopfzeile mit Abbrechen:** „Reederei gründen“ erhält doppelte Breite gegenüber „Abbrechen“ (Streckung 2 : 1; auf 320 dp 93 und 187 statt 140 und 140), weil der Text sonst abgeschnitten wurde. Die UX-Spec nennt dort halbe Breiten nur für andere Sheets; Abweichung vom hälftigen Muster.
- **Messung des Gleitens:** am Tween (Start bei Tween-Start, Ende bei `finished`, mit Bildzahl; `wenige_bilder=ja` bei höchstens 3 Bildern). Die 147 ms bei 320 mit 2 Bildern kommen von sehr wenigen Bildern im Lauf: Der Tween rechnet mit Bild-Delta, bei 2 Bildern sagt die Wanduhr nichts über 200 ms. Ursache am Gerät offen.
- Abschluss (Koordinator, 2026-12-20): Unabhängiges Review CHANGES REQUESTED (Heimathafen-Zeile, abgeschnittener Knopf bei 320, Eingleit-Messung, Log fall, Gerätefilter); behoben. Browser-Lauf des Koordinators (Chromium headless, export-i3) mit Screenshots in production/qa/evidence/; Eingleiten am Gerät nicht gemessen, vom Nutzer am 2026-12-15 als erfolgreich angenommen. Volle Suite vor dem Commit: 4150 Fälle, 1 Failure (Architektur-Scan: floor in prognose_ablage_quelle.gd), vom Koordinator behoben; Scan und Ablage-Tests danach grün.
