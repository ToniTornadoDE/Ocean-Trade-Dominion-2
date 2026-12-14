## Story 025: Snapshot nur lesbar (AC-33), Rechengrenze t_lauf (AC-80, Prüfsummenteil) und
## Nachholen-Sicherung beim Aufholen in Live (AC-B1). Je Scheibe läuft ein Ereignis (Budget 1 mal JE_EREIGNIS_US).
extends GdUnitTestSuite

const JE_EREIGNIS_US: int = 100
const ART_ZUG: StringName = &"test_zug"
const T0_MS: int = 1000000
const SICHERUNG_S: int = 30
const SCHRITT_MS: int = 30000

## Terminsystem, das bei jedem Ereignis die sichtbare Zeit weiterrückt (AC-B1).
class ZeitTermine extends TestSystemTermine:
	var weiter: Callable = Callable()

	func ereignis_behandeln(ereignis: Ereignis) -> void:
		super.ereignis_behandeln(ereignis)
		if weiter.is_valid():
			weiter.call()


var _sz: SzFabrik.SzAufbau
var _spielzeit: Spielzeit
var _lauf: EreignisLauf
var _schlange: EreignisWarteschlange
var _systeme: Array[Fachsystem]
var _kz: KernZustand
var _strom: Ereignisstrom


func before_test() -> void:
	_sz = SzFabrik.sz_bauen()
	assert_bool(_sz.kern.starten()).is_true()
	_systeme = _sz.kern.module_in_ordnung()
	_schlange = EreignisWarteschlange.new()
	_spielzeit = Spielzeit.new(_sz.uhr.jetzt_s())
	_lauf = EreignisLauf.new(_schlange, _spielzeit, Fehlerzaehler.new(), _systeme, 7000)
	for ereignis: Ereignis in _sz.termine.geplante_ereignisse():
		assert_bool(_lauf.ereignis_planen(ereignis, _sz.phasen[ART_ZUG] as int)).is_true()
	_strom = Ereignisstrom.new({ART_ZUG: 1}, {}, 1000)


func _ziel_s() -> int:
	var summe: int = _sz.uhr.jetzt_s()
	for schritt: int in _sz.uhr_schritte_s:
		summe += schritt
	return summe


func _bauen() -> Nachholen:
	_sz.scheibe.zuwachs_setzen(0, JE_EREIGNIS_US)
	_sz.scheibe.budget_setzen(JE_EREIGNIS_US)
	_kz = KernZustand.new(KernStatus.new())
	_kz.geladen()
	var melden: Callable = func(_zeit_s: int) -> void:
		_sz.scheibe.ereignis_melden(1)
	var n: Nachholen = Nachholen.new(_lauf, _spielzeit, _sz.scheibe, _kz, KernEinstellungen.new(), [], null, melden)
	n.strom_setzen(_strom)
	return n


func _schreiber() -> Array[AbschnittSchreiber]:
	var liste: Array[AbschnittSchreiber] = []
	for system: Fachsystem in _systeme:
		var s: AbschnittSchreiber = AbschnittSchreiber.new()
		s.schluessel = system.schluessel()
		s.version = system.version()
		system.abschnitt_schreiben(s)
		liste.append(s)
	return liste


func _summe() -> int:
	return Pruefsumme.ueber_abschnitte(_schreiber()).wert


# Lauf ohne Abnehmer: Prüfsumme am Ende und Spielzeit nach jeder Scheibe.
func _referenz() -> Dictionary:
	var n: Nachholen = _bauen()
	assert_bool(n.starten(_ziel_s())).is_true()
	var enden: Array[int] = []
	while n.laeuft():
		n.scheibe_rechnen()
		enden.append(_spielzeit.sekunden())
	return {&"summe": _summe(), &"enden": enden}


# AC-33
func test_snapshot_veraendern_laesst_die_pruefsumme_gleich() -> void:
	var n: Nachholen = _bauen()
	assert_bool(n.starten(_ziel_s())).is_true()
	n.scheibe_rechnen()
	var davor: int = _summe()
	var snapshot: Snapshot = Snapshot.bauen(1, _spielzeit.sekunden(), _schreiber())
	assert_array(snapshot.schluessel()).is_not_empty()
	for schluessel: StringName in snapshot.schluessel():
		var kopie: Array = snapshot.abschnitt(schluessel)
		kopie.append(99)
		if not kopie.is_empty() and kopie[0] is Array:
			(kopie[0] as Array).append(7)
		kopie.clear()
		assert_array(snapshot.abschnitt(schluessel)).is_not_empty()
	assert_int(_summe()).is_equal(davor)
	# Der Zustand läuft weiter; der Snapshot behält seinen Stand.
	var vor_lauf: Array = snapshot.abschnitt(snapshot.schluessel()[0])
	while n.laeuft():
		n.scheibe_rechnen()
	assert_array(snapshot.abschnitt(snapshot.schluessel()[0])).is_equal(vor_lauf)


