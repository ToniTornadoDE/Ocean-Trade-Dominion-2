## Kern Regel 17 über den echten Host (Story simulationskern/074): Ein Eingriff aus der Oberfläche legt Zwischenstand und
## Fenster an, auch wenn das Journal erst später bestätigt. Gekauft wird mit den Knöpfen des Investieren-Blatts; der
## Fake-Speicher antwortet erst nach `VERZUG_MS`.
extends GdUnitTestSuite

const HOST_SZENE: String = "res://src/host/host.tscn"
const SCHEIBEN: String = "res://tests/fixtures/host/scheiben_werte.json"
const UHR_START_S: int = 1_700_000_000
const VERZUG_MS: int = 1000
const ABWESEND_S: int = 48 * 3600
const VIEWPORT: Vector2i = Vector2i(390, 844)
const MAX_SCHRITTE: int = 60
const MAX_SCHEIBEN: int = 20_000
const LOG_MAX: int = 1_000_000
const SEED_BYTES: PackedByteArray = [1, 2, 3, 4]

var _adapter: FakeAdapter = null
var _uhr_s: int = UHR_START_S
var _uhr_us: int = 0
var _max_fps_vorher: int = 0
var _groesse_vorher: Vector2i = Vector2i.ZERO


func before_test() -> void:
	_max_fps_vorher = Engine.max_fps
	_groesse_vorher = get_tree().root.size
	get_tree().root.size = VIEWPORT
	_adapter = FakeAdapter.new()
	_adapter.ist_app = true
	_uhr_s = UHR_START_S
	_uhr_us = 0


func after_test() -> void:
	Engine.max_fps = _max_fps_vorher
	get_tree().root.size = _groesse_vorher


func _hauptszene() -> Host:
	var host: Host = load(HOST_SZENE).instantiate()
	host.eingaben_anpassen = func(e: Host.Eingaben) -> void:
		e.uhr_quelle = func() -> float: return _uhr_s
		# Fester Welt-Seed: Zwei Gründungen ergeben dieselbe Welt.
		e.zufall_quelle = func() -> PackedByteArray: return SEED_BYTES
		e.scheiben_zeit = func() -> int:
			_uhr_us += 1000
			return _uhr_us
		e.scheibe_uhr = e.scheiben_zeit
		# Fester Stand: Fristen und Lücken-Erkennung hängen nicht an der Last des Rechners.
		e.sichtbar_uhr_ms = func() -> int: return 0
		e.tag_quelle = func(_name: StringName) -> bool: return false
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


func _bis_live(host: Host) -> void:
	for _i: int in MAX_SCHRITTE:
		if host.start_ergebnis().kern.zustand() == KernZustand.LIVE:
			break
		await _bild()
	assert_str(String(host.start_ergebnis().kern.zustand())).is_equal("live")


func _gegruendet() -> Host:
	var host: Host = _hauptszene()
	host.start_ergebnis().einstieg.gruendung_blatt_abgeglitten()
	_adapter.standard_plan = FakeAdapter.Fehlerplan.neu(FakeAdapter.Modus.NORMAL, VERZUG_MS)
	assert_bool(host.gruendung_bestaetigen("Nordsee Linie", &"blau", 3)).is_true()
	await get_tree().process_frame
	await _bis_live(host)
	for _i: int in 4:
		await _bild()
	return host


func _schliessen(host: Host) -> void:
	remove_child(host)
	host.free()
	await get_tree().process_frame


func _neu_laden() -> Host:
	var host: Host = _hauptszene()
	await _bis_live(host)
	assert_str(String(host.start_ergebnis().kern.lade_grund())).is_empty()
	return host


# Kontor, Investieren, „Kai kaufen“, Hafen, „Weiter“, „Kaufen“: ein Eingriff über den Weg des Spielers. Die Antwort des
# Journals steht danach noch aus.
func _kai_kaufen_tippen(host: Host) -> void:
	var o: Oberflaeche = host.start_ergebnis().oberflaeche.oberflaeche
	o._kontor_oeffnen()
	o._kontor_eintrag(Kontor.EINTRAG_INVESTIEREN)
	var k: EoInvestierenBlattKnoten = o.inhalt_knoten() as EoInvestierenBlattKnoten
	k.knopf(EoInvestierenBlattKnoten.T_KAI_KAUFEN).pressed.emit()
	var hafen: int = (o.investieren_blatt().eintraege()["waehlbar"] as PackedInt64Array)[0]
	o._auf_treffer(Karte.TREFFER_HAFEN, PackedInt64Array([hafen]), Vector2.ZERO)
	k.knopf(EoInvestierenBlattKnoten.T_WEITER).pressed.emit()
	k.knopf(EoInvestierenBlattKnoten.T_KAUFEN).pressed.emit()


