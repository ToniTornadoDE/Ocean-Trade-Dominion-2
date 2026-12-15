## Prüft die Startstelle [HostStart] (host/024 AC-1, AC-3): Systeme in Systemordnung anmelden, `Kern.starten`,
## danach der Startweg. AC-2 (echte Regeldaten, alle Systeme) bleibt offen, bis die Systeme der Stellen
## identitaet, investitionen und ki sowie die Regeldaten von Liniennetz, Engpass, Schiffe und Fracht vorliegen.
extends GdUnitTestSuite

const PHASEN: Dictionary = {&"ereignis_planen": 3, &"ereignis_beginn": 4, &"ereignis_ende": 4,
		&"nachfrage_wandel": 5, &"fracht_entsteht": 10}


## Leerstub, der Häfen und Regionen aus dem Startweg festhält.
class WegStub extends TestSystemBasis:
	var haefen: Array[int] = []
	var regionen: Dictionary[int, int] = {}

	func haefen_setzen(h: Array[int]) -> void:
		haefen = h

	func regionen_setzen(r: Dictionary[int, int]) -> void:
		regionen = r


var _fehler: Array[StringName] = []


func _senke(art: StringName) -> void:
	_fehler.append(art)


func _welt() -> WeltLeser:
	var befund: LadeBefund = RegeldatenLader.new().laden(
			FileAccess.get_file_as_string("res://assets/data/regeldaten/regeldaten.json"), "", "", "")
	return befund.regeln.welt


func _ergebnis(welt: WeltLeser) -> Host.Ergebnis:
	var sz: SzFabrik.SzAufbau = SzFabrik.sz_bauen()
	var e: Host.Ergebnis = Host.Ergebnis.new()
	e.kern = Kern.new(sz.uhr, sz.scheibe, sz.speicher, Regeldaten.new(1, welt, PHASEN), null, KernEinstellungen.new())
	return e


func _systeme(ohne: StringName = &"") -> Array[Fachsystem]:
	var liste: Array[Fachsystem] = []
	for schluessel: StringName in Kern.SYSTEMORDNUNG:
		if schluessel != ohne:
			liste.append(WegStub.new(schluessel))
	return liste


func before_test() -> void:
	_fehler = []


# AC-1: Die Stelle meldet alle Systeme an, startet den Kern und ruft danach den Startweg.
func test_start_meldet_systeme_an_startet_kern_und_ruft_startweg() -> void:
	var welt: WeltLeser = _welt()
	var e: Host.Ergebnis = _ergebnis(welt)
	var systeme: Array[Fachsystem] = _systeme()
	assert_bool(HostStart.starten(e, systeme, welt, _senke)).is_true()
	assert_str(String(e.fehler)).is_empty()
	assert_int(e.kern.module_in_ordnung().size()).is_equal(Kern.SYSTEMORDNUNG.size())
	for i: int in Kern.SYSTEMORDNUNG.size():
		assert_str(String(e.kern.module_in_ordnung()[i].schluessel())).is_equal(String(Kern.SYSTEMORDNUNG[i]))
	var stub: WegStub = systeme[0] as WegStub
	assert_int(stub.haefen.size()).is_equal(welt.haefen().size())
	assert_int(stub.regionen.size()).is_equal(welt.haefen().size())
	assert_array(_fehler).is_empty()


# AC-1: Die Reihenfolge der Liste ist gleichgültig, der Kern ordnet nach der Systemordnung.
func test_start_mit_umgekehrter_liste_liefert_systemordnung() -> void:
	var welt: WeltLeser = _welt()
	var e: Host.Ergebnis = _ergebnis(welt)
	var systeme: Array[Fachsystem] = _systeme()
	systeme.reverse()
	assert_bool(HostStart.starten(e, systeme, welt, _senke)).is_true()
	assert_str(String(e.kern.module_in_ordnung()[0].schluessel())).is_equal(String(Kern.SYSTEMORDNUNG[0]))


# AC-3: Scheitert `Kern.starten` (hier: eine Stelle fehlt), meldet die Stelle den Fehler und ruft den Startweg nicht.
func test_start_scheitert_meldet_fehler_und_ruft_startweg_nicht() -> void:
	var welt: WeltLeser = _welt()
	var e: Host.Ergebnis = _ergebnis(welt)
	var systeme: Array[Fachsystem] = _systeme(&"ki")
	assert_bool(HostStart.starten(e, systeme, welt, _senke)).is_false()
	assert_str(String(e.fehler)).is_equal(String(HostStart.FEHLER_KERN_START))
	assert_array(_fehler).is_equal([HostStart.FEHLER_KERN_START])
	assert_bool(e.kern.module_in_ordnung().is_empty()).is_true()
	assert_int((systeme[0] as WegStub).haefen.size()).is_equal(0)


# AC-3: Doppelte Arten sind ebenfalls ein Startfehler des Kerns.
func test_start_mit_doppelter_stelle_scheitert() -> void:
	var welt: WeltLeser = _welt()
	var e: Host.Ergebnis = _ergebnis(welt)
	var systeme: Array[Fachsystem] = _systeme()
	systeme.append(WegStub.new(&"ki"))
	assert_bool(HostStart.starten(e, systeme, welt, _senke)).is_false()
	assert_str(String(e.fehler)).is_equal(String(HostStart.FEHLER_KERN_START))


# Ohne Weltdaten kann der Startweg nicht laufen: Fehler, kein stiller Erfolg.
func test_start_ohne_welt_meldet_fehler() -> void:
	var e: Host.Ergebnis = _ergebnis(_welt())
	assert_bool(HostStart.starten(e, _systeme(), null, _senke)).is_false()
	assert_str(String(e.fehler)).is_equal(String(HostStart.FEHLER_STARTWEG))


# Ein Start, der schon einen Fehler trägt, ruft nichts mehr.
func test_start_mit_vorhandenem_fehler_tut_nichts() -> void:
	var welt: WeltLeser = _welt()
	var e: Host.Ergebnis = _ergebnis(welt)
	e.fehler = &"daten"
	assert_bool(HostStart.starten(e, _systeme(), welt, _senke)).is_false()
	assert_str(String(e.fehler)).is_equal("daten")
	assert_bool(e.kern.module_in_ordnung().is_empty()).is_true()
	assert_array(_fehler).is_empty()
