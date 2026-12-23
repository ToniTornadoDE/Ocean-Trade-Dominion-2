## Zeitraffer Story 012: Eingabe im Lauf (GDD Regeln 7, 8, 9; AC-14 Teil Sperre und Leiste, AC-15 Teil Streifen,
## AC-34 Tasten und Aufrufzahl der Ansage; TR-zeitraffer-006, -011, -012). Echte Regel- und Eingabe-Werte; Kern, Uhr und
## Plattform sind Doubles.
extends GdUnitTestSuite

const KernDouble = preload("res://tests/unit/zeitraffer/doubles/zr_zustand_kern_double.gd")
const Z := ZeitrafferZustand.Zustand

const PFAD_REGELN: String = "res://assets/data/darstellung/zeitraffer_regeln.json"
## `besuch_pause_s` aus `assets/data/regeldaten/kern_klasse_b.json` (Kern, Klasse B).
const BESUCH_PAUSE_S: int = 300
## `zuletzt_aktiv` = T und Spielzeit des geladenen Stands (Fixture-Wanduhrsekunde).
const T_S: int = 1_800_000_000
## Abwesenheit 14 h (UX-Spec Accessibility, Beispielsatz; AC-15).
const ABW_14H_S: int = 50400
## Lauf-Satz zu 14 h laut UX-Spec.
const SATZ_14H: String = "Zeitraffer, 14 Stunden. Tippen zum Beenden."


class Aufbau:
	var kern: KernDouble
	var uhr: FakeUhr
	var zustand: ZeitrafferZustand
	var plattform: FestePlattform
	var sperre: EingabeSperre
	var eingabe: LaufEingabe
	var region: Label


func _aufbau(ueber_host: bool = true, kern_zustand: StringName = &"nachholen") -> Aufbau:
	var a: Aufbau = Aufbau.new()
	a.kern = KernDouble.new(kern_zustand)
	a.kern.spielzeit_s = T_S
	a.kern.zuletzt_aktiv_s = T_S
	a.kern.besuch_pause_s = BESUCH_PAUSE_S
	a.uhr = FakeUhr.new(T_S)
	var regeln: ZeitrafferRegeln = ZeitrafferRegeln.aus_text(FileAccess.get_file_as_string(PFAD_REGELN), BESUCH_PAUSE_S)
	a.zustand = ZeitrafferZustand.new(a.kern, a.uhr, regeln)
	a.plattform = FestePlattform.new(PlattformLage.new({&"ansage_ueber_host": ueber_host}))
	a.sperre = auto_free(EingabeSperre.new())
	a.eingabe = auto_free(LaufEingabe.new())
	a.region = auto_free(Label.new())
	var werte: LaufEingabeWerte = LaufEingabeWerte.laden()
	assert_object(werte).is_not_null()
	a.eingabe.einrichten(a.zustand, a.plattform, a.sperre, werte, a.region)
	return a


func _oeffnen(a: Aufbau, abw_s: int = ABW_14H_S) -> void:
	a.uhr.setzen(T_S + abw_s)
	a.kern.sichtbar_werden(T_S + abw_s)
	a.zustand.bild(a.kern.snapshot())


func _taste(code: Key, gedrueckt: bool = true, echo: bool = false) -> InputEventKey:
	var e: InputEventKey = InputEventKey.new()
	e.keycode = code
	e.physical_keycode = code
	e.pressed = gedrueckt
	e.echo = echo
	e.device = InputEvent.DEVICE_ID_KEYBOARD
	return e


func _ansagen_host(a: Aufbau) -> Array[Dictionary]:
	var r: Array[Dictionary] = []
	for aufruf: Dictionary in a.plattform.aufrufe():
		if aufruf.name == FestePlattform.ANSAGE:
			r.append(aufruf)
	return r


# --- AC-34: Tasten ---

func test_leertaste_im_lauf_beendet_lauf_vor_live_aufholen() -> void:
	# Arrange
	var a: Aufbau = _aufbau()
	_oeffnen(a)
	# Act
	var verbraucht: bool = a.eingabe.taste(_taste(KEY_SPACE))
	# Assert
	assert_bool(verbraucht).is_true()
	assert_int(a.zustand.zustand()).is_equal(Z.AUFHOLEN)


func test_escape_im_lauf_bei_live_beendet_lauf_einsetzen() -> void:
	# Arrange
	var a: Aufbau = _aufbau(true, &"live")
	_oeffnen(a)
	# Act
	var verbraucht: bool = a.eingabe.taste(_taste(KEY_ESCAPE))
	# Assert
	assert_bool(verbraucht).is_true()
	assert_int(a.zustand.zustand()).is_equal(Z.EINSETZEN)


func test_escape_im_aufholen_ohne_wirkung() -> void:
	# Arrange
	var a: Aufbau = _aufbau()
	_oeffnen(a)
	a.eingabe.karte_tipp()
	# Act
	var verbraucht: bool = a.eingabe.taste(_taste(KEY_ESCAPE))
	# Assert
	assert_bool(verbraucht).is_false()
	assert_int(a.zustand.zustand()).is_equal(Z.AUFHOLEN)


