## Abrechnungsbogen und Kontor (EO Story 014): Wirtschaft AC-48, AC-51, AC-52, AC-56.
extends GdUnitTestSuite

const Fx := preload("res://tests/unit/entscheidungs_oberflaeche/fixtures/eo_masse_fixture.gd")
const BESITZER: int = 1
const PERIODE: int = 41532
const ZINNOBER: String = "zinnober"
const DISPO_SATZ: String = "Kasse unter null. Schiffe fahren weiter, Käufe warten, bis die Kasse wieder reicht."
const HAUSFARBE: String = "#3A6E8F"

var _werte: Abrechnungsbogen.Werte


func before_test() -> void:
	_werte = Abrechnungsbogen.Werte.aus_text(FileAccess.get_file_as_string(Abrechnungsbogen.Werte.DATEI))


func _zeile(periode: int, art: int, betrag: int, teu: int = 0) -> HauptbuchZeile:
	var z := HauptbuchZeile.new()
	z.besitzer = BESITZER
	z.periodennummer = periode
	z.art = art
	z.betrag = betrag
	z.teu = teu
	return z


## Zustand aus Wirtschaft AC-20 nach dem Stichtag +64 800.
func _ls_ac20() -> WirtschaftLesesicht:
	var ls := WirtschaftLesesicht.new()
	ls.besitzer = BESITZER
	ls.kasse = 14100200
	ls.schuld = 3370200
	ls.kassen = {BESITZER: 14100200}
	ls.schuld_je_besitzer = {BESITZER: 3370200}
	ls.naechster_stichtag_s = 108000
	ls.flotte = {&"K": 1}
	ls.hauptbuch = [_zeile(PERIODE - 1, HauptbuchZeile.Art.ERLOES, 70000),
			_zeile(PERIODE - 1, HauptbuchZeile.Art.BETRIEB, 200000),
			_zeile(PERIODE, HauptbuchZeile.Art.ERLOES, 1166000, 158),
			_zeile(PERIODE, HauptbuchZeile.Art.BETRIEB, 400000),
			_zeile(PERIODE, HauptbuchZeile.Art.ZINS, 36000),
			_zeile(PERIODE, HauptbuchZeile.Art.TILGUNG, 229800)]
	return ls


func _ls_dispo() -> WirtschaftLesesicht:
	var ls := WirtschaftLesesicht.new()
	ls.besitzer = BESITZER
	ls.kasse = -101000
	ls.kassen = {BESITZER: -101000}
	ls.naechster_stichtag_s = 108000
	ls.flotte = {&"K": 1}
	return ls


func test_werte_datei_gueltig() -> void:
	assert_object(_werte).is_not_null()


# --- Wirtschaft AC-48 ---

func test_bogen_ac48_kasse_saldo_stichtag() -> void:
	var i := Abrechnungsbogen.inhalt(_ls_ac20(), BESITZER, 13600000, _werte)
	assert_str(i.kasse.wert).is_equal("141 002")
	assert_str(i.saldo.wert).is_equal("+ 5 002")
	assert_str(i.stichtag.wert).is_equal("06:00")


func test_bogen_ac48_posten_der_letzten_periode() -> void:
	var i := Abrechnungsbogen.inhalt(_ls_ac20(), BESITZER, 13600000, _werte)
	assert_str(i.posten[0].wert).is_equal("11 660")
	assert_str(i.posten[0].name).contains("158 TEU")
	assert_str(i.posten[1].wert).is_equal("4 000")
	assert_str(i.posten[1].name).contains("1 Schiff")
	assert_str(i.posten[2].wert).is_equal("360")
	assert_str(i.posten[3].wert).is_equal("2 298")
	assert_str(i.posten[4].wert).is_equal("33 702")


func test_bogen_ac48_ohne_kasse_neu_ab_entfaellt_saldo() -> void:
	var i := Abrechnungsbogen.inhalt(_ls_ac20(), BESITZER, null, _werte)
	assert_object(i.saldo).is_null()


func test_bogen_ac48_verlauf_positiv_gefuellt_negativ_umriss() -> void:
	var i := Abrechnungsbogen.inhalt(_ls_ac20(), BESITZER, 13600000, _werte)
	assert_array(i.verlauf).is_equal([-130000, 730000])
	var v := Abrechnungsbogen.Verlauf.new()
	v.setzen(i.verlauf, _werte.petrol, _werte.balken_b, _werte.balken_luecke, _werte.verlauf_h)
	var b: Array[Dictionary] = v.balken(_werte.verlauf_h)
	var mitte: float = _werte.verlauf_h / 2.0
	assert_bool(b[0]["gefuellt"]).is_false()
	assert_float((b[0]["rect"] as Rect2).position.y).is_equal(mitte)
	assert_bool(b[1]["gefuellt"]).is_true()
	assert_float((b[1]["rect"] as Rect2).end.y).is_equal(mitte)
	v.free()


