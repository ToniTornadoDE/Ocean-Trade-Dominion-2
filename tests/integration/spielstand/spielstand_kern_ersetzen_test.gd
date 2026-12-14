## Story 034: Ersetzen nach Import mit dem echten Kern (Spielstand AC-31 Rest, AC-33).
## Quellgerät und Zielgerät sind zwei Kerne auf je einem [FakeAdapter]; kein Zugriff auf Kern-Interna.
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
		var id: int = journal.anhaengen(log_index, kommando)
		if id < 0:
			# Gesperrtes Journal: kein Auftrag; der Port meldet das Scheitern sofort (JournalWeg: Port gab -1).
			geschrieben.emit(-1, &"gescheitert")
		return id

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



const BLOCK_NAME_A: String = "A"


func _fach() -> Array[AbschnittMigration.Fachabschnitt]:
	return []


## Baut aus Platz A und Journal des Quellgeräts den Exportblock und prüft ihn gegen ein leeres Zielgerät.
func _import_pruefen(quelle: Lauf, log_ende: int, ziel: Lauf) -> ImportPruefung:
	var export: SpielstandExport = SpielstandExport.new()
	export.platz_merken(&"A", quelle.adapter.wert_lesen(AdapterFormat.STORE_PLAETZE, "A".to_utf8_buffer()), log_ende)
	var werte: Array[PackedByteArray] = _journal_werte(quelle)
	for i: int in werte.size():
		var e: Journal.Eintrag = Journal.eintrag_lesen(werte[i])
		export.eintrag_merken(e.log_index, e.generation, werte[i])
	var fach: Array[AbschnittMigration.Fachabschnitt] = []
	for modul: Fachsystem in ziel.kern.module_in_ordnung():
		fach.append(ModulAbschnitt.new(modul))
	return SpielstandExport.new().importieren_pruefen(export.exportieren(), fach, {})


## Quellgerät: zwei Kommandos im Platz, eines nur im Journal.
func _quelle() -> Lauf:
	var a: Lauf = _lauf_bauen()
	_ablauf_bis_platz(a)
	assert_int(_platz_schreiben(a)).is_greater(0)
	_senden(a)
	return a


## Zielgerät mit einem eigenen Kommando im alten Journal.
func _ziel() -> Lauf:
	var z: Lauf = _lauf_bauen()
	_live(z)
	_senden(z)
	return z


func _senden_ergebnis(l: Lauf) -> PruefErgebnis:
	var k: Kommando = Kommando.new()
	k.art = ART
	k.besitzer = KommandoDienst.BESITZER_SPIELER
	return l.kern.kommando_dienst().kommando_senden(k)


func _arten(l: Lauf) -> Array[StringName]:
	var arten: Array[StringName] = []
	for e: FakeAdapter.ProtokollEintrag in l.adapter.protokoll():
		arten.append(e.art)
	return arten


## Neuladen des Zielgeräts aus seinem Speicher; das Log des Platzes liefert die Quelle (Log-Abschnitt: Story 046).
func _ziel_neu_laden(ziel: Lauf, quelle: Lauf) -> Lauf:
	ziel.kommandos = quelle.kommandos.duplicate()
	return _neu_laden(ziel, 2)


# AC-31 (Rest)
func test_ac31_nach_neuladen_gleicht_summe_der_des_quellgeraets_nach_wiedergabe() -> void:
	var quelle: Lauf = _quelle()
	var ziel: Lauf = _ziel()
	var pruefung: ImportPruefung = _import_pruefen(quelle, 2, ziel)
	assert_bool(pruefung.ersetzen_erlaubt()).is_true()
	var ersetzen: SpielstandErsetzen = SpielstandErsetzen.new(ziel.spielstand, ziel.adapter)
	var ergebnisse: Array[StringName] = []
	ersetzen.ersetzt.connect(func(_i: int, e: StringName) -> void: ergebnisse.append(e))

	assert_int(ersetzen.ersetzen(pruefung)).is_greater(0)

	assert_array(ergebnisse).is_equal([&"ok"])
	var q_neu: Lauf = _neu_laden(quelle, 2)
	_vorruecken(q_neu, 20)
	var z_neu: Lauf = _ziel_neu_laden(ziel, quelle)
	_vorruecken(z_neu, 20)
	assert_str(_summe(z_neu.kern)).is_equal(_summe(q_neu.kern))
	assert_int(z_neu.kern.spielzeit_s()).is_equal(q_neu.kern.spielzeit_s())


