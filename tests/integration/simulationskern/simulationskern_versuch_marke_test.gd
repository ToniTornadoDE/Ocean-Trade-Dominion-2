## Story simulationskern/072: Ein Kontrollversuch zählt erst mit bestätigter Marke in `klein` (ADR-0015 Lücke 4, Regel 3).
## AC-1 bis AC-5 an der [KontrollVerwaltung] mit [FakeSpeicher], AC-6 am echten [Kern].
extends GdUnitTestSuite

const T: int = 100
const SEED: int = 4242
const PHASE_ZUG: int = 10
const ART_AKTION: StringName = &"test_aktion"
const SCHLUESSEL_WIRTSCHAFT: StringName = &"wirtschaft"
const VERSUCHE_MAX: int = 3
const ABWESENHEIT_S: int = 3600


## Testsystem: jede Aktion ist gültig und erhöht den Zustandswert um 1.
class Aktor extends TestSystemBasis:
	func _init() -> void:
		super._init(SCHLUESSEL_WIRTSCHAFT)

	func kommandoarten() -> Array[StringName]:
		return [ART_AKTION]

	func kommando_anwenden(_kommando: Kommando) -> Wirkung:
		zustandswert += 1
		return Wirkung.new()

	func kopieren() -> Fachsystem:
		var kopie: Aktor = Aktor.new()
		kopie.zustandswert = zustandswert
		return kopie


## Nachweis-Spion für den echten Kern: ein Auftrag je Eingriff.
class Spion extends TestNachweis:
	func kommando_angenommen(_kommando: Kommando, log_index: int, zeit: int, _wirkung: Wirkung, _sichten: LesesichtRegister) -> Array[KontrollAuftrag]:
		var liste: Array[KontrollAuftrag] = []
		var auftrag: KontrollAuftrag = KontrollAuftrag.new()
		auftrag.t_z = zeit
		auftrag.eingriff_id = log_index + 1
		liste.append(auftrag)
		return liste


## Nachweis, der bei `kontrolle_gestartet` die gerade stehende Marke ins Protokoll schreibt.
class MarkeLeser extends TestNachweis:
	var _speicher: FakeSpeicher
	var _protokoll: Array[String]

	func _init(speicher: FakeSpeicher, protokoll: Array[String]) -> void:
		_speicher = speicher
		_protokoll = protokoll

	func kontrolle_gestartet(_t_z: int, _ohne_eingriff: int, _versuch: int) -> void:
		var marke: Array[int] = _speicher.kontroll_marke()
		_protokoll.append("gestartet mit Marke %d" % (marke[2] if marke.size() == 3 else 0))


var _v: KernFork.Verlauf
var _dienst: KommandoDienst
var _ki: KiStub
var _nachweis: TestNachweis
var _speicher: FakeSpeicher
var _verwaltung: KontrollVerwaltung
var _log: KommandoLog


func before_test() -> void:
	_nachweis = TestNachweis.new()
	_speicher = FakeSpeicher.new()
	_verwaltung = KontrollVerwaltung.new(2, VERSUCHE_MAX, _nachweis, _speicher)
	_verlauf_bauen()


func _verlauf_bauen() -> void:
	_v = KernFork.Verlauf.new()
	_ki = KiStub.new(null)
	_v.systeme = [Aktor.new(), _ki]
	_v.schlange = EreignisWarteschlange.new()
	_v.spielzeit = Spielzeit.new(T)
	_v.fehler = Fehlerzaehler.new()
	_v.besitz = Besitz.new()
	_v.log = KommandoLog.new()
	_v.zufall = ZufallZustand.new()
	_v.welt_seed = SEED
	_v.lauf = EreignisLauf.new(_v.schlange, _v.spielzeit, _v.fehler, _v.systeme, 100)
	_dienst = KommandoDienst.new(_v.systeme, _v.lauf, _v.spielzeit, _v.besitz, _v.log, _v.fehler)
	_ki.port_setzen(_dienst)
	_log = _v.log


