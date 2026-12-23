## Prüft export_presets.cfg (Host-Story 001 und 002; ADR-0003 §1): drei Web-Presets
## "Spieler", "Messbau" und "Testbau", Single-Thread, ohne Erweiterungen, Compatibility,
## Feature-Tag `messbau` nur im Messbau, `testbau` nur im Testbau, `tests/` vom Export
## ausgeschlossen außer im Testbau (dort `tests/web/` enthalten, Hauptszene Testgerüst).
extends GdUnitTestSuite

const PRESETS_PFAD: String = "res://export_presets.cfg"
const PROJEKT_PFAD: String = "res://project.godot"
const TAG_MESSBAU: String = "messbau"
const TAG_TESTBAU: String = "testbau"
const TESTGERUEST_SZENE: String = "res://tests/web/testgeruest_web.tscn"


## Lädt die Preset-Datei; ein Fehlschlag ist ein Testfehler, kein leeres Ergebnis.
func _lade(pfad: String) -> ConfigFile:
	var cfg: ConfigFile = ConfigFile.new()
	assert_int(cfg.load(pfad)).is_equal(OK)
	return cfg


## Liefert den Abschnittsnamen ("preset.N") des Presets mit diesem Namen, sonst "".
func _abschnitt(cfg: ConfigFile, preset_name: String) -> String:
	for sektion: String in cfg.get_sections():
		if sektion.begins_with("preset.") and not sektion.ends_with(".options"):
			if str(cfg.get_value(sektion, "name", "")) == preset_name:
				return sektion
	return ""


## Zerlegt custom_features in saubere Tags.
func _tags(cfg: ConfigFile, sektion: String) -> PackedStringArray:
	var roh: String = str(cfg.get_value(sektion, "custom_features", ""))
	var tags: PackedStringArray = []
	for t: String in roh.split(",", false):
		tags.append(t.strip_edges())
	return tags


func test_beide_web_presets_vorhanden() -> void:
	var cfg: ConfigFile = _lade(PRESETS_PFAD)
	for preset_name: String in ["Spieler", "Messbau"]:
		var sektion: String = _abschnitt(cfg, preset_name)
		assert_str(sektion).is_not_empty()
		assert_str(str(cfg.get_value(sektion, "platform", ""))).is_equal("Web")


# einstieg/022: Ohne die Datei im Paket gibt es kein „Was ist neu“.
func test_alle_presets_nehmen_neuigkeiten_auf() -> void:
	var cfg: ConfigFile = _lade(PRESETS_PFAD)
	for preset_name: String in ["Spieler", "Messbau", "Testbau"]:
		var sektion: String = _abschnitt(cfg, preset_name)
		assert_bool(_muster(cfg, sektion, "include_filter").has(Neuigkeiten.DATEI.trim_prefix("res://"))).is_true()
		for muster: String in _muster(cfg, sektion, "exclude_filter"):
			assert_bool(Neuigkeiten.DATEI.trim_prefix("res://").match(muster)).is_false()


func test_presets_sind_single_thread_ohne_erweiterungen() -> void:
	var cfg: ConfigFile = _lade(PRESETS_PFAD)
	for preset_name: String in ["Spieler", "Messbau"]:
		var optionen: String = _abschnitt(cfg, preset_name) + ".options"
		assert_bool(cfg.has_section_key(optionen, "variant/thread_support")).is_true()
		assert_bool(cfg.has_section_key(optionen, "variant/extensions_support")).is_true()
		assert_bool(cfg.get_value(optionen, "variant/thread_support")).is_false()
		assert_bool(cfg.get_value(optionen, "variant/extensions_support")).is_false()


func test_renderer_ist_compatibility() -> void:
	var projekt: ConfigFile = _lade(PROJEKT_PFAD)
	assert_str(str(projekt.get_value("rendering", "renderer/rendering_method", ""))).is_equal("gl_compatibility")
	# Keine Überschreibung für das Web, die einen anderen Renderer wählt.
	var web: String = str(projekt.get_value("rendering", "renderer/rendering_method.web", "gl_compatibility"))
	assert_str(web).is_equal("gl_compatibility")


func test_nur_messbau_traegt_feature_tag_messbau() -> void:
	var cfg: ConfigFile = _lade(PRESETS_PFAD)
	var messbau: String = _abschnitt(cfg, "Messbau")
	var spieler: String = _abschnitt(cfg, "Spieler")
	assert_bool(_tags(cfg, messbau).has(TAG_MESSBAU)).is_true()
	assert_bool(_tags(cfg, spieler).has(TAG_MESSBAU)).is_false()


func test_kein_preset_ausser_messbau_traegt_tag_messbau() -> void:
	var cfg: ConfigFile = _lade(PRESETS_PFAD)
	var messbau: String = _abschnitt(cfg, "Messbau")
	for sektion: String in cfg.get_sections():
		if sektion.begins_with("preset.") and not sektion.ends_with(".options"):
			if sektion != messbau:
				assert_bool(_tags(cfg, sektion).has(TAG_MESSBAU)).is_false()


func test_beide_presets_schliessen_tests_aus() -> void:
	var cfg: ConfigFile = _lade(PRESETS_PFAD)
	for preset_name: String in ["Spieler", "Messbau"]:
		var sektion: String = _abschnitt(cfg, preset_name)
		var filter: PackedStringArray = str(cfg.get_value(sektion, "exclude_filter", "")).split(",", false)
		var treffer: bool = false
		for muster: String in filter:
			if muster.strip_edges() == "tests/*":
				treffer = true
		assert_bool(treffer).is_true()