func _nachweis(host: Host) -> Nachweis:
	return host.start_ergebnis().kern.get(&"_nachweis") as Nachweis


func _kauf(host: Host) -> LogEintrag:
	for le: LogEintrag in host.start_ergebnis().kern.lesesicht_register().log_lesen(0, LOG_MAX):
		if le.art == Investitionen.ART_KAI_KAUFEN and le.besitzer == KommandoDienst.BESITZER_SPIELER:
			return le
	return null


func _bis_kauf(host: Host) -> void:
	for _i: int in MAX_SCHRITTE:
		if _kauf(host) != null:
			return
		await _bild()


# Rückt die Uhr vor und rechnet ohne Bilder, bis der Kern sie erreicht hat.
func _rechnen(host: Host, sekunden: int) -> void:
	_uhr_s += sekunden
	var kern: Kern = host.start_ergebnis().kern
	for _i: int in MAX_SCHEIBEN:
		_adapter.vorruecken(VERZUG_MS)
		kern.bild()
		if kern.zustand() == KernZustand.LIVE and kern.spielzeit_s() == _uhr_s and not kern.arbeit_offen():
			break
	assert_int(kern.spielzeit_s()).is_equal(_uhr_s)


# Zwischenstand, Fenster und Nachweis kennen den Eingriff zur selben Spielzeit.
func _fenster_pruefen(host: Host, t_z: int, eingriff: int) -> void:
	var kern: Kern = host.start_ergebnis().kern
	assert_array(kern.kontroll_verwaltung().zwischenstand_zeiten()).is_equal([t_z])
	assert_bool(kern.fenster().ist_offen()).is_true()
	assert_int(kern.fenster().t_z()).is_equal(t_z)
	var eintrag: NachweisEintrag = _nachweis(host).eintrag_finden(eingriff)
	assert_object(eintrag).is_not_null()
	if eintrag != null:
		assert_int(eintrag.t_z).is_equal(t_z)


func _ergebnis_pruefen(host: Host, t_z: int, eingriff: int) -> int:
	_rechnen(host, host.start_ergebnis().fenster_max_s)
	_rechnen(host, 1)
	var eintrag: NachweisEintrag = _nachweis(host).eintrag_finden(eingriff)
	assert_object(eintrag).is_not_null()
	if eintrag == null:
		return -1
	assert_bool(_nachweis(host).fenster_freigegeben(t_z)).is_true()
	assert_bool(eintrag.fertig).is_true()
	assert_str(String(eintrag.grund)).is_empty()
	return eintrag.ergebnis


# Der Eingriff aus der Oberfläche trägt nach der späten Bestätigung Zwischenstand, `t_z` und Marke; am Fensterende steht
# ein ermitteltes Ergebnis. [param rueckstand_s]: So weit liegt die Uhr beim Tippen vor der Spielzeit.
func test_eingriff_aus_der_oberflaeche_ergibt_ein_ergebnis(rueckstand_s: int, _test_parameters := [[0], [3]]) -> void:
	var host: Host = await _gegruendet()
	_uhr_s += rueckstand_s
	_kai_kaufen_tippen(host)
	assert_object(_kauf(host)).override_failure_message("Journal antwortete sofort").is_null()

	await _bis_kauf(host)
	await _bild()

	var kauf: LogEintrag = _kauf(host)
	assert_int(kauf.eingriff_id).is_not_equal(Kennungen.KEIN_EINGRIFF)
	assert_int(kauf.zeit).is_equal(_uhr_s)
	assert_int(int(kauf.nutzdaten.get(ZwischenstandAblauf.NUTZ_MARKE, -1))).is_equal(host.start_ergebnis().fenster_max_s)
	_fenster_pruefen(host, kauf.zeit, kauf.eingriff_id)
	_ergebnis_pruefen(host, kauf.zeit, kauf.eingriff_id)


# Nach dem Neuladen ohne neuen Platz entsteht der Zwischenstand aus der Marke neu, und das Ergebnis ist dasselbe.
func test_nach_dem_neuladen_gilt_dasselbe_ergebnis() -> void:
	var erster: Host = await _gegruendet()
	_kai_kaufen_tippen(erster)
	await _bis_kauf(erster)
	var kauf: LogEintrag = _kauf(erster)
	var t_z: int = kauf.zeit
	var eingriff: int = kauf.eingriff_id
	await _schliessen(erster)

	var zweiter: Host = await _neu_laden()
	# Das Journal-Kommando wirkt als Letztes seiner Sekunde, also sobald die Uhr weiterrückt.
	_rechnen(zweiter, 1)
	_fenster_pruefen(zweiter, t_z, eingriff)
	var geladen: int = _ergebnis_pruefen(zweiter, t_z, eingriff)
	await _schliessen(zweiter)

	_adapter = FakeAdapter.new()
	_adapter.ist_app = true
	_uhr_s = UHR_START_S
	var durchgehend: Host = await _gegruendet()
	_kai_kaufen_tippen(durchgehend)
	await _bis_kauf(durchgehend)
	assert_int(geladen).is_equal(_ergebnis_pruefen(durchgehend, t_z, eingriff))


