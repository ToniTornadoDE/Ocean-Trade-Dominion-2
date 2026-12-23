## Story simulationskern/071: Rundreise eines Zwischenstands im echten Platzformat (LWSS) über [Spielstand],
## [SpeicherBruecke] und [FakeAdapter]: schreiben, laden, dekodieren, `versuch_starten`.
## Kodiert wird in Scheiben; `c_max_us` = 0 (in einem Zug) prüft `spielstand_zwischenstand_datensatz_test.gd`.
extends GdUnitTestSuite

const C_MAX_US: int = 2000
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
var _dienst: KommandoDienst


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
	_dienst = KommandoDienst.new(_v.systeme, _v.lauf, _v.spielzeit, _v.besitz, _v.log, _v.fehler)
	ki.port_setzen(_dienst)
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
	# Schreiben über den echten Schreiber; mit Budget 0 schreitet das Kodieren eine Einheit je Scheibe voran.
	var kopf: PlatzKopf = PlatzKopf.new()
	kopf.spielzeit_s = T
	kopf.regeldaten_version = _sz.regeln.version()
	var id: int = _bruecke.zwischenstand_schreiben_in_scheiben(T, fork.platz_abschnitte(), kopf, C_MAX_US)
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
	neu.verwaltung_laden(stand.fenster_kontrolle, stand.zwischenstaende, stand.kontroll_versuche)
	assert_object(neu.versuch_starten(T, 1, _v.log)).is_not_null()
	assert_int(_nachweis.nicht_ermittelt_aufrufe.size()).is_equal(0)
	assert_int(_zaehler.wert).is_equal(0)


func test_beschaedigter_datensatz_dekodiert_nicht() -> void:
	var liste: Array[AbschnittMigration.Fachabschnitt] = []
	assert_object(_spielstand.zwischenstand_dekodieren(PackedByteArray([1, 2, 3]), liste)).is_null()


# Platz A mit allen Abschnitten (Kern, Fachsysteme, `fenster` Version 3 mit `kontrolle`). Der Abschnitt `kern` steht in
# der Platz-Sicht (ohne wartende Kommandos) mit `log_beginn` nach GDD Regel 14: dem kleinsten Start, hier dem
# Zwischenstand bei Log-Index 0.
func _platz_ablegen(fork: KernFork, verwaltung: KontrollVerwaltung) -> void:
	var abschnitte: Dictionary = fork.platz_abschnitte()
	var kern: KernAbschnitt = KernAbschnitt.lesen(abschnitte[String(KernAbschnitt.SCHLUESSEL)] as Array)
	var kern_schreiber: AbschnittSchreiber = AbschnittSchreiber.new()
	KernAbschnitt.schreiben(kern_schreiber, kern.fehler_wert, kern.besitz, kern.schlange, kern.log_ende,
			KernAbschnitt.log_beginn_berechnen(false, kern.log_ende, [0]), kern.welt_seed, kern.zufall)
	abschnitte[String(KernAbschnitt.SCHLUESSEL)] = kern_schreiber.werte()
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
	var schreib_id: int = _bruecke.zwischenstand_schreiben_in_scheiben(T, fork.platz_abschnitte(), kopf, C_MAX_US)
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
	_bruecke.zwischenstand_schreiben_in_scheiben(T, fork.platz_abschnitte(), kopf, C_MAX_US)
	while _bruecke.kodieren_offen() and aufrufe < 2000:
		aufrufe += 1
		_bruecke.kodieren_scheibe(_sz.scheibe, 0)
	assert_bool(_adapter.hat_schluessel(AdapterFormat.STORE_PLAETZE, schluessel)).is_true()
	_bruecke.zwischenstand_loeschen(T)
	assert_bool(_adapter.hat_schluessel(AdapterFormat.STORE_PLAETZE, schluessel)).is_false()


