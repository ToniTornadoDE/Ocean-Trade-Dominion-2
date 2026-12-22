## Prüft Adapterwahl und Anmeldungen vor dem Laden im Host (Host-Story 010; ADR-0003 §2).
## Ein gemeinsames Aufruf-Protokoll ordnet alle Anmeldungen und `laden_starten`. Kern und
## Spielstand sind Fakes mit demselben Schnittstellen-Typ wie die echten Klassen.
extends GdUnitTestSuite

const FIXTURE: String = "res://tests/fixtures/host/scheiben_werte.json"
const DROSSEL_FIXTURE: String = "res://tests/fixtures/host/drosselung_werte.json"
const HOST_SZENE: String = "res://src/host/host.tscn"
const UHR_START_S: int = 1_700_000_000


## Kern, der `nachweis_anmelden` und `laden_starten` in das gemeinsame Protokoll schreibt.
class ProtokollKern extends Kern:
	var protokoll: Array[String] = []
	var nachweise: Array = []
	var laden_aufrufe: int = 0

	func _init(uhr: UhrPort, scheiben: ScheibenPort, speicher: SpeicherPort, regeln: Regeldaten,
			hausfarben: RefCounted, einstellungen: KernEinstellungen) -> void:
		super._init(uhr, scheiben, speicher, regeln, hausfarben, einstellungen)

	func nachweis_anmelden(port: NachweisPort) -> void:
		protokoll.append("nachweis")
		nachweise.append(port)

	func laden_starten(_stand_quelle: Callable) -> bool:
		protokoll.append("laden_starten")
		laden_aufrufe += 1
		return true


## Spielstand, der Anmeldungen und den Platzschreiber-Bau festhält.
class ProtokollSpielstand extends Spielstand:
	var protokoll: Array[String] = []
	var uhr_beim_platzbau: UhrPort = null
	var adapter_beim_platzbau: SpeicherAdapter = null

	func eigenabschnitt_anmelden(quelle: EigenabschnittQuelle) -> void:
		protokoll.append("anmelden:" + String(quelle.schluessel()))
		super.eigenabschnitt_anmelden(quelle)

	func platz_schreiber_bauen(adapter: SpeicherAdapter, uhr: UhrPort, platz_frist_ms: int,
			generation: int, nummer_a: int, nummer_b: int) -> PlatzSchreiber:
		uhr_beim_platzbau = uhr
		adapter_beim_platzbau = adapter
		return super.platz_schreiber_bauen(adapter, uhr, platz_frist_ms, generation, nummer_a, nummer_b)


class AnmeldeQuelle extends EigenabschnittQuelle:
	var _schluessel: StringName

	func _init(schluessel_: StringName) -> void:
		_schluessel = schluessel_

	func schluessel() -> StringName: return _schluessel
	func version() -> int: return 1
	func wert_lesen() -> Variant: return {}
	func migrieren(_von_version: int, wert: Variant) -> Variant: return wert
	func leer() -> Variant: return {}
	func neue_welt_wert() -> Variant: return {}
	func laden(_wert: Variant) -> void: pass


class AnmeldeNachweis extends NachweisPort:
	func naechste_grenze_s() -> int: return -1
	func fensterende_erreicht(_t_ende: int, _vor_log_index: int, _sichten: LesesichtRegister) -> void: pass
	func zielzeit_bestaetigt(_t_ziel: int) -> void: pass
	func zwischenstand_angelegt(_t_z: int, _eingriff_log_index: int, _sichten: LesesichtRegister) -> void: pass
	func kommando_angenommen(_kommando: Kommando, _log_index: int, _zeit: int, _wirkung: Wirkung, _sichten: LesesichtRegister) -> Array[KontrollAuftrag]:
		return []
	func kontrolle_gestartet(_t_z: int, _ohne_eingriff: int, _versuch: int) -> void: pass

	func besuch_begonnen(_spielzeit_s: int) -> void: pass

	func kontrolle_am_halt(_t_z: int, _ohne_eingriff: int, _t_ende: int, _sichten: LesesichtRegister) -> void: pass
	func kontrolle_nicht_ermittelt(_t_z: int, _ohne_eingriff: int, _grund: StringName) -> void: pass
	func zuruecksetzen(_fensterdaten: Variant) -> void: pass
	func fensterdaten_lesen() -> Variant: return null


var _tags: Dictionary = {}
var _spielstand: ProtokollSpielstand = null


func before_test() -> void:
	_tags = {}
	_spielstand = null


func _tag(name: StringName) -> bool:
	return _tags.get(name, false)


func _kern_fabrik(uhr: UhrPort, scheiben: ScheibenPort, speicher: SpeicherPort, regeln: Regeldaten,
		hausfarben: RefCounted, einstellungen: KernEinstellungen) -> Kern:
	return ProtokollKern.new(uhr, scheiben, speicher, regeln, hausfarben, einstellungen)