# AC-31 (Rest): scheitert die Journal-Transaktion, kommen alte Einträge nicht zurück
func test_ac31_scheitert_journal_transaktion_werden_alte_eintraege_nicht_wiedergegeben() -> void:
	var quelle: Lauf = _quelle()
	var ziel: Lauf = _ziel()
	var alt: int = _journal_werte(ziel).size()
	assert_int(alt).is_equal(1)
	var pruefung: ImportPruefung = _import_pruefen(quelle, 2, ziel)
	var ersetzen: SpielstandErsetzen = SpielstandErsetzen.new(ziel.spielstand, ziel.adapter)
	var ergebnisse: Array[StringName] = []
	ersetzen.ersetzt.connect(func(_i: int, e: StringName) -> void: ergebnisse.append(e))
	# IDs im Ablauf: Auftrag 1 Journal-Eintrag des Ziels, 2 und 3 Ersetzen-ID und Beanspruchen, 4 und 5 Plätze, 6 Journal.
	ziel.adapter.plan_setzen(6, FakeAdapter.Fehlerplan.neu(FakeAdapter.Modus.ONERROR))

	ersetzen.ersetzen(pruefung)

	assert_array(ergebnisse).is_equal([&"gescheitert"])
	assert_int(_journal_werte(ziel).size()).is_equal(alt)
	var z_neu: Lauf = _ziel_neu_laden(ziel, quelle)
	assert_bool(z_neu.kern.laden().bereit()).is_true()
	var q_platz: Lauf = _neu_laden(_quelle_nur_platz(), 2)
	_vorruecken(q_platz, 20)
	_vorruecken(z_neu, 20)
	assert_str(_summe(z_neu.kern)).is_equal(_summe(q_platz.kern))


func _quelle_nur_platz() -> Lauf:
	var a: Lauf = _lauf_bauen()
	_ablauf_bis_platz(a)
	assert_int(_platz_schreiben(a)).is_greater(0)
	return a


# AC-31 (Rest): zweite Kern-Instanz meldet „woanders geöffnet“
func test_ac31_zweite_kern_instanz_meldet_woanders_geoeffnet_nach_dem_beanspruchen() -> void:
	var quelle: Lauf = _quelle()
	var ziel: Lauf = _ziel()
	# Das Zielgerät hat Generation 1 beansprucht; das Ersetzen beansprucht danach 2.
	ziel.adapter.beanspruchen(9000, false)
	# Zweite Instanz auf demselben Speicher mit eigenem Spielstand und Journal (Generation 1).
	var zweite: Lauf = _lauf_bauen()
	zweite.adapter = ziel.adapter
	zweite.port.journal = zweite.spielstand.journal_bauen(ziel.adapter, 1, SicherungRegeln.UNGUELTIG, SicherungRegeln.UNGUELTIG)
	zweite.port.journal.angehaengt.connect(func(id: int, _i: int, e: StringName) -> void: zweite.port.geschrieben.emit(id, e))
	_live(zweite)
	var pruefung: ImportPruefung = _import_pruefen(quelle, 2, ziel)
	var ersetzen: SpielstandErsetzen = SpielstandErsetzen.new(ziel.spielstand, ziel.adapter)
	ersetzen.ersetzen(pruefung)

	var ergebnis: PruefErgebnis = _senden_ergebnis(zweite)

	assert_bool(ergebnis.angenommen).is_false()
	assert_bool(zweite.spielstand.schreiben_gesperrt()).is_true()
	assert_int(zweite.spielstand.status()).is_equal(SpeicherStatus.Wert.GESPERRT)


