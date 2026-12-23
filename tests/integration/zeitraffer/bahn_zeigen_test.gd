## Zeitraffer mit der echten Karte: ZR AC-26 (Tipp auf eine Ergebniskarte mit Kerbe zeigt die Bahn; Nachweis, Game Feel
## „Liste → Karte“) und ZR AC-30 (Folge eines Fensters, das bei offenem Halbblatt bereit wird, nach dem Schließen und vor
## dem Abrechnungsbogen), dazu dasselbe bei offenem Logbuch (Nachweis, „Ergebnis wird während eines Besuchs fertig“: ein
## offenes Blatt hält die Folge zurück). Echt sind Karte, Zeitraffer, Halbblatt, Logbuch, Zustandsmaschine und [FolgeNachZeitraffer];
## Kern, Strom und Lesesichten sind Doubles.
extends GdUnitTestSuite

const KernDouble = preload("res://tests/unit/zeitraffer/doubles/zr_zustand_kern_double.gd")
const NF := preload("res://tests/fixtures/karte/nachweis_fenster.gd")

const PFAD_REGELN: String = "res://assets/data/darstellung/zeitraffer_regeln.json"
const PFAD_KARTE: String = "res://assets/data/darstellung/ergebniskarte.json"
const SZENE_HB: String = "res://src/anzeige/zeitraffer/rueckkehr_halbblatt.tscn"
const SZENE_LB: String = "res://src/anzeige/zeitraffer/logbuch_blatt.tscn"
const BILD: Vector2i = Vector2i(390, 844)
const BESUCH_PAUSE_S: int = 300
const T_S: int = 1_800_000_000
const BILD_MS: int = 50
const TOL: float = 1.0
## Oberkante des halb hohen Logbuchs: 844 minus 45 %.
const HALB_OBEN: int = 465
const NORDHAFEN: int = 1
const NORD_ZIEL: int = 2
const SUED_START: int = 5
const SUEDHAFEN: int = 6
const L_NORD: int = 10
const L_SUED: int = 11
## Beginn des Fensters und zugleich Eingriffs-ID (Fixture).
const F_NORD: int = 100
const F_SUED: int = 200


class TestUhr extends UhrPort:
	func jetzt_s() -> int:
		return T_S


class StillerStrom extends EreignisstromPort:
	func abonnieren(_zeitraffer_us: int) -> bool:
		return true

	func t_lauf_melden(_t_lauf: int) -> void:
		pass

	func entnehmen(_max_n: int) -> PackedInt64Array:
		return PackedInt64Array()

	func abmelden() -> void:
		pass


var _port: KarteFakes.FakePort
var _karte: Karte
var _hb: RueckkehrHalbblatt
var _lb: LogbuchBlatt
var _zr: Zeitraffer
var _zustand: ZeitrafferZustand
var _kern: Variant
var _ms: Array[int] = [0]
var _begonnen: Array[int] = []


