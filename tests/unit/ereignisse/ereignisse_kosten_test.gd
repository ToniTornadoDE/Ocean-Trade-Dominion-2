## Prüft die Kosten von Ereignisse je Spieltag (Ereignisse Story 011; GDD AC-34, TR-ereignisse-010).
## AC-34 zählt im Testbau-Lauf ohne Messbau, nur Anzahlen. Die Sonde läuft getrennt im Messbau: mit der
## virtuellen Uhr deterministisch, mit der Wanduhr als Messbefund (nur Zählungen sind zugesichert, nie Zeiten).
extends GdUnitTestSuite

const REGELDATEN_PFAD: String = "res://assets/data/regeldaten/regeldaten.json"
const WELT_SEED: int = 20261214
const PHASEN: Dictionary = {&"ereignis_planen": 3, &"ereignis_beginn": 4, &"ereignis_ende": 4}
const ART_PLANEN: int = 40
const TAG_S: int = 86400
const TAGE: int = 14
const ABSTAND_S: int = 43200
const PLANUNGEN: int = 28


## Uhr des Messbefunds: echte Wanduhr. Sie dient nur der Messung; Zusicherungen hängen nie an ihr.
class WanduhrScheibe extends ScheibenPort:
	func budget_us() -> int:
		return 8667

	func messen_us() -> int:
		return Time.get_ticks_usec()

	func gedrosselt() -> bool:
		return false


class Lauf extends RefCounted:
	var kern: Kern
	var haus: Ereignisse
	var fn: EvFnDouble
	var start_s: int = 0
	## k nach jedem Spieltag.
	var k_je_tag: Array[int] = []


func _bauen(scheibe: ScheibenPort, messbau: bool) -> Lauf:
	var befund: LadeBefund = RegeldatenLader.new().laden(FileAccess.get_file_as_string(REGELDATEN_PFAD), "", "", "")
	assert_bool(befund.ist_gueltig()).is_true()
	var l: Lauf = Lauf.new()
	var sz: SzFabrik.SzAufbau = SzFabrik.sz_bauen()
	l.haus = Ereignisse.new(KernEinstellungen.new(), befund.ereignis_regeln)
	l.haus.haefen_setzen(FnWelt12.haefen())
	l.fn = EvFnDouble.new()
	var einstellungen: KernEinstellungen = KernEinstellungen.new()
	einstellungen.messbau = messbau
	l.kern = Kern.new(sz.uhr, scheibe, sz.speicher, Regeldaten.new(1, null, PHASEN), null, einstellungen)
	var daten: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(
			SzFabrik.FIXTURE_ORDNER + SzFabrik.KERN_REGELN)) as Dictionary
	assert_bool(l.kern.klasse_b_uebernehmen((daten["klasse_b"] as Dictionary).duplicate())).is_true()
	l.kern.ereignisse_je_sekunde_setzen(7000)
	l.kern.ereignisplan_anmelden(&"ereignisse")
	l.kern.api_anmelden(&"fracht", &"FrachtApi", l.fn)
	for system: Fachsystem in TestsystemeFabrik.testsysteme_alle({&"ereignisse": l.haus}):
		l.kern.modul_registrieren(system)
	assert_bool(l.kern.starten()).is_true()
	var g: Gruendung = Gruendung.new()
	g.name = "Nordsee Linie"
	g.hausfarbe = &"blau"
	g.heimathafen = 1
	g.welt_seed = WELT_SEED
	l.start_s = sz.uhr.jetzt_s()
	assert_int(l.kern.welt_gruenden(g)).is_greater_equal(0)
	# 14 Tage ab S bis S + 1 209 599, Tag für Tag, damit jeder Spieltag einzeln zählbar bleibt.
	var stub: ZwStub = ZwStub.new()
	var w: int = l.haus.zustand().quelle
	for k: int in PLANUNGEN:
		stub.setzen(w, ART_PLANEN, 8 * k + 4, 0)
	l.haus.zufall_setzen(stub.zufall_wert)
	for tag: int in TAGE:
		sz.uhr.vorwaerts(TAG_S if tag > 0 else TAG_S - 1)
		l.kern.zeit_pruefen()
		var n: int = 0
		while l.kern.arbeit_offen() and n < 10000:
			l.kern.bild()
			n += 1
		l.k_je_tag.append(l.haus.zustand().k)
	# Der Stub lebt bis hier; danach gehört er dem Lauf nicht mehr.
	assert_int(stub.protokoll.size()).is_equal(PLANUNGEN * 5)
	return l


