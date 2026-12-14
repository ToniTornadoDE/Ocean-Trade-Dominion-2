## Vergleicht die Vorschau mit dem echten Kommando (Schiffe Story 030, GDD AC-47 Teil 2, ADR-0005 §3):
## dieselben Schiffe, dieselbe früheste Ankunft. Aufbau wie `schiffe_zuteilen_ueberfuehrung_test.gd`.
extends GdUnitTestSuite

const LiniennetzFake: GDScript = preload("res://tests/fixtures/schiffe/liniennetz_api_fake.gd")
const SPIELER: int = 1
const L: int = 100
const T: int = 1794200000
const STUFEN: Array[int] = [86400, 43200, 28800, 21600]
const KLASSE_K: StringName = &"1"


class KeineQuelle extends UmlaufQuelle:
	func umlauf_s(_haefen: Array[int], _bezugsklasse: int) -> int:
		return UmlaufQuelle.KEINE


class Register extends LesesichtRegister:
	var liniennetz: LiniennetzLesesicht = null

	func sicht(schluessel: StringName) -> Lesesicht:
		return liniennetz if schluessel == &"liniennetz" else null

	func laufzeit_s() -> int:
		return T


func _bauen(hafen_je_schiff: Array[int]) -> SchiffeSystem:
	var haus: SchiffeSystem = SchiffeSystem.new(KernEinstellungen.new(), SchiffeFixture.regeldaten(),
			SchiffeFixture.welt_leser())
	haus.fehler_port_setzen(FehlerPort.new(Fehlerzaehler.new()))
	var ln: LiniennetzRegeldaten.Pruefung = LiniennetzRegeldaten.pruefen(STUFEN, 4, 12, 6, 250)
	var netz: Liniennetz = Liniennetz.new(KernEinstellungen.new(), ln.regeldaten,
			WeltLeser.aus_abschnitt(WeltMini.daten()))
	var haefen: Array[int] = [1, 2, 3]
	netz.zustand().setzen(Linie.new(L, SPIELER, haefen, 1))
	var register: Register = Register.new()
	register.liniennetz = LiniennetzLesesicht.aufbauen(netz.zustand(), ln.regeldaten,
			KeineQuelle.new(), {} as Dictionary[int, int], T)
	var angebot: Dictionary = {
		ApiRegister.angebot_schluessel(&"liniennetz", &"LiniennetzApi"): LiniennetzFake.new(),
		ApiRegister.angebot_schluessel(&"fracht", &"FrachtApi"): FrachtDouble.new(),
		ApiRegister.angebot_schluessel(&"engpass", &"EngpassApi"): EngpassDouble.new(),
	}
	haus.apis_verdrahten(ApiRegister.new(&"schiffe", angebot))
	haus.nach_laden_ableiten(register)
	var quelle: int = 1000
	for h: int in hafen_je_schiff:
		haus.zustand().schiff_setzen(Schiff.new(quelle, SPIELER, KLASSE_K, h))
		quelle += 1
	return haus


# Die Vorschau liest vor dem Kommando; danach zählen die Überführungen und ihre früheste `t_ankunft` dasselbe.
func test_vorschau_und_kommando_liefern_dieselben_schiffe_und_fruehste_ankunft() -> void:
	var haus: SchiffeSystem = _bauen([6, 4, 1])
	var sicht: SchiffeLesesicht = SchiffeLesesicht.aufbauen(haus.zustand(), SchiffeFixture.welt_leser(),
			SchiffeFixture.regeldaten(), haus._lesesichten.sicht(&"liniennetz") as LiniennetzLesesicht, T)
	var v: ZuteilungVorschau = sicht.zuteilung_vorschau(L, 3)
	haus.schiffszahl_teilwirkung(SPIELER, L, 3)
	var zugeteilt: int = 0
	var frueheste: int = ZuteilungVorschau.KEINE
	for s: Schiff in haus.zustand().schiffe():
		if s.linie != L:
			continue
		zugeteilt += 1
		if s.zustand == SchiffZustand.Wert.UEBERFUEHRUNG and (frueheste == ZuteilungVorschau.KEINE or s.t_ankunft < frueheste):
			frueheste = s.t_ankunft
	assert_int(zugeteilt).is_equal(3)
	assert_int(v.betroffene).is_equal(zugeteilt)
	assert_int(v.fruehste_ankunft).is_equal(frueheste)
	assert_int(frueheste).is_equal(T + 9000)