# Story spielstand/052: Verstecken und Schließen gleich nach dem Eingriff, dann zwei Tage Abwesenheit. Der Platz ist jünger
# als der Eingriff, die Wiedergabe legt den Zwischenstand also nicht neu an; er kommt aus seinem Datensatz.
func test_ergebnis_ueberlebt_schliessen_und_lange_abwesenheit(neuladen: int, _test_parameters := [[1], [2]]) -> void:
	var host: Host = await _gegruendet()
	_kai_kaufen_tippen(host)
	await _bis_kauf(host)
	await _bild()
	var kauf: LogEintrag = _kauf(host)
	for i: int in neuladen:
		_uhr_s += 1
		await _bild()
		host.start_ergebnis().kern.sichtbarkeit_setzen(false)
		for _j: int in MAX_SCHRITTE:
			_adapter.vorruecken(VERZUG_MS)
		await _schliessen(host)
		if i == neuladen - 1:
			_uhr_s += ABWESEND_S
		host = _hauptszene()
		await _bild()
		if i < neuladen - 1:
			await _bis_live(host)
	_rechnen(host, 1)
	var eintrag: NachweisEintrag = _nachweis(host).eintrag_finden(kauf.eingriff_id)
	assert_object(eintrag).is_not_null()
	if eintrag != null:
		assert_str(String(eintrag.grund)).is_empty()
		assert_bool(eintrag.fertig).is_true()


# Scheitert das Sichern, ändert der Eingriff nichts: kein Zwischenstand, kein Fenster.
func test_gescheitertes_sichern_hinterlaesst_kein_fenster() -> void:
	var host: Host = await _gegruendet()
	var kern: Kern = host.start_ergebnis().kern
	_adapter.standard_plan = FakeAdapter.Fehlerplan.neu(FakeAdapter.Modus.ONERROR, VERZUG_MS)
	var entschieden: Array[PruefErgebnis] = []
	kern.kommando_dienst().kommando_entschieden.connect(func(e: PruefErgebnis) -> void: entschieden.append(e))
	_kai_kaufen_tippen(host)
	for _i: int in MAX_SCHRITTE:
		if not entschieden.is_empty():
			break
		await _bild()

	assert_array(entschieden).has_size(1)
	assert_str(String(entschieden[0].grund)).is_equal(String(KommandoDienst.GRUND_NICHT_GESICHERT))
	assert_object(_kauf(host)).is_null()
	assert_array(kern.kontroll_verwaltung().zwischenstand_zeiten()).is_empty()
	assert_bool(kern.fenster().ist_offen()).is_false()
	assert_bool(kern.besuch().hat_eingriff()).is_false()


# Spielstand Regel 7 und 14 (Story spielstand/053): Plätze aus Live kürzen das Log nicht unter den Zwischenstand des
# Eingriffs; nach einem Absturz steht der Kauf noch im Log und sein Zwischenstand noch in der Verwaltung.
func test_plaetze_in_live_behalten_den_eingriff_im_log() -> void:
	var host: Host = await _gegruendet()
	_uhr_s += 5
	_kai_kaufen_tippen(host)
	await _bis_kauf(host)
	var index: int = _kauf(host).log_index
	for _i: int in 260:
		_uhr_s += 1
		await _bild()
	var zeiten: Array = host.start_ergebnis().kern.kontroll_verwaltung().zwischenstand_zeiten()
	assert_array(zeiten).is_not_empty()
	assert_int(host.start_ergebnis().kern.t_platz_ok_s()).is_greater(UHR_START_S + 200)
	await _schliessen(host)

	var zweiter: Host = _hauptszene()
	await _bis_live(zweiter)
	assert_object(_kauf(zweiter)).is_not_null()
	assert_int(_kauf(zweiter).log_index).is_equal(index)
	assert_array(zweiter.start_ergebnis().kern.kontroll_verwaltung().zwischenstand_zeiten()).is_equal(zeiten)


