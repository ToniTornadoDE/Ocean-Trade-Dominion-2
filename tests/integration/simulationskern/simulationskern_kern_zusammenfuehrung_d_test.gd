## Story 054 Teil D (AC-B8, AC-B15, AC-B17, AC-B21): Schalter `log_voll` aus den Einstellungen, Aufträge nach dem
## Laden, Prüfsummen-Sicht gegen Platz-Sicht, eine Formel für `log_beginn`, Laden und danach Sichern.
extends GdUnitTestSuite

const SCHLUESSEL_KOMMANDOS: StringName = &"wirtschaft"
const T_KOMMANDO: int = 30
const EINGRIFF: int = 5

var _sz: SzFabrik.SzAufbau
var _nachweis: TestNachweis


func before_test() -> void:
	_sz = SzFabrik.sz_bauen(SzFabrik.REGELDATEN_R2)
	_nachweis = TestNachweis.new()
	_sz.kern = _kern_bauen(KernEinstellungen.new())


func _kern_bauen(einstellungen: KernEinstellungen) -> Kern:
	var kern: Kern = Kern.new(_sz.uhr, _sz.scheibe, _sz.speicher, _sz.regeln, null, einstellungen)
	var roh: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(
			"res://tests/fixtures/simulationskern/kern_regeln.json")) as Dictionary
	assert_bool(kern.klasse_b_uebernehmen(roh["klasse_b"] as Dictionary)).is_true()
	kern.ereignisse_je_sekunde_setzen(7000)
	kern.kontroll_grenzen_setzen(2, 3)
	kern.nachweis_anmelden(_nachweis)
	var vorgaben: Dictionary = {_sz.termine.schluessel(): _sz.termine, _sz.ki.schluessel(): _sz.ki,
			SCHLUESSEL_KOMMANDOS: TestSystemKommandos.new(SCHLUESSEL_KOMMANDOS)}
	for system: Fachsystem in TestsystemeFabrik.testsysteme_alle(vorgaben):
		kern.modul_registrieren(system)
	assert_bool(kern.starten()).is_true()
	return kern


func _kommando(zeit_s: int) -> Kommando:
	var k: Kommando = Kommando.new()
	k.art = &"x"
	k.besitzer = KommandoDienst.BESITZER_SPIELER
	k.zeitstempel = zeit_s
	return k


# Platz mit gekürztem Log: die Indizes 2 und 3 stehen noch drin (log_beginn 2, log_ende 4).
func _stand() -> LadeStand:
	var stand: LadeStand = LadeStand.new()
	for modul: Fachsystem in _sz.kern.module_in_ordnung():
		var schreiber: AbschnittSchreiber = AbschnittSchreiber.new()
		schreiber.schluessel = modul.schluessel()
		schreiber.version = modul.version()
		modul.abschnitt_schreiben(schreiber)
		stand.abschnitte[String(modul.schluessel())] = LadeStand.Abschnitt.new(schreiber.version, schreiber.werte())
	stand.kopf.spielzeit_s = _sz.kern.spielzeit_s()
	stand.kopf.regeldaten_version = 2
	stand.kopf.journal_basis = 1
	stand.schlange = EreignisWarteschlange.new()
	stand.log_beginn = 2
	stand.log_ende = 4
	stand.log = [_kommando(1), _kommando(2)]
	return stand


# Bringt das Log des laufenden Kerns auf das Log-Ende des Standes (4), damit der Kern genau den Stand neu lädt,
# auf dem er läuft (AC-B6: Behalten der Verwaltung nur bei gleichem Verlauf).
func _log_wie_stand() -> void:
	_sz.kern._maschine_bauen()
	while _sz.kern._log.groesse() < 4:
		_sz.kern._log.anhaengen(Kommando.platzhalter_neu())


func _laden(stand: LadeStand) -> void:
	_sz.speicher.platz_schreiben({"x": [1]}, PlatzKopf.new())
	_sz.uhr.vorwaerts(60)
	assert_bool(_sz.kern.laden_starten(func() -> LadeStand: return stand)).is_true()


