## Der echte Host setzt beim Start die Tabellen des Ereignisstroms und des Rings der Logbuch-Zusammenfassungen aus den
## Produktions-Regeldaten (ADR-0005 §4 und §5, ADR-0007 §3): Ereignisart (Name) auf ID aus `ereignisse.ereignisarten`,
## Kommandoart (Name) auf Nummer aus `ereignisse.kommandoarten`. Ohne diesen Aufruf bleiben Strom und Ring im Spiel
## leer, und Zeitraffer und Logbuch zeigen nichts. Der Test ersetzt nur Uhr, Speicher, Scheibenwerte und Tags über
## [member Host.eingaben_anpassen]; Kern, Systeme und Regeldaten sind echt (Aufbau wie `einstieg_produktionsstart_test.gd`).
extends GdUnitTestSuite

const HOST_SZENE: String = "res://src/host/host.tscn"
const SCHEIBEN: String = "res://tests/fixtures/host/scheiben_werte.json"
const REGELDATEN: String = "res://assets/data/regeldaten/regeldaten.json"
const UHR_START_S: int = 1_700_000_000

var _max_fps_vorher: int = 0
var _uhr_us: int = 0


func before_test() -> void:
	_max_fps_vorher = Engine.max_fps
	_uhr_us = 0


func after_test() -> void:
	Engine.max_fps = _max_fps_vorher


## Haken des Tests: Fake-Uhr, Fake-Speicher, Scheibenwerte der Fixture, Tags ohne `web`; der Kern ist der echte.
func _anpassen(e: Host.Eingaben) -> void:
	e.uhr_quelle = func() -> float: return UHR_START_S
	e.scheiben_zeit = func() -> int:
		_uhr_us += 1000
		return _uhr_us
	e.scheibe_uhr = func() -> int:
		_uhr_us += 1000
		return _uhr_us
	e.tag_quelle = func(_name: StringName) -> bool: return false
	e.scheiben_werte = HostScheiben.Werte.aus_text(FileAccess.get_file_as_string(SCHEIBEN))
	e.speicher = FakeSpeicher.new()
	e.fehler_senke = func(_art: StringName) -> void: pass
	e.max_fps_schnittstelle = HostTakt.MaxFps.new()


func _hauptszene() -> Host:
	var host: Host = load(HOST_SZENE).instantiate()
	host.eingaben_anpassen = _anpassen
	add_child(host)
	return auto_free(host)


## Liest eine Liste `[{name, <feld>}]` des Abschnitts `ereignisse` der Produktionsdatei als Name auf Zahl.
func _tabelle_aus_datei(liste: String, feld: String) -> Dictionary:
	var daten: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(REGELDATEN)) as Dictionary
	var ergebnis: Dictionary = {}
	for roh: Variant in (daten["ereignisse"] as Dictionary).get(liste, []) as Array:
		var eintrag: Dictionary = roh as Dictionary
		ergebnis[StringName(str(eintrag["name"]))] = Ganzzahl.lesen(eintrag[feld]).wert
	return ergebnis


func test_host_setzt_die_tabellen_von_strom_und_ring_aus_den_regeldaten() -> void:
	var erwartet_arten: Dictionary = _tabelle_aus_datei("ereignisarten", "id")
	var erwartet_kommandos: Dictionary = _tabelle_aus_datei("kommandoarten", "nummer")
	assert_bool(erwartet_arten.is_empty()).is_false()
	assert_int(erwartet_kommandos.size()).is_equal(10)
	assert_int(erwartet_kommandos.get(&"takt_setzen", -1) as int).is_equal(1)
	assert_int(erwartet_kommandos.get(&"region_erschliessen", -1) as int).is_equal(43)
	var host: Host = _hauptszene()
	var erg: Host.Ergebnis = host.start_ergebnis()
	assert_object(erg).is_not_null()
	assert_str(String(erg.fehler)).is_empty()
	assert_dict(erg.kern._ereignisart_ids).is_equal(erwartet_arten)
	assert_dict(erg.kern._kommandoart_nummern).is_equal(erwartet_kommandos)
	var ring: LogbuchZusammenfassungen = erg.kern.logbuch_zusammenfassungen()
	assert_dict(ring._ereignisart_ids).is_equal(erwartet_arten)
	assert_dict(ring._kommandoart_nummern).is_equal(erwartet_kommandos)
	if erg.kern._strom != null:
		assert_dict(erg.kern._strom._ereignisart_ids).is_equal(erwartet_arten)
		assert_dict(erg.kern._strom._kommandoart_nummern).is_equal(erwartet_kommandos)
	# ADR-0005 §4: Jede Kommandoart der echten Systeme steht in der Tabelle (sonst wäre der Start gescheitert).
	var systeme: Array[Fachsystem] = []
	systeme.assign(erg.kern.module_in_ordnung())
	assert_array(HostStart.fehlende_kommandoarten(systeme, erg.befund.regeln.kommandoart_nummern())).is_empty()
