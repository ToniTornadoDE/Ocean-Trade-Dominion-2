## Weltdaten Story 025: entfernte Kennung in Zustand und Kommando im Standardszenario `SZ_M`
## (GDD weltdaten AC-25, AC-29). `R2o` entfernt Hafen 4. AC-25 läuft über die echte Ladepipeline mit dem
## Fake-Adapter, den Export und den Kern; AC-29 über den Kern mit einem Testsystem, das Kommandos über
## `hat_kennung` prüft. Die Fachsystem-Prüfung selbst leisten die Epics der Systeme (ADR-0004 Abschnitt 4).
extends GdUnitTestSuite

const ABWESENHEIT_S: int = 60
const T_KOMMANDO: int = 35
const EINGRIFF: int = 5
## Zustandsversion des Testsystems im Build: Der Platz trägt Version 1, Schritt 5 migriert 1 nach 2.
const BUILD_VERSION_KENNUNG: int = 2


## Fachabschnitt-Sicht auf ein Fachsystem für Schritt 5 (Identität, Version des Systems).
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


## Fachabschnitt von [SzM.KennungTest] mit Migration 1 nach 2 ohne Abbildung entfernter Häfen: Der Zustand wird
## nur übernommen, wenn die Regeldaten den gehaltenen Hafen kennen, sonst scheitert die Migration.
class KennungAbschnitt extends AbschnittMigration.Fachabschnitt:
	var _regeln: Regeldaten

	func _init(regeln: Regeldaten) -> void:
		_regeln = regeln

	func schluessel() -> StringName:
		return SzM.SCHLUESSEL_KENNUNG

	func version() -> int:
		return BUILD_VERSION_KENNUNG

	func migrieren(von_version: int, wert: Variant) -> Variant:
		if von_version != 1 or not wert is Array:
			return null
		var pruefer: SzM.KennungTest = SzM.KennungTest.new(SzM.SCHLUESSEL_KENNUNG, _regeln)
		if not pruefer.abschnitt_lesen(AbschnittLeser.new((wert as Array).duplicate(true)), 1):
			return null
		return wert


## Hält Hafen und nimmt Kommandos [constant ART] nur an, wenn die Regeldaten den Hafen aus den Nutzdaten kennen.
class HafenKommando extends SzM.KennungTest:
	## Kommandoart des Systems.
	const ART: StringName = &"hafen_ansteuern"
	## Ablehnungsgrund bei unbekanntem Hafen.
	const GRUND_HAFEN_UNBEKANNT: StringName = &"hafen_unbekannt"
	## Anzahl angewendeter Kommandos.
	var angewendet: int = 0

	func kommandoarten() -> Array[StringName]:
		return [ART]

	func kommando_pruefen(kommando: Kommando) -> PruefErgebnis:
		var ergebnis: PruefErgebnis = PruefErgebnis.new()
		var hafen: int = kommando.nutzdaten.get("hafen", -1) as int
		if _regeln.welt.hat_kennung(WeltLeser.ART_HAFEN, hafen):
			ergebnis.angenommen = true
		else:
			ergebnis.grund = GRUND_HAFEN_UNBEKANNT
		return ergebnis

	func kommando_anwenden(kommando: Kommando) -> Wirkung:
		if kommando_pruefen(kommando).angenommen:
			angewendet += 1
		return Wirkung.new()

	func kopieren() -> Fachsystem:
		var kopie: HafenKommando = HafenKommando.new(_schluessel, _regeln, _version)
		kopie.hafen = hafen
		kopie.angewendet = angewendet
		kopie._fehler = _fehler
		return kopie


var _adapter: FakeAdapter
var _spielstand: Spielstand
var _schreib_id: int = 2000


func before_test() -> void:
	_adapter = FakeAdapter.new()
	_spielstand = Spielstand.new()
	_schreib_id = 2000


# --- AC-25 ---------------------------------------------------------------------------------------------------

