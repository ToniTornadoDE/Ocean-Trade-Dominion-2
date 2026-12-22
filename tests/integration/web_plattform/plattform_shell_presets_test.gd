## Web-Plattform Story 002: eigene HTML-Shell `web/shell.html` und `html/custom_html_shell` in allen Web-Presets
## (ADR-0009 §1, ADR-0003 §1; AC-1 bis AC-3). Liest `export_presets.cfg` und die Shell als Text. Der Browser-Teil (AC-4)
## läuft über das Playwright-Plugin und liegt in `production/qa/evidence/web-plattform-002-evidence.md`.
extends GdUnitTestSuite

const PRESETS_PFAD: String = "res://export_presets.cfg"
const SHELL_PFAD: String = "res://web/shell.html"
const SHELL_ERWARTET: String = "res://web/shell.html"
const VIEWPORT_META: String = '<meta name="viewport" content="width=device-width, initial-scale=1, maximum-scale=1, user-scalable=no, viewport-fit=cover">'
const PLATZHALTER: PackedStringArray = [
	"$GODOT_PROJECT_NAME", "$GODOT_SPLASH_COLOR", "$GODOT_HEAD_INCLUDE", "$GODOT_SPLASH_CLASSES", "$GODOT_SPLASH",
	"$GODOT_URL", "$GODOT_CONFIG", "$GODOT_THREADS_ENABLED",
]
const PRESET_NAMEN: PackedStringArray = ["Spieler", "Messbau", "Testbau"]
## ADR-0009 schätzt „unter 10 KB“. Mit den Tippflächen aus §13 sind es 12,2 KB (web-plattform/010),
## mit der Meldung des Bildfaktors aus §2 13,1 KB.
const SKRIPT_GRENZE_BYTES: int = 14 * 1024


func _shell() -> String:
	return FileAccess.get_file_as_string(SHELL_PFAD)


## Der Inhalt des Inline-Skripts `otdPlattform`, vom Marker bis zum schließenden Skript-Tag.
func _plattform_skript() -> String:
	var shell: String = _shell()
	var anfang: int = shell.find("<script id=\"otd-plattform\">")
	assert_int(anfang).is_greater_equal(0)
	var ende: int = shell.find("</script>", anfang)
	assert_int(ende).is_greater(anfang)
	return shell.substr(anfang, ende - anfang)


func _web_presets() -> Array[Dictionary]:
	var cfg: ConfigFile = ConfigFile.new()
	assert_int(cfg.load(PRESETS_PFAD)).is_equal(OK)
	var ergebnis: Array[Dictionary] = []
	for abschnitt: String in cfg.get_sections():
		if abschnitt.ends_with(".options") or cfg.get_value(abschnitt, "platform", "") != "Web":
			continue
		ergebnis.append({
			"name": cfg.get_value(abschnitt, "name", ""),
			"optionen": cfg.get_value(abschnitt + ".options", "html/custom_html_shell", "<fehlt>"),
			"tastatur": cfg.get_value(abschnitt + ".options", "html/experimental_virtual_keyboard", "<fehlt>"),
		})
	return ergebnis


func test_shell_datei_existiert() -> void:
	assert_bool(FileAccess.file_exists(SHELL_PFAD)).is_true()


func test_viewport_meta_genau_einmal_und_wortgleich() -> void:
	var shell: String = _shell()
	assert_int(shell.count(VIEWPORT_META)).is_equal(1)
	assert_int(shell.count('name="viewport"')).is_equal(1)


func test_alle_platzhalter_der_standard_shell_bleiben() -> void:
	var shell: String = _shell()
	for platzhalter: String in PLATZHALTER:
		assert_bool(shell.contains(platzhalter)).override_failure_message("Platzhalter fehlt: " + platzhalter).is_true()


func test_kopf_kommentar_nennt_quellversion_und_abgleich() -> void:
	var shell: String = _shell()
	var kopf: String = shell.substr(0, shell.find("<html"))
	assert_bool(kopf.contains("4.7.2")).is_true()
	assert_bool(kopf.contains("godot.html")).is_true()
	assert_bool(kopf.to_lower().contains("abgleich")).is_true()


func test_plattform_skript_schuetzt_gegen_doppeltes_laden() -> void:
	var skript: String = _plattform_skript()
	assert_bool(skript.contains("(function")).is_true()
	assert_bool(skript.contains("if (window.otdPlattform)")).is_true()
	assert_bool(skript.find("if (window.otdPlattform)") < skript.find("window.otdPlattform =")).is_true()
	assert_int(skript.count("window.otdPlattform =")).is_equal(1)