func _auftrag_anlegen(eingriff_log_index: int) -> void:
	var v: KernFork.Verlauf = KernFork.Verlauf.new()
	v.systeme = [KiStub.new(null)]
	v.schlange = EreignisWarteschlange.new()
	v.spielzeit = Spielzeit.new(T_KOMMANDO)
	v.fehler = Fehlerzaehler.new()
	v.besitz = Besitz.new()
	v.log = KommandoLog.new()
	v.zufall = ZufallZustand.new()
	v.lauf = EreignisLauf.new(v.schlange, v.spielzeit, v.fehler, v.systeme, 100)
	var verwaltung: KontrollVerwaltung = _sz.kern.kontroll_verwaltung()
	verwaltung.zwischenstand_anlegen(KernFork.erzeugen(&"kontrolle", KernFork.KEIN_ERSATZ, v), eingriff_log_index)
	var auftrag: KontrollAuftrag = KontrollAuftrag.new()
	auftrag.t_z = T_KOMMANDO
	auftrag.eingriff_id = EINGRIFF
	verwaltung.auftrag_ablegen(auftrag)


# AC-B8
func test_ac_b8_log_voll_steht_standardmaessig_aus() -> void:
	assert_bool(KernEinstellungen.new().log_voll).is_false()
	assert_bool(_sz.kern.log_voll).is_false()


# AC-B8
func test_ac_b8_golden_run_bau_setzt_log_voll_im_kern_und_friert_es_ein() -> void:
	var einstellungen: KernEinstellungen = KernEinstellungen.golden_run()
	assert_bool(einstellungen.testbau).is_true()
	var kern: Kern = _kern_bauen(einstellungen)
	assert_bool(kern.log_voll).is_true()
	einstellungen.log_voll = false
	assert_bool(einstellungen.log_voll).is_true()


# AC-B8: log_voll behält das geladene Log ab seinem ersten Eintrag, ohne den Schalter fällt es weg.
func test_ac_b8_log_voll_haelt_den_log_beginn_des_geladenen_standes() -> void:
	_sz.kern = _kern_bauen(KernEinstellungen.golden_run())
	_laden(_stand())
	assert_int(_sz.kern._log_beginn_bestimmen(4)).is_equal(2)


# AC-B17
func test_ac_b17_pruefsumme_haengt_nicht_an_log_beginn_und_log_ende() -> void:
	var vorher: Pruefsumme.Ergebnis = Pruefsumme.ueber_abschnitte(_sz.kern.abschnitte_schreiben())
	assert_bool(vorher.ok).is_true()
	_sz.kern._platz_log_ende = 9
	_sz.kern._platz_log_beginn = 4
	var nachher: Pruefsumme.Ergebnis = Pruefsumme.ueber_abschnitte(_sz.kern.abschnitte_schreiben())
	assert_int(nachher.wert).is_equal(vorher.wert)
	# Die Platz-Sicht trägt die Grenzen, die Prüfsumme der Platz-Sicht weicht deshalb ab; nur der Teil `kern`.
	var platz: Array[AbschnittSchreiber] = _sz.kern.abschnitte_schreiben(true)
	var ohne: Array[AbschnittSchreiber] = _sz.kern.abschnitte_schreiben()
	assert_array(platz[0].werte()).is_not_equal(ohne[0].werte())
	assert_int(KernAbschnitt.lesen(platz[0].werte()).log_ende).is_equal(9)
	assert_int(KernAbschnitt.lesen(platz[0].werte()).log_beginn).is_equal(4)
	assert_int(KernAbschnitt.lesen(ohne[0].werte()).log_ende).is_equal(-1)
	for i: int in range(1, platz.size()):
		assert_array(platz[i].werte()).is_equal(ohne[i].werte())


# AC-B17: Version 3; das Versionswort geht in die Prüfsumme, gepinnte Prüfsummen gibt es nicht.
func test_ac_b17_abschnitt_traegt_version_3() -> void:
	assert_int(KernAbschnitt.VERSION).is_equal(3)
	assert_int(_sz.kern.abschnitte_schreiben()[0].version).is_equal(3)


# AC-B21: eine Formel; der Spielstand-Journal und der Kern liefern dasselbe.
func test_ac_b21_formel_an_einer_stelle() -> void:
	var z: Array[int] = [7, 5]
	var a: Array[int] = [6]
	var alle: Array[int] = [7, 5, 6]
	assert_int(Journal.log_beginn(false, 9, z, a)).is_equal(KernAbschnitt.log_beginn_berechnen(false, 9, alle))
	assert_int(Journal.log_beginn(false, 9, z, a)).is_equal(5)
	assert_int(Journal.log_beginn(true, 9, z, a)).is_equal(0)
	assert_int(Journal.log_beginn(false, 9, [], [])).is_equal(9)
	assert_int(KernAbschnitt.log_beginn_berechnen(false, 9, alle, 6)).is_equal(6)
	assert_int(KernAbschnitt.log_beginn_berechnen(true, 9, alle, 6)).is_equal(6)
	assert_int(KernAbschnitt.log_beginn_berechnen(true, 4, alle, 6)).is_equal(4)


