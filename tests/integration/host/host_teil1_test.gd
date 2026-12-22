## Teil 1 der Führung in der echten Hauptszene (einstieg/014 bis 016; GDD Einstieg AC-4, AC-5, AC-7, AC-8, AC-15, AC-16, AC-20;
## EI-UX-AC-7, -9, -12, -17, -18, -26, -29).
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


func after_test() -> void:
	Engine.max_fps = _max_fps_vorher


func test_ac1_in_der_app_beginnt_teil_1_nach_der_gruendung_mit_fuenf_schritten() -> void:
	for groesse: Vector2i in [REF, KLEIN]:
		var host: Host = await _starten(true, groesse)
		assert_bool(_teil(host).laeuft()).is_false()
		await _gruenden(host)

		var texte: Array[String] = []
		var zaehler: Array[String] = []
		while _teil(host).laeuft():
			texte.append(_teil(host).schritt().text)
			zaehler.append(_teil(host).schritt().zaehler)
			_teil(host).weiter()
			await _bilder(2)
		assert_array(zaehler).is_equal(["1 / 5", "2 / 5", "3 / 5", "4 / 5", "5 / 5"])
		assert_array(texte).is_equal([
			"Hamburg, dein Heimathafen. Hier beginnt die Reederei Nordlicht.",
			"Deine erste Linie: Hamburg–Rotterdam. Die Ringe am Hafen zeigen den Takt.",
			"Dein Küstenfrachter. Er fährt die Linie hin und zurück, im Takt.",
			"Wartet hier Fracht, stehen Punkte am Hafen. Jeder Punkt steht für 120 TEU.",
			"Braucht dich das Netz, zeigt es hier Brennpunkte. Im Kontor: Kasse 100 000 und Spielstand.",
		])


func test_ac1_im_tab_kommt_als_sechstes_das_band() -> void:
	var host: Host = await _starten(false)
	await _gruenden(host)
	assert_str(_teil(host).schritt().zaehler).is_equal("1 / 6")
	for _i: int in 5:
		_teil(host).weiter()
	assert_bool(_teil(host).laeuft()).is_true()
	await _bilder(2)

	assert_str(_teil(host).schritt().zaehler).is_equal("6 / 6")
	assert_str(_teil(host).schritt().rechts).is_equal("Los geht’s")
	var band: Hinweisband = host.start_ergebnis().oberflaeche.oberflaeche.hinweisband()
	assert_that(host.start_ergebnis().teil1.umriss().aussen()).is_equal(
			Rect2(band.global_position + band.pillen_rechteck().position, band.pillen_rechteck().size).grow(6.0))


func test_ac1_andere_heimathaefen_haben_alle_schritte_ueber_der_textkarte() -> void:
	for hafen: int in range(1, 13):
		var host: Host = await _starten(true, KLEIN)
		await _gruenden(host, hafen)
		assert_bool(_teil(host).laeuft()).override_failure_message("Hafen %d" % hafen).is_true()
		if not _teil(host).laeuft():
			return
		assert_str(_teil(host).schritt().zaehler).override_failure_message("Hafen %d" % hafen).is_equal("1 / 5")
		for _i: int in 4:
			var r: Rect2 = host.start_ergebnis().karte.einstieg_rechteck()
			var oben: float = host.start_ergebnis().teil1.textkarte().flaeche().global_position.y
			assert_bool(r.has_area() and r.end.y + 8.0 <= oben).override_failure_message(
					"Hafen %d, %s: %s gegen %f" % [hafen, _teil(host).schritt().art, r, oben]).is_true()
			_teil(host).weiter()
			await _bilder(2)
		host.get_parent().queue_free()


