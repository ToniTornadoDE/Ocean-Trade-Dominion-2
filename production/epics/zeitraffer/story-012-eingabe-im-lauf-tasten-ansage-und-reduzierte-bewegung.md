# Story 012: Eingabe im Lauf, Tasten, Ansage und reduzierte Bewegung

> **Epic**: Zeitraffer, Rückkehr, Logbuch
> **Status**: In Review
> **Layer**: Presentation
> **Type**: UI
> **Estimate**: M (etwa 1 Tag)
> **Manifest Version**: 2026-12-21
> **Last Updated**: 2026-12-23

## Context

**GDD**: `design/gdd/zeitraffer-rueckkehr-logbuch.md` (Regeln 7, 8 und 9, UI Requirements Zugänglichkeit)
**Requirement**: `TR-zeitraffer-006`, `TR-zeitraffer-011`, `TR-zeitraffer-012`
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*
**UX Spec**: `design/ux/zeitraffer.md` (Status Approved, freigegeben vom Nutzer 2026-12-21, Commit 2e9f30dd; Mockups `design/ux/mockups/zeitraffer-*.png`)

Im Lauf gibt es keine andere Eingabe als den Tipp: Leiste und Sheets der Entscheidungs-Oberfläche sind aus, Zoom und Ziehen werden ignoriert, „Maßnahme bestätigen“ bleibt bis Live gesperrt. Ein Tipp auf Karte oder Streifen, die Leertaste oder Escape beendet den Lauf. Der Lauf-Satz wird genau einmal angesagt. Bei reduzierter Bewegung gibt es weder Lauf noch Streifen.

**ADR Governing Implementation**: ADR-0009: Web-Plattform-Bündel (§7 reduzierte Bewegung, §10 Zugänglichkeit und Tasten); ADR-0007 (§7 Eingabe, `EingabeSperre`, §3 Abmelden)
**ADR Decision Summary**: Den wirksamen Wert „Bewegung reduzieren“ bildet die Darstellung aus Feld (System / An / Aus) und `reduzierte_bewegung_system`; Zeitraffer liest nur den wirksamen Wert. Genau ein Ansage-Kanal je Build: Web über `Host.plattform().live_ansage(text)` mit `accessibility_live` = Off am Control, Desktop über `accessibility_live` = Polite. Tasten kommen nur bei Canvas-Fokus an. Gesperrte Bereiche regelt der zentrale Knoten `EingabeSperre`.
**ADR Version**: ADR-0009 2026-12-14; ADR-0007 2026-12-11

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: `Control.accessibility_live` hat seit 4.7 den Typ `AccessibilityServer.AccessibilityLiveMode`. Geräte-IDs `InputEvent.DEVICE_ID_MOUSE`/`DEVICE_ID_KEYBOARD` (4.7), nie `0`. Doppelter Fokus (4.6): `grab_focus(true)`. Ob AccessKit im Web spricht und ob der Web-Build `prefers-reduced-motion` liest, ist offen (ADR-0009 P7, ZR OQ-5).

**Control Manifest Rules (this layer)**:
- Required: Die Live-Region des Zeitraffers nutzt `Control.accessibility_live` mit dem Typ `AccessibilityServer.AccessibilityLiveMode`.
- Required: Reduzierte Bewegung: nur den wirksamen Wert lesen.
- Required: Ein zentraler Knoten `EingabeSperre` regelt den Vorrang der Sperren.
- Forbidden: Eingabecode nimmt nie `event.device == 0` oder Touch-Index 0 an; Zeitraffer erhält nie `KommandoPort`.

---

## Acceptance Criteria

*From GDD `design/gdd/zeitraffer-rueckkehr-logbuch.md`, scoped to this story:*

