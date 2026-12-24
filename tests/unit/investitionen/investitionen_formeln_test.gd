## Formeln `kaufpreis_von`, `region_preis` und Stilmaß `hub_pm` von Investitionen und Netzstile (Story investitionen/003,
## GDD Formulas „Preis je Kaufart“, „Regionspreis“, „Stilmaß“, AC-1, AC-2, AC-5). Reine Funktionen auf Ganzzahlen.
extends GdUnitTestSuite

const IN0: Dictionary = {
	&"linie_preis": 2000000, &"kai_preis": 3000000, &"region_basis": 6000000, &"region_faktor_pm": 1800,
	&"start_takt_stufe": 0, &"stil_min_linien": 4, &"stil_min_haefen": 4, &"stil_direkt_max_pm": 400,
	&"stil_hub_min_pm": 650, &"kais_max": 4, &"startladung_teu": 0,
}
const PREIS_K: int = 7200000
const PREIS_H: int = 24000000


func _regeldaten(aenderung: Dictionary = {}) -> InvestitionenRegeldaten:
	var w: Dictionary = IN0.duplicate()
	for name: StringName in aenderung:
		w[name] = aenderung[name]
	var start_kais: Array[int] = [1, 1, 1, 1]
	var p: InvestitionenRegeldaten.Pruefung = InvestitionenRegeldaten.pruefen(w, 6, start_kais, 4, 12, 120)
	assert_array(p.fehler).is_empty()
	return p.regeldaten


func _folgen(roh: Array) -> Array[PackedInt32Array]:
	var folgen: Array[PackedInt32Array] = []
	for folge: Array in roh:
		folgen.append(PackedInt32Array(folge))
	return folgen


# AC-1
func test_kaufpreis_schiff_je_klasse_ist_der_weltdatenpreis() -> void:
	assert_int(InvestitionenFormeln.kaufpreis_schiff(PREIS_K)).is_equal(7200000)
	assert_int(InvestitionenFormeln.kaufpreis_schiff(PREIS_H)).is_equal(24000000)


# Die Funktion nimmt keine Folge entgegen: [1, 3] und [1, 2, 3, 4] kosten zwingend dasselbe.
func test_kaufpreis_linie_braucht_keine_folge_und_ist_linie_preis() -> void:
	var r: InvestitionenRegeldaten = _regeldaten()
	assert_int(InvestitionenFormeln.kaufpreis_linie(r)).is_equal(2000000)
	assert_int(InvestitionenFormeln.kaufpreis_linie(r)).is_equal(InvestitionenFormeln.kaufpreis_linie(r))


func test_kaufpreis_kai_ist_kai_preis_mal_zuwachs() -> void:
	var r: InvestitionenRegeldaten = _regeldaten()
	assert_int(InvestitionenFormeln.kaufpreis_kai(r, 1, 2)).is_equal(3000000)
	assert_int(InvestitionenFormeln.kaufpreis_kai(r, 1, 3)).is_equal(6000000)
	assert_int(InvestitionenFormeln.kaufpreis_kai(r, 1, 4)).is_equal(9000000)


func test_kaufpreis_kai_ohne_zuwachs_liefert_preis_ungueltig() -> void:
	var r: InvestitionenRegeldaten = _regeldaten()
	assert_int(InvestitionenFormeln.kaufpreis_kai(r, 2, 2)).is_equal(InvestitionenFormeln.PREIS_UNGUELTIG)
	assert_int(InvestitionenFormeln.kaufpreis_kai(r, 3, 1)).is_equal(InvestitionenFormeln.PREIS_UNGUELTIG)
	assert_int(InvestitionenFormeln.PREIS_UNGUELTIG).is_less(1)


func test_kaufpreis_region_n1_ist_region_basis() -> void:
	var r: InvestitionenRegeldaten = _regeldaten()
	assert_int(InvestitionenFormeln.kaufpreis_region(r, 1)).is_equal(6000000)


func test_kaufpreis_aendert_keine_regeldaten() -> void:
	var r: InvestitionenRegeldaten = _regeldaten()
	InvestitionenFormeln.kaufpreis_kai(r, 1, 3)
	InvestitionenFormeln.kaufpreis_region(r, 3)
	assert_int(r.kai_preis()).is_equal(3000000)
	assert_int(r.region_basis()).is_equal(6000000)


