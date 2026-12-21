## Kredit- und Tilgen-Sheet (EO Story 012): AC-18 (Kredit/Tilgen-Teil), Wirtschaft AC-49, AC-50.
extends GdUnitTestSuite

const KOMMANDO_WERTE: String = """{"sichern_verzug_ms": 100, "sichern_verzug_min_ms": 50, "sichern_verzug_max_ms": 300,
	"texte": {"eo_sichern": "Wird gesichert", "eo_gesetzt": "Maßnahme gesetzt"}}"""
const BESITZER: int = 1
const SNAPSHOT: int = 7
const Fx := preload("res://tests/unit/entscheidungs_oberflaeche/fixtures/eo_masse_fixture.gd")
const VERBOTEN: Array[String] = ["Bestätigen", "Abbrechen"]

var _kern: EoFakeKern
var _werte: KreditSheet.Werte


func before_test() -> void:
	_kern = EoFakeKern.new()
	_werte = KreditSheet.Werte.aus_text(FileAccess.get_file_as_string(KreditSheet.Werte.DATEI))


func _lage(kasse: int, schuld: int, rahmen: int) -> KreditSheet.Lage:
	var l := KreditSheet.Lage.new()
	l.kasse = kasse
	l.schuld = schuld
	l.rahmen = rahmen
	l.zins_bp = 100
	l.zinsdeckel_pm = 150
	l.tilgung_pm = 300
	return l


func _sheet(modus: KreditSheet.Modus, lage: KreditSheet.Lage) -> KreditSheet:
	var weg := KommandoWeg.new(_kern, KommandoWeg.Werte.aus_text(KOMMANDO_WERTE), null,
			func(g: StringName) -> String: return String(g))
	var s: KreditSheet = auto_free(KreditSheet.new())
	s.einrichten(modus, lage, _werte, weg, SNAPSHOT, BESITZER, func() -> int: return 0)
	return s


func _alle_texte(s: Node) -> PackedStringArray:
	var t := PackedStringArray()
	for n: Node in s.find_children("*", "", true, false):
		if n is Label:
			t.append((n as Label).text)
		elif n is Button:
			t.append((n as Button).text)
	return t


# --- AC-18 ---

func test_kredit_tilgen_ac18_genau_vier_chips_kein_textfeld() -> void:
	for modus: KreditSheet.Modus in [KreditSheet.Modus.KREDIT, KreditSheet.Modus.TILGEN]:
		var s := _sheet(modus, _lage(2_000_000, 3_600_000, 3_600_000))
		assert_int(s.chips().anzahl()).is_equal(4)
		assert_int(s.find_children("*", "LineEdit", true, false).size()).is_equal(0)
		assert_int(s.find_children("*", "TextEdit", true, false).size()).is_equal(0)


func test_kredit_tilgen_ac18_chips_mindestens_44dp_unter_daumen_oben() -> void:
	var masse: OberflaecheMasse = Fx.masse()
	var lage := _lage(10_000_000, 0, 3_600_000)
	var h := KreditSheet.huelle(KreditSheet.Modus.KREDIT, lage, _werte)
	for bild: Dictionary in [Fx.REF, Fx.KLEIN]:
		var rechtecke := KreditSheet.chip_rechtecke(h, _werte, masse, bild, 0.0)
		assert_int(rechtecke.size()).is_equal(4)
		for r: Rect2 in rechtecke:
			assert_float(r.size.x).is_greater_equal(KreditSheet.Werte.CHIP_MIN)
			assert_float(r.size.y).is_greater_equal(KreditSheet.Werte.CHIP_MIN)
			assert_float(r.position.y).is_greater_equal(h.daumen_oben(masse, bild))


func test_kredit_tilgen_ac18_huelle_hat_einen_knopf_und_ein_feld() -> void:
	var h := KreditSheet.huelle(KreditSheet.Modus.TILGEN, _lage(2_000_000, 3_600_000, 0), _werte)
	assert_str(String(h.art)).is_equal(String(Oberflaeche.TILGEN))
	assert_int(h.knoepfe).is_equal(1)
	assert_int(h.n_felder).is_equal(1)


func test_kredit_werte_aus_text_lehnt_drei_stufen_ab() -> void:
	var roh := FileAccess.get_file_as_string(KreditSheet.Werte.DATEI).replace("[25, 50, 75, 100]", "[25, 50, 100]")
	assert_object(KreditSheet.Werte.aus_text(roh)).is_null()


func test_kredit_werte_aus_text_lehnt_chip_unter_44_ab() -> void:
	var roh := FileAccess.get_file_as_string(KreditSheet.Werte.DATEI).replace("\"chip_h\": 52", "\"chip_h\": 40")
	assert_object(KreditSheet.Werte.aus_text(roh)).is_null()


# --- Wirtschaft AC-49 ---

