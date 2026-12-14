## Einplanung von Fracht bei Gründung und Laden (Fracht Story 013: AC-10, AC-14 Teil Reihenfolge,
## AC-55, AC-B1 bis AC-B3). Welt `FN-Welt12`, Regeldaten `R0`, Zufall über den `ZW-Stub`.
extends GdUnitTestSuite

const T0: int = 1794096000

# Ein Callable hält sein RefCounted-Ziel nicht am Leben: der Test behält den Stub.
var _stub: ZwStub = ZwStub.new()


class Register extends LesesichtRegister:
	var zeit: int = 0

	func laufzeit_s() -> int:
		return zeit


func _fracht(alle_amp_null: bool = false) -> Fracht:
	var f: Fracht = Fracht.new(KernEinstellungen.new(), RegeldatenR0.regeldaten(alle_amp_null))
	f.zufall_setzen(_stub.zufall_wert)
	return f


func _register(zeit: int) -> Register:
	var r: Register = Register.new()
	r.zeit = zeit
	return r


func _start(f: Fracht, zeit: int = T0) -> void:
	f.startzustand_anlegen(Gruendung.new(), _register(zeit))


# AC-10: je Hafen mit aufkommen > 0 genau ein Ereignis, keines für Dakar (aufkommen 0).
func test_ac10_ein_ereignis_je_hafen_ohne_aufkommen_null() -> void:
	var f: Fracht = _fracht()
	_start(f)
	var n: int = 0
	for e: Ereignis in f.geplante_ereignisse():
		if e.art == Fracht.EREIGNIS_FRACHT_ENTSTEHT:
			n += 1
			assert_int(f.zustand().aufkommen(e.quelle)).is_greater(0)
			assert_int(e.zeit).is_greater(T0)
	var mit_aufkommen: int = 0
	for h: int in f.zustand().gewichts_haefen():
		if f.zustand().aufkommen(h) > 0:
			mit_aufkommen += 1
			assert_int(f.zustand().index_n(h)).is_equal(0)
	assert_int(n).is_equal(mit_aufkommen)


func test_hafen_mit_aufkommen_null_bekommt_kein_ereignis() -> void:
	var f: Fracht = _fracht()
	_start(f)
	f.zustand().aufkommen_setzen(5, 0)
	f.entsteht_planen(5, 0)
	assert_int(f.naechstes_entsteht_s(5)).is_equal(0)


# AC-14 (Reihenfolge): Wandel liegt auf 00:00 des Folgetags, Quelle 0 kollidiert mit keinem Hafen.
func test_wandel_quelle_null_kollidiert_nicht_mit_haefen() -> void:
	var f: Fracht = _fracht()
	_start(f)
	assert_int(f.naechster_wandel_s() % 86400).is_equal(0)
	assert_int(f.naechster_wandel_s()).is_greater(T0)
	assert_int(f.naechster_wandel_s() - T0).is_less_equal(86400)
	for h: int in RegeldatenR0.regeldaten().haefen():
		assert_int(h).is_greater(0)
	var wandel: Ereignis = f.geplante_ereignisse()[0]
	assert_str(String(wandel.art)).is_equal("nachfrage_wandel")
	assert_int(wandel.quelle).is_equal(0)


func test_phasen_je_paar_aus_nachfrage_phase_index_0() -> void:
	var stub: ZwStub = ZwStub.new()
	stub.setzen(1, Fracht.ART_ID_PHASE, 0, 2555591991)
	var f: Fracht = Fracht.new(KernEinstellungen.new(), RegeldatenR0.regeldaten())
	f.zufall_setzen(stub.zufall_wert)
	_start(f)
	var gezogen: Array[Vector3i] = []
	for aufruf: Vector3i in stub.protokoll:
		if aufruf.y == Fracht.ART_ID_PHASE:
			assert_bool(gezogen.has(aufruf)).is_false()
			gezogen.append(aufruf)
	assert_int(gezogen.size()).is_greater(0)


