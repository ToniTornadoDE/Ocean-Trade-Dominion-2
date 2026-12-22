## Karte Story 009: Bildrate und Render-on-Demand (AC-8, versteckter Tab und Sprung zurück, Umschalten der reduzierten
## Bewegung, Ankündigung beim Host).
extends GdUnitTestSuite

const BILD_S: float = 1.0 / 60.0

var _angekuendigt: Array[bool] = []


func _karte(schiffe: KarteFakes.FakeSchiffe, zeiten: Array[int] = []) -> Karte:
	var host: KarteHostPort = KarteHostPort.new()
	host.zeichnen_angekuendigt_ziel = func(ja: bool) -> void: _angekuendigt.append(ja)
	var port: KarteFakes.FakePort = KarteFakes.FakePort.new()
	port.zeiten = zeiten
	port.sichten = {Karte.SICHT_LINIENNETZ: KarteFakes.FakeLinien.new(), Karte.SICHT_SCHIFFE: schiffe}
	var karte: Karte = auto_free(Karte.new())
	karte.einrichten(port, Callable(), NachweisSchliesszeiten.new(400, 1000, 1600), Callable(), KarteSeams.new(), host,
			KarteFakes.werte())
	karte.size = Vector2(390, 844)
	karte.weltdaten_setzen(KarteFakes.weltdaten({1: Vector2(100, 100), 2: Vector2(300, 700)}))
	karte.zeit_quelle_setzen(func() -> int: return 0)
	for i: int in 10:
		karte._process(BILD_S)
	_angekuendigt.clear()
	return karte


func before_test() -> void:
	_angekuendigt.clear()


func _schiffe(besitzer: int) -> KarteFakes.FakeSchiffe:
	var s: KarteFakes.FakeSchiffe = KarteFakes.FakeSchiffe.new()
	if besitzer > 0:
		s.fahrend_dazu(5, besitzer, 1, 2)
	return s


# Spielzeit steigt je Bild um 1 s (der Rumpf fährt sichtbar).
func _zeiten() -> Array[int]:
	var z: Array[int] = []
	for i: int in 200:
		z.append(-90 + i)
	return z


func test_ac8_bildrate_nach_formel() -> void:
	var w: KarteWerte = KarteFakes.werte()
	assert_float(KarteTakt.bildrate(true, false, false, w)).is_equal(10.0)
	assert_float(KarteTakt.bildrate(false, true, false, w)).is_equal(1.0)
	assert_float(KarteTakt.bildrate(false, false, false, w)).is_equal(0.0)
	assert_float(KarteTakt.bildrate(true, false, true, w)).is_equal(1.0)


func test_ac8_bildrate_der_karte_aus_dem_bild() -> void:
	assert_int(_karte(_schiffe(1)).bildrate_milli()).is_equal(10000)
	assert_int(_karte(_schiffe(2)).bildrate_milli()).is_equal(1000)
	assert_int(_karte(_schiffe(0)).bildrate_milli()).is_equal(0)
	var karte: Karte = _karte(_schiffe(1))
	karte.bewegung_reduziert_setzen(true)
	karte._process(BILD_S)
	assert_int(karte.bildrate_milli()).is_equal(1000)


func test_im_leerlauf_zeichnet_die_karte_nicht() -> void:
	var karte: Karte = _karte(_schiffe(0))
	var vorher: int = karte.zeichen_anforderungen()
	for i: int in 120:
		karte._process(BILD_S)
	assert_int(karte.zeichen_anforderungen() - vorher).is_equal(0)


func test_eigener_fahrender_rumpf_zeichnet_mit_welle_fps() -> void:
	var karte: Karte = _karte(_schiffe(1), _zeiten())
	var vorher: int = karte.zeichen_anforderungen()
	for i: int in 60:
		karte._process(BILD_S)
	assert_int(karte.zeichen_anforderungen() - vorher).is_between(9, 11)


func test_nur_fremde_fahrende_zeichnen_mit_rumpf_fps() -> void:
	var karte: Karte = _karte(_schiffe(2), _zeiten())
	var vorher: int = karte.zeichen_anforderungen()
	for i: int in 120:
		karte._process(BILD_S)
	assert_int(karte.zeichen_anforderungen() - vorher).is_between(2, 3)


func test_jedes_taktbild_ist_im_bild_davor_angekuendigt() -> void:
	var karte: Karte = _karte(_schiffe(1), _zeiten())
	var zuvor: int = karte.zeichen_anforderungen()
	for i: int in 60:
		karte._process(BILD_S)
		var jetzt: int = karte.zeichen_anforderungen()
		if jetzt > zuvor and i > 0:
			assert_bool(_angekuendigt[i - 1]).is_true()
		zuvor = jetzt
	assert_int(_angekuendigt.size()).is_equal(60)
	assert_bool(_angekuendigt.has(false)).is_true()


func test_rueckkehr_nach_pause_ohne_uebergang() -> void:
	var karte: Karte = _karte(_schiffe(0))
	karte.ausschnitt().wechsel_beginnen(true, 300)
	karte._process(BILD_S)
	assert_bool(karte.ausschnitt().laeuft()).is_true()
	karte._process(2.0)
	assert_bool(karte.ausschnitt().laeuft()).is_false()


func test_sprung_zurueck_ohne_uebergang() -> void:
	var zeiten: Array[int] = []
	# 10 Bilder Aufbau, ein Bild mit laufendem Wechsel, dann der Sprung zurück.
	for i: int in 11:
		zeiten.append(100 + i)
	zeiten.append(50)
	var karte: Karte = _karte(_schiffe(0), zeiten)
	karte.ausschnitt().wechsel_beginnen(true, 300)
	karte._process(BILD_S)
	assert_bool(karte.ausschnitt().laeuft()).is_true()
	karte._process(BILD_S)
	assert_bool(karte.ausschnitt().laeuft()).is_false()
	assert_int(karte.bild().snapshot.spielzeit_s).is_equal(50)


func _heckwellen(karte: Karte) -> int:
	var n: int = 0
	for e: Zeichenliste.Eintrag in karte.bild().zeichenliste.eintraege():
		if e.ebene == Zeichenliste.EBENE_FAHRENDE_EIGENE:
			n += 1
	return n - 1


func test_reduzierte_bewegung_stoppt_die_heckwelle_sofort() -> void:
	var karte: Karte = _karte(_schiffe(1), _zeiten())
	# Story 018: drei Marken je fahrendem eigenem Rumpf.
	assert_int(_heckwellen(karte)).is_equal(3)
	karte.bewegung_reduziert_setzen(true)
	karte._process(BILD_S)
	assert_int(_heckwellen(karte)).is_equal(0)


# Ein Wechsel, der im Bild nach langem Leerlauf beginnt (Tipp weckt die Schleife), ist keine Rückkehr aus einer Pause.
func test_im_selben_bild_begonnener_wechsel_bleibt_trotz_langem_delta() -> void:
	var karte: Karte = _karte(_schiffe(0))
	karte.ausschnitt().wechsel_beginnen(true, 300)
	karte._process(2.0)
	assert_bool(karte.ausschnitt().laeuft()).is_true()
