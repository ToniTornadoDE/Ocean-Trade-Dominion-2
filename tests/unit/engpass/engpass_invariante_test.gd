## Prüft die Invariante `belegt` gegen die Schiffe Am Kai (Engpass Story 022; GDD Edge Case
## "Spielstand geladen", AC-B1 aus Story 010; ADR-0005 §9, ADR-0002 §9 Schritt 10).
extends GdUnitTestSuite

const T: int = 86400
const HAFEN: int = 2


## Sicht der Schiffe mit festen Einträgen; ersetzt die Lesungen der echten Sicht (kein Abschnitt nötig).
class SichtDouble extends SchiffeLesesicht:
	var eintraege: Dictionary[int, SchiffeLesesicht.SchiffSicht] = {}

	func am_kai_setzen(quelle: int, hafen: int, am_kai: bool) -> void:
		var s: SchiffeLesesicht.SchiffSicht = SchiffeLesesicht.SchiffSicht.new()
		s.quelle = quelle
		s.besitzer = Kennungen.besitzer_von(quelle)
		s.hafen = hafen
		s.zustand = SchiffZustand.Wert.AM_KAI if am_kai else SchiffZustand.Wert.FAEHRT
		eintraege[quelle] = s

	func schiffe() -> Array[SchiffeLesesicht.SchiffSicht]:
		var r: Array[SchiffeLesesicht.SchiffSicht] = []
		for k: int in eintraege.keys():
			r.append(eintraege[k])
		return r

	func schiff(quelle: int) -> SchiffeLesesicht.SchiffSicht:
		return eintraege.get(quelle)


class SichtRegister extends LesesichtRegister:
	var schiffe_sicht: SchiffeLesesicht = null
	var sekunde: int = 0

	func sicht(schluessel: StringName) -> Lesesicht:
		return schiffe_sicht if schluessel == &"schiffe" else null

	func laufzeit_s() -> int:
		return sekunde


var _register: SichtRegister
var _sicht: SichtDouble
var _double: EgSrDouble
var _e: Fehlerzaehler


func _quelle(besitzer: int, laufnummer: int) -> int:
	return (besitzer << 23) + laufnummer


func _haus(mit_sicht: bool = true) -> Engpass:
	var daten: Dictionary = WeltMini.daten()
	var haefen: Array = []
	for id: int in [1, 2, 3]:
		haefen.append({
			"id": str(id), "name_key": "hafen.test_%d" % id, "region_id": "1", "start_kais": "2",
		})
	daten["haefen"] = haefen
	daten["distanzen"] = []
	var haus: Engpass = Engpass.new(KernEinstellungen.new(), null, WeltLeser.aus_abschnitt(daten))
	_register = SichtRegister.new()
	_sicht = SichtDouble.new()
	_register.schiffe_sicht = _sicht if mit_sicht else null
	haus.lesesichten_setzen(_register)
	_e = Fehlerzaehler.new()
	haus.fehler_port_setzen(FehlerPort.new(_e))
	_double = EgSrDouble.new()
	var angebot: Dictionary = {ApiRegister.angebot_schluessel(&"schiffe", &"SchiffeApi"): _double}
	haus.apis_verdrahten(ApiRegister.new(&"engpass", angebot))
	return haus


# Wie der Kern in Schritt 10: eine Meldung je verletzter Invariante.
func _kern_schritt_10(haus: Engpass) -> void:
	var nummer: int = 0
	for inv: Invariante in haus.invarianten():
		nummer += 1
		if not bool(inv.pruefung.call(_register)):
			haus.fehler_melden(inv.name, nummer)


func _paar(haus: Engpass, belegt: int) -> void:
	var p: EngpassZustand.EngpassPaar = EngpassZustand.EngpassPaar.new()
	p.belegt = belegt
	haus.zustand().paar_setzen(1, HAFEN, p)


# AC-1: belegt gleich der Zahl der Schiffe Am Kai: kein Verstoß.
func test_gleichstand_meldet_keinen_verstoss() -> void:
	var haus: Engpass = _haus()
	_paar(haus, 2)
	_sicht.am_kai_setzen(_quelle(1, 1), HAFEN, true)
	_sicht.am_kai_setzen(_quelle(1, 2), HAFEN, true)
	_sicht.am_kai_setzen(_quelle(1, 3), HAFEN, false)
	assert_array(haus.invarianten()).has_size(1)
	assert_bool(bool(haus.invarianten()[0].pruefung.call(_register))).is_true()
	assert_array(haus.belegt_verstoesse(_register)).is_empty()
	_kern_schritt_10(haus)
	assert_int(_e.wert).is_equal(0)


# AC-2: belegt 2, ein Schiff Am Kai: Verstoß mit Besitzer und Hafen; Zustand und P bleiben.
func test_abweichung_meldet_verstoss_mit_besitzer_und_hafen() -> void:
	var haus: Engpass = _haus()
	_paar(haus, 2)
	_sicht.am_kai_setzen(_quelle(1, 1), HAFEN, true)
	var vorher: int = haus.zustand().paar(1, HAFEN).belegt
	var verstoesse: Array[Vector2i] = haus.belegt_verstoesse(_register)
	assert_array(verstoesse).is_equal([Vector2i(1, HAFEN)])
	assert_bool(bool(haus.invarianten()[0].pruefung.call(_register))).is_false()
	assert_int(haus.zustand().paar(1, HAFEN).belegt).is_equal(vorher)
	assert_int(haus.zustand().paar_anzahl()).is_equal(1)
	assert_int(_double.zuweisungen.size()).is_equal(0)
	assert_int(_e.wert).is_equal(0)


