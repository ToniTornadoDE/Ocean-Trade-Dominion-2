## Prüft `stichtag_rechnen` von Wirtschaft, Schritte 1 bis 4 (Story 014, GDD AC-14, AC-26, AC-27).
extends GdUnitTestSuite

const T_KAUF: int = 10_800
const T_STICHTAG_1: int = 21_600
const T_STICHTAG_2: int = 64_800


## LesesichtRegister mit einstellbarer Weltsekunde.
class ZeitRegister extends LesesichtRegister:
	var sekunde: int = 0

	func laufzeit_s() -> int:
		return sekunde


func _wirtschaft(port: FehlerPort, flotte: SrLesesichtDouble, zeit: int) -> Wirtschaft:
	var besitzer: Array[int] = [1]
	var w: Wirtschaft = Wirtschaft.new(KernEinstellungen.new(), RegeldatenWa0.regeldaten(),
			WeltdatenW1.new(), flotte, besitzer)
	w.fehler_port_setzen(port)
	var register: ZeitRegister = ZeitRegister.new()
	register.sekunde = zeit
	w.startzustand_anlegen(Gruendung.new(), register)
	return w


# AC-14
func test_kauf_legt_marke_an_und_betrieb_zaehlt_ab_kaufsekunde() -> void:
	var port: FehlerPort = FehlerPort.new()
	var flotte: SrLesesichtDouble = SrLesesichtDouble.new()
	flotte.flotte_setzen(1, 1, 2)
	var w: Wirtschaft = _wirtschaft(port, flotte, T_KAUF)
	w.konto(1).periode.beginn_s = 0

	assert_bool(w.kauf_buchen(1, 7_200_000, Wirtschaft.KAUF_ART_SCHIFF, 1)).is_true()
	var k: Konto = w.konto(1)
	assert_int(k.kasse).is_equal(2_800_000)
	assert_int(k.zeile_suchen(0, HauptbuchZeile.Art.KAUF).betrag).is_equal(7_200_000)
	assert_int(k.kaufmarken.size()).is_equal(1)
	assert_int(k.kaufmarken[0].kaufsekunde).is_equal(T_KAUF)

	var ergebnis: StichtagErgebnis = w.stichtag_rechnen(k, T_STICHTAG_1)

	assert_int(ergebnis.betrieb).is_equal(300_000)
	assert_int(k.kasse).is_equal(2_500_000)
	assert_int(port.wert()).is_equal(0)


# AC-14, zweiter Teil
func test_kauf_einer_anderen_art_legt_keine_marke_an() -> void:
	var w: Wirtschaft = _wirtschaft(FehlerPort.new(), SrLesesichtDouble.new(), T_KAUF)

	assert_bool(w.kauf_buchen(1, 1_000, Wirtschaft.KAUF_ART_SCHIFF + 1, 0)).is_true()

	assert_int(w.konto(1).kaufmarken.size()).is_equal(0)


# Vorbedingung: Marke und Flotte teilen den Klassenschlüssel
func test_klassenschluessel_von_marke_und_flotte_sind_gleich() -> void:
	var w: Wirtschaft = _wirtschaft(FehlerPort.new(), SrLesesichtDouble.new(), T_KAUF)
	w.kauf_buchen(1, 1_000, Wirtschaft.KAUF_ART_SCHIFF, 2)

	assert_str(String(w.konto(1).kaufmarken[0].klasse)).is_equal(String(Wirtschaft.klassen_schluessel(2)))
	assert_str(String(Wirtschaft.klassen_schluessel(1))).is_not_equal(
			String(Wirtschaft.klassen_schluessel(2)))


