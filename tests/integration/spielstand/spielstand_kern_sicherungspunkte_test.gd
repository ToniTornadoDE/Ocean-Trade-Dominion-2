## Story 032: Sicherungspunkte des echten Kerns (Spielstand AC-17, AC-18; ADR-0003 §6, ADR-0002 §6).
## Kern, Fake-Uhr `U` und Fake-Sichtbarkeit `V` laufen über einen Port auf den echten [PlatzSchreiber]
## und den [FakeAdapter] (`FS`). Das Nachholen schreibt über den Kern; Host und Spielstand rufen den Port nicht.
extends GdUnitTestSuite

const SICHERUNG_S: int = 30
const SCHRITT_MS: int = 30000
const T0_MS: int = 1000000
const ART_ZUG: StringName = &"test_zug"


## Ein Terminsystem, das bei jedem Ereignis die sichtbare Zeit um [member schritt_ms] weiterrückt.
class ZeitTermine extends TestSystemTermine:
	var weiter: Callable = Callable()

	func ereignis_behandeln(ereignis: Ereignis) -> void:
		super.ereignis_behandeln(ereignis)
		if weiter.is_valid():
			weiter.call()


## Port auf den [PlatzSchreiber]; zählt Plätze und Kleinschreiben.
class SpielstandPort extends SpeicherPort:
	var schreiber: PlatzSchreiber
	var versionen: Dictionary = {}
	var platz_aufrufe: int = 0
	var klein_aufrufe: int = 0
	var lade_ergebnis: LadeErgebnis = null

	func laden_starten(_regeln: Regeldaten) -> void:
		geladen.emit(lade_ergebnis)

	func platz_schreiben(abschnitte: Dictionary, kopf: PlatzKopf) -> int:
		platz_aufrufe += 1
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
		return schreiber.schreibt()

	func generation() -> int:
		return 1

	func welt_anlegen(_abschnitte: Dictionary, _kopf: PlatzKopf) -> int:
		return 7


var _sz: SzFabrik.SzAufbau
var _kern: Kern
var _port: SpielstandPort
var _adapter: FakeAdapter
var _spielstand: Spielstand
var _termine: ZeitTermine
var _sicht: FakeSichtbarkeit
var _ms: int = 0


func _bauen(ereignis_zeiten: Array[int], sicherung_s: int) -> void:
	_sz = SzFabrik.sz_bauen()
	_adapter = FakeAdapter.new()
	_spielstand = Spielstand.new()
	_port = SpielstandPort.new()
	_ms = T0_MS
	_kern = Kern.new(_sz.uhr, _sz.scheibe, _port, _sz.regeln, null, KernEinstellungen.new())
	_kern.rueckstand_max_setzen(10)
	_kern.nachhol_sicherung_setzen(sicherung_s)
	_kern.ereignisse_je_sekunde_setzen(7000)
	_termine = ZeitTermine.new(&"ereignisse", ART_ZUG, ereignis_zeiten)
	_termine.weiter = func() -> void:
		_ms += SCHRITT_MS
		_kern.sichtbare_zeit_setzen(_ms)
	var vorgaben: Dictionary = {_termine.schluessel(): _termine}
	for system: Fachsystem in TestsystemeFabrik.testsysteme_alle(vorgaben):
		_kern.modul_registrieren(system)
	assert_bool(_kern.starten()).is_true()
	for schreiber: AbschnittSchreiber in _kern.abschnitte_schreiben():
		_port.versionen[String(schreiber.schluessel)] = schreiber.version
	_port.schreiber = _spielstand.platz_schreiber_bauen(_adapter, _sz.uhr, 5000, 1,
			SicherungRegeln.UNGUELTIG, SicherungRegeln.UNGUELTIG)
	_port.schreiber.geschrieben.connect(func(id: int, e: StringName) -> void: _port.geschrieben.emit(id, e))
	_sicht = FakeSichtbarkeit.new(_kern.sichtbarkeit_setzen)
	_kern.sichtbare_zeit_setzen(_ms)


func _ereignisse_planen(zeiten: Array[int]) -> void:
	var phase: int = _sz.phasen[ART_ZUG] as int
	for ereignis: Ereignis in _termine.geplante_ereignisse():
		assert_bool(_kern.warteschlange().planen(ereignis, phase, Fehlerzaehler.new())).is_true()


func _plaetze() -> int:
	var n: int = 0
	for e: FakeAdapter.ProtokollEintrag in _adapter.protokoll():
		if e.art == FakeAdapter.ART_SCHREIBEN:
			n += 1
	return n


