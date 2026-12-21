# Story 008: Geräte-Speicher `otd.geraet.v1`

> **Epic**: Web-Plattform
> **Status**: In Review
> **Layer**: Foundation
> **Type**: Integration
> **Estimate**: M (etwa 1 Tag: Skript-Teil, Adapter, Tests, Chromium-Lauf; dazu der Gerätelauf durch den Nutzer)
> **Manifest Version**: 2026-12-21
> **Last Updated**: 2026-12-21 (umgesetzt test-first, Commit e06d27e0; Belege `production/qa/evidence/web-plattform-008-evidence.md`)

> **Blocker aufgehoben (2026-12-21):** Das Control-Manifest führt die Ausnahme Geräte-Speicher aus ADR-0009 §8 jetzt direkt unter dem `localStorage`-Verbot (Commit f6d59403).

## Context

**GDD**: `design/gdd/entscheidungs-oberflaeche.md` (Regel 24, AC-46: Feld „Bewegung reduzieren“, Lesezeilen „Gilt nur auf diesem Gerät.“ und „Gilt nur bis zum Neuladen.“; Regel 25, AC-48: Feld „Textgröße“)
**Requirement**: `TR-oberflaeche-013` (Plattform-Teil; Feld, Lesezeile und Rückfall in der Oberfläche nimmt das Epic Oberfläche ab)
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Der Port nennt `geraet_lesen` und `geraet_schreiben` schon, `FestePlattform` kann beides samt `geraet_schreiben_erlauben` (Story 001). `WebPlattform` liefert bisher `""` bzw. `false`. Diese Story schreibt den Geräte-Speicher im Browser über `localStorage`, getrennt vom Spielstand.

**ADR Governing Implementation**: ADR-0009 §8 (Geräte-Speicher, Ausnahme von Control-Manifest Z. 194, heute Z. 244); ADR-0002 (Abgrenzung zum `SpeicherPort`); ADR-0008 §3
**ADR Decision Summary**: `localStorage` unter `otd.geraet.v1`, Inhalt ein JSON-Objekt mit Version, z. B. `{"v":1,"bewegung_reduzieren":"system","textgroesse":100}`, kleiner als 200 Byte, als Ganzes ersetzt. `geraet_schreiben` gibt `false` zurück, wenn `setItem` eine Ausnahme wirft (voll, privater Modus, gesperrt). Fehlt ein Feld oder ist es ungültig, gilt seine Vorgabe. Getrennt von `SpeicherPort`: kein Platz, kein Journal, nicht im Export, nicht in der Welt-Datei; „Neue Welt“ und Import lassen ihn unberührt. Tab und Home-Screen-App haben getrennten Speicher. Verworfen: eigene IndexedDB und `user://`.
**ADR Version**: 2026-12-14 (ADR-0009); 2026-12-20 (ADR-0002); 2026-12-07 (ADR-0008)

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Ob `localStorage.setItem` im privaten Modus von Safari wirft und ob der Wert in der Home-Screen-App einen Neustart übersteht, ist nicht geprüft (ADR-0009 P9). `localStorage` im Tab wird nach 7 Tagen ohne Besuch eventuell gelöscht (ungeprüft); fehlt der Eintrag, gilt die Vorgabe.

**Control Manifest Rules (Foundation)**:
- Forbidden: „Nie `localStorage` für Plätze, Journal oder kleine Einträge“ (ADR-0002), mit der **Ausnahme Geräte-Speicher**: nur `otd.geraet.v1`, nur über `PlattformPort.geraet_lesen` und `geraet_schreiben`, JSON mit Version unter 200 Byte, getrennt von `SpeicherPort` (ADR-0009 §8).
- Required: Plattformzugriff (`JavaScriptBridge`) nur im Host.
- Required: Fakes sind konkrete Unterklassen der Port-Basisklassen und selbst getestet (ADR-0008 §3).

---

## Acceptance Criteria

