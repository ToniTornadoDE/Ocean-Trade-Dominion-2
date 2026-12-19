## Prüft Anmeldung und Ladebeginn im Produktionsstart (einstieg/002, AC-3, ADR-0003 §2, ADR-0002 §15): Die Quelle
## `einstieg` ist vor `laden_starten` angemeldet, der Host ruft es genau einmal, `geladen` kommt genau einmal mit
## einem Code L1 bis L10, und die Quelle erhält ihren Wert nur nach gelungenem Laden (L1).
## Hauptszene mit der echten [SpeicherBruecke] über dem [FakeAdapter] (kein Web-Tag), echtem Kern und Systemen.
extends GdUnitTestSuite

const ErsetzenAufbauKlasse: GDScript = preload("res://tests/support/ersetzen_aufbau.gd")
const HOST_SZENE: String = "res://src/host/host.tscn"
const SCHEIBEN: String = "res://tests/fixtures/host/scheiben_werte.json"
const CODES: Array[StringName] = [&"L1", &"L2", &"L3", &"L4", &"L5", &"L6", &"L7", &"L8", &"L9", &"L10"]


## Kern, der die Reihenfolge vor `laden_starten` festhält.
class LadeKern extends Kern:
	var laden_aufrufe: int = 0
	var einstieg_angemeldet_beim_laden: bool = false
	var stand: Spielstand = null

	func laden_starten(stand_quelle: Callable) -> bool:
		laden_aufrufe += 1
		einstieg_angemeldet_beim_laden = stand != null and stand.eigenabschnitte_ziehen().has(&"einstieg")
		return super.laden_starten(stand_quelle)


## Quelle, die jedes `laden` zählt.
class ZaehlQuelle extends EinstiegFortschritt:
	var laden_aufrufe: int = 0

	func laden(wert: Variant) -> void:
		laden_aufrufe += 1
		super.laden(wert)


var _kern: LadeKern = null
var _quelle: ZaehlQuelle = null
var _codes: Array[StringName] = []
var _uhr_us: int = 0
var _adapter_vorbereiten: Callable = Callable()
var _vor_signal: Array[int] = []
var _max_fps_vorher: int = 0


func before_test() -> void:
	_max_fps_vorher = Engine.max_fps
	_kern = null
	_quelle = ZaehlQuelle.new()
	_codes = []
	_uhr_us = 0
	_adapter_vorbereiten = Callable()
	_vor_signal = []


func after_test() -> void:
	Engine.max_fps = _max_fps_vorher


func _hauptszene() -> Host:
	var host: Host = load(HOST_SZENE).instantiate()
	host.eingaben_anpassen = func(e: Host.Eingaben) -> void:
		e.uhr_quelle = func() -> float: return 1_700_000_000
		e.scheiben_zeit = func() -> int:
			_uhr_us += 1000
			return _uhr_us
		e.scheibe_uhr = e.scheiben_zeit
		e.tag_quelle = func(_name: StringName) -> bool: return false
		e.scheiben_werte = HostScheiben.Werte.aus_text(FileAccess.get_file_as_string(SCHEIBEN))
		e.fehler_senke = func(_art: StringName) -> void: pass
		e.max_fps_schnittstelle = HostTakt.MaxFps.new()
		e.einstieg_quelle = _quelle
		var stand: Spielstand = e.spielstand_fabrik.call()
		e.kern_fabrik = func(uhr: UhrPort, sch: ScheibenPort, sp: SpeicherPort, r: Regeldaten,
				hf: RefCounted, ein: KernEinstellungen) -> Kern:
			_kern = LadeKern.new(uhr, sch, sp, r, hf, ein)
			_kern.stand = stand
			return _kern
		if _adapter_vorbereiten.is_valid():
			e.adapter_fabrik = _adapter_vorbereiten
		e.speicher.geladen.connect(func(le: LadeErgebnis) -> void:
			_vor_signal.append(_quelle.laden_aufrufe)
			_codes.append(le.code))
	add_child(host)
	return auto_free(host)


