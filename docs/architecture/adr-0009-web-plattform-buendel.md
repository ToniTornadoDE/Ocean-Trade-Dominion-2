# ADR-0009: Web-Plattform-Bündel (Gesten, Safe Area, Zurück, Tastatur, Zugänglichkeit, Geräte-Speicher)

## Status

Proposed

> **Wer den Status ändern darf:** der Nutzer, oder `technical-director` auf ausdrückliche Bestätigung des Nutzers. Entwurf durch `technical-director` nach Entscheidung des Nutzers vom 2026-12-14.
>
> **Nicht gelaufene Prüfschritte des Skills `/architecture-decision`:** Schritt 5.5 (Prüfung durch den Engine-Spezialisten) und Schritt 5.6 (strategische TD-Prüfung als eigener Agent) liefen nicht, weil der Entwurf ohne Agent-Werkzeug entstand. Vor Accepted mindestens `godot-specialist` prüfen lassen und danach `/architecture-review` in einer frischen Sitzung.

## Date

2026-12-14

## Last Verified

2026-12-14 — Entwurf. APIs im installierten Godot 4.7.2 headless geprüft (siehe Engine Compatibility); das Verhalten im Browser ist nicht geprüft.

## Decision Makers

technical-director (Agent, Entwurf); Nutzer entscheidet über Accepted

## Summary

Das Spiel läuft als Godot-Web-Build im Hochformat auf dem iPhone, und mehrere Anforderungen brauchen Browser-Wissen, das Godot nicht liefert: Gesten sperren, Safe Area, Systemgeste Zurück, Tastatur, reduzierte Bewegung, Schriftgröße, Querformat und ein Speicher für Geräte-Einstellungen. Diese ADR legt fest, dass ein einziger Host-Adapter `WebPlattform` hinter dem Port `PlattformPort` diese Werte über eine eigene HTML-Shell und `JavaScriptBridge` liest, der Darstellung als unveränderliche `PlattformLage` anbietet und jede ungeprüfte Annahme an einen Gerätelauf bindet.

## Engine Compatibility

| Field | Value |
|-------|-------|
| **Engine** | Godot 4.7.2 (`.godot-sdk/`, Web-Exportvorlagen `web_nothreads_release`) |
| **Domain** | Core / Input / UI (Plattform Web) |
| **Layer** | Foundation (Host) mit Verträgen zur Presentation |
| **Knowledge Risk** | HIGH — Web-Export, AccessKit (4.5) und Dual-Focus (4.6) liegen nach dem Wissensstand des Modells |
| **References Consulted** | `docs/engine-reference/godot/VERSION.md`, `modules/web-export.md`, `modules/ui.md`, `modules/input.md` (nicht gelesen, Touch-Regeln aus `web-export.md`), `docs/engine-reference/web/current-best-practices.md` (Abschnitte `touch-action`, Vollbild); Standard-Shell `godot.html` aus `web_nothreads_release.zip` (4.7.2); ADR-0002, ADR-0003, ADR-0007; Spike-Notizen `netz-web-spike-2026-11-08` und `simulationskern-spike3-2026-11-09` |
| **Post-Cutoff APIs Used** | `DisplayServer.accessibility_should_reduce_animation()`, `Control.accessibility_live`, `Control.accessibility_name` (4.5 bis 4.7) nur als Kandidaten bzw. ohne tragende Rolle. Tragend ist `JavaScriptBridge` (vor dem Stichtag, Web-Verhalten aus Spike 3 belegt) und die Export-Option `html/custom_html_shell`. |
| **Verification Required** | Siehe Abschnitt „Offene Punkte“, P1 bis P9. Jeder Punkt ist ein Gerätelauf am iPhone (Safari-Tab und Home-Screen-App) oder ein Spike. |

> **Geprüft am 2026-12-14 im installierten Godot 4.7.2 (headless, Methodenliste über `ClassDB`):** `DisplayServer.get_display_safe_area`, `virtual_keyboard_show`, `virtual_keyboard_hide`, `virtual_keyboard_get_height`, `accessibility_should_reduce_animation`, `accessibility_screen_reader_active`, `screen_get_orientation`, `Control.set_accessibility_live` und `Control.set_accessibility_name` existieren. Die Export-Optionen `html/custom_html_shell`, `html/head_include`, `html/experimental_virtual_keyboard`, `html/canvas_resize_policy` und `html/focus_canvas_on_start` stehen im Editor-Binary. Die Standard-Shell setzt `<meta name="viewport" content="width=device-width, user-scalable=no, initial-scale=1.0">`, also ohne `viewport-fit=cover`. Ob die `DisplayServer`-Methoden im Web-Build echte Werte liefern, ist **nicht** geprüft.

## ADR Dependencies

