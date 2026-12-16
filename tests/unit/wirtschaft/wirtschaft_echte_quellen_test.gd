## Wirtschaft mit den echten Quellen des Hosts (Befund B1, Story 027): `flotte_quelle` ist `null`,
## die
## Weltdaten sind ein [WeltLeser] ohne `kaufpreis` und `klasse_bekannt`. Wirtschaft liest die Flotte
## dann
## über das [LesesichtRegister] des Verlaufs (ADR-0005 §3 und §8, Zeile Wirtschaft nach Schiffe) und
## ergänzt die Weltdaten selbst um `kaufpreis` und `klasse_bekannt`.
extends GdUnitTestSuite

const T_W: int = WirtschaftSchiffeAufbau.T_W
const K: int = WirtschaftSchiffeAufbau.KLASSE_K
const H: int = WirtschaftSchiffeAufbau.KLASSE_H


func _flotten() -> Dictionary:
	return {1: [Vector2i(K, 2), Vector2i(H, 1)], 2: [Vector2i(H, 2)]}


# Der Rahmen kommt aus dem Flottenwert: 2 K und 1 H sind 38 400 000, mal 500 pm.
func test_rahmen_liest_flotte_und_kaufpreis_aus_den_echten_quellen() -> void:
	var a: WirtschaftSchiffeAufbau = WirtschaftSchiffeAufbau.bauen(_flotten(), T_W, false)

	assert_int(a.wirtschaft.lesesicht_aufbauen(1).rahmen).is_equal(19_200_000)
	assert_int(a.wirtschaft.lesesicht_aufbauen(2).rahmen).is_equal(24_000_000)


# Ohne Schiffe ist der Rahmen 0, mit jedem weiteren Schiff steigt er um dessen Kaufpreis mal pm.
func test_rahmen_folgt_der_flotte() -> void:
	var a: WirtschaftSchiffeAufbau = WirtschaftSchiffeAufbau.bauen({}, T_W, false)
	assert_int(a.wirtschaft.lesesicht_aufbauen(1).rahmen).is_equal(0)

	a.schiff_anlegen(1, K)

	assert_int(a.wirtschaft.lesesicht_aufbauen(1).rahmen).is_equal(3_600_000)


# Die Kaufdeckung je Klasse braucht `kaufpreis` der Weltdaten.
func test_deckung_je_klasse_nutzt_den_kaufpreis_der_weltdaten() -> void:
	var a: WirtschaftSchiffeAufbau = WirtschaftSchiffeAufbau.bauen({}, T_W, false)
	var seams: WirtschaftSeams = WirtschaftSeams.new(true)
	seams.kasse_setzen(a.wirtschaft.konto(1), 7_200_000)

	var sicht: WirtschaftLesesicht = a.wirtschaft.lesesicht_aufbauen(1)

	assert_bool(sicht.deckung[K]).is_true()
	assert_bool(sicht.deckung[H]).is_false()


# Der Betrieb der Sicht kommt aus Flotte und `betriebskosten_tag` der echten Quellen.
func test_betrieb_aufgelaufen_liest_die_flotte_des_registers() -> void:
	var a: WirtschaftSchiffeAufbau = WirtschaftSchiffeAufbau.bauen(_flotten(), T_W, false)
	a.spielzeit.vorruecken_auf(T_W + 21_600)

	# 2 K zu 800 000 und 1 H zu 2 600 000 je Tag, davon ein Viertel Tag.
	assert_int(a.wirtschaft.lesesicht_aufbauen(1).betrieb_aufgelaufen).is_equal(1_050_000)