func test_bogen_ac48_folge_eintraege_und_nur_weiter() -> void:
	var i := Abrechnungsbogen.inhalt(_ls_ac20(), BESITZER, 13600000, _werte)
	assert_array(i.eintraege).is_equal([Abrechnungsbogen.EINTRAG_INVESTIEREN, Abrechnungsbogen.EINTRAG_KREDIT,
			Abrechnungsbogen.EINTRAG_TILGEN])
	var bogen: Abrechnungsbogen = auto_free(Abrechnungsbogen.new())
	var gerufen: Array[int] = [0]
	bogen.einrichten(i, _werte, true, HAUSFARBE, func() -> void: gerufen[0] += 1)
	assert_str(bogen.weiter_knopf().text).is_equal("Weiter")
	assert_float(bogen.weiter_knopf().custom_minimum_size.y).is_equal(48.0)
	bogen.weiter_knopf().pressed.emit()
	assert_int(gerufen[0]).is_equal(1)
	assert_that(bogen.kopf_farbe()).is_equal(Color.html(HAUSFARBE))
	var h := Abrechnungsbogen.huelle(i, true, _werte)
	assert_bool(h.mit_knopfzeile).is_true()
	assert_int(h.knoepfe).is_equal(1)


func test_bogen_ac48_aus_kontor_ohne_knopfzeile() -> void:
	var i := Abrechnungsbogen.inhalt(_ls_ac20(), BESITZER, 13600000, _werte)
	var bogen: Abrechnungsbogen = auto_free(Abrechnungsbogen.new())
	var gerufen: Array[int] = [0]
	bogen.einrichten(i, _werte, false, HAUSFARBE, func() -> void: gerufen[0] += 1)
	assert_object(bogen.weiter_knopf()).is_null()
	bogen.weiter_tippen()
	assert_int(gerufen[0]).is_equal(0)
	assert_bool(Abrechnungsbogen.huelle(i, false, _werte).mit_knopfzeile).is_false()


# UX `kontor.md`, Bogen-Einträge: Kredit nennt den freien Rahmen, Tilgen die offene Schuld.
func test_bogen_eintraege_nennen_freien_rahmen_und_offene_schuld() -> void:
	# Arrange
	var ls: WirtschaftLesesicht = _ls_ac20()
	ls.rahmen_je_besitzer = {BESITZER: 6970200}
	var bogen: Abrechnungsbogen = auto_free(Abrechnungsbogen.new())

	# Act
	bogen.einrichten(Abrechnungsbogen.inhalt(ls, BESITZER, null, _werte), _werte, true, "", Callable())

	# Assert
	var kredit: EoZweiZeilenEintrag = bogen.knopf(Abrechnungsbogen.EINTRAG_KREDIT)
	var tilgen: EoZweiZeilenEintrag = bogen.knopf(Abrechnungsbogen.EINTRAG_TILGEN)
	assert_str(kredit.unterzeile_text()).is_equal("frei 36 000")
	assert_str(tilgen.unterzeile_text()).is_equal("offen 33 702")
	# Ohne Hausfarbe gilt Minze, nicht Petrol auf Petrol.
	assert_that(bogen.kopf_farbe()).is_equal(Color.html("#40D0B0"))


func test_bogen_ac48_ohne_schuld_kein_tilgen() -> void:
	var i := Abrechnungsbogen.inhalt(_ls_dispo(), BESITZER, null, _werte)
	assert_bool(i.eintraege.has(Abrechnungsbogen.EINTRAG_TILGEN)).is_false()


# --- Wirtschaft AC-51 ---

func test_bogen_ac51_dispo_band_kasse_und_grund() -> void:
	var i := Abrechnungsbogen.inhalt(_ls_dispo(), BESITZER, null, _werte)
	assert_bool(i.dispo).is_true()
	assert_str(i.dispo_satz).is_equal(DISPO_SATZ)
	assert_str(i.kasse.wert).is_equal("−1 010")
	assert_bool(i.unterzeilen.has(Abrechnungsbogen.EINTRAG_INVESTIEREN)).is_true()


