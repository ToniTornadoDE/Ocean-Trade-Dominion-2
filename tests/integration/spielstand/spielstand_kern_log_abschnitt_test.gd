## Story 046: Abschnitt `log` am Kern und Regel 9 für Live-Kommandos (Spielstand AC-26, AC-B2, AC-B3, K1).
## Echter Kern, [PlatzSchreiber], [Journal], [LadePipeline] und [FakeAdapter] über einen Test-Port.
extends GdUnitTestSuite

const SCHLUESSEL_KOMMANDOS: StringName = &"wirtschaft"
const ART: StringName = TestSystemKommandos.ART_B
const FRIST_MS: int = 5000
## journal_frist_ms der Fixture kern_regeln.json.
const JOURNAL_FRIST_MS: int = 2000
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
	# Der Build schreibt den Abschnitt `log` in Version 2 (Story 055 AC-B9).
	l.port.versionen[String(Kern.LOG_SCHLUESSEL)] = Kern.LOG_VERSION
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


## Der Platz des Laufs als gewählter Stand (ohne manuelles Setzen von `log`).
func _stand_aus_platz(l: Lauf) -> LadeStand:
	var e: LadePipeline.Ergebnis = _pipeline(l)
	assert_int(e.status).is_equal(LadePipeline.Status.GEWAEHLT)
	return l.spielstand.lade_stand_bauen(e)


## Ein Kern, der den Stand [param stand] lädt; der Test-Port meldet L1 aus [param quelle].
func _laden_aus(quelle: Lauf, stand: LadeStand) -> Lauf:
	var e: LadePipeline.Ergebnis = _pipeline(quelle)
	var neu: Lauf = _lauf_bauen()
	neu.sz.uhr.setzen(stand.kopf.spielzeit_s)
	neu.port.lade_ergebnis = quelle.spielstand.lade_ergebnis_bauen(e)
	neu.kern.laden_starten(func() -> LadeStand: return stand)
	return neu


## Ein geladener Kern mit zwei Kommandos im Log, der einen Platz mit Abschnitt `log` sichert.
## [param beginn] größer 0 kürzt das Log des geladenen Stands vorn.
func _gesicherter_lauf(beginn: int) -> Lauf:
	var a: Lauf = _lauf_bauen()
	_ablauf_bis_platz(a)
	assert_int(_platz_schreiben(a)).is_greater(0)
	var e: LadePipeline.Ergebnis = _pipeline(a)
	var stand: LadeStand = a.spielstand.lade_stand_bauen(e)
	for i: int in range(beginn, 2):
		stand.log.append(KommandoLog.kopiere_kommando(a.kommandos[i]))
	stand.log_beginn = beginn
	stand.log_ende = 2
	var c: Lauf = _laden_aus(a, stand)
	assert_str(c.kern.lade_grund()).is_equal(&"")
	c.kern.log_voll = true
	c.kern.sichtbarkeit_setzen(false)
	return c


# AC-1: Rundlauf Schreiben und Lesen, log.size() gleich log_ende - log_beginn
func test_ac1_log_abschnitt_rundlauf_voll() -> void:
	var c: Lauf = _gesicherter_lauf(0)

	var stand: LadeStand = _stand_aus_platz(c)

	assert_int(stand.log_beginn).is_equal(0)
	assert_int(stand.log_ende).is_equal(2)
	assert_int(stand.log.size()).is_equal(stand.log_ende - stand.log_beginn)
	assert_str(String(stand.log[0].art)).is_equal(String(ART))
	assert_int(stand.log[0].besitzer).is_equal(KommandoDienst.BESITZER_SPIELER)
	var d: Lauf = _laden_aus(c, stand)
	assert_str(d.kern.lade_grund()).is_equal(&"")
	assert_str(String(d.kern.zustand())).is_not_equal("laden")