# AC-3: leerer Speicher, genau ein `geladen` mit Code aus L1 bis L10, ein Ladebeginn, Quelle vorher angemeldet.
func test_ac3_leerer_speicher_meldet_genau_einmal_einen_code_und_ruft_laden_einmal() -> void:
	var host: Host = _hauptszene()
	var erg: Host.Ergebnis = host.start_ergebnis()
	assert_str(String(erg.fehler)).is_empty()
	assert_int(_kern.laden_aufrufe).is_equal(1)
	assert_bool(_kern.einstieg_angemeldet_beim_laden).is_true()
	assert_int(_codes.size()).is_equal(1)
	assert_bool(CODES.has(_codes[0])).is_true()
	assert_str(String(_codes[0])).is_equal("L2")
	assert_object(erg.lader).is_not_null()
	assert_int(erg.lader.laden_aufrufe).is_equal(1)


# AC-3: Die Quelle erhält bei L2 keinen Wert (ADR-0002 §15), und `laden_beginnen` startet kein zweites Mal.
func test_ac3_quelle_erhaelt_bei_l2_keinen_wert_und_zweites_laden_beginnen_ist_false() -> void:
	var host: Host = _hauptszene()
	assert_int(_quelle.laden_aufrufe).is_equal(0)
	assert_bool(host.laden_beginnen(host.start_ergebnis(), Callable())).is_false()
	assert_int(_kern.laden_aufrufe).is_equal(1)


# AC-3: Die Produktions-Eingaben tragen die Quelle `einstieg`; im Start ist genau diese Instanz beim Spielstand angemeldet.
func test_ac3_produktions_eingaben_tragen_die_einstieg_quelle() -> void:
	var host: Host = auto_free(load(HOST_SZENE).instantiate())
	var e: Host.Eingaben = host.produktions_eingaben()
	assert_bool(e.einstieg_quelle is EinstiegFortschritt).is_true()
	var host2: Host = _hauptszene()
	assert_object(host2.start_ergebnis().spielstand._quellen[&"einstieg"]).is_same(_quelle)


# AC-3: Nach gelungenem Laden (L1) erhält die Quelle den Wert genau einmal, vor dem Signal `geladen`.
func test_ac3_quelle_erhaelt_den_wert_nach_gelungenem_laden_vor_dem_signal() -> void:
	var adapter: FakeAdapter = FakeAdapter.new()
	var spielstand: Spielstand = Spielstand.new()
	var q: ZaehlQuelle = ZaehlQuelle.new()
	spielstand.eigenabschnitt_anmelden(q)
	var abschnitte: Dictionary = StFixture.abschnitte_mit_kern()
	abschnitte["einstieg"] = PlatzFormat.Abschnitt.new(1, {"teil1_fertig": 1, "teil2_fertig": 0})
	var platz: PackedByteArray = PlatzFormat.bauen(StFixture.kopf(), abschnitte, StFixture.uhr()).bytes
	adapter.schreiben(1, AdapterFormat.STORE_PLAETZE, "A".to_utf8_buffer(), platz, 0)
	var bruecke: SpeicherBruecke = SpeicherBruecke.new(spielstand, null, Callable())
	# Die Fixture trägt die Abschnitte alpha (Version 2) und beta (Version 1); dafür stehen Test-Systeme bereit.
	var module: Callable = func() -> Array[Fachsystem]:
		var liste: Array[Fachsystem] = [TestSystemBasis.new(&"alpha", 2), TestSystemBasis.new(&"beta", 1)]
		return liste
	var lader: HostLaden = HostLaden.new(spielstand, adapter, bruecke, module,
			{&"einstieg": q, &"messung": ErsetzenAufbauKlasse.StubQuelle.new(&"messung")})
	var vorher: Array[int] = []
	bruecke.geladen.connect(func(le: LadeErgebnis) -> void:
		vorher.append(q.laden_aufrufe)
		_codes.append(le.code))
	bruecke.laden_starten(null)
	assert_int(lader.laden_aufrufe).is_equal(1)
	assert_int(_codes.size()).is_equal(1)
	assert_str(String(_codes[0])).is_equal("L1")
	assert_int(q.laden_aufrufe).is_equal(1)
	assert_array(vorher).is_equal([1])
	assert_bool(q.teil1_fertig()).is_true()
	assert_bool(q.teil2_fertig()).is_false()


