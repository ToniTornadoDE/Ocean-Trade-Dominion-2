## EO Story 021: Hinweisband und Menü Spielstand (AC-31, GDD Regeln 8 und 21). Das Band liest die echte
## [SpielstandLesesicht] (Vorrang der Bänder), nur ihr Sicherungsstatus ist gesteuert. Tipps laufen als echte
## Maus-Ereignisse über den Viewport; das Öffnen als Ebene 1 oder 2 läuft über den echten [SheetStapel].
extends GdUnitTestSuite

## Kopie von `assets/data/darstellung/hinweisband.json` als Fixture (kein Datei-I/O im Test).
const HINWEISBAND: String = """{"baender": {"probe_im_browser": "Probe im Browser", "nicht_gesichert": "Nicht gesichert",
"speicher_voll": "Speicher voll · Exportieren", "speichern_nicht_moeglich": "Speichern nicht möglich"},
"grund": "#184C58", "kante": "#648084", "kante_px": 1, "druck_grund": "#0C3440", "druck_kante": "#ECE4D4",
"druck_kante_px": 2, "schrift": "#ECE4D4", "schrift_groesse": 13, "pfeil": "›", "pille_hoehe": 32,
"treffer_hoehe": 44, "rand": 16, "radius": 16, "oben": 47, "hintergrund": "#0C3440"}"""
## Auszug von `assets/data/darstellung/spielstand_meldungen.json` mit allen Pflichtfeldern.
const MELDUNGEN: String = """{"grund_texte": {"nicht_gesichert": "Nicht gesichert. Neues seit der letzten Sicherung fehlt noch.",
"speicher_voll": "Speicher voll. Neues wird nicht gesichert.", "speichern_nicht_moeglich": "Speichern nicht möglich.",
"ohne_speicher": "In diesem Fenster wird nichts gesichert.", "datei_beschaedigt": "Datei beschädigt.",
"bitte_aktualisieren": "Bitte aktualisieren.", "schon_geladen": "Schon geladen."},
"sperren": {"sichern_haengt": {"titel": "a", "text": "b"}, "woanders_geoeffnet": {"titel": "c", "text": "d"}},
"sperre_aktionen": {"exportieren": "Exportieren", "neu_laden": "Neu laden"},
"eintraege_fehlen": {"titel": "t", "text": "x", "knopf": "k"},
"vergleich": {"diese_welt": "1", "import": "2", "aelter": "3", "unbekannt": "4", "zuerst_exportieren": "5",
"streifen_frage": "6", "streifen_folge": "7", "streifen_unumkehrbar": "8", "abbrechen": "9", "ersetzen": "10",
"einheit_tag": "Tag", "einheit_tage": "Tage", "einheit_stunden": "h", "import_titel": "11", "import_hinweis": "12",
"import_datei": "13", "import_text": "14", "trenner": "15", "pfeil": "16"},
"sheet": {"titel": "s", "text": "s", "knopf": "s"},
"eintraege": {"exportieren": "Exportieren", "importieren": "Importieren", "neue_welt": "Neue Welt",
"import_link": "Spielstand importieren"},
"schrift": "#ECE4D4", "grund": "#184C58", "kante": "#648084", "scrim": "#000000", "hintergrund": "#0C3440",
"titel_groesse": 28, "text_groesse": 15, "knopf_hoehe": 48, "rand": 16, "radius": 16, "gesperrt_deckkraft": 0.4}"""
## Bild von `EO_REF` mit Safe Area oben wie im Safari-Tab (GDD Fixtures).
const BILD: Dictionary = {"b": 390.0, "h": 844.0, "safe_o": 47.0, "safe_u": 34.0}
## Mindesthöhe der Trefferfläche (Regel 1, AC-31) und gesperrter Rand oben mit Band (Karte `rand_oben_band`).
const TREFFER_MIN: float = 44.0
const RAND_OBEN_BAND: float = 44.0


## Lesesicht mit gesteuertem Sicherungsstatus; Vorrang und Tipp-Regel bleiben die echten.
class SteuerSicht extends SpielstandLesesicht:
	var status: SpeicherStatus.Wert = SpeicherStatus.Wert.GESICHERT

	func _status() -> SpeicherStatus.Wert:
		return status


