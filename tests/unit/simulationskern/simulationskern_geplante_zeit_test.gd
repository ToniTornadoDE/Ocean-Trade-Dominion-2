## Story simulationskern/063: Der Kern hält die geplante Zeit eines wegen der Höchstzahl je Sekunde
## verschobenen Eintrags fest (`Ereignis.geplant_s`), ohne sie zu speichern oder zu prüfen.
extends GdUnitTestSuite

const ART: StringName = &"test_zug"
const PHASE: int = 40
const T1: int = 1000

var _schlange: EreignisWarteschlange
var _zeit: Spielzeit
var _fehler: Fehlerzaehler


func before_test() -> void:
	_schlange = EreignisWarteschlange.new()
	_zeit = Spielzeit.new(0)
	_fehler = Fehlerzaehler.new()


func _lauf(termine: TestSystemTermine, max_je_sekunde: int) -> EreignisLauf:
	var systeme: Array[Fachsystem] = [termine]
	var lauf: EreignisLauf = EreignisLauf.new(_schlange, _zeit, _fehler, systeme, max_je_sekunde)
	for ereignis: Ereignis in termine.geplante_ereignisse():
		assert_bool(lauf.ereignis_planen(ereignis, PHASE)).is_true()
	return lauf


func _zeiten(liste: Array[int]) -> Array[int]:
	return liste


func _abschnitt(schlange: EreignisWarteschlange) -> Array:
	var schreiber: AbschnittSchreiber = AbschnittSchreiber.new()
	KernAbschnitt.schreiben(schreiber, 0, Besitz.new(), schlange)
	return schreiber.werte().duplicate(true)


func _summe(schlange: EreignisWarteschlange) -> int:
	var schreiber: AbschnittSchreiber = AbschnittSchreiber.new()
	KernAbschnitt.schreiben(schreiber, 0, Besitz.new(), schlange)
	var kodiert: WertbaumKodierer.Ergebnis = schreiber.kodieren()
	assert_bool(kodiert.ok).is_true()
	return Pruefsumme.ueber_woerter(Pruefsumme.woerter_aus_bytes(kodiert.bytes))


# --- AC-2 ---

func test_ac2_hoechstzahl_1_und_zwei_eintraege_der_zweite_meldet_die_geplante_zeit() -> void:
	var termine: TestSystemTermine = TestSystemTermine.new(&"ereignisse", ART, _zeiten([T1, T1]))
	var lauf: EreignisLauf = _lauf(termine, 1)

	lauf.bis(T1)

	assert_int(termine.behandelt_anzahl).is_equal(1)
	assert_int(termine.behandelt[0].geplante_zeit()).is_equal(T1)
	assert_int(termine.behandelt[0].geplant_s).is_equal(-1)
	var verschoben: Ereignis = _schlange.vorschau()
	assert_int(verschoben.zeit).is_equal(T1 + 1)
	assert_int(verschoben.geplante_zeit()).is_equal(T1)

	lauf.bis(T1 + 1)

	assert_int(termine.behandelt_anzahl).is_equal(2)
	assert_int(termine.behandelt[1].nummer).is_equal(1)
	assert_int(termine.behandelt[1].zeit).is_equal(T1 + 1)
	assert_int(termine.behandelt[1].geplante_zeit()).is_equal(T1)


func test_ac2_mehrfache_verschiebung_behaelt_die_erste_geplante_zeit() -> void:
	var termine: TestSystemTermine = TestSystemTermine.new(&"ereignisse", ART, _zeiten([T1, T1, T1]))
	var lauf: EreignisLauf = _lauf(termine, 1)

	lauf.bis(T1 + 2)

	assert_int(termine.behandelt_anzahl).is_equal(3)
	assert_int(termine.behandelt[2].zeit).is_equal(T1 + 2)
	assert_int(termine.behandelt[2].geplante_zeit()).is_equal(T1)
	assert_int(termine.behandelt[1].zeit).is_equal(T1 + 1)
	assert_int(termine.behandelt[1].geplante_zeit()).is_equal(T1)


func test_ac2_ohne_verschiebung_ist_die_geplante_zeit_gleich_zeit() -> void:
	var termine: TestSystemTermine = TestSystemTermine.new(&"ereignisse", ART, _zeiten([T1, T1 + 5]))
	var lauf: EreignisLauf = _lauf(termine, 1)

	lauf.bis(T1 + 5)

	assert_int(termine.behandelt_anzahl).is_equal(2)
	for ereignis: Ereignis in termine.behandelt:
		assert_int(ereignis.geplante_zeit()).is_equal(ereignis.zeit)
		assert_int(ereignis.geplant_s).is_equal(-1)


