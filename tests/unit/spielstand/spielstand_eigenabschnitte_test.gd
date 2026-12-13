## Prüft Anmeldung und Ziehen der Eigenabschnitt-Quellen (Spielstand-Story 009,
## ADR-0002 §15, Spielstand AC-13) mit Stub-Quellen und Stub-Systemen.
extends GdUnitTestSuite


class StubQuelle extends EigenabschnittQuelle:
	var key: StringName
	var wert: Variant
	var geladen: Array = []
	var lese_aufrufe: int = 0
	var log: Array = []

	func _init(k: StringName, w: Variant = null, protokoll: Array = []) -> void:
		key = k
		wert = w
		log = protokoll

	func schluessel() -> StringName:
		return key

	func version() -> int:
		return 1

	func wert_lesen() -> Variant:
		lese_aufrufe += 1
		return wert

	func migrieren(_von_version: int, w: Variant) -> Variant:
		return w

	func leer() -> Variant:
		return null

	func neue_welt_wert() -> Variant:
		return null

	func laden(w: Variant) -> void:
		geladen.append(w)
		log.append(key)


var _spielstand: Spielstand


func before_test() -> void:
	_spielstand = Spielstand.new()


# --- AC-13: Build-Prüfung -------------------------------------------------

@warning_ignore("unsafe_call_argument")
func test_ac13_reservierter_schluessel_wird_mit_namen_gemeldet() -> void:
	for key: StringName in [&"log", &"verwaltung", &"messung", &"einstieg", &"logbuch"]:
		# Act
		var treffer: Array[StringName] = Spielstand.reservierte_schluessel_finden([&"wirtschaft", key])

		# Assert
		assert_array(treffer).is_equal([key])


func test_ac13_fachsysteme_ohne_reservierte_schluessel_bestehen() -> void:
	# Act
	var treffer: Array[StringName] = Spielstand.reservierte_schluessel_finden([&"wirtschaft", &"lager"])

	# Assert
	assert_array(treffer).is_empty()


# --- Anmeldung -------------------------------------------------------------

func test_anmelden_nimmt_die_drei_eigenen_schluessel_an() -> void:
	# Act
	for key: StringName in [&"einstieg", &"logbuch", &"messung"]:
		_spielstand.eigenabschnitt_anmelden(StubQuelle.new(key))

	# Assert
	assert_int(_spielstand.anmeldefehler().size()).is_equal(0)


func test_anmelden_weist_nicht_reservierten_schluessel_ab() -> void:
	# Act
	_spielstand.eigenabschnitt_anmelden(StubQuelle.new(&"wirtschaft", 1))

	# Assert
	assert_int(_spielstand.anmeldefehler().size()).is_equal(1)
	assert_str(_spielstand.anmeldefehler()[0]).contains("wirtschaft")
	assert_int(_spielstand.eigenabschnitte_ziehen().size()).is_equal(0)


func test_anmelden_weist_kernschluessel_log_ab() -> void:
	# Act
	_spielstand.eigenabschnitt_anmelden(StubQuelle.new(&"log"))

	# Assert
	assert_int(_spielstand.anmeldefehler().size()).is_equal(1)


func test_anmelden_weist_zweite_quelle_ab_und_behaelt_die_erste() -> void:
	# Arrange
	var erste := StubQuelle.new(&"messung", "erste")
	_spielstand.eigenabschnitt_anmelden(erste)

	# Act
	_spielstand.eigenabschnitt_anmelden(StubQuelle.new(&"messung", "zweite"))

	# Assert
	assert_int(_spielstand.anmeldefehler().size()).is_equal(1)
	assert_str(_spielstand.anmeldefehler()[0]).contains("messung")
	assert_that(_spielstand.eigenabschnitte_ziehen()[&"messung"]).is_equal("erste")


# --- Ziehen und Laden ------------------------------------------------------

func test_ziehen_ruft_wert_lesen_jeder_quelle_und_liefert_tiefe_kopie() -> void:
	# Arrange
	var innen: Array = [1, 2]
	var quelle := StubQuelle.new(&"logbuch", {"zeilen": innen})
	_spielstand.eigenabschnitt_anmelden(quelle)
	_spielstand.eigenabschnitt_anmelden(StubQuelle.new(&"einstieg", false))

	# Act
	var werte: Dictionary = _spielstand.eigenabschnitte_ziehen()
	innen.append(3)

	# Assert
	assert_int(quelle.lese_aufrufe).is_equal(1)
	assert_dict(werte).contains_keys([&"logbuch", &"einstieg"])
	assert_array(werte[&"logbuch"]["zeilen"]).is_equal([1, 2])


func test_laden_erhaelt_die_quelle_nur_ueber_uebernehmen_in_anmeldereihenfolge() -> void:
	# Arrange
	var protokoll: Array = []
	var a := StubQuelle.new(&"messung", 5, protokoll)
	var b := StubQuelle.new(&"einstieg", 7, protokoll)
	_spielstand.eigenabschnitt_anmelden(a)
	_spielstand.eigenabschnitt_anmelden(b)

	# Act
	_spielstand.eigenabschnitte_ziehen()
	var vor_laden: int = a.geladen.size() + b.geladen.size()
	_spielstand.eigenabschnitte_uebernehmen({&"einstieg": 8, &"messung": 6})

	# Assert
	assert_int(vor_laden).is_equal(0)
	assert_array(protokoll).is_equal([&"messung", &"einstieg"])
	assert_array(a.geladen).is_equal([6])
	assert_array(b.geladen).is_equal([8])


func test_uebernehmen_laesst_quelle_ohne_wert_unberuehrt() -> void:
	# Arrange
	var quelle := StubQuelle.new(&"logbuch")
	_spielstand.eigenabschnitt_anmelden(quelle)

	# Act
	_spielstand.eigenabschnitte_uebernehmen({})

	# Assert
	assert_array(quelle.geladen).is_empty()
