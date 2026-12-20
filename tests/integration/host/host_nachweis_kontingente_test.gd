## Nachweis Story 006: Nach dem Produktionsstart zählt der Nachweis die Plätze mit den Grenzen aus Klasse B des Kerns
## (nicht mit den Vorgaben 3 und 2) und kennt die Taktstufen der Liniennetz-Regeldaten.
extends GdUnitTestSuite

const HOST_SZENE: String = "res://src/host/host.tscn"
const SCHEIBEN: String = "res://tests/fixtures/host/scheiben_werte.json"
const EINGRIFFE_KLASSE_B: int = 2
const INVESTITIONEN_KLASSE_B: int = 1

var _max_fps_vorher: int = 0
var _uhr_us: int = 0
var _nachweis: Nachweis = null


func before_test() -> void:
	_max_fps_vorher = Engine.max_fps
	_uhr_us = 0
	_nachweis = Nachweis.new()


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
		# Klasse B mit Grenzen, die von den Vorgaben abweichen.
		e.kern_klasse_b_roh = e.kern_klasse_b_roh \
				.replace("\"eingriffe_nachweis_max\": \"3\"", "\"eingriffe_nachweis_max\": \"%d\"" % EINGRIFFE_KLASSE_B) \
				.replace("\"investitionen_nachweis_max\": \"2\"", "\"investitionen_nachweis_max\": \"%d\"" % INVESTITIONEN_KLASSE_B)
	add_child(host)
	return auto_free(host).start_ergebnis()


func _melden(art: StringName, id: int, nutz: Dictionary = {}) -> NachweisEintrag:
	var k: Kommando = Kommando.new()
	k.art = art
	k.besitzer = KommandoDienst.BESITZER_SPIELER
	k.eingriff_id = id
	k.nutzdaten = nutz
	_nachweis.kommando_angenommen(k, id, 100, Wirkung.new(), null)
	return _nachweis.eintrag_finden(id)


func test_nachweis_nutzt_die_kontingente_aus_klasse_b_des_kerns() -> void:
	var e: Host.Ergebnis = _start()
	assert_str(String(e.fehler)).is_empty()
	assert_bool(e.nachweis_angemeldet).is_true()
	assert_int(e.kern.kontroll_planer().eingriffe_nachweis_max).is_equal(EINGRIFFE_KLASSE_B)
	assert_int(e.kern.kontroll_planer().investitionen_nachweis_max).is_equal(INVESTITIONEN_KLASSE_B)
	_nachweis.zwischenstand_angelegt(100, 0, null)
	var plaetze: Array[bool] = []
	for id: int in range(1, 4):
		plaetze.append(_melden(&"takt_setzen", id, {"linie": 1, "stufe": 0}).platz)
	plaetze.append(_melden(&"kai_kaufen", 4, {}).platz)
	plaetze.append(_melden(&"linie_kaufen", 5, {}).platz)
	# Mit den Vorgaben 3 und 2 hätte der dritte Eingriff und der Kauf 5 einen Platz.
	assert_array(plaetze).is_equal([true, true, false, true, false])


func test_neuer_wert_von_takt_setzen_ist_nicht_null() -> void:
	var e: Host.Ergebnis = _start()
	assert_str(String(e.fehler)).is_empty()
	var stufen: Array[int] = e.befund.liniennetz_regeldaten.takt_stufen_s()
	assert_bool(stufen.is_empty()).is_false()
	_nachweis.zwischenstand_angelegt(100, 0, null)
	var eintrag: NachweisEintrag = _melden(&"takt_setzen", 1, {"linie": 1, "stufe": 0})
	assert_int(eintrag.neuer_wert).is_equal(stufen[0])
	assert_int(eintrag.neuer_wert).is_not_equal(0)
	var grundsatz: NachweisEintrag = _melden(&"grundsatz_setzen", 2, {"fach": "bei_stau", "wahl": "kurz_laden"})
	assert_int(grundsatz.ziel).is_equal(2)
	assert_int(grundsatz.neuer_wert).is_equal(1)
