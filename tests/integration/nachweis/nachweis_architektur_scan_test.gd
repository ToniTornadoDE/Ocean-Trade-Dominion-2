## Architektur-Scan des Nachweises (Nachweis Story 029; GDD nachweis.md AC-48 zweiter Satz, TR-nachweis-011, ADR-0005 §7,
## ADR-0008). Liest `src/systeme/nachweis/` (mit `formeln/`) und `src/kern/nachweis/` als Text und beweist:
## 0 Fließkomma-Typen, 0 Fließkomma-Literale, keine Fließkomma-Rechenfunktion, keine Division außer über `rund_div` und
## `ab_div` (also kein `/`), kein Zufall und keine Uhr, kein `KommandoPort`, kein `NachweisSchliesszeiten`, kein Zugriff auf
## Zustandsabschnitte anderer Systeme und keine fremde Klasse außer `*Lesesicht`, `*Api`, `*Port` und den Wertklassen des
## Kerns in [constant KERN_WERTE]. Der Scan prüft nur Code: Kommentare und Zeichenketten werden vorher entfernt. Die Gegenprobe
## läuft auf eingebauten Mustern und muss jede Regel einzeln auslösen.
extends GdUnitTestSuite

const WURZEL_SYSTEM: String = "res://src/systeme/nachweis"
const WURZEL_KERN: String = "res://src/kern/nachweis"
const SRC: String = "res://src"
## Wertklassen und Hilfen des Kerns, die der Nachweis benutzen darf (keine Zustände, keine Abschnitte): Fehlermeldung,
## Festkomma-Arithmetik, Kennungen, Kommando als Wert, Auftrag und Register der Lesesichten, `Wirkung`, `Spielzeit`.
## `KommandoDienst`: nur Konstanten (`BESITZER_SPIELER`, `NUTZ_NEUE_QUELLEN`; ADR-0005 Nachtrag 2026-12-13 „Anforderung neuer IDs
## im Kommando“, ADR-0001), nie Aufrufe. `KontrollPlaner`: die reinen Formeln `ergebnis`, `ergebnisse`, `rest` und
## `INVESTITIONSARTEN` sowie der Planer als Hilfe der Kontrollaufträge (ADR-0015, ADR-0001 Nachtrag „Eingriff ohne Kontingentplatz“).
const KERN_WERTE: Array[String] = [
	"Fehlerzaehler", "Festkomma", "Kennungen", "Kommando", "KommandoDienst", "KontrollAuftrag", "KontrollPlaner",
	"LesesichtRegister", "Wirkung", "Spielzeit",
]
## Klassen und Wörter, die nie vorkommen dürfen (AC-3).
const VERBOTEN_WORT: Array[String] = [
	"KommandoPort", "NachweisSchliesszeiten", "SpeicherPort", "kommando_senden", "kommando_pruefen", "platz_schreiben",
	"welt_anlegen",
]
## Dateiendungen, die im Quelltext des Nachweises nicht vorkommen sollen (Szenen und Ressourcen tragen Fließkomma-Literale).
const FREMDE_ENDUNGEN: Array[String] = [".tscn", ".tres", ".cfg"]
## `%` auf Ganzzahlen bleibt erlaubt (Rest, kein Fließkomma); verboten ist nur das `/` einschließlich `/=`.
## Je Regel eine Zeilenregel auf Code ohne Kommentar und Zeichenketten. `zahl_punkt` erfasst `3.5`, `.5`, `1_000.5` und `3.`;
## Ziffern hinter Buchstaben, `_` oder Punkt (Methodenpunkt, `a1.b`) zählen nicht.
const REGELN: Dictionary = {
	"float": "\\bfloat\\b",
	"fliess_typ": "\\b(Vector[234]|Quaternion|Transform[23]D|Basis|Projection|Plane|AABB|Rect2|Color|Packed(Float(32|64)|Vector[234]|Color)Array)\\b",
	"fliess_funktion": "(?<![\\w.])(floorf?|ceilf?|roundf?|sqrt|pow|lerpf?|snappedf?|sin|cos|tan|exp|log|fposmod|fmod|randf|randf_range|randfn|absf|minf|maxf|clampf|signf|move_toward|deg_to_rad|rad_to_deg|is_equal_approx|is_zero_approx|remap|inverse_lerp|smoothstep)\\s*\\(|\\.(floor|ceil|round|sqrt|lerp|snapped|is_equal_approx|is_zero_approx|remap)\\s*\\(|\\b(to_float|is_valid_float)\\b|\\b(INF|NAN|PI|TAU)\\b",
	"zahl_punkt": "(?<![\\w.])\\d[\\d_]*\\.\\d|(?<![\\w.])\\.\\d|(?<![\\w.])\\d[\\d_]*\\.(?![\\w.])",
	"zahl_exponent": "(?<![\\w.])\\d[\\d_]*(\\.\\d+)?[eE][+-]?\\d+\\b",
	"division": "/",
	"zufall": "(?<!\\w)randi(_range)?\\b|\\bRandomNumberGenerator\\b|\\bshuffle(_seed)?\\b|\\bpick_random\\b|\\brandomize\\b",
	"datei": "\\b(FileAccess|DirAccess|ResourceLoader)\\b|(?<![\\w.])load\\s*\\(",
	"uhr": "(?<![\\w.])(Time|OS|Engine)\\.",
}
const KLASSE: String = "(?<![\\w.])class_name\\s+(\\w+)"
const BEZEICHNER: String = "\\b[A-Z][A-Za-z0-9]*\\b"