# Legt Zwischenstand und fälligen Auftrag an und gibt den Auftrag zurück.
func _auftrag_anlegen() -> KontrollAuftrag:
	var k: Kommando = Kommando.new()
	k.art = ART_AKTION
	k.besitzer = KommandoDienst.BESITZER_SPIELER
	k.nutzdaten[KommandoDienst.NUTZ_EINGRIFF] = true
	assert_bool(_dienst.kommando_senden(k).angenommen).is_true()
	_verwaltung.zwischenstand_anlegen(KernFork.erzeugen(&"kontrolle", KernFork.KEIN_ERSATZ, _v), _log.groesse())
	var auftrag: KontrollAuftrag = KontrollAuftrag.new()
	auftrag.t_z = T
	auftrag.eingriff_id = 1
	auftrag.kommando_art = ART_AKTION
	auftrag.halt = HaltMarke.new()
	auftrag.halt.t_s = T + 50
	_verwaltung.auftrag_ablegen(auftrag)
	return auftrag


# AC-1: Die Marke trägt den neuen Zählerstand; der Verlauf startet nach "ok", `kontrolle_gestartet` kommt danach.
func test_ac1_marke_mit_neuem_zaehlerstand_dann_verlauf() -> void:
	var auftrag: KontrollAuftrag = _auftrag_anlegen()
	var verlauf: Kontrollverlauf = _verwaltung.versuch_starten(auftrag.t_z, auftrag.eingriff_id, _log)
	assert_int(_speicher.aufrufe(FakeSpeicher.Aufruf.MARKE)).is_equal(1)
	assert_array(_speicher.kontroll_marke()).is_equal([auftrag.t_z, auftrag.eingriff_id, 1])
	assert_object(verlauf).is_not_null()
	assert_int(auftrag.versuche).is_equal(1)
	assert_int(_nachweis.gestartet_aufrufe.size()).is_equal(1)
	assert_int(_nachweis.gestartet_aufrufe[0]["versuch"]).is_equal(1)


# AC-1: Bis zur Bestätigung rechnet nichts und es kommt keine Meldung; danach beides.
func test_ac1_vor_der_bestaetigung_kein_verlauf_keine_meldung() -> void:
	_speicher.modus_einmal(FakeSpeicher.Aufruf.MARKE, FakeSpeicher.Modus.VERSPAETET)
	var auftrag: KontrollAuftrag = _auftrag_anlegen()
	assert_object(_verwaltung.versuch_starten(auftrag.t_z, auftrag.eingriff_id, _log)).is_null()
	assert_bool(_verwaltung.marke_ausstehend(auftrag.t_z, auftrag.eingriff_id)).is_true()
	assert_int(auftrag.versuche).is_equal(0)
	assert_int(_nachweis.gestartet_aufrufe.size()).is_equal(0)
	# Weitere Aufrufe schreiben keine zweite Marke.
	assert_object(_verwaltung.versuch_starten(auftrag.t_z, auftrag.eingriff_id, _log)).is_null()
	assert_int(_speicher.aufrufe(FakeSpeicher.Aufruf.MARKE)).is_equal(1)
	assert_int(_speicher.ausliefern()).is_equal(1)
	assert_bool(_verwaltung.marke_ausstehend(auftrag.t_z, auftrag.eingriff_id)).is_false()
	assert_int(_nachweis.gestartet_aufrufe.size()).is_equal(0)
	var verlauf: Kontrollverlauf = _verwaltung.versuch_starten(auftrag.t_z, auftrag.eingriff_id, _log)
	assert_object(verlauf).is_not_null()
	assert_int(auftrag.versuche).is_equal(1)
	assert_int(_speicher.aufrufe(FakeSpeicher.Aufruf.MARKE)).is_equal(1)
	assert_array(_nachweis.reihenfolge).is_equal([&"kontrolle_gestartet"])
	assert_int(_nachweis.gestartet_aufrufe[0]["versuch"]).is_equal(1)
	# Reihenfolge: Marke geschrieben, bestätigt, dann gemeldet. Die Marke stand schon, als die Meldung kam.
	assert_array(_speicher.kontroll_marke()).is_equal([auftrag.t_z, auftrag.eingriff_id, 1])


