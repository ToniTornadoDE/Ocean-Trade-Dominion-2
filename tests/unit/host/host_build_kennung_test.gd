## Prüft das Kennungs-Werkzeug `tools/build/build_kennung.sh` (Host-Story 003, TR-messung-009):
## die Kennung hat höchstens 32 Byte (UTF-8), ist bei gleichem Stand und gleichem Datum gleich,
## der Export bricht bei unbekanntem Preset ab, und der Einstellungsschlüssel steht fest, den
## Story 005 liest. Der Exportlauf selbst steht im Smoke-Bericht (Config/Data, ADVISORY).
extends GdUnitTestSuite

const SKRIPT: String = "res://tools/build/build_kennung.sh"
const MAX_BYTE: int = 32
const SCHLUESSEL: String = "linienwerk/build_kennung"


## Führt das Werkzeug aus und liefert Exit-Code und Ausgabe (stdout ohne Zeilenende).
func _lauf(argumente: Array[String], umgebung: String = "") -> Dictionary:
	var skript: String = ProjectSettings.globalize_path(SKRIPT)
	var befehl: String = "%s bash '%s' %s" % [umgebung, skript, " ".join(argumente)]
	var ausgabe: Array = []
	var code: int = OS.execute("bash", ["-c", befehl], ausgabe, true)
	var text: String = ""
	if not ausgabe.is_empty():
		text = str(ausgabe[0]).strip_edges()
	return {"code": code, "text": text}


func test_skript_vorhanden() -> void:
	assert_bool(FileAccess.file_exists(SKRIPT)).is_true()


func test_kennung_hoechstens_32_byte() -> void:
	var r: Dictionary = _lauf(["print"])
	assert_int(r["code"]).is_equal(0)
	var text: String = r["text"]
	assert_int(text.length()).is_greater(0)
	assert_int(text.to_utf8_buffer().size()).is_less_equal(MAX_BYTE)


func test_kennung_hat_form_hash_und_datum() -> void:
	var r: Dictionary = _lauf(["print"], "SOURCE_DATE_EPOCH=0")
	assert_int(r["code"]).is_equal(0)
	var regex: RegEx = RegEx.create_from_string("^[0-9a-f]{7}-19700101$")
	assert_object(regex.search(r["text"])).is_not_null()


func test_kennung_ist_reproduzierbar() -> void:
	var a: Dictionary = _lauf(["print"], "SOURCE_DATE_EPOCH=86400")
	var b: Dictionary = _lauf(["print"], "SOURCE_DATE_EPOCH=86400")
	assert_str(a["text"]).is_equal(b["text"])
	assert_str(a["text"]).ends_with("-19700102")


func test_schluessel_steht_fest() -> void:
	var r: Dictionary = _lauf(["key"])
	assert_int(r["code"]).is_equal(0)
	assert_str(r["text"]).is_equal(SCHLUESSEL)


func test_export_unbekanntes_preset_bricht_ab() -> void:
	var r: Dictionary = _lauf(["export", "GibtEsNicht", "/nonexistent-ausgabe"])
	assert_int(r["code"]).is_not_equal(0)


func test_export_ohne_argumente_bricht_ab() -> void:
	var r: Dictionary = _lauf(["export"])
	assert_int(r["code"]).is_not_equal(0)
