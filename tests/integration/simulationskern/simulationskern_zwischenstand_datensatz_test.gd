## Story simulationskern/071: Verwaltung im Platz und Zwischenstand-Datensätze (ADR-0015 Lücke 4, Regeln 1, 2, 4 bis 8).
## Prüft [KontrollVerwaltung], [KernFork.aus_stand] und [KernFork.platz_abschnitte] mit [FakeSpeicher]; der Decoder
## liest das Format des Fakes (`var_to_bytes([abschnitte, kopf])`).
extends GdUnitTestSuite

const T: int = 100
const SEED: int = 4242
const ART_AKTION: StringName = &"test_aktion"
const SCHLUESSEL_WIRTSCHAFT: StringName = &"wirtschaft"
const VERSUCHE_MAX: int = 3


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


var _v: KernFork.Verlauf
var _dienst: KommandoDienst
var _nachweis: TestNachweis
var _speicher: FakeSpeicher
var _verwaltung: KontrollVerwaltung
var _zaehler: Fehlerzaehler
var _fehler: FehlerPort
var _log: KommandoLog


func before_test() -> void:
	_nachweis = TestNachweis.new()
	_speicher = FakeSpeicher.new()
	_verwaltung = KontrollVerwaltung.new(2, VERSUCHE_MAX, _nachweis, _speicher)
	_v = KernFork.Verlauf.new()
	var ki: KiStub = KiStub.new(null)
	_v.systeme = [Aktor.new(), ki]
	_v.schlange = EreignisWarteschlange.new()
	_v.spielzeit = Spielzeit.new(T)
	_v.fehler = Fehlerzaehler.new()
	_v.besitz = Besitz.new()
	_v.log = KommandoLog.new()
	_v.zufall = ZufallZustand.new()
	_v.welt_seed = SEED
	_v.lauf = EreignisLauf.new(_v.schlange, _v.spielzeit, _v.fehler, _v.systeme, 100)
	_dienst = KommandoDienst.new(_v.systeme, _v.lauf, _v.spielzeit, _v.besitz, _v.log, _v.fehler)
	ki.port_setzen(_dienst)
	_log = _v.log
	_zaehler = Fehlerzaehler.new()
	_fehler = FehlerPort.new(_zaehler)


# Decoder zum Format des Fakes: Bytes -> LadeStand.
func _dekodieren(bytes: PackedByteArray) -> LadeStand:
	var roh: Variant = bytes_to_var(bytes)
	if not roh is Array or (roh as Array).size() != 2:
		return null
	var inhalt: Array = roh
	var abschnitte: Dictionary = inhalt[0] as Dictionary
	var kopf: Dictionary = inhalt[1] as Dictionary
	var kern: KernAbschnitt = KernAbschnitt.lesen(abschnitte["kern"] as Array)
	if kern == null:
		return null
	var stand: LadeStand = LadeStand.new()
	stand.kopf.spielzeit_s = kopf[&"spielzeit_s"]
	stand.fehler_wert = kern.fehler_wert
	stand.besitz = kern.besitz
	stand.schlange = kern.schlange
	stand.welt_seed = kern.welt_seed
	stand.zufall = kern.zufall
	stand.log_ende = kern.log_ende
	stand.wartende_kommandos = kern.kommandos
	stand.besuch_log_beginn = kern.besuch_log_beginn
	stand.log_beginn = kern.log_beginn
	for system: Fachsystem in _v.systeme:
		stand.abschnitte[String(system.schluessel())] = LadeStand.Abschnitt.new(
				system.version(), abschnitte[String(system.schluessel())] as Array)
	return stand


