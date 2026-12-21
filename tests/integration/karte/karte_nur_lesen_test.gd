## Karte Story 001: Die Karte schreibt nie (AC-12, echter Kern), Architektur-Scan, Einhängen im Host.
extends GdUnitTestSuite

const KARTE: String = "res://src/anzeige/karte"
const HOST_SZENE: String = "res://src/host/host.tscn"
const SCHEIBEN: String = "res://tests/fixtures/host/scheiben_werte.json"
const VERBOTEN: Array[String] = ["KommandoPort", "PrognosePort", "NachweisPort", "LesesichtRegister", "JavaScriptBridge",
		"Kern", "Nachweis", "Spielstand", "SpeicherPort"]
const LADEPFAD: String = "(?<![\\w.])(?:preload|load)\\s*\\(\\s*\"res://src/systeme"

var _uhr_us: int = 0
var _max_fps_vorher: int = 0


func before_test() -> void:
	_max_fps_vorher = Engine.max_fps
	_uhr_us = 0


func after_test() -> void:
	Engine.max_fps = _max_fps_vorher


# AC-12: 1000 Bilder, 50 Tipps, 10 Wechsel Nah/Welt, 10 Fokus-Rufe: Log leer, Prüfsumme gleich.
func test_karte_aendert_den_simulationszustand_nicht() -> void:
	var sz: SzFabrik.SzAufbau = SzFabrik.sz_bauen()
	assert_bool(sz.kern.starten()).is_true()
	sz.kern.stand_uebernehmen(sz.uhr.jetzt_s())
	var vorher: Pruefsumme.Ergebnis = Pruefsumme.ueber_abschnitte(sz.kern.abschnitte_schreiben())
	assert_bool(vorher.ok).is_true()
	var karte: Karte = auto_free(Karte.new())
	karte.einrichten(sz.kern.lesesicht_port(), func() -> PlattformLage: return PlattformLage.new(),
			NachweisSchliesszeiten.new(400, 1000, 1600), Callable(), KarteSeams.new(), KarteHostPort.new(), KarteFakes.werte())
	add_child(karte)
	for i: int in 1000:
		karte._process(0.0)
		if i % 20 == 0:
			var tipp: InputEventScreenTouch = InputEventScreenTouch.new()
			tipp.index = 1
			tipp.pressed = true
			tipp.position = Vector2(100.0 + i % 50, 300.0)
			karte.get_viewport().push_input(tipp)
		if i % 100 == 0:
			karte.nah()
			karte.welt()
			karte.fokus([])
	var nachher: Pruefsumme.Ergebnis = Pruefsumme.ueber_abschnitte(sz.kern.abschnitte_schreiben())
	assert_int(nachher.wert).is_equal(vorher.wert)
	assert_int(sz.kern.log_laenge()).is_equal(0)
	assert_int(sz.kern.lesesicht_port().log_lesen(0, 10).size()).is_equal(0)


func _dateien(pfad: String) -> Array[String]:
	var ergebnis: Array[String] = []
	for datei: String in DirAccess.get_files_at(pfad):
		if datei.ends_with(".gd"):
			ergebnis.append(pfad.path_join(datei))
	for ordner: String in DirAccess.get_directories_at(pfad):
		ergebnis.append_array(_dateien(pfad.path_join(ordner)))
	return ergebnis


func _code(zeile: String) -> String:
	var m: RegExMatch = RegEx.create_from_string("(^|\\s)#").search(zeile)
	return zeile if m == null else zeile.substr(0, m.get_start())


