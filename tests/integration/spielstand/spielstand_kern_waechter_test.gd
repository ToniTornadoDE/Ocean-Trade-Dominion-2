## Story 035: Mit dem Kern, Wächter bei zwei Instanzen (Spielstand AC-44, AC-B1 bis AC-B3).
## Zwei echte Kerne laufen über je einen Test-Port auf demselben [FakeAdapter] (derselbe Speicher, zwei Tabs).
## Der Port schreibt Platz, Journal und `zuletzt_aktiv` mit der Generation seines Tabs in den Adapter.
extends GdUnitTestSuite

const SCHLUESSEL_KOMMANDOS: StringName = &"wirtschaft"
const ART: StringName = TestSystemKommandos.ART_B
const FRIST_MS: int = 5000
## journal_frist_ms der Fixture kern_regeln.json.
const JOURNAL_FRIST_MS: int = 2000
const ZULETZT_AKTIV: StringName = &"zuletzt_aktiv"
const WERT_TAB_ZWEI: int = 4242
## Tab 2 zählt Auftrags-IDs ab hier, damit sich die IDs beider Tabs auf dem geteilten Adapter nicht überschneiden.
const ID_VERSATZ_TAB_ZWEI: int = 1000
const ID_BEANSPRUCHEN: int = 900000


## Port eines Tabs: Platz, Journal und kleiner Eintrag laufen mit der Generation des Tabs in den Adapter.
class TabPort extends SpeicherPort:
	var schreiber: PlatzSchreiber
	var journal: Journal
	var adapter: FakeAdapter
	var zaehler: AuftragsZaehler
	var tab_generation: int = 1
	var versionen: Dictionary = {}
	var log_ende: int = -1
	var lade_ergebnis: LadeErgebnis = null
	var _klein_ids: Dictionary = {}

	func laden_starten(_regeln: Regeldaten) -> void:
		geladen.emit(lade_ergebnis)

	func platz_schreiben(abschnitte: Dictionary, kopf: PlatzKopf) -> int:
		var platz: Dictionary = {}
		for schluessel: Variant in abschnitte.keys():
			platz[schluessel] = PlatzFormat.Abschnitt.new(versionen.get(String(schluessel), 1), abschnitte[schluessel])
		return schreiber.schreiben(platz, kopf, log_ende)

	func journal_anhaengen(log_index: int, kommando: Kommando) -> int:
		return journal.anhaengen(log_index, kommando)

	func journal_kuerzen(_log_ende: int) -> int:
		return 0

	func klein_schreiben(schluessel: StringName, wert: int) -> int:
		var id: int = zaehler.naechste()
		_klein_ids[id] = true
		adapter.schreiben(id, AdapterFormat.STORE_KLEIN, AdapterFormat.text_schluessel(String(schluessel)),
				AdapterFormat.int_zu_bytes(wert), tab_generation)
		return id

	func schreibt() -> bool:
		return schreiber.schreibt()

	func generation() -> int:
		return tab_generation

	func welt_anlegen(_abschnitte: Dictionary, _kopf: PlatzKopf) -> int:
		return 7

	func auf_fertig(id: int, ergebnis: StringName, _daten: PackedByteArray) -> void:
		if _klein_ids.has(id):
			_klein_ids.erase(id)
			geschrieben.emit(id, ergebnis)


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


## Ein Tab: Uhr, Kern, Speicher und Port.
class Lauf:
	extends RefCounted
	var sz: SzFabrik.SzAufbau
	var kern: Kern
	var adapter: FakeAdapter
	var spielstand: Spielstand
	var port: TabPort
	var kommandos: Array[Kommando] = []


## Zwei Tabs auf einem Adapter.
class Tabs:
	extends RefCounted
	var adapter: FakeAdapter
	var eins: Lauf
	var zwei: Lauf


