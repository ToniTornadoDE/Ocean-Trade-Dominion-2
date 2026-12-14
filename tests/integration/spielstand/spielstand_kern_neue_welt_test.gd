## Story 031: Neue Welt mit dem echten Kern (Spielstand AC-14, AC-15; Vorarbeit AC-B1; ADR-0002 §16).
## Kern ist der echte [Kern]. Er gründet über einen Test-Port, der [method SpeicherPort.welt_anlegen] an die
## [SpielstandGruendung] gegen den [FakeAdapter] reicht und die Antwort an Kern und Spielstand zurückgibt
## (es gibt noch keinen echten SpeicherPort im Spielstand). Gründungsblatt und Bestätigungsstreifen gehören dem
## Epic Identität/Einstieg; [GruendungOberflaecheStub] vertritt sie, bis sie existieren.
extends GdUnitTestSuite

const SCHLUESSEL_KOMMANDOS: StringName = &"wirtschaft"
const FRIST_MS: int = 5000
const VERZOEGERUNG_MS: int = 100


## Stub der Oberfläche: erst das Blatt, dann der Streifen „Diese Welt zuerst exportieren“. Nur eine Bestätigung
## im Streifen löst die Gründung am Kern aus.
class GruendungOberflaecheStub extends RefCounted:
	var geoeffnet: Array[StringName] = []
	var _kern: Kern

	func _init(kern: Kern) -> void:
		_kern = kern

	## [param blatt_bestaetigt] und [param streifen_bestaetigt] sind die Entscheidungen des Spielers.
	## Liefert die Auftrags-ID oder -2, wenn der Spieler abbrach.
	func neue_welt_waehlen(blatt_bestaetigt: bool, streifen_bestaetigt: bool, gruendung: Gruendung) -> int:
		geoeffnet.append(&"gruendungsblatt")
		if not blatt_bestaetigt:
			return -2
		geoeffnet.append(&"bestaetigungsstreifen")
		if not streifen_bestaetigt:
			return -2
		return _kern.welt_gruenden(gruendung)


## Fachabschnitt-Sicht auf ein Fachsystem für die Lade-Pipeline; die Migration ist die Identität.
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


## Port zwischen Kern und Spielstand. Die Versionen der Abschnitte stammen aus den Modulen des Kerns.
class BrueckenPort extends SpeicherPort:
	var ergebnis: LadeErgebnis = null
	var gruendung: SpielstandGruendung = null
	var spielstand: Spielstand = null
	var versionen: Dictionary = {}
	var welt_anlegen_aufrufe: int = 0

	func laden_starten(_regeln: Regeldaten) -> void:
		geladen.emit(ergebnis)

	func platz_schreiben(_abschnitte: Dictionary, _kopf: PlatzKopf) -> int:
		return 0

	func journal_anhaengen(_log_index: int, _kommando: Kommando) -> int:
		return 0

	func journal_kuerzen(_log_ende: int) -> int:
		return 0

	func klein_schreiben(_schluessel: StringName, _wert: int) -> int:
		return 0

	func schreibt() -> bool:
		return true

	func generation() -> int:
		return 1

	func welt_anlegen(abschnitte: Dictionary, kopf: PlatzKopf) -> int:
		welt_anlegen_aufrufe += 1
		var platz: Dictionary = {}
		for schluessel: Variant in abschnitte.keys():
			platz[schluessel] = PlatzFormat.Abschnitt.new(versionen[String(schluessel)], abschnitte[schluessel])
		kopf.schema_version = 1
		return gruendung.welt_anlegen(platz, kopf)

	func _antwort(auftrag_id: int, antwort: StringName) -> void:
		if antwort == &"ok":
			spielstand.welt_bestaetigt()
		welt_angelegt.emit(auftrag_id, antwort)


var _sz: SzFabrik.SzAufbau
var _kern: Kern
var _port: BrueckenPort
var _adapter: FakeAdapter
var _spielstand: Spielstand
var _oberflaeche: GruendungOberflaecheStub
var _antworten: Array[StringName] = []