func _in_nachholen(abwesend_s: int) -> void:
	_sz.uhr.vorwaerts(abwesend_s)
	_kern.zeit_pruefen()
	assert_str(_kern.zustand()).is_equal(&"nachholen")


# AC-17. Mit `frist_bild_max_ms` 100 gleich (Story simulationskern/076, AC-5): Die Kürzung gilt nur für die Speicherfristen, die
# Sicherung im Nachholen zählt die volle sichtbare Zeit.
func test_ac17_nachholen_schreibt_alle_30s_und_einmal_am_ende(bild_max_ms: int, _test_parameters := [[-1], [100]]) -> void:
	var zeiten: Array[int] = []
	for i: int in 10:
		zeiten.append(10 + i)
	_bauen(zeiten, SICHERUNG_S)
	_kern.frist_bild_max_setzen(bild_max_ms)
	_in_nachholen(10 * SICHERUNG_S + 15)
	assert_object(_kern.warteschlange()).is_not_null()
	_ereignisse_planen(zeiten)

	_kern.auf_zielzeit_vorruecken()

	assert_int(_termine.behandelt_anzahl).is_equal(10)
	assert_int(_plaetze()).is_equal(11)
	assert_str(_kern.zustand()).is_equal(&"live")


# AC-18, Teil 1: Bestätigung
func test_ac18_verstecken_startet_versuch_und_t_platz_ok_folgt_der_bestaetigung() -> void:
	_bauen([], SICHERUNG_S)
	_in_nachholen(100)
	var id: int = _port.schreiber.naechste_auftrag_id()
	_adapter.plan_setzen(id, FakeAdapter.Fehlerplan.neu(FakeAdapter.Modus.SCHWEIGEN))

	_sicht.versteckt_melden()

	assert_int(_port.platz_aufrufe).is_equal(1)
	assert_int(_kern.t_platz_ok_s()).is_equal(0)
	assert_str(_kern.zustand()).is_equal(&"pausiert")
	assert_bool(_adapter.schweigen_beenden(id, true)).is_true()
	assert_int(_kern.t_platz_ok_s()).is_equal(_sz.uhr.jetzt_s())
	assert_bool(_kern.platz_nachzusichern()).is_false()
	assert_bool(_kern.laden().nicht_gesichert()).is_false()


# AC-18, Teil 2: ohne Bestätigung am ersten Ereignisrand nach dem Zeigen
func test_ac18_ohne_bestaetigung_schreibt_der_kern_am_ersten_ereignisrand() -> void:
	var zeiten: Array[int] = [200]
	_bauen(zeiten, 0)
	_in_nachholen(100)
	_adapter.plan_setzen(_port.schreiber.naechste_auftrag_id(),
			FakeAdapter.Fehlerplan.neu(FakeAdapter.Modus.ONERROR))
	_sicht.versteckt_melden()
	assert_int(_kern.t_platz_ok_s()).is_equal(0)
	assert_bool(_kern.platz_nachzusichern()).is_true()
	assert_bool(_kern.laden().nicht_gesichert()).is_true()
	assert_int(_plaetze()).is_equal(1)

	_sz.uhr.vorwaerts(150)
	_sicht.sichtbar_melden()
	_ereignisse_planen(zeiten)
	_kern.sichtbare_zeit_setzen(_ms + 1)
	_ms += 1
	assert_int(_port.platz_aufrufe).is_equal(1)
	_kern.auf_zielzeit_vorruecken()

	assert_int(_port.platz_aufrufe).is_equal(2)
	assert_int(_plaetze()).is_equal(2)
	assert_int(_kern.t_platz_ok_s()).is_equal(_sz.uhr.jetzt_s())
	assert_bool(_kern.platz_nachzusichern()).is_false()
	assert_bool(_kern.laden().nicht_gesichert()).is_false()


func _laden_mit_code(code: StringName) -> void:
	var e: LadeErgebnis = LadeErgebnis.new()
	e.code = code
	_port.lade_ergebnis = e
	_kern.laden_starten(func() -> LadeStand: return null)


# AC-B1
func test_acb1_l11_sperrt_die_gruendung_ueber_den_echten_kern() -> void:
	_bauen([], SICHERUNG_S)

	_laden_mit_code(&"L11")

	assert_int(_kern.welt_gruenden(Gruendung.new())).is_equal(-1)
	assert_str(_kern.zustand()).is_equal(&"laden")


# AC-B1, Gegenprobe: ein anderer Code sperrt nicht
func test_acb1_anderer_code_sperrt_die_gruendung_nicht() -> void:
	_bauen([], SICHERUNG_S)

	_laden_mit_code(&"L2")

	assert_int(_kern.welt_gruenden(Gruendung.new())).is_greater(0)
