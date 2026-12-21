## Karte Story 008: Treffer mit Vorrang Kerbe > Brennpunkt > Hafen > eigene Linie > fremde Linie > leer (AC-7, AC-19, AC-45).
extends GdUnitTestSuite

const ROTTERDAM: int = 2
const DAKAR: int = 6
const PERTH: int = 8
const LINIE: int = 10
const FREMDE: int = 20
const R: Vector2 = Vector2(100, 100)
const D: Vector2 = Vector2(100, 400)


# Rotterdam und Dakar mit der eigenen Linie als Gerade dazwischen (Bild-dp), dazu Häfen 3 und 4 im Abstand 20.
func _ziele() -> KarteTreffer.Ziele:
	var z: KarteTreffer.Ziele = KarteTreffer.Ziele.new()
	z.haefen = {ROTTERDAM: R, DAKAR: D, 3: Vector2(140, 600), 4: Vector2(160, 600)}
	z.linien[LINIE] = [PackedVector2Array([R, D])]
	z.eigene[LINIE] = true
	return z


func _rumpf(z: KarteTreffer.Ziele, p: Vector2, linie: int) -> void:
	z.ruempfe.append(p)
	z.rumpf_linien.append(linie)


func _treffer(p: Vector2, z: KarteTreffer.Ziele) -> Array:
	var erg: KarteTreffer.Ergebnis = KarteTreffer.bewerten(p, z, KarteFakes.werte())
	return [String(erg.art), Array(erg.kennungen)]


func test_ac7_hafen_schlaegt_die_route() -> void:
	# 10 dp neben Rotterdam, 6 dp neben der Route.
	assert_array(_treffer(Vector2(106, 108), _ziele())).is_equal(["hafen", [ROTTERDAM]])


func test_ac7_engpass_am_hafen_meldet_den_brennpunkt() -> void:
	var z: KarteTreffer.Ziele = _ziele()
	z.brennpunkt_haefen[ROTTERDAM] = true
	assert_array(_treffer(Vector2(106, 108), z)).is_equal(["brennpunkt", [ROTTERDAM, Karte.BRENNPUNKT_ORT_HAFEN]])


func test_ac7_fahrender_rumpf_trifft_seine_linie() -> void:
	var z: KarteTreffer.Ziele = _ziele()
	z.linien[LINIE] = [PackedVector2Array([R, Vector2(160, 250), D])]
	_rumpf(z, Vector2(100, 250), LINIE)
	# Weiter als r_linie vom gezeichneten Bogen, aber auf dem Rumpf.
	assert_array(_treffer(Vector2(102, 250), z)).is_equal(["eigene_linie", [LINIE]])


func test_ac7_rumpf_im_reede_feld_trifft_den_naechsten_hafen() -> void:
	var z: KarteTreffer.Ziele = _ziele()
	_rumpf(z, Vector2(131, 100), 0)
	assert_array(_treffer(Vector2(132, 100), z)).is_equal(["hafen", [ROTTERDAM]])


func test_ac7_rumpf_ohne_linie_am_brennpunkt_hafen_meldet_den_ort_hafen() -> void:
	var z: KarteTreffer.Ziele = _ziele()
	z.brennpunkt_haefen[ROTTERDAM] = true
	_rumpf(z, Vector2(131, 100), 0)
	assert_array(_treffer(Vector2(132, 100), z)).is_equal(["brennpunkt", [ROTTERDAM, Karte.BRENNPUNKT_ORT_HAFEN]])


func test_ac7_23_dp_neben_allem_ist_leer() -> void:
	assert_array(_treffer(Vector2(123, 250), _ziele())).is_equal(["leer", []])


func test_ac7_gleicher_abstand_zu_zwei_haefen_meldet_die_kleinere_kennung() -> void:
	assert_array(_treffer(Vector2(150, 600), _ziele())).is_equal(["hafen", [3]])


func test_ac7_linie_aus_dem_takt_hafenkreis_gehoert_dem_hafen() -> void:
	var z: KarteTreffer.Ziele = _ziele()
	z.brennpunkt_linien[LINIE] = true
	assert_array(_treffer(Vector2(106, 108), z)).is_equal(["hafen", [ROTTERDAM]])
	assert_array(_treffer(Vector2(100, 250), z)).is_equal(["brennpunkt", [LINIE, Karte.BRENNPUNKT_ORT_LINIE]])