# Ein verworfenes Kommando im Log (simulationskern/054 AC-B14) hält den Platz nicht auf: Die Zeile trägt die Marke als
# Ganzzahl 1, weil der Wertbaum keinen Wahrheitswert kennt. Der neue Platz entsteht, und die Marke kommt beim Laden zurück.
func test_verworfenes_kommando_im_log_wird_gesichert_und_geladen() -> void:
	var a: Lauf = _lauf_bauen()
	_ablauf_bis_platz(a)
	assert_int(_platz_schreiben(a)).is_greater(0)
	var stand: LadeStand = a.spielstand.lade_stand_bauen(_pipeline(a))
	for i: int in range(0, 2):
		stand.log.append(KommandoLog.kopiere_kommando(a.kommandos[i]))
	stand.log[0].verworfen = true
	stand.log_beginn = 0
	stand.log_ende = 2
	var c: Lauf = _laden_aus(a, stand)
	assert_str(c.kern.lade_grund()).is_equal(&"")
	assert_that(KommandoLog.zeile_von(stand.log[0], 0)["verworfen"]).is_equal(1)
	c.kern.log_voll = true
	c.kern.sichtbarkeit_setzen(false)

	var geladen: LadeStand = _stand_aus_platz(c)

	assert_int(geladen.log_ende).is_equal(2)
	assert_int(geladen.log.size()).is_equal(2)
	assert_bool(geladen.log[0].verworfen).is_true()
	assert_bool(geladen.log[1].verworfen).is_false()


# AC-1: gekürztes Log (log_beginn > 0) lädt; eine falsche Länge lehnt der Kern ab
func test_ac1_gekuerztes_log_laedt_und_falsche_laenge_wird_abgelehnt() -> void:
	var c: Lauf = _gesicherter_lauf(1)

	var stand: LadeStand = _stand_aus_platz(c)

	assert_int(stand.log_beginn).is_equal(1)
	assert_int(stand.log_ende).is_equal(2)
	assert_int(stand.log.size()).is_equal(stand.log_ende - stand.log_beginn)
	assert_str(_laden_aus(c, stand).kern.lade_grund()).is_equal(&"")
	var zu_lang: LadeStand = _stand_aus_platz(c)
	zu_lang.log.append(KommandoLog.kopiere_kommando(zu_lang.log[0]))
	assert_str(_laden_aus(c, zu_lang).kern.lade_grund()).is_equal(&"log_ende_unstimmig")
	var zu_kurz: LadeStand = _stand_aus_platz(c)
	zu_kurz.log.clear()
	assert_str(_laden_aus(c, zu_kurz).kern.lade_grund()).is_equal(&"log_ende_unstimmig")


# AC-1: ein unlesbarer Eintrag lässt den Stand nicht halb laden
func test_ac1_unlesbarer_logeintrag_lehnt_der_kern_ab() -> void:
	var c: Lauf = _gesicherter_lauf(0)
	var stand: LadeStand = _stand_aus_platz(c)
	var e: LadePipeline.Ergebnis = _pipeline(c)
	var baum: Array = (e.migration.abschnitte[Kern.LOG_SCHLUESSEL] as Array).duplicate(true)
	(baum[1] as Dictionary)["art"] = 17
	var kaputt: LadeStand = LadeStand.new()
	LogAbschnittLeser.uebernehmen(baum, kaputt)

	assert_int(kaputt.log_ende - kaputt.log_beginn).is_equal(2)
	assert_int(kaputt.log.size()).is_equal(0)
	stand.log = kaputt.log
	assert_str(_laden_aus(c, stand).kern.lade_grund()).is_equal(&"log_ende_unstimmig")


# AC-2 (berichtigt durch Story 051): Der in Live gesicherte Platz enthält die Live-Kommandos, log_ende zählt sie mit
func test_ac2_live_kommandos_im_platz_zaehlen_fuer_regel_9() -> void:
	var c: Lauf = _gesicherter_lauf(0)
	var d: Lauf = _laden_aus(c, _stand_aus_platz(c))
	d.kern.log_voll = true
	_senden(d)
	_senden(d)
	d.kern.sichtbarkeit_setzen(true)
	d.kern.sichtbarkeit_setzen(false)

	var stand: LadeStand = _stand_aus_platz(d)

	assert_int(stand.log_ende).is_equal(4)
	assert_int(stand.log.size()).is_equal(4)


# AC-3 / K1: der gespeicherte Wertbaum trägt die Kommandoart als Text
func test_ac3_gespeicherter_wertbaum_traegt_die_kommandoart_als_text() -> void:
	var c: Lauf = _gesicherter_lauf(0)

	var e: LadePipeline.Ergebnis = _pipeline(c)
	var baum: Array = e.migration.abschnitte[Kern.LOG_SCHLUESSEL] as Array

	assert_int(baum.size()).is_equal(2)
	for eintrag: Variant in baum:
		var art: Variant = (eintrag as Dictionary)["art"]
		assert_int(typeof(art)).is_equal(TYPE_STRING)
		assert_str(art as String).is_equal(String(ART))