var _sicht: SteuerSicht
var _band: Hinweisband
var _menue: MenueSpielstand
var _stapel: SheetStapel
var _bild: SubViewport


func before_test() -> void:
	var umgebung: SpeicherUmgebung = SpeicherUmgebung.new(FakeAdapter.new(), AuftragsZaehler.new())
	umgebung.pruefen()
	_sicht = SteuerSicht.new(umgebung, null, KernStatus.new())
	_bild = auto_free(SubViewport.new())
	_bild.size = Vector2i(int(BILD["b"]), int(BILD["h"]))
	add_child(_bild)
	_band = Hinweisband.new()
	_bild.add_child(_band)
	_band.einrichten(_sicht, HinweisbandWerte.aus_text(HINWEISBAND))
	_band.bild_setzen(BILD)
	_menue = MenueSpielstand.new()
	_bild.add_child(_menue)
	_menue.einrichten(_sicht, SpielstandMeldungenWerte.aus_text(MELDUNGEN))
	_stapel = SheetStapel.new(OberflaecheMasse.new(), BILD, float(BILD["safe_o"]) + RAND_OBEN_BAND)
	# Einhängen wie in der Oberfläche: Band öffnet Ebene 1, Kontor → Spielstand setzt Ebene 2 auf.
	_band.menue_gewuenscht.connect(func(_grund: StringName) -> void:
		_stapel.oeffnen(MenueSpielstand.sheet())
		_menue.aufbauen(true))


# AC-31: Probe im Tab, Trefferfläche ≥ 44 dp, unter der Safe Area, ganz über kf_oben
func test_band_probe_im_tab_hat_44_dp_trefferflaeche_unter_safe_area_ueber_kf_oben() -> void:
	_band.aktualisieren(true)
	await _layout()

	var kf_oben: float = float(BILD["safe_o"]) + RAND_OBEN_BAND
	assert_str(String(_band.band())).is_equal("probe_im_browser")
	assert_str(_band.band_text()).is_equal("Probe im Browser")
	assert_bool(_band.steht()).is_true()
	assert_float(_band.size.y).is_greater_equal(TREFFER_MIN)
	assert_float(_band.position.y).is_greater_equal(float(BILD["safe_o"]))
	assert_float(_band.position.y + _band.size.y).is_less_equal(kf_oben)
	assert_float(_band.unterkante()).is_less_equal(kf_oben)


# AC-31: Tipp auf das Band öffnet das Menü Spielstand als Ebene 1
func test_tipp_auf_band_oeffnet_menue_spielstand_als_ebene_1() -> void:
	_band.aktualisieren(true)
	await _layout()

	await _tippen(_band)

	assert_int(_stapel.tiefe()).is_equal(1)
	assert_str(String(_stapel.oben().art)).is_equal(String(Oberflaeche.SPIELSTAND))
	assert_bool(_menue.aus_band()).is_true()
	assert_array(_menue.eintraege()).contains_exactly([&"exportieren", &"importieren", &"neue_welt"])


# AC-31: dasselbe Menü öffnet über Kontor → Spielstand (Ebene 2), ohne Grund-Zeile
func test_kontor_spielstand_oeffnet_dasselbe_menue_als_ebene_2() -> void:
	_stapel.oeffnen(Sheet.new(Oberflaeche.KONTOR))

	_stapel.aufsetzen(MenueSpielstand.sheet())
	_menue.aufbauen(false)

	assert_int(_stapel.tiefe()).is_equal(2)
	assert_str(String(_stapel.oben().art)).is_equal(String(Oberflaeche.SPIELSTAND))
	assert_bool(_stapel.oben().ebene_2).is_true()
	assert_str(_menue.grund_text()).is_equal("")
	assert_array(_menue.eintraege()).contains_exactly([&"exportieren", &"importieren", &"neue_welt"])


# AC-31: Nicht gesichert und Probe zugleich: nur „Nicht gesichert“
func test_nicht_gesichert_und_probe_zugleich_zeigt_nur_nicht_gesichert() -> void:
	_sicht.status = SpeicherStatus.Wert.NICHT_GESICHERT

	_band.aktualisieren(true)

	assert_str(String(_band.band())).is_equal("nicht_gesichert")
	assert_str(_band.band_text()).is_equal("Nicht gesichert")


