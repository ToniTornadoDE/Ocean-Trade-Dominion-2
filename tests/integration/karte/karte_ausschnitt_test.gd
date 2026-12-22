## Karte Story 010: Nahsicht und Welt auf Ruf, Mitte des letzten Tipps, Neuberechnung bei geändertem Bildmaß (AC-17, AC-21).
## `KN_REF`: Bild 390 × 844, Safe Area 47 und 34, `leiste_h` 72; die Rufe kommen wie von `FAKE_17` direkt an die Karte.
extends GdUnitTestSuite

const HAMBURG: int = 1
const ROTTERDAM: int = 2
const HAMBURG_REF: Vector2 = Vector2(192, 102)
const ROTTERDAM_REF: Vector2 = Vector2(200, 300)
const BILD_S: float = 0.05
const TOL: float = 0.01

var _plattform: FestePlattform = null
var _zustaende: Array[Array] = []


func _karte(reduziert: bool = false) -> Karte:
	_zustaende.clear()
	_plattform = FestePlattform.new(PlattformLage.new({&"safe_o": 47.0, &"safe_u": 34.0}))
	var plattform: FestePlattform = _plattform
	var port: KarteFakes.FakePort = KarteFakes.FakePort.new()
	port.sichten = {Karte.SICHT_LINIENNETZ: KarteFakes.FakeLinien.new(), Karte.SICHT_SCHIFFE: KarteFakes.FakeSchiffe.new()}
	var karte: Karte = auto_free(Karte.new())
	karte.einrichten(port, func() -> PlattformLage: return plattform.lage(), NachweisSchliesszeiten.new(400, 1000, 1600),
			func() -> bool: return reduziert, KarteSeams.new(), KarteHostPort.new(), KarteFakes.werte())
	karte.size = Vector2(390, 844)
	karte.leiste_h_setzen(72.0)
	karte.weltdaten_setzen(KarteFakes.weltdaten({HAMBURG: HAMBURG_REF, ROTTERDAM: ROTTERDAM_REF}))
	karte.zeit_quelle_setzen(func() -> int: return 0)
	karte.platzwahl_messgeraet_setzen(func() -> int: return 0)
	karte.ausschnitt_zustand.connect(func(nah: bool, v: Vector2) -> void: _zustaende.append([nah, v]))
	_bilder(karte, 5, 0.0)
	return karte


func _bilder(karte: Karte, n: int, delta: float) -> void:
	for i: int in n:
		karte._process(delta)


# Bildlage von [param ref] im letzten Bild.
func _bild_von(karte: Karte, ref: Vector2) -> Vector2:
	return karte.bild().transform.nach_bild(ref)


func _tipp(karte: Karte, ref: Vector2) -> void:
	karte._tipp(_bild_von(karte, ref))


func test_ac17_nah_nach_tipp_auf_hamburg_steht_hamburg_in_der_mitte_nach_klemmung() -> void:
	var karte: Karte = _karte()
	_tipp(karte, HAMBURG_REF)
	karte.nah()
	_bilder(karte, 8, BILD_S)
	var kf: Rect2 = karte.kartenflaeche()
	var s_n: float = 2.0 * karte.bild().massstab
	var erwartet: Vector2 = KarteFormeln.nah_versatz(kf.get_center() - HAMBURG_REF * s_n, kf, s_n)
	assert_float(karte.bild().transform.massstab).is_equal_approx(s_n, TOL)
	assert_vector(karte.bild().transform.versatz).is_equal_approx(erwartet, Vector2.ONE * TOL)
	# Hamburg liegt waagrecht in der Mitte (dort klemmt nichts), senkrecht am oberen Rand der Welt geklemmt.
	assert_float(_bild_von(karte, HAMBURG_REF).x).is_equal_approx(kf.get_center().x, TOL)
	assert_float(karte.bild().transform.versatz.y).is_equal_approx(kf.position.y, TOL)
	assert_array(_zustaende).is_equal([[true, erwartet]])


