## Story 041: Geänderte Regeldaten beim Laden (AC-47, AC-69; GDD Edge Case "andere Regeldaten").
## Der Platz stammt aus R1 (Version 1), der Kern lädt mit R2 (Version 2, ki_zug in Phase 61). Jeder Teilfall
## hat eine Gegenprobe: derselbe Platz mit Version 2 ändert nichts.
extends GdUnitTestSuite

const ABWESENHEIT_S: int = 60
const T_EREIGNIS: int = 40
const T_KOMMANDO: int = 30
const SCHLUESSEL_KOMMANDOS: StringName = &"wirtschaft"
const EINGRIFF: int = 5

var _sz: SzFabrik.SzAufbau
var _nachweis: TestNachweis
var _kommandos: TestSystemKommandos


func before_test() -> void:
	_sz = SzFabrik.sz_bauen(SzFabrik.REGELDATEN_R2)
	_nachweis = TestNachweis.new()
	_kommandos = TestSystemKommandos.new(SCHLUESSEL_KOMMANDOS)
	_sz.kern = Kern.new(_sz.uhr, _sz.scheibe, _sz.speicher, _sz.regeln, null, KernEinstellungen.new())
	var klasse_b: Dictionary = SzFabrik.klasse_b_lesen(SzFabrik.KERN_REGELN)
	_sz.kern.rueckstand_max_setzen(klasse_b[&"live_rueckstand_max_s"] as int)
	_sz.kern.nachhol_sicherung_setzen(klasse_b[&"nachhol_sicherung_s"] as int)
	_sz.kern.ereignisse_je_sekunde_setzen(7000)
	var roh: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(
			"res://tests/fixtures/simulationskern/kern_regeln.json")) as Dictionary
	assert_bool(_sz.kern.klasse_b_uebernehmen(roh["klasse_b"] as Dictionary)).is_true()
	_sz.kern.kontroll_grenzen_setzen(2, 3)
	_sz.kern.nachweis_anmelden(_nachweis)
	var vorgaben: Dictionary = {_sz.termine.schluessel(): _sz.termine, _sz.ki.schluessel(): _sz.ki,
			SCHLUESSEL_KOMMANDOS: _kommandos}
	for system: Fachsystem in TestsystemeFabrik.testsysteme_alle(vorgaben):
		_sz.kern.modul_registrieren(system)
	assert_str(_sz.kern.startfehler()).is_empty()
	assert_bool(_sz.kern.starten()).is_true()


func _kommando(art: StringName, zeit_s: int, eingriff_id: int = 0) -> Kommando:
	var k: Kommando = Kommando.new()
	k.art = art
	k.besitzer = KommandoDienst.BESITZER_SPIELER
	k.zeitstempel = zeit_s
	k.eingriff_id = eingriff_id
	return k


func _ereignis(art: StringName, zeit_s: int, nummer: int) -> Ereignis:
	var e: Ereignis = Ereignis.new()
	e.art = art
	e.zeit = zeit_s
	e.nummer = nummer
	return e


# Platz bei Spielzeit 0 aus R1 mit zwei wartenden Ereignissen (ki_zug Phase 60, test_zug Phase 10).
func _stand(version: int, eintraege: Array[JournalWiedergabe.Eintrag] = []) -> LadeStand:
	var stand: LadeStand = LadeStand.new()
	for modul: Fachsystem in _sz.kern.module_in_ordnung():
		var schreiber: AbschnittSchreiber = AbschnittSchreiber.new()
		schreiber.schluessel = modul.schluessel()
		schreiber.version = modul.version()
		modul.abschnitt_schreiben(schreiber)
		stand.abschnitte[String(modul.schluessel())] = LadeStand.Abschnitt.new(schreiber.version, schreiber.werte())
	stand.kopf.spielzeit_s = 0
	stand.kopf.regeldaten_version = version
	stand.kopf.journal_basis = 1
	var schlange: EreignisWarteschlange = EreignisWarteschlange.new()
	var fehler: Fehlerzaehler = Fehlerzaehler.new()
	assert_bool(schlange.planen(_ereignis(KiStub.ART_ZUG, T_EREIGNIS, 0), 60, fehler)).is_true()
	assert_bool(schlange.planen(_ereignis(&"test_zug", T_EREIGNIS, 1), 10, fehler)).is_true()
	stand.schlange = schlange
	stand.eintraege = eintraege
	return stand


