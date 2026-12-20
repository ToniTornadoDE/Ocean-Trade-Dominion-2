## Prüft `wert_kumuliert` und `wert_gueltig` der Wirtschafts-Lesesicht (Story 030; GDD Nachweis
## Formeln `wert_kumuliert` und `wert_gueltig`, Wirtschaft Formel `betrieb_periode`, Prognose AC-49).
## Ohne Kern und ohne Datei-I/O: Wirtschaft mit Double für die Flotte oder direkt gesetzte Sicht.
extends GdUnitTestSuite

const GRENZE: int = GeldRechnung.GRENZE
const KAUFPREIS: int = 7_200_000
const ERLOES: StringName = WirtschaftLesesicht.ART_ERLOES
const TEU: StringName = WirtschaftLesesicht.ART_TEU
const BETRIEB: StringName = WirtschaftLesesicht.ART_BETRIEB
const BE: StringName = WirtschaftLesesicht.ART_BETRIEBSERGEBNIS


## Wirtschaft mit einem K ab 0; mit [param zweites] kauft sie in Sekunde 10 000 ein zweites.
class Lage extends RefCounted:
	var w: Wirtschaft
	var zeit: WirtschaftSzenario.ZeitRegister = WirtschaftSzenario.ZeitRegister.new()
	var port: FehlerPort = FehlerPort.new()
	var zweites: bool = false
	var gekauft: bool = false

	func _init(mit_zweitem: bool) -> void:
		zweites = mit_zweitem
		var flotte: SrLesesichtDouble = SrLesesichtDouble.new()
		flotte.flotte_setzen(1, 1, 1)
		if zweites:
			flotte.flotte_ab(1, 1, 10_000, 2)
		var besitzer: Array[int] = [1]
		w = Wirtschaft.new(KernEinstellungen.new(), RegeldatenWa0.regeldaten(), WeltdatenW1.new(),
				flotte, besitzer)
		w.fehler_port_setzen(port)
		w.startzustand_anlegen(Gruendung.new(), zeit)

	## Rechnet Kauf und alle Stichtage bis einschließlich [param t] und baut die Sicht zu `t`.
	func sicht(t: int) -> WirtschaftLesesicht:
		if zweites and not gekauft and t >= 10_000:
			zeit.sekunde = 10_000
			w.kauf_buchen(1, KAUFPREIS, Wirtschaft.KAUF_ART_SCHIFF, 1)
			gekauft = true
		while w.naechster_stichtag_s() <= t:
			zeit.sekunde = w.naechster_stichtag_s()
			w.stichtag_rechnen(w.konto(1), zeit.sekunde)
		zeit.sekunde = t
		return w.lesesicht_aufbauen(1)


## Sicht ohne Wirtschaft: ein K, Periode ab 0, Stichtag 43 200, 800 000 je Tag.
func _sicht() -> WirtschaftLesesicht:
	var s: WirtschaftLesesicht = WirtschaftLesesicht.new()
	s.periode_nummer = 15
	s.periode_beginn_s = 0
	s.naechster_stichtag_s = 43_200
	s.flotte = {&"1": 1}
	s.betriebskosten_tag = {&"1": 800_000}
	return s


func _zeile(nummer: int, art: int, betrag: int, teu_wert: int = 0) -> HauptbuchZeile:
	var z: HauptbuchZeile = HauptbuchZeile.new()
	z.periodennummer = nummer
	z.art = art
	z.betrag = betrag
	z.teu = teu_wert
	return z


func _betrieb_differenz(zweites: bool, start_s: int, m: int) -> int:
	var lage: Lage = Lage.new(zweites)
	var a: int = lage.sicht(start_s).wert_kumuliert(BETRIEB, start_s)
	return lage.sicht(start_s + m).wert_kumuliert(BETRIEB, start_s + m) - a


# AC-1: Werte aus Nachweis AC-1
func test_betriebsergebnis_aus_nachweis_ac_1() -> void:
	var s: WirtschaftLesesicht = _sicht()
	s.erloese = 1_575_000
	assert_int(s.wert_kumuliert(BETRIEB, 28_800)).is_equal(266_667)
	assert_int(s.wert_kumuliert(ERLOES, 28_800)).is_equal(1_575_000)
	assert_int(s.wert_kumuliert(BE, 28_800)).is_equal(1_308_333)


