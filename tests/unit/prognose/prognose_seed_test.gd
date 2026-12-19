## Prognose Story 003: `prognose_seed` nach der zweistufigen GDD-Formel (Regel 4; AC-8, AC-9). Ein absoluter Wert fehlt
## absichtlich: Der Testvektor aus dem Spike liegt noch nicht vor (Prognose OQ-1); es steht kein erfundener Wert im Test.
extends GdUnitTestSuite

const EINSTELLUNGEN: GDScript = preload("res://tests/fixtures/prognose/prognose_einstellungen_fixture.gd")
const WELT_SEED: int = 123456789
const START_S: int = 1794096000
const LOG_LAENGE: int = 42
const MASKE_32: int = 0xFFFFFFFF


func _seed(welt_seed: int = WELT_SEED, start_s: int = START_S, log_laenge: int = LOG_LAENGE) -> int:
	return KernFork.prognose_seed(welt_seed, start_s, log_laenge)


# AC-1: Die Ableitung ist die zweistufige Formel der GDD. Bis zum Testvektor (Prognose OQ-1) prüft das nur die
# Zusammensetzung, nicht einen absoluten Wert.
func test_formel_ist_zweistufig_nach_gdd() -> void:
	var s1: int = Zufall.zufall_wert(WELT_SEED, START_S >> 32, KernFork.ART_PROGNOSE_SEED, START_S & MASKE_32)
	assert_int(_seed()).is_equal(Zufall.zufall_wert(s1, 0, KernFork.ART_PROGNOSE_SEED, LOG_LAENGE))


# AC-2 (GDD AC-8): bitgleich, ungleich welt_seed, in 0 bis 2^32-1.
func test_zwei_rechnungen_sind_bitgleich_ungleich_welt_seed_und_im_bereich() -> void:
	var a: int = _seed()
	var b: int = _seed()
	assert_int(a).is_equal(b)
	assert_int(a).is_not_equal(WELT_SEED)
	assert_int(a).is_between(0, MASKE_32)


# AC-3 (GDD AC-9): nur log_laenge 42 gegen 43.
func test_log_laenge_aendert_den_seed() -> void:
	assert_int(_seed(WELT_SEED, START_S, 43)).is_not_equal(_seed())


# AC-3 (GDD AC-9): nur start_s 5 gegen 2^32 + 5 (Zweig start_s >> 32).
func test_start_s_ueber_32_bit_aendert_den_seed() -> void:
	assert_int(_seed(WELT_SEED, 5, LOG_LAENGE)).is_not_equal(_seed(WELT_SEED, (1 << 32) + 5, LOG_LAENGE))


# Der Seed hängt auch am welt_seed und an der Startsekunde.
func test_welt_seed_und_start_s_aendern_den_seed() -> void:
	assert_int(_seed(WELT_SEED + 1)).is_not_equal(_seed())
	assert_int(_seed(WELT_SEED, START_S + 1)).is_not_equal(_seed())


# AC-2: Rechnen ändert weder Zufallsindex noch Fehlerzähler noch die Prüfsumme P des Kerns.
func test_rechnen_aendert_index_fehler_und_pruefsumme_nicht() -> void:
	var a: EchterKernAufbau = EchterKernAufbau.bauen()
	assert_bool(a.gruenden()).is_true()
	var summe: String = a.summe()
	var fehler: int = a.kern.fehler_wert()
	_seed(a.kern.welt_seed(), a.kern.spielzeit_s(), a.kern.log_laenge())
	assert_int(a.kern.zufall_zustand().letzter_index(0, KernFork.ART_PROGNOSE_SEED)).is_equal(ZufallZustand.KEIN_INDEX)
	assert_int(a.kern.fehler_wert()).is_equal(fehler)
	assert_str(a.summe()).is_equal(summe)


# Die Prognose leitet den Seed aus Welt-Seed, Startsekunde und Log-Länge des Stands ab, aus dem der Fork entsteht.
func test_prognose_nutzt_start_s_und_log_laenge_des_stands() -> void:
	var a: EchterKernAufbau = EchterKernAufbau.bauen()
	assert_bool(a.gruenden()).is_true()
	a.bestuecken()
	var p: Prognose = a.kern.prognose as Prognose
	EINSTELLUNGEN.verdrahten(p)
	var kommando: Kommando = Kommando.new()
	kommando.art = &"takt_setzen"
	kommando.besitzer = 1
	var kandidaten: Array[Kommando] = [kommando]
	p.lauf_anfordern(&"brennpunkt", kandidaten, &"oeffnen")
	a.uhr.vorwaerts(3)
	a.kern.zeit_pruefen()
	var start_s: int = a.kern.spielzeit_s()
	var log_laenge: int = a.kern.log_laenge()
	a.kern.bild()
	var lauf: Prognose.Lauf = p.laeufe()[0]
	assert_int(lauf.seed).is_equal(KernFork.prognose_seed(a.kern.welt_seed(), start_s, log_laenge))
	assert_int(lauf.fork.seed_wirksam()).is_equal(lauf.seed)