# Treffer je Zeile: verbotene Bezeichner (als ganzes Wort) und Ladepfade nach src/systeme. Kommentare zählen nicht.
func _scan(name: String, text: String) -> Array[String]:
	var treffer: Array[String] = []
	var ladepfad: RegEx = RegEx.create_from_string(LADEPFAD)
	var zeilen: PackedStringArray = text.split("\n")
	for i: int in zeilen.size():
		var code: String = _code(zeilen[i])
		for b: String in VERBOTEN:
			if RegEx.create_from_string("(?<![\\w.])" + b + "\\b").search(code) != null:
				treffer.append("%s:%d:%s" % [name, i + 1, b])
		if ladepfad.search(code) != null:
			treffer.append("%s:%d:ladepfad" % [name, i + 1])
	return treffer


func test_scan_findet_dateien() -> void:
	assert_int(_dateien(KARTE).size()).is_greater_equal(5)


func test_karte_haelt_keine_verbotene_referenz() -> void:
	var treffer: Array[String] = []
	for pfad: String in _dateien(KARTE):
		treffer.append_array(_scan(pfad.get_file(), FileAccess.get_file_as_string(pfad)))
	assert_array(treffer).is_empty()


# Gegenprobe: jedes Muster löst aus; Kommentare und erlaubte Namen nicht.
func test_scan_gegenprobe() -> void:
	for b: String in VERBOTEN:
		assert_array(_scan("x", "var a: %s = null" % b)).is_not_empty()
	assert_array(_scan("x", "var a = load(\"res://src/systeme/x.gd\")")).is_not_empty()
	assert_array(_scan("x", "var a = preload(\"res://src/systeme/x.gd\")")).is_not_empty()
	assert_array(_scan("x", "# KommandoPort im Kommentar")).is_empty()
	assert_array(_scan("x", "var a: NachweisSchliesszeiten\nfunc nachweis_folge_begonnen(t: int)")).is_empty()


func _anpassen(e: Host.Eingaben) -> void:
	e.uhr_quelle = func() -> float: return 1_700_000_000.0
	e.scheiben_zeit = func() -> int:
		_uhr_us += 1000
		return _uhr_us
	e.scheibe_uhr = func() -> int:
		_uhr_us += 1000
		return _uhr_us
	e.tag_quelle = func(name: StringName) -> bool: return name == &"messbau" and false
	e.scheiben_werte = HostScheiben.Werte.aus_text(FileAccess.get_file_as_string(SCHEIBEN))
	e.speicher = FakeSpeicher.new()
	e.fehler_senke = func(_art: StringName) -> void: pass
	e.max_fps_schnittstelle = HostTakt.MaxFps.new()


# Einhängen: Der Produktionsstart hängt die Karte mit allen Eingaben vor den Ladebildschirm.
func test_host_haengt_die_karte_im_produktionsstart_ein() -> void:
	var host: Host = load(HOST_SZENE).instantiate()
	host.eingaben_anpassen = _anpassen
	add_child(host)
	var e: Host.Ergebnis = host.start_ergebnis()
	assert_str(String(e.fehler)).is_empty()
	assert_object(e.karte).is_not_null()
	assert_object(e.karte.get_parent()).is_same(host)
	assert_bool(e.karte.get_index() < e.ladebildschirm.get_index()).is_true()
	assert_object(e.karte.schliesszeiten()).is_not_null()
	assert_bool(e.karte.seams().messbau).is_false()
	e.karte._process(0.0)
	assert_object(e.karte.bild()).is_not_null()
	assert_int(e.karte.bild().snapshot_id).is_greater(0)
	assert_object(e.karte.bild().lage).is_not_null()
	assert_object(e.karte.bild().hausfarbe).is_equal(Color.html("#40D0B0"))
	host.queue_free()


func test_ungueltige_karten_werte_sind_ein_startfehler() -> void:
	var host: Host = load(HOST_SZENE).instantiate()
	host.eingaben_anpassen = func(e: Host.Eingaben) -> void:
		_anpassen(e)
		e.karte_werte_roh = "{}"
	add_child(host)
	assert_str(String(host.start_ergebnis().fehler)).is_equal(String(Host.FEHLER_KARTE))
	assert_object(host.start_ergebnis().karte).is_null()
	host.queue_free()