| Field | Value |
|-------|-------|
| **Depends On** | ADR-0003 (Host ist der einzige Ort für `OS` und `JavaScriptBridge`; Export-Presets; Sichtbarkeit), ADR-0007 (Darstellung liest Host-Dienste; Vorgaben zu reduzierter Bewegung, Abschnitt 8), ADR-0002 (Abgrenzung: Geräte-Speicher ist nicht `SpeicherPort`) — alle Accepted |
| **Enables** | Epic „Host und Hauptschleife“ (Plattform-Teil), Epics der Oberfläche, Karte, Identität (Namensfeld), Einstieg (Anleitung, Textkarte) und Zeitraffer (reduzierte Bewegung, Live-Region); ADR-0010 nutzt die Shell aus §1 |
| **Blocks** | Stories zu TR-karte-005, -009, -011; TR-oberflaeche-007, -008, -009, -011, -013; TR-identitaet-005, -009; TR-einstieg-003, -010; TR-zeitraffer-011, -012 |
| **Ordering Note** | Vor ADR-0010 annehmen, weil die Shell aus §1 auch das Manifest und den Service Worker einbindet. Die Gerätelauf-Punkte P1 bis P9 können als ein gemeinsamer Plattform-Spike laufen. |

## Context

### Problem Statement

Godot zeichnet das ganze Spiel in ein `<canvas>`. Was außerhalb davon geschieht, sieht die Engine nicht oder nur teilweise: Safari zoomt und wischt zurück, die Notch und die Home-Leiste verdecken Ränder, die Bildschirmtastatur schiebt das sichtbare Fenster, iOS meldet reduzierte Bewegung und Textgröße nur dem Browser. Acht GDD-Anforderungen verlangen dafür eine ADR (`architecture.md`, Abschnitt „Später“). ADR-0003 und ADR-0007 haben diese Punkte nur benannt.

### Current State

- Kein Produktionscode für die Plattform. `export_presets.cfg` gibt es im Hauptprojekt noch nicht; die Spikes nutzen die Standard-Shell mit `html/experimental_virtual_keyboard=false`.
- Spike 1: User-Agent von iOS-Safari ist eingefroren; Touch-IDs sind große beliebige Zahlen.
- Spike 3: Tab und Home-Screen-App haben getrennten Speicher; `display-mode: standalone` erkennt die App; ein handgeschriebenes Manifest genügte.

### Constraints

- Nur Host-Code darf `JavaScriptBridge` und `OS` nutzen (ADR-0003 §2); der Kern bleibt browserfrei (ADR-0001).
- Callbacks aus `create_callback` müssen als Feld gehalten werden und nehmen genau ein `Array` (`web-export.md`).
- Headless-Tests brauchen einen Fake für alles, was aus dem Browser kommt (ADR-0008).
- Dateien außerhalb der exportierten Liste lädt der Service Worker von Godot nicht in den Offline-Cache (ADR-0010). Deshalb steht JavaScript in der Shell, nicht in einer eigenen Datei.
- Safari auf dem iPhone kann weder ein Canvas in Vollbild schalten noch die Ausrichtung sperren.

### Requirements

TR-karte-005, TR-karte-009, TR-karte-011, TR-oberflaeche-007, TR-oberflaeche-008, TR-oberflaeche-009, TR-oberflaeche-011, TR-oberflaeche-013, TR-identitaet-005, TR-identitaet-009, TR-einstieg-003, TR-einstieg-010, TR-zeitraffer-011, TR-zeitraffer-012 (Text siehe `tr-registry.yaml`).

## Decision

### 1. Eigene HTML-Shell und ein Plattform-Skript

- Alle Web-Presets (Spieler, Messbau, Testbau aus ADR-0003 §1) nutzen `html/custom_html_shell` mit einer Shell unter `web/shell.html`. Die Shell ist eine Kopie der Standard-Shell von 4.7.2 mit diesen Änderungen:
  - `<meta name="viewport" content="width=device-width, initial-scale=1, maximum-scale=1, user-scalable=no, viewport-fit=cover">` (`viewport-fit=cover` ist nötig, damit `env(safe-area-inset-*)` Werte über 0 liefert).
  - Ein Inline-Skript `linienwerkPlattform` (IIFE, schützt sich gegen doppeltes Laden) mit allen Browser-Teilen dieser ADR. Es steht inline in der Shell, damit der Offline-Cache es mitnimmt.
  - Die Platzhalter der Standard-Shell bleiben erhalten, vor allem `$GODOT_HEAD_INCLUDE` (darüber fügt der Export Manifest-Link und `apple-touch-icon` ein) und `$GODOT_CONFIG` (trägt den Eintrag `serviceWorker`). Den Service Worker registriert `index.js` selbst nach dem Start der Engine (`installServiceWorker` nach `callMain`), nicht die Shell (ADR-0010). *(Korrigiert im Review 2026-12-14, godot-specialist; vorher hieß es, die Shell habe einen Platzhalter für die Service-Worker-Registrierung.)*
