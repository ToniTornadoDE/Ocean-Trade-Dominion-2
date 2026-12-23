## EO Story 028: Sheet mit den Ergebniskarten auf den Treffer Kerbe (GDD entscheidungs-oberflaeche.md Regel 17, Zeile
## „Kerbe (Nachweis)“; GDD nachweis.md Regel 4 und Game Feel „Tipp auf die Kerbe“; Karte Regel 15). Echte Oberfläche mit
## `FAKE_KARTE`, `FAKE_LS` (Kommando-Log und Nachweis-Lesesicht gesetzt) und `FAKE_KERN`; die Quelle der Karten ist die
## echte des Hosts ([method HostOberflaeche.ergebniskarten_quelle]). Texte des Nachweises aus `NwTexteFixture`.
## Der Teil von AC-72 mit echter Karte und Screenshot liegt außerhalb dieser Datei (Hauptsession).
extends GdUnitTestSuite

const Fx := preload("res://tests/unit/entscheidungs_oberflaeche/fixtures/eo_masse_fixture.gd")
const SZENE: String = "res://src/anzeige/oberflaeche/oberflaeche.tscn"
const EO_REF_BILD: Vector2i = Vector2i(390, 844)
## Skala der Geldwerte (GDD Zahlenformat: 100) und Fensterlänge 8 h (Nachweis AC-6).
const SKALA: int = 100
const ACHT_H_S: int = 28_800
## Linie Nord (EO-Fixtures) und die Einträge des Logs: Position 4 trägt den Eingriff 41 (Linie Nord), Position 5 den
## Eingriff 52 (zweite Kerbe), Position 6 den Kaikauf 63 (ohne Kerbe).
const LINIE_NORD: int = 3
const POS_NORD: int = 4
const POS_ZWEITE: int = 5
const POS_KAI: int = 6
const ID_NORD: int = 41
const ID_ZWEITE: int = 52
const ID_KAI: int = 63

## Linie Süd (zweite Kerbe) und Besitzer der eigenen Linien.
const LINIE_SUED: int = 4
const SPIELER: int = 0
## Kleinste Tippfläche in dp (Karte und Netzdarstellung, UI Requirements).
const TIPP_MIN: float = 44.0
## Kleinstes Bild (iPhone SE der ersten Generation).
const EO_KLEIN_BILD: Vector2i = Vector2i(320, 568)

var _netz: LiniennetzLesesicht
var _bild: SubViewport
var _ls: EoFakeLs
var _kern: EoFakeKern
var _karte: EoFakeKarte
var _o: Oberflaeche


func before_test() -> void:
	_kern = EoFakeKern.new()
	_ls = EoFakeLs.new()
	_ls.kern = _kern
	_ls.log = [_log(POS_NORD, ID_NORD), _log(POS_ZWEITE, ID_ZWEITE), _log(POS_KAI, ID_KAI)] as Array[LogEintrag]
	var sicht: NachweisLesesicht = NachweisLesesicht.new()
	sicht.skala_geld = SKALA
	sicht.fenster = [_fenster([_zeile(ID_NORD, LINIE_NORD, true, "Takt Nord kürzer."),
			_zeile(ID_ZWEITE, LINIE_NORD + 1, true, "Takt Süd kürzer."),
			_zeile(ID_KAI, 0, false, "Kai in Hamburg gekauft.")] as Array[NachweisLesesicht.Zeile])] \
			as Array[NachweisLesesicht.FensterSicht]
	_ls.nachweis = sicht
	_karte = auto_free(EoFakeKarte.new())
	_netz = LiniennetzLesesicht.new()
	_linie_setzen(LINIE_NORD, Linie.Status.AKTIV)
	_linie_setzen(LINIE_SUED, Linie.Status.AKTIV)
	_ls.liniennetz = _netz
	_bild = auto_free(SubViewport.new())
	_bild.size = EO_REF_BILD
	add_child(_bild)
	_o = load(SZENE).instantiate() as Oberflaeche
	_bild.add_child(_o)
	_o.einrichten(_ls, _kern, EoFakePrognose.new(), _karte, func(k: StringName) -> String: return String(k),
			EoFakeLs.brennpunkte_lesen, Fx.masse())
	_o.karte_zweig_werte_setzen(ErgebniskarteWerte.aus_text(FileAccess.get_file_as_string(HostOberflaeche.PFAD_ERGEBNISKARTE)),
			null, SchiffsPanel.Texte.aus_text(FileAccess.get_file_as_string(HostOberflaeche.PFAD_SCHIFFS_PANEL)), null, null, null)
	# Bausteine statt Satz (ADR-0015 Nachtrag 2026-12-22): Namen der Linien wie die Lesesichten der Darstellung.
	var b: ErgebniskarteDatenAusFenster.Bausteine = ErgebniskarteDatenAusFenster.Bausteine.new()
	b.namen = func(z: NachweisLesesicht.Zeile) -> PackedStringArray:
		return PackedStringArray([{LINIE_NORD: "Nord", LINIE_NORD + 1: "Süd"}.get(z.ziel, ""), "", ""])
	_o.ergebniskarten_quelle_setzen(HostOberflaeche.ergebniskarten_quelle(_ls,
			NachweisSatz.aus_text(NwTexteFixture.TABELLE_JSON), func(k: StringName) -> String: return String(k), -1, b))


