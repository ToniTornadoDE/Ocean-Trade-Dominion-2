## Prüft die echten Dateien der Story identitaet/003 (AC-1 bis AC-3): `hausfarben.json`, die Schlüsselliste in
## `regeldaten.json`, `name_max` in den Stellschrauben und der Abgleich im Lader. Liest Dateien, darum Integrationstest.
extends GdUnitTestSuite

const HAUSFARBEN_PFAD: String = "res://assets/data/darstellung/hausfarben.json"
const REGELDATEN_PFAD: String = "res://assets/data/regeldaten/regeldaten.json"
const VORGABEN_PFAD: String = "res://assets/data/stellschrauben/vorgaben.json"
const AKTIV_PFAD: String = "res://assets/data/stellschrauben/stellschrauben.json"
## Schlüssel in der Reihenfolge der Regeldaten und Hex-Werte der Art Bible (Hausfarben-Palette).
const SCHLUESSEL: Array[String] = ["minze", "blattgruen", "himmel", "kornblume", "violett", "orchidee", "rose"]
const HEX: Dictionary = {
	"minze": "#40D0B0", "blattgruen": "#5CC86C", "himmel": "#58B0F0", "kornblume": "#8894FC",
	"violett": "#B884F0", "orchidee": "#E87CD0", "rose": "#F09CC8",
}


func _text(pfad: String) -> String:
	return FileAccess.get_file_as_string(pfad)


func _vorgaben_mit(name_max: String) -> String:
	var d: Dictionary = JSON.parse_string(_text(VORGABEN_PFAD)) as Dictionary
	d["name_max"] = name_max
	return JSON.stringify(d)


# AC-1
func test_hausfarben_json_traegt_die_sieben_schluessel_mit_den_hex_werten_der_art_bible() -> void:
	var protokoll: Array[Verstoss] = []

	var leser: HausfarbenLeser = HausfarbenLeser.aus_text(_text(HAUSFARBEN_PFAD), protokoll)

	assert_array(protokoll).is_empty()
	for schluessel: String in SCHLUESSEL:
		assert_str(leser.hex(StringName(schluessel))).is_equal(HEX[schluessel])
	var roh: Dictionary = (JSON.parse_string(_text(HAUSFARBEN_PFAD)) as Dictionary)["hausfarben"]
	assert_int(roh.size()).is_equal(7)


# AC-2: echte Regeldaten und Abgleich mit der echten Datei
func test_echte_regeldaten_tragen_die_schluesselliste_und_jeder_schluessel_hat_einen_eintrag() -> void:
	var befund: LadeBefund = RegeldatenLader.new().laden(_text(REGELDATEN_PFAD), _text(VORGABEN_PFAD), _text(AKTIV_PFAD), "",
			_text(HAUSFARBEN_PFAD))

	assert_bool(befund.ist_gueltig()).is_true()
	assert_array(befund.identitaet_regeldaten.hausfarben).is_equal(SCHLUESSEL)
	assert_array(befund.protokoll).is_empty()


# AC-2: ein entfernter Schlüssel in der echten Datei ergibt den Protokolleintrag
func test_entfernter_schluessel_in_der_echten_datei_ergibt_einen_protokolleintrag() -> void:
	var d: Dictionary = JSON.parse_string(_text(HAUSFARBEN_PFAD)) as Dictionary
	(d["hausfarben"] as Dictionary).erase("kornblume")

	var befund: LadeBefund = RegeldatenLader.new().laden(_text(REGELDATEN_PFAD), _text(VORGABEN_PFAD), _text(AKTIV_PFAD), "",
			JSON.stringify(d))

	assert_bool(befund.ist_gueltig()).is_true()
	assert_int(befund.protokoll.size()).is_equal(1)
	assert_str(befund.protokoll[0].kennung).is_equal("kornblume")


# AC-3
func test_name_max_steht_mit_24_in_vorgaben_und_stellschrauben() -> void:
	for pfad: String in [VORGABEN_PFAD, AKTIV_PFAD]:
		var d: Dictionary = JSON.parse_string(_text(pfad)) as Dictionary
		assert_str(str(d.get("name_max"))).is_equal("24")


func test_lader_liefert_name_max_24_aus_den_echten_dateien() -> void:
	var befund: LadeBefund = RegeldatenLader.new().laden(_text(REGELDATEN_PFAD), _text(VORGABEN_PFAD), _text(AKTIV_PFAD), "")

	assert_bool(befund.ist_gueltig()).is_true()
	assert_int(befund.identitaet_stellschrauben.name_max).is_equal(24)


# Rot-Probe der Story: `name_max` 15 in den echten Vorgaben bricht den Start (Stufe 4)
func test_name_max_15_in_den_echten_vorgaben_ist_ein_ladefehler() -> void:
	var befund: LadeBefund = RegeldatenLader.new().laden(_text(REGELDATEN_PFAD), _vorgaben_mit("15"), _text(AKTIV_PFAD), "")

	assert_int(befund.verstoss_a.stufe).is_equal(4)
	assert_str(String(befund.verstoss_a.feld)).is_equal("name_max")
