# ADR-0009: Web-Plattform-Bündel (Gesten, Safe Area, Zurück, Tastatur, Zugänglichkeit, Geräte-Speicher)

## Status

Accepted

> **Accepted am 2026-12-19 durch den Nutzer** (ausdrückliche Bestätigung im Chat, „Ja, alle drei“ für ADR-0009, ADR-0010 und ADR-0012). Die unten genannten Prüfschritte 5.5 und 5.6 liefen vor der Annahme nicht und bleiben als Folgearbeit offen.

> **Wer den Status ändern darf:** der Nutzer, oder `technical-director` auf ausdrückliche Bestätigung des Nutzers. Entwurf durch `technical-director` nach Entscheidung des Nutzers vom 2026-12-14.
>
> **Nicht gelaufene Prüfschritte des Skills `/architecture-decision`:** Schritt 5.5 (Prüfung durch den Engine-Spezialisten) und Schritt 5.6 (strategische TD-Prüfung als eigener Agent) liefen nicht, weil der Entwurf ohne Agent-Werkzeug entstand. Vor Accepted mindestens `godot-specialist` prüfen lassen und danach `/architecture-review` in einer frischen Sitzung.

## Date

2026-12-14

## Last Verified

2026-12-14 — Überarbeitung nach dem Review (godot-specialist) und nach der Nutzerentscheidung zur Textgröße (EO Regel 25, AC-43); EO Regel 13, AC-18, Reederei-Identität (Namensfeld, AC-17, OQ-1), `tr-registry.yaml` und Control-Manifest Z. 194 gelesen. Zuvor am selben Tag Entwurf: APIs im installierten Godot 4.7.2 headless geprüft (siehe Engine Compatibility); das Verhalten im Browser ist nicht geprüft.

## Last Updated

2026-12-23 — Nachtrag §8: Feld `neu_gesehen` im Geräte-Speicher für „Was ist neu“ (Einstieg Regel 14). Status bleibt Accepted; vom Nutzer freigegeben am 2026-12-23.

Zuvor: 2026-12-22 — Nachtrag Bildfaktor (§2, Key Interfaces; Anlass: Auf Bildschirmen mit Gerätefaktor 2 oder 3 war die Anzeige nur halb bzw. ein Drittel so groß). Der Port meldet die Bildpixel je CSS-Pixel, der Host setzt sie als `Window.content_scale_factor`. Status bleibt Accepted; vom Nutzer freigegeben am 2026-12-22.

2026-12-22 — Nachtrag §13 Datei sichern, Datei wählen und Text kopieren (Key Interfaces, Prüfpunkte P11 bis P16; Anlass: Export und Import aus dem Menü Spielstand). Status bleibt Accepted; vom Nutzer freigegeben am 2026-12-22.

2026-12-22 — Nachtrag Klarstellung §5 (Anlass: ADR-0002 §19, Neuladen nach dem Ersetzen): „Die Seite lädt nie neu“ betrifft nur die Zurück-Geste; ein vom Host nach bestätigter Aktion angestoßenes Neuladen (Import, Update) ist erlaubt. Status bleibt Accepted; vom Nutzer freigegeben am 2026-12-22.

2026-12-20 — Nachtrag Schriftfaktor (§11; Anlass: web-plattform/story-004): Das Skript misst nur und meldet `px` und `unterstuetzt`; Formel `schrift_faktor_pm` und `schrift_system_lesbar` bildet `WebPlattform` (GDScript, ohne Browser testbar). Status bleibt Accepted; vom Nutzer freigegeben am 2026-12-20 (Option A).

2026-12-20 — Nachtrag Ende der Texteingabe (§2, §9, Key Interfaces; Anlass: identitaet/story-014 AC-3, das Namensfeld schließt auf Return, und ohne ein Signal des Skripts hatte das Gründungsblatt keinen Weg, Bestätigung oder Verlassen des HTML-Felds zu erfahren). `PlattformPort` erhält das Signal `texteingabe_beendet(grund: StringName)` mit `&"bestaetigt"` (Enter bzw. Return im `<input>`, nicht im `<textarea>`) und `&"verlassen"` (`blur`, zum Beispiel iOS „Fertig“ oder ein Tipp daneben). Das Skript entfernt das HTML-Feld dabei nicht selbst; das Blatt ruft `texteingabe_schliessen`. Der Fake `FestePlattform` erhält `beendet_einspeisen(grund: StringName)`. Umsetzung: web-plattform/story-003 (Port, Skript, Adapter, Fake), identitaet/story-014 (Anschluss des Blatts). Status bleibt Accepted; vom Nutzer freigegeben am 2026-12-20 (Option A).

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
| **Verification Required** | Siehe Abschnitt „Offene Punkte“, P1 bis P10. Jeder Punkt ist ein Gerätelauf am iPhone (Safari-Tab und Home-Screen-App) oder ein Spike. |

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
- Dateien neben dem Export, die nicht in seiner Dateiliste stehen, lädt der Service Worker von Godot nicht in den Offline-Cache (ADR-0010). Skripte im `.pck` (wie `idb_bruecke.js`, ADR-0002) sind offline vorhanden, laufen aber erst nach dem Start der Engine.
- Safari auf dem iPhone kann weder ein Canvas in Vollbild schalten noch die Ausrichtung sperren.

### Requirements

TR-karte-005, TR-karte-009, TR-karte-011, TR-oberflaeche-007, TR-oberflaeche-008, TR-oberflaeche-009, TR-oberflaeche-011, TR-oberflaeche-013, TR-identitaet-005, TR-identitaet-009, TR-einstieg-003, TR-einstieg-010, TR-zeitraffer-011, TR-zeitraffer-012 (Text siehe `tr-registry.yaml`).

## Decision

### 1. Eigene HTML-Shell und ein Plattform-Skript