# AC-4: die Journal-Frist des Kerns lässt das wartende Ersetzen beginnen
func test_ac4_frist_ablauf_ueber_den_kern_startet_das_ersetzen() -> void:
	var quelle: Lauf = _quelle_fuer_ersetzen()
	var ziel: Lauf = _lauf_bauen()
	_live(ziel)
	ziel.spielstand.sichtbare_zeit_setzen(0)
	ziel.kern.sichtbare_zeit_setzen(0)
	var pruefung: ImportPruefung = _import_pruefen(quelle, ziel)
	assert_bool(pruefung.ersetzen_erlaubt()).is_true()
	var ersetzen: SpielstandErsetzen = SpielstandErsetzen.new(ziel.spielstand, ziel.adapter)
	ziel.kern.journal_frist_abgelaufen.connect(ersetzen.frist_abgelaufen)
	var id: int = ziel.port.schreiber.naechste_auftrag_id()
	ziel.adapter.plan_setzen(id, FakeAdapter.Fehlerplan.neu(FakeAdapter.Modus.SCHWEIGEN))
	var k: Kommando = Kommando.new()
	k.art = ART
	k.besitzer = KommandoDienst.BESITZER_SPIELER
	var antwort: PruefErgebnis = ziel.kern.kommando_dienst().kommando_senden(k)
	assert_bool(antwort.offen).is_true()
	assert_bool(ziel.spielstand.journal().eintrag_offen()).is_true()
	assert_int(ersetzen.ersetzen(pruefung)).is_greater(0)
	assert_bool(ziel.spielstand.journal().gesperrt).is_false()

	ziel.kern.sichtbare_zeit_setzen(JOURNAL_FRIST_MS / 2)
	assert_bool(ziel.spielstand.journal().gesperrt).is_false()
	ziel.kern.sichtbare_zeit_setzen(JOURNAL_FRIST_MS + 1)

	# Das Ersetzen begann: Es sperrt das Journal (`ersetzen_sperren`).
	assert_str(String(ziel.kern.zustand())).is_equal("pausiert")
	assert_bool(ziel.spielstand.journal().gesperrt).is_true()


func _quelle_fuer_ersetzen() -> Lauf:
	var a: Lauf = _lauf_bauen()
	_ablauf_bis_platz(a)
	assert_int(_platz_schreiben(a)).is_greater(0)
	_senden(a)
	return a


func _import_pruefen(quelle: Lauf, ziel: Lauf) -> ImportPruefung:
	var export: SpielstandExport = SpielstandExport.new()
	export.platz_merken(&"A", quelle.adapter.wert_lesen(AdapterFormat.STORE_PLAETZE, "A".to_utf8_buffer()), 2)
	var werte: Array[PackedByteArray] = _journal_werte(quelle)
	for i: int in werte.size():
		var e: Journal.Eintrag = Journal.eintrag_lesen(werte[i])
		export.eintrag_merken(e.log_index, e.generation, werte[i])
	var fach: Array[AbschnittMigration.Fachabschnitt] = []
	for modul: Fachsystem in ziel.kern.module_in_ordnung():
		fach.append(ModulAbschnitt.new(modul))
	return SpielstandExport.new().importieren_pruefen(export.exportieren(), fach, {})


## Port, der Platzaufträge mit fortlaufender ID annimmt; die Antworten schickt der Test über `geschrieben`.
class AntwortPort extends SpeicherPort:
	var naechste: int = 1

	func laden_starten(_regeln: Regeldaten) -> void:
		pass

	func platz_schreiben(_abschnitte: Dictionary, _kopf: PlatzKopf) -> int:
		naechste += 1
		return naechste - 1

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

	func welt_anlegen(_abschnitte: Dictionary, _kopf: PlatzKopf) -> int:
		return 0


# AC-5: ein gescheiterter Platz bleibt „nicht gesichert“; eine fremde Antwort ok (Journal, zuletzt_aktiv) ändert nichts
func test_ac5_fremde_antwort_ok_nach_gescheitertem_platz_meldet_keinen_platz_ok() -> void:
	var port: AntwortPort = AntwortPort.new()
	var laden: Laden = Laden.new(port)
	var beantwortet: Array[bool] = []
	laden.platz_beantwortet.connect(func(ok: bool) -> void: beantwortet.append(ok))
	laden.platz_sichern({}, PlatzKopf.new(), 2)
	var platz_id: int = port.naechste - 1

	port.geschrieben.emit(platz_id, &"gescheitert")
	port.geschrieben.emit(platz_id + 100, &"ok")
	port.geschrieben.emit(platz_id + 101, &"ok")

	assert_array(beantwortet).is_equal([false])
	assert_bool(laden.nicht_gesichert()).is_true()
	assert_int(laden.gekuerzt_bis()).is_equal(0)


