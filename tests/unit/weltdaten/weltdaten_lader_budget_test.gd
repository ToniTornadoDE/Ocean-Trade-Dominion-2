## Prüft die Katalog-Fabrik der Startbudget-Messung (Weltdaten Story 011, ADR-0004 Abschnitt 8).
## Die Wanduhr-Messung selbst liegt nicht in der Suite (nicht deterministisch), sondern im Beleg-Skript
## `tools/ci/weltdaten_startbudget.gd`; Beleg: production/qa/evidence/weltdaten-startbudget.md.
extends GdUnitTestSuite


func _gueltig(roh: String) -> bool:
	return RegeldatenLader.new().laden(roh, "", "", "").ist_gueltig()


# Die Messkataloge laden ohne Verstoß, sonst misst das Skript einen Fehlerpfad.
func test_fabrik_katalog_ist_gueltig() -> void:
	assert_bool(_gueltig(WeltKatalogFabrik.regeldaten_roh(6, 12, 2))).is_true()
	assert_bool(_gueltig(WeltKatalogFabrik.regeldaten_roh(8, 25, 2))).is_true()


# AC-28 Umfang: MVP 66 Distanzen, 25 Häfen 300 Distanzen.
func test_fabrik_katalog_hat_den_umfang() -> void:
	var mvp: Dictionary = WeltKatalogFabrik.welt(6, 12, 2)
	var gross: Dictionary = WeltKatalogFabrik.welt(8, 25, 2)
	assert_int((mvp["regionen"] as Array).size()).is_equal(6)
	assert_int((mvp["haefen"] as Array).size()).is_equal(12)
	assert_int((mvp["distanzen"] as Array).size()).is_equal(66)
	assert_int((mvp["schiffsklassen"] as Array).size()).is_equal(2)
	assert_int((gross["haefen"] as Array).size()).is_equal(25)
	assert_int((gross["distanzen"] as Array).size()).is_equal(300)


# Zwei Aufrufe teilen keinen Zustand.
func test_fabrik_baut_je_aufruf_neu() -> void:
	var a: Dictionary = WeltKatalogFabrik.welt(6, 12, 2)
	(a["haefen"] as Array).clear()
	assert_int((WeltKatalogFabrik.welt(6, 12, 2)["haefen"] as Array).size()).is_equal(12)