# --- Fabrikfunktionen ----------------------------------------------------------------------------------------------

static func _log(position: int, eingriff: int) -> LogEintrag:
	var le: LogEintrag = LogEintrag.new()
	le.log_index = position
	le.eingriff_id = eingriff
	return le


static func _zeile(id: int, ziel: int, kerbe: bool, _satz_alt: String = "") -> NachweisLesesicht.Zeile:
	var z: NachweisLesesicht.Zeile = NachweisLesesicht.Zeile.new()
	z.eingriff_id = id
	z.art = NachweisSatz.ART_TAKT if kerbe else NachweisSatz.ART_LINIE_KAUFEN
	z.ziel = ziel
	z.alter_wert = 86_400
	z.neuer_wert = 43_200
	z.zustand = NachweisZustand.Wert.GESEHEN
	z.ermittelt = true
	z.se = 2
	z.sp = 1
	z.betrag = 630_000
	z.vergleich = 1
	z.hat_bahn = kerbe
	z.kerbe = kerbe
	return z


static func _fenster(zeilen: Array[NachweisLesesicht.Zeile]) -> NachweisLesesicht.FensterSicht:
	var f: NachweisLesesicht.FensterSicht = NachweisLesesicht.FensterSicht.new()
	f.zustand = NachweisZustand.Wert.GESEHEN
	f.ergebnisse_da = true
	f.laenge_s = ACHT_H_S
	f.zeilen = zeilen
	return f


func _linie_setzen(kennung: int, status: Linie.Status) -> void:
	var ls: LiniennetzLesesicht.LinienSicht = LiniennetzLesesicht.LinienSicht.new()
	ls.quelle = kennung
	ls.besitzer = SPIELER
	ls.status = status
	_netz._linien[kennung] = ls


# Zeile des Eingriffs [param id] im einzigen Fenster der Sicht.
func _zeile_von(id: int) -> NachweisLesesicht.Zeile:
	for z: NachweisLesesicht.Zeile in _ls.nachweis.fenster[0].zeilen:
		if z.eingriff_id == id:
			return z
	return null


# Knöpfe „Zur Linie“ in der Reihenfolge des Sheets.
func _knoepfe() -> Array[Button]:
	var aus: Array[Button] = []
	aus.assign(_sheet().find_children("ZurLinie*", "Button", true, false))
	return aus


func _sheet() -> ErgebniskartenSheet:
	return _o.find_child("ErgebniskartenSheet", true, false) as ErgebniskartenSheet


func _saetze(sheet: ErgebniskartenSheet) -> Array[String]:
	var aus: Array[String] = []
	for k: Ergebniskarte in sheet.karten():
		aus.append((k.find_child("Satz", true, false) as Label).text)
	return aus


# Ein Tipp zählt beim Loslassen, damit ein Wischer keiner ist.
func _tipp(gedrueckt: bool) -> InputEventMouseButton:
	var e: InputEventMouseButton = InputEventMouseButton.new()
	e.button_index = MOUSE_BUTTON_LEFT
	e.pressed = gedrueckt
	return e


# --- Regel 17, Kerbe -----------------------------------------------------------------------------------------------

func test_kerbe_ein_eintrag_oeffnet_ebene_1_mit_genau_dieser_karte_nur_oberkante_kein_kommando() -> void:
	_karte.rufe.clear()

	_karte.melden(Oberflaeche.TREFFER_KERBE, POS_NORD)

	assert_str(_o.offene_oberflaeche()).is_equal(Oberflaeche.ERGEBNISKARTEN)
	assert_int(_o._stapel.ebenen().size()).is_equal(1)
	var sheet: ErgebniskartenSheet = _sheet()
	assert_object(sheet).is_not_null()
	assert_array(_saetze(sheet)).is_equal(["Takt Nord von 24 h auf 12 h."] as Array[String])
	assert_array(_karte.ruf_namen()).is_equal([EoFakeKarte.RUF_SHEET_OBERKANTE] as Array[StringName])
	assert_int(_kern.gesendet.size()).is_equal(0)
	assert_int(_kern.geprueft.size()).is_equal(0)


