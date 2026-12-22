## [HostSpielstandAblauf]: Export, Import und „Neue Welt“ aus der Oberfläche (GDD Spielstand Regeln 1, 15 bis 17, AC-14, AC-29;
## Reederei-Identität Regel 7, AC-13; UX-Spec `spielstand.md` SL3 A, SP3). Ersetzt wird nur nach der Bestätigung; „Abbrechen“
## lässt Plätze, Journal und Generation bytegleich. Fake-Speicher, Stub-Einstieg.
extends GdUnitTestSuite

const ALT_NUMMER: int = 7
const VERSATZ_S: int = 3600


## Einstieg-Seite: zählt, was der Ablauf auslöst.
class StubNeueWelt extends RefCounted:
	var erlaubt: bool = true
	var geoeffnet: int = 0
	var bestaetigt: int = 0
	var gegruendet: Array = []

	func oeffnen() -> bool:
		geoeffnet += 1
		return erlaubt

	func streifen_bestaetigt() -> bool:
		bestaetigt += 1
		return true

	func gruenden(name: String, hausfarbe: StringName, heimathafen: int) -> bool:
		gegruendet.append([name, hausfarbe, heimathafen])
		return true


var _fake: FakeAdapter
var _merker: HostMerkAdapter
var _spielstand: Spielstand
var _ablauf: HostSpielstandAblauf
var _neue_welt: StubNeueWelt
var _neu_geladen: int
var _gezeigt: Array


func before_test() -> void:
	_fake = FakeAdapter.new()
	_merker = HostMerkAdapter.new(_fake)
	_spielstand = Spielstand.new()
	_neue_welt = StubNeueWelt.new()
	_neu_geladen = 0
	_gezeigt = []
	var weg: HostImport = HostImport.new(_spielstand, _merker, func() -> Array: return ErsetzenAufbau.systeme(),
			func() -> Dictionary: return ErsetzenAufbau.quellen(), func() -> void: _neu_geladen += 1, _merker.lokaler_stand)
	_ablauf = HostSpielstandAblauf.new(weg, _merker, StFixture.uhr(), func() -> int: return VERSATZ_S)
	_ablauf.neue_welt_binden(_neue_welt.oeffnen, _neue_welt.streifen_bestaetigt, _neue_welt.gruenden)
	_ablauf.export_zeigen.connect(func(name: String, roh: bool, zeichen: int, zeit: int, spielzeit: int) -> void:
		_gezeigt.append([&"export", name, roh, zeichen, zeit, spielzeit]))
	_ablauf.import_zeigen.connect(func(grund: StringName) -> void: _gezeigt.append([&"import", grund]))
	_ablauf.vergleich_zeigen.connect(func(_p: ImportPruefung) -> void: _gezeigt.append([&"vergleich"]))
	_ablauf.streifen_zeigen.connect(func(_n: String, _f: StringName, _h: int) -> void: _gezeigt.append([&"streifen"]))
	_ablauf.blatt_zurueck.connect(func() -> void: _gezeigt.append([&"blatt"]))
	_ablauf.schliessen.connect(func() -> void: _gezeigt.append([&"zu"]))


func _welt_anlegen(bytes: PackedByteArray = PackedByteArray()) -> void:
	var kopf: PlatzFormat.Kopf = StFixture.kopf()
	kopf.sicherungsnummer = ALT_NUMMER
	kopf.generation = 0
	var platz: PackedByteArray = bytes
	if platz.is_empty():
		platz = PlatzFormat.bauen(kopf, StFixture.abschnitte_mit_kern(), StFixture.uhr()).bytes
	_merker.schreiben(500, AdapterFormat.STORE_PLAETZE, "A".to_utf8_buffer(), platz, 0)


## Alles, was im Speicher liegt, als ein Wert zum Vergleichen.
func _speicherabbild() -> Array:
	var abbild: Array = []
	for store: StringName in [AdapterFormat.STORE_PLAETZE, AdapterFormat.STORE_JOURNAL, AdapterFormat.STORE_KLEIN]:
		var leser: Array = []
		var horcher: Callable = func(_id: int, _e: StringName, daten: PackedByteArray) -> void: leser.append(daten)
		_fake.fertig.connect(horcher)
		_fake.lesen_alle(9000, store)
		_fake.fertig.disconnect(horcher)
		abbild.append(leser)
	return abbild


func _arten() -> Array:
	return _gezeigt.map(func(e: Array) -> StringName: return e[0])


# Export

func test_exportieren_zeigt_dateiname_und_zeichenzahl_des_gemerkten_stands() -> void:
	_welt_anlegen()

	_ablauf.eintrag_gewaehlt(SpielstandLesesicht.EINTRAG_EXPORTIEREN)

	assert_array(_gezeigt).is_equal([[&"export", "otd-2026-12-13.otd", false, _ablauf.export_text().length(),
			StFixture.UHR_SEKUNDE, StFixture.kopf().spielzeit - StFixture.kopf().gruendungszeit]])
	assert_array(_ablauf.export_block().slice(0, 4)).is_equal(SpielstandExport.KENNUNG)


func test_exportieren_ohne_gueltigen_platz_bietet_den_rohexport() -> void:
	_welt_anlegen(PackedByteArray([1, 2, 3]))

	_ablauf.eintrag_gewaehlt(SpielstandLesesicht.EINTRAG_EXPORTIEREN)

	assert_str(_gezeigt[0][1]).is_equal("otd-roh-2026-12-13.otd")
	assert_bool(_gezeigt[0][2]).is_true()


