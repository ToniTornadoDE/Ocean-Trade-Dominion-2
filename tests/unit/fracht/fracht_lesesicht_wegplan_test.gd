## Prüft die Wegplan-Teile der Lesesicht `FrachtLesesicht` (Fracht Story 023; GDD Regel 14, AC-41 zweiter Teil,
## AC-39 Lesesicht ohne Linien; TR-fracht-009). Netz `WP` wie in Story 015: L = 1, Q = 2, M = 3 von Besitzer 1,
## N = 4 von Besitzer 2.
extends GdUnitTestSuite

const T0: int = 1794096000
const STUFEN: Array[int] = [86400, 43200, 28800, 21600]
const L: int = 1

# Ein Callable hält sein RefCounted-Ziel nicht am Leben: der Test behält den Stub.
var _stub: ZwStub = ZwStub.new()
var _netz: Liniennetz
var _register: Register
var _fracht: Fracht
var _sr: SrDouble


## Umlaufquelle ohne Wert: die Lesesicht braucht keinen Bedarf.
class KeineQuelle extends UmlaufQuelle:
	func umlauf_s(_haefen: Array[int], _bezugsklasse: int) -> int:
		return UmlaufQuelle.KEINE


## Register mit der aktuellen Liniennetz-Sicht.
class Register extends LesesichtRegister:
	var liniennetz: LiniennetzLesesicht = null
	var netz_gelesen: int = 0

	func sicht(schluessel: StringName) -> Lesesicht:
		if schluessel == &"liniennetz":
			netz_gelesen += 1
		return liniennetz if schluessel == &"liniennetz" else null

	func laufzeit_s() -> int:
		return T0


func before_test() -> void:
	_netz = _netz_bauen(NetzWp.linien().size())
	_register = Register.new()
	_fracht = Fracht.new(KernEinstellungen.new(), RegeldatenR0.regeldaten())
	_fracht.zufall_setzen(_stub.zufall_wert)
	_fracht.welt_setzen(WeltLeser.aus_abschnitt(NetzWp.welt_abschnitt()))
	_fracht.startzustand_anlegen(Gruendung.new(), _register)
	_sr = SrDouble.new(_fracht.api())


# Netz mit den ersten [param anzahl] Linien von `WP`.
func _netz_bauen(anzahl: int) -> Liniennetz:
	var ln: LiniennetzRegeldaten.Pruefung = LiniennetzRegeldaten.pruefen(STUFEN, 4, 12, 6, 250)
	assert_bool(ln.ok()).is_true()
	var netz: Liniennetz = Liniennetz.new(KernEinstellungen.new(), ln.regeldaten,
			WeltLeser.aus_abschnitt(WeltMini.daten()))
	var defs: Array[NetzWp.LinienDef] = NetzWp.linien()
	for i: int in anzahl:
		netz.zustand().setzen(Linie.new(i + 1, defs[i].besitzer, defs[i].haefen, 1))
	return netz


func _sicht_neu() -> void:
	var ln: LiniennetzRegeldaten.Pruefung = LiniennetzRegeldaten.pruefen(STUFEN, 4, 12, 6, 250)
	_register.liniennetz = LiniennetzLesesicht.aufbauen(_netz.zustand(), ln.regeldaten, KeineQuelle.new(),
			{} as Dictionary[int, int], T0)


# Lage aus AC-41: Netz WP bedient, an Hafen 2 Welt-Ladung nach 3, 1, 5 und eine Ladung von Besitzer 2 nach 3.
func _ac41_aufbau() -> void:
	_sicht_neu()
	for q: int in [1, 2, 3, 4]:
		_sr.bedient_melden(q, true)
	# Die Pläne rechnen vor der Ladung: sonst fiele die Ladung von Besitzer 2 ohne Weg nach Regel 7 zur Welt.
	_fracht.wegplan_lesen(1)
	_fracht.wegplan_lesen(2)
	var z: FrachtZustand = _fracht.zustand()
	z.ladung_anlegen(2, 3, 40, 0, 2, T0 - 100)
	z.ladung_anlegen(2, 1, 20, 0, 2, T0 - 100)
	z.ladung_anlegen(2, 5, 30, 0, 2, T0 - 100)
	z.ladung_anlegen(2, 3, 50, 2, 2, T0 - 100)


