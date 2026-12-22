## Prüft Kopf, Abschnittsrahmen und Fixture `ST` des Binärformats `LWSS`
## (Spielstand AC-02, AC-03; ADR-0002 §7). Abschnittsinhalt und Fehlerfälle: Story 007.
extends GdUnitTestSuite


func _lies_int64(bytes: PackedByteArray, offset: int) -> int:
	return bytes.decode_s64(offset)


func _kopf_feld(bytes: PackedByteArray, index: int) -> int:
	return _lies_int64(bytes, 4 + 8 * index)


## Liest die Schlüssel der Abschnitte der Reihe nach, ohne den Dekodierer zu nutzen.
func _abschnitt_schluessel(bytes: PackedByteArray) -> Array[PackedByteArray]:
	var ergebnis: Array[PackedByteArray] = []
	var anzahl: int = _kopf_feld(bytes, 11)
	var pos: int = PlatzFormat.KOPF_BYTES
	for i: int in anzahl:
		assert_int(bytes[pos]).is_equal(1)
		var n: int = _lies_int64(bytes, pos + 1)
		ergebnis.append(bytes.slice(pos + 9, pos + 9 + n))
		pos += 9 + n + 8
		var inhalt_laenge: int = _lies_int64(bytes, pos)
		pos += 8 + inhalt_laenge
	assert_int(pos).is_equal(bytes.size())
	return ergebnis


func _abschnitt_mit(schluessel: Array[String]) -> Dictionary:
	var d: Dictionary = {}
	for s: String in schluessel:
		d[s] = PlatzFormat.Abschnitt.new(1, {"x": 1})
	return d


# AC-03: Kopf, Reihenfolge der Abschnitte und der Tabellenschlüssel

func test_platz_beginnt_mit_lwss_und_hat_92_byte_kopf() -> void:
	# Arrange
	var kopf: PlatzFormat.Kopf = StFixture.kopf()
	# Act
	var e: PlatzFormat.Ergebnis = PlatzFormat.bauen(kopf, _abschnitt_mit(["Z"]), StFixture.uhr())
	# Assert
	assert_bool(e.ok).is_true()
	assert_array(e.bytes.slice(0, 4)).is_equal([0x4C, 0x57, 0x53, 0x53])
	assert_int(PlatzFormat.KOPF_BYTES).is_equal(100)
	assert_int(4 + 12 * 8).is_equal(100)
	assert_int(_kopf_feld(e.bytes, 0)).is_equal(kopf.formatversion)
	assert_int(_kopf_feld(e.bytes, 1)).is_equal(kopf.schema_version)
	assert_int(_kopf_feld(e.bytes, 2)).is_equal(kopf.regeldaten_version)
	assert_int(_kopf_feld(e.bytes, 3)).is_equal(kopf.generation)
	assert_int(_kopf_feld(e.bytes, 4)).is_equal(kopf.journal_basis)
	assert_int(_kopf_feld(e.bytes, 5)).is_equal(kopf.sicherungsnummer)
	assert_int(_kopf_feld(e.bytes, 6)).is_equal(kopf.spielzeit)
	assert_int(_kopf_feld(e.bytes, 7)).is_equal(StFixture.UHR_SEKUNDE)
	assert_int(kopf.gruendungszeit).is_greater(0)
	assert_int(_kopf_feld(e.bytes, 8)).is_equal(kopf.gruendungszeit)
	assert_int(_kopf_feld(e.bytes, 9)).is_equal(e.bytes.size())
	assert_int(_kopf_feld(e.bytes, 10)).is_equal(DatenPruefsumme.fuer_platz(e.bytes))
	assert_int(_kopf_feld(e.bytes, 11)).is_equal(1)


func test_felder_sind_little_endian() -> void:
	# Arrange
	var kopf: PlatzFormat.Kopf = StFixture.kopf()
	kopf.generation = 0x0102030405060708
	# Act
	var e: PlatzFormat.Ergebnis = PlatzFormat.bauen(kopf, {}, StFixture.uhr())
	# Assert — Generation ist das vierte Feld, ab Byte 4 + 3 * 8.
	assert_array(e.bytes.slice(28, 36)).is_equal([8, 7, 6, 5, 4, 3, 2, 1])
	assert_int(e.bytes.size()).is_equal(100)
	assert_int(_kopf_feld(e.bytes, 11)).is_equal(0)


