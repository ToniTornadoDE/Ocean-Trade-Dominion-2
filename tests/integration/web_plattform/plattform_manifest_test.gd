## Manifest und App-Icons ohne Service Worker (ADR-0010, Rückfall im Migration Plan; TR-einstieg-004). Liest Manifest, Icons,
## Shell und Presets als Dateien. Dass der Bau sie ausliefert, prüft `tools/build/web-build.sh` selbst.
extends GdUnitTestSuite

const MANIFEST_PFAD: String = "res://web/pwa/index.manifest.json"
const ICON_PFAD: String = "res://web/pwa/%s"
const OFFLINE_PFAD: String = "res://web/pwa/offline.html"
const ERSATZ_PFAD: String = "res://web/pwa/abschalten.service.worker.js"
const GRUND: String = "#0C3440"
const ICON_GROESSEN: Array[int] = [144, 180, 512]


func _manifest() -> Dictionary:
	var wert: Variant = JSON.parse_string(FileAccess.get_file_as_string(MANIFEST_PFAD))
	return wert if wert is Dictionary else {}


func test_manifest_startet_als_app_im_hochformat() -> void:
	var m: Dictionary = _manifest()
	assert_str(str(m.get("name", ""))).is_equal(str(ProjectSettings.get_setting("application/config/name")))
	assert_str(str(m.get("display", ""))).is_equal("standalone")
	assert_str(str(m.get("orientation", ""))).is_equal("portrait")
	assert_str(str(m.get("start_url", ""))).is_equal("./index.html")
	assert_str(str(m.get("background_color", ""))).is_equal(GRUND)


func test_manifest_nennt_drei_icons_in_ihrer_echten_groesse() -> void:
	var icons: Array = _manifest().get("icons", [])
	assert_int(icons.size()).is_equal(ICON_GROESSEN.size())
	for i: int in icons.size():
		var bild: Image = Image.new()
		var bytes: PackedByteArray = FileAccess.get_file_as_bytes(ICON_PFAD % str(icons[i]["src"]))
		assert_int(bild.load_png_from_buffer(bytes)).is_equal(OK)
		assert_vector(bild.get_size()).is_equal(Vector2i.ONE * ICON_GROESSEN[i])
		assert_str(str(icons[i]["sizes"])).is_equal("%dx%d" % [ICON_GROESSEN[i], ICON_GROESSEN[i]])


func test_shell_bindet_das_manifest_genau_einmal_ein() -> void:
	var shell: String = FileAccess.get_file_as_string("res://web/shell.html")
	assert_int(shell.count('<link rel="manifest" href="index.manifest.json">')).is_equal(1)
	assert_int(shell.count('<meta name="apple-mobile-web-app-capable" content="yes">')).is_equal(1)


# Der Export nimmt das Projekt-Icon für `apple-touch-icon` und Favicon; ohne Eintrag wäre es das Logo der Engine.
func test_projekt_icon_ist_das_eigene_icon() -> void:
	assert_str(str(ProjectSettings.get_setting("application/config/icon"))).is_equal("res://web/pwa/index.512x512.png")


# Ein Service Worker braucht einen eigenen Schritt mit Update-Test (ADR-0010 Entscheidung 4 und 7).
func test_kein_web_preset_exportiert_einen_service_worker() -> void:
	var cfg: ConfigFile = ConfigFile.new()
	assert_int(cfg.load("res://export_presets.cfg")).is_equal(OK)
	for abschnitt: String in cfg.get_sections():
		if abschnitt.ends_with(".options"):
			assert_bool(cfg.get_value(abschnitt, "progressive_web_app/enabled", false)).is_false()


# Die Offline-Seite liegt allein im Cache und darf nichts nachladen. An `<meta charset>` hängt das Build-Skript die Kennung.
func test_offline_seite_kommt_ohne_weitere_dateien_aus() -> void:
	var seite: String = FileAccess.get_file_as_string(OFFLINE_PFAD)
	assert_str(seite).contains('<html lang="de">')
	assert_int(seite.count('<meta charset="utf-8">')).is_equal(1)
	for verweis: String in ["src=", "href=", "url(", "@import"]:
		assert_str(seite).not_contains(verweis)


# Godot kürzt den Projektnamen im Cache-Namen auf 16 Zeichen.
func test_ersatz_worker_loescht_nur_caches_des_spiels() -> void:
	var worker: String = FileAccess.get_file_as_string(ERSATZ_PFAD)
	assert_str(worker).contains("const CACHE_PREFIX = '%s-sw-cache-';" % str(ProjectSettings.get_setting("application/config/name")).left(16))
	assert_str(worker).contains("self.registration.unregister()")
	for verboten: String in ["addEventListener('fetch'", "indexedDB", "navigate(", "clients"]:
		assert_str(worker).not_contains(verboten)