- Alle Web-Presets (Spieler, Messbau, Testbau aus ADR-0003 §1) nutzen `html/custom_html_shell` mit einer Shell unter `web/shell.html`. Die Shell ist eine Kopie der Standard-Shell von 4.7.2 mit diesen Änderungen:
  - `<meta name="viewport" content="width=device-width, initial-scale=1, maximum-scale=1, user-scalable=no, viewport-fit=cover">` (`viewport-fit=cover` ist nötig, damit `env(safe-area-inset-*)` Werte über 0 liefert).
  - Ein Inline-Skript `otdPlattform` (IIFE, schützt sich gegen doppeltes Laden) mit allen Browser-Teilen dieser ADR. **Warum inline:** Gesten-Sperre (§3) und Zurück-Wächter (§5) sollen greifen, bevor die Engine startet. Laden und Kompilieren von `index.wasm` dauern Sekunden, und in dieser Zeit soll Safari weder zoomen noch zurückwischen. Ein Skript im `.pck` (Weg von `idb_bruecke.js`, ADR-0002) wäre offline zwar vorhanden, liefe aber erst nach dem Start der Engine über `JavaScriptBridge.eval`. Eine eigene Datei neben dem Export fehlte offline (ADR-0010). *(Begründung ergänzt in der Überarbeitung 2026-12-14; vorher stand nur der Offline-Cache als Grund da.)*
  - Die Platzhalter der Standard-Shell bleiben erhalten, vor allem `$GODOT_HEAD_INCLUDE` (darüber fügt der Export Manifest-Link und `apple-touch-icon` ein) und `$GODOT_CONFIG` (trägt den Eintrag `serviceWorker`). Den Service Worker registriert `index.js` selbst nach dem Start der Engine (`installServiceWorker` nach `callMain`), nicht die Shell (ADR-0010). *(Korrigiert im Review 2026-12-14, godot-specialist; vorher hieß es, die Shell habe einen Platzhalter für die Service-Worker-Registrierung.)*
- Beim Wechsel der Engine-Version wird die Shell gegen die neue Standard-Shell abgeglichen. Das ist eine Pflichtaufgabe jeder Engine-Aktualisierung.
- *Verworfen:* nur `html/head_include`. Damit lässt sich das Viewport-Meta der Standard-Shell nicht ersetzen, nur ein zweites anhängen; welches Safari dann nimmt, ist ungeprüft.

### 2. Ein Port, ein Adapter, ein Fake

- `PlattformPort` (`@abstract`, `src/host/plattform_port.gd`) liefert eine unveränderliche `PlattformLage`. Die verbindliche Fassung steht in „Key Interfaces“; diese Liste ist gleich (Review K2):
  - Signale: `lage_geaendert(lage: PlattformLage)`, `zurueck_geste()`, `texteingabe_geaendert(text: String)`, `texteingabe_beendet(grund: StringName)` (Nachtrag 2026-12-20, §9).
  - Methoden: `lage() -> PlattformLage`, `geraet_lesen(schluessel) -> String`, `geraet_schreiben(schluessel, wert) -> bool`, `texteingabe_oeffnen(art, vorgabe, rechteck: Rect2)`, `texteingabe_setzen(text)`, `texteingabe_schliessen()`, `live_ansage(text)`.
- `WebPlattform` (`src/host/web_plattform.gd`) implementiert den Port im Web-Build. `FestePlattform` (in `tests/`) liefert feste Werte für headless Tests, Golden-Run und Editor; Texteingabe und Ende der Texteingabe speist ein Test über `eingabe_einspeisen(text)` und `beendet_einspeisen(grund: StringName)` ein (Nachtrag 2026-12-20). Auf Nicht-Web-Plattformen nutzt der Host eine Desktop-Variante mit Safe Area 0, kein iOS, `reduzierte_bewegung_system = false`, Schriftfaktor 1000 ‰, `schrift_system_lesbar = false` und `ansage_ueber_host = false`.
- `PlattformLage` enthält: `safe_o`, `safe_u`, `safe_l`, `safe_r` (Godot-Bildeinheiten), `tastatur_hoehe` (Godot-Bildeinheiten), `querformat` (bool), `ist_ios` (bool), `ist_app` (bool, Home-Screen-App), `reduzierte_bewegung_system` (bool), `schrift_faktor_pm` (int, 1000 bis 2000), `schrift_system_lesbar` (bool, §11), `ansage_ueber_host` (bool, §10).
- Die Darstellung erreicht die Lage nur über einen Host-Dienst `Host.plattform()`, wie die anderen Dienste aus ADR-0003 (Key Interfaces). Kein Darstellungsknoten ruft `JavaScriptBridge`.
- **Weg der Werte:** Das Skript hält die Rohwerte in CSS-Pixeln und ruft bei jeder Änderung einen gehaltenen Callback. `WebPlattform` rechnet in Godot-Einheiten um: `godot = css × sichtbare_breite_godot / fenster_breite_css` (gleichwertig zur früheren Fassung mit `devicePixelRatio`, weil das Canvas bei `canvas_resize_policy=2` CSS-Größe × `devicePixelRatio` hat; Review-Hinweis). Die Formel ist bei `canvas_resize_policy=2` und Stretch-Modus `disabled` am Gerät zu bestätigen (P2).
- **Bildfaktor (Nachtrag 2026-12-22): 1 dp = 1 CSS-Pixel.** Das Canvas hat CSS-Größe × `devicePixelRatio`. Ohne Ausgleich wäre eine Godot-Einheit ein Gerätepixel. Das Skript meldet `["bildfaktor", devicePixelRatio, -1]` beim Anmelden des Rückrufs, bei `resize` und bei jedem Wechsel der Auflösung (`matchMedia('(resolution: …dppx)')`). Bei `resize` und Wechsel wartet es, bis die Engine das Canvas an Fenster und Faktor angepasst hat (höchstens 120 Bilder), damit die Umrechnung nie mit einer alten Breite läuft. Die eigene Meldung ist nötig, weil beim Browser-Zoom die Pixelzahl gleich bleibt und die Engine dann kein `size_changed` sendet. `PlattformPort` gibt den Wert als `bildfaktor()` und `bildfaktor_geaendert(faktor)` weiter; ohne Browser ist er 1. Der Host setzt ihn als `Window.content_scale_factor` des Hauptfensters (Stretch-Modus `disabled`), bevor er die sichtbare Größe meldet. Gezeichnet wird weiter in voller Auflösung. Die Formel oben bleibt gültig und ergibt damit das Verhältnis 1. Safe Area und Tastaturhöhe rechnet `WebPlattform` bei jeder neuen Größe aus den letzten Rohwerten noch einmal um. Der Bildfaktor ist nicht die Textgröße: §11 gilt unverändert, der Schriftfaktor läuft weiter nur über die Schriftgrößen im Theme.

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

