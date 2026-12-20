## Story simulationskern/055 Teil C (Sprint 16): AC-B4 (Fork erbt die Journal-Prüfung, Startfehler bei nicht planbarer
## Schlange) und AC-B5 (Abschnitt `fenster` im Platz und durch die Abschnittsmigration).
## Aufbau wie `simulationskern_regeldaten_aenderung_test.gd`: Platz aus R1, Kern mit R2.
extends GdUnitTestSuite

const T_EREIGNIS: int = 40
const T_KOMMANDO: int = 30
const SCHLUESSEL_KOMMANDOS: StringName = &"wirtschaft"
const EINGRIFF: int = 5


## Nachweis mit festen Fensterdaten.
class FensterNachweis extends TestNachweis:
	var daten: Variant = null

	func fensterdaten_lesen() -> Variant:
		return daten


class SchreibPort extends SpeicherPort:
	var platz: Dictionary = {}

	func laden_starten(_regeln: Regeldaten) -> void:
		return

	func platz_schreiben(abschnitte: Dictionary, _kopf: PlatzKopf) -> int:
		platz = abschnitte
		return 1

	func journal_anhaengen(_i: int, _k: Kommando) -> int:
		return 0

	func journal_kuerzen(_l: int) -> int:
		return 0

	func klein_schreiben(_s: StringName, _w: int) -> int:
		return 0

	func schreibt() -> bool:
		return true

	func generation() -> int:
		return 1

	func welt_anlegen(_a: Dictionary, _k: PlatzKopf) -> int:
		return 0


## Schlange, deren Kopien einen nicht planbaren Schlüssel tragen (Zeit unter 0); so ist die Umrechnung nicht möglich.
class KaputteSchlange extends EreignisWarteschlange:
	func eintraege_kopieren() -> Array[Ereignis]:
		var e: Ereignis = Ereignis.new()
		e.art = KiStub.ART_ZUG
		e.zeit = -5
		return [e]


var _sz: SzFabrik.SzAufbau
var _nachweis: FensterNachweis
var _kommandos: TestSystemKommandos
var _port: SchreibPort


func before_test() -> void:
	_sz = SzFabrik.sz_bauen(SzFabrik.REGELDATEN_R2)
	_nachweis = FensterNachweis.new()
	_kommandos = TestSystemKommandos.new(SCHLUESSEL_KOMMANDOS)
	_port = SchreibPort.new()
	_sz.kern = Kern.new(_sz.uhr, _sz.scheibe, _sz.speicher, _sz.regeln, null, KernEinstellungen.new())
	var roh: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(
			"res://tests/fixtures/simulationskern/kern_regeln.json")) as Dictionary
	assert_bool(_sz.kern.klasse_b_uebernehmen(roh["klasse_b"] as Dictionary)).is_true()
	_sz.kern.ereignisse_je_sekunde_setzen(7000)
	_sz.kern.nachweis_anmelden(_nachweis)
	var vorgaben: Dictionary = {_sz.termine.schluessel(): _sz.termine, _sz.ki.schluessel(): _sz.ki,
			SCHLUESSEL_KOMMANDOS: _kommandos}
	for system: Fachsystem in TestsystemeFabrik.testsysteme_alle(vorgaben):
		_sz.kern.modul_registrieren(system)
	assert_bool(_sz.kern.starten()).is_true()


func _kommando(art: StringName, zeit_s: int, eingriff_id: int = 0) -> Kommando:
	var k: Kommando = Kommando.new()
	k.art = art
	k.besitzer = KommandoDienst.BESITZER_SPIELER
	k.zeitstempel = zeit_s
	k.eingriff_id = eingriff_id
	return k


func _ereignis(art: StringName, zeit_s: int, nummer: int) -> Ereignis:
	var e: Ereignis = Ereignis.new()
	e.art = art
	e.zeit = zeit_s
	e.nummer = nummer
	return e


