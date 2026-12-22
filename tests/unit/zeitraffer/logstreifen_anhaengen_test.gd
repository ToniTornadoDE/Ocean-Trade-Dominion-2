## Logstreifen: Zeichen kommen je Bild dazu ([method Logstreifen.zeichen_anhaengen]), ohne den Läufer zurückzusetzen;
## ein neuer Lauf beginnt leer (GDD `zeitraffer-rueckkehr-logbuch.md`, Regel 6, Game Feel „Zeichen erreicht“).
extends GdUnitTestSuite

const B: GDScript = preload("res://tests/fixtures/zeitraffer/logstreifen_beispiel.gd")
const K1: int = 3
const K2: int = 4

var _s: Logstreifen


func before_test() -> void:
	_s = auto_free(Logstreifen.new())
	_s.einrichten(ZeitrafferBildWerte.laden(), B.punkt_abstand_dp())
	_s.size = Vector2(B.BREITE, B.HOEHE)
	_s.lauf_setzen(B.T0, B.ABW_S, PackedInt64Array(), PackedInt64Array(), PackedInt64Array(), PackedInt64Array())


func _teil() -> StreifenZeichenQuelle.Teil:
	return StreifenZeichenQuelle.Teil.new()


func _rolle(rolle: StringName) -> Array[Dictionary]:
	return LogstreifenZeichen.mit_rolle(_s.zeichen(), rolle)


func test_ankuenfte_kommen_schrittweise_dazu_ohne_laeufer_zurueckzusetzen() -> void:
	_s.stand_setzen(B.T_HALB, false, false)
	var laeufer: Rect2 = _rolle(&"laeufer")[0].rect
	var a: StreifenZeichenQuelle.Teil = _teil()
	a.ankuenfte = PackedInt64Array([B.T0 + B.ABW_S / 8])
	_s.zeichen_anhaengen(a)
	assert_int(_rolle(&"punkt").size()).is_equal(1)
	var b: StreifenZeichenQuelle.Teil = _teil()
	b.ankuenfte = PackedInt64Array([B.T0 + B.ABW_S / 3])
	_s.zeichen_anhaengen(b)
	assert_int(_rolle(&"punkt").size()).is_equal(2)
	assert_object(_rolle(&"laeufer")[0].rect).is_equal(laeufer)
	assert_int(_s.bild()).is_equal(LogstreifenZeichen.Bild.LAUF)


func test_stichtag_wird_marke() -> void:
	_s.stand_setzen(B.T_HALB, false, false)
	var vorher: int = _rolle(&"marke").size()
	var a: StreifenZeichenQuelle.Teil = _teil()
	a.stichtage = PackedInt64Array([B.T0 + 3600])
	_s.zeichen_anhaengen(a)
	assert_int(_rolle(&"marke").size()).is_equal(vorher + 1)


func test_beginn_oeffnet_klammer_bis_lauf_ende_und_ende_schliesst_sie() -> void:
	var a: StreifenZeichenQuelle.Teil = _teil()
	a.beginne = PackedInt64Array([B.T0 + 3600])
	a.beginn_kennungen = PackedInt64Array([K1])
	_s.zeichen_anhaengen(a)
	_s.stand_setzen(B.T_HALB, false, false)
	assert_int(_rolle(&"klammer").size()).is_equal(1)
	assert_int(_rolle(&"klammer_fuss").size()).is_equal(1)
	var e: StreifenZeichenQuelle.Teil = _teil()
	e.enden = PackedInt64Array([B.T0 + 7200])
	e.ende_kennungen = PackedInt64Array([K1])
	_s.zeichen_anhaengen(e)
	assert_int(_rolle(&"klammer").size()).is_equal(1)
	assert_int(_rolle(&"klammer_fuss").size()).is_equal(2)


func test_ende_ohne_beginn_gibt_klammer_ab_t0() -> void:
	var e: StreifenZeichenQuelle.Teil = _teil()
	e.enden = PackedInt64Array([B.T0 + 7200])
	e.ende_kennungen = PackedInt64Array([K2])
	_s.zeichen_anhaengen(e)
	_s.stand_setzen(B.T_HALB, false, false)
	var klammern: Array[Dictionary] = _rolle(&"klammer")
	assert_int(klammern.size()).is_equal(1)
	assert_float((klammern[0].rect as Rect2).position.y).is_equal(
			float(StreifenGeometrie.y_von(B.T0, B.T0, B.ABW_S, B.HOEHE, Fehlerzaehler.new())))


func test_neuer_lauf_beginnt_leer() -> void:
	var a: StreifenZeichenQuelle.Teil = _teil()
	a.ankuenfte = PackedInt64Array([B.T0 + 60])
	a.beginne = PackedInt64Array([B.T0 + 60])
	a.beginn_kennungen = PackedInt64Array([K1])
	_s.zeichen_anhaengen(a)
	_s.lauf_setzen(B.T0, B.ABW_S, PackedInt64Array(), PackedInt64Array(), PackedInt64Array(), PackedInt64Array())
	_s.stand_setzen(B.T_HALB, false, false)
	assert_int(_rolle(&"punkt").size()).is_equal(0)
	assert_int(_rolle(&"klammer").size()).is_equal(0)
	# Ein Ende zur Kennung des alten Laufs öffnet eine neue Klammer ab t0, schließt keine alte.
	var e: StreifenZeichenQuelle.Teil = _teil()
	e.enden = PackedInt64Array([B.T0 + 120])
	e.ende_kennungen = PackedInt64Array([K1])
	_s.zeichen_anhaengen(e)
	assert_int(_rolle(&"klammer").size()).is_equal(1)


# ADR-0007 §3, Nachtrag 2026-12-22: Ein Ereignis, das vor der Abwesenheit beginnt und erst danach endet, steht nicht im
# Strom; die offene Klammer aus der Lesesicht reicht von t0 bis zum Lauf-Ende. Kommt doch ein Ende, schließt es dieselbe
# Klammer, statt eine zweite zu öffnen.
func test_beim_laden_aktives_ereignis_gibt_klammer_ueber_den_ganzen_lauf() -> void:
	var e: EreignisseLesesicht.EreignisSicht = EreignisseLesesicht.EreignisSicht.new()
	e.kennung = K1
	e.zustand = EreignisEintrag.AKTIV
	e.beginn = B.T0 - 3600
	e.ende = B.T0 + B.ABW_S + 3600
	var ereignisse: Array[EreignisseLesesicht.EreignisSicht] = [e]
	_s.zeichen_anhaengen(StreifenZeichenQuelle.offene_klammern(ereignisse, B.T0))
	_s.stand_setzen(B.T0 + B.ABW_S, false, false)
	var klammern: Array[Dictionary] = _rolle(&"klammer")
	assert_int(klammern.size()).is_equal(1)
	assert_float((klammern[0].rect as Rect2).position.y).is_equal(
			float(StreifenGeometrie.y_von(B.T0, B.T0, B.ABW_S, B.HOEHE, Fehlerzaehler.new())))
	var ende: StreifenZeichenQuelle.Teil = _teil()
	ende.enden = PackedInt64Array([B.T0 + 7200])
	ende.ende_kennungen = PackedInt64Array([K1])
	_s.zeichen_anhaengen(ende)
	assert_int(_rolle(&"klammer").size()).is_equal(1)
	assert_int(_rolle(&"klammer_fuss").size()).is_equal(2)
