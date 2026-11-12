# PROTOTYPE - NOT FOR PRODUCTION
# Fuehrt die Sonden aus, vergleicht mit Referenz und Headless-Basislinie,
# zeigt das Ergebnis und schickt es im Web an den Spike-Server.
extends Control

const Sonden := preload("res://sonden.gd")
const BASIS_PFAD := "res://baseline.txt"
const GOLD := Color("#D4A848")
const ROT := Color("#EC4C20")
const CREME := Color("#ECE4D4")
const GRAU := Color("#C8C0B0")
const TIEF := Color("#0C3440")
const MITTEL := Color("#184C58")

var liste: VBoxContainer
var summe: Label
var unter: Label
var seeds: Label
var status: Label


func _ready() -> void:
	_baue_ui()
	await get_tree().process_frame
	await get_tree().process_frame
	var zeilen := _sonden()
	var basis := _lade_basis()
	var ergebnis := _bewerte(zeilen, basis)
	_zeige(zeilen, ergebnis)
	var text := _bericht(zeilen, ergebnis)
	print("ERGEBNIS ", text)
	if "--baseline" in OS.get_cmdline_user_args():
		_schreibe_basis(zeilen)
	if OS.has_feature("web"):
		await _senden(text)
	elif DisplayServer.get_name() == "headless":
		get_tree().quit(1 if ergebnis["nein"] > 0 else 0)


func _sonden() -> Array:
	var s := Sonden.new()
	var z: Array = [s.sonde_int(), s.sonde_murmur(), s.sonde_bereich(), s.sonde_rund(), s.sonde_pruef(), s.sonde_sha()]
	z.append_array(s.sonde_json())
	z.append(s.sonde_dict())
	z.append_array(s.sonde_laeufe())
	z.append(s.sonde_timer())
	z.append(s.sonde_threads())
	return z


func _lade_basis() -> Dictionary:
	var d := {}
	if not FileAccess.file_exists(BASIS_PFAD):
		return d
	for zeile in FileAccess.get_file_as_string(BASIS_PFAD).split("\n", false):
		var teil := zeile.split("=", true, 1)
		if teil.size() == 2:
			d[teil[0]] = teil[1]
	return d


func _schreibe_basis(zeilen: Array) -> void:
	var f := FileAccess.open(ProjectSettings.globalize_path(BASIS_PFAD), FileAccess.WRITE)
	for z: Dictionary in zeilen:
		if z["art"] == "base":
			f.store_line("%s=%s" % [z["id"], z["wert"]])
	f.close()
	print("BASISLINIE geschrieben")


func _bewerte(zeilen: Array, basis: Dictionary) -> Dictionary:
	var ja := 0
	var nein := 0
	var offen := 0
	for z: Dictionary in zeilen:
		match z["art"]:
			"info":
				z["urteil"] = z["wert"]
				continue
			"ref":
				z["urteil"] = "JA" if z["abw"] == 0 else "NEIN"
			"base":
				if not basis.has(z["id"]):
					z["urteil"] = "NICHT GEMESSEN"
				elif basis[z["id"]] == z["wert"] and z["abw"] == 0:
					z["urteil"] = "JA"
				else:
					z["urteil"] = "NEIN"
		match z["urteil"]:
			"JA": ja += 1
			"NEIN": nein += 1
			_: offen += 1
	return {"ja": ja, "nein": nein, "offen": offen}


func _ua() -> String:
	if OS.has_feature("web"):
		return str(JavaScriptBridge.eval("navigator.userAgent", true))
	return "headless " + OS.get_name() if DisplayServer.get_name() == "headless" else OS.get_name()


func _bericht(zeilen: Array, ergebnis: Dictionary) -> String:
	var zs := {}
	for z: Dictionary in zeilen:
		zs[z["id"]] = "%s | %s" % [z["urteil"], z["wert"]]
	return JSON.stringify({
		"ua": _ua(),
		"ziel": "web" if OS.has_feature("web") else "headless",
		"godot": Engine.get_version_info()["string"],
		"summe": "%d ja, %d nein, %d nicht gemessen" % [ergebnis["ja"], ergebnis["nein"], ergebnis["offen"]],
		"zeilen": zs,
	}, "", true)


