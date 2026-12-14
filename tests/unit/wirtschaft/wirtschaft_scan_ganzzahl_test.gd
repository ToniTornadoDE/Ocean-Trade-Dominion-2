## Statischer Scan der Ganzzahlregel von Wirtschaft (Story 025, GDD AC-42, TR-wirtschaft-002).
## Durchsucht alle `.gd`-Dateien unter `src/systeme/wirtschaft/` (rekursiv) als Text.
extends GdUnitTestSuite

const WURZEL: String = "res://src/systeme/wirtschaft"
const FORMELN_DATEI: String = "wirtschaft_formeln.gd"

## Erlaubte Aufrufstellen von `ab_div` (Story 003): Funktion in `wirtschaft_formeln.gd`.
const AB_DIV_STELLEN: PackedStringArray = ["naechster_stichtag", "periode_nr"]
const DIV_FUNKTIONEN: PackedStringArray = ["rund_div", "ab_div"]
const FLIESSKOMMA_FUNKTIONEN: PackedStringArray = [
	"floor", "floori", "ceil", "ceili", "round", "roundi", "sqrt", "pow", "lerp", "lerpf",
	"snappedf", "fposmod", "randf", "randf_range", "absf", "minf", "maxf", "clampf", "signf",
	"floorf", "ceilf", "roundf", "float",
]

const V_FLOAT: String = "float"
const V_LITERAL: String = "literal"
const V_DIVISION: String = "division"
const V_AB_DIV: String = "ab_div_stelle"


# AC-42
func test_wirtschaft_quelltext_hat_kein_fliesskomma_und_keine_freie_division() -> void:
	var dateien: PackedStringArray = _gd_dateien(WURZEL)
	assert_bool(dateien.size() >= 10).is_true()
	assert_bool(dateien.has(WURZEL + "/" + FORMELN_DATEI)).is_true()
	var verstoesse: PackedStringArray = PackedStringArray()
	for pfad: String in dateien:
		var erg: Dictionary = _scannen(_lesen(pfad))
		for v: String in erg["verstoesse"]:
			verstoesse.append("%s: %s" % [pfad, v])
	assert_array(verstoesse).is_empty()


# AC-42
func test_ab_div_hat_genau_zwei_aufrufstellen_stichtagsindex_und_periode_nr() -> void:
	var stellen: PackedStringArray = PackedStringArray()
	for pfad: String in _gd_dateien(WURZEL):
		var erg: Dictionary = _scannen(_lesen(pfad))
		for fn: String in erg["ab_div_in"]:
			stellen.append(pfad.get_file() + ":" + fn)
	stellen.sort()
	var erwartet: PackedStringArray = PackedStringArray()
	for fn: String in AB_DIV_STELLEN:
		erwartet.append(FORMELN_DATEI + ":" + fn)
	erwartet.sort()
	assert_array(stellen).is_equal(erwartet)


# Probe: der Scan schlägt bei Verstößen an
func test_probe_meldet_je_einen_verstoss() -> void:
	var probe: String = "\n".join([
		"static func a(x: int) -> int:",
		"	var f: int = 1.5",  # Literal
		"	return x / 2",  # freie Division
		"static func b(x: int, e: Fehlerzaehler) -> int:",
		"	var p: int = Festkomma.ab_div(x, 3, e)",
		"	var q: int = Festkomma.ab_div(x, 4, e)",
		"	return p + q",
		"static func c(x: int, e: Fehlerzaehler) -> int:",
		"	return Festkomma.ab_div(x, 5, e)",  # dritte Stelle
	])
	var erg: Dictionary = _scannen(probe)
	var verstoesse: PackedStringArray = erg["verstoesse"]
	assert_int(_anzahl(verstoesse, V_LITERAL)).is_equal(1)
	assert_int(_anzahl(verstoesse, V_DIVISION)).is_equal(1)
	assert_int((erg["ab_div_in"] as PackedStringArray).size()).is_equal(3)
	assert_bool(_stellen_ok(erg["ab_div_in"])).is_false()


func test_probe_meldet_float_und_fliesskomma_funktion() -> void:
	var verstoesse: PackedStringArray = _scannen(
			"var x: float = 0\nfunc f(y: int) -> int:\n\treturn floori(y)\n")["verstoesse"]
	assert_int(_anzahl(verstoesse, V_FLOAT)).is_equal(2)


func test_probe_ignoriert_kommentare_zeichenketten_und_div_funktionen() -> void:
	var probe: String = "\n".join([
		"## Rechnet 7 / 2 und 1.5 mit float",  # Kommentar
		"var s: String = \"a / b 2.5 float\"  # 3.5 / 1",  # Zeichenkette und Kommentar
		"static func rund_div(p: int, d: int) -> int:",
		"	return (p + d / 2) / d",  # innerhalb von rund_div erlaubt
		"var n: int = 0x1F + 1_000",
		"var v: int = a.b.c",
	])
	var erg: Dictionary = _scannen(probe)
	assert_array(erg["verstoesse"]).is_empty()
	assert_array(erg["ab_div_in"]).is_empty()