# AC-1: Protokoll Marke vor Meldung vor Rechnung, mit einem Nachweis, der die Marke bei der Meldung liest.
func test_ac1_reihenfolge_marke_dann_meldung_dann_rechnung() -> void:
	var protokoll: Array[String] = []
	var speicher: FakeSpeicher = _speicher
	var spion: MarkeLeser = MarkeLeser.new(speicher, protokoll)
	_verwaltung = KontrollVerwaltung.new(2, VERSUCHE_MAX, spion, _speicher)
	var auftrag: KontrollAuftrag = _auftrag_anlegen()
	var verlauf: Kontrollverlauf = _verwaltung.versuch_starten(auftrag.t_z, auftrag.eingriff_id, _log)
	assert_object(verlauf).is_not_null()
	protokoll.append("rechnen")
	assert_array(protokoll).is_equal(["gestartet mit Marke 1", "rechnen"])


# AC-2: Scheitert das Schreiben, startet nichts, der Zähler bleibt; im nächsten Bild derselbe Zählerstand erneut.
func test_ac2_gescheitertes_schreiben_zaehlt_nicht() -> void:
	_speicher.modus_einmal(FakeSpeicher.Aufruf.MARKE, FakeSpeicher.Modus.SCHEITERN)
	var auftrag: KontrollAuftrag = _auftrag_anlegen()
	assert_object(_verwaltung.versuch_starten(auftrag.t_z, auftrag.eingriff_id, _log)).is_null()
	assert_int(auftrag.versuche).is_equal(0)
	assert_int(_nachweis.gestartet_aufrufe.size()).is_equal(0)
	assert_array(_speicher.kontroll_marke()).is_empty()
	assert_str(String(auftrag.status)).is_equal(String(KontrollVerwaltung.STATUS_OFFEN))
	var verlauf: Kontrollverlauf = _verwaltung.versuch_starten(auftrag.t_z, auftrag.eingriff_id, _log)
	assert_object(verlauf).is_not_null()
	assert_int(_speicher.aufrufe(FakeSpeicher.Aufruf.MARKE)).is_equal(2)
	assert_array(_speicher.kontroll_marke()).is_equal([auftrag.t_z, auftrag.eingriff_id, 1])
	assert_int(auftrag.versuche).is_equal(1)


# AC-2: Sofortige Fehlermeldung (nicht verfügbar): nichts zählt, der nächste Aufruf schreibt denselben Zählerstand neu.
func test_ac2_sofortige_fehlermeldung() -> void:
	_speicher.modus_einmal(FakeSpeicher.Aufruf.MARKE, FakeSpeicher.Modus.NICHT_VERFUEGBAR)
	var auftrag: KontrollAuftrag = _auftrag_anlegen()
	assert_object(_verwaltung.versuch_starten(auftrag.t_z, auftrag.eingriff_id, _log)).is_null()
	assert_int(auftrag.versuche).is_equal(0)
	assert_object(_verwaltung.versuch_starten(auftrag.t_z, auftrag.eingriff_id, _log)).is_not_null()
	assert_array(_speicher.kontroll_marke()).is_equal([auftrag.t_z, auftrag.eingriff_id, 1])


# AC-2: Fehler erst nach der Verzögerung (Signal nach dem Schreibaufruf): die Marke ist nicht wirksam, nichts zählt,
# der nächste Aufruf schreibt denselben Zählerstand neu.
func test_ac2_verzoegertes_scheitern() -> void:
	_speicher.modus_einmal(FakeSpeicher.Aufruf.MARKE, FakeSpeicher.Modus.VERSPAETET)
	var auftrag: KontrollAuftrag = _auftrag_anlegen()
	assert_object(_verwaltung.versuch_starten(auftrag.t_z, auftrag.eingriff_id, _log)).is_null()
	assert_bool(_verwaltung.marke_ausstehend(auftrag.t_z, auftrag.eingriff_id)).is_true()
	assert_int(_speicher.ausliefern_mit_fehler(&"gescheitert")).is_equal(1)
	assert_bool(_verwaltung.marke_ausstehend(auftrag.t_z, auftrag.eingriff_id)).is_false()
	assert_int(auftrag.versuche).is_equal(0)
	assert_int(_nachweis.gestartet_aufrufe.size()).is_equal(0)
	assert_array(_speicher.kontroll_marke()).is_empty()
	assert_object(_verwaltung.versuch_starten(auftrag.t_z, auftrag.eingriff_id, _log)).is_not_null()
	assert_array(_speicher.kontroll_marke()).is_equal([auftrag.t_z, auftrag.eingriff_id, 1])
	assert_int(auftrag.versuche).is_equal(1)


