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
const BREITE: float = 358.0
const HOEHE: float = 500.0
const NAME_0: String = "Linie 2: 1 Schiff mehr"

var _ls: EoFakeLs
var _kern: EoFakeKernJournal
var _sheet: BrennpunktSheet
var _namen: Dictionary[StringName, String] = {}
var _knoten: EoBrennpunktSheetKnoten


func before_test() -> void:
	_ls = EoFakeLs.new()
	_kern = EoFakeKernJournal.new()
	var weg: KommandoWeg = KommandoWeg.new(_kern, KommandoWeg.Werte.aus_text(WEG_JSON), null, _text)
	_sheet = BrennpunktSheet.new(weg, PrognoseSteuerung.new(EoFakePrognose.new(), N),
			PrognoseZeile.new(PrognoseZeile.Werte.aus_text(ZEILE_JSON)), _liste, _text)
	_namen = {&"a0": NAME_0}
	_sheet.namen_setzen(func(k: Kommando) -> String: return _namen.get(k.art, String(k.art)))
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


func _feld(i: int) -> EoMassnahmenFeld:
	return _knoten.find_child("Feld%d" % i, false, false) as EoMassnahmenFeld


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
	_knoten.size = Vector2(BREITE, HOEHE)
	_knoten.masse_setzen(KNOPF_H, ZEILE_H, LISTE_H)
	await await_idle_frame()
	for i: int in N:
		assert_float((_knoten.find_child("Feld%d" % i, false, false) as Button).custom_minimum_size.y).is_equal(ZEILE_H)
	assert_float((_knoten.find_child("HafenAnsehen", false, false) as Button).get_combined_minimum_size().y).is_equal(LISTE_H)


func test_feld_zeile_1_traegt_den_namen_der_massnahme() -> void:
	_knoten.aktualisieren(_ls.snapshot())
	var text: String = _feld(0).inhalt_text()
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


# Aussehen nach UX `design/ux/brennpunkt.md` (Component Inventory, States) -------------------------------------------

func _kopf(beleg: String = "Stau seit 9 h") -> Callable:
	return func(_s: Snapshot) -> EoBrennpunktText:
		var t := EoBrennpunktText.new()
		t.titel = "Rotterdam · Engpass · Kai"
		t.beleg = beleg
		return t


func _zeile(name: String) -> Control:
	return _knoten.find_child(name, true, false) as Control


func test_kopf_zeigt_titel_und_beleg_und_laesst_leere_zeilen_aus() -> void:
	# Arrange
	_knoten.kopf_setzen(_kopf(), Callable(), Callable(), null)
	# Act
	_knoten.aktualisieren(_ls.snapshot())
	# Assert
	assert_str((_zeile("Titel") as Label).text).is_equal("Rotterdam · Engpass · Kai")
	assert_str((_zeile("Beleg") as Label).text).is_equal("Stau seit 9 h")
	for leer: String in ["Hinweis", "Folge", "Warnung"]:
		assert_bool(_zeile(leer).visible).override_failure_message(leer).is_false()


func test_folge_und_warnung_erscheinen_erst_mit_einer_wahl() -> void:
	# Arrange
	_knoten.kopf_setzen(_kopf(), func() -> String: return "Der Nachweis von 14:20 entfällt.",
			func(k: Kommando) -> String: return "Folge %s" % k.art, null)
	_knoten.aktualisieren(_ls.snapshot())
	var vorher: bool = _zeile("Folge").visible or _zeile("Warnung").visible
	# Act
	_feld(1).pressed.emit()
	_knoten.aktualisieren(_ls.snapshot())
	# Assert
	assert_bool(vorher).is_false()
	assert_str((_zeile("Folge") as Label).text).is_equal("Folge a1")
	assert_str((_zeile("Warnung") as EoHinweisZeile).text()).is_equal("Der Nachweis von 14:20 entfällt.")
	assert_bool(_zeile("Folge").visible and _zeile("Warnung").visible).is_true()


func test_geloester_brennpunkt_behaelt_titel_und_verliert_beleg() -> void:
	# Arrange
	_knoten.kopf_setzen(_kopf(), Callable(), Callable(), null)
	_knoten.aktualisieren(_ls.snapshot())
	_sheet._quelle = func(_s: Snapshot) -> BrennpunktListe: return BrennpunktListe.new()
	# Act
	_knoten.aktualisieren(_ls.snapshot())
	# Assert
	assert_bool(_sheet.geloest()).is_true()
	assert_str((_zeile("Titel") as Label).text).is_equal("Rotterdam · Engpass · Kai")
	assert_bool(_zeile("Beleg").visible).is_false()
	assert_str((_zeile("Hinweis") as Label).text).is_equal("bm_geloest")
	assert_str(_knopf().text).is_equal("Maßnahme bestätigen")
	assert_bool(_knopf().disabled).is_true()
	assert_float(_feld(0).modulate.a).is_equal_approx(EoFeldWerte.laden().gesperrt_alpha, 0.001)