func test_andere_taste_loslassen_und_wiederholung_ohne_wirkung() -> void:
	# Arrange
	var a: Aufbau = _aufbau()
	_oeffnen(a)
	# Act
	var enter: bool = a.eingabe.taste(_taste(KEY_ENTER))
	var los: bool = a.eingabe.taste(_taste(KEY_SPACE, false))
	var echo: bool = a.eingabe.taste(_taste(KEY_SPACE, true, true))
	# Assert
	assert_bool(enter or los or echo).is_false()
	assert_int(a.zustand.zustand()).is_equal(Z.LAUF)


func test_leertaste_in_ruhe_wird_nicht_verbraucht() -> void:
	# Arrange
	var a: Aufbau = _aufbau()
	# Act
	var verbraucht: bool = a.eingabe.taste(_taste(KEY_SPACE))
	# Assert
	assert_bool(verbraucht).is_false()
	assert_int(a.zustand.zustand()).is_equal(Z.RUHE)


# --- Tipp-Quellen ---

func test_karte_tipp_ueber_signal_beendet_lauf() -> void:
	# Arrange
	var a: Aufbau = _aufbau()
	var quelle: KarteSignal = KarteSignal.new()
	a.eingabe.karte_anbinden(quelle.tipp_im_lauf)
	_oeffnen(a)
	# Act
	quelle.tipp_im_lauf.emit()
	# Assert
	assert_int(a.zustand.zustand()).is_equal(Z.AUFHOLEN)


func test_tipp_auf_streifen_beendet_lauf_tipp_daneben_nicht() -> void:
	# Arrange
	var a: Aufbau = _aufbau()
	var streifen: Logstreifen = auto_free(Logstreifen.new())
	streifen.size = Vector2(56, 844)
	add_child(streifen)
	a.eingabe.streifen_anbinden(streifen)
	_oeffnen(a)
	var daneben: InputEventScreenTouch = InputEventScreenTouch.new()
	daneben.pressed = true
	daneben.index = 3
	daneben.position = Vector2(200, 400)
	var drauf: InputEventMouseButton = InputEventMouseButton.new()
	drauf.pressed = true
	drauf.button_index = MOUSE_BUTTON_LEFT
	drauf.device = InputEvent.DEVICE_ID_MOUSE
	drauf.position = Vector2(20, 400)
	# Act
	var a_daneben: bool = a.eingabe.zeiger(daneben)
	var zustand_daneben: Z = a.zustand.zustand()
	var a_drauf: bool = a.eingabe.zeiger(drauf)
	# Assert
	assert_bool(a_daneben).is_false()
	assert_int(zustand_daneben).is_equal(Z.LAUF)
	assert_bool(a_drauf).is_true()
	assert_int(a.zustand.zustand()).is_equal(Z.AUFHOLEN)


func _beruehrung(ort: Vector2, gedrueckt: bool, index: int = 0) -> InputEventScreenTouch:
	var t: InputEventScreenTouch = InputEventScreenTouch.new()
	t.position = ort
	t.pressed = gedrueckt
	t.index = index
	return t


# Regel 8: Ziehen im Lauf bleibt wirkungslos; nur ein Tipp außerhalb der Kartenfläche beendet ihn (Regel 7).
func test_rand_tipp_beendet_lauf_ziehen_und_karte_nicht() -> void:
	# Arrange
	var a: Aufbau = _aufbau()
	a.eingabe.rand_anbinden(func() -> Rect2: return Rect2(0, 84, 390, 640))
	_oeffnen(a)
	var weg: float = LaufEingabeWerte.laden().tipp_weg
	# Act / Assert: Ziehen ab dem Rand
	a.eingabe.rand_zeiger(_beruehrung(Vector2(195, 774), true))
	assert_bool(a.eingabe.rand_zeiger(_beruehrung(Vector2(195 + weg, 774), false))).is_false()
	# Tipp auf die Kartenfläche gehört der Karte
	a.eingabe.rand_zeiger(_beruehrung(Vector2(195, 400), true))
	assert_bool(a.eingabe.rand_zeiger(_beruehrung(Vector2(195, 400), false))).is_false()
	# Ein anderer Finger löst nicht aus
	a.eingabe.rand_zeiger(_beruehrung(Vector2(195, 774), true, 1))
	assert_bool(a.eingabe.rand_zeiger(_beruehrung(Vector2(195, 774), false, 2))).is_false()
	assert_int(a.zustand.zustand()).is_equal(Z.LAUF)
	assert_bool(a.eingabe.rand_zeiger(_beruehrung(Vector2(195, 774), false, 1))).is_true()
	assert_int(a.zustand.zustand()).is_equal(Z.AUFHOLEN)


# --- AC-34: Ansage genau einmal ---