# Neuladen mit ausstehender Marke: Die Antwort kommt nie; die verworfene Marke wird mit demselben Zählerstand neu
# geschrieben, der Auftrag läuft weiter.
func test_verwaiste_marke_wird_neu_geschrieben() -> void:
	_speicher.modus_einmal(FakeSpeicher.Aufruf.MARKE, FakeSpeicher.Modus.NIE_ANTWORTEN)
	var auftrag: KontrollAuftrag = _auftrag_anlegen()
	assert_object(_verwaltung.versuch_starten(auftrag.t_z, auftrag.eingriff_id, _log)).is_null()
	assert_object(_verwaltung.versuch_starten(auftrag.t_z, auftrag.eingriff_id, _log)).is_null()
	_verwaltung.ausstehende_marken_verwerfen()
	assert_bool(_verwaltung.marke_ausstehend(auftrag.t_z, auftrag.eingriff_id)).is_false()
	assert_object(_verwaltung.versuch_starten(auftrag.t_z, auftrag.eingriff_id, _log)).is_not_null()
	assert_array(_speicher.kontroll_marke()).is_equal([auftrag.t_z, auftrag.eingriff_id, 1])
	assert_int(auftrag.versuche).is_equal(1)


# Eine getrennte Verwaltung nimmt keine Bestätigung mehr an.
func test_getrennte_verwaltung_hoert_nicht_mehr() -> void:
	_speicher.modus_einmal(FakeSpeicher.Aufruf.MARKE, FakeSpeicher.Modus.VERSPAETET)
	var auftrag: KontrollAuftrag = _auftrag_anlegen()
	assert_object(_verwaltung.versuch_starten(auftrag.t_z, auftrag.eingriff_id, _log)).is_null()
	_verwaltung.trennen()
	_speicher.ausliefern()
	assert_int(auftrag.versuche).is_equal(0)
	assert_bool(_speicher.geschrieben.is_connected(_verwaltung._auf_geschrieben)).is_false()


# Lädt eine Verwaltung aus einem Platz ohne Aufträge mit der Marke [param marke] und legt danach Zwischenstand und Auftrag neu an,
# wie es die Wiedergabe des Journals tut (Auftrag T, Eingriff 1).
func _nach_wiedergabe(marke: Array[int]) -> KontrollAuftrag:
	var marken: Array[PackedInt64Array] = []
	if not marke.is_empty():
		marken.append(PackedInt64Array(marke))
	_verwaltung.verwaltung_laden({}, {}, marken)
	_verwaltung.gestartet_nach_laden_melden()
	assert_int(_nachweis.gestartet_aufrufe.size()).is_equal(0)
	return _auftrag_anlegen()


# Regeln 4 und 8 für einen Auftrag, den erst die Wiedergabe anlegt: Die Marke zählt, und der Nachweis erfährt den Start.
func test_marke_gilt_fuer_auftrag_aus_der_wiedergabe() -> void:
	var auftrag: KontrollAuftrag = _nach_wiedergabe([T, 1, 2])
	assert_int(auftrag.versuche).is_equal(2)
	assert_int(_nachweis.gestartet_aufrufe.size()).is_equal(1)
	assert_int(_nachweis.gestartet_aufrufe[0]["versuch"]).is_equal(2)
	assert_object(_verwaltung.versuch_starten(T, 1, _log)).is_not_null()
	assert_array(_speicher.kontroll_marke()).is_equal([T, 1, VERSUCHE_MAX])


