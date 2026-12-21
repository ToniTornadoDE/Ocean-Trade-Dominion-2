## Prüft den Fake [FakePlattformBruecke] (web-plattform/003; ADR-0008 §3).
extends GdUnitTestSuite

var _gemeldet: Array = []


func before_test() -> void:
	_gemeldet = []


func _ziel(art: StringName, wert: Variant, feld: int) -> void:
	_gemeldet.append([art, wert, feld])


func test_ist_konkrete_unterklasse_der_bruecke() -> void:
	var b: PlattformBruecke = FakePlattformBruecke.new()
	assert_bool(b.verfuegbar()).is_true()
	assert_float(b.fenster_breite_css()).is_equal(390.0)


func test_merkt_aufrufe_in_reihenfolge() -> void:
	var b: FakePlattformBruecke = FakePlattformBruecke.new()
	b.feld_oeffnen(3, &"name", "V", Rect2(1, 2, 3, 4))
	b.feld_setzen("x")
	b.feld_schliessen()
	var a: Array[Dictionary] = b.aufrufe()
	assert_int(a.size()).is_equal(3)
	assert_that(a[0][&"name"]).is_equal(FakePlattformBruecke.OEFFNEN)
	assert_int(a[0][&"feld"]).is_equal(3)
	assert_that(a[0][&"rechteck"]).is_equal(Rect2(1, 2, 3, 4))
	assert_that(a[1][&"name"]).is_equal(FakePlattformBruecke.SETZEN)
	assert_that(a[2][&"name"]).is_equal(FakePlattformBruecke.SCHLIESSEN)
	assert_int(b.aktuelles_feld()).is_equal(-1)


func test_einspeisen_ruft_den_rueckruf_mit_dem_aktuellen_feld() -> void:
	var b: FakePlattformBruecke = FakePlattformBruecke.new()
	b.rueckruf_anmelden(_ziel)
	b.feld_oeffnen(2, &"name", "", Rect2())
	b.einspeisen(&"text", "ab")
	b.einspeisen(&"text", "cd", 1)
	assert_array(_gemeldet).is_equal([[&"text", "ab", 2], [&"text", "cd", 1]])


func test_blur_beim_entfernen_meldet_das_alte_feld() -> void:
	var b: FakePlattformBruecke = FakePlattformBruecke.new()
	b.blur_beim_entfernen = true
	b.rueckruf_anmelden(_ziel)
	b.feld_oeffnen(1, &"name", "", Rect2())
	b.feld_oeffnen(2, &"name", "", Rect2())
	b.feld_schliessen()
	assert_array(_gemeldet).is_equal([[&"beendet", &"verlassen", 1], [&"beendet", &"verlassen", 2]])


func test_einspeisen_ohne_rueckruf_tut_nichts() -> void:
	FakePlattformBruecke.new().einspeisen(&"text", "x")
	assert_array(_gemeldet).is_empty()


## web-plattform/008: Der Fake hält den Geräte-Speicher als Wörterbuch und kann ein werfendes `setItem` nachstellen.
func test_geraete_speicher_liest_was_er_schrieb() -> void:
	var b: FakePlattformBruecke = FakePlattformBruecke.new()
	assert_str(b.geraet_lesen_roh("otd.geraet.v1")).is_equal("")
	assert_bool(b.geraet_schreiben_roh("otd.geraet.v1", "{\"v\":1}")).is_true()
	assert_str(b.geraet_lesen_roh("otd.geraet.v1")).is_equal("{\"v\":1}")


func test_geraete_speicher_wirft_auf_wunsch_und_behaelt_den_alten_wert() -> void:
	var b: FakePlattformBruecke = FakePlattformBruecke.new()
	b.geraet_schreiben_roh("otd.geraet.v1", "alt")
	b.speicher_wirft = true
	assert_bool(b.geraet_schreiben_roh("otd.geraet.v1", "neu")).is_false()
	assert_str(b.geraet_lesen_roh("otd.geraet.v1")).is_equal("")
	b.speicher_wirft = false
	assert_str(b.geraet_lesen_roh("otd.geraet.v1")).is_equal("alt")