# AC-2
func test_region_preis_in0_folge_und_summe() -> void:
	var r: InvestitionenRegeldaten = _regeldaten()
	var erwartet: Array[int] = [6000000, 10800000, 19440000, 34992000, 62985600]
	var summe: int = 0
	for n: int in range(1, 6):
		var preis: int = InvestitionenFormeln.region_preis(r, n)
		assert_int(preis).is_equal(erwartet[n - 1])
		summe += preis
	assert_int(summe).is_equal(134217600)


func test_region_preis_runden_halbe_von_null_weg() -> void:
	var r: InvestitionenRegeldaten = _regeldaten({&"region_basis": 3, &"region_faktor_pm": 1500})
	assert_int(InvestitionenFormeln.region_preis(r, 1)).is_equal(3)
	assert_int(InvestitionenFormeln.region_preis(r, 2)).is_equal(5)
	assert_int(InvestitionenFormeln.region_preis(r, 3)).is_equal(8)


func test_region_preis_n_unter_1_gilt_als_1() -> void:
	var r: InvestitionenRegeldaten = _regeldaten()
	assert_int(InvestitionenFormeln.region_preis(r, 0)).is_equal(6000000)
	assert_int(InvestitionenFormeln.region_preis(r, -3)).is_equal(6000000)


func test_region_preis_stimmt_mit_dem_pruefwert_der_ladepruefung_ueberein() -> void:
	var r: InvestitionenRegeldaten = _regeldaten()
	for n: int in range(1, 6):
		var pruefwert: int = InvestitionenRegeldaten.region_preis_pruefwert(r.region_basis(), r.region_faktor_pm(), n + 1)
		assert_int(InvestitionenFormeln.region_preis(r, n)).is_equal(pruefwert)


# AC-5 Zeilen a bis i
func test_stilmass_tabelle_ac5() -> void:
	var r: InvestitionenRegeldaten = _regeldaten()
	var faelle: Array[Dictionary] = [
		{&"zeile": "a", &"linien": [[1, 2]], &"hub": 0, &"etikett": "zu klein"},
		{&"zeile": "b", &"linien": [[1, 2], [1, 3], [2, 3], [1, 2, 3]], &"hub": 0, &"etikett": "zu klein"},
		{&"zeile": "c", &"linien": [[1, 2], [3, 4], [5, 6]], &"hub": 0, &"etikett": "zu klein"},
		{&"zeile": "d", &"linien": [[2, 1], [2, 3], [2, 4], [2, 5]], &"hub": 1000, &"etikett": "Hub"},
		{&"zeile": "e", &"linien": [[1, 2], [1, 3], [4, 5], [6, 7], [8, 9]], &"hub": 400, &"etikett": "gemischt"},
		{&"zeile": "f", &"linien": [[1, 2], [3, 4], [5, 6], [7, 8], [9, 10], [11, 12]], &"hub": 167,
			&"etikett": "Direkt"},
		{&"zeile": "g", &"linien": [[1, 2], [1, 3], [1, 4], [5, 6], [7, 8], [9, 10], [11, 12], [5, 7]], &"hub": 375,
			&"etikett": "Direkt"},
		{&"zeile": "h", &"linien": [[2, 1], [2, 3], [2, 4], [2, 5], [6, 7], [8, 9]], &"hub": 667, &"etikett": "Hub"},
		{&"zeile": "i", &"linien": [[1, 2], [1, 3], [1, 4], [5, 6], [7, 8], [9, 10]], &"hub": 500,
			&"etikett": "gemischt"},
	]
	for fall: Dictionary in faelle:
		var hub: int = InvestitionenFormeln.hub_pm(r, _folgen(fall[&"linien"]))
		assert_int(hub).override_failure_message("Zeile %s" % fall[&"zeile"]).is_equal(fall[&"hub"])
		assert_str(InvestitionenFormeln.stil_etikett(r, hub)).is_equal(fall[&"etikett"])


func test_stilmass_zaehlt_hafen_je_linie_einmal() -> void:
	var r: InvestitionenRegeldaten = _regeldaten()
	# Hafen 2 steht in der ersten Linie doppelt, grad(2) bleibt 4 und nicht 5.
	var linien: Array[PackedInt32Array] = _folgen([[2, 1, 2, 3], [2, 4], [2, 5], [2, 6]])
	assert_int(InvestitionenFormeln.hub_pm(r, linien)).is_equal(1000)
	var ohne_dopplung: Array[PackedInt32Array] = _folgen([[1, 2, 1, 3], [4, 5], [6, 7], [8, 9]])
	assert_int(InvestitionenFormeln.hub_pm(r, ohne_dopplung)).is_equal(250)