func test_kredit_ac49_zeigt_rahmen_und_stufen() -> void:
	var s := _sheet(KreditSheet.Modus.KREDIT, _lage(10_000_000, 0, 3_600_000))
	var texte := _alle_texte(s)
	assert_bool(texte.has("Freier Rahmen: 36 000")).is_true()
	var chips: PackedStringArray = []
	for i: int in 4:
		chips.append(s.chips().chip(i).text)
	assert_array(Array(chips)).is_equal(["9 000", "18 000", "27 000", "36 000"])


func test_kredit_ac49_zeigt_zins_deckel_tilgung_und_nur_primaerknopf() -> void:
	var s := _sheet(KreditSheet.Modus.KREDIT, _lage(10_000_000, 0, 3_600_000))
	var texte := _alle_texte(s)
	assert_bool(texte.has("Zins: 1 % der Schuld je Abrechnung")).is_true()
	assert_bool(texte.has("Zinsen höchstens 15 % der Erlöse je Abrechnung")).is_true()
	assert_bool(texte.has("Tilgung: 30 % des Überschusses je Abrechnung")).is_true()
	assert_int(s.find_children("*", "Button", true, false).size()).is_equal(5)
	assert_str(s.primaerknopf().text).is_equal("Kredit aufnehmen")
	for v: String in VERBOTEN:
		assert_bool(texte.has(v)).is_false()


func test_kredit_ac49_stufe_18000_sendet_kredit_aufnehmen_1800000() -> void:
	var s := _sheet(KreditSheet.Modus.KREDIT, _lage(10_000_000, 0, 3_600_000))
	assert_bool(s.primaerknopf().disabled).is_true()
	assert_object(s.primaer_tippen()).is_null()
	assert_int(_kern.gesendet.size()).is_equal(0)
	assert_bool(s.stufe_tippen(1)).is_true()
	assert_bool(s.primaerknopf().disabled).is_false()
	s.primaer_tippen()
	assert_int(_kern.gesendet.size()).is_equal(1)
	var k: Kommando = _kern.gesendet[0]
	assert_str(String(k.art)).is_equal("kredit_aufnehmen")
	assert_int(int(k.nutzdaten[Wirtschaft.NUTZ_BETRAG])).is_equal(1_800_000)
	assert_int(k.besitzer).is_equal(BESITZER)


func test_kredit_ac49_annahme_meldet_folge_zur_herkunft() -> void:
	var s := _sheet(KreditSheet.Modus.KREDIT, _lage(10_000_000, 0, 3_600_000))
	var folgen: Array = []
	s.beendet.connect(func(f: Bestaetigungsstreifen.Folge) -> void: folgen.append(f))
	s.stufe_tippen(0)
	s.primaer_tippen()
	assert_array(folgen).is_equal([Bestaetigungsstreifen.Folge.ZUR_HERKUNFT])


func test_kredit_ac49_chip_tipp_ueber_knoten_waehlt() -> void:
	var s := _sheet(KreditSheet.Modus.KREDIT, _lage(10_000_000, 0, 3_600_000))
	s.chips().chip(2).pressed.emit()
	assert_bool(s.chips().chip(2).button_pressed).is_true()
	assert_int(_kern.gesendet.size()).is_equal(0)


# --- Wirtschaft AC-50 ---

func test_tilgen_ac50_zeigt_schuld_und_stufen() -> void:
	var s := _sheet(KreditSheet.Modus.TILGEN, _lage(2_000_000, 3_600_000, 3_600_000))
	assert_bool(_alle_texte(s).has("Offene Schuld: 36 000")).is_true()
	assert_array(KreditSheet.stufen(KreditSheet.Modus.TILGEN, _lage(2_000_000, 3_600_000, 0), _werte)) \
			.is_equal([500_000, 1_000_000, 1_500_000, 2_000_000])
	var chips: Array = []
	for i: int in 4:
		chips.append(s.chips().chip(i).text)
	assert_array(chips).is_equal(["5 000", "10 000", "15 000", "20 000"])


func test_tilgen_ac50_nur_primaerknopf_tilgen() -> void:
	var s := _sheet(KreditSheet.Modus.TILGEN, _lage(2_000_000, 3_600_000, 3_600_000))
	assert_str(s.primaerknopf().text).is_equal("Tilgen")
	var texte := _alle_texte(s)
	for v: String in VERBOTEN:
		assert_bool(texte.has(v)).is_false()
	s.stufe_tippen(3)
	s.primaer_tippen()
	assert_str(String(_kern.gesendet[0].art)).is_equal("kredit_tilgen")
	assert_int(int(_kern.gesendet[0].nutzdaten[Wirtschaft.NUTZ_BETRAG])).is_equal(2_000_000)


func test_stufen_chips_rundet_halbe_von_null_weg() -> void:
	assert_array(StufenChips.stufen(3, [25, 50, 75, 100])).is_equal([1, 2, 2, 3])
	assert_str(StufenChips.betrag_text(-101_000, 100, " ")).is_equal("-1 010")