func test_ac2_karte_und_umriss_zeigen_das_element() -> void:
	var host: Host = await _starten(true)
	await _gruenden(host)
	var e: Host.Ergebnis = host.start_ergebnis()
	var ring: Rect2 = e.karte.einstieg_rechteck()
	# In einer neuen Welt wartet weniger als ein Frachtpunkt: Schritt 4 zeigt den Heimathafen wie Schritt 1.
	for art: StringName in [Karte.EINSTIEG_HAFEN, Karte.EINSTIEG_LINIE, Karte.EINSTIEG_RUMPF, Karte.EINSTIEG_HAFEN]:
		if art == Karte.EINSTIEG_HAFEN:
			assert_that(e.karte.einstieg_rechteck()).is_equal(ring)
		assert_bool(e.karte.einstieg_rechteck().has_area()).is_true()
		assert_str(String(e.karte._einstieg_art)).is_equal(String(art))
		assert_that(e.teil1.umriss().aussen()).is_equal(Rect2())
		_teil(host).weiter()
		await _bilder(2)

	assert_bool(e.karte.einstieg_rechteck().has_area()).is_false()
	assert_str(String(e.karte._einstieg_art)).is_equal(String(Karte.EINSTIEG_KEINS))
	assert_str(String(e.oberflaeche.oberflaeche.hervorgehoben())).is_equal("leiste")
	var pillen: Array[Button] = e.oberflaeche.oberflaeche.leiste().pillen()
	assert_that(e.teil1.umriss().aussen()).is_equal(
			pillen[0].get_global_rect().merge(pillen[2].get_global_rect()).grow(6.0))


func test_ac3_echte_tipps_wirken_nur_auf_der_textkarte() -> void:
	var host: Host = await _starten(false)
	await _gruenden(host)
	var e: Host.Ergebnis = host.start_ergebnis()
	var o: Oberflaeche = e.oberflaeche.oberflaeche
	var hafen: Vector2 = e.karte.bild().transform.nach_bild(e.karte.weltdaten().hafen_lage(3) as Vector2)
	var ziele: Array[Vector2] = [hafen, o.leiste().pillen()[1].get_global_rect().get_center(),
			o.leiste().pillen()[2].get_global_rect().get_center(), o.hinweisband().get_global_rect().get_center()]
	var treffer: Array[int] = [0]
	e.karte.treffer.connect(func(_a: StringName, _k: PackedInt64Array, _p: Vector2) -> void: treffer[0] += 1)
	# Eine Meldung, die kommt und geht, hebt die Sperre des Schritts nicht auf.
	e.einstieg_sperre.setzen(HostEinstiegSperre.MELDUNG, true)
	e.einstieg_sperre.setzen(HostEinstiegSperre.MELDUNG, false)
	for ziel: Vector2 in ziele:
		await _tippen(host, ziel)
		assert_str(String(o.offene_oberflaeche())).is_empty()
	assert_int(treffer[0]).is_equal(0)
	assert_bool(o.eingabe_sperre().alles_gesperrt()).is_true()
	assert_str(_teil(host).schritt().zaehler).is_equal("1 / 6")

	await _tippen(host, e.teil1.textkarte().knopf_rechts().get_global_rect().get_center())
	assert_str(_teil(host).schritt().zaehler).is_equal("2 / 6")
	await _tippen(host, e.teil1.textkarte().knopf_links().get_global_rect().get_center())
	assert_bool(_teil(host).laeuft()).is_false()
	await _tippen(host, hafen)
	assert_int(treffer[0]).is_equal(1)
	assert_str(String(o.offene_oberflaeche())).is_equal(String(Oberflaeche.HAFEN))