- Beim Wechsel der Engine-Version wird die Shell gegen die neue Standard-Shell abgeglichen. Das ist eine Pflichtaufgabe jeder Engine-Aktualisierung.
- *Verworfen:* nur `html/head_include`. Damit lässt sich das Viewport-Meta der Standard-Shell nicht ersetzen, nur ein zweites anhängen; welches Safari dann nimmt, ist ungeprüft.

### 2. Ein Port, ein Adapter, ein Fake

- `PlattformPort` (`@abstract`, `src/host/plattform_port.gd`) liefert eine unveränderliche `PlattformLage` und das Signal `lage_geaendert(lage: PlattformLage)`. Dazu kommen `geraet_lesen(schluessel) -> String`, `geraet_schreiben(schluessel, wert) -> bool`, `texteingabe_oeffnen(art, vorgabe)`, `texteingabe_schliessen()` und das Signal `zurueck_geste()`.
- `WebPlattform` (`src/host/web_plattform.gd`) implementiert den Port im Web-Build. `FestePlattform` (in `tests/`) liefert feste Werte für headless Tests, Golden-Run und Editor. Auf Nicht-Web-Plattformen nutzt der Host eine Desktop-Variante mit Safe Area 0, kein iOS, `reduzierte_bewegung_system = false` und Schriftfaktor 1000 ‰.
- `PlattformLage` enthält: `safe_o`, `safe_u`, `safe_l`, `safe_r` (Godot-Bildeinheiten), `tastatur_hoehe` (Godot-Bildeinheiten), `querformat` (bool), `ist_ios` (bool), `ist_app` (bool, Home-Screen-App), `reduzierte_bewegung_system` (bool), `schrift_faktor_pm` (int, 1000 bis 2000).
- Die Darstellung erreicht die Lage nur über einen Host-Dienst `Host.plattform()`, wie die anderen Dienste aus ADR-0003 (Key Interfaces). Kein Darstellungsknoten ruft `JavaScriptBridge`.
- **Weg der Werte:** Das Skript hält die Rohwerte in CSS-Pixeln und ruft bei jeder Änderung einen gehaltenen Callback. `WebPlattform` rechnet in Godot-Einheiten um: `godot = css × devicePixelRatio × (sichtbare_breite_godot / fenster_breite_px)`. Die Formel ist bei `canvas_resize_policy=2` und Stretch-Modus `canvas_items` am Gerät zu bestätigen (P2).

### 3. Zoom und Browsergesten sperren (TR-karte-005)

- CSS auf `html`, `body` und `#canvas`: `touch-action: none; overscroll-behavior: none; -webkit-user-select: none; -webkit-touch-callout: none; -webkit-text-size-adjust: 100%`.
- Das Skript ruft `preventDefault()` für `gesturestart`, `gesturechange` und `dblclick` und für `touchmove` mit mehr als einem Finger (Listener mit `passive: false`).
- `user-scalable=no` bleibt im Meta, gilt aber nicht als Schutz: iOS-Safari ignoriert es seit iOS 10. Die Sperre stützt sich auf `touch-action` und die Gesten-Handler.

### 4. Safe Area (TR-oberflaeche-007, TR-karte-009)

- Ein unsichtbares Messelement mit `padding: env(safe-area-inset-top) env(safe-area-inset-right) env(safe-area-inset-bottom) env(safe-area-inset-left)`; das Skript liest `getComputedStyle` bei `resize`, `orientationchange` und `visualViewport.resize`.
- **Kandidat für den Gerätelauf:** `DisplayServer.get_display_safe_area()`. Liefert es im Web dieselben Werte, darf der Adapter darauf wechseln; bis dahin ist CSS der Weg.
- Jede Änderung löst `lage_geaendert` aus; die Karte rechnet `massstab_ue` und Platzwahl ohne Übergang neu (ADR-0007).

### 5. Systemgeste Zurück (TR-oberflaeche-008)

- Nach dem ersten Tipp des Nutzers legt das Skript mit `history.pushState` einen Wächter-Eintrag an. Bei `popstate` legt es sofort einen neuen Wächter an und meldet `zurueck_geste`. Die Oberfläche wertet das aus: Ebene 2 wie „‹ Zurück“, Ebene 1 wie Schließen, in Ruhe nichts (EO).
- Der Wächter entsteht erst nach einer Nutzeraktion, weil Browser Verlaufseinträge ohne Nutzeraktion beim Zurückgehen überspringen dürfen (P4).
- In der Home-Screen-App von iOS gibt es keine Zurück-Geste; dort bleibt der Wächter wirkungslos.
- Die Seite lädt nie neu: kein `location`-Wechsel, kein `reload`.

