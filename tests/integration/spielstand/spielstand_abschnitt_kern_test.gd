## Story 044: Abschnitt `kern` speichern und laden (E, Besitz, Warteschlange; Spielstand AC-1..AC-4).
## Der Kern ist der echte [Kern]; Platz, Pipeline und Spielstand laufen gegen den [FakeAdapter].
extends GdUnitTestSuite

const SCHLUESSEL_KOMMANDOS: StringName = &"wirtschaft"
const ART_TERMIN: StringName = &"test_zug"
const ART_KI: StringName = KiStub.ART_ZUG
const T_MITTE: int = 20
const T_ENDE: int = 40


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


var _adapter: FakeAdapter
var _spielstand: Spielstand
var _schreib_id: int = 3000


func before_test() -> void:
	_adapter = FakeAdapter.new()
	_spielstand = Spielstand.new()
	_schreib_id = 3000


# Gestarteter Kern in Live (Spielzeit = Uhr).
func _live_bauen() -> SzFabrik.SzAufbau:
	var aufbau: SzFabrik.SzAufbau = SzFabrik.sz_bauen()
	aufbau.kern = Kern.new(aufbau.uhr, aufbau.scheibe, aufbau.speicher, aufbau.regeln, null, KernEinstellungen.new())
	aufbau.kern.ereignisse_je_sekunde_setzen(7000)
	var vorgaben: Dictionary = {aufbau.termine.schluessel(): aufbau.termine, aufbau.ki.schluessel(): aufbau.ki,
			SCHLUESSEL_KOMMANDOS: TestSystemKommandos.new(SCHLUESSEL_KOMMANDOS)}
	for system: Fachsystem in TestsystemeFabrik.testsysteme_alle(vorgaben):
		aufbau.kern.modul_registrieren(system)
	assert_bool(aufbau.kern.starten()).is_true()
	aufbau.kern.stand_uebernehmen(aufbau.uhr.jetzt_s())
	aufbau.kern.zeit_pruefen()
	return aufbau


func _termin(zeit: int, art: StringName, nummer: int) -> Ereignis:
	var e: Ereignis = Ereignis.new()
	e.zeit = zeit
	e.art = art
	e.quelle = 1
	e.nummer = nummer
	e.werte = PackedInt64Array([7, nummer])
	return e


# Gleiche Vorgabe für jeden Lauf: Termine bei +10, +30, +70, E = 2, Besitz belegt.
func _vorgabe(aufbau: SzFabrik.SzAufbau) -> void:
	var kern: Kern = aufbau.kern
	var t0: int = kern.spielzeit_s()
	var fehler: Fehlerzaehler = kern.fehler_port().zaehler()
	assert_bool(kern.warteschlange().planen(_termin(t0 + 10, ART_TERMIN, 1), 1, fehler)).is_true()
	assert_bool(kern.warteschlange().planen(_termin(t0 + 30, ART_KI, 2), 1, fehler)).is_true()
	assert_bool(kern.warteschlange().planen(_termin(t0 + 70, ART_TERMIN, 3), 2, fehler)).is_true()
	kern.fehler_melden(&"test_fehlaufruf", 1)
	kern.fehler_melden(&"test_fehlaufruf", 2)
	assert_int(kern.besitz().stammobjekt_vergeben(1, Kennungen.BEREICH_SPIELER, fehler)).is_not_equal(Kennungen.KEINE_QUELLE)
	assert_int(kern.besitz().bewegung_vergeben(Kennungen.quelle_bilden(1, Kennungen.erste_laufnummer(1, Kennungen.BEREICH_SPIELER)), 4, fehler)).is_equal(0)
	assert_int(kern.besitz().eingriff_vergeben(fehler)).is_greater(0)


func _vorruecken(aufbau: SzFabrik.SzAufbau, sekunden: int) -> void:
	aufbau.uhr.vorwaerts(sekunden)
	aufbau.kern.zeit_pruefen()
	aufbau.kern.auf_zielzeit_vorruecken()


func _summe(kern: Kern) -> String:
	var e: Pruefsumme.Ergebnis = Pruefsumme.ueber_abschnitte(kern.abschnitte_schreiben())
	assert_bool(e.ok).is_true()
	return e.als_text()


func _kern_werte(kern: Kern) -> Array:
	return kern.abschnitte_schreiben()[0].werte()


