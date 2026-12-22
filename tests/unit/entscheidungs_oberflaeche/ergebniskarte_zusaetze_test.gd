## Prüft die Zusätze und die Ruhe der [Ergebniskarte] (Entscheidungs-Oberfläche Story 030; Nachweis AC-67, AC-68, AC-69;
## GDD nachweis.md UI Requirements, Game Feel „Ergebniskarten erscheinen“, Audio „Keine Töne“): „aufgelöst“ ohne Kerbe,
## „Fenster 48 h“, Betrag nach 1 000 ms sichtbarer Zeit unverändert, 0 Wiedergaben. Daten aus der Factory, kein I/O.
extends GdUnitTestSuite

const Eintraege: GDScript = preload("res://tests/unit/entscheidungs_oberflaeche/fixtures/nachweis_eintraege.gd")

## Sichtbare Zeit zwischen den beiden Screenshots aus AC-68 (Grenzwert des Kriteriums).
const SICHTBAR_MS: int = 1_000
## Schritt der injizierten Zeitquelle je Bild (60 Bilder je Sekunde, abgerundet).
const SCHRITT_MS: int = 16


## Spion auf dem Audio-Weg der Oberfläche (Nachweis AC-69): Zählt jede Wiedergabe, die im beobachteten Baum beginnt. Ein
## Ton in Godot braucht einen `AudioStreamPlayer`, `AudioStreamPlayer2D` oder `AudioStreamPlayer3D`; der Spion zählt jeden,
## der mit Autoplay in den Baum kommt oder am Ende spielt. Kein I/O, kein echtes Audio.
class AudioSpion extends RefCounted:
	## Zahl der gestarteten Wiedergaben.
	var wiedergaben: int = 0
	## Zahl der gesehenen Audio-Knoten.
	var spieler: int = 0

	var _baum: SceneTree
	var _gezaehlt: Array[Node] = []

	## Beobachtet [param baum] ab jetzt.
	func beobachten(baum: SceneTree) -> void:
		_baum = baum
		baum.node_added.connect(_knoten_neu)

	## Beendet die Beobachtung und zählt Audio-Knoten unter [param wurzel], die gerade spielen.
	func abschliessen(wurzel: Node) -> void:
		if _baum != null and _baum.node_added.is_connected(_knoten_neu):
			_baum.node_added.disconnect(_knoten_neu)
		for knoten: Node in wurzel.find_children("*", "", true, false):
			if _ist_spieler(knoten):
				spieler += 1
				if knoten.get(&"playing") and not _gezaehlt.has(knoten):
					wiedergaben += 1

	func _knoten_neu(knoten: Node) -> void:
		if _ist_spieler(knoten) and (knoten.get(&"autoplay") or knoten.get(&"playing")):
			_gezaehlt.append(knoten)
			wiedergaben += 1

	func _ist_spieler(knoten: Node) -> bool:
		return knoten is AudioStreamPlayer or knoten is AudioStreamPlayer2D or knoten is AudioStreamPlayer3D


func _karte(daten: Ergebniskarte.Daten) -> Ergebniskarte:
	var karte: Ergebniskarte = auto_free(Ergebniskarte.new(Eintraege.werte(), daten))
	add_child(karte)
	return karte


func _text(karte: Node, knoten: String) -> String:
	return (karte.find_child(knoten, true, false) as Label).text


## Alle Texte der Karte in Baumreihenfolge, als Abbild dessen, was ein Screenshot zeigt.
func _bild(karte: Node) -> Array[String]:
	var texte: Array[String] = []
	for knoten: Node in karte.find_children("*", "Label", true, false):
		texte.append((knoten as Label).text)
	return texte


# AC-67: Die Karte aus AC-47 trägt „aufgelöst“ und hat keine Kerbe (nicht antippbar, Nachweis Regel 4).
func test_ac67_aufgeloest_traegt_zusatz_und_ist_nicht_antippbar() -> void:
	# Arrange / Act
	var karte: Ergebniskarte = _karte(Eintraege.aufgeloest_ac47())
	# Assert
	assert_str(_text(karte, "Zusatz0")).is_equal("aufgelöst")
	assert_bool(karte.ist_antippbar()).is_false()
	assert_int(karte.mouse_filter).is_equal(Control.MOUSE_FILTER_IGNORE)
	assert_object(karte.find_child("Pille", true, false)).is_not_null()
	assert_object(karte.find_child("Betrag", true, false)).is_not_null()