var _regex_zeichenkette: RegEx
var _regex_regeln: Dictionary


func before_test() -> void:
	_regex_zeichenkette = RegEx.new()
	assert_int(_regex_zeichenkette.compile("&?\"(?:[^\"\\\\]|\\\\.)*\"|&?'(?:[^'\\\\]|\\\\.)*'")).is_equal(OK)
	_regex_regeln = {}
	for regel: String in REGELN:
		_regex_regeln[regel] = _regex(REGELN[regel])


func _regex(muster: String) -> RegEx:
	var regex: RegEx = RegEx.new()
	assert_int(regex.compile(muster)).is_equal(OK)
	return regex


## Liefert die Code-Teile einer Zeile: ohne Zeichenketten, ohne Kommentar.
func _code(zeile: String) -> String:
	var ohne: String = _regex_zeichenkette.sub(zeile, "\"\"", true)
	var stelle: int = ohne.find("#")
	return ohne if stelle < 0 else ohne.substr(0, stelle)


## Code-Teile aller Zeilen; mehrzeilige Zeichenketten (dreifache Anführungszeichen) laufen über Zeilen mit und zählen nicht.
func _code_zeilen(zeilen: PackedStringArray) -> PackedStringArray:
	var aus: PackedStringArray = PackedStringArray()
	var im_block: bool = false
	for zeile: String in zeilen:
		var rest: String = zeile
		var code: String = ""
		while true:
			var stelle: int = rest.find("\"\"\"")
			if im_block:
				if stelle < 0:
					break
				rest = rest.substr(stelle + 3)
				im_block = false
			else:
				if stelle < 0:
					code += _code(rest)
					break
				code += _code(rest.substr(0, stelle))
				rest = rest.substr(stelle + 3)
				im_block = true
		aus.append(code)
	return aus


## Alle Dateien unter [param pfad] rekursiv mit der Endung [param endung] (leer: alle).
func _dateien(pfad: String, endung: String) -> Array[String]:
	var ergebnis: Array[String] = []
	for datei: String in DirAccess.get_files_at(pfad):
		if endung.is_empty() or datei.ends_with(endung):
			ergebnis.append(pfad.path_join(datei))
	for ordner: String in DirAccess.get_directories_at(pfad):
		ergebnis.append_array(_dateien(pfad.path_join(ordner), endung))
	return ergebnis


func _nachweis_dateien() -> Array[String]:
	var alle: Array[String] = _dateien(WURZEL_SYSTEM, ".gd")
	alle.append_array(_dateien(WURZEL_KERN, ".gd"))
	return alle


## Bildet jede Klasse unter `src/` auf ihren Ort ab: "systeme/<system>" oder "kern" (mit "kern/nachweis" für den eigenen Teil).
func _klassenorte() -> Dictionary:
	var orte: Dictionary = {}
	var regex: RegEx = _regex(KLASSE)
	for datei: String in _dateien(SRC, ".gd"):
		var ort: String = datei.trim_prefix(SRC + "/")
		var teile: PackedStringArray = ort.split("/")
		var gruppe: String = teile[0]
		if teile.size() > 1 and (gruppe == "systeme" or datei.begins_with(WURZEL_KERN + "/")):
			gruppe = teile[0] + "/" + teile[1]
		for zeile: String in FileAccess.get_file_as_string(datei).split("\n"):
			var m: RegExMatch = regex.search(_code(zeile))
			if m != null:
				orte[m.get_string(1)] = gruppe
	return orte


