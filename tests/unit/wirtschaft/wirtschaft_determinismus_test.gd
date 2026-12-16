## Prüft Live gegen Nachholen und den Determinismus von Wirtschaft (Story 020, GDD Regel 10;
## AC-30, AC-41 Teil headless). Das Szenario liegt in [SzenarioStundenAblieferung]: 1 K, eine
## Ablieferung (1, 1, 2, 20) zu 140 000 zu jeder vollen Stunde, 30 Stunden im echten Ereignislauf.
## Der Web-Build-Teil von AC-41 gehört dem Golden-Run des Kerns (simulationskern/043).
extends GdUnitTestSuite

const T_W: int = SzenarioStundenAblieferung.T_W
const START_NULL: int = T_W
const START_SIEBEN_UHR: int = T_W + 25_200
const ERLOES: int = HauptbuchZeile.Art.ERLOES
const BETRIEB: int = HauptbuchZeile.Art.BETRIEB


func _live(start_s: int, schritt_s: int) -> SzenarioStundenAblieferung:
	var s: SzenarioStundenAblieferung = SzenarioStundenAblieferung.bauen(start_s)
	s.live(schritt_s)
	return s


# Rechnet als ein Nachholen; die Scheibenzahl steht in [param scheiben] (Index 0), wenn gewünscht.
func _nachgeholt(start_s: int, je_scheibe: int, scheiben: Array[int] = []) -> SzenarioStundenAblieferung:
	var s: SzenarioStundenAblieferung = SzenarioStundenAblieferung.bauen(start_s)
	var n: int = s.nachholen(je_scheibe)
	assert_int(n).is_greater(0)
	scheiben.append(n)
	return s


func _gleich(a: SzenarioStundenAblieferung, b: SzenarioStundenAblieferung) -> void:
	assert_str(a.pruefsumme()).is_not_empty()
	assert_str(a.pruefsumme()).is_equal(b.pruefsumme())
	assert_array(a.hauptbuch()).is_equal(b.hauptbuch())
	var ka: Konto = a.wirtschaft.konto(1)
	var kb: Konto = b.wirtschaft.konto(1)
	assert_int(ka.kasse).is_equal(kb.kasse)
	assert_int(ka.schuld).is_equal(kb.schuld)
	assert_int(ka.periode.nummer).is_equal(kb.periode.nummer)
	assert_int(ka.stichtag_s).is_equal(kb.stichtag_s)
	assert_int(a.stichtage).is_equal(b.stichtage)


func _werte_start_null(s: SzenarioStundenAblieferung) -> void:
	assert_int(s.stichtage).is_equal(3)
	assert_array(s.betraege(ERLOES)).is_equal([840_000, 1_680_000, 1_680_000])
	assert_array(s.betraege(BETRIEB)).is_equal([200_000, 400_000, 400_000])
	assert_int(s.wirtschaft.konto(1).kasse).is_equal(13_200_000)
	assert_int(s.wirtschaft.konto(1).schuld).is_equal(0)
	assert_int(s.wirtschaft.konto(1).stichtag_s).is_equal(T_W + 151_200)
	assert_array(s.verstoesse).is_empty()
	assert_int(s.port.wert()).is_equal(0)


func _werte_start_sieben(s: SzenarioStundenAblieferung) -> void:
	assert_int(s.stichtage).is_equal(2)
	assert_array(s.betraege(ERLOES)).is_equal([1_540_000, 1_680_000])
	assert_array(s.betraege(BETRIEB)).is_equal([366_667, 400_000])
	assert_int(s.wirtschaft.konto(1).kasse).is_equal(RegeldatenWa0.regeldaten().startkapital + 3_220_000 - 766_667)
	assert_int(s.wirtschaft.konto(1).stichtag_s).is_equal(T_W + 151_200)
	assert_array(s.verstoesse).is_empty()
	assert_int(s.port.wert()).is_equal(0)


# Zahl der Ereignisse des Laufs: Ablieferungen plus Stichtage (Start +0: 30 + 3, +25 200: 23 + 2).
func _ereignisse_gesamt(start_s: int) -> int:
	return 33 if start_s == START_NULL else 25


# AC-30, Start +0: 3 Stichtage, Zeilen und Kasse wie im GDD; live und nachgeholt gleich.
func test_ac30_start_null_live_und_nachholen_sind_gleich() -> void:
	var live: SzenarioStundenAblieferung = _live(START_NULL, 3_600)
	var einmal: SzenarioStundenAblieferung = _nachgeholt(START_NULL, 1_000_000)

	_werte_start_null(live)
	_werte_start_null(einmal)
	_gleich(live, einmal)


# AC-30, Start +25 200 (07:00): 2 Stichtage (+64 800, +108 000); live und nachgeholt gleich.
func test_ac30_start_sieben_uhr_live_und_nachholen_sind_gleich() -> void:
	var live: SzenarioStundenAblieferung = _live(START_SIEBEN_UHR, 3_600)
	var einmal: SzenarioStundenAblieferung = _nachgeholt(START_SIEBEN_UHR, 1_000_000)

	_werte_start_sieben(live)
	_werte_start_sieben(einmal)
	_gleich(live, einmal)


# Guardrail: Kein Zustand hängt von der Schrittlänge oder der Scheibenlänge ab.
func test_ac30_schrittlaenge_und_scheibenlaenge_aendern_nichts() -> void:
	for start: int in [START_NULL, START_SIEBEN_UHR]:
		var bezug: SzenarioStundenAblieferung = _nachgeholt(start, 1_000_000)
		for schritt: int in [1, 777, 21_600, 108_000]:
			_gleich(bezug, _live(start, schritt))
		var grosse: Array[int] = []
		_nachgeholt(start, 1_000_000, grosse)
		assert_int(grosse[0]).is_equal(1)
		for je_scheibe: int in [1, 7]:
			var zahl: Array[int] = []
			_gleich(bezug, _nachgeholt(start, je_scheibe, zahl))
			# Das Budget schneidet: ceil(Ereignisse / je_scheibe), höchstens eine Scheibe mehr
			# (die letzte springt zur Zielzeit).
			var erwartet: int = (_ereignisse_gesamt(start) + je_scheibe - 1) / je_scheibe
			assert_int(zahl[0]).is_greater(1)
			assert_int(zahl[0]).is_between(erwartet, erwartet + 1)


# AC-41 (Teil headless): Konsistenzprobe im selben Prozess; prozessübergreifend belegt sie der
# Golden-Run des Kerns. Zwei Läufe mit gleichem Start, Log und Regeldaten haben gleiches P.
func test_ac41_zwei_laeufe_haben_gleiche_pruefsumme() -> void:
	for start: int in [START_NULL, START_SIEBEN_UHR]:
		var a: SzenarioStundenAblieferung = _nachgeholt(start, 5)
		var b: SzenarioStundenAblieferung = _nachgeholt(start, 5)
		_gleich(a, b)
	# P ist nicht trivial: die beiden Starts unterscheiden sich.
	assert_str(_nachgeholt(START_NULL, 5).pruefsumme()) \
			.is_not_equal(_nachgeholt(START_SIEBEN_UHR, 5).pruefsumme())