func _platz(a: SzM.Aufbau, nummer: int) -> PackedByteArray:
	var abschnitte: Dictionary = {}
	for schreiber: AbschnittSchreiber in a.kern.abschnitte_schreiben():
		abschnitte[String(schreiber.schluessel)] = PlatzFormat.Abschnitt.new(schreiber.version, schreiber.werte())
	var kopf: PlatzFormat.Kopf = PlatzFormat.Kopf.new()
	kopf.schema_version = 1
	kopf.regeldaten_version = RegeldatenVarianten.version(RegeldatenVarianten.R1_M)
	kopf.generation = 1
	kopf.journal_basis = 0
	kopf.sicherungsnummer = nummer
	kopf.spielzeit = SzM.STAND_ZEIT_S
	return PlatzFormat.bauen(kopf, abschnitte, a.sz.uhr).bytes


func _ablegen(name: String, bytes: PackedByteArray) -> void:
	_schreib_id += 1
	_adapter.schreiben(_schreib_id, AdapterFormat.STORE_PLAETZE, name.to_utf8_buffer(), bytes, 0)


func _platz_roh(name: String) -> PackedByteArray:
	var empfangen: Array = []
	var id: int = _schreib_id + 500
	_adapter.fertig.connect(func(i: int, _e: StringName, daten: PackedByteArray) -> void:
		if i == id:
			empfangen.append(daten))
	_adapter.lesen_alle(id, AdapterFormat.STORE_PLAETZE)
	return AdapterFormat.antwort_lesen(empfangen[0]).texte[name]


# Pipeline über beide Plätze mit den Fachabschnitten des Kerns; der Hafen-Abschnitt migriert wie [KennungAbschnitt].
func _pipeline(a: SzM.Aufbau) -> LadePipeline.Ergebnis:
	var liste: Array[AbschnittMigration.Fachabschnitt] = []
	for modul: Fachsystem in a.kern.module_in_ordnung():
		if modul.schluessel() == SzM.SCHLUESSEL_KENNUNG:
			liste.append(KennungAbschnitt.new(a.regeln))
		else:
			liste.append(ModulAbschnitt.new(modul))
	var pipeline: LadePipeline = _spielstand.lade_pipeline_bauen(_adapter, RegeldatenPruefer.new())
	pipeline.abschnitte_setzen(liste, {})
	pipeline.starten()
	return pipeline.ergebnis()


# Der Platz kommt aus R1_M (Hafen 4 im Zustand); der Kern läuft mit [param variante].
func _aufbau_mit_plaetzen(variante: StringName) -> SzM.Aufbau:
	var quelle: SzM.Aufbau = SzM.bauen(RegeldatenVarianten.R1_M)
	var a: SzM.Aufbau = SzM.bauen(variante)
	assert_int(a.kennung.hafen).is_equal(RegeldatenVarianten.ENTFERNTER_HAFEN)
	var abschnitte_a: PackedByteArray = _platz(quelle, 3)
	var abschnitte_b: PackedByteArray = _platz(quelle, 5)
	_ablegen("A", abschnitte_a)
	_ablegen("B", abschnitte_b)
	return a


func _kern_laden_l5(a: SzM.Aufbau, e: LadePipeline.Ergebnis) -> void:
	a.sz.speicher.modus_setzen(FakeSpeicher.Aufruf.LADEN, FakeSpeicher.Modus.NIE_ANTWORTEN)
	a.sz.uhr.vorwaerts(ABWESENHEIT_S)
	var aufgerufen: Array[bool] = [false]
	assert_bool(a.kern.laden_starten(func() -> LadeStand:
		aufgerufen[0] = true
		return _spielstand.lade_stand_bauen(e))).is_true()
	a.sz.speicher.geladen.emit(_spielstand.lade_ergebnis_bauen(e))
	assert_bool(aufgerufen[0]).is_false()


