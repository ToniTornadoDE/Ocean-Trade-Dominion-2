## Story 030: Laden bis zur Übernahme mit dem echten Kern (Schritte 6 bis 11, ADR-0002 §9, §17).
## Pipeline und Spielstand laufen gegen den FakeAdapter; der Kern ist der echte [Kern] über einem
## schlanken Test-Port, der das gewandelte [LadeErgebnis] meldet (es gibt noch keinen echten
## SpeicherPort im Spielstand; Vermerk in der Story).
extends GdUnitTestSuite

const SCHLUESSEL_KOMMANDOS: StringName = &"wirtschaft"
const ABWESENHEIT_S: int = 60
## Dieses System steht im Build in Version 2 und im Platz in Version 1: Schritt 5 migriert.
const SCHLUESSEL_MIGRIERT: StringName = &"schiffe"


## Fachabschnitt-Sicht auf ein Fachsystem für Schritt 5; die Migration ist die Identität.
class ModulAbschnitt extends AbschnittMigration.Fachabschnitt:
	var _modul: Fachsystem

	func _init(modul: Fachsystem) -> void:
		_modul = modul

	func schluessel() -> StringName:
		return _modul.schluessel()

	func version() -> int:
		return _modul.version()

	func migrieren(_von_version: int, wert: Variant) -> Variant:
		return wert


## Test-Port: meldet das vorbereitete Ergebnis, zählt Schreibaufträge und reicht Plätze optional
## an einen [PlatzSchreiber] weiter.
class PortStub extends SpeicherPort:
	var ergebnis: LadeErgebnis = null
	var platz_aufrufe: int = 0
	var klein_aufrufe: int = 0
	var schreiber: PlatzSchreiber = null
	var versionen: Dictionary = {}

	func laden_starten(_regeln: Regeldaten) -> void:
		geladen.emit(ergebnis)

	func platz_schreiben(abschnitte: Dictionary, kopf: PlatzKopf) -> int:
		platz_aufrufe += 1
		if schreiber == null:
			return 0
		var platz: Dictionary = {}
		for schluessel: Variant in abschnitte.keys():
			platz[schluessel] = PlatzFormat.Abschnitt.new(versionen.get(String(schluessel), 1), abschnitte[schluessel])
		return schreiber.schreiben(platz, kopf)

	func journal_anhaengen(_log_index: int, _kommando: Kommando) -> int:
		return 0

	func journal_kuerzen(_log_ende: int) -> int:
		return 0

	func klein_schreiben(_schluessel: StringName, _wert: int) -> int:
		klein_aufrufe += 1
		return 0

	func schreibt() -> bool:
		return true

	func generation() -> int:
		return 1

	func welt_anlegen(_abschnitte: Dictionary, _kopf: PlatzKopf) -> int:
		return 0


var _sz: SzFabrik.SzAufbau
var _kern: Kern
var _port: PortStub
var _adapter: FakeAdapter
var _spielstand: Spielstand
var _schreib_id: int = 2000


func before_test() -> void:
	_sz = SzFabrik.sz_bauen()
	_port = PortStub.new()
	_adapter = FakeAdapter.new()
	_spielstand = Spielstand.new()
	_schreib_id = 2000
	_kern = _kern_bauen(_port)


func _kern_bauen(speicher: SpeicherPort) -> Kern:
	var kern: Kern = Kern.new(_sz.uhr, _sz.scheibe, speicher, _sz.regeln, null, KernEinstellungen.new())
	var klasse_b: Dictionary = SzFabrik.klasse_b_lesen(SzFabrik.KERN_REGELN)
	kern.rueckstand_max_setzen(klasse_b[&"live_rueckstand_max_s"] as int)
	kern.ereignisse_je_sekunde_setzen(7000)
	var vorgaben: Dictionary = {_sz.termine.schluessel(): _sz.termine, _sz.ki.schluessel(): _sz.ki,
			SCHLUESSEL_MIGRIERT: TestSystemBasis.new(SCHLUESSEL_MIGRIERT, 2),
			SCHLUESSEL_KOMMANDOS: TestSystemKommandos.new(SCHLUESSEL_KOMMANDOS)}
	for system: Fachsystem in TestsystemeFabrik.testsysteme_alle(vorgaben):
		kern.modul_registrieren(system)
	return kern