func before_test() -> void:
	_sz = SzFabrik.sz_bauen()
	_adapter = FakeAdapter.new()
	_spielstand = Spielstand.new()
	_antworten = []
	_port = BrueckenPort.new()
	_port.spielstand = _spielstand
	_kern = Kern.new(_sz.uhr, _sz.scheibe, _port, _sz.regeln, null, KernEinstellungen.new())
	var klasse_b: Dictionary = SzFabrik.klasse_b_lesen(SzFabrik.KERN_REGELN)
	_kern.rueckstand_max_setzen(klasse_b[&"live_rueckstand_max_s"] as int)
	_kern.ereignisse_je_sekunde_setzen(7000)
	var vorgaben: Dictionary = {_sz.termine.schluessel(): _sz.termine, _sz.ki.schluessel(): _sz.ki,
			SCHLUESSEL_KOMMANDOS: TestSystemKommandos.new(SCHLUESSEL_KOMMANDOS)}
	for system: Fachsystem in TestsystemeFabrik.testsysteme_alle(vorgaben):
		_kern.modul_registrieren(system)
	assert_bool(_kern.starten()).is_true()
	for modul: Fachsystem in _kern.module_in_ordnung():
		_port.versionen[String(modul.schluessel())] = modul.version()
	_port.versionen[String(KernAbschnitt.SCHLUESSEL)] = KernAbschnitt.VERSION
	_oberflaeche = GruendungOberflaecheStub.new(_kern)


func _gruendung_bauen(a: int = SicherungRegeln.UNGUELTIG, b: int = SicherungRegeln.UNGUELTIG) -> void:
	_port.gruendung = SpielstandGruendung.new(_spielstand, _adapter, _sz.uhr, FRIST_MS, a, b)
	_port.gruendung.welt_angelegt.connect(func(id: int, antwort: StringName) -> void:
		_antworten.append(antwort)
		_port._antwort(id, antwort))


func _gruendung() -> Gruendung:
	var g: Gruendung = Gruendung.new()
	g.name = "Nordsee Linie"
	g.hausfarbe = &"blau"
	g.heimathafen = 3
	g.welt_seed = 11
	return g


func _platz_bytes(name: String) -> PackedByteArray:
	return _adapter.wert_lesen(AdapterFormat.STORE_PLAETZE, name.to_utf8_buffer())


func _platz(name: String) -> LadePipeline.GelesenerPlatz:
	return LadePipeline.platz_pruefen(StringName(name), _platz_bytes(name))


## Alte Welt: Generation 1, Platz A (5), B (3) und ein Journal-Eintrag der Generation 1.
func _alte_welt() -> void:
	_adapter.beanspruchen(900, false)
	var k: PlatzFormat.Kopf = StFixture.kopf()
	k.generation = 1
	k.sicherungsnummer = 5
	_adapter.schreiben(901, AdapterFormat.STORE_PLAETZE, "A".to_utf8_buffer(),
			PlatzFormat.bauen(k, StFixture.abschnitte(false), StFixture.uhr()).bytes, 1)
	k.sicherungsnummer = 3
	_adapter.schreiben(902, AdapterFormat.STORE_PLAETZE, "B".to_utf8_buffer(),
			PlatzFormat.bauen(k, StFixture.abschnitte(false), StFixture.uhr()).bytes, 1)
	_adapter.schreiben(903, AdapterFormat.STORE_JOURNAL, AdapterFormat.journal_schluessel(7, 1),
			PackedByteArray([1, 2, 3]), 1)


func _journal_eintraege() -> int:
	var empfangen: Array = []
	var id: int = 9000
	_adapter.fertig.connect(func(i: int, _e: StringName, daten: PackedByteArray) -> void:
		if i == id:
			empfangen.append(daten))
	_adapter.lesen_alle(id, AdapterFormat.STORE_JOURNAL)
	# Der Wächter des Stores liegt in `texte`; Journal-Einträge in `schluessel`.
	return AdapterFormat.antwort_lesen(empfangen[0]).schluessel.size()


func _spielerkommando() -> PruefErgebnis:
	var kommando: Kommando = Kommando.new()
	kommando.art = TestSystemKommandos.ART_B
	kommando.besitzer = KommandoDienst.BESITZER_SPIELER
	return _kern.kommando_dienst().kommando_senden(kommando)


