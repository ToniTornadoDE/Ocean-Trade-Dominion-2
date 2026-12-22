# Story 010: Tippflächen für Datei sichern, Datei wählen und Text kopieren

> **Epic**: Web-Plattform
> **Status**: In Review
> **Layer**: Foundation
> **Type**: Integration
> **Estimate**: M (etwa 1 Tag; dazu der Gerätelauf durch den Nutzer)
> **Manifest Version**: 2026-12-21
> **Last Updated**: 2026-12-22 (angelegt und test-first umgesetzt)

## Context

**GDD**: `design/gdd/spielstand.md` (Regeln 15 und 16, Exportieren und Importieren); UX-Spec `design/ux/spielstand.md` (SP-3, SP-4)
**Requirement**: keine eigene TR-ID; folgt aus ADR-0009 §13

Der Host konnte exportieren und prüfen, aber der Port hatte keinen Weg zu Teilen-Menü, Download, Zwischenablage und Dateiauswahl. „Datei sichern / teilen“ und „Als Text kopieren“ meldeten deshalb „nicht geklappt“, „Datei wählen“ hatte keine Wirkung.

**ADR Governing Implementation**: ADR-0009 §13 (Nachtrag 2026-12-22, vom Nutzer freigegeben), §2 (Port)
**ADR Decision Summary**: Ein durchsichtiges HTML-Element liegt über dem Eintrag, seine Aktion läuft im `click`. Teilen-Menü zuerst, Download als Rückfall. Kein stiller Rückfall auf einen Aufruf aus GDScript.
**ADR Version**: 2026-12-22

**Engine**: Godot 4.7.2 | **Risk**: HIGH (Verhalten auf iOS nicht gemessen, P11 bis P16)

---

## Acceptance Criteria

- [x] **AC-1 Port.** `PlattformPort` trägt die zwei Signale und drei Methoden aus ADR-0009 §13. `WebPlattform` rechnet das Rechteck in CSS-Pixel um, auch nach einer neuen Bildgröße. `DesktopPlattform` liefert `false`. `FestePlattform` hält die Flächen und speist beide Signale ein. Scheitert das Setzen, liegt auch keine frühere Fläche mehr.
- [x] **AC-2 Browser.** Im Chromium-Lauf (Playwright-Plugin): Download mit Name und Inhalt, Kopie von 12 500 Zeichen, Dateiauswahl mit bytegleichem Inhalt, `zu_gross` über der Grenze, je Tipp genau ein Ergebnis. Teilen mit `ok`, Abbruch und Ablehnung über ein gestelltes `navigator.share`.
- [x] **AC-3 Grenze.** Die größte lesbare Datei kommt aus `assets/data/host/host_werte.json` (`datei_max_bytes`, vorläufig 4 194 304).
- [x] **AC-4 Host.** Der Inhalt steht mit dem Öffnen von „Exportieren“ fest. `ok` setzt die Kerbe am getippten Eintrag, `abgebrochen` ändert nichts, `gescheitert` meldet „nicht geklappt“. Eine gewählte Datei geht in die Prüfung und schreibt nichts ohne „Ersetzen“. Trifft der Tipp den Knopf in Godot statt der Fläche, meldet der Export „nicht geklappt“.
- [ ] **AC-5 Gerät.** P11 bis P16 am iPhone. Diesen Lauf macht der Nutzer. Stand: nicht gemessen.

---

## Implementation Notes

- Kennungen: `PlattformPort.TIPPFLAECHE_EXPORT_DATEI`, `TIPPFLAECHE_EXPORT_TEXT`, `TIPPFLAECHE_IMPORT_DATEI`. Den Inhalt liefert `Oberflaeche.spielstand_inhalt`, das der Host setzt.
- Lehnt der Browser das Teilen ab, ohne dass der Spieler abgebrochen hat, folgt der Download.
- Ein begonnener Tipp meldet sein Ergebnis auch nach dem Entfernen der Fläche. Der Host verwirft eine Datei, wenn „Importieren“ nicht mehr offen ist.
- Das Inline-Skript wächst auf 12,2 KB. ADR-0009 schätzt „unter 10 KB“; die Grenze im Test steht jetzt auf 13 KB.

## Out of Scope

- Tippflächen im Sheet setzen, bewegen und entfernen: Epic Entscheidungs-Oberfläche.
- Band „Exportiert, weiter in der App“ (SP-3): `SpielstandLesesicht` kennt diesen Zustand nicht.
- Eigene Texte für eine zu große Datei und für einen Tipp auf „Datei wählen“ ohne Fläche. Bis dahin steht bei einer zu großen oder unlesbaren Datei „Datei beschädigt“.

## Files

- `src/host/plattform_port.gd`, `desktop_plattform.gd`, `web_plattform.gd`, `plattform_bruecke.gd`, `web_bruecke.gd`
- `web/shell.html`, `src/host/host_werte.gd`, `assets/data/host/host_werte.json`
- `src/host/host.gd`, `host_spielstand_ablauf.gd`, `host_spielstand_anschluss.gd`, `src/anzeige/oberflaeche/oberflaeche.gd` (nur `spielstand_inhalt`)
- `tests/support/fakes/feste_plattform.gd`, `fake_plattform_bruecke.gd`, `tests/web/tippflaechen_szene.gd`

## Test Evidence

| AC | Beleg |
|---|---|
| AC-1 | `tests/integration/web_plattform/plattform_web_tippflaeche_test.gd` |
| AC-2, AC-5 | `production/qa/evidence/web-plattform-010-evidence.md` |
| AC-3 | `tests/integration/web_plattform/plattform_host_web_test.gd` |
| AC-4 | `tests/integration/host/host_spielstand_anschluss_test.gd` |
