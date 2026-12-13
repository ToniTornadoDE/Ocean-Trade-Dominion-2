## Prüft die Einbindung des Wertbaum-Kodierers in den Platz
## (Spielstand AC-01 im Platz, AC-04 Spielstand-Teil; ADR-0002 §7).
extends GdUnitTestSuite


const GROSS: int = 4611686018427387905 # 2^62 + 1


## Liest den Inhalt des ersten Abschnitts eines Platzes über den Dekodierer zurück.
func _erster_abschnitt_inhalt(bytes: PackedByteArray) -> Variant:
	var pos: int = PlatzFormat.KOPF_BYTES
	var n: int = bytes.decode_s64(pos + 1)
	pos += 9 + n + 8
	var laenge: int = bytes.decode_s64(pos)
	pos += 8
	var d: WertbaumDekodierer.Ergebnis = WertbaumDekodierer.dekodieren(bytes.slice(pos, pos + laenge))
	assert_bool(d.ok).is_true()
	return d.wert


func _bauen(inhalt: Variant, schluessel: String = "wirtschaft") -> PlatzFormat.Ergebnis:
	var abschnitte: Dictionary = {schluessel: PlatzFormat.Abschnitt.new(1, inhalt)}
	return PlatzFormat.bauen(StFixture.kopf(), abschnitte, StFixture.uhr())


# AC-01 (im Platz)

func test_int64_und_negativ_kommen_aus_dem_platz_bitgleich_zurueck() -> void:
	# Arrange
	var e: PlatzFormat.Ergebnis = _bauen({"b": GROSS, "a": -1})
	# Act
	var wert: Dictionary = _erster_abschnitt_inhalt(e.bytes)
	# Assert
	assert_bool(e.ok).is_true()
	assert_int(wert["b"]).is_equal(GROSS)
	assert_int(wert["a"]).is_equal(-1)
	assert_int(wert.size()).is_equal(2)


func test_int64_grenzwerte_im_platz() -> void:
	# Arrange
	var e: PlatzFormat.Ergebnis = _bauen({1: 9223372036854775807, 2: -9223372036854775808})
	# Act
	var wert: Dictionary = _erster_abschnitt_inhalt(e.bytes)
	# Assert
	assert_int(wert[1]).is_equal(9223372036854775807)
	assert_int(wert[2]).is_equal(-9223372036854775808)


# AC-04 (Spielstand-Teil)

func test_fliesskommawert_laesst_das_platzbauen_scheitern() -> void:
	# Arrange / Act
	var e: PlatzFormat.Ergebnis = _bauen({"zins": 0.5})
	# Assert
	assert_bool(e.ok).is_false()
	assert_int(e.bytes.size()).is_equal(0)
	assert_str(e.fehler_abschnitt).is_equal("wirtschaft")
	assert_str(e.fehler_pfad).contains("zins")
	assert_str(e.fehler_text).contains("wirtschaft")
	assert_str(e.fehler_text).contains("zins")


func test_gemischte_tabellenschluessel_lassen_das_platzbauen_scheitern() -> void:
	# Arrange / Act
	var e: PlatzFormat.Ergebnis = _bauen({1: 1, "k": 2}, "lager")
	# Assert
	assert_bool(e.ok).is_false()
	assert_int(e.bytes.size()).is_equal(0)
	assert_str(e.fehler_abschnitt).is_equal("lager")
	assert_str(e.fehler_pfad).contains("k")
	assert_str(e.fehler_text).contains("lager")


func test_fehler_in_tiefem_pfad_nennt_system_und_schluessel() -> void:
	# Arrange / Act
	var e: PlatzFormat.Ergebnis = _bauen({"liste": [1, {"x": 1.5}]}, "forschung")
	# Assert
	assert_bool(e.ok).is_false()
	assert_str(e.fehler_abschnitt).is_equal("forschung")
	assert_str(e.fehler_pfad).contains("liste").contains("[1]").contains("x")