# AC-5 (Kern): nach einem gescheiterten Platz bleibt t_platz_ok_s stehen
func test_ac5_kern_t_platz_ok_bleibt_nach_gescheitertem_platz() -> void:
	var c: Lauf = _gesicherter_lauf(0)
	var d: Lauf = _laden_aus(c, _stand_aus_platz(c))
	var vorher: int = d.kern.t_platz_ok_s()
	d.sz.uhr.vorwaerts(30)
	d.kern.zeit_pruefen()
	var id: int = d.port.schreiber.naechste_auftrag_id()
	d.adapter.plan_setzen(id, FakeAdapter.Fehlerplan.neu(FakeAdapter.Modus.ONERROR))

	d.kern.sichtbarkeit_setzen(false)

	assert_bool(d.kern.laden().nicht_gesichert()).is_true()
	assert_int(d.kern.t_platz_ok_s()).is_equal(vorher)


# AC-6: Platz mit Zustandsabschnitten, aber ohne `kern`, ergibt L5
func test_ac6_platz_ohne_kern_abschnitt_ergibt_l5_und_mit_kern_l1() -> void:
	var l: Lauf = _lauf_bauen()
	_live(l)
	var mit: Dictionary = {}
	var ohne: Dictionary = {}
	for schreiber: AbschnittSchreiber in l.kern.abschnitte_schreiben():
		var abschnitt: PlatzFormat.Abschnitt = PlatzFormat.Abschnitt.new(schreiber.version, schreiber.werte())
		mit[String(schreiber.schluessel)] = abschnitt
		if schreiber.schluessel != KernAbschnitt.SCHLUESSEL:
			ohne[String(schreiber.schluessel)] = abschnitt
	assert_bool(mit.has(String(KernAbschnitt.SCHLUESSEL))).is_true()
	assert_int(ohne.size()).is_greater(0)
	var kopf: PlatzFormat.Kopf = PlatzFormat.Kopf.new()
	kopf.schema_version = 1
	kopf.regeldaten_version = l.sz.regeln.version()
	kopf.generation = 1
	kopf.sicherungsnummer = 1

	_ablegen(l, "A", PlatzFormat.bauen(kopf, ohne, l.sz.uhr).bytes)
	var ergebnis: LadePipeline.Ergebnis = _pipeline(l)

	assert_int(ergebnis.status).is_equal(LadePipeline.Status.MIGRATION_GESCHEITERT)
	assert_str(l.spielstand.lade_ergebnis_bauen(ergebnis).code).is_equal(&"L5")
	var kontrolle: Lauf = _lauf_bauen()
	_ablegen(kontrolle, "A", PlatzFormat.bauen(kopf, mit, kontrolle.sz.uhr).bytes)
	assert_int(_pipeline(kontrolle).status).is_equal(LadePipeline.Status.GEWAEHLT)


func _ablegen(l: Lauf, name: String, bytes: PackedByteArray) -> void:
	l.adapter.schreiben(77000, AdapterFormat.STORE_PLAETZE, name.to_utf8_buffer(), bytes, 0)


# AC-7: L3 führt zur Anleitung, nicht zur Gründung
func test_ac7_l3_gilt_als_zur_anleitung_und_nicht_als_ohne_platz() -> void:
	var l: Lauf = _lauf_bauen()
	var l3: LadeErgebnis = LadeErgebnis.new()
	l3.code = &"L3"
	l.port.lade_ergebnis = l3

	l.kern.laden_starten(func() -> LadeStand: return LadeStand.new())
	var laden: Laden = l.kern.laden()

	assert_bool(laden.zur_anleitung()).is_true()
	assert_bool(laden.ohne_platz()).is_false()
	assert_bool(laden.neue_welt_bestaetigen()).is_false()
	assert_bool(laden.neue_welt_erlaubt()).is_false()
	for code: StringName in [&"L2", &"L6", &"L10"]:
		var anderes: LadeErgebnis = LadeErgebnis.new()
		anderes.code = code
		var m: Lauf = _lauf_bauen()
		m.port.lade_ergebnis = anderes
		m.kern.laden_starten(func() -> LadeStand: return LadeStand.new())
		assert_bool(m.kern.laden().zur_anleitung()).is_false()
		assert_bool(m.kern.laden().ohne_platz()).is_true()