func test_primaerknopf_beim_sichern_nur_umriss_sonst_voll() -> void:
	# Arrange
	var zeit: Array[int] = [0]
	_kern.verzug_ms = 1000
	_knoten._zeit_ms = func() -> int: return zeit[0]
	_sheet.tippen(0)
	_knoten.aktualisieren(_ls.snapshot())
	var voll_vorher: bool = (_knopf() as EoPille).voll
	# Act: gesendet, nach `sichern_verzug_ms` ohne Antwort.
	_knopf().pressed.emit()
	zeit[0] = 200
	_knoten.aktualisieren(_ls.snapshot())
	# Assert
	assert_bool(voll_vorher).is_true()
	assert_str(_knopf().text).is_equal("Wird gesichert")
	assert_bool((_knopf() as EoPille).voll).is_false()
	assert_float(_knopf().modulate.a).is_equal(1.0)


func test_prognose_reihe_zeichen_je_stufe() -> void:
	# Arrange
	var reihe: EoPrognoseReihe = auto_free(EoPrognoseReihe.new(EoFeldWerte.laden(), null))
	add_child(reihe)
	var erwartet: Dictionary = {2: EoPrognoseReihe.Zeichen.PLUS, -1: EoPrognoseReihe.Zeichen.MINUS,
			0: EoPrognoseReihe.Zeichen.LEER}
	for stufe: int in erwartet:
		var i := PrognoseZeile.Inhalt.new()
		i.muster = true
		i.stufe_idx = stufe
		i.text = "Stufe %d · vorläufig" % stufe
		i.zusatz = " · vorläufig"
		# Act
		reihe.prognose_zeigen(i)
		# Assert
		assert_int(reihe.zeichen()).is_equal(erwartet[stufe])
		assert_str(reihe.text()).is_equal(i.text)


func test_feld_werte_ohne_feld_oder_mit_falschem_muster_ungueltig() -> void:
	# Arrange
	var roh: String = FileAccess.get_file_as_string(EoFeldWerte.DATEI)
	# Act und Assert
	assert_object(EoFeldWerte.aus_text(roh)).is_not_null()
	assert_object(EoFeldWerte.aus_text(roh.replace('"umriss":', '"umriss_x":'))).is_null()
	assert_object(EoFeldWerte.aus_text(roh.replace("[6, 4]", "[6]"))).is_null()
	assert_object(EoFeldWerte.aus_text(roh.replace("#D4A848", "messing"))).is_null()


# UR19: Die Warnung ist ganz zu sehen; „Hafen ansehen“ gibt höchstens eine Lesezeile ab und bekommt sie zurück.
func test_n18_warnung_nimmt_hafen_ansehen_hoechstens_eine_lesezeile_ab() -> void:
	# Arrange: so wenig Platz, dass der Kopf nur 24 dp für Lesezeilen hat.
	var warnung: Array[String] = ["Damit bleibt der Nachweis ab 14:20 ohne Ergebnis. " .repeat(3)]
	_knoten.kopf_setzen(_kopf(), func() -> String: return warnung[0], Callable(), null)
	_knoten.size = Vector2(BREITE, HOEHE)
	_knoten.masse_setzen(KNOPF_H, ZEILE_H, LISTE_H, 44.0)
	var rolle: RollBereich = RollBereich.in_blatt(_knoten)
	rolle.mindest = 24.0
	rolle.platz = 0.0
	_knoten.aktualisieren(_ls.snapshot())
	await await_idle_frame()
	# Act
	_sheet.tippen(0)
	_knoten.aktualisieren(_ls.snapshot())
	for _i: int in 4:
		await await_idle_frame()
	var mit: float = _knoten.find_child("HafenAnsehen", false, false).get_combined_minimum_size().y
	warnung[0] = ""
	_knoten.aktualisieren(_ls.snapshot())
	# Assert
	assert_float(mit).is_equal(LISTE_H - 24.0)
	assert_float(_knoten.find_child("HafenAnsehen", false, false).get_combined_minimum_size().y).is_equal(LISTE_H)


# Beobachtet im Web-Bau am 2026-12-23: Nach dem Setzen stand „Takt 12 h statt 12 h“ im Feld.
func test_feldname_bleibt_nach_der_massnahme_der_vom_oeffnen() -> void:
	# Arrange
	_knoten.aktualisieren(_ls.snapshot())
	# Act
	_namen[&"a0"] = "Takt 12 h statt 12 h"
	_knoten.aktualisieren(_ls.snapshot())
	# Assert
	assert_str(_feld(0).inhalt_text().split("\n")[0]).is_equal(NAME_0)