# Ein Eingriff, ein Zwischenstand davor (mit Datensatz im Speicher) und ein fälliger Auftrag.
func _auftrag_anlegen(zeit: int = T) -> KontrollAuftrag:
	var fork: KernFork = KernFork.erzeugen(&"zwischenstand", KernFork.KEIN_ERSATZ, _v)
	_verwaltung.zwischenstand_anlegen(fork, _log.groesse())
	var kopf: PlatzKopf = PlatzKopf.new()
	kopf.spielzeit_s = zeit
	_speicher.zwischenstand_schreiben_in_scheiben(zeit, fork.platz_abschnitte(), kopf, 0)
	var k: Kommando = Kommando.new()
	k.art = ART_AKTION
	k.besitzer = KommandoDienst.BESITZER_SPIELER
	k.nutzdaten[KommandoDienst.NUTZ_EINGRIFF] = true
	assert_bool(_dienst.kommando_senden(k).angenommen).is_true()
	var auftrag: KontrollAuftrag = KontrollAuftrag.new()
	auftrag.t_z = zeit
	auftrag.eingriff_id = 1
	auftrag.kommando_art = ART_AKTION
	_verwaltung.auftrag_ablegen(auftrag)
	_verwaltung.halte_setzen(zeit, zeit + 50, -1)
	return auftrag


# Eine neue Verwaltung aus dem Platz der alten (Wertbaum durch Variant-Rundreise), mit den Datensätzen des Fakes.
func _neu_laden(marke: Array[int] = [], log_beginn: int = 0, nachweis: TestNachweis = null) -> KontrollVerwaltung:
	var wert: Dictionary = bytes_to_var(var_to_bytes(_verwaltung.verwaltung_lesen())) as Dictionary
	var neu: KontrollVerwaltung = KontrollVerwaltung.new(2, VERSUCHE_MAX, nachweis if nachweis != null else _nachweis, _speicher)
	neu.laden_vorbereiten(_dekodieren, _v, _fehler, log_beginn)
	var datensaetze: Dictionary = {}
	for t_z: int in [T, T + 1000]:
		if _speicher.hat_zwischenstand(t_z):
			datensaetze[t_z] = _speicher.zwischenstand_bytes(t_z)
	var marken: Array[PackedInt64Array] = []
	if not marke.is_empty():
		marken.append(PackedInt64Array(marke))
	neu.verwaltung_laden(wert, datensaetze, marken)
	return neu


# AC-2: `kontrolle` trägt Zwischenstand, Auftrag (-1 ohne Halt) und Fensterende.
func test_verwaltung_lesen_liefert_zwischenstand_auftrag_und_fensterende() -> void:
	var auftrag: KontrollAuftrag = _auftrag_anlegen()
	var wert: Dictionary = _verwaltung.verwaltung_lesen()
	assert_int((wert["zwischenstaende"] as Array).size()).is_equal(1)
	assert_array((wert["auftraege"] as Array)[0] as Array).is_equal([T, auftrag.eingriff_id, 0, "offen", T + 50, -1])
	assert_array((wert["fensterenden"] as Array)[0] as Array).is_equal([T, T + 50, -1])
	assert_int(((wert["zwischenstaende"] as Array)[0] as Array)[2] as int).is_equal(_verwaltung.abdruck()[2])


# AC-3: Ein geladener Fork hat dieselbe Prüfsumme wie der geschriebene und rechnet dasselbe.
func test_rundreise_ueber_bytes_liefert_gleiche_pruefsumme_und_zwillingslauf() -> void:
	var auftrag: KontrollAuftrag = _auftrag_anlegen()
	var fork_vorher: KernFork = KernFork.erzeugen(&"kontrolle", KernFork.KEIN_ERSATZ, _verwaltung._zwischenstand(T).fork.als_verlauf())
	var stand: LadeStand = _dekodieren(_speicher.zwischenstand_bytes(T))
	var fork: KernFork = KernFork.aus_stand(stand, _v)
	assert_object(fork).is_not_null()
	assert_int(fork.zustand_pruefsumme()).is_equal(_verwaltung.abdruck()[2])
	var neu: KontrollVerwaltung = _neu_laden()
	var verlauf: Kontrollverlauf = neu.versuch_starten(auftrag.t_z, auftrag.eingriff_id, _log)
	assert_object(verlauf).is_not_null()
	# Der Fork trägt den Zustand des Zwischenstands (vor dem Eingriff), nicht den des laufenden Verlaufs.
	var zwilling: KernFork = fork_vorher
	_v.lauf.bis(T + 1)
	assert_int((fork.systeme()[0] as Aktor).zustandswert).is_equal(0)
	assert_int((_v.systeme[0] as Aktor).zustandswert).is_equal(1)
	# Zwillingslauf: Der geladene Fork und ein frischer Live-Fork rechnen gleich weiter (gleiche Prüfsumme nach dem Lauf).
	var geladen: KernFork = KernFork.aus_stand(_dekodieren(_speicher.zwischenstand_bytes(T)), _v)
	zwilling.bis(T + 30)
	geladen.bis(T + 30)
	assert_int(geladen.zustand_pruefsumme()).is_equal(zwilling.zustand_pruefsumme())


