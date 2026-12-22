## Prüft die Übernahme nach der Gründung über den Produktweg des Hosts (einstieg/010; GDD Einstieg Regel 4, AC-4,
## ADR-0002 §16, ADR-0003 §2). Fake-Adapter mit 1 s Verzug je Transaktion (Fake-Zeit über `vorruecken`), Fake-Uhr des Hosts.
## Nach L2 (App) und dem Abgleiten des Blatts meldet der Einstieg erst nach der zweiten Platzbestätigung Teil 1 oder Ruhe;
## scheitert das Schreiben, steht das Sheet "Speichern nicht möglich", danach der Ladebildschirm mit Hinweisband.
extends GdUnitTestSuite

const HOST_SZENE: String = "res://src/host/host.tscn"
const SCHEIBEN: String = "res://tests/fixtures/host/scheiben_werte.json"
const UHR_START_S: int = 1_700_000_000
const SCHEIBEN_SCHRITT_US: int = 1000
const VERZUG_MS: int = 1000
const GRUENDUNG_NAME: String = "Nordsee Linie"
const GRUENDUNG_HEIMATHAFEN: int = 3
## Obergrenze der Schritte (je ein Fake-Sekundenschritt und zwei Frames) bis zum Ende der Gründung.
const MAX_SCHRITTE: int = 12

var _adapter: FakeAdapter = null
var _uhr_us: int = 0
var _teil1_fertig: bool = false
var _teil1_meldungen: int = 0
var _ruhe_meldungen: int = 0
var _max_fps_vorher: int = 0


func before_test() -> void:
	_max_fps_vorher = Engine.max_fps


func after_test() -> void:
	Engine.max_fps = _max_fps_vorher


## Baut die Hauptszene mit leerem Fake-Speicher in der App; [param teil1_fertig] steht im Eigenabschnitt des Einstiegs.
func _aufbauen(teil1_fertig: bool, app: bool = true) -> Host:
	_adapter = FakeAdapter.new()
	_adapter.ist_app = app
	_uhr_us = 0
	_teil1_meldungen = 0
	_ruhe_meldungen = 0
	var host: Host = load(HOST_SZENE).instantiate()
	host.eingaben_anpassen = func(e: Host.Eingaben) -> void:
		e.uhr_quelle = func() -> float: return UHR_START_S
		e.scheiben_zeit = func() -> int:
			_uhr_us += SCHEIBEN_SCHRITT_US
			return _uhr_us
		e.scheibe_uhr = e.scheiben_zeit
		e.tag_quelle = func(_name: StringName) -> bool: return false
		e.scheiben_werte = HostScheiben.Werte.aus_text(FileAccess.get_file_as_string(SCHEIBEN))
		e.fehler_senke = func(_art: StringName) -> void: pass
		e.max_fps_schnittstelle = HostTakt.MaxFps.new()
		e.adapter_fabrik = func() -> SpeicherAdapter: return _adapter
		(e.einstieg_quelle as EinstiegFortschritt).teil1_setzen(teil1_fertig)
	add_child(host)
	var einstieg: Einstieg = host.start_ergebnis().einstieg
	einstieg.teil1_beginnt.connect(func() -> void: _teil1_meldungen += 1)
	einstieg.ruhe_erreicht.connect(func() -> void: _ruhe_meldungen += 1)
	return auto_free(host)


## Bestätigt die Gründung und rückt die Fake-Zeit in 1-s-Schritten vor, bis [param ende] wahr ist. Liefert die Zahl der Schritte.
func _gruenden(host: Host, ende: Callable) -> int:
	var einstieg: Einstieg = host.start_ergebnis().einstieg
	assert_bool(einstieg.sheet_schliessen()).is_false()
	einstieg.gruendung_blatt_abgeglitten()
	_adapter.standard_plan = FakeAdapter.Fehlerplan.neu(FakeAdapter.Modus.NORMAL, VERZUG_MS)
	assert_bool(host.gruendung_bestaetigen(GRUENDUNG_NAME, &"blau", GRUENDUNG_HEIMATHAFEN)).is_true()
	await get_tree().process_frame
	for schritt: int in MAX_SCHRITTE:
		if ende.call():
			return schritt
		_adapter.vorruecken(VERZUG_MS)
		await get_tree().process_frame
		await get_tree().process_frame
	assert_bool(ende.call()).is_true()
	return MAX_SCHRITTE


