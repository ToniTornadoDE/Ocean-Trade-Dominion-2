## Architektur-Scan ADR-0005 §8 über alle Fachsysteme (Simulationskern Story 059).
## Liest jede `.gd`-Datei unter `src/systeme/<system>/` (auch `api/`) als Text und meldet jeden
## Bezug auf eine konkrete Klasse eines anderen Fachsystems. Erlaubt sind je System nur die Api-,
## Port- und Datenklassen der Matrix (ADR-0005 §8) und jede `*Lesesicht` (Lesewege, §7). Kern-Typen
## stammen nicht aus `src/systeme/` und fallen nie unter den Scan. Der Scan prüft nur Code:
## Kommentare und Zeichenketten werden vorher entfernt.
## Bekannte Verstöße stehen in [constant AUSNAHMEN]. Die Liste schrumpft nur: ein Eintrag ohne
## Treffer im Code macht den Test rot, ein Treffer ohne Eintrag ebenso.
extends GdUnitTestSuite

const SYSTEME: String = "res://src/systeme"
const KLASSE: String = "(?<![\\w.])class_name\\s+(\\w+)"
const BEZEICHNER: String = "\\b[A-Z][A-Za-z0-9]*\\b"
const LESESICHT_ENDUNG: String = "Lesesicht"

## Je System die erlaubten fremden Klassen (Matrix ADR-0005 §8, ohne `*Lesesicht`).
## `UmlaufQuelle`: Port von Liniennetz, von Schiffe umgesetzt. `LadeRegeln`: Datentyp von
## `EngpassApi.lade_regeln` (liegt unter `engpass/api/`).
const ERLAUBT: Dictionary = {
	"brennpunkte": [],
	"engpass": ["SchiffeApi", "WirtschaftApi"],
	"ereignisse": ["FrachtApi"],
	"fracht": ["EngpassApi", "WirtschaftApi", "LadeRegeln"],
	"liniennetz": ["FrachtApi", "SchiffeApi"],
	"schiffe": ["LiniennetzApi", "FrachtApi", "EngpassApi", "UmlaufQuelle"],
	"wirtschaft": [],
}

## Bekannte Verstöße als "<system>/<datei relativ zum System>:<fremde Klasse>".
## Entfernt wird ein Eintrag von der Story, die in der Zeile davor steht.
const AUSNAHMEN: Array[String] = [
	# brennpunkte/019: `ART_`/`NUTZ_` ohne fremde konkrete Klassen (`brennpunkt_katalog.gd` Z. 212-222).
	"brennpunkte/brennpunkt_katalog.gd:SchiffeSystem",
	"brennpunkte/brennpunkt_katalog.gd:Liniennetz",
	"brennpunkte/brennpunkt_katalog.gd:Engpass",
	# fracht/031: Linie-Enums über die Api. Die Posten-Zeilen derselben Dateien (`Posten` aus Schiffe)
	# deckt der Story-Text nicht ausdrücklich; sie gehen bei der Verschiebung mit (offen, gemeldet).
	"fracht/fracht.gd:Linie",
	"fracht/fracht_lesesicht.gd:Linie",
	"fracht/laden.gd:Linie",
	"fracht/wegplan.gd:Linie",
	"fracht/wegplan_cache.gd:Linie",
	"fracht/api/fracht_api.gd:Linie",
	"fracht/fracht.gd:Posten",
	"fracht/laden.gd:Posten",
	"fracht/api/fracht_api.gd:Posten",
	# Ohne Story (Befund beim Bau von 059, gemeldet): Schiffe nutzt die Linie-Enums von Liniennetz.
	"schiffe/schiff.gd:Linie",
	"schiffe/schiffe_abschnitt.gd:Linie",
	"schiffe/schiffe_ankunft.gd:Linie",
	"schiffe/schiffe_kai.gd:Linie",
	"schiffe/schiffe_lesesicht.gd:Linie",
	"schiffe/schiffe_zuteilung.gd:Linie",
	"schiffe/schiffszahl_pruefung.gd:Linie",
	# engpass/035 (Zahl 4 statt `SchiffeLesesicht.am_kai()`) ist kein Klassenbezug: der Scan sieht ihn
	# nicht, also gibt es keinen Eintrag.
]

var _regex_zeichenkette: RegEx


func before_test() -> void:
	_regex_zeichenkette = RegEx.new()
	assert_int(_regex_zeichenkette.compile("&?\"(?:[^\"\\\\]|\\\\.)*\"|&?'(?:[^'\\\\]|\\\\.)*'")).is_equal(OK)


## Liefert die Code-Teile einer Zeile: ohne Zeichenketten, ohne Kommentar.
func _code(zeile: String) -> String:
	var ohne: String = _regex_zeichenkette.sub(zeile, "\"\"", true)
	var stelle: int = ohne.find("#")
	return ohne if stelle < 0 else ohne.substr(0, stelle)


func _regex(muster: String) -> RegEx:
	var regex: RegEx = RegEx.new()
	assert_int(regex.compile(muster)).is_equal(OK)
	return regex


## Sammelt alle .gd-Dateien unter `pfad` rekursiv.
func _dateien(pfad: String) -> Array[String]:
	var ergebnis: Array[String] = []
	for datei: String in DirAccess.get_files_at(pfad):
		if datei.ends_with(".gd"):
			ergebnis.append(pfad.path_join(datei))
	for ordner: String in DirAccess.get_directories_at(pfad):
		ergebnis.append_array(_dateien(pfad.path_join(ordner)))
	return ergebnis


func _systeme() -> Array[String]:
	var ergebnis: Array[String] = []
	for system: String in DirAccess.get_directories_at(SYSTEME):
		ergebnis.append(system)
	ergebnis.sort()
	return ergebnis