func test_abschnitte_stehen_nach_utf8_bytes_z_a_ae() -> void:
	# Arrange — Einfügefolge „ä“, „a“, „Z“.
	var abschnitte: Dictionary = _abschnitt_mit(["ä", "a", "Z"])
	# Act
	var e: PlatzFormat.Ergebnis = PlatzFormat.bauen(StFixture.kopf(), abschnitte, StFixture.uhr())
	# Assert
	var schluessel: Array[PackedByteArray] = _abschnitt_schluessel(e.bytes)
	assert_int(_kopf_feld(e.bytes, 11)).is_equal(3)
	assert_array(schluessel[0]).is_equal([0x5A])
	assert_array(schluessel[1]).is_equal([0x61])
	assert_array(schluessel[2]).is_equal([0xC3, 0xA4])


func test_tabellenschluessel_stehen_in_der_reihenfolge_minus2_0_3() -> void:
	# Arrange — Einfügefolge 3, −2, 0.
	var tabelle: Dictionary = {3: "c", -2: "a", 0: "b"}
	var abschnitte: Dictionary = {"t": PlatzFormat.Abschnitt.new(1, tabelle)}
	# Act
	var e: PlatzFormat.Ergebnis = PlatzFormat.bauen(StFixture.kopf(), abschnitte, StFixture.uhr())
	# Assert — Inhalt: Typmarke 4, Anzahl, dann je Paar Typmarke 0 und Schlüssel.
	var inhalt_start: int = PlatzFormat.KOPF_BYTES + 9 + 1 + 8 + 8
	assert_int(e.bytes[inhalt_start]).is_equal(4)
	assert_int(_lies_int64(e.bytes, inhalt_start + 1)).is_equal(3)
	var pos: int = inhalt_start + 9
	var gelesen: Array[int] = []
	for i: int in 3:
		assert_int(e.bytes[pos]).is_equal(0)
		gelesen.append(_lies_int64(e.bytes, pos + 1))
		# Wert ist ein Text: Typmarke, Länge 1, ein Byte.
		pos += 9 + 1 + 8 + 1
	assert_array(gelesen).is_equal([-2, 0, 3])


func test_abschnitt_hat_schluessel_version_laenge_und_inhalt() -> void:
	# Arrange
	var abschnitte: Dictionary = {"ab": PlatzFormat.Abschnitt.new(9, 7)}
	# Act
	var e: PlatzFormat.Ergebnis = PlatzFormat.bauen(StFixture.kopf(), abschnitte, StFixture.uhr())
	# Assert — Schlüssel als Text, Version 9, Länge 9, Inhalt Typmarke 0 und 7.
	var erwartet: PackedByteArray = PackedByteArray([1, 2, 0, 0, 0, 0, 0, 0, 0, 0x61, 0x62])
	erwartet.append_array(PackedByteArray([9, 0, 0, 0, 0, 0, 0, 0]))
	erwartet.append_array(PackedByteArray([9, 0, 0, 0, 0, 0, 0, 0]))
	erwartet.append_array(PackedByteArray([0, 7, 0, 0, 0, 0, 0, 0, 0]))
	assert_array(e.bytes.slice(PlatzFormat.KOPF_BYTES)).is_equal(erwartet)


# Sicherungszeit (ADR-0002 §1)

func test_sicherungszeit_ausserhalb_des_bereichs_wird_null() -> void:
	# Arrange / Act / Assert
	var uhr: FakeUhr = FakeUhr.new()
	for fall: Array in [[-1, 0], [0, 0], [1, 1], [PlatzFormat.SICHERUNGSZEIT_MAX, PlatzFormat.SICHERUNGSZEIT_MAX], [1 << 33, 0]]:
		uhr.setzen(fall[0])
		var e: PlatzFormat.Ergebnis = PlatzFormat.bauen(StFixture.kopf(), {}, uhr)
		assert_int(_kopf_feld(e.bytes, 7)).is_equal(fall[1])


