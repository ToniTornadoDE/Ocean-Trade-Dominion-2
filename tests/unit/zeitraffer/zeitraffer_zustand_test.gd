## Zeitraffer Story 004: Besuchsbeginn und Zustandsmaschine (GDD Regeln 1, 2 und 9, States and Transitions, Edge Cases;
## AC-1, AC-2, AC-32; TR-zeitraffer-001). Liest die echte Regeldatei des Zeitraffers; Kern und Uhr sind Doubles.
extends GdUnitTestSuite

const KernDouble = preload("res://tests/unit/zeitraffer/doubles/zr_zustand_kern_double.gd")
const Z := ZeitrafferZustand.Zustand

const PFAD: String = "res://assets/data/darstellung/zeitraffer_regeln.json"
## `besuch_pause_s` aus `assets/data/regeldaten/kern_klasse_b.json` (Kern, Klasse B).
const BESUCH_PAUSE_S: int = 300
## `zuletzt_aktiv` = T und Spielzeit des geladenen Stands (Fixture-Wanduhrsekunde).
const T_S: int = 1_800_000_000
## Abwesenheit aus AC-1 (Grenzwert der Akzeptanzkriterien).
const ABW_AC1_S: int = 7200


func _regeln() -> ZeitrafferRegeln:
	var r: ZeitrafferRegeln = ZeitrafferRegeln.aus_text(FileAccess.get_file_as_string(PFAD), BESUCH_PAUSE_S)
	assert_object(r).is_not_null()
	return r


func _kern(zustand: StringName = &"live") -> KernDouble:
	var k: KernDouble = KernDouble.new(zustand)
	k.spielzeit_s = T_S
	k.zuletzt_aktiv_s = T_S
	k.besuch_pause_s = BESUCH_PAUSE_S
	return k


func _maschine(kern: KernDouble, uhr: FakeUhr) -> ZeitrafferZustand:
	return ZeitrafferZustand.new(kern, uhr, _regeln())


# Tab wird zur Uhrsekunde [param uhr_s] sichtbar, danach ein Bild.
func _sichtbar(m: ZeitrafferZustand, kern: KernDouble, uhr: FakeUhr, uhr_s: int) -> void:
	uhr.setzen(uhr_s)
	kern.sichtbar_werden(uhr_s)
	m.bild(kern.snapshot())


# Bringt die Maschine per Öffnen mit AC-1-Abwesenheit in den Lauf.
func _in_lauf(m: ZeitrafferZustand, kern: KernDouble, uhr: FakeUhr) -> void:
	_sichtbar(m, kern, uhr, T_S + ABW_AC1_S)
	assert_int(m.zustand()).is_equal(Z.LAUF)


# --- AC-1 (Regel 1) ---

func test_ac1_rueckkehr_unter_besuch_pause_bleibt_ruhe() -> void:
	# Arrange
	var kern: KernDouble = _kern()
	var uhr: FakeUhr = FakeUhr.new(T_S)
	var m: ZeitrafferZustand = _maschine(kern, uhr)
	# Act
	_sichtbar(m, kern, uhr, T_S + BESUCH_PAUSE_S - 1)
	# Assert: weder Lauf noch Halbblatt
	assert_int(m.zustand()).is_equal(Z.RUHE)
	assert_bool(m.oeffnen_wartet()).is_false()


func test_ac1_rueckkehr_nach_7200_s_startet_lauf() -> void:
	# Arrange
	var kern: KernDouble = _kern()
	var uhr: FakeUhr = FakeUhr.new(T_S)
	var m: ZeitrafferZustand = _maschine(kern, uhr)
	# Act
	_sichtbar(m, kern, uhr, T_S + ABW_AC1_S)
	# Assert
	assert_int(m.zustand()).is_equal(Z.LAUF)
	assert_int(m.abw_s).is_equal(ABW_AC1_S)
	assert_int(m.geladen_s).is_equal(T_S)
	assert_int(m.zielzeit_s).is_equal(T_S + ABW_AC1_S)