# AC-B1: ohne Zwischenstand und Auftrag ist das Log nach dem Platz leer, beginn gleich ende (GDD Regel 14)
func test_b1_ohne_zwischenstand_ist_log_beginn_gleich_log_ende() -> void:
	var c: Lauf = _gesicherter_lauf(0)
	c.kern.log_voll = false
	c.kern.sichtbarkeit_setzen(true)
	c.kern.sichtbarkeit_setzen(false)

	var stand: LadeStand = _stand_aus_platz(c)

	assert_int(stand.log_ende).is_equal(2)
	assert_int(stand.log_beginn).is_equal(2)
	assert_int(stand.log.size()).is_equal(0)


# AC-B1: log_beginn ist der kleinste Start eines Zwischenstands
func test_b1_zwischenstand_haelt_log_beginn_fest() -> void:
	var c: Lauf = _gesicherter_lauf(0)
	c.kern.log_voll = false
	var verlauf: KernFork.Verlauf = KernFork.Verlauf.new()
	verlauf.systeme = []
	verlauf.schlange = EreignisWarteschlange.new()
	verlauf.spielzeit = Spielzeit.new(0)
	verlauf.fehler = Fehlerzaehler.new()
	verlauf.besitz = Besitz.new()
	verlauf.log = KommandoLog.new()
	verlauf.zufall = ZufallZustand.new()
	verlauf.lauf = EreignisLauf.new(verlauf.schlange, verlauf.spielzeit, verlauf.fehler, verlauf.systeme, 100)
	var verwaltung: KontrollVerwaltung = c.kern.kontroll_verwaltung()
	assert_object(verwaltung).is_not_null()
	verwaltung.zwischenstand_anlegen(KernFork.erzeugen(&"zwischenstand", KernFork.KEIN_ERSATZ, verlauf), 1)
	c.kern.sichtbarkeit_setzen(true)
	c.kern.sichtbarkeit_setzen(false)

	var stand: LadeStand = _stand_aus_platz(c)

	assert_int(stand.log_beginn).is_equal(1)
	assert_int(stand.log_ende).is_equal(2)
	assert_int(stand.log.size()).is_equal(1)


# AC-B2 und AC-B7: ein leerer Abschnitt log verliert log_ende nicht; kein Eintrag darunter wird wiedergegeben
func test_b2_leerer_log_abschnitt_behaelt_log_ende_aus_dem_kern_abschnitt() -> void:
	var a: Lauf = _lauf_bauen()
	_ablauf_bis_platz(a)
	assert_int(_platz_schreiben(a)).is_greater(0)
	var e: LadePipeline.Ergebnis = _pipeline(a)
	e.migration.abschnitte[Kern.LOG_SCHLUESSEL] = []
	LogAbschnittHilfe.grenzen_setzen(e, 10, 10)

	var stand: LadeStand = a.spielstand.lade_stand_bauen(e)

	assert_int(stand.log_ende).is_equal(10)
	assert_int(stand.log_beginn).is_equal(10)
	var darunter: Array[JournalWiedergabe.Eintrag] = [
			JournalWiedergabe.Eintrag.aus_kommando(5, stand.kopf.journal_basis, a.kommandos[0])]
	assert_int(JournalWiedergabe.auswaehlen(darunter, stand.log_ende, stand.kopf.journal_basis).size()).is_equal(0)
	stand.eintraege = darunter
	assert_str(_laden_aus(a, stand).kern.lade_grund()).is_equal(&"")


# AC-B3: ein Schlüssel für die Zeit, im Log wie im Journal
func test_b3_log_wertbaum_nutzt_zeitstempel_und_ist_ohne_umweg_lesbar() -> void:
	var log: KommandoLog = KommandoLog.new()
	var k: Kommando = Kommando.new()
	k.art = ART
	k.besitzer = KommandoDienst.BESITZER_SPIELER
	k.zeitstempel = 77
	log.anhaengen(k)

	var eintrag: Dictionary = log.als_wertbaum()[0] as Dictionary
	var gelesen: Kommando = JournalWiedergabe.kommando_lesen(eintrag)

	assert_bool(eintrag.has("zeit")).is_false()
	assert_int(eintrag["zeitstempel"] as int).is_equal(77)
	assert_int(gelesen.zeitstempel).is_equal(77)


