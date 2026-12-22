## Leiste und Sheets über der Safe Area unten (GDD Formeln `leiste_gesamt`, `pille_b`, `bedien_h`; AC-1, AC-9;
## UX `hauptbildschirm.md`, HB-4) in der echten Szene `oberflaeche.tscn`. Die Safe Area kommt über [FestePlattform] wie
## vom Host. Das Hinweisband unter `safe_o` prüft `hinweisband_eingehaengt_test.gd`.
extends GdUnitTestSuite

const Fx := preload("res://tests/unit/entscheidungs_oberflaeche/fixtures/eo_masse_fixture.gd")
const SZENE: String = "res://src/anzeige/oberflaeche/oberflaeche.tscn"
const MELDUNGEN: String = "res://assets/data/darstellung/spielstand_meldungen.json"
const TOLERANZ: float = 0.5


## Lesesicht des Spielstands mit festem Status „gesichert“; der Dienst dahinter fehlt im Test.
class FesteSicht extends SpielstandLesesicht:
	func _status() -> SpeicherStatus.Wert:
		return SpeicherStatus.Wert.GESICHERT


var _bild: SubViewport
var _plattform: FestePlattform
var _offen: Array[bool] = []


func before_test() -> void:
	_offen = []
	_plattform = FestePlattform.new()
	_bild = auto_free(SubViewport.new())
	add_child(_bild)


# AC-1, HB-4: Der Grund reicht bis zum Bildrand, die Pillen (44 dp) liegen 14 dp unter der Kante und über `safe_u`.
func test_leiste_haelt_die_pillen_ueber_der_safe_area() -> void:
	var o: Oberflaeche = _aufbauen(Fx.REF)
	await _layout()

	assert_that(_rechteck(o.leiste())).is_equal(Rect2(0, 738, 390, 106))
	assert_array(o.leiste().pillen().map(_rechteck)).is_equal(
			[Rect2(16, 752, 114, 44), Rect2(138, 752, 114, 44), Rect2(260, 752, 114, 44)])


# AC-1: iPhone SE ohne Safe Area 72 dp; Untergrenze `leiste_h` 56 auf der Referenz 90 dp, Pillen weiter 44 dp.
func test_leiste_ohne_safe_area_und_mit_untergrenze() -> void:
	var se: Oberflaeche = _aufbauen(Fx.SE)
	await _layout()
	assert_that(_rechteck(se.leiste())).is_equal(Rect2(0, 595, 375, 72))
	se.free()

	var o: Oberflaeche = _aufbauen(Fx.REF, {"leiste_h": 56})
	await _layout()
	assert_that(_rechteck(o.leiste())).is_equal(Rect2(0, 754, 390, 90))
	assert_float(_rechteck(o.leiste().pillen()[1]).size.y).is_equal(44.0)
	assert_float(_rechteck(o.leiste().pillen()[1]).end.y).is_less_equal(810.0)


# Die Safe Area ändert sich im Betrieb (Browserleiste, Drehung): Die Leiste folgt.
func test_leiste_folgt_einer_neuen_safe_area() -> void:
	var o: Oberflaeche = _aufbauen(Fx.REF)
	await _layout()
	_plattform.lage_setzen(PlattformLage.new({&"safe_o": 47.0}))
	await _layout()

	assert_that(_rechteck(o.leiste())).is_equal(Rect2(0, 772, 390, 72))


# Edge Case „N Brennpunkte passt nicht in `pille_b`“: Auf 320 dp läuft die Leiste nicht über, jede Pille hält 44 dp.
func test_leiste_bleibt_auf_320_dp_im_bild() -> void:
	_offen = [false, false, false]
	var o: Oberflaeche = _aufbauen(Fx.KLEIN)
	o._process(0.0)
	await _layout()

	var pillen: Array = o.leiste().pillen().map(_rechteck)
	assert_float(pillen[0].position.x).is_equal(16.0)
	assert_float(pillen[2].end.x).is_equal_approx(304.0, TOLERANZ)
	for i: int in 3:
		assert_float(pillen[i].size.x).is_greater_equal(44.0)
		if i > 0:
			assert_float(pillen[i].position.x - pillen[i - 1].end.x).is_equal_approx(8.0, TOLERANZ)
	assert_float(pillen[0].size.x).is_greater(pillen[1].size.x)