# AC-4: Auftrag bleibt offen, der Datensatz wird erst bei Fälligkeit dekodiert; versuche ist das Maximum mit der Marke.
func test_laden_mit_datensatz_haelt_auftrag_offen_und_hebt_versuche_mit_marke() -> void:
	var auftrag: KontrollAuftrag = _auftrag_anlegen()
	var neu: KontrollVerwaltung = _neu_laden([auftrag.t_z, auftrag.eingriff_id, 2])
	var geladen: KontrollAuftrag = neu.auftrag_finden(T, 1)
	assert_str(String(geladen.status)).is_equal("offen")
	assert_int(geladen.versuche).is_equal(2)
	assert_int(_nachweis.nicht_ermittelt_aufrufe.size()).is_equal(0)
	assert_object(neu.versuch_starten(T, 1, _log)).is_not_null()
	assert_int(geladen.versuche).is_equal(3)


# AC-5 (a): Fehlt der Datensatz, endet der Auftrag mit zwischenstand_fehlt (auch Import und verdrängter Zwischenstand).
func test_fehlender_datensatz_beendet_auftrag_mit_zwischenstand_fehlt() -> void:
	_auftrag_anlegen()
	_speicher.zwischenstand_loeschen(T)
	var neu: KontrollVerwaltung = _neu_laden()
	assert_str(String(neu.auftrag_finden(T, 1).status)).is_equal("nicht_ermittelt")
	assert_array(_nachweis.nicht_ermittelt_aufrufe).is_equal(
			[{"t_z": T, "ohne_eingriff": 1, "grund": &"zwischenstand_fehlt"}])


# AC-5 (c): Weicht die Prüfsumme ab, endet der Auftrag, und der FehlerPort zählt.
func test_abweichender_abdruck_beendet_auftrag_und_zaehlt_am_fehlerport() -> void:
	_auftrag_anlegen()
	var wert: Dictionary = _verwaltung.verwaltung_lesen()
	((wert["zwischenstaende"] as Array)[0] as Array)[2] = 12345
	var neu: KontrollVerwaltung = KontrollVerwaltung.new(2, VERSUCHE_MAX, _nachweis, _speicher)
	neu.laden_vorbereiten(_dekodieren, _v, _fehler, 0)
	neu.verwaltung_laden(wert, {T: _speicher.zwischenstand_bytes(T)}, [])
	assert_int(_nachweis.nicht_ermittelt_aufrufe.size()).is_equal(0)
	assert_object(neu.versuch_starten(T, 1, _log)).is_null()
	assert_array(_nachweis.nicht_ermittelt_aufrufe).is_equal(
			[{"t_z": T, "ohne_eingriff": 1, "grund": &"zwischenstand_fehlt"}])
	assert_int(_zaehler.wert).is_greater(0)


# AC-5 (b): Beschädigter Datensatz.
func test_beschaedigter_datensatz_beendet_auftrag() -> void:
	_auftrag_anlegen()
	var wert: Dictionary = _verwaltung.verwaltung_lesen()
	var neu: KontrollVerwaltung = KontrollVerwaltung.new(2, VERSUCHE_MAX, _nachweis, _speicher)
	neu.laden_vorbereiten(_dekodieren, _v, _fehler, 0)
	neu.verwaltung_laden(wert, {T: PackedByteArray([1, 2, 3])}, [])
	assert_object(neu.versuch_starten(T, 1, _log)).is_null()
	assert_int(_nachweis.nicht_ermittelt_aufrufe.size()).is_equal(1)


