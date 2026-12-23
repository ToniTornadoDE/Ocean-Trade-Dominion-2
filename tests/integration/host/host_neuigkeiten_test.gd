## „Was ist neu“ in der echten Hauptszene (einstieg/022; GDD Einstieg Regel 14, AC-26 bis AC-29). Eine erste Sitzung gründet
## über den Produktweg; die zweite lädt denselben Fake-Speicher (L1) und liest denselben Geräte-Speicher.
extends GdUnitTestSuite

const HOST_SZENE: String = "res://src/host/host.tscn"
const SCHEIBEN: String = "res://tests/fixtures/host/scheiben_werte.json"
const UHR_START_S: int = 1_700_000_000
## Über `lauf_min_s`: Die zweite Sitzung beginnt mit einem Lauf.
const ABWESEND_S: int = 86_400
const VERZUG_MS: int = 1000
const MAX_BILDER: int = 2000
const VERSIONEN: Array[String] = ["0.3.0", "0.2.0", "0.1.0"]

var _adapter: FakeAdapter
var _plattform: FestePlattform
var _uhr_s: int = UHR_START_S
var _uhr_us: int = 0
var _max_fps_vorher: int = 0
var _teil1_fertig: bool = true
var _roh: String = ""


func before_test() -> void:
	_max_fps_vorher = Engine.max_fps
	_adapter = FakeAdapter.new()
	_adapter.ist_app = true
	_plattform = FestePlattform.new(PlattformLage.new({&"reduzierte_bewegung_system": true}))
	_uhr_s = UHR_START_S
	_uhr_us = 0
	_teil1_fertig = true
	_roh = JSON.stringify({"v": 1, "versionen": VERSIONEN.map(func(v: String) -> Dictionary:
		return {"version": v, "datum": "2026-12-23", "neu": [{"titel": "Titel", "text": "Text."}], "behoben": []})})


func after_test() -> void:
	Engine.max_fps = _max_fps_vorher


func test_ac27_leerer_speicher_merkt_still() -> void:
	var host: Host = await _gruenden()
	assert_str(_gemerkt()).is_equal("0.3.0")
	assert_str(_offen(host)).is_equal(Oberflaeche.KEINE)
	assert_bool(host.start_ergebnis().neuigkeiten.steht_an()).is_false()


func test_ac26_ac28_ohne_wert_oeffnet_nach_dem_lauf_nur_die_aktuelle_version() -> void:
	await _gruenden_und_schliessen("")
	var host: Host = await _laden()
	var e: Host.Ergebnis = host.start_ergebnis()
	assert_str(String(e.einstieg.wahl().code)).is_equal("L1")
	var im_lauf: bool = false
	for _i: int in MAX_BILDER:
		if _offen(host) == Oberflaeche.NEUIGKEITEN:
			break
		if e.teil1._ruhe.lauf_aktiv():
			im_lauf = true
			assert_str(_gemerkt()).is_empty()
			assert_bool(e.teil1._ruhe.entscheidung_in_ruhe()).is_false()
			_zeitraffer_weiter(e)
		if _offen(host) != Oberflaeche.KEINE:
			e.oberflaeche.oberflaeche.schliessen()
		await get_tree().process_frame
	assert_bool(im_lauf).is_true()
	assert_str(_offen(host)).is_equal(Oberflaeche.NEUIGKEITEN)
	assert_str(_gemerkt()).is_equal("0.3.0")
	assert_array(_gezeigt(host)).is_equal(["0.3.0"])
	# Offen: Die Führung wartet.
	assert_bool(e.teil1._ruhe.entscheidung_in_ruhe()).is_false()
	e.oberflaeche.oberflaeche.schliessen()
	assert_bool(e.teil1._ruhe.entscheidung_in_ruhe()).is_true()
	await _bilder(20)
	assert_str(_offen(host)).is_equal(Oberflaeche.KEINE)


func test_ac26_aelterer_wert_zeigt_alle_verpassten() -> void:
	await _gruenden_und_schliessen("0.1.0")
	var host: Host = await _laden(0)
	await _bis_offen(host)
	assert_array(_gezeigt(host)).is_equal(["0.3.0", "0.2.0"])


