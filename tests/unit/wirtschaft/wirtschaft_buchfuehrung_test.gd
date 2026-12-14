## Prüft den Abgleich der Buchführung und den Hook `invarianten()` (Story 016, GDD AC-36, AC-37,
## ADR-0005 §9: Kaufmarken gegen Flotte).
extends GdUnitTestSuite

const T_W: int = WirtschaftSzenario.T_W
const STARTKAPITAL: int = 10_000_000


## Baut Wirtschaft mit [param flotte_n] Schiffen der Klasse 1 und der Weltsekunde [param sekunde];
## liefert auch das Register, damit der Test die Invariante gegen dieselbe Sicht ruft.
func _bauen(flotte_n: int, sekunde: int) -> Array:
	var flotte: SrLesesichtDouble = SrLesesichtDouble.new()
	if flotte_n > 0:
		flotte.flotte_setzen(1, 1, flotte_n)
	var besitzer: Array[int] = [1]
	var w: Wirtschaft = Wirtschaft.new(KernEinstellungen.new(), RegeldatenWa0.regeldaten(),
			WeltdatenW1.new(), flotte, besitzer)
	w.fehler_port_setzen(FehlerPort.new())
	var zeit: WirtschaftSzenario.ZeitRegister = WirtschaftSzenario.ZeitRegister.new()
	zeit.sekunde = sekunde
	w.startzustand_anlegen(Gruendung.new(), zeit)
	return [w, zeit]


# AC-36 und AC-37: Lauf aus AC-35, nach jedem Stichtag geprüft.
func test_ac36_ac37_lauf_626400_nach_jedem_stichtag_ohne_verstoss() -> void:
	var port: FehlerPort = FehlerPort.new()
	var w: Wirtschaft = WirtschaftSzenario.wirtschaft_bauen(port, 1, T_W)
	var meldungen: Array[String] = []
	var pruefung: Callable = func(wirtschaft: Wirtschaft) -> void:
		meldungen.append_array(Buchfuehrung.verstoesse(wirtschaft.konto(1), STARTKAPITAL, 0))

	var stichtage: int = WirtschaftSzenario.bis_stichtag_rechnen(w, T_W + 626_400, pruefung)

	assert_int(stichtage).is_equal(15)
	assert_array(meldungen).is_empty()
	var k: Konto = w.konto(1)
	var je_art: Array[int] = Buchfuehrung.summe_je_art(k)
	assert_int(je_art[HauptbuchZeile.Art.ERLOES]).is_equal(24_360_000)
	assert_int(Buchfuehrung.teu_gesamt(k)).is_equal(3_480)
	assert_int(je_art[HauptbuchZeile.Art.BETRIEB]).is_equal(5_800_000)
	assert_int(port.wert()).is_equal(0)


# AC-37: der Abgleich schlägt an, wenn Kasse, Schuld, Zeilen oder Summe nicht passen.
func test_ac37_abgleich_meldet_abweichungen() -> void:
	var w: Wirtschaft = WirtschaftSzenario.wirtschaft_bauen(FehlerPort.new(), 1, T_W)
	WirtschaftSzenario.bis_stichtag_rechnen(w, T_W + 86_400 * 2)
	var k: Konto = w.konto(1)
	assert_array(Buchfuehrung.verstoesse(k, STARTKAPITAL, 0)).is_empty()

	k.kasse += 1
	assert_int(Buchfuehrung.verstoesse(k, STARTKAPITAL, 0).size()).is_equal(1)
	k.kasse -= 1
	k.schuld += 5
	assert_int(Buchfuehrung.verstoesse(k, STARTKAPITAL, 0).size()).is_equal(1)
	k.schuld -= 5
	k.hauptbuch[0].betrag = 0
	assert_bool(Buchfuehrung.verstoesse(k, STARTKAPITAL, 0).is_empty()).is_false()


# AC-37: Lauf ab einem Seam mit eigenem Anfangswert, Kauf und Kredit über die Kommandos.
func test_ac37_lauf_ab_seam_nutzt_anfangswerte_nach_dem_seam() -> void:
	var paar: Array = _bauen(1, 10_800)
	var w: Wirtschaft = paar[0]
	var seams: WirtschaftSeams = WirtschaftSeams.new(true)
	var k: Konto = w.konto(1)
	seams.kasse_setzen(k, 5_000_000)
	seams.schuld_setzen(k, 1_000_000)
	var kasse_anfang: int = k.kasse
	var schuld_anfang: int = k.schuld

	w.kauf_buchen(1, 2_000_000, Wirtschaft.KAUF_ART_SCHIFF, 1)
	var kredit: Kommando = Kommando.new()
	kredit.art = Wirtschaft.KOMMANDO_KREDIT_AUFNEHMEN
	kredit.besitzer = 1
	kredit.nutzdaten = {Wirtschaft.NUTZ_BETRAG: 500_000}
	w.kommando_anwenden(kredit)

	assert_int(k.kasse).is_equal(3_500_000)
	assert_int(k.schuld).is_equal(1_500_000)
	assert_array(Buchfuehrung.verstoesse(k, kasse_anfang, schuld_anfang)).is_empty()
	assert_bool(Buchfuehrung.verstoesse(k, STARTKAPITAL, 0).is_empty()).is_false()


# Kaufmarken gegen Flotte: ein Verstoß je Konto und Klasse.
func test_kaufmarken_ueber_flotte_ergibt_genau_eine_verletzung() -> void:
	var paar: Array = _bauen(1, 10_800)
	var w: Wirtschaft = paar[0]
	var register: LesesichtRegister = paar[1]
	var seams: WirtschaftSeams = WirtschaftSeams.new(true)
	var marken: Array[Kaufmarke] = [Kaufmarke.neu(&"1", 100), Kaufmarke.neu(&"1", 200)]
	seams.kaufmarken_setzen(w.konto(1), marken)

	var invarianten: Array[Invariante] = w.invarianten()

	assert_int(invarianten.size()).is_equal(1)
	assert_bool(invarianten[0].pruefung.call(register)).is_false()
	assert_array(w.kaufmarken_verstoesse(register)).is_equal([Vector2i(1, 1)])


func test_kaufmarken_passend_zur_flotte_ergibt_keine_verletzung() -> void:
	var paar: Array = _bauen(2, 10_800)
	var w: Wirtschaft = paar[0]
	var register: LesesichtRegister = paar[1]
	var seams: WirtschaftSeams = WirtschaftSeams.new(true)
	var marken: Array[Kaufmarke] = [Kaufmarke.neu(&"1", 100), Kaufmarke.neu(&"1", 200)]
	seams.kaufmarken_setzen(w.konto(1), marken)

	assert_bool(w.invarianten()[0].pruefung.call(register)).is_true()
	assert_array(w.kaufmarken_verstoesse(register)).is_empty()
	seams.kaufmarken_setzen(w.konto(1), [] as Array[Kaufmarke])
	assert_array(w.kaufmarken_verstoesse(register)).is_empty()