# --- Story 002: Preset "Testbau" ---

func test_testbau_preset_ist_web_single_thread_ohne_erweiterungen() -> void:
	var cfg: ConfigFile = _lade(PRESETS_PFAD)
	var sektion: String = _abschnitt(cfg, "Testbau")
	assert_str(sektion).is_not_empty()
	assert_str(str(cfg.get_value(sektion, "platform", ""))).is_equal("Web")
	var optionen: String = sektion + ".options"
	assert_bool(cfg.has_section_key(optionen, "variant/thread_support")).is_true()
	assert_bool(cfg.has_section_key(optionen, "variant/extensions_support")).is_true()
	assert_bool(cfg.get_value(optionen, "variant/thread_support")).is_false()
	assert_bool(cfg.get_value(optionen, "variant/extensions_support")).is_false()


func test_testbau_preset_traegt_tag_testbau_nicht_messbau() -> void:
	var cfg: ConfigFile = _lade(PRESETS_PFAD)
	var tags: PackedStringArray = _tags(cfg, _abschnitt(cfg, "Testbau"))
	assert_bool(tags.has(TAG_TESTBAU)).is_true()
	assert_bool(tags.has(TAG_MESSBAU)).is_false()


func test_nur_testbau_traegt_tag_testbau() -> void:
	var cfg: ConfigFile = _lade(PRESETS_PFAD)
	var testbau: String = _abschnitt(cfg, "Testbau")
	for sektion: String in cfg.get_sections():
		if sektion.begins_with("preset.") and not sektion.ends_with(".options"):
			if sektion != testbau:
				assert_bool(_tags(cfg, sektion).has(TAG_TESTBAU)).is_false()


func test_kein_preset_traegt_testbau_und_messbau_zugleich() -> void:
	var cfg: ConfigFile = _lade(PRESETS_PFAD)
	for sektion: String in cfg.get_sections():
		if sektion.begins_with("preset.") and not sektion.ends_with(".options"):
			var tags: PackedStringArray = _tags(cfg, sektion)
			assert_bool(tags.has(TAG_TESTBAU) and tags.has(TAG_MESSBAU)).is_false()


func test_testbau_preset_nimmt_tests_web_auf() -> void:
	var cfg: ConfigFile = _lade(PRESETS_PFAD)
	var sektion: String = _abschnitt(cfg, "Testbau")
	assert_str(str(cfg.get_value(sektion, "export_filter", ""))).is_equal("all_resources")
	var aufnahme: PackedStringArray = _muster(cfg, sektion, "include_filter")
	assert_bool(aufnahme.has("tests/web/*")).is_true()
	# Kein Ausschlussmuster darf Dateien unter tests/web/ treffen.
	for muster: String in _muster(cfg, sektion, "exclude_filter"):
		assert_bool("tests/web/testgeruest_web.tscn".match(muster)).is_false()
		assert_bool("tests/web/testgeruest_web.gd".match(muster)).is_false()


func test_spieler_und_messbau_schliessen_tests_web_aus() -> void:
	var cfg: ConfigFile = _lade(PRESETS_PFAD)
	for preset_name: String in ["Spieler", "Messbau"]:
		var sektion: String = _abschnitt(cfg, preset_name)
		var getroffen: bool = false
		for muster: String in _muster(cfg, sektion, "exclude_filter"):
			if "tests/web/testgeruest_web.tscn".match(muster):
				getroffen = true
		assert_bool(getroffen).is_true()
		assert_bool(_muster(cfg, sektion, "include_filter").has("tests/web/*")).is_false()


func test_hauptszene_des_testbau_ist_testgeruest_nicht_host() -> void:
	# Ein Preset hat keine eigene Hauptszene: sie kommt aus der Projekteinstellung
	# run/main_scene mit Feature-Override ".testbau" (greift nur mit dem Tag des Presets).
	var projekt: ConfigFile = _lade(PROJEKT_PFAD)
	var szene: String = str(projekt.get_value("application", "run/main_scene.testbau", ""))
	assert_str(szene).is_equal(TESTGERUEST_SZENE)
	assert_str(szene).is_not_equal("res://src/host/host.tscn")
	assert_bool(FileAccess.file_exists(szene)).is_true()
	# Die Standard-Hauptszene (Spieler, Messbau) ist nie das Testgerüst.
	var standard: String = str(projekt.get_value("application", "run/main_scene", ""))
	assert_bool(standard.begins_with("res://tests/")).is_false()


func test_testgeruest_szene_ist_kein_host_und_meldet_bereit() -> void:
	var szene: PackedScene = load(TESTGERUEST_SZENE)
	assert_object(szene).is_not_null()
	var wurzel: Node = szene.instantiate()
	assert_object(wurzel).is_not_null()
	assert_str(wurzel.name).is_not_equal("Host")
	assert_str(str(wurzel.get("MELDUNG"))).is_equal("Testgerüst bereit")
	wurzel.free()


## Zerlegt ein kommagetrenntes Filterfeld in saubere Muster.
func _muster(cfg: ConfigFile, sektion: String, schluessel: String) -> PackedStringArray:
	var muster: PackedStringArray = []
	for m: String in str(cfg.get_value(sektion, schluessel, "")).split(",", false):
		muster.append(m.strip_edges())
	return muster