# `kauf_buchen` kennt die Klasse über die Weltdaten: eine Schiffsklasse bucht, die Kennung 99 nicht.
func test_kauf_buchen_kennt_klassen_des_weltleser() -> void:
	var a: WirtschaftSchiffeAufbau = WirtschaftSchiffeAufbau.bauen({}, T_W, false)
	var seams: WirtschaftSeams = WirtschaftSeams.new(true)
	seams.kasse_setzen(a.wirtschaft.konto(1), 10_000_000)

	assert_bool(a.wirtschaft.kauf_buchen(1, 7_200_000, Wirtschaft.KAUF_ART_SCHIFF, K)).is_true()
	assert_int(a.wirtschaft.konto(1).kaufmarken.size()).is_equal(1)
	assert_bool(a.wirtschaft.kauf_buchen(1, 1_000, Wirtschaft.KAUF_ART_SCHIFF, 99)).is_false()
	assert_int(a.wirtschaft.konto(1).kaufmarken.size()).is_equal(1)


# Kaufmarken ohne Schiff verletzen die Invariante; mit dem Schiff im echten Schiffe nicht.
func test_invariante_kaufmarken_liest_die_flotte_des_registers() -> void:
	var a: WirtschaftSchiffeAufbau = WirtschaftSchiffeAufbau.bauen({}, T_W, false)
	var seams: WirtschaftSeams = WirtschaftSeams.new(true)
	seams.kasse_setzen(a.wirtschaft.konto(1), 10_000_000)
	assert_bool(a.wirtschaft.kauf_buchen(1, 7_200_000, Wirtschaft.KAUF_ART_SCHIFF, K)).is_true()

	assert_array(a.wirtschaft.kaufmarken_verstoesse(a.register)).is_equal([Vector2i(1, K)])

	a.schiff_anlegen(1, K)

	assert_array(a.wirtschaft.kaufmarken_verstoesse(a.register)).is_empty()


# Ohne Schiffe-Modul im Register ist die Flotte leer und nichts bricht (kein Absturz, Rahmen 0).
func test_ohne_schiffe_im_register_ist_die_flotte_leer() -> void:
	var a: WirtschaftSchiffeAufbau = WirtschaftSchiffeAufbau.bauen(_flotten(), T_W, false)
	var leer: Array[Fachsystem] = [a.wirtschaft]
	a.wirtschaft.nach_laden_ableiten(LesesichtRegister.new(a.spielzeit, leer))

	assert_int(a.wirtschaft.lesesicht_aufbauen(1).rahmen).is_equal(0)
	assert_int(a.wirtschaft.lesesicht_aufbauen(1).betrieb_aufgelaufen).is_equal(0)


# Eine ausdrücklich übergebene Quelle hat Vorrang vor dem Register (bestehende Tests mit dem
# Double).
func test_uebergebene_flotte_quelle_hat_vorrang() -> void:
	var a: WirtschaftSchiffeAufbau = WirtschaftSchiffeAufbau.bauen(_flotten(), T_W, false)
	var flotte: SrLesesichtDouble = SrLesesichtDouble.new()
	flotte.flotte_setzen(1, K, 1)
	var besitzer: Array[int] = [1, 2]
	var w: Wirtschaft = Wirtschaft.new(KernEinstellungen.new(), RegeldatenWa0.regeldaten(),
			WirtschaftSchiffeAufbau.welt_leser(), flotte, besitzer)
	w.startzustand_anlegen(Gruendung.new(), a.register)

	assert_int(w.lesesicht_aufbauen(1).rahmen).is_equal(3_600_000)


## Stelle `schiffe` mit einer Lesesicht ohne Methode `flotte`.
class SichtOhneFlotte extends TestSystemBasis:
	func _init() -> void:
		super._init(&"schiffe", 1)

	func lesesicht(_register: LesesichtRegister) -> Lesesicht:
		return Lesesicht.new()


