## Fork als tiefe Zustandskopie (Story 026): AC-34 sowie die Regeltests zu Ersatz-Seed,
## Unabhängigkeit, Journal-Schutz und Halt. Die Tests zu Ersatz-Seed und Halt belegen Regel 25
## und Entscheidung 4, kein GDD-AC.
extends GdUnitTestSuite

const T: int = 100
const SEED: int = 123456
const ART_ZUG: StringName = &"test_zug"
const SCHLUESSEL_KOMMANDOS: StringName = &"wirtschaft"
const SCHLUESSEL_TERMINE: StringName = &"ereignisse"

var _v: KernFork.Verlauf
var _kommandos_system: TestSystemKommandos
var _termine: TestSystemTermine
var _dienst: KommandoDienst
var _speicher: FakeSpeicher


func before_test() -> void:
	_v = _verlauf_bauen()


func _verlauf_bauen() -> KernFork.Verlauf:
	var v: KernFork.Verlauf = KernFork.Verlauf.new()
	_kommandos_system = TestSystemKommandos.new(SCHLUESSEL_KOMMANDOS)
	var zeiten: Array[int] = [T + 10, T + 20, T + 30, T + 40]
	_termine = TestSystemTermine.new(SCHLUESSEL_TERMINE, ART_ZUG, zeiten)
	v.systeme = [_kommandos_system, _termine]
	v.schlange = EreignisWarteschlange.new()
	v.spielzeit = Spielzeit.new(T)
	v.fehler = Fehlerzaehler.new()
	v.besitz = Besitz.new()
	v.log = KommandoLog.new()
	v.zufall = ZufallZustand.new()
	v.welt_seed = SEED
	v.lauf = EreignisLauf.new(v.schlange, v.spielzeit, v.fehler, v.systeme, 100)
	for ereignis: Ereignis in _termine.geplante_ereignisse():
		assert_bool(v.lauf.ereignis_planen(ereignis, 10)).is_true()
	_dienst = KommandoDienst.new(v.systeme, v.lauf, v.spielzeit, v.besitz, v.log, v.fehler)
	_speicher = FakeSpeicher.new()
	return v


func _kommando(besitzer: int = 2) -> Kommando:
	var k: Kommando = Kommando.new()
	k.art = TestSystemKommandos.ART_B
	k.besitzer = besitzer
	return k


# Prüfsumme über die Abschnitte der Systeme plus Besitz, Zufall, Log und E des Verlaufs.
func _summe(systeme: Array[Fachsystem], besitz: Besitz, zufall: ZufallZustand, log: KommandoLog,
		fehler: Fehlerzaehler, schlange: EreignisWarteschlange, zeit: Spielzeit) -> int:
	var schreiber: Array[AbschnittSchreiber] = []
	for system: Fachsystem in systeme:
		var s: AbschnittSchreiber = AbschnittSchreiber.new()
		s.schluessel = system.schluessel()
		s.version = system.version()
		system.abschnitt_schreiben(s)
		schreiber.append(s)
	var rest: AbschnittSchreiber = AbschnittSchreiber.new()
	rest.schluessel = &"kern"
	rest.version = 1
	besitz.abschnitt_schreiben(rest)
	zufall.abschnitt_schreiben(rest)
	rest.ganzzahl(log.groesse())
	rest.ganzzahl(fehler.wert)
	rest.ganzzahl(schlange.groesse())
	rest.ganzzahl(zeit.sekunden())
	rest.liste(log.als_wertbaum())
	schreiber.append(rest)
	var ergebnis: Pruefsumme.Ergebnis = Pruefsumme.ueber_abschnitte(schreiber)
	assert_bool(ergebnis.ok).is_true()
	return ergebnis.wert


func _summe_haupt() -> int:
	return _summe(_v.systeme, _v.besitz, _v.zufall, _v.log, _v.fehler, _v.schlange, _v.spielzeit)


func _summe_fork(fork: KernFork) -> int:
	return _summe(fork.systeme(), fork.besitz(), fork.zufall_zustand(),
			fork._log, fork._fehler, fork._schlange, fork._spielzeit)


