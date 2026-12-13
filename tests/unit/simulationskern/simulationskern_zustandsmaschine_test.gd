## Prüft die Zustandsmaschine und die Annahme nach Zustand (Story 019; GDD Regel 13,
## States and Transitions; AC-19, AC-20, AC-24). `live_rueckstand_max_s` kommt als Text
## aus `kern_regeln.json` (Klasse B) und wird mit `Ganzzahl.lesen` gelesen.
extends GdUnitTestSuite

const FIXTURE: String = "res://tests/fixtures/simulationskern/kern_regeln.json"
const T: int = 100
const ART_EREIGNIS: StringName = &"test_zug"
const PHASE: int = 40
const ALLE: Array[StringName] = [&"laden", &"nachholen", &"live", &"pausiert"]

var _schlange: EreignisWarteschlange
var _zeit: Spielzeit
var _fehler: Fehlerzaehler
var _besitz: Besitz
var _log: KommandoLog
var _termine: TestSystemTermine
var _kommandos: TestSystemKommandos
var _lauf: EreignisLauf
var _maschine: KernZustand
var _status: KernStatus
var _uhr: FakeUhr
var _max_s: int


func before_test() -> void:
	var daten: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(FIXTURE))
	var gelesen: GanzzahlErgebnis = Ganzzahl.lesen(daten["klasse_b"]["live_rueckstand_max_s"])
	assert_bool(gelesen.ok).is_true()
	_max_s = gelesen.wert
	_schlange = EreignisWarteschlange.new()
	_zeit = Spielzeit.new(T)
	_fehler = Fehlerzaehler.new()
	_besitz = Besitz.new()
	_log = KommandoLog.new()
	_uhr = FakeUhr.new(T)
	var zeiten: Array[int] = [T + 3]
	_termine = TestSystemTermine.new(&"wirtschaft", ART_EREIGNIS, zeiten)
	_kommandos = TestSystemKommandos.new(&"investitionen")
	var systeme: Array[Fachsystem] = [_termine, _kommandos]
	_lauf = EreignisLauf.new(_schlange, _zeit, _fehler, systeme, 7000)
	for ereignis: Ereignis in _termine.geplante_ereignisse():
		assert_bool(_lauf.ereignis_planen(ereignis, PHASE)).is_true()
	_status = KernStatus.new()
	_maschine = KernZustand.new(_status)
	_dienst_bauen(systeme)


var _dienst: KommandoDienst


func _dienst_bauen(systeme: Array[Fachsystem]) -> void:
	_dienst = KommandoDienst.new(systeme, _lauf, _zeit, _besitz, _log, _fehler, _maschine, _uhr, _max_s)


func _kommando(besitzer: int) -> Kommando:
	var kommando: Kommando = Kommando.new()
	kommando.art = TestSystemKommandos.ART_B
	kommando.besitzer = besitzer
	return kommando


func _in_zustand(ziel: StringName) -> void:
	if ziel == &"laden":
		return
	_maschine.geladen()
	if ziel == &"nachholen":
		return
	_maschine.uhr_erreicht()
	if ziel == &"pausiert":
		_maschine.verstecken()


func _stand() -> Array:
	var schreiber: AbschnittSchreiber = AbschnittSchreiber.new()
	_besitz.abschnitt_schreiben(schreiber)
	return [schreiber.werte().duplicate(true), _schlange.groesse(), _log.groesse(), _fehler.wert,
			_log.naechster_index()]


# --- AC-19 ---

func test_annahme_nach_zustand_fuer_spieler_und_ki() -> void:
	# AC-19
	for zustand: StringName in ALLE:
		before_test()
		_in_zustand(zustand)
		assert_str(String(_maschine.zustand())).is_equal(String(zustand))
		var vorher: Array = _stand()

		var spieler: PruefErgebnis = _dienst.kommando_senden(_kommando(1))
		var ki_pruefung: PruefErgebnis = _dienst.kommando_pruefen(_kommando(2))

		assert_bool(spieler.angenommen).is_equal(zustand == &"live")
		if zustand != &"live":
			assert_str(String(spieler.grund)).is_equal("nicht_live")
			assert_array(_stand()).is_equal(vorher)
		assert_bool(ki_pruefung.angenommen).is_equal(zustand == &"nachholen" or zustand == &"live")
		if not ki_pruefung.angenommen:
			assert_str(String(ki_pruefung.grund)).is_equal("nicht_live")


