## EO Story 001: Leiste (AC-9), Kartentreffer (AC-21) und Eingabesperre im Zustand Einstieg (AC-42), dazu ein Snapshot je
## Bild und der Architektur-Scan „nur die Oberfläche nennt KommandoPort und PrognosePort“. Tipps laufen als echte
## Maus-Ereignisse über den Viewport, damit die rekursive Sperre geprüft wird und nicht nur ein Signal.
extends GdUnitTestSuite

const SZENE: String = "res://src/anzeige/oberflaeche/oberflaeche.tscn"
const ANZEIGE: String = "res://src/anzeige"
const OBERFLAECHE: String = "res://src/anzeige/oberflaeche"
const NUR_OBERFLAECHE: Array[String] = ["KommandoPort", "PrognosePort"]
## Wortlaute aus GDD Regel 2 und AC-9 als Fixture der Sprachschlüssel.
const TEXTE: Dictionary = {
	&"eo_leiste_brennpunkte_n": "{n} Brennpunkte",
	&"eo_leiste_brennpunkte": "Brennpunkte",
	&"eo_leiste_kontor": "Kontor",
	&"eo_leiste_nah": "Nah",
	&"eo_leiste_welt": "Welt",
}
## Kennungen aus AC-21 (Brennpunkt Rotterdam, Hafen Hamburg, eigene Linie Nord, fremde Linie).
const BRENNPUNKT_ROTTERDAM: int = 7
const HAFEN_HAMBURG: int = 1
const LINIE_NORD: int = 3
const FREMDE_LINIE: int = 12
## Bild von `EO_REF` (GDD Fixtures); der Headless-Viewport ist zu klein für echte Tipps.
const EO_REF_BILD: Vector2i = Vector2i(390, 844)

var _ls: EoFakeLs
var _kern: EoFakeKern
var _karte: EoFakeKarte
var _o: Oberflaeche


func before_test() -> void:
	_kern = EoFakeKern.new()
	_ls = EoFakeLs.new()
	_ls.kern = _kern
	_karte = auto_free(EoFakeKarte.new())
	var bild: SubViewport = auto_free(SubViewport.new())
	bild.size = EO_REF_BILD
	add_child(bild)
	_o = load(SZENE).instantiate() as Oberflaeche
	bild.add_child(_o)
	_o.einrichten(_ls, _kern, EoFakePrognose.new(), _karte, func(k: StringName) -> String: return TEXTE[k],
			EoFakeLs.brennpunkte_lesen)


# AC-9: 3 gemeldet, 1 mit Maßnahme: links „2 Brennpunkte“ als Primärknopf, Mitte „Kontor“, rechts „Nah“.
func test_leiste_mit_drei_gemeldeten_davon_einem_gesetzt_zeigt_zwei_brennpunkte_kontor_und_nah() -> void:
	_ls.brennpunkte_gesetzt = [false, true, false]

	_o._process(0.0)

	var pillen: Array[Button] = _o.leiste().pillen()
	assert_int(pillen.size()).is_equal(3)
	assert_str(pillen[0].text).is_equal("2 Brennpunkte")
	assert_str(pillen[0].theme_type_variation).is_equal(Leiste.STIL_PRIMAER)
	assert_str(pillen[1].text).is_equal("Kontor")
	assert_str(pillen[2].text).is_equal("Nah")


# AC-9: ohne offene Brennpunkte steht „Brennpunkte“ als Umriss, auch wenn alle gemeldeten eine Maßnahme haben.
func test_leiste_ohne_offene_brennpunkte_zeigt_brennpunkte_als_umriss() -> void:
	_ls.brennpunkte_gesetzt = [false, true, false]
	_o._process(0.0)
	_ls.brennpunkte_gesetzt = [true, true]

	_o._process(0.0)

	var pille: Button = _o.leiste().pillen()[0]
	assert_str(pille.text).is_equal("Brennpunkte")
	assert_str(pille.theme_type_variation).is_equal(Leiste.STIL_UMRISS)