# Mit verbrauchten Versuchen startet nach der Wiedergabe keiner mehr.
func test_erschoepfte_marke_gilt_fuer_auftrag_aus_der_wiedergabe() -> void:
	var auftrag: KontrollAuftrag = _nach_wiedergabe([T, 1, VERSUCHE_MAX])
	assert_object(_verwaltung.versuch_starten(T, 1, _log)).is_null()
	assert_str(String(auftrag.status)).is_equal(String(KontrollVerwaltung.STATUS_NICHT_ERMITTELT))
	assert_int(_speicher.aufrufe(FakeSpeicher.Aufruf.MARKE)).is_equal(0)


# Eine Marke für ein anderes Fenster oder einen anderen Eingriff, und keine Marke, ändern den Zähler nicht.
func test_fremde_marke_gilt_nicht_fuer_auftrag_aus_der_wiedergabe(marke: Array,
		_test_parameters := [[[T + 1, 1, 2]], [[T, 2, 2]], [[]]]) -> void:
	var werte: Array[int] = []
	werte.assign(marke)
	var auftrag: KontrollAuftrag = _nach_wiedergabe(werte)
	assert_int(auftrag.versuche).is_equal(0)
	assert_int(_nachweis.gestartet_aufrufe.size()).is_equal(0)


# AC-3: Ohne SpeicherPort startet der Versuch sofort und ohne Marke.
func test_ac3_ohne_speicher_wie_heute() -> void:
	_verwaltung = KontrollVerwaltung.new(2, VERSUCHE_MAX, _nachweis, null)
	var auftrag: KontrollAuftrag = _auftrag_anlegen()
	assert_object(_verwaltung.versuch_starten(auftrag.t_z, auftrag.eingriff_id, _log)).is_not_null()
	assert_int(auftrag.versuche).is_equal(1)
	assert_int(_speicher.aufrufe(FakeSpeicher.Aufruf.MARKE)).is_equal(0)
	assert_int(_nachweis.gestartet_aufrufe.size()).is_equal(1)


# AC-4: Drei Abbrüche ergeben die Marken 1, 2, 3; ein vierter Versuch startet nicht.
func test_ac4_folge_der_marken_und_kein_vierter_versuch() -> void:
	var auftrag: KontrollAuftrag = _auftrag_anlegen()
	for n: int in range(1, VERSUCHE_MAX + 1):
		assert_object(_verwaltung.versuch_starten(auftrag.t_z, auftrag.eingriff_id, _log)).is_not_null()
		assert_array(_speicher.kontroll_marke()).is_equal([auftrag.t_z, auftrag.eingriff_id, n])
		_verwaltung.versuch_abgebrochen(auftrag.t_z, auftrag.eingriff_id)
	assert_int(_speicher.aufrufe(FakeSpeicher.Aufruf.MARKE)).is_equal(VERSUCHE_MAX)
	assert_str(String(auftrag.status)).is_equal(String(KontrollVerwaltung.STATUS_NICHT_ERMITTELT))
	assert_object(_verwaltung.versuch_starten(auftrag.t_z, auftrag.eingriff_id, _log)).is_null()
	assert_int(_speicher.aufrufe(FakeSpeicher.Aufruf.MARKE)).is_equal(VERSUCHE_MAX)
	assert_int(_nachweis.gestartet_aufrufe.size()).is_equal(VERSUCHE_MAX)
	assert_int(_nachweis.nicht_ermittelt_aufrufe.size()).is_equal(1)


# AC-5: Drosselung stellt zurück, ohne Marke, Zählung oder Meldung: Der Vorlauf ruft die Verwaltung dann nicht.
func test_ac5_drosselung_schreibt_keine_marke() -> void:
	var auftrag: KontrollAuftrag = _auftrag_anlegen()
	var scheibe: FakeScheibe = FakeScheibe.new()
	scheibe.gedrosselt_setzen(true)
	var planer: RechenPlaner = RechenPlaner.new(scheibe, 0)
	var vorlauf: NachweisVorlauf = NachweisVorlauf.new(_verwaltung, _log, scheibe, 1000000)
	planer.vorlauf_setzen(vorlauf, 100)
	planer.durchlauf(KernZustand.NACHHOLEN, true)
	assert_int(_speicher.aufrufe(FakeSpeicher.Aufruf.MARKE)).is_equal(0)
	assert_int(auftrag.versuche).is_equal(0)
	assert_int(_nachweis.gestartet_aufrufe.size()).is_equal(0)