func _spielstand_fabrik() -> Spielstand:
	_spielstand = ProtokollSpielstand.new()
	return _spielstand


func _werte() -> HostScheiben.Werte:
	var roh: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(FIXTURE))
	var b: Dictionary = roh["klasse_b"]
	var d: Dictionary = {}
	for schluessel: String in b:
		d[StringName(schluessel)] = Ganzzahl.lesen(b[schluessel]).wert
	return HostScheiben.Werte.aus_dictionary(d)


func _eingaben() -> Host.Eingaben:
	var e: Host.Eingaben = Host.Eingaben.new()
	e.regeldaten_roh = RegeldatenVarianten.roh(RegeldatenVarianten.R1_M)
	e.darstellung_roh = RegeldatenVarianten.darstellung_roh()
	e.scheiben_werte = _werte()
	e.speicher = FakeSpeicher.new()
	e.uhr_quelle = func() -> float: return UHR_START_S
	e.tag_quelle = _tag
	e.kern_fabrik = _kern_fabrik
	e.spielstand_fabrik = _spielstand_fabrik
	e.einstieg_quelle = AnmeldeQuelle.new(&"einstieg")
	e.logbuch_quelle = AnmeldeQuelle.new(&"logbuch")
	e.messung_quelle = AnmeldeQuelle.new(&"messung")
	e.nachweis = AnmeldeNachweis.new()
	return e


func _host() -> Host:
	return auto_free(load(HOST_SZENE).instantiate())


func test_web_waehlt_idb_adapter() -> void:
	_tags[&"web"] = true
	var e: Host.Ergebnis = _host().starten(_eingaben())
	assert_bool(e.adapter is IdbAdapter).is_true()


func test_ohne_web_waehlt_fake_adapter() -> void:
	var e: Host.Ergebnis = _host().starten(_eingaben())
	assert_bool(e.adapter is FakeAdapter).is_true()


func test_anmeldungen_stehen_vor_laden_starten() -> void:
	_tags[&"web"] = true
	var host: Host = _host()
	var e: Host.Ergebnis = host.starten(_eingaben())
	assert_bool(host.laden_beginnen(e, Callable())).is_true()
	var kern: ProtokollKern = e.kern as ProtokollKern
	assert_array(_spielstand.protokoll).is_equal(["anmelden:einstieg", "anmelden:logbuch", "anmelden:messung"])
	assert_array(kern.protokoll).is_equal(["nachweis", "laden_starten"])


func test_logbuch_fehlt_ausserhalb_des_web_builds() -> void:
	var host: Host = _host()
	var e: Host.Ergebnis = host.starten(_eingaben())
	host.laden_beginnen(e, Callable())
	assert_array(_spielstand.protokoll).is_equal(["anmelden:einstieg", "anmelden:messung"])


func test_nachweis_genau_einmal() -> void:
	var host: Host = _host()
	var e: Host.Ergebnis = host.starten(_eingaben())
	var kern: ProtokollKern = e.kern as ProtokollKern
	assert_int(kern.nachweise.size()).is_equal(1)
	assert_bool(host.nachweis_anmelden(e, AnmeldeNachweis.new())).is_false()
	assert_str(String(e.fehler)).is_equal(String(Host.FEHLER_NACHWEIS))
	assert_int(kern.nachweise.size()).is_equal(1)


func test_zweiter_nachweis_verhindert_das_laden() -> void:
	var host: Host = _host()
	var e: Host.Ergebnis = host.starten(_eingaben())
	host.nachweis_anmelden(e, AnmeldeNachweis.new())
	assert_bool(host.laden_beginnen(e, Callable())).is_false()
	assert_int((e.kern as ProtokollKern).laden_aufrufe).is_equal(0)


func test_laden_starten_nur_einmal_je_start() -> void:
	var host: Host = _host()
	var e: Host.Ergebnis = host.starten(_eingaben())
	assert_bool(host.laden_beginnen(e, Callable())).is_true()
	assert_bool(host.laden_beginnen(e, Callable())).is_false()
	assert_int((e.kern as ProtokollKern).laden_aufrufe).is_equal(1)


func test_neuer_start_erlaubt_neues_laden() -> void:
	var host: Host = _host()
	var e1: Host.Ergebnis = host.starten(_eingaben())
	host.laden_beginnen(e1, Callable())
	var e2: Host.Ergebnis = host.starten(_eingaben())
	assert_bool(host.laden_beginnen(e2, Callable())).is_true()


func test_zweite_quelle_je_schluessel_laesst_den_start_scheitern() -> void:
	var e: Host.Eingaben = _eingaben()
	e.messung_quelle = AnmeldeQuelle.new(&"einstieg")
	var host: Host = _host()
	var ergebnis: Host.Ergebnis = host.starten(e)
	assert_str(String(ergebnis.fehler)).is_equal(String(Host.FEHLER_ANMELDUNG))
	assert_bool(host.laden_beginnen(ergebnis, Callable())).is_false()
	assert_int((ergebnis.kern as ProtokollKern).laden_aufrufe).is_equal(0)