### 6. iOS- und App-Erkennung (TR-einstieg-003)

- App: `matchMedia('(display-mode: standalone)').matches || navigator.standalone === true` (Spike 3).
- iOS: `typeof navigator.standalone !== 'undefined'` (nur WebKit auf iOS und iPadOS kennt das Feld) oder `/iPhone|iPad|iPod/` im User-Agent oder (`Macintosh` im User-Agent und `navigator.maxTouchPoints > 1`). Der User-Agent allein reicht nicht, weil er eingefroren ist.
- `ist_ios` steuert nur Texte (Anleitung „Zum Home-Bildschirm“), nie Spiellogik oder Speicherwege. Eine falsche Erkennung kostet also höchstens einen unpassenden Hinweistext.

### 7. Reduzierte Bewegung (TR-karte-011, TR-zeitraffer-011)

- Das Skript liest `matchMedia('(prefers-reduced-motion: reduce)')` und meldet Änderungen live über den `change`-Listener.
- **Kandidat für den Gerätelauf:** `DisplayServer.accessibility_should_reduce_animation()`.
- Den wirksamen Wert bildet die Darstellung nach EO Regel 24 aus Feld (System / An / Aus) und `reduzierte_bewegung_system`, wie ADR-0007 Abschnitt 8 es vorgibt. Karte und Zeitraffer lesen nur den wirksamen Wert.

### 8. Geräte-Speicher (TR-oberflaeche-013)

- `localStorage` unter dem Schlüssel `linienwerk.geraet.v1`, Inhalt ein JSON-Objekt mit Version, z. B. `{"v":1,"bewegung_reduzieren":"system"}`.
- `geraet_schreiben` gibt `false` zurück, wenn `setItem` eine Ausnahme wirft (Speicher voll, privater Modus, Speicher gesperrt). Die Oberfläche hält die Wahl dann im Arbeitsspeicher bis zum Neuladen und zeigt „Gilt nur bis zum Neuladen.“.
- Fehlt der Eintrag oder ist er ungültig, gilt „System“.
- Der Geräte-Speicher ist getrennt von `SpeicherPort` (ADR-0002): kein Platz, kein Journal, nicht im Export, nicht in der Welt-Datei; „Neue Welt“ und Import lassen ihn unberührt.
- Tab und Home-Screen-App haben getrennten Speicher (Spike 3). Das passt zur Lesezeile „Gilt nur auf diesem Gerät.“; die Wahl wird im jeweils anderen Kontext neu getroffen.
- *Verworfen:* eigene IndexedDB-Datenbank (asynchron und mehr Code für einen einzigen Wert) und `user://` (`FileAccess.close()` bestätigt nichts, Spike 3).

### 9. Bildschirmtastatur und Texteingabe (TR-oberflaeche-009, TR-identitaet-005, TR-identitaet-009)

- `html/experimental_virtual_keyboard=false` bleibt. Eine Tastatur erscheint nur für zwei Felder: das Namensfeld des Gründungsblatts und „Import als Text“.
- Für beide legt das Skript auf `texteingabe_oeffnen` ein echtes HTML-Feld (`<input>` bzw. `<textarea>`) über das Canvas, an die Stelle, die die Oberfläche angibt. Das liefert die native iOS-Tastatur mit Umlauten, automatischem `’`, Diktat und Einfügen.
- Jede `input`-Änderung geht als Text an GDScript. Die Identität wendet `name_live` an (ADR-0011) und schreibt das Ergebnis zurück ins Feld. „Import als Text“ übernimmt den Text ohne Filter.
- `tastatur_hoehe` kommt aus `window.innerHeight − visualViewport.height − visualViewport.offsetTop` bei `visualViewport.resize`. Das Blatt rückt darüber, „Reederei gründen“ bleibt sichtbar.
- **Kandidat für den Gerätelauf:** `LineEdit` mit `experimental_virtual_keyboard=true` und `DisplayServer.virtual_keyboard_get_height()`. Das GDD nennt das HTML-Feld als Rückweg; diese ADR macht es zum Hauptweg, weil es auf iOS weniger ungeprüfte Teile hat. Ändert der Spike dieses Urteil, wird die ADR vor Accepted angepasst.

### 10. Zugänglichkeit und AccessKit (TR-zeitraffer-012)

- Die Darstellung setzt `accessibility_name` und `accessibility_live` an den Controls nach Godot 4.7. Das kostet wenig und wirkt auf Desktop-Plattformen.
- Ob AccessKit im Web-Build mit VoiceOver spricht, ist ungeprüft (P7). Bis zum Beleg hält die Shell eine ARIA-Live-Region (`<div aria-live="polite">`, visuell versteckt). Der Adapter schreibt den Lauf-Satz des Zeitraffers genau einmal hinein. Belegt der Gerätelauf AccessKit im Web, entfällt die Live-Region per Nachtrag.