func test_ac26_gleicher_oder_neuerer_wert_zeigt_nichts() -> void:
	for wert: String in ["0.3.0", "0.4.0"]:
		await _gruenden_und_schliessen(wert)
		var host: Host = await _laden(0)
		await _bilder(60)
		assert_str(_offen(host)).is_equal(Oberflaeche.KEINE)
		assert_str(_gemerkt()).is_equal(wert)
		_schliessen(host)
		_adapter = FakeAdapter.new()
		_adapter.ist_app = true
		_uhr_s = UHR_START_S


func test_ac27_teil1_nicht_fertig_merkt_still_und_teil_1_beginnt() -> void:
	_teil1_fertig = false
	await _gruenden_und_schliessen("")
	var host: Host = await _laden(0)
	for _i: int in MAX_BILDER:
		if host.start_ergebnis().teil1.teil().laeuft():
			break
		await get_tree().process_frame
	assert_bool(host.start_ergebnis().teil1.teil().laeuft()).is_true()
	assert_str(_gemerkt()).is_equal("0.3.0")
	assert_str(_offen(host)).is_equal(Oberflaeche.KEINE)


func test_ac29_scheitert_das_merken_oeffnet_nichts_aber_die_fuehrung_ist_frei() -> void:
	await _gruenden_und_schliessen("")
	_plattform.geraet_schreiben_erlauben(false)
	var host: Host = await _laden(0)
	var e: Host.Ergebnis = host.start_ergebnis()
	for _i: int in MAX_BILDER:
		if e.neuigkeiten._festgelegt and not e.neuigkeiten.steht_an():
			break
		await get_tree().process_frame
	await _bilder(20)
	assert_str(_offen(host)).is_equal(Oberflaeche.KEINE)
	assert_bool(e.teil1._ruhe.entscheidung_in_ruhe()).is_true()
	e.oberflaeche.oberflaeche.leiste().kontor_getippt.emit()
	(e.oberflaeche.oberflaeche.inhalt_knoten() as Kontor).tippen(Kontor.EINTRAG_NEUIGKEITEN)
	assert_str(_offen(host)).is_equal(Oberflaeche.NEUIGKEITEN)


# AC-28 und AC-29 mit echtem Teil 2: Er beginnt erst nach dem Schließen, nach gescheitertem Merken ohne Sheet.
func test_ac28_ac29_teil_2_wartet_auf_das_schliessen_und_beginnt_ohne_merken_trotzdem() -> void:
	for merken: bool in [true, false]:
		await _gruenden_und_schliessen("")
		_plattform.geraet_schreiben_erlauben(merken)
		var host: Host = await _laden(0, true)
		var e: Host.Ergebnis = host.start_ergebnis()
		if merken:
			await _bis_offen(host)
			await _bilder(20)
			assert_bool(e.teil2.teil().laeuft()).is_false()
			e.oberflaeche.oberflaeche.schliessen()
		for _i: int in MAX_BILDER:
			if e.teil2.teil().laeuft():
				break
			await get_tree().process_frame
		assert_bool(e.teil2.teil().laeuft()).override_failure_message("Merken %s" % merken).is_true()
		assert_str(_offen(host)).is_equal(Oberflaeche.KEINE)
		_schliessen(host)
		_adapter = FakeAdapter.new()
		_adapter.ist_app = true
		_uhr_s = UHR_START_S
		_plattform.geraet_schreiben_erlauben(true)


func test_ohne_datei_gibt_es_weder_sheet_noch_eintrag() -> void:
	_roh = ""
	var host: Host = await _gruenden()
	assert_object(host.start_ergebnis().neuigkeiten).is_null()
	host.start_ergebnis().oberflaeche.oberflaeche.leiste().kontor_getippt.emit()
	assert_object((host.start_ergebnis().oberflaeche.oberflaeche.inhalt_knoten() as Kontor).knopf(
			Kontor.EINTRAG_NEUIGKEITEN)).is_null()


# --- Hilfen --------------------------------------------------------------------------------------------------------

func _offen(host: Host) -> StringName:
	return host.start_ergebnis().oberflaeche.oberflaeche.offene_oberflaeche()


func _gezeigt(host: Host) -> Array:
	return host.start_ergebnis().oberflaeche.oberflaeche._neuigkeiten_auswahl.map(
			func(v: Neuigkeiten.Version) -> String: return v.nummer)


