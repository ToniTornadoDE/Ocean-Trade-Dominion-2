## Prüft die reine Logik des Prüftests Brücke A (Spielstand-Story 023, ADR-0002 §5):
## Prüfblock, Bewertung einer Runde, Startparameter, Szenenweiche, Protokollzeile,
## Urteil je Weg und Entscheid Puffer/Base64. Der Rundweg über JavaScript und IndexedDB
## läuft nur im Browser (Nachweis: production/qa/evidence/spielstand-pruefbruecke-puffer.md).
extends GdUnitTestSuite

const Pruef := preload("res://tests/web/pruefbruecke_puffer.gd")
const WebEinstieg := preload("res://tests/web/testgeruest_web.gd")


func _zeile(weg: String, runden: int = 100, abweichungen: int = 0, lauf: String = "L1") -> Dictionary:
	return {"art": "bruecke_puffer", "lauf": lauf, "weg": weg, "runden": runden, "abweichungen": abweichungen}


func test_block_traegt_beide_int64_grenzwerte_und_die_rundennummer() -> void:
	# Arrange / Act
	var block: PackedByteArray = Pruef.baue_block(7)

	# Assert
	assert_int(block.size()).is_equal(24)
	assert_int(block.decode_s64(0)).is_equal(4611686018427387905)
	assert_int(block.decode_s64(8)).is_equal(9223372036854775807)
	assert_int(block.decode_s64(16)).is_equal(7)
	assert_int(block[0]).is_equal(1)
	assert_int(block[14]).is_equal(0xFF)


func test_runde_mit_gleichem_block_besteht() -> void:
	# Arrange
	var block: PackedByteArray = Pruef.baue_block(3)

	# Act
	var ergebnis: Dictionary = Pruef.bewerte_runde(block, block.duplicate())

	# Assert
	assert_bool(ergebnis["bestanden"]).is_true()
	assert_str(ergebnis["befund"]).is_empty()


func test_runde_mit_einem_geaenderten_byte_nennt_die_stelle() -> void:
	# Arrange — ein int64 über eine JS-Number gerundet würde sich im unteren Byte ändern.
	var block: PackedByteArray = Pruef.baue_block(3)
	var gelesen: PackedByteArray = block.duplicate()
	gelesen[0] = 0

	# Act
	var ergebnis: Dictionary = Pruef.bewerte_runde(block, gelesen)

	# Assert
	assert_bool(ergebnis["bestanden"]).is_false()
	assert_str(ergebnis["befund"]).contains("Byte 0")


func test_runde_mit_leerer_oder_kurzer_antwort_ist_ein_befund() -> void:
	# Arrange
	var block: PackedByteArray = Pruef.baue_block(3)

	# Act / Assert
	assert_bool(Pruef.bewerte_runde(block, PackedByteArray())["bestanden"]).is_false()
	assert_str(Pruef.bewerte_runde(block, block.slice(0, 16))["befund"]).contains("Länge 16")


func test_runde_mit_anderer_rundennummer_besteht_nicht() -> void:
	# Arrange — veralteter Wert aus der Vorrunde darf nicht als Treffer gelten.
	var neu: PackedByteArray = Pruef.baue_block(5)
	var alt: PackedByteArray = Pruef.baue_block(4)

	# Act / Assert
	assert_bool(Pruef.bewerte_runde(neu, alt)["bestanden"]).is_false()


func test_puffer_typ_erkennt_nur_arraybuffer_und_uint8array() -> void:
	assert_bool(Pruef.ist_puffer_typ("ArrayBuffer")).is_true()
	assert_bool(Pruef.ist_puffer_typ("Uint8Array")).is_true()
	assert_bool(Pruef.ist_puffer_typ("undefined")).is_false()
	assert_bool(Pruef.ist_puffer_typ("Base64")).is_false()
	assert_bool(Pruef.ist_puffer_typ("Objekt:[object Object]")).is_false()


func test_parameter_runden_hat_standard_grenzen_und_ignoriert_unsinn() -> void:
	assert_int(Pruef.parameter("?szene=puffer")["runden"]).is_equal(100)
	assert_int(Pruef.parameter("?szene=puffer&runden=5")["runden"]).is_equal(5)
	assert_int(Pruef.parameter("?runden=99999")["runden"]).is_equal(1000)
	assert_int(Pruef.parameter("?runden=0")["runden"]).is_equal(100)
	assert_int(Pruef.parameter("?runden=abc")["runden"]).is_equal(100)


func test_weiche_waehlt_die_puffer_szene_und_laesst_rollback_unberuehrt() -> void:
	assert_str(WebEinstieg.waehle_szene("?szene=puffer")).is_equal("res://tests/web/pruefbruecke_puffer.tscn")
	assert_str(WebEinstieg.waehle_szene("?x=1&szene=puffer&runden=3")).is_equal("res://tests/web/pruefbruecke_puffer.tscn")
	assert_str(WebEinstieg.waehle_szene("?szene=pufferx")).is_equal("")
	assert_str(WebEinstieg.waehle_szene("?szene=rollback")).is_equal("res://tests/web/testgeruest_rollback.tscn")
	assert_bool(ResourceLoader.exists("res://tests/web/pruefbruecke_puffer.tscn")).is_true()


func test_protokollzeile_traegt_weg_zaehler_und_eine_gueltige_versuchskennung() -> void:
	# Arrange
	var ergebnis: Dictionary = {"runden": 100, "abweichungen": 0, "befund": "", "empfangen": "ArrayBuffer"}

	# Act
	var zeile: Dictionary = Pruef.protokollzeile("1765", "puffer", 12, 100, ergebnis, "UA")

	# Assert
	assert_str(zeile["versuch"]).is_equal("puffer-1765-puffer")
	assert_str(zeile["art"]).is_equal("bruecke_puffer")
	assert_int(zeile["zaehler"]).is_equal(12)
	assert_int(zeile["runden"]).is_equal(100)
	assert_str(zeile["empfangen"]).is_equal("ArrayBuffer")
	var muster: RegEx = RegEx.create_from_string("^[A-Za-z0-9_-]{1,80}$")
	assert_object(muster.search(zeile["versuch"])).is_not_null()


func test_urteil_je_weg_bestanden_befund_und_unvollstaendig() -> void:
	assert_str(Pruef.werte_weg_aus([_zeile("puffer")], "L1", "puffer", 100)).is_equal("BESTANDEN")
	assert_str(Pruef.werte_weg_aus([_zeile("puffer", 100, 1)], "L1", "puffer", 100)).is_equal("BEFUND")
	assert_str(Pruef.werte_weg_aus([_zeile("puffer", 60)], "L1", "puffer", 100)).is_equal("UNVOLLSTAENDIG")
	assert_str(Pruef.werte_weg_aus([_zeile("base64")], "L1", "puffer", 100)).is_equal("UNVOLLSTAENDIG")
	assert_str(Pruef.werte_weg_aus([_zeile("puffer")], "L2", "puffer", 100)).is_equal("UNVOLLSTAENDIG")


func test_entscheid_nimmt_puffer_nur_wenn_er_auf_allen_geraeten_besteht() -> void:
	var ok: Array = ["BESTANDEN", "BESTANDEN"]
	var schlecht: Array = ["BESTANDEN", "BEFUND"]
	assert_str(Pruef.entscheide_weg(ok, ok)).is_equal("puffer")
	assert_str(Pruef.entscheide_weg(schlecht, ok)).is_equal("base64")
	assert_str(Pruef.entscheide_weg(schlecht, schlecht)).is_equal("keiner")
	assert_str(Pruef.entscheide_weg([], [])).is_equal("keiner")
