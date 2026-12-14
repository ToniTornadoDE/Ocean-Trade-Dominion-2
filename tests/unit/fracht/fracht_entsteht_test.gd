## Prüft das Ereignis `fracht_entsteht` (Fracht Story 012, GDD Regeln 3 bis 5, AC-3, AC-5, AC-11 bis
## AC-13). Welt `FN-Welt12`, Regeldaten `R0`, Wellen 0, Zufall über den `ZW-Stub`.
extends GdUnitTestSuite

const HAMBURG: int = 1
const ROTTERDAM: int = 2
const NEW_YORK: int = 3
const BUENOS_AIRES: int = 6
const ART: int = 2
const T0: int = 1794096000


func _fracht(stub: ZwStub) -> Fracht:
	var f: Fracht = Fracht.new(KernEinstellungen.new(), RegeldatenR0.regeldaten(true))
	for h: int in FnWelt12.haefen():
		f.zustand().aufkommen_setzen(h, FnWelt12.aufkommen(h))
		f.zustand().anziehung_setzen(h, FnWelt12.basis(h))
	var regionen: Dictionary[int, int] = {}
	for h: int in FnWelt12.haefen():
		regionen[h] = FnWelt12.region(h)
	f.regionen_setzen(regionen)
	f.zufall_setzen(stub.zufall_wert)
	return f


func _eintreten(f: Fracht, hafen: int, zeit: int) -> void:
	var e: Ereignis = Ereignis.new()
	e.zeit = zeit
	e.art = Fracht.EREIGNIS_FRACHT_ENTSTEHT
	e.quelle = hafen
	f.ereignis_behandeln(e)


func _gdd_stub() -> ZwStub:
	var stub: ZwStub = ZwStub.new()
	stub.setzen(HAMBURG, ART, 0, 2555591991)
	stub.setzen(HAMBURG, ART, 1, 1234567890)
	stub.setzen(HAMBURG, ART, 2, 3000000000)
	return stub


# AC-11: genau eine Ladung, Folgeereignis bei T + 7651, n 1, Zähler 1.
func test_ac11_eine_ladung_und_folgeereignis() -> void:
	var stub: ZwStub = _gdd_stub()
	var f: Fracht = _fracht(stub)
	_eintreten(f, HAMBURG, T0 + 100)
	var z: FrachtZustand = f.zustand()
	assert_int(z.ladungen_anzahl()).is_equal(1)
	var l: Ladung = z.ladung_mit_kennung(HAMBURG, 0)
	assert_object(l).is_not_null()
	assert_int(l.herkunft).is_equal(HAMBURG)
	assert_int(l.ziel).is_equal(BUENOS_AIRES)
	assert_int(l.menge).is_equal(20)
	assert_int(l.besitzer).is_equal(0)
	assert_int(l.hafen).is_equal(HAMBURG)
	assert_int(l.warten_seit).is_equal(T0 + 100)
	assert_int(f.naechstes_entsteht_s(HAMBURG)).is_equal(T0 + 7651)
	assert_int(z.index_n(HAMBURG)).is_equal(1)
	assert_int(z.naechster_kennungszaehler(HAMBURG)).is_equal(1)
	var geplant: Array[Ereignis] = f.geplante_ereignisse()
	assert_int(geplant.size()).is_equal(1)
	assert_str(String(geplant[0].art)).is_equal("fracht_entsteht")
	assert_int(geplant[0].quelle).is_equal(HAMBURG)


# AC-12: drei Ereignisse ziehen die Indizes 0 bis 8; Kennungen (1, 0), (1, 1), (1, 2).
func test_ac12_indizes_und_kennungen() -> void:
	var stub: ZwStub = _gdd_stub()
	var f: Fracht = _fracht(stub)
	var zeit: int = T0 + 100
	for i: int in 3:
		_eintreten(f, HAMBURG, zeit)
		zeit = f.naechstes_entsteht_s(HAMBURG)
	var erwartet: Array[int] = [0, 1, 2, 3, 4, 5, 6, 7, 8]
	assert_array(stub.indizes(HAMBURG, ART)).is_equal(erwartet)
	for k: int in 3:
		assert_object(f.zustand().ladung_mit_kennung(HAMBURG, k)).is_not_null()
	assert_int(f.zustand().ladungen_anzahl()).is_equal(3)