func test_ablehnung_nicht_live_laesst_keinen_zustand_zurueck() -> void:
	# AC-19: ohne Vormerkung
	_in_zustand(&"nachholen")
	var vorher: Array = _stand()

	var ergebnis: PruefErgebnis = _dienst.kommando_senden(_kommando(1))

	assert_bool(ergebnis.angenommen).is_false()
	assert_array(_stand()).is_equal(vorher)
	assert_int(_dienst.kommando_senden(_kommando(2)).log_index).is_equal(0)


# --- AC-20 ---

func test_rueckstand_gleich_max_laesst_ereignisse_laufen_und_kommando_wirkt_spaeter() -> void:
	# AC-20
	_in_zustand(&"live")
	_uhr.setzen(T + _max_s)

	var ergebnis: PruefErgebnis = _dienst.kommando_senden(_kommando(1))

	assert_bool(ergebnis.angenommen).is_true()
	assert_int(_termine.behandelt_anzahl).is_equal(1)
	assert_int(_zeit.sekunden()).is_equal(T + _max_s)
	assert_int(_log.eintrag(ergebnis.log_index).zeitstempel).is_equal(T + _max_s)
	_lauf.bis(T + _max_s)
	assert_int(_kommandos.angewendet_anzahl).is_equal(1)
	assert_str(String(_maschine.zustand())).is_equal("live")


func test_rueckstand_ueber_max_wechselt_nach_nachholen_und_lehnt_ab() -> void:
	# AC-20
	_in_zustand(&"live")
	_uhr.setzen(T + _max_s + 1)
	var vorher: Array = _stand()

	var ergebnis: PruefErgebnis = _dienst.kommando_senden(_kommando(1))

	assert_bool(ergebnis.angenommen).is_false()
	assert_str(String(ergebnis.grund)).is_equal("nicht_live")
	assert_str(String(_maschine.zustand())).is_equal("nachholen")
	assert_int(_termine.behandelt_anzahl).is_equal(0)
	assert_int(_zeit.sekunden()).is_equal(T)
	assert_array(_stand()).is_equal(vorher)


func test_pruefen_ohne_wirkung_bei_grossem_rueckstand() -> void:
	# AC-20: kommando_pruefen wechselt den Zustand nicht
	_in_zustand(&"live")
	_uhr.setzen(T + _max_s + 1)

	var ergebnis: PruefErgebnis = _dienst.kommando_pruefen(_kommando(1))

	assert_str(String(ergebnis.grund)).is_equal("nicht_live")
	assert_str(String(_maschine.zustand())).is_equal("live")


# --- Übergänge ---

func test_uebergaenge_ausserhalb_der_tabelle_sind_wirkungslos() -> void:
	assert_bool(_maschine.uhr_erreicht()).is_false()
	assert_bool(_maschine.verstecken()).is_false()
	assert_bool(_maschine.zeigen()).is_false()
	assert_str(String(_status.zustand)).is_equal("laden")
	assert_bool(_maschine.geladen()).is_true()
	assert_bool(_maschine.geladen()).is_false()


# --- AC-24 ---

