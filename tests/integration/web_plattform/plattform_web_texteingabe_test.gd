## Prüft [WebPlattform] mit dem Fake der Brücke (web-plattform/003, AC-1, AC-3, AC-5; Browserteile im Chromium-Lauf).
extends GdUnitTestSuite

var _breite: float = 390.0
var _bruecke: FakePlattformBruecke
var _p: WebPlattform
var _ereignisse: Array = []


func before_test() -> void:
	_breite = 390.0
	_ereignisse = []
	_bruecke = FakePlattformBruecke.new()
	_p = WebPlattform.new(_bruecke, func() -> float: return _breite)
	_p.texteingabe_geaendert.connect(func(t: String) -> void: _ereignisse.append(["text", t]))
	_p.texteingabe_beendet.connect(func(g: StringName) -> void: _ereignisse.append(["beendet", g]))
	_p.lage_geaendert.connect(func(l: PlattformLage) -> void: _ereignisse.append(["lage", l]))


func _oeffnen(art: StringName = &"name") -> void:
	_p.texteingabe_oeffnen(art, "Vorgabe", Rect2(10, 20, 100, 40))


func _namen() -> Array:
	return _bruecke.aufrufe().map(func(a: Dictionary) -> StringName: return a[&"name"])


func test_ist_ein_plattform_port_mit_neutralen_werten() -> void:
	var port: PlattformPort = _p
	assert_bool(port.lage().gleich(PlattformLage.new())).is_true()
	assert_str(port.geraet_lesen("k")).is_equal("")
	assert_bool(port.geraet_schreiben("k", "w")).is_false()
	port.live_ansage("x")
	assert_array(_bruecke.aufrufe()).is_empty()


func test_oeffnen_gibt_art_vorgabe_und_umgerechnetes_rechteck_weiter() -> void:
	_breite = 780.0
	_oeffnen(&"import_text")
	var a: Dictionary = _bruecke.aufrufe()[0]
	assert_that(a[&"art"]).is_equal(&"import_text")
	assert_str(a[&"vorgabe"]).is_equal("Vorgabe")
	assert_that(a[&"rechteck"]).is_equal(Rect2(5, 10, 50, 20))


func test_zweites_oeffnen_ersetzt_mit_neuer_feldnummer() -> void:
	_oeffnen()
	_oeffnen()
	var a: Array[Dictionary] = _bruecke.aufrufe()
	assert_int(a.size()).is_equal(2)
	assert_int(a[1][&"feld"]).is_not_equal(a[0][&"feld"])


func test_jede_aenderung_loest_genau_ein_geaendert_aus_ohne_filter() -> void:
	_oeffnen()
	_bruecke.einspeisen(&"text", "Käpt’n Maß")
	_bruecke.einspeisen(&"text", "")
	assert_array(_ereignisse).is_equal([["text", "Käpt’n Maß"], ["text", ""]])


func test_setzen_schreibt_ins_feld_und_loest_nichts_aus() -> void:
	_oeffnen()
	_p.texteingabe_setzen("neu")
	assert_that(_bruecke.aufrufe()[1][&"text"]).is_equal("neu")
	assert_array(_ereignisse).is_empty()


func test_setzen_und_schliessen_ohne_offenes_feld_wirken_nicht() -> void:
	_p.texteingabe_setzen("x")
	_p.texteingabe_schliessen()
	assert_array(_bruecke.aufrufe()).is_empty()
	_oeffnen()
	_p.texteingabe_schliessen()
	_p.texteingabe_schliessen()
	assert_array(_namen()).is_equal([FakePlattformBruecke.OEFFNEN, FakePlattformBruecke.SCHLIESSEN])


func test_meldungen_nach_dem_schliessen_oder_alter_felder_fallen_weg() -> void:
	_oeffnen()
	var alt: int = _bruecke.aktuelles_feld()
	_oeffnen()
	_bruecke.einspeisen(&"text", "alt", alt)
	_bruecke.einspeisen(&"beendet", &"bestaetigt", alt)
	_p.texteingabe_schliessen()
	_bruecke.einspeisen(&"text", "spaet", alt + 1)
	assert_array(_ereignisse).is_empty()


func test_enter_sendet_bestaetigt_und_das_folgende_blur_nichts() -> void:
	_oeffnen()
	_bruecke.einspeisen(&"beendet", &"bestaetigt")
	_bruecke.einspeisen(&"beendet", &"verlassen")
	assert_array(_ereignisse).is_equal([["beendet", &"bestaetigt"]])


