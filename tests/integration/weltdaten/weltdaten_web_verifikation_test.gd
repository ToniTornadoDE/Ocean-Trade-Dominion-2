## Headless-Teil der Web-Verifikation (Weltdaten Story 005, ADR-0004 Engine Compatibility (2)
## und (3)). Die Prüfszene `tests/web/weltdaten_verifikation.tscn` misst im Browser mit
## demselben Codepfad (`messen()`); dieser Test sichert ihn headless ab. Den Browserlauf
## belegt `production/qa/evidence/weltdaten-web-verifikation.md`.
extends GdUnitTestSuite

const Verifikation: GDScript = preload("res://tests/web/weltdaten_verifikation.gd")
const Testgeruest: GDScript = preload("res://tests/web/testgeruest_web.gd")


# AC 1: der gemessene Abdruck ist der headless-Referenzwert aus Story 004.
func test_messen_liefert_den_referenzabdruck() -> void:
	var messung: Dictionary = Verifikation.messen()
	assert_str(messung["abdruck"] as String).is_equal(AbdruckReferenz.ABDRUCK)
	assert_str(messung["referenz"] as String).is_equal(AbdruckReferenz.ABDRUCK)
	assert_bool(messung["abdruck_gleich"] as bool).is_true()


# AC 2: Größe und SHA-256 der Beispieldatei kommen aus ihren Bytes, ohne Import-Umwandlung.
func test_messen_liefert_groesse_und_hash_der_beispieldatei() -> void:
	var bytes: PackedByteArray = FileAccess.get_file_as_bytes(Verifikation.BEISPIELDATEI)
	assert_bool(bytes.is_empty()).is_false()
	var messung: Dictionary = Verifikation.messen()
	assert_bool(messung["datei_lesbar"] as bool).is_true()
	assert_int(messung["groesse"] as int).is_equal(bytes.size())
	assert_str(messung["sha256"] as String).is_equal(Verifikation.sha256(bytes))
	assert_bool(messung["import_datei"] as bool).is_false()


# AC 2: neben der JSON liegt keine `.import`-Datei, sie wird also nicht umgewandelt.
func test_beispieldatei_hat_keine_import_datei() -> void:
	assert_bool(FileAccess.file_exists(Verifikation.BEISPIELDATEI)).is_true()
	assert_bool(FileAccess.file_exists(Verifikation.BEISPIELDATEI + ".import")).is_false()


# AC 2: Prüfsumme des Verfahrens stimmt (Testvektor "abc", wie Story 004).
func test_sha256_testvektor_abc() -> void:
	assert_str(Verifikation.sha256("abc".to_ascii_buffer())) \
			.is_equal("ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad")


# AC 3: die Konsolenzeilen tragen beide Vergleichswerte und das Urteil.
func test_zeilen_tragen_beide_vergleichswerte() -> void:
	var messung: Dictionary = Verifikation.messen()
	var zeilen: PackedStringArray = Verifikation.zeilen(messung)
	var text: String = "\n".join(zeilen)
	assert_str(text).contains("abdruck=%s" % AbdruckReferenz.ABDRUCK)
	assert_str(text).contains("referenz=%s" % AbdruckReferenz.ABDRUCK)
	assert_str(text).contains("sha256=%s" % (messung["sha256"] as String))
	assert_str(text).contains("import_datei=false")
	assert_str(zeilen[zeilen.size() - 1]).is_equal("WELTDATEN_WEB: ENDE urteil=BESTANDEN")


# AC 3: ein abweichender Abdruck führt zum Urteil BEFUND.
func test_abweichender_abdruck_ergibt_befund() -> void:
	var messung: Dictionary = Verifikation.messen()
	messung["abdruck"] = "0".repeat(64)
	messung["abdruck_gleich"] = false
	var zeilen: PackedStringArray = Verifikation.zeilen(messung)
	assert_str(zeilen[zeilen.size() - 1]).is_equal("WELTDATEN_WEB: ENDE urteil=BEFUND")


# AC 1: die Weiche des Testgerüsts führt `?szene=weltdaten` zur Prüfszene.
func test_weiche_fuehrt_zur_pruefszene() -> void:
	assert_str(Testgeruest.waehle_szene("?szene=weltdaten")) \
			.is_equal("res://tests/web/weltdaten_verifikation.tscn")
	assert_str(Testgeruest.waehle_szene("")).is_equal("")