# AC-B15: Die Verwaltung bleibt beim Laden mit gleichen Regeldaten bestehen; gemeldet wird nur der Auftrag, der
# allein in den Fensterdaten des Nachweises steht.
func test_ac_b15_platz_version_2_laden_meldet_nur_auftraege_aus_den_fensterdaten_nicht_ermittelt() -> void:
	_log_wie_stand()
	_auftrag_anlegen(0)
	var verwaltung: KontrollVerwaltung = _sz.kern.kontroll_verwaltung()
	var stand: LadeStand = _stand()
	stand.fensterdaten = {"auftraege": [[T_KOMMANDO, EINGRIFF], [40, 6]]}
	_laden(stand)
	assert_array(_nachweis.zuruecksetzungen).is_equal([stand.fensterdaten])
	assert_array(_nachweis.nicht_ermittelt_aufrufe).is_equal([
		{"t_z": 40, "ohne_eingriff": 6, "grund": &"zwischenstand_fehlt"},
	])
	assert_object(_sz.kern.kontroll_verwaltung()).is_same(verwaltung)
	assert_int(verwaltung.offene_in_reihenfolge().size()).is_equal(1)


# AC-B15: Fensterdaten ohne Aufträge melden nichts; ein Auftrag der Verwaltung wird nicht verworfen.
func test_ac_b15_platz_version_2_fensterdaten_ohne_auftraege_melden_nichts() -> void:
	_log_wie_stand()
	_auftrag_anlegen(0)
	var stand: LadeStand = _stand()
	stand.fensterdaten = {"t_z": 30}
	_laden(stand)
	assert_int(_nachweis.nicht_ermittelt_aufrufe.size()).is_equal(0)
	assert_int(_sz.kern.kontroll_verwaltung().offene_in_reihenfolge().size()).is_equal(1)


# AC-B15: ein unlesbarer Eintrag zählt als Fehler und bricht das Laden nicht ab.
func test_ac_b15_platz_version_2_unlesbarer_auftrag_in_den_fensterdaten_zaehlt_als_fehler() -> void:
	var stand: LadeStand = _stand()
	stand.fensterdaten = {"auftraege": [[T_KOMMANDO], [40, 6]]}
	_laden(stand)
	assert_int(_sz.kern.fehler_wert()).is_greater(0)
	assert_int(_nachweis.nicht_ermittelt_aufrufe.size()).is_equal(1)


# AC-B21: Laden, dann Sichern, mit offenem Auftrag: log_beginn springt nicht auf log_ende.
func test_ac_b21_laden_dann_sichern_haelt_das_log_des_offenen_auftrags() -> void:
	_log_wie_stand()
	_auftrag_anlegen(3)
	assert_int(_sz.kern._log_beginn_bestimmen(4)).is_equal(3)
	_laden(_stand())
	assert_int(_sz.kern._log_beginn_bestimmen(4)).is_equal(3)


# AC-B21 Gegenprobe: ohne offenen Auftrag und ohne log_voll endet das Log am log_ende.
func test_ac_b21_ohne_auftrag_endet_das_log_am_log_ende() -> void:
	_laden(_stand())
	assert_int(_sz.kern._log_beginn_bestimmen(4)).is_equal(4)


# AC-B21: ein Auftrag, der nach dem Laden entsteht, hält sein Log fest, auch unter dem geladenen log_beginn.
func test_ac_b21_auftrag_nach_dem_laden_haelt_sein_log_fest() -> void:
	_laden(_stand())
	_auftrag_anlegen(3)
	assert_int(_sz.kern._log_beginn_bestimmen(4)).is_equal(3)
	_sz.kern.kontroll_verwaltung().versuch_beendet(T_KOMMANDO, EINGRIFF)
	assert_int(_sz.kern._log_beginn_bestimmen(4)).is_greater_equal(3)