func test_kerbe_zwei_positionen_zeigt_beide_karten_in_treffer_reihenfolge() -> void:
	_karte.melden_mehrere(Oberflaeche.TREFFER_KERBE, PackedInt64Array([POS_ZWEITE, POS_NORD]))

	assert_array(_saetze(_sheet())).is_equal(["Takt Süd von 24 h auf 12 h.", "Takt Nord von 24 h auf 12 h."] as Array[String])
	assert_int(_kern.gesendet.size()).is_equal(0)


func test_kerbe_ohne_quelle_oeffnet_leeres_sheet_ohne_fehler() -> void:
	_o.ergebniskarten_quelle_setzen(Callable())

	_karte.melden(Oberflaeche.TREFFER_KERBE, POS_NORD)

	assert_str(_o.offene_oberflaeche()).is_equal(Oberflaeche.ERGEBNISKARTEN)
	assert_object(_sheet()).is_null()


func test_kerbe_position_ohne_log_eintrag_ergibt_keine_karte() -> void:
	_karte.melden(Oberflaeche.TREFFER_KERBE, 99)

	assert_int(_sheet().karten().size()).is_equal(0)


# --- Nachweis Game Feel „Tipp auf die Kerbe“ -----------------------------------------------------------------------

func test_tipp_auf_kerbe_sheet_steht_im_selben_aufruf_ohne_tween() -> void:
	# Erstes Bild ≤ 100 ms und Stand nach 200 ms: Inhalt und Sichtbarkeit stehen synchron im Treffer-Aufruf, ohne Übergang
	# (damit auch bei reduzierter Bewegung ohne Übergang); kein Tween läuft.
	_karte.melden(Oberflaeche.TREFFER_KERBE, POS_NORD)

	var sheet: ErgebniskartenSheet = _sheet()
	assert_int(sheet.karten().size()).is_equal(1)
	assert_bool(sheet.is_visible_in_tree()).is_true()
	assert_int(get_tree().get_processed_tweens().size()).is_equal(0)


func test_karte_mit_kerbe_meldet_tipp_karte_ohne_kerbe_nicht() -> void:
	_karte.melden_mehrere(Oberflaeche.TREFFER_KERBE, PackedInt64Array([POS_NORD, POS_KAI]))
	var sheet: ErgebniskartenSheet = _sheet()
	var getippt: Array[int] = []
	sheet.karte_angetippt.connect(func(i: int) -> void: getippt.append(i))
	_karte.rufe.clear()

	for i: int in 2:
		sheet.karten()[i].gui_input.emit(_tipp(true))
		sheet.karten()[i].gui_input.emit(_tipp(false))

	assert_bool(sheet.karten()[0].ist_antippbar()).is_true()
	assert_bool(sheet.karten()[1].ist_antippbar()).is_false()
	assert_array(getippt).is_equal([0] as Array[int])
	assert_int(_kern.gesendet.size()).is_equal(0)
	assert_array(_karte.ruf_namen()).is_empty()


func test_karten_bleiben_nach_weiterem_bild_unveraendert() -> void:
	_karte.melden(Oberflaeche.TREFFER_KERBE, POS_NORD)
	var vorher: Ergebniskarte = _sheet().karten()[0]

	_o._process(0.0)

	assert_int(_sheet().karten().size()).is_equal(1)
	assert_bool(is_same(_sheet().karten()[0], vorher)).is_true()


# --- Knopf „Zur Linie“ (Regel 17, Zeile Kerbe; Nachweis UI Requirements, Reihenfolge in der Liste Punkt 5) ----------

func test_zur_linie_oeffnet_linien_panel_als_ebene_2_mit_linienfilter() -> void:
	_karte.melden(Oberflaeche.TREFFER_KERBE, POS_NORD)
	assert_array(_knoepfe()).has_size(1)
	assert_str(_knoepfe()[0].text).is_equal("Zur Linie")
	_karte.rufe.clear()

	_knoepfe()[0].pressed.emit()

	assert_str(_o.offene_oberflaeche()).is_equal(Oberflaeche.LINIE)
	assert_int(_o.offene_kennung()).is_equal(LINIE_NORD)
	assert_int(_o._stapel.ebenen().size()).is_equal(2)
	assert_array(_karte.ruf_namen()).contains([EoFakeKarte.RUF_LINIENFILTER])
	assert_int(_kern.gesendet.size()).is_equal(0)