func test_abwesenheit_knapp_unter_lauf_min_s_einsetzen_ohne_lauf() -> void:
	# Arrange
	var r: ZeitrafferRegeln = _regeln()
	var kern: KernDouble = _kern()
	var uhr: FakeUhr = FakeUhr.new(T_S)
	var m: ZeitrafferZustand = _maschine(kern, uhr)
	# Act
	_sichtbar(m, kern, uhr, T_S + r.lauf_min_s - 1)
	# Assert: Regel 2, Rückkehr-Ansicht folgt direkt über Einsetzen
	assert_int(m.zustand()).is_equal(Z.EINSETZEN)


func test_abwesenheit_genau_lauf_min_s_startet_lauf() -> void:
	var r: ZeitrafferRegeln = _regeln()
	var kern: KernDouble = _kern()
	var uhr: FakeUhr = FakeUhr.new(T_S)
	var m: ZeitrafferZustand = _maschine(kern, uhr)
	_sichtbar(m, kern, uhr, T_S + r.lauf_min_s)
	assert_int(m.zustand()).is_equal(Z.LAUF)


func test_ohne_lauf_vor_live_aufholen_dann_einsetzen_bei_live() -> void:
	# Arrange
	var r: ZeitrafferRegeln = _regeln()
	var kern: KernDouble = _kern(&"nachholen")
	var uhr: FakeUhr = FakeUhr.new(T_S)
	var m: ZeitrafferZustand = _maschine(kern, uhr)
	# Act
	_sichtbar(m, kern, uhr, T_S + r.lauf_min_s - 1)
	# Assert
	assert_int(m.zustand()).is_equal(Z.AUFHOLEN)
	kern.zustand_setzen(&"live")
	m.bild(kern.snapshot())
	assert_int(m.zustand()).is_equal(Z.EINSETZEN)


func test_gleiches_oeffnen_zweimal_gelesen_startet_keinen_neuen_lauf() -> void:
	# Arrange
	var kern: KernDouble = _kern()
	var uhr: FakeUhr = FakeUhr.new(T_S)
	var m: ZeitrafferZustand = _maschine(kern, uhr)
	_in_lauf(m, kern, uhr)
	m.tipp()
	var wechsel: Array = []
	m.zustand_geaendert.connect(func(alt: int, neu: int) -> void: wechsel.append([alt, neu]))
	# Act: derselbe Wert von oeffnen_seit im nächsten Bild
	m.bild(kern.snapshot())
	# Assert
	assert_int(m.zustand()).is_equal(Z.EINSETZEN)
	assert_array(wechsel).is_empty()


# --- AC-2 (Regel 1, neue Welt) ---

func test_ac2_neue_welt_nach_live_bleibt_ruhe() -> void:
	# Arrange: leerer Speicher, kein Öffnen (oeffnen_seit bleibt -1)
	var kern: KernDouble = _kern(&"laden")
	var uhr: FakeUhr = FakeUhr.new(T_S)
	var m: ZeitrafferZustand = _maschine(kern, uhr)
	# Act: Kern geht über Laden nach Live
	m.bild(kern.snapshot())
	kern.zustand_setzen(&"nachholen")
	m.bild(kern.snapshot())
	kern.zustand_setzen(&"live")
	m.bild(kern.snapshot())
	# Assert: ohne Lauf und ohne Halbblatt
	assert_int(m.zustand()).is_equal(Z.RUHE)
	assert_bool(m.oeffnen_wartet()).is_false()


# --- AC-32 (Uhr vor der Spielzeit, reduzierte Bewegung im Lauf) ---

func test_ac32_uhr_vor_spielzeit_kein_lauf() -> void:
	# Arrange
	var kern: KernDouble = _kern()
	var uhr: FakeUhr = FakeUhr.new(T_S - ABW_AC1_S)
	var m: ZeitrafferZustand = _maschine(kern, uhr)
	# Act: der Kern meldet Öffnen, die Uhr steht vor der Spielzeit
	kern.oeffnen_setzen(T_S - ABW_AC1_S)
	m.bild(kern.snapshot())
	# Assert
	assert_int(m.zustand()).is_not_equal(Z.LAUF)
	assert_int(m.zustand()).is_equal(Z.EINSETZEN)
	assert_int(m.abw_s).is_less_equal(0)
	assert_int(m.zielzeit_s).is_equal(T_S)


