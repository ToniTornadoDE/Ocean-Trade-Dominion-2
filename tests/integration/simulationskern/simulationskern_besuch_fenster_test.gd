## Besuch und Fenster (Story 037): AC-40, AC-62, AC-63 und AC-67. Die Grenzwerte stammen aus
## `kern_regeln.json` (Klasse B); die Grenzfälle `besuch_pause_s` - 1 und `besuch_pause_s` sind je ein Fall.
extends GdUnitTestSuite

const T: int = 100000

var _a: FensterAufbau


func before_test() -> void:
	_a = FensterAufbau.bauen(T)


func _pause() -> int:
	return _a.b[&"besuch_pause_s"]


func _min() -> int:
	return _a.b[&"fenster_min_s"]


# Ein Besuch mit bestätigtem zuletzt_aktiv = T, dessen Fenster seit T offen ist.
func _besuch_mit_fenster() -> void:
	_a.besuch.laden(T, T)
	_a.fenster.anlegen(T, _a.b[&"fenster_max_s"])


func test_ac40_pause_minus_eins_setzt_denselben_besuch_fort_und_das_fenster_laeuft() -> void:
	_besuch_mit_fenster()
	var schreiben_vorher: int = _a.speicher.aufrufe(FakeSpeicher.Aufruf.KLEIN)
	assert_bool(_a.besuch.oeffnen_feststellen(T + _pause() - 1)).is_false()
	assert_int(_a.besuch.nummer()).is_equal(0)
	assert_bool(_a.fenster.ist_offen()).is_true()
	assert_int(_a.fenster.t_ende()).is_equal(-1)
	assert_int(_a.speicher.aufrufe(FakeSpeicher.Aufruf.KLEIN)).is_equal(schreiben_vorher)


func test_ac40_pause_beginnt_neuen_besuch_und_fenster_laeuft_vor_fenster_min_weiter() -> void:
	_besuch_mit_fenster()
	assert_bool(_a.besuch.oeffnen_feststellen(T + _pause())).is_true()
	assert_int(_a.besuch.nummer()).is_equal(1)
	assert_bool(_a.besuch.hat_eingriff()).is_false()
	assert_int(_a.speicher.klein_wert(Besuch.SCHLUESSEL)).is_equal(T + _pause())
	assert_bool(_a.fenster.oeffnen(T + _pause())).is_false()
	assert_int(_a.fenster.t_ende()).is_equal(-1)


func test_ac62_neuladen_pause_minus_eins_setzt_fort_und_pause_ist_oeffnen() -> void:
	var bestaetigt: int = T
	var kurz: Besuch = Besuch.new(_a.speicher, _pause(), _a.b[&"zuletzt_aktiv_takt_s"])
	kurz.laden(bestaetigt, bestaetigt)
	assert_bool(kurz.oeffnen_feststellen(bestaetigt + _pause() - 1)).is_false()
	assert_bool(kurz.hat_eingriff()).is_true()
	var lang: Besuch = Besuch.new(_a.speicher, _pause(), _a.b[&"zuletzt_aktiv_takt_s"])
	lang.laden(bestaetigt, bestaetigt)
	assert_bool(lang.oeffnen_feststellen(bestaetigt + _pause())).is_true()
	assert_bool(lang.hat_eingriff()).is_false()


func test_ac62_rueckstand_ohne_sichtbarkeitssignal_gilt_ab_pause_als_oeffnen() -> void:
	_a.besuch.laden(T)
	assert_bool(_a.besuch.oeffnen_feststellen(T + _pause() - 1)).is_false()
	assert_bool(_a.besuch.oeffnen_feststellen(T + _pause())).is_true()
	assert_int(_a.besuch.nummer()).is_equal(1)


func test_ac63_oeffnen_vor_fenster_min_laesst_das_fenster_weiterlaufen() -> void:
	_besuch_mit_fenster()
	assert_bool(_a.fenster.oeffnen(T + _min() - 1)).is_false()
	assert_int(_a.fenster.t_ende()).is_equal(-1)
	assert_array(_a.nachweis.aufrufe).is_empty()


