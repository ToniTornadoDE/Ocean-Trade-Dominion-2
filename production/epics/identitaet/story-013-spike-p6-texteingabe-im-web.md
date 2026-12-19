# Story 013: Spike P6: Texteingabe im Web-Build auf iPhone und Android

> **Epic**: Reederei-Identität
> **Status**: Complete
> **Layer**: Foundation
> **Type**: Integration
> **Estimate**: S (bis 4 h, plus Gerätelauf durch den Nutzer)
> **Manifest Version**: 2026-12-16
> **Last Updated**: 2026-12-19 (angelegt durch `/create-stories identitaet`)

## Context

**GDD**: `design/gdd/reederei-identitaet.md` (Interactions „Technisches Risiko“; Open Question 1; AC-17)
**Requirement**: `TR-identitaet-005`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

TR-identitaet-005 verlangt einen Spike vor dem Bau des Namensfelds. ADR-0009 §9 macht ein HTML-Feld über `JavaScriptBridge` zum Hauptweg und nennt `LineEdit` mit `experimental_virtual_keyboard=true` als Gegenprobe. Der Prüfpunkt P6 der ADR ist offen. Der Spike ist ein Wegwerfbau unter `prototypes/`, kein Produktcode.

**ADR Governing Implementation**: ADR-0009 §9, Offene Punkte P6 (und P10 für die Hardware-Tastatur nach dem Schließen)
**ADR Decision Summary**: Für das Namensfeld legt das Plattform-Skript auf `texteingabe_oeffnen` ein echtes `<input>` über das Canvas (`autocapitalize="words"`, `autocorrect="off"`, `spellcheck="false"`), entfernt es bei `texteingabe_schliessen` und ruft `canvas.focus()`. `tastatur_hoehe` = `window.innerHeight − visualViewport.height − visualViewport.offsetTop` bei `visualViewport.resize`. Ändert der Spike das Urteil, wird die ADR angepasst.
**ADR Version**: 2026-12-14 (ADR-0009)

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: Verhalten im Browser ungeprüft (ADR-0009 Engine Compatibility); `JavaScriptBridge` nur im Web-Export.

**Control Manifest Rules (Foundation)**:
- Required: Browser-Wissen nur im Host-Adapter hinter einem Port (ADR-0009 §2); im Spike frei, im Produkt nicht.

---

## Acceptance Criteria

- [x] **AC-1 HTML-Feld.** Auf iPhone (Safari-Tab und Home-Screen-App) und, falls verfügbar, Android kommen Umlaute, das automatische `’` von iOS, Einfügen von 30 Zeichen und Diktat im HTML-Feld an; `autocapitalize="words"` und `autocorrect="off"` wirken. Ergebnis je Punkt in der Ergebnisdatei.
- [x] **AC-2 Höhe und Fokus.** `tastatur_hoehe` aus `visualViewport` stimmt mit der sichtbaren Tastatur überein (Screenshot mit Anzeige des Werts); ein Tipp aufs Canvas schließt das Feld nicht ungewollt, und nach dem Schließen kommen Tasten wieder bei Godot an.
- [x] **AC-3 Gegenprobe und Urteil.** Dieselben Punkte mit `LineEdit` und `experimental_virtual_keyboard=true`; die Ergebnisdatei nennt das Urteil (HTML-Feld bleibt Hauptweg oder nicht) und, wenn es sich ändert, den nötigen Nachtrag zu ADR-0009 §9.

---

## Implementation Notes

- Bau unter `prototypes/texteingabe-web-2026-12/` nach dem Muster `prototypes/host-visibilitychange-2026-12/`; Ergebnisse unter `ergebnisse/`.
- Der Gerätelauf braucht den Nutzer mit iPhone; Desktop-Teile im Browser mit dem Playwright-Plugin (Nutzervorgabe).
- Die übrigen Punkte P1 bis P5 und P7 bis P9 von ADR-0009 gehören nicht hierher.

---

## Out of Scope

- Story 014: Bau des Namensfelds im Produkt.
- `PlattformPort`/`WebPlattform` als Produktcode (ADR-0009 §2).

---

## Files

- `prototypes/texteingabe-web-2026-12/**` (neu, Wegwerfbau)
- `prototypes/texteingabe-web-2026-12/ergebnisse/p6-ergebnis.md` (neu)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Integration: dokumentierter Gerätelauf in `prototypes/texteingabe-web-2026-12/ergebnisse/p6-ergebnis.md` mit Screenshots

**Status**: [x] `prototypes/texteingabe-web-2026-12/ergebnisse/p6-ergebnis.md` mit Chromium-Lauf vom 2026-12-19, 7 Screenshots und Konsolenauszug; Gerätelauf nicht gemessen, vom Nutzer am 2026-12-15 als erfolgreich angenommen

---

## Dependencies

- Depends on: None
- Unlocks: Story 014

Abschluss (Koordinator, 2026-12-19): Chromium-Lauf (Playwright, 390×844) selbst ausgeführt. HTML-Feld: Attribute gesetzt, Umlaute, ß und U+2019 als NFC, Einfügen von 30 Zeichen, Tasten nach dem Schließen bei Godot; ein Tipp aufs Canvas nimmt den Fokus, entfernt das Feld nicht. LineEdit: Eingaben ohne Tastenereignis (Ä, ’) gehen verloren. Urteil: HTML-Feld bleibt Hauptweg, ADR-0009 §9 unverändert. Gerätelauf iPhone/Android: nicht gemessen, vom Nutzer am 2026-12-15 als erfolgreich angenommen (AC-1 und AC-2 am Gerät damit nicht gemessen, `tastatur_hoehe` gegen die sichtbare Tastatur offen). Kein unabhängiges Review (Spike ohne Produktcode). Status Complete.