# AC-33: offener Eintrag, Bestätigung
func test_ac33_ersetzen_wartet_auf_die_bestaetigung_des_offenen_eintrags_und_sperrt_danach() -> void:
	var quelle: Lauf = _quelle()
	var ziel: Lauf = _ziel()
	var pruefung: ImportPruefung = _import_pruefen(quelle, 2, ziel)
	var ersetzen: SpielstandErsetzen = SpielstandErsetzen.new(ziel.spielstand, ziel.adapter)
	var ergebnisse: Array[StringName] = []
	ersetzen.ersetzt.connect(func(_i: int, e: StringName) -> void: ergebnisse.append(e))
	var offen: int = ziel.spielstand.auftraege().naechste() + 1
	ziel.adapter.plan_setzen(offen, FakeAdapter.Fehlerplan.neu(FakeAdapter.Modus.SCHWEIGEN))
	var wartend: PruefErgebnis = _senden_ergebnis(ziel)
	assert_bool(wartend.offen).is_true()
	assert_bool(ziel.spielstand.journal().eintrag_offen()).is_true()

	assert_int(ersetzen.ersetzen(pruefung)).is_greater(0)

	assert_array(_arten(ziel)).not_contains([&"beanspruchen"])
	assert_array(ergebnisse).is_empty()
	assert_bool(ziel.adapter.schweigen_beenden(offen, true)).is_true()
	assert_array(ergebnisse).is_equal([&"ok"])
	assert_bool(_arten(ziel).has(&"beanspruchen")).is_true()
	var danach: PruefErgebnis = _senden_ergebnis(ziel)
	assert_bool(danach.angenommen).is_false()
	assert_str(String(danach.grund)).is_equal(String(KommandoDienst.GRUND_NICHT_GESICHERT))


# AC-33: Scheitern des Eintrags
func test_ac33_ersetzen_beginnt_auch_nach_scheitern_des_offenen_eintrags() -> void:
	var quelle: Lauf = _quelle()
	var ziel: Lauf = _ziel()
	var pruefung: ImportPruefung = _import_pruefen(quelle, 2, ziel)
	var ersetzen: SpielstandErsetzen = SpielstandErsetzen.new(ziel.spielstand, ziel.adapter)
	var offen: int = ziel.spielstand.auftraege().naechste() + 1
	ziel.adapter.plan_setzen(offen, FakeAdapter.Fehlerplan.neu(FakeAdapter.Modus.SCHWEIGEN))
	_senden_ergebnis(ziel)
	ersetzen.ersetzen(pruefung)
	assert_bool(ersetzen.offen()).is_true()
	assert_bool(_arten(ziel).has(&"beanspruchen")).is_false()

	ziel.adapter.schweigen_beenden(offen, false)

	assert_bool(_arten(ziel).has(&"beanspruchen")).is_true()
	assert_bool(ziel.spielstand.ersetzen_gesperrt()).is_true()


# AC-33: Fristablauf
func test_ac33_ersetzen_beginnt_nach_fristablauf_des_offenen_eintrags() -> void:
	var quelle: Lauf = _quelle()
	var ziel: Lauf = _ziel()
	var pruefung: ImportPruefung = _import_pruefen(quelle, 2, ziel)
	var ersetzen: SpielstandErsetzen = SpielstandErsetzen.new(ziel.spielstand, ziel.adapter)
	var offen: int = ziel.spielstand.auftraege().naechste() + 1
	ziel.adapter.plan_setzen(offen, FakeAdapter.Fehlerplan.neu(FakeAdapter.Modus.SCHWEIGEN))
	_senden_ergebnis(ziel)
	ersetzen.ersetzen(pruefung)
	assert_bool(_arten(ziel).has(&"beanspruchen")).is_false()

	ersetzen.frist_abgelaufen()

	# Das Beanspruchen reiht sich hinter den unbeantworteten Eintrag ein (der Fake lässt keine Überschneidung zu).
	assert_int(ziel.adapter.wartende()).is_equal(1)
	assert_bool(ziel.spielstand.ersetzen_gesperrt()).is_true()
	assert_bool(ersetzen.offen()).is_true()