# Der Start über den Host liefert L2 in der App; die App-Eigenschaft kommt nur vom Fake-Adapter (`ist_app`), über die
# Anzeigeart des Spielstands, ohne jede Quelle im Test.
func test_leerer_speicher_in_der_app_zeigt_das_gruendungsblatt() -> void:
	var host: Host = _aufbauen(false)
	var einstieg: Einstieg = host.start_ergebnis().einstieg
	assert_bool(einstieg.ist_programmfehler()).is_false()
	assert_str(String(einstieg.wahl().code)).is_equal("L2")
	assert_int(einstieg.bildschirm()).is_equal(Verteilung.Bildschirm.GRUENDUNGSBLATT)


# Tab (Fake-Adapter nicht als App): "leer" wird zur Anleitung (L3), nicht zum Programmfehler; Quelle ist der Produktweg.
func test_leerer_speicher_im_tab_zeigt_die_anleitung() -> void:
	var host: Host = _aufbauen(false, false)
	var einstieg: Einstieg = host.start_ergebnis().einstieg
	assert_bool(einstieg.ist_programmfehler()).is_false()
	assert_str(String(einstieg.wahl().code)).is_equal("L3")
	assert_int(einstieg.bildschirm()).is_equal(Verteilung.Bildschirm.ANLEITUNG)


# AC-1: Kein Beginn von Teil 1 vor der zweiten Bestätigung, danach genau einer.
func test_ac1_teil1_beginnt_erst_nach_der_zweiten_bestaetigung_und_genau_einmal() -> void:
	var host: Host = _aufbauen(false)
	var kern: Kern = host.start_ergebnis().kern
	var vorher: Array[int] = []
	var schritte: int = await _gruenden(host, func() -> bool:
		vorher.append(_teil1_meldungen)
		return _teil1_meldungen > 0)
	assert_int(schritte).is_greater(1)
	assert_array(vorher.slice(0, vorher.size() - 1)).is_equal(_nullen(vorher.size() - 1))
	assert_int(_teil1_meldungen).is_equal(1)
	assert_int(_ruhe_meldungen).is_equal(0)
	assert_str(String(kern.zustand())).is_equal("live")
	assert_str(String(host.start_ergebnis().einstieg.zustand())).is_equal("teil1")
	for _i: int in 3:
		await get_tree().process_frame
	assert_int(_teil1_meldungen).is_equal(1)


# AC-2: Mit teil1_fertig meldet der Einstieg Ruhe statt Teil 1.
func test_ac2_mit_teil1_fertig_meldet_der_einstieg_ruhe() -> void:
	var host: Host = _aufbauen(true)
	await _gruenden(host, func() -> bool: return _ruhe_meldungen > 0)
	assert_int(_ruhe_meldungen).is_equal(1)
	assert_int(_teil1_meldungen).is_equal(0)
	assert_str(String(host.start_ergebnis().einstieg.zustand())).is_equal("bereit")