func _lauf_bauen(adapter: FakeAdapter = null, generation: int = 1, id_versatz: int = 0,
		ende_a: int = SicherungRegeln.UNGUELTIG, ende_b: int = SicherungRegeln.UNGUELTIG) -> Lauf:
	var l: Lauf = Lauf.new()
	l.sz = SzFabrik.sz_bauen()
	l.adapter = adapter if adapter != null else FakeAdapter.new()
	l.spielstand = Spielstand.new()
	for _i: int in id_versatz:
		l.spielstand.auftraege().naechste()
	l.port = TabPort.new()
	l.port.adapter = l.adapter
	l.port.zaehler = l.spielstand.auftraege()
	l.port.tab_generation = generation
	l.kern = Kern.new(l.sz.uhr, l.sz.scheibe, l.port, l.sz.regeln, null, KernEinstellungen.new())
	var daten: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(
			SzFabrik.FIXTURE_ORDNER + SzFabrik.KERN_REGELN)) as Dictionary
	assert_bool(l.kern.klasse_b_uebernehmen(daten["klasse_b"] as Dictionary)).is_true()
	l.kern.ereignisse_je_sekunde_setzen(7000)
	var vorgaben: Dictionary = {SCHLUESSEL_KOMMANDOS: TestSystemKommandos.new(SCHLUESSEL_KOMMANDOS)}
	for system: Fachsystem in TestsystemeFabrik.testsysteme_alle(vorgaben):
		l.kern.modul_registrieren(system)
	assert_bool(l.kern.starten()).is_true()
	l.port.schreiber = l.spielstand.platz_schreiber_bauen(l.adapter, l.sz.uhr, FRIST_MS, generation,
			SicherungRegeln.UNGUELTIG, SicherungRegeln.UNGUELTIG)
	l.port.journal = l.spielstand.journal_bauen(l.adapter, generation, ende_a, ende_b)
	l.port.schreiber.geschrieben.connect(func(id: int, e: StringName) -> void: l.port.geschrieben.emit(id, e))
	l.port.journal.angehaengt.connect(func(id: int, _i: int, e: StringName) -> void: l.port.geschrieben.emit(id, e))
	l.adapter.fertig.connect(l.port.auf_fertig)
	for schreiber: AbschnittSchreiber in l.kern.abschnitte_schreiben():
		l.port.versionen[String(schreiber.schluessel)] = schreiber.version
	return l


func _live(l: Lauf) -> void:
	l.kern.stand_uebernehmen(l.sz.uhr.jetzt_s())
	l.kern.zeit_pruefen()
	assert_str(String(l.kern.zustand())).is_equal("live")


func _kommando() -> Kommando:
	var k: Kommando = Kommando.new()
	k.art = ART
	k.besitzer = KommandoDienst.BESITZER_SPIELER
	return k


func _senden(l: Lauf) -> void:
	var k: Kommando = _kommando()
	var e: PruefErgebnis = l.kern.kommando_dienst().kommando_senden(k)
	assert_bool(e.angenommen).is_true()
	k.zeitstempel = l.kern.spielzeit_s()
	l.kommandos.append(KommandoLog.kopiere_kommando(k))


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


## Die rohen Bytes eines Stores, so wie `lesen_alle` sie liefert.
func _roh(adapter: FakeAdapter, store: StringName) -> PackedByteArray:
	var empfangen: Array[PackedByteArray] = []
	var id: int = 90000
	var hoeren: Callable = func(i: int, _e: StringName, daten: PackedByteArray) -> void:
		if i == id:
			empfangen.append(daten)
	adapter.fertig.connect(hoeren)
	adapter.lesen_alle(id, store)
	adapter.fertig.disconnect(hoeren)
	return empfangen[0]


func _journal_werte(adapter: FakeAdapter) -> Array[PackedByteArray]:
	return AdapterFormat.antwort_lesen(_roh(adapter, AdapterFormat.STORE_JOURNAL)).werte


func _pipeline(l: Lauf) -> LadePipeline.Ergebnis:
	var fach: Array[AbschnittMigration.Fachabschnitt] = []
	for modul: Fachsystem in l.kern.module_in_ordnung():
		fach.append(ModulAbschnitt.new(modul))
	var pipeline: LadePipeline = l.spielstand.lade_pipeline_bauen(l.adapter, RegeldatenPruefer.new())
	pipeline.abschnitte_setzen(fach, {})
	pipeline.starten()
	return pipeline.ergebnis()


func _stand_aus_platz(l: Lauf) -> LadeStand:
	var e: LadePipeline.Ergebnis = _pipeline(l)
	assert_int(e.status).is_equal(LadePipeline.Status.GEWAEHLT)
	return l.spielstand.lade_stand_bauen(e)


func _laden_aus(quelle: Lauf, stand: LadeStand) -> Lauf:
	var e: LadePipeline.Ergebnis = _pipeline(quelle)
	var neu: Lauf = _lauf_bauen()
	neu.sz.uhr.setzen(stand.kopf.spielzeit_s)
	neu.port.lade_ergebnis = quelle.spielstand.lade_ergebnis_bauen(e)
	assert_bool(neu.kern.laden_starten(func() -> LadeStand: return stand)).is_true()
	return neu


# --- AC-44: zwei Tabs ---