func test_ac32_uhr_gleich_spielzeit_vor_live_aufholen_ohne_lauf() -> void:
	var kern: KernDouble = _kern(&"nachholen")
	var uhr: FakeUhr = FakeUhr.new(T_S)
	var m: ZeitrafferZustand = _maschine(kern, uhr)
	kern.oeffnen_setzen(T_S)
	m.bild(kern.snapshot())
	assert_int(m.zustand()).is_equal(Z.AUFHOLEN)
	assert_int(m.abw_s).is_equal(0)


func test_ac32_reduzierte_bewegung_im_lauf_endet_wie_tipp_vor_live() -> void:
	# Arrange: zwei gleiche Läufe vor Live
	var kern_a: KernDouble = _kern(&"nachholen")
	var uhr_a: FakeUhr = FakeUhr.new(T_S)
	var a: ZeitrafferZustand = _maschine(kern_a, uhr_a)
	_in_lauf(a, kern_a, uhr_a)
	var kern_b: KernDouble = _kern(&"nachholen")
	var uhr_b: FakeUhr = FakeUhr.new(T_S)
	var b: ZeitrafferZustand = _maschine(kern_b, uhr_b)
	_in_lauf(b, kern_b, uhr_b)
	# Act
	a.tipp()
	b.bewegung_reduziert_setzen(true)
	# Assert
	assert_int(b.zustand()).is_equal(a.zustand())
	assert_int(b.zustand()).is_equal(Z.AUFHOLEN)


func test_ac32_reduzierte_bewegung_im_lauf_bei_live_einsetzen() -> void:
	var kern: KernDouble = _kern()
	var uhr: FakeUhr = FakeUhr.new(T_S)
	var m: ZeitrafferZustand = _maschine(kern, uhr)
	_in_lauf(m, kern, uhr)
	m.bewegung_reduziert_setzen(true)
	assert_int(m.zustand()).is_equal(Z.EINSETZEN)


func test_reduzierte_bewegung_im_warten_endet_wie_tipp() -> void:
	var kern: KernDouble = _kern(&"nachholen")
	var uhr: FakeUhr = FakeUhr.new(T_S)
	var m: ZeitrafferZustand = _maschine(kern, uhr)
	_in_lauf(m, kern, uhr)
	m.ereignis(ZeitrafferZustand.E_SCHEIBE_FEHLT)
	m.bewegung_reduziert_setzen(true)
	assert_int(m.zustand()).is_equal(Z.AUFHOLEN)


func test_reduzierte_bewegung_beim_oeffnen_kein_lauf() -> void:
	# Regel 9: kein Lauf, zuerst Aufholen
	var kern: KernDouble = _kern(&"nachholen")
	var uhr: FakeUhr = FakeUhr.new(T_S)
	var m: ZeitrafferZustand = _maschine(kern, uhr)
	m.bewegung_reduziert_setzen(true)
	_sichtbar(m, kern, uhr, T_S + ABW_AC1_S)
	assert_int(m.zustand()).is_equal(Z.AUFHOLEN)


# --- Edge Cases aus den Implementation Notes ---

func test_kern_bleibt_in_laden_kein_lauf_und_wartet() -> void:
	# Arrange
	var kern: KernDouble = _kern(&"laden")
	var uhr: FakeUhr = FakeUhr.new(T_S)
	var m: ZeitrafferZustand = _maschine(kern, uhr)
	# Act: Öffnen gemeldet, Kern bleibt in Laden über mehrere Bilder
	_sichtbar(m, kern, uhr, T_S + ABW_AC1_S)
	m.bild(kern.snapshot())
	# Assert
	assert_int(m.zustand()).is_equal(Z.RUHE)
	assert_bool(m.oeffnen_wartet()).is_true()


func test_kern_verlaesst_laden_wertet_wartendes_oeffnen_aus() -> void:
	var kern: KernDouble = _kern(&"laden")
	var uhr: FakeUhr = FakeUhr.new(T_S)
	var m: ZeitrafferZustand = _maschine(kern, uhr)
	_sichtbar(m, kern, uhr, T_S + ABW_AC1_S)
	kern.zustand_setzen(&"nachholen")
	m.bild(kern.snapshot())
	assert_bool(m.oeffnen_wartet()).is_false()
	assert_int(m.zustand()).is_equal(Z.LAUF)


