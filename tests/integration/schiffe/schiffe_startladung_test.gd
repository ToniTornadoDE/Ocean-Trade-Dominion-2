## Das Startschiff legt beladen ab (Schiffe und Reisen Story 037, GDD Regeln 2 und 5, AC-15, AC-35 Zeile 3a; ADR-0005 §8,
## Nachtrag 2026-12-24): Die Startzuteilung nimmt den Posten der Startladung an, und er ist an Bord, bevor das Schiff in
## derselben Sekunde ablegt. Echte Fracht, echter Engpass, echte Schiffe; das Liniennetz zeichnet seine Aufrufe auf.
extends GdUnitTestSuite

const T: int = FrachtSchiffeAufbau.T
const BESITZER: int = FrachtSchiffeAufbau.BESITZER
const LINIE: int = FrachtSchiffeAufbau.LINIE
const HEIMAT: int = 1
const ZWEITER: int = 2
const MENGE: int = 120
const NUMMER: int = 1


## Liniennetz-Fake, der Reservierungen und Abfahrten zählt.
class LiniennetzZaehler extends "res://tests/fixtures/schiffe/liniennetz_api_fake.gd":
	var reserviert: Array[Array] = []
	var gefahren: Array[Array] = []

	func abfahrt_reservieren(linie: int, richtung: Linie.Richtung, t_bereit: int) -> Reservierung:
		reserviert.append([linie, richtung, t_bereit])
		return super.abfahrt_reservieren(linie, richtung, t_bereit)

	func abfahrt_erfolgt(linie: int, richtung: Linie.Richtung, t_jetzt: int) -> void:
		gefahren.append([linie, richtung, t_jetzt])


var _a: FrachtSchiffeAufbau = null
var _netz: LiniennetzZaehler = null


func before_test() -> void:
	var befund: LadeBefund = RegeldatenLader.new().laden(
			FileAccess.get_file_as_string("res://assets/data/regeldaten/regeldaten.json"), "", "", "")
	assert_bool(befund.ist_gueltig()).is_true()
	_a = FrachtSchiffeAufbau.bauen(befund.regeln.ereignisphasen())
	_netz = LiniennetzZaehler.new()
	_a.basis.schiffe.apis_verdrahten(ApiRegister.new(&"schiffe", {
		ApiRegister.angebot_schluessel(&"liniennetz", &"LiniennetzApi"): _netz,
		ApiRegister.angebot_schluessel(&"fracht", &"FrachtApi"): _a.huelle,
		ApiRegister.angebot_schluessel(&"engpass", &"EngpassApi"): _a.basis.engpass.api(),
	}))


# Startschiff wie bei der Gründung, mit einer Startladung von [param menge] TEU (0: kein Posten). Liefert den Posten.
func _startschiff(menge: int) -> Posten:
	var api: SchiffeApi = _a.basis.schiffe.api()
	api.schiff_anlegen(FrachtSchiffeAufbau.schiff_quelle(NUMMER), BESITZER, HEIMAT, FrachtSchiffeAufbau.KLASSE_K)
	var posten: Posten = _a.basis.fracht.api().startladung(BESITZER, HEIMAT, ZWEITER, menge)
	api.startzuteilung_setzen(BESITZER, LINIE, 1, posten)
	return posten


func _schiff() -> Schiff:
	return _a.basis.schiffe.zustand().schiff(FrachtSchiffeAufbau.schiff_quelle(NUMMER))


# AC-15 und AC-35 Zeile 3a: mit und ohne Posten Unzugeteilt → Fährt in Sekunde T.
func test_das_startschiff_faehrt_mit_genau_dem_uebergebenen_posten(menge: int,
		_test_parameters := [[MENGE], [0]]) -> void:
	var posten: Posten = _startschiff(menge)

	var s: Schiff = _schiff()
	assert_int(s.zustand).is_equal(SchiffZustand.Wert.FAEHRT)
	assert_int(s.t_start).is_equal(T)
	assert_int(s.posten.size()).is_equal(1 if menge > 0 else 0)
	if menge > 0:
		assert_object(s.posten[0]).is_same(posten)
	assert_int(s.ladung_teu()).is_equal(menge)
	assert_array(_netz.reserviert).is_equal([[LINIE, Linie.Richtung.HIN, T]])
	assert_array(_netz.gefahren).is_equal([[LINIE, Linie.Richtung.HIN, T]])
	assert_int(_a.huelle.anzahl(&"ladung_holen")).is_equal(0)
	assert_int(_a.basis.fehler_s.wert).is_equal(0)


# Der Heimatkai bleibt frei: Das Startschiff fragt keinen Kai an.
func test_das_startschiff_belegt_keinen_kai() -> void:
	_startschiff(MENGE)
	assert_int(_a.basis.engpass.api().kai_anfragen(FrachtSchiffeAufbau.schiff_quelle(9), HEIMAT)).is_equal(
			EngpassApi.Antwort.AM_KAI)


# Kein zusätzliches Ereignis: Geplant ist nur die Ankunft, zur selben Zeit wie ohne Ladung.
func test_die_startladung_plant_kein_ereignis() -> void:
	_startschiff(MENGE)
	var plan: Array[Ereignis] = _a.basis.schiffe.geplante_ereignisse()
	assert_int(plan.size()).is_equal(1)
	assert_str(String(plan[0].art)).is_equal(String(SchiffeSystem.EREIGNIS_ANKUNFT))
	assert_int(plan[0].zeit).is_equal(_schiff().t_ankunft)


# Drittes Kriterium: genau eine Abgabe am zweiten Hafen, danach ist der Posten von Bord.
func test_die_ankunft_gibt_den_posten_genau_einmal_ab() -> void:
	var posten: Posten = _startschiff(MENGE)

	_a.laufen(_schiff().t_ankunft, func(_e: Ereignis) -> void: pass)

	var s: Schiff = _schiff()
	assert_int(s.zustand).is_equal(SchiffZustand.Wert.AM_KAI)
	assert_int(s.hafen).is_equal(ZWEITER)
	assert_bool(s.posten.has(posten)).is_false()
	assert_int(_a.huelle.anzahl(&"ladung_abgeben")).is_equal(1)
	assert_array(_a.huelle.aufrufe.filter(func(a: Dictionary) -> bool: return a["methode"] == &"ladung_abgeben")[0]["posten"]) \
			.is_equal([posten])
	assert_int(_a.wirtschaft.abgeliefert.size()).is_equal(1)
	assert_int(_a.wirtschaft.abgeliefert[0].menge).is_equal(MENGE)
	assert_int(_a.basis.fehler_s.wert).is_equal(0)


# Ein Posten gilt nur für das Schiff, das sofort ablegt: Die gewöhnliche Zuteilung kennt ihn nicht.
func test_ein_spaeter_zugeteiltes_schiff_beginnt_am_kai_ohne_startladung() -> void:
	_startschiff(MENGE)
	_a.schiff_zuteilen(NUMMER + 1, HEIMAT, 2)
	var s: Schiff = _a.basis.schiffe.zustand().schiff(FrachtSchiffeAufbau.schiff_quelle(NUMMER + 1))
	assert_int(s.zustand).is_equal(SchiffZustand.Wert.AM_KAI)
	assert_int(s.ladung_teu()).is_equal(0)
