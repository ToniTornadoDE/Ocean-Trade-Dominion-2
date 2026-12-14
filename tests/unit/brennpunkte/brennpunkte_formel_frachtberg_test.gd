## Prüft die Formeln `wartend_hl` und `frachtberg_teu` (Brennpunkte Story 003; GDD AC-1 und AC-2;
## TR-brennpunkte-003). Die Formeln sind reine statische Funktionen über Ganzzahlen, also ohne Doubles.
extends GdUnitTestSuite

const LINIE_A: int = 11
const LINIE_B: int = 12
const LINIE_D: int = 14
const KAP_K: int = 120
const KAP_H: int = 300
const PM_START: int = 1500


## AC-1: Hafen 2 mit 150 TEU nach 3 (Linie B), 90 nach 5 (Linie D) und 40 TEU ohne Weg.
func test_wartend_hl_zaehlt_je_erste_linie_und_ignoriert_kein_weg() -> void:
	var teu: Array[int] = [150, 90, 40]
	var erste: Array[int] = [LINIE_B, LINIE_D, BrennpunkteFormeln.KEIN_WEG]
	assert_int(BrennpunkteFormeln.wartend_hl(LINIE_B, teu, erste)).is_equal(150)
	assert_int(BrennpunkteFormeln.wartend_hl(LINIE_D, teu, erste)).is_equal(90)
	assert_int(BrennpunkteFormeln.wartend_hl(LINIE_A, teu, erste)).is_equal(0)


func test_wartend_hl_summiert_mehrere_ziele_derselben_linie() -> void:
	var teu: Array[int] = [150, 90, 40]
	var erste: Array[int] = [LINIE_B, LINIE_B, BrennpunkteFormeln.KEIN_WEG]
	assert_int(BrennpunkteFormeln.wartend_hl(LINIE_B, teu, erste)).is_equal(240)


func test_wartend_hl_leere_eingaben_ergeben_null() -> void:
	var leer: Array[int] = []
	assert_int(BrennpunkteFormeln.wartend_hl(LINIE_A, leer, leer)).is_equal(0)


func test_wartend_hl_ungleich_lange_eingaben_zaehlen_nur_gepaarte() -> void:
	var teu: Array[int] = [150, 90]
	var erste: Array[int] = [LINIE_B]
	assert_int(BrennpunkteFormeln.wartend_hl(LINIE_B, teu, erste)).is_equal(150)
	assert_int(BrennpunkteFormeln.wartend_hl(LINIE_D, teu, erste)).is_equal(0)


## AC-2: Ergebnisspalte der GDD-Tabelle, Schwelle `>=`.
func test_frachtberg_schwelle_klasse_k() -> void:
	var fehler: Fehlerzaehler = Fehlerzaehler.new()
	var schwelle: int = BrennpunkteFormeln.frachtberg_teu(KAP_K, PM_START, fehler)
	assert_int(schwelle).is_equal(180)
	assert_bool(BrennpunkteFormeln.ist_frachtberg(180, schwelle)).is_true()
	assert_bool(BrennpunkteFormeln.ist_frachtberg(179, schwelle)).is_false()
	assert_int(fehler.wert).is_equal(0)


func test_frachtberg_schwelle_klasse_h() -> void:
	var fehler: Fehlerzaehler = Fehlerzaehler.new()
	var schwelle: int = BrennpunkteFormeln.frachtberg_teu(KAP_H, PM_START, fehler)
	assert_int(schwelle).is_equal(450)
	assert_bool(BrennpunkteFormeln.ist_frachtberg(449, schwelle)).is_false()
	assert_bool(BrennpunkteFormeln.ist_frachtberg(450, schwelle)).is_true()


## Linie ohne Schiffe: Bezugsklasse Küstenfrachter, also kap_bezug = KAP_K.
func test_frachtberg_ohne_schiffe_gilt_kuestenfrachter() -> void:
	var fehler: Fehlerzaehler = Fehlerzaehler.new()
	var schwelle: int = BrennpunkteFormeln.frachtberg_teu(KAP_K, PM_START, fehler)
	assert_bool(BrennpunkteFormeln.ist_frachtberg(180, schwelle)).is_true()


func test_frachtberg_obergrenze_bei_pm_2000() -> void:
	var fehler: Fehlerzaehler = Fehlerzaehler.new()
	var schwelle: int = BrennpunkteFormeln.frachtberg_teu(KAP_H, 2000, fehler)
	assert_int(schwelle).is_equal(600)
	assert_bool(BrennpunkteFormeln.ist_frachtberg(600, schwelle)).is_true()


## Halbe runden von null weg: 121 * 1500 / 1000 = 181,5 ergibt 182.
func test_frachtberg_rundet_ueber_rund_div() -> void:
	var fehler: Fehlerzaehler = Fehlerzaehler.new()
	assert_int(BrennpunkteFormeln.frachtberg_teu(121, PM_START, fehler)).is_equal(182)