func test_laden_vor_start_ohne_kern_liefert_false() -> void:
	var host: Host = _host()
	assert_bool(host.laden_beginnen(Host.Ergebnis.new(), Callable())).is_false()


## AC-B1: der Platzschreiber erhält dieselbe HostUhr wie der Kern.
func test_ac_b1_platzschreiber_erhaelt_dieselbe_host_uhr() -> void:
	var host: Host = _host()
	var e: Host.Ergebnis = host.starten(_eingaben())
	var schreiber: PlatzSchreiber = host.platz_schreiber_bauen(e, 1000, 1, SicherungRegeln.UNGUELTIG, SicherungRegeln.UNGUELTIG)
	assert_object(schreiber).is_not_null()
	assert_bool(_spielstand.uhr_beim_platzbau == e.uhr).is_true()
	# Der Merker sitzt vor dem Adapter und merkt den Stand für Export und Import.
	assert_bool(_spielstand.adapter_beim_platzbau == e.merker).is_true()
	assert_bool(e.merker.innen() == e.adapter).is_true()


## AC-B2: Klasse-B-Befunde und Entwicklerprotokoll des Laders erreichen die Host-Ergebnisse.
func test_ac_b2_klasse_b_befunde_liegen_im_ergebnis() -> void:
	var e: Host.Eingaben = _eingaben()
	e.regeldaten_roh = FileAccess.get_file_as_string("res://assets/data/regeldaten/regeldaten.json")
	e.vorgaben_roh = FileAccess.get_file_as_string("res://assets/data/stellschrauben/vorgaben.json")
	e.stellschrauben_roh = FileAccess.get_file_as_string("res://assets/data/stellschrauben/stellschrauben.json")
	e.darstellung_roh = FileAccess.get_file_as_string("res://assets/data/darstellung/weltkarte.json")
	var ergebnis: Host.Ergebnis = _host().starten(e)
	assert_str(String(ergebnis.fehler)).is_empty()
	assert_bool(ergebnis.brennpunkte_regeln == ergebnis.befund.brennpunkte_regeln).is_true()
	assert_bool(ergebnis.ereignis_regeln == ergebnis.befund.ereignis_regeln).is_true()
	assert_object(ergebnis.brennpunkte_regeln).is_not_null()
	assert_array(ergebnis.protokoll).is_equal(ergebnis.befund.protokoll)


func test_ac_b2_protokoll_geht_an_die_senke() -> void:
	var v1: Verstoss = Verstoss.new()
	var v2: Verstoss = Verstoss.new()
	var erhalten: Array[Verstoss] = []
	Host.protokoll_weiterreichen([v1, v2] as Array[Verstoss], func(v: Verstoss) -> void: erhalten.append(v))
	assert_array(erhalten).is_equal([v1, v2])


func test_ac_b2_protokoll_senke_wird_im_start_gerufen() -> void:
	var gesehen: Array[Verstoss] = []
	var e: Host.Eingaben = _eingaben()
	e.protokoll_senke = func(v: Verstoss) -> void: gesehen.append(v)
	var ergebnis: Host.Ergebnis = _host().starten(e)
	assert_int(gesehen.size()).is_equal(ergebnis.befund.protokoll.size())


## Teil von AC-B3: mit Werten verbindet der Host die Drosselung beim Start; ohne bleibt sie aus.
func test_ac_b3_teil_drosselung_wird_beim_start_gesetzt() -> void:
	var e: Host.Eingaben = _eingaben()
	var roh: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(DROSSEL_FIXTURE))
	var d: Dictionary = {}
	for schluessel: String in roh["klasse_b"]:
		d[StringName(schluessel)] = Ganzzahl.lesen(roh["klasse_b"][schluessel]).wert
	e.drossel_werte = Drosselung.Werte.aus_dictionary(d)
	var ergebnis: Host.Ergebnis = _host().starten(e)
	assert_object(ergebnis.drosselung).is_not_null()
	ergebnis.drosselung.scheibe_melden(1000, 0, 16667)
	assert_bool(ergebnis.scheiben.gedrosselt()).is_false()


func test_ohne_drossel_werte_keine_drosselung() -> void:
	var ergebnis: Host.Ergebnis = _host().starten(_eingaben())
	assert_object(ergebnis.drosselung).is_null()


# simulationskern/073: Der Start meldet die Sichten der Darstellung genau einmal am Kern an.
func test_start_meldet_die_sichten_der_darstellung_am_kern_an() -> void:
	var e: Host.Ergebnis = _host().starten(_eingaben())
	assert_array(e.kern._sichten_angemeldet).contains_exactly_in_any_order(Host.sichten_der_darstellung())