## Klassenname -> System für jede `class_name` unter `src/systeme/`.
func _klassen_je_system() -> Dictionary:
	var namen: Dictionary = {}
	var regex: RegEx = _regex(KLASSE)
	for system: String in _systeme():
		for datei: String in _dateien(SYSTEME.path_join(system)):
			for zeile: String in FileAccess.get_file_as_string(datei).split("\n"):
				var m: RegExMatch = regex.search(_code(zeile))
				if m != null:
					namen[m.get_string(1)] = system
	return namen


## Fremde, nicht erlaubte Klassen im Text einer Datei von [param system] (jede einmal, sortiert).
func _verstoesse(system: String, text: String, klassen: Dictionary, erlaubt: Array) -> Array[String]:
	var gefunden: Dictionary = {}
	var bezeichner: RegEx = _regex(BEZEICHNER)
	for zeile: String in text.split("\n"):
		for m: RegExMatch in bezeichner.search_all(_code(zeile)):
			var klasse: String = m.get_string()
			if not klassen.has(klasse) or klassen[klasse] == system:
				continue
			if klasse.ends_with(LESESICHT_ENDUNG) or erlaubt.has(klasse):
				continue
			gefunden[klasse] = true
	var ergebnis: Array[String] = []
	for klasse: String in gefunden:
		ergebnis.append(klasse)
	ergebnis.sort()
	return ergebnis


## Alle Treffer des Quelltexts als "<system>/<datei>:<Klasse>".
func _alle_treffer() -> Array[String]:
	var klassen: Dictionary = _klassen_je_system()
	var treffer: Array[String] = []
	for system: String in _systeme():
		var wurzel: String = SYSTEME.path_join(system)
		var erlaubt: Array = ERLAUBT.get(system, [])
		for datei: String in _dateien(wurzel):
			var relativ: String = datei.trim_prefix(wurzel + "/")
			for klasse: String in _verstoesse(system, FileAccess.get_file_as_string(datei), klassen, erlaubt):
				treffer.append("%s/%s:%s" % [system, relativ, klasse])
	return treffer


## Treffer, die keine Ausnahme deckt.
func _neue(treffer: Array[String], ausnahmen: Array[String]) -> Array[String]:
	var ergebnis: Array[String] = []
	for eintrag: String in treffer:
		if not ausnahmen.has(eintrag):
			ergebnis.append(eintrag)
	return ergebnis


## Ausnahmen, die im Code nicht mehr vorkommen (die Liste schrumpft nur).
func _veraltete(treffer: Array[String], ausnahmen: Array[String]) -> Array[String]:
	var ergebnis: Array[String] = []
	for eintrag: String in ausnahmen:
		if not treffer.has(eintrag):
			ergebnis.append(eintrag)
	return ergebnis


func test_ac1_ac3_keine_neue_fremde_klasse_ausser_ausnahmeliste() -> void:
	# AC-1, AC-3: jede Abweichung außerhalb der Ausnahmeliste macht den Test rot.
	assert_array(_neue(_alle_treffer(), AUSNAHMEN)).is_empty()


func test_ac4_ausnahmeliste_enthaelt_nur_noch_vorkommende_eintraege() -> void:
	# AC-4: ein Eintrag ohne Treffer im Code (behoben) muss aus der Liste verschwinden.
	assert_array(_veraltete(_alle_treffer(), AUSNAHMEN)).is_empty()


func test_ac4_gegenprobe_nicht_mehr_vorkommender_eintrag_ist_veraltet() -> void:
	var treffer: Array[String] = ["fracht/fracht.gd:Linie"]
	var ausnahmen: Array[String] = ["fracht/fracht.gd:Linie", "fracht/laden.gd:Posten"]
	assert_array(_veraltete(treffer, ausnahmen)).is_equal(["fracht/laden.gd:Posten"])
	assert_array(_veraltete(treffer, ["fracht/fracht.gd:Linie"] as Array[String])).is_empty()


func test_ac1_gegenprobe_scan_schlaegt_an() -> void:
	# Probe ohne Ausnahme: konkrete fremde Klasse trifft, Api, Lesesicht, eigene Klasse,
	# Kommentar und Zeichenkette treffen nicht.
	var klassen: Dictionary = {"Linie": "liniennetz", "FrachtApi": "fracht", "LiniennetzLesesicht": "liniennetz",
			"Posten": "schiffe", "Eigen": "fracht"}
	var text: String = "var a: Linie = null\nvar b: FrachtApi\nvar c: LiniennetzLesesicht\nvar d: Eigen\n# Posten\nvar e: String = \"Posten\"\n"
	assert_array(_verstoesse("fracht", text, klassen, ["FrachtApi"])).is_equal(["Linie"])
	assert_array(_verstoesse("schiffe", text, klassen, [])).is_equal(["Eigen", "FrachtApi", "Linie"])


func test_ac2_jedes_system_hat_eine_liste_und_listen_nennen_nur_fremde_klassen() -> void:
	var klassen: Dictionary = _klassen_je_system()
	for system: String in _systeme():
		assert_bool(ERLAUBT.has(system)).is_true()
		for klasse: String in ERLAUBT[system]:
			assert_bool(klassen.has(klasse) and klassen[klasse] != system).is_true()
	for system: String in ERLAUBT:
		assert_bool(_systeme().has(system)).is_true()


func test_scan_deckt_alle_systeme_ab() -> void:
	# Schutz gegen einen leeren Scan.
	assert_int(_systeme().size()).is_greater_equal(7)
	assert_int(_klassen_je_system().size()).is_greater_equal(100)
	assert_bool(_alle_treffer().is_empty()).is_false()