func _gemerkt() -> String:
	var d: Variant = JSON.parse_string(_plattform.geraet_lesen(GeraeteEinstellungen.SCHLUESSEL))
	return String(d.get("neu_gesehen", "")) if d is Dictionary else ""


# Rückkehr-Ansicht oder Logbuch schließen, damit der Weg zur Karte weitergeht.
func _zeitraffer_weiter(e: Host.Ergebnis) -> void:
	var z: ZeitrafferZustand = e.zeitraffer_anschluss.zustand()
	if not z.ereignis(ZeitrafferZustand.E_SCHLIESSEN):
		z.tipp()


func _bilder(n: int) -> void:
	for _i: int in n:
		await get_tree().process_frame


func _bis_offen(host: Host) -> void:
	for _i: int in MAX_BILDER:
		if _offen(host) == Oberflaeche.NEUIGKEITEN:
			return
		await get_tree().process_frame
	assert_str(_offen(host)).is_equal(Oberflaeche.NEUIGKEITEN)


func _szene() -> Host:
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
		e.plattform = _plattform
		e.adapter_fabrik = func() -> SpeicherAdapter: return _adapter
		e.neuigkeiten_roh = _roh
		(e.einstieg_quelle as EinstiegFortschritt).teil1_setzen(_teil1_fertig)
	var bild: SubViewport = auto_free(SubViewport.new())
	bild.size = Vector2i(390, 844)
	add_child(bild)
	bild.add_child(host)
	return host


func _vorruecken_bis_live(host: Host) -> void:
	for _i: int in MAX_BILDER:
		if host.start_ergebnis().kern.zustand() == KernZustand.LIVE:
			break
		_adapter.vorruecken(VERZUG_MS)
		await get_tree().process_frame
	assert_str(String(host.start_ergebnis().kern.zustand())).is_equal("live")


func _gruenden() -> Host:
	var host: Host = _szene()
	host.start_ergebnis().einstieg.gruendung_blatt_abgeglitten()
	_adapter.standard_plan = FakeAdapter.Fehlerplan.neu(FakeAdapter.Modus.NORMAL, VERZUG_MS)
	assert_bool(host.gruendung_bestaetigen("Nordsee Linie", &"blau", 3)).is_true()
	await get_tree().process_frame
	await _vorruecken_bis_live(host)
	await _bilder(5)
	return host


func _schliessen(host: Host) -> void:
	host.get_parent().remove_child(host)
	host.free()


# Danach liegt [param gemerkt] im Geräte-Speicher; leer: kein Eintrag.
func _gruenden_und_schliessen(gemerkt: String) -> void:
	var host: Host = await _gruenden()
	_schliessen(host)
	await get_tree().process_frame
	_plattform.geraet_schreiben(GeraeteEinstellungen.SCHLUESSEL,
			"" if gemerkt.is_empty() else JSON.stringify({"v": 1, "neu_gesehen": gemerkt}))


func _laden(abwesend_s: int = ABWESEND_S, mit_brennpunkt: bool = false) -> Host:
	_uhr_s += abwesend_s
	var host: Host = _szene()
	if mit_brennpunkt:
		_brennpunkt_einspeisen(host)
	await _vorruecken_bis_live(host)
	return host


# Frachtberg an der Startlinie, mit echter Maßnahme (wie in host_teil2_test.gd).
func _brennpunkt_einspeisen(host: Host) -> void:
	var e: Host.Ergebnis = host.start_ergebnis()
	var liste: Callable = func(s: Snapshot) -> BrennpunktListe:
		var l := BrennpunktListe.new()
		var netz: LiniennetzLesesicht = s.sicht(Karte.SICHT_LINIENNETZ) as LiniennetzLesesicht
		if netz == null:
			return l
		for linie: LiniennetzLesesicht.LinienSicht in netz.linien():
			if linie.besitzer == KommandoDienst.BESITZER_SPIELER:
				l.eintraege.append(Brennpunkt.neu(Brennpunkt.Art.FRACHTBERG, linie.haefen[0], linie.quelle, 500,
						[] as Array[StringName]))
				l.gesamt = 1
				break
		return l
	(e.teil2._ruhe as HostTeil2Quellen)._liste = liste
	e.oberflaeche.oberflaeche._liste_quelle = liste