> **Nachtrag 2026-12-22 (Klarstellung; vom Nutzer freigegeben am 2026-12-22, „1-7: Ja“).** Der Satz „Die Seite lädt nie neu“ gilt für die Zurück-Geste: Der Zurück-Wächter löst nie einen `location`-Wechsel oder ein `reload` aus. Er verbietet kein Neuladen, das der Host nach einer bestätigten Aktion ausdrücklich anstößt. Solche Fälle sind das Neuladen nach dem Ersetzen durch einen Import (ADR-0002 §19) und das Neuladen nach einem Update (ADR-0010). Das Neuladen geht nur vom Host aus, über eine Neulade-Callable seiner Eingaben (`JavaScriptBridge` nur im Host, §2). Status bleibt Accepted.

### 6. iOS- und App-Erkennung (TR-einstieg-003)

- App: `matchMedia('(display-mode: standalone)').matches || navigator.standalone === true` (Spike 3).
- iOS: `typeof navigator.standalone !== 'undefined'` (nur WebKit auf iOS und iPadOS kennt das Feld) oder `/iPhone|iPad|iPod/` im User-Agent oder (`Macintosh` im User-Agent und `navigator.maxTouchPoints > 1`). Der User-Agent allein reicht nicht, weil er eingefroren ist.
- `ist_ios` steuert nur Texte (Anleitung „Zum Home-Bildschirm“), nie Spiellogik oder Speicherwege. Eine falsche Erkennung kostet also höchstens einen unpassenden Hinweistext.

### 7. Reduzierte Bewegung (TR-karte-011, TR-zeitraffer-011)

- Das Skript liest `matchMedia('(prefers-reduced-motion: reduce)')` und meldet Änderungen live über den `change`-Listener.
- **Kandidat für den Gerätelauf:** `DisplayServer.accessibility_should_reduce_animation()`.
- Den wirksamen Wert bildet die Darstellung nach EO Regel 24 aus Feld (System / An / Aus) und `reduzierte_bewegung_system`, wie ADR-0007 Abschnitt 8 es vorgibt. Karte und Zeitraffer lesen nur den wirksamen Wert.

### 8. Geräte-Speicher (TR-oberflaeche-013)

- `localStorage` unter dem Schlüssel `otd.geraet.v1`, Inhalt ein JSON-Objekt mit Version, z. B. `{"v":1,"bewegung_reduzieren":"system","textgroesse":100,"neu_gesehen":"0.1.0"}`. `textgroesse` ist eine ganze Prozentzahl und steht nur da, wenn das Feld „Textgröße“ existiert (§11).
- **Ausnahme von Control-Manifest Z. 194 (Review K1).** Die Regel „Nie `localStorage` für Plätze, Journal oder kleine Einträge“ stammt aus ADR-0002 Alternative 2 und gilt für Spielstand-Daten. Ihre Gründe sind: kein atomarer Wächter, Größe und Dauerhaftigkeit unbelegt. Für Geräte-Einstellungen tragen diese Gründe nicht:
  1. Sie sind kein Spielstand. TR-oberflaeche-013 verlangt sie ausdrücklich getrennt vom Spielstand.
  2. Es gibt einen einzigen Eintrag, der als Ganzes ersetzt wird. Ein Wächter ist nicht nötig; zwei Fenster überschreiben sich höchstens die letzte Wahl.
  3. Verlust ist ein erlaubter Zustand: Fehlt der Eintrag, gilt die Vorgabe. Dauerhaftigkeit muss also nicht belegt sein.
  4. Der Eintrag ist kleiner als 200 Byte.
  Die Ausnahme gilt nur für den Schlüssel `otd.geraet.v1` und nur über `PlattformPort.geraet_lesen` und `geraet_schreiben`. Für alles, was zum Spielstand gehört, gilt Z. 194 weiter. Beim Accepted braucht das Control-Manifest einen Nachtrag, sonst meldet jede Story-Prüfung einen Verstoß.
- `geraet_schreiben` gibt `false` zurück, wenn `setItem` eine Ausnahme wirft (Speicher voll, privater Modus, Speicher gesperrt). Die Oberfläche hält die Wahl dann im Arbeitsspeicher bis zum Neuladen und zeigt „Gilt nur bis zum Neuladen.“.
- Fehlt ein Feld oder ist es ungültig, gilt seine Vorgabe: „System“ für `bewegung_reduzieren`, der Startwert nach EO Regel 25 für `textgroesse`. Fehlt `neu_gesehen` oder ist es ungültig, gilt „nichts gemerkt“ (Einstieg Regel 14).
- Der Geräte-Speicher ist getrennt von `SpeicherPort` (ADR-0002): kein Platz, kein Journal, nicht im Export, nicht in der Welt-Datei; „Neue Welt“ und Import lassen ihn unberührt.
- Tab und Home-Screen-App haben getrennten Speicher (Spike 3). Das passt zur Lesezeile „Gilt nur auf diesem Gerät.“; die Wahl wird im jeweils anderen Kontext neu getroffen.
- *Verworfen:* eigene IndexedDB-Datenbank (asynchron und mehr Code für einen einzigen Wert) und `user://` (`FileAccess.close()` bestätigt nichts, Spike 3).

### 9. Bildschirmtastatur und Texteingabe (TR-oberflaeche-009, TR-identitaet-005, TR-identitaet-009)

