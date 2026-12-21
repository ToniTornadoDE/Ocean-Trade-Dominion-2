## Prüft den Geräte-Speicher in [WebPlattform] mit dem Fake der Brücke (web-plattform/008, AC-1, AC-2; ADR-0009 §8,
## Ausnahme im Control-Manifest). Den Weg über `localStorage` prüft der Chromium-Lauf (Evidence web-plattform-008).
extends GdUnitTestSuite

const SCHLUESSEL: String = "otd.geraet.v1"
const WERT: String = "{\"v\":1,\"bewegung_reduzieren\":\"an\",\"textgroesse\":150}"

var _bruecke: FakePlattformBruecke
var _p: WebPlattform


func before_test() -> void:
	_bruecke = FakePlattformBruecke.new()
	_p = WebPlattform.new(_bruecke, func() -> float: return 390.0)


func test_geschriebener_wert_ist_wieder_lesbar() -> void:
	# Act
	var ok: bool = _p.geraet_schreiben(SCHLUESSEL, WERT)
	# Assert
	assert_bool(ok).is_true()
	assert_str(_p.geraet_lesen(SCHLUESSEL)).is_equal(WERT)


func test_fehlender_eintrag_liefert_leer() -> void:
	assert_str(_p.geraet_lesen(SCHLUESSEL)).is_equal("")


func test_werfender_speicher_liefert_false_und_leer() -> void:
	# Arrange
	_bruecke.speicher_wirft = true
	# Act / Assert
	assert_bool(_p.geraet_schreiben(SCHLUESSEL, WERT)).is_false()
	assert_str(_p.geraet_lesen(SCHLUESSEL)).is_equal("")


func test_anderer_schluessel_wird_abgelehnt_ohne_den_speicher_zu_beruehren() -> void:
	# Act
	var ok: bool = _p.geraet_schreiben("otd.platz.1", WERT)
	var gelesen: String = _p.geraet_lesen("otd.platz.1")
	# Assert
	assert_bool(ok).is_false()
	assert_str(gelesen).is_equal("")
	assert_str(_bruecke.geraet_lesen_roh("otd.platz.1")).is_equal("")


func test_text_wird_unveraendert_gespeichert() -> void:
	# Der Adapter prüft das JSON nicht; Vorgaben und Gültigkeit liegen bei der Oberfläche.
	_p.geraet_schreiben(SCHLUESSEL, "kein json")
	assert_str(_p.geraet_lesen(SCHLUESSEL)).is_equal("kein json")


## AC-2 (strukturell): Der Schlüssel des Geräte-Speichers steht nur in [WebPlattform]; kein Teil des Spielstands
## (`SpeicherPort`, IndexedDB-Adapter, Export, Welt-Datei) kennt ihn, und [WebPlattform] kennt keinen `SpeicherPort`.
func test_geraete_speicher_ist_vom_spielstand_getrennt() -> void:
	var treffer: Array[String] = []
	_suchen("res://src", treffer)
	assert_array(treffer).is_equal(["res://src/host/web_plattform.gd"])
	var adapter: String = FileAccess.get_file_as_string("res://src/host/web_plattform.gd")
	assert_bool(adapter.contains("SpeicherPort")).is_false()


func _suchen(ordner: String, treffer: Array[String]) -> void:
	for datei: String in DirAccess.get_files_at(ordner):
		if datei.ends_with(".gd") or datei.ends_with(".js"):
			var pfad: String = ordner.path_join(datei)
			if FileAccess.get_file_as_string(pfad).contains(SCHLUESSEL):
				treffer.append(pfad)
	for unter: String in DirAccess.get_directories_at(ordner):
		_suchen(ordner.path_join(unter), treffer)