# AC-31: Tipp öffnet das Menü, dessen Kopf den Grund des Bands nennt
func test_tipp_auf_nicht_gesichert_menue_kopf_nennt_grund_des_bands() -> void:
	_sicht.status = SpeicherStatus.Wert.NICHT_GESICHERT
	_band.aktualisieren(true)
	await _layout()

	await _tippen(_band)

	assert_int(_stapel.tiefe()).is_equal(1)
	assert_str(String(_menue.grund())).is_equal("nicht_gesichert")
	assert_str(_menue.grund_text()).is_equal("Nicht gesichert. Neues seit der letzten Sicherung fehlt noch.")


# AC-31: Speicher voll kommt hinzu: Text tauscht ohne Bewegung (W1, SP1)
func test_speicher_voll_dazu_tauscht_text_ohne_bewegung() -> void:
	_sicht.status = SpeicherStatus.Wert.NICHT_GESICHERT
	_band.aktualisieren(true)
	await _layout()
	var oben_vorher: float = _band.position.y
	var hoehe_vorher: float = _band.size.y

	_sicht.status = SpeicherStatus.Wert.SPEICHER_VOLL
	_band.aktualisieren(true)

	assert_str(_band.band_text()).is_equal("Speicher voll · Exportieren")
	assert_float(_band.position.y).is_equal(oben_vorher)
	assert_float(_band.size.y).is_equal(hoehe_vorher)
	assert_int(get_tree().get_processed_tweens().size()).is_equal(0)


# Regel 21 (EI-UX-OQ-14): ohne Welt bewirkt ein Tipp auf das Band nichts
func test_ohne_welt_tipp_auf_band_bewirkt_nichts() -> void:
	_band.aktualisieren(false)
	await _layout()

	await _tippen(_band)

	assert_bool(_band.steht()).is_true()
	assert_bool(_stapel.leer()).is_true()


# Implementation Notes: „Neue Welt“ öffnet den Bestätigungsstreifen, Exportieren wirkt direkt
func test_neue_welt_fordert_bestaetigung_exportieren_wird_gewaehlt() -> void:
	_menue.aufbauen(false)
	var bestaetigt: Array[StringName] = []
	var gewaehlt: Array[StringName] = []
	_menue.bestaetigung_gewuenscht.connect(func(e: StringName) -> void: bestaetigt.append(e))
	_menue.eintrag_gewaehlt.connect(func(e: StringName) -> void: gewaehlt.append(e))

	_menue.knopf(&"neue_welt").pressed.emit()
	_menue.knopf(&"exportieren").pressed.emit()

	assert_array(bestaetigt).contains_exactly([&"neue_welt"])
	assert_array(gewaehlt).contains_exactly([&"exportieren"])
	assert_float(_menue.knopf(&"exportieren").custom_minimum_size.y).is_greater_equal(TREFFER_MIN)


# Ohne Band steht nichts und kein Tipp wirkt (App: kein „Probe im Browser“)
func test_ohne_band_ist_das_band_unsichtbar() -> void:
	var app: FakeAdapter = FakeAdapter.new()
	app.ist_app = true
	var umgebung: SpeicherUmgebung = SpeicherUmgebung.new(app, AuftragsZaehler.new())
	umgebung.pruefen()
	_band.einrichten(SteuerSicht.new(umgebung, null, KernStatus.new()), HinweisbandWerte.aus_text(HINWEISBAND))

	_band.aktualisieren(true)

	assert_bool(_band.steht()).is_false()
	assert_str(_band.band_text()).is_equal("")


func _layout() -> void:
	await get_tree().process_frame
	await get_tree().process_frame


# Echter Tipp: Maustaste in der Mitte von [param ziel] drücken und lösen.
func _tippen(ziel: Control) -> void:
	for gedrueckt: bool in [true, false]:
		var e: InputEventMouseButton = InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_LEFT
		e.pressed = gedrueckt
		e.position = ziel.get_global_rect().get_center()
		e.global_position = e.position
		_bild.push_input(e)
	await get_tree().process_frame