- `html/experimental_virtual_keyboard=false` bleibt. Eine Tastatur erscheint nur für zwei Felder: das Namensfeld des Gründungsblatts und „Import als Text“ (EO Regel 13, AC-18). TR-oberflaeche-009 nennt nur „Import als Text“; siehe „Nutzerentscheidung nötig: W4“ unten.
- Für beide legt das Skript auf `texteingabe_oeffnen` ein echtes HTML-Feld (`<input>` bzw. `<textarea>`) über das Canvas, an die Stelle, die die Oberfläche angibt. Das liefert die native iOS-Tastatur mit Umlauten, automatischem `’`, Diktat und Einfügen. Das Namensfeld trägt `autocapitalize="words"`, `autocorrect="off"` und `spellcheck="false"` (Reederei-Identität: Großschreibung am Wortanfang, ohne Autokorrektur).
- Bei `texteingabe_schliessen` entfernt das Skript das Feld und ruft `canvas.focus()`, damit Tasten wieder bei Godot ankommen (§10, Tasten). Godots eigenes IME-Element ruft beim `blur` ebenfalls `canvas.focus()`. Ob ein Tipp aufs Canvas das HTML-Feld dadurch ungewollt schließt, prüft P6.
- Jede `input`-Änderung geht als Text an GDScript. Die Identität wendet `name_live` an (ADR-0011) und schreibt das Ergebnis zurück ins Feld. „Import als Text“ übernimmt den Text ohne Filter.
- **Ende der Texteingabe (Nachtrag 2026-12-20, vom Nutzer freigegeben am 2026-12-20, Option A; Anlass identitaet/story-014 AC-3).** Das Skript meldet, wenn der Spieler die Eingabe beendet, über das Signal `texteingabe_beendet(grund: StringName)` des Ports:
  - `&"bestaetigt"`: Enter bzw. Return im `<input>` (Namensfeld). Im `<textarea>` („Import als Text“) erzeugt Enter eine neue Zeile und meldet nichts.
  - `&"verlassen"`: Das Feld verliert den Fokus (`blur`), zum Beispiel durch „Fertig“ auf der iOS-Tastatur oder einen Tipp daneben; das gilt für beide Arten.
  - Das Skript entfernt das HTML-Feld in keinem der beiden Fälle selbst. Ob und wann es geschlossen wird, entscheidet die Oberfläche; sie ruft dafür `texteingabe_schliessen`.
  - Der Fake `FestePlattform` speist das Signal mit `beendet_einspeisen(grund: StringName)` ein.
- `tastatur_hoehe` kommt aus `window.innerHeight − visualViewport.height − visualViewport.offsetTop` bei `visualViewport.resize`. Das Blatt rückt darüber, „Reederei gründen“ bleibt sichtbar.
- **Kandidat für den Gerätelauf:** `LineEdit` mit `experimental_virtual_keyboard=true` und `DisplayServer.virtual_keyboard_get_height()`. Das GDD nennt das HTML-Feld als Rückweg; diese ADR macht es zum Hauptweg, weil es auf iOS weniger ungeprüfte Teile hat. Ändert der Spike dieses Urteil, wird die ADR vor Accepted angepasst.

### 10. Zugänglichkeit und AccessKit (TR-zeitraffer-012)

- Die Darstellung setzt `accessibility_name` (String) an den Controls in allen Builds; Namen sind keine Live-Ansage. `Control.accessibility_live` hat seit 4.7 den Typ `AccessibilityServer.AccessibilityLiveMode` (Werte Off, Polite, Assertive; Control-Manifest Z. 408). Die Methoden zu reduzierter Bewegung und Vorleser liegen weiter an `DisplayServer`, nicht an `AccessibilityServer`.
- **Genau ein Kanal je Build (Review K3).** TR-zeitraffer-012 verlangt, dass der Lauf-Satz genau einmal angesagt wird. `PlattformLage.ansage_ueber_host` legt den Kanal fest:
  - **Web (`true`):** Die Shell hält eine ARIA-Live-Region (`<div aria-live="polite">`, visuell versteckt). Die Darstellung ruft für den Lauf-Satz genau einmal `Host.plattform().live_ansage(text)`; der Adapter schreibt den Satz in die Region. Das Control des Lauf-Satzes trägt `accessibility_live` = Off.
  - **Desktop (`false`):** Das Control trägt `accessibility_live` = Polite; `live_ansage` tut nichts.
  - Beide Kanäle zugleich gibt es in keinem Build. Belegt P7, dass AccessKit im Web mit VoiceOver spricht, wechselt der Web-Build per Nachtrag auf `ansage_ueber_host = false`, und die Region entfällt.
- **Leertaste und Escape (Review K4, TR-zeitraffer-012).** Welche Taste was bewirkt (Leertaste und Escape beenden den Lauf, Escape schließt Halbblatt und Logbuch) und der Fokusring gehören der Darstellung (ADR-0007, Abschnitt „Doppelter Fokus“). Diese ADR sichert nur den Weg der Tasten im Web: Godot hängt seine Tastatur-Listener an das Canvas, nicht an `window`. Tasten kommen also nur an, wenn das Canvas den Fokus hat. Deshalb tragen alle Web-Presets `html/focus_canvas_on_start=true` (Probe-Export: `focusCanvas:true`), und das Skript ruft `canvas.focus()` nach jedem Schließen des HTML-Felds (§9). Das Canvas füllt die Seite, die Seite scrollt nicht; die Leertaste hat damit keine Browser-Wirkung. P10 prüft das.

### 11. Schriftskalierung bis 200 % (TR-einstieg-010)