func test_live_nach_nachholen_im_besuch_ohne_oeffnen_kein_lauf() -> void:
	# Arrange: ganzer Besuch bis Ruhe; oeffnen_seit bleibt auf dem Wert dieses Besuchs stehen
	var kern: KernDouble = _kern()
	var uhr: FakeUhr = FakeUhr.new(T_S)
	var m: ZeitrafferZustand = _maschine(kern, uhr)
	_in_lauf(m, kern, uhr)
	m.ereignis(ZeitrafferZustand.E_ENDE)
	m.ereignis(ZeitrafferZustand.E_FOLGE_ENDET)
	m.ereignis(ZeitrafferZustand.E_SCHLIESSEN)
	assert_int(m.zustand()).is_equal(Z.RUHE)
	var wechsel: Array = []
	m.zustand_geaendert.connect(func(alt: int, neu: int) -> void: wechsel.append([alt, neu]))
	# Act: Kern fällt aus Live nach Nachholen, kein neues Öffnen
	kern.zustand_setzen(&"nachholen")
	m.bild(kern.snapshot())
	m.bild(kern.snapshot())
	# Assert
	assert_int(m.zustand()).is_equal(Z.RUHE)
	assert_array(wechsel).is_empty()


func test_neues_oeffnen_bei_offenem_halbblatt_startet_lauf() -> void:
	# Arrange: ein Besuch bis zum Halbblatt
	var kern: KernDouble = _kern()
	var uhr: FakeUhr = FakeUhr.new(T_S)
	var m: ZeitrafferZustand = _maschine(kern, uhr)
	_in_lauf(m, kern, uhr)
	m.ereignis(ZeitrafferZustand.E_ENDE)
	m.ereignis(ZeitrafferZustand.E_FOLGE_ENDET)
	assert_int(m.zustand()).is_equal(Z.RUECKKEHR)
	kern.spielzeit_s = T_S + ABW_AC1_S
	# Act: neues Öffnen nach weiteren 7 200 s
	_sichtbar(m, kern, uhr, T_S + 2 * ABW_AC1_S)
	# Assert
	assert_int(m.zustand()).is_equal(Z.LAUF)
	assert_int(m.abw_s).is_equal(ABW_AC1_S)


func test_neues_oeffnen_bei_logbuch_aus_rueckkehr_schliesst_und_startet_lauf() -> void:
	var kern: KernDouble = _kern()
	var uhr: FakeUhr = FakeUhr.new(T_S)
	var m: ZeitrafferZustand = _maschine(kern, uhr)
	_in_lauf(m, kern, uhr)
	m.ereignis(ZeitrafferZustand.E_ENDE)
	m.ereignis(ZeitrafferZustand.E_FOLGE_ENDET)
	m.ereignis(ZeitrafferZustand.E_HOCHZIEHEN)
	assert_int(m.zustand()).is_equal(Z.LOGBUCH)
	assert_bool(m.aus_rueckkehr).is_true()
	kern.spielzeit_s = T_S + ABW_AC1_S
	_sichtbar(m, kern, uhr, T_S + 2 * ABW_AC1_S)
	assert_int(m.zustand()).is_equal(Z.LAUF)
	assert_bool(m.aus_rueckkehr).is_false()


func test_neues_oeffnen_im_lauf_startet_neuen_lauf() -> void:
	# Edge Case „Tab im Lauf über besuch_pause_s versteckt“: neuer Lauf ab dem zuletzt gerechneten Stand
	var kern: KernDouble = _kern(&"nachholen")
	var uhr: FakeUhr = FakeUhr.new(T_S)
	var m: ZeitrafferZustand = _maschine(kern, uhr)
	_in_lauf(m, kern, uhr)
	kern.spielzeit_s = T_S + 600
	_sichtbar(m, kern, uhr, T_S + ABW_AC1_S + BESUCH_PAUSE_S)
	assert_int(m.zustand()).is_equal(Z.LAUF)
	assert_int(m.geladen_s).is_equal(T_S + 600)
	assert_int(m.abw_s).is_equal(ABW_AC1_S + BESUCH_PAUSE_S - 600)