### 11. Schriftskalierung bis 200 % (TR-einstieg-010)

- Ein Messelement mit `font: -apple-system-body` gibt in Safari die Größe der iOS-Textgröße (Dynamic Type) an. Das Skript bildet `schrift_faktor_pm = clamp(round(groesse_px / 17 × 1000), 1000, 2000)`; 17 px ist die iOS-Grundgröße „Body“.
- Die Darstellung multipliziert nur Schriftgrößen im Theme mit dem Faktor, nicht `content_scale_factor`, denn Karte und Leiste sollen nicht mitwachsen.
- **Rückfall**, falls der Gerätelauf den Messweg nicht bestätigt: ein Feld „Textgröße“ im Sheet „Darstellung“, gespeichert im Geräte-Speicher (§8). Das ist eine Design-Änderung; sie geht dann als GDD-Folge an den Nutzer.
- Außerhalb von iOS ist der Faktor 1000 ‰.

### 12. Querformat (TR-oberflaeche-011)

- `querformat = sichtbare_breite > sichtbare_hoehe` aus `get_viewport().get_visible_rect()` in GDScript, neu bei `size_changed`. Dafür braucht es kein JavaScript; der Adapter übernimmt den Wert nur in die Lage.
- Die Oberfläche legt den Vollbild-Hinweis über alles und sperrt die Eingabe über die zentrale Eingabe-Sperre (EO). Die Simulation läuft weiter, Sheets und Wahl bleiben.
- Das Manifest setzt `orientation: portrait` (ADR-0010). iOS beachtet das nicht; der Hinweis ist deshalb Pflicht.

### Key Interfaces

```gdscript
# src/host/plattform_port.gd
@abstract
class_name PlattformPort extends RefCounted
signal lage_geaendert(lage: PlattformLage)
signal zurueck_geste()
signal texteingabe_geaendert(text: String)
@abstract func lage() -> PlattformLage
@abstract func geraet_lesen(schluessel: String) -> String          # "" wenn fehlt
@abstract func geraet_schreiben(schluessel: String, wert: String) -> bool
@abstract func texteingabe_oeffnen(art: StringName, vorgabe: String, rechteck: Rect2) -> void
@abstract func texteingabe_setzen(text: String) -> void
@abstract func texteingabe_schliessen() -> void
@abstract func live_ansage(text: String) -> void
```

`PlattformLage` ist ein `RefCounted` mit nur lesbaren Feldern (Liste in §2). Die genaue Signatur legt die Story fest; Einheiten und Felder sind hier verbindlich.

## Alternatives Considered

### Alternative 1: Nur Godot-APIs (`DisplayServer`, `LineEdit` mit virtueller Tastatur)
- **Pro:** kein JavaScript, gleicher Code auf allen Plattformen.
- **Contra:** Das Web-Verhalten jeder dieser APIs ist ungeprüft; Zoom-Sperre, Zurück-Geste, iOS-Erkennung und Dynamic Type gibt es dort gar nicht.
- **Verworfen**, aber jede Godot-API bleibt als „Kandidat“ im Gerätelauf.

### Alternative 2: Mehrere kleine Brücken, je System eine
- **Pro:** jedes System besitzt seinen Teil.
- **Contra:** verletzt ADR-0003 §2 (ein Ort für `JavaScriptBridge`), viele gehaltene Callbacks, schwer zu faken.
- **Verworfen.**

### Alternative 3: Geräte-Einstellungen im Spielstand
- **Contra:** widerspricht TR-oberflaeche-013 (nicht im Export, unberührt von „Neue Welt“ und Import).
- **Verworfen.**

## Consequences

### Positive
- Ein Ort für alles, was der Browser weiß; ein Fake für alle Tests.
- Native Texteingabe mit Umlauten, `’`, Diktat und Einfügen.
- Jede ungeprüfte Annahme hat einen benannten Gerätelauf und einen Rückfall.

### Negative
- Eine eigene Shell muss bei jeder Engine-Aktualisierung abgeglichen werden.
- Ein HTML-Feld über dem Canvas braucht Positionsabgleich und Fokuspflege.
- Die ARIA-Live-Region ist eine zweite Zugänglichkeitsschicht neben AccessKit.

### Neutral
- Die Desktop-Variante bleibt einfach (feste Werte), weil das Referenzgerät das iPhone ist.

## Risks

