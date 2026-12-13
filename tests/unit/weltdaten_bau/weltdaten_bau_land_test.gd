## Prüft die Land-Kollision der Bögen im Bauwerkzeug (Weltdaten Story 017, TR-weltdaten-008,
## AC-06, GDD Edge Case „Wenn ein Bogen über Land führt“) an Fixture `K`.
extends GdUnitTestSuite

var _konst: WerkzeugKonstanten


func before_test() -> void:
	_konst = WerkzeugKonstanten.laden()


func _bogen(a: Vector2i, k: Vector2i, b: Vector2i) -> Array[Vector2i]:
	var bogen: Array[Vector2i] = [a, k, b]
	return bogen


func _pruefen(bogen: Array[Vector2i], paar: Vector2i) -> Array[LandPruefung.LandVerstoss]:
	var h: Dictionary = GeometrieK.haefen()
	return LandPruefung.bogen_pruefen(GeometrieK.umriss(), bogen, paar, h[paar.x] as Vector2i,
			h[paar.y] as Vector2i, _konst.segmente, _konst.hafen_freiraum)


func _arten(v: Array[LandPruefung.LandVerstoss]) -> Array[String]:
	var arten: Array[String] = []
	for e: LandPruefung.LandVerstoss in v:
		if not arten.has(e.art):
			arten.append(e.art)
	return arten


func test_hafen_freiraum_kommt_aus_werkzeug_json() -> void:
	assert_int(_konst.hafen_freiraum).is_equal(14)
	assert_bool(_konst.gueltig()).is_true()


# AC 1: Bogen 1-2 mit K (160,300) bleibt ganz im Land, schneidet die Küste außerhalb der Kreise nie
func test_bogen_ganz_im_land_verstoesst_ohne_kantenschnitt() -> void:
	var v: Array[LandPruefung.LandVerstoss] = _pruefen(
			_bogen(GeometrieK.HAFEN_1, Vector2i(160, 300), GeometrieK.HAFEN_2), Vector2i(1, 2))
	assert_array(v).is_not_empty()
	assert_array(_arten(v)).contains_exactly([LandPruefung.ART_IM_UMRISS])
	assert_str(v[0].text()).contains("1-2")
	assert_str(v[0].text()).contains("\"K\"")


# AC 1: gerader Bogen 3-4 quert das Land
func test_gerader_bogen_ueber_land_verstoesst() -> void:
	var v: Array[LandPruefung.LandVerstoss] = _pruefen(
			_bogen(GeometrieK.HAFEN_3, Vector2i(150, 300), GeometrieK.HAFEN_4), Vector2i(3, 4))
	assert_array(v).is_not_empty()
	assert_array(_arten(v)).contains(LandPruefung.ART_KANTE)
	assert_str(v[0].text()).contains("3-4")


# AC 2: Bogen 1-2 mit K (40,300) über Wasser, Küste nur an den Enden im Kreis
func test_bogen_ueber_wasser_besteht() -> void:
	assert_array(_pruefen(
			_bogen(GeometrieK.HAFEN_1, Vector2i(40, 300), GeometrieK.HAFEN_2), Vector2i(1, 2))).is_empty()


# AC 2: Bogen 1-3 mit K (110,210) berührt Land nur innerhalb von hafen_freiraum
func test_bogen_beruehrt_land_nur_im_kreis_besteht() -> void:
	assert_array(_pruefen(
			_bogen(GeometrieK.HAFEN_1, Vector2i(110, 210), GeometrieK.HAFEN_3), Vector2i(1, 3))).is_empty()


# AC 3: Bogen 1-3 mit K (130,230) verlässt den Kreis im Land und schneidet die Küste
func test_bogen_verlaesst_kreis_im_land_verstoesst() -> void:
	var v: Array[LandPruefung.LandVerstoss] = _pruefen(
			_bogen(GeometrieK.HAFEN_1, Vector2i(130, 230), GeometrieK.HAFEN_3), Vector2i(1, 3))
	assert_array(v).is_not_empty()
	assert_array(_arten(v)).contains(LandPruefung.ART_KANTE)


# Kreisgröße zählt: ohne Freiraum bricht auch der Bogen 1-3 mit K (110,210) ab
func test_freiraum_null_macht_beruehrung_zum_verstoss() -> void:
	var h: Dictionary = GeometrieK.haefen()
	var v: Array[LandPruefung.LandVerstoss] = LandPruefung.bogen_pruefen(GeometrieK.umriss(),
			_bogen(GeometrieK.HAFEN_1, Vector2i(110, 210), GeometrieK.HAFEN_3), Vector2i(1, 3),
			h[1] as Vector2i, h[3] as Vector2i, _konst.segmente, 0)
	assert_array(v).is_not_empty()


# Rand: Berührung einer Ecke außerhalb der Kreise ist ein Verstoß
func test_beruehrung_einer_ecke_ausserhalb_der_kreise_verstoesst() -> void:
	var v: Array[LandPruefung.LandVerstoss] = LandPruefung.bogen_pruefen(GeometrieK.umriss(),
			_bogen(Vector2i(60, 140), Vector2i(100, 100), Vector2i(140, 60)), Vector2i(1, 2),
			Vector2i(60, 140), Vector2i(140, 60), _konst.segmente, _konst.hafen_freiraum)
	assert_array(v).is_not_empty()
	assert_array(_arten(v)).contains(LandPruefung.ART_KANTE)


# Rand: ein Bogen ganz im Kreis entfällt, auch wenn er im Land liegt
func test_bogen_ganz_im_kreis_entfaellt() -> void:
	var v: Array[LandPruefung.LandVerstoss] = LandPruefung.bogen_pruefen(GeometrieK.umriss(),
			_bogen(Vector2i(150, 300), Vector2i(153, 300), Vector2i(156, 300)), Vector2i(1, 2),
			Vector2i(150, 300), Vector2i(150, 310), _konst.segmente, _konst.hafen_freiraum)
	assert_array(v).is_empty()


# Pfad aus zwei Bögen: Verstoß nennt Paar und Index des Bogens, Ergebnis ist deterministisch
func test_pfad_aus_zwei_boegen_nennt_paar_und_bogen() -> void:
	var gut: Array[Vector2i] = _bogen(GeometrieK.HAFEN_1, Vector2i(40, 250), Vector2i(60, 300))
	var schlecht: Array[Vector2i] = _bogen(Vector2i(60, 300), Vector2i(160, 330), GeometrieK.HAFEN_2)
	var erg: LandPruefung.LandErgebnis = LandPruefung.boegen_pruefen([GeometrieK.umriss()],
			GeometrieK.haefen(), {Vector2i(1, 2): [gut, schlecht]}, _konst.segmente, _konst.hafen_freiraum)
	assert_bool(erg.bestanden()).is_false()
	for v: LandPruefung.LandVerstoss in erg.verstoesse:
		assert_that(v.paar).is_equal(Vector2i(1, 2))
		assert_int(v.bogen_index).is_equal(1)
	var wasser: LandPruefung.LandErgebnis = LandPruefung.boegen_pruefen([GeometrieK.umriss()],
			GeometrieK.haefen(), {Vector2i(1, 2): [gut, _bogen(Vector2i(60, 300), Vector2i(40, 350), GeometrieK.HAFEN_2)]},
			_konst.segmente, _konst.hafen_freiraum)
	assert_bool(wasser.bestanden()).is_true()
