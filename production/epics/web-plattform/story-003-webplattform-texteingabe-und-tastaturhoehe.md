# Story 003: `WebPlattform` mit Texteingabe und Tastaturhöhe

> **Epic**: Web-Plattform
> **Status**: Complete
> **Layer**: Foundation
> **Type**: Integration
> **Estimate**: L (mehrere Tage: Adapter, Skript-Teil, Host-Anschluss, Browser-Lauf; dazu der Gerätelauf durch den Nutzer)
> **Manifest Version**: 2026-12-19
> **Last Updated**: 2026-12-20 (Umsetzung bis auf Chromium- und Gerätelauf, In Review; davor: Nachtrag ADR-0009 vom 2026-12-20 eingearbeitet: Signal `texteingabe_beendet`, AC-5, Files; am selben Tag angelegt durch technical-director nach dem Format von `/create-stories`)

## Context

**GDD**: `design/gdd/reederei-identitaet.md` (Interactions „Technisches Risiko“, OQ-1, AC-17, Edge Case „Tastatur verdeckt das Blatt“); `design/gdd/entscheidungs-oberflaeche.md` (EO Regel 13, AC-18)
**Requirement**: `TR-identitaet-005`, `TR-identitaet-009`, `TR-oberflaeche-009` (Plattform-Teil; abgenommen in den Epics Reederei-Identität bzw. Oberfläche)
*(Requirement text lives in `docs/architecture/tr-registry.yaml` — read fresh at review time)*

Diese Story baut den Adapter `WebPlattform`, der den Port im Web-Build implementiert. Fachlich deckt er nur §9 ab: die Texteingabe über ein echtes HTML-Feld und die Tastaturhöhe aus `visualViewport`. Für die anderen Felder der Lage und die anderen Methoden des Ports liefert er die neutralen Desktop-Werte aus Story 001. Der Spike aus identitaet/013 hat das HTML-Feld als Hauptweg bestätigt. In Chromium kamen Umlaute, ß und `’` als NFC an, ebenso eingefügte 30 Zeichen, und nach dem Schließen kamen Tasten wieder bei Godot an. Ein `LineEdit` mit `experimental_virtual_keyboard=true` verliert dagegen jede Eingabe ohne Tastenereignis. Am iPhone wurde nicht gemessen; der Nutzer hat den Gerätelauf am 2026-12-15 als erfolgreich angenommen. Darum braucht diese Story einen eigenen Gerätelauf für `tastatur_hoehe` (AC-4).

**ADR Governing Implementation**: ADR-0009 §9 (einschließlich Nachtrag 2026-12-20 „Ende der Texteingabe“), §2 (Weg der Werte, Umrechnung), Key Interfaces; ADR-0003 (Host als einziger Ort für `JavaScriptBridge`); ADR-0008 §3, §9
**ADR Decision Summary**: `html/experimental_virtual_keyboard=false` bleibt. Auf `texteingabe_oeffnen` legt das Skript ein `<input>` (Namensfeld) bzw. ein `<textarea>` („Import als Text“) über das Canvas, an die Stelle aus `rechteck`. Das Namensfeld trägt `autocapitalize="words"`, `autocorrect="off"`, `spellcheck="false"`. Jede `input`-Änderung geht als Text an GDScript. `texteingabe_schliessen` entfernt das Feld und ruft `canvas.focus()`. Nachtrag 2026-12-20: Das Skript meldet das Ende der Eingabe über das Signal `texteingabe_beendet(grund: StringName)` des Ports, `&"bestaetigt"` bei Enter bzw. Return im `<input>` (nicht im `<textarea>`) und `&"verlassen"` bei `blur`; es entfernt das Feld dabei nicht selbst, das tut nur `texteingabe_schliessen`. `FestePlattform` erhält `beendet_einspeisen(grund: StringName)`. `tastatur_hoehe` = `window.innerHeight − visualViewport.height − visualViewport.offsetTop` bei `visualViewport.resize`, umgerechnet mit `godot = css × sichtbare_breite_godot / fenster_breite_css`.
**ADR Version**: 2026-12-20 (ADR-0009, Nachtrag Ende der Texteingabe); 2026-12-14 (ADR-0003); 2026-12-07 (ADR-0008)

**Engine**: Godot 4.7.2 | **Risk**: HIGH
**Engine Notes**: `JavaScriptBridge` gibt es nur im Web-Export; headless fehlt es. Die Umrechnung CSS-px in Godot-Einheiten ist bei `canvas_resize_policy=2` und Stretch-Modus `canvas_items` am Gerät nicht bestätigt (ADR-0009 P2). Aus dem Spike: `DisplayServer.virtual_keyboard_get_height()` meldet im Web bei jedem Aufruf die Warnung „Virtual keyboard not supported by this display server“ und wird deshalb nicht genutzt.