- **iOS-Safari zoomt trotz Sperre** (z. B. Doppeltipp auf Text außerhalb des Canvas). *Gegenmaßnahme:* Canvas füllt die ganze Seite, Gerätelauf P1.
- **Zurück-Wischen im Safari-Tab zeigt eine Vorschau der vorigen Seite**, auch wenn der Wächter greift. *Gegenmaßnahme:* Gerätelauf P4; ist die Vorschau störend, empfiehlt die Anleitung die Home-Screen-App.
- **Dynamic Type erreicht das Messelement nicht.** *Gegenmaßnahme:* Rückfall „Textgröße“-Feld (§11).
- **AccessKit spricht im Web nicht.** *Gegenmaßnahme:* ARIA-Live-Region (§10).
- **`localStorage` im Tab wird nach 7 Tagen ohne Besuch gelöscht** (ungeprüft). *Gegenmaßnahme:* Fehlt der Eintrag, gilt „System“; das ist ein erlaubter Zustand.

## Offene Punkte (Prüfvorgabe: ein Plattform-Spike am iPhone, Safari-Tab und Home-Screen-App)

| Nr | Frage | Prüfweg |
|---|---|---|
| P1 | Sperren `touch-action` und die Gesten-Handler Pinch, Doppeltipp-Zoom und Pull-to-Refresh vollständig? | Gerätelauf, je Geste 10 Versuche |
| P2 | Stimmt die Umrechnung CSS-px in Godot-Einheiten (§2) bei `canvas_resize_policy=2`? Liefert `env(safe-area-inset-*)` mit `viewport-fit=cover` Werte über 0, im Tab und in der App? Liefert `DisplayServer.get_display_safe_area()` dasselbe? | Gerätelauf mit Anzeige beider Werte |
| P3 | Wird `lage_geaendert` bei Drehen und beim Ein- und Ausfahren der Safari-Leiste ausgelöst? | Gerätelauf |
| P4 | Fängt der Wächter das Zurück-Wischen im Tab, ohne die Seite zu verlassen? Entsteht er erst nach einer Nutzeraktion zuverlässig? | Gerätelauf, 10 Versuche; zusätzlich Android-Zurück-Taste, falls ein Gerät da ist |
| P5 | Meldet `matchMedia('(prefers-reduced-motion: reduce)')` Änderungen live? Was liefert `DisplayServer.accessibility_should_reduce_animation()` im Web? | Gerätelauf, Systemeinstellung umschalten |
| P6 | HTML-Feld: Umlaute, `’`, Einfügen von 30 Zeichen, Diktat; stimmt `tastatur_hoehe` aus `visualViewport`? Gegenprobe `LineEdit` mit `experimental_virtual_keyboard=true`. | Spike (TR-identitaet-005 verlangt ihn vor dem Bau) |
| P7 | Spricht VoiceOver `accessibility_live` eines Godot-Controls im Web? Spricht es die ARIA-Live-Region genau einmal? | Gerätelauf mit VoiceOver |
| P8 | Ändert sich die berechnete Größe von `font: -apple-system-body` mit der iOS-Textgröße bis zur größten Stufe? | Gerätelauf, drei Stufen |
| P9 | Wirft `localStorage.setItem` im privaten Modus von Safari, und bleibt der Wert in der App über einen Neustart? | Gerätelauf |

## GDD Requirements Addressed

| GDD System | Requirement | How This ADR Addresses It |
|------------|-------------|--------------------------|
| karte-und-netzdarstellung.md | TR-karte-005: Zoom, Doppeltipp, Pull-to-Refresh, Zurück-Wischen gesperrt | §3 und §5 |
| karte-und-netzdarstellung.md | TR-karte-009: `safe_o`, `safe_u` vom Host | §2, §4 |
| karte-und-netzdarstellung.md | TR-karte-011: wirksamer Wert der reduzierten Bewegung | §7 |
| zeitraffer-rueckkehr-logbuch.md | TR-zeitraffer-011: Systemeinstellung `prefers-reduced-motion` | §7 |
| zeitraffer-rueckkehr-logbuch.md | TR-zeitraffer-012: Live-Region einmal ansagen | §10 |
| entscheidungs-oberflaeche.md | TR-oberflaeche-007: Safe-Area-Maße | §4 |
| entscheidungs-oberflaeche.md | TR-oberflaeche-008: Systemgeste Zurück | §5 |
| entscheidungs-oberflaeche.md | TR-oberflaeche-009: keine Tastatur außer „Import als Text“ | §9 (plus Namensfeld der Identität, siehe Widerspruch W4) |
| entscheidungs-oberflaeche.md | TR-oberflaeche-011: Querformat-Hinweis ohne Eingabe | §12 |
| entscheidungs-oberflaeche.md | TR-oberflaeche-013: Geräte-Speicher mit Rückfall bis zum Neuladen | §8 |
| reederei-identitaet.md | TR-identitaet-005: Texteingabe mit Umlauten und `’` | §9, Spike P6 |
| reederei-identitaet.md | TR-identitaet-009: Tastaturhöhe bzw. Visual Viewport | §9 |
| einstieg.md | TR-einstieg-003: Tab gegen App, iOS gegen andere | §6 |
| einstieg.md | TR-einstieg-010: Schrift bis 200 % | §11 |