func _laden(stand: LadeStand) -> void:
	_sz.speicher.platz_schreiben({"x": [1]}, PlatzKopf.new())
	_sz.uhr.vorwaerts(ABWESENHEIT_S)
	assert_bool(_sz.kern.laden_starten(func() -> LadeStand: return stand)).is_true()


# Zwischenstand mit offenem Auftrag, wie ihn der R1-Lauf in der Verwaltung hielt.
func _auftrag_vorbereiten() -> void:
	var v: KernFork.Verlauf = KernFork.Verlauf.new()
	var ki: KiStub = KiStub.new(null)
	v.systeme = [ki]
	v.schlange = EreignisWarteschlange.new()
	v.spielzeit = Spielzeit.new(T_KOMMANDO)
	v.fehler = Fehlerzaehler.new()
	v.besitz = Besitz.new()
	v.log = KommandoLog.new()
	v.zufall = ZufallZustand.new()
	v.lauf = EreignisLauf.new(v.schlange, v.spielzeit, v.fehler, v.systeme, 100)
	var verwaltung: KontrollVerwaltung = _sz.kern.kontroll_verwaltung()
	verwaltung.zwischenstand_anlegen(KernFork.erzeugen(&"kontrolle", KernFork.KEIN_ERSATZ, v), 0)
	var auftrag: KontrollAuftrag = KontrollAuftrag.new()
	auftrag.t_z = T_KOMMANDO
	auftrag.eingriff_id = EINGRIFF
	verwaltung.auftrag_ablegen(auftrag)
	assert_int(verwaltung.zwischenstand_anzahl()).is_equal(1)
	assert_int(verwaltung.offene_in_reihenfolge().size()).is_equal(1)


# AC-47
func test_geaenderte_phase_gibt_der_warteschlange_neue_schluessel() -> void:
	_laden(_stand(1))
	var phasen: PackedInt64Array = _sz.kern.warteschlange().phasen()
	assert_array(Array(phasen)).is_equal([10, 61])
	assert_int(_sz.kern.warteschlange().groesse()).is_equal(2)


# AC-47 Gegenprobe
func test_gleiche_regeldaten_lassen_die_schluessel_der_warteschlange_unveraendert() -> void:
	_laden(_stand(2))
	assert_array(Array(_sz.kern.warteschlange().phasen())).is_equal([10, 60])


# AC-47
func test_geaenderte_regeldaten_verwerfen_zwischenstand_und_melden_den_eingriff_nicht_ermittelt() -> void:
	_auftrag_vorbereiten()
	_laden(_stand(1))
	assert_int(_sz.kern.kontroll_verwaltung().zwischenstand_anzahl()).is_equal(0)
	assert_int(_sz.kern.kontroll_verwaltung().offene_in_reihenfolge().size()).is_equal(0)
	assert_array(_nachweis.nicht_ermittelt_aufrufe).is_equal(
			[{"t_z": T_KOMMANDO, "ohne_eingriff": EINGRIFF, "grund": &"regeldaten_geaendert"}])


# AC-47 Gegenprobe
func test_gleiche_regeldaten_melden_nichts_und_verwerfen_nichts() -> void:
	_auftrag_vorbereiten()
	_laden(_stand(2))
	assert_array(_nachweis.nicht_ermittelt_aufrufe).is_empty()
	assert_int(_sz.kern.fehler_wert()).is_equal(0)


