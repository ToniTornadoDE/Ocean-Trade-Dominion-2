## Prüft den [Startweg] am echten Kern (ereignisse/008 AC-B1, fracht/029 AC-B2, Sprint 18 Lane H).
## Der Test setzt den Startweg, wie ihn der Host ruft, sobald er Systeme registriert: vor `Kern.starten` die
## Anmeldung, danach Häfen und Regionen aus dem [WeltLeser] der echten Regeldaten.
extends GdUnitTestSuite

const REGELDATEN_PFAD: String = "res://assets/data/regeldaten/regeldaten.json"
const FrachtFake: GDScript = preload("res://tests/fixtures/liniennetz-und-takt/fracht_api_fake.gd")
const WELT_SEED: int = 20261214
const PHASEN: Dictionary = {&"ereignis_planen": 3, &"ereignis_beginn": 4, &"ereignis_ende": 4,
		&"nachfrage_wandel": 5, &"fracht_entsteht": 10}


## Fracht, die ihre Regionentabelle lesbar macht.
class RegionenFracht extends Fracht:
	func regionen_lesen() -> Dictionary[int, int]:
		return _regionen


class Aufbau extends RefCounted:
	var sz: SzFabrik.SzAufbau
	var kern: Kern
	var welt: WeltLeser
	var ereignisse: Ereignisse
	var fracht: RegionenFracht


func _befund() -> LadeBefund:
	var befund: LadeBefund = RegeldatenLader.new().laden(FileAccess.get_file_as_string(REGELDATEN_PFAD), "", "", "")
	assert_bool(befund.ist_gueltig()).is_true()
	return befund


# Baut den Kern mit Ereignisse und Fracht; mit `startweg` ruft der Test die Hilfe, sonst nichts.
func _bauen(startweg: bool, mit_fracht: bool = false) -> Aufbau:
	var befund: LadeBefund = _befund()
	var a: Aufbau = Aufbau.new()
	a.welt = befund.regeln.welt
	a.sz = SzFabrik.sz_bauen()
	a.ereignisse = Ereignisse.new(KernEinstellungen.new(), befund.ereignis_regeln)
	a.kern = Kern.new(a.sz.uhr, a.sz.scheibe, a.sz.speicher, Regeldaten.new(1, a.welt, PHASEN), null, KernEinstellungen.new())
	var vorgaben: Dictionary = {&"ereignisse": a.ereignisse}
	if mit_fracht:
		a.fracht = RegionenFracht.new(KernEinstellungen.new(), RegeldatenR0.regeldaten())
		vorgaben[&"fracht"] = a.fracht
		a.kern.api_anmelden(&"fracht", &"FrachtApi", a.fracht.api())
		a.kern.api_anmelden(&"engpass", &"EngpassApi", EngpassDouble.new())
		a.kern.api_anmelden(&"wirtschaft", &"WirtschaftApi", WaDouble.new())
	else:
		a.kern.api_anmelden(&"fracht", &"FrachtApi", FrachtFake.new())
	if startweg:
		Startweg.vor_start(a.kern)
	for system: Fachsystem in TestsystemeFabrik.testsysteme_alle(vorgaben):
		a.kern.modul_registrieren(system)
	assert_bool(a.kern.starten()).is_true()
	if startweg:
		assert_bool(Startweg.nach_start(a.kern, a.welt)).is_true()
	return a


func _gruenden(a: Aufbau) -> int:
	var g: Gruendung = Gruendung.new()
	g.name = "Nordsee Linie"
	g.hausfarbe = &"blau"
	g.heimathafen = 1
	g.welt_seed = WELT_SEED
	var start_s: int = a.sz.uhr.jetzt_s()
	assert_int(a.kern.welt_gruenden(g)).is_greater_equal(0)
	return start_s


func _laufen(a: Aufbau, sekunden: int) -> void:
	a.sz.uhr.vorwaerts(sekunden)
	a.kern.zeit_pruefen()
	var n: int = 0
	while a.kern.arbeit_offen() and n < 10000:
		a.kern.bild()
		n += 1