func test_probe_ignoriert_mehrzeilige_zeichenkette() -> void:
	var probe: String = "var s: String = \"\"\"\nx / y 1.5\n\"\"\"\nvar n: int = 1\n"
	assert_array(_scannen(probe)["verstoesse"]).is_empty()


# --- Hilfen -------------------------------------------------------------------

## Scan eines Quelltexts: `verstoesse` (Text je Fund) und `ab_div_in` (Funktionsname je Aufruf).
func _scannen(text: String) -> Dictionary:
	var verstoesse: PackedStringArray = PackedStringArray()
	var ab_div_in: PackedStringArray = PackedStringArray()
	var fn: String = ""
	var mehrzeilig: bool = false
	var nr: int = 0
	var wort: RegEx = RegEx.create_from_string("[A-Za-z_][A-Za-z_0-9]*")
	for roh: String in text.split("\n"):
		nr += 1
		var rest: Dictionary = _bereinigen(roh, mehrzeilig)
		mehrzeilig = rest["mehrzeilig"]
		var code: String = rest["code"]
		var kopf: String = code.strip_edges(true, false)
		var ist_kopf: bool = kopf.begins_with("func ") or kopf.begins_with("static func ")
		if ist_kopf:
			fn = kopf.trim_prefix("static ").trim_prefix("func ").get_slice("(", 0).strip_edges()
		var tokens: Array[RegExMatch] = wort.search_all(code)
		for i: int in tokens.size():
			var name: String = tokens[i].get_string()
			var vorher: String = code.substr(0, tokens[i].get_start())
			var aufruf: bool = code.substr(tokens[i].get_end()).begins_with("(")
			if name == "float" or (aufruf and FLIESSKOMMA_FUNKTIONEN.has(name)):
				verstoesse.append("%s Zeile %d: %s" % [V_FLOAT, nr, name])
			if name == "ab_div" and aufruf and not vorher.strip_edges().ends_with("func"):
				ab_div_in.append(fn)
		if _hat_literal(code):
			verstoesse.append("%s Zeile %d" % [V_LITERAL, nr])
		if code.contains("/") and not DIV_FUNKTIONEN.has(fn):
			verstoesse.append("%s Zeile %d" % [V_DIVISION, nr])
	return {"verstoesse": verstoesse, "ab_div_in": ab_div_in}


## Entfernt Kommentare und Zeichenketteninhalt; führt den Zustand mehrzeiliger Zeichenketten mit.
func _bereinigen(zeile: String, mehrzeilig_ein: bool) -> Dictionary:
	var aus: String = ""
	var mehrzeilig: bool = mehrzeilig_ein
	var quote: String = ""
	var i: int = 0
	while i < zeile.length():
		var c: String = zeile[i]
		if mehrzeilig:
			if zeile.substr(i, 3) == "\"\"\"":
				mehrzeilig = false
				i += 3
				continue
			i += 1
			continue
		if quote != "":
			if c == "\\":
				i += 2
				continue
			if c == quote:
				quote = ""
			i += 1
			continue
		if c == "#":
			break
		if zeile.substr(i, 3) == "\"\"\"":
			mehrzeilig = true
			i += 3
			continue
		if c == "\"" or c == "'":
			quote = c
			i += 1
			continue
		aus += c
		i += 1
	return {"code": aus, "mehrzeilig": mehrzeilig}


## Fließkomma-Literal: Ziffern, Punkt, Ziffern (auch `1e5`); Hex-Literale zählen nicht.
func _hat_literal(code: String) -> bool:
	var re: RegEx = RegEx.create_from_string("(?<![\\w.])(\\d[\\d_]*\\.\\d|\\.\\d|\\d[\\d_]*[eE][+-]?\\d)")
	return re.search(code) != null


func _stellen_ok(stellen: PackedStringArray) -> bool:
	var sortiert: PackedStringArray = stellen.duplicate()
	sortiert.sort()
	var soll: PackedStringArray = AB_DIV_STELLEN.duplicate()
	soll.sort()
	return sortiert == soll


func _anzahl(verstoesse: PackedStringArray, art: String) -> int:
	var n: int = 0
	for v: String in verstoesse:
		if v.begins_with(art):
			n += 1
	return n


func _gd_dateien(ordner: String) -> PackedStringArray:
	var aus: PackedStringArray = PackedStringArray()
	for datei: String in DirAccess.get_files_at(ordner):
		if datei.ends_with(".gd"):
			aus.append(ordner + "/" + datei)
	for sub: String in DirAccess.get_directories_at(ordner):
		aus.append_array(_gd_dateien(ordner + "/" + sub))
	return aus


func _lesen(pfad: String) -> String:
	var f: FileAccess = FileAccess.open(pfad, FileAccess.READ)
	assert_object(f).is_not_null()
	return f.get_as_text()
