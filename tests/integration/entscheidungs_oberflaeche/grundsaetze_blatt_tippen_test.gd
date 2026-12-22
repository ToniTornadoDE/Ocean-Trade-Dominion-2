## Review 2026-12-22 (EO Story 015): Das Grundsätze-Blatt öffnete ohne Zeichenknoten und ohne geltende Wahlen. Echte
## [Oberflaeche], Tipps gehen als Eingabeereignisse durch den Viewport, je Bild kommt eine neue Snapshot-ID.
extends GdUnitTestSuite

const SZENE: String = "res://src/anzeige/oberflaeche/oberflaeche.tscn"
const EO_REF_BILD: Vector2i = Vector2i(390, 844)
const BESITZER: int = 1
const REGELN: Dictionary = {"kurz_teu": 60, "kais_max": 4}
## Bilder zwischen Drücken und Loslassen.
const BILDER_GEDRUECKT: int = 5

var _ls: EoFakeLs
var _kern: EoFakeKern
var _bild: SubViewport
var _o: Oberflaeche
var _geltende: Dictionary


func before_test() -> void:
	_geltende = {"am_kai": "zuerst_da", "beim_laden": "aelteste", "bei_stau": "voll_laden"}
	_kern = EoFakeKern.new()
	_ls = EoFakeLs.new()
	_ls.kern = _kern
	_bild = auto_free(SubViewport.new())
	_bild.size = EO_REF_BILD
	add_child(_bild)
	_o = load(SZENE).instantiate() as Oberflaeche
	_bild.add_child(_o)
	_o.set_process(false)
	_o.einrichten(_ls, _kern, EoFakePrognose.new(), auto_free(EoFakeKarte.new()), HostOberflaeche.schluessel_als_text,
			EoFakeLs.brennpunkte_lesen, OberflaecheMasse.aus_text(_lesen(HostOberflaeche.PFAD_MASSE)))
	_o.zeit_quelle_setzen(func() -> int: return 0)
	var zeile_h: float = PrognoseZeile.Werte.aus_text(_lesen(HostOberflaeche.PFAD_PROGNOSE_ZEILE)).zeile_h
	_o.kontor_werte_setzen(Abrechnungsbogen.Werte.aus_text(_lesen(HostOberflaeche.PFAD_BOGEN)),
			GrundsaetzeBlatt.Werte.aus_text(_lesen(HostOberflaeche.PFAD_GRUNDSAETZE)), null, null, null, zeile_h)
	_o.kontor_quellen_setzen(Callable(), BESITZER, Callable(), Callable(), REGELN)
	_o.grundsaetze_quelle_setzen(func(_s: Snapshot) -> Dictionary: return _geltende)
	_o.leiste().kontor_getippt.emit()
	_o._kontor_eintrag(Kontor.EINTRAG_GRUNDSAETZE)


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


func _tippen(pfad: String) -> void:
	await _naechstes_bild()
	await _naechstes_bild()
	var ort: Vector2 = _knopf(pfad).get_global_rect().get_center()
	_taste(ort, true)
	for _i: int in BILDER_GEDRUECKT:
		await _naechstes_bild()
	_taste(ort, false)
	await _naechstes_bild()


func _knopf(pfad: String) -> Button:
	return _o.inhalt_knoten().get_node(pfad) as Button


func test_grundsaetze_blatt_zeigt_reiter_felder_und_die_geltende_wahl() -> void:
	await _naechstes_bild()
	assert_str(String(_o.offene_oberflaeche())).is_equal(String(Oberflaeche.GRUNDSAETZE))
	assert_str(_knopf("Reiter/Reiter0").text).is_equal("Am Kai")
	assert_bool(_knopf("Reiter/Reiter0").button_pressed).is_true()
	assert_str(_knopf("Feld0").text).is_equal("Wer zuerst kommt\ngilt jetzt")
	assert_bool(_knopf("Feld0").disabled).is_true()
	assert_str(_knopf("Feld1").text).is_equal("Dichter Takt zuerst")
	assert_bool(_knopf("Feld1").disabled).is_false()
	assert_bool(_knopf("Setzen").disabled).is_true()


func test_grundsaetze_blatt_tippen_waehlt_und_setzen_sendet_genau_ein_kommando() -> void:
	await _tippen("Feld1")
	assert_bool(_knopf("Feld1").button_pressed).is_true()
	assert_int(_kern.gesendet.size()).is_equal(0)
	await _tippen("Setzen")
	assert_int(_kern.gesendet.size()).is_equal(1)
	var k: Kommando = _kern.gesendet[0]
	assert_str(String(k.art)).is_equal(String(EngpassApi.ART_GRUNDSATZ_SETZEN))
	assert_int(k.besitzer).is_equal(BESITZER)
	assert_str(String(k.nutzdaten["fach"])).is_equal("am_kai")
	assert_str(String(k.nutzdaten["wahl"])).is_equal("dichter_takt")
	assert_str(_knopf("Feld1").text).contains("Maßnahme gesetzt")
	# Regel 11: das Blatt bleibt nach der Annahme offen.
	assert_str(String(_o.offene_oberflaeche())).is_equal(String(Oberflaeche.GRUNDSAETZE))


func test_grundsaetze_blatt_reiterwechsel_verwirft_wahl_und_verschiebt_den_knopf_nicht() -> void:
	await _tippen("Feld1")
	var oben: float = _knopf("Setzen").global_position.y
	await _tippen("Reiter/Reiter2")
	await _naechstes_bild()
	assert_int(_o.grundsaetze_blatt().reiter_aktiv()).is_equal(GrundsaetzeBlatt.REITER_BEI_STAU)
	assert_int(_o.grundsaetze_blatt().weg().wahl()).is_equal(KommandoWeg.KEINE_WAHL)
	assert_str(_knopf("Feld0").text).is_equal("Voll laden\ngilt jetzt")
	assert_object(_o.inhalt_knoten().get_node_or_null("Feld2")).is_null()
	assert_float(_knopf("Setzen").global_position.y).is_equal_approx(oben, 0.5)


func test_grundsaetze_blatt_neue_geltende_wahl_kommt_mit_dem_naechsten_snapshot() -> void:
	_geltende = {"am_kai": "dichter_takt", "beim_laden": "aelteste", "bei_stau": "voll_laden"}
	await _naechstes_bild()
	assert_bool(_knopf("Feld1").disabled).is_true()
	assert_bool(_knopf("Feld0").disabled).is_false()


func test_grundsaetze_blatt_ausserhalb_von_live_gesperrt_mit_text() -> void:
	await _tippen("Feld1")
	_kern.live = false
	await _naechstes_bild()
	assert_bool(_knopf("Setzen").disabled).is_true()
	assert_str(_knopf("Setzen").text).is_equal(String(BrennpunkteLesesicht.SPERRE_NICHT_LIVE))


func test_grundsaetze_blatt_beim_warten_auf_das_journal_bleibt_offen() -> void:
	_kern.antwort_senden = PruefErgebnis.new()
	_kern.antwort_senden.offen = true
	await _tippen("Feld1")
	await _tippen("Setzen")
	assert_bool(_o.eingabe_frei()).is_false()
	_o.zurueck()
	assert_str(String(_o.offene_oberflaeche())).is_equal(String(Oberflaeche.GRUNDSAETZE))
	assert_object(_o.kommando_weg(_o.stapel().oben())).is_same(_o.grundsaetze_blatt().weg())
