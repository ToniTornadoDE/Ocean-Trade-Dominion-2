## Zeitraffer Story 015: „Ende der Rückkehr“ an die Entscheidungs-Oberfläche (AC-19, AC-20, AC-37). Echte
## Zustandsmaschine, Abnehmer, Lauf-Uhr, Besuchsgrenze, Logstreifen, Rückkehr-Halbblatt und Logbuch-Blatt; Karte und
## Entscheidungs-Oberfläche als Doubles. Zeit über eine injizierte ms-Uhr. GDD `zeitraffer-rueckkehr-logbuch.md`
## Regeln 12, 13 und 14, Edge Case „Abwesenheit unter `lauf_min_s` ohne Eintrag“; ADR-0007 §2.
extends GdUnitTestSuite

const KernDouble = preload("res://tests/unit/zeitraffer/doubles/zr_zustand_kern_double.gd")
const Z := ZeitrafferZustand.Zustand

const PFAD_REGELN: String = "res://assets/data/darstellung/zeitraffer_regeln.json"
const PFAD_KARTE: String = "res://assets/data/darstellung/ergebniskarte.json"
const SZENE_HB: String = "res://src/anzeige/zeitraffer/rueckkehr_halbblatt.tscn"
const SZENE_LB: String = "res://src/anzeige/zeitraffer/logbuch_blatt.tscn"
const BESUCH_PAUSE_S: int = 300
const T_S: int = 1_800_000_000
## AC-19: 20 min Abwesenheit (unter `lauf_min_s`, also ohne Lauf).
const ABW_20_MIN_S: int = 1200
## Abwesenheit mit Lauf (über `lauf_min_s`) für das neue „Öffnen“.
const ABW_LAUF_S: int = 90_000
## Abstand des zweiten Besuchs in s.
const ZWEITER_BESUCH_S: int = 3600
const BILD: Vector2i = Vector2i(390, 844)
## AC-20: Höchstabstand Tipp bis Meldung in ms.
const MELDUNG_MAX_MS: int = 100
const FRAMES_MESSEN: int = 6


## Karten-Double: dieselben Methoden und Signale, die der Zeitraffer an der Karte nutzt.
class KarteDouble extends Node:
	signal tipp_im_lauf()
	signal einsetz_folge_beendet()
	var protokoll: Array[String] = []

	func lauf(_an: bool) -> void:
		pass

	func t_lauf(_t: int) -> void:
		pass

	func ende() -> void:
		protokoll.append("ende")

	func halbblatt_oberkante(dp: float) -> void:
		protokoll.append("oberkante:%d" % int(dp))

	func nachweis_bahnen_quelle_setzen(_quelle: Callable) -> void:
		pass


## EO-Double: verbindet sich wie `Oberflaeche.zeitraffer_verbinden`, protokolliert Meldungen mit Uhrstand und zählt
## jeden Ruf ihrer Oberflächen (Fallen), die der Zeitraffer nie selbst rufen darf (AC-20).
class EoDouble extends RefCounted:
	var protokoll: Array[String] = []
	var meldungen: int = 0
	var melde_ms: Array[int] = []
	var oberflaechen_rufe: int = 0
	var uhr: Callable

	func zeitraffer_verbinden(zeitraffer: Object) -> void:
		zeitraffer.connect(&"ende_der_rueckkehr", ende_der_rueckkehr)

	func ende_der_rueckkehr() -> void:
		meldungen += 1
		melde_ms.append(int(uhr.call()))
		protokoll.append("eo_ende")

	func vorschlag_zeigen() -> void:
		oberflaechen_rufe += 1

	func ansicht_oeffnen() -> void:
		oberflaechen_rufe += 1


class TestUhr extends UhrPort:
	var s: int = 0

	func jetzt_s() -> int:
		return s


class FesterStrom extends EreignisstromPort:
	func abonnieren(_zeitraffer_us: int) -> bool:
		return true

	func t_lauf_melden(_t_lauf: int) -> void:
		pass

	func entnehmen(_max_n: int) -> PackedInt64Array:
		return PackedInt64Array()

	func abmelden() -> void:
		pass


var _kern: Variant
var _uhr: TestUhr
var _zustand: ZeitrafferZustand
var _grenze: Besuchsgrenze
var _hb: RueckkehrHalbblatt
var _lb: LogbuchBlatt
var _karte: KarteDouble
var _eo: EoDouble
var _zr: Zeitraffer
var _ms: Array[int] = [0]
var _eintraege: Array[bool] = [true]
var _protokoll: Array[String] = []


