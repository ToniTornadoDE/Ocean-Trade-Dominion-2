## EO Story 023 Teil F: Kontor → Investieren → „Kai kaufen“ → Hafen-Treffer → „Weiter“ → Streifen → „Kaufen“ sendet
## `kai_kaufen` über den Kommandoweg. Produktionshost mit Speicher (FakeAdapter mit Datenbank) und echter Gründung, damit
## der Spieler erschlossene Häfen hat und der echte Kommando-Log geprüft wird.
extends GdUnitTestSuite

const HOST_SZENE: String = "res://src/host/host.tscn"
const SCHEIBEN: String = "res://tests/fixtures/host/scheiben_werte.json"
const LOG_MAX: int = 1_000_000
## Fake-Verzug je Speichertransaktion und höchste Schrittzahl (wie `einstieg_gruendung_uebernahme_test.gd`).
const VERZUG_MS: int = 1000
const MAX_SCHRITTE: int = 12

var _adapter: FakeAdapter = null
var _uhr_us: int = 0
var _max_fps_vorher: int = 0


func before_test() -> void:
	_max_fps_vorher = Engine.max_fps
	_adapter = FakeAdapter.new()
	# In der App ist der Speicher dauerhaft; im Tab sichert die Gründung nicht (wie einstieg_gruendung_uebernahme_test).
	_adapter.ist_app = true
	_uhr_us = 0


func after_test() -> void:
	Engine.max_fps = _max_fps_vorher


func _hauptszene() -> Host:
	var host: Host = load(HOST_SZENE).instantiate()
	host.eingaben_anpassen = func(e: Host.Eingaben) -> void:
		e.uhr_quelle = func() -> float: return 1_700_000_000
		e.scheiben_zeit = func() -> int:
			_uhr_us += 1000
			return _uhr_us
		e.scheibe_uhr = e.scheiben_zeit
		e.tag_quelle = func(_name: StringName) -> bool: return false
		e.scheiben_werte = HostScheiben.Werte.aus_text(FileAccess.get_file_as_string(SCHEIBEN))
		e.fehler_senke = func(_art: StringName) -> void: pass
		e.max_fps_schnittstelle = HostTakt.MaxFps.new()
		e.adapter_fabrik = func() -> SpeicherAdapter: return _adapter
		(e.einstieg_quelle as EinstiegFortschritt).teil1_setzen(true)
	add_child(host)
	return auto_free(host)


# Gründung wie `host_gruendung_produktion_test.gd` und `einstieg_gruendung_uebernahme_test.gd`; der Fake-Speicher
# antwortet sofort, gewartet wird nur auf begrenzt viele Frames, nicht auf Zeit.
func _gruenden(host: Host) -> void:
	host.start_ergebnis().einstieg.gruendung_blatt_abgeglitten()
	_adapter.standard_plan = FakeAdapter.Fehlerplan.neu(FakeAdapter.Modus.NORMAL, VERZUG_MS)
	assert_bool(host.gruendung_bestaetigen("Nordsee Linie", &"blau", 3)).is_true()
	await get_tree().process_frame
	for _i: int in MAX_SCHRITTE:
		if host.start_ergebnis().kern.zustand() == KernZustand.LIVE:
			return
		_adapter.vorruecken(VERZUG_MS)
		await get_tree().process_frame
		await get_tree().process_frame


func _arten_ab(register: LesesichtRegister, ab: int) -> Array[StringName]:
	var arten: Array[StringName] = []
	for le: LogEintrag in register.log_lesen(ab, LOG_MAX):
		arten.append(le.art)
	return arten


func test_host_oberflaeche_kaikauf_aus_dem_kontor_sendet_kai_kaufen() -> void:
	# Arrange
	var host: Host = _hauptszene()
	var e: Host.Ergebnis = host.start_ergebnis()
	await _gruenden(host)
	assert_str(String(e.kern.zustand())).is_equal("live")
	# Die Gründung muss gesichert sein, sonst lehnt das Journal jeden Kauf mit `nicht_gesichert` ab.
	assert_bool(e.kern.gruendung_ablauf().ohne_sicherung()).is_false()
	var o: Oberflaeche = e.oberflaeche.oberflaeche
	assert_object(o.investieren_blatt()).is_not_null()
	var register: LesesichtRegister = e.kern.lesesicht_register()
	var log_vorher: int = register.log_lesen(0, LOG_MAX).size()
	# Act: Kontor → Investieren → „Kai kaufen“
	o._kontor_oeffnen()
	o._kontor_eintrag(Kontor.EINTRAG_INVESTIEREN)
	var k: EoInvestierenBlattKnoten = o.inhalt_knoten() as EoInvestierenBlattKnoten
	assert_object(k).is_not_null()
	k.knopf(EoInvestierenBlattKnoten.T_KAI_KAUFEN).pressed.emit()
	var waehlbar: PackedInt64Array = o.investieren_blatt().eintraege()["waehlbar"]
	assert_bool(waehlbar.is_empty()).is_false()
	var hafen: int = waehlbar[0]
	o._auf_treffer(Karte.TREFFER_HAFEN, PackedInt64Array([hafen]), Vector2.ZERO)
	var weiter: Button = k.knopf(EoInvestierenBlattKnoten.T_WEITER)
	assert_bool(weiter.disabled).is_false()
	weiter.pressed.emit()
	var st: Bestaetigungsstreifen = o.investieren_blatt().streifen()
	assert_object(st).is_not_null()
	assert_str(String(st.kommando.art)).is_equal(String(Investitionen.ART_KAI_KAUFEN))
	assert_int(st.kommando.nutzdaten[Investitionen.NUTZ_HAFEN]).is_equal(hafen)
	k.knopf(EoInvestierenBlattKnoten.T_KAUFEN).pressed.emit()
	# Assert: im Log, notfalls nach begrenzt vielen Frames (deterministische Scheibenuhr, keine Wartezeit)
	for _i: int in MAX_SCHRITTE:
		if _arten_ab(register, log_vorher).has(Investitionen.ART_KAI_KAUFEN):
			break
		_adapter.vorruecken(VERZUG_MS)
		await get_tree().process_frame
		await get_tree().process_frame
	assert_array(_arten_ab(register, log_vorher)).contains([Investitionen.ART_KAI_KAUFEN])
	assert_object(o.investieren_blatt().streifen()).is_null()