func test_plattform_skript_laeuft_vor_dem_start_der_engine() -> void:
	var shell: String = _shell()
	var skript_pos: int = shell.find("<script id=\"otd-plattform\">")
	assert_int(skript_pos).is_greater_equal(0)
	assert_bool(skript_pos < shell.find("$GODOT_URL")).is_true()
	assert_bool(skript_pos < shell.find("engine.startGame")).is_true()


func test_plattform_skript_bietet_callback_anmeldung_und_bleibt_klein() -> void:
	var skript: String = _plattform_skript()
	assert_bool(skript.contains("rueckrufSetzen")).is_true()
	assert_bool(skript.contains("melden")).is_true()
	assert_int(skript.to_utf8_buffer().size()).is_less(SKRIPT_GRENZE_BYTES)


## web-plattform/004 AC-3: unsichtbares Messelement mit `-apple-system-body` und `CSS.supports`, Meldung `schrift`.
func test_plattform_skript_misst_die_systemschrift() -> void:
	var skript: String = _plattform_skript()
	assert_bool(skript.contains("font:-apple-system-body")).is_true()
	assert_bool(skript.contains("visibility:hidden")).is_true()
	assert_bool(skript.contains("CSS.supports('font', '-apple-system-body')")).is_true()
	assert_bool(skript.contains("api.melden('schrift'")).is_true()
	assert_bool(skript.contains("getComputedStyle")).is_true()
	assert_bool(skript.contains("requestAnimationFrame")).is_true()
	assert_bool(skript.contains("finally")).is_true()


# ADR-0009 §3 (karte/story-024): Zoom- und Browsergesten sind gesperrt, jeder Listener mit `passive: false`.
func test_plattform_skript_sperrt_die_browsergesten_aus_adr_0009_3() -> void:
	# Arrange
	var skript: String = _plattform_skript()

	# Assert
	for geste: String in ["gesturestart", "gesturechange", "dblclick"]:
		var zeile: String = "document.addEventListener('%s', sperren, { passive: false });" % geste
		assert_bool(skript.contains(zeile)).override_failure_message("Gesten-Sperre fehlt: " + geste).is_true()
	assert_bool(skript.contains("function sperren(e) { e.preventDefault(); }")).is_true()
	assert_bool(skript.contains("document.addEventListener('touchmove', function (e) {\n"
			+ "\t\tif (e.touches && e.touches.length > 1) { e.preventDefault(); }\n\t}, { passive: false });")).is_true()


# ADR-0009 §3: Die Engine hört auf `pointermove` ohne Blick auf `pointerType` und bekäme jeden Fingerzug zweimal, einmal als
# Touch und einmal als Maus; Listen rollten doppelt so weit wie der Finger. Das Verhalten prüft der Tipplauf (Teil `rollen`).
func test_plattform_skript_haelt_pointermove_vom_finger_von_der_engine_fern() -> void:
	var skript: String = _plattform_skript()
	assert_bool(skript.contains("window.addEventListener('pointermove', function (e) {\n"
			+ "\t\tif (e.pointerType === 'touch') { e.stopImmediatePropagation(); }\n\t}, true);")).is_true()


func test_plattform_skript_traegt_die_texteingabe_aus_adr_0009_9() -> void:
	var skript: String = _plattform_skript()
	for noetig: String in ["autocapitalize', 'words'", "autocorrect', 'off'", "spellcheck', 'false'", "font-size:16px",
			"isComposing", "canvas').focus()", "visualViewport", "window.innerHeight - vv.height - vv.offsetTop",
			"'resize'", "'scroll'", "JSON.stringify", "getBoundingClientRect().width", "feldOeffnen", "feldSetzen", "feldSchliessen"]:
		assert_bool(skript.contains(noetig)).override_failure_message("Fehlt im Skript: " + noetig).is_true()


func test_plattform_skript_entfernt_das_feld_nur_in_entfernen() -> void:
	var skript: String = _plattform_skript()
	assert_int(skript.count("f.el.remove()")).is_equal(1)
	assert_bool(skript.contains("f.aktiv = false;\n\t\tf.el.remove()")).is_true()


func test_alle_drei_web_presets_nutzen_die_eigene_shell() -> void:
	var presets: Array[Dictionary] = _web_presets()
	assert_int(presets.size()).is_equal(3)
	var namen: PackedStringArray = PackedStringArray()
	for preset: Dictionary in presets:
		namen.append(preset["name"])
		assert_str(preset["optionen"]).is_equal(SHELL_ERWARTET)
	for erwartet: String in PRESET_NAMEN:
		assert_bool(namen.has(erwartet)).is_true()


