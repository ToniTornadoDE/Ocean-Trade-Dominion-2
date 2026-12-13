## Verifiziert Engine-Verhalten für die Datenschicht headless (Weltdaten Story 004, ADR-0004
## Engine Compatibility (1) und (2)). Wächter bei Engine-Upgrades: schlägt ein Test fehl,
## ist ADR-0004 neu zu bewerten (Befund melden, Lader nicht selbst ändern).
extends GdUnitTestSuite

const SHA_LEER: String = "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855"
const SHA_ABC: String = "ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad"
const SHA_1MIB_NULL: String = "30e14955ebf1352266dc2ff8067e68104607e750abb9d3b36582b8af909fcb58"


func _sha256(bytes: PackedByteArray) -> String:
	var ctx: HashingContext = HashingContext.new()
	assert_int(ctx.start(HashingContext.HASH_SHA256)).is_equal(OK)
	if not bytes.is_empty():
		ctx.update(bytes)
	return ctx.finish().hex_encode()


# AC 1
func test_json_string_bleibt_string_und_zahl_bleibt_zahl() -> void:
	var geparst: Variant = JSON.parse_string('{"d": "65", "e": 65}')
	assert_int(typeof(geparst)).is_equal(TYPE_DICTIONARY)
	var tabelle: Dictionary = geparst
	assert_int(typeof(tabelle["d"])).is_equal(TYPE_STRING)
	assert_str(tabelle["d"] as String).is_equal("65")
	var zahlentyp: int = typeof(tabelle["e"])
	assert_bool(zahlentyp == TYPE_FLOAT or zahlentyp == TYPE_INT).is_true()
	assert_int(zahlentyp).is_not_equal(TYPE_STRING)
	assert_int(typeof(tabelle["d"])).is_not_equal(zahlentyp)


# AC 2
func test_sha256_leere_bytefolge() -> void:
	assert_str(_sha256(PackedByteArray())).is_equal(SHA_LEER)


# AC 2
func test_sha256_abc() -> void:
	assert_str(_sha256("abc".to_ascii_buffer())).is_equal(SHA_ABC)


# AC 2
func test_sha256_eine_mebibyte_nullbytes() -> void:
	var bytes: PackedByteArray = PackedByteArray()
	bytes.resize(1048576)
	assert_str(_sha256(bytes)).is_equal(SHA_1MIB_NULL)


# AC 3
func test_abdruck_der_festen_eingabe_gleicht_der_referenz() -> void:
	var abdruck: String = Abdruck.rechnen(AbdruckReferenz.eingabe())
	assert_int(abdruck.length()).is_equal(64)
	assert_str(abdruck).is_equal(AbdruckReferenz.ABDRUCK)