## Ob die Klasse [param klasse] mit dem Ort [param ort] im Nachweis nicht vorkommen darf.
func _fremd(klasse: String, ort: String) -> bool:
	if ort == "systeme/nachweis" or ort == "kern/nachweis":
		return false
	# Keine `*Api`: Der Systemscan erlaubt dem Nachweis keine (`ERLAUBT["nachweis"] = []`); gelesen wird über Lesesichten.
	if klasse.ends_with("Lesesicht"):
		return false
	if ort.begins_with("systeme/"):
		return true
	if ort == "kern":
		return not (klasse.ends_with("Port") or KERN_WERTE.has(klasse)) or klasse == "KommandoPort"
	return false


## Scannt einen Text; liefert Treffer als "<name>:<zeile>:<regel>".
func _scan(name: String, text: String, orte: Dictionary) -> Array[String]:
	var treffer: Array[String] = []
	var bezeichner: RegEx = _regex(BEZEICHNER)
	var zeilen: PackedStringArray = text.split("\n")
	var codes: PackedStringArray = _code_zeilen(zeilen)
	for i: int in zeilen.size():
		var zeile: String = codes[i]
		for regel: String in _regex_regeln:
			if (_regex_regeln[regel] as RegEx).search(zeile) != null:
				treffer.append("%s:%d:%s" % [name, i + 1, regel])
		for wort: String in VERBOTEN_WORT:
			if zeile.contains(wort):
				treffer.append("%s:%d:verboten" % [name, i + 1])
		var fremd_gefunden: bool = false
		for m: RegExMatch in bezeichner.search_all(zeile):
			var klasse: String = m.get_string()
			if orte.has(klasse) and _fremd(klasse, orte[klasse] as String):
				fremd_gefunden = true
		if fremd_gefunden:
			treffer.append("%s:%d:fremde_klasse" % [name, i + 1])
	return treffer


func _scan_quelltext() -> Array[String]:
	var orte: Dictionary = _klassenorte()
	var treffer: Array[String] = []
	for datei: String in _nachweis_dateien():
		treffer.append_array(_scan(datei, FileAccess.get_file_as_string(datei), orte))
	return treffer


# AC-2, AC-3: der Quelltext enthält kein einziges verbotenes Muster
func test_quelltext_ohne_verbotene_muster() -> void:
	assert_array(_scan_quelltext()).is_empty()


# AC-2 (Vorbild nachweis/001): keine Szene, Ressource oder Konfiguration im Quelltext des Nachweises
func test_keine_szenen_ressourcen_oder_konfiguration() -> void:
	var gefunden: Array[String] = []
	for wurzel: String in [WURZEL_SYSTEM, WURZEL_KERN]:
		for datei: String in _dateien(wurzel, ""):
			for endung: String in FREMDE_ENDUNGEN:
				if datei.ends_with(endung):
					gefunden.append(datei)
	assert_array(gefunden).is_empty()


# Schutz gegen einen leeren Scan
func test_scan_deckt_system_und_kern_ab() -> void:
	var dateien: Array[String] = _nachweis_dateien()
	assert_bool(dateien.has(WURZEL_SYSTEM + "/nachweis.gd")).is_true()
	assert_bool(dateien.has(WURZEL_SYSTEM + "/nachweis_satz.gd")).is_true()
	assert_bool(dateien.has(WURZEL_SYSTEM + "/formeln/nachweis_basis.gd")).is_true()
	assert_bool(dateien.has(WURZEL_KERN + "/messwerte.gd")).is_true()
	assert_int(dateien.size()).is_greater_equal(15)
	var orte: Dictionary = _klassenorte()
	assert_str(orte.get("Messwerte", "") as String).is_equal("kern/nachweis")
	assert_str(orte.get("Wirtschaft", "") as String).is_equal("systeme/wirtschaft")
	assert_str(orte.get("KommandoPort", "") as String).is_equal("kern")
	assert_bool(_fremd("Wirtschaft", "systeme/wirtschaft")).is_true()
	assert_bool(_fremd("WirtschaftLesesicht", "systeme/wirtschaft")).is_false()
	assert_bool(_fremd("KommandoPort", "kern")).is_true()