func _aufbau(mit_eintraegen: bool = true) -> void:
	_ms = [1000]
	_eintraege = [mit_eintraegen]
	_protokoll = []
	var regeln: ZeitrafferRegeln = ZeitrafferRegeln.aus_text(FileAccess.get_file_as_string(PFAD_REGELN), BESUCH_PAUSE_S)
	assert_object(regeln).is_not_null()
	_kern = auto_free(KernDouble.new(&"live"))
	_uhr = auto_free(TestUhr.new())
	_uhr.s = T_S
	_zustand = auto_free(ZeitrafferZustand.new(_kern, _uhr, regeln))
	var ms: Array[int] = _ms
	var kern: Variant = _kern
	var lauf_uhr: LaufUhr = auto_free(LaufUhr.new(regeln, Fehlerzaehler.new(), func() -> int: return ms[0],
			func() -> int: return kern.spielzeit_s))
	var abnehmer: ZeitrafferAbnehmer = auto_free(ZeitrafferAbnehmer.new(auto_free(FesterStrom.new()), _zustand,
			lauf_uhr, regeln, Fehlerzaehler.new()))
	var quelle: LogbuchQuelle = auto_free(LogbuchQuelle.new())
	quelle.laden(quelle.leer())
	_grenze = auto_free(Besuchsgrenze.new(quelle, _zustand, func(_s: Snapshot) -> Lesesicht: return null))
	var streifen: Logstreifen = auto_free(Logstreifen.new())
	streifen.einrichten(ZeitrafferBildWerte.laden(), regeln.punkt_abstand_dp)
	var karte_werte: ErgebniskarteWerte = ErgebniskarteWerte.aus_text(FileAccess.get_file_as_string(PFAD_KARTE))
	_hb = (load(SZENE_HB) as PackedScene).instantiate() as RueckkehrHalbblatt
	add_child(auto_free(_hb))
	_hb.einrichten(ZeitrafferBildWerte.laden(), karte_werte, regeln.blatt_hoehe_max, BILD)
	_lb = (load(SZENE_LB) as PackedScene).instantiate() as LogbuchBlatt
	add_child(auto_free(_lb))
	_lb.einrichten(ZeitrafferBildWerte.laden(), karte_werte, BILD)
	_lb.visible = false
	_karte = auto_free(KarteDouble.new())
	_karte.protokoll = _protokoll
	_eo = auto_free(EoDouble.new())
	_eo.protokoll = _protokoll
	_eo.uhr = func() -> int: return ms[0]
	_zr = auto_free(Zeitraffer.new())
	var eintraege: Array[bool] = _eintraege
	_zr.einrichten(_kern, _zustand, abnehmer, lauf_uhr, _grenze, streifen, _hb, _karte, BILD.y,
			func() -> int: return ms[0], func() -> bool: return eintraege[0], Callable(), _lb)
	_eo.zeitraffer_verbinden(_zr)


func _schritt() -> void:
	_zr.bild_schritt(_kern.snapshot())


# Öffnet zur Wanduhr [param uhr_s] nach [param abw_s] s Abwesenheit.
func _oeffnen(abw_s: int, uhr_s: int = T_S) -> void:
	_uhr.s = uhr_s
	_kern.spielzeit_s = uhr_s - abw_s
	_kern.oeffnen_setzen(uhr_s)
	_schritt()


# 20 min ohne Lauf, Einsetz-Folge endet: mit Einträgen steht danach das Halbblatt (RÜCKKEHR).
func _bis_rueckkehr(fenster_n: int = 1) -> void:
	_aufbau(true)
	var fenster: Array = []
	for i: int in fenster_n:
		fenster.append({"daten": null, "rechnet": true})
	var verlauf: Array[LogbuchListe.Eintrag] = []
	_hb.inhalt_setzen(T_S - ABW_20_MIN_S, ABW_20_MIN_S, fenster, verlauf)
	_oeffnen(ABW_20_MIN_S)
	assert_int(_zustand.zustand()).is_equal(Z.EINSETZEN)
	_karte.einsetz_folge_beendet.emit()
	assert_int(_zustand.zustand()).is_equal(Z.RUECKKEHR)
	assert_bool(_hb.visible).is_true()
	assert_int(_eo.meldungen).is_equal(0)


func _weiter() -> Button:
	return _hb.find_child("Weiter", true, false) as Button


