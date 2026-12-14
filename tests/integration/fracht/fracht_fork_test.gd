## Fracht Story 026 AC-B1: Der Fork zieht aus einer eigenen, gleich geseedeten Quelle statt aus der des
## Hauptverlaufs. Belegt: gleiche Indexfolge wie der Hauptverlauf, gleiche Ergebnisse nach Freigabe des
## Hauptverlaufs, Fehlermeldung bei geteilter und freigegebener Callable-Quelle, Fehler bei einem Ergebnis,
## das keine Ganzzahl ist.
extends GdUnitTestSuite

const T0: int = 1794096000 - (1794096000 % 86400)
const T_FORK: int = T0 + 43200
const T_ENDE: int = T_FORK + 86400
const LINIE_START: int = 8388608
const HAMBURG: int = 1


func _fracht_mit_quelle(quelle: ZwStubQuelle) -> Fracht:
	var fracht: Fracht = Fracht.new(KernEinstellungen.new(), RegeldatenR0.regeldaten())
	fracht.zufall_quelle_setzen(quelle)
	var regionen: Dictionary[int, int] = {}
	for h: int in FnWelt12.haefen():
		regionen[h] = FnWelt12.region(h)
	fracht.regionen_setzen(regionen)
	return fracht


# Lauf bis T_FORK mit der Quelle als Objekt; die Schlange bleibt in der Hand des Verlaufs.
func _verlauf() -> FrachtVerlauf:
	var v: FrachtVerlauf = FrachtVerlauf.new()
	v.fracht = _fracht_mit_quelle(ZwStubQuelle.new())
	var reg: FrachtRegister = FrachtRegister.new()
	reg.zeit = T0
	v.fracht.startzustand_anlegen(Gruendung.new(), reg)
	v.fracht.api().linie_angelegt(LINIE_START)
	v.fracht.api().linie_bedient(LINIE_START, true)
	v.fracht.api().nachfrage_faktor(HAMBURG, 1500, 172800)
	v.lauf = EreignisLauf.new(v.schlange, Spielzeit.new(T0), v.fehler, [v.fracht], 7000)
	v.einreihen()
	_weiter(v, T_FORK, T0)
	return v


func _weiter(w: FrachtVerlauf, bis_s: int, ab_s: int) -> void:
	for t: int in range(ab_s + 1, bis_s + 1):
		if w.lauf.bis(t) > 0:
			w.einreihen()


func _fortsetzen(fracht: Fracht, schlange: EreignisWarteschlange) -> FrachtVerlauf:
	var w: FrachtVerlauf = FrachtVerlauf.new()
	w.fracht = fracht
	w.lauf = EreignisLauf.new(schlange.duplizieren(), Spielzeit.new(T_FORK), w.fehler, [fracht], 7000)
	for e: Ereignis in fracht.geplante_ereignisse():
		w.geplant["%s/%d/%d" % [e.art, e.quelle, e.zeit]] = true
	return w


func _abschnitt(fracht: Fracht) -> Array:
	var s: AbschnittSchreiber = AbschnittSchreiber.new()
	s.schluessel = fracht.schluessel()
	s.version = fracht.version()
	fracht.abschnitt_schreiben(s)
	return s.werte()


# AC-B1: eigene Quelle, gleiche Indexfolge wie der Hauptverlauf.
func test_b1_fork_zieht_aus_eigener_quelle_mit_gleicher_indexfolge() -> void:
	var v: FrachtVerlauf = _verlauf()
	var haupt_quelle: ZwStubQuelle = v.fracht.zufall_quelle() as ZwStubQuelle
	var kopie: Fracht = v.fracht.kopieren() as Fracht
	var fork_quelle: ZwStubQuelle = kopie.zufall_quelle() as ZwStubQuelle
	assert_object(fork_quelle).is_not_null()
	assert_bool(fork_quelle == haupt_quelle).is_false()
	var fork: FrachtVerlauf = _fortsetzen(kopie, v.schlange)
	var haupt: FrachtVerlauf = _fortsetzen(v.fracht, v.schlange)
	var vorher: int = fork_quelle.stub.protokoll.size()
	assert_int(vorher).is_equal(haupt_quelle.stub.protokoll.size())
	_weiter(fork, T_ENDE, T_FORK)
	_weiter(haupt, T_ENDE, T_FORK)
	assert_int(fork_quelle.stub.protokoll.size()).is_greater(vorher)
	assert_array(fork_quelle.stub.protokoll).is_equal(haupt_quelle.stub.protokoll)
	assert_array(_abschnitt(kopie)).is_equal(_abschnitt(v.fracht))


# AC-B1: Nach Freigabe des Hauptverlaufs liefert der Fork dieselben Ergebnisse wie ein Lauf ohne Fork.
func test_b1_fork_liefert_nach_freigabe_des_hauptverlaufs_gleiche_ergebnisse() -> void:
	var referenz: FrachtVerlauf = _verlauf()
	var haupt: FrachtVerlauf = _fortsetzen(referenz.fracht, referenz.schlange)
	_weiter(haupt, T_ENDE, T_FORK)
	var erwartet: Array = _abschnitt(referenz.fracht)
	var frei: FrachtVerlauf = _verlauf()
	var kopie: Fracht = frei.fracht.kopieren() as Fracht
	var schlange: EreignisWarteschlange = frei.schlange.duplizieren()
	frei = null
	var fork: FrachtVerlauf = _fortsetzen(kopie, schlange)
	_weiter(fork, T_ENDE, T_FORK)
	assert_int(fork.fehler.wert).is_equal(0)
	assert_array(_abschnitt(kopie)).is_equal(erwartet)


# AC-B1: Geteiltes Callable auf eine freigegebene Quelle wird gemeldet, nicht still als 0 gezogen.
func test_b1_freigegebene_callable_quelle_meldet_fehler() -> void:
	var stub: ZwStub = ZwStub.new()
	var fracht: Fracht = Fracht.new(KernEinstellungen.new(), RegeldatenR0.regeldaten())
	fracht.zufall_setzen(stub.zufall_wert)
	var port: FehlerPort = FehlerPort.new()
	fracht.fehler_port_setzen(port)
	var ereignis: Ereignis = Ereignis.new()
	ereignis.art = Fracht.EREIGNIS_FRACHT_ENTSTEHT
	ereignis.quelle = HAMBURG
	ereignis.zeit = T_FORK
	stub = null
	fracht.ereignis_behandeln(ereignis)
	assert_int(port.wert()).is_greater(0)


# AC-B1: Ein Ergebnis, das keine Ganzzahl ist, wird erkannt (nicht als int(null) = 0 gezogen).
func test_b1_zufall_ohne_ganzzahl_wird_erkannt() -> void:
	var fracht: Fracht = Fracht.new(KernEinstellungen.new(), RegeldatenR0.regeldaten())
	var port: FehlerPort = FehlerPort.new()
	fracht.fehler_port_setzen(port)
	fracht.zufall_setzen(func(_q: int, _a: int, _i: int) -> Variant: return null)
	var reg: FrachtRegister = FrachtRegister.new()
	reg.zeit = T0
	fracht.startzustand_anlegen(Gruendung.new(), reg)
	assert_int(port.wert()).is_greater(0)
	assert_str(String(port.erste_art())).is_equal(String(Fracht.FEHLER_ZUFALL_KEINE_GANZZAHL))
