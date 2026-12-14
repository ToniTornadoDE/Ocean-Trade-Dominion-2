## Story 033: Journal vor Wirkung, Log und Wiedergabe mit dem echten Kern (Spielstand AC-26, AC-21, AC-B1, K1).
## Kern, [PlatzSchreiber], [Journal] und [FakeAdapter] laufen über einen Test-Port; der Platz kommt über die
## echte [LadePipeline] zurück, das Journal über [JournalLeser].
extends GdUnitTestSuite

const SCHLUESSEL_KOMMANDOS: StringName = &"wirtschaft"
const ART: StringName = TestSystemKommandos.ART_B
const FRIST_MS: int = 5000
const PLATZ_NAMEN: Array[String] = ["A", "B"]


## Port auf [PlatzSchreiber] und [Journal]; merkt die Kürz-Aufrufe des Kerns.
class JournalPort extends SpeicherPort:
	var schreiber: PlatzSchreiber
	var journal: Journal
	var versionen: Dictionary = {}
	var gekuerzt: Array[int] = []
	var lade_ergebnis: LadeErgebnis = null

	func laden_starten(_regeln: Regeldaten) -> void:
		geladen.emit(lade_ergebnis)

	func platz_schreiben(abschnitte: Dictionary, kopf: PlatzKopf) -> int:
		var platz: Dictionary = {}
		for schluessel: Variant in abschnitte.keys():
			platz[schluessel] = PlatzFormat.Abschnitt.new(versionen.get(String(schluessel), 1), abschnitte[schluessel])
		return schreiber.schreiben(platz, kopf)

	func journal_anhaengen(log_index: int, kommando: Kommando) -> int:
		return journal.anhaengen(log_index, kommando)

	func journal_kuerzen(log_ende: int) -> int:
		gekuerzt.append(log_ende)
		return 0

	func klein_schreiben(_schluessel: StringName, _wert: int) -> int:
		return 0

	func schreibt() -> bool:
		return schreiber.schreibt()

	func generation() -> int:
		return 1

	func welt_anlegen(_abschnitte: Dictionary, _kopf: PlatzKopf) -> int:
		return 7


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


## Ein Lauf: Uhr, Kern, Speicher und Port.
class Lauf:
	extends RefCounted
	var sz: SzFabrik.SzAufbau
	var kern: Kern
	var adapter: FakeAdapter
	var spielstand: Spielstand
	var port: JournalPort
	var kommandos: Array[Kommando] = []


func _lauf_bauen() -> Lauf:
	var l: Lauf = Lauf.new()
	l.sz = SzFabrik.sz_bauen()
	l.adapter = FakeAdapter.new()
	l.spielstand = Spielstand.new()
	l.port = JournalPort.new()
	l.kern = Kern.new(l.sz.uhr, l.sz.scheibe, l.port, l.sz.regeln, null, KernEinstellungen.new())
	var daten: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(
			SzFabrik.FIXTURE_ORDNER + SzFabrik.KERN_REGELN)) as Dictionary
	assert_bool(l.kern.klasse_b_uebernehmen(daten["klasse_b"] as Dictionary)).is_true()
	l.kern.ereignisse_je_sekunde_setzen(7000)
	var vorgaben: Dictionary = {SCHLUESSEL_KOMMANDOS: TestSystemKommandos.new(SCHLUESSEL_KOMMANDOS)}
	for system: Fachsystem in TestsystemeFabrik.testsysteme_alle(vorgaben):
		l.kern.modul_registrieren(system)
	assert_bool(l.kern.starten()).is_true()
	l.port.schreiber = l.spielstand.platz_schreiber_bauen(l.adapter, l.sz.uhr, FRIST_MS, 1,
			SicherungRegeln.UNGUELTIG, SicherungRegeln.UNGUELTIG)
	l.port.journal = l.spielstand.journal_bauen(l.adapter, 1, SicherungRegeln.UNGUELTIG, SicherungRegeln.UNGUELTIG)
	l.port.schreiber.geschrieben.connect(func(id: int, e: StringName) -> void: l.port.geschrieben.emit(id, e))
	l.port.journal.angehaengt.connect(func(id: int, _i: int, e: StringName) -> void: l.port.geschrieben.emit(id, e))
	for schreiber: AbschnittSchreiber in l.kern.abschnitte_schreiben():
		l.port.versionen[String(schreiber.schluessel)] = schreiber.version
	return l


func _live(l: Lauf) -> void:
	l.kern.stand_uebernehmen(l.sz.uhr.jetzt_s())
	l.kern.zeit_pruefen()
	assert_str(String(l.kern.zustand())).is_equal("live")


func _senden(l: Lauf) -> void:
	var k: Kommando = Kommando.new()
	k.art = ART
	k.besitzer = KommandoDienst.BESITZER_SPIELER
	var e: PruefErgebnis = l.kern.kommando_dienst().kommando_senden(k)
	assert_bool(e.angenommen).is_true()
	k.zeitstempel = l.kern.spielzeit_s()
	l.kommandos.append(KommandoLog.kopiere_kommando(k))