# AC-5 (d): log_beginn über dem Log-Index des Zwischenstands: zwischenstand_fehlt.
func test_log_beginn_ueber_eingriff_index_beendet_auftrag() -> void:
	_auftrag_anlegen()
	var neu: KontrollVerwaltung = _neu_laden([], 5)
	assert_int(_nachweis.nicht_ermittelt_aufrufe.size()).is_equal(1)
	assert_str(String(neu.auftrag_finden(T, 1).status)).is_equal("nicht_ermittelt")


# AC-6: Ein neu angelegter Zwischenstand ersetzt den geladenen gleichen Fensters.
func test_neuer_zwischenstand_ersetzt_geladenen_gleichen_fensters() -> void:
	_auftrag_anlegen()
	var neu: KontrollVerwaltung = _neu_laden()
	var fork: KernFork = KernFork.erzeugen(&"zwischenstand", KernFork.KEIN_ERSATZ, _v)
	neu.zwischenstand_anlegen(fork, 0)
	assert_int(neu.zwischenstand_anzahl()).is_equal(1)
	assert_int(neu.abdruck()[2]).is_equal(fork.zustand_pruefsumme())


# AC-7: Verdrängen löscht den Datensatz; höchstens zwischenstand_max Datensätze.
func test_verdraengen_loescht_datensatz() -> void:
	_auftrag_anlegen(T)
	for zeit: int in [T + 10, T + 20]:
		_v.spielzeit.vorruecken_auf(zeit)
		var fork: KernFork = KernFork.erzeugen(&"zwischenstand", KernFork.KEIN_ERSATZ, _v)
		_verwaltung.zwischenstand_anlegen(fork, 0)
		var kopf: PlatzKopf = PlatzKopf.new()
		_speicher.zwischenstand_schreiben_in_scheiben(zeit, fork.platz_abschnitte(), kopf, 0)
	assert_bool(_speicher.hat_zwischenstand(T)).is_false()


# Schreibt einen Platz mit dem Stand der Verwaltung; [param ok] ist die Antwort des Speichers.
func _platz(verwaltung: KontrollVerwaltung, ok: bool) -> void:
	verwaltung.platz_begonnen()
	verwaltung.platz_beantwortet(ok)


# AC-7: Sind alle Aufträge eines geschlossenen Fensters fertig, geht der Datensatz, aber erst, wenn beide Plätze das
# fertige Fenster enthalten. Ein gescheiterter Platz zählt nicht.
func test_fertiges_fenster_loescht_datensatz_erst_nach_zwei_bestaetigten_plaetzen() -> void:
	_auftrag_anlegen()
	_platz(_verwaltung, true)
	_verwaltung.versuch_beendet(T, 1)
	assert_bool(_speicher.hat_zwischenstand(T)).is_true()
	_platz(_verwaltung, true)
	_platz(_verwaltung, false)
	assert_bool(_speicher.hat_zwischenstand(T)).is_true()
	_platz(_verwaltung, true)
	assert_bool(_speicher.hat_zwischenstand(T)).is_false()


# Der Platz entstand, bevor der Vergleich fertig war: Seine Bestätigung zählt nicht.
func test_platz_vor_dem_ergebnis_zaehlt_nicht_fuer_das_loeschen() -> void:
	_auftrag_anlegen()
	_verwaltung.platz_begonnen()
	_verwaltung.versuch_beendet(T, 1)
	_verwaltung.platz_beantwortet(true)
	_platz(_verwaltung, true)
	assert_bool(_speicher.hat_zwischenstand(T)).is_true()


# Nach dem Laden eines fertigen Fensters räumen die nächsten zwei Plätze den liegen gebliebenen Datensatz auf.
func test_geladenes_fertiges_fenster_gibt_den_datensatz_spaeter_frei() -> void:
	_auftrag_anlegen()
	_verwaltung.versuch_beendet(T, 1)
	var neu: KontrollVerwaltung = _neu_laden()
	assert_bool(_speicher.hat_zwischenstand(T)).is_true()
	_platz(neu, true)
	_platz(neu, true)
	assert_bool(_speicher.hat_zwischenstand(T)).is_false()


