## Story simulationskern/055 Teil D (Sprint 16): AC-B7 (Indexliste des Zufalls in beiden Prüfsummen-Sichten, ohne
## Seed) und AC-B1 Kern-Seite (`Ladekontext.eingereihte_ereignisse`). Aufbau wie `simulationskern_kern_teil_c_test.gd`.
extends GdUnitTestSuite

const T_EREIGNIS: int = 40
const SCHLUESSEL_KOMMANDOS: StringName = &"wirtschaft"
const SCHLUESSEL_STUB: StringName = &"schiffe"
const ART_ANDERE: StringName = &"test_zug"
const QUELLE: int = 7
const ZUFALLSART: int = 3


## Fachsystem, das in `nach_laden` die eingereihten Ereignisse seiner Art liest und aufbewahrt.
class LeseStub extends TestSystemBasis:
	var arten: Array[StringName] = []
	var gesehen: Array[Ereignis] = []
	var aufrufe: int = 0

	func nach_laden(ladekontext: Ladekontext) -> void:
		aufrufe += 1
		gesehen = ladekontext.eingereihte_ereignisse(arten)


var _sz: SzFabrik.SzAufbau
var _stub: LeseStub
var _kommandos: TestSystemKommandos


func before_test() -> void:
	_sz = _kern_bauen(SzFabrik.REGELDATEN_R2)


func _kern_bauen(regeldaten: String) -> SzFabrik.SzAufbau:
	var aufbau: SzFabrik.SzAufbau = SzFabrik.sz_bauen(regeldaten)
	_kommandos = TestSystemKommandos.new(SCHLUESSEL_KOMMANDOS)
	_stub = LeseStub.new(SCHLUESSEL_STUB)
	_stub.arten = [KiStub.ART_ZUG]
	aufbau.kern = Kern.new(aufbau.uhr, aufbau.scheibe, aufbau.speicher, aufbau.regeln, null, KernEinstellungen.new())
	var roh: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(
			"res://tests/fixtures/simulationskern/kern_regeln.json")) as Dictionary
	assert_bool(aufbau.kern.klasse_b_uebernehmen(roh["klasse_b"] as Dictionary)).is_true()
	aufbau.kern.ereignisse_je_sekunde_setzen(7000)
	var vorgaben: Dictionary = {aufbau.termine.schluessel(): aufbau.termine, aufbau.ki.schluessel(): aufbau.ki,
			SCHLUESSEL_KOMMANDOS: _kommandos, SCHLUESSEL_STUB: _stub}
	for system: Fachsystem in TestsystemeFabrik.testsysteme_alle(vorgaben):
		aufbau.kern.modul_registrieren(system)
	assert_bool(aufbau.kern.starten()).is_true()
	return aufbau


func _summe(kern: Kern) -> String:
	var e: Pruefsumme.Ergebnis = Pruefsumme.ueber_abschnitte(kern.abschnitte_schreiben())
	assert_bool(e.ok).is_true()
	return e.als_text()


func _ziehen(zustand: ZufallZustand, quelle: int, art: int, index: int) -> void:
	zustand.ziehen(1, quelle, art, index, Fehlerzaehler.new())


# AC-B7, Kern-Sicht: gleicher Zufall gleiche Prüfsumme, zusätzliche Ziehung für ein neues Paar eine andere.
func test_b7_kern_pruefsumme_haengt_am_zufallszustand() -> void:
	var a: SzFabrik.SzAufbau = _kern_bauen(SzFabrik.REGELDATEN_R2)
	var b: SzFabrik.SzAufbau = _kern_bauen(SzFabrik.REGELDATEN_R2)
	assert_str(_summe(a.kern)).is_equal(_summe(b.kern))
	_ziehen(a.kern.zufall_zustand(), QUELLE, ZUFALLSART, 0)
	assert_str(_summe(a.kern)).is_not_equal(_summe(b.kern))
	_ziehen(b.kern.zufall_zustand(), QUELLE, ZUFALLSART, 0)
	assert_str(_summe(a.kern)).is_equal(_summe(b.kern))
	# Weiterer Index desselben Paars ändert die Summe ebenfalls.
	_ziehen(a.kern.zufall_zustand(), QUELLE, ZUFALLSART, 1)
	assert_str(_summe(a.kern)).is_not_equal(_summe(b.kern))