# Der Lader hält die Brücke nur schwach (ein Callable hält ohnehin keine Referenz): Nach dem Loslassen sind beide frei.
func test_bruecke_und_lader_bilden_keinen_referenzzyklus() -> void:
	var spielstand: Spielstand = Spielstand.new()
	var bruecke: SpeicherBruecke = SpeicherBruecke.new(spielstand, null, Callable())
	var lader: HostLaden = HostLaden.new(spielstand, FakeAdapter.new(), bruecke, Callable(), {})
	var wr_lader: WeakRef = weakref(lader)
	var wr_bruecke: WeakRef = weakref(bruecke)
	lader = null
	bruecke = null
	assert_object(wr_bruecke.get_ref()).is_null()
	assert_object(wr_lader.get_ref()).is_null()


# Die Pipeline bleibt bis `fertig` gehalten (der Web-Adapter antwortet asynchron) und wird danach freigegeben.
func test_pipeline_wird_bis_zum_ergebnis_gehalten_und_danach_freigegeben() -> void:
	var adapter: FakeAdapter = FakeAdapter.new()
	var spielstand: Spielstand = Spielstand.new()
	var bruecke: SpeicherBruecke = SpeicherBruecke.new(spielstand, null, Callable())
	var lader: HostLaden = HostLaden.new(spielstand, adapter, bruecke, Callable(), {})
	bruecke.laden_starten(null)
	await get_tree().process_frame
	assert_bool(lader.laeuft()).is_false()


# AC-3 über die Hauptszene mit L1: ein echter Platz im FakeAdapter; die Quelle erhält den Wert genau einmal.
func test_ac3_hauptszene_l1_quelle_erhaelt_den_wert_genau_einmal_vor_geladen() -> void:
	var aufbau: EchterKernAufbau = EchterKernAufbau.bauen()
	assert_bool(aufbau.gruenden()).is_true()
	var abschnitte: Dictionary = {}
	for schreiber: AbschnittSchreiber in aufbau.kern.abschnitte_schreiben(true):
		abschnitte[String(schreiber.schluessel)] = PlatzFormat.Abschnitt.new(schreiber.version, schreiber.werte())
	abschnitte["einstieg"] = PlatzFormat.Abschnitt.new(1, {"teil1_fertig": 1, "teil2_fertig": 1})
	var kopf: PlatzFormat.Kopf = PlatzFormat.Kopf.new()
	kopf.schema_version = 1
	kopf.regeldaten_version = aufbau.befund.regeln.version()
	kopf.generation = 1
	kopf.sicherungsnummer = 1
	var platz: PackedByteArray = PlatzFormat.bauen(kopf, abschnitte, aufbau.uhr).bytes
	var adapter: FakeAdapter = FakeAdapter.new()
	adapter.schreiben(1, AdapterFormat.STORE_PLAETZE, "A".to_utf8_buffer(), platz, 0)
	_adapter_vorbereiten = func() -> SpeicherAdapter: return adapter
	var vorher: Array[int] = []
	_vor_signal = vorher
	var host: Host = _hauptszene()
	assert_str(String(host.start_ergebnis().fehler)).is_empty()
	assert_int(_codes.size()).is_equal(1)
	assert_str(String(_codes[0])).is_equal("L1")
	assert_int(_quelle.laden_aufrufe).is_equal(1)
	assert_array(vorher).is_equal([1])
	assert_bool(_quelle.teil1_fertig() and _quelle.teil2_fertig()).is_true()