**Control Manifest Rules (Foundation)**:
- Required: Jeder `JavaScriptBridge.create_callback` wird in einem Feld bzw. als Mitgliedsvariable gehalten, und jede Callback-Funktion hat genau einen Parameter vom Typ `Array` (ADR-0002 §3, ADR-0003 §6).
- Required: Plattformzugriff (`JavaScriptBridge`) nur im Host (Global Rules).
- Required: Fakes sind konkrete Unterklassen der Port-Basisklassen und selbst getestet (ADR-0008 §3).
- Guardrail (Presentation, für den Abnehmer identitaet/014): Antwort auf Tippen höchstens 100 ms bis zum ersten Bild mit sichtbarer Antwort.

---

## Acceptance Criteria

- [ ] **AC-1 Öffnen und Ändern.** `WebPlattform` (`src/host/web_plattform.gd`) implementiert jede Methode von `PlattformPort`. `texteingabe_oeffnen(&"name", vorgabe, rechteck)` legt über das Canvas genau ein `<input>` mit `autocapitalize="words"`, `autocorrect="off"`, `spellcheck="false"` und `font-size: 16px`. Das Feld liegt an der Stelle von `rechteck` (von Godot-Einheiten in CSS-Pixel umgerechnet), trägt die Vorgabe und hat den Fokus. `texteingabe_oeffnen(&"import_text", …)` legt stattdessen ein `<textarea>` an. Ein zweiter Aufruf bei offenem Feld ersetzt das Feld und legt kein zweites an. Jede `input`-Änderung löst genau ein `texteingabe_geaendert(text)` mit dem Feldwert aus, unverändert und ohne Filter. `texteingabe_setzen(text)` schreibt den Wert ins Feld und löst kein neues `texteingabe_geaendert` aus.
- [ ] **AC-2 Schließen und Fokus.** `texteingabe_schliessen()` entfernt das Feld aus dem DOM und ruft `canvas.focus()`; ohne offenes Feld hat der Aufruf keine Wirkung. Ein Tipp aufs Canvas entfernt das Feld nicht (Spike: Der Tipp nimmt nur den Fokus, der Wert bleibt). Im Chromium-Lauf (Playwright-Plugin, 390×844) gilt: Umlaute, ß und `’` (U+2019) kommen als NFC in `texteingabe_geaendert` an, ebenso 30 eingefügte Zeichen. Nach dem Schließen kommen `Space`, `Escape` und `a` wieder bei Godot an. Screenshots und Konsolenauszug liegen in `production/qa/evidence/`.
- [ ] **AC-3 Tastaturhöhe.** Das Skript meldet bei `visualViewport.resize` und `visualViewport.scroll` den Wert `window.innerHeight − visualViewport.height − visualViewport.offsetTop` in CSS-Pixeln an den gehaltenen Callback. `WebPlattform` rechnet ihn mit `godot = css × sichtbare_breite_godot / fenster_breite_css` in Godot-Einheiten um, setzt negative Werte auf 0, baut eine neue `PlattformLage` und sendet `lage_geaendert` nur bei geändertem Wert. Es gibt kein Abfragen je Bild und keinen Aufruf von `DisplayServer.virtual_keyboard_get_height()`. Die Umrechnung ist eine reine Funktion mit Unit-Test, darunter Grenzwerte (0, negative Rohwerte, Fensterbreite 390 CSS-px bei verschiedenen Godot-Breiten).
- [ ] **AC-4 Host-Anschluss und Gerätelauf.** Im Web-Build (`OS.has_feature("web")`) setzt der Host bei `Eingaben.plattform == null` eine `WebPlattform` ein, sonst bleibt es bei der `DesktopPlattform` aus Story 001. Am iPhone (Safari-Tab und Home-Screen-App, über HTTPS) passt `tastatur_hoehe` bei offener Tastatur zur sichtbaren Tastatur (Screenshot mit Anzeige des Werts), und die Attribute aus AC-1 wirken. Diesen Lauf macht der Nutzer. Ist er nicht gemessen, bleibt das in der Evidence als „nicht gemessen“ stehen und gilt nicht als erfüllt.
- [ ] **AC-5 Ende der Texteingabe (ADR-0009 §9, Nachtrag 2026-12-20).** `PlattformPort` (`src/host/plattform_port.gd`) trägt das Signal `texteingabe_beendet(grund: StringName)`. Enter bzw. Return im `<input>` sendet genau ein `texteingabe_beendet(&"bestaetigt")`; Enter während einer IME-Komposition (`isComposing`) zählt nicht. Enter im `<textarea>` erzeugt eine neue Zeile und sendet nichts. Verliert das Feld den Fokus (`blur`, etwa durch „Fertig“ auf der iOS-Tastatur oder einen Tipp aufs Canvas), sendet der Adapter genau ein `texteingabe_beendet(&"verlassen")`, für beide Arten. In keinem der beiden Fälle entfernt das Skript das Feld; der Wert bleibt erhalten. Entfernt `texteingabe_schliessen` oder ein neues `texteingabe_oeffnen` das Feld, sendet der Adapter nichts, auch wenn der Browser dabei `blur` auslöst; ein `blur` nach einem schon gemeldeten `bestaetigt` desselben Felds erzeugt kein zusätzliches `verlassen`. `FestePlattform` (`tests/support/fakes/feste_plattform.gd`) hat `beendet_einspeisen(grund: StringName)`, das das Signal genau einmal sendet, mit eigenem Test; die `DesktopPlattform` sendet es nie. Headless geprüft mit dem Fake der Brücke, im Chromium-Lauf mit Enter, Tipp aufs Canvas und anschließendem `texteingabe_schliessen` (Konsolenauszug in der Evidence).