func _stand(version: int, eintraege: Array[JournalWiedergabe.Eintrag] = []) -> LadeStand:
	var stand: LadeStand = LadeStand.new()
	for modul: Fachsystem in _sz.kern.module_in_ordnung():
		var schreiber: AbschnittSchreiber = AbschnittSchreiber.new()
		schreiber.schluessel = modul.schluessel()
		schreiber.version = modul.version()
		modul.abschnitt_schreiben(schreiber)
		stand.abschnitte[String(modul.schluessel())] = LadeStand.Abschnitt.new(schreiber.version, schreiber.werte())
	stand.kopf.spielzeit_s = 0
	stand.kopf.regeldaten_version = version
	stand.kopf.journal_basis = 1
	var schlange: EreignisWarteschlange = EreignisWarteschlange.new()
	var fehler: Fehlerzaehler = Fehlerzaehler.new()
	assert_bool(schlange.planen(_ereignis(KiStub.ART_ZUG, T_EREIGNIS, 0), 60, fehler)).is_true()
	assert_bool(schlange.planen(_ereignis(&"test_zug", T_EREIGNIS, 1), 10, fehler)).is_true()
	stand.schlange = schlange
	stand.eintraege = eintraege
	return stand


func _laden(stand: LadeStand) -> bool:
	_sz.speicher.platz_schreiben({"x": [1]}, PlatzKopf.new())
	_sz.uhr.vorwaerts(60)
	return _sz.kern.laden_starten(func() -> LadeStand: return stand)


# AC-B4: Ein wartendes Journal-Kommando, das unter den neuen Regeln ungültig ist, verwirft auch der Fork:
# Marke im Log des Forks, keine Wirkung, kein Fehler, keine Meldung an den Nachweis.
func test_fork_verwirft_wartendes_ungueltiges_journal_kommando_ohne_nachweis() -> void:
	var eintraege: Array[JournalWiedergabe.Eintrag] = [
		JournalWiedergabe.Eintrag.aus_kommando(5, 1, _kommando(TestSystemKommandos.ART_A, T_KOMMANDO, EINGRIFF)),
	]
	_laden(_stand(1, eintraege))
	var fork: KernFork = _sz.kern.fork(&"test", KernFork.KEIN_ERSATZ)
	assert_object(fork).is_not_null()
	fork.bis(T_KOMMANDO + 1)
	assert_int(fork.fehler_wert()).is_equal(0)
	assert_array(_nachweis.nicht_ermittelt_aufrufe).is_empty()
	var verlauf: KernFork.Verlauf = fork.als_verlauf()
	var verworfen: int = 0
	for i: int in verlauf.log.naechster_index():
		var eintrag: Kommando = verlauf.log.eintrag(i)
		if eintrag != null and eintrag.verworfen:
			verworfen += 1
	assert_int(verworfen).is_equal(1)


# AC-B4 Gegenprobe: Ein gültiges Journal-Kommando läuft im Fork ohne Marke.
func test_fork_fuehrt_gueltiges_journal_kommando_aus() -> void:
	var eintraege: Array[JournalWiedergabe.Eintrag] = [
		JournalWiedergabe.Eintrag.aus_kommando(5, 1, _kommando(TestSystemKommandos.ART_B, T_KOMMANDO)),
	]
	_laden(_stand(1, eintraege))
	var fork: KernFork = _sz.kern.fork(&"test", KernFork.KEIN_ERSATZ)
	fork.bis(T_KOMMANDO + 1)
	var verlauf: KernFork.Verlauf = fork.als_verlauf()
	for i: int in verlauf.log.naechster_index():
		var eintrag: Kommando = verlauf.log.eintrag(i)
		if eintrag != null:
			assert_bool(eintrag.verworfen).is_false()


# AC-B4: Nicht planbare Schlange unter neuen Phasen: Startfehler, E steigt, das Laden bleibt ohne Wirkung.
func test_nicht_planbare_schlange_ist_startfehler_statt_stiller_alter_schlange() -> void:
	var stand: LadeStand = _stand(1)
	var kaputt: KaputteSchlange = KaputteSchlange.new()
	assert_bool(kaputt.planen(_ereignis(KiStub.ART_ZUG, T_EREIGNIS, 0), 60, Fehlerzaehler.new())).is_true()
	stand.schlange = kaputt
	var fehler_vorher: int = _sz.kern.fehler_wert()
	assert_bool(_laden(stand)).is_true()
	assert_str(String(_sz.kern.lade_grund())).is_equal("schlange_nicht_planbar")
	assert_str(_sz.kern.startfehler()).contains("nicht planbar")
	assert_int(_sz.kern.fehler_wert()).is_equal(fehler_vorher + 1)