- Ein Messelement mit `font: -apple-system-body` gibt in Safari die Größe der iOS-Textgröße (Dynamic Type) an. Das Skript bildet `schrift_faktor_pm = clamp(round(groesse_px / 17 × 1000), 1000, 2000)`; 17 px ist die iOS-Grundgröße „Body“.
- **Nachtrag 2026-12-20 (web-plattform/004, Nutzerentscheidung): Formel und Lesbarkeit im Adapter.** Das Skript misst nur und meldet `["schrift", {px, unterstuetzt}, -1]`: `px` ist die gemessene Größe des Messelements, `unterstuetzt` ist `CSS.supports('font', '-apple-system-body')`. Es meldet beim Anmelden des Rückrufs und danach nur bei geänderten Werten (`resize` per `requestAnimationFrame` gedrosselt). `WebPlattform` bildet daraus `schrift_faktor_pm` mit derselben Formel (erst auf 1000 bis 2000 klammern, dann runden) und setzt `schrift_system_lesbar`: wahr nur auf iOS, nur bei `unterstuetzt` und nur, solange `SCHRIFT_P8_BESTAETIGT` (in `src/host/web_plattform.gd`) wahr ist; diese Konstante bleibt `false` bis zum Nachtrag nach P8. Wo dieser Abschnitt unten „das Skript bildet“ oder „das Skript setzt“ sagt, gilt seit diesem Nachtrag: der Adapter. Grund: Die Regel liegt damit in GDScript und ist ohne Browser testbar; das Skript bleibt reine Messung.
- Die Darstellung multipliziert nur Schriftgrößen im Theme mit dem Faktor, nicht `content_scale_factor`, denn Karte und Leiste sollen nicht mitwachsen.
- **Lesbarkeit.** Ein Messelement liefert immer eine Zahl, auch wenn Dynamic Type es nicht erreicht. Das Skript kann zur Laufzeit also nicht erkennen, ob die Zahl der Systemeinstellung folgt. Ob die Systemgröße lesbar ist, ist deshalb eine feste Aussage je Plattform aus dem Gerätelauf P8: Das Skript setzt `schrift_system_lesbar = true` nur auf iOS, nur wenn `CSS.supports('font', '-apple-system-body')` gilt, und erst nachdem P8 den Messweg bestätigt hat (Nachtrag). Bis dahin ist der Wert überall `false`. Ist er `false`, liefert der Adapter `schrift_faktor_pm = 1000`.
- **Ersatzweg Feld „Textgröße“** (Nutzerentscheidung 2026-12-14; EO Regel 25, AC-43, Tuning Knob `textgroesse_stufen`). Ist `schrift_system_lesbar` falsch, zeigt das Sheet „Darstellung“ unter „Bewegung reduzieren“ das Feld „Textgröße“. Ist er wahr, gibt es das Feld nicht.
  - Stufen von 100 bis 200 %, nie unter 100 %. Die Stufen selbst kommen aus dem Tuning Knob `textgroesse_stufen` (Stand GDD: 100, 115, 130, 150, 175, 200); diese ADR legt nur die Spanne fest.
  - Die Wahl liegt im Geräte-Speicher (§8) unter `textgroesse`. Fehlt der Eintrag oder ist er keine Stufe, gilt der Startwert nach Regel 25. Scheitert das Schreiben, gilt die Wahl bis zum Neuladen (wie bei „Bewegung reduzieren“).
  - Den wirksamen Faktor bildet die Darstellung aus Feld, `schrift_system_lesbar` und `schrift_faktor_pm`, wie bei der reduzierten Bewegung (ADR-0007 Abschnitt 8). Abrunden auf eine Stufe und die Grenze 200 % gehören der Darstellung, nicht dem Adapter; der Adapter liefert nur den Rohwert mit der Klammer 1000 bis 2000 ‰.
  - Der Faktor wirkt auf alle Schriftrollen der Oberfläche und auf den Text der Textkarte des Einstiegs (Regel 25).
- Außerhalb von iOS ist der Faktor 1000 ‰ und `schrift_system_lesbar = false`; dort steht also das Feld „Textgröße“.

### 12. Querformat (TR-oberflaeche-011)

- `querformat = sichtbare_breite > sichtbare_hoehe` aus `get_viewport().get_visible_rect()` in GDScript, neu bei `size_changed`. Dafür braucht es kein JavaScript; der Adapter übernimmt den Wert nur in die Lage.
- Die Oberfläche legt den Vollbild-Hinweis über alles und sperrt die Eingabe über die zentrale Eingabe-Sperre (EO). Die Simulation läuft weiter, Sheets und Wahl bleiben.
- Das Manifest setzt `orientation: portrait` (ADR-0010). iOS beachtet das nicht; der Hinweis ist deshalb Pflicht.

### 13. Datei sichern, Datei wählen und Text kopieren

> **Nachtrag 2026-12-22**, vom Nutzer freigegeben am 2026-12-22 (Weg A: HTML-Element über dem Eintrag; Teilen-Menü zuerst, Download als Rückfall). Status bleibt Accepted.

- **Warum ein HTML-Element:** Browser erlauben Teilen, Zwischenablage und Dateiauswahl nur als Folge einer Nutzergeste. Godot verarbeitet Eingaben erst im nächsten Bild; ob ein Aufruf von dort noch als Geste gilt, ist auf dem iPhone nicht gemessen. Verworfen: ein Listener auf dem Canvas (B) und der Aufruf aus GDScript (C). Es gibt keinen stillen Rückfall auf C: Fehlt das Element, meldet der Eintrag „nicht geklappt“.
- Die Oberfläche meldet dem Port beim Zeichnen eines Eintrags eine **Tippfläche** an: Kennung, Art, Rechteck und Inhalt. Das Skript legt dafür ein durchsichtiges HTML-Element über das Canvas. Der Inhalt liegt vor dem Tipp bereit; im Tipp wird nichts kodiert.
- Arten: `datei_sichern`, `text_kopieren`, `datei_waehlen`.
- **`datei_sichern`:** Kann der Browser die Datei teilen (`navigator.canShare` mit `files`), öffnet das Skript das Teilen-Menü. Sonst lädt es die Datei über einen `<a download>`-Link herunter.
- **`text_kopieren`:** `navigator.clipboard.writeText`, im Ereignis aufgerufen.
- **`datei_waehlen`:** Das Element ist ein `<input type="file">` ohne `accept`, damit iOS die Endung `.otd` nicht ausgraut. Vor dem Lesen prüft das Skript die Größe gegen eine Grenze aus den Daten; zu große Dateien meldet es als `zu_gross`.
- Das Ergebnis kommt als Signal: `ok`, `abgebrochen`, `gescheitert` oder `zu_gross`. „Abgebrochen“ ist kein Fehler und setzt keine Kerbe. Beim Download meldet `ok` nur, dass er angestoßen wurde; ob die Datei gespeichert ist, erfährt die Seite nicht.
- Die Oberfläche entfernt die Tippfläche beim Schließen des Sheets, unter einem Dialog und solange der Eintrag gesperrt ist. Beim Scrollen und Drehen meldet sie das neue Rechteck.
- Der Inhalt verlässt das Gerät nur durch die Wahl des Spielers im Teilen-Menü.

