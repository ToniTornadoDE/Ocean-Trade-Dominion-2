## Teil 2 der Führung und „Einstieg wiederholen“ in der echten Hauptszene (einstieg/018 bis 020; GDD Einstieg AC-9, AC-10,
## AC-11, AC-13, AC-17, AC-18, AC-19; EI-UX-AC-5, -9, -11). Die Brennpunktliste ist eingespeist; Maßnahmen, Sheet und Karte
## sind echt.
extends GdUnitTestSuite

const HOST_SZENE: String = "res://src/host/host.tscn"
const SCHEIBEN: String = "res://tests/fixtures/host/scheiben_werte.json"
const UHR_START_S: int = 1_700_000_000
## Abwesenheit über `lauf_min_s`.
const ABWESEND_S: int = 48 * 3600
const REF: Vector2i = Vector2i(390, 844)
const KLEIN: Vector2i = Vector2i(320, 568)
## Bilder, nach denen Schritt 1 spätestens steht.
const MAX_BILDER: int = 200

var _uhr_us: int = 0
var _uhr_s: int = UHR_START_S
var _max_fps_vorher: int = 0


func before_test() -> void:
	_max_fps_vorher = Engine.max_fps
	_uhr_s = UHR_START_S
	_eintraege = []


func after_test() -> void:
	Engine.max_fps = _max_fps_vorher


var _eintraege: Array[Brennpunkt] = []


func _mit_liste(host: Host) -> void:
	var liste: Callable = func(_s: Snapshot) -> BrennpunktListe:
		var l: BrennpunktListe = BrennpunktListe.new()
		l.eintraege = _eintraege.duplicate()
		l.gesamt = _eintraege.size()
		return l
	var ruhe: HostTeil2Quellen = host.start_ergebnis().teil2._ruhe
	ruhe._liste = liste
	host.start_ergebnis().oberflaeche.oberflaeche._liste_quelle = liste


func _bp(art: Brennpunkt.Art, hafen: int, linie: int, gruende: Array[StringName] = []) -> Brennpunkt:
	return Brennpunkt.neu(art, hafen, linie, 500, gruende)


# Frachtberg am Heimathafen: Der Katalog bietet dazu einen anderen Takt der Startlinie an.
func _berg(host: Host) -> Brennpunkt:
	return _bp(Brennpunkt.Art.FRACHTBERG, 1, _startlinie(host))


func _startlinie(host: Host) -> int:
	var netz: LiniennetzLesesicht = host.start_ergebnis().kern.lesesicht_port().snapshot().sicht(Karte.SICHT_LINIENNETZ)
	for l: LiniennetzLesesicht.LinienSicht in netz.linien():
		if l.besitzer == KommandoDienst.BESITZER_SPIELER:
			return l.quelle
	return 0


func _teil2(host: Host) -> EinstiegTeil2:
	return host.start_ergebnis().teil2.teil()


# Welt gegründet, Teil 1 übersprungen, Liste eingespeist.
func _in_ruhe(groesse: Vector2i = REF) -> Host:
	var host: Host = await _starten(true, groesse)
	_mit_liste(host)
	await _gruenden(host)
	return host


func test_018_am_ende_von_teil_1_beginnt_teil_2_mit_echter_massnahme() -> void:
	var host: Host = await _in_ruhe()
	# Der erste Eintrag hat in der Startwelt keine annehmbare Maßnahme, der zweite schon (AC-10).
	_eintraege = [_bp(Brennpunkt.Art.LEER, 0, _startlinie(host)), _berg(host)]
	await _bilder(2)
	assert_bool(_teil2(host).laeuft()).is_false()
	_teil(host).ueberspringen()
	await _bilder(2)

	assert_bool(_teil2(host).laeuft()).is_true()
	assert_str(_teil2(host).schritt().text).is_equal(
			"Dein erster Brennpunkt. Hier stockt etwas. In Hamburg türmt sich Fracht für Hamburg – Rotterdam.")
	var e: Host.Ergebnis = host.start_ergebnis()
	assert_str(String(e.karte._einstieg_art)).is_equal(String(Karte.EINSTIEG_HAFEN))
	assert_bool(e.karte.einstieg_rechteck().has_area()).is_true()
	assert_float(e.teil2.textkarte().flaeche().get_global_rect().end.y).is_equal_approx(
			e.oberflaeche.oberflaeche.leiste().get_global_rect().position.y - 8.0, 0.01)
	assert_bool(e.einstieg_sperre.sperrt(HostEinstiegSperre.SCHRITT)).is_true()