func test_lauf_satz_einmal_ueber_host_auch_nach_warten() -> void:
	# Arrange
	var a: Aufbau = _aufbau(true)
	# Act: Lauf, Warten, wieder Lauf, dann Tipp
	_oeffnen(a)
	a.zustand.ereignis(ZeitrafferZustand.E_SCHEIBE_FEHLT)
	a.zustand.ereignis(ZeitrafferZustand.E_SCHEIBE_FERTIG)
	a.eingabe.taste(_taste(KEY_SPACE))
	# Assert
	var ansagen: Array[Dictionary] = _ansagen_host(a)
	assert_int(ansagen.size()).is_equal(1)
	assert_str(ansagen[0].text).is_equal(SATZ_14H)
	assert_int(a.eingabe.ansagen()).is_equal(1)
	assert_int(a.region.accessibility_live).is_equal(AccessibilityServer.LIVE_OFF)
	assert_str(a.region.text).is_empty()


func test_lauf_satz_desktop_ueber_live_region_polite() -> void:
	# Arrange
	var a: Aufbau = _aufbau(false)
	# Act
	_oeffnen(a)
	# Assert
	assert_int(_ansagen_host(a).size()).is_equal(0)
	assert_int(a.region.accessibility_live).is_equal(AccessibilityServer.LIVE_POLITE)
	assert_str(a.region.text).is_equal(SATZ_14H)
	assert_int(a.eingabe.ansagen()).is_equal(1)


func test_lauf_satz_dauer_einheiten_und_einzahl() -> void:
	# Arrange
	var w: LaufEingabeWerte = LaufEingabeWerte.laden()
	# Act / Assert
	assert_str(w.lauf_satz(3600)).is_equal("Zeitraffer, 1 Stunde. Tippen zum Beenden.")
	assert_str(w.lauf_satz(2700)).is_equal("Zeitraffer, 45 Minuten. Tippen zum Beenden.")
	assert_str(w.lauf_satz(40 * 86400)).is_equal("Zeitraffer, 40 Tage. Tippen zum Beenden.")


func test_werte_unbekannte_taste_ungueltig() -> void:
	# Arrange
	var roh: String = FileAccess.get_file_as_string(LaufEingabeWerte.PFAD).replace("\"Escape\"", "\"KeineTaste\"")
	# Act / Assert
	assert_object(LaufEingabeWerte.aus_text(roh)).is_null()


# --- AC-14: Sperre und Leiste ---

func test_sperre_lauf_in_lauf_und_aufholen_leiste_unsichtbar() -> void:
	# Arrange
	var a: Aufbau = _aufbau()
	var leiste: Control = auto_free(Control.new())
	a.eingabe.leiste_anbinden(leiste)
	# Act / Assert: Lauf
	_oeffnen(a)
	assert_int(a.sperre.wirksam()).is_equal(EingabeSperre.Grund.LAUF)
	assert_bool(a.sperre.primaerknoepfe_gesperrt()).is_true()
	assert_bool(leiste.visible).is_false()
	# Aufholen: bis Live gesperrt
	a.eingabe.karte_tipp()
	assert_int(a.sperre.wirksam()).is_equal(EingabeSperre.Grund.LAUF)
	assert_bool(leiste.visible).is_false()
	# Live: Einsetzen, Sperre frei
	a.kern.zustand_setzen(&"live")
	a.zustand.bild(a.kern.snapshot())
	assert_int(a.zustand.zustand()).is_equal(Z.EINSETZEN)
	assert_int(a.sperre.wirksam()).is_equal(EingabeSperre.Grund.KEINE)
	assert_bool(leiste.visible).is_true()


# --- AC-15: reduzierte Bewegung ---

func test_reduzierte_bewegung_kein_lauf_streifen_unsichtbar() -> void:
	# Arrange
	var a: Aufbau = _aufbau()
	var streifen: Logstreifen = auto_free(Logstreifen.new())
	add_child(streifen)
	a.eingabe.streifen_anbinden(streifen)
	# Act
	a.eingabe.bewegung_reduziert_setzen(true)
	_oeffnen(a)
	# Assert
	assert_int(a.zustand.zustand()).is_equal(Z.AUFHOLEN)
	assert_bool(streifen.visible).is_false()
	assert_bool(streifen.reduzierte_bewegung).is_true()
	assert_int(streifen.bild()).is_equal(LogstreifenZeichen.Bild.AUS)
	assert_int(a.eingabe.ansagen()).is_equal(0)


func test_reduzierte_bewegung_im_lauf_beendet_lauf() -> void:
	# Arrange
	var a: Aufbau = _aufbau()
	_oeffnen(a)
	# Act
	a.eingabe.bewegung_reduziert_setzen(true)
	# Assert
	assert_int(a.zustand.zustand()).is_equal(Z.AUFHOLEN)


## Ersatz für die Karte: nur das Signal „Tipp im Lauf“.
class KarteSignal extends RefCounted:
	signal tipp_im_lauf()