func test_fremde_linie_unter_eigener() -> void:
	var z: KarteTreffer.Ziele = _ziele()
	z.linien[FREMDE] = [PackedVector2Array([Vector2(110, 100), Vector2(110, 400)])]
	z.eigene[FREMDE] = false
	assert_array(_treffer(Vector2(112, 250), z)).is_equal(["eigene_linie", [LINIE]])
	assert_array(_treffer(Vector2(125, 250), z)).is_equal(["fremde_linie", [FREMDE]])


func test_ac45_kerbe_gewinnt_ueber_rumpf_und_brennpunkt_bis_r_hafen() -> void:
	var z: KarteTreffer.Ziele = _ziele()
	z.brennpunkt_linien[LINIE] = true
	_rumpf(z, Vector2(100, 250), LINIE)
	z.kerben.append(KarteTreffer.Kerbe.neu(Vector2(100, 250), 7))
	assert_array(_treffer(Vector2(100, 271), z)).is_equal(["kerbe", [7]])
	assert_array(_treffer(Vector2(100, 273), z)).is_equal(["brennpunkt", [LINIE, Karte.BRENNPUNKT_ORT_LINIE]])


func test_ac45_zwei_kerben_im_radius_in_einer_meldung() -> void:
	var z: KarteTreffer.Ziele = _ziele()
	z.kerben.append(KarteTreffer.Kerbe.neu(Vector2(100, 258), 9))
	z.kerben.append(KarteTreffer.Kerbe.neu(Vector2(100, 242), 4))
	assert_array(_treffer(Vector2(100, 250), z)).is_equal(["kerbe", [4, 9]])


func test_ac45_kerbe_im_hafenkreis_meldet_den_hafen() -> void:
	var z: KarteTreffer.Ziele = _ziele()
	z.kerben.append(KarteTreffer.Kerbe.neu(Vector2(100, 110), 7))
	assert_array(_treffer(Vector2(100, 110), z)).is_equal(["hafen", [ROTTERDAM]])


func test_ac45_ohne_kerbe_meldet_derselbe_tipp_die_linie() -> void:
	assert_array(_treffer(Vector2(100, 271), _ziele())).is_equal(["eigene_linie", [LINIE]])


# --- Karte: Zeichenliste, Signal und Ränder ---------------------------------------------------------------------------

func _karte() -> Karte:
	var netz: KarteFakes.FakeLinien = KarteFakes.FakeLinien.new()
	netz.linie_dazu(LINIE, 1, [ROTTERDAM, DAKAR, PERTH])
	var schiffe: KarteFakes.FakeSchiffe = KarteFakes.FakeSchiffe.new()
	schiffe.fahrend_dazu(5, 1, ROTTERDAM, DAKAR)
	var port: KarteFakes.FakePort = KarteFakes.FakePort.new()
	port.sichten = {Karte.SICHT_LINIENNETZ: netz, Karte.SICHT_SCHIFFE: schiffe}
	var karte: Karte = auto_free(Karte.new())
	karte.einrichten(port, Callable(), NachweisSchliesszeiten.new(400, 1000, 1600), Callable(), KarteSeams.new(),
			KarteHostPort.new(), KarteFakes.werte())
	karte.size = Vector2(390, 844)
	# Perth ohne Lage, Rotterdam–Dakar ohne Bögen.
	karte.weltdaten_setzen(KarteFakes.weltdaten({ROTTERDAM: Vector2(100, 100), DAKAR: Vector2(100, 400)}, {},
			PackedInt64Array([ROTTERDAM, DAKAR, PERTH])))
	karte.zeit_quelle_setzen(func() -> int: return 0)
	for i: int in 10:
		karte._process(0.0)
	return karte


