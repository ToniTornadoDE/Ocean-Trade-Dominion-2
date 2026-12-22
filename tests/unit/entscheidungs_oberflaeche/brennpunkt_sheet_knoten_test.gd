## EO Story 023 (Nachzug Beleg): Primärknopf, Feldnamen und Maße des Brennpunkt-Sheets ([EoBrennpunktSheetKnoten],
## [BrennpunktSheet]; GDD Entscheidungs-Oberfläche Regel 10, Regel 16, AC-44; Brennpunkte und Maßnahmen UI-Texte).
extends GdUnitTestSuite

const WEG_JSON: String = """{"sichern_verzug_ms": 100, "sichern_verzug_min_ms": 50, "sichern_verzug_max_ms": 300,
	"texte": {"eo_sichern": "Wird gesichert", "eo_gesetzt": "Maßnahme gesetzt"}}"""
const ZEILE_JSON: String = """{"zeile_h": 60, "zeile_zuwachs": 20, "rechnet_ab_ms": 150, "texte": {"prognose.stufe.plus": "Plus", "prognose.stufe.minus": "Minus", "prognose.stufe.klein": "klein", "prognose.stufe.mittel": "mittel", "prognose.stufe.gross": "groß", "prognose.stufe.kaum": "kaum Wirkung", "prognose.trenner": " · ", "prognose.vorlaeufig": "vorläufig", "prognose.wird_gerechnet": "wird gerechnet", "prognose.keine": "keine Prognose"}}"""
const TEXTE: Dictionary = {&"bm_bestaetigen": "Maßnahme bestätigen", &"bm_hafen_ansehen": "Hafen ansehen"}
const N: int = 3
const HAFEN_R: int = 7
const SCHWERE: int = 1000
## Maße wie `oberflaeche.json` (`knopf_h`) und `prognose_zeile.json` (`zeile_h`); Listeneintrag „Hafen ansehen“ 60 dp.
const KNOPF_H: float = 48.0
const ZEILE_H: float = 60.0
const LISTE_H: float = 60.0
const NAME_0: String = "Linie 2: 1 Schiff mehr"

var _ls: EoFakeLs
var _sheet: BrennpunktSheet
var _knoten: EoBrennpunktSheetKnoten


func before_test() -> void:
	_ls = EoFakeLs.new()
	var weg: KommandoWeg = KommandoWeg.new(EoFakeKernJournal.new(), KommandoWeg.Werte.aus_text(WEG_JSON), null, _text)
	_sheet = BrennpunktSheet.new(weg, PrognoseSteuerung.new(EoFakePrognose.new(), N),
			PrognoseZeile.new(PrognoseZeile.Werte.aus_text(ZEILE_JSON)), _liste, _text)
	_sheet.namen_setzen(func(k: Kommando) -> String: return NAME_0 if k.art == &"a0" else String(k.art))
	_sheet.oeffnen(_ls.snapshot(), _bm_r(), _kandidaten(), 0)
	_knoten = auto_free(EoBrennpunktSheetKnoten.new(_sheet, Callable(), func() -> int: return 0, _text))
	add_child(_knoten)


func _text(s: StringName) -> String:
	return TEXTE.get(s, String(s))


func _bm_r() -> Brennpunkt:
	return Brennpunkt.neu(Brennpunkt.Art.ENGPASS, HAFEN_R, 0, SCHWERE, [] as Array[StringName])


func _liste(_s: Snapshot) -> BrennpunktListe:
	var l := BrennpunktListe.new()
	l.eintraege.assign([_bm_r()])
	l.gesamt = 1
	return l


func _kandidaten() -> Array[Kommando]:
	var r: Array[Kommando] = []
	for art: StringName in [&"a0", &"a1", &"a2"]:
		var k := Kommando.new()
		k.art = art
		r.append(k)
	return r


func _knopf() -> Button:
	return _knoten.find_child("Bestaetigen", false, false) as Button


func test_knopf_ohne_ersatztext_zeigt_massnahme_bestaetigen() -> void:
	# Arrange: offenes Sheet, Live, ohne Wahl. Act
	_knoten.aktualisieren(_ls.snapshot())
	# Assert
	assert_str(_knopf().text).is_equal("Maßnahme bestätigen")


func test_knopf_mit_wahl_bleibt_massnahme_bestaetigen_und_frei() -> void:
	_sheet.tippen(0)
	_knoten.aktualisieren(_ls.snapshot())
	assert_str(_knopf().text).is_equal("Maßnahme bestätigen")
	assert_bool(_knopf().disabled).is_false()


func test_ac44_knopf_bricht_um_und_ist_knopf_h_hoch_ohne_eigene_schrift() -> void:
	_knoten.masse_setzen(KNOPF_H, ZEILE_H, LISTE_H)
	assert_int(_knopf().autowrap_mode).is_not_equal(TextServer.AUTOWRAP_OFF)
	assert_float(_knopf().custom_minimum_size.y).is_equal(KNOPF_H)
	assert_bool(_knopf().has_theme_font_size_override(&"font_size")).is_false()


func test_felder_zeile_h_und_hafen_ansehen_liste_h_hoch() -> void:
	_knoten.masse_setzen(KNOPF_H, ZEILE_H, LISTE_H)
	for i: int in N:
		assert_float((_knoten.find_child("Feld%d" % i, false, false) as Button).custom_minimum_size.y).is_equal(ZEILE_H)
	assert_float((_knoten.find_child("HafenAnsehen", false, false) as Button).custom_minimum_size.y).is_equal(LISTE_H)


func test_feld_zeile_1_traegt_den_namen_der_massnahme() -> void:
	_knoten.aktualisieren(_ls.snapshot())
	var text: String = (_knoten.find_child("Feld0", false, false) as Button).text
	assert_str(text.split("\n")[0]).is_equal(NAME_0)
	assert_str(_sheet.feld_name(1)).is_equal("a1")


# Review 2026-12-22: ohne `toggle_mode` verwirft der Button `button_pressed`; die Wahl war nicht zu sehen (Regel 16).
func test_gewaehltes_feld_steht_gedrueckt_die_uebrigen_nicht() -> void:
	(_knoten.find_child("Feld1", false, false) as Button).pressed.emit()
	var gedrueckt: Array[bool] = []
	for i: int in N:
		gedrueckt.append((_knoten.find_child("Feld%d" % i, false, false) as Button).button_pressed)
	assert_array(gedrueckt).is_equal([false, true, false])
	assert_bool(_sheet.gewaehlt(1)).is_true()


func test_zweiter_tipp_auf_das_feld_hebt_die_wahl_auf() -> void:
	var f: Button = _knoten.find_child("Feld1", false, false) as Button
	f.pressed.emit()
	f.pressed.emit()
	assert_bool(_sheet.gewaehlt(1)).is_false()
	assert_bool(f.button_pressed).is_false()