# AC-34
func test_ac34_fork_mit_ki_und_prognosekommandos_laesst_hauptverlauf_unveraendert() -> void:
	# Arrange: Vergleichslauf ohne Fork
	var vergleich: KernFork.Verlauf = _verlauf_bauen()
	var vergleich_dienst: KommandoDienst = _dienst
	assert_bool(vergleich_dienst.kommando_senden(_kommando(2)).angenommen).is_true()
	vergleich.lauf.bis(T + 50)
	var erwartet: int = _summe(vergleich.systeme, vergleich.besitz, vergleich.zufall, vergleich.log,
			vergleich.fehler, vergleich.schlange, vergleich.spielzeit)
	# Hauptverlauf mit Fork
	_v = _verlauf_bauen()
	assert_bool(_dienst.kommando_senden(_kommando(2)).angenommen).is_true()
	var log_vorher: int = _v.log.groesse()
	var fehler_vorher: int = _v.fehler.wert
	var speicher_vorher: int = _speicher.aufrufe(FakeSpeicher.Aufruf.JOURNAL)
	# Act: Fork rechnet mit KI-Kommandos, 1000 Prognose-Kommandos und steigendem E
	var fork: KernFork = KernFork.erzeugen(&"prognose", 0, _v)
	assert_bool(fork.kommandos.kommando_senden(_kommando(2)).angenommen).is_true()
	for i: int in 1000:
		assert_bool(fork.kommandos.kommando_senden(_kommando(1)).angenommen).is_true()
	var ungueltig: Ereignis = Ereignis.new()
	ungueltig.zeit = -1
	fork._lauf.ereignis_planen(ungueltig, 10)
	fork.bis(T + 50)
	assert_int(fork.fehler_wert()).is_greater(fehler_vorher)
	fork = null
	# Assert: Hauptverlauf unverändert, danach läuft die Spielzeit weiter und gleicht dem Lauf ohne Fork
	assert_int(_v.log.groesse()).is_equal(log_vorher)
	assert_int(_v.fehler.wert).is_equal(fehler_vorher)
	assert_int(_v.spielzeit.sekunden()).is_equal(T)
	assert_int(_speicher.aufrufe(FakeSpeicher.Aufruf.JOURNAL)).is_equal(speicher_vorher)
	_v.lauf.bis(T + 50)
	assert_int(_v.spielzeit.sekunden()).is_equal(T + 50)
	assert_int(_summe_haupt()).is_equal(erwartet)


func test_fork_kopie_ist_tief_aenderung_im_fork_erreicht_original_nicht_und_umgekehrt() -> void:
	assert_bool(_dienst.kommando_senden(_kommando(2)).angenommen).is_true()
	var fork: KernFork = KernFork.erzeugen(&"prognose", 0, _v)
	assert_int(_summe_fork(fork)).is_equal(_summe_haupt())
	assert_bool(fork.kommandos != _dienst).is_true()
	assert_bool(fork.systeme()[0] != _v.systeme[0]).is_true()
	assert_bool(fork._schlange != _v.schlange).is_true()
	assert_bool(fork._log != _v.log).is_true()
	# Fork ändern
	fork.kommandos.kommando_senden(_kommando(2))
	fork.bis(T + 50)
	assert_int(_v.log.groesse()).is_equal(1)
	assert_int(_v.schlange.groesse()).is_equal(5)
	assert_int(_termine.behandelt_anzahl).is_equal(0)
	# Original ändern: Fork bleibt
	var fork_summe: int = _summe_fork(fork)
	_v.lauf.bis(T + 50)
	assert_int(_summe_fork(fork)).is_equal(fork_summe)


func test_fork_und_original_rechnen_bitgleich_weiter() -> void:
	assert_bool(_dienst.kommando_senden(_kommando(2)).angenommen).is_true()
	var fork: KernFork = KernFork.erzeugen(&"kontrolle", 0, _v)
	fork.bis(T + 50)
	_v.lauf.bis(T + 50)
	assert_int(_summe_fork(fork)).is_equal(_summe_haupt())


