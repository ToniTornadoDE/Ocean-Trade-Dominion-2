## Wirtschaft mit dem echten Schiffe und Reisen statt des `SR-Lesesicht-Double` (Story 027; GDD
## AC-44 und
## AC-45; TR-wirtschaft-008, TR-wirtschaft-005). Wirtschaft bekommt keine Flotten-Quelle: sie liest
## die Flotte über
## das [LesesichtRegister] wie im Host (Befund B1). Die Stichtage laufen im echten [EreignisLauf];
## ein Kauf ist ein
## Kommando aus Prüfung, Buchung mit Kaufmarke und `schiff_anlegen`.
extends GdUnitTestSuite

const T_W: int = WirtschaftSchiffeAufbau.T_W
const K: int = WirtschaftSchiffeAufbau.KLASSE_K
const H: int = WirtschaftSchiffeAufbau.KLASSE_H
## Perioden der Stichtage +21 600 und +64 800.
const PERIODE_1: int = 41_531
const PERIODE_2: int = 41_532


func _betrieb(a: WirtschaftSchiffeAufbau, besitzer: int, periode: int) -> int:
	var zeile: HauptbuchZeile = a.wirtschaft.konto(besitzer).zeile_suchen(periode, HauptbuchZeile.Art.BETRIEB)
	return zeile.betrag if zeile != null else -1


# Der Kauf als ein Kommando (Rolle des `IN-Double`): Prüfung, Buchung mit Kaufmarke, Anlage des
# Schiffs.
func _kauf_kommando(a: WirtschaftSchiffeAufbau, besitzer: int, klasse: int, mit_anlage: bool = true) -> bool:
	var preis: int = RegeldatenWa0.kaufpreis(StringName("K") if klasse == K else StringName("H"))
	if a.wirtschaft.kauf_pruefen(besitzer, preis) != Wirtschaft.GRUND_OK:
		return false
	var gebucht: bool = a.wirtschaft.kauf_buchen(besitzer, preis, Wirtschaft.KAUF_ART_SCHIFF, klasse)
	if mit_anlage:
		a.schiff_anlegen(besitzer, klasse)
	return gebucht


# AC-44: Betrieb aus der echten Flotte, Rahmen aus dem echten Flottenwert, ohne Fehler.
func test_ac44_stichtage_rechnen_betrieb_und_rahmen_aus_dem_echten_schiffe() -> void:
	var a: WirtschaftSchiffeAufbau = WirtschaftSchiffeAufbau.bauen(
			{1: [Vector2i(K, 2), Vector2i(H, 1)], 2: [Vector2i(H, 2)]})

	assert_int(a.lauf.bis(T_W + 21_600)).is_equal(2)
	assert_int(_betrieb(a, 1, PERIODE_1)).is_equal(1_050_000)
	assert_int(_betrieb(a, 2, PERIODE_1)).is_equal(1_300_000)
	assert_int(a.lauf.bis(T_W + 64_800)).is_equal(2)
	assert_int(_betrieb(a, 1, PERIODE_2)).is_equal(2_100_000)
	assert_int(_betrieb(a, 2, PERIODE_2)).is_equal(2_600_000)

	assert_int(a.wirtschaft.lesesicht_aufbauen(1).rahmen).is_equal(19_200_000)
	assert_int(a.wirtschaft.lesesicht_aufbauen(2).rahmen).is_equal(24_000_000)
	assert_int(a.fehler.wert).is_equal(0)
	assert_array(a.wirtschaft.kaufmarken_verstoesse(a.register)).is_empty()


# AC-45: Kauf mit Kaufmarke und Anlage in einem Kommando: der Stichtag liest n_K = 2, ohne E.
func test_ac45_kauf_mit_anlage_fuehrt_am_stichtag_zu_zwei_k_ohne_fehler() -> void:
	var a: WirtschaftSchiffeAufbau = WirtschaftSchiffeAufbau.bauen({1: [Vector2i(K, 1)]})
	var seams: WirtschaftSeams = WirtschaftSeams.new(true)
	seams.kasse_setzen(a.wirtschaft.konto(1), 20_000_000)
	a.lauf.bis(T_W + 21_600)
	a.lauf.bis(T_W + 32_400)

	assert_bool(_kauf_kommando(a, 1, K)).is_true()

	assert_array(a.wirtschaft.kaufmarken_verstoesse(a.register)).is_empty()
	assert_int(a.wirtschaft.konto(1).kaufmarken.size()).is_equal(1)
	assert_int((a.register.sicht(&"schiffe") as SchiffeLesesicht).flotte(1)[&"1"]).is_equal(2)
	a.lauf.bis(T_W + 64_800)
	# 1 K über 43 200 s (400 000) und das neue K über 32 400 s (300 000).
	assert_int(_betrieb(a, 1, PERIODE_2)).is_equal(700_000)
	assert_int(a.fehler.wert).is_equal(0)