# AC-1: Nachweis AC-2, 14 gehaltene Zeilen gehen ein, Kauf, Kredit, Zins, Tilgung nicht
func test_summe_zeilen_und_laufende_erloese_gehen_ein() -> void:
	var s: WirtschaftLesesicht = _sicht()
	s.summe.betraege[HauptbuchZeile.Art.ERLOES] = 500_000
	for i: int in 12:
		s.hauptbuch.append(_zeile(i + 1, HauptbuchZeile.Art.ERLOES, 25_000))
	s.hauptbuch.append(_zeile(13, HauptbuchZeile.Art.ERLOES, 100_000))
	s.hauptbuch.append(_zeile(14, HauptbuchZeile.Art.ERLOES, 100_000))
	s.hauptbuch.append(_zeile(14, HauptbuchZeile.Art.KAUF, 7_200_000))
	s.hauptbuch.append(_zeile(14, HauptbuchZeile.Art.KREDIT, 1_000_000))
	s.hauptbuch.append(_zeile(14, HauptbuchZeile.Art.ZINS, 5_000))
	s.hauptbuch.append(_zeile(14, HauptbuchZeile.Art.TILGUNG, 9_000))
	s.erloese = 1_575_000
	assert_int(s.hauptbuch.size()).is_equal(18)
	assert_int(s.wert_kumuliert(ERLOES, 100)).is_equal(2_575_000)
	assert_int(s.wert_kumuliert(BETRIEB, 0)).is_equal(0)
	assert_int(s.wert_kumuliert(BE, 0)).is_equal(2_575_000)


func test_zeilen_der_laufenden_periode_zaehlen_nicht_doppelt() -> void:
	var s: WirtschaftLesesicht = _sicht()
	s.hauptbuch.append(_zeile(15, HauptbuchZeile.Art.ERLOES, 21_000, 3))
	s.erloese = 21_000
	s.teu = 3
	assert_int(s.wert_kumuliert(ERLOES, 10)).is_equal(21_000)
	assert_int(s.wert_kumuliert(TEU, 10)).is_equal(3)


func test_betrieb_summiert_summe_und_zeilen() -> void:
	var s: WirtschaftLesesicht = _sicht()
	s.summe.betraege[HauptbuchZeile.Art.BETRIEB] = 1_000
	s.hauptbuch.append(_zeile(14, HauptbuchZeile.Art.BETRIEB, 200_000))
	assert_int(s.wert_kumuliert(BETRIEB, 0)).is_equal(201_000)


# OP-3: teu über dieselbe Funktion
func test_teu_aus_summe_zeilen_und_periode() -> void:
	var s: WirtschaftLesesicht = _sicht()
	s.summe.teu = 100
	s.hauptbuch.append(_zeile(14, HauptbuchZeile.Art.ERLOES, 5, 20))
	s.teu = 3
	assert_int(s.wert_kumuliert(TEU, 0)).is_equal(123)
	assert_bool(s.wert_gueltig(TEU, 0)).is_true()


# AC-2 V1
func test_v1_ein_schiff_start_1() -> void:
	assert_int(Lage.new(false).sicht(1).wert_kumuliert(BETRIEB, 1)).is_equal(9)
	var erwartet: Array[Vector2i] = [Vector2i(3_600, 33_334), Vector2i(14_400, 133_334),
			Vector2i(43_200, 400_000), Vector2i(86_400, 800_000), Vector2i(172_800, 1_600_000)]
	for e: Vector2i in erwartet:
		assert_int(_betrieb_differenz(false, 1, e.x)).is_equal(e.y)
	assert_int(Lage.new(false).sicht(3_601).wert_kumuliert(BETRIEB, 3_601)).is_equal(33_343)
	assert_int(Lage.new(false).sicht(43_201).wert_kumuliert(BETRIEB, 43_201)).is_equal(400_009)
	assert_int(Lage.new(false).sicht(172_801).wert_kumuliert(BETRIEB, 172_801)).is_equal(1_600_009)


