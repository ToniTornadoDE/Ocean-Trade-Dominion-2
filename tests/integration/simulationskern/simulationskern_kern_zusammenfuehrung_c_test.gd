## Story simulationskern/054 Teil C (S15-01c): AC-B14 (Vorprüfung eines Journal-Kommandos zur Laufzeit),
## AC-B16 (Quelle des Journal-Kommandos im Log), AC-B19 (atomares `klasse_b_uebernehmen`, Paare, Standard) und
## AC-B20 (Startfehler bei geänderter Version ohne Phasentabelle).
extends GdUnitTestSuite

const ART: StringName = TestSystemKommandos.ART_B
const SCHLUESSEL_KOMMANDOS: StringName = &"wirtschaft"
const SEKUNDE: int = 7


func _kommando(zeit_s: int, eingriff_id: int = 0) -> Kommando:
	var k: Kommando = Kommando.new()
	k.art = ART
	k.besitzer = KommandoDienst.BESITZER_SPIELER
	k.zeitstempel = zeit_s
	k.eingriff_id = eingriff_id
	return k


func _lauf(reihenfolge: Array[int], fehler: Fehlerzaehler = null) -> EreignisLauf:
	var systeme: Array[Fachsystem] = [TestSystemKommandos.new(SCHLUESSEL_KOMMANDOS)]
	var lauf: EreignisLauf = EreignisLauf.new(EreignisWarteschlange.new(), Spielzeit.new(0),
			fehler if fehler != null else Fehlerzaehler.new(), systeme, 100)
	lauf.kommando_haken_setzen(func(_k: Kommando, log_index: int, _z: int, _w: Wirkung) -> void:
		reihenfolge.append(log_index))
	return lauf


# AC-B14: Die Prüfung läuft erst beim Lauf; was zwischen Einreihen und Lauf kippt, zählt.
func test_journal_kommando_wird_erst_zur_laufzeit_geprueft() -> void:
	var reihenfolge: Array[int] = []
	var fehler: Fehlerzaehler = Fehlerzaehler.new()
	var lauf: EreignisLauf = _lauf(reihenfolge, fehler)
	var gueltig: Array[bool] = [true]
	lauf.journal_pruefung_setzen(func(_k: Kommando, _i: int) -> bool: return gueltig[0])
	assert_bool(lauf.kommando_einreihen(_kommando(SEKUNDE), 1, true)).is_true()
	assert_bool(lauf.kommando_einreihen(_kommando(SEKUNDE), 2, true)).is_true()
	gueltig[0] = false
	lauf.bis(SEKUNDE)
	assert_array(reihenfolge).is_empty()
	assert_int(fehler.wert).is_equal(0)


# AC-B14 Gegenprobe: Ein gültiges Journal-Kommando läuft; ein Kommando der Quelle 0 wird nie vorgeprüft.
func test_gueltiges_journal_kommando_laeuft_und_quelle_null_wird_nicht_geprueft() -> void:
	var reihenfolge: Array[int] = []
	var lauf: EreignisLauf = _lauf(reihenfolge)
	var geprueft: Array[int] = []
	lauf.journal_pruefung_setzen(func(_k: Kommando, i: int) -> bool:
		geprueft.append(i)
		return true)
	assert_bool(lauf.kommando_einreihen(_kommando(SEKUNDE), 1, true)).is_true()
	assert_bool(lauf.kommando_einreihen(_kommando(SEKUNDE), 2)).is_true()
	lauf.bis(SEKUNDE)
	assert_array(reihenfolge).is_equal([2, 1])
	assert_array(geprueft).is_equal([1])


# AC-B14: Das verworfene Kommando bleibt mit Index und Marke im Log; ein Replay aus dem Log überspringt es.
func test_verworfenes_kommando_bleibt_im_log_markiert_und_wirkt_im_replay_nicht() -> void:
	var log: KommandoLog = KommandoLog.new()
	var eintrag: Kommando = _kommando(SEKUNDE)
	log.anhaengen(eintrag)
	var reihenfolge: Array[int] = []
	var lauf: EreignisLauf = _lauf(reihenfolge)
	lauf.journal_pruefung_setzen(func(_k: Kommando, i: int) -> bool:
		log.eintrag(i).verworfen = true
		return false)
	assert_bool(lauf.kommando_einreihen(KommandoLog.kopiere_kommando(eintrag), 0, true)).is_true()
	eintrag.quelle = EreignisLauf.QUELLE_JOURNAL
	lauf.bis(SEKUNDE)
	assert_array(reihenfolge).is_empty()
	var baum: Array = log.als_wertbaum()
	assert_int(baum.size()).is_equal(1)
	var gelesen: Kommando = JournalWiedergabe.kommando_lesen(baum[0])
	assert_bool(gelesen.verworfen).is_true()
	var replay_reihenfolge: Array[int] = []
	var replay: EreignisLauf = _lauf(replay_reihenfolge)
	assert_bool(replay.kommando_einreihen(gelesen, 0)).is_true()
	replay.bis(SEKUNDE)
	assert_array(replay_reihenfolge).is_empty()