func test_ac19_ohne_boegen_gerade_ohne_lage_kein_ziel() -> void:
	var karte: Karte = _karte()
	var t: KarteTransform = karte.bild().transform
	var linien: int = 0
	for e: Zeichenliste.Eintrag in karte.bild().zeichenliste.eintraege():
		assert_bool(e.ebene == Zeichenliste.EBENE_HAFEN and e.quelle == PERTH).is_false()
		if e.ebene == Zeichenliste.EBENE_EIGENE_ROUTEN:
			linien += 1
			assert_int(e.punkte.size()).is_equal(2)
		if e.ebene == Zeichenliste.EBENE_FAHRENDE_EIGENE and e.form == Zeichenliste.FORM_RUMPF:
			var auf: float = KarteTreffer.abstand_zur_polylinie(e.punkte[0],
					PackedVector2Array([t.nach_bild(Vector2(100, 100)), t.nach_bild(Vector2(100, 400))]))
			assert_float(auf).is_less(0.01)
	assert_int(linien).is_equal(1)
	# Perths Referenzlage aus der Fixture der Weltdaten (300, 700): kein Treffer auf Perth.
	var erg: KarteTreffer.Ergebnis = karte.treffer_bewerten(t.nach_bild(Vector2(300, 700)))
	assert_bool(Array(erg.kennungen).has(PERTH)).is_false()


func test_tipp_meldet_treffer_mit_art_kennung_und_bildpunkt() -> void:
	var karte: Karte = _karte()
	var p: Vector2 = karte.bild().transform.nach_bild(Vector2(100, 100))
	var gemeldet: Array = []
	karte.treffer.connect(func(art: StringName, k: PackedInt64Array, bp: Vector2) -> void: gemeldet.append([art, k, bp]))
	karte._tipp(p)
	assert_int(gemeldet.size()).is_equal(1)
	assert_str(String(gemeldet[0][0])).is_equal("hafen")
	assert_array(Array(gemeldet[0][1])).is_equal([ROTTERDAM])
	assert_vector(gemeldet[0][2]).is_equal(p)


func test_brennpunkt_aus_der_quelle() -> void:
	var karte: Karte = _karte()
	karte.brennpunkte_quelle_setzen(func(_s: Snapshot) -> Dictionary:
		return {"haefen": PackedInt64Array([ROTTERDAM]), "linien": PackedInt64Array()})
	var erg: KarteTreffer.Ergebnis = karte.treffer_bewerten(karte.bild().transform.nach_bild(Vector2(100, 100)))
	assert_array([String(erg.art), Array(erg.kennungen)]).is_equal(["brennpunkt", [ROTTERDAM, Karte.BRENNPUNKT_ORT_HAFEN]])


func test_kerbe_aus_der_quelle_im_referenzraum() -> void:
	var karte: Karte = _karte()
	var kerben: Array[KarteTreffer.Kerbe] = [KarteTreffer.Kerbe.neu(Vector2(100, 250), 3)]
	karte.kerben_quelle_setzen(func(_s: Snapshot) -> Array[KarteTreffer.Kerbe]: return kerben)
	var erg: KarteTreffer.Ergebnis = karte.treffer_bewerten(karte.bild().transform.nach_bild(Vector2(100, 250)))
	assert_array([String(erg.art), Array(erg.kennungen)]).is_equal(["kerbe", [3]])


func _beruehren(karte: Karte, p: Vector2) -> void:
	var an: InputEventScreenTouch = InputEventScreenTouch.new()
	an.index = 3
	an.position = p
	an.pressed = true
	karte._gui_input(an)
	var ab: InputEventScreenTouch = InputEventScreenTouch.new()
	ab.index = 3
	ab.position = p
	ab.pressed = false
	karte._gui_input(ab)


func test_ac7_tipp_bei_x_20_oder_in_der_freihaltezone_meldet_nichts() -> void:
	var karte: Karte = _karte()
	var gemeldet: Array = []
	karte.treffer.connect(func(art: StringName, _k: PackedInt64Array, _bp: Vector2) -> void: gemeldet.append(art))
	_beruehren(karte, Vector2(20, 400))
	_beruehren(karte, Vector2(200, karte.kartenflaeche().end.y + 4))
	assert_int(gemeldet.size()).is_equal(0)
	_beruehren(karte, Vector2(200, 400))
	assert_int(gemeldet.size()).is_equal(1)
