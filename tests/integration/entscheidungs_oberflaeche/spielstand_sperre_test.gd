## Sperre über der Karte in der echten Szene `oberflaeche.tscn` (GDD Spielstand AC-40, Meldungen „Woanders geöffnet,
## Sichern hängt“; UX-Spec `spielstand.md`, Zustand Gesperrt). Tipps laufen als echte Maus-Ereignisse.
extends GdUnitTestSuite

const SZENE: String = "res://src/anzeige/oberflaeche/oberflaeche.tscn"
const MELDUNGEN: String = "res://assets/data/darstellung/spielstand_meldungen.json"
const BILDER: Array[Vector2i] = [Vector2i(390, 844), Vector2i(375, 568)]
const SAFE_O: float = 47.0
const SAFE_U: float = 34.0
const BEDIEN_MIN: float = 48.0


## Lesesicht des Spielstands mit gesteuertem Sicherungsstatus; Vorrang und Aktionen bleiben die echten.
class SteuerSicht extends SpielstandLesesicht:
	var status: SpeicherStatus.Wert = SpeicherStatus.Wert.GESICHERT

	func _status() -> SpeicherStatus.Wert:
		return status


## Lesesicht des Kerns, deren Snapshot und Kernstatus der Test hält.
class StatusLs extends EoFakeLs:
	var status: KernStatus = KernStatus.new()

	func kern_status() -> KernStatus:
		return status


var _ls: StatusLs
var _sicht: SteuerSicht
var _werte: SpielstandMeldungenWerte
var _o: Oberflaeche
var _bild: SubViewport
var _neu_laden: int = 0
var _eintraege: Array[StringName] = []
var _wechsel: Array[bool] = []


func before_test() -> void:
	_neu_laden = 0
	_eintraege = []
	_wechsel = []
	_ls = StatusLs.new()
	_ls.status.zustand = KernZustand.LIVE
	_sicht = SteuerSicht.new(SpeicherUmgebung.new(FakeAdapter.new(), AuftragsZaehler.new()), null, _ls.status)
	_werte = SpielstandMeldungenWerte.aus_text(FileAccess.get_file_as_string(MELDUNGEN))
	_bild = auto_free(SubViewport.new())
	_bild.size = BILDER[0]
	add_child(_bild)
	_o = load(SZENE).instantiate() as Oberflaeche
	_bild.add_child(_o)
	_o.set_process(false)
	# Ohne Werte des Hinweisbands: Die Sperre hängt nicht am Band.
	_o.einrichten(_ls, EoFakeKern.new(), EoFakePrognose.new(), auto_free(EoFakeKarte.new()), EoFakeLs.schluessel_als_text,
			EoFakeLs.brennpunkte_lesen, null, _sicht, null, _werte)
	_bild_setzen(BILDER[0])
	_o.spielstand_neu_laden_getippt.connect(func() -> void: _neu_laden += 1)
	_o.spielstand_eintrag_gewaehlt.connect(func(e: StringName) -> void: _eintraege.append(e))
	_o.spielstand_sperre_gewechselt.connect(func(steht: bool) -> void: _wechsel.append(steht))


func _bild_setzen(groesse: Vector2i) -> void:
	_bild.size = groesse
	_o.bild_setzen({"b": float(groesse.x), "h": float(groesse.y), "safe_o": SAFE_O, "safe_u": SAFE_U}, SAFE_O)


func _sperren(kennung: StringName) -> void:
	_ls.status.zustand = KernZustand.PAUSIERT
	_ls.status.grund = kennung
	if kennung == SpielstandLesesicht.SPERRE_WOANDERS_GEOEFFNET:
		_sicht.status = SpeicherStatus.Wert.GESPERRT
	_o._process(0.0)
	await _layout()


func _layout() -> void:
	await get_tree().process_frame
	await get_tree().process_frame


func _tippen(punkt: Vector2) -> void:
	for gedrueckt: bool in [true, false]:
		var e: InputEventMouseButton = InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_LEFT
		e.pressed = gedrueckt
		e.position = punkt
		e.global_position = punkt
		_bild.push_input(e)
	await get_tree().process_frame


func _tippen_auf(aktion: StringName) -> void:
	await _tippen(_o.sperre_ueber_der_karte().knopf(aktion).get_global_rect().get_center())


func test_ohne_grund_steht_keine_sperre() -> void:
	_o._process(0.0)

	assert_bool(_o.sperre_ueber_der_karte().visible).is_false()
	assert_array(_wechsel).is_empty()


# AC-40 und „Sichern hängt“: Titel, Satz und beide Knöpfe aus den Daten, in der Reihenfolge des GDD
func test_jeder_grund_zeigt_titel_satz_und_beide_knoepfe() -> void:
	for kennung: StringName in [SpielstandLesesicht.SPERRE_SICHERN_HAENGT, SpielstandLesesicht.SPERRE_WOANDERS_GEOEFFNET]:
		await _sperren(kennung)

		var s: SpielstandSperre = _o.sperre_ueber_der_karte()
		assert_bool(s.is_visible_in_tree()).is_true()
		assert_str(s.titel_text()).is_equal(_werte.sperre_titel(kennung)).is_not_empty()
		assert_str(s.satz_text()).is_equal(_werte.sperre_text(kennung)).is_not_empty()
		assert_array(s.aktionen()).is_equal(SpielstandLesesicht.SPERRE_AKTIONEN)
		for a: StringName in s.aktionen():
			assert_str(s.knopf(a).text).is_equal(_werte.aktion_text(a))
	assert_array(_wechsel).is_equal([true])


