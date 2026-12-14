## Prüft `ladung_holen` mit `lade_regeln` und Teilen (Fracht Story 019: AC-29, AC-39; TR-fracht-007).
## Netz `WP`, Regeldaten `R0`, `EngpassApi`-Double mit Streichen, Ordnung und Höchstmenge.
## Linien in Anlegereihenfolge: L = 1 (Besitzer 1, [1, 2, 3]), Q = 2 ([1, 3, 6, 5]), M = 3 ([3, 4, 5]), N = 4.
extends GdUnitTestSuite

const T0: int = 1794096000
const STUFEN: Array[int] = [86400, 43200, 28800, 21600]
const L: int = 1
const Q: int = 2
const M: int = 3

# Ein Callable hält sein RefCounted-Ziel nicht am Leben: der Test behält den Stub.
var _stub: ZwStub = ZwStub.new()
var _netz: Liniennetz
var _register: Register
var _fracht: Fracht
var _sr: SrDouble
var _engpass: RegelnDouble


## Umlaufquelle ohne Wert: der Wegplan braucht keinen Bedarf.
class KeineQuelle extends UmlaufQuelle:
	func umlauf_s(_haefen: Array[int], _bezugsklasse: int) -> int:
		return UmlaufQuelle.KEINE


## `EngpassApi`-Double: liefert feste [LadeRegeln] und zählt die Aufrufe von `lade_regeln`.
class RegelnDouble extends EngpassDouble:
	var regeln: LadeRegeln = LadeRegeln.new()
	var aufrufe: Array[Vector2i] = []

	func lade_regeln(besitzer: int, hafen: int) -> LadeRegeln:
		aufrufe.append(Vector2i(besitzer, hafen))
		return regeln


## Register mit der aktuellen Liniennetz-Sicht.
class Register extends LesesichtRegister:
	var liniennetz: LiniennetzLesesicht = null

	func sicht(schluessel: StringName) -> Lesesicht:
		return liniennetz if schluessel == &"liniennetz" else null

	func laufzeit_s() -> int:
		return T0


func before_test() -> void:
	var ln: LiniennetzRegeldaten.Pruefung = LiniennetzRegeldaten.pruefen(STUFEN, 4, 12, 6, 250)
	assert_bool(ln.ok()).is_true()
	_netz = Liniennetz.new(KernEinstellungen.new(), ln.regeldaten, WeltLeser.aus_abschnitt(WeltMini.daten()))
	var defs: Array[NetzWp.LinienDef] = NetzWp.linien()
	for i: int in defs.size():
		_netz.zustand().setzen(Linie.new(i + 1, defs[i].besitzer, defs[i].haefen, 1))
	_register = Register.new()
	_fracht = Fracht.new(KernEinstellungen.new(), RegeldatenR0.regeldaten())
	_fracht.zufall_setzen(_stub.zufall_wert)
	_fracht.welt_setzen(WeltLeser.aus_abschnitt(NetzWp.welt_abschnitt()))
	_fracht.startzustand_anlegen(Gruendung.new(), _register)
	_engpass = RegelnDouble.new()
	_fracht.engpass_setzen(_engpass)
	_sr = SrDouble.new(_fracht.api())
	_sicht_neu()
	for q: int in [L, Q, 3, 4]:
		_sr.bedient_melden(q, true)
	_fracht.abschluss_nach_aufruf()


func _sicht_neu() -> void:
	var ln: LiniennetzRegeldaten.Pruefung = LiniennetzRegeldaten.pruefen(STUFEN, 4, 12, 6, 250)
	_register.liniennetz = LiniennetzLesesicht.aufbauen(_netz.zustand(), ln.regeldaten, KeineQuelle.new(),
			{} as Dictionary[int, int], T0)


# Kennung eines Postens: Ursprungshafen in den oberen, Zähler in den unteren 32 Bit.
func _kennung(quelle: int, zaehler: int) -> int:
	return (quelle << 32) | zaehler


# Wartende Ladung von Hafen 1 mit fester Kennung (Hafen 1, zaehler) am Hafen [param hafen].
func _ladung(zaehler: int, hafen: int, ziel: int, menge: int, besitzer: int, warten_seit: int) -> Ladung:
	_fracht.zustand().kennungszaehler_setzen(1, zaehler)
	return _fracht.zustand().ladung_anlegen(1, ziel, menge, besitzer, hafen, warten_seit)