# Hochziehen über die Schwelle (echter Einstieg [method RueckkehrHalbblatt.ziehen_beendet]).
func _hochziehen() -> void:
	for i: int in FRAMES_MESSEN:
		await get_tree().process_frame
	assert_int(_hb.blatt_hoehe()).is_greater(0)
	assert_bool(_hb.ziehen_beendet(_hb.blatt_hoehe())).is_true()
	assert_int(_zustand.zustand()).is_equal(Z.LOGBUCH)
	assert_bool(_lb.visible).is_true()
	assert_int(_lb.filter()).is_equal(LogbuchBlatt.Filter.NEU)


# AC-19: 20 min ohne Eintrag: kein Halbblatt, Meldung direkt nach der Einsetz-Folge, `gesehen_bis_s` rückt vor, Logbuch
# „Neu“ zeigt die Ruhezeile.
func test_ac19_ohne_eintrag_meldung_direkt_nach_einsetz_folge() -> void:
	_aufbau(false)
	_oeffnen(ABW_20_MIN_S)
	assert_int(_zustand.zustand()).is_equal(Z.EINSETZEN)
	assert_int(_eo.meldungen).is_equal(0)
	_karte.einsetz_folge_beendet.emit()
	assert_int(_eo.meldungen).is_equal(1)
	assert_bool(_hb.visible).is_false()
	assert_int(_zustand.zustand()).is_equal(Z.RUHE)
	assert_int(_grenze.gesehen_bis_s()).is_equal(T_S)
	var leer: Array[LogbuchListe.Eintrag] = []
	_lb.inhalt_setzen(leer, [], _grenze.gesehen_bis_s(), T_S)
	assert_bool(_zr.logbuch_oeffnen()).is_true()
	_lb.filter_setzen(LogbuchBlatt.Filter.NEU)
	assert_object(_lb.find_child("Ruhe", true, false)).is_not_null()
	assert_bool(_lb.schliessen()).is_true()
	assert_int(_eo.meldungen).is_equal(1)


# AC-20: „Weiter“ unabhängig von der Zahl der Brennpunkte.
func test_ac20_knopf_heisst_weiter_bei_jeder_fensterzahl() -> void:
	var soll: String = ZeitrafferBildWerte.laden().text(ZeitrafferBildWerte.TEXT_WEITER)
	for n: int in [1, 3]:
		_bis_rueckkehr(n)
		assert_str(_weiter().text).is_equal(soll)


# AC-20: Tipp auf „Weiter“: Halbblatt zu, genau eine Meldung, höchstens 100 ms nach dem Tipp, keine EO-Oberfläche gerufen.
func test_ac20_weiter_schliesst_und_meldet_einmal() -> void:
	_bis_rueckkehr()
	var tipp_ms: int = _ms[0]
	_weiter().pressed.emit()
	assert_bool(_hb.visible).is_false()
	assert_int(_zustand.zustand()).is_equal(Z.RUHE)
	assert_int(_eo.meldungen).is_equal(1)
	assert_int(_eo.melde_ms[0] - tipp_ms).is_between(0, MELDUNG_MAX_MS)
	assert_int(_zr.ende_gemeldet_ms() - tipp_ms).is_between(0, MELDUNG_MAX_MS)
	# AC-30-Reihenfolge: erst „Halbblatt zu“ an die Karte, dann die EO.
	assert_int(_protokoll.find("oberkante:%d" % BILD.y)).is_less(_protokoll.find("eo_ende"))
	assert_int(_eo.oberflaechen_rufe).is_equal(0)


# AC-20: Wischen nach unten wirkt wie „Weiter“.
func test_ac20_wischen_nach_unten_schliesst_und_meldet_einmal() -> void:
	_bis_rueckkehr()
	var tipp_ms: int = _ms[0]
	_hb.nach_unten_gewischt()
	assert_bool(_hb.visible).is_false()
	assert_int(_eo.meldungen).is_equal(1)
	assert_int(_eo.melde_ms[0] - tipp_ms).is_between(0, MELDUNG_MAX_MS)
	assert_int(_eo.oberflaechen_rufe).is_equal(0)


# Merker: Doppeltipp und Tipp plus Wischen im selben Bild ergeben je Besuch genau eine Meldung (Gegenprobe des Merkers).
func test_merker_doppeltipp_und_wischen_melden_nur_einmal() -> void:
	_bis_rueckkehr()
	_weiter().pressed.emit()
	_weiter().pressed.emit()
	_hb.nach_unten_gewischt()
	assert_int(_eo.meldungen).is_equal(1)
	assert_bool(_zr.ende_gemeldet()).is_true()