# AC-B16: Journal- und KI-Kommando derselben Sekunde; das Replay aus dem Log wiederholt die Reihenfolge.
func test_replay_aus_dem_log_haelt_die_reihenfolge_des_journal_kommandos() -> void:
	var original: Array[int] = []
	var lauf: EreignisLauf = _lauf(original)
	var journal: Kommando = _kommando(SEKUNDE)
	var ki: Kommando = _kommando(SEKUNDE)
	assert_bool(lauf.kommando_einreihen(journal, 1, true)).is_true()
	assert_bool(lauf.kommando_einreihen(ki, 2)).is_true()
	lauf.bis(SEKUNDE)
	assert_array(original).is_equal([2, 1])
	var log: KommandoLog = KommandoLog.new()
	log.anhaengen(Kommando.platzhalter_neu())
	log.anhaengen(journal)
	log.anhaengen(ki)
	var replay_reihenfolge: Array[int] = []
	var replay: EreignisLauf = _lauf(replay_reihenfolge)
	for zeile: Variant in log.als_wertbaum():
		var gelesen: Kommando = JournalWiedergabe.kommando_lesen(zeile)
		assert_bool(replay.kommando_einreihen(gelesen, (zeile as Dictionary)["index"] as int)).is_true()
	replay.bis(SEKUNDE)
	assert_array(replay_reihenfolge).is_equal(original)


# AC-B16 Gegenprobe: Ein Log ohne Journal-Kommando bekommt keine zusätzlichen Schlüssel.
func test_log_ohne_journal_kommando_traegt_keine_quelle() -> void:
	var log: KommandoLog = KommandoLog.new()
	log.anhaengen(_kommando(SEKUNDE))
	var zeile: Dictionary = log.als_wertbaum()[0] as Dictionary
	assert_bool(zeile.has("quelle")).is_false()
	assert_bool(zeile.has("verworfen")).is_false()


var _sz: SzFabrik.SzAufbau


func _kern_bauen(regeln: Regeldaten = null) -> Kern:
	var sz: SzFabrik.SzAufbau = SzFabrik.sz_bauen(SzFabrik.REGELDATEN_R2)
	_sz = sz
	var kern: Kern = Kern.new(sz.uhr, sz.scheibe, sz.speicher, regeln if regeln != null else sz.regeln, null,
			KernEinstellungen.new())
	var vorgaben: Dictionary = {sz.termine.schluessel(): sz.termine, sz.ki.schluessel(): sz.ki}
	for system: Fachsystem in TestsystemeFabrik.testsysteme_alle(vorgaben):
		kern.modul_registrieren(system)
	return kern


func _klasse_b() -> Dictionary:
	var roh: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(
			"res://tests/fixtures/simulationskern/kern_regeln.json")) as Dictionary
	return (roh["klasse_b"] as Dictionary).duplicate()


# AC-B19: ein halbes Paar ist ein Startfehler und lässt den Kern unverändert.
func test_halbes_paar_ist_startfehler_und_aendert_nichts() -> void:
	for fehlt: String in ["puffer_max", "ereignisse_pro_tag", "messschwelle_us", "c_max_us"]:
		var kern: Kern = _kern_bauen()
		var werte: Dictionary = _klasse_b()
		werte["puffer_max"] = "100"
		werte["ereignisse_pro_tag"] = "10"
		werte.erase(fehlt)
		assert_bool(kern.klasse_b_uebernehmen(werte)).is_false()
		assert_str(kern.startfehler()).contains(fehlt)
		assert_object(kern.kontroll_planer()).is_null()
		assert_int(kern.get(&"_puffer_max") as int).is_equal(0)
		assert_int(kern.get(&"_vorlauf_anteil") as int).is_equal(0)


# AC-B19: ein ungültiger Strom-Wert nach gültigen Fristen lässt keine Fristen und Planungswerte zurück.
func test_scheitern_der_strom_werte_uebernimmt_keine_fristen_und_planung() -> void:
	var kern: Kern = _kern_bauen()
	var werte: Dictionary = _klasse_b()
	werte["puffer_max"] = "abc"
	assert_bool(kern.klasse_b_uebernehmen(werte)).is_false()
	assert_object(kern.kontroll_planer()).is_null()
	assert_int(kern.get(&"_vorlauf_us") as int).is_equal(0)
	assert_int(kern.get(&"_besuch_pause_s") as int).is_equal(-1)


