## Prüft Platzwahl, beide Plätze ungültig und Schreibfehler (Story 029): AC-41, AC-42 und AC-75.
## Der Fake-Speicher entscheidet über "gültig"; die echte Kodierung gehört dem Spielstand.
extends GdUnitTestSuite

var _speicher: FakeSpeicher
var _laden: Laden


func before_test() -> void:
	_speicher = FakeSpeicher.new()
	_laden = Laden.new(_speicher)


func _kopf(spielzeit: int) -> PlatzKopf:
	var kopf: PlatzKopf = PlatzKopf.new()
	kopf.spielzeit_s = spielzeit
	return kopf


func _kommando(art: StringName) -> Kommando:
	var kommando: Kommando = Kommando.new()
	kommando.art = art
	return kommando


# Zwei bestätigte Plätze: A (Spielzeit 100), dann B (Spielzeit 200).
func _zwei_plaetze() -> void:
	_laden.platz_sichern({"x": [1]}, _kopf(100), 0)
	_laden.platz_sichern({"x": [2]}, _kopf(200), 0)


func test_laden_gegenprobe_ohne_fehler_waehlt_neuesten_platz() -> void:
	_zwei_plaetze()
	_laden.starten(null)
	assert_bool(_laden.bereit()).is_true()
	assert_str(String(_laden.ergebnis().code)).is_equal("L1")
	assert_int(_speicher.platz_nummer(_speicher.gewaehlter_platz())).is_equal(2)
	assert_bool(_laden.nicht_gesichert()).is_false()


func test_ac41_neuester_platz_beschaedigt_laedt_aelteren_gueltigen() -> void:
	_zwei_plaetze()
	_speicher.platz_beschaedigen(&"B")
	_laden.starten(null)
	assert_bool(_laden.bereit()).is_true()
	assert_str(String(_speicher.gewaehlter_platz())).is_equal("A")
	assert_int(_speicher.platz_nummer(&"A")).is_equal(1)


func test_ac41_schreibfehler_laesst_anderen_platz_und_nicht_gesichert_bis_erfolg() -> void:
	_laden.platz_sichern({"x": [1]}, _kopf(100), 0)
	var bytes_a: PackedByteArray = _speicher.platz_bytes(&"A")
	_speicher.modus_einmal(FakeSpeicher.Aufruf.PLATZ, FakeSpeicher.Modus.SCHEITERN)
	_laden.platz_sichern({"x": [2]}, _kopf(200), 0)
	assert_bool(_laden.nicht_gesichert()).is_true()
	assert_bool(_speicher.platz_bytes(&"A") == bytes_a).is_true()
	assert_bool(_speicher.platz_gueltig(&"A")).is_true()
	_laden.platz_sichern({"x": [3]}, _kopf(300), 0)
	assert_bool(_laden.nicht_gesichert()).is_false()


func test_ac41_verspaetete_antwort_setzt_nicht_gesichert_erst_bei_antwort() -> void:
	_speicher.modus_einmal(FakeSpeicher.Aufruf.PLATZ, FakeSpeicher.Modus.NIE_ANTWORTEN)
	_laden.platz_sichern({"x": [1]}, _kopf(100), 0)
	assert_bool(_laden.nicht_gesichert()).is_false()
	_speicher.modus_einmal(FakeSpeicher.Aufruf.PLATZ, FakeSpeicher.Modus.WOANDERS_GEOEFFNET)
	_laden.platz_sichern({"x": [2]}, _kopf(200), 0)
	assert_bool(_laden.nicht_gesichert()).is_true()


func test_ac42_beide_plaetze_ungueltig_bleibt_in_laden_und_bytegleich() -> void:
	_zwei_plaetze()
	_speicher.platz_beschaedigen(&"A")
	_speicher.platz_beschaedigen(&"B")
	var a: PackedByteArray = _speicher.platz_bytes(&"A")
	var b: PackedByteArray = _speicher.platz_bytes(&"B")
	var platz_aufrufe: int = _speicher.aufrufe(FakeSpeicher.Aufruf.PLATZ)
	_laden.starten(null)
	assert_bool(_laden.bereit()).is_false()
	assert_bool(_laden.ohne_platz()).is_true()
	assert_str(String(_laden.ergebnis().code)).is_equal("L6")
	assert_bool(_speicher.platz_bytes(&"A") == a).is_true()
	assert_bool(_speicher.platz_bytes(&"B") == b).is_true()
	assert_int(_speicher.aufrufe(FakeSpeicher.Aufruf.PLATZ)).is_equal(platz_aufrufe)
	assert_int(_speicher.aufrufe(FakeSpeicher.Aufruf.ANLEGEN)).is_equal(0)


func test_ac42_neue_welt_nur_nach_bestaetigung() -> void:
	_zwei_plaetze()
	_speicher.platz_beschaedigen(&"A")
	_speicher.platz_beschaedigen(&"B")
	_laden.starten(null)
	assert_bool(_laden.neue_welt_erlaubt()).is_false()
	assert_bool(_laden.neue_welt_bestaetigen()).is_true()
	assert_bool(_laden.neue_welt_erlaubt()).is_true()
	assert_int(_speicher.aufrufe(FakeSpeicher.Aufruf.ANLEGEN)).is_equal(0)


func test_ac42_gegenprobe_bestaetigung_ohne_fehlerfall_wirkt_nicht() -> void:
	_zwei_plaetze()
	_laden.starten(null)
	assert_bool(_laden.neue_welt_bestaetigen()).is_false()
	assert_bool(_laden.neue_welt_erlaubt()).is_false()


func test_ac75_zweiter_platz_unbestaetigt_behaelt_journal() -> void:
	_speicher.journal_anhaengen(0, _kommando(&"t_a"))
	_speicher.journal_anhaengen(1, _kommando(&"t_b"))
	_laden.platz_sichern({"x": [1]}, _kopf(100), 2)
	assert_int(_speicher.journal_anzahl()).is_equal(2)
	_speicher.modus_einmal(FakeSpeicher.Aufruf.PLATZ, FakeSpeicher.Modus.NIE_ANTWORTEN)
	_laden.platz_sichern({"x": [2]}, _kopf(200), 2)
	assert_int(_speicher.journal_anzahl()).is_equal(2)
	assert_int(_speicher.aufrufe(FakeSpeicher.Aufruf.KUERZEN)).is_equal(0)


func test_ac75_zweiter_platz_scheitert_behaelt_journal_bis_beide_bestaetigt() -> void:
	_speicher.journal_anhaengen(0, _kommando(&"t_a"))
	_laden.platz_sichern({"x": [1]}, _kopf(100), 1)
	_speicher.modus_einmal(FakeSpeicher.Aufruf.PLATZ, FakeSpeicher.Modus.SCHEITERN)
	_laden.platz_sichern({"x": [2]}, _kopf(200), 1)
	assert_int(_speicher.journal_anzahl()).is_equal(1)
	_laden.platz_sichern({"x": [3]}, _kopf(300), 1)
	assert_int(_speicher.journal_anzahl()).is_equal(0)
	assert_int(_laden.gekuerzt_bis()).is_equal(1)


func test_ac75_gegenprobe_beide_bestaetigt_kuerzt_sofort() -> void:
	_speicher.journal_anhaengen(0, _kommando(&"t_a"))
	_laden.platz_sichern({"x": [1]}, _kopf(100), 1)
	assert_int(_speicher.journal_anzahl()).is_equal(1)
	_laden.platz_sichern({"x": [2]}, _kopf(200), 1)
	assert_int(_speicher.journal_anzahl()).is_equal(0)