func test_knoepfe_liegen_in_der_safe_area_und_sind_gross_genug() -> void:
	await _sperren(SpielstandLesesicht.SPERRE_WOANDERS_GEOEFFNET)
	for groesse: Vector2i in BILDER:
		_bild_setzen(groesse)
		await _layout()

		var s: SpielstandSperre = _o.sperre_ueber_der_karte()
		assert_vector(s.get_global_rect().size).is_equal(Vector2(groesse))
		assert_float(s.titel_rechteck().position.y).is_greater_equal(SAFE_O)
		for a: StringName in s.aktionen():
			var r: Rect2 = s.knopf(a).get_global_rect()
			assert_float(r.size.y).is_greater_equal(BEDIEN_MIN)
			assert_float(r.end.y).is_less_equal(groesse.y - SAFE_U)


func test_tipps_melden_neu_laden_und_exportieren() -> void:
	await _sperren(SpielstandLesesicht.SPERRE_SICHERN_HAENGT)

	await _tippen_auf(&"neu_laden")
	assert_int(_neu_laden).is_equal(1)
	await _tippen_auf(&"exportieren")
	assert_array(_eintraege).is_equal([SpielstandLesesicht.EINTRAG_EXPORTIEREN] as Array[StringName])


# Der Befund: Die Sperre kam während des Laufs der Rückkehr. Sie steht darüber und bleibt bedienbar.
func test_sperre_wirkt_auch_waehrend_des_laufs() -> void:
	_o.lauf_beginnt()
	await _sperren(SpielstandLesesicht.SPERRE_WOANDERS_GEOEFFNET)

	await _tippen_auf(&"neu_laden")
	assert_int(_neu_laden).is_equal(1)
	_o.spielstand_export_zeigen("otd.otd", false, 10, 0, 0)
	await _layout()
	assert_bool(_o.eingabe_sperre().alles_gesperrt()).is_false()


# UX „Sperre über der Karte · Exportieren“: Das Sheet liegt darüber, die Sperre bleibt darunter
func test_export_liegt_ueber_der_sperre_und_schliessen_fuehrt_zurueck() -> void:
	await _sperren(SpielstandLesesicht.SPERRE_WOANDERS_GEOEFFNET)
	_o.spielstand_export_zeigen("otd.otd", false, 10, 0, 0)
	await _layout()

	var datei: Array[int] = [0]
	_o.spielstand_export_datei_getippt.connect(func() -> void: datei[0] += 1)
	assert_str(_o.offene_oberflaeche()).is_equal(EoSpielstandSheets.EXPORT)
	assert_bool(_o.sperre_ueber_der_karte().visible).is_true()
	var knopf: Button = _o.find_children("Datei", "Button", true, false)[0]
	await _tippen(knopf.get_global_rect().get_center())
	assert_int(datei[0]).is_equal(1)

	_o.systemgeste_zurueck()
	assert_str(_o.offene_oberflaeche()).is_equal(Oberflaeche.KEINE)
	assert_bool(_o.sperre_ueber_der_karte().visible).is_true()
	assert_bool(_o.leiste().visible).is_false()


# Offene Sheets schließen; kein anderes Sheet öffnet sich unter der Sperre, auch nicht die Folge der Rückkehr
func test_sperre_schliesst_den_stapel_und_laesst_nur_den_export_zu() -> void:
	_o.lauf_beginnt()
	_o.ende_der_rueckkehr()
	_o.leiste().kontor_getippt.emit()
	assert_str(_o.offene_oberflaeche()).is_equal(Oberflaeche.KONTOR)

	await _sperren(SpielstandLesesicht.SPERRE_SICHERN_HAENGT)
	assert_str(_o.offene_oberflaeche()).is_equal(Oberflaeche.KEINE)

	_o.brennpunkt_sheet_oeffnen(1)
	_o.leiste().kontor_getippt.emit()
	_o.ende_der_rueckkehr()
	assert_str(_o.offene_oberflaeche()).is_equal(Oberflaeche.KEINE)
	assert_bool(_o.leiste().visible).is_false()


func test_querformat_liegt_ueber_der_sperre() -> void:
	await _sperren(SpielstandLesesicht.SPERRE_SICHERN_HAENGT)
	_o.querformat_setzen(true)

	await _tippen_auf(&"neu_laden")
	assert_int(_neu_laden).is_equal(0)


# Fällt der Grund weg (Gründung einer neuen Welt), gibt die Oberfläche alles wieder frei
func test_ohne_grund_verschwindet_die_sperre_wieder() -> void:
	await _sperren(SpielstandLesesicht.SPERRE_SICHERN_HAENGT)
	_ls.status.zustand = KernZustand.LIVE
	_ls.status.grund = &""
	_o._process(0.0)

	assert_bool(_o.sperre_ueber_der_karte().visible).is_false()
	assert_bool(_o.leiste().visible).is_true()
	assert_int(_o.eingabe_sperre().wirksam()).is_equal(EingabeSperre.Grund.KEINE)
	assert_array(_wechsel).is_equal([true, false])