- [x] **AC-14** (UI, Regel 8) GIVEN ein Lauf, WHEN gezogen, gezoomt und auf den Ort der Leiste getippt wird, THEN ist die Leiste der Entscheidungs-Oberfläche nicht sichtbar, der Ausschnitt bleibt Übersicht, und „Maßnahme bestätigen“ ist bis Live gesperrt (Brennpunkte und Maßnahmen AC-26).
- [x] **AC-15** (UI, Regel 9) GIVEN reduzierte Bewegung, WHEN die App nach 14 h geöffnet wird und alle 100 ms ein Screenshot entsteht, THEN zeigt kein Bild den Streifen, und das Halbblatt erscheint.
- [ ] **AC-34** (UI, Zugänglichkeit) GIVEN ein aktiver Vorleser, THEN wird der Lauf-Satz genau einmal angesagt; Leertaste und Escape beenden den Lauf.

---

## Implementation Notes

*Derived from ADR-0009 §7/§10 and ADR-0007 §7:*

- Tipp-Quellen: Meldung „Tipp im Lauf“ der Karte, Tipp auf den Streifen, Leertaste, Escape. Alle führen in denselben Übergang wie Story 005 (Abmelden, Aufholen bzw. Einsetzen).
- Sperre im Lauf über `EingabeSperre` (Vorrangfolge aus EO); Leiste aus. Den Knoten selbst besitzt die EO; fehlt er noch, eine schmale Schnittstelle anlegen und mit dem EO-Epic abstimmen.
- Lauf-Satz: einmal je Lauf über den Kanal von `PlattformLage.ansage_ueber_host`; Wortlaut aus UX-Spec bzw. Textschlüssel.
- Reduzierte Bewegung: wirksamer Wert injiziert in die Zustandsmaschine (Story 004).
- Screenshots mit dem Playwright-Plugin im Web-Build; AC-34 Vorleser-Teil am Gerät, sonst Prüfung der Aufrufzahl von `live_ansage` als Teilbeleg.

---

## Out of Scope

- Story 004: Übergang „reduzierte Bewegung im Lauf“ in der Zustandsmaschine.
- Story 014: Halbblatt selbst.

---

## Files

- `src/anzeige/zeitraffer/lauf_eingabe.gd` (neu)
- `tests/unit/zeitraffer/lauf_eingabe_test.gd` (neu, Tasten und Aufrufzahl der Ansage)
- `production/qa/evidence/zr-lauf-sperre.png`, `production/qa/evidence/zr-reduziert.png` (Belege)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: UI
**Required evidence**:
- UI: je ein Screenshot von Lauf mit Sperre und Öffnen bei reduzierter Bewegung in `production/qa/evidence/`

**Status**: [x] Belege liegen vor; Vorleser am Gerät (AC-34) nicht gemessen

---

## Dependencies

- Depends on: UX-Spec Zeitraffer (`design/ux/zeitraffer.md`, Approved); `production/epics/zeitraffer/story-005-abnehmer-am-ereignisstrom-und-tipp.md`; Leiste und `EingabeSperre` aus dem Epic Entscheidungs-Oberfläche (noch ohne Stories)
- Unlocks: None

## Progress Notes (2026-12-22)

