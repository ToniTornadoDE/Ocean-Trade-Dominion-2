## Prüft die Tippflächen in [WebPlattform] mit dem Fake der Brücke (web-plattform/010, ADR-0009 §13; Browserteile im
## Chromium-Lauf, Evidence web-plattform-010).
extends GdUnitTestSuite

const GRENZE: int = 1000
const KENNUNG: int = 7
const RECHTECK: Rect2 = Rect2(10, 20, 100, 40)

var _breite: float = 390.0
var _bruecke: FakePlattformBruecke
var _p: WebPlattform
var _ereignisse: Array = []


func before_test() -> void:
	_breite = 390.0
	_ereignisse = []
	_bruecke = FakePlattformBruecke.new()
	_p = WebPlattform.new(_bruecke, func() -> float: return _breite)
	_p.datei_max_bytes = GRENZE
	_p.tippflaeche_gedrueckt.connect(func(k: int, g: bool) -> void: _ereignisse.append(["druck", k, g]))
	_p.tippflaeche_ergebnis.connect(func(k: int, e: StringName, d: PackedByteArray) -> void:
			_ereignisse.append(["ergebnis", k, e, d]))


func _setzen(art: StringName = PlattformPort.TIPP_DATEI_SICHERN) -> bool:
	return _p.tippflaeche_setzen(KENNUNG, art, RECHTECK, "otd-2026-12-08.otd", "Käse".to_utf8_buffer())


func test_setzen_gibt_alles_umgerechnet_und_mit_grenze_an_die_bruecke() -> void:
	_breite = 780.0
	assert_bool(_setzen()).is_true()
	assert_dict(_bruecke.tippflaechen()[KENNUNG]).is_equal({&"art": &"datei_sichern", &"rechteck": Rect2(5, 10, 50, 20),
			&"beschriftung": "otd-2026-12-08.otd", &"inhalt": "Käse".to_utf8_buffer(), &"grenze": GRENZE})


func test_setzen_scheitert_ohne_breite_mit_unbekannter_art_oder_ohne_skript() -> void:
	assert_bool(_setzen(&"sonstwas")).is_false()
	_bruecke.tippflaeche_erlaubt = false
	assert_bool(_setzen()).is_false()
	_bruecke.tippflaeche_erlaubt = true
	_breite = 0.0
	assert_bool(_setzen()).is_false()
	assert_dict(_bruecke.tippflaechen()).is_empty()


func test_gescheitertes_setzen_laesst_keine_alte_flaeche_stehen() -> void:
	_setzen()
	_breite = 0.0
	assert_bool(_setzen()).is_false()
	assert_dict(_bruecke.tippflaechen()).is_empty()


func test_datei_waehlen_braucht_eine_grenze_aus_den_daten() -> void:
	assert_bool(_setzen(PlattformPort.TIPP_DATEI_WAEHLEN)).is_true()
	_p.datei_max_bytes = 0
	assert_bool(_setzen(PlattformPort.TIPP_DATEI_WAEHLEN)).is_false()
	assert_bool(_setzen(PlattformPort.TIPP_TEXT_KOPIEREN)).is_true()


func test_bewegen_rechnet_mit_der_jetzigen_breite_auch_bei_gleichem_rechteck() -> void:
	_setzen()
	_bruecke.fensterbreite = 780.0
	_p.tippflaeche_bewegen(KENNUNG, RECHTECK)
	assert_that(_bruecke.tippflaechen()[KENNUNG][&"rechteck"]).is_equal(Rect2(20, 40, 200, 80))


func test_neue_bildgroesse_rueckt_die_flaechen_nach() -> void:
	_setzen()
	_bruecke.fensterbreite = 780.0
	_p.groesse_melden(Vector2(390, 844))
	assert_that(_bruecke.tippflaechen()[KENNUNG][&"rechteck"]).is_equal(Rect2(20, 40, 200, 80))


func test_unbekannte_kennung_bewegen_und_entfernen_wirkt_nicht() -> void:
	_p.tippflaeche_bewegen(KENNUNG, RECHTECK)
	_p.tippflaeche_entfernen(KENNUNG)
	assert_array(_bruecke.aufrufe()).is_empty()