## Tab 1 (Generation 5) schreibt Journal-Eintrag und Platz. Tab 2 beansprucht Generation 6, löscht nach Regel 9
## den Eintrag von Tab 1, schreibt einen Platz und `zuletzt_aktiv`.
func _zwei_tabs() -> Tabs:
	var t: Tabs = Tabs.new()
	t.adapter = FakeAdapter.new()
	for i: int in 5:
		t.adapter.beanspruchen(ID_BEANSPRUCHEN + i, false)
	t.eins = _lauf_bauen(t.adapter, 5)
	_live(t.eins)
	_senden(t.eins)
	t.eins.port.log_ende = 1
	assert_int(_platz_schreiben(t.eins)).is_greater(0)
	t.adapter.beanspruchen(ID_BEANSPRUCHEN + 100, false)
	t.zwei = _lauf_bauen(t.adapter, 6, ID_VERSATZ_TAB_ZWEI, 1, 1)
	_live(t.zwei)
	_senden(t.zwei)
	_senden(t.zwei)
	t.zwei.port.log_ende = 2
	assert_int(_platz_schreiben(t.zwei)).is_greater(0)
	assert_int(t.zwei.port.klein_schreiben(ZULETZT_AKTIV, WERT_TAB_ZWEI)).is_greater(0)
	return t


func _stores(adapter: FakeAdapter) -> Array[PackedByteArray]:
	return [_roh(adapter, AdapterFormat.STORE_PLAETZE), _roh(adapter, AdapterFormat.STORE_JOURNAL),
			_roh(adapter, AdapterFormat.STORE_KLEIN)]


func _gesperrt_woanders(l: Lauf) -> void:
	assert_bool(l.kern.woanders_geoeffnet()).is_true()
	assert_str(String(l.kern.zustand())).is_equal("pausiert")
	assert_str(String(l.kern.kern_status().grund)).is_equal("woanders_geoeffnet")


func _klein_nur_tab_zwei(adapter: FakeAdapter) -> void:
	var antwort: AdapterFormat.LesenAntwort = AdapterFormat.antwort_lesen(_roh(adapter, AdapterFormat.STORE_KLEIN))
	assert_int(AdapterFormat.bytes_zu_int(antwort.texte[String(ZULETZT_AKTIV)] as PackedByteArray)).is_equal(WERT_TAB_ZWEI)
	assert_int(AdapterFormat.bytes_zu_int(antwort.texte[AdapterFormat.SCHLUESSEL_GENERATION] as PackedByteArray)).is_equal(6)
	assert_int(antwort.texte.size()).is_equal(2)


# AC-44: Platz
func test_ac44_platz_von_tab_eins_bricht_ab_und_laesst_die_stores_unveraendert() -> void:
	var t: Tabs = _zwei_tabs()
	var vorher: Array[PackedByteArray] = _stores(t.adapter)

	_platz_schreiben(t.eins)

	_gesperrt_woanders(t.eins)
	assert_array(_stores(t.adapter)).is_equal(vorher)
	_klein_nur_tab_zwei(t.adapter)
	assert_str(String(t.zwei.kern.zustand())).is_equal("live")
	assert_bool(t.zwei.kern.woanders_geoeffnet()).is_false()


# AC-44: Journal-Eintrag
func test_ac44_journal_eintrag_von_tab_eins_bricht_ab_und_laesst_die_stores_unveraendert() -> void:
	var t: Tabs = _zwei_tabs()
	var vorher: Array[PackedByteArray] = _stores(t.adapter)

	var antwort: PruefErgebnis = t.eins.kern.kommando_dienst().kommando_senden(_kommando())

	assert_bool(antwort.angenommen).is_false()
	_gesperrt_woanders(t.eins)
	assert_array(_stores(t.adapter)).is_equal(vorher)
	_klein_nur_tab_zwei(t.adapter)
	# Regel 9 hat den Eintrag von Tab 1 gelöscht; es bleibt nur der Eintrag von Tab 2 mit Log-Index 1.
	assert_int(_journal_werte(t.adapter).size()).is_equal(1)
	assert_int(Journal.eintrag_lesen(_journal_werte(t.adapter)[0]).generation).is_equal(6)


# AC-44: zuletzt_aktiv (und der Platz) beim Verstecken
func test_ac44_zuletzt_aktiv_von_tab_eins_bricht_ab_und_laesst_die_stores_unveraendert() -> void:
	var t: Tabs = _zwei_tabs()
	t.eins.sz.uhr.vorwaerts(30)
	var vorher: Array[PackedByteArray] = _stores(t.adapter)

	t.eins.kern.sichtbarkeit_setzen(false)

	_gesperrt_woanders(t.eins)
	var klein_versuche: int = 0
	for e: FakeAdapter.ProtokollEintrag in t.adapter.protokoll():
		if e.store == AdapterFormat.STORE_KLEIN and e.ausgang == FakeAdapter.WOANDERS_GEOEFFNET:
			klein_versuche += 1
	assert_array(_stores(t.adapter)).is_equal(vorher)
	_klein_nur_tab_zwei(t.adapter)
	assert_int(t.eins.sz.uhr.jetzt_s()).is_not_equal(WERT_TAB_ZWEI)
	assert_int(klein_versuche).is_greater(0)