## Plant die Verzögerung für Beanspruchen und beide Plätze der kommenden Gründung (IDs: Gründung, Beanspruchen,
## Platz 1, Platz 2); [param modus_zweiter] gilt für den zweiten Platz.
func _plaene(modus_zweiter: FakeAdapter.Modus) -> void:
	var erste: int = _spielstand.auftraege().vorschau()
	_adapter.plan_setzen(erste + 1, FakeAdapter.Fehlerplan.neu(FakeAdapter.Modus.NORMAL, VERZOEGERUNG_MS))
	_adapter.plan_setzen(erste + 2, FakeAdapter.Fehlerplan.neu(FakeAdapter.Modus.NORMAL, VERZOEGERUNG_MS))
	_adapter.plan_setzen(erste + 3, FakeAdapter.Fehlerplan.neu(modus_zweiter, VERZOEGERUNG_MS))


## Zustand „Laden gescheitert“: beide Plätze ungültig, Kern in Laden.
func _laden_gescheitert_herstellen() -> void:
	_adapter.beanspruchen(800, false)
	_adapter.schreiben(801, AdapterFormat.STORE_PLAETZE, "A".to_utf8_buffer(), PackedByteArray([1, 2, 3]), 1)
	_adapter.schreiben(802, AdapterFormat.STORE_PLAETZE, "B".to_utf8_buffer(), PackedByteArray([4, 5, 6]), 1)
	var pipeline: LadePipeline = _spielstand.lade_pipeline_bauen(_adapter, RegeldatenPruefer.new())
	pipeline.starten()
	var e: LadePipeline.Ergebnis = pipeline.ergebnis()
	assert_int(e.status).is_equal(LadePipeline.Status.BESCHAEDIGT)
	_spielstand.laden_auswerten(e)
	_port.ergebnis = _spielstand.lade_ergebnis_bauen(e)
	_kern.laden_starten(func() -> LadeStand: return _spielstand.lade_stand_bauen(e))
	assert_str(_kern.laden().ergebnis().code).is_equal(&"L6")
	assert_bool(_spielstand.schreiben_gesperrt()).is_true()


# AC-14: Abbruch im Blatt oder im Streifen lässt beide Plätze bytegleich
func test_ac14_abbruch_in_blatt_oder_streifen_laesst_plaetze_bytegleich_und_gruendet_nicht() -> void:
	# Arrange
	_alte_welt()
	_gruendung_bauen(5, 3)
	var a_vorher: PackedByteArray = _platz_bytes("A")
	var b_vorher: PackedByteArray = _platz_bytes("B")
	var schreibvorgaenge: int = _adapter.schreibvorgaenge()

	# Act: Abbruch im Blatt, dann im Streifen
	var im_blatt: int = _oberflaeche.neue_welt_waehlen(false, false, _gruendung())
	var im_streifen: int = _oberflaeche.neue_welt_waehlen(true, false, _gruendung())

	# Assert
	assert_int(im_blatt).is_equal(-2)
	assert_int(im_streifen).is_equal(-2)
	assert_array(_oberflaeche.geoeffnet).is_equal([&"gruendungsblatt", &"gruendungsblatt", &"bestaetigungsstreifen"])
	assert_int(_port.welt_anlegen_aufrufe).is_equal(0)
	assert_array(_platz_bytes("A")).is_equal(a_vorher)
	assert_array(_platz_bytes("B")).is_equal(b_vorher)
	assert_int(_adapter.schreibvorgaenge()).is_equal(schreibvorgaenge)
	assert_bool(_kern.gruendung_ablauf() == null).is_true()


# AC-14: Bestätigung steigt die Generation, beide Plätze tragen den Startzustand, altes Journal bleibt stumm
func test_ac14_bestaetigung_steigt_generation_beide_plaetze_startzustand_altes_journal_stumm() -> void:
	# Arrange: Löschen von Journal-Einträgen findet nie statt
	_alte_welt()
	_gruendung_bauen(5, 3)

	# Act
	var id: int = _oberflaeche.neue_welt_waehlen(true, true, _gruendung())

	# Assert
	assert_int(id).is_greater(0)
	assert_array(_antworten).is_equal([&"ok"])
	assert_str(_kern.zustand()).is_equal(KernZustand.LIVE)
	var a: LadePipeline.GelesenerPlatz = _platz("A")
	var b: LadePipeline.GelesenerPlatz = _platz("B")
	assert_int(a.generation).is_equal(2)
	assert_int(b.generation).is_equal(2)
	assert_array(Array(_platz_bytes("A").slice(PlatzFormat.KOPF_BYTES))) \
			.is_equal(Array(_platz_bytes("B").slice(PlatzFormat.KOPF_BYTES)))
	var alt: Kommando = Kommando.new()
	alt.art = TestSystemKommandos.ART_B
	var eintraege: Array[JournalWiedergabe.Eintrag] = [JournalWiedergabe.Eintrag.aus_kommando(7, 1, alt)]
	assert_array(JournalWiedergabe.auswaehlen(eintraege, 0, a.journal_basis)).is_empty()
	for e: FakeAdapter.ProtokollEintrag in _adapter.protokoll():
		assert_str(e.art).is_not_equal(FakeAdapter.ART_LOESCHEN_BIS)


