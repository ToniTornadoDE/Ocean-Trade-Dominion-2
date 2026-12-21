## Test-Messung Story 009 AC-2: Scan der GDScript-Dateien unter `src/systeme/messung/` (GDD `test-messung.md` Regel 1;
## ADR-0005 §7 Zeile Test-Messung, ADR-0008 §4). Kommentare und Zeichenketten zählen nicht. Verboten sind jeder Bezug auf
## `KommandoPort` und die Sendewege des Kerns sowie jeder Log-, Journal- oder Zustandsschreiber; `log_lesen` ist erlaubt
## und zählt als Lesen.
extends GdUnitTestSuite

const ORDNER: String = "res://src/systeme/messung"
## Schreib- und Sendewege des Kerns (Teilwörter in Bezeichnern, Groß- und Kleinschreibung egal).
const VERBOTEN: String = "(?i)\\b\\w*(KommandoPort|kommando_senden|KommandoDienst|zwischenstand_ablauf|journal|" \
		+ "AbschnittSchreiber|abschnitte_schreiben|log_anhaengen|log_schreiben|zustand_setzen|stand_uebernehmen|" \
		+ "modul_registrieren)\\w*\\b"
const KERN: String = "\\bKern\\b"
const LESEN: String = "\\blog_lesen\\b"


func _code(zeile: String) -> String:
	var r: RegEx = RegEx.create_from_string("\"([^\"\\\\]|\\\\.)*\"")
	var ohne: String = r.sub(zeile, "\"\"", true)
	var stelle: int = ohne.find("#")
	return ohne if stelle < 0 else ohne.substr(0, stelle)


func _treffer(muster: String, texte: Dictionary) -> Array[String]:
	var r: RegEx = RegEx.create_from_string(muster)
	var aus: Array[String] = []
	for datei: String in texte:
		var nr: int = 0
		for zeile: String in (texte[datei] as String).split("\n"):
			nr += 1
			for m: RegExMatch in r.search_all(_code(zeile)):
				aus.append("%s:%d:%s" % [datei.get_file(), nr, m.get_string()])
	return aus


func _texte() -> Dictionary:
	var texte: Dictionary = {}
	for datei: String in DirAccess.get_files_at(ORDNER):
		if datei.ends_with(".gd"):
			texte[ORDNER.path_join(datei)] = FileAccess.get_file_as_string(ORDNER.path_join(datei))
	return texte


func test_ac2_messung_ruft_keinen_kommandoport_und_keinen_schreiber_des_kerns() -> void:
	var texte: Dictionary = _texte()

	assert_int(texte.size()).is_greater_equal(6)
	assert_array(_treffer(VERBOTEN, texte)).is_empty()
	assert_array(_treffer(KERN, texte)).is_empty()


func test_ac2_log_lesen_ist_erlaubt_und_zaehlt_als_lesen() -> void:
	assert_int(_treffer(LESEN, _texte()).size()).is_greater_equal(1)


func test_ac2_gegenprobe_der_scan_schlaegt_an() -> void:
	var texte: Dictionary = {"x.gd": "var k: KommandoPort\nfunc f(kern) -> void:\n\tkern.kommando_senden(k) # kommando_senden\n" \
			+ "\tvar s := \"journal\"\n\tKern.new()\n\tspeicher.journal_anhaengen(1)\n"}

	assert_array(_treffer(VERBOTEN, texte)).is_equal(["x.gd:1:KommandoPort", "x.gd:3:kommando_senden",
			"x.gd:6:journal_anhaengen"])
	assert_array(_treffer(KERN, texte)).is_equal(["x.gd:5:Kern"])