# AC-67 Gegenprobe: Eine Karte mit Kerbe ist antippbar.
func test_ac67_karte_mit_kerbe_ist_antippbar() -> void:
	# Arrange / Act
	var karte: Ergebniskarte = _karte(Eintraege.fenster_48h_ac55())
	# Assert
	assert_bool(karte.ist_antippbar()).is_true()


# AC-67: Die Karte aus AC-55 nennt „Fenster 48 h“ in eigener Zeile.
func test_ac67_fenster_am_hoechstwert_nennt_fenster_48_h() -> void:
	# Arrange / Act
	var karte: Ergebniskarte = _karte(Eintraege.fenster_48h_ac55())
	# Assert
	var zusatz: Label = karte.find_child("Zusatz0", true, false)
	assert_str(zusatz.text).is_equal("Fenster 48 h")
	assert_object(zusatz.get_parent()).is_same(karte.get_node("Spalte"))


# AC-68: Betrag und alle Texte sind nach 0 ms und nach 1 000 ms sichtbarer Zeit gleich; kein Tween, kein Takt.
func test_ac68_betrag_nach_1000_ms_sichtbarer_zeit_unveraendert() -> void:
	# Arrange
	var karte: Ergebniskarte = _karte(Eintraege.e1_ac6())
	var betrag_0ms: String = _text(karte, "Betrag")
	var bild_0ms: Array[String] = _bild(karte)
	# Act: die injizierte Zeitquelle zählt je Bild SCHRITT_MS, bis SICHTBAR_MS erreicht sind.
	var sichtbar_ms: int = 0
	while sichtbar_ms < SICHTBAR_MS:
		await get_tree().process_frame
		sichtbar_ms += SCHRITT_MS
	# Assert
	assert_int(sichtbar_ms).is_greater_equal(SICHTBAR_MS)
	assert_str(_text(karte, "Betrag")).is_equal(betrag_0ms)
	assert_str(betrag_0ms).is_equal("+6\u202f300,00 Geld in 8 h")
	assert_array(_bild(karte)).is_equal(bild_0ms)
	assert_array(get_tree().get_processed_tweens()).is_empty()
	for knoten: Node in [karte] + karte.find_children("*", "", true, false):
		assert_bool(knoten.is_processing()).is_false()


# AC-69: Beim Öffnen einer Liste mit positivem, negativem und „großem“ Ergebnis startet der Spion 0 Wiedergaben.
func test_ac69_oeffnen_der_liste_startet_null_wiedergaben() -> void:
	for daten: Ergebniskarte.Daten in [Eintraege.e1_ac6(), Eintraege.minus_mittel(), Eintraege.fenster_ac39()[2]]:
		# Arrange
		var spion: AudioSpion = AudioSpion.new()
		var liste: VBoxContainer = auto_free(VBoxContainer.new())
		spion.beobachten(get_tree())
		# Act
		add_child(liste)
		liste.add_child(Ergebniskarte.new(Eintraege.werte(), daten))
		await get_tree().process_frame
		spion.abschliessen(liste)
		# Assert
		assert_int(spion.wiedergaben).is_equal(0)
		assert_int(spion.spieler).is_equal(0)


# Gegenprobe zum Spion: Ein Audio-Knoten mit Autoplay im beobachteten Baum zählt als Wiedergabe.
func test_spion_zaehlt_einen_audio_knoten_mit_autoplay() -> void:
	# Arrange
	var spion: AudioSpion = AudioSpion.new()
	var wurzel: Node = auto_free(Node.new())
	var spieler: AudioStreamPlayer = AudioStreamPlayer.new()
	spieler.autoplay = true
	wurzel.add_child(spieler)
	spion.beobachten(get_tree())
	# Act
	add_child(wurzel)
	spion.abschliessen(wurzel)
	# Assert
	assert_int(spion.wiedergaben).is_equal(1)
	assert_int(spion.spieler).is_equal(1)