# --- AC-3 ---

func test_ac3_geplante_zeit_aendert_den_abschnitt_kern_nicht() -> void:
	var termine: TestSystemTermine = TestSystemTermine.new(&"ereignisse", ART, _zeiten([T1, T1]))
	var lauf: EreignisLauf = _lauf(termine, 1)
	lauf.bis(T1)
	assert_int(_schlange.vorschau().geplante_zeit()).is_not_equal(_schlange.vorschau().zeit)
	# Vergleichsschlange: gleicher Eintrag, nie verschoben.
	var vergleich: EreignisWarteschlange = EreignisWarteschlange.new()
	var e: Ereignis = Ereignis.new()
	e.art = ART
	e.zeit = T1 + 1
	e.nummer = 1
	assert_bool(vergleich.planen(e, PHASE, Fehlerzaehler.new())).is_true()

	var mit: Array = _abschnitt(_schlange)
	var ohne: Array = _abschnitt(vergleich)

	assert_int((mit[2] as Array).size()).is_equal(1)
	assert_array(mit).is_equal(ohne)
	assert_int(_summe(_schlange)).is_equal(_summe(vergleich))
	for eintrag: Variant in (mit[2] as Array):
		assert_int((eintrag as Array).size()).is_equal(6)


# --- AC-4 ---

func test_ac4_kopie_der_schlange_traegt_die_geplante_zeit_mit() -> void:
	var termine: TestSystemTermine = TestSystemTermine.new(&"ereignisse", ART, _zeiten([T1, T1]))
	var lauf: EreignisLauf = _lauf(termine, 1)
	lauf.bis(T1)

	var fork: EreignisWarteschlange = _schlange.duplizieren()
	var liste: Array[Ereignis] = _schlange.eintraege_kopieren()

	assert_int(fork.vorschau().zeit).is_equal(T1 + 1)
	assert_int(fork.vorschau().geplante_zeit()).is_equal(T1)
	assert_int(liste[0].geplante_zeit()).is_equal(T1)
	assert_bool(fork.vorschau() != _schlange.vorschau()).is_true()


func test_ac4_nach_dem_laden_ist_die_geplante_zeit_unbekannt() -> void:
	var termine: TestSystemTermine = TestSystemTermine.new(&"ereignisse", ART, _zeiten([T1, T1]))
	var lauf: EreignisLauf = _lauf(termine, 1)
	lauf.bis(T1)
	var abschnitt: KernAbschnitt = KernAbschnitt.lesen(_abschnitt(_schlange))

	assert_object(abschnitt).is_not_null()
	var geladen: Ereignis = abschnitt.schlange.vorschau()
	assert_int(geladen.zeit).is_equal(T1 + 1)
	assert_bool(geladen.geplante_zeit_bekannt()).is_false()
	assert_int(geladen.geplant_s).is_equal(Ereignis.GEPLANT_UNBEKANNT)
	# Vor dem Speichern war sie bekannt.
	assert_bool(_schlange.vorschau().geplante_zeit_bekannt()).is_true()


func test_ac4_geladener_eintrag_bleibt_nach_erneuter_verschiebung_unbekannt() -> void:
	var termine: TestSystemTermine = TestSystemTermine.new(&"ereignisse", ART, _zeiten([T1, T1, T1]))
	var lauf: EreignisLauf = _lauf(termine, 1)
	lauf.bis(T1)
	var abschnitt: KernAbschnitt = KernAbschnitt.lesen(_abschnitt(_schlange))
	var systeme: Array[Fachsystem] = [termine]
	var lauf2: EreignisLauf = EreignisLauf.new(abschnitt.schlange, Spielzeit.new(T1), Fehlerzaehler.new(), systeme, 1)

	lauf2.bis(T1 + 1)

	var verschoben: Ereignis = abschnitt.schlange.vorschau()
	assert_int(verschoben.zeit).is_equal(T1 + 2)
	assert_bool(verschoben.geplante_zeit_bekannt()).is_false()


func test_ac4_regelwechsel_behaelt_die_geplante_zeit() -> void:
	var termine: TestSystemTermine = TestSystemTermine.new(&"ereignisse", ART, _zeiten([T1, T1]))
	var lauf: EreignisLauf = _lauf(termine, 1)
	lauf.bis(T1)

	var neu: EreignisWarteschlange = RegelWechsel.schlange_neu(_schlange, {ART: PHASE + 1})

	assert_object(neu).is_not_null()
	assert_int(neu.vorschau().zeit).is_equal(T1 + 1)
	assert_bool(neu.vorschau().geplante_zeit_bekannt()).is_true()
	assert_int(neu.vorschau().geplante_zeit()).is_equal(T1)