func test_ac4_nach_dem_ende_ist_alles_weg_und_der_neustart_zeigt_keinen_schritt() -> void:
	var fake: FakeAdapter = FakeAdapter.new()
	fake.ist_app = true
	var host: Host = await _starten(true, REF, fake)
	await _gruenden(host)
	var e: Host.Ergebnis = host.start_ergebnis()
	_teil(host).weiter()
	_teil(host).ueberspringen()
	await _bilder(3)

	assert_bool(e.einstieg.fortschritt.teil1_fertig()).is_true()
	assert_str(String(e.einstieg.zustand())).is_equal("bereit")
	assert_bool(e.teil1.textkarte().flaeche().is_visible_in_tree()).is_false()
	assert_str(String(e.karte._einstieg_art)).is_empty()
	assert_str(String(e.oberflaeche.oberflaeche.hervorgehoben())).is_empty()
	assert_bool(e.oberflaeche.oberflaeche.eingabe_sperre().alles_gesperrt()).is_false()

	# Der nächste Platz trägt den Wert (GDD Regel 12): Verstecken sichert.
	host.sichtbarkeit_gewechselt(false)
	await _bilder(10)
	host.get_parent().queue_free()
	await _bilder(2)
	var neu: Host = await _starten(true, REF, fake)
	await _bilder(40)
	assert_str(String(neu.start_ergebnis().einstieg.wahl().code)).is_equal("L1")
	assert_bool(neu.start_ergebnis().einstieg.fortschritt.teil1_fertig()).is_true()
	assert_bool(_teil(neu).laeuft()).is_false()


func _teil(host: Host) -> EinstiegTeil1:
	return host.start_ergebnis().teil1.teil()


func _gruenden(host: Host, hafen: int = 1) -> void:
	host.start_ergebnis().einstieg.anleitung_verlassen()
	await _bilder(2)
	host.gruendung_bestaetigen("Nordlicht", &"minze", hafen)
	for _i: int in MAX_BILDER:
		await get_tree().process_frame
		if _teil(host).laeuft():
			break
	await _bilder(2)


# Wie ein Finger im Browser: Die Karte liest die Berührung, die Knöpfe lesen die daraus erzeugte Maus.
func _tippen(host: Host, punkt: Vector2) -> void:
	for gedrueckt: bool in [true, false]:
		var finger: InputEventScreenTouch = InputEventScreenTouch.new()
		finger.position = punkt
		finger.pressed = gedrueckt
		host.get_viewport().push_input(finger, true)
		var t: InputEventMouseButton = InputEventMouseButton.new()
		t.button_index = MOUSE_BUTTON_LEFT
		t.position = punkt
		t.global_position = punkt
		t.pressed = gedrueckt
		host.get_viewport().push_input(t, true)
		await get_tree().process_frame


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


func _bilder(n: int) -> void:
	for _i: int in n:
		await get_tree().process_frame


func test_016_ohne_speicher_laufen_fuenf_schritte_in_app_und_tab() -> void:
	for app: bool in [true, false]:
		var host: Host = await _starten(app, REF, FakeAdapter.ohne_datenbank())
		var e: Host.Ergebnis = host.start_ergebnis()
		assert_str(String(e.einstieg.wahl().code)).is_equal("L10")
		e.einstieg.sheet_schliessen()
		host.gruendung_bestaetigen("Nordlicht", &"minze", 1)
		for _i: int in MAX_BILDER:
			await get_tree().process_frame
			if e.einstieg.bildschirm() == Verteilung.Bildschirm.KARTE:
				break
			assert_bool(_teil(host).laeuft()).is_false()
		await _bis_schritt(host)

		var zaehler: Array[String] = []
		while _teil(host).laeuft():
			zaehler.append(_teil(host).schritt().zaehler)
			assert_str(String(e.oberflaeche.oberflaeche.hervorgehoben())).is_not_equal("hinweisband")
			if zaehler.size() == 5:
				assert_str(_teil(host).schritt().rechts).is_equal("Los geht’s")
			_teil(host).weiter()
			await _bilder(2)
		assert_array(zaehler).is_equal(["1 / 5", "2 / 5", "3 / 5", "4 / 5", "5 / 5"])
		assert_str(String(e.einstieg.zustand())).is_equal("ohne_speicher")
		assert_bool(e.einstieg.darf_gruendungsblatt_oeffnen()).is_false()
		assert_int((e.einstieg.fortschritt as EinstiegFortschritt).teil1_fertig() as int).is_equal(1)
		host.get_parent().queue_free()
		await _bilder(2)