# Spielstand: Fensterdaten und Platz-Version 3 laufen in den LadeStand.
func test_ac_b15_platz_version_2_spielstand_fuellt_fensterdaten_im_lade_stand() -> void:
	var ergebnis: LadePipeline.Ergebnis = LadePipeline.Ergebnis.new()
	ergebnis.platz = LadePipeline.GelesenerPlatz.new()
	ergebnis.migration = AbschnittMigration.Ergebnis.new()
	ergebnis.migration.abschnitte = {Kern.FENSTER_SCHLUESSEL: {"kern": [], "nachweis": {"auftraege": [[3, 4]]}}}
	var stand: LadeStand = Spielstand.new().lade_stand_bauen(ergebnis)
	assert_dict(stand.fensterdaten as Dictionary).is_equal({"auftraege": [[3, 4]]})
	ergebnis.migration.abschnitte = {}
	assert_object(Spielstand.new().lade_stand_bauen(ergebnis).fensterdaten).is_null()


# AC-B6 Gegenprobe: derselbe Stand, auf dem der Kern läuft, lässt Verwaltung und Auftrag stehen (is_same).
func test_ac_b6_derselbe_stand_behaelt_verwaltung_und_auftrag() -> void:
	_log_wie_stand()
	_auftrag_anlegen(0)
	var verwaltung: KontrollVerwaltung = _sz.kern.kontroll_verwaltung()
	_laden(_stand())
	assert_object(_sz.kern.kontroll_verwaltung()).is_same(verwaltung)
	assert_int(verwaltung.offene_in_reihenfolge().size()).is_equal(1)


# AC-B6 (simulationskern/071): Ein anderer Stand derselben Welt (hier: Log-Ende abweichend) baut die Verwaltung aus dem
# Platz (`fenster.kontrolle`); kein alter Zwischenstand bleibt (ohne Datensatz fehlt er, auch bei einem Import), kein
# log_start zeigt über das geladene Log-Ende, der Nachweis erhält zuruecksetzen und die Aufträge enden einmal.
func test_ac_b6_anderer_stand_baut_verwaltung_aus_dem_platz_ohne_alte_zwischenstaende() -> void:
	_log_wie_stand()
	_auftrag_anlegen(0)
	var verwaltung: KontrollVerwaltung = _sz.kern.kontroll_verwaltung()
	assert_int(verwaltung.zwischenstand_anzahl()).is_greater(0)
	var stand: LadeStand = _stand()
	stand.fensterdaten = {"auftraege": [[T_KOMMANDO, EINGRIFF]]}
	stand.fenster_kontrolle = verwaltung.verwaltung_lesen()
	stand.log_beginn = 1
	stand.log_ende = 3
	stand.log = [_kommando(1), _kommando(2)]
	_laden(stand)
	var neu: KontrollVerwaltung = _sz.kern.kontroll_verwaltung()
	assert_object(neu).is_not_same(verwaltung)
	assert_int(neu.zwischenstand_anzahl()).is_equal(0)
	assert_object(neu.auftrag_finden(T_KOMMANDO, EINGRIFF)).is_not_null()
	assert_str(String(neu.auftrag_finden(T_KOMMANDO, EINGRIFF).status)).is_equal("nicht_ermittelt")
	for start: int in neu.log_starts():
		assert_int(start).is_less_equal(stand.log_ende)
	assert_array(_nachweis.zuruecksetzungen).is_equal([stand.fensterdaten])
	assert_array(_nachweis.nicht_ermittelt_aufrufe).is_equal([
		{"t_z": T_KOMMANDO, "ohne_eingriff": EINGRIFF, "grund": &"zwischenstand_fehlt"},
	])


# AC-7 (071): Beim Laden mit anderer `regeldaten_version` löscht der Kern die Datensätze; der Grund bleibt
# `regeldaten_geaendert` (kein `zwischenstand_fehlt` für die Aufträge der alten Regeldaten).
func test_ac7_laden_mit_anderer_regeldaten_version_loescht_die_datensaetze() -> void:
	var kopf: PlatzKopf = PlatzKopf.new()
	_sz.speicher.zwischenstand_schreiben_in_scheiben(T_KOMMANDO, {"x": [1]}, kopf, 0)
	assert_bool(_sz.speicher.hat_zwischenstand(T_KOMMANDO)).is_true()
	var stand: LadeStand = _stand()
	stand.kopf.regeldaten_version = 99
	stand.zwischenstaende = {T_KOMMANDO: _sz.speicher.zwischenstand_bytes(T_KOMMANDO)}
	_laden(stand)
	assert_bool(_sz.speicher.hat_zwischenstand(T_KOMMANDO)).is_false()
