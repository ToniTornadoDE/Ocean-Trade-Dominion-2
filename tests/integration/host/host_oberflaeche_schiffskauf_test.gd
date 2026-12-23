## Schiffskauf am Produktionshost (UX `design/ux/investieren.md` IV-5, IV-10; GDD Entscheidungs-Oberfläche AC-34;
## Nutzerfrage 2026-12-22 „wie kann ich denn schiffe kaufen“): vom Tipp auf „Kontor“ bis zum Schiff auf der Linie. Echte
## Gründung und Speicher (FakeAdapter mit Datenbank); geprüft werden Kommando-Log und Lesesichten.
extends GdUnitTestSuite

const HOST_SZENE: String = "res://src/host/host.tscn"
const SCHEIBEN: String = "res://tests/fixtures/host/scheiben_werte.json"
const LOG_MAX: int = 1_000_000
## Fake-Verzug je Speichertransaktion und höchste Schrittzahl (wie `einstieg_gruendung_uebernahme_test.gd`).
const VERZUG_MS: int = 1000
const MAX_SCHRITTE: int = 12
const WAND_START_S: float = 1_700_000_000.0
## Sekunden, um die [method _spielzeit_laufen] die Wanduhr stellt.
const LAUF_S: float = 2.0
const KLASSE: int = 1
const KLASSE_TEUER: int = 2
const KREDIT: int = 3_600_000

var _adapter: FakeAdapter = null
var _uhr_us: int = 0
# Wanduhr in Sekunden; sie läuft nur in [method _spielzeit_laufen], damit der Kern angenommene Kommandos anwendet.
var _wand_s: float = WAND_START_S
var _max_fps_vorher: int = 0


func before_test() -> void:
	_max_fps_vorher = Engine.max_fps
	_adapter = FakeAdapter.new()
	# In der App ist der Speicher dauerhaft; im Tab sichert die Gründung nicht (wie einstieg_gruendung_uebernahme_test).
	_adapter.ist_app = true
	_uhr_us = 0
	_wand_s = WAND_START_S


func after_test() -> void:
	Engine.max_fps = _max_fps_vorher


func _hauptszene() -> Host:
	var host: Host = load(HOST_SZENE).instantiate()
	host.eingaben_anpassen = func(e: Host.Eingaben) -> void:
		e.uhr_quelle = func() -> float: return _wand_s
		# Ohne eigene Uhr zählt echte Zeit: Ein Bild über `sichtbar_luecke_ms` gälte als Verstecken und Zeigen des Tabs,
		# und der Kern bliebe bei stehender Wanduhr in Nachholen. Unter Last scheiterte der Test dadurch zeitweise.
		e.sichtbar_uhr_ms = func() -> int: return 0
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


# Wartet begrenzt viele Frames, bis nach [param ab] die Kommandoart [param art] im Log steht (deterministische Uhr).
func _im_log(register: LesesichtRegister, ab: int, art: StringName) -> LogEintrag:
	for _i: int in MAX_SCHRITTE:
		for le: LogEintrag in register.log_lesen(ab, LOG_MAX):
			if le.art == art:
				return le
		_adapter.vorruecken(VERZUG_MS)
		await get_tree().process_frame
		await get_tree().process_frame
	return null


func _bis_eingabe_frei(o: Oberflaeche) -> void:
	for _i: int in MAX_SCHRITTE:
		if o.eingabe_frei():
			return
		_adapter.vorruecken(VERZUG_MS)
		await get_tree().process_frame
		await get_tree().process_frame


# Lässt Spielzeit vergehen, bis angenommene Kommandos in den Lesesichten stehen. Der Host liest die Uhr in Live nicht neu
# (nur nach einer Journal-Bestätigung, beim Laden und beim Zeigen; Stand 2026-12-22); darum ruft der Test `zeit_pruefen` selbst.
func _spielzeit_laufen(kern: Kern) -> void:
	_wand_s += LAUF_S
	kern.zeit_pruefen()
	for _i: int in MAX_SCHRITTE:
		_adapter.vorruecken(VERZUG_MS)
		await get_tree().process_frame


# Das Startkapital deckt nach der Gründung kein Schiff; ein Kredit hilft wie im Spiel.
func _kredit(o: Oberflaeche, kern: Kern, register: LesesichtRegister) -> void:
	var k: Kommando = Kommando.new()
	k.besitzer = KommandoDienst.BESITZER_SPIELER
	k.art = Wirtschaft.KOMMANDO_KREDIT_AUFNEHMEN
	k.nutzdaten = {Wirtschaft.NUTZ_BETRAG: KREDIT}
	var ab: int = register.log_lesen(0, LOG_MAX).size()
	var weg: KommandoWeg = KommandoWeg.new(o._kommandos, o._weg_werte_holen(), o._sperre, o._grund_satz)
	var antwort: PruefErgebnis = weg.senden(k, 0)
	assert_bool(antwort.angenommen or antwort.offen).override_failure_message(String(antwort.grund)).is_true()
	assert_object(await _im_log(register, ab, k.art)).is_not_null()
	await _bis_eingabe_frei(o)
	await _spielzeit_laufen(kern)
	weg.loesen()


