## Story 048: Der Kern wählt das Kodieren in Scheiben (Spielstand AC-1 bis AC-3; ADR-0002 §10; GDD Regeln 8 und 10).
## Echter Kern mit echten Testsystemen, ein Port auf den echten [PlatzSchreiber] und den [FakeAdapter] (`FS`). Der Port
## kodiert wahlweise in Scheiben oder in einem Zug; beide Wege müssen denselben Platz ergeben.
extends GdUnitTestSuite

const C_MAX_US: int = 2000
const ART_ZUG: StringName = &"test_zug"


## Port auf den [PlatzSchreiber]; zählt die Wege und misst jede Scheibe.
## Ein Terminsystem, das bei jedem Ereignis die sichtbare Zeit um 30 Sekunden weiterrückt (Ereignisrand mit Sicherung).
class ZeitTermine extends TestSystemTermine:
	var weiter: Callable = Callable()

	func ereignis_behandeln(ereignis: Ereignis) -> void:
		super.ereignis_behandeln(ereignis)
		if weiter.is_valid():
			weiter.call()


class SchichtPort extends SpeicherPort:
	var schreiber: PlatzSchreiber
	var versionen: Dictionary = {}
	var lade_ergebnis: LadeErgebnis = null
	var in_scheiben: bool = true
	var zug_aufrufe: int = 0
	var scheiben_start: int = 0
	var scheiben_aufrufe: int = 0
	var letztes_log_ende: int = -2
	## Die Bytes des ersten bestätigten Platzes (gleicher Kernzustand in beiden Wegen).
	var erster_platz: PackedByteArray = PackedByteArray()

	func laden_starten(_regeln: Regeldaten) -> void:
		geladen.emit(lade_ergebnis)

	func _platz(abschnitte: Dictionary) -> Dictionary:
		var platz: Dictionary = {}
		for schluessel: Variant in abschnitte.keys():
			platz[schluessel] = PlatzFormat.Abschnitt.new(versionen.get(String(schluessel), 1), abschnitte[schluessel])
		return platz

	func platz_schreiben(abschnitte: Dictionary, kopf: PlatzKopf) -> int:
		zug_aufrufe += 1
		return schreiber.schreiben(_platz(abschnitte), kopf)

	func platz_schreiben_in_scheiben(abschnitte: Dictionary, kopf: PlatzKopf, c_max_us: int, log_ende: int) -> int:
		if not in_scheiben or c_max_us <= 0:
			return platz_schreiben(abschnitte, kopf)
		scheiben_start += 1
		letztes_log_ende = log_ende
		return schreiber.schreiben_in_scheiben(_platz(abschnitte), kopf, c_max_us, log_ende)

	func kodieren_offen() -> bool:
		return schreiber.kodiert()

	func kodieren_scheibe(scheiben: ScheibenPort, budget_us: int) -> bool:
		scheiben_aufrufe += 1
		return schreiber.scheibe(scheiben, budget_us)

	func kodieren_verwerfen() -> bool:
		return schreiber.kodieren_verwerfen()

	func journal_anhaengen(_log_index: int, _kommando: Kommando) -> int:
		return 0

	func journal_kuerzen(_log_ende: int) -> int:
		return 0

	func klein_schreiben(_schluessel: StringName, _wert: int) -> int:
		return 0

	func schreibt() -> bool:
		return schreiber.schreibt()

	func generation() -> int:
		return 1

	func welt_anlegen(_abschnitte: Dictionary, _kopf: PlatzKopf) -> int:
		return 7


var _sz: SzFabrik.SzAufbau
var _kern: Kern
var _port: SchichtPort
var _adapter: FakeAdapter
var _spielstand: Spielstand
var _sicht: FakeSichtbarkeit
var _termine: ZeitTermine
var _ms: int = 1000000


func _bauen(in_scheiben: bool) -> void:
	_sz = SzFabrik.sz_bauen()
	_adapter = FakeAdapter.new()
	_spielstand = Spielstand.new()
	_port = SchichtPort.new()
	_port.in_scheiben = in_scheiben
	_kern = Kern.new(_sz.uhr, _sz.scheibe, _port, _sz.regeln, null, KernEinstellungen.new())
	assert_bool(_kern.klasse_b_uebernehmen(Fracht30Lauf.klasse_b_lesen())).is_true()
	_kern.rueckstand_max_setzen(10)
	_kern.nachhol_sicherung_setzen(30)
	_kern.ereignisse_je_sekunde_setzen(7000)
	_termine = ZeitTermine.new(&"ereignisse", ART_ZUG, [10, 11, 12] as Array[int])
	_termine.weiter = func() -> void:
		_ms += 30000
		_kern.sichtbare_zeit_setzen(_ms)
	var vorgaben: Dictionary = {_termine.schluessel(): _termine}
	for s: Fachsystem in TestsystemeFabrik.testsysteme_alle(vorgaben):
		_kern.modul_registrieren(s)
	assert_bool(_kern.starten()).is_true()
	for schreiber: AbschnittSchreiber in _kern.abschnitte_schreiben():
		_port.versionen[String(schreiber.schluessel)] = schreiber.version
	_port.schreiber = _spielstand.platz_schreiber_bauen(_adapter, _sz.uhr, 5000, 1,
			SicherungRegeln.UNGUELTIG, SicherungRegeln.UNGUELTIG)
	_port.schreiber.geschrieben.connect(func(id: int, e: StringName) -> void:
		if e == &"ok" and _port.erster_platz.is_empty():
			for name: String in ["A", "B"]:
				var bytes: PackedByteArray = _platz_bytes(name)
				if not bytes.is_empty():
					_port.erster_platz = bytes
		_port.geschrieben.emit(id, e))
	_sicht = FakeSichtbarkeit.new(_kern.sichtbarkeit_setzen)
	_ms = 1000000
	_kern.sichtbare_zeit_setzen(_ms)