# AC-2 V2
func test_v2_ein_schiff_start_10000_ueber_stichtag() -> void:
	assert_int(Lage.new(false).sicht(10_000).wert_kumuliert(BETRIEB, 10_000)).is_equal(92_593)
	var erwartet: Array[Vector2i] = [Vector2i(3_600, 33_333), Vector2i(14_400, 133_333),
			Vector2i(43_200, 400_000), Vector2i(86_400, 800_000), Vector2i(172_800, 1_600_000)]
	for e: Vector2i in erwartet:
		assert_int(_betrieb_differenz(false, 10_000, e.x)).is_equal(e.y)
	assert_int(Lage.new(false).sicht(13_600).wert_kumuliert(BETRIEB, 13_600)).is_equal(125_926)
	assert_int(Lage.new(false).sicht(24_400).wert_kumuliert(BETRIEB, 24_400)).is_equal(225_926)
	assert_int(Lage.new(false).sicht(182_800).wert_kumuliert(BETRIEB, 182_800)).is_equal(1_692_593)


# AC-3 V3
func test_v3_zweites_schiff_kaufpreis_geht_nicht_ein() -> void:
	assert_int(Lage.new(true).sicht(10_000).wert_kumuliert(BETRIEB, 10_000)).is_equal(92_593)
	var erwartet: Array[Vector2i] = [Vector2i(3_600, 66_666), Vector2i(14_400, 266_666),
			Vector2i(43_200, 799_999), Vector2i(86_400, 1_599_999), Vector2i(172_800, 3_199_999)]
	for e: Vector2i in erwartet:
		assert_int(_betrieb_differenz(true, 10_000, e.x)).is_equal(e.y)
	var rest: Array[Vector2i] = [Vector2i(13_600, 159_259), Vector2i(24_400, 359_259),
			Vector2i(53_200, 892_592), Vector2i(96_400, 1_692_592), Vector2i(182_800, 3_292_592)]
	for r: Vector2i in rest:
		assert_int(Lage.new(true).sicht(r.x).wert_kumuliert(BETRIEB, r.x)).is_equal(r.y)
	assert_int(Lage.new(true).sicht(24_400).wert_kumuliert(ERLOES, 24_400)).is_equal(0)


# AC-4 Betrieb
func test_stichtag_betrieb_ohne_sprung() -> void:
	var lage: Lage = Lage.new(false)
	assert_int(lage.sicht(21_599).wert_kumuliert(BETRIEB, 21_599)).is_equal(199_991)
	# Sicht bei 21 600 vor der Stichtagsbuchung: der Stichtag ist noch nicht gerechnet.
	lage.zeit.sekunde = 21_600
	assert_int(lage.w.naechster_stichtag_s()).is_equal(21_600)
	var vor: int = lage.w.lesesicht_aufbauen(1).wert_kumuliert(BETRIEB, 21_600)
	assert_int(vor).is_equal(200_000)
	lage.w.stichtag_rechnen(lage.w.konto(1), 21_600)
	var nach: int = lage.w.lesesicht_aufbauen(1).wert_kumuliert(BETRIEB, 21_600)
	assert_int(nach).is_equal(vor)
	assert_int(lage.sicht(21_601).wert_kumuliert(BETRIEB, 21_601)).is_equal(200_009)


# AC-4 Erlöse
func test_stichtag_erloese_bleiben_gleich() -> void:
	var lage: Lage = Lage.new(false)
	lage.zeit.sekunde = 100
	lage.w.fracht_abgeliefert(1, 1, 2, 3)
	var davor: int = lage.sicht(21_599).wert_kumuliert(ERLOES, 21_599)
	assert_int(davor).is_equal(21_000)
	lage.zeit.sekunde = 21_600
	assert_int(lage.w.lesesicht_aufbauen(1).wert_kumuliert(ERLOES, 21_600)).is_equal(21_000)
	assert_int(lage.sicht(21_600).wert_kumuliert(ERLOES, 21_600)).is_equal(21_000)
	assert_int(lage.sicht(21_601).wert_kumuliert(ERLOES, 21_601)).is_equal(21_000)


# Review 030: t vor `gueltig_ab_s` ist nicht rekonstruierbar
func test_t_vor_bauzeitpunkt_ist_ungueltig() -> void:
	var s: WirtschaftLesesicht = _sicht()
	s.gueltig_ab_s = 10_000
	s.flotte = {&"1": 2}
	s.kaufmarken.append(Kaufmarke.neu(&"1", 10_000))
	assert_bool(s.wert_gueltig(BETRIEB, 5_000)).is_false()
	assert_int(s.wert_kumuliert(BETRIEB, 5_000)).is_equal(0)
	assert_bool(s.wert_gueltig(BE, 5_000)).is_false()
	assert_bool(s.wert_gueltig(BETRIEB, 10_000)).is_true()
	assert_int(s.wert_kumuliert(BETRIEB, 10_000)).is_equal(92_593)