---

## Implementation Notes

- **Übernommen aus dem Spike identitaet/013** (`prototypes/texteingabe-web-2026-12/ergebnisse/p6-ergebnis.md`, Urteil: HTML-Feld bleibt Hauptweg, ADR-0009 §9 unverändert): `font-size:16px` am Feld, damit iOS beim Fokus nicht zoomt; `virtual_keyboard_get_height` nicht nutzen. Der Spike-Code (`prototypes/texteingabe-web-2026-12/godot/spike13.js`, `spike.gd`) ist Vorlage zum Lesen, nicht zum Kopieren (Prototyp-Regeln: neu schreiben nach Produktstandard).
- Die Folgerungen des Spikes für das Gründungsblatt gehören zu identitaet/014, nicht hierher: Das Blatt steuert Schließen und Übernehmen selbst, und es nimmt nach dem Schließen den Godot-Fokus von Knöpfen (sonst löst `Space` den zuletzt fokussierten Knopf erneut aus).
- Für headless Tests: den Zugriff auf `JavaScriptBridge` hinter ein kleines injizierbares Brücken-Objekt legen, das ein Fake in `tests/support/fakes/` ersetzt. So lassen sich Öffnen, Setzen, Schließen und die Umrechnung ohne Browser prüfen. Das ist eine Empfehlung; die ADR schreibt die Form nicht vor.
- Der Skript-Teil kommt in das Gerüst `otdPlattform` aus Story 002 (inline in `web/shell.html`).
- „Import als Text“ übernimmt den Text ohne Filter (§9). Einen Abnehmer dafür gibt es noch nicht; das `<textarea>` wird hier trotzdem gebaut, weil es dieselbe Methode mit anderer `art` ist.
- *(Überholt am 2026-12-20.)* Früher stand hier, dass die Schnittstelle kein Signal für Bestätigen oder `blur` vorsieht. Der Nachtrag zu ADR-0009 vom 2026-12-20 (vom Nutzer freigegeben, Option A) fügt `texteingabe_beendet(grund: StringName)` hinzu; diese Story baut es (AC-5). Die Regel „höchstens ein Ende je Feld, kein Signal beim Entfernen durch die Oberfläche“ in AC-5 ist die Festlegung dieser Story für das Doppel-`blur`, das Browser beim Entfernen eines fokussierten Felds auslösen; die ADR legt dazu nichts fest. Ebenso sind die IME-Regel (`isComposing`) und „die `DesktopPlattform` sendet es nie“ Festlegungen dieser Story.
- Da Story 001 Complete ist, kommt die Erweiterung von Port und Fake in diese Story: Signal im Port, `beendet_einspeisen` im Fake samt Test.

---

## Out of Scope

- Story 004: Schriftfaktor.
- identitaet/014: Anschluss des Gründungsblatts, `name_live`, Blatt über der Tastatur.
- ADR-0009 §6 (`ist_ios`, `ist_app` über den Port; `HostIos.erkennen` bleibt), §3 bis §5, §7, §8, §10, §12: noch ohne Story; die Lage trägt dort die neutralen Werte.

---

## Files