func _abschnitt() -> Array:
	var schreiber: AbschnittSchreiber = AbschnittSchreiber.new()
	_fracht.abschnitt_schreiben(schreiber)
	return schreiber.werte()


# AC-41 (Wegplan-Teile): erste Linie je Besitzer und Ziel.
func test_ac41_erste_linie_je_besitzer_und_ziel() -> void:
	_ac41_aufbau()
	var sicht: FrachtLesesicht = _fracht.lesesicht_aufbauen(T0)
	for ziel: int in [3, 1, 5]:
		var e: Wegplan.Eintrag = sicht.erste_linie(1, 2, ziel)
		assert_object(e).is_not_null()
		assert_int(e.linie).is_equal(L)
		assert_int(sicht.erste_linie_kennung(1, 2, ziel)).is_equal(L)
		assert_int(sicht.erste_linie_kennung(2, 2, ziel)).is_equal(FrachtLesesicht.KEIN_WEG)
		assert_object(sicht.erste_linie(2, 2, ziel)).is_null()


# AC-41 (Wegplan-Teile): wartende TEU je Linie und Richtung nach dem Wegplan des Linienbesitzers.
func test_ac41_linie_l_zeigt_hin_70_und_rueck_20() -> void:
	_ac41_aufbau()
	var sicht: FrachtLesesicht = _fracht.lesesicht_aufbauen(T0)
	assert_int(sicht.linie_wartend(L, Linie.Richtung.HIN, 2)).is_equal(70)
	assert_int(sicht.linie_wartend(L, Linie.Richtung.ZURUECK, 2)).is_equal(20)
	assert_int(sicht.linie_wartend(L, Linie.Richtung.HIN, 9)).is_equal(0)
	assert_int(sicht.linie_wartend(99, Linie.Richtung.HIN, 2)).is_equal(0)


# Eigene Ladung des Linienbesitzers zählt mit, fremde nicht.
func test_eigene_ladung_des_linienbesitzers_zaehlt_mit() -> void:
	_ac41_aufbau()
	_fracht.zustand().ladung_anlegen(2, 3, 10, 1, 2, T0 - 100)
	var sicht: FrachtLesesicht = _fracht.lesesicht_aufbauen(T0)
	assert_int(sicht.linie_wartend(L, Linie.Richtung.HIN, 2)).is_equal(80)


# AC-41 (Wegplan-Teile): Weg 2 -> 6 für Besitzer 1 ja, für Besitzer 2 nein.
func test_ac41_weg_besteht_je_besitzer_und_hafenpaar() -> void:
	_ac41_aufbau()
	var sicht: FrachtLesesicht = _fracht.lesesicht_aufbauen(T0)
	assert_bool(sicht.weg_besteht(1, 2, 6)).is_true()
	assert_bool(sicht.weg_besteht(2, 2, 6)).is_false()
	assert_bool(sicht.weg_besteht(1, 2, 2)).is_false()
	assert_bool(sicht.weg_besteht(7, 2, 6)).is_false()


# AC-39 (Lesesicht ohne Linien): kein Weg für jeden Besitzer, die wartenden Mengen bleiben sichtbar.
func test_ac39_ohne_linien_kein_weg_und_mengen_bleiben() -> void:
	_netz = _netz_bauen(0)
	_sicht_neu()
	var z: FrachtZustand = _fracht.zustand()
	z.ladung_anlegen(2, 3, 40, 0, 2, T0 - 5000)
	z.ladung_anlegen(2, 3, 20, 0, 2, T0 - 100)
	var sicht: FrachtLesesicht = _fracht.lesesicht_aufbauen(T0)
	for besitzer: int in [1, 2]:
		assert_object(sicht.erste_linie(besitzer, 2, 3)).is_null()
		assert_int(sicht.erste_linie_kennung(besitzer, 2, 3)).is_equal(FrachtLesesicht.KEIN_WEG)
		assert_bool(sicht.weg_besteht(besitzer, 2, 3)).is_false()
	assert_int(sicht.wartend_welt(2)).is_equal(60)
	assert_int(sicht.wartend_je_ziel(2)[3]).is_equal(60)
	assert_int(sicht.linie_wartend(L, Linie.Richtung.HIN, 2)).is_equal(0)


