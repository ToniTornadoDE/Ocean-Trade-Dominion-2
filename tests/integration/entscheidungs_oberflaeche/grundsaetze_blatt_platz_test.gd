## EO Story 036: „Ohne eigenen Nachweis“ im Kopf des Grundsätze-Blatts. Das Sheet steht dort an seiner Obergrenze; der Satz
## ist nur ohne Rollen lesbar, wenn Lesezeilen (18 dp) und Feldhöhen (`zeile_h` samt Lücke) die Maße aus UX `kontor.md`
## einhalten. Echte [Oberflaeche], echte Texte, Bild und Safe Area der Referenz.
extends GdUnitTestSuite

const SZENE: String = "res://src/anzeige/oberflaeche/oberflaeche.tscn"
const BILD: Vector2i = Vector2i(390, 844)
const SAFE_O: float = 47.0
const SAFE_U: float = 34.0
const BESITZER: int = 1
const MASSNAHMEN: int = 3
## Hohe Feldstufe (K10) der Standardschrift.
const ZEILE_H: float = 80.0

var _o: Oberflaeche
var _texte: Dictionary


func before_test() -> void:
	_texte = (JSON.parse_string(_lesen(HostOberflaeche.PFAD_TEXTE)) as Dictionary)["texte"]
	var kern := EoFakeKern.new()
	var ls := EoFakeLs.new()
	ls.kern = kern
	var bild: SubViewport = auto_free(SubViewport.new())
	bild.size = BILD
	add_child(bild)
	_o = load(SZENE).instantiate() as Oberflaeche
	bild.add_child(_o)
	_o.set_process(false)
	_o.einrichten(ls, kern, EoFakePrognose.new(), auto_free(EoFakeKarte.new()), _text, EoFakeLs.brennpunkte_lesen,
			OberflaecheMasse.aus_text(_lesen(HostOberflaeche.PFAD_MASSE)))
	_o._bild_aus_lage(PlattformLage.new({&"safe_o": SAFE_O, &"safe_u": SAFE_U}))
	_o.zeit_quelle_setzen(func() -> int: return 0)
	var schiffs_roh: String = _lesen(HostOberflaeche.PFAD_SCHIFFS_PANEL)
	_o.karte_zweig_werte_setzen(ErgebniskarteWerte.aus_text(_lesen(HostOberflaeche.PFAD_ERGEBNISKARTE)),
			LinienPanel.Texte.aus_text(_lesen(HostOberflaeche.PFAD_LINIEN_PANEL)), SchiffsPanel.Texte.aus_text(schiffs_roh),
			HafenPanel.Texte.aus_text(_lesen(HostOberflaeche.PFAD_HAFEN_PANEL)),
			InfokarteFremdeLinie.Texte.aus_text(schiffs_roh),
			PrognoseZeile.Werte.aus_text(_lesen(HostOberflaeche.PFAD_PROGNOSE_ZEILE)))
	_o.kontor_werte_setzen(Abrechnungsbogen.Werte.aus_text(_lesen(HostOberflaeche.PFAD_BOGEN)),
			GrundsaetzeBlatt.Werte.aus_text(_lesen(HostOberflaeche.PFAD_GRUNDSAETZE)), null, null, null, ZEILE_H)
	_o.kontor_quellen_setzen(Callable(), BESITZER, Callable(), Callable(), {"kurz_teu": 60, "kais_max": 4})
	_o.grundsaetze_quelle_setzen(func(_s: Snapshot) -> Dictionary:
		return {"am_kai": "zuerst_da", "beim_laden": "aelteste", "bei_stau": "voll_laden"})
	_o.ohne_nachweis_quelle_setzen(func() -> int: return MASSNAHMEN)
	_o.leiste().kontor_getippt.emit()
	_o._kontor_eintrag(Kontor.EINTRAG_GRUNDSAETZE)
	await _bilder()


func _lesen(pfad: String) -> String:
	return FileAccess.get_file_as_string(pfad)


func _text(schluessel: StringName) -> String:
	return String(_texte.get(String(schluessel), String(schluessel)))


func _bilder() -> void:
	for _i: int in 4:
		_o._process(0.0)
		await get_tree().process_frame


# Sichtbare Höhe des Satzes im Rollbereich in dp.
func _sichtbar() -> float:
	var zeile: Control = (_o.inhalt_knoten() as EoGrundsaetzeBlattKnoten).nachweis_hinweis()
	var rolle: Rect2 = (_o.inhalt_knoten().get_node("Rolle") as Control).get_global_rect()
	return rolle.intersection(zeile.get_global_rect()).size.y


func test_ohne_nachweis_steht_im_grundsaetze_blatt_ganz_im_bild() -> void:
	var zeile: Control = (_o.inhalt_knoten() as EoGrundsaetzeBlattKnoten).nachweis_hinweis()
	assert_bool(zeile.visible).is_true()
	assert_float(_sichtbar()).is_equal_approx(zeile.size.y, 0.5)


# Nach einer Annahme kommt „Gilt ab der nächsten Zuweisung.“ dazu; die erste Zeile des Satzes bleibt ohne Rollen lesbar.
func test_ohne_nachweis_nach_der_annahme_beginnt_im_bild() -> void:
	var k := _o.inhalt_knoten() as EoGrundsaetzeBlattKnoten
	(k.get_node("Feld1") as Button).pressed.emit()
	(k.get_node("Setzen") as Button).pressed.emit()
	await _bilder()
	assert_int(_o.grundsaetze_blatt().kopf_zeilen().size()).is_equal(3)
	assert_float(_sichtbar()).is_greater_equal(GrundsaetzeBlatt.Werte.aus_text(
			_lesen(HostOberflaeche.PFAD_GRUNDSAETZE)).lesezeile_h)


# UX `kontor.md`, Layout Zones: Reiter, Felder und Knopfzeile bleiben unter `daumen_oben`.
func test_reiter_felder_und_knopf_stehen_unter_daumen_oben() -> void:
	var m: OberflaecheMasse = OberflaecheMasse.aus_text(_lesen(HostOberflaeche.PFAD_MASSE))
	var oben: float = _o.stapel().oben().daumen_oben(m, {"b": BILD.x, "h": BILD.y, "safe_o": SAFE_O, "safe_u": SAFE_U})
	assert_float((_o.inhalt_knoten().get_node("Reiter") as Control).global_position.y).is_greater_equal(oben - 0.5)
