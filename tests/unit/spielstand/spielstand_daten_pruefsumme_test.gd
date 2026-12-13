## Prüft die Datenprüfsumme (Spielstand AC-05, AC-06; ADR-0002 §7). Referenzwerte stehen in
## `pruefsumme_ref.txt`, gerechnet von einer unabhängigen Python-Implementierung.
extends GdUnitTestSuite

const REF_PFAD: String = "res://tests/fixtures/spielstand/pruefsumme_ref.txt"


## Liest `pruefsumme_ref.txt`: Name auf Wert.
func _referenz() -> Dictionary:
	var werte: Dictionary = {}
	for zeile: String in FileAccess.get_file_as_string(REF_PFAD).split("\n", false):
		if zeile.begins_with("#"):
			continue
		var teile: PackedStringArray = zeile.split(" ", false)
		werte[teile[0]] = teile[2].to_int()
	return werte


func _bytes(hex: String) -> PackedByteArray:
	return PackedByteArray() if hex == "" else hex.hex_decode()


func _golden() -> PackedByteArray:
	return FileAccess.get_file_as_bytes(StFixture.GOLDEN_PFAD)


# AC-06: Beispiel aus dem GDD

func test_fuenf_bytes_ergeben_woerter_5_0_1_255() -> void:
	# Act
	var w: PackedInt64Array = DatenPruefsumme.woerter(_bytes("01000000ff"))
	# Assert
	assert_array(w).is_equal([5, 0, 1, 255])


func test_h1_nach_dem_ersten_wort_ist_1000008() -> void:
	# Arrange
	var w: PackedInt64Array = DatenPruefsumme.woerter(_bytes("01000000ff"))
	# Act
	var h1_erste: int = Pruefsumme.h1(PackedInt64Array([w[0]]))
	# Assert
	assert_int(h1_erste).is_equal(1000008)


func test_fuenf_bytes_gleichen_dem_referenzwert() -> void:
	assert_int(DatenPruefsumme.ueber_bytes(_bytes("01000000ff"))).is_equal(_referenz()["fuenf"])


func test_vier_und_fuenf_bytes_mit_nullbyte_unterscheiden_sich() -> void:
	# Act
	var vier: int = DatenPruefsumme.ueber_bytes(_bytes("01000000"))
	var fuenf: int = DatenPruefsumme.ueber_bytes(_bytes("0100000000"))
	# Assert
	assert_int(vier).is_not_equal(fuenf)
	assert_int(vier).is_equal(_referenz()["vier"])
	assert_int(fuenf).is_equal(_referenz()["fuenf_null"])


func test_leerer_block_gleicht_referenz_fuer_woerter_0_0() -> void:
	# Arrange
	var erwartet: int = Pruefsumme.ueber_woerter(PackedInt64Array([0, 0]))
	# Act
	var wert: int = DatenPruefsumme.ueber_bytes(PackedByteArray())
	# Assert
	assert_int(wert).is_equal(erwartet)
	assert_int(wert).is_equal(_referenz()["leer"])


func test_ergebnis_liegt_unter_2_hoch_62() -> void:
	assert_int(DatenPruefsumme.fuer_platz(_golden())).is_between(0, (1 << 62) - 1)


# AC-06: platz_st.bin

func test_golden_traegt_die_referenzsumme_im_kopf() -> void:
	# Arrange
	var golden: PackedByteArray = _golden()
	# Act
	var im_kopf: int = golden.decode_s64(PlatzFormat.OFFSET_PRUEFSUMME)
	# Assert
	assert_int(im_kopf).is_equal(_referenz()["platz_st"])
	assert_int(DatenPruefsumme.fuer_platz(golden)).is_equal(im_kopf)


func test_jede_byteaenderung_des_golden_aendert_den_wert() -> void:
	# Arrange
	var golden: PackedByteArray = _golden()
	var basis: int = DatenPruefsumme.fuer_platz(golden)
	var gleich: Array[int] = []
	# Act
	for i: int in golden.size():
		if i >= PlatzFormat.OFFSET_PRUEFSUMME and i < PlatzFormat.OFFSET_PRUEFSUMME + DatenPruefsumme.FELD_BYTES:
			continue
		var kopie: PackedByteArray = golden.duplicate()
		kopie[i] = kopie[i] ^ 0x01
		if DatenPruefsumme.fuer_platz(kopie) == basis:
			gleich.append(i)
	# Assert
	assert_array(gleich).is_empty()


func test_gefuelltes_pruefsummenfeld_aendert_den_wert_nicht() -> void:
	# Arrange
	var golden: PackedByteArray = _golden()
	var basis: int = DatenPruefsumme.fuer_platz(golden)
	# Act
	for i: int in DatenPruefsumme.FELD_BYTES:
		var kopie: PackedByteArray = golden.duplicate()
		kopie[PlatzFormat.OFFSET_PRUEFSUMME + i] = 0xAB
		# Assert
		assert_int(DatenPruefsumme.fuer_platz(kopie)).is_equal(basis)


func test_platz_format_setzt_die_summe_beim_bauen() -> void:
	# Act
	var gebaut: PlatzFormat.Ergebnis = StFixture.bauen()
	# Assert
	assert_bool(gebaut.ok).is_true()
	assert_int(gebaut.bytes.decode_s64(PlatzFormat.OFFSET_PRUEFSUMME)).is_equal(_referenz()["platz_st"])


# AC-05: verwaltung und messung zählen zur Datenprüfsumme, nicht zur Prüfsumme des Simulationszustands

func _schreiber(schluessel: StringName, wert: int) -> AbschnittSchreiber:
	var s: AbschnittSchreiber = AbschnittSchreiber.new()
	s.schluessel = schluessel
	s.version = 1
	s.ganzzahl(wert)
	return s


## Baut Platz und Prüfsumme des Simulationszustands zu einem Stand von `kern`, `schiffe`,
## `verwaltung` und `messung`.
func _stand(verwaltung: int, messung: int) -> Array:
	var abschnitte: Dictionary = {
		"kern": PlatzFormat.Abschnitt.new(1, 12),
		"schiffe": PlatzFormat.Abschnitt.new(1, 7),
		"verwaltung": PlatzFormat.Abschnitt.new(1, verwaltung),
		"messung": PlatzFormat.Abschnitt.new(1, messung),
	}
	var platz: PlatzFormat.Ergebnis = PlatzFormat.bauen(StFixture.kopf(), abschnitte, StFixture.uhr())
	assert_bool(platz.ok).is_true()
	var schreiber: Array[AbschnittSchreiber] = [
		_schreiber(&"kern", 12), _schreiber(&"schiffe", 7),
		_schreiber(&"verwaltung", verwaltung), _schreiber(&"messung", messung),
	]
	var sim: Pruefsumme.Ergebnis = Pruefsumme.ueber_abschnitte(schreiber)
	assert_bool(sim.ok).is_true()
	return [DatenPruefsumme.fuer_platz(platz.bytes), sim.wert]


func test_verwaltung_aendert_nur_die_datenpruefsumme() -> void:
	# Arrange / Act
	var a: Array = _stand(1, 5)
	var b: Array = _stand(2, 5)
	# Assert
	assert_int(a[1]).is_equal(b[1])
	assert_int(a[0]).is_not_equal(b[0])


func test_messung_aendert_nur_die_datenpruefsumme() -> void:
	# Arrange / Act
	var a: Array = _stand(1, 5)
	var b: Array = _stand(1, 6)
	# Assert
	assert_int(a[1]).is_equal(b[1])
	assert_int(a[0]).is_not_equal(b[0])
