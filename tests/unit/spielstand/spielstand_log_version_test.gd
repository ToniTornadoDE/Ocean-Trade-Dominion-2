## Story kern/055 AC-B9: Version des Abschnitts `log`. Der Build schreibt 2 und liest 1 und 2; die Migration ist leer.
extends GdUnitTestSuite


func _abschnitt(version: int) -> AbschnittMigration._Abschnitt:
	var a: AbschnittMigration._Abschnitt = AbschnittMigration._Abschnitt.new()
	a.version = version
	a.wert = [{"index": 0}]
	return a


func test_log_version_ist_2() -> void:
	assert_int(Kern.LOG_VERSION).is_equal(2)


func test_version_1_und_2_werden_unveraendert_gelesen() -> void:
	for version: int in [1, 2]:
		var lauf: AbschnittMigration._Lauf = AbschnittMigration._log(_abschnitt(version))
		assert_int(lauf.status).is_equal(AbschnittMigration.Status.OK)
		assert_array(lauf.wert as Array).is_equal([{"index": 0}])


func test_neuere_version_heisst_bitte_aktualisieren() -> void:
	var lauf: AbschnittMigration._Lauf = AbschnittMigration._log(_abschnitt(3))
	assert_int(lauf.status).is_equal(AbschnittMigration.Status.BITTE_AKTUALISIEREN)


func test_version_unter_1_scheitert() -> void:
	var lauf: AbschnittMigration._Lauf = AbschnittMigration._log(_abschnitt(0))
	assert_int(lauf.status).is_equal(AbschnittMigration.Status.MIGRATION_GESCHEITERT)
