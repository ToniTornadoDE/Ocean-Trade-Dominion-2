## Test-Messung Story 011, AC-3 (GDD `test-messung.md` Regeln 2 und 12): Das Menü Spielstand führt „Messung teilen“
## nur bei `messung_aktiv`, zwischen Importieren und Neue Welt.
extends GdUnitTestSuite

const MELDUNGEN: String = "res://assets/data/darstellung/spielstand_meldungen.json"
const TEXTE: String = "res://assets/data/darstellung/messung_teilen.json"


## Lesesicht mit gesteuertem Sicherungsstatus.
class SteuerSicht extends SpielstandLesesicht:
	var status: SpeicherStatus.Wert = SpeicherStatus.Wert.GESICHERT

	func _status() -> SpeicherStatus.Wert:
		return status


var _sicht: SteuerSicht
var _menue: MenueSpielstand
var _gewaehlt: Array[StringName] = []


func before_test() -> void:
	var umgebung: SpeicherUmgebung = SpeicherUmgebung.new(FakeAdapter.new(), AuftragsZaehler.new())
	umgebung.pruefen()
	_sicht = SteuerSicht.new(umgebung, null, KernStatus.new())
	_menue = auto_free(MenueSpielstand.new())
	add_child(_menue)
	_menue.einrichten(_sicht, SpielstandMeldungenWerte.aus_text(FileAccess.get_file_as_string(MELDUNGEN)))
	_menue.messung_werte_setzen(MessungTeilenWerte.aus_text(FileAccess.get_file_as_string(TEXTE)))
	_gewaehlt = []
	_menue.eintrag_gewaehlt.connect(func(e: StringName) -> void: _gewaehlt.append(e))


func test_ac3_ohne_messung_aktiv_fehlt_der_eintrag() -> void:
	_sicht.messung_aktiv = false

	_menue.aufbauen(false)
	_menue.tippen(&"messung_teilen")

	assert_array(_menue.eintraege()).contains_exactly([&"exportieren", &"importieren", &"neue_welt"])
	assert_array(_gewaehlt).is_empty()


func test_mit_messung_aktiv_steht_der_eintrag_vor_neue_welt() -> void:
	_sicht.messung_aktiv = true

	_menue.aufbauen(false)

	assert_array(_menue.eintraege()).contains_exactly(
			[&"exportieren", &"importieren", &"messung_teilen", &"neue_welt"])
	var k: Button = _menue.knopf(&"messung_teilen")
	assert_str((k.get_node("Zeilen/Titel") as Label).text).is_equal("Messung teilen")
	assert_str((k.get_node("Zeilen/Untertitel") as Label).text).is_equal("Für die Testauswertung")
	assert_str(k.accessibility_name).is_equal("Messung teilen, Für die Testauswertung")
	assert_float(k.custom_minimum_size.y).is_greater_equal(48.0)


func test_der_tipp_meldet_den_eintrag_ohne_rueckfrage() -> void:
	_sicht.messung_aktiv = true
	_menue.aufbauen(false)

	_menue.knopf(&"messung_teilen").pressed.emit()

	assert_array(_gewaehlt).contains_exactly([&"messung_teilen"])


# UR15 sperrt nur die vier Einträge des Spielstands; die Messung liegt im Speicher und lässt sich weiter teilen.
func test_ohne_speicher_bleibt_messung_teilen_offen() -> void:
	_sicht.messung_aktiv = true
	_sicht.status = SpeicherStatus.Wert.OHNE_SPEICHER

	_menue.aufbauen(false)

	assert_bool(_menue.knopf(&"messung_teilen").disabled).is_false()
	assert_bool(_menue.knopf(&"exportieren").disabled).is_true()
	assert_bool(_sicht.eintrag_oeffnet(&"messung_teilen")).is_true()
