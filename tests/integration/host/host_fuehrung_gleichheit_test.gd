## Die Führung ändert die Simulation nicht (einstieg/021, AC-1; GDD Einstieg AC-22): zwei Läufe derselben Welt über 48
## Stunden, einer mit Teil 1, Teil 2 und Wiederholen, haben gleiche Abschnitte und gleiches Kommando-Log.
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


func test_gefuehrter_und_ungefuehrter_lauf_sind_gleich() -> void:
	var ohne: Dictionary = await _lauf(false)
	var mit: Dictionary = await _lauf(true)
	assert_bool(ohne.is_empty()).is_false()
	assert_dict(mit).is_equal(ohne)


func _lauf(gefuehrt: bool) -> Dictionary:
	_uhr_s = UHR_START_S
	_uhr_us = 0
	_eintraege = []
	var host: Host = await _starten(true)
	var e: Host.Ergebnis = host.start_ergebnis()
	_mit_liste(host)
	if not gefuehrt:
		e.einstieg.fortschritt.teil1_setzen(true)
		e.einstieg.fortschritt.teil2_setzen(true)
	await _gruenden(host)
	if gefuehrt:
		await _fuehren(host)
		e.oberflaeche.oberflaeche.einstieg_wiederholen_gewuenscht.emit()
		await _bis_schritt(host)
		await _fuehren(host)
	for _i: int in 48:
		_uhr_s += 3600
		await _bis_uhr(host)
	var summen: Dictionary = _summen(host)
	summen["log"] = e.kern.lesesicht_port().log_lesen(0, 100_000).map(func(l: LogEintrag) -> Array:
		return [l.log_index, l.besitzer, l.art, l.nutzdaten])
	host.get_parent().queue_free()
	await _bilder(2)
	return summen


# Alle Schritte beider Teile bis „Verstanden“; das Sheet wird danach geschlossen.
func _fuehren(host: Host) -> void:
	_eintraege = [_berg(host)]
	await _bilder(3)
	while _teil(host).laeuft():
		_teil(host).weiter()
		await _bilder(2)
	await _bis_teil2(host)
	while _teil2(host).laeuft():
		_teil2(host).weiter()
		await _bilder(3)
	host.start_ergebnis().oberflaeche.oberflaeche.schliessen()
	await _bilder(2)


func _bis_uhr(host: Host) -> void:
	var kern: Kern = host.start_ergebnis().kern
	for _i: int in 4000:
		await get_tree().process_frame
		if kern.zustand() == KernZustand.LIVE and kern.spielzeit_s() == _uhr_s and not kern.arbeit_offen():
			return
	assert_int(kern.spielzeit_s()).is_equal(_uhr_s)


# Prüfsumme je Abschnitt des Verlaufs, damit ein Fehlschlag den Abschnitt nennt; dazu E.
func _summen(host: Host) -> Dictionary:
	var summen: Dictionary = {"fehler": host.start_ergebnis().kern.fehler_wert()}
	for schreiber: AbschnittSchreiber in host.start_ergebnis().kern.abschnitte_schreiben():
		var e: Pruefsumme.Ergebnis = Pruefsumme.ueber_abschnitte([schreiber] as Array[AbschnittSchreiber])
		summen[String(schreiber.schluessel)] = e.als_text()
	return summen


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
		e.zufall_quelle = func() -> PackedByteArray: return PackedByteArray([1, 2, 3, 4])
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