func test_ac63_oeffnen_ab_fenster_min_endet_an_der_zielzeit_nach_bestaetigung() -> void:
	_besuch_mit_fenster()
	assert_bool(_a.fenster.oeffnen(T + _min())).is_true()
	assert_int(_a.fenster.t_ende()).is_equal(T + _min())
	assert_int(_a.speicher.klein_wert(Fenster.SCHLUESSEL_ZIELZEIT)).is_equal(T + _min())
	assert_array(_a.nachweis.aufrufe).contains_exactly(["zielzeit:%d" % (T + _min())])


func test_ac63_zielzeit_wird_erst_nach_der_bestaetigung_gemeldet() -> void:
	_besuch_mit_fenster()
	_a.speicher.modus_setzen(FakeSpeicher.Aufruf.KLEIN, FakeSpeicher.Modus.VERSPAETET)
	assert_bool(_a.fenster.oeffnen(T + _min())).is_true()
	assert_array(_a.nachweis.aufrufe).is_empty()
	_a.speicher.ausliefern()
	assert_array(_a.nachweis.aufrufe).contains_exactly(["zielzeit:%d" % (T + _min())])


func test_ac63_neuer_eingriff_vor_fenster_min_endet_das_fenster_zum_zeitpunkt_des_eingriffs() -> void:
	# Arrange: erster Besuch mit Eingriff bei T; zweiter Besuch beginnt vor fenster_min_s
	_a.besuch.oeffnen_feststellen(T)
	assert_bool(_a.zwischenstand.senden(FensterAufbau.kommando(true), T).angenommen).is_true()
	var spaeter: int = T + _pause()
	_a.zwischenstand.rechnen_bis(spaeter)
	assert_bool(_a.besuch.oeffnen_feststellen(spaeter)).is_true()
	assert_bool(_a.fenster.oeffnen(spaeter)).is_false()
	# Act
	assert_bool(_a.zwischenstand.senden(FensterAufbau.kommando(true), spaeter).angenommen).is_true()
	# Assert: Form (b) zum Zeitpunkt des Eingriffs, danach ein neues Fenster
	assert_bool(_a.nachweis.aufrufe.has("fensterende:%d:1" % spaeter)).is_true()
	assert_int(_a.fenster.t_z()).is_equal(spaeter)


func test_ac67_zweiter_eingriff_nach_neuladen_vor_dem_takt_gehoert_zum_selben_besuch() -> void:
	# Arrange: Öffnen nach langer Pause, dann der erste Eingriff; Platz vor dem Eingriff gesichert
	assert_bool(_a.besuch.oeffnen_feststellen(T)).is_true()
	var platz: KernFork = KernFork.erzeugen(&"platz", KernFork.KEIN_ERSATZ, _a.verlauf)
	var eingriff1: PruefErgebnis = _a.zwischenstand.senden(FensterAufbau.kommando(true), T)
	assert_bool(eingriff1.angenommen).is_true()
	# Act: Neuladen 30 s später (vor dem ersten Takt), Wiedergabe des Journal-Eintrags
	var neu: FensterAufbau = FensterAufbau.bauen_auf(platz.als_verlauf(), platz.kommandos as KommandoDienst, _a.speicher)
	var klein: int = _a.speicher.klein_wert(Besuch.SCHLUESSEL)
	neu.besuch.laden(klein)
	var eintrag: JournalWiedergabe.Eintrag = JournalWiedergabe.Eintrag.aus_kommando(
			eingriff1.log_index, 1, _a.verlauf.log.eintrag(eingriff1.log_index))
	assert_int(neu.zwischenstand.wiedergeben([eintrag], eingriff1.log_index, 1)).is_equal(1)
	neu.zwischenstand.rechnen_bis(T + 30)
	assert_bool(neu.besuch.oeffnen_feststellen(T + 30)).is_false()
	assert_bool(neu.zwischenstand.senden(FensterAufbau.kommando(true), T + 30).angenommen).is_true()
	# Assert: ein einziger Zwischenstand, das Fenster ist offen und beginnt bei T
	assert_int(neu.verwaltung.zwischenstand_anzahl()).is_equal(1)
	assert_bool(neu.fenster.ist_offen()).is_true()
	assert_int(neu.fenster.t_z()).is_equal(T)
	assert_int(neu.fenster.t_ende()).is_equal(-1)