# LadeStand aus dem Zustand eines Kerns, wie Spielstand und Pipeline ihn bauen würden.
func _stand_aus(kern: Kern) -> LadeStand:
	var stand: LadeStand = LadeStand.new()
	for schreiber: AbschnittSchreiber in kern.abschnitte_schreiben():
		if schreiber.schluessel == KernAbschnitt.SCHLUESSEL:
			var kern_abschnitt: KernAbschnitt = KernAbschnitt.lesen(schreiber.werte())
			assert_object(kern_abschnitt).is_not_null()
			stand.fehler_wert = kern_abschnitt.fehler_wert
			stand.besitz = kern_abschnitt.besitz
			stand.schlange = kern_abschnitt.schlange
			continue
		stand.abschnitte[String(schreiber.schluessel)] = LadeStand.Abschnitt.new(schreiber.version, schreiber.werte())
	stand.kopf.spielzeit_s = kern.spielzeit_s()
	# Gleiche Regeldaten-Version wie der Kern: Regeldaten tragen jetzt Phasen, eine andere Version schlüsselte neu.
	stand.kopf.regeldaten_version = SzFabrik.sz_bauen().regeln.version()
	return stand


# Neuer Kern übernimmt den Stand von [param quelle]; die Uhr steht danach auf der Spielzeit des Standes.
func _neu_geladen(quelle: Kern) -> SzFabrik.SzAufbau:
	var aufbau: SzFabrik.SzAufbau = SzFabrik.sz_bauen()
	aufbau.kern = Kern.new(aufbau.uhr, aufbau.scheibe, aufbau.speicher, aufbau.regeln, null, KernEinstellungen.new())
	aufbau.kern.ereignisse_je_sekunde_setzen(7000)
	var vorgaben: Dictionary = {aufbau.termine.schluessel(): aufbau.termine, aufbau.ki.schluessel(): aufbau.ki,
			SCHLUESSEL_KOMMANDOS: TestSystemKommandos.new(SCHLUESSEL_KOMMANDOS)}
	for system: Fachsystem in TestsystemeFabrik.testsysteme_alle(vorgaben):
		aufbau.kern.modul_registrieren(system)
	assert_bool(aufbau.kern.starten()).is_true()
	var stand: LadeStand = _stand_aus(quelle)
	aufbau.speicher.platz_schreiben({"x": [1]}, PlatzKopf.new())
	aufbau.uhr.setzen(stand.kopf.spielzeit_s)
	assert_bool(aufbau.kern.laden_starten(func() -> LadeStand: return stand)).is_true()
	assert_int(aufbau.kern.spielzeit_s()).is_equal(stand.kopf.spielzeit_s)
	return aufbau


func _platz_bytes(kern: Kern, aufbau: SzFabrik.SzAufbau, kern_werte: Variant = null) -> PackedByteArray:
	var abschnitte: Dictionary = {}
	for schreiber: AbschnittSchreiber in kern.abschnitte_schreiben():
		var werte: Array = schreiber.werte()
		if schreiber.schluessel == KernAbschnitt.SCHLUESSEL and kern_werte != null:
			werte = kern_werte as Array
		abschnitte[String(schreiber.schluessel)] = PlatzFormat.Abschnitt.new(schreiber.version, werte)
	var kopf: PlatzFormat.Kopf = PlatzFormat.Kopf.new()
	kopf.schema_version = 1
	kopf.regeldaten_version = aufbau.regeln.version()
	kopf.generation = 1
	kopf.sicherungsnummer = 1
	return PlatzFormat.bauen(kopf, abschnitte, aufbau.uhr).bytes


func _pipeline(kern: Kern, bytes: PackedByteArray) -> LadePipeline.Ergebnis:
	_schreib_id += 1
	_adapter.schreiben(_schreib_id, AdapterFormat.STORE_PLAETZE, "A".to_utf8_buffer(), bytes, 0)
	var fach: Array[AbschnittMigration.Fachabschnitt] = []
	for modul: Fachsystem in kern.module_in_ordnung():
		fach.append(ModulAbschnitt.new(modul))
	var pipeline: LadePipeline = _spielstand.lade_pipeline_bauen(_adapter, RegeldatenPruefer.new())
	pipeline.abschnitte_setzen(fach, {})
	pipeline.starten()
	return pipeline.ergebnis()