func test_zur_linie_zurueck_fuehrt_wieder_zum_ergebnis() -> void:
	_karte.melden(Oberflaeche.TREFFER_KERBE, POS_NORD)
	_knoepfe()[0].pressed.emit()

	_o.zurueck()

	assert_str(_o.offene_oberflaeche()).is_equal(Oberflaeche.ERGEBNISKARTEN)
	assert_array(_knoepfe()).has_size(1)


func test_zur_linie_zwei_linien_je_ein_knopf_unter_seiner_karte() -> void:
	_karte.melden_mehrere(Oberflaeche.TREFFER_KERBE, PackedInt64Array([POS_NORD, POS_ZWEITE]))
	var knoepfe: Array[Button] = _knoepfe()
	assert_array(knoepfe).has_size(2)
	assert_int(knoepfe[0].get_index()).is_equal(_sheet().karten()[0].get_index() + 1)
	assert_int(knoepfe[1].get_index()).is_equal(_sheet().karten()[1].get_index() + 1)

	knoepfe[1].pressed.emit()

	assert_int(_o.offene_kennung()).is_equal(LINIE_SUED)


func test_zur_linie_zwei_karten_derselben_linie_ein_knopf_unter_der_letzten() -> void:
	_zeile_von(ID_ZWEITE).ziel = LINIE_NORD
	_karte.melden_mehrere(Oberflaeche.TREFFER_KERBE, PackedInt64Array([POS_NORD, POS_ZWEITE]))

	assert_array(_knoepfe()).has_size(1)
	assert_int(_knoepfe()[0].get_index()).is_equal(_sheet().karten()[1].get_index() + 1)


func test_zur_linie_fehlt_bei_aufgeloester_oder_unbekannter_linie() -> void:
	_linie_setzen(LINIE_NORD, Linie.Status.AUFGELOEST)
	_karte.melden(Oberflaeche.TREFFER_KERBE, POS_NORD)
	assert_array(_sheet().karten()).has_size(1)
	assert_array(_knoepfe()).is_empty()

	_netz._linien.erase(LINIE_SUED)
	_karte.melden(Oberflaeche.TREFFER_KERBE, POS_ZWEITE)
	assert_array(_sheet().karten()).has_size(1)
	assert_array(_knoepfe()).is_empty()


# Die Kennung des Ziels gleicht einer bestehenden Linie, meint aber einen Hafen oder ein Fach der Grundsätze.
func test_zur_linie_fehlt_bei_eingriff_ohne_linie() -> void:
	for art: StringName in [NachweisSatz.ART_KAI_KAUFEN, NachweisSatz.ART_GRUNDSATZ, NachweisSatz.ART_LINIE_AUFLOESEN]:
		_zeile_von(ID_NORD).art = art
		_karte.melden(Oberflaeche.TREFFER_KERBE, POS_NORD)
		assert_array(_sheet().karten()).has_size(1)
		assert_array(_knoepfe()).override_failure_message("Knopf bei %s" % art).is_empty()


func test_zur_linie_steht_bei_schiffszahl_und_neuer_linie() -> void:
	for art: StringName in [NachweisSatz.ART_SCHIFFSZAHL, NachweisSatz.ART_LINIE_KAUFEN]:
		_zeile_von(ID_NORD).art = art
		_karte.melden(Oberflaeche.TREFFER_KERBE, POS_NORD)
		assert_array(_knoepfe()).override_failure_message("kein Knopf bei %s" % art).has_size(1)


func test_zur_linie_tippflaeche_und_lage_in_beiden_bildern() -> void:
	for bild: Vector2i in [EO_REF_BILD, EO_KLEIN_BILD]:
		_bild.size = bild
		_karte.melden(Oberflaeche.TREFFER_KERBE, POS_NORD)
		await get_tree().process_frame
		await get_tree().process_frame
		var feld: Rect2 = _knoepfe()[0].get_global_rect()
		assert_float(feld.size.y).is_greater_equal(TIPP_MIN)
		assert_float(feld.size.x).is_greater_equal(TIPP_MIN)
		assert_bool(Rect2(Vector2.ZERO, bild).encloses(feld)).override_failure_message("%s liegt nicht im Bild %s" % [feld, bild]) \
				.is_true()