func _nachholen_bis_ende() -> void:
	_sz.uhr.vorwaerts(100)
	_kern.zeit_pruefen()
	var phase: int = _sz.phasen[ART_ZUG] as int
	for ereignis: Ereignis in _termine.geplante_ereignisse():
		assert_bool(_kern.warteschlange().planen(ereignis, phase, Fehlerzaehler.new())).is_true()
	var n: int = 0
	while (_kern.arbeit_offen() or _port.kodieren_offen()) and n < 5000:
		_kern.bild()
		n += 1
	assert_bool(_kern.arbeit_offen() or _port.kodieren_offen()).is_false()


func _platz_bytes(name: String) -> PackedByteArray:
	return _adapter.wert_lesen(AdapterFormat.STORE_PLAETZE, name.to_utf8_buffer())


# AC-1: Der Kern übergibt den Platz dem Scheibenweg mit c_max_us und log_ende
func test_ac1_der_kern_startet_am_ereignisrand_das_kodieren_in_scheiben_mit_c_max_us() -> void:
	_bauen(true)

	_nachholen_bis_ende()

	assert_int(_kern.c_max_us()).is_equal(C_MAX_US)
	assert_int(_port.scheiben_start).is_greater_equal(1)
	assert_int(_port.zug_aufrufe).is_equal(0)
	assert_int(_port.letztes_log_ende).is_greater_equal(0)


# AC-1: Der erste Platz kommt byteweise gleich dem Weg in einem Zug an. Der Kernzustand bis zu diesem Platz ist in
# beiden Läufen derselbe; spätere Plätze unterscheiden sich, weil ein laufendes Kodieren ein zweites Schreiben sperrt.
func test_ac1_der_erste_platz_kommt_byteweise_gleich_dem_weg_in_einem_zug_an() -> void:
	_bauen(false)
	_nachholen_bis_ende()
	var zug: PackedByteArray = _port.erster_platz
	assert_int(_port.zug_aufrufe).is_greater_equal(1)
	assert_int(zug.size()).is_greater(0)

	_bauen(true)
	_nachholen_bis_ende()

	assert_int(_port.zug_aufrufe).is_equal(0)
	assert_bool(_port.erster_platz == zug).is_true()


# AC-2: Scheiben aus dem Restbudget, keine über c_max_us (gemessen vom Kodierer selbst)
func test_ac2_keine_scheibe_ueberschreitet_c_max_us() -> void:
	_bauen(true)

	_nachholen_bis_ende()

	assert_int(_port.scheiben_aufrufe).is_greater_equal(1)
	assert_int(_port.schreiber.groesste_scheibe_us()).is_greater(0)
	assert_int(_port.schreiber.groesste_scheibe_us()).is_less_equal(C_MAX_US)
	assert_bool(_port.kodieren_offen()).is_false()


# AC-2: Ein laufendes Kodieren sperrt ein zweites Platzschreiben
func test_ac2_ein_laufendes_kodieren_sperrt_ein_zweites_platzschreiben() -> void:
	_bauen(true)
	_sz.uhr.vorwaerts(100)
	_kern.zeit_pruefen()
	var erster: int = _port.platz_schreiben_in_scheiben({"kern": {"a": 1}}, PlatzKopf.new(), C_MAX_US, 0)

	var zweiter: int = _port.platz_schreiben_in_scheiben({"kern": {"a": 1}}, PlatzKopf.new(), C_MAX_US, 0)

	assert_int(erster).is_greater(0)
	assert_int(zweiter).is_equal(-1)
	assert_bool(_port.kodieren_offen()).is_true()


