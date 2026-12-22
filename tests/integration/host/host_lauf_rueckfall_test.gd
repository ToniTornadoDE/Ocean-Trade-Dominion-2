## Zeitraffer Regel 10, AC-12 im echten Host: Fällt der Kern während des Laufs von Live nach Nachholen, geht der
## Zeitraffer am Ziel von selbst nach Aufholen und meldet sich als Abnehmer ab. Sonst hält die Rechengrenze `t_lauf` den
## Kern für immer in Nachholen, und jedes Kommando scheitert mit `nicht_live`.
extends GdUnitTestSuite

const HOST_SZENE: String = "res://src/host/host.tscn"
const SCHEIBEN: String = "res://tests/fixtures/host/scheiben_werte.json"
const UHR_START_S: int = 1_700_000_000
const VERZUG_MS: int = 1000
const MAX_SCHRITTE: int = 60
## Abwesenheit mit Lauf.
const ABWESEND_S: int = 3000
## Uhrsprung über `live_rueckstand_max_s` (5 s).
const SPRUNG_S: int = 6
## Bildschritte der Lauf-Uhr: grob bis kurz vor das Ziel, dann 1 ms (rund 1 s Spielzeit), damit der Kern das Ziel sicher
## vor `t_lauf` erreicht.
const SCHRITT_GROB_MS: int = 16
const SCHRITT_FEIN_MS: int = 1
const FEIN_AB_S: int = 120
const LAUF_BILDER_MAX: int = 600
const _Z := ZeitrafferZustand.Zustand

var _adapter: FakeAdapter = null
var _uhr_s: int = UHR_START_S
var _uhr_us: int = 0
var _lauf_uhr_ms: int = 0
var _max_fps_vorher: int = 0


func before_test() -> void:
	_max_fps_vorher = Engine.max_fps
	_adapter = FakeAdapter.new()
	_adapter.ist_app = true
	_uhr_s = UHR_START_S
	_uhr_us = 0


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
		e.sichtbar_uhr_ms = func() -> int: return 0
		e.tag_quelle = func(name: StringName) -> bool: return name == Host.TAG_WEB
		e.scheiben_werte = HostScheiben.Werte.aus_text(FileAccess.get_file_as_string(SCHEIBEN))
		e.fehler_senke = func(_art: StringName) -> void: pass
		e.max_fps_schnittstelle = HostTakt.MaxFps.new()
		e.adapter_fabrik = func() -> SpeicherAdapter: return _adapter
		(e.einstieg_quelle as EinstiegFortschritt).teil1_setzen(true)
	add_child(host)
	return auto_free(host)


func _bild() -> void:
	_adapter.vorruecken(VERZUG_MS)
	await get_tree().process_frame


func _zustand(host: Host) -> ZeitrafferZustand.Zustand:
	return host.start_ergebnis().zeitraffer_anschluss._zustand.zustand()


# Gründet, wartet auf Live, versteckt den Tab (sichert) und schließt.
func _gruenden_und_schliessen() -> void:
	var host: Host = _hauptszene()
	host.start_ergebnis().einstieg.gruendung_blatt_abgeglitten()
	_adapter.standard_plan = FakeAdapter.Fehlerplan.neu(FakeAdapter.Modus.NORMAL, VERZUG_MS)
	assert_bool(host.gruendung_bestaetigen("Nordsee Linie", &"blau", 3)).is_true()
	for _i: int in MAX_SCHRITTE:
		await _bild()
		if host.start_ergebnis().kern.zustand() == KernZustand.LIVE:
			break
	assert_str(String(host.start_ergebnis().kern.zustand())).is_equal("live")
	host.start_ergebnis().kern.sichtbarkeit_setzen(false)
	for _i: int in MAX_SCHRITTE:
		_adapter.vorruecken(VERZUG_MS)
	remove_child(host)
	host.free()
	await get_tree().process_frame


