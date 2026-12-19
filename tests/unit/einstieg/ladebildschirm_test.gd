## Prüft [Ladebildschirm] und [LadebildschirmWerte] (einstieg/003, AC-1 und AC-2; GDD Einstieg AC-1, Regel 1):
## Schriftzug aus den Darstellungsdaten, kein Bedienelement, keine Bewegung, Ende mit dem Ladeergebnis.
## Pixelgleiche Screenshots belegt der Chromium-Lauf (headless zeichnet nichts); hier steht der Zustand, der sie trägt.
extends GdUnitTestSuite

const DATEI: String = "res://assets/data/darstellung/ladebildschirm.json"
const SZENE: String = "res://src/anzeige/einstieg/ladebildschirm.tscn"
const FakeSpeicherKlasse: GDScript = preload("res://tests/support/fakes/fake_speicher.gd")


func _werte() -> LadebildschirmWerte:
	return LadebildschirmWerte.aus_text(FileAccess.get_file_as_string(DATEI))


func _bild(speicher: SpeicherPort) -> Ladebildschirm:
	var bild: Ladebildschirm = load(SZENE).instantiate()
	bild.einrichten(_werte())
	bild.verdrahten(speicher.geladen)
	add_child(bild)
	return bild


func _ergebnis(code: StringName) -> LadeErgebnis:
	var le: LadeErgebnis = LadeErgebnis.new()
	le.code = code
	return le


func _zustand(bild: Ladebildschirm) -> Array:
	var s: Label = bild.schriftzug()
	return [bild.visible, bild.get_child_count(), bild.position, bild.size, bild.modulate, bild.scale,
			s.text, s.position, s.size, s.modulate, s.get_theme_color(&"font_color")]


func test_werte_stehen_in_der_datei_und_entsprechen_gdd_und_ux() -> void:
	var w: LadebildschirmWerte = _werte()
	assert_object(w).is_not_null()
	assert_str(w.text).is_equal("Ocean Trade Dominion")
	assert_str(w.grund.to_html(false).to_upper()).is_equal("0C3440")
	assert_str(w.schrift.to_html(false).to_upper()).is_equal("ECE4D4")
	assert_int(w.schrift_groesse).is_equal(28)
	assert_float(w.laufweite).is_equal_approx(0.15, 0.0001)
	assert_int(w.rand_px).is_equal(16)


func test_werte_lehnen_ungueltige_texte_ab() -> void:
	assert_object(LadebildschirmWerte.aus_text("")).is_null()
	assert_object(LadebildschirmWerte.aus_text("[]")).is_null()
	assert_object(LadebildschirmWerte.aus_text('{"text": "x"}')).is_null()
	var roh: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(DATEI))
	roh["grund"] = "kein-farbwert"
	assert_object(LadebildschirmWerte.aus_text(JSON.stringify(roh))).is_null()
	roh = JSON.parse_string(FileAccess.get_file_as_string(DATEI))
	roh["schrift_groesse"] = 0
	assert_object(LadebildschirmWerte.aus_text(JSON.stringify(roh))).is_null()
	roh["schrift_groesse"] = 28.5
	assert_object(LadebildschirmWerte.aus_text(JSON.stringify(roh))).is_null()
	roh = JSON.parse_string(FileAccess.get_file_as_string(DATEI))
	roh.erase("rand_px")
	assert_object(LadebildschirmWerte.aus_text(JSON.stringify(roh))).is_null()
	roh["rand_px"] = -1
	assert_object(LadebildschirmWerte.aus_text(JSON.stringify(roh))).is_null()


# AC-1: Schriftzug und Grund stehen aus den Daten, der Schriftzug ist mittig.
func test_ac1_zeigt_grund_und_schriftzug_aus_den_daten() -> void:
	var bild: Ladebildschirm = auto_free(_bild(auto_free(FakeSpeicherKlasse.new())))
	var s: Label = bild.schriftzug()
	assert_str(s.text).is_equal("Ocean Trade Dominion")
	assert_int(s.horizontal_alignment).is_equal(HORIZONTAL_ALIGNMENT_CENTER)
	assert_int(s.vertical_alignment).is_equal(VERTICAL_ALIGNMENT_CENTER)
	assert_bool(s.get_theme_color(&"font_color").is_equal_approx(_werte().schrift)).is_true()
	assert_int(s.get_theme_font_size(&"font_size")).is_equal(28)
	var grund: ColorRect = bild.get_node("Grund")
	assert_bool(grund.color.is_equal_approx(_werte().grund)).is_true()
	var f: FontVariation = s.get_theme_font(&"font") as FontVariation
	assert_int(f.spacing_glyph).is_equal(4)
	assert_int(_werte().abstand_px).is_equal(4)