# Regel 4: Alter der Welt; -1 heißt „unbekannt“.
func test_weltalter_ist_spielzeit_minus_gruendungszeit() -> void:
	for fall: Array in [[1200, 200, 1000], [200, 200, 0], [1200, 0, -1], [1200, -5, -1], [1200, 1201, -1]]:
		assert_int(PlatzFormat.weltalter_s(fall[0], fall[1])).is_equal(fall[2])


# AC-02: ST gegen die goldene Datei

func test_st_gleicht_platz_st_bin_byteweise() -> void:
	# Arrange
	var golden: PackedByteArray = FileAccess.get_file_as_bytes(StFixture.GOLDEN_PFAD)
	# Act
	var vorwaerts: PlatzFormat.Ergebnis = StFixture.bauen(false)
	# Assert
	assert_int(golden.size()).is_greater(PlatzFormat.KOPF_BYTES)
	assert_bool(vorwaerts.ok).is_true()
	assert_array(vorwaerts.bytes).is_equal(golden)


func test_st_mit_umgekehrter_einfuegefolge_gleicht_platz_st_bin() -> void:
	# Arrange
	var golden: PackedByteArray = FileAccess.get_file_as_bytes(StFixture.GOLDEN_PFAD)
	# Act
	var rueckwaerts: PlatzFormat.Ergebnis = StFixture.bauen(true)
	# Assert
	assert_bool(rueckwaerts.ok).is_true()
	assert_array(rueckwaerts.bytes).is_equal(golden)


func test_golden_kopf_steht_unabhaengig_fest() -> void:
	# Arrange — Kopf von `ST` von Hand: Formatversion 2, Schema 2, Regeldaten 1, Generation 3,
	# journal_basis 2, Sicherungsnummer 7, Spielzeit 1200, Sicherungszeit der Fake-Uhr, Gründungszeit 200, 5 Abschnitte.
	# Prüfsumme aus tests/fixtures/spielstand/pruefsumme_ref.txt.
	var golden: PackedByteArray = FileAccess.get_file_as_bytes(StFixture.GOLDEN_PFAD)
	var erwartet: Array[int] = [2, 2, 1, 3, 2, 7, 1200, 1797163200, 200, golden.size(), 2102177481540403715, 5]
	# Act / Assert
	assert_array(golden.slice(0, 4)).is_equal([0x4C, 0x57, 0x53, 0x53])
	for i: int in erwartet.size():
		assert_int(_kopf_feld(golden, i)).is_equal(erwartet[i])


func test_st_abschnitte_stehen_aufsteigend() -> void:
	# Arrange / Act
	var e: PlatzFormat.Ergebnis = StFixture.bauen(true)
	# Assert
	var namen: Array[String] = []
	for s: PackedByteArray in _abschnitt_schluessel(e.bytes):
		namen.append(s.get_string_from_utf8())
	assert_array(namen).is_equal(["alpha", "beta", "log", "messung", "verwaltung"])


func test_log_traegt_kommandoart_als_namen() -> void:
	# Arrange — Befund K1: Name als Text, nie als Nummer.
	var golden: PackedByteArray = FileAccess.get_file_as_bytes(StFixture.GOLDEN_PFAD)
	# Act
	var hex: String = golden.hex_encode()
	# Assert — get_string_from_utf8 bräche am ersten Nullbyte ab, daher Suche über Hex.
	assert_bool(hex.contains("takt_setzen".to_utf8_buffer().hex_encode())).is_true()
	assert_bool(hex.contains("schiff_kaufen".to_utf8_buffer().hex_encode())).is_true()


# Fehler wird gemeldet, nicht verschluckt (Einbindung in Story 007)

func test_kodierfehler_nennt_den_abschnitt() -> void:
	# Arrange
	var abschnitte: Dictionary = {"ok": PlatzFormat.Abschnitt.new(1, 1), "kaputt": PlatzFormat.Abschnitt.new(1, 0.5)}
	# Act
	var e: PlatzFormat.Ergebnis = PlatzFormat.bauen(StFixture.kopf(), abschnitte, StFixture.uhr())
	# Assert
	assert_bool(e.ok).is_false()
	assert_str(e.fehler_abschnitt).is_equal("kaputt")
	assert_int(e.bytes.size()).is_equal(0)
