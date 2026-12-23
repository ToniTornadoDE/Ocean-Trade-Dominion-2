## Live am echten Host: Die Spielzeit folgt der Uhr je Iteration (GDD simulationskern Zustandstabelle „Live“, Regeln 1 bis 3,
## AC-24; ADR-0003 §2 und §5). Befund der EO-Session vom 2026-12-22: [method Kern.bild] las die Uhr nie, die Spielzeit
## stand nach dem Erreichen von Live still. Der Test fährt die Hauptszene mit Fake-Uhr und ohne ein einziges Kommando;
## er ruft `Kern.zeit_pruefen` nie selbst, denn das verdeckte den Fehler. Die Uhr der sichtbaren Zeit ist ebenfalls ein
## Fake, damit keine Lücke nach ADR-0003 §6 den Kern über Pausiert und Nachholen nachzieht.
extends GdUnitTestSuite

const HOST_SZENE: String = "res://src/host/host.tscn"
const SCHEIBEN: String = "res://tests/fixtures/host/scheiben_werte.json"
const UHR_START_S: int = 1_700_000_000
const BILD_MS: int = 16
const MAX_GRUENDUNG_FRAMES: int = 60
const LIVE_SEKUNDEN: int = 30
## Bilder je Sekunde im Taktungstest: das erste rechnet, die übrigen sind Leerlauf.
const BILDER_JE_SEKUNDE: int = 5
## Leerlauftakt des Taktungstests; der Startwert 0 der Datei wäre von „volle Rate“ nicht zu unterscheiden.
const LEERLAUF_FPS: int = 30
## Vorlauf in Sekunden vor dem nächsten geplanten Ereignis.
const VORLAUF_S: int = 3
## Größter Sprung der Uhr auf dem Weg dorthin; unter `lauf_min_s` (1800), sonst beginnt ein Lauf des Zeitraffers und der Kern
## wartet auf ihn.
const SPRUNG_S: int = 1000
## Abstand zweier Iterationen, der sicher über `luecke_ms` liegt.
const LUECKE_MS: int = 3_600_000

var _uhr_s: int = UHR_START_S
var _uhr_us: int = 0
var _sichtbar_ms: int = 0
var _max_fps: HostTakt.MaxFps = null
var _max_fps_vorher: int = 0


func before_test() -> void:
	_max_fps_vorher = Engine.max_fps
	_uhr_s = UHR_START_S
	_uhr_us = 0
	_sichtbar_ms = 0
	_max_fps = HostTakt.MaxFps.new()


func after_test() -> void:
	Engine.max_fps = _max_fps_vorher


func _hauptszene() -> Host:
	var host: Host = load(HOST_SZENE).instantiate()
	host.eingaben_anpassen = func(e: Host.Eingaben) -> void:
		e.uhr_quelle = func() -> float: return _uhr_s
		e.scheiben_zeit = func() -> int:
			_uhr_us += 1000
			return _uhr_us
		e.scheibe_uhr = e.scheiben_zeit
		e.sichtbar_uhr_ms = func() -> int:
			_sichtbar_ms += BILD_MS
			return _sichtbar_ms
		e.tag_quelle = func(_name: StringName) -> bool: return false
		e.scheiben_werte = HostScheiben.Werte.aus_text(FileAccess.get_file_as_string(SCHEIBEN))
		e.fehler_senke = func(_art: StringName) -> void: pass
		e.max_fps_schnittstelle = _max_fps
		e.host_werte_roh = _host_werte_mit_leerlauf(e.host_werte_roh)
		e.adapter_fabrik = func() -> SpeicherAdapter: return FakeAdapter.ohne_datenbank()
	add_child(host)
	return auto_free(host)


func _host_werte_mit_leerlauf(roh: String) -> String:
	return roh.replace("\"leerlauf_takt_fps\": \"0\"", "\"leerlauf_takt_fps\": \"%d\"" % LEERLAUF_FPS)


## Der Kern eines Hosts, der über den Produktweg gegründet hat und Live ist.
func _live_kern() -> Kern:
	var host: Host = _hauptszene()
	var kern: Kern = host.start_ergebnis().kern
	host.start_ergebnis().einstieg.sheet_schliessen()
	assert_bool(host.gruendung_bestaetigen("Nordsee Linie", &"blau", 3)).is_true()
	for _i: int in MAX_GRUENDUNG_FRAMES:
		if kern.zustand() == KernZustand.LIVE:
			break
		await get_tree().process_frame
	assert_str(String(kern.zustand())).is_equal(String(KernZustand.LIVE))
	return kern


func test_live_ohne_kommando_spielzeit_folgt_der_uhr_je_iteration() -> void:
	# Arrange
	var kern: Kern = await _live_kern()
	assert_int(kern.spielzeit_s()).is_equal(UHR_START_S)
	var spielzeiten: Array[int] = []
	var erwartet: Array[int] = []
	var zustaende: Dictionary = {}

	# Act: je Iteration eine Sekunde; niemand sendet ein Kommando oder prüft die Zeit von Hand.
	for i: int in LIVE_SEKUNDEN:
		_uhr_s += 1
		await get_tree().process_frame
		spielzeiten.append(kern.spielzeit_s())
		erwartet.append(UHR_START_S + i + 1)
		zustaende[String(kern.zustand())] = true

	# Assert: immer Live, nie über Nachholen.
	assert_array(spielzeiten).is_equal(erwartet)
	assert_array(zustaende.keys()).is_equal([String(KernZustand.LIVE)])
	assert_int(kern.fehler_wert()).is_equal(0)


