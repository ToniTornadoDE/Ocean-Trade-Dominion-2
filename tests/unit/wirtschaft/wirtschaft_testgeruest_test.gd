## Prüft das Testgerüst von Wirtschaft (Story 007): Fixtures WA0, WA-R, W1, die Doubles und
## die Seams (GDD "Testvoraussetzungen").
extends GdUnitTestSuite

const T_W: int = 1_794_096_000


# AC-1
func test_wa0_besteht_die_pruefung_aus_story_001() -> void:
	var p: WirtschaftRegeldaten.Pruefung = RegeldatenWa0.pruefung()
	assert_bool(p.ok()).is_true()
	assert_int(p.regeldaten.startkapital).is_equal(10_000_000)
	assert_int(RegeldatenWa0.kaufpreis(RegeldatenWa0.KLASSE_K)).is_equal(7_200_000)
	assert_int(RegeldatenWa0.kaufpreis(RegeldatenWa0.KLASSE_H)).is_equal(24_000_000)
	assert_int(RegeldatenWa0.betriebskosten_tag(RegeldatenWa0.KLASSE_K)).is_equal(800_000)
	assert_int(RegeldatenWa0.betriebskosten_tag(RegeldatenWa0.KLASSE_H)).is_equal(2_600_000)


# AC-1
func test_wa_r_gleicht_wa0_bis_auf_betriebskosten() -> void:
	assert_dict(RegeldatenWaR.abschnitt()).is_equal(RegeldatenWa0.abschnitt())
	assert_bool(RegeldatenWaR.regeldaten() != null).is_true()
	assert_int(RegeldatenWaR.betriebskosten_tag(RegeldatenWa0.KLASSE_K)).is_equal(43_200)
	assert_int(RegeldatenWaR.betriebskosten_tag(RegeldatenWa0.KLASSE_H)).is_equal(43_200)
	assert_int(RegeldatenWaR.kaufpreis(RegeldatenWa0.KLASSE_K)).is_equal(7_200_000)


# AC-2
func test_w1_distanzen_ergeben_erloes_je_teu() -> void:
	var w: WeltdatenW1 = WeltdatenW1.new()
	var r: WirtschaftRegeldaten = RegeldatenWa0.regeldaten()
	assert_int(r.erloes_grund + r.erloes_je_sm * w.distanz(1, 2)).is_equal(7000)
	assert_int(r.erloes_grund + r.erloes_je_sm * w.distanz(1, 3)).is_equal(17000)
	assert_int(r.erloes_grund + r.erloes_je_sm * w.distanz(2, 3)).is_equal(12000)
	assert_int(w.distanz(3, 2)).is_equal(200)


# AC-2
func test_w1_kennung_99_ist_unbekannt() -> void:
	var w: WeltdatenW1 = WeltdatenW1.new()
	assert_bool(w.hafen_bekannt(99)).is_false()
	assert_bool(w.klasse_bekannt(99)).is_false()
	assert_bool(w.hafen_bekannt(6)).is_true()
	assert_bool(w.hafen_bekannt(7)).is_false()
	assert_int(w.distanz(1, 99)).is_equal(0)
	assert_int(w.distanz(1, 1)).is_equal(0)


# AC-3
func test_sr_double_liefert_vor_der_sekunde_1_danach_2() -> void:
	var sr: SrLesesichtDouble = SrLesesichtDouble.new()
	sr.flotte_setzen(1, 1, 1)
	sr.flotte_ab(1, 1, T_W + 3600, 2)
	assert_int(sr.flotte(1, 1, T_W + 3599)).is_equal(1)
	assert_int(sr.flotte(1, 1, T_W + 3600)).is_equal(2)
	assert_int(sr.flotte(1, 1, T_W + 9999)).is_equal(2)
	assert_int(sr.flotte(2, 1, T_W)).is_equal(0)
	assert_int(sr.flotte(1, 2, T_W)).is_equal(0)


# AC-3
func test_fa_double_plant_stuendlich_und_protokolliert() -> void:
	var zeiten: Array[int] = FaDouble.stuendlich(T_W, 3)
	var fa: FaDouble = FaDouble.new(zeiten, 1, 1, 2, 20)
	var aufrufe: Array = []
	fa.empfaenger = func(b: int, h: int, z: int, m: int) -> void: aufrufe.append([b, h, z, m])
	var ereignisse: Array[Ereignis] = fa.geplante_ereignisse()
	assert_int(ereignisse.size()).is_equal(3)
	assert_array(fa.ereignisarten()).contains_exactly([FaDouble.ART])
	assert_int(FaDouble.PHASE).is_equal(30)
	for e: Ereignis in ereignisse:
		fa.ereignis_behandeln(e)
	assert_int(fa.protokoll.size()).is_equal(3)
	assert_int(fa.protokoll[1][&"sekunde"]).is_equal(T_W + 3600)
	assert_int(fa.protokoll[1][&"menge"]).is_equal(20)
	assert_array(aufrufe[2]).is_equal([1, 1, 2, 20])
	assert_bool(fa.schluessel() == &"fracht").is_true()