# AC-47: R2 gilt beim Nachholen; ki_zug läuft nach test_zug derselben Sekunde.
func test_nachholen_arbeitet_die_neuen_schluessel_ab() -> void:
	_laden(_stand(1))
	assert_bool(_sz.kern.auf_zielzeit_vorruecken()).is_true()
	assert_int(_sz.kern.warteschlange().groesse()).is_equal(0)
	assert_int(_sz.kern.fehler_wert()).is_equal(0)


# AC-69: neue Log-Indizes ab dem Log-Ende, der Eintrag mit Lücke im Index wirkt trotzdem; Letzter seiner Sekunde.
func test_journal_eintrag_mit_altem_index_erhaelt_neuen_index_und_wirkt_nach_den_ereignissen() -> void:
	var eintraege: Array[JournalWiedergabe.Eintrag] = [
		JournalWiedergabe.Eintrag.aus_kommando(7, 1, _kommando(TestSystemKommandos.ART_B, T_EREIGNIS)),
	]
	_laden(_stand(1, eintraege))
	assert_bool(_sz.kern.auf_zielzeit_vorruecken()).is_true()
	assert_int(_kommandos.angewendet_anzahl).is_equal(1)
	assert_int(_sz.kern.fehler_wert()).is_equal(0)
	assert_int(_nachweis.nicht_ermittelt_aufrufe.size()).is_equal(0)


# AC-69 Gegenprobe: gleiche Regeldaten, der Eintrag mit Lücke stoppt die Wiedergabe.
func test_gleiche_regeldaten_stoppen_bei_luecke_im_journal_index() -> void:
	var eintraege: Array[JournalWiedergabe.Eintrag] = [
		JournalWiedergabe.Eintrag.aus_kommando(7, 1, _kommando(TestSystemKommandos.ART_B, T_EREIGNIS)),
	]
	_laden(_stand(2, eintraege))
	assert_bool(_sz.kern.auf_zielzeit_vorruecken()).is_true()
	assert_int(_kommandos.angewendet_anzahl).is_equal(0)


# AC-69: ein Kommando, das unter den neuen Regeln abgelehnt wird, entfällt; E bleibt, Eingriff nicht ermittelt.
func test_ungueltiges_kommando_wird_verworfen_ohne_fehlerzaehler_und_meldet_den_eingriff() -> void:
	var eintraege: Array[JournalWiedergabe.Eintrag] = [
		JournalWiedergabe.Eintrag.aus_kommando(5, 1, _kommando(TestSystemKommandos.ART_A, T_KOMMANDO, EINGRIFF)),
		JournalWiedergabe.Eintrag.aus_kommando(6, 1, _kommando(TestSystemKommandos.ART_B, T_KOMMANDO + 1)),
	]
	_laden(_stand(1, eintraege))
	assert_bool(_sz.kern.auf_zielzeit_vorruecken()).is_true()
	assert_int(_kommandos.angewendet_anzahl).is_equal(1)
	assert_int(_sz.kern.fehler_wert()).is_equal(0)
	assert_array(_nachweis.nicht_ermittelt_aufrufe).is_equal(
			[{"t_z": T_KOMMANDO, "ohne_eingriff": EINGRIFF, "grund": &"regeldaten_geaendert"}])


# AC-69: Art unbekannt unter den neuen Regeldaten, gleiche Folge.
func test_unbekannte_kommandoart_wird_verworfen_ohne_fehlerzaehler() -> void:
	var eintraege: Array[JournalWiedergabe.Eintrag] = [
		JournalWiedergabe.Eintrag.aus_kommando(5, 1, _kommando(&"entfallene_art", T_KOMMANDO, EINGRIFF)),
	]
	_laden(_stand(1, eintraege))
	assert_bool(_sz.kern.auf_zielzeit_vorruecken()).is_true()
	assert_int(_sz.kern.fehler_wert()).is_equal(0)
	assert_int(_nachweis.nicht_ermittelt_aufrufe.size()).is_equal(1)