func test_stilmass_leeres_netz_ergibt_0_ohne_division() -> void:
	var r: InvestitionenRegeldaten = _regeldaten()
	assert_int(InvestitionenFormeln.hub_pm(r, _folgen([]))).is_equal(0)


func test_stilmass_rechnet_nur_auf_den_uebergebenen_folgen() -> void:
	# Kein Besitzerfilter-Test: Den Filter (Besitzer, aufgelöst) prüft Story 010. Hier nur: Die Funktion rechnet auf
	# den übergebenen Folgen; ein zusätzlicher Stern über Hafen 2 ändert Zeile d nicht.
	var r: InvestitionenRegeldaten = _regeldaten()
	var eigene: Array[PackedInt32Array] = _folgen([[2, 1], [2, 3], [2, 4], [2, 5]])
	assert_int(InvestitionenFormeln.hub_pm(r, eigene)).is_equal(1000)
	var mit_fremder: Array[PackedInt32Array] = _folgen([[2, 1], [2, 3], [2, 4], [2, 5], [2, 6]])
	assert_int(InvestitionenFormeln.hub_pm(r, mit_fremder)).is_equal(1000)


func test_stilmass_schwellen_folgen_den_regeldaten() -> void:
	var r: InvestitionenRegeldaten = _regeldaten({&"stil_min_linien": 1, &"stil_min_haefen": 2})
	assert_int(InvestitionenFormeln.hub_pm(r, _folgen([[1, 2]]))).is_equal(1000)


# AC-5 Etikett
func test_etikett_grenzen() -> void:
	var r: InvestitionenRegeldaten = _regeldaten()
	var zahlen: Array[int] = [0, 167, 399, 400, 649, 650, 1000]
	var erwartet: Array[String] = ["zu klein", "Direkt", "Direkt", "gemischt", "gemischt", "Hub", "Hub"]
	for i: int in zahlen.size():
		assert_str(InvestitionenFormeln.stil_etikett(r, zahlen[i])).is_equal(erwartet[i])


func test_etikett_null_ist_immer_zu_klein_auch_bei_direkt_max_0() -> void:
	var r: InvestitionenRegeldaten = _regeldaten({&"stil_direkt_max_pm": 0, &"stil_hub_min_pm": 1})
	assert_str(InvestitionenFormeln.stil_etikett(r, 0)).is_equal("zu klein")
	assert_str(InvestitionenFormeln.stil_etikett(r, 1)).is_equal("Hub")


# Grenzen: L = linien_max (12) und große Preise nahe 10^13.
func test_stilmass_bei_zwoelf_linien() -> void:
	var r: InvestitionenRegeldaten = _regeldaten()
	var stern: Array = []
	for i: int in 12:
		stern.append([1, 2 + i])
	assert_int(InvestitionenFormeln.hub_pm(r, _folgen(stern))).is_equal(1000)
	var getrennt: Array = []
	for i: int in 12:
		getrennt.append([2 * i + 1, 2 * i + 2])
	assert_int(InvestitionenFormeln.hub_pm(r, _folgen(getrennt))).is_equal(83)
	assert_str(InvestitionenFormeln.stil_etikett(r, 83)).is_equal("Direkt")


func test_grosse_preise_nahe_zehn_hoch_13() -> void:
	var w: Dictionary = IN0.duplicate()
	w[&"region_basis"] = 1000000000000
	w[&"region_faktor_pm"] = 3000
	w[&"kai_preis"] = 1000000000000
	w[&"kais_max"] = 11
	var start_kais: Array[int] = [1, 1, 1, 1]
	var p: InvestitionenRegeldaten.Pruefung = InvestitionenRegeldaten.pruefen(w, 4, start_kais, 4, 12, 120)
	assert_array(p.fehler).is_empty()
	var r: InvestitionenRegeldaten = p.regeldaten
	assert_int(InvestitionenFormeln.region_preis(r, 1)).is_equal(1000000000000)
	assert_int(InvestitionenFormeln.region_preis(r, 2)).is_equal(3000000000000)
	assert_int(InvestitionenFormeln.region_preis(r, 3)).is_equal(9000000000000)
	assert_int(InvestitionenFormeln.kaufpreis_kai(r, 1, 11)).is_equal(10000000000000)