# AC-3: der Nachweis benutzt wirklich Lesesichten (die Regel ist keine leere Regel)
func test_nachweis_liest_ueber_lesesichten() -> void:
	var text: String = FileAccess.get_file_as_string(WURZEL_SYSTEM + "/nachweis_messung.gd")
	for sicht: String in ["WirtschaftLesesicht", "SchiffeLesesicht", "FrachtLesesicht", "LiniennetzLesesicht"]:
		assert_bool(text.contains(sicht)).override_failure_message("Keine Sicht " + sicht).is_true()


## Probe: Marker "VERLETZUNG <regel>" am Zeilenende (Muster stehen als Zeilen eines Textes, nie als Code dieser Datei).
const PROBE: String = """
var a: float = 1
var b: Vector3 = Vector3.ZERO
var c: Color = Color.RED
var d: int = floor(x)
var e: int = sqrt(4)
var f: int = x.to_float()
var g: int = PI
var h: int = 3.5
var i: int = .5
var j: int = 1e3
var k: int = a / b
var l: int = randi()
var m: int = Time.get_ticks_msec()
var n: KommandoPort = null
var o: int = NachweisSchliesszeiten.X
var p: Wirtschaft = null
var q: KernZustand = null
var r: PackedFloat32Array = []
var s: int = x.floor()
var t: int = absf(x)
var u: int = FileAccess.file_exists(p)
var v: int = load(p)
var w: int = 0
randomize()
var y: FrachtApi = null
x /= 2
"""
const PROBE_ERWARTET: Dictionary = {
	2: "float", 3: "fliess_typ", 4: "fliess_typ", 5: "fliess_funktion", 6: "fliess_funktion", 7: "fliess_funktion",
	8: "fliess_funktion", 9: "zahl_punkt", 10: "zahl_punkt", 11: "zahl_exponent", 12: "division", 13: "zufall", 14: "uhr",
	15: "verboten", 16: "verboten", 17: "fremde_klasse", 18: "fremde_klasse",
	19: "fliess_typ", 20: "fliess_funktion", 21: "fliess_funktion", 22: "datei", 23: "datei", 25: "zufall",
	26: "fremde_klasse", 27: "division",
}
## Zeilen, die nichts auslösen dürfen: Kommentar, Zeichenkette, Methodenpunkt, Ganzzahl-Typen, erlaubte Klassen.
const PROBE_SAUBER: String = """
# float 1.5 a / b randi() Time.get_ticks_msec() KommandoPort
var a: String = "float 1.5 a / b randi() res://x/y"
var b: int = a1.b + x[0].y
var c: Vector2i = Vector2i(1, 2)
var d: int = Festkomma.rund_div(a, b, f) % 7
var e: WirtschaftLesesicht = s.sicht(&"wirtschaft") as WirtschaftLesesicht
var f: NachweisPort = null
var g: Messwerte = Messwerte.new()
var h: int = a % 7
var i: String = TRIPEL
float 1.5 a / b randi() FileAccess
Vector3 load(x)
TRIPEL
var j: int = 2 + 3
"""


func _probe_orte() -> Dictionary:
	return {
		"Wirtschaft": "systeme/wirtschaft", "WirtschaftLesesicht": "systeme/wirtschaft", "FrachtApi": "systeme/fracht",
		"KernZustand": "kern", "NachweisPort": "kern", "Festkomma": "kern", "Messwerte": "kern/nachweis",
	}


# Gegenprobe: jede Regel löst genau in ihrer Zeile aus, und sonst nirgends
func test_gegenprobe_loest_jede_regel_in_ihrer_zeile_aus() -> void:
	var treffer: Array[String] = _scan("probe", PROBE, _probe_orte())
	var erwartet: Array[String] = []
	for zeile: int in PROBE_ERWARTET:
		erwartet.append("probe:%d:%s" % [zeile, PROBE_ERWARTET[zeile]])
	treffer.sort()
	erwartet.sort()
	assert_array(treffer).is_equal(erwartet)
	# jede Regel ist vertreten
	var regeln: Array = REGELN.keys() + ["verboten", "fremde_klasse"]
	for regel: String in regeln:
		assert_bool(erwartet.any(func(e: String) -> bool: return e.ends_with(":" + regel))).override_failure_message("Probe ohne " + regel).is_true()


# Gegenprobe: Kommentare, Zeichenketten, Methodenpunkte und erlaubte Klassen bleiben ohne Treffer
func test_gegenprobe_saubere_zeilen_bleiben_ohne_treffer() -> void:
	assert_array(_scan("probe", PROBE_SAUBER.replace("TRIPEL", "\"\"\""), _probe_orte())).is_empty()