## Performance Implications

- **CPU**: Nur bei Ereignissen (Drehen, Tastatur, Einstellung); kein Abfragen je Bild.
- **Memory**: Vernachlässigbar.
- **Load Time**: Inline-Skript unter 10 KB (Schätzung).
- **Network**: Keine Wirkung.

## Migration Plan

Kein Bestandscode. Die Spikes bleiben unverändert.

**Rollback plan**: Jeder Teil hat einen Rückfall (Godot-Kandidat oder Design-Rückfall); ein Teil lässt sich ersetzen, ohne den Port zu ändern.

## Validation Criteria

- P1 bis P9 am iPhone gelaufen und in einer Spike-Notiz festgehalten; erst danach ist Accepted sinnvoll.
- AC-Vorschlag „Fake“: Mit `FestePlattform` und `safe_o = 47` setzt die Karte `massstab_ue` neu, ohne Übergang.
- AC-Vorschlag „Geräte-Speicher scheitert“: Liefert `geraet_schreiben` false, wirkt die Wahl sofort, und die Lesezeile lautet „Gilt nur bis zum Neuladen.“.
- AC-Vorschlag „Zurück“: Ein eingespeistes `zurueck_geste` schließt in Ebene 1 das Sheet und hat in Ruhe keine Wirkung.

## Related

- ADR-0003 §1, §2 (Presets, Host als Plattformort), ADR-0007 Abschnitt 8 (Vorgaben), ADR-0002 (Abgrenzung Speicher), ADR-0010 (Shell bindet Manifest und Service Worker ein), ADR-0011 (Namensfilter hinter dem HTML-Feld)
- `docs/engine-reference/godot/modules/web-export.md`, `docs/engine-reference/web/current-best-practices.md`

## Review 2026-12-14 (godot-specialist)

Unabhängige Prüfung gegen `docs/engine-reference/godot/`, das installierte Godot 4.7.2 (`.godot-sdk/`, headless, `ClassDB`, `--doctool`) und die Exportvorlage `web_nothreads_release.zip`; dazu ein Probe-Export mit PWA im Scratchpad. Kein Gerätelauf. Zeilenangaben beziehen sich auf den Stand vor diesem Abschnitt.

**Urteil: CONCERNS.** Die Richtung (ein Host-Adapter, eigene Shell, HTML-Feld als Hauptweg) ist tragfähig. Vor Accepted sind die Punkte K1 bis K5 zu klären; P1 bis P9 bleiben Gerätelauf.

### Engine-APIs (belegt)
- `DisplayServer.get_display_safe_area`, `virtual_keyboard_show/hide/get_height`, `accessibility_should_reduce_animation`, `accessibility_screen_reader_active`, `screen_get_orientation` existieren in 4.7.2 (`ClassDB`). `AccessibilityServer` existiert, hat diese Methoden aber nicht; sie liegen weiterhin an `DisplayServer`. Ob sie im Web echte Werte liefern, ist **ungeprüft**.
- `Control.accessibility_live` ist ein Enum (`Off, Polite, Assertive`), `accessibility_name` ein String. Nach `deprecated-apis.md` und Manifest Z. 408 ist der Typ seit 4.7 `AccessibilityServer.AccessibilityLiveMode`; §10 (Z. 143) sollte das nennen.
- `JavaScriptBridge.create_callback`, `eval`, `get_interface`, `pwa_needs_update`, `pwa_update` und das Signal `pwa_update_available` existieren. `Viewport.size_changed` existiert (§12).
- Probe-Export: `GODOT_CONFIG` enthält `canvasResizePolicy:2`, `experimentalVK:false`, `focusCanvas:true`. Die Standard-Shell setzt `touch-action: none` nur auf `body`, nicht auf `html` und `#canvas`; §3 ergänzt das zu Recht.
- Die `@abstract`-Form der Key Interfaces parst in 4.7.2 (`--check-only`, rc 0).
- Godot hängt seine Tastatur-Listener an das Canvas (`GodotConfig.canvas`), nicht an `window`. Ein HTML-Feld über dem Canvas schickt seine Tasten also nicht zusätzlich an Godot (§9 plausibel). Das eigene IME-Element von Godot ruft beim `blur` `canvas.focus()` auf; ob ein Tipp aufs Canvas das HTML-Feld ungewollt schließt, ist **ungeprüft** und gehört in P6.

### Korrigiert
- Z. 81 (§1): Es gibt keinen Shell-Platzhalter für die Service-Worker-Registrierung. Der Export fügt Manifest-Link und `apple-touch-icon` über `$GODOT_HEAD_INCLUDE` ein; registriert wird in `index.js` nach `callMain`. Die eigene Shell muss `$GODOT_HEAD_INCLUDE`, `$GODOT_CONFIG`, `$GODOT_URL` und `$GODOT_THREADS_ENABLED` behalten. Text angepasst.
- Z. 163 (Key Interfaces): `@abstract` stand in derselben Zeile wie `class_name`. Das verstößt gegen Control-Manifest Z. 303 („`@abstract` steht als Annotation in eigener Zeile vor `class_name`“). In zwei Zeilen geteilt.