### Key Interfaces

```gdscript
# src/host/plattform_port.gd
@abstract
class_name PlattformPort extends RefCounted
signal lage_geaendert(lage: PlattformLage)
# Nachtrag 2026-12-22 (§2):
signal bildfaktor_geaendert(faktor: float)
func bildfaktor() -> float                                          # Bildpixel je CSS-Pixel, > 0; ohne Browser 1
signal zurueck_geste()
signal texteingabe_geaendert(text: String)
# Nachtrag 2026-12-20 (§9): grund ist &"bestaetigt" (Enter im <input>) oder &"verlassen" (blur);
# das Skript entfernt das Feld nicht selbst, die Oberfläche ruft texteingabe_schliessen().
signal texteingabe_beendet(grund: StringName)
@abstract func lage() -> PlattformLage
@abstract func geraet_lesen(schluessel: String) -> String          # "" wenn fehlt
@abstract func geraet_schreiben(schluessel: String, wert: String) -> bool
@abstract func texteingabe_oeffnen(art: StringName, vorgabe: String, rechteck: Rect2) -> void
@abstract func texteingabe_setzen(text: String) -> void
@abstract func texteingabe_schliessen() -> void
@abstract func live_ansage(text: String) -> void                  # wirkt nur bei lage().ansage_ueber_host (§10)
# Nachtrag 2026-12-22 (§13):
signal tippflaeche_gedrueckt(kennung: int, gedrueckt: bool)
signal tippflaeche_ergebnis(kennung: int, ergebnis: StringName, daten: PackedByteArray)  # daten nur bei datei_waehlen
@abstract func tippflaeche_setzen(kennung: int, art: StringName, rechteck: Rect2, name: String, inhalt: PackedByteArray) -> bool
@abstract func tippflaeche_bewegen(kennung: int, rechteck: Rect2) -> void
@abstract func tippflaeche_entfernen(kennung: int) -> void
```

`PlattformLage` ist ein `RefCounted` mit nur lesbaren Feldern (Liste in §2, einschließlich `schrift_system_lesbar` und `ansage_ueber_host`). Die genaue Signatur legt die Story fest; Einheiten und Felder sind hier verbindlich.

## Nutzerentscheidung nötig: W4, Namensfeld gegen TR-oberflaeche-009 (Review K5)

**Befund.** TR-oberflaeche-009 (`tr-registry.yaml`, angelegt 2026-12-06) lautet: „Keine Bildschirmtastatur außer bei ‚Import als Text‘.“ Das GDD ist weiter: EO Regel 13 nennt seit dem Nachzug vom 2026-12-08 (`interaction-patterns.md` E7, PB-OQ-1, Entscheidung des Nutzers) zwei Felder mit Tastatur, „Import als Text“ und den Namen im Gründungsblatt; AC-18 sagt dasselbe. Reederei-Identität verlangt das Namensfeld mit Tastatur (AC-17) und nennt das HTML-Feld als Ersatzweg (OQ-1). Der Widerspruch W4 besteht also nur noch zwischen dem Text der Registry und dem GDD. Auch die Fundstellen der TR („EO L83, AC-18 L540“) sind veraltet.

**Optionen.**
- **(a) TR an das GDD angleichen (empfohlen).** Neuer Wortlaut etwa: „Keine Bildschirmtastatur außer bei ‚Import als Text‘ und im Namensfeld des Gründungsblatts. Beträge gehen über Stufen-Chips, Häfen über die Karte.“ Kein GDD ändert sich; §9 deckt die TR dann ganz.
- **(b) TR behalten, Namensfeld ohne Tastatur.** Etwa Namen aus Vorschlägen zum Antippen. Das ändert Reederei-Identität und EO Regel 13 und nimmt die Nutzerentscheidung vom 2026-12-08 zurück.
- **(c) Offen lassen und die ADR trotzdem annehmen.** Dann steht die ADR im Widerspruch zu einer aktiven TR, und jede Story-Prüfung meldet ihn. Nicht empfohlen.

**Empfehlung: (a).** Die TR ist aus dem GDD abgeleitet, und die Design-Entscheidung ist schon gefallen; nur die Ableitung ist nicht nachgezogen. (a) ist eine reine Korrektur der Registry ohne Folgen für Design oder Code. Ob das Namensfeld als HTML-Feld oder als `LineEdit` gebaut wird, berührt die TR nicht: Sie regelt, wo eine Tastatur erscheint, nicht womit. Das entscheidet P6.

**Wer und wann.** Der Nutzer entscheidet. Die Änderung der Registry gehört nicht in diese ADR (etwa über `/architecture-review`). Vor Accepted muss die Entscheidung gefallen sein.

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
- Die ARIA-Live-Region ist eine zweite Zugänglichkeitsschicht neben AccessKit; je Build spricht nur eine (§10).
- Auf iOS steht das Feld „Textgröße“, bis P8 den Messweg bestätigt; Spieler stellen die Größe dann selbst ein, statt dass sie der Systemeinstellung folgt.

### Neutral
- Die Desktop-Variante bleibt einfach (feste Werte), weil das Referenzgerät das iPhone ist.

## Risks