# Schutz: Rechnet ein Stichtag zu einer anderen Sekunde als die Laufzeit, gilt die Flotte des Registers
# nicht; Wirtschaft rechnet ohne Flotte (Betrieb 0) und meldet einen Fehler statt mit falscher Flotte.
func test_stichtag_zu_anderer_sekunde_als_laufzeit_meldet_fehler_und_rechnet_ohne_flotte() -> void:
	var a: WirtschaftSchiffeAufbau = WirtschaftSchiffeAufbau.bauen(_flotten(), T_W, false)
	a.spielzeit.vorruecken_auf(T_W + 21_600)

	var gleich: StichtagErgebnis = a.wirtschaft.stichtag_rechnen(a.wirtschaft.konto(1), T_W + 21_600)

	assert_int(gleich.betrieb).is_equal(1_050_000)
	assert_int(a.fehler.wert).is_equal(0)

	var abweichend: StichtagErgebnis = a.wirtschaft.stichtag_rechnen(a.wirtschaft.konto(2), T_W + 3_600)

	assert_int(abweichend.betrieb).is_equal(0)
	assert_int(a.fehler.wert).is_equal(1)


# Die Prüfungen ohne Wirkung (Sicht, Invariante) lesen zur Laufzeit und ändern E nie.
func test_lesen_zur_laufzeit_aendert_e_nicht() -> void:
	var a: WirtschaftSchiffeAufbau = WirtschaftSchiffeAufbau.bauen(_flotten(), T_W, false)
	a.spielzeit.vorruecken_auf(T_W + 1_000)

	a.wirtschaft.lesesicht_aufbauen(1)
	a.wirtschaft.kaufmarken_verstoesse(a.register)

	assert_int(a.fehler.wert).is_equal(0)


# Fehlt der Sicht `schiffe` die Methode `flotte`, steigt E um 1 statt still 0 zu rechnen (ADR-0005 §8).
func test_sicht_ohne_flotte_meldet_fehler_am_stichtag() -> void:
	var a: WirtschaftSchiffeAufbau = WirtschaftSchiffeAufbau.bauen({}, T_W, false)
	var systeme: Array[Fachsystem] = [SichtOhneFlotte.new(), a.wirtschaft]
	a.wirtschaft.nach_laden_ableiten(LesesichtRegister.new(a.spielzeit, systeme))

	a.wirtschaft.stichtag_rechnen(a.wirtschaft.konto(1), T_W)

	assert_int(a.fehler.wert).is_equal(1)


# Die Invariante nimmt Zeit und Flotte aus dem übergebenen Register, nicht aus dem gemerkten.
func test_kaufmarken_verstoesse_lesen_das_uebergebene_register() -> void:
	var a: WirtschaftSchiffeAufbau = WirtschaftSchiffeAufbau.bauen({}, T_W, false)
	var seams: WirtschaftSeams = WirtschaftSeams.new(true)
	seams.kasse_setzen(a.wirtschaft.konto(1), 10_000_000)
	assert_bool(a.wirtschaft.kauf_buchen(1, 7_200_000, Wirtschaft.KAUF_ART_SCHIFF, K)).is_true()
	var anderes: WirtschaftSchiffeAufbau = WirtschaftSchiffeAufbau.bauen({1: [Vector2i(K, 1)]}, T_W, false)

	assert_array(a.wirtschaft.kaufmarken_verstoesse(a.register)).is_equal([Vector2i(1, K)])
	assert_array(a.wirtschaft.kaufmarken_verstoesse(anderes.register)).is_empty()


# Kaufmarke ohne Schiffe-Modul im Register ist ein Verstoß.
func test_kaufmarke_ohne_schiffe_modul_ist_ein_verstoss() -> void:
	var a: WirtschaftSchiffeAufbau = WirtschaftSchiffeAufbau.bauen({}, T_W, false)
	var seams: WirtschaftSeams = WirtschaftSeams.new(true)
	seams.kasse_setzen(a.wirtschaft.konto(1), 10_000_000)
	assert_bool(a.wirtschaft.kauf_buchen(1, 7_200_000, Wirtschaft.KAUF_ART_SCHIFF, K)).is_true()
	var leer: Array[Fachsystem] = [a.wirtschaft]

	assert_array(a.wirtschaft.kaufmarken_verstoesse(LesesichtRegister.new(a.spielzeit, leer))) \
			.is_equal([Vector2i(1, K)])