func test_018_die_liste_loest_in_ruhe_aus_und_verschwinden_beendet() -> void:
	var host: Host = await _in_ruhe()
	_teil(host).ueberspringen()
	await _bilder(5)
	assert_bool(_teil2(host).laeuft()).is_false()
	_eintraege = [_berg(host)]
	await _bis_teil2(host)

	_eintraege = []
	for _i: int in MAX_BILDER:
		await get_tree().process_frame
		if not _teil2(host).laeuft():
			break
	assert_bool(_teil2(host).laeuft()).is_false()
	assert_bool(host.start_ergebnis().einstieg.fortschritt.teil2_fertig()).is_false()
	assert_bool(host.start_ergebnis().einstieg_sperre.sperrt(HostEinstiegSperre.SCHRITT)).is_false()


func test_018_aus_der_nahsicht_kommt_erst_die_uebersicht_und_der_ring_folgt() -> void:
	var host: Host = await _in_ruhe()
	_teil(host).ueberspringen()
	var karte: Karte = host.start_ergebnis().karte
	karte.nah()
	await _bilder(5)
	assert_bool(karte._ausschnitt.nah).is_true()
	_eintraege = [_berg(host)]
	await _bis_teil2(host)
	for _i: int in MAX_BILDER:
		if not karte._ausschnitt.laeuft():
			break
		await get_tree().process_frame
	await _bilder(4)
	assert_bool(karte._ausschnitt.nah).is_false()
	assert_that(karte.einstieg_rechteck()).is_equal(karte.element_rechteck(Karte.EINSTIEG_HAFEN, 1))
	assert_bool(Rect2(Vector2.ZERO, REF).encloses(karte.einstieg_rechteck())).is_true()


func test_018_waehrend_ein_nachweis_schliesst_wartet_teil_2() -> void:
	var host: Host = await _in_ruhe()
	_teil(host).ueberspringen()
	await _bilder(3)
	var bedingung: Teil2Bedingung = host._teil2_bedingung
	bedingung._wartet_bis_ms = Time.get_ticks_msec() + 500
	_eintraege = [_berg(host)]
	var beginn: int = Time.get_ticks_msec()
	await _bis_teil2(host)
	assert_int(Time.get_ticks_msec() - beginn).is_greater_equal(490)