# Ohne angemeldete Liniennetz-Sicht gibt es ebenfalls keinen Weg und keinen Fehler.
func test_ohne_liniennetz_sicht_kein_weg() -> void:
	_fracht.zustand().ladung_anlegen(2, 3, 40, 0, 2, T0)
	var sicht: FrachtLesesicht = _fracht.lesesicht_aufbauen(T0)
	assert_object(sicht.erste_linie(1, 2, 3)).is_null()
	assert_int(sicht.wartend_welt(2)).is_equal(40)


# Lesen ändert Prüfsumme-Abschnitt und Zähler nicht; die Rückgabe ist eine Kopie.
func test_lesen_aendert_zustand_nicht_und_eintrag_ist_kopie() -> void:
	_ac41_aufbau()
	_fracht.wegplan_lesen(1)
	var vorher: Array = _abschnitt()
	var rechnungen: int = _fracht.wegplan_rechnungen()
	var sicht: FrachtLesesicht = _fracht.lesesicht_aufbauen(T0)
	var e: Wegplan.Eintrag = sicht.erste_linie(1, 2, 3)
	e.linie = 77
	assert_int(sicht.erste_linie(1, 2, 3).linie).is_equal(L)
	assert_int(sicht.linie_wartend(L, Linie.Richtung.HIN, 2)).is_equal(70)
	_fracht.lesesicht_aufbauen(T0)
	assert_bool(_abschnitt() == vorher).is_true()
	assert_int(_fracht.wegplan_rechnungen()).is_equal(rechnungen)


# Story 031 AC-2: Die Sicht kopiert die Wegpläne tief; ein danach geänderter Plan lässt sie unverändert.
func test_sicht_bleibt_nach_aenderung_des_wegplans_unveraendert() -> void:
	var plan: Wegplan = Wegplan.new()
	var eintrag: Wegplan.Eintrag = Wegplan.Eintrag.new()
	eintrag.linie = L
	eintrag.ausstieg = 3
	plan._eintraege[Vector2i(2, 3)] = eintrag
	var plaene: Dictionary[int, Wegplan] = {1: plan}
	var sicht: FrachtLesesicht = FrachtLesesicht.aufbauen(FrachtZustand.new(), T0, plaene)
	eintrag.linie = 77
	plan._eintraege.clear()
	plaene.clear()
	assert_bool(sicht.weg_besteht(1, 2, 3)).is_true()
	assert_int(sicht.erste_linie(1, 2, 3).linie).is_equal(L)


# Der erste Zugriff leitet die Mengen ab (TD-006): Auch dann gelten die Werte vom Bau, nicht die späteren des Zustands.
func test_spaeter_erster_zugriff_zeigt_den_stand_des_baus() -> void:
	_ac41_aufbau()
	var sicht: FrachtLesesicht = _fracht.lesesicht_aufbauen(T0)
	for l: Ladung in _fracht.zustand().wartende():
		l.menge = 999
		l.besitzer = 1
	_fracht.zustand().ladung_anlegen(2, 3, 500, 0, 2, T0)
	assert_int(sicht.wartend_gesamt(2)).is_equal(140)
	assert_int(sicht.wartend_welt(2)).is_equal(90)
	assert_int(sicht.wartend_besitzer(2, 2)).is_equal(50)
	assert_dict(sicht.wartend_je_ziel(2)).is_equal({1: 20, 3: 90, 5: 30})
	assert_int(sicht.wartend_welt_nach(2, 3)).is_equal(40)
	assert_int(sicht.linie_wartend(L, Linie.Richtung.HIN, 2)).is_equal(70)


# Ohne Schmutzmarke liest Fracht das Liniennetz nicht (TD-006): weder für eine Sicht noch im Hook nach jedem Ereignis.
func test_ohne_schmutzmarke_wird_das_liniennetz_nicht_gelesen() -> void:
	_ac41_aufbau()
	_register.netz_gelesen = 0
	_fracht.lesesicht_aufbauen(T0)
	_fracht.abschluss_nach_aufruf()
	assert_int(_register.netz_gelesen).is_equal(0)
	_sr.bedient_melden(1, false)
	_fracht.abschluss_nach_aufruf()
	assert_int(_register.netz_gelesen).is_equal(1)