func test_blur_sendet_verlassen_genau_einmal_auch_beim_textarea() -> void:
	_oeffnen(&"import_text")
	_bruecke.einspeisen(&"beendet", &"verlassen")
	_bruecke.einspeisen(&"beendet", &"verlassen")
	assert_array(_ereignisse).is_equal([["beendet", &"verlassen"]])


func test_neuer_fokus_erlaubt_ein_weiteres_ende() -> void:
	_oeffnen()
	_bruecke.einspeisen(&"beendet", &"verlassen")
	_bruecke.einspeisen(&"fokus", "")
	_bruecke.einspeisen(&"beendet", &"verlassen")
	assert_array(_ereignisse).is_equal([["beendet", &"verlassen"], ["beendet", &"verlassen"]])


func test_unbekannter_grund_wird_ignoriert() -> void:
	_oeffnen()
	_bruecke.einspeisen(&"beendet", &"sonstwas")
	assert_array(_ereignisse).is_empty()


func test_schliessen_sendet_kein_ende_auch_wenn_der_browser_blur_ausloest() -> void:
	_bruecke.blur_beim_entfernen = true
	_oeffnen()
	_p.texteingabe_schliessen()
	assert_array(_ereignisse).is_empty()


func test_ersetzen_sendet_kein_ende_auch_wenn_der_browser_blur_ausloest() -> void:
	_bruecke.blur_beim_entfernen = true
	_oeffnen()
	_oeffnen()
	assert_array(_ereignisse).is_empty()


func test_tastatur_wird_umgerechnet_und_sendet_lage_geaendert() -> void:
	_breite = 780.0
	_bruecke.einspeisen(&"tastatur", 300.0, -1)
	assert_float(_p.lage().tastatur_hoehe).is_equal(600.0)
	assert_int(_ereignisse.size()).is_equal(1)
	assert_bool(_ereignisse[0][1] == _p.lage()).is_true()


func test_tastatur_sendet_nur_bei_geaendertem_wert() -> void:
	_bruecke.einspeisen(&"tastatur", 300, -1)
	_bruecke.einspeisen(&"tastatur", 300.0, -1)
	assert_int(_ereignisse.size()).is_equal(1)
	_bruecke.einspeisen(&"tastatur", 0.0, -1)
	assert_int(_ereignisse.size()).is_equal(2)
	assert_float(_p.lage().tastatur_hoehe).is_equal(0.0)


func test_negativer_rohwert_ist_null_und_sendet_nichts_bei_null() -> void:
	_bruecke.einspeisen(&"tastatur", -40.0, -1)
	assert_float(_p.lage().tastatur_hoehe).is_equal(0.0)
	assert_array(_ereignisse).is_empty()


func test_tastatur_aendert_nur_die_tastaturhoehe() -> void:
	var vorher: PlattformLage = _p.lage()
	_bruecke.einspeisen(&"tastatur", 200.0, -1)
	assert_bool(_p.lage() != vorher).is_true()
	assert_bool(_p.lage().mit({&"tastatur_hoehe": 0.0}).gleich(vorher)).is_true()
	assert_bool(vorher.tastatur_hoehe == 0.0).is_true()


func test_ungueltiger_rohwert_wird_ignoriert() -> void:
	_bruecke.einspeisen(&"tastatur", "abc", -1)
	assert_array(_ereignisse).is_empty()


func test_breite_null_warnt_und_oeffnet_kein_feld() -> void:
	_breite = 0.0
	_oeffnen()
	assert_array(_bruecke.aufrufe()).is_empty()
	_p.texteingabe_setzen("x")
	_p.texteingabe_schliessen()
	assert_array(_bruecke.aufrufe()).is_empty()
	_breite = 390.0
	_bruecke.fensterbreite = 0.0
	_oeffnen()
	assert_array(_bruecke.aufrufe()).is_empty()


func test_adapter_und_bruecke_bilden_keinen_referenzzyklus() -> void:
	var bruecke: FakePlattformBruecke = FakePlattformBruecke.new()
	var p: WebPlattform = WebPlattform.new(bruecke, func() -> float: return 390.0)
	var ref: WeakRef = weakref(p)
	bruecke.feld_oeffnen(1, &"name", "", Rect2())
	p = null
	assert_object(ref.get_ref()).is_null()
	bruecke.einspeisen(&"text", "x")