# AC-B8: Platzhalter unter log_beginn stehen nie im Wertbaum, im Platz oder in der Wiedergabe
func test_b8_platzhalter_gelangen_nie_in_wertbaum_oder_platz() -> void:
	var c: Lauf = _gesicherter_lauf(1)
	var log: KommandoLog = c.kern._log

	assert_bool(log.eintrag(0).platzhalter).is_true()
	assert_bool(log.eintrag(1).platzhalter).is_false()
	var baum: Array = log.als_wertbaum()
	assert_int(baum.size()).is_equal(1)
	assert_int((baum[0] as Dictionary)["index"] as int).is_equal(1)
	assert_int(log.ab(0, 1).size()).is_equal(0)
	assert_bool(KommandoLog.kopiere_kommando(log.eintrag(0)).platzhalter).is_true()
	var platz: Array = _pipeline(c).migration.abschnitte[Kern.LOG_SCHLUESSEL] as Array
	assert_int(platz.size()).is_equal(1)
	assert_int((platz[0] as Dictionary)["index"] as int).is_equal(1)
	assert_str(String((platz[0] as Dictionary)["art"])).is_equal(String(ART))


# 055 AC-B9: Prüfsumme und Besitz-Zähler des Hauptverlaufs gleich denen nach Sichern und Laden (Log-Abschnitt Version 2).
func test_055_b9_pruefsumme_und_zaehler_nach_sichern_und_laden_wie_im_hauptverlauf() -> void:
	var a: Lauf = _lauf_bauen()
	_ablauf_bis_platz(a)
	assert_int(_platz_schreiben(a)).is_greater(0)
	var vorher: String = _summe(a.kern)
	var eingriff: int = a.kern.besitz().naechster_eingriff()
	var nummer: int = a.kern.besitz().naechste_laufnummer(KommandoDienst.BESITZER_SPIELER, Kennungen.BEREICH_SPIELER)
	var e: LadePipeline.Ergebnis = _pipeline(a)
	assert_int(e.status).is_equal(LadePipeline.Status.GEWAEHLT)
	var stand: LadeStand = a.spielstand.lade_stand_bauen(e)
	for i: int in 2:
		stand.log.append(KommandoLog.kopiere_kommando(a.kommandos[i]))
	stand.log_ende = 2
	var c: Lauf = _laden_aus(a, stand)
	assert_str(c.kern.lade_grund()).is_equal(&"")
	assert_str(_summe(c.kern)).is_equal(vorher)
	assert_int(c.kern.besitz().naechster_eingriff()).is_equal(eingriff)
	assert_int(c.kern.besitz().naechste_laufnummer(KommandoDienst.BESITZER_SPIELER, Kennungen.BEREICH_SPIELER)).is_equal(nummer)


## Basis für den Verwurf-Test: ein Platz ohne Kommandos, dessen Stand unter geänderten Regeldaten (Version + 1) ein
## Journal mit zwei Einträgen trägt. Der erste (ART_A) besteht `RegelWechsel._vorab_gueltig`, das System lehnt ihn
## aber erst zur Laufzeit ab (`_gueltig`); er trägt Eingriff und neue Quelle. Der zweite (ART_B) ist gültig.
func _verwurf_stand(basis: Lauf, eintraege_aus: Array[Kommando] = []) -> LadeStand:
	var stand: LadeStand = _stand_aus_platz(basis)
	stand.kopf.regeldaten_version = basis.sz.regeln.version() + 1
	var kommandos: Array[Kommando] = eintraege_aus
	if kommandos.is_empty():
		var t: int = stand.kopf.spielzeit_s
		var a: Kommando = Kommando.new()
		a.art = TestSystemKommandos.ART_A
		a.besitzer = KommandoDienst.BESITZER_SPIELER
		a.zeitstempel = t + 5
		a.eingriff_id = 1
		a.nutzdaten[KommandoDienst.NUTZ_NEUE_QUELLEN] = [Kennungen.quelle_bilden(KommandoDienst.BESITZER_SPIELER,
				Kennungen.erste_laufnummer(KommandoDienst.BESITZER_SPIELER, Kennungen.BEREICH_SPIELER))]
		var b: Kommando = Kommando.new()
		b.art = ART
		b.besitzer = KommandoDienst.BESITZER_SPIELER
		b.zeitstempel = t + 6
		kommandos = [a, b]
	var liste: Array[JournalWiedergabe.Eintrag] = []
	for i: int in kommandos.size():
		liste.append(JournalWiedergabe.Eintrag.aus_kommando(stand.log_ende + i, stand.kopf.journal_basis, kommandos[i]))
	stand.eintraege = liste
	return stand