func test_015_nach_schliessen_in_schritt_3_und_langer_abwesenheit_beginnt_es_nach_der_rueckkehr_bei_eins() -> void:
	var fake: FakeAdapter = FakeAdapter.new()
	var host: Host = await _starten(true, REF, fake)
	await _gruenden(host)
	_teil(host).weiter()
	_teil(host).weiter()
	host.sichtbarkeit_gewechselt(false)
	await _bilder(10)
	host.get_parent().queue_free()
	await _bilder(2)

	_uhr_s += ABWESEND_S
	var neu: Host = await _starten(true, REF, fake)
	var z: ZeitrafferZustand = neu.start_ergebnis().zeitraffer_anschluss.zustand()
	for _i: int in MAX_BILDER * 3:
		await get_tree().process_frame
		assert_bool(_teil(neu).laeuft()).is_false()
		if z.zustand() == ZeitrafferZustand.Zustand.RUECKKEHR:
			break
	assert_int(z.zustand()).is_equal(ZeitrafferZustand.Zustand.RUECKKEHR)
	assert_str(String(neu.start_ergebnis().einstieg.wahl().code)).is_equal("L1")

	z.ereignis(ZeitrafferZustand.E_SCHLIESSEN)
	await _bilder(3)
	# Die Folge nach der Rückkehr öffnet Bogen oder Liste; erst danach ist Ruhe.
	var o: Oberflaeche = neu.start_ergebnis().oberflaeche.oberflaeche
	while o.offene_oberflaeche() != Oberflaeche.KEINE:
		assert_bool(_teil(neu).laeuft()).is_false()
		o.schliessen()
		await _bilder(2)
	await _bis_schritt(neu)
	assert_str(_teil(neu).schritt().zaehler).is_equal("1 / 5")
	assert_bool(neu.start_ergebnis().einstieg.fortschritt.teil1_fertig()).is_false()


func test_015_rueckkehr_mit_lauf_beendet_den_schritt_ohne_lauf_steht_er_weiter() -> void:
	var host: Host = await _starten(true)
	await _gruenden(host)
	_teil(host).weiter()
	_teil(host).weiter()
	host.sichtbarkeit_gewechselt(false)
	await _bilder(3)
	host.sichtbarkeit_gewechselt(true)
	await _bilder(10)
	assert_str(_teil(host).schritt().zaehler).is_equal("3 / 5")

	host.sichtbarkeit_gewechselt(false)
	await _bilder(3)
	_uhr_s += ABWESEND_S
	host.sichtbarkeit_gewechselt(true)
	for _i: int in MAX_BILDER:
		await get_tree().process_frame
		if not _teil(host).laeuft():
			break

	var e: Host.Ergebnis = host.start_ergebnis()
	assert_bool(_teil(host).laeuft()).is_false()
	assert_bool(e.teil1.textkarte().flaeche().is_visible_in_tree()).is_false()
	assert_bool(e.einstieg_sperre.sperrt(HostEinstiegSperre.SCHRITT)).is_false()
	assert_bool(e.einstieg.fortschritt.teil1_fertig()).is_false()
	assert_bool(e.einstieg.teil1_steht_an()).is_true()


func test_015_uhr_rueckfrage_und_sperre_beenden_den_schritt() -> void:
	var host: Host = await _starten(true)
	await _gruenden(host)
	var e: Host.Ergebnis = host.start_ergebnis()
	_teil(host).weiter()
	_uhr_s += 200 * 86_400
	await _bilder(4)
	assert_bool(e.meldung_schirm.is_visible_in_tree()).is_true()
	assert_bool(_teil(host).laeuft()).is_false()
	assert_bool(e.oberflaeche.oberflaeche.eingabe_sperre().alles_gesperrt()).is_true()
	assert_bool(e.einstieg.fortschritt.teil1_fertig()).is_false()

	host.get_parent().queue_free()
	await _bilder(2)