# Der lange Spielname bricht nach ganzen Wörtern um und hält den Seitenrand aus den Daten.
func test_ac1_langer_name_bricht_um_und_haelt_den_rand() -> void:
	# Arrange
	var bild: Ladebildschirm = auto_free(_bild(auto_free(FakeSpeicherKlasse.new())))
	# Act
	var s: Label = bild.schriftzug()
	# Assert
	assert_int(s.autowrap_mode).is_equal(TextServer.AUTOWRAP_WORD_SMART)
	assert_float(s.offset_left).is_equal(16.0)
	assert_float(s.offset_right).is_equal(-16.0)


# AC-1: kein Bedienelement, nichts nimmt Maus oder Fokus an.
func test_ac1_ohne_bedienelement() -> void:
	var bild: Ladebildschirm = auto_free(_bild(auto_free(FakeSpeicherKlasse.new())))
	var knoten: Array[Node] = bild.find_children("*", "", true, false)
	knoten.append(bild)
	for k: Node in knoten:
		assert_bool(k is BaseButton or k is LineEdit or k is TextEdit or k is Range or k is Tree or k is ItemList
				or k is TabBar or k is OptionButton).is_false()
		var c: Control = k as Control
		assert_int(c.mouse_filter).is_equal(Control.MOUSE_FILTER_IGNORE)
		assert_int(c.focus_mode).is_equal(Control.FOCUS_NONE)


# AC-1: Ohne Bewegung: kein Prozess, keine Tween-, Timer- oder Animationsknoten, und das Bild gleicht sich nach
# 0,5 s und 1,5 s Wartezeit (30 und 90 Bilder statt Echtzeit; Zustand der Knoten, die Pixel prüft der Chromium-Lauf).
func test_ac1_ohne_bewegung_zustand_nach_halber_und_anderthalb_sekunden_gleich() -> void:
	var speicher: SpeicherPort = auto_free(FakeSpeicherKlasse.new())
	var bild: Ladebildschirm = auto_free(_bild(speicher))
	assert_bool(bild.is_processing()).is_false()
	assert_bool(bild.is_physics_processing()).is_false()
	assert_int(bild.get_tree().get_processed_tweens().size()).is_equal(0)
	for k: Node in bild.find_children("*", "", true, false):
		assert_bool(k is AnimationPlayer or k is Timer or k is AnimationTree or k is GPUParticles2D).is_false()
		assert_bool(k.is_processing()).is_false()
	var t0: Array = _zustand(bild)
	for i: int in 30:
		await get_tree().process_frame
	var t1: Array = _zustand(bild)
	for i: int in 60:
		await get_tree().process_frame
	var t2: Array = _zustand(bild)
	assert_array(t1).is_equal(t0)
	assert_array(t2).is_equal(t0)
	assert_int(bild.get_tree().get_processed_tweens().size()).is_equal(0)
	assert_bool(bild.ist_beendet()).is_false()


# AC-2: Mit `geladen` endet der Bildschirm im selben Bild, meldet den Code und gibt sich frei.
func test_ac2_endet_mit_geladen_und_meldet_den_code() -> void:
	var speicher: SpeicherPort = auto_free(FakeSpeicherKlasse.new())
	var bild: Ladebildschirm = _bild(speicher)
	var codes: Array[StringName] = []
	bild.beendet.connect(func(code: StringName) -> void: codes.append(code))
	speicher.geladen.emit(_ergebnis(&"L2"))
	assert_bool(bild.ist_beendet()).is_true()
	assert_bool(bild.visible).is_false()
	assert_array(codes).is_equal([&"L2"])
	await get_tree().process_frame
	assert_bool(is_instance_valid(bild)).is_false()


# AC-2: Ein zweites `geladen` bewirkt nichts mehr.
func test_ac2_zweites_geladen_meldet_nicht_noch_einmal() -> void:
	var speicher: SpeicherPort = auto_free(FakeSpeicherKlasse.new())
	var bild: Ladebildschirm = _bild(speicher)
	var zahl: Array[int] = [0]
	bild.beendet.connect(func(_code: StringName) -> void: zahl[0] += 1)
	speicher.geladen.emit(_ergebnis(&"L1"))
	speicher.geladen.emit(_ergebnis(&"L3"))
	assert_int(zahl[0]).is_equal(1)
