## Prüft die Auftrags-ID zu kurzer Brückenantworten (Story 022, IdbAdapter): ihr Auftrag wird mit
## &"gescheitert" beendet statt offen zu bleiben.
extends GdUnitTestSuite


func test_id_kommt_aus_dem_ersten_feld() -> void:
	assert_int(IdbAdapter.auftrag_id_aus_feldern([7, "ok"])).is_equal(7)
	assert_int(IdbAdapter.auftrag_id_aus_feldern([7.0])).is_equal(7)


func test_ohne_zahl_im_ersten_feld_ist_die_id_minus_eins() -> void:
	assert_int(IdbAdapter.auftrag_id_aus_feldern([])).is_equal(-1)
	assert_int(IdbAdapter.auftrag_id_aus_feldern(["x", 1])).is_equal(-1)