# ADR-0015 Regel 9 über das echte Format: Ein wartendes Spielerkommando (fällig nach t_z) steht im Datensatz. Schreiben
# über den echten Schreiber, Laden über Pipeline und echten Decoder; der Fork daraus trägt das Kommando, die Verwaltung
# startet den Auftrag, und bis zum Fensterende liefert er dieselbe Prüfsumme wie der eingefrorene Fork ohne Neuladen.
func test_wartendes_kommando_ueberlebt_lwss_rundreise_mit_gleicher_pruefsumme_am_fensterende() -> void:
	_kommando_senden()
	_v.besuch_log_beginn = 1
	var eingefroren: KernFork = KernFork.erzeugen(&"zwischenstand", KernFork.KEIN_ERSATZ, _v)
	assert_int(eingefroren.wartende_kommandos_baum().size()).is_equal(1)
	assert_int(eingefroren.kommandos_pruefsumme()).is_not_equal(-1)
	var verwaltung: KontrollVerwaltung = _verwaltung_mit_auftrag(eingefroren)
	var stand: LadeStand = _rundreise(eingefroren, eingefroren, verwaltung)
	var geladen: LadeStand = stand.zwischenstand_lesen.call(stand.zwischenstaende[T]) as LadeStand
	assert_object(geladen).is_not_null()
	assert_int(geladen.wartende_kommandos.size()).is_equal(1)
	assert_int(geladen.besuch_log_beginn).is_equal(1)
	var neuer_fork: KernFork = KernFork.aus_stand(geladen, _v)
	assert_int(neuer_fork.kommandos_pruefsumme()).is_equal(eingefroren.kommandos_pruefsumme())
	assert_int(neuer_fork.zustand_pruefsumme()).is_equal(eingefroren.zustand_pruefsumme())
	# Die Verwaltung aus dem Platz vergleicht den Abdruck mit Kommando und startet den Auftrag.
	var neu: KontrollVerwaltung = _verwaltung_laden(stand)
	assert_object(neu.versuch_starten(T, 1, _v.log)).is_not_null()
	assert_int(_nachweis.nicht_ermittelt_aufrufe.size()).is_equal(0)
	assert_int(_zaehler.wert).is_equal(0)
	# Der Live-Verlauf rechnet das Kommando nie: Der geladene Fork bekommt es nur aus dem Datensatz.
	_v.lauf.kommandos_leeren()
	var zwilling: KernFork = KernFork.erzeugen(&"kontrolle", KernFork.KEIN_ERSATZ, eingefroren.als_verlauf())
	zwilling.bis(T + 50)
	neuer_fork.bis(T + 50)
	assert_int((neuer_fork.systeme()[0] as Aktor).zustandswert).is_equal(1)
	assert_int(neuer_fork.zustand_pruefsumme()).is_equal(zwilling.zustand_pruefsumme())
	assert_int(neuer_fork.fehler_wert()).is_equal(zwilling.fehler_wert())


# Gegenprobe über das echte Format: Der Datensatz trägt das wartende Kommando nicht (geschrieben aus einem Fork ohne
# Kommando), die Verwaltung hält den Abdruck mit Kommando. Der Kommando-Abdruck weicht ab, der Auftrag endet mit
# `zwischenstand_fehlt`.
func test_fehlendes_wartendes_kommando_im_lwss_datensatz_beendet_auftrag_mit_zwischenstand_fehlt() -> void:
	_kommando_senden()
	var eingefroren: KernFork = KernFork.erzeugen(&"zwischenstand", KernFork.KEIN_ERSATZ, _v)
	_v.lauf.kommandos_leeren()
	var ohne_kommando: KernFork = KernFork.erzeugen(&"zwischenstand", KernFork.KEIN_ERSATZ, _v)
	assert_int(ohne_kommando.wartende_kommandos_baum().size()).is_equal(0)
	var verwaltung: KontrollVerwaltung = _verwaltung_mit_auftrag(eingefroren)
	var stand: LadeStand = _rundreise(ohne_kommando, eingefroren, verwaltung)
	var geladen: LadeStand = stand.zwischenstand_lesen.call(stand.zwischenstaende[T]) as LadeStand
	assert_int(geladen.wartende_kommandos.size()).is_equal(0)
	assert_int(KernFork.aus_stand(geladen, _v).kommandos_pruefsumme()).is_not_equal(eingefroren.kommandos_pruefsumme())
	var neu: KontrollVerwaltung = _verwaltung_laden(stand)
	assert_object(neu.versuch_starten(T, 1, _v.log)).is_null()
	assert_int(_nachweis.nicht_ermittelt_aufrufe.size()).is_equal(1)
	assert_that(_nachweis.nicht_ermittelt_aufrufe[0]["grund"]).is_equal(KontrollVerwaltung.GRUND_ZWISCHENSTAND_FEHLT)