# AC-4
func test_in_double_protokolliert_pruefung_und_wirkung() -> void:
	var inn: InDouble = InDouble.new()
	inn.pruefer = func(_k: Kommando) -> bool: return false
	inn.buchen = func(_k: Kommando) -> int: return 7
	var k: Kommando = Kommando.new()
	k.art = InDouble.ART
	assert_bool(inn.kommando_pruefen(k).angenommen).is_false()
	assert_int(inn.kommando_anwenden(k).betrag).is_equal(7)
	assert_int(inn.antworten.size()).is_equal(2)
	assert_bool(inn.antworten[0][&"phase"] == &"pruefen").is_true()
	assert_bool(inn.antworten[1][&"phase"] == &"anwenden").is_true()
	assert_array(inn.kommandoarten()).contains_exactly([InDouble.ART])
	assert_bool(inn.schluessel() == &"investitionen").is_true()


# AC-4
func test_seams_setzen_konto_felder_im_testbau() -> void:
	var s: WirtschaftSeams = WirtschaftSeams.new(true)
	var konto: Konto = Konto.neu(1, 0, T_W)
	assert_bool(s.kasse_setzen(konto, -500)).is_true()
	assert_bool(s.schuld_setzen(konto, 900)).is_true()
	assert_bool(s.summe_setzen(konto, HauptbuchZeile.Art.ERLOES, 1234, 56)).is_true()
	var marken: Array[Kaufmarke] = [Kaufmarke.neu(RegeldatenWa0.KLASSE_K, T_W + 10)]
	assert_bool(s.kaufmarken_setzen(konto, marken)).is_true()
	assert_int(konto.kasse).is_equal(-500)
	assert_int(konto.schuld).is_equal(900)
	assert_int(konto.summe.betraege[HauptbuchZeile.Art.ERLOES]).is_equal(1234)
	assert_int(konto.summe.teu).is_equal(56)
	assert_int(konto.kaufmarken.size()).is_equal(1)
	assert_bool(konto.kaufmarken[0] != marken[0]).is_true()
	var aufgerufen: Array = []
	var ergebnis: Variant = s.kauf_buchen_ohne_pruefung(
			func(a: int) -> int:
				aufgerufen.append(a)
				return a + 1, [4])
	assert_int(ergebnis).is_equal(5)
	assert_array(aufgerufen).is_equal([4])


# AC-4
func test_seams_fehlen_im_produktionsbau() -> void:
	var s: WirtschaftSeams = WirtschaftSeams.new(false)
	var konto: Konto = Konto.neu(1, 100, T_W)
	assert_bool(s.verfuegbar()).is_false()
	assert_bool(s.kasse_setzen(konto, -500)).is_false()
	assert_bool(s.schuld_setzen(konto, 900)).is_false()
	assert_bool(s.summe_setzen(konto, HauptbuchZeile.Art.ERLOES, 1, 1)).is_false()
	assert_bool(s.kaufmarken_setzen(konto, [] as Array[Kaufmarke])).is_false()
	assert_bool(s.journal_modus_setzen(FakeSpeicher.new(), FakeSpeicher.Modus.SCHEITERN)).is_false()
	assert_object(s.kauf_buchen_ohne_pruefung(func() -> int: return 1)).is_null()
	assert_int(konto.kasse).is_equal(100)
	assert_int(konto.schuld).is_equal(0)


# AC-4
func test_seam_journal_modus_und_e_p_lesbar() -> void:
	var s: WirtschaftSeams = WirtschaftSeams.new(true)
	var speicher: FakeSpeicher = FakeSpeicher.new()
	assert_bool(s.journal_modus_setzen(speicher, FakeSpeicher.Modus.SCHEITERN)).is_true()
	speicher.journal_anhaengen(0, Kommando.new())
	speicher.ausliefern()
	assert_int(speicher.journal_anzahl()).is_equal(0)
	assert_bool(s.journal_modus_setzen(speicher, FakeSpeicher.Modus.NORMAL)).is_true()
	speicher.journal_anhaengen(1, Kommando.new())
	speicher.ausliefern()
	assert_int(speicher.journal_anzahl()).is_equal(1)
	var kern: Kern = SzFabrik.sz_bauen().kern
	assert_int(s.fehler_lesen(kern)).is_equal(0)
	assert_bool(s.pruefsumme_lesen(kern) != -1).is_true()
	assert_int(s.pruefsumme_lesen(kern)).is_equal(s.pruefsumme_lesen(kern))