# Review 030: lesesicht_aufbauen liefert Kopien
func test_sicht_haelt_kopien() -> void:
	var lage: Lage = Lage.new(true)
	lage.zeit.sekunde = 10_000
	lage.w.kauf_buchen(1, KAUFPREIS, Wirtschaft.KAUF_ART_SCHIFF, 1)
	lage.w.fracht_abgeliefert(1, 1, 2, 3)
	var s: WirtschaftLesesicht = lage.w.lesesicht_aufbauen(1)
	var k: Konto = lage.w.konto(1)
	var wert: int = s.wert_kumuliert(BETRIEB, 10_000)
	assert_int(s.kaufmarken.size()).is_equal(1)
	k.kaufmarken[0].kaufsekunde = 99
	k.kaufmarken.append(Kaufmarke.neu(&"1", 5))
	k.hauptbuch[0].betrag = 1
	k.hauptbuch.clear()
	assert_int(s.kaufmarken.size()).is_equal(1)
	assert_int(s.kaufmarken[0].kaufsekunde).is_equal(10_000)
	assert_int(s.hauptbuch.size()).is_equal(2)
	s.flotte[&"1"] = 7
	s.betriebskosten_tag[&"1"] = 1
	var s2: WirtschaftLesesicht = lage.w.lesesicht_aufbauen(1)
	assert_int(s2.flotte[&"1"]).is_equal(2)
	assert_int(s2.betriebskosten_tag[&"1"]).is_equal(800_000)
	assert_int(wert).is_equal(92_593)


# AC-5
func test_erloese_nur_je_ablieferung() -> void:
	var lage: Lage = Lage.new(false)
	lage.zeit.sekunde = 100
	var a: int = lage.w.fracht_abgeliefert(1, 1, 2, 3)
	var nach_a: int = lage.sicht(100).wert_kumuliert(ERLOES, 100)
	assert_int(nach_a).is_equal(a)
	for t: int in [101, 5_000, 9_999]:
		assert_int(lage.sicht(t).wert_kumuliert(ERLOES, t)).is_equal(nach_a)
	lage.zeit.sekunde = 10_000
	var b: int = lage.w.fracht_abgeliefert(1, 1, 3, 2)
	assert_int(lage.sicht(10_000).wert_kumuliert(ERLOES, 10_000)).is_equal(nach_a + b)
	assert_int(lage.sicht(10_000).wert_kumuliert(TEU, 10_000)).is_equal(5)


# AC-6
func test_gesaettigter_summand_macht_wert_ungueltig() -> void:
	var s: WirtschaftLesesicht = _sicht()
	assert_bool(s.wert_gueltig(ERLOES, 0)).is_true()
	assert_bool(s.wert_gueltig(BE, 0)).is_true()
	s.summe.betraege[HauptbuchZeile.Art.ERLOES] = GRENZE
	assert_bool(s.wert_gueltig(ERLOES, 0)).is_false()
	assert_bool(s.wert_gueltig(BE, 0)).is_false()
	assert_bool(s.wert_gueltig(BETRIEB, 0)).is_true()
	assert_int(s.wert_kumuliert(ERLOES, 0)).is_equal(GRENZE)


func test_gesaettigte_zeile_und_laufende_erloese() -> void:
	var s: WirtschaftLesesicht = _sicht()
	s.hauptbuch.append(_zeile(3, HauptbuchZeile.Art.ERLOES, GRENZE))
	assert_bool(s.wert_gueltig(ERLOES, 0)).is_false()
	var t: WirtschaftLesesicht = _sicht()
	t.erloese = GRENZE
	assert_bool(t.wert_gueltig(ERLOES, 0)).is_false()
	assert_bool(t.wert_gueltig(BE, 0)).is_false()