func _warte(a: Aufbau, art: StringName, nummer: int) -> Ereignis:
	for e: Ereignis in a.kern.warteschlange().eintraege_kopieren():
		if e.art == art and e.nummer == nummer:
			return e
	return null


# AC-B1: Mit Startweg ist `ereignisse` angemeldet, die erste Planung eingereiht und die Planung wählt einen Hafen der Welt.
func test_acb1_startweg_meldet_ereignisse_an_und_uebergibt_haefen() -> void:
	var a: Aufbau = _bauen(true)
	var start_s: int = _gruenden(a)
	var planen: Ereignis = _warte(a, Ereignisse.EREIGNIS_PLANEN, 0)
	assert_object(planen).is_not_null()
	assert_int(planen.zeit).is_equal(start_s)
	_laufen(a, 1)
	var e: EreignisEintrag = a.ereignisse.zustand().eintrag(0)
	assert_object(e).is_not_null()
	assert_bool(a.welt.hat_kennung(WeltLeser.ART_HAFEN, e.hafen)).is_true()
	assert_object(_warte(a, Ereignisse.EREIGNIS_BEGINN, 0)).is_not_null()
	assert_int(a.ereignisse.fehlerzaehler()).is_equal(0)
	assert_int(a.kern.fehler_wert()).is_equal(0)


# AC-B1 Gegenprobe: Ohne Startweg reiht der Kern nichts ein.
func test_acb1_ohne_startweg_wird_nichts_eingereiht() -> void:
	var a: Aufbau = _bauen(false)
	_gruenden(a)
	assert_object(_warte(a, Ereignisse.EREIGNIS_PLANEN, 0)).is_null()


# AC-B2: Nach dem Start tragen die Module die Regionen der Weltdaten (Hafen auf `region_id`).
func test_acb2_startweg_setzt_regionen_aus_den_weltdaten_an_fracht() -> void:
	var a: Aufbau = _bauen(true, true)
	var soll: Dictionary[int, int] = {}
	for h: int in a.welt.haefen():
		soll[h] = a.welt.feld(WeltLeser.ART_HAFEN, h, &"region_id")
	assert_int(soll.size()).is_equal(12)
	assert_dict(a.fracht.regionen_lesen()).is_equal(soll)


func _ziele(a: Aufbau) -> Array[int]:
	var ziele: Array[int] = []
	for l: Ladung in a.fracht.zustand().ladungen():
		ziele.append(l.ziel)
	return ziele


# AC-B2: `fracht_entsteht` im echten Kern wählt Ziele mit den Regionen der Weltdaten. Mit leerer Tabelle
# (gleiche Gründung, gleicher Zufall) ergeben sich andere Ziele, also wirkt die Tabelle des Startwegs.
func test_acb2_fracht_entsteht_nutzt_die_regionen_der_weltdaten() -> void:
	var a: Aufbau = _bauen(true, true)
	_gruenden(a)
	_laufen(a, 3 * 86400)
	assert_int(a.kern.fehler_wert()).is_equal(0)
	var b: Aufbau = _bauen(true, true)
	b.fracht.regionen_setzen({})
	_gruenden(b)
	_laufen(b, 3 * 86400)
	assert_int(_ziele(a).size()).is_greater(0)
	assert_array(_ziele(a)).is_not_equal(_ziele(b))


# Vorbedingungen: vor dem Start liefert `nach_start` falsch und ändert nichts.
func test_nach_start_vor_dem_start_liefert_falsch() -> void:
	var befund: LadeBefund = _befund()
	var sz: SzFabrik.SzAufbau = SzFabrik.sz_bauen()
	var kern: Kern = Kern.new(sz.uhr, sz.scheibe, sz.speicher, Regeldaten.new(1, befund.regeln.welt, PHASEN), null, KernEinstellungen.new())
	assert_bool(Startweg.nach_start(kern, befund.regeln.welt)).is_false()
	assert_bool(Startweg.nach_start(null, befund.regeln.welt)).is_false()


# Ohne Weltdaten liefert `nach_start` falsch.
func test_nach_start_ohne_welt_liefert_falsch() -> void:
	var a: Aufbau = _bauen(true)
	assert_bool(Startweg.nach_start(a.kern, null)).is_false()