# AC-25
func test_entfernte_kennung_im_zustand_ohne_migration_endet_in_migration_gescheitert_mit_export() -> void:
	# Arrange: Platz aus SZ_M mit Hafen 4, Kern und Regeldaten R2o
	var a: SzM.Aufbau = _aufbau_mit_plaetzen(RegeldatenVarianten.R2O)
	assert_bool(a.regeln.welt.hat_kennung(WeltLeser.ART_HAFEN, RegeldatenVarianten.ENTFERNTER_HAFEN)).is_false()
	var a_vorher: PackedByteArray = _platz_roh("A")
	var b_vorher: PackedByteArray = _platz_roh("B")
	var summe_vorher: Pruefsumme.Ergebnis = Pruefsumme.ueber_abschnitte(a.kern.abschnitte_schreiben())

	# Act: Pipeline, Auswertung im Spielstand, Kern
	var e: LadePipeline.Ergebnis = _pipeline(a)
	# Die Pipeline beansprucht die Generation (Schritt 2); danach darf nichts mehr geschrieben werden.
	var schreibvorgaenge: int = _adapter.schreibvorgaenge()
	_spielstand.laden_auswerten(e)
	_kern_laden_l5(a, e)

	# Assert: Migration gescheitert, kein Teil-Laden
	assert_int(e.status).is_equal(LadePipeline.Status.MIGRATION_GESCHEITERT)
	assert_str(e.migration.schluessel).is_equal(String(SzM.SCHLUESSEL_KENNUNG))
	assert_dict(e.migration.abschnitte).is_empty()
	assert_object(e.platz).is_null()
	var le: LadeErgebnis = _spielstand.lade_ergebnis_bauen(e)
	assert_str(String(le.code)).is_equal("L5")
	assert_str(String(le.grund)).is_equal("migration_gescheitert")
	assert_bool(_spielstand.schreiben_gesperrt()).is_true()
	assert_bool(a.kern.laden().gescheitert()).is_true()
	assert_str(String(a.kern.laden().grund())).is_equal("migration_gescheitert")
	assert_str(String(a.kern.zustand())).is_equal("laden")
	assert_int(a.kern.spielzeit_s()).is_equal(0)
	assert_bool(Pruefsumme.ueber_abschnitte(a.kern.abschnitte_schreiben()).wert == summe_vorher.wert).is_true()
	# Assert: beide Plätze bytegleich, nichts geschrieben
	assert_bool(_platz_roh("A") == a_vorher).is_true()
	assert_bool(_platz_roh("B") == b_vorher).is_true()
	assert_int(_adapter.schreibvorgaenge()).is_equal(schreibvorgaenge)

	# Assert: der Export bietet den neueren Platz (B) als LWEX an und ändert nichts
	var export: SpielstandExport = SpielstandExport.new()
	export.platz_merken(&"A", _platz_roh("A"), 0)
	export.platz_merken(&"B", _platz_roh("B"), 0)
	assert_bool(export.hat_gueltigen_platz()).is_true()
	var block: PackedByteArray = export.exportieren()
	assert_array(block.slice(0, 4)).is_equal(Array(SpielstandExport.KENNUNG))
	assert_bool(block.slice(SpielstandExport.KOPF_BYTES) == b_vorher).is_true()
	assert_bool(_platz_roh("A") == a_vorher).is_true()
	assert_bool(_platz_roh("B") == b_vorher).is_true()


# AC-25 Gegenprobe: dieselben Plätze mit Regeldaten, die Hafen 4 kennen (R2h), laden.
func test_gegenprobe_regeldaten_mit_hafen_4_migrieren_ohne_scheitern() -> void:
	var a: SzM.Aufbau = _aufbau_mit_plaetzen(RegeldatenVarianten.R2H)
	var e: LadePipeline.Ergebnis = _pipeline(a)
	_spielstand.laden_auswerten(e)
	assert_int(e.status).is_equal(LadePipeline.Status.GEWAEHLT)
	assert_str(String(_spielstand.lade_ergebnis_bauen(e).code)).is_equal("L1")
	assert_bool(_spielstand.schreiben_gesperrt()).is_false()
	assert_int(e.versionen[SzM.SCHLUESSEL_KENNUNG] as int).is_equal(BUILD_VERSION_KENNUNG)