- **iOS-Safari zoomt trotz Sperre** (z. B. Doppeltipp auf Text außerhalb des Canvas). *Gegenmaßnahme:* Canvas füllt die ganze Seite, Gerätelauf P1.
- **Zurück-Wischen im Safari-Tab zeigt eine Vorschau der vorigen Seite**, auch wenn der Wächter greift. *Gegenmaßnahme:* Gerätelauf P4; ist die Vorschau störend, empfiehlt die Anleitung die Home-Screen-App.
- **Dynamic Type erreicht das Messelement nicht.** *Gegenmaßnahme:* Feld „Textgröße“ (§11; Nutzerentscheidung 2026-12-14, EO Regel 25). Es gilt, bis P8 das Gegenteil belegt.
- **AccessKit spricht im Web nicht.** *Gegenmaßnahme:* ARIA-Live-Region (§10).
- **Doppelte Ansage, falls AccessKit im Web doch spricht.** *Gegenmaßnahme:* ein Kanal je Build (§10), `accessibility_live` = Off im Web; P7 prüft beide Kanäle.
- **Leertaste und Escape erreichen Godot nicht**, weil das Canvas den Fokus verloren hat. *Gegenmaßnahme:* `focus_canvas_on_start`, `canvas.focus()` nach dem HTML-Feld (§9, §10); P10.
- **`localStorage` im Tab wird nach 7 Tagen ohne Besuch gelöscht** (ungeprüft). *Gegenmaßnahme:* Fehlt der Eintrag, gilt „System“; das ist ein erlaubter Zustand.

## Offene Punkte (Prüfvorgabe: ein Plattform-Spike am iPhone, Safari-Tab und Home-Screen-App)

| Nr | Frage | Prüfweg |
|---|---|---|
| P1 | Sperren `touch-action` und die Gesten-Handler Pinch, Doppeltipp-Zoom und Pull-to-Refresh vollständig? | Gerätelauf, je Geste 10 Versuche |
| P2 | Stimmt die Umrechnung CSS-px in Godot-Einheiten (§2) bei `canvas_resize_policy=2`? Liefert `env(safe-area-inset-*)` mit `viewport-fit=cover` Werte über 0, im Tab und in der App? Liefert `DisplayServer.get_display_safe_area()` dasselbe? | Gerätelauf mit Anzeige beider Werte |
| P3 | Wird `lage_geaendert` bei Drehen und beim Ein- und Ausfahren der Safari-Leiste ausgelöst? | Gerätelauf |
| P4 | Fängt der Wächter das Zurück-Wischen im Tab, ohne die Seite zu verlassen? Entsteht er erst nach einer Nutzeraktion zuverlässig? | Gerätelauf, 10 Versuche; zusätzlich Android-Zurück-Taste, falls ein Gerät da ist |
| P5 | Meldet `matchMedia('(prefers-reduced-motion: reduce)')` Änderungen live? Was liefert `DisplayServer.accessibility_should_reduce_animation()` im Web? | Gerätelauf, Systemeinstellung umschalten |
| P6 | HTML-Feld: Umlaute, `’`, Einfügen von 30 Zeichen, Diktat; stimmt `tastatur_hoehe` aus `visualViewport`? Wirken `autocapitalize="words"` und `autocorrect="off"`? **`canvas.focus()`:** Schließt ein Tipp aufs Canvas das HTML-Feld ungewollt (Godots IME-Element ruft beim `blur` `canvas.focus()`)? Kommen nach dem Schließen Tasten wieder bei Godot an? Gegenprobe `LineEdit` mit `experimental_virtual_keyboard=true`. | Spike (TR-identitaet-005 verlangt ihn vor dem Bau) |
| P7 | Mit `ansage_ueber_host = true` (Region an, `accessibility_live` = Off): Spricht VoiceOver den Lauf-Satz genau einmal? Gegenprobe mit beiden Kanälen an: Spricht AccessKit im Web, also doppelt? Nur wenn AccessKit allein genau einmal spricht, wechselt der Web-Build per Nachtrag. | Gerätelauf mit VoiceOver |
| P8 | Ändert sich die berechnete Größe von `font: -apple-system-body` mit der iOS-Textgröße bis zur größten Stufe? Nur bei Ja gilt `schrift_system_lesbar = true` auf iOS; sonst bleibt das Feld „Textgröße“. | Gerätelauf, drei Stufen |
| P9 | Wirft `localStorage.setItem` im privaten Modus von Safari, und bleibt der Wert in der App über einen Neustart? | Gerätelauf |
| P10 | Leertaste und Escape mit Hardware-Tastatur (iPhone oder iPad mit Bluetooth-Tastatur, ersatzweise Safari auf dem Mac): Kommen beide nach dem Start und nach dem Schließen des HTML-Felds bei Godot an? Scrollt die Leertaste die Seite nicht, und löst Escape keine Browser-Wirkung aus? | Gerätelauf |
| P11 | Öffnet das Teilen-Menü aus dem Tipp auf die Tippfläche (§13), und nimmt es eine `.otd`-Datei an? Nicht gemessen. | Gerätelauf |
| P12 | Kopiert `clipboard.writeText` einen Text von etwa 12 500 Zeichen vollständig? Nicht gemessen. | Gerätelauf |
| P13 | Öffnet das `<input type="file">` die Dateiauswahl, und ist eine `.otd`-Datei wählbar? Nicht gemessen. | Gerätelauf |
| P14 | Funktioniert der Download-Link in der Home-Screen-App, falls Teilen fehlt? Nicht gemessen. | Gerätelauf |
| P15 | Gegenprobe zu Weg C: Geht derselbe Aufruf aus dem nächsten Bild, und ab welcher Verzögerung nicht mehr? Nicht gemessen. | Gerätelauf |
| P16 | Meldet die Seite nach Teilen-Menü oder Dateiauswahl `hidden`, und lädt iOS sie dabei neu? Nicht gemessen. | Gerätelauf |

## GDD Requirements Addressed

