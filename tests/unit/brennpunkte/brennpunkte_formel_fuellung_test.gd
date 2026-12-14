## Prüft `fuellung_pm` und den Befund „leere Linie“ (Brennpunkte Story 004; GDD AC-3; TR-brennpunkte-003).
## Reine Funktionen über Ganzzahlen: Der Aufrufer reicht nur Schiffe in Fahrt auf einem Abschnitt der
## Linie, ohne Überführung und ohne `ausscheidend`; `n_fahrt` ist die Feldlänge.
extends GdUnitTestSuite

const K: int = 120
const H: int = 300
const MIN_SCHIFFE: int = 2
const SCHWELLE_PM: int = 250


func _f() -> Fehlerzaehler:
	return Fehlerzaehler.new()


func _leer(ladung: Array[int], kap: Array[int], berg: bool, fehler: Fehlerzaehler) -> bool:
	return BrennpunkteFormeln.leere_linie(ladung, kap, MIN_SCHIFFE, SCHWELLE_PM, berg, fehler)


## AC-3 Zeile 1: K 20 + K 40 ergibt 250, nicht unter der Schwelle.
func test_k20_k40_ergibt_250_keine_leere_linie() -> void:
	var l: Array[int] = [20, 40]
	var k: Array[int] = [K, K]
	var fehler: Fehlerzaehler = _f()
	assert_int(BrennpunkteFormeln.fuellung_pm(l, k, fehler)).is_equal(250)
	assert_bool(_leer(l, k, false, fehler)).is_false()


## AC-3 Zeile 2: K 20 + K 30 ergibt 208 (207,9 gerundet).
func test_k20_k30_ergibt_208_leere_linie() -> void:
	var l: Array[int] = [20, 30]
	var k: Array[int] = [K, K]
	var fehler: Fehlerzaehler = _f()
	assert_int(BrennpunkteFormeln.fuellung_pm(l, k, fehler)).is_equal(208)
	assert_bool(_leer(l, k, false, fehler)).is_true()


## AC-3 Zeile 3: nach Kapazität gewichtet, 60000 / 420 = 142,86.
func test_k30_h30_ergibt_143_gewichtet() -> void:
	var l: Array[int] = [30, 30]
	var k: Array[int] = [K, H]
	var fehler: Fehlerzaehler = _f()
	assert_int(BrennpunkteFormeln.fuellung_pm(l, k, fehler)).is_equal(143)
	assert_bool(_leer(l, k, false, fehler)).is_true()


## AC-3 Zeile 4: nur ein Schiff in Fahrt (das andere in Überführung oder ausscheidend, vom Aufrufer
## herausgefiltert): keine Aussage, keine Division.
func test_unter_leer_min_schiffe_keine_aussage_keine_division() -> void:
	var l: Array[int] = [0]
	var k: Array[int] = [K]
	var fehler: Fehlerzaehler = _f()
	assert_bool(_leer(l, k, false, fehler)).is_false()
	assert_int(fehler.wert).is_equal(0)


func test_ohne_schiffe_keine_aussage_und_kein_fehler() -> void:
	var leer: Array[int] = []
	var fehler: Fehlerzaehler = _f()
	assert_bool(_leer(leer, leer, false, fehler)).is_false()
	assert_int(fehler.wert).is_equal(0)


## AC-3 Wartebedingung: Füllung 208, aber an einem Hafen gilt wartend_hl >= frachtberg_teu.
func test_frachtberg_an_einem_hafen_verhindert_leere_linie() -> void:
	var l: Array[int] = [20, 30]
	var k: Array[int] = [K, K]
	var fehler: Fehlerzaehler = _f()
	assert_int(BrennpunkteFormeln.fuellung_pm(l, k, fehler)).is_equal(208)
	assert_bool(_leer(l, k, BrennpunkteFormeln.ist_frachtberg(180, 180), fehler)).is_false()


## Kein Vorwert: dieselben Eingaben ergeben dasselbe Ergebnis, auch nach einem anderen Aufruf dazwischen.
func test_gleiche_eingaben_gleiches_ergebnis_ohne_vorwert() -> void:
	var l: Array[int] = [20, 30]
	var k: Array[int] = [K, K]
	var fehler: Fehlerzaehler = _f()
	var erst: int = BrennpunkteFormeln.fuellung_pm(l, k, fehler)
	var dazwischen: Array[int] = [100, 100]
	BrennpunkteFormeln.fuellung_pm(dazwischen, k, fehler)
	assert_int(BrennpunkteFormeln.fuellung_pm(l, k, fehler)).is_equal(erst)
	assert_bool(_leer(l, k, false, fehler)).is_equal(_leer(l, k, false, fehler))


func test_grosse_flotte_ohne_ueberlauf() -> void:
	var l: Array[int] = []
	var k: Array[int] = []
	for i: int in 1000:
		l.append(150)
		k.append(H)
	var fehler: Fehlerzaehler = _f()
	assert_int(BrennpunkteFormeln.fuellung_pm(l, k, fehler)).is_equal(500)
	assert_int(fehler.wert).is_equal(0)


## Auch eine Teilfuellung genau an der Schwelle zählt nicht als leer (`<`, nicht `<=`).
func test_schwelle_ist_strikt_kleiner() -> void:
	var l: Array[int] = [20, 40]
	var k: Array[int] = [K, K]
	assert_bool(_leer(l, k, false, _f())).is_false()