func test_ac17_ohne_tipp_liegt_die_mitte_der_welt_in_der_mitte() -> void:
	var karte: Karte = _karte()
	karte.nah()
	_bilder(karte, 8, BILD_S)
	var kf: Rect2 = karte.kartenflaeche()
	assert_vector(_bild_von(karte, KarteFormeln.REFERENZ * 0.5)).is_equal_approx(kf.get_center(), Vector2.ONE * TOL)


func test_ac17_jeder_besuch_beginnt_in_der_uebersicht_ohne_letzten_tipp() -> void:
	var karte: Karte = _karte()
	_tipp(karte, HAMBURG_REF)
	karte.nah()
	_bilder(karte, 8, BILD_S)
	karte.ende()
	_bilder(karte, 3, BILD_S)
	assert_bool(karte.ausschnitt().nah).is_false()
	assert_float(karte.bild().transform.massstab).is_equal_approx(karte.bild().massstab, TOL)
	assert_array(_zustaende.back()).is_equal([false, karte.ausschnitt().versatz_nah])
	karte.nah()
	_bilder(karte, 8, BILD_S)
	assert_vector(_bild_von(karte, KarteFormeln.REFERENZ * 0.5)).is_equal_approx(karte.kartenflaeche().get_center(),
			Vector2.ONE * TOL)


func test_tipp_auf_linienpunkt_ist_die_mitte() -> void:
	var karte: Karte = _karte()
	var netz: KarteFakes.FakeLinien = KarteFakes.FakeLinien.new()
	netz.linie_dazu(10, 1, [HAMBURG, ROTTERDAM])
	(karte._lesesicht as KarteFakes.FakePort).sichten[Karte.SICHT_LINIENNETZ] = netz
	_bilder(karte, 5, 0.0)
	var punkt: Vector2 = (HAMBURG_REF + ROTTERDAM_REF) * 0.5
	_tipp(karte, punkt)
	karte.nah()
	_bilder(karte, 8, BILD_S)
	var kf: Rect2 = karte.kartenflaeche()
	var s_n: float = 2.0 * karte.bild().massstab
	assert_vector(karte.bild().transform.versatz).is_equal_approx(
			KarteFormeln.nah_versatz(kf.get_center() - punkt * s_n, kf, s_n), Vector2.ONE * TOL)


func test_wechsel_dauert_250_ms_und_welt_kehrt_zurueck() -> void:
	var karte: Karte = _karte()
	var m_ue: float = karte.bild().massstab
	karte.nah()
	_bilder(karte, 1, BILD_S)
	assert_float(karte.bild().transform.massstab).is_equal_approx(m_ue, TOL)
	_bilder(karte, 2, BILD_S)
	assert_float(karte.bild().transform.massstab).is_between(m_ue + TOL, 2.0 * m_ue - TOL)
	assert_bool(karte.ausschnitt().laeuft()).is_true()
	_bilder(karte, 4, BILD_S)
	assert_bool(karte.ausschnitt().laeuft()).is_false()
	assert_float(karte.bild().transform.massstab).is_equal_approx(2.0 * m_ue, TOL)
	karte.welt()
	_bilder(karte, 7, BILD_S)
	assert_float(karte.bild().transform.massstab).is_equal_approx(m_ue, TOL)
	assert_array(_zustaende.map(func(z: Array) -> bool: return z[0])).is_equal([true, false])


func test_reduzierte_bewegung_zeigt_sofort_das_schlussbild() -> void:
	var karte: Karte = _karte(true)
	karte.nah()
	_bilder(karte, 3, BILD_S)
	assert_bool(karte.ausschnitt().laeuft()).is_false()
	assert_float(karte.bild().transform.massstab).is_equal_approx(2.0 * karte.bild().massstab, TOL)