func test_host_schiff_kaufen_vom_kontor_bis_auf_die_linie() -> void:
	# Arrange
	var host: Host = _hauptszene()
	var e: Host.Ergebnis = host.start_ergebnis()
	await _gruenden(host)
	assert_str(String(e.kern.zustand())).is_equal("live")
	var o: Oberflaeche = e.oberflaeche.oberflaeche
	var register: LesesichtRegister = e.kern.lesesicht_register()
	await _kredit(o, e.kern, register)
	var ab: int = register.log_lesen(0, LOG_MAX).size()
	var hafen: int = o.investieren_blatt().eintraege()["waehlbar"][0]
	var flotte: int = (register.sicht(&"schiffe") as SchiffeLesesicht).schiffe().size()

	# Act 1: Kontor, Investieren, Küstenfrachter, Hafen, „Weiter“, „Kaufen“
	o._kontor_oeffnen()
	o._kontor_eintrag(Kontor.EINTRAG_INVESTIEREN)
	var k: EoInvestierenBlattKnoten = o.inhalt_knoten() as EoInvestierenBlattKnoten
	assert_str(k.schiff_eintrag(KLASSE).titel_text()).is_equal("Küstenfrachter")
	assert_bool(k.schiff_eintrag(KLASSE).ist_gedimmt()).is_false()
	assert_str(k.schiff_eintrag(KLASSE_TEUER).unterzeile_text()).contains("fehlen")
	k.schiff_eintrag(KLASSE).pressed.emit()
	o._auf_treffer(Karte.TREFFER_HAFEN, PackedInt64Array([hafen]), Vector2.ZERO)
	k.knopf(EoInvestierenBlattKnoten.T_WEITER).pressed.emit()
	assert_str(o.investieren_blatt().streifen().text_zeilen()[0]).is_equal("Küstenfrachter kaufen?")
	k.knopf(EoInvestierenBlattKnoten.T_KAUFEN).pressed.emit()
	assert_object(await _im_log(register, ab, InvestitionenKauf.ART_SCHIFF_KAUFEN)).is_not_null()
	await _bis_eingabe_frei(o)
	await _spielzeit_laufen(e.kern)

	# Assert 1: „Nach dem Schiffskauf“ steht, das Schiff liegt frei auf Reede.
	assert_str(String(o.offene_oberflaeche())).is_equal(String(Oberflaeche.NACH_SCHIFFSKAUF))
	assert_int((register.sicht(&"schiffe") as SchiffeLesesicht).schiffe().size()).is_equal(flotte + 1)
	var n: EoNachSchiffskaufKnoten = o.inhalt_knoten() as EoNachSchiffskaufKnoten
	assert_object(n).is_not_null()
	assert_str((n.get_node("Titel") as Label).text).is_equal("Neuer Küstenfrachter")
	var linie: int = o.investieren_blatt().linien()[0]["linie"]
	var vorher: int = (register.sicht(&"schiffe") as SchiffeLesesicht).schiffe_zugeteilt(linie)

	# Act 2: Linie wählen und Schiffszahl setzen
	(n.get_node("Rolle/Inhalt/Linie%d" % linie) as Button).pressed.emit()
	(n.get_node("Knopfzeile/Setzen") as Button).pressed.emit()
	assert_object(await _im_log(register, ab, SchiffeApi.ART_SCHIFFSZAHL_SETZEN)).is_not_null()
	await _bis_eingabe_frei(o)
	await _spielzeit_laufen(e.kern)

	# Assert 2: Das Schiff fährt für die Linie; „Fertig“ führt zurück zum Kontor.
	assert_int((register.sicht(&"schiffe") as SchiffeLesesicht).schiffe_zugeteilt(linie)).is_equal(vorher + 1)
	assert_str((n.get_node("Knopfzeile/Spaeter") as Button).text).is_equal("Fertig")
	(n.get_node("Knopfzeile/Spaeter") as Button).pressed.emit()
	assert_str(String(o.offene_oberflaeche())).is_equal(String(Oberflaeche.KONTOR))


# Schiffe und Reisen AC-57 mit den Daten des Produktionshosts: Das gekaufte Schiff liegt frei auf Reede, und das
# Hafen-Panel zählt es.
func test_host_hafen_panel_zaehlt_das_gekaufte_schiff_frei_auf_reede() -> void:
	# Arrange
	var host: Host = _hauptszene()
	var e: Host.Ergebnis = host.start_ergebnis()
	await _gruenden(host)
	var o: Oberflaeche = e.oberflaeche.oberflaeche
	var register: LesesichtRegister = e.kern.lesesicht_register()
	await _kredit(o, e.kern, register)
	var ab: int = register.log_lesen(0, LOG_MAX).size()
	var hafen: int = o.investieren_blatt().eintraege()["waehlbar"][0]
	o._kontor_oeffnen()
	o._kontor_eintrag(Kontor.EINTRAG_INVESTIEREN)
	var k: EoInvestierenBlattKnoten = o.inhalt_knoten() as EoInvestierenBlattKnoten
	k.schiff_eintrag(KLASSE).pressed.emit()
	o._auf_treffer(Karte.TREFFER_HAFEN, PackedInt64Array([hafen]), Vector2.ZERO)
	k.knopf(EoInvestierenBlattKnoten.T_WEITER).pressed.emit()
	k.knopf(EoInvestierenBlattKnoten.T_KAUFEN).pressed.emit()
	assert_object(await _im_log(register, ab, InvestitionenKauf.ART_SCHIFF_KAUFEN)).is_not_null()
	await _bis_eingabe_frei(o)
	await _spielzeit_laufen(e.kern)

	# Act
	o.schliessen()
	o._auf_treffer(Karte.TREFFER_HAFEN, PackedInt64Array([hafen]), Vector2.ZERO)
	await get_tree().process_frame

	# Assert
	var p: HafenPanel = o.inhalt_knoten() as HafenPanel
	assert_object(p).is_not_null()
	assert_str((p.get_node("Rolle/Inhalt/Zustand3") as Label).text).is_equal("Frei auf Reede: 1")
	assert_str((p.get_node("Rolle/Inhalt/FreiKlasse0") as Label).text).is_equal("davon Küstenfrachter: 1")