# Import: Ein Fenster, das in der Datei fertig war, bleibt ohne Datensatz fertig.
func test_import_ohne_datensaetze_laesst_fertige_auftraege_fertig() -> void:
	_auftrag_anlegen()
	_verwaltung.versuch_beendet(T, 1)
	var neu: KontrollVerwaltung = KontrollVerwaltung.new(2, VERSUCHE_MAX, _nachweis, _speicher)
	neu.verwaltung_laden(_verwaltung.verwaltung_lesen(), {}, [])
	assert_array(_nachweis.nicht_ermittelt_aufrufe).is_empty()
	assert_str(String(neu.auftrag_finden(T, 1).status)).is_equal("fertig")


# AC-8: Nach dem Laden meldet die Verwaltung kontrolle_gestartet für Aufträge mit versuche > 0, für andere nicht.
func test_laden_meldet_kontrolle_gestartet_nur_bei_versuchen() -> void:
	var auftrag: KontrollAuftrag = _auftrag_anlegen()
	var neu: KontrollVerwaltung = _neu_laden([auftrag.t_z, auftrag.eingriff_id, 1])
	neu.gestartet_nach_laden_melden()
	assert_int(_nachweis.gestartet_aufrufe.size()).is_equal(1)
	assert_int(_nachweis.gestartet_aufrufe[0]["versuch"]).is_equal(1)
	var ohne: KontrollVerwaltung = _neu_laden()
	ohne.gestartet_nach_laden_melden()
	assert_int(_nachweis.gestartet_aufrufe.size()).is_equal(1)


# AC-9: Der geladene Zwischenstand liefert seinen Log-Start für log_beginn.
func test_geladener_zwischenstand_liefert_log_start() -> void:
	_auftrag_anlegen()
	var neu: KontrollVerwaltung = _neu_laden()
	assert_array(neu.log_starts()).contains([0])


# AC-1: Echter Kern mit Fake-Speicher: genau ein Schreibaufruf je Zwischenstand, das Kommando wartet nicht auf die
# Bestätigung, und weitere Eingriffe sowie Plätze schreiben den Datensatz nicht neu.
func test_kern_schreibt_den_datensatz_genau_einmal_ohne_zu_warten() -> void:
	var sz: SzFabrik.SzAufbau = SzFabrik.sz_bauen()
	var kern: Kern = Kern.new(sz.uhr, sz.scheibe, sz.speicher, sz.regeln, null, KernEinstellungen.new())
	kern.nachweis_anmelden(TestNachweis.new())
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
	sz.speicher.modus_einmal(FakeSpeicher.Aufruf.ZWISCHENSTAND, FakeSpeicher.Modus.VERSPAETET)
	for i: int in 3:
		var k: Kommando = Kommando.new()
		k.art = TestSystemKommandos.ART_B
		k.besitzer = KommandoDienst.BESITZER_SPIELER
		k.nutzdaten[KommandoDienst.NUTZ_EINGRIFF] = true
		assert_bool(kern.zwischenstand_ablauf().senden(k, sz.uhr.jetzt_s()).angenommen).is_true()
		assert_int(sz.speicher.aufrufe(FakeSpeicher.Aufruf.ZWISCHENSTAND)).is_equal(1)
	for _i: int in 3:
		kern.sichtbarkeit_setzen(false)
		kern.sichtbarkeit_setzen(true)
	assert_int(sz.speicher.aufrufe(FakeSpeicher.Aufruf.PLATZ)).is_greater_equal(1)
	assert_int(sz.speicher.aufrufe(FakeSpeicher.Aufruf.ZWISCHENSTAND)).is_equal(1)


