## Der Produktstart gibt dem Kern `ereignisse_je_sekunde_max` aus den ausgelieferten Regeldaten (Klasse A, GDD
## simulationskern Tuning Knobs und Edge Case „Höchstzahl an Ereignissen je Spielsekunde“, AC-06; ADR-0004 Abschnitt 1).
## Befund vom 2026-12-22: Der Setter wurde nie gerufen, der Kern ließ je Spielsekunde nur ein Ereignis laufen, schob die
## übrigen in die nächste Sekunde und zählte je Verschiebung einen Fehler.
extends GdUnitTestSuite

const HOST_SZENE: String = "res://src/host/host.tscn"
const SCHEIBEN: String = "res://tests/fixtures/host/scheiben_werte.json"
const UHR_START_S: int = 1_700_000_000
const VERZUG_MS: int = 1000
const MAX_SCHRITTE: int = 60
const MAX_BILDER: int = 5000
const TAG_S: int = 86_400
const SEED_BYTES: PackedByteArray = [1, 2, 3, 4]
const REGELDATEN: String = "res://assets/data/regeldaten/regeldaten.json"
const WERT: String = "ereignisse_je_sekunde_max"
const VERSION: String = "regeldaten_version"

var _adapter: FakeAdapter = null
var _uhr_s: int = UHR_START_S
var _uhr_us: int = 0
var _regeldaten_roh: String = ""
var _grenze_von_hand: int = 0
var _max_fps_vorher: int = 0


func before_test() -> void:
	_max_fps_vorher = Engine.max_fps
	_adapter = FakeAdapter.new()
	_adapter.ist_app = true
	_uhr_s = UHR_START_S
	_uhr_us = 0
	_regeldaten_roh = ""
	_grenze_von_hand = 0


func after_test() -> void:
	Engine.max_fps = _max_fps_vorher


func _hauptszene() -> Host:
	var host: Host = load(HOST_SZENE).instantiate()
	host.eingaben_anpassen = func(e: Host.Eingaben) -> void:
		e.uhr_quelle = func() -> float: return _uhr_s
		e.zufall_quelle = func() -> PackedByteArray: return SEED_BYTES
		e.scheiben_zeit = func() -> int:
			_uhr_us += 1000
			return _uhr_us
		e.scheibe_uhr = e.scheiben_zeit
		e.sichtbar_uhr_ms = func() -> int: return 0
		e.tag_quelle = func(_name: StringName) -> bool: return false
		e.scheiben_werte = HostScheiben.Werte.aus_text(FileAccess.get_file_as_string(SCHEIBEN))
		e.fehler_senke = func(_art: StringName) -> void: pass
		e.max_fps_schnittstelle = HostTakt.MaxFps.new()
		e.adapter_fabrik = func() -> SpeicherAdapter: return _adapter
		(e.einstieg_quelle as EinstiegFortschritt).teil1_setzen(true)
		if _regeldaten_roh != "":
			e.regeldaten_roh = _regeldaten_roh
	add_child(host)
	if _grenze_von_hand > 0:
		host.start_ergebnis().kern.ereignisse_je_sekunde_setzen(_grenze_von_hand)
	return auto_free(host)


func _bild() -> void:
	_adapter.vorruecken(VERZUG_MS)
	await get_tree().process_frame


func _gegruendet() -> Host:
	var host: Host = _hauptszene()
	host.start_ergebnis().einstieg.gruendung_blatt_abgeglitten()
	_adapter.standard_plan = FakeAdapter.Fehlerplan.neu(FakeAdapter.Modus.NORMAL, VERZUG_MS)
	assert_bool(host.gruendung_bestaetigen("Nordsee Linie", &"blau", 3)).is_true()
	await _bis_live(host)
	for _i: int in 4:
		await _bild()
	return host


func _bis_live(host: Host) -> void:
	for _i: int in MAX_SCHRITTE:
		await _bild()
		if host.start_ergebnis().kern.zustand() == KernZustand.LIVE:
			break
	assert_str(String(host.start_ergebnis().kern.zustand())).is_equal("live")


# Stellt die Uhr und rechnet, bis die Spielzeit sie erreicht hat und nichts mehr offen ist.
func _uhr_auf(kern: Kern, uhr_s: int) -> void:
	_uhr_s = uhr_s
	for _i: int in MAX_BILDER:
		kern.bild()
		if kern.zustand() == KernZustand.LIVE and kern.spielzeit_s() == _uhr_s and not kern.arbeit_offen():
			break
	assert_int(kern.spielzeit_s()).is_equal(_uhr_s)


# Einträge der Warteschlange mit Zeit [param zeit_s].
func _anzahl_um(kern: Kern, zeit_s: int) -> int:
	return kern.warteschlange().eintraege_kopieren().filter(func(e: Ereignis) -> bool: return e.zeit == zeit_s).size()