func test_ac21_bildhoehe_844_auf_700_rechnet_neu_ohne_uebergang_und_haelt_die_mitte() -> void:
	var karte: Karte = _karte()
	_tipp(karte, ROTTERDAM_REF)
	karte.nah()
	_bilder(karte, 8, BILD_S)
	_bilder(karte, 3, 0.0)
	assert_bool(karte.platzwahl_laeuft()).is_false()
	var laeufe: int = karte.platzwahl_laeufe()
	var m_alt: float = karte.bild().massstab
	karte.size = Vector2(390, 700)
	_bilder(karte, 3, BILD_S)
	var kf: Rect2 = karte.kartenflaeche()
	var m: float = KarteFormeln.massstab_ue(kf)
	assert_float(karte.bild().massstab).is_equal_approx(m, TOL)
	assert_bool(is_equal_approx(m, m_alt)).is_false()
	assert_bool(karte.ausschnitt().laeuft()).is_false()
	assert_float(karte.bild().transform.massstab).is_equal_approx(2.0 * m, TOL)
	var s_n: float = 2.0 * m
	assert_vector(karte.bild().transform.versatz).is_equal_approx(
			KarteFormeln.nah_versatz(kf.get_center() - ROTTERDAM_REF * s_n, kf, s_n), Vector2.ONE * TOL)
	assert_vector(_bild_von(karte, ROTTERDAM_REF)).is_equal_approx(kf.get_center(), Vector2.ONE * TOL)
	assert_int(karte.platzwahl_laeufe() - laeufe).is_equal(1)
	# Kein Gleiten der Namen nach dem Lauf (kein Übergang).
	assert_bool(karte._wechsel_laeuft()).is_false()


func test_ziehen_verschiebt_die_mitte_die_beim_bildmass_bleibt() -> void:
	var karte: Karte = _karte()
	_tipp(karte, ROTTERDAM_REF)
	karte.nah()
	_bilder(karte, 8, BILD_S)
	var v: Vector2 = karte.ausschnitt().versatz_nah + Vector2(-30, 20)
	karte._versatz_gezogen(v)
	karte.ausschnitt().versatz_nah = v
	_bilder(karte, 1, BILD_S)
	var mitte: Vector2 = karte.bild().transform.nach_referenz(karte.kartenflaeche().get_center())
	karte.size = Vector2(390, 760)
	_bilder(karte, 3, BILD_S)
	assert_vector(_bild_von(karte, mitte)).is_equal_approx(karte.kartenflaeche().get_center(), Vector2.ONE * TOL)


func _namen_ergebnis(karte: Karte) -> Dictionary:
	var aus: Dictionary = {}
	for h: int in karte.platzwahl().ergebnisse:
		var e: PlatzwahlHafen.Ergebnis = karte.platzwahl().ergebnisse[h]
		aus[h] = [e.name_sektor, e.name_form, e.fracht_sektor, e.stufe]
	return aus


# Die Platzwahl nach einem Wechsel rechnet mit der Geometrie des Ziels, nicht mit dem Bild am Anfang des Übergangs.
func test_platzwahl_nach_animiertem_wechsel_rechnet_mit_dem_ziel() -> void:
	var karte: Karte = _karte()
	var netz: KarteFakes.FakeLinien = KarteFakes.FakeLinien.new()
	netz.linie_dazu(10, 1, [HAMBURG, ROTTERDAM])
	(karte._lesesicht as KarteFakes.FakePort).sichten[Karte.SICHT_LINIENNETZ] = netz
	karte.weltdaten_setzen(KarteFakes.weltdaten({HAMBURG: HAMBURG_REF, ROTTERDAM: ROTTERDAM_REF, 3: Vector2(20, 400),
			4: Vector2(370, 420), 5: Vector2(30, 820)}))
	_bilder(karte, 5, 0.0)
	var uebersicht: Dictionary = _namen_ergebnis(karte)
	karte.nah()
	_bilder(karte, 10, BILD_S)
	var nah_animiert: Dictionary = _namen_ergebnis(karte)
	karte.welt()
	_bilder(karte, 10, BILD_S)
	assert_dict(_namen_ergebnis(karte)).is_equal(uebersicht)
	# Dieselbe Nahsicht ohne Übergang gibt dieselbe Platzwahl wie die animierte.
	karte.ende()
	_bilder(karte, 5, 0.0)
	karte.bewegung_reduziert_setzen(true)
	karte.nah()
	_bilder(karte, 5, BILD_S)
	assert_dict(_namen_ergebnis(karte)).is_equal(nah_animiert)