| GDD System | Requirement | How This ADR Addresses It |
|------------|-------------|--------------------------|
| karte-und-netzdarstellung.md | TR-karte-005: Zoom, Doppeltipp, Pull-to-Refresh, Zurück-Wischen gesperrt | §3 und §5 |
| karte-und-netzdarstellung.md | TR-karte-009: `safe_o`, `safe_u` vom Host | §2, §4 |
| karte-und-netzdarstellung.md | TR-karte-011: wirksamer Wert der reduzierten Bewegung | §7 |
| zeitraffer-rueckkehr-logbuch.md | TR-zeitraffer-011: Systemeinstellung `prefers-reduced-motion` | §7 |
| zeitraffer-rueckkehr-logbuch.md | TR-zeitraffer-012: Live-Region einmal ansagen; Leertaste und Escape | §10: ein Kanal je Build; Weg der Tasten über den Canvas-Fokus. Was die Tasten bewirken, regelt ADR-0007 („Doppelter Fokus“) |
| entscheidungs-oberflaeche.md | TR-oberflaeche-007: Safe-Area-Maße | §4 |
| entscheidungs-oberflaeche.md | TR-oberflaeche-008: Systemgeste Zurück | §5 |
| entscheidungs-oberflaeche.md | TR-oberflaeche-009: keine Tastatur außer „Import als Text“ | §9 deckt EO Regel 13 und AC-18 (Import als Text und Namensfeld). Der Registry-Text weicht davon ab: Nutzerentscheidung W4 offen |
| entscheidungs-oberflaeche.md | TR-oberflaeche-011: Querformat-Hinweis ohne Eingabe | §12 |
| entscheidungs-oberflaeche.md | TR-oberflaeche-013: Geräte-Speicher mit Rückfall bis zum Neuladen | §8 (mit begründeter Ausnahme von Control-Manifest Z. 194) |
| entscheidungs-oberflaeche.md | EO Regel 25, AC-48 (Regel 25): Feld „Textgröße“, Stufen 100 bis 200 %, Geräte-Speicher, nur wenn die Systemgröße nicht lesbar ist (Nutzerentscheidung 2026-12-14; noch keine TR) | §8, §11 |
| reederei-identitaet.md | TR-identitaet-005: Texteingabe mit Umlauten und `’` | §9, Spike P6 |
| reederei-identitaet.md | TR-identitaet-009: Tastaturhöhe bzw. Visual Viewport | §9 |
| einstieg.md | TR-einstieg-003: Tab gegen App, iOS gegen andere | §6 |
| einstieg.md | TR-einstieg-010: Schrift bis 200 % | §11, mit Ersatzweg Feld „Textgröße“ |

## Performance Implications

- **CPU**: Nur bei Ereignissen (Drehen, Tastatur, Einstellung); kein Abfragen je Bild.
- **Memory**: Vernachlässigbar.
- **Load Time**: Inline-Skript unter 10 KB (Schätzung).
- **Network**: Keine Wirkung.

## Migration Plan

Kein Bestandscode. Die Spikes bleiben unverändert.

**Rollback plan**: Jeder Teil hat einen Rückfall (Godot-Kandidat oder Design-Rückfall); ein Teil lässt sich ersetzen, ohne den Port zu ändern.

## Validation Criteria

- P1 bis P10 am iPhone gelaufen und in einer Spike-Notiz festgehalten; erst danach ist Accepted sinnvoll.
- AC-Vorschlag „Fake“: Mit `FestePlattform` und `safe_o = 47` setzt die Karte `massstab_ue` neu, ohne Übergang.
- AC-Vorschlag „Geräte-Speicher scheitert“: Liefert `geraet_schreiben` false, wirkt die Wahl sofort, und die Lesezeile lautet „Gilt nur bis zum Neuladen.“.
- AC-Vorschlag „Textgröße“ (EO AC-48): Mit `FestePlattform`, `schrift_system_lesbar = false` und leerem Geräte-Speicher zeigt „Darstellung“ das Feld „Textgröße“ mit 100 %; mit `schrift_system_lesbar = true` gibt es das Feld nicht.
- AC-Vorschlag „Ein Kanal“: Mit `FestePlattform` und `ansage_ueber_host = true` trägt das Control des Lauf-Satzes `accessibility_live` = Off, und `live_ansage` wird je Lauf genau einmal gerufen; mit `false` trägt es Polite, und `live_ansage` wird nicht gerufen.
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

## Überarbeitung 2026-12-14

Überarbeitung durch `technical-director` nach dem Review oben; Nutzervorgabe vom 2026-12-14: alle Empfehlungen übernehmen. Status bleibt **Proposed**.

- **K1 (`localStorage` gegen Control-Manifest Z. 194):** §8 nennt die Regel und begründet die Ausnahme für `otd.geraet.v1`. Der Nachtrag-Text fürs Manifest folgt beim Accepted; diese ADR ändert das Manifest nicht.
- **K2 (§2 gegen Key Interfaces):** §2 listet jetzt dieselben Signale und Methoden wie „Key Interfaces“, einschließlich `rechteck`, `texteingabe_setzen`, `live_ansage` und `texteingabe_geaendert`.
- **K3 (doppelte Ansage):** §10 legt einen Kanal je Build fest, gesteuert über das neue Feld `PlattformLage.ansage_ueber_host`. Der Typ heißt `AccessibilityServer.AccessibilityLiveMode`. P7 prüft beide Kanäle.
- **K4 (Leertaste und Escape):** §10 sichert den Weg der Tasten im Web (Canvas-Fokus, `focus_canvas_on_start`, `canvas.focus()` nach dem HTML-Feld). Was die Tasten bewirken, bleibt bei ADR-0007. Neuer Prüfpunkt P10.
- **K5 / W4:** als offener Punkt „Nutzerentscheidung nötig“ mit Empfehlung (a) eingetragen. Nicht selbst entschieden, kein GDD geändert.
- **Hinweise:** `canvas.focus()` als Prüfpunkt in P6; Begründung des Inline-Skripts in §1 und in den Constraints ergänzt; kürzere Umrechnungsformel in §2; Namensfeld mit `autocapitalize` und `autocorrect` in §9.
- **Nutzerentscheidung 2026-12-14 (Textgröße):** §11 ersetzt den „Rückfall“ durch den beschlossenen Ersatzweg nach EO Regel 25 und AC-43: Feld „Textgröße“ nur, wenn die Systemgröße nicht lesbar ist, Stufen 100 bis 200 %, Wahl im Geräte-Speicher (§8, Feld `textgroesse`). Neues Feld `PlattformLage.schrift_system_lesbar`; Lesbarkeit ist eine feste Aussage je Plattform aus P8, keine Laufzeiterkennung.
- **Weiter offen:** P1 bis P10 (Gerätelauf bzw. Spike P6); W4 (Nutzerentscheidung); danach `/architecture-review` in frischer Sitzung.
