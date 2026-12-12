## Prüft die Basisklassen UhrPort, ScheibenPort und SpeicherPort (Story 005,
## ADR-0001 Entscheidung 1, ADR-0002 Key Interfaces). Die Ports sind @abstract;
## die Tests nutzen konkrete Ableitungen als Fakes und rufen nie new() auf einer
## abstrakten Basisklasse (Parse Error beim mock(), Fehler beim Instanziieren).
extends GdUnitTestSuite

const PORT_VERZEICHNIS: String = "res://src/kern/ports/"
const VERBOTENE_BEZUEGE: Array[String] = ["Node", "Time", "OS", "Engine", "JavaScriptBridge"]


## Konkrete Uhr: überschreibt die einzige abstrakte Methode.
class TestUhr extends UhrPort:
	func jetzt_s() -> int:
		return 42


## Konkrete Scheibe: überschreibt alle drei abstrakten Methoden.
class TestScheibe extends ScheibenPort:
	func budget_us() -> int:
		return 4000

	func messen_us() -> int:
		return 123

	func gedrosselt() -> bool:
		return true


## Konkreter Speicher: zeichnet Aufrufe auf und liefert feste Auftrags-IDs.
class TestSpeicher extends SpeicherPort:
	var letzter_schluessel: StringName = &""

	func laden_starten(_regeln: Regeldaten) -> void:
		return

	func platz_schreiben(_abschnitte: Dictionary, _kopf: PlatzKopf) -> int:
		return 1

	func journal_anhaengen(_log_index: int, _kommando: Kommando) -> int:
		return 2

	func journal_kuerzen(_log_ende: int) -> int:
		return 3

	func klein_schreiben(schluessel: StringName, _wert: int) -> int:
		letzter_schluessel = schluessel
		return 4

	func schreibt() -> bool:
		return false

	func generation() -> int:
		return 7

	func welt_anlegen(_abschnitte: Dictionary, _kopf: PlatzKopf) -> int:
		return 5


func _methode(skript: Script, name: StringName) -> Dictionary:
	for eintrag: Dictionary in skript.get_script_method_list():
		if eintrag["name"] == name:
			return eintrag
	return {}


func _rueckgabetyp(skript: Script, name: StringName) -> int:
	var eintrag: Dictionary = _methode(skript, name)
	if eintrag.is_empty():
		return -1
	return (eintrag["return"] as Dictionary)["type"]


func test_uhr_port_ist_abstrakt_und_erbt_von_refcounted() -> void:
	# Arrange
	var skript: Script = UhrPort

	# Act
	var abstrakt: bool = skript.is_abstract()

	# Assert
	assert_bool(abstrakt).is_true()
	assert_str(String(skript.get_instance_base_type())).is_equal("RefCounted")


func test_scheiben_port_ist_abstrakt_und_erbt_von_refcounted() -> void:
	var skript: Script = ScheibenPort

	assert_bool(skript.is_abstract()).is_true()
	assert_str(String(skript.get_instance_base_type())).is_equal("RefCounted")


func test_speicher_port_ist_abstrakt_und_erbt_von_refcounted() -> void:
	var skript: Script = SpeicherPort

	assert_bool(skript.is_abstract()).is_true()
	assert_str(String(skript.get_instance_base_type())).is_equal("RefCounted")


func test_uhr_port_hat_jetzt_s_mit_int_rueckgabe() -> void:
	# Arrange
	var uhr: UhrPort = TestUhr.new()

	# Act
	var jetzt: int = uhr.jetzt_s()

	# Assert
	assert_int(jetzt).is_equal(42)
	assert_int(_rueckgabetyp(UhrPort, &"jetzt_s")).is_equal(TYPE_INT)


func test_scheiben_port_hat_budget_messen_und_gedrosselt_mit_typen() -> void:
	# Arrange
	var scheibe: ScheibenPort = TestScheibe.new()

	# Act / Assert
	assert_int(scheibe.budget_us()).is_equal(4000)
	assert_int(scheibe.messen_us()).is_equal(123)
	assert_bool(scheibe.gedrosselt()).is_true()
	assert_int(_rueckgabetyp(ScheibenPort, &"budget_us")).is_equal(TYPE_INT)
	assert_int(_rueckgabetyp(ScheibenPort, &"messen_us")).is_equal(TYPE_INT)
	assert_int(_rueckgabetyp(ScheibenPort, &"gedrosselt")).is_equal(TYPE_BOOL)