# AC-1
func test_ac1_abschnitt_kern_traegt_e_besitz_und_warteschlange_ganzzahlig() -> void:
	# Arrange
	var aufbau: SzFabrik.SzAufbau = _live_bauen()
	_vorgabe(aufbau)

	# Act
	var abschnitte: Array[AbschnittSchreiber] = aufbau.kern.abschnitte_schreiben()

	# Assert
	assert_str(String(abschnitte[0].schluessel)).is_equal("kern")
	assert_int(abschnitte[0].version).is_equal(KernAbschnitt.VERSION)
	assert_bool(abschnitte[0].kodieren().ok).is_true()
	var werte: Array = abschnitte[0].werte()
	assert_int(werte[0] as int).is_equal(2)
	var gelesen: KernAbschnitt = KernAbschnitt.lesen(werte)
	assert_object(gelesen).is_not_null()
	assert_int(gelesen.fehler_wert).is_equal(2)
	assert_int(gelesen.besitz.naechster_eingriff()).is_equal(aufbau.kern.besitz().naechster_eingriff())
	assert_int(gelesen.schlange.groesse()).is_equal(3)
	var wieder: AbschnittSchreiber = AbschnittSchreiber.new()
	KernAbschnitt.schreiben(wieder, gelesen.fehler_wert, gelesen.besitz, gelesen.schlange)
	assert_array(wieder.werte()).is_equal(werte)


# AC-2
func test_ac2_lade_stand_bauen_fuellt_e_besitz_und_schlange() -> void:
	# Arrange
	var aufbau: SzFabrik.SzAufbau = _live_bauen()
	_vorgabe(aufbau)
	var e: LadePipeline.Ergebnis = _pipeline(aufbau.kern, _platz_bytes(aufbau.kern, aufbau))
	assert_int(e.status).is_equal(LadePipeline.Status.GEWAEHLT)

	# Act
	var stand: LadeStand = _spielstand.lade_stand_bauen(e)

	# Assert
	assert_int(stand.fehler_wert).is_equal(2)
	assert_int(stand.besitz.naechster_eingriff()).is_equal(aufbau.kern.besitz().naechster_eingriff())
	assert_int(stand.schlange.groesse()).is_equal(3)
	assert_bool(stand.abschnitte.has("kern")).is_false()


func test_ac2_beschaedigter_abschnitt_kern_meldet_ladefehler_statt_leerer_werte() -> void:
	# Arrange
	var aufbau: SzFabrik.SzAufbau = _live_bauen()
	_vorgabe(aufbau)
	var kaputt: Array = _kern_werte(aufbau.kern).duplicate(true)
	kaputt[1] = [1, 2, 3]

	# Act
	var e: LadePipeline.Ergebnis = _pipeline(aufbau.kern, _platz_bytes(aufbau.kern, aufbau, kaputt))

	# Assert
	assert_int(e.status).is_equal(LadePipeline.Status.MIGRATION_GESCHEITERT)
	assert_str(_spielstand.lade_ergebnis_bauen(e).code).is_equal("L5")


func test_ac2_migration_kennt_kern_und_meldet_neuere_version() -> void:
	# Arrange
	var aufbau: SzFabrik.SzAufbau = _live_bauen()
	var bytes: PackedByteArray = _platz_bytes(aufbau.kern, aufbau)
	var platz: LadePipeline.GelesenerPlatz = LadePipeline.GelesenerPlatz.new()
	platz.bytes = bytes
	platz.schema_version = 1

	# Act
	var fach: Array[AbschnittMigration.Fachabschnitt] = []
	for modul: Fachsystem in aufbau.kern.module_in_ordnung():
		fach.append(ModulAbschnitt.new(modul))
	var ergebnis: AbschnittMigration.Ergebnis = AbschnittMigration.ausfuehren(platz, fach, {})

	# Assert
	assert_int(ergebnis.status).is_equal(AbschnittMigration.Status.OK)
	assert_bool(ergebnis.abschnitte.has(&"kern")).is_true()