# AC-15: verzögerte Plätze, Spielerkommando abgelehnt, Live erst nach zwei Bestätigungen
func test_ac15_kommando_vor_beiden_plaetzen_abgelehnt_live_erst_nach_zwei_bestaetigungen() -> void:
	# Arrange
	_gruendung_bauen()
	_plaene(FakeAdapter.Modus.NORMAL)

	# Act
	var id: int = _oberflaeche.neue_welt_waehlen(true, true, _gruendung())
	var antwort: PruefErgebnis = _spielerkommando()

	# Assert: nichts bestätigt
	assert_int(id).is_greater(0)
	assert_bool(antwort.angenommen).is_false()
	assert_str(antwort.grund).is_equal(KernZustand.GRUND_NICHT_LIVE)
	assert_str(_kern.zustand()).is_not_equal(KernZustand.LIVE)

	# Act: Beanspruchen und erster Platz bestätigt
	_adapter.vorruecken(VERZOEGERUNG_MS * 2)

	# Assert: ein Platz reicht nicht
	assert_array(_antworten).is_empty()
	assert_str(_kern.zustand()).is_not_equal(KernZustand.LIVE)
	assert_bool(_spielerkommando().angenommen).is_false()

	# Act: zweiter Platz
	_adapter.vorruecken(VERZOEGERUNG_MS)

	# Assert
	assert_array(_antworten).is_equal([&"ok"])
	assert_str(_kern.zustand()).is_equal(KernZustand.LIVE)
	assert_bool(_platz("A") != null and _platz("B") != null).is_true()


# AC-15: Schreiben scheitert -> Einstieg bleibt, Journal leer
func test_ac15_scheitert_ein_platz_bleibt_einstieg_und_journal_leer() -> void:
	# Arrange
	_gruendung_bauen()
	_plaene(FakeAdapter.Modus.ONERROR)

	# Act
	_oberflaeche.neue_welt_waehlen(true, true, _gruendung())
	_adapter.vorruecken(VERZOEGERUNG_MS * 4)

	# Assert
	assert_array(_antworten).is_equal([&"gescheitert"])
	assert_str(_kern.zustand()).is_not_equal(KernZustand.LIVE)
	assert_str(_kern.kern_status().grund).is_equal(GruendungAblauf.GRUND_GESCHEITERT)
	assert_bool(_spielerkommando().angenommen).is_false()
	assert_int(_journal_eintraege()).is_equal(0)
	assert_int(_oberflaeche.neue_welt_waehlen(true, true, _gruendung())).is_equal(-1)


# AC-15: ein Platz beschädigt -> die neue Welt lädt aus dem anderen
func test_ac15_beschaedigter_platz_laedt_neue_welt_aus_dem_anderen() -> void:
	# Arrange
	_gruendung_bauen()
	_oberflaeche.neue_welt_waehlen(true, true, _gruendung())
	assert_str(_kern.zustand()).is_equal(KernZustand.LIVE)
	var b_bytes: PackedByteArray = _platz_bytes("B")
	var kaputt: PackedByteArray = _platz_bytes("A")
	kaputt[kaputt.size() - 1] = kaputt[kaputt.size() - 1] ^ 0xFF
	_adapter.schreiben(7000, AdapterFormat.STORE_PLAETZE, "A".to_utf8_buffer(), kaputt, 1)

	# Act
	var pipeline: LadePipeline = _spielstand.lade_pipeline_bauen(_adapter, RegeldatenPruefer.new())
	pipeline.starten()
	var e: LadePipeline.Ergebnis = pipeline.ergebnis()

	# Assert
	assert_int(e.status).is_equal(LadePipeline.Status.GEWAEHLT)
	assert_str(e.platz.name).is_equal(&"B")
	assert_array(_platz_bytes("B")).is_equal(b_bytes)
	assert_int(e.platz.generation).is_equal(1)