# AC-B1: nachfrage_faktor liest die Zeit aus dem Register, beim Start und nach dem Laden.
func test_ac_b1_lesesichten_nach_start_und_laden() -> void:
	var f: Fracht = _fracht()
	_start(f, T0)
	assert_bool(f.api().nachfrage_faktor(1, 2000, 100)).is_true()
	assert_int(f.zustand().faktor_ende_s(1)).is_equal(T0 + 100)
	var g: Fracht = _fracht()
	g.zustand().aufkommen_setzen(1, 480)
	g.nach_laden_ableiten(_register(T0 + 500))
	assert_bool(g.api().nachfrage_faktor(1, 2000, 100)).is_true()
	assert_int(g.zustand().faktor_ende_s(1)).is_equal(T0 + 600)


# AC-B2: nach dem Laden gilt das nächste Wandel-Ereignis 00:00 des Folgetags; nach dem Wandel Folgetag.
func test_ac_b2_wandel_nach_laden_und_folgetag() -> void:
	var f: Fracht = _fracht()
	f.nach_laden_ableiten(_register(T0 + 3))
	var tag: int = f.naechster_wandel_s()
	assert_int(tag % 86400).is_equal(0)
	assert_int(f.geplante_ereignisse()[0].zeit).is_equal(tag)
	var e: Ereignis = Ereignis.new()
	e.zeit = tag
	e.art = Fracht.EREIGNIS_NACHFRAGE_WANDEL
	f.ereignis_behandeln(e)
	assert_int(f.naechster_wandel_s()).is_equal(tag + 86400)


# AC-B3: der Wandel entfernt die Tageszähler; der Abschnitt gleicht dem eines Standes ohne sie.
func test_ac_b3_tageszaehler_entfernt_und_pruefsumme_gleich() -> void:
	var f: Fracht = _fracht()
	_start(f)
	var sauber: Fracht = _fracht()
	_start(sauber)
	f.zustand().abgeliefert_buchen(1, 3, 40)
	sauber.zustand().abgeliefert_buchen(1, 3, 40)
	f.zustand().abgeliefert_heute_leeren()
	assert_array(f.zustand().abgeliefert_heute_besitzer()).is_empty()
	assert_int(f.zustand().abgeliefert_gesamt(1)).is_equal(40)
	sauber.zustand().abgeliefert_heute_leeren()
	assert_int(_summe(f)).is_equal(_summe(sauber))
	var ohne: Fracht = _fracht()
	_start(ohne)
	ohne.zustand().abgeliefert_gesamt_setzen(1, 40)
	assert_int(_summe(f)).is_equal(_summe(ohne))


func _summe(f: Fracht) -> int:
	var s: AbschnittSchreiber = AbschnittSchreiber.new()
	s.schluessel = f.schluessel()
	s.version = f.version()
	f.abschnitt_schreiben(s)
	var a: Array[AbschnittSchreiber] = [s]
	return Pruefsumme.ueber_abschnitte(a).wert


# AC-55: E_fracht 130 beim Start, 257 bei doppeltem aufkommen, 577 mit allen Häfen an T_min_s.
func test_ac55_budgetformel() -> void:
	var regeln: FrachtRegeln = RegeldatenR0.regeldaten()
	var auf: Dictionary[int, int] = {}
	for h: int in FnWelt12.haefen():
		auf[h] = FnWelt12.aufkommen(h)
	var fehler: Fehlerzaehler = Fehlerzaehler.new()
	assert_int(Ereignisbudget.e_fracht(regeln, auf, fehler)).is_equal(130)
	var doppelt: Dictionary[int, int] = {}
	var schnell: Dictionary[int, int] = {}
	for h: int in auf.keys():
		doppelt[h] = auf[h] * 2
		schnell[h] = 1_000_000
	assert_int(Ereignisbudget.e_fracht(regeln, doppelt, fehler)).is_equal(257)
	assert_int(Ereignisbudget.e_fracht(regeln, schnell, fehler)).is_equal(Ereignisbudget.ANTEIL_MAX_JE_TAG)