# Marken ohne passende Flotte: E+1, Betrieb der Klasse 0
func test_marke_ohne_schiff_in_der_flotte_meldet_fehler_und_bucht_betrieb_null() -> void:
	var port: FehlerPort = FehlerPort.new()
	var w: Wirtschaft = _wirtschaft(port, SrLesesichtDouble.new(), T_KAUF)
	w.kauf_buchen(1, 1_000, Wirtschaft.KAUF_ART_SCHIFF, 1)
	w.konto(1).periode.beginn_s = 0
	var kasse_vorher: int = w.konto(1).kasse

	var ergebnis: StichtagErgebnis = w.stichtag_rechnen(w.konto(1), T_STICHTAG_1)

	assert_int(ergebnis.betrieb).is_equal(0)
	assert_int(w.konto(1).kasse).is_equal(kasse_vorher)
	assert_int(port.wert()).is_equal(1)


# AC-26
func test_dispo_nach_saldo_zahlt_zinsen_mit_deckel() -> void:
	var flotte: SrLesesichtDouble = SrLesesichtDouble.new()
	flotte.flotte_setzen(1, 1, 1)
	var w: Wirtschaft = _wirtschaft(FehlerPort.new(), flotte, 0)
	var seams: WirtschaftSeams = WirtschaftSeams.new(true)
	var k: Konto = w.konto(1)
	seams.kasse_setzen(k, 100_000)
	k.periode.beginn_s = T_STICHTAG_1
	k.periode.erloese = 200_000

	var ergebnis: StichtagErgebnis = w.stichtag_rechnen(k, T_STICHTAG_2)

	assert_int(ergebnis.saldo).is_equal(-200_000)
	assert_int(ergebnis.kasse_nach_saldo).is_equal(-100_000)
	assert_int(ergebnis.zinsen).is_equal(1_000)
	assert_int(k.kasse).is_equal(-101_000)
	assert_int(k.zustand()).is_equal(Konto.Zustand.IM_DISPO)


# AC-27
func test_positiver_saldo_gleicht_dispo_aus_ohne_zinsen_und_tilgung() -> void:
	var flotte: SrLesesichtDouble = SrLesesichtDouble.new()
	flotte.flotte_setzen(1, 1, 1)
	var w: Wirtschaft = _wirtschaft(FehlerPort.new(), flotte, 0)
	var seams: WirtschaftSeams = WirtschaftSeams.new(true)
	var k: Konto = w.konto(1)
	seams.kasse_setzen(k, -300_000)
	k.periode.beginn_s = T_STICHTAG_1
	k.periode.erloese = 1_160_000

	var ergebnis: StichtagErgebnis = w.stichtag_rechnen(k, T_STICHTAG_2)

	assert_int(ergebnis.saldo).is_equal(760_000)
	assert_int(k.kasse).is_equal(460_000)
	assert_int(ergebnis.zinsen).is_equal(0)
	assert_int(ergebnis.tilgung).is_equal(0)
	assert_int(k.zustand()).is_equal(Konto.Zustand.GEDECKT)


# Schritt 4: Tilgung aus dem Saldo, Schuld und Kasse sinken
func test_tilgung_senkt_schuld_und_kasse_um_den_tilgungsanteil() -> void:
	var flotte: SrLesesichtDouble = SrLesesichtDouble.new()
	flotte.flotte_setzen(1, 1, 1)
	var w: Wirtschaft = _wirtschaft(FehlerPort.new(), flotte, 0)
	var seams: WirtschaftSeams = WirtschaftSeams.new(true)
	var k: Konto = w.konto(1)
	seams.kasse_setzen(k, 1_000_000)
	seams.schuld_setzen(k, 5_000_000)
	k.periode.beginn_s = T_STICHTAG_1
	k.periode.erloese = 1_400_000

	var ergebnis: StichtagErgebnis = w.stichtag_rechnen(k, T_STICHTAG_2)

	# saldo 1 000 000; zinsen min(50 000, 210 000) = 50 000; tilgung rund(1 000 000 * 300 / 1000) = 300 000
	assert_int(ergebnis.saldo).is_equal(1_000_000)
	assert_int(ergebnis.zinsen).is_equal(50_000)
	assert_int(ergebnis.tilgung).is_equal(300_000)
	assert_int(k.schuld).is_equal(4_700_000)
	assert_int(k.kasse).is_equal(1_000_000 + 1_000_000 - 50_000 - 300_000)