# Vorlauf: Eine ausstehende Marke hält den Lauf an, statt zu kreisen; nach der Bestätigung rechnet der nächste Lauf.
func test_vorlauf_wartet_auf_die_marke() -> void:
	_speicher.modus_einmal(FakeSpeicher.Aufruf.MARKE, FakeSpeicher.Modus.VERSPAETET)
	var auftrag: KontrollAuftrag = _auftrag_anlegen()
	var scheibe: FakeScheibe = FakeScheibe.new()
	var vorlauf: NachweisVorlauf = NachweisVorlauf.new(_verwaltung, _log, scheibe, 1000000)
	vorlauf.rechnen(1000)
	assert_int(vorlauf.fertige()).is_equal(0)
	_speicher.ausliefern()
	vorlauf.rechnen(1000)
	assert_int(vorlauf.fertige()).is_equal(1)
	assert_int(auftrag.versuche).is_equal(1)


# AC-6: Echter Kern mit Fake-Speicher: nach einem Eingriff genau eine Marke, vor dem Rechnen des Verlaufs. Ist er fertig,
# trägt der Kern ihn aus (ADR-0015 Regel 3).
func test_ac6_echter_kern_schreibt_genau_eine_marke() -> void:
	var sz: SzFabrik.SzAufbau = SzFabrik.sz_bauen()
	var kern: Kern = Kern.new(sz.uhr, sz.scheibe, sz.speicher, sz.regeln, null, KernEinstellungen.new())
	var spion: Spion = Spion.new()
	kern.nachweis_anmelden(spion)
	var daten: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(
			SzFabrik.FIXTURE_ORDNER + SzFabrik.KERN_REGELN)) as Dictionary
	var b: Dictionary = (daten["klasse_b"] as Dictionary).duplicate()
	b["puffer_max"] = "65536"
	b["ereignisse_pro_tag"] = "86400"
	assert_bool(kern.klasse_b_uebernehmen(b)).is_true()
	kern.ereignis_tabellen_setzen({}, {})
	var a: Dictionary = daten["klasse_a"] as Dictionary
	kern.kontroll_grenzen_setzen(Ganzzahl.lesen(a["zwischenstand_max"]).wert,
			Ganzzahl.lesen(a["kontroll_versuche_max"]).wert)
	var vorgaben: Dictionary = {&"wirtschaft": TestSystemKommandos.new(&"wirtschaft", 77)}
	for system: Fachsystem in TestsystemeFabrik.testsysteme_alle(vorgaben):
		kern.modul_registrieren(system)
	assert_bool(kern.starten()).is_true()
	kern.stand_uebernehmen(sz.uhr.jetzt_s())
	kern.zeit_pruefen()
	var k: Kommando = Kommando.new()
	k.art = TestSystemKommandos.ART_B
	k.besitzer = KommandoDienst.BESITZER_SPIELER
	k.nutzdaten[KommandoDienst.NUTZ_EINGRIFF] = true
	assert_bool(kern.zwischenstand_ablauf().senden(k, sz.uhr.jetzt_s()).angenommen).is_true()
	for auftrag: KontrollAuftrag in kern.kontroll_verwaltung().offene_in_reihenfolge():
		auftrag.halt = HaltMarke.new()
		auftrag.halt.t_s = kern.spielzeit_s()
		auftrag.halt.vor_log_index = -1
	assert_int(sz.speicher.aufrufe(FakeSpeicher.Aufruf.MARKE)).is_equal(0)
	sz.speicher.modus_einmal(FakeSpeicher.Aufruf.MARKE, FakeSpeicher.Modus.VERSPAETET)
	var n: int = 0
	while sz.speicher.aufrufe(FakeSpeicher.Aufruf.MARKE) == 0 and n < 50:
		kern.bild()
		n += 1
	assert_int(sz.speicher.aufrufe(FakeSpeicher.Aufruf.MARKE)).is_equal(1)
	assert_int(spion.gestartet_aufrufe.size()).is_equal(0)
	assert_int(sz.speicher.ausliefern()).is_equal(1)
	assert_int(sz.speicher.kontroll_marke().size()).is_equal(3)
	assert_int(sz.speicher.kontroll_marke()[2]).is_equal(1)
	kern.bild()
	assert_int(spion.gestartet_aufrufe.size()).is_equal(1)
	assert_int(spion.gestartet_aufrufe[0]["versuch"]).is_equal(1)
	assert_array(sz.speicher.kontroll_marken()).is_empty()
	kern.bild()
	assert_int(sz.speicher.aufrufe(FakeSpeicher.Aufruf.MARKE)).is_equal(2)
	assert_int(spion.gestartet_aufrufe.size()).is_equal(1)