# AC-B1: aus „Laden gescheitert“ wird gegründet
func test_acb1_aus_laden_gescheitert_gruendet_der_kern_und_der_spielstand_ist_bereit() -> void:
	# Arrange
	_laden_gescheitert_herstellen()
	_gruendung_bauen()

	# Act
	var id: int = _oberflaeche.neue_welt_waehlen(true, true, _gruendung())

	# Assert
	assert_int(id).is_greater(0)
	assert_array(_antworten).is_equal([&"ok"])
	assert_str(_kern.zustand()).is_equal(KernZustand.LIVE)
	assert_bool(_spielstand.schreiben_gesperrt()).is_false()
	assert_int(_spielstand.status()).is_equal(SpeicherStatus.Wert.GESICHERT)
	assert_int(_platz("A").generation).is_equal(_platz("B").generation)
	assert_int(_platz("A").generation).is_greater(0)


# AC-B1: nur GESPERRT liefert -1
func test_acb1_gesperrter_spielstand_liefert_minus_1_ohne_schreiben() -> void:
	# Arrange
	var e: LadePipeline.Ergebnis = LadePipeline.Ergebnis.new()
	e.status = LadePipeline.Status.BEANSPRUCHEN_GESCHEITERT
	e.adapter_ergebnis = &"woanders_geoeffnet"
	_spielstand.laden_auswerten(e)
	_gruendung_bauen()
	var schreibvorgaenge: int = _adapter.schreibvorgaenge()

	# Act
	var id: int = _oberflaeche.neue_welt_waehlen(true, true, _gruendung())

	# Assert
	assert_int(id).is_equal(-1)
	assert_int(_spielstand.status()).is_equal(SpeicherStatus.Wert.GESPERRT)
	assert_int(_adapter.schreibvorgaenge()).is_equal(schreibvorgaenge)
	assert_array(_antworten).is_empty()


# Pipeline über die Plätze im Adapter, mit den Fachabschnitten der Module des Kerns.
func _stand_aus_plaetzen() -> LadeStand:
	var fach: Array[AbschnittMigration.Fachabschnitt] = []
	for modul: Fachsystem in _kern.module_in_ordnung():
		fach.append(ModulAbschnitt.new(modul))
	var pipeline: LadePipeline = _spielstand.lade_pipeline_bauen(_adapter, RegeldatenPruefer.new())
	pipeline.abschnitte_setzen(fach, {})
	pipeline.starten()
	var e: LadePipeline.Ergebnis = pipeline.ergebnis()
	assert_int(e.status).is_equal(LadePipeline.Status.GEWAEHLT)
	return _spielstand.lade_stand_bauen(e)


# Zweiter, frisch gestarteter Kern mit denselben Modulen; er lädt [param stand].
func _zweiter_kern_laedt(stand: LadeStand) -> Kern:
	var aufbau: SzFabrik.SzAufbau = SzFabrik.sz_bauen()
	var kern: Kern = Kern.new(aufbau.uhr, aufbau.scheibe, aufbau.speicher, aufbau.regeln, null, KernEinstellungen.new())
	kern.ereignisse_je_sekunde_setzen(7000)
	var vorgaben: Dictionary = {aufbau.termine.schluessel(): aufbau.termine, aufbau.ki.schluessel(): aufbau.ki,
			SCHLUESSEL_KOMMANDOS: TestSystemKommandos.new(SCHLUESSEL_KOMMANDOS)}
	for system: Fachsystem in TestsystemeFabrik.testsysteme_alle(vorgaben):
		kern.modul_registrieren(system)
	assert_bool(kern.starten()).is_true()
	aufbau.speicher.platz_schreiben({"x": [1]}, PlatzKopf.new())
	aufbau.uhr.setzen(stand.kopf.spielzeit_s)
	stand.kopf.regeldaten_version = aufbau.regeln.version()
	assert_bool(kern.laden_starten(func() -> LadeStand: return stand)).is_true()
	return kern


