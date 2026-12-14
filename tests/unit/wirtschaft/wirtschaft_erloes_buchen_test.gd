## Prüft `fracht_abgeliefert` und `erloes_je_teu` von Wirtschaft (Story 009, GDD AC-9, AC-11, AC-12).
extends GdUnitTestSuite


func _wirtschaft(port: FehlerPort) -> Wirtschaft:
	var besitzer: Array[int] = [1, 2]
	var w: Wirtschaft = Wirtschaft.new(KernEinstellungen.new(), RegeldatenWa0.regeldaten(),
			WeltdatenW1.new(), SrLesesichtDouble.new(), besitzer)
	w.fehler_port_setzen(port)
	w.startzustand_anlegen(Gruendung.new(), LesesichtRegister.new())
	return w


# AC-9
func test_ablieferung_bucht_erloes_in_die_periode_nicht_in_die_kasse() -> void:
	var port: FehlerPort = FehlerPort.new()
	var w: Wirtschaft = _wirtschaft(port)
	var kasse_vorher: int = w.konto(1).kasse

	var erloes: int = w.api().fracht_abgeliefert(1, 1, 3, 30)

	var k: Konto = w.konto(1)
	assert_int(erloes).is_equal(510_000)
	assert_int(k.periode.erloese).is_equal(510_000)
	assert_int(k.periode.teu).is_equal(30)
	assert_int(k.kasse).is_equal(kasse_vorher)
	assert_int(k.kasse).is_equal(10_000_000)
	assert_int(port.wert()).is_equal(0)
	assert_int(w.konto(2).periode.erloese).is_equal(0)


# AC-11
func test_besitzer_ohne_konto_bucht_nichts_und_zaehlt_e() -> void:
	var port: FehlerPort = FehlerPort.new()
	var w: Wirtschaft = _wirtschaft(port)
	var erwartet: int = 0
	for besitzer: int in [0, 3]:
		var erloes: int = w.api().fracht_abgeliefert(besitzer, 1, 3, 30)
		erwartet += 1
		assert_int(erloes).is_equal(0)
		assert_int(port.wert()).is_equal(erwartet)
	for besitzer: int in [1, 2]:
		assert_int(w.konto(besitzer).periode.erloese).is_equal(0)
		assert_int(w.konto(besitzer).periode.teu).is_equal(0)
		assert_int(w.konto(besitzer).hauptbuch.size()).is_equal(0)
		assert_int(w.konto(besitzer).kasse).is_equal(10_000_000)


# AC-12
func test_fehlendes_paar_und_gleicher_hafen_zahlen_nur_den_grundanteil() -> void:
	var port: FehlerPort = FehlerPort.new()
	var w: Wirtschaft = _wirtschaft(port)

	assert_int(w.api().fracht_abgeliefert(1, 1, 1, 10)).is_equal(20_000)
	assert_int(port.wert()).is_equal(1)
	assert_int(w.api().fracht_abgeliefert(1, 1, 99, 10)).is_equal(20_000)
	assert_int(port.wert()).is_equal(2)
	assert_int(w.konto(1).periode.erloese).is_equal(40_000)
	assert_int(w.konto(1).periode.teu).is_equal(20)


# AC-12
func test_erloes_je_teu_ist_rein() -> void:
	var port: FehlerPort = FehlerPort.new()
	var w: Wirtschaft = _wirtschaft(port)
	var api: WirtschaftApi = w.api()
	for i: int in 1000:
		assert_int(api.erloes_je_teu(1, 1)).is_equal(2000)
	assert_int(api.erloes_je_teu(1, 3)).is_equal(17_000)
	assert_int(api.erloes_je_teu(1, 99)).is_equal(2000)
	assert_int(port.wert()).is_equal(0)
	assert_int(w.konto(1).periode.erloese).is_equal(0)
	assert_int(w.konto(1).hauptbuch.size()).is_equal(0)
	assert_int(w.konto(1).kasse).is_equal(10_000_000)
