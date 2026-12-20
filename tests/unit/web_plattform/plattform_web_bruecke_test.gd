## Prüft das Lesen der Skript-Meldungen in [WebBruecke] (web-plattform/003): JSON-Text `[art, wert, feld]`.
extends GdUnitTestSuite


func test_text_meldung_wird_gelesen() -> void:
	var m: Array = WebBruecke.meldung_lesen('["text","Käpt’n",4]')
	assert_that(m[0]).is_equal(&"text")
	assert_str(m[1]).is_equal("Käpt’n")
	assert_int(m[2]).is_equal(4)


func test_tastatur_meldung_traegt_eine_zahl() -> void:
	var m: Array = WebBruecke.meldung_lesen('["tastatur",291.5,-1]')
	assert_that(m[0]).is_equal(&"tastatur")
	assert_float(m[1]).is_equal(291.5)
	assert_int(m[2]).is_equal(-1)


func test_fehlendes_oder_falsches_feld_ist_minus_eins() -> void:
	assert_int(WebBruecke.meldung_lesen('["fokus",""]')[2]).is_equal(-1)
	assert_int(WebBruecke.meldung_lesen('["fokus","","x"]')[2]).is_equal(-1)
	assert_that(WebBruecke.meldung_lesen('["fokus"]')[1]).is_null()


func test_ungueltiger_text_ergibt_leeres_array() -> void:
	for text: String in ["", "{", "{}", "[]", "[1,2,3]", "\"text\"", "null"]:
		assert_array(WebBruecke.meldung_lesen(text)).is_empty()


func test_ohne_web_ist_die_bruecke_nicht_verfuegbar() -> void:
	assert_bool(WebBruecke.new().verfuegbar()).is_false()