func _aktive(l: Lauf) -> int:
	var n: int = 0
	for e: EreignisEintrag in l.haus.zustand().eintraege():
		if e.zustand == EreignisEintrag.AKTIV:
			n += 1
	return n


# AC-34: Abstand immer 43 200 s: 28 Planungen in 14 Tagen, je Spieltag genau 2, am Ende k = 28; höchstens je 28
# Beginne und Enden, zusammen höchstens 84 Kern-Ereignisse. Der Lauf misst keine Zeit.
func test_ac34_vierzehn_tage_28_planungen_und_hoechstens_84_ereignisse() -> void:
	var l: Lauf = _bauen(FakeScheibe.new(), false)
	assert_int(l.haus.zustand().k).is_equal(PLANUNGEN)
	assert_int(l.k_je_tag.size()).is_equal(TAGE)
	var vorher: int = 0
	for tag: int in TAGE:
		# Tag 0 reicht bis S + 86 399, der letzte Tag bis S + 1 209 599 (Planung j liegt bei S + 43 200 j).
		assert_int(l.k_je_tag[tag] - vorher).is_equal(2)
		vorher = l.k_je_tag[tag]
	var beginne: int = l.fn.aufrufe.size()
	var enden: int = beginne - _aktive(l)
	assert_int(beginne).is_less_equal(PLANUNGEN)
	assert_int(enden).is_less_equal(PLANUNGEN)
	assert_int(PLANUNGEN + beginne + enden).is_less_equal(84)
	assert_int(l.haus.zustand().naechste_planung).is_equal(l.start_s + ABSTAND_S * PLANUNGEN)
	assert_int(l.haus.fehlerzaehler()).is_equal(0)
	assert_int(l.kern.fehler_wert()).is_equal(0)
	assert_object(l.kern.kosten_sonde()).is_not_null()
	assert_array(l.kern.kosten_sonde().arten()).is_empty()


# TR-ereignisse-010 (deterministisch): Die Sonde bucht je Art genau die Ereignisse des Laufs; mit der virtuellen
# Uhr (100 µs je Aufruf) liegt kein Maximum über `c_max_us`.
func test_sonde_bucht_je_ereignisart_anzahl_summe_und_maximum_mit_virtueller_uhr() -> void:
	var l: Lauf = _bauen(FakeScheibe.new(8667, 100), true)
	var sonde: EreignisKostenSonde = l.kern.kosten_sonde()
	var beginne: int = l.fn.aufrufe.size()
	assert_array(sonde.arten()).contains_exactly([&"ereignis_planen", &"ereignis_beginn", &"ereignis_ende"])
	assert_int(sonde.anzahl(&"ereignis_planen")).is_equal(PLANUNGEN)
	assert_int(sonde.anzahl(&"ereignis_beginn")).is_equal(beginne)
	assert_int(sonde.anzahl(&"ereignis_ende")).is_equal(beginne - _aktive(l))
	for art: StringName in sonde.arten():
		assert_int(sonde.summe_us(art)).is_equal(100 * sonde.anzahl(art))
		assert_int(sonde.maximum_us(art)).is_equal(100)
	assert_array(sonde.durchgefallen()).is_empty()


# TR-ereignisse-010 (Messbefund): Wanduhr. Zugesichert sind nur die Zählungen; Anzahl, Summe, Maximum je Art
# und die durchgefallenen Arten stehen im Protokoll. Der Wert ist ein Befund, kein Grenzwert dieses Systems.
func test_sonde_messbefund_mit_wanduhr_protokolliert_die_drei_arten() -> void:
	var l: Lauf = _bauen(WanduhrScheibe.new(), true)
	var sonde: EreignisKostenSonde = l.kern.kosten_sonde()
	for art: StringName in sonde.arten():
		print("ereignisse-kosten: %s anzahl=%d summe_us=%d max_us=%d mittel_us=%d" % [art, sonde.anzahl(art),
				sonde.summe_us(art), sonde.maximum_us(art), sonde.mittel_us(art)])
	print("ereignisse-kosten: durchgefallen=%s" % [sonde.durchgefallen()])
	assert_array(sonde.arten()).contains_exactly([&"ereignis_planen", &"ereignis_beginn", &"ereignis_ende"])
	assert_int(sonde.anzahl(&"ereignis_planen")).is_equal(PLANUNGEN)