- Umgesetzt: `src/anzeige/zeitraffer/lauf_eingabe.gd` (`LaufEingabe`), `lauf_eingabe_werte.gd`, `assets/data/darstellung/zeitraffer_eingabe.json`; Test `tests/unit/zeitraffer/lauf_eingabe_test.gd` (14 Fälle, grün; Gegenprobe ohne Tipp und ohne Ansage rot); Belegszene `tests/web/zeitraffer_eingabe_szene.gd`.
- Belege in `production/qa/evidence/story-012-eingabe-im-lauf-tasten-ansage-und-reduzierte-bewegung/`: `zr-lauf-sperre.png` (Lauf mit Streifen, Leiste ausgeblendet), `zr-reduziert.png` (reduzierte Bewegung: kein Lauf, kein Streifen), dazu die Bild-Logs (Zustand, Sperre, Sichtbarkeit je Bild über 1 s). Aus Godot gerendert (390 × 844), nicht im Web-Build über Playwright.
- AC-14 teilweise: Lauf-Sperre (`EingabeSperre.Grund.LAUF`) in Lauf, Warten und Aufholen bis Live, Leiste ausgeblendet; offen „Ausschnitt bleibt Übersicht“ (Karte, `Karte.lauf`).
- AC-15 teilweise: kein Lauf, Streifen in jedem Bild unsichtbar; offen das Halbblatt (Story 014).
- AC-34 teilweise: Leertaste und Escape, `live_ansage` genau einmal; offen die Vorleser-Prüfung am Gerät.
- Eigene Entscheidungen: Eingabe ruft `ZeitrafferZustand.tipp()` direkt; Lauf-Sperre auch im Aufholen; Leiste nur bei Grund LAUF ausgeblendet; Streifen-Tipp über das globale Rechteck in `_unhandled_input`; Ansage nur beim Eintritt in LAUF von außerhalb Lauf/Warten; Dauertext abgerundet (Minuten/Stunden/Tage, Wortlaut von `ux-designer` zu bestätigen); Tasten als Namen über `OS.find_keycode_from_string`; Konstanten `AccessibilityServer.LIVE_OFF`/`LIVE_POLITE` nicht in der Engine-Referenz, kompilieren aber.

- Nachtrag 2026-12-22: Host-Anschluss steht. `HostZeitraffer.geraete_anbinden` reicht reduzierte Bewegung aus den Geräte-Einstellungen an `LaufEingabe` weiter (97e6c145); Leiste und Lauf-Sperre hängen an der echten Oberfläche (ade0ac2c). Offen bleiben: „Ausschnitt bleibt Übersicht“ (Karte, `Karte.lauf`), Halbblatt bei reduzierter Bewegung im echten Lauf (AC-15, mit Story 014 im Host prüfbar, Beleg fehlt), Vorleser-Prüfung am Gerät (AC-34).
- Nachtrag 2026-12-22 (später): Im echten Host beendete ein Tipp den Lauf nicht (Regel 7). Behoben in f4dd3f9d: `Zeitraffer` ruft `Karte.lauf(true)` einmal je Lauf und meldet `t_lauf` je Bild; der Streifen hat eine eigene Tippfläche statt `_unhandled_input`, weil die Karte vollflächig darunter liegt. Test `test_host_tipp_auf_streifen_und_karte_beendet_den_lauf`. Belege aus dem Web-Testbau (Playwright, Mausklick auf den Streifen, 390 × 844): `zr-012-tipp-1-lauf-host-web.png`, `zr-012-tipp-2-aufholen-host-web.png` (derselbe Lauf, 0,7 s nach dem Klick) und `zr-012-tipp-3-rueckkehr-host-web.png` (zweiter Lauf, nach dem Aufholen). Für AC-14 ist `Karte.lauf` damit angeschlossen; Zoomen und Ziehen im Lauf sind im Web-Testbau noch nicht geprüft.
- 2026-12-23: AC-14 und AC-15 im echten Spiel belegt ([zeitraffer-host-2026-12-23.md](../../qa/evidence/zeitraffer-host-2026-12-23.md)). Dabei gefunden: Ein Tipp über oder unter der Kartenfläche, auch auf den Ort der ausgeblendeten Leiste, beendete den Lauf nicht (Regel 7), weil die Karte nur in ihrer Fläche Zeiger annimmt. Behoben in 0d2bd4e2 (`LaufEingabe.rand_zeiger`; Ziehen bleibt wirkungslos). Tests vorher rot: `host_zeitraffer_test.gd` (`test_host_tipp_ausserhalb_der_kartenflaeche_beendet_den_lauf`); dazu `lauf_eingabe_test.gd` (`test_rand_tipp_beendet_lauf_ziehen_und_karte_nicht`). AC-34: Ansage einmal, Leertaste und Escape sind getestet; mit einem Vorleser am Gerät nicht gemessen.