# AC-B19 Gegenprobe: vollständige Paare und ein Aufruf ohne beide Paare sind gültig.
func test_vollstaendige_und_fehlende_paare_sind_gueltig() -> void:
	var kern: Kern = _kern_bauen()
	var werte: Dictionary = _klasse_b()
	werte["puffer_max"] = "100"
	werte["ereignisse_pro_tag"] = "10"
	assert_bool(kern.klasse_b_uebernehmen(werte)).is_true()
	assert_int(kern.get(&"_puffer_max") as int).is_equal(100)
	var ohne: Kern = _kern_bauen()
	var ohne_werte: Dictionary = _klasse_b()
	ohne_werte.erase("c_max_us")
	ohne_werte.erase("messschwelle_us")
	assert_bool(ohne.klasse_b_uebernehmen(ohne_werte)).is_true()
	assert_object(ohne.get(&"_sonde")).is_null()


# AC-B19: Ein fehlendes `kontroll_anteil_min` gilt als 25 (GDD), die übrigen Planungswerte als 0.
func test_fehlender_kontroll_anteil_min_gilt_als_standard() -> void:
	var kern: Kern = _kern_bauen()
	var werte: Dictionary = _klasse_b()
	werte.erase("kontroll_anteil_min")
	assert_bool(kern.klasse_b_uebernehmen(werte)).is_true()
	assert_int(kern.get(&"_kontroll_anteil_min") as int).is_equal(Kern.KONTROLL_ANTEIL_MIN_STANDARD)
	assert_int(Kern.KONTROLL_ANTEIL_MIN_STANDARD).is_equal(25)


# AC-B19: Ein Aufruf nach dem Aufbau der Teile verdrahtet Planer und Vorlauf mit den neuen Werten neu.
func test_aufruf_nach_dem_aufbau_verdrahtet_den_planer_neu() -> void:
	var kern: Kern = _kern_bauen()
	assert_bool(kern.klasse_b_uebernehmen(_klasse_b())).is_true()
	assert_bool(kern.starten()).is_true()
	assert_object(kern.zwischenstand_ablauf()).is_not_null()
	var alter_planer: Object = kern.get(&"_rechen_planer")
	assert_object(alter_planer).is_not_null()
	var geaendert: Dictionary = _klasse_b()
	geaendert["vorlauf_anteil"] = "10"
	assert_bool(kern.klasse_b_uebernehmen(geaendert)).is_true()
	assert_object(kern.get(&"_rechen_planer")).is_not_same(alter_planer)
	assert_int(kern.get(&"_vorlauf_anteil") as int).is_equal(10)


func _platz(version: int, kern: Kern) -> LadeStand:
	var stand: LadeStand = LadeStand.new()
	for modul: Fachsystem in kern.module_in_ordnung():
		var schreiber: AbschnittSchreiber = AbschnittSchreiber.new()
		schreiber.schluessel = modul.schluessel()
		schreiber.version = modul.version()
		modul.abschnitt_schreiben(schreiber)
		stand.abschnitte[String(modul.schluessel())] = LadeStand.Abschnitt.new(schreiber.version, schreiber.werte())
	stand.kopf.spielzeit_s = 0
	stand.kopf.regeldaten_version = version
	stand.kopf.journal_basis = 1
	var schlange: EreignisWarteschlange = EreignisWarteschlange.new()
	var ereignis: Ereignis = Ereignis.new()
	ereignis.art = &"ki_zug"
	ereignis.zeit = 40
	assert_bool(schlange.planen(ereignis, 60, Fehlerzaehler.new())).is_true()
	stand.schlange = schlange
	return stand


# AC-B20: geänderte Version, leere Phasentabelle: Startfehler, das Laden scheitert und ändert nichts.
func test_geaenderte_version_ohne_phasentabelle_ist_startfehler() -> void:
	var kern: Kern = _kern_bauen(Regeldaten.new(2, null, {}))
	assert_bool(kern.klasse_b_uebernehmen(_klasse_b())).is_true()
	assert_bool(kern.starten()).is_true()
	var stand: LadeStand = _platz(1, kern)
	_sz.speicher.platz_schreiben({"x": [1]}, PlatzKopf.new())
	assert_bool(kern.laden_starten(func() -> LadeStand: return stand)).is_true()
	assert_str(kern.startfehler()).contains("Ereignisphasen")
	assert_str(String(kern.lade_grund())).is_equal("phasen_fehlen")
	assert_int(kern.warteschlange().groesse()).is_equal(0)


# AC-B20 Gegenprobe: gleiche Version ohne Phasentabelle ist kein Fehler.
func test_gleiche_version_ohne_phasentabelle_laedt() -> void:
	var kern: Kern = _kern_bauen(Regeldaten.new(2, null, {}))
	assert_bool(kern.klasse_b_uebernehmen(_klasse_b())).is_true()
	assert_bool(kern.starten()).is_true()
	var stand: LadeStand = _platz(2, kern)
	_sz.speicher.platz_schreiben({"x": [1]}, PlatzKopf.new())
	assert_bool(kern.laden_starten(func() -> LadeStand: return stand)).is_true()
	assert_str(kern.startfehler()).is_empty()
	assert_int(kern.warteschlange().groesse()).is_equal(1)