func test_019_weiter_oeffnet_das_sheet_und_verstanden_laesst_es_offen() -> void:
	for groesse: Vector2i in [REF, KLEIN]:
		_eintraege = []
		var host: Host = await _in_ruhe(groesse)
		_teil(host).ueberspringen()
		_eintraege = [_berg(host)]
		await _bis_teil2(host)
		var e: Host.Ergebnis = host.start_ergebnis()
		var o: Oberflaeche = e.oberflaeche.oberflaeche
		var log_vorher: int = e.kern.lesesicht_port().log_lesen(0, 256).size()

		_teil2(host).weiter()
		await _bilder(3)

		assert_str(String(o.offene_oberflaeche())).is_equal("brennpunkt")
		assert_int(o.stapel().tiefe()).is_equal(1)
		assert_int(o.brennpunkt_sheet().brennpunkt().linie).is_equal(_startlinie(host))
		assert_str(String(o.hervorgehoben())).is_equal("prognose_zeile")
		var karte: Rect2 = e.teil2.textkarte().flaeche().get_global_rect()
		assert_bool(o.eingabe_sperre().alles_gesperrt()).is_true()
		var zeile: Rect2 = o.prognose_zeile_rechteck()
		assert_bool(zeile.has_area()).is_true()
		assert_that(e.teil2.umriss().aussen()).is_equal(zeile.grow(6.0))
		# Die Startwelt bietet nur eine Maßnahme an: Die Zeile steht zu tief für eine Karte darunter.
		assert_float(karte.end.y).is_equal_approx(zeile.position.y - 6.0 - 8.0, 0.01)
		assert_float(e.teil2.textkarte().knopf_rechts().get_global_rect().position.y).is_greater(
				555.7 if groesse == REF else 385.3)
		for r: Rect2 in e.teil2.daempfung().teile():
			assert_bool(r.intersects(zeile)).is_false()

		_teil2(host).weiter()
		await _bilder(3)

		assert_bool(e.einstieg.fortschritt.teil2_fertig()).is_true()
		assert_str(String(o.offene_oberflaeche())).is_equal("brennpunkt")
		assert_bool(o.eingabe_sperre().alles_gesperrt()).is_false()
		assert_bool(e.teil2.daempfung().teile().is_empty()).is_true()
		assert_int(e.kern.lesesicht_port().log_lesen(0, 256).size()).is_equal(log_vorher)
		host.get_parent().queue_free()
		await _bilder(2)


func test_018_engpass_ruft_die_marke_und_oeffnet_auch_ohne_ring_das_sheet() -> void:
	var host: Host = await _in_ruhe()
	_teil(host).ueberspringen()
	var kai: Array[StringName] = [&"kai"]
	_eintraege = [_bp(Brennpunkt.Art.ENGPASS, 1, 0, kai)]
	await _bis_teil2(host)
	var e: Host.Ergebnis = host.start_ergebnis()
	assert_str(_teil2(host).schritt().text).contains("In Hamburg ist ein Engpass.")
	assert_bool(e.karte._abdeckung.frei_marken.has(1)).is_true()
	assert_bool(e.karte.einstieg_rechteck().has_area()).is_false()
	_teil2(host).weiter()
	await _bilder(3)
	assert_int(e.oberflaeche.oberflaeche.brennpunkt_sheet().brennpunkt().art).is_equal(Brennpunkt.Art.ENGPASS)
	assert_bool(_teil2(host).laeuft()).is_true()


func test_019_mit_drei_massnahmen_deckt_die_karte_die_knopfzeile() -> void:
	for groesse: Vector2i in [REF, KLEIN]:
		_eintraege = []
		var host: Host = await _in_ruhe(groesse)
		_teil(host).ueberspringen()
		var o: Oberflaeche = host.start_ergebnis().oberflaeche.oberflaeche
		var echt: Callable = o._kandidaten_quelle
		o._kandidaten_quelle = func(bp: Brennpunkt) -> Array[Kommando]:
			var k: Array[Kommando] = []
			k.assign([echt.call(bp)[0], echt.call(bp)[0], echt.call(bp)[0]])
			return k
		_eintraege = [_berg(host)]
		await _bis_teil2(host)
		_teil2(host).weiter()
		await _bilder(4)
		var karte: Rect2 = host.start_ergebnis().teil2.textkarte().flaeche().get_global_rect()
		var zeile: Rect2 = o.prognose_zeile_rechteck()
		var primaer: Rect2 = (o.find_child("Bestaetigen", true, false) as Button).get_global_rect()
		assert_float(karte.end.y).is_equal_approx(groesse.y - host.plattform().lage().safe_u, 0.01)
		assert_float(karte.position.y).is_greater_equal(zeile.end.y + 6.0 + 7.99)
		assert_float(primaer.position.y).is_greater_equal(karte.position.y)
		assert_bool(host.start_ergebnis().teil2.textkarte().knopf_rechts().get_global_rect().intersects(primaer)).is_true()
		host.get_parent().queue_free()
		await _bilder(2)