# Beim Verstecken wird ein offenes Kodieren verworfen und der aktuelle Stand in einem Zug geschrieben
func test_verstecken_verwirft_ein_offenes_kodieren_und_schreibt_den_stand_in_einem_zug() -> void:
	_bauen(true)
	_sz.uhr.vorwaerts(100)
	_kern.zeit_pruefen()
	_port.platz_schreiben_in_scheiben({"kern": {"a": 1}}, PlatzKopf.new(), C_MAX_US, 0)
	assert_bool(_port.kodieren_offen()).is_true()
	assert_int(_adapter.schreibvorgaenge()).is_equal(0)

	_sicht.versteckt_melden()

	assert_bool(_port.kodieren_offen()).is_false()
	assert_int(_port.zug_aufrufe).is_equal(1)
	assert_int(_adapter.schreibvorgaenge()).is_equal(1)
	var platz: LadePipeline.GelesenerPlatz = LadePipeline.platz_pruefen(&"A", _platz_bytes("A"))
	if platz == null:
		platz = LadePipeline.platz_pruefen(&"B", _platz_bytes("B"))
	assert_object(platz).is_not_null()
	# Der Kopf stammt vom Kern (seine Regeldaten-Version), nicht von der verworfenen Probe (Version 0).
	assert_int(platz.regeldaten_version).is_equal(_sz.regeln.version())


# Blockiert ein offener Journal-Eintrag das Schreiben, bleibt das Kodieren offen
func test_verstecken_laesst_das_kodieren_offen_wenn_ein_neuer_platz_blockiert_ist() -> void:
	_bauen(true)
	_sz.uhr.vorwaerts(100)
	_kern.zeit_pruefen()
	_port.platz_schreiben_in_scheiben({"kern": {"a": 1}}, PlatzKopf.new(), C_MAX_US, 0)
	_port.schreiber.eintrag_offen = true

	_port.kodieren_verwerfen()

	assert_bool(_port.kodieren_offen()).is_true()


# Scheitern in scheibe(): gescheitert und nicht gesichert
func test_ein_kodierfehler_in_der_scheibe_meldet_gescheitert_und_nicht_gesichert() -> void:
	_bauen(true)
	var ergebnisse: Array[StringName] = []
	_port.schreiber.geschrieben.connect(func(_id: int, e: StringName) -> void: ergebnisse.append(e))
	_port.platz_schreiben_in_scheiben({"kern": {"f": 1.5}}, PlatzKopf.new(), C_MAX_US, 0)
	var n: int = 0
	while _port.kodieren_offen() and n < 1000:
		_port.kodieren_scheibe(_sz.scheibe, C_MAX_US)
		n += 1

	assert_array(ergebnisse).is_equal([&"gescheitert"] as Array[StringName])
	assert_bool(_port.schreiber.nicht_gesichert()).is_true()
	assert_bool(_port.schreiber.schreibt()).is_false()


# Frist während des Kodierens: nicht gesichert
func test_die_frist_zaehlt_waehrend_des_kodierens() -> void:
	_bauen(true)
	_port.schreiber.sichtbare_zeit_setzen(1000)
	_port.platz_schreiben_in_scheiben({"kern": {"a": 1}}, PlatzKopf.new(), C_MAX_US, 0)
	assert_bool(_port.schreiber.nicht_gesichert()).is_false()

	_port.schreiber.sichtbare_zeit_setzen(1000 + 5001)

	assert_bool(_port.schreiber.nicht_gesichert()).is_true()


## Rechner, der in jedem Durchlauf das ganze angebotene Budget verbraucht (ein Nachholen ohne Ende).
class HauptRechnerVoll extends RechenPlaner.Rechner:
	func hat_arbeit() -> bool:
		return true

	func rechnen(budget_us: int) -> int:
		return budget_us


# Stillstand im Nachholen: Verbraucht der Hauptverlauf das ganze Budget, wird der Platz trotzdem vor der Frist fertig
func test_der_platz_wird_vor_der_frist_fertig_obwohl_der_hauptverlauf_das_ganze_budget_nimmt() -> void:
	_bauen(true)
	var scheiben: FakeScheibe = FakeScheibe.new(8667, 40)
	var planer: RechenPlaner = RechenPlaner.new(scheiben, 25)
	planer.live_setzen(HauptRechnerVoll.new())
	planer.kodierer_setzen(KodierRechner.new(_port, scheiben), 25)
	var gross: Array = []
	for i: int in 3000:
		gross.append(i)
	_port.schreiber.sichtbare_zeit_setzen(0)
	_port.platz_schreiben_in_scheiben({"kern": {"liste": gross}}, PlatzKopf.new(), C_MAX_US, 0)
	var rahmen: int = 0

	while _port.kodieren_offen() and rahmen < 300:
		rahmen += 1
		_port.schreiber.sichtbare_zeit_setzen(rahmen * 16)
		planer.durchlauf(KernZustand.NACHHOLEN, true)

	assert_bool(_port.kodieren_offen()).is_false()
	assert_int(rahmen).is_less(300)
	assert_bool(_port.schreiber.nicht_gesichert()).is_false()