# AC-B7: Der Seed bleibt draußen aus der Prüfsummen-Sicht, steht aber in der Platz-Sicht.
func test_b7_seed_geht_nicht_in_die_pruefsumme_aber_in_den_platz() -> void:
	var a: SzFabrik.SzAufbau = _kern_bauen(SzFabrik.REGELDATEN_R2)
	var b: SzFabrik.SzAufbau = _kern_bauen(SzFabrik.REGELDATEN_R2)
	a.kern.welt_seed_setzen(11)
	b.kern.welt_seed_setzen(22)
	_ziehen(a.kern.zufall_zustand(), QUELLE, ZUFALLSART, 0)
	_ziehen(b.kern.zufall_zustand(), QUELLE, ZUFALLSART, 0)
	assert_str(_summe(a.kern)).is_equal(_summe(b.kern))
	var platz_a: Array = a.kern.abschnitte_schreiben(true)[0].werte()
	var platz_b: Array = b.kern.abschnitte_schreiben(true)[0].werte()
	assert_array(platz_a).is_not_equal(platz_b)
	assert_int(KernAbschnitt.VERSION).is_equal(3)


# AC-B7: Ohne Ziehung entfällt die Liste in der Prüfsummen-Sicht (Anfangszustand).
func test_b7_ohne_ziehung_kein_zufallseintrag_in_der_pruefsummen_sicht() -> void:
	var werte: Array = _sz.kern.abschnitte_schreiben()[0].werte()
	assert_int(werte.size()).is_equal(4)
	_ziehen(_sz.kern.zufall_zustand(), QUELLE, ZUFALLSART, 0)
	var mit: Array = _sz.kern.abschnitte_schreiben()[0].werte()
	assert_int(mit.size()).is_equal(5)
	assert_array(mit[4] as Array).is_equal([QUELLE, ZUFALLSART, 0])


# AC-B7, Fork-Sicht: gleiche Forks gleiche Summe, eine zusätzliche Ziehung eine andere; Seed ändert nichts.
func test_b7_fork_pruefsumme_haengt_am_zufallszustand() -> void:
	var fork_a: KernFork = _sz.kern.fork(&"test", KernFork.KEIN_ERSATZ)
	var fork_b: KernFork = _sz.kern.fork(&"test", KernFork.KEIN_ERSATZ)
	assert_int(fork_a.zustand_pruefsumme()).is_not_equal(-1)
	assert_int(fork_a.zustand_pruefsumme()).is_equal(fork_b.zustand_pruefsumme())
	fork_a.ziehen(QUELLE, ZUFALLSART, 0)
	assert_int(fork_a.zustand_pruefsumme()).is_not_equal(fork_b.zustand_pruefsumme())
	fork_b.ziehen(QUELLE, ZUFALLSART, 0)
	assert_int(fork_a.zustand_pruefsumme()).is_equal(fork_b.zustand_pruefsumme())
	# Ein anderer Ersatz-Seed liefert andere Werte, aber denselben Index: gleiche Summe.
	var fork_c: KernFork = _sz.kern.fork(&"test", 99)
	fork_c.ziehen(QUELLE, ZUFALLSART, 0)
	assert_int(fork_c.zustand_pruefsumme()).is_equal(fork_a.zustand_pruefsumme())


func _ereignis(art: StringName, zeit_s: int, nummer: int) -> Ereignis:
	var e: Ereignis = Ereignis.new()
	e.art = art
	e.zeit = zeit_s
	e.nummer = nummer
	return e


func _stand(version: int) -> LadeStand:
	var stand: LadeStand = LadeStand.new()
	for modul: Fachsystem in _sz.kern.module_in_ordnung():
		var schreiber: AbschnittSchreiber = AbschnittSchreiber.new()
		schreiber.schluessel = modul.schluessel()
		schreiber.version = modul.version()
		modul.abschnitt_schreiben(schreiber)
		stand.abschnitte[String(modul.schluessel())] = LadeStand.Abschnitt.new(schreiber.version, schreiber.werte())
	stand.kopf.spielzeit_s = 0
	stand.kopf.regeldaten_version = version
	stand.kopf.journal_basis = 1
	var schlange: EreignisWarteschlange = EreignisWarteschlange.new()
	var fehler: Fehlerzaehler = Fehlerzaehler.new()
	assert_bool(schlange.planen(_ereignis(KiStub.ART_ZUG, T_EREIGNIS + 5, 1), 60, fehler)).is_true()
	assert_bool(schlange.planen(_ereignis(ART_ANDERE, T_EREIGNIS, 0), 10, fehler)).is_true()
	assert_bool(schlange.planen(_ereignis(KiStub.ART_ZUG, T_EREIGNIS, 2), 60, fehler)).is_true()
	stand.schlange = schlange
	return stand