# Import

func test_import_bei_bestehender_welt_zeigt_den_vergleich_und_schreibt_nichts() -> void:
	_welt_anlegen()
	var vorher: Array = _speicherabbild()

	_ablauf.block_pruefen(ErsetzenAufbau.block(2))

	assert_array(_arten()).is_equal([&"vergleich"])
	assert_array(_speicherabbild()).is_equal(vorher)
	assert_int(_neu_geladen).is_equal(0)


func test_abbrechen_im_vergleich_aendert_nichts_auch_nicht_nach_spaeterem_ersetzen() -> void:
	_welt_anlegen()
	var vorher: Array = _speicherabbild()
	_ablauf.block_pruefen(ErsetzenAufbau.block(2))

	_ablauf.ersetzen_abbrechen()
	var danach: bool = _ablauf.ersetzen_bestaetigen()

	assert_bool(danach).is_false()
	assert_array(_speicherabbild()).is_equal(vorher)
	assert_int(_neu_geladen).is_equal(0)


func test_ersetzen_nach_bestaetigung_schreibt_und_laedt_neu() -> void:
	_welt_anlegen()
	_ablauf.block_pruefen(ErsetzenAufbau.block(2))

	assert_bool(_ablauf.ersetzen_bestaetigen()).is_true()

	assert_int(_neu_geladen).is_equal(1)


func test_import_bei_leerem_speicher_laedt_ohne_rueckfrage() -> void:
	_ablauf.block_pruefen(ErsetzenAufbau.block(2))

	assert_array(_arten()).not_contains([&"vergleich"])
	assert_int(_neu_geladen).is_equal(1)


func test_import_bei_beschaedigten_plaetzen_fragt_vorher() -> void:
	_welt_anlegen(PackedByteArray([1, 2, 3]))
	var vorher: Array = _speicherabbild()

	_ablauf.block_pruefen(ErsetzenAufbau.block(2))

	assert_array(_arten()).is_equal([&"vergleich"])
	assert_array(_speicherabbild()).is_equal(vorher)


func test_beschaedigter_text_zeigt_den_grund_und_aendert_nichts() -> void:
	_welt_anlegen()
	var vorher: Array = _speicherabbild()

	_ablauf.text_pruefen("kein Exporttext")

	assert_array(_gezeigt).is_equal([[&"import", &"datei_beschaedigt"]])
	assert_array(_speicherabbild()).is_equal(vorher)


func test_text_mit_umbruechen_und_leerraum_wird_gelesen() -> void:
	_welt_anlegen()
	var text: String = SpielstandExport.text_aus_block(ErsetzenAufbau.block(2))

	_ablauf.text_pruefen("  " + text.insert(20, "\n") + "\n")

	assert_array(_arten()).is_equal([&"vergleich"])


func test_der_eigene_export_ist_schon_geladen() -> void:
	_merker.schreiben(500, AdapterFormat.STORE_PLAETZE, "A".to_utf8_buffer(),
			ErsetzenAufbau.pruefung(0).platz.roh_bytes, 0)

	_ablauf.text_pruefen(_ablauf.export_text())

	assert_array(_gezeigt).is_equal([[&"import", &"schon_geladen"]])


# Neue Welt

func test_neue_welt_oeffnet_zuerst_das_blatt_und_gruendet_nicht() -> void:
	_ablauf.bestaetigung_gewuenscht(SpielstandLesesicht.EINTRAG_NEUE_WELT)

	assert_int(_neue_welt.geoeffnet).is_equal(1)
	assert_array(_neue_welt.gegruendet).is_empty()
	assert_array(_arten()).is_equal([&"zu"])


func test_gruenden_zeigt_den_streifen_und_gruendet_erst_nach_der_bestaetigung() -> void:
	_ablauf.gruenden_gewuenscht("Nordsee Linie", &"blau", 3)
	assert_array(_arten()).is_equal([&"streifen"])
	assert_array(_neue_welt.gegruendet).is_empty()

	assert_bool(_ablauf.neue_welt_bestaetigen()).is_true()

	assert_int(_neue_welt.bestaetigt).is_equal(1)
	assert_array(_neue_welt.gegruendet).is_equal([["Nordsee Linie", &"blau", 3]])


func test_abbrechen_im_streifen_bringt_das_blatt_zurueck_und_gruendet_nie() -> void:
	_welt_anlegen()
	var vorher: Array = _speicherabbild()
	_ablauf.gruenden_gewuenscht("Nordsee Linie", &"blau", 3)

	_ablauf.neue_welt_abbrechen()
	var danach: bool = _ablauf.neue_welt_bestaetigen()

	assert_bool(danach).is_false()
	assert_array(_arten()).is_equal([&"streifen", &"blatt"])
	assert_int(_neue_welt.bestaetigt).is_equal(0)
	assert_array(_neue_welt.gegruendet).is_empty()
	assert_array(_speicherabbild()).is_equal(vorher)


func test_doppelter_tipp_im_streifen_gruendet_einmal() -> void:
	_ablauf.gruenden_gewuenscht("Nordsee Linie", &"blau", 3)

	_ablauf.neue_welt_bestaetigen()
	_ablauf.neue_welt_bestaetigen()

	assert_int(_neue_welt.gegruendet.size()).is_equal(1)
