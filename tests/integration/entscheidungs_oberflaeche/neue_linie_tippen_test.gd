## Review 2026-12-22 (EO Story 011): „Neue Linie“ mit echten, gehaltenen Tipps durch den Viewport, je Bild eine neue
## Snapshot-ID; dazu „Zurück“ und Schließen mitten im Takt-Schritt und im offenen Streifen (Regel 5: kein Kauf, die Karte
## bekommt das Ende der Hafenwahl).
extends GdUnitTestSuite

const SZENE: String = "res://src/anzeige/oberflaeche/oberflaeche.tscn"
const EO_REF_BILD: Vector2i = Vector2i(390, 844)
## Schmalstes Bild (UX `investieren.md`).
const BILD_320: Vector2i = Vector2i(320, 568)
const BESITZER: int = 1
const HAMBURG: int = 1
const ROTTERDAM: int = 2
## Bilder zwischen Drücken und Loslassen.
const BILDER_GEDRUECKT: int = 5

var _ls: EoFakeLs
var _kern: EoFakeKern
var _karte: EoFakeKarte
var _bild: SubViewport
var _o: Oberflaeche
var _texte: Dictionary


func before_test() -> void:
	_texte = (JSON.parse_string(_lesen(HostOberflaeche.PFAD_TEXTE)) as Dictionary)["texte"]
	_kern = EoFakeKern.new()
	_ls = EoFakeLs.new()
	_ls.kern = _kern
	_karte = auto_free(EoFakeKarte.new())
	_bild = auto_free(SubViewport.new())
	_bild.size = EO_REF_BILD
	add_child(_bild)
	_o = load(SZENE).instantiate() as Oberflaeche
	_bild.add_child(_o)
	_o.set_process(false)
	_o.einrichten(_ls, _kern, EoFakePrognose.new(), _karte, _text,
			EoFakeLs.brennpunkte_lesen, OberflaecheMasse.aus_text(_lesen(HostOberflaeche.PFAD_MASSE)))
	_o.zeit_quelle_setzen(func() -> int: return 0)
	_o.kontor_quellen_setzen(Callable(), BESITZER, Callable(), Callable(), {})
	_o.investieren_quellen_setzen(_quellen(), _text,
			func(_b: int) -> int: return Hafenwahl.KEIN_HAFEN)
	_o.leiste().kontor_getippt.emit()
	_o._kontor_eintrag(Kontor.EINTRAG_INVESTIEREN)


func _text(schluessel: StringName) -> String:
	return String(_texte.get(String(schluessel), String(schluessel)))


func _quellen() -> InvestierenBlatt.Quellen:
	var q: InvestierenBlatt.Quellen = InvestierenBlatt.Quellen.new()
	q.eintraege = func() -> Dictionary:
		return {"waehlbar": PackedInt64Array([HAMBURG, ROTTERDAM]), "nicht_erschlossen": PackedInt64Array(),
				"hohl": PackedInt64Array(), "region": 0, "haefen_min": 2, "haefen_max": 4}
	q.vorpruefen = func(_k: Kommando) -> StringName: return InvestierenBlatt.VORPRUEFUNG_OK
	q.grund_text = func(g: StringName) -> String: return String(g)
	q.linie_kommando = func(haefen: PackedInt64Array, stufe: int) -> Kommando:
		var k: Kommando = Kommando.new()
		k.besitzer = BESITZER
		k.art = Investitionen.ART_LINIE_KAUFEN
		k.nutzdaten = {Investitionen.NUTZ_HAEFEN: Array(haefen), Investitionen.NUTZ_STUFE: stufe}
		return k
	q.streifen_zu = func(k: Kommando) -> Bestaetigungsstreifen:
		var st: Bestaetigungsstreifen = Bestaetigungsstreifen.new()
		st.art = k.art
		st.kommando = k
		st.zeilen = PackedStringArray(["Linie kaufen?", "Preis 2000", "Takt 12 h"])
		st.ausfuehren_text = "Kaufen"
		return st
	q.takt_stufen = func(_h: PackedInt64Array) -> Array[Dictionary]:
		return [{"h": 24, "bedarf": 1}, {"h": 12, "bedarf": 2}, {"h": 8, "bedarf": 3}, {"h": 6, "bedarf": 4}] as Array[Dictionary]
	return q


func _lesen(pfad: String) -> String:
	return FileAccess.get_file_as_string(pfad)


func _naechstes_bild() -> void:
	_o._process(0.0)
	await get_tree().process_frame


func _taste(ort: Vector2, gedrueckt: bool) -> void:
	var e := InputEventMouseButton.new()
	e.button_index = MOUSE_BUTTON_LEFT
	e.button_mask = MOUSE_BUTTON_MASK_LEFT if gedrueckt else 0
	e.pressed = gedrueckt
	e.position = ort
	e.global_position = ort
	_bild.push_input(e, true)


func _blattknoten() -> EoInvestierenBlattKnoten:
	return _o.inhalt_knoten() as EoInvestierenBlattKnoten


# Tippt den Knopf, den [param knopf] liefert; er liegt ganz im Bild und bleibt während des Drückens derselbe.
func _tippen(knopf: Callable) -> void:
	await _naechstes_bild()
	await _naechstes_bild()
	var flaeche: Rect2 = (knopf.call() as Button).get_global_rect()
	assert_bool(Rect2(Vector2.ZERO, Vector2(_bild.size)).encloses(flaeche)).is_true()
	_taste(flaeche.get_center(), true)
	for _i: int in BILDER_GEDRUECKT:
		await _naechstes_bild()
	_taste(flaeche.get_center(), false)
	await _naechstes_bild()