# Lädt nach [constant ABWESEND_S], bis der Lauf begonnen hat.
func _zurueck_im_lauf() -> Host:
	await _gruenden_und_schliessen()
	_uhr_s += ABWESEND_S
	var host: Host = _hauptszene()
	for _i: int in MAX_SCHRITTE:
		await _bild()
		if _zustand(host) != _Z.RUHE:
			break
	assert_int(_zustand(host)).is_equal(_Z.LAUF)
	_lauf_uhr_ms = Time.get_ticks_msec()
	_lauf_uhr(host)._uhr = func() -> int: return _lauf_uhr_ms
	return host


func _lauf_uhr(host: Host) -> LaufUhr:
	return host.start_ergebnis().zeitraffer_anschluss._lauf_uhr


# Bilder mit fester Lauf-Uhr, bis [param bedingung] gilt (höchstens [constant LAUF_BILDER_MAX]).
func _bis(host: Host, bedingung: Callable) -> void:
	for _i: int in LAUF_BILDER_MAX:
		if bedingung.call():
			return
		var rest_s: int = UHR_START_S + ABWESEND_S - _lauf_uhr(host).t_lauf()
		_lauf_uhr_ms += SCHRITT_GROB_MS if rest_s > FEIN_AB_S else SCHRITT_FEIN_MS
		await _bild()


# Lauf bis zum Verlassen, danach bis der Kern Live ist und die Karte einsetzt.
func _erwarte_ende_ueber_aufholen(host: Host) -> void:
	var kern: Kern = host.start_ergebnis().kern
	var folge: Array[int] = []
	host.start_ergebnis().zeitraffer_anschluss._zustand.zustand_geaendert.connect(
			func(_alt: ZeitrafferZustand.Zustand, neu: ZeitrafferZustand.Zustand) -> void: folge.append(neu))
	await _bis(host, func() -> bool: return folge.has(_Z.EINSETZEN))
	assert_array(folge.slice(0, 2)).is_equal([_Z.AUFHOLEN, _Z.EINSETZEN])
	assert_bool(kern.ereignisstrom().abonniert()).is_false()
	assert_str(String(kern.zustand())).is_equal("live")
	assert_int(kern.spielzeit_s()).is_equal(_uhr_s)
	var k: Kommando = Kommando.new()
	k.art = Engpass.ART_GRUNDSATZ_SETZEN
	k.besitzer = KommandoDienst.BESITZER_SPIELER
	k.nutzdaten[Engpass.NUTZ_FACH] = "am_kai"
	k.nutzdaten[Engpass.NUTZ_WAHL] = "dichter_takt"
	var antwort: PruefErgebnis = kern.kommando_dienst().kommando_senden(k)
	assert_str(String(antwort.grund)).is_not_equal("nicht_live")
	assert_bool(antwort.angenommen or antwort.offen).is_true()


func test_host_uhrsprung_direkt_nach_dem_laden_lauf_endet_ueber_aufholen() -> void:
	# Arrange
	var host: Host = await _zurueck_im_lauf()
	# Act
	_uhr_s += SPRUNG_S
	# Assert
	await _erwarte_ende_ueber_aufholen(host)


func test_host_rueckfall_aus_live_im_lauf_lauf_endet_ueber_aufholen() -> void:
	# Arrange: Der Kern erreicht im Lauf Live, bevor die Uhr springt.
	var host: Host = await _zurueck_im_lauf()
	var kern: Kern = host.start_ergebnis().kern
	await _bis(host, func() -> bool: return kern.zustand() == KernZustand.LIVE or _zustand(host) != _Z.LAUF)
	assert_str(String(kern.zustand())).is_equal("live")
	assert_int(_zustand(host)).is_equal(_Z.LAUF)
	# Act
	_uhr_s += SPRUNG_S
	await _bild()
	assert_str(String(kern.zustand())).is_equal("nachholen")
	# Assert
	await _erwarte_ende_ueber_aufholen(host)