# Fork aus Bytes teilt nichts mit dem Hauptverlauf: Rechnen ändert weder Prüfsumme noch Zähler des Live-Verlaufs.
func test_fork_aus_bytes_rechnet_ohne_den_live_verlauf_zu_aendern() -> void:
	_auftrag_anlegen()
	var live_summe: int = KernFork.erzeugen(&"zwischenstand", KernFork.KEIN_ERSATZ, _v).zustand_pruefsumme()
	var live_fehler: int = _v.fehler.wert
	var live_zeit: int = _v.spielzeit.sekunden()
	var live_wert: int = (_v.systeme[0] as Aktor).zustandswert
	var fork: KernFork = KernFork.aus_stand(_dekodieren(_speicher.zwischenstand_bytes(T)), _v)
	fork.bis(T + 30)
	fork.ziehen(1, 1, 1)
	assert_int(_v.fehler.wert).is_equal(live_fehler)
	assert_int(_v.spielzeit.sekunden()).is_equal(live_zeit)
	assert_int((_v.systeme[0] as Aktor).zustandswert).is_equal(live_wert)
	assert_int(KernFork.erzeugen(&"zwischenstand", KernFork.KEIN_ERSATZ, _v).zustand_pruefsumme()).is_equal(live_summe)


# Anderer Zufall oder anderer Welt-Seed im laufenden Verlauf nach t_z ändert das Ergebnis des Forks nicht.
func test_live_verlauf_mit_anderem_zufall_aendert_das_ergebnis_des_forks_nicht() -> void:
	_auftrag_anlegen()
	var bytes: PackedByteArray = _speicher.zwischenstand_bytes(T)
	var vorher: KernFork = KernFork.aus_stand(_dekodieren(bytes), _v)
	vorher.ziehen(1, 1, 1)
	vorher.bis(T + 30)
	_v.welt_seed = SEED + 1
	_v.zufall = ZufallZustand.new()
	_v.zufall.ziehen(SEED + 1, 5, 5, 5, _v.fehler)
	var nachher: KernFork = KernFork.aus_stand(_dekodieren(bytes), _v)
	nachher.ziehen(1, 1, 1)
	nachher.bis(T + 30)
	assert_int(nachher.zustand_pruefsumme()).is_equal(vorher.zustand_pruefsumme())


# AC-5 (f): Ein Auftrag, dessen Zwischenstand nicht in `kontrolle` steht (verdrängt), endet, auch wenn ein Datensatz da ist.
func test_verdraengter_zwischenstand_beendet_auftrag_mit_zwischenstand_fehlt() -> void:
	_auftrag_anlegen()
	var wert: Dictionary = _verwaltung.verwaltung_lesen()
	wert["zwischenstaende"] = []
	var neu: KontrollVerwaltung = KontrollVerwaltung.new(2, VERSUCHE_MAX, _nachweis, _speicher)
	neu.laden_vorbereiten(_dekodieren, _v, _fehler, 0)
	neu.verwaltung_laden(wert, {T: _speicher.zwischenstand_bytes(T)}, [])
	assert_array(_nachweis.nicht_ermittelt_aufrufe).is_equal(
			[{"t_z": T, "ohne_eingriff": 1, "grund": &"zwischenstand_fehlt"}])


# AC-5 (g): Nach einem Import (LWEX) gibt es keine Datensätze; offene Aufträge enden mit zwischenstand_fehlt.
func test_import_ohne_datensaetze_beendet_offene_auftraege_mit_zwischenstand_fehlt() -> void:
	_auftrag_anlegen()
	var wert: Dictionary = _verwaltung.verwaltung_lesen()
	var neu: KontrollVerwaltung = KontrollVerwaltung.new(2, VERSUCHE_MAX, _nachweis, _speicher)
	neu.laden_vorbereiten(_dekodieren, _v, _fehler, 0)
	neu.verwaltung_laden(wert, {}, [])
	assert_int(_nachweis.nicht_ermittelt_aufrufe.size()).is_equal(1)
	assert_str(String(neu.auftrag_finden(T, 1).status)).is_equal("nicht_ermittelt")


# AC-5 (e): Ein Platz der Version 2 hat kein `kontrolle`: die Verwaltung bleibt leer, der Kern meldet aus den Fensterdaten
# (siehe simulationskern_kern_zusammenfuehrung_d_test, `..._platz_version_2_...`).
func test_leeres_kontrolle_laedt_leere_verwaltung() -> void:
	var neu: KontrollVerwaltung = KontrollVerwaltung.new(2, VERSUCHE_MAX, _nachweis, _speicher)
	neu.verwaltung_laden({}, {}, [])
	assert_int(neu.zwischenstand_anzahl()).is_equal(0)
	assert_int(neu.offene_in_reihenfolge().size()).is_equal(0)


