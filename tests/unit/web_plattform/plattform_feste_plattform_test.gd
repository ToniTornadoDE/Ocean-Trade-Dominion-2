## Prüft den Fake [FestePlattform] (web-plattform/001, AC-3; ADR-0008 §3).
extends GdUnitTestSuite

const FestePlattformKlasse: GDScript = preload("res://tests/support/fakes/feste_plattform.gd")

var _ereignisse: Array = []


func before_test() -> void:
	_ereignisse = []


func _lauschen(p: PlattformPort) -> void:
	p.lage_geaendert.connect(func(l: PlattformLage) -> void: _ereignisse.append(l))
	p.zurueck_geste.connect(func() -> void: _ereignisse.append("zurueck"))
	p.texteingabe_geaendert.connect(func(t: String) -> void: _ereignisse.append(t))
	p.texteingabe_beendet.connect(func(g: StringName) -> void: _ereignisse.append(g))


func test_ist_konkrete_unterklasse_des_ports() -> void:
	var p: PlattformPort = FestePlattformKlasse.new()
	assert_object(p).is_not_null()
	assert_bool(p is PlattformPort).is_true()


func test_lage_beim_bau_und_neutral_ohne_angabe() -> void:
	var l: PlattformLage = PlattformLage.new({&"ist_ios": true})
	assert_bool(FestePlattformKlasse.new(l).lage() == l).is_true()
	assert_bool(FestePlattformKlasse.new().lage().gleich(PlattformLage.new())).is_true()


func test_lage_setzen_sendet_lage_geaendert_genau_einmal() -> void:
	var p: PlattformPort = FestePlattformKlasse.new()
	_lauschen(p)
	var neu: PlattformLage = PlattformLage.new({&"tastatur_hoehe": 300.0})
	p.lage_setzen(neu)
	assert_int(_ereignisse.size()).is_equal(1)
	assert_bool(_ereignisse[0] == neu).is_true()
	assert_bool(p.lage() == neu).is_true()


func test_einspeisen_sendet_text_und_zurueck() -> void:
	var p: PlattformPort = FestePlattformKlasse.new()
	_lauschen(p)
	p.eingabe_einspeisen("Abc")
	p.zurueck_einspeisen()
	assert_array(_ereignisse).is_equal(["Abc", "zurueck"])


func test_aufrufe_in_reihenfolge_mit_argumenten() -> void:
	var p: PlattformPort = FestePlattformKlasse.new()
	p.texteingabe_oeffnen(&"name", "Vorgabe", Rect2(1, 2, 3, 4))
	p.texteingabe_setzen("neu")
	p.live_ansage("Ansage")
	p.texteingabe_schliessen()
	var a: Array[Dictionary] = p.aufrufe()
	assert_int(a.size()).is_equal(4)
	assert_that(a[0][&"name"]).is_equal(FestePlattformKlasse.OEFFNEN)
	assert_that(a[0][&"art"]).is_equal(&"name")
	assert_str(a[0][&"vorgabe"]).is_equal("Vorgabe")
	assert_that(a[0][&"rechteck"]).is_equal(Rect2(1, 2, 3, 4))
	assert_that(a[1][&"name"]).is_equal(FestePlattformKlasse.SETZEN)
	assert_str(a[1][&"text"]).is_equal("neu")
	assert_that(a[2][&"name"]).is_equal(FestePlattformKlasse.ANSAGE)
	assert_that(a[3][&"name"]).is_equal(FestePlattformKlasse.SCHLIESSEN)


func test_aufrufe_liefert_eine_kopie() -> void:
	var p: PlattformPort = FestePlattformKlasse.new()
	p.texteingabe_schliessen()
	p.aufrufe().clear()
	assert_int(p.aufrufe().size()).is_equal(1)


func test_geraet_speicher_und_verweigerung() -> void:
	var p: PlattformPort = FestePlattformKlasse.new()
	assert_str(p.geraet_lesen("k")).is_equal("")
	assert_bool(p.geraet_schreiben("k", "w")).is_true()
	assert_str(p.geraet_lesen("k")).is_equal("w")
	p.geraet_schreiben_erlauben(false)
	assert_bool(p.geraet_schreiben("k", "x")).is_false()
	assert_str(p.geraet_lesen("k")).is_equal("w")


func test_beendet_einspeisen_sendet_den_grund_genau_einmal() -> void:
	var p: PlattformPort = FestePlattformKlasse.new()
	_lauschen(p)
	p.beendet_einspeisen(&"bestaetigt")
	assert_array(_ereignisse).is_equal([&"bestaetigt"])
	p.beendet_einspeisen(&"verlassen")
	assert_array(_ereignisse).is_equal([&"bestaetigt", &"verlassen"])
