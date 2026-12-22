## Zeichenvorrat der Schrift: Der Web-Bau hat keine Systemschrift als Ersatz. Ein Zeichen, das die eingebaute Schrift
## nicht kennt, erscheint dort als Kästchen (Befund im Tipplauf vom 2026-12-22, „→“ in der Schiffszahl).
extends GdUnitTestSuite

const ORDNER: String = "res://assets/data/darstellung"
## Erstes druckbares Zeichen; darunter liegen Zeilenumbruch und Tabulator.
const ERSTES_DRUCKBARES: int = 0x20


func test_schrift_kennt_jedes_zeichen_der_darstellungstexte() -> void:
	var schrift: Font = ThemeDB.fallback_font
	var fehlend: PackedStringArray = PackedStringArray()
	var gelesen: int = 0
	for datei: String in DirAccess.get_files_at(ORDNER):
		if datei.get_extension() != "json":
			continue
		gelesen += 1
		var text: String = FileAccess.get_file_as_string(ORDNER.path_join(datei))
		for i: int in text.length():
			var code: int = text.unicode_at(i)
			if code >= ERSTES_DRUCKBARES and not schrift.has_char(code):
				fehlend.append("%s: %s" % [datei, text[i]])
	assert_int(gelesen).is_greater(0)
	assert_array(Array(fehlend)).is_empty()
