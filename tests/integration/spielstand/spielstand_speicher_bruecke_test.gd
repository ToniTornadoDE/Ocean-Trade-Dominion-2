## Story simulationskern/025 AC-B3: Die Produktions-Brücke [SpeicherBruecke] baut die Platz-Abschnitte über
## [method PlatzVersionen.platz_bauen]; der erste Platz einer neuen Welt trägt `kern` mit [constant KernAbschnitt.VERSION].
extends GdUnitTestSuite

const SCHLUESSEL_KOMMANDOS: StringName = &"wirtschaft"
const FRIST_MS: int = 5000

var _sz: SzFabrik.SzAufbau
var _kern: Kern
var _adapter: FakeAdapter
var _spielstand: Spielstand
var _bruecke: SpeicherBruecke
var _antworten: Array[StringName] = []


func before_test() -> void:
	_sz = SzFabrik.sz_bauen()
	_adapter = FakeAdapter.new()
	_spielstand = Spielstand.new()
	_antworten = []
	var gruendung: SpielstandGruendung = SpielstandGruendung.new(_spielstand, _adapter, _sz.uhr, FRIST_MS,
			SicherungRegeln.UNGUELTIG, SicherungRegeln.UNGUELTIG)
	_bruecke = SpeicherBruecke.new(_spielstand, gruendung, func() -> Array[Fachsystem]:
		return _kern.module_in_ordnung())
	_bruecke.welt_angelegt.connect(func(_id: int, antwort: StringName) -> void: _antworten.append(antwort))
	_kern = Kern.new(_sz.uhr, _sz.scheibe, _bruecke, _sz.regeln, null, KernEinstellungen.new())
	var klasse_b: Dictionary = SzFabrik.klasse_b_lesen(SzFabrik.KERN_REGELN)
	_kern.rueckstand_max_setzen(klasse_b[&"live_rueckstand_max_s"] as int)
	_kern.ereignisse_je_sekunde_setzen(7000)
	var vorgaben: Dictionary = {_sz.termine.schluessel(): _sz.termine, _sz.ki.schluessel(): _sz.ki,
			SCHLUESSEL_KOMMANDOS: TestSystemKommandos.new(SCHLUESSEL_KOMMANDOS)}
	for system: Fachsystem in TestsystemeFabrik.testsysteme_alle(vorgaben):
		_kern.modul_registrieren(system)
	assert_bool(_kern.starten()).is_true()


func _gruendung() -> Gruendung:
	var g: Gruendung = Gruendung.new()
	g.name = "Nordsee Linie"
	g.hausfarbe = &"blau"
	g.heimathafen = 3
	g.welt_seed = 11
	return g


func test_erster_platz_einer_neuen_welt_traegt_kern_mit_der_build_version() -> void:
	assert_int(_kern.welt_gruenden(_gruendung())).is_greater(0)
	_adapter.vorruecken(10000)
	assert_array(_antworten).is_equal([&"ok"])
	var platz: Dictionary = _bruecke.zuletzt_gebaut()
	assert_bool(platz.has("kern")).is_true()
	assert_int((platz["kern"] as PlatzFormat.Abschnitt).version).is_equal(KernAbschnitt.VERSION)
	for modul: Fachsystem in _kern.module_in_ordnung():
		assert_int((platz[String(modul.schluessel())] as PlatzFormat.Abschnitt).version).is_equal(modul.version())
	# Der Platz liegt als gültiger Block im Speicher.
	var block: PackedByteArray = _adapter.wert_lesen(AdapterFormat.STORE_PLAETZE, "A".to_utf8_buffer())
	assert_object(LadePipeline.platz_pruefen(&"A", block)).is_not_null()


func test_bruecke_ohne_gruendung_und_ohne_schreiber_liefert_minus_eins() -> void:
	var leer: SpeicherBruecke = SpeicherBruecke.new(Spielstand.new(), null, Callable())
	assert_int(leer.welt_anlegen({}, PlatzKopf.new())).is_equal(-1)
	assert_int(leer.platz_schreiben({}, PlatzKopf.new())).is_equal(-1)
	assert_bool(leer.schreibt()).is_false()