func _aufbau(sicht: NachweisLesesicht) -> void:
	_ms = [1000]
	_begonnen = []
	var netz: KarteFakes.FakeLinien = KarteFakes.FakeLinien.new()
	netz.linie_dazu(L_NORD, 1, [NORDHAFEN, NORD_ZIEL])
	netz.linie_dazu(L_SUED, 1, [SUED_START, SUEDHAFEN])
	_port = KarteFakes.FakePort.new()
	_port.sichten = {Karte.SICHT_LINIENNETZ: netz}
	_port.nachweis = sicht
	var host: KarteHostPort = KarteHostPort.new()
	var begonnen: Array[int] = _begonnen
	host.nachweis_folge_begonnen_ziel = func(t_z: int) -> void: begonnen.append(t_z)
	_karte = auto_free(Karte.new())
	_karte.einrichten(_port, Callable(), NF.schliesszeiten(), func() -> bool: return false, KarteSeams.new(), host,
			KarteFakes.werte())
	_karte.size = Vector2(BILD)
	_karte.weltdaten_setzen(KarteFakes.weltdaten({NORDHAFEN: Vector2(190, 100), NORD_ZIEL: Vector2(150, 250),
			SUED_START: Vector2(150, 560), SUEDHAFEN: Vector2(120, 760)}))
	_karte.zeit_quelle_setzen(func() -> int: return 0)
	_karte.platzwahl_messgeraet_setzen(func() -> int: return 0)
	var regeln: ZeitrafferRegeln = ZeitrafferRegeln.aus_text(FileAccess.get_file_as_string(PFAD_REGELN), BESUCH_PAUSE_S)
	var werte: ZeitrafferBildWerte = ZeitrafferBildWerte.laden()
	var ek: ErgebniskarteWerte = ErgebniskarteWerte.aus_text(FileAccess.get_file_as_string(PFAD_KARTE))
	_kern = auto_free(KernDouble.new(&"live"))
	_kern.spielzeit_s = T_S
	_zustand = auto_free(ZeitrafferZustand.new(_kern, TestUhr.new(), regeln))
	var ms: Array[int] = _ms
	var lauf_uhr: LaufUhr = auto_free(LaufUhr.new(regeln, Fehlerzaehler.new(), func() -> int: return ms[0],
			func() -> int: return T_S))
	var abnehmer: ZeitrafferAbnehmer = auto_free(ZeitrafferAbnehmer.new(StillerStrom.new(), _zustand, lauf_uhr, regeln,
			Fehlerzaehler.new()))
	var quelle: LogbuchQuelle = auto_free(LogbuchQuelle.new())
	quelle.laden(quelle.leer())
	var grenze: Besuchsgrenze = auto_free(Besuchsgrenze.new(quelle, _zustand,
			func(_s: Snapshot) -> Lesesicht: return null))
	var streifen: Logstreifen = auto_free(Logstreifen.new())
	streifen.einrichten(werte, regeln.punkt_abstand_dp)
	_hb = (load(SZENE_HB) as PackedScene).instantiate() as RueckkehrHalbblatt
	add_child(auto_free(_hb))
	_hb.einrichten(werte, ek, regeln.blatt_hoehe_max, BILD)
	_lb = (load(SZENE_LB) as PackedScene).instantiate() as LogbuchBlatt
	add_child(auto_free(_lb))
	_lb.einrichten(werte, ek, BILD, regeln.blatt_hoehe_max)
	_lb.visible = false
	_zr = auto_free(Zeitraffer.new())
	_zr.einrichten(_kern, _zustand, abnehmer, lauf_uhr, grenze, streifen, _hb, _karte, BILD.y,
			func() -> int: return ms[0], func() -> bool: return true, Callable(), _lb)
	var port: KarteFakes.FakePort = _port
	var karte: Karte = _karte
	_zr.bahn_quelle_setzen(func(s: Snapshot, bezug: Variant) -> Array[PackedVector2Array]:
		return HostZeitraffer.bahnen_zum_eingriff(s, port.nachweis as NachweisLesesicht, karte.weltdaten(), int(bezug)))
	_blaetter_fuellen()
	await _messen()
	_bilder(5)


# Beide Fenster stehen als Gesehen in der Sicht, ihre Zeilen tragen die Kerbe.
func _gesehen() -> NachweisLesesicht:
	var s: NachweisLesesicht = NF.sicht({F_NORD: L_NORD, F_SUED: L_SUED}, NachweisZustand.Wert.GESEHEN)
	for f: NachweisLesesicht.FensterSicht in s.fenster:
		for z: NachweisLesesicht.Zeile in f.zeilen:
			z.kerbe = true
	return s


func _blaetter_fuellen() -> void:
	var fenster: Array = []
	for id: int in [F_NORD, F_SUED]:
		var d: Ergebniskarte.Daten = Ergebniskarte.Daten.new()
		d.stufe_text = "Plus · mittel"
		d.satz = "Satz"
		d.betrag_text = "+1"
		d.kerbe = true
		fenster.append({"daten": d, "rechnet": false, "beginn_s": T_S - 1000 + id, "bezug": id, "neu": true})
	var leer: Array[LogbuchListe.Eintrag] = []
	_hb.inhalt_setzen(T_S - 1000, 1000, fenster, leer)
	_lb.inhalt_setzen(leer, fenster, T_S - 1000, T_S)


func _bilder(n: int) -> void:
	for i: int in n:
		_ms[0] += BILD_MS
		_zr.bild_schritt(_kern.snapshot())
		_karte._process(BILD_MS / 1000.0)


