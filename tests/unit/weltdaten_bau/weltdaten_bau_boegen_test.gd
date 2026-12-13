## Prüft Bogenzahl, Knick und Überlauf des Bauwerkzeugs
## (Weltdaten Story 018, TR-weltdaten-008, GDD AC-07, AC-30 und AC-09).
extends GdUnitTestSuite

var _konst: WerkzeugKonstanten


func before_test() -> void:
	_konst = WerkzeugKonstanten.laden()


func _bogen(a: Vector2i, k: Vector2i, b: Vector2i) -> Array[Vector2i]:
	var bogen: Array[Vector2i] = [a, k, b]
	return bogen


## Zwei Bögen mit Verbindungspunkt (200,200) und erstem Kontrollpunkt (100,200).
func _knick(k2: Vector2i) -> Dictionary:
	var v: Vector2i = Vector2i(200, 200)
	return {Vector2i(5, 9): [_bogen(Vector2i(0, 200), Vector2i(100, 200), v), _bogen(v, k2, Vector2i(400, 200))]}


func _land(liste: Array) -> LandPruefung.LandErgebnis:
	return LandPruefung.boegen_pruefen([GeometrieK.umriss()], GeometrieK.haefen(),
			{Vector2i(1, 2): liste}, _konst.segmente, _konst.hafen_freiraum)


func test_knick_max_kommt_aus_werkzeug_json() -> void:
	assert_int(_konst.knick_max).is_equal(5)
	assert_bool(_konst.gueltig()).is_true()


# AC 1: drei Bögen brechen ab und nennen das Paar
func test_drei_boegen_verstossen() -> void:
	var b: Array[Vector2i] = _bogen(Vector2i(0, 0), Vector2i(1, 1), Vector2i(2, 2))
	var erg: BogenPruefung.BogenErgebnis = BogenPruefung.bogenzahl_pruefen({Vector2i(3, 4): [b, b, b]})
	assert_bool(erg.bestanden()).is_false()
	assert_str(erg.verstoesse[0].art).is_equal(BogenPruefung.ART_ZU_VIELE)
	assert_str(erg.verstoesse[0].text()).contains("3-4")


# AC 1: ein oder zwei Bögen (und keiner) bestehen die Zahl
func test_ein_und_zwei_boegen_bestehen_zahl() -> void:
	var b: Array[Vector2i] = _bogen(Vector2i(0, 0), Vector2i(1, 1), Vector2i(2, 2))
	assert_bool(BogenPruefung.bogenzahl_pruefen({Vector2i(1, 2): [b], Vector2i(1, 3): [b, b]}).bestanden()).is_true()


# AC 1: zwei Bögen über Land brechen ab
func test_zwei_boegen_ueber_land_verstossen() -> void:
	var schlecht1: Array[Vector2i] = _bogen(GeometrieK.HAFEN_1, Vector2i(160, 250), Vector2i(60, 300))
	var schlecht2: Array[Vector2i] = _bogen(Vector2i(60, 300), Vector2i(160, 330), GeometrieK.HAFEN_2)
	assert_bool(_land([schlecht1, schlecht2]).bestanden()).is_false()


# AC 1: zwei Bögen über Wasser bestehen, auch wenn einer gereicht hätte
func test_zwei_boegen_ueber_wasser_bestehen_auch_wenn_einer_reicht() -> void:
	var eins: Array[Vector2i] = _bogen(GeometrieK.HAFEN_1, Vector2i(40, 300), GeometrieK.HAFEN_2)
	assert_bool(_land([eins]).bestanden()).is_true()
	var a: Array[Vector2i] = _bogen(GeometrieK.HAFEN_1, Vector2i(40, 250), Vector2i(60, 300))
	var b: Array[Vector2i] = _bogen(Vector2i(60, 300), Vector2i(40, 350), GeometrieK.HAFEN_2)
	assert_bool(_land([a, b]).bestanden()).is_true()
	assert_bool(BogenPruefung.bogenzahl_pruefen({Vector2i(1, 2): [a, b]}).bestanden()).is_true()


# AC 2: (300,200) und (300,208) bestehen
func test_knick_0_und_8_bestehen() -> void:
	assert_bool(BogenPruefung.knick_pruefen(_knick(Vector2i(300, 200)), _konst.knick_max).bestanden()).is_true()
	assert_bool(BogenPruefung.knick_pruefen(_knick(Vector2i(300, 208)), _konst.knick_max).bestanden()).is_true()


# AC 2: (300,210) bricht mit Paar und Winkel ab
func test_knick_210_bricht_ab_mit_paar_und_winkel() -> void:
	var erg: BogenPruefung.BogenErgebnis = BogenPruefung.knick_pruefen(_knick(Vector2i(300, 210)), _konst.knick_max)
	assert_int(erg.verstoesse.size()).is_equal(1)
	var v: BogenPruefung.BogenBefund = erg.verstoesse[0]
	assert_str(v.art).is_equal(BogenPruefung.ART_KNICK)
	assert_that(v.paar).is_equal(Vector2i(5, 9))
	assert_float(v.winkel).is_equal_approx(5.7106, 0.001)
	assert_str(v.text()).contains("5-9")
	assert_str(v.text()).contains("5.71")


