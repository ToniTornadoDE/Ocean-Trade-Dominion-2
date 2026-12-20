## Story simulationskern/071: Rundreise eines Zwischenstands im echten Platzformat (LWSS) über [Spielstand],
## [SpeicherBruecke] und [FakeAdapter]: schreiben (Kodieren mit `c_max_us` = 0), laden, dekodieren, `versuch_starten`.
## Belegt zugleich, dass der [ZwischenstandSchreiber] mit `c_max_us` = 0 zurechtkommt (eine Einheit je Scheibe).
extends GdUnitTestSuite

const T: int = 100
const SEED: int = 4242
const ART_AKTION: StringName = &"test_aktion"


## Testsystem: jede Aktion ist gültig und erhöht den Zustandswert um 1.
class Aktor extends TestSystemBasis:
	func _init() -> void:
		super._init(&"wirtschaft")

	func kommandoarten() -> Array[StringName]:
		return [ART_AKTION]

	func kommando_anwenden(_kommando: Kommando) -> Wirkung:
		zustandswert += 1
		return Wirkung.new()

	func kopieren() -> Fachsystem:
		var kopie: Aktor = Aktor.new()
		kopie.zustandswert = zustandswert
		return kopie


var _sz: SzFabrik.SzAufbau
var _adapter: FakeAdapter
var _spielstand: Spielstand
var _bruecke: SpeicherBruecke
var _v: KernFork.Verlauf
var _module: Array[Fachsystem] = []
var _nachweis: TestNachweis
var _zaehler: Fehlerzaehler


func before_test() -> void:
	_sz = SzFabrik.sz_bauen()
	_adapter = FakeAdapter.new()
	_spielstand = Spielstand.new()
	_adapter.beanspruchen(1, false)
	_spielstand.platz_schreiber_bauen(_adapter, _sz.uhr, 5000, 1, SicherungRegeln.UNGUELTIG, SicherungRegeln.UNGUELTIG)
	var ki: KiStub = KiStub.new(null)
	_module = [Aktor.new(), ki]
	_bruecke = SpeicherBruecke.new(_spielstand, null, func() -> Array[Fachsystem]: return _module, 1)
	_v = KernFork.Verlauf.new()
	_v.systeme = _module
	_v.schlange = EreignisWarteschlange.new()
	_v.spielzeit = Spielzeit.new(T)
	_v.fehler = Fehlerzaehler.new()
	_v.besitz = Besitz.new()
	_v.log = KommandoLog.new()
	_v.zufall = ZufallZustand.new()
	_v.welt_seed = SEED
	_v.lauf = EreignisLauf.new(_v.schlange, _v.spielzeit, _v.fehler, _v.systeme, 100)
	ki.port_setzen(KommandoDienst.new(_v.systeme, _v.lauf, _v.spielzeit, _v.besitz, _v.log, _v.fehler))
	_nachweis = TestNachweis.new()
	_zaehler = Fehlerzaehler.new()


func test_rundreise_lwss_abdruck_gleich_und_kein_zwischenstand_fehlt() -> void:
	var verwaltung: KontrollVerwaltung = KontrollVerwaltung.new(2, 3, _nachweis)
	var fork: KernFork = KernFork.erzeugen(&"zwischenstand", KernFork.KEIN_ERSATZ, _v)
	verwaltung.zwischenstand_anlegen(fork, 0)
	var auftrag: KontrollAuftrag = KontrollAuftrag.new()
	auftrag.t_z = T
	auftrag.eingriff_id = 1
	verwaltung.auftrag_ablegen(auftrag)
	verwaltung.halte_setzen(T, T + 50, -1)
	# Schreiben mit c_max_us = 0 über den echten Schreiber; das Kodieren schreitet eine Einheit je Scheibe voran.
	var kopf: PlatzKopf = PlatzKopf.new()
	kopf.spielzeit_s = T
	kopf.regeldaten_version = _sz.regeln.version()
	var id: int = _bruecke.zwischenstand_schreiben_in_scheiben(T, fork.platz_abschnitte(), kopf, 0)
	assert_int(id).is_greater(0)
	var aufrufe: int = 0
	while _bruecke.kodieren_offen() and aufrufe < 100000:
		aufrufe += 1
		_bruecke.kodieren_scheibe(_sz.scheibe, 0)
	assert_bool(_bruecke.kodieren_offen()).is_false()
	assert_int(aufrufe).is_greater(1)
	_platz_ablegen(fork, verwaltung)
	# Laden: Pipeline mit den Fachabschnitten, Stand mit echtem Decoder.
	var liste: Array[AbschnittMigration.Fachabschnitt] = []
	for modul: Fachsystem in _module:
		liste.append(HostLaden.ModulAbschnitt.new(modul))
	var pipeline: LadePipeline = _spielstand.lade_pipeline_bauen(_adapter, RegeldatenPruefer.new())
	pipeline.abschnitte_setzen(liste, {})
	pipeline.starten()
	var ergebnis: LadePipeline.Ergebnis = pipeline.ergebnis()
	assert_int(ergebnis.status).is_equal(LadePipeline.Status.GEWAEHLT)
	var stand: LadeStand = _spielstand.lade_stand_bauen(ergebnis, liste)
	assert_array(stand.zwischenstaende.keys()).is_equal([T])
	assert_bool(stand.zwischenstand_lesen.is_valid()).is_true()
	var geladen: LadeStand = stand.zwischenstand_lesen.call(stand.zwischenstaende[T]) as LadeStand
	assert_object(geladen).is_not_null()
	var neuer_fork: KernFork = KernFork.aus_stand(geladen, _v)
	assert_object(neuer_fork).is_not_null()
	assert_int(neuer_fork.zustand_pruefsumme()).is_equal(fork.zustand_pruefsumme())
	# Verwaltung aus dem Platz: der Auftrag bleibt offen und startet ohne zwischenstand_fehlt.
	var neu: KontrollVerwaltung = KontrollVerwaltung.new(2, 3, _nachweis)
	neu.laden_vorbereiten(stand.zwischenstand_lesen, _v, FehlerPort.new(_zaehler), stand.log_beginn)
	neu.verwaltung_laden(stand.fenster_kontrolle, stand.zwischenstaende, stand.kontroll_versuch)
	assert_object(neu.versuch_starten(T, 1, _v.log)).is_not_null()
	assert_int(_nachweis.nicht_ermittelt_aufrufe.size()).is_equal(0)
	assert_int(_zaehler.wert).is_equal(0)