func _tippen_text(schluessel: StringName) -> void:
	await _tippen(func() -> Button: return _blattknoten().knopf(schluessel))


func _bis_takt() -> void:
	await _tippen_text(EoInvestierenBlattKnoten.T_NEUE_LINIE)
	_karte.melden(Karte.TREFFER_HAFEN, HAMBURG)
	_karte.melden(Karte.TREFFER_HAFEN, ROTTERDAM)
	await _tippen_text(EoInvestierenBlattKnoten.T_WEITER_TAKT)
	await _tippen(func() -> Button: return _blattknoten().stufen_knopf(1))


func _bis_streifen() -> void:
	await _bis_takt()
	await _tippen_text(EoInvestierenBlattKnoten.T_WEITER)
	assert_object(_o.investieren_blatt().streifen()).is_not_null()


# Ende der Hafenwahl: kein Kauf, das Blatt nimmt keine Treffer mehr, der letzte Ruf an die Karte ist leer.
func _hafenwahl_zu_ohne_kauf() -> void:
	assert_int(_kern.gesendet.size()).is_equal(0)
	assert_bool(_o.investieren_blatt().nimmt_treffer()).is_false()
	assert_bool(_o.investieren_blatt().takt_aktiv()).is_false()
	var folgen: Array = _karte.rufe.filter(func(r: Array) -> bool: return r[0] == EoFakeKarte.RUF_HAFENWAHL)
	assert_int((folgen.back()[1] as PackedInt64Array).size()).is_equal(0)
	assert_str(String(_karte.hafenwahl_formen.back()[0])).is_equal(String(Hafenwahl.FORM_KEINE))


func test_neue_linie_mit_gehaltenen_tipps_bis_zum_kauf() -> void:
	await _bis_streifen()
	await _tippen_text(EoInvestierenBlattKnoten.T_KAUFEN)
	assert_int(_kern.gesendet.size()).is_equal(1)
	assert_dict(_kern.gesendet[0].nutzdaten).is_equal(
			{Investitionen.NUTZ_HAEFEN: [HAMBURG, ROTTERDAM], Investitionen.NUTZ_STUFE: 1,
			KommandoDienst.NUTZ_EINGRIFF: 1})


func test_neue_linie_zurueck_im_takt_beendet_die_hafenwahl() -> void:
	await _bis_takt()
	_o.zurueck()
	_hafenwahl_zu_ohne_kauf()


func test_neue_linie_schliessen_im_takt_beendet_die_hafenwahl() -> void:
	await _bis_takt()
	_o.schliessen()
	_hafenwahl_zu_ohne_kauf()
	assert_bool(_o.stapel().leer()).is_true()


func test_neue_linie_zurueck_im_streifen_beendet_die_hafenwahl() -> void:
	await _bis_streifen()
	_o.zurueck()
	_hafenwahl_zu_ohne_kauf()


func test_neue_linie_schliessen_im_streifen_beendet_die_hafenwahl() -> void:
	await _bis_streifen()
	_o.schliessen()
	_hafenwahl_zu_ohne_kauf()
	assert_bool(_o.stapel().leer()).is_true()


# AC-38 und Regel 19: In der Hafenwahl ist das Blatt fest `sheet_min` hoch, ohne und mit gewählten Häfen; danach nicht mehr.
func test_hafenwahl_haelt_das_blatt_auf_sheet_min_und_der_takt_schritt_nicht() -> void:
	for bild: Vector2i in [EO_REF_BILD, BILD_320]:
		# Arrange
		_bild.size = bild
		var fest: float = OberflaecheMasse.aus_text(_lesen(HostOberflaeche.PFAD_MASSE)).sheet_min

		# Act
		await _tippen_text(EoInvestierenBlattKnoten.T_NEUE_LINIE)
		await _naechstes_bild()
		var leer: float = _o.sheet().size.y
		_karte.melden(Karte.TREFFER_HAFEN, HAMBURG)
		_karte.melden(Karte.TREFFER_HAFEN, ROTTERDAM)
		await _naechstes_bild()
		await _naechstes_bild()
		var gewaehlt: float = _o.sheet().size.y
		var mit_wahl: float = _blattknoten().custom_minimum_size.y
		await _tippen_text(EoInvestierenBlattKnoten.T_WEITER_TAKT)

		# Assert
		assert_float(leer).is_equal_approx(fest, 1.0)
		assert_float(gewaehlt).is_equal_approx(fest, 1.0)
		assert_float(mit_wahl).is_greater(0.0)
		assert_float(_blattknoten().custom_minimum_size.y).is_equal(0.0)
		_o.schliessen()
		_o.leiste().kontor_getippt.emit()
		_o._kontor_eintrag(Kontor.EINTRAG_INVESTIEREN)


func test_neue_linie_auf_320_bleiben_alle_knoepfe_im_bild() -> void:
	_bild.size = BILD_320
	await _bis_streifen()
	await _tippen_text(EoInvestierenBlattKnoten.T_ABBRECHEN)
	for i: int in 4:
		var flaeche: Rect2 = _blattknoten().stufen_knopf(i).get_global_rect()
		assert_bool(Rect2(Vector2.ZERO, Vector2(BILD_320)).encloses(flaeche)).is_true()
	assert_int(_kern.gesendet.size()).is_equal(0)