# AC-9: Tipp auf „Nah“ ruft die Karte Nah, der Knopf zeigt „Welt“; der nächste Tipp ruft Welt und zeigt wieder „Nah“.
func test_tipp_auf_nah_ruft_die_karte_nah_und_der_knopf_zeigt_welt() -> void:
	await _layout()
	var knopf: Button = _o.leiste().pillen()[2]

	_tippen(knopf)

	assert_array(_karte.ruf_namen()).is_equal([EoFakeKarte.RUF_NAH])
	assert_str(knopf.text).is_equal("Welt")
	_tippen(knopf)
	assert_array(_karte.ruf_namen()).is_equal([EoFakeKarte.RUF_NAH, EoFakeKarte.RUF_WELT])
	assert_str(knopf.text).is_equal("Nah")


# ADR-0007 §1: je Bild genau ein snapshot(); die Leiste folgt dem Snapshot des Bildes.
func test_oberflaeche_liest_je_bild_genau_einen_snapshot() -> void:
	_ls.brennpunkte_gesetzt = [false]

	for i: int in 3:
		_o._process(0.0)

	assert_int(_ls.aufrufe).is_equal(3)
	assert_int(_o.snapshot().snapshot_id).is_equal(3)
	assert_int(_o.leiste().offene()).is_equal(1)


# AC-21: Brennpunkt, Hafen, eigene Linie, fremde Linie, leer öffnen nach Regel 17 und schließen zuletzt den Stapel.
func test_treffer_folge_oeffnet_nach_regel_17_und_leer_schliesst_den_stapel() -> void:
	var erwartet: Array[Array] = [
		[Oberflaeche.TREFFER_BRENNPUNKT, BRENNPUNKT_ROTTERDAM, Oberflaeche.BRENNPUNKT,
				[EoFakeKarte.RUF_FOKUS, [BRENNPUNKT_ROTTERDAM]]],
		[Oberflaeche.TREFFER_HAFEN, HAFEN_HAMBURG, Oberflaeche.HAFEN, [EoFakeKarte.RUF_HAFENAUSWAHL, HAFEN_HAMBURG]],
		[Oberflaeche.TREFFER_EIGENE_LINIE, LINIE_NORD, Oberflaeche.LINIE, [EoFakeKarte.RUF_LINIENFILTER, LINIE_NORD]],
		[Oberflaeche.TREFFER_FREMDE_LINIE, FREMDE_LINIE, Oberflaeche.INFOKARTE_FREMDE_LINIE, null],
	]
	for schritt: Array in erwartet:
		# Story 004 (Regel 20): jede Öffnung meldet zusätzlich die Sheet-Oberkante; gezählt werden hier die übrigen Rufe.
		_karte.rufe = _karte.rufe.filter(func(r: Array) -> bool: return r[0] != EoFakeKarte.RUF_SHEET_OBERKANTE)
		var rufe_vorher: int = _karte.rufe.size()

		_karte.melden(schritt[0], schritt[1])
		_karte.rufe = _karte.rufe.filter(func(r: Array) -> bool: return r[0] != EoFakeKarte.RUF_SHEET_OBERKANTE)

		assert_str(_o.offene_oberflaeche()).is_equal(schritt[2])
		assert_int(_o.offene_kennung()).is_equal(schritt[1])
		assert_bool(_o.sheet().visible).is_true()
		assert_bool(_o.leiste().visible).is_false()
		if schritt[3] == null:
			assert_int(_karte.rufe.size()).is_equal(rufe_vorher)
		else:
			assert_int(_karte.rufe.size()).is_equal(rufe_vorher + 1)
			assert_array(_karte.rufe.back()).is_equal(schritt[3])

	_karte.melden(Oberflaeche.TREFFER_LEER, -1)

	assert_str(_o.offene_oberflaeche()).is_equal(Oberflaeche.KEINE)
	assert_bool(_o.sheet().visible).is_false()
	assert_bool(_o.leiste().visible).is_true()


# Karte meldet Brennpunkt-Treffer als [kennung, ort]; der Fokus bekommt das Paar, damit die Karte nicht raten muss.
func test_brennpunkt_treffer_mit_ort_fokussiert_das_paar() -> void:
	_karte.melden_mehrere(Oberflaeche.TREFFER_BRENNPUNKT,
			PackedInt64Array([BRENNPUNKT_ROTTERDAM, Karte.BRENNPUNKT_ORT_HAFEN]))

	var fokus: Array = _karte.rufe.filter(func(r: Array) -> bool: return r[0] == EoFakeKarte.RUF_FOKUS)
	assert_array(fokus.back()).is_equal(
			[EoFakeKarte.RUF_FOKUS, [[BRENNPUNKT_ROTTERDAM, Karte.BRENNPUNKT_ORT_HAFEN]]])