# Direkter Kern-Weg ohne Pipeline: Der Kern lehnt den Zustand ab und bleibt in Laden.
func test_kern_uebernimmt_den_zustand_mit_entferntem_hafen_nicht() -> void:
	var a: SzM.Aufbau = SzM.bauen(RegeldatenVarianten.R2O)
	var stand: LadeStand = SzM.stand_aus_r1_m(a)
	assert_bool(SzM.laden(a, stand)).is_true()
	assert_str(String(a.kern.lade_grund())).is_equal("abschnitt_unlesbar")
	assert_str(String(a.kern.zustand())).is_equal("laden")
	assert_array(a.leser.werte).is_empty()


# --- AC-29 ---------------------------------------------------------------------------------------------------

class KommandoAufbau extends RefCounted:
	var kern: Kern
	var sz: SzFabrik.SzAufbau
	var regeln: Regeldaten
	var hafen: HafenKommando
	var nachweis: TestNachweis


func _kern_bauen(variante: StringName) -> KommandoAufbau:
	var a: KommandoAufbau = KommandoAufbau.new()
	a.regeln = RegeldatenVarianten.regeldaten(variante)
	a.sz = SzFabrik.sz_bauen(SzFabrik.REGELDATEN_R1)
	a.nachweis = TestNachweis.new()
	a.hafen = HafenKommando.new(SzM.SCHLUESSEL_KENNUNG, a.regeln)
	a.kern = Kern.new(a.sz.uhr, a.sz.scheibe, a.sz.speicher, a.regeln, null, KernEinstellungen.new())
	var klasse_b: Dictionary = SzFabrik.klasse_b_lesen(SzFabrik.KERN_REGELN)
	a.kern.rueckstand_max_setzen(klasse_b[&"live_rueckstand_max_s"] as int)
	a.kern.nachhol_sicherung_setzen(klasse_b[&"nachhol_sicherung_s"] as int)
	a.kern.ereignisse_je_sekunde_setzen(7000)
	var roh: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(
			"res://tests/fixtures/simulationskern/kern_regeln.json")) as Dictionary
	assert_bool(a.kern.klasse_b_uebernehmen(roh["klasse_b"] as Dictionary)).is_true()
	a.kern.kontroll_grenzen_setzen(2, 3)
	a.kern.nachweis_anmelden(a.nachweis)
	var vorgaben: Dictionary = {a.sz.termine.schluessel(): a.sz.termine, a.sz.ki.schluessel(): a.sz.ki,
			SzM.SCHLUESSEL_KENNUNG: a.hafen}
	for system: Fachsystem in TestsystemeFabrik.testsysteme_alle(vorgaben):
		a.kern.modul_registrieren(system)
	assert_str(a.kern.startfehler()).is_empty()
	assert_bool(a.kern.starten()).is_true()
	return a


func _kommando(hafen: int, zeit_s: int, eingriff_id: int) -> Kommando:
	var k: Kommando = Kommando.new()
	k.art = HafenKommando.ART
	k.besitzer = KommandoDienst.BESITZER_SPIELER
	k.zeitstempel = zeit_s
	k.eingriff_id = eingriff_id
	k.nutzdaten = {"hafen": hafen}
	return k