func test_kern_folgt_uhr_rueckstand_verstecken_und_zeigen() -> void:
	# AC-24
	var speicher: FakeSpeicher = FakeSpeicher.new()
	var kern: Kern = Kern.new(_uhr, FakeScheibe.new(), speicher, Regeldaten.new(), null, KernEinstellungen.new())
	kern.rueckstand_max_setzen(_max_s)
	kern.stand_uebernehmen(T)
	var sichtbarkeit: FakeSichtbarkeit = FakeSichtbarkeit.new(kern.sichtbarkeit_setzen)

	kern.zeit_pruefen()
	assert_str(String(kern.zustand())).is_equal("live")

	_uhr.vorwaerts(_max_s)
	kern.zeit_pruefen()
	assert_str(String(kern.zustand())).is_equal("live")
	_uhr.vorwaerts(1)
	kern.zeit_pruefen()
	assert_str(String(kern.zustand())).is_equal("nachholen")
	assert_str(String(kern.kern_status().zustand)).is_equal("nachholen")

	sichtbarkeit.versteckt_melden()
	assert_str(String(kern.zustand())).is_equal("pausiert")
	assert_int(speicher.aufrufe(FakeSpeicher.Aufruf.PLATZ)).is_equal(1)
	assert_int(speicher.aufrufe(FakeSpeicher.Aufruf.KLEIN)).is_equal(1)
	assert_int(speicher.klein_wert(&"zuletzt_aktiv")).is_equal(_uhr.jetzt_s())
	_uhr.vorwaerts(30)
	assert_bool(kern.auf_zielzeit_vorruecken()).is_false()
	assert_int(kern.spielzeit_s()).is_equal(T)

	sichtbarkeit.sichtbar_melden()
	assert_str(String(kern.zustand())).is_equal("nachholen")
	assert_int(kern.zielzeit_s()).is_equal(_uhr.jetzt_s())
	assert_bool(kern.auf_zielzeit_vorruecken()).is_true()
	kern.zeit_pruefen()
	assert_str(String(kern.zustand())).is_equal("live")


func test_verstecken_in_laden_aendert_nichts_und_schreibt_nichts() -> void:
	var speicher: FakeSpeicher = FakeSpeicher.new()
	var kern: Kern = Kern.new(_uhr, FakeScheibe.new(), speicher, Regeldaten.new(), null, KernEinstellungen.new())

	kern.sichtbarkeit_setzen(false)
	kern.sichtbarkeit_setzen(true)

	assert_str(String(kern.zustand())).is_equal("laden")
	assert_int(speicher.aufrufe(FakeSpeicher.Aufruf.PLATZ)).is_equal(0)


func test_verstecken_aus_live_schreibt_genau_einmal() -> void:
	# AC-24: zweites Verstecken im Zustand Pausiert ändert nichts und schreibt nicht erneut
	var speicher: FakeSpeicher = FakeSpeicher.new()
	var kern: Kern = Kern.new(_uhr, FakeScheibe.new(), speicher, Regeldaten.new(), null, KernEinstellungen.new())
	kern.stand_uebernehmen(T)
	kern.zeit_pruefen()
	assert_str(String(kern.zustand())).is_equal("live")

	kern.sichtbarkeit_setzen(false)
	kern.sichtbarkeit_setzen(false)

	assert_str(String(kern.zustand())).is_equal("pausiert")
	assert_int(speicher.aufrufe(FakeSpeicher.Aufruf.PLATZ)).is_equal(1)
	assert_int(speicher.aufrufe(FakeSpeicher.Aufruf.KLEIN)).is_equal(1)


func test_ungueltige_uhr_in_live_lehnt_spieler_ab_ohne_wechsel() -> void:
	# Entscheidung des Umsetzers: nicht_live, Zustand bleibt Live, KI bleibt erlaubt
	_in_zustand(&"live")
	_uhr.setzen(-1)
	var vorher: Array = _stand()

	var spieler: PruefErgebnis = _dienst.kommando_senden(_kommando(1))
	var ki: PruefErgebnis = _dienst.kommando_pruefen(_kommando(2))

	assert_str(String(spieler.grund)).is_equal("nicht_live")
	assert_str(String(_maschine.zustand())).is_equal("live")
	assert_array(_stand()).is_equal(vorher)
	assert_bool(ki.angenommen).is_true()
