## Prüft Base64-Text und Dateiname des Exports (Spielstand AC-11, AC-27; ADR-0002 §13).
extends GdUnitTestSuite


func _block(n: int) -> PackedByteArray:
	var b: PackedByteArray = PackedByteArray()
	b.resize(n)
	for i: int in n:
		b[i] = (i * 7 + 3) % 256
	return b


func _soll_laenge(n: int) -> int:
	return 4 * ((n + 2) / 3)


func test_ac11_laengen_gleich_formel() -> void:
	var soll: Dictionary = {0: 0, 1: 4, 2: 4, 3: 4, 4: 8, 1000: 1336}
	for n: int in soll:
		var text: String = SpielstandExport.text_aus_block(_block(n))
		assert_int(text.length()).is_equal(soll[n])
		assert_int(text.length()).is_equal(_soll_laenge(n))
		assert_bool(text.contains("\n") or text.contains("\r")).is_false()


func test_ac11_n1000_endet_auf_gleichheitszeichen() -> void:
	assert_bool(SpielstandExport.text_aus_block(_block(1000)).ends_with("=")).is_true()


func test_ac11_rundweg_bytegleich() -> void:
	for n: int in [0, 1, 2, 3, 4, 1000]:
		var block: PackedByteArray = _block(n)
		var zurueck: PackedByteArray = SpielstandExport.block_aus_text(
				SpielstandExport.text_aus_block(block))
		assert_bool(zurueck == block).is_true()


func test_ac27_dateiname_und_rohname() -> void:
	# 2026-11-13 12:00:00 UTC
	var uhr: FakeUhr = FakeUhr.new(1794571200)
	assert_str(SpielstandExport.dateiname(uhr, 0)).is_equal("linienwerk-2026-11-13.lws")
	assert_str(SpielstandExport.dateiname(uhr, 0, true)).is_equal("linienwerk-roh-2026-11-13.lws")


func test_ac27_versatz_verschiebt_das_datum() -> void:
	# 2026-11-13 23:30:00 UTC: +2 h ergibt den 14., -5 h bleibt der 13.
	var uhr: FakeUhr = FakeUhr.new(1794571200 + 41400)
	assert_str(SpielstandExport.dateiname(uhr, 7200)).is_equal("linienwerk-2026-11-14.lws")
	assert_str(SpielstandExport.dateiname(uhr, -18000)).is_equal("linienwerk-2026-11-13.lws")
	# 2026-11-13 01:00 UTC mit -2 h: der 12.
	uhr.setzen(1794571200 - 39600)
	assert_str(SpielstandExport.dateiname(uhr, -7200)).is_equal("linienwerk-2026-11-12.lws")


func test_dateiname_schaltjahr_und_epoche() -> void:
	var uhr: FakeUhr = FakeUhr.new(0)
	assert_str(SpielstandExport.dateiname(uhr, 0)).is_equal("linienwerk-1970-01-01.lws")
	uhr.setzen(1709164800) # 2024-02-29
	assert_str(SpielstandExport.dateiname(uhr, 0)).is_equal("linienwerk-2024-02-29.lws")
	uhr.setzen(1709251200) # 2024-03-01
	assert_str(SpielstandExport.dateiname(uhr, 0)).is_equal("linienwerk-2024-03-01.lws")
	uhr.setzen(-1)
	assert_str(SpielstandExport.dateiname(uhr, 0)).is_equal("linienwerk-1969-12-31.lws")


func test_ac27_text_dekodiert_zur_selben_datei() -> void:
	var export: SpielstandExport = SpielstandExport.new()
	var datei: PackedByteArray = export.exportieren()
	var text: String = SpielstandExport.text_aus_block(datei)
	assert_bool(SpielstandExport.block_aus_text(text) == datei).is_true()
	assert_int(text.length()).is_equal(_soll_laenge(datei.size()))