func test_015_woanders_geoeffnet_beendet_den_schritt_und_steht_allein() -> void:
	var fake: FakeAdapter = FakeAdapter.new()
	var host: Host = await _starten(true, REF, fake)
	await _gruenden(host)
	host.sichtbarkeit_gewechselt(false)
	await _bilder(10)
	host.sichtbarkeit_gewechselt(true)
	await _bilder(3)
	assert_bool(_teil(host).laeuft()).is_true()

	# Ein zweites Fenster lädt denselben Stand und beansprucht die Generation; das erste merkt es beim nächsten Schreiben.
	await _starten(true, REF, fake)
	await _bilder(20)
	host.sichtbarkeit_gewechselt(false)
	await _bilder(10)
	host.sichtbarkeit_gewechselt(true)
	await _bilder(4)

	var e: Host.Ergebnis = host.start_ergebnis()
	assert_bool(e.oberflaeche.oberflaeche.sperre_ueber_der_karte().visible).is_true()
	assert_bool(_teil(host).laeuft()).is_false()
	assert_bool(e.teil1.textkarte().flaeche().is_visible_in_tree()).is_false()
	assert_bool(e.einstieg.fortschritt.teil1_fertig()).is_false()


func test_015_waehrend_ein_nachweis_schliesst_beginnt_kein_teil() -> void:
	var host: Host = await _starten(true, REF, null, false)
	host.start_ergebnis().einstieg.anleitung_verlassen()
	host.gruendung_bestaetigen("Nordlicht", &"minze", 1)
	host._on_nachweis_gesehen(0)
	var beginn: int = Time.get_ticks_msec()
	var warten: int = host._teil2_bedingung.warten_ms(false)
	assert_int(warten).is_equal(2000)
	while not _teil(host).laeuft() and Time.get_ticks_msec() - beginn < 3 * warten:
		await get_tree().process_frame
	assert_bool(_teil(host).laeuft()).is_true()
	assert_int(Time.get_ticks_msec() - beginn).is_greater_equal(warten)


func _bis_schritt(host: Host) -> void:
	for _i: int in MAX_BILDER:
		if _teil(host).laeuft():
			break
		await get_tree().process_frame
	assert_bool(_teil(host).laeuft()).is_true()
	await _bilder(2)


func test_017_quer_geht_die_karte_weg_und_hoch_steht_derselbe_schritt() -> void:
	var host: Host = await _starten(true)
	await _gruenden(host)
	_teil(host).weiter()
	_quer(host, true)
	await _bilder(2)
	assert_bool(host.plattform().lage().querformat).is_true()
	assert_bool(host.start_ergebnis().teil1.is_visible_in_tree()).is_false()
	assert_bool(host.start_ergebnis().oberflaeche.oberflaeche.querformat_ebene().visible).is_true()

	_quer(host, false)
	await _bilder(2)
	assert_bool(host.start_ergebnis().teil1.is_visible_in_tree()).is_true()
	assert_str(_teil(host).schritt().zaehler).is_equal("2 / 5")


func test_017_die_stehende_karte_folgt_der_textgroesse() -> void:
	var host: Host = await _starten(true)
	await _gruenden(host)
	var text: Label = host.start_ergebnis().teil1.textkarte().find_child("Text", true, false)
	assert_int(text.get_theme_font_size(&"font_size")).is_equal(15)
	assert_bool(host.start_ergebnis().oberflaeche.geraete.textgroesse_waehlen(200)).is_true()
	await _bilder(2)
	assert_int(text.get_theme_font_size(&"font_size")).is_equal(30)
	assert_bool(_teil(host).laeuft()).is_true()


func _quer(host: Host, quer: bool) -> void:
	var p: FestePlattform = host.plattform()
	p.lage_setzen(p.lage().mit({&"querformat": quer}))
