## Karte Story 009: Seam `zeichnen_erzwingen` wirkt nur im Messbau (ADR-0007 §5).
extends GdUnitTestSuite

var _angekuendigt: Array[bool] = []


func _karte(seams: KarteSeams) -> Karte:
	var host: KarteHostPort = KarteHostPort.new()
	host.zeichnen_angekuendigt_ziel = func(ja: bool) -> void: _angekuendigt.append(ja)
	var karte: Karte = auto_free(Karte.new())
	karte.einrichten(KarteFakes.FakePort.new(), Callable(), NachweisSchliesszeiten.new(400, 1000, 1600), Callable(), seams,
			host, KarteFakes.werte())
	karte.size = Vector2(390, 844)
	for i: int in 3:
		karte._process(1.0 / 60.0)
	_angekuendigt.clear()
	return karte


func test_erzwungen_im_messbau_zeichnet_jedes_bild_und_kuendigt_an() -> void:
	var seams: KarteSeams = KarteSeams.new()
	seams.messbau = true
	var karte: Karte = _karte(seams)
	seams.zeichnen_erzwingen(true)
	var vorher: int = karte.zeichen_anforderungen()
	for i: int in 5:
		karte._process(1.0 / 60.0)
	assert_int(karte.zeichen_anforderungen() - vorher).is_equal(5)
	assert_array(_angekuendigt).is_equal([true, true, true, true, true])


func test_ohne_messbau_ohne_wirkung() -> void:
	var seams: KarteSeams = KarteSeams.new()
	var karte: Karte = _karte(seams)
	seams.zeichnen_erzwingen(true)
	assert_bool(seams.erzwungen()).is_false()
	var vorher: int = karte.zeichen_anforderungen()
	for i: int in 5:
		karte._process(1.0 / 60.0)
	assert_int(karte.zeichen_anforderungen() - vorher).is_equal(0)
	assert_bool(_angekuendigt.has(true)).is_false()