func _laden(stand: LadeStand) -> bool:
	_sz.speicher.platz_schreiben({"x": [1]}, PlatzKopf.new())
	_sz.uhr.vorwaerts(60)
	return _sz.kern.laden_starten(func() -> LadeStand: return stand)


func _kennung(e: Ereignis) -> Array:
	return [e.art, e.zeit, e.nummer]


# AC-B1: Das Stub sieht in `nach_laden` genau die Ereignisse seiner Art, in Schlüsselordnung der Schlange.
func test_b1_stub_sieht_nur_seine_art_in_schluesselordnung() -> void:
	_laden(_stand(2))
	assert_int(_stub.aufrufe).is_equal(1)
	var erwartet: Array = []
	for e: Ereignis in _sz.kern.warteschlange().eintraege_kopieren():
		if e.art == KiStub.ART_ZUG:
			erwartet.append(_kennung(e))
	assert_int(erwartet.size()).is_equal(2)
	var gesehen: Array = []
	for e: Ereignis in _stub.gesehen:
		gesehen.append(_kennung(e))
	assert_array(gesehen).is_equal(erwartet)
	# Zeit T_EREIGNIS vor T_EREIGNIS + 5.
	assert_int(_stub.gesehen[0].zeit).is_equal(T_EREIGNIS)
	assert_int(_stub.gesehen[1].zeit).is_equal(T_EREIGNIS + 5)


# AC-B1: Eine Änderung an den Kopien ändert weder Schlange noch Prüfsumme.
func test_b1_aenderung_an_der_kopie_aendert_schlange_und_pruefsumme_nicht() -> void:
	_laden(_stand(2))
	var vorher_summe: String = _summe(_sz.kern)
	var vorher: Array = []
	for e: Ereignis in _sz.kern.warteschlange().eintraege_kopieren():
		vorher.append(_kennung(e) + [e.werte.size()])
	for e: Ereignis in _stub.gesehen:
		e.zeit = 9999
		e.nummer = 77
		e.werte.append(5)
	var nachher: Array = []
	for e: Ereignis in _sz.kern.warteschlange().eintraege_kopieren():
		nachher.append(_kennung(e) + [e.werte.size()])
	assert_array(nachher).is_equal(vorher)
	assert_str(_summe(_sz.kern)).is_equal(vorher_summe)


# AC-B1 (harte Bedingung): Nach einem Regeldatenwechsel zeigt die Sicht die umgerechnete Schlange, nicht den Rohwert.
func test_b1_nach_regelwechsel_zeigt_die_sicht_die_umgerechnete_schlange() -> void:
	var stand: LadeStand = _stand(1)
	var roh_phasen: PackedInt64Array = stand.schlange.phasen()
	assert_bool(_laden(stand)).is_true()
	assert_str(String(_sz.kern.lade_grund())).is_equal("")
	var umgerechnet: EreignisWarteschlange = _sz.kern.warteschlange()
	var neue_phasen: PackedInt64Array = umgerechnet.phasen()
	assert_bool(neue_phasen != roh_phasen).is_true()
	var erwartet: Array = []
	for e: Ereignis in umgerechnet.eintraege_kopieren():
		if e.art == KiStub.ART_ZUG:
			erwartet.append(_kennung(e))
	var gesehen: Array = []
	for e: Ereignis in _stub.gesehen:
		gesehen.append(_kennung(e))
	assert_array(gesehen).is_equal(erwartet)
	assert_int(gesehen.size()).is_equal(2)
	assert_int(roh_phasen.size()).is_equal(3)


# AC-B1: Außerhalb des Ladens gibt es die Sicht nicht: ein neuer Kontext ohne Schlange ist leer.
func test_b1_kontext_ohne_schlange_liefert_leere_liste() -> void:
	var kontext: Ladekontext = Ladekontext.new()
	var arten: Array[StringName] = [KiStub.ART_ZUG]
	assert_array(kontext.eingereihte_ereignisse(arten)).is_empty()