# Ein Schiff Am Kai ohne Eintrag im Zustand ist ebenfalls ein Verstoß (belegt 0 gegen 1).
func test_schiff_am_kai_ohne_eintrag_ist_verstoss() -> void:
	var haus: Engpass = _haus()
	_sicht.am_kai_setzen(_quelle(3, 1), 1, true)
	assert_array(haus.belegt_verstoesse(_register)).is_equal([Vector2i(3, 1)])
	assert_int(haus.zustand().paar_anzahl()).is_equal(0)


# AC-3: ein Verstoß lässt E um 1 steigen; mehrere Paare sind dieselbe Invariante.
func test_verstoss_erhoeht_e_um_eins_je_invariante() -> void:
	var haus: Engpass = _haus()
	_paar(haus, 2)
	_sicht.am_kai_setzen(_quelle(1, 1), HAFEN, true)
	_sicht.am_kai_setzen(_quelle(3, 1), 1, true)
	_kern_schritt_10(haus)
	assert_int(_e.wert).is_equal(1)


# Ohne Sicht der Schiffe (null) gibt es nichts zu prüfen: kein Verstoß, kein Absturz.
func test_ohne_sicht_kein_verstoss() -> void:
	var haus: Engpass = _haus(false)
	_paar(haus, 2)
	assert_array(haus.belegt_verstoesse(_register)).is_empty()
	assert_bool(bool(haus.invarianten()[0].pruefung.call(_register))).is_true()


# AC-B1 Teil 1: S1 liegt am Kai, `kai_anfragen(S1)` kommt: nichts ändert sich, E + 1.
func test_ac_b1_anfrage_eines_schiffs_am_kai_ist_fehlaufruf() -> void:
	var haus: Engpass = _haus()
	var s1: int = _quelle(1, 1)
	_sicht.am_kai_setzen(s1, HAFEN, false)
	haus.api().kai_anfragen(s1, HAFEN)
	_sicht.am_kai_setzen(s1, HAFEN, true)
	var p: EngpassZustand.EngpassPaar = haus.zustand().paar(1, HAFEN)
	var stau: int = p.stau_seit
	assert_int(p.belegt).is_equal(1)
	assert_int(_e.wert).is_equal(0)
	haus.api().kai_anfragen(s1, HAFEN)
	assert_int(p.belegt).is_equal(1)
	assert_int(p.warteschlange.size()).is_equal(0)
	assert_int(p.stau_seit).is_equal(stau)
	assert_int(_e.wert).is_equal(1)


# AC-B1 Teil 2: zwei Schiffe am Kai, S1 gibt doppelt frei: die zweite Freigabe ist ein Fehlaufruf.
func test_ac_b1_doppelte_freigabe_bei_zwei_schiffen() -> void:
	var haus: Engpass = _haus()
	var s1: int = _quelle(1, 1)
	var s2: int = _quelle(1, 2)
	for s: int in [s1, s2]:
		_sicht.am_kai_setzen(s, HAFEN, false)
		haus.api().kai_anfragen(s, HAFEN)
		_sicht.am_kai_setzen(s, HAFEN, true)
	assert_int(haus.zustand().paar(1, HAFEN).belegt).is_equal(2)
	haus.api().kai_freigeben(s1, HAFEN)
	_sicht.am_kai_setzen(s1, HAFEN, false)
	assert_int(haus.zustand().paar(1, HAFEN).belegt).is_equal(1)
	assert_int(_e.wert).is_equal(0)
	haus.api().kai_freigeben(s1, HAFEN)
	assert_int(haus.zustand().paar(1, HAFEN).belegt).is_equal(1)
	assert_int(_e.wert).is_equal(1)


# Freigabe eines Schiffs, das die Sicht nicht Am Kai führt, ist ein Fehlaufruf; null-Sicht bleibt beim alten Verhalten.
func test_freigabe_ohne_kai_in_der_sicht_ist_fehlaufruf() -> void:
	var haus: Engpass = _haus()
	_paar(haus, 1)
	haus.api().kai_freigeben(_quelle(1, 1), HAFEN)
	assert_int(haus.zustand().paar(1, HAFEN).belegt).is_equal(1)
	assert_int(_e.wert).is_equal(1)
	var alt: Engpass = _haus(false)
	_paar(alt, 1)
	alt.api().kai_freigeben(_quelle(1, 1), HAFEN)
	assert_object(alt.zustand().paar(1, HAFEN)).is_null()
	assert_int(_e.wert).is_equal(0)


# Der Zahlenwert in Engpass bleibt gleich dem Enum von Schiffe (die Matrix verbietet dort den Klassennamen).
func test_zustandswert_am_kai_gleicht_dem_enum() -> void:
	assert_int(Engpass.ZUSTAND_AM_KAI).is_equal(int(SchiffZustand.Wert.AM_KAI))