# AC-6: Neuladen desselben Stands mit ausstehender Marke: Die behaltene Verwaltung verwirft sie und schreibt neu.
func test_ac6_neuladen_mit_ausstehender_marke_laeuft_weiter() -> void:
	var sz: SzFabrik.SzAufbau = SzFabrik.sz_bauen()
	var kern: Kern = Kern.new(sz.uhr, sz.scheibe, sz.speicher, sz.regeln, null, KernEinstellungen.new())
	kern.nachweis_anmelden(Spion.new())
	var daten: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(
			SzFabrik.FIXTURE_ORDNER + SzFabrik.KERN_REGELN)) as Dictionary
	var b: Dictionary = (daten["klasse_b"] as Dictionary).duplicate()
	b["puffer_max"] = "65536"
	b["ereignisse_pro_tag"] = "86400"
	assert_bool(kern.klasse_b_uebernehmen(b)).is_true()
	kern.ereignis_tabellen_setzen({}, {})
	var a: Dictionary = daten["klasse_a"] as Dictionary
	kern.kontroll_grenzen_setzen(Ganzzahl.lesen(a["zwischenstand_max"]).wert,
			Ganzzahl.lesen(a["kontroll_versuche_max"]).wert)
	var vorgaben: Dictionary = {&"wirtschaft": TestSystemKommandos.new(&"wirtschaft", 77)}
	for system: Fachsystem in TestsystemeFabrik.testsysteme_alle(vorgaben):
		kern.modul_registrieren(system)
	assert_bool(kern.starten()).is_true()
	kern.stand_uebernehmen(sz.uhr.jetzt_s())
	kern.zeit_pruefen()
	var k: Kommando = Kommando.new()
	k.art = TestSystemKommandos.ART_B
	k.besitzer = KommandoDienst.BESITZER_SPIELER
	k.nutzdaten[KommandoDienst.NUTZ_EINGRIFF] = true
	assert_bool(kern.zwischenstand_ablauf().senden(k, sz.uhr.jetzt_s()).angenommen).is_true()
	var verwaltung: KontrollVerwaltung = kern.kontroll_verwaltung()
	for auftrag: KontrollAuftrag in verwaltung.offene_in_reihenfolge():
		auftrag.halt = HaltMarke.new()
		auftrag.halt.t_s = kern.spielzeit_s()
		auftrag.halt.vor_log_index = -1
	sz.speicher.modus_einmal(FakeSpeicher.Aufruf.MARKE, FakeSpeicher.Modus.NIE_ANTWORTEN)
	var auftrag_a: KontrollAuftrag = verwaltung.offene_in_reihenfolge()[0]
	assert_object(verwaltung.versuch_starten(auftrag_a.t_z, auftrag_a.eingriff_id, KommandoLog.new())).is_null()
	assert_bool(verwaltung.marke_ausstehend(auftrag_a.t_z, auftrag_a.eingriff_id)).is_true()
	# Der Kern baut Besuch, Fenster und Verwaltung neu und behält die Verwaltung.
	kern._verwaltung_behalten = verwaltung
	kern._besuch_verdrahten()
	kern._verwaltung_behalten = null
	assert_bool(verwaltung.marke_ausstehend(auftrag_a.t_z, auftrag_a.eingriff_id)).is_false()
	assert_object(verwaltung.versuch_starten(auftrag_a.t_z, auftrag_a.eingriff_id, KommandoLog.new())).is_not_null()
	assert_int(auftrag_a.versuche).is_equal(1)