# Die früheste Sekunde mit mindestens zwei geplanten Ereignissen; -1, wenn es keine gibt.
func _volle_sekunde(kern: Kern) -> int:
	var je: Dictionary = {}
	var frueheste: int = -1
	for e: Ereignis in kern.warteschlange().eintraege_kopieren():
		je[e.zeit] = (je.get(e.zeit, 0) as int) + 1
		if je[e.zeit] == 2 and (frueheste < 0 or e.zeit < frueheste):
			frueheste = e.zeit
	return frueheste


func _buendel() -> Dictionary:
	return JSON.parse_string(FileAccess.get_file_as_string(REGELDATEN)) as Dictionary


func test_mehrere_faellige_ereignisse_einer_sekunde_laufen_alle_in_dieser_sekunde() -> void:
	# Arrange: bis eine Sekunde vor die erste Sekunde mit mindestens zwei Ereignissen.
	var kern: Kern = (await _gegruendet()).start_ergebnis().kern
	var voll_s: int = _volle_sekunde(kern)
	assert_int(voll_s).is_greater(_uhr_s)
	_uhr_auf(kern, voll_s - 1)
	assert_int(_anzahl_um(kern, voll_s)).is_greater_equal(2)

	# Act
	_uhr_auf(kern, voll_s)

	# Assert: nichts wanderte in die nächste Sekunde.
	assert_int(_anzahl_um(kern, voll_s)).is_equal(0)
	assert_int(_anzahl_um(kern, voll_s + 1)).is_equal(0)
	assert_int(kern.fehler_wert()).is_equal(0)


func test_ein_nachgeholter_tag_verschiebt_kein_ereignis() -> void:
	var kern: Kern = (await _gegruendet()).start_ergebnis().kern

	_uhr_auf(kern, UHR_START_S + TAG_S)

	assert_int(kern.fehler_wert()).is_equal(0)


func test_ohne_den_wert_scheitert_der_start_mit_grund() -> void:
	# Arrange: das ausgelieferte Bündel ohne den Abschnitt `kern`.
	var buendel: Dictionary = _buendel()
	buendel.erase("kern")
	_regeldaten_roh = JSON.stringify(buendel)

	# Act
	var e: Host.Ergebnis = _hauptszene().start_ergebnis()

	# Assert
	assert_str(String(e.fehler)).is_equal("kern_regeldaten")
	assert_str(e.fehler_grund).contains(WERT)
	assert_array(e.kern.module_in_ordnung()).is_empty()


# Ein Spielstand der vorigen Regeldaten-Version lädt über den Weg „andere Regeldaten“ (Kern Edge Cases). Der Altlauf
# rechnet wie vor dem Fix mit einem Ereignis je Spielsekunde: Sein Stand trägt aufgeschobene Ereignisse und E über 0.
func test_spielstand_der_vorigen_regeldaten_version_laedt_und_rechnet_weiter() -> void:
	# Arrange: gegründet unter der vorigen Version und gesichert.
	var buendel: Dictionary = _buendel()
	var version: int = (buendel[VERSION] as String).to_int()
	buendel[VERSION] = str(version - 1)
	_regeldaten_roh = JSON.stringify(buendel)
	_grenze_von_hand = 1
	var alt: Host = await _gegruendet()
	assert_int(alt.start_ergebnis().befund.regeln.version()).is_equal(version - 1)
	_uhr_auf(alt.start_ergebnis().kern, UHR_START_S + TAG_S / 2)
	alt.start_ergebnis().kern.sichtbarkeit_setzen(false)
	for _i: int in MAX_SCHRITTE:
		await _bild()
	var kasse: int = _kasse(alt)
	var fehler_alt: int = alt.start_ergebnis().kern.fehler_wert()
	assert_int(fehler_alt).is_greater(0)
	remove_child(alt)
	alt.free()
	await get_tree().process_frame

	# Act: die ausgelieferten Regeldaten.
	_regeldaten_roh = ""
	_grenze_von_hand = 0
	var neu: Host = _hauptszene()
	await _bis_live(neu)
	var kern: Kern = neu.start_ergebnis().kern

	# Assert
	assert_str(String(kern.lade_grund())).is_empty()
	assert_int(neu.start_ergebnis().befund.regeln.version()).is_equal(version)
	assert_int(kern.spielzeit_s()).is_equal(_uhr_s)
	assert_int(_kasse(neu)).is_equal(kasse)
	assert_int(kern.fehler_wert()).is_equal(fehler_alt)
	_uhr_auf(kern, _uhr_s + TAG_S)
	assert_int(kern.fehler_wert()).is_equal(fehler_alt)


func _kasse(host: Host) -> int:
	for modul: Fachsystem in host.start_ergebnis().kern.module_in_ordnung():
		if modul is Wirtschaft:
			return (modul as Wirtschaft).lesesicht_aufbauen(KommandoDienst.BESITZER_SPIELER).kasse
	return -1