func _vorruecken(l: Lauf, sekunden: int) -> void:
	l.sz.uhr.vorwaerts(sekunden)
	l.kern.zeit_pruefen()
	l.kern.auf_zielzeit_vorruecken()


func _summe(kern: Kern) -> String:
	var e: Pruefsumme.Ergebnis = Pruefsumme.ueber_abschnitte(kern.abschnitte_schreiben())
	assert_bool(e.ok).is_true()
	return e.als_text()


func _platz_kopf(l: Lauf) -> PlatzKopf:
	var kopf: PlatzKopf = PlatzKopf.new()
	kopf.spielzeit_s = l.kern.spielzeit_s()
	kopf.regeldaten_version = l.sz.regeln.version()
	return kopf


func _platz_schreiben(l: Lauf) -> int:
	var abschnitte: Dictionary = {}
	for schreiber: AbschnittSchreiber in l.kern.abschnitte_schreiben():
		abschnitte[String(schreiber.schluessel)] = schreiber.werte()
	return l.port.platz_schreiben(abschnitte, _platz_kopf(l))


func _journal_werte(l: Lauf) -> Array[PackedByteArray]:
	var empfangen: Array = []
	var id: int = 90000
	l.adapter.fertig.connect(func(i: int, _e: StringName, daten: PackedByteArray) -> void:
		if i == id:
			empfangen.append(daten))
	l.adapter.lesen_alle(id, AdapterFormat.STORE_JOURNAL)
	return AdapterFormat.antwort_lesen(empfangen[0] as PackedByteArray).werte


func _pipeline(l: Lauf) -> LadePipeline.Ergebnis:
	var fach: Array[AbschnittMigration.Fachabschnitt] = []
	for modul: Fachsystem in l.kern.module_in_ordnung():
		fach.append(ModulAbschnitt.new(modul))
	var pipeline: LadePipeline = l.spielstand.lade_pipeline_bauen(l.adapter, RegeldatenPruefer.new())
	pipeline.abschnitte_setzen(fach, {})
	pipeline.starten()
	return pipeline.ergebnis()


## Lädt den Platz und das Journal von [param quelle] in einen neuen Lauf; [param log_ende] Kommandos stehen im Log.
func _neu_laden(quelle: Lauf, log_ende: int) -> Lauf:
	var e: LadePipeline.Ergebnis = _pipeline(quelle)
	assert_int(e.status).is_equal(LadePipeline.Status.GEWAEHLT)
	var stand: LadeStand = quelle.spielstand.lade_stand_bauen(e)
	for i: int in log_ende:
		stand.log.append(KommandoLog.kopiere_kommando(quelle.kommandos[i]))
	stand.log_ende = log_ende
	stand.eintraege = JournalLeser.eintraege_lesen(_journal_werte(quelle))
	var neu: Lauf = _lauf_bauen()
	neu.sz.uhr.setzen(stand.kopf.spielzeit_s)
	neu.port.lade_ergebnis = quelle.spielstand.lade_ergebnis_bauen(e)
	assert_bool(neu.kern.laden_starten(func() -> LadeStand: return stand)).is_true()
	return neu


func _ablauf_bis_platz(l: Lauf) -> void:
	_live(l)
	_senden(l)
	_senden(l)
	_vorruecken(l, 20)


# AC-26
func test_ac26_platz_mit_log_plus_journal_gleicht_dem_ununterbrochenen_lauf() -> void:
	var b: Lauf = _lauf_bauen()
	_ablauf_bis_platz(b)
	_senden(b)
	_vorruecken(b, 20)
	var a: Lauf = _lauf_bauen()
	_ablauf_bis_platz(a)
	assert_int(_platz_schreiben(a)).is_greater(0)
	_senden(a)
	assert_int(_journal_werte(a).size()).is_equal(3)

	var c: Lauf = _neu_laden(a, 2)
	_vorruecken(c, 20)

	assert_str(_summe(c.kern)).is_equal(_summe(b.kern))
	assert_int(c.kern.spielzeit_s()).is_equal(b.kern.spielzeit_s())
	assert_str(String(c.kern.zustand())).is_equal("live")


# AC-26: log_voll beginnt bei 0; das Log des Platzes hat genau log_ende Kommandos und lädt
func test_ac26_log_voll_beginnt_bei_null_und_laedt_wie_der_ununterbrochene_lauf() -> void:
	var b: Lauf = _lauf_bauen()
	_ablauf_bis_platz(b)
	_senden(b)
	_vorruecken(b, 20)
	var a: Lauf = _lauf_bauen()
	_ablauf_bis_platz(a)
	assert_int(_platz_schreiben(a)).is_greater(0)
	var platz_log: Array = a.kommandos.duplicate()
	_senden(a)
	var beginn: int = Journal.log_beginn(true, 2, [2] as Array[int], [] as Array[int])

	var im_platz: Array = Journal.log_ab(platz_log, beginn)
	var c: Lauf = _neu_laden(a, im_platz.size())
	_vorruecken(c, 20)

	assert_int(beginn).is_equal(0)
	assert_int(im_platz.size()).is_equal(2)
	assert_str(_summe(c.kern)).is_equal(_summe(b.kern))