## Lässt die Uhr vorgehen, rechnet bis Live und bringt die Spielzeit auf die Zielzeit.
func _ausrollen(l: Lauf) -> void:
	l.sz.uhr.vorwaerts(20)
	l.kern.zeit_pruefen()
	var n: int = 0
	while l.kern.zustand() == KernZustand.NACHHOLEN and n < 1000:
		l.kern.bild()
		n += 1
	assert_str(String(l.kern.zustand())).is_equal("live")
	l.kern.auf_zielzeit_vorruecken()


func _zaehler(l: Lauf) -> Array[int]:
	return [l.kern.besitz().naechster_eingriff(),
			l.kern.besitz().naechste_laufnummer(KommandoDienst.BESITZER_SPIELER, Kennungen.BEREICH_SPIELER)]


# 025 AC-B2 (aus 055 AC-B4 Punkt 2 und Rest AC-B9): Ein zur Laufzeit verworfenes Journal-Kommando mit Eingriff und
# neuer Quelle, gefolgt von einem gültigen. Hauptverlauf, Sichern und Laden sowie Replay mit log_voll ergeben
# dieselbe Prüfsumme und dieselben Zähler; das Folgekommando behält Log-Index 1.
func test_025_b2_verworfenes_kommando_gibt_gleiche_pruefsumme_in_hauptverlauf_laden_und_replay() -> void:
	var basis: Lauf = _lauf_bauen()
	_live(basis)
	assert_int(_platz_schreiben(basis)).is_greater(0)
	# Hauptverlauf: Einspielen unter geänderten Regeldaten, das Kommando fällt zur Laufzeit.
	var haupt: Lauf = _laden_aus(basis, _verwurf_stand(basis))
	assert_str(haupt.kern.lade_grund()).is_equal(&"")
	haupt.kern.log_voll = true
	_ausrollen(haupt)
	var log: KommandoLog = haupt.kern._log
	assert_bool(log.eintrag(0).verworfen).is_true()
	assert_str(String(log.eintrag(0).art)).is_equal(String(TestSystemKommandos.ART_A))
	assert_bool(log.eintrag(1).verworfen).is_false()
	assert_str(String(log.eintrag(1).art)).is_equal(String(ART))
	assert_int(haupt.kern.fehler_wert()).is_equal(0)
	var summe: String = _summe(haupt.kern)
	var zaehler: Array[int] = _zaehler(haupt)
	assert_int(zaehler[0]).is_equal(2)
	assert_int(zaehler[1]).is_greater(Kennungen.erste_laufnummer(KommandoDienst.BESITZER_SPIELER, Kennungen.BEREICH_SPIELER))
	# Sichern und Laden: der Platz trägt das Log samt Marke.
	assert_int(_platz_schreiben(haupt)).is_greater(0)
	var geladen: Lauf = _laden_aus(haupt, _stand_aus_platz(haupt))
	assert_str(geladen.kern.lade_grund()).is_equal(&"")
	assert_str(_summe(geladen.kern)).is_equal(summe)
	assert_array(_zaehler(geladen)).is_equal(zaehler)
	# Die Kommandos stammen aus dem Journal, nicht aus dem Log des Platzes: Dessen Log bleibt leer (log_ende 0).
	# Replay aus dem Log des Hauptverlaufs mit log_voll.
	var aus_log: Array[Kommando] = [log.eintrag(0), log.eintrag(1)]
	var replay: Lauf = _laden_aus(basis, _verwurf_stand(basis, aus_log))
	assert_str(replay.kern.lade_grund()).is_equal(&"")
	replay.kern.log_voll = true
	_ausrollen(replay)
	assert_str(_summe(replay.kern)).is_equal(summe)
	assert_array(_zaehler(replay)).is_equal(zaehler)
	assert_bool(replay.kern._log.eintrag(0).verworfen).is_true()
	assert_bool(replay.kern._log.eintrag(1).verworfen).is_false()
	assert_str(String(replay.kern._log.eintrag(1).art)).is_equal(String(ART))