# Nachweis Regel 14 und Visual (nachweis.md:402): „Einmalig gezahlt: {Geld}“ steht direkt unter dem Betrag im Stil der
# Betrag-Zeile; die Karte wird um diese Zeile höher (Höhenrechnung des Sheets). Leer: keine Zeile, keine Lücke.
func test_einmalig_gezahlt_steht_unter_dem_betrag_und_zaehlt_in_der_hoehe() -> void:
	var ohne: Ergebniskarte = _karte(Eintraege.e1_ac6())
	var mit_daten: Ergebniskarte.Daten = Eintraege.e1_ac6()
	mit_daten.einmalig_text = "Einmalig gezahlt: 1 200 000,00 Geld"
	var mit: Ergebniskarte = _karte(mit_daten)
	await get_tree().process_frame
	assert_object(ohne.find_child("Einmalig", true, false)).is_null()
	var zeile: Label = mit.find_child("Einmalig", true, false) as Label
	assert_object(zeile).is_not_null()
	assert_str(zeile.text).is_equal("Einmalig gezahlt: 1 200 000,00 Geld")
	var betrag: Label = mit.find_child("Betrag", true, false) as Label
	assert_int(zeile.get_index()).is_equal(betrag.get_index() + 1)
	assert_object(zeile.get_theme_color(&"font_color")).is_equal(betrag.get_theme_color(&"font_color"))
	assert_int(zeile.get_theme_font_size(&"font_size")).is_equal(betrag.get_theme_font_size(&"font_size"))
	assert_float(mit.get_combined_minimum_size().y).is_greater(ohne.get_combined_minimum_size().y)


# --- Wischen (die Karte steht in den Scrollbereichen von Rückkehr-Blatt und Logbuch) ---------------------------------

func _maus(gedrueckt: bool, ort: Vector2) -> InputEventMouseButton:
	var m := InputEventMouseButton.new()
	m.device = InputEvent.DEVICE_ID_EMULATION
	m.button_index = MOUSE_BUTTON_LEFT
	m.button_mask = MOUSE_BUTTON_MASK_LEFT if gedrueckt else 0
	m.pressed = gedrueckt
	m.position = ort
	m.global_position = ort
	return m


func test_wischen_auf_karte_mit_kerbe_scrollt_und_meldet_kein_loslassen() -> void:
	var touch_vorher: bool = Input.emulate_touch_from_mouse
	Input.emulate_touch_from_mouse = true
	var bild: SubViewport = auto_free(SubViewport.new())
	bild.size = Vector2i(300, 200)
	add_child(bild)
	var rolle := ScrollContainer.new()
	rolle.size = Vector2(300, 200)
	bild.add_child(rolle)
	var daten := Ergebniskarte.Daten.new()
	daten.kerbe = true
	var karte := Ergebniskarte.new(Eintraege.werte(), daten)
	karte.custom_minimum_size = Vector2(280, 900)
	rolle.add_child(karte)
	var gemeldet: Array[bool] = []
	karte.gui_input.connect(func(e: InputEvent) -> void:
		if e is InputEventMouseButton:
			gemeldet.append((e as InputEventMouseButton).pressed))
	await get_tree().process_frame
	await get_tree().process_frame

	bild.push_input(_maus(true, Vector2(100, 150)), true)
	for i: int in 5:
		var z := InputEventMouseMotion.new()
		z.device = InputEvent.DEVICE_ID_EMULATION
		z.button_mask = MOUSE_BUTTON_MASK_LEFT
		z.position = Vector2(100, 150 - 20 * (i + 1))
		z.global_position = z.position
		z.relative = Vector2(0, -20)
		bild.push_input(z, true)
		await get_tree().process_frame
	bild.push_input(_maus(false, Vector2(100, 50)), true)
	assert_int(rolle.scroll_vertical).is_greater(0)
	assert_array(gemeldet).is_equal([true] as Array[bool])

	# Danach zählt ein Tipp wieder, sobald der Bereich steht.
	await rolle.scroll_ended
	await get_tree().process_frame
	bild.push_input(_maus(true, Vector2(100, 100)), true)
	bild.push_input(_maus(false, Vector2(100, 100)), true)
	Input.emulate_touch_from_mouse = touch_vorher
	assert_array(gemeldet).is_equal([true, true, false] as Array[bool])
	assert_bool(karte.ist_antippbar()).is_true()