# AC-21: kein Treffer, auch nicht die Kerbe, öffnet das Schiffs-Panel.
func test_kein_treffer_oeffnet_das_schiffs_panel() -> void:
	var geoeffnet: Array[StringName] = []
	_o.oberflaeche_gewechselt.connect(func(art: StringName, _k: int) -> void: geoeffnet.append(art))

	for art: StringName in [Oberflaeche.TREFFER_KERBE, Oberflaeche.TREFFER_BRENNPUNKT, Oberflaeche.TREFFER_HAFEN,
			Oberflaeche.TREFFER_EIGENE_LINIE, Oberflaeche.TREFFER_FREMDE_LINIE, Oberflaeche.TREFFER_LEER]:
		_karte.melden(art, 1)

	assert_array(geoeffnet).is_equal([Oberflaeche.ERGEBNISKARTEN, Oberflaeche.BRENNPUNKT, Oberflaeche.HAFEN,
			Oberflaeche.LINIE, Oberflaeche.INFOKARTE_FREMDE_LINIE, Oberflaeche.KEINE])


# AC-42: Bei stehendem Schritt öffnen Tipps auf Leiste und Hinweisband nichts, senden nichts und rufen die Karte nicht.
func test_stehender_schritt_tipps_auf_leiste_und_hinweisband_bewirken_nichts() -> void:
	_o.hinweisband().visible = true
	await _layout()
	var fake_19: EoFake19 = EoFake19.new(_o)

	fake_19.schritt_melden(true)
	for knopf: Button in _o.leiste().pillen():
		_tippen(knopf)
	_tippen(_o.hinweisband())

	assert_str(_o.offene_oberflaeche()).is_equal(Oberflaeche.KEINE)
	assert_str(_o.leiste().pillen()[2].text).is_equal("Nah")
	assert_array(_kern.gesendet).is_empty()
	assert_array(_karte.rufe).is_empty()
	for bereich: Control in [_o.leiste(), _o.hinweisband(), _o.sheet()]:
		assert_int(bereich.mouse_behavior_recursive).is_equal(Control.MOUSE_BEHAVIOR_DISABLED)
		assert_int(bereich.focus_behavior_recursive).is_equal(Control.FOCUS_BEHAVIOR_DISABLED)


# AC-42: Ein Tipp auf ein offenes Sheet (von 19 geöffnet) und ein Kartentreffer bewirken bei stehendem Schritt nichts.
func test_stehender_schritt_tipp_auf_offenes_sheet_und_treffer_bewirken_nichts() -> void:
	var fake_19: EoFake19 = EoFake19.new(_o)
	fake_19.schritt_melden(true)
	fake_19.brennpunkt_sheet_oeffnen(BRENNPUNKT_ROTTERDAM)
	await _layout()
	_karte.rufe.clear()  # Story 004 (Regel 20): das Öffnen durch 19 meldet die Oberkante; geprüft wird danach.

	_tippen(_o.sheet())
	_karte.melden(Oberflaeche.TREFFER_HAFEN, HAFEN_HAMBURG)
	_karte.melden(Oberflaeche.TREFFER_LEER, -1)

	assert_str(_o.offene_oberflaeche()).is_equal(Oberflaeche.BRENNPUNKT)
	assert_int(_o.offene_kennung()).is_equal(BRENNPUNKT_ROTTERDAM)
	assert_array(_kern.gesendet).is_empty()
	assert_array(_kern.geprueft).is_empty()
	assert_array(_karte.rufe).is_empty()


# AC-42: Der Ruf „Hervorheben“ von 19 wirkt bei stehendem Schritt.
func test_stehender_schritt_ruf_hervorheben_wirkt() -> void:
	var fake_19: EoFake19 = EoFake19.new(_o)
	fake_19.schritt_melden(true)

	fake_19.hervorheben(Oberflaeche.HERVORHEBEN_LEISTE)

	assert_str(_o.hervorgehoben()).is_equal(Oberflaeche.HERVORHEBEN_LEISTE)
	fake_19.hervorheben(Oberflaeche.HERVORHEBEN_HINWEISBAND)
	assert_str(_o.hervorgehoben()).is_equal(Oberflaeche.HERVORHEBEN_HINWEISBAND)