# AC-21
func test_ac21_haengender_platz_blockiert_das_journal_nicht_und_endet_mit_bestaetigung() -> void:
	var l: Lauf = _lauf_bauen()
	_live(l)
	l.spielstand.sichtbare_zeit_setzen(0)
	var id: int = l.port.schreiber.naechste_auftrag_id()
	l.adapter.plan_setzen(id, FakeAdapter.Fehlerplan.neu(FakeAdapter.Modus.SCHWEIGEN))
	assert_int(_platz_schreiben(l)).is_equal(id)
	assert_int(_platz_schreiben(l)).is_equal(-1)

	l.spielstand.sichtbare_zeit_setzen(FRIST_MS)
	var vorher: int = l.kern.spielzeit_s()
	_vorruecken(l, 10)
	_senden(l)

	assert_bool(l.port.schreiber.nicht_gesichert()).is_true()
	assert_int(l.kern.spielzeit_s()).is_greater(vorher)
	assert_int(_schreiben_auf(l, AdapterFormat.STORE_PLAETZE)).is_equal(1)
	assert_int(_journal_werte(l).size()).is_equal(1)
	assert_bool(l.adapter.schweigen_beenden(id, true)).is_true()
	assert_bool(l.port.schreiber.nicht_gesichert()).is_false()
	assert_int(_pipeline(l).status).is_equal(LadePipeline.Status.GEWAEHLT)


# AC-21: onabort, der nächste Versuch geht auf denselben Platz
func test_ac21_onabort_naechster_versuch_geht_auf_denselben_platz() -> void:
	var l: Lauf = _lauf_bauen()
	_live(l)
	var id: int = l.port.schreiber.naechste_auftrag_id()
	l.adapter.plan_setzen(id, FakeAdapter.Fehlerplan.neu(FakeAdapter.Modus.SCHWEIGEN))
	_platz_schreiben(l)
	assert_bool(l.adapter.schweigen_beenden(id, false)).is_true()
	assert_bool(l.port.schreiber.nicht_gesichert()).is_true()

	assert_int(_platz_schreiben(l)).is_greater(0)

	assert_bool(l.adapter.hat_schluessel(AdapterFormat.STORE_PLAETZE, PLATZ_NAMEN[0].to_utf8_buffer())).is_true()
	assert_bool(l.adapter.hat_schluessel(AdapterFormat.STORE_PLAETZE, PLATZ_NAMEN[1].to_utf8_buffer())).is_false()
	assert_bool(l.port.schreiber.nicht_gesichert()).is_false()


func _schreiben_auf(l: Lauf, store: StringName) -> int:
	var n: int = 0
	for e: FakeAdapter.ProtokollEintrag in l.adapter.protokoll():
		if e.art == FakeAdapter.ART_SCHREIBEN and e.store == store:
			n += 1
	return n


# AC-B1
func test_acb1_verstecken_zaehlt_enthaltene_eintraege_fuer_regel_9() -> void:
	var a: Lauf = _lauf_bauen()
	_ablauf_bis_platz(a)
	assert_int(_platz_schreiben(a)).is_greater(0)
	_senden(a)
	var c: Lauf = _neu_laden(a, 2)
	assert_str(String(c.kern.zustand())).is_equal("live")
	var sicht: FakeSichtbarkeit = FakeSichtbarkeit.new(c.kern.sichtbarkeit_setzen)

	sicht.versteckt_melden()
	assert_int(c.kern.t_platz_ok_s()).is_equal(c.sz.uhr.jetzt_s())
	sicht.sichtbar_melden()
	sicht.versteckt_melden()

	assert_array(c.port.gekuerzt).is_equal([3])
	assert_int(c.kern.laden().gekuerzt_bis()).is_equal(3)
	assert_bool(c.kern.laden().nicht_gesichert()).is_false()
	var stand_eintraege: Array[JournalWiedergabe.Eintrag] = JournalLeser.eintraege_lesen(_journal_werte(a))
	assert_int(JournalWiedergabe.auswaehlen(stand_eintraege, 3, 1).size()).is_equal(0)


# K1
func test_k1_journal_traegt_die_kommandoart_als_text_und_nummer_gilt_nicht() -> void:
	var l: Lauf = _lauf_bauen()
	_live(l)
	_senden(l)
	var werte: Array[PackedByteArray] = _journal_werte(l)
	var gelesen: Journal.Eintrag = Journal.eintrag_lesen(werte[0])

	assert_bool(gelesen.ok).is_true()
	var baum: Dictionary = gelesen.kommando as Dictionary
	assert_int(typeof(baum["art"])).is_equal(TYPE_STRING)
	assert_str(baum["art"] as String).is_equal(String(ART))
	var eintraege: Array[JournalWiedergabe.Eintrag] = JournalLeser.eintraege_lesen(werte)
	assert_object(JournalWiedergabe.kommando_lesen(eintraege[0].baum)).is_not_null()
	var umnummeriert: Dictionary = baum.duplicate(true)
	umnummeriert["art"] = 17
	assert_object(JournalWiedergabe.kommando_lesen(umnummeriert)).is_null()