func test_bogen_ac51_dispo_band_mit_zeichen_in_petrol() -> void:
	# Arrange
	var bogen: Abrechnungsbogen = auto_free(Abrechnungsbogen.new())

	# Act
	bogen.einrichten(Abrechnungsbogen.inhalt(_ls_dispo(), BESITZER, null, _werte), _werte, false, HAUSFARBE, Callable())

	# Assert
	var rahmen: StyleBoxFlat = bogen.band().get_theme_stylebox(&"panel")
	assert_bool(rahmen.draw_center).is_false()
	assert_that(rahmen.border_color).is_equal(_werte.petrol)
	assert_str(bogen.band().zeile().text()).is_equal(DISPO_SATZ)
	assert_bool(bogen.band().zeile().warnung).is_true()


func test_kontor_ac51_dispo_band_in_knochenweiss() -> void:
	var i := Kontor.inhalt(_ls_dispo(), BESITZER, _werte)
	assert_str(i.dispo_satz).is_equal(DISPO_SATZ)
	var k: Kontor = auto_free(Kontor.new())
	k.einrichten(i, _werte)
	var rahmen: StyleBoxFlat = k.band().get_theme_stylebox(&"panel")
	assert_bool(rahmen.draw_center).is_false()
	assert_that(rahmen.border_color).is_equal(_werte.knochenweiss)
	assert_str(k.band().zeile().text()).is_equal(DISPO_SATZ)
	assert_bool(k.band().zeile().warnung).is_true()
	assert_str(k.knopf(Kontor.EINTRAG_INVESTIEREN).text).contains(_werte.f("dispo_grund"))


func test_bogen_ac51_kein_zinnober_in_den_werten() -> void:
	var roh: String = FileAccess.get_file_as_string(Abrechnungsbogen.Werte.DATEI)
	assert_str(roh.to_lower()).not_contains(ZINNOBER)
	assert_that(_werte.petrol).is_not_equal(_werte.knochenweiss)


func test_kontor_ac51_ohne_dispo_kein_band_und_eintraege() -> void:
	var i := Kontor.inhalt(_ls_ac20(), BESITZER, _werte)
	assert_bool(i.dispo).is_false()
	assert_int(i.eintraege.size()).is_equal(9)
	var k: Kontor = auto_free(Kontor.new())
	k.einrichten(i, _werte)
	assert_object(k.band()).is_null()
	assert_bool(Kontor.huelle(i, _werte).mit_knopfzeile).is_false()


# --- Wirtschaft AC-52 ---

func test_kaufziele_ac52_reicht_und_fehlen() -> void:
	var k := Abrechnungsbogen.kaufziel(10000000, 7200000, _werte)
	var h := Abrechnungsbogen.kaufziel(10000000, 24000000, _werte)
	assert_str(k["text"]).is_equal("reicht")
	assert_bool(k["gedimmt"]).is_false()
	assert_str(h["text"]).is_equal("fehlen 140 000")
	assert_bool(h["gedimmt"]).is_true()


# --- Wirtschaft AC-56 ---

func test_bogen_ac56_rundung_ohne_nachkommastellen() -> void:
	assert_str(Abrechnungsbogen.betrag(322222, _werte)).is_equal("3 222")
	assert_str(Abrechnungsbogen.betrag(-101000, _werte)).is_equal("−1 010")
	assert_str(Abrechnungsbogen.betrag(322250, _werte)).is_equal("3 223")
	assert_str(Abrechnungsbogen.betrag(-322250, _werte)).is_equal("−3 223")


func test_bogen_ac56_bedienelemente_im_unteren_drittel() -> void:
	var masse := Fx.masse()
	var bild: Dictionary = Fx.REF
	var i := Abrechnungsbogen.inhalt(_ls_ac20(), BESITZER, 13600000, _werte)
	var h := Abrechnungsbogen.huelle(i, true, _werte)
	var drittel: float = float(bild["h"]) * 2.0 / 3.0
	var gezaehlt: int = 0
	for e: Dictionary in h.bedienelemente(masse, bild, Fx.kf_oben(bild)):
		if e["ausnahme"]:
			continue
		gezaehlt += 1
		assert_float((e["rect"] as Rect2).position.y).is_greater_equal(drittel)
	assert_int(gezaehlt).is_equal(4)


# --- Kontor-Wege ---

func test_kontor_ziele_der_eintraege() -> void:
	assert_str(String(Kontor.ziel(Kontor.EINTRAG_KREDIT))).is_equal(String(Oberflaeche.KREDIT))
	assert_str(String(Kontor.ziel(Kontor.EINTRAG_DARSTELLUNG))).is_equal(String(Oberflaeche.DARSTELLUNG))
	assert_str(String(Kontor.ziel(Kontor.EINTRAG_LOGBUCH))).is_equal(String(Oberflaeche.KEINE))