# Rückwärtsknick (Umkehr) ist ein Knick
func test_umkehr_ist_knick() -> void:
	assert_bool(BogenPruefung.knick_pruefen(_knick(Vector2i(100, 200 + 1)), 5).bestanden()).is_false()


# AC 2: genau knick_max besteht (Steigung tan 5° nicht ganzzahlig, daher mit knick_max 45 und 1:1)
func test_winkel_gleich_knick_max_besteht() -> void:
	var erg: BogenPruefung.BogenErgebnis = BogenPruefung.knick_pruefen(_knick(Vector2i(300, 300)), 45)
	assert_bool(erg.bestanden()).is_true()
	assert_bool(BogenPruefung.knick_pruefen(_knick(Vector2i(300, 300)), 44).bestanden()).is_false()


# AC 3: Kontrollpunkt auf dem Verbindungspunkt bricht ab
func test_kontrollpunkt_auf_verbindungspunkt_bricht_ab() -> void:
	var erg: BogenPruefung.BogenErgebnis = BogenPruefung.knick_pruefen(_knick(Vector2i(200, 200)), 5)
	assert_str(erg.verstoesse[0].art).is_equal(BogenPruefung.ART_KONTROLLPUNKT_AUF_VERBINDUNG)
	assert_str(erg.verstoesse[0].text()).contains("5-9")
	var v: Vector2i = Vector2i(200, 200)
	var erster: Dictionary = {Vector2i(5, 9): [_bogen(Vector2i(0, 200), v, v), _bogen(v, Vector2i(300, 200), Vector2i(400, 200))]}
	assert_bool(BogenPruefung.knick_pruefen(erster, 5).bestanden()).is_false()


# Verbindungspunkte, die nicht zusammenfallen, brechen ab
func test_verbindungspunkt_ungleich_bricht_ab() -> void:
	var d: Dictionary = {Vector2i(1, 2): [_bogen(Vector2i(0, 0), Vector2i(5, 5), Vector2i(10, 10)),
			_bogen(Vector2i(11, 10), Vector2i(15, 15), Vector2i(20, 20))]}
	assert_str(BogenPruefung.knick_pruefen(d, 5).verstoesse[0].art).is_equal(BogenPruefung.ART_VERBINDUNG_UNGLEICH)


# Ein einzelner Bogen hat keinen Knick
func test_ein_bogen_hat_keinen_knick() -> void:
	var d: Dictionary = {Vector2i(1, 2): [_bogen(Vector2i(0, 0), Vector2i(5, 50), Vector2i(10, 10))]}
	assert_bool(BogenPruefung.knick_pruefen(d, 5).bestanden()).is_true()


# AC 3: Überlauf hinter B und hinter A warnt ohne Abbruch und nennt das Paar
func test_ueberlauf_hinter_hafen_warnt_ohne_abbruch() -> void:
	var hinter_b: Dictionary = {Vector2i(2, 7): [_bogen(Vector2i(0, 0), Vector2i(150, 0), Vector2i(100, 0))]}
	var erg: BogenPruefung.BogenErgebnis = BogenPruefung.ueberlauf_pruefen(hinter_b)
	assert_bool(erg.bestanden()).is_true()
	assert_int(erg.warnungen.size()).is_equal(1)
	assert_str(erg.warnungen[0].text()).contains("2-7")
	var hinter_a: Dictionary = {Vector2i(2, 7): [_bogen(Vector2i(0, 0), Vector2i(-50, 0), Vector2i(100, 0))]}
	assert_int(BogenPruefung.ueberlauf_pruefen(hinter_a).warnungen.size()).is_equal(1)


# AC 3: K zwischen den Enden, auf einem Ende oder neben der Geraden warnt nicht
func test_kein_ueberlauf_bei_gerade_endpunkt_oder_seitlich() -> void:
	for k: Vector2i in [Vector2i(50, 0), Vector2i(0, 0), Vector2i(100, 0), Vector2i(150, 1)]:
		var d: Dictionary = {Vector2i(1, 2): [_bogen(Vector2i(0, 0), k, Vector2i(100, 0))]}
		assert_array(BogenPruefung.ueberlauf_pruefen(d).warnungen).is_empty()


# Beim Pfad aus zwei Bögen zählt nur das Hafenende, nicht der Verbindungspunkt
func test_ueberlauf_zaehlt_nur_hafenende() -> void:
	var v: Vector2i = Vector2i(100, 0)
	var d: Dictionary = {Vector2i(1, 2): [_bogen(Vector2i(0, 0), Vector2i(150, 0), v), _bogen(v, Vector2i(-50, 0), Vector2i(200, 0))]}
	assert_array(BogenPruefung.ueberlauf_pruefen(d).warnungen).is_empty()
	var d2: Dictionary = {Vector2i(1, 2): [_bogen(Vector2i(0, 0), Vector2i(-50, 0), v), _bogen(v, Vector2i(300, 0), Vector2i(200, 0))]}
	var w: Array[BogenPruefung.BogenBefund] = BogenPruefung.ueberlauf_pruefen(d2).warnungen
	assert_int(w.size()).is_equal(2)
	assert_int(w[0].bogen_index).is_equal(0)
	assert_int(w[1].bogen_index).is_equal(1)