func test_fork_log_traegt_art_als_namen() -> void:
	var fork: KernFork = KernFork.erzeugen(&"prognose", 0, _v)
	fork.kommandos.kommando_senden(_kommando(2))
	var eintraege: Array[LogEintrag] = fork.lesesichten.log_lesen(0, 10)
	assert_int(eintraege.size()).is_equal(1)
	assert_str(eintraege[0].art).is_equal(TestSystemKommandos.ART_B)


func test_fork_hat_eigene_lesesicht_und_register() -> void:
	var fork: KernFork = KernFork.erzeugen(&"prognose", 0, _v)
	assert_object(fork.lesesichten).is_not_null()
	assert_object(fork.register).is_not_null()
	assert_int(fork.lesesichten.snapshot().spielzeit_s).is_equal(T)
	assert_int(fork.lesesichten.snapshot().snapshot_id).is_equal(2)


func test_fork_ersatz_seed_ersetzt_welt_seed_in_allen_ziehungen_des_forks() -> void:
	var ersatz: int = KernFork.prognose_seed(SEED, T, 1)
	var fork: KernFork = KernFork.erzeugen(&"prognose", ersatz, _v)
	var ohne: KernFork = KernFork.erzeugen(&"kontrolle", 0, _v)
	assert_int(fork.ziehen(5, 9, 0)).is_equal(Zufall.zufall_wert(ersatz, 5, 9, 0))
	assert_int(fork.ziehen(6, 9, 3)).is_equal(Zufall.zufall_wert(ersatz, 6, 9, 3))
	assert_int(ohne.ziehen(5, 9, 0)).is_equal(Zufall.zufall_wert(SEED, 5, 9, 0))
	assert_int(fork.ziehen(7, 9, 0)).is_not_equal(ohne.ziehen(7, 9, 0))
	# Zustand selbst bleibt unverändert; Zähler des Forks zählen, die des Hauptverlaufs nicht
	assert_int(fork.zufall_zustand().letzter_index(5, 9)).is_equal(0)
	assert_int(_v.zufall.letzter_index(5, 9)).is_equal(ZufallZustand.KEIN_INDEX)


func test_prognose_seed_ist_reine_funktion_ohne_zaehler_und_fehler() -> void:
	var e_vorher: int = _v.fehler.wert
	var vorher: int = _summe_haupt()
	var a: int = KernFork.prognose_seed(SEED, T, 4)
	var b: int = KernFork.prognose_seed(SEED, T, 4)
	assert_int(a).is_equal(b)
	var s1: int = Zufall.zufall_wert(SEED, T >> 32, KernFork.ART_PROGNOSE_SEED, T & 0xFFFFFFFF)
	assert_int(a).is_equal(Zufall.zufall_wert(s1, 0, KernFork.ART_PROGNOSE_SEED, 4))
	assert_int(KernFork.prognose_seed(SEED, T, 5)).is_not_equal(a)
	assert_int(_v.zufall.letzter_index(0, KernFork.ART_PROGNOSE_SEED)).is_equal(ZufallZustand.KEIN_INDEX)
	assert_int(_v.fehler.wert).is_equal(e_vorher)
	assert_int(_summe_haupt()).is_equal(vorher)


func test_fork_ruft_den_speicher_nie_null_aufrufe() -> void:
	# Der Fork erhält keinen Speicher-, Journal- oder Ereignisstrom-Verweis; der Zähler zeigt es.
	var fork: KernFork = KernFork.erzeugen(&"prognose", 0, _v)
	fork.kommandos.kommando_senden(_kommando(1))
	fork.bis(T + 50)
	for aufruf: int in FakeSpeicher.Aufruf.values():
		assert_int(_speicher.aufrufe(aufruf)).is_equal(0)


func test_halt_marke_haelt_den_fork_an_der_grenze() -> void:
	var fork: KernFork = KernFork.erzeugen(&"kontrolle", 0, _v)
	var marke: HaltMarke = HaltMarke.new()
	marke.t_s = T + 25
	fork.halt_setzen(marke)
	assert_bool(fork.am_halt()).is_false()
	fork.bis(T + 50)
	assert_int(fork.spielzeit_s()).is_equal(T + 25)
	assert_bool(fork.am_halt()).is_true()
	assert_int(fork.bis(T + 50)).is_equal(0)
	assert_int(fork.spielzeit_s()).is_equal(T + 25)