# AC-B5 (a): Regeldaten liefern die Phasen; ungültige Einträge entfallen, 255 gehört den Kommandos.
func test_regeldaten_liefern_nur_gueltige_phasen_als_kopie() -> void:
	var regeln: Regeldaten = Regeldaten.new(3, null, {&"a": 5, &"b": 255, &"c": -1, "d": 3, &"e": 254})
	assert_dict(regeln.ereignisphasen()).is_equal({&"a": 5, &"e": 254})
	regeln.ereignisphasen()[&"a"] = 9
	assert_int(regeln.ereignisphasen()[&"a"] as int).is_equal(5)
	assert_dict(Regeldaten.new().ereignisphasen()).is_empty()


# AC-B5 (b): unveränderte Version gibt die Fensterdaten weiter.
func test_gleiche_regeldaten_geben_die_fensterdaten_an_den_nachweis() -> void:
	var stand: LadeStand = _stand(2)
	stand.fensterdaten = {"t_z": 30}
	_laden(stand)
	assert_array(_nachweis.zuruecksetzungen).is_equal([{"t_z": 30}])


# AC-B5 (b), geändert durch nachweis/028 (2026-12-20): Auch eine geänderte Version gibt die Fensterdaten weiter.
# Freigegebene Fenster behalten ihre Ergebnisse, offene Aufträge meldet der Kern danach als „nicht ermittelt“
# (ADR-0006: nach dem Laden `zuruecksetzen(fensterdaten)`; Nachweis Regel 12).
func test_geaenderte_regeldaten_geben_die_fensterdaten_an_den_nachweis() -> void:
	var stand: LadeStand = _stand(1)
	stand.fensterdaten = {"t_z": 30}
	_laden(stand)
	assert_array(_nachweis.zuruecksetzungen).is_equal([{"t_z": 30}])


# AC-B5 (c): ein verworfenes Kommando nennt das t_z seines Fensters (erster Eingriff), nicht den Zeitstempel.
func test_verworfenes_kommando_nennt_das_t_z_des_fensters() -> void:
	var eintraege: Array[JournalWiedergabe.Eintrag] = [
		JournalWiedergabe.Eintrag.aus_kommando(5, 1, _kommando(TestSystemKommandos.ART_B, T_KOMMANDO, EINGRIFF)),
		JournalWiedergabe.Eintrag.aus_kommando(6, 1, _kommando(TestSystemKommandos.ART_A, T_KOMMANDO + 5, EINGRIFF + 1)),
	]
	_laden(_stand(1, eintraege))
	assert_bool(_sz.kern.auf_zielzeit_vorruecken()).is_true()
	assert_array(_nachweis.nicht_ermittelt_aufrufe).is_equal(
			[{"t_z": T_KOMMANDO, "ohne_eingriff": EINGRIFF + 1, "grund": &"regeldaten_geaendert"}])


# AC-B5 (e): ein Journal-Kommando läuft nach einem Kommando derselben Sekunde mit höherem Log-Index.
func test_journal_kommando_laeuft_nach_kommando_mit_hoeherem_index() -> void:
	var reihenfolge: Array[int] = []
	var haken: Callable = func(_k: Kommando, log_index: int, _z: int, _w: Wirkung) -> void:
		reihenfolge.append(log_index)
	var systeme: Array[Fachsystem] = [TestSystemKommandos.new(SCHLUESSEL_KOMMANDOS)]
	var lauf: EreignisLauf = EreignisLauf.new(EreignisWarteschlange.new(), Spielzeit.new(0), Fehlerzaehler.new(),
			systeme, 100)
	lauf.kommando_haken_setzen(haken)
	assert_bool(lauf.kommando_einreihen(_kommando(TestSystemKommandos.ART_B, 7), 1, true)).is_true()
	assert_bool(lauf.kommando_einreihen(_kommando(TestSystemKommandos.ART_B, 7), 2)).is_true()
	assert_bool(lauf.kommando_einreihen(_kommando(TestSystemKommandos.ART_B, 7), 3)).is_true()
	lauf.bis(7)
	assert_array(reihenfolge).is_equal([2, 3, 1])