func test_live_ohne_kommando_faelliges_ereignis_laeuft_in_seiner_sekunde() -> void:
	# Arrange: Die Einträge der Gründungssekunde laufen mit der ersten Sekunde; danach bis kurz vor das nächste
	# geplante Ereignis (diese Sprünge laufen über Nachholen).
	var kern: Kern = await _live_kern()
	_uhr_s += 1
	await get_tree().process_frame
	assert_int(kern.spielzeit_s()).is_equal(_uhr_s)
	var faellig_s: int = kern.warteschlange().vorschau().zeit
	while _uhr_s < faellig_s - VORLAUF_S:
		_uhr_s = mini(_uhr_s + SPRUNG_S, faellig_s - VORLAUF_S)
		for _i: int in MAX_GRUENDUNG_FRAMES:
			await get_tree().process_frame
			if kern.spielzeit_s() == _uhr_s and kern.zustand() == KernZustand.LIVE:
				break
	assert_int(kern.spielzeit_s()).is_equal(faellig_s - VORLAUF_S)
	assert_int(kern.warteschlange().vorschau().zeit).is_equal(faellig_s)

	# Act und Assert: davor läuft nichts, in der fälligen Sekunde das Ereignis.
	while _uhr_s < faellig_s:
		assert_int(kern.warteschlange().vorschau().zeit).is_equal(faellig_s)
		_uhr_s += 1
		await get_tree().process_frame
		assert_int(kern.spielzeit_s()).is_equal(_uhr_s)
		assert_str(String(kern.zustand())).is_equal(String(KernZustand.LIVE))
	assert_int(kern.ereignisse_letzte_scheibe()).is_greater(0)
	# Weitere Einträge derselben Sekunde dürfen in die nächsten Scheiben fallen; die Uhr steht dabei.
	for _i: int in MAX_GRUENDUNG_FRAMES:
		if not kern.arbeit_offen():
			break
		await get_tree().process_frame
	assert_int(kern.spielzeit_s()).is_equal(_uhr_s)
	assert_str(String(kern.zustand())).is_equal(String(KernZustand.LIVE))
	assert_int(kern.warteschlange().vorschau().zeit).is_greater(faellig_s)


func test_ruhiges_live_schaltet_nicht_auf_volle_bildrate() -> void:
	# Arrange
	var kern: Kern = await _live_kern()
	await get_tree().process_frame
	var offen: int = 0
	var volle_rate: int = 0

	# Act: mehrere Bilder je Sekunde; nach jedem Bild gilt der Takt, den der Host gesetzt hat.
	for _s: int in LIVE_SEKUNDEN:
		_uhr_s += 1
		for _b: int in BILDER_JE_SEKUNDE:
			await get_tree().process_frame
			offen += 1 if kern.arbeit_offen() else 0
			volle_rate += 1 if _max_fps.lesen() == 0 else 0

	# Assert: Der Rückstand einer Sekunde ist nach der Scheibe desselben Bildes gerechnet.
	assert_int(kern.spielzeit_s()).is_equal(_uhr_s)
	assert_int(offen).is_equal(0)
	assert_int(volle_rate).is_equal(0)


# Der Tab wird versteckt und in derselben Sekunde der Uhr wieder gezeigt: Es gibt nichts nachzuholen, der Kern ist nach
# einer Iteration wieder Live (GDD Zustandstabelle „auch sofort bei 0 Scheiben“, Edge Case „Abwesenheit 0“).
func test_verstecken_und_zeigen_in_derselben_sekunde_ist_nach_einer_iteration_live() -> void:
	# Arrange
	var kern: Kern = await _live_kern()
	var host: Host = _host()

	# Act
	host.sichtbarkeit_gewechselt(false)
	host.sichtbarkeit_gewechselt(true)
	await get_tree().process_frame

	# Assert
	await _live_folgt_der_uhr(kern)


# Die Lücken-Erkennung meldet Versteckt und Sichtbar in einem Zug; steht die Uhr dabei, gilt dasselbe.
func test_luecke_ohne_rueckstand_ist_in_derselben_iteration_live() -> void:
	# Arrange
	var kern: Kern = await _live_kern()
	await get_tree().process_frame
	var sichtbar_vorher_ms: int = _host().sichtbare_zeit_ms()

	# Act
	_sichtbar_ms += LUECKE_MS
	await get_tree().process_frame

	# Assert: Die Lücke hat gewirkt (sie zählt nicht als sichtbare Zeit), und der Kern ist Live.
	assert_int(_host().sichtbare_zeit_ms() - sichtbar_vorher_ms).is_less(LUECKE_MS)
	await _live_folgt_der_uhr(kern)


func _host() -> Host:
	return get_child(get_child_count() - 1) as Host


func _live_folgt_der_uhr(kern: Kern) -> void:
	assert_str(String(kern.zustand())).is_equal(String(KernZustand.LIVE))
	for _i: int in VORLAUF_S:
		_uhr_s += 1
		await get_tree().process_frame
		assert_int(kern.spielzeit_s()).is_equal(_uhr_s)
	assert_str(String(kern.zustand())).is_equal(String(KernZustand.LIVE))
