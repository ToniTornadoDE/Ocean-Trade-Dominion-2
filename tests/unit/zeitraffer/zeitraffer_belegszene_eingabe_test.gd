## Regressionstest Touch im Web-Testbau: Die Belegszenen von Rückkehr und Logbuch rendern in einen SubViewport. Ihr
## SubViewportContainer war 0 × 0 groß, nahm darum kein Zeiger-Ereignis an und gab keines weiter; der Tipp auf das
## Segment „Neu“ blieb im Web ohne Wirkung (weder Karte noch Fläche darunter waren beteiligt). Der Tipp geht hier als
## nachgebildetes Maus-Ereignis (wie `emulate_mouse_from_touch`, ADR-0007 §7) in den Viewport der Szene.
extends GdUnitTestSuite

const SZENE: String = "res://tests/web/zeitraffer_logbuch_szene.tscn"
const BILD: Vector2i = Vector2i(390, 844)


func _tippen(sv: SubViewport, punkt: Vector2) -> void:
	for gedrueckt: bool in [true, false]:
		var e: InputEventMouseButton = InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_LEFT
		e.pressed = gedrueckt
		e.position = punkt
		e.global_position = punkt
		sv.push_input(e)


func test_tipp_auf_neu_erreicht_das_logbuch_in_der_belegszene() -> void:
	var aussen: SubViewport = auto_free(SubViewport.new())
	aussen.size = BILD
	add_child(aussen)
	var szene: Control = load(SZENE).instantiate()
	aussen.add_child(szene)
	for i: int in 12:
		await get_tree().process_frame
	var rahmen: SubViewportContainer = szene.get_child(0) as SubViewportContainer
	assert_vector(rahmen.size).is_equal(Vector2(BILD))
	var blatt: LogbuchBlatt = null
	for n: Node in szene.find_children("*", "", true, false):
		if n is LogbuchBlatt:
			blatt = n
	assert_object(blatt).is_not_null()
	assert_int(blatt.filter()).is_equal(LogbuchBlatt.Filter.ALLE)
	var neu: Button = blatt.find_child("Neu", true, false) as Button
	_tippen(aussen, neu.get_global_rect().get_center())
	await get_tree().process_frame
	assert_int(blatt.filter()).is_equal(LogbuchBlatt.Filter.NEU)
