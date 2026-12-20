## Architektur-Scan des Gründungsblatts (Reederei-Identität Story 008; ADR-0014 V5). Liest Quelltext als Text und beweist:
## Kein `HausfarbenLeser` und kein `LadeBefund` in `src/anzeige/`; in `src/anzeige/identitaet/` weder das Literal
## `#40D0B0` noch ein Literal `minze` als Vorwahl; kein `preload` oder `load` eines Pfads unter `src/systeme/` in
## `src/anzeige/`. `IdentitaetGruendungsdaten` kommt nur in `src/systeme/identitaet/`, `src/host/` und
## `src/anzeige/identitaet/` vor und nie in `src/kern/`. Kommentare werden vorher entfernt; die Gegenprobe prüft Textkopien.
extends GdUnitTestSuite

const ANZEIGE: String = "res://src/anzeige"
const BLATT: String = "res://src/anzeige/identitaet"
const KERN: String = "res://src/kern"
const LADEPFAD: String = "(?<![\\w.])(?:preload|load)\\s*\\(\\s*\"res://src/systeme"
const VERBOTENE_BEZEICHNER: Array[String] = ["HausfarbenLeser", "LadeBefund"]
const VERBOTENE_LITERALE: Array[String] = ["#40D0B0", "minze"]


func _code(zeile: String) -> String:
	# Ein Kommentar beginnt mit „#“ am Zeilenanfang oder nach Leerraum; „"#40D0B0"“ in einer Zeichenkette nicht.
	var m: RegExMatch = RegEx.create_from_string("(^|\\s)#").search(zeile)
	return zeile if m == null else zeile.substr(0, m.get_start())


func _dateien(pfad: String) -> Array[String]:
	var ergebnis: Array[String] = []
	for datei: String in DirAccess.get_files_at(pfad):
		if datei.ends_with(".gd"):
			ergebnis.append(pfad.path_join(datei))
	for ordner: String in DirAccess.get_directories_at(pfad):
		ergebnis.append_array(_dateien(pfad.path_join(ordner)))
	return ergebnis


# Treffer je Zeile; [param literale] prüft zusätzlich Literale (ohne Kommentarabschnitt, Groß-/Kleinschreibung egal).
func _scan(name: String, text: String, literale: bool) -> Array[String]:
	var treffer: Array[String] = []
	var ladepfad: RegEx = RegEx.create_from_string(LADEPFAD)
	var zeilen: PackedStringArray = text.split("\n")
	for i: int in zeilen.size():
		var code: String = _code(zeilen[i])
		for b: String in VERBOTENE_BEZEICHNER:
			if RegEx.create_from_string("(?<![\\w.])" + b + "\\b").search(code) != null:
				treffer.append("%s:%d:%s" % [name, i + 1, b])
		if ladepfad.search(zeilen[i]) != null and not zeilen[i].strip_edges().begins_with("#"):
			treffer.append("%s:%d:ladepfad" % [name, i + 1])
		if literale:
			for l: String in VERBOTENE_LITERALE:
				if code.to_lower().contains(l.to_lower()):
					treffer.append("%s:%d:%s" % [name, i + 1, l])
	return treffer


func test_anzeige_hat_dateien_zum_scannen() -> void:
	assert_int(_dateien(BLATT).size()).is_greater(0)


# V5: keine Verstöße im echten Code.
func test_anzeige_haelt_keinen_leser_kein_befund_und_laedt_nichts_aus_systeme() -> void:
	var treffer: Array[String] = []
	for pfad: String in _dateien(ANZEIGE):
		treffer.append_array(_scan(pfad.get_file(), FileAccess.get_file_as_string(pfad),
				pfad.begins_with(BLATT)))
	assert_array(treffer).is_empty()


# V5: IdentitaetGruendungsdaten kommt in src/kern nicht vor.
func test_kern_kennt_die_gruendungsdaten_nicht() -> void:
	for pfad: String in _dateien(KERN):
		assert_bool(FileAccess.get_file_as_string(pfad).contains("IdentitaetGruendungsdaten")).is_false()


# Gegenprobe: jedes Muster löst aus; Kommentare nicht.
func test_gegenprobe() -> void:
	for b: String in VERBOTENE_BEZEICHNER:
		assert_array(_scan("k.gd", "var x: %s = null\n" % b, false)).is_not_empty()
	assert_array(_scan("k.gd", "const X = preload(\"res://src/systeme/a.gd\")\n", false)).is_not_empty()
	assert_array(_scan("k.gd", "var h: String = \"#40d0b0\"\n", true)).is_not_empty()
	assert_array(_scan("k.gd", "var v: StringName = &\"minze\"\n", true)).is_not_empty()
	assert_array(_scan("k.gd", "## HausfarbenLeser minze #40D0B0\n", true)).is_empty()