# Klasse B als Text, wie die Datei sie führt (ADR-0004 §2).
func _klasse_b_text() -> Dictionary:
	var daten: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(
			SzFabrik.FIXTURE_ORDNER + SzFabrik.KERN_REGELN)) as Dictionary
	return daten["klasse_b"] as Dictionary


func _fachabschnitte() -> Array[AbschnittMigration.Fachabschnitt]:
	var liste: Array[AbschnittMigration.Fachabschnitt] = []
	for modul: Fachsystem in _kern.module_in_ordnung():
		liste.append(ModulAbschnitt.new(modul))
	return liste


# Platz aus dem aktuellen Zustand des Kerns; der Abschnitt SCHLUESSEL_MIGRIERT steht in Version 1.
func _platz(nummer: int, generation: int) -> PackedByteArray:
	var abschnitte: Dictionary = {}
	for schreiber: AbschnittSchreiber in _kern.abschnitte_schreiben():
		abschnitte[String(schreiber.schluessel)] = PlatzFormat.Abschnitt.new(
				1 if schreiber.schluessel == SCHLUESSEL_MIGRIERT else schreiber.version, schreiber.werte())
	var kopf: PlatzFormat.Kopf = PlatzFormat.Kopf.new()
	kopf.schema_version = 1
	kopf.regeldaten_version = _sz.regeln.version()
	kopf.generation = generation
	kopf.journal_basis = 0
	kopf.sicherungsnummer = nummer
	kopf.spielzeit = 0
	return PlatzFormat.bauen(kopf, abschnitte, _sz.uhr).bytes


func _ablegen(name: String, bytes: PackedByteArray) -> void:
	_schreib_id += 1
	_adapter.schreiben(_schreib_id, AdapterFormat.STORE_PLAETZE, name.to_utf8_buffer(), bytes, 0)


func _pipeline() -> LadePipeline.Ergebnis:
	var pipeline: LadePipeline = _spielstand.lade_pipeline_bauen(_adapter, RegeldatenPruefer.new())
	pipeline.abschnitte_setzen(_fachabschnitte(), {})
	pipeline.starten()
	return pipeline.ergebnis()


func _bytes(name: String) -> PackedByteArray:
	return _platz_roh(name)


func _platz_roh(name: String) -> PackedByteArray:
	var antwort: AdapterFormat.LesenAntwort = null
	var empfangen: Array = []
	var id: int = _schreib_id + 500
	_adapter.fertig.connect(func(i: int, _e: StringName, daten: PackedByteArray) -> void:
		if i == id:
			empfangen.append(daten))
	_adapter.lesen_alle(id, AdapterFormat.STORE_PLAETZE)
	antwort = AdapterFormat.antwort_lesen(empfangen[0])
	return antwort.texte[name]


func _laden_mit(e: LadePipeline.Ergebnis) -> void:
	_port.ergebnis = _spielstand.lade_ergebnis_bauen(e)
	var stand: LadeStand = _spielstand.lade_stand_bauen(e)
	_sz.uhr.vorwaerts(ABWESENHEIT_S)
	assert_bool(_kern.laden_starten(func() -> LadeStand: return stand)).is_true()


# AC-24
func test_ac24_migrierter_stand_laesst_plaetze_bytegleich_und_erste_sicherung_trifft_niedrigere_nummer() -> void:
	# Arrange: zwei gültige Plätze, die Pipeline migriert einen Abschnitt hoch (Schritt 5)
	assert_bool(_kern.starten()).is_true()
	_ablegen("A", _platz(3, 1))
	_ablegen("B", _platz(5, 1))
	var a_vorher: PackedByteArray = _platz_roh("A")
	var b_vorher: PackedByteArray = _platz_roh("B")
	var e: LadePipeline.Ergebnis = _pipeline()
	assert_int(e.status).is_equal(LadePipeline.Status.GEWAEHLT)
	assert_int(e.platz.sicherungsnummer).is_equal(5)
	assert_int(e.versionen[SCHLUESSEL_MIGRIERT] as int).is_equal(2)
	var schreibvorgaenge: int = _adapter.schreibvorgaenge()

	# Act: Schritte 7 bis 11
	_laden_mit(e)

	# Assert: nichts geschrieben, der Kern übernahm den Stand
	assert_str(_kern.lade_grund()).is_equal(&"")
	assert_str(_kern.zustand()).is_equal(&"nachholen")
	assert_int(_port.platz_aufrufe).is_equal(0)
	assert_int(_port.klein_aufrufe).is_equal(0)
	assert_int(_adapter.schreibvorgaenge()).is_equal(schreibvorgaenge)
	assert_array(_platz_roh("A")).is_equal(a_vorher)
	assert_array(_platz_roh("B")).is_equal(b_vorher)

	# Act: erste Sicherung über den Spielstand
	_port.versionen = {}
	for schreiber: AbschnittSchreiber in _kern.abschnitte_schreiben():
		_port.versionen[String(schreiber.schluessel)] = schreiber.version
	_port.schreiber = _spielstand.platz_schreiber_bauen(_adapter, _sz.uhr, 1000, e.generation,
			3, 5)
	_kern.sichtbarkeit_setzen(false)

	# Assert: nur der Platz mit der niedrigeren Nummer (A) änderte sich
	assert_int(_port.platz_aufrufe).is_equal(1)
	assert_array(_platz_roh("B")).is_equal(b_vorher)
	assert_array(_platz_roh("A")).is_not_equal(a_vorher)