# AC-9: Mit offenen Brennpunkten ist die linke Pille Knochenweiß gefüllt, sonst ein Umriss wie die anderen.
func test_pille_brennpunkte_gefuellt_nur_mit_offenen() -> void:
	var o: Oberflaeche = _aufbauen(Fx.REF)
	var m: OberflaecheMasse = Fx.masse()
	assert_float(_stil(o.leiste().pillen()[0]).bg_color.a).is_equal(0.0)

	_offen = [false]
	o._process(0.0)

	assert_that(_stil(o.leiste().pillen()[0]).bg_color).is_equal(m.pille_voll)
	assert_float(_stil(o.leiste().pillen()[1]).bg_color.a).is_equal(0.0)


# Der Grund jedes Sheets reicht bis zum Rand, der letzte Eintrag endet bei `H − safe_u − rand_unten`; auch mit den Sheets
# des Spielstands, die ihren Rand selbst halten (kein doppelter Abstand).
func test_letzter_eintrag_jedes_sheets_endet_ueber_der_safe_area() -> void:
	var o: Oberflaeche = _aufbauen(Fx.REF)
	o.leiste().kontor_getippt.emit()
	o.spielstand_aus_kontor()
	await _layout()
	assert_float(_rechteck(o.sheet()).end.y).is_equal_approx(844.0, TOLERANZ)
	assert_float(_unterster_knopf(o.sheet())).is_equal_approx(794.0, TOLERANZ)

	_plattform.lage_setzen(PlattformLage.new())
	await _layout()
	assert_float(_unterster_knopf(o.sheet())).is_equal_approx(828.0, TOLERANZ)

	_plattform.lage_setzen(PlattformLage.new({&"safe_u": 34.0}))
	o.spielstand_import_zeigen()
	await _layout()
	assert_float(_rechteck(o.sheet()).end.y).is_equal_approx(844.0, TOLERANZ)
	assert_float(_unterster_knopf(o.sheet())).is_between(785.0, 794.5)


func _aufbauen(bild: Dictionary, abweichungen: Dictionary = {}) -> Oberflaeche:
	_bild.size = Vector2i(int(bild["b"]), int(bild["h"]))
	var o: Oberflaeche = load(SZENE).instantiate() as Oberflaeche
	_bild.add_child(o)
	o.set_process(false)
	var umgebung: SpeicherUmgebung = SpeicherUmgebung.new(FakeAdapter.new(), AuftragsZaehler.new())
	umgebung.pruefen()
	var texte: Callable = func(k: StringName) -> String:
		return "{n} Brennpunkte" if k == Leiste.TEXT_BRENNPUNKTE_N else "Kontor"
	o.einrichten(EoFakeLs.new(), EoFakeKern.new(), EoFakePrognose.new(), auto_free(EoFakeKarte.new()), texte,
			func(_s: Snapshot) -> Array[bool]: return _offen, Fx.masse(abweichungen),
			FesteSicht.new(umgebung, null, KernStatus.new()), null,
			SpielstandMeldungenWerte.aus_text(FileAccess.get_file_as_string(MELDUNGEN)))
	_plattform.lage_setzen(PlattformLage.new({&"safe_o": bild["safe_o"], &"safe_u": bild["safe_u"]}))
	o.plattform_verbinden(_plattform, texte)
	return o


func _rechteck(c: Control) -> Rect2:
	return c.get_global_rect()


func _stil(knopf: Button) -> StyleBoxFlat:
	return knopf.get_theme_stylebox(&"normal") as StyleBoxFlat


# Unterkante des untersten sichtbaren Knopfs in [param wurzel].
func _unterster_knopf(wurzel: Control) -> float:
	var unten: float = -INF
	for k: Node in wurzel.find_children("*", "Button", true, false):
		if (k as Button).is_visible_in_tree():
			unten = maxf(unten, _rechteck(k as Control).end.y)
	return unten


func _layout() -> void:
	await get_tree().process_frame
	await get_tree().process_frame