# --- Übergangstabelle gegen Doubles (Ereignisse der Folge-Stories) ---

func test_tipp_im_lauf_vor_live_fuehrt_nach_aufholen() -> void:
	var kern: KernDouble = _kern(&"nachholen")
	var uhr: FakeUhr = FakeUhr.new(T_S)
	var m: ZeitrafferZustand = _maschine(kern, uhr)
	_in_lauf(m, kern, uhr)
	assert_bool(m.tipp()).is_true()
	assert_int(m.zustand()).is_equal(Z.AUFHOLEN)


func test_scheibe_fehlt_und_fertig_wechselt_warten_und_lauf() -> void:
	var kern: KernDouble = _kern(&"nachholen")
	var uhr: FakeUhr = FakeUhr.new(T_S)
	var m: ZeitrafferZustand = _maschine(kern, uhr)
	_in_lauf(m, kern, uhr)
	m.ereignis(ZeitrafferZustand.E_SCHEIBE_FEHLT)
	assert_int(m.zustand()).is_equal(Z.WARTEN)
	m.ereignis(ZeitrafferZustand.E_SCHEIBE_FERTIG)
	assert_int(m.zustand()).is_equal(Z.LAUF)


func test_ganzer_besuch_endet_in_ruhe() -> void:
	var kern: KernDouble = _kern()
	var uhr: FakeUhr = FakeUhr.new(T_S)
	var m: ZeitrafferZustand = _maschine(kern, uhr)
	_in_lauf(m, kern, uhr)
	m.ereignis(ZeitrafferZustand.E_ENDE)
	assert_int(m.zustand()).is_equal(Z.EINSETZEN)
	m.tipp()
	assert_int(m.zustand()).is_equal(Z.RUECKKEHR)
	m.ereignis(ZeitrafferZustand.E_SCHLIESSEN)
	assert_int(m.zustand()).is_equal(Z.RUHE)


func test_merker_aus_rueckkehr_beim_schliessen_im_signal_noch_lesbar() -> void:
	var kern: KernDouble = _kern()
	var uhr: FakeUhr = FakeUhr.new(T_S)
	var m: ZeitrafferZustand = _maschine(kern, uhr)
	_in_lauf(m, kern, uhr)
	m.ereignis(ZeitrafferZustand.E_ENDE)
	m.ereignis(ZeitrafferZustand.E_FOLGE_ENDET)
	m.ereignis(ZeitrafferZustand.E_HOCHZIEHEN)
	var gelesen: Array = []
	m.zustand_geaendert.connect(func(_alt: int, _neu: int) -> void: gelesen.append(m.aus_rueckkehr))
	m.ereignis(ZeitrafferZustand.E_SCHLIESSEN)
	assert_array(gelesen).is_equal([true])
	assert_bool(m.aus_rueckkehr).is_false()


func test_logbuch_aus_ruhe_ohne_merker_und_zurueck() -> void:
	var m: ZeitrafferZustand = _maschine(_kern(), FakeUhr.new(T_S))
	assert_bool(m.ereignis(ZeitrafferZustand.E_LOGBUCH_OEFFNEN)).is_true()
	assert_int(m.zustand()).is_equal(Z.LOGBUCH)
	assert_bool(m.aus_rueckkehr).is_false()
	m.ereignis(ZeitrafferZustand.E_SCHLIESSEN)
	assert_int(m.zustand()).is_equal(Z.RUHE)


func test_nicht_vorgesehenes_ereignis_aendert_nichts() -> void:
	var m: ZeitrafferZustand = _maschine(_kern(), FakeUhr.new(T_S))
	assert_bool(m.ereignis(ZeitrafferZustand.E_ENDE)).is_false()
	assert_bool(m.tipp()).is_false()
	assert_bool(m.ereignis(&"unbekannt")).is_false()
	assert_int(m.zustand()).is_equal(Z.RUHE)