# Alle Linien aufgelöst: WP ohne Linien.
func _alle_aufloesen() -> void:
	for q: int in [L, Q, M, 4]:
		_netz.zustand().linie(q).status = Linie.Status.AUFGELOEST
	_sicht_neu()
	for q: int in [L, Q, M, 4]:
		_fracht.api().linie_aufgeloest(q)


# AC-29: Teil einer geteilten Ladung nimmt die Kennung aus dem Zähler des Ursprungshafens.
func test_ac29_teil_nimmt_zaehler_des_ursprungshafens() -> void:
	var rest: Ladung = _ladung(5, 3, 5, 50, 1, T0 - 500)
	_fracht.zustand().kennungszaehler_setzen(1, 9)
	_fracht.zustand().kennungszaehler_setzen(3, 4)

	var posten: Array[Posten] = _sr.holen(3, M, Linie.Richtung.HIN, 30)

	assert_int(posten.size()).is_equal(1)
	assert_int(posten[0].kennung).is_equal(_kennung(1, 9))
	assert_int(posten[0].menge_teu).is_equal(30)
	assert_int(_fracht.zustand().naechster_kennungszaehler(1)).is_equal(10)
	assert_int(_fracht.zustand().naechster_kennungszaehler(3)).is_equal(4)
	assert_int(rest.kennung_quelle).is_equal(1)
	assert_int(rest.kennung_zaehler).is_equal(5)
	assert_int(rest.menge).is_equal(20)
	assert_int(rest.hafen).is_equal(3)
	# Nie wieder zusammengeführt: ein zweiter Aufruf lädt den Rest als eigene Ladung mit Kennung (1, 5).
	var zweiter: Array[Posten] = _sr.holen(3, M, Linie.Richtung.HIN, 30)
	assert_int(zweiter.size()).is_equal(1)
	assert_int(zweiter[0].kennung).is_equal(_kennung(1, 5))
	assert_int(zweiter[0].menge_teu).is_equal(20)
	assert_int(_fracht.zustand().naechster_kennungszaehler(1)).is_equal(10)


# AC-39: ohne Linien kein Weg, beide Ladungen warten; nach dem Anlegen von L fährt die ältere ganz.
func test_ac39_aeltere_faehrt_ganz_juengere_wartet() -> void:
	_alle_aufloesen()
	var alt: Ladung = _ladung(2, 2, 3, 40, 0, T0 - 5000)
	var jung: Ladung = _ladung(3, 2, 3, 20, 0, T0 - 100)
	var summe: int = 0
	for l: Ladung in _fracht.zustand().wartende():
		if l.hafen == 2 and l.ziel == 3:
			summe += l.menge
	assert_int(summe).is_equal(60)
	assert_object(_fracht.wegplan_lesen(1).erste_linie(2, 3)).is_null()

	_netz.zustand().linie(L).status = Linie.Status.AKTIV
	_sicht_neu()
	_fracht.api().linie_angelegt(L)
	var posten: Array[Posten] = _sr.holen(2, L, Linie.Richtung.HIN, 40)

	assert_int(posten.size()).is_equal(1)
	assert_int(posten[0].kennung).is_equal(_kennung(1, 2))
	assert_int(posten[0].menge_teu).is_equal(40)
	assert_int(alt.besitzer).is_equal(1)
	assert_int(alt.hafen).is_equal(0)
	assert_int(jung.hafen).is_equal(2)
	assert_int(jung.menge).is_equal(20)
	assert_int(jung.besitzer).is_equal(0)


# Ein Aufruf von `lade_regeln` je `ladung_holen` mit Besitzer der Linie und Hafen; Fehlaufrufe rufen nicht.
func test_ein_aufruf_von_lade_regeln_je_holen() -> void:
	_ladung(2, 1, 3, 30, 0, T0 - 500)
	_sr.holen(1, L, Linie.Richtung.HIN, 0)
	_sr.holen(1, 99, Linie.Richtung.HIN, 50)
	assert_int(_engpass.aufrufe.size()).is_equal(0)
	_sr.holen(1, L, Linie.Richtung.HIN, 50)
	assert_array(_engpass.aufrufe).is_equal([Vector2i(1, 1)])