func test_betrieb_summanden_nur_fuer_betrieb_und_betriebsergebnis() -> void:
	var a: WirtschaftLesesicht = _sicht()
	a.summe.betraege[HauptbuchZeile.Art.BETRIEB] = GRENZE
	assert_bool(a.wert_gueltig(BETRIEB, 0)).is_false()
	assert_bool(a.wert_gueltig(BE, 0)).is_false()
	assert_bool(a.wert_gueltig(ERLOES, 0)).is_true()
	var b: WirtschaftLesesicht = _sicht()
	b.hauptbuch.append(_zeile(3, HauptbuchZeile.Art.BETRIEB, GRENZE))
	assert_bool(b.wert_gueltig(BE, 0)).is_false()
	var c: WirtschaftLesesicht = _sicht()
	# Zwei Klassen mit je 2^63 − 1 für eine Sekunde: die Summe in `betrieb_periode` sättigt.
	c.betriebskosten_tag = {&"1": GRENZE, &"2": GRENZE}
	c.flotte = {&"1": 1, &"2": 1}
	assert_bool(c.wert_gueltig(BETRIEB, 1)).is_false()
	assert_bool(c.wert_gueltig(BE, 1)).is_false()


func test_gesaettigtes_teu_aendert_geldwerte_nicht() -> void:
	var s: WirtschaftLesesicht = _sicht()
	s.summe.teu = GRENZE
	s.teu = GRENZE
	assert_bool(s.wert_gueltig(ERLOES, 0)).is_true()
	assert_bool(s.wert_gueltig(BE, 0)).is_true()
	assert_bool(s.wert_gueltig(TEU, 0)).is_false()


# OP-1 (eigene Entscheidung): Summenüberlauf sättigt und macht den Wert ungültig, kein Umlauf
func test_summenueberlauf_saettigt_und_ist_ungueltig() -> void:
	var s: WirtschaftLesesicht = _sicht()
	s.summe.betraege[HauptbuchZeile.Art.ERLOES] = GRENZE - 1
	s.erloese = 5
	assert_int(s.wert_kumuliert(ERLOES, 0)).is_equal(GRENZE)
	assert_bool(s.wert_gueltig(ERLOES, 0)).is_false()


# OP-2 (eigene Entscheidung): t außerhalb des berechenbaren Bereichs ist ungültig
func test_t_ausserhalb_des_bereichs_ist_ungueltig() -> void:
	var s: WirtschaftLesesicht = _sicht()
	s.periode_beginn_s = 1_000
	assert_bool(s.wert_gueltig(BETRIEB, 999)).is_false()
	assert_int(s.wert_kumuliert(BETRIEB, 999)).is_equal(0)
	assert_bool(s.wert_gueltig(BETRIEB, 1_000)).is_true()
	assert_bool(s.wert_gueltig(BETRIEB, 43_200)).is_true()
	assert_bool(s.wert_gueltig(BETRIEB, 43_201)).is_false()
	s.naechster_stichtag_s = 0
	assert_bool(s.wert_gueltig(BETRIEB, 9_999_999)).is_true()


func test_unbekannte_art_ist_ungueltig() -> void:
	var s: WirtschaftLesesicht = _sicht()
	assert_bool(s.wert_gueltig(&"kauf", 0)).is_false()
	assert_int(s.wert_kumuliert(&"kauf", 0)).is_equal(0)


# AC-7
func test_lesen_ohne_wirkung_auch_bei_saettigung() -> void:
	var lage: Lage = Lage.new(false)
	lage.zeit.sekunde = 100
	lage.w.fracht_abgeliefert(1, 1, 2, 3)
	var k: Konto = lage.w.konto(1)
	var vorher: PackedInt64Array = PackedInt64Array([k.kasse, k.schuld, k.hauptbuch.size(),
			k.periode.erloese, k.kaufmarken.size(), k.summe.betraege[0], lage.port.wert()])
	var s: WirtschaftLesesicht = lage.sicht(5_000)
	s.summe.betraege[HauptbuchZeile.Art.BETRIEB] = GRENZE
	s.erloese = GRENZE
	for art: StringName in [ERLOES, TEU, BETRIEB, BE]:
		assert_int(s.wert_kumuliert(art, 5_000)).is_equal(s.wert_kumuliert(art, 5_000))
		assert_bool(s.wert_gueltig(art, 5_000)).is_equal(s.wert_gueltig(art, 5_000))
	var nachher: PackedInt64Array = PackedInt64Array([k.kasse, k.schuld, k.hauptbuch.size(),
			k.periode.erloese, k.kaufmarken.size(), k.summe.betraege[0], lage.port.wert()])
	assert_array(nachher).is_equal(vorher)
	assert_int(lage.port.wert()).is_equal(0)
