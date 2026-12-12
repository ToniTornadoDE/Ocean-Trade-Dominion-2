## Prüft export_presets.cfg (Host-Story 001; ADR-0003 §1): zwei Web-Presets
## "Spieler" und "Messbau", Single-Thread, ohne Erweiterungen, Compatibility,
## Feature-Tag `messbau` nur im Messbau, `tests/` vom Export ausgeschlossen.
extends GdUnitTestSuite

const PRESETS_PFAD: String = "res://export_presets.cfg"
const PROJEKT_PFAD: String = "res://project.godot"
const TAG_MESSBAU: String = "messbau"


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