# AC-B5: Der Kern schreibt die Fensterdaten unter `fenster` in den Platz; ohne Daten fehlt der Abschnitt.
func test_kern_schreibt_fensterdaten_in_den_platz() -> void:
	var kern: Kern = Kern.new(_sz.uhr, _sz.scheibe, _port, _sz.regeln, null, KernEinstellungen.new())
	var roh: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(
			"res://tests/fixtures/simulationskern/kern_regeln.json")) as Dictionary
	assert_bool(kern.klasse_b_uebernehmen(roh["klasse_b"] as Dictionary)).is_true()
	kern.ereignisse_je_sekunde_setzen(7000)
	kern.nachweis_anmelden(_nachweis)
	var vorgaben: Dictionary = {_sz.termine.schluessel(): _sz.termine, _sz.ki.schluessel(): _sz.ki,
			SCHLUESSEL_KOMMANDOS: TestSystemKommandos.new(SCHLUESSEL_KOMMANDOS)}
	for system: Fachsystem in TestsystemeFabrik.testsysteme_alle(vorgaben):
		kern.modul_registrieren(system)
	assert_bool(kern.starten()).is_true()
	kern.stand_uebernehmen(_sz.uhr.jetzt_s())
	kern.zeit_pruefen()
	_nachweis.daten = {"auftraege": [[T_KOMMANDO, EINGRIFF]]}
	kern.sichtbarkeit_setzen(false)
	assert_bool(_port.platz.has(String(Kern.FENSTER_SCHLUESSEL))).is_true()
	var fenster: Dictionary = _port.platz[String(Kern.FENSTER_SCHLUESSEL)] as Dictionary
	assert_array(fenster["kern"] as Array).is_empty()
	assert_dict(fenster["nachweis"] as Dictionary).is_equal({"auftraege": [[T_KOMMANDO, EINGRIFF]]})
	assert_array((fenster["kontrolle"] as Dictionary).keys()).contains_exactly_in_any_order(
			["zwischenstaende", "auftraege", "fensterenden"])
	_port.platz = {}
	_nachweis.daten = null
	kern.sichtbarkeit_setzen(true)
	kern.sichtbarkeit_setzen(false)
	assert_bool(_port.platz.has(String(Kern.FENSTER_SCHLUESSEL))).is_false()


func _migrieren(fenster: PlatzFormat.Abschnitt) -> LadePipeline.Ergebnis:
	var adapter: FakeAdapter = FakeAdapter.new()
	var spielstand: Spielstand = Spielstand.new()
	var abschnitte: Dictionary = {"fenster": fenster}
	var kern_abschnitte: Array[AbschnittSchreiber] = _sz.kern.abschnitte_schreiben(true)
	for schreiber: AbschnittSchreiber in kern_abschnitte:
		abschnitte[String(schreiber.schluessel)] = PlatzFormat.Abschnitt.new(schreiber.version, schreiber.werte())
	var kopf: PlatzFormat.Kopf = PlatzFormat.Kopf.new()
	kopf.schema_version = 1
	var bytes: PackedByteArray = PlatzFormat.bauen(kopf, abschnitte, _sz.uhr).bytes
	adapter.schreiben(1001, AdapterFormat.STORE_PLAETZE, "A".to_utf8_buffer(), bytes, 0)
	var fach: Array[AbschnittMigration.Fachabschnitt] = []
	for modul: Fachsystem in _sz.kern.module_in_ordnung():
		fach.append(_ModulAbschnitt.new(modul))
	var pipeline: LadePipeline = spielstand.lade_pipeline_bauen(adapter, RegeldatenPruefer.new())
	pipeline.abschnitte_setzen(fach, {})
	pipeline.starten()
	return pipeline.ergebnis()


class _ModulAbschnitt extends AbschnittMigration.Fachabschnitt:
	var _modul: Fachsystem

	func _init(modul: Fachsystem) -> void:
		_modul = modul

	func schluessel() -> StringName:
		return _modul.schluessel()

	func version() -> int:
		return _modul.version()

	func migrieren(_von: int, wert: Variant) -> Variant:
		return wert