# --- AC-B1: AC-5 auf Kern-Ebene mit echter Journal- und zuletzt_aktiv-Antwort ---

# AC-B1: ein gescheiterter Platz bleibt „nicht gesichert“; die echten Antworten ok von Journal und zuletzt_aktiv ändern nichts.
# Der Kern lehnt nach dem Scheitern Kommandos ab; der Eintrag geht daher über den Port, der Weg des Kerns zum Journal.
func test_acb1_echte_journal_und_zuletzt_aktiv_antwort_nach_gescheitertem_platz_melden_keinen_platz_ok() -> void:
	var l: Lauf = _lauf_bauen()
	_live(l)
	var vorher: int = l.kern.t_platz_ok_s()
	l.sz.uhr.vorwaerts(30)
	l.kern.zeit_pruefen()
	var platz_id: int = l.port.schreiber.naechste_auftrag_id()
	l.adapter.plan_setzen(platz_id, FakeAdapter.Fehlerplan.neu(FakeAdapter.Modus.ONERROR))
	l.kern.sichtbarkeit_setzen(false)
	assert_bool(l.kern.laden().nicht_gesichert()).is_true()
	var antworten: Array[StringName] = []
	l.port.geschrieben.connect(func(_id: int, e: StringName) -> void: antworten.append(e))

	var journal_id: int = l.port.journal_anhaengen(0, _kommando())
	var klein_id: int = l.port.klein_schreiben(ZULETZT_AKTIV, l.sz.uhr.jetzt_s())

	assert_int(journal_id).is_greater(platz_id)
	assert_int(klein_id).is_greater(journal_id)
	assert_array(antworten).is_equal([&"ok", &"ok"])
	assert_bool(l.kern.laden().nicht_gesichert()).is_true()
	assert_int(l.kern.laden().gekuerzt_bis()).is_equal(0)
	assert_int(l.kern.t_platz_ok_s()).is_equal(vorher)
	assert_bool(l.kern.kommando_dienst().kommando_senden(_kommando()).angenommen).is_false()


# --- AC-B2: Ersetzen hinter einem schweigenden Journal-Eintrag ---

func _quelle_fuer_ersetzen() -> Lauf:
	var a: Lauf = _lauf_bauen()
	_live(a)
	_senden(a)
	_senden(a)
	a.port.log_ende = 2
	assert_int(_platz_schreiben(a)).is_greater(0)
	_senden(a)
	return a


func _import_pruefen(quelle: Lauf, ziel: Lauf) -> ImportPruefung:
	var export: SpielstandExport = SpielstandExport.new()
	export.platz_merken(&"A", quelle.adapter.wert_lesen(AdapterFormat.STORE_PLAETZE, "A".to_utf8_buffer()), 2)
	var werte: Array[PackedByteArray] = _journal_werte(quelle.adapter)
	for i: int in werte.size():
		var e: Journal.Eintrag = Journal.eintrag_lesen(werte[i])
		export.eintrag_merken(e.log_index, e.generation, werte[i])
	var fach: Array[AbschnittMigration.Fachabschnitt] = []
	for modul: Fachsystem in ziel.kern.module_in_ordnung():
		fach.append(ModulAbschnitt.new(modul))
	return SpielstandExport.new().importieren_pruefen(export.exportieren(), fach, {})