# Kurzer Tipp mit Aufsetzen und Loslassen über [Input]; der Weg dazwischen entscheidet, ob es ein Tipp ist.
func _tipp(blatt: Control, knoten: String) -> void:
	await get_tree().process_frame
	var ziel: Control = blatt.find_child(knoten, true, false) as Control
	var liste: ScrollContainer = blatt.find_child("Liste", true, false) as ScrollContainer
	if liste.is_ancestor_of(ziel):
		liste.ensure_control_visible(ziel)
		await get_tree().process_frame
	for gedrueckt: bool in [true, false]:
		var t: InputEventScreenTouch = InputEventScreenTouch.new()
		t.position = ziel.get_global_rect().get_center()
		t.pressed = gedrueckt
		Input.parse_input_event(t)
		Input.flush_buffered_events()


# Unterster Hafen der Bahn im Bild, samt Auto-Versatz.
func _bahn_unten(hafen_a: int, hafen_b: int) -> float:
	var t: KarteTransform = _karte.bild().transform
	var a: Vector2 = t.nach_bild(_karte.weltdaten().hafen_lage(hafen_a) as Vector2)
	var b: Vector2 = t.nach_bild(_karte.weltdaten().hafen_lage(hafen_b) as Vector2)
	return maxf(a.y, b.y)


func _rueckkehr_oeffnen() -> void:
	_kern.spielzeit_s = T_S - 10
	_kern.oeffnen_setzen(T_S)
	for i: int in 60:
		_bilder(1)
		if _zr.halbblatt_offen():
			break
	assert_bool(_zr.halbblatt_offen()).is_true()
	await _messen()


# Das Halbblatt misst seinen Inhalt über echte Bilder, erst dann steht seine Oberkante.
func _messen() -> void:
	for i: int in 5:
		await get_tree().process_frame


func test_ac26_logbuch_tipp_auf_karte_mit_kerbe_halbe_hoehe_und_bahn_im_freien_teil() -> void:
	await _aufbau(_gesehen())
	assert_bool(_zr.logbuch_oeffnen()).is_true()
	_bilder(2)
	assert_float(_karte.bild().versatz_dy).is_equal(0.0)
	assert_float(_bahn_unten(SUED_START, SUEDHAFEN)).is_greater(float(HALB_OBEN))
	await _tipp(_lb, "Fenster1")
	assert_bool(_lb.ist_halb()).is_true()
	assert_int(_lb.oberkante()).is_equal(HALB_OBEN)
	assert_float(_lb.size.y).is_equal(float(BILD.y - HALB_OBEN))
	_bilder(10)
	assert_float(_karte.bild().versatz_dy).is_less(0.0)
	assert_float(_bahn_unten(SUED_START, SUEDHAFEN)).is_less_equal(float(HALB_OBEN))


func test_ac26_die_andere_karte_zeigt_ihre_eigene_bahn() -> void:
	await _aufbau(_gesehen())
	_zr.logbuch_oeffnen()
	await _tipp(_lb, "Fenster1")
	_bilder(10)
	var sued: float = _karte.bild().versatz_dy
	await _tipp(_lb, "Fenster0")
	_bilder(10)
	assert_float(_karte.bild().versatz_dy).is_equal_approx(0.0, TOL)
	assert_float(sued).is_less(-TOL)


func test_ac26_aus_der_nahsicht_faehrt_die_karte_in_die_uebersicht_und_zeigt_die_bahn() -> void:
	await _aufbau(_gesehen())
	_karte.nah()
	_bilder(10)
	assert_bool(_karte.ausschnitt().nah).is_true()
	_zr.logbuch_oeffnen()
	await _tipp(_lb, "Fenster1")
	_bilder(20)
	assert_bool(_karte.ausschnitt().nah).is_false()
	assert_float(_bahn_unten(SUED_START, SUEDHAFEN)).is_between(1.0, float(HALB_OBEN))