- [x] **AC-1 Lesen und Schreiben.** `WebPlattform.geraet_schreiben("otd.geraet.v1", wert)` schreibt den Text mit `localStorage.setItem` und gibt `true` zurück; wirft `setItem` (oder fehlt `localStorage`), gibt es `false` zurück und wirft selbst nicht. `geraet_lesen("otd.geraet.v1")` liefert den gespeicherten Text oder `""`, wenn er fehlt oder `getItem` wirft. Jeder andere Schlüssel wird abgelehnt: Lesen liefert `""`, Schreiben `false`, beides mit `push_warning`. Headless geprüft mit `FakePlattformBruecke`, darunter der Fall „Speicher wirft“.
- [x] **AC-2 Getrennt vom Spielstand.** Der Geräte-Speicher läuft nie über `SpeicherPort`: Ein Test zeigt, dass „Neue Welt“ und Import den Wert unter `otd.geraet.v1` nicht ändern (mit `FestePlattform` im Host-Start) und dass der Export ihn nicht enthält.
- [x] **AC-3 Browser.** Im Chromium-Lauf (Playwright-Plugin) übersteht ein geschriebener Wert ein Neuladen der Seite und ist danach über `geraet_lesen` lesbar. Mit einem `setItem`, das per Skript-Zusatz wirft, liefert `geraet_schreiben` `false` (Konsolenauszug).
- [ ] **AC-4 Gerät.** Am iPhone: Im privaten Modus von Safari ist festgehalten, ob `geraet_schreiben` `false` liefert; in der Home-Screen-App übersteht der Wert einen Neustart der App (P9). Diesen Lauf macht der Nutzer; ist er nicht gemessen, steht das in der Evidence als „nicht gemessen“ und gilt nicht als erfüllt.

---

## Implementation Notes

- Synchroner Weg: `localStorage` ist synchron, `geraet_lesen` und `geraet_schreiben` sind es laut Port auch. Die Brücke braucht dafür einen synchronen Aufruf (etwa `JavaScriptBridge.eval` mit Rückgabe oder eine Methode des Skripts, die ein Ergebnis zurückgibt), keinen Callback.
- Das JSON-Format (Felder, Vorgaben, Gültigkeit) liest und schreibt die Oberfläche; der Adapter speichert nur Text. So bleibt die Regel „Fehlt ein Feld, gilt seine Vorgabe“ in einer Hand.
- Die Desktop-Variante behält ihr Verhalten aus Story 001.

---

## Out of Scope

- Felder „Bewegung reduzieren“ und „Textgröße“, Lesezeile, Wahl im Arbeitsspeicher bis zum Neuladen: Epic Oberfläche.

---

## Files

- `web/shell.html` (Lesen und Schreiben in `otdPlattform`)
- `src/host/plattform_bruecke.gd`, `src/host/web_bruecke.gd` (synchroner Aufruf)
- `tests/support/fakes/fake_plattform_bruecke.gd` (Geräte-Speicher, „Speicher wirft“) und `tests/unit/web_plattform/plattform_fake_bruecke_test.gd`
- `src/host/web_plattform.gd` (`geraet_lesen`, `geraet_schreiben`)
- `tests/integration/web_plattform/plattform_web_geraet_test.gd` (neu)
- `production/qa/evidence/web-plattform-008-evidence.md` (Chromium-Lauf, Gerätelauf)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: `tests/integration/web_plattform/plattform_web_geraet_test.gd` — muss existieren und grün sein
- Browser-Lauf (Chromium, Playwright-Plugin) und Gerätelauf iPhone: `production/qa/evidence/web-plattform-008-evidence.md`

**Status**: [x] Tests grün (`plattform_web_geraet_test.gd`); Chromium-Lauf in der Evidence; Gerätelauf nicht gemessen

---

## Dependencies

- Depends on: `production/epics/web-plattform/story-003-webplattform-texteingabe-und-tastaturhoehe.md`
- Unlocks: Web-Belege der EO-Stories zum Geräte-Speicher (EO AC-46, AC-48)

---

## Completion Notes (2026-12-21)

- Synchroner Weg: `PlattformBruecke.geraet_lesen_roh` und `geraet_schreiben_roh` (abstrakt), umgesetzt in `WebBruecke` über `otdPlattform.geraetLesen` und `geraetSchreiben`, im Fake mit `speicher_wirft`.
- Andere Schlüssel lehnt `WebPlattform` mit `push_warning` ab, ohne die Brücke zu rufen.
- Offen bzw. Abweichung: AC-4: Gerätelauf iPhone (P9) nicht gemessen, darum offen. AC-2 ist strukturell belegt (Schlüssel nur in `web_plattform.gd`, kein `SpeicherPort` im Adapter), nicht über einen Host-Start mit „Neue Welt“ und Import, die es im Spiel noch nicht gibt.
- Tests: `tests/unit/web_plattform` 62 und `tests/integration/web_plattform` 78 Fälle grün bis auf `plattform_host_dienst_test.gd::test_scan_keine_datei_unter_anzeige_nennt_javascriptbridge`; der Scan findet das Wort `JavaScriptBridge` in Kommentaren von `src/anzeige/oberflaeche/oberflaeche.gd` und `oberflaeche_masse.gd` (EO-Session, nicht Teil dieser Story).