# AC-B2: Das Ersetzen wartet hinter dem schweigenden Eintrag (der Fake überschneidet keine Transaktionen)
# und endet über `ersetzt` mit ok, sobald der Eintrag beantwortet ist.
func test_acb2_ersetzen_nach_fristablauf_meldet_ersetzt_ok_erst_nach_dem_schweigenden_eintrag() -> void:
	var quelle: Lauf = _quelle_fuer_ersetzen()
	var ziel: Lauf = _lauf_bauen()
	_live(ziel)
	ziel.spielstand.sichtbare_zeit_setzen(0)
	ziel.kern.sichtbare_zeit_setzen(0)
	var pruefung: ImportPruefung = _import_pruefen(quelle, ziel)
	assert_bool(pruefung.ersetzen_erlaubt()).is_true()
	var ersetzen: SpielstandErsetzen = SpielstandErsetzen.new(ziel.spielstand, ziel.adapter)
	var ergebnisse: Array[StringName] = []
	ersetzen.ersetzt.connect(func(_i: int, e: StringName) -> void: ergebnisse.append(e))
	ziel.kern.journal_frist_abgelaufen.connect(ersetzen.frist_abgelaufen)
	var id: int = ziel.spielstand.auftraege().vorschau()
	ziel.adapter.plan_setzen(id, FakeAdapter.Fehlerplan.neu(FakeAdapter.Modus.SCHWEIGEN))
	assert_bool(ziel.kern.kommando_dienst().kommando_senden(_kommando()).offen).is_true()
	assert_int(ersetzen.ersetzen(pruefung)).is_greater(0)

	ziel.kern.sichtbare_zeit_setzen(JOURNAL_FRIST_MS + 1)

	assert_array(ergebnisse).is_empty()
	assert_bool(ersetzen.offen()).is_true()
	assert_int(ziel.adapter.wartende()).is_equal(1)
	assert_bool(ziel.adapter.schweigen_beenden(id, true)).is_true()
	assert_array(ergebnisse).is_equal([&"ok"])
	assert_bool(ersetzen.offen()).is_false()


# --- AC-B3: log_beginn mit offenem Kontrollauftrag ---

# AC-B3: Ein offener Auftrag hält über den Start seines Zwischenstands (Index 4) log_beginn fest. Ohne Zwischenstand
# endet ein Auftrag sofort und zählt nicht; der Zwischenstand ist die Quelle von `a.log_start`.
func test_acb3_offener_auftrag_mit_log_start_vier_haelt_log_beginn_und_log_traegt_vier_bis_neun() -> void:
	var a: Lauf = _lauf_bauen()
	_live(a)
	for _i: int in 10:
		_senden(a)
	assert_int(_platz_schreiben(a)).is_greater(0)
	var start: LadeStand = _stand_aus_platz(a)
	for k: Kommando in a.kommandos:
		start.log.append(KommandoLog.kopiere_kommando(k))
	start.log_beginn = 0
	start.log_ende = 10
	var l: Lauf = _laden_aus(a, start)
	assert_str(l.kern.lade_grund()).is_equal(&"")
	l.kern.log_voll = false
	var verlauf: KernFork.Verlauf = KernFork.Verlauf.new()
	verlauf.systeme = []
	verlauf.schlange = EreignisWarteschlange.new()
	verlauf.spielzeit = Spielzeit.new(0)
	verlauf.fehler = Fehlerzaehler.new()
	verlauf.besitz = Besitz.new()
	verlauf.log = KommandoLog.new()
	verlauf.zufall = ZufallZustand.new()
	verlauf.lauf = EreignisLauf.new(verlauf.schlange, verlauf.spielzeit, verlauf.fehler, verlauf.systeme, 100)
	var verwaltung: KontrollVerwaltung = l.kern.kontroll_verwaltung()
	assert_object(verwaltung).is_not_null()
	verwaltung.zwischenstand_anlegen(KernFork.erzeugen(&"zwischenstand", KernFork.KEIN_ERSATZ, verlauf), 4)
	var auftrag: KontrollAuftrag = KontrollAuftrag.new()
	auftrag.t_z = 0
	auftrag.eingriff_id = 1
	auftrag.halt = HaltMarke.new()
	auftrag.halt.t_s = 100
	auftrag.halt.vor_log_index = -1
	verwaltung.auftrag_ablegen(auftrag)
	assert_array(verwaltung.log_starts()).is_equal([4, 4])
	assert_int(verwaltung.offene_in_reihenfolge().size()).is_equal(1)
	l.port.log_ende = 10

	l.sz.uhr.vorwaerts(30)
	l.kern.zeit_pruefen()
	l.kern.sichtbarkeit_setzen(false)
	assert_int(l.adapter.wert_lesen(AdapterFormat.STORE_PLAETZE, "A".to_utf8_buffer()).size()).is_greater(0)
	var stand: LadeStand = _stand_aus_platz(l)

	assert_int(stand.log_beginn).is_equal(4)
	assert_int(stand.log_ende).is_equal(10)
	assert_int(stand.log.size()).is_equal(6)
	for i: int in 6:
		assert_str(String(stand.log[i].art)).is_equal(String(ART))
		assert_int(stand.log[i].zeitstempel).is_equal(a.kommandos[4 + i].zeitstempel)
	var neu: Lauf = _laden_aus(l, stand)
	assert_str(neu.kern.lade_grund()).is_equal(&"")