# AC-13 (echte Registrierung)
func test_ac13_fachsystem_mit_reserviertem_schluessel_scheitert_mit_nennung() -> void:
	for schluessel: StringName in Spielstand.RESERVIERTE_SCHLUESSEL:
		# Arrange
		var kern: Kern = Kern.new(_sz.uhr, _sz.scheibe, PortStub.new(), _sz.regeln, null, KernEinstellungen.new())
		kern.modul_registrieren(TestSystemBasis.new(schluessel))

		# Act
		var gestartet: bool = kern.starten()

		# Assert
		assert_bool(gestartet).is_false()
		assert_str(kern.startfehler()).contains(String(schluessel))


func test_ac13_reservierte_schluessel_liegen_ausserhalb_der_systemordnung() -> void:
	for schluessel: StringName in Spielstand.RESERVIERTE_SCHLUESSEL:
		assert_bool(Kern.SYSTEMORDNUNG.has(schluessel)).is_false()


# AC-34 (Kern-Teil)
func test_ac34_ohne_datenbank_lehnt_der_kern_kommandos_ab_und_rechnet_weiter() -> void:
	# Arrange: L10 aus dem Spielstand; Kern mit Journal-Weg
	var speicher: FakeSpeicher = FakeSpeicher.new()
	var kern: Kern = _kern_bauen(speicher)
	assert_bool(kern.klasse_b_uebernehmen(_klasse_b_text())).is_true()
	assert_bool(kern.starten()).is_true()
	speicher.modus_setzen(FakeSpeicher.Aufruf.LADEN, FakeSpeicher.Modus.NICHT_VERFUEGBAR)
	speicher.modus_setzen(FakeSpeicher.Aufruf.ANLEGEN, FakeSpeicher.Modus.NICHT_VERFUEGBAR)
	speicher.modus_setzen(FakeSpeicher.Aufruf.JOURNAL, FakeSpeicher.Modus.NICHT_VERFUEGBAR)
	var aufgerufen: Array[bool] = [false]

	# Act
	kern.laden_starten(func() -> LadeStand:
		aufgerufen[0] = true
		return LadeStand.new())
	var l10: LadeErgebnis = kern.laden().ergebnis()
	var gruendung: Gruendung = Gruendung.new()
	gruendung.name = "Nordsee Linie"
	gruendung.hausfarbe = &"blau"
	gruendung.heimathafen = 3
	gruendung.welt_seed = 11
	kern.welt_gruenden(gruendung)
	var kommando: Kommando = Kommando.new()
	kommando.art = TestSystemKommandos.ART_B
	kommando.besitzer = KommandoDienst.BESITZER_SPIELER
	var antwort: PruefErgebnis = kern.kommando_dienst().kommando_senden(kommando)

	# Assert
	assert_str(l10.code).is_equal(&"L10")
	assert_bool(aufgerufen[0]).is_false()
	assert_str(kern.zustand()).is_equal(KernZustand.LIVE)
	assert_bool(kern.rechnet()).is_true()
	assert_bool(antwort.angenommen).is_false()
	assert_str(antwort.grund).is_equal(JournalWeg.GRUND_NICHT_GESICHERT)