# Reihenfolge: Live vor dem Abgleiten des Blatts übernimmt erst mit dem Abgleiten. Das Abgleiten löst der Host selbst aus
# (nach `welt_angelegt` `ok`, identitaet/010); der Test hält den Tween des Blatts an, damit Live sicher davor liegt, statt
# auf die Bildrate zu bauen.
func test_live_vor_dem_abgleiten_des_blatts_uebernimmt_erst_danach() -> void:
	var host: Host = _aufbauen(false)
	var blatt: Gruendungsblatt = host.start_ergebnis().gruendungsblatt
	assert_object(blatt).is_not_null()
	var teil1_beim_abgleiten: Array[int] = []
	blatt.abgeglitten.connect(func() -> void: teil1_beim_abgleiten.append(_teil1_meldungen))
	# Ohne Verarbeitung läuft der an das Blatt gebundene Tween nicht weiter.
	blatt.process_mode = Node.PROCESS_MODE_DISABLED
	_adapter.standard_plan = FakeAdapter.Fehlerplan.neu(FakeAdapter.Modus.NORMAL, VERZUG_MS)
	assert_bool(host.gruendung_bestaetigen(GRUENDUNG_NAME, &"blau", GRUENDUNG_HEIMATHAFEN)).is_true()
	for _i: int in MAX_SCHRITTE:
		_adapter.vorruecken(VERZUG_MS)
		await get_tree().process_frame
		await get_tree().process_frame
	assert_str(String(host.start_ergebnis().kern.zustand())).is_equal("live")
	assert_array(teil1_beim_abgleiten).is_empty()
	assert_int(_teil1_meldungen).is_equal(0)
	blatt.process_mode = Node.PROCESS_MODE_INHERIT
	for _i: int in 60:
		if not teil1_beim_abgleiten.is_empty():
			break
		await get_tree().process_frame
	# Teil 1 beginnt im Zug des Abgleitens, genau einmal.
	assert_array(teil1_beim_abgleiten).is_equal([1])
	assert_int(_teil1_meldungen).is_equal(1)


# AC-3: Scheitert das Schreiben, steht das Sheet, danach der Ladebildschirm mit Band; das Blatt öffnet nichts mehr.
func test_ac3_schreibfehler_zeigt_sheet_dann_ladebildschirm_mit_band_und_sperrt_das_blatt() -> void:
	var host: Host = _aufbauen(false)
	var einstieg: Einstieg = host.start_ergebnis().einstieg
	einstieg.gruendung_blatt_abgeglitten()
	# Der erste Platzauftrag scheitert: Beanspruchen ist der nächste Auftrag nach dem Laden.
	_adapter.standard_plan = FakeAdapter.Fehlerplan.neu(FakeAdapter.Modus.ONABORT)
	assert_bool(host.gruendung_bestaetigen(GRUENDUNG_NAME, &"blau", GRUENDUNG_HEIMATHAFEN)).is_true()
	for _i: int in MAX_SCHRITTE:
		await get_tree().process_frame
	assert_str(String(einstieg.zustand())).is_equal("ohne_speicher")
	assert_int(einstieg.bildschirm()).is_equal(Verteilung.Bildschirm.SHEET_SPEICHERN_NICHT_MOEGLICH)
	assert_bool(einstieg.hinweisband().is_empty()).is_true()
	assert_bool(einstieg.sheet_schliessen()).is_true()
	assert_int(einstieg.bildschirm()).is_equal(Verteilung.Bildschirm.LADEBILDSCHIRM)
	assert_str(einstieg.hinweisband()).is_equal(EinstiegTexte.laden().hinweisband_ohne_speicher)
	assert_bool(einstieg.darf_gruendungsblatt_oeffnen()).is_false()
	assert_bool(einstieg.gruendungsblatt_oeffnen()).is_false()
	assert_str(String(host.start_ergebnis().kern.zustand())).is_not_equal("live")
	assert_int(_teil1_meldungen + _ruhe_meldungen).is_equal(0)


# Reihenfolge-Regel (aus 005): Meldet der Host Live bei offenem Sheet (L10), gilt es nach dem Schließen.
func test_live_bei_offenem_sheet_gilt_nach_dem_schliessen() -> void:
	var einstieg: Einstieg = Einstieg.new()
	einstieg.auf_ladeergebnis(&"L10")
	assert_bool(einstieg.kern_ist_live()).is_false()
	assert_bool(einstieg.sheet_schliessen()).is_true()
	# Das Blatt steht nach dem Sheet; der Einstieg wechselt erst nach seinem Abgleiten (identitaet/010).
	einstieg.gruendung_blatt_abgeglitten()
	assert_str(String(einstieg.zustand())).is_equal("ohne_speicher")
	assert_int(einstieg.bildschirm()).is_equal(Verteilung.Bildschirm.KARTE)


func _nullen(n: int) -> Array[int]:
	var a: Array[int] = []
	a.resize(n)
	a.fill(0)
	return a