func test_ac26_tipp_ueber_dem_blatt_stellt_die_volle_hoehe_her_und_die_karte_faehrt_zurueck() -> void:
	await _aufbau(_gesehen())
	_zr.logbuch_oeffnen()
	await _tipp(_lb, "Fenster1")
	_bilder(10)
	var fang: Control = _lb.find_child("Rueckfang", true, false) as Control
	assert_int(fang.mouse_filter).is_equal(Control.MOUSE_FILTER_STOP)
	assert_that(fang.get_global_rect()).is_equal(Rect2(0, 0, BILD.x, HALB_OBEN))
	await _tipp(_lb, "Rueckfang")
	await _messen()
	assert_bool(_lb.ist_halb()).is_false()
	assert_bool(_lb.visible).is_true()
	assert_object(_lb.find_child("Rueckfang", true, false)).is_null()
	_bilder(10)
	assert_float(_karte.bild().versatz_dy).is_equal(0.0)


func test_ac26_schliessen_aus_halber_hoehe_raeumt_auf_und_oeffnet_wieder_voll() -> void:
	await _aufbau(_gesehen())
	_zr.logbuch_oeffnen()
	await _tipp(_lb, "Fenster1")
	_bilder(10)
	_lb.schliessen()
	_bilder(10)
	assert_float(_karte.bild().versatz_dy).is_equal(0.0)
	assert_bool(_karte.frei()).is_true()
	_zr.logbuch_oeffnen()
	assert_bool(_lb.ist_halb()).is_false()
	assert_float(_lb.position.y).is_equal(91.0)


func test_ac26_halbblatt_tipp_richtet_die_karte_nach_dieser_bahn_ohne_das_blatt_zu_aendern() -> void:
	await _aufbau(_gesehen())
	await _rueckkehr_oeffnen()
	_bilder(10)
	var y: int = _hb.oberkante()
	await _tipp(_hb, "Fenster0")
	_bilder(10)
	var nord: float = _karte.bild().versatz_dy
	await _tipp(_hb, "Fenster1")
	_bilder(10)
	assert_int(_hb.oberkante()).is_equal(y)
	assert_int(y).is_greater_equal(464)
	assert_bool(_zr.halbblatt_offen()).is_true()
	assert_float(_bahn_unten(SUED_START, SUEDHAFEN)).is_less_equal(float(y))
	assert_float(_karte.bild().versatz_dy).is_less(nord)
	_zustand.ereignis(ZeitrafferZustand.E_SCHLIESSEN)
	_bilder(10)
	assert_float(_karte.bild().versatz_dy).is_equal(0.0)


# AC-30 mit echter Karte und echter Folge der Entscheidungs-Oberfläche: Bei offenem Halbblatt beginnt keine Folge; nach
# dem Schließen läuft sie, und der Abrechnungsbogen öffnet erst danach.
func test_ac30_folge_erst_nach_dem_schliessen_und_vor_dem_abrechnungsbogen() -> void:
	await _aufbau(NachweisLesesicht.new())
	await _rueckkehr_oeffnen()
	_port.nachweis = NF.sicht({F_NORD: L_NORD})
	_bilder(20)
	assert_array(_begonnen).is_empty()
	assert_int(_karte.folgen().phase).is_equal(KarteFolgen.PHASE_KEINE)
	var folge: FolgeNachZeitraffer = FolgeNachZeitraffer.new(NF.schliesszeiten())
	_hb.schliessen_verlangt.emit()
	assert_bool(_zr.halbblatt_offen()).is_false()
	assert_str(String(folge.ende_der_rueckkehr(FolgeNachZeitraffer.NachweisStand.BEREIT, true, 0))).is_equal(
			String(Oberflaeche.KEINE))
	var beginn_ms: int = -1
	var folge_aus_ms: int = -1
	var bogen_ms: int = -1
	for i: int in 80:
		_bilder(1)
		if beginn_ms < 0 and not _begonnen.is_empty():
			beginn_ms = _ms[0]
		if beginn_ms >= 0 and folge_aus_ms < 0 and _karte.folgen().phase == KarteFolgen.PHASE_KEINE:
			folge_aus_ms = _ms[0]
		var stand: FolgeNachZeitraffer.NachweisStand = FolgeNachZeitraffer.NachweisStand.BEREIT if beginn_ms < 0 \
				else FolgeNachZeitraffer.NachweisStand.GESEHEN
		if folge.aktualisieren(stand, _ms[0], false, true, 0) == Oberflaeche.ABRECHNUNGSBOGEN:
			bogen_ms = _ms[0]
			break
	assert_array(_begonnen).contains_exactly([F_NORD])
	assert_int(folge_aus_ms).is_greater(beginn_ms)
	assert_int(bogen_ms).is_greater_equal(folge_aus_ms)