# Setzt die Schiffszahl der ersten Spielerlinie auf 0 und wartet auf die Annahme; liefert den Log-Eintrag.
func _schiffszahl_null(host: Host) -> LogEintrag:
	var kern: Kern = host.start_ergebnis().kern
	var netz: LiniennetzLesesicht = kern.lesesicht_register().sicht(&"liniennetz") as LiniennetzLesesicht
	var k: Kommando = Kommando.new()
	k.besitzer = KommandoDienst.BESITZER_SPIELER
	k.art = SchiffeApi.ART_SCHIFFSZAHL_SETZEN
	k.nutzdaten = {SchiffeApi.NUTZ_SOLL: 0, KommandoDienst.NUTZ_EINGRIFF: 1}
	for l: LiniennetzLesesicht.LinienSicht in netz.linien():
		if l.besitzer == KommandoDienst.BESITZER_SPIELER:
			k.nutzdaten[SchiffeApi.NUTZ_LINIE] = l.quelle
			break
	kern.zwischenstand_ablauf().senden(k, _uhr_s)
	for _i: int in MAX_SCHRITTE:
		for le: LogEintrag in kern.lesesicht_register().log_lesen(0, LOG_MAX):
			if le.art == k.art:
				return le
		await _bild()
	return null


# Ergebnis des Eingriffs, Stand der Kasse und Prüfsummen aller Systeme zwei Tage nach dem Kommando.
func _zwei_tage_spaeter(verstecken: bool) -> Dictionary:
	_adapter = FakeAdapter.new()
	_adapter.ist_app = true
	_uhr_s = UHR_START_S
	var host: Host = await _gegruendet()
	var le: LogEintrag = await _schiffszahl_null(host)
	assert_object(le).is_not_null()
	if verstecken:
		host.start_ergebnis().kern.sichtbarkeit_setzen(false)
		for _j: int in MAX_SCHRITTE:
			_adapter.vorruecken(VERZUG_MS)
		await _schliessen(host)
		_uhr_s += ABWESEND_S
		host = _hauptszene()
		await _bild()
		_rechnen(host, 1)
	else:
		_rechnen(host, ABWESEND_S)
		_rechnen(host, 1)
	var e: NachweisEintrag = _nachweis(host).eintrag_finden(le.eingriff_id)
	assert_bool(e != null and e.fertig and e.grund == &"").is_true()
	var stand: Dictionary = {"ergebnis": e.ergebnis, "teu": e.ergebnis_v, "ursache": e.ursache}
	var summen: Dictionary = {}
	for schreiber: AbschnittSchreiber in host.start_ergebnis().kern.abschnitte_schreiben(true):
		summen[String(schreiber.schluessel)] = hash(schreiber.werte())
	await _schliessen(host)
	return {"stand": stand, "summen": summen}


# Story simulationskern/075: Der Kontrollverlauf aus dem geladenen Datensatz rechnet mit seinen eigenen Systemen. Ergebnis
# und Welt gleichen dem Lauf ohne Verstecken und Neuladen.
func test_neuladen_aendert_weder_ergebnis_noch_welt() -> void:
	var offen: Dictionary = await _zwei_tage_spaeter(false)
	var geladen: Dictionary = await _zwei_tage_spaeter(true)
	assert_int(offen["stand"]["ergebnis"] as int).is_less(0)
	assert_dict(geladen["stand"]).is_equal(offen["stand"])
	for name: String in offen["summen"]:
		assert_int(geladen["summen"][name] as int).override_failure_message("Abschnitt %s weicht ab" % name) \
				.is_equal(offen["summen"][name] as int)


# Karte Regel 15 (EO Story 028): Die Ergebniskarte zur Kerbe nennt die Linie nach ihren Häfen und trägt ihren Takt, wie im
# Rückkehr-Blatt; nie die Kennung.
func test_karte_zur_kerbe_nennt_die_linie_nach_ihren_haefen() -> void:
	var host: Host = await _gegruendet()
	var le: LogEintrag = await _schiffszahl_null(host)
	_rechnen(host, ABWESEND_S)
	_rechnen(host, 1)
	var o: Oberflaeche = host.start_ergebnis().oberflaeche.oberflaeche
	var quelle: Callable = o.get(&"_ergebniskarten_quelle") as Callable
	var karten: Array = quelle.call(host.start_ergebnis().kern.lesesicht_port().snapshot(), PackedInt64Array([le.log_index]))
	assert_array(karten).has_size(1)
	var d: Ergebniskarte.Daten = karten[0] as Ergebniskarte.Daten
	assert_str(d.satz).contains(HostZeitrafferNamen.TRENNER_HAEFEN)
	assert_str(d.satz).not_contains(str(int(le.nutzdaten[SchiffeApi.NUTZ_LINIE])))
	assert_str(d.bezug_text).contains(HostZeitrafferNamen.TRENNER_HAEFEN).contains("Takt")
	assert_int(d.linie_id).is_equal(int(le.nutzdaten[SchiffeApi.NUTZ_LINIE]))