# Lese-Pfad der Migration (Schritt 5) für einen Datensatz: `AbschnittMigration._kern` reicht den Abschnitt `kern` mit
# angehängten `kommandos` und `besuch_log_beginn` unverändert durch; ein beschädigtes Anhängsel scheitert.
func test_migration_reicht_kern_mit_kommandos_und_besuch_log_beginn_durch() -> void:
	_kommando_senden()
	_v.besuch_log_beginn = 1
	var fork: KernFork = KernFork.erzeugen(&"zwischenstand", KernFork.KEIN_ERSATZ, _v)
	var abschnitte: Dictionary = fork.platz_abschnitte()
	var liste: Array[AbschnittMigration.Fachabschnitt] = _fachabschnitte()
	var platz: LadePipeline.GelesenerPlatz = LadePipeline.platz_pruefen(&"zwischenstand", _platz_bytes(abschnitte))
	assert_object(platz).is_not_null()
	var migration: AbschnittMigration.Ergebnis = AbschnittMigration.ausfuehren(platz, liste, {})
	assert_int(migration.status).is_equal(AbschnittMigration.Status.OK)
	var kern_wert: Array = migration.abschnitte[KernAbschnitt.SCHLUESSEL] as Array
	assert_array(kern_wert).is_equal(abschnitte[String(KernAbschnitt.SCHLUESSEL)] as Array)
	var kern: KernAbschnitt = KernAbschnitt.lesen(kern_wert)
	assert_object(kern).is_not_null()
	assert_array(kern.kommandos).is_equal(fork.wartende_kommandos_baum())
	assert_int(kern.besuch_log_beginn).is_equal(1)
	# Beschädigt: `besuch_log_beginn` ist kein Ganzzahlwert mehr -> MIGRATION_GESCHEITERT, nichts geladen.
	var kaputt: Array = (abschnitte[String(KernAbschnitt.SCHLUESSEL)] as Array).duplicate(true)
	kaputt[kaputt.size() - 1] = "eins"
	abschnitte[String(KernAbschnitt.SCHLUESSEL)] = kaputt
	var platz_kaputt: LadePipeline.GelesenerPlatz = LadePipeline.platz_pruefen(&"zwischenstand", _platz_bytes(abschnitte))
	assert_object(platz_kaputt).is_not_null()
	var gescheitert: AbschnittMigration.Ergebnis = AbschnittMigration.ausfuehren(platz_kaputt, liste, {})
	assert_int(gescheitert.status).is_equal(AbschnittMigration.Status.MIGRATION_GESCHEITERT)
	assert_bool(gescheitert.abschnitte.is_empty()).is_true()


# Ein angenommenes Spielerkommando (Eingriff) im Fenster bis T + 50. Die Nutzdaten tragen 1 statt `true`: Der Wertbaum
# kennt keinen Wahrheitswert, ein `true` ließe das Kodieren des Datensatzes (wie des Journals) scheitern.
func _kommando_senden() -> void:
	var k: Kommando = Kommando.new()
	k.art = ART_AKTION
	k.besitzer = KommandoDienst.BESITZER_SPIELER
	k.zeitstempel = T + 10
	k.nutzdaten[KommandoDienst.NUTZ_EINGRIFF] = 1
	assert_bool(_dienst.kommando_senden(k).angenommen).is_true()