func _senden(text: String) -> void:
	status.text = "Sende Ergebnis ..."
	JavaScriptBridge.eval("window.spikeOk=null;fetch('/ergebnis',{method:'POST',body:%s}).then(r=>{window.spikeOk=r.ok}).catch(()=>{window.spikeOk=false});" % JSON.stringify(text), true)
	for i in 600:
		await get_tree().process_frame
		var ok: Variant = JavaScriptBridge.eval("window.spikeOk", true)
		if ok != null:
			status.text = "Ergebnis gesendet" if ok else "Senden fehlgeschlagen, bitte Screenshot schicken"
			status.add_theme_color_override("font_color", GOLD if ok else ROT)
			return
	status.text = "Keine Antwort vom Server, bitte Screenshot schicken"
	status.add_theme_color_override("font_color", ROT)


func _panel(farbe: Color, radius: int) -> StyleBoxFlat:
	var b := StyleBoxFlat.new()
	b.bg_color = farbe
	b.set_corner_radius_all(radius)
	b.set_content_margin_all(12)
	return b


func _label(t: String, groesse: int, farbe := CREME) -> Label:
	var l := Label.new()
	l.text = t
	l.add_theme_font_size_override("font_size", groesse)
	l.add_theme_color_override("font_color", farbe)
	return l


func _baue_ui() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	var bg := ColorRect.new()
	bg.color = TIEF
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	var rand := MarginContainer.new()
	rand.set_anchors_preset(Control.PRESET_FULL_RECT)
	rand.add_theme_constant_override("margin_left", 18)
	rand.add_theme_constant_override("margin_right", 18)
	rand.add_theme_constant_override("margin_top", 56)
	rand.add_theme_constant_override("margin_bottom", 36)
	add_child(rand)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 6)
	rand.add_child(v)
	v.add_child(_label("Spike 1: Bitgleichheit", 20))
	unter = _label(_ua().left(120), 11, GRAU)
	unter.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(unter)
	var box := PanelContainer.new()
	box.add_theme_stylebox_override("panel", _panel(MITTEL, 8))
	var h := HBoxContainer.new()
	box.add_child(h)
	summe = _label("rechnet ...", 28, GOLD)
	summe.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(summe)
	var rechts := _label("gleich zur\nReferenz", 13, GRAU)
	rechts.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	h.add_child(rechts)
	v.add_child(box)
	liste = VBoxContainer.new()
	liste.add_theme_constant_override("separation", 7)
	v.add_child(liste)
	var sbox := PanelContainer.new()
	sbox.add_theme_stylebox_override("panel", _panel(MITTEL, 8))
	seeds = _label("", 12, CREME)
	sbox.add_child(seeds)
	v.add_child(sbox)
	var raum := Control.new()
	raum.size_flags_vertical = Control.SIZE_EXPAND_FILL
	v.add_child(raum)
	status = _label("", 16, GOLD)
	status.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(status)


func _zeige(zeilen: Array, ergebnis: Dictionary) -> void:
	var gesamt: int = ergebnis["ja"] + ergebnis["nein"] + ergebnis["offen"]
	summe.text = "%d / %d" % [ergebnis["ja"], gesamt]
	summe.add_theme_color_override("font_color", GOLD if ergebnis["nein"] == 0 and ergebnis["offen"] == 0 else ROT)
	for z: Dictionary in zeilen:
		if z["id"] == "lauf_info":
			continue
		var h := HBoxContainer.new()
		var l := _label(z["label"], 14)
		l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		h.add_child(l)
		var farbe := GRAU
		if z["art"] != "info":
			farbe = GOLD if z["urteil"] == "JA" else ROT
		h.add_child(_label(z["urteil"], 14, farbe))
		liste.add_child(h)
		if z.has("seeds"):
			var t: PackedStringArray = []
			for i in z["seeds"].size():
				t.append("Seed %d   %s" % [i + 1, z["seeds"][i]])
			seeds.text = "\n".join(t)