func test_virtuelle_tastatur_bleibt_in_allen_web_presets_aus() -> void:
	for preset: Dictionary in _web_presets():
		assert_bool(preset["tastatur"] == false).override_failure_message("Preset " + str(preset["name"])).is_true()


## web-plattform/006 AC-1: Wächter erst nach der ersten Nutzeraktion, bei `popstate` neuer Wächter und Meldung `zurueck`;
## das Skript lädt nie neu und verlässt die Seite nie.
func test_plattform_skript_faengt_die_zurueck_geste_mit_einem_waechter() -> void:
	var skript: String = _plattform_skript()
	for noetig: String in ["history.pushState", "'popstate'", "'pointerdown'", "'keydown', ersteAktion",
			"api.melden('zurueck'"]:
		assert_bool(skript.contains(noetig)).override_failure_message("Fehlt im Skript: " + noetig).is_true()
	for verboten: String in ["location.assign", "location.replace", "location.reload", "history.back", "location.href ="]:
		assert_bool(skript.contains(verboten)).override_failure_message("Verboten im Skript: " + verboten).is_false()


## web-plattform/005 AC-1: Messelement mit `env(safe-area-inset-*)`, Meldung `safe` beim Start und bei `resize`,
## `orientationchange` und `visualViewport.resize`, nur bei Änderung.
func test_plattform_skript_misst_die_safe_area() -> void:
	var skript: String = _plattform_skript()
	for noetig: String in ["env(safe-area-inset-top)", "env(safe-area-inset-right)", "env(safe-area-inset-bottom)",
			"env(safe-area-inset-left)", "'orientationchange'", "api.melden('safe'", "safeMelden(true)",
			"addEventListener('resize', safeMelden"]:
		assert_bool(skript.contains(noetig)).override_failure_message("Fehlt im Skript: " + noetig).is_true()


## Bildfaktor (ADR-0009 §2): beim Anmelden des Rückrufs, bei `resize` und beim Wechsel der Auflösung.
func test_plattform_skript_meldet_den_bildfaktor() -> void:
	var skript: String = _plattform_skript()
	for noetig: String in ["window.devicePixelRatio", "api.melden('bildfaktor'", "faktorMelden();",
			"addEventListener('resize', faktorPruefen)", "'(resolution: '"]:
		assert_bool(skript.contains(noetig)).override_failure_message("Fehlt im Skript: " + noetig).is_true()


## web-plattform/007 AC-1: `prefers-reduced-motion` beim Anmelden des Rückrufs und bei jedem `change`; ohne `matchMedia`
## keine Meldung.
func test_plattform_skript_liest_die_reduzierte_bewegung() -> void:
	var skript: String = _plattform_skript()
	for noetig: String in ["matchMedia('(prefers-reduced-motion: reduce)')", "api.melden('bewegung'", "bewegungMelden();",
			"'change', bewegungMelden", "window.matchMedia ?"]:
		assert_bool(skript.contains(noetig)).override_failure_message("Fehlt im Skript: " + noetig).is_true()


## web-plattform/008 AC-1: synchrones Lesen und Schreiben über `localStorage`, Ausnahmen werden gefangen.
func test_plattform_skript_liest_und_schreibt_den_geraete_speicher() -> void:
	var skript: String = _plattform_skript()
	for noetig: String in ["geraetLesen: function", "geraetSchreiben: function", "localStorage.getItem(",
			"localStorage.setItem(", "catch (e)"]:
		assert_bool(skript.contains(noetig)).override_failure_message("Fehlt im Skript: " + noetig).is_true()


## web-plattform/010 AC-2: Tippflächen (ADR-0009 §13). Kein `accept`, Aktion im `click`; das Verhalten prüft der Chromium-Lauf.
func test_plattform_skript_legt_tippflaechen_an() -> void:
	var skript: String = _plattform_skript()
	for noetig: String in ["api.tippSetzen", "api.tippBewegen", "api.tippEntfernen", "navigator.canShare", "navigator.share",
			"navigator.clipboard.writeText", "a.download", "el.type = 'file'", "'cancel'", "f.size > grenze",
			"api.melden('tipp_druck'", "api.melden('tipp_ergebnis'"]:
		assert_bool(skript.contains(noetig)).override_failure_message("Fehlt im Skript: " + noetig).is_true()
	assert_bool(skript.contains("accept")).is_false()