func test_beschaedigter_datensatz_dekodiert_nicht() -> void:
	var liste: Array[AbschnittMigration.Fachabschnitt] = []
	assert_object(_spielstand.zwischenstand_dekodieren(PackedByteArray([1, 2, 3]), liste)).is_null()


# Platz A mit allen Abschnitten (Kern, Fachsysteme, `fenster` Version 3 mit `kontrolle`).
func _platz_ablegen(fork: KernFork, verwaltung: KontrollVerwaltung) -> void:
	var abschnitte: Dictionary = fork.platz_abschnitte()
	abschnitte[String(Kern.FENSTER_SCHLUESSEL)] = {"kern": [], "nachweis": [], "kontrolle": verwaltung.verwaltung_lesen()}
	var kopf: PlatzFormat.Kopf = PlatzFormat.Kopf.new()
	kopf.schema_version = 1
	kopf.regeldaten_version = _sz.regeln.version()
	kopf.generation = 1
	kopf.sicherungsnummer = 1
	kopf.spielzeit = T
	var bytes: PackedByteArray = PlatzFormat.bauen(kopf, PlatzVersionen.platz_bauen(abschnitte, _module), _sz.uhr).bytes
	_adapter.schreiben(9000, AdapterFormat.STORE_PLAETZE, "A".to_utf8_buffer(), bytes, 1)


# Löschen und Schreiben desselben Fensters sind serialisiert: Ein noch wartendes Schreiben wird verworfen (&"gescheitert"),
# der Datensatz entsteht danach nicht; ein schon abgeschlossenes Schreiben liegt vor dem Löschen.
func test_loeschen_waehrend_das_schreiben_wartet_verwirft_das_schreiben() -> void:
	var ergebnisse: Dictionary = {}
	_bruecke.geschrieben.connect(func(id: int, ergebnis: StringName) -> void: ergebnisse[id] = ergebnis)
	var fork: KernFork = KernFork.erzeugen(&"zwischenstand", KernFork.KEIN_ERSATZ, _v)
	var kopf: PlatzKopf = PlatzKopf.new()
	kopf.spielzeit_s = T
	var schreib_id: int = _bruecke.zwischenstand_schreiben_in_scheiben(T, fork.platz_abschnitte(), kopf, 0)
	var loesch_id: int = _bruecke.zwischenstand_loeschen(T)
	assert_that(ergebnisse.get(schreib_id)).is_equal(&"gescheitert")
	var aufrufe: int = 0
	while _bruecke.kodieren_offen() and aufrufe < 1000:
		aufrufe += 1
		_bruecke.kodieren_scheibe(_sz.scheibe, 0)
	var schluessel: PackedByteArray = ZwischenstandSchreiber.schluessel_fuer(T).to_utf8_buffer()
	assert_bool(_adapter.hat_schluessel(AdapterFormat.STORE_PLAETZE, schluessel)).is_false()
	assert_int(loesch_id).is_greater(0)
	# Ein abgeschlossenes Schreiben liegt vor dem Löschen: danach ist der Datensatz weg.
	_bruecke.zwischenstand_schreiben_in_scheiben(T, fork.platz_abschnitte(), kopf, 0)
	while _bruecke.kodieren_offen() and aufrufe < 2000:
		aufrufe += 1
		_bruecke.kodieren_scheibe(_sz.scheibe, 0)
	assert_bool(_adapter.hat_schluessel(AdapterFormat.STORE_PLAETZE, schluessel)).is_true()
	_bruecke.zwischenstand_loeschen(T)
	assert_bool(_adapter.hat_schluessel(AdapterFormat.STORE_PLAETZE, schluessel)).is_false()