# Umwandlung Pipeline -> LadeErgebnis
func test_lade_ergebnis_bauen_bildet_status_auf_codes_ab() -> void:
	var e: LadePipeline.Ergebnis = LadePipeline.Ergebnis.new()
	e.zuletzt_aktiv = 77
	e.zielzeit = 99
	var erwartet: Dictionary = {
		LadePipeline.Status.LEER: &"L2",
		LadePipeline.Status.BITTE_AKTUALISIEREN: &"L4",
		LadePipeline.Status.MIGRATION_GESCHEITERT: &"L5",
		LadePipeline.Status.BESCHAEDIGT: &"L6",
		LadePipeline.Status.REGELDATEN_UNGUELTIG: &"L7",
	}
	for status: int in erwartet:
		e.status = status as LadePipeline.Status
		assert_str(_spielstand.lade_ergebnis_bauen(e).code).is_equal(erwartet[status])
	e.status = LadePipeline.Status.BEANSPRUCHEN_GESCHEITERT
	e.ursache = LadePipeline.URSACHE_KEINE_DATENBANK
	var l10: LadeErgebnis = _spielstand.lade_ergebnis_bauen(e)
	assert_str(l10.code).is_equal(&"L10")
	assert_str(l10.grund).is_equal(&"nicht_verfuegbar")
	assert_str(l10.ursache).is_equal(LadePipeline.URSACHE_KEINE_DATENBANK)


func test_lade_ergebnis_bauen_uebernimmt_eintraege_fehlen_und_klein_werte_bei_l1() -> void:
	# Arrange: gewählter Platz mit der Generation der Marke
	var e: LadePipeline.Ergebnis = LadePipeline.Ergebnis.new()
	e.status = LadePipeline.Status.GEWAEHLT
	e.platz = LadePipeline.GelesenerPlatz.new()
	e.platz.generation = 4
	e.marke_generation = 4
	e.zuletzt_aktiv = 77
	e.zielzeit = 99

	# Act
	var l1: LadeErgebnis = _spielstand.lade_ergebnis_bauen(e)
	e.marke_generation = -1
	var ohne_marke: LadeErgebnis = _spielstand.lade_ergebnis_bauen(e)

	# Assert
	assert_str(l1.code).is_equal(&"L1")
	assert_bool(l1.eintraege_fehlen).is_true()
	assert_int(l1.zuletzt_aktiv).is_equal(77)
	assert_int(l1.zielzeit).is_equal(99)
	assert_bool(ohne_marke.eintraege_fehlen).is_false()


# Kern: Besuch aus zuletzt_aktiv
func test_laden_setzt_besuch_aus_zuletzt_aktiv() -> void:
	# Arrange
	assert_bool(_kern.klasse_b_uebernehmen(_klasse_b_text())).is_true()
	assert_bool(_kern.starten()).is_true()
	_ablegen("A", _platz(1, 1))
	var e: LadePipeline.Ergebnis = _pipeline()
	e.zuletzt_aktiv = _sz.uhr.jetzt_s() + ABWESENHEIT_S - 10

	# Act
	_laden_mit(e)

	# Assert: kurz nach zuletzt_aktiv ist kein Öffnen
	assert_bool(_kern.besuch().ist_oeffnen(_sz.uhr.jetzt_s())).is_false()


# Kern: E, Besitz und Warteschlange aus dem Stand
func test_laden_uebernimmt_e_besitz_und_warteschlange_aus_dem_stand() -> void:
	# Arrange
	assert_bool(_kern.starten()).is_true()
	_ablegen("A", _platz(1, 1))
	var e: LadePipeline.Ergebnis = _pipeline()
	var stand: LadeStand = _spielstand.lade_stand_bauen(e)
	stand.fehler_wert = 3
	stand.besitz = Besitz.new()
	assert_bool(stand.besitz.eingriff_laden(7)).is_true()
	stand.schlange = EreignisWarteschlange.new()
	var ereignis: Ereignis = Ereignis.new()
	ereignis.zeit = 500
	ereignis.art = &"test_zug"
	ereignis.quelle = 1
	ereignis.nummer = 1
	assert_bool(stand.schlange.planen(ereignis, 1, Fehlerzaehler.new())).is_true()
	_port.ergebnis = _spielstand.lade_ergebnis_bauen(e)
	_sz.uhr.vorwaerts(ABWESENHEIT_S)

	# Act
	assert_bool(_kern.laden_starten(func() -> LadeStand: return stand)).is_true()

	# Assert
	assert_int(_kern.fehler_wert()).is_equal(3)
	assert_int(_kern.besitz().naechster_eingriff()).is_equal(7)
	assert_int(_kern.warteschlange().groesse()).is_equal(1)