# Verwaltung mit dem Zwischenstand (Abdruck aus [param fork]) und einem offenen Auftrag bis T + 50.
func _verwaltung_mit_auftrag(fork: KernFork) -> KontrollVerwaltung:
	var verwaltung: KontrollVerwaltung = KontrollVerwaltung.new(2, 3, _nachweis)
	verwaltung.zwischenstand_anlegen(fork, 0)
	var auftrag: KontrollAuftrag = KontrollAuftrag.new()
	auftrag.t_z = T
	auftrag.eingriff_id = 1
	auftrag.kommando_art = ART_AKTION
	verwaltung.auftrag_ablegen(auftrag)
	verwaltung.halte_setzen(T, T + 50, -1)
	return verwaltung


# Schreibt den Datensatz aus [param datensatz] über den echten Schreiber, legt Platz A mit Kern aus
# [param platz_fork] und der Verwaltung ab und lädt ihn über Pipeline und echten Decoder.
func _rundreise(datensatz: KernFork, platz_fork: KernFork, verwaltung: KontrollVerwaltung) -> LadeStand:
	var kopf: PlatzKopf = PlatzKopf.new()
	kopf.spielzeit_s = T
	kopf.regeldaten_version = _sz.regeln.version()
	assert_int(_bruecke.zwischenstand_schreiben_in_scheiben(T, datensatz.platz_abschnitte(), kopf, C_MAX_US)).is_greater(0)
	var aufrufe: int = 0
	while _bruecke.kodieren_offen() and aufrufe < 100000:
		aufrufe += 1
		_bruecke.kodieren_scheibe(_sz.scheibe, 0)
	assert_bool(_bruecke.kodieren_offen()).is_false()
	_platz_ablegen(platz_fork, verwaltung)
	var liste: Array[AbschnittMigration.Fachabschnitt] = _fachabschnitte()
	var pipeline: LadePipeline = _spielstand.lade_pipeline_bauen(_adapter, RegeldatenPruefer.new())
	pipeline.abschnitte_setzen(liste, {})
	pipeline.starten()
	var ergebnis: LadePipeline.Ergebnis = pipeline.ergebnis()
	assert_int(ergebnis.status).is_equal(LadePipeline.Status.GEWAEHLT)
	var stand: LadeStand = _spielstand.lade_stand_bauen(ergebnis, liste)
	assert_array(stand.zwischenstaende.keys()).is_equal([T])
	return stand


func _verwaltung_laden(stand: LadeStand) -> KontrollVerwaltung:
	var neu: KontrollVerwaltung = KontrollVerwaltung.new(2, 3, _nachweis)
	neu.laden_vorbereiten(stand.zwischenstand_lesen, _v, FehlerPort.new(_zaehler), stand.log_beginn)
	neu.verwaltung_laden(stand.fenster_kontrolle, stand.zwischenstaende, stand.kontroll_versuche)
	return neu


func _fachabschnitte() -> Array[AbschnittMigration.Fachabschnitt]:
	var liste: Array[AbschnittMigration.Fachabschnitt] = []
	for modul: Fachsystem in _module:
		liste.append(HostLaden.ModulAbschnitt.new(modul))
	return liste


func _platz_bytes(abschnitte: Dictionary) -> PackedByteArray:
	var kopf: PlatzFormat.Kopf = PlatzFormat.Kopf.new()
	kopf.schema_version = 1
	kopf.regeldaten_version = _sz.regeln.version()
	kopf.generation = 1
	kopf.sicherungsnummer = 1
	kopf.spielzeit = T
	return PlatzFormat.bauen(kopf, PlatzVersionen.platz_bauen(abschnitte, _module), _sz.uhr).bytes
