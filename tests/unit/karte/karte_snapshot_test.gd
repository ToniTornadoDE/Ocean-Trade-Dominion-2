## Karte Story 001: ein Snapshot je Bild (AC-13), Hausfarbe mit Rückfall (AC-20), Eingaben und Seams.
extends GdUnitTestSuite

const MINZE: String = "#40D0B0"


func _karte(port: LesesichtPort, lage: PlattformLage = null, bewegung: Callable = Callable()) -> Karte:
	var karte: Karte = auto_free(Karte.new())
	var lage_quelle: Callable = func() -> PlattformLage: return lage
	karte.einrichten(port, lage_quelle, NachweisSchliesszeiten.new(400, 1000, 1600), bewegung, KarteSeams.new(),
			KarteHostPort.new(), KarteFakes.werte())
	return karte


# AC-13: Snapshot 8 trifft während des Bildes ein; alle Ebenen des Bildes tragen 7.
func test_alle_ebenen_eines_bildes_tragen_dieselbe_kennung() -> void:
	var port: KarteFakes.FakePort = KarteFakes.FakePort.new()
	port.ids = [7, 8]
	var karte: Karte = _karte(port)
	karte._process(0.0)
	assert_int(port.aufrufe).is_equal(1)
	assert_int(karte.bild().ebenen.size()).is_equal(KarteBild.EBENEN_ANZAHL)
	for ebene: KarteBild.Ebene in karte.bild().ebenen:
		assert_int(ebene.snapshot_id).is_equal(7)
	karte._process(0.0)
	assert_int(port.aufrufe).is_equal(2)
	for ebene: KarteBild.Ebene in karte.bild().ebenen:
		assert_int(ebene.snapshot_id).is_equal(8)


# Genau ein snapshot() je Bild, auch bei Lesen des Bildes danach.
func test_ein_snapshot_je_bild() -> void:
	var port: KarteFakes.FakePort = KarteFakes.FakePort.new()
	var karte: Karte = _karte(port)
	for i: int in 5:
		karte._process(0.0)
		karte.bild()
	assert_int(port.aufrufe).is_equal(5)


func test_vor_dem_ersten_bild_gibt_es_kein_bild() -> void:
	assert_object(_karte(KarteFakes.FakePort.new()).bild()).is_null()


# AC-20: keine Hausfarbe in der Lesesicht -> Minze.
func test_ohne_lesesicht_gilt_minze() -> void:
	var port: KarteFakes.FakePort = KarteFakes.FakePort.new()
	var karte: Karte = _karte(port)
	karte._process(0.0)
	assert_object(karte.bild().hausfarbe).is_equal(Color.html(MINZE))


func test_snapshot_ohne_sicht_methode_gilt_minze() -> void:
	var port: KarteFakes.FakePort = KarteFakes.FakePort.new()
	port.mit_sicht = false
	var karte: Karte = _karte(port)
	karte._process(0.0)
	assert_object(karte.bild().hausfarbe).is_equal(Color.html(MINZE))


func test_leere_oder_ungueltige_hausfarbe_gilt_minze() -> void:
	for hex: String in ["", "kein-hex"]:
		var port: KarteFakes.FakePort = KarteFakes.FakePort.new()
		port.sichten = {Karte.SICHT_IDENTITAET: KarteFakes.identitaet(hex)}
		var karte: Karte = _karte(port)
		karte._process(0.0)
		assert_object(karte.bild().hausfarbe).is_equal(Color.html(MINZE))


func test_injizierte_hausfarbquelle_mit_rueckfall() -> void:
	var port: KarteFakes.FakePort = KarteFakes.FakePort.new()
	port.mit_sicht = false
	var karte: Karte = auto_free(Karte.new())
	var hex: Array[String] = ["#B884F0"]
	karte.einrichten(port, Callable(), null, Callable(), KarteSeams.new(), KarteHostPort.new(), KarteFakes.werte(),
			func(_s: Snapshot) -> String: return hex[0])
	karte._process(0.0)
	assert_object(karte.bild().hausfarbe).is_equal(Color.html("#B884F0"))
	hex[0] = ""
	karte._process(0.0)
	assert_object(karte.bild().hausfarbe).is_equal(Color.html(MINZE))