func test_druck_kommt_nur_solange_die_flaeche_liegt() -> void:
	_setzen()
	_bruecke.einspeisen(&"tipp_druck", true, KENNUNG)
	_bruecke.einspeisen(&"tipp_druck", false, KENNUNG)
	_p.tippflaeche_entfernen(KENNUNG)
	_bruecke.einspeisen(&"tipp_druck", true, KENNUNG)
	assert_array(_ereignisse).is_equal([["druck", KENNUNG, true], ["druck", KENNUNG, false]])


func test_ergebnis_ohne_daten() -> void:
	_setzen()
	for e: StringName in [&"ok", &"abgebrochen", &"gescheitert", &"zu_gross"]:
		_ereignisse.clear()
		_bruecke.einspeisen(&"tipp_ergebnis", {"e": String(e)}, KENNUNG)
		assert_array(_ereignisse).is_equal([["ergebnis", KENNUNG, e, PackedByteArray()]])


func test_gewaehlte_datei_kommt_bytegleich_an() -> void:
	var bytes: PackedByteArray = PackedByteArray([0, 255, 10, 13, 128])
	_setzen(PlattformPort.TIPP_DATEI_WAEHLEN)
	_bruecke.einspeisen(&"tipp_ergebnis", {"e": "ok", "d": Marshalls.raw_to_base64(bytes)}, KENNUNG)
	assert_array(_ereignisse).is_equal([["ergebnis", KENNUNG, &"ok", bytes]])


func test_ergebnis_kommt_auch_nach_dem_entfernen_genau_einmal() -> void:
	_setzen()
	_p.tippflaeche_entfernen(KENNUNG)
	_bruecke.einspeisen(&"tipp_ergebnis", {"e": "ok"}, KENNUNG)
	assert_array(_ereignisse).is_equal([["ergebnis", KENNUNG, &"ok", PackedByteArray()]])


func test_unbekanntes_ergebnis_und_falsche_form_fallen_weg() -> void:
	_setzen()
	_bruecke.einspeisen(&"tipp_ergebnis", {"e": "sonstwas"}, KENNUNG)
	_bruecke.einspeisen(&"tipp_ergebnis", "ok", KENNUNG)
	_bruecke.einspeisen(&"tipp_druck", "ja", KENNUNG)
	assert_array(_ereignisse).is_empty()


func test_desktop_legt_keine_flaeche_an() -> void:
	var d: DesktopPlattform = DesktopPlattform.new()
	assert_bool(d.tippflaeche_setzen(KENNUNG, PlattformPort.TIPP_DATEI_SICHERN, RECHTECK, "a", PackedByteArray())).is_false()
	d.tippflaeche_bewegen(KENNUNG, RECHTECK)
	d.tippflaeche_entfernen(KENNUNG)


func test_feste_plattform_haelt_flaechen_und_speist_beide_signale_ein() -> void:
	var f: FestePlattform = FestePlattform.new()
	var gemeldet: Array = []
	f.tippflaeche_gedrueckt.connect(func(k: int, g: bool) -> void: gemeldet.append([k, g]))
	f.tippflaeche_ergebnis.connect(func(k: int, e: StringName, d: PackedByteArray) -> void: gemeldet.append([k, e, d]))
	assert_bool(f.tippflaeche_setzen(1, PlattformPort.TIPP_DATEI_SICHERN, RECHTECK, "a.otd", PackedByteArray([1]))).is_true()
	f.tippflaeche_bewegen(1, Rect2(0, 0, 1, 1))
	assert_dict(f.tippflaechen()[1]).is_equal({&"art": &"datei_sichern", &"rechteck": Rect2(0, 0, 1, 1),
			&"beschriftung": "a.otd", &"inhalt": PackedByteArray([1])})
	f.druck_einspeisen(1, true)
	f.ergebnis_einspeisen(1, &"ok", PackedByteArray([2]))
	assert_array(gemeldet).is_equal([[1, true], [1, &"ok", PackedByteArray([2])]])
	f.tippflaeche_entfernen(1)
	assert_dict(f.tippflaechen()).is_empty()
	f.tippflaechen_erlauben(false)
	assert_bool(f.tippflaeche_setzen(1, PlattformPort.TIPP_DATEI_SICHERN, RECHTECK, "a", PackedByteArray())).is_false()