# AC-3
func test_ac3_sichern_und_neu_laden_mittendrin_ergibt_denselben_endstand() -> void:
	# Arrange: Lauf B ununterbrochen, Lauf A sichert nach T_MITTE und läuft in einem neuen Kern weiter
	var b: SzFabrik.SzAufbau = _live_bauen()
	_vorgabe(b)
	_vorruecken(b, T_MITTE)
	_vorruecken(b, T_ENDE)
	var a: SzFabrik.SzAufbau = _live_bauen()
	_vorgabe(a)
	_vorruecken(a, T_MITTE)
	assert_int(a.kern.warteschlange().groesse()).is_equal(2)

	# Act
	var c: SzFabrik.SzAufbau = _neu_geladen(a.kern)
	assert_int(c.kern.warteschlange().groesse()).is_equal(2)
	assert_int(c.kern.fehler_wert()).is_equal(2)
	_vorruecken(c, T_ENDE)

	# Assert
	assert_int(c.kern.spielzeit_s()).is_equal(b.kern.spielzeit_s())
	assert_str(_summe(c.kern)).is_equal(_summe(b.kern))
	assert_int(c.kern.fehler_wert()).is_equal(b.kern.fehler_wert())
	assert_int(c.kern.besitz().naechster_eingriff()).is_equal(b.kern.besitz().naechster_eingriff())
	assert_int(c.kern.warteschlange().groesse()).is_equal(b.kern.warteschlange().groesse())
	assert_array(_kern_werte(c.kern)).is_equal(_kern_werte(b.kern))
	assert_int(b.kern.warteschlange().groesse()).is_equal(1)


# AC-4
func test_ac4_nachweis_und_fenster_aendern_zustand_pruefsumme_und_e_nicht() -> void:
	# Arrange: ohne Nachweis und Fenster (keine Klasse B) gegen beides
	var ohne: SzFabrik.SzAufbau = _live_bauen()
	var mit: SzFabrik.SzAufbau = _mit_nachweis_und_fenster()
	assert_object(mit.kern.fenster()).is_not_null()
	assert_object(ohne.kern.fenster()).is_null()

	# Act: dieselbe Folge aus Ereignissen und Fehlaufrufen
	for aufbau: SzFabrik.SzAufbau in [ohne, mit]:
		_vorgabe(aufbau)
		_vorruecken(aufbau, T_MITTE)
		aufbau.kern.fehler_melden(&"test_fehlaufruf", 3)
		_vorruecken(aufbau, T_ENDE)

	# Assert
	assert_int(mit.kern.spielzeit_s()).is_equal(ohne.kern.spielzeit_s())
	assert_str(String(mit.kern.zustand())).is_equal(String(ohne.kern.zustand()))
	assert_int(mit.kern.fehler_wert()).is_equal(3)
	assert_int(mit.kern.fehler_wert()).is_equal(ohne.kern.fehler_wert())
	assert_str(_summe(mit.kern)).is_equal(_summe(ohne.kern))


func _mit_nachweis_und_fenster() -> SzFabrik.SzAufbau:
	var aufbau: SzFabrik.SzAufbau = SzFabrik.sz_bauen()
	aufbau.kern = Kern.new(aufbau.uhr, aufbau.scheibe, aufbau.speicher, aufbau.regeln, null, KernEinstellungen.new())
	aufbau.kern.nachweis_anmelden(TestNachweis.new())
	aufbau.kern.ereignisse_je_sekunde_setzen(7000)
	var daten: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(
			SzFabrik.FIXTURE_ORDNER + SzFabrik.KERN_REGELN)) as Dictionary
	assert_bool(aufbau.kern.klasse_b_uebernehmen(daten["klasse_b"] as Dictionary)).is_true()
	var a: Dictionary = daten["klasse_a"] as Dictionary
	aufbau.kern.kontroll_grenzen_setzen(Ganzzahl.lesen(a["zwischenstand_max"]).wert,
			Ganzzahl.lesen(a["kontroll_versuche_max"]).wert)
	var vorgaben: Dictionary = {aufbau.termine.schluessel(): aufbau.termine, aufbau.ki.schluessel(): aufbau.ki,
			SCHLUESSEL_KOMMANDOS: TestSystemKommandos.new(SCHLUESSEL_KOMMANDOS)}
	for system: Fachsystem in TestsystemeFabrik.testsysteme_alle(vorgaben):
		aufbau.kern.modul_registrieren(system)
	assert_bool(aufbau.kern.starten()).is_true()
	aufbau.kern.stand_uebernehmen(aufbau.uhr.jetzt_s())
	aufbau.kern.zeit_pruefen()
	return aufbau