# Merker: ein neues „Öffnen“ setzt ihn zurück; der zweite Besuch meldet wieder genau einmal.
func test_merker_neues_oeffnen_setzt_zurueck() -> void:
	_bis_rueckkehr()
	_weiter().pressed.emit()
	assert_int(_eo.meldungen).is_equal(1)
	_oeffnen(ABW_20_MIN_S, T_S + ZWEITER_BESUCH_S)
	assert_int(_zustand.zustand()).is_equal(Z.EINSETZEN)
	assert_bool(_zr.ende_gemeldet()).is_false()
	_karte.einsetz_folge_beendet.emit()
	_hb.nach_unten_gewischt()
	_weiter().pressed.emit()
	assert_int(_eo.meldungen).is_equal(2)


# AC-37: Hochziehen meldet nicht, erst das Schließen des Logbuchs, genau einmal.
func test_ac37_hochziehen_dann_schliessen_meldet_beim_schliessen() -> void:
	_bis_rueckkehr()
	await _hochziehen()
	assert_int(_eo.meldungen).is_equal(0)
	assert_bool(_lb.schliessen()).is_true()
	assert_int(_zustand.zustand()).is_equal(Z.RUHE)
	assert_bool(_hb.visible).is_false()
	assert_int(_eo.meldungen).is_equal(1)
	assert_bool(_lb.schliessen()).is_false()
	assert_int(_eo.meldungen).is_equal(1)
	assert_int(_eo.oberflaechen_rufe).is_equal(0)


# AC-37: ein Logbuch über „Logbuch öffnen“ meldet beim Schließen nichts.
func test_ac37_logbuch_oeffnen_meldet_beim_schliessen_nichts() -> void:
	_aufbau(true)
	assert_bool(_zr.logbuch_oeffnen()).is_true()
	assert_int(_zustand.zustand()).is_equal(Z.LOGBUCH)
	assert_bool(_lb.schliessen()).is_true()
	assert_int(_zustand.zustand()).is_equal(Z.RUHE)
	assert_int(_eo.meldungen).is_equal(0)


# AC-37: ein Logbuch über „Logbuch öffnen“ nach einem Besuch, dessen Meldung schon hinausging, meldet ebenfalls nichts.
func test_ac37_logbuch_oeffnen_nach_besuch_meldet_nichts() -> void:
	_bis_rueckkehr()
	_weiter().pressed.emit()
	assert_bool(_zr.logbuch_oeffnen()).is_true()
	assert_bool(_lb.schliessen()).is_true()
	assert_int(_eo.meldungen).is_equal(1)


# AC-37: neues „Öffnen“ bei offenem Logbuch mit Merker: schließen ohne Meldung, der Lauf beginnt.
func test_ac37_neues_oeffnen_bei_logbuch_aus_rueckkehr_meldet_nichts() -> void:
	_bis_rueckkehr()
	await _hochziehen()
	_ms[0] += 1000
	_oeffnen(ABW_LAUF_S, T_S + ZWEITER_BESUCH_S)
	assert_bool(_lb.visible).is_false()
	assert_bool(_lb.zuletzt_durch_oeffnen()).is_true()
	assert_int(_zustand.zustand()).is_equal(Z.LAUF)
	assert_int(_eo.meldungen).is_equal(0)
	assert_int(_eo.oberflaechen_rufe).is_equal(0)


# AC-37, Reihenfolge Host zuerst: der Host schließt das Logbuch mit „Öffnen“ ([method LogbuchBlatt.oeffnen_kam]), bevor
# der Zustand das neue „Öffnen“ sieht. Auch dann geht nichts hinaus (Gegenprobe des Merkers `zuletzt_durch_oeffnen`).
func test_ac37_oeffnen_kam_vor_dem_zustand_meldet_nichts() -> void:
	_bis_rueckkehr()
	await _hochziehen()
	assert_bool(_lb.oeffnen_kam()).is_true()
	assert_int(_eo.meldungen).is_equal(0)
	_oeffnen(ABW_LAUF_S, T_S + ZWEITER_BESUCH_S)
	assert_int(_zustand.zustand()).is_equal(Z.LAUF)
	assert_int(_eo.meldungen).is_equal(0)