# Mutationsprobe: wird nur gebucht und nicht angelegt, bricht die Invariante und E steigt am
# Stichtag.
func test_kauf_ohne_anlage_verletzt_die_invariante_und_zaehlt_e() -> void:
	var a: WirtschaftSchiffeAufbau = WirtschaftSchiffeAufbau.bauen({})
	var seams: WirtschaftSeams = WirtschaftSeams.new(true)
	seams.kasse_setzen(a.wirtschaft.konto(1), 20_000_000)
	a.lauf.bis(T_W + 32_400)

	assert_bool(_kauf_kommando(a, 1, K, false)).is_true()

	assert_array(a.wirtschaft.kaufmarken_verstoesse(a.register)).is_equal([Vector2i(1, K)])
	a.lauf.bis(T_W + 64_800)
	assert_int(a.fehler.wert).is_greater(0)


## Stand der Stelle `investitionen` im Lauf: führt den Kauf als Ereignis zur gewünschten Sekunde aus
## (Kaufmarke und `schiff_anlegen` im selben Aufruf) und lässt Wirtschaft und Schiffe unberührt.
class KaufSystem extends TestSystemBasis:
	const ART: StringName = &"test_kauf_ereignis"
	var kauf: Callable = Callable()

	func _init() -> void:
		super._init(&"investitionen", 1)

	func ereignisarten() -> Array[StringName]:
		return [ART]

	func ereignis_behandeln(ereignis: Ereignis) -> void:
		kauf.call(ereignis.zeit, ereignis.quelle)


## Baut den Lauf mit zwei Käufen (K bei +32 400, H bei +100 000) und rechnet bis +230 000: entweder
## in Schritten zu einer Stunde (Live) oder in einem Aufruf (Nachholen). Liefert den Aufbau.
func _lauf_mit_kaeufen(schrittweite_s: int) -> WirtschaftSchiffeAufbau:
	var kauf_system: KaufSystem = KaufSystem.new()
	var zusatz: Array[Fachsystem] = [kauf_system]
	var a: WirtschaftSchiffeAufbau = WirtschaftSchiffeAufbau.bauen(
			{1: [Vector2i(K, 1)], 2: [Vector2i(H, 1)]}, T_W, true, zusatz)
	var seams: WirtschaftSeams = WirtschaftSeams.new(true)
	seams.kasse_setzen(a.wirtschaft.konto(1), 50_000_000)
	kauf_system.kauf = func(zeit: int, klasse: int) -> void:
		assert_int(a.spielzeit.sekunden()).is_equal(zeit)
		assert_bool(_kauf_kommando(a, 1, klasse)).is_true()
		assert_array(a.wirtschaft.kaufmarken_verstoesse(a.register)).is_empty()
	for paar: Vector2i in [Vector2i(T_W + 32_400, K), Vector2i(T_W + 100_000, H)]:
		var kauf_ereignis: Ereignis = Ereignis.new()
		kauf_ereignis.zeit = paar.x
		kauf_ereignis.art = KaufSystem.ART
		kauf_ereignis.quelle = paar.y
		assert_bool(a.lauf.ereignis_planen(kauf_ereignis, 100)).is_true()
	var ende: int = T_W + 230_000
	if schrittweite_s <= 0:
		a.lauf.bis(ende)
	else:
		var t: int = T_W
		while t < ende:
			t = mini(t + schrittweite_s, ende)
			a.lauf.bis(t)
	return a


# Belegt die Annahme des Registerpfads: Der Lauf setzt die Spielzeit vor jedem Ereignis auf die
# Ereigniszeit (`EreignisLauf._eintrag_abarbeiten`, `vorruecken_auf(sekunde)`), auch im Nachholen
# in einem Aufruf. Mit Kauf zwischen mehreren Stichtagen ist P im Nachholen gleich der im Live-Lauf.
func test_nachholen_ueber_mehrere_stichtage_mit_kauf_gleicht_dem_live_lauf() -> void:
	var live: WirtschaftSchiffeAufbau = _lauf_mit_kaeufen(3_600)
	var nachgeholt: WirtschaftSchiffeAufbau = _lauf_mit_kaeufen(0)

	assert_str(nachgeholt.pruefsumme()).is_equal(live.pruefsumme())
	assert_int(nachgeholt.fehler.wert).is_equal(0)
	assert_int(live.fehler.wert).is_equal(0)
	# Periode 2: 1 K über 43 200 s und das gekaufte K über 32 400 s. Periode 3: 2 K über 43 200 s
	# (800 000) und das H seit +100 000 über 8 000 s (2 600 000 * 8 000 / 86 400 = 240 741, gerundet).
	assert_int(_betrieb(nachgeholt, 1, PERIODE_2)).is_equal(700_000)
	assert_int(_betrieb(nachgeholt, 1, PERIODE_2 + 1)).is_equal(1_040_741)
	var sicht: SchiffeLesesicht = nachgeholt.register.sicht(&"schiffe") as SchiffeLesesicht
	assert_int(sicht.flotte(1)[&"1"]).is_equal(2)
	assert_int(sicht.flotte(1)[&"2"]).is_equal(1)
