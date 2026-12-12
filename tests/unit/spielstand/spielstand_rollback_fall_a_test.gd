## Prüft die reine Logik von Fall A des Abbruchtests (Spielstand-Story 002, ADR-0002,
## Klausel "WebKit-Rollback-Test"): Startparameter, Bewertung eines Versuchs,
## Protokollzeile und Auswertung eines ganzen Laufs. Der IndexedDB-Teil (Abbruch,
## 50 Versuche in Safari) läuft nur im Browser und ist hier nicht prüfbar
## (Nachweis: production/qa/evidence/spielstand-webkit-rollback-fall-a.md).
extends GdUnitTestSuite

const Block := preload("res://tests/web/rollback_block.gd")


func _alt() -> PackedByteArray:
	return Block.baue_block(256, 1)


func _zeile(nr: int, bestanden: bool, lauf: String = "L1") -> Dictionary:
	return {"art": "fall_a", "lauf": lauf, "nr": nr, "bestanden": bestanden}


# --- Startparameter -------------------------------------------------------

func test_fall_a_parameter_standardmaessig_50_versuche() -> void:
	# Act
	var p: Dictionary = Block.fall_parameter("?szene=rollback&fall=a")

	# Assert
	assert_str(p["fall"]).is_equal("a")
	assert_int(p["versuche"]).is_equal(Block.VERSUCHE_STANDARD)
	assert_int(Block.VERSUCHE_STANDARD).is_equal(50)


func test_fall_a_parameter_versuchszahl_ist_einstellbar_und_begrenzt() -> void:
	assert_int(Block.fall_parameter("?fall=a&versuche=3")["versuche"]).is_equal(3)
	assert_int(Block.fall_parameter("?fall=a&versuche=0")["versuche"]).is_equal(Block.VERSUCHE_STANDARD)
	assert_int(Block.fall_parameter("?fall=a&versuche=abc")["versuche"]).is_equal(Block.VERSUCHE_STANDARD)
	assert_int(Block.fall_parameter("?fall=a&versuche=99999")["versuche"]).is_equal(Block.VERSUCHE_MAX)


func test_ohne_fall_parameter_kein_fall() -> void:
	assert_str(Block.fall_parameter("?szene=rollback")["fall"]).is_equal("")
	assert_str(Block.fall_parameter("")["fall"]).is_equal("")
	assert_str(Block.fall_parameter("?fall=b")["fall"]).is_equal("")


# --- Wächter ----------------------------------------------------------------

func test_waechter_als_ganzzahl_glaettet_float_und_meldet_fehlend() -> void:
	assert_int(Block.waechter_als_ganzzahl(1.0)).is_equal(1)
	assert_int(Block.waechter_als_ganzzahl(1)).is_equal(1)
	assert_int(Block.waechter_als_ganzzahl(null)).is_equal(Block.WAECHTER_FEHLT)


# --- Bewertung eines Versuchs ----------------------------------------------

func test_versuch_mit_altem_block_und_gleichem_waechter_besteht() -> void:
	# Arrange
	var alt: PackedByteArray = _alt()

	# Act
	var e: Dictionary = Block.bewerte_fall_a(alt, alt.duplicate(), 1, 1.0, true)

	# Assert
	assert_bool(e["bestanden"]).is_true()
	assert_str(e["befund"]).is_equal("")


func test_veraenderter_block_ist_befund() -> void:
	# Arrange — ein Bit weicht ab.
	var alt: PackedByteArray = _alt()
	var gelesen: PackedByteArray = alt.duplicate()
	gelesen[100] = gelesen[100] ^ 1

	# Act
	var e: Dictionary = Block.bewerte_fall_a(alt, gelesen, 1, 1, true)

	# Assert
	assert_bool(e["bestanden"]).is_false()
	assert_bool(e["alt_bytegleich"]).is_false()
	assert_str(e["befund"]).contains("Block")


func test_neuer_block_statt_alter_ist_befund() -> void:
	var alt: PackedByteArray = _alt()
	var neu: PackedByteArray = Block.baue_block(256, 2)

	var e: Dictionary = Block.bewerte_fall_a(alt, neu, 1, 1, true)

	assert_bool(e["bestanden"]).is_false()


