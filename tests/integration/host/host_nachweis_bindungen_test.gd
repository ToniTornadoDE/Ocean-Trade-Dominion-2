## Host-Bindungen des Kerns und des Nachweises nach dem Produktionsstart: `kontroll_grenzen_setzen` (ADR-0006,
## `zwischenstand_max` und `kontroll_versuche_max`) und die Quelle von `fenster_max_s` des Nachweises.
extends GdUnitTestSuite

const HOST_SZENE: String = "res://src/host/host.tscn"
const SCHEIBEN: String = "res://tests/fixtures/host/scheiben_werte.json"
const ZWISCHENSTAND_ANDERS: int = 3

var _max_fps_vorher: int = 0
var _uhr_us: int = 0
var _nachweis: Nachweis = null
var _anpassen: Callable = Callable()


func before_test() -> void:
	_max_fps_vorher = Engine.max_fps
	_uhr_us = 0
	_nachweis = Nachweis.new()
	_anpassen = Callable()


func after_test() -> void:
	Engine.max_fps = _max_fps_vorher


func _start() -> Host.Ergebnis:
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
		e.adapter_fabrik = func() -> SpeicherAdapter: return FakeAdapter.ohne_datenbank()
		e.nachweis = _nachweis
		if _anpassen.is_valid():
			_anpassen.call(e)
	add_child(host)
	return auto_free(host).start_ergebnis()


func _klasse_b_datei() -> Dictionary:
	var wurzel: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(HostKlasseB.PFAD))
	return wurzel["klasse_b"]


func _wert(name: String) -> int:
	return Ganzzahl.lesen(_klasse_b_datei()[name]).wert


func test_kontrollgrenzen_stammen_aus_den_regeldaten_der_datei() -> void:
	var e: Host.Ergebnis = _start()

	assert_str(String(e.fehler)).is_empty()
	assert_int(e.kern.kontroll_verwaltung().zwischenstand_max).is_equal(_wert("zwischenstand_max"))
	assert_int(e.kern.kontroll_verwaltung().zwischenstand_max).is_greater(1)
	assert_int(e.kern.kontroll_verwaltung().kontroll_versuche_max).is_equal(_wert("kontroll_versuche_max"))


func test_kontrollgrenzen_folgen_einem_geaenderten_wert_der_datei() -> void:
	_anpassen = func(e: Host.Eingaben) -> void:
		e.kern_klasse_b_roh = e.kern_klasse_b_roh.replace("\"zwischenstand_max\": \"2\"",
				"\"zwischenstand_max\": \"%d\"" % ZWISCHENSTAND_ANDERS)
	var e: Host.Ergebnis = _start()

	assert_int(e.kern.kontroll_verwaltung().zwischenstand_max).is_equal(ZWISCHENSTAND_ANDERS)


func test_nachweis_erhaelt_fenster_max_aus_klasse_b() -> void:
	var e: Host.Ergebnis = _start()
	assert_bool(e.nachweis_angemeldet).is_true()

	_nachweis.zwischenstand_angelegt(100, 1, null)
	var k: Kommando = Kommando.new()
	k.art = &"takt_setzen"
	k.besitzer = KommandoDienst.BESITZER_SPIELER
	k.eingriff_id = 1
	k.nutzdaten = {"linie": 1, "stufe": 0}
	_nachweis.kommando_angenommen(k, 1, 100, Wirkung.new(), null)

	assert_object(_nachweis.fenster_zu(100)).is_not_null()
	assert_int(_nachweis.fenster_zu(100).max_s).is_equal(_wert("fenster_max_s"))


# ADR-0015 Regel 3 (Nachtrag 2026-12-23): Die Höchstzahl der Versuchsmarken folgt den Regeldaten, nicht einer festen Zahl.
func test_hoechstzahl_der_versuchsmarken_folgt_klasse_b() -> void:
	var l: HostKlasseB.Lesung = HostKlasseB.Lesung.new()
	l.block = {"eingriffe_nachweis_max": "4", "investitionen_nachweis_max": "1"}
	var spielstand: Spielstand = Spielstand.new()
	HostKlasseB.verlaeufe_je_fenster_anwenden(spielstand, l)
	assert_int(spielstand.get(&"_verlaeufe_je_fenster")).is_equal(6)
	# Ein fehlender Wert lässt den Vorschlagswert der Ladepipeline stehen.
	l.block = {"eingriffe_nachweis_max": "9"}
	HostKlasseB.verlaeufe_je_fenster_anwenden(spielstand, l)
	assert_int(spielstand.get(&"_verlaeufe_je_fenster")).is_equal(6)
	# Dasselbe mit der echten Datei.
	var echt: HostKlasseB.Lesung = HostKlasseB.Lesung.new()
	echt.block = _klasse_b_datei()
	HostKlasseB.verlaeufe_je_fenster_anwenden(spielstand, echt)
	assert_int(spielstand.get(&"_verlaeufe_je_fenster")).is_equal(
			_wert("eingriffe_nachweis_max") + _wert("investitionen_nachweis_max") + 1)