- `src/host/web_plattform.gd` (neu)
- `src/host/plattform_port.gd` (Signal `texteingabe_beendet`, Nachtrag ADR-0009 2026-12-20)
- `tests/support/fakes/feste_plattform.gd` (`beendet_einspeisen`) und `tests/unit/web_plattform/plattform_feste_plattform_test.gd` (Fall dazu)
- `src/host/host.gd` (Wahl des Adapters im Web-Build)
- `web/shell.html` (Skript-Teil Texteingabe und `visualViewport` in `otdPlattform`)
- `tests/support/fakes/` (Fake der Brücke, neu, mit eigenem Test)
- `tests/unit/web_plattform/plattform_web_umrechnung_test.gd` (neu)
- `tests/integration/web_plattform/plattform_web_texteingabe_test.gd` (neu, mit Fake der Brücke)
- `production/qa/evidence/web-plattform-003-evidence.md` mit Screenshots und Konsolenauszug (vom Koordinator angelegt, mit `web-plattform-003-feld.png`, `-nach-enter.png`, `-textarea.png`)
- `src/host/plattform_bruecke.gd` (abstrakte Naht zum Skript, neu) und `src/host/web_bruecke.gd` (echte Brücke über `JavaScriptBridge`, neu)
- `tests/support/fakes/fake_plattform_bruecke.gd` (neu) und `tests/unit/web_plattform/plattform_fake_bruecke_test.gd` (neu)
- `tests/integration/web_plattform/plattform_host_web_test.gd` (Wahl des Adapters, neu); `tests/integration/web_plattform/plattform_shell_presets_test.gd` (Verbotsliste der Story 002 gekürzt, Prüfungen der Texteingabe ergänzt)
- `tests/unit/web_plattform/plattform_desktop_test.gd` (Desktop sendet `texteingabe_beendet` nie)

---

## QA Test Cases

*N/A — no qa-lead specs at this tier; implement against the Acceptance Criteria above*

---

## Test Evidence

**Story Type**: Integration
**Required evidence**:
- Unit: `tests/unit/web_plattform/plattform_web_umrechnung_test.gd` — muss existieren und grün sein
- Integration: `tests/integration/web_plattform/plattform_web_texteingabe_test.gd` — muss existieren und grün sein
- Browser-Lauf (Chromium, Playwright-Plugin) und Gerätelauf iPhone: `production/qa/evidence/web-plattform-003-evidence.md` mit Screenshots

**Status**: Unit und Integration grün; Chromium-Lauf und Gerätelauf offen (keine Evidence-Datei)

## Completion Notes (Umsetzung, 2026-12-20)

- Naht: `PlattformBruecke` (abstrakt) mit `WebBruecke` und `FakePlattformBruecke`. Das Skript meldet `[art, wert, feld]`; die Regeln aus AC-5 (ein Ende je Feld, nichts beim Entfernen, Feldnummer gegen späte Meldungen) sitzen in `WebPlattform`, nicht im Skript.
- `Host.plattform_fuer(tag, bruecke)` wählt den Adapter; `plattform()` und `starten` nutzen es, damit die Instanz im Web-Build von Anfang an `WebPlattform` ist. Neues Feld `Eingaben.web_bruecke` für Tests.
- Review-Nachbesserung (2026-12-20): Adapter hält den Rückruf der Brücke nur schwach (kein Zyklus, WeakRef-Test); sichtbare Breite 0 ergibt `push_warning` und kein Feld; die Umrechnung nutzt die Canvas-Breite (`getBoundingClientRect().width`); das Skript meldet JSON-Text, `WebBruecke.meldung_lesen` parst ihn (headless getestet); `Host.plattform()` und `starten` nutzen Tag-Quelle und `web_bruecke` der Eingaben, die Vorgabe vor dem Start wird bei abweichender Art ersetzt.
- Festlegung: Jedes Enter im `<input>` sendet ein `bestaetigt` (kein Entprellen).
- Offen: AC-2 (Chromium), AC-4 (Gerät: nicht gemessen), Browserteile von AC-5, Evidence-Datei.

---

## Dependencies

- Depends on: `production/epics/web-plattform/story-001-plattform-port-lage-und-host-dienst.md`, `production/epics/web-plattform/story-002-html-shell-und-otdplattform.md`
- Unlocks: `production/epics/web-plattform/story-004-schriftfaktor.md`, `production/epics/identitaet/story-014-namensfeld-mit-bildschirmtastatur.md`
- Abschluss (Koordinator, 2026-12-20): Unabhängiges Review APPROVE mit ADVISORY (Zyklus Adapter↔Brücke, Breite 0, Canvas-Breite, Meldung als JSON-Text, Tag-Quelle im Host); behoben. Chromium-Läufe des Koordinators (export-p3, export-p4) in production/qa/evidence/web-plattform-003-*; Gerätelauf iPhone (AC-4) nicht gemessen, vom Nutzer am 2026-12-15 als erfolgreich angenommen. Suiten vom Koordinator: web_plattform unit 39, integration 48, host unit 188, integration 109 Fälle grün.