func test_020_wiederholen_schliesst_den_stapel_und_zeigt_beide_teile() -> void:
	var host: Host = await _in_ruhe()
	_teil(host).ueberspringen()
	var e: Host.Ergebnis = host.start_ergebnis()
	var o: Oberflaeche = e.oberflaeche.oberflaeche
	e.einstieg.fortschritt.teil2_setzen(true)
	_eintraege = [_berg(host)]
	await _bilder(10)
	assert_bool(_teil2(host).laeuft()).is_false()
	o.brennpunkt_sheet_oeffnen(1)
	await _bilder(2)

	o.einstieg_wiederholen_gewuenscht.emit()
	assert_str(String(o.offene_oberflaeche())).is_equal(String(Oberflaeche.KEINE))
	await _bis_schritt(host)
	assert_str(_teil(host).schritt().zaehler).is_equal("1 / 5")
	_teil(host).ueberspringen()
	await _bilder(2)
	assert_bool(_teil2(host).laeuft()).is_true()
	_teil2(host).ueberspringen()
	await _bilder(10)
	assert_bool(_teil(host).laeuft() or _teil2(host).laeuft()).is_false()
	assert_bool(e.einstieg.fortschritt.teil1_fertig() and e.einstieg.fortschritt.teil2_fertig()).is_true()


func _bis_teil2(host: Host) -> void:
	for _i: int in MAX_BILDER:
		if _teil2(host).laeuft():
			break
		await get_tree().process_frame
	assert_bool(_teil2(host).laeuft()).is_true()


func _starten(app: bool, groesse: Vector2i = REF, fake: FakeAdapter = null, reduziert: bool = true) -> Host:
	var adapter: FakeAdapter = fake if fake != null else FakeAdapter.new()
	adapter.ist_app = app
	var host: Host = load(HOST_SZENE).instantiate()
	host.eingaben_anpassen = func(e: Host.Eingaben) -> void:
		e.uhr_quelle = func() -> float: return _uhr_s
		e.scheiben_zeit = func() -> int:
			_uhr_us += 1000
			return _uhr_us
		e.scheibe_uhr = e.scheiben_zeit
		e.tag_quelle = func(_name: StringName) -> bool: return false
		e.scheiben_werte = HostScheiben.Werte.aus_text(FileAccess.get_file_as_string(SCHEIBEN))
		e.fehler_senke = func(_art: StringName) -> void: pass
		e.max_fps_schnittstelle = HostTakt.MaxFps.new()
		e.plattform = FestePlattform.new(PlattformLage.new({&"safe_o": 47.0 if groesse == REF else 20.0,
				&"safe_u": 34.0 if groesse == REF else 0.0, &"reduzierte_bewegung_system": reduziert}))
		e.adapter_fabrik = func() -> SpeicherAdapter: return adapter
	var bild: SubViewport = auto_free(SubViewport.new())
	bild.size = groesse
	add_child(bild)
	bild.add_child(host)
	await _bilder(3)
	return host


func _gruenden(host: Host, hafen: int = 1) -> void:
	host.start_ergebnis().einstieg.anleitung_verlassen()
	await _bilder(2)
	host.gruendung_bestaetigen("Nordlicht", &"minze", hafen)
	for _i: int in MAX_BILDER:
		await get_tree().process_frame
		if _teil(host).laeuft():
			break
	await _bilder(2)


func _bilder(n: int) -> void:
	for _i: int in n:
		await get_tree().process_frame


func _bis_schritt(host: Host) -> void:
	for _i: int in MAX_BILDER:
		if _teil(host).laeuft():
			break
		await get_tree().process_frame
	assert_bool(_teil(host).laeuft()).is_true()
	await _bilder(2)


func _teil(host: Host) -> EinstiegTeil1:
	return host.start_ergebnis().teil1.teil()
