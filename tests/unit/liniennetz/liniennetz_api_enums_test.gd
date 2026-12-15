## Prüft `Linie.Status` und `Linie.Richtung` über `LiniennetzApi` (Liniennetz Story 029, AC-1,
## ADR-0005 §8): andere Systeme nennen die Enums über die Api, nicht über `Linie`.
extends GdUnitTestSuite


func test_ac1_status_ueber_api_gleiche_werte() -> void:
	var aktiv: LiniennetzApi.Status = LiniennetzApi.Status.AKTIV
	var aufgeloest: LiniennetzApi.Status = LiniennetzApi.Status.AUFGELOEST
	assert_int(aktiv).is_equal(Linie.Status.AKTIV)
	assert_int(aufgeloest).is_equal(Linie.Status.AUFGELOEST)
	assert_int(aktiv).is_equal(0)
	assert_int(aufgeloest).is_equal(1)
	assert_array(LiniennetzApi.Status.keys()).is_equal(Linie.Status.keys())


func test_ac1_richtung_ueber_api_gleiche_werte() -> void:
	var hin: LiniennetzApi.Richtung = LiniennetzApi.Richtung.HIN
	var zurueck: LiniennetzApi.Richtung = LiniennetzApi.Richtung.ZURUECK
	assert_int(hin).is_equal(Linie.Richtung.HIN)
	assert_int(zurueck).is_equal(Linie.Richtung.ZURUECK)
	assert_int(hin).is_equal(0)
	assert_int(zurueck).is_equal(1)
	assert_array(LiniennetzApi.Richtung.keys()).is_equal(Linie.Richtung.keys())


func test_ac1_api_enum_als_linie_enum_nutzbar() -> void:
	var l: Linie = Linie.new()
	l.status = LiniennetzApi.Status.AUFGELOEST
	assert_int(l.status).is_equal(Linie.Status.AUFGELOEST)