# AC-7: Gründung einer neuen Welt (`datensaetze_loeschen`) löscht alle gehaltenen Datensätze.
func test_gruendung_loescht_alle_datensaetze() -> void:
	_auftrag_anlegen()
	assert_bool(_speicher.hat_zwischenstand(T)).is_true()
	_verwaltung.datensaetze_loeschen()
	assert_bool(_speicher.hat_zwischenstand(T)).is_false()


# AC-7: Höchstens zwischenstand_max (2) Datensätze liegen gleichzeitig vor.
func test_obergrenze_haelt_hoechstens_zwei_datensaetze() -> void:
	for zeit: int in [T, T + 10, T + 20, T + 30]:
		_v.spielzeit.vorruecken_auf(zeit)
		var fork: KernFork = KernFork.erzeugen(&"zwischenstand", KernFork.KEIN_ERSATZ, _v)
		_verwaltung.zwischenstand_anlegen(fork, 0)
		_speicher.zwischenstand_schreiben_in_scheiben(zeit, fork.platz_abschnitte(), PlatzKopf.new(), 0)
		assert_int(_speicher.zwischenstand_anzahl()).is_less_equal(2)
	assert_int(_speicher.zwischenstand_anzahl()).is_equal(2)


# AC-6: Der neu angelegte Zwischenstand gilt; sein Datensatz überschreibt den gleichnamigen.
func test_neu_geschriebener_datensatz_ueberschreibt_den_geladenen() -> void:
	_auftrag_anlegen()
	var alt: PackedByteArray = _speicher.zwischenstand_bytes(T)
	(_v.systeme[0] as Aktor).zustandswert = 7
	var fork: KernFork = KernFork.erzeugen(&"zwischenstand", KernFork.KEIN_ERSATZ, _v)
	_verwaltung.zwischenstand_anlegen(fork, 0)
	var kopf: PlatzKopf = PlatzKopf.new()
	kopf.spielzeit_s = T
	_speicher.zwischenstand_schreiben_in_scheiben(T, fork.platz_abschnitte(), kopf, 0)
	assert_bool(_speicher.zwischenstand_bytes(T) == alt).is_false()
	var geladen: KernFork = KernFork.aus_stand(_dekodieren(_speicher.zwischenstand_bytes(T)), _v)
	assert_int(geladen.zustand_pruefsumme()).is_equal(_verwaltung.abdruck()[2])


# Ungültige Einträge und ein fehlender Decoder zählen am FehlerPort.
func test_ungueltiger_eintrag_und_fehlender_decoder_zaehlen_am_fehlerport() -> void:
	_auftrag_anlegen()
	var wert: Dictionary = _verwaltung.verwaltung_lesen()
	(wert["auftraege"] as Array).append([1, 2])
	var neu: KontrollVerwaltung = KontrollVerwaltung.new(2, VERSUCHE_MAX, _nachweis, _speicher)
	neu.laden_vorbereiten(Callable(), null, _fehler, 0)
	neu.verwaltung_laden(wert, {T: _speicher.zwischenstand_bytes(T)}, [])
	assert_int(_zaehler.wert).is_equal(1)
	assert_object(neu.versuch_starten(T, 1, _log)).is_null()
	assert_int(_zaehler.wert).is_greater(1)
	assert_int(_nachweis.nicht_ermittelt_aufrufe.size()).is_equal(1)