# AC-80 (Prüfsummenteil; Zusammenfassungen siehe Umschnitt in der Story)
func test_t_lauf_grenze_abmelden_und_pruefsumme_gleich_dem_lauf_ohne_abnehmer() -> void:
	var referenz: Dictionary = _referenz()
	var enden: Array[int] = referenz[&"enden"]
	assert_int(enden.size()).is_greater(3)
	before_test()
	var start: int = _spielzeit.sekunden()
	var ziel: int = _ziel_s()
	var n: Nachholen = _bauen()
	assert_bool(n.starten(ziel)).is_true()
	assert_bool(_strom.abonnieren(1000)).is_true()
	var schritt: int = maxi(1, (ziel - start) / 8)
	var t_lauf: int = start
	var geblockt: int = 0
	for bild: int in 6:
		_strom.t_lauf_melden(t_lauf)
		var vor: int = _spielzeit.sekunden()
		var scheiben_vor: int = n.scheiben()
		var gelaufen: int = n.scheibe_rechnen()
		if gelaufen == 0:
			geblockt += 1
			assert_int(n.scheiben()).is_equal(scheiben_vor)
			assert_bool(vor >= t_lauf or not n.laeuft()).is_true()
		else:
			assert_int(vor).is_less(t_lauf)
		# höchstens eine Scheibe über t_lauf: nächste Scheibenkante der Referenz nach t_lauf
		var obergrenze: int = ziel
		for ende: int in enden:
			if ende >= t_lauf:
				obergrenze = ende
				break
		assert_int(_spielzeit.sekunden()).is_less_equal(maxi(obergrenze, vor))
		_strom.entnehmen(1000)
		t_lauf += schritt
	assert_int(geblockt).is_greater(0)
	assert_bool(n.laeuft()).is_true()
	# Abmelden hebt die Grenze auf.
	_strom.abmelden()
	assert_bool(n.wartet_auf_abnehmer()).is_false()
	while n.laeuft():
		n.scheibe_rechnen()
	assert_int(_spielzeit.sekunden()).is_equal(ziel)
	assert_int(_summe()).is_equal(referenz[&"summe"])


func test_ohne_abnehmer_wirkt_t_lauf_nicht() -> void:
	var n: Nachholen = _bauen()
	assert_bool(n.starten(_ziel_s())).is_true()
	_strom.t_lauf_melden(0)
	assert_int(n.scheibe_rechnen()).is_greater(0)
	# Abnehmer ohne gemeldete Grenze: kein Block.
	assert_bool(_strom.abonnieren(1000)).is_true()
	assert_int(n.scheibe_rechnen()).is_greater(0)


# AC-B1: Aufholen in Live, Sicherung am Ereignisrand schreibt einen Platz.
func test_b1_nachholen_sicherung_schreibt_beim_aufholen_in_live_einen_platz() -> void:
	var kern: Kern = Kern.new(_sz.uhr, _sz.scheibe, _sz.speicher, _sz.regeln, null, KernEinstellungen.new())
	kern.rueckstand_max_setzen(10)
	kern.nachhol_sicherung_setzen(SICHERUNG_S)
	kern.ereignisse_je_sekunde_setzen(7000)
	var t0: int = _sz.uhr.jetzt_s()
	var zeiten: Array[int] = [t0 + 1, t0 + 2, t0 + 3]
	var termine: ZeitTermine = ZeitTermine.new(&"ereignisse", ART_ZUG, zeiten)
	var ms: Array[int] = [T0_MS]
	termine.weiter = func() -> void:
		ms[0] += SCHRITT_MS
		kern.sichtbare_zeit_setzen(ms[0])
	var vorgaben: Dictionary = {termine.schluessel(): termine}
	for system: Fachsystem in TestsystemeFabrik.testsysteme_alle(vorgaben):
		kern.modul_registrieren(system)
	assert_bool(kern.starten()).is_true()
	kern.sichtbare_zeit_setzen(ms[0])
	kern.zeit_pruefen()
	assert_str(kern.zustand()).is_equal(&"live")
	_sz.uhr.vorwaerts(5)
	kern.zeit_pruefen()
	assert_str(kern.zustand()).is_equal(&"live")
	var phase: int = _sz.phasen[ART_ZUG] as int
	assert_object(kern.warteschlange()).is_not_null()
	for ereignis: Ereignis in termine.geplante_ereignisse():
		assert_bool(kern.warteschlange().planen(ereignis, phase, Fehlerzaehler.new())).is_true()
	assert_int(_sz.speicher.aufrufe(FakeSpeicher.Aufruf.PLATZ)).is_equal(0)
	var bilder: int = 0
	while kern.arbeit_offen() and bilder < 50:
		kern.bild()
		bilder += 1
	assert_int(termine.behandelt_anzahl).is_equal(3)
	assert_str(kern.zustand()).is_equal(&"live")
	assert_int(_sz.speicher.aufrufe(FakeSpeicher.Aufruf.PLATZ)).is_greater(0)