func test_hausfarbe_kommt_aus_der_lesesicht() -> void:
	var port: KarteFakes.FakePort = KarteFakes.FakePort.new()
	port.sichten = {Karte.SICHT_IDENTITAET: KarteFakes.identitaet("#B884F0")}
	var karte: Karte = _karte(port)
	karte._process(0.0)
	assert_object(karte.bild().hausfarbe).is_equal(Color.html("#B884F0"))


# Bewegung reduzieren: ohne Quelle der Systemwert der Lage, mit Quelle die Quelle.
func test_bewegung_reduziert_folgt_dem_systemwert_ohne_quelle() -> void:
	var lage: PlattformLage = PlattformLage.new({&"reduzierte_bewegung_system": true})
	var karte: Karte = _karte(KarteFakes.FakePort.new(), lage)
	karte._process(0.0)
	assert_bool(karte.bild().bewegung_reduziert).is_true()
	assert_object(karte.bild().lage).is_same(lage)


func test_injizierte_quelle_geht_vor_dem_systemwert() -> void:
	var lage: PlattformLage = PlattformLage.new({&"reduzierte_bewegung_system": true})
	var karte: Karte = _karte(KarteFakes.FakePort.new(), lage, func() -> bool: return false)
	karte._process(0.0)
	assert_bool(karte.bild().bewegung_reduziert).is_false()


func test_gesetzter_wert_gilt_nach_dem_ersten_ruf() -> void:
	var lage: PlattformLage = PlattformLage.new({&"reduzierte_bewegung_system": true})
	var karte: Karte = _karte(KarteFakes.FakePort.new(), lage, func() -> bool: return true)
	karte._process(0.0)
	assert_bool(karte.bild().bewegung_reduziert).is_true()
	karte.bewegung_reduziert_setzen(false)
	karte._process(0.0)
	assert_bool(karte.bild().bewegung_reduziert).is_false()
	karte.bewegung_reduziert_setzen(true)
	karte._process(0.0)
	assert_bool(karte.bild().bewegung_reduziert).is_true()


func test_ohne_lage_ist_bewegung_nicht_reduziert() -> void:
	var karte: Karte = _karte(KarteFakes.FakePort.new())
	karte._process(0.0)
	assert_bool(karte.bild().bewegung_reduziert).is_false()


func test_karte_liest_nach_dem_host() -> void:
	assert_int(auto_free(Karte.new()).process_priority).is_greater(Host.HOST_PRIORITAET)


func test_eingaben_bleiben_erreichbar() -> void:
	var karte: Karte = _karte(KarteFakes.FakePort.new())
	assert_int(karte.schliesszeiten().halten_ms()).is_equal(400)
	assert_object(karte.seams()).is_not_null()
	assert_object(karte.host_port()).is_not_null()


func test_seam_wirkt_nur_im_messbau() -> void:
	var seams: KarteSeams = KarteSeams.new()
	seams.zeichnen_erzwingen(true)
	assert_bool(seams.erzwungen()).is_false()
	seams.messbau = true
	seams.zeichnen_erzwingen(true)
	assert_bool(seams.erzwungen()).is_true()
	seams.zeichnen_erzwingen(false)
	assert_bool(seams.erzwungen()).is_false()


func test_host_port_ohne_ziel_ist_wirkungslos_und_mit_ziel_leitet_er_weiter() -> void:
	var port: KarteHostPort = KarteHostPort.new()
	port.nachweis_folge_begonnen(5)
	port.zeichnen_angekuendigt(true)
	port.bildkosten_anmelden(10)
	var gesehen: Array[int] = []
	port.nachweis_folge_begonnen_ziel = func(t_z: int) -> void: gesehen.append(t_z)
	port.nachweis_folge_begonnen(5)
	assert_array(gesehen).is_equal([5])


func test_werte_lehnen_ungueltige_texte_ab() -> void:
	assert_object(KarteWerte.aus_text("[]")).is_null()
	assert_object(KarteWerte.aus_text("{}")).is_null()
	assert_object(KarteWerte.aus_text("{\"hausfarbe_rueckfall\": \"nein\"}")).is_null()
	assert_object(KarteFakes.werte()).is_not_null()
