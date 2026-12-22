## [HostGruendung] über einer bestehenden Welt (GDD Spielstand Regel 1, ADR-0002 §16): Die neuen Plätze tragen die höchste
## lokale gültige Sicherungsnummer plus 1 und plus 2, und die neue Welt gewinnt auch, wenn danach ein Platz ausfällt.
extends GdUnitTestSuite

const FRIST_MS: int = 5000
const HOECHSTE: int = 40


func _nummer(adapter: FakeAdapter, name: String) -> int:
	return LadePipeline.platz_pruefen(StringName(name),
			adapter.wert_lesen(AdapterFormat.STORE_PLAETZE, name.to_utf8_buffer())).sicherungsnummer


func test_neue_welt_ueber_bestehender_zaehlt_die_sicherungsnummern_weiter() -> void:
	# Arrange
	var adapter: FakeAdapter = FakeAdapter.new()
	var spielstand: Spielstand = Spielstand.new()
	spielstand.platz_schreiber_bauen(adapter, StFixture.uhr(), FRIST_MS, 1, HOECHSTE - 1, HOECHSTE)
	var gruendung: HostGruendung = HostGruendung.new(spielstand, FRIST_MS)
	gruendung.binden(adapter, StFixture.uhr())
	var kopf: PlatzKopf = PlatzKopf.new()
	kopf.schema_version = 1

	# Act
	gruendung.welt_anlegen({"kern": StFixture.kern_abschnitt()}, kopf)

	# Assert
	var nummern: Array[int] = [_nummer(adapter, "A"), _nummer(adapter, "B")]
	nummern.sort()
	assert_array(nummern).is_equal([HOECHSTE + 1, HOECHSTE + 2])
