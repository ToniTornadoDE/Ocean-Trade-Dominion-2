## Messung des Ereignisbudgets (Fracht Story 013, AC-56, AC-B2, AC-B4 Teil): 30 Spieltage ohne Linien
## über Warteschlange, [EreignisLauf] und [Ereignisstrom] des Kerns. `FN-Welt12`, `R0`, `ZW-Stub` mit
## Rückfallwerten. Der Lauf ersetzt den Host: er reiht `geplante_ereignisse()` nach jedem Schritt ein.
extends GdUnitTestSuite

const T0: int = 1794096000 - (1794096000 % 86400)
const TAGE: int = 30
const ID_WANDEL: int = 1
const PHASE_WANDEL: int = 5
const PHASE_ENTSTEHT: int = 10


class Register extends LesesichtRegister:
	var zeit: int = 0

	func laufzeit_s() -> int:
		return zeit


var _geplant: Dictionary = {}


func _einreihen(f: Fracht, lauf: EreignisLauf) -> void:
	for e: Ereignis in f.geplante_ereignisse():
		var schluessel: String = "%s/%d/%d" % [e.art, e.quelle, e.zeit]
		if _geplant.has(schluessel):
			continue
		_geplant[schluessel] = true
		var phase: int = PHASE_WANDEL if e.art == Fracht.EREIGNIS_NACHFRAGE_WANDEL else PHASE_ENTSTEHT
		assert_bool(lauf.ereignis_planen(e, phase)).is_true()


func _regionen() -> Dictionary[int, int]:
	var r: Dictionary[int, int] = {}
	for h: int in FnWelt12.haefen():
		r[h] = FnWelt12.region(h)
	return r


# AC-56 und AC-B2: Zahl der Ereignisse je Tag nahe E_fracht, nie über 1154; Wandel an jedem Tag.
func test_ac56_ereignisse_je_spieltag() -> void:
	var regeln: FrachtRegeln = RegeldatenR0.regeldaten()
	var f: Fracht = Fracht.new(KernEinstellungen.new(), regeln)
	var stub: ZwStub = ZwStub.new()
	f.zufall_setzen(stub.zufall_wert)
	f.regionen_setzen(_regionen())
	var reg: Register = Register.new()
	reg.zeit = T0
	f.startzustand_anlegen(Gruendung.new(), reg)
	var fehler: Fehlerzaehler = Fehlerzaehler.new()
	var schlange: EreignisWarteschlange = EreignisWarteschlange.new()
	var lauf: EreignisLauf = EreignisLauf.new(schlange, Spielzeit.new(T0), fehler, [f], 7000)
	var strom: Ereignisstrom = Ereignisstrom.new({Fracht.EREIGNIS_NACHFRAGE_WANDEL: ID_WANDEL,
			Fracht.EREIGNIS_FRACHT_ENTSTEHT: 2}, {}, 1_000_000)
	strom.abonnieren(1_000_000)
	lauf.strom_setzen(strom)
	var wandel: PackedInt64Array = PackedInt64Array()
	var entsteht: PackedInt64Array = PackedInt64Array()
	wandel.resize(TAGE)
	entsteht.resize(TAGE)
	var geplant_je_hafen_ok: bool = true
	var e_summe: int = 0
	var tag_ende: int = T0
	for tag: int in TAGE:
		tag_ende = T0 + (tag + 1) * 86400 - 1
		e_summe += Ereignisbudget.e_fracht(regeln, Ereignisbudget.aufkommen_aus(f.zustand()), Fehlerzaehler.new())
		_einreihen(f, lauf)
		while lauf.schritt(tag_ende) != EreignisLauf.SCHRITT_NICHTS:
			_einreihen(f, lauf)
		_einreihen(f, lauf)
		var werte: PackedInt64Array = strom.entnehmen(1_000_000)
		for i: int in range(0, werte.size(), Ereignisstrom.WERTE_JE_EINTRAG):
			assert_int(int(werte[i] - T0) / 86400).is_equal(tag)
			if werte[i + 1] == ID_WANDEL:
				wandel[tag] += 1
			else:
				entsteht[tag] += 1
		var n_entsteht: int = 0
		for e: Ereignis in f.geplante_ereignisse():
			if e.art == Fracht.EREIGNIS_FRACHT_ENTSTEHT:
				n_entsteht += 1
		geplant_je_hafen_ok = geplant_je_hafen_ok and n_entsteht == FnWelt12.haefen().size()
	assert_bool(geplant_je_hafen_ok).is_true()
	assert_int(fehler.wert).is_equal(0)
	var summe: int = 0
	var maximum: int = 0
	for tag: int in TAGE:
		# Das erste Wandel-Ereignis liegt auf 00:00 des Folgetags: Tag 0 hat keines, danach genau eines.
		assert_int(int(wandel[tag])).is_equal(0 if tag == 0 else 1)
		var n: int = int(wandel[tag] + entsteht[tag])
		summe += n
		maximum = maxi(maximum, n)
	assert_int(maximum).is_less_equal(2 * Ereignisbudget.ANTEIL_MAX_JE_TAG)
	print("fracht-ereignisbudget: summe=%d e_summe=%d maximum=%d" % [summe, e_summe, maximum])
	# Mittel höchstens 10 % über E_fracht des Tages (ganzzahlig).
	assert_int(summe * 10).is_less_equal(e_summe * 11)
	assert_int(f.zustand().ladungen_anzahl()).is_greater(0)