# AC-42: Beim Drehen liegt die Querformat-Ebene über allem und ihre Sperre vor der des Einstiegs; zurück im Hochformat
# gilt wieder die Einstieg-Sperre, das offene Sheet bleibt.
func test_stehender_schritt_querformat_liegt_ueber_allem() -> void:
	var fake_19: EoFake19 = EoFake19.new(_o)
	fake_19.schritt_melden(true)
	fake_19.brennpunkt_sheet_oeffnen(BRENNPUNKT_ROTTERDAM)

	_o.querformat_setzen(true)

	assert_int(_o.eingabe_sperre().wirksam()).is_equal(EingabeSperre.Grund.QUERFORMAT)
	assert_bool(_o.querformat_ebene().visible).is_true()
	assert_int(_o.querformat_ebene().get_index()).is_equal(_letzter_control_index())
	_o.querformat_setzen(false)
	assert_int(_o.eingabe_sperre().wirksam()).is_equal(EingabeSperre.Grund.EINSTIEG)
	assert_bool(_o.querformat_ebene().visible).is_false()
	assert_str(_o.offene_oberflaeche()).is_equal(Oberflaeche.BRENNPUNKT)


# Gegenprobe zu AC-42: Endet der Schritt, öffnet ein Tipp auf die Leiste wieder (die Tipps erreichen die Knöpfe).
func test_schritt_endet_tipp_auf_brennpunkte_oeffnet_die_liste() -> void:
	await _layout()
	var fake_19: EoFake19 = EoFake19.new(_o)
	fake_19.schritt_melden(true)
	fake_19.schritt_melden(false)

	_tippen(_o.leiste().pillen()[0])

	assert_str(_o.offene_oberflaeche()).is_equal(Oberflaeche.BRENNPUNKTLISTE)
	assert_int(_o.leiste().mouse_behavior_recursive).is_equal(Control.MOUSE_BEHAVIOR_INHERITED)


# ADR-0008 Architektur-Scan: Außerhalb von src/anzeige/oberflaeche/ nennt kein Darstellungscode KommandoPort oder PrognosePort.
func test_nur_die_oberflaeche_nennt_kommando_und_prognose_port() -> void:
	var treffer: Array[String] = []

	for pfad: String in _dateien(ANZEIGE):
		if pfad.begins_with(OBERFLAECHE + "/"):
			continue
		treffer.append_array(_scan(pfad, FileAccess.get_file_as_string(pfad)))

	assert_array(treffer).is_empty()
	assert_array(_scan("kopie.gd", "var k: KommandoPort = null\n")).is_not_empty()
	assert_array(_scan("kopie.gd", "## KommandoPort nur in Kommentaren\n")).is_empty()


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
		_o.get_viewport().push_input(e)


func _letzter_control_index() -> int:
	var letzter: int = -1
	for kind: Node in _o.get_children():
		if kind is Control:
			letzter = kind.get_index()
	return letzter


func _dateien(pfad: String) -> Array[String]:
	var ergebnis: Array[String] = []
	for datei: String in DirAccess.get_files_at(pfad):
		if datei.ends_with(".gd"):
			ergebnis.append(pfad.path_join(datei))
	for ordner: String in DirAccess.get_directories_at(pfad):
		ergebnis.append_array(_dateien(pfad.path_join(ordner)))
	return ergebnis


# Treffer je Codezeile (Kommentare ausgenommen) für die Bezeichner aus NUR_OBERFLAECHE.
func _scan(name: String, text: String) -> Array[String]:
	var treffer: Array[String] = []
	var zeilen: PackedStringArray = text.split("\n")
	for i: int in zeilen.size():
		var code: String = zeilen[i]
		var m: RegExMatch = RegEx.create_from_string("(^|\\s)#").search(code)
		if m != null:
			code = code.substr(0, m.get_start())
		for bezeichner: String in NUR_OBERFLAECHE:
			if RegEx.create_from_string("(?<![\\w.])" + bezeichner + "\\b").search(code) != null:
				treffer.append("%s:%d %s" % [name, i + 1, bezeichner])
	return treffer
