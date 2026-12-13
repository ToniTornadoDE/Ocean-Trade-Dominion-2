## Prüft Taktstufen (Liniennetz Story 002, AC-7, AC-30, AC-33, TR-liniennetz-010).
extends GdUnitTestSuite

const R1_PFAD: String = "res://tests/fixtures/liniennetz-und-takt/regeldaten_r1.json"
const EREIGNISSE_PRO_TAG: int = 26000
const E_ETAPPE: int = 3


func _stufen() -> Taktstufen:
	var wurzel: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(R1_PFAD))
	var p: LiniennetzRegeldaten.Pruefung = LiniennetzRegeldaten.aus_abschnitt(wurzel["liniennetz"])
	return Taktstufen.new(p.regeldaten)


func test_ac7_index_zu_takt_s() -> void:
	var t: Taktstufen = _stufen()
	var erwartet: Array[int] = [86400, 43200, 28800, 21600]
	for i: int in 4:
		var e: Taktstufen.Ergebnis = t.takt_s(i)
		assert_bool(e.ok).is_true()
		assert_int(e.wert).is_equal(erwartet[i])
	assert_int(t.stufenzahl()).is_equal(4)


func test_ac30_abfahrten_je_tag() -> void:
	var t: Taktstufen = _stufen()
	var erwartet: Array[int] = [1, 2, 3, 4]
	for i: int in 4:
		var e: Taktstufen.Ergebnis = t.abfahrten_je_tag(i)
		assert_bool(e.ok).is_true()
		assert_int(e.wert).is_equal(erwartet[i])


func test_index_ausserhalb_ist_fehler_ohne_standardwert() -> void:
	var t: Taktstufen = _stufen()
	for i: int in [-1, 4, 99]:
		assert_bool(t.takt_s(i).ok).is_false()
		assert_int(t.takt_s(i).wert).is_equal(-1)
		assert_bool(t.abfahrten_je_tag(i).ok).is_false()
		assert_int(t.abfahrten_je_tag(i).wert).is_equal(-1)


func test_ac33_netzformel_24_linien() -> void:
	var t: Taktstufen = _stufen()
	var linien: Array[Vector2i] = []
	for i: int in 24:
		linien.append(Vector2i(4, 3))
	var n: Taktstufen.Ergebnis = t.abfahrten_pro_tag_netz(linien)
	assert_bool(n.ok).is_true()
	assert_int(n.wert).is_equal(576)
	var a: Taktstufen.Ergebnis = t.anteil_pm(linien, E_ETAPPE, EREIGNISSE_PRO_TAG, Fehlerzaehler.new())
	assert_int(a.wert).is_equal(66)


func test_ac33_eine_linie_zwei_haefen_24h() -> void:
	var t: Taktstufen = _stufen()
	var linien: Array[Vector2i] = [Vector2i(2, 0)]
	assert_int(t.abfahrten_pro_tag_netz(linien).wert).is_equal(2)
	assert_int(t.anteil_pm(linien, E_ETAPPE, EREIGNISSE_PRO_TAG, Fehlerzaehler.new()).wert).is_equal(0)


func test_ac33_e_etappe_aendert_abfahrten_nicht() -> void:
	var t: Taktstufen = _stufen()
	var linien: Array[Vector2i] = [Vector2i(4, 3)]
	var vorher: int = t.abfahrten_pro_tag_netz(linien).wert
	var s: Fehlerzaehler = Fehlerzaehler.new()
	t.anteil_pm(linien, 1, EREIGNISSE_PRO_TAG, s)
	t.anteil_pm(linien, 9, EREIGNISSE_PRO_TAG, s)
	assert_int(t.abfahrten_pro_tag_netz(linien).wert).is_equal(vorher)


func test_ungueltige_linie_im_netz_ist_fehler() -> void:
	var t: Taktstufen = _stufen()
	assert_bool(t.abfahrten_pro_tag_netz([Vector2i(4, 7)] as Array[Vector2i]).ok).is_false()
	assert_bool(t.abfahrten_pro_tag_netz([Vector2i(1, 0)] as Array[Vector2i]).ok).is_false()


func test_ereignisse_null_zaehlt_fehler() -> void:
	var t: Taktstufen = _stufen()
	var s: Fehlerzaehler = Fehlerzaehler.new()
	var a: Taktstufen.Ergebnis = t.anteil_pm([Vector2i(4, 3)] as Array[Vector2i], 3, 0, s)
	assert_int(a.wert).is_equal(0)
	assert_bool(a.ok).is_true()
	assert_int(s.wert).is_equal(1)