func test_veraenderter_oder_fehlender_waechter_ist_befund() -> void:
	var alt: PackedByteArray = _alt()

	var geaendert: Dictionary = Block.bewerte_fall_a(alt, alt, 1, 2, true)
	var fehlt: Dictionary = Block.bewerte_fall_a(alt, alt, 1, null, true)

	assert_bool(geaendert["bestanden"]).is_false()
	assert_bool(geaendert["waechter_unveraendert"]).is_false()
	assert_bool(fehlt["bestanden"]).is_false()


func test_transaktion_die_nicht_abbrach_ist_kein_bestehen() -> void:
	# Arrange — der Block ist alt, aber der Abbruch kam nie an: der Versuch prüft nichts.
	var alt: PackedByteArray = _alt()

	# Act
	var e: Dictionary = Block.bewerte_fall_a(alt, alt, 1, 1, false)

	# Assert
	assert_bool(e["bestanden"]).is_false()
	assert_str(e["befund"]).contains("Abbruch")


func test_leerer_platz_a_ist_befund() -> void:
	var e: Dictionary = Block.bewerte_fall_a(_alt(), PackedByteArray(), 1, 1, true)

	assert_bool(e["bestanden"]).is_false()


# --- Protokollzeile --------------------------------------------------------

func test_protokollzeile_fall_a_traegt_lauf_nummer_zaehler_und_ergebnis() -> void:
	# Arrange
	var alt: PackedByteArray = _alt()
	var e: Dictionary = Block.bewerte_fall_a(alt, alt, 1, 1, true)

	# Act
	var z: Dictionary = Block.protokollzeile_fall_a("L7", 3, 12, e, "UA")

	# Assert
	assert_str(z["versuch"]).is_equal("falla-L7-03")
	assert_str(z["art"]).is_equal("fall_a")
	assert_str(z["lauf"]).is_equal("L7")
	assert_int(z["nr"]).is_equal(3)
	assert_int(z["zaehler"]).is_equal(12)
	assert_bool(z["bestanden"]).is_true()
	assert_str(z["user_agent"]).is_equal("UA")


func test_versuchskennung_enthaelt_nur_erlaubte_zeichen() -> void:
	var regex: RegEx = RegEx.create_from_string("^[A-Za-z0-9_-]{1,80}$")
	assert_object(regex.search(Block.versuchskennung_fall_a("1765500000", 50))).is_not_null()


# --- Auswertung ------------------------------------------------------------

func test_auswertung_50_von_50_ist_bestanden() -> void:
	# Arrange
	var zeilen: Array = []
	for nr: int in range(1, 51):
		zeilen.append(_zeile(nr, true))

	# Act
	var a: Dictionary = Block.werte_fall_a_aus(zeilen, "L1", 50)

	# Assert
	assert_str(a["urteil"]).is_equal("BESTANDEN")
	assert_int(a["bestanden"]).is_equal(50)


func test_auswertung_ein_befund_gewinnt_vor_luecken() -> void:
	var zeilen: Array = [_zeile(1, true), _zeile(2, false)]

	var a: Dictionary = Block.werte_fall_a_aus(zeilen, "L1", 50)

	assert_str(a["urteil"]).is_equal("BEFUND")
	assert_int(a["befunde"]).is_equal(1)


func test_auswertung_meldet_fehlende_versuche_als_unvollstaendig() -> void:
	# Arrange — 1, 2 und 4 liegen vor, 3 fehlt, bei Soll 4.
	var zeilen: Array = [_zeile(1, true), _zeile(2, true), _zeile(4, true)]

	var a: Dictionary = Block.werte_fall_a_aus(zeilen, "L1", 4)

	assert_str(a["urteil"]).is_equal("UNVOLLSTAENDIG")
	assert_array(a["fehlend"]).contains_exactly([3])


func test_auswertung_ignoriert_andere_laeufe_und_andere_arten() -> void:
	var zeilen: Array = [_zeile(1, true), _zeile(1, false, "L2"), {"art": "aufbau", "lauf": "L1", "nr": 2}]

	var a: Dictionary = Block.werte_fall_a_aus(zeilen, "L1", 1)

	assert_str(a["urteil"]).is_equal("BESTANDEN")


func test_auswertung_doppelte_nummer_zaehlt_einmal() -> void:
	var zeilen: Array = [_zeile(1, true), _zeile(1, true)]

	var a: Dictionary = Block.werte_fall_a_aus(zeilen, "L1", 1)

	assert_int(a["bestanden"]).is_equal(1)
