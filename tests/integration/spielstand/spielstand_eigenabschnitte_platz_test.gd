## Eigenabschnitte in jedem gesicherten Platz (ADR-0002 §15 „Sichern (Ziehen statt Schieben)“, Spielstand Regel 6;
## Befund messung/007 AC-26 vom 2026-12-22): Baut der Spielstand einen Platz über [SpeicherBruecke], zieht er
## `wert_lesen()` jeder angemeldeten [EigenabschnittQuelle] und fügt die Werte mit der Version der Quelle unter ihren
## Schlüsseln zu den Abschnitten des Kerns. Geprüft auf beiden Schreibwegen des Kerns (in einem Zug und in Scheiben) am
## geschriebenen Block im [FakeAdapter], nicht nur an der Tabelle der Brücke.
extends GdUnitTestSuite


## Quelle mit festem Wert und eigener Version.
class WertQuelle extends EigenabschnittQuelle:
	var _schluessel: StringName
	var _version: int
	var wert: Variant

	func _init(schluessel_: StringName, version_: int, wert_: Variant) -> void:
		_schluessel = schluessel_
		_version = version_
		wert = wert_

	func schluessel() -> StringName:
		return _schluessel

	func version() -> int:
		return _version

	func wert_lesen() -> Variant:
		return wert

	func migrieren(_von: int, w: Variant) -> Variant:
		return w

	func leer() -> Variant:
		return {}

	func neue_welt_wert() -> Variant:
		return wert

	func laden(_w: Variant) -> void:
		pass


var _adapter: FakeAdapter
var _spielstand: Spielstand
var _bruecke: SpeicherBruecke
var _messung: WertQuelle


func before_test() -> void:
	_adapter = FakeAdapter.new()
	_spielstand = Spielstand.new()
	_spielstand.platz_schreiber_bauen(_adapter, StFixture.uhr(), 5000, 1, SicherungRegeln.UNGUELTIG,
			SicherungRegeln.UNGUELTIG)
	_messung = WertQuelle.new(&"messung", 1, PackedByteArray([1, 2, 3, 4]))
	_spielstand.eigenabschnitt_anmelden(WertQuelle.new(&"einstieg", 1, {"teil1_fertig": 1, "teil2_fertig": 0}))
	_spielstand.eigenabschnitt_anmelden(WertQuelle.new(&"logbuch", 3, PackedByteArray([9, 8, 7])))
	_spielstand.eigenabschnitt_anmelden(_messung)
	assert_array(_spielstand.anmeldefehler()).is_empty()
	_bruecke = SpeicherBruecke.new(_spielstand, null, Callable(), 1, {"alpha": 2})


func _kern_abschnitte() -> Dictionary:
	var abschnitte: Dictionary = {}
	var vorlage: Dictionary = StFixture.abschnitte_mit_kern()
	for k: Variant in vorlage.keys():
		if k != "verwaltung":
			abschnitte[k] = (vorlage[k] as PlatzFormat.Abschnitt).inhalt
	return abschnitte


func _kopf() -> PlatzKopf:
	var kopf: PlatzKopf = PlatzKopf.new()
	kopf.schema_version = 2
	kopf.regeldaten_version = 1
	return kopf


## Prüft Tabelle der Brücke und geschriebenen Block auf die drei Eigenabschnitte.
func _pruefen(block: PackedByteArray) -> void:
	var gebaut: Dictionary = _bruecke.zuletzt_gebaut()
	for schluessel: String in ["einstieg", "logbuch", "messung"]:
		assert_bool(gebaut.has(schluessel)).override_failure_message("fehlt: " + schluessel).is_true()
		assert_bool(block.hex_encode().contains(schluessel.to_utf8_buffer().hex_encode())) \
				.override_failure_message("fehlt im Block: " + schluessel).is_true()
	assert_int((gebaut["logbuch"] as PlatzFormat.Abschnitt).version).is_equal(3)
	assert_array((gebaut["messung"] as PlatzFormat.Abschnitt).inhalt as PackedByteArray) \
			.is_equal(PackedByteArray([1, 2, 3, 4]))
	assert_bool(gebaut.has("kern")).is_true()


func test_platz_in_einem_zug_traegt_messung_einstieg_und_logbuch() -> void:
	# Act
	assert_int(_bruecke.platz_schreiben(_kern_abschnitte(), _kopf())).is_greater(0)
	_adapter.vorruecken(10000)

	# Assert
	_pruefen(_adapter.wert_lesen(AdapterFormat.STORE_PLAETZE, "A".to_utf8_buffer()))


func test_platz_in_scheiben_traegt_messung_einstieg_und_logbuch() -> void:
	# Act
	assert_int(_bruecke.platz_schreiben_in_scheiben(_kern_abschnitte(), _kopf(), 1_000_000, 0)).is_greater(0)
	for _i: int in 200:
		if not _bruecke.kodieren_offen():
			break
		_bruecke.kodieren_scheibe(FakeScheibe.new(), 1_000_000)
	_adapter.vorruecken(10000)

	# Assert
	_pruefen(_adapter.wert_lesen(AdapterFormat.STORE_PLAETZE, "A".to_utf8_buffer()))


func test_jeder_platz_zieht_den_aktuellen_wert_der_quelle() -> void:
	# Arrange: erster Platz, dann ändert die Quelle ihren Wert
	assert_int(_bruecke.platz_schreiben(_kern_abschnitte(), _kopf())).is_greater(0)
	_adapter.vorruecken(10000)
	_messung.wert = PackedByteArray([5, 6])

	# Act
	assert_int(_bruecke.platz_schreiben(_kern_abschnitte(), _kopf())).is_greater(0)
	_adapter.vorruecken(10000)

	# Assert
	assert_array((_bruecke.zuletzt_gebaut()["messung"] as PlatzFormat.Abschnitt).inhalt as PackedByteArray) \
			.is_equal(PackedByteArray([5, 6]))