# AC-13: alle Ziele am Deckel: keine Ladung, w2 aus Index 14 (T_lo 2439), n 5, Index 12 und 13 ungezogen.
func test_ac13_alle_am_deckel() -> void:
	var stub: ZwStub = ZwStub.new()
	stub.setzen(ROTTERDAM, ART, 14, 0)
	var f: Fracht = _fracht(stub)
	f.zustand().index_n_setzen(ROTTERDAM, 4)
	for j: int in FnWelt12.haefen():
		if j != ROTTERDAM:
			f.zustand().ladung_anlegen(ROTTERDAM, j, 600, 0, ROTTERDAM, 0)
	var vorher: int = f.zustand().ladungen_anzahl()
	_eintreten(f, ROTTERDAM, T0)
	assert_int(f.zustand().ladungen_anzahl()).is_equal(vorher)
	var erwartet: Array[int] = [14]
	assert_array(stub.indizes(ROTTERDAM, ART)).is_equal(erwartet)
	assert_int(f.naechstes_entsteht_s(ROTTERDAM)).is_equal(T0 + 2439)
	assert_int(f.zustand().index_n(ROTTERDAM)).is_equal(5)


# AC-3: Hamburg mit je 600 TEU für alle 11 Ziele: W = 0, keine Ladung, Mengen gleich, ein Folgeereignis.
func test_ac3_w_null() -> void:
	var stub: ZwStub = ZwStub.new()
	var f: Fracht = _fracht(stub)
	for j: int in FnWelt12.haefen():
		if j != HAMBURG:
			f.zustand().ladung_anlegen(HAMBURG, j, 600, 0, HAMBURG, 0)
	_eintreten(f, HAMBURG, T0)
	assert_int(f.zustand().ladungen_anzahl()).is_equal(11)
	for l: Ladung in f.zustand().ladungen():
		assert_int(l.menge).is_equal(600)
	assert_int(f.geplante_ereignisse().size()).is_equal(1)
	assert_int(f.naechstes_entsteht_s(HAMBURG)).is_greater(T0)


# AC-5: Deckel im Ablauf: 590 wartend nach Rotterdam, w0 = 0, w1 = 1234567890 gibt 10 TEU; danach New York.
func test_ac5_deckel_im_ablauf() -> void:
	var stub: ZwStub = ZwStub.new()
	stub.setzen(HAMBURG, ART, 0, 0)
	stub.setzen(HAMBURG, ART, 1, 1234567890)
	stub.setzen(HAMBURG, ART, 3, 0)
	stub.setzen(HAMBURG, ART, 4, 0)
	var f: Fracht = _fracht(stub)
	f.zustand().ladung_anlegen(HAMBURG, ROTTERDAM, 590, 0, HAMBURG, 0)
	_eintreten(f, HAMBURG, T0)
	var neu: Ladung = f.zustand().ladung_mit_kennung(HAMBURG, 1)
	assert_object(neu).is_not_null()
	assert_int(neu.ziel).is_equal(ROTTERDAM)
	assert_int(neu.menge).is_equal(10)
	_eintreten(f, HAMBURG, f.naechstes_entsteht_s(HAMBURG))
	var drittes: Ladung = f.zustand().ladung_mit_kennung(HAMBURG, 2)
	assert_object(drittes).is_not_null()
	assert_int(drittes.ziel).is_equal(NEW_YORK)


# AC-5 und AC-24: Ein Faktor zwischen zwei Ereignissen verschiebt das geplante nicht, wirkt im nächsten Abstand.
func test_ac24_faktor_wirkt_im_naechsten_abstand() -> void:
	var stub: ZwStub = _gdd_stub()
	var f: Fracht = _fracht(stub)
	_eintreten(f, HAMBURG, T0)
	var geplant: int = f.naechstes_entsteht_s(HAMBURG)
	assert_bool(NachfrageFaktor.setzen(f.zustand(), HAMBURG, 1500, 100000, geplant - 10)).is_true()
	assert_int(f.naechstes_entsteht_s(HAMBURG)).is_equal(geplant)
	var fehler: Fehlerzaehler = Fehlerzaehler.new()
	assert_int(NachfrageFaktor.auf_eff(f.zustand(), HAMBURG, geplant, fehler)).is_equal(720)
	assert_int(AbstandRechnung.t_mittel(720, RegeldatenR0.regeldaten(true), fehler)).is_equal(4200)
	_eintreten(f, HAMBURG, geplant)
	var erwartet: int = geplant + AbstandRechnung.abstand_s(720, stub_w2(stub, 5), RegeldatenR0.regeldaten(true), fehler)
	assert_int(f.naechstes_entsteht_s(HAMBURG)).is_equal(erwartet)


func stub_w2(stub: ZwStub, index: int) -> int:
	return ZwStub.rueckfall(HAMBURG, ART, index)


# Ohne Zufallsquelle ändert das Ereignis nichts und meldet einen Fehler.
func test_ohne_zufallsquelle_keine_wirkung() -> void:
	var f: Fracht = _fracht(ZwStub.new())
	f.zufall_setzen(Callable())
	var port: FehlerPort = FehlerPort.new()
	f.fehler_port_setzen(port)
	_eintreten(f, HAMBURG, T0)
	assert_int(f.zustand().ladungen_anzahl()).is_equal(0)
	assert_int(f.zustand().index_n(HAMBURG)).is_equal(0)
	assert_int(port.wert()).is_equal(1)