# Höchstmenge: gefüllt wird bis min(frei, Höchstmenge); KEINE lässt frei gelten.
func test_hoechstmenge_begrenzt_die_fuellung() -> void:
	_ladung(2, 1, 3, 30, 0, T0 - 500)
	_ladung(3, 1, 3, 30, 0, T0 - 400)
	_engpass.regeln.hoechstmenge_teu = 40

	var posten: Array[Posten] = _sr.holen(1, L, Linie.Richtung.HIN, 50)

	assert_int(posten.size()).is_equal(2)
	assert_int(posten[0].menge_teu + posten[1].menge_teu).is_equal(40)
	_engpass.regeln.hoechstmenge_teu = 100
	var rest: Array[Posten] = _sr.holen(1, L, Linie.Richtung.HIN, 15)
	assert_int(rest[0].menge_teu).is_equal(15)
	_engpass.regeln.hoechstmenge_teu = LadeRegeln.KEINE
	assert_int(_sr.holen(1, L, Linie.Richtung.HIN, 50)[0].menge_teu).is_equal(5)


# Umsteige-Bremse: Welt-Ladung 1 -> 4 führt über Umsteigehafen 3; steht dort die Grenze voll, bleibt sie liegen.
func test_bremse_streicht_welt_ladung_ueber_vollen_umsteigehafen() -> void:
	var e: Wegplan.Eintrag = _fracht.wegplan_lesen(1).erste_linie(1, 4)
	assert_int(e.ausstieg).is_equal(3)
	var welt: Ladung = _ladung(2, 1, 4, 30, 0, T0 - 500)
	_ladung(3, 3, 5, 100, 1, T0 - 900)
	_engpass.regeln.umstieg_grenze_teu = 100

	assert_int(_sr.holen(1, e.linie, e.richtung, 50).size()).is_equal(0)
	assert_int(welt.hafen).is_equal(1)
	assert_int(welt.besitzer).is_equal(0)

	_engpass.regeln.umstieg_grenze_teu = 101
	var posten: Array[Posten] = _sr.holen(1, e.linie, e.richtung, 50)
	assert_int(posten.size()).is_equal(1)
	assert_int(posten[0].menge_teu).is_equal(30)


# Eigene Ladung bremst nie (Engpass Regel 11); Ladung ohne Umstieg ebenfalls nicht.
func test_bremse_trifft_nur_welt_ladung_mit_umstieg() -> void:
	var e: Wegplan.Eintrag = _fracht.wegplan_lesen(1).erste_linie(1, 4)
	var eigene: Ladung = _ladung(2, 1, 4, 30, 1, T0 - 500)
	var direkt: Ladung = _ladung(3, 1, 5, 20, 0, T0 - 400)
	_ladung(4, 3, 5, 500, 1, T0 - 900)
	_engpass.regeln.umstieg_grenze_teu = 100

	var posten: Array[Posten] = _sr.holen(1, e.linie, e.richtung, 100)

	assert_int(eigene.hafen).is_equal(0)
	assert_bool(posten.size() >= 1).is_true()
	assert_int(direkt.hafen).is_equal(0 if _fracht.wegplan_lesen(1).erste_linie(1, 5).linie == e.linie else 1)


# Wahl `direkt`: Ladung mit Ausstieg = Ziel vor Umsteige-Ladung, auch wenn diese älter ist.
func test_wahl_direkt_laedt_direkte_ladung_zuerst() -> void:
	var plan: Wegplan = _fracht.wegplan_lesen(1)
	var umstieg: Wegplan.Eintrag = plan.erste_linie(1, 4)
	var direkt_ziel: int = 0
	for z: int in [2, 3, 5, 6]:
		var d: Wegplan.Eintrag = plan.erste_linie(1, z)
		if d.linie == umstieg.linie and d.richtung == umstieg.richtung and d.ausstieg == z:
			direkt_ziel = z
	assert_int(direkt_ziel).is_not_equal(0)
	var alt: Ladung = _ladung(2, 1, 4, 30, 0, T0 - 900)
	var jung: Ladung = _ladung(3, 1, direkt_ziel, 30, 0, T0 - 100)

	_engpass.regeln.wahl = LadeRegeln.Wahl.AELTESTE
	var a: Array[Posten] = _sr.holen(1, umstieg.linie, umstieg.richtung, 30)
	assert_int(a[0].kennung).is_equal(_kennung(1, 2))
	assert_int(alt.hafen).is_equal(0)
	alt.hafen = 1
	alt.besitzer = 0
	alt.lade_hafen = 0
	_engpass.regeln.wahl = LadeRegeln.Wahl.DIREKT
	var d: Array[Posten] = _sr.holen(1, umstieg.linie, umstieg.richtung, 30)
	assert_int(d[0].kennung).is_equal(_kennung(1, 3))
	assert_int(jung.hafen).is_equal(0)
