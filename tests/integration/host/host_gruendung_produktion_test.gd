## Einstieg Story 006 (Zusatz, für einstieg/005 AC-2): Der Produktionshost verdrahtet [SpielstandGruendung] und den
## [Einstieg] selbst. Nichts davon trägt der Test von Hand: Hauptszene, Fake-Adapter ohne Datenbank (L10), dann
## `Host.gruendung_bestaetigen`. Erwartet: Gründung endet ohne Schreibaufruf, der Kern ist Live, der Einstieg steht
## auf "Ohne Speicher" und der Kern lehnt Spielerkommandos mit `nicht_gesichert` ab.
extends GdUnitTestSuite

const HOST_SZENE: String = "res://src/host/host.tscn"
const SCHEIBEN: String = "res://tests/fixtures/host/scheiben_werte.json"

var _adapter: FakeAdapter = null
var _uhr_us: int = 0
var _max_fps_vorher: int = 0


func before_test() -> void:
	_max_fps_vorher = Engine.max_fps
	_adapter = FakeAdapter.ohne_datenbank()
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
	add_child(host)
	return auto_free(host)


func _gruenden(host: Host) -> void:
	assert_bool(host.gruendung_bestaetigen("Nordsee Linie", &"blau", 3)).is_true()
	for _i: int in 60:
		if host.start_ergebnis().kern.zustand() == KernZustand.LIVE:
			return
		await get_tree().process_frame


func test_l10_geht_ueber_den_produktionsweg_an_den_einstieg() -> void:
	var host: Host = _hauptszene()
	var e: Host.Ergebnis = host.start_ergebnis()
	assert_str(String(e.fehler)).is_empty()
	assert_object(e.einstieg).is_not_null()
	assert_bool(e.einstieg.ist_verteilt()).is_true()
	assert_str(String(e.einstieg.wahl().code)).is_equal("L10")
	assert_int(e.einstieg.bildschirm()).is_equal(Verteilung.Bildschirm.SHEET_SPEICHERN_NICHT_MOEGLICH)


func test_gruendung_ohne_speicher_fuehrt_den_kern_nach_live_und_den_einstieg_nach_ohne_speicher() -> void:
	var host: Host = _hauptszene()
	var e: Host.Ergebnis = host.start_ergebnis()
	e.einstieg.sheet_schliessen()
	await _gruenden(host)
	assert_str(String(e.kern.zustand())).is_equal("live")
	# Das echte Blatt gleitet erst ab (identitaet/010); der Einstieg wechselt danach.
	for _i: int in 200:
		if e.einstieg.bildschirm() == Verteilung.Bildschirm.KARTE:
			break
		await get_tree().process_frame
	assert_str(String(e.einstieg.zustand())).is_equal("ohne_speicher")
	assert_int(e.einstieg.bildschirm()).is_equal(Verteilung.Bildschirm.KARTE)
	assert_int(_adapter.schreibvorgaenge()).is_equal(0)


func test_spielerkommando_ohne_speicher_wird_mit_nicht_gesichert_abgelehnt() -> void:
	var host: Host = _hauptszene()
	var e: Host.Ergebnis = host.start_ergebnis()
	e.einstieg.sheet_schliessen()
	await _gruenden(host)
	var k: Kommando = Kommando.new()
	k.art = Engpass.ART_GRUNDSATZ_SETZEN
	k.besitzer = KommandoDienst.BESITZER_SPIELER
	k.nutzdaten[Engpass.NUTZ_FACH] = "am_kai"
	k.nutzdaten[Engpass.NUTZ_WAHL] = "dichter_takt"
	var antwort: PruefErgebnis = e.kern.kommando_dienst().kommando_senden(k)
	assert_bool(antwort.angenommen).is_false()
	assert_str(String(antwort.grund)).is_equal("nicht_gesichert")
	assert_int(_adapter.schreibvorgaenge()).is_equal(0)
