## Prüft den Scheibenweg der [SpeicherBruecke] (Spielstand-Story 048, AC-1 und AC-2): Start, Scheiben bis zum Ende,
## Platz byteweise gleich dem Weg in einem Zug, Sperre eines zweiten Schreibens und Ablehnung ohne Schreiber.
extends GdUnitTestSuite

const C_MAX_US: int = 2000
const NAME: String = "A"


func _bruecke(adapter: FakeAdapter) -> SpeicherBruecke:
	var spielstand: Spielstand = Spielstand.new()
	spielstand.platz_schreiber_bauen(adapter, StFixture.uhr(), 5000, 3, SicherungRegeln.UNGUELTIG,
			SicherungRegeln.UNGUELTIG)
	var b: SpeicherBruecke = SpeicherBruecke.new(spielstand, null, Callable(), 3)
	b.senke_setzen(func(_weg: StringName) -> void: pass)
	return b


func _kopf() -> PlatzKopf:
	var k: PlatzKopf = PlatzKopf.new()
	k.schema_version = 2
	k.regeldaten_version = 1
	k.spielzeit_s = 1200
	return k


func _abschnitte() -> Dictionary:
	return {"kern": {"a": 1, "b": [1, 2, 3], "c": "text"}, "log": {"x": 5}}


func _platz(adapter: FakeAdapter) -> PackedByteArray:
	return adapter.wert_lesen(AdapterFormat.STORE_PLAETZE, NAME.to_utf8_buffer())


func test_der_scheibenweg_liefert_denselben_platz_wie_der_weg_in_einem_zug() -> void:
	var zug_adapter: FakeAdapter = FakeAdapter.new()
	_bruecke(zug_adapter).platz_schreiben(_abschnitte(), _kopf())
	var adapter: FakeAdapter = FakeAdapter.new()
	var b: SpeicherBruecke = _bruecke(adapter)
	var scheiben: FakeScheibe = FakeScheibe.new()

	var id: int = b.platz_schreiben_in_scheiben(_abschnitte(), _kopf(), C_MAX_US, 4)
	var n: int = 0
	while b.kodieren_offen() and n < 1000:
		b.kodieren_scheibe(scheiben, C_MAX_US)
		n += 1

	assert_int(id).is_greater(0)
	assert_bool(b.kodieren_offen()).is_false()
	assert_int(_platz(zug_adapter).size()).is_greater(0)
	assert_bool(_platz(adapter) == _platz(zug_adapter)).is_true()


func test_ein_laufendes_kodieren_sperrt_ein_zweites_schreiben() -> void:
	var b: SpeicherBruecke = _bruecke(FakeAdapter.new())
	b.platz_schreiben_in_scheiben(_abschnitte(), _kopf(), C_MAX_US, 0)

	assert_bool(b.kodieren_offen()).is_true()
	assert_bool(b.schreibt()).is_true()
	assert_int(b.platz_schreiben_in_scheiben(_abschnitte(), _kopf(), C_MAX_US, 0)).is_equal(-1)
	assert_int(b.platz_schreiben(_abschnitte(), _kopf())).is_equal(-1)


func test_ohne_schreiber_wird_abgelehnt_und_gemeldet() -> void:
	var b: SpeicherBruecke = SpeicherBruecke.new(Spielstand.new(), null, Callable())
	var wege: Array[StringName] = []
	b.senke_setzen(func(weg: StringName) -> void: wege.append(weg))

	assert_int(b.platz_schreiben_in_scheiben(_abschnitte(), _kopf(), C_MAX_US, 0)).is_equal(-1)
	assert_bool(b.kodieren_offen()).is_false()
	assert_bool(b.kodieren_scheibe(FakeScheibe.new(), 100)).is_false()
	assert_array(wege).is_equal([&"platz_schreiben_in_scheiben"] as Array[StringName])