# ADR-0015 Regel 9: Ein wartendes Spielerkommando steht im Datensatz; der Fork daraus liefert bis zum Fensterende
# dieselbe Prüfsumme wie der eingefrorene Fork ohne Neuladen, und `besuch_log_beginn` wird gespeichert.
func test_wartendes_kommando_ueberlebt_speichern_und_laden_mit_gleicher_pruefsumme_am_fensterende() -> void:
	var k: Kommando = Kommando.new()
	k.art = ART_AKTION
	k.besitzer = KommandoDienst.BESITZER_SPIELER
	k.zeitstempel = T + 10
	k.nutzdaten[KommandoDienst.NUTZ_EINGRIFF] = true
	assert_bool(_dienst.kommando_senden(k).angenommen).is_true()
	_v.besuch_log_beginn = 1
	var eingefroren: KernFork = KernFork.erzeugen(&"zwischenstand", KernFork.KEIN_ERSATZ, _v)
	assert_int(eingefroren.wartende_kommandos_baum().size()).is_equal(1)
	var kopf: PlatzKopf = PlatzKopf.new()
	kopf.spielzeit_s = T
	_speicher.zwischenstand_schreiben_in_scheiben(T, eingefroren.platz_abschnitte(), kopf, 0)
	var stand: LadeStand = _dekodieren(_speicher.zwischenstand_bytes(T))
	assert_int(stand.wartende_kommandos.size()).is_equal(1)
	assert_int(stand.besuch_log_beginn).is_equal(1)
	var geladen: KernFork = KernFork.aus_stand(stand, _v)
	assert_int(geladen.kommandos_pruefsumme()).is_equal(eingefroren.kommandos_pruefsumme())
	assert_int(geladen.zustand_pruefsumme()).is_equal(eingefroren.zustand_pruefsumme())
	# Der Live-Verlauf rechnet das Kommando nie: Der Fork aus dem Datensatz bekommt es aus dem Datensatz, nicht vom Live-Lauf.
	_v.lauf.kommandos_leeren()
	var zwilling: KernFork = KernFork.erzeugen(&"kontrolle", KernFork.KEIN_ERSATZ, eingefroren.als_verlauf())
	zwilling.bis(T + 50)
	geladen.bis(T + 50)
	assert_int((geladen.systeme()[0] as Aktor).zustandswert).is_equal(1)
	assert_int(geladen.zustand_pruefsumme()).is_equal(zwilling.zustand_pruefsumme())
	assert_int(geladen.fehler_wert()).is_equal(zwilling.fehler_wert())


# Gegenprobe: Fehlt das Kommando im Datensatz, weicht der Abdruck ab, und der Fork rechnet anders.
func test_fehlendes_wartendes_kommando_weicht_im_abdruck_ab() -> void:
	var k: Kommando = Kommando.new()
	k.art = ART_AKTION
	k.besitzer = KommandoDienst.BESITZER_SPIELER
	k.zeitstempel = T + 10
	assert_bool(_dienst.kommando_senden(k).angenommen).is_true()
	var eingefroren: KernFork = KernFork.erzeugen(&"zwischenstand", KernFork.KEIN_ERSATZ, _v)
	var kopf: PlatzKopf = PlatzKopf.new()
	kopf.spielzeit_s = T
	_speicher.zwischenstand_schreiben_in_scheiben(T, eingefroren.platz_abschnitte(), kopf, 0)
	var stand: LadeStand = _dekodieren(_speicher.zwischenstand_bytes(T))
	stand.wartende_kommandos = []
	var ohne: KernFork = KernFork.aus_stand(stand, _v)
	assert_int(ohne.kommandos_pruefsumme()).is_not_equal(eingefroren.kommandos_pruefsumme())
	var verwaltung: KontrollVerwaltung = KontrollVerwaltung.new(2, VERSUCHE_MAX, _nachweis)
	verwaltung.zwischenstand_anlegen(eingefroren, 0)
	var auftrag: KontrollAuftrag = KontrollAuftrag.new()
	auftrag.t_z = T
	auftrag.eingriff_id = 1
	verwaltung.auftrag_ablegen(auftrag)
	verwaltung.halte_setzen(T, T + 50, -1)
	var wert: Dictionary = verwaltung.verwaltung_lesen()
	var neu: KontrollVerwaltung = KontrollVerwaltung.new(2, VERSUCHE_MAX, _nachweis)
	var ohne_kommando: Callable = func(_bytes: PackedByteArray) -> LadeStand: return stand
	neu.laden_vorbereiten(ohne_kommando, _v, _fehler, 0)
	neu.verwaltung_laden(wert, {T: PackedByteArray([1])}, [])
	assert_object(neu.versuch_starten(T, 1, _log)).is_null()
	assert_int(_nachweis.nicht_ermittelt_aufrufe.size()).is_equal(1)