func test_speicher_port_fuehrt_alle_adr_0002_methoden_mit_rueckgabetypen() -> void:
	# Arrange: Name -> erwarteter Rückgabetyp (ADR-0002 Key Interfaces)
	var erwartet: Dictionary = {
		&"laden_starten": TYPE_NIL,
		&"platz_schreiben": TYPE_INT,
		&"journal_anhaengen": TYPE_INT,
		&"journal_kuerzen": TYPE_INT,
		&"klein_schreiben": TYPE_INT,
		&"schreibt": TYPE_BOOL,
		&"generation": TYPE_INT,
		&"welt_anlegen": TYPE_INT,
	}

	# Act / Assert
	for name: StringName in erwartet:
		assert_bool(not _methode(SpeicherPort, name).is_empty()).override_failure_message(
			"Methode fehlt: %s" % name).is_true()
		assert_int(_rueckgabetyp(SpeicherPort, name)).override_failure_message(
			"Rückgabetyp falsch: %s" % name).is_equal(erwartet[name])


func test_speicher_port_methoden_nehmen_die_adr_parameter() -> void:
	# Arrange / Act
	var welt: Dictionary = _methode(SpeicherPort, &"welt_anlegen")
	var klein: Dictionary = _methode(SpeicherPort, &"klein_schreiben")
	var args_welt: Array = welt["args"]
	var args_klein: Array = klein["args"]

	# Assert
	assert_int(args_welt.size()).is_equal(2)
	assert_str(args_welt[0]["name"]).is_equal("abschnitte")
	assert_int(args_welt[0]["type"]).is_equal(TYPE_DICTIONARY)
	assert_str(args_welt[1]["name"]).is_equal("kopf")
	assert_str(args_welt[1]["class_name"]).is_equal("PlatzKopf")
	assert_int(args_klein.size()).is_equal(2)
	assert_int(args_klein[0]["type"]).is_equal(TYPE_STRING_NAME)
	assert_int(args_klein[1]["type"]).is_equal(TYPE_INT)


func test_speicher_port_meldet_welt_angelegt_und_weitere_signale_mit_parametern() -> void:
	# Arrange
	var skript: Script = SpeicherPort
	var signale: Dictionary = {}
	for eintrag: Dictionary in skript.get_script_signal_list():
		signale[eintrag["name"]] = eintrag

	# Assert
	assert_bool(signale.has(&"welt_angelegt")).is_true()
	assert_bool(signale.has(&"geschrieben")).is_true()
	assert_bool(signale.has(&"geladen")).is_true()
	var args: Array = (signale[&"welt_angelegt"] as Dictionary)["args"]
	assert_int(args.size()).is_equal(2)
	assert_int(args[0]["type"]).is_equal(TYPE_INT)
	assert_int(args[1]["type"]).is_equal(TYPE_STRING_NAME)


func test_welt_angelegt_traegt_jede_rueckmeldung_der_adr() -> void:
	# Arrange
	var speicher: SpeicherPort = TestSpeicher.new()
	var erhalten: Array[StringName] = []
	speicher.welt_angelegt.connect(
		func(_id: int, ergebnis: StringName) -> void: erhalten.append(ergebnis))

	# Act
	for ergebnis: StringName in [&"ok", &"nicht_verfuegbar", &"gescheitert", &"woanders_geoeffnet"]:
		speicher.welt_angelegt.emit(5, ergebnis)

	# Assert
	assert_array(erhalten).is_equal(
		[&"ok", &"nicht_verfuegbar", &"gescheitert", &"woanders_geoeffnet"])


func test_konkreter_speicher_liefert_auftrags_ids_ueber_die_basisklasse() -> void:
	# Arrange
	var speicher: SpeicherPort = TestSpeicher.new()

	# Act
	var auftrag: int = speicher.klein_schreiben(&"zielzeit", 99)

	# Assert
	assert_int(auftrag).is_equal(4)
	assert_str(String((speicher as TestSpeicher).letzter_schluessel)).is_equal("zielzeit")
	assert_int(speicher.generation()).is_equal(7)
	assert_bool(speicher.schreibt()).is_false()


func test_ports_verzeichnis_enthaelt_keinen_bezug_auf_verbotene_klassen() -> void:
	# Arrange
	var dateien: PackedStringArray = DirAccess.get_files_at(PORT_VERZEICHNIS)
	var regex: RegEx = RegEx.new()
	regex.compile("\\b(" + "|".join(VERBOTENE_BEZUEGE) + ")\\b")
	var treffer: Array[String] = []
	var gescannt: int = 0

	# Act
	for datei: String in dateien:
		if not datei.ends_with(".gd"):
			continue
		gescannt += 1
		var zeilen: PackedStringArray = FileAccess.get_file_as_string(
			PORT_VERZEICHNIS + datei).split("\n")
		for nr: int in zeilen.size():
			if regex.search(zeilen[nr]) != null:
				treffer.append("%s:%d: %s" % [datei, nr + 1, zeilen[nr].strip_edges()])

	# Assert: drei Port-Dateien mindestens, kein Treffer
	assert_int(gescannt).is_greater_equal(3)
	assert_array(treffer).is_empty()