# Stand aus SZ_M, dessen Zustandsabschnitt migriert ist (Hafen 3 statt 4), mit den Journal-Einträgen.
func _stand(a: KommandoAufbau, eintraege: Array[JournalWiedergabe.Eintrag]) -> LadeStand:
	var stand: LadeStand = LadeStand.new()
	for modul: Fachsystem in a.kern.module_in_ordnung():
		var quelle: Fachsystem = modul
		if modul.schluessel() == SzM.SCHLUESSEL_KENNUNG:
			var migriert: HafenKommando = HafenKommando.new(SzM.SCHLUESSEL_KENNUNG, a.regeln)
			migriert.hafen = 3
			quelle = migriert
		var schreiber: AbschnittSchreiber = AbschnittSchreiber.new()
		schreiber.schluessel = quelle.schluessel()
		schreiber.version = quelle.version()
		quelle.abschnitt_schreiben(schreiber)
		stand.abschnitte[String(quelle.schluessel())] = LadeStand.Abschnitt.new(schreiber.version, schreiber.werte())
	stand.kopf.spielzeit_s = SzM.STAND_ZEIT_S
	stand.kopf.regeldaten_version = RegeldatenVarianten.version(RegeldatenVarianten.R1_M)
	stand.kopf.journal_basis = 1
	stand.schlange = EreignisWarteschlange.new()
	stand.eintraege = eintraege
	return stand


func _laden(a: KommandoAufbau, stand: LadeStand) -> void:
	a.sz.speicher.platz_schreiben({"x": [1]}, PlatzKopf.new())
	a.sz.uhr.vorwaerts(ABWESENHEIT_S)
	assert_bool(a.kern.laden_starten(func() -> LadeStand: return stand)).is_true()
	assert_str(String(a.kern.lade_grund())).is_empty()


# AC-29
func test_kommando_auf_entfernten_hafen_wird_beim_nachholen_verworfen() -> void:
	# Arrange: ein Kommando auf Hafen 4, eines auf Hafen 3 (bleibt gültig)
	var a: KommandoAufbau = _kern_bauen(RegeldatenVarianten.R2O)
	var eintraege: Array[JournalWiedergabe.Eintrag] = [
		JournalWiedergabe.Eintrag.aus_kommando(5, 1, _kommando(4, T_KOMMANDO, EINGRIFF)),
		JournalWiedergabe.Eintrag.aus_kommando(6, 1, _kommando(3, T_KOMMANDO + 1, EINGRIFF + 1)),
	]
	_laden(a, _stand(a, eintraege))
	var e_vorher: int = a.kern.fehler_wert()

	# Act
	assert_bool(a.kern.auf_zielzeit_vorruecken()).is_true()

	# Assert: nur das Kommando auf Hafen 3 wirkt; E bleibt; der Eingriff des verworfenen ist nicht ermittelt
	assert_int(a.hafen.angewendet).is_equal(1)
	assert_int(a.kern.fehler_wert()).is_equal(e_vorher)
	assert_int(a.kern.fehler_wert()).is_equal(0)
	assert_array(a.nachweis.nicht_ermittelt_aufrufe).is_equal(
			[{"t_z": T_KOMMANDO, "ohne_eingriff": EINGRIFF, "grund": &"regeldaten_geaendert"}])


# AC-29 Gegenprobe: R2h kennt Hafen 4, beide Kommandos wirken, nichts wird gemeldet.
func test_gegenprobe_kommando_auf_hafen_4_wirkt_wenn_die_regeldaten_ihn_kennen() -> void:
	var a: KommandoAufbau = _kern_bauen(RegeldatenVarianten.R2H)
	var eintraege: Array[JournalWiedergabe.Eintrag] = [
		JournalWiedergabe.Eintrag.aus_kommando(5, 1, _kommando(4, T_KOMMANDO, EINGRIFF)),
		JournalWiedergabe.Eintrag.aus_kommando(6, 1, _kommando(3, T_KOMMANDO + 1, EINGRIFF + 1)),
	]
	_laden(a, _stand(a, eintraege))
	assert_bool(a.kern.auf_zielzeit_vorruecken()).is_true()
	assert_int(a.hafen.angewendet).is_equal(2)
	assert_int(a.kern.fehler_wert()).is_equal(0)
	assert_array(a.nachweis.nicht_ermittelt_aufrufe).is_empty()