# AC-B5 (Platz der Version 2, simulationskern/071 AC-2): Der Schlüssel läuft bis `migration` (2 -> 3: `kontrolle` leer),
# in den LadeStand, und der Kern meldet den nur dort stehenden Auftrag als `zwischenstand_fehlt`.
func test_fensterdaten_version_2_laufen_durch_die_migration_und_melden_den_auftrag_nicht_ermittelt() -> void:
	var daten: Dictionary = {"auftraege": [[T_KOMMANDO, EINGRIFF]]}
	var e: LadePipeline.Ergebnis = _migrieren(PlatzFormat.Abschnitt.new(2, {"kern": [], "nachweis": daten}))
	assert_int(e.status).is_equal(LadePipeline.Status.GEWAEHLT)
	assert_dict(e.migration.abschnitte[Kern.FENSTER_SCHLUESSEL] as Dictionary).is_equal(
			{"kern": [], "nachweis": daten, "kontrolle": {}})
	var stand: LadeStand = Spielstand.new().lade_stand_bauen(e)
	assert_dict(stand.fensterdaten as Dictionary).is_equal(daten)
	var geladen: LadeStand = _stand(2)
	geladen.fensterdaten = stand.fensterdaten
	assert_bool(_laden(geladen)).is_true()
	assert_array(_nachweis.nicht_ermittelt_aufrufe).is_equal(
			[{"t_z": T_KOMMANDO, "ohne_eingriff": EINGRIFF, "grund": &"zwischenstand_fehlt"}])


# Story 067 AC-5: Die Migration 1 -> 2 packt den alten Wert nur ein (kern leer, keine Ableitung).
func test_fenster_migration_1_nach_2_packt_den_alten_wert_nur_ein() -> void:
	var daten: Dictionary = {"auftraege": [[T_KOMMANDO, EINGRIFF]]}
	var e: LadePipeline.Ergebnis = _migrieren(PlatzFormat.Abschnitt.new(1, daten))
	assert_int(e.status).is_equal(LadePipeline.Status.GEWAEHLT)
	assert_dict(e.migration.abschnitte[Kern.FENSTER_SCHLUESSEL] as Dictionary).is_equal(
			{"kern": [], "nachweis": daten, "kontrolle": {}})


# simulationskern/071: Ab Version 3 ist `kontrolle` ein Dictionary; fehlt es oder hat es die falsche Form, scheitert die Migration.
func test_fenster_version_3_ohne_kontrolle_scheitert_die_migration() -> void:
	var ohne: LadePipeline.Ergebnis = _migrieren(PlatzFormat.Abschnitt.new(3, {"kern": [], "nachweis": {}}))
	assert_int(ohne.status).is_equal(LadePipeline.Status.MIGRATION_GESCHEITERT)
	var falsch: LadePipeline.Ergebnis = _migrieren(PlatzFormat.Abschnitt.new(3, {"kern": [], "nachweis": {}, "kontrolle": [1]}))
	assert_int(falsch.status).is_equal(LadePipeline.Status.MIGRATION_GESCHEITERT)


# AC-B5: neuere Version heißt Aktualisieren; ein Abschnitt ohne Dictionary scheitert.
func test_fenster_migration_lehnt_neuere_version_und_falsche_form_ab() -> void:
	var neuer: LadePipeline.Ergebnis = _migrieren(PlatzFormat.Abschnitt.new(Kern.FENSTER_VERSION + 1, {"a": 1}))
	assert_int(neuer.status).is_equal(LadePipeline.Status.BITTE_AKTUALISIEREN)
	var ohne_kern: LadePipeline.Ergebnis = _migrieren(PlatzFormat.Abschnitt.new(Kern.FENSTER_VERSION, {"a": 1}))
	assert_int(ohne_kern.status).is_equal(LadePipeline.Status.MIGRATION_GESCHEITERT)
	var falsch: LadePipeline.Ergebnis = _migrieren(PlatzFormat.Abschnitt.new(Kern.FENSTER_VERSION, [1]))
	assert_int(falsch.status).is_equal(LadePipeline.Status.MIGRATION_GESCHEITERT)