# 055 AC-B2: der erste Platz trägt den Abschnitt `kern`; Laden zieht denselben Zufall wie der ununterbrochene Lauf
func test_055_b2_gruenden_dann_laden_zieht_denselben_zufall_wie_der_ununterbrochene_lauf() -> void:
	# Arrange
	_gruendung_bauen()
	assert_int(_oberflaeche.neue_welt_waehlen(true, true, _gruendung())).is_greater(0)
	assert_str(_kern.zustand()).is_equal(KernZustand.LIVE)
	var fehler: Fehlerzaehler = _kern.fehler_port().zaehler()
	var stand: LadeStand = _stand_aus_plaetzen()

	# Act
	var geladen: Kern = _zweiter_kern_laedt(stand)
	var geladen_fehler: Fehlerzaehler = geladen.fehler_port().zaehler()

	# Assert: Seed und Zufall stammen aus dem Platz
	assert_int(stand.welt_seed).is_equal(11)
	assert_object(stand.zufall).is_not_null()
	assert_int(geladen.welt_seed()).is_equal(11)
	for index: int in 4:
		assert_int(geladen.zufall_zustand().ziehen(11, 1, 2, index, geladen_fehler)) \
				.is_equal(_kern.zufall_zustand().ziehen(11, 1, 2, index, fehler))
	assert_int(geladen_fehler.wert).is_equal(fehler.wert)


# 055 AC-B2: Kern._auf_laden_bereit übernimmt Seed und Zufall aus dem LadeStand
func test_055_b2_kern_laden_uebernimmt_seed_und_zufall_aus_dem_lade_stand() -> void:
	# Arrange
	var stand: LadeStand = LadeStand.new()
	for modul: Fachsystem in _kern.module_in_ordnung():
		var schreiber: AbschnittSchreiber = AbschnittSchreiber.new()
		schreiber.schluessel = modul.schluessel()
		schreiber.version = modul.version()
		modul.abschnitt_schreiben(schreiber)
		stand.abschnitte[String(modul.schluessel())] = LadeStand.Abschnitt.new(schreiber.version, schreiber.werte())
	stand.welt_seed = 77
	stand.zufall = ZufallZustand.new()
	assert_int(stand.zufall.ziehen(77, 3, 4, 5, Fehlerzaehler.new())).is_not_equal(0)

	# Act
	var geladen: Kern = _zweiter_kern_laedt(stand)

	# Assert
	assert_int(geladen.welt_seed()).is_equal(77)
	assert_int(geladen.zufall_zustand().letzter_index(3, 4)).is_equal(5)


# 055 AC-B2: Spielstand._kern_uebernehmen füllt Seed und Zufall aus dem Abschnitt `kern` des Platzes
func test_055_b2_lade_stand_bauen_fuellt_seed_und_zufall_aus_dem_platz() -> void:
	# Arrange: gegründete Welt, danach Ziehungen, dann ein Platz aus dem Stand des Kerns
	_gruendung_bauen()
	assert_int(_oberflaeche.neue_welt_waehlen(true, true, _gruendung())).is_greater(0)
	var fehler: Fehlerzaehler = _kern.fehler_port().zaehler()
	for index: int in 4:
		_kern.zufall_zustand().ziehen(11, 1, 2, index, fehler)
	var abschnitte: Dictionary = {}
	for schreiber: AbschnittSchreiber in _kern.abschnitte_schreiben(true):
		abschnitte[String(schreiber.schluessel)] = PlatzFormat.Abschnitt.new(schreiber.version, schreiber.werte())
	var kopf: PlatzFormat.Kopf = PlatzFormat.Kopf.new()
	kopf.schema_version = 1
	kopf.regeldaten_version = _sz.regeln.version()
	kopf.generation = 9
	kopf.sicherungsnummer = 9
	_adapter.schreiben(8000, AdapterFormat.STORE_PLAETZE, "A".to_utf8_buffer(),
			PlatzFormat.bauen(kopf, abschnitte, _sz.uhr).bytes, 1)
	_adapter.schreiben(8001, AdapterFormat.STORE_PLAETZE, "B".to_utf8_buffer(),
			PlatzFormat.bauen(kopf, abschnitte, _sz.uhr).bytes, 1)

	# Act
	var stand: LadeStand = _stand_aus_plaetzen()

	# Assert
	assert_int(stand.welt_seed).is_equal(11)
	assert_object(stand.zufall).is_not_null()
	assert_int(stand.zufall.letzter_index(1, 2)).is_equal(3)