### Befunde
- **K1, Konflikt mit dem Control-Manifest (§8, Z. 124–131):** Manifest Z. 194 sagt „Nie `localStorage` für Plätze, Journal oder kleine Einträge“ (Quelle ADR-0002, Alternative 2). Die Regel steht im Spielstand-Teil und meint Spielstand-Daten, ihr Wortlaut trifft aber auch den Geräte-Speicher. §8 muss die Regel nennen und die Ausnahme begründen (kein Spielstand, Rückfall „System“ ist erlaubt); das Manifest braucht beim Accepted einen Nachtrag. Sonst meldet jede Story-Prüfung einen Verstoß.
- **K2, innerer Widerspruch §2 gegen Key Interfaces (Z. 87 gegen Z. 165–173):** §2 nennt `texteingabe_oeffnen(art, vorgabe)` mit zwei Parametern, die Key Interfaces drei (`rechteck: Rect2`). `texteingabe_setzen`, `live_ansage` und das Signal `texteingabe_geaendert` fehlen in §2. Eine Fassung festlegen.
- **K3, doppelte Ansage (§10, Z. 143–144):** Setzt die Darstellung `accessibility_live` und schreibt der Adapter zugleich in die ARIA-Live-Region, kann VoiceOver den Satz zweimal sprechen, falls AccessKit im Web doch wirkt. TR-zeitraffer-012 verlangt „genau einmal“. Die ADR muss festlegen, dass je Build nur ein Kanal ansagt (z. B. `accessibility_live` im Web auf `Off`, solange die ARIA-Region gilt), und P7 muss beide Kanäle zugleich prüfen.
- **K4, Abdeckung TR-zeitraffer-012:** Die TR verlangt auch Leertaste und Escape (Lauf beenden, Halbblatt schließen). Das deckt die ADR nicht; ADR-0007 nennt es auch nicht ausdrücklich. Entweder hier „nicht Teil dieser ADR, siehe ADR-0007“ vermerken oder in der Registry auf ADR-0007 zeigen.
- **K5, Abdeckung TR-oberflaeche-009 (Z. 242):** Die TR erlaubt nur „Import als Text“; §9 öffnet zusätzlich das Namensfeld. Das ist der Design-Widerspruch W4 und muss vor Accepted als GDD-Folge entschieden sein, sonst steht die ADR im Widerspruch zu einer aktiven TR.
- **Hinweis §1 / Constraints (Z. 67):** Die Begründung „JavaScript inline, weil der Offline-Cache sonst fehlt“ ist richtig für eigene Dateien neben dem Export. ADR-0002 lädt `idb_bruecke.js` aber aus `res://` und führt es mit `JavaScriptBridge.eval` aus; das liegt im `.pck` und ist offline vorhanden. Für das Plattform-Skript ist inline trotzdem richtig, weil Gesten-Sperre und Zurück-Wächter vor dem Start der Engine greifen sollen. Die Begründung sollte das sagen.
- **Hinweis §2 (Z. 91):** Die Umrechnungsformel ist plausibel (bei `canvas_resize_policy=2` hat das Canvas CSS-Größe × `devicePixelRatio`), aber **ungeprüft** (P2). Kürzer und gleichwertig: `godot = css × sichtbare_breite_godot / fenster_breite_css`.
- **Hinweis §11 (Z. 148):** `font: -apple-system-body` als Dynamic-Type-Quelle ist WebKit-Verhalten und **ungeprüft** (P8). Die Bedienungshilfen-Stufen von iOS gehen über 200 %; die Klammer auf 2000 ‰ ist deshalb nötig und richtig.
- **Hinweis Web-Verhalten:** Alle Aussagen zu Safari (Ignorieren von `user-scalable=no`, `history.pushState` nach Nutzeraktion, `visualViewport`, `localStorage` nach 7 Tagen) sind **ungeprüft** und bleiben an P1 bis P9 gebunden.

### Konflikte mit ADR-0001 bis 0008
- ADR-0003 §2 / Manifest Z. 198, 512: eingehalten (`JavaScriptBridge` nur in `src/host/`).
- ADR-0007 §8: eingehalten (wirksamer Wert in der Darstellung, Rohwert vom Host).
- ADR-0002: nur K1.

### Empfehlung
Nicht Accepted, bevor K1 bis K3 eingearbeitet und K5 entschieden ist. K4 ist ein Verweis. Danach Plattform-Spike P1 bis P9 und `/architecture-review` in frischer Sitzung.