# --- „Liste → Karte“ (Nachweis Regel 4, Game Feel) -----------------------------------------------------------------

const BAHN: Array[Vector2] = [Vector2(10.0, 20.0), Vector2(30.0, 40.0)]


func _tippen(index: int) -> void:
	for gedrueckt: bool in [true, false]:
		_sheet().karten()[index].gui_input.emit(_tipp(gedrueckt))


# Bahnen, die die Karte jetzt zeigen soll; `null`, wenn sie sich nach allen Nachweisen richtet.
func _bahnen() -> Variant:
	var quelle: Callable = _karte.get(&"_nachweis_bahnen_quelle")
	return quelle.call(_ls.snapshot()) if quelle.is_valid() else null


func _bahn_quelle_legen() -> Array[int]:
	var bezuege: Array[int] = []
	_o.bahn_quelle_setzen(func(_s: Snapshot, bezug: int) -> Array[PackedVector2Array]:
		bezuege.append(bezug)
		return [PackedVector2Array(BAHN)] as Array[PackedVector2Array])
	return bezuege


func test_liste_karte_tipp_zeigt_bahn_des_eingriffs_ueber_dem_halben_sheet() -> void:
	for bild: Vector2i in [EO_REF_BILD, EO_KLEIN_BILD]:
		# Arrange
		_bild.size = bild
		var bezuege: Array[int] = _bahn_quelle_legen()
		_karte.melden_mehrere(Oberflaeche.TREFFER_KERBE, PackedInt64Array([POS_NORD, POS_ZWEITE]))
		assert_that(_bahnen()).is_null()

		# Act
		_tippen(1)
		await get_tree().process_frame
		await get_tree().process_frame

		# Assert
		assert_array(_bahnen()).is_equal([PackedVector2Array(BAHN)])
		assert_int(bezuege.back()).is_equal(ID_ZWEITE)
		var oben: float = _o.sheet().get_global_rect().position.y
		assert_float(oben).is_greater_equal(float(bild.y) * 0.5 - 1.0)
		assert_float(_karte.get(&"_halbblatt_oben")).is_equal_approx(oben, 1.0)
		assert_array(_kern.gesendet).is_empty()
		_o.schliessen()


func test_liste_karte_endet_mit_schliessen_ebene_2_und_neuem_besuch() -> void:
	for weg: Callable in [func() -> void: _o.schliessen(), func() -> void: _knoepfe()[0].pressed.emit(),
			func() -> void: _o.neuer_besuch(), func() -> void: _karte.melden(Oberflaeche.TREFFER_HAFEN, 1)]:
		# Arrange
		_bahn_quelle_legen()
		_karte.melden(Oberflaeche.TREFFER_KERBE, POS_NORD)
		_tippen(0)
		assert_that(_bahnen()).is_not_null()

		# Act
		weg.call()

		# Assert
		assert_that(_bahnen()).is_null()
		assert_float(_karte.get(&"_halbblatt_oben")).is_equal(float(EO_REF_BILD.y))
		_o.schliessen()


func test_liste_karte_ohne_quelle_bleibt_ohne_wirkung() -> void:
	_karte.melden(Oberflaeche.TREFFER_KERBE, POS_NORD)

	_tippen(0)

	assert_that(_bahnen()).is_null()
	assert_float(_karte.get(&"_halbblatt_oben")).is_equal(INF)


# Zieht den Finger auf der ersten Karte um [param weg] dp nach oben, durch den Viewport.
func _wischen(weg: float) -> void:
	var ort: Vector2 = _sheet().karten()[0].get_global_rect().get_center()
	for schritt: Array in [[true, 0.0], [false, weg]]:
		var e: InputEventMouseButton = _tipp(schritt[0])
		e.button_mask = MOUSE_BUTTON_MASK_LEFT if schritt[0] else 0
		e.position = ort - Vector2(0.0, schritt[1])
		e.global_position = e.position
		_bild.push_input(e, true)


func test_liste_karte_wischen_auf_der_karte_ist_kein_tipp() -> void:
	# Arrange
	_bahn_quelle_legen()
	_karte.melden(Oberflaeche.TREFFER_KERBE, POS_NORD)
	await get_tree().process_frame
	await get_tree().process_frame

	# Act + Assert: 20 dp sind Wischen, 2 dp ein Tipp.
	_wischen(20.0)
	assert_that(_bahnen()).is_null()
	_wischen(2.0)
	assert_that(_bahnen()).is_not_null()