# Nachweis, „Ergebnis wird während eines Besuchs fertig“: Das volle Logbuch deckt die Karte, die Folge wartet auf sein
# Schließen. Die Karte dahinter verschiebt sich nicht.
func test_volles_logbuch_haelt_die_folge_zurueck_bis_es_schliesst() -> void:
	await _aufbau(NachweisLesesicht.new())
	await _rueckkehr_oeffnen()
	_hb.logbuch_neu_verlangt.emit(true)
	assert_bool(_lb.visible).is_true()
	_port.nachweis = NF.sicht({F_SUED: L_SUED})
	_bilder(20)
	assert_array(_begonnen).is_empty()
	assert_float(_karte.bild().versatz_dy).is_equal(0.0)
	_lb.schliessen()
	_bilder(2)
	assert_array(_begonnen).contains_exactly([F_SUED])


func test_logbuch_aus_dem_kontor_haelt_die_folge_zurueck_bis_es_schliesst() -> void:
	await _aufbau(NachweisLesesicht.new())
	await _rueckkehr_oeffnen()
	_hb.schliessen_verlangt.emit()
	_bilder(5)
	assert_bool(_zr.logbuch_oeffnen()).is_true()
	_port.nachweis = NF.sicht({F_NORD: L_NORD})
	_bilder(20)
	assert_array(_begonnen).is_empty()
	_lb.schliessen()
	_bilder(2)
	assert_array(_begonnen).contains_exactly([F_NORD])


# Auch nach dem Zeigen einer Bahn deckt das wieder volle Logbuch die Karte.
func test_logbuch_haelt_die_folge_auch_nach_dem_zeigen_einer_bahn_zurueck() -> void:
	await _aufbau(_gesehen())
	await _rueckkehr_oeffnen()
	_hb.logbuch_neu_verlangt.emit(true)
	await _tipp(_lb, "Fenster0")
	_bilder(10)
	_lb.halb_setzen(false)
	_port.nachweis = NF.sicht({F_SUED: L_SUED})
	_bilder(20)
	assert_array(_begonnen).is_empty()
	_lb.schliessen()
	_bilder(2)
	assert_array(_begonnen).contains_exactly([F_SUED])


func test_nach_der_bahn_steht_die_nahsicht_wieder_an_derselben_stelle() -> void:
	await _aufbau(_gesehen())
	_karte.nah()
	_bilder(10)
	_karte.ausschnitt().versatz_nah += Vector2(-40.0, -90.0)
	_karte.call(&"_versatz_gezogen", _karte.ausschnitt().versatz_nah)
	_bilder(2)
	var vorher: Vector2 = _karte.ausschnitt().versatz_nah
	_zr.logbuch_oeffnen()
	await _tipp(_lb, "Fenster1")
	_bilder(10)
	await _tipp(_lb, "Fenster0")
	_bilder(10)
	assert_bool(_karte.ausschnitt().nah).is_false()
	_lb.halb_setzen(false)
	_bilder(10)
	assert_bool(_karte.ausschnitt().nah).is_true()
	assert_vector(_karte.ausschnitt().versatz_nah).is_equal_approx(vorher, Vector2(TOL, TOL))


func test_nach_der_bahn_bleibt_die_uebersicht_wenn_sie_vorher_stand() -> void:
	await _aufbau(_gesehen())
	_zr.logbuch_oeffnen()
	await _tipp(_lb, "Fenster1")
	_bilder(10)
	_lb.schliessen()
	_bilder(10)
	assert_bool(_karte.ausschnitt().nah).is_false()


# Ein neues „Öffnen“ beginnt in der Übersicht, auch wenn die Bahn aus der Nahsicht heraus gezeigt wurde (Karte Regel 4).
func test_neues_oeffnen_waehrend_der_bahn_beginnt_in_der_uebersicht() -> void:
	await _aufbau(_gesehen())
	_karte.nah()
	_bilder(10)
	_zr.logbuch_oeffnen()
	await _tipp(_lb, "Fenster1")
	_bilder(10)
	await _rueckkehr_oeffnen()
	assert_bool(_karte.ausschnitt().nah).is_false()
